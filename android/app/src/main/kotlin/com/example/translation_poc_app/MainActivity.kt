package com.example.translation_poc_app

import com.example.translation_poc_app.bridge.EventsStreamHandler
import com.example.translation_poc_app.bridge.GemmaHostApi
import com.example.translation_poc_app.bridge.GemmaHostApiImpl
import com.example.translation_poc_app.bridge.HistoryHostApi
import com.example.translation_poc_app.bridge.HistoryHostApiImpl
import com.example.translation_poc_app.bridge.VocabularyHostApi
import com.example.translation_poc_app.bridge.VocabularyHostApiImpl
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
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var eventHandler: TranslatorEventHandler? = null

    private var speech: SpeechHostApiImpl? = null

    // Pigeon 브리지 연결 (NA-01). 번역 서비스는 이 엔진과 무관하게 돈다.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        val settingsRepository = AppGraph.settingsRepository(this)

        SettingsHostApi.setUp(messenger, SettingsHostApiImpl(settingsRepository, AppGraph.apiKeyStore(this), cacheDir))
        ServiceHostApi.setUp(messenger, ServiceHostApiImpl(applicationContext))
        speech = SpeechHostApiImpl(applicationContext).also { SpeechHostApi.setUp(messenger, it) }
        ModelHostApi.setUp(messenger, ModelHostApiImpl())
        GemmaHostApi.setUp(
            messenger,
            GemmaHostApiImpl(AppGraph.gemmaModelManager(this), AppGraph.gemmaRuntime(this), AppGraph.apiKeyStore(this)),
        )
        HistoryHostApi.setUp(messenger, HistoryHostApiImpl(AppGraph.historyRepository(this)))
        VocabularyHostApi.setUp(messenger, VocabularyHostApiImpl(AppGraph.vocabularyRepository(this)))
        StudyHostApi.setUp(messenger, StudyHostApiImpl(AppGraph.studyRepository(this)))
        eventHandler = TranslatorEventHandler(settingsRepository).also {
            EventsStreamHandler.register(messenger, it)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        SettingsHostApi.setUp(messenger, null)
        ServiceHostApi.setUp(messenger, null)
        SpeechHostApi.setUp(messenger, null)
        speech?.shutdown()
        speech = null
        ModelHostApi.setUp(messenger, null)
        GemmaHostApi.setUp(messenger, null)
        HistoryHostApi.setUp(messenger, null)
        VocabularyHostApi.setUp(messenger, null)
        StudyHostApi.setUp(messenger, null)
        eventHandler?.dispose()
        eventHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
