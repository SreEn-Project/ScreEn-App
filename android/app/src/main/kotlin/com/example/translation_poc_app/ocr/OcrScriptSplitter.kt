package com.example.translation_poc_app.ocr

/**
 * 블록 안의 문자 체계가 섞인 줄을 가른다 (#219). 원문(영어)과 번역(한국어)이 줄마다 번갈아 나오는 화면에서
 * ML Kit이 두 줄을 한 블록으로 주면, 블록 전체가 한글 비율 때문에 한국어로 판정돼 영어 줄이 번역에서 빠진다.
 * 줄의 문자 체계(한글 · 가나 · 한자 / 로마자)가 바뀌는 곳에서 블록을 나눈다. Android 의존 없음.
 */
object OcrScriptSplitter {

    enum class Kind { CJK, LATIN }

    /** 글자 대부분이 어느 쪽인지. 글자가 없거나 그 밖의 문자(키릴 · 아랍 등)면 null — 가르는 기준으로 쓰지 않는다. */
    fun kindOf(text: String): Kind? {
        var cjk = 0
        var latin = 0
        for (c in text) {
            if (!c.isLetter()) continue
            when (Character.UnicodeScript.of(c.code)) {
                Character.UnicodeScript.HANGUL, Character.UnicodeScript.HIRAGANA,
                Character.UnicodeScript.KATAKANA, Character.UnicodeScript.HAN -> cjk++
                Character.UnicodeScript.LATIN -> latin++
                else -> Unit
            }
        }
        return when {
            cjk == 0 && latin == 0 -> null
            cjk >= latin -> Kind.CJK
            else -> Kind.LATIN
        }
    }

    /** 블록마다, 줄의 문자 체계가 바뀌는 곳에서 나눈다. 종류를 모르는 줄은 앞 줄을 따른다. 안 섞였으면 같은 블록을 돌려준다. */
    fun split(blocks: List<OcrBlock>): List<OcrBlock> = blocks.flatMap { block ->
        if (block.lines.size < 2) return@flatMap listOf(block)
        val runs = mutableListOf<MutableList<OcrLine>>()
        var current: Kind? = null
        for (line in block.lines) {
            val kind = kindOf(line.text)
            if (runs.isEmpty() || (kind != null && current != null && kind != current)) runs += mutableListOf<OcrLine>()
            runs.last() += line
            if (kind != null) current = kind
        }
        if (runs.size == 1) {
            listOf(block)
        } else {
            runs.map { lines ->
                val rects = lines.mapNotNull { it.bounds }
                val bounds = if (rects.size == lines.size) {
                    android.graphics.Rect(rects.minOf { it.left }, rects.minOf { it.top }, rects.maxOf { it.right }, rects.maxOf { it.bottom })
                } else {
                    block.bounds
                }
                OcrBlock(lines.joinToString("\n") { it.text }, bounds, lines, block.language)
            }
        }
    }
}
