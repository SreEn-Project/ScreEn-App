# 기본 단어장 데이터 생성 (tools/starter_wordbook)

`dist/wordbooks/starter_<언어>.json`을 다시 만드는 스크립트. 데이터 출처 · 라이선스는 [docs/starter-wordbook.md](../../docs/starter-wordbook.md).

1. 작업 폴더를 정한다 (예: `work/`, 저장소 밖 권장). `pip install wordfreq jieba --target work/lib`
2. `python words.py work` → `work/data/candidates.json` (wordfreq 빈도순 후보)
3. kaikki.org에서 en/ko/ja/zh JSONL을 받는다 (`https://kaikki.org/dictionary/<English|Korean|Japanese|Chinese>/kaikki.org-dictionary-<언어>.jsonl`, 영어 3.4GB · 중국어 1.2GB).
4. 언어마다 `STARTER_WORKDIR=work python extract.py <en|ko|ja|zh> <덤프.jsonl> work/data/raw_<코드>.json`
5. `STARTER_WORKDIR=work python build.py work dist/wordbooks`
6. 영어 종류별: 단어 목록 CSV(`lists/`)의 단어로 `extract.py en … theme_words.json`을 다시 돌린 뒤 `python build_themes.py work dist/wordbooks`
7. `python make_index.py dist/wordbooks` (index.json)
