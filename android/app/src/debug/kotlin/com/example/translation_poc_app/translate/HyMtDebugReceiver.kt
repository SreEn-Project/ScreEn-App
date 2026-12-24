package com.example.translation_poc_app.translate

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import com.example.translation_poc_app.AppGraph
import java.io.File
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking

/**
 * 디버그 빌드 전용 (NA-27): adb로 온디바이스 번역 AI를 시험한다. 모델은 설정에서 받은 파일, 또는 앱 외부 files 폴더의 hymt.gguf.
 *   adb push model.gguf /sdcard/Android/data/<패키지>/files/hymt.gguf
 *   adb shell am broadcast -n <패키지>/.translate.HyMtDebugReceiver -a hymt.TRANSLATE --es text "저장할까요?" --es target en
 * 결과는 logcat 태그 hymt-debug.
 */
class HyMtDebugReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val text = intent.getStringExtra("text") ?: return
        val target = intent.getStringExtra("target") ?: "en"
        val pending = goAsync()
        CoroutineScope(Dispatchers.Default).launch {
            try {
                val engine = engine(context)
                val t0 = System.nanoTime()
                val result = runBlocking { engine.translate(TranslationRequest(text, "ko", target)) }
                val ms = (System.nanoTime() - t0) / 1_000_000
                android.util.Log.i("hymt-debug", "[$ms ms] $result")
            } finally {
                pending.finish()
            }
        }
    }

    companion object {
        @Volatile private var cached: HyMtTranslationEngine? = null

        private fun engine(context: Context): HyMtTranslationEngine = cached ?: synchronized(this) {
            cached ?: HyMtTranslationEngine(
                // 설정에서 받은 모델(앱 내부 저장소)을 그대로 쓴다. 개발용으로 직접 넣은 파일이 있으면 그쪽을 쓴다.
                HyMtJniRuntime(context.applicationContext, {
                    File(context.getExternalFilesDir(null), "hymt.gguf").takeIf { it.isFile }
                        ?: AppGraph.hyMtModels(context).modelFile
                }),
            ).also { cached = it }
        }
    }
}
