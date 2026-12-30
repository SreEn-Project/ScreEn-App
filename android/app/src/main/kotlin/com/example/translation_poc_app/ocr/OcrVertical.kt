package com.example.translation_poc_app.ocr

/** 세로쓰기 열을 가로질러 잘못 읽은 줄을 거르고, 열을 글자마다 나눠 다시 읽을 수 있게 한다 (Q04). Android 의존 없음. */
object OcrVertical {

    /** 가로 줄의 이 비율 이상이 세로 열들 위에 있으면 열의 글자를 옆으로 이어 읽은 것이다. */
    const val CROSSED_SHARE = 0.5f

    /** 줄이 세로쓰기 열인가: 폭보다 훨씬 길고 글자가 셋 이상. */
    fun isColumn(box: Box, text: String): Boolean = box.height > box.width * 1.5f && text.count { !it.isWhitespace() } >= 3

    /** 가로 줄 [box]가 세로 열 둘 이상에 걸쳐 있고 대부분 그 위에 있는가. */
    fun crosses(box: Box, columns: List<Box>): Boolean {
        if (box.height >= box.width) return false
        val covered = columns.map { Box(maxOf(box.left, it.left), maxOf(box.top, it.top), minOf(box.right, it.right), minOf(box.bottom, it.bottom)) }
            .filter { it.width > 0 && it.height > 0 }
        // 나란한 열이면 서로 겹치지 않는다. 겹친 상자들(비스듬한 워터마크 등)은 열로 보지 않는다.
        if (covered.size < 2 || covered.maxOf { it.left } < covered.minOf { it.right }) return false
        // 겹친 넓이를 두 번 세지 않게 세로 띠마다 가장 높은 것만 센다.
        val area = covered.flatMap { listOf(it.left, it.right) }.distinct().sorted().zipWithNext().sumOf { (left, right) ->
            (right - left).toLong() * (covered.filter { it.left <= left && it.right >= right }.maxOfOrNull { it.height } ?: 0)
        }
        return area >= box.width.toLong() * box.height * CROSSED_SHARE
    }

    /** ML Kit은 세로 열을 바르게 읽고도 이웃한 열의 글자를 옆으로 이어 한 번 더 읽는다("熱い朝"). 그런 줄을 뺀다. */
    fun dropCrossing(
        blocks: List<OcrBlock>,
        boxOf: (OcrLine) -> Box? = { l -> l.bounds?.let { Box(it.left, it.top, it.right, it.bottom) } },
    ): List<OcrBlock> {
        val columns = blocks.flatMap { it.lines }.filter { it.confidence >= OcrSelection.MISREAD_CONFIDENCE }
            .mapNotNull { l -> boxOf(l)?.takeIf { isColumn(it, l.text) } }
        if (columns.size < 2) return blocks
        return blocks.mapNotNull { block ->
            val lines = block.lines.filterNot { l -> boxOf(l)?.let { crosses(it, columns) } == true }
            when {
                lines.isEmpty() -> null
                lines.size == block.lines.size -> block
                else -> block.copy(text = lines.joinToString("\n") { it.text }, lines = lines)
            }
        }
    }

    /** 자른 자리의 잉크 비율 평균이 이보다 크면 글자를 가른 것이라 나누지 않는다. */
    const val MAX_CUT_INK = 0.05f

    /** 글자 간격을 찾는 범위 (열 너비 대비). */
    private const val MIN_PITCH = 0.85f
    private const val MAX_PITCH = 1.35f

    /**
     * 세로 열을 글자마다 나눌 자리 (첫 글자 위 ~ 마지막 글자 아래). 글자 크기가 고르다고 보고, 자르는 자리에 잉크가 가장 적은 간격을 찾는다.
     * [ink]는 열의 가로 한 줄마다 바탕과 다른 픽셀의 비율, [width]는 열 너비. 고른 간격이 없으면 null.
     */
    fun cells(ink: FloatArray, width: Int): List<Int>? {
        var best: List<Int>? = null
        var bestInk = MAX_CUT_INK
        val end = ink.indexOfLast { it > 0f }
        var pitch = width * MIN_PITCH
        while (pitch <= width * MAX_PITCH) {
            for (start in 0..width / 8) {
                val cuts = generateSequence(start.toFloat()) { it + pitch }.map { it.toInt() }.takeWhile { it <= end }.toList()
                if (cuts.size < 3) continue
                val mean = cuts.sumOf { ink[it].toDouble() }.toFloat() / cuts.size
                if (mean < bestInk) {
                    bestInk = mean
                    best = cuts + (cuts.last() + pitch.toInt())
                }
            }
            pitch += 0.25f
        }
        return best
    }

    /**
     * 가로로 늘어놓아 다시 읽은 [read]로 고친 열의 글. [count]는 나눈 글자 수. 글자 수가 맞지 않으면 null.
     * 세로쓰기의 문장부호는 자리가 달라 잘못 읽히므로, 글자끼리만 바꾸고 부호는 [original]을 따른다.
     */
    fun mergeColumn(original: String, read: String, count: Int): String? {
        val old = original.filter { !it.isWhitespace() }
        val new = read.filter { !it.isWhitespace() }
        if (new.length != count || old.length != count) return null
        return buildString { for (i in old.indices) append(if (old[i].isLetter() && new[i].isLetter()) new[i] else old[i]) }
    }
}
