package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertSame
import org.junit.Test

class OcrLineFusionTest {
    private val boxes = java.util.IdentityHashMap<OcrLine, Box>()
    private fun line(t: String, c: Float, top: Int, left: Int = 0, right: Int = 200) =
        OcrLine(t, null, c).also { boxes[it] = Box(left, top, right, top + 30) }
    private fun block(vararg l: OcrLine) = OcrBlock(l.joinToString("\n") { it.text }, null, l.toList(), "und")
    private fun fuse(primary: Int, vararg reads: List<OcrBlock>) =
        OcrLineFusion.fuse(reads.toList(), primary) { boxes[it] }.map { r -> r.flatMap { b -> b.lines.map { it.text } } }

    @Test
    fun `자리마다 가장 잘 읽은 인식기의 줄을 고른다`() {
        val korean = listOf(block(line("번역 기록", 0.8f, 0)), block(line("6훈뜻B증", 0.13f, 50)))
        val japanese = listOf(block(line("お知らせ", 0.9f, 50)), block(line("更改密号", 0.6f, 100)))
        val chinese = listOf(block(line("曾引世才", 0.13f, 0)), block(line("更改密码", 0.8f, 100)))
        assertEquals(listOf(listOf("번역 기록"), listOf("お知らせ"), listOf("更改密码")), fuse(0, korean, japanese, chinese))
    }

    @Test
    fun `똑같이 읽었으면 화면을 가장 잘 읽은 쪽 블록을 그대로 둔다`() {
        val a = listOf(block(line("first line", 0.84f, 0), line("second line", 0.84f, 40)))
        val b = listOf(block(line("first line", 0.85f, 0)), block(line("second line", 0.85f, 40)))
        val out = OcrLineFusion.fuse(listOf(b, a), 1) { boxes[it] }
        assertEquals(0, out[0].size)
        assertSame(a[0], out[1][0])
    }

    @Test
    fun `줄 일부만 읽은 조각은 온전한 줄을 밀어내지 못한다`() {
        val whole = listOf(block(line("설정 Settings 열기", 0.8f, 0)))
        val part = listOf(block(line("Settings", 0.9f, 0, 50, 130)))
        assertEquals(listOf(listOf("설정 Settings 열기"), emptyList<String>()), fuse(0, whole, part))
    }

    @Test
    fun `간체를 알아본 결과를 닮은 일본 한자보다 앞세우되 일본어 줄은 그대로다`() {
        val japanese = listOf(block(line("捜索結果", 0.55f, 0)), block(line("検索結果", 0.55f, 50)))
        val chinese = listOf(block(line("搜索结果", 0.44f, 0)), block(line("検索結果", 0.52f, 50)))
        assertEquals(listOf(listOf("検索結果"), listOf("搜索结果")), fuse(0, japanese, chinese))
    }

    @Test
    fun `한쪽만 읽은 줄은 남긴다`() {
        assertEquals(
            listOf(listOf("번역 기록"), listOf("検索結果")),
            fuse(0, listOf(block(line("번역 기록", 0.8f, 0))), listOf(block(line("検索結果", 0.5f, 50)))),
        )
    }
}
