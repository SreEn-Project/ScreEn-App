package com.example.translation_poc_app.ocr

import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.os.SystemClock
import android.util.Log
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith

/**
 * 자동 모드에서 여러 문자가 섞인 화면의 글을 빠뜨리지 않는지 본다 (Q06 검토). 앞 화면이 정한 첫 인식기가 다음 화면에 이어지므로 화면을 차례로 읽힌다.
 * 결과: adb logcat -d -s MixedScreen:I
 */
@RunWith(AndroidJUnit4::class)
class MixedScreenTest {

    private val zh = listOf("设置已经保存到您的账户中", "搜索结果会显示在这个页面", "点击右上角可以打开菜单", "今天的天气非常适合散步", "购买车票之前请确认时间", "我们会尽快处理您的请求")
    private val ja = listOf("設定をアカウントに保存しました", "検索結果はこのページに表示されます", "接続を確認してもう一度お試しください", "今日は散歩にぴったりの天気です", "切符を買う前に時間を確かめてください")
    private val ko = listOf("설정을 계정에 저장했습니다", "검색 결과가 이 화면에 나옵니다", "연결을 확인하고 다시 시도하세요", "오늘은 산책하기 좋은 날씨예요", "표를 사기 전에 시간을 확인하세요")
    private val hi = listOf("आपकी सेटिंग खाते में सहेजी गई है", "खोज के परिणाम यहाँ दिखाई देंगे", "कृपया कनेक्शन जाँचें और फिर प्रयास करें", "आज का मौसम टहलने के लिए अच्छा है")
    private val gu = listOf("તમારી સેટિંગ ખાતામાં સાચવવામાં આવી છે", "શોધનાં પરિણામો અહીં દેખાશે", "કૃપા કરીને ફરી પ્રયાસ કરો")
    private val th = listOf("บันทึกการตั้งค่าในบัญชีของคุณแล้ว", "ผลการค้นหาจะแสดงที่หน้านี้", "โปรดตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง")
    private val ar = listOf("تم حفظ الإعدادات في حسابك", "ستظهر نتائج البحث في هذه الصفحة", "يرجى التحقق من الاتصال والمحاولة مرة أخرى")
    private val en = listOf("Your settings were saved to the account", "Search results will appear on this page", "Please check the connection and try again", "The weather today is perfect for a walk", "Confirm the time before buying a ticket", "We will handle your request very soon")
    private val vi = listOf("Cài đặt của bạn đã được lưu vào tài khoản", "Kết quả tìm kiếm sẽ hiển thị ở trang này", "Vui lòng kiểm tra kết nối rồi thử lại", "Thời tiết hôm nay rất đẹp để đi dạo", "Hãy xác nhận thời gian trước khi mua vé", "Chúng tôi sẽ sớm xử lý yêu cầu của bạn")

    /** [before]를 먼저 읽혀 첫 인식기를 정한 뒤 [lines]를 읽힌다. */
    private class Case(val name: String, val before: List<String>?, val lines: List<String>, val unreadable: List<String> = emptyList())

    private val cases = listOf(
        Case("중 뒤 중+한", zh, zh + ko.take(2)),
        Case("중 뒤 중+일", zh, zh + ja.take(2)),
        Case("중 뒤 중+한 한 줄", zh, zh + ko.take(1)),
        Case("일 뒤 일+한", ja, ja + ko.take(2)),
        Case("일 뒤 일+중", ja, ja + zh.take(2)),
        Case("한 뒤 한+일", ko, ko + ja.take(2)),
        Case("한 뒤 한+중", ko, ko + zh.take(2)),
        Case("중 뒤 한", zh, ko),
        Case("힌 뒤 영+한", hi, en + ko.take(2)),
        Case("힌 뒤 영+일", hi, en + ja.take(2)),
        Case("힌 뒤 한", hi, ko),
        Case("힌 뒤 일", hi, ja),
        Case("힌 뒤 힌+한", hi, hi + ko.take(2)),
        Case("힌 뒤 힌+영", hi, hi + en.take(2)),
        // 어느 인식기도 모르는 문자. 읽을 수 없으니 엉뚱한 힌디어를 내지 않는지만 본다.
        Case("힌 뒤 구자라트", hi, emptyList(), gu),
        Case("힌 뒤 태국", hi, emptyList(), th),
        Case("힌 뒤 아랍", hi, emptyList(), ar),
        Case("처음 베+한", null, vi + ko.take(2)),
        Case("처음 베+일", null, vi + ja.take(2)),
        Case("중 뒤 베+한", zh, vi + ko.take(2)),
        Case("베 뒤 베+한", vi, vi + ko.take(2)),
        Case("영 뒤 영+일", en, en + ja.take(2)),
        Case("베 뒤 영+한", vi, en + ko.take(2)),
        Case("일 뒤 영+한", ja, en + ko.take(2)),
        Case("영+일 뒤 영", en + ja.take(2), en),
    )

    private fun draw(lines: List<String>): Bitmap {
        val bitmap = Bitmap.createBitmap(1080, 2424, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap).apply { drawColor(Color.rgb(250, 250, 250)) }
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { textSize = 40f; color = Color.rgb(20, 20, 20) }
        lines.forEachIndexed { i, line -> canvas.drawText(line, 60f, 260f + i * 150f, paint) }
        return bitmap
    }

    private fun squash(text: String) = text.filter { it.isLetterOrDigit() }.lowercase()

    /** 읽은 글이 정답과 얼마나 같은가 (0~1). */
    private fun likeness(want: String, got: String): Float {
        val a = squash(want)
        val b = squash(got)
        var prev = IntArray(b.length + 1) { it }
        for (i in 1..a.length) {
            val cur = IntArray(b.length + 1).also { it[0] = i }
            for (j in 1..b.length) cur[j] = minOf(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + if (a[i - 1] == b[j - 1]) 0 else 1)
            prev = cur
        }
        return 1f - prev[b.length].toFloat() / maxOf(a.length, b.length, 1)
    }

    @Test
    fun keepsEveryScript() {
        val failed = mutableListOf<String>()
        for (case in cases) ScreenTextRecognizer().use { recognizer ->
            runBlocking {
                recognizer.warmUp()
                case.before?.let { recognizer.recognize(draw(it)) }
                val screen = draw(case.lines + case.unreadable)
                val from = SystemClock.elapsedRealtime()
                var first = 0L
                val result = recognizer.recognize(screen, onProvisional = { if (first == 0L) first = SystemClock.elapsedRealtime() - from })
                val ms = SystemClock.elapsedRealtime() - from
                val read = result.blocks.flatMap { it.lines }
                val lost = case.lines.filterIndexed { i, want ->
                    val y = 260 + i * 150 - 14
                    likeness(want, read.filter { l -> l.bounds?.let { y in it.top..it.bottom } == true }.sortedBy { it.bounds!!.left }.joinToString("") { it.text }) < 0.7f
                }
                val fake = if (case.unreadable.isEmpty()) emptyList() else read.map { it.text }.filter { t -> t.any { it in '\u0900'..'\u097F' } }
                val got = read.map { "[%.2f] %s".format(it.confidence, it.text) }
                val extra = read.size - case.lines.size
                Log.i(TAG, "${case.name}: ${case.lines.size - lost.size}/${case.lines.size} 줄, 남는 줄 $extra, 첫 결과 ${first}ms, 전체 ${ms}ms ${lost.joinToString(" / ")}" + if (lost.isEmpty() && fake.isEmpty()) "" else " <- $got")
                if (lost.isNotEmpty() || fake.isNotEmpty()) failed += "${case.name}: ${(lost + fake).joinToString(" / ")}"
            }
        }
        assertEquals("빠뜨린 글이 있는 화면", emptyList<String>(), failed)
    }

    private companion object { const val TAG = "MixedScreen" }
}
