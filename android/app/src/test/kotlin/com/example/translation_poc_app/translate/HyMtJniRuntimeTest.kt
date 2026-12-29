package com.example.translation_poc_app.translate

import java.io.File
import java.util.concurrent.CopyOnWriteArrayList
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.async
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeout
import org.junit.After
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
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

        override fun init(libDir: String) { events += "init $libDir" }
        override fun load(path: String, threads: Int, ctx: Int): Int = 0.also { events += "load $threads $ctx" }
        override fun generate(prompt: String, maxTokens: Int): ByteArray? {
            events += "generate"
            started.countDown()
            check(unblock.await(WAIT_S, TimeUnit.SECONDS)) { "막힌 채로 끝나지 않음" }
            events += "returned"
            return if (cancelled.count == 0L) null else "번역".toByteArray()
        }
        override fun cancel() {
            events += "cancel"
            cancelled.countDown()
            unblock.countDown()
        }
        override fun free() { events += "free" }

        /** 취소와 상관없이 생성이 끝까지 간 것처럼 돌려보낸다. */
        fun release() = unblock.countDown()
    }

    private val native = BlockingNative()
    private val logs = CopyOnWriteArrayList<String>()
    private val model = File.createTempFile("hymt", ".gguf")
    private val runtime = HyMtJniRuntime(libDir = { "/lib" }, modelFile = { model }, native = { native }, log = { logs += it })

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
            listOf("init /lib", "load ${HyMtJniRuntime.DEFAULT_THREADS} ${HyMtJniRuntime.CONTEXT_TOKENS}", "generate", "returned", "cancel", "free"),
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

    /**
     * F10 재현 (지금 동작의 기록이며, 바라는 동작이 아니다): 취소 신호를 invokeOnCompletion에 걸어 두어, 막힌 생성이
     * 스스로 끝난 뒤에야 신호가 간다. 고치면 이 시험이 실패한다. 그때는 [BlockingNative.release] 없이
     * 신호가 "returned"보다 먼저 오는 것으로 바꾼다.
     */
    @Test
    fun `F10 - 코루틴을 취소해도 생성이 끝나기 전에는 취소 신호가 가지 않는다`() = runBlocking {
        val job = async(Dispatchers.Default) { runtime.generate("p", 16) }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))

        job.cancel()
        assertFalse("취소 신호가 생성 도중에 도착함: F10이 고쳐졌다", native.cancelled.await(500, TimeUnit.MILLISECONDS))
        assertFalse("취소한 작업이 막힌 생성에 묶여 있어야 한다", job.isCompleted)

        native.release()
        val e = withTimeout(WAIT_S * 1000) { runCatching { job.await() }.exceptionOrNull() }
        withTimeout(WAIT_S * 1000) { job.join() }
        assertTrue("$e", e is CancellationException)
        assertEquals(listOf("generate", "returned", "cancel"), native.events.drop(2))
    }

    /** 대조: 신호만 제때 가면 막힌 생성은 바로 풀린다. 위 시험의 막힘은 가짜 네이티브 탓이 아니다. */
    @Test
    fun `내리기는 생성 도중에 취소 신호를 보내 막힌 생성을 푼다`() = runBlocking {
        val job = async(Dispatchers.Default) { runCatching { runtime.generate("p", 16) } }
        assertTrue(native.started.await(WAIT_S, TimeUnit.SECONDS))

        runtime.unload()
        val result = withTimeout(WAIT_S * 1000) { job.await() }
        assertTrue("$result", result.exceptionOrNull() is HyMtException)
        assertEquals(listOf("generate", "cancel", "returned", "free"), native.events.drop(2))
    }

    private companion object {
        const val WAIT_S = 10L
    }
}
