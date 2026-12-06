"""영어 종류별 단어장: 공개 단어 목록(NGSL 계열, CC BY-SA 4.0) + Wiktextract 뜻.
사용: build_themes.py <작업폴더> <dist/wordbooks>   (작업폴더/data/raw_en_themes.json 은 extract.py en … theme_words.json 결과)"""
import csv, json, os, sys, hashlib
S, OUT = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
BOOKS = [  # id, 이름, 설명, 목록 파일, 표기 출처
    ('daily', '일상 영어', '일상 영어 핵심 단어 (NGSL 1.2)', 'NGSL_12_stats.csv', 'NGSL'),
    ('spoken', '회화 영어', '말하기에서 자주 쓰는 단어 (NGSL-Spoken 1.2)', 'NGSL-Spoken_12_stats.csv', 'NGSL-S'),
    ('toeic', '토익 영어', '토익 시험에 자주 나오는 단어 (TSL 1.2)', 'TSL_12_stats.csv', 'TSL'),
    ('business', '비즈니스 영어', '업무 · 비즈니스 단어 (BSL 1.2)', 'BSL_120_stats.csv', 'BSL'),
    ('academic', '학술 영어', '대학 · 논문 단어 (NAWL 1.2)', 'NAWL_12_stats.csv', 'NAWL'),
]
POS_ORDER = ['noun', 'verb', 'adj', 'adv']
ent = json.load(open(f'{S}/data/raw_en_themes.json', encoding='utf-8'))['entries']
os.makedirs(f'{OUT}/en', exist_ok=True)
files = []
for bid, name, desc, fn, src in BOOKS:
    seen, words = set(), []
    for r in csv.reader(open(f'{HERE}/lists/{fn}', encoding='cp1252', errors='replace')):
        if not r or not r[0].strip(): continue
        w = r[0].strip().lower().lstrip('﻿')
        if w in ('word', 'lemma') or w.endswith('word') and len(w) < 8 and r[1:2] and not r[1].isdigit(): continue
        if w in seen or w not in ent: continue
        seen.add(w)
        es = sorted(ent[w], key=lambda e: POS_ORDER.index(e['pos']) if e['pos'] in POS_ORDER else 9)[:2]
        outE = []
        for e in es:
            o = {'p': e['pos'], 's': [dict(s) for s in e['s'][:3]]}
            if e.get('ipa'): o['i'] = e['ipa']
            outE.append(o)
        words.append({'w': w, 'n': len(words) + 1, 'e': outE})
    doc = {'schema': 2, 'language': 'en', 'id': bid, 'name': name, 'description': desc, 'glossLanguage': 'en',
           'source': 'Wiktionary (English edition) via Wiktextract / kaikki.org, dump 2026-10-01; word list: ' + src + ' by Browne, Culligan & Phillips (newgeneralservicelist.com)',
           'license': 'CC BY-SA 4.0', 'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0/', 'count': len(words), 'words': words}
    b = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    open(f'{OUT}/en/{bid}.json', 'wb').write(b)
    files.append({'language': 'en', 'id': bid, 'name': name, 'description': desc, 'file': f'en/{bid}.json', 'words': len(words), 'bytes': len(b), 'sha256': hashlib.sha256(b).hexdigest()})
    print(bid, len(words), len(b) // 1024, 'KB')
json.dump(files, open(f'{OUT}/_themes_en.json', 'w', encoding='utf-8'), ensure_ascii=False)
