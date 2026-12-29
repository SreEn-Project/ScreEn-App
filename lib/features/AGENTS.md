# features

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Feature-first modules. Each has up to three layers (`domain/`, `data/`, `presentation/`) and a `di.dart` connecting them.

## Key Files
No files at this level.

## Subdirectories
In "Layers", D = domain, Da = data, P = presentation.

| Directory | Purpose | Layers | Main entry classes |
|-----------|---------|--------|--------------------|
| `about/` | App version info | D, Da, P, di | `AboutScreen`, `GetAppInfo` |
| `contact/` | Inquiry form: online send or email, screenshots | D, Da, P, di | `ContactScreen`, `ContactViewModel`, `SendInquiry` |
| `history/` | Translation log: search, period filter, delete | D, Da, P, di | `HistoryScreen`, `HistoryViewModel`, `SearchHistory` |
| `home/` | Home tab; service start/stop state | P | `HomeScreen`, `ServiceViewModel`, `WeekStrip` |
| `language/` | Source/target language choice and supported list | D (entities only), P | `LanguagePickerScreen`, `TargetLanguageViewModel`, `SupportedLanguage`, `LanguagePairBar` |
| `models/` | ML Kit language models and the on-device AI model | D, Da, P, di | `LanguageModelsScreen`, `LanguageModelsViewModel`, `AiModelViewModel`, `AiModelSection` |
| `onboarding/` | First-run pages and study goal step | P | `OnboardingScreen`, `OnboardingGoalScreen` |
| `permission/` | Overlay and notification permissions | D, Da, P, di | `PermissionScreen`, `PermissionViewModel`, `CheckPermissions` |
| `service/` | Foreground translation service control and status | D, Da, di | `ServiceRepository`, `StartTranslationService`, `WatchServiceStatus` |
| `settings/` | Settings screens, cache and backup; owner of `TranslatorSettings` | D, Da, P, di | `SettingsScreen`, `TranslateSettingsScreen`, `CacheScreen`, `SettingsRepository` |
| `study_goal/` | Daily goals, study record tab, study time | D, Da, P, di | `StudyRecordScreen`, `GoalSettingsScreen`, `StudyRecordViewModel`, `StudyTimeTracker` |
| `study_log/` | Study days and streak, kept in `shared_preferences` | D, Da (repository only), P (view model only), di | `GetStudyStreak`, `StudyStreakViewModel` |
| `vocabulary/` | Wordbooks, built-in wordbooks, search, speech, tests and games | D, Da, P, di | `WordbooksScreen`, `WordbookDetailScreen`, `LearningStartScreen`, `VocabularyRepository` |

## For AI Agents

### Working In This Directory
- Layer rules are in [CLAUDE.md](../../CLAUDE.md). Do not add per-feature `AGENTS.md` files; update this table.
- Screens are registered in `../app/router.dart`.
- Study game rules (`falling_game.dart`, `line_match.dart`, `word_assembly.dart`, `word_test.dart`) are pure Dart in `vocabulary/domain/entities/`.
- `AiOptionsSection` (tone and glossary) exists but is not mounted: ML Kit ignores those options, so they are hidden (D-098).

### Testing Requirements
- Tests mirror this layout in `test/features/<feature>/`. A new repository method also needs adding to its fake in `test/fakes.dart`.
- Regenerate `*.g.dart` / `*.freezed.dart` with `dart run build_runner build -d`.

### Common Patterns
- Use cases are grouped per feature in `<feature>_usecases.dart`.
- `*_native_data_source.dart` wraps a Pigeon host API; `mappers/` convert Pigeon types to entities.
- Cross-feature use goes through the other feature's `di.dart` or domain, e.g. the vocabulary repository calls `studyLogRepository.markToday` when something is studied.

## Dependencies

### Internal
- `../core/bridge/`, `../core/domain/`, `../core/ui/`, `../core/l10n/`, `../l10n/`, `../app/`

### External
- `flutter_riverpod`, `riverpod_annotation`, `go_router`, `freezed_annotation`, `permission_handler`, `package_info_plus`, `shared_preferences`

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
