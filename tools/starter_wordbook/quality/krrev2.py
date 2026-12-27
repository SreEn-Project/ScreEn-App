# 한국어기초사전 → 외국어별 역방향 표: word -> [[한국어, 품사, 등급, 대역어 안 순서, 뜻번호, 한국어 뜻풀이]]
import re,json,glob,collections as C
from multiprocessing import Pool
import xml.etree.ElementTree as ET
L={'영어':'en','일본어':'ja'}
def fe(e,k): return [f.get('val') or '' for f in e.findall('feat') if f.get('att')==k]
def one(p):
    out=[]
    raw=open(p,'rb').read().decode('utf-8','replace').replace(chr(65533),'')
    raw=raw.translate({i:None for i in range(32) if i not in(9,10,13)})
    for m in re.finditer(r'<LexicalEntry .*?</LexicalEntry>',raw,re.S):
        try: e=ET.fromstring(m[0])
        except ET.ParseError: continue
        if (fe(e,'lexicalUnit') or [''])[0]!='단어': continue
        w=[x for l in e.findall('Lemma') for x in fe(l,'writtenForm')]
        if not w: continue
        pos=(fe(e,'partOfSpeech') or [''])[0]; lv=(fe(e,'vocabularyLevel') or [''])[0]
        for i,se in enumerate(e.findall('Sense')):
            df=(fe(se,'definition') or [''])[0]
            for q in se.findall('Equivalent'):
                l=L.get((fe(q,'language') or [''])[0])
                if not l: continue
                for j,t in enumerate(re.split(r'[;,，。、；]',(fe(q,'lemma') or [''])[0])):
                    t=t.strip().lower()
                    if l=='en':
                        ks=[re.sub(r'^(to|a|an|the|be|being) ','',t)]
                    else:
                        m2=re.match(r'(.*?)【(.*?)】',t)
                        ks=([m2[1]]+re.split('[・･]',m2[2])) if m2 else [t]
                    for k in ks:
                        if k: out.append((l,k,w[0],pos,lv,j,i,df))
    return out
if __name__=='__main__':
    r={'en':C.defaultdict(list),'ja':C.defaultdict(list)}
    with Pool(5) as p:
        for o in p.imap(one,sorted(glob.glob('web/krdict/*.xml'))):
            for l,k,*x in o: r[l][k].append(x)
    json.dump(r,open('data/krrev2.json','w',encoding='utf-8'),ensure_ascii=False)
    print({k:len(v) for k,v in r.items()})
