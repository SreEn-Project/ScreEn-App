package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Rect
import android.os.SystemClock
import android.util.Log
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith

/**
 * 실제 화면 모양을 흉내 낸 장면(게임 대사 · 표 · 작은 UI · 목록 · 가로 · 세로)을 그려 문자 인식부터 블록 묶기까지 본다.
 * 합격 기준: (1) 줄 정확도 95% 이상 (2) 같은 문단이어야 할 줄은 한 블록, 다른 항목은 다른 블록.
 * 실행: adb shell am instrument -w -e class com.example.translation_poc_app.ocr.ScenarioBenchTest com.example.translation_poc_app.test/androidx.test.runner.AndroidJUnitRunner
 * 결과: adb logcat -d -s ScenBench:I
 */
@RunWith(AndroidJUnit4::class)
class ScenarioBenchTest {

    /** [group]이 같은 줄은 한 블록이어야 하고, 다른 group은 다른 블록이어야 한다. */
    private class Truth(val text: String, val box: Rect, val group: Int)
    private class Scene(val name: String, val bitmap: Bitmap, val truths: List<Truth>)

    private class Painter(val w: Int, val h: Int, bg: Int) {
        val bmp: Bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bmp).also { it.drawColor(bg) }
        val truths = mutableListOf<Truth>()
        private var nextGroup = 0
        fun newGroup() = nextGroup++

        fun fill(l: Int, t: Int, r: Int, b: Int, color: Int) {
            canvas.drawRect(l.toFloat(), t.toFloat(), r.toFloat(), b.toFloat(), Paint().apply { this.color = color })
        }

        /** 글자 [text]를 (x, baseline)에 그린다. 정답 상자는 글자 위쪽 ~ 아래쪽. 그린 오른쪽 끝 x를 돌려준다. */
        fun text(text: String, x: Int, baseline: Int, size: Float, color: Int, group: Int, bold: Boolean = false, expect: Boolean = true): Int {
            val p = Paint(Paint.ANTI_ALIAS_FLAG).apply { textSize = size; this.color = color; isFakeBoldText = bold }
            canvas.drawText(text, x.toFloat(), baseline.toFloat(), p)
            val width = p.measureText(text).toInt()
            if (expect) truths += Truth(text, Rect(x, (baseline - size).toInt(), x + width, (baseline + size * 0.3f).toInt()), group)
            return x + width
        }

        fun scene(name: String) = Scene(name, bmp, truths.toList())
    }

    // ---- 장면 ----

    /** 게임 대사: 위는 배경 그림, 아래 반투명 어두운 상자에 이름표 + 대사. */
    private fun dialogue(name: String, speaker: String, lines: List<String>, hint: String?, w: Int, h: Int, dark: Boolean, tight: Boolean = false, straddle: Boolean = false): Scene {
        val p = Painter(w, h, if (dark) Color.rgb(24, 28, 44) else Color.rgb(150, 190, 230))
        val r = java.util.Random(7)
        repeat(30) { p.fill(r.nextInt(w), r.nextInt(h / 2), r.nextInt(w), r.nextInt(h / 2), Color.rgb(r.nextInt(255), r.nextInt(255), r.nextInt(255))) }
        val panelTop = (h * 0.68f).toInt()
        val panel = if (dark) Color.rgb(10, 10, 16) else Color.rgb(40, 44, 70)
        p.fill(40, panelTop, w - 40, h - 150, panel)
        val nameG = p.newGroup()
        if (!tight) p.fill(60, panelTop - 50, 60 + 260, panelTop + 20, Color.rgb(200, 90, 60))
        val nameY = if (tight && !straddle) panelTop + 65 else panelTop + 5
        p.text(speaker, 80, nameY, 44f, if (tight) Color.rgb(255, 220, 120) else Color.WHITE, nameG, bold = true)
        val bodyG = p.newGroup()
        val first = if (tight) nameY + 62 else panelTop + 110
        lines.forEachIndexed { i, l -> p.text(l, 80, first + i * 62, 44f, Color.WHITE, bodyG) }
        if (hint != null) p.text(hint, w - 520, h - 40, 28f, Color.rgb(230, 230, 230), p.newGroup())
        return p.scene(name)
    }

    /** 칸 사이가 좁은 표(공백 없는 CJK). 칸마다 따로 번역해야 한다. */
    private fun table(name: String, header: List<String>, rows: List<List<String>>, size: Float, dark: Boolean, w: Int = 1080, h: Int = 2424): Scene {
        val bg = if (dark) Color.rgb(20, 20, 24) else Color.WHITE
        val fg = if (dark) Color.rgb(225, 225, 225) else Color.BLACK
        val p = Painter(w, h, bg)
        val colW = (w - 120) / header.size
        (listOf(header) + rows).forEachIndexed { r, row ->
            row.forEachIndexed { c, cell -> p.text(cell, 60 + c * colW, 260 + r * (size * 2.0f).toInt(), size, fg, p.newGroup(), bold = r == 0) }
        }
        return p.scene(name)
    }

    /** 한 줄에 하나씩인 목록(설정 · 채팅 목록 등). 줄마다 다른 항목이다. */
    private fun list(name: String, items: List<String>, size: Float, dark: Boolean, sub: List<String>? = null): Scene {
        val bg = if (dark) Color.rgb(18, 18, 22) else Color.WHITE
        val fg = if (dark) Color.rgb(235, 235, 235) else Color.rgb(20, 20, 20)
        val gray = if (dark) Color.rgb(150, 150, 155) else Color.rgb(110, 110, 115)
        val p = Painter(1080, 2424, bg)
        items.forEachIndexed { i, t ->
            val y = 200 + i * (size * (if (sub != null) 3.6f else 2.4f)).toInt()
            val g = p.newGroup()
            p.text(t, 60, y, size, fg, g)
            if (sub != null) p.text(sub[i], 60, y + (size * 1.3f).toInt(), size * 0.75f, gray, -1)
        }
        return p.scene(name)
    }

    /** 문단: 줄은 모두 같은 블록이어야 한다. */
    private fun paragraph(name: String, lines: List<String>, size: Float, dark: Boolean): Scene {
        val p = Painter(1080, 2424, if (dark) Color.rgb(16, 16, 18) else Color.rgb(250, 247, 240))
        val g = p.newGroup()
        lines.forEachIndexed { i, l -> p.text(l, 70, 300 + i * (size * 1.5f).toInt(), size, if (dark) Color.rgb(220, 220, 220) else Color.rgb(30, 30, 30), g) }
        return p.scene(name)
    }

    /** 세로쓰기: 글자를 한 자씩 위에서 아래로, 줄은 오른쪽에서 왼쪽으로. 줄 하나가 정답 한 줄. */
    private fun vertical(name: String, columns: List<String>, size: Float): Scene {
        val p = Painter(1080, 2424, Color.rgb(250, 247, 240))
        val g = p.newGroup()
        columns.forEachIndexed { i, col ->
            val x = 900 - i * (size * 1.8f).toInt()
            val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { textSize = size; color = Color.BLACK }
            col.forEachIndexed { j, ch -> p.canvas.drawText(ch.toString(), x.toFloat(), 300f + j * size * 1.15f, paint) }
            p.truths += Truth(col, Rect(x, 300 - size.toInt(), x + size.toInt(), 300 + (col.length * size * 1.15f).toInt()), g)
        }
        return p.scene(name)
    }

    private fun scenes(): List<Scene> = buildList {
        val ko = listOf("오늘은 정말 긴 하루였어, 이제 집에 가서", "푹 쉬고 싶네.")
        val en = listOf("It has been a really long day, and I just", "want to go home and rest.")
        val ja = listOf("今日は本当に長い一日だった、もう家に", "帰って休みたい。")
        add(dialogue("대사 한국어 라이트 세로화면", "제시카", ko, null, 1080, 2424, false))
        add(dialogue("대사 한국어 다크 세로화면 + 하단힌트", "제시카", ko, "화면을 터치해 계속", 1080, 2424, true))
        add(dialogue("대사 영어 라이트 세로화면 + 하단힌트", "Jessica", en, "Tap to continue", 1080, 2424, false))
        add(dialogue("대사 일본어 다크 가로화면", "ジェシカ", ja, "タップして続ける", 2424, 1080, true))
        add(dialogue("대사 영어 라이트 가로화면", "Jessica", en, null, 2424, 1080, false))
        add(dialogue("대사 이름 바로 위 한국어 라이트", "제시카", ko, null, 1080, 2424, false, tight = true))
        add(dialogue("대사 이름표가 상자 가장자리에 걸침(어려운 경우) 한국어", "제시카", ko, null, 1080, 2424, false, tight = true, straddle = true))
        add(dialogue("대사 이름 바로 위 영어 다크", "Jessica", en, null, 1080, 2424, true, tight = true))
        add(dialogue("대사 이름 바로 위 일본어 다크 가로", "ジェシカ", ja, "タップして続ける", 2424, 1080, true, tight = true))
        add(table("표 일본어 라이트", listOf("名前", "年齢", "職業"), listOf(listOf("田中太郎", "二十五歳", "会社員"), listOf("鈴木花子", "三十一歳", "教師"), listOf("佐藤健", "四十二歳", "医者")), 44f, false))
        add(table("표 중국어 다크", listOf("姓名", "年龄", "职业"), listOf(listOf("王小明", "二十五岁", "工程师"), listOf("李美丽", "三十一岁", "教师"), listOf("张伟", "四十二岁", "医生")), 44f, true))
        add(table("표 한국어 라이트 촘촘", listOf("이름", "나이", "직업", "지역"), listOf(listOf("김민수", "스물다섯", "개발자", "서울"), listOf("이지은", "서른하나", "교사", "부산")), 40f, false))
        add(list("목록 한국어 라이트 작은 글자", listOf("알림 설정", "화면 밝기", "언어 및 입력", "저장 공간", "배터리 사용량", "보안 및 개인정보", "앱 권한", "계정 관리"), 34f, false, listOf("앱별 알림을 관리합니다", "밝기와 자동 조절", "표시 언어 변경", "사용 가능한 공간 확인", "앱별 사용량 보기", "잠금 화면과 비밀번호", "카메라 마이크 접근", "로그인 정보 수정")))
        add(list("목록 영어 다크 작은 글자", listOf("Notifications", "Display brightness", "Language and input", "Storage", "Battery usage", "Security and privacy", "App permissions", "Account settings"), 30f, true, listOf("Manage alerts for each app", "Brightness and adaptive mode", "Change the display language", "See how much space is left", "View usage by app", "Lock screen and password", "Camera and microphone access", "Edit your sign-in details")))
        add(list("목록 일본어 라이트 촘촘", listOf("通知設定", "画面の明るさ", "言語と入力", "ストレージ", "バッテリー使用量", "セキュリティ", "アプリの権限", "アカウント管理", "ネットワーク", "音とバイブ"), 30f, false))
        add(paragraph("문단 영어 라이트 4줄", listOf("The committee will announce its decision on Friday,", "after reviewing all of the proposals that were", "submitted over the past three months by the", "members of the regional planning board."), 38f, false))
        add(paragraph("문단 한국어 다크 4줄", listOf("위원회는 금요일에 결정을 발표할 예정이며, 지난", "석 달 동안 지역 계획 위원회 구성원들이 제출한", "모든 제안서를 검토한 뒤에 최종 결과를", "알려 드리겠습니다."), 38f, true))
        add(paragraph("문단 일본어 라이트 3줄", listOf("委員会は金曜日に決定を発表する予定で、過去三か月間に", "地域計画委員会のメンバーが提出したすべての提案を", "検討した後に最終結果をお知らせします。"), 36f, false))
        add(vertical("세로쓰기 일본어", listOf("吾輩は猫である。", "名前はまだ無い。", "どこで生れたか"), 48f))
    }

    /** 같은 장면을 다른 해상도(작은 폰 · 태블릿)로 줄이거나 키운다. 글자와 정답 상자가 같이 바뀐다. [lossy]면 JPEG로 눌러 영상 캡처처럼 만든다. */
    private fun scaled(scene: Scene, factor: Float, label: String, lossy: Boolean = false): Scene {
        var bmp = if (factor == 1f) scene.bitmap else Bitmap.createScaledBitmap(scene.bitmap, (scene.bitmap.width * factor).toInt(), (scene.bitmap.height * factor).toInt(), true)
        if (lossy) {
            val bytes = java.io.ByteArrayOutputStream().also { bmp.compress(Bitmap.CompressFormat.JPEG, 55, it) }.toByteArray()
            bmp = android.graphics.BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        }
        val truths = scene.truths.map { t -> Truth(t.text, Rect((t.box.left * factor).toInt(), (t.box.top * factor).toInt(), (t.box.right * factor).toInt(), (t.box.bottom * factor).toInt()), t.group) }
        return Scene("${scene.name} [$label]", bmp, truths)
    }

    private fun allScenes(): List<Scene> {
        val only = androidx.test.platform.app.InstrumentationRegistry.getArguments().getString("profiles") ?: "base"
        val base = scenes()
        return buildList {
            if ("base" in only) addAll(base)
            if ("small" in only) addAll(base.map { scaled(it, 0.667f, "작은 폰 720") })
            if ("tablet" in only) addAll(base.map { scaled(it, 1.5f, "태블릿 1620") })
            if ("lossy" in only) addAll(base.map { scaled(it, 1f, "영상 캡처(JPEG 55)", lossy = true) })
        }
    }

    // ---- 평가 ----

    private fun squash(s: String) = s.replace('歲', '歳').filter { !it.isWhitespace() }.lowercase().trim('.', '|', '、', '。')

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

    private fun inside(r: Rect?, box: Rect) = r != null && r.centerX() in box.left..box.right && r.centerY() in box.top..box.bottom

    @Test
    fun measure() {
        var lines = 0; var exact = 0; var missing = 0; var chars = 0; var errors = 0
        var scenesPassed = 0; var structFail = 0; var noise = 0; var total = 0
        ScreenTextRecognizer().use { pipeline ->
            runBlocking { pipeline.warmUp() }
            for (scene in allScenes()) {
                total++
                androidx.test.platform.app.InstrumentationRegistry.getInstrumentation().targetContext.getExternalFilesDir(null)?.let { dir ->
                    java.io.FileOutputStream(java.io.File(dir, "scene${total}.png")).use { scene.bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
                }
                val t0 = SystemClock.elapsedRealtime()
                val result = runBlocking { pipeline.recognize(scene.bitmap) }
                val ms = SystemClock.elapsedRealtime() - t0
                val blocks = OcrBlockMerger.merge(OcrScriptSplitter.split(OcrSpelling.process(OcrPostProcessor.process(OcrCleaner.clean(result.blocks)))))
                var sceneLines = 0; var sceneExact = 0
                val blockOf = scene.truths.map { t -> blocks.indexOfFirst { b -> b.lines.any { inside(it.bounds, t.box) } || inside(b.bounds, t.box) } }
                for ((i, t) in scene.truths.withIndex()) {
                    val hits = blocks.flatMap { it.lines }.filter { inside(it.bounds, t.box) }.sortedBy { it.bounds!!.left }
                    val got = squash(hits.joinToString("") { it.text })
                    val want = squash(t.text)
                    sceneLines++; lines++; chars += want.length
                    errors += minOf(distance(want, got), want.length)
                    if (got.isEmpty()) { missing++ }
                    if (got == want) { sceneExact++; exact++ } else Log.i(TAG, "    [읽기] ${t.text} → ${hits.joinToString(" ") { "${it.text}(${"%.2f".format(it.confidence)})" }.ifEmpty { "없음" }}")
                    if (blockOf[i] < 0) Log.i(TAG, "    [블록없음] ${t.text}")
                }
                // 구조: 같은 group은 같은 블록, 다른 group은 다른 블록.
                var structOk = true
                for (i in scene.truths.indices) for (j in i + 1 until scene.truths.size) {
                    if (blockOf[i] < 0 || blockOf[j] < 0) continue
                    if (scene.truths[i].group < 0 || scene.truths[j].group < 0) continue
                    val sameGroup = scene.truths[i].group == scene.truths[j].group
                    val sameBlock = blockOf[i] == blockOf[j]
                    if (sameGroup != sameBlock) {
                        structOk = false
                        if (sameGroup) Log.i(TAG, "    [쪼개짐] '${scene.truths[i].text}' / '${scene.truths[j].text}'")
                        else Log.i(TAG, "    [합쳐짐] '${scene.truths[i].text}' + '${scene.truths[j].text}'")
                    }
                }
                val extra = blocks.flatMap { it.lines }.filter { l -> scene.truths.none { inside(l.bounds, it.box) } }
                noise += extra.size
                val acc = 100f * sceneExact / maxOf(sceneLines, 1)
                val pass = acc >= 95f && structOk
                if (pass) scenesPassed++
                if (!structOk) structFail++
                Log.i(TAG, "■ ${scene.name}: ${if (pass) "통과" else "실패"} 줄 정확 $sceneExact/$sceneLines (${"%.0f".format(acc)}%) 구조 ${if (structOk) "정상" else "어긋남"} 잡음 ${extra.size}줄 ${ms}ms")
                blocks.forEachIndexed { i, b -> Log.i(TAG, "    블록$i ${b.bounds?.flattenToString()}: ${b.text.replace("\n", " / ")}") }
                if (extra.isNotEmpty()) Log.i(TAG, "    잡음: ${extra.joinToString { it.text }}")
            }
        }
        Log.i(TAG, "합계 장면 통과 $scenesPassed/$total, 줄 정확 $exact/$lines (${"%.1f".format(100f * exact / lines)}%) 누락 $missing 글자오류 ${"%.1f".format(100f * errors / maxOf(chars, 1))}% 구조어긋난 장면 $structFail 잡음 ${noise}줄")
    }

    companion object { private const val TAG = "ScenBench" }
}
