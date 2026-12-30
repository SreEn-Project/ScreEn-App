package com.example.translation_poc_app.translate

import java.io.File
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.cancelAndJoin
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeout
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

/** 온디바이스 번역 AI 실행기 (NA-27): 가짜 네이티브로 호출 순서와 취소 전달을 확인한다. */
class HyMtJniRuntimeTest {

    /** 진짜 JNI처럼 [generate]가 스레드를 막는다. [cancel] 또는 [release]가 와야 돌아온다. */
    private class BlockingNative : HyMtNativeApi {
        val events = CopyOnWriteArrayList<String>()
        val started = CountDownLatch(1)
        val cancelled = CountDownLatch(1)
        private val unblock = CountDownLatch(1)
        @Volatile var lostSignals = 0
        var loadCode = 0

        override fun init(libDir: String) { events += "init $libDir" }
        override fun load(path: String, threads: Int, ctx: Int): Int = loadCode.also { events += "load $threads $ctx" }
        override fun generate(prompt: String, maxTokens: Int): ByteArray? {
            events += "generate"
            started.countDown()
            check(unblock.await(WAIT_S, TimeUnit.SECONDS)) { "막힌 채로 끝나지 않음" }
            events += "returned"
            return if (cancelled.count == 0L) null else "번역".toByteArray()
        }
        override fun cancel() {
            events += "cancel"
            if (lostSignals-- > 0) return
            cancelled.countDown()
            unblock.countDown()
        }
        override fun free() { events += "free" }

        /** 취소와 상관없이 생성이 끝까지 간 것처럼 돌려보낸다. */
        fun release() = unblock.countDown()
    }

    private var now = 0L
    private val native = BlockingNative()
    private val logs = CopyOnWriteArrayList<String>()
    private val model = File.createTempFile("hymt", ".gguf")
    private val runtime = HyMtJniRuntime(libDir = { "/lib" }, modelFile = { model }, native = { native }, log = { logs += it }, clockMs = { now })

    @After
    fun tearDown() {
        native.release()
        runtime.unload()
        model.delete()
    }

    @Test
    fun `모델을 읽고 번역한 뒤 내린다`() = runBlocking {
        native.release()
        assertEquals("번역", runtime.generate("p", 16))
        runtime.unload()
        assertEquals(
            listOf("init /lib", "load ${HyMtJniRuntime.DEFAULT_THREADS} ${HyMtJniRuntime.CONTEXT_TOKENS}", "generate", "returned", "free"),
            native.events.toList(),
        )
        assertTrue(logs.single().startsWith("model loaded in "))
    }

    @Test
    fun `네이티브 라이브러리가 없으면 만들 때가 아니라 번역할 때 HyMtException이 난다`() = runBlocking {
        val missing = HyMtJniRuntime(libDir = { "/lib" }, modelFile = { model }, native = { throw UnsatisfiedLinkError("no hymt_jni") }, log = {})
        val e = runCatching { missing.generate("p", 16) }.exceptionOrNull()
        assertTrue("$e", e is HyMtException)
    }

    @Test
    fun `F10 - 코루틴을 취소하면 생성 도중에 취소 신호가 가고 생성이 끝난 뒤에 작업이 끝난다`() = runBlocking {
        val job = async(Dispatchers.Default) { runtime.generate("p", 16) }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))

        job.cancel()
        val e = withTimeout(WAIT_S * 1000) { runCatching { job.await() }.exceptionOrNull() }
        withTimeout(WAIT_S * 1000) { job.join() }
        assertTrue("$e", e is CancellationException)
        val events = native.events.drop(2)
        assertEquals(listOf("generate", "cancel"), events.take(2))
        assertEquals("네이티브가 돌아온 뒤에야 작업이 끝나야 한다", "returned", events.last())
    }

    /** 네이티브는 생성을 시작할 때 취소 표시를 지운다. 그 직전에 온 신호는 사라지므로 멈출 때까지 다시 보내야 한다. */
    @Test
    fun `첫 취소 신호가 사라져도 다시 보내 멈춘다`() = runBlocking {
        native.lostSignals = 1
        val job = async(Dispatchers.Default) { runtime.generate("p", 16) }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))

        withTimeout(WAIT_S * 1000 / 2) { job.cancelAndJoin() }
        assertEquals("returned", native.events.last())
        assertTrue(native.events.count { it == "cancel" } >= 2)
    }

    @Test
    fun `취소한 뒤의 다음 번역은 취소 신호를 받지 않는다`() = runBlocking {
        val job = async(Dispatchers.Default) { runtime.generate("p", 16) }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))
        withTimeout(WAIT_S * 1000 / 2) { job.cancelAndJoin() }

        val before = native.events.size
        runCatching { runtime.generate("q", 16) }
        assertEquals(listOf("generate", "returned"), native.events.drop(before))
    }

    /** 대조: 신호만 제때 가면 막힌 생성은 바로 풀린다. 모델을 내릴 때도 신호가 먼저 간다. */
    @Test
    fun `내리기는 생성 도중에 취소 신호를 보내 막힌 생성을 푼다`() = runBlocking {
        val job = async(Dispatchers.Default) { runCatching { runtime.generate("p", 16) } }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))

        runtime.unload()
        val result = withTimeout(WAIT_S * 1000) { job.await() }
        assertTrue("$result", result.exceptionOrNull() is HyMtException)
        assertEquals(listOf("generate", "cancel", "returned", "free"), native.events.drop(2))
    }

    @Test
    fun `내리기도 첫 신호가 사라지면 다시 보낸다`() = runBlocking {
        native.lostSignals = 1
        val job = async(Dispatchers.Default) { runCatching { runtime.generate("p", 16) } }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))

        withTimeout(WAIT_S * 1000 / 2) { withContext(Dispatchers.IO) { runtime.unload() } }
        withTimeout(WAIT_S * 1000) { job.await() }
        assertTrue(native.events.count { it == "cancel" } >= 2)
        assertEquals(listOf("returned", "free"), native.events.takeLast(2))
    }

    private fun loads() = native.events.count { it.startsWith("load") }

    @Test
    fun `읽지 못한 모델은 한동안 다시 읽지 않는다`() = runBlocking {
        native.release()
        native.loadCode = 1
        repeat(5) { assertTrue(runCatching { runtime.generate("$it", 16) }.exceptionOrNull() is HyMtException) }
        assertEquals(1, loads())

        now += HyMtJniRuntime.LOAD_RETRY_MS
        native.loadCode = 0
        assertEquals("번역", runtime.generate("p", 16))
        assertEquals(2, loads())
    }

    @Test
    fun `모델 파일이 바뀌면 기다리지 않고 다시 읽는다`() = runBlocking {
        native.release()
        native.loadCode = 1
        runCatching { runtime.generate("p", 16) }
        native.loadCode = 0
        model.writeText("새 모델")
        assertEquals("번역", runtime.generate("p", 16))
    }

    private companion object {
        const val WAIT_S = 10L
    }
}
