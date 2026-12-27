package com.example.translation_poc_app.ocr

import org.junit.Test
import org.junit.Assert.assertEquals

class OcrCjkFixesTest {
    @Test fun `가타카나 뒤의 한자 一은 장음 기호로`() {
        assertEquals("バッテリー使用量", OcrCjkFixes.fix("バッテリ一使用量"))
        assertEquals("コンピューター", OcrCjkFixes.fix("コンピュータ一"))
    }

    @Test fun `한자 사이의 장음 기호는 숫자 一로`() {
        assertEquals("三十一歳", OcrCjkFixes.fix("三十ー歳"))
        assertEquals("今日は本当に長い一日だった", OcrCjkFixes.fix("今日は本当に長いー日だった"))
    }

    @Test fun `자주 틀리는 낱말`() {
        assertEquals("検索結果", OcrCjkFixes.fix("検素結果"))
        assertEquals("パスワードを変更", OcrCjkFixes.fix("バスワードを変更"))
        assertEquals("言語と入力", OcrCjkFixes.fix("言語と入カ"))
    }

    @Test fun `히라가나 사이의 가타카나 ヘ ベ ペ는 히라가나로`() {
        assertEquals("提出したすべての提案を", OcrCjkFixes.fix("提出したすベての提案を"))
        assertEquals("ベッドヘ行く", OcrCjkFixes.fix("ベッドヘ行く"))
        assertEquals("ベッド", OcrCjkFixes.fix("ベッド"))
        assertEquals("ペンを買う", OcrCjkFixes.fix("ペンを買う"))
    }

    @Test fun `정상 글은 그대로`() {
        assertEquals("バッテリー使用量", OcrCjkFixes.fix("バッテリー使用量"))
        assertEquals("一番好きな食べ物", OcrCjkFixes.fix("一番好きな食べ物"))
        assertEquals("Hello", OcrCjkFixes.fix("Hello"))
    }

    @Test fun `영어 문장 첫머리의 꺾쇠는 I로`() {
        assertEquals("I just want to go home and rest.", OcrPostProcessor.fixLine("「just want to go home and rest."))
        assertEquals("「日本語」を読む", OcrPostProcessor.fixLine("「日本語」を読む"))
        assertEquals("[Settings]", OcrPostProcessor.fixLine("[Settings]"))
    }

    @Test fun `표의 짧은 한중일 칸은 세로로 묶지 않는다`() {
        val a = Box(60, 220, 190, 264)
        val b = Box(60, 309, 190, 351)
        assertEquals(false, OcrBlockMerger.continues(a, 44, "名前", b, 44, "田中太郎"))
    }
}

class OcrSplitLooseTest {
    @Test fun `한 블록이어도 표의 짧은 한중일 칸은 가른다`() {
        assertEquals(true, OcrBlockMerger.looseBetween(Box(61, 219, 150, 263), "名前", Box(61, 309, 232, 352)))
    }

    @Test fun `줄 간격이 좁은 문단은 가르지 않는다`() {
        assertEquals(false, OcrBlockMerger.looseBetween(Box(71, 271, 600, 300), "The committee will announce", Box(71, 310, 500, 340)))
    }

    @Test fun `간격이 넓어도 꽉 찬 교재 문단 줄은 가르지 않는다`() {
        assertEquals(false, OcrBlockMerger.looseBetween(Box(71, 271, 900, 300), "위원회는 금요일에 결정을 발표할 예정이며 지난", Box(71, 330, 880, 360)))
    }

    @Test fun `간격이 넓고 왼쪽이 어긋난 줄은 가른다`() {
        assertEquals(true, OcrBlockMerger.looseBetween(Box(71, 271, 400, 300), "Settings and more things", Box(300, 340, 500, 370)))
    }
}

class OcrLabelAboveTest {
    @Test fun `대사 위의 짧은 이름은 본문과 따로`() {
        assertEquals(true, OcrBlockMerger.labelAbove(Box(82, 1672, 210, 1716), "제시카", Box(82, 1730, 793, 1780)))
        assertEquals(true, OcrBlockMerger.labelAbove(Box(82, 760, 250, 800), "ジェシカ", Box(82, 812, 866, 860)))
        assertEquals(true, OcrBlockMerger.labelAbove(Box(80, 1672, 230, 1706), "Jessica", Box(80, 1720, 817, 1760)))
    }

    @Test fun `문단의 첫 줄이나 문장은 본문과 이어 둔다`() {
        assertEquals(false, OcrBlockMerger.labelAbove(Box(71, 271, 600, 300), "The committee will announce", Box(71, 310, 620, 340)))
        assertEquals(false, OcrBlockMerger.labelAbove(Box(82, 1672, 210, 1716), "네.", Box(82, 1730, 793, 1780)))
        assertEquals(false, OcrBlockMerger.labelAbove(Box(82, 1672, 210, 1716), "제시카", Box(82, 1730, 300, 1780)))
    }
}
