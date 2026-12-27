# 원본 내려받기. 사용: sh download.sh <원본폴더 절대경로>  (폴더 kaikki-en kaikki-ko jmdict cedict krdict lists 를 먼저 만든다)
K=https://kaikki.org/dictionary
{ for L in English Chinese Spanish French Russian Italian Portuguese German Korean Japanese Vietnamese Indonesian Thai; do echo "$1/kaikki-en/$L.jsonl.gz $K/$L/kaikki.org-dictionary-$L.jsonl.gz"; done
echo "$1/kaikki-ko/ko-extract.jsonl.gz https://kaikki.org/kowiktionary/raw-wiktextract-data.jsonl.gz"
echo "$1/cedict/cedict.txt.gz https://www.mdbg.net/chinese/export/cedict/cedict_1_0_ts_utf-8_mdbg.txt.gz"
echo "$1/jmdict/jmdict-eng.json.tgz https://github.com/scriptin/jmdict-simplified/releases/download/3.6.2%2B20261221203755/jmdict-eng-3.6.2%2B20261221203755.json.tgz"
} | xargs -P 4 -L 1 sh -c 'curl -sfL --retry 3 -C - -o "$0" "$1" && echo OK $0 || echo FAIL $0'
curl -sfL -A "Mozilla/5.0" -o "$1/krdict/krdict-json.zip" "https://krdict.korean.go.kr/dicBatchDownload?seq=226"
