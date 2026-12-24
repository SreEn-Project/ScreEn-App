package com.example.translation_poc_app.translate

import java.io.File
import java.security.MessageDigest
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

/** 서버의 manifest.json: 모델 버전 · 파일 주소 · 크기 · SHA-256. 앱은 manifest 주소만 안다. */
data class HyMtManifest(val version: String, val url: String, val sizeBytes: Long, val sha256: String) {
    companion object {
        fun parse(json: String): HyMtManifest {
            val o = org.json.JSONObject(json)
            val m = HyMtManifest(
                version = o.getString("version").trim(),
                url = o.getString("url").trim(),
                sizeBytes = o.optLong("sizeBytes", 0),
                sha256 = o.getString("sha256").trim(),
            )
            require(m.version.isNotEmpty() && m.url.startsWith("http") && m.sha256.length == 64) { "manifest 형식 오류" }
            return m
        }

        fun fetch(manifestUrl: String): HyMtManifest {
            val conn = java.net.URL(manifestUrl).openConnection() as java.net.HttpURLConnection
            try {
                conn.connectTimeout = 15_000
                conn.readTimeout = 15_000
                if (conn.responseCode != 200) throw ModelDownloadException(DownloadFailure.NETWORK, "manifest HTTP ${conn.responseCode}")
                return parse(conn.inputStream.bufferedReader().use { it.readText() })
            } catch (e: ModelDownloadException) {
                throw e
            } catch (e: java.io.IOException) {
                throw ModelDownloadException(DownloadFailure.NETWORK, e.message)
            } catch (e: org.json.JSONException) {
                throw ModelDownloadException(DownloadFailure.UNKNOWN, "manifest 형식 오류")
            } catch (e: IllegalArgumentException) {
                throw ModelDownloadException(DownloadFailure.UNKNOWN, "manifest 형식 오류")
            } finally {
                conn.disconnect()
            }
        }
    }
}

data class HyMtDownloadInfo(
    val version: String,
    val sizeBytes: Long,
    val wifiConnected: Boolean,
    val freeBytes: Long,
    val installedVersion: String?,
)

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
    private val manifestUrl: String,
    private val scope: CoroutineScope,
    private val isUnmetered: () -> Boolean,
    private val totalRamBytes: () -> Long,
    private val freeSpace: () -> Long,
    private val onBeforeDelete: () -> Unit = {},
    private val ioDispatcher: kotlinx.coroutines.CoroutineDispatcher = kotlinx.coroutines.Dispatchers.IO,
    private val loadManifest: (String) -> HyMtManifest = HyMtManifest::fetch,
    private val fetch: (url: String, part: File, target: File, onProgress: (Long, Long) -> Unit, isCancelled: () -> Boolean) -> Boolean =
        { url, part, target, onProgress, isCancelled -> ModelDownloader(url, freeSpace, timeoutMs = 30_000).download(part, target, onProgress, isCancelled) },
    private val sha256Of: (File) -> String = ::sha256,
) {
    val modelFile: File get() = File(dir, MODEL_NAME)
    private val partFile: File get() = File(dir, "$MODEL_NAME.part")

    val configured: Boolean get() = manifestUrl.isNotBlank()

    private val versionFile: File get() = File(dir, "$MODEL_NAME.version")

    /** 받아 둔 모델의 버전. 없으면 null. */
    fun installedVersion(): String? = versionFile.takeIf { it.isFile && modelFile.isFile }?.readText()?.trim()

    /**
     * 받기 확인창에 보여 줄 정보: 서버 manifest의 버전 · 크기와 지금 Wi-Fi 여부 · 남은 저장 공간.
     * 사용자가 받기 버튼을 눌렀을 때만 부른다(네트워크를 쓴다). 막히므로 백그라운드에서 부른다. 실패는 [ModelDownloadException].
     */
    fun downloadInfo(): HyMtDownloadInfo {
        val m = refreshManifest()
        return HyMtDownloadInfo(m.version, m.sizeBytes, isUnmetered(), freeSpace(), installedVersion())
    }

    private fun refreshManifest(): HyMtManifest = try {
        loadManifest(manifestUrl)
    } catch (e: ModelDownloadException) {
        throw e
    } catch (e: Exception) {
        throw ModelDownloadException(DownloadFailure.NETWORK, e.message)
    }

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
        if (job?.isActive == true) return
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
        versionFile.delete()
        state.value = readDisk()
    }

    private fun download() {
        try {
            dir.mkdirs()
            // 받기 직전에 manifest를 다시 읽어 최신 버전 · 주소 · 해시로 받는다.
            val m = refreshManifest()
            if (modelFile.isFile && installedVersion() == m.version) {
                state.value = readDisk()
                return
            }
            val unchecked = File(dir, "$MODEL_NAME.unchecked")
            state.value = AiModelState(AiModelPhase.DOWNLOADING, partSize(), m.sizeBytes)
            val finished = fetch(
                m.url,
                partFile,
                unchecked,
                { done, total -> state.value = AiModelState(AiModelPhase.DOWNLOADING, done, maxOf(total, 0)) },
                { stopRequested },
            )
            if (!finished) {
                state.value = readDisk()
                return
            }
            if (!sha256Of(unchecked).equals(m.sha256, ignoreCase = true) ||
                (m.sizeBytes > 0 && unchecked.length() != m.sizeBytes)
            ) {
                unchecked.delete()
                return fail(AiModelFailure.UNKNOWN)
            }
            if (unchecked.length() < MIN_MODEL_BYTES) {
                unchecked.delete()
                return fail(AiModelFailure.UNKNOWN)
            }
            // 새 버전이면 쓰던 모델을 바꾼다. 실행기가 옛 파일을 잡고 있지 않게 먼저 내린다.
            onBeforeDelete()
            modelFile.delete()
            if (!unchecked.renameTo(modelFile)) return fail(AiModelFailure.UNKNOWN)
            versionFile.writeText(m.version)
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
