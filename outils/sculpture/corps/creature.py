# SCP-096, sculpté par nos soins d'après sa description (« SCP-096 » de Dr Dan, SCP Foundation, CC BY-SA 3.0). Ce modèle est sous la même licence (CREDITS.md). Aucun modèle d'un autre jeu.
from forge import *
import forge,math
MATS=forge.MATS;I=MATS
for m in('peau','gueule','dent','orbite','ongle','linge','langue'):MATS.setdefault(m,len(MATS))
forge.GRAIN=.22;COUL=(.86,.93,1);RAY=.034;MOUCHETIS=.018;p_='peau'
def paire(f):
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
le=lambda a,b,t:V3(*a)*(1-t)+V3(*b)*t
# --- la tête : un crâne d'homme, nu ; la mâchoire se décroche et la peau suit
# --- la tête : un crâne étiré vers le haut, presque plus de nez, et une gueule qui descend jusqu'au bas du visage. Cinq fois la même, de plus en plus ouverte : le jeu les enchaîne (UI.vivant)
OEC=V3(.108,2.812,-.238);NC=V3(.24,.02,-1);NC/=np.linalg.norm(NC);LC=V3(-1,.16,0);LC=LC-NC*(LC@NC);LC/=np.linalg.norm(LC);RC_=np.stack([LC,np.cross(NC,LC),NC],1).astype('f4')
OEI=OEC-NC*.012;YEUX=[[float(x) for x in OEI],[-float(OEI[0]),float(OEI[1]),float(OEI[2])]]
OUV=dict(Head=0.,Quart=.25,Mi=.5,Trois=.75,Cri=1.);forge.TETES=tuple(OUV)
HAUT=lambda o:2.592+.012*o;BAS=lambda o:2.318-.455*o;MENT=lambda o:2.178-.425*o  # haut de la gueule, bas, menton
LAR=lambda o:.060+.056*o;ZF=lambda y,o:-.262+.055*o*lisse(np.asarray(y,'f4'),2.4,1.9)  # demi-largeur ; le plan du visage recule quand la mâchoire tombe
def bouche(o):  # une goutte : étroite sous le nez, plus large vers le bas
    a,b,w=HAUT(o),BAS(o),LAR(o);h=a-b
    def f(P):
        t=np.clip((a-P[:,1])/h,0,1);l=w*(.60+.48*t);q=(P[:,1]-(a+b)/2)/(h/2);r=np.sqrt((P[:,0]/l)**2+q*q);g=np.sqrt((P[:,0]/(l*l))**2+(q/(h/2))**2)+1e-5;return np.where(r<.05,-w,(r-1)*r/g)
    f.b=(V3(-w*1.2,b-.05,-.6),V3(w*1.2,a+.05,.1));return f
def visage(o):
    B=bouche(o);a,b=HAUT(o),BAS(o);mt=MENT(o);yb=(a+b)/2;hb=(a-b)/2;w=LAR(o);zm=-.236+.050*o;zb=lambda y:float(ZF(y,o));trou=lambda P:np.maximum(B(P),P[:,2]+.050-.03*o)
    trou.b=B.b
    t=[(p_,ell((0,3.020,.045),(.222,.262,.292)),0),(p_,ell((0,3.030,-.110),(.176,.215,.150)),.14),
     (p_,loft((0,2.90,-.045),(0,mt+.015,-.095+.025*o),[(0,.196,.195,.17),(.22,.184,.182,.15),(.45,.150,.168,.10),(.70,.122+.012*o,.155,.07),(.90,.092+.012*o,.140,.055),(1,.060,.105,.045)],ex=2.25,bouts=.07),.12),
     # l'os sous la peau : arcades, tempes creuses, pommettes, joues vides, branche de la mâchoire
     (p_,paire(chaine([(.024,2.872,-.262),(.110,2.905,-.250),(.186,2.850,-.165)],[.030,.034,.028])),.060),('-',paire(ell((.232,2.900,-.110),(.042,.100,.085))),.09),
     (p_,paire(chaine([(.085,2.712,-.252),(.152,2.715,-.200),(.188,2.760,-.080)],[.022,.030,.024])),.050),('-',paire(ell((.176,2.560-.10*o,-.165),(.050,.110+.09*o,.085),rot(0,20,-7))),.085),
     (p_,paire(chaine([(.168,2.66,.015),(.158,2.46-.16*o,-.005),(.098+.02*o,(2.32+mt)/2-.10*o,-.100),(.030,mt+.028,zm+.026)],[.028,.036,.031,.030])),.060),(p_,ell((0,mt+.024,zm+.018),(.052,.038,.040)),.05),
     (p_,paire(chaine([(.182,2.735,-.070),(.158,2.56-.05*o,-.050),(.140,2.42-.20*o,-.035)],[.016,.021,.018])),.040),  # le masséter, une corde
     # le nez : une arête d'os, deux fentes
     (p_,cap((0,2.800,-.262),(0,2.690,-.292),.021,.020),.050),(p_,ell((0,2.672,-.290),(.027,.024,.022)),.026),('-',paire(ell((.0145,2.655,-.304),(.0068,.019,.020),rot(14,0,-16))),.007),
     # l'orbite : large, creusée sous l'arcade ; des paupières lourdes, la poche dessous
     ('-',paire(ell(OEC+NC*.030,(.094,.078,.080),RC_)),.050),('orbite',paire(ell(OEC-NC*.048,(.080,.068,.05),RC_)),0),
     (p_,paire(ell(OEC-NC*.016,(.080,.066,.056),RC_)),.024),('-',paire(ell(OEC+NC*.046+LC*.004,(.062,.0300,.090),RC_)),.014),('orbite',paire(ell(OEC-NC*.062,(.060,.050,.046),RC_)),0),
     (p_,paire(chaine([OEC+LC*.070+RC_[:,1]*.002-NC*.006,OEC+RC_[:,1]*.044+NC*.024,OEC-LC*.078+RC_[:,1]*.004-NC*.012],[.012,.022,.015])),.030),  # la paupière du haut
     (p_,paire(chaine([OEC+LC*.066-RC_[:,1]*.022-NC*.010,OEC-RC_[:,1]*.052+NC*.004,OEC-LC*.066-RC_[:,1]*.024-NC*.014],[.009,.013,.009])),.026),
     (p_,paire(chaine([OEC+LC*.060-RC_[:,1]*.056-NC*.004,OEC-RC_[:,1]*.094+NC*.000,OEC-LC*.070-RC_[:,1]*.060-NC*.022],[.006,.009,.006])),.030),
     # la gueule : pas de lèvres, un bord de peau tendue, et le trou
     (p_,ell((0,yb+.01,zb(yb)+.080),(w+.050,hb+.075,.092)),.110),('-',trou,.022)]
    n0=len(t);t.append(('gueule',lambda P:np.maximum(B(P)-.012,abs(P[:,2]+.020-.03*o)-.022),.0));t[-1][1].b=(V3(-w,b,-.1),V3(w,a,.06))
    # la mâchoire et le palais : la gencive suit le bord, chaque dent plantée dedans
    n=4
    for h,y,s in((1,a-.006,-1),(0,b+.004,1)):
        L=(.56 if h else .90)*w;Z=zb(y)+(.050 if h else .036);pt=lambda u,d=0.:V3(L*math.sin(u)*.94,y+s*(.030*(1-math.cos(u))*(1.5 if h else 1)+d),Z+(1-math.cos(u))*.075)
        t.append(('langue',chaine([pt(u) for u in np.linspace(-1.25,1.25,7)],[.0165]*7),.006))
        for k in range(-n,n+1):
            u=k*.33;q=abs(k);l=(.030,.028,.025,.032,.022)[q]*(1.+.16*((k*37)%5-2)/2)*(1 if h else .85);r=(.0112,.0108,.0104,.0106,.0100)[q];A=pt(u,.002);E=pt(u,.010+l)+V3(0,0,.002)
            t.append(('dent',cap(A,E,r,r*.62),.002))
    t.append(('langue',chaine([(0,b+.030,-.075+.02*o),(.004,b+.050+.05*o,-.115+.02*o),(.008,b+.034+.06*o,-.175+.03*o)],[.034+.012*o,.032+.012*o,.018+.006*o]),.02))
    if o>.4:
        for x,r in((.030,.0034),(-.046,.0028)):t.append(('langue',chaine([(x*.8,a-.035,-.225),(x*1.2,yb,-.205+.02*o),(x*1.1,b+.035,-.205+.04*o)],[r*2.2,r,r*2.2]),.006))  # des fils de salive
    return t+[(p_,paire(coupe(ell((.222,2.770,.045),(.024,.066,.044),rot(8,18,-6)),lambda P:.204-P[:,0])),.018),('-',paire(ell((.242,2.775,.030),(.012,.036,.020))),.011),
     # le cou : long, maigre, la trachée et deux cordes
     (p_,loft((0,2.86,.115),(0,1.80,.085),[(0,.135,.10,.17),(.30,.112,.105,.150),(.62,.112,.108,.135),(.86,.122,.118,.148),(1,.165,.135,.17)],bouts=.08),.09),(p_,paire(chaine([(.150,2.66,.055),(.098,2.28,-.012),(.045,1.90,-.030)],[.024,.025,.020])),.045),
     (p_,chaine([(0,2.36,-.020),(0,2.14,-.040),(0,1.90,-.030)],[.030,.033,.026]),.060),(p_,paire(cap((.080,2.60,.180),(.20,1.88,.120),.042,.048)),.08)]
def mo(o):
    B=bouche(o)
    def f(P,m):m=m.copy();m[(m==I[p_])&(B(P)<.0050)&(P[:,2]>ZF(P[:,1],o)-.012)&(P[:,2]<.03)]=I['gueule'];return m
    return f
def rt_(o):
    B=bouche(o);yb=(HAUT(o)+BAS(o))/2;hb=(HAUT(o)-BAS(o))/2;w=LAR(o)
    def rt(P,m):
        r=np.zeros(len(P),'f4');q=m==I[p_];p=P[q];x=abs(p[:,0]);y=p[:,1];av=lisse(p[:,2],-.04,-.16);d2=((np.stack([x,y,p[:,2]],1)-OEC)**2).sum(1)**.5
        r[q]=.0022*bruit(p,1.5,2)+.0015*np.sin(y*84-30*x*x+bruit(p,.7)*1.4)*lisse(y,2.93,2.98)*lisse(y,3.14,3.05)*av  # le front
        r[q]+=.0036*np.sin(d2*150+1.0*bruit(p,1.1))*lisse(d2,.086,.096)*lisse(d2,.150,.120)*lisse(y,2.80,2.75)*av  # les cernes, plissés
        r[q]+=.0030*np.sin((y-2.76)*190+x*60+bruit(p,1.2))*lisse(x,.17,.185)*lisse(d2,.115,.10)  # la patte d'oie
        # la peau tirée autour de la gueule : des plis qui rayonnent, longs sur les joues
        an=np.arctan2(p[:,0]/w,(y-yb)/hb);db=B(p);r[q]+=(.0034+.0018*o)*np.sin(an*30+1.6*bruit(p,.9,1,(1,.4,1)))*lisse(db,.000,.030)*lisse(db,.120,.045)*(.35+.65*lisse(bruit(p,1.1,1,dec=6),-.6,.9))*av*.75
        r[q]+=.0030*lisse(crete(p,1.0,(1.2,.45,1),3),.86,.97)*lisse(d2,.10,.13)
        cou=lisse(p[:,2],-.10,-.02)*lisse(y,2.40,2.25);r[q]+=cou*.0016*np.sin(y*70+2.2*bruit(p,.9));r[q]*=lisse(d2,.060,.085)
        q=m==I['gueule'];p=P[q];r[q]=.0022*np.sin(p[:,1]*46+bruit(p,.8)*1.6)*lisse(p[:,2],-.24,-.17);return r
    return rt
# --- le torse : décharné. Des côtes sous la peau, un ventre creux, des clavicules, l'omoplate et l'échine
torse=[(p_,loft((0,.42,0),(0,1.94,0),[(0,.232,.150,.165,0,0),(.14,.205,.122,.150,0,0),(.30,.236,.142,.175,0,0),(.46,.318,.218,.225,0,0),(.66,.362,.246,.262,0,-.01),(.82,.352,.200,.262,0,-.03),(.93,.260,.142,.215,0,-.03),(1,.150,.115,.17,0,0)],ex=2.15,bouts=.10),0),
 (p_,paire(ell((.175,1.500,-.180),(.165,.120,.060),rot(8,-20,10))),.080),  # il reste une ombre de pectoral
 (p_,paire(chaine([(.045,1.735,-.170),(.230,1.775,-.150),(.420,1.790,-.050),(.540,1.780,.015)],[.020,.018,.020,.028])),.055),('-',paire(ell((.235,1.850,-.105),(.110,.040,.055),rot(0,-18,4))),.05),  # la clavicule, et le creux derrière
 (p_,paire(cap((.07,1.92,.10),(.500,1.740,.050),.055,.062)),.10),(p_,paire(ell((.545,1.725,.02),(.098,.098,.105))),.085),
 (p_,paire(ell((.235,1.430,.232),(.122,.205,.038),rot(5,-20,12))),.050),(p_,paire(chaine([(.130,1.590,.262),(.330,1.660,.205),(.500,1.735,.090)],[.017,.021,.022])),.035),  # l'omoplate et son épine
 (p_,paire(cap((.062,1.55,.262),(.058,.55,.165),.030,.030)),.05),('-',cap((0,1.62,-.262),(0,1.12,-.268),.010,.012),.050),
 ('-',ell((0,.905,-.225),(.165,.215,.062)),.10),(p_,paire(chaine([(.030,1.115,-.226),(.140,1.010,-.200),(.215,.900,-.095)],[.010,.012,.006])),.065),('-',ell((0,.700,-.128),(.012,.018,.025)),.012)]  # le ventre rentré sous l'arc des côtes
def rc(P,m):
    x=abs(P[:,0]);y=P[:,1];z=P[:,2];av=lisse(z,.02,-.10);arc=1.085-.95*np.clip(x-.05,0,1);zone=lisse(y,arc-.01,arc+.05)*lisse(y,1.70,1.58)
    f=(y+np.where(z<0,.42*x*x+.06*x,-.34*x))/.112;r=np.cos(2*np.pi*f);r=np.sign(r)*abs(r)**.8*(.0078*av*lisse(x,.035,.09)*(1-.55*np.exp(-(((x-.18)/.12)**2+((y-1.50)/.09)**2)))+.0080*(1-av)*lisse(x,.10,.17)*(1-.6*np.exp(-(((x-.235)/.12)**2+((y-1.43)/.18)**2))))*zone
    r+=.0085*np.maximum(np.cos(y*2*np.pi/.098),-.3)*lisse(x,.050,.010)*lisse(z,.05,.12);r+=.0022*bruit(P,1.5,2)
    r+=.0026*np.sin(y*78+1.4*bruit(P,.9))*np.exp(-((y-.66)/.07)**2)*av;return r+.0028*lisse(crete(P,.9,(1,.6,1),7),.87,.97)
bas=[(p_,loft((0,.62,0),(0,-.16,0),[(0,.196,.118,.143),(.12,.205,.124,.150),(.34,.256,.150,.178),(.58,.300,.170,.205),(.84,.285,.165,.20),(1,.17,.12,.15)],ex=2.2,bouts=.07),0),(p_,paire(chaine([(.105,.225,-.140),(.205,.345,-.110),(.258,.385,.005),(.195,.400,.105)],[.018,.024,.028,.020])),.07),(p_,paire(ell((.135,.10,.140),(.125,.150,.085))),.07),(p_,paire(cap((.062,.56,.155),(.05,.24,.180),.022,.026)),.04)]
def ml(P,m):m=m.copy();m[(P[:,1]<.155+.42*abs(P[:,0])+.018*bruit(P,1.5))]=I['linge'];return m
def rb(P,m):r=.0024*bruit(P,1.5,2);q=m==I['linge'];r[q]+=.014+.018*(crete(P[q],1.0,(1.3,.7,1.3))**2-.4);return r
# --- les bras : démesurés, l'os et la corde ; le poignet arrive au genou
EP,CO,PO=V3(.565,1.730,.02),V3(.790,.290,.10),V3(.915,-1.250,-.04)
B_=lambda t,x=0,y=0,z=0:tuple(le(EP,CO,t)+V3(x,y,z));A_=lambda t,x=0,y=0,z=0:tuple(le(CO,PO,t)+V3(x,y,z))
veines=lambda P,a=.0034,d=7:a*lisse(crete(P,1.0,(1.2,.30,1.2),d),.87,.97)
fibre=lambda P,a=.0022:a*bruit(P,1.8,2,(1.4,.14,1.4))
haut=[(p_,loft(EP+[-.02,.05,0],CO,[(-.03,.088,.092,.095),(.10,.100,.104,.106),(.35,.074,.080,.078),(.72,.058,.064,.062),(1.05,.052,.056,.058)],bouts=.06),0),
 (p_,chaine([B_(-.01,.030),B_(.12,.034),B_(.30,.018)],[.082,.072,.034]),.05),(p_,chaine([B_(.30,0,0,-.038),B_(.52,0,0,-.046),B_(.80,0,0,-.024)],[.036,.050,.026]),.04),(p_,chaine([B_(.22,.004,0,.036),B_(.46,.012,0,.044),B_(.80,.006,0,.026)],[.040,.046,.026]),.04)]
avant=[(p_,loft(CO,PO,[(-.05,.052,.054,.058),(.06,.058,.060,.062),(.20,.064,.066,.064),(.50,.047,.052,.049),(.85,.038,.049,.044),(1.04,.040,.054,.050)],bouts=.035),0),
 (p_,ell(CO+[.006,.012,.066],(.036,.054,.038)),.026),(p_,ell(CO+[-.054,.0,.008],(.026,.038,.034)),.026),(p_,ell(CO+[.058,.006,.0],(.026,.038,.034)),.026),  # le coude : une pointe et deux bosses
 (p_,chaine([A_(.0,.026,0,-.022),A_(.16,.030,0,-.028),A_(.42,.014,0,-.020)],[.032,.042,.020]),.03),(p_,chaine([A_(.04,-.028,0,-.006),A_(.20,-.028,0,-.008),A_(.46,-.014,0,0)],[.032,.038,.018]),.03),(p_,cap(A_(.10,.010,0,.044),A_(.97,.018,0,.030),.016,.017),.028),  # le cubitus, à fleur de peau
 (p_,ell(PO+[.032,.050,.028],(.022,.036,.026)),.022),(p_,ell(PO+[.0,.040,-.050],(.024,.034,.024)),.022),(p_,cap(A_(.60,-.030,0,-.010),A_(1.0,-.028,0,-.012),.009,.009),.014),(p_,cap(A_(.60,-.027,0,.012),A_(1.0,-.025,0,.010),.008,.008),.014)]
pli=lambda P,y,l=.07:.0015*np.sin((P[:,1]-y)*125+1.4*bruit(P,1.3))*np.exp(-((P[:,1]-y)/l)**2)
# --- la main : paume étroite, quatre doigts longs et fins, un pouce, trois phalanges, jamais collés
def main5(W,L=1.22):
    W=V3(*W);S=[(p_,loft(W+[0,.06,0],W+[0,-.36*L,0],[(0,.040,.054,.050),(.22,.041,.064,.060),(.55,.040,.108,.106),(.86,.035,.122,.122),(1,.028,.112,.114)],ex=2.5,bouts=.04),0),
     (p_,ell(W+[-.026,-.17*L,-.070],(.033,.112*L,.040),rot(-24,0,0)),.035),(p_,ell(W+[-.022,-.20*L,.066],(.026,.110*L,.034)),.03)];N=[]
    for i,(z,l,e) in enumerate(((-.094,.385,-.115),(-.032,.430,-.035),(.030,.405,.045),(.088,.325,.135))):
        p=W+V3(.006,-(.340,.362,.352,.322)[i]*L,z);a=np.radians((5,8,7,10)[i]);r=(.0262,.0272,.0260,.0232)[i]
        S.append((p_,cap(W+V3(.020,-.09*L,z*.50),p+V3(.012,0,0),.011,.018),.020))
        for j,(part,plie) in enumerate(((.45,9),(.31,15),(.24,11))):
            a+=np.radians(plie);d=V3(-np.sin(a),-np.cos(a),e);d/=np.linalg.norm(d);q=p+d*l*L*part;k=r*(1,.88,.76)[j];S+=[(p_,ell(p+V3(.003,0,0),(k*1.13,)*3),.010),(p_,cap(p,q,k*.90,k*.76),.010)]
            if j<2:S.append((p_,ell(p+d*l*L*part*.46+V3(-.006,0,0),(k*.66,l*L*part*.34,k*.72)),.012))
            p=q
        S.append((p_,ell(p,(k*.78,k*1.0,k*.80)),.010));dos=V3(np.cos(a),-np.sin(a),0);N.append(('ongle',chaine([p-d*.026+dos*k*.52,p+d*.022+dos*k*.50,p+d*.066+dos*k*.10],[.0145,.0135,.0045]),.003))
    p=W+V3(-.018,-.09*L,-.074);D=(V3(-.28,-.70,-.62),V3(-.32,-.90,-.32),V3(-.42,-.88,-.14));ls=(.215,.190,.150)
    for j,d in enumerate(D):
        d=d/np.linalg.norm(d);q=p+d*ls[j]*L;k=(.034,.029,.0255)[j];S+=[(p_,cap(p,q,k,k*.84),.026 if j==0 else .010),(p_,ell(q,(k*.96,)*3),.010)];p=q
    N.append(('ongle',chaine([p-d*.018+V3(.018,.010,-.008),p+d*.030+V3(.016,.010,-.008),p+d*.066],[.0160,.0145,.0045]),.003));return S,N
D,G=main5(PO);mains_=D+G
def rm(P,m):
    y=P[:,1]-PO[1];return .0010*bruit(P,3,2)+(m==I[p_])*(.0026*lisse(crete(P,1.3,(1.3,.35,1.3),5),.86,.97)*lisse(y,-.50,-.36)*(P[:,0]>PO[0])+.0017*np.sin(y*165+bruit(P,1.5))*lisse(y,-.42,-.52)*lisse(bruit(P,1.4),-.2,.8))
# --- les jambes : longues, le genou plus large que la cuisse
hj,ge,cv=V3(.205,.215,.0),V3(.325,-1.400,-.05),V3(.385,-3.215,.06);C_=lambda t,x=0,y=0,z=0:tuple(le(hj,ge,t)+V3(x,y,z));M_=lambda t,x=0,y=0,z=0:tuple(le(ge,cv,t)+V3(x,y,z))
cuisse=[(p_,loft(hj,ge,[(-.06,.135,.140,.155),(.08,.148,.150,.165),(.40,.108,.118,.115),(.78,.076,.082,.082),(1.04,.076,.080,.078)],bouts=.07),0),
 (p_,ell(hj+[.105,-.02,.01],(.040,.085,.055)),.05),(p_,chaine([C_(.14,.010,0,-.050),C_(.46,.012,0,-.062),C_(.84,.004,0,-.034)],[.050,.058,.030]),.05),(p_,chaine([C_(.18,.058,0,-.01),C_(.50,.050,0,-.014),C_(.86,.030,0,-.016)],[.045,.044,.026]),.045),(p_,chaine([C_(.15,0,0,.060),C_(.45,.004,0,.056),C_(.90,.0,0,.040)],[.055,.052,.026]),.05)]
mollet=[(p_,loft(ge,cv,[(-.05,.074,.076,.076),(.07,.072,.076,.076),(.26,.070,.068,.086,0,-.004),(.62,.051,.056,.060),(.95,.045,.052,.056),(1.03,.050,.058,.062)],bouts=.04),0),
 (p_,ell(ge+[0,.025,-.060],(.052,.075,.034)),.050),(p_,ell(ge+[.054,-.01,.0],(.028,.062,.046)),.045),(p_,ell(ge+[-.054,-.01,.0],(.028,.062,.046)),.045),(p_,ell(ge+[0,-.125,-.060],(.026,.036,.020)),.024),
 (p_,chaine([M_(.05,-.022,0,.036),M_(.20,-.026,0,.050),M_(.40,-.010,0,.028)],[.034,.044,.020]),.035),(p_,cap(M_(.10,-.008,0,-.066),M_(.90,-.006,0,-.044),.015,.013),.026),(p_,cap(M_(.60,0,0,.052),M_(1.0,0,0,.066),.013,.018),.022),
 (p_,ell(cv+[.044,.030,.012],(.025,.036,.032)),.022),(p_,ell(cv+[-.043,.045,.006],(.025,.036,.032)),.022)]
# --- le pied : talon, voûte, tendons, cinq orteils nets
FX=float(cv[0]);Y0=SOL
pied=[(p_,cap(cv+[0,.10,.0],(FX,Y0+.165,.075),.054,.062),0),(p_,ell((FX,Y0+.070,.150),(.066,.078,.085)),.06),(p_,cap((FX,Y0+.25,.095),(FX,Y0+.08,.175),.024,.034),.04),
 (p_,chaine([(FX,Y0+.180,.030),(FX-.004,Y0+.165,-.110),(FX+.002,Y0+.098,-.290),(FX+.010,Y0+.062,-.430)],[.066,.062,.052,.040]),.05),(p_,chaine([(FX+.030,Y0+.060,.110),(FX+.058,Y0+.055,-.080),(FX+.072,Y0+.050,-.300)],[.048,.046,.046]),.05),
 (p_,ell((FX-.050,Y0+.058,-.390),(.054,.052,.085)),.045),(p_,ell((FX+.045,Y0+.050,-.370),(.070,.046,.085)),.045)]
for i,(x,z,l,r_) in enumerate(((-.066,-.455,.205,.036),(-.008,-.465,.200,.026),(.040,-.450,.175,.0245),(.082,-.425,.148,.023),(.118,-.390,.118,.022))):
    s_=x*.55;A=V3(FX+x,Y0+.062,z);B=A+V3(s_*.22,.014-.004*i*0,-l*.42);C=B+V3(s_*.16,-.026,-l*.34);E=C+V3(s_*.08,-.012,-l*.18);E[1]=max(E[1],Y0+r_*.92)
    pied+=[(p_,cap(V3(FX+x*.62,Y0+.120-.012*abs(i-1),-.250),A,.013,r_*.72),.022),(p_,cap(A,B,r_*.92,r_*.88),.018),(p_,ell(B,(r_*1.02,)*3),.010),(p_,cap(B,C,r_*.86,r_*.86),.008),(p_,ell(E,(r_*.90,r_*.84,r_*.98)),.010),('ongle',ell(E+V3(0,r_*.52,-r_*.42),(r_*.60,r_*.34,r_*.70),rot(-22,0,0)),0)]
pied.append(('-',boite((.4,Y0-.30,-.2),(.6,.30,1.2),.0),.008))
fm=lambda ys:(lambda P,m:fibre(P)+veines(P)+sum(pli(P,y) for y in ys))
PIECES=[*[Piece(k,visage(o),7000 if k in('Head','Cri') else 5600,.0090,rt_(o),mo(o)) for k,o in OUV.items()],Piece('UpperTorso',torse,3600,.019,rc),Piece('LowerTorso',bas,900,.019,rb,ml),Piece('RightUpperArm',haut,800,.014,fm((.40,)),miroir='LeftUpperArm'),Piece('RightLowerArm',avant,1100,.0115,fm((-1.14,)),miroir='LeftLowerArm'),
 Piece('RightHand',mains_,2600,.0078,rm,miroir='LeftHand',marge=.05),Piece('RightUpperLeg',cuisse,800,.016,fm(()),miroir='LeftUpperLeg'),Piece('RightLowerLeg',mollet,1000,.0135,fm(()),miroir='LeftLowerLeg'),Piece('RightFoot',pied,1300,.0095,lambda P,m:.0012*bruit(P,2.5,2)+veines(P,.0026)*lisse(P[:,1],SOL+.06,SOL+.12),miroir='LeftFoot')]
FIN={'Head':1.75,'Quart':1.15,'Mi':1.15,'Trois':1.15,'Cri':1.65,'UpperTorso':1.45,'RightHand':1.35,'RightFoot':1.1}
JOINTS={'taille':[0,.55,0],'cou':[0,1.93,.05]}
for n,p in(('epaule',(.545,1.730,.02)),('coude',(.790,.290,.10)),('poignet',(.915,-1.250,-.04)),('hanche',(.205,.20,0)),('genou',(.325,-1.400,-.04)),('cheville',(.385,-3.215,.06))):JOINTS[n+'D'],JOINTS[n+'G']=list(p),[-p[0],p[1],p[2]]
def peindre(mat,P,N,cour,occ,nom,sk):
    n=len(P);b1,b2=bruit(P,.7,2),bruit(P,3.2,2);o=(.34+.66*occ);us=lisse(cour,.15,1.0);cr=lisse(-cour,.20,1.1);rug=np.full(n,.66,'f4');met=np.zeros(n,'f4');un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0)
    if mat==p_:
        c1=un(rv(124,119,108))*(1+.014*b1)[:,None]  # ivoire gris, froid ; de grandes nuances douces, jamais de mouchetis
        c1=melange(c1,un(rv(112,98,94)),lisse(bruit(P,.42,2,dec=9),.0,2.)*.26);c1=melange(c1,un(rv(88,98,108)),lisse(bruit(P,.46,2,dec=2),.0,2.2)*.28);c1=melange(c1,un(rv(112,104,82)),lisse(bruit(P,.4,2,dec=12),.4,2.1)*.18)
        v=lisse(crete(P,1.0,(1.2,.30,1.2),7),.85,.98);c1=melange(c1,un(rv(74,80,96)),v*.17);v=lisse(crete(P,1.9,(1,.6,1),3),.91,.99);c1=melange(c1,un(rv(96,76,92)),v*.20)
        c1=melange(c1,un(rv(134,129,119)),us*.30);c1=melange(c1,un(rv(74,60,60)),cr*.50);rug-=.05*lisse(bruit(P,1.0,2,dec=4),.0,1.6)
        if nom in('RightHand','RightLowerArm'):  # le bout des doigts noirci, qui se fond au poignet
            y=P[:,1]+.10*bruit(P,.9,2,(1.6,.35,1.6),14);c1=melange(c1,un(rv(66,34,32)),lisse(y,-1.05,-1.75)*.62);c1=melange(c1,un(rv(28,16,17)),lisse(y,-1.50,-2.05)*.72);rug-=.06*lisse(y,-1.05,-1.75)
        if nom=='RightFoot':c1=melange(c1,un(rv(62,54,50)),lisse(P[:,1],SOL+.16,SOL+.01)*.55)
        if nom in OUV:
            o_=OUV[nom];av=lisse(P[:,2],-.08,-.15);db=bouche(o_)(P);c1=melange(c1,un(rv(104,62,60)),lisse(db,.060,.008)*av*.62);c1=melange(c1,un(rv(62,18,20)),lisse(db,.018,.002)*av*.85);rug-=.34*lisse(db,.085,.010)*av
            d2=((np.stack([abs(P[:,0]),P[:,1],P[:,2]],1)-OEC)**2).sum(1);c1=melange(c1,un(rv(82,62,62)),np.exp(-d2/.0170)*.60);c1=melange(c1,un(rv(34,16,20)),np.exp(-d2/.0085)*.90);rug-=.26*np.exp(-d2/.0075)  # humide
            c1=melange(c1,un(rv(84,34,34)),lisse(bruit(P,1.6,2,(2.0,.22,2),9),.7,1.5)*lisse(P[:,1],2.78,2.70)*lisse(abs(abs(P[:,0])-.11),.05,.01)*av*.30);rug-=.14*lisse(bruit(P,1.6,2,(1.6,.3,1.6),5),.2,1.1)*lisse(P[:,1],BAS(o_)+.02,BAS(o_)-.06)*av
    elif mat in('gueule','langue'):c1=(melange(un(rv(92,26,28)),un(rv(7,2,3)),lisse(P[:,2],-.235,-.09)) if mat=='gueule' else un(rv(104,48,48)))*(1+.10*b2)[:,None];rug[:]=.32
    elif mat=='dent':c1=un(rv(168,154,122))*(1+.06*b2)[:,None];c1=melange(c1,un(rv(92,60,42)),np.clip(cr*.7+.6*lisse(occ,.75,.35),0,1)*.75);rug[:]=.30;o=o*.55+.45
    elif mat=='orbite':c1=un(rv(12,6,8));rug[:]=.22
    elif mat=='ongle':c1=un(rv(62,50,44))*(1+.08*b2)[:,None];c1=melange(c1,un(rv(24,16,15)),lisse(bruit(P,2,2),-.4,.9)*.6);rug[:]=.42
    else:c1=un(rv(84,76,68))*(1+.10*b1+.06*b2)[:,None];c1=melange(c1,un(rv(46,34,30)),np.clip(lisse(b1,.2,1.5)*.5+cr*.6,0,1));rug[:]=.95
    return fin(c1,o),np.clip(rug,.2,1),met
