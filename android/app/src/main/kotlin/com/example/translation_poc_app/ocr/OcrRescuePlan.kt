package com.example.translation_poc_app.ocr

/**
 * 필터에서 버려질 줄 구하기 (#219). 신뢰도가 낮거나 글자가 작아 버려진 줄은 인식을 못 한 것처럼 보이므로,
 * 그 줄 영역만 잘라 더 확대해서 다시 읽고 믿을 만하게 읽히면 살린다. Android 의존 없음.
 */
object OcrRescuePlan {

    /** 신뢰도가 이보다 낮으면 잡음으로 보고 다시 읽지 않는다. */
    const val MIN_ORIGINAL_CONFIDENCE = 0.15f

    /** 글자(문자)가 이보다 적으면 다시 읽지 않는다. */
    const val MIN_LETTERS = 3

    /** 원래 신뢰도가 이 이상이면 크기 때문에만 버려진 줄이라 다시 읽지 않고 바로 살린다 (#225). 실측에서 살아난 줄 대부분이 0.78 이상이었다. */
    const val TRUST_ORIGINAL = 0.75f

    /** 한 번에 다시 읽을 줄 수 상한 (시간 상한). */
    const val MAX_CANDIDATES = 12

    /** 이보다 낮은 줄은 너무 작아서 확대해도 의미가 없다 (px, 인식 입력 기준). */
    const val MIN_HEIGHT_PX = 8

    /** 다시 읽은 신뢰도가 이 이상이어야 살린다. */
    const val ACCEPT_CONFIDENCE = 0.6f

    /** 확대 후 글자 높이 목표(px)와 배율 범위. */
    const val TARGET_HEIGHT_PX = 48f
    const val MIN_UP = 2f
    const val MAX_UP = 3f

    /** 공백을 뺀 글자 중 문자(글자) 비율이 이보다 낮은 줄은 기호 · 숫자투성이라 다시 읽지 않는다. */
    const val MIN_LETTER_SHARE = 0.4f

    private fun lettersShare(text: String): Float {
        val chars = text.filter { !it.isWhitespace() }
        return if (chars.isEmpty()) 0f else chars.count { Character.isLetter(it) }.toFloat() / chars.length
    }

    class Candidate(val line: OcrLine, val language: String)

    /** [raw] 중 [isKept]가 아닌(버려진) 줄 가운데 다시 읽어 볼 만한 줄. 믿음직한 것부터 [MAX_CANDIDATES]개. */
    fun candidates(raw: List<OcrBlock>, isKept: (OcrLine) -> Boolean): List<Candidate> =
        raw.flatMap { block -> block.lines.map { Candidate(it, block.language) } }
            .filter { c ->
                val line = c.line
                !isKept(line) &&
                    line.bounds != null &&
                    line.confidence >= MIN_ORIGINAL_CONFIDENCE &&
                    line.text.count { Character.isLetter(it) } >= MIN_LETTERS &&
                    lettersShare(line.text) >= MIN_LETTER_SHARE &&
                    line.bounds.height() >= MIN_HEIGHT_PX
            }
            .sortedByDescending { it.line.confidence }
            .take(MAX_CANDIDATES)

    /** 줄 높이([heightPx], 입력 픽셀)에 맞는 확대 배율. */
    fun upscaleFor(heightPx: Int): Float = (TARGET_HEIGHT_PX / maxOf(heightPx, 1)).coerceIn(MIN_UP, MAX_UP)

    /** 이미 믿을 만해서 다시 읽지 않고 살릴 줄. */
    fun trusted(line: OcrLine): Boolean = line.confidence >= TRUST_ORIGINAL

    /** 다시 읽은 줄을 살릴지: 신뢰도가 기준 이상이고 원래보다 크게 떨어지지 않고(0.05) 글자가 있어야 한다. */
    fun accept(original: OcrLine, reread: OcrLine?): Boolean =
        reread != null &&
            reread.confidence >= ACCEPT_CONFIDENCE &&
            reread.confidence >= original.confidence - 0.05f &&
            reread.text.count { Character.isLetter(it) } >= 2
}
