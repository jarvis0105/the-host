# SCP-096, sculpté par nos soins d'après sa description (« SCP-096 » de Dr Dan, SCP Foundation, CC BY-SA 3.0). Ce modèle est sous la même licence (CREDITS.md). Aucun modèle d'un autre jeu.
from forge import *
import forge,math
MATS=forge.MATS;I=MATS
for m in('peau','gueule','dent','orbite','ongle','linge','langue'):MATS.setdefault(m,len(MATS))
forge.GRAIN=.30;COUL=(.86,.93,1);RAY=.050;p_='peau'
def paire(f):
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
le=lambda a,b,t:V3(*a)*(1-t)+V3(*b)*t
# --- la tête : un crâne d'homme, nu ; la mâchoire se décroche et la peau suit
OEC=V3(.118,2.548,-.272);NC=V3(.22,.0,-1);NC/=np.linalg.norm(NC);LC=V3(-1,-.10,0);LC=LC-NC*(LC@NC);LC/=np.linalg.norm(LC);RC_=np.stack([LC,np.cross(NC,LC),NC],1).astype('f4')
YEUX=[[float(x) for x in OEC],[-float(OEC[0]),float(OEC[1]),float(OEC[2])]]
HAUT=2.292;BAS=lambda o:2.262-.365*o;MENT=lambda o:2.075-.350*o  # lèvre du haut (fixe), lèvre du bas, menton
def bouche(o):
    a,b=HAUT,BAS(o);f=ell((0,(a+b)/2,-.36),(.088+.012*o,(a-b)/2+.004,.24));f.o=o;return f
def visage(o):
    B=bouche(o);b=BAS(o);mt=MENT(o);yb=(HAUT+b)/2;hb=(HAUT-b)/2;zm=-.285+.045*o
    t=[(p_,ell((0,2.705,.035),(.262,.285,.335)),0),(p_,ell((0,2.735,-.13),(.215,.20,.175)),.12),
     (p_,loft((0,2.62,-.05),(0,mt+.02,-.13+.03*o),[(0,.236,.235,.20),(.25,.228,.225,.17),(.5,.196,.205,.12),(.75,.158,.180,.08),(.92,.118,.160,.06),(1,.080,.120,.05)],ex=2.3,bouts=.08),.10),
     # l'os : arcades, pommettes, angle de la mâchoire, menton
     (p_,paire(cap((.030,2.622,-.312),(.190,2.640,-.225),.034,.030)),.055),(p_,paire(ell((.178,2.455,-.205),(.066,.044,.080),rot(0,32,-10))),.065),
     (p_,paire(chaine([(.214,2.42,.02),(.208,2.30-.10*o,.0),(.135,(2.17+mt)/2-.12*o,-.14),(.040,mt+.012,zm+.020)],[.040,.052,.046,.050])),.07),(p_,ell((0,mt+.020,zm+.012),(.066,.046,.050)),.05),
     (p_,paire(ell((.196,2.36-.05*o,-.055),(.034,.115+.05*o,.075),rot(0,0,-5))),.05),  # le masséter, tendu quand elle s'ouvre
     ('-',paire(ell((.168,2.315-.07*o,-.235),(.036,.070+.06*o,.050),rot(0,28,-10))),.075),('-',paire(ell((.262,2.685,-.115),(.040,.085,.090))),.08),
     # le nez : arête, bout, ailes, narines
     (p_,cap((0,2.585,-.300),(0,2.445,-.362),.026,.032),.045),(p_,ell((0,2.418,-.374),(.036,.032,.038)),.030),(p_,paire(ell((.037,2.408,-.342),(.021,.025,.034))),.018),('-',paire(ell((.019,2.386,-.364),(.0115,.016,.021),rot(18,0,-18))),.008),
     (p_,paire(chaine([(.046,2.415,-.325),(.078,2.36,-.300),(.102,2.295,-.265),(.104,yb,-.235)],[.018,.020,.020,.014])),.045),  # le sillon, du nez au coin de la bouche
     # les yeux : orbite creusée, paupières, poche dessous
     ('-',paire(ell(OEC+NC*.034,(.082,.058,.062),RC_)),.050),('orbite',paire(ell(OEC-NC*.030,(.070,.060,.05),RC_)),0),
     (p_,paire(ell(OEC,(.074,.063,.061),RC_)),.020),('-',paire(ell(OEC+NC*.060+V3(0,-.002,0),(.058,.0335,.08),RC_)),.009),('orbite',paire(ell(OEC-NC*.010,(.054,.050,.048),RC_)),0),
     (p_,paire(chaine([OEC+V3(-.060,-.030,-.020),OEC+V3(-.010,-.055,-.022),OEC+V3(.050,-.036,.010)],[.010,.015,.010])),.022),
     # les lèvres, puis le trou
     (p_,ell((0,yb,-.262+.02*o),(.100+.012*o,hb+.030,.085)),.045),('-',B,.012),(p_,paire(ell((.142,yb,-.205),(.027,hb+.035,.095),rot(0,14,0))),.020),('gueule',ell((0,yb,-.02),(.115,hb+.05,.07)),0),('gueule',paire(ell((.112,yb,-.13),(.020,hb+.02,.12))),0)]
    # gencives et dents : une vraie arcade, chaque dent plantée dans la chair
    R=(.074,.092);n=6
    for h,y,s in((1,HAUT+.004,-1),(0,b-.002,1)):
        zz=-.205 if h else -.205+.03*o
        t.append(('langue',chaine([(R[0]*math.sin(a),y-s*.004,zz-R[1]*math.cos(a)+.012) for a in np.linspace(-1.45,1.45,7)],[.017]*7),.006))
        for k in range(-n,n+1):
            if h and k==0:continue
            a=(k-(.5 if h and k>0 else -.5 if h else 0))*.225;q=abs(k);w=.0098-.0004*q;l=(.019,.0185,.0165,.021,.016,.015,.014)[q]*(1.05 if h else .9)*(1+.10*((k*37)%5-2)/2);x=R[0]*math.sin(a);z=zz-R[1]*math.cos(a)
            t.append(('dent',cap((x,y+s*.004,z),(x*.985,y+s*(.006+l),z+.003),w,w*.72),.002))
    if o>.2:t+=[('langue',chaine([(0,b+.045,-.06),(.004,b+.060,-.14),(.010,b+.045,-.215)],[.044,.044,.026]),.02)]
    if o>.6:
        for x,r in((.034,.0036),(-.046,.0030)):t.append(('dent',chaine([(x,HAUT-.02,-.285),(x*1.12,yb,-.262),(x*1.05,b+.02,-.262)],[r*2,r,r*2]),.005))
    return t+[(p_,paire(coupe(ell((.262,2.500,.035),(.030,.080,.052),rot(8,18,-6)),lambda P:.238-P[:,0])),.018),('-',paire(ell((.284,2.505,.018),(.014,.044,.024))),.011),(p_,paire(ell((.258,2.430,.018),(.016,.022,.018))),.015),
     # le cou : trachée, sterno-mastoïdiens, trapèzes
     (p_,loft((0,2.48,.10),(0,1.66,.09),[(0,.175,.13,.20),(.4,.165,.14,.19),(.75,.205,.17,.21),(1,.30,.21,.25)],bouts=.08),.09),(p_,paire(cap((.190,2.36,.05),(.055,1.80,-.085),.046,.040)),.045),(p_,cap((0,2.02,-.055),(0,1.80,-.075),.040,.034),.05),(p_,paire(cap((.11,2.40,.20),(.34,1.74,.16),.07,.10)),.09)]
tete,mi,crie=visage(0.),visage(.42),visage(1.)
def mo(o):
    B=bouche(o)
    def f(P,m):m=m.copy();m[(m==I[p_])&(B(P)<.0065)&(P[:,2]>-.330)&(abs(P[:,0])<.096+.008*o)]=I['gueule'];return m
    return f
def rt(P,m):
    r=np.zeros(len(P),'f4');q=m==I[p_];p=P[q];x=abs(p[:,0]);y=p[:,1];av=lisse(p[:,2],-.05,-.18)
    d2=((np.stack([x,y,p[:,2]],1)-OEC)**2).sum(1)**.5
    r[q]=.0016*bruit(p,6,2)+.0030*bruit(p,1.6,2)+.0028*np.sin(y*90-4*x*x*8+bruit(p,.8)*1.2)*lisse(y,2.66,2.71)*lisse(y,2.86,2.78)*av
    r[q]+=.0030*np.sin(d2*170+1.2*bruit(p,1.3))*lisse(d2,.080,.09)*lisse(d2,.135,.11)*lisse(y,2.56,2.50)*av  # la patte d'oie, les cernes
    r[q]+=.0042*np.sin(x*170+bruit(p,1.4)*.6)*np.exp(-((y-2.610)/.032)**2)*lisse(x,.050,.03)*av
    r[q]+=.0040*lisse(crete(p,1.3,dec=3),.84,.97)*lisse(y,2.60,2.72)
    tir=lisse(y,2.34,2.22)*av*lisse(x,.085,.12);r[q]+=.0036*np.sin(np.arctan2(p[:,0],-(p[:,2]+.02))*26+1.6*bruit(p,1.2,2,(1,.22,1)))*tir
    r[q]*=lisse(d2,.062,.085)
    q=m==I['gueule'];p=P[q];r[q]=.005*np.sin(p[:,1]*62+bruit(p,1.5)*.8)*lisse(p[:,2],-.30,-.22)+.003*bruit(p,3,2);return r
# --- le torse : pectoraux, abdominaux, dorsaux, trapèzes. Puissant, sec, les côtes à peine devinées
torse=[(p_,loft((0,.36,0),(0,1.84,0),[(0,.400,.245,.26,0,0),(.16,.395,.245,.26,0,.01),(.34,.445,.270,.29,0,.01),(.55,.560,.325,.34,0,0),(.74,.640,.345,.38,0,-.04),(.89,.540,.255,.36,0,-.05),(1,.27,.18,.27,0,-.03)],ex=2.2,bouts=.12),0),
 (p_,paire(ell((.250,1.400,-.285),(.265,.175,.105),rot(10,-18,12))),.055),(p_,paire(ell((.46,1.47,-.17),(.18,.14,.12),rot(0,-30,20))),.08),  # pectoraux
 *[(p_,paire(ell((.092,1.085-.158*k,-.262+.022*k),(.080,.070,.050),rot(-4,-8,0))),.030) for k in range(4)],  # abdominaux
 (p_,paire(cap((.335,.98,-.165),(.255,.46,-.145),.085,.060)),.09),  # obliques
 *[(p_,paire(cap((.485-.025*k,1.16-.105*k,-.155),(.385-.02*k,1.07-.105*k,-.235),.034,.022)),.035) for k in range(4)],  # dentelés
 (p_,paire(chaine([(.60,1.42,.10),(.545,1.05,.12),(.38,.62,.14)],[.15,.145,.075])),.12),  # grand dorsal
 (p_,paire(cap((.10,1.90,.12),(.66,1.70,.06),.10,.105)),.12),(p_,paire(cap((.055,1.655,-.225),(.62,1.775,-.085),.036,.040)),.045),  # trapèzes, clavicules
 (p_,paire(ell((.345,1.40,.315),(.21,.27,.065),rot(6,-14,14))),.14),(p_,paire(cap((.105,1.52,.36),(.095,.50,.235),.070,.060)),.07),(p_,paire(ell((.70,1.690,.02),(.185,.165,.185))),.12),
 ('-',cap((0,1.50,-.40),(0,.62,-.345),.012,.012),.050),('-',cap((0,1.60,.475),(0,.50,.36),.014,.014),.07),('-',ell((0,.755,-.262),(.016,.022,.03)),.014)]
def rc(P,m):
    x=abs(P[:,0]);y=P[:,1];z=P[:,2];av=lisse(z,.05,-.10);fl=lisse(x,.28,.42)*lisse(y,.70,.82)*lisse(y,1.32,1.18);f=(y+np.where(z<0,.55*x*x+.10*x,-.30*x))/.128
    r=.0065*np.cos(2*np.pi*f)*fl;r+=.0050*np.sin(np.arctan2(y-1.42,x-.62)*46+bruit(P,1.2))*np.exp(-(((x-.28)/.17)**2+((y-1.40)/.12)**2))*av  # les fibres du pectoral
    r+=(1-av)*lisse(x,.05,.015)*.0055*np.cos(y*2*np.pi/.112+.6*bruit(P,1));ve=lisse(crete(P,1.0,(1,.6,1),7),.86,.97);return r+.0036*ve+.0016*bruit(P,5,2)+.0035*bruit(P,1.5,2)
bas=[(p_,loft((0,.60,0),(0,-.28,0),[(0,.395,.240,.26,0,.01),(.35,.415,.250,.28),(.6,.445,.265,.31),(.85,.415,.250,.29),(1,.25,.18,.21)],ex=2.2,bouts=.08),0),(p_,paire(cap((.12,.10,-.235),(.385,.42,-.130),.030,.042)),.09),(p_,paire(ell((.185,.02,.205),(.18,.20,.13))),.07)]
def ml(P,m):m=m.copy();m[(P[:,1]<.10+.44*abs(P[:,0])+.02*bruit(P,1.5))]=I['linge'];return m
def rb(P,m):r=.0016*bruit(P,5,2)+.0035*bruit(P,1.6,2);q=m==I['linge'];r[q]+=.018+.026*(crete(P[q],1.0,(1.3,.7,1.3))**2-.4);return r
# --- les bras : très longs, deltoïde, biceps, triceps, avant-bras
EP,CO,PO=V3(.78,1.68,.02),V3(1.05,.32,.10),V3(1.22,-1.28,-.06)
B_=lambda t,x=0,y=0,z=0:tuple(le(EP,CO,t)+V3(x,y,z));A_=lambda t,x=0,y=0,z=0:tuple(le(CO,PO,t)+V3(x,y,z))
veines=lambda P,a=.0045,d=7:a*lisse(crete(P,1.05,(1.2,.30,1.2),d),.86,.97)
fibre=lambda P,a=.004:a*bruit(P,2.6,2,(1.4,.12,1.4))+.0014*bruit(P,5,2)
haut=[(p_,loft(EP+[-.03,.08,0],CO,[(-.03,.14,.15,.16),(.12,.165,.170,.175),(.4,.120,.130,.130),(.75,.105,.112,.112),(1.05,.092,.095,.10)],bouts=.08),0),
 (p_,chaine([B_(-.02,.05),B_(.14,.075),B_(.33,.045)],[.150,.140,.055]),.07),(p_,chaine([B_(.26,-.01,0,-.075),B_(.50,.0,0,-.095),B_(.80,-.005,0,-.055)],[.062,.094,.045]),.05),(p_,chaine([B_(.20,.01,0,.085),B_(.44,.035,0,.095),B_(.78,.02,0,.055)],[.070,.090,.042]),.05),(p_,chaine([B_(.74,.05,0,-.01),B_(.98,.055,0,.0)],[.040,.050]),.05)]
avant=[(p_,loft(CO,PO,[(-.05,.092,.092,.10),(.05,.104,.104,.112),(.22,.112,.112,.112),(.55,.084,.090,.088),(.85,.064,.078,.074),(1.04,.066,.088,.084)],bouts=.05),0),
 (p_,ell(CO+[.012,.010,.092],(.052,.070,.052)),.045),(p_,ell(CO+[-.082,.0,.01],(.036,.055,.05)),.045),(p_,ell(CO+[.088,.01,.0],(.036,.055,.05)),.045),  # l'olécrane et les deux bosses du coude
 (p_,chaine([A_(-.03,.05,0,-.04),A_(.16,.058,0,-.052),A_(.45,.030,0,-.040)],[.055,.078,.032]),.045),(p_,chaine([A_(.04,-.055,0,-.01),A_(.22,-.055,0,-.012),A_(.50,-.030,0,0)],[.055,.070,.030]),.045),(p_,chaine([A_(.06,.02,0,.055),A_(.28,.022,0,.060),A_(.60,.012,0,.045)],[.045,.055,.026]),.04),
 (p_,ell(PO+[.045,.060,.045],(.034,.050,.040)),.035),(p_,ell(PO+[.0,.045,-.075],(.036,.045,.036)),.035),(p_,cap(A_(.62,-.045,0,-.012),A_(1.0,-.040,0,-.012),.016,.014),.022),(p_,cap(A_(.62,-.040,0,.022),A_(1.0,-.036,0,.020),.014,.012),.022)]
pli=lambda P,y,l=.10:.0050*np.sin((P[:,1]-y)*115+1.8*bruit(P,1.6,2))*np.exp(-((P[:,1]-y)/l)**2)
# --- la main : paume, thénar, quatre doigts à trois phalanges et un pouce, longueurs humaines, puis des ongles
def main5(W,L=1.22):
    W=V3(*W);S=[(p_,loft(W+[0,.07,0],W+[0,-.40*L,0],[(0,.060,.082,.078),(.22,.062,.095,.092),(.55,.060,.150,.150),(.85,.054,.165,.165),(1,.044,.155,.155)],ex=2.6,bouts=.05),0),
     (p_,ell(W+[-.040,-.20*L,-.100],(.052,.135*L,.060),rot(-24,0,0)),.05),(p_,ell(W+[-.036,-.24*L,.092],(.042,.130*L,.050)),.045)];N=[]
    for i,(z,l,e) in enumerate(((-.118,.300,-.10),(-.040,.335,-.03),(.038,.315,.04),(.110,.255,.13))):
        p=W+V3(.012,-(.385,.405,.392,.362)[i]*L,z);a=np.radians(7);r=(.0370,.0385,.0365,.0325)[i]
        S.append((p_,cap(W+V3(.030,-.10*L,z*.55),p+V3(.018,0,0),.018,.026),.030))  # le tendon, sur le dos
        for j,(part,plie) in enumerate(((.46,14),(.31,22),(.23,14))):
            a+=np.radians(plie);d=V3(-np.sin(a),-np.cos(a),e);d/=np.linalg.norm(d);q=p+d*l*L*part;k=r*(1,.90,.80)[j];S+=[(p_,ell(p+V3(.004,0,0),(k*1.10,)*3),.014),(p_,cap(p,q,k*.97,k*.84),.014)]
            if j<2:S.append((p_,ell(p+d*l*L*part*.45+V3(-.012,0,0),(k*.72,l*L*part*.36,k*.80)),.016))  # la pulpe
            p=q
        S.append((p_,ell(p,(k*.86,k*1.0,k*.86)),.012));dos=V3(np.cos(a),-np.sin(a),0);N.append(('ongle',chaine([p-d*.030+dos*k*.62,p+d*.030+dos*k*.58,p+d*.082+dos*k*.12],[.020,.0185,.006]),.004))
    p=W+V3(-.030,-.10*L,-.105);D=(V3(-.30,-.66,-.68),V3(-.36,-.86,-.36),V3(-.46,-.86,-.16));ls=(.215,.165,.130)
    for j,d in enumerate(D):
        d=d/np.linalg.norm(d);q=p+d*ls[j]*L;k=(.052,.044,.040)[j];S+=[(p_,cap(p,q,k,k*.88),.035 if j==0 else .014),(p_,ell(q,(k*.98,)*3),.014)];p=q
    N.append(('ongle',chaine([p-d*.022+V3(.030,.012,-.012),p+d*.036+V3(.026,.012,-.012),p+d*.080],[.023,.020,.006]),.004));return S,N
D,G=main5(PO);mains_=D+G
def rm(P,m):
    y=P[:,1]-PO[1];return .0013*bruit(P,6,2)+(m==I[p_])*(.0045*lisse(crete(P,1.4,(1.3,.35,1.3),5),.84,.97)*lisse(y,-.55,-.40)*(P[:,0]>PO[0])+.0028*np.sin(y*170+bruit(P,2))*lisse(y,-.46,-.56)*lisse(bruit(P,1.6),-.2,.8))
# --- les jambes
hj,ge,cv=V3(.27,.10,.0),V3(.42,-1.50,-.05),V3(.50,-3.20,.06);C_=lambda t,x=0,y=0,z=0:tuple(le(hj,ge,t)+V3(x,y,z));M_=lambda t,x=0,y=0,z=0:tuple(le(ge,cv,t)+V3(x,y,z))
cuisse=[(p_,loft(hj,ge,[(-.06,.205,.215,.235),(.1,.240,.240,.255),(.45,.195,.205,.200),(.82,.135,.140,.140),(1.04,.115,.115,.115)],bouts=.08),0),
 (p_,chaine([C_(.14,.02,0,-.095),C_(.46,.02,0,-.115),C_(.82,.01,0,-.055)],[.085,.098,.045]),.06),(p_,chaine([C_(.18,.11,0,-.02),C_(.50,.095,0,-.03),C_(.84,.055,0,-.03)],[.085,.090,.045]),.06),(p_,ell(C_(.80,-.075,0,-.050),(.060,.150,.065)),.05),(p_,chaine([C_(.15,0,0,.11),C_(.45,.01,0,.105),C_(.88,.0,0,.055)],[.095,.095,.045]),.06)]
mollet=[(p_,loft(ge,cv,[(-.05,.112,.112,.112),(.10,.106,.108,.112),(.30,.122,.110,.145,0,-.01),(.65,.086,.090,.093),(.95,.072,.080,.085),(1.03,.078,.088,.092)],bouts=.05),0),
 (p_,ell(ge+[0,.02,-.088],(.064,.080,.045)),.035),(p_,ell(ge+[0,-.13,-.085],(.042,.050,.030)),.035),(p_,chaine([M_(.05,-.045,0,.06),M_(.24,-.052,0,.080),M_(.44,-.02,0,.045)],[.055,.082,.030]),.05),(p_,chaine([M_(.05,.050,0,.055),M_(.21,.056,0,.072),M_(.38,.02,0,.045)],[.055,.076,.030]),.05),(p_,cap(M_(.12,-.018,0,-.088),M_(.85,-.012,0,-.058),.022,.020),.045),
 (p_,cap(M_(.62,0,0,.080),M_(1.0,0,0,.092),.022,.026),.03),(p_,ell(cv+[.066,.03,.02],(.036,.045,.042)),.03),(p_,ell(cv+[-.064,.045,.01],(.036,.045,.042)),.03)]
pied=[(p_,loft((.50,-3.36,.22),(.56,-3.50,-.50),[(0,.10,.12,.14),(.18,.115,.22,.14),(.4,.105,.20,.12),(.75,.15,.10,.09),(1,.15,.05,.07)],front=(0,1,0),bouts=.05),0),(p_,cap((.50,-3.05,.06),(.50,-3.35,.05),.086,.10),.06),(p_,ell((.58,-3.2,.05),(.04,.05,.05)),.04)]
for i,(x,l,r_) in enumerate(((.43,.20,.052),(.50,.18,.042),(.565,.165,.039),(.625,.14,.036),(.68,.11,.034))):
    a=(x+.01,-3.53,-.42);b=(x+(x-.53)*.2,-3.51,-.44-l*.55);c=(x+(x-.53)*.28,-3.565,-.44-l);pied+=[(p_,cap(a,b,r_,r_),.03),(p_,cap(b,c,r_,r_*.9),.015),('ongle',ell((c[0],c[1]+r_*.55,c[2]-r_*.35),(r_*.62,r_*.3,r_*.62)),0)]
pied.append(('-',boite((.5,-3.94,-.2),(.6,.31,1.2),.0),.01))
fm=lambda ys:(lambda P,m:fibre(P)+veines(P)+sum(pli(P,y) for y in ys))
PIECES=[Piece('Head',tete,7600,.0115,rt,mo(0.)),Piece('Mi',mi,7600,.0115,rt,mo(.42)),Piece('Cri',crie,8200,.0115,rt,mo(1.)),Piece('UpperTorso',torse,3600,.024,rc),Piece('LowerTorso',bas,900,.024,rb,ml),Piece('RightUpperArm',haut,900,.019,fm((.40,)),miroir='LeftUpperArm'),Piece('RightLowerArm',avant,1100,.016,fm((-1.16,)),miroir='LeftLowerArm'),
 Piece('RightHand',mains_,2300,.0100,rm,miroir='LeftHand',marge=.05),Piece('RightUpperLeg',cuisse,800,.021,fm(()),miroir='LeftUpperLeg'),Piece('RightLowerLeg',mollet,900,.018,fm(()),miroir='LeftLowerLeg'),Piece('RightFoot',pied,800,.016,lambda P,m:.0018*bruit(P,5,2)+veines(P,.004),miroir='LeftFoot')]
FIN={'Head':1.55,'Mi':1.3,'Cri':1.55,'UpperTorso':1.2,'RightHand':1.1,'RightFoot':.7}
JOINTS={'taille':[0,.50,0],'cou':[0,1.90,.05]}
for n,p in(('epaule',(.76,1.68,.02)),('coude',(1.05,.32,.10)),('poignet',(1.22,-1.28,-.06)),('hanche',(.27,.08,0)),('genou',(.42,-1.50,-.04)),('cheville',(.50,-3.20,.06))):JOINTS[n+'D'],JOINTS[n+'G']=list(p),[-p[0],p[1],p[2]]
def peindre(mat,P,N,cour,occ,nom,sk):
    n=len(P);b1,b2=bruit(P,.8,3),bruit(P,4,2);o=(.40+.60*occ)*1.08;us=lisse(cour,.15,1.0);cr=lisse(-cour,.25,1.1);rug=np.full(n,.50,'f4');met=np.zeros(n,'f4');un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0)
    if mat==p_:
        c1=un(rv(150,141,127))*(1+.030*b1+.012*b2)[:,None]
        c1=melange(c1,un(rv(150,116,108)),lisse(bruit(P,.9,3,dec=9),.1,1.9)*.30);c1=melange(c1,un(rv(116,122,126)),lisse(bruit(P,1.2,3,dec=2),.2,2.2)*.22);c1=melange(c1,un(rv(140,130,98)),lisse(bruit(P,1.0,3,dec=12),.7,2.)*.18)  # rosé, bleuté, cireux : à peine
        v=lisse(crete(P,1.05,(1.2,.30,1.2),7),.82,.97);c1=melange(c1,un(rv(84,92,120)),v*.36);v=lisse(crete(P,2.1,(1,.6,1),3),.88,.98);c1=melange(c1,un(rv(128,96,120)),v*.26)
        c1=melange(c1,un(rv(176,164,148)),us*.30);c1=melange(c1,un(rv(112,82,78)),cr*.45);rug-=.10*lisse(bruit(P,1.2,2,dec=4),.0,1.6)
        if nom in('RightHand','RightLowerArm'):  # du sang séché, du bout des doigts au poignet ; la peau reste lisible dessous
            y=P[:,1]+.30*bruit(P,1.3,3,(1.6,.35,1.6),14);s1=lisse(y,-.95,-1.75);c1=melange(c1,un(rv(92,26,24)),s1*.72);c1=melange(c1,un(rv(38,14,14)),lisse(y,-1.45,-2.0)*.66);rug-=.10*s1
        if nom in forge.TETES:
            o_=dict(Head=0.,Mi=.42,Cri=1.)[nom];av=(P[:,2]<-.12);db=bouche(o_)(P)+.2*lisse(abs(P[:,0]),.108,.124);c1=melange(c1,un(rv(150,78,74)),lisse(db,.040,.010)*av*.70);c1=melange(c1,un(rv(96,24,24)),lisse(db,.016,.003)*av*.80);rug-=.18*lisse(db,.04,.01)*av
            d2=((np.stack([abs(P[:,0]),P[:,1],P[:,2]],1)-OEC)**2).sum(1);c1=melange(c1,un(rv(142,62,62)),np.exp(-d2/.0125)*.62);c1=melange(c1,un(rv(58,18,22)),np.exp(-d2/.0058)*.85)
            dn=((np.stack([abs(P[:,0]),P[:,1],P[:,2]],1)-V3(.022,2.392,-.36))**2).sum(1);c1=melange(c1,un(rv(150,96,90)),np.exp(-dn/.0035)*.45)
            sg=lisse(bruit(P,1.6,2,(1.6,.30,1.6),5),.3,1.1)*lisse(P[:,1],BAS(o_)+.01,BAS(o_)-.10)*av;c1=melange(c1,un(rv(96,20,20)),sg*.34);c1=melange(c1,un(rv(120,36,34)),lisse(bruit(P,2.2,2,(2.2,.25,2),9),.7,1.4)*lisse(P[:,1],2.52,2.40)*lisse(abs(abs(P[:,0])-.12),.06,.02)*av*.5)
    elif mat in('gueule','langue'):c1=(melange(un(rv(118,34,34)),un(rv(12,3,4)),lisse(P[:,2],-.27,-.06)) if mat=='gueule' else un(rv(142,62,60)))*(1+.16*b2)[:,None];rug[:]=.28
    elif mat=='dent':c1=un(rv(210,194,158))*(1+.07*b2)[:,None];c1=melange(c1,un(rv(126,82,54)),np.clip(cr*.8+.25*lisse(b1,.2,1.4),0,1)*.7);rug[:]=.3;o=o*.55+.45
    elif mat=='orbite':c1=un(rv(30,10,12));rug[:]=.3
    elif mat=='ongle':c1=un(rv(96,74,62))*(1+.1*b2)[:,None];c1=melange(c1,un(rv(40,16,14)),lisse(bruit(P,3,2),-.2,.8)*.6);rug[:]=.35
    else:c1=un(rv(104,92,82))*(1+.14*b1+.1*b2)[:,None];c1=melange(c1,un(rv(58,40,34)),np.clip(lisse(b1,.2,1.5)*.6+cr*.6,0,1));rug[:]=.95
    return fin(c1,o),np.clip(rug,.2,1),met
