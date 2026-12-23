package com.example.translation_poc_app.translate

import kotlinx.coroutines.async
import kotlinx.coroutines.coroutineScope

/** AI가 알려 준 단어 풀이 (AD-02). 비어 있는 항목은 null. */
data class WordDefinition(
    val meaning: String?,
    val pronunciation: String?,
    val partOfSpeech: String?,
    /** 주변 문장 기준 뜻. 문장이 없으면 null. */
    val contextMeaning: String?,
)

/** 단어 풀이를 해 주는 AI (AD-02). 지금은 구현이 없다 (D-098). 실패하면 [EngineResult.Err]. 테스트에서 바꿔 끼운다. */
fun interface WordDictionary {
    suspend fun define(word: String, sentence: String?, source: String, target: String): EngineResult<WordDefinition>
}

/** 사전 카드(X-01)에 보여 줄 내용 (AD-02). */
data class WordEntry(
    val word: String,
    /** ML Kit 등 번역 엔진이 준 번역. 단어 저장 때 뜻이 없으면 이 값을 쓴다. */
    val translation: String,
    val definition: WordDefinition?,
    /** AI 풀이를 받지 못한 이유 (AI를 쓰지 않으면 null). 번역만 보여 주는 이유를 알릴 때 쓴다. */
    val aiError: TranslationError?,
    val sentence: String?,
    val sourceLanguage: String,
    val targetLanguage: String,
) {
    /** 단어장에 저장할 뜻: AI 뜻이 있으면 그것, 없으면 번역. */
    val savedMeaning: String get() = definition?.meaning ?: translation
}

sealed interface WordLookupOutcome {
    data class Found(val entry: WordEntry) : WordLookupOutcome

    /** 번역도 풀이도 못 얻었다. @param error 번역 엔진이 알려 준 이유. */
    data class Failed(val error: TranslationError?) : WordLookupOutcome
}

/**
 * 선택한 단어의 사전 카드 내용을 만든다 (AD-02): 번역 엔진(ML Kit)으로 번역하고, [dictionary](AI 엔진일 때만)로
 * 뜻 · 발음 · 품사 · 문맥 뜻을 받는다. 둘은 동시에 요청한다. AI가 실패해도 번역은 보여 준다.
 * 안드로이드 의존이 없어 단위 테스트할 수 있다.
 */
class WordLookup(
    private val translator: TranslationEngine,
    private val dictionary: WordDictionary?,
) {
    suspend fun lookup(word: String, sentence: String?, sourceLanguage: String, targetLanguage: String): WordLookupOutcome {
        val clean = word.trim()
        if (clean.isEmpty()) return WordLookupOutcome.Failed(null)
        val context = sentence?.trim()?.takeIf { it.isNotEmpty() }
        val source = sourceLanguage.ifBlank { AUTO_LANGUAGE }
        return coroutineScope {
            val translation = async { translator.translate(TranslationRequest(clean, source, targetLanguage)) }
            val definition = dictionary?.let { async { it.define(clean, context, source, targetLanguage) } }
            val translated = translation.await()
            val defined = definition?.await()
            val definitionValue = (defined as? EngineResult.Ok)?.value
            val aiError = (defined as? EngineResult.Err)?.error
            val text = (translated as? EngineResult.Ok)?.value?.text?.trim()?.takeIf { it.isNotEmpty() }
                // 번역 엔진이 실패해도 AI 뜻이 있으면 그것으로 카드를 만든다.
                ?: definitionValue?.meaning
            if (text == null) {
                WordLookupOutcome.Failed((translated as? EngineResult.Err)?.error ?: aiError)
            } else {
                val resolvedSource = (translated as? EngineResult.Ok)?.value?.sourceLanguage ?: source
                WordLookupOutcome.Found(
                    WordEntry(clean, text, definitionValue, aiError, context, resolvedSource, targetLanguage),
                )
            }
        }
    }
}
