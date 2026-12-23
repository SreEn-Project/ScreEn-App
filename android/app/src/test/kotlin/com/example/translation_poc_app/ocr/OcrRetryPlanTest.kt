package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class OcrRetryPlanTest {

    private fun block(text: String, confidence: Float) =
        OcrBlock(text, null, listOf(OcrLine(text, null, confidence)), "en")

    private fun result(vararg b: OcrBlock) = OcrResult(Script.LATIN, b.toList())

    @Test
    fun `줄 높이 중앙값`() {
        val blocks = listOf(block("a", 1f), block("b", 1f), block("c", 1f))
        val heights = mapOf("a" to 10, "b" to 30, "c" to 20)
        assertEquals(20f, OcrRetryPlan.medianLineHeight(blocks) { heights[it.text] }!!, 0.01f)
        assertNull(OcrRetryPlan.medianLineHeight(emptyList()))
    }

    @Test
    fun `잘 읽었으면 다시 읽지 않는다`() {
        val good = listOf(block("This is a long confident sentence", 0.95f))
        assertEquals(1f, OcrRetryPlan.upscaleFor(good, 12f, 900, 2000), 0f)
    }

    @Test
    fun `글자가 작고 신뢰도가 낮으면 확대한다`() {
        val shaky = listOf(block("This is a long uncertain sentence", 0.6f))
        val up = OcrRetryPlan.upscaleFor(shaky, 12f, 900, 2000)
        assertTrue(up > 1.2f && up <= OcrRetryPlan.MAX_UPSCALE)
    }

    @Test
    fun `글자가 충분히 크면 신뢰도가 낮아도 확대하지 않는다`() {
        val shaky = listOf(block("This is a long uncertain sentence", 0.6f))
        assertEquals(1f, OcrRetryPlan.upscaleFor(shaky, 40f, 900, 2000), 0f)
    }

    @Test
    fun `못 읽었으면 높이를 몰라도 한 번 더 읽는다`() {
        assertEquals(OcrRetryPlan.MAX_UPSCALED_SIDE / 2000f, OcrRetryPlan.upscaleFor(emptyList(), null, 900, 2000), 0.001f)
    }

    @Test
    fun `긴 변 상한을 넘겨 키우지 않는다`() {
        assertEquals(1f, OcrRetryPlan.upscaleFor(emptyList(), null, 2900, 3000), 0f)
    }

    @Test
    fun `다시 읽은 결과는 확실히 나을 때만 쓴다`() {
        val first = result(block("hello world", 0.9f))
        assertTrue(OcrRetryPlan.preferRetry(first, result(block("hello world and more text", 0.9f))))
        assertFalse(OcrRetryPlan.preferRetry(first, result(block("hello world", 0.9f))))
    }

    @Test
    fun `처음부터 1점5배 확대하되 너무 커지면 원본`() {
        assertEquals(1.5f, OcrRetryPlan.firstUpscale(900, 2000), 0f)
        assertEquals(1f, OcrRetryPlan.firstUpscale(1200, 2200), 0f)
    }
}
