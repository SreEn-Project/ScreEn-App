import json,csv,re,random,sys,collections as C
sys.stdout.reconfigure(encoding='utf-8'); random.seed(11)
R=json.load(open('data/krrev2.json',encoding='utf-8'))
PM={'noun':{'명사','의존 명사','수사'},'verb':{'동사'},'adj':{'형용사','관형사'},'adv':{'부사'},'pron':{'대명사'},'num':{'수사','관형사'},'intj':{'감탄사'},'det':{'관형사'},'conj':{'부사'},'prep':{'조사','명사','부사'}}
LV={'초급':3,'중급':2,'고급':1}
FUNC={'prep','pron','det','conj','num','postp'}
cefr={}; cpos=C.defaultdict(set); CP={'noun':'noun','verb':'verb','adjective':'adj','adverb':'adv'}
for f in('cefrj','octanove'):
    for r in csv.DictReader(open(f'web/data/{f}.csv',encoding='utf-8-sig')):
        for h in r['headword'].lower().split('/'): (cefr.setdefault(h,r['CEFR']), cpos[h].add(CP.get(r['pos'],'x')))
def cands(l,w,pos,wk=()):
    g={}
    for ko,p,lv,j,i,df in R[l].get(w,[]):
        ok=any(p in PM.get(x,()) for x in pos) if pos else True
        s=3*ok+LV.get(lv,0)+2*(j==0)+(i==0)+(4 if n(ko) in wk else 0)+(2 if l=='en' and any(p in PM.get(x,()) for x in cpos.get(w,())) else 0)
        x=g.setdefault(ko,[0,False,False,df]); 
        if s>x[0]: x[0]=s; x[3]=df
        x[1]|=ok; x[2]|=bool(ok and lv)
    return sorted(((k,*v) for k,v in g.items()),key=lambda t:-t[1])
def n(t): return re.sub(r'(하다|되다|시키다)$','',re.sub(r'[\s\-()]','',t))
def grade(c,ex,pr,agree):
    if not c: return 'C'
    strong=c[0][3] or agree
    if strong and ex and pr: return 'A'
    return 'B'
books={}
for b in('daily','spoken','toeic','business','academic'):
    books[b]=json.load(open(f'data/en_{b}.json',encoding='utf-8'))['words']
allw={}; agree=C.Counter(); samp=[]
print('== 영어'); 
for b,ws in books.items():
    c=C.Counter(); miss=C.Counter()
    for x in ws:
        w=x['w']; pos={e['p'] for e in x['e']}
        ex=any('x' in s for e in x['e'] for s in e['s']); pr=any(e.get('i') for e in x['e'])
        ko=[k for e in x['e'] for s in e['s'] for k in s.get('ko',[])]
        cd=cands('en',w,pos); ag=None; cr=cands('en',w,pos,{n(k) for k in ko})
        if ko and cd:
            ag=bool({n(k) for k in ko}&{n(t[0]) for t in cd[:5]}); 
        g='D' if pos<=FUNC or len(w)<2 else grade(cd,ex,pr,ag)
        c[g]+=1; miss['예문']+=ex; miss['발음']+=pr; miss['한국어']+=bool(cd); miss['강한뜻']+=bool(cd and (cd[0][3] or ag))
        if w not in allw:
            allw[w]=(g,cefr.get(w,'없음'),[t[0] for t in cr[:4]],b)
            if ag is not None: agree[ag]+=1
    N=len(ws); print(b,N,dict(sorted(c.items())),{k:f'{100*v//N}%' for k,v in miss.items()})
print('합계 고유',len(allw),C.Counter(v[0] for v in allw.values()))
print('위키낱말 한국어와 상위5 일치',dict(agree))
t=C.defaultdict(C.Counter)
for v in allw.values(): t[v[1]][v[0]]+=1
for k in sorted(t): print('CEFR',k,dict(sorted(t[k].items())))
for g in 'ABC':
    s=[k for k,v in allw.items() if v[0]==g]; print('--',g); 
    for k in random.sample(s,60 if g=='A' else 25): print(' ',k,'→',', '.join(allw[k][2]))

print('== 일본어')
J=json.load(open('data/raw_ja_jlpt.json',encoding='utf-8'))['entries']
ga={}
for lv in(5,4,3,2,1):
    c=C.Counter(); m=C.Counter(); rows=list(csv.DictReader(open(f'web/data/n{lv}.csv',encoding='utf-8-sig')))
    for r in rows:
        w=r['expression']; es=J.get(w,[]); pos={e['pos'] for e in es}
        ex=any('x' in s and 'xt' in s for e in es for s in e['s']); cd=cands('ja',w,pos); kana=False
        g=grade(cd,ex,bool(r['reading']),None) 
        c[g]+=1; m['예문']+=ex; m['읽기']+=bool(r['reading']); m['한국어']+=bool(cd); m['강한뜻']+=bool(cd and cd[0][3])
        ga.setdefault(w,(g,lv,[t[0] for t in cd[:4]],r['reading'],r['meaning'],ex)); c['고유']+=0
    N=len(rows); print('N',lv,N,dict(sorted(c.items())),{k:f'{100*v//N}%' for k,v in m.items()})
for g in 'AB':
    s=[k for k,v in ga.items() if v[0]==g]; print('--',g,len(s))
    for k in random.sample(s,35): print(' ',k,'→',', '.join(ga[k][2]))

print('JA 고유',len(ga),C.Counter(v[0] for v in ga.values()))
G={'A':'A 학습 가능 후보','B':'B 보완 필요','C':'C 한국어 뜻 없음','D':'D 제외(기능어)'}
NM={'daily':'일상','spoken':'회화','toeic':'토익','business':'비즈니스','academic':'학술'}
inb=C.defaultdict(list); info={}
for b,ws in books.items():
    for x in ws:
        inb[x['w']].append(NM[b]); info[x['w']]=x
def en_row(w,v):
    x=info[w]; ex=next((s['x'] for e in x['e'] for s in e['s'] if 'x' in s),''); pr=next((e['i'] for e in x['e'] if e.get('i')),'')
    return ['영어',w,pr,'/'.join(dict.fromkeys(e['p'] for e in x['e'])),', '.join(v[2]),x['e'][0]['s'][0]['g'],ex,v[1],' · '.join(inb[w]),G[v[0]]]
with open('data/word_quality.csv','w',encoding='utf-8-sig',newline='') as f:
    o=csv.writer(f); o.writerow(['언어','단어','발음/읽기','품사','한국어 뜻(자동, 검수 전)','영어 뜻','예문','난이도','단어장 종류','품질 등급'])
    for w,v in allw.items(): o.writerow(en_row(w,v))
    for w,v in ga.items():
        es=J.get(w,[]); ex=next((s['x'] for e in es for s in e['s'] if 'x' in s and 'xt' in s),'')
        o.writerow(['일본어',w,v[3],'/'.join(dict.fromkeys(e['pos'] for e in es)),', '.join(v[2]),v[4],ex,f'N{v[1]}','JLPT(참고용)',G[v[0]]])
for l,g in (('en',allw),('ja',ga)):
    print(l,'B 이유', C.Counter(('예문없음' if not (v[5] if l=='ja' else any('x' in s for e in info[w]['e'] for s in e['s'])) else '뜻약함/발음없음') for w,v in g.items() if v[0]=='B'))
fx='desert linguistics exit elevation stupid button rear pet setup care guide enroll particular keep transit conclusion industrial suggest screen crop area snake take run make issue have get'.split()
for w in fx:
    if w in allw: print('*',w,'→',', '.join(allw[w][2]))
