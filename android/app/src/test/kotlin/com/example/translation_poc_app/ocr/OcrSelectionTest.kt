package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

// 좌표(Rect)는 Android 클래스라 JVM 테스트에서는 null로 둔다.
private fun line(text: String, confidence: Float = 1f) = OcrLine(text, null, confidence)

private fun block(vararg lines: OcrLine) =
    OcrBlock(lines.joinToString("\n") { it.text }, null, lines.toList(), "und")

class OcrSelectionTest {

    @Test
    fun `자동이면 한중일 인식기를 함께 쓴다`() {
        assertEquals(
            setOf(Script.KOREAN, Script.JAPANESE, Script.CHINESE),
            OcrSelection.scriptsFor(null),
        )
        assertEquals(OcrSelection.scriptsFor(null), OcrSelection.scriptsFor("auto"))
    }

    @Test
    fun `원문 언어에 맞는 인식기 하나만 쓴다`() {
        assertEquals(setOf(Script.KOREAN), OcrSelection.scriptsFor("ko"))
        assertEquals(setOf(Script.CHINESE), OcrSelection.scriptsFor("zh-TW"))
        assertEquals(setOf(Script.DEVANAGARI), OcrSelection.scriptsFor("hi"))
        assertEquals(setOf(Script.LATIN), OcrSelection.scriptsFor("fr"))
    }

    @Test
    fun `신뢰도 낮은 줄은 빼고 블록 글자를 다시 만든다`() {
        val filtered = OcrSelection.filterLowConfidence(
            listOf(block(line("Hello", 0.9f), line("@#%", 0.2f), line("World", 0.8f))),
        )

        assertEquals(1, filtered.size)
        assertEquals("Hello\nWorld", filtered[0].text)
        assertEquals(2, filtered[0].lines.size)
    }

    @Test
    fun `남는 줄이 없는 블록은 버린다`() {
        val filtered = OcrSelection.filterLowConfidence(
            listOf(block(line("~~", 0.1f)), block(line("   ", 0.9f))),
        )

        assertTrue(filtered.isEmpty())
    }

    @Test
    fun `글자를 많이, 확실하게 읽은 결과를 고른다`() {
        val korean = OcrResult(Script.KOREAN, listOf(block(line("안녕하세요 반갑습니다", 0.9f))))
        val japanese = OcrResult(Script.JAPANESE, listOf(block(line("아녕", 0.4f))))
        val chinese = OcrResult(Script.CHINESE, emptyList())

        assertEquals(Script.KOREAN, OcrSelection.pickBest(listOf(japanese, korean, chinese))?.script)
    }

    @Test
    fun `결과가 없으면 null`() {
        assertNull(OcrSelection.pickBest(emptyList()))
    }

    @Test
    fun `긴 줄은 낮은 신뢰도도 남기고 짧은 줄은 엄격하게 거른다`() {
        val filtered = OcrSelection.filterLowConfidence(
            listOf(block(line("Settings page", 0.35f), line("ab", 0.35f))),
        )
        assertEquals(listOf("Settings page"), filtered.single().lines.map { it.text })
    }

    @Test
    fun `기호 숫자투성이 줄은 더 높은 신뢰도를 요구한다`() {
        val filtered = OcrSelection.filterLowConfidence(
            listOf(block(line("9 | 5 ~ 1 / 0", 0.6f), line("9 | 5 ~ 1 / 0", 0.9f), line("Hello world", 0.6f))),
        )
        assertEquals(listOf("9 | 5 ~ 1 / 0", "Hello world"), filtered.single().lines.map { it.text })
        assertTrue(OcrSelection.isSymbolic("9|5~1"))
        assertTrue(!OcrSelection.isSymbolic("Hello 9"))
        assertTrue(!OcrSelection.isSymbolic("안녕"))
    }

    private fun read(vararg lines: Pair<String, Float>) = lines.map { (text, confidence) -> block(line(text, confidence)) }

    @Test
    fun `두 글자 한자 이름표는 조금 낮은 신뢰도까지 남긴다`() {
        val kept = OcrSelection.filterLowConfidence(read("刷新" to 0.49f, "嘉義" to 0.44f, "对公" to 0.4f, "ab" to 0.49f))

        assertEquals(listOf("刷新", "嘉義"), kept.map { it.text })
    }

    @Test
    fun `중국어는 평균 신뢰도가 낮아도 한자를 고르게 읽었으면 믿는다`() {
        val read = read("设置已经保存到您的账户中" to 0.62f, "搜索结果会显示在下面" to 0.58f, "隐私" to 0.4f)

        assertTrue(OcrSelection.isTrusted(read, Script.CHINESE))
        // 일본어 인식기는 같은 한자를 비슷한 신뢰도로 틀리게 읽는다. 가나가 없으면 믿지 않는다.
        assertFalse(OcrSelection.isTrusted(read, Script.JAPANESE))
    }

    @Test
    fun `일본어 화면을 중국어 인식기가 한자만 골라 읽은 결과는 믿지 않는다`() {
        val read = read("通知設定変更画面表示" to 0.7f, "言語と入力の設定を開く" to 0.6f)

        assertFalse(OcrSelection.isTrusted(read, Script.CHINESE))
        assertTrue(OcrSelection.isTrusted(read, Script.JAPANESE))
    }

    @Test
    fun `억지로 읽은 줄이 많으면 믿지 않는다`() {
        val read = read("설정을 저장했습니다 확인하세요" to 0.7f, "니리TRt다지데레니" to 0.1f)

        assertFalse(OcrSelection.isTrusted(read, Script.KOREAN))
    }

    @Test
    fun `데바나가리 인식기는 제 문자를 읽었을 때만 믿는다`() {
        assertTrue(OcrSelection.isTrusted(read("बैटरी सेटिंग बदलें और सहेजें" to 0.8f), Script.DEVANAGARI))
        assertFalse(OcrSelection.isTrusted(read("Battery settings and storage" to 0.9f), Script.DEVANAGARI))
    }

    @Test
    fun `평균이 낮은 중국어는 믿어도 거기서 끝내지 않는다`() {
        // 중국어 인식기는 한국어 · 일본어 줄을 흔적 없이 빠뜨린다. 이 결과만으로는 빠진 줄이 있는지 알 수 없다.
        val read = read("设置已经保存到您的账户中" to 0.62f, "搜索结果会显示在下面" to 0.58f)

        assertTrue(OcrSelection.isTrusted(read, Script.CHINESE))
        assertFalse(OcrSelection.canStop(read, Script.CHINESE))
        assertTrue(OcrSelection.canStop(read("설정을 저장했습니다 확인하세요" to 0.9f), Script.KOREAN))
    }

    @Test
    fun `첫 읽기가 아주 느린 화면은 확실하게 읽었으면 확인하지 않는다`() {
        val sure = read("Artemis crew returns safely to Earth" to 0.86f)
        val slow = OcrSelection.SLOW_FIRST_READ_MS + 1
        // 동영상이 도는 화면(첫 읽기 6.1초)에서는 확인에 36초가 걸렸다
        assertFalse(OcrSelection.shouldConfirm(sure, Script.KOREAN, 6_100, fullRead = true))
        // 글이 많은 정지 화면(4.3초)은 전처럼 확인한다
        assertTrue(OcrSelection.shouldConfirm(sure, Script.KOREAN, 4_300, fullRead = true))
        // 느려도 확실하지 않으면 확인한다
        assertTrue(OcrSelection.shouldConfirm(read("设置已经保存到您的账户中" to 0.62f), Script.CHINESE, slow, fullRead = true))
        assertTrue(OcrSelection.shouldConfirm(read("बैटरी सेटिंग बदलें और सहेजें" to 0.95f), Script.DEVANAGARI, slow, fullRead = true))
        // 바뀐 곳만 읽을 때는 시간과 상관없이 확실하면 끝낸다
        assertFalse(OcrSelection.shouldConfirm(sure, Script.KOREAN, 500, fullRead = false))
    }

    @Test
    fun `데바나가리로 먼저 읽은 화면은 언제나 나머지로 확인한다`() {
        assertFalse(OcrSelection.canStop(read("बैटरी सेटिंग बदलें और सहेजें" to 0.95f), Script.DEVANAGARI))
        assertFalse(OcrSelection.canStop(read("Battery settings and storage" to 0.95f), Script.DEVANAGARI))
    }

    @Test
    fun `믿기 어려운 데바나가리 결과에서는 제대로 읽은 힌디어 줄만 남긴다`() {
        val read = read("आपकी सेटिंग सहेजी गई" to 0.84f, "Battery settings" to 0.9f, "है 7 20194=" to 0.57f, "24 4401" to 0.2f)

        assertEquals(listOf("आपकी सेटिंग सहेजी गई"), OcrSelection.indicLines(read).map { it.text })
    }

    @Test
    fun `베트남어처럼 신뢰도가 낮은 로마자 화면은 나머지도 읽는다`() {
        // 로마자만 읽혔어도 같은 화면의 일본어 줄은 흔적 없이 빠졌을 수 있다.
        assertFalse(OcrSelection.canStop(read("Tiếng Việt có nhiều dấu" to 0.76f), Script.KOREAN))
    }

    @Test
    fun `한중일 인식기가 모두 못 읽은 화면에서만 데바나가리를 돌린다`() {
        val garbage = read("localhost:8765" to 0.8f, "레니하디건마니레니하디건마" to 0.15f)

        assertTrue(OcrSelection.needsDevanagari(listOf(garbage, garbage)))
        assertFalse(OcrSelection.needsDevanagari(listOf(garbage, read("設定を保存しましたので確認" to 0.8f))))
        // 빈 화면(인식기 깨우기)에서는 돌리지 않는다.
        assertFalse(OcrSelection.needsDevanagari(listOf(emptyList(), emptyList())))
    }
}
