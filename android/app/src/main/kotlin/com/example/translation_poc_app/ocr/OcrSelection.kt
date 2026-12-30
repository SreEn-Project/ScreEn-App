package com.example.translation_poc_app.ocr

/**
 * 인식 결과 고르기 · 거르기 (NA-09, D-020). Android 의존 없는 순수 로직이라 단위 테스트로 검증한다.
 */
object OcrSelection {

    /** 이보다 낮은 신뢰도의 줄은 버린다. 화면 장식 · 아이콘을 글자로 잘못 읽는 경우가 대부분이다. */
    const val MIN_LINE_CONFIDENCE = 0.5f

    /** 글자가 [LONG_LINE_CHARS]자 이상인 줄은 이 신뢰도부터 남긴다. 긴 줄은 장식일 가능성이 낮다 (#21). */
    const val MIN_LONG_LINE_CONFIDENCE = 0.3f
    const val LONG_LINE_CHARS = 5

    /** 글자(문자)보다 숫자 · 기호가 많은 줄(글자 비율이 이 값 미만)은 [SYMBOLIC_MIN_CONFIDENCE] 이상일 때만 남긴다 (#211). */
    const val SYMBOLIC_LETTER_RATIO = 0.4f
    const val SYMBOLIC_MIN_CONFIDENCE = 0.75f

    /** 읽은 글자 수(공백 제외). 첫 인식이 빈약한지 볼 때 쓴다. */
    fun charCount(blocks: List<OcrBlock>): Int =
        blocks.sumOf { b -> b.lines.sumOf { l -> l.text.count { !it.isWhitespace() } } }

    /** 진단 로그용: 읽은 글자 수와 글자 가중 평균 신뢰도 (#25). */
    fun describe(raw: List<OcrBlock>): String {
        var chars = 0
        var weighted = 0.0
        for (block in raw) for (line in block.lines) {
            val n = line.text.count { !it.isWhitespace() }
            chars += n
            weighted += n * line.confidence
        }
        return if (chars == 0) "0자" else "${chars}자 신뢰도 %.2f".format(weighted / chars)
    }

    /** 한자 · 가나 · 한글은 서너 글자가 한 문구라 이 글자 수부터 [MIN_CJK_CONFIDENCE]를 쓴다. 실측에서 맞게 읽은 줄은 0.4 이상, 다른 언어를 잘못 읽은 줄은 0.3 이하였다. */
    const val CJK_CHARS = 3
    const val MIN_CJK_CONFIDENCE = 0.35f

    /** 두 글자짜리 한중일 줄(刷新 · 嘉義 같은 단추 · 표의 칸)의 신뢰도 하한. 실측에서 맞게 읽은 것은 0.44부터, 다른 언어를 잘못 읽은 것은 0.40까지였다. */
    const val MIN_CJK_PAIR_CONFIDENCE = 0.42f

    private fun minConfidenceFor(line: OcrLine, minConfidence: Float): Float {
        val chars = line.text.count { !it.isWhitespace() }
        val base = when {
            chars >= LONG_LINE_CHARS -> minOf(minConfidence, MIN_LONG_LINE_CONFIDENCE)
            chars >= 2 && line.text.all { it.isWhitespace() || it.code >= 0x2E80 } ->
                minOf(minConfidence, if (chars >= CJK_CHARS) MIN_CJK_CONFIDENCE else MIN_CJK_PAIR_CONFIDENCE)
            else -> minConfidence
        }
        // 기호 · 숫자투성이 줄은 장식 · 그림을 잘못 읽은 경우가 많아 더 높은 신뢰도를 요구한다.
        return if (isSymbolic(line.text)) maxOf(base, SYMBOLIC_MIN_CONFIDENCE) else base
    }

    /** 공백을 뺀 글자 중 문자(글자)가 [SYMBOLIC_LETTER_RATIO] 미만이면 true. */
    internal fun isSymbolic(text: String): Boolean {
        val chars = text.filter { !it.isWhitespace() }
        if (chars.length < 2) return false
        return chars.count { Character.isLetter(it) } < chars.length * SYMBOLIC_LETTER_RATIO
    }

    /**
     * 원문 언어(BCP-47)에 맞는 인식기. null이면 자동: 한국어 · 일본어 · 중국어를 함께 돌리고
     * ([pickBest]로 하나를 고른다) 각 인식기가 라틴 글자도 읽으므로 라틴은 따로 돌리지 않는다.
     */
    fun scriptsFor(sourceLanguage: String?): Set<Script> = when (sourceLanguage?.substringBefore('-')) {
        null, "", "auto" -> setOf(Script.KOREAN, Script.JAPANESE, Script.CHINESE)
        "ko" -> setOf(Script.KOREAN)
        "ja" -> setOf(Script.JAPANESE)
        "zh" -> setOf(Script.CHINESE)
        "hi", "mr", "ne" -> setOf(Script.DEVANAGARI)
        else -> setOf(Script.LATIN)
    }

    /** 자동 모드의 첫 시도에 쓰는 인식기 (직전에 잘 읽은 것이 없을 때). 한 · 영을 읽고 가장 가볍게 시작한다. */
    val DEFAULT_FIRST: Script = Script.KOREAN

    /** 자동 모드에서 [first]를 뺀 나머지 한중일 인식기. 첫 시도 결과가 미덥지 않을 때만 돌린다. */
    fun remainingAuto(first: Script): Set<Script> =
        setOf(Script.KOREAN, Script.JAPANESE, Script.CHINESE) - first

    /** 첫 시도에서 이 글자 수 미만이면 인식기가 안 맞았을 수 있다. */
    const val MIN_TRUSTED_CHARS = 12

    /** 첫 시도의 글자 가중 평균 신뢰도가 이보다 낮으면 다른 문자 체계가 섞여 있을 수 있다. */
    const val MIN_TRUSTED_CONFIDENCE = 0.8f

    /** 이보다 낮은 신뢰도의 줄은 맞지 않는 인식기가 억지로 읽은 줄로 본다. 실측에서 맞는 인식기의 줄은 거의 모두 0.5 이상, 안 맞는 인식기의 줄은 0.4 이하였다 (Q06). */
    const val MISREAD_CONFIDENCE = 0.45f

    /** 억지로 읽은 글자가 이 비율을 넘으면 믿지 않는다. */
    const val MAX_MISREAD_SHARE = 0.1f

    /** 인식기의 제 문자가 글자(문자) 중 이 비율 이상이어야 그 언어 화면으로 본다. */
    const val MIN_OWN_SHARE = 0.2f

    /** 가나가 가나 · 한자 중 이 비율 이상이어야 일본어로 본다. 일본어 인식기는 중국어 한자도 그럴듯하게 읽는다. */
    const val MIN_KANA_SHARE = 0.1f

    /** 한중일 글자를 이만큼 제대로 읽었으면 데바나가리 화면이 아니다. */
    const val MIN_CJK_LETTERS = 10

    /** 믿기 어려운 데바나가리 결과에서 살릴 줄의 신뢰도. 실측에서 맞는 줄은 0.62 이상, 다른 문자를 잘못 읽은 줄은 0.57 이하였다 (Q13). */
    const val MIN_INDIC_CONFIDENCE = 0.6f

    /** 읽은 결과의 글자 구성. 문자 수는 [MISREAD_CONFIDENCE] 이상인 줄에서만 센다. */
    private class Mix(raw: List<OcrBlock>) {
        var chars = 0
        var misread = 0
        var letters = 0
        var kana = 0
        var han = 0
        var hangul = 0
        var indic = 0
        private var weighted = 0.0
        val confidence get() = if (chars == 0) 0.0 else weighted / chars
        val clean get() = chars >= MIN_TRUSTED_CHARS && misread <= chars * MAX_MISREAD_SHARE

        init {
            for (block in raw) for (line in block.lines) {
                val n = line.text.count { !it.isWhitespace() }
                chars += n
                weighted += n * line.confidence
                if (line.confidence < MISREAD_CONFIDENCE) misread += n else line.text.forEach(::count)
            }
        }

        private fun count(c: Char) {
            if (!Character.isLetter(c)) return
            letters++
            when (Character.UnicodeScript.of(c.code)) {
                Character.UnicodeScript.HIRAGANA, Character.UnicodeScript.KATAKANA -> kana++
                Character.UnicodeScript.HAN -> han++
                Character.UnicodeScript.HANGUL -> hangul++
                // 데바나가리 인식기는 벵골 문자도 읽는다.
                Character.UnicodeScript.DEVANAGARI, Character.UnicodeScript.BENGALI -> indic++
                else -> Unit
            }
        }
    }

    /**
     * [script] 인식기 하나로 읽은 결과가 믿을 만한지 (거르기 전 줄 기준). 믿기 어려우면 다른 인식기도 돌려
     * 가장 잘 읽은 걸 고른다. 맞지 않는 인식기는 글자를 적게 · 낮은 신뢰도로 읽는 점을 이용한다 (D-030).
     * 중국어는 맞는 인식기로 읽어도 평균이 0.6~0.7이라, 평균이 낮아도 억지로 읽은 줄이 거의 없고 제 문자를 읽어 냈으면 믿는다 (Q06).
     */
    fun isTrusted(raw: List<OcrBlock>, script: Script): Boolean {
        val mix = Mix(raw)
        // 읽은 게 없는 경우도 믿지 않는다: 맞지 않는 인식기는 아예 아무것도 못 읽기도 한다.
        if (mix.chars < MIN_TRUSTED_CHARS) return false
        val own = when (script) {
            Script.KOREAN -> mix.hangul >= mix.letters * MIN_OWN_SHARE
            Script.JAPANESE -> mix.kana + mix.han >= mix.letters * MIN_OWN_SHARE && mix.kana >= (mix.kana + mix.han) * MIN_KANA_SHARE
            Script.CHINESE -> mix.han >= mix.letters * MIN_OWN_SHARE && mix.kana == 0
            Script.DEVANAGARI -> mix.indic >= mix.letters * MIN_OWN_SHARE
            Script.LATIN -> false
        } && mix.letters > 0
        // 데바나가리 인식기는 힌디어 화면에서만 쓴다. 로마자는 다른 인식기가 더 정확하다.
        if (script == Script.DEVANAGARI) return own && mix.clean
        return mix.confidence >= MIN_TRUSTED_CONFIDENCE || (own && mix.clean)
    }

    /**
     * [isTrusted]인 첫 결과로 끝내도 되는지. 아니면 먼저 보여 주기만 하고 나머지 인식기로 확인한다.
     * 인식기는 모르는 문자의 줄을 흔적 없이 빠뜨리므로(중국어 인식기는 일본어 줄의 약 60%), 억지로 읽은 줄이 없다는 것만으로는 빠진 글이 없다고 할 수 없다 (Q06).
     */
    fun canStop(raw: List<OcrBlock>, script: Script): Boolean =
        script != Script.DEVANAGARI && isTrusted(raw, script) && Mix(raw).confidence >= MIN_TRUSTED_CONFIDENCE

    /**
     * 첫 읽기가 이보다 오래 걸렸으면 기기가 바쁜 것이다(동영상 재생 등). 에뮬레이터 실측: 정지 화면은 글이 많아도 4.3초 이하,
     * 배경 동영상이 도는 화면은 6.1초였고 나머지 인식기로 확인하는 데 36초가 걸렸다 (Q17).
     */
    const val SLOW_FIRST_READ_MS = 5_000L

    /**
     * 첫 결과 뒤에 나머지 인식기로 확인할지. 화면 전체 읽기([fullRead])는 먼저 보여 줄 수 있으므로 언제나 확인하되,
     * 첫 읽기([firstMs])가 아주 느렸고 결과가 확실하면([canStop]) 다른 문자의 줄을 놓칠 수 있어도 거기서 끝낸다 (Q17).
     * 바뀐 곳만 읽을 때는 확인이 그대로 기다림이 되므로 확실하면 끝낸다.
     */
    fun shouldConfirm(raw: List<OcrBlock>, script: Script, firstMs: Long, fullRead: Boolean): Boolean =
        !canStop(raw, script) || (fullRead && firstMs <= SLOW_FIRST_READ_MS)

    /**
     * 믿기 어려운 데바나가리 결과에서 제 문자를 제대로 읽은 줄만 남긴다. 다른 문자가 섞인 화면이면 힌디어 줄은 살리고,
     * 모르는 문자를 힌디어처럼 읽은 줄과 로마자 줄(다른 인식기가 더 정확하다)은 버린다 (Q13).
     */
    fun indicLines(raw: List<OcrBlock>): List<OcrBlock> = raw.mapNotNull { block ->
        val lines = block.lines.filter { line ->
            val mix = Mix(listOf(block.copy(lines = listOf(line))))
            line.confidence >= MIN_INDIC_CONFIDENCE && mix.indic > 0 && mix.indic * 2 >= mix.letters
        }
        if (lines.isEmpty()) null else block.keeping(lines)
    }

    /** 한중일 인식기가 모두 제대로 읽지 못했으나 무언가 있기는 한가. 데바나가리 인식기까지 돌려 볼 때다 (Q13). */
    fun needsDevanagari(raws: List<List<OcrBlock>>): Boolean =
        raws.any { it.isNotEmpty() } && raws.all { raw -> Mix(raw).let { it.kana + it.han + it.hangul < MIN_CJK_LETTERS } }

    /** 신뢰도 낮은 줄을 빼고, 줄이 남지 않은 블록은 버린다. 블록 글자는 남은 줄로 다시 만든다. */
    fun filterLowConfidence(
        blocks: List<OcrBlock>,
        minConfidence: Float = MIN_LINE_CONFIDENCE,
    ): List<OcrBlock> = blocks.mapNotNull { block ->
        val kept = block.lines.filter { it.text.isNotBlank() && it.confidence >= minConfidenceFor(it, minConfidence) }
        when {
            kept.isEmpty() -> null
            kept.size == block.lines.size -> block
            else -> block.keeping(kept)
        }
    }

    /**
     * 여러 인식기 결과 중 하나를 고른다: 읽은 글자 수 × 신뢰도 합이 가장 큰 것.
     * 맞지 않는 인식기는 글자를 적게 · 낮은 신뢰도로 읽기 때문에 이 점수가 작다.
     */
    fun pickBest(results: List<OcrResult>): OcrResult? = results.maxByOrNull(::score)

    internal fun score(result: OcrResult): Float = result.blocks.sumOf { block ->
        block.lines.sumOf { line ->
            (line.text.count { !it.isWhitespace() } * line.confidence).toDouble()
        }
    }.toFloat()
}
