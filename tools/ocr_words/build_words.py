"""기본 단어장 JSON(#209, CC BY-SA 4.0)에서 오인식 보정용 영어 단어 목록을 뽑는다 (#235).

사용: python tools/ocr_words/build_words.py <단어장 en 폴더>
결과: android/app/src/main/resources/ocr/en_words.txt
  "단어 횟수" 한 줄씩. 횟수는 뜻 · 예문에 나온 수(표제어는 +20)로, 자주 쓰는 말일수록 크다.
  늘 대문자로만 나온 말(이름 · 지명 등)은 대문자 그대로 적는다.
"""
import collections
import glob
import json
import os
import re
import sys

HEAD_BONUS = 20
WORD = re.compile(r"(?<![\w'’-])[A-Za-z]+(?![\w-])")
OUT = os.path.join(os.path.dirname(__file__), "../../android/app/src/main/resources/ocr/en_words.txt")

lower, capital = collections.Counter(), collections.Counter()


def add(text):
    for w in WORD.findall(text):
        if w.islower():
            lower[w] += 1
        elif w[0].isupper() and w[1:].islower():
            capital[w] += 1


for path in sorted(glob.glob(os.path.join(sys.argv[1], "*.json"))):
    data = json.load(open(path, encoding="utf-8"))
    for word in data["words"]:
        head = word["w"]
        if re.fullmatch(r"[a-z]+", head):
            lower[head] += HEAD_BONUS
        for entry in word["e"]:
            for sense in entry["s"]:
                add(sense.get("g", ""))
                add(sense.get("x", ""))

words = {}
for w, n in lower.items():
    if len(w) >= 2 or w in ("a",):
        words[w] = n + capital.get(w.capitalize(), 0)
for w, n in capital.items():
    if len(w) >= 3 and w.lower() not in words:
        words[w] = n

with open(OUT, "w", encoding="utf-8", newline="\n") as f:
    f.write("# English word list extracted from Wiktionary (via Wiktextract / kaikki.org) glosses and examples,\n")
    f.write("# and NGSL / NAWL / TSL / BSL by Browne, Culligan & Phillips. Selected and counted.\n")
    f.write("# License: CC BY-SA 4.0 https://creativecommons.org/licenses/by-sa/4.0/\n")
    for w, n in sorted(words.items(), key=lambda x: (-x[1], x[0])):
        f.write(f"{w} {n}\n")
print(len(words))
