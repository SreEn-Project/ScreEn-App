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

    /** 이웃한 낱말의 문자 체계(한글 · 로마자)가 바뀌고 글자 높이가 이 배수 이상 다르면 가른다 (#223). 큰 영어 제목 옆의 작은 한글 풀이 같은 경우. */
    const val MIN_HEIGHT_RATIO = 1.25f

    /** [words](왼쪽에서 오른쪽 순서)를 간격 · 문자 체계 + 글자 크기로 가른 덩어리. 낱말이 없으면 빈 목록. */
    fun split(words: List<OcrWord>, gapRatio: Float = MIN_GAP_RATIO): List<List<OcrWord>> {
        if (words.isEmpty()) return emptyList()
        val height = words.map { it.box.height }.filter { it > 0 }.sorted().let { if (it.isEmpty()) 0 else it[it.size / 2] }
        if (height <= 0 || words.size < 2) return listOf(words)
        val groups = mutableListOf(mutableListOf(words.first()))
        for (i in 1 until words.size) {
            val gap = words[i].box.left - words[i - 1].box.right
            if (gap >= height * gapRatio || scriptBreak(words[i - 1], words[i])) groups += mutableListOf(words[i]) else groups.last() += words[i]
        }
        return groups
    }

    private fun scriptBreak(a: OcrWord, b: OcrWord): Boolean {
        val ka = OcrScriptSplitter.kindOf(a.text)
        val kb = OcrScriptSplitter.kindOf(b.text)
        if (ka == null || kb == null || ka == kb) return false
        val ha = a.box.height.toFloat()
        val hb = b.box.height.toFloat()
        if (ha <= 0f || hb <= 0f) return false
        return maxOf(ha, hb) / minOf(ha, hb) >= MIN_HEIGHT_RATIO
    }
}
