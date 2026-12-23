package com.example.translation_poc_app.ocr

/**
 * 그림 속 아주 작은 글자 거르기 (#178). 화면 높이에 견줘 글자 높이가 아주 작은 줄은 사진 · 로고 ·
 * 배경 무늬일 가능성이 높아 잡음 번역이 된다. 높이가 작을수록 더 높은 신뢰도를 요구하고,
 * 짧은 라틴 조각(기호 사이 한두 글자)은 신뢰도가 낮으면 뺀다. Android 의존 없음 (높이는 [heightOf]로 받는다).
 */
object OcrTinyTextFilter {

    /** 줄 높이가 화면 높이의 이 비율 미만이면 신뢰도와 상관없이 버린다 (2400px 화면에서 약 12px). */
    const val DROP_HEIGHT_RATIO = 0.005f

    /** 줄 높이가 이 비율 미만이면 [TINY_MIN_CONFIDENCE] 이상일 때만 남긴다 (2400px 화면에서 약 19px). */
    const val TINY_HEIGHT_RATIO = 0.008f
    const val TINY_MIN_CONFIDENCE = 0.85f

    /** 글자만으로 된 단어(공백 · 기호 · 숫자 없이 [WORD_MIN_LETTERS]자 이상, 한중일은 2자 이상)는 작아도 이 신뢰도면 남긴다 (#232). 단어표 · 목록의 단어가 빠지던 문제. */
    const val WORD_MIN_CONFIDENCE = 0.6f
    const val WORD_MIN_LETTERS = 3

    /** 한중일 글자 3자 이상은 이 신뢰도부터. 실측에서 맞게 읽은 작은 줄이 0.4대까지 내려가고, 다른 언어를 잘못 읽은 줄은 0.3 이하였다. */
    const val CJK_WORD_MIN_CONFIDENCE = 0.4f

    /** 라틴 글자만 있는 짧은 줄(이 글자 수 이하)은 [SHORT_MIN_CONFIDENCE] 미만이면 버린다. */
    const val SHORT_CHARS = 2
    const val SHORT_MIN_CONFIDENCE = 0.8f

    /** 버튼 · 표시에 흔한 두 글자 낱말은 [WORD_MIN_CONFIDENCE]부터 남긴다. 실측에서 "OK"가 0.63~0.71로 읽혀 늘 빠졌다. */
    private val SHORT_WORDS = setOf("OK", "Ok", "No", "NO", "On", "ON", "Go", "GO", "Up", "UP", "TV", "PC", "AM", "PM", "ID", "Hi", "My")

    fun filter(
        blocks: List<OcrBlock>,
        referenceHeight: Float,
        heightOf: (OcrLine) -> Int? = { it.bounds?.height() },
    ): List<OcrBlock> = blocks.mapNotNull { block ->
        val kept = block.lines.filter { keep(it, referenceHeight, heightOf(it)) }
        when {
            kept.isEmpty() -> null
            kept.size == block.lines.size -> block
            else -> block.copy(text = kept.joinToString("\n") { it.text }, lines = kept)
        }
    }

    private fun tinyMinConfidence(text: String): Float {
        val t = text.trim()
        // 어느 언어든 글자(문자)만으로 된 단어면 작아도 살린다. 한 글자가 한 단어인 한중일 글자는 2자부터 (#232).
        val allLetters = t.isNotEmpty() && t.all { Character.isLetter(it) }
        if (allLetters && t.length >= 3 && t.all { it.code >= 0x2E80 }) return CJK_WORD_MIN_CONFIDENCE
        val minLetters = if (t.any { it.code >= 0x2E80 || it.code in 0x1100..0x11FF }) 2 else WORD_MIN_LETTERS
        val plainWord = allLetters && t.length >= minLetters
        return if (plainWord) WORD_MIN_CONFIDENCE else TINY_MIN_CONFIDENCE
    }

    internal fun keep(line: OcrLine, referenceHeight: Float, height: Int?): Boolean {
        if (height != null && height > 0 && referenceHeight > 0f) {
            val ratio = height / referenceHeight
            if (ratio < DROP_HEIGHT_RATIO) return false
            if (ratio < TINY_HEIGHT_RATIO && line.confidence < tinyMinConfidence(line.text)) return false
        }
        val letters = line.text.filter { !it.isWhitespace() }
        if (letters.length <= SHORT_CHARS && letters.all { it.code < 0x2E80 } && line.confidence < (if (letters in SHORT_WORDS) WORD_MIN_CONFIDENCE else SHORT_MIN_CONFIDENCE)) {
            return false
        }
        return true
    }
}
