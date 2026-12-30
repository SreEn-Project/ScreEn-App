package com.example.translation_poc_app.ocr

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

private fun line(text: String, confidence: Float = 1f) = OcrLine(text, null, confidence)
private fun block(vararg lines: OcrLine) = OcrBlock(lines.joinToString("\n") { it.text }, null, lines.toList(), "und")

class OcrCleanAndMergeTest {

    @Test
    fun `글자 없는 줄은 잡음으로 버리고 줄이 안 남은 블록도 버린다`() {
        val cleaned = OcrCleaner.clean(
            listOf(block(line("Hello  world"), line("• • •"), line("12:30")), block(line("|||"))),
        )
        assertEquals(1, cleaned.size)
        assertEquals("Hello world", cleaned[0].text)
        assertEquals(1, cleaned[0].lines.size)
    }

    @Test
    fun `잡음이 없으면 블록을 그대로 둔다`() {
        val b = block(line("안녕하세요"))
        assertTrue(OcrCleaner.clean(listOf(b))[0] === b)
    }

    private val a = Box(100, 100, 600, 160)

    @Test
    fun `바로 아래 이어지는 문장 중간 블록은 묶는다`() {
        assertTrue(OcrBlockMerger.continues(a, 30, "this is the start of", Box(100, 175, 580, 235), 30, "a long paragraph"))
    }

    @Test
    fun `단어 하나뿐인 줄끼리는 단어표 행이라 묶지 않는다`() {
        assertFalse(OcrBlockMerger.continues(Box(100, 100, 220, 122), 22, "afraid", Box(100, 137, 260, 159), 22, "afternoon"))
        // 앞 줄이 여러 단어면 문단 줄일 수 있으니 기존 규칙대로
        assertTrue(OcrBlockMerger.continues(a, 30, "this is the start of", Box(100, 175, 580, 235), 30, "paragraph"))
    }

    @Test
    fun `문장이 끝났거나 간격이 넓으면 묶지 않는다`() {
        assertFalse(OcrBlockMerger.continues(a, 30, "It ended.", Box(100, 175, 580, 235), 30, "Next"))
        assertFalse(OcrBlockMerger.continues(a, 30, "start of", Box(100, 260, 580, 320), 30, "far below"))
    }

    @Test
    fun `줄 간격이 넓은 본문도 왼쪽이 맞고 앞 줄이 충분히 길면 묶는다`() {
        // 줄 높이 17, 줄 피치 33 → 간격 16(약 0.94배)
        val top = Box(100, 100, 580, 117)
        assertTrue(OcrBlockMerger.continues(top, 17, "range of uses, including coffee logs,", Box(100, 133, 580, 150), 17, "fabrics for clothing and shoes"))
        // 앞 줄이 훨씬 짧으면(목록 항목 같은) 묶지 않는다
        assertFalse(OcrBlockMerger.continues(Box(100, 100, 200, 117), 17, "Settings", Box(100, 133, 580, 150), 17, "Notifications and more things"))
        // 왼쪽이 어긋나면 묶지 않는다
        assertFalse(OcrBlockMerger.continues(top, 17, "range of uses,", Box(130, 133, 580, 150), 17, "indented"))
    }

    @Test
    fun `다른 블록 영역 안에 거의 들어가는 블록은 그 블록의 일부로 본다`() {
        val paragraph = Box(100, 100, 580, 400)
        assertTrue(OcrBlockMerger.mostlyInside(Box(110, 200, 570, 220), paragraph))
        // 일부만 걸치면 아니다
        assertFalse(OcrBlockMerger.mostlyInside(Box(500, 380, 700, 420), paragraph))
        // 더 큰 쪽이 안에 들어가는 쪽이 될 수는 없다
        assertFalse(OcrBlockMerger.mostlyInside(paragraph, Box(110, 200, 570, 220)))
        // 겹치지 않으면 아니다
        assertFalse(OcrBlockMerger.mostlyInside(Box(100, 500, 300, 520), paragraph))
    }

    @Test
    fun `줄 간격 기준은 값이 3개 이상이고 비슷할 때만 구한다`() {
        assertEquals(0.94f, OcrBlockMerger.paragraphPitch(listOf(0.93f, 0.94f, 0.95f, 0.94f, 1.9f))!!, 0.001f)
        assertEquals(null, OcrBlockMerger.paragraphPitch(listOf(0.94f, 0.95f)))
        // 들쭉날쭉하면(목록) 믿지 않는다
        assertEquals(null, OcrBlockMerger.paragraphPitch(listOf(0.3f, 0.7f, 1.1f, 1.8f)))
        // 문단 사이의 큰 값(2배 초과)은 뺀다
        assertEquals(0.5f, OcrBlockMerger.paragraphPitch(listOf(0.5f, 0.5f, 0.5f, 3.0f))!!, 0.001f)
    }

    @Test
    fun `기준 줄 간격에 맞춘 한도를 넘는 간격은 끊긴다`() {
        val top = Box(100, 100, 580, 117)
        // 줄 높이 17, 간격 22(약 1.3배): 기본 한도(1.3)로는 묶이지만 기준 0.94 → 한도 1.18이면 끊긴다
        val far = Box(100, 139, 580, 156)
        assertTrue(OcrBlockMerger.continues(top, 17, "range of uses,", far, 17, "fabrics for"))
        assertFalse(OcrBlockMerger.continues(top, 17, "range of uses,", far, 17, "fabrics for", wideLimit = 1.18f))
    }

    @Test
    fun `글자 크기 · 왼쪽 정렬 · 단이 다르면 묶지 않는다`() {
        assertFalse(OcrBlockMerger.continues(a, 30, "title", Box(100, 175, 580, 235), 50, "body"))
        assertFalse(OcrBlockMerger.continues(a, 30, "left", Box(300, 175, 580, 235), 30, "indented"))
        assertFalse(OcrBlockMerger.continues(a, 30, "col", Box(700, 100, 900, 160), 30, "other column"))
    }

    @Test
    fun `좌표가 없는 블록은 묶지 않는다`() {
        val blocks = listOf(block(line("a b")), block(line("c d")))
        assertEquals(2, OcrBlockMerger.merge(blocks).size)
    }

    @Test
    fun `첫 인식기 결과가 짧거나 신뢰도 낮으면 믿지 않는다`() {
        assertFalse(OcrSelection.isTrusted(emptyList(), Script.KOREAN))
        assertFalse(OcrSelection.isTrusted(listOf(block(line("짧음"))), Script.KOREAN))
        assertFalse(OcrSelection.isTrusted(listOf(block(line("this line is long enough but unsure", 0.6f))), Script.KOREAN))
        assertTrue(OcrSelection.isTrusted(listOf(block(line("this line is long enough and sure", 0.95f))), Script.KOREAN))
    }

    @Test
    fun `자동 모드 나머지 인식기는 첫 인식기를 뺀 둘`() {
        assertEquals(setOf(Script.JAPANESE, Script.CHINESE), OcrSelection.remainingAuto(Script.KOREAN))
        assertEquals(setOf(Script.KOREAN, Script.CHINESE), OcrSelection.remainingAuto(Script.JAPANESE))
    }
}

/** 크기가 같은 글의 상자 높이 차이 · 가운데 정렬 (Q01 · Q02). 상자 값은 조정용 자료를 에뮬레이터에서 읽은 것이다. */
class OcrParagraphShapeTest {
    private fun joins(a: Box, textA: String, b: Box, textB: String): Boolean {
        val joined = OcrBlockMerger.continues(a, a.height, textA, b, b.height, textB)
        // 한 블록 안에서 가르는 판단도 같아야 한다 (가른 뒤 다시 묶이지 않으면 결국 갈린다)
        if (joined) assertFalse(OcrBlockMerger.looseBetween(a, textA, b, textB))
        return joined
    }

    @Test
    fun `아래로 내려오는 글자가 있는 줄과 없는 줄은 상자 높이가 달라도 같은 문단이다`() {
        assertTrue(joins(Box(44, 733, 486, 762), "sacks of earth and a box of", Box(44, 789, 500, 823), "seed potatoes. She built low"))
        assertTrue(joins(Box(43, 844, 480, 872), "walls from loose stone and", Box(44, 898, 382, 934), "planted behind them."))
        assertTrue(joins(Box(43, 1002, 992, 1035), "Jeden Abend um 18:30 Uhr notiert die Wärterin das", Box(44, 1065, 882, 1105), "Wetter und fügt eine Zeile über die blühenden"))
        assertTrue(joins(Box(75, 473, 680, 512), "¿Pudiste reservar la cabaña para el", Box(74, 536, 217, 564), "viernes?"))
    }

    @Test
    fun `베트남어의 아래 점도 내려오는 글자로 본다`() {
        assertTrue(joins(Box(77, 469, 710, 511), "Bạn đã đặt được nhà gỗ cho thứ Sáu", Box(75, 534, 179, 564), "chưa?"))
    }

    @Test
    fun `글자 크기가 정말 다른 제목 · 설명은 묶지 않는다`() {
        // 제목 41px ↔ 설명 29px. 내려오는 글자를 감안해도 크기가 다르다
        assertFalse(joins(Box(45, 641, 463, 682), "Display and brightness", Box(44, 701, 599, 730), "Dark theme, text size, screen timeout"))
        assertFalse(joins(Box(43, 802, 214, 844), "Stockage", Box(43, 865, 446, 893), "48,2 Go utilisés sur 128 Go"))
        // 큰 제목 아래 본문
        assertFalse(joins(Box(44, 300, 640, 360), "The garden on the rock", Box(44, 390, 1000, 427), "For thirty years nobody believed anything could grow"))
    }

    @Test
    fun `한중일 줄은 높이 비를 그대로 본다`() {
        // 16sp 제목 ↔ 14sp 설명 (높이 비 0.87), 간격이 넓다
        assertFalse(joins(Box(44, 640, 480, 680), "显示和亮度以及更多的设置", Box(44, 710, 470, 745), "深色主题、文字大小、自动锁屏"))
    }

    @Test
    fun `가운데 정렬 문단의 짧은 마지막 줄은 앞 줄을 잇는다`() {
        assertTrue(joins(Box(141, 516, 938, 557), "pudiera crecer en aquella roca batida por el", Box(478, 582, 598, 612), "viento."))
        assertTrue(joins(Box(120, 1172, 953, 1213), "每天在同一個時間上床睡覺，比週末補眠更有", Box(310, 1237, 756, 1276), "用，也更容易維持下去。"))
        assertTrue(joins(Box(103, 1174, 973, 1212), "眠る時間は毎日同じにしましよう。休日にまと", Box(148, 1237, 907, 1275), "めて寝るよりも、ずっと効果があります。"))
    }

    @Test
    fun `가운데 놓인 단추 · 메뉴 · 짧은 제목은 묶지 않는다`() {
        assertFalse(joins(Box(420, 1000, 660, 1038), "Create account", Box(490, 1060, 590, 1098), "Log in"))
        assertFalse(joins(Box(440, 500, 640, 540), "Neues Spiel", Box(395, 565, 685, 605), "Spiel fortsetzen"))
        assertFalse(joins(Box(400, 500, 680, 538), "Sleep better", Box(95, 560, 987, 598), "Most adults need between seven and nine hours"))
        // 가운데 단추 두 개. 글이 길어도 간격이 문단보다 넓다
        assertFalse(joins(Box(290, 1000, 790, 1038), "Continue with a Google account", Box(300, 1120, 780, 1158), "Continue with an Apple account"))
    }

    @Test
    fun `가운데가 맞지 않는 줄은 왼쪽도 어긋나면 묶지 않는다`() {
        assertFalse(joins(Box(44, 516, 938, 557), "pudiera crecer en aquella roca batida por el", Box(700, 582, 938, 612), "hace dos horas"))
    }

    @Test
    fun `왼쪽 정렬 문단 아래 가운데 놓인 글은 마지막 줄을 기준으로 가른다`() {
        val paragraph = Box(44, 400, 1036, 557)
        val lastLine = Box(44, 519, 500, 557)
        val link = Box(420, 582, 660, 620)
        assertFalse(OcrBlockMerger.continues(paragraph, 38, "a long paragraph that goes on and\nends here", link, 38, "Learn more", lastLineA = lastLine))
    }

    @Test
    fun `간격이 좁아도 저마다 대문자로 시작하는 짧은 메뉴 항목은 묶지 않는다`() {
        val top = Box(100, 100, 340, 140)
        val below = Box(100, 155, 345, 195)
        assertFalse(OcrBlockMerger.continues(top, 40, "Neues Spiel", below, 40, "Spiel laden"))
        assertFalse(OcrBlockMerger.continues(top, 40, "Load Game", below, 40, "Settings"))
        // 이어지는 글: 다음 줄이 소문자로 시작하거나, 앞 줄이 짧은 낱말 · 쉼표로 끝나거나, 줄이 길다
        assertTrue(OcrBlockMerger.continues(top, 40, "Neues Spiel", below, 40, "starten"))
        assertTrue(OcrBlockMerger.continues(top, 40, "Der Garten am", below, 40, "Leuchtturm"))
        assertTrue(OcrBlockMerger.continues(top, 40, "Anna, Marta,", below, 40, "Peter"))
        assertTrue(OcrBlockMerger.continues(Box(100, 100, 700, 140), 40, "Kartoffelsuppe Zwiebelkuchen", Box(100, 155, 690, 195), 40, "Apfelstrudel"))
    }

    @Test
    fun `한 블록이어도 줄이 모두 메뉴 항목이면 메뉴로 본다`() {
        fun lines(vararg text: String) = text.mapIndexed { i, t -> t to Box(90, 300 + i * 60, 90 + t.length * 20, 340 + i * 60) }
        assertTrue(OcrBlockMerger.isMenu(lines("Neues Spiel", "Spiel laden", "Einstellungen")))
        assertFalse(OcrBlockMerger.isMenu(lines("Der Garten am", "Leuchtturm im Sturm")))
        assertFalse(OcrBlockMerger.isMenu(lines("Garten und sucht nach", "Kartoffeln für heute.")))
        assertFalse(OcrBlockMerger.isMenu(lines("Anna Walked", "home")))
        // 좁은 카드에서 줄이 바뀐 한 문장. 두 줄만으로는 메뉴와 구별할 수 없다
        assertFalse(OcrBlockMerger.isMenu(lines("I love New", "York City Pizza")))
        // 같은 간격의 항목이 바로 아래 · 위에 더 있으면 메뉴다
        val menu = lines("Load Game", "Game Settings", "High Scores")
        assertTrue(OcrBlockMerger.isMenu(menu.take(2), menu.drop(2)))
        assertTrue(OcrBlockMerger.isMenu(menu.drop(1), menu.take(1)))
        // 가게 이름처럼 떨어져 있거나 줄이 맞지 않는 글은 근거가 아니다
        assertFalse(OcrBlockMerger.isMenu(lines("I love New", "York City Pizza"), listOf("Best Food" to Box(90, 480, 270, 520))))
        assertFalse(OcrBlockMerger.isMenu(lines("I love New", "York City Pizza"), listOf("Best Food" to Box(500, 420, 680, 460))))
    }

    @Test
    fun `목록 행은 묶지 않는다`() {
        // 짧은 항목 위 · 긴 항목 아래, 간격이 넓다
        assertFalse(joins(Box(44, 500, 200, 529), "Wi-Fi networks", Box(44, 560, 560, 597), "Bluetooth and paired devices"))
        assertFalse(joins(Box(44, 500, 300, 538), "Notifications", Box(44, 620, 280, 649), "Connections"))
    }

    @Test
    fun `글자 모양이 같은 줄은 블록의 줄 높이로만 견준다`() {
        // ScenarioBenchTest의 한국어 목록: 제목 + 설명으로 묶인 블록 아래 다음 제목. 맞닿은 두 줄의 높이가 우연히 비슷해도 묶지 않는다
        assertFalse(
            OcrBlockMerger.continues(
                Box(48, 655, 253, 738), 42, "배터리 사용량\n앱별 사용량 보기", Box(61, 781, 291, 813), 32, "보안 및 개인정보",
                lastLineA = Box(48, 704, 253, 738),
            ),
        )
    }

    @Test
    fun `두 단의 옆 줄과 아래 줄은 다른 단과 묶지 않는다`() {
        assertFalse(joins(Box(44, 733, 486, 762), "sacks of earth and a box of", Box(565, 734, 1016, 767), "were beans, onions and one"))
        assertFalse(joins(Box(44, 733, 486, 762), "sacks of earth and a box of", Box(566, 789, 1010, 817), "stubborn rose. Visitors now"))
    }
}
