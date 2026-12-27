package com.example.translation_poc_app

import com.example.translation_poc_app.data.study.StudyRepository
import android.app.ActivityManager
import android.content.Context
import android.net.ConnectivityManager
import com.example.translation_poc_app.translate.HyMtJniRuntime
import com.example.translation_poc_app.translate.HyMtModelManager
import java.io.File
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import com.example.translation_poc_app.data.history.AppDatabase
import com.example.translation_poc_app.data.history.HistoryRepository
import com.example.translation_poc_app.data.settings.SettingsRepository
import com.example.translation_poc_app.data.vocabulary.BuiltInWordbooks
import com.example.translation_poc_app.data.vocabulary.VocabularyRepository
import com.example.translation_poc_app.ocr.PaddleModels

/**
 * 프로세스 단위 공유 객체. Activity(Flutter 브리지)와 서비스가 같은 인스턴스를 쓴다.
 * 의존성이 늘어나면 DI 도입을 검토한다.
 */
object AppGraph {
    @Volatile
    private var settingsRepository: SettingsRepository? = null

    fun settingsRepository(context: Context): SettingsRepository =
        settingsRepository ?: synchronized(this) {
            settingsRepository ?: SettingsRepository(context.applicationContext).also {
                settingsRepository = it
            }
        }

    @Volatile
    private var database: AppDatabase? = null

    /** 기록 · 단어장이 함께 쓰는 DB. 처음 쓸 때 연다 (NA-23, AD-03). */
    private fun database(context: Context): AppDatabase =
        database ?: synchronized(this) {
            database ?: AppDatabase.create(context).also { database = it }
        }

    @Volatile
    private var historyRepository: HistoryRepository? = null

    /** 번역 기록 (NA-23). */
    fun historyRepository(context: Context): HistoryRepository =
        historyRepository ?: synchronized(this) {
            historyRepository ?: HistoryRepository(database(context).history()).also {
                historyRepository = it
            }
        }

    @Volatile
    private var vocabularyRepository: VocabularyRepository? = null

    /** 단어장 (AD-03). */
    fun vocabularyRepository(context: Context): VocabularyRepository =
        vocabularyRepository ?: synchronized(this) {
            vocabularyRepository ?: VocabularyRepository(database(context).vocabulary()).also {
                vocabularyRepository = it
            }
        }

    @Volatile
    private var builtInWordbooks: BuiltInWordbooks? = null

    /** 기본 제공 단어장 받기 (AD-24). */
    fun builtInWordbooks(context: Context): BuiltInWordbooks =
        builtInWordbooks ?: synchronized(this) {
            builtInWordbooks ?: BuiltInWordbooks(database(context).vocabulary()).also { builtInWordbooks = it }
        }

    @Volatile
    private var studyRepository: StudyRepository? = null

    /** 학습 목표 · 학습 시간 (AD-23). */
    fun studyRepository(context: Context): StudyRepository =
        studyRepository ?: synchronized(this) {
            studyRepository ?: StudyRepository(database(context).study(), vocabularyRepository(context)).also {
                studyRepository = it
            }
        }

    @Volatile
    private var hyMtModels: HyMtModelManager? = null

    @Volatile
    private var hyMtRuntime: HyMtJniRuntime? = null

    private val appScope = CoroutineScope(SupervisorJob() + Dispatchers.Default)

    /** 온디바이스 번역 AI 모델 파일 관리 (NA-27). 받기는 설정에서 사용자가 시작할 때만. */
    fun hyMtModels(context: Context): HyMtModelManager =
        hyMtModels ?: synchronized(this) {
            hyMtModels ?: run {
                val app = context.applicationContext
                HyMtModelManager(
                    dir = File(app.filesDir, "models/hymt"),
                    manifestUrl = BuildConfig.HYMT_MANIFEST_URL,
                    scope = appScope,
                    isUnmetered = {
                        val cm = app.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
                        cm.activeNetwork != null && !cm.isActiveNetworkMetered
                    },
                    totalRamBytes = {
                        val info = ActivityManager.MemoryInfo()
                        (app.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager).getMemoryInfo(info)
                        info.totalMem
                    },
                    freeSpace = { app.filesDir.usableSpace },
                    onBeforeDelete = { hyMtRuntime?.unload() },
                )
            }.also { hyMtModels = it }
        }

    /** 온디바이스 번역 AI 실행기. 프로세스에서 하나만 두고, 안 쓰면 알아서 메모리에서 내린다 (NA-27). */
    fun hyMtRuntime(context: Context): HyMtJniRuntime =
        hyMtRuntime ?: synchronized(this) {
            hyMtRuntime ?: HyMtJniRuntime(context.applicationContext, { hyMtModels(context).modelFile })
                .also { hyMtRuntime = it }
        }

    @Volatile
    private var paddleModels: PaddleModels? = null

    /** 보조 문자 인식 모델 파일 (#239). */
    fun paddleModels(context: Context): PaddleModels =
        paddleModels ?: synchronized(this) {
            paddleModels ?: PaddleModels(context.applicationContext).also { paddleModels = it }
        }
}
