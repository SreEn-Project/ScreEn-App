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

    /** 한 번에 "다시 읽을" 줄 수 상한 (시간 상한). 이미 믿을 만해 바로 살리는 줄은 비용이 없어 세지 않는다 (#232). */
    const val MAX_CANDIDATES = 6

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

    /** 한 글자가 한 단어일 수 있는 한중일은 2자부터 다시 읽는다 (#232). */
    private fun minLettersFor(text: String): Int =
        if (text.any { it.code >= 0x2E80 || it.code in 0x1100..0x11FF }) 2 else MIN_LETTERS

    class Candidate(val line: OcrLine, val language: String)

    /** [raw] 중 [isKept]가 아닌(버려진) 줄 가운데 살려 볼 만한 줄. 바로 살릴 줄은 전부, 다시 읽을 줄은 믿음직한 것부터 [MAX_CANDIDATES]개. */
    fun candidates(raw: List<OcrBlock>, isKept: (OcrLine) -> Boolean): List<Candidate> =
        raw.flatMap { block -> block.lines.map { Candidate(it, block.language) } }
            .filter { c ->
                val line = c.line
                !isKept(line) &&
                    line.bounds != null &&
                    line.confidence >= MIN_ORIGINAL_CONFIDENCE &&
                    line.text.count { Character.isLetter(it) } >= minLettersFor(line.text) &&
                    lettersShare(line.text) >= MIN_LETTER_SHARE &&
                    line.bounds.height() >= MIN_HEIGHT_PX
            }
            .sortedByDescending { it.line.confidence }
            .let { sorted ->
                // 단어표처럼 믿을 만한 짧은 줄이 수십 개인 화면에서, 상한 때문에 일부만 살아나던 문제 (#232).
                val (direct, reread) = sorted.partition { trusted(it.line) }
                direct + reread.take(MAX_CANDIDATES)
            }

    /** 줄 높이([heightPx], 입력 픽셀)에 맞는 확대 배율. */
    fun upscaleFor(heightPx: Int): Float = (TARGET_HEIGHT_PX / maxOf(heightPx, 1)).coerceIn(MIN_UP, MAX_UP)

    /** 이미 믿을 만해서 다시 읽지 않고 살릴 줄. */
    fun trusted(line: OcrLine): Boolean = line.confidence >= TRUST_ORIGINAL

    /** 다시 읽은 줄을 살릴지: 신뢰도가 기준 이상이고 원래보다 크게 떨어지지 않고(0.05) 글자가 있어야 한다. */
    fun accept(original: OcrLine, reread: OcrLine?): Boolean =
        reread != null &&
            reread.confidence >= ACCEPT_CONFIDENCE &&
            reread.confidence >= original.confidence - 0.05f &&
            reread.text.count { Character.isLetter(it) } >= 2 &&
            // 잘라 낸 자리에 이웃 줄까지 들어와 여러 줄이 한 줄로 붙은 경우는 버린다.
            reread.text.length <= original.text.length * 2 + 4
}
