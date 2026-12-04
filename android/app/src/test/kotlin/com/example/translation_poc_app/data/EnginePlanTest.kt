package com.example.translation_poc_app.data

import com.example.translation_poc_app.data.settings.Engine
import com.example.translation_poc_app.data.settings.Engine.GEMINI
import com.example.translation_poc_app.data.settings.Engine.GEMMA
import com.example.translation_poc_app.data.settings.Engine.GROQ
import com.example.translation_poc_app.data.settings.Engine.ML_KIT
import com.example.translation_poc_app.data.settings.Settings
import org.junit.Assert.assertEquals
import org.junit.Test

class EnginePlanTest {
    private val all: (Engine) -> Boolean = { true }

    @Test
    fun `기본은 ML Kit이 1순위이고 클라우드 AI는 연령 확인 뒤에 쓴다`() {
        assertEquals(ML_KIT, Settings().engine)
        assertEquals(listOf(ML_KIT, GEMMA), Settings().usableEngines(all))
        assertEquals(listOf(ML_KIT, GEMMA, GEMINI, GROQ), Settings(ageConfirmed = true).usableEngines(all))
    }

    @Test
    fun `ML Kit을 중간에 둘 수 있고 꺼 두거나 준비 안 된 AI는 건너뛴다`() {
        val settings = Settings(
            ageConfirmed = true,
            engineOrder = listOf(GROQ, ML_KIT, GEMINI, GEMMA),
            disabledEngines = setOf(GEMINI),
        )
        assertEquals(listOf(GROQ, ML_KIT, GEMMA), settings.usableEngines(all))
        assertEquals(listOf(ML_KIT), settings.usableEngines { false })
    }

    @Test
    fun `AI를 모두 끄면 ML Kit만 쓴다`() {
        val settings = Settings(
            ageConfirmed = true,
            engineOrder = listOf(GEMINI, GEMMA, GROQ, ML_KIT),
            disabledEngines = setOf(GEMINI, GEMMA, GROQ),
        )
        assertEquals(listOf(ML_KIT), settings.usableEngines(all))
        assertEquals(ML_KIT, settings.engine)
    }

    @Test
    fun `고르면 1순위로 올라가고 켜진다, ML Kit은 끌 수 없다`() {
        val plan = Settings.EnginePlan(Settings.DEFAULT_ENGINE_ORDER, setOf(GROQ))
        assertEquals(Settings.EnginePlan(listOf(GROQ, ML_KIT, GEMMA, GEMINI), emptySet()), plan.promote(GROQ))
        assertEquals(plan, plan.enable(ML_KIT, false))
    }

    @Test
    fun `예전에 AI를 쓰던 설정은 그 AI가 맨 위, ML Kit이 맨 아래로 옮긴다`() {
        val plan = Settings.migrateEnginePlan(GEMINI, listOf(GROQ, GEMINI, GEMMA))
        assertEquals(listOf(GEMINI, GROQ, GEMMA, ML_KIT), plan.order)
        assertEquals(emptySet<Engine>(), plan.disabled)
    }

    @Test
    fun `예전에 ML Kit을 고른 설정은 AI를 꺼 둔다`() {
        val plan = Settings.migrateEnginePlan(ML_KIT, listOf(GROQ, GEMINI, GEMMA))
        assertEquals(listOf(ML_KIT, GROQ, GEMINI, GEMMA), plan.order)
        assertEquals(setOf(GEMMA, GEMINI, GROQ), plan.disabled)
    }

    @Test
    fun `엔진을 고른 적이 없으면 모두 켜 둔다`() {
        val plan = Settings.migrateEnginePlan(null, emptyList())
        assertEquals(Settings.DEFAULT_ENGINE_ORDER, plan.order)
        assertEquals(emptySet<Engine>(), plan.disabled)
    }
}
