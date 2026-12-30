# creature_ecorchee.py : la forme de la Créature écorchée (essai du 26 décembre 2026), d'après les images données par le créateur, sans rien reprendre d'un autre modèle.
# Tout est fait par formules (des distances signées). Chaque os a sa forme au repos ; `corps` les assemble dans une pose, sans couture. Repère du jeu : y en haut, face vers -z.
# Ici, aucune dépendance à Blender : les images sont faites par creature_ecorchee_photo.py, le fichier du jeu par creature_ecorchee_jeu.py.
import numpy as np
from multiprocessing import Pool
F='f4';V=lambda *a:np.array(a,F)
# ---- outils
_T=np.random.default_rng(11).random(4096).astype(F)*2-1
try: # numba, s'il est là : dix fois plus vite, même résultat
    from numba import njit
    @njit(cache=True,fastmath=True)
    def _br(p,g,T):
        n=len(p);r=np.empty(n,np.float32);G=np.int64(g)*2654435761
        for m in range(n):
            a=np.floor(p[m,0]);b=np.floor(p[m,1]);c=np.floor(p[m,2]);x=p[m,0]-a;y=p[m,1]-b;z=p[m,2]-c;x=x*x*(3-2*x);y=y*y*(3-2*y);z=z*z*(3-2*z);i=np.int64(a);j=np.int64(b);k=np.int64(c);X0=i*73856093;X1=X0+73856093;Y0=j*19349663;Y1=Y0+19349663;Z0=k*83492791;Z1=Z0+83492791
            a0=T[(X0^Y0^Z0^G)&4095];a1=T[(X1^Y0^Z0^G)&4095];b0=T[(X0^Y1^Z0^G)&4095];b1=T[(X1^Y1^Z0^G)&4095];c0=T[(X0^Y0^Z1^G)&4095];c1=T[(X1^Y0^Z1^G)&4095];d0=T[(X0^Y1^Z1^G)&4095];d1=T[(X1^Y1^Z1^G)&4095]
            a0+=(a1-a0)*x;b0+=(b1-b0)*x;c0+=(c1-c0)*x;d0+=(d1-d0)*x;a0+=(b0-a0)*y;c0+=(d0-c0)*y;r[m]=a0+(c0-a0)*z
        return r
    @njit(cache=True,fastmath=True)
    def _ce(p,g,t):
        n=len(p);r=np.empty(n,np.float32);G=np.int64(g)*2654435761
        for m in range(n):
            i=np.floor(p[m,0]);j=np.floor(p[m,1]);k=np.floor(p[m,2]);x=p[m,0]-i;y=p[m,1]-j;z=p[m,2]-k;I=np.int64(i);J=np.int64(j);K=np.int64(k);dx=1 if x>.5 else -1;dy=1 if y>.5 else -1;dz=1 if z>.5 else -1;d=9.
            for a in range(2):
                for b in range(2):
                    for c in range(2):
                        A=a*dx;B=b*dy;C_=c*dz;h=((I+A)*73856093^(J+B)*19349663^(K+C_)*83492791^G)&4095;u=A+.5+.36*t[h]-x;v=B+.5+.36*t[(h*7+13)&4095]-y;w=C_+.5+.36*t[(h*31+71)&4095]-z;e=u*u+v*v+w*w
                        if e<d:d=e
            r[m]=np.sqrt(d)
        return r
    def bruit(p,g=0):return _br(np.ascontiguousarray(p,F),g,_T)
    def cellules(p,g):return _ce(np.ascontiguousarray(p,F),g,_T)
except ImportError:
    def bruit(p,g=0):
        p=np.asarray(p,F);i=np.floor(p);f=p-i;f=f*f*(3-2*f);i=i.astype(np.int64);h=lambda a,b,c:_T[((i[:,0]+a)*73856093^(i[:,1]+b)*19349663^(i[:,2]+c)*83492791^g*2654435761)&4095]
        x,y,z=f.T;l=lambda a,b,t:a+(b-a)*t
        return l(l(l(h(0,0,0),h(1,0,0),x),l(h(0,1,0),h(1,1,0),x),y),l(l(h(0,0,1),h(1,0,1),x),l(h(0,1,1),h(1,1,1),x),y),z)
    def cellules(p,g): # la distance au grain le plus proche ; les pores et le cuir
        p=np.asarray(p,F);i=np.floor(p);f=p-i;i=i.astype(np.int64);b0=np.where(f>.5,1,-1);d=np.full(len(p),9.,F);t=_T
        for a in range(8):
            k=i+b0*np.array([a&1,a>>1&1,a>>2&1]);h=(k[:,0]*73856093^k[:,1]*19349663^k[:,2]*83492791^g*2654435761)&4095;j=(k-i).astype(F)+.5+.36*np.stack([t[h],t[(h*7+13)&4095],t[(h*31+71)&4095]],1);d=np.minimum(d,((j-f)**2).sum(1))
        return np.sqrt(d)
def ss(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
nor=lambda a:a/(np.linalg.norm(a,axis=-1,keepdims=True)+1e-9)
def cap(P,a,b,ra,rb):
    a,b=V(*a),V(*b);d=b-a;t=np.clip((P-a)@d/(d@d),0,1);return np.linalg.norm(P-a-t[:,None]*d,axis=1)-(ra+(rb-ra)*t)
def ell(P,c,r):q=P-V(*c);r=V(*r);k=np.linalg.norm(q/r,axis=1);return k*(k-1)/(np.linalg.norm(q/(r*r),axis=1)+1e-6)
def uni(k,*L):
    m=L[0]
    for l in L[1:]:h=np.maximum(k-np.abs(m-l),0)/k;m=np.minimum(m,l)-h*h*k*.25
    return m
def moins(k,m,l):h=np.maximum(k-np.abs(m+l),0)/k;return np.maximum(m,-l)+h*h*k*.25
def inter(k,m,l):return moins(k,m,-l)
def tub(P,pts,r,k=.04):return uni(k,*[cap(P,a,b,ra,rb) for a,b,ra,rb in zip(pts,pts[1:],r,r[1:])])
def mus(P,a,b,r,n=(0,0,1),plat=1.,e=.7,bout=.25): # un muscle : un fuseau de a à b, aplati selon n
    a,b,n=V(*a),V(*b),nor(V(*n));d=b-a;t=np.clip((P-a)@d/(d@d),0,1);v=P-a-t[:,None]*d;h=v@n;v=v+(h*(1/plat-1))[:,None]*n
    return (np.linalg.norm(v,axis=1)-r*(bout+(1-bout)*np.maximum(np.sin(np.pi*t),1e-6)**e))*min(1,plat)
corde=lambda u:(np.sin(u)**2+.012)**.40-.62 # des cordes de chair serrées l'une contre l'autre : bombées, un sillon mince entre deux
NET=0. # 1 : la version du jeu, lisible de loin ; 0 : la version des gros plans
fil=lambda u,b:corde(u)*(.25+1.05*ss(-.35,.5,b))*(1-.55*NET) # des fibres qui apparaissent et se perdent : jamais un peigne régulier
def gauchir(q,s): # rien n'est symétrique dans un corps : chaque côté se déforme à sa façon
    x,y=q[:,0],q[:,1];q=q+np.stack([.026*ss(2.42,2.72,y)*ss(3.32,2.92,y)*ss(-.55,-.75,q[:,2]),.013*np.tanh(x/.07)*ss(2.98,3.12,y)*ss(3.75,3.5,y)*ss(-.8,-1.,q[:,2]),0*x],1).astype(F)
    k=q*1.9+(0 if s>0 else 37.);return q+(.017*np.stack([bruit(k,90),.7*bruit(k,91),bruit(k,92)],1)+.006*np.stack([bruit(k*2.7,93),bruit(k*2.7,94),bruit(k*2.7,95)],1)).astype(F)
le=lambda a,b,t,d=(0,0,0):a*(1-t)+b*t+V(*d)
# ---- les articulations (côté droit)
VOUTE=.32 # de combien le haut du dos part en avant
TAILLE,COU=V(0,.80,.10),V(0,2.62,-.36-VOUTE)
EPAULE,COUDE,POIGNET=V(.73,2.30,-.12-VOUTE),V(1.00,.62,-.02),V(1.05,-1.06,-.22)
HANCHE,GENOU,CHEVILLE=V(.25,.30,.10),V(.36,-1.68,-.22),V(.38,-3.46,.30)
DP=CHEVILLE-V(.38,-2.92,.32) # le pied est écrit pour une cheville à cette place
SOL=-3.64+DP[1]
# ---- la tête, dans son repère : 1 = une demi-largeur de crâne, l'œil à y = 0, f vers l'avant
CT,ST=V(0,3.35,-.74-VOUTE),.250
loc=lambda P:(P-CT)*V(1,1,-1)/ST
mon=lambda q:V(*q)*V(1,1,-1)*ST+CT
OEIL,RO=V(.415,-.03,.845),.205
def bouche_(o): # le cadre de la bouche : milieu, demi-hauteur, demi-largeur, et combien la mâchoire descend
    D=1.62*o;h,b=-.97+.09*min(1,o*2),-1.085-D;return (h+b)/2,(h-b)/2,.29+.17*o,D
def cadre(x,y,o,g=0.):
    y=y+(1-o)*.55*x*x
    ym,hy,wx,D=bouche_(o);wx=wx+.03*o*np.cos((y-ym)/(hy+.3)*1.6);r=min(hy,.30);a,b=np.abs(x)-(wx-r),np.abs(y-ym)-(hy-r);return np.hypot(np.maximum(a,0),np.maximum(b,0))+np.minimum(np.maximum(a,b),0)-r-g
def devant(x,y,o):ym,hy,wx,D=bouche_(o);t=np.clip((ym+hy-y)/max(2*hy,.05),0,1);return 1.235-.02*(1-o)-.34*o*t-.80*x*x
def visage(q0,o):
    x0=q0[:,0];q=np.stack([np.sqrt(x0*x0+4e-4),q0[:,1],q0[:,2]],1);x,y,f=q.T;ym,hy,wx,D=bouche_(o);col=float(ss(.15,.8,o));g=bruit(q0*1.7,3);g2=bruit(q0*4.5,4)
    m=uni(.35,ell(q,(0,.76,-.24),(.96,1.18,1.40)),ell(q,(0,.88,.24),(.78,.90,.84)))
    m=moins(.22,m,ell(q,(1.02,.12,.64),(.30,.58,.42))) # la tempe creuse
    m=uni(.28,m,tub(q,[(0,.05,.36),(0,-.62,.46),(0,-1.18-D*.55,.42-.10*o)],[.77,.60,.43+.09*o],.2))
    A,M=(.61+.04*o,-.74-.50*D,.10+.05*o),(.12+.20*o,-1.55-.94*D,.90-.32*o)
    m=uni(.16,m,cap(q,A,M,.17,.16),cap(q,(.86,-.34,.14),A,.12,.15),ell(q,(0,-1.62-.97*D,.95-.32*o),(.22+.18*o,.20,.21)))
    m=uni(.16,m,cap(q,(.72,-.20,.48),A,.13,.15),cap(q,(.56,-.42,.84),(.46,-1.40-D*.9,.80-.25*o),.12,.11)) # la joue, tirée entre la pommette et la mâchoire
    m=uni(.20,m,tub(q,[(0,-1.50-D,.70-.3*o),(0,-1.50-.80*D,.18-.03*o),(0,-2.1-.45*D,-.12)],[.13+.05*o,.15+.14*o,.24],.15)) # sous le menton, la gorge
    m=moins(.16,m,ell(q,(.84,-.88-.35*D,.82),(.27,.46+.36*D,.44))) # la joue rentre
    m=uni(.19,m,tub(q,[(.38,-.36,1.00),(.68,-.31,.76),(.90,-.24,.22)],[.10,.125,.11],.08)) # pommette
    m=uni(.18,m,ell(q,(0,-.86,.92),(.40,.32,.28)))
    m=moins(.12,m,ell(q,(.43,-.05,1.13),(.30+.02*o,.285+.03*o,.46))) # l'orbite
    # le sourcil : lourd ; triste au repos (haut au milieu), furieux quand elle hurle
    i,e=.36-.20*col,.20+.16*col
    m=uni(.26,m,ell(q,(.38,.36,.96),(.36,.16,.17)));m=uni(.15,m,tub(q,[(.08,i-.04,1.16+.05*col),(.40,.25-.03*col,1.17+.04*col),(.78,e-.05,.84)],[.075,.092+.022*col,.070],.07))
    m=uni(.07,m,mus(q,(.07,i-.02,1.20),(.13,.86,1.10),.055,(0,0,1),.8)) # le pli entre les sourcils
    # le nez : arête mince, bout large
    m=uni(.09,m,tub(q,[(0,.20,1.13),(0,-.16,1.28),(0,-.50,1.44)],[.075,.088,.118],.08),ell(q,(.13,-.565,1.25),(.115,.095,.16)));m=uni(.06,m,ell(q,(0,-.55,1.44),(.110,.095,.11)))
    m=moins(.035,m,ell(q,(.085,-.655,1.32),(.062,.075,.13)));m=moins(.05,m,cap(q,(.20,-.47,1.36),(.29,-.62,1.18),.012,.02))
    # les paupières, posées sur le globe
    r=q-OEIL;d=np.linalg.norm(r,axis=1);dx=r[:,0];haut=.128+.020*o-1.1*dx*dx+dx*(.50*col-.26*(1-col));bas=-.142-.035*o+1.2*dx*dx;co=np.abs(d-RO-.030)-.026
    m=uni(.05,m,np.maximum(np.maximum(co,haut-r[:,1]),-.02-r[:,2]),np.maximum(np.maximum(co,r[:,1]-bas),-.02-r[:,2]))
    m=uni(.05,m,mus(q,(.19,-.17,1.10),(.68,-.19,.95),.032,(0,1,0),.6));m=moins(.07,m,mus(q,(.18,-.30,1.19),(.62,-.40,1.10),.035)) # la poche, le cerne
    # le sillon du nez à la bouche, les lèvres, le trou
    m=moins(.09,m,mus(q,(.24,-.58,1.24),(.50+.06*o,-1.02-D*.35,1.05-.1*o),.045,e=1.))
    s=cadre(q0[:,0],y,o);fd=devant(x,y,o);hautl=ss(ym-.1,ym+.05,y);rl=.054-.006*o+.010*(1-hautl)-.011*corde(q0[:,0]*24+2.5*g2)*ss(.5,.2,np.abs(y-ym)/(hy+.12)*0+x)
    m=uni(.075,m,np.hypot(s-.045,f-fd+.03)-rl);m=moins(.05,m,mus(q,(0,-.72,1.30),(0,-.92,1.27),.035)) # la gouttière sous le nez
    paroi=m+.13-3*ss(.60,.90,f) # creuser sans jamais percer la joue ni la gorge
    m=moins(.04,m,np.maximum(np.maximum(s+.012,.35-f),paroi))
    if o>.02:m=moins(.06,m,np.maximum(ell(q,(0,ym-.02*o,.50),(.33+.13*o,hy+.05+.07*o,.62)),paroi))
    if o>.02:m=uni(.09,m,ell(q,(0,ym-hy-.20,.34-.10*o),(.34+.06*o,.14,.50))) # le plancher : du menton à la gorge
    if o>.02:m=uni(.08,m,ell(q,(0,ym-hy-.19,1.03-.36*o),(.26+.10*o,.17*min(1,.4+o),.15))) # sous la lèvre du bas, la peau tendue jusqu'au menton
    # l'oreille, grande et décollée
    c,si=.62,.785;a=(x-.90)*c-(f+.10)*si;n=(x-.90)*si+(f+.10)*c;v=y+.12;la=.20-.08*ss(.0,-.34,v)+.014*g2;sd=(np.hypot((a-.10)/la,v/.35)-1)*la
    eo=uni(.05,np.hypot(sd,n-.02)-.050,np.maximum(np.maximum(np.abs(n+.05)-.03,sd),-.25-a),np.hypot(np.abs((np.hypot((a-.10)/.13,(v-.04)/.27)-1)*.13),n+.01)-.035)
    m=uni(.07,m,eo,ell(q,(.94,-.20,.06),(.07,.09,.07)))
    # les fibres : la joue du haut vers la mâchoire, la gorge en travers ; le front plissé
    jo=ss(.30,.52,np.maximum(x,.62*(y>-.45)))*ss(-.30,-.50,y)*ss(-.35,-.05,f)*ss(.0,.14,s)*ss(1.20,1.0,f);u=(f+.10*x+.10*y+.05*g)*17
    b_=bruit(q0*V(3,.9,3),96);m=m-(.022+.030*o)*(fil(u+1.4*g,b_)+.55*fil(u*2.4+1+3*g,-b_))*jo
    go=ss(-1.62-D,-1.86-D,y)*ss(.52,.30,x)*ss(-.2,.15,f)*ss(-3.9,-3.3,y);m=m-(.014+.016*o)*fil((y+1.1*x*x+.10*g)*13,g2)*go
    fr=ss(.42,.70,y)*ss(1.45,1.1,y)*ss(.35,.75,f);m=m+.006*fr*(.62-.3*col)*np.sin((y+.10*np.cos(x*5)+.05*g)*26)
    veine=np.abs(bruit(np.stack([x0*2.2,y*1.1,f*1.6],1),21));m=m-.010*ss(.07,.0,veine)*ss(.25,.7,y)
    ri=ss(.55,.40,np.hypot(x-.42,y+.05))*ss(.27,.33,np.hypot(x-.42,y+.05))*ss(.6,.9,f);m=m-.012*fil(np.arctan2(y+.05,x-.42)*9+2*g2,g2)*ri # les plis autour de l'œil
    return m-.030*g-.012*g2-.005*bruit(q0*12,5)
def globe(q0):q=np.abs(q0*V(1,0,0))+q0*V(0,1,1);return np.linalg.norm(q-OEIL,axis=1)-RO
PHI=np.radians([5.5,17,30,44,58,71]);LONG=[.20,.16,.23,.42,.17,.21];LONB=[.13,.17,.15,.33,.20,.13]
def arc(p,o,bas):
    ym,hy,wx,D=bouche_(o);w=.31+.11*o;k=ss(0,.5,o);return ((w*np.sin(p),ym-hy+(.09*k-.035) if bas else ym+hy+.055-.15*k,(.74 if not bas else .72-.36*o)+.36*np.cos(p)))
def dents(q0,o): # aucune pareille : longueur, penchant, une cassée, une qui manque
    L=[];h=np.random.RandomState(11)
    for cote in(1,-1):
        for bas,lg in((0,LONG),(1,LONB)):
            for p,l,k in zip(PHI,lg,range(6)):
                u=h.uniform(-1,1,4);a=np.array(arc(p+.02*u[0],o,bas))*V(cote,1,1);s=1 if bas else -1;l=l*(1+.22*u[1])*(.45 if (cote,bas,k)==(1,0,2) else 1)
                if (cote,bas,k)==(-1,1,1):continue
                t=np.array((cote*(-.02 if k==3 else 0)+.045*u[2],s*l,.02-.02*k+.03*u[3]));L+=[tub(q0,[a-t*.25,a+t*.18,a+t*.62+np.array((0,0,.014)),a+t],[.036,.047,.034,.007 if k==3 else .013],.02)]
    return uni(.006,*L)
def bave(q0,o): # des fils entre les dents, et ce qui coule de la lèvre
    ym,hy,wx,D=bouche_(o);L=[]
    for p0,p1,fl,r in((( .30,.02,.88),( .27,.05,.62),.05,.014),((-.26,.02,.92),(-.31,.03,.60),-.05,.013),((-.12,.03,1.03),(-.09,.06,.70),.03,.011)):
        a=np.array((p0[0],ym+hy-p0[1]-.10,p0[2]));b=np.array((p1[0],ym-hy+p1[1]+.02,p1[2]-.12*o));T=[a+(b-a)*t+V(fl*np.sin(np.pi*t),0,0) for t in np.linspace(0,1,7)];L.append(tub(q0,T,[r*2.0,r*1.2,r*.8,r*.7,r*.8,r*1.2,r*2.0],.02));L.append(ell(q0,a+(b-a)*.63+V(fl*.9,0,0),(r*1.5,r*2.4,r*1.5)))
    for x,l,z in((.16,.34,1.0),(-.20,.24,.98)):a=np.array((x,ym-hy-.02,z-.34*o));L+=[tub(q0,[a,a+V(.0,-.5*l,.03),a+V(.01,-l,.02)],[.020,.012,.014],.02),ell(q0,a+V(.01,-l,.02),(.020,.034,.020))]
    return uni(.012,*L)
def gencives(q0,o):
    q=np.abs(q0*V(1,0,0))+q0*V(0,1,1);L=[]
    for bas in(0,1):
        P=[arc(p,o,bas) for p in np.radians([0,20,40,60,82])];s=-1 if bas else 1;L.append(tub(q,[(a,b+s*.07,c-.03) for a,b,c in P],[.085]*5,.03));L.append(uni(.03,*[ell(q,np.array(arc(p,o,bas))+V(0,s*.03,.0),(.05,.075,.055)) for p in PHI]))
    ym,hy,wx,D=bouche_(o);b=ym-hy;x=q0[:,0]-.03;q1=np.stack([np.sqrt(x*x+1e-3),q0[:,1],q0[:,2]],1) # la langue, épaisse, dressée au fond, déviée
    la=uni(.09,tub(q1,[(.06,b+.10,.80-.33*o),(.08,b+.24+.10*o,.58-.30*o),(.09,b+.36+.22*o,.30-.22*o),(.07,b+.30+.20*o,.02-.1*o)],[.085,.115,.135,.15],.08),ell(q0,(.03,b+.09,.84-.33*o),(.13,.055,.10)))
    L.append(ell(q0,(0,b-.03,.42-.22*o),(.27+.11*o,.13,.46))) # le plancher de la bouche
    la=moins(.05,la,tub(q0,[(.03,b+.20,.90-.34*o),(.03,b+.375+.10*o,.60-.28*o),(.03,b+.52+.22*o,.30-.2*o)],[.012,.020,.022],.02));la=la-.010*bruit(q0*22,97)-.006*bruit(q0*50,98)
    return uni(.02,*L,la)
def cou(P,o): # du torse au crâne : long, tout en cordes
    P=P+V(0,0,VOUTE)
    q=np.stack([np.sqrt(P[:,0]**2+2e-5),P[:,1],P[:,2]],1);x,y,z=q.T;D=.42*o
    m=tub(P,[(0,2.36,-.16),(0,2.72,-.32),(0,3.05,-.47),(0,3.40,-.58)],[.195,.155,.150,.17],.08)
    m=uni(.045,m,tub(q,[(.035,2.47,-.42),(.085,2.80,-.52),(.165,3.32,-.62)],[.032,.050,.046],.03),tub(q,[(.17,2.52,-.30),(.115,2.86,-.40),(.15,3.25,-.52)],[.03,.032,.03],.03),cap(P,(0,2.56,-.44),(0,3.02-D*.2,-.68),.040,.050))
    m=uni(.04,m,ell(P,(0,2.96-D*.25,-.665),(.040,.055,.045)),tub(q,[(.05,2.60,.0),(.055,2.95,-.28),(.07,3.35,-.42)],[.06,.045,.05],.03))
    m=moins(.05,m,ell(P,(0,2.49,-.505),(.036,.040,.032)))
    m=uni(.05,m,mus(q,(.075,3.36,-.46),(.13,2.50,-.06),.070,(0,.4,1),.8,.55,.5)) # la nuque : deux muscles, un sillon, les vertèbres au fond
    m=moins(.05,m,cap(P,(0,3.36,-.30),(0,2.62,.02),.030,.036))
    for i in range(6):m=uni(.026,m,ell(P,(0,2.60+.125*i,-.075-.070*i),(.030,.034,.044)))
    a=np.arctan2(x,-(z+.42+.45*(y-2.9)));return m-.006*corde(a*9+2*y+1.2*bruit(P*4,6))*ss(2.5,2.7,y)*(1-.75*ss(1.7,2.3,a))-.004*bruit(P*9,7)
def tete(P,o):q=loc(P);return uni(.045,visage(q,o)*ST,cou(P,o))
# ---- le tronc
cote_=lambda th:-.20*np.sin(1.5*th) # la course d'une côte : du sternum, elle plonge sur le flanc puis remonte vers le dos
def voute(P):return np.stack([P[:,0],P[:,1],P[:,2]+VOUTE*ss(.95,2.45,P[:,1])-.05*np.sin(np.pi*ss(1.2,2.7,P[:,1]))],1)
def tronc(P0):
    P0=voute(P0)
    P=np.stack([np.sqrt(P0[:,0]**2+3e-5),P0[:,1],P0[:,2]],1);x,y,z=P.T;g=bruit(P0*2.6,8);th=np.arctan2(x,-(z-.02)*1.15)
    cg=uni(.20,ell(P,(0,1.78,-.02),(.455,.78,.345)),ell(P,(0,2.22,-.04),(.50,.36,.29)),ell(P,(0,1.52,-.02),(.42,.42,.33)))
    # les côtes
    ry=y-cote_(th);rib=np.sin(ry*2*np.pi/.158+.5*g);cg=cg-(.025*np.sign(rib)*np.abs(rib)**.8)*ss(2.36,2.12,y+.25*ss(.9,2.2,th))*ss(.05,.32,th)*ss(1.0,1.2,y)
    arche=1.66-.50*ss(.02,1.05,th)+.03*g;cg=inter(.075,cg,arche-y) # l'arche des côtes, coupée net : le ventre tombe dessous
    ventre=uni(.12,tub(P,[(0,1.70,.0),(0,1.28,.075),(0,.86,.10),(0,.46,.08)],[.30,.240,.215,.225],.12),ell(P,(.10,.52,.06),(.20,.24,.19)))
    ventre=uni(.06,ventre,tub(P,[(.07,1.7,.20),(.085,1.2,.24),(.08,.6,.22)],[.09,.085,.09],.05)) # les deux colonnes du dos
    m=uni(.08,ventre,cg)
    for i in range(3):ventre_=ell(P,(.078,1.37-.20*i,-.112+.016*i),(.082,.100,.045))+.012*g;m=uni(.075,m,ventre_)
    ab=ss(1.45,1.2,y)*ss(.45,.6,y)*ss(0,-.05,z);m=m+.012*np.exp(-(x/.022)**2)*ab+.007*np.sin((y+.4*x*x)*32+g)*ab*ss(.16,.02,x) # le milieu du ventre
    m=moins(.03,m,ell(P,(0,.74,-.125),(.018,.028,.04)))
    # le sternum fendu, les pectoraux en éventail
    m=uni(.07,m,mus(P,(.02,2.20,-.32),(.64,2.25,-.21),.185,(0,.2,-1),.58,.5,.55),mus(P,(.03,1.98,-.35),(.62,2.17,-.19),.165,(0,.1,-1),.58,.5,.5),mus(P,(.10,2.38,-.28),(.60,2.32,-.24),.085,(0,.4,-1),.6))
    a=np.arctan2(y-2.20,.80-x);ev=ss(.025,.09,x)*ss(.66,.52,x)*ss(1.70,1.84,y+.25*x)*ss(2.44,2.34,y)*ss(-.10,-.2,z);b_=bruit(np.stack([a*5,x*2,P0[:,0]*3],1),74);m=m-.0145*(fil(a*11+1.6*g,b_)+.40*fil(a*27+3*g,-b_))*ev
    den=ss(.32,.42,x)*ss(1.15,1.4,y)*ss(1.98,1.8,y)*ss(.16,.02,np.abs(z+.05));m=m-.012*fil((y+.9*z)*21+1.6*g,bruit(P0*3,75))*den # les dents de scie du flanc
    m=moins(.05,m,cap(P,(0,2.44,-.44),(0,1.62,-.42),.016,.030))
    # clavicules, creux au-dessus, trapèzes
    m=uni(.05,m,tub(P,[(.045,2.455,-.385),(.24,2.50,-.345),(.46,2.50,-.22),(.64,2.46,-.13)],[.040,.031,.033,.040],.03));m=moins(.09,m,ell(P,(.27,2.60,-.235),(.17,.050,.07)))
    m=uni(.09,m,tub(P,[(.06,2.74,-.24),(.26,2.56,-.12),(.62,2.46,-.06)],[.085,.105,.070],.10),tub(P,[(.05,2.52,-.02),(.30,2.44,.04),(.60,2.40,.0)],[.11,.10,.06],.08),ell(P,(.14,2.46,-.16),(.30,.11,.17)),ell(P,(.46,2.44,-.13),(.20,.085,.13)))
    # le dos : omoplates, grand dorsal, vertèbres
    m=uni(.06,m,mus(P,(.17,2.20,.24),(.40,1.86,.24),.16,(.3,.1,1),.42,.5,.5),tub(P,[(.13,2.24,.26),(.40,2.38,.20),(.62,2.42,.04)],[.028,.032,.032],.03),tub(P,[(.14,2.24,.27),(.18,1.95,.30),(.33,1.76,.27)],[.026,.028,.030],.03))
    m=uni(.08,m,mus(P,(.13,1.05,.17),(.56,2.08,.05),.175,(.6,0,1),.62,.6,.4),mus(P,(.24,.70,.05),(.38,1.42,-.05),.085,(1,0,-.4),.6,.7,.4))
    for i in range(15):t=i/14;yy=.55+2.05*t;m=uni(.028,m,ell(P,(0,yy,.215+.105*np.sin(np.pi*min(1,t*1.15))-.19*ss(.82,1,t)),(.034,.046,.062+.022*ss(.55,.8,t)-.03*ss(.9,1,t))))
    m=moins(.03,m,cap(P,(.045,.7,.32),(.05,2.3,.36),.018,.02))
    # le bassin : deux os qui pointent, et rien d'autre
    m=uni(.05,m,tub(P,[(.225,.57,-.065),(.262,.62,.03),(.215,.64,.16),(.10,.58,.23)],[.052,.045,.046,.05],.04));m=uni(.10,m,ell(P,(0,.28,.10),(.24,.20,.17)),ell(P,HANCHE,(.17,.19,.17)),ell(P,(.13,.22,.22),(.14,.17,.13)))
    m=moins(.05,m,mus(P,(.215,.47,-.12),(.055,.14,-.12),.038))
    m=uni(.08,m,ell(P,EPAULE+V(-.05,.015,VOUTE),(.185,.19,.175)))
    return m-.014*g-.0065*bruit(P0*7,9)-.0030*bruit(P0*19,10)
# ---- les membres
def bras(P):
    a,b=EPAULE,COUDE;x,y,z=P.T;g=bruit(P*3,11);zz=z-(a[2]+(b[2]-a[2])*np.clip((a[1]-y)/(a[1]-b[1]),0,1))
    m=tub(P,[a+V(-.02,0,0),le(a,b,.3),le(a,b,.82),b],[.13,.085,.066,.064],.05)
    d=uni(.030,mus(P,a+V(-.08,.10,-.12),le(a,b,.44,(.035,0,-.03)),.150,(0,0,1),.85,.55,.35),mus(P,a+V(.02,.14,0),le(a,b,.47,(.058,0,.0)),.168,(1,.2,0),.85,.55,.4),mus(P,a+V(-.06,.11,.13),le(a,b,.44,(.035,0,.05)),.145,(0,0,1),.85,.55,.35)) # le deltoïde : trois chefs
    w=np.arctan2(z-a[2],x-a[0]+.10);am=ss(1.62,1.92,y)*ss(.02,.12,x-a[0]+.12);d=d-.013*(fil(w*7+1.4*g,bruit(P*2.6,76))+.4*fil(w*18+2*g,bruit(P*4,77)))*am
    c=uni(.022,mus(P,le(a,b,.14,(-.02,0,-.075)),le(a,b,.90,(-.012,0,-.055)),.146,e=1.1),mus(P,le(a,b,.42,(.060,0,-.02)),le(a,b,.98,(.030,0,-.035)),.090,e=.9),mus(P,le(a,b,.06,(-.055,0,.07)),le(a,b,.76,(-.035,0,.075)),.140,e=.9),mus(P,le(a,b,.16,(.050,0,.075)),le(a,b,.72,(.040,0,.080)),.134,e=.95)) # biceps, brachial, les deux chefs du triceps
    m=uni(.028,m,c,mus(P,le(a,b,.58,(.0,0,.095)),b+V(0,.07,.075),.045,(0,0,1),.5,.4,.7));m=uni(.030,m,d)
    m=uni(.024,m,ell(P,b+V(0,.05,.058),(.034,.095,.034)),ell(P,b+V(.058,.02,0),(.030,.070,.040)),ell(P,b+V(-.060,.02,0),(.032,.070,.040)),cap(P,le(a,b,.80,(0,0,-.075)),b+V(0,-.06,-.075),.016,.014))
    return m-.0055*fil(np.arctan2(zz,x-.86)*8+y*2.4+3*g,bruit(P*3,78))*ss(2.0,1.7,y)-.006*bruit(P*7,12)-.0028*bruit(P*20,13)
def avant(P):
    a,b=COUDE,POIGNET;x,y,z=P.T;g=bruit(P*3,14);m=tub(P,[a+V(0,.10,0),le(a,b,.25),le(a,b,.75),b],[.070,.070,.052,.054],.05)
    m=uni(.045,m,mus(P,a+V(.045,.26,-.03),le(a,b,.60,(.022,0,-.055)),.102,e=.75),mus(P,a+V(.055,.05,.03),le(a,b,.72,(.032,0,.025)),.094,e=.75),mus(P,a+V(-.055,.04,-.03),le(a,b,.64,(-.028,0,-.03)),.110,e=.75),mus(P,a+V(-.03,-.02,.055),le(a,b,.78,(-.005,0,.048)),.078,e=.8)) # le long supinateur, les extenseurs, les fléchisseurs, le cubital
    m=uni(.020,m,cap(P,a+V(0,0,.07),b+V(.02,.04,.058),.024,.018),ell(P,b+V(.026,.05,.050),(.028,.060,.028)),ell(P,b+V(.014,.04,-.048),(.026,.06,.026)))
    m=uni(.012,m,*[cap(P,le(a,b,.50+.05*i,(-.050,0,-.035+.030*i)),b+V(-.050,-.02,-.026+.024*i),.008,.0125) for i in range(3)],*[cap(P,le(a,b,.62,(.040,0,-.02+.03*i)),b+V(.046,-.02,-.022+.03*i),.006,.010) for i in range(2)]) # les tendons du poignet
    return m-.0055*fil(np.arctan2(z-(a[2]+(b[2]-a[2])*np.clip((a[1]-y)/1.9,0,1)),x-1.02)*8+y*2+3*g,bruit(P*3,79))-.006*bruit(P*7,15)-.0028*bruit(P*20,16)
# la main : u descend, w va vers le pouce (l'avant), t sort vers le dos de la main
DOIGTS=[(.150,1.02,.15),(.050,1.18,.03),(-.052,1.11,-.07),(-.148,.90,-.19)]
MA=.83 # la taille des mains
def main(P,plie=(.20,.28,.22),ecart=1.):
    q=(P-POIGNET)/MA;q=np.stack([q[:,0],q[:,1],-q[:,2]],1);g=bruit(P*6,17) # x : dos de la main, y : haut, z : pouce
    m=uni(.05,cap(q,(0,.04,0),(0,-.12,0),.050,.062),ell(q,(.0,-.31,.0),(.078,.30,.215)),mus(q,(-.02,-.10,.05),(-.05,-.40,.17),.085),mus(q,(-.02,-.12,-.06),(-.03,-.44,-.15),.070))
    m=moins(.06,m,ell(q,(-.10,-.32,.01),(.05,.15,.09)))
    def doigt(b,l,ec,r,pl,ax=0.):
        L=[.46*l,.31*l,.23*l];p=[V(*b)];an=0;D=[]
        for i,k in enumerate(L):
            an+=pl[i];h=np.cos(an);d=V(-np.sin(an)*np.cos(ax),-h*np.cos(ec),h*np.sin(ec)+np.sin(an)*np.sin(ax));D.append(d);p.append(p[-1]+d*k)
        d=D[-1];n=nor(np.cross(np.cross(d,V(1,0,.0)),d)) # le côté de l'ongle
        f=uni(.02,cap(q,p[0],p[1],r*1.12,r*.90),cap(q,p[1],p[2],r*.90,r*.80),cap(q,p[2],p[3]-d*r*.6,r*.80,r*.74));f=uni(.028,f,*[ell(q,p[i]+n*r*.12,(r*.98,r*1.25,r*.98)) for i in(1,2)])
        on=p[3]+n*r*.52;f=uni(.006,f,mus(q,on-d*r*1.5,on+d*r*.62,r*.50,n,.45,.5,.75));return f,p
    for i,(z,l,ec) in enumerate(DOIGTS):
        f,p=doigt((.0,-.50+.035*abs(i-1.2),z),l,ec*ecart,.056-.004*(i==3),[plie[0]*(1+.12*i),plie[1]*(1+.1*i),plie[2]]);m=uni(.035,m,f);m=uni(.030,m,ell(q,p[0]+V(.022,.0,0),(.052,.058,.052)),cap(q,(.045,-.10,z*.35),p[0]+V(.055,.02,0),.013,.018))
    f,p=doigt((-.015,-.17,.13),.66,.72*ecart,.060,[.25,plie[1]*.7,plie[2]*.8],.5);m=uni(.05,m,f)
    return MA*m-.006*corde(q[:,1]*26+3*g)*ss(-.55,-.7,q[:,1])*.5-.0035*bruit(P*13,18)-.0016*bruit(P*34,19)
def cuisse(P):
    a,b=HANCHE,GENOU;x,y,z=P.T;g=bruit(P*2.8,24);m=tub(P,[a,le(a,b,.35),le(a,b,.80),b],[.150,.115,.080,.082],.06)
    m=uni(.024,m,mus(P,le(a,b,-.02,(.02,0,-.10)),le(a,b,.80,(.004,0,-.090)),.128,e=.9),mus(P,le(a,b,.02,(.110,0,-.00)),le(a,b,.90,(.074,0,-.045)),.158,e=.9),mus(P,le(a,b,.46,(-.070,0,-.060)),le(a,b,1.0,(-.062,0,-.052)),.128,e=1.15),mus(P,le(a,b,-.02,(-.085,-.02,.02)),le(a,b,.60,(-.070,0,.01)),.148,e=.75),mus(P,le(a,b,.04,(.050,0,.105)),le(a,b,.95,(.066,0,.078)),.136,e=.9),mus(P,le(a,b,.04,(-.055,0,.105)),le(a,b,.95,(-.066,0,.078)),.130,e=.9)) # droit antérieur, vastes, adducteurs, ischio-jambiers
    for p,q,R,d in((le(a,b,.12,(.075,0,-.190)),le(a,b,.62,(.030,0,-.168)),.019,0.),(le(a,b,.40,(-.030,0,-.180)),le(a,b,.82,(-.050,0,-.140)),.017,5.),(le(a,b,.08,(.190,0,.04)),le(a,b,.80,(.120,0,.045)),.024,9.),(le(a,b,.10,(.02,0,.205)),le(a,b,.88,(-.01,0,.150)),.026,13.)):m=moins(.085,m,mus(P,p,q,R)+.030*bruit(P*2.6+d,82)) # les sillons entre les muscles, qui se perdent par endroits
    m=uni(.050,m,tub(P,[a+V(.07,.18,-.10),le(a,b,.22,(.0,0,-.150)),le(a,b,.48,(-.085,0,-.115)),le(a,b,.76,(-.130,0,-.03)),le(a,b,1.02,(-.080,0,.02))],[.020,.028,.030,.026,.016],.03)) # le couturier, en travers
    m=uni(.03,m,ell(P,a+V(.135,.02,.02),(.055,.10,.075))) # l'os de la hanche
    m=uni(.070,m,tub(P,[b+V(0,.05,-.080),b+V(0,.20,-.078),b+V(.005,.46,-.070)],[.030,.026,.016],.04)) # le tendon du genou, fondu dans le muscle
    m=uni(.018,m,ell(P,b+V(0,.03,-.092),(.054,.075,.040)),ell(P,b+V(.072,.0,0),(.036,.080,.055)),ell(P,b+V(-.072,.0,0),(.036,.080,.055)),cap(P,b+V(.074,.34,.075),b+V(.075,-.05,.055),.017,.014),cap(P,b+V(-.074,.34,.09),b+V(-.075,-.05,.055),.017,.014),cap(P,b+V(-.05,.02,-.07),b+V(-.085,.16,-.03),.012,.012),cap(P,b+V(.05,.02,-.07),b+V(.085,.18,-.03),.012,.012)) # la rotule et ses brides, les tendons derrière
    m=moins(.03,m,ell(P,b+V(.050,.115,-.085),(.018,.05,.03)),);m=moins(.03,m,ell(P,b+V(-.050,.115,-.085),(.018,.05,.03)))
    return m-.0105*fil(np.arctan2(z,x-.30)*9+y*2.2+3*g,bruit(P*2.2,80))*ss(.1,-.2,y)-.0085*bruit(P*6,26)-.0038*bruit(P*17,27)
def tibia(P):
    a,b=GENOU,CHEVILLE;x,y,z=P.T;g=bruit(P*3,28);m=tub(P,[a,le(a,b,.3),le(a,b,.75),b],[.090,.074,.056,.058],.05)
    m=uni(.026,m,mus(P,le(a,b,.02,(-.052,0,.07)),le(a,b,.58,(-.026,0,.062)),.148,e=1.0),mus(P,le(a,b,.02,(.050,0,.07)),le(a,b,.50,(.030,0,.062)),.132,e=1.0),mus(P,le(a,b,.25,(0,0,.045)),le(a,b,.84,(0,0,.050)),.098,e=.8),mus(P,le(a,b,.05,(.046,0,-.03)),le(a,b,.78,(.014,0,-.048)),.088,e=.8),mus(P,le(a,b,.10,(.080,0,.02)),le(a,b,.88,(.042,0,.03)),.064,e=.7)) # les jumeaux, le soléaire, le jambier, le péronier
    m=uni(.018,m,cap(P,le(a,b,.06,(-.012,0,-.078)),le(a,b,.93,(-.014,0,-.046)),.030,.020),ell(P,le(a,b,.07,(0,0,-.092)),(.036,.05,.03)),cap(P,le(a,b,.58,(0,0,.075)),b+V(0,-.05,.092),.026,.027),ell(P,b+V(.058,.01,0),(.032,.045,.042)),ell(P,b+V(-.060,.035,-.005),(.034,.05,.042)),cap(P,le(a,b,.80,(.01,0,-.055)),b+V(-.01,-.12,-.05),.011,.015))
    return m-.0055*fil(np.arctan2(z,x-.37)*8+y*1.4+3*g,bruit(P*2.6,81))-.006*bruit(P*7,30)-.0028*bruit(P*20,31)
PLAT=-.55 # l'angle qui pose le talon
def pied(P):
    c_,s_=np.cos(PLAT),np.sin(PLAT);r_=P-CHEVILLE;P=np.stack([P[:,0],CHEVILLE[1]+c_*r_[:,1]-s_*r_[:,2],CHEVILLE[2]+s_*r_[:,1]+c_*r_[:,2]],1)
    P=P-DP;x,y,z=P.T;b=V(.38,-2.92,.32);m=uni(.06,tub(P,[b,(.385,-3.20,.14),(.40,-3.46,-.16)],[.060,.078,.066],.05),cap(P,b+V(0,-.02,.02),(.38,-3.03,.415),.056,.062),cap(P,(.33,-3.52,-.20),(.485,-3.53,-.15),.060,.052),cap(P,(.45,-3.10,.30),(.49,-3.50,-.10),.04,.045),cap(P,(.42,-3.06,.27),(.44,-3.46,-.05),.076,.074))
    for k,(l,e) in enumerate(((.31,.050),(.30,.039),(.27,.037),(.23,.035),(.18,.034))):
        X=.300+k*.054;s=(k-1.2)*.030;p=[(X,-3.535,-.20),(X+s*.5,-3.505,-.22-l*.45),(X+s*.8,-3.560,-.24-l*.80),(X+s,-3.592,-.24-l)];m=uni(.014,m,tub(P,p,[e*1.05,e*.82,e*.80,e*.88],.012),ell(P,p[1],(e*.98,e,e)))
        o=V(*p[3])+V(0,e*.55,-e*.35);m=uni(.005,m,mus(P,o+V(0,.012,e*.9),o+V(0,-.012,-e*.62),e*.62,(0,1,-.4),.45,.5,.75)) # l'ongle
        m=uni(.024,m,cap(P,(.385+(k-1.8)*.018,-3.12,.09),(X,-3.475,-.18),.012,.014)) # le tendon
    v=np.abs(bruit(P*V(7,3,7),32));return np.maximum(m-.006*ss(.10,0,v)*ss(-3.5,-3.4,y)-.003*bruit(P*13,33)-.0014*bruit(P*32,34),-3.64-y)
# ---- un reste de pantalon : la même forme, un peu plus grosse, plissée, déchirée en bas
def ourlet(P):a=np.arctan2(P[:,2]-.02,P[:,0]-.3);k=np.stack([np.cos(a)*1.6,0*a+3,np.sin(a)*1.6],1);return -.46+.20*bruit(k,35)+.11*bruit(k*2.7,36)-.05*np.abs(np.sin(a*5.5))
plis=lambda P,g:.5*bruit(P*V(3.2,1.6,3.2)+V(0,1,0)*P[:,:1]*4,g)+.35*corde((P[:,1]+.9*np.abs(P[:,0])+.3*bruit(P*3,g+1))*13)
def toile_b(P):y=P[:,1];return np.maximum(tronc(P)-.026-.013*plis(P,37),np.maximum(y-.53-.05*np.abs(P[:,0])-.025*bruit(P*V(6,0,6),39),-.05-y))
def toile_c(P):y=P[:,1];return np.maximum(cuisse(P)-.030-.016*plis(P,40)-.03*ss(-.1,-.5,y),np.maximum(ourlet(P)-y,y-.35))
# ---- assembler dans une pose
COTES=(('D',1),('G',-1))
def rot(ax,deg):
    ax=nor(np.array(ax,float));a=np.radians(deg);K=np.array([[0,-ax[2],ax[1]],[ax[2],0,-ax[0]],[-ax[1],ax[0],0]]);return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*K@K
def tour(c,*r): # des rotations (axe, degrés) autour de c
    M=np.eye(3)
    for ax,d in r:M=rot(ax,d)@M
    T=np.eye(4);T[:3,:3]=M;T[:3,3]=np.array(c)-M@np.array(c);return T
PARENT=dict(tete='tronc',bras='tronc',avant='bras',main='avant',cuisse='bassin',tibia='cuisse',pied='tibia')
PIVOT=dict(tete=COU,bras=EPAULE,avant=COUDE,main=POIGNET,cuisse=HANCHE,tibia=GENOU,pied=CHEVILLE)
TAILLE=V(0,.8,.1)
def monter(pose): # {'tete': [...], 'brasD': [...]} -> la place de chaque os ; les rotations sont données dans le repère du parent
    # 'monde' : mêmes rotations, mais dans l'espace (l'angle qu'on voit) ; 'bassin' : le bassin par rapport au buste, la taille se tord entre les deux
    w=pose.get('monde',{});T={'tronc':tour(TAILLE,*pose.get('tronc',()))}
    if 'monte' in pose:T['tronc'][:3,3]+=pose['monte']
    if 'bassin' in pose:T['plie']=pose['bassin']
    T['bassin']=T['tronc']@tour(TAILLE,*pose.get('bassin',()))
    def os(p,piv,nom):
        t=T[p]@tour(piv,*pose.get(nom,()))
        if nom in w:t=tour((0,0,0),*w[nom]);t[:3,3]=(T[p]@np.append(piv,1.))[:3]-t[:3,:3]@np.array(piv,float)
        T[nom]=t
    os('tronc',COU,'tete')
    for c,s in COTES:
        for n in('bras','avant','main','cuisse','tibia','pied'):p=PARENT[n];os(p if p in('tronc','bassin') else p+c,PIVOT[n]*V(s,1,1),n+c)
    return T
def buste(P,T): # le tronc au repos, une fois détordu
    q=repos(P,T['tronc'],1)
    if 'plie' in T:
        k=ss(1.55,.40,q[:,1])
        for ax,d in reversed(T['plie']):
            a=np.radians(-d)*k;c,s=np.cos(a),np.sin(a);x,y,z=(q-TAILLE).T;q=(np.stack([x,c*y-s*z,s*y+c*z],1) if ax[0] else np.stack([c*x+s*z,y,c*z-s*x],1) if ax[1] else np.stack([c*x-s*y,s*x+c*y,z],1)).astype(F)+TAILLE
    return q
def place(P,T,nom,s):return buste(P,T) if nom=='tronc' else repos(P,T[nom],s)
def boite(*p,m=.33):p=np.array(p);return p.min(0)-m,p.max(0)+m
BOITES=dict(tete=((-.43,1.98,-1.68),(.43,3.98,-.08)),tronc=((-.95,-.28,-.87),(.95,3.0,.50)),bras=boite(EPAULE,COUDE,m=.38),avant=boite(COUDE,POIGNET,m=.25),main=(POIGNET+V(-1.2,-1.95,-1.15),POIGNET+V(.35,.16,.85)),cuisse=boite(HANCHE,GENOU,m=.33),tibia=boite(GENOU,CHEVILLE,m=.27),pied=(DP+V(.15,-3.7,-.8),DP+V(.7,-2.8,.6)))
# le bassin reste lisse, sans rien qui dépasse, de face comme en ombre chinoise : jeu pour enfants
SOUDE=dict(tete=.05,bras=.070,avant=.065,main=.03,cuisse=.15,tibia=.035,pied=.075)
def os_(nom,pose):
    n=nom if nom in('tete','tronc') else nom[:-1];o=pose.get('bouche',0)
    return n,(1 if nom[-1]!='G' else -1),dict(tete=lambda P:tete(P,o),tronc=tronc,bras=bras,avant=avant,main=lambda P:main(P,*pose.get('doigts'+nom[-1],((.20,.28,.22),1.))),cuisse=cuisse,tibia=tibia,pied=pied)[n]
def repos(P,T,s):M=np.linalg.inv(T);q=(P@M[:3,:3].T+M[:3,3]).astype(F);return q*V(s,1,1)
def dans(f,q,b,pas=.12): # f, seulement là où l'os peut être
    lo,hi=np.array(b[0],F),np.array(b[1],F);d=np.linalg.norm(np.maximum(np.maximum(lo-q,q-hi),0),axis=1);r=d+pas;k=d<=0
    if k.any():r[k]=f(q[k])
    return r
def corps(P,pose,T,tout=False):
    m=None;L={}
    for nom in('tronc','tete','brasD','brasG','avantD','avantG','mainD','mainG','cuisseD','cuisseG','tibiaD','tibiaG','piedD','piedG'):
        n,s,f=os_(nom,pose);d=dans(f,gauchir(place(P,T,nom,s),s),BOITES[n]);L[nom]=d;m=d if m is None else uni(SOUDE[n],m,d)
    return (m,L) if tout else m
def toile(P,pose,T):
    m=dans(toile_b,buste(P,T),((-.6,-.1,-.4),(.6,.75,.45)))
    for c,s in COTES:m=uni(.05,m,dans(toile_c,repos(P,T['cuisse'+c],s),((.0,-1.0,-.35),(.62,.45,.42))))
    return m
def pagne(P,pose,T): # une étoffe nouée aux hanches, courte et serrée : plus aucun lambeau qui pend (demande du créateur, version 131). Roblox refuse un corps nu : ne pas la retirer tout à fait
    q=buste(P,T);x,y,z=q[:,0],q[:,1],q[:,2]-.07;d=np.maximum(.45-y,0);a,b=.455+.05*d,.265+.10*d;an=np.arctan2(z/b,x/a);k=np.stack([np.cos(an)*2,0*an+5,np.sin(an)*2],1).astype(F)
    pl=.020*np.sin(an*13+2.2*bruit(k,71)+y*1.5)*ss(.42,.05,y)+.012*bruit(q*V(5,2,5),72);r=np.sqrt((x/a)**2+(z/b)**2);s=np.abs((r-1)*b*np.where(r>0,1,1)-pl)-.017
    ce=np.abs(np.sin(an));bas=.05-.36*ss(.55,.92,ce)+.035*bruit(k*1.6,73)+.02*np.abs(bruit(k*V(4.5,1,4.5),74));lam=np.maximum(s,np.maximum(bas-y,y-.46))
    h=.50+.05*np.abs(x)+.018*bruit(q*V(6,0,6),75);noeud=np.maximum(np.abs(np.maximum(corps(P,pose,T),-.05)-.022)-.024-.010*bruit(q*V(4,16,4),76),np.abs(y-h)-.075)
    return uni(.03,lam,noeud).astype(F)
enT=lambda f:lambda P,pose,T:f(loc(gauchir(repos(P,T['tete'],1),1)),pose.get('bouche',0))*ST
CHAMPS=dict(pagne=pagne,bave=enT(bave),corps=corps,toile=toile,dents=enT(dents),gencives=enT(gencives),yeux=enT(lambda q,o:globe(q)))
_J=None
def _bout(P):return np.concatenate([CHAMPS[_J[0]](p,*_J[1:]) for p in np.array_split(P,max(1,len(P)//60000))]).astype(F)
def mailler(champ,pose,lo,hi,pas,masque=None): # ne calcule finement que près de la surface
    global _J
    from skimage.measure import marching_cubes
    from scipy.ndimage import zoom
    T=monter(pose);_J=(champ,pose,T);lo,hi=np.array(lo,float),np.array(hi,float);K=8;n=np.ceil((hi-lo)/pas/K).astype(int)+1;gr=pas*K
    with Pool(4) as po:
        ev=lambda P:np.concatenate(po.map(_bout,np.array_split(P,16)))
        G=np.stack(np.meshgrid(*[np.arange(k+1) for k in n],indexing='ij'),-1).reshape(-1,3);c=ev(G*gr+lo).reshape(n+1)
        mi,ma=c[:-1,:-1,:-1].copy(),c[:-1,:-1,:-1].copy()
        for a in(0,1):
            for b in(0,1):
                for d in(0,1):w=c[a:n[0]+a,b:n[1]+b,d:n[2]+d];mi=np.minimum(mi,w);ma=np.maximum(ma,w)
        act=np.argwhere((mi<gr*1.0)&(ma>-gr*1.0));D=np.repeat(np.repeat(np.repeat(np.where((mi+ma)>0,gr,-gr).astype(F),K,0),K,1),K,2)
        e=np.stack(np.meshgrid(*[np.arange(K)]*3,indexing='ij'),-1).reshape(-1,3);I=(act[:,None]*K+e[None]).reshape(-1,3);D[I[:,0],I[:,1],I[:,2]]=ev(I*pas+lo)
    v,t,nn,_=marching_cubes(D,0.);v=(v*pas+lo).astype(F);return v,t.astype('i4')

# ---- les poses des images
_A={'brasD':[((0,0,1),24)],'brasG':[((0,0,1),-24)],'avantD':[((0,0,1),6),((1,0,0),8)],'avantG':[((0,0,1),-6),((1,0,0),8)],'cuisseD':[((0,0,1),5)],'cuisseG':[((0,0,1),-5)],'piedD':[((0,0,1),-4)],'piedG':[((0,0,1),4)]}
X,Y,Z=(1,0,0),(0,1,0),(0,0,1)
POSES=dict(a=dict(_A,bouche=0.),pose=dict(_A,bouche=1.),repos=dict(bouche=0.),
 guette=dict(bouche=.42,tronc=[(X,-17),(Z,4)],tete=[(X,16),(Z,-20),(Y,-10)],brasD=[(Z,7),(X,26)],brasG=[(Z,-12),(X,12)],avantD=[(X,14)],avantG=[(X,34),(Z,6)],mainD=[(X,-8)],mainG=[(X,12)],doigtsD=((.18,.45,.4),1.2),doigtsG=((.10,.75,.6),1.5),cuisseD=[(X,24),(Z,5)],cuisseG=[(X,-4),(Z,-7)],tibiaD=[(X,-22.7)],tibiaG=[(X,-16)],piedD=[(X,-1.4),(Z,-5)],piedG=[(X,20.1),(Z,7)]),
 # la charge : buste à 40°, bassin moins penché et tourné à l'inverse des épaules, un bras qui attrape, l'autre armé derrière, la tête penchée
 chasse=dict(bouche=.72,tronc=[(X,-42),(Y,-16),(Z,3)],bassin=[(X,20),(Y,28)],
  monde=dict(tete=[(X,-13),(Z,13)],brasG=[(X,64),(Z,-28)],brasD=[(X,-66),(Z,26)],cuisseD=[(X,56),(Z,8)],cuisseG=[(X,-41),(Z,-24)]),
  avantG=[(X,26)],avantD=[(X,44)],mainG=[(X,18)],mainD=[(X,20)],doigtsD=((.10,.70,.55),1.6),doigtsG=((.05,.42,.38),1.7),
  tibiaD=[(X,-52)],tibiaG=[(X,-8)],piedD=[(X,-13)],piedG=[(X,-14)]),
 cri=dict(bouche=1.,tronc=[(X,-12)],tete=[(X,2),(Z,-7),(Y,6)],brasD=[(Z,20),(X,16)],brasG=[(Z,-26),(X,34)],avantD=[(X,50),(Z,-10)],avantG=[(X,66),(Z,12)],mainD=[(X,20)],mainG=[(X,14)],doigtsD=((.12,.62,.5),1.4),doigtsG=((.05,.7,.55),1.5),cuisseD=[(X,34),(Z,6)],cuisseG=[(X,-14),(Z,-5)],tibiaD=[(X,-18.3)],tibiaG=[(X,-20)],piedD=[(X,-23.2),(Z,-6)],piedG=[(X,14.7),(Z,5)]))
