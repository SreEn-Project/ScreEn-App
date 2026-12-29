# test

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Dart unit and widget tests, repository-wide consistency checks and the screenshot generator. Kotlin tests are not here.

## Key Files
| File | Description |
|------|-------------|
| `fakes.dart` | In-memory fake repositories for running screens without native code, including `fakeNativeOverrides()` |
| `widget_test.dart` | First-run flow: onboarding → permissions → study goal → home |
| `architecture_test.dart` | Fails if `domain/` imports outside pure Dart, or `presentation/` imports `data/` or the bridge |
| `l10n_parity_test.dart` | Same keys and placeholders in Korean and English, for both ARB and Android `strings.xml` |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `app/` | Theme mode and native theme forwarding |
| `core/` | Shared component widget tests |
| `features/` | View model, domain and screen tests, one folder per feature |
| `screenshots/` | `screenshot_test.dart`, renders screens to `build/screenshots/*.png` |

## For AI Agents

### Working In This Directory
- Import fakes from `fakes.dart` before writing new ones; extend them when a repository interface changes.
- `widget_test.dart` finds English texts (`Skip`, `Next`) and sets `tester.view.physicalSize` to a phone size.

### Testing Requirements
- All tests: `flutter test`
- One file: `flutter test test/features/history/history_view_model_test.dart`
- Screenshots (skipped by default through `dart_test.yaml`): `flutter test --run-skipped -t screenshot test/screenshots`
- The screenshot test loads fonts from the Windows pub cache (`%LOCALAPPDATA%`), so it expects Windows.

### Common Patterns
- Override the repository provider (not the view model) in a `ProviderScope` or `ProviderContainer`.
- `mocktail` mocks are used in view model tests for `home`, `language`, `models`, `permission` and `settings`; other tests use the fakes.
- Repository implementation tests mock the Pigeon host API to verify mapping.
- Test names are written in Korean.

## Dependencies

### Internal
- `lib/` through `package:translation_poc_app/...`
- `android/app/src/main/res/values*/strings.xml` (parity test)

### External
- `flutter_test`, `mocktail`, `flutter_riverpod`

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
