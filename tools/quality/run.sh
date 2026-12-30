#!/usr/bin/env bash
# 그림을 앱에 넣어 재고 결과를 out/<이름>-<반복>.jsonl로 가져온다. 기기에 그림과 APK 두 개가 이미 있어야 한다.
# 사용: run.sh <tuning|sweep> <이름> <반복 수> [기기]
# 언어(sweep은 6개 언어)마다 프로세스를 새로 띄운다. 앱이 연 번역 모델을 놓지 않아, 한 프로세스에서 다 돌리면 메모리 부족으로 꺼진다.
set -u
export MSYS_NO_PATHCONV=1
cd "$(dirname "$0")"
set_name=$1 name=$2 runs=$3 serial=${4:-emulator-5554}
device=/sdcard/Android/data/com.example.translation_poc_app/files/quality/out
[ "$set_name" = sweep ] && size=6 || size=1
mkdir -p out
mapfile -t groups < <(ls shots/"$set_name"/*.json | xargs -n1 basename | sed 's/_.*//' | sort -u | xargs -n$size | tr ' ' '|')
for ((run = 0; run < runs; run++)); do
  file=out/$name-$run.jsonl
  : > "$file"
  start=$SECONDS
  for group in "${groups[@]}"; do
    log=$(adb -s "$serial" shell am instrument -w -e set "$set_name" -e only "'^($group)_'" -e out part \
      -e class com.example.translation_poc_app.quality.ScreenQualityTest#screens \
      com.example.translation_poc_app.test/androidx.test.runner.AndroidJUnitRunner < /dev/null)
    grep -q "^OK" <<< "$log" || { echo "실패: $run회 $group"; echo "$log"; exit 1; }
    adb -s "$serial" pull "$device/part.jsonl" out/part.tmp > /dev/null 2>&1 || exit 1
    # 머리글은 파일에 한 번만
    [ -s "$file" ] && tail -n +2 out/part.tmp >> "$file" || cat out/part.tmp >> "$file"
    rm out/part.tmp
  done
  echo "$(date +%T) $file $(($(wc -l < "$file") - 1))개 $((SECONDS - start))초"
done
