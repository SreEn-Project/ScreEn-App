package com.example.translation_poc_app.contact

/** 다른 앱의 화면 하나 (패키지 + 클래스). */
data class AppActivity(val packageName: String, val name: String)

/**
 * 첨부를 받을 메일 앱 화면을 고른다. [mailto]는 `mailto:`를 여는 화면(= 메일 앱), [send]는 이미지를 받는 화면이다.
 * 메일 앱마다 하나만 남기고, 같은 앱에 받는 화면이 여럿이면(예: Gmail의 채팅 보내기) `mailto:`도 여는 화면을 고른다.
 */
fun mailSendTargets(mailto: List<AppActivity>, send: List<AppActivity>): List<AppActivity> =
    mailto.map { it.packageName }.distinct().mapNotNull { name ->
        val candidates = send.filter { it.packageName == name }
        candidates.firstOrNull { it in mailto } ?: candidates.firstOrNull()
    }
