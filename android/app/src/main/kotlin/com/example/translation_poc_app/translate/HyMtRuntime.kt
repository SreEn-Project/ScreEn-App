package com.example.translation_poc_app.translate

import android.content.Context
import android.util.Log
import java.io.File
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.CoroutineStart
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.NonCancellable
import kotlinx.coroutines.awaitCancellation
import kotlinx.coroutines.coroutineScope
import kotlinx.coroutines.delay
import kotlinx.coroutines.ensureActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull

/** 온디바이스 번역 AI를 돌리는 쪽 (NA-27). 엔진이 이것만 보게 해서 JNI 없이 테스트한다. */
interface HyMtRuntime {
    /** 모델 파일이 기기에 있고 이 기기에서 돌릴 수 있는가. */
    fun isModelReady(): Boolean

    /** 지금 모델 파일을 가리키는 값. 파일이 바뀌면 달라진다. 모델에 딸린 기억(실패 · 빈 답)을 버릴 때를 안다. */
    fun modelStamp(): String = ""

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
    private val clockMs: () -> Long = { System.nanoTime() / 1_000_000 },
) : HyMtRuntime {

    constructor(context: Context, modelFile: () -> File) : this({ context.applicationInfo.nativeLibraryDir }, modelFile)

    private val lock = Mutex()
    @Volatile private var loaded: File? = null

    /** 읽지 못한 모델([modelStamp])과 그 시각. [lock] 안에서만 쓴다. */
    private var failedLoad: Pair<String, Long>? = null
    private val scope = kotlinx.coroutines.CoroutineScope(kotlinx.coroutines.SupervisorJob() + Dispatchers.Default)
    private var idleJob: kotlinx.coroutines.Job? = null

    override fun isModelReady(): Boolean = modelFile().let { it.isFile && it.length() > MIN_MODEL_BYTES }

    override fun modelStamp(): String = modelFile().let { "${it.path}:${it.length()}:${it.lastModified()}" }

    override suspend fun generate(prompt: String, maxTokens: Int): String = lock.withLock {
        idleJob?.cancel()
        try {
            withContext(Dispatchers.Default) {
                ensureLoaded()
                val bytes = runCancellable(prompt, maxTokens) ?: throw HyMtException("생성 실패")
                String(bytes, Charsets.UTF_8)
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

    /**
     * 생성은 JNI 안에서 스레드를 막으므로, 취소되면 옆의 코루틴이 네이티브에 중단 신호를 보낸다.
     * 네이티브는 생성을 시작할 때 취소 표시를 지워 그 직전의 신호를 잃을 수 있다 → 돌아올 때까지 다시 보낸다.
     * 네이티브가 돌아온 뒤에 끝나므로 다음 생성과 겹치지 않고, 남은 신호가 다음 생성을 끊지도 않는다.
     */
    private suspend fun runCancellable(prompt: String, maxTokens: Int): ByteArray? = coroutineScope {
        val returned = CompletableDeferred<Unit>()
        // UNDISPATCHED: 시작하기 전에 취소되면 신호를 보내지 못하므로 바로 기다리기 시작한다.
        val canceller = launch(start = CoroutineStart.UNDISPATCHED) {
            try {
                awaitCancellation()
            } finally {
                withContext(NonCancellable) {
                    while (!returned.isCompleted) {
                        native().cancel()
                        withTimeoutOrNull(CANCEL_RETRY_MS) { returned.await() }
                    }
                }
            }
        }
        try {
            ensureActive()
            native().generate(prompt, maxTokens)
        } finally {
            returned.complete(Unit)
            canceller.cancel()
        }
    }

    private fun ensureLoaded() {
        val file = modelFile()
        if (loaded == file) return
        if (!file.isFile) throw HyMtException("모델 파일 없음")
        // 못 읽는 모델을 글마다 다시 읽으면 화면 하나에 몇십 초가 든다. 같은 파일이면 한동안 바로 실패한다.
        val stamp = modelStamp()
        failedLoad?.let { (failed, at) ->
            if (failed == stamp && clockMs() - at < LOAD_RETRY_MS) throw HyMtException("모델 읽기 실패 (다시 시도 대기)")
        }
        failedLoad = stamp to clockMs()
        loadModel(file)
        failedLoad = null
        loaded = file
    }

    private fun loadModel(file: File) {
        try {
            native().init(libDir())
        } catch (e: LinkageError) { // 라이브러리 읽기에 한 번 실패한 뒤에는 NoClassDefFoundError가 난다
            throw HyMtException("네이티브 라이브러리 없음: ${e.message}")
        }
        val t0 = System.nanoTime()
        val code = native().load(file.absolutePath, threads, CONTEXT_TOKENS)
        if (code != 0) throw HyMtException("모델 읽기 실패($code)")
        log("model loaded in ${(System.nanoTime() - t0) / 1_000_000} ms")
    }

    /** 도는 생성을 멈추고 내린다. 신호는 사라질 수 있어([runCancellable]) 차례가 올 때까지 다시 보낸다. */
    override fun unload() = runBlocking {
        val unloading = launch(start = CoroutineStart.UNDISPATCHED) { lock.withLock { unloadLocked() } }
        while (unloading.isActive) {
            if (loaded != null) native().cancel()
            withTimeoutOrNull(CANCEL_RETRY_MS) { unloading.join() }
        }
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

        /** 모델을 읽지 못했을 때 같은 파일을 다시 읽어 보기까지 기다리는 시간. */
        internal const val LOAD_RETRY_MS = 5 * 60 * 1000L

        /** 생성이 멈출 때까지 취소 신호를 다시 보내는 간격. */
        private const val CANCEL_RETRY_MS = 50L

        /** 1.1GB 모델이 덜 받아진 파일을 걸러내는 하한. */
        const val MIN_MODEL_BYTES = 500L * 1024 * 1024
    }
}
