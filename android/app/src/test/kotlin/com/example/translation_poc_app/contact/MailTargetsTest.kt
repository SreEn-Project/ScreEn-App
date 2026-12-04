package com.example.translation_poc_app.contact

import org.junit.Assert.assertEquals
import org.junit.Test

class MailTargetsTest {
    private val gmail = AppActivity("gm", "Compose")
    private val gmailChat = AppActivity("gm", "Chat")
    private val naver = AppActivity("naver", "Main")
    private val gallery = AppActivity("gallery", "Share")

    @Test
    fun keepsOnlyMailApps() {
        assertEquals(listOf(gmail, naver), mailSendTargets(listOf(gmail, naver), listOf(gallery, gmail, naver)))
    }

    @Test
    fun prefersTheScreenThatAlsoOpensMailto() {
        assertEquals(listOf(gmail), mailSendTargets(listOf(gmail), listOf(gmailChat, gmail)))
    }

    @Test
    fun usesAnotherSendScreenOfAMailApp() {
        val compose = AppActivity("outlook", "Compose")
        val share = AppActivity("outlook", "Share")
        assertEquals(listOf(share), mailSendTargets(listOf(compose), listOf(share)))
    }

    @Test
    fun skipsMailAppsThatTakeNoImages() {
        assertEquals(emptyList<AppActivity>(), mailSendTargets(listOf(naver), listOf(gallery)))
    }
}
