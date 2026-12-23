from forge import *
import forge
MATS=forge.MATS
for m in('chemise','jean','ceinture','boucle','poil','peau','truffe','gueule','dent','orbite','bois','botte','griffe','bouton','main','semelle','fer','manche','lame','sangle'):MATS.setdefault(m,len(MATS))
I=MATS
H=[.42,-.62];G_=[.45,-1.95];CH=[.49,-3.2]
EP,CO,PO=V3(.96,1.36,.02),V3(1.20,.28,.08),V3(1.27,-.72,-.02)
plis=lambda P,f=1.,g=(1,1,1):(crete(P,.55*f,g)**2*1.0+crete(P,1.1*f,g,3)**3*.45-.45)
def lignes(P,a,b):a,b=V3(*a),V3(*b);return ((P-a)@(b-a))/float((b-a)@(b-a))
# --- la tête : un vrai museau, tourné vers l'avant et vers le bas
YEUX=[[.222,2.475,-.445],[-.222,2.475,-.445]];COUL=(1,.07,.02);RAY=.05
NEZ=V3(0,2.0,-1.26);crane=V3(0,2.46,-.2)
def paire(f):  # les deux côtés
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
dents=[]
for i in range(5):
    z=-1.13+i*.075;x=.095+i*.012;dents.append(('dent',paire(cap((x,2.03+.022*i,z),(x*.98,1.945+.022*i-(.075 if i==1 else 0),z-.012),.026 if i==1 else .022,.007)),0));
    if i<4:dents.append(('dent',paire(cap((x-.014,1.84+.022*i,z+.075),(x-.008,1.915+.022*i+(.05 if i==0 else 0),z+.065),.021,.007)),0))
tete=[('poil',ell((0,2.47,-.16),(.30,.30,.36)),0),
 ('poil',loft((0,2.44,-.22),(0,2.08,-1.2),[(0,.27,.26,.26),(.3,.225,.215,.2),(.6,.175,.18,.15),(.85,.162,.15,.125),(1,.15,.12,.10)],front=(0,1,0)),.16),
 ('poil',paire(ell((.17,2.33,-.40),(.12,.10,.24),rot(20,0,0))),.10),
 ('poil',paire(cap((.10,2.60,-.53),(.30,2.60,-.30),.062,.05)),.06),
 ('poil',cap((0,2.60,-.45),(0,2.25,-1.0),.09,.07),.10),
 ('-',paire(ell((.27,2.475,-.475),(.092,.060,.12),rot(0,-30,0))),.05),
 ('orbite',paire(ell((.205,2.475,-.40),(.09,.09,.09))),0),
 ('truffe',ell((0,2.075,-1.215),(.135,.10,.085)),.05),
 ('-',paire(ell((.075,2.075,-1.30),(.032,.040,.05),rot(0,-25,20))),.03),
 ('poil',loft((0,2.16,-.16),(0,1.835,-1.06),[(0,.23,.19,.16),(.4,.18,.12,.12),(.8,.13,.07,.08),(1,.095,.05,.055)],front=(0,1,0)),.05),
 ('-',loft((0,2.06,-.58),(0,1.935,-1.24),[(0,.10,.012,.012),(.3,.20,.032,.032),(1,.20,.062,.062)],front=(0,1,0)),.03),
 ('gueule',loft((0,2.08,-.40),(0,1.90,-1.05),[(0,.16,.09,.09),(1,.09,.03,.03)],front=(0,1,0)),.0)]+dents
oreille=loft((.27,2.60,-.10),(.86,2.70,-.06),[(0,.06,.05,.05),(.35,.135,.045,.05),(.65,.12,.035,.04),(1,.012,.012,.012)],front=(0,0,-1))
tete+=[('poil',paire(oreille),.05),('-',paire(loft((.36,2.62,-.17),(.80,2.69,-.12),[(0,.03,.02,.02),(.4,.085,.05,.05),(1,.01,.01,.01)],front=(0,0,-1))),.03)]
br=lambda *l:paire(chaine([x[:3] for x in l],[x[3] for x in l]))
tete+=[('bois',br((.13,2.68,-.18,.085),(.27,2.86,-.06,.075),(.62,3.02,.05,.066),(.98,3.22,.02,.06),(1.20,3.52,-.10,.05),(1.17,3.80,-.24,.034),(1.06,3.97,-.34,.008)),.05),
 ('bois',br((.27,2.87,-.07,.05),(.24,3.03,-.26,.04),(.29,3.22,-.36,.007)),.05),('bois',br((.60,3.02,.05,.05),(.58,3.25,-.05,.04),(.64,3.50,-.09,.007)),.05),
 ('bois',br((.97,3.21,.02,.05),(.88,3.46,.03,.04),(.92,3.76,.0,.007)),.05),('bois',br((1.19,3.50,-.09,.045),(1.36,3.68,-.04,.034),(1.42,3.92,-.05,.006)),.04),
 ('bois',br((.95,3.20,.02,.045),(1.18,3.18,.14,.034),(1.33,3.30,.22,.006)),.04),('bois',paire(ell((.135,2.70,-.18),(.105,.05,.105))),.02),
 ('poil',loft((0,2.42,.0),(0,1.62,.10),[(0,.26,.22,.26),(.5,.27,.27,.30),(1,.33,.30,.33)]),.14)]
def poils(P,g,f=2.2,a=.012):return a*(bruit(P,f,2,g))
GP=Dessin('gp_cerf.png',1444-900,486-480,[(1276,372,.222,2.475),(1384,372,-.222,2.475),(1335,448,0,2.15),(1335,470,0,2.07),(1335,497,0,1.98),(1335,560,0,1.80),(1306,470,.14,2.06),(1366,470,-.14,2.06),(1325,282,0,2.72),(1252,400,.27,2.36),(1408,400,-.27,2.36),(1165,280,.86,2.70),(1493,275,-.86,2.70),(1255,320,.36,2.62),(1402,320,-.36,2.62),(1328,340,0,2.56),(1300,440,.19,2.20),(1372,440,-.19,2.20)])
dev=lambda P,N:lisse(-N[:,2],.10,.50)*lisse(P[:,1],1.90,2.02)*lisse(P[:,2],.0,-.10)
def rt(P,m):
    r=np.zeros(len(P),'f4');q=m==I['poil']
    if q.any():
        p=P[q];r_=GP.relief(p)*lisse(p[:,2],-.1,-.25)*lisse(p[:,1],1.9,2.05)*.005;bas=lisse(p[:,1],2.25,1.95)*lisse(p[:,2],-.75,-.35);r[q]=poils(p,(1,1,.2),4.5,.009)+poils(p,(1,1,.3),2.2,.007)+bas*(.05*np.clip(bruit(p,2.6,2,(1.6,.24,1.6)),-1,2.4)+.02)+r_
        mus=lisse(p[:,2],-.62,-.85)*lisse(p[:,1],1.95,2.05);r[q]+=mus*.007*np.sin(p[:,2]*70+bruit(p,1)*1.)*lisse(p[:,1],2.12,2.2)  # le museau se plisse
    q=m==I['bois'];r[q]=.010*bruit(P[q],2.6,2,(1.,.5,1.))*lisse(P[q,1],3.9,3.1)
    q=m==I['truffe'];r[q]=.004*bruit(P[q],7)
    return r
# --- le torse : épaules larges, dos voûté, chemise ouverte et déchirée
def trous(P):  # accrocs de la chemise
    a=np.full(len(P),-9.,'f4')
    for c,l,w,an in(((.42,.62,-.45),.24,.045,35),((-.62,.95,-.3),.20,.04,-30),((-.25,.18,-.5),.16,.035,60),((.5,.8,.6),.36,.05,40),((-.3,1.0,.6),.34,.045,-50),((-.55,.35,.4),.22,.04,20)):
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
PIECES=[Piece('Head',tete,4600,.026,rt,warp=lambda P:np.stack([P[:,0],P[:,1]-np.clip(-P[:,2]-.5,0,2)*.10*-1,np.where(P[:,2]<-.45,-.45+(P[:,2]+.45)/.84,P[:,2])],1)),Piece('UpperTorso',torse,2100,.034,rc,mt),Piece('LowerTorso',bas,1000,.032,rb),
 Piece('RightUpperArm',haut,560,.026,rh,miroir='LeftUpperArm'),Piece('RightLowerArm',avant,380,.022,ra,miroir='LeftLowerArm'),Piece('RightHand',mains_,1000,.014,rm,miroir='LeftHand',marge=.05),
 Piece('RightUpperLeg',cuisse,460,.03,rj,mj,'LeftUpperLeg'),Piece('RightLowerLeg',mollet,600,.026,rj,mj,'LeftLowerLeg'),Piece('RightFoot',pied,520,.024,rp,miroir='LeftFoot'),Piece('Arme',arme,900,.018,rw)]
FIN={'Head':1.45,'UpperTorso':1.1,'RightHand':1.1,'LowerTorso':.9,'RightFoot':.8,'Arme':.9}
JOINTS={'taille':[0,-.12,0],'cou':[0,1.72,.05],'epauleD':[.92,1.36,.02],'epauleG':[-.92,1.36,.02],'coudeD':[1.2,.28,.08],'coudeG':[-1.2,.28,.08],'poignetD':[1.27,-.72,-.02],'poignetG':[-1.27,-.72,-.02],'hancheD':[.33,-.66,0],'hancheG':[-.33,-.66,0],'genouD':[.45,-1.95,-.01],'genouG':[-.45,-1.95,-.01],'chevilleD':[.49,-3.2,.04],'chevilleG':[-.49,-3.2,.04]}
# --- couleurs
rv=lambda r,g,b:(np.array([r,g,b],'f4')/255)
PAL=dict(chemise=(rv(140,26,24),rv(24,16,18),rv(170,60,50)),jean=rv(40,50,72),poil=(rv(176,122,80),rv(84,54,36)),bois=(rv(156,116,76),rv(240,220,184)),peau=rv(162,112,78),mousse=None)
SKINS={'cerf_cendre':dict(chemise=(rv(58,66,92),rv(20,20,28),rv(150,160,180)),poil=(rv(120,118,126),rv(58,56,64)),bois=(rv(96,94,98),rv(206,206,208)),jean=rv(48,50,58)),
 'cerf_vert':dict(chemise=(rv(30,82,46),rv(16,22,18),rv(160,170,120))),
 'cerf_blanc':dict(chemise=(rv(74,38,100),rv(22,16,30),rv(180,160,200)),poil=(rv(214,208,212),rv(134,124,134)),bois=(rv(150,140,140),rv(240,234,226)),peau=rv(180,160,160),jean=rv(46,44,62)),
 'cerf_noel':dict(chemise=(rv(24,78,50),rv(130,24,26),rv(226,220,200)),poil=(rv(128,86,54),rv(62,40,28))),
 'cerf_hante':dict(chemise=(rv(92,62,44),rv(30,26,22),rv(130,120,90)),poil=(rv(78,82,62),rv(34,38,30)),mousse=1,peau=rv(84,82,66)),
 'cerf_demon':dict(chemise=(rv(150,52,16),rv(18,12,12),rv(230,120,40)),poil=(rv(44,32,32),rv(16,11,12)),bois=(rv(34,24,24),rv(170,60,24)),peau=rv(52,36,34),jean=rv(30,28,34))}
YEUX_SKIN={'cerf_hante':(.7,1,.85),'cerf_blanc':(.75,.4,1),'cerf_demon':(1,.12,.02)}
def peindre(mat,P,N,cour,occ,nom,sk):
    p={**PAL,**SKINS.get(sk,{})};n=len(P);b1,b2=bruit(P,.8,3),bruit(P,4,2);o=(.40+.60*occ)*1.12;us=lisse(cour,.25,1.1);cr=lisse(-cour,.15,.9);rug=np.full(n,.85,'f4');met=np.zeros(n,'f4')
    un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0);sale=lisse(b1,.5,2.)
    if mat=='chemise':
        a,b,c=p['chemise']
        if 'Arm' in nom:t=lignes(P,EP,CO);u=(np.arctan2(P[:,0]-1.05,-P[:,2]))*.24;v=t*1.1
        else:u=P[:,0]+.25*np.sign(P[:,0])*np.clip(abs(P[:,2])-.0,0,1)*0;u=np.where(abs(P[:,0])>.72,np.sign(P[:,0])*.72+P[:,2],P[:,0]);v=P[:,1]
        w=.012*b1;e=.265;ta=lambda x:(lambda f:lisse(abs(f-.5),.27,.24))(((x+w)/e)%1);fi=lambda x:lisse(abs(((x+w)/e+.5)%1-.5),.035,.02)
        A,B=ta(u),ta(v);trame=.5+.5*np.sign(np.sin((u+v)*420));c1=un(a);c1=melange(c1,un(b),A*.62);c1=melange(c1,un(b),B*(.55+.12*trame));c1=melange(c1,un(c),np.maximum(fi(u),fi(v))*.42)
        c1=c1*(1+.10*b2*.5)[:,None];c1=melange(c1,un(rv(70,44,32)),sale*.40);
        if nom=='UpperTorso':e_=lisse(trous(P),-.45,0);c1=melange(c1,un(b*.7),e_*.6);sg=lisse(bruit(P,.9,3,dec=5),.9,1.7)*(P[:,2]<0);c1=melange(c1,un(rv(52,8,8)),sg*.75)
        c1=c1*(1+.35*us-.35*cr)[:,None]
    elif mat=='jean':
        j=p['jean'];c1=un(j)*(1+.16*np.sign(np.sin((P[:,0]+P[:,1]*1.0+P[:,2])*330))*.5+.10*b2)[:,None];del_=lisse(crete(P,.9),.55,.95)*.35+us*.6
        if nom!='LowerTorso':del_=del_+.5*np.exp(-((P[:,1]+1.75)/.5)**2)*lisse(P[:,2],.05,-.2);del_=del_+.8*lisse(genou(P),-.9,-.05)
        rv_=(P[:,1]<-2.89)*(nom=='RightLowerLeg');c1=melange(c1,un(j*1.9+.06),np.clip(del_+rv_*.9,0,1)*.62);c1=melange(c1,un(rv(50,38,28)),np.clip(sale*.5+lisse(P[:,1],-2.3,-3.1)*.45*(1-rv_),0,1))
        s=lisse(abs(cout(P)-.035),.008,.003)*(np.sin((P[:,1]+P[:,0])*170)>-.3) if nom=='LowerTorso' else lisse(abs(abs(P[:,2]-.02)-.03),.007,.003)*(P[:,0]>.45)*(np.sin(P[:,1]*170)>-.3);c1=melange(c1,un(rv(176,118,54)),s*.7);c1=c1*(1-.4*cr)[:,None]
    elif mat=='poil':
        a,b=p['poil'];g=(1,1,.25) if nom=='Head' else (1.6,.3,1.6);f=bruit(P,4.2 if nom=='Head' else 3.6,2,(1,1,.18) if nom=='Head' else g);c1=melange(un(b),un(a),np.clip(.60+.42*f+.14*b1,0,1))
        if nom=='Head':
            y,z=P[:,1],P[:,2];mu=lisse(z,-.78,-1.1);c1=melange(c1,un(b*.55),mu*.55);oe=np.exp(-((abs(P[:,0])-.24)**2+(y-2.47)**2+(z+.44)**2)/.016);c1=melange(c1,un(b*.18),np.clip(oe*1.1,0,1));go=lisse(y,2.02,1.85)*lisse(z,-.3,-.8);c1=melange(c1,un(a*1.5),go*.35)
            sg=lisse(bruit(P,1.3,3,(1,.5,1),4),-.1,.8)*np.exp(-((y-1.93)/.12)**2)*lisse(z,-.45,-.75);c1=melange(c1,un(rv(92,10,8)),sg*.85);rug-=sg*.45
            dedans=lisse(N[:,2],-.5,-.9)*lisse(abs(P[:,0]),.36,.42)*(y>2.5)*(y<2.8)*lisse(occ,.85,.6);c1=melange(c1,un(rv(120,78,66)),dedans*.6)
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
        a,b=p['bois'];t=np.clip((P[:,1]-2.8)/1.15,0,1);c1=melange(un(a*.75),un(b),np.clip(t**1.4*.9+.12*bruit(P,3,2,(1,.3,1))+us*.45-cr*.4,0,1));rug-=.25
        if p['mousse']:c1=melange(c1,un(rv(62,86,38)),lisse(bruit(P,1.3,3),.1,.7)*.85)
    elif mat=='dent':t=lisse(P[:,1],1.9,2.05);c1=melange(un(rv(214,196,150)),un(rv(110,64,40)),np.clip(.3*b1+.25,0,1)*.7);rug-=.5;o=o*.6+.4
    elif mat=='gueule':c1=un(rv(58,8,10))*(1+.3*b2)[:,None];rug-=.5
    elif mat=='orbite':c1=un(rv(12,6,6));rug-=.5
    elif mat=='truffe':c1=un(rv(26,20,20))*(1+.25*b2)[:,None];rug-=.55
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
    c1=np.clip(c1*(o*1.0)[:,None],0,1)**.74*1.02
    if nom=='Head' and mat=='poil':
        g=GP.coul(P);L=(g@np.array([.3,.6,.1],'f4'))[:,None];base=p['poil'][0];t=base/float(base@np.array([.3,.6,.1]));g=np.clip(L*1.75*(t*.55+g/np.maximum(L,.03)*.45*np.array([.93,1,1.04])),0,1)**.84;c1=melange(c1,g*(.7+.3*occ)[:,None],dev(P,N)*.9)
    return c1,np.clip(rug,.2,1),met
