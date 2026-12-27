package com.example.translation_poc_app.data

import com.example.translation_poc_app.data.vocabulary.BuiltInDownloadOutcome
import com.example.translation_poc_app.data.vocabulary.BuiltInWordbookSource
import com.example.translation_poc_app.data.vocabulary.BuiltInWordbooks
import com.example.translation_poc_app.data.vocabulary.VocabularyDao
import com.example.translation_poc_app.data.vocabulary.WordEntity
import com.example.translation_poc_app.data.vocabulary.WordMeaningEntity
import com.example.translation_poc_app.data.vocabulary.WordbookEntity
import java.io.File
import java.io.IOException
import java.lang.reflect.Proxy
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class BuiltInWordbooksTest {
    private var saved: WordbookEntity? = null
    private var words: List<Pair<WordEntity, WordMeaningEntity>> = emptyList()

    /** 받기에서 쓰는 두 함수만 흉내 낸다. */
    @Suppress("UNCHECKED_CAST")
    private val dao = Proxy.newProxyInstance(javaClass.classLoader, arrayOf(VocabularyDao::class.java)) { _, method, args ->
        when (method.name) {
            "wordbookByBuiltInId" -> saved?.takeIf { it.builtInId == args[0] }
            "importBuiltIn" -> {
                saved = args[0] as WordbookEntity
                words = args[1] as List<Pair<WordEntity, WordMeaningEntity>>
                1L
            }
            else -> error(method.name)
        }
    } as VocabularyDao

    private fun file(source: BuiltInWordbookSource): ByteArray =
        File("../../dist/wordbooks/app/" + source.url.substringAfter("/wordbooks/app/")).readBytes()

    @Test
    fun `저장소의 파일과 앱에 적어 둔 크기 · 해시 · 단어 수가 같다`() {
        for (source in BuiltInWordbookSource.entries) {
            val bytes = file(source)
            assertEquals(source.id, source.sizeBytes, bytes.size)
            assertEquals(source.id, source.sha256, BuiltInWordbooks.sha256(bytes))
            val parsed = BuiltInWordbooks.parse(String(bytes, Charsets.UTF_8), 1_000_000)
            assertEquals(source.id, source.wordCount, parsed.size)
            assertEquals(source.id, source.wordCount, parsed.distinctBy { it.first.word }.size)
        }
    }

    @Test
    fun `자주 쓰는 단어가 최신순에서 먼저 오고 빈 값은 null이다`() {
        val json = """{"language":"en","target":"ko","words":[
            {"w":"the","p":"관사","m":"그","i":"/ðə/","x":"The cat sat down."},{"w":"be","p":"동사","m":"이다"}]}"""
        val (first, second) = BuiltInWordbooks.parse(json, 100)
        assertTrue(first.first.createdAt > second.first.createdAt)
        assertEquals("/ðə/", first.first.pronunciation)
        assertEquals("The cat sat down.", first.second.sentence)
        assertEquals("ko", second.first.targetLanguage)
        assertNull(second.first.pronunciation)
        assertNull(second.second.sentence)
    }

    @Test
    fun `받으면 단어장으로 넣고, 다시 부르면 받지 않는다`() = runTest {
        var fetched = 0
        val books = BuiltInWordbooks(dao, { url, _ ->
            fetched++
            file(BuiltInWordbookSource.entries.first { it.url == url })
        })
        assertEquals(BuiltInDownloadOutcome.DONE, books.download("en-spoken", "회화 영어"))
        assertEquals("회화 영어", saved?.name)
        assertEquals(719, words.size)
        assertEquals(BuiltInDownloadOutcome.DONE, books.download("en-spoken", "회화 영어"))
        assertEquals(1, fetched)
    }

    @Test
    fun `내용이 다르거나 인터넷이 안 되면 넣지 않는다`() = runTest {
        assertEquals(BuiltInDownloadOutcome.FAILED, BuiltInWordbooks(dao, { _, _ -> "{}".toByteArray() }).download("en-toeic", "토익"))
        assertEquals(BuiltInDownloadOutcome.NETWORK, BuiltInWordbooks(dao, { _, _ -> throw IOException("x") }).download("en-toeic", "토익"))
        assertEquals(BuiltInDownloadOutcome.FAILED, BuiltInWordbooks(dao, { _, _ -> ByteArray(0) }).download("없음", "x"))
        assertNull(saved)
    }
}
