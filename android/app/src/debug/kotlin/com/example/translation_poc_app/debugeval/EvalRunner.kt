package com.example.translation_poc_app.debugeval

import android.content.ContentValues
import android.content.Context
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import com.example.translation_poc_app.translate.EngineResult
import com.example.translation_poc_app.translate.MlKitTranslationEngine
import com.example.translation_poc_app.translate.ModelDownloadPolicy
import com.example.translation_poc_app.translate.TranslationRequest
import java.io.File

/**
 * 임시 평가 도구 (debug 빌드 전용, release에는 들어가지 않는다).
 * assets/eval/eval_<원문>-<대상>.csv의 source를 앱의 ML Kit 번역으로 번역해 id,output CSV로 내보낸다.
 */
class EvalRunner(private val context: Context, private val log: (String) -> Unit) {

    /** 번역 결과 파일이 놓이는 곳: 앱 전용 폴더. adb pull 로 가져올 수 있다. */
    val outDir: File get() = File(context.getExternalFilesDir(null), OUT_DIR)

    suspend fun runAll() {
        val files = (context.assets.list(ASSET_DIR) ?: emptyArray()).filter { it.endsWith(".csv") }.sorted()
        if (files.isEmpty()) return log("평가 CSV가 없습니다 (assets/$ASSET_DIR).")
        outDir.mkdirs()
        val engine = MlKitTranslationEngine(
            downloadPolicy = ModelDownloadPolicy(wifiOnly = false),
            downloadTimeoutMs = DOWNLOAD_TIMEOUT_MS,
        )
        try {
            files.forEach { runFile(engine, it) }
        } finally {
            engine.close()
        }
        log("끝. 결과: ${outDir.absolutePath}" + if (Build.VERSION.SDK_INT >= 29) " 와 다운로드/$DOWNLOADS_SUB" else "")
    }

    private suspend fun runFile(engine: MlKitTranslationEngine, assetName: String) {
        val pair = assetName.removePrefix("eval_").removeSuffix(".csv") // 예: ko-en
        val (source, target) = pair.split('-', limit = 2)
        val records = context.assets.open("$ASSET_DIR/$assetName").bufferedReader(Charsets.UTF_8).use { EvalCsv.records(it.readText()) }
        log("[$pair] ${records.size}문장 번역 시작 (모델이 없으면 내려받습니다)")
        var failed = 0
        val outputs = records.mapIndexed { index, record ->
            val id = record["id"].orEmpty()
            val result = engine.translate(TranslationRequest(record["source"].orEmpty(), source, target))
            val text = when (result) {
                is EngineResult.Ok -> result.value.text
                is EngineResult.Err -> { failed++; log("  실패 $id: ${result.error}"); "" }
            }
            if ((index + 1) % 10 == 0) log("  [$pair] ${index + 1}/${records.size}")
            id to text
        }
        val csv = EvalCsv.writeOutputs(outputs)
        val name = "mlkit_$pair.csv"
        File(outDir, name).writeText(csv, Charsets.UTF_8)
        saveToDownloads(name, csv)
        log("[$pair] 저장 $name (실패 $failed)")
    }

    /** Android 10+: 파일 관리자에서 바로 보이도록 다운로드 폴더에도 복사한다. 같은 이름은 덮어쓴다. */
    private fun saveToDownloads(name: String, csv: String) {
        if (Build.VERSION.SDK_INT < 29) return
        val resolver = context.contentResolver
        val relative = "${Environment.DIRECTORY_DOWNLOADS}/$DOWNLOADS_SUB"
        resolver.delete(
            MediaStore.Downloads.EXTERNAL_CONTENT_URI,
            "${MediaStore.MediaColumns.DISPLAY_NAME}=? AND ${MediaStore.MediaColumns.RELATIVE_PATH} LIKE ?",
            arrayOf(name, "$relative%"),
        )
        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, "text/csv")
            put(MediaStore.MediaColumns.RELATIVE_PATH, relative)
        }
        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values) ?: return log("  다운로드 폴더 저장 실패: $name")
        resolver.openOutputStream(uri)?.use { it.write(csv.toByteArray(Charsets.UTF_8)) }
    }

    private companion object {
        const val ASSET_DIR = "eval"
        const val OUT_DIR = "eval_out"
        const val DOWNLOADS_SUB = "screen-eval"
        const val DOWNLOAD_TIMEOUT_MS = 5 * 60_000L
    }
}
