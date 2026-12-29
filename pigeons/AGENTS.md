# pigeons

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
The single definition of the Flutter ↔ Kotlin interface (NA-01): data classes, enums, host APIs and the native event stream.

## Key Files
| File | Description |
|------|-------------|
| `translator_api.dart` | `@ConfigurePigeon` options and all definitions |

### APIs defined
| API | Covers |
|-----|--------|
| `SettingsHostApi` | Settings stored in DataStore, theme, cache, glossary |
| `ServiceHostApi` | Service state, start, stop |
| `ModelHostApi`, `AiModelHostApi` | ML Kit language models; on-device AI model download and status |
| `HistoryHostApi` | Translation history |
| `VocabularyHostApi`, `BuiltInWordbookHostApi` | Wordbooks and words; downloadable wordbooks |
| `StudyHostApi` | Goals, study days and study time |
| `SpeechHostApi`, `ContactHostApi` | Text to speech; inquiry mail, online send, screenshot picking |
| `TranslatorEventApi` | `events()` stream of `TranslatorEvent` (`ServiceStateChanged`, `SettingsChanged`) |

## For AI Agents

### Working In This Directory
- After editing, regenerate with `dart run pigeon --input pigeons/translator_api.dart`.
- Outputs, never edited by hand:
  - `lib/core/bridge/translator_api.g.dart`
  - `android/app/src/main/kotlin/com/example/translation_poc_app/bridge/TranslatorApi.g.kt`
- A change usually also touches: the Kotlin implementation (mostly `bridge/HostApis.kt` and `bridge/Mappers.kt`; `ContactHostApi` is `contact/ContactMailer.kt`), registration and teardown in `MainActivity.kt` for a new host API, the Dart data source and mapper, and a provider in `lib/core/bridge/bridge_providers.dart`.
- Slow or I/O methods are marked `@async`.
- Pigeon types stay inside the Dart data layer; define a matching domain entity and map it.

### Testing Requirements
- `flutter analyze`, `flutter test`, and `flutter build apk --debug` to compile the Kotlin side.
- `test/features/settings/settings_repository_impl_test.dart` shows mocking a host API to check the mapping.

### Common Patterns
- Comments carry the feature ID (FL-/NA-) that introduced a type or method.
- Dates cross the bridge as strings and timestamps as epoch milliseconds (`String date`, `int sinceMs`).

## Dependencies

### Internal
- Consumed by `lib/features/*/data/` and by the Kotlin `bridge/` package

### External
- `pigeon` (dev dependency)

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
