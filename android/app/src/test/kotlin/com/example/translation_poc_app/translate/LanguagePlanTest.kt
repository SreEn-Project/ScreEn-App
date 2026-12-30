package com.example.translation_poc_app.translate

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class LanguagePlanTest {

    private val supported = setOf("en", "ja", "ko", "zh", "he", "id", "pt", "no", "tl")

    private fun decide(detected: String?, hint: String? = null, target: String = "ko") =
        LanguagePlan.decide(detected, hint, target, supported)

    @Test
    fun `지역 · 문자 표기를 떼고 옛 코드를 바꾼다`() {
        assertEquals("zh", LanguagePlan.normalize("zh-Hant"))
        assertEquals("pt", LanguagePlan.normalize("pt_BR"))
        assertEquals("he", LanguagePlan.normalize("iw"))
        assertEquals("id", LanguagePlan.normalize("in"))
        assertEquals("no", LanguagePlan.normalize("nb"))
        assertEquals("tl", LanguagePlan.normalize("fil"))
        assertEquals("en", LanguagePlan.normalize("en-Latn"))
    }

    @Test
    fun `로마자로 적은 비라틴 언어는 모름으로 본다`() {
        assertEquals(LanguagePlan.UNDETERMINED, LanguagePlan.normalize("ja-Latn"))
        assertEquals(LanguagePlan.UNDETERMINED, LanguagePlan.normalize("hi-Latn"))
    }

    @Test
    fun `대상 언어와 같으면 건너뛴다`() {
        assertEquals(BlockAction.SKIP_SAME_AS_TARGET, decide("ko").action)
        assertEquals(BlockAction.SKIP_SAME_AS_TARGET, decide("zh-Hans", target = "zh-TW").action)
    }

    @Test
    fun `지원하는 다른 언어면 번역한다`() {
        assertEquals(BlockDecision("ja", BlockAction.TRANSLATE), decide("ja"))
    }

    @Test
    fun `엔진이 모르는 언어면 지원 안 함`() {
        assertEquals(BlockDecision("xx", BlockAction.UNSUPPORTED), decide("xx"))
    }

    @Test
    fun `Language ID가 모르면 OCR 추정을 쓴다`() {
        assertEquals(BlockDecision("en", BlockAction.TRANSLATE), decide("und", hint = "en"))
    }

    @Test
    fun `둘 다 모르면 번역하지 않는다`() {
        assertEquals(BlockAction.UNKNOWN, decide("und", hint = "und").action)
        assertEquals(BlockAction.UNKNOWN, decide(null, hint = null).action)
    }
}

class ScriptLanguageTest {
    @Test
    fun `한글 · 가나가 있으면 글자 체계로 정한다`() {
        assertEquals("ko", LanguagePlan.scriptLanguage("오늘 날씨 Weather"))
        assertEquals("ja", LanguagePlan.scriptLanguage("今日はいい天気です"))
        assertNull(LanguagePlan.scriptLanguage("今日天气很好"))
        assertNull(LanguagePlan.scriptLanguage("Hello 안"))
        assertNull(LanguagePlan.scriptLanguage("1234"))
    }

    @Test
    fun `글자 체계가 Language ID보다 우선한다`() {
        val d = LanguagePlan.decide("zh", null, "en", setOf("ja", "zh", "ko"), "今日はいい天気です")
        assertEquals("ja", d.language)
    }

    @Test
    fun `짧은 로마자 글자는 판별에 실패해도 영어로 짐작해 번역한다`() {
        val supported = setOf("en", "ko")
        val d = LanguagePlan.decide("und", "und", "ko", supported, "Settings", relaxed = "und")
        assertEquals(BlockDecision("en", BlockAction.TRANSLATE), d)
        // 낮춘 기준 판별이 있으면 그것이 먼저
        assertEquals("en", LanguagePlan.decide("und", "und", "ko", supported, "Hola", relaxed = "en").language)
        // 두 번째 판별을 하지 않은 경우(relaxed == null)에는 짐작하지 않는다
        assertEquals(BlockAction.UNKNOWN, LanguagePlan.decide("und", "und", "ko", supported, "Settings").action)
        // 숫자 · 기호뿐이면 계속 모름
        assertEquals(BlockAction.UNKNOWN, LanguagePlan.decide("und", "und", "ko", supported, "12:30", relaxed = "und").action)
    }
}

/** 화면의 다른 글을 함께 보는 판별. 신뢰도는 ML Kit Language ID가 실제로 낸 값이다. */
class ScreenLanguageTest {
    private val supported = setOf("en", "fr", "de", "es", "it", "id", "ms", "pt", "ca", "ja", "zh", "ko")

    private fun text(text: String, vararg candidates: Pair<String, Float>) =
        LanguageEvidence(text, "und", candidates.map { LanguageCandidate(it.first, it.second) })

    private val french = text("Choisir les applications autorisées à vous alerter", "fr" to 1f)
    private val battery = text("Batterie", "it" to 0.50f, "de" to 0.17f, "en" to 0.10f, "fr" to 0.10f)
    private val german = text("Apps auswählen, die Hinweise senden dürfen", "de" to 1f)
    private val english = text("Choose which apps can send you alerts", "en" to 1f)

    private fun languages(vararg blocks: LanguageEvidence, target: String = "ko") =
        LanguagePlan.decideAll(blocks.toList(), target, supported).map { it.language }

    @Test
    fun `짧은 글은 화면 언어가 유력한 후보면 화면 언어를 따른다`() {
        assertEquals(listOf("fr", "fr"), languages(french, battery))
        assertEquals(listOf("de", "de"), languages(german, battery))
    }

    @Test
    fun `화면에 근거가 없으면 글 자체의 판별을 둔다`() {
        assertEquals(listOf("it"), languages(battery))
    }

    @Test
    fun `앞 화면이 다음 화면의 판별을 바꾸지 않는다`() {
        assertEquals("fr", languages(french, battery).last())
        assertEquals("de", languages(german, battery).last())
        assertEquals("it", languages(battery).last())
    }

    @Test
    fun `모르는 짧은 글을 영어로 짐작하기 전에 화면 언어를 본다`() {
        val today = text("Hari ini", "ar-Latn" to 0.30f, "id" to 0.27f, "ms" to 0.08f)
        assertEquals("id", languages(text("Apakah kamu berhasil memesan pondok?", "id" to 0.99f), today).last())
    }

    @Test
    fun `섞인 화면에서 뚜렷한 다른 언어는 그대로 둔다`() {
        val notifications = text("Notifications", "en" to 0.91f, "fr" to 0.06f)
        assertEquals(listOf("fr", "fr", "en", "en"), languages(french, french, english, notifications))
    }

    @Test
    fun `절반을 차지하는 언어가 없으면 화면 언어를 쓰지 않는다`() {
        val spanish = text("Elige qué aplicaciones pueden enviar avisos", "es" to 1f)
        assertEquals(listOf("fr", "de", "es", "it"), languages(french, german, spanish, battery))
    }

    @Test
    fun `글자 체계로 정해지는 글은 화면 언어를 따르지 않는다`() {
        val kana = text("更新する", "ja" to 1f)
        val han = text("通知", "zh" to 0.66f, "ja" to 0.34f)
        val chinese = text("您的包裹正在路上，请注意查收", "zh" to 1f)
        assertEquals(listOf("ja", "ja"), languages(kana, han))
        assertEquals(listOf("zh", "ja", "zh"), languages(chinese, kana, han))
    }

    @Test
    fun `대상 언어로는 몰지 않아 번역이 빠지지 않는다`() {
        val target = text("Speicher", "de" to 0.52f, "en" to 0.38f)
        assertEquals(listOf("en", "de"), languages(english, target, target = "en"))
    }

    @Test
    fun `지원하지 않는 화면 언어로는 몰지 않는다`() {
        val sundanese = text("Abdi bade ka pasar ayeuna", "su" to 1f)
        assertEquals("id", languages(sundanese, text("Tujuan", "id" to 0.5f, "su" to 0.4f)).last())
    }

    @Test
    fun `주소는 번역하지 않고 화면 언어에도 세지 않는다`() {
        val address = text("O localhost:8765/de small.", "ca" to 0.52f, "en" to 0.34f)
        val result = LanguagePlan.decideAll(listOf(address, battery), "ko", supported)
        assertEquals(BlockDecision(LanguagePlan.UNDETERMINED, BlockAction.UNKNOWN), result[0])
        assertEquals("it", result[1].language)
    }

    @Test
    fun `주소와 아이콘 글자만 언어 없는 글로 본다`() {
        for (it in listOf("https://example.com/a/b", "www.example.com", "example.com", "news.example.co.kr/view", "192.168.0.1:8080/index", "O example.com", "O localhost:8765/de small.", "Olocalhost:8765/zh-Hans", "A", "à")) {
            assertTrue(it, LanguagePlan.hasNoLanguage(it))
        }
        for (it in listOf("Visit example.com for more details", "자세한 내용은 example.com", "Abrir example.com", "Score:1200", "Level:25/99", "Date:12/31", "and/or", "Akku", "OK", "水", "48,2 GB", "Buy now. Pay later.", "12:30 Paris", "18:30")) {
            assertFalse(it, LanguagePlan.hasNoLanguage(it))
        }
    }
}
