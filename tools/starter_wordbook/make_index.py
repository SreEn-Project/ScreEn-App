"""dist/wordbooks의 단어장 파일을 훑어 index.json(단어장 목록 · 크기 · sha256)을 만든다. 사용: make_index.py <dist/wordbooks>"""
import json, glob, hashlib, os, sys
src = sys.argv[1]
NAMES = {'common': '자주 쓰는 단어'}
books = []
for p in sorted(glob.glob(src + '/*/*.json')):
    b = open(p, 'rb').read(); d = json.loads(b)
    bid = os.path.splitext(os.path.basename(p))[0]
    d_id = d.get('id', bid)
    d['id'] = d_id
    books.append({'language': d['language'], 'id': d_id, 'name': d.get('name') or NAMES.get(d_id, d_id), 'description': d.get('description', '빈도 상위 단어 (wordfreq)'),
                  'file': os.path.relpath(p, src).replace(os.sep, '/'), 'words': d['count'], 'bytes': len(b), 'sha256': hashlib.sha256(b).hexdigest()})
json.dump({'schema': 3, 'version': '2026-12-07', 'license': 'CC BY-SA 4.0', 'glossLanguage': 'en', 'books': books}, open(src + '/index.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
for b in books: print(b['file'], b['name'], b['words'], b['bytes'] // 1024, 'KB')
