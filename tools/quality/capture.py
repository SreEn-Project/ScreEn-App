"""HTML을 에뮬레이터 Chrome에 띄워 화면(PNG)과 정답(JSON)을 만든다.

사용: python capture.py <HTML 폴더> <출력 폴더> [--serial emulator-5554] [--only 글자]
필요: pip install websockets pillow. Chrome 첫 실행 화면은 미리 넘겨 둔다.
정답은 글자 하나하나의 DOM 좌표를 줄로 모아 만들고, 화면 속 자리는 자홍색 보정 페이지로 맞춘다.
실제 휴대폰에서는 돌리지 않는다 (개인 화면이 찍힐 수 있다).
"""
import argparse
import functools
import io
import json
import subprocess
import threading
import time
import urllib.request
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

from PIL import Image, ImageChops
from websockets.sync.client import connect

TRUTH_JS = """
(() => { const out=[]; for (const e of document.querySelectorAll('[data-b]')) {
  const vertical=getComputedStyle(e).writingMode.startsWith('vertical'); const lines=[];
  const w=document.createTreeWalker(e,NodeFilter.SHOW_TEXT);
  while(w.nextNode()){const n=w.currentNode; let i=0; for(const ch of n.data){const r=document.createRange(); r.setStart(n,i); r.setEnd(n,i+ch.length); i+=ch.length;
    const b=r.getBoundingClientRect(); const last=lines[lines.length-1]; const pos=vertical?b.left:b.top; const size=vertical?b.width:b.height;
    if(!b.width&&!b.height){ if(last) last.text+=ch; continue; }
    if(last && Math.abs(pos-last.pos)<size*0.6){last.text+=ch; last.l=Math.min(last.l,b.left); last.t=Math.min(last.t,b.top); last.r=Math.max(last.r,b.right); last.b=Math.max(last.b,b.bottom);}
    else lines.push({text:ch,pos,l:b.left,t:b.top,r:b.right,b:b.bottom}); } }
  const s=getComputedStyle(e);
  out.push({kind:e.dataset.k, soft:e.dataset.soft??null, changed:!!e.dataset.c, vertical, align:s.textAlign, font:parseFloat(s.fontSize), lines:lines.map(x=>({text:x.text.trim(),box:[x.l,x.t,x.r,x.b]})).filter(x=>x.text)});
 } return JSON.stringify({lang:document.body.dataset.lang, tag:document.documentElement.lang, height:innerHeight, overflow:document.documentElement.scrollHeight>innerHeight+1, dpr:devicePixelRatio, blocks:out}); })()
"""


class Quiet(SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


class Chrome:
    def __init__(self, serial, port):
        self.serial, self.port, self.seq = serial, port, 0
        self.adb("reverse", f"tcp:{port}", f"tcp:{port}")
        self.adb("shell", "am", "start", "-n", "com.android.chrome/com.google.android.apps.chrome.Main", "-d", f"http://localhost:{port}/")
        time.sleep(4)
        self.adb("forward", "tcp:9333", "localabstract:chrome_devtools_remote")
        tabs = json.load(urllib.request.urlopen("http://localhost:9333/json"))
        tab = next(t for t in tabs if t["type"] == "page" and f"localhost:{port}" in t["url"])
        self.tab = tab["id"]
        self.ws = connect(tab["webSocketDebuggerUrl"].replace("localhost/", "localhost:9333/"), max_size=None, origin=None)
        self.call("Page.enable")

    def adb(self, *args):
        return subprocess.run(["adb", "-s", self.serial, *args], capture_output=True, check=True).stdout

    def call(self, method, **params):
        self.seq += 1
        self.ws.send(json.dumps({"id": self.seq, "method": method, "params": params}))
        while True:
            msg = json.loads(self.ws.recv(timeout=30))
            if msg.get("id") == self.seq:
                if "error" in msg:
                    raise RuntimeError(msg["error"])
                return msg["result"]

    def js(self, code):
        r = self.call("Runtime.evaluate", expression=code, awaitPromise=True, returnByValue=True)
        if "exceptionDetails" in r:
            raise RuntimeError(r["exceptionDetails"])
        return r["result"].get("value")

    def open(self, path):
        url = f"http://localhost:{self.port}/{path}"
        self.call("Page.navigate", url=url)
        for _ in range(100):
            if self.js(f"location.href==={json.dumps(url)} && document.readyState==='complete'"):
                break
            time.sleep(0.05)
        else:
            raise RuntimeError(f"페이지가 열리지 않음: {url}")
        self.js("document.fonts.ready.then(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))))")
        time.sleep(0.5)

    def shot(self):
        return Image.open(io.BytesIO(self.adb("exec-out", "screencap", "-p"))).convert("RGB")


def hide_bars(image, top):
    """시계 · 주소창 글자를 지운다. 찍을 때마다 달라지고, 엉뚱한 언어로 판별돼 번역 시간까지 흔든다."""
    image.paste(image.getpixel((2, 2)), (0, 0, image.width, top))
    return image


def web_area(chrome):
    """웹 페이지가 화면의 어디에 그려지는지 (왼쪽, 위, 오른쪽, 아래 px)."""
    chrome.js("document.body.style.cssText='background:#f0f';document.body.innerHTML='';document.documentElement.style.background='#f0f'")
    time.sleep(0.6)
    im = chrome.shot()
    mask = Image.eval(im.getchannel("G"), lambda v: 255 if v < 8 else 0)
    r = Image.eval(im.getchannel("R"), lambda v: 255 if v > 247 else 0)
    b = Image.eval(im.getchannel("B"), lambda v: 255 if v > 247 else 0)
    hit = ImageChops.multiply(ImageChops.multiply(mask, r), b)
    box = hit.getbbox()
    covered = 1 - hit.crop(box).histogram()[255] / ((box[2] - box[0]) * (box[3] - box[1]))
    if covered > 0.01:
        raise SystemExit(f"Chrome 안내 풍선 등이 페이지를 {covered:.1%} 가린다. 닫고 다시 돌린다")
    return box


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("html", type=Path)
    ap.add_argument("out", type=Path)
    ap.add_argument("--serial", default="emulator-5554")
    ap.add_argument("--only", default="")
    a = ap.parse_args()
    if not a.serial.startswith("emulator-"):
        raise SystemExit("에뮬레이터에서만 찍는다")
    a.out.mkdir(parents=True, exist_ok=True)
    server = ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Quiet, directory=str(a.html)))
    threading.Thread(target=server.serve_forever, daemon=True).start()
    chrome = Chrome(a.serial, server.server_address[1])
    pages = [p for p in sorted(a.html.glob("*.html")) if a.only in p.stem]
    chrome.open(pages[0].name)
    left, top, right, bottom = web_area(chrome)
    print("웹 영역", left, top, right, bottom)
    overflow = []
    for page in pages:
        chrome.open(page.name)
        t = json.loads(chrome.js(TRUTH_JS))
        hide_bars(chrome.shot(), top).save(a.out / f"{page.stem}.png", optimize=True)
        d = t["dpr"]
        for b in t["blocks"]:
            for line in b["lines"]:
                x = line["box"]
                line["box"] = [round(left + x[0] * d), round(top + x[1] * d), round(left + x[2] * d), round(top + x[3] * d)]
        if t["overflow"]:
            overflow.append(page.stem)
        t["area"] = [left, top, right, bottom]
        t["screen"] = page.stem
        t["partial"] = any(b["changed"] for b in t["blocks"])
        if t["partial"]:
            chrome.open(page.name + "?prev=1")
            hide_bars(chrome.shot(), top).save(a.out / f"{page.stem}.prev.png", optimize=True)
        (a.out / f"{page.stem}.json").write_text(json.dumps(t, ensure_ascii=False), encoding="utf-8")
    urllib.request.urlopen(f"http://localhost:9333/json/close/{chrome.tab}").read()
    print(f"{len(pages)}장 저장. 화면을 넘친 페이지: {overflow or '없음'}")


if __name__ == "__main__":
    main()
