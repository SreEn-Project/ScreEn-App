"""Wiktextract(JSONL) -> 후보 단어의 정리된 항목. 사용: extract.py <lang> <dump.jsonl> <out.json> [extra_words.json]"""
import json, sys
sys.stdout.reconfigure(encoding='utf-8')
lang, dump, out = sys.argv[1:4]
import os
S = os.environ.get('STARTER_WORKDIR', '.')  # data/candidates.json 이 있는 작업 폴더
cand = json.load(open(S + '/data/candidates.json', encoding='utf-8'))[lang]
want = set(cand)
if lang == 'ko':
    want |= {w + '다' for w in cand}
extra = set(json.load(open(sys.argv[4], encoding='utf-8'))) if len(sys.argv) > 4 else set()
want |= extra

KEEP_POS = {'noun','verb','adj','adv','pron','prep','conj','intj','num','det','postp','classifier','adv_phrase'}
BAD_TAGS = {'obsolete','archaic','rare','dated','historical','misspelling','vulgar','offensive','derogatory','slur','nonstandard','proscribed','ethnic slur','form-of','alt-of','abbreviation','initialism','acronym','clipping','ellipsis','error-lemma','uncommon','neologism'}
def sense_ok(s):
    tags = set(s.get('tags', [])) | set(s.get('raw_tags', []))
    if tags & BAD_TAGS: return False
    if s.get('form_of') or s.get('alt_of'): return False
    if not s.get('glosses'): return False
    g = s['glosses'][-1].lower()
    return not g.startswith(('alternative ', 'misspelling of', 'obsolete ', 'archaic ', 'eye dialect', 'nonstandard ', 'plural of', 'past tense of', 'present participle of', 'third-person singular', 'superseded spelling', 'dated form', 'synonym of', 'abbreviation of', 'initialism of', 'acronym of', 'clipping of', 'ellipsis of', 'diminutive of', 'comparative form', 'superlative form', 'simple past'))

def clean(t): return ' '.join(t.split())

def pron(d):
    ipa = None
    for s in d.get('sounds', []):
        if 'ipa' in s and ipa is None: ipa = s['ipa']
    rom = None
    for f in d.get('forms', []):
        if 'romanization' in f.get('tags', []) and rom is None: rom = f.get('form')
    if lang == 'zh':
        for x in d.get('sounds', []):
            t = x.get('tags', [])
            if 'zh_pron' in x and 'Pinyin' in t and 'Standard' in t and rom is None: rom = x['zh_pron'].split(' (')[0]
    ja = None
    if lang == 'ja':
        for h in d.get('head_templates', []):
            r = h.get('args', {}).get('1')
            if r and any(0x3040 <= ord(c) <= 0x30ff for c in r): ja = r.replace('.', ''); break
    return ipa, rom, ja

res, redirects = {}, {}
n = 0
for line in open(dump, encoding='utf-8'):
    n += 1
    if '"word": "' not in line: continue
    d = json.loads(line)
    w = d['word']
    if w not in want or d.get('pos') not in KEEP_POS: continue
    senses = []
    trs = [t for t in d.get('translations', []) if t.get('lang_code') == 'ko' and t.get('word')]
    for s in d['senses']:
        if not sense_ok(s):
            fo = (s.get('form_of') or s.get('alt_of') or [])
            if fo and lang == 'zh': redirects.setdefault(w, set()).add(fo[0]['word'])
            continue
        g = clean(s['glosses'][-1])
        if len(g) > 140: g = g[:137].rstrip() + '…'
        item = {'g': g}
        for ex in s.get('examples', []):
            t = clean(ex.get('text', ''))
            if 3 <= len(t) <= 120 and ex.get('type', 'example') == 'example':
                item['x'] = t
                tr = clean(ex.get('translation', '') or ex.get('english', ''))
                if tr and len(tr) <= 140: item['xt'] = tr
                break
        sk = [t['word'] for t in trs if t.get('sense') and (t['sense'] == s['glosses'][-1] or s['glosses'][-1].startswith(t['sense']) or t['sense'].startswith(s['glosses'][-1][:30]))]
        if sk: item['ko'] = list(dict.fromkeys(sk))[:3]
        senses.append(item)
        if len(senses) == 4: break
    if not senses: continue
    if not any('ko' in x for x in senses) and trs and lang == 'en':
        senses[0]['ko'] = list(dict.fromkeys(t['word'] for t in trs))[:3]
    ipa, rom, kana = pron(d)
    e = {'pos': d['pos'], 's': senses}
    if ipa: e['ipa'] = ipa
    if rom: e['rom'] = rom
    if kana: e['kana'] = kana
    res.setdefault(w, []).append(e)
json.dump({'entries': res, 'redirects': {k: sorted(v) for k, v in redirects.items()}}, open(out, 'w', encoding='utf-8'), ensure_ascii=False)
print(lang, 'lines', n, 'words', len(res), 'redirects', len(redirects))
