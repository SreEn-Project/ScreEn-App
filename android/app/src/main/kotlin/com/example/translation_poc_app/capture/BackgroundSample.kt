package com.example.translation_poc_app.capture

import android.graphics.Bitmap
import com.example.translation_poc_app.data.settings.NormalizedRegion
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.floor

/**
 * 화면을 성기게 뽑은 색 표본 (D-105). 캡처 비트맵은 문자 인식이 끝나면 해제되므로 그 전에 만들어 두고,
 * 글자 자리가 정해지면 그 둘레의 바탕색을 묻는다. 저장하지 않는다.
 */
internal class BackgroundSample(private val width: Int, private val height: Int, private val pixels: IntArray) {

    /** [region] 바로 바깥을 두른 색(ARGB). 색이 고르지 않으면(사진 · 그러데이션 · 경계에 걸침) null. */
    fun around(region: NormalizedRegion): Int? {
        val left = floor(region.left * width).toInt() - 1
        val top = floor(region.top * height).toInt() - 1
        val right = ceil(region.right * width).toInt()
        val bottom = ceil(region.bottom * height).toInt()
        val ring = buildList {
            for (x in left..right) {
                add(x to top)
                add(x to bottom)
            }
            for (y in top + 1 until bottom) {
                add(left to y)
                add(right to y)
            }
        }.filter { (x, y) -> x in 0 until width && y in 0 until height }.map { (x, y) -> pixels[y * width + x] }
        if (ring.isEmpty()) return null
        val median = CHANNELS.map { shift -> ring.map { (it shr shift) and 0xFF }.sorted()[ring.size / 2] }
        val even = ring.count { p -> CHANNELS.indices.all { abs(((p shr CHANNELS[it]) and 0xFF) - median[it]) <= TOLERANCE } }
        if (even < ring.size * EVEN_SHARE) return null
        return (0xFF shl 24) or (median[0] shl 16) or (median[1] shl 8) or median[2]
    }

    companion object {
        /** 이 픽셀 수마다 하나씩 뽑는다. */
        private const val STRIDE = 4
        private const val TOLERANCE = 24

        /** 이웃 글자나 구분선이 조금 걸치는 것은 봐준다. */
        private const val EVEN_SHARE = 0.8f
        private val CHANNELS = listOf(16, 8, 0)

        fun of(bitmap: Bitmap): BackgroundSample {
            val width = (bitmap.width / STRIDE).coerceAtLeast(1)
            val height = (bitmap.height / STRIDE).coerceAtLeast(1)
            // 섞지 않고 점으로 뽑는다: 섞으면 글자색이 바탕에 번진다.
            val small = Bitmap.createScaledBitmap(bitmap, width, height, false)
            val pixels = IntArray(width * height)
            small.getPixels(pixels, 0, width, 0, 0, width, height)
            if (small !== bitmap) small.recycle()
            return BackgroundSample(width, height, pixels)
        }
    }
}
