package com.example.translation_poc_app.ocr

import kotlin.math.max

/**
 * 영어 사전 보정 (#235). 사전에 없는 낱말을, 문자 인식이 자주 헷갈리는 글자만 바꿔 만들 수 있는 낱말로 고친다 (flled → filled).
 * 단어 목록은 `resources/ocr/en_words.txt`(CC BY-SA 4.0, tools/ocr_words). Android 의존 없음.
 *
 * 맞는 글을 틀리게 고치는 쪽이 더 나쁘므로 다음은 건드리지 않는다: 영어 글이 아닌 곳, 문장 가운데 대문자 낱말(이름),
 * 대문자 약어, 숫자 · 기호가 붙은 조각(주소 · 코드), 후보가 여럿이라 가를 수 없는 낱말.
 */
object OcrSpelling {

    private const val MIN_LENGTH = 4

    /** 이보다 짧으면 한 글자만 바꿔도 다른 낱말이 되기 쉬워 한 번만, 흔한 낱말로만 고친다. */
    private const val LONG_LENGTH = 7
    private const val TINY_MIN_COUNT = 40
    private const val SHORT_MIN_COUNT = 10
    private const val LONG_MIN_COUNT = 3

    /** 첫 글자가 대문자인 낱말은 이름일 수 있어 흔한 낱말로만 고친다. */
    private const val CAPITAL_MIN_COUNT = 40

    /** 비용이 비슷한 후보가 또 있으면 이만큼 더 흔해야 고른다. */
    private const val CLEAR_RATIO = 8
    private const val COST_GAP = 0.3
    private const val DERIVED_COUNT = 10

    /** 화면 낱말 중 이만큼이 아는 영어면 영어 화면으로 본다. */
    private const val SCREEN_KNOWN = 0.8

    /** 읽힌 글자 → 원래 글자. 실측에서 나온 것과 모양이 닮은 것만 둔다. */
    private val SWAPS: List<Triple<String, String, Double>> = buildList {
        fun both(a: String, b: String, cost: Double = 1.0) { add(Triple(a, b, cost)); add(Triple(b, a, cost)) }
        both("i", "l"); both("l", "t"); both("i", "t"); both("l", "f"); both("i", "j"); both("f", "t")
        both("n", "h"); both("n", "m"); both("h", "b"); both("n", "u"); both("u", "v"); both("v", "y"); both("n", "r")
        both("o", "e"); both("c", "e"); both("o", "c"); both("a", "o"); both("a", "e"); both("g", "q"); both("s", "a")
        both("rn", "m", 0.7); both("cl", "d", 0.7); both("vv", "w", 0.7); both("ii", "u"); both("li", "h"); both("ri", "n")
        add(Triple("q", "o", 1.0)); add(Triple("nm", "m", 1.0)); add(Triple("mn", "m", 1.0))
        // fi · fl은 붙여 그리는 글꼴이 많아 i나 l 하나가 잘 사라진다.
        add(Triple("fl", "fil", 0.7)); add(Triple("fi", "fil", 1.0))
    }

    /** 단어 목록에 없지만 화면에 흔한 말. 후보로는 쓰지 않고 고치지만 않는다. */
    private val ALSO_KNOWN = (
        "modal inset colon semicolon locale indices meta temp stat stats repo config admin params emoji emojis wifi vlog blog podcast hashtag " +
            "tablet toggle widget widgets plugin plugins avatar favicon signup inbox outbox spam login logout captcha crypto bitcoin fintech " +
            "startup startups realtor condo decor combo promo promos memo demo demos gamer gamers esports anime manga cosplay ramen sushi " +
            "kimchi bibimbap taco latte mocha espresso vegan keto yoga pilates cardio selfie selfies meme memes lofi remix playlist playlists " +
            "airpods android iphone ipad google youtube netflix spotify instagram facebook twitter tiktok reddit amazon paypal"
        ).split(' ').toSet()

    /** 가늘어서 통째로 빠지기 쉬운 글자. */
    private const val THIN = "iljtfr"

    private val FUNCTION_WORDS = setOf(
        "the", "and", "of", "to", "is", "are", "your", "you", "for", "with", "this", "that", "on", "in", "it", "was", "by", "be",
        "from", "at", "as", "have", "will", "not", "or", "my", "we", "they", "his", "her", "its", "their", "can", "if", "when",
    )

    private val WORD = Regex("[A-Za-z]+")

    /** 소문자 낱말 → (적는 꼴, 횟수). */
    private val words: Map<String, Pair<String, Int>> by lazy {
        val stream = OcrSpelling::class.java.getResourceAsStream("/ocr/en_words.txt") ?: return@lazy emptyMap()
        val map = HashMap<String, Pair<String, Int>>(32_768)
        stream.bufferedReader().useLines { lines ->
            for (line in lines) {
                val gap = line.indexOf(' ')
                if (gap <= 0 || line[0] == '#') continue
                val word = line.substring(0, gap)
                map[word.lowercase()] = word to line.substring(gap + 1).toInt()
            }
        }
        map
    }

    private val cache = object : LinkedHashMap<String, String>(64, 0.75f, true) {
        override fun removeEldestEntry(eldest: MutableMap.MutableEntry<String, String>?) = size > 512
    }

    fun process(blocks: List<OcrBlock>): List<OcrBlock> {
        // 단어 표처럼 문장이 없는 곳은 화면 전체가 영어일 때만 고친다.
        val screen = blocks.flatMap { wordsOf(it.text) }
        val englishScreen = screen.size >= 10 && knownRatio(screen) >= SCREEN_KNOWN
        return blocks.map { block ->
            if (!englishScreen && !isEnglish(block.text)) return@map block
            var start = true
            val lines = block.lines.map { line ->
                val text = fixLine(line.text, start)
                start = line.text.trimEnd().lastOrNull()?.let { it in ".!?:" } ?: start
                if (text == line.text) line else line.copy(text = text)
            }
            if (lines.zip(block.lines).all { (a, b) -> a === b }) block else block.copy(text = lines.joinToString("\n") { it.text }, lines = lines)
        }
    }

    /** 영어 문장인가: 아는 낱말이 대부분이고 the · of 같은 말이 있다. 로마자를 쓰는 다른 언어를 영어로 고치지 않기 위한 조건. */
    internal fun isEnglish(text: String): Boolean {
        val found = wordsOf(text)
        return found.size >= 3 && found.any { it in FUNCTION_WORDS } && knownRatio(found) >= 0.5
    }

    private fun wordsOf(text: String) = WORD.findAll(text).map { it.value.lowercase() }.filter { it.length >= 2 }.toList()

    private fun knownRatio(found: List<String>) = found.count { isKnown(it) } / max(found.size, 1).toDouble()

    /** [start]면 줄 첫 낱말이 문장 첫머리다. */
    internal fun fixLine(line: String, start: Boolean = true): String {
        if (line.any { it in 'À'..'ɏ' }) return line
        val joined = rejoin(line)
        return WORD.replace(joined) { m ->
            val token = m.value
            val prev = joined.getOrNull(m.range.first - 1)
            val next = joined.getOrNull(m.range.last + 1)
            val before = joined.substring(0, m.range.first).trimEnd()
            val opens = if (before.isEmpty()) start else before.last() in ".!?"
            when {
                token.length < MIN_LENGTH -> token
                prev != null && prev != ' ' && prev !in "\"“(" -> token
                next != null && next != ' ' && next !in ",.!?:;)\"”" -> token
                // example.com처럼 점 뒤가 바로 글자면 주소다.
                next != null && next != ' ' && joined.getOrNull(m.range.last + 2)?.isLetterOrDigit() == true -> token
                token.drop(1).any { it.isUpperCase() } -> token
                token[0].isUpperCase() && !opens -> token
                else -> correct(token)
            }
        }
    }

    /** 한 낱말이 둘로 갈라진 것을 붙인다 ("accomp anied"). 뒤 조각이 낱말이 아니고 붙이면 사전에 있는 낱말일 때만. */
    private fun rejoin(line: String): String {
        val parts = line.split(' ').toMutableList()
        var i = 0
        while (i < parts.size - 1) {
            val left = parts[i]
            val right = parts[i + 1].trimEnd(',', '.', '!', '?', ':', ';', ')')
            val pieces = left.isNotEmpty() && right.length >= 3 && (left + right).all { it in 'a'..'z' }
            val broken = pieces && !isKnown(right) && (if (left.length == 1) left != "a" else !isKnown(left))
            if (broken && left.length + right.length >= 5 && candidate(left + right) != null) {
                parts[i] = left + parts.removeAt(i + 1)
            }
            i++
        }
        return parts.joinToString(" ")
    }

    private fun correct(token: String): String {
        val lower = token.lowercase()
        if (isKnown(lower)) return token
        synchronized(cache) { cache[token] }?.let { return it }
        val best = pick(lower, token[0].isUpperCase()) ?: token
        val result = if (token[0].isUpperCase()) best.replaceFirstChar { it.uppercaseChar() } else best
        synchronized(cache) { cache[token] = result }
        return result
    }

    private fun pick(word: String, capital: Boolean): String? {
        val long = word.length >= LONG_LENGTH
        val minCount = max(if (long) LONG_MIN_COUNT else if (word.length > MIN_LENGTH) SHORT_MIN_COUNT else TINY_MIN_COUNT, if (capital) CAPITAL_MIN_COUNT else 0)
        val costs = HashMap<String, Double>()
        fun note(w: String, cost: Double) { if (cost < (costs[w] ?: Double.MAX_VALUE)) costs[w] = cost }
        val first = edits(word)
        first.forEach { (w, c) -> note(w, c) }
        fun candidates() = costs.mapNotNull { (w, c) -> candidate(w)?.takeIf { it.second >= minCount }?.let { Triple(it.first, c, it.second) } }
        var found = candidates()
        // 한 번 고쳐 나오는 낱말이 없을 때만, 긴 낱말에 한해 두 군데까지 본다.
        if (found.isEmpty() && long) {
            for ((w, c) in first) for ((w2, c2) in edits(w)) note(w2, c + c2)
            found = candidates()
        }
        val best = found.minWithOrNull(compareBy({ it.second }, { -it.third })) ?: return null
        val rivals = found.filter { it !== best && it.second <= best.second + COST_GAP }
        val top = (rivals + best).maxBy { it.third }
        return top.first.takeIf { (rivals + best).all { it === top || top.third >= it.third * CLEAR_RATIO } }
    }

    /** 고칠 낱말 후보. 목록에 드문 활용형(billing)은 바탕말(bill)이 흔하면 [DERIVED_COUNT]번 나온 것으로 친다. */
    private fun candidate(word: String): Pair<String, Int>? {
        val listed = words[word]
        if (listed != null && listed.second >= DERIVED_COUNT) return listed
        val derived = listOf("s", "ed", "ing").any { word.endsWith(it) && word.length - it.length >= 4 && (words[word.dropLast(it.length)]?.second ?: 0) >= 40 }
        return if (derived) word to DERIVED_COUNT else listed
    }

    private fun edits(word: String): Map<String, Double> {
        val out = HashMap<String, Double>()
        fun note(w: String, cost: Double) { if (w != word && cost < (out[w] ?: Double.MAX_VALUE)) out[w] = cost }
        for (i in word.indices) for ((read, real, cost) in SWAPS) {
            if (word.startsWith(read, i)) note(word.substring(0, i) + real + word.substring(i + read.length), cost)
        }
        for (i in 0..word.length) for (c in THIN) note(word.substring(0, i) + c + word.substring(i), 1.0)
        return out
    }

    /** 사전에 있거나, 사전 낱말의 활용형이거나, 아는 낱말 둘을 붙인 말(username)이다. */
    internal fun isKnown(word: String): Boolean {
        if (word in words || word in ALSO_KNOWN || word.removeSuffix("s") in ALSO_KNOWN) return true
        for ((suffix, bases) in SUFFIXES) {
            if (!word.endsWith(suffix) || word.length - suffix.length < 3) continue
            val stem = word.dropLast(suffix.length)
            if (bases.any { (stem + it) in words }) return true
            if (suffix in DOUBLING && stem.length >= 4 && stem.last() == stem[stem.length - 2] && stem.last() !in "l" && stem.dropLast(1) in words) return true
        }
        for (prefix in PREFIXES) if (word.startsWith(prefix) && word.length - prefix.length >= 4 && isKnown(word.substring(prefix.length))) return true
        return (3..word.length - 3).any { common(word.substring(0, it)) && common(word.substring(it)) }
    }

    private fun common(part: String) = (words[part]?.second ?: 0) >= 15

    private val SUFFIXES = listOf(
        "s" to listOf(""), "es" to listOf("", "e"), "ies" to listOf("y"), "ed" to listOf("", "e"), "ied" to listOf("y"),
        "ing" to listOf("", "e"), "er" to listOf("", "e"), "ers" to listOf("", "e"),
        "or" to listOf("", "e"), "ors" to listOf("", "e"), "ion" to listOf("", "e"), "ions" to listOf("", "e"), "ive" to listOf("", "e"), "al" to listOf("", "e"), "ly" to listOf("", "le"), "able" to listOf("", "e"),
        "ness" to listOf(""), "less" to listOf(""), "ment" to listOf(""), "ity" to listOf("", "e"), "ization" to listOf("", "e"), "ize" to listOf("", "e", "y"),
    )
    private val DOUBLING = setOf("ed", "ing", "er", "ers")
    private val PREFIXES = listOf("un", "re", "non", "pre", "sub", "auto", "multi", "over", "under", "dis", "mis", "inter")
}
