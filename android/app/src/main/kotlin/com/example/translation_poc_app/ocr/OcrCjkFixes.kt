package com.example.translation_poc_app.ocr

/**
 * 한중일 인식 오류 중 모양이 닮은 글자끼리 자주 바뀌는 것을 고친다 (#256 · #258). 확실한 꼴만 고친다:
 * 가타카나 사이의 한자 一 → 장음 ー, 한자 사이의 ー → 一, 자주 틀리는 낱말 몇 개. Android 의존 없음.
 */
object OcrCjkFixes {

    /** 가타카나 바로 뒤의 한자 一은 장음 기호 ー가 잘못 읽힌 것이다 (バッテリ一 → バッテリー). */
    private val LONG_MARK_AFTER_KATAKANA = Regex("(?<=[\\u30A1-\\u30FA])一")

    /** 히라가나 · 한자 뒤에서 한자 앞에 온 ー는 숫자 一이 잘못 읽힌 것이다 (三十ー → 三十一). */
    private val ONE_BETWEEN_KANJI = Regex("(?<=[\\u3041-\\u3096\\u4E00-\\u9FFF])ー(?=[\\u4E00-\\u9FFF])|(?<=[\\u4E00-\\u9FFF])ー\$")

    /** 히라가나 사이에 낀 가타카나 ヘ · ベ · ペ는 모양이 같은 히라가나 へ · べ · ぺ가 잘못 읽힌 것이다 (すベて → すべて, #258). */
    private val KATAKANA_HE = Regex("(?<=[\\u3041-\\u3096])([ヘベペ])(?=[\\u3041-\\u3096])")

    private fun hiraganaOf(c: Char) = when (c) { 'ヘ' -> 'へ'; 'ベ' -> 'べ'; else -> 'ぺ' }

    /** 한자 줄 안에서 모양이 닮아 자주 바뀌는 낱말. 왼쪽이 오인식, 오른쪽이 바른 꼴. */
    private val WORDS = listOf(
        "検素" to "検索", "搜素" to "搜索", "接改" to "接收", "己保存" to "已保存", "己经" to "已经",
        "入カ" to "入力", "出カ" to "出力", "バスワード" to "パスワード", "ハスワード" to "パスワード",
    )

    fun fix(line: String): String {
        if (line.none { it.code >= 0x3040 }) return line
        var text = line
        if ('一' in text) text = LONG_MARK_AFTER_KATAKANA.replace(text, "ー")
        if ('ー' in text) text = ONE_BETWEEN_KANJI.replace(text, "一")
        if (text.any { it == 'ヘ' || it == 'ベ' || it == 'ペ' }) text = KATAKANA_HE.replace(text) { hiraganaOf(it.value[0]).toString() }
        for ((wrong, right) in WORDS) if (wrong in text) text = text.replace(wrong, right)
        return text
    }
}
