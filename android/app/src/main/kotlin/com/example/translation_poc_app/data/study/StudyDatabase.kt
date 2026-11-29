package com.example.translation_poc_app.data.study

import androidx.room.Dao
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Transaction

/**
 * 학습 목표 (AD-23). 기록 · 단어장과 같은 DB(AppDatabase)에 둔다.
 * - [date]가 null이면 매일 목표, 값(yyyy-MM-dd)이 있으면 그 날만의 목표.
 * - 매일 목표를 바꾸면 옛 줄의 [endDate]를 어제로 닫고 오늘부터 새 줄을 둔다 → 지난 날의 목표 · 달성률이 그대로 남는다.
 * - [kind]: memorized(외운 단어 수) · minutes(학습 시간) · sessions(학습 횟수) · custom(직접 체크).
 */
@Entity(tableName = "study_goals", indices = [Index(value = ["date"])])
data class StudyGoalEntity(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val kind: String,
    /** custom 목표의 글. */
    val title: String? = null,
    /** 자동 집계 목표의 목표치 (custom은 1). */
    val target: Int,
    /** 자동 집계 목표를 켰는지. 끈 목표도 줄은 남긴다 (값을 기억). */
    val enabled: Boolean = true,
    /** 그 날만의 목표 날짜. 매일 목표면 null. */
    val date: String? = null,
    /** 매일 목표가 적용되기 시작한 날 (yyyy-MM-dd). */
    val startDate: String,
    /** 매일 목표가 끝난 날 (그 날까지 적용). 아직 쓰는 중이면 null. */
    val endDate: String? = null,
    val createdAt: Long,
)

/** custom 목표를 그 날 체크했는지. 목표가 지워지면 함께 지운다. */
@Entity(
    tableName = "study_goal_checks",
    primaryKeys = ["goalId", "date"],
    foreignKeys = [
        ForeignKey(
            entity = StudyGoalEntity::class,
            parentColumns = ["id"],
            childColumns = ["goalId"],
            onDelete = ForeignKey.CASCADE,
        ),
    ],
)
data class StudyGoalCheckEntity(
    val goalId: Long,
    val date: String,
)

/** 날짜별 학습 시간(초) · 학습 횟수 누적 (AD-23). */
@Entity(tableName = "study_days")
data class StudyDayEntity(
    @PrimaryKey val date: String,
    val seconds: Long = 0,
    val sessions: Int = 0,
)

@Dao
interface StudyDao {
    /** [date]에 적용되는 목표: 그 날의 매일 목표 + 그 날만의 목표. */
    @Query(
        "SELECT * FROM study_goals WHERE (date IS NULL AND startDate <= :date AND (endDate IS NULL OR endDate >= :date)) " +
            "OR date = :date ORDER BY date IS NOT NULL, id",
    )
    suspend fun goalsOn(date: String): List<StudyGoalEntity>

    /** 지금 쓰는 매일 목표 (설정 화면용). */
    @Query("SELECT * FROM study_goals WHERE date IS NULL AND endDate IS NULL ORDER BY id")
    suspend fun currentDailyGoals(): List<StudyGoalEntity>

    /** [from]~[to] 사이에 그 날만의 목표가 있는 날짜 (달력 점). */
    @Query("SELECT DISTINCT date FROM study_goals WHERE date IS NOT NULL AND date >= :from AND date <= :to")
    suspend fun dayGoalDates(from: String, to: String): List<String>

    @Query("SELECT * FROM study_goals WHERE id = :id")
    suspend fun goal(id: Long): StudyGoalEntity?

    @Insert
    suspend fun insertGoal(goal: StudyGoalEntity): Long

    @Query("UPDATE study_goals SET endDate = :endDate WHERE id = :id")
    suspend fun closeGoal(id: Long, endDate: String)

    @Query("DELETE FROM study_goals WHERE id = :id")
    suspend fun deleteGoal(id: Long)

    @Query("SELECT goalId FROM study_goal_checks WHERE date = :date")
    suspend fun checkedOn(date: String): List<Long>

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insertCheck(check: StudyGoalCheckEntity)

    @Query("DELETE FROM study_goal_checks WHERE goalId = :goalId AND date = :date")
    suspend fun deleteCheck(goalId: Long, date: String)

    @Query("SELECT * FROM study_days WHERE date >= :from AND date <= :to ORDER BY date")
    suspend fun days(from: String, to: String): List<StudyDayEntity>

    @Insert(onConflict = OnConflictStrategy.IGNORE)
    suspend fun insertDay(day: StudyDayEntity)

    @Query("UPDATE study_days SET seconds = seconds + :seconds WHERE date = :date")
    suspend fun addSeconds(date: String, seconds: Long)

    @Query("UPDATE study_days SET sessions = sessions + 1 WHERE date = :date")
    suspend fun addSession(date: String)

    @Transaction
    suspend fun addTime(date: String, seconds: Long) {
        insertDay(StudyDayEntity(date))
        addSeconds(date, seconds)
    }

    @Transaction
    suspend fun countSession(date: String) {
        insertDay(StudyDayEntity(date))
        addSession(date)
    }

    /**
     * 매일 목표를 [today]부터 바꾼다: 같은 종류(custom이면 같은 id)의 지금 줄을 어제로 닫고 새 줄을 넣는다.
     * 오늘 시작한 줄이면 닫지 않고 지운 뒤 다시 넣는다 (하루에 여러 번 바꿔도 줄이 쌓이지 않게).
     */
    @Transaction
    suspend fun replaceDailyGoal(old: StudyGoalEntity?, new: StudyGoalEntity, today: String, yesterday: String): Long {
        if (old != null) {
            if (old.startDate >= today) deleteGoal(old.id) else closeGoal(old.id, yesterday)
        }
        return insertGoal(new)
    }
}
