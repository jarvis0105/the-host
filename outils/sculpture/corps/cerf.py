from forge import *
import forge
MATS=forge.MATS
for m in('chemise','jean','ceinture','boucle','poil','peau','truffe','chair','gueule','langue','dent','orbite','bois','botte','griffe','bouton','main','semelle','fer','manche','lame','sangle'):MATS.setdefault(m,len(MATS))
I=MATS
H=[.42,-.62];G_=[.45,-1.95];CH=[.49,-3.2]
EP,CO,PO=V3(.96,1.36,.02),V3(1.20,.28,.08),V3(1.27,-.72,-.02)
plis=lambda P,f=1.,g=(1,1,1):(crete(P,.55*f,g)**2*1.0+crete(P,1.1*f,g,3)**3*.45-.45)
def lignes(P,a,b):a,b=V3(*a),V3(*b);return ((P-a)@(b-a))/float((b-a)@(b-a))
# --- la tête : un vrai crâne de cerf, sculpté dans son propre repère (a : le long du museau, h : vers le front), et une mâchoire sur charnière
al=np.radians(40);d_=V3(0,-np.sin(al),-np.cos(al));u_=V3(0,np.cos(al),-np.sin(al));BT=V3(0,2.76,-.30);XX=V3(1,0,0)
RT=np.stack([XX,u_,d_],1);forge.AXE=(BT,RT)
m_=lambda x,a,h:BT+x*XX+a*d_+h*u_
def axes(x,y,z):  # trois axes approchés -> repère droit
    x=V3(*x);x/=np.linalg.norm(x);z=V3(*z);z=z-x*(x@z);z/=np.linalg.norm(z);y=np.cross(z,x);return np.stack([x,y,z],1).astype('f4')
def paire(f):  # les deux côtés
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
CRA=ell(m_(0,.01,.0),(.208,.225,.262),RT)
MUS=loft(m_(0,-.02,0),m_(0,1.05,0),[(0,.188,.200,.24),(.17,.206,.218,.285),(.32,.210,.204,.262),(.44,.182,.172,.205),(.53,.158,.150,.100),(.62,.144,.138,.064),(.78,.138,.126,.058),(.90,.144,.116,.064),(1,.118,.088,.060)],front=u_,ex=2.25,bouts=.07)  # tout d'un bloc : le crâne, la joue qui couvre la mâchoire jusqu'au coin de la gueule, et un museau plein
NO=.66*XX+.42*d_+.50*u_;NO/=np.linalg.norm(NO)  # où il regarde
OE=m_(.10,.345,.060)
for _ in range(40):OE=OE+NO*float(-smin(CRA(OE[None]),MUS(OE[None]),.09)[0])  # l'oeil part de la peau, pas de devant elle
OE=OE.astype('f4');LO=-.80*XX+.60*d_-.10*u_;LO=LO-NO*(LO@NO);LO/=np.linalg.norm(LO);REP=np.stack([LO,np.cross(NO,LO),NO],1).astype('f4')  # la fente : le coin du nez plus bas, donc l'air mauvais
VH=REP[:,1] if REP[:,1]@u_>0 else -REP[:,1]  # vers le front
YO=OE-NO*.046;YEUX=[[float(x) for x in YO],[-float(YO[0]),float(YO[1]),float(YO[2])]];COUL=(1,.07,.02);RAY=.043
CR=m_(0,-.10,.24)
br=lambda s_,*l:chaine([(x[0]*s_,CR[1]+x[1],CR[2]+x[2]) for x in l],[x[3] for x in l])
bois=[]
for s_ in(1,-1):
    k=lambda *l,s_=s_:bois.append(('bois',br(s_,*l),.05))
    e=0 if s_>0 else .05
    k((.12,-.04,.0,.085),(.34,.12,.12,.076),(.70,.20,.24,.068),(1.08,.34,.24,.060),(1.38,.62,.14,.048),(1.52-e,.94,.02,.030),(1.50-e,1.16,-.08,.006))
    k((.26,.08,.08,.050),(.27,.26,-.10,.040),(.20,.46,-.20,.026),(.22,.60,-.20,.005))
    k((.52,.17,.19,.048),(.62,.36,.16,.038),(.58,.58,.08,.024),(.62,.74+e,.05,.005))
    k((.86,.25,.25,.048),(.98,.50,.24,.038),(.94,.80,.16,.026),(1.0,1.04-e,.12,.005))
    k((1.16,.40,.22,.044),(1.22,.70,.24,.034),(1.17,.98,.20,.022),(1.21,1.18,.17,.005))
    k((1.36,.60,.15,.040),(1.60,.70,.12,.028),(1.74,.86,.05,.018),(1.77,.98,.02,.005))
del k
OB=V3(.205,CR[1]-.125,CR[2]+.085)  # la base de l'oreille, son pivot
oreille=loft(OB,OB+V3(.60,.065,.070),[(0,.052,.050,.050),(.16,.082,.050,.062),(.42,.132,.034,.062),(.66,.112,.026,.046),(.88,.050,.016,.024),(1,.010,.008,.008)],front=(0,.22,-1),bouts=.02)
creux=loft(OB+V3(.03,0,-.045),OB+V3(.565,.060,.018),[(0,.022,.02,.030),(.25,.056,.04,.052),(.52,.096,.04,.050),(.80,.066,.03,.032),(1,.008,.008,.008)],front=(0,.22,-1),bouts=.02)
LARG=lambda a:float(np.interp(a,[.1,.35,.6,.8,1.0,1.08],[.20,.185,.145,.125,.13,.10]))
REPOS=6.  # degrés : la bouche presque close, les dents se devinent
JC=m_(0,.085,-.135)  # la charnière, sous l'oreille
_c,_s=np.cos(np.radians(REPOS)),np.sin(np.radians(REPOS));DJ,UJ=_c*d_-_s*u_,_c*u_+_s*d_;RJ=np.stack([XX,UJ,DJ],1);j_=lambda x,a,h:JC+x*XX+a*DJ+h*UJ
def dent_(t,A,d,l,w,plat=1.):  # une dent : la racine dans la gencive, un collet de chair, la couronne un peu courbe
    A=V3(*A);d=V3(*d);d/=np.linalg.norm(d);t.append(('langue',ell(A+d*.001,(w*1.45,w*1.15,w*1.55)),.012));t.append(('dent',chaine([A-d*.012,A+d*l*.45-d_*l*.03,A+d*l-d_*l*.12],[w,w*.80*plat,w*.26]),.003))
def crane():
    P_=lambda *a:('poil',)+a
    t=[('poil',CRA,0),('poil',MUS,.09),
     # l'os sous la peau : front, arcades, crête du museau, arcade zygomatique
     P_(ell(m_(0,.14,.150),(.120,.095,.20),RT),.12),P_(paire(chaine([m_(.085,.520,.128),OE+VH*.076+NO*.006,OE+VH*.050-LO*.095-NO*.012],[.030,.045,.032])),.050),
     P_(paire(chaine([OE-VH*.078+LO*.080-NO*.018,OE-VH*.088-NO*.014,OE-VH*.062-LO*.115-NO*.044,m_(.172,.02,-.030)],[.018,.023,.024,.026])),.065),('-',paire(ell(m_(.235,.13,.075),(.045,.10,.13),RT)),.07),
     P_(cap(m_(0,.46,.140),m_(0,.90,.092),.046,.044),.09),('-',paire(ell(m_(.150,.585,.082),(.038,.036,.13),RT)),.06),
     # les muscles : le releveur de la lèvre en deux faisceaux, le buccinateur, le masséter
     P_(paire(chaine([m_(.158,.475,.040),m_(.142,.66,.026),m_(.122,.885,.018)],[.016,.022,.014])),.040),P_(paire(chaine([m_(.172,.47,-.020),m_(.152,.66,-.026),m_(.134,.86,-.030)],[.016,.022,.014])),.040),
     P_(paire(ell(m_(.150,.215,-.135),(.066,.120,.150),RT@rot(18,0,0))),.075),('-',paire(chaine([m_(.232,.39,-.050),m_(.205,.44,-.135),m_(.165,.43,-.225)],[.024,.030,.018])),.065),
     # la babine : épaisse, relevée sur les crocs ; elle se fond dans la joue au coin
     P_(paire(chaine([m_(.158,.440,-.110),m_(.148,.550,-.068),m_(.136,.680,-.046),m_(.134,.790,-.048),m_(.130,.880,-.066),m_(.100,.985,-.062),m_(0,1.030,-.052)],[.022,.022,.023,.025,.027,.026,.022])),.040),
     # l'oeil, au fond de son orbite
     ('-',paire(ell(OE+NO*.008,(.082,.058,.050),REP)),.050),P_(paire(ell(OE-NO*.050,(.082,.066,.050),REP)),.030),('-',paire(ell(OE+NO*.030,(.0600,.0330,.090),REP)),.012),('orbite',paire(ell(YO-NO*.022,(.062,.058,.046),REP)),0),('-',paire(ell(YO,(.0530,)*3)),.002),
     P_(paire(chaine([OE+LO*.074-VH*.004-NO*.014,OE+LO*.020+VH*.040+NO*.004,OE-LO*.062+VH*.020-NO*.010],[.009,.0165,.010])),.026),P_(paire(chaine([OE+LO*.066-VH*.016-NO*.020,OE-VH*.040-NO*.014,OE-LO*.060-VH*.012-NO*.022],[.007,.011,.008])),.024),
     ('-',paire(chaine([OE+LO*.078-VH*.004-NO*.006,OE+LO*.150-VH*.030-NO*.016],[.010,.005])),.022),  # le larmier du cerf
     # le nez : cuir large, narines en virgule, sillon
     ('truffe',ell(m_(0,1.022,.030),(.112,.080,.074),RT),.045),('truffe',paire(ell(m_(.074,1.030,.026),(.050,.056,.052),RT)),.035),('truffe',cap(m_(0,1.078,.020),m_(0,1.050,-.066),.032,.026),.035),
     ('-',paire(ell(m_(.064,1.092,.032),(.0245,.030,.062),RT@rot(0,-24,28))),.018),('-',paire(chaine([m_(.084,1.080,.018),m_(.116,1.044,.006),m_(.134,.998,.026)],[.012,.010,.004])),.014),('-',cap(m_(0,1.116,.014),m_(0,1.080,-.074),.006,.006),.014),
     # le palais et la gorge : une vraie cavité
     ('-',loft(m_(0,.10,-.165),m_(0,.985,-.140),[(0,.100,.080,.16),(.30,.118,.094,.16),(.55,.104,.078,.12),(.80,.088,.068,.10),(1,.052,.044,.08)],front=u_),.016),('gueule',ell(m_(0,.04,-.150),(.125,.120,.08),RT),.02)]
    for k in range(7):t.append(('gueule',cap(m_(-.070+.005*k,.38+.075*k,-.079),m_(.070-.005*k,.38+.075*k,-.079),.0085,.0085),.018))  # les rides du palais
    t.append(('langue',paire(chaine([m_(.118,.42,-.084),m_(.118,.60,-.070),m_(.110,.80,-.068),m_(.060,.955,-.070),m_(0,.990,-.068)],[.020,.020,.020,.019,.018])),.012))
    g=np.random.default_rng(5)
    for i in range(8):
        a=.47+i*.058;x=float(np.interp(a,[.40,.60,.80,.955],[.122,.125,.119,.066]));l=(.036,.044,.050,.046,.056,.050,.118,.060)[i]*g.uniform(.94,1.06);U=[];dent_(U,m_(x,a,-.080),-u_+XX*.08+d_*g.uniform(-.04,.08),l,(.0165,.017,.017,.0165,.0155,.015,.0185,.0135)[i]);t+=[(q,paire(f),k) for q,f,k in U]
    for i in range(3):
        U=[];dent_(U,m_(.015+.026*i,.988-.010*i,-.078),-u_+d_*.10,.046-.003*i,.0125);t+=[(q,paire(f),k) for q,f,k in U]
    return t+bois+[P_(paire(ell((.128,CR[1]-.075,CR[2]+.004),(.104,.075,.110))),.07),P_(paire(ell(OB+V3(-.03,-.01,0),(.085,.075,.075))),.07),
     # la nuque, la gorge, les cordes du cou : tout part du crâne sans marche
     P_(chaine([m_(0,-.03,-.03),(0,2.50,.045),(0,2.10,.135),(0,1.66,.165),(0,1.26,.12)],[.215,.212,.232,.285,.345]),.20),P_(chaine([m_(0,-.12,.10),(0,2.56,.215),(0,2.06,.350),(0,1.62,.38)],[.070,.080,.092,.10]),.14),
     P_(paire(chaine([m_(.185,-.045,-.13),(.165,2.24,-.035),(.115,1.86,-.085)],[.052,.054,.050])),.10),P_(chaine([m_(0,.10,-.24),(0,2.22,-.120),(0,1.90,-.130)],[.070,.062,.058]),.12)]
def machoire():
    P_=lambda *a:('poil',)+a
    t=[P_(loft(j_(0,.02,-.018),j_(0,.905,-.004),[(0,.112,.045,.075),(.25,.124,.050,.080),(.48,.122,.040,.076),(.70,.106,.036,.066),(.88,.094,.034,.060),(1,.070,.026,.044)],front=UJ,ex=2.2),0),
     P_(ell(j_(0,.850,-.036),(.070,.042,.078),RJ),.05),P_(paire(chaine([j_(.128,.34,.020),j_(.118,.55,.018),j_(.100,.75,.014),j_(.066,.885,.012),j_(0,.914,.008)],[.018,.019,.018,.018,.016])),.034),
     ('chair',paire(loft(j_(.121,.28,.020),j_(.121,.575,.010),[(0,.011,.190,.03),(.35,.011,.165,.03),(.70,.010,.080,.03),(1,.008,.014,.02)],front=UJ,bouts=.01)),.012),  # la peau du coin de la gueule : cachée dans la joue au repos, tendue quand il l'ouvre
     ('-',loft(j_(0,.10,.052),j_(0,.86,.046),[(0,.098,.050,.042),(.5,.080,.040,.040),(1,.046,.03,.028)],front=UJ),.014),('gueule',loft(j_(0,.02,-.004),j_(0,.80,-.006),[(0,.100,.022,.02),(1,.060,.018,.016)],front=UJ),.012),
     ('langue',paire(chaine([j_(.102,.30,.034),j_(.096,.52,.032),j_(.084,.72,.034),j_(.046,.862,.036),j_(0,.882,.036)],[.018,.019,.018,.016,.015])),.012),
     ('langue',chaine([j_(0,.06,.030),j_(.002,.30,.046),j_(.006,.52,.048),j_(.010,.70,.038)],[.062,.064,.054,.034]),.02)]
    g=np.random.default_rng(9)
    for i in range(9):
        a=.34+i*.054;x=float(np.interp(a,[.28,.52,.72,.862],[.103,.096,.084,.046]));l=(.032,.038,.042,.040,.046,.042,.046,.048,.092)[i]*g.uniform(.94,1.06);U=[];dent_(U,j_(x,a,.042),UJ+XX*.08+DJ*g.uniform(-.04,.08),l,(.0155,.016,.0165,.016,.015,.014,.0135,.013,.0165)[i]);t+=[(q,paire(f),k) for q,f,k in U]
    for i in range(3):
        U=[];dent_(U,j_(.013+.022*i,.876-.010*i,.044),UJ+DJ*.14,.032-.003*i,.0115);t+=[(q,paire(f),k) for q,f,k in U]
    return t
def palais():  # pour le cerf Meshy, qui n'a pas de bouche : un palais, des gencives et des dents, à poser sous son museau (repère de la mâchoire)
    t=[('gueule',loft(j_(0,.10,.035),j_(0,.70,.035),[(0,.118,.03,.012),(.6,.104,.03,.012),(1,.078,.03,.012)],front=UJ,ex=3),0)]
    for k in range(8):t.append(('gueule',cap(j_(-.08,.20+.06*k,.024),j_(.08,.20+.06*k,.024),.0085,.0085),.018))
    t.append(('langue',paire(chaine([j_(.112,.24,.030),j_(.106,.46,.030),j_(.088,.66,.030)],[.019,.020,.018])),.012));g=np.random.default_rng(3)
    for i in range(7):
        a=.31+i*.053;x=float(np.interp(a,[.24,.46,.66],[.112,.106,.088]));U=[];dent_(U,j_(x,a,.018),-UJ+XX*.06,(.032,.038,.046,.040,.050,.046,.056)[i]*g.uniform(.94,1.06),.0165);t+=[(q,paire(f),k) for q,f,k in U]
    return t
OREILLE=[('poil',oreille,0),('-',creux,.014)]
_p=lambda P:-((P-YO)@(VH*.94+NO*.34))  # la paupière mobile : une coque autour de l'oeil, rangée sous l'arcade ; elle tourne autour de l'axe `paupiere`
PAUP=[('poil',coupe(coque(ell(YO,(.0490,)*3),.0032),lambda P:_p(P)+.028,k=.002),0)]
def loc(P):return (P-BT)@RT  # x, h, a
def poils(P,g,f=2.2,a=.012):return a*(bruit(P,f,2,g))
def GRIF(p,l):  # trois vieilles griffures en travers du museau, d'un seul côté
    s_=np.zeros(len(p),'f4')
    for k in range(3):t=l[:,2]-(.60+.052*k)-.42*(l[:,0]+.02);s_=np.maximum(s_,np.exp(-(t/.0075)**2)*lisse(l[:,0],-.145+.02*k,-.10)*lisse(l[:,0],.050-.02*k,.0)*(l[:,1]>.02))
    return s_
COU=lambda P:lisse(((P-BT)@d_),.10,-.10)*lisse(P[:,1],2.86,2.62)  # 1 sur le cou, où le poil descend
forge.COU=COU
def rt(P,m):
    r=np.zeros(len(P),'f4');q=m==I['poil']
    if q.any():
        p=P[q];l=loc(p);x,h,a=abs(l[:,0]),l[:,1],l[:,2];cou=COU(p);fa=1-cou;d2=((np.stack([abs(p[:,0]),p[:,1],p[:,2]],1)-OE)**2).sum(1)**.5
        r[q]=fa*(.0026*bruit(l,1.1,2)+.0022*bruit(l,3.,1,(1.4,1.4,.5)))
        r[q]+=fa*.0040*np.sin(a*64+8*x+bruit(l,.9)*1.2)*lisse(a,.56,.66)*lisse(a,.92,.84)*lisse(h,.03,.09)  # le museau retroussé
        r[q]+=fa*.0042*np.sin(d2*118+.9*bruit(l,1.1))*lisse(d2,.100,.115)*lisse(d2,.190,.140)*lisse(h,.09,.03)  # les plis sous l'oeil
        r[q]+=fa*.0040*np.sin(h*92+a*24+bruit(l,1.))*np.exp(-((a-.475)/.050)**2)*lisse(h,-.02,-.07)*lisse(x,.10,.13)  # la peau plissée au coin de la gueule
        r[q]+=fa*.0034*lisse(crete(l,1.1,(1,1,.5),3),.88,.98)*lisse(a,.40,.55)*lisse(a,.95,.85)
        r[q]+=cou*(.0095*np.clip(bruit(p,2.4,2,(1.7,.30,1.7),4),-.9,2.)+.004)-fa*.011*GRIF(p,l);r[q]*=lisse(d2,.085,.125)
    q=m==I['bois'];p=P[q];r[q]=(.012*bruit(p,2.4,2,(1.2,.8,1.2))+.008*lisse(crete(p,3.2,(.5,.5,.5),4),.6,.95))*lisse(p[:,1],CR[1]+.95,CR[1]+.2)
    q=m==I['truffe'];r[q]=.0035*bruit(P[q],7)-.003*lisse(crete(P[q],5),.8,.95)
    q=m==I['gueule'];r[q]=.0025*np.sin(loc(P[q])[:,2]*85)
    q=m==I['langue'];r[q]=.004*bruit(P[q],5,2)-.010*lisse(abs(P[q,0]),.014,0)
    return r
# --- le torse : épaules larges, dos voûté, chemise ouverte et déchirée
def trous(P):  # accrocs de la chemise
    a=np.full(len(P),-9.,'f4')
    for c,l,w,an in(((.42,.62,-.45),.24,.045,35),((-.62,.95,-.3),.20,.04,-30),((-.25,.18,-.5),.16,.035,60),((.5,.8,.6),.36,.05,40),((-.3,1.0,.6),.34,.045,-50),((-.55,.35,.4),.22,.04,20),((.12,.34,-.5),.26,.050,-62),((-.52,.36,-.45),.20,.05,48),((.66,1.10,-.35),.17,.045,-12),((.15,.55,.6),.30,.055,12),((.36,-.12,-.4),.18,.05,80),((-.2,-.16,-.4),.20,.05,96)):
        q=P-V3(*c);ca,sa=np.cos(np.radians(an)),np.sin(np.radians(an));u=q[:,0]*ca+q[:,1]*sa;v=-q[:,0]*sa+q[:,1]*ca;a=np.maximum(a,(1-(u/l)**2-(abs(v)/(w*(1+.35*bruit(P,3))))**2)*(np.sign(c[2])==np.sign(P[:,2]))-9*(np.sign(c[2])!=np.sign(P[:,2])))
    return a
vcol=lambda P:abs(P[:,0])-np.clip((P[:,1]-1.16)*.50,0,.30)  # l'échancrure
def mt(P,m):
    m=m.copy();c=m==I['chemise'];av=P[:,2]<-.05;m[c&av&(vcol(P)<0)&(P[:,1]>1.16)]=I['poil'];m[c&(trous(P)>0)]=I['peau'];return m
torse=[('chemise',loft((0,-.42,0),(0,1.78,0),[(0,.56,.40,.40,0,0),(.2,.58,.43,.42,0,0),(.45,.72,.49,.47,0,.0),(.68,.91,.54,.56,0,-.04),(.82,.92,.50,.58,0,-.07),(.92,.70,.42,.50,0,-.05),(1,.40,.34,.36,0,.03)],ex=2.25,bouts=.14),0),
 ('chemise',paire(ell((.80,1.36,.04),(.30,.26,.30))),.18),('chemise',paire(cap((.35,1.62,.08),(.92,1.44,.06),.16,.17)),.14)]
col=coupe(coque(loft((0,1.42,.0),(0,1.92,.06),[(0,.56,.50,.46),(.45,.43,.42,.40),(1,.47,.46,.45)],bouts=.01),.020),lambda P:-(abs(P[:,0])-.02-np.clip((P[:,1]-1.28)*.55,0,.36))*(P[:,2]<0)-(P[:,2]>=0)*.3,lambda P:1.50-P[:,1]-.12*(P[:,2]<0)*lisse(abs(P[:,0]),.35,.15))
torse+=[('chemise',col,.02)]+[('bouton',ell((.0,y,z),(.026,.026,.014)),0) for y,z in((.98,-.565),(.72,-.56),(.46,-.53),(.20,-.49),(-.04,-.46))]
def poche(P):u=abs(P[:,0])-.40;y=P[:,1]-.76;return np.maximum(abs(u)-.145,abs(y)-.17)
def rc(P,m):
    r=np.zeros(len(P),'f4');q=np.isin(m,(I['chemise'],));p=P[q];w=.35+.65*lisse(p[:,1],.75,.1);e=lisse(trous(p),-.55,0);r[q]=.048*plis(p,1.1,(1,.5,1))*w+.026*plis(p+[0,0,3],.8,(.7,1.4,.7))+.012*(abs(p[:,0])<.07)*(p[:,2]<0)*(p[:,1]<1.1)+.018*e+(.013*lisse(poche(p),.006,-.006)+.014*lisse(np.maximum(abs(abs(p[:,0])-.40)-.155,abs(p[:,1]-.90+.10*abs(abs(p[:,0])-.40))-.055),.006,-.006))*(p[:,2]<0)-.010*lisse(abs(p[:,1]-1.28+.10*abs(p[:,0])),.014,0)*(abs(p[:,0])>.3)
    q=m==I['peau'];r[q]=-.035+.006*bruit(P[q],3,2,(1,.3,1));q=m==I['poil'];r[q]=.035*np.clip(bruit(P[q],3.0,2,(1.7,.24,1.7)),-1,2.2)-.02;q=m==I['sangle'];r[q]=.003*bruit(P[q],3,2);return r
# --- bassin
bas=[('jean',loft((0,-.20,0),(0,-1.02,0),[(0,.555,.42,.42),(.3,.60,.45,.47),(.7,.66,.45,.49),(1,.62,.36,.40)],ex=2.2,bouts=.12),0),
 ('ceinture',coupe(coque(loft((0,-.12,0),(0,-.60,0),[(0,.585,.455,.45),(1,.64,.485,.50)],ex=2.2),.030),lambda P:abs(P[:,1]+.36+.02*np.sin(P[:,0]*3))-.085),0),
 ('boucle',coupe(boite((0,-.36,-.515),(.125,.105,.022),.02),lambda P:.055-np.maximum(abs(P[:,0])-.02,abs(P[:,1]+.36))),0),('boucle',cap((-.02,-.36,-.545),(.11,-.36,-.545),.014),0)]
bas+=[('jean',boite((x,-.36,z),(.03,.12,.03),.012,rot(0,a,0)),.01) for x,z,a in((.33,-.455,-18),(-.33,-.455,18),(.58,-.16,-70),(-.58,-.16,70),(.0,.50,0),(.42,.40,30),(-.42,.40,-30))]
def cout(P):  # coutures et poches
    u=abs(P[:,0]);poche=abs(np.hypot((u-.58)/1.1,(P[:,1]+.42))-.26);return np.where((P[:,2]<-.12)&(P[:,1]<-.44),poche,9.)
def rb(P,m):
    r=np.zeros(len(P),'f4');q=m==I['jean'];p=P[q];r[q]=.034*plis(p,1.1,(.8,1.2,.8))-.010*lisse(cout(p),.022,.0)-.012*lisse(abs(p[:,0]),.02,0)*(p[:,2]<0)
    arr=(p[:,2]>.2)*lisse(np.maximum(abs(abs(p[:,0])-.30)-.17,abs(p[:,1]+.70)-.17),.004,-.004);r[q]+=.016*arr;q=m==I['ceinture'];r[q]=.003*bruit(P[q],3,2)+.004*(abs(abs(P[q,1]+.36)-.062)<.008);return r
# --- jambes
hj,ge,cv=V3(.33,-.62,.0),V3(.45,-1.95,-.03),V3(.49,-3.22,.04)
cuisse=[('jean',loft(hj,ge,[(-.05,.30,.33,.36),(.2,.315,.34,.36,0,.0),(.6,.255,.28,.27),(.9,.215,.235,.22,0,.01),(1.08,.20,.215,.20)],bouts=.12),0)]
mollet=[('jean',loft(ge,cv,[(-.08,.195,.215,.20),(.1,.21,.23,.21,0,.01),(.35,.215,.21,.26,0,-.03),(.62,.20,.20,.23,0,-.02),(.80,.225,.235,.25)],bouts=.05),0),('jean',loft(ge,cv,[(.74,.235,.245,.262),(.90,.262,.272,.285)],bouts=.03),0),
 ('botte',loft(ge,cv,[(.72,.19,.19,.20),(.85,.185,.19,.20),(1.05,.165,.18,.19)],bouts=.03),0)]
def genou(P):  # la déchirure du genou, avec ses fils
    q=P-ge;return 1-(q[:,0]/.155)**2-((q[:,1]-.02)/(.125*(1+.25*bruit(P,3.4))))**2-(P[:,2]>-.05)*9
def mj(P,m):m=m.copy();m[(m==I['jean'])&(genou(P)>0)]=I['peau'];return m
def rj(P,m):
    r=np.zeros(len(P),'f4');q=m==I['jean'];p=P[q];t=lisse(abs(p[:,1]+1.95),.55,.08);bas_=lisse(p[:,1],-2.35,-2.75)*(p[:,1]>-2.88)
    r[q]=.038*plis(p,1.,(.9,.8,.9))+.022*t*np.sin(p[:,1]*42+1.5*bruit(p,1.1))*lisse(p[:,2],-.12,.12)+.030*bas_*np.sin(p[:,1]*36+1.8*bruit(p,.9))-.007*lisse(abs(p[:,2]-.02),.014,0)*(p[:,0]>.45)+.014*lisse(genou(p),-.6,0)
    q=m==I['peau'];p=P[q];fil=lisse(np.sin(p[:,1]*150+2*bruit(p,1.2)),.55,.9);r[q]=-.040+.030*fil+.03*np.exp(-((p[:,0]-.45)**2+(p[:,1]+1.95)**2)/.012);q=m==I['botte'];r[q]=.010*plis(P[q],1.3)+.004*bruit(P[q],4,2);return r
pied=[('botte',loft((.49,-3.30,.25),(.55,-3.36,-.70),[(0,.13,.20,.18),(.12,.165,.30,.20),(.3,.165,.34,.22),(.55,.185,.22,.2),(.8,.18,.17,.18),(1,.10,.10,.14)],front=(0,1,0),bouts=.10),0),('botte',cap((.49,-3.05,.05),(.49,-3.35,.02),.185,.19),.10),('-',boite((.5,-3.92,-.2),(.6,.31,1.2),.0),.01),
 ('semelle',loft((.49,-3.55,.27),(.55,-3.55,-.73),[(0,.13,.045,.06),(.1,.175,.05,.06),(.4,.16,.05,.06),(.65,.205,.05,.06),(.9,.17,.05,.06),(1,.09,.04,.06)],front=(0,1,0),ex=3,bouts=.03),0)]
def rp(P,m):
    r=np.zeros(len(P),'f4');q=m==I['botte'];p=P[q];la=(p[:,2]<-.02)*(p[:,2]>-.42)*lisse(abs(p[:,0]-.52),.115,.10);r[q]=.005*bruit(p,3,2)+.010*crete(p,1.4)**3+la*.014*(np.sin(p[:,2]*75)>.1)-.010*lisse(abs(p[:,2]+.47-.05*np.cos((p[:,0]-.54)*9)),.012,0);q=m==I['semelle'];r[q]=.006*np.sign(np.sin(P[q,2]*60));return r
# --- bras : manches roulées au-dessus du coude, avant-bras secs et velus
haut=[('chemise',loft(EP+[-.06,.06,0],CO,[(-.04,.19,.23,.25),(.12,.22,.26,.275),(.35,.165,.18,.195),(.62,.135,.145,.155),(.80,.13,.14,.145)],bouts=.12),0),('chemise',loft(EP,CO,[(.70,.15,.16,.165),(.78,.178,.188,.193),(.92,.175,.185,.19),(.96,.155,.165,.17)],bouts=.04),.015),('peau',loft(EP,CO,[(.7,.09,.10,.105),(1.06,.085,.095,.10)],bouts=.06),0)]
def rh(P,m):
    r=np.zeros(len(P),'f4');q=m==I['chemise'];p=P[q];t=lignes(p,EP,CO);r[q]=.036*plis(p,1.2,(1,.6,1))*(t<.72)+.013*np.sin(t*95+bruit(p,1.4)*1.3)*(t>.72)*(t<.95);q=m==I['peau'];r[q]=poils(P[q],(1,.2,1),5,.006);return r
avant=[('peau',loft(CO,PO,[(-.08,.082,.09,.098),(.05,.092,.098,.102),(.25,.10,.112,.102,0,.008),(.55,.078,.09,.083),(.85,.06,.074,.07),(1.05,.062,.078,.074)],bouts=.05),0),('peau',cap(CO+[0,.02,.09],CO+[.01,-.1,.07],.045,.032),.05)]
def ra(P,m):
    t=lignes(P,CO,PO);an=np.arctan2(P[:,0]-1.23,-(P[:,2]-.03));return poils(P,(1,.2,1),5.5,.007)+.010*np.sin(an*5+t*5)*lisse(t,1.05,.3)*lisse(t,0,.2)
D,GR=main(PO,1.12,.052,(40,52,40),.085,.115,.27)
def rm(P,m):
    r=.004*bruit(P,3.5,2);y=P[:,1]-PO[1];return r+.012*(m==I['main'])*np.cos((P[:,2]-PO[2])*2*np.pi/.077)*lisse(y,-.28,-.12)*lisse(y,.02,-.08)*(P[:,0]>PO[0])
mains_=[('main' if a=='m' else a,b,c) for a,b,c in D]+GR
# --- la hache : le manche passe dans le poing, le fer pend devant
C0=PO+V3(-.10,-.34,0)
def fer(P):
    q=P-C0;z=-q[:,2]-1.92;y=-q[:,1];x=abs(q[:,0]);hz=np.interp(y,[-.24,-.12,.10,.30,.52,.72,.80],[.10,.115,.115,.15,.27,.40,.42]);ce=np.interp(y,[-.24,.1,.8],[0,0,.06]);bord=.80-.55*(z-.06)**2*1.0
    ep_=np.interp(y,[-.24,.12,.35,.80],[.085,.085,.045,.004]);return np.maximum.reduce([abs(z-ce)-hz,x-ep_,y-bord,-.24-y])*.8
fer.b=(C0+V3(-.12,-.90,-2.5),C0+V3(.12,.30,-1.4))
# une hache lourde : le fer grossi de moitié
fer_,GROS,C1=fer,1.5,C0+V3(0,0,-1.92)
fer=lambda P:GROS*fer_(C1+(P-C1)/GROS)
fer.b=tuple(C1+(b-C1)*GROS for b in fer_.b)
arme=[('manche',chaine([C0+V3(0,.0,.62),C0+V3(0,.015,.1),C0+V3(0,-.01,-.9),C0+V3(0,0,-2.10)],[.058,.052,.047,.055]),0),('fer',fer,0),('manche',ell(C0+V3(0,0,.64),(.075,.078,.06)),.03),('sangle',cap(C0+V3(0,.0,-1.62),C0+V3(0,.0,-1.76),.066,.07),0),('sangle',cap(C0+V3(0,.01,.28),C0+V3(0,.012,-.16),.060,.060),0)]
def rw(P,m):
    r=np.zeros(len(P),'f4');q=m==I['manche'];r[q]=.004*bruit(P[q],3,2,(1,1,.12));q=m==I['sangle'];r[q]=.006*np.sin(P[q,2]*110+P[q,0]*30);q=m==I['fer'];r[q]=.004*bruit(P[q],2.4,3);return r
PIECES=[Piece('Head',crane(),13500,.0100,rt),Piece('Machoire',machoire(),4800,.0085,rt),Piece('OreilleD',OREILLE,700,.0095,rt,miroir='OreilleG'),Piece('PaupiereD',PAUP,160,.0040,miroir='PaupiereG',marge=.02),Piece('UpperTorso',torse,2100,.034,rc,mt),Piece('LowerTorso',bas,1000,.032,rb),
 Piece('RightUpperArm',haut,560,.026,rh,miroir='LeftUpperArm'),Piece('RightLowerArm',avant,380,.022,ra,miroir='LeftLowerArm'),Piece('RightHand',mains_,1000,.014,rm,miroir='LeftHand',marge=.05),
 Piece('RightUpperLeg',cuisse,460,.03,rj,mj,'LeftUpperLeg'),Piece('RightLowerLeg',mollet,600,.026,rj,mj,'LeftLowerLeg'),Piece('RightFoot',pied,520,.024,rp,miroir='LeftFoot'),Piece('Arme',arme,900,.018,rw)]
import os
if os.environ.get('GREFFE'):PIECES=[Piece('Machoire',[x for x in machoire() if x[0]!='chair'],4200,.0085,rt),Piece('Palais',palais(),2200,.0085,rt)]
FIN={'Head':2.3,'Machoire':2.0,'OreilleD':1.6,'PaupiereD':1.2,'UpperTorso':1.1,'RightHand':1.1,'LowerTorso':.9,'RightFoot':.8,'Arme':.9}
_l=lambda v:[float(x) for x in v]
JOINTS={'machoire':_l(JC),'oreille':_l(OB),'paupiere':_l(LO if REP[:,1]@u_>0 else -LO),'axe':[float(x) for x in d_],'taille':[0,-.12,0],'cou':[0,1.72,.05],'epauleD':[.92,1.36,.02],'epauleG':[-.92,1.36,.02],'coudeD':[1.2,.28,.08],'coudeG':[-1.2,.28,.08],'poignetD':[1.27,-.72,-.02],'poignetG':[-1.27,-.72,-.02],'hancheD':[.33,-.66,0],'hancheG':[-.33,-.66,0],'genouD':[.45,-1.95,-.01],'genouG':[-.45,-1.95,-.01],'chevilleD':[.49,-3.2,.04],'chevilleG':[-.49,-3.2,.04]}
# --- couleurs
rv=lambda r,g,b:(np.array([r,g,b],'f4')/255)
PAL=dict(chemise=(rv(140,26,24),rv(24,16,18),rv(170,60,50)),jean=rv(40,50,72),poil=(rv(112,80,58),rv(34,24,20)),bois=(rv(118,92,66),rv(222,204,170)),peau=rv(162,112,78),mousse=None)
SKINS={'cerf_cendre':dict(chemise=(rv(58,66,92),rv(20,20,28),rv(150,160,180)),poil=(rv(120,118,126),rv(58,56,64)),bois=(rv(96,94,98),rv(206,206,208)),jean=rv(48,50,58)),
 'meshy':dict(poil=(rv(70,57,47),rv(40,32,27))),
 'cerf_vert':dict(chemise=(rv(30,82,46),rv(16,22,18),rv(160,170,120))),
 'cerf_blanc':dict(chemise=(rv(74,38,100),rv(22,16,30),rv(180,160,200)),poil=(rv(214,208,212),rv(134,124,134)),bois=(rv(150,140,140),rv(240,234,226)),peau=rv(180,160,160),jean=rv(46,44,62)),
 'cerf_noel':dict(chemise=(rv(24,78,50),rv(130,24,26),rv(226,220,200)),poil=(rv(128,86,54),rv(62,40,28))),
 'cerf_hante':dict(chemise=(rv(92,62,44),rv(30,26,22),rv(130,120,90)),poil=(rv(78,82,62),rv(34,38,30)),mousse=1,peau=rv(84,82,66)),
 'cerf_demon':dict(chemise=(rv(150,52,16),rv(18,12,12),rv(230,120,40)),poil=(rv(44,32,32),rv(16,11,12)),bois=(rv(34,24,24),rv(170,60,24)),peau=rv(52,36,34),jean=rv(30,28,34))}
YEUX_SKIN={'cerf_hante':(.7,1,.85),'cerf_blanc':(.75,.4,1),'cerf_demon':(1,.12,.02)}
fini=lambda c,o,k:np.clip(c*(o*k)[:,None],0,1)**.80*1.02
MOUCHETIS=.045
def peindre(mat,P,N,cour,occ,nom,sk):
    p={**PAL,**SKINS.get(sk,{})};n=len(P);b1,b2=bruit(P,.8,3),bruit(P,4,2);o=(.40+.60*occ)*1.12;us=lisse(cour,.25,1.1);cr=lisse(-cour,.15,.9);rug=np.full(n,.85,'f4');met=np.zeros(n,'f4')
    un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0);sale=lisse(b1,.1,1.7)
    if mat=='chemise':
        a,b,c=p['chemise']
        if 'Arm' in nom:t=lignes(P,EP,CO);u=(np.arctan2(P[:,0]-1.05,-P[:,2]))*.24;v=t*1.1
        else:u=P[:,0]+.25*np.sign(P[:,0])*np.clip(abs(P[:,2])-.0,0,1)*0;u=np.where(abs(P[:,0])>.72,np.sign(P[:,0])*.72+P[:,2],P[:,0]);v=P[:,1]
        w=.012*b1;e=.265;ta=lambda x:(lambda f:lisse(abs(f-.5),.27,.24))(((x+w)/e)%1);fi=lambda x:lisse(abs(((x+w)/e+.5)%1-.5),.035,.02)
        A,B=ta(u),ta(v);trame=.5+.5*np.sign(np.sin((u+v)*420));c1=un(a);c1=melange(c1,un(b),A*.62);c1=melange(c1,un(b),B*(.55+.12*trame));c1=melange(c1,un(c),np.maximum(fi(u),fi(v))*.42)
        c1=c1*(1+.10*b2*.5)[:,None];c1=melange(c1,un(rv(52,36,28)),sale*.62);
        if nom=='UpperTorso':e_=lisse(trous(P),-.45,0);c1=melange(c1,un(b*.7),e_*.6);sg=lisse(bruit(P,.9,3,dec=5),.9,1.7)*(P[:,2]<0);c1=melange(c1,un(rv(52,8,8)),sg*.75)
        c1=c1*(1+.35*us-.35*cr)[:,None]
    elif mat=='jean':
        j=p['jean'];c1=un(j)*(1+.16*np.sign(np.sin((P[:,0]+P[:,1]*1.0+P[:,2])*330))*.5+.10*b2)[:,None];del_=lisse(crete(P,.9),.55,.95)*.35+us*.6
        if nom!='LowerTorso':del_=del_+.5*np.exp(-((P[:,1]+1.75)/.5)**2)*lisse(P[:,2],.05,-.2);del_=del_+.8*lisse(genou(P),-.9,-.05)
        rv_=(P[:,1]<-2.89)*(nom=='RightLowerLeg');c1=melange(c1,un(j*1.9+.06),np.clip(del_+rv_*.9,0,1)*.62);c1=melange(c1,un(rv(50,38,28)),np.clip(sale*.5+lisse(P[:,1],-2.3,-3.1)*.45*(1-rv_),0,1))
        s=lisse(abs(cout(P)-.035),.008,.003)*(np.sin((P[:,1]+P[:,0])*170)>-.3) if nom=='LowerTorso' else lisse(abs(abs(P[:,2]-.02)-.03),.007,.003)*(P[:,0]>.45)*(np.sin(P[:,1]*170)>-.3);c1=melange(c1,un(rv(176,118,54)),s*.7);c1=c1*(1-.4*cr)[:,None]
    elif mat=='poil':
        a,b=p['poil'];tet=nom in forge.TETES
        if tet:
            l=loc(P);x,h,z=abs(l[:,0]),l[:,1],l[:,2];cou=COU(P);co=1-cou;brin=bruit(l,9.,2,(2.4,2.4,.24))*co+bruit(P,7.,2,(2.4,.30,2.4))*cou;om=np.clip(.62+.10*bruit(P,.6,2)+.085*brin,0,1)
            c1=melange(un(b),un(a),om);c1=melange(c1,un(b*1.05),lisse(h,.09,.17)*lisse(x,.10,.03)*lisse(z,.20,.40)*co*.55)  # le chanfrein sombre
            c1=melange(c1,un(a*1.28),lisse(h,-.04,-.18)*lisse(z,-.05,.25)*co*.50);c1=melange(c1,un(a*1.35),np.exp(-((z-.905)/.050)**2)*lisse(h,.10,.0)*co*.42)  # dessous et tour du nez plus clairs
            c1=melange(c1,un(b*.60),lisse(z,.93,1.03)*co*.75);c1=melange(c1,un(rv(74,44,40)),lisse(h,-.070,-.105)*lisse(z,.50,.58)*co*.60);rug-=.30*lisse(h,-.070,-.105)*lisse(z,.50,.58)*co
            c1=melange(c1,un(rv(92,40,36)),GRIF(P,l)*co*.75)
            d2=((np.stack([abs(P[:,0]),P[:,1],P[:,2]],1)-OE)**2).sum(1);c1=melange(c1,un(b*.34),np.exp(-d2/.0125)*.90);c1=melange(c1,un(rv(70,22,18)),np.exp(-d2/.0042)*.62);rug-=.42*np.exp(-d2/.0050)
            sg=lisse(bruit(l,1.2,2,(1,1,.5),4),.1,1.1)*np.exp(-((h+.115)/.060)**2)*lisse(z,.50,.66)*co;c1=melange(c1,un(rv(70,14,11)),sg*.55);rug-=sg*.30
            oi=(x>.30)*lisse(N[:,2],-.35,-.75)*lisse(occ,.99,.80)*(P[:,1]>CR[1]-.30);c1=melange(c1,un(rv(112,76,64)),oi*.55)
            c1=c1*(1+.18*us-.30*cr)[:,None];return fini(c1,o,.80),np.clip(rug,.2,1),met
        else:c1=melange(un(b),un(a),np.clip(.60+.42*bruit(P,3.6,2,(1.6,.3,1.6))+.14*b1,0,1))
        ga=lisse(bruit(P,.95,2,dec=5),.6,1.2);c1=melange(c1,un(rv(74,46,40)),ga*.45);rug-=.12*ga
        c1=c1*(1+.4*us)[:,None]
    elif mat=='peau':
        c1=un(p['peau'])*(1+.12*bruit(P,1.6,3)+.14*bruit(P,3.4,2,(1,.25,1)))[:,None]
        if nom=='RightLowerLeg' or nom=='RightUpperLeg':fil=lisse(np.sin(P[:,1]*150+2*bruit(P,1.2)),.5,.85);c1=melange(c1*.62,un(p['jean']*2.3+.2),fil*.85)
        if nom=='UpperTorso':c1=melange(c1*.5,un(rv(110,14,10)),lisse(bruit(P,2.6,2),0,1.2)*.8)
        if nom=='RightLowerArm':c1=melange(c1,un(p['poil'][1]),lisse(bruit(P,2.8,2,(1,.22,1)),.2,1.2)*.55);c1=melange(c1,un(rv(80,14,10)),lisse(bruit(P,1.2,3,dec=9),.6,1.3)*.6)
        rug-=.2
    elif mat in('main','griffe'):
        c1=un(p['peau'] if mat=='main' else rv(28,22,20))*(1+.14*bruit(P,2.4,3))[:,None];y=lisse(P[:,1],-.95,-1.25);c1=melange(c1,un(p['peau']*.35),y*.75) if mat=='main' else c1;rug-=.15 if mat=='main' else .5
        if mat=='main':c1=melange(c1,un(rv(80,10,8)),lisse(bruit(P,1.8,2,dec=2),.7,1.5)*.7)
    elif mat=='bois':
        a,b=p['bois'];t=np.clip((P[:,1]-CR[1])/1.15,0,1);c1=melange(un(a*.75),un(b),np.clip(t**1.4*.9+.12*bruit(P,3,2,(1,.3,1))+us*.45-cr*.4,0,1));rug-=.25
        if p['mousse']:c1=melange(c1,un(rv(62,86,38)),lisse(bruit(P,1.3,3),.1,.7)*.85)
    elif mat=='chair':c1=un(rv(78,30,28))*(1+.16*b2)[:,None];rug-=.50
    elif mat=='langue':c1=un(rv(122,52,52))*(1+.30*b2)[:,None];rug-=.38
    elif mat=='dent':
        base_=lisse(occ,.75,.35);c1=melange(un(rv(206,190,150)),un(rv(104,66,42)),np.clip(.25*b1+.15+.75*base_,0,1)*.8);rug-=.5;o=o*.6+.4
    elif mat=='gueule':c1=melange(un(rv(112,34,34)),un(rv(8,2,3)),lisse(loc(P)[:,2],.55,.10))*(1+.3*b2)[:,None];rug-=.5
    elif mat=='orbite':c1=un(rv(12,6,6));rug-=.5
    elif mat=='truffe':c1=un(rv(40,31,30))*(1+.30*b2)[:,None];rug-=.38
    elif mat in('botte','ceinture','sangle','semelle'):
        c=dict(botte=rv(62,40,26),ceinture=rv(70,42,24),sangle=rv(56,36,24),semelle=rv(24,20,18))[mat];c1=un(c)*(1+.16*b1)[:,None];c1=melange(c1,un(c*2.1+.03),np.clip(us*.8+lisse(bruit(P,3,3),1.1,1.8)*.5,0,1)*.6);c1=c1*(1-.45*cr)[:,None];rug-=.30*(1-us)
        if mat=='botte':c1=melange(c1,un(rv(74,58,42)),lisse(P[:,1],-3.35,-3.6)*.6)
    elif mat in('boucle','bouton','fer'):
        c1=un(rv(128,122,116) if mat!='bouton' else rv(190,176,150))*(1+.10*b2)[:,None];met[:]=.85 if mat!='bouton' else 0;rug[:]=.42
        ro=lisse(bruit(P,1.8,4),.2,1.3)
        if mat=='fer':
            f_=lisse(-(P[:,1]-C0[1])*(1/GROS),.60,.70);c1=melange(c1*.42,un(rv(168,164,158)),np.clip(f_+us*.7,0,1));sg=lisse(bruit(P,1.2,3,(1,.5,1),8),-.2,.6)*lisse(-(P[:,1]-C0[1])*(1/GROS),.38,.62);c1=melange(c1,un(rv(74,8,7)),sg*.9);met=met*(1-sg)*(1-ro*.8);ro=ro*(1-sg)
        c1=melange(c1,un(rv(88,46,24)),ro*.7);rug+=ro*.3
    elif mat=='manche':c1=un(rv(96,60,34))*(1+.22*bruit(P,3,3,(1,1,.1)))[:,None];c1=melange(c1,un(rv(40,24,16)),lisse(bruit(P,.9,2),.3,1.5)*.6);rug-=.2
    else:c1=un(rv(255,0,255))
    c1=np.clip(c1*(o*(.62 if mat in('chemise','jean') else .80))[:,None],0,1)**.80*1.02
    return c1,np.clip(rug,.2,1),met
