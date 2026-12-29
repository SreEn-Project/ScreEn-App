# Translation-App

**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Android screen-translation app. Flutter provides the app UI; Kotlin native code handles screen capture, overlay, OCR and translation, and runs as a foreground service without a Flutter engine.

**Read [CLAUDE.md](CLAUDE.md) first.** It holds the working rules (workflow, git, architecture, code style) and wins over anything in the `AGENTS.md` files. These files only describe where things are.

## Key Files
| File | Description |
|------|-------------|
| `CLAUDE.md` | Working rules (Korean), the authority for how to work here |
| `pubspec.yaml` | Flutter dependencies; package name is `translation_poc_app` |
| `analysis_options.yaml` | Lint configuration |
| `l10n.yaml` | ARB localization generation settings |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `lib/` | Flutter app (see `lib/AGENTS.md`) |
| `pigeons/` | Flutter ↔ native interface definition (see `pigeons/AGENTS.md`) |
| `android/` | Android project and native code (see `android/AGENTS.md`) |
| `test/` | Dart tests (see `test/AGENTS.md`) |
| `docs/` | Project documentation (see `docs/AGENTS.md`) |
| `tools/` | Data and development scripts (see `tools/AGENTS.md`) |
| `dist/` | Built wordbook data files (see `dist/AGENTS.md`) |
| `ios/` | Default Flutter iOS scaffolding; the app targets Android only |

## For AI Agents

### Working In This Directory
- The Android package is `com.example.translation_poc_app`.
- Never edit generated files (`*.g.dart`, `*.freezed.dart`, Pigeon output); regenerate them.
- Secrets and API keys never go into code or docs.

### Testing Requirements
- `flutter analyze` (zero warnings), `dart format`, `flutter test`
- `flutter build apk --debug` to check the native build

### Common Patterns
- Commit subject: `<type>(<ID>): <Korean summary>`; branches come off `develop`.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
