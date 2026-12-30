# overlay

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Everything drawn over other apps: the floating button and its bubble menu, region picker, translation results, word cards and toasts. Windows are `TYPE_APPLICATION_OVERLAY` hosting Compose.

## Key Files
| File | Description |
|------|-------------|
| `OverlayController.kt` | One per service session: button gestures, settings subscription, translation jobs, result windows, auto-translate watcher, word flow |
| `OverlayWindow.kt` | A single overlay window with its own lifecycle and saved-state owner; root view and button gesture detection |
| `OverlayResult.kt` | Draws translations over the original text on black masks |
| `OverlayFit.kt` | `planOverlay`: place and font size of every mask (pure) |
| `OverlayFontPlan.kt` | Font size, overlap, free space and line spacing rules (pure) |
| `OverlayWrap.kt` | `wrapWords`: breaks Korean lines at spaces (pure) |
| `OverlayHint.kt` | Where the "tap to close" hint may go (pure) |
| `ResultSheet.kt` | Bottom sheet for list / paragraph results and failure messages |
| `RegionPicker.kt` | Full-screen drag or edit of the capture region |
| `FloatingButton.kt` | Button, auto badge, close target, menu options |
| `WordCardSheet.kt` | Dictionary card, wordbook choice, add-word editor |
| `WordSelection.kt` | Finds the word at a tapped offset |
| `OverlayGeometry.kt` | Button, menu, bubble and close-zone positions (pure) |
| `QuickSettingChoices.kt` | Choices offered in the quick settings menu |
| `OverlayTheme.kt` | Color tokens, typography, the app-chosen theme, `Symbol` icons |
| `OverlayComponents.kt` | Own pill, icon button, badge and shadow components |
| `OverlayToast.kt` | Replacement for system `Toast` |

## For AI Agents

### Working In This Directory
- Manipulate windows on the main thread only.
- Hide our own windows before capture by setting window alpha to 0 (`OverlayWindow.setHidden`); making the root view invisible flashes a black box.
- A pass-through result layer must stay at reduced window alpha, or the app behind stops receiving touches (Android 12+).
- Masks over the original text are always black with white text; light masks let the original show through (D-106).
- Android breaks Korean between any two syllables. Draw `OverlayPlacement.text`, which already has the line breaks, not the raw translation.
- Colors come from `OverlayTheme.colors` (`res/values`, `res/values-night`); match [design.md](../../../../../../../../../docs/design.md). No Material components.
- Icons come from a subset font; adding a `Symbol` requires rebuilding `res/font/material_symbols_rounded.ttf` (D-025).
- User-visible strings go in `res/values` and `res/values-ko`.

### Testing Requirements
- JVM tests in `android/app/src/test/kotlin/.../overlay/` cover geometry, font plan, hint, result layout, quick settings, word edit and word selection. Window behavior needs a device check.

### Common Patterns
- Layout math is extracted into pure objects and tested; composables stay declarative.
- State is Compose `mutableStateOf` inside the controller, so an open window updates without being recreated.

## Dependencies

### Internal
- `translate` (pipeline, outcomes, word lookup), `autotranslate`, `data/settings`, `data/vocabulary`, `res`.
- `selection/ProcessTextActivity` reuses `themed`, `languageDisplayName` and `translationFailureText`.

### External
- Compose UI and foundation, `WindowManager`.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
