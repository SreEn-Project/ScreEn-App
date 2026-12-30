package com.example.translation_poc_app.ocr

/** 한 줄 안의 낱말 하나: 글자와 위치. */
data class OcrWord(val text: String, val box: Box)

/**
 * 가로로 멀리 떨어진 낱말을 다른 줄로 가른다 (#213). ML Kit은 홈 화면 앱 이름처럼 나란히 놓인 별개의 글자를
 * 한 줄로 묶기도 한다. 낱말 사이 간격이 줄 높이에 견줘 크게 벌어지면 서로 다른 항목으로 본다. Android 의존 없음.
 */
object OcrLineSplitter {

    /** 낱말 사이 간격이 줄 높이의 이 배수 이상이면 다른 항목이다 (보통 낱말 간격은 0.3배 안팎). */
    const val MIN_GAP_RATIO = 1.2f

    /** [words](왼쪽에서 오른쪽 순서)를 간격 · 문자 체계 + 글자 크기로 가른 덩어리. 낱말이 없으면 빈 목록. */
    fun split(words: List<OcrWord>, gapRatio: Float = MIN_GAP_RATIO): List<List<OcrWord>> {
        if (words.isEmpty()) return emptyList()
        val height = words.map { it.box.height }.filter { it > 0 }.sorted().let { if (it.isEmpty()) 0 else it[it.size / 2] }
        if (height <= 0 || words.size < 2) return listOf(words)
        val gaps = (1 until words.size).map { words[it].box.left - words[it - 1].box.right }
        // 간격이 3개 이상이면 이 줄의 간격 분포를 본다: 모두 고르게 넓으면 양쪽 정렬 문장일 수 있어 더 높은 기준을 쓴다.
        val median = if (gaps.size >= 3) gaps.sorted()[gaps.size / 2].coerceAtLeast(1) else null
        val cjk = words.any { w -> w.text.any(::isKanaOrHan) }
        // 탭 줄은 벌어진 곳이 둘 이상이고 항목마다 대문자로 시작한다. 문장은 한 곳만 0.9배 넘게 벌어지기도 한다 (Q20).
        val tabs = if (median == null) emptyList() else (1 until words.size).filter { i ->
            gaps[i - 1] >= maxOf(median * TAB_OUTLIER_RATIO, height * LATIN_TAB_GAP_RATIO)
        }.takeIf { cuts -> cuts.size >= 2 && cuts.all { words[it].text.firstOrNull()?.isUpperCase() == true } }.orEmpty()
        val groups = mutableListOf(mutableListOf(words.first()))
        for (i in 1 until words.size) {
            val gap = gaps[i - 1]
            val threshold = when {
                cjk && numberMeetsNumber(words[i - 1].text, words[i].text) -> height * NUMBER_GAP_RATIO
                // 일본어 · 중국어는 낱말을 띄어 쓰지 않는다. 전각 띄어쓰기보다 넓으면 탭 · 메뉴 항목이다.
                words[i - 1].text.length > 1 && words[i].text.length > 1 && isKanaOrHan(words[i - 1].text.last()) && isKanaOrHan(words[i].text.first()) -> height * TAB_GAP_RATIO
                median == null -> height * gapRatio
                gap >= median * OUTLIER_RATIO -> height * gapRatio
                else -> height * UNIFORM_GAP_RATIO
            }
            if (gap >= threshold || i in tabs || scriptBreak(words[i - 1], words[i])) groups += mutableListOf(words[i]) else groups.last() += words[i]
        }
        return groups
    }

    /**
     * 일본어 · 중국어 줄에서 숫자와 숫자 사이가 줄 높이의 이 배수 이상이면 다른 항목이다 ("181" "1時間前", Q20).
     * 실측: 댓글 수와 시각 사이는 0.44~0.7배, 한 숫자 안의 글자 사이는 0.2배 이하.
     */
    const val NUMBER_GAP_RATIO = 0.35f

    /** 일본어 · 중국어 낱말 사이가 줄 높이의 이 배수 이상이면 다른 항목이다. 실측: 탭 사이는 1.17배, 전각 띄어쓰기는 0.77배 (Q20). */
    const val TAB_GAP_RATIO = 1f

    private fun numberMeetsNumber(a: String, b: String) = a.lastOrNull()?.isDigit() == true && b.firstOrNull()?.isDigit() == true

    private fun isKanaOrHan(c: Char): Boolean = when (Character.UnicodeScript.of(c.code)) {
        Character.UnicodeScript.HIRAGANA, Character.UnicodeScript.KATAKANA, Character.UnicodeScript.HAN -> true
        else -> c == 'ー'
    }

    /**
     * ML Kit이 "121"과 "3分前"을 한 낱말("1213分前")로 주기도 한다. 낱말의 글자([symbols])를 보고 숫자 사이가 벌어진 곳에서 나눈다 (Q20).
     * 나란한 탭("ヤフコメ" "エンタメ")을 한 낱말로 주기도 해 글자 사이가 [TAB_GAP_RATIO] 이상 벌어진 곳에서도 나눈다. 글자마다 벌려 쓴 제목은 두고, 나눌 곳이 없으면 낱말 하나다.
     */
    fun splitWord(symbols: List<OcrWord>): List<OcrWord> {
        if (symbols.isEmpty()) return emptyList()
        val height = symbols.maxOf { it.box.height }
        fun gapBefore(i: Int) = symbols[i].box.left - symbols[i - 1].box.right
        val tabs = (1 until symbols.size).filter { i ->
            symbols[i - 1].text.lastOrNull()?.let(::isKanaOrHan) == true && symbols[i].text.firstOrNull()?.let(::isKanaOrHan) == true && gapBefore(i) >= height * TAB_GAP_RATIO
        }.takeIf { cuts -> (listOf(0) + cuts + symbols.size).zipWithNext { a, b -> b - a }.all { it > 1 } }.orEmpty()
        val groups = mutableListOf(mutableListOf(symbols.first()))
        for (i in 1 until symbols.size) {
            val number = numberMeetsNumber(symbols[i - 1].text, symbols[i].text) && gapBefore(i) >= height * NUMBER_GAP_RATIO
            if (number || i in tabs) groups += mutableListOf(symbols[i]) else groups.last() += symbols[i]
        }
        return groups.map { g ->
            OcrWord(g.joinToString("") { it.text }, Box(g.minOf { it.box.left }, g.minOf { it.box.top }, g.maxOf { it.box.right }, g.maxOf { it.box.bottom }))
        }
    }

    /**
     * 한 줄에 간격이 3개 이상일 때, 간격이 고르면(양쪽 정렬 문장처럼 모두 넓은 경우) 이 배수 이상이어야 가른다 (#224).
     * 다른 간격보다 튀는 간격([OUTLIER_RATIO] 이상)만 [MIN_GAP_RATIO]로 가른다.
     */
    const val UNIFORM_GAP_RATIO = 2.5f

    /** 간격 중간값의 이 배수 이상이면 튀는 간격이다. */
    const val OUTLIER_RATIO = 2.5f

    /** 로마자 탭 사이로 볼 간격: 중간값의 [TAB_OUTLIER_RATIO]배, 줄 높이의 [LATIN_TAB_GAP_RATIO]배 이상. 실측: 프랑스어 탭 사이는 1.06배 이상, 낱말 사이는 0.4배 (Q20). */
    const val TAB_OUTLIER_RATIO = 2f
    const val LATIN_TAB_GAP_RATIO = 0.9f

    /** 이웃한 낱말의 문자 체계(한글 · 가나 · 한자 / 로마자)가 바뀌면 다른 덩어리다 (#222). 영어 덩어리는 영어대로 번역하고 한글 덩어리는 목표 언어라 그대로 둔다. */
    private fun scriptBreak(a: OcrWord, b: OcrWord): Boolean {
        val ka = OcrScriptSplitter.kindOf(a.text)
        val kb = OcrScriptSplitter.kindOf(b.text)
        return ka != null && kb != null && ka != kb
    }
}
