// Hy-MT3 1.8B(GGUF)를 llama.cpp로 돌리는 얇은 JNI 층 (NA-27).
// 번역 한 건 = 프롬프트를 넣고 그리디(온도 0)로 끝 토큰까지 생성. 상태(모델 · 컨텍스트)는 프로세스에 하나만 둔다.
// 호출 직렬화는 Kotlin 쪽(HyMtRuntime)이 맡는다. cancel()만 다른 스레드에서 불러도 된다.
#include <android/log.h>
#include <jni.h>

#include <algorithm>
#include <atomic>
#include <cstring>
#include <string>
#include <vector>

#include "llama.h"

#define TAG "hymt"
#define LOGI(...) __android_log_print(ANDROID_LOG_INFO, TAG, __VA_ARGS__)
#define LOGE(...) __android_log_print(ANDROID_LOG_ERROR, TAG, __VA_ARGS__)

namespace {

// 이 모델의 어시스턴트 종료 토큰 <｜hy_place▁holder▁no▁2｜>. GGUF 메타의 eos_token_id(3)가 잘못돼 있어 직접 지정한다.
constexpr int64_t kEosTokenId = 120020;

llama_model * g_model = nullptr;
llama_context * g_ctx = nullptr;
bool g_backend_ready = false;
std::atomic<bool> g_cancel{false};

void log_cb(ggml_log_level level, const char * text, void *) {
    if (level == GGML_LOG_LEVEL_ERROR) LOGE("%s", text);
}

void release() {
    if (g_ctx) { llama_free(g_ctx); g_ctx = nullptr; }
    if (g_model) { llama_model_free(g_model); g_model = nullptr; }
}

}  // namespace

extern "C" JNIEXPORT void JNICALL
Java_com_example_translation_1poc_1app_translate_HyMtNative_init(JNIEnv * env, jobject, jstring libDir) {
    if (g_backend_ready) return;
    llama_log_set(log_cb, nullptr);
    const char * dir = env->GetStringUTFChars(libDir, nullptr);
    ggml_backend_load_all_from_path(dir);
    env->ReleaseStringUTFChars(libDir, dir);
    llama_backend_init();
    g_backend_ready = true;
}

// 0 성공, 1 모델 파일 읽기 실패, 2 컨텍스트 만들기 실패
extern "C" JNIEXPORT jint JNICALL
Java_com_example_translation_1poc_1app_translate_HyMtNative_load(
        JNIEnv * env, jobject, jstring path, jint nThreads, jint nCtx) {
    release();
    llama_model_params mp = llama_model_default_params();
    // eos 토큰 id를 덮어쓴다. 이미 고친 GGUF(eosfix)여도 같은 값이라 해롭지 않다.
    llama_model_kv_override overrides[2] = {};
    overrides[0].tag = LLAMA_KV_OVERRIDE_TYPE_INT;
    strncpy(overrides[0].key, "tokenizer.ggml.eos_token_id", sizeof(overrides[0].key) - 1);
    overrides[0].val_i64 = kEosTokenId;
    overrides[1].key[0] = 0;  // 끝 표시
    mp.kv_overrides = overrides;

    const char * p = env->GetStringUTFChars(path, nullptr);
    g_model = llama_model_load_from_file(p, mp);
    env->ReleaseStringUTFChars(path, p);
    if (!g_model) return 1;

    llama_context_params cp = llama_context_default_params();
    cp.n_ctx = nCtx;
    cp.n_batch = 512;
    cp.n_ubatch = 512;
    cp.n_threads = nThreads;
    cp.n_threads_batch = nThreads;
    g_ctx = llama_init_from_model(g_model, cp);
    if (!g_ctx) { release(); return 2; }
    return 0;
}

// 프롬프트를 번역해 UTF-8 바이트로 돌려준다. 실패하면 null (취소 포함).
extern "C" JNIEXPORT jbyteArray JNICALL
Java_com_example_translation_1poc_1app_translate_HyMtNative_generate(
        JNIEnv * env, jobject, jstring prompt, jint maxTokens) {
    if (!g_model || !g_ctx) return nullptr;
    g_cancel = false;

    const llama_vocab * vocab = llama_model_get_vocab(g_model);
    const char * text = env->GetStringUTFChars(prompt, nullptr);
    const std::string in(text);
    env->ReleaseStringUTFChars(prompt, text);

    // 프롬프트에 시작 토큰 글자가 이미 들어 있으니 특수 토큰을 따로 붙이지 않고 글자 그대로 해석(parse_special)한다.
    std::vector<llama_token> tokens(in.size() + 16);
    int n = llama_tokenize(vocab, in.c_str(), (int32_t) in.size(), tokens.data(), (int32_t) tokens.size(), false, true);
    if (n < 0) {
        tokens.resize(-n);
        n = llama_tokenize(vocab, in.c_str(), (int32_t) in.size(), tokens.data(), (int32_t) tokens.size(), false, true);
    }
    if (n <= 0) return nullptr;
    tokens.resize(n);

    const int n_ctx = (int) llama_n_ctx(g_ctx);
    if (n + 8 >= n_ctx) { LOGE("prompt too long: %d / %d", n, n_ctx); return nullptr; }

    llama_memory_clear(llama_get_memory(g_ctx), true);

    const int n_batch = 512;
    for (int i = 0; i < n; i += n_batch) {
        if (g_cancel) return nullptr;
        const int len = std::min(n_batch, n - i);
        llama_batch b = llama_batch_get_one(tokens.data() + i, len);
        if (llama_decode(g_ctx, b) != 0) { LOGE("decode(prompt) failed"); return nullptr; }
    }

    const int n_vocab = llama_vocab_n_tokens(vocab);
    std::string out;
    const int limit = std::min((int) maxTokens, n_ctx - n - 1);
    for (int step = 0; step < limit; ++step) {
        if (g_cancel) return nullptr;
        const float * logits = llama_get_logits_ith(g_ctx, -1);
        if (!logits) return nullptr;
        llama_token best = 0;
        float best_v = logits[0];
        for (int t = 1; t < n_vocab; ++t) {
            if (logits[t] > best_v) { best_v = logits[t]; best = t; }
        }
        if (best == (llama_token) kEosTokenId || llama_vocab_is_eog(vocab, best)) break;

        char buf[256];
        const int len = llama_token_to_piece(vocab, best, buf, sizeof(buf), 0, false);
        if (len > 0) out.append(buf, len);

        llama_batch b = llama_batch_get_one(&best, 1);
        if (llama_decode(g_ctx, b) != 0) { LOGE("decode(gen) failed"); return nullptr; }
    }

    jbyteArray arr = env->NewByteArray((jsize) out.size());
    env->SetByteArrayRegion(arr, 0, (jsize) out.size(), reinterpret_cast<const jbyte *>(out.data()));
    return arr;
}

extern "C" JNIEXPORT void JNICALL
Java_com_example_translation_1poc_1app_translate_HyMtNative_cancel(JNIEnv *, jobject) {
    g_cancel = true;
}

extern "C" JNIEXPORT void JNICALL
Java_com_example_translation_1poc_1app_translate_HyMtNative_free(JNIEnv *, jobject) {
    release();
}
