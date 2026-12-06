"""build.py가 만든 starter_<언어>.json을 구분(기초 1000 / 일반 3000 / 확장)별 파일 + index.json으로 나눈다.
사용: split_tiers.py <dist/wordbooks>   (구분 기준은 빈도순 단어 수. 시험 등급이 확인되면 바꾼다)"""
import json, os, hashlib, glob, sys
src = sys.argv[1]
TIERS = [('basic', '기초', 1000), ('general', '일반', 3000), ('extended', '확장', 10**9)]
files = []
for p in sorted(glob.glob(src + '/starter_*.json')):
    d = json.load(open(p, encoding='utf-8')); lang = d['language']
    os.makedirs(f'{src}/{lang}', exist_ok=True)
    lo = 0
    for tid, name, hi in TIERS:
        ws = d['words'][lo:hi]
        if not ws: break
        doc = {k: v for k, v in d.items() if k not in ('words', 'count')}
        doc.update({'tier': tid, 'count': len(ws), 'words': ws})
        b = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
        open(f'{src}/{lang}/{tid}.json', 'wb').write(b)
        files.append({'language': lang, 'tier': tid, 'tierName': name, 'file': f'{lang}/{tid}.json', 'words': len(ws), 'bytes': len(b), 'sha256': hashlib.sha256(b).hexdigest()})
        lo = hi
    os.remove(p)
json.dump({'schema': 2, 'version': '2026-12-07', 'license': 'CC BY-SA 4.0', 'glossLanguage': 'en', 'files': files}, open(src + '/index.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
