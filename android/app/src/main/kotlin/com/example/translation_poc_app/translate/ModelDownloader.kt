package com.example.translation_poc_app.translate

import java.io.File
import java.io.FileOutputStream
import java.io.IOException
import java.net.HttpURLConnection
import java.net.URL

/** 모델 파일 받기 실패 이유. */
enum class DownloadFailure { NETWORK, NOT_ENOUGH_SPACE, UNKNOWN }

internal class ModelDownloadException(val failure: DownloadFailure, message: String? = null) : IOException(message)

/**
 * 모델 파일을 이어받는 한 번의 받기. 리다이렉트는 직접 따라간다. 끝나면 [part]를 [target]으로 바꾼다.
 */
internal class ModelDownloader(
    private val url: String,
    private val freeSpace: () -> Long,
    private val timeoutMs: Int = 20_000,
) {
    /** @return 받기를 끝냈으면 true, [isCancelled]로 멈췄으면 false. 실패는 [ModelDownloadException]. */
    fun download(
        part: File,
        target: File,
        onProgress: (downloaded: Long, total: Long) -> Unit,
        isCancelled: () -> Boolean,
    ): Boolean {
        part.parentFile?.mkdirs()
        var resumeFrom = if (part.exists()) part.length() else 0L
        val conn = open(resumeFrom)
        try {
            val code = conn.responseCode
            when {
                code == 200 -> if (resumeFrom > 0) { part.delete(); resumeFrom = 0 } // 서버가 이어받기를 무시함
                code == 206 -> Unit
                code == 416 -> { part.delete(); throw ModelDownloadException(FAILURE_RETRY, "range") }
                code >= 500 || code == 429 -> throw ModelDownloadException(DownloadFailure.NETWORK, "HTTP $code")
                else -> throw ModelDownloadException(DownloadFailure.UNKNOWN, "HTTP $code")
            }
            val total = totalSize(conn, code, resumeFrom)
            if (total > 0 && freeSpace() < total - resumeFrom + SPACE_MARGIN_BYTES) {
                throw ModelDownloadException(DownloadFailure.NOT_ENOUGH_SPACE)
            }
            var done = resumeFrom
            onProgress(done, total)
            conn.inputStream.use { input ->
                FileOutputStream(part, resumeFrom > 0).use { out ->
                    val buffer = ByteArray(64 * 1024)
                    var lastReport = 0L
                    while (true) {
                        if (isCancelled()) return false
                        val n = input.read(buffer)
                        if (n < 0) break
                        out.write(buffer, 0, n)
                        done += n
                        if (done - lastReport >= PROGRESS_STEP_BYTES) {
                            lastReport = done
                            onProgress(done, total)
                        }
                    }
                }
            }
            if (total > 0 && part.length() != total) {
                throw ModelDownloadException(DownloadFailure.NETWORK, "incomplete ${part.length()}/$total")
            }
            onProgress(done, if (total > 0) total else done)
            target.delete()
            if (!part.renameTo(target)) throw ModelDownloadException(DownloadFailure.UNKNOWN, "rename failed")
            return true
        } catch (e: ModelDownloadException) {
            throw e
        } catch (e: IOException) {
            // 디스크가 꽉 찬 경우도 IOException이다.
            val full = e.message?.contains("ENOSPC", ignoreCase = true) == true || e.message?.contains("space", ignoreCase = true) == true
            throw ModelDownloadException(if (full) DownloadFailure.NOT_ENOUGH_SPACE else DownloadFailure.NETWORK, e.message)
        } finally {
            conn.disconnect()
        }
    }

    private fun open(resumeFrom: Long): HttpURLConnection {
        var current = URL(url)
        repeat(MAX_REDIRECTS + 1) {
            val conn = current.openConnection() as HttpURLConnection
            conn.instanceFollowRedirects = false
            conn.connectTimeout = timeoutMs
            conn.readTimeout = timeoutMs
            if (resumeFrom > 0) conn.setRequestProperty("Range", "bytes=$resumeFrom-")
            val code = conn.responseCode
            if (code in REDIRECT_CODES) {
                val location = conn.getHeaderField("Location")
                conn.disconnect()
                if (location.isNullOrBlank()) throw ModelDownloadException(DownloadFailure.UNKNOWN, "redirect without Location")
                current = URL(current, location)
                return@repeat
            }
            return conn
        }
        throw ModelDownloadException(DownloadFailure.UNKNOWN, "too many redirects")
    }

    private fun totalSize(conn: HttpURLConnection, code: Int, resumeFrom: Long): Long {
        if (code == 206) {
            // Content-Range: bytes 100-999/1000
            conn.getHeaderField("Content-Range")?.substringAfter('/', "")?.toLongOrNull()?.let { return it }
            val len = conn.getHeaderField("Content-Length")?.toLongOrNull() ?: return -1
            return resumeFrom + len
        }
        return conn.getHeaderField("Content-Length")?.toLongOrNull() ?: -1
    }

    companion object {
        private val REDIRECT_CODES = setOf(301, 302, 303, 307, 308)
        private const val MAX_REDIRECTS = 5
        private const val SPACE_MARGIN_BYTES = 200L * 1024 * 1024
        private const val PROGRESS_STEP_BYTES = 512L * 1024

        /** 416: 받던 파일이 서버와 맞지 않아 지웠다. 처음부터 다시 받게 한다. */
        private val FAILURE_RETRY = DownloadFailure.NETWORK
    }
}
