package com.example.translation_poc_app.contact

import java.net.ServerSocket
import java.net.Socket
import java.net.URL
import kotlin.concurrent.thread
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class InquiryProtocolTest {
    @Test
    fun payloadKeepsLimits() {
        val json = JSONObject(inquiryPayload("s".repeat(300), "m".repeat(3000), "a@b.co", "", listOf("1", "2", "3", "4")))
        assertEquals(InquiryLimits.SUBJECT, json.getString("subject").length)
        assertEquals(InquiryLimits.MESSAGE, json.getString("message").length)
        assertEquals(InquiryLimits.IMAGES, json.getJSONArray("images").length())
    }

    @Test
    fun readsTheScriptAnswer() {
        assertEquals(UploadResult.SENT, uploadResult("""{"ok":true}"""))
        assertEquals(UploadResult.LIMITED, uploadResult("""{"ok":false,"error":"limit"}"""))
        assertEquals(UploadResult.FAILED, uploadResult("""{"ok":false,"error":"invalid"}"""))
        assertEquals(UploadResult.FAILED, uploadResult("<html>로그인</html>"))
    }

    @Test
    fun quotaResetsNextDay() {
        var saved = "" to 0
        val quota = DailyQuota(2, { saved }, { day, count -> saved = day to count })
        quota.record("2026-12-04")
        assertTrue(quota.allows("2026-12-04"))
        quota.record("2026-12-04")
        assertFalse(quota.allows("2026-12-04"))
        assertTrue(quota.allows("2026-12-05"))
    }

    @Test
    fun fitsTheLongEdge() {
        assertEquals(720 to 1600, fitEdge(1440, 3200, 1600))
        assertEquals(800 to 600, fitEdge(800, 600, 1600))
    }

    @Test
    fun followsTheScriptRedirectWithGet() {
        val requests = mutableListOf<String>()
        var body = ""
        var response: String? = null
        ServerSocket(0).use { server ->
            val serving = thread {
                server.accept().use { socket ->
                    val (line, received) = read(socket)
                    requests += line
                    body = received
                    respond(socket, "302 Found", "Location: /answer\r\n", "")
                }
                server.accept().use { socket ->
                    requests += read(socket).first
                    respond(socket, "200 OK", "", """{"ok":true}""")
                }
            }
            response = postInquiry(URL("http://127.0.0.1:${server.localPort}/exec"), """{"message":"hi"}""")
            serving.join(5000)
        }
        assertEquals("""{"ok":true}""", response)
        assertEquals(listOf("POST /exec HTTP/1.1", "GET /answer HTTP/1.1"), requests)
        assertEquals("""{"message":"hi"}""", body)
    }

    @Test
    fun otherStatusIsNoAnswer() {
        ServerSocket(0).use { server ->
            val serving = thread {
                server.accept().use { socket ->
                    read(socket)
                    respond(socket, "500 Error", "", "boom")
                }
            }
            assertNull(postInquiry(URL("http://127.0.0.1:${server.localPort}/exec"), "{}"))
            serving.join(5000)
        }
    }

    private fun read(socket: Socket): Pair<String, String> {
        val input = socket.getInputStream()
        fun line(): String = buildString {
            while (true) {
                val c = input.read()
                if (c < 0 || c == '\n'.code) break
                if (c != '\r'.code) append(c.toChar())
            }
        }
        val first = line()
        var length = 0
        while (true) {
            val header = line()
            if (header.isEmpty()) break
            if (header.startsWith("Content-Length:", ignoreCase = true)) length = header.substringAfter(':').trim().toInt()
        }
        val bytes = ByteArray(length)
        var done = 0
        while (done < length) done += input.read(bytes, done, length - done)
        return first to String(bytes)
    }

    private fun respond(socket: Socket, status: String, headers: String, body: String) {
        val response = "HTTP/1.1 $status\r\n${headers}Content-Length: ${body.toByteArray().size}\r\nConnection: close\r\n\r\n$body"
        socket.getOutputStream().apply {
            write(response.toByteArray())
            flush()
        }
    }
}
