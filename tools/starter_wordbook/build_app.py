"""앱이 내려받는 단어장 파일: dist/wordbooks/en/<id>.json(영어 풀이) + meanings/en_ko.txt(직접 쓴 한국어 뜻).
사용: build_app.py <dist/wordbooks>   결과: <dist/wordbooks>/app/en-ko/<id>.json 과 목록(개수 · 크기 · sha256) 출력
meanings/en_ko.txt 한 줄: "단어 품사 뜻" (품사: n v a d p c r i t m x)"""
import hashlib, json, os, re, sys
sys.stdout.reconfigure(encoding='utf-8')
OUT = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
BOOKS = ['daily', 'spoken', 'toeic', 'business', 'academic']
POS = {'n': ('명사', {'noun'}), 'v': ('동사', {'verb'}), 'a': ('형용사', {'adj'}), 'd': ('부사', {'adv'}), 'p': ('전치사', {'prep'}),
       'c': ('접속사', {'conj'}), 'r': ('대명사', {'pron'}), 'i': ('감탄사', {'intj'}), 't': ('한정사', {'det', 'article'}), 'm': ('수사', {'num'}), 'x': ('조동사', {'verb'})}
# 학습용으로 맞지 않는 예문을 거른다
BAD = re.compile(r'\b(sex\w*|fuck\w*|shit\w*|kill\w*|murder\w*|rap(e|ed|ist)|nude|naked|whore|bitch\w*|damn\w*|drunk\w*|penis|breasts?|nazi\w*|suicid\w*|slaves?|god|jesus|nigg\w*|porn\w*|hell|ass|gay|terroris\w*|bomb\w*|drugs?|die[ds]?|dead|blood\w*|gun|guns|shot|muslims?|jews?|hitler|trump|obama|putin)\b', re.I)
ko = {}
for line in open(f'{HERE}/meanings/en_ko.txt', encoding='utf-8'):
    m = re.match(r'(.+?) ([nvadpcritmx]) (.+)$', line.rstrip('\n'))
    assert m, line
    assert m[1] not in ko, line
    ko[m[1]] = (m[2], m[3])


def example(w, senses):
    """그 품사의 첫 뜻에 달린 예문만 쓴다. 뒤쪽 뜻의 예문은 적어 둔 한국어 뜻과 어긋나기 쉽다."""
    x = (senses[0].get('x') or '').strip() if senses else ''
    stem = w[:-1] if len(w) > 3 and w[-1] in 'ey' else w
    if not 12 <= len(x) <= 100 or BAD.search(x) or not x[:1].isupper() or x[-1:] not in '.?!': return None
    if not re.search(r'\b' + re.escape(stem), x, re.I) or re.search(r'[\[\]…]|\.\.\.|\b1[0-8]\d\d\b|thou\b|thee\b|hath\b', x): return None
    return x


os.makedirs(f'{OUT}/app/en-ko', exist_ok=True)
for bid in BOOKS:
    d = json.load(open(f'{OUT}/en/{bid}.json', encoding='utf-8'))
    words = []
    for e in d['words']:
        code, mean = ko[e['w']]
        name, tags = POS[code]
        same = [x for x in e['e'] if x['p'] in tags]
        ipa = next((x['i'] for x in same + e['e'] if x.get('i')), None)
        o = {'w': e['w'], 'p': name, 'm': mean}
        if ipa: o['i'] = ipa
        x = example(e['w'], same[0]['s']) if same else None
        if x: o['x'] = x
        words.append(o)
    doc = {'schema': 1, 'id': f'en-{bid}', 'language': 'en', 'target': 'ko', 'license': d['license'], 'licenseUrl': d['licenseUrl'],
           'source': d['source'], 'count': len(words), 'words': words}
    b = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    open(f'{OUT}/app/en-ko/{bid}.json', 'wb').write(b)
    print(bid, len(words), len(b), hashlib.sha256(b).hexdigest(), '예문', sum('x' in w for w in words), '발음', sum('i' in w for w in words))
