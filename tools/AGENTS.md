# tools

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Offline Python (and one shell) scripts that build data: the wordbook files in `../dist/wordbooks/` and the English word list the native OCR correction uses. Nothing here is part of the app build.

## Key Files
| File | Description |
|------|-------------|
| `ocr_words/build_words.py` | `build_words.py <wordbook en folder>`: counts words in glosses and examples into `android/app/src/main/resources/ocr/en_words.txt` (#235) |
| `starter_wordbook/README.md` | Steps for the Wiktextract pipeline (partly out of date, see below) |
| `starter_wordbook/words.py` | `words.py <workdir>`: wordfreq candidates into `<workdir>/data/candidates.json` |
| `starter_wordbook/extract.py` | `extract.py <lang> <dump.jsonl> <out.json> [extra_words.json]`: filtered Wiktextract entries; work folder from `STARTER_WORKDIR` |
| `starter_wordbook/build.py` | `build.py <workdir> <outdir>`: `raw_<lang>.json` into `starter_<lang>.json` |
| `starter_wordbook/build_themes.py` | `build_themes.py <workdir> <dist/wordbooks>`: the five English books from `lists/`; also writes `_themes_en.json` |
| `starter_wordbook/make_index.py` | `make_index.py <dist/wordbooks>`: rewrites `index.json` from `*/*.json` |
| `starter_wordbook/build_app.py` | `build_app.py <dist/wordbooks>`: `en/` books plus `meanings/en_ko.txt` into `app/en-ko/` |
| `starter_wordbook/build_app_ja.py` | `build_app_ja.py <ja.jsonl.gz> <dist/wordbooks>` into `app/ja-ko/` |
| `starter_wordbook/build_app_zh.py` | `build_app_zh.py <zh.jsonl.gz> <cedict.txt.gz> <dist/wordbooks>` into `app/zh-ko/` |
| `starter_wordbook/build_app_daily.py` | `build_app_daily.py <jsonl.gz folder> <dist/wordbooks>`: `daily.json` for es, fr, de, it, pt, ru, vi, id, th |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `ocr_words/` | OCR correction word list builder |
| `starter_wordbook/` | Wordbook builders |
| `starter_wordbook/collect/` | `download.sh`, `collect.py`, `merge.py`: fetch the source dictionaries and merge them into `<source folder>/out/<lang>.jsonl.gz` |
| `starter_wordbook/lists/` | NGSL, NGSL-Spoken, TSL, BSL and NAWL word list CSVs |
| `starter_wordbook/meanings/` | Hand-edited Korean meanings `<lang>_ko.txt`, plus `skip_examples.txt` |
| `starter_wordbook/quality/` | `krrev2.py` (Korean dictionary reverse table) and `grade.py` (learning-quality grades) |

## For AI Agents

### Working In This Directory
- `meanings/` formats differ by script: `en_ko.txt` is space separated `word pos meaning` (pos is one of `n v a d p c r i t m x`); `ja_ko.txt` is tab separated `level word reading meaning`; `zh_ko.txt` is tab separated `book word pinyin meaning`; the other languages are tab separated `word meaning`. `skip_examples.txt` lines are `lang: word, word`.
- The scripts assert on malformed or duplicate rows. `build_app.py` needs an `en_ko.txt` line for every word in the `en/` books.
- Source data is large and stays out of the repository (`.word-data/`, excluded through `.git/info/exclude`).
- `starter_wordbook/README.md` names `dist/wordbooks/starter_<lang>.json`. `build.py` does write that name, but the committed files are `<lang>/common.json`, which `make_index.py` picks up and `starter_<lang>.json` at the root is not.
- `quality/` scripts read and write relative `data/` and `web/` paths that are not in the repository.
- `make_index.py` has a hard-coded `version` date.
- `collect/download.sh` expects its subfolders to exist and pins a JMdict release URL.

### Testing Requirements
- There are no tests for the scripts themselves.
- After rebuilding anything in `dist/wordbooks/app/`, update `BuiltInWordbooks.kt` (commit, word count, size, sha256, printed by the `build_app*.py` scripts) and run the Android unit tests `BuiltInWordbooksTest` (`cd android` then `./gradlew app:testDebugUnitTest`).
- After regenerating `en_words.txt`, run the Android unit tests; `OcrSpelling.kt` reads it.

### Common Patterns
- Docstrings and comments are Korean and give the usage line.
- Paths come from command-line arguments; inputs next to the script are located through `__file__`.
- App files are compact UTF-8 JSON written as bytes, so the printed hash matches the file.

## Dependencies

### Internal
- `../dist/wordbooks/` (output and intermediate input)
- `../android/app/src/main/resources/ocr/en_words.txt`, `.../data/vocabulary/BuiltInWordbooks.kt`
- `../docs/starter-wordbook.md` (sources and licences)

### External
- Python 3; `wordfreq` and `jieba` installed with `pip install --target` into the work folder
- `curl`, `sh`, `xargs` for `download.sh`
- Data: Wiktextract / kaikki.org, NGSL family lists, JMdict, CC-CEDICT, the Korean Basic Dictionary (krdict). Licences require attribution and, for CC BY-SA sources, share-alike.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
