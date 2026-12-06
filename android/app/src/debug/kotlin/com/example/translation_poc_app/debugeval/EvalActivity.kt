package com.example.translation_poc_app.debugeval

import android.app.Activity
import android.os.Bundle
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

/** ML Kit 베이스라인 평가 화면 (debug 빌드 전용 임시 도구). 버튼 하나로 8개 언어쌍을 번역해 CSV로 저장한다. */
class EvalActivity : Activity() {
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private lateinit var logView: TextView
    private lateinit var button: Button
    private var running = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        val pad = (16 * resources.displayMetrics.density).toInt()
        button = Button(this).apply { text = "ML Kit 평가 번역 시작"; setOnClickListener { start() } }
        logView = TextView(this).apply { setTextIsSelectable(true); text = "버튼을 누르면 ko→en/ja/zh/es/fr/de/pt/ru를 번역합니다.\n" }
        setContentView(
            LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                gravity = Gravity.TOP
                setPadding(pad, pad * 3, pad, pad)
                addView(button)
                addView(ScrollView(this@EvalActivity).apply { addView(logView) })
            },
        )
    }

    private fun start() {
        if (running) return
        running = true
        button.isEnabled = false
        val runner = EvalRunner(applicationContext) { line -> runOnUiThread { logView.append(line + "\n") } }
        scope.launch {
            try {
                runner.runAll()
            } catch (e: Exception) {
                logView.append("오류: $e\n")
            } finally {
                running = false
                button.isEnabled = true
            }
        }
    }

    override fun onDestroy() {
        scope.cancel()
        super.onDestroy()
    }
}
