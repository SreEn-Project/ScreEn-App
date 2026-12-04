package com.example.translation_poc_app.autotranslate

/**
 * 자동 번역이 화면을 지켜봐도 되는가. [autoTranslate]는 설정에서 이미 덮어쓰기 표시일 때만 켜진다.
 * 단어 선택([wordMode])이나 목록 시트가 떠 있는([listSheetShown]) 동안에는 보지 않는다: 읽는 중에 다시 번역돼 시트가 바뀐다 (D-092).
 */
fun autoWatchAllowed(autoTranslate: Boolean, powerSave: Boolean, wordMode: Boolean, listSheetShown: Boolean): Boolean =
    autoTranslate && !powerSave && !wordMode && !listSheetShown
