package com.example.translation_poc_app.ocr

/**
 * 여러 인식기가 읽은 결과를 줄 자리마다 견줘 합친다. 화면 전체에서 인식기 하나만 고르면 여러 언어가 섞인 화면에서
 * 나머지 언어의 줄을 잃는다. 실측: 맞지 않는 인식기는 같은 자리를 신뢰도 0.3 이하로 읽거나 못 읽고, 로마자는 모두 똑같이 읽는다.
 */
object OcrLineFusion {

    /** 두 줄이 작은 쪽 넓이의 이 비율 이상 겹치면 같은 자리로 본다. */
    const val SAME_PLACE = 0.5f

    /** 다른 인식기가 이만큼은 더 잘 읽어야 바꾼다. 비슷하면 화면 전체를 가장 잘 읽은 쪽을 따라 문단이 쪼개지지 않게 한다. */
    const val SWITCH_MARGIN = 1.05f

    /**
     * 중국어 간체를 일본어 인식기가 닮은 일본 한자로 읽는 일이 있다(搜索结果 → 捜索結果). 일본어 문자표에 없는 한자를 읽어 낸 결과는
     * 간체를 알아본 것이므로 이만큼 더 쳐준다. 가나가 있는 줄은 중국어 인식기가 거의 못 읽어 뒤집히지 않는다.
     */
    const val SIMPLIFIED_BONUS = 1.4

    private val japaneseCharset = java.nio.charset.Charset.forName("Shift_JIS")

    /** 일본어 문자표에 없는 한자(주로 간체)가 들어 있는가. */
    internal fun hasSimplifiedHan(text: String): Boolean {
        val encoder = japaneseCharset.newEncoder()
        return text.any { Character.UnicodeScript.of(it.code) == Character.UnicodeScript.HAN && !encoder.canEncode(it) }
    }

    private class Item(val read: Int, val line: OcrLine, val box: Box)

    /**
     * [reads]는 인식기별 원본 블록, [primary]는 화면 전체를 가장 잘 읽은 인식기의 순서. 인식기별로 살아남은 블록을 돌려준다.
     * 자리마다 (글자 수 × 신뢰도) 합이 가장 큰 인식기의 줄만 남긴다. 합으로 견주므로 한 줄의 일부만 읽은 조각이 온전한 줄을 밀어내지 않는다.
     */
    fun fuse(
        reads: List<List<OcrBlock>>,
        primary: Int,
        boxOf: (OcrLine) -> Box? = { l -> l.bounds?.let { Box(it.left, it.top, it.right, it.bottom) } },
    ): List<List<OcrBlock>> {
        if (reads.size < 2) return reads
        val items = reads.flatMapIndexed { r, blocks -> blocks.flatMap { it.lines }.mapNotNull { l -> boxOf(l)?.let { Item(r, l, it) } } }
        val parent = IntArray(items.size) { it }
        fun root(i: Int): Int {
            var x = i
            while (parent[x] != x) x = parent[x]
            parent[i] = x
            return x
        }
        for (i in items.indices) for (j in i + 1 until items.size) {
            if (items[i].read != items[j].read && samePlace(items[i].box, items[j].box)) parent[root(i)] = root(j)
        }
        val kept = java.util.Collections.newSetFromMap(java.util.IdentityHashMap<OcrLine, Boolean>())
        for (group in items.indices.groupBy(::root).values) {
            val scores = group.map { items[it] }.groupBy { it.read }.mapValues { (_, g) -> g.sumOf { score(it.line) } }
            val best = scores.maxBy { it.value }
            val own = scores[primary]
            val winner = if (own != null && best.value < own * SWITCH_MARGIN) primary else best.key
            group.map { items[it] }.filter { it.read == winner }.forEach { kept.add(it.line) }
        }
        // 자리를 모르는 줄은 견줄 수 없으니 가장 잘 읽은 인식기의 것만 남긴다.
        return reads.mapIndexed { r, blocks ->
            blocks.mapNotNull { block ->
                val lines = block.lines.filter { it in kept || (r == primary && boxOf(it) == null) }
                when {
                    lines.isEmpty() -> null
                    lines.size == block.lines.size -> block
                    else -> block.copy(text = lines.joinToString("\n") { it.text }, lines = lines)
                }
            }
        }
    }

    private fun score(line: OcrLine): Double =
        line.text.count { !it.isWhitespace() } * line.confidence * if (hasSimplifiedHan(line.text)) SIMPLIFIED_BONUS else 1.0

    private fun samePlace(a: Box, b: Box): Boolean {
        val w = minOf(a.right, b.right) - maxOf(a.left, b.left)
        val h = minOf(a.bottom, b.bottom) - maxOf(a.top, b.top)
        if (w <= 0 || h <= 0) return false
        val smaller = minOf(a.width.toLong() * a.height, b.width.toLong() * b.height)
        return w.toLong() * h >= smaller * SAME_PLACE
    }
}
