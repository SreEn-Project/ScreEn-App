package com.example.translation_poc_app.data.settings

/** 캡처 범위 (NA-06). */
enum class CaptureRange { FULL_SCREEN, DRAG_REGION, FIXED_REGION }

/** 결과 표시 방식 (FL-07). PARAGRAPH = 블록 · 문장으로 나누지 않고 번역문을 한 문단으로 잇는다. */
enum class ResultDisplay { LIST, PARAGRAPH, OVERLAY }

/**
 * 자동 번역을 쓸 수 있는 설정인가: 원문 위에 덮기에서만 (목록 · 문단 시트는 화면을 가려 계속 다시 뜬다, D-092),
 * 드래그 영역은 번역마다 영역을 새로 고르므로 제외 (D-042).
 */
fun autoTranslateAllowed(range: CaptureRange, display: ResultDisplay): Boolean =
    display == ResultDisplay.OVERLAY && range != CaptureRange.DRAG_REGION

/** 앱 테마. 네이티브 화면(플로팅 버튼 · 오버레이 · 선택 번역 팝업)도 앱에서 고른 테마를 따른다. */
enum class ThemeChoice { SYSTEM, LIGHT, DARK }

/** AI 번역 말투 (FL-11). STANDARD = 지정하지 않음. */
enum class AiTone { STANDARD, FORMAL, INFORMAL }

/** AI 번역 용어집 한 줄 (FL-11): [source] 표현은 항상 [target]으로 옮긴다. */
data class GlossaryEntry(val source: String, val target: String)

/**
 * 네이티브 쪽 설정 모델 (NA-16).
 * 서비스 · 오버레이는 Pigeon 생성 타입 대신 이 모델을 쓴다. 변환은 bridge/Mappers.kt.
 */
data class Settings(
    val targetLanguage: String = DEFAULT_TARGET_LANGUAGE,
    val captureRange: CaptureRange = CaptureRange.FULL_SCREEN,
    val resultDisplay: ResultDisplay = ResultDisplay.LIST,
    val onboardingCompleted: Boolean = false,
    /** 고정 영역 모드가 번역할 영역 (NA-08). 아직 안 정했으면 null. 네이티브 전용 (Pigeon 없음). */
    val fixedRegion: NormalizedRegion? = null,
    /** 플로팅 버튼 "빠른 언어" 버블에 나오는 대상 언어 코드들. 앱 설정 화면(FL-04)에서 편집하며 Pigeon으로 주고받는다. */
    val quickLanguages: List<String> = DEFAULT_QUICK_LANGUAGES,
    /** 자동 번역 (#23): 번역한 뒤 화면이 바뀌면 알아서 다시 번역한다. 기본 꺼짐. */
    val autoTranslate: Boolean = false,
    /** 자동 번역이 새 번역을 보여 주는 시점 (ms): 조작이 끝난 뒤 이 시간 이후. 0 = 번역이 되는 대로 바로. */
    val autoShowDelayMs: Long = DEFAULT_AUTO_SHOW_DELAY_MS,
    /**
     * 사용자가 화면을 조작한 뒤 이전 번역(덮어쓰기)을 숨기기까지의 시간 (ms). 자동 번역과 무관하게 적용된다 (#35).
     * 0 = 바로, [HIDE_NEVER] = 숨기지 않고 새 번역이 뜰 때까지 둔다.
     */
    val hideAfterInteractionMs: Long = DEFAULT_HIDE_AFTER_INTERACTION_MS,
    /** 문자 인식 언어 ([SOURCE_LANGUAGE_AUTO] = 자동 판별). 플로팅 버튼 '빠른 언어' 버블에서 바꾼다. 네이티브 전용 (Pigeon 없음). */
    val sourceLanguage: String = SOURCE_LANGUAGE_AUTO,
    /** 언어 모델을 Wi-Fi에서만 받는다 (FL-05). 번역 중 자동으로 받을 때도 적용된다. */
    val wifiOnlyModelDownload: Boolean = true,
    /** 플로팅 버튼 원 지름 (dp, FL-07). 창은 여기에 그림자 여백을 더한 크기. */
    val buttonSizeDp: Int = DEFAULT_BUTTON_SIZE_DP,
    /** 플로팅 버튼 불투명도 (%, FL-07). */
    val buttonOpacityPercent: Int = DEFAULT_BUTTON_OPACITY_PERCENT,
    /** AI 번역 말투 (FL-11). */
    val aiTone: AiTone = AiTone.STANDARD,
    /** AI 번역 용어집 (FL-11). */
    val glossary: List<GlossaryEntry> = emptyList(),
    /** 번역 기록 저장 (NA-23). 끄면 새 기록을 남기지 않는다. */
    val saveHistory: Boolean = true,
    /** 온디바이스 번역 AI를 쓴다 (NA-27). 기본 꺼짐. */
    val aiTranslation: Boolean = false,
    /** 앱에서 고른 테마. 앱 기본은 라이트다 (D-071). */
    val theme: ThemeChoice = ThemeChoice.LIGHT,
) {
    companion object {
        const val DEFAULT_TARGET_LANGUAGE = "ko"
        const val SOURCE_LANGUAGE_AUTO = "auto"
        val DEFAULT_QUICK_LANGUAGES = listOf("ko", "en", "ja", "zh")
        const val DEFAULT_AUTO_SHOW_DELAY_MS = 0L
        const val DEFAULT_HIDE_AFTER_INTERACTION_MS = 0L
        const val HIDE_NEVER = -1L
        const val DEFAULT_BUTTON_SIZE_DP = 52
        const val DEFAULT_BUTTON_OPACITY_PERCENT = 100
        val BUTTON_SIZE_RANGE_DP = 40..72
        val BUTTON_OPACITY_RANGE_PERCENT = 30..100

        /** 설정 화면이 고르게 하는 값의 범위. 저장된 값이 벗어나면 이 안으로 맞춘다. */
        val AUTO_SHOW_DELAY_RANGE_MS = 0L..5_000L
        val HIDE_AFTER_INTERACTION_RANGE_MS = 0L..5_000L

        const val MAX_GLOSSARY_ENTRIES = 50
        const val MAX_GLOSSARY_TEXT_LENGTH = 60

        /** 용어집 정리: 앞뒤 공백을 걷고, 빈 칸 · 같은 원문(대소문자 무시) 중복을 빼고, 길이 · 개수를 제한한다. 앞의 항목이 이긴다. */
        fun normalizeGlossary(entries: List<GlossaryEntry>): List<GlossaryEntry> =
            entries
                .map {
                    GlossaryEntry(
                        it.source.trim().take(MAX_GLOSSARY_TEXT_LENGTH),
                        it.target.trim().take(MAX_GLOSSARY_TEXT_LENGTH),
                    )
                }
                .filter { it.source.isNotEmpty() && it.target.isNotEmpty() }
                .distinctBy { it.source.lowercase() }
                .take(MAX_GLOSSARY_ENTRIES)

        /** 숨김 시간: 음수는 "안 숨김", 나머지는 범위 안으로. */
        fun normalizeHideAfterInteraction(ms: Long): Long =
            if (ms < 0) HIDE_NEVER else ms.coerceIn(HIDE_AFTER_INTERACTION_RANGE_MS)
    }
}
