package com.example.translation_poc_app.translate

/** [HyMtJniRuntime]이 부르는 네이티브 함수 (NA-27). 테스트에서 가짜로 바꿔 끼운다. */
interface HyMtNativeApi {
    fun init(libDir: String)

    /** 0 성공, 1 모델 파일 읽기 실패, 2 컨텍스트 만들기 실패. */
    fun load(path: String, threads: Int, ctx: Int): Int

    /** 번역 결과 UTF-8 바이트. 실패 · 취소면 null. */
    fun generate(prompt: String, maxTokens: Int): ByteArray?

    fun cancel()

    fun free()
}

/** llama.cpp JNI 입구 (NA-27). 호출 규칙은 [HyMtRuntime]이 지킨다. 직접 부르지 않는다. */
internal object HyMtNative : HyMtNativeApi {
    init {
        System.loadLibrary("hymt_jni")
    }

    external override fun init(libDir: String)

    external override fun load(path: String, threads: Int, ctx: Int): Int

    external override fun generate(prompt: String, maxTokens: Int): ByteArray?

    external override fun cancel()

    external override fun free()
}
