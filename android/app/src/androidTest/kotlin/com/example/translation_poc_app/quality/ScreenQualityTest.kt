package com.example.translation_poc_app.quality

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Rect
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.util.Log
import androidx.test.ext.junit.runners.AndroidJUnit4
import androidx.test.platform.app.InstrumentationRegistry
import com.example.translation_poc_app.AppGraph
import com.example.translation_poc_app.capture.CaptureResult
import com.example.translation_poc_app.data.settings.NormalizedRegion
import com.example.translation_poc_app.data.settings.Settings
import com.example.translation_poc_app.ocr.LineReader
import com.example.translation_poc_app.ocr.OcrBlock
import com.example.translation_poc_app.ocr.OcrBlockMerger
import com.example.translation_poc_app.ocr.OcrCleaner
import com.example.translation_poc_app.ocr.OcrPostProcessor
import com.example.translation_poc_app.ocr.OcrResult
import com.example.translation_poc_app.ocr.OcrRetryPlan
import com.example.translation_poc_app.ocr.OcrScriptSplitter
import com.example.translation_poc_app.ocr.OcrSpelling
import com.example.translation_poc_app.ocr.PaddleLineReader
import com.example.translation_poc_app.ocr.ScreenTextRecognizer
import com.example.translation_poc_app.translate.BlockDecision
import com.example.translation_poc_app.translate.EngineResult
import com.example.translation_poc_app.translate.LanguageDetector
import com.example.translation_poc_app.translate.MlKitTranslationEngine
import com.example.translation_poc_app.translate.ModelDownloadPolicy
import com.example.translation_poc_app.translate.TranslationEngine
import com.example.translation_poc_app.translate.TranslationOutcome
import com.example.translation_poc_app.translate.TranslationPipeline
import com.example.translation_poc_app.translate.TranslationRequest
import com.example.translation_poc_app.translate.TranslationResult
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import org.json.JSONArray
import org.json.JSONObject
import org.junit.Assert.assertTrue
import org.junit.Test
import org.junit.runner.RunWith
import java.io.File
import java.util.Collections
import java.util.concurrent.ConcurrentHashMap

/**
 * 화면 그림(tools/quality가 만든 PNG + 정답 JSON)을 앱의 번역 파이프라인에 그대로 넣어 결과를 JSONL로 남긴다 (NA-09 · NA-10).
 * 채점은 하지 않는다. 채점 · 비교는 tools/quality/score.py. 실행 방법은 tools/quality/README.md.
 *
 * 조건 네 가지: 원문 언어 자동(auto) · 지정(set) × 전체 읽기(full) · 부분 읽기(partial: 앞 화면을 읽은 뒤 이어서).
 * 캡처는 하지 않는다. 시간은 그림을 받은 뒤부터 잰다.
 */
@RunWith(AndroidJUnit4::class)
class ScreenQualityTest {

    private val instrumentation = InstrumentationRegistry.getInstrumentation()
    private val context = instrumentation.targetContext
    private val args: Bundle = InstrumentationRegistry.getArguments()
    private val root = File(context.getExternalFilesDir(null), "quality")
    private val runs = args.getString("runs", "1").toInt()
    private val only = args.getString("only", "")

    /** false면 언어 모델을 받지 않는다 (개인 휴대폰). 없는 모델은 결과에 실패로 남는다. */
    private val download = args.getString("download", "false").toBoolean()

    private class Screen(val name: String, val truth: JSONObject, val image: File, val previous: File?) {
        val tag: String = truth.getString("tag")
        val language: String = truth.getString("lang")
    }

    private val overlay by lazy { OverlayProbe(context) }

    private fun screens(set: String): List<Screen> = File(root, set).listFiles().orEmpty()
        .filter { it.name.endsWith(".json") && Regex(only).containsMatchIn(it.name) }
        .sortedBy { it.name }
        .map { json ->
            val name = json.name.removeSuffix(".json")
            Screen(name, JSONObject(json.readText()), File(json.parentFile, "$name.png"), File(json.parentFile, "$name.prev.png").takeIf { it.exists() })
        }

    private fun output(name: String) = File(root, "out").apply { mkdirs() }.let { File(it, "$name.jsonl") }.also { it.delete() }

    /**
     * 번역 중에는 모델을 받지 않는다. 앱은 언어를 잘못 짚으면 그 언어 모델을 그 자리에서 받느라 길게는 3분을 기다리는데,
     * 그러면 측정이 네트워크에 좌우된다. 잘못 짚은 글은 실패(FAILED)로 남는다. 자료의 언어 모델은 [prepare]로 미리 받는다.
     */
    private fun engine() = MlKitTranslationEngine(autoDownload = false)

    /** 필요한 모델을 받고(허락됐을 때) 한 번 번역해 모델 불러오기 시간이 화면 시간에 섞이지 않게 한다. */
    private fun prepare(engine: TranslationEngine, source: String, target: String) = runBlocking {
        if (download) for (code in setOf(source, target, "en")) engine.downloadLanguage(code, ModelDownloadPolicy(wifiOnly = false))
        engine.translate(TranslationRequest("1", source, target))
    }

    private fun header(kind: String) = JSONObject()
        .put("type", "header").put("kind", kind).put("device", Build.MODEL).put("abi", Build.SUPPORTED_ABIS.first())
        .put("sdk", Build.VERSION.SDK_INT).put("runs", runs).put("paddle", AppGraph.paddleModels(context).isReady())

    /** 여러 코루틴이 겹쳐 쓴 시간을 한 번씩만 센다. */
    private class Busy {
        private val spans = Collections.synchronizedList(mutableListOf<LongArray>())
        suspend fun <T> during(block: suspend () -> T): T {
            val from = SystemClock.elapsedRealtime()
            try {
                return block()
            } finally {
                spans += longArrayOf(from, SystemClock.elapsedRealtime())
            }
        }

        fun total(): Long {
            var end = 0L
            var sum = 0L
            for ((from, to) in spans.toList().sortedBy { it[0] }.map { it[0] to it[1] }) {
                sum += maxOf(0, to - maxOf(from, end))
                end = maxOf(end, to)
            }
            return sum
        }
    }

    private class Timed(private val inner: TranslationEngine, private val busy: Busy) : TranslationEngine by inner {
        override suspend fun translate(request: TranslationRequest): EngineResult<TranslationResult> = busy.during { inner.translate(request) }
        override fun close() = Unit
    }

    /** 앱의 정리 과정에서 묶기 직전까지 (TranslationPipeline.run과 같은 순서). */
    private fun tidy(result: OcrResult): List<OcrBlock> =
        OcrScriptSplitter.split(OcrSpelling.process(OcrPostProcessor.process(OcrCleaner.clean(result.blocks))))

    private fun json(rect: Rect?) = rect?.let { JSONArray(listOf(it.left, it.top, it.right, it.bottom)) } ?: JSONObject.NULL
    private fun json(region: NormalizedRegion?) =
        region?.let { JSONArray(listOf(it.left, it.top, it.right, it.bottom).map { v -> v.toDouble() }) } ?: JSONObject.NULL

    private inner class Session(val recognizer: ScreenTextRecognizer, val detector: LanguageDetector, val engine: TranslationEngine, val source: String?, val target: String) {
        private val decisions = ConcurrentHashMap<String, BlockDecision>()
        private var ocr: OcrResult? = null
        private var ocrMs = 0L
        private var firstReadMs = 0L
        private var startedAt = 0L
        private var detectBusy = Busy()
        private var translateBusy = Busy()
        private var next: Bitmap? = null

        private val pipeline = TranslationPipeline(
            capture = { CaptureResult.Frame(next!!) },
            recognize = { frame, incremental, onProvisional, skipRescue, onRescued ->
                val from = SystemClock.elapsedRealtime()
                recognizer.recognize(frame.bitmap, source, incremental, {
                    if (firstReadMs == 0L) firstReadMs = SystemClock.elapsedRealtime() - from
                    onProvisional(it)
                }, skipRescue, onRescued).also {
                    ocr = it
                    ocrMs = SystemClock.elapsedRealtime() - from
                }
            },
            detect = { result, to ->
                detectBusy.during { detector.detect(result.blocks, to) }.onEach { decisions[it.block.text] = it.decision }
            },
            engineFor = { Timed(engine, translateBusy) },
            settings = { Settings(targetLanguage = target) },
            log = {},
        )

        fun run(image: File, incremental: Boolean): JSONObject {
            val shot = BitmapFactory.decodeFile(image.path)
            val width = shot.width
            val height = shot.height
            next = shot
            ocr = null; ocrMs = 0; firstReadMs = 0
            detectBusy = Busy(); translateBusy = Busy()
            var firstShown = 0L // 한 코루틴에서만 고친다
            startedAt = SystemClock.elapsedRealtime()
            var total = 0L
            // 파이프라인이 부른 코루틴에 끝나지 않는 SupervisorJob을 달아 두어(TranslationPipeline의 earlyScope) runBlocking 안에서 바로 부르면 돌아오지 않는다.
            // 따로 띄워 결과만 받고 그 작업은 취소한다.
            val outcome = runBlocking {
                val result = CompletableDeferred<TranslationOutcome>()
                val job = CoroutineScope(Dispatchers.Default).launch {
                    try {
                        result.complete(
                            pipeline.run(incremental = incremental, onPartial = {
                                if (firstShown == 0L) firstShown = SystemClock.elapsedRealtime() - startedAt
                            }),
                        )
                    } catch (e: Throwable) {
                        result.completeExceptionally(e)
                    }
                }
                result.await().also {
                    total = SystemClock.elapsedRealtime() - startedAt
                    job.cancel()
                }
            }
            val blocks = ocr?.let { OcrBlockMerger.merge(tidy(it)) }.orEmpty()
            val record = JSONObject()
                .put("outcome", outcome::class.java.simpleName)
                .put("ms", JSONObject()
                    .put("firstRead", firstReadMs).put("ocr", ocrMs).put("detect", detectBusy.total())
                    .put("translate", translateBusy.total()).put("first", if (firstShown > 0) firstShown else total).put("total", total))
                .put("script", ocr?.script?.name ?: JSONObject.NULL)
                .put("blocks", JSONArray(blocks.map { b ->
                    JSONObject().put("lang", decisions[b.text]?.language ?: JSONObject.NULL).put("action", decisions[b.text]?.action?.name ?: JSONObject.NULL)
                        .put("lines", JSONArray(b.lines.map { JSONObject().put("text", it.text).put("box", json(it.bounds)).put("conf", it.confidence.toDouble()) }))
                }))
            if (outcome is TranslationOutcome.Failed) record.put("error", "${outcome.reason} ${outcome.error}")
            if (outcome is TranslationOutcome.Translated) {
                record.put("items", JSONArray(outcome.items.map {
                    JSONObject().put("original", it.original).put("translated", it.translated ?: JSONObject.NULL).put("lang", it.sourceLanguage)
                        .put("status", it.status.name).put("bounds", json(it.bounds)).put("lineHeight", it.lineHeight?.toDouble() ?: JSONObject.NULL)
                }))
                record.put("obstacles", JSONArray(outcome.obstacles.map { json(it) }))
                record.put("overlay", overlay.measure(outcome, width.toFloat(), height.toFloat()))
            }
            return record
        }

        fun lastOcr() = ocr
    }

    /** 부분 읽기가 실제로 어느 길로 갔는지는 인식기 로그로만 알 수 있다 (자기 프로세스 로그). */
    private fun mark(): String = "quality-mark-${SystemClock.elapsedRealtimeNanos()}".also { Log.i(READER_TAG, it) }

    private fun pathSince(mark: String): String {
        val log = ProcessBuilder("logcat", "-d", "-v", "raw", "-t", "600", "-s", "$READER_TAG:I").start().inputStream.bufferedReader().readText()
        val tail = log.substringAfterLast(mark, "")
        return when {
            tail.isEmpty() -> "unknown"
            "만 다시 읽음" in tail -> "partial"
            "바뀐 칸 없음" in tail -> "reuse"
            else -> "full"
        }
    }

    private fun union(lines: JSONArray): Rect {
        val out = Rect()
        for (i in 0 until lines.length()) lines.getJSONObject(i).getJSONArray("box").let { out.union(it.getInt(0), it.getInt(1), it.getInt(2), it.getInt(3)) }
        return out
    }

    /**
     * F16 · F17 원인 가르기: 여러 줄 문단마다 (1) 실제로 몇 조각인지 (2) 그 문단의 줄만 떼어 묶으면 몇 조각인지
     * (3) 거기에 왼쪽 끝까지 맞추면 몇 조각인지. 2에서 줄면 순서 탓(F16), 3에서만 줄면 왼쪽 어긋남 탓(F17).
     */
    private fun mergeProbe(screen: Screen, ocr: OcrResult): JSONArray {
        val pre = tidy(ocr)
        val merged = OcrBlockMerger.merge(pre)
        val truths = screen.truth.getJSONArray("blocks")
        val out = JSONArray()
        for (i in 0 until truths.length()) {
            val t = truths.getJSONObject(i)
            val lines = t.getJSONArray("lines")
            if (lines.length() < 2 || t.getBoolean("vertical")) continue
            val area = union(lines)
            fun inside(r: Rect?) = r != null && area.contains(r.centerX(), r.centerY())
            val own = pre.filter { inside(it.bounds) }
            if (own.isEmpty()) continue
            val flush = own.map { b ->
                fun left(r: Rect?) = r?.let { Rect(area.left, it.top, area.left + it.width(), it.bottom) }
                b.copy(bounds = left(b.bounds), lines = b.lines.map { it.copy(bounds = left(it.bounds)) })
            }
            out.put(JSONObject().put("block", i).put("kind", t.getString("kind")).put("truthLines", lines.length()).put("before", own.size)
                .put("actual", merged.count { b -> b.lines.any { inside(it.bounds) } })
                .put("alone", OcrBlockMerger.merge(own).size).put("flush", OcrBlockMerger.merge(flush).size))
        }
        return out
    }

    /** F18 원인 가르기: 바뀐 글과 작은 글을 하나씩 잘라 확대 없이 · 전체 읽기와 같은 배율로 읽은 글. 앱의 보정 없이 ML Kit만 쓴다. */
    private fun scaleProbe(screen: Screen): JSONArray {
        val truths = screen.truth.getJSONArray("blocks")
        val full = BitmapFactory.decodeFile(screen.image.path)
        val scale = minOf(1f, 2000f / maxOf(full.width, full.height))
        val up = OcrRetryPlan.firstUpscale((full.width * scale).toInt(), (full.height * scale).toInt())
        val out = JSONArray()
        MlKitReader(screen.language).use { reader ->
            for (i in 0 until truths.length()) {
                val block = truths.getJSONObject(i)
                if (block.getBoolean("vertical") || !(block.getBoolean("changed") || block.getString("kind") == "small")) continue
                val area = union(block.getJSONArray("lines")).apply { inset(-24, -24); intersect(0, 0, full.width, full.height) }
                val crop = Bitmap.createBitmap(full, area.left, area.top, area.width(), area.height())
                fun read(factor: Float) =
                    reader.read(Bitmap.createScaledBitmap(crop, maxOf(32, (crop.width * factor).toInt()), maxOf(32, (crop.height * factor).toInt()), true))
                out.put(JSONObject().put("block", i).put("plain", read(scale)).put("upscaled", read(scale * up)).put("factor", up.toDouble()))
            }
        }
        return out
    }

    @Test
    fun screens() {
        val set = args.getString("set", "tuning")
        val all = screens(set)
        assertTrue("그림 없음: ${File(root, set)}", all.isNotEmpty())
        val paddle = AppGraph.paddleModels(context)
        if (download) paddle.ensure(wifiOnly = false)
        val reader: LineReader? = if (paddle.isReady()) PaddleLineReader(paddle.dir) else null
        val modes = args.getString("modes", "auto,set").split(",")
        val engine = engine()
        val detector = LanguageDetector()
        output(args.getString("out", set)).bufferedWriter().use { out ->
            fun write(o: JSONObject) { out.write(o.toString()); out.newLine(); out.flush() }
            write(header("screens").put("set", set))
            for (run in 0 until runs) for ((tag, group) in all.groupBy { it.tag }) {
                val language = group.first().language
                val target = if (language == "ko") "en" else "ko"
                prepare(engine, language, target)
                for (mode in modes) {
                    // 언어마다 새 인식기: 자동 모드의 '직전에 잘 읽은 인식기'가 앞 언어에서 넘어오지 않게 한다. 언어 안의 첫 장만 처음 상태다.
                    ScreenTextRecognizer({ reader }).use { recognizer ->
                        runBlocking { recognizer.warmUp() }
                        for ((index, screen) in group.withIndex()) {
                            fun session() = Session(recognizer, detector, engine, language.takeIf { mode == "set" }, target)
                            fun save(read: String, path: String, r: JSONObject) = write(
                                r.put("type", "screen").put("run", run).put("screen", screen.name).put("tag", tag).put("mode", mode)
                                    .put("read", read).put("path", path).put("cold", index == 0).put("target", target),
                            )
                            val full = session()
                            val record = full.run(screen.image, incremental = false)
                            if (run == 0 && mode == "set") full.lastOcr()?.let { record.put("mergeProbe", mergeProbe(screen, it)) }
                            save("full", "full", record)
                            if (screen.previous != null && set != "sweep") {
                                val partial = session()
                                partial.run(screen.previous, incremental = false)
                                val mark = mark()
                                val second = partial.run(screen.image, incremental = true)
                                val path = pathSince(mark)
                                if (run == 0 && mode == "set") second.put("scaleProbe", scaleProbe(screen))
                                save("partial", path, second)
                            }
                            Log.i(TAG, "$run $mode ${screen.name}")
                        }
                    }
                }
            }
        }
        detector.close()
        engine.close()
    }

    /** ML Kit 번역 점검 문장. `sentences.tsv` 한 줄 = 언어 태그 · 탭 · 글. */
    @Test
    fun sentences() {
        val engine = engine()
        val cases = File(root, args.getString("file", "sentences.tsv")).readLines().filter { it.isNotBlank() }.map { it.split("\t", limit = 2) }
        output(args.getString("out", "sentences")).bufferedWriter().use { out ->
            out.appendLine(header("sentences").toString())
            for (run in 0 until runs) {
                val warm = mutableSetOf<String>()
                for ((tag, text) in cases) {
                    val language = tag.substringBefore("-")
                    if (warm.add(language)) prepare(engine, language, "ko")
                    val from = SystemClock.elapsedRealtime()
                    val result = runBlocking { engine.translate(TranslationRequest(text, language, "ko")) }
                    val ms = SystemClock.elapsedRealtime() - from
                    out.appendLine(JSONObject().put("type", "sentence").put("run", run).put("tag", tag).put("text", text).put("ms", ms)
                        .put("translated", (result as? EngineResult.Ok)?.value?.text ?: JSONObject.NULL)
                        .put("error", (result as? EngineResult.Err)?.error?.toString() ?: JSONObject.NULL).toString())
                }
            }
        }
        engine.close()
    }

    private companion object {
        const val TAG = "ScreenQuality"
        const val READER_TAG = "ScreenTextRecognizer"
    }
}
