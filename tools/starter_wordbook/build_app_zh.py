"""앱이 내려받는 중국어(간체) 단어장: meanings/zh_ko.txt(직접 쓴 한국어 뜻 · 종류) + 모은 데이터의 품사 · 예문.
사용: build_app_zh.py <zh.jsonl.gz> <cedict.txt.gz> <dist/wordbooks>   결과: <dist/wordbooks>/app/zh-ko/<id>.json 과 목록(개수 · 크기 · sha256) 출력
meanings/zh_ko.txt 한 줄(탭 구분): 종류 단어 병음 뜻. 자주 쓰는 순서."""
import gzip, hashlib, json, os, re, sys
sys.stdout.reconfigure(encoding='utf-8')
SRC, CEDICT, OUT = sys.argv[1:4]
HERE = os.path.dirname(os.path.abspath(__file__))
rows = [l.rstrip('\n').split('\t') for l in open(f'{HERE}/meanings/zh_ko.txt', encoding='utf-8')]
assert all(len(r) == 4 and all(r) for r in rows)
assert len({r[1] for r in rows}) == len(rows)
want = {r[1] for r in rows}
data = {}
for line in gzip.open(SRC, 'rt', encoding='utf-8'):
    x = json.loads(line)
    if x['w'] in want: data[x['w']] = x
SKIP = {(l.split(':')[0], w.strip()) for l in open(f'{HERE}/meanings/skip_examples.txt', encoding='utf-8') if not l.startswith('#') for w in l.split(':', 1)[1].split(',')}
ONE = {'noun': '명사', 'verb': '동사', 'adj': '형용사', 'adv': '부사', 'pron': '대명사', 'conj': '접속사', 'prep': '전치사', 'num': '수사', 'intj': '감탄사'}
# 예문의 영어 번역으로 한 번 더 거른다
BAD_EN = re.compile(r'\b(sex\w*|fuck\w*|shit\w*|kill\w*|murder\w*|dead|die[ds]?|death|rap(e|ed|ist)|war|suicide|naked|whore|bitch|drugs?|gun|bomb\w*|terror\w*|communis\w*|party|taiwan\w*|tibet\w*|hong kong|president|chairman|damn|idiot|stupid|god|jesus)\b', re.I)
BAD = re.compile('杀|死|尸|血|性交|裸|妓|毒|操你|妈的|党|台湾|西藏|新疆|香港|共产|毛泽东|习近平|天安门|战争|枪|炸')


# 예문이 거의 번체라 CC-CEDICT의 번체 → 간체 짝으로 가장 긴 낱말부터 바꾼다
T2S = {}
for line in gzip.open(CEDICT, 'rt', encoding='utf-8'):
    m = re.match(r'(\S+) (\S+) \[', line)
    if m and not line.startswith('#'): T2S.setdefault(m[1], m[2])


def simplify(s):
    out, i = '', 0
    while i < len(s):
        n = next((n for n in range(min(8, len(s) - i), 0, -1) if s[i:i + n] in T2S), 0)
        out += T2S[s[i:i + n]] if n else s[i]
        i += n or 1
    return out


def pos(m, tags):
    """품사가 하나뿐이거나, 적어 둔 뜻의 끝(~다)으로 가를 수 있을 때만 적는다."""
    t = [ONE[x] for x in tags if x in ONE]
    first = m.split(',')[0]
    pred = [x for x in t if x in ('동사', '형용사')]
    if first.endswith('다'): return pred[0] if len(pred) == 1 else None
    rest = [x for x in t if x not in ('동사', '형용사')]
    return rest[0] if len(rest) == 1 else None


def example(w, x):
    if ('zh', w) in SKIP: return None
    for s, *en in x.get('ex') or []:
        s, en = simplify(s.strip()), (en[0] if en else '') or ''
        if not en or BAD_EN.search(en): continue
        # 번체가 섞인 문장은 뺀다: GB2312에는 간체만 있다
        try: s.encode('gb2312')
        except UnicodeEncodeError: continue
        if 6 <= len(s) <= 36 and s[-1] in '。？！' and w in s and not BAD.search(s) and not re.search(r'[가-힣A-Za-z^()（）\[\]…:：-]', s): return s
    return None


BOOKS = {'daily': [], 'news': [], 'business': []}
for b, w, r, m in rows:
    x = data.get(w, {})
    o = {'w': w, 'm': m}
    p = pos(m, x.get('p') or [])
    if p: o['p'] = p
    o['i'] = r
    s = example(w, x)
    if s: o['x'] = s
    BOOKS[b].append(o)
os.makedirs(f'{OUT}/app/zh-ko', exist_ok=True)
for bid, words in BOOKS.items():
    doc = {'schema': 1, 'id': f'zh-{bid}', 'language': 'zh', 'target': 'ko', 'license': 'CC BY-SA 4.0',
           'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0/',
           'source': 'Word order: wordfreq (CC BY-SA 4.0). Pinyin and example sentences: Wiktionary contributors via Wiktextract/kaikki.org, '
                     'CC-CEDICT (CC BY-SA 4.0). Korean meanings and grouping: ScreEn.',
           'count': len(words), 'words': words}
    b = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    open(f'{OUT}/app/zh-ko/{bid}.json', 'wb').write(b)
    print(bid, len(words), len(b), hashlib.sha256(b).hexdigest(), '품사', sum('p' in w for w in words), '예문', sum('x' in w for w in words))
