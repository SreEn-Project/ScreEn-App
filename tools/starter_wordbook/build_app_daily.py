"""앱이 내려받는 "일상" 단어장(스페인어 등 9개 언어): meanings/<언어>_ko.txt(직접 고른 단어와 한국어 뜻) + 모은 데이터의 발음 · 품사 · 예문 · 빈도.
사용: build_app_daily.py <언어별 jsonl.gz 폴더> <dist/wordbooks>   결과: <dist/wordbooks>/app/<언어>-ko/daily.json 과 목록 출력
meanings 한 줄(탭 구분): 단어 뜻. 파일에는 자주 쓰는 순서로 담고, 빈도가 없는 단어(태국어 전부)는 적은 순서대로 뒤에 둔다."""
import gzip, hashlib, json, os, re, sys
sys.stdout.reconfigure(encoding='utf-8')
SRC, OUT = sys.argv[1:3]
HERE = os.path.dirname(os.path.abspath(__file__))
LANGS = 'es fr de it pt ru vi id th'.split()
SKIP = {(l.split(':')[0], w.strip()) for l in open(f'{HERE}/meanings/skip_examples.txt', encoding='utf-8') if not l.startswith('#') for w in l.split(':', 1)[1].split(',')}
ONE = {'noun': '명사', 'verb': '동사', 'adj': '형용사', 'adv': '부사', 'pron': '대명사', 'conj': '접속사', 'prep': '전치사', 'num': '수사', 'intj': '감탄사'}
NUMBERS = set('하나 둘 셋 넷 다섯 여섯 일곱 여덟 아홉 열 스물 백 천 백만'.split())
# "~ㄴ"으로 끝나지만 꾸미는 말이 아닌 뜻
NOUN_N = set('신 돈 눈 시간 순간 공간 계단 수건 양말 남편 어른 사촌 휴대폰 신문 왜냐하면 백만 천 외국인 인간 시민 군인 의견 물건 조건 사건 정원 직원 회원 구성원 부분 대부분'.split())
# 예문의 영어 번역으로 학습용에 맞지 않는 문장을 거른다
BAD = re.compile(r'\b(sex\w*|fuck\w*|shit\w*|kill\w*|murder\w*|dead|die[ds]?|death|nazi\w*|hitler|rap(e|ed|ist)|war|suicide|penis|vagina|breasts?|naked|whore|bitch|ass|asshole|drunk|drugs?|gun|bomb\w*|terror\w*|jews?|islam\w*|muslims?|communis\w*|stalin|putin|trump|president|corpse|blood\w*|damn|hell|idiot|stupid|slave\w*|abortion|prostitut\w*|god|allah|jesus|christ)\b', re.I)


def pos(m, tags):
    t = [ONE[x] for x in tags if x in ONE]
    first = re.sub(r'\([^)]*\)', '', m.split(',')[0]).strip()
    if first.endswith('다'): return '동사' if '동사' in t else None
    if '형용사' in t and first not in NOUN_N and (first.endswith('의') or '가' <= first[-1] <= '힣' and (ord(first[-1]) - 0xAC00) % 28 == 4): return '형용사'
    number = first in NUMBERS
    if number and '수사' in t: return '수사'
    rest = [x for x in t if x not in ('동사', '형용사', '수사')]
    return rest[0] if len(rest) == 1 else None


def example(lang, w, x):
    if (lang, w) in SKIP: return None
    for s, *en in x.get('ex') or []:
        s, en = s.strip(), (en[0] if en else '') or ''
        if not (10 <= len(s) <= 70 and s[-1] in '.?!' and en) or BAD.search(en): continue
        if re.search(r'[가-힣()\[\]…/:"«»„“”=]|\.\.', s): continue
        if re.search(r'(?<!\w)' + re.escape(w) + r'(?!\w)', s, re.I) and s[0].isupper(): return s
    return None


for i, lang in enumerate(LANGS):
    rows = [l.rstrip('\n').split('\t') for l in open(f'{HERE}/meanings/{lang}_ko.txt', encoding='utf-8')]
    assert all(len(r) == 2 and all(r) for r in rows)
    assert len({r[0] for r in rows}) == len(rows)
    want, data = {r[0] for r in rows}, {}
    for line in gzip.open(f'{SRC}/{lang}.jsonl.gz', 'rt', encoding='utf-8'):
        x = json.loads(line)
        if x['w'] in want: data[x['w']] = x
    rows.sort(key=lambda r: data.get(r[0], {}).get('f') or 10 ** 9)
    words = []
    for w, m in rows:
        x = data.get(w, {})
        o = {'w': w, 'm': m}
        p = pos(m, x.get('p') or [])
        if p: o['p'] = p
        if x.get('ipa'): o['i'] = x['ipa']
        s = example(lang, w, x)
        if s: o['x'] = s
        words.append(o)
    doc = {'schema': 1, 'id': f'{lang}-daily', 'language': lang, 'target': 'ko', 'license': 'CC BY-SA 4.0',
           'licenseUrl': 'https://creativecommons.org/licenses/by-sa/4.0/',
           'source': 'Pronunciations and example sentences: Wiktionary contributors via Wiktextract/kaikki.org (CC BY-SA 4.0). '
                     'Word order: wordfreq (CC BY-SA 4.0). Word selection and Korean meanings: ScreEn.',
           'count': len(words), 'words': words}
    b = json.dumps(doc, ensure_ascii=False, separators=(',', ':')).encode('utf-8')
    os.makedirs(f'{OUT}/app/{lang}-ko', exist_ok=True)
    open(f'{OUT}/app/{lang}-ko/daily.json', 'wb').write(b)
    print(lang, len(words), len(b), hashlib.sha256(b).hexdigest(), '품사', sum('p' in w for w in words), '발음', sum('i' in w for w in words), '예문', sum('x' in w for w in words))
