package com.example.translation_poc_app.ocr

import android.graphics.Rect
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** 실제 웹 페이지에서 나온 묶기 문제 (Q20 · Q21). 상자는 그때 화면에 놓인 막의 자리와 화면 그림에서 잰 값이다. */
class OcrWebPagesTest {

    private fun line(text: String, l: Int, t: Int, r: Int, b: Int, confidence: Float = 0.9f) = OcrLine(text, Rect(l, t, r, b), confidence)

    private fun block(vararg lines: OcrLine) = OcrBlock(
        lines.joinToString("\n") { it.text },
        Rect(lines.minOf { it.bounds!!.left }, lines.minOf { it.bounds!!.top }, lines.maxOf { it.bounds!!.right }, lines.maxOf { it.bounds!!.bottom }),
        lines.toList(), "und",
    )

    private fun merged(vararg blocks: OcrBlock) = OcrBlockMerger.merge(blocks.toList()).map { it.text }

    private val german = arrayOf(
        line("Der MICKE Schreibtisch ist so kompakt,", 160, 2081, 848, 2132),
        line("dass er sich selbst in der kleinsten Nische", 157, 2143, 871, 2180),
        line("wohl fühlt. Feierabend? Einfach Tür zu und", 181, 2192, 888, 2238),
        line("die Work-Life-Balance genießen!", 157, 2251, 713, 2297),
    )

    @Test
    fun `줄마다 다른 인식기의 것이 뽑혀도 한 문단으로 묶는다`() {
        // 세 인식기가 같은 문단을 읽고, 줄마다 신뢰도가 가장 높은 인식기가 다르다
        val reads = (0..2).map { r -> listOf(block(*german.mapIndexed { i, l -> l.copy(confidence = if (i % 3 == r) 0.95f else 0.8f) }.toTypedArray())) }

        val fused = OcrLineFusion.fuse(reads, primary = 0).flatten().sortedBy { it.bounds!!.top }

        assertEquals(3, fused.size)
        assertEquals(listOf(german.joinToString("\n") { it.text }), OcrBlockMerger.merge(fused).map { it.text })
    }

    @Test
    fun `줄을 뺀 블록의 상자는 남은 줄에 맞춘다`() {
        val kept = OcrSelection.filterLowConfidence(listOf(block(line("@#", 0, 0, 900, 40, 0.1f), line("Hello world", 100, 60, 400, 100))))

        assertEquals(Rect(100, 60, 400, 100), kept.single().bounds)
    }

    @Test
    fun `옆 단의 글이 사이에 끼어도 같은 단의 마지막 줄을 잇는다`() {
        val left = block(line("será difícil replicar en", 42, 1758, 487, 1801), line("Cuba el modelo de", 42, 1816, 410, 1859))
        val right = block(line("concluyen que el", 560, 1762, 895, 1805), line("ataque de EE.UU. a", 560, 1820, 940, 1863))
        val last = block(line("Venezuela", 42, 1874, 257, 1917))

        assertEquals(listOf(left.text + "\nVenezuela", right.text), merged(left, right, last))
    }

    @Test
    fun `두 줄짜리 본문 위의 짧은 제목은 따로 둔다`() {
        val title = block(line("暴雨预警", 74, 480, 236, 522))
        val body = block(line("中午到下午6点预计降雨40毫米，请不要走河边地势较低", 82, 541, 984, 576), line("的道路。", 82, 595, 213, 633))

        assertEquals(listOf(title.text, body.text), merged(title, body))
    }

    @Test
    fun `첫 줄에 딸린 화살표 때문에 왼쪽이 어긋난 문단도 마지막 줄을 잇는다`() {
        val body = block(line("→ \"Cuba n'occupe plus la place qu'elle occupait", 59, 1062, 1000, 1115), line("autrefois\" : quels sont les liens entre la Russie,", 126, 1125, 1018, 1177), line("la Chine et l'île visée par des frappes", 126, 1190, 823, 1240))

        assertEquals(1, merged(body, block(line("américaines ?", 126, 1256, 397, 1295))).size)
    }

    @Test
    fun `제목 아래의 시각은 제목에 붙이지 않는다`() {
        assertEquals(
            listOf("たむけん双子誕生 妻は米国で出産", "31分前"),
            merged(block(line("たむけん双子誕生 妻は米国で出産", 168, 1394, 850, 1445)), block(line("31分前", 256, 1455, 350, 1496))),
        )
        // ML Kit이 처음부터 한 블록으로 준 경우
        assertEquals(
            listOf("蒙古认定11岁男孩为最高\n藏传佛教领袖 北京不满", "6小时前"),
            merged(block(line("蒙古认定11岁男孩为最高", 26, 1376, 506, 1426), line("藏传佛教领袖 北京不满", 26, 1440, 500, 1490), line("6小时前", 26, 1512, 180, 1556))),
        )
    }

    @Test
    fun `시각처럼 보이는 말이 든 본문은 그대로 잇는다`() {
        assertEquals(1, merged(block(line("この店が駅前に開店したのは今からおよそ", 40, 100, 900, 145)), block(line("3時間前のことです", 40, 165, 420, 210))).size)
        assertEquals(1, merged(block(line("The ferry left the old harbour about", 40, 100, 900, 145)), block(line("3 hours ago", 40, 160, 330, 205))).size)
    }

    private fun words(height: Int, vararg w: Triple<String, Int, Int>) = w.map { OcrWord(it.first, Box(it.second, 0, it.third, height)) }

    private fun split(words: List<OcrWord>) = OcrLineSplitter.split(words).map { g -> g.joinToString(" ") { it.text } }

    @Test
    fun `댓글 수와 시각은 다른 항목이다`() {
        assertEquals(listOf("コ181", "1時間前"), split(words(41, Triple("コ181", 170, 249), Triple("1時間前", 278, 377))))
        // ML Kit이 한 낱말("1213分前に更新")로 준 것: 글자 상자의 간격으로 가른다
        val symbols = words(41, Triple("1", 170, 179), Triple("2", 186, 200), Triple("1", 203, 212), Triple("3", 230, 243), Triple("分", 246, 272), Triple("前", 275, 300))
        assertEquals(listOf("121", "3分前"), OcrLineSplitter.splitNumbers(symbols).map { it.text })
        // 숫자 하나는 그대로
        assertEquals(1, OcrLineSplitter.splitNumbers(symbols.take(3)).size)
        // 한중일 글이 없는 줄의 숫자는 가르지 않는다 (전화번호 등)
        assertEquals(1, split(words(41, Triple("06", 0, 30), Triple("12", 48, 78), Triple("34", 96, 126))).size)
    }

    @Test
    fun `나란한 일본어 탭은 가르고 전각 띄어쓰기는 가르지 않는다`() {
        assertEquals(listOf("ヤフコメ", "エンタメ", "スポーツ"), split(words(40, Triple("ヤフコメ", 197, 328), Triple("エンタメ", 375, 505), Triple("スポーツ", 553, 683))))
        assertEquals(1, split(words(53, Triple("毎日引けるくじ", 98, 351), Triple("今すぐ挑戦", 392, 574))).size)
    }

    @Test
    fun `아이콘을 글자로 잘못 읽은 댓글 수는 번역할 글이 아니다`() {
        assertTrue(OcrCleaner.isNoiseLine("コ181"))
        assertTrue(OcrCleaner.isNoiseLine("口107"))
        assertTrue(!OcrCleaner.isNoiseLine("コーヒー2"))
    }
}
