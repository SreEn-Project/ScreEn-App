package com.example.translation_poc_app.translate

import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.ExperimentalCoroutinesApi
import kotlinx.coroutines.async
import kotlinx.coroutines.launch
import kotlinx.coroutines.test.advanceTimeBy
import kotlinx.coroutines.test.runCurrent
import kotlinx.coroutines.test.runTest
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** 첫 번역 모델을 다 읽기 전에 다른 모델을 읽기 시작하면 ML Kit 네이티브가 앱을 죽일 수 있다 (Q25). */
@OptIn(ExperimentalCoroutinesApi::class)
class FirstModelLoadTest {
    /** [finish]를 부를 때까지 번역이 끝나지 않는다. */
    private class SlowBackend : OnDeviceBackend {
        val started = mutableListOf<String>()
        private val running = mutableMapOf<String, CompletableDeferred<Unit>>()
        fun finish(source: String) = running.getValue(source).complete(Unit)
        fun fail(source: String) = running.getValue(source).completeExceptionally(IllegalStateException("모델 읽기 실패"))
        override fun supportedLanguages() = setOf("en", "ko", "ja", "zh")
        override suspend fun isDownloaded(language: String) = true
        override suspend fun download(language: String, wifiOnly: Boolean) = Unit
        override suspend fun delete(language: String) = Unit
        override suspend fun identify(text: String): String? = null
        override suspend fun translate(text: String, source: String, target: String): String {
            started += source
            CompletableDeferred<Unit>().also { running[source] = it }.await()
            return "번역"
        }
        override fun close() = Unit
    }

    private val backend = SlowBackend()
    private val gate = FirstRunGate()
    private val engine = MlKitTranslationEngine(backend, loadGate = gate)
    private fun request(source: String) = TranslationRequest("글", source, "ko")

    @Test
    fun `첫 번역이 끝난 뒤에야 나머지를 한꺼번에 시작한다`() = runTest {
        // 서비스와 텍스트 선택은 엔진을 따로 만들지만 네이티브는 프로세스에 하나다.
        val other = MlKitTranslationEngine(backend, loadGate = gate)
        val jobs = listOf(engine to "en", other to "ja", engine to "zh").map { (e, s) -> async { e.translate(request(s)) } }
        runCurrent()
        assertEquals(listOf("en"), backend.started)

        backend.finish("en")
        runCurrent()
        assertEquals(listOf("en", "ja", "zh"), backend.started)
        backend.finish("ja")
        backend.finish("zh")
        assertTrue(jobs.all { it.await() is EngineResult.Ok })
    }

    @Test
    fun `첫 번역을 취소해도 읽기가 끝날 때까지 다른 모델을 읽지 않는다`() = runTest {
        val first = launch { engine.translate(request("en")) }
        runCurrent()
        first.cancel()
        val second = async { engine.translate(request("ja")) }
        runCurrent()
        assertEquals(listOf("en"), backend.started)

        backend.finish("en")
        runCurrent()
        assertEquals(listOf("en", "ja"), backend.started)
        backend.finish("ja")
        assertTrue(second.await() is EngineResult.Ok)
    }

    @Test
    fun `첫 번역이 실패하면 다음 것이 혼자 읽는다`() = runTest {
        val jobs = listOf("en", "ja", "zh").map { async { engine.translate(request(it)) } }
        runCurrent()
        backend.fail("en")
        runCurrent()
        assertEquals(listOf("en", "ja"), backend.started)

        backend.finish("ja")
        runCurrent()
        backend.finish("zh")
        assertEquals(listOf(false, true, true), jobs.map { it.await() is EngineResult.Ok })
    }

    @Test
    fun `첫 번역이 끝나지 않으면 정한 시간 뒤에 나머지를 시작한다`() = runTest {
        val first = launch { engine.translate(request("en")) }
        runCurrent()
        val second = async { engine.translate(request("ja")) }
        advanceTimeBy(FirstRunGate.MAX_WAIT_MS - 1)
        runCurrent()
        assertEquals(listOf("en"), backend.started)

        advanceTimeBy(1)
        runCurrent()
        assertEquals(listOf("en", "ja"), backend.started)
        // 그 뒤에 온 것은 다시 기다리지 않는다.
        val third = async { engine.translate(request("zh")) }
        runCurrent()
        assertEquals(listOf("en", "ja", "zh"), backend.started)

        backend.finish("ja")
        backend.finish("zh")
        assertTrue(second.await() is EngineResult.Ok && third.await() is EngineResult.Ok)
        first.cancel()
    }

    @Test
    fun `첫 번역이 끝나지 않아도 부른 쪽은 취소할 수 있다`() = runTest {
        val first = launch { engine.translate(request("en")) }
        runCurrent()
        first.cancel()
        runCurrent()
        val stopped = first.isCompleted
        backend.finish("en")
        assertTrue(stopped)
    }
}
