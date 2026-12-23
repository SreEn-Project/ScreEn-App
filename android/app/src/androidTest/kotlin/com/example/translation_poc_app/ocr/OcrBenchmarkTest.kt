package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.os.SystemClock
import android.util.Log
import androidx.test.ext.junit.runners.AndroidJUnit4
import com.google.android.gms.tasks.Tasks
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizer
import com.google.mlkit.vision.text.chinese.ChineseTextRecognizerOptions
import com.google.mlkit.vision.text.japanese.JapaneseTextRecognizerOptions
import com.google.mlkit.vision.text.korean.KoreanTextRecognizerOptions
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith

/**
 * 문자 인식 정확도 측정. 정답을 아는 글을 그려 읽히고 인식기별 · 전체 과정의 정확도와 시간을 로그로 남긴다.
 * 통과 · 실패를 가르는 시험이 아니라 기준값을 바꾸기 전후를 견주는 도구다.
 * 실행: adb shell am instrument -w -e class <이 클래스> com.example.translation_poc_app.test/androidx.test.runner.AndroidJUnitRunner
 * 결과: adb logcat -d -s OcrBench:I
 */
@RunWith(AndroidJUnit4::class)
class OcrBenchmarkTest {

    private class Truth(val text: String, val box: Box)
    private class Scene(val name: String, val bitmap: Bitmap, val truths: List<Truth>)

    private val words = listOf(
        "accomplish", "civilian", "flexible", "keen", "luxurious", "supreme", "composure", "incite", "invincible",
        "mettle", "resilient", "stamina", "modern", "corner", "illusion", "billing", "quietly", "glory", "burning", "clarity",
        "Illinois", "Oslo", "warmth", "turning", "million", "yellow", "journey", "bubble", "govern", "vivid",
    )
    private val sentences = listOf(
        "The committee will announce its decision on Friday.",
        "I think little Billy filled the bottle himself.",
        "Turn the corner and follow the burning lights.",
        "Sales rose 15% to 1,250 units in 2024.",
        "Please verify your email before you continue.",
        "All modern browsers block pop-ups by default.",
    )
    private val german = listOf("Überraschung", "Straße", "Möglichkeit", "Größe", "Frühstück", "schön", "Bücher", "natürlich")
    private val korean = listOf("설정을 저장했습니다", "번역 기록", "알림 받기", "오늘 날씨가 맑아요", "비밀번호 변경", "검색 결과가 없습니다")
    private val japanese = listOf("設定を保存しました", "検索結果", "お知らせを受け取る", "今日はいい天気です", "パスワードを変更", "続きを読む")
    private val chinese = listOf("设置已保存", "搜索结果", "接收通知", "今天天气很好", "更改密码", "继续阅读")

    /** [size]는 글자 크기(px). [soft]가 0보다 크면 그 비율로 줄였다 키우고 JPEG로 눌러 이미지 속 흐린 글자를 흉내 낸다. */
    private fun scene(name: String, lines: List<String>, size: Float, fg: Int, bg: Int, soft: Float = 0f): Scene {
        val bmp = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        canvas.drawColor(bg)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { textSize = size; color = fg }
        val columns = if (lines.all { it.length <= 14 }) 2 else 1
        val truths = lines.mapIndexed { i, t ->
            val x = 60f + (i % columns) * 520f
            val y = 160f + (i / columns) * size * 2.2f
            canvas.drawText(t, x, y, paint)
            Truth(t, Box(x.toInt(), (y - size).toInt(), (x + paint.measureText(t)).toInt(), (y + size * 0.3f).toInt()))
        }
        if (soft <= 0f) return Scene(name, bmp, truths)
        val small = Bitmap.createScaledBitmap(bmp, (W * soft).toInt(), (H * soft).toInt(), true)
        val bytes = java.io.ByteArrayOutputStream().also { small.compress(Bitmap.CompressFormat.JPEG, 60, it) }.toByteArray()
        val jpeg = android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        return Scene(name, Bitmap.createScaledBitmap(jpeg, W, H, true), truths)
    }

    private fun scenes(): List<Scene> = buildList {
        val white = Color.WHITE
        for ((size, soft) in listOf(20f to 0.7f, 20f to 0.55f, 26f to 0.45f, 34f to 0.35f)) {
            val tag = "${size.toInt()}px 흐림 $soft"
            add(scene("단어 $tag", words, size, Color.BLACK, white, soft))
            add(scene("단어 어두운 배경 $tag", words, size, Color.rgb(200, 200, 200), Color.rgb(30, 30, 34), soft))
            add(scene("문장 $tag", sentences, size, Color.BLACK, white, soft))
            add(scene("독일어 $tag", german, size, Color.BLACK, white, soft))
            add(scene("한영일중 섞임 $tag", mixed, size, Color.BLACK, white, soft))
        }
        for (seed in 1..4) add(noisy(seed))
        for ((name, lines) in listOf("한국어" to korean, "일본어" to japanese, "중국어" to chinese)) {
            add(scene("$name 26px 흐림 0.6", lines, 26f, Color.BLACK, white, 0.6f))
        }
    }

    /** 글자 없는 그림(선 · 원 · 네모 · 사진 같은 얼룩) 사이에 한국어 줄 몇 개. 그림을 글자로 읽는 잡음을 센다. */
    private fun noisy(seed: Int): Scene {
        val base = scene("그림 섞인 화면 $seed", korean, 34f, Color.BLACK, Color.WHITE)
        val canvas = Canvas(base.bitmap)
        val r = java.util.Random(seed.toLong())
        for (i in 0 until 90) {
            val x = 60f + (i % 9) * 110f
            val y = 700f + (i / 9) * 160f
            val p = Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.rgb(r.nextInt(200), r.nextInt(200), r.nextInt(200)); strokeWidth = 2f + r.nextInt(5)
                style = if (r.nextInt(3) == 0) Paint.Style.FILL else Paint.Style.STROKE
            }
            repeat(1 + r.nextInt(5)) {
                val a = x + r.nextInt(50); val b = y + r.nextInt(50); val c = x + r.nextInt(50); val d = y + r.nextInt(50)
                when (r.nextInt(3)) {
                    0 -> canvas.drawLine(a, b, c, d, p)
                    1 -> canvas.drawCircle(a, b, 6f + r.nextInt(20), p)
                    else -> canvas.drawRect(minOf(a, c), minOf(b, d), maxOf(a, c), maxOf(b, d), p)
                }
            }
        }
        return base
    }

    /** 한 화면에 네 언어: 화면 전체에서 인식기 하나만 고르면 나머지 언어를 잃는다. */
    private val mixed = (0 until 5).flatMap { listOf(words[it], korean[it], japanese[it], chinese[it]) }

    private fun squash(s: String) = s.filter { !it.isWhitespace() }

    private fun distance(a: String, b: String): Int {
        var prev = IntArray(b.length + 1) { it }
        for (i in 1..a.length) {
            val cur = IntArray(b.length + 1)
            cur[0] = i
            for (j in 1..b.length) cur[j] = minOf(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + if (a[i - 1] == b[j - 1]) 0 else 1)
            prev = cur
        }
        return prev[b.length]
    }

    private class Score(var lines: Int = 0, var exact: Int = 0, var missing: Int = 0, var chars: Int = 0, var errors: Int = 0, var ms: Long = 0) {
        fun add(o: Score) { lines += o.lines; exact += o.exact; missing += o.missing; chars += o.chars; errors += o.errors; ms += o.ms }
        override fun toString() = "정확 $exact/$lines 누락 $missing 글자오류 ${"%.1f".format(100f * errors / maxOf(chars, 1))}%% ${ms}ms".replace("%%", "%")
    }

    private fun evaluate(scene: Scene, read: List<OcrLine>, ms: Long, detail: String?): Score {
        val score = Score(ms = ms)
        for (t in scene.truths) {
            // 줄 가운데가 정답 상자 안에 드는 것들을 왼쪽부터 이어 붙인다.
            val hits = read.filter { l -> l.bounds?.let { it.centerY() in t.box.top..t.box.bottom && it.centerX() in t.box.left..t.box.right } == true }
                .sortedBy { it.bounds!!.left }
            val got = squash(hits.joinToString("") { it.text })
            val want = squash(t.text)
            score.lines++
            score.chars += want.length
            score.errors += minOf(distance(want, got), want.length)
            if (got.isEmpty()) score.missing++
            if (got == want) score.exact++
            if (detail != null && (got != want || detail != "전체")) Log.i(TAG, "    [$detail] ${t.text} → ${hits.joinToString(" ") { "${it.text}(${"%.2f".format(it.confidence)})" }.ifEmpty { "없음" }}")
        }
        return score
    }

    private fun raw(client: TextRecognizer, bmp: Bitmap, up: Float): List<OcrLine> =
        Tasks.await(client.process(InputImage.fromBitmap(bmp, 0))).textBlocks.flatMap { it.lines }.map { l ->
            val b = l.boundingBox!!
            OcrLine(l.text, android.graphics.Rect((b.left / up).toInt(), (b.top / up).toInt(), (b.right / up).toInt(), (b.bottom / up).toInt()), l.confidence)
        }

    @Test
    fun measure() {
        val clients = linkedMapOf(
            "LATIN" to TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS),
            "KOREAN" to TextRecognition.getClient(KoreanTextRecognizerOptions.Builder().build()),
            "JAPANESE" to TextRecognition.getClient(JapaneseTextRecognizerOptions.Builder().build()),
            "CHINESE" to TextRecognition.getClient(ChineseTextRecognizerOptions.Builder().build()),
        )
        val totals = linkedMapOf<String, Score>()
        var noise = 0
        val blank = Bitmap.createBitmap(64, 64, Bitmap.Config.ARGB_8888)
        clients.values.forEach { raw(it, blank, 1f) }
        ScreenTextRecognizer().use { pipeline ->
            runBlocking { pipeline.warmUp() }
            for (scene in scenes()) {
                Log.i(TAG, "■ ${scene.name}")
                val scale = 2000f / H
                val up = scale * OcrRetryPlan.firstUpscale((W * scale).toInt(), 2000)
                val big = Bitmap.createScaledBitmap(scene.bitmap, (W * up).toInt(), (H * up).toInt(), true)
                for ((name, client) in clients) {
                    val t = SystemClock.elapsedRealtime()
                    val lines = raw(client, big, up)
                    val s = evaluate(scene, lines, SystemClock.elapsedRealtime() - t, if ("섞임" in scene.name || "어 26" in scene.name) name else null)
                    totals.getOrPut(name) { Score() }.add(s)
                    Log.i(TAG, "  $name: $s")
                }
                val t = SystemClock.elapsedRealtime()
                val result = runBlocking { pipeline.recognize(scene.bitmap) }
                val ms = SystemClock.elapsedRealtime() - t
                val lines = OcrPostProcessor.process(result.blocks).flatMap { it.lines }
                val s = evaluate(scene, lines, ms, "전체")
                totals.getOrPut("전체 과정") { Score() }.add(s)
                val extra = lines.filter { l -> scene.truths.none { t -> l.bounds?.let { it.centerY() in t.box.top..t.box.bottom && it.centerX() in t.box.left..t.box.right } == true } }
                noise += extra.size
                Log.i(TAG, "  전체 과정: $s 잡음 ${extra.size}줄 ${extra.joinToString { "${it.text}(${"%.2f".format(it.confidence)})" }}")
            }
        }
        totals.forEach { (k, v) -> Log.i(TAG, "합계 $k: $v") }
        Log.i(TAG, "합계 전체 과정 잡음: ${noise}줄")
        clients.values.forEach { it.close() }
    }

    private companion object {
        const val TAG = "OcrBench"
        const val W = 1080
        const val H = 2400
    }
}
