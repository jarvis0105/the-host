from forge import *
import forge
MATS=forge.MATS;I=MATS
for m in('peau','gueule','dent','orbite','ongle','linge','langue'):MATS.setdefault(m,len(MATS))
YEUX=[[.135,2.552,-.322],[-.135,2.552,-.322]];COUL=(1,1,1);RAY=.047
def paire(f):
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
p_='peau'
# --- tête : crâne nu, mâchoire décrochée
BO=(0,2.165,-.36)
tete=[(p_,ell((0,2.62,-.02),(.305,.345,.37)),0),(p_,loft((0,2.60,-.10),(0,1.84,-.20),[(0,.285,.25,.24),(.35,.262,.28,.20),(.65,.250,.275,.15),(.9,.195,.225,.12),(1,.12,.16,.08)],ex=2.3,bouts=.06),.10),
 (p_,paire(ell((.215,2.42,-.24),(.075,.055,.10),rot(0,35,0))),.07),(p_,paire(cap((.045,2.625,-.375),(.225,2.705,-.265),.046,.026)),.05),(p_,cap((0,2.62,-.37),(0,2.44,-.42),.030,.045),.05),
 (p_,cap((0,1.88,-.30),(0,1.86,-.33),.075,.07),.06),
 ('-',paire(ell((.135,2.545,-.40),(.088,.082,.10))),.035),('orbite',paire(ell((.135,2.555,-.28),(.085,.085,.075))),0),('-',paire(ell((.028,2.415,-.455),(.016,.034,.05),rot(0,0,-12))),.012),
 (p_,ell((0,2.165,-.40),(.150,.262,.075)),.05),('-',ell((BO[0],BO[1],BO[2]-.08),(.118,.222,.26)),.025),('gueule',ell((0,2.17,-.16),(.15,.26,.13)),0),('langue',ell((0,2.01,-.30),(.060,.10,.09)),.02)]
import math
for k in range(-3,4):
    a=k*.34;x=.100*math.sin(a);c=math.cos(a);g=.016 if abs(k)==2 else 0;tete+=[('dent',cap((x,BO[1]+.225*c,-.425+.028*abs(k)),(x*.96,BO[1]+.225*c-.052-g,-.428+.028*abs(k)),.027,.017),0),('dent',cap((x,BO[1]-.222*c,-.410+.028*abs(k)),(x*.96,BO[1]-.222*c+.045+g,-.415+.028*abs(k)),.026,.016),0)]
tete+=[(p_,paire(coupe(ell((.315,2.46,-.02),(.035,.10,.062),rot(8,18,-6)),lambda P:.29-P[:,0])),.02),('-',paire(ell((.345,2.47,-.04),(.018,.055,.028))),.015),
 (p_,loft((0,2.46,.10),(0,1.70,.10),[(0,.20,.12,.22),(.4,.165,.15,.18),(.75,.19,.18,.20),(1,.28,.20,.24)],bouts=.08),.08),(p_,paire(cap((.17,2.36,.0),(.07,1.78,-.12),.040,.036)),.035),(p_,cap((0,2.02,-.04),(0,1.90,-.07),.05,.04),.05)]
GP=Dessin('gp_creature.png',345,484-480,[(847,242,.135,2.555),(963,225,-.135,2.555),(912,262,0,2.415),(920,298,0,2.392),(922,508,0,1.940),(866,400,.120,2.165),(974,395,-.120,2.165),(925,540,0,1.845),(888,86,0,2.965),(774,200,.300,2.62),(1003,190,-.300,2.62),(842,455,.205,2.05),(998,450,-.205,2.05),(905,170,0,2.70),(800,120,.22,2.86),(985,125,-.22,2.86),(790,320,.27,2.38),(1010,310,-.27,2.38)])
dev=lambda P,N:lisse(-N[:,2],.12,.50)*lisse(P[:,2],-.05,-.14)
def rt(P,m):
    r=np.zeros(len(P),'f4');q=np.isin(m,(I[p_],));p=P[q];x=abs(p[:,0]);r[q]=.0035*bruit(p,5,2)+.006*bruit(p,1.6,2);fr=lisse(p[:,1],2.68,2.74)*lisse(p[:,1],2.92,2.84)*(p[:,2]<-.1);r[q]+=.010*np.sin(p[:,1]*92+3*x+bruit(p,1.2))*fr
    d=np.hypot(x-.0,(p[:,1]-BO[1])*.62);j=lisse(d,.18,.21)*lisse(d,.30,.25)*(p[:,2]<-.16);r[q]+=.006*np.sin(d*75+bruit(p,1)*.8)*j;v=crete(p,1.5,dec=3);r[q]+=.006*lisse(v,.8,.97)*(p[:,1]>2.6);r[q]+=.0030*GP.relief(p)*lisse(p[:,2],-.22,-.32);return r
# --- torse : cage thoracique, ventre creux
torse=[(p_,loft((0,.42,0),(0,1.86,0),[(0,.295,.20,.21,0,0),(.16,.275,.165,.21,0,.02),(.32,.36,.235,.27,0,.02),(.55,.50,.33,.33,0,.0),(.75,.58,.33,.36,0,-.02),(.90,.52,.25,.32,0,-.03),(1,.26,.18,.24,0,-.03)],ex=2.15,bouts=.12),0),
 (p_,paire(cap((.05,1.66,-.27),(.66,1.80,-.10),.040,.046)),.05),(p_,paire(ell((.36,1.36,.30),(.20,.28,.07),rot(6,-14,12))),.07),(p_,paire(cap((.18,1.52,.33),(.62,1.74,.16),.036,.05)),.06),(p_,paire(ell((.66,1.70,.02),(.17,.16,.18))),.12),(p_,paire(ell((.27,1.42,-.28),(.22,.13,.08),rot(0,-14,10))),.08)]
def rc(P,m):
    x=abs(P[:,0]);y=P[:,1];z=P[:,2];av=lisse(z,.05,-.10);ar=1-av;cote=lisse(y,.78,.92)*lisse(y,1.52,1.40)
    f=(y+np.where(z<0,.55*x*x+.10*x,-.30*x))/.128;ri=np.cos(2*np.pi*f);r=.019*np.clip(ri+.25,-.7,1)*cote*lisse(x,.045,.12)*(av+ar*.7*lisse(x,.12,.2))
    r+=-.018*lisse(x,.035,.0)*av*cote;tr=lisse(y,.86,.74);r+=av*tr*(-.016*lisse(x,.028,0)-.014*lisse(abs(((y-.40)/.135)%1-.5),.36,.5)*lisse(x,.19,.13)-.014*lisse(abs(x-.18),.03,0))
    r+=ar*lisse(x,.075,.02)*(.028+.024*np.cos(y*2*np.pi/.105));r+=(1-cote)*.0075*np.sin(y*78+4*x*x+1.8*bruit(P,1.4,2))*lisse(y,.95,.75);return r+.0035*bruit(P,5,2)+.006*bruit(P,1.6,2)
bas=[(p_,loft((0,.62,0),(0,-.30,0),[(0,.27,.17,.20,0,.01),(.35,.32,.21,.23),(.6,.37,.24,.26),(.85,.33,.22,.24),(1,.20,.15,.18)],ex=2.1,bouts=.08),0),(p_,paire(cap((.16,.28,-.20),(.37,.44,-.06),.050,.066)),.05),(p_,paire(cap((.37,.44,-.04),(.24,.36,.18),.060,.05)),.06),(p_,cap((0,.45,.21),(0,.18,.24),.05,.05),.05),
 ]
def ml(P,m):m=m.copy();m[(P[:,1]<.13+.42*abs(P[:,0])+.02*bruit(P,1.5))]=I['linge'];return m
def rb(P,m):r=.0035*bruit(P,5,2)+.006*bruit(P,1.6,2);q=m==I['linge'];r[q]+=.018+.026*(crete(P[q],1.0,(1.3,.7,1.3))**2-.4);return r
# --- bras démesurés, noueux aux articulations
EP,CO,PO=V3(.78,1.68,.02),V3(1.05,.32,.10),V3(1.22,-1.28,-.06)
plisse=lambda P,y,l=.20:.009*np.sin((P[:,1]-y)*95+2.2*bruit(P,1.6,2)+3*P[:,0])*np.exp(-((P[:,1]-y)/l)**2)  # la peau qui plisse aux jointures
mus=lambda P,a=.010:a*bruit(P,2.0,2,(1,.16,1))+.0035*bruit(P,5,2)+.007*lisse(crete(P,1.2,(1,.4,1),7),.82,.97)
haut=[(p_,loft(EP+[-.03,.08,0],CO,[(-.03,.13,.14,.15),(.12,.165,.165,.17),(.4,.115,.125,.125),(.8,.088,.095,.10),(1.05,.10,.10,.11)],bouts=.08),0)]
avant=[(p_,loft(CO,PO,[(-.04,.105,.105,.115),(.05,.10,.105,.115),(.2,.115,.125,.115),(.6,.082,.095,.09),(.92,.070,.090,.085),(1.04,.075,.10,.095)],bouts=.05),0),(p_,ell(CO+[.03,.0,.06],(.095,.13,.10)),.05),(p_,ell(PO+[.05,.07,.03],(.045,.06,.05)),.04)]
def rav(P,m):t=((P-CO)@(PO-CO))/float((PO-CO)@(PO-CO));return mus(P)+plisse(P,.20)+plisse(P,-1.16,.15)-.014*lisse(abs(P[:,2]-.02),.03,0)*lisse(t,.1,.3)*lisse(t,1.,.8)*np.sign(P[:,0]-1.12)*(P[:,0]>1.0)*.8
D,G=main(PO,3.0,.052,(9,17,20),.15,.185,.50,.12,.75,-1,(1.,.66));mains_=[(p_ if a=='m' else 'ongle',b,c) for a,b,c in D]+G
mains_=[('ongle' if a=='griffe' else a,b,c) for a,b,c in mains_]
def rm(P,m):y=P[:,1]-PO[1];return .003*bruit(P,5,2)+(m==I[p_])*(.016*np.cos((P[:,2]-PO[2])*2*np.pi/.10)*lisse(y,-.44,-.30)*lisse(y,.02,-.10)*(P[:,0]>PO[0])+.004*np.sin(y*120)*lisse(y,-.4,-.5)*lisse(bruit(P,1.2),.2,.8))
hj,ge,cv=V3(.27,.10,.0),V3(.42,-1.50,-.05),V3(.50,-3.20,.06)
cuisse=[(p_,loft(hj,ge,[(-.06,.14,.15,.17),(.1,.165,.175,.185),(.45,.125,.14,.135),(.85,.095,.105,.105),(1.04,.11,.12,.11)],bouts=.08),0)]
mollet=[(p_,loft(ge,cv,[(-.05,.11,.115,.11),(.12,.10,.115,.11),(.3,.105,.105,.135,0,-.01),(.65,.075,.09,.085),(.95,.075,.085,.085),(1.03,.08,.09,.09)],bouts=.05),0),(p_,ell(ge+[0,.0,-.045],(.105,.125,.095)),.05),(p_,cap(ge+[0,-.15,-.09],cv+[0,.25,-.05],.045,.035),.05)]
pied=[(p_,loft((.50,-3.36,.22),(.56,-3.50,-.50),[(0,.10,.12,.14),(.18,.115,.22,.14),(.4,.105,.20,.12),(.75,.15,.10,.09),(1,.15,.05,.07)],front=(0,1,0),bouts=.05),0),(p_,cap((.50,-3.05,.06),(.50,-3.35,.05),.082,.10),.06),(p_,ell((.58,-3.2,.05),(.04,.05,.05)),.04)]
for i,(x,l,r_) in enumerate(((.43,.24,.052),(.50,.22,.042),(.565,.20,.039),(.625,.165,.036),(.68,.13,.034))):
    a=(x+.01,-3.53,-.42);b=(x+(x-.53)*.25,-3.50,-.44-l*.55);c=(x+(x-.53)*.35,-3.575,-.44-l);pied+=[(p_,cap(a,b,r_,r_),.03),(p_,cap(b,c,r_,r_*.85),.015),('ongle',ell((c[0],c[1]+r_*.5,c[2]-r_*.4),(r_*.6,r_*.4,r_*.6)),0)]
pied.append(('-',boite((.5,-3.94,-.2),(.6,.31,1.2),.0),.01))
PIECES=[Piece('Head',tete,4800,.0175,rt),Piece('UpperTorso',torse,2200,.026,rc),Piece('LowerTorso',bas,900,.024,rb,ml),Piece('RightUpperArm',haut,420,.022,lambda P,m:mus(P)+plisse(P,.40)+.6*plisse(P,1.35),miroir='LeftUpperArm'),Piece('RightLowerArm',avant,560,.02,rav,miroir='LeftLowerArm'),
 Piece('RightHand',mains_,1500,.0135,rm,miroir='LeftHand',marge=.05),Piece('RightUpperLeg',cuisse,420,.022,lambda P,m:mus(P)+plisse(P,-1.40)+.7*plisse(P,-.1),miroir='LeftUpperLeg'),Piece('RightLowerLeg',mollet,520,.02,lambda P,m:mus(P)+plisse(P,-1.60)+.8*plisse(P,-3.05,.15),miroir='LeftLowerLeg'),Piece('RightFoot',pied,900,.016,lambda P,m:.003*bruit(P,5,2),miroir='LeftFoot')]
FIN={'Head':1.7,'UpperTorso':1.15,'RightHand':.9,'RightFoot':.8}
JOINTS={'taille':[0,.50,0],'cou':[0,1.90,.05]}
for n,p in(('epaule',(.76,1.68,.02)),('coude',(1.05,.32,.10)),('poignet',(1.22,-1.28,-.06)),('hanche',(.27,.08,0)),('genou',(.42,-1.50,-.04)),('cheville',(.50,-3.20,.06))):JOINTS[n+'D'],JOINTS[n+'G']=list(p),[-p[0],p[1],p[2]]
d_=lambda P:np.hypot(P[:,0]/.125,(P[:,1]-BO[1])/.23)
def peindre(mat,P,N,cour,occ,nom,sk):
    n=len(P);b1,b2=bruit(P,.8,3),bruit(P,4,2);o=.24+.76*occ;us=lisse(cour,.15,1.0);cr=lisse(-cour,.30,1.2);rug=np.full(n,.6,'f4');met=np.zeros(n,'f4');un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0)
    if mat==p_:
        c1=un(rv(222,216,212))*(1+.06*b1+.05*b2)[:,None];c1=melange(c1,un(rv(170,160,162)),lisse(bruit(P,1.4,3,dec=2),.0,2.2)*.35);v=lisse(crete(P,1.5,(1,.7,1),3),.84,.97);c1=melange(c1,un(rv(86,66,92)),v*.6);c1=melange(c1,un(rv(150,96,92)),lisse(bruit(P,.9,3,dec=9),.5,1.9)*.45);c1=melange(c1,un(rv(150,146,120)),lisse(bruit(P,1.1,3,dec=12),.7,2.)*.4)
        ta=lisse(bruit(P,3.2,3,dec=6),1.7,2.6);c1=melange(c1,un(rv(110,70,62)),ta*.30);rug-=.16*lisse(bruit(P,1.2,2,dec=4),.0,1.6);c1=melange(c1,un(rv(236,230,226)),us*.55);c1=melange(c1,un(rv(92,62,60)),cr*.75)
        if nom=='RightHand':c1=melange(c1,un(rv(128,72,66)),lisse(P[:,1],-1.75,-2.7)*.6)
        if nom=='Head':
            d=np.hypot(abs(P[:,0])/.155,(P[:,1]-BO[1])/.265);b=lisse(d,1.12,.90)*(P[:,2]<-.2);c1=melange(c1,un(rv(118,40,38)),b*.75);e=np.exp(-((abs(P[:,0])-.135)**2+(P[:,1]-2.55)**2)/.011)*(P[:,2]<-.1);c1=melange(c1,un(rv(66,40,42)),np.clip(e*1.15,0,1)*.85);sg=lisse(bruit(P,1.6,2,(1.3,.35,1.3),5),.1,.9)*lisse(P[:,1],2.02,1.86)*(P[:,2]<-.1);c1=melange(c1,un(rv(80,10,10)),sg*.8)
            c1=melange(c1,un(rv(36,5,7)),lisse(d_(P),.98,.84)*(P[:,2]<-.1))
    elif mat in('gueule','langue'):c1=un(rv(46,6,8) if mat=='gueule' else rv(104,30,32))*(1+.2*b2)[:,None];c1=c1*(lisse(P[:,2],-.12,-.30)*.5+.1)[:,None];rug[:]=.35
    elif mat=='dent':c1=un(rv(206,190,150))*(1+.10*b2)[:,None];c1=melange(c1,un(rv(110,58,40)),lisse(abs(P[:,1]-BO[1]),.19,.225)*.7);rug[:]=.4;o=o*.5+.5
    elif mat=='orbite':c1=un(rv(20,10,12))
    elif mat=='ongle':c1=un(rv(66,48,44));rug[:]=.4
    else:c1=un(rv(104,92,82))*(1+.14*b1+.1*b2)[:,None];c1=melange(c1,un(rv(58,40,34)),np.clip(lisse(b1,.2,1.5)*.6+cr*.6,0,1));rug[:]=.95
    c1=fin(c1,o)
    if nom=='Head' and mat==p_:
        g=GP.coul(P);L=g@np.array([.3,.6,.1],'f4');g=np.clip((L[:,None]*.35+g*.65)*np.array([1.62,1.66,1.70],'f4'),0,1)**.86;c1=melange(c1,g*(.75+.25*occ)[:,None],dev(P,N))
    return c1,np.clip(rug,.2,1),met
