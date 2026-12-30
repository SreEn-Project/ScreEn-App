package com.example.translation_poc_app.ocr

import android.graphics.Rect

/** 좌표만 담은 순수 사각형. [Rect]는 JVM 테스트에서 쓸 수 없어 판단 로직은 이걸로 한다. */
data class Box(val left: Int, val top: Int, val right: Int, val bottom: Int) {
    val width get() = right - left
    val height get() = bottom - top
}

/**
 * 인접한 OCR 블록을 문단으로 묶는다 (#19). ML Kit은 한 문단을 여러 블록으로 쪼개기도 하는데,
 * 따로 번역하면 문장 중간에서 끊겨 번역이 어색해진다. 묶으면 문맥이 늘고 번역 호출 수도 줄어든다.
 * 서로 다른 UI 항목(목록 줄 등)을 잘못 묶지 않도록 보수적으로 판단한다.
 */
object OcrBlockMerger {

    /** 이 기호로 끝난 블록은 문장이 끝난 것으로 보고 다음 블록과 묶지 않는다. */
    private const val SENTENCE_END = ".!?。！？…:;؟۔।॥"

    /** 줄 간격 상한 (평균 줄 높이 대비). 문단 안의 줄 간격은 대개 0.2~0.6배. */
    const val MAX_GAP_RATIO = 0.6f

    /**
     * 줄 간격이 넓은 문단(교재 · 문서)의 간격 상한 (#223). [MAX_GAP_RATIO]를 넘는 간격은 왼쪽이 거의 정확히 맞고,
     * 글자 크기가 같고, 앞 줄이 다음 줄보다 많이 짧지 않을 때만(= 본문이 이어질 때만) 묶는다. 목록 · 메뉴 항목을 묶지 않으려는 안전장치.
     */
    const val MAX_WIDE_GAP_RATIO = 1.3f

    /** 줄 간격이 넓은 한중일 줄을 문단으로 묶으려면 앞 줄이 적어도 이만큼의 글자(여덟)여야 한다 (표의 칸을 세로로 묶지 않으려는 안전장치). */
    const val MIN_WIDE_GAP_CJK_CHARS = 8

    /** 줄 높이가 이 비율 이상 달라지면 다른 글자 크기(제목 ↔ 본문)로 본다. */
    const val MIN_HEIGHT_RATIO = 0.75f

    /** 줄 간격이 넓을 때 같은 크기로 보는 높이 비. 글자 모양을 감안한 높이([sameSize])에도 쓴다. */
    const val SAME_SIZE_RATIO = 0.9f

    /** 가운데 정렬 문단으로 보려면 앞 줄이 적어도 이만큼 길어야 한다 (줄 높이 대비). 가운데 놓인 단추 · 메뉴를 묶지 않으려는 안전장치. */
    const val MIN_CENTERED_WIDTH_RATIO = 12f

    /** 왼쪽 정렬 오차 상한 (줄 높이 대비). */
    const val MAX_LEFT_SHIFT_RATIO = 1.0f

    /** 위에서 아래로, 화면 순서대로 정렬한 [blocks] 중 이어지는 것을 합친다. 좌표 없는 블록은 그대로 둔다. */
    fun merge(raw: List<OcrBlock>): List<OcrBlock> {
        val input = splitLoose(raw.map(::orderVertical))
        if (input.size < 2) return input
        val absorbed = absorbContained(input)
        if (absorbed.size < 2) return absorbed
        // 가른 조각과 줄을 뺀 블록은 원래 순서가 위아래 순서와 다를 수 있다.
        val blocks = if (absorbed.any { it.bounds == null }) absorbed else absorbed.sortedBy { it.bounds!!.top }
        // 이 화면의 문단 줄 간격을 재서, 잴 수 있으면 넓은 간격의 한도를 거기에 맞춘다 (#223).
        val pitch = paragraphPitch(gapRatios(blocks))
        val wideLimit = pitch?.let { (it * PITCH_TOLERANCE).coerceIn(MAX_GAP_RATIO, MAX_WIDE_GAP_RATIO) } ?: MAX_WIDE_GAP_RATIO
        val result = mutableListOf<OcrBlock>()
        for (block in blocks) {
            // 옆 단이나 아이콘의 글이 사이에 낄 수 있어 바로 앞 블록만 보지 않고, 이어지는 것 중 가장 가까운 위 블록을 찾는다 (Q21).
            val above = result.indices.filter { continues(result[it], block, wideLimit) }.maxByOrNull { result[it].bounds!!.bottom }
            if (above != null) result[above] = join(result[above], block) else result += block
        }
        return result
    }

    /**
     * ML Kit이 한 블록으로 묶었어도 줄 사이가 넓고 문단처럼 이어지지 않으면(표의 칸 · 목록 항목) 그 사이에서 가른다 (#256).
     * 문단 판단은 [continues]와 같다: 간격이 [MAX_GAP_RATIO]를 넘으면 글자 크기 · 왼쪽 맞춤 · 줄 길이가 맞아야 문단이다.
     * 가른 조각 중 문단인 것은 [merge]가 다시 묶는다. 줄이 모두 짧은 메뉴 항목이면 간격이 좁아도 줄마다 가른다 (Q14).
     */
    fun splitLoose(blocks: List<OcrBlock>): List<OcrBlock> = blocks.flatMap { block ->
        if (block.lines.size < 2) return@flatMap listOf(block)
        val menu = isMenu(
            block.lines.map { it.text to it.bounds?.toBox() },
            blocks.filter { it !== block }.flatMap { it.lines }.map { it.text to it.bounds?.toBox() },
        )
        val pieces = mutableListOf(mutableListOf(block.lines.first()))
        for (i in 1 until block.lines.size) {
            val a = block.lines[i - 1]
            val b = block.lines[i]
            val label = i == 1 && a.bounds != null && b.bounds != null && labelAbove(a.bounds.toBox(), a.text, b.bounds.toBox())
            if (menu || label || isTime(a.text) || isTime(b.text) || looseBetween(a, b)) pieces += mutableListOf(b) else pieces.last() += b
        }
        if (pieces.size == 1) listOf(block) else pieces.map { lines ->
            val rects = lines.mapNotNull { it.bounds }
            val union = if (rects.isEmpty()) null else Rect(rects.minOf { it.left }, rects.minOf { it.top }, rects.maxOf { it.right }, rects.maxOf { it.bottom })
            OcrBlock(lines.joinToString("\n") { it.text }, union, lines, block.language)
        }
    }

    /** 세로쓰기 블록(줄이 폭보다 훨씬 길다)은 줄을 오른쪽에서 왼쪽 순서로 읽는다. ML Kit은 왼쪽부터 주어 문장이 뒤집힌다 (#256). */
    fun orderVertical(block: OcrBlock): OcrBlock {
        if (block.lines.size < 2) return block
        val vertical = block.lines.count { l -> l.bounds?.let { it.height() > it.width() * 1.5f && l.text.length >= 3 } == true }
        if (vertical * 2 <= block.lines.size) return block
        val ordered = block.lines.sortedByDescending { it.bounds?.left ?: Int.MIN_VALUE }
        if (ordered == block.lines) return block
        return block.copy(text = ordered.joinToString("\n") { it.text }, lines = ordered)
    }

    private fun looseBetween(a: OcrLine, b: OcrLine): Boolean {
        val ba = a.bounds?.toBox() ?: return false
        val bb = b.bounds?.toBox() ?: return false
        return looseBetween(ba, a.text, bb, b.text)
    }

    /** 순수 판단. 위 줄 [ba]([textA])와 아래 줄 [bb] 사이가 한 문단 안이 아니라 따로 번역할 항목 경계인가. */
    fun looseBetween(ba: Box, textA: String, bb: Box, textB: String = ""): Boolean {
        if (ba.height <= 0 || bb.height <= 0) return false
        val avg = (ba.height + bb.height) / 2f
        val gap = bb.top - ba.bottom
        if (gap <= avg * MAX_GAP_RATIO) return false
        if (shortCjk(textA.trim())) return true
        return !(sameSize(ba.height, textA, bb.height, textB) && (flushLeft(ba, bb, avg) || centered(ba, bb, avg)))
    }

    /** 왼쪽이 거의 맞고 앞 줄이 다음 줄보다 많이 짧지 않은가 (왼쪽 정렬 본문이 이어지는 모양). */
    private fun flushLeft(a: Box, b: Box, avg: Float) =
        kotlin.math.abs(a.left - b.left) <= avg * 0.5f && a.right >= b.right - avg * 3f

    /** 가운데가 맞고 앞 줄이 충분히 긴가 (가운데 정렬 본문이 이어지는 모양, Q02). */
    private fun centered(a: Box, b: Box, avg: Float) =
        kotlin.math.abs((a.left + a.right) - (b.left + b.right)) <= avg &&
            a.width >= avg * MIN_CENTERED_WIDTH_RATIO && a.width >= b.width - avg * 3f

    /**
     * 두 줄의 글자 크기가 같은가. ML Kit 상자는 g · p처럼 아래로 내려오는 글자가 있는 줄에서만 그만큼 높다
     * (같은 글이 28px와 37px로 나온다, Q01). 그대로 견주거나, 그 몫을 감안해 견주어 [SAME_SIZE_RATIO] 이상이면 같다.
     */
    private fun sameSize(heightA: Int, textA: String, heightB: Int, textB: String): Boolean =
        heightRatio(heightA.toFloat(), heightB.toFloat()) >= SAME_SIZE_RATIO || sameSizeByShape(heightA, textA, heightB, textB)

    /** 두 줄의 글자 모양이 달라 상자 높이가 다르게 나왔을 뿐 크기는 같은가. 모양이 같으면 감안할 것이 없어 false. */
    private fun sameSizeByShape(heightA: Int, textA: String, heightB: Int, textB: String): Boolean {
        val extentA = extent(textA)
        val extentB = extent(textB)
        return extentA != extentB && heightRatio(heightA / extentA, heightB / extentB) >= SAME_SIZE_RATIO
    }

    private fun heightRatio(a: Float, b: Float) = minOf(a, b) / maxOf(a, b)

    /** 내려오는 글자까지 있는 줄의 높이를 1로 볼 때 [text] 줄의 상자 높이. 한중일 글자는 늘 꽉 찬다. */
    private fun extent(text: String): Float {
        if (text.any { it.code >= 0x2E80 }) return 1f
        val decomposed = java.text.Normalizer.normalize(text, java.text.Normalizer.Form.NFD)
        return when {
            decomposed.any { it in DESCENDERS } -> 1f
            decomposed.any { it in ",;()" } -> 0.88f
            else -> 0.78f
        }
    }

    /** 기준선 아래로 내려오는 글자. 뒤의 셋은 떼어 낸 아래 점 · 세디유 · 오고넥 (ạ · ç · ą). */
    private const val DESCENDERS = "gjpqyQ\u0323\u0327\u0328"

    /** 짧은 이름 · 제목 줄이 훨씬 긴 본문 줄 위에 왼쪽을 맞춰 있는가 (게임 대사의 화자 이름 등). 순수 판단. */
    fun labelAbove(a: Box, textA: String, b: Box): Boolean {
        val t = textA.trim()
        if (t.isEmpty() || t.last() in SENTENCE_END || t.last() in ",、，") return false
        val cjk = t.any { it.code >= 0x2E80 }
        val short = if (cjk) t.length <= 6 else t.length <= 14 && t.count { it.isWhitespace() } <= 1
        if (!short || a.height <= 0 || b.height <= 0) return false
        val avg = (a.height + b.height) / 2f
        if (minOf(a.height, b.height).toFloat() / maxOf(a.height, b.height) < MIN_HEIGHT_RATIO) return false
        if (b.top < a.bottom - avg * 0.5f || b.top - a.bottom > avg * MAX_GAP_RATIO) return false
        if (kotlin.math.abs(a.left - b.left) > avg) return false
        return b.width >= a.width * 2.2f && b.width >= a.width + avg * 3
    }

    private fun shortCjk(line: String) = line.length < MIN_WIDE_GAP_CJK_CHARS && line.any { it.code >= 0x2E80 }

    private fun continues(a: OcrBlock, b: OcrBlock, wideLimit: Float): Boolean {
        val boxA = a.bounds?.toBox() ?: return false
        val boxB = b.bounds?.toBox() ?: return false
        // 한글과 로마자 줄을 한 블록으로 묶으면 언어 판정이 한쪽으로 쏠린다 (#219).
        val ka = OcrScriptSplitter.kindOf(a.text)
        val kb = OcrScriptSplitter.kindOf(b.text)
        if (ka != null && kb != null && ka != kb) return false
        return continues(
            boxA, lineHeight(a, boxA), a.text,
            boxB, lineHeight(b, boxB), b.text,
            wideLimit,
            a.lines.lastOrNull()?.bounds?.toBox() ?: boxA, b.lines.firstOrNull()?.bounds?.toBox() ?: boxB,
            a.lines.mapNotNull { it.bounds?.toBox() },
        )
    }

    /** 순수 판단. [a]가 위, [b]가 아래에 있고 [b]가 [a]의 문단을 잇는가. 글자 모양 · 가운데 정렬은 맞닿은 두 줄([lastLineA] · [firstLineB])로 본다. */
    fun continues(
        a: Box, lineHeightA: Int, textA: String,
        b: Box, lineHeightB: Int, textB: String,
        wideLimit: Float = MAX_WIDE_GAP_RATIO,
        lastLineA: Box = a, firstLineB: Box = b, linesA: List<Box> = emptyList(),
    ): Boolean {
        if (lineHeightA <= 0 || lineHeightB <= 0) return false
        // 대사 위의 화자 이름 · 본문 위의 짧은 제목은 따로 번역한다 (#256).
        if (!textA.trim().contains('\n') && labelAbove(a, textA, firstLineB)) return false
        // 단어 하나뿐인 줄끼리는 문단이 아니라 단어표 · 목록의 행이다 (영어 단어장 등). 각각 따로 번역한다 (#232).
        val lastA = textA.trimEnd().substringAfterLast('\n').trim()
        val firstB = textB.trimStart().substringBefore('\n').trim()
        if (isSingleLatinWord(lastA) && isSingleLatinWord(firstB)) return false
        // 제목 아래의 "31分前"은 제목의 끝이 아니라 따로인 정보다 (Q20).
        if (isTime(lastA) || isTime(firstB)) return false
        if (menuItems(textA, a, textB, b)) return false
        if (endsSentence(textA)) return false
        if (sameRhythm(linesA, lastA, firstLineB, firstB)) return true
        val avg = (lineHeightA + lineHeightB) / 2f
        val gap = b.top - a.bottom
        // 아래에 있어야 하고(겹치는 정도는 허용), 간격이 좁아야 한다.
        if (gap < -avg * 0.5f || gap > avg * wideLimit) return false
        val wideGap = gap > avg * MAX_GAP_RATIO
        val heightRatio = heightRatio(lineHeightA.toFloat(), lineHeightB.toFloat())
        val sameSize = heightRatio >= SAME_SIZE_RATIO || sameSizeByShape(lastLineA.height, lastA, firstLineB.height, firstB)
        // 소문자로 시작하면 앞 줄을 잇는 글일 가능성이 커, 글자 모양을 감안한 높이로 견준다 (Q21).
        val shaped = if (firstB.firstOrNull()?.isLowerCase() == true) shapedRatio(lastLineA.height, lastA, firstLineB.height, firstB) else 0f
        if (!sameSize && maxOf(heightRatio, shaped) < MIN_HEIGHT_RATIO) return false
        val centered = centered(lastLineA, firstLineB, avg)
        // 첫 줄에만 화살표 · 글머리표가 붙은 문단은 블록의 왼쪽이 아니라 마지막 줄의 왼쪽이 맞는다 (Q21).
        val shift = minOf(kotlin.math.abs(a.left - b.left), kotlin.math.abs(lastLineA.left - firstLineB.left))
        if (!centered && shift > avg * MAX_LEFT_SHIFT_RATIO) return false
        // 가로로 충분히 겹쳐야 같은 단(column)이다.
        val overlap = minOf(a.right, b.right) - maxOf(a.left, b.left)
        if (overlap < minOf(a.width, b.width) * 0.5f) return false
        if (wideGap) {
            // 한 줄이 여덟 글자도 안 되는 한중일 줄은 문단의 줄이 아니라 표의 칸 · 목록 항목이다 (#256).
            if (shortCjk(lastA)) return false
            if (!sameSize || !(centered || flushLeft(a, b, avg))) return false
        }
        return true
    }

    private fun endsSentence(text: String) = text.trimEnd().lastOrNull()?.let { it in SENTENCE_END } ?: false

    /** 줄 사이가 앞 줄들의 사이와 이만큼(±) 안에서 같으면 같은 문단의 간격으로 본다. */
    private const val RHYTHM_TOLERANCE = 0.2f

    /** 간격이 같은 줄을 같은 글자 크기로 보는 높이 비 (글자 모양을 감안한 높이). */
    private const val RHYTHM_SIZE_RATIO = 0.8f

    /**
     * [linesA](두 줄 이상)에 이어 [next]가 같은 간격으로 놓였는가. 짧은 마지막 줄은 내려오는 글자가 없어 상자가 낮고,
     * 그만큼 빈 틈이 넓어 보여 문단에서 떨어졌다. 줄 위쪽 사이의 거리는 글자 모양에 덜 흔들린다 (Q21).
     */
    private fun sameRhythm(linesA: List<Box>, lastText: String, next: Box, nextText: String): Boolean {
        if (linesA.size < 2) return false
        val pitches = linesA.zipWithNext { a, b -> b.top - a.top }.sorted()
        if (pitches.first() <= 0) return false
        val pitch = pitches[pitches.size / 2].toFloat()
        val last = linesA.last()
        return kotlin.math.abs(next.top - last.top - pitch) <= pitch * RHYTHM_TOLERANCE &&
            pitches.last() - pitches.first() <= pitch * RHYTHM_TOLERANCE * 2 &&
            shapedRatio(last.height, lastText, next.height, nextText) >= RHYTHM_SIZE_RATIO &&
            minOf(kotlin.math.abs(last.left - next.left), kotlin.math.abs(linesA.minOf { it.left } - next.left)) <= last.height * 0.5f &&
            linesA.maxOf { it.right } >= next.right - last.height * 3
    }

    private fun shapedRatio(heightA: Int, textA: String, heightB: Int, textB: String) = heightRatio(heightA / extent(textA), heightB / extent(textB))

    /** 메뉴 항목으로 볼 한 줄의 낱말 수 상한. */
    const val MAX_MENU_WORDS = 3

    /**
     * 위아래 두 줄이 이어지는 글이 아니라 따로인 짧은 메뉴 항목인가 ("Neues Spiel" / "Spiel laden", Q14).
     * 로마자 줄이 모두 짧고 저마다 대문자로 시작할 때만 그렇게 본다. 앞 줄이 짧은 소문자 낱말이나 쉼표 · 붙임표로 끝나면("Der Garten am") 다음 줄로 이어지는 글이다.
     */
    private fun menuItems(textA: String, a: Box, textB: String, b: Box): Boolean {
        val first = textA.trim()
        val second = textB.trim()
        if ('\n' in first || '\n' in second) return false
        if (!menuLine(first, a) || !menuLine(second, b)) return false
        val last = first.substringAfterLast(' ')
        return first.last().isLetterOrDigit() && !(last.length <= 3 && last.first().isLowerCase())
    }

    /**
     * 한 블록의 줄이 모두 메뉴 항목인가. 하나라도 이어지는 글이면 문단으로 두고 가르지 않는다.
     * 두 줄만으로는 좁은 자리에서 줄이 바뀐 한 문장("I love New" / "York City Pizza")과 구별할 수 없으므로,
     * 화면의 다른 줄([others]) 중에 같은 간격으로 줄을 맞춘 항목이 바로 위나 아래에 더 있을 때만 메뉴로 본다.
     */
    fun isMenu(lines: List<Pair<String, Box?>>, others: List<Pair<String, Box?>> = emptyList()): Boolean {
        val items = lines.map { (text, box) -> text to (box ?: return false) }
        if (items.size < 2 || !items.zipWithNext().all { (a, b) -> menuItems(a.first, a.second, b.first, b.second) }) return false
        if (items.size > 2) return true
        val (first, second) = items
        return others.any { (text, box) ->
            box != null && (menuItems(text, box, first.first, first.second) && evenRows(box, first.second, second.second) ||
                menuItems(second.first, second.second, text, box) && evenRows(first.second, second.second, box))
        }
    }

    /** 위에서 아래로 놓인 세 줄의 간격이 같고, 왼쪽이나 가운데가 맞는가. */
    private fun evenRows(a: Box, b: Box, c: Box): Boolean {
        val slack = b.height * 0.5f
        val rows = listOf(a, b, c)
        return b.top > a.top && kotlin.math.abs((b.top - a.top) - (c.top - b.top)) <= slack &&
            (rows.maxOf { it.left } - rows.minOf { it.left } <= slack || rows.maxOf { it.left + it.right } - rows.minOf { it.left + it.right } <= slack * 2)
    }

    private fun menuLine(line: String, box: Box): Boolean =
        line.firstOrNull()?.isUpperCase() == true && line.split(' ').size <= MAX_MENU_WORDS &&
            box.width < box.height * MIN_CENTERED_WIDTH_RATIO && OcrScriptSplitter.kindOf(line) == OcrScriptSplitter.Kind.LATIN

    /** 줄 전체가 한중일 말로 쓴 지난 시각인가 ("31分前", "59 31分前 NEW", "6小时前", "3분 전"). 앞에 댓글 수나 짧은 이름표가 붙어 있어도 된다("441+解説1時間前"). */
    private fun isTime(line: String): Boolean = TIME_AGO.matches(line.trim())

    private val TIME_AGO = Regex("(?:[コ口ロ□]?\\s?\\d+(?:\\s+|\\D{1,6}))?\\d+\\s?(?:秒|分|時間|日|週間|か月|ヶ月|年|秒钟|分钟|小时|个小时|天|周|个月|秒鐘|分鐘|小時|個小時|週|個月|초|분|시간|일|주|개월|년)\\s?(?:前|전)(?:に?更新)?(?:\\s*\\(?NEW\\)?)?")

    private fun isSingleLatinWord(line: String): Boolean =
        line.isNotEmpty() && line.none { it.isWhitespace() } && OcrScriptSplitter.kindOf(line) == OcrScriptSplitter.Kind.LATIN

    /** 이 비율 이상이 다른 블록 영역 안에 들어 있으면 그 블록의 일부로 본다 (#225). */
    const val CONTAINED_RATIO = 0.6f

    /** [inner]의 [CONTAINED_RATIO] 이상이 [outer] 안에 들어 있고 [outer]가 더 큰가. 순수 판단. */
    fun mostlyInside(inner: Box, outer: Box): Boolean {
        val area = inner.width.toLong() * inner.height
        if (area <= 0 || outer.width.toLong() * outer.height <= area) return false
        val w = minOf(inner.right, outer.right) - maxOf(inner.left, outer.left)
        val h = minOf(inner.bottom, outer.bottom) - maxOf(inner.top, outer.top)
        if (w <= 0 || h <= 0) return false
        return w.toLong() * h >= area * CONTAINED_RATIO
    }

    /**
     * 다른 블록의 영역 안에 거의 들어가는 블록(구제로 살아난 줄, 흩어진 조각)을 그 블록에 흡수한다 (#225).
     * 안 그러면 문단으로 합쳐진 넓은 영역 안에 작은 번역이 따로 떠서 이미 번역된 문단 위에 겹친다.
     * 글자 체계가 같고 글자 높이가 비슷할 때만, 줄을 위에서 아래 순서로 합친다.
     */
    fun absorbContained(blocks: List<OcrBlock>): List<OcrBlock> {
        val result = blocks.toMutableList()
        var changed = true
        while (changed) {
            changed = false
            outer@ for (i in result.indices) {
                val inner = result[i]
                val ib = inner.bounds?.toBox() ?: continue
                val hi = lineHeight(inner, ib)
                for (j in result.indices) {
                    if (i == j) continue
                    val host = result[j]
                    val hb = host.bounds?.toBox() ?: continue
                    if (!mostlyInside(ib, hb)) continue
                    val ki = OcrScriptSplitter.kindOf(inner.text)
                    val kh = OcrScriptSplitter.kindOf(host.text)
                    if (ki != null && kh != null && ki != kh) continue
                    val hh = lineHeight(host, hb)
                    if (hi <= 0 || hh <= 0 || minOf(hi, hh).toFloat() / maxOf(hi, hh) < MIN_HEIGHT_RATIO) continue
                    result[j] = absorb(host, inner)
                    result.removeAt(i)
                    changed = true
                    break@outer
                }
            }
        }
        return result
    }

    private fun absorb(host: OcrBlock, inner: OcrBlock): OcrBlock {
        val lines = (host.lines + inner.lines).sortedBy { it.bounds?.top ?: Int.MAX_VALUE }
        val ra = host.bounds
        val rb = inner.bounds
        val union = if (ra != null && rb != null) {
            Rect(minOf(ra.left, rb.left), minOf(ra.top, rb.top), maxOf(ra.right, rb.right), maxOf(ra.bottom, rb.bottom))
        } else {
            ra ?: rb
        }
        return OcrBlock(lines.joinToString("\n") { it.text }, union, lines, host.language)
    }

    /** 줄 간격 기준을 믿으려면 모아야 하는 간격 값 수. */
    const val MIN_PITCH_SAMPLES = 3

    /** 기준 줄 간격에 얼마나 비슷해야(±) 같은 문단 간격으로 보는가, 그리고 한도 배수. */
    const val PITCH_TOLERANCE = 1.25f

    /**
     * 간격 값들(줄 높이 대비)에서 이 화면의 문단 줄 간격을 구한다. 값이 [MIN_PITCH_SAMPLES]개보다 적거나
     * 중간값 ±25% 안에 드는 값이 절반 미만이면(목록처럼 들쭉날쭉) null — 믿을 수 없다. 줄 높이의 2배를 넘는 값은 문단 사이로 보고 뺀다.
     */
    fun paragraphPitch(ratios: List<Float>): Float? {
        val usable = ratios.filter { it in 0f..2f }.sorted()
        if (usable.size < MIN_PITCH_SAMPLES) return null
        val median = usable[usable.size / 2]
        if (median <= 0f) return null
        val close = usable.count { it >= median / PITCH_TOLERANCE && it <= median * PITCH_TOLERANCE }
        return if (close * 2 >= usable.size) median else null
    }

    /** 블록 안 이웃한 줄 · 이웃한 블록 사이에서, 글자 높이가 비슷하고 왼쪽이 맞는 쌍의 간격(줄 높이 대비). */
    private fun gapRatios(blocks: List<OcrBlock>): List<Float> {
        val out = mutableListOf<Float>()
        fun add(a: Box, b: Box) {
            val ha = a.height
            val hb = b.height
            if (ha <= 0 || hb <= 0) return
            val avg = (ha + hb) / 2f
            if (minOf(ha, hb).toFloat() / maxOf(ha, hb) < 0.9f) return
            if (kotlin.math.abs(a.left - b.left) > avg * 0.5f) return
            val overlap = minOf(a.right, b.right) - maxOf(a.left, b.left)
            if (overlap < minOf(a.width, b.width) * 0.5f) return
            out += (b.top - a.bottom) / avg
        }
        for (block in blocks) {
            val boxes = block.lines.mapNotNull { it.bounds?.toBox() }
            for (i in 1 until boxes.size) add(boxes[i - 1], boxes[i])
        }
        for (i in 1 until blocks.size) {
            val a = blocks[i - 1].bounds?.toBox() ?: continue
            val b = blocks[i].bounds?.toBox() ?: continue
            val la = blocks[i - 1].lines.lastOrNull()?.bounds?.toBox() ?: a
            val fb = blocks[i].lines.firstOrNull()?.bounds?.toBox() ?: b
            add(la, fb)
        }
        return out
    }

    private fun lineHeight(block: OcrBlock, box: Box): Int {
        val heights = block.lines.mapNotNull { it.bounds?.height()?.takeIf { h -> h > 0 } }
        return if (heights.isEmpty()) box.height else heights.sorted()[heights.size / 2]
    }

    private fun join(a: OcrBlock, b: OcrBlock): OcrBlock {
        val ra = a.bounds
        val rb = b.bounds
        val union = if (ra != null && rb != null) {
            Rect(minOf(ra.left, rb.left), minOf(ra.top, rb.top), maxOf(ra.right, rb.right), maxOf(ra.bottom, rb.bottom))
        } else {
            ra ?: rb
        }
        // 언어 추정은 글자가 더 많은 쪽을 따른다.
        val language = if (a.text.length >= b.text.length) a.language else b.language
        return OcrBlock(a.text + "\n" + b.text, union, a.lines + b.lines, language)
    }
}

private fun Rect.toBox() = Box(left, top, right, bottom)
