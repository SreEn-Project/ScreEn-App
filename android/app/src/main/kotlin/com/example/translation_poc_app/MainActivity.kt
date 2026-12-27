package com.example.translation_poc_app

import android.content.Intent
import com.example.translation_poc_app.bridge.ContactHostApi
import com.example.translation_poc_app.bridge.EventsStreamHandler
import com.example.translation_poc_app.bridge.HistoryHostApi
import com.example.translation_poc_app.bridge.HistoryHostApiImpl
import com.example.translation_poc_app.bridge.BuiltInWordbookHostApi
import com.example.translation_poc_app.bridge.BuiltInWordbookHostApiImpl
import com.example.translation_poc_app.bridge.VocabularyHostApi
import com.example.translation_poc_app.bridge.VocabularyHostApiImpl
import com.example.translation_poc_app.bridge.AiModelHostApi
import com.example.translation_poc_app.bridge.AiModelHostApiImpl
import com.example.translation_poc_app.bridge.ModelHostApi
import com.example.translation_poc_app.bridge.ModelHostApiImpl
import com.example.translation_poc_app.bridge.ServiceHostApi
import com.example.translation_poc_app.bridge.ServiceHostApiImpl
import com.example.translation_poc_app.bridge.SpeechHostApi
import com.example.translation_poc_app.bridge.SpeechHostApiImpl
import com.example.translation_poc_app.bridge.SettingsHostApi
import com.example.translation_poc_app.bridge.SettingsHostApiImpl
import com.example.translation_poc_app.bridge.StudyHostApi
import com.example.translation_poc_app.bridge.StudyHostApiImpl
import com.example.translation_poc_app.bridge.TranslatorEventHandler
import com.example.translation_poc_app.contact.ContactMailer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var eventHandler: TranslatorEventHandler? = null

    private var speech: SpeechHostApiImpl? = null
    private var contact: ContactMailer? = null

    // Pigeon 브리지 연결 (NA-01). 번역 서비스는 이 엔진과 무관하게 돈다.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val settingsRepository = AppGraph.settingsRepository(this)

        SettingsHostApi.setUp(messenger, SettingsHostApiImpl(settingsRepository, cacheDir))
        ServiceHostApi.setUp(messenger, ServiceHostApiImpl(applicationContext))
        speech = SpeechHostApiImpl(applicationContext).also { SpeechHostApi.setUp(messenger, it) }
        contact = ContactMailer(this).also { ContactHostApi.setUp(messenger, it) }
        ModelHostApi.setUp(messenger, ModelHostApiImpl())
        AiModelHostApi.setUp(messenger, AiModelHostApiImpl(AppGraph.hyMtModels(this)))
        HistoryHostApi.setUp(messenger, HistoryHostApiImpl(AppGraph.historyRepository(this)))
        VocabularyHostApi.setUp(messenger, VocabularyHostApiImpl(AppGraph.vocabularyRepository(this)))
        BuiltInWordbookHostApi.setUp(messenger, BuiltInWordbookHostApiImpl(AppGraph.builtInWordbooks(this)))
        StudyHostApi.setUp(messenger, StudyHostApiImpl(AppGraph.studyRepository(this)))
        eventHandler = TranslatorEventHandler(settingsRepository).also {
            EventsStreamHandler.register(messenger, it)
        }
    }

    @Deprecated("FlutterActivity는 결과 API가 없어 이 콜백을 쓴다.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        contact?.onActivityResult(requestCode, resultCode, data)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        SettingsHostApi.setUp(messenger, null)
        ServiceHostApi.setUp(messenger, null)
        SpeechHostApi.setUp(messenger, null)
        speech?.shutdown()
        speech = null
        ContactHostApi.setUp(messenger, null)
        contact = null
        ModelHostApi.setUp(messenger, null)
        AiModelHostApi.setUp(messenger, null)
        HistoryHostApi.setUp(messenger, null)
        VocabularyHostApi.setUp(messenger, null)
        BuiltInWordbookHostApi.setUp(messenger, null)
        StudyHostApi.setUp(messenger, null)
        eventHandler?.dispose()
        eventHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
