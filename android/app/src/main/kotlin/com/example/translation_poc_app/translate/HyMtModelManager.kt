package com.example.translation_poc_app.translate

import java.io.File
import java.security.MessageDigest
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

enum class AiModelPhase { NOT_INSTALLED, DOWNLOADING, INSTALLED, FAILED }

enum class AiModelFailure { NONE, NETWORK, NOT_ENOUGH_SPACE, WIFI_REQUIRED, UNKNOWN }

data class AiModelState(
    val phase: AiModelPhase,
    val downloadedBytes: Long = 0,
    val totalBytes: Long = 0,
    val failure: AiModelFailure = AiModelFailure.NONE,
)

/**
 * 온디바이스 번역 AI 모델 파일 관리 (NA-27). 모델(약 1.1GB)은 앱에 넣지 않고, 설정에서 사용자가 시작할 때만 받는다 —
 * 번역 중에 몰래 받지 않는다. 받다 멈춘 파일은 남겨 두고 이어받는다. 주소가 없으면([url] 빈 값) 받기를 시작할 수 없다.
 * [fetch] · [sha256Of]를 바꿔 끼워 네트워크 없이 테스트한다.
 */
class HyMtModelManager(
    private val dir: File,
    private val url: String,
    private val expectedSha256: String,
    private val scope: CoroutineScope,
    private val isUnmetered: () -> Boolean,
    private val totalRamBytes: () -> Long,
    private val freeSpace: () -> Long,
    private val onBeforeDelete: () -> Unit = {},
    private val ioDispatcher: kotlinx.coroutines.CoroutineDispatcher = kotlinx.coroutines.Dispatchers.IO,
    private val fetch: (part: File, target: File, onProgress: (Long, Long) -> Unit, isCancelled: () -> Boolean) -> Boolean =
        { part, target, onProgress, isCancelled -> ModelDownloader(url, freeSpace, timeoutMs = 30_000).download(part, target, onProgress, isCancelled) },
    private val sha256Of: (File) -> String = ::sha256,
) {
    val modelFile: File get() = File(dir, MODEL_NAME)
    private val partFile: File get() = File(dir, "$MODEL_NAME.part")

    val configured: Boolean get() = url.isNotBlank()

    /** 이 기기에서 AI를 켤 수 있는가. 측정에서 최대 메모리가 약 2.1GB라 RAM이 넉넉한 기기만 허용한다. */
    val supported: Boolean get() = totalRamBytes() >= MIN_TOTAL_RAM_BYTES

    private val state = MutableStateFlow(readDisk())
    val flow: StateFlow<AiModelState> get() = state
    private var job: Job? = null

    @Volatile private var stopRequested = false

    fun status(): AiModelState {
        if (state.value.phase != AiModelPhase.DOWNLOADING) state.value = readDisk(keepFailure = state.value)
        return state.value
    }

    /** 파일이 온전히 있고, 이 기기에서 쓸 수 있는가. */
    fun isReady(): Boolean = supported && modelFile.isFile && modelFile.length() >= MIN_MODEL_BYTES

    @Synchronized
    fun start(wifiOnly: Boolean) {
        if (job?.isActive == true || modelFile.isFile) return
        if (!configured) return fail(AiModelFailure.UNKNOWN)
        if (wifiOnly && !isUnmetered()) return fail(AiModelFailure.WIFI_REQUIRED)
        stopRequested = false
        state.value = AiModelState(AiModelPhase.DOWNLOADING, partSize(), 0)
        job = scope.launch(ioDispatcher) { download() }
    }

    @Synchronized
    fun cancel() {
        val running = job?.isActive == true
        stopRequested = true
        job?.cancel()
        job = null
        if (running) state.value = readDisk()
    }

    @Synchronized
    fun delete() {
        stopRequested = true
        job?.cancel()
        job = null
        onBeforeDelete()
        modelFile.delete()
        partFile.delete()
        File(dir, "$MODEL_NAME.unchecked").delete()
        state.value = readDisk()
    }

    private fun download() {
        try {
            dir.mkdirs()
            val unchecked = File(dir, "$MODEL_NAME.unchecked")
            val finished = fetch(
                partFile,
                unchecked,
                { done, total -> state.value = AiModelState(AiModelPhase.DOWNLOADING, done, maxOf(total, 0)) },
                { stopRequested },
            )
            if (!finished) {
                state.value = readDisk()
                return
            }
            if (expectedSha256.isNotBlank() && !sha256Of(unchecked).equals(expectedSha256, ignoreCase = true)) {
                unchecked.delete()
                return fail(AiModelFailure.UNKNOWN)
            }
            if (unchecked.length() < MIN_MODEL_BYTES) {
                unchecked.delete()
                return fail(AiModelFailure.UNKNOWN)
            }
            modelFile.delete()
            if (!unchecked.renameTo(modelFile)) return fail(AiModelFailure.UNKNOWN)
            state.value = AiModelState(AiModelPhase.INSTALLED, modelFile.length(), modelFile.length())
        } catch (e: ModelDownloadException) {
            fail(
                when (e.failure) {
                    DownloadFailure.NETWORK -> AiModelFailure.NETWORK
                    DownloadFailure.NOT_ENOUGH_SPACE -> AiModelFailure.NOT_ENOUGH_SPACE
                    DownloadFailure.UNKNOWN -> AiModelFailure.UNKNOWN
                },
            )
        } catch (e: kotlinx.coroutines.CancellationException) {
            state.value = readDisk()
            throw e
        } catch (e: Exception) {
            fail(AiModelFailure.UNKNOWN)
        }
    }

    private fun fail(failure: AiModelFailure) {
        state.value = AiModelState(AiModelPhase.FAILED, partSize(), state.value.totalBytes, failure)
    }

    private fun partSize() = if (partFile.isFile) partFile.length() else 0L

    private fun readDisk(keepFailure: AiModelState? = null): AiModelState = when {
        modelFile.isFile && modelFile.length() >= MIN_MODEL_BYTES ->
            AiModelState(AiModelPhase.INSTALLED, modelFile.length(), modelFile.length())
        keepFailure?.phase == AiModelPhase.FAILED -> keepFailure.copy(downloadedBytes = partSize())
        else -> AiModelState(AiModelPhase.NOT_INSTALLED, partSize(), 0)
    }

    companion object {
        const val MODEL_NAME = "hymt.gguf"

        /** 덜 받아진 파일을 걸러내는 하한 (모델은 약 1.1GB). */
        const val MIN_MODEL_BYTES = 500L * 1024 * 1024

        /** 이 아래 RAM(전체)에서는 켜지 못하게 한다. 6GB 기기는 약 5.5GB로 보고된다. 4GB 기기는 미검증. */
        const val MIN_TOTAL_RAM_BYTES = 5_000_000_000L

        fun sha256(file: File): String {
            val digest = MessageDigest.getInstance("SHA-256")
            file.inputStream().use { input ->
                val buffer = ByteArray(64 * 1024)
                while (true) {
                    val n = input.read(buffer)
                    if (n < 0) break
                    digest.update(buffer, 0, n)
                }
            }
            return digest.digest().joinToString("") { "%02x".format(it) }
        }
    }
}
