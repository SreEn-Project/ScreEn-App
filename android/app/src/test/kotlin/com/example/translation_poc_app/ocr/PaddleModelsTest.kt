package com.example.translation_poc_app.ocr

import com.example.translation_poc_app.translate.ModelDownloadException
import com.example.translation_poc_app.translate.DownloadFailure
import java.io.File
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Rule
import org.junit.Test
import org.junit.rules.TemporaryFolder

class PaddleModelsTest {

    @get:Rule val tmp = TemporaryFolder()

    // "hello"의 SHA-256
    private val files = listOf("a.yml", "a.onnx").map { PaddleFile(it, "https://example.com/$it", "2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824") }
    private var now = 0L
    private var calls = 0

    private fun models(unmetered: Boolean = true, fetch: (File) -> Unit = { it.writeText("hello") }) =
        PaddleModels(File(tmp.root, "paddle"), files, { unmetered }, { _, _, target -> calls++; fetch(target) }, { now })

    @Test
    fun `모두 받으면 준비된다`() {
        val m = models()
        assertFalse(m.isReady())
        assertTrue(m.ensure(wifiOnly = true))
        assertTrue(models().isReady())
        assertTrue(m.ensure(wifiOnly = true))
        assertEquals(2, calls)
    }

    @Test
    fun `내용이 다르면 버리고 쓰지 않는다`() {
        val m = models { it.writeText("changed") }
        assertFalse(m.ensure(wifiOnly = false))
        assertFalse(m.isReady())
        assertEquals(0, File(tmp.root, "paddle").listFiles()!!.size)
    }

    @Test
    fun `Wi-Fi 전용이면 모바일 데이터로 받지 않는다`() {
        assertFalse(models(unmetered = false).ensure(wifiOnly = true))
        assertEquals(0, calls)
        assertTrue(models(unmetered = false).ensure(wifiOnly = false))
    }

    @Test
    fun `실패하면 잠시 뒤에 다시 시도한다`() {
        var fail = true
        val m = models { if (fail) throw ModelDownloadException(DownloadFailure.NETWORK) else it.writeText("hello") }
        assertFalse(m.ensure(false))
        fail = false
        assertFalse(m.ensure(false))
        assertEquals(1, calls)
        now += PaddleModels.RETRY_MS
        assertTrue(m.ensure(false))
    }
}
