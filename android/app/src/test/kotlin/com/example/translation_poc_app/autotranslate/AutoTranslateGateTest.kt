package com.example.translation_poc_app.autotranslate

import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.mutablePreferencesOf
import androidx.datastore.preferences.core.stringPreferencesKey
import com.example.translation_poc_app.data.settings.AutoTranslateOffMigration
import com.example.translation_poc_app.data.settings.CaptureRange
import com.example.translation_poc_app.data.settings.ResultDisplay
import com.example.translation_poc_app.data.settings.autoTranslateAllowed
import kotlinx.coroutines.runBlocking
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class AutoTranslateGateTest {
    private val auto = booleanPreferencesKey("auto_translate")
    private val display = stringPreferencesKey("result_display")
    private val range = stringPreferencesKey("capture_range")

    @Test
    fun `자동 번역은 덮어쓰기 표시에서만, 드래그 영역은 제외`() {
        assertTrue(autoTranslateAllowed(CaptureRange.FULL_SCREEN, ResultDisplay.OVERLAY))
        assertTrue(autoTranslateAllowed(CaptureRange.FIXED_REGION, ResultDisplay.OVERLAY))
        assertFalse(autoTranslateAllowed(CaptureRange.DRAG_REGION, ResultDisplay.OVERLAY))
        assertFalse(autoTranslateAllowed(CaptureRange.FULL_SCREEN, ResultDisplay.LIST))
        assertFalse(autoTranslateAllowed(CaptureRange.FULL_SCREEN, ResultDisplay.PARAGRAPH))
    }

    @Test
    fun `목록 시트나 단어 선택 중에는 화면을 지켜보지 않는다`() {
        assertTrue(autoWatchAllowed(autoTranslate = true, powerSave = false, wordMode = false, listSheetShown = false))
        assertFalse(autoWatchAllowed(autoTranslate = true, powerSave = false, wordMode = false, listSheetShown = true))
        assertFalse(autoWatchAllowed(autoTranslate = true, powerSave = false, wordMode = true, listSheetShown = false))
        assertFalse(autoWatchAllowed(autoTranslate = true, powerSave = true, wordMode = false, listSheetShown = false))
        assertFalse(autoWatchAllowed(autoTranslate = false, powerSave = false, wordMode = false, listSheetShown = false))
    }

    @Test
    fun `덮어쓰기가 아닌 설정에 켜져 있던 자동 번역은 꺼서 저장한다`() = runBlocking {
        val saved = mutablePreferencesOf(auto to true, display to "LIST")
        assertTrue(AutoTranslateOffMigration.shouldMigrate(saved))
        val migrated = AutoTranslateOffMigration.migrate(saved)
        assertEquals(false, migrated[auto])
        assertEquals("LIST", migrated[display])
        // 표시를 저장한 적이 없으면 기본(목록)이라 끈다.
        assertTrue(AutoTranslateOffMigration.shouldMigrate(mutablePreferencesOf(auto to true)))
    }

    @Test
    fun `쓸 수 있는 설정이나 꺼진 설정은 그대로 둔다`() = runBlocking {
        assertFalse(AutoTranslateOffMigration.shouldMigrate(mutablePreferencesOf(auto to true, display to "OVERLAY")))
        assertTrue(
            AutoTranslateOffMigration.shouldMigrate(
                mutablePreferencesOf(auto to true, display to "OVERLAY", range to "DRAG_REGION"),
            ),
        )
        assertFalse(AutoTranslateOffMigration.shouldMigrate(mutablePreferencesOf(auto to false, display to "LIST")))
    }
}
