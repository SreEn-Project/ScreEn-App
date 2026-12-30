package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.ColorMatrix
import android.graphics.ColorMatrixColorFilter
import android.graphics.Paint
import android.graphics.Rect
import android.util.Log
import com.example.translation_poc_app.BuildConfig
import com.example.translation_poc_app.autotranslate.FrameSignature
import com.google.android.gms.tasks.Task
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.Text
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions
import com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
import com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.sync.withPermit
import kotlinx.coroutines.withContext
import java.io.Closeable
import kotlin.coroutines.resume
import kotlin.math.ceil
import kotlin.math.floor
import kotlin.math.roundToInt
import kotlin.coroutines.resumeWithException

/**
 * 화면 캡처에서 글자를 읽는다 (NA-09). ML Kit Text Recognition v2, 기기 안에서만 처리.
 * 인식기는 처음 쓸 때 만들고 서비스가 끝날 때 [close]로 닫는다.
 */
class ScreenTextRecognizer(
    /** 자신 없는 줄을 다시 읽는 보조 인식기 (#239). 모델을 아직 못 받았으면 null. */
    private val secondReader: () -> LineReader? = { null },
) : Closeable {

    private val recognizers = mutableMapOf<Script, TextRecognizer>()

    /** 자동 모드에서 직전에 가장 잘 읽은 인식기. 다음에도 먼저 시도한다 (#19). */
    @Volatile
    private var lastWinner: Script = OcrSelection.DEFAULT_FIRST

    /** 직전 입력과 같은 화면이면 다시 읽지 않는다 (#19). 키는 입력 이미지 해시 + 원문 언어. */
    private var cache: Pair<Long, OcrResult>? = null

    /** 직전에 읽은 화면의 밝기 격자와 결과. 자동 번역이 바뀐 영역만 다시 읽을 때 기준으로 쓴다 (#43). */
    private class Baseline(
        val grid: IntArray,
        val width: Int,
        val height: Int,
        val sourceLanguage: String?,
        val result: OcrResult,
    )

    private var baseline: Baseline? = null

    /**
     * [sourceLanguage]에 맞는 인식기로 읽는다 (null = 자동, [OcrSelection.scriptsFor]).
     * 자동 모드는 직전에 잘 읽은 인식기 하나로 먼저 읽는다. 아주 확실하지 않으면 나머지를 병렬로 돌려 줄마다 가장 잘 읽은 걸 고르고,
     * 한중일이 아니면 데바나가리 인식기까지 돌린다. 신뢰도 낮은 줄은 뺀다.
     *
     * [incremental]이면(자동 번역) 직전에 읽은 화면과 견줘 바뀐 영역만 다시 읽고 나머지 블록은 이전 결과를 쓴다 (#43).
     * 비교할 수 없거나 너무 많이 바뀌었으면 통째로 읽는다.
     */
    suspend fun recognize(
        bitmap: Bitmap,
        sourceLanguage: String? = null,
        incremental: Boolean = false,
        /** 첫 읽기가 끝나고 구제(버려진 줄 다시 읽기) 전에 그때까지의 결과를 알린다 (#221). 로딩 표시를 일찍 띄우는 용도. */
        onProvisional: (OcrResult) -> Unit = {},
        /** 이 글자는 구제(다시 읽기)하지 않는다 — 이미 목표 언어인 줄 등 (#222). */
        skipRescue: (String) -> Boolean = { false },
        /** 첫 읽기에서 버려진 줄이 다시 읽혀 살아날 때마다 그 줄을 알린다 (#224). 바로 번역 · 표시하는 용도. */
        onRescued: (OcrBlock) -> Unit = {},
    ): OcrResult {
        this.skipRescue = skipRescue
        this.rescuedSink = onRescued
        val startedAt = android.os.SystemClock.elapsedRealtime()
        // 글자 인식 시간은 픽셀 수에 거의 비례한다. 긴 변을 줄여 읽고, 좌표는 원래 크기로 되돌린다 (#11). 너무 줄이면 작은 글자가 뭉개져 누락되므로 상한을 2000px로 둔다 (#178).
        val scale = minOf(1f, MAX_SIDE.toFloat() / maxOf(bitmap.width, bitmap.height))
        val input = if (scale < 1f) {
            Bitmap.createScaledBitmap(bitmap, (bitmap.width * scale).toInt(), (bitmap.height * scale).toInt(), true)
        } else {
            bitmap
        }
        try {
            val key = fingerprint(input) * 31 + (sourceLanguage?.hashCode() ?: 0)
            synchronized(this) { cache }?.takeIf { it.first == key }?.let {
                Log.i(TAG, "같은 화면 — 인식 결과 재사용")
                return it.second
            }
            val grid = lumaGrid(input)
            if (incremental) {
                readChanged(bitmap, input, grid, sourceLanguage, scale)?.let {
                    synchronized(this) {
                        cache = key to it
                        baseline = Baseline(grid, input.width, input.height, sourceLanguage, it)
                    }
                    return it
                }
            }
            // 작은 글자를 놓치지 않게 처음부터 1.5배 확대해 읽는다 (#211, 실측: 글자 수 +0~22%, 시간 비슷). 너무 커지면 원본 그대로.
            val firstUp = OcrRetryPlan.firstUpscale(input.width, input.height)
            var result = readScaled(input, firstUp, sourceLanguage, scale, onProvisional)
            var wasInverted = false
            // 거의 못 읽은 화면은 어두운 배경의 밝은 글자일 수 있다. 이 경우에만 색을 뒤집어 한 번 더 읽는다 (#21).
            if (OcrSelection.charCount(result.blocks) < OcrSelection.MIN_TRUSTED_CHARS) {
                val inverted = inverted(input)
                try {
                    val second = read(InputImage.fromBitmap(inverted, 0), sourceLanguage, 1f / scale, input.height / scale)
                    if (OcrSelection.score(second) > OcrSelection.score(result)) {
                        Log.i(TAG, "색을 뒤집어 읽은 결과가 더 낫다")
                        result = second
                        wasInverted = true
                    }
                } finally {
                    inverted.recycle()
                }
            }
            // 글자가 작거나 · 못 읽었거나 · 신뢰도가 낮으면 더 확대해 한 번 더 읽는다 (#211).
            val up = OcrRetryPlan.upscaleFor(
                result.blocks,
                OcrRetryPlan.medianLineHeight(result.blocks)?.times(scale),
                input.width,
                input.height,
            )
            // 처음에 이미 확대해 읽었다면 그보다 더 키울 수 있을 때만 다시 읽는다.
            if (up > firstUp * 1.1f) {
                val boosted = enhanced(input, up, wasInverted, filter = wasInverted)
                try {
                    val retry = read(InputImage.fromBitmap(boosted, 0), sourceLanguage, 1f / (scale * up), input.height / scale)
                    if (OcrRetryPlan.preferRetry(result, retry)) {
                        Log.i(TAG, "확대 x%.1f로 읽은 결과가 더 낫다".format(up))
                        result = retry
                    }
                } finally {
                    boosted.recycle()
                }
            }
            // 비교 로그는 같은 화면을 3번 더 읽어 약 2.4초가 늘어난다. 평소엔 끄고, 빌드 옵션 OCR_COMPARE=true일 때만 돈다 (#229).
            if (BuildConfig.DEBUG && BuildConfig.OCR_COMPARE) compareVariants(input, sourceLanguage, scale)
            result = result.copy(blocks = secondOpinion(bitmap, result.blocks))
            synchronized(this) {
                cache = key to result
                // 색을 뒤집어 읽은 화면은 잘라 읽을 때도 뒤집어야 해서 기준으로 삼지 않는다.
                baseline = if (wasInverted) null else Baseline(grid, input.width, input.height, sourceLanguage, result)
            }
            if (BuildConfig.DEBUG) Log.i(TAG, "인식 총 ${android.os.SystemClock.elapsedRealtime() - startedAt}ms")
            return result
        } finally {
            if (input !== bitmap) input.recycle()
        }
    }

    /**
     * 직전 화면과 견줘 바뀐 영역만 다시 읽은 결과. 통째로 읽어야 하면 null.
     * 바뀐 칸이 없으면 이전 결과 그대로 — 기준 격자는 그대로 둔다 (서서히 바뀌는 것도 언젠가 잡힌다).
     */
    private suspend fun readChanged(original: Bitmap, input: Bitmap, grid: IntArray, sourceLanguage: String?, scale: Float): OcrResult? {
        val base = synchronized(this) { baseline } ?: return null
        if (base.sourceLanguage != sourceLanguage || base.width != input.width || base.height != input.height) return null
        // 이전 결과 좌표는 원래 크기다 → 입력 크기로 줄여 견준다.
        val oldBoxes = base.result.blocks.map { b ->
            b.bounds?.let { Box(floor(it.left * scale).toInt(), floor(it.top * scale).toInt(), ceil(it.right * scale).toInt(), ceil(it.bottom * scale).toInt()) }
        }
        return when (val plan = ChangedRegions.plan(base.grid, grid, input.width, input.height, oldBoxes)) {
            ChangedRegions.Plan.Reuse -> {
                Log.i(TAG, "바뀐 칸 없음 — 이전 결과 재사용")
                base.result
            }
            ChangedRegions.Plan.Full -> null
            is ChangedRegions.Plan.Partial -> {
                val fresh = plan.regions.flatMap { box ->
                    val crop = Bitmap.createBitmap(input, box.left, box.top, box.width, box.height)
                    try {
                        read(InputImage.fromBitmap(crop, 0), sourceLanguage, 1f, input.height.toFloat()).blocks
                            .map { it.shifted(box.left, box.top).scaledBy(1f / scale) }
                    } finally {
                        crop.recycle()
                    }
                }
                val kept = plan.keep.map { base.result.blocks[it] }
                Log.i(TAG, "바뀐 ${plan.regions.size}곳만 다시 읽음 — 블록 ${kept.size}개 재사용, ${fresh.size}개 새로")
                OcrResult(
                    base.result.script,
                    (kept + secondOpinion(original, fresh)).sortedWith(compareBy({ it.bounds?.top ?: 0 }, { it.bounds?.left ?: 0 })),
                )
            }
        }
    }

    /** 신뢰도가 낮은 줄만 보조 인식기로 다시 읽어 바꾼다 (#239). 좌표는 [bitmap] 기준이다. 실패하면 원래 결과 그대로. */
    private suspend fun secondOpinion(bitmap: Bitmap, blocks: List<OcrBlock>): List<OcrBlock> {
        val lines = OcrSecondOpinion.candidates(blocks, skipRescue)
        if (lines.isEmpty()) return blocks
        val reader = secondReader() ?: return blocks
        val started = android.os.SystemClock.elapsedRealtime()
        val replaced = HashMap<OcrLine, OcrLine>()
        withContext(Dispatchers.Default) {
            for (line in lines) {
                ensureActive()
                try {
                    val box = line.bounds!!
                    val column = OcrVertical.isColumn(Box(box.left, box.top, box.right, box.bottom), line.text)
                    val (text, score) = (if (column) readColumn(reader, bitmap, box, line.text) else reader.read(bitmap, box, line.text)) ?: continue
                    val better = OcrSecondOpinion.choose(line, text, score) ?: continue
                    replaced[line] = better
                    if (BuildConfig.DEBUG) Log.i(TAG, "보조 인식: [${"%.2f".format(line.confidence)}→${"%.2f".format(score)}] ${line.text.take(30)} → ${better.text.take(30)}")
                } catch (e: CancellationException) {
                    throw e
                } catch (e: Exception) {
                    Log.w(TAG, "보조 인식 실패: ${e.message}")
                    break
                }
            }
        }
        Log.i(TAG, "보조 인식 ${lines.size}줄 → 바꿈 ${replaced.size}줄, ${android.os.SystemClock.elapsedRealtime() - started}ms")
        return OcrSecondOpinion.apply(blocks, replaced)
    }

    /** 세로 열은 그대로 넣으면 한 줄로 눌려 못 읽는다. 글자마다 잘라 가로로 늘어놓은 그림으로 읽는다 (Q04). 나눌 수 없으면 null. */
    private fun readColumn(reader: LineReader, bitmap: Bitmap, box: Rect, original: String): Pair<String, Float>? {
        val pad = box.width() / 10
        val area = Rect(box.left - pad, box.top - pad, box.right + pad, box.bottom + box.width() / 2)
        if (!area.intersect(0, 0, bitmap.width, bitmap.height)) return null
        val w = area.width()
        val h = area.height()
        if (w <= 0 || h <= 0) return null
        val px = IntArray(w * h).also { bitmap.getPixels(it, 0, w, area.left, area.top, w, h) }
        fun luma(p: Int) = FrameSignature.luma((p shr 16) and 0xFF, (p shr 8) and 0xFF, p and 0xFF)
        val ground = IntArray(px.size) { luma(px[it]) }.also { it.sort() }[px.size / 2]
        val ink = FloatArray(h) { y -> (0 until w).count { x -> kotlin.math.abs(luma(px[y * w + x]) - ground) > INK_DIFFERENCE } / w.toFloat() }
        val cuts = OcrVertical.cells(ink, box.width()) ?: return null
        val cell = cuts[1] - cuts[0]
        val row = Bitmap.createBitmap(w * (cuts.size - 1), cell, Bitmap.Config.ARGB_8888)
        try {
            val canvas = Canvas(row)
            canvas.drawColor(px.first { luma(it) == ground })
            for (i in 0 until cuts.size - 1) {
                val src = Rect(area.left, area.top + cuts[i], area.right, minOf(area.top + cuts[i + 1], area.bottom))
                canvas.drawBitmap(bitmap, src, Rect(w * i, 0, w * (i + 1), src.height()), null)
            }
            val (text, score) = reader.read(row, Rect(0, 0, row.width, row.height), original) ?: return null
            return OcrVertical.mergeColumn(original, text, cuts.size - 1)?.let { it to score }
        } finally {
            row.recycle()
        }
    }

    /** [bitmap]을 격자 [ChangedRegions.COLS]×[ChangedRegions.ROWS]칸의 밝기로 줄인다 (칸마다 3×3 표본의 평균). */
    private fun lumaGrid(bitmap: Bitmap): IntArray {
        val w = bitmap.width
        val h = bitmap.height
        val cols = ChangedRegions.COLS
        val rows = ChangedRegions.ROWS
        val out = IntArray(cols * rows)
        val row = IntArray(w)
        val sums = IntArray(cols)
        for (r in 0 until rows) {
            sums.fill(0)
            for (sy in 0 until 3) {
                val y = ((r + (sy + 0.5f) / 3f) * h / rows).toInt().coerceIn(0, h - 1)
                bitmap.getPixels(row, 0, w, 0, y, w, 1)
                for (c in 0 until cols) {
                    for (sx in 0 until 3) {
                        val x = ((c + (sx + 0.5f) / 3f) * w / cols).toInt().coerceIn(0, w - 1)
                        val p = row[x]
                        sums[c] += FrameSignature.luma((p shr 16) and 0xFF, (p shr 8) and 0xFF, p and 0xFF)
                    }
                }
            }
            for (c in 0 until cols) out[r * cols + c] = sums[c] / 9
        }
        return out
    }

    /** [referenceHeight]는 결과 좌표계에서의 화면 전체 높이 — 작은 글자 거르기의 기준 (#178). */
    private suspend fun read(
        image: InputImage,
        sourceLanguage: String?,
        factor: Float,
        referenceHeight: Float,
        onProvisional: ((OcrResult) -> Unit)? = null,
    ): OcrResult {
        val auto = OcrSelection.scriptsFor(sourceLanguage).size > 1
        // 읽는 동안 다른 화면이 바꿔도 이 읽기 안에서는 같은 값을 쓴다.
        val lead = lastWinner
        val first = if (auto) setOf(lead) else OcrSelection.scriptsFor(sourceLanguage)
        val firstFrom = android.os.SystemClock.elapsedRealtime()
        var results = readWith(image, first, factor, referenceHeight)
        val firstMs = android.os.SystemClock.elapsedRealtime() - firstFrom
        var shown = false
        // 아주 확실하게 읽은 인식기도 모르는 문자의 줄은 흔적 없이 빠뜨리므로, 먼저 보여 주고 나머지 인식기로 확인한다 (Q06). 첫 읽기가 아주 느렸으면 하지 않는다 (Q17).
        if (auto && OcrSelection.shouldConfirm(results[0].raw, lead, firstMs, fullRead = onProvisional != null)) {
            val trusted = OcrSelection.isTrusted(results[0].raw, lead)
            if (trusted && onProvisional != null && results[0].filtered.blocks.isNotEmpty()) {
                onProvisional(results[0].filtered)
                shown = true
            }
            Log.i(TAG, "첫 인식기($lead) 결과를 ${if (trusted) "먼저 보여 주고 나머지로 확인한다" else "믿기 어려워 나머지도 읽는다"}")
            if (!trusted && lead == Script.DEVANAGARI) {
                val raw = OcrSelection.indicLines(results[0].raw)
                results = listOf(Read(raw, OcrResult(Script.DEVANAGARI, OcrTinyTextFilter.filter(raw, referenceHeight))))
            }
            results = results + readWith(image, OcrSelection.remainingAuto(lead), factor, referenceHeight)
            if (lead != Script.DEVANAGARI && OcrSelection.needsDevanagari(results.map { it.raw })) {
                // 이 인식기도 모르는 문자(구자라트 · 태국 문자 등)는 엉뚱한 힌디어로 읽으므로, 믿을 만할 때만 쓴다.
                results = results + readWith(image, setOf(Script.DEVANAGARI), factor, referenceHeight)
                    .filter { OcrSelection.isTrusted(it.raw, Script.DEVANAGARI) }
            }
        }
        var best = OcrSelection.pickBest(results.map { it.filtered }) ?: OcrResult(Script.LATIN, emptyList())
        val primary = results.indexOfFirst { it.filtered === best }
        // 여러 인식기로 읽었으면 줄 자리마다 가장 잘 읽은 결과를 고른다. 이미 읽은 결과라 시간이 더 들지 않는다.
        val scriptOf = java.util.IdentityHashMap<OcrLine, Script>()
        var raw = if (primary >= 0) results[primary].raw else emptyList()
        if (primary >= 0 && results.size > 1) {
            val fused = OcrLineFusion.fuse(results.map { it.raw }, primary)
            fused.forEachIndexed { i, blocks -> blocks.forEach { b -> b.lines.forEach { scriptOf[it] = results[i].filtered.script } } }
            raw = fused.flatten()
            best = OcrResult(best.script, OcrTinyTextFilter.filter(OcrSelection.filterLowConfidence(raw), referenceHeight).inReadingOrder())
        }
        // 구제는 시간이 걸리니 먼저 지금 결과를 알려 로딩 표시를 띄우게 한다 (#221).
        if (!shown && best.blocks.isNotEmpty()) onProvisional?.invoke(best)
        if (primary >= 0) {
            // 살아난 줄을 바로 알리는 건 첫 읽기(onProvisional이 있는 읽기)만 — 다시 읽는 변형들이 같은 줄을 겹쳐 알리지 않게.
            val rescued = rescue({ scriptOf[it] ?: best.script }, image, raw, best.blocks, factor, if (onProvisional != null) rescuedSink else null)
            if (rescued.isNotEmpty()) {
                best = best.copy(blocks = (best.blocks + rescued).inReadingOrder())
            }
        }
        // 진단 (#25): 인식기별 글자 수 · 평균 신뢰도, 거르고 남은 글자 수.
        Log.i(TAG, "인식 ${image.width}x${image.height}: " + results.joinToString(" / ") {
            "${it.filtered.script} ${OcrSelection.describe(it.raw)} → 남음 ${OcrSelection.charCount(it.filtered.blocks)}자"
        } + " → 선택 ${best.script}")
        if (auto && best.blocks.isNotEmpty()) lastWinner = best.script
        return best
    }

    private fun List<OcrBlock>.inReadingOrder() = sortedWith(compareBy({ it.bounds?.top ?: 0 }, { it.bounds?.left ?: 0 }))

    @Volatile private var skipRescue: (String) -> Boolean = { false }
    @Volatile private var rescuedSink: (OcrBlock) -> Unit = {}

    private class Read(val raw: List<OcrBlock>, val filtered: OcrResult)

    private suspend fun readWith(image: InputImage, scripts: Set<Script>, factor: Float, referenceHeight: Float): List<Read> = coroutineScope {
        scripts.map { script ->
            async {
                val raw = OcrVertical.dropCrossing(recognizerFor(script).process(image).await().toBlocks(factor))
                val afterConfidence = OcrSelection.filterLowConfidence(raw)
                val filteredBlocks = OcrTinyTextFilter.filter(afterConfidence, referenceHeight)
                if (BuildConfig.DEBUG) logDropped(script, raw, afterConfidence, filteredBlocks)
                Read(raw, OcrResult(script, filteredBlocks))
            }
        }.awaitAll()
    }

    /** [up]배 확대해(1이면 그대로) 읽는다. 좌표는 원래 화면 기준으로 돌려준다. */
    private suspend fun readScaled(input: Bitmap, up: Float, sourceLanguage: String?, scale: Float, onProvisional: ((OcrResult) -> Unit)? = null): OcrResult {
        if (up <= 1f) return read(InputImage.fromBitmap(input, 0), sourceLanguage, 1f / scale, input.height / scale, onProvisional)
        val big = enhanced(input, up, invert = false, filter = false)
        try {
            return read(InputImage.fromBitmap(big, 0), sourceLanguage, 1f / (scale * up), input.height / scale, onProvisional)
        } finally {
            big.recycle()
        }
    }

    /**
     * 디버그 전용 (#217): 같은 화면을 전처리 방식별로 읽어 비교 로그를 남긴다. 결과는 쓰지 않는다.
     * `adb logcat -s ScreenTextRecognizer`로 본다.
     */
    private suspend fun compareVariants(input: Bitmap, sourceLanguage: String?, scale: Float) {
        try {
            val variants = listOf(
                Triple("흑백+대비 x1.0", 1f, true),
                Triple("확대 x1.5", 1.5f, false),
                Triple("확대 x2.0", 2f, false),
                Triple("확대 x2.0 + 흑백+대비", 2f, true),
            )
            fun lines(r: OcrResult) = r.blocks.flatMap { it.lines }.map { it.text.trim() }.filter { it.isNotEmpty() }
            val t0 = System.nanoTime()
            val baseline = read(InputImage.fromBitmap(input, 0), sourceLanguage, 1f / scale, input.height / scale)
            val baseMs = (System.nanoTime() - t0) / 1_000_000
            val base = lines(baseline)
            val baseSet = base.toSet()
            val sb = StringBuilder("전처리 비교 ${input.width}x${input.height}\n")
            sb.append("  원본: ${base.size}줄 ${OcrSelection.charCount(baseline.blocks)}자 신뢰도 ${"%.2f".format(OcrRetryPlan.meanConfidence(baseline.blocks))} ${baseMs}ms\n")
            for ((name, up, filter) in variants) {
                if (maxOf(input.width, input.height) * up > OcrRetryPlan.MAX_UPSCALED_SIDE) continue
                val bmp = enhanced(input, up, false, filter)
                try {
                    val start = System.nanoTime()
                    val r = read(InputImage.fromBitmap(bmp, 0), sourceLanguage, 1f / (scale * up), input.height / scale)
                    val ms = (System.nanoTime() - start) / 1_000_000
                    val ls = lines(r)
                    val added = ls.filter { it !in baseSet }
                    val missing = base.filter { it !in ls.toSet() }
                    sb.append("  $name: ${ls.size}줄 ${OcrSelection.charCount(r.blocks)}자 신뢰도 ${"%.2f".format(OcrRetryPlan.meanConfidence(r.blocks))} ${ms}ms (원본 대비 +${added.size} -${missing.size}, %.1f배)\n".format(ms.toFloat() / maxOf(baseMs, 1)))
                    added.take(8).forEach { sb.append("      + ${it.take(30)}\n") }
                    missing.take(8).forEach { sb.append("      - ${it.take(30)}\n") }
                } finally {
                    bmp.recycle()
                }
            }
            Log.i(TAG, sb.toString())
        } catch (e: Exception) {
            Log.w(TAG, "전처리 비교 실패: ${e.message}")
        }
    }

    /**
     * 흑백 + 대비 보정 + [up]배 확대 (#211). 작고 흐린 글자는 인식기가 놓치기 쉽다.
     * [invert]면 색도 뒤집는다 (어두운 배경의 밝은 글자).
     */
    private fun enhanced(src: Bitmap, up: Float, invert: Boolean, filter: Boolean = true): Bitmap {
        val w = (src.width * up).toInt().coerceAtLeast(1)
        val h = (src.height * up).toInt().coerceAtLeast(1)
        val out = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val k = if (invert) -CONTRAST else CONTRAST
        val offset = (128f * (1f - CONTRAST)).let { if (invert) 255f - it else it }
        val paint = Paint(Paint.FILTER_BITMAP_FLAG).apply {
            if (filter) colorFilter = ColorMatrixColorFilter(
                ColorMatrix(
                    floatArrayOf(
                        k * 0.299f, k * 0.587f, k * 0.114f, 0f, offset,
                        k * 0.299f, k * 0.587f, k * 0.114f, 0f, offset,
                        k * 0.299f, k * 0.587f, k * 0.114f, 0f, offset,
                        0f, 0f, 0f, 1f, 0f,
                    ),
                ),
            )
        }
        Canvas(out).drawBitmap(src, null, Rect(0, 0, w, h), paint)
        return out
    }

    /**
     * 필터에서 버려진 줄을 그 영역만 잘라 확대해 다시 읽는다 (#219). 믿을 만하게 읽히면 줄 하나짜리 블록으로 돌려준다.
     * 비트맵으로 만든 입력일 때만 쓸 수 있다.
     */
    private suspend fun rescue(scriptOf: (OcrLine) -> Script, image: InputImage, raw: List<OcrBlock>, kept: List<OcrBlock>, factor: Float, onRescued: ((OcrBlock) -> Unit)? = null): List<OcrBlock> {
        val src = image.bitmapInternal ?: return emptyList()
        val keptLines = java.util.Collections.newSetFromMap(java.util.IdentityHashMap<OcrLine, Boolean>())
        kept.forEach { b -> keptLines.addAll(b.lines) }
        val candidates = OcrRescuePlan.candidates(raw) { it in keptLines || skipRescue(it.text) }
        if (candidates.isEmpty()) return emptyList()
        val out = java.util.Collections.synchronizedList(mutableListOf<OcrBlock>())
        // 다시 읽는 줄은 서로 독립이라 동시에 읽는다 (#232). 하나씩 읽으면 줄당 0.2~0.4초가 그대로 쌓인다.
        val gate = kotlinx.coroutines.sync.Semaphore(REREAD_PARALLEL)
        kotlinx.coroutines.coroutineScope {
        candidates.map { c -> async {
            val b = c.line.bounds ?: return@async
            // 이미 믿을 만한 줄(크기 때문에만 버려진 줄)은 다시 읽지 않고 바로 살린다 — 시간도 아낀다 (#225).
            if (OcrRescuePlan.trusted(c.line)) {
                val block = OcrBlock(c.line.text, c.line.bounds, listOf(c.line), c.language)
                out += block
                synchronized(out) { onRescued?.invoke(block) }
                if (BuildConfig.DEBUG) Log.i(TAG, "구제(바로): [신뢰도 ${"%.2f".format(c.line.confidence)}] ${c.line.text.take(30)}")
                return@async
            }
            // 결과 좌표 → 입력 비트맵 좌표 (읽을 때 입력 × factor 로 돌려 놓았다).
            val h = ((b.bottom - b.top) / factor).toInt().coerceAtLeast(1)
            val pad = (h * 0.25f).toInt().coerceAtLeast(2)
            val left = ((b.left / factor).toInt() - pad).coerceIn(0, src.width - 1)
            val top = ((b.top / factor).toInt() - pad).coerceIn(0, src.height - 1)
            val right = ((b.right / factor).toInt() + pad).coerceIn(left + 1, src.width)
            val bottom = ((b.bottom / factor).toInt() + pad).coerceIn(top + 1, src.height)
            gate.withPermit { try {
                val crop = Bitmap.createBitmap(src, left, top, right - left, bottom - top)
                val up = OcrRescuePlan.upscaleFor(h)
                val big = Bitmap.createScaledBitmap(crop, (crop.width * up).toInt().coerceAtLeast(1), (crop.height * up).toInt().coerceAtLeast(1), true)
                if (crop !== big) crop.recycle()
                try {
                    // 어두운 바탕의 밝은 이름표처럼 그대로는 못 읽는 줄이 있어, 못 살렸으면 색을 뒤집어 한 번 더 읽는다 (#256).
                    suspend fun reread(bmp: Bitmap): OcrLine? {
                        val lines = recognizerFor(scriptOf(c.line)).process(InputImage.fromBitmap(bmp, 0)).await().toBlocks(1f).flatMap { it.lines }
                        if (lines.isEmpty()) return null
                        val text = lines.joinToString(" ") { it.text.trim() }.trim()
                        val chars = lines.sumOf { l -> l.text.count { !it.isWhitespace() } }.coerceAtLeast(1)
                        val conf = (lines.sumOf { l -> (l.text.count { !it.isWhitespace() } * l.confidence).toDouble() } / chars).toFloat()
                        return OcrLine(text, c.line.bounds, conf)
                    }
                    var again = reread(big)
                    var flipped = false
                    if (again == null || !OcrRescuePlan.accept(c.line, again)) {
                        val flip = inverted(big)
                        try {
                            val second = reread(flip)
                            if (second != null && (again == null || second.confidence > again.confidence)) { again = second; flipped = true }
                        } finally {
                            flip.recycle()
                        }
                    }
                    val text = again?.text ?: ""
                    val conf = again?.confidence ?: 0f
                    if (again != null && OcrRescuePlan.accept(c.line, again)) {
                        val block = OcrBlock(text, c.line.bounds, listOf(again), c.language)
                        out += block
                        synchronized(out) { onRescued?.invoke(block) }
                        if (BuildConfig.DEBUG) Log.i(TAG, "구제: [신뢰도 ${"%.2f".format(c.line.confidence)}→${"%.2f".format(conf)} x${"%.1f".format(up)}${if (flipped) " 색 뒤집음" else ""}] ${c.line.text.take(30)} → ${text.take(30)}")
                    } else if (BuildConfig.DEBUG) {
                        Log.i(TAG, "구제 실패: [신뢰도 ${"%.2f".format(c.line.confidence)}→${"%.2f".format(conf)} x${"%.1f".format(up)}] ${c.line.text.take(30)} → ${text.take(30)}")
                    }
                } finally {
                    big.recycle()
                }
            } catch (e: Exception) {
                Log.w(TAG, "다시 읽기 실패: ${e.message}")
            } }
        } }.forEach { it.await() }
        }
        if (BuildConfig.DEBUG) Log.i(TAG, "구제 시도 ${candidates.size}줄 → 살림 ${out.size}줄")
        return out
    }

    /** 디버그 전용 (#219): 읽었다가 필터에서 버려진 줄과 이유를 남긴다. */
    private fun logDropped(script: Script, raw: List<OcrBlock>, afterConfidence: List<OcrBlock>, kept: List<OcrBlock>) {
        val afterConfidenceLines = java.util.Collections.newSetFromMap(java.util.IdentityHashMap<OcrLine, Boolean>())
        afterConfidence.forEach { b -> afterConfidenceLines.addAll(b.lines) }
        val keptLines = java.util.Collections.newSetFromMap(java.util.IdentityHashMap<OcrLine, Boolean>())
        kept.forEach { b -> keptLines.addAll(b.lines) }
        val sb = StringBuilder("버려진 줄 ($script)")
        var dropped = 0
        for (line in raw.flatMap { it.lines }) {
            if (line in keptLines) continue
            dropped++
            val reason = if (line !in afterConfidenceLines) "신뢰도" else "작은 글자 · 짧은 조각"
            if (dropped <= 40) sb.append("\n").append("  [$reason 신뢰도 ${"%.2f".format(line.confidence)} 높이 ${line.bounds?.height() ?: -1}px] ${line.text.take(40)}")
        }
        if (dropped > 0) Log.i(TAG, sb.append("\n").append("  합계 ${dropped}줄").toString())
    }

    private fun inverted(src: Bitmap): Bitmap {
        val out = Bitmap.createBitmap(src.width, src.height, Bitmap.Config.ARGB_8888)
        val paint = Paint().apply {
            colorFilter = ColorMatrixColorFilter(
                ColorMatrix(
                    floatArrayOf(
                        -1f, 0f, 0f, 0f, 255f,
                        0f, -1f, 0f, 0f, 255f,
                        0f, 0f, -1f, 0f, 255f,
                        0f, 0f, 0f, 1f, 0f,
                    ),
                ),
            )
        }
        Canvas(out).drawBitmap(src, 0f, 0f, paint)
        return out
    }

    /** 이미지 전체를 가볍게 훑은 해시. 같은 화면이면 같고, 시계 · 애니메이션만 달라도 달라진다. */
    private fun fingerprint(bitmap: Bitmap): Long {
        val w = bitmap.width
        val h = bitmap.height
        val row = IntArray(w)
        var hash = 1125899906842597L
        var y = 0
        while (y < h) {
            bitmap.getPixels(row, 0, w, 0, y, w, 1)
            var x = 0
            while (x < w) {
                hash = 31 * hash + row[x]
                x += 2
            }
            y += 2
        }
        return hash * 31 + w * 7919 + h
    }

    private companion object {
        /** 인식에 넣는 이미지의 긴 변 상한(px). 휴대폰 글자 크기는 이 정도로 줄여도 읽힌다. */
        const val MAX_SIDE = 2000
        const val TAG = "ScreenTextRecognizer"

        /** 구제로 다시 읽는 줄을 동시에 읽는 개수. */
        const val REREAD_PARALLEL = 4

        /** 바탕과 밝기가 이만큼 다르면 글자의 잉크로 본다 (0~255). */
        const val INK_DIFFERENCE = 60

        /** 흑백 대비 보정 배율 (128 기준으로 벌린다). */
        const val CONTRAST = 1.4f
    }

    /** 첫 번역이 모델 불러오는 시간을 떠안지 않도록, 빈 이미지 한 장을 읽혀 인식기를 미리 깨운다 (#11). */
    suspend fun warmUp() {
        val blank = Bitmap.createBitmap(64, 64, Bitmap.Config.ARGB_8888)
        try {
            recognize(blank)
        } finally {
            blank.recycle()
        }
    }

    override fun close() {
        synchronized(recognizers) {
            recognizers.values.forEach { it.close() }
            recognizers.clear()
        }
    }

    private fun recognizerFor(script: Script): TextRecognizer = synchronized(recognizers) {
        recognizers.getOrPut(script) {
            TextRecognition.getClient(
                when (script) {
                    Script.LATIN -> TextRecognizerOptions.DEFAULT_OPTIONS
                    Script.KOREAN -> KoreanTextRecognizerOptions.Builder().build()
                    Script.JAPANESE -> JapaneseTextRecognizerOptions.Builder().build()
                    Script.CHINESE -> ChineseTextRecognizerOptions.Builder().build()
                    Script.DEVANAGARI -> DevanagariTextRecognizerOptions.Builder().build()
                },
            )
        }
    }
}

private fun Rect?.scaled(factor: Float): Rect? = this?.takeIf { factor != 1f }?.let {
    Rect((it.left * factor).roundToInt(), (it.top * factor).roundToInt(), (it.right * factor).roundToInt(), (it.bottom * factor).roundToInt())
} ?: this

private fun Rect.moved(dx: Int, dy: Int) = Rect(left + dx, top + dy, right + dx, bottom + dy)

/** 잘라낸 이미지 기준 좌표를 (dx, dy)만큼 옮겨 이미지 전체 기준으로 바꾼다. */
private fun OcrBlock.shifted(dx: Int, dy: Int) = copy(
    bounds = bounds?.moved(dx, dy),
    lines = lines.map { it.copy(bounds = it.bounds?.moved(dx, dy)) },
)

private fun OcrBlock.scaledBy(factor: Float) = if (factor == 1f) this else copy(
    bounds = bounds.scaled(factor),
    lines = lines.map { it.copy(bounds = it.bounds.scaled(factor)) },
)

private fun Text.toBlocks(factor: Float): List<OcrBlock> = textBlocks.flatMap { block ->
    val language = block.recognizedLanguage.ifBlank { "und" }
    fun lineOf(text: String, rect: Rect?, confidence: Float) = OcrLine(
        text = text,
        bounds = rect.scaled(factor),
        // ML Kit이 신뢰도를 못 주면(0 또는 NaN) 버리지 않도록 1로 본다.
        confidence = confidence.takeIf { it > 0f && !it.isNaN() } ?: 1f,
    )
    // 가로로 멀리 떨어진 낱말이 한 줄로 묶였으면 가른다 (#213). 가른 줄은 각각 별도 블록이다.
    val pieces = block.lines.map { line ->
        val words = line.elements.mapNotNull { e -> e.boundingBox?.let { OcrWord(e.text, Box(it.left, it.top, it.right, it.bottom)) } }
        val groups = if (words.size == line.elements.size) OcrLineSplitter.split(line.elements.flatMapIndexed { i, e -> itemsApart(e, words[i]) }) else listOf(words)
        if (groups.size < 2) {
            listOf(lineOf(line.text, line.boundingBox, line.confidence))
        } else {
            groups.map { g ->
                val rect = Rect(g.minOf { it.box.left }, g.minOf { it.box.top }, g.maxOf { it.box.right }, g.maxOf { it.box.bottom })
                lineOf(g.joinToString(" ") { it.text }, rect, line.confidence)
            }
        }
    }
    if (pieces.none { it.size > 1 }) {
        listOf(OcrBlock(block.text, block.boundingBox.scaled(factor), pieces.flatten(), language))
    } else {
        pieces.flatten().map { OcrBlock(it.text, it.bounds, listOf(it), language) }
    }
}

/** 숫자 둘이나 나란한 탭이 한 낱말로 붙었으면 나눈다 (Q20). 글자마다의 상자가 없거나 나눌 곳이 없으면 [word] 그대로. */
private fun itemsApart(element: Text.Element, word: OcrWord): List<OcrWord> {
    val symbols = element.symbols.mapNotNull { s -> s.boundingBox?.let { OcrWord(s.text, Box(it.left, it.top, it.right, it.bottom)) } }
    if (symbols.size != element.symbols.size || symbols.joinToString("") { it.text } != word.text) return listOf(word)
    return OcrLineSplitter.splitWord(symbols).takeIf { it.size > 1 } ?: listOf(word)
}

private suspend fun <T> Task<T>.await(): T = suspendCancellableCoroutine { cont ->
    addOnSuccessListener { cont.resume(it) }
    addOnFailureListener { cont.resumeWithException(it) }
    addOnCanceledListener { cont.cancel() }
}
