package com.example.translation_poc_app.translate

import android.content.Context
import android.util.Log
import java.io.File
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

/** 온디바이스 번역 AI를 돌리는 쪽 (NA-24). 엔진이 이것만 보게 해서 JNI 없이 테스트한다. */
interface HyMtRuntime {
    /** 모델 파일이 기기에 있고 이 기기에서 돌릴 수 있는가. */
    fun isModelReady(): Boolean

    /** 프롬프트를 번역한다. 실패하면 예외 ([HyMtException]). 취소되면 [CancellationException]. */
    suspend fun generate(prompt: String, maxTokens: Int): String

    /** 메모리를 돌려준다. 다음 번역 때 다시 읽는다. */
    fun unload()
}

class HyMtException(message: String) : Exception(message)

/**
 * llama.cpp JNI 구현. 모델은 처음 번역할 때 읽고(약 3초, 메모리 약 2GB) 계속 들고 있는다.
 * 한 번에 하나만 돌린다. 취소되면 생성을 중간에 멈춘다.
 */
class HyMtJniRuntime(
    private val context: Context,
    private val modelFile: () -> File,
    private val threads: Int = DEFAULT_THREADS,
) : HyMtRuntime {

    private val lock = Mutex()
    private var loaded: File? = null

    override fun isModelReady(): Boolean = modelFile().let { it.isFile && it.length() > MIN_MODEL_BYTES }

    override suspend fun generate(prompt: String, maxTokens: Int): String = lock.withLock {
        withContext(Dispatchers.Default) {
            ensureLoaded()
            try {
                val bytes = runCancellable(prompt, maxTokens) ?: throw HyMtException("생성 실패")
                String(bytes, Charsets.UTF_8)
            } catch (e: CancellationException) {
                HyMtNative.cancel()
                throw e
            }
        }
    }

    // 생성은 JNI 안에서 오래 막히므로, 코루틴이 취소되면 네이티브에 중단 신호를 보낸다.
    private suspend fun runCancellable(prompt: String, maxTokens: Int): ByteArray? =
        kotlinx.coroutines.suspendCancellableCoroutine { cont ->
            val job = cont.context[kotlinx.coroutines.Job]
            val watcher = job?.invokeOnCompletion { if (job.isCancelled) HyMtNative.cancel() }
            try {
                cont.resumeWith(Result.success(HyMtNative.generate(prompt, maxTokens)))
            } catch (t: Throwable) {
                cont.resumeWith(Result.failure(t))
            } finally {
                watcher?.dispose()
            }
        }

    private fun ensureLoaded() {
        val file = modelFile()
        if (loaded == file) return
        if (!file.isFile) throw HyMtException("모델 파일 없음")
        try {
            HyMtNative.init(context.applicationInfo.nativeLibraryDir)
        } catch (e: UnsatisfiedLinkError) {
            throw HyMtException("네이티브 라이브러리 없음: ${e.message}")
        }
        val t0 = System.nanoTime()
        val code = HyMtNative.load(file.absolutePath, threads, CONTEXT_TOKENS)
        if (code != 0) throw HyMtException("모델 읽기 실패($code)")
        Log.i(TAG, "model loaded in ${(System.nanoTime() - t0) / 1_000_000} ms")
        loaded = file
    }

    @Synchronized
    override fun unload() {
        if (loaded != null) {
            HyMtNative.free()
            loaded = null
        }
    }

    companion object {
        const val TAG = "hymt"

        /** 측정에서 4스레드가 가장 빨랐다 (Note20, docs/ai-poc 참고). */
        const val DEFAULT_THREADS = 4
        const val CONTEXT_TOKENS = 2048

        /** 1.1GB 모델이 덜 받아진 파일을 걸러내는 하한. */
        const val MIN_MODEL_BYTES = 500L * 1024 * 1024
    }
}
