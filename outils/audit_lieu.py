# python3 audit_lieu.py plan… : ce qui cloche dans une carte, d'après lieu_<plan>.json (écrit par lieux.mjs) : meubles sculptés qui se traversent, meuble collé devant une cheminée, une porte ou une fenêtre, meuble en l'air.
import json,sys
import numpy as np
PLAT=('tapis','lambris','balustrade','applique','lustre','cadre_','poteau','brique','facades','volet','passage','_tiroir','arc_','torche','armure_mur','rideau','drap','couvert','batterie','banniere','plafon','lampe','lanterne','trouvailles','dalle','voute','appareil','lierre','chaine')
DEDANS=('chaise','chevet','couvert')
def boite(p):
    r=np.array(p['r']).reshape(3,3);d=np.abs(r)@np.array(p['s'])/2;c=np.array(p['p']);return c-d,c+d
for plan in sys.argv[1:]:
    d=json.load(open(f'lieu_{plan}.json'));M=[];P=[];F=[];C=[]
    for p in d:
        g=p.get('g')
        if not g:continue
        a,b=boite(p);n=g.split('/')[1]
        if n in('porte',) or n.startswith('porte'):P.append((n,a,b))
        elif n.startswith('fenetre'):F.append((n,a,b))
        if 'cheminee' in n or n=='foyer':C.append((n,a,b))
        if not any(q in g for q in PLAT) and not n.startswith(('porte','fenetre')) and max(b-a)>1.5:M.append((n,a,b))
    print('==',plan,len(M),'meubles')
    def croise(a,b,c,e,m=0):return np.minimum(b,e)-np.maximum(a,c)
    for i,(n,a,b) in enumerate(M):
        for m,c,e in M[i+1:]:
            k=croise(a,b,c,e)
            if (k>.35).all():
                v=np.prod(k)/min(np.prod(b-a),np.prod(e-c))
                if v>.06 and not(any(q in n for q in DEDANS) or any(q in m for q in DEDANS)):print(f'  TRAVERSE {n} / {m} {v:.0%} en {((a+b)/2).round().astype(int).tolist()}')
        for sorte,L,marge in(('PORTE',P,3.2),('CHEMINEE',C,4.5),('FENETRE',F,1.2)):
            for m,c,e in L:
                if m==n or (n in('foyer','cheminee')):continue
                axe=0 if e[0]-c[0]<e[2]-c[2] else 2;c2,e2=c.copy(),e.copy()
                if sorte!='CHEMINEE':c2[axe]-=marge;e2[axe]+=marge
                else:c2[[0,2]]-=marge;e2[[0,2]]+=marge
                k=croise(a,b,c2,e2);haut=(b-a)[1]
                if (k>.5).all() and (sorte!='FENETRE' or b[1]>c[1]+2.5) and (sorte!='CHEMINEE' or haut>5):print(f'  {sorte} : {n} devant {m}, en {((a+b)/2).round().astype(int).tolist()}, {sorte.lower()} en {((c+e)/2).round().astype(int).tolist()}')
    # en l'air : rien dessous
    B=[boite(p) for p in d if p['tr']<.9];A=np.array([x[0] for x in B]);Z=np.array([x[1] for x in B])
    for n,a,b in M:
        x=(a+b)/2;ok=((A[:,0]<b[0]-.1)&(Z[:,0]>a[0]+.1)&(A[:,2]<b[2]-.1)&(Z[:,2]>a[2]+.1)&(Z[:,1]>a[1]-.35)&(A[:,1]<a[1]-.02))
        if not ok.any():print(f'  EN L AIR {n} {x.round(1).tolist()} bas {a[1]:.1f}')
