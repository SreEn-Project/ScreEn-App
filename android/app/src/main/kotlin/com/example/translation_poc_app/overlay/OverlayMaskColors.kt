package com.example.translation_poc_app.overlay

import kotlin.math.pow

/** 막과 글자의 색 (ARGB, 불투명). */
internal data class MaskColors(val box: Int, val text: Int) {
    companion object {
        private const val BLACK = 0xFF000000.toInt()
        private const val WHITE = 0xFFFFFFFF.toInt()
        private val BEHIND = listOf(0x000000, 0xFF0000, 0x00FF00, 0x0000FF, 0xFFFF00, 0xFF00FF, 0x00FFFF, 0xFFFFFF)

        /** 바탕색을 쓸 수 없을 때의 검은 막 · 흰 글자. */
        val DEFAULT = MaskColors(BLACK, WHITE)

        /** 터치를 통과시키는 창에 Android 12+가 허용하는 최대 불투명도. */
        const val WINDOW_ALPHA = 0.8f
        const val MIN_CONTRAST = 4.5f

        /**
         * 막은 원문 둘레의 바탕색([background])을 따르고 글자는 흑백 중 더 잘 보이는 쪽이다 (D-105).
         * 바탕이 고르지 않거나(null) 어느 글자색도 [MIN_CONTRAST]에 못 미치면 [DEFAULT].
         */
        fun of(background: Int?): MaskColors {
            if (background == null) return DEFAULT
            val text = listOf(BLACK, WHITE).maxBy { worstContrast(background, it) }
            return if (worstContrast(background, text) >= MIN_CONTRAST) MaskColors(background, text) else DEFAULT
        }

        /**
         * 창이 [WINDOW_ALPHA]로 뒤 화면과 섞인 뒤의 명암비 중 가장 나쁜 값. 뒤에는 원문 글자도 비치고 막이 늘어나면 다른 색 위에도
         * 놓이므로, 뒤 화면이 색의 끝(검정 · 하양 · 원색 여섯)일 때를 모두 본다.
         */
        fun worstContrast(box: Int, text: Int): Float = BEHIND.minOf { contrast(composite(box, it), composite(text, it)) }

        fun composite(color: Int, behind: Int): Int {
            fun mix(shift: Int) =
                (((color shr shift) and 0xFF) * WINDOW_ALPHA + ((behind shr shift) and 0xFF) * (1 - WINDOW_ALPHA)).toInt() shl shift
            return BLACK or mix(16) or mix(8) or mix(0)
        }

        /** WCAG 명암비 (1~21). */
        fun contrast(a: Int, b: Int): Float {
            val (dark, light) = listOf(luminance(a), luminance(b)).sorted()
            return ((light + 0.05) / (dark + 0.05)).toFloat()
        }

        private fun luminance(color: Int): Double {
            fun channel(shift: Int): Double {
                val c = ((color shr shift) and 0xFF) / 255.0
                return if (c <= 0.03928) c / 12.92 else ((c + 0.055) / 1.055).pow(2.4)
            }
            return 0.2126 * channel(16) + 0.7152 * channel(8) + 0.0722 * channel(0)
        }
    }
}
