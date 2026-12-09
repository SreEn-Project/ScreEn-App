package com.example.translation_poc_app.ocr

/**
 * 다시 읽기 판단 (#211). 첫 인식이 빈약하거나 글자가 작거나 신뢰도가 낮으면 흑백 · 대비 보정 + 확대해
 * 한 번 더 읽고 더 나은 쪽을 쓴다. Android 의존 없음 (비트맵 처리는 [ScreenTextRecognizer]가 한다).
 */
object OcrRetryPlan {

    /** 글자 높이(px, 인식 입력 기준)가 이보다 작으면 확대해 읽을 만하다. ML Kit 권장은 글자 높이 16px 이상. */
    const val SMALL_TEXT_HEIGHT = 20f

    /** 확대한 이미지의 긴 변 상한(px). 메모리와 시간을 지킨다. */
    const val MAX_UPSCALED_SIDE = 3000

    /** 확대 배율의 상한. */
    const val MAX_UPSCALE = 2f

    /** 글자 가중 평균 신뢰도가 이보다 낮으면 다시 읽어 본다. */
    const val LOW_CONFIDENCE = 0.85f

    /** 처음부터 읽는 확대 배율 (#211). 기기 실측(7개 화면)에서 글자 수 +0~22%, 시간은 비슷했다. */
    const val DEFAULT_UPSCALE = 1.5f

    /** 처음 읽을 때의 확대 배율. 확대한 긴 변이 [MAX_UPSCALED_SIDE]를 넘으면 1. */
    fun firstUpscale(width: Int, height: Int): Float =
        if (maxOf(width, height) * DEFAULT_UPSCALE <= MAX_UPSCALED_SIDE) DEFAULT_UPSCALE else 1f

    /** 줄 높이의 중앙값 (인식 입력 기준 px). 높이를 모르는 줄은 세지 않는다. 줄이 없으면 null. */
    fun medianLineHeight(blocks: List<OcrBlock>, heightOf: (OcrLine) -> Int? = { it.bounds?.height() }): Float? {
        val heights = blocks.flatMap { it.lines }.mapNotNull(heightOf).filter { it > 0 }.sorted()
        if (heights.isEmpty()) return null
        val mid = heights.size / 2
        return if (heights.size % 2 == 1) heights[mid].toFloat() else (heights[mid - 1] + heights[mid]) / 2f
    }

    /** 글자 가중 평균 신뢰도. 글자가 없으면 0. */
    fun meanConfidence(blocks: List<OcrBlock>): Float {
        var chars = 0
        var weighted = 0.0
        for (block in blocks) for (line in block.lines) {
            val n = line.text.count { !it.isWhitespace() }
            chars += n
            weighted += n * line.confidence
        }
        return if (chars == 0) 0f else (weighted / chars).toFloat()
    }

    /**
     * 확대해 다시 읽을 때의 배율. 다시 읽을 필요가 없거나 더 키울 수 없으면 1.
     * [medianHeight]는 첫 인식의 줄 높이 중앙값(입력 픽셀, 없으면 null).
     * 읽은 글자가 너무 적거나 신뢰도가 낮은데 글자가 작을 때(또는 높이를 모를 때)만 키운다.
     */
    fun upscaleFor(rawBlocks: List<OcrBlock>, medianHeight: Float?, width: Int, height: Int): Float {
        val room = MAX_UPSCALED_SIDE.toFloat() / maxOf(width, height)
        val limit = minOf(MAX_UPSCALE, room)
        if (limit < 1.2f) return 1f // 키울 여지가 거의 없다
        val sparse = OcrSelection.charCount(rawBlocks) < OcrSelection.MIN_TRUSTED_CHARS
        val shaky = meanConfidence(rawBlocks) < LOW_CONFIDENCE
        if (!sparse && !shaky) return 1f
        if (medianHeight == null) return limit // 못 읽었으면 글자가 얼마나 작은지도 모른다
        if (medianHeight >= SMALL_TEXT_HEIGHT) return 1f
        // 글자 높이를 권장 크기쯤으로: 필요한 만큼만, 상한 안에서.
        return (SMALL_TEXT_HEIGHT * 1.2f / maxOf(medianHeight, 1f)).coerceIn(1.2f, limit)
    }

    /** 두 번째 읽기(확대 · 대비 보정)를 쓸지. 점수가 확실히 높을 때만 바꾼다 (잡음을 새로 읽은 경우 방지). */
    fun preferRetry(first: OcrResult, retry: OcrResult): Boolean =
        OcrSelection.score(retry) > OcrSelection.score(first) * 1.1f
}
