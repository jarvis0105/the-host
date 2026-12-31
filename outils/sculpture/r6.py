# r6.py [commun peste rodeur feu operateur voyou] : les voleurs en personnages Roblox R6 (six blocs, membres rigides), habillés → modeles/monstres/survivant.glb, pbr_<couleur>.glb, tenue_<nom>.glb.
# Demande du créateur, 31 décembre 2026 : plus de corps humain sculpté. Mêmes outils de taille et de peinture que survivant.py et tenues.py, qui ne servent plus que de boîte à outils.
# Cotes de Roblox : buste 2 x 2 x 1, membres 1 x 2 x 1, tête 1,2 ; racine à 0, sol à -3, -Z devant. Un membre entier tient à son os du haut (UpperArm, UpperLeg) ; le jeu raidit coudes et genoux (CONFIG.raidir).
# APERCU=x.png python3 r6.py : la planche (TOUR=180 : de dos), sans rien refaire.
import sys,os,math,json,bpy,numpy as np
import survivant as S,tenues as U
from survivant import *
from tenues import T
MM=os.path.join(ICI,'..','..','modeles','monstres');TMP='/tmp/r6';os.makedirs(TMP,exist_ok=True)
S.AG,S.BRAS=1.,0.;S.reduite=lambda q:(q['v'],q['n'])
X=lambda P:np.abs(P[...,0]);Y=lambda P:P[...,1];Z=lambda P:P[...,2];M=lambda *a:np.maximum.reduce([np.broadcast_to(q,np.broadcast(*a).shape) for q in a]) if len(a)>1 else a[0];m_=lambda *a:np.minimum.reduce(a)
def bl(c,h,k=.07): # un bloc aux arêtes adoucies
    c,h=V(*c),V(*h)-k
    def f(P):q=np.abs(P-c)-h;return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-k
    return f
def cy(y0,y1,r,k=.2,dz=1.): # la tête classique : un cylindre aux bords ronds
    def f(P):a=np.hypot(P[...,0],Z(P)*dz)-(r-k);b=np.abs(Y(P)-(y0+y1)/2)-((y1-y0)/2-k);return np.hypot(np.maximum(a,0),np.maximum(b,0))+np.minimum(np.maximum(a,b),0)-k
    return f
e=lambda f,k:(lambda P:f(P)-k)
coupe=lambda f,a,b:(lambda P:M(f(P),a-Y(P),Y(P)-b))
def plaq(f,x,y,w,h,ep,s=-1,rab=True): # une poche sur f, devant (s=-1) ou derrière
    def g(P):
        q=M(f(P)-ep,np.abs(P[...,0]-x)-w,np.abs(Y(P)-y)-h,.1-Z(P)*s)
        return q if not rab else m_(q,M(f(P)-ep-.025,np.abs(P[...,0]-x)-w-.02,np.abs(Y(P)-y-h*.68)-h*.36,.1-Z(P)*s))
    return g
def cote(f,y,z,h,l,ep):return lambda P:M(f(P)-ep,np.abs(Y(P)-y)-h,np.abs(Z(P)-z)-l,1.55-P[...,0] if y>-1 else .55-P[...,0]) # sur le flanc d'un membre
TORSE,BRAS_,JAMBE,TETE_=bl((0,0,0),(1,1,.5)),bl((1.5,0,0),(.49,1,.49)),bl((.5,-2,0),(.485,1,.485)),cy(1.0,2.2,.6)
A='UpperTorso_';Bx=((-1.35,-1.3,-.95),(1.35,1.5,.95))
def ceinture(ep=.05,y=-.80,h=.085,L=((-.62,.15),(.62,.15)),zone='Ceinture'):
    T(A+'Corps',zone,lambda P:M(TORSE(P)-ep,np.abs(Y(P)-y)-h),*Bx,.034,150);T(A+'Corps','Metal',lambda P:M(np.abs(bl((0,y,-.56),(.15,.115,.05),.02)(P)+.0)-.0,0*Y(P)-1) if 0 else moins(.01,bl((0,y,-.56),(.16,.12,.05),.02)(P),bl((0,y,-.62),(.095,.06,.05),.01)(P)),(-.25,y-.2,-.7),(.25,y+.2,-.45),.016,90)
    for x,w in L:T(A+'Corps','Etui',lambda P,x=x,w=w:m_(bl((x,y-.03,-.60),(w,.15,.10),.03)(P),bl((x,y+.07,-.61),(w+.015,.07,.115),.025)(P)),(x-.3,y-.3,-.8),(x+.3,y+.25,-.42),.022,90)
def bassin(zone='Pantalon'):T('LowerTorso_Corps',zone,bl((0,-1.0,0),(.93,.34,.44)),(-1.1,-1.5,-.6),(1.1,-.5,.6),.036,90)
def bras(zone='Veste',ep=0.,gant=-.52,det=(),n=150,revers=True):
    f=e(BRAS_,ep);T('RightUpperArm_Corps',zone,coupe(f,gant-.1,2),(.8,gant-.3,-.75),(2.2,1.2,.75),.032,n,det)
    if revers:T('RightUpperArm_Corps',zone,lambda P:M(f(P)-.035,np.abs(Y(P)-gant-.05)-.06),(.8,gant-.2,-.75),(2.2,gant+.25,.75),.03,90)
def gant(zone='Gant',haut=-.50,ep=.0):T('RightUpperArm_Corps',zone,coupe(e(BRAS_,ep),-2,haut),(.8,-1.2,-.7),(2.2,haut+.15,.7),.03,130,(('Doigts',lambda P:M(BRAS_(P)-ep-.001,np.minimum(np.abs(np.abs(P[...,0]-1.5)-.245),np.abs(P[...,0]-1.5))-.014,Y(P)+.62,.2-np.abs(Z(P)))),))
def jambe(zone='Pantalon',ep=0.,botte=-2.36,det=(),n=150,poche=None):
    f=e(JAMBE,ep);T('RightUpperLeg_Corps',zone,coupe(f,botte-.1,0),(-.15,botte-.3,-.75),(1.2,-.8,.75),.032,n,det)
    if poche:T('RightUpperLeg_Corps',poche,lambda P:m_(cote(f,-1.62,0,.24,.24,.05)(P),cote(f,-1.45,0,.08,.26,.075)(P)),(.5,-2.0,-.4),(1.3,-1.2,.4),.028,70)
def botte(haut=-2.32,zone='Botte',sem='Semelle',ep=.03,bout=.13):
    f=lambda P:uni(.05,coupe(e(JAMBE,ep),-2.9,haut)(P),bl((.5,-2.72,-.12),(.50,.20,.50+bout-.0),.12)(P));T('RightUpperLeg_Corps',zone,lambda P:M(f(P),-2.9-Y(P)),(-.15,-3.05,-1.0),(1.2,haut+.15,.75),.03,230,(('Lacets',lambda P:M(f(P)-.004,np.abs(P[...,0]-.5)-.17,Z(P)+.3,np.abs(np.mod(Y(P)-haut,.115)-.057)-.019,Y(P)-haut+.05,-2.62-Y(P))),))
    T('RightUpperLeg_Corps',sem,lambda P:M(bl((.5,-2.9,-.06),(.525,.10,.555+bout*.62),.05)(P),-3-Y(P)),(-.15,-3.1,-1.0),(1.2,-2.7,.75),.03,90)
def col(zone='Col',h=1.10):T(A+'Corps',zone,lambda P:M(moins(.02,bl((0,.92,0),(.74,h-.92,.52),.08)(P),bl((0,1.1,0),(.60,.12,.40),.05)(P)),.8-Y(P)),(-.9,.7,-.7),(.9,1.3,.7),.03,190)
def yeux(f,dx=.17,y=1.63,mechant=0.): # des yeux ovales tout simples, comme sur un visage Roblox
    return (('Oeil',lambda P:M(f(P)-.004,(np.hypot((X(P)-dx)/.052,(Y(P)-y)/.105)-1)*.05,Z(P)+.1)),)
def tete_nue():
    visage=yeux(TETE_)+(('Trait',lambda P:M(TETE_(P)-.004,m_(M(np.abs(Y(P)-1.385-.10*P[...,0]**2*4)-.016,X(P)-.155),M(np.abs(Y(P)-1.815-.10*(X(P)-.17))-.019,np.abs(X(P)-.18)-.082)),Z(P)+.1)),)
    T('Head_Corps','Chair',TETE_,(-.8,.8,-.8),(.8,2.4,.8),.03,420,visage);bonnet()
def bonnet(nom='Head_Corps',zone='Bonnet',bas=1.86):
    g=cy(1.35,2.33,.665,.26)
    T(nom,zone,lambda P:M(g(P),bas-Y(P)),(-.9,bas-.1,-.9),(.9,2.5,.9),.03,240);T(nom,zone+'B',lambda P:M(cy(1.2,2.5,.715,.05)(P),np.abs(Y(P)-bas-.075)-.095+.0*Y(P)),(-.9,bas-.2,-.9),(.9,bas+.3,.9),.028,190)
def cagoule(y=1.63,h=.115,l=.36,nom='Head_Masque',bouche=False):
    f=e(TETE_,.02);fen=lambda P:M(f(P)-.003,bl((0,y,-.6),(l,h,.5),.09)(P));d=[('Chair',fen)]+[(n,(lambda P,g=g:M(g(P)-.02,np.abs(Y(P)-y)-h+.012))) for n,g in yeux(f,.17,y)]
    T(nom,'Masque',f,(-.8,.8,-.8),(.8,2.4,.8),.03,430,tuple(d))
# ---- la tenue de tous : bleu de travail, harnais, ceinture ; et ce qui distingue les couleurs : une écharpe (Laine), une bandoulière et des épaulières (Cuir), une capuche rabattue (Long)
def commun():
    p=lambda P:m_(plaq(TORSE,.47,.36,.25,.20,.04)(P),plaq(TORSE,-.47,.36,.25,.20,.04)(P))
    T(A+'Corps','Veste',lambda P:m_(TORSE(P),p(P)),*Bx,.034,420,(('Patte',lambda P:M(TORSE(P)-.004,X(P)-.075,Z(P)+.1)),('Fermeture',lambda P:M(TORSE(P)-.005,X(P)-.016,Z(P)+.1))));col();ceinture()
    s=lambda P:M(TORSE(P)-.075,np.abs(X(P)-.80)-.075);T(A+'Harnache','Harnais',lambda P:m_(s(P),M(TORSE(P)-.07,np.abs(Y(P)-.02)-.05,X(P)-.84)),*Bx,.032,330);T(A+'Harnache','Metal',lambda P:bl((.80,.02,-.59),(.10,.075,.03),.015)(np.stack([X(P),Y(P),Z(P)],-1)),(-1,-.2,-.7),(1,.2,-.5),.02,60)
    T(A+'Harnache','Lampe',bl((-.80,.52,-.64),(.095,.15,.085),.025),(-1,.3,-.8),(-.6,.75,-.5),.02,60,(('Verre',lambda P:M(np.hypot(P[...,0]+.80,Y(P)-.57)-.055,Z(P)+.70)),))
    bassin();bras();gant();jambe(poche='Poche',det=(('Renfort',lambda P:M(JAMBE(P)-.004,np.abs(P[...,0]-.5)-.33,np.abs(Y(P)+1.98)-.25,Z(P)+.1)),));botte();tete_nue()
    # Laine : l'écharpe et son pan
    T(A+'Laine','Laine',lambda P:uni(.03,M(np.hypot(np.hypot(P[...,0]*.96,Z(P)*1.12)-.62,(Y(P)-1.05)*.95)-.155,0*Y(P)-1)-.012*np.sin(np.arctan2(Z(P),P[...,0])*18+Y(P)*14),bl((.30,.62,-.585),(.155,.36,.06),.05)(P),bl((.30,.98,-.60),(.18,.12,.13),.07)(P)),(-.95,.15,-.95),(.95,1.35,.9),.032,430,(('Raies',lambda P:M(bl((.30,.62,-.585),(.17,.38,.09),.05)(P),np.abs(np.abs(Y(P)-.42)-.06)-.02)),))
    # Cuir : la bandoulière à étuis, et deux épaulières
    di=lambda P:(Y(P)-.05-.78*P[...,0])*.79;T(A+'Cuir','Cuir',lambda P:M(TORSE(P)-.105,np.abs(di(P))-.10),*Bx,.034,200,(('Metal',lambda P:M(np.abs(np.abs(di(P))-.075)-.008,0*Y(P)-1)),))
    for x in(-.42,.0,.42):T(A+'Cuir','Etui',lambda P,x=x:bl((x,.05+.78*x,-.66),(.12,.13,.07),.03)(P),(x-.25,-.2+.78*x-.1,-.8),(x+.25,.3+.78*x+.1,-.5),.022,50)
    T('RightUpperArm_Cuir','Cuir',lambda P:M(m_(M(BRAS_(P)-.07,.70-Y(P)),M(BRAS_(P)-.045,.46-Y(P))),1.12-P[...,0]),(.95,.3,-.75),(2.2,1.25,.75),.032,120)
    # Long : la capuche rabattue
    T(A+'Long','Capuche',lambda P:moins(.05,uni(.10,bl((0,.96,.52),(.60,.20,.26),.16)(P),bl((0,.70,.58),(.40,.28,.12),.10)(P)),bl((0,1.16,.42),(.44,.14,.26),.10)(P))-.012*plis(P,2.6,1.1),(-.8,.2,.0),(.8,1.35,1.0),.034,300);T(A+'Long','Capuche',lambda P:M(np.hypot(np.hypot(P[...,0]*.90,Z(P)*1.18)-.62,(Y(P)-1.02))-.10,0*Y(P)-1),(-.9,.85,-.8),(.9,1.2,.8),.032,230)
# ---- les six tenues
def feu():
    J=e(TORSE,.03);p=lambda P:m_(plaq(J,.48,-.42,.27,.18,.05)(P),plaq(J,-.48,-.42,.27,.18,.05)(P),plaq(J,.50,.50,.19,.20,.06)(P))
    T(A+'Corps','Veste',lambda P:m_(J(P),p(P)),(-1.4,-1.35,-1),(1.4,1.5,1),.034,460,(('Patte',lambda P:M(J(P)-.004,X(P)-.10,Z(P)+.1)),('Metal',lambda P:M(J(P)-.005,X(P)-.085,m_(*[np.abs(Y(P)-h) for h in(.70,.42,-.16,-.44)])-.026,Z(P)+.1))));col('Col',1.17);ceinture(.085,L=((-.55,.14),(.55,.14)))
    T(A+'Harnache','Harnais',lambda P:M(TORSE(P)-.10,np.abs(X(P)-.76)-.07),*Bx,.032,260);T(A+'Bouteille','Bouteille',lambda P:m_(cap(P,(0,-.42,.80),(0,.62,.80),.235,.235),),(-.4,-.8,.4),(.4,1.0,1.2),.03,210,(('Jaune',lambda P:np.abs(Y(P)-.35)-.05),));T(A+'Bouteille','Metal',lambda P:m_(cap(P,(0,.85,.80),(0,.96,.80),.07,.06),bl((0,.1,.57),(.34,.62,.05),.02)(P)),(-.45,-.6,.45),(.45,1.1,.95),.026,120)
    T(A+'Harnache','Lampe',bl((-.76,.56,-.66),(.10,.17,.09),.025),(-1,.3,-.85),(-.55,.8,-.5),.02,60,(('Verre',lambda P:M(np.hypot(P[...,0]+.76,Y(P)-.62)-.06,Z(P)+.73)),))
    bassin();bras(ep=.02);gant(ep=.01);jambe(ep=.015,poche='PocheP',det=(('Genou',lambda P:M(JAMBE(P)-.02,np.abs(P[...,0]-.5)-.32,np.abs(Y(P)+1.98)-.22,Z(P)+.1)),));botte(-2.45,ep=.05)
    f=e(TETE_,.02);T('Head_Masque','Masque',f,(-.8,.8,-.8),(.8,2.4,.8),.03,300)
    r=lambda P:uni(.05,M(TETE_(P)-.10,bl((0,1.33,-.6),(.30,.22,.4),.12)(P)),cap(P,(0,1.30,-.62),(0,1.26,-.80),.145,.13),cap(np.stack([X(P),Y(P),Z(P)],-1),(.20,1.27,-.60),(.34,1.18,-.72),.095,.10));T('Head_Respirateur','Caoutchouc',r,(-.6,.95,-1.05),(.6,1.65,-.2),.026,330,(('Metal',lambda P:M(np.abs(np.hypot(P[...,0],Y(P)-1.26)-.10)-.014,Z(P)+.86)),('Fente',lambda P:M(np.hypot(P[...,0],Y(P)-1.26)-.075,Z(P)+.86))))
    T('Head_Respirateur','Caoutchouc',lambda P:M(TETE_(P)-.085,np.abs(bl((0,1.68,-.6),(.43,.20,.6),.12)(P))-.030,Z(P)+.05),(-.8,1.35,-.8),(.8,2.0,.0),.026,260);T('Head_Visiere','Vitre',lambda P:M(np.abs(TETE_(P)-.07)-.022,bl((0,1.68,-.6),(.42,.19,.6),.12)(P),Z(P)+.05),(-.8,1.4,-.8),(.8,1.95,.0),.020,170)
    def ca(P):
        Q=np.stack([P[...,0],Y(P)+.10*ss(.1,1.0,Z(P))+.03*ss(-.4,-.8,Z(P)),Z(P)],-1);d=M(cy(1.2,2.46,.70,.34)(P),1.90-Y(P));bo=M(np.hypot(P[...,0]/.88,(Z(P)-.10)/1.0)-1,np.abs(Y(Q)-1.92)-.035);ar=M(cy(1.2,2.50,.735,.34)(P),1.95-Y(P),m_(X(P),np.abs(X(P)-.32))-.035);return uni(.03,d,bo,ar)
    T('Head_Casque','Casque',ca,(-1.1,1.7,-1.1),(1.1,2.65,1.35),.03,620,(('Jaune',lambda P:M(cy(1.2,2.46,.71,.34)(P)-.0,np.abs(Y(P)-2.03)-.042,np.abs(np.mod(np.arctan2(P[...,0],-Z(P))+.35,.7)-.35)*.6-.13)),));T('Head_Casque','Ecusson',bl((0,2.16,-.70),(.17,.21,.07),.05),(-.3,1.9,-.9),(.3,2.45,-.55),.022,70,(('Jaune',lambda P:M(np.abs(np.hypot(P[...,0],Y(P)-2.17)-.10)-.018,Z(P)+.75)),))
def operateur():
    T(A+'Corps','Veste',TORSE,*Bx,.034,130);G=lambda P:M(TORSE(P)-.085,np.abs(Y(P)-.10)-.74,-M(np.abs(Y(P)-1.0)-.36,X(P)-.0-.42) if 0 else -9+0*Y(P))
    pq=lambda P:m_(G(P),*[M(TORSE(P)-.19,np.abs(P[...,0]-x)-.165,np.abs(Y(P)+.24)-.21,Z(P)+.1) for x in(-.42,0,.42)],M(TORSE(P)-.15,np.abs(P[...,0]-.40)-.27,np.abs(Y(P)-.36)-.16,Z(P)+.1),M(TORSE(P)-.17,X(P)-.52,np.abs(Y(P)-.05)-.42,.1-Z(P)))
    T(A+'Gilet','Gilet',pq,(-1.4,-1,-1),(1.4,1.2,1),.032,520,(('Sangles',lambda P:M(np.abs(np.mod(Y(P)+.03,.155)-.077)-.017,X(P)-.86,TORSE(P)-.10)),));T(A+'Gilet','Harnais',lambda P:M(TORSE(P)-.09,np.abs(X(P)-.62)-.13,.6-Y(P)),*Bx,.032,170)
    T(A+'Gilet','Radio',lambda P:m_(bl((-.55,.42,-.66),(.10,.17,.08),.02)(P),cap(P,(-.60,.55,-.66),(-.60,.98,-.64),.018,.014)),(-.8,.2,-.85),(-.35,1.1,-.5),.018,90);col('Col',1.12);ceinture(.06,L=((-.72,.13),(.72,.13)))
    bassin();bras(det=(('Bande',lambda P:M(BRAS_(P)-.004,np.abs(Y(P)-.42)-.10)),));gant();jambe(poche='PocheP');T('RightUpperLeg_Corps','Genou',lambda P:M(JAMBE(P)-.07,bl((.5,-1.98,-.45),(.36,.24,.3),.12)(P)),(.0,-2.4,-.75),(1,-1.6,-.1),.028,110);botte()
    cagoule();ca=lambda P:M(cy(1.0,2.42,.70,.30)(P),1.84+.10*ss(-.1,.25,Z(P))*-1-.16*ss(.45,.60,X(P))-Y(P))
    T('Head_Casque','Casque',ca,(-.95,1.45,-.95),(.95,2.6,.95),.03,360,(('Rail',lambda P:M(np.abs(Y(P)-1.92)-.03,np.abs(Z(P))-.35)),));T('Head_Casque','Radio',lambda P:m_(*[M(np.hypot(Y(P)-1.58,Z(P)-.04)-.20,np.abs(P[...,0]-s*.68)-.10) for s in(-1,1)])-.0,(-.95,1.3,-.3),(.95,1.9,.4),.026,170);T('Head_Casque','Metal',lambda P:bl((0,2.12,-.70),(.12,.10,.06),.02)(P),(-.25,1.9,-.85),(.25,2.3,-.55),.02,50)
    T('Head_Casque','Radio',lambda P:cap(P,(-.66,1.46,-.12),(-.20,1.28,-.70),.022,.022),(-.8,1.2,-.85),(-.1,1.6,.05),.018,60)
def voyou():
    b=lambda P,k=0.:.055*np.abs(np.cos((Y(P)+k)*math.pi/.31))**.5
    ou=bl((0,.1,-.6),(.24,1.4,.35),.05);D=lambda P:M(moins(.03,TORSE(P)-.03-b(P),ou(P)),-.74-Y(P))
    T(A+'Corps','Sweat',TORSE,*Bx,.034,130,(('Cote',lambda P:M(TORSE(P)-.004,Y(P)+.84)),));T(A+'Doudoune','Doudoune',D,(-1.4,-.95,-1),(1.4,1.3,1),.03,900,(('Fermeture',lambda P:M(D(P)-.004,np.abs(X(P)-.27)-.028,Z(P)+.1)),))
    T(A+'Capuche','Sweat',lambda P:moins(.05,uni(.10,bl((0,1.0,.52),(.62,.20,.28),.16)(P),bl((0,.76,.62),(.40,.26,.13),.10)(P)),bl((0,1.2,.42),(.45,.14,.26),.10)(P)),(-.85,.3,.0),(.85,1.4,1.05),.034,260);T(A+'Capuche','Sweat',lambda P:np.hypot(np.hypot(P[...,0]*.90,Z(P)*1.12)-.64,Y(P)-1.05)-.13,(-1,.8,-.9),(1,1.3,.9),.032,260)
    for s in(-1,1):T(A+'Capuche','Cordon',lambda P,s=s:cap(P,(s*.13,.98,-.58),(s*.14,.45,-.55),.026,.026),(s*.13-.1,.3,-.7),(s*.13+.1,1.1,-.45),.018,50)
    ma=lambda P:coupe(BRAS_,-.52,2)(P)-(.02+b(P,.05))*ss(-.52,-.42,Y(P));T('RightUpperArm_Corps','Doudoune',ma,(.75,-.75,-.8),(2.25,1.3,.8),.03,520);T('RightUpperArm_Corps','Sweat',lambda P:M(BRAS_(P)-.015,np.abs(Y(P)+.58)-.09),(.8,-.8,-.7),(2.2,-.4,.7),.03,90);gant(haut=-.62)
    bassin();jambe(botte=-2.55,poche='PocheP')
    f=lambda P:uni(.05,coupe(e(JAMBE,.035),-2.86,-2.48)(P),bl((.5,-2.70,-.14),(.51,.20,.66),.14)(P));T('RightUpperLeg_Corps','Basket',lambda P:M(f(P),-2.86-Y(P)),(-.15,-3,-1.05),(1.2,-2.3,.75),.03,220,(('Lacets',lambda P:M(f(P)-.004,np.abs(P[...,0]-.5)-.17,Z(P)+.3,np.abs(np.mod(Z(P)*.6+Y(P),.10)-.05)-.017,-2.6-Y(P))),('Bande',lambda P:M(f(P)-.004,np.abs(Y(P)+2.68+.35*(Z(P)+.1))-.045,np.abs(Z(P)+.05)-.26))));T('RightUpperLeg_Corps','Gomme',lambda P:M(bl((.5,-2.90,-.10),(.54,.12,.70),.07)(P),-3-Y(P)),(-.15,-3.1,-1.1),(1.2,-2.65,.8),.03,100)
    T(A+'Corps','Holster',lambda P:M(TORSE(P)-.05,np.abs(Y(P)+.86)-.075),*Bx,.034,130);T('RightUpperLeg_Holster','Holster',lambda P:m_(bl((1.05,-1.42,-.05),(.075,.30,.17),.03)(P),M(JAMBE(P)-.03,np.abs(Y(P)+1.62)-.045)),(-.1,-1.9,-.65),(1.25,-1.0,.65),.03,170,(),True)
    cagoule(1.60,.13,.38);bonnet('Head_Bonnet','Bonnet',1.80)
def peste():
    T(A+'Corps','Veste',TORSE,*Bx,.034,150,(('Patte',lambda P:M(TORSE(P)-.004,X(P)-.20,Z(P)+.1)),('Metal',lambda P:M(TORSE(P)-.005,m_(*[np.hypot(X(P)-.14,Y(P)-h) for h in(.05,-.18,-.41,-.64)])-.038,Z(P)+.1))));ceinture(.06,-.74,.10,((-.60,.17),(.60,.17)))
    def pel(P):
        a=np.arctan2(Z(P),P[...,0]+1e-9);t=ss(1.05,.2,Y(P));d=bl((0,.62,0),(1.02,.52,.52),.16)(P/np.stack([1+.24*t,1+0*t,1+.30*t],-1))-.022*np.sin(a*13)*t;return M(d,-(d+.06)-9*(Y(P)>.95),.24+.05*np.abs(np.sin(a*7+1))+.03*np.sin(a*19)-Y(P))
    T(A+'Pelerine','Pelerine',pel,(-1.6,.05,-1),(1.6,1.35,1),.034,760,(('Metal',lambda P:M(np.hypot(X(P)-.13,Y(P)-.86)-.05,Z(P)+.4)),))
    bassin('Jupe');T('RightUpperArm_Corps','Veste',coupe(BRAS_,-.6,2),(.8,-.8,-.7),(2.2,1.2,.7),.032,140);T('RightUpperArm_Corps','Cuir',lambda P:m_(M(BRAS_(P)-.045,np.abs(Y(P)+.36)-.26),M(BRAS_(P)-.085,np.abs(Y(P)+.12)-.07)),(.75,-.85,-.8),(2.3,.15,.8),.031,190,(('Ceinture',lambda P:m_(np.abs(Y(P)+.26),np.abs(Y(P)+.50))-.035),));gant(haut=-.55)
    jambe(botte=-2.3)
    def pan(P): # un pan de manteau autour de chaque jambe, ouvert devant, le bas déchiré
        a=np.arctan2(Z(P),P[...,0]-.5);t=ss(-1.0,-2.7,Y(P));d=JAMBE(P/np.stack([1+.05*t,1+0*t,1+.16*t],-1))-.045-.016*np.sin(a*9)*t;return M(d,-(d+.05),-bl((.12,-2.1,-.6),(.30,1.0,.45),.05)(P),-1.0+.0*t+0*Y(P)-9,-2.60+.09*np.abs(np.sin(a*4.3+.7))+.05*np.sin(a*17)-Y(P),Y(P)+1.0)
    T('RightUpperLeg_Pan','Pan',pan,(-.2,-2.8,-.85),(1.35,-.8,.85),.032,520);botte(-2.25)
    cg=lambda P:M(moins(.04,cy(.98,2.26,.68,.24)(P),bl((0,1.6,-.7),(.47,.50,.45),.15)(P)),.98-Y(P));T('Head_Capuchon','Capuchon',cg,(-.9,.85,-.9),(.9,2.4,.9),.032,360)
    q=lambda P:np.stack([X(P),Y(P),Z(P)],-1)
    def be(P):f=M(TETE_(P)-.045,Z(P)+.05);f=uni(.10,f,cap(P,(0,1.42,-.55),(0,1.30,-.92),.235,.15));f=uni(.05,f,cap(P,(0,1.30,-.92),(0,.98,-1.42),.15,.03));return f
    T('Head_Bec','Os',be,(-.8,.7,-1.6),(.8,2.35,.1),.028,620,(('Couture',lambda P:M(be(P)-.002,X(P)-.012,Z(P)+.5)),('Fente',lambda P:M(be(P)-.003,np.abs(Y(P)-1.30-.25*(Z(P)+.92))-.012,Z(P)+.70,X(P)*0-1))))
    T('Head_Bec','Metal',lambda P:M(np.abs(np.hypot(X(P)-.235,Y(P)-1.70)-.135)-.032,np.abs(Z(P)+.63)-.075),(-.5,1.45,-.8),(.5,1.95,-.45),.022,260);T('Head_Bec','Verre',lambda P:M(np.hypot(X(P)-.235,Y(P)-1.70)-.125,np.abs(Z(P)+.61)-.055),(-.45,1.5,-.75),(.45,1.9,-.5),.022,100)
    def ch(P):r=np.hypot(P[...,0],Z(P));a=np.arctan2(Z(P),P[...,0]+1e-9);Q=np.stack([P[...,0],Y(P)-.03*np.sin(a*2+.6)*ss(.6,1.2,r)+.06*ss(.7,1.2,r),Z(P)],-1);return uni(.03,M(r-1.18,np.abs(Y(Q)-2.06)-.035),cy(2.0,2.66,.60,.10)(P))
    T('Head_Chapeau','Chapeau',ch,(-1.35,1.85,-1.35),(1.35,2.8,1.35),.034,460,(('Ruban',lambda P:M(ch(P)-.004,np.abs(Y(P)-2.18)-.075,np.hypot(P[...,0],Z(P))-.68)),))
def rodeur():
    T(A+'Corps','Veste',TORSE,*Bx,.034,130)
    def pl(L,ep): # des plaques chanfreinées sur la poitrine
        def g(P):
            d=9.
            for x,y,w,h,a in L:d=np.minimum(d,M(np.abs(X(P)-x)-w,np.abs(Y(P)-y-a*(X(P)-x))-h))
            return M(TORSE(P)-ep,d,TORSE(P)-ep+.05*ss(-.05,.0,d),Z(P)+.1)
        return g
    T(A+'Corps','Plaque',pl([(.44,.50,.40,.27,.18)],.11),(-1,.1,-.7),(1,1,-.3),.026,260);T(A+'Corps','Plaque',pl([(.24,.04,.20,.12,.15),(.24,-.24,.20,.12,.15),(.24,-.52,.20,.12,.15),(.66,-.06,.17,.20,.35),(.66,-.48,.17,.18,.35)],.075),(-1,-.8,-.7),(1,.4,-.3),.026,420)
    ceinture(.07,-.82,.10,((-.70,.10),(-.42,.10),(.42,.10),(.70,.10)))
    def ca(P):
        x,y,z=P[...,0],Y(P),Z(P);t=ss(.9,-2.0,y);zc=.60+.30*t+.05*np.cos(x*8)*t;bas=-2.05+.24*np.abs(np.sin(x*4.2));f=M(np.abs(z-zc)-.028,X(P)-.92-.16*t,bas-y,y-.95);return uni(.07,f,M(bl((0,.92,.04),(1.02,.16,.56),.12)(P),.74+.12*ss(0,-.4,z)-y))
    T(A+'Cape','Cape',ca,(-1.3,-2.3,-.75),(1.3,1.3,1.15),.034,700)
    bassin();bras(revers=False);gant(haut=-.55);T('RightUpperArm_Corps','Plaque',lambda P:M(m_(M(BRAS_(P)-.09,.66-Y(P)),M(BRAS_(P)-.055,.42-Y(P))),1.10-P[...,0]),(.9,.25,-.8),(2.25,1.3,.8),.03,150)
    T('RightUpperArm_Corps','Plaque',lambda P:m_(M(BRAS_(P)-.055,np.abs(Y(P)+.30)-.27),M(BRAS_(P)-.09,np.abs(Y(P)+.30)-.17,1.5-P[...,0])),(.85,-.7,-.75),(2.25,.1,.75),.028,170)
    jambe();T('RightUpperLeg_Corps','Plaque',lambda P:m_(M(JAMBE(P)-.06,np.abs(P[...,0]-.5)-.34,np.abs(Y(P)+1.45)-.22,Z(P)+.1),M(JAMBE(P)-.09,bl((.5,-1.98,-.45),(.34,.22,.3),.12)(P)),M(JAMBE(P)-.05,np.abs(P[...,0]-.5)-.30,np.abs(Y(P)+2.32)-.12,Z(P)+.1)),(0,-2.6,-.8),(1,-1.1,-.1),.028,240);botte(-2.4)
    def cw(P):f=e(TETE_,.045)(P);q=np.stack([X(P),Y(P),Z(P)],-1);f=uni(.05,f,cap(q,(.04,1.76,-.63),(.40,1.88,-.46),.06,.045));f=uni(.04,f,cap(P,(0,1.74,-.66),(0,1.44,-.72),.045,.065));f=moins(.03,f,cap(q,(.12,1.64,-.72),(.33,1.72,-.60),.075,.06));return f
    T('Head_Cagoule','Cagoule',cw,(-.85,.8,-.95),(.85,2.4,.85),.028,620,(('Fente',lambda P:M(cw(P)-.003,np.abs(Y(P)-1.24)-.018,X(P)-.17,Z(P)+.3)),));T('Head_Cagoule','Regard',lambda P:M(TETE_(P)-.035,np.abs(Y(P)-1.655-.28*(X(P)-.22))-.045+.10*np.abs(X(P)-.21),np.abs(X(P)-.225)-.105,Z(P)+.2),(-.5,1.5,-.8),(.5,1.85,-.3),.016,90)
# ---- la peinture
def coutures(P,me,z,_): # surpiqûres : milieu des flancs, empiècements, ourlets
    x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);c=np.full(len(P),9.);est=lambda *n:np.isin(z,n)
    def coud(ou,d):c[ou]=np.minimum(c[ou],np.abs(d[ou]))
    tor=me=='UpperTorso';b=me=='RightUpperArm';j=me=='RightUpperLeg';v=est('Veste')
    coud(tor&v,y-.72);coud(tor&v,ax-.93);coud(tor&v&(zz>0),x);coud(tor&v,y+.66);coud(b&v,y-.02-.12*(x-1.5));coud(b&v&(zz>0),x-1.5);coud(b&v,y-.80);p=est('Pantalon');coud(j&p,zz);coud(j&p,y+1.70);coud(j&p&(zz<0),x-.5);coud(est('Renfort','Genou'),np.maximum(np.abs(x-.5)-.30,np.abs(y+1.98)-.22));coud(est('Ceinture'),np.abs(np.abs(y+.80)-.055));coud(est('Harnais'),np.abs(np.abs(ax-.8)-.05));coud(est('Botte'),y+2.40);coud(est('Gant'),y+.62);coud(est('Masque','Cagoule')&(zz>0),x);coud(est('Pelerine','Cape','Pan'),x-.5);return c
S.coutures=coutures
def relief(P,me,z): # sur un bloc plat, de gros plis feraient des veines de bois : du tissage, des coutures, à peine un froissé ; une peau lisse
    dur=np.isin(z,('Chair','Oeil','Trait','Metal','Os','Vitre','Regard'));return (1-dur)*(.0022*(plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4)+.0010*grain(P,17.,3)-.006*ligne(coutures(P,me,z,0),.008))
S.relief=relief
Y_=U.JAUNE
def bandes(L,large=.075):
    def g(C,P,z,me,N):
        ok=np.isin(z,('Veste','Pantalon','PocheP','Patte'))
        for m,H in L.items():
            for h in H:d=np.abs(P[:,1]-h);k=(me==m)&ok;C[k&(d<large)]=Y_;C[k&(d<large*.45)]=rgb(150,148,134)
        return C
    return g
BASE=dict(Chair=rgb(214,168,130),Oeil=rgb(20,18,18),Trait=rgb(58,34,28),Fermeture=rgb(96,92,84),Doigts=rgb(24,23,23),Raies=rgb(120,108,88),Fente=rgb(12,12,13),Caoutchouc=rgb(30,31,33),Masque=rgb(28,29,31),Radio=rgb(32,33,35),Metal=rgb(104,103,100))
def var(d,**k):q=dict(d,froisse=.05);z=dict(BASE);z.update(q.get('zones',{}));z.update(k);q['zones']=z;return q
def couleurs():
    R={}
    for n,s in S.SKINS.items():l=s['l'];R[n]=var(s,Bonnet=l*1.05,BonnetB=l*.9,Capuche=s['v']*.8,Laine=np.clip(l*1.25+.05,0,1),Raies=np.clip(l*.6,0,1))
    return R
COMMUN=couleurs();F_={k:U.TENUES[t][1][k] for t,k in(('peste','peste'),('rodeur','rodeur'),('feu','feu'),('feu','feu_bleu'),('operateur','operateur'),('voyou','voyou'))}
raye=bandes(dict(UpperTorso=(.12,-.62),RightUpperArm=(.28,-.30),RightUpperLeg=(-2.24,)))
def rouge(C,P,z,me,N):k=(z=='Doudoune')&(me=='RightUpperArm')&(P[:,1]>.0)&(P[:,1]<.42);C[k]=rgb(96,40,38);return C
TENUES=dict(commun=(commun,COMMUN),
 feu=(feu,{'feu':var(F_['feu'],v=0,Bouteille=rgb(96,92,60)),'feu_bleu':var(F_['feu_bleu'],Bouteille=rgb(84,88,92))}),
 operateur=(operateur,{'operateur':var(F_['operateur'],Gilet=rgb(52,55,48),Sangles=rgb(40,42,37),Casque=rgb(58,60,52),Rail=rgb(30,31,31),Bande=rgb(74,72,62),Masque=rgb(30,31,33))}),
 voyou=(voyou,{'voyou':var(F_['voyou'],Bonnet=rgb(40,40,43),BonnetB=rgb(84,38,37),Doudoune=rgb(42,44,50),Sweat=rgb(92,42,41),Basket=rgb(96,38,36),Gomme=rgb(150,144,132),Bande=rgb(150,142,128))}),
 peste=(peste,{'peste':var(F_['peste'],Os=rgb(158,147,122),Chapeau=rgb(38,36,36),Ruban=rgb(84,40,36),Metal=rgb(112,92,58),Cuir=rgb(66,48,37))}),
 rodeur=(rodeur,{'rodeur':var(F_['rodeur'],Plaque=rgb(50,52,58),Cape=rgb(34,34,38),Cagoule=rgb(32,33,37),Regard=rgb(168,168,160))}))
TENUES['feu'][1]['feu']['zones'].pop('v',None)
for k in('feu','feu_bleu'):TENUES['feu'][1][k]['peint']=raye
TENUES['voyou'][1]['voyou']['peint']=rouge
S.TOILE+=['Gilet','BonnetB'];S.CUIRS+=['Sangles'];S.METAUX+=['Rail'];S.METAUX.remove('Detail') if 'Detail' in S.METAUX else 0
def faire(nom):
    fn,VAR=TENUES[nom];bpy.ops.wm.read_factory_settings(use_empty=True);S.SUBS.clear();fn()
    def tout(P): # chaque membre s'ombre lui-même : il bouge à part
        d=np.full(P.shape[:-1],9.);Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)
        for q in S.SUBS:d=np.minimum(d,q['f'](Q if q['nom'].startswith('Right') else P))
        return d
    S.tout=tout;S.SKINS=VAR;S.GROS_TETE=1.35;vide();L=objets();cartes,coul,_,sauve=S.peindre(L);Q=assembler(L);D=os.path.join(TMP,nom);os.makedirs(D,exist_ok=True)
    for k,im in cartes.items():sauve(im,os.path.join(D,'Survivant_%s.png'%k))
    for k,im in coul.items():sauve(im,os.path.join(D,'Survivant_%s_ColorMap.png'%k))
    np.savez_compressed(os.path.join(TMP,nom+'.npz'),**{k+'|'+str(i):a for k,q in Q.items() for i,a in enumerate(q)});tri={k:len(q[1]) for k,q in Q.items()};print('TENUE',nom,sum(tri.values()),'triangles',tri,flush=True)
    def reperes(J):
        for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    def sortir(f,J):json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=92)
    def corps_(f,m):
        J=[]
        for n,q in Q.items():maillage(n,*q,m);a,b=q[0].min(0),q[0].max(0);J.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(q[1])))
        reperes(J);sortir(os.path.join(MM,f),J)
    if nom=='commun':vide();corps_('survivant',None)
    for k,v in enumerate(VAR):
        vide();m=matiere(v,D)
        if k==0 and nom!='commun':corps_('tenue_'+nom,m)
        else:J=[];bpy.ops.mesh.primitive_cube_add(size=.2);o=bpy.context.object;o.name=o.data.name='Matiere';o.data.materials.append(m);J.append(dict(n='Matiere',t=[.2]*3,c=[0,0,0],tri=12));reperes(J);sortir(os.path.join(MM,'pbr_'+v),J)
MONTRE=dict(noir='Laine',brun='Long',cendre='Laine',sarcelle='Cuir',mousse='Laine',rouille='Cuir',bordeaux='Cuir',nuit='Long',ocre='Long',os='Laine',cuir='Cuir')
def planche(f):
    import mathutils
    vide();O=[('peste','peste'),('rodeur','rodeur'),('feu','feu'),('feu','feu_bleu'),('operateur','operateur'),('voyou','voyou')]+[('commun',c) for c in COMMUN];s=os.environ.get('SKINS');O=[o for o in O if o[1] in s.split()] if s else O
    dos=float(os.environ.get('TOUR',0));N=len(O)
    for k,(t,v) in enumerate(O):
        p=bpy.data.objects.new('e',None);bpy.context.scene.collection.objects.link(p);p.location=((N/2-.5-k)*4.7,0,0);p.rotation_euler=(0,0,math.radians(dos));Z_=np.load(os.path.join(TMP,t+'.npz'));m=matiere(v,os.path.join(TMP,t));G={}
        for q in Z_.files:a,b=q.split('|');G.setdefault(a,{})[int(b)]=Z_[q]
        for n,q in G.items():
            c=n.split('_')[1]
            if t=='commun' and c in('Laine','Cuir','Long') and c!=MONTRE[v]:continue
            o=maillage(n,q[0],q[1],q[2],q[3],m);o.parent=p
            if c=='Visiere':w=m.copy();w.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value=.3;o.data.materials[0]=w
    Sc=bpy.context.scene;Sc.render.engine='CYCLES';Sc.cycles.samples=20;Sc.cycles.use_denoising=True;Sc.render.resolution_x,Sc.render.resolution_y=int(290*N),520;Sc.view_settings.view_transform='AgX'
    w=bpy.data.worlds.new('w');Sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.5,.54,.6,1);w.node_tree.nodes['Background'].inputs[1].default_value=.6;bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-3))
    l=bpy.data.lights.new('l','SUN');l.energy=3.2;l.angle=.12;o=bpy.data.objects.new('l',l);Sc.collection.objects.link(o);o.rotation_euler=(math.radians(-48),0,math.radians(-28))
    c=bpy.data.cameras.new('c');c.type='ORTHO';c.ortho_scale=4.7*N;o=bpy.data.objects.new('c',c);Sc.collection.objects.link(o);Sc.camera=o;o.location=(0,30,5.6);o.rotation_euler=(mathutils.Vector((0,0,-.1))-o.location).to_track_quat('-Z','Y').to_euler();Sc.render.filepath=os.path.abspath(f);bpy.ops.render.render(write_still=True)
# ---- VISAGES=dossier python3 r6.py : la tête et ses huit expressions, en vignettes des menus (modeles/menus/tete_*.png)
def arc(x0,y0,l,c,e):return lambda P:M(np.abs(Y(P)-y0-c*((P[...,0]-x0)/l)**2)-e,np.abs(P[...,0]-x0)-l) # un trait, courbé vers le haut si c > 0
def oval(x0,y0,a,b):return lambda P:(np.hypot((P[...,0]-x0)/a,(Y(P)-y0)/b)-1)*min(a,b)
yx=lambda a,b,y=1.63:[oval(s*.17,y,a,b) for s in(-1,1)]
sc=lambda y,c,p=0.:[(lambda P,s=s:M(np.abs(Y(P)-y-p*(np.abs(P[...,0])-.17)-c*((P[...,0]-s*.17)/.09)**2)-.02,np.abs(P[...,0]-s*.17)-.09)) for s in(-1,1)]
EXPR=dict(survivant=(yx(.052,.105),sc(1.81,0)+[arc(0,1.38,.155,.03,.016)],[]),clin=([oval(.17,1.63,.052,.105)],sc(1.83,-.02)+[arc(-.17,1.62,.085,-.035,.018),arc(0,1.38,.17,.06,.018)],[]),
 content=([],sc(1.84,-.02)+[arc(s*.17,1.66,.085,-.055,.020) for s in(-1,1)],[lambda P:M(oval(0,1.45,.20,.17)(P),Y(P)-1.45)]),douleur=([],sc(1.76,0,.45)+[arc(s*.17,1.62,.09,.0,.022) for s in(-1,1)]+[arc(0,1.40,.16,-.05,.020)],[]),
 effroi=(yx(.060,.125,1.65),sc(1.88,0,-.35),[oval(0,1.31,.12,.155)]),souffle=(yx(.052,.060,1.60),sc(1.80,0,-.25),[oval(0,1.35,.085,.06)]),surprise=(yx(.062,.120,1.65),sc(1.90,-.03),[oval(0,1.33,.070,.085)]))
def vignettes(D):
    import mathutils
    S.COTE=1024;S.SKINS={'noir':COMMUN['mousse']};S.GROS_TETE=1.;H={}
    for n,(o,t,b) in EXPR.items():
        bpy.ops.wm.read_factory_settings(use_empty=True);S.SUBS.clear();dv=lambda L:(lambda P:M(TETE_(P)-.004,m_(*[f(P) for f in L]) if len(L)>1 else L[0](P),Z(P)+.1))
        T('Head_Corps','Chair',TETE_,(-.8,.8,-.8),(.8,2.4,.8),.03,420,tuple((k,dv(L)) for k,L in(('Oeil',o),('Trait',t),('Bouche',b)) if L));bonnet();S.tout=lambda P:m_(*[q['f'](P) for q in S.SUBS]);S.SKINS['noir']['zones']['Bouche']=rgb(58,22,22)
        vide();L=objets();ca,co,_,sauve=S.peindre(L);Q=assembler(L);R=os.path.join(TMP,'v_'+n);os.makedirs(R,exist_ok=True)
        for k,im in ca.items():sauve(im,os.path.join(R,'Survivant_%s.png'%k))
        for k,im in co.items():sauve(im,os.path.join(R,'Survivant_%s_ColorMap.png'%k))
        vide()
        for k,q in Q.items():maillage(k,*q,matiere('noir',R))
        Sc=bpy.context.scene;Sc.render.engine='CYCLES';Sc.cycles.samples=24;Sc.cycles.use_denoising=True;Sc.render.film_transparent=True;Sc.render.resolution_x=Sc.render.resolution_y=620;Sc.view_settings.view_transform='Standard'
        w=bpy.data.worlds.new('w');Sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.62,.68,.8,1);w.node_tree.nodes['Background'].inputs[1].default_value=.55
        l=bpy.data.lights.new('l','SUN');l.energy=2.6;l.angle=.2;o_=bpy.data.objects.new('l',l);Sc.collection.objects.link(o_);o_.rotation_euler=(math.radians(-52),0,math.radians(-34))
        c=bpy.data.cameras.new('c');c.type='ORTHO';c.ortho_scale=1.62;o_=bpy.data.objects.new('c',c);Sc.collection.objects.link(o_);Sc.camera=o_;o_.location=(3.2,9,2.6);o_.rotation_euler=(mathutils.Vector((0,0,1.68))-o_.location).to_track_quat('-Z','Y').to_euler();Sc.render.filepath=os.path.join(os.path.abspath(D),'tete_%s.png'%n);bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    if os.environ.get('VISAGES'):vignettes(os.environ['VISAGES'])
    elif os.environ.get('APERCU'):bpy.ops.wm.read_factory_settings(use_empty=True);planche(os.environ['APERCU'])
    else:
        for n in sys.argv[1:] or TENUES:faire(n)
