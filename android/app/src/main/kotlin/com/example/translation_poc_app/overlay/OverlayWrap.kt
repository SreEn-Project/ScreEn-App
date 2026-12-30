package com.example.translation_poc_app.overlay

/** 줄을 나눈 글. [splitsWord]면 폭보다 긴 낱말이 있어 낱말 중간에서 나눴다. */
internal data class WrappedText(val text: String, val splitsWord: Boolean)

/**
 * 한글이 든 글의 줄을 띄어쓰기에서 나눠 줄바꿈 문자를 넣는다 (Q16). 폭보다 긴 낱말만 중간에서 나눈다.
 *
 * Android는 한글을 음절마다 나눌 수 있다고 본다. 어절 단위 설정(`LineBreak.WordBreak.Phrase`)은 API 33부터이고 언어 설정에 따라
 * 효과가 없을 수 있어(minSdk 24) 직접 나눈다. 띄어쓰기로 나눌 수 없는 글(일본어 · 중국어)과 이미 낱말로 나뉘는 글은 그대로 둔다.
 *
 * [x]는 한 줄로 그렸을 때 글자마다의 시작 위치(px, 길이는 글 길이 + 1).
 */
internal fun wrapWords(text: String, x: FloatArray, width: Float): WrappedText {
    if (text.none { it in '가'..'힣' }) return WrappedText(text, false)
    val out = StringBuilder()
    var splits = false
    var lineStart = -1
    var i = 0
    while (i < text.length) {
        val gap = i
        while (i < text.length && text[i].isWhitespace()) i++
        val spaces = text.substring(gap, i)
        if (i == text.length) break
        val word = i
        while (i < text.length && !text[i].isWhitespace()) i++
        if (lineStart < 0) {
            lineStart = word
        } else if ('\n' in spaces) {
            out.append(spaces)
            lineStart = word
        } else if (x[i] - x[lineStart] > width) {
            out.append('\n')
            lineStart = word
        } else {
            out.append(spaces)
        }
        var from = word
        while (x[i] - x[lineStart] > width) {
            // 적어도 한 글자는 넣는다.
            var cut = text.offsetByCodePoints(lineStart, 1)
            while (cut < i) {
                val next = text.offsetByCodePoints(cut, 1)
                if (x[next] - x[lineStart] > width) break
                cut = next
            }
            if (cut >= i) break
            out.append(text, from, cut).append('\n')
            splits = true
            from = cut
            lineStart = cut
        }
        out.append(text, from, i)
    }
    return WrappedText(out.toString(), splits)
}
