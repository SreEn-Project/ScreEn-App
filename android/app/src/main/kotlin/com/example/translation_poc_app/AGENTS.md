# translation_poc_app

**Parent context:** `../../../../../../../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
The native half of the app. The translation service runs here without a Flutter engine; `MainActivity` only connects the Flutter UI through Pigeon. Rules: [CLAUDE.md](../../../../../../../../CLAUDE.md).

## Key Files
| File | Description |
|------|-------------|
| `AppGraph.kt` | Process-wide lazy singletons (settings, Room DB and repositories, Hy-MT model manager and runtime, Paddle models), shared by activities and the service; no DI framework |
| `MainActivity.kt` | `FlutterActivity`; registers every Pigeon host API and the event stream, unregisters them on engine cleanup |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `bridge/` | Pigeon implementations and mappers (see `bridge/AGENTS.md`) |
| `service/` | Foreground service, capture consent, tile (see `service/AGENTS.md`) |
| `overlay/` | Floating button, result layer and sheets (see `overlay/AGENTS.md`) |
| `ocr/` | Text recognition and clean-up (see `ocr/AGENTS.md`) |
| `translate/` | Pipeline and engines (see `translate/AGENTS.md`) |
| `data/` | Settings, history, vocabulary, study (see `data/AGENTS.md`) |
| `capture/` | `ScreenCapturer` (one MediaProjection `VirtualDisplay`, keeps the latest frame, `captureSignature` grid sample) and `FrameStats` (secure-screen heuristic) |
| `autotranslate/` | `AutoTranslateWatcher` loop, `AutoTranslateTracker` decisions and timing, `FrameSignature` change detection, `autoWatchAllowed` policy |
| `selection/` | `ProcessTextActivity` ("Translate" in other apps' text selection menu, plain Views) and `SelectionTranslator`; ML Kit only, needs no service |
| `contact/` | Contact form: `ContactMailer` (implements `ContactHostApi`, defines `ContactFileProvider`), `InquiryUploader` + `InquiryProtocol` (Apps Script POST, daily limit), `MailTargets` |

## How The Pieces Flow
1. `service/CaptureConsentActivity` obtains consent and starts `service/TranslatorService`, which creates `ScreenCapturer` and `overlay/OverlayController`.
2. A button tap makes `OverlayController` call `translate/TranslationPipeline.run(region)`.
3. Capture: wait for a fresh frame (button hidden), then crop to the region.
4. OCR: `ocr/ScreenTextRecognizer`, then `OcrCleaner` -> `OcrPostProcessor` -> `OcrSpelling` -> `OcrScriptSplitter` -> `OcrBlockMerger`. Early and rescued lines are translated before recognition finishes.
5. `LanguageDetector` decides per block; blocks are translated through `TranslationEngine` with an in-memory `BlockCache`. With AI on, ML Kit results are shown first as a preview.
6. `OverlayController` draws `OverlayResult` (over the original) or `ResultSheet` (list / paragraph); the service records history.
7. In auto mode `AutoTranslateWatcher` samples frame signatures and reruns the pipeline incrementally.

## For AI Agents

### Working In This Directory
- Get shared objects from `AppGraph`; do not construct a second repository or database.
- Smaller packages above have no `AGENTS.md`; update this file when they change.

### Testing Requirements
- JVM tests live in `android/app/src/test/kotlin/...` under the same package names; `autotranslate`, `contact` and `selection` have tests there.

### Common Patterns
- Android-free logic is separated from framework wrappers and receives functions, clocks or interfaces as constructor arguments.
- KDoc and comments are Korean and cite feature IDs (`NA-`, `AD-`, `FL-`), decisions (`D-`) and issues (`#`).

## Dependencies

### Internal
- `lib/` talks to this code only through `pigeons/translator_api.dart`.

### External
- See `android/AGENTS.md`.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
