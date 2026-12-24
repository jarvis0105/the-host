from forge import *
import forge,os
B_=os.environ.get('VERSION')=='B'
MATS=forge.MATS;I=MATS
for m in('peau','gueule','dent','orbite','ongle','linge','langue'):MATS.setdefault(m,len(MATS))
YEUX=[[.135,2.552,-.322],[-.135,2.552,-.322]];COUL=(.66,.86,1);RAY=.047
def paire(f):
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
p_='peau'
# --- tête : crâne nu, mâchoire décrochée
BO=(0,2.165,-.36)
import math
OEC=V3(.128,2.560,-.292);NC=V3(.30,.02,-1);NC/=np.linalg.norm(NC);LC=V3(-1,-.24,0);LC=LC-NC*(LC@NC);LC/=np.linalg.norm(LC);RC_=np.stack([LC,np.cross(NC,LC),NC],1).astype('f4')
YEUX=[[float(x) for x in OEC],[-float(OEC[0]),float(OEC[1]),float(OEC[2])]];RAY=.060
YB,HB=2.020,.345  # la bouche : le milieu, la demi-hauteur
def bouche(o):
    w=.034+.092*o;h=HB*(.80+.20*o);f=ell((0,YB-.012*o,-.46),(w,h,.40));f.w,f.h=w,h;return f
def visage(ouvre):
    """ouvre : 0, une fente ; 1, un trou. Le crâne, les yeux, le menton : la même tête, toujours"""
    B=bouche(ouvre);w,h=B.w,B.h
    t=[(p_,ell((0,2.70,.02),(.262,.285,.345)),0),(p_,ell((0,2.80,.13),(.225,.20,.24)),.10),
     (p_,loft((0,2.66,-.06),(0,1.595,-.235),[(0,.250,.27,.24),(.18,.252,.285,.22),(.34,.238,.270,.17),(.55,.198,.235,.11),(.78,.150,.180,.075),(.93,.112,.140,.055),(1,.070,.10,.04)],ex=2.25,bouts=.07),.10),
     (p_,paire(ell((.196,2.400,-.215),(.066,.050,.095),rot(0,35,-14))),.05),  # la pommette
     (p_,paire(cap((.030,2.632,-.345),(.215,2.690,-.225),.040,.030)),.045),(p_,paire(cap((.048,2.50,-.345),(.045,2.60,-.34),.026,.026)),.04),(p_,cap((0,2.62,-.335),(0,2.445,-.395),.028,.036),.045),(p_,ell((0,2.430,-.392),(.050,.034,.045)),.03),
     ('-',paire(ell((.205,2.300,-.265),(.045,.11,.07),rot(0,30,-8))),.06),('-',paire(ell((.262,2.72,-.13),(.050,.10,.11))),.07),
     ('-',paire(ell(OEC+NC*.040,(.104,.086,.080),RC_)),.045),('orbite',paire(ell(OEC-NC*.040,(.084,.080,.05),RC_)),0),
     (p_,paire(ell(OEC,(.090,.078,.072),RC_)),.024),('-',paire(ell(OEC+NC*.075+V3(0,-.004,0),(.072,.041,.095),RC_)),.012),('orbite',paire(ell(OEC-NC*.014,(.066,.066,.058),RC_)),0),
     ('-',paire(ell((.022,2.415,-.432),(.013,.022,.030),rot(0,0,-14))),.008),
     (p_,paire(cap((.150,2.36,-.255),(.095,1.68,-.300),.030,.026)),.05),(p_,cap((0,1.640,-.285),(0,1.625,-.315),.070,.062),.06),
     (p_,ell((0,YB-.012*ouvre,-.352),(w+.036,h+.036,.075)),.045),('-',B,.016),('gueule',ell((0,YB-.02,-.02),(.115,.30,.06)),0)]
    y0=YB-.012*ouvre
    if ouvre>.3:t+=[('langue',chaine([(0,1.80,-.10),(.012,1.78,-.18),(.016,1.765,-.25)],[.050,.048,.030]),.02)]
    # deux gencives, des dents fines et de travers
    for k in range(-3,4):
        a=k*.36;x=w*.80*math.sin(a);c=math.cos(a);l=(.044,.082,.060,.118,.068,.090,.040)[k+3]*(.65+.35*ouvre);z=.013*abs(k)**.8-.012;tw=.010*((k*37)%5-2)/2
        # rien en haut : le créateur a fait retirer ces dents-là
        l*=.92;x*=.92;t+=[('langue',ell((x,y0-(h-.006)*c,-.350+z),(.020,.018,.022)),.012),('dent',chaine([(x,y0-(h-.004)*c,-.358+z),(x-tw*.4,y0-(h-.010)*c+l*.55,-.372+z),(x-tw,y0-(h-.012)*c+l,-.362+z)],[.0165,.0125,.0025]),0)]
    for s_,yy,l in ():
        q=math.sqrt(max(0,1-((yy-y0)/h)**2))*w*.97;t.append(('dent',cap((s_*q,yy,-.330),(s_*(q-l),yy+.008,-.345),.010,.0025),0))
    if ouvre>.3:
        for x,r in((.030,.0042),(-.042,.0034),(.004,.0028)):t+=[('dent',chaine([(x,y0+h*.86,-.350),(x*1.35+.006,y0+.02,-.318),(x*1.2,y0-h*.84,-.335)],[r*1.9,r,r*1.9]),.006)]  # la salive
    return t+[(p_,paire(coupe(ell((.268,2.505,.02),(.032,.088,.056),rot(8,18,-6)),lambda P:.245-P[:,0])),.02),('-',paire(ell((.294,2.512,.004),(.016,.050,.026))),.013),
     (p_,loft((0,2.50,.14),(0,1.70,.10),[(0,.19,.12,.20),(.4,.155,.13,.17),(.75,.18,.15,.19),(1,.28,.20,.24)],bouts=.08),.08),(p_,paire(cap((.16,2.36,.05),(.07,1.78,-.06),.036,.034)),.035)]
DEC=.06
tete,mi,crie=visage(0.),visage(.5),visage(1.)
def mo(o):
    B=bouche(o)
    def f(P,m):m=m.copy();m[(m==I[p_])&(B(P)<.0085)&(P[:,2]>-.388)]=I['gueule'];return m
    return f
def rt(P,m):
    r=np.zeros(len(P),'f4');q=m==I[p_];p=P[q];x=abs(p[:,0]);y=p[:,1];av=lisse(p[:,2],-.05,-.18)
    r[q]=.0030*bruit(p,5,2)+.005*bruit(p,1.6,2)
    fr=lisse(y,2.66,2.71)*lisse(y,2.92,2.82)*av;r[q]+=.0085*np.sin(y*96-5*x*x*8+bruit(p,1.0)*.9)*fr  # le front plissé
    r[q]+=.008*np.sin(x*150+bruit(p,1.4)*.8)*np.exp(-((y-2.635)/.045)**2)*lisse(x,.06,.03)*av  # entre les yeux
    tir=lisse(y,2.36,2.26)*lisse(y,1.62,1.74)*av*lisse(x,.075,.12);r[q]+=.0055*np.sin(np.arctan2(p[:,0],-(p[:,2]+.02))*27+1.9*bruit(p,1.2,2,(1,.22,1)))*tir*(.55+.45*bruit(p,1.1,1,(1,.4,1),4))  # les joues étirées
    d2=((np.stack([x,y,p[:,2]],1)-OEC)**2).sum(1)**.5;r[q]+=.0040*np.sin(d2*150+1.4*bruit(p,1.3))*lisse(d2,.095,.105)*lisse(d2,.165,.13)*av  # les cernes
    ve=lisse(crete(p,1.5,dec=3),.80,.97);r[q]+=.0065*ve*lisse(y,2.55,2.66)
    r[m==I[p_]]*=lisse(d2,.080,.125)
    q=m==I['gueule'];p=P[q];r[q]=.007*np.sin(p[:,2]*62+bruit(p,1.5)*.8)*lisse(p[:,2],-.36,-.30)+.004*bruit(p,3,2);return r
# --- torse : cage thoracique, ventre creux
torse=[(p_,loft((0,.42,0),(0,1.86,0),[(0,.245,.17,.18,0,0),(.16,.205,.115,.18,0,.02),(.32,.325,.225,.24,0,.02),(.55,.50,.36,.31,0,.0),(.75,.57,.32,.38,0,-.05),(.90,.52,.23,.38,0,-.05),(1,.26,.17,.27,0,-.03)],ex=2.15,bouts=.12),0),
 (p_,paire(chaine([(.05,1.03,-.345),(.17,.92,-.315),(.28,.86,-.20)],[.042,.040,.028])),.05),('-',ell((0,.66,-.35),(.23,.26,.17)),.14),  # l'arc des côtes, et le ventre qui rentre dessous
 (p_,paire(cap((.05,1.66,-.27),(.66,1.80,-.10),.040,.046)),.05),*[(p_,ell((0,1.02+.145*k,.335+.055*math.sin(k*.62)),(.040,.050,.060)),.045) for k in range(6)],(p_,ell((0,1.60,.20),(.40,.24,.24)),.12),(p_,paire(ell((.36,1.36,.30),(.20,.28,.07),rot(6,-14,12))),.07),(p_,paire(cap((.18,1.52,.33),(.62,1.74,.16),.036,.05)),.06),(p_,paire(ell((.66,1.70,.02),(.17,.16,.18))),.12),(p_,paire(ell((.27,1.42,-.28),(.22,.13,.08),rot(0,-14,10))),.08)]
def rc(P,m):
    x=abs(P[:,0]);y=P[:,1];z=P[:,2];av=lisse(z,.05,-.10);ar=1-av;cote=lisse(y,.78,.92)*lisse(y,1.52,1.40)
    f=(y+np.where(z<0,.55*x*x+.10*x,-.30*x))/.128;ri=np.cos(2*np.pi*f);r=.023*np.clip(ri+.25,-.7,1)*cote*lisse(x,.045,.12)*(av+ar*.7*lisse(x,.12,.2))
    r+=-.018*lisse(x,.035,.0)*av*cote;tr=lisse(y,.86,.74);r+=av*tr*(-.016*lisse(x,.028,0)-.014*lisse(abs(((y-.40)/.135)%1-.5),.36,.5)*lisse(x,.19,.13)-.014*lisse(abs(x-.18),.03,0))
    r+=ar*lisse(x,.075,.02)*(.028+.024*np.cos(y*2*np.pi/.105));r+=(1-cote)*.0075*np.sin(y*78+4*x*x+1.8*bruit(P,1.4,2))*lisse(y,.95,.75);return r+.0035*bruit(P,5,2)+.006*bruit(P,1.6,2)
bas=[(p_,loft((0,.62,0),(0,-.30,0),[(0,.225,.145,.17,0,.01),(.35,.285,.175,.20),(.6,.35,.22,.24),(.85,.32,.21,.23),(1,.20,.15,.18)],ex=2.1,bouts=.08),0),(p_,paire(cap((.16,.28,-.20),(.37,.44,-.06),.050,.066)),.05),(p_,paire(cap((.37,.44,-.04),(.24,.36,.18),.060,.05)),.06),(p_,cap((0,.45,.21),(0,.18,.24),.05,.05),.05),
 ]
def ml(P,m):m=m.copy();m[(P[:,1]<.13+.42*abs(P[:,0])+.02*bruit(P,1.5))]=I['linge'];return m
def rb(P,m):r=.0035*bruit(P,5,2)+.006*bruit(P,1.6,2);q=m==I['linge'];r[q]+=.018+.026*(crete(P[q],1.0,(1.3,.7,1.3))**2-.4);return r
# --- bras démesurés, noueux aux articulations
EP,CO,PO=V3(.78,1.68,.02),V3(1.05,.32,.10),V3(1.22,-1.28,-.06)
plisse=lambda P,y,l=.20:.009*np.sin((P[:,1]-y)*95+2.2*bruit(P,1.6,2)+3*P[:,0])*np.exp(-((P[:,1]-y)/l)**2)  # la peau qui plisse aux jointures
mus=lambda P,a=.015:a*bruit(P,2.0,2,(1,.16,1))+.0035*bruit(P,5,2)+.007*1.35*lisse(crete(P,1.2,(1,.4,1),7),.80,.96)
haut=[(p_,loft(EP+[-.03,.08,0],CO,[(-.03,.13,.14,.15),(.12,.155,.155,.16),(.4,.095,.105,.105),(.8,.074,.080,.085),(1.05,.10,.10,.11)],bouts=.08),0)]
avant=[(p_,loft(CO,PO,[(-.04,.105,.105,.115),(.05,.10,.105,.115),(.2,.102,.112,.102),(.6,.068,.080,.075),(.92,.064,.082,.078),(1.04,.075,.10,.095)],bouts=.05),0),(p_,ell(CO+[.03,.0,.06],(.095,.13,.10)),.05),(p_,ell(PO+[.05,.07,.03],(.045,.06,.05)),.04)]
def rav(P,m):t=((P-CO)@(PO-CO))/float((PO-CO)@(PO-CO));return mus(P)+plisse(P,.20)+plisse(P,-1.16,.15)-.014*lisse(abs(P[:,2]-.02),.03,0)*lisse(t,.1,.3)*lisse(t,1.,.8)*np.sign(P[:,0]-1.12)*(P[:,0]>1.0)*.8
D,G=main(PO,3.55,.050,(8,24,34),.20,.185,.50,.17,.95,-1,(1.,.58));mains_=[(p_ if a=='m' else 'ongle',b,c) for a,b,c in D]+G
mains_=[('ongle' if a=='griffe' else a,b,c) for a,b,c in mains_]
def rm(P,m):y=P[:,1]-PO[1];return .003*bruit(P,5,2)+(m==I[p_])*(.016*np.cos((P[:,2]-PO[2])*2*np.pi/.10)*lisse(y,-.44,-.30)*lisse(y,.02,-.10)*(P[:,0]>PO[0])+.004*np.sin(y*120)*lisse(y,-.4,-.5)*lisse(bruit(P,1.2),.2,.8))
hj,ge,cv=V3(.27,.10,.0),V3(.42,-1.50,-.05),V3(.50,-3.20,.06)
cuisse=[(p_,loft(hj,ge,[(-.06,.14,.15,.17),(.1,.155,.165,.175),(.45,.105,.120,.115),(.85,.082,.092,.092),(1.04,.11,.12,.11)],bouts=.08),0)]
mollet=[(p_,loft(ge,cv,[(-.05,.11,.115,.11),(.12,.10,.115,.11),(.3,.092,.092,.122,0,-.01),(.65,.064,.078,.074),(.95,.075,.085,.085),(1.03,.08,.09,.09)],bouts=.05),0),(p_,ell(ge+[0,.0,-.045],(.105,.125,.095)),.05),(p_,cap(ge+[0,-.15,-.09],cv+[0,.25,-.05],.045,.035),.05)]
pied=[(p_,loft((.50,-3.36,.22),(.56,-3.50,-.50),[(0,.10,.12,.14),(.18,.115,.22,.14),(.4,.105,.20,.12),(.75,.15,.10,.09),(1,.15,.05,.07)],front=(0,1,0),bouts=.05),0),(p_,cap((.50,-3.05,.06),(.50,-3.35,.05),.082,.10),.06),(p_,ell((.58,-3.2,.05),(.04,.05,.05)),.04)]
for i,(x,l,r_) in enumerate(((.43,.24,.052),(.50,.22,.042),(.565,.20,.039),(.625,.165,.036),(.68,.13,.034))):
    a=(x+.01,-3.53,-.42);b=(x+(x-.53)*.25,-3.50,-.44-l*.55);c=(x+(x-.53)*.35,-3.575,-.44-l);pied+=[(p_,cap(a,b,r_,r_),.03),(p_,cap(b,c,r_,r_*.85),.015),('ongle',ell((c[0],c[1]+r_*.5,c[2]-r_*.4),(r_*.6,r_*.4,r_*.6)),0)]
pied.append(('-',boite((.5,-3.94,-.2),(.6,.31,1.2),.0),.01))
PIECES=[Piece('Head',tete,8000,.0135,rt,mo(0.)),Piece('Mi',mi,7600,.0135,rt,mo(.5)),Piece('Cri',crie,8200,.0135,rt,mo(1.)),Piece('UpperTorso',torse,2200,.026,rc),Piece('LowerTorso',bas,900,.024,rb,ml),Piece('RightUpperArm',haut,420,.022,lambda P,m:mus(P)+plisse(P,.40)+.6*plisse(P,1.35),miroir='LeftUpperArm'),Piece('RightLowerArm',avant,560,.02,rav,miroir='LeftLowerArm'),
 Piece('RightHand',mains_,1500,.0135,rm,miroir='LeftHand',marge=.05),Piece('RightUpperLeg',cuisse,420,.022,lambda P,m:mus(P)+plisse(P,-1.40)+.7*plisse(P,-.1),miroir='LeftUpperLeg'),Piece('RightLowerLeg',mollet,520,.02,lambda P,m:mus(P)+plisse(P,-1.60)+.8*plisse(P,-3.05,.15),miroir='LeftLowerLeg'),Piece('RightFoot',pied,900,.016,lambda P,m:.003*bruit(P,5,2),miroir='LeftFoot')]
FIN={'Head':1.55,'Mi':1.3,'Cri':1.55,'UpperTorso':1.15,'RightHand':.9,'RightFoot':.8}
JOINTS={'taille':[0,.50,0],'cou':[0,1.90,.05]}
for n,p in(('epaule',(.76,1.68,.02)),('coude',(1.05,.32,.10)),('poignet',(1.22,-1.28,-.06)),('hanche',(.27,.08,0)),('genou',(.42,-1.50,-.04)),('cheville',(.50,-3.20,.06))):JOINTS[n+'D'],JOINTS[n+'G']=list(p),[-p[0],p[1],p[2]]
d_=lambda P:np.hypot(P[:,0]/.125,(P[:,1]-BO[1])/.23)
def peindre(mat,P,N,cour,occ,nom,sk):
    n=len(P);b1,b2=bruit(P,.8,3),bruit(P,4,2);o=(.34+.66*occ)*1.16;us=lisse(cour,.15,1.0);cr=lisse(-cour,.30,1.2);rug=np.full(n,.6,'f4');met=np.zeros(n,'f4');un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0)
    if mat==p_:
        c1=un(rv(188,178,156))*(1+.05*b1+.04*b2)[:,None];c1=melange(c1,un(rv(158,156,150)),lisse(bruit(P,1.4,3,dec=2),.0,2.2)*.35);rug-=.17;v=lisse(crete(P,1.5,(1,.7,1),3),.84,.97);c1=melange(c1,un(rv(86,66,92)),v*.6);c1=melange(c1,un(rv(150,96,92)),lisse(bruit(P,.9,3,dec=9),.5,1.9)*.45);c1=melange(c1,un(rv(150,146,120)),lisse(bruit(P,1.1,3,dec=12),.7,2.)*.4)
        ta=lisse(bruit(P,3.2,3,dec=6),1.7,2.6);c1=melange(c1,un(rv(130,86,80)),ta*.26);rug-=.16*lisse(bruit(P,1.2,2,dec=4),.0,1.6);c1=melange(c1,un(rv(214,200,180)),us*.45);c1=melange(c1,un(rv(112,80,80)),cr*.62)
        if nom in('RightHand','RightLowerArm'):  # trempées jusqu'au poignet dans quelque chose qui a séché ; des coulures remontent vers le coude
            y=P[:,1]+.34*bruit(P,1.3,3,(1.6,.35,1.6),14);s1=lisse(y,-.55,-1.35);c1=melange(c1,un(rv(74,20,20)),s1*.85);c1=melange(c1,un(rv(20,9,10)),lisse(y,-1.0,-1.75)*.93);rug-=.12*s1
        if nom in forge.TETES:
            o_=dict(Head=0.,Mi=.5,Cri=1.)[nom];av=(P[:,2]<-.12);db=bouche(o_)(P);c1=melange(c1,un(rv(150,62,58)),lisse(db,.075,.012)*av*.75);c1=melange(c1,un(rv(104,20,22)),lisse(db,.030,.006)*av*.85);rug-=.22*lisse(db,.05,.01)*av
            d2=((np.stack([abs(P[:,0]),P[:,1],P[:,2]],1)-OEC)**2).sum(1);c1=melange(c1,un(rv(142,30,34)),np.exp(-d2/.020)*.80);c1=melange(c1,un(rv(34,18,24)),np.exp(-d2/.0082)*.85)
            sg=lisse(bruit(P,1.6,2,(1.5,.30,1.5),5),.2,1.)*lisse(P[:,1],1.95,1.72)*av;c1=melange(c1,un(rv(84,10,10)),sg*.8)
            ve=lisse(crete(P,1.5,dec=3),.80,.95)*lisse(P[:,1],2.52,2.62);c1=melange(c1,un(rv(96,66,98)),ve*.5)
    elif mat in('gueule','langue'):c1=(melange(un(rv(112,26,28)),un(rv(16,3,5)),lisse(P[:,2],-.38,-.08)) if mat=='gueule' else un(rv(130,44,46)))*(1+.2*b2)[:,None];rug[:]=.35
    elif mat=='dent':c1=un(rv(226,212,176))*(1+.10*b2)[:,None];c1=melange(c1,un(rv(110,58,40)),lisse(abs(P[:,1]-YB),.325,.37)*.6);rug[:]=.4;o=o*.5+.5
    elif mat=='orbite':c1=un(rv(20,10,12))
    elif mat=='ongle':c1=un(rv(66,48,44));rug[:]=.4
    else:c1=un(rv(104,92,82))*(1+.14*b1+.1*b2)[:,None];c1=melange(c1,un(rv(58,40,34)),np.clip(lisse(b1,.2,1.5)*.6+cr*.6,0,1));rug[:]=.95
    c1=fin(c1,o)
    return c1,np.clip(rug,.2,1),met

if B_:  # tordue : le crâne coulé d'un côté, une épaule montée, un bras bien plus long et plus épais que l'autre
    def plie(P):
        q=P.copy();h=lisse(P[:,1],1.9,2.9);q[:,0]=P[:,0]-.13*h-.05*np.sin(P[:,1]*3.2)*h;q[:,1]=P[:,1]+.20*P[:,0]*h;return q
    for p in PIECES[:3]:p.warp=plie;p.marge=.28
    YEUX=[[.255,2.500,-.322],[-.012,2.555,-.322]]
    def bosse(P):
        q=P.copy();h=lisse(P[:,1],.5,1.7);q[:,1]=P[:,1]-.17*np.clip(-P[:,0]+.1,0,1)*h;q[:,0]=P[:,0]-.07*h;return q
    PIECES[3].warp=bosse;PIECES[3].marge=.3
    k_=1.26;E2,C2,P2=V3(.80,1.86,.02),V3(1.20,.12,.16),V3(1.34,-1.72,-.10)
    g_=lambda t:[tuple([x[0]]+[v*k_ for v in x[1:4]]+list(x[4:])) for x in t]
    h2=[(p_,loft(E2+[-.03,.08,0],C2,g_([(-.03,.13,.14,.15),(.12,.175,.175,.18),(.4,.12,.13,.13),(.8,.088,.095,.10),(1.05,.10,.10,.11)]),bouts=.08),0),(p_,ell((.92,1.40,.10),(.13,.20,.14)),.08)]
    a2=[(p_,loft(C2,P2,g_([(-.04,.105,.105,.115),(.05,.10,.105,.115),(.2,.125,.135,.125),(.6,.085,.098,.093),(.92,.070,.090,.085),(1.04,.075,.10,.095)]),bouts=.05),0),(p_,ell(C2+[.04,.0,.08],(.12,.16,.13)),.05)]
    D2,G2=main(P2,4.3,.060,(10,20,26),.24,.22,.60,.20,1.1,-1,(1.,.6));m2=[(p_ if a=='m' else 'ongle',b,c) for a,b,c in D2+G2]
    for p in PIECES:
        if p.nom in('RightUpperArm','RightLowerArm','RightHand'):p.miroir=None
    PIECES+=[gauche(Piece('RightUpperArm',h2,460,.022,lambda P,m:mus(P)+plisse(P,.2),miroir='LeftUpperArm')),gauche(Piece('RightLowerArm',a2,620,.02,lambda P,m:mus(P)+plisse(P,0.),miroir='LeftLowerArm')),gauche(Piece('RightHand',m2,1500,.0145,lambda P,m:.003*bruit(P,5,2),miroir='LeftHand',marge=.05))]
    JOINTS.update(epauleG=[-.78,1.86,.02],coudeG=[-1.2,.12,.16],poignetG=[-1.34,-1.72,-.10])
