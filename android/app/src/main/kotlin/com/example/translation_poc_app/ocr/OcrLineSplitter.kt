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
        val groups = mutableListOf(mutableListOf(words.first()))
        for (i in 1 until words.size) {
            val gap = gaps[i - 1]
            val threshold = when {
                median == null -> height * gapRatio
                gap >= median * OUTLIER_RATIO -> height * gapRatio
                else -> height * UNIFORM_GAP_RATIO
            }
            if (gap >= threshold || scriptBreak(words[i - 1], words[i])) groups += mutableListOf(words[i]) else groups.last() += words[i]
        }
        return groups
    }

    /**
     * 한 줄에 간격이 3개 이상일 때, 간격이 고르면(양쪽 정렬 문장처럼 모두 넓은 경우) 이 배수 이상이어야 가른다 (#224).
     * 다른 간격보다 튀는 간격([OUTLIER_RATIO] 이상)만 [MIN_GAP_RATIO]로 가른다.
     */
    const val UNIFORM_GAP_RATIO = 2.5f

    /** 간격 중간값의 이 배수 이상이면 튀는 간격이다. */
    const val OUTLIER_RATIO = 2.5f

    /** 이웃한 낱말의 문자 체계(한글 · 가나 · 한자 / 로마자)가 바뀌면 다른 덩어리다 (#222). 영어 덩어리는 영어대로 번역하고 한글 덩어리는 목표 언어라 그대로 둔다. */
    private fun scriptBreak(a: OcrWord, b: OcrWord): Boolean {
        val ka = OcrScriptSplitter.kindOf(a.text)
        val kb = OcrScriptSplitter.kindOf(b.text)
        return ka != null && kb != null && ka != kb
    }
}
