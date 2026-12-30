package com.example.translation_poc_app.translate

import com.example.translation_poc_app.capture.BackgroundSample
import com.example.translation_poc_app.capture.CaptureResult
import com.example.translation_poc_app.capture.FrameStats
import android.graphics.Bitmap
import com.example.translation_poc_app.data.settings.NormalizedRegion
import com.example.translation_poc_app.data.settings.PixelRect
import com.example.translation_poc_app.data.settings.Settings
import com.example.translation_poc_app.ocr.Box
import com.example.translation_poc_app.ocr.OcrBlock
import com.example.translation_poc_app.ocr.OcrBlockMerger
import com.example.translation_poc_app.ocr.OcrCleaner
import com.example.translation_poc_app.ocr.OcrPostProcessor
import com.example.translation_poc_app.ocr.OcrScriptSplitter
import com.example.translation_poc_app.ocr.OcrSpelling
import com.example.translation_poc_app.ocr.OcrResult
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch
import kotlinx.coroutines.supervisorScope
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope

enum class ItemStatus {
    TRANSLATED,

    /** 엔진이 원문 언어를 지원하지 않는다 → 원문만 보여 주고 안내. */
    UNSUPPORTED,

    /** 이 블록만 번역하지 못했다 (다른 블록은 됨). */
    FAILED,
}

/** 결과 시트 한 줄 (NA-19). [translated]는 [status]가 TRANSLATED일 때만 있다. */
data class TranslatedItem(
    val original: String,
    val translated: String?,
    val sourceLanguage: String,
    val status: ItemStatus = ItemStatus.TRANSLATED,
    /** 원문이 화면에 있던 자리 (화면 대비 비율). '원문 위에 덮기'(NA-22)가 쓴다. 모르면 null. */
    val bounds: NormalizedRegion? = null,
    /** 원문 글자 크기 (화면 높이 대비 비율): 가로쓰기는 줄 높이, 세로쓰기는 열 너비. 덮어쓰기 글자 크기의 기준 (#21). 모르면 null. */
    val lineHeight: Float? = null,
    /** 화면에 보이던 원문 줄 수 (세로쓰기는 열 수). */
    val lineCount: Int = 1,
    /** 원문이 가운데 정렬된 여러 줄인가. */
    val centered: Boolean = false,
    /** 원문이 세로쓰기인가. */
    val vertical: Boolean = false,
)

/** 플로팅 버튼 한 번 누른 결과 (NA-18 → NA-19). */
sealed interface TranslationOutcome {
    data class Translated(
        val items: List<TranslatedItem>,
        val engine: EngineId,
        val targetLanguage: String,
        /** 이미 대상 언어라 건너뛴 블록 수. */
        val skipped: Int,
        /** true면 ML Kit 미리 보기라 AI 결과가 곧 이 결과를 바꾼다. 화면에서 다르게 보여 준다. */
        val refining: Boolean = false,
        /** 번역하지 않고 화면에 그대로 남는 글자 블록의 자리(이미 대상 언어 등). 덮어쓰기 막이 늘어나도 이 글자를 가리지 않게 한다 (#226). */
        val obstacles: List<NormalizedRegion> = emptyList(),
        /**
         * 항목 자리([TranslatedItem.bounds])별 원문 둘레의 바탕색 (ARGB, D-105). 색이 고르지 않은 자리는 없다.
         * 자동 번역은 [items]가 같으면 같은 화면으로 보므로, 조금씩 흔들릴 수 있는 색은 항목 밖에 둔다.
         */
        val backgrounds: Map<NormalizedRegion, Int> = emptyMap(),
    ) : TranslationOutcome

    /** 캡처가 전부 검다 → 보안 화면. */
    data object SecureScreen : TranslationOutcome

    /** 읽은 글자가 없거나 언어를 알 수 없는 것뿐. */
    data object NoText : TranslationOutcome

    /** 고른 영역(드래그 · 고정)에 글자가 없다. 영역이 어긋났을 수 있어 따로 안내한다 (#25). */
    data object NoTextInRegion : TranslationOutcome

    /** 읽은 글이 모두 이미 대상 언어. */
    data class AlreadyInTarget(val targetLanguage: String) : TranslationOutcome

    /** @param error 엔진이 알려 준 이유 (모델 내려받기 실패 등). 캡처 · 인식 실패면 null. */
    data class Failed(val reason: String, val error: TranslationError? = null) : TranslationOutcome
}

/**
 * 캡처 → 문자 인식 → 언어 감지 → 엔진 번역을 한 번 돈다 (architecture.md "번역 파이프라인" 2~5).
 * 각 단계는 함수로 받아서 서비스 없이도 시험할 수 있다. 오버레이 표시는 부른 쪽(OverlayController)이 한다.
 */
/** 단계별 소요 시간 (ms). 속도 조정용 로그. */
data class PipelineTimings(
    val capture: Long,
    val ocr: Long = 0,
    val detect: Long = 0,
    val translate: Long = 0,
    val blocks: Int = 0,
    val segments: Int = 0,
    /** 캐시로 번역을 건너뛴 블록 수 (#35). */
    val cachedBlocks: Int = 0,
) {
    val total: Long get() = capture + ocr + detect + translate
}

/** 캡처 프레임에서 [region]만 잘라낸 새 프레임. 원래 비트맵은 그대로 둔다 (부른 쪽이 해제). */
/** 인식 좌표(잘린 영역 기준) → 화면 전체 대비 비율 영역. */
private fun regionOf(rect: android.graphics.Rect, origin: PixelRect?, screenWidth: Int, screenHeight: Int): NormalizedRegion {
    val dx = origin?.left ?: 0
    val dy = origin?.top ?: 0
    return NormalizedRegion.fromPixels(
        PixelRect(rect.left + dx, rect.top + dy, rect.right + dx, rect.bottom + dy),
        screenWidth,
        screenHeight,
    )
}

private fun CaptureResult.Frame.cropped(region: NormalizedRegion): CaptureResult.Frame {
    val rect = region.toPixels(bitmap.width, bitmap.height)
    return CaptureResult.Frame(Bitmap.createBitmap(bitmap, rect.left, rect.top, rect.width, rect.height))
}

class TranslationPipeline(
    private val capture: suspend () -> CaptureResult,
    private val recognize: suspend (CaptureResult.Frame, incremental: Boolean, onProvisional: (OcrResult) -> Unit, skipRescue: (String) -> Boolean, onRescued: (OcrBlock) -> Unit) -> OcrResult,
    private val detect: suspend (OcrResult, targetLanguage: String) -> List<DetectedBlock>,
    private val engineFor: (Settings) -> TranslationEngine,
    /** AI 엔진을 쓸 때 먼저 보여 줄 빠른 엔진(ML Kit). null이면 먼저 보여 주지 않는다. */
    private val previewEngineFor: (Settings) -> TranslationEngine? = { null },
    private val settings: suspend () -> Settings,
    private val onTimings: (PipelineTimings) -> Unit = {},
    /** 진단 로그 (#25). 캡처 크기 · 밝기, 영역, 단계별 결과 수. */
    private val log: (String) -> Unit = {},
    private val clock: () -> Long = System::currentTimeMillis,
) {
    // 블록(원문 글자) 단위 캐시 (#35). 안 바뀐 글자는 번역을 건너뛴다. 크기는 자동(LRU).
    private val translations = BlockCache<TranslationKey, TranslationResult>()

    /**
     * @param region 이 영역만 번역한다 (NA-07). null이면 화면 전체.
     * @param onCaptured 화면을 찍은 직후 — 캡처 동안 숨긴 오버레이를 다시 보여 줄 때.
     * @param onPending 번역할 글자의 자리가 정해졌을 때(번역 전) 그 자리들을 알린다. 오버레이가 로딩 표시를 그린다.
     * @param onPartial 번역이 일부만 끝났을 때 끝난 블록만 담아 부른다 (#41). 마지막 결과는 반환값으로 온다.
     * @param incremental 자동 번역: 직전에 읽은 화면과 견줘 바뀐 영역만 다시 인식한다 (#43).
     */
    suspend fun run(
        region: NormalizedRegion? = null,
        onCaptured: () -> Unit = {},
        onPending: (List<NormalizedRegion>) -> Unit = {},
        onPartial: (TranslationOutcome.Translated) -> Unit = {},
        incremental: Boolean = false,
    ): TranslationOutcome {
        var mark = clock()
        fun lap(): Long = clock().let { now -> (now - mark).also { mark = now } }
        val shot = try {
            capture()
        } finally {
            onCaptured()
        }
        val frame = when (shot) {
            is CaptureResult.Frame -> shot
            CaptureResult.Blank -> return TranslationOutcome.SecureScreen
            is CaptureResult.Failed -> return TranslationOutcome.Failed(shot.reason)
        }

        val captureMs = lap()
        // 문자 인식 좌표(잘린 이미지 기준)를 화면 전체 대비 비율로 바꾸는 값. 비트맵은 아래에서 해제된다.
        val screenWidth = frame.bitmap.width
        val screenHeight = frame.bitmap.height
        val origin = region?.toPixels(screenWidth, screenHeight)
        var stats: FrameStats? = null
        return try {
            val current = settings()
            val target = if (region != null) frame.cropped(region) else frame
            val engine = engineFor(current)
            // 말투 · 용어집은 AI 엔진에만 쓴다 (FL-11). ML Kit에는 넣지 않아 캐시도 나뉘지 않는다.
            val style = if (engine.id != EngineId.ML_KIT) AiStyle(current.aiTone, current.glossary) else AiStyle.NONE
            val lineHeight = { block: OcrBlock -> glyphSize(block)?.let { it.toFloat() / screenHeight } }
            val bounds = { block: OcrBlock -> blockBounds(block)?.let { regionOf(it, origin, screenWidth, screenHeight) } }
            // 인식이 끝나면 비트맵이 해제되므로 막 색에 쓸 표본은 먼저 뽑는다.
            val sample = runCatching { BackgroundSample.of(frame.bitmap) }.getOrNull()
            fun TranslationOutcome.Translated.withBackgrounds() = copy(
                backgrounds = items.mapNotNull { it.bounds }.distinct()
                    .mapNotNull { r -> sample?.around(r)?.let { r to it } }.toMap(),
            )
            // 첫 읽기가 끝나면 구제(느림)와 별개로 그 결과부터 바로 판별 · 번역한다 (#222). 번역은 캐시에 쌓여, 구제까지 끝난 최종 결과는 바뀐 블록만 새로 번역한다.
            val earlyJobs = java.util.Collections.synchronizedList(mutableListOf<Job>())
            // 블록들을 바로 판별 · 번역해 로딩 표시와 부분 결과를 올린다. 번역은 캐시에 쌓인다.
            suspend fun translateEarly(source: OcrResult, eb: List<OcrBlock>, context: List<OcrBlock> = emptyList()) {
                if (eb.isEmpty()) return
                val det = detectIn(source, eb, current.targetLanguage, context)
                // 언어가 맞지 않는(이미 목표 언어 등) 블록은 여기서 빠지고, 번역할 블록만 로딩 표시를 띄운다.
                onPending(det.filter { it.decision.action == BlockAction.TRANSLATE }.mapNotNull { bounds(it.block) })
                val reqs = TranslationAssembler.requests(det, current.targetLanguage, style)
                translateAll(engine, reqs, onProgress = { partial ->
                    TranslationAssembler.assemblePartial(det, partial, engine.id, current.targetLanguage, lineHeight, bounds)?.let { onPartial(it.withBackgrounds()) }
                }) { }
            }
            // supervisorScope는 먼저 시작한 번역이 끝나길 기다린 뒤 스스로 완료된다. 따로 만든 SupervisorJob은 완료되지 않아
            // run()을 부른 작업이 계속 "진행 중"으로 남고, 자동 번역이 다음 화면 변화를 건너뛰었다 (NA-26).
            val ocr = supervisorScope {
                val earlyScope = this
                var firstResult: OcrResult? = null
                try {
                    stats = runCatching { FrameStats.of(target.bitmap) }.getOrNull()
                    log(
                        "캡처 ${screenWidth}x$screenHeight, 인식 대상 ${target.bitmap.width}x${target.bitmap.height}" +
                            (origin?.let { " (영역 ${it.left},${it.top}-${it.right},${it.bottom})" } ?: " (전체)") +
                            " ${stats ?: ""}",
                    )
                    recognize(target, incremental, { first ->
                        firstResult = first
                        earlyJobs += earlyScope.launch {
                            try {
                                translateEarly(first, OcrBlockMerger.merge(OcrScriptSplitter.split(OcrSpelling.process(OcrPostProcessor.process(OcrCleaner.clean(first.blocks))))))
                            } catch (e: CancellationException) {
                                throw e
                            } catch (e: Exception) {
                                log("먼저 번역 실패: ${e.message}")
                            }
                        }
                    }, { text -> LanguagePlan.scriptLanguage(text) == current.targetLanguage }) { rescued ->
                        // 구제로 살아난 줄도 바로 로딩 표시 → 번역을 띄운다 (#224).
                        val source = firstResult ?: return@recognize
                        earlyJobs += earlyScope.launch {
                            try {
                                translateEarly(source, OcrScriptSplitter.split(listOf(rescued)), context = source.blocks)
                            } catch (e: CancellationException) {
                                throw e
                            } catch (e: Exception) {
                                log("구제 줄 번역 실패: ${e.message}")
                            }
                        }
                    }
                } finally {
                    target.bitmap.recycle()
                    frame.bitmap.recycle()
                }
            }
            val ocrMs = lap()
            // 잡음 줄을 빼고, 흔한 오인식(#45)과 사전에 없는 영어 낱말(#235)을 고치고, 쪼개진 문단은 이어 붙여 번역 문맥을 늘린다 (#19).
            val blocks = OcrBlockMerger.merge(OcrScriptSplitter.split(OcrSpelling.process(OcrPostProcessor.process(OcrCleaner.clean(ocr.blocks)))))
            log("인식 블록 ${ocr.blocks.size}개 → 정리 후 ${blocks.size}개")
            if (blocks.isEmpty()) {
                onTimings(PipelineTimings(captureMs, ocrMs))
                return noText(stats, region != null)
            }

            var cached = 0
            val detected = detectIn(ocr, blocks, current.targetLanguage)
            log(
                "언어 감지: " + detected.groupBy { it.decision.action }
                    .map { (action, list) -> "$action ${list.size}개(${list.map { it.decision.language }.distinct().joinToString(",")})" }
                    .joinToString(" / "),
            )
            val detectMs = lap()
            val requests = TranslationAssembler.requests(detected, current.targetLanguage, style)
            // 먼저 번역을 시작했다면 로딩 표시는 이미 떠 있다 — 다시 올리면 먼저 나온 번역이 지워진다.
            if (earlyJobs.isEmpty()) onPending(detected.filter { it.decision.action == BlockAction.TRANSLATE }.mapNotNull { bounds(it.block) })
            val preview = previewEngineFor(current)?.takeIf { it.id != engine.id }
            val results = if (preview == null) {
                translateAll(engine, requests, onProgress = { partial ->
                    TranslationAssembler.assemblePartial(detected, partial, engine.id, current.targetLanguage, lineHeight, bounds)
                        ?.let { onPartial(it.withBackgrounds()) }
                }) { cached++ }
            } else {
                translateWithPreview(engine, preview, requests, onPreview = { quick ->
                    TranslationAssembler.assemblePartial(detected, quick, preview.id, current.targetLanguage, lineHeight, bounds)
                        ?.let { onPartial(it.withBackgrounds().copy(refining = true)) }
                }) { cached++ }
            }
            onTimings(PipelineTimings(captureMs, ocrMs, detectMs, lap(), blocks.size, requests.size, cached))
            val assembled = TranslationAssembler.assemble(
                detected, results, engine.id, current.targetLanguage,
                lineHeightOf = lineHeight,
                boundsOf = bounds,
            )
            when (assembled) {
                TranslationOutcome.NoText -> noText(stats, region != null)
                is TranslationOutcome.Translated -> assembled.withBackgrounds()
                else -> assembled
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: Exception) {
            TranslationOutcome.Failed(e.message ?: e::class.java.simpleName)
        }
    }

    private fun noText(stats: FrameStats?, inRegion: Boolean): TranslationOutcome =
        noTextOutcome(stats, inRegion).also { log("글자 없음 → $it") }

    /**
     * [blocks]의 언어를 정한다. 결과 순서는 [blocks] 그대로. 같은 화면의 다른 글([context])도 근거로 쓰므로
     * 여기서 결정을 캐시하지 않는다. 글자별 판별 캐시는 [LanguageDetector]에 있다.
     */
    internal suspend fun detectIn(
        ocr: OcrResult,
        blocks: List<OcrBlock>,
        target: String,
        context: List<OcrBlock> = emptyList(),
    ): List<DetectedBlock> = detect(ocr.copy(blocks = context + blocks), target).takeLast(blocks.size)

    /**
     * AI 엔진 번역과 ML Kit 번역을 동시에 시작해, ML Kit이 먼저 끝나면 그 결과를 [onPreview]로 먼저 보여 준다.
     * AI 결과가 먼저 도착했거나 ML Kit이 하나도 못 했으면 미리 보기는 건너뛴다. 최종 결과는 항상 AI 엔진의 것이다.
     */
    internal suspend fun translateWithPreview(
        engine: TranslationEngine,
        preview: TranslationEngine,
        requests: List<TranslationRequest>,
        onPreview: (List<EngineResult<TranslationResult>?>) -> Unit,
        onHit: () -> Unit,
    ): List<EngineResult<TranslationResult>> = coroutineScope {
        val main = async { translateAll(engine, requests, onHit = onHit) }
        val quickRequests = requests.map { it.copy(style = AiStyle.NONE) }
        val quick = translateAll(preview, quickRequests) { }
        if (!main.isCompleted && quick.any { it is EngineResult.Ok }) {
            onPreview(quick.map { r -> r.takeIf { it is EngineResult.Ok } })
        }
        main.await()
    }

    /**
     * 블록마다 따로 요청하고 동시에 기다린다. 캐시에 있는 번역은 엔진을 부르지 않고(맞으면 [onHit]), 새로 성공한 번역은
     * 캐시에 넣는다 (실패는 넣지 않아 다음에 다시 시도). ML Kit은 블록 하나씩, AI 엔진(3단계)은 묶음 호출로 바꿀 수 있다.
     */
    internal suspend fun translateAll(
        engine: TranslationEngine,
        requests: List<TranslationRequest>,
        /** 블록이 하나 끝날 때마다 (요청 순서, 아직 안 끝난 칸은 null). 번역을 부른 코루틴의 스레드에서 불린다. */
        onProgress: (List<EngineResult<TranslationResult>?>) -> Unit = {},
        onHit: () -> Unit,
    ): List<EngineResult<TranslationResult>> = coroutineScope {
        val done = arrayOfNulls<EngineResult<TranslationResult>>(requests.size)
        val keys = requests.map { TranslationKey(engine.id, it.text, it.source, it.target, it.style) }
        keys.forEachIndexed { i, key ->
            translations[key]?.let {
                onHit()
                done[i] = EngineResult.Ok(it)
            }
        }
        // 캐시로 일부만 채워졌으면 그것부터 보여 준다.
        if (done.any { it == null } && done.any { it != null }) onProgress(done.toList())
        if (engine.prefersBatch) {
            // AI 엔진: 캐시에 없는 블록을 요청 한 번으로 묶어 보낸다.
            val missing = done.indices.filter { done[it] == null }
            if (missing.isNotEmpty()) {
                val batch = engine.translateBatch(missing.map { requests[it] })
                missing.forEachIndexed { n, i ->
                    val result = batch[n]
                    if (result is EngineResult.Ok) translations[keys[i]] = result.value
                    done[i] = result
                }
            }
            return@coroutineScope done.map { it!! }
        }
        requests.mapIndexed { i, request ->
            async<EngineResult<TranslationResult>> {
                done[i] ?: engine.translate(request).also {
                    if (it is EngineResult.Ok) translations[keys[i]] = it.value
                    done[i] = it
                    if (done.any { r -> r == null }) onProgress(done.toList())
                }
            }
        }.awaitAll()
    }
}

/**
 * 글자를 못 읽었을 때 왜인지 고른다 (#25): 대부분 검은 화면이면 보안 화면, 영역을 골랐으면 영역 안내, 아니면 일반 안내.
 */
internal fun noTextOutcome(stats: FrameStats?, inRegion: Boolean): TranslationOutcome = when {
    stats?.looksSecure == true -> TranslationOutcome.SecureScreen
    inRegion -> TranslationOutcome.NoTextInRegion
    else -> TranslationOutcome.NoText
}

/** 언어 감지 결과 + 엔진 결과 → 결과 시트 목록. Android 의존 없는 순수 로직. */
object TranslationAssembler {

    /** 글자 사이에 띄어쓰기를 하지 않는 언어. 줄을 이을 때 공백을 넣지 않는다. */
    private val NO_SPACE_LANGUAGES = setOf("ja", "zh", "th", "lo", "km", "my")

    /**
     * 블록 안의 줄을 한 문단으로 잇는다. OCR 줄바꿈은 화면 폭 때문에 생긴 것이라 문장 중간에서 끊겨
     * 번역 품질을 떨어뜨린다.
     */
    fun sourceText(block: OcrBlock, language: String): String {
        val lines = block.lines.map { it.text.trim() }.filter { it.isNotEmpty() }
        if (lines.isEmpty()) return block.text.trim()
        val noSpace = language in NO_SPACE_LANGUAGES
        val sb = StringBuilder(lines.first())
        for (line in lines.drop(1)) {
            // 줄 끝에서 잘린 낱말("trans-" + "lation")은 하이픈을 떼고 붙인다 (#19).
            if (!noSpace && sb.length > 1 && sb.endsWith("-") && sb[sb.length - 2].isLetter() && line.first().isLowerCase()) {
                sb.setLength(sb.length - 1)
            } else if (!noSpace) {
                sb.append(' ')
            }
            sb.append(line)
        }
        return sb.toString()
    }

    /** 언어 감지용 한 문단 글자 (줄바꿈 없이). 언어를 아직 모르니 공백으로 잇는다. */
    fun detectionText(block: OcrBlock): String = sourceText(block, "und")

    /** 엔진에 넘길 요청. [BlockAction.TRANSLATE] 블록만, 화면 순서대로. 원문 언어는 감지한 값을 넘긴다. */
    fun requests(
        detected: List<DetectedBlock>,
        targetLanguage: String,
        style: AiStyle = AiStyle.NONE,
    ): List<TranslationRequest> =
        detected.filter { it.decision.action == BlockAction.TRANSLATE }
            .map {
                TranslationRequest(sourceText(it.block, it.decision.language), it.decision.language, targetLanguage, style)
            }

    /**
     * 번역이 일부만 끝난 중간 결과 (#41). [results]는 번역할 블록 순서이고 안 끝난 칸은 null — 그 블록은 뺀다.
     * 번역이 끝난 항목이 아직 없으면 null.
     */
    fun assemblePartial(
        detected: List<DetectedBlock>,
        results: List<EngineResult<TranslationResult>?>,
        engine: EngineId,
        targetLanguage: String,
        lineHeightOf: (OcrBlock) -> Float? = { null },
        boundsOf: (OcrBlock) -> NormalizedRegion? = { null },
    ): TranslationOutcome.Translated? {
        var index = 0
        val ready = detected.filter {
            it.decision.action != BlockAction.TRANSLATE || results.getOrNull(index++) != null
        }
        val outcome = assemble(ready, results.filterNotNull(), engine, targetLanguage, lineHeightOf, boundsOf)
        return (outcome as? TranslationOutcome.Translated)?.takeIf { o -> o.items.any { it.translated != null } }
    }

    fun assemble(
        detected: List<DetectedBlock>,
        results: List<EngineResult<TranslationResult>>,
        engine: EngineId,
        targetLanguage: String,
        /** 블록의 원문 글자 크기 (화면 높이 대비). 안 주면 모름. */
        lineHeightOf: (OcrBlock) -> Float? = { null },
        /** 블록의 화면 위 자리 (비율). 안 주면 자리 정보 없음. */
        boundsOf: (OcrBlock) -> NormalizedRegion? = { null },
    ): TranslationOutcome {
        val expected = detected.count { it.decision.action == BlockAction.TRANSLATE }
        if (results.size != expected) {
            return TranslationOutcome.Failed("번역 결과 수가 맞지 않음 ($expected → ${results.size})")
        }
        // 번역할 블록이 모두 실패했으면(모델 내려받기 실패 등) 목록 대신 이유를 알린다.
        val errors = results.filterIsInstance<EngineResult.Err>()
        if (results.isNotEmpty() && errors.size == results.size &&
            errors.none { it.error is TranslationError.UnsupportedLanguage }
        ) {
            return TranslationOutcome.Failed("번역 실패", errors.first().error)
        }

        val next = results.iterator()
        val items = detected.mapNotNull { (block, decision) ->
            fun item(translated: String?, status: ItemStatus): TranslatedItem {
                val lines = placedLines(block)
                val vertical = isVertical(lines)
                val rows = visualLines(lines.map { it.first }, vertical)
                return TranslatedItem(
                    sourceText(block, decision.language), translated, decision.language, status, boundsOf(block), lineHeightOf(block),
                    lineCount = rows.size.coerceAtLeast(1),
                    centered = !vertical && isCentered(rows),
                    vertical = vertical,
                )
            }
            when (decision.action) {
                BlockAction.TRANSLATE -> when (val result = next.next()) {
                    is EngineResult.Ok -> item(result.value.text, ItemStatus.TRANSLATED)
                    is EngineResult.Err ->
                        item(null, if (result.error is TranslationError.UnsupportedLanguage) ItemStatus.UNSUPPORTED else ItemStatus.FAILED)
                }
                BlockAction.UNSUPPORTED -> item(null, ItemStatus.UNSUPPORTED)
                BlockAction.SKIP_SAME_AS_TARGET, BlockAction.UNKNOWN -> null
            }
        }
        val skipped = detected.count { it.decision.action == BlockAction.SKIP_SAME_AS_TARGET }

        return when {
            items.isNotEmpty() -> TranslationOutcome.Translated(
                items, engine, targetLanguage, skipped,
                obstacles = detected.filter { it.decision.action == BlockAction.SKIP_SAME_AS_TARGET || it.decision.action == BlockAction.UNKNOWN }
                    .mapNotNull { boundsOf(it.block) },
            )
            skipped > 0 -> TranslationOutcome.AlreadyInTarget(targetLanguage)
            else -> TranslationOutcome.NoText
        }
    }
}

/** 자리를 아는 줄의 상자와 글자 수. */
private fun placedLines(block: OcrBlock): List<Pair<Box, Int>> =
    block.lines.mapNotNull { l -> l.bounds?.let { Box(it.left, it.top, it.right, it.bottom) to l.text.length } }

/**
 * 블록의 자리: 줄 상자를 모두 싼 영역. 한 블록을 줄 단위로 나눈 조각들은 나누기 전 영역을 그대로 들고 있어, 그 값을 쓰면
 * 같은 자리의 중복으로 보여 덮어쓰기에서 하나만 남는다 (Q05). 줄 좌표가 없으면 블록의 값.
 */
private fun blockBounds(block: OcrBlock): android.graphics.Rect? {
    val lines = placedLines(block).map { it.first }
    if (lines.isEmpty()) return block.bounds
    return android.graphics.Rect(lines.minOf { it.left }, lines.minOf { it.top }, lines.maxOf { it.right }, lines.maxOf { it.bottom })
}

/** 블록의 원문 글자 크기(px)의 중앙값: 가로쓰기는 줄 높이, 세로쓰기는 열 너비(열의 높이는 글 길이다). 줄 좌표가 없으면 null. */
internal fun glyphSize(block: OcrBlock): Int? {
    val lines = placedLines(block)
    val vertical = isVertical(lines)
    val sizes = lines.map { (box, _) -> if (vertical) box.width else box.height }.filter { it > 0 }.sorted()
    return sizes.getOrNull(sizes.size / 2)
}

/** 세로쓰기인가: 세 글자 이상이면서 폭보다 훨씬 긴 줄이 과반. [lines]는 (상자, 글자 수). */
internal fun isVertical(lines: List<Pair<Box, Int>>): Boolean =
    lines.count { (box, length) -> length >= 3 && box.height > box.width * 1.5f } * 2 > lines.size

/** 한 줄이 여러 조각으로 읽힌 것을 합친, 화면에 보이는 줄(세로쓰기는 열)의 상자. */
internal fun visualLines(boxes: List<Box>, vertical: Boolean): List<Box> {
    val rows = mutableListOf<Box>()
    for (box in boxes.sortedBy { if (vertical) it.left else it.top }) {
        val last = rows.lastOrNull()
        val sameRow = last != null && if (vertical) (box.left + box.right) / 2 < last.right else (box.top + box.bottom) / 2 < last.bottom
        if (sameRow) {
            rows[rows.lastIndex] = Box(minOf(last.left, box.left), minOf(last.top, box.top), maxOf(last.right, box.right), maxOf(last.bottom, box.bottom))
        } else {
            rows += box
        }
    }
    return rows
}

/** 여러 줄의 가운데가 맞고 왼쪽 끝은 어긋나는가. 길이가 모두 같으면 어느 쪽인지 알 수 없어 왼쪽 정렬로 본다. */
internal fun isCentered(rows: List<Box>): Boolean {
    if (rows.size < 2) return false
    val tolerance = rows.sumOf { it.height } / rows.size * 0.5f
    val middles = rows.map { (it.left + it.right) / 2f }
    return middles.max() - middles.min() <= tolerance && rows.maxOf { it.left } - rows.minOf { it.left } > tolerance
}
