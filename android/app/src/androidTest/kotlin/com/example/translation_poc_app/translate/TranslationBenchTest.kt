package com.example.translation_poc_app.translate

import android.os.SystemClock
import android.util.Log
import androidx.test.ext.junit.runners.AndroidJUnit4
import kotlinx.coroutines.runBlocking
import org.junit.Test
import org.junit.runner.RunWith

/**
 * 번역 품질 · 지연 점검: 장면 시험에서 나오는 모양의 글(대사 · 설정 목록 · 표 칸 · 문단)을 ML Kit 번역에 넣어 결과와 시간을 본다.
 * 합격 기준: 빈 결과 없음, 원문 그대로 반환 없음, 원문 글자 잔류 없음, 둘째 번역부터 1초 안.
 * 결과: adb logcat -d -s TransBench:I
 */
@RunWith(AndroidJUnit4::class)
class TranslationBenchTest {

    private data class Case(val source: String, val target: String, val text: String)

    private val cases = listOf(
        Case("ko", "en", "오늘은 정말 긴 하루였어, 이제 집에 가서 푹 쉬고 싶네."),
        Case("ko", "en", "제시카"),
        Case("ko", "en", "알림 설정"),
        Case("ko", "en", "앱별 알림을 관리합니다"),
        Case("ko", "en", "위원회는 금요일에 결정을 발표할 예정이며, 지난 석 달 동안 지역 계획 위원회 구성원들이 제출한 모든 제안서를 검토한 뒤에 최종 결과를 알려 드리겠습니다."),
        Case("ja", "ko", "今日は本当に長い一日だった、もう家に帰って休みたい。"),
        Case("ja", "ko", "名前"), Case("ja", "ko", "田中太郎"), Case("ja", "ko", "会社員"),
        Case("ja", "ko", "バッテリー使用量"), Case("ja", "ko", "パスワードを変更"), Case("ja", "ko", "検索結果"),
        Case("zh", "ko", "设置已保存"), Case("zh", "ko", "搜索结果"), Case("zh", "ko", "接收通知"), Case("zh", "ko", "工程师"),
        Case("en", "ko", "It has been a really long day, and I just want to go home and rest."),
        Case("en", "ko", "Jessica"),
        Case("en", "ko", "Manage alerts for each app"),
        Case("en", "ko", "The committee will announce its decision on Friday, after reviewing all of the proposals that were submitted over the past three months by the members of the regional planning board."),
        Case("ko", "ja", "비밀번호 변경"), Case("ko", "zh", "검색 결과가 없습니다"),
        Case("en", "ja", "Please verify your email before you continue."),
        Case("de", "ko", "Überraschung! Das Frühstück ist fertig."),
        Case("es", "ko", "Hoy ha sido un día muy largo y quiero descansar."),
    )

    private fun script(s: String): Set<Char> = s.filter { it.isLetter() }.map {
        when (it.code) {
            in 0xAC00..0xD7A3 -> 'K'
            in 0x3040..0x30FF -> 'J'
            in 0x4E00..0x9FFF -> 'C'
            in 0x41..0x24F -> 'L'
            else -> 'O'
        }
    }.toSet()

    @Test
    fun measure() {
        val engine = MlKitTranslationEngine(autoDownload = true, downloadPolicy = ModelDownloadPolicy(wifiOnly = false), downloadTimeoutMs = 300_000)
        var ok = 0
        val firstMs = mutableListOf<Long>()
        val laterMs = mutableListOf<Long>()
        val seen = mutableSetOf<String>()
        for (c in cases) {
            val key = "${c.source}>${c.target}"
            val t = SystemClock.elapsedRealtime()
            val r = runBlocking { engine.translate(TranslationRequest(c.text, c.source, c.target)) }
            val ms = SystemClock.elapsedRealtime() - t
            val first = seen.add(key)
            (if (first) firstMs else laterMs) += ms
            val out = (r as? EngineResult.Ok)?.value?.text
            val problems = buildList {
                if (out == null) add("실패 ${r}")
                else {
                    if (out.isBlank()) add("빈 결과")
                    if (out.trim() == c.text.trim()) add("원문 그대로")
                    if (c.source in setOf("ja", "zh") && c.target in setOf("ko", "en") && out.any { it.code in 0x3040..0x30FF || it.code in 0x4E00..0x9FFF }) add("원문 글자 잔류")
                    if (!first && ms > 1000) add("느림 ${ms}ms")
                }
            }
            if (problems.isEmpty()) ok++
            Log.i(TAG, "${if (problems.isEmpty()) "통과" else "문제 $problems"} [$key ${if (first) "첫 번역" else "이후"} ${ms}ms] ${c.text.take(40)} → ${out}")
        }
        Log.i(TAG, "합계 통과 $ok/${cases.size} 첫 번역(모델 받기 포함) 평균 ${firstMs.average().toLong()}ms 최대 ${firstMs.maxOrNull()}ms / 이후 평균 ${laterMs.average().toLong()}ms 최대 ${laterMs.maxOrNull()}ms")
    }

    companion object { private const val TAG = "TransBench" }
}
