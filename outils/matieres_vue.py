# python3 matieres_vue.py nef : lieu_nef.json avec ses vraies matières (mêmes règles que la fin de Hud.client.luau), dans lieu_nef_vraies.json, pour vue.py
import json,os,re,sys
h=open('../Hud.client.luau').read();j=open('matieres_modele.mjs').read()
for plan in sys.argv[1:]:
    bloc=re.search(r'\n\t%s = \{\n(.*?)\n\t\},'%plan,h,re.S)[1];T={m:[int(x) for x in t.split(',')] for m,t in re.findall(r'(\w+) = \{ \{ ([\d, ]+) \}',bloc)}
    I={m:(img,pas) for m,pas,img in re.findall(plan+r'_(\w+):\[\d+,(\d+),"(\w+)"',j)};o=[]
    for p in json.load(open(f'{os.environ.get("SOURCE","lieu")}_{plan}.json')):
        s=p['s'];t=T.get(p['m'])
        if plan=='nef' and p['n']=='Appareil' and s[1]<.045:continue
        if t and max(s)>=1 and not(p.get('g') and not p.get('nu')):
            r=[c*255/k for c,k in zip(p['c'],t)]
            if max(r)<1.4:p['m']='var:%s@%s@%d'%(*I[p['m']],min(s[0],s[2])<s[1]);p['c']=[min(x,1) for x in r]
        o.append(p)
    json.dump(o,open(f'lieu_{plan}_vraies.json','w'))
