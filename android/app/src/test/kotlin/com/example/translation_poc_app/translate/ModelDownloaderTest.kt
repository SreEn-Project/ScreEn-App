package com.example.translation_poc_app.translate

import java.io.File
import java.net.InetAddress
import java.net.ServerSocket
import java.nio.file.Files
import kotlin.concurrent.thread
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test

class ModelDownloaderTest {
    private lateinit var server: ServerSocket
    private lateinit var dir: File
    private val payload = ByteArray(300_000) { (it % 251).toByte() }
    private var status = 200

    @Before
    fun setUp() {
        dir = Files.createTempDirectory("model").toFile()
        server = ServerSocket(0, 5, InetAddress.getByName("127.0.0.1"))
        thread(isDaemon = true) {
            while (!server.isClosed) {
                val socket = runCatching { server.accept() }.getOrNull() ?: break
                // 받기를 취소하면 클라이언트가 먼저 끊는다: 쓰기 오류는 무시한다.
                runCatching {
                    socket.use {
                        val headers = it.getInputStream().bufferedReader().let { r -> generateSequence { r.readLine() }.takeWhile { l -> l.isNotEmpty() }.toList() }
                        val from = headers.firstOrNull { h -> h.startsWith("Range:", ignoreCase = true) }
                            ?.substringAfter("bytes=")?.removeSuffix("-")?.toInt()
                        val body = if (status != 200) ByteArray(0) else payload.copyOfRange(from ?: 0, payload.size)
                        val code = if (status == 200 && from != null) 206 else status
                        val range = if (code == 206) "Content-Range: bytes $from-${payload.size - 1}/${payload.size}\r\n" else ""
                        it.getOutputStream().apply {
                            write("HTTP/1.1 $code X\r\n${range}Content-Length: ${body.size}\r\nConnection: close\r\n\r\n".toByteArray())
                            write(body)
                            flush()
                        }
                    }
                }
            }
        }
    }

    @After
    fun tearDown() {
        server.close()
        dir.deleteRecursively()
    }

    private fun downloader() =
        ModelDownloader("http://127.0.0.1:${server.localPort}/model", { Long.MAX_VALUE })

    private val part get() = File(dir, "m.part")
    private val target get() = File(dir, "m")

    @Test
    fun `처음부터 받아 완성 파일로 바꾼다`() {
        val done = downloader().download(part, target, { _, _ -> }, { false })
        assertTrue(done)
        assertTrue(target.readBytes().contentEquals(payload))
        assertFalse(part.exists())
    }

    @Test
    fun `받던 파일이 있으면 이어받는다`() {
        part.writeBytes(payload.copyOfRange(0, 1000))
        assertTrue(downloader().download(part, target, { _, _ -> }, { false }))
        assertTrue(target.readBytes().contentEquals(payload))
    }

    @Test
    fun `취소하면 받던 파일을 남기고 false`() {
        var calls = 0
        val done = downloader().download(part, target, { _, _ -> }, { ++calls > 2 })
        assertFalse(done)
        assertTrue(part.exists())
        assertFalse(target.exists())
    }

    @Test
    fun `서버가 거절하면 오류로 끝난다`() {
        status = 403
        val e = runCatching { downloader().download(part, target, { _, _ -> }, { false }) }.exceptionOrNull() as ModelDownloadException
        assertEquals(DownloadFailure.UNKNOWN, e.failure)
        assertFalse(target.exists())
    }

    @Test
    fun `저장 공간이 모자라면 NOT_ENOUGH_SPACE`() {
        val d = ModelDownloader("http://127.0.0.1:${server.localPort}/model", { 10L })
        val e = runCatching { d.download(part, target, { _, _ -> }, { false }) }.exceptionOrNull() as ModelDownloadException
        assertEquals(DownloadFailure.NOT_ENOUGH_SPACE, e.failure)
    }
}
