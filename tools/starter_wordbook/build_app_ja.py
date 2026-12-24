"""앱이 내려받는 일본어 단어장: meanings/ja_ko.txt(직접 쓴 한국어 뜻) + 모은 데이터의 품사 · 예문 · 빈도.
사용: build_app_ja.py <ja.jsonl.gz> <dist/wordbooks>   결과: <dist/wordbooks>/app/ja-ko/<id>.json 과 목록(개수 · 크기 · sha256) 출력
meanings/ja_ko.txt 한 줄(탭 구분): 급수(5~1) 단어 읽기 뜻. 급수 안에서는 자주 쓰는 순서."""
import gzip, hashlib, json, os, re, sys
sys.stdout.reconfigure(encoding='utf-8')
SRC, OUT = sys.argv[1:3]
HERE = os.path.dirname(os.path.abspath(__file__))
DAILY = 1500
BAD = re.compile('セックス|エロ|殺|死|自殺|裸|性的|強姦|レイプ|麻薬|爆弾|戦争|暴行|おっぱい|処女|売春|くそ|クソ|馬鹿|バカ|ヒトラー|ナチ|血|銃|奴隷|浮気|天皇|朝鮮|慰安')
rows = [l.rstrip('\n').split('\t') for l in open(f'{HERE}/meanings/ja_ko.txt', encoding='utf-8')]
assert all(len(r) == 4 and all(r) for r in rows)
assert len({r[1] for r in rows}) == len(rows)
want = {r[1] for r in rows}
data = {}
for line in gzip.open(SRC, 'rt', encoding='utf-8'):
    x = json.loads(line)
    if x['w'] in want: data[x['w']] = x


def pos(w, m, tags):
    """단어 꼴과 적어 둔 뜻으로 품사를 하나 고른다. 확실하지 않으면 None(품사를 보이지 않는다)."""
    t = set(tags)
    first = m.split(',')[0]
    if first.endswith('다'):
        if w.endswith('い') and 'adj' in t: return '형용사'
        if w[-1] in 'うくぐすつぬぶむる' and 'verb' in t: return '동사'
        # 데이터에 없는 표기는 꼴로 고른다
        if not t and not first.startswith('~'):
            if w.endswith('い'): return '형용사'
            if w[-1] in 'うくぐすつぬぶむる': return '동사'
    if 'pron' in t: return '대명사'
    if 'num' in t: return '수사'
    if re.fullmatch('[ぁ-んー]+', w):
        for tag, name in (('adv', '부사'), ('conj', '접속사'), ('intj', '감탄사')):
            if tag in t: return name
    if 'adj' in t and not w.endswith('い') and ('noun' not in t or re.search('[함움름쁨임]$', first)): return '형용동사'
    if 'noun' in t: return '명사'
    if 'adv' in t: return '부사'
    if 'adnominal' in t: return '연체사'
    if 'intj' in t: return '감탄사'
    return None


def example(w, x):
    stem = w[:-1] if len(w) > 1 and re.match('[ぁ-ん]', w[-1]) else w
    # 짧은 가나 단어는 다른 말의 일부로 걸리기 쉽다
    if not re.search('[一-龯々]', w) and len(w) < 3: return None
    for s, *_ in x.get('ex') or []:
        s = s.strip()
        if 8 <= len(s) <= 40 and s[-1] in '。？！' and stem in s and not BAD.search(s) and not re.search(r'[가-힣A-Za-z^()（）\[\]…:：-]', s): return s
    return None


def entry(r):
    _, w, k, m = r
    x = data.get(w, {})
    o = {'w': w, 'm': m}
    p = pos(w, m, x.get('p') or [])
    if p: o['p'] = p
    if k != w: o['i'] = k
    s = example(w, x)
    if s: o['x'] = s
    return o


freq = lambda r: data.get(r[1], {}).get('f') or 10 ** 9
BOOKS = {
    'daily': sorted((r for r in rows if r[0] in '543'), key=freq)[:DAILY],
    'n5n4': [r for r in rows if r[0] in '54'],
    'n3': [r for r in rows if r[0] == '3'],
    'n2': [r for r in rows if r[0] == '2'],
    'n1': [r for r in rows if r[0] == '1'],
}
os.makedirs(f'{OUT}/app/ja-ko', exist_ok=True)
for bid, book in BOOKS.items():
    words = [entry(r) for r in book]
    doc = {'schema': 1, 'id': f'ja-{bid}', 'language': 'ja', 'target': 'ko', 'license': 'CC BY-SA 4.0',
           'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0/',
           'source': 'Word lists: Jonathan Waller, JLPT Resources (tanos.co.uk/jlpt, CC BY; not an official JLPT list). '
                     'Example sentences: Wiktionary contributors via Wiktextract/kaikki.org (CC BY-SA 4.0). Korean meanings: ScreEn.',
           'count': len(words), 'words': words}
    b = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    open(f'{OUT}/app/ja-ko/{bid}.json', 'wb').write(b)
    print(bid, len(words), len(b), hashlib.sha256(b).hexdigest(), '품사', sum('p' in w for w in words), '예문', sum('x' in w for w in words))
