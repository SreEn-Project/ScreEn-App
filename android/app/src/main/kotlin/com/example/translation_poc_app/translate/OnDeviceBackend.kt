package com.example.translation_poc_app.translate

import com.google.mlkit.common.MlKitException
import com.google.mlkit.common.model.DownloadConditions
import com.google.mlkit.common.model.RemoteModelManager
import com.google.mlkit.nl.languageid.LanguageIdentification
import com.google.mlkit.nl.languageid.LanguageIdentificationOptions
import com.google.mlkit.nl.languageid.LanguageIdentifier
import com.google.mlkit.nl.translate.TranslateLanguage
import com.google.mlkit.nl.translate.TranslateRemoteModel
import com.google.mlkit.nl.translate.Translation
import com.google.mlkit.nl.translate.Translator
import com.google.mlkit.nl.translate.TranslatorOptions
import java.io.Closeable

/**
 * ML Kit 호출만 감싼 얇은 층 (NA-12). [MlKitTranslationEngine]의 규칙(언어 검사 · 모델 정책 ·
 * 오류 변환)을 ML Kit 없이 테스트할 수 있게 분리했다. 실패는 예외로 던진다.
 */
interface OnDeviceBackend : Closeable {
    fun supportedLanguages(): Set<String>
    suspend fun isDownloaded(language: String): Boolean
    suspend fun download(language: String, wifiOnly: Boolean)
    suspend fun delete(language: String)

    /** 원문 언어 코드. 모르면 null. */
    suspend fun identify(text: String): String?
    suspend fun translate(text: String, source: String, target: String): String
}

class MlKitOnDeviceBackend : OnDeviceBackend {

    private val modelManager = RemoteModelManager.getInstance()

    // 번역기는 언어쌍마다 모델을 메모리에 올린다. 닫지 않으면 언어가 늘 때마다 쌓인다 (Q12).
    private val translators = LeasedCache<String, Translator>(MAX_TRANSLATORS)
    private var languageId: LanguageIdentifier? = null

    override fun supportedLanguages(): Set<String> = TranslateLanguage.getAllLanguages().toSet()

    override suspend fun isDownloaded(language: String): Boolean =
        modelManager.isModelDownloaded(model(language)).await()

    override suspend fun download(language: String, wifiOnly: Boolean) {
        val conditions = DownloadConditions.Builder().apply { if (wifiOnly) requireWifi() }.build()
        modelManager.download(model(language), conditions).await()
    }

    override suspend fun delete(language: String) {
        modelManager.deleteDownloadedModel(model(language)).await()
    }

    override suspend fun identify(text: String): String? =
        languageIdClient().identifyLanguage(text).await().takeIf { it != LanguagePlan.UNDETERMINED }

    override suspend fun translate(text: String, source: String, target: String): String {
        val lease = translators.acquire("$source>$target") {
            Translation.getClient(
                TranslatorOptions.Builder().setSourceLanguage(source).setTargetLanguage(target).build(),
            )
        }
        val task = try {
            lease.value.translate(text)
        } catch (e: Exception) {
            lease.release()
            throw e
        }
        // 코루틴이 취소돼도 ML Kit 작업은 계속 돈다. 기다림이 아니라 작업이 끝날 때 돌려준다.
        task.addOnCompleteListener { lease.release() }
        return task.await()
    }

    @Synchronized
    private fun languageIdClient(): LanguageIdentifier = languageId ?: LanguageIdentification.getClient(
        LanguageIdentificationOptions.Builder().setConfidenceThreshold(CONFIDENCE_THRESHOLD).build(),
    ).also { languageId = it }

    @Synchronized
    override fun close() {
        translators.close()
        languageId?.close()
        languageId = null
    }

    private fun model(language: String) = TranslateRemoteModel.Builder(language).build()

    private companion object {
        const val CONFIDENCE_THRESHOLD = 0.5f

        /** 열어 둘 번역기(언어쌍) 수. 한 화면에 섞이는 언어는 보통 이보다 적다. */
        const val MAX_TRANSLATORS = 4
    }
}

/** ML Kit 오류 코드 → 번역 오류 (순수 함수, NA-12). */
object TranslationErrorMapper {
    fun map(error: Throwable): TranslationError = when (error) {
        is MlKitException -> when (error.errorCode) {
            MlKitException.NETWORK_ISSUE -> TranslationError.Network
            MlKitException.NOT_ENOUGH_SPACE -> TranslationError.NotEnoughSpace
            else -> TranslationError.Unknown(error.message)
        }
        else -> TranslationError.Unknown(error.message)
    }
}
