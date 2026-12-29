# lib

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
The Flutter app UI: onboarding, permissions, home, vocabulary and study games, history, settings. Screen capture, overlay, OCR and translation are not here; they run natively and are reached only through Pigeon.

## Key Files
| File | Description |
|------|-------------|
| `main.dart` | Registers third-party licenses (word list, built-in wordbooks, PaddleOCR, ONNX Runtime) and runs `App` inside `ProviderScope` |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `app/` | `App`, router, bottom-tab shell, theme (see `app/AGENTS.md`) |
| `core/` | Pigeon bridge, use case contracts, shared UI and labels (see `core/AGENTS.md`) |
| `features/` | Feature-first modules (see `features/AGENTS.md`) |
| `l10n/` | `app_en.arb` (template), `app_ko.arb`, and the generated `app_localizations*.dart` |

## For AI Agents

### Working In This Directory
- Layer and dependency rules are in [CLAUDE.md](../CLAUDE.md); the longer explanation is `../docs/architecture.md`.
- Add UI text to both ARB files. `l10n.yaml` uses `app_en.arb` as the template and `nullable-getter: false`, so `AppLocalizations.of(context)` needs no `!`.
- Do not edit `app_localizations*.dart`; they are generated (`generate: true` in `pubspec.yaml`, or `flutter gen-l10n`). Their names do not end in `.g.dart`.
- New license obligations (bundled data or models) are registered in `main.dart`.
- `device-only` view preferences use `shared_preferences` (theme, D-071; study days, D-072). Settings that native code reads go through Pigeon.

### Testing Requirements
- `flutter analyze`, `dart format`, `flutter test` (see `../test/AGENTS.md`).
- After changing `@riverpod` or `@freezed` code: `dart run build_runner build -d`.
- `test/l10n_parity_test.dart` fails if the two ARB files differ in keys or placeholders.

### Common Patterns
- Call chain: screen → view model → use case → repository interface ← repository implementation → data source → Pigeon or plugin.
- Wiring lives in each feature's `di.dart`.

## Dependencies

### Internal
- `../pigeons/translator_api.dart` defines the native API generated into `core/bridge/`.

### External
- `flutter_riverpod`, `riverpod_annotation`, `go_router`, `freezed_annotation`, `intl`
- `permission_handler`, `package_info_plus`, `shared_preferences`
- `lucide_icons_flutter`, `material_symbols_icons`

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
