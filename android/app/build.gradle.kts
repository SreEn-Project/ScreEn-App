import java.util.Properties

plugins {
    id("com.android.application")
    // 오버레이 UI를 Compose로 그린다 (NA-18, NA-19)
    id("org.jetbrains.kotlin.plugin.compose")
    // Room 코드 생성 (NA-23)
    id("com.google.devtools.ksp")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// 문의를 바로 보내는 Apps Script 웹 앱 주소 (FL-06). 저장소가 공개라 커밋하지 않는 android/contact.properties에서 읽는다.
// 파일이 없으면 빈 값이고, 앱은 메일 앱으로 보낸다. 설정 방법: docs/contact-apps-script.md
val contactEndpoint: String = Properties().apply {
    val file = rootProject.file("contact.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}.getProperty("endpoint", "").trim()

// 온디바이스 번역 AI 모델 주소 (NA-27). 라이선스 확인 전에는 모델을 공개하지 않으므로 커밋하지 않는 android/ai-model.properties
// (url=, sha256=) 또는 gradle 속성 hymtModelUrl · hymtModelSha256 · 환경변수 HYMT_MODEL_URL · HYMT_MODEL_SHA256에서 읽는다. 없으면 받기를 시작할 수 없다.
val aiModelProps: Properties = Properties().apply {
    val file = rootProject.file("ai-model.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
fun aiModelSetting(key: String, gradleKey: String, envKey: String): String =
    ((project.findProperty(gradleKey) as String?) ?: System.getenv(envKey) ?: aiModelProps.getProperty(key, "")).trim()
val hymtModelUrl: String = aiModelSetting("url", "hymtModelUrl", "HYMT_MODEL_URL")
val hymtModelSha256: String = aiModelSetting("sha256", "hymtModelSha256", "HYMT_MODEL_SHA256")

android {
    namespace = "com.example.translation_poc_app"
    // permission_handler_android 14.1이 compileSdk 37을 요구. 설치된 플랫폼 이름이 android-37.0이라 minor까지 지정한다.
    compileSdk {
        version = release(37) { minorApiLevel = 0 }
    }
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.translation_poc_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        testInstrumentationRunner = "androidx.test.runner.AndroidJUnitRunner"
        buildConfigField("String", "CONTACT_ENDPOINT", "\"$contactEndpoint\"")
        buildConfigField("String", "HYMT_MODEL_URL", "\"$hymtModelUrl\"")
        buildConfigField("String", "HYMT_MODEL_SHA256", "\"$hymtModelSha256\"")
        // debug 전용 OCR 전처리 비교 로그(같은 화면을 3번 더 읽어 약 2.4초 늘어남). 빌드할 때만 켠다:
        //   PowerShell: $env:OCR_COMPARE="true"; flutter build apk --debug   (또는 gradle -PocrCompare=true)
        val ocrCompare = (project.findProperty("ocrCompare") as String?) ?: System.getenv("OCR_COMPARE") ?: "false"
        buildConfigField("boolean", "OCR_COMPARE", (ocrCompare == "true" || ocrCompare == "1").toString())
        // 온디바이스 번역 AI(llama.cpp) 네이티브 빌드 (NA-27). 휴대폰 ABI인 arm64만 만든다 — 다른 ABI에서는 AI를 못 쓰고 ML Kit으로 번역한다.
        externalNativeBuild {
            cmake {
                abiFilters += listOf("arm64-v8a")
                arguments += listOf("-DCMAKE_BUILD_TYPE=Release", "-DANDROID_STL=c++_shared")
            }
        }
    }

    externalNativeBuild {
        cmake {
            path = file("src/main/cpp/CMakeLists.txt")
            version = "3.22.1"
        }
    }

    // llama.cpp CPU 백엔드(.so 변형들)를 실행할 때 폴더에서 읽어 오므로 .so를 압축하지 않고 풀어 둔다 (NA-27).
    packaging {
        jniLibs {
            useLegacyPackaging = true
        }
    }

    buildFeatures {
        compose = true
        buildConfig = true
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

// Room 스키마 파일: DB 구조가 바뀔 때 마이그레이션을 검증하는 기준 (NA-23)
ksp {
    arg("room.schemaLocation", "$projectDir/schemas")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // 포그라운드 서비스 · 비동기 파이프라인 (NA-02, NA-05)
    implementation("androidx.lifecycle:lifecycle-service:2.9.4")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-android:1.10.2")
    // 설정 저장소 (NA-16)
    implementation("androidx.datastore:datastore-preferences:1.1.7")
    // 번역 기록 로컬 DB (NA-23)
    implementation("androidx.room:room-runtime:2.8.5")
    implementation("androidx.room:room-ktx:2.8.5")
    ksp("androidx.room:room-compiler:2.8.5")
    // 문자 인식 · 언어 감지 · 온디바이스 번역 (NA-09, NA-10, NA-12)
    implementation("com.google.mlkit:text-recognition:16.0.1")
    implementation("com.google.mlkit:text-recognition-korean:16.0.1")
    implementation("com.google.mlkit:text-recognition-japanese:16.0.1")
    implementation("com.google.mlkit:text-recognition-chinese:16.0.1")
    implementation("com.google.mlkit:text-recognition-devanagari:16.0.1")
    // 자신 없는 줄을 다시 읽는 PaddleOCR 실행기 (#239). 모델은 처음 쓸 때 받는다.
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.23.2")
    implementation("com.google.mlkit:language-id:17.0.6")
    implementation("com.google.mlkit:translate:17.0.3")
    // 오버레이 UI (NA-18 플로팅 버튼, NA-19 결과 시트). Material 컴포넌트 없이 foundation으로 직접 그린다.
    implementation(platform("androidx.compose:compose-bom:2026.09.00"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.foundation:foundation")

    // 네이티브 순수 로직 단위 테스트 (OCR 결과 고르기 등)
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20240303")
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.10.2")
    // 기기에서 도는 문자 인식 정확도 측정 (OcrBenchmarkTest)
    androidTestImplementation("androidx.test:runner:1.6.2")
    androidTestImplementation("androidx.test.ext:junit:1.2.1")
}
