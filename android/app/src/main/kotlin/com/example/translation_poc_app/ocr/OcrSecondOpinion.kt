package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Rect

/** 줄 하나를 다시 읽는 보조 인식기 (#239). */
interface LineReader {
    /**
     * [box] 자리의 줄을 읽는다. (읽은 글, 점수 0~1). [original]은 먼저 읽힌 글로, 어느 모델을 쓸지 정하는 데 쓴다.
     * 모델이 모르는 글자(힌디어, 베트남어 성조 등)가 있는 줄은 글자가 사라지므로 읽지 않고 null.
     */
    fun read(bitmap: Bitmap, box: Rect, original: String): Pair<String, Float>?
}

/**
 * ML Kit이 자신 없어 한 줄만 보조 인식기로 다시 읽어 고른다 (#239, 측정 #237). 고르는 규칙만 있고 Android 의존은 없다.
 */
object OcrSecondOpinion {

    /** 이보다 신뢰도가 낮은 줄만 다시 읽는다. 0.85로 올리면 정확도는 거의 같은데 읽을 줄이 1.7배가 된다. */
    const val RECHECK_BELOW = 0.8f

    /** 보조 인식기 점수가 이 이상일 때만 바꾼다. */
    const val ACCEPT_SCORE = 0.9f

    /** 한 화면에서 다시 읽는 줄 상한 (줄당 약 50ms). 넘으면 신뢰도가 낮은 줄부터. */
    const val MAX_LINES = 24

    fun candidates(blocks: List<OcrBlock>, skip: (String) -> Boolean): List<OcrLine> =
        blocks.flatMap { it.lines }
            .filter { it.bounds != null && it.confidence < RECHECK_BELOW && it.text.any(Char::isLetterOrDigit) && !skip(it.text) }
            .sortedBy { it.confidence }
            .take(MAX_LINES)

    /** 다시 읽은 글로 바꾼 줄. 바꾸지 않을 거면 null. */
    fun choose(line: OcrLine, text: String, score: Float): OcrLine? {
        val old = squash(line.text)
        val new = squash(text)
        if (score < ACCEPT_SCORE || new.isEmpty() || new == old) return null
        // 길이가 크게 다르면 옆 글자까지 읽었거나 일부만 읽은 것이다.
        if (new.length > old.length * 2 + 2 || new.length * 2 + 1 < old.length) return null
        return line.copy(text = withSpacesOf(line.text, text.trim()), confidence = score)
    }

    /** [replaced]에 있는 줄을 바꿔 끼운다. */
    fun apply(blocks: List<OcrBlock>, replaced: Map<OcrLine, OcrLine>): List<OcrBlock> = if (replaced.isEmpty()) blocks else blocks.map { b ->
        if (b.lines.none { it in replaced }) return@map b
        val lines = b.lines.map { replaced[it] ?: it }
        b.copy(text = lines.joinToString("\n") { it.text }, lines = lines)
    }

    private fun squash(s: String) = s.filter { !it.isWhitespace() }

    /**
     * 보조 인식기는 글자는 잘 읽지만 띄어쓰기를 자주 빠뜨린다("비밀번호변경"). 두 글을 글자끼리 맞춰 보고,
     * [original]에 있던 띄어쓰기를 [read]의 같은 자리에 넣는다.
     */
    internal fun withSpacesOf(original: String, read: String): String {
        val words = original.trim().split(Regex("\\s+"))
        // 자간이 넓어 글자마다 떨어져 읽힌 줄의 띄어쓰기는 믿을 수 없다.
        if (words.size < 2 || words.count { it.length == 1 } * 3 > words.size) return read
        val a = words.joinToString("")
        val b = squash(read)
        val cost = Array(a.length + 1) { i -> IntArray(b.length + 1) { j -> if (i == 0) j else if (j == 0) i else 0 } }
        for (i in 1..a.length) for (j in 1..b.length) {
            cost[i][j] = minOf(cost[i - 1][j] + 1, cost[i][j - 1] + 1, cost[i - 1][j - 1] + if (a[i - 1] == b[j - 1]) 0 else 1)
        }
        // a의 i번째 글자가 b의 몇 번째 글자와 짝인지 (없으면 -1).
        val pair = IntArray(a.length) { -1 }
        var i = a.length
        var j = b.length
        while (i > 0 && j > 0) {
            when (cost[i][j]) {
                cost[i - 1][j - 1] + (if (a[i - 1] == b[j - 1]) 0 else 1) -> { pair[--i] = --j }
                cost[i - 1][j] + 1 -> i--
                else -> j--
            }
        }
        val gaps = HashSet<Int>()
        var at = 0
        for (c in read) if (c.isWhitespace()) gaps += at else at++
        at = 0
        for (word in words.dropLast(1)) {
            at += word.length
            // 띄어쓰기 양옆 글자가 [read]에서도 바로 이웃일 때만 넣는다.
            if (pair[at - 1] >= 0 && pair[at] == pair[at - 1] + 1) gaps += pair[at]
        }
        return buildString { b.forEachIndexed { k, c -> if (k > 0 && k in gaps) append(' '); append(c) } }
    }
}
