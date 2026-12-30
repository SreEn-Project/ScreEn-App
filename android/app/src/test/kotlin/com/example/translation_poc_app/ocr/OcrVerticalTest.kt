package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

/** 상자는 일본어 세로쓰기 화면을 ML Kit이 읽은 값이다. */
class OcrVerticalTest {

    private val columns = listOf(Box(377, 328, 433, 839), Box(468, 334, 520, 1038), Box(559, 326, 609, 1068), Box(651, 332, 697, 1064))

    @Test
    fun `열을 가로질러 읽은 줄을 알아본다`() {
        assertTrue(OcrVertical.crosses(Box(384, 327, 606, 374), columns))
        assertTrue(OcrVertical.crosses(Box(388, 380, 513, 422), columns))
        assertTrue(OcrVertical.crosses(Box(562, 1026, 688, 1071), columns))
    }

    @Test
    fun `열 위의 제목과 열 하나에만 걸친 줄은 그대로 둔다`() {
        assertFalse(OcrVertical.crosses(Box(377, 240, 697, 300), columns))
        assertFalse(OcrVertical.crosses(Box(420, 900, 540, 940), columns.take(1)))
        assertFalse(OcrVertical.crosses(columns[0], columns))
    }

    @Test
    fun `서로 겹친 긴 상자는 넓이를 두 번 세지 않고 열로 보지 않는다`() {
        val line = Box(100, 300, 700, 340)
        // 비스듬한 워터마크처럼 겹친 상자 둘: 실제로 덮은 넓이는 42%
        assertFalse(OcrVertical.crosses(line, listOf(Box(100, 0, 300, 600), Box(150, 0, 350, 600))))
        // 절반 넘게 덮어도 서로 겹쳤으면 나란한 열이 아니다
        assertFalse(OcrVertical.crosses(line, listOf(Box(100, 0, 400, 600), Box(150, 0, 500, 600))))
        assertTrue(OcrVertical.crosses(line, listOf(Box(100, 0, 300, 600), Box(320, 0, 520, 600))))
    }

    @Test
    fun `가로지른 줄만 빼고 블록 글자를 다시 만든다`() {
        val boxes = mapOf("熱い朝" to Box(384, 327, 606, 374), "熱いお茶を一杯飲んだ。" to columns[0], "いている。茶屋の前で" to columns[1], "朝の空気は冷たく、" to columns[2])
        val lines = boxes.keys.map { OcrLine(it, null, 0.6f) }

        val kept = OcrVertical.dropCrossing(listOf(OcrBlock(lines.joinToString("\n") { it.text }, null, lines, "ja"))) { boxes[it.text] }

        assertEquals("熱いお茶を一杯飲んだ。\nいている。茶屋の前で\n朝の空気は冷たく、", kept.single().text)
    }

    @Test
    fun `글자 사이 빈 자리를 따라 열을 고르게 나눈다`() {
        // 너비 40, 글자 간격 44(글자 38 + 빈 자리 6)인 열 다섯 글자. 위에 빈 자리 3.
        val ink = FloatArray(3 + 44 * 5 + 20) { y -> if (y >= 3 && y < 3 + 44 * 5 && (y - 3) % 44 < 38) 0.4f else 0f }

        val cuts = OcrVertical.cells(ink, 40)!!

        assertEquals(5, cuts.size - 1)
        assertTrue(cuts.zipWithNext().all { (a, b) -> b - a in 43..45 })
    }

    @Test
    fun `빈 자리가 없으면 나누지 않는다`() {
        assertEquals(null, OcrVertical.cells(FloatArray(300) { 0.4f }, 40))
    }

    @Test
    fun `글자 수가 맞을 때 글자만 바꾸고 부호는 그대로 둔다`() {
        assertEquals("熱いお茶を一杯飲んだ。", OcrVertical.mergeColumn("熱いお茶を一杯駅んだ。", "熱いお茶を一杯飲んだ'", 11))
        assertEquals(null, OcrVertical.mergeColumn("熱いお茶", "熱お茶", 4))
    }
}
