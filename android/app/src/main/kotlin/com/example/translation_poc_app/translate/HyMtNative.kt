package com.example.translation_poc_app.translate

/** llama.cpp JNI 입구 (NA-27). 호출 규칙은 [HyMtRuntime]이 지킨다. 직접 부르지 않는다. */
internal object HyMtNative {
    init {
        System.loadLibrary("hymt_jni")
    }

    external fun init(libDir: String)

    /** 0 성공, 1 모델 파일 읽기 실패, 2 컨텍스트 만들기 실패. */
    external fun load(path: String, threads: Int, ctx: Int): Int

    /** 번역 결과 UTF-8 바이트. 실패 · 취소면 null. */
    external fun generate(prompt: String, maxTokens: Int): ByteArray?

    external fun cancel()

    external fun free()
}
