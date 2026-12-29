package com.example.translation_poc_app.translate

import android.graphics.Bitmap
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.example.translation_poc_app.capture.CaptureResult
import com.example.translation_poc_app.data.settings.Settings
import com.example.translation_poc_app.ocr.OcrResult
import com.example.translation_poc_app.ocr.Script
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import kotlinx.coroutines.withTimeoutOrNull
import org.junit.Assert.assertNotNull
import org.junit.Test
import org.junit.runner.RunWith

/** 번역이 끝나면 부른 쪽 작업도 끝나야 한다. 안 끝나면 자동 번역 감시기가 다음 화면 변화를 건너뛴다 (NA-26). */
@RunWith(AndroidJUnit4::class)
class TranslationPipelineJobTest {
    @Test
    fun callerJobCompletesAfterRun() = runBlocking {
        val pipeline = TranslationPipeline(
            capture = { CaptureResult.Frame(Bitmap.createBitmap(8, 8, Bitmap.Config.ARGB_8888)) },
            recognize = { _, _, onProvisional, _, _ ->
                OcrResult(Script.entries.first(), emptyList()).also(onProvisional)
            },
            detect = { _, _ -> emptyList() },
            engineFor = { MlKitTranslationEngine() },
            settings = { Settings() },
        )

        val caller = launch(Dispatchers.Default) { pipeline.run() }

        assertNotNull("run()을 부른 작업이 끝나지 않는다", withTimeoutOrNull(5_000) { caller.join() })
        caller.cancel()
    }
}
