"""화면 자료(직접 쓴 글) → HTML.

사용: python build_corpus.py <원고 폴더 또는 파일> <출력 폴더>
원고 형식은 README.md 참고. 화면마다 <언어>_<이름>.html 하나를 만든다.
같은 HTML을 `?prev=1`로 열면 `*` 표시한 글 한 곳만 다른 "바로 앞 화면"이 된다 (부분 읽기 시험용).
"""
import html
import sys
from pathlib import Path

# 원고 파일 이름 → 앱의 원문 언어 코드
APP_LANGUAGE = {"zh-Hans": "zh", "zh-Hant": "zh"}
RTL = {"ar", "fa", "he", "ur"}

CSS = """
*{box-sizing:border-box}body{margin:0;padding:14px 16px;font:16px/1.5 sans-serif;background:#fff;color:#1c1c1e;overflow:hidden}
body.dark{background:#15161a;color:#e8e8ea}h1{font-size:23px;line-height:1.3;margin:2px 0 12px}
p{margin:0 0 14px}.c{text-align:center;margin:0 18px 16px}.two{display:flex;gap:18px;margin-bottom:16px;font-size:14px}.two>div{flex:1}
.v{writing-mode:vertical-rl;height:300px;font-size:19px;line-height:1.8;margin:0 auto 18px}
.li{padding:9px 0;border-bottom:1px solid #8884}.li small{display:block;font-size:13px;opacity:.7}
table{width:100%;border-collapse:collapse;margin:8px 0 14px;font-size:15px}td,th{text-align:start;padding:8px 4px;border-bottom:1px solid #8883}
.me,.yo{max-width:78%;padding:8px 12px;border-radius:14px;margin:0 0 10px;font-size:15px;width:fit-content}
.me{background:#2f6fed;color:#fff;margin-inline-start:auto}.yo{background:#8883}
.say{background:#0b0d18;color:#fff;border:2px solid #b8934a;border-radius:8px;padding:12px 14px;margin:60px 0 14px}.say b{display:block;color:#ffd878;margin-bottom:6px}
.btns{display:flex;gap:10px;margin:12px 0}.btns span{flex:1;text-align:center;padding:9px 6px;border-radius:8px;background:#d5402b;color:#fff;font-size:14px}
.hint{text-align:end;font-size:12px;opacity:.8;margin:14px 0}.card{border-radius:12px;padding:11px 14px;margin:0 0 12px;font-size:14px}.card b{display:block;font-size:15px}
.yellow{background:#ffe27a;color:#3b2f00}.blue{background:#1d4e9e;color:#fff}.green{background:#cdeccf;color:#0d3b14}.red{background:#8f1d22;color:#ffe9e6}.purple{background:#5a3a8c;color:#f3ecff}
.s{font-size:11px;opacity:.85;margin:0 0 10px}
"""

# data-b: 글 덩어리 번호, data-k: 종류, data-soft: 같은 값끼리는 묶여도 갈라져도 정답으로 본다 (목록 제목과 설명 등)
SCRIPT = """
if(new URLSearchParams(location.search).get('prev')){const e=document.querySelector('[data-c]');if(e){
 e.style.height=e.getBoundingClientRect().height+'px';e.style.width=e.getBoundingClientRect().width+'px';e.style.overflow='hidden';
 const t=e.textContent,sp=/\\s/.test(t.trim())&&!/[\\u3040-\\u30ff\\u4e00-\\u9fff]/.test(t),u=sp?t.split(' '):[...t],n=Math.ceil(u.length/2);
 e.textContent=u.slice(n).concat(u.slice(0,n)).join(sp?' ':'');}}
"""


def parse(path):
    screens, current = [], None
    for raw in path.read_text(encoding="utf-8").splitlines():
        if not raw.strip():
            continue
        if raw.startswith("== "):
            parts = raw[3:].split()
            current = (parts[0], parts[1] if len(parts) > 1 else "light", [])
            screens.append(current)
        else:
            kind, _, text = raw.partition(" ")
            current[2].append((kind, text))
    return screens


def body(rows):
    out, block, soft = [], 0, 0

    def span(tag, text, kind, cls="", soft_id=None):
        nonlocal block
        text = text.strip()
        changed = text.startswith("*")
        attrs = f' data-b="{block}" data-k="{kind}"' + (" data-c=1" if changed else "") + (f' data-soft="{soft_id}"' if soft_id is not None else "")
        block += 1
        return f'<{tag}{f" class={cls!r}" if cls else ""}{attrs}>{html.escape(text.lstrip("*"))}</{tag}>'

    table = []

    def flush():
        if table:
            out.append("<table>" + "".join(table) + "</table>")
            table.clear()

    for kind, text in rows:
        parts = [p.strip() for p in text.split("||" if kind == "2" else "|")]
        if kind in ("th", "tr"):
            table.append("<tr>" + "".join("<td>" + span("b" if kind == "th" else "span", p, "table") + "</td>" for p in parts) + "</tr>")
            continue
        flush()
        if kind == "#":
            out.append(span("h1", text, "title"))
        elif kind == "p":
            out.append(span("p", text, "para"))
        elif kind == "c":
            out.append(span("p", text, "center", "c"))
        elif kind == "2":
            out.append('<div class="two">' + "".join(span("div", p, "column") for p in parts) + "</div>")
        elif kind == "v":
            out.append(span("div", text, "vertical", "v"))
        elif kind == "li":
            # `*`는 제목 앞에 적지만 제목과 설명 중 제목만 바뀐다
            out.append('<div class="li">' + span("span", parts[0], "list", soft_id=soft) + span("small", parts[1], "list", soft_id=soft) + "</div>")
            soft += 1
        elif kind in ("me", "yo"):
            out.append(span("div", text, "chat", kind))
        elif kind == "say":
            out.append('<div class="say">' + span("b", parts[0], "speaker") + span("div", parts[1], "game") + "</div>")
        elif kind == "btn":
            out.append('<div class="btns">' + "".join(span("span", p, "button") for p in parts) + "</div>")
        elif kind == "hint":
            out.append(span("div", text, "small", "hint"))
        elif kind == "s":
            out.append(span("p", text, "small", "s"))
        elif kind == "card":
            color, _, title = parts[0].partition(" ")
            out.append(f'<div class="card {color}">' + span("b", title, "card", soft_id=soft) + span("span", parts[1], "card", soft_id=soft) + "</div>")
            soft += 1
        else:
            raise ValueError(f"모르는 줄 종류: {kind}")
    flush()
    return "\n".join(out)


def main(source, target):
    target.mkdir(parents=True, exist_ok=True)
    names = []
    for path in sorted(source.glob("*.txt")) if source.is_dir() else [source]:
        sweep = path.stem == "sweep"
        for name, theme, rows in parse(path):
            lang = name if sweep else path.stem
            screen = f"{lang}_sweep" if sweep else f"{lang}_{name}"
            page = (
                f'<!doctype html><html translate="no" lang="{lang}" dir="{"rtl" if lang in RTL else "ltr"}"><meta charset=utf-8>'
                f'<meta name=google content=notranslate><meta name=viewport content="width=device-width,initial-scale=1"><title>q</title><style>{CSS}</style>'
                f'<body class="{theme}" data-lang="{APP_LANGUAGE.get(lang, lang)}">\n{body(rows)}\n<script>{SCRIPT}</script>'
            )
            (target / f"{screen}.html").write_bytes(page.encode("utf-8"))
            names.append(screen)
    print(f"{len(names)}장 → {target}")


if __name__ == "__main__":
    main(Path(sys.argv[1]), Path(sys.argv[2]))
