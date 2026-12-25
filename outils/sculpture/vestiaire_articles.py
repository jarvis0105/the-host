# Les articles du vestiaire, exécutés par vestiaire.py. Repères de la tête : haut du crâne à y 1,28 ; yeux à y 0,3 ; oreilles entre x 0,55 et 1,27, jusqu'à y 1,41 ; bout du museau à z -1,1.
NOIR,OS,OR,FER=0x1E1C22,0xD8CCB4,0xC8963A,0x74767E
def rouleau(nom,y,r,ep,ez=.93,cotes=0,h=1.5,z=.06): # le bord roulé d'un bonnet
    n=8;pr=[(0,0)]*(n+1)
    def f(t,k,p):q=2*math.pi*k/n;e=ep*(1+(.22*math.cos(t*cotes) if cotes else 0));R_=r+e*math.cos(q);return V(R_*math.cos(t),-e*h*math.sin(q),R_*math.sin(t)*ez)
    tour(nom,pr,(0,y,z),1,1,cotes*2 if cotes else 28,None,f)
def coupole(nom,y,r,h,ez=.93,cotes=0,z=.06,choix=None,seg=30,amp=.012):
    a=np.linspace(0,1.5707,9);pr=[(r*math.cos(t),h*math.sin(t)) for t in a]
    tour(nom,pr,(0,y,z),1,ez,cotes*2 if cotes else seg,None,(lambda t,k,p:p*V(1+amp*math.cos(t*cotes)*(1-k/9),1,1+amp*math.cos(t*cotes)*(1-k/9))) if cotes else None,choix)
def pompon(nom,c,r):masse(nom,lambda Q:np.linalg.norm(Q-V(*c),axis=-1)-r-bruit(Q,9)*.05,V(*c)-r*1.4,V(*c)+r*1.4,260,.05)
def bonnet_mou(noms,y,r,pts,rs,choix=None,seg=22): # un cône de laine qui retombe : pts la ligne, rs les rayons
    p=courbe(pts,14);R_=np.interp(np.linspace(0,1,len(p)),np.linspace(0,1,len(rs)),rs);A=[];ref=V(1,0,0)
    for k,c in enumerate(p):
        d=p[min(k+1,len(p)-1)]-p[max(k-1,0)];d/=np.linalg.norm(d);u=ref-d*(ref@d);u/=np.linalg.norm(u);w=np.cross(u,d)
        for q in range(seg):t=q*2*math.pi/seg;e=R_[k]*(1+.05*math.sin(t*3+k*1.1)+.03*math.sin(k*2.4+t));A.append(c+(u*math.cos(t)+w*math.sin(t)*.95)*e)
    A.append(p[-1]);F=[];L=[]
    for k in range(len(p)-1):
        for q in range(seg):a,b=k*seg+q,k*seg+(q+1)%seg;F+=[(a,a+seg,b+seg),(a,b+seg,b)];L+=[k,k]
    o=(len(p)-1)*seg
    for q in range(seg):F.append((o+q,len(A)-1,o+(q+1)%seg));L.append(len(p)-1)
    A,F=np.array(A),np.array(F);N=norm(A,F)
    if (N[:seg]*(A[:seg]-p[0])).sum()<0:F=F[:,::-1];N=-N
    for i,nm in enumerate(noms):
        z=F[[(k%len(noms) if choix is None else choix(k))==i for k in L]]
        if len(z):u,j=np.unique(z,return_inverse=True);poser(nm,A[u],j.reshape(-1,3),N[u])
def feutre_(nom,bande,y,r,h,bord,ez=.95,creux=.12,vague=.05,pince=.16,chute=.0,penche=(0,0,0)): # un feutre : calotte pincée, bord qui vit
    M=rot(*penche);pr=[(r*.99,-.02),(r,.04),(r*.985,h*.45),(r*.94,h*.8),(r*.86,h*.96),(r*.7,h*1.0),(r*.4,h*.9),(0,h*.84)]
    def f(t,k,p):
        c=max(0,-math.sin(t));p=p.copy()
        if k>=3:p[0]*=1-pince*c*(k-2)/5;p[1]-=creux*(k>=5)*abs(math.cos(t+1.57))**4*.8
        return p
    tour(nom,pr,(0,y,.06),1,ez,26,M,f)
    def g(t,k,p):p=p.copy();e=k/4 if k<=4 else (9-k)/4;p[1]+=e*(vague*math.sin(t*2+.6)+.16*bord*abs(math.cos(t))**3-chute*max(0,-math.sin(t)));return p
    b=[(r*.9+(bord+r*.1)*e,.02) for e in np.linspace(0,1,5)]+[(r*.9+(bord+r*.1)*e,-.03) for e in np.linspace(1,0,5)];tour(nom,b,(0,y,.06),1,ez,34,M,g)
    tour(bande,[(r*1.0,.02),(r*1.025,.03),(r*1.02,.16),(r*.985,.17)],(0,y,.06),1,ez,26,M)
# ---------------------------------------------------------------- les chapeaux
@article('bonnet')
def _():
    n=P(T,0x2F4C86);b=P(T,0x3B5D9E);coupole(n,.62,1.1,.92,.95,26);rouleau(b,.63,1.13,.1,.95,22,1.6);pompon(P(T,0xD9D3C4),(0,1.6,.06),.24)
@article('casserole')
def _():
    m=P(T,0x9A9EA4,'Metal');n=P(T,0x2A2A30);tour(m,[(1.2,-.02),(1.3,.0),(1.3,.05),(1.08,.07),(1.05,.2),(.98,.42),(.82,.62),(.55,.76),(.24,.82),(0,.83)],(0,.8,.06),1,.95,30)
    for y,r,k in((.24,1.045,14),(.42,.985,13),(.6,.85,10),(.73,.62,7)):
        for q in range(k):t=q*2*math.pi/k+y*3;bille(n,(r*math.cos(t),.8+y,.06+r*.95*math.sin(t)),.05,6)
    for s in(-1,1):tube(m,courbe([(s*1.22,.83,-.24),(s*1.55,.86,-.2),(s*1.62,.88,.06),(s*1.55,.86,.32),(s*1.22,.83,.36)],12),.05,6)
    c=P(T,0x5A4634,'Leather');tube(c,courbe([(-1.12,.78,.05),(-1.4,.2,-.15),(-.9,-.35,-.35),(0,-.48,-.45),(.9,-.35,-.35),(1.4,.2,-.15),(1.12,.78,.05)],24),.035,6)
@article('chapeau_fete')
def _():
    a,b=P(T,0xC23440),P(T,0x3E74B8);M=rot(6,0,-10);tour(a,[(.62*(1-k/14),k*.115) for k in range(14)]+[(.02,1.61)],(.05,1.08,.0),1,1,28,M,None,lambda t,y:a if ((t/6.283+(y-0)*.95)*2)%1<.55 else b)
    o=P(T,0xE0B23C)
    for k in range(16):t=k*2.4;q=math.acos(1-2*(k+.5)/16);d=M@V(math.sin(q)*math.cos(t),math.cos(q),math.sin(q)*math.sin(t));c=V(.05,1.08,0)+M@V(0,1.62,0);tube(o,[c,c+d*.3],[.05,.02],5)
    anneau(P(T,0xE8DFCB),(.05,1.09,0),.62,.05,M=M,bosse=.5);tube(P(T,0x8A6A4A),courbe([(-.6,1.14,0),(-1.36,.35,-.1),(-.7,-.36,-.4),(0,-.47,-.5),(.7,-.36,-.4),(1.36,.35,-.1),(.66,1.04,0)],24),.018,5)
@article('chapeau_haut')
def _():
    n,b=P(T,0x211F26),P(T,0x6A4A94);M=rot(-4,0,7);c=(.04,.98,.06);tour(n,[(.86,0),(.84,.1),(.8,.4),(.8,.8),(.86,1.12),(.92,1.3),(.9,1.33),(.8,1.31),(.0,1.28)],c,1,.96,30,M,lambda t,k,p:p*V(1+.012*math.sin(t*3+k),1,1))
    def g(t,k,p):p=p.copy();e=k/4 if k<=4 else (9-k)/4;p[1]+=e*e*.2*abs(math.cos(t))**2;return p
    tour(n,[(.8+.55*e,.03) for e in np.linspace(0,1,5)]+[(.8+.55*e,-.03) for e in np.linspace(1,0,5)],c,1,.96,34,M,g);tour(b,[(.855,.03),(.875,.05),(.84,.27),(.81,.28)],c,1,.96,30,M);bloc(P(T,OR,'Metal'),V(*c)+M@V(0,.16,-.85),(.26,.2,.05),(-4,0,7),.04)
@article('couronne')
def _():
    o,v=P(T,0xD2A03A,'Metal'),P(T,0x7A1C2C);c=(0,.98,.04);M=rot(-3,0,-5);n=8
    def f(t,k,p):
        p=p.copy()
        if k in(2,3):h=(abs(((t/(2*math.pi)*n)%1)-.5)*2)**1.3;p[1]=.2+.62*h;p[0]*=1+.1*h;p[2]*=1+.1*h
        return p
    tour(o,[(.94,-.02),(.98,.02),(.96,.3),(.92,.3),(.9,.02)],c,1,.94,n*8,M,f);anneau(o,V(*c)+M@V(0,.03,0),.96,.05,ez=.94,M=M);anneau(o,V(*c)+M@V(0,.2,0),.965,.026,ez=.94,M=M)
    for k in range(n):t=k*2*math.pi/n;bille(o,V(*c)+M@V(1.08*math.cos(t),.88,1.02*math.sin(t)),.075,8);bille(P(T,(0x2C6FB0,0xB02838)[k%2],'Glass'),V(*c)+M@V(.99*math.cos(t+.39),.115,.93*math.sin(t+.39)),(.075,.09,.075),8)
    tour(v,[(.88,.05),(.84,.35),(.6,.5),(.3,.44),(0,.42)],c,1,.94,22,M,lambda t,k,p:p*V(1+.05*math.sin(t*6),1,1+.05*math.sin(t*6)))
@article('couvercle')
def _():
    m=P(T,0x868A8E,'Metal');M=rot(5,0,11);c=(-.06,1.14,.08);tour(m,[(1.42,-.1),(1.5,-.08),(1.5,.02),(1.38,.05),(1.3,.03),(1.1,.09),(1.02,.07),(.8,.15),(.72,.13),(.45,.2),(0,.22)],c,1,1,34,M,lambda t,k,p:p-V(0,.07*max(0,math.cos(t-2.2))**6*(1.5-k/8),0));tour(m,[(0,.0),(.8,-.02),(1.42,-.1)],c,1,1,24,M,lambda t,k,p:p)
    tube(P(T,0x3A3C42,'Metal'),[V(*c)+M@V(*q) for q in courbe([(-.34,.19,0),(-.3,.4,0),(0,.45,0),(.3,.4,0),(.34,.19,0)],12)],.05,7)
@article('tete_banane')
def _():
    j,b,s=P(T,0xD8AE34),P(T,0xEADCAE),P(T,0x5A4022)
    for k in range(5):
        t=k*2*math.pi/5+.95;d=V(math.cos(t),0,math.sin(t)*.95);l=(1.0,1.18,.95,1.12,1.05)[k];q=courbe([V(0,1.72,.05)+d*.08,V(0,1.52,.05)+d*.5,V(0,1.22,.05)+d*.95*l,V(0,.72,.05)+d*1.36*l,V(0,.38,.05)+d*1.48*l],12);w=np.interp(np.linspace(0,1,len(q)),[0,.3,.7,1],[.2,.62,.52,.08])
        for nm,e,f in((j,.035,.0),(b,.03,-.035)):lame(nm,[p+V(d[0]*f,f,d[2]*f) for p in q],w*(1 if f==0 else .9),d+V(0,.7,0),-.18,e)
    q=courbe([(0,1.62,.05),(.02,1.85,.06),(.1,2.1,.1)],8);tube(j,q,np.linspace(.17,.08,len(q)),8);bille(s,(.11,2.13,.11),.085,8)
@article('tete_beignet')
def _():
    p,g=P(T,0xB9803F),P(T,0xC95C8C);c=V(0,2.0,.12);M=rot(-38,0,-9)
    f=lambda Q:moins(.03,(lambda q:np.hypot((np.hypot(q[...,0],q[...,2])-.78),q[...,1]*1.1)-.3)((Q-c)@M),np.linalg.norm(Q-(c+M@V(-.95,.1,-.55)),axis=-1)-.3)+bruit(Q,3)*.012
    def z(C):q=(C-c)@M;a=np.arctan2(q[:,2],q[:,0]);return (q[:,1]>-.02+.09*np.sin(a*7)+.05*np.sin(a*11+1))&(np.linalg.norm(C-(c+M@V(-.95,.1,-.55)),axis=1)>.325)
    masse(None,f,c-V(1.25,.55,1.25),c+V(1.25,.55,1.25),1000,.045,(p,g),z);r=np.random.default_rng(2)
    for k in range(26):t=k*.2417*2*math.pi/1;e=.78+r.uniform(-.17,.17);d=V(math.cos(t)*e,.0,math.sin(t)*e);y=math.sqrt(max(0,.3**2-(e-.78)**2))/1.1+.012;q=c+M@(d+V(0,y,0));a=r.uniform(0,3.1)
        if np.linalg.norm(q-(c+M@V(-.95,.1,-.55)))<.42:continue
        w=M@V(math.cos(a),0,math.sin(a))*.07;tube(P(T,(0xE8D8A0,0x4C8EC0,0x6FAF5A,0xE0A040)[k%4]),[q-w,q+w],.022,5)
@article('tete_bois')
def _():
    b,m,g=P(T,0x8A2430),P(T,0x7A5236),P(T,OR,'Metal');tube(b,courbe([(-1.14,.42,.1),(-1.0,1.02,.06),(-.5,1.34,.04),(0,1.4,.04),(.5,1.34,.04),(1.0,1.02,.06),(1.14,.42,.1)],22),.06,7)
    for s in(-1,1):
        tube(m,courbe([(s*.42,1.36,.04),(s*.62,1.75,.08),(s*.95,2.05,.05),(s*1.05,2.5,-.05)],14),.12,8);tube(m,courbe([(s*.66,1.8,.08),(s*.5,2.1,-.05),(s*.52,2.35,-.12)],8),.095,7);tube(m,courbe([(s*.95,2.05,.05),(s*1.3,2.2,.0),(s*1.42,2.45,-.05)],8),.09,7);bille(g,(s*1.42,2.2,-.02),.11,9);tube(g,[(s*1.42,2.33,-.02),(s*1.42,2.42,-.04)],.02,5);bille(g,(s*.46,2.02,-.18),.1,9)
    bille(P(T,0xB22A2C),(0,.095,-1.1),(.21,.18,.18),14)
@article('tete_canard')
def _():
    j,o,n,w=P(T,0xD9AE2E,'SmoothPlastic'),P(T,0xC8682A,'SmoothPlastic'),P(T,NOIR,'SmoothPlastic'),P(T,0xDCE2E6);c=V(0,1.5,.05)
    masse(j,lambda Q:uni(.12,sup(Q,c+V(0,.16,.08),(.52,.36,.68),2),pointe(Q,c+V(0,.28,.5),c+V(0,.5,.72),c+V(0,.66,.86),.24),sup(Q,c+V(0,.72,-.3),(.38,.36,.38),2)),c-V(.8,.4,1),c+V(.8,1.3,1.2),800,.05)
    for s in(-1,1):masse(j,lambda Q,s=s:sup((Q-c-V(s*.5,.22,.16))@rot(0,0,s*12),(0,0,0),(.1,.2,.36),2),c+V(s*.5-.3,-.1,-.3),c+V(s*.5+.3,.5,.6),160,.05);bille(n,c+V(s*.19,.84,-.6),.065,8);bille(P(T,0xF2F0E8,'SmoothPlastic'),c+V(s*.17,.87,-.655),.022,6)
    masse(o,lambda Q:uni(.04,sup(Q,c+V(0,.7,-.74),(.2,.05,.2),2),sup(Q,c+V(0,.63,-.7),(.15,.04,.14),2)),c+V(-.3,.5,-1),c+V(.3,.85,-.4),200,.03)
    r=np.random.default_rng(4)
    for k in range(17):t=k*2*math.pi/17;e=r.uniform(.72,.9);bille(w,(e*math.cos(t),1.22+r.uniform(-.1,.12),.05+e*.95*math.sin(t)),r.uniform(.14,.25),9)
@article('tete_carton')
def _():
    k1,k2,r,e=P(T,0xA8804F),P(T,0x8A663C),P(T,0xC9B488,'SmoothPlastic'),P(T,0x4A3826);c=V(0,.5,.1);L,H,D,g=3.1,2.3,2.7,.07
    bloc(k1,c+V(0,H/2,0),(L,g,D),b=.03);bloc(k1,c+V(0,0,D/2),(L,H,g),b=.03)
    for s in(-1,1):bloc(k1,c+V(s*L/2,0,0),(g,H,D),b=.03);bloc(k1,c+V(s*1.24,0,-D/2),(.62,H,g),b=.03);bloc(k2,c+V(s*(L/2+.3),-H/2-.2,0),(.7,g,D*.96),(0,0,s*38),.03);bloc(r,c+V(s*.0+(-.72 if s<0 else .9),.86,-D/2-.045),(.5,.14,.02),(0,0,s*4),.01)
    bloc(k1,c+V(0,.92,-D/2),(1.9,.5,g),b=.03);bloc(k1,c+V(0,-.93,-D/2),(1.9,.46,g),b=.03);bloc(k2,c+V(0,-H/2-.22,-D/2-.28),(L*.94,g,.68),(-34,0,0),.03);bloc(k2,c+V(0,-H/2-.22,D/2+.28),(L*.94,g,.68),(34,0,0),.03);bloc(r,c+V(0,H/2+.045,0),(.42,.02,D*.99),b=.01);bloc(r,c+V(0,H/2-.25,D/2+.045),(.42,.5,.02),b=.01)
    for y in(-.1,.12,.34):bloc(e,c+V(L/2+.045,y-.4,.5),(.02,.09,.7),b=.01)
    for q in(-1,1):lame(e,[c+V(L/2+.05,.25,-.45+q*.22),c+V(L/2+.05,.72,-.45+q*.22)],[.09,.09],(1,0,0),0,.02,1);etoile(e,c+V(L/2+.05,.78,-.45+q*.22),.18,.01,3,rot(0,90,0),.5)
def casquette(n,v,tourne,c=(0,.92,.08),M0=None):
    M=rot(-3,tourne,3);coup=lambda t,k,p:p
    a=np.linspace(0,1.5707,9);pr=[(1.0,-.03),(1.01,.0)]+[(1.0*math.cos(t),.66*math.sin(t)) for t in a[1:]];tour(n,pr,c,1,.94,30,M,lambda t,k,p:p*V(1-.012*(math.cos(t*6)>.96),1,1-.012*(math.cos(t*6)>.96)))
    def f(u,w):t=math.radians(-150+120*u);r=.96+w*(.62*math.sin(math.radians(180*u))**.55);return V(*c)+M@V(r*math.cos(t),.03-.2*(abs(u-.5)*2)**2*w-.05*w,r*math.sin(t)*.94)
    nappe(v,f,18,6,.05);bille(v,V(*c)+M@V(0,.67,0),(.07,.045,.07),8);return M
@article('tete_casquette')
def _():
    n,v=P(T,0x9C2A30),P(T,0x7A1E26);M=casquette(n,v,34);c=V(0,.92,.08);t=math.radians(-112);d=V(math.cos(t),0,math.sin(t));o=P(T,0xCFA544,'Metal');q=c+M@(V(d[0]*1.36,-.03,d[2]*1.28));tour(o,[(0,.03),(.15,.03),(.16,.01),(.15,0)],q,1,1,18,M);w=P(T,0xE2DCCB);e=c+M@V(0,.32,-.93);etoile(w,e,.24,.03,5,M@rot(18,0,0))
@article('tete_casse')
def _():
    n,b=P(T,0x232127),P(T,0x2F2C34);coupole(n,.8,1.04,.72,.95,30);rouleau(b,.82,1.06,.085,.95,26,1.5);s=P(T,0x8A2E28);anneau(s,(0,1.0,.06),1.1,.025,ez=.95,h=3);m=P(T,0x56585E,'Metal');M=rot(90,0,0);c=(0,1.02,-1.04);tour(m,[(0,-.16),(.2,-.16),(.23,-.1),(.23,.06),(.2,.08),(.16,.04)],c,1,1,18,rot(-90,0,0));tour(P(T,0xE8DCA8,'Glass'),[(.17,.05),(.1,.085),(0,.095)],c,1,1,14,rot(-90,0,0))
@article('tete_voleur')
def _():
    n,b=P(T,0x5C5862),P(T,0x201E24);feutre_(n,b,.92,.94,.86,.46,penche=(-5,0,6),chute=.1);r=P(T,0xA83030);M=rot(-5,0,6);q=courbe([(.93,.08,-.1),(1.02,.4,.0),(.98,.75,.14),(.88,1.02,.3)],9);lame(r,[V(0,.92,.06)+M@p for p in q],np.interp(np.linspace(0,1,len(q)),[0,.4,1],[.05,.17,.02]),(1,0,0),.1,.02,2)
@article('tete_explorateur')
def _():
    n,b=P(T,0x7A5A38,'Leather'),P(T,0xB89C6A);feutre_(n,P(T,0x4A3422,'Leather'),.9,.95,.8,.72,vague=.1,creux=.16,penche=(-3,0,-4),chute=.12);M=rot(-3,0,-4)
    for y in(.05,.11):anneau(b,V(0,.9,.06)+M@V(0,y,0),.985,.028,ez=.95,M=M)
    p=P(T,0x9A7A50);bloc(p,V(0,.9,.06)+M@V(.5,.42,-.8),(.34,.28,.04),(-6,-32,8),.02);tube(P(T,0x4A3422,'Leather'),courbe([(-.95,.86,.05),(-1.42,.2,-.1),(-.75,-.38,-.4),(0,-.48,-.48),(.75,-.38,-.4),(1.42,.2,-.1),(.95,.86,.05)],24),.03,5)
def capuche(ext,c=(0,.42,.16),r=(1.46,1.12,1.24),trou=(0,.2,-1.15),rt=(1.08,.62,.8),plus=None,cible=900,noms=None,zone=None):
    def f(Q):
        e=sup(Q,c,r,2.2)
        if plus is not None:e=plus(Q,e)
        return np.maximum(moins(.05,moins(.02,e,sup(Q,c,V(*r)-.085,2.2)),sup(Q,trou,rt,2.2)),-.62-Q[...,1])
    masse(ext,f,V(*c)-V(*r)-.15,V(*c)+V(*r)+V(.2,.75,.5),cible,.05,noms,zone)
def bord(nom,c,r,ep,M=None,n=30,z=None): # un bourrelet autour du visage
    p=[]
    for k in range(n+1):
        t=k*2*math.pi/n;x,y=c[0]+r[0]*abs(math.cos(t))**.9*np.sign(math.cos(t)),c[1]+r[1]*abs(math.sin(t))**.9*np.sign(math.sin(t));p.append((x,y,z(x,y)))
    tube(nom,p,ep,7,False)
def peau_capuche(c,r):return lambda x,y:c[2]-r[2]*max(0,1-abs((x-c[0])/r[0])**2.2-abs((y-c[1])/r[1])**2.2)**(1/2.2)
@article('tete_grenouille')
def _():
    v,l,n,b=P(T,0x5C8A3C),P(T,0x9CB866),P(T,NOIR,'SmoothPlastic'),P(T,0xE6E2D2,'SmoothPlastic');capuche(v);bord(l,(0,.22),(1.02,.6),.085,z=peau_capuche((0,.42,.16),(1.46,1.12,1.24)))
    for s in(-1,1):
        c=V(s*.62,1.6,-.28);masse(v,lambda Q,c=c:sup(Q,c,(.38,.38,.38),2),c-.5,c+.5,220,.06);bille(b,c+V(0,.03,-.13),.31,14);bille(n,c+V(s*-.03,.04,-.36),(.13,.17,.09),10);bille(n,(s*.14,1.13,-.95),(.045,.03,.04),6);bille(P(T,0xB06A5C),(s*1.12,.62,-.72),(.16,.11,.08),9)
@article('tete_helice')
def _():
    C=[P(T,q) for q in(0xB23238,0xD0A23A,0x2F62A6,0x3F8A54)];coupole(None,.86,1.02,.66,.94,choix=lambda t,y:C[int((t/(2*math.pi)+1)*6)%6%4],seg=30);rouleau(C[2],.87,1.02,.05,.94);m=P(T,0x62646A,'Metal');tube(m,[(0,1.5,.06),(0,1.86,.06)],.035,7);bille(C[0],(0,1.9,.06),.09,10);M=rot(8,24,0)
    for s in(-1,1):lame(C[1] if s>0 else C[0],[V(0,1.88,.06)+M@V(s*x,y,0) for x,y in((.05,0),(.35,.03),(.75,.05),(1.05,.03))],[.1,.26,.3,.12],M@V(0,1,.5*s),.05,.035,3)
@article('tete_magicien')
def _():
    n,o=P(T,0x34306C),P(T,0xC79C40,'Metal');bonnet_mou([n],.9,.9,[(0,.96,.06),(0,1.5,.08),(.05,2.0,.16),(.28,2.42,.32),(.62,2.52,.46)],[.92,.72,.48,.28,.05]);tour(n,[(.8+.72*e,.03) for e in np.linspace(0,1,5)]+[(.8+.72*e,-.03) for e in np.linspace(1,0,5)],(0,.96,.06),1,.95,34,None,lambda t,k,p:p+V(0,(k/4 if k<=4 else(9-k)/4)*(.09*math.sin(t*3+.4)-.05),0));tour(o,[(.915,.03),(.935,.05),(.905,.22),(.87,.23)],(0,.96,.06),1,.95,26);bloc(P(T,0x4A8AB8,'Glass'),(0,1.1,-.83),(.2,.2,.08),(0,0,45),.05)
    for x,y,z,r,a in((-.42,1.42,-.62,.15,10),(.36,1.62,-.5,.12,-14),(-.12,1.86,-.42,.1,22),(.62,1.36,-.42,.1,5),(-.55,1.75,-.0,.12,0)):etoile(o,(x*.98,y,z),r,.025,5,rot(18,-math.degrees(math.atan2(x,-z)) if z<-.1 else 80,a))
@article('tete_marmite')
def _():
    r,w,n,m=P(T,0x8E2A28,'SmoothPlastic'),P(T,0xD9D2C2,'SmoothPlastic'),P(T,NOIR,'Metal'),P(T,0x9A9EA4,'Metal');M=rot(3,0,-6);c=V(0,.98,.06);tour(r,[(1.08,.04),(1.08,.72),(1.04,.86),(.9,.93),(0,.95)],c,1,.96,32,M);tour(w,[(1.08,.05),(1.16,.03),(1.17,-.03),(1.1,-.05),(1.0,-.02)],c,1,.96,32,M);anneau(r,c+M@V(0,.6,0),1.085,.02,ez=.96,M=M)
    for s in(-1,1):tube(n,[c+M@V(*q) for q in courbe([(s*1.05,.32,-.2),(s*1.36,.34,-.18),(s*1.4,.34,.0),(s*1.36,.34,.18),(s*1.05,.32,.2)],10)],.055,7)
    for t,y,q in((-1.3,.4,.12),(-2.2,.2,.09),(.4,.5,.1),(-1.8,.62,.07)):bille(w,c+M@V(1.06*math.cos(t),y,1.02*math.sin(t)),(q,q*.8,.05 if abs(math.cos(t))<.7 else q),7)
    d=c+M@V(1.42,.3,-.32);tube(m,[d+V(0,.35,0),d+V(.02,-.1,-.02),d+V(.03,-.72,-.03)],.03,6);tour(m,[(0,-.12),(.1,-.1),(.16,0),(.14,0),(.08,-.07),(0,-.09)],d+V(.03,-.74,-.14),1,1,14,rot(70,0,0))
@article('tete_noel')
def _():
    r,w=P(T,0xA02A2C),P(T,0xDDD6C8);bonnet_mou([r],.9,.9,[(0,.92,.06),(-.05,1.42,.08),(-.32,1.86,.12),(-.82,1.98,.18),(-1.2,1.58,.22)],[.98,.84,.55,.32,.14]);anneau(w,(0,.92,.06),1.03,.15,ez=.95,bosse=.35,seg=36);pompon(w,(-1.28,1.42,.23),.23)
@article('tete_nuit')
def _():
    a,b,w=P(T,0x4A6A9C),P(T,0xC9CCD2),P(T,0xDDD6C8);bonnet_mou([a,b],.9,.9,[(0,.92,.06),(.05,1.44,.1),(.35,1.84,.2),(.88,1.8,.36),(1.22,1.28,.5),(1.34,.72,.56)],[.97,.82,.55,.36,.24,.1]);anneau(b,(0,.92,.06),1.02,.1,ez=.95,h=1.4);pompon(P(T,0xC79C40),(1.36,.55,.57),.2)
@article('tete_viking')
def _():
    f,o,c=P(T,0x6E7078,'Metal'),P(T,0x8A6A36,'Metal'),P(T,0xCDBE9E);coupole(f,.86,1.05,.72,.95);tour(o,[(1.05,-.05),(1.1,-.03),(1.1,.16),(1.05,.18)],(0,.86,.06),1,.95,30);tube(o,[V(0,.88,.06)+V(0,.72*math.sin(t),-1.02*math.cos(t)) for t in np.linspace(.05,3.09,14)],.055,6);bloc(o,(0,.62,-1.0),(.2,.62,.09),(-4,0,0),.05)
    for k in range(14):t=k*2*math.pi/14+.2;bille(f,(1.1*math.cos(t),.915,.06+1.045*math.sin(t)),.045,6)
    for s in(-1,1):p=courbe([(s*.98,1.12,.05),(s*1.4,1.2,.02),(s*1.72,1.5,-.05),(s*1.72,2.0,-.14)],12);tube(c,p,np.interp(np.linspace(0,1,len(p)),[0,.5,1],[.24,.17,.02]),10);anneau(o,(s*1.02,1.12,.05),.24,.045,M=rot(0,0,90-s*8));tube(P(T,0x4A3A2A),[p[-3],p[-1]],[.085,.022],8)
@article('lunettes')
def _():
    n,v,m=P(T,0x18171C,'SmoothPlastic'),P(T,0x0E1016,'Glass'),P(T,0xB8BCC4,'Metal')
    masse(n,lambda Q:moins(.01,uni(.03,sup(sym(Q),(.45,.36,-.98),(.42,.29,.06),3.4),cap(Q,(-.1,.44,-1.02),(.1,.44,-1.02),.05,.05)),sup(sym(Q),(.45,.35,-.98),(.34,.215,.2),3)),(-1,0,-1.2),(1,.8,-.8),640,.028);masse(v,lambda Q:sup(sym(Q),(.45,.35,-.98),(.36,.235,.03),3),(-1,0,-1.2),(1,.8,-.8),220,.028)
    for s in(-1,1):tube(n,courbe([(s*.84,.46,-.95),(s*1.12,.46,-.66),(s*1.26,.44,-.2),(s*1.2,.34,.12)],10),.045,6);bille(m,(s*.8,.5,-1.03),.03,6);lame(P(T,0xE6E6EA,'SmoothPlastic'),[(s*.45-.14,.42,-1.022),(s*.45+.02,.52,-1.022)],[.05,.05],(0,0,-1),0,.008,1)
# ---------------------------------------------------------------- les tenues. Buste : x ±1,1, devant z -0,9, cou à y 0,75 ; bassin : y -0,7 à 0,3 (son 0 est à y -0,9 du buste)
yb=lambda y:y*.965-.904 # une hauteur du bassin, mesurée dans le buste
def zones(f):return lambda C:[f(*c) for c in C]
def manches(coul,mat='Fabric',ep=.05,bas=None,f=None,haut=True): # la manche : l'épaule, le bras, et l'avant-bras jusqu'à `bas`
    if haut:
        for s in('Right','Left'):bille(P(s+'UpperArm',coul,mat),(0,.19,0),(.36+ep,.4+ep*.8,.38+ep),14)
    membre('UpperArm',ep,f or (lambda p:(coul,mat)),320)
    if bas is not None:membre('LowerArm',ep*.9,lambda p:(coul,mat) if p[1]>bas else None,240)
def poignet(m,y,r,ep,coul,mat='Fabric',bosse=0,c=(0,0),ez=1.05,h=1.4):
    for s,k in(('Right',1),('Left',-1)):anneau(P(s+m,coul,mat),(c[0]*k,y,c[1]),r,ep,ez=ez,bosse=bosse,h=h,seg=20)
def jambes(coul,mat='Fabric',ep=.04,bas=None,botte=None):
    membre('UpperLeg',ep,lambda p:(coul,mat),300)
    membre('LowerLeg',ep,lambda p:(botte,'Leather') if botte and p[1]<.12 else (coul,mat) if bas is None or p[1]>bas else None,260)
    if botte:membre('Foot',.045,lambda p:(botte,'Leather'),420)
def col(nom,y,r,h,ouvert=60,ez=.9,evase=.12,ep=.03): # un col relevé, ouvert devant
    def f(u,v):t=math.radians(-90+ouvert/2+(360-ouvert)*u);e=r+evase*v;return V(e*math.cos(t),y+h*v*(1-.25*abs(u-.5)*2),e*math.sin(t)*ez+.02)
    nappe(nom,f,26,3,ep)
def ceinture(coul,boucle,y=-.8,ep=.095,h=.115,mat='Leather'):
    etoffe(B,ep,zones(lambda x,b,z:P(B,coul,mat) if abs(b-y)<h else None),500);z=devant(B,0,y,ep+.03);n=P(B,boucle,'Metal')
    for a,b in((0,.125),(0,-.125)):bloc(n,(a,y+b,z),(.38,.055,.06),b=.02)
    for a in(-.17,.17):bloc(n,(a,y,z),(.055,.28,.06),b=.02)
HAUT=lambda f:zones(lambda x,y,z:f(x,y,z) if y>-.96 else None) # le buste et le bassin se rejoignent là : chacun son tissu
BAS=lambda f:zones(lambda x,y,z:f(x,y,z) if yb(y)<-.9 else None)
def boutons(coul,pts,m=B,ep=.09,r=.05,mat='Metal'):
    for x,y in pts:bille(P(m,coul,mat),(x,y,devant(m,x,y,ep)),(r,r,.03),8)
@article('tenue_prison')
def _():
    a,b=0x24222A,0xC9C4B8;q=lambda y,k=.27:a if int(math.floor(y/k+100))%2 else b
    etoffe(B,.05,HAUT(lambda x,y,z:P(B,q(y)) if y<.68 else None),1700);etoffe(LT,.05,BAS(lambda x,y,z:P(LT,q(yb(y)))),1000)
    for s in('Right','Left'):tour(None,[(.4*math.cos(t),.44*math.sin(t)) for t in np.linspace(0,1.57,6)],(0,.19,0),1,1.05,16,None,None,lambda t,y,s=s:P(s+'UpperArm',q(y+.19)))
    membre('UpperArm',.05,lambda p:(q(p[1]),'Fabric'),340);membre('LowerArm',.045,lambda p:(q(p[1]),'Fabric') if p[1]>-.1 else None,240);membre('UpperLeg',.045,lambda p:(q(p[1]),'Fabric'),340);membre('LowerLeg',.045,lambda p:(q(p[1]),'Fabric') if p[1]>-.12 else None,240);anneau(P(B,b),(0,.7,.0),.6,.06,ez=.9)
    z=devant(B,0,.32,.07);bloc(P(B,0xE4DFD0),(0,.32,z),(.8,.26,.04),(-14,0,0),.02);n=P(B,NOIR)
    for k,ch in enumerate('0815'): # son numéro, en bâtonnets
        for (x,y,l,h) in {'0':[(-.05,0,.025,.15),(.05,0,.025,.15),(0,.07,.12,.025),(0,-.07,.12,.025)],'8':[(-.05,0,.025,.15),(.05,0,.025,.15),(0,.07,.12,.025),(0,-.07,.12,.025),(0,0,.12,.025)],'1':[(0,0,.03,.16)],'5':[(-.05,.035,.025,.07),(.05,-.035,.025,.07),(0,.07,.12,.025),(0,-.07,.12,.025),(0,0,.12,.025)]}[ch]:bloc(n,V(0,.32,z)+rot(-14)@V(.27-k*.18-x,y,-.03),(l,h,.015),(-14,0,0),.004)
    f=P('RightLowerLeg',0x4A4C52,'Metal');anneau(f,(.18,-.3,-.1),.3,.055);tube(f,courbe([(.5,-.3,0),(.8,-.5,.2),(1.0,-.52,.5)],8),.035,6);bille(f,(1.1,-.42,.75),.34,16)
@article('tenue_boss')
def _():
    n,b,r=0x23253A,0xD9D6CE,0x9A2028
    def f(x,y,z):
        if z<-.1 and y>-.05-.0 and abs(x)<(y+.12)*.62:return P(B,b)
        if z<0 and y>-.35 and abs(x)<(y+.42)*.62+.09:return P(B,0x181A28,'SmoothPlastic')
        return P(B,n) if y<.7 else None
    etoffe(B,.05,zones(f),1500);etoffe(LT,.055,zones(lambda x,y,z:P(LT,n) if y>-.28 else P(LT,0x1B1D2E)),800);manches(n,bas=-.12);poignet('LowerArm',-.16,.29,.05,b);jambes(0x1B1D2E,botte=0x15131A)
    p=[(0,.62,-.6)]+[(0,y,devant(B,0,y,.09)) for y in(.42,.2,0,-.2,-.38)];lame(P(B,r),p,[.16,.2,.25,.3,.32,.05],(0,.3,-1),-.08,.04);bloc(P(B,r),(0,.62,-.64),(.2,.16,.14),(-10,0,0),.05);col(P(B,b),.62,.56,.18,70);boutons(OR,[(-.34,-.5),(.34,-.5),(-.34,-.78),(.34,-.78)],ep=.07)
    o=P(B,OR,'Metal');q=ligne(B,[(-.62,.5),(-.5,.2),(-.28,-.02),(0,-.1),(.28,-.02),(.5,.2),(.62,.5)],.1);tube(o,courbe(q,24),.03,6);bille(o,q[3]-V(0,.1,.02),(.1,.1,.03),10);lame(P(B,r),[V(x,y,devant(B,x,y,.08)) for x,y in((.62,.02),(.66,.2))],[.16,.24],(0,0,-1),0,.03,2)
@article('tenue_explorateur')
def _():
    v,k,c,p=0x4C4632,0x6E6046,0x4A2F1C,0x37322A
    etoffe(B,.05,zones(lambda x,y,z:None if y>.7 else P(B,k) if z<-.1 and abs(x)<.2+.35*max(0,y-.2) else P(B,v)),1300);etoffe(LT,.055,zones(lambda x,y,z:P(LT,v) if y>-.2 else P(LT,p)),800);manches(v,bas=.12);poignet('LowerArm',.12,.28,.06,k);jambes(p,botte=c);poignet('LowerLeg',.1,.3,.05,0x7A5A38,'Leather',c=(.1,-.12));col(P(B,v),.6,.58,.2,80);ceinture(c,0xA07A3A)
    for s in(-1,1):
        x=s*.62;z=devant(B,x,-.05,.1);bloc(P(B,k),(x,-.05,z),(.42,.36,.09),(4,-s*22,0),.04);bloc(P(B,v),(x,.1,z-.04),(.45,.13,.07),(4,-s*22,0),.03);bille(P(B,0xA07A3A,'Metal'),(x+s*.0,.07,z-.09),.03,6);x=s*.72;z=devant(LT,x,-.12,.12);bloc(P(LT,c,'Leather'),(x,-.12,z),(.34,.34,.2),(0,-s*30,0),.06)
    q=ligne(B,[(-.78,.52),(-.5,.2),(-.1,-.2),(.35,-.62),(.72,-1.0)],.075);lame(P(B,c,'Leather'),q,[.15]*5,(0,0,-1),0,.035,2)
    for x,y in((-.4,-.7),):bloc(P(B,0x8A5A3A),(x,y,devant(B,x,y,.06)),(.3,.26,.03),(4,20,12),.01)
    bloc(P('LeftUpperLeg',0x7A6A48),(-.3,-.05,-.66),(.3,.3,.05),(0,12,-9),.02)
@article('tenue_noel')
def _():
    r,w,n=0x9A2628,0xDDD6C8,0x1D1A1E;etoffe(B,.055,zones(lambda x,y,z:P(B,r) if y<.72 else None),1100);etoffe(LT,.06,zones(lambda x,y,z:P(LT,r)),700);manches(r,bas=-.05);poignet('LowerArm',-.1,.3,.09,w,bosse=.35);jambes(r,botte=n);poignet('LowerLeg',.12,.33,.09,w,bosse=.35,c=(.1,-.12));anneau(P(B,w),(0,.66,.0),.62,.13,ez=.9,bosse=.35,seg=36);anneau(P(LT,w),(0,-.34,.03),1.25,.13,ez=.76,bosse=.3,seg=44);ceinture(n,OR,-.62)
    p=[(0,y,devant(B,0,y,.08)) for y in np.linspace(.5,-.42,7)];lame(P(B,w),p,[.24]*7,(0,0,-1),.12,.07,4);boutons(OR,[(0,.35),(0,.08),(0,-.2)],ep=.14,r=.06)
@article('tenue_eboueur')
def _():
    j,g=0xC9B428,0xB4B6B2
    def f(x,y,z):
        if y>.66 or (abs(x)>.86 and y>-.25) or (z<-.1 and abs(x)<.05+max(0,y-.25)*.7):return None
        if abs(y+.55)<.1 or abs(y+.95)<.1 or(abs(abs(x)-.5)<.09 and y>-.55):return P(B,g,'SmoothPlastic')
        return P(B,j)
    etoffe(B,.065,zones(f),1300);z=[(0,y,devant(B,0,y,.08)) for y in np.linspace(.2,-1.15,8)];tube(P(B,0x3A3A40,'Metal'),z,.022,5);bloc(P(B,0xE4DFD0),(-.62,.12,devant(B,-.62,.12,.09)),(.3,.2,.02),(0,24,0),.01)
    c=P(T,0xCDA62C,'SmoothPlastic','C');coupole(c,.92,1.06,.68,.95);tour(c,[(1.0,.03),(1.24,.02),(1.26,-.02),(1.0,-.03)],(0,.92,.06),1,.96,30,None,lambda t,k,p:p+V(0,0,-.2*max(0,-math.sin(t))**3));tube(c,[V(0,.9,.06)+V(0,.71*math.sin(t),-1.02*math.cos(t)) for t in np.linspace(.25,2.9,12)],.075,6)
def torchon(a,b):
    d,e=a,b;t=lambda x,y,z:z<-.05 and y<.7 and abs(x)<(y+.42)*.92
    def f(x,y,z):
        if not t(x,y,z):return None
        g=(int(math.floor((x+y)*4.2))%3==0)+(int(math.floor((x-y)*4.2))%3==0);return P(B,(d,e,0xD6CEC0)[g])
    etoffe(B,.07,zones(f),900);M=rot(-10);anneau(P(B,d),(0,.68,.0),.62,.13,ez=.92,M=M,h=1.1);n=P(B,e);bille(n,(0,.74,.62),(.17,.14,.13),10)
    for s in(-1,1):lame(P(B,d),courbe([(s*.06,.72,.66),(s*.26,.5,.82),(s*.34,.16,.86)],7),np.linspace(.16,.34,len(courbe([(s*.06,.72,.66),(s*.26,.5,.82),(s*.34,.16,.86)],7))),(0,0,1),.12,.035,3)
@article('cou_rouge')
def _():torchon(0xA02A30,0x741C24)
@article('cou_bleu')
def _():torchon(0x35609A,0x24446F)
def cape(dessus,haut=.6,bas=-2.6,large=(1.0,1.75),plis=5,choix=None,ep=.05): # tombe du cou, s'écarte du ventre et de la queue
    def f(u,v):x=u*2-1;l=large[0]+(large[1]-large[0])*v**.8;y=haut+(bas-haut)*v;d=.66+.36*math.sin(min(v*2.2,1.57))+.42*v;return V(x*l,y+.09*abs(x)*(1-v),d-.42*x*x*(1-v*.55)+(.03+.1*v)*math.sin(x*plis*math.pi+.6))
    nappe(dessus,f,34,16,ep,choix);return f
@article('dos_heros')
def _():
    r,o,g=P(B,0x7E1F2A),P(B,0xB98E3C,'Metal'),P(B,0xC29A4A);f=cape(None,plis=6,choix=lambda u,v:g if v>.93 else r);tube(o,[(-1.5,.68,.5),(1.5,.68,.5)],.06,8)
    for s in(-1,1):bille(o,(s*1.56,.68,.5),.12,10)
    for k in range(7):u=.04+k*.153;q=f(u,0);anneau(o,(q[0]*1.0,.68,.5),.11,.025,M=rot(0,0,90),seg=14)
    c=P(B,0xC29A4A);tube(c,courbe([(-1.0,.66,.42),(-.7,.62,-.3),(0,.48,-.78),(.7,.62,-.3),(1.0,.66,.42)],18),.045,6)
    for s in(-1,1):tube(c,courbe([(s*.02,.48,-.8),(s*.1,.25,-.9),(s*.12,.02,-.95)],6),.04,6);masse(c,lambda Q,s=s:cap(Q,(s*.12,.02,-.95),(s*.13,-.2,-.97),.04,.1),(s*.12-.2,-.4,-1.2),(s*.12+.2,.2,-.7),80,.05)
@article('dos_roi')
def _():
    r,b,o,n=P(B,0x74242A),P(B,0x22304E),P(B,0xB8924C),P(B,0xD3C6A6)
    def ch(u,v):
        x=abs(u*2-1);a=(u*6)%1-.5;q=(v*7)%1-.5
        if x>.9 or v<.05 or v>.95:return o
        if x>.76 or v<.12 or v>.88:return b
        return o if abs(a)+abs(q)<.2 else b if abs(a)+abs(q)<.36 else r
    f=cape(None,plis=2.2,bas=-2.5,large=(1.05,1.55),choix=ch,ep=.07)
    for k in range(17):q=f(k/16,1);tube(n,[q,q+V(0,-.2,.03)],.022,4)
    m=P(B,0xA58458,'Wood')
    for s in(-1,1):
        q=V(s*.74,.62,-.12)
        for e in(-1,1):bloc(m,q+V(e*.04,.05,0),(.055,.38,.1),(0,0,-e*6),.02)
        anneau(P(B,0x8A8C92,'Metal'),q+V(0,.08,0),.08,.018,seg=12)
    tube(n,courbe([(-.98,.6,.4),(-.74,.6,-.12),(0,.5,-.78),(.74,.6,-.12),(.98,.6,.4)],18),.03,5)
@article('dos_fusee')
def _():
    r,m,n,s_=P(B,0xA22A2A,'SmoothPlastic','D'),P(B,0x8E9298,'Metal','D'),P(B,0x232127,'Leather','D'),P(B,0xE0D6BC,'SmoothPlastic','D')
    for s in(-1,1):
        c=(s*.44,-.5,1.22);tour(r,[(0,-.72),(.28,-.72),(.36,-.64),(.36,.42),(.3,.58),(.16,.68),(.13,.74)],c,1,1,20);tour(m,[(.14,.72),(.17,.74),(.17,.84),(.1,.88),(0,.88)],c,1,1,14);tour(s_,[(.365,-.05),(.372,-.04),(.372,.22),(.365,.23)],c,1,1,20,arc=(20,160));tube(m,[V(*c)+V(0,.84,0),V(*c)+V(s*.05,.98,.02)],.04,6);tube(n,courbe([V(*c)+V(s*.1,.8,.05),V(*c)+V(s*.42,.7,.15),V(*c)+V(s*.46,.1,.1),V(*c)+V(s*.42,-.4,.0)],12),.045,6);tour(m,[(.12,-.72),(.13,-.8),(.27,-1.02),(.24,-1.02),(.1,-.82)],c,1,1,16);anneau(n,(s*.44,-.12,1.22),.37,.035,seg=20);anneau(n,(s*.44,-.95,1.22),.37,.035,seg=20)
    bloc(n,(0,-.5,.94),(.9,.9,.12),b=.05)
    for s in(-1,1):K.ruban(P(B,0x232127,'Leather'),lisse_,lambda h,s=s:s*(.62-.1*h),-1.0,2.6,.2,.06)
    lame(P(B,0x232127,'Leather'),[V(x,-.28,devant(B,x,-.28,.09)) for x in np.linspace(-.7,.7,7)],[.13]*7,(0,0,-1),0,.03,2);bloc(P(B,OR,'Metal'),(0,-.28,devant(B,0,-.28,.13)),(.24,.2,.05),b=.03)
LISSE=[]
def lisse_(Q):
    from scipy.spatial import cKDTree
    if not LISSE:v,t=corps()[B];q=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);q/=np.linalg.norm(q,axis=1)[:,None]+1e-9;c=v[t].mean(1);LISSE.extend([c,q,cKDTree(c)])
    c,q,A=LISSE;d,i=A.query(Q,k=8);return ((Q[...,None,:]-c[i])*q[i]).sum(-1).mean(-1)
# ---------------------------------------------------------------- les skins : chacun sa silhouette. Le pelage est déjà repeint par `couleur`, `ventre` et `nuit` dans Catalogue.luau
def surTete(y,a,ep=0): # un point du crâne, à la hauteur y et à l'angle a (0 : devant)
    v,t=corps()['Tete'];d=V(math.sin(a),0,-math.cos(a));q=v[np.abs(v[:,1]-y)<.09];p=q[np.argmax(q@d-np.abs(q@V(math.cos(a),0,math.sin(a)))*1.6)];return V(p[0],y,p[2])+d*ep
def touffe(nom,c,n,l,w,ouvre=.6,vers=(0,1,.2),g=1,seg=5): # un bouquet de mèches
    r=np.random.default_rng(g)
    for k in range(n):t=k*2.4;d=V(*vers)+V(math.cos(t),0,math.sin(t))*ouvre*((k+.5)/n)**.5;d/=np.linalg.norm(d);q=l*r.uniform(.75,1.1);c0=V(*c);tube(nom,[c0,c0+d*q*.5+V(0,.02,0),c0+d*q+V(0,-.06*q,.03)],[w,w*.8,w*.05],seg)
def dansTorse(coul,mat,pts,ep=.05,r=.03,m=B):tube(P(m,coul,mat),courbe(ligne(m,pts,ep),len(pts)*5),r,6)
@article('pelage_nuit')
def _():
    a,n=P(T,0xAEB6D0,'Fabric','C'),P(B,0x1E1E3A)
    for k,(x,h) in enumerate(((-.16,.0),(.02,.06),(.2,.0),(.36,-.05))):q=courbe([(x*.6,1.24+h,-.1),(x+.1,1.52+h,-.42),(x+.3,1.3+h,-.86),(x+.42,.92+h,-1.0)],12);lame(a,q,np.interp(np.linspace(0,1,len(q)),[0,.35,1],[.2,.3,.03]),(0,.5,-1),-.22,.05,4)
    col(n,.5,.66,.62,86,evase=.34,ep=.06);col(P(B,0x5A5490),.5,.63,.56,90,evase=.3,ep=.02)
    q=ligne(B,[(-.55,.5),(-.3,.18),(0,.04),(.3,.18),(.55,.5)],.05);m=P(B,0xC4CAD8,'Metal');tube(m,courbe(q,18),.022,5);z=devant(B,0,-.12,.07)
    tube(m,[V(.15*math.sin(t),-.12+.15*math.cos(t),z) for t in np.linspace(.6,5.7,14)],[.01,.03,.045,.055,.06,.065,.068,.068,.065,.06,.055,.045,.03,.01],6)
@article('pelage_miel')
def _():
    m,d=P(T,0xC98A1E,'SmoothPlastic','C'),P(T,0xE8B84A,'SmoothPlastic','C');g=[(-.8,.55,-.52,.14),(-.42,.78,-.84,.12),(.1,.86,-.86,.13),(.55,.6,-.72,.14),(.95,.62,-.2,.13),(-1.0,.66,.1,.12),(.7,.5,.72,.14),(-.5,.42,.86,.14),(.1,.62,.96,.12)]
    masse(m,lambda Q:np.maximum(uni(.1,sup(Q,(0,.62,.06),(1.12,.8,1.0),2.2),*[cap(Q,(x*.8,1.0,z*.8),(x,y,z),r*.9,r) for x,y,z,r in g]),np.minimum(.86-Q[...,1],uni(.06,*[cap(Q,(x*.86,1.1,z*.86),(x,y,z),r*1.02,r*1.1) for x,y,z,r in g]))),(-1.4,.2,-1.3),(1.4,1.6,1.3),1100,.045)
    b,n,w=P(T,0xD9A42C,'Fabric','C'),P(T,NOIR,'Fabric','C'),P(T,0xDFE6EA,'Glass','C');c=V(.42,1.72,-.1);masse(None,lambda Q:sup(Q,c,(.2,.18,.28),2),c-.4,c+.4,260,.035,(b,n),lambda C:((C[:,2]-c[2])*7.5+.4)%1<.45);bille(n,c+V(0,.03,-.3),.12,9)
    for s in(-1,1):lame(w,[c+V(s*.08,.12,.0),c+V(s*.3,.34,.06),c+V(s*.42,.4,.12)],[.08,.24,.06],(0,.2,1),.05,.015,3);tube(n,[c+V(s*.04,.1,-.36),c+V(s*.12,.24,-.5)],.015,4)
    o,e,h=P(B,0xD0902A,'SmoothPlastic'),P(B,0x8A5316,'SmoothPlastic'),P(B,0xEDBE58,'SmoothPlastic')
    for x,y,q in((0,0,o),(.33,.19,h),(-.33,.19,o),(.33,-.19,o),(-.33,-.19,h),(0,.38,h),(0,-.38,o)):
        y-=.35;z=devant(B,x,y,.02);nx=math.degrees(math.atan(x*.7));M=rot(-90,0,0);tour(e,[(.2,-.03),(.2,.05),(.15,.05)],(x,y,z),1,1,6,rot(0,nx,0)@M);tour(q,[(.155,.035),(0,.05)],(x,y,z),1,1,6,rot(0,nx,0)@M)
    for s in('Right','Left'):k=1 if s=='Right' else -1;f=P(s+'UpperArm',0xC98A1E,'SmoothPlastic');masse(f,lambda Q,k=k:np.maximum(uni(.08,sup(Q,(0,.19,0),(.41,.46,.43),2),*[cap(Q,(x*k,.2,z),(x*k*1.1,y,z*1.1),.09,.1) for x,z,y in((.34,-.12,-.18),(.3,.2,-.05),(.05,-.36,-.1))]),np.minimum(.12-Q[...,1],uni(.05,*[cap(Q,(x*k,.3,z),(x*k*1.1,y,z*1.1),.1,.11) for x,z,y in((.34,-.12,-.18),(.3,.2,-.05),(.05,-.36,-.1))]))),(-.6,-.4,-.6),(.6,.8,.6),300,.045)
@article('pelage_rose')
def _():
    a,b,w=P(T,0xC23A72,'SmoothPlastic','C'),P(T,0xE8DCE0,'SmoothPlastic','C'),P(T,0xE6E0D8,'SmoothPlastic','C')
    for s in(-1,1):
        c=V(s*.62,1.98,.0);tube(w,[(s*.46,1.1,.0),(s*.6,1.7,.0)],.045,7);M=rot(0,-s*14,-s*8)@rot(-90,0,0);tour(None,[(0,-.09),(.3,-.1),(.42,-.07),(.46,0),(.42,.07),(.3,.1),(0,.09)],c,1,1,48,M,None,lambda t,y,a=a,b=b:a if (t/6.283*3)%1<.5 else b)
        for z in(-1,1):tube(b,[c+M@V(r*math.cos(r*15),z*.1,r*math.sin(r*15)) for r in np.linspace(.03,.4,26)],.022,4)
    q=P(B,0xB02E64);c=V(0,.44,-.74);bille(q,c,(.13,.13,.1),10)
    for s in(-1,1):masse(q,lambda Q,s=s:moins(.03,sup((Q-c-V(s*.34,.03,.02))@rot(0,-s*18,s*10),(0,0,0),(.3,.22,.1),2.4),cap(Q,c+V(s*.3,.03,-.16),c+V(s*.56,.07,-.1),.05,.07)),c-V(.8,.45,.4),c+V(.8,.45,.4),260,.04);lame(q,[c+V(s*.06,-.08,0),c+V(s*.18,-.34,-.1),c+V(s*.26,-.62,-.17)],[.12,.2,.26],(0,0,-1),.1,.04,3)
    f=lambda k:lambda p:(0xE8DCE0,'Fabric') if (math.atan2(p[2]-k[1],p[0]-k[0])/6.283*2+p[1]*2.1)%1<.42 else None
    membre('UpperArm',.02,f((0,0)),340);membre('LowerArm',.02,f((0,-.1)),260);membre('UpperLeg',.02,f((.18,0)),320);membre('LowerLeg',.02,f((.1,-.12)),240)
@article('pelage_toxique')
def _():
    g,j,v,k=P(T,0x2E332C,'Leather'),P(T,0xB89C28,'Metal'),P(T,0x8CC83C,'Glass'),0x8FE03A
    masse(g,lambda Q:uni(.08,sup(Q,(0,-.02,-.86),(.44,.32,.36),2.2),sup(Q,(0,-.02,-1.18),(.2,.2,.14),2)),(-.7,-.5,-1.5),(.7,.5,-.4),520,.04);tour(P(T,0x4A4E46,'Metal'),[(.2,0),(.22,.05),(.21,.12),(.12,.12)],(0,-.02,-1.26),1,1,18,rot(-90,0,0))
    for q in range(5):bloc(P(T,NOIR),(0,-.12+q*.05,-1.385),(.22-.05*abs(q-2),.018,.02),b=.005)
    for s in(-1,1):M=rot(-62,-s*52,0);tour(j,[(0,-.1),(.2,-.1),(.23,-.05),(.23,.16),(.19,.2),(.12,.18),(0,.18)],(s*.5,-.1,-.96),1,1,18,M);tube(g,courbe([(s*.42,.05,-.8),(s*1.0,.16,-.5),(s*1.38,.24,.0),(s*1.0,.26,.7),(0,.3,.92)],14),.05,6)
    p=P(T,k,'Neon','C')
    for q,(y,z,h) in enumerate(((1.2,-.42,.36),(1.28,-.1,.52),(1.22,.24,.46),(1.02,.56,.38),(.7,.8,.3))):d=V(0,1,.25+z*.6);cristal(p,(0,y-.05,z),d,h,.09,5)
    for q in range(4):y=.3-q*.24;w=.5+.1*q;dansTorse(k,'Neon',[(-w,y+.1),(-w*.5,y+.02),(-.09,y-.05)],.04,.032);dansTorse(k,'Neon',[(w,y+.1),(w*.5,y+.02),(.09,y-.05)],.04,.032)
    dansTorse(k,'Neon',[(0,.4),(0,0),(0,-.5)],.04,.036)
    for q in range(4):y=.35-q*.36;cristal(P(B,k,'Neon'),(0,y,devant(B,0,y,-.04,True)),(0,.45,1),.34,.08,5)
    for s in('Right','Left'):x=1 if s=='Right' else -1;f=P(s+'UpperArm',k,'Neon');cristal(f,(x*.2,.4,0),(x*.7,1,.1),.36,.08,5);cristal(f,(x*.34,.22,.05),(x*1,.5,.2),.28,.07,5)
    poignet('LowerArm',.0,.27,.06,0xB89C28,'Metal',c=(0,-.1))
@article('pelage_or')
def _():
    o,b=P(T,0xC9973A,'Metal','C'),P(T,0x274A86,'Fabric','C')
    def f(Q):A=sym(Q);e=uni(.12,sup(Q,(0,.52,.2),(1.36,.96,1.12),2.3),sup(A,(1.02,-.18,.1),(.46,.72,.5),2.4));i=uni(.12,sup(Q,(0,.5,.2),(1.27,.88,1.03),2.3),sup(A,(.92,-.18,.06),(.42,.8,.46),2.4));return np.maximum(moins(.03,moins(.02,e,i),sup(Q,(0,.12,-1.2),(1.0,.72,1.02),2.6)),-.86-Q[...,1])
    masse(o,f,(-1.7,-1.0,-1.2),(1.7,1.7,1.5),1500,.05);e=lambda Q:(lambda A:uni(.12,sup(Q,(0,.52,.2),(1.36,.96,1.12),2.3),sup(A,(1.02,-.18,.1),(.46,.72,.5),2.4)))(sym(Q))
    for y in np.arange(-.74,1.0,.175): # les plis bleus de la coiffe, un par un, interrompus par le visage
        L=[]
        for t in np.linspace(-1.571,4.712,61):
            d=V(math.cos(t),0,math.sin(t));q=V(0,y,.18)+np.linspace(1.9,.5,260)[:,None]*d;k=np.argmax(e(q)<0);p=q[k]
            if sup(p[None],(0,.12,-1.2),(1.06,.78,1.06),2.6)[0]<0 or e(p[None])[0]>.05:
                if len(L)>3:tube(b,L,.045,5)
                L=[]
            else:L.append(p)
        if len(L)>3:tube(b,L,.045,5)
    tube(o,courbe([(-1.12,.72,-.55),(-.6,.96,-.86),(0,1.02,-.95),(.6,.96,-.86),(1.12,.72,-.55)],16),.085,7)
    r=P(T,0x9A2A28,'Glass','C');tube(o,courbe([(0,.98,-.98),(0,1.2,-1.12),(.05,1.4,-.98),(0,1.58,-1.05),(0,1.62,-1.2)],14),.065,7);masse(o,lambda Q:sup(Q,(0,1.45,-1.03),(.18,.2,.06),2),(-.3,1.1,-1.3),(.3,1.8,-.8),160,.035)
    for s in(-1,1):bille(r,(s*.05,1.65,-1.24),.025,6)
    c=[P(B,q,m) for q,m in((0xC9973A,'Metal'),(0x2A6E78,'SmoothPlastic'),(0x274A86,'SmoothPlastic'),(0xC9973A,'Metal'),(0x8E2A2A,'SmoothPlastic'),(0xC9973A,'Metal'))]
    def g(x,y,z):e=math.hypot(x*.9,(y-.78)*1.15)/(1.0 if z<0 else .9);return c[int((e-.3)/.115)] if .3<e<.98 else None
    etoffe(B,.075,zones(g),1500);z=devant(B,0,-.42,.05);cristal(P(B,0x9A2430,'Glass'),(0,-.62,z),(0,1,0),.36,.13,6)
    for s in('Right','Left'):anneau(P(s+'UpperArm',0xC9973A,'Metal'),(0,-.12,0),.37,.05,h=2);anneau(P(s+'LowerArm',0x274A86,'SmoothPlastic'),(0,-.0,-.1),.25,.05,h=2)
    poignet('LowerArm',-.18,.24,.045,0xC9973A,'Metal',c=(0,-.16));p=[(0,y,devant(LT,0,y,.08)) for y in(.12,-.1,-.3)]+[(0,-.62,-.86)];lame(P(LT,0xC9973A,'Metal'),p,[.5,.54,.5,.4],(0,0,-1),.05,.05,4);lame(P(LT,0x274A86),[V(*q)-V(0,0,.035) for q in p],[.2,.22,.2,.16],(0,0,-1),.05,.03,2)
@article('pelage_galaxie')
def _():
    a,b,c_=P(T,0xC69A78,'SmoothPlastic','C'),P(T,0x8A5AA8,'SmoothPlastic','C'),P(T,0x6E9AC0,'SmoothPlastic','C');M=rot(16,0,-15);c=(0,1.12,.05)
    for nm,r0,r1 in((a,1.62,1.86),(b,1.9,2.08),(c_,2.12,2.2)):tour(nm,[(r0,.02),(r1,.02),(r1,-.02),(r0,-.02),(r0,.02)],c,1,1,54,M)
    q=V(*c)+M@V(1.86,.02,.9);masse(None,lambda Q:np.linalg.norm(Q-q,axis=-1)-.21+bruit(Q,5)*.02,q-.35,q+.35,200,.05,(P(T,0x6A8EC4,'SmoothPlastic','C'),P(T,0xC9CCD6,'SmoothPlastic','C')),lambda C:bruit(C,4,1)>.35);r=np.random.default_rng(8)
    for k in range(7):t=k*.9;e=r.uniform(1.65,2.15);cristal(P(T,0xF0E6B8,'Neon','C'),V(*c)+M@V(e*math.cos(t),.05,e*math.sin(t)),(0,1,0),.12,.035,4)
    et=[P(B,q_,'Neon') for q_ in(0xF2ECD0,0x8FD0F0,0xE09AD8)]
    for k in range(26):
        x,y=r.uniform(-.9,.9),r.uniform(-1.0,.5);z=devant(B,x*.8,y,.01,k%2>0);etoile(et[k%3],(x*.8,y,z),r.uniform(.03,.075),.02,4,creux=.3)
    def bande(x,y,z):
        d=y-(x*.75-.22)+.08*math.sin(x*5);return None if z>0 or abs(d)>.2 or y>.6 else P(B,0xB65CC0,'SmoothPlastic') if abs(d)<.07 else P(B,0x5A3AA0,'SmoothPlastic')
    etoffe(B,.022,zones(bande),420)
    for m in('UpperLeg','UpperArm'):
        for s,k in(('Right',1),('Left',-1)):
            v,t=corps()[m]
            for q in r.integers(0,len(v),7):p=v[q]*V(k,1,1);cristal(P(s+m,0xF2ECD0,'Neon'),p*V(1.02,1,1.02),(p[0],.3,p[2]),.07,.025,4)
@article('pelage_diamant')
def _():
    a,b=P(T,0x8CC8E8,'Glass','C'),P(T,0xCDEBF6,'Glass','C')
    for k,(x,z,l,w) in enumerate(((0,-.42,.95,.17),(.32,-.38,.72,.14),(-.32,-.38,.68,.14),(.58,-.2,.5,.12),(-.58,-.2,.54,.12),(.16,.02,.8,.15),(-.18,.05,.7,.14),(0,.36,.62,.14),(.4,.3,.5,.12),(-.42,.3,.48,.12))):cristal((a,b)[k%2],(x,1.0-.25*abs(x),z),(x*.75,1,z*.5+.08),l,w,6)
    for s in('Right','Left'):
        k=1 if s=='Right' else -1
        for q,(x,z,l) in enumerate(((.12,0,.62),(.3,-.12,.48),(.28,.16,.42),(.02,.2,.4),(.05,-.22,.36))):cristal(P(s+'UpperArm',(0x8CC8E8,0xCDEBF6)[q%2],'Glass'),(k*x,.36-x*.5,z),(k*(x*1.6+.1),1-x,z*1.3),l,.11,6)
        cristal(P(s+'UpperLeg',0xCDEBF6,'Glass'),(k*.2,-.1,-.72),(k*.12,.3,-1),.22,.13,6)
    for q in range(5):y=.45-q*.33;cristal(P(B,(0x8CC8E8,0xCDEBF6)[q%2],'Glass'),((q%2-.5)*.24,y,devant(B,0,y,-.06,True)),((q%2-.5)*.4,.6,1),.52-.05*q,.12,6)
    z=devant(B,0,-.1,.02);M=rot(-90,0,0);tour(P(B,0xAEB6C0,'Metal'),[(.36,-.02),(.4,.0),(.38,.06),(.3,.06)],(0,-.1,z),1,1,6,M);A=[(.31,.05),(.22,.15),(0,.17)];tour(P(B,0x4C9CD0,'Glass'),A,(0,-.1,z),1,1,6,M)
    for t in range(6):q=t*math.pi/3+.52;cristal(P(B,0xCDEBF6,'Glass'),(.4*math.cos(q),-.1+.4*math.sin(q),z+.03),(math.cos(q),math.sin(q),-.25),.26,.07,5)
@article('pelage_flamme')
def _():
    c=[P(T,q,'Neon','C') for q in(0xB8301A,0xE0701E,0xF2B63A)];r=np.random.default_rng(5)
    for k in range(17):t=k*2.4;e=.62*((k+.5)/17)**.5;x,z=e*math.cos(t),e*math.sin(t)+.1;flamme(c[k%3],(x,1.12-.2*e,z),(1.05-.75*e)*r.uniform(.85,1.15),.17-.05*(k%3)*.6,(.14*math.cos(t),.12+.14*math.sin(t)))
    for q in range(6):y=.55-q*.24;z=devant(B,0,y,-.08,True)
    for q in range(6):y=.5-q*.26;flamme(P(B,(0xB8301A,0xE0701E,0xF2B63A)[q%3],'Neon'),((q%2-.5)*.26,y,devant(B,0,y,-.08,True)),.5-.03*q,.14,(0,.3))
    for s in('Right','Left'):
        k=1 if s=='Right' else -1
        for q,(x,z,l) in enumerate(((.05,0,.62),(.26,-.12,.46),(.24,.15,.44),(.02,.22,.36))):flamme(P(s+'UpperArm',(0xE0701E,0xB8301A,0xF2B63A)[q%3],'Neon'),(k*x,.42-x*.7,z),l,.13,(k*(.1+x*.5),z*.4))
    for q in(((-.5,.3),(-.3,.1),(-.36,-.12),(-.1,-.3),(-.16,-.6)),((.55,.1),(.3,-.06),(.38,-.34),(.12,-.5)),((-.1,-.3),(.12,-.5),(.06,-.8),(.2,-1.05)),((-.36,-.12),(-.62,-.3),(-.6,-.62)),((.38,-.34),(.66,-.5),(.62,-.85))):dansTorse(0xE8802A,'Neon',q,.018,.03)
    for s in('Right','Left'):k=1 if s=='Right' else -1;v,t=corps()['UpperLeg'];f=lambda x,y:V(k*x,y,K.devant(v,t,x,y)-.015);tube(P(s+'UpperLeg',0xE8802A,'Neon'),[f(.0,.15),f(.16,-.02),f(.08,-.2),f(.22,-.36)],.028,5)
@article('pelage_roi')
def _():
    o,v=P(T,0xC9973A,'Metal','C'),P(T,0x5E1626,'Fabric','C');c=(0,.98,.05);w=P(T,0xDDD6C8,'Fabric','C');anneau(w,(0,.94,.05),.99,.12,ez=.95,bosse=.3,seg=36);masse(v,lambda Q:np.maximum(sup(Q,(0,1.3,.05),(.86,.46,.82),2.1)+.03*np.cos(np.arctan2(Q[...,0],Q[...,2]-.05)*8),.98-Q[...,1]),(-1,.9,-1),(1,1.9,1.1),420,.05);anneau(o,(0,1.07,.05),.95,.055,ez=.95,h=1.6)
    for k in range(4):a=k*math.pi/4;tube(o,[V(math.cos(a)*x,y,.05+math.sin(a)*x*.95) for x,y in((-.95,1.05),(-.98,1.4),(-.7,1.75),(0,1.88),(.7,1.75),(.98,1.4),(.95,1.05))],.05,6)
    for k in range(8):a=k*math.pi/4+.39;bille(P(T,(0x9A2430,0x2C6FB0)[k%2],'Glass','C'),(math.cos(a)*1.0,1.09,.05+math.sin(a)*.95),.06,8);bille(o,(math.cos(a-.39)*.98,1.42,.05+math.sin(a-.39)*.93),.06,7)
    bille(P(T,0x3E78C0,'Glass','C'),(0,1.98,.05),.12,12);bloc(o,(0,2.18,.05),(.05,.2,.05),b=.01);bloc(o,(0,2.2,.05),(.15,.05,.05),b=.01)
    h,n=P(B,0xDDD6C8),P(B,NOIR);M=rot(-14)
    def f(x,y,z):e=math.hypot(x*.86,(y-.8)*1.0);return h if e<.86 and y<.72 else None
    etoffe(B,.11,zones(f),1000);anneau(h,(0,.66,.0),.64,.13,ez=.92,M=rot(-8),bosse=.3,seg=34);r=np.random.default_rng(6)
    for k in range(18):
        a=k*2*math.pi/18;e=.66 if k%2 else .84;x,y=math.sin(a)*e*1.1,.8-abs(.62 if k%2 else .76)*(.75+.25*abs(math.cos(a)));d=math.cos(a)<0
        try:z=devant(B,x*.8,y,.12,d)
        except ValueError:continue
        bille(n,(x*.8,y,z),(.03,.07,.02),6)
    c2=P(B,0xC9973A,'Metal');q=ligne(B,[(-.6,.45),(-.4,.05),(0,-.16),(.4,.05),(.6,.45)],.15);tube(c2,courbe(q,22),.04,6);z=devant(B,0,-.36,.12);tour(c2,[(0,-.03),(.19,-.03),(.22,.02),(.17,.06),(.13,.04),(0,.04)],(0,-.36,z),1,1,20,rot(-90,0,0));bille(P(B,0x9A2430,'Glass'),(0,-.36,z-.05),(.1,.1,.05),10);poignet('LowerArm',-.1,.27,.07,0xC9973A,'Metal',c=(0,-.13))
@article('pelage_lune')
def _():
    m=P(T,0xE6DDB0,'Neon');c=V(0,.75,1.12);A=np.linspace(-2.45,1.0,26);tube(m,[c+V(1.5*math.cos(a)*1.0,1.5*math.sin(a),.05) for a in A],[.02+.25*math.sin((k+.0)/25*math.pi)**.8 for k in range(26)],10);f=P(T,0x8E94B0);r=np.random.default_rng(9)
    for k,(a,l) in enumerate(((-2.0,.3),(-1.35,.5),(.75,.45))):p=c+V(1.5*math.cos(a),1.5*math.sin(a)-.15,.05);tube(f,[p,p-V(0,l,0)],.012,4);etoile(P(T,0xE6DDB0,'Neon'),p-V(0,l+.13,0),.15,.05)
    for x,y,q in((.0,.95,.2),(-.42,1.02,.12),(.44,1.08,.1)):
        try:z=K.devant(*corps()['Tete'],x,y)
        except ValueError:continue
    g,d=P(B,0xA4ABC6,'SmoothPlastic'),P(B,0x767E9E,'SmoothPlastic')
    for x,y,q in((-.42,.12,.2),(.3,.3,.14),(.5,-.3,.24),(-.1,-.32,.13),(-.5,-.62,.17),(.12,-.78,.2)):
        z=devant(B,x,y,.0);M=rot(0,math.degrees(math.atan(x*.95)),0)@rot(-90,0,0);tour(g,[(q*.72,.0),(q*.85,.05),(q,.05),(q*1.16,-.04)],(x,y,z),1,1,16,M);tour(d,[(q*.78,.012),(0,.004)],(x,y,z-.0),1,1,16,M)
    for s in('Right','Left'):
        k=1 if s=='Right' else -1
        for x,y,z,q,t in((.34,.24,0,.12,90),(.22,.02,-.3,.09,35)):M=rot(0,k*-t,0)@rot(-90,0,0);tour(P(s+'UpperArm',0xA4ABC6,'SmoothPlastic'),[(q*.7,.0),(q*.85,.05),(q,.05),(q*1.2,-.05)],(k*x,y,z),1,1,14,M);tour(P(s+'UpperArm',0x767E9E,'SmoothPlastic'),[(q*.78,.015),(0,.01)],(k*x,y,z),1,1,14,M)
@article('pelage_dechet')
def _():
    j,n,g=P(B,0xB58E22,'Metal'),P(B,0x25242A,'SmoothPlastic'),0x7FAE2E;c=(0,-.42,-.02);cot=[(1.27,-.72),(1.33,-.7),(1.33,-.62),(1.26,-.58),(1.26,-.22),(1.33,-.18),(1.33,-.08),(1.26,-.04),(1.26,.36),(1.33,.4),(1.33,.5),(1.27,.54),(1.18,.52),(1.16,.3)]
    tour(j,cot,c,1,.84,34,None,lambda t,k,p:p-V(.06*math.cos(t),0,.05*math.sin(t))*max(0,math.cos(t+.5))**10);tour(P(B,0x6E4A2A,'CorrodedMetal'),[(1.275,-.56),(1.268,-.5),(1.264,-.42)],c,1,.84,34)
    M=rot(-90,0,0);z=-1.1;tour(n,[(.38,0),(.36,.03),(0,.03)],(0,-.42,z),1,1,3,rot(0,0,0)@M@rot(0,30,0));tour(P(B,0xD9B52C,'SmoothPlastic'),[(.29,.032),(.28,.045),(0,.045)],(0,-.42,z),1,1,3,M@rot(0,30,0));bloc(n,(0,-.36,z-.055),(.045,.17,.02),b=.008);bille(n,(0,-.51,z-.055),(.03,.03,.015),6)
    s_=P(B,g,'SmoothPlastic');G=[(t,h,r) for t,h,r in((-1.2,-.5,.11),(-1.9,-.25,.1),(-.6,-.35,.12),(.3,-.2,.1),(1.2,-.55,.12),(2.1,-.3,.11),(2.9,-.2,.1))]
    masse(s_,lambda Q:uni(.06,(lambda a:np.hypot(np.hypot(Q[...,0],(Q[...,2]+.02)/.84)-1.27,(Q[...,1]-.12)*.9)-.09)(0),*[cap(Q,(1.29*math.cos(t),.1,-.02+1.09*math.sin(t)),(1.33*math.cos(t),h,-.02+1.13*math.sin(t)),r*.8,r) for t,h,r in G]),(-1.6,-.8,-1.4),(1.6,.4,1.4),900,.055)
    for s in(-1,1):K.ruban(P(B,0x25242A,'Leather'),lisse_,lambda h,s=s:s*(.6-.06*h),-.0,3.1,.2,.07)
    h=P(T,g,'SmoothPlastic','C');G2=[(-.75,.62,-.6,.12),(.2,.72,-.88,.13),(.85,.5,-.45,.13),(-1.02,.5,.2,.12),(.6,.4,.78,.13),(-.4,.45,.92,.12)];masse(h,lambda Q:np.maximum(uni(.1,sup(Q,(0,.64,.06),(1.1,.78,.98),2.2),*[cap(Q,(x*.8,1.0,z*.8),(x,y,z),r*.9,r) for x,y,z,r in G2]),np.minimum(.9-Q[...,1],uni(.06,*[cap(Q,(x*.86,1.1,z*.86),(x,y,z),r*1.02,r*1.1) for x,y,z,r in G2]))),(-1.4,.2,-1.3),(1.4,1.6,1.3),1000,.045)
    f=P(T,0xC6C2B4,'SmoothPlastic','C');tube(f,[(.1,1.44,-.2),(.62,1.5,.12)],.03,6)
    for q in range(4):tube(f,[(.2+q*.1,1.38,-.3+q*.06),(.12+q*.1,1.58,.02+q*.06)],.016,4)
    bille(f,(.72,1.52,.18),(.16,.1,.14),8)
@article('pelage_ombre')
def _():
    n,v=P(T,0x24212E,'Fabric','C'),P(T,0x5C4A84,'Fabric','C');c,r=(0,.44,.18),(1.42,1.08,1.2);capuche(n,c,r,(0,.16,-1.2),(1.0,.66,.9),lambda Q,e:uni(.2,e,pointe(Q,(0,1.3,.5),(0,1.6,1.0),(0,1.55,1.5),.42)),1300);bord(v,(0,.18),(.98,.64),.05,z=peau_capuche(c,r))
    f=P(T,0x131118);masse(f,lambda Q:np.maximum(K.sup(Q,(0,.3,-.55),(1.0,.3,.36),2.4),Q[...,2]+.45),(-1.2,-.1,-1.1),(1.2,.7,-.3),500,.045)
    for s in(-1,1):lame(P(T,0xD6CFF0,'Neon'),[(s*.2,.24,-.965),(s*.42,.3,-.95),(s*.66,.42,-.86)],[.03,.13,.03],(0,0,-1),0,.02,3)
    b=P(B,0x24212E);R=np.random.default_rng(12)
    def g(u,w):t=-math.pi/2+2*math.pi*u;e=.66+.5*w**.7;d=.34*abs(math.sin(u*math.pi*9))*(w>.99);return V(e*math.cos(t)*1.08,.74-(1.1-d*1.5)*w,e*math.sin(t)*.92+.02)
    nappe(b,g,54,8,.05);bille(P(B,0x7A62B0,'Glass'),(0,.5,-.8),(.11,.14,.07),8);anneau(P(B,0x8A8C9A,'Metal'),(0,.5,-.78),.13,.025,M=rot(90,0,0),seg=14)
@article('pelage_epice')
def _():
    w,b,p,r_=P(T,0xE2DACB,'SmoothPlastic','C'),P(T,0x8A5228,'Fabric','C'),P(T,0xA0662F,'Fabric','C'),P(T,0xB03038,'SmoothPlastic','C');c=V(0,1.05,.05)
    bloc(b,c+V(0,.22,0),(1.3,.55,1.2),b=.05);K.ajoute(b,*(lambda A,F:(A[F].reshape(-1,3),np.arange(6).reshape(-1,3),norm(A[F].reshape(-1,3),np.arange(6).reshape(-1,3))))(np.array([c+V(-.65,.48,-.6),c+V(.65,.48,-.6),c+V(0,1.05,-.6),c+V(-.65,.48,.6),c+V(.65,.48,.6),c+V(0,1.05,.6)]),np.array([(0,2,1),(3,4,5)])))
    for s in(-1,1):
        bloc(p,c+V(s*.5,.72,0),(1.35,.12,1.6),(0,0,-s*42),.04);M=rot(0,0,-s*42);o=c+V(s*.5,.72,0)
        def f(u,q,s=s):x=u*2-1;return o+M@V(s*(-.68+1.34*q*(1-.14*abs(math.sin(u*math.pi*5)))) ,.085+.02*math.sin(u*9+q*6),x*.82)
        nappe(w,f,26,6,.05)
        for k in range(5):q=o+M@V((k%2-.5)*.5+.05*s,.13,-.6+k*.3);bille((r_,P(T,0x4E8E4A,'SmoothPlastic','C'),P(T,0xC79A34,'SmoothPlastic','C'))[k%3],q,(.075,.06,.075),8)
        for k in range(5):q=o+M@V(s*.66,.03,-.68+k*.34);tube(w,[q,q-V(0,.16+.08*(k%2),0)],[.045,.02],5)
    bloc(P(T,0xE0B040,'Neon','C'),c+V(0,.32,-.62),(.3,.3,.04),b=.03);bloc(w,c+V(0,.32,-.65),(.035,.34,.03),b=.01);bloc(w,c+V(0,.32,-.65),(.34,.035,.03),b=.01);bloc(b,c+V(.38,1.12,.3),(.2,.42,.2),b=.03);bloc(w,c+V(.38,1.34,.3),(.26,.08,.26),b=.03)
    def zig(m,y,r,ez=1,c0=(0,0),n=7,a=.06):
        for s,k in(('Right',1),('Left',-1)):tube(P(s+m,0xE2DACB,'SmoothPlastic'),[V(k*c0[0]+r*math.cos(t),y+a*(1 if q%2 else -1),c0[1]+r*ez*math.sin(t)) for q,t in enumerate(np.linspace(0,2*math.pi,n*2+1))],.032,5)
    zig('LowerArm',.08,.27,1,(0,-.08));zig('LowerLeg',.08,.36,1.05,(.13,-.15));C=corps()[B]
    q=[];
    for k in range(27):t=k/26*2*math.pi-math.pi/2;q.append(V(1.2*math.cos(t),-.72+.07*(1 if k%2 else -1),(.93 if math.sin(t)<0 else .93)*math.sin(t)))
    tube(P(B,0xE2DACB,'SmoothPlastic'),q,.035,5)
    for k,y in enumerate((.12,-.18,-.48)):bille(P(B,(0xB03038,0x4E8E4A,0xC79A34)[k],'SmoothPlastic'),(0,y,devant(B,0,y,.02)),(.11,.11,.08),10)
    n=P(B,0xA02E34);c=V(0,.44,-.74);bille(n,c,(.1,.1,.08),8)
    for s in(-1,1):masse(n,lambda Q,s=s:sup((Q-c-V(s*.28,.0,.02))@rot(0,-s*16,0),(0,0,0),(.24,.06+.0,.09),2)-.05*np.clip(np.abs(Q[...,0])*3-.2,0,1.4),c-V(.7,.4,.3),c+V(.7,.4,.3),200,.04)
@article('pelage_ecureuil')
def _():
    g,p=P(T,0x6E4A2A,'Fabric','C'),P(T,0xC08A4E,'Fabric','C');tour(g,[(1.02,-.06),(1.12,.0),(1.1,.16),(.95,.4),(.66,.58),(.3,.68),(.1,.7),(.08,.95),(.0,.97)],(0,.92,.06),1,.95,32,rot(0,0,-6),lambda t,k,q:q*V(1+.03*math.cos(t*14+k*3.14),1,1+.03*math.cos(t*14+k*3.14)))
    for y,r_,n in((.1,1.12,18),(.3,1.04,16),(.48,.84,12)):
        for k in range(n):t=k*2*math.pi/n+y*8;q=rot(0,0,-6)@V(r_*math.cos(t),y,r_*.95*math.sin(t))+V(0,.92,.06);bille(p if (k+int(y*10))%2 else g,q,(.13,.1,.13),6)
    c=P(T,0xD9C29A);d=P(T,0xE8E2D0,'SmoothPlastic')
    for s in(-1,1):bloc(d,(s*.055,-.25,-.93),(.1,.2,.05),(8,0,0),.02);bille(c,(s*.36,-.12,-.8),(.27,.21,.2),12)
    o=P('Left'+'Hand',0x7A5230);a=P(B,0x9A6A34);h=P(B,0x5E3E22);z=devant(B,0,-.3,.12);masse(a,lambda Q:uni(.05,sup(Q,(0,-.4,z),(.24,.3,.2),2),pointe(Q,(0,-.62,z),(0,-.72,z),(0,-.8,z),.08)),(-.5,-1,z-.4),(.5,.1,z+.4),260,.04);tour(h,[(.29,-.02),(.3,.05),(.22,.17),(.07,.21),(.05,.34),(0,.35)],(0,-.24,z),1,.9,18)
    q,l,e=P(LT,0x9A4A20),P(LT,0xC88A4E),None;pt=courbe([(0,-.1,.7),(0,-.1,1.5),(0,.7,2.15),(0,1.9,2.1),(0,2.75,1.75),(0,2.95,2.35),(0,2.45,2.75)],30);rr=np.interp(np.linspace(0,1,len(pt)),[0,.12,.45,.7,.88,1],[.3,.5,.72,.68,.45,.12]);n=[]
    for k in range(len(pt)):
        u=pt[min(k+1,len(pt)-1)]-pt[max(k-1,0)]
    masse(None,lambda Q:uni(.12,*[cap(Q,pt[k],pt[k+3] if k+3<len(pt) else pt[-1],rr[k],rr[min(k+3,len(rr)-1)]) for k in range(0,len(pt)-1,3)])+.05*np.sin(np.arctan2(Q[...,0],Q[...,2]-1.9)*0+Q[...,0]*13)*np.sin(Q[...,1]*7+Q[...,2]*5),(-1.1,-.9,.3),(1.1,3.6,3.3),1700,.085,(q,l),lambda C:(np.abs(C[:,0])<.26)&(C[:,2]>1.5))
@article('pelage_renard')
def _():
    r,n,w=P(T,0xC4581E,'Fabric','C'),P(T,0x2A2024,'Fabric','C'),P(T,0xD9CDBA,'Fabric','C')
    for s in(-1,1):
        f=lambda Q,s=s:(lambda q:moins(.05,np.maximum(sup(q,(0,.0,0),(.5,1.25,.26),1.7),-.05-q[...,1]),sup(q,(0,.12,-.2),(.32,.9,.2),1.7)))((Q-V(s*.72,.92,.06))@rot(0,-s*12,-s*14))
        g=lambda C,s=s:np.where(((C-V(s*.72,.92,.06))@rot(0,-s*12,-s*14))[:,1]>.72,1,np.where((((C-V(s*.72,.92,.06))@rot(0,-s*12,-s*14))[:,2]<-.0)&(np.abs(((C-V(s*.72,.92,.06))@rot(0,-s*12,-s*14))[:,0])<.26),2,0))
        masse(None,f,V(s*.9-.85,.7,-.5),V(s*.9+.85,2.4,.6),700,.045,(r,n,w),g)
    b=P(T,0xD9CDBA)
    for s in(-1,1):
        for k,(y,z,l) in enumerate(((.18,-.02,.5),(.0,-.16,.52),(-.16,-.32,.42),(.3,.14,.36))):lame(b,[(s*1.0,y,z-.1),(s*1.35,y-.1,z+.04),(s*(1.3+l*.6),y-.36,z+.2)],[.26,.24,.02],(0,.3,-1),-.2,.05,3)
    a,c=P(B,0x2F5A42),P(B,0xB8955A);M=rot(-8);tour(None,[(.62+.16*math.cos(t),.17*math.sin(t)) for t in np.linspace(3.14,-3.14,13)],(0,.66,.0),1,.94,30,M,None,lambda t,y:c if abs(y-.05)<.035 or (t/6.283*10)%1<.14 else a);q=[V(-.36,.58,-.72)]+[V(-.4,y,devant(B,-.4,y,.09)) for y in(.3,0,-.3,-.55)];nappe(None,lambda u,v:(lambda k:q[k]*(1-(v*4-k))+q[min(k+1,4)]*(v*4-k))(min(int(v*4),3))+V((u-.5)*.42,0,.03*math.sin(u*6)),6,12,.06,lambda u,v:c if abs(u-.5)<.09 or (v*5)%1<.16 else a)
    for k in range(6):p=q[-1]+V((k/5-.5)*.4,0,0);tube(a,[p,p-V(0,.16,0)],.022,4)
    e,h=P(LT,0xC4581E),P(LT,0xD9CDBA);pt=courbe([(0,-.1,.7),(0,-.2,1.5),(0,-.1,2.4),(0,.25,3.2),(0,.6,3.7)],20);rr=np.interp(np.linspace(0,1,len(pt)),[0,.2,.6,.85,1],[.3,.62,.78,.5,.06]);masse(None,lambda Q:uni(.12,*[cap(Q,pt[k],pt[min(k+3,len(pt)-1)],rr[k],rr[min(k+3,len(rr)-1)]) for k in range(0,len(pt)-1,3)])+.04*np.sin(Q[...,0]*12)*np.sin(Q[...,1]*12+Q[...,2]*4),(-1.1,-1.3,.3),(1.1,1.7,4.1),1500,.08,(e,h),lambda C:C[:,2]+.16*np.abs((np.arctan2(C[:,0],C[:,1])*1.6)%1-.5)>2.85)
@article('pelage_panda')
def _():
    w,n=P(T,0xDCD0BC),P(T,0x35201E)
    for s in(-1,1):
        masse(None,lambda Q,s=s:(lambda q:moins(.05,sup(q,(0,0,0),(.42,.46,.22),2.1)+bruit(Q,9)*.03,sup(q,(0,.02,-.22),(.25,.29,.18),2)))((Q-V(s*.98,1.12,.05))@rot(0,-s*14,-s*22)),V(s*.98-.65,.5,-.4),V(s*.98+.65,1.8,.5),420,.045,(w,n),lambda C,s=s:(lambda q:(q[:,2]<-.02)&(np.hypot(q[:,0]/.29,(q[:,1]-.02)/.33)<1))((C-V(s*.98,1.12,.05))@rot(0,-s*14,-s*22)))
        for k,(y,z,l) in enumerate(((.14,-.1,.5),(-.02,-.24,.5),(-.18,-.38,.4))):lame(w,[(s*.96,y,z-.1),(s*1.32,y-.06,z+.04),(s*(1.3+l*.6),y-.24,z+.2)],[.26,.26,.02],(0,.3,-1),-.2,.05,3)
        z=K.devant(*corps()['Tete'],.42,.74);masse(w,lambda Q,s=s:sup((Q-V(s*.42,.74,z))@rot(0,0,s*22),(0,0,0),(.24,.13,.09),2),V(s*.42-.4,.4,z-.3),V(s*.42+.4,1.1,z+.3),120,.04)
    etoffe(B,.045,zones(lambda x,y,z:P(B,0x35201E) if z<.1 and y>-.35-.12*abs((x*4)%1-.5) and y<.72 and abs(x)<.85 else None),500);g,h=P(B,0x6A8A3C),P(B,0x8CA852);d=V(-.62,-1.05,.98),V(.72,1.15,1.05);tube(g,[d[0]+(d[1]-d[0])*t for t in np.linspace(0,1,9)],.12,9)
    for k in range(1,6):anneau(h,d[0]+(d[1]-d[0])*k/6,.125,.03,M=rot(0,0,-31),seg=14)
    for a,b,q in((.95,(.5,.34,.05),1),(.95,(-.36,.44,.05),1),(.78,(.52,.1,.1),1),(.98,(.1,.55,.1),1)):p=d[0]+(d[1]-d[0])*a;lame(h,[p,p+V(*b)*.6+V(0,.06,0),p+V(*b)*1.2],[.05,.2,.02],(0,0,1),.12,.025,3)
    c=P(B,0x8A7348,'Leather');lame(c,ligne(B,[(-.72,.5),(-.4,.12),(0,-.25),(.4,-.62),(.75,-1.0)],.06),[.13]*5,(0,0,-1),0,.035,2)
@article('pelage_neon')
def _():
    a,b,n,m=P(T,0xE04A9C,'Neon','C'),P(T,0x46C8DC,'Neon','C'),P(T,0x22212C,'SmoothPlastic'),P(T,0x3A3A48,'Metal');k=0
    for k,(z,h) in enumerate(((-.62,.42),(-.4,.62),(-.16,.78),(.1,.8),(.36,.68),(.6,.5),(.78,.32))):
        y=1.2-.35*max(0,abs(z-.05)-.2)
        for s in(-1,1):tube((a,b)[(k+(s>0))%2],[(s*.09,y-.1,z),(s*.1,y+h*.5,z+.06),(s*.05,y+h,z+.2)],[.075,.07,.05],8)
    def f(u,v):t=math.radians(-172+164*u);return V(1.17*math.cos(t),.14+.42*v,-.02+1.03*math.sin(t))
    nappe(n,f,24,3,.08);v_=P(T,0x46C8DC,'Neon');w=P(T,0xE04A9C,'Neon');tube(v_,[f(u,.72)*V(1.045,1,1.05) for u in np.linspace(.1,.9,18)],.035,6);tube(w,[f(u,.32)*V(1.045,1,1.05) for u in np.linspace(.18,.82,16)],.028,6)
    for s in(-1,1):M=rot(0,0,-s*90);c=(s*1.2,.34,.1);tour(m,[(0,-.12),(.36,-.12),(.42,-.04),(.42,.1),(.34,.18),(0,.18)],c,1,1,22,M);anneau(v_,V(*c)+V(s*.19,0,0),.27,.035,M=M,seg=20)
    tube(m,[V(1.22*math.cos(t),.5+1.0*math.sin(t),.12) for t in np.linspace(.12,3.02,16)],.06,6)
    for y,(p,q) in enumerate(((.62,.05),(.62,-.62))):pass
    c1,c2=(0x46C8DC,'Neon'),(0xE04A9C,'Neon');dansTorse(*c1,[(-.62,.3),(-.66,0),(-.64,-.3),(-.56,-.6)],.03,.03);dansTorse(*c1,[(.62,.3),(.66,0),(.64,-.3),(.56,-.6)],.03,.03);dansTorse(*c1,[(-.56,-.6),(-.2,-.62),(.2,-.62),(.56,-.6)],.03,.03)
    for k,h in enumerate((.3,.62,.42,.74,.5)):x=-.4+k*.2;lame(P(B,(0xE04A9C,0x46C8DC)[k%2],'Neon'),ligne(B,[(x,-.5),(x,-.5+h*.5),(x,-.5+h)],.03),[.11]*3,(0,0,-1),0,.03,1)
    for s in('Right','Left'):
        x=1 if s=='Right' else -1;anneau(P(s+'UpperArm',*c2),(0,.08,0),.385,.028);anneau(P(s+'UpperArm',*c1),(0,-.1,0),.375,.028);anneau(P(s+'LowerArm',*c2),(0,.02,-.1),.25,.026);anneau(P(s+'LowerLeg',*c1),(x*.13,.08,-.14),.36,.03);p=P(s+'Foot',*c2);tube(p,[V(x*(.29+.33*math.cos(t)),-.12,-.36+.52*math.sin(t)) for t in np.linspace(0,6.283,20)],.035,5)
