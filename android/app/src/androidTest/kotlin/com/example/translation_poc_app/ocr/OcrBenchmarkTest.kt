package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Matrix
import android.graphics.Paint
import android.graphics.Typeface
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
        for (seed in 1..10) add(noisy(seed))
        for ((name, lines) in listOf("한국어" to korean, "일본어" to japanese, "중국어" to chinese)) {
            add(scene("$name 26px 흐림 0.6", lines, 26f, Color.BLACK, white, 0.6f))
        }
    }

    /** 글자 없는 그림(선 · 원 · 네모 · 사진 같은 얼룩) 사이에 한국어 줄 몇 개(5번부터는 거의 그림뿐이라 모든 인식기가 돈다). 그림을 글자로 읽는 잡음을 센다. */
    private fun noisy(seed: Int): Scene {
        val base = scene("그림 섞인 화면 $seed", if (seed <= 4) korean else listOf("OK"), 34f, Color.BLACK, Color.WHITE)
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

    /** 번역에 영향이 거의 없는 차이(공백 · 대소문자 · 줄 끝 마침표 · 가장자리 세로줄)는 접고 견준다. */
    private fun squash(s: String) = s.filter { !it.isWhitespace() }.lowercase().trim('.', '|', '、')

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
            if (detail != null && got != want) Log.i(TAG, "    [$detail] ${t.text} → ${hits.joinToString(" ") { "${it.text}(${"%.2f".format(it.confidence)})" }.ifEmpty { "없음" }}")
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
                val lines = OcrSpelling.process(OcrPostProcessor.process(result.blocks)).flatMap { it.lines }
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

    // ---- 글꼴 · 크기 · 배치 · 위치를 하나씩만 바꿔 재기 ----

    private class Style(
        val face: Typeface = Typeface.DEFAULT, val size: Float = 40f, val soft: Float = 0f, val spacing: Float = 0f, val pitch: Float = 1.8f,
        val align: Paint.Align = Paint.Align.LEFT, val angle: Float = 0f, val top: Float = 300f, val left: Float = 60f,
        val fg: Int = Color.BLACK, val bg: Int = Color.WHITE, val columns: Int = 1, val gap: Float = 0f, val effect: String = "",
    )

    private fun styled(name: String, lines: List<String>, st: Style): Scene {
        val bmp = Bitmap.createBitmap(W, H, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp)
        canvas.drawColor(st.bg)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { typeface = st.face; textSize = st.size; color = st.fg; letterSpacing = st.spacing }
        // 글이 화면 밖으로 잘리면 인식 탓이 아닌 오류가 섞인다 → 들어가게 줄인다. 기울이는 만큼 여유를 더 둔다.
        val room = W - 2 * maxOf(st.left, 2f) - if (st.angle in 1f..45f) 160f else 0f
        val widest = lines.maxOf { paint.measureText(it) }
        if (st.columns == 1 && st.effect != "세로쓰기" && widest > room) paint.textSize = st.size * room / widest * 0.99f
        when (st.effect) {
            "밑줄" -> paint.isUnderlineText = true
            "그림자" -> paint.setShadowLayer(4f, 3f, 3f, Color.GRAY)
            "외곽선" -> { paint.style = Paint.Style.STROKE; paint.strokeWidth = 2f }
        }
        val rot = Matrix().apply { setRotate(st.angle, W / 2f, H / 2f) }
        canvas.save(); canvas.concat(rot)
        val column = lines.maxOf { paint.measureText(it) } + st.gap
        val truths = lines.mapIndexed { i, t ->
            val w = paint.measureText(t)
            val y = st.top + (i / st.columns) * st.size * st.pitch
            val x = when (st.align) { Paint.Align.LEFT -> st.left + (i % st.columns) * column; Paint.Align.CENTER -> (W - w) / 2; else -> W - st.left - w }
            if (st.effect == "세로쓰기") {
                val cx = W - 120f - i * st.size * 2f
                t.forEachIndexed { k, c -> canvas.drawText(c.toString(), cx, st.top + k * st.size * 1.1f, paint) }
                return@mapIndexed Truth(t, Box((cx - st.size / 2).toInt(), (st.top - st.size).toInt(), (cx + st.size * 1.5f).toInt(), (st.top + t.length * st.size * 1.1f).toInt()))
            }
            canvas.drawText(t, x, y, paint)
            val c = floatArrayOf(x + w / 2, y - st.size * 0.35f).also { rot.mapPoints(it) }
            val halfH = st.size * minOf(st.pitch, 1.6f) / 2
            val (dx, dy) = if (st.angle == 90f) halfH to w / 2 else w / 2 to halfH
            Truth(t, Box((c[0] - dx).toInt(), (c[1] - dy).toInt(), (c[0] + dx).toInt(), (c[1] + dy).toInt()))
        }
        canvas.restore()
        if (st.soft <= 0f) return Scene(name, bmp, truths)
        val small = Bitmap.createScaledBitmap(bmp, (W * st.soft).toInt(), (H * st.soft).toInt(), true)
        val bytes = java.io.ByteArrayOutputStream().also { small.compress(Bitmap.CompressFormat.JPEG, 60, it) }.toByteArray()
        return Scene(name, Bitmap.createScaledBitmap(android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size), W, H, true), truths)
    }

    /** PC 글꼴은 저장소에 넣지 않는다. [FONT_DIR]에 넣어 둔 것만 쓰고 없으면 건너뛴다. */
    private fun faces(vararg names: Pair<String, String>): List<Pair<String, Typeface>> = names.mapNotNull { (label, file) ->
        val f = java.io.File(if (file.startsWith("/")) file else "$FONT_DIR/$file")
        if (!f.canRead()) { Log.i(TAG, "글꼴 없음: $file"); null } else label to Typeface.createFromFile(f)
    }

    private fun variations(): Sequence<Triple<String, String, Scene>> = sequence {
        val sets = linkedMapOf("영어" to sentences, "한국어" to korean, "일본어" to japanese, "중국어" to chinese)
        val fonts = mapOf(
            "영어" to listOf(
                "기본" to Typeface.DEFAULT, "굵게" to Typeface.DEFAULT_BOLD, "기울임" to Typeface.create(Typeface.DEFAULT, Typeface.ITALIC),
                "얇게" to Typeface.create("sans-serif-thin", Typeface.NORMAL), "좁은 고딕" to Typeface.create("sans-serif-condensed", Typeface.NORMAL),
                "명조" to Typeface.SERIF, "고정폭" to Typeface.MONOSPACE, "손글씨(casual)" to Typeface.create("casual", Typeface.NORMAL),
                "필기체(Dancing)" to Typeface.create("cursive", Typeface.NORMAL), "작은 대문자" to Typeface.create("sans-serif-smallcaps", Typeface.NORMAL),
            ) + faces("Times" to "times.ttf", "Georgia" to "georgia.ttf", "Courier" to "cour.ttf", "Comic" to "comic.ttf", "Impact" to "impact.ttf",
                "Segoe Script" to "segoesc.ttf", "Ink Free" to "Inkfree.ttf", "Gabriola" to "Gabriola.ttf"),
            "한국어" to listOf("기본" to Typeface.DEFAULT, "굵게" to Typeface.DEFAULT_BOLD, "기울임" to Typeface.create(Typeface.DEFAULT, Typeface.ITALIC)) +
                faces("맑은 고딕" to "malgun.ttf", "맑은 고딕 얇게" to "malgunsl.ttf", "바탕(명조)" to "batang.ttc", "굴림" to "gulim.ttc", "한컴 바탕" to "HANBatang.ttf",
                    "한컴 돋움" to "HANDotum.ttf", "한양 견고딕류" to "HYHWPEQ.TTF", "한산뜻돋움" to "HanSantteutDotum-Regular.ttf"),
            "일본어" to listOf("기본" to Typeface.DEFAULT, "굵게" to Typeface.DEFAULT_BOLD) + faces("MS 고딕" to "msgothic.ttc", "Yu Gothic 얇게" to "YuGothL.ttc", "Yu Gothic 굵게" to "YuGothB.ttc"),
            "중국어" to listOf("기본" to Typeface.DEFAULT, "굵게" to Typeface.DEFAULT_BOLD) + faces("송체(명조)" to "simsun.ttc", "YaHei" to "msyh.ttc", "YaHei 얇게" to "msyhl.ttc"),
        )
        for ((lang, list) in fonts) for ((label, face) in list) {
            yield(Triple("글꼴", label, styled("$lang", sets[lang]!!, Style(face = face))))
            yield(Triple("글꼴(작고 흐림)", label, styled("$lang", sets[lang]!!, Style(face = face, size = 26f, soft = 0.55f))))
        }
        val short = mapOf("영어" to listOf("Settings", "corner", "billing", "Sign up", "Illinois", "Oslo"), "한국어" to korean, "일본어" to japanese, "중국어" to chinese)
        for (size in listOf(16f, 20f, 24f, 32f, 56f, 80f, 100f)) for ((lang, l) in short) yield(Triple("크기", "${size.toInt()}px", styled(lang, l, Style(size = size))))
        for (size in listOf(200f, 320f)) for ((lang, l) in mapOf("영어" to listOf("Hello", "Oslo", "Sale"), "한국어" to listOf("설정", "검색", "알림"), "일본어" to listOf("設定", "検索", "翻訳"))) {
            yield(Triple("크기", "${size.toInt()}px", styled(lang, l, Style(size = size))))
        }
        val layouts = listOf(
            "가운데 정렬" to Style(align = Paint.Align.CENTER), "오른쪽 정렬" to Style(align = Paint.Align.RIGHT), "줄 간격 좁게 1.05" to Style(pitch = 1.05f), "줄 간격 넓게 4" to Style(pitch = 4f),
            "자간 좁게" to Style(spacing = -0.05f), "자간 넓게 0.15" to Style(spacing = 0.15f), "자간 아주 넓게 0.5" to Style(size = 28f, spacing = 0.5f),
            "2단 바짝" to Style(size = 20f, columns = 2, gap = 20f), "3도 기움" to Style(angle = 3f), "8도 기움" to Style(angle = 8f), "15도 기움" to Style(angle = 15f), "90도 누움" to Style(angle = 90f, size = 36f, top = 900f),
            "밑줄" to Style(effect = "밑줄"), "그림자" to Style(effect = "그림자"), "외곽선" to Style(size = 56f, effect = "외곽선", left = 10f), "연한 글자" to Style(fg = Color.rgb(200, 200, 200)),
            "노랑 바탕 흰 글자" to Style(fg = Color.WHITE, bg = Color.rgb(250, 190, 40)), "빨강 바탕 파랑 글자" to Style(fg = Color.BLUE, bg = Color.RED),
        )
        for ((label, st) in layouts) for (lang in listOf("영어", "한국어")) yield(Triple("배치", label, styled(lang, if (st.effect == "외곽선") short[lang]!! else sets[lang]!!, st)))
        for (lang in listOf("일본어", "중국어")) yield(Triple("배치", "세로쓰기", styled(lang, sets[lang]!!, Style(effect = "세로쓰기"))))
        val places = listOf("맨 위" to Style(top = 40f), "맨 아래" to Style(top = H - 6 * 40f * 1.8f + 60f), "왼쪽 끝 2px" to Style(left = 2f), "오른쪽 끝 2px" to Style(left = 2f, align = Paint.Align.RIGHT))
        for ((label, st) in places) for (lang in listOf("영어", "한국어")) yield(Triple("위치", label, styled(lang, sets[lang]!!, st)))
    }

    @Test
    fun variationsReport() {
        val totals = linkedMapOf<String, Score>()
        ScreenTextRecognizer().use { pipeline ->
            runBlocking { pipeline.warmUp() }
            for ((group, label, scene) in variations()) {
                val t = SystemClock.elapsedRealtime()
                val result = runBlocking { pipeline.recognize(scene.bitmap) }
                val ms = SystemClock.elapsedRealtime() - t
                val s = evaluate(scene, OcrSpelling.process(OcrPostProcessor.process(result.blocks)).flatMap { it.lines }, ms, "$group/$label")
                totals.getOrPut(group) { Score() }.add(s)
                Log.i(TAG, "@ $group | $label | ${scene.name} | $s")
            }
        }
        totals.forEach { (k, v) -> Log.i(TAG, "합계 $k: $v") }
    }

    /** 기준값 · 규칙을 정할 때 쓰지 않은 글. 새 규칙이 시험 화면에만 맞춰졌는지 확인하는 데 쓴다. */
    private val pages = listOf(
        listOf("Your package was delivered to the front door this morning.", "We could not process your payment, please try again.", "The museum is closed on public holidays.",
            "Children under twelve must be accompanied by an adult.", "He carefully folded the letter and left the room.", "Tap the button below to finish setting up your profile.",
            "The river floods every spring when the snow melts.", "Most customers prefer the smaller version."),
        listOf("Traffic is unusually light along the coast today.", "Remember to bring your ticket and a valid passport.", "The film received excellent reviews from critics.",
            "Marcus Holloway joined the Lakeview office in Tilburg.", "Boil the noodles until they are soft, then add salt.", "Several flights were delayed because of heavy fog.",
            "You have unread messages from three friends.", "This offer is available for a limited time only."),
        listOf("delivery", "traffic", "available", "limited", "holiday", "customer", "flight", "button", "profile", "excellent", "carefully", "together", "difficult", "familiar", "village", "wildlife"),
        listOf("La cuenta fue creada con éxito, gracias por tu visita.", "Los niños comen fruta fresca por la mañana.", "Der Zug nach Hamburg fährt heute später ab.", "Bitte geben Sie Ihre Adresse vollständig ein.",
            "Le musée est fermé pendant les jours fériés.", "Il treno per Milano parte dal binario nove."),
    )

    private fun pageFonts() = listOf("기본" to Typeface.DEFAULT, "얇게" to Typeface.create("sans-serif-thin", Typeface.NORMAL), "명조" to Typeface.SERIF, "고정폭" to Typeface.MONOSPACE) +
        faces("Times" to "times.ttf", "Georgia" to "georgia.ttf", "Courier" to "cour.ttf", "Impact" to "impact.ttf")

    /** 사전 보정(#235)을 켜고 끈 결과를 같은 인식 결과에서 견준다. 글은 보정 규칙을 만들 때 쓰지 않은 것이다. */
    @Test
    fun spellingReport() {
        val off = linkedMapOf<String, Score>()
        val on = linkedMapOf<String, Score>()
        ScreenTextRecognizer().use { pipeline ->
            runBlocking { pipeline.warmUp() }
            for ((label, face) in pageFonts()) for ((size, soft) in listOf(40f to 0f, 26f to 0.55f)) pages.forEachIndexed { i, page ->
                val kind = listOf("영어 문장", "영어 문장", "영어 단어", "다른 언어")[i]
                val scene = styled(kind, page, Style(face = face, size = size, soft = soft, columns = if (i == 2) 2 else 1, gap = 60f))
                val plain = OcrPostProcessor.process(runBlocking { pipeline.recognize(scene.bitmap) }.blocks)
                val t = SystemClock.elapsedRealtimeNanos()
                val fixed = OcrSpelling.process(plain)
                val us = (SystemClock.elapsedRealtimeNanos() - t) / 1000
                val group = if (soft > 0f) "$kind(작고 흐림)" else kind
                off.getOrPut(group) { Score() }.add(evaluate(scene, plain.flatMap { it.lines }, 0, null))
                on.getOrPut(group) { Score() }.add(evaluate(scene, fixed.flatMap { it.lines }, 0, "$group/$label"))
                plain.flatMap { it.lines }.zip(fixed.flatMap { it.lines }).filter { (a, b) -> a !== b }.forEach { (a, b) ->
                    val from = a.text.split(' ')
                    from.zip(b.text.split(' ')).filter { it.first != it.second }.forEach { (x, y) ->
                        val word = y.trim { !it.isLetter() }
                        Log.i(TAG, "고침 ${if (page.any { p -> p.contains(word) }) "맞음" else "틀림"} [$group/$label] $x → $y")
                    }
                }
                Log.i(TAG, "@ $group | $label | 보정 ${us}us")
            }
        }
        off.keys.forEach { Log.i(TAG, "합계 $it: 보정 전 ${off[it]} / 후 ${on[it]}") }
    }

    /**
     * ML Kit이 찾은 줄을 PaddleOCR 인식 모델로도 읽어 나란히 적는다. 어떤 기준으로 섞을지는 로그로 따진다.
     * 모델은 저장소에 넣지 않는다: [PADDLE_DIR]에 <이름>.onnx · <이름>.yml(Hugging Face PaddlePaddle/..._onnx)을 넣어 둔다.
     */
    @Test
    fun paddleReport() {
        val before = android.os.Debug.getNativeHeapAllocatedSize()
        val models = listOf("v6small", "v5ko").filter { java.io.File("$PADDLE_DIR/$it.onnx").canRead() }
            .map { name -> val t = SystemClock.elapsedRealtime(); PaddleRecognizer(PADDLE_DIR, name).also { Log.i(TAG, "모델 $name 여는 데 ${SystemClock.elapsedRealtime() - t}ms") } }
        Log.i(TAG, "모델 메모리 ${(android.os.Debug.getNativeHeapAllocatedSize() - before) / 1_000_000}MB")
        val fresh = pageFonts().asSequence().flatMap { (label, face) ->
            listOf(40f to 0f, 26f to 0.55f).flatMap { (size, soft) ->
                pages.mapIndexed { i, page -> Triple("새 글", "$label ${size.toInt()}", styled("$i", page, Style(face = face, size = size, soft = soft, columns = if (i == 2) 2 else 1, gap = 60f))) }
            }
        }
        val all = fresh + variations().filter { it.first != "위치" } + scenes().asSequence().map { Triple("전체", it.name, it) }
        ScreenTextRecognizer().use { pipeline ->
            runBlocking { pipeline.warmUp() }
            for ((group, label, scene) in all) {
                val t = SystemClock.elapsedRealtime()
                val result = runBlocking { pipeline.recognize(scene.bitmap) }
                val ms = SystemClock.elapsedRealtime() - t
                val lines = OcrSpelling.process(OcrPostProcessor.process(result.blocks)).flatMap { it.lines }.filter { it.bounds != null }
                Log.i(TAG, "P\tscene\t$group\t$label\t${scene.name}\t${ms}\t${lines.size}")
                for (truth in scene.truths) {
                    val hits = lines.filter { l -> l.bounds!!.centerY() in truth.box.top..truth.box.bottom && l.bounds.centerX() in truth.box.left..truth.box.right }.sortedBy { it.bounds!!.left }
                    if (hits.isEmpty()) Log.i(TAG, "P\tmiss\t${truth.text}")
                    for ((k, line) in hits.withIndex()) {
                        val hangul = line.text.any { it in '가'..'힣' }
                        val reads = models.filter { (it.name == "v5ko") == hangul }.joinToString("\t") { m ->
                            val s = SystemClock.elapsedRealtimeNanos()
                            val r = m.read(scene.bitmap, line.bounds!!)
                            "${m.name}\t${r.first}\t${"%.3f".format(r.second)}\t${(SystemClock.elapsedRealtimeNanos() - s) / 1000}"
                        }
                        Log.i(TAG, "P\tline\t${truth.text}\t$k/${hits.size}\t${line.text}\t${"%.3f".format(line.confidence)}\t${line.bounds!!.height()}\t$reads")
                    }
                }
            }
        }
        models.forEach { it.close() }
    }

    private companion object {
        const val PADDLE_DIR = "/data/local/tmp/paddle"
        const val TAG = "OcrBench"
        const val FONT_DIR = "/data/local/tmp/ocrfonts"
        const val W = 1080
        const val H = 2400
    }
}
