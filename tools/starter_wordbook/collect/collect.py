"""받은 원본(.word-data)을 언어별 단어 표로 정리한다. 사용: collect.py <원본폴더> <krdict|kowikt|enwikt 언어코드…>
결과: <원본폴더>/parts/<단계>_<언어>.json.gz"""
import sys,os,re,json,gzip,zipfile,collections as C
from multiprocessing import Pool
W=sys.argv[1]; P=W+'/parts'; os.makedirs(P,exist_ok=True)
KR={'영어':'en','일본어':'ja','중국어':'zh','프랑스어':'fr','스페인어':'es','러시아어':'ru','베트남어':'vi','타이어':'th','인도네시아어':'id','아랍어':'ar','몽골어':'mn'}
EN={'en':'English','zh':'Chinese','es':'Spanish','fr':'French','ru':'Russian','it':'Italian','pt':'Portuguese','de':'German','ko':'Korean','ja':'Japanese','vi':'Vietnamese','id':'Indonesian','th':'Thai'}
KPOS={'명사':'noun','의존 명사':'noun','동사':'verb','보조 동사':'verb','형용사':'adj','보조 형용사':'adj','관형사':'adj','부사':'adv','감탄사':'intj','대명사':'pron','수사':'num'}
NOEQ=re.compile(r'^\(.*\)$|no equivalent|нет эквивалента|无对应|無対応|対訳語無し|không có từ tương ứng|sin equivalente|terme équivalent',re.I)
def save(n,o):
    with gzip.open(f'{P}/{n}.json.gz','wt',encoding='utf-8',compresslevel=3) as f: json.dump(o,f,ensure_ascii=False)
def L(x): return x if isinstance(x,list) else ([] if x is None else [x])
def ft(o): return [(f.get('att'),f.get('val') or '') for f in L(o.get('feat'))]
def kr_one(n):
    d=json.loads(zipfile.ZipFile(W+'/krdict/krdict-json.zip').read(n).decode('utf-8','replace'),strict=False)
    out=[]; st=C.Counter()
    for e in L(d['LexicalResource']['Lexicon']['LexicalEntry']):
        f=dict(ft(e)); st['표제어']+=1
        w=[v for l in L(e.get('Lemma')) for a,v in ft(l) if a=='writtenForm']
        lv=f.get('vocabularyLevel',''); st['등급 '+(lv or '없음')]+=1
        if not w or f.get('lexicalUnit')!='단어': continue
        pos=KPOS.get(f.get('partOfSpeech'),'')
        for i,s in enumerate(L(e.get('Sense'))):
            st['뜻']+=1; st['예문 있는 뜻']+=bool(s.get('SenseExample'))
            for q in L(s.get('Equivalent')):
                g=dict(ft(q)); l=KR.get(g.get('language')); lem=g.get('lemma','')
                if not l or not lem.strip() or NOEQ.search(lem.strip()): continue
                for j,t in enumerate(re.split(r'[;,，。、；،]',lem)):
                    t=t.strip()
                    if l=='en': ks=[re.sub(r'^(to|a|an|the|be|being) ','',t.lower())]
                    elif l=='ja':
                        m=re.match(r'(.*?)【(.*?)】',t); ks=re.split('[・･]',m[2]) if m else [t]
                    elif l=='fr': ks=[re.sub(r"^(un|une|le|la|les|se) |^(l'|s')",'',t.lower())]
                    elif l=='es': ks=[re.sub(r'^(el|la|los|las|un|una) ','',t.lower())]
                    else: ks=[t.lower() if l in('ru','vi','id') else t]
                    for k in ks:
                        if k: out.append((l,k,w[0],pos,lv,j,i))
    return out,st
BAD={'obsolete','archaic','rare','dated','historical','misspelling','vulgar','offensive','derogatory','slur','ethnic slur','nonstandard','proscribed','form-of','alt-of','abbreviation','initialism','acronym','clipping','ellipsis','uncommon','neologism'}
KEEP={'noun','verb','adj','adv','pron','prep','conj','intj','num','det','postp','classifier','phrase','prep_phrase','adv_phrase'}
SKIP=('alternative ','misspelling of','obsolete ','archaic ','eye dialect','nonstandard ','plural of','synonym of','abbreviation of','initialism of','acronym of','clipping of','ellipsis of','superseded spelling','dated form')
def cl(t): return ' '.join(t.split())
def row(d,lang,ko):
    ss=[]; tr=[t for t in d.get('translations',[]) if (t.get('lang_code') or t.get('code'))=='ko' and t.get('word')] if lang=='en' and not ko else []
    for s in d.get('senses',[]):
        if set(s.get('tags',[]))&BAD or s.get('form_of') or s.get('alt_of') or not s.get('glosses'): continue
        g=cl(s['glosses'][-1])
        if not g or g.lower().startswith(SKIP): continue
        it={'g':g[:160]}
        for x in s.get('examples',[]):
            t=cl(x.get('text','')); 
            if 3<=len(t)<=120 and x.get('type','example')=='example':
                y=cl(x.get('translation','') or x.get('english',''))
                if ko or lang=='en' or y: it['x']=t; it.update({'xt':y} if y else {}); break
        ss.append(it)
        if len(ss)==5: break
    if not ss: return
    o={'p':d.get('pos',''),'s':ss}
    for s in d.get('sounds',[]):
        if 'ipa' in s and 'i' not in o: o['i']=s['ipa']
        if lang=='zh' and 'r' not in o and 'zh_pron' in s and {'Pinyin','Standard'}<=set(s.get('tags',[])): o['r']=s['zh_pron'].split(' (')[0]
    if tr: o['ko']=list(dict.fromkeys(t['word'] for t in tr))[:5]
    return o
def en_one(l):
    o=C.defaultdict(list); n=0
    with gzip.open(f'{W}/kaikki-en/{EN[l]}.jsonl.gz','rb') as f:
        for b in f:
            n+=1
            # 활용형만 있는 줄은 풀지 않고 넘긴다
            if b.count(b'"glosses"') and b.count(b'"form_of"')>=b.count(b'"glosses"'): continue
            d=json.loads(b)
            if d.get('pos') not in KEEP: continue
            r=row(d,l,False)
            if r: o[d['word']].append(r)
    save('enwikt_'+l,o); return l,n,len(o)
if __name__=='__main__':
    sys.stdout.reconfigure(encoding='utf-8'); m=sys.argv[2]
    if m=='krdict':
        R=C.defaultdict(lambda:C.defaultdict(list)); st=C.Counter()
        ns=zipfile.ZipFile(W+'/krdict/krdict-json.zip').namelist()
        with Pool(4) as p:
            for o,s in p.imap(kr_one,ns):
                st+=s
                for l,k,*x in o: R[l][k].append(x)
        for l in R: save('krdict_'+l,R[l])
        print(dict(st)); print({l:len(v) for l,v in R.items()})
    elif m=='kowikt':
        R=C.defaultdict(lambda:C.defaultdict(list))
        with gzip.open(W+'/kaikki-ko/ko-extract.jsonl.gz','rb') as f:
            for b in f:
                d=json.loads(b); l='th' if d.get('lang')=='타이어' else d.get('lang_code')
                if not l or 'word' not in d or d.get('pos') in('name','character','symbol','punct','suffix','prefix','affix'): continue
                r=row(d,l,True)
                if r: R[l][d['word']].append(r)
        for l in list(EN)+['ar','mn']: save('kowikt_'+l,R[l])
        print({l:len(R[l]) for l in list(EN)+['ar','mn']})
    else:
        with Pool(4) as p:
            for r in p.imap_unordered(en_one,sys.argv[3:]): print(*r,flush=True)
