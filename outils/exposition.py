# exposition.py plan… : les deux voies de chaque grande salle, mesurées : jusqu'où on y est vu (moyenne, en studs), où est l'abri le plus proche, et les repères visibles. D'abord lieux.mjs (dehors_<plan>.json, plan_<plan>.txt).
import json,sys,math
import numpy as np
V={ # voie rapide, voie lente (points x, z), repères { nom : x, z }
'sejour':([(24,z) for z in range(-60,8,6)],[(60,z) for z in range(-60,8,6)],{'cheminée':(42,-28)}),
'bibliotheque':([(0,z) for z in range(-60,12,6)],[(x,z) for x in(27,39,51) for z in range(-46,4,8)],{'table de lecture':(33,-62)}),
'reception':([(x,-24.5) for x in range(24,52,4)],[(x,z) for x in range(24,60,6) for z in(-57,8)],{'accueil':(57,-24.5)}),
'nef':([(0,z) for z in range(-92,10,8)],[(s*17,z) for s in(-1,1) for z in range(-92,-50,8)],{'autel':(0,-104)}),
'cloitre':([(0,z) for z in range(-60,10,8)],[(s*17.5,z) for s in(-1,1) for z in range(-60,10,8)],{'jardin':(0,-28)}),
'colonnes':([(0,z) for z in range(-90,30,10)],[(-52,z) for z in range(-90,30,10)],{'trône':(42,-69)}),
'dedale':([(0,z) for z in range(-90,40,10)],[(s*52,z) for s in(-1,1) for z in range(-90,40,10)],{'allée':(0,-28)}),
'bassins':([(2,z) for z in range(-90,30,10)],[(33,z) for z in range(-95,4,10)],{'arches':(33,-48)}),
'hotel':([(x,z) for x in(-21,21) for z in range(-90,36,10)],[(x,z) for x in(-42,0,42) for z in(-91,-53,-15)],{'accueil':(-14,47)})}
for plan in sys.argv[1:]:
    M=np.zeros((130,172),bool)
    for x in json.load(open('dehors_%s.json'%plan)):
        if (x.get('tr') or 0)>.5 or x['n'] in('Volute','Rayon'):continue
        p,s,r=x['p'],x['s'],x['r'];hy=sum(abs(r[3+k])*s[k] for k in range(3))/2
        if not(p[1]-hy<4.6<p[1]+hy):continue
        a=max(1,int(s[0]*1.5)+1);c=max(1,int(s[2]*1.5)+1);b=max(1,int(s[1]*1.5)+1)
        if a*b*c>4e5:continue
        G=np.stack(np.meshgrid(*[(np.arange(n)+.5)/n-.5 for n in(a,b,c)],indexing='ij'),-1).reshape(-1,3)*np.array(s);W=G@np.array(r).reshape(3,3).T+np.array(p);k=np.abs(W[:,1]-4.6)<.8;i=(W[k,0]+65).astype(int);j=(W[k,2]+114).astype(int);u=(i>=0)&(i<130)&(j>=0)&(j<172);M[i[u],j[u]]=1
    plein=lambda x,z:not(0<=int(x+65)<130 and 0<=int(z+114)<172) or M[int(x+65),int(z+114)]
    def vue(x,z):
        t=0
        for k in range(48):
            a=k*math.pi/24;d=1
            while d<90 and not plein(x+math.cos(a)*d,z+math.sin(a)*d):d+=1
            t+=d
        return t/48
    def voit(x,z,q):
        l=math.hypot(q[0]-x,q[1]-z);return not any(plein(x+(q[0]-x)*k/l,z+(q[1]-z)*k/l) for k in range(1,int(l)-4))
    C=[(float(t.split()[-3]),float(t.split()[-1])) for t in open('plan_%s.txt'%plan) if ' @ ' in t and t.split(' @ ')[1].startswith(('cachette','trou')) and 0<float(t.split()[-2])<9]
    def voie(L):
        L=[q for q in L if not plein(*q)];return 'vu à %4.1f, abri à %4.1f (%d points)'%(np.mean([vue(*q) for q in L]),np.mean([min(math.hypot(a-x,b-z) for a,b in C) for x,z in L]),len(L)) if L else 'voie bouchée'
    f,l,R=V[plan];T=[(x,z) for x in range(-58,60,6) for z in range(-106,52,6) if not plein(x,z)]
    print('%-13s rapide : %s | lente : %s |'%(plan,voie(f),voie(l)),', '.join('%s vu de %d %% des points à moins de 60'%(n,100*np.mean([voit(*t,q) for t in T if math.hypot(t[0]-q[0],t[1]-q[1])<60])) for n,q in R.items()))
