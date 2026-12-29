package com.example.translation_poc_app.translate

import android.content.Context
import android.util.Log
import java.io.File
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext

/** 온디바이스 번역 AI를 돌리는 쪽 (NA-27). 엔진이 이것만 보게 해서 JNI 없이 테스트한다. */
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
    private val libDir: () -> String,
    private val modelFile: () -> File,
    private val threads: Int = DEFAULT_THREADS,
    private val idleUnloadMs: Long = IDLE_UNLOAD_MS,
    /** 처음 쓸 때 꺼낸다: [HyMtNative]는 건드리는 순간 라이브러리를 읽어, 지원하지 않는 ABI에서는 오류가 난다. */
    private val native: () -> HyMtNativeApi = { HyMtNative },
    private val log: (String) -> Unit = { Log.i(TAG, it) },
) : HyMtRuntime {

    constructor(context: Context, modelFile: () -> File) : this({ context.applicationInfo.nativeLibraryDir }, modelFile)

    private val lock = Mutex()
    private var loaded: File? = null
    private val scope = kotlinx.coroutines.CoroutineScope(kotlinx.coroutines.SupervisorJob() + Dispatchers.Default)
    private var idleJob: kotlinx.coroutines.Job? = null

    override fun isModelReady(): Boolean = modelFile().let { it.isFile && it.length() > MIN_MODEL_BYTES }

    override suspend fun generate(prompt: String, maxTokens: Int): String = lock.withLock {
        idleJob?.cancel()
        try {
            withContext(Dispatchers.Default) {
                ensureLoaded()
                try {
                    val bytes = runCancellable(prompt, maxTokens) ?: throw HyMtException("생성 실패")
                    String(bytes, Charsets.UTF_8)
                } catch (e: CancellationException) {
                    native().cancel()
                    throw e
                }
            }
        } finally {
            scheduleIdleUnload()
        }
    }

    // 한동안 번역이 없으면 모델(메모리 약 2GB)을 내린다. 다음 번역 때 다시 읽는다.
    private fun scheduleIdleUnload() {
        idleJob?.cancel()
        idleJob = scope.launch {
            delay(idleUnloadMs)
            lock.withLock { unloadLocked() }
        }
    }

    // 생성은 JNI 안에서 오래 막히므로, 코루틴이 취소되면 네이티브에 중단 신호를 보낸다.
    private suspend fun runCancellable(prompt: String, maxTokens: Int): ByteArray? =
        kotlinx.coroutines.suspendCancellableCoroutine { cont ->
            val job = cont.context[kotlinx.coroutines.Job]
            val watcher = job?.invokeOnCompletion { if (job.isCancelled) native().cancel() }
            try {
                cont.resumeWith(Result.success(native().generate(prompt, maxTokens)))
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
            native().init(libDir())
        } catch (e: UnsatisfiedLinkError) {
            throw HyMtException("네이티브 라이브러리 없음: ${e.message}")
        }
        val t0 = System.nanoTime()
        val code = native().load(file.absolutePath, threads, CONTEXT_TOKENS)
        if (code != 0) throw HyMtException("모델 읽기 실패($code)")
        log("model loaded in ${(System.nanoTime() - t0) / 1_000_000} ms")
        loaded = file
    }

    override fun unload() {
        native().cancel()
        runBlocking { lock.withLock { unloadLocked() } }
    }

    private fun unloadLocked() {
        if (loaded != null) {
            native().free()
            loaded = null
        }
    }

    companion object {
        const val TAG = "hymt"

        /** 측정에서 4스레드가 가장 빨랐다 (Note20, docs/ai-poc 참고). */
        const val DEFAULT_THREADS = 4
        const val CONTEXT_TOKENS = 2048

        /** 이만큼 번역이 없으면 모델을 메모리에서 내린다. */
        const val IDLE_UNLOAD_MS = 3 * 60 * 1000L

        /** 1.1GB 모델이 덜 받아진 파일을 걸러내는 하한. */
        const val MIN_MODEL_BYTES = 500L * 1024 * 1024
    }
}
