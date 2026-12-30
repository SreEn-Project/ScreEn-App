package com.example.translation_poc_app.translate

/** 블록 하나를 어떻게 할지 (NA-10). */
enum class BlockAction {
    /** 번역한다. */
    TRANSLATE,

    /** 원문이 이미 대상 언어라 번역하지 않는다. */
    SKIP_SAME_AS_TARGET,

    /** 번역 엔진이 이 원문 언어를 지원하지 않는다 → 안내. */
    UNSUPPORTED,

    /** 언어를 알아내지 못했다 (짧은 글자 · 숫자 · 기호 등) → 번역하지 않는다. */
    UNKNOWN,
}

/** Language ID가 낸 후보 하나. [language]는 ML Kit 태그 그대로, [confidence]는 0~1. */
data class LanguageCandidate(val language: String, val confidence: Float)

/** 판별에 쓰는 블록 하나의 근거. 글자에서만 나오므로 화면이 바뀌어도 그대로 다시 쓸 수 있다. */
data class LanguageEvidence(val text: String, val ocrHint: String?, val candidates: List<LanguageCandidate>)

data class BlockDecision(val language: String, val action: BlockAction)

/**
 * 감지한 언어로 블록별 할 일을 정한다 (NA-10, D-021). Android 의존 없는 순수 로직.
 */
object LanguagePlan {

    /** Language ID가 모를 때 쓰는 값. */
    const val UNDETERMINED = "und"

    /**
     * ML Kit Language ID · OCR 결과 언어 태그를 번역 엔진이 쓰는 기본 코드로 맞춘다.
     * - 지역 · 문자 표기는 떼어 낸다 ("zh-Hant" → "zh", "pt-BR" → "pt").
     * - 로마자로 적은 비라틴 언어("ja-Latn", "hi-Latn" 등)는 해당 언어 모델로 번역할 수 없으니 모름으로 본다.
     * - 옛 코드는 새 코드로 ("iw" → "he", "in" → "id", "ji" → "yi", "nb" → "no", "fil" → "tl").
     */
    fun normalize(tag: String?): String {
        if (tag.isNullOrBlank()) return UNDETERMINED
        val parts = tag.trim().replace('_', '-').lowercase().split('-')
        if (parts.drop(1).any { it == "latn" } && parts[0] !in LATIN_BASED) return UNDETERMINED
        return when (val base = parts[0]) {
            "iw" -> "he"
            "in" -> "id"
            "ji" -> "yi"
            "nb", "nn" -> "no"
            "fil" -> "tl"
            "", UNDETERMINED -> UNDETERMINED
            else -> base
        }
    }

    /**
     * 화면의 블록들을 함께 보고 정한다 (NA-10). 짧은 글은 Language ID가 이웃 언어로 읽기 쉬워("Batterie" → it),
     * 화면에서 가장 많이 쓰인 언어도 그 글의 유력한 후보면([MAX_ODDS]) 화면 언어를 따른다.
     * 후보에 없거나 차이가 크면 글 자체의 판별을 둔다. 여러 언어가 섞인 화면을 한 언어로 몰지 않기 위해서다.
     */
    fun decideAll(blocks: List<LanguageEvidence>, target: String, supported: Set<String>): List<BlockDecision> {
        // 대상 언어로는 몰지 않는다: 잘못 짚으면 번역할 글이 통째로 빠진다.
        val screen = screenLanguage(blocks)?.takeIf { it != normalize(target) && it in supported }
        return blocks.map { block ->
            if (hasNoLanguage(block.text)) return@map BlockDecision(UNDETERMINED, BlockAction.UNKNOWN)
            val own = decide(
                block.best(CONFIDENT), block.ocrHint, target, supported, block.text,
                relaxed = block.best(RELAXED),
            )
            if (screen != null && own.language != screen && scriptLanguage(block.text) == null && block.allows(screen)) {
                BlockDecision(screen, BlockAction.TRANSLATE)
            } else {
                own
            }
        }
    }

    /** 화면 글자의 절반 이상을 차지하는 언어. 블록마다 (글자 수 × 신뢰도)를 더한다. 없으면 null. */
    private fun screenLanguage(blocks: List<LanguageEvidence>): String? {
        val mass = HashMap<String, Float>()
        for (block in blocks) {
            if (hasNoLanguage(block.text)) continue
            val letters = block.text.count { it.isLetter() }
            val script = scriptLanguage(block.text)
            if (script != null) {
                mass.merge(script, letters.toFloat(), Float::plus)
            } else {
                for (c in block.candidates) {
                    val language = normalize(c.language)
                    if (language != UNDETERMINED) mass.merge(language, letters * c.confidence, Float::plus)
                }
            }
        }
        val top = mass.maxByOrNull { it.value } ?: return null
        return top.key.takeIf { top.value >= mass.values.sum() * SCREEN_SHARE }
    }

    private fun LanguageEvidence.best(threshold: Float): String =
        candidates.maxByOrNull { it.confidence }?.takeIf { it.confidence >= threshold }?.language ?: UNDETERMINED

    private fun LanguageEvidence.allows(language: String): Boolean {
        val own = candidates.filter { normalize(it.language) == language }.sumOf { it.confidence.toDouble() }
        return own > 0 && own * MAX_ODDS >= candidates.maxOf { it.confidence }
    }

    /**
     * 언어를 물을 글이 아닌 것: 주소뿐인 글, 로마자 한 글자(상태 표시줄 아이콘을 잘못 읽은 것).
     * 물으면 카탈루냐어 · 루마니아어 같은 엉뚱한 답이 나와 쓸데없는 번역 모델을 받는다.
     */
    fun hasNoLanguage(text: String): Boolean {
        val letters = text.filter { it.isLetter() }
        if (letters.isEmpty()) return false
        if (letters.length == 1) return Character.UnicodeScript.of(letters[0].code) == Character.UnicodeScript.LATIN
        if (!ADDRESS.containsMatchIn(text)) return false
        val rest = ADDRESS.replace(text, " ")
        if (!WORD.containsMatchIn(rest)) return true
        // 인식기가 주소 가운데를 띄어 읽으면("host/de small.") 꼬리가 낱말처럼 남는다. 경로가 있는 주소가 글의 절반 이상이면 주소로 본다.
        val left = rest.filter { it.isLetter() }
        return PATH.containsMatchIn(text) && left.length * 2 <= letters.length &&
            left.all { Character.UnicodeScript.of(it.code) == Character.UnicodeScript.LATIN }
    }

    /** http(s):// · www. 로 시작하는 글, 포트와 경로가 붙은 주소("Score:1200"은 아니다), 소문자 도메인 · 파일 이름. */
    private val ADDRESS = Regex(
        """(?:https?://|www\.)[!-~]+""" +
            """|[A-Za-z0-9.-]+:\d{2,5}/[A-Za-z][!-~]*""" +
            """|[a-z0-9-]+(?:\.[a-z0-9-]+)*\.[a-z]{2,}(?::\d{2,5})?(?:/[!-~]*)?""",
    )
    private val PATH = Regex("""[A-Za-z0-9]/[!-~]""")
    private val WORD = Regex("""\p{L}{2,}""")

    /** 이 미만이면 모름. 짧은 글자를 엉뚱한 언어로 번역하는 것을 막는다. */
    private const val CONFIDENT = 0.5f

    /** 첫 기준으로 모르는 블록에만 쓰는 낮은 기준 (#21). */
    private const val RELAXED = 0.2f

    private const val SCREEN_SHARE = 0.5f

    /** 1위 후보의 신뢰도가 화면 언어의 이 배수 이하일 때만 화면 언어를 따른다. 키우면 섞인 화면의 짧은 글이 틀리기 시작한다. */
    private const val MAX_ODDS = 5

    /**
     * @param detected Language ID 결과 (없거나 모르면 null · "und")
     * @param ocrHint OCR 인식기가 추정한 언어 (Language ID가 모를 때만 쓴다)
     * @param target 대상 언어
     * @param supported 번역 엔진이 원문으로 받을 수 있는 언어
     * @param text 블록 글자. 한글 · 가나가 있으면 Language ID 결과보다 우선한다 ([scriptLanguage]).
     */
    fun decide(
        detected: String?,
        ocrHint: String?,
        target: String,
        supported: Set<String>,
        text: String? = null,
        relaxed: String? = null,
    ): BlockDecision {
        val fromId = text?.let(::scriptLanguage) ?: normalize(detected)
        var language = if (fromId != UNDETERMINED) fromId else normalize(ocrHint)
        // 짧은 글자("Settings", "OK")는 Language ID가 모르기 쉽다. 기준을 낮춘 두 번째 판별 결과([relaxed]),
        // 그래도 모르면 글자 체계로 짐작해 번역에서 통째로 빠지는 일을 줄인다 (#21).
        if (language == UNDETERMINED && relaxed != null) language = normalize(relaxed)
        if (language == UNDETERMINED && relaxed != null && text != null) language = guessByScript(text)
        val action = when {
            language == UNDETERMINED -> BlockAction.UNKNOWN
            language == normalize(target) -> BlockAction.SKIP_SAME_AS_TARGET
            language !in supported -> BlockAction.UNSUPPORTED
            else -> BlockAction.TRANSLATE
        }
        return BlockDecision(language, action)
    }

    /**
     * 글자 체계만으로 언어가 확실한 경우 (#19). 한글이 있으면 ko, 가나가 있으면 ja.
     * Language ID는 한자가 많은 일본어를 zh로, 영어가 섞인 한국어를 en으로 읽는 일이 있다.
     * 글자 수의 [MIN_SHARE] 이상일 때만 따라 우연히 섞인 글자에 끌려가지 않게 한다.
     */
    fun scriptLanguage(text: String): String? {
        var hangul = 0
        var kana = 0
        var total = 0
        for (c in text) {
            if (!c.isLetter()) continue
            total++
            when (Character.UnicodeScript.of(c.code)) {
                Character.UnicodeScript.HANGUL -> hangul++
                Character.UnicodeScript.HIRAGANA, Character.UnicodeScript.KATAKANA -> kana++
                else -> Unit
            }
        }
        if (total == 0) return null
        return when {
            hangul >= kana && hangul.toFloat() / total >= MIN_SHARE -> "ko"
            kana.toFloat() / total >= MIN_SHARE -> "ja"
            else -> null
        }
    }

    private const val MIN_SHARE = 0.3f

    /**
     * 판별이 모두 실패한 짧은 글자의 마지막 짐작: 로마자가 대부분이면 영어, 한자뿐이면 중국어.
     * 틀릴 수 있지만 번역에서 통째로 빠지는 것보다 낫다. 모르면 [UNDETERMINED].
     */
    fun guessByScript(text: String): String {
        var latin = 0
        var han = 0
        var total = 0
        for (c in text) {
            if (!c.isLetter()) continue
            total++
            when (Character.UnicodeScript.of(c.code)) {
                Character.UnicodeScript.LATIN -> latin++
                Character.UnicodeScript.HAN -> han++
                else -> Unit
            }
        }
        return when {
            total == 0 -> UNDETERMINED
            latin.toFloat() / total >= 0.8f -> "en"
            han == total -> "zh"
            else -> UNDETERMINED
        }
    }

    /** 로마자 표기가 원래 표기인 언어 ("en-Latn" 같은 태그도 그대로 쓴다). */
    private val LATIN_BASED = setOf(
        "af", "ca", "cs", "cy", "da", "de", "en", "eo", "es", "et", "fi", "fr", "ga", "gl", "hr",
        "ht", "hu", "id", "is", "it", "lt", "lv", "ms", "mt", "nl", "no", "pl", "pt", "ro", "sk",
        "sl", "sq", "sv", "sw", "tl", "tr", "vi",
    )
}
