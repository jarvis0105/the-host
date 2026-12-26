# creature_ecorchee.py : la forme de la Créature écorchée (essai du 26 décembre 2026), d'après les images données par le créateur, sans rien reprendre d'un autre modèle.
# Tout est fait par formules (des distances signées). Chaque os a sa forme au repos ; `corps` les assemble dans une pose, sans couture. Repère du jeu : y en haut, face vers -z.
# Ici, aucune dépendance à Blender : les images sont faites par creature_ecorchee_photo.py, le fichier du jeu par creature_ecorchee_jeu.py.
import numpy as np
from multiprocessing import Pool
F='f4';V=lambda *a:np.array(a,F)
# ---- outils
_T=np.random.default_rng(11).random(4096).astype(F)*2-1
def bruit(p,g=0):
    p=np.asarray(p,F);i=np.floor(p);f=p-i;f=f*f*(3-2*f);i=i.astype(np.int64);h=lambda a,b,c:_T[((i[:,0]+a)*73856093^(i[:,1]+b)*19349663^(i[:,2]+c)*83492791^g*2654435761)&4095]
    x,y,z=f.T;l=lambda a,b,t:a+(b-a)*t
    return l(l(l(h(0,0,0),h(1,0,0),x),l(h(0,1,0),h(1,1,0),x),y),l(l(h(0,0,1),h(1,0,1),x),l(h(0,1,1),h(1,1,1),x),y),z)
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
le=lambda a,b,t,d=(0,0,0):a*(1-t)+b*t+V(*d)
# ---- les articulations (côté droit)
TAILLE,COU=V(0,.80,.10),V(0,2.62,-.36)
EPAULE,COUDE,POIGNET=V(.70,2.30,-.12),V(.98,.68,.06),V(1.04,-.98,-.14)
HANCHE,GENOU,CHEVILLE=V(.25,.30,.10),V(.36,-1.68,-.22),V(.38,-3.46,.30)
DP=CHEVILLE-V(.38,-2.92,.32) # le pied est écrit pour une cheville à cette place
SOL=-3.64+DP[1]
# ---- la tête, dans son repère : 1 = une demi-largeur de crâne, l'œil à y = 0, f vers l'avant
CT,ST=V(0,3.50,-.70),.245
loc=lambda P:(P-CT)*V(1,1,-1)/ST
mon=lambda q:V(*q)*V(1,1,-1)*ST+CT
OEIL,RO=V(.425,-.01,.865),.200
def bouche_(o): # le cadre de la bouche : milieu, demi-hauteur, demi-largeur, et combien la mâchoire descend
    D=1.62*o;h,b=-.98+.10*min(1,o*2),-1.035-D;return (h+b)/2,(h-b)/2,.33+.13*o,D
def cadre(x,y,o,g=0.):
    y=y+(1-o)*.55*x*x
    ym,hy,wx,D=bouche_(o);wx=wx+.03*o*np.cos((y-ym)/(hy+.3)*1.6);r=min(hy,.30);a,b=np.abs(x)-(wx-r),np.abs(y-ym)-(hy-r);return np.hypot(np.maximum(a,0),np.maximum(b,0))+np.minimum(np.maximum(a,b),0)-r-g
def devant(x,y,o):ym,hy,wx,D=bouche_(o);t=np.clip((ym+hy-y)/max(2*hy,.05),0,1);return 1.235-.02*(1-o)-.34*o*t-.80*x*x
def visage(q0,o):
    x0=q0[:,0];q=np.stack([np.sqrt(x0*x0+4e-4),q0[:,1],q0[:,2]],1);x,y,f=q.T;ym,hy,wx,D=bouche_(o);col=float(ss(.15,.8,o));g=bruit(q0*1.7,3);g2=bruit(q0*4.5,4)
    m=uni(.35,ell(q,(0,.66,-.14),(.97,1.12,1.28)),ell(q,(0,.80,.30),(.80,.86,.84)))
    m=moins(.22,m,ell(q,(1.12,.08,.62),(.26,.52,.42))) # la tempe creuse
    m=uni(.28,m,tub(q,[(0,.05,.36),(0,-.62,.46),(0,-1.18-D*.55,.44-.10*o)],[.80,.68,.54],.2))
    A,M=(.66,-.74-.50*D,.10+.05*o),(.17+.17*o,-1.55-.94*D,.90-.32*o)
    m=uni(.16,m,cap(q,A,M,.17,.16),cap(q,(.86,-.34,.14),A,.12,.15),ell(q,(0,-1.62-.97*D,.95-.32*o),(.30+.12*o,.20,.21)))
    m=uni(.16,m,cap(q,(.72,-.20,.48),A,.13,.15),cap(q,(.56,-.42,.84),(.46,-1.40-D*.9,.80-.25*o),.12,.11)) # la joue, tirée entre la pommette et la mâchoire
    m=uni(.20,m,tub(q,[(0,-1.50-D,.70-.3*o),(0,-1.50-.80*D,.18-.03*o),(0,-2.1-.45*D,-.12)],[.18,.22+.09*o,.28],.15)) # sous le menton, la gorge
    m=moins(.16,m,ell(q,(.84,-.88-.35*D,.82),(.27,.46+.36*D,.44))) # la joue rentre
    m=uni(.19,m,tub(q,[(.38,-.36,1.00),(.68,-.31,.76),(.90,-.24,.22)],[.10,.125,.11],.08)) # pommette
    m=uni(.18,m,ell(q,(0,-.86,.92),(.40,.32,.28)))
    m=moins(.12,m,ell(q,(.435,-.05,1.12),(.30+.02*o,.25+.04*o,.42))) # l'orbite
    # le sourcil : lourd ; triste au repos (haut au milieu), furieux quand elle hurle
    i,e=.36-.20*col,.20+.16*col
    m=uni(.26,m,ell(q,(.38,.34,.98),(.40,.20,.22)));m=uni(.15,m,tub(q,[(.08,i-.04,1.16+.05*col),(.40,.25-.03*col,1.17+.04*col),(.78,e-.05,.84)],[.10,.115+.02*col,.085],.07))
    m=uni(.07,m,mus(q,(.07,i-.02,1.20),(.13,.86,1.10),.055,(0,0,1),.8)) # le pli entre les sourcils
    # le nez : arête mince, bout large
    m=uni(.09,m,tub(q,[(0,.20,1.13),(0,-.16,1.28),(0,-.50,1.44)],[.095,.10,.15],.08),ell(q,(.15,-.56,1.26),(.13,.115,.17)));m=uni(.06,m,ell(q,(0,-.56,1.46),(.135,.115,.12)))
    m=moins(.035,m,ell(q,(.095,-.675,1.33),(.060,.07,.11)));m=moins(.05,m,cap(q,(.20,-.47,1.36),(.29,-.62,1.18),.012,.02))
    # les paupières, posées sur le globe
    r=q-OEIL;d=np.linalg.norm(r,axis=1);dx=r[:,0];haut=.075+.030*o-.9*dx*dx+dx*(.50*col-.26*(1-col));bas=-.118-.045*o+1.0*dx*dx;co=np.abs(d-RO-.030)-.026
    m=uni(.05,m,np.maximum(np.maximum(co,haut-r[:,1]),-.02-r[:,2]),np.maximum(np.maximum(co,r[:,1]-bas),-.02-r[:,2]))
    m=uni(.05,m,mus(q,(.19,-.17,1.10),(.68,-.19,.95),.032,(0,1,0),.6));m=moins(.07,m,mus(q,(.18,-.30,1.19),(.62,-.40,1.10),.035)) # la poche, le cerne
    # le sillon du nez à la bouche, les lèvres, le trou
    m=moins(.09,m,mus(q,(.24,-.58,1.24),(.50+.06*o,-1.02-D*.35,1.05-.1*o),.045,e=1.))
    s=cadre(q0[:,0],y,o);fd=devant(x,y,o);hautl=ss(ym-.1,ym+.05,y);rl=.058-.006*o+.010*(1-hautl)
    m=uni(.075,m,np.hypot(s-.045,f-fd+.03)-rl);m=moins(.05,m,mus(q,(0,-.72,1.30),(0,-.92,1.27),.035)) # la gouttière sous le nez
    m=moins(.04,m,np.maximum(s+.012,.35-f));m=moins(.10,m,ell(q,(0,ym-.02*o,.50),(.33+.13*o,hy+.05+.07*o,.62))) if o>.02 else m
    # l'oreille, grande et décollée
    c,si=.62,.785;a=(x-.90)*c-(f+.10)*si;n=(x-.90)*si+(f+.10)*c;v=y+.12;la=.23-.08*ss(.0,-.38,v);sd=(np.hypot((a-.12)/la,v/.39)-1)*la
    eo=uni(.05,np.hypot(sd,n-.02)-.050,np.maximum(np.maximum(np.abs(n+.05)-.03,sd),-.25-a),np.hypot(np.abs((np.hypot((a-.10)/.13,(v-.04)/.27)-1)*.13),n+.01)-.035)
    m=uni(.07,m,eo,ell(q,(.94,-.20,.06),(.07,.09,.07)))
    # les fibres : la joue du haut vers la mâchoire, la gorge en travers ; le front plissé
    jo=ss(.30,.52,np.maximum(x,.62*(y>-.45)))*ss(-.30,-.50,y)*ss(-.35,-.05,f)*ss(.0,.14,s)*ss(1.20,1.0,f);u=(f+.10*x+.10*y+.05*g)*17
    m=m-(.012+.026*o)*(corde(u)+.4*corde(u*2.3+1+3*g))*jo
    go=ss(-1.62-D,-1.86-D,y)*ss(.52,.30,x)*ss(-.2,.15,f)*ss(-3.9,-3.3,y);m=m-(.014+.014*o)*corde((y+1.1*x*x+.06*g)*13)*go
    fr=ss(.42,.70,y)*ss(1.45,1.1,y)*ss(.35,.75,f);m=m+.006*fr*(.62-.3*col)*np.sin((y+.10*np.cos(x*5)+.05*g)*26)
    veine=np.abs(bruit(np.stack([x0*2.2,y*1.1,f*1.6],1),21));m=m-.010*ss(.07,.0,veine)*ss(.25,.7,y)
    return m-.018*g-.007*g2-.003*bruit(q0*14,5)
def globe(q0):q=np.abs(q0*V(1,0,0))+q0*V(0,1,1);return np.linalg.norm(q-OEIL,axis=1)-RO
PHI=np.radians([5.5,17,30,44,58,71]);LONG=[.17,.17,.20,.40,.19,.14];LONB=[.14,.14,.16,.30,.17,.12]
def arc(p,o,bas):
    ym,hy,wx,D=bouche_(o);w=.31+.11*o;k=ss(0,.5,o);return ((w*np.sin(p),ym-hy+(.09*k-.035) if bas else ym+hy+.055-.15*k,(.74 if not bas else .72-.36*o)+.36*np.cos(p)))
def dents(q0,o):
    q=np.abs(q0*V(1,0,0))+q0*V(0,1,1);L=[]
    for bas,lg in((0,LONG),(1,LONB)):
        for p,l,k in zip(PHI,lg,range(6)):
            a=np.array(arc(p,o,bas));s=1 if bas else -1;t=np.array((-.02 if k==3 else 0,s*l,.02-.02*k));L+=[tub(q,[a,a+t*.55+np.array((0,0,.012)),a+t],[.047,.040,.008 if k==3 else .016],.02)]
    return uni(.008,*L)
def gencives(q0,o):
    q=np.abs(q0*V(1,0,0))+q0*V(0,1,1);L=[]
    for bas in(0,1):
        P=[arc(p,o,bas) for p in np.radians([0,20,40,60,82])];s=-1 if bas else 1;L.append(tub(q,[(a,b+s*.07,c-.03) for a,b,c in P],[.085]*5,.03));L.append(uni(.03,*[ell(q,np.array(arc(p,o,bas))+V(0,s*.03,.0),(.05,.075,.055)) for p in PHI]))
    ym,hy,wx,D=bouche_(o);b=ym-hy;la=tub(q0,[(0,b-.10,.86-.36*o),(0,b+.05,.60-.33*o),(0,b+.12,.22-.2*o)],[.13,.17,.20],.1);la=uni(.03,la,ell(q,(.10,b+.0,.66-.34*o),(.13,.10,.30)));la=moins(.05,la,cap(q0,(0,b+.10,.98-.36*o),(0,b+.27,.35-.3*o),.015,.02))
    return uni(.02,*L,la)
def cou(P,o): # du torse au crâne : long, tout en cordes
    q=np.stack([np.sqrt(P[:,0]**2+2e-5),P[:,1],P[:,2]],1);x,y,z=q.T;D=.42*o
    m=tub(P,[(0,2.36,-.16),(0,2.72,-.32),(0,3.05,-.47),(0,3.40,-.58)],[.185,.140,.138,.17],.08)
    m=uni(.045,m,tub(q,[(.035,2.47,-.42),(.085,2.80,-.52),(.165,3.32,-.62)],[.032,.050,.046],.03),tub(q,[(.17,2.52,-.30),(.115,2.86,-.40),(.15,3.25,-.52)],[.03,.032,.03],.03),cap(P,(0,2.56,-.44),(0,3.02-D*.2,-.68),.040,.050))
    m=uni(.04,m,ell(P,(0,2.96-D*.25,-.665),(.040,.055,.045)),tub(q,[(.05,2.60,.0),(.055,2.95,-.28),(.07,3.35,-.42)],[.06,.045,.05],.03))
    m=moins(.05,m,ell(P,(0,2.49,-.50),(.040,.055,.06)))
    for i in range(4):m=uni(.03,m,ell(P,(0,2.68+.15*i,-.135-.080*i),(.03,.036,.042)))
    a=np.arctan2(x,-(z+.42+.45*(y-2.9)));return m-.006*corde(a*9+2*y+1.2*bruit(P*4,6))*ss(2.5,2.7,y)-.004*bruit(P*9,7)
def tete(P,o):q=loc(P);return uni(.045,visage(q,o)*ST,cou(P,o))
# ---- le tronc
cote_=lambda th:-.20*np.sin(1.5*th) # la course d'une côte : du sternum, elle plonge sur le flanc puis remonte vers le dos
def tronc(P0):
    P=np.stack([np.sqrt(P0[:,0]**2+3e-5),P0[:,1],P0[:,2]],1);x,y,z=P.T;g=bruit(P0*2.6,8);th=np.arctan2(x,-(z-.02)*1.15)
    cg=uni(.20,ell(P,(0,1.78,-.02),(.455,.78,.345)),ell(P,(0,2.22,-.04),(.50,.36,.29)),ell(P,(0,1.52,-.02),(.42,.42,.33)))
    # les côtes
    ry=y-cote_(th);rib=np.sin(ry*2*np.pi/.158+.5*g);cg=cg-(.017*np.sign(rib)*np.abs(rib)**.8)*ss(2.36,2.12,y+.25*ss(.9,2.2,th))*ss(.05,.32,th)*ss(1.0,1.2,y)
    arche=1.66-.50*ss(.02,1.05,th)+.03*g;cg=inter(.075,cg,arche-y) # l'arche des côtes, coupée net : le ventre tombe dessous
    ventre=uni(.12,tub(P,[(0,1.70,.0),(0,1.28,.075),(0,.86,.10),(0,.46,.08)],[.30,.235,.212,.225],.12),ell(P,(.10,.52,.06),(.20,.24,.19)))
    ventre=uni(.06,ventre,tub(P,[(.07,1.7,.20),(.085,1.2,.24),(.08,.6,.22)],[.09,.085,.09],.05)) # les deux colonnes du dos
    m=uni(.045,ventre,cg)
    for i in range(3):ventre_=ell(P,(.075,1.36-.20*i,-.125+.018*i),(.075,.088,.055));m=uni(.045,m,ventre_)
    ab=ss(1.45,1.2,y)*ss(.45,.6,y)*ss(0,-.05,z);m=m+.012*np.exp(-(x/.022)**2)*ab+.007*np.sin((y+.4*x*x)*32+g)*ab*ss(.16,.02,x) # le milieu du ventre
    m=moins(.03,m,ell(P,(0,.74,-.125),(.018,.028,.04)))
    # le sternum fendu, les pectoraux en éventail
    m=uni(.07,m,mus(P,(.02,2.20,-.32),(.64,2.25,-.21),.185,(0,.2,-1),.58,.5,.55),mus(P,(.03,1.98,-.35),(.62,2.17,-.19),.165,(0,.1,-1),.58,.5,.5),mus(P,(.10,2.38,-.28),(.60,2.32,-.24),.085,(0,.4,-1),.6))
    a=np.arctan2(y-2.20,.80-x);ev=ss(.025,.09,x)*ss(.66,.52,x)*ss(1.70,1.84,y+.25*x)*ss(2.44,2.34,y)*ss(-.10,-.2,z);m=m-.0135*(corde(a*13+.9*g)+.35*corde(a*31+2*g))*ev
    den=ss(.32,.42,x)*ss(1.15,1.4,y)*ss(1.98,1.8,y)*ss(.16,.02,np.abs(z+.05));m=m-.010*corde((y+.9*z)*22+g)*den # les dents de scie du flanc
    m=moins(.05,m,cap(P,(0,2.44,-.44),(0,1.62,-.42),.016,.030))
    # clavicules, creux au-dessus, trapèzes
    m=uni(.05,m,tub(P,[(.045,2.455,-.385),(.24,2.50,-.345),(.46,2.50,-.22),(.64,2.46,-.13)],[.040,.031,.033,.040],.03));m=moins(.09,m,ell(P,(.27,2.60,-.235),(.17,.050,.07)))
    m=uni(.09,m,tub(P,[(.06,2.74,-.24),(.26,2.56,-.12),(.62,2.46,-.06)],[.085,.105,.070],.10),tub(P,[(.05,2.52,-.02),(.30,2.44,.04),(.60,2.40,.0)],[.11,.10,.06],.08),ell(P,(.14,2.46,-.16),(.30,.11,.17)),ell(P,(.46,2.44,-.13),(.20,.085,.13)))
    # le dos : omoplates, grand dorsal, vertèbres
    m=uni(.06,m,mus(P,(.17,2.20,.24),(.40,1.86,.24),.16,(.3,.1,1),.42,.5,.5),tub(P,[(.13,2.24,.26),(.40,2.38,.20),(.62,2.42,.04)],[.028,.032,.032],.03),tub(P,[(.14,2.24,.27),(.18,1.95,.30),(.33,1.76,.27)],[.026,.028,.030],.03))
    m=uni(.08,m,mus(P,(.13,1.05,.17),(.56,2.08,.05),.175,(.6,0,1),.62,.6,.4),mus(P,(.24,.70,.05),(.38,1.42,-.05),.085,(1,0,-.4),.6,.7,.4))
    for i in range(15):t=i/14;yy=.55+2.05*t;m=uni(.028,m,ell(P,(0,yy,.215+.105*np.sin(np.pi*min(1,t*1.15))-.19*ss(.82,1,t)),(.030,.044,.052)))
    m=moins(.03,m,cap(P,(.045,.7,.32),(.05,2.3,.36),.018,.02))
    # le bassin : deux os qui pointent, et rien d'autre
    m=uni(.05,m,tub(P,[(.225,.57,-.065),(.262,.62,.03),(.215,.64,.16),(.10,.58,.23)],[.052,.045,.046,.05],.04));m=uni(.10,m,ell(P,(0,.28,.10),(.24,.20,.17)),ell(P,HANCHE,(.17,.19,.17)),ell(P,(.13,.22,.22),(.14,.17,.13)))
    m=moins(.05,m,mus(P,(.215,.47,-.12),(.055,.14,-.12),.038))
    ten=np.arctan2(x,y-.0)*ss(.02,.06,x)*ss(.24,.18,x)*ss(.05,.12,y)*ss(.36,.24,y)*ss(-.0,-.06,z);m=m-.006*corde(ten*16)*(ten>0)
    m=uni(.08,m,ell(P,EPAULE+V(-.05,0,0),(.15,.17,.15)))
    return m-.010*g-.0045*bruit(P0*8,9)-.002*bruit(P0*24,10)
# ---- les membres
def bras(P):
    a,b=EPAULE,COUDE;x,y,z=P.T;g=bruit(P*3,11)
    m=tub(P,[a+V(-.02,0,0),le(a,b,.3),le(a,b,.82),b],[.13,.095,.070,.066],.05)
    m=uni(.05,m,mus(P,a+V(-.07,.10,-.10),le(a,b,.42,(.035,0,-.02)),.125,(0,0,1),.85,.55,.35),mus(P,a+V(.02,.13,0),le(a,b,.44,(.055,0,.0)),.135,(1,.2,0),.85,.55,.4),mus(P,a+V(-.05,.10,.11),le(a,b,.42,(.03,0,.04)),.120,(0,0,1),.85,.55,.35)) # le deltoïde, en trois
    w=np.arctan2(z-a[2],x-a[0]+.10);am=ss(1.72,1.98,y)*ss(.02,.12,x-a[0]+.12);m=m-.0125*(corde(w*7.5+.8*g)+.35*corde(w*19+g))*am
    m=uni(.05,m,mus(P,le(a,b,.22,(0,0,-.05)),le(a,b,.93,(0,0,-.045)),.078,e=.8),mus(P,le(a,b,.15,(0,0,.05)),le(a,b,.80,(.02,0,.045)),.080,e=.7),mus(P,le(a,b,.2,(-.04,0,.03)),le(a,b,.75,(-.03,0,.04)),.062))
    m=uni(.04,m,ell(P,b+V(0,.03,.065),(.042,.075,.040)),ell(P,b+V(.058,.02,0),(.034,.055,.042)),ell(P,b+V(-.060,.02,0),(.036,.055,.042)),cap(P,le(a,b,.72,(0,0,.07)),b+V(0,.06,.07),.022,.026))
    v=np.abs(bruit(np.stack([x*5,y*1.6,z*5],1),22));return m-.007*ss(.09,0,v)*ss(-.02,-.1,z-a[2]*(y>1.5))-.004*corde(np.arctan2(z,x-.85)*6+y*2+2*g)*ss(2.0,1.7,y)-.004*bruit(P*9,12)-.0018*bruit(P*26,13)
def avant(P):
    a,b=COUDE,POIGNET;x,y,z=P.T;g=bruit(P*3,14)
    m=tub(P,[a,le(a,b,.25),le(a,b,.75),b],[.070,.072,.056,.056],.05);m=uni(.05,m,mus(P,a+V(.045,.10,-.01),le(a,b,.62,(.03,0,-.02)),.082,(1,0,0),.9,.7),mus(P,a+V(-.045,.02,-.02),le(a,b,.66,(-.025,0,-.01)),.078,(1,0,0),.9,.7),mus(P,a+V(0,-.02,.06),le(a,b,.75,(0,0,.035)),.060,e=.7))
    m=uni(.03,m,cap(P,a+V(0,0,.07),b+V(.02,.04,.055),.026,.020),ell(P,b+V(.030,.04,.058),(.032,.045,.032)),ell(P,b+V(.015,.03,-.055),(.030,.05,.028)),*[cap(P,le(a,b,.55,(-.045,0,-.02+.03*i)),b+V(-.042,0,-.02+.025*i),.008,.013) for i in range(2)])
    v=np.abs(bruit(np.stack([x*5.5,y*1.5,z*5.5],1),23));return m-.008*ss(.09,0,v)-.005*corde(np.arctan2(z,x-1.01)*5.5+y*1.5+2*g)-.004*bruit(P*9,15)-.0018*bruit(P*26,16)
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
        f=uni(.02,cap(q,p[0],p[1],r*1.12,r*.90),cap(q,p[1],p[2],r*.90,r*.80),cap(q,p[2],p[3]-d*r*.6,r*.80,r*.74));f=uni(.028,f,*[ell(q,p[i]+n*r*.12,(r*1.05,r*1.22,r*1.03)) for i in(1,2)])
        on=p[3]+n*r*.52;f=uni(.006,f,mus(q,on-d*r*1.5,on+d*r*.62,r*.50,n,.45,.5,.75));return f,p
    for i,(z,l,ec) in enumerate(DOIGTS):
        f,p=doigt((.0,-.50+.035*abs(i-1.2),z),l,ec*ecart,.056-.004*(i==3),[plie[0]*(1+.12*i),plie[1]*(1+.1*i),plie[2]]);m=uni(.035,m,f);m=uni(.030,m,ell(q,p[0]+V(.022,.0,0),(.052,.058,.052)),cap(q,(.045,-.10,z*.35),p[0]+V(.055,.02,0),.013,.018))
    f,p=doigt((-.015,-.17,.13),.66,.72*ecart,.060,[.25,plie[1]*.7,plie[2]*.8],.5);m=uni(.05,m,f)
    return MA*m-.006*corde(q[:,1]*26+3*g)*ss(-.55,-.7,q[:,1])*.5-.0035*bruit(P*13,18)-.0016*bruit(P*34,19)
def cuisse(P):
    a,b=HANCHE,GENOU;x,y,z=P.T;g=bruit(P*2.8,24)
    m=tub(P,[a,le(a,b,.35),le(a,b,.85),b],[.155,.125,.088,.088],.06)
    m=uni(.055,m,mus(P,le(a,b,.02,(0,0,-.07)),le(a,b,.92,(0,0,-.03)),.105,e=.6),mus(P,le(a,b,.06,(.075,0,-.01)),le(a,b,.90,(.050,0,-.03)),.112,e=.65),mus(P,le(a,b,.42,(-.05,0,-.03)),le(a,b,.95,(-.05,0,-.03)),.080,e=.8),mus(P,le(a,b,.0,(-.07,-.02,.03)),le(a,b,.62,(-.05,0,.02)),.105,e=.6),mus(P,le(a,b,.05,(.02,0,.09)),le(a,b,.93,(.05,0,.06)),.090,e=.7),mus(P,le(a,b,.05,(-.05,0,.09)),le(a,b,.93,(-.05,0,.06)),.085,e=.7))
    m=uni(.035,m,ell(P,b+V(0,.03,-.085),(.056,.072,.040)),ell(P,b+V(.065,.0,0),(.04,.075,.06)),ell(P,b+V(-.065,.0,0),(.04,.075,.06)),cap(P,b+V(0,.10,-.075),b+V(0,.30,-.075),.024,.018))
    m=moins(.085,m,mus(P,le(a,b,.10,(-.075,0,-.115)),le(a,b,.78,(-.055,0,-.115)),.016))
    w=np.arctan2(z,x-.30);v=np.abs(bruit(np.stack([x*4.5,y*1.3,z*4.5],1),25));return m-.006*corde(w*6+y*1.2+2*g)*ss(.1,-.2,y)-.007*ss(.08,0,v)-.005*bruit(P*8,26)-.002*bruit(P*25,27)
def tibia(P):
    a,b=GENOU,CHEVILLE;x,y,z=P.T;g=bruit(P*3,28);m=tub(P,[a,le(a,b,.3),le(a,b,.75),b],[.084,.072,.056,.058],.05)
    m=uni(.05,m,mus(P,le(a,b,.02,(.035,0,.05)),le(a,b,.62,(.02,0,.045)),.092,e=.65),mus(P,le(a,b,.02,(-.04,0,.05)),le(a,b,.56,(-.02,0,.045)),.088,e=.65),mus(P,le(a,b,.05,(.045,0,-.02)),le(a,b,.80,(.02,0,-.03)),.062))
    m=uni(.028,m,cap(P,le(a,b,.06,(-.01,0,-.066)),le(a,b,.93,(-.012,0,-.040)),.030,.020),ell(P,le(a,b,.07,(0,0,-.078)),(.034,.05,.03)),cap(P,le(a,b,.55,(0,0,.062)),b+V(0,-.05,.085),.022,.026),ell(P,b+V(.052,.01,0),(.030,.045,.042)),ell(P,b+V(-.055,.035,-.005),(.032,.05,.042)))
    v=np.abs(bruit(np.stack([x*5,y*1.4,z*5],1),29));return m-.004*corde(np.arctan2(z,x-.37)*6+2*g)-.008*ss(.08,0,v)-.004*bruit(P*9,30)-.0018*bruit(P*26,31)
def pied(P):
    P=P-DP;x,y,z=P.T;b=V(.38,-2.92,.32);m=uni(.06,tub(P,[b,(.385,-3.20,.14),(.40,-3.46,-.16)],[.060,.078,.066],.05),cap(P,b+V(0,-.02,.02),(.38,-3.02,.45),.052,.064),cap(P,(.33,-3.52,-.20),(.485,-3.53,-.15),.060,.052),cap(P,(.45,-3.10,.30),(.49,-3.50,-.10),.04,.045))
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
PARENT=dict(tete='tronc',bras='tronc',avant='bras',main='avant',cuisse='tronc',tibia='cuisse',pied='tibia')
PIVOT=dict(tete=COU,bras=EPAULE,avant=COUDE,main=POIGNET,cuisse=HANCHE,tibia=GENOU,pied=CHEVILLE)
def monter(pose): # {'tete': [...], 'brasD': [...]} -> la place de chaque os ; les rotations sont données dans le repère du parent
    T={'tronc':tour((0,.8,.1),*pose.get('tronc',()))}
    if 'monte' in pose:T['tronc'][:3,3]+=pose['monte']
    T['tete']=T['tronc']@tour(COU,*pose.get('tete',()))
    for c,s in COTES:
        for n in('bras','avant','main','cuisse','tibia','pied'):p=PARENT[n];T[n+c]=T[p if p=='tronc' else p+c]@tour(PIVOT[n]*V(s,1,1),*pose.get(n+c,()))
    return T
def boite(*p,m=.33):p=np.array(p);return p.min(0)-m,p.max(0)+m
BOITES=dict(tete=((-.42,2.25,-1.25),(.42,4.02,.05)),tronc=((-.92,-.05,-.55),(.92,3.0,.50)),bras=boite(EPAULE,COUDE,m=.28),avant=boite(COUDE,POIGNET,m=.2),main=(POIGNET+V(-1.2,-1.95,-1.15),POIGNET+V(.35,.16,.85)),cuisse=boite(HANCHE,GENOU,m=.27),tibia=boite(GENOU,CHEVILLE,m=.2),pied=(DP+V(.15,-3.7,-.8),DP+V(.7,-2.8,.6)))
SOUDE=dict(tete=.05,bras=.055,avant=.035,main=.03,cuisse=.07,tibia=.035,pied=.03)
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
        n,s,f=os_(nom,pose);d=dans(f,repos(P,T[nom],s),BOITES[n]);L[nom]=d;m=d if m is None else uni(SOUDE[n],m,d)
    return (m,L) if tout else m
def toile(P,pose,T):
    m=dans(toile_b,repos(P,T['tronc'],1),((-.6,-.1,-.4),(.6,.75,.45)))
    for c,s in COTES:m=uni(.05,m,dans(toile_c,repos(P,T['cuisse'+c],s),((.0,-1.0,-.35),(.62,.45,.42))))
    return m
enT=lambda f:lambda P,pose,T:f(loc(repos(P,T['tete'],1)),pose.get('bouche',0))*ST
CHAMPS=dict(corps=corps,toile=toile,dents=enT(dents),gencives=enT(gencives),yeux=enT(lambda q,o:globe(q)))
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
