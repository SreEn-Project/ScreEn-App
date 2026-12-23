package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertSame
import org.junit.Assert.assertTrue
import org.junit.Test

class OcrSpellingTest {

    private fun block(vararg lines: String) = OcrBlock(lines.joinToString("\n"), null, lines.map { OcrLine(it, null, 0.8f) }, "en")

    private fun fix(vararg lines: String) = OcrSpelling.process(listOf(block(*lines))).single().lines.map { it.text }

    @Test
    fun `영어 문장 속 틀린 낱말을 고친다`() {
        assertEquals(listOf("I think little Billy filled the bottle himself."), fix("I think little Billy flled the bottle himseif."))
        assertEquals(listOf("The committee will announce its decision."), fix("The comnmittee will announce its docision."))
        assertEquals(listOf("Please open the menu"), fix("Piease open the menu"))
    }

    @Test
    fun `맞는 글 · 활용형 · 붙인 말은 그대로다`() {
        val right = block("The username and password settings were unlocked by the constructor.")
        assertSame(right, OcrSpelling.process(listOf(right)).single())
        for (w in listOf("settings", "username", "stopped", "resizing", "separator", "modal")) assertTrue(w, OcrSpelling.isKnown(w))
    }

    @Test
    fun `문장 가운데 이름 · 약어 · 주소 · 코드는 건드리지 않는다`() {
        for (line in listOf("I met Biily at the park with his dog", "Send it to mall@examp1e.com for the team", "Open the exampie.com page on your phone", "Set the foider_name in the file", "The BIOCK is in the park")) {
            assertEquals(listOf(line), fix(line))
        }
    }

    @Test
    fun `다른 언어 글은 고치지 않는다`() {
        for (line in listOf("La configuracion de la cuenta no se ha guardado", "Die Einstellungen wurden in der Datei gespeichert", "설정을 저장했습니다 flled")) {
            assertEquals(listOf(line), fix(line))
        }
        assertFalse(OcrSpelling.isEnglish("Las notas de la semana en la oficina"))
    }

    @Test
    fun `단어 표는 화면 전체가 영어일 때만 고친다`() {
        assertEquals(listOf("biock"), fix("biock"))
        val table = listOf("journey", "yellow", "million", "bubble", "govern", "corner", "modern", "turning", "glory", "biock").map { block(it) }
        assertEquals("block", OcrSpelling.process(table).last().text)
    }

    @Test
    fun `둘로 갈라진 낱말을 붙인다`() {
        assertEquals(listOf("They must be accompanied by an adult for a limited time"), fix("They must be accomp anied by an adult for a l imited time"))
    }

    @Test
    fun `후보를 가를 수 없으면 그대로 둔다`() {
        // hot · not 어느 쪽인지 알 수 없는 짧은 조각은 고치지 않는다.
        assertEquals(listOf("This is a iot of work for you"), fix("This is a iot of work for you"))
    }
}
