package com.example.translation_poc_app.contact

import java.net.HttpURLConnection
import java.net.URL
import org.json.JSONArray
import org.json.JSONObject

/**
 * 문의를 Apps Script 웹 앱(docs/contact-apps-script/Code.gs)과 주고받는 규약.
 * 길이 · 사진 수 · 크기는 스크립트도 다시 확인한다.
 */
object InquiryLimits {
    const val MESSAGE = 1000
    const val SUBJECT = 100
    const val REPLY_TO = 254
    const val IMAGES = 3

    /** 압축한 사진 한 장의 목표 크기. 스크립트의 한도(1.5MB)보다 작게 둔다. */
    const val IMAGE_BYTES = 900_000

    /** 압축한 사진의 긴 변. */
    const val IMAGE_EDGE = 1600

    /** 기기 하나가 하루에 바로 보낼 수 있는 횟수. */
    const val PER_DAY = 5
}

enum class UploadResult { SENT, FAILED, LIMITED }

fun inquiryPayload(
    subject: String,
    message: String,
    replyTo: String,
    deviceInfo: String,
    imagesBase64: List<String>,
): String = JSONObject()
    .put("subject", subject.take(InquiryLimits.SUBJECT))
    .put("message", message.take(InquiryLimits.MESSAGE))
    .put("replyTo", replyTo.take(InquiryLimits.REPLY_TO))
    .put("deviceInfo", deviceInfo)
    .put("images", JSONArray(imagesBase64.take(InquiryLimits.IMAGES)))
    .toString()

/** 스크립트의 답 `{"ok":true}` / `{"ok":false,"error":"limit"}`을 읽는다. 다른 모양(로그인 화면 등)은 실패다. */
fun uploadResult(response: String): UploadResult {
    val json = runCatching { JSONObject(response) }.getOrNull() ?: return UploadResult.FAILED
    return when {
        json.optBoolean("ok") -> UploadResult.SENT
        json.optString("error") == "limit" -> UploadResult.LIMITED
        else -> UploadResult.FAILED
    }
}

/**
 * [payload]를 보내고 답 본문을 돌려준다. Apps Script는 POST를 처리한 뒤 302로 답이 있는 주소를 알려 주므로
 * 그 주소를 GET으로 읽는다. 답이 없으면 null.
 */
fun postInquiry(url: URL, payload: String): String? {
    val post = (url.openConnection() as HttpURLConnection).apply {
        requestMethod = "POST"
        instanceFollowRedirects = false
        connectTimeout = 10_000
        readTimeout = 60_000
        doOutput = true
        setRequestProperty("Content-Type", "application/json; charset=utf-8")
    }
    try {
        post.outputStream.use { it.write(payload.toByteArray(Charsets.UTF_8)) }
        val code = post.responseCode
        if (code == HttpURLConnection.HTTP_OK) return post.inputStream.use { it.reader().readText() }
        if (code != HttpURLConnection.HTTP_MOVED_TEMP && code != HttpURLConnection.HTTP_SEE_OTHER) return null
        val location = post.getHeaderField("Location") ?: return null
        val get = (URL(url, location).openConnection() as HttpURLConnection).apply {
            connectTimeout = 10_000
            readTimeout = 30_000
        }
        try {
            if (get.responseCode != HttpURLConnection.HTTP_OK) return null
            return get.inputStream.use { it.reader().readText() }
        } finally {
            get.disconnect()
        }
    } finally {
        post.disconnect()
    }
}

/** 하루 전송 횟수. 날짜가 바뀌면 다시 센다. 저장은 [load] · [save]에 맡긴다. */
class DailyQuota(
    private val limit: Int,
    private val load: () -> Pair<String, Int>,
    private val save: (day: String, count: Int) -> Unit,
) {
    private fun used(today: String): Int = load().let { (day, count) -> if (day == today) count else 0 }

    fun allows(today: String): Boolean = used(today) < limit

    fun record(today: String) = save(today, used(today) + 1)
}

/** 비율을 지키며 긴 변이 [edge]를 넘지 않는 크기. */
fun fitEdge(width: Int, height: Int, edge: Int): Pair<Int, Int> {
    val longest = maxOf(width, height)
    if (longest <= edge) return width to height
    val scale = edge.toDouble() / longest
    return maxOf(1, Math.round(width * scale).toInt()) to maxOf(1, Math.round(height * scale).toInt())
}
