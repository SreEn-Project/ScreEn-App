package com.example.translation_poc_app.bridge

import com.example.translation_poc_app.data.settings.AiTone
import com.example.translation_poc_app.data.settings.CaptureRange
import com.example.translation_poc_app.data.settings.ResultDisplay
import com.example.translation_poc_app.data.settings.Settings
import com.example.translation_poc_app.service.RunState
import com.example.translation_poc_app.translate.AiModelFailure
import com.example.translation_poc_app.translate.AiModelPhase
import com.example.translation_poc_app.translate.AiModelState

// 네이티브 모델 ↔ Pigeon 생성 타입 변환.

fun Settings.toPigeon() = AppSettings(
    targetLanguage = targetLanguage,
    captureMode = captureRange.toPigeon(),
    displayMode = resultDisplay.toPigeon(),
    onboardingCompleted = onboardingCompleted,
    quickLanguages = quickLanguages,
    autoTranslate = autoTranslate,
    autoShowDelayMs = autoShowDelayMs,
    hideAfterInteractionMs = hideAfterInteractionMs,
    wifiOnlyModelDownload = wifiOnlyModelDownload,
    buttonSizeDp = buttonSizeDp.toLong(),
    buttonOpacityPercent = buttonOpacityPercent.toLong(),
    hasFixedRegion = fixedRegion != null,
    aiTone = aiTone.toPigeon(),
    glossary = glossary.map { GlossaryEntry(it.source, it.target) },
    sourceLanguage = sourceLanguage,
    saveHistory = saveHistory,
    aiTranslation = aiTranslation,
)

fun AiTone.toPigeon() = when (this) {
    AiTone.STANDARD -> com.example.translation_poc_app.bridge.AiTone.STANDARD
    AiTone.FORMAL -> com.example.translation_poc_app.bridge.AiTone.FORMAL
    AiTone.INFORMAL -> com.example.translation_poc_app.bridge.AiTone.INFORMAL
}

fun com.example.translation_poc_app.bridge.AiTone.toNative() = when (this) {
    com.example.translation_poc_app.bridge.AiTone.STANDARD -> AiTone.STANDARD
    com.example.translation_poc_app.bridge.AiTone.FORMAL -> AiTone.FORMAL
    com.example.translation_poc_app.bridge.AiTone.INFORMAL -> AiTone.INFORMAL
}

fun com.example.translation_poc_app.data.history.TranslationRecord.toPigeon() = TranslationRecord(
    id = id,
    original = original,
    translated = translated,
    sourceLanguage = sourceLanguage,
    targetLanguage = targetLanguage,
    createdAtMs = createdAt,
)

fun CaptureRange.toPigeon() = when (this) {
    CaptureRange.FULL_SCREEN -> CaptureMode.FULL_SCREEN
    CaptureRange.DRAG_REGION -> CaptureMode.DRAG_REGION
    CaptureRange.FIXED_REGION -> CaptureMode.FIXED_REGION
}

fun CaptureMode.toNative() = when (this) {
    CaptureMode.FULL_SCREEN -> CaptureRange.FULL_SCREEN
    CaptureMode.DRAG_REGION -> CaptureRange.DRAG_REGION
    CaptureMode.FIXED_REGION -> CaptureRange.FIXED_REGION
}

fun ResultDisplay.toPigeon() = when (this) {
    ResultDisplay.LIST -> DisplayMode.LIST
    ResultDisplay.PARAGRAPH -> DisplayMode.PARAGRAPH
    ResultDisplay.OVERLAY -> DisplayMode.OVERLAY
}

fun DisplayMode.toNative() = when (this) {
    DisplayMode.LIST -> ResultDisplay.LIST
    DisplayMode.PARAGRAPH -> ResultDisplay.PARAGRAPH
    DisplayMode.OVERLAY -> ResultDisplay.OVERLAY
}

fun RunState.toPigeon() = when (this) {
    RunState.STOPPED -> ServiceState.STOPPED
    RunState.STARTING -> ServiceState.STARTING
    RunState.RUNNING -> ServiceState.RUNNING
    RunState.ERROR -> ServiceState.ERROR
}

fun com.example.translation_poc_app.data.vocabulary.WordbookRow.toPigeon() = Wordbook(
    id = id,
    name = name,
    wordCount = wordCount.toLong(),
    memorizedCount = memorizedCount.toLong(),
    correctCount = correctCount.toLong(),
    attemptCount = attemptCount.toLong(),
    createdAtMs = createdAt,
    color = color?.toLong(),
    icon = icon,
    language = language,
    lastStudiedAtMs = lastStudiedAt?.takeIf { it > 0 },
    builtInId = builtInId,
)

fun com.example.translation_poc_app.data.vocabulary.WordMeaningEntity.toPigeon() = WordMeaning(
    id = id,
    meaning = meaning,
    contextMeaning = contextMeaning,
    sentence = sentence,
    sourceApp = sourceApp,
)

fun com.example.translation_poc_app.data.vocabulary.WordbookWordEntity.toPigeon() = WordbookProgress(
    wordbookId = wordbookId,
    memorized = memorized,
    correctCount = correctCount.toLong(),
    attemptCount = attemptCount.toLong(),
)

/** 단어 + 모든 뜻. 대표 뜻(첫 뜻)은 기존 필드에도 담는다. 진도는 [WordWithMeanings.row]의 단어장 기준. */
fun com.example.translation_poc_app.data.vocabulary.WordWithMeanings.toPigeon(): VocabWord {
    val primary = meanings.firstOrNull()
    return VocabWord(
        id = row.id,
        wordbookId = row.wordbookId,
        word = row.word,
        meaning = primary?.meaning.orEmpty(),
        pronunciation = row.pronunciation,
        partOfSpeech = row.partOfSpeech,
        contextMeaning = primary?.contextMeaning,
        sentence = primary?.sentence,
        sourceApp = primary?.sourceApp,
        sourceLanguage = row.sourceLanguage,
        targetLanguage = row.targetLanguage,
        memorized = row.memorized,
        createdAtMs = row.createdAt,
        correctCount = row.correctCount.toLong(),
        attemptCount = row.attemptCount.toLong(),
        meanings = meanings.map { it.toPigeon() },
    )
}

fun VocabSort.toNative() = when (this) {
    VocabSort.NEWEST -> com.example.translation_poc_app.data.vocabulary.WordSort.NEWEST
    VocabSort.OLDEST -> com.example.translation_poc_app.data.vocabulary.WordSort.OLDEST
    VocabSort.ALPHABETICAL -> com.example.translation_poc_app.data.vocabulary.WordSort.ALPHABETICAL
}

fun com.example.translation_poc_app.data.vocabulary.WrongWordRow.toPigeon() = WrongWord(
    id = id,
    word = word,
    pronunciation = pronunciation,
    meaning = meaning,
    wrongCount = wrongCount.toLong(),
    lastWrongAtMs = lastWrongAt,
)

fun com.example.translation_poc_app.data.study.StudyGoalEntity.toPigeon() = StudyGoal(
    id = id,
    kind = kind,
    title = title,
    target = target.toLong(),
    enabled = enabled,
    date = date,
)

fun com.example.translation_poc_app.data.study.StudyDaySummary.toPigeon() = StudyDay(
    date = date,
    seconds = seconds,
    sessions = sessions.toLong(),
    memorized = memorized.toLong(),
)

fun AiModelState.toPigeon(supported: Boolean, configured: Boolean, installedVersion: String?) = AiModelStatus(
    phase = when (phase) {
        AiModelPhase.NOT_INSTALLED -> com.example.translation_poc_app.bridge.AiModelPhase.NOT_INSTALLED
        AiModelPhase.DOWNLOADING -> com.example.translation_poc_app.bridge.AiModelPhase.DOWNLOADING
        AiModelPhase.INSTALLED -> com.example.translation_poc_app.bridge.AiModelPhase.INSTALLED
        AiModelPhase.FAILED -> com.example.translation_poc_app.bridge.AiModelPhase.FAILED
    },
    downloadedBytes = downloadedBytes,
    totalBytes = totalBytes,
    failure = when (failure) {
        AiModelFailure.NONE -> com.example.translation_poc_app.bridge.AiModelFailure.NONE
        AiModelFailure.NETWORK -> com.example.translation_poc_app.bridge.AiModelFailure.NETWORK
        AiModelFailure.NOT_ENOUGH_SPACE -> com.example.translation_poc_app.bridge.AiModelFailure.NOT_ENOUGH_SPACE
        AiModelFailure.WIFI_REQUIRED -> com.example.translation_poc_app.bridge.AiModelFailure.WIFI_REQUIRED
        AiModelFailure.UNKNOWN -> com.example.translation_poc_app.bridge.AiModelFailure.UNKNOWN
    },
    supported = supported,
    configured = configured,
    installedVersion = installedVersion,
)
