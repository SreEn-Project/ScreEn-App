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
    fun `내려오는 글자가 없어 상자가 낮은 마지막 줄도 앞 줄들과 간격이 같으면 잇는다`() {
        val pope = block(line("Le souverain pontife, de nationalité américaine, a", 46, 688, 1013, 730), line("également appelé au \"respect de la souveraineté", 44, 749, 996, 799), line("nationale\", deux jours après les frappes des Etats-", 57, 814, 1012, 856))
        assertEquals(1, merged(pope, block(line("Unis sur l'île.", 45, 882, 281, 911))).size)
        val cuba = block(line("→ \"Cuba n'occupe plus la place qu'elle occupait", 61, 1067, 1008, 1116), line("autrefois\" : quels sont les liens entre la Russie,", 128, 1134, 1016, 1172), line("la Chine et l'ile visée par des frappes", 128, 1191, 830, 1235))
        assertEquals(1, merged(cuba, block(line("américaines ?", 128, 1261, 395, 1290))).size)
        val trump = block(line("Por qué a Trump le", 44, 1705, 426, 1748), line("será difícil replicar en", 57, 1757, 485, 1804), line("Cuba el modelo de", 44, 1823, 414, 1854))
        // 그 아래 날짜는 간격이 달라 따로 둔다
        assertEquals(listOf(trump.text + "\nVenezuela", "29 diciembre"), merged(trump, block(line("Venezuela", 42, 1879, 255, 1912)), block(line("29 diciembre", 44, 1957, 261, 1984))))
        val title = block(line("Cómo Marco Rubio, hijo de", 76, 965, 795, 1031), line("migrantes cubanos, influye en la", 42, 1054, 947, 1109), line("dura política de Trump hacia", 44, 1132, 852, 1187), line("América Latina", 42, 1210, 478, 1258))
        assertEquals(2, merged(title, block(line("5 horas", 44, 1306, 166, 1333))).size)
    }

    @Test
    fun `소문자로 이어지는 제목 둘째 줄은 상자 높이가 달라도 잇는다`() {
        val parts = arrayOf(block(line("Activez les notifications franceinfo et", 43, 1777, 895, 1813)), block(line("ne manquez rien de l'actualité", 45, 1835, 728, 1890)))
        assertEquals(1, merged(*parts).size)
    }

    @Test
    fun `댓글 수와 이름표가 앞에 붙은 시각 줄은 위아래 제목과 묶지 않는다`() {
        assertEquals(3, merged(block(line("グッチの社内会議流出 反発広がる", 174, 1105, 845, 1147), line("441+解説1時間前", 170, 1167, 512, 1200), line("日本レコード大賞みんなの反応", 177, 1252, 805, 1294))).size)
    }

    @Test
    fun `로마자 탭은 낱말 간격보다 훨씬 넓은 곳에서 가른다`() {
        val menu = words(32, Triple("Frappes", 56, 185), Triple("américaines", 197, 404), Triple("à", 416, 434), Triple("Cuba", 448, 536), Triple("Cyberattaques", 571, 823), Triple("Guerre", 857, 970), Triple("en", 982, 1021), Triple("Uk", 1035, 1079))
        assertEquals(listOf("Frappes américaines à Cuba", "Cyberattaques", "Guerre en Uk"), split(menu))
        // 한 곳만 벌어진 문장은 탭이 아니다. 낱말 자리는 줄 상자(실측)와 벌어진 곳(39px · 35px)에 맞춰 나눈 것
        val french = words(42, Triple("Jusqu'à", 90, 205), Triple("40", 219, 254), Triple("mm", 268, 320), Triple("attendus", 334, 476), Triple("entre", 490, 573), Triple("midi", 612, 680), Triple("et", 694, 724), Triple("18", 738, 770), Triple("heures.", 784, 880), Triple("Évitez", 894, 979))
        assertEquals(1, split(french).size)
        assertEquals(1, split(words(38, Triple("orang", 565, 653), Triple("menaiki", 688, 815), Triple("212", 829, 880), Triple("anak", 894, 949))).size)
        // 대문자가 뒤따르거나 두 곳이 벌어져도, 둘 다가 아니면 문장으로 본다
        assertEquals(1, split(words(38, Triple("Wir", 0, 60), Triple("sahen", 72, 170), Triple("den", 182, 240), Triple("Hafen", 277, 370), Triple("gestern", 382, 500))).size)
        assertEquals(1, split(words(38, Triple("they", 0, 60), Triple("came", 97, 170), Triple("to", 182, 210), Triple("the", 222, 270), Triple("old", 307, 360), Triple("port", 372, 440))).size)
        // 마침표 뒤를 두 칸 띄운 문장
        assertEquals(1, split(words(32, Triple("It", 0, 20), Triple("rained.", 32, 120), Triple("We", 144, 180), Triple("went", 192, 260), Triple("home", 272, 350))).size)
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
        assertEquals(listOf("121", "3分前"), OcrLineSplitter.splitWord(symbols).map { it.text })
        // 숫자 하나는 그대로
        assertEquals(1, OcrLineSplitter.splitWord(symbols.take(3)).size)
        // 한중일 글이 없는 줄의 숫자는 가르지 않는다 (전화번호 등)
        assertEquals(1, split(words(41, Triple("06", 0, 30), Triple("12", 48, 78), Triple("34", 96, 126))).size)
    }

    @Test
    fun `나란한 일본어 탭은 가르고 전각 띄어쓰기는 가르지 않는다`() {
        assertEquals(listOf("ヤフコメ", "エンタメ", "スポーツ"), split(words(40, Triple("ヤフコメ", 197, 328), Triple("エンタメ", 375, 505), Triple("スポーツ", 553, 683))))
        assertEquals(1, split(words(53, Triple("毎日引けるくじ", 98, 351), Triple("今すぐ挑戦", 392, 574))).size)
    }

    @Test
    fun `한 낱말로 온 일본어 탭은 글자 상자의 간격으로 가른다`() {
        // 실측 글자 상자 (ML Kit 일본어 인식기)
        val tabs = words(
            33,
            Triple("ヤ", 197, 226), Triple("フ", 233, 259), Triple("コ", 268, 293), Triple("メ", 301, 327),
            Triple("エ", 375, 404), Triple("ン", 411, 439), Triple("タ", 443, 471), Triple("メ", 477, 504),
            Triple("ス", 553, 580), Triple("ポ", 586, 616), Triple("ー", 620, 649), Triple("ツ", 654, 682),
        )
        assertEquals(listOf("ヤフコメ", "エンタメ", "スポーツ"), split(OcrLineSplitter.splitWord(tabs)))
        // 글자마다 벌려 쓴 제목은 낱글자로 가르지 않는다
        val spaced = words(30, Triple("お", 0, 28), Triple("知", 70, 98), Triple("ら", 140, 168), Triple("せ", 210, 238))
        assertEquals(1, OcrLineSplitter.splitWord(spaced).size)
    }

    @Test
    fun `댓글 수가 붙어 천 분을 넘긴 시각은 번역하지 않는다`() {
        listOf("コ1213分前に更新", "中1804分前に更新", "口15740分前EW)").forEach { assertTrue(it, OcrCleaner.isNoiseLine(it)) }
        listOf("90分前", "4分前に更新", "口120分前", "1213分前に駅を出た人の話").forEach { assertTrue(it, !OcrCleaner.isNoiseLine(it)) }
    }

    @Test
    fun `아이콘을 글자로 잘못 읽은 댓글 수는 번역할 글이 아니다`() {
        assertTrue(OcrCleaner.isNoiseLine("コ181"))
        assertTrue(OcrCleaner.isNoiseLine("口107"))
        assertTrue(!OcrCleaner.isNoiseLine("コーヒー2"))
    }
}
