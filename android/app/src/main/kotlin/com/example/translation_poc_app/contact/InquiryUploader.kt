package com.example.translation_poc_app.contact

import android.content.Context
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.os.Build
import android.util.Base64
import android.util.Log
import java.io.ByteArrayOutputStream
import java.io.File
import java.net.URL
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

/** 문의를 Apps Script 웹 앱으로 보낸다. 사진은 줄여서 JPEG로 싣는다. 막히는 호출이라 IO에서 부른다. */
class InquiryUploader(context: Context, private val endpoint: String) {
    private val preferences = context.getSharedPreferences("contact", Context.MODE_PRIVATE)

    private val quota = DailyQuota(
        InquiryLimits.PER_DAY,
        load = { preferences.getString(DAY, "").orEmpty() to preferences.getInt(COUNT, 0) },
        save = { day, count -> preferences.edit().putString(DAY, day).putInt(COUNT, count).apply() },
    )

    val available: Boolean get() = endpoint.startsWith("https://")

    fun send(subject: String, message: String, replyTo: String, deviceInfo: String, images: List<File>): UploadResult {
        val today = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        if (!quota.allows(today)) return UploadResult.LIMITED
        return try {
            val encoded = images.take(InquiryLimits.IMAGES)
                .map { Base64.encodeToString(compress(it), Base64.NO_WRAP) }
            val response = postInquiry(URL(endpoint), inquiryPayload(subject, message, replyTo, deviceInfo, encoded))
            val result = response?.let(::uploadResult) ?: UploadResult.FAILED
            if (result == UploadResult.SENT) quota.record(today)
            result
        } catch (e: Exception) {
            // 주소나 내용은 남기지 않는다.
            Log.w("InquiryUploader", "문의 전송 실패: ${e.javaClass.simpleName}")
            UploadResult.FAILED
        }
    }

    private fun compress(file: File): ByteArray {
        var bitmap = decode(file)
        var quality = 85
        while (true) {
            val output = ByteArrayOutputStream()
            bitmap.compress(Bitmap.CompressFormat.JPEG, quality, output)
            if (output.size() <= InquiryLimits.IMAGE_BYTES) return output.toByteArray()
            if (quality > 55) {
                quality -= 15
            } else {
                bitmap = scaled(bitmap, maxOf(bitmap.width, bitmap.height) * 3 / 4)
            }
        }
    }

    /** 긴 변을 [InquiryLimits.IMAGE_EDGE] 이하로 읽는다. */
    private fun decode(file: File): Bitmap {
        if (Build.VERSION.SDK_INT >= 28) {
            // 사진의 회전 정보까지 반영된다.
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(file)) { decoder, info, _ ->
                val (width, height) = fitEdge(info.size.width, info.size.height, InquiryLimits.IMAGE_EDGE)
                decoder.setTargetSize(width, height)
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            }
        }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(file.path, bounds)
        var sample = 1
        while (maxOf(bounds.outWidth, bounds.outHeight) / sample > InquiryLimits.IMAGE_EDGE * 2) sample *= 2
        val options = BitmapFactory.Options().apply { inSampleSize = sample }
        return scaled(requireNotNull(BitmapFactory.decodeFile(file.path, options)), InquiryLimits.IMAGE_EDGE)
    }

    private fun scaled(bitmap: Bitmap, edge: Int): Bitmap {
        val (width, height) = fitEdge(bitmap.width, bitmap.height, edge)
        return Bitmap.createScaledBitmap(bitmap, width, height, true)
    }

    private companion object {
        const val DAY = "sent_day"
        const val COUNT = "sent_count"
    }
}
