# ocr

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
On-device text recognition from a captured bitmap (ML Kit, with a PaddleOCR second pass) and the pure-logic clean-up that turns raw lines into translatable blocks.

## Key Files
| File | Description |
|------|-------------|
| `ScreenTextRecognizer.kt` | Orchestrator: scaling and upscaled retry, color inversion, script choice in auto mode, result cache, incremental re-read, rescue and second opinion; closes ML Kit clients |
| `OcrModels.kt` | `Script`, `OcrLine`, `OcrBlock`, `OcrResult` |
| `OcrSelection.kt` | Which recognizers to run, whether a read can be trusted, confidence filtering, choosing the best result |
| `OcrVertical.kt` | Vertical text: drops lines read across columns, splits a column into characters for the second reader |
| `OcrLineFusion.kt` | Per-position best line across several recognizers (mixed-language screens) |
| `OcrLineSplitter.kt` | Splits a line at wide gaps or script changes |
| `OcrTinyTextFilter.kt` | Drops very small low-confidence text |
| `OcrRescuePlan.kt` / `OcrRetryPlan.kt` | When to re-read dropped lines / the whole image enlarged |
| `OcrCleaner.kt` | Removes symbol-only and noise lines |
| `OcrPostProcessor.kt` | Fixes common Latin confusions; calls `OcrCjkFixes` |
| `OcrCjkFixes.kt` | Narrow fixes for look-alike CJK characters |
| `OcrSpelling.kt` | Conservative English dictionary correction using `resources/ocr/en_words.txt` |
| `OcrScriptSplitter.kt` | Splits blocks whose lines mix scripts |
| `OcrBlockMerger.kt` | Merges or splits blocks into paragraphs; defines `Box` |
| `ChangedRegions.kt` | Decides which parts of the screen to re-read (auto translate) |
| `OcrSecondOpinion.kt` | `LineReader` interface and rules for replacing low-confidence lines |
| `PaddleLineReader.kt`, `PaddleRecognizer.kt`, `PaddleModels.kt` | ONNX Runtime recognizer and its model download (pinned revision, SHA-256 checked) |

## For AI Agents

### Working In This Directory
- `ScreenTextRecognizer` applies selection, filtering, fusion and rescue. The cleaner -> post-processor -> spelling -> script splitter -> merger chain is applied by `translate/TranslationPipeline`, which calls it in two places (early translation and final); change both together.
- Android `Rect` is unusable in JVM tests; geometry decisions use `Box`.
- Thresholds carry comments recording the measurement behind them. Re-measure before changing one.
- Correction rules favor leaving text alone over risking a wrong fix.
- Paddle models may be absent; recognition must still work with ML Kit only.

### Testing Requirements
- JVM tests in `android/app/src/test/kotlin/com/example/translation_poc_app/ocr/`.
- For accuracy or timing changes, compare before and after with `OcrBenchmarkTest` and `ScenarioBenchTest` on a device (see `androidTest`).

### Common Patterns
- Stateless `object` per concern with named constants; only `ScreenTextRecognizer` and the Paddle classes hold resources.

## Dependencies

### Internal
- Used by `service/TranslatorService` and `translate/TranslationPipeline`; uses `autotranslate/FrameSignature.luma`.

### External
- ML Kit text recognition, ONNX Runtime.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
