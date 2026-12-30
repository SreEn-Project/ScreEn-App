package com.example.translation_poc_app.translate

import com.example.translation_poc_app.ocr.OcrBlock
import com.google.android.gms.tasks.Task
import com.google.mlkit.nl.languageid.LanguageIdentification
import com.google.mlkit.nl.languageid.LanguageIdentificationOptions
import com.google.mlkit.nl.translate.TranslateLanguage
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.async
import kotlinx.coroutines.awaitAll
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.suspendCancellableCoroutine
import java.io.Closeable
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException

/** 블록과 그 블록에 대한 결정. */
data class DetectedBlock(val block: OcrBlock, val decision: BlockDecision)

/**
 * 블록별 원문 언어 감지 (NA-10). ML Kit Language ID, 기기 안에서만 처리.
 * 대상 언어와 같으면 번역을 건너뛰고, 엔진이 지원하지 않는 언어면 표시해 안내할 수 있게 한다.
 */
class LanguageDetector(
    /** 번역 엔진이 원문으로 받는 언어. 기본은 ML Kit 번역(NA-12)이 지원하는 59개. */
    private val supportedSources: Set<String> = TranslateLanguage.getAllLanguages().toSet(),
) : Closeable {

    // 후보를 신뢰도와 함께 모두 받는다. 기준값은 [LanguagePlan]이 적용한다.
    private val client = LanguageIdentification.getClient(
        LanguageIdentificationOptions.Builder().setConfidenceThreshold(MIN_CONFIDENCE).build(),
    )

    // 글자마다 후보만 기억한다 (#35). 결정은 화면의 다른 글에 따라 달라지므로 담지 않는다 — 담으면 다른 화면으로 옮겨 간다.
    private val known = BlockCache<String, List<LanguageCandidate>>()

    /** [blocks]는 화면(또는 영역)의 블록 전체여야 한다. 짧은 글은 나머지 글을 보고 정한다. */
    suspend fun detect(blocks: List<OcrBlock>, targetLanguage: String): List<DetectedBlock> = coroutineScope {
        val evidence = blocks.map { block ->
            async {
                val text = TranslationAssembler.detectionText(block)
                LanguageEvidence(text, block.language, candidates(text))
            }
        }.awaitAll()
        blocks.zip(LanguagePlan.decideAll(evidence, targetLanguage, supportedSources), ::DetectedBlock)
    }

    private suspend fun candidates(text: String): List<LanguageCandidate> {
        known[text]?.let { return it }
        return try {
            client.identifyPossibleLanguages(text).await()
                .map { LanguageCandidate(it.languageTag, it.confidence) }
                .also { known[text] = it }
        } catch (e: CancellationException) {
            throw e
        } catch (_: Exception) {
            emptyList() // 기억하지 않아 다음에 다시 묻는다
        }
    }

    override fun close() = client.close()

    private companion object {
        const val MIN_CONFIDENCE = 0.01f
    }
}

internal suspend fun <T> Task<T>.await(): T = suspendCancellableCoroutine { cont ->
    addOnSuccessListener { cont.resume(it) }
    addOnFailureListener { cont.resumeWithException(it) }
    addOnCanceledListener { cont.cancel() }
}
