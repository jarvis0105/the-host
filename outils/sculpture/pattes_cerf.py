# pattes_cerf.py : les pattes arrière du cerf (cuisse, jambe, canon), genou en avant, jarret haut en arrière, sabots fendus. Appelé par cerf_os.py.
# Repère d'une patte : origine à la hanche, x vers l'extérieur, y en haut, z vers l'arrière. Le sol est à y = SOL.
import numpy as np
from crane_cerf import V,cap,ell,uni,moins,tirer
from recuire import bruit
GENOU,JARRET,BOULET,SOL=V(.10,-1.30,-.50),V(.14,-2.22,.44),V(.17,-3.26,.10),-3.768
def ourlet(P): # le bord du jean déchiré : haut devant et dehors, plus bas à l'arrière et entre les cuisses
    a=np.arctan2(P[...,0],-P[...,2]);q=np.stack([np.sin(a)*2.6,0*a,np.cos(a)*2.6],-1).reshape(-1,3);return -.50-.20*np.cos(a-2.6)+(.20*bruit(q,81)+.10*bruit(q*3.4,82)).reshape(a.shape)
def cuisse_nue(P):
    m=uni(.14,cap(P,(0,.16,.02),GENOU+V(-.01,.10,.05),.31,.215),ell(P,(.02,-.60,.15),(.31,.62,.33)),ell(P,(.05,-.66,-.27),(.27,.64,.27)))
    return uni(.10,m,cap(P,GENOU+V(-.01,.16,.0),GENOU+V(0,-.02,.02),.205,.205),cap(P,GENOU+V(0,.05,-.13),GENOU+V(0,-.05,-.12),.10,.09))
def cuisse(P):
    m=cuisse_nue(P);y=P[...,1];pli=bruit(np.stack([P[...,0]*3,y*9,P[...,2]*3],-1).reshape(-1,3),83).reshape(m.shape);ha=np.clip((y+.30)/.55,0,1);j=np.maximum(m-(.045+.020*pli)*(1-ha)+.015*ha,ourlet(P)-y);return np.maximum(np.minimum(m,j),y-.42)
def jambe(P):
    m=uni(.10,cap(P,GENOU+V(0,.02,.03),JARRET+V(0,.10,-.05),.185,.105),ell(P,GENOU*.72+JARRET*.28+V(.01,.03,.07),(.215,.42,.26)),cap(P,GENOU*.5+JARRET*.5+V(0,.0,.18),JARRET+V(0,.27,.15),.075,.050))
    return uni(.06,m,cap(P,JARRET+V(0,.05,-.02),JARRET+V(0,-.03,.0),.125,.12))
def canon(P):
    x=np.abs(P[...,0]-BOULET[0]);D=np.stack([x,P[...,1],P[...,2]],-1);c=V(0,BOULET[1],BOULET[2])
    m=uni(.07,cap(P,JARRET,JARRET*.75+BOULET*.25,.140,.115),cap(P,JARRET+V(0,-.05,.05),JARRET+V(0,.26,.17),.115,.075),cap(P,JARRET*.75+BOULET*.25,BOULET+V(0,.10,0),.112,.098)) # le jarret et sa pointe, l'os du canon
    m=uni(.05,m,cap(P,JARRET+V(0,-.10,.13),BOULET+V(0,.16,.105),.050,.046)) # le tendon, derrière
    m=uni(.07,m,cap(D,c+V(.055,.02,0),c+V(.085,-.20,-.13),.110,.112)) # le boulet, le paturon
    return uni(.03,m,cap(D,c+V(.085,-.03,.13),c+V(.10,-.12,.20),.050,.028)) # les ergots
def sabot(P):
    x=np.abs(P[...,0]-BOULET[0]);D=np.stack([x,P[...,1],P[...,2]],-1);z=BOULET[2]
    m=uni(.09,cap(D,(.115,-3.50,z-.13),(.130,-3.74,z-.20),.115,.150),cap(D,(.130,-3.70,z-.24),(.085,-3.76,z-.60),.130,.062),cap(D,(.110,-3.52,z-.18),(.090,-3.74,z-.56),.090,.050),cap(D,(.125,-3.68,z-.02),(.125,-3.74,z+.02),.11,.115))
    an=.008*np.sin((P[...,1]*1.0+(z-P[...,2])*.35)*70);return np.maximum(np.maximum(m+an*.5,.020+.10*np.clip(z-.15-P[...,2],0,1)*.5-x),SOL-P[...,1])
FORMES={'UpperLeg':[(cuisse,(-.50,-1.65,-.85),(.55,.48,.55),.021,1500)],'LowerLeg':[(jambe,(-.25,-2.45,-.80),(.45,-.95,.75),.0165,900)],'Foot':[(canon,(-.12,-3.62,-.30),(.48,-1.80,.80),.0145,1150),(sabot,(-.22,-3.80,-.70),(.56,-3.30,.30),.0125,1000)]}
C=lambda *h:np.array(h,'f4')
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def peindre(nom,k,p,s): # p : dans le repère de la patte ; k : 1 pour le sabot ; s : la graine du côté. Rend la couleur, la rugosité, le relief
    y=p[:,1]
    if k:
        t=(y+(p[:,2])*-.35);h=lambda q:.5*np.sin((q[:,1]-q[:,2]*.35)*75+2*bruit(q*4,s))+.5*bruit(q*V(50,9,50),s+1);c=C(.105,.080,.060)*(1+.35*np.sin(t*42+3*bruit(p*3,s))*.5+.3*bruit(p*V(40,8,40),s+2))[:,None];boue=ss(-3.55,-3.76,y+.08*bruit(p*9,s+3));return c*(1-.6*boue[:,None])+C(.10,.07,.045)*.6*boue[:,None],.42+.4*boue,h
    axe=JARRET-GENOU if nom=='LowerLeg' else V(0,-1,0);axe=axe/np.linalg.norm(axe);e1=np.cross(axe,V(1,0,0));e1/=np.linalg.norm(e1);R=np.stack([V(1,0,0),axe,e1],1);Q=lambda q:q@R
    h=lambda q:.8*bruit(Q(q)*V(60,8,60),s+4)+.5*bruit(Q(q)*V(130,14,130),s+5)
    f=bruit(Q(p)*V(46,5,46),s+6)+.7*bruit(Q(p)*V(110,11,110),s+7);bas=ss(-1.9,-2.7,y);c=C(.235,.165,.110)*(1-bas)[:,None]+C(.105,.075,.055)*bas[:,None];c=c*np.clip(1+.55*f+.35*bruit(p*2.6,s+8),.2,2.2)[:,None];ro=np.full(len(p),.88)
    plaie=ss(.34,.52,bruit(p*V(3.4,2.0,3.4),s+9))*(nom!='UpperLeg');c=c*(1-.8*plaie[:,None])+C(.17,.055,.045)*(1+.3*bruit(p*40,s))[:,None]*.8*plaie[:,None] # des plaques sans poil
    if nom=='UpperLeg':
        b=ourlet(p)-y;j=b<.012;tr=(np.sin((p[:,0]+p[:,2])*190)*np.sin((y*1.0+p[:,0])*190));us=bruit(p*4,s+10);d=C(.105,.100,.082)*(1+.16*tr+.30*us+.25*bruit(p*V(30,6,30),s+11))[:,None];eff=ss(-.09,.0,b);d=d*(1-.75*eff[:,None])+C(.30,.27,.21)*(1+.5*bruit(p*V(70,8,70),s+12))[:,None]*.75*eff[:,None];sa=ss(.25,.6,bruit(p*3,s+13))*.6;d=d*(1-sa[:,None])+C(.10,.025,.02)*sa[:,None];c=np.where(j[:,None],d,c*np.clip(.35+1.3*ss(.0,.25,b),0,1)[:,None])
    return c,ro,h
