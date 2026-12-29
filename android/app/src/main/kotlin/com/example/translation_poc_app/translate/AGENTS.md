# translate

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
The capture-to-result pipeline, the `TranslationEngine` abstraction (ML Kit and the optional on-device Hy-MT3 model), language detection and model management.

## Key Files
| File | Description |
|------|-------------|
| `TranslationPipeline.kt` | `run()` with early, partial and preview results; `TranslationOutcome`, `TranslatedItem`, `TranslationAssembler` |
| `TranslationEngine.kt` | Engine interface, `EngineId` (`ML_KIT`, `HYMT`), request, result and error types |
| `FallbackTranslationEngine.kt` | Retries failures on a fallback engine (ML Kit) |
| `MlKitTranslationEngine.kt` | ML Kit rules: model policy, on-demand download with timeout, error mapping |
| `OnDeviceBackend.kt` | Thin ML Kit wrapper behind an interface |
| `HyMtTranslationEngine.kt` | Prompt and language limits (Korean source only) |
| `HyMtRuntime.kt` | Runtime interface and JNI implementation: lazy load, one request at a time, idle unload |
| `HyMtNative.kt` | JNI entry points for `cpp/hymt_jni.cpp` |
| `HyMtModelManager.kt` | Manifest fetch, resumable download, SHA-256 check, delete |
| `ModelDownloader.kt` | One resumable HTTP download |
| `LanguageDetector.kt` | ML Kit language ID per block; also holds `Task.await()` |
| `LanguagePlan.kt` | Language code normalization and per-block action (pure) |
| `LanguageModelManager.kt` | ML Kit model list, download and delete for the settings screen |
| `BlockCache.kt` | In-memory LRU for detection decisions and translations |
| `WordLookup.kt` | Dictionary card content; `WordDictionary` has no implementation at present |
| `AiResponseGuard.kt` | Filters chatter or echoed source from AI output |

## For AI Agents

### Working In This Directory
- Engines return `EngineResult` instead of throwing; rethrow `CancellationException`.
- Anything that changes a translation's output must be part of `TranslationKey`, or the cache serves stale text.
- `AiStyle` (tone, glossary) is applied only to non-ML Kit engines. `HyMtTranslationEngine.buildPrompt` does not read it at present.
- `GuardedTranslationEngine` (in `AiResponseGuard.kt`) is used only by its test; Hy-MT output is not filtered in the running app.
- Engine selection lives in `service/TranslatorService.engineFor`: AI only when enabled and the model is ready. Never download the AI model during translation.
- `jni` function names encode the package; renaming the package or `HyMtNative` requires editing `cpp/hymt_jni.cpp`.

### Testing Requirements
- JVM tests in `android/app/src/test/kotlin/.../translate/` replace the backend, runtime and fetch functions with fakes.
- Device checks: `TranslationBenchTest`; debug builds also have `HyMtDebugReceiver` (adb usage in its header).

### Common Patterns
- Dependencies arrive as constructor lambdas or small interfaces so no test needs ML Kit, JNI or a network.

## Dependencies

### Internal
- `ocr` (blocks and clean-up), `capture` (frames), `data/settings`.

### External
- ML Kit translate and language ID, llama.cpp through JNI, `org.json`.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
