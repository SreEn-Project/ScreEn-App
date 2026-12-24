"""raw_<lang>.json + candidates.json -> 앱에 싣는 starter_<lang>.json. 사용: build.py <workdir> <outdir>"""
import json, os, sys
sys.stdout.reconfigure(encoding='utf-8')
S, OUT = sys.argv[1], sys.argv[2]
TARGET = {'en': 3000, 'ja': 1000, 'ko': 1000, 'zh': 1000}
SOURCE = {'en': 'English', 'ja': 'Japanese', 'ko': 'Korean', 'zh': 'Chinese'}
cand = json.load(open(S + '/data/candidates.json', encoding='utf-8'))
os.makedirs(OUT, exist_ok=True)
POS_ORDER = ['noun', 'verb', 'adj', 'adv']
for lang, target in TARGET.items():
    raw = json.load(open(f'{S}/data/raw_{lang}.json', encoding='utf-8'))
    ent, red = raw['entries'], raw['redirects']
    extra = {}
    if os.path.exists(f'{S}/data/raw2_{lang}.json'):
        extra = json.load(open(f'{S}/data/raw2_{lang}.json', encoding='utf-8'))['entries']
    words, seen = [], set()
    for rank, w in enumerate(cand[lang], 1):
        key = None
        if w in ent: key = w
        elif lang == 'ko' and w + '다' in ent: key = w + '다'
        entries = None
        if key: entries = ent[key]
        elif w in red:
            for t in red[w]:
                if t in extra: key, entries = w, extra[t]; break
        if not entries or key in seen: continue
        if lang == 'ko' and key == w and (w + '다') in ent: continue  # 어간만 있는 줄은 -다 항목을 쓴다
        # 품사는 한 단어에 최대 3개, 흔한 품사부터
        entries = sorted(entries, key=lambda e: POS_ORDER.index(e['pos']) if e['pos'] in POS_ORDER else 9)[:2 if lang == 'en' else 3]
        outE = []
        for e in entries:
            ss = []
            for s in e['s'][:3]:
                s = dict(s)
                if lang != 'en' and 'x' in s and 'xt' not in s: s.pop('x')
                ss.append(s)
            o = {'p': e['pos'], 's': ss}
            for a, b in ((('ipa', 'i') if lang == 'en' else ('', '')), ('rom', 'r'), ('kana', 'k')):
                if e.get(a): o[b] = e[a]
            outE.append(o)
        seen.add(key)
        words.append({'w': key, 'n': rank, 'e': outE})
        if len(words) == target: break
    doc = {
        'schema': 1, 'language': lang, 'glossLanguage': 'en',
        'source': f'Wiktionary ({SOURCE[lang]} entries, English edition) via Wiktextract / kaikki.org, enwiktionary dump 2026-10-01',
        'license': 'CC BY-SA 4.0', 'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0/',
        'frequencySource': 'wordfreq (rank = 빈도 순위, n)', 'count': len(words), 'words': words,
    }
    p = f'{OUT}/starter_{lang}.json'
    json.dump(doc, open(p, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    meanings = sum(len(e['s']) for x in words for e in x['e'])
    print(lang, len(words), 'words', meanings, 'senses', os.path.getsize(p) // 1024, 'KB')
