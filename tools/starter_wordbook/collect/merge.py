"""parts/ 를 언어별 단어 표 하나로 합친다: out/<언어>.jsonl.gz. 사용: merge.py <원본폴더> <wordfreq 설치 폴더> [언어…]"""
import sys,os,re,json,gzip,csv,tarfile,unicodedata,collections as C
from multiprocessing import Pool
W=sys.argv[1]; O=W+'/out'
sys.path.insert(0,sys.argv[2])
INF=re.compile(r'(복수형|단수형|변화형|과거형|과거 ?분사|현재 ?분사|활용형|비교급|최상급|여성형|남성형|이형태|철자|약자|준말|옛말|\(폐어\)|동명사|현재형|3인칭)')
PM={'noun':'noun','verb':'verb','adj':'adj','adv':'adv','pron':'pron','num':'num','intj':'intj'}
LV={'초급':3,'중급':2,'고급':1}
def ld(n):
    p=f'{W}/parts/{n}.json.gz'
    return json.load(gzip.open(p,'rt',encoding='utf-8')) if os.path.exists(p) else {}
def nk(t): return re.sub(r'(하다|되다|시키다|적|의|한)$','',re.sub(r'[\s.()~\-]','',t))
def go(l):
    kr,kw,ew=ld('krdict_'+l),ld('kowikt_'+l),ld('enwikt_'+l)
    low=C.defaultdict(list)
    for w in set(ew)|set(kw): low[w.lower()].append(w)
    jm,ce={},{}
    if l=='ja':
        t=tarfile.open(W+'/jmdict/jmdict-eng.json.tgz'); j=json.load(t.extractfile(t.getmembers()[0]))
        for x in j['words']:
            ks=x['kanji'] or x['kana']
            v=([k['text'] for k in x['kana']][:2],[g['text'] for s in x['sense'][:3] for g in s['gloss'][:2]],any(k.get('common') for k in ks+x['kana']))
            for k in ks: jm.setdefault(k['text'],v)
            if x['kanji'] and any('uk' in s['misc'] for s in x['sense']):
                for k in x['kana']: jm.setdefault(k['text'],v)
    if l=='zh':
        for b in gzip.open(W+'/cedict/cedict.txt.gz','rt',encoding='utf-8'):
            m=re.match(r'(\S+) (\S+) \[(.*?)\] /(.*)/',b)
            if m and not m[3][:1].isupper(): ce.setdefault(m[2],(m[3],m[4].split('/')[:4],m[1]))
        tr2s={v[2]:k for k,v in ce.items()}
    from wordfreq import top_n_list,available_languages
    fr={}
    if l in available_languages(): fr={w:i+1 for i,w in enumerate(top_n_list(l,100000))}
    heads=set(ew)|set(kw)|set(jm)|set(ce)
    if l=='zh': heads={tr2s.get(h,h) for h in heads}
    st=C.Counter(); os.makedirs(O,exist_ok=True); f=gzip.open(f'{O}/{l}.jsonl.gz','wt',encoding='utf-8',compresslevel=5)
    for w in sorted(heads,key=lambda w:(fr.get(w.lower(),10**9),w)):
        if len(w)>40 or (w[:1].isupper() and l not in('de',) and w.lower() in heads): continue
        alt=[w]+([ce[w][2]] if w in ce and ce[w][2]!=w else [])
        E=[e for a in alt for e in ew.get(a,[])]; K=[e for a in alt for e in kw.get(a,[])]
        pos={e['p'] for e in E}|{e['p'] for e in K if e['p']!='unknown'}
        ko1=[]
        for e in K:
            for s in e['s']:
                if not INF.search(s['g']): ko1.append(s['g'].rstrip('.'))
        g={}
        for a in alt+[w.lower()]:
            for k,p,lv,j,i in kr.get(a,[]):
                ok=not p or not pos or PM.get(p) in pos
                g[k]=max(g.get(k,(0,0)),(3*ok+LV.get(lv,0)+2*(j==0)+(i==0),ok))
        s1=' '.join(nk(x) for x in ko1)
        ko2=sorted(((v[0]+(5 if len(nk(k))>1 and nk(k) in s1 else 0),k,v[1]) for k,v in g.items()),key=lambda t:-t[0])
        ko3=[x for e in E for x in e.get('ko',[])]
        srcs=bool(ko1)+bool(ko2)+bool(ko3)
        agree=any(s>=5+3 and len(nk(k))>1 and nk(k) in s1 for s,k,_ in ko2) or bool({nk(x) for x in ko3}&{nk(k) for _,k,_ in ko2[:6]}) or any(nk(x) and nk(x) in s1 for x in ko3)
        en=[s['g'] for e in E for s in e['s'][:3]][:6] or (jm[w][1] if w in jm else []) or (ce[w][1] if w in ce else [])
        if not(ko1 or ko2 or ko3 or en): continue
        ex=[[s['x'],s.get('xt','')] for e in E+K for s in e['s'] if 'x' in s][:3]
        r={'w':w,'p':sorted(pos)}
        pr=next((e['i'] for e in E+K if e.get('i')),None); rd=(jm[w][0][0] if w in jm else None) or (ce[w][0] if w in ce else None) or next((e['r'] for e in E if e.get('r')),None)
        if pr: r['ipa']=pr
        if rd: r['r']=rd
        fq=fr.get(w.lower()); 
        if fq: r['f']=fq
        if ko1: r['ko']=ko1[:5]
        if ko2: r['ko_kr']=[k for _,k,_ in ko2[:6]]
        if ko3: r['ko_tr']=ko3[:5]
        if en: r['en']=en
        if ex: r['ex']=ex
        r['ok']=int(agree)
        f.write(json.dumps(r,ensure_ascii=False,separators=(',',':'))+'\n')
        hk=bool(ko1 or ko2 or ko3); st['단어']+=1; st['한국어 뜻']+=hk; st['둘 이상 일치']+=bool(agree)
        pp=bool(pr or rd); st['뜻+예문+발음']+=hk and bool(ex) and pp; st['뜻+발음']+=hk and pp
        if fq and fq<=30000: st['자주(3만)']+=1; st['자주+한국어']+=hk; st['자주+다갖춤']+=hk and bool(ex) and pp
        if w in jm and jm[w][2]: st['JMdict 상용']+=1; st['상용+한국어']+=hk
    f.close(); return l,dict(st),os.path.getsize(f'{O}/{l}.jsonl.gz')//1024
if __name__=='__main__':
    sys.stdout.reconfigure(encoding='utf-8')
    with Pool(4) as p:
        for x in p.imap_unordered(go,sys.argv[3:] or ['en','zh','ja','es','fr','ru','de','it','pt','vi','id','th'],chunksize=1): print(*x,flush=True)
