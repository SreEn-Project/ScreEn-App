package com.example.translation_poc_app.translate

import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

private class FakeTranslator(private val reply: (TranslationRequest) -> EngineResult<TranslationResult>) : TranslationEngine {
    val requests = mutableListOf<TranslationRequest>()
    override val id = EngineId.ML_KIT
    override fun supports(language: String) = true
    override suspend fun translate(request: TranslationRequest): EngineResult<TranslationResult> {
        requests += request
        return reply(request)
    }
    override suspend fun isLanguageAvailable(language: String) = EngineResult.Ok(true)
    override suspend fun downloadLanguage(language: String, policy: ModelDownloadPolicy) = EngineResult.Ok(Unit)
    override suspend fun deleteLanguage(language: String) = EngineResult.Ok(Unit)
    override fun close() {}
}

class WordLookupTest {
    private fun ok(text: String, source: String = "en") =
        EngineResult.Ok(TranslationResult(text, source, "ko", EngineId.ML_KIT))

    private val definition = WordDefinition("사과", "/ˈæp.əl/", "명사", "(과일) 사과")

    private fun lookup(
        translator: FakeTranslator,
        dictionary: WordDictionary? = null,
        word: String = " apple ",
        sentence: String? = "An apple a day.",
    ) = runBlocking { WordLookup(translator, dictionary).lookup(word, sentence, "en", "ko") }

    @Test
    fun `AI가 없으면 번역만 보여 준다`() {
        val translator = FakeTranslator { ok("사과") }
        val found = lookup(translator) as WordLookupOutcome.Found
        assertEquals("사과", found.entry.translation)
        assertNull(found.entry.definition)
        assertNull(found.entry.aiError)
        assertEquals("apple", found.entry.word)
        assertEquals("사과", found.entry.savedMeaning)
        assertEquals(TranslationRequest("apple", "en", "ko"), translator.requests.single())
    }

    @Test
    fun `AI가 있으면 뜻 · 발음 · 품사 · 문맥 뜻이 붙고 저장할 뜻은 AI 뜻이다`() {
        val translator = FakeTranslator { ok("애플") }
        val found = lookup(translator, { _, _, _, _ -> EngineResult.Ok(definition) }) as WordLookupOutcome.Found
        assertEquals(definition, found.entry.definition)
        assertEquals("애플", found.entry.translation)
        assertEquals("사과", found.entry.savedMeaning)
    }

    @Test
    fun `AI가 실패해도 번역은 보여 주고 이유를 남긴다`() {
        val translator = FakeTranslator { ok("사과") }
        val found = lookup(translator, { _, _, _, _ -> EngineResult.Err(TranslationError.Network) }) as WordLookupOutcome.Found
        assertNull(found.entry.definition)
        assertEquals(TranslationError.Network, found.entry.aiError)
        assertEquals("사과", found.entry.savedMeaning)
    }

    @Test
    fun `번역이 실패해도 AI 뜻이 있으면 카드를 만든다`() {
        val translator = FakeTranslator { EngineResult.Err(TranslationError.Network) }
        val found = lookup(translator, { _, _, _, _ -> EngineResult.Ok(definition) }) as WordLookupOutcome.Found
        assertEquals("사과", found.entry.translation)
    }

    @Test
    fun `둘 다 실패하면 번역 엔진이 알려 준 이유로 실패한다`() {
        val translator = FakeTranslator { EngineResult.Err(TranslationError.Network) }
        val failed = lookup(translator, { _, _, _, _ -> EngineResult.Err(TranslationError.Unavailable(null)) })
        assertEquals(WordLookupOutcome.Failed(TranslationError.Network), failed)
    }

    @Test
    fun `빈 단어는 엔진을 부르지 않는다`() {
        val translator = FakeTranslator { ok("x") }
        assertEquals(WordLookupOutcome.Failed(null), lookup(translator, word = "  "))
        assertTrue(translator.requests.isEmpty())
    }

    @Test
    fun `문장이 비면 문맥 없이 조회한다`() {
        val translator = FakeTranslator { ok("사과") }
        var seen: String? = "unset"
        lookup(translator, { _, sentence, _, _ -> seen = sentence; EngineResult.Ok(definition) }, sentence = "  ")
        assertNull(seen)
    }
}
