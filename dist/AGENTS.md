# dist

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Committed, generated wordbook data. The files are not bundled as app assets; the app downloads the ones under `wordbooks/app/` from this repository at a pinned commit and accepts a file only if its sha256 matches (AD-24, #209).

## Key Files
| File | Description |
|------|-------------|
| `wordbooks/index.json` | List (schema 3) of the source books with language, id, name, description, file, word count, bytes and sha256. It does not list `app/`, and no app code reads it |
| `wordbooks/en/{daily,spoken,toeic,business,academic}.json` | English books with English glosses (schema 2); input of `build_app.py` |
| `wordbooks/{ko,ja,zh}/common.json` | Frequency-ranked words with English glosses (schema 1) |
| `wordbooks/app/<lang>-ko/<book>.json` | Files the app downloads, with Korean meanings (schema 1) |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `wordbooks/en/`, `ko/`, `ja/`, `zh/` | Source-shaped books: `words:[{w, n, e:[{p, i?, r?, k?, s:[{g, x?, xt?, ko?}]}]}]` |
| `wordbooks/app/` | Download files: `{schema, id, language, target, license, licenseUrl, source, count, words:[{w, p, m, i?, x?}]}` |
| `wordbooks/app/en-ko/` | daily, spoken, toeic, business, academic |
| `wordbooks/app/ja-ko/` | daily, n5n4, n3, n2, n1 (`i` holds the kana reading) |
| `wordbooks/app/zh-ko/` | daily, news, business |
| `wordbooks/app/{es,fr,de,it,pt,ru,vi,id,th}-ko/` | daily |

## For AI Agents

### Working In This Directory
- Do not hand-edit these files. Change the inputs in `../tools/starter_wordbook/` and rebuild (see `../tools/AGENTS.md`).
- The consumer is `BuiltInWordbookSource` in `../android/app/src/main/kotlin/com/example/translation_poc_app/data/vocabulary/BuiltInWordbooks.kt`. It records each file's path, word count, byte size and sha256, under a base URL fixed to one commit.
- To ship a change: rebuild, commit and push, then update the commit, count, size and hash in that file. Users who already downloaded a book keep their copy.
- Moving or renaming `dist/wordbooks/app/` breaks the pinned path layout and the unit test.
- Keep the `license`, `licenseUrl` and `source` fields: the data is redistributed with attribution (CC BY-SA 4.0 for Wiktionary content; see `../docs/starter-wordbook.md`).

### Testing Requirements
- `BuiltInWordbooksTest` (Android unit test) reads the local files under `wordbooks/app/` and checks size, sha256, word count and uniqueness against the Kotlin constants.
- `../test/screenshots/screenshot_test.dart` reads `app/en-ko/toeic.json` and `app/ja-ko/n3.json`.
- After rebuilding source books, run `make_index.py` so `index.json` hashes match.

### Common Patterns
- Compact single-line UTF-8 JSON (`index.json` is indented). `.gitattributes` forces LF, which keeps hashes stable across machines.
- Words are ordered by frequency; the app relies on that order when it assigns creation times.

## Dependencies

### Internal
- `../tools/starter_wordbook/` (producer), `../tools/ocr_words/build_words.py` (takes an `en` wordbook folder as input)
- `BuiltInWordbooks.kt` and its test (consumer)

### External
- GitHub raw file hosting for downloads

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
