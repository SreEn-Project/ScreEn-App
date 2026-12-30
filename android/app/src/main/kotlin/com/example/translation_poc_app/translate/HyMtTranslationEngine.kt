package com.example.translation_poc_app.translate

import kotlinx.coroutines.CancellationException

/**
 * 온디바이스 번역 AI 엔진 (NA-27, Hy-MT3 1.8B). 키 · 인터넷 없이 기기 안에서 돈다.
 * 1단계 언어는 한국어 → 영어 · 일본어. 그 밖의 언어쌍은 [TranslationError.UnsupportedLanguage]로 돌려줘
 * [FallbackTranslationEngine]이 ML Kit으로 넘기게 한다. 모델이 없으면 [TranslationError.ModelNotDownloaded].
 */
class HyMtTranslationEngine(private val runtime: HyMtRuntime) : TranslationEngine {

    override val id = EngineId.HYMT

    // 온도 0이라 같은 글에는 늘 같은 답이 온다. 빈 답을 준 프롬프트를 다시 묻지 않는다 (모델이 바뀌면 다시 묻는다).
    private val emptyReplies = BlockCache<String, Unit>()

    override fun supports(language: String) = language in LANGUAGE_NAMES

    override fun supportsPair(source: String, target: String) = source in SUPPORTED_SOURCES && target in LANGUAGE_NAMES

    override suspend fun translate(request: TranslationRequest): EngineResult<TranslationResult> {
        if (request.text.isBlank() || request.source == request.target) {
            return EngineResult.Ok(TranslationResult(request.text, request.source, request.target, id))
        }
        if (request.source != AUTO_LANGUAGE && request.source !in LANGUAGE_NAMES) {
            return EngineResult.Err(TranslationError.UnsupportedLanguage(request.source))
        }
        val targetName = LANGUAGE_NAMES[request.target]
            ?: return EngineResult.Err(TranslationError.UnsupportedLanguage(request.target))
        if (request.source == AUTO_LANGUAGE) return EngineResult.Err(TranslationError.LanguageUndetermined)
        // 1단계는 한국어 원문만. 다른 원문은 ML Kit이 더 안정적이다.
        if (request.source !in SUPPORTED_SOURCES) {
            return EngineResult.Err(TranslationError.UnsupportedLanguage(request.source))
        }
        if (!runtime.isModelReady()) return EngineResult.Err(TranslationError.ModelNotDownloaded(listOf(MODEL_LABEL)))
        val prompt = buildPrompt(request.text, targetName)
        val emptyKey = runtime.modelStamp() + prompt
        if (emptyReplies[emptyKey] != null) return EngineResult.Err(TranslationError.Unknown("빈 응답"))
        return try {
            val out = clean(runtime.generate(prompt, maxTokensFor(request.text)))
            if (out.isEmpty()) {
                emptyReplies[emptyKey] = Unit
                EngineResult.Err(TranslationError.Unknown("빈 응답"))
            } else {
                EngineResult.Ok(TranslationResult(out, request.source, request.target, id))
            }
        } catch (e: CancellationException) {
            throw e
        } catch (e: OutOfMemoryError) {
            EngineResult.Err(TranslationError.Unavailable("메모리 부족"))
        } catch (e: Exception) {
            EngineResult.Err(TranslationError.Unavailable(e.message))
        }
    }

    override suspend fun isLanguageAvailable(language: String): EngineResult<Boolean> =
        EngineResult.Ok(runtime.isModelReady())

    override suspend fun downloadLanguage(language: String, policy: ModelDownloadPolicy): EngineResult<Unit> =
        EngineResult.Ok(Unit)

    override suspend fun deleteLanguage(language: String): EngineResult<Unit> = EngineResult.Ok(Unit)

    override fun close() = runtime.unload()

    companion object {
        const val MODEL_LABEL = "hymt3-1.8b"

        /** 프롬프트를 바꾸면 올린다 (캐시 키에 넣을 값). */
        const val PROMPT_VERSION = 1

        val LANGUAGE_NAMES = mapOf("ko" to "Korean", "en" to "English", "ja" to "Japanese")
        val SUPPORTED_SOURCES = setOf("ko")

        private const val BEGIN = "<｜hy_begin▁of▁sentence｜>"
        private const val USER = "<｜hy_User｜>"
        private const val ASSISTANT = "<｜hy_Assistant｜>"

        /** Note20 측정에 쓴 형식 그대로 (docs/ai-poc 참고). 온도 0 · 종료 토큰 120020은 네이티브가 지정한다. */
        internal fun buildPrompt(text: String, targetName: String): String =
            BEGIN + USER +
                "Translate the following text into $targetName.\n" +
                "Output only the translation without any additional explanation.\n\n" +
                text + ASSISTANT

        /** 글자 수에 비례해 넉넉히, 상한은 컨텍스트 안에서. */
        internal fun maxTokensFor(text: String): Int = (text.length * 3 + 64).coerceIn(96, 768)

        internal fun clean(raw: String): String = raw.replace("[end of text]", "").trim()
    }
}
