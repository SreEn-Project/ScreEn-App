package com.example.translation_poc_app.ocr

import android.content.Context
import android.net.ConnectivityManager
import android.util.Log
import com.example.translation_poc_app.translate.GemmaDownloadException
import com.example.translation_poc_app.translate.GemmaDownloader
import java.io.File
import java.security.MessageDigest

/** 받을 파일 하나. [sha256]이 맞아야 쓴다. */
class PaddleFile(val name: String, val url: String, val sha256: String)

/** 쓰는 모델 (#239, Apache-2.0). 주소는 특정 판으로 고정해, 저장소가 바뀌어도 시험한 파일만 받는다. */
enum class PaddleModel(repo: String, revision: String, id: String, onnxSha: String, dictionarySha: String) {
    /** 영어 · 라틴 · 중국어 · 일본어 (21MB). */
    COMMON(
        "PP-OCRv6_small_rec_onnx", "b8f84f0b80c529de40b4fbb3544b84fa7233a513", "ppocrv6_small",
        "5435fd747c9e0efe15a96d0b378d5bd157e9492ed8fd80edf08f30d02fa24634",
        "ab078671bb49f06228eadccd34f1bb501e157f7a047095ffb943ba81512c77d1",
    ),

    /** 한국어 (13MB). */
    KOREAN(
        "korean_PP-OCRv5_mobile_rec_onnx", "5c6f574b8e2230adf4287b33e736d71b9fabd28e", "ppocrv5_korean",
        "92f0b7785e64fc9090106a241cf4c1eb97472824558272751b88a2a4476d3a08",
        "f757fa1c40e99edcf27e9cce879b93eb2a51fa46f5ef39095689b8c37dd75998",
    );

    private val base = "https://huggingface.co/PaddlePaddle/$repo/resolve/$revision"
    val onnx = PaddleFile("$id.onnx", "$base/inference.onnx", onnxSha)
    val dictionary = PaddleFile("$id.yml", "$base/inference.yml", dictionarySha)
}

/**
 * PaddleOCR 모델 파일 관리 (#239). 앱에 넣지 않고 서비스를 켤 때 받는다(모두 약 35MB, 이어받기).
 * 못 받았으면 ML Kit만으로 번역하고 [RETRY_MS] 뒤 다시 시도한다.
 */
class PaddleModels internal constructor(
    val dir: File,
    private val files: List<PaddleFile>,
    private val isUnmetered: () -> Boolean,
    private val fetch: (PaddleFile, part: File, target: File) -> Unit,
    private val clock: () -> Long = System::currentTimeMillis,
    private val log: (String) -> Unit = {},
) {
    constructor(context: Context) : this(
        dir = File(context.applicationContext.filesDir, "models/paddle"),
        files = PaddleModel.entries.flatMap { listOf(it.dictionary, it.onnx) },
        isUnmetered = {
            val cm = context.applicationContext.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
            cm.activeNetwork != null && !cm.isActiveNetworkMetered
        },
        fetch = { file, part, target ->
            GemmaDownloader(file.url, { null }, { context.applicationContext.filesDir.usableSpace })
                .download(part, target, { _, _ -> }, { false })
        },
        log = { Log.i("PaddleModels", it) },
    )

    @Volatile private var ready = false
    private var lastAttempt: Long? = null

    /** 파일이 모두 있는가. 이름을 바꿔 놓기 전에 내용을 검사하므로, 있으면 온전한 파일이다. */
    fun isReady(): Boolean {
        if (!ready) ready = files.all { File(dir, it.name).exists() }
        return ready
    }

    /** 없는 파일을 받는다. 끝날 때까지 막으므로 백그라운드에서 부른다. 다 갖췄으면 true. */
    @Synchronized
    fun ensure(wifiOnly: Boolean): Boolean {
        if (isReady()) return true
        // 네트워크 조건이 안 맞는 건 시도로 치지 않는다 — Wi-Fi에 붙으면 바로 받게.
        if (wifiOnly && !isUnmetered()) return false
        lastAttempt?.let { if (clock() - it < RETRY_MS) return false }
        lastAttempt = clock()
        try {
            dir.mkdirs()
            for (file in files) {
                val target = File(dir, file.name)
                if (target.exists()) continue
                val part = File(dir, file.name + ".part")
                val unchecked = File(dir, file.name + ".unchecked")
                fetch(file, part, unchecked)
                if (sha256(unchecked) != file.sha256) {
                    unchecked.delete()
                    log("받은 파일이 달라 버림: ${file.name}")
                    return false
                }
                if (!unchecked.renameTo(target)) return false
            }
            log("모델 받기 끝")
        } catch (e: GemmaDownloadException) {
            log("모델 받기 실패: ${e.failure} ${e.message}")
        }
        return isReady()
    }

    private fun sha256(file: File): String {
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

    internal companion object {
        const val RETRY_MS = 10 * 60 * 1000L
    }
}
