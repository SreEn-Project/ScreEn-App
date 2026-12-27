package com.example.translation_poc_app.bridge

import kotlinx.coroutines.withContext
import kotlinx.coroutines.Dispatchers
import java.io.File
import java.util.Locale
import android.content.Context
import android.speech.tts.TextToSpeech
import com.example.translation_poc_app.data.history.HistoryRepository
import com.example.translation_poc_app.translate.HyMtModelManager
import com.example.translation_poc_app.data.settings.ThemeChoice
import com.example.translation_poc_app.data.settings.GlossaryEntry as NativeGlossaryEntry
import com.example.translation_poc_app.data.settings.SettingsRepository
import com.example.translation_poc_app.data.study.StudyRepository
import com.example.translation_poc_app.data.vocabulary.BuiltInDownloadOutcome
import com.example.translation_poc_app.data.vocabulary.BuiltInWordbookSource
import com.example.translation_poc_app.data.vocabulary.BuiltInWordbooks
import com.example.translation_poc_app.data.vocabulary.VocabularyRepository
import com.example.translation_poc_app.data.vocabulary.WordDraft
import com.example.translation_poc_app.data.vocabulary.WordSort
import com.example.translation_poc_app.service.CaptureConsentActivity
import com.example.translation_poc_app.service.RunState
import com.example.translation_poc_app.service.TranslatorService
import com.example.translation_poc_app.service.TranslatorServiceState
import com.example.translation_poc_app.translate.LanguageModelManager

/** Flutter → 네이티브 설정 호출 (NA-01, NA-16). */
class SettingsHostApiImpl(
    private val repository: SettingsRepository,
    private val cacheDir: File,
) : SettingsHostApi {
    override suspend fun getSettings(): AppSettings = repository.current().toPigeon()

    override suspend fun setTargetLanguage(languageCode: String) =
        repository.setTargetLanguage(languageCode)

    override suspend fun setCaptureMode(mode: CaptureMode) = repository.setCaptureRange(mode.toNative())

    override suspend fun setDisplayMode(mode: DisplayMode) = repository.setResultDisplay(mode.toNative())

    override suspend fun setQuickLanguages(languageCodes: List<String>) =
        repository.setQuickLanguages(languageCodes)

    override suspend fun setAutoTranslate(enabled: Boolean) = repository.setAutoTranslate(enabled)

    override suspend fun setAutoShowDelayMs(ms: Long) = repository.setAutoShowDelayMs(ms)

    override suspend fun setHideAfterInteractionMs(ms: Long) = repository.setHideAfterInteractionMs(ms)

    override suspend fun setWifiOnlyModelDownload(enabled: Boolean) =
        repository.setWifiOnlyModelDownload(enabled)

    override suspend fun setButtonSizeDp(dp: Long) = repository.setButtonSizeDp(dp.toInt())

    override suspend fun setButtonOpacityPercent(percent: Long) = repository.setButtonOpacityPercent(percent.toInt())

    override suspend fun resetFixedRegion() = repository.clearFixedRegion()

    override suspend fun setOnboardingCompleted(completed: Boolean) =
        repository.setOnboardingCompleted(completed)

    override suspend fun setAiTone(tone: com.example.translation_poc_app.bridge.AiTone) =
        repository.setAiTone(tone.toNative())

    override suspend fun setSourceLanguage(languageCode: String) = repository.setSourceLanguage(languageCode)

    override suspend fun setSaveHistory(enabled: Boolean) = repository.setSaveHistory(enabled)

    override suspend fun setAiTranslation(enabled: Boolean) = repository.setAiTranslation(enabled)

    override suspend fun setTheme(theme: ThemeSetting) = repository.setTheme(
        when (theme) {
            ThemeSetting.SYSTEM -> ThemeChoice.SYSTEM
            ThemeSetting.LIGHT -> ThemeChoice.LIGHT
            ThemeSetting.DARK -> ThemeChoice.DARK
        },
    )

    override suspend fun getCacheBytes(): Long = withContext(Dispatchers.IO) {
        cacheDir.walkBottomUp().filter { it.isFile }.sumOf { it.length() }
    }

    override suspend fun clearCache() = withContext(Dispatchers.IO) {
        cacheDir.listFiles()?.forEach { it.deleteRecursively() }
        Unit
    }

    override suspend fun setGlossary(entries: List<GlossaryEntry>) =
        repository.setGlossary(entries.map { NativeGlossaryEntry(it.source, it.target) })
}

/** 언어 모델 조회 · 받기 · 삭제 (FL-05). 실패는 예외로 던져 Flutter에 오류로 전해진다. */
class ModelHostApiImpl(private val models: LanguageModelManager = LanguageModelManager()) : ModelHostApi {
    override suspend fun getDownloadedLanguages(): List<String> = models.downloaded().sorted()

    override suspend fun downloadLanguage(languageCode: String, wifiOnly: Boolean) =
        models.download(languageCode, wifiOnly)

    override suspend fun deleteLanguage(languageCode: String) = models.delete(languageCode)
}

/** 온디바이스 번역 AI 모델 받기 · 삭제 (NA-27). */
class AiModelHostApiImpl(private val models: HyMtModelManager) : AiModelHostApi {
    override suspend fun getStatus(): AiModelStatus = models.status().toPigeon(models.supported, models.configured, models.installedVersion())

    override suspend fun getDownloadInfo(): AiModelDownloadInfo = withContext(Dispatchers.IO) {
        val i = models.downloadInfo()
        AiModelDownloadInfo(i.version, i.sizeBytes, i.wifiConnected, i.freeBytes, i.installedVersion)
    }

    override suspend fun startDownload(wifiOnly: Boolean) = models.start(wifiOnly)

    override suspend fun cancelDownload() = models.cancel()

    override suspend fun deleteModel() = models.delete()
}

/** 번역 기록 조회 · 삭제 (FL-13). */
class HistoryHostApiImpl(private val repository: HistoryRepository) : HistoryHostApi {
    override suspend fun getHistory(query: String, sinceMs: Long, limit: Long): List<TranslationRecord> =
        repository.search(query, sinceMs, limit.toInt()).map { it.toPigeon() }

    override suspend fun deleteHistory(id: Long) = repository.delete(id)

    override suspend fun clearHistory() = repository.clear()
}

/** 기본 제공 단어장 목록 · 받기 (AD-24). */
class BuiltInWordbookHostApiImpl(private val books: BuiltInWordbooks) : BuiltInWordbookHostApi {
    override fun getBuiltInWordbooks(): List<BuiltInWordbook> = BuiltInWordbookSource.entries.map {
        BuiltInWordbook(
            id = it.id,
            language = it.language,
            wordCount = it.wordCount.toLong(),
            sizeBytes = it.sizeBytes.toLong(),
        )
    }

    override suspend fun downloadBuiltInWordbook(id: String, name: String): BuiltInDownloadResult =
        when (books.download(id, name)) {
            BuiltInDownloadOutcome.DONE -> BuiltInDownloadResult.DONE
            BuiltInDownloadOutcome.NETWORK -> BuiltInDownloadResult.NETWORK
            BuiltInDownloadOutcome.FAILED -> BuiltInDownloadResult.FAILED
        }
}

/** 단어장 · 단어 관리 (AD-04 ~ AD-06)와 앱에서 단어 저장. 오버레이는 저장소를 직접 부른다. */
class VocabularyHostApiImpl(private val repository: VocabularyRepository) : VocabularyHostApi {
    override suspend fun getWordbooks(): List<Wordbook> = repository.wordbooks().map { it.toPigeon() }

    override suspend fun createWordbook(name: String): Wordbook? =
        repository.createWordbook(name)?.let { created ->
            repository.wordbooks().first { it.id == created.id }.toPigeon()
        }

    override suspend fun renameWordbook(id: Long, name: String): Boolean = repository.renameWordbook(id, name)

    override suspend fun deleteWordbook(id: Long) = repository.deleteWordbook(id)

    override suspend fun getWords(wordbookId: Long, query: String, sort: VocabSort): List<VocabWord> =
        repository.words(wordbookId, query, sort.toNative()).map { it.toPigeon() }

    override suspend fun getWord(id: Long): VocabWord? = repository.word(id)?.toPigeon()

    override suspend fun getWordProgress(id: Long): List<WordbookProgress> =
        repository.progressOf(id).map { it.toPigeon() }

    override suspend fun findSameWord(word: String, sourceLanguage: String, targetLanguage: String): VocabWord? =
        repository.findSame(word, sourceLanguage, targetLanguage)?.toPigeon()

    override suspend fun getWordWordbookIds(id: Long): List<Long> = repository.wordbookIdsOf(id)

    override suspend fun moveWord(id: Long, fromWordbookId: Long, toWordbookId: Long) =
        repository.moveWord(id, fromWordbookId, toWordbookId)

    override suspend fun addWordToWordbook(id: Long, wordbookId: Long): Boolean =
        repository.addToWordbook(id, wordbookId)

    override suspend fun removeWordFromWordbook(id: Long, wordbookId: Long) =
        repository.removeFromWordbook(id, wordbookId)

    override suspend fun deleteWord(id: Long) = repository.deleteWord(id)

    override suspend fun setMemorized(wordbookId: Long, id: Long, memorized: Boolean) =
        repository.setMemorized(wordbookId, id, memorized)

    override suspend fun recordAnswers(answers: List<WordAnswer>) =
        repository.recordAnswers(
            answers.map {
                com.example.translation_poc_app.data.vocabulary.WordAnswerEntry(it.wordbookId, it.wordId, it.correct)
            },
        )

    override suspend fun saveWord(wordbookId: Long, input: VocabWordInput): Long? =
        repository.saveWord(
            wordbookId,
            WordDraft(
                word = input.word,
                meaning = input.meaning,
                pronunciation = input.pronunciation,
                partOfSpeech = input.partOfSpeech,
                contextMeaning = input.contextMeaning,
                sentence = input.sentence,
                sourceLanguage = input.sourceLanguage,
                targetLanguage = input.targetLanguage,
            ),
        )

    override suspend fun updateWord(id: Long, input: VocabWordInput): Boolean =
        repository.updateWord(
            id,
            WordDraft(
                word = input.word,
                meaning = input.meaning,
                pronunciation = input.pronunciation,
                partOfSpeech = input.partOfSpeech,
                contextMeaning = input.contextMeaning,
                sentence = input.sentence,
                sourceLanguage = input.sourceLanguage,
                targetLanguage = input.targetLanguage,
            ),
        )

    private fun VocabWordInput.toDraft() = WordDraft(
        word = word,
        meaning = meaning,
        pronunciation = pronunciation,
        partOfSpeech = partOfSpeech,
        contextMeaning = contextMeaning,
        sentence = sentence,
        sourceLanguage = sourceLanguage,
        targetLanguage = targetLanguage,
    )

    override suspend fun addWordMeaning(id: Long, input: VocabWordInput): Boolean =
        repository.addMeaning(id, input.toDraft())

    override suspend fun updateWordMeaning(meaningId: Long, input: VocabWordInput): Boolean =
        repository.updateMeaning(meaningId, input.toDraft())

    override suspend fun deleteWordMeaning(meaningId: Long): Boolean = repository.deleteMeaning(meaningId)

    override suspend fun updateWordbookStyle(id: Long, color: Long?, icon: String?, language: String?) =
        repository.updateWordbookStyle(id, color?.toInt(), icon, language)

    override suspend fun getRecentWrongWords(limit: Long): List<WrongWord> =
        repository.recentWrongWords(limit.toInt()).map { it.toPigeon() }
}

/** 서비스 상태 조회 · 시작 · 중지 (NA-01, NA-02). */
/** 발음 듣기. 음성 합성은 처음 쓸 때 준비하고, 준비되기 전 요청은 마지막 것만 기억해 뒀다가 읽는다. */
class SpeechHostApiImpl(private val context: Context) : SpeechHostApi {
    private var engine: TextToSpeech? = null
    private var ready = false
    private var pending: Pair<String, String>? = null

    override fun speak(text: String, languageTag: String) {
        pending = text to languageTag
        if (engine == null) {
            engine = TextToSpeech(context) { status ->
                ready = status == TextToSpeech.SUCCESS
                if (ready) {
                    flush()
                } else {
                    shutdown()
                }
            }
        } else if (ready) {
            flush()
        }
    }

    private fun flush() {
        val (text, tag) = pending ?: return
        val tts = engine ?: return
        pending = null
        val locale = Locale.forLanguageTag(tag)
        if (tts.isLanguageAvailable(locale) >= TextToSpeech.LANG_AVAILABLE) tts.language = locale
        tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "word")
    }

    fun shutdown() {
        engine?.shutdown()
        engine = null
        ready = false
    }
}

class ServiceHostApiImpl(private val context: Context) : ServiceHostApi {
    override fun getServiceState(): ServiceState = TranslatorServiceState.state.value.toPigeon()

    override fun startService() {
        if (TranslatorServiceState.state.value == RunState.RUNNING) return
        // STARTING이어도 다시 띄운다: 동의 창을 두고 다른 앱으로 간 경우 되찾는 길.
        CaptureConsentActivity.launch(context)
    }

    override fun stopService() {
        TranslatorService.stop(context)
    }
}

class StudyHostApiImpl(private val repository: StudyRepository) : StudyHostApi {
    override suspend fun getGoals(date: String): List<StudyGoal> = repository.goalsOn(date).map { it.toPigeon() }

    override suspend fun getDailyGoals(): List<StudyGoal> = repository.currentDailyGoals().map { it.toPigeon() }

    override suspend fun getDayGoalDates(from: String, to: String): List<String> = repository.dayGoalDates(from, to)

    override suspend fun getCheckedGoalIds(date: String): List<Long> = repository.checkedOn(date)

    override suspend fun getStudyDays(from: String, to: String): List<StudyDay> =
        repository.days(from, to).map { it.toPigeon() }

    override suspend fun setAutoGoal(kind: String, target: Long, enabled: Boolean) =
        repository.setAutoGoal(kind, target.toInt(), enabled)

    override suspend fun addCustomGoal(title: String, date: String?): Long = repository.addCustomGoal(title, date)

    override suspend fun removeGoal(id: Long) = repository.removeGoal(id)

    override suspend fun setGoalChecked(goalId: Long, date: String, checked: Boolean) =
        repository.setChecked(goalId, date, checked)

    override suspend fun addStudyTime(seconds: Long) = repository.addStudyTime(seconds)

    override suspend fun addStudySession() = repository.addSession()
}
