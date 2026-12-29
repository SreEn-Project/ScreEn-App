"""ScreenQualityTest 결과(JSONL)를 정답(JSON)과 견줘 채점한다.

사용:
  python score.py score <결과.jsonl>... <정답 폴더> [-o 점수.json]  표를 찍고, 원하면 점수를 저장한다. 파일이 여럿이면 이어지는 반복으로 센다
  python score.py compare <기준 점수.json> <새 점수.json>         기준보다 한도 넘게 나빠진 지표를 찾는다 (있으면 종료 코드 1)
  python score.py sentences <결과.jsonl>                          번역 점검 문장의 중대 오류와 시간
  python score.py sweep <정답 폴더> <결과.jsonl>...               언어별 한 장 점검 표. 결과가 여러 파일로 나뉘어도 된다
지표 정의는 README.md.
"""
import argparse
import collections
import json
import re
import statistics
import sys
import unicodedata
from pathlib import Path

CJK = r"\u3040-\u30ff\u3400-\u4dbf\u4e00-\u9fff"
QUOTES = str.maketrans({"’": "'", "‘": "'", "“": '"', "”": '"', "–": "-", "—": "-", "\u00a0": " ", "\u202f": " "})


def norm(text):
    """띄어쓰기 · 전각/반각 · 따옴표 모양 차이는 오류로 세지 않는다."""
    return re.sub(r"\s+", "", unicodedata.normalize("NFKC", text).translate(QUOTES))


def distance(a, b):
    prev = list(range(len(b) + 1))
    for i, x in enumerate(a, 1):
        cur = [i]
        for j, y in enumerate(b, 1):
            cur.append(min(prev[j] + 1, cur[-1] + 1, prev[j - 1] + (x != y)))
        prev = cur
    return prev[-1]


def overlap(a, b):
    return max(0, min(a[2], b[2]) - max(a[0], b[0])) * max(0, min(a[3], b[3]) - max(a[1], b[1]))


def area(a):
    return max(0, a[2] - a[0]) * max(0, a[3] - a[1])


def lost_numbers(source, translated):
    """번역에서 사라진 수. "18:30" → "오후 6시 30분", "1:00" → "1시"처럼 시각을 바꿔 적은 것은 잃은 것이 아니다."""
    source, translated = (unicodedata.normalize("NFKC", t) for t in (source, translated))
    joined = re.sub(r"(?<=\d)[\s.,](?=\d)", "", translated)
    lost = []
    for number in re.findall(r"\d+", re.sub(r"(?<=\d)[.,](?=\d{3}(?!\d))", "", source)):
        hour = str(int(number) - 12) if 13 <= int(number) <= 23 else None
        if number not in joined and not (hour and re.search(rf"(?<!\d){hour}\s*(시|:)", translated)) and not (number == "00" and "시" in translated):
            lost.append(number)
    return lost


def problems(source, translated, source_tag, target="ko"):
    """중대 오류 종류. 화면의 항목과 점검 문장에 같이 쓴다. 대답투는 글만으로 판정할 수 없어 세지 않는다."""
    found = []
    if not (translated or "").strip():
        return ["빈 결과"]
    letters = [c for c in source if c.isalpha()]
    if len(letters) >= 4 and norm(source) == norm(translated):
        found.append("원문 그대로")
    if target == "ko" and source_tag.split("-")[0] in ("ja", "zh") and re.search(f"[{CJK}]", translated):
        found.append("원문 글자 잔류")
    if lost_numbers(source, translated):
        found.append("숫자 손실")
    for url in re.findall(r"https?://[\w./-]+|[\w.]+@[\w.]+\w", source, re.ASCII):
        if url.rstrip(".") not in translated:
            found.append("URL 손실")
    if re.search(r"(.{2,}?)\1{3,}", re.sub(r"[\s.\-_=]", "", translated)):
        found.append("반복")
    return found


def score_screen(record, truth):
    lines = [dict(line, block=i, vertical=b["vertical"], changed=b["changed"], kind=b["kind"], soft=b["soft"]) for i, b in enumerate(truth["blocks"]) for line in b["lines"]]
    # 숫자뿐인 칸은 앱이 일부러 버린다 (OcrCleaner.isNoiseLine). 정답에서도 뺀다
    numbers = [line["box"] for line in lines if not any(c.isalpha() for c in line["text"])]
    lines = [line for line in lines if any(c.isalpha() for c in line["text"])]
    left, top, right, bottom = truth["area"]
    hits = collections.defaultdict(list)
    noise = 0
    for bi, block in enumerate(record["blocks"]):
        for line in block["lines"]:
            box = line["box"]
            if box is None:
                continue
            cx, cy = (box[0] + box[2]) / 2, (box[1] + box[3]) / 2
            if not (left <= cx <= right and top <= cy <= bottom):
                continue  # 상태 표시줄 · 주소창은 채점하지 않는다
            best = max(range(len(lines)), key=lambda i: overlap(box, lines[i]["box"]))
            if any(overlap(box, n) >= area(box) * 0.3 for n in numbers):
                continue
            if overlap(box, lines[best]["box"]) < area(box) * 0.3:
                noise += 1
            else:
                hits[best].append((box, line["text"], bi, block["lang"]))
    out = collections.Counter(noise=noise)
    per_kind = collections.defaultdict(lambda: [0, 0])
    changed = [0, 0]
    predicted, wrong_language, judged = [], 0, 0
    for i, line in enumerate(lines):
        got = sorted(hits[i], key=lambda h: h[0][1] if line["vertical"] else h[0][0])
        want = norm(line["text"])
        errors = distance(want, norm("".join(h[1] for h in got)))
        out["chars"] += len(want)
        out["errors"] += errors
        out["lines"] += 1
        out["missing"] += not got
        out["exact"] += errors == 0
        per_kind[line["kind"]][0] += errors
        per_kind[line["kind"]][1] += len(want)
        if line["changed"]:
            changed[0] += errors
            changed[1] += len(want)
        votes = collections.Counter(h[2] for h in got)
        predicted.append(votes.most_common(1)[0][0] if votes else None)
        if got and sum(c.isalpha() for c in line["text"]) >= 2:
            judged += 1
            wrong_language += record["blocks"][predicted[-1]]["lang"] != truth["lang"]
    out["langJudged"], out["langWrong"] = judged, wrong_language
    out["changedErrors"], out["changedChars"] = changed
    for i in range(len(lines)):
        for j in range(i + 1, len(lines)):
            a, b = lines[i], lines[j]
            if a["block"] != b["block"] and a["soft"] is not None and a["soft"] == b["soft"]:
                continue
            same = a["block"] == b["block"]
            guess = predicted[i] is not None and predicted[i] == predicted[j]
            out["tp"] += same and guess
            out["fp"] += guess and not same
            out["fn"] += same and not guess
            if same and not guess:
                out["fn:" + a["kind"]] += 1
            if same:
                out["pairs:" + a["kind"]] += 1
    for item in record.get("items", []):
        b = item["bounds"]
        if b is not None:
            cy = (b[1] + b[3]) / 2 * record_height(truth)
            if not top <= cy <= bottom:
                continue
        out["items"] += 1
        if item["status"] != "TRANSLATED":
            out["untranslated"] += 1
        else:
            for p in problems(item["original"], item["translated"], truth["tag"], record["target"]):
                out["bad"] += 1
                out["bad:" + p] += 1
    boxes = record.get("overlay", [])
    size = truth["size"]
    keep = [[r[0] * size[0], r[1] * size[1], r[2] * size[0], r[3] * size[1]] for r in record.get("obstacles", []) if r]
    for i, box in enumerate(boxes):
        if (box["box"][1] + box["box"][3]) / 2 < top:
            continue
        out["boxes"] += 1
        out["clipped"] += box["needed"] > box["room"] + 1
        others = [b["box"] for j, b in enumerate(boxes) if j != i] + keep
        out["overlapped"] += any(overlap(box["box"], o) > 4 for o in others)
        out["offscreen"] += box["box"][0] < 0 or box["box"][1] < 0 or box["box"][2] > size[0] + 1 or box["box"][3] > size[1] + 1
        out["small"] += box["font"] < box["target"] * 0.8 - 0.01
        out["ratio"] += box["font"] / box["target"]
    return out, per_kind


def record_height(truth):
    return truth["size"][1]


def percentile(values, p):
    values = sorted(values)
    return values[min(len(values) - 1, round((len(values) - 1) * p))]


def metrics(c):
    div = lambda a, b: a / b if b else None
    return {
        "CER": div(c["errors"], c["chars"]),
        "누락 줄": div(c["missing"], c["lines"]),
        "묶기 F1": div(2 * c["tp"], 2 * c["tp"] + c["fp"] + c["fn"]),
        "잡음 줄": c["noise"],
        "언어 틀림": div(c["langWrong"], c["langJudged"]),
        "번역 안 됨": div(c["untranslated"], c["items"]),
        "중대 오류": div(c["bad"], c["items"]),
        "잘림": div(c["clipped"], c["boxes"]),
        "겹침": div(c["overlapped"], c["boxes"]),
        "작은 글자": div(c["small"], c["boxes"]),
        "크기 비": div(c["ratio"], c["boxes"]),
    }


LOWER_IS_BETTER = {"CER", "누락 줄", "잡음 줄", "언어 틀림", "번역 안 됨", "중대 오류", "잘림", "겹침", "작은 글자"}
FLOOR = {"CER": 0.005, "묶기 F1": 0.01, "크기 비": 0.02, "잡음 줄": 1}


def load(path):
    rows = [json.loads(line) for line in Path(path).read_text(encoding="utf-8").splitlines() if line.strip()]
    return rows[0], rows[1:]


def truths(folder):
    from PIL import Image

    out = {}
    for path in Path(folder).glob("*.json"):
        t = json.loads(path.read_text(encoding="utf-8"))
        t["size"] = Image.open(path.with_suffix(".png")).size
        out[path.stem] = t
    return out


def load_runs(paths):
    """프로세스를 나눠 돈 결과를 한 번에 반복한 것처럼 잇는다. 원인 가르기(mergeProbe)는 첫 반복 것만 쓴다."""
    header, rows = load(paths[0])
    for path in paths[1:]:
        start = max(r["run"] for r in rows) + 1
        for r in load(path)[1]:
            r.pop("mergeProbe", None)
            rows.append(dict(r, run=r["run"] + start))
    return dict(header, runs=max(r["run"] for r in rows) + 1), rows


def score(args):
    header, rows = load_runs(args.results)
    truth = truths(args.truth)
    groups = collections.defaultdict(collections.Counter)  # (run, 조건, 언어) → 합계
    kinds = collections.defaultdict(lambda: [0, 0])
    pieces = collections.defaultdict(collections.Counter)
    times = collections.defaultdict(lambda: collections.defaultdict(list))
    run_times = collections.defaultdict(lambda: collections.defaultdict(lambda: collections.defaultdict(list)))  # 조건/언어 → 단계 → 반복
    paths = collections.Counter()
    for r in rows:
        counted, per_kind = score_screen(r, truth[r["screen"]])
        condition = f"{r['mode']}-{r['read']}"
        for tag in (r["tag"], "전체"):
            groups[r["run"], condition, tag].update(counted)
            for k, v in r["ms"].items():
                times[condition, tag][k].append(v)
                run_times[f"{condition}/{tag}"][k][r["run"]].append(v)
        if r["read"] == "partial":
            paths[r["path"]] += 1
        for k, (e, n) in per_kind.items():
            kinds[condition, k][0] += e
            kinds[condition, k][1] += n
        for p in r.get("mergeProbe", []):
            c = pieces[p["kind"]]
            c["n"] += 1
            for key in ("before", "actual", "alone", "flush"):
                c[key] += p[key] > 1
            # 원인은 하나만 센다: 떼어 묶으면 붙는다(순서) → 왼쪽까지 맞추면 붙는다(왼쪽 어긋남) → 그래도 조각이다(간격 · 줄 높이 · 문장 끝 규칙)
            if p["actual"] > 1:
                c["order" if p["alone"] == 1 else "shift" if p["flush"] == 1 else "rule"] += 1
    runs = sorted({k[0] for k in groups})
    result = {"header": header, "metrics": {}, "noise": {}, "ms": {}, "msNoise": {}}
    for condition in sorted({k[1] for k in groups}):
        for tag in sorted({k[2] for k in groups if k[1] == condition}):
            per_run = [metrics(groups[run, condition, tag]) for run in runs if (run, condition, tag) in groups]
            key = f"{condition}/{tag}"
            result["metrics"][key] = {m: (None if per_run[0][m] is None else statistics.mean(x[m] for x in per_run)) for m in per_run[0]}
            result["noise"][key] = {m: (0 if per_run[0][m] is None else max(x[m] for x in per_run) - min(x[m] for x in per_run)) for m in per_run[0]}
            result["ms"][key] = {k: [percentile(v, 0.5), percentile(v, 0.95)] for k, v in times[condition, tag].items()}
            result["msNoise"][key] = {k: [max(q) - min(q) for q in ([percentile(v, p) for v in by_run.values()] for p in (0.5, 0.95))] for k, by_run in run_times[key].items()}
    result["kinds"] = {f"{c}/{k}": e / n for (c, k), (e, n) in kinds.items() if n}
    result["pieces"] = {k: dict(v) for k, v in pieces.items()}
    result["paths"] = dict(paths)
    result["partialVsFull"] = partial_vs_full(rows, truth)
    result["problems"] = {c: {k[4:]: v for k, v in groups[runs[0], c, "전체"].items() if k.startswith("bad:")} for c in sorted({k[1] for k in groups})}
    show(result)
    if args.output:
        Path(args.output).write_text(json.dumps(result, ensure_ascii=False, indent=1), encoding="utf-8")


def partial_vs_full(rows, truth):
    """바뀐 글만 놓고 전체 읽기와 부분 읽기의 CER을 견준다. 실제로 일부만 다시 읽은 화면만 센다 (첫 반복)."""
    first = {(r["screen"], r["mode"], r["read"]): r for r in rows if r["run"] == 0}
    out = {}
    for mode in ("auto", "set"):
        c = collections.Counter()
        for (screen, m, read), r in first.items():
            if m != mode or read != "partial" or r["path"] != "partial":
                continue
            a = score_screen(first[screen, mode, "full"], truth[screen])[0]
            b = score_screen(r, truth[screen])[0]
            c.update(screens=1, chars=a["changedChars"], full=a["changedErrors"], partial=b["changedErrors"], worse=b["changedErrors"] > a["changedErrors"], better=b["changedErrors"] < a["changedErrors"])
            for probe in r.get("scaleProbe", []):
                block = truth[screen]["blocks"][probe["block"]]
                want = norm("".join(line["text"] for line in block["lines"]))
                group = "small" if block["kind"] == "small" else "other"
                c.update({f"{group}Chars": len(want), f"{group}Plain": distance(want, norm(probe["plain"])), f"{group}Upscaled": distance(want, norm(probe["upscaled"]))})
        out[mode] = dict(c)
    return out


def pct(v):
    return "-" if v is None else f"{v * 100:.2f}"


def show(result):
    print(json.dumps(result["header"], ensure_ascii=False))
    names = ["CER", "누락 줄", "묶기 F1", "잡음 줄", "언어 틀림", "번역 안 됨", "중대 오류", "잘림", "겹침", "작은 글자", "크기 비"]
    print("\n| 조건/언어 | " + " | ".join(names) + " | 첫 표시 p50/p95 | 전체 p50/p95 |\n|" + "---|" * (len(names) + 3))
    for key, m in result["metrics"].items():
        cells = [f"{m[n]:g}" if n == "잡음 줄" else (f"{m[n]:.3f}" if n in ("묶기 F1", "크기 비") and m[n] is not None else pct(m[n])) for n in names]
        ms = result["ms"][key]
        print(f"| {key} | " + " | ".join(cells) + f" | {ms['first'][0]}/{ms['first'][1]} | {ms['total'][0]}/{ms['total'][1]} |")
    print("\n시간 (p50/p95 ms):")
    for key, ms in result["ms"].items():
        if key.endswith("/전체"):
            print("  ", key, {k: f"{a}/{b}" for k, (a, b) in ms.items()})
    print("\n흔들림 (전체):")
    for key, n in result["noise"].items():
        if key.endswith("/전체"):
            print("  ", key, {k: round(v, 5) for k, v in n.items() if v}, "p50/p95 ms", {k: f"{a}/{b}" for k, (a, b) in result["msNoise"][key].items()})
    print("\n종류별 CER:", {k: pct(v) for k, v in sorted(result["kinds"].items())})
    print("\n문단 조각 (여러 조각이 된 문단 수):", json.dumps(result["pieces"], ensure_ascii=False))
    print("\n부분 읽기 경로:", result["paths"], "\n바뀐 글의 전체/부분 비교:", json.dumps(result["partialVsFull"], ensure_ascii=False))
    print("\n중대 오류 종류:", json.dumps(result["problems"], ensure_ascii=False))


def compare(args):
    """한도 = 적힌 값과 측정 오차(두 결과 중 큰 쪽)의 2배 중 큰 쪽. 시간의 적힌 값은 기준의 10%."""
    old, new = (json.loads(Path(p).read_text(encoding="utf-8")) for p in (args.old, args.new))
    worse = 0
    for key, before in old["metrics"].items():
        after = new["metrics"].get(key)
        if after is None:
            print(f"빠짐: {key}")
            worse += 1
            continue
        for name, a in before.items():
            b = after[name]
            if a is None or b is None:
                continue
            limit = max(FLOOR.get(name, 0.01), 2 * max(old["noise"][key][name], new["noise"][key][name]))
            delta = (b - a) if name in LOWER_IS_BETTER else (a - b)
            if delta > limit:
                print(f"나빠짐: {key} {name} {a:.4f} → {b:.4f} (한도 {limit:.4f})")
                worse += 1
        # 시간은 화면이 많은 "전체"만 본다. 언어별은 화면이 4~8장이라 흔들림이 크다
        for name in ("first", "total") if key.endswith("/전체") and "msNoise" in old and "msNoise" in new else ():
            a, b = old["ms"][key][name][0], new["ms"][key][name][0]
            limit = max(a * 0.1, 2 * max(old["msNoise"][key][name][0], new["msNoise"][key][name][0]))
            if b - a > limit:
                print(f"느려짐: {key} {name} p50 {a} → {b}ms (한도 {limit:.0f}ms)")
                worse += 1
    print(f"나빠진 지표 {worse}개")
    sys.exit(bool(worse))


def sentences(args):
    header, rows = load(args.result)
    print(json.dumps(header, ensure_ascii=False))
    by = collections.defaultdict(list)
    for r in rows:
        by[r["tag"]].append(r)
    print("\n| 언어 | 문장 | 중대 오류 | p50/p95 ms |\n|---|---|---|---|")
    for tag, items in by.items():
        first = [r for r in items if r["run"] == 0]
        bad = [(r, problems(r["text"], r["translated"], tag)) for r in first]
        bad = [(r, p) for r, p in bad if p]
        ms = [r["ms"] for r in items]
        print(f"| {tag} | {len(first)} | {len(bad)} | {percentile(ms, .5)}/{percentile(ms, .95)} |")
        for r, p in bad:
            print(f"    {p} {r['text']} → {r['translated']} {r['error'] or ''}", file=sys.stderr)


def sweep(args):
    """언어마다 화면 1장: CER · 판별 언어(줄 수) · 번역 안 됨 · 중대 오류 · 막 이상(잘림/겹침/화면 밖). 칸은 자동 / 지정."""
    truth = truths(args.truth)
    found = {}
    for path in args.results:
        found.update({(r["tag"], r["mode"]): r for r in load(path)[1]})
    print("| 언어 | CER | 판별 언어 | 번역 안 됨 | 중대 오류 | 막 이상 | 전체 ms |\n|" + "---|" * 7)
    for tag in sorted(t["tag"] for t in truth.values()):
        cells = []
        for mode in ("auto", "set"):
            r = found.get((tag, mode))
            if r is None:
                cells.append(["없음"] * 6)
                continue
            t = truth[r["screen"]]
            c = score_screen(r, t)[0]
            top = t["area"][1]
            languages = collections.Counter(b["lang"] or "모름" for b in r["blocks"] for line in b["lines"] if line["box"] and line["box"][1] >= top)
            cells.append([pct(c["errors"] / c["chars"]), " ".join(f"{k}{v}" for k, v in languages.most_common()) or "없음", f"{c['untranslated']}/{c['items']}",
                          str(c["bad"]), str(c["clipped"] + c["overlapped"] + c["offscreen"]), str(r["ms"]["total"])])
            if r["outcome"] != "Translated":
                cells[-1][2] = r["outcome"]
        print(f"| {tag} | " + " | ".join(a if a == b else f"{a} / {b}" for a, b in zip(*cells)) + " |")


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(required=True)
    a = sub.add_parser("score")
    a.add_argument("results", nargs="+")
    a.add_argument("truth")
    a.add_argument("-o", "--output")
    a.set_defaults(run=score)
    a = sub.add_parser("compare")
    a.add_argument("old")
    a.add_argument("new")
    a.set_defaults(run=compare)
    a = sub.add_parser("sentences")
    a.add_argument("result")
    a.set_defaults(run=sentences)
    a = sub.add_parser("sweep")
    a.add_argument("truth")
    a.add_argument("results", nargs="+")
    a.set_defaults(run=sweep)
    args = ap.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
