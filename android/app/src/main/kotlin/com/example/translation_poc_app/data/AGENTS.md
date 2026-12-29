# data

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Natively owned persistent data: settings in DataStore; translation history, wordbooks and study records in one Room database. Flutter reads and writes it through Pigeon.

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `settings/` | `Settings` model and limits, `SettingsRepository` (DataStore), `NormalizedRegion` |
| `history/` | `AppDatabase` (all tables and migrations), history DAO and `HistoryRepository` |
| `vocabulary/` | Wordbook tables and DAO, `VocabularyRepository`, `BuiltInWordbooks` downloader |
| `study/` | Study goals, checks and daily time: DAO and `StudyRepository` |

## Key Files
| File | Description |
|------|-------------|
| `history/HistoryDatabase.kt` | `AppDatabase` version 7, `screen_translator.db`, `TranslationRecord`, migrations 3->4 to 6->7 |
| `settings/SettingsRepository.kt` | Flow of `Settings`, setters with validation, auto-translate migration |
| `vocabulary/VocabularyDatabase.kt` | Entities (words, meanings, per-wordbook links) and transactional rules |
| `vocabulary/BuiltInWordbooks.kt` | Built-in book list with URL, size and SHA-256; download and import |

## For AI Agents

### Working In This Directory
- Schema change: bump the version, add a migration, keep user data, commit the new JSON under `android/app/schemas/`. There is no destructive fallback.
- History keeps at most 2000 records; vocabulary deliberately does not reference them.
- A word can belong to several wordbooks; progress lives on the link row, meanings in their own table, and words with no link are deleted.
- Built-in wordbooks are pinned to a commit URL; after rebuilding with `tools/starter_wordbook`, update URL, size, count and hash together.
- Auto translate is only valid with the over-original display and a non-drag region (`autoTranslateAllowed`); setters and the reader both enforce it.
- Stored enum names and preference keys are persisted formats; renaming them needs a migration.
- Get repositories from `AppGraph`.

### Testing Requirements
- JVM tests in `android/app/src/test/kotlin/.../data/` cover history, vocabulary, built-in wordbooks, region and AI options. `study/` has no test there.
- Migrations are not tested automatically; check an upgrade on a device.

### Common Patterns
- Repositories take the DAO plus a clock (and time zone) so tests can fake them.
- Study dates are `yyyy-MM-dd` strings in the device time zone.

## Dependencies

### Internal
- `translate` (outcomes and `EngineId` for history); used by `bridge`, `service`, `overlay`, `selection`.

### External
- Room (KSP), DataStore Preferences, `org.json`, `HttpURLConnection`.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
