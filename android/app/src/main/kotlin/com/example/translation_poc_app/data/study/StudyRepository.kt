package com.example.translation_poc_app.data.study

import com.example.translation_poc_app.data.vocabulary.VocabularyRepository
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/** 하루 기록 한 줄: 학습 시간(초) · 학습 횟수 · 외운 단어 수. */
data class StudyDaySummary(val date: String, val seconds: Long, val sessions: Int, val memorized: Int)

/**
 * 학습 목표 · 학습 시간 저장소 (AD-23). 날짜는 기기 시간대의 yyyy-MM-dd.
 * 외운 단어 수는 단어장 연결 표의 외운 시각(memorizedAt)에서 센다.
 */
class StudyRepository(
    private val dao: StudyDao,
    private val vocabulary: VocabularyRepository,
    private val zone: () -> TimeZone = { TimeZone.getDefault() },
    private val now: () -> Long = { System.currentTimeMillis() },
) {
    // minSdk가 낮아 java.time 대신 Calendar로 날짜를 다룬다.
    private fun calendarOf(date: String): Calendar {
        val (y, m, d) = date.split('-').map { it.toInt() }
        return Calendar.getInstance(zone()).apply {
            clear()
            set(y, m - 1, d)
        }
    }

    private fun keyOf(c: Calendar): String =
        String.format(Locale.ROOT, "%04d-%02d-%02d", c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH))

    private fun today(): String = keyOf(Calendar.getInstance(zone()).apply { timeInMillis = now() })

    private fun yesterday(): String = keyOf(Calendar.getInstance(zone()).apply {
        timeInMillis = now()
        add(Calendar.DAY_OF_MONTH, -1)
    })

    suspend fun goalsOn(date: String): List<StudyGoalEntity> = dao.goalsOn(date)

    suspend fun currentDailyGoals(): List<StudyGoalEntity> = dao.currentDailyGoals()

    suspend fun checkedOn(date: String): List<Long> = dao.checkedOn(date)

    suspend fun dayGoalDates(from: String, to: String): List<String> = dao.dayGoalDates(from, to)

    /** [from]~[to] 날짜별 요약. 기록이 없는 날도 0으로 채운다. */
    suspend fun days(from: String, to: String): List<StudyDaySummary> {
        if (to < from) return emptyList()
        val stored = dao.days(from, to).associateBy { it.date }
        val result = mutableListOf<StudyDaySummary>()
        val cursor = calendarOf(from)
        while (true) {
            val key = keyOf(cursor)
            if (key > to) break
            val begin = cursor.timeInMillis
            cursor.add(Calendar.DAY_OF_MONTH, 1)
            val finish = cursor.timeInMillis
            val day = stored[key]
            result += StudyDaySummary(
                date = key,
                seconds = day?.seconds ?: 0,
                sessions = day?.sessions ?: 0,
                memorized = vocabulary.memorizedBetween(begin, finish),
            )
        }
        return result
    }

    /** 앱을 쓴 시간을 오늘에 더한다. 한 번에 6시간 넘는 값은 버린다 (시계 오류 방지). */
    suspend fun addStudyTime(seconds: Long) {
        if (seconds <= 0 || seconds > 6 * 3600) return
        dao.addTime(today(), seconds)
    }

    /** 카드 · 테스트 · 게임을 하나 끝냈을 때. */
    suspend fun addSession() = dao.countSession(today())

    /**
     * 자동 집계 매일 목표(memorized · minutes · sessions)의 목표치 · 켜짐을 오늘부터 바꾼다.
     * 값이 같으면 아무것도 하지 않는다.
     */
    suspend fun setAutoGoal(kind: String, target: Int, enabled: Boolean) {
        require(kind in AUTO_KINDS) { "unknown goal kind: $kind" }
        val old = dao.currentDailyGoals().firstOrNull { it.kind == kind }
        val value = target.coerceIn(1, 999)
        if (old != null && old.target == value && old.enabled == enabled) return
        val t = today()
        dao.replaceDailyGoal(
            old,
            StudyGoalEntity(kind = kind, target = value, enabled = enabled, startDate = t, createdAt = now()),
            today = t,
            yesterday = yesterday(),
        )
    }

    /** 직접 체크하는 목표를 더한다. [date]가 null이면 매일 목표, 아니면 그 날만. 글이 비면 -1. */
    suspend fun addCustomGoal(title: String, date: String?): Long {
        val text = title.trim().take(MAX_TITLE).ifEmpty { return -1 }
        return dao.insertGoal(
            StudyGoalEntity(
                kind = KIND_CUSTOM,
                title = text,
                target = 1,
                date = date,
                startDate = date ?: today(),
                createdAt = now(),
            ),
        )
    }

    /**
     * 목표를 뺀다. 그 날만의 목표는 지우고, 매일 목표는 어제까지로 닫아 지난 기록을 남긴다
     * (오늘 만든 매일 목표는 지운다).
     */
    suspend fun removeGoal(id: Long) {
        val goal = dao.goal(id) ?: return
        if (goal.date != null || goal.startDate >= today()) {
            dao.deleteGoal(id)
        } else {
            dao.closeGoal(id, yesterday())
        }
    }

    suspend fun setChecked(goalId: Long, date: String, checked: Boolean) {
        if (checked) dao.insertCheck(StudyGoalCheckEntity(goalId, date)) else dao.deleteCheck(goalId, date)
    }

    companion object {
        const val KIND_MEMORIZED = "memorized"
        const val KIND_MINUTES = "minutes"
        const val KIND_SESSIONS = "sessions"
        const val KIND_CUSTOM = "custom"
        val AUTO_KINDS = setOf(KIND_MEMORIZED, KIND_MINUTES, KIND_SESSIONS)
        const val MAX_TITLE = 40
    }
}
