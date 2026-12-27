# survivant.py : le corps de tous les voleurs, sculpté par formules → modeles/monstres/survivant.glb (« survivant » dans Modeles3D).
# Un corps fin, une combinaison simple, une capuche ajustée, un masque lisse. Une pièce par zone (Veste, Pantalon, Gant, Botte, Masque, Detail…) : les skins ne changent que couleur, matière et manchettes.
# Tout est posé à sa vraie place, aux axes de Roblox (Y en haut, -Z devant), racine à 0, sol à -3 ; les articulations sont celles de SURVIVANT (Hub.luau).
# python3 survivant.py ; APERCU=sortie.png pour le voir de face, de trois quarts et de dos.
import bpy,os,sys,math,json,numpy as np
from skimage.measure import marching_cubes
ICI=os.path.dirname(os.path.abspath(__file__));V=lambda *a:np.array(a,float)
def ss(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def sup(P,c,r,n=2.4):q=np.abs((P-V(*c))/V(*r));return ((q**n).sum(-1)**(1/n)-1)*min(r)
def cap(P,a,b,ra,rb,plat=(1,1,1)):
    s=V(*plat);P,a,b=P*s,V(*a)*s,V(*b)*s;d=b-a;t=np.clip(((P-a)@d)/(d@d),0,1);return np.linalg.norm(P-(a+t[...,None]*d),axis=-1)-(ra+(rb-ra)*t)
def uni(k,*L):
    m=L[0]
    for l in L[1:]:h=np.clip(.5+.5*(l-m)/k,0,1);m=l*(1-h)+m*h-k*h*(1-h)
    return m
def moins(k,m,l):return -uni(k,-m,l)
def creux(x,l):return np.exp(-(x/l)**2) # une couture
def bru(P,f,g=0):x,y,z=P[...,0]*f+g,P[...,1]*f+g*1.7,P[...,2]*f-g*.6;return (np.sin(x*1.7+np.sin(y*1.3+z)*1.4)*np.sin(z*1.9+np.sin(x*1.1-y)*1.2)+np.sin(y*2.1+np.sin(z*1.7+x)*1.3)*.7)/1.7
def plis(P,f,g): # de vrais plis : des arêtes arrondies, obliques, qui naissent et meurent
    a=np.arctan2(P[...,2],P[...,0]+1e-9);y=P[...,1]*f;w=y*2.6+np.sin(a*2+g)*1.1+bru(P,2.6,g)*1.5;w2=y*3.7-np.sin(a*3-g)*1.0+bru(P,3.3,g+5)*1.3
    r=lambda t:1-2*np.abs(np.sin(t))**.75;return r(w)*.62*ss(-.7,.5,bru(P,2.1,g+2))+r(w2)*.4*ss(-.5,.6,bru(P,2.4,g+9))
SUBS=[] # { nom de la pièce, zone, champ, détails, sommets, faces, normales }
def tailler(nom,zone,f,lo,hi,pas,cible,details=()): # `details` : ce qui se peint et se creuse dans la normal map, sans un triangle de plus
    n=[int((h-l)/pas)+2 for l,h in zip(lo,hi)];g=np.stack(np.meshgrid(*[l+pas*np.arange(k) for l,k in zip(lo,n)],indexing='ij'),-1);d=f(g);d=np.pad(d,1,constant_values=.05)
    v,t,_,_=marching_cubes(d,0,spacing=(pas,)*3);v=v+V(*lo)-pas
    m=bpy.data.meshes.new('m');m.from_pydata(v.tolist(),[],t.tolist());o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,cible/len(t))
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();v=np.array([x.co for x in e.vertices]);t=np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o)
    N=gradient(f,v,pas*1.2);c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (c*N[t].mean(1)).sum()<0:t=t[:,::-1]
    SUBS.append(dict(nom=nom,zone=zone,f=f,det=details,v=v,t=t,n=N))
def gradient(f,v,k):N=np.stack([f(v+V(*u)*k)-f(v-V(*u)*k) for u in((1,0,0),(0,1,0),(0,0,1))],1);return N/(np.linalg.norm(N,axis=1)[:,None]+1e-9)
# --- le corps : une combinaison de travail ample, serrée à la ceinture, sur des rangers
AG=1.1 # tout est agrandi depuis les pieds à la fin : (x, y, z) -> (x, y + 3, z) * AG - 3
E_,C_,W_,H_,G_,K_=(.62,.66,.02),(.69,-.02,.04),(.735,-.62,-.03),(.22,-.8,0),(.255,-1.72,-.02),(.275,-2.62,.05)
def fronces(P,cx,cz,L): # de vrais plis de tissu : des bouts d'anneaux autour d'un membre, à crête vive, qui naissent et meurent. { angle (0 = devant), hauteur, pente, longueur, largeur, relief }
    a=np.arctan2(P[...,0]-cx,-(P[...,2]-cz));y=P[...,1];r=0
    for a0,y0,sl,lo,w,h in L:
        d=np.mod(a-a0+math.pi,2*math.pi)-math.pi;e=(y-y0-sl*d+.10*abs(sl)*d*d)/w/math.sqrt(1+(sl*2.6)**2);r=r+h*np.exp(-(d/lo)**2)*(np.exp(-np.abs(e)**1.6)-.55*np.exp(-((e+1.35)/.9)**2))
    return r
def tirage(g,n,y,dy,h,pente=.12,lo=(.5,1.1),w=(.026,.042),face=None): # n plis au hasard autour de la hauteur y ; `face` : (angle, écart) où ils se serrent
    R=np.random.default_rng(g);L=[]
    for k in range(n):
        a=R.normal(*face) if face else R.uniform(-math.pi,math.pi);L.append((a,y+dy*(2*(k+.5)/n-1)+R.normal(0,dy*.12),R.uniform(-1,1)*pente+(pente*.9 if k%2 else -pente*.9),R.uniform(*lo),R.uniform(*w),h*R.uniform(.65,1.15)))
    return L
PLI_TORSE=tirage(3,8,-.40,.13,.030,.10,(.45,.9))+tirage(5,7,-.06,.24,.020,.22,(.35,.7),(.03,.05))+[(s_*.95+d,y,s_*p,.42,.034,h) for s_ in(1,-1) for d,y,p,h in((0,.40,-.30,.026),(-.12,.26,-.36,.021),(.25,.12,-.22,.018))]+[(math.pi+s_*.75,y,s_*.34,.45,.036,.022) for s_ in(1,-1) for y in(.36,.18)]
PLI_BRAS=tirage(11,5,.09,.14,.017,.05,(.7,1.2),(.028,.040),(.0,.9))+tirage(12,3,.42,.10,.013,.12,(.5,.9),(.034,.048))
PLI_AVANT=tirage(13,4,-.11,.11,.016,.05,(.7,1.2),(.026,.038),(.0,.9))+tirage(14,4,-.40,.10,.014,.05,(.8,1.5),(.024,.034))
PLI_CUISSE=tirage(21,5,-.92,.09,.022,.26,(.5,.9),(.028,.042),(-.2,1.))+tirage(22,4,-1.28,.18,.015,.24,(.4,.8),(.03,.05))+tirage(23,4,-1.64,.13,.015,.05,(.7,1.2),(.026,.038),(math.pi,.9))
PLI_TIBIA=tirage(31,4,-1.86,.10,.015,.05,(.7,1.1),(.024,.036),(math.pi,.8))+tirage(32,5,-2.17,.12,.022,.05,(.8,1.7),(.026,.036))
def torse(P):
    y,x,z=P[...,1],np.abs(P[...,0]),P[...,2];Q=np.stack([x,y,z],-1)
    f=uni(.14,sup(P,(0,.34,.0),(.50,.42,.275),2.35),sup(P,(0,-.24,.0),(.415,.46,.268),2.25),cap(Q,(.0,.84,.03),(.50,.665,.025),.185,.152),cap(P,(0,.7,.02),(0,1.0,.0),.24,.185))
    f=uni(.09,f,sup(Q,(.21,.45,-.13),(.215,.17,.15),2.1),sup(Q,(.22,.42,.13),(.2,.24,.145),2.1))+.018*np.exp(-(x/.07)**2)*ss(0,.2,z)*ss(.75,.4,y)
    return np.maximum(f-fronces(P,0,0,PLI_TORSE)*ss(.72,.45,y)*ss(-.60,-.5,y),-.6-y)
def patte(P):return np.maximum(np.maximum(torse(P)-.014,np.abs(P[...,0]+.012)-.046),np.maximum(P[...,2]+.05,np.maximum(P[...,1]-.95,-.62-P[...,1])))
PB=lambda P:np.stack([np.abs(P[...,0])-.255,P[...,1]-.30,P[...,2]],-1)
def rect(u,v,a,b,r=.02):q=np.abs(u)-a+r;w=np.abs(v)-b+r;return np.sqrt(np.maximum(q,0)**2+np.maximum(w,0)**2)+np.minimum(np.maximum(q,w),0)-r
def poche(P):q=PB(P);return np.maximum(np.maximum(torse(P)-.018,P[...,2]+.05),rect(q[...,0],q[...,1],.122,.140))
def rabat(P):q=PB(P);return np.maximum(np.maximum(torse(P)-.030,P[...,2]+.05),rect(q[...,0],q[...,1]-.118+.12*np.abs(q[...,0])-.01,.132,.048,.014))
def pression(P):q=PB(P);return np.maximum(np.maximum(torse(P)-.040,P[...,2]+.05),np.sqrt(q[...,0]**2+(q[...,1]-.098)**2)-.013)
def zips(P):q=PB(P);return pression(P)
def empiece(P): # épaules et dos renforcés, d'un ton plus sombre
    x=np.abs(P[...,0]);return np.maximum(torse(P)-.007,np.where(P[...,2]<0,.60-.10*x,.40+.12*x)-P[...,1])
def flanc(P):x=np.abs(P[...,0]);return np.maximum(torse(P)-.004,np.maximum(np.abs(P[...,2]-.01)-.10-.05*ss(.1,-.4,P[...,1]),np.maximum(P[...,1]-.36,-x+.25)))
def bassin(P):
    x=np.abs(P[...,0]);Q=np.stack([x,P[...,1],P[...,2]],-1);f=uni(.12,sup(P,(0,-.68,.0),(.405,.27,.265),2.3),cap(Q,H_,(.24,-1.02,0),.205,.205),sup(Q,(.16,-.80,.12),(.2,.2,.18),2.1))
    f=f-fronces(P,0,0,PLI_BASSIN)*ss(-.66,-.76,P[...,1]);return np.maximum(f,-1.05-P[...,1]-.55*x+.1)
PLI_BASSIN=[(s_*.42,y,s_*p,.30,.03,.018) for s_ in(1,-1) for y,p in((-.86,.30),(-.95,.42))]+[(math.pi+s_*.4,-.98,-s_*.3,.4,.034,.018) for s_ in(1,-1)]
def ceint(P):return uni(.08,sup(P,(0,-.68,.0),(.405,.27,.265),2.3),sup(P,(0,-.40,.0),(.405,.36,.262),2.25))
def ceinture(P):return np.maximum(ceint(P)-.032,np.abs(P[...,1]+.6)-.054)
def passants(P):
    a=np.arctan2(P[...,0],-P[...,2]);k=np.min([np.abs(np.mod(a-b+math.pi,2*math.pi)-math.pi) for b in(.62,-.62,1.75,-1.75,2.7,-2.7)],0);return np.maximum(np.maximum(ceint(P)-.045,np.abs(P[...,1]+.6)-.075),k*.33-.024)
def boucle(P):return uni(.008,np.maximum(sup(P,(0,-.6,-.298),(.088,.064,.03),7),-sup(P,(0,-.6,-.333),(.05,.03,.026),7)),sup(P,(0,-.6,-.291),(.03,.05,.022),6))
def etui(P): # à sa droite, une pochette ; à sa gauche, une torche éteinte
    q=P-V(.375,-.64,-.185);c,s_=math.cos(.72),math.sin(.72);q=np.stack([q[...,0]*c+q[...,2]*s_,q[...,1],-q[...,0]*s_+q[...,2]*c],-1)
    return uni(.006,sup(q,(0,0,-.03),(.092,.115,.056),5),sup(q,(0,.055,-.036),(.099,.065,.060),5))
def torche(P):
    a,b=(-.315,-.47,-.272),(-.335,-.79,-.25);return uni(.012,cap(P,a,b,.034,.034),np.maximum(cap(P,(-.312,-.43,-.275),(-.318,-.51,-.27),.054,.048),P[...,1]+.43),np.maximum(np.abs(P[...,1]+.61)-.03,cap(P,a,b,.045,.045)))
# --- la tête : un vrai crâne, des orbites, des paupières et des globes ; le reste sous la cagoule
YE=1.515;OE=(.104,YE,-.222);RO=.0555
def crane(P):
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];Q=np.stack([x,y,z],-1)
    f=uni(.09,sup(P,(0,1.56,.03),(.252,.295,.292),2.15),sup(P,(0,1.36,-.09),(.172,.175,.178),2.2),cap(P,(0,1.0,.05),(0,1.35,.03),.145,.15))
    f=uni(.05,f,cap(P,(0,1.52,-.262),(0,1.425,-.315),.022,.040),sup(Q,(.135,1.44,-.175),(.08,.065,.07),2),cap(Q,(.03,1.595,-.232),(.155,1.585,-.175),.040,.034));return f
FENTE=lambda P:np.maximum(rect(P[...,0],P[...,1]-1.520-.018*np.cos(P[...,0]*7),.186,.074,.062),P[...,2]+.02) # par où l'on voit ses yeux
def peau(P):
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);f=moins(.035,crane(P),sup(Q,(.108,YE,-.292),(.062,.036,.045),2)) # l'orbite
    d=np.linalg.norm(Q-V(*OE),axis=-1);u,v=Q[...,0]-OE[0],Q[...,1]-OE[1];fente=np.maximum(np.abs(u)-.049,0*u)*0+((np.abs(u)/.050)**2+np.where(v>0,(v/.0175)**2,(v/.0145)**2)-1)*.017
    pau=uni(.006,np.maximum(d-RO-.009,-fente),np.maximum(d-RO-.0135,np.abs(fente-.005)-.0055)*1.);f=uni(.02,f,np.maximum(pau,-(Q[...,2]+9)));return np.maximum(np.maximum(f,-np.maximum(fente,Q[...,2]+.2)),FENTE(P)-.03)
def cagoule(P):
    y=P[...,1];f=crane(P)-.022;f=f-fronces(P,0,0,PLI_CAG);f=uni(.012,moins(.010,f,FENTE(P)),np.maximum(np.abs(FENTE(P)-.012)-.010,crane(P)-.031));return np.maximum(np.maximum(f,P[...,2]),ouverture(P)-.030) # rien ne dépasse de la capuche
PLI_CAG=[(.5,1.33,.10,.5,.022,.008),(-.45,1.30,-.14,.5,.022,.008),(.1,1.24,.05,.8,.024,.009),(-.7,1.40,.12,.3,.02,.007),(.75,1.42,-.10,.3,.02,.007)]
def yeux(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return np.maximum(np.linalg.norm(q-V(*OE),axis=-1)-RO,q[...,2]+.225)
def lunettes_(P,e):return np.maximum(crane(P)-e,sup(P,(0,1.53,-.3),(.222,.105,.24),4.5))
def lunettes(P):return np.maximum(ouverture(P)-.034,uni(.008,np.maximum(uni(.01,lunettes_(P,.082)),-np.maximum(crane(P)-.3,sup(P,(0,1.53,-.42),(.180,.068,.16),4.5))),np.maximum(crane(P)-.034,np.maximum(np.abs(P[...,1]-1.53)-.030,P[...,2]+.02))))
def verre(P):return np.maximum(crane(P)-.062,sup(P,(0,1.53,-.3),(.188,.076,.22),4.5))
def ouverture(P):return sup(P,(0,1.475,-.42),(.205,.285,.33),2.35)
def capuche(P): # une vraie capuche : visière qui avance, couture au sommet, tissu qui retombe en s'évasant sur les épaules
    y,x,z=P[...,1],np.abs(P[...,0]),P[...,2]
    f=uni(.09,sup(P,(0,1.56,.03),(.300,.345,.345),2.1),sup(P,(0,1.60,.17),(.205,.27,.235),2),cap(P,(0,1.30,.02),(0,1.04,.04),.262,.285),sup(P,(0,1.72,-.17),(.21,.115,.19),2.2),sup(P,(0,1.40,-.075),(.278,.21,.262),2.2))
    f=f-fronces(P,0,.03,PLI_CAP)+.010*creux(x-.115-.03*y,.010)*ss(1.35,1.6,y);return np.maximum(moins(.022,f,ouverture(P)),.90+.10*z-y)
PLI_CAP=tirage(41,6,1.16,.14,.024,.16,(.5,1.),(.028,.042))+[(s_*1.3,y,-s_*.30,.5,.036,.018) for s_ in(1,-1) for y in(1.42,1.60)]+[(math.pi,1.36,.03,.9,.036,.022),(math.pi+.3,1.24,-.10,.8,.034,.022)]
def bord(P):return np.maximum(np.maximum(np.abs(ouverture(P)-.018)-.022,capuche(P)-.014),P[...,2]+.06)
def cordons(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return uni(.006,cap(q,(.085,1.17,-.300),(.095,1.02,-.338),.0095,.0095),cap(q,(.095,1.02,-.338),(.098,.88,-.325),.0095,.0095),cap(q,(.098,.875,-.325),(.099,.835,-.32),.017,.015))
def mantelet(P): # le bas de la capuche, posé sur les épaules
    y,z,x=P[...,1],P[...,2],np.abs(P[...,0]);Q=np.stack([x,y,z],-1);f=uni(.10,sup(P,(0,.96,.02),(.335,.17,.315),2.1),cap(Q,(0,.90,.03),(.34,.76,.03),.17,.135))
    return np.maximum(f-fronces(P,0,.02,PLI_COL),.80-.10*x-.10*np.maximum(-z,0)-y)
PLI_COL=tirage(43,8,.93,.09,.024,.12,(.5,1.),(.026,.038))
def boutons(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return sup(q,(9,.945,-.318),(.02,.02,.02),2)
# --- les bras
def epaule(P):
    y=P[...,1];f=uni(.09,cap(P,(.44,.675,.025),(.60,.60,.02),.156,.152),cap(P,E_,(.672,.25,.03),.140,.136),cap(P,(.672,.25,.03),C_,.142,.128));return np.maximum(f-fronces(P,.665,.03,PLI_BRAS)*ss(.66,.5,y)*ss(-.14,-.04,y),-.15-y)
def empbras(P):return np.maximum(epaule(P)-.007,np.where(P[...,2]<.02,.54,.46)+.30*(.62-P[...,0])-P[...,1])
def pochebras(P):return uni(.006,np.maximum(epaule(P)-.024,sup(P,(.86,.29,.02),(.14,.115,.092),6)),np.maximum(epaule(P)-.034,sup(P,(.86,.375,.02),(.14,.035,.1),6)))
def avant(P):y=P[...,1];f=uni(.06,cap(P,C_,W_,.136,.088),sup(P,(.70,-.20,.03),(.128,.22,.126),2.2));return np.maximum(f-fronces(P,.71,.02,PLI_AVANT)*ss(-.55,-.45,y),-.575-y)
def coude(P):return np.maximum(np.minimum(avant(P),epaule(P))-.012,sup(P,(.69,-.03,.18),(.105,.17,.15),5))
def manche(P,e):return cap(P,C_,W_,.134,.088)-e
def main(P):P=V(.735,-.64,-.03)+(P-V(.735,-.64,-.03))/1.2;return main_(P+V(-.07,-.02,0)+V(0,.02,0))*1.2
DOIGTS=((-.1,.105,.05),(-.052,.125,.02),(-.004,.118,0),(.04,.09,-.03))
def main_(P):
    f=sup(P,(.668,-.785,-.03),(.045,.115,.090),2.5)
    for z,l,a in DOIGTS:
        b=V(.668,-.875,z);m=b+V(-.018,-l*.62,-a*.4);n=m+V(-.055,-l*.42,-a*.3);f=uni(.010,f,cap(P,b,m,.0245,.0225),cap(P,m,n,.0225,.0175),sup(P,m,(.0245,.02,.0235),2))
    f=uni(.03,f,cap(P,(.655,-.76,-.1),(.632,-.845,-.155),.036,.027),cap(P,(.632,-.845,-.155),(.612,-.915,-.158),.027,.019),cap(P,(.665,-.62,-.03),(.667,-.72,-.03),.070,.062,(1.25,1,.9)))
    return uni(.008,f,sup(P,(.708,-.80,-.03),(.016,.055,.070),4)) # la plaque du dos de la main
def paume(P,k=1.2):return V(.735,-.64,-.03)+(P-V(.735,-.64,-.03))/k+V(-.07,0,0)
def coque(P):q=paume(P);return np.maximum(main(P)-.010,np.maximum(sup(q,(.72,-.872,-.03),(.05,.026,.088),4),.66-q[...,0])) # la barre des phalanges
def sangle(P):q=paume(P);return np.maximum(main(P)-.009,np.abs(q[...,1]+.695)-.020)
# --- les jambes
def cuisse(P):y=P[...,1];f=uni(.08,cap(P,H_,G_,.205,.150),sup(P,(.245,-1.12,-.02),(.195,.42,.205),2.1),sup(P,(.23,-.90,.07),(.185,.2,.19),2));return np.maximum(f-fronces(P,.25,0,PLI_CUISSE)*ss(-1.88,-1.76,y),-1.9-y)
def pochecuisse(P):return uni(.008,np.maximum(cuisse(P)-.032,sup(P,(.47,-1.27,.0),(.16,.165,.125),7)),np.maximum(cuisse(P)-.044,sup(P,(.47,-1.135,.0),(.17,.045,.135),7)))
def tibia(P):y=P[...,1];f=uni(.08,cap(P,G_,(.268,-2.28,.02),.152,.140),sup(P,(.265,-2.0,.06),(.148,.22,.150),2.1),sup(P,(.268,-2.20,.02),(.160,.12,.160),2.1));return np.maximum(f-fronces(P,.265,.02,PLI_TIBIA),-2.36-y)
def genou(P): # une genouillère cousue, en trois bandes
    y=P[...,1];return np.maximum(uni(.05,tibia(P),cuisse(P)*1.)-.026+.010*np.maximum(creux(y+1.70,.010),creux(y+1.83,.010)),sup(P,(.255,-1.765,-.2),(.128,.185,.17),6))
def tige(P):y=P[...,1];return np.maximum(uni(.05,cap(P,(.268,-2.1,.045),K_,.142,.116),cap(P,(.27,-2.6,.05),(.272,-2.74,.01),.118,.126))-.008*creux(y+2.52,.03)+.006*creux(y+2.44,.02)+.006*creux(y+2.60,.02),np.maximum(y+2.22,-2.78-y))
def pied(P):
    z,y=P[...,2],P[...,1];f=uni(.07,sup(P,(.275,-2.862,-.235),(.130,.108,.225),2.6),sup(P,(.275,-2.80,.04),(.116,.175,.142),2.5),cap(P,(.275,-2.60,.045),(.275,-2.795,-.12),.116,.106));return np.maximum(f+.010*creux(z+.29,.010)-.006*ss(-.29,-.31,z)-.007*ss(.06,.085,z)*ss(-2.68,-2.70,y),-2.945-y)
def semelle(P):
    f=uni(.06,sup(P,(.275,-2.94,-.225),(.142,.065,.250),3.2),sup(P,(.275,-2.94,.060),(.126,.065,.138),3.2));f=np.maximum(f,np.maximum(-3.-P[...,1],P[...,1]+2.905));return np.maximum(f,-(np.maximum(np.abs(np.mod(P[...,2]+.6,.075)-.0375)-.012,np.maximum(P[...,1]+2.955,.098-np.abs(P[...,0]-.275)))))
def lacets(P,bas):
    L=[];C=tige if not bas else pied;x,y,z=P[...,0]-.272,P[...,1],P[...,2];f=C(P)
    q=(y if not bas else (y+z*-.9)*.75);pas_=.062;u=np.mod(q,pas_)-pas_/2
    croix=np.minimum(np.abs(u-x*.42),np.abs(u+x*.42))-.0085;ok=np.maximum(np.abs(x)-.056,z+.02) if not bas else np.maximum(np.abs(x)-.056,np.maximum(np.maximum(y+2.60,-2.765-y),-.235-z));oe=np.sqrt((np.abs(x)-.060)**2+u*u)-.0125
    return np.maximum(np.maximum(f-.014,np.minimum(croix,oe)),np.maximum(ok-.014,z+.03))
def languette(P):return np.maximum(np.maximum(tige(P)-.004,np.abs(P[...,0]-.272)-.050),P[...,2]+.02)
def corps(): # le côté droit est à +X ; la gauche est son reflet, à l'écriture. Budget : moins de 8 000 triangles visibles
    U,B,H='UpperTorso_Corps','LowerTorso_Corps','Head_Corps';y=lambda P:P[...,1]
    tailler(U,'Veste',torse,(-.8,-.66,-.5),(.8,1.2,.5),.017,730,(('Flanc',flanc),('Empiece',empiece),('Patte',patte),('Poche',poche),('Rabat',rabat),('Detail',pression)));tailler(U,'Col',mantelet,(-.56,.62,-.46),(.56,1.24,.5),.016,310)
    tailler(B,'Pantalon',bassin,(-.56,-1.2,-.42),(.56,-.38,.42),.02,240);tailler(B,'Ceinture',ceinture,(-.56,-.68,-.42),(.56,-.52,.42),.013,150,(('Passant',passants),));tailler(B,'Metal',boucle,(-.2,-.7,-.4),(.2,-.5,-.22),.0085,80)
    tailler('LowerTorso_Pochette','Etui',etui,(.2,-.8,-.4),(.56,-.46,-.05),.010,70);tailler('LowerTorso_Torche','Torche',torche,(-.42,-.86,-.4),(-.24,-.4,-.18),.0085,120)
    tailler(H,'Peau',peau,(-.27,1.38,-.36),(.27,1.66,-.03),.0062,410);tailler(H,'Masque',cagoule,(-.36,.98,-.44),(.36,1.94,.04),.012,300);tailler(H,'Capuche',capuche,(-.46,.8,-.5),(.46,2.04,.58),.0165,510);tailler(H,'Ourlet',bord,(-.34,1.05,-.5),(.34,1.95,-.02),.011,200);tailler(H,'Cordon',cordons,(-.14,.78,-.38),(.14,1.2,-.26),.0055,90)
    tailler('Head_Yeux','Yeux',yeux,(-.18,1.44,-.30),(.18,1.59,-.20),.007,100);tailler('Head_Lunettes','Lunettes',lunettes,(-.38,1.38,-.48),(.38,1.68,.02),.011,230);tailler('Head_Lunettes','Verre',verre,(-.3,1.42,-.42),(.3,1.64,-.04),.012,90)
    tailler('RightUpperArm_Corps','Veste',epaule,(.26,-.24,-.28),(.94,.94,.32),.0155,270,(('Empiece',empbras),('Coude',coude)));tailler('RightUpperArm_Corps','Poche',pochebras,(.7,.14,-.14),(1.0,.45,.18),.011,60)
    tailler('RightLowerArm_Corps','Veste',avant,(.48,-.76,-.24),(.94,.18,.26),.014,225,(('Coude',coude),));tailler('RightHand_Corps','Gant',main,(.50,-1.3,-.32),(.92,-.54,.16),.0085,380,(('Coque',coque),('Sangle',sangle)))
    tailler('RightLowerArm_Laine','Laine',lambda P:np.maximum(manche(P,.016),np.maximum(y(P)+.5,-.69-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.012,90,(('Laine',lambda P:np.maximum(manche(P,.016+.007*np.sin(np.arctan2(P[...,2]+.03,P[...,0]-.73)*30)),np.maximum(y(P)+.5,-.69-y(P)))),))
    tailler('RightLowerArm_Cuir','Cuir',lambda P:np.maximum(manche(P,.020),np.maximum(y(P)+.49,-.71-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.012,90,(('Cuir',lambda P:np.maximum(manche(P,.016+.012*np.maximum(creux(y(P)+.52,.016),creux(y(P)+.66,.016))),np.maximum(y(P)+.49,-.71-y(P)))),))
    tailler('RightLowerArm_Long','Long',lambda P:np.maximum(manche(P,.022+.026*ss(-.6,-.34,y(P))),np.maximum(y(P)+.33,-.71-y(P))),(.5,-.74,-.26),(.98,-.28,.24),.013,130,(('Long',lambda P:np.maximum(manche(P,.038+.014*ss(-.6,-.34,y(P))),np.abs(y(P)+.5)-.022)),))
    tailler('RightUpperLeg_Corps','Pantalon',cuisse,(-.04,-2,-.32),(.56,-.52,.36),.0175,280,(('Renfort',genou),));tailler('RightUpperLeg_Corps','Poche',pochecuisse,(.3,-1.48,-.18),(.62,-1.04,.18),.012,80)
    tailler('RightLowerLeg_Corps','Pantalon',tibia,(.02,-2.5,-.28),(.52,-1.5,.3),.016,260,(('Renfort',genou),));tailler('RightLowerLeg_Corps','Botte',tige,(.08,-2.82,-.2),(.46,-2.18,.26),.013,120,(('Languette',languette),('Lacets',lambda P:lacets(P,0))))
    tailler('RightFoot_Corps','Botte',pied,(.1,-2.98,-.52),(.45,-2.46,.26),.0125,200,(('Lacets',lambda P:lacets(P,1)),));tailler('RightFoot_Corps','Semelle',lambda P:np.maximum(np.maximum(uni(.06,sup(P,(.275,-2.94,-.225),(.142,.065,.250),3.2),sup(P,(.275,-2.94,.060),(.126,.065,.138),3.2)),-3.-P[...,1]),P[...,1]+2.905),(.1,-3.02,-.52),(.45,-2.88,.24),.0125,90,(('Semelle',semelle),))
# --- la peinture : une image opaque par combinaison, la même découpe pour toutes
rgb=lambda *c:np.array(c,float)/255
SKINS={ # veste et pantalon, cagoule, gants, rangers, laine, crasse (couleur, dose), bandes réfléchissantes
 'noir':dict(v=rgb(60,62,67),m=rgb(70,71,74),g=rgb(60,62,66),b=rgb(44,43,44),l=rgb(44,45,48),s=rgb(92,88,82),d=.35),'mousse':dict(v=rgb(80,98,62),m=rgb(62,54,46),g=rgb(50,50,50),b=rgb(82,60,44),l=rgb(92,72,54),s=rgb(66,56,38),d=.55),
 'bordeaux':dict(v=rgb(118,40,46),m=rgb(66,54,48),g=rgb(92,58,42),b=rgb(70,50,42),l=rgb(80,54,42),s=rgb(58,40,32),d=.8),'nuit':dict(v=rgb(44,57,90),m=rgb(44,50,68),g=rgb(54,54,54),b=rgb(38,38,42),l=rgb(40,46,60),s=rgb(70,68,64),d=.35,reflet=1,torche=rgb(150,132,72)),
 'ocre':dict(v=rgb(182,130,44),m=rgb(44,45,48),g=rgb(56,52,48),b=rgb(82,62,46),l=rgb(70,56,40),s=rgb(78,54,26),d=.75),'os':dict(v=rgb(204,202,194),m=rgb(196,190,180),g=rgb(42,42,44),b=rgb(48,46,46),l=rgb(46,46,50),s=rgb(84,74,60),d=1.),
 'cuir':dict(v=rgb(84,56,40),m=rgb(46,42,40),g=rgb(52,40,34),b=rgb(44,36,32),l=rgb(54,42,34),s=rgb(120,92,66),d=.45,cuir=1),
 'cendre':dict(v=rgb(116,120,124),m=rgb(54,56,60),g=rgb(56,54,52),b=rgb(62,54,48),l=rgb(58,60,64),s=rgb(70,64,56),d=.6),'sarcelle':dict(v=rgb(54,102,102),m=rgb(50,56,58),g=rgb(60,52,46),b=rgb(70,56,46),l=rgb(64,60,54),s=rgb(60,58,46),d=.55),'brun':dict(v=rgb(122,96,70),m=rgb(58,50,44),g=rgb(54,48,44),b=rgb(66,50,40),l=rgb(72,58,46),s=rgb(62,48,34),d=.6)}
if os.environ.get('SEULS'):SKINS={k:SKINS[k] for k in dict.fromkeys(['noir']+os.environ['SEULS'].split())} # un essai rapide
COTE=1024
def tout(P): # la distance au corps entier, pour les creux où la lumière n'entre pas
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);d=np.full(P.shape[:-1],9.)
    for f in(torse,ceinture,bassin,mantelet,capuche,cagoule,peau,bord,epaule,avant,main,cuisse,tibia,tige,pied,semelle,genou,pochecuisse,pochebras,etui):d=np.minimum(d,f(Q))
    return d
def grain(P,f,g=0):
    v=0
    for k,a in((1,1.),(2.1,.55),(4.3,.32),(8.9,.2)):v=v+a*bru(P[...,[1,2,0]]*1.0,f*k,g+k*3.1)
    return v/2.07
def ligne(d,l=.0055):return np.exp(-(d/l)**2)
SORTIE=os.environ.get('SORTIE')
def coutures(P,me,z,zone_poche): # la distance à la couture la plus proche
    x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);c=np.full(len(P),9.);e=lambda *n:np.isin(z,n);tor,ua,la,ul,ll=[me==k for k in('UpperTorso','RightUpperArm','RightLowerArm','RightUpperLeg','RightLowerLeg')]
    def coud(ou,d):c[ou]=np.minimum(c[ou],np.abs(d[ou]))
    v=e('Veste','Flanc','Empiece');p=e('Pantalon');coud(tor&v&(zz<0),y-.60+.10*ax);coud(tor&v&(zz>=0),y-.40-.12*ax);coud(tor&v&(ax>.25)&(y<.36),np.abs(zz-.01)-.10-.05*ss(.1,-.4,y));coud(tor&v&(zz>0)&(y<.40),x);coud(tor&v,y+.50)
    coud(e('Patte'),np.abs(x+.012)-.034);coud(e('Capuche')&(y>1.3),ax-.115-.03*y);coud(e('Capuche','Ourlet'),ouverture(P)-.046);coud(e('Col'),y-.80+.10*ax+.10*np.maximum(-zz,0)-.035)
    q=PB(P);k=e('Poche')&tor;coud(k,np.maximum(np.abs(q[:,0])-.110,np.abs(q[:,1])-.128));k=e('Rabat');coud(k,np.maximum(np.abs(q[:,0])-.121,np.abs(q[:,1]-.128+.12*np.abs(q[:,0]))-.037))
    coud(ua&v,y-np.where(zz<.02,.54,.46)-.30*(.62-x));coud((ua|la)&v&(zz>0)&(y>.17),x-.68);coud((ua|la)&v,np.where(np.abs(zz-.03)<.1,x-.60,9));coud((ul|ll)&p&(x>.25),zz-.01);coud((ul|ll)&p&(x<.25),zz-.01);coud((me=='LowerTorso')&p,x);coud(la&v,y+.50)
    k=e('Coude');coud(k,np.maximum(np.abs(x-.69)-.088,np.abs(y+.03)-.152));k=e('Renfort');coud(k,np.maximum(np.abs(x-.255)-.112,np.abs(y+1.765)-.168));k=e('Poche')&ul;coud(k,np.maximum(np.abs(zz)-.108,np.abs(y+1.27)-.150));coud(k,y+1.175);k=e('Poche')&ua;coud(k,np.maximum(np.abs(zz-.02)-.078,np.abs(y-.29)-.10));coud(k,y-.342);coud(e('Ceinture'),np.abs(y+.6)-.042)
    b=e('Botte');coud(b&ll,y+2.25);coud(b&ll,np.abs(x-.272)-.074);coud(b&ll&(zz>.05),x-.272);coud(b&(me=='RightFoot'),zz+.272);coud(b&(me=='RightFoot'),zz-.052);coud(e('Etui'),y+.638);coud(e('Masque')&(y<1.44),x);return c
def relief(P,me,z): # la hauteur des petits plis, du tissage et des sillons
    dur=np.isin(z,('Peau','Yeux','Verre','Metal','Torche','Lunettes','Detail','Coque'));cote=np.isin(z,('Masque',));a=np.arctan2(P[:,0],-P[:,2]);return (1-dur)*(.0018*(plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4)*(1-cote)+.0010*grain(P,17.,3)-.0042*ligne(coutures(P,me,z,0),.0055)+.0011*cote*np.sin(a*95))
def peindre(objs):
    from PIL import Image
    for o in bpy.data.objects:o.select_set(False)
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0];bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(72),island_margin=.004);bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(margin=.004,rotate=True);bpy.ops.object.mode_set(mode='OBJECT')
    I=np.zeros((COTE,COTE,15),np.float32);M=np.zeros((COTE,COTE),bool)
    for si,(o,S) in enumerate(zip(objs,SUBS)):
        m=o.data;m.calc_loop_triangles();uv=np.array([l.uv for l in m.uv_layers[0].data]);v,t,n=S['v'],S['t'],S['n'];ao=0
        for h in(.05,.11,.2):ao=ao+np.clip(tout(v+n*h)/h,0,1)/3
        som=np.zeros_like(v);nb=np.zeros(len(v))
        for a,b in((0,1),(1,2),(2,0),(1,0),(2,1),(0,2)):np.add.at(som,t[:,a],v[t[:,b]]);np.add.at(nb,t[:,a],1)
        u=som/np.maximum(nb,1)[:,None]-v;co=-(u*n).sum(1)/(np.linalg.norm(u,axis=1)+.012);A=np.concatenate([v,ao[:,None],co[:,None],n],1)
        for q in m.loop_triangles:
            l=uv[list(q.loops)];c=l*COTE-.5;p=A[list(q.vertices)];lo=np.floor(c.min(0)-2).astype(int);hi=np.ceil(c.max(0)+2).astype(int);gx,gy=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1));d=(c[1,1]-c[2,1])*(c[0,0]-c[2,0])+(c[2,0]-c[1,0])*(c[0,1]-c[2,1])
            if abs(d)<1e-9:continue
            a=((c[1,1]-c[2,1])*(gx-c[2,0])+(c[2,0]-c[1,0])*(gy-c[2,1]))/d;b=((c[2,1]-c[0,1])*(gx-c[2,0])+(c[0,0]-c[2,0])*(gy-c[2,1]))/d;k=1-a-b;h=2/max(1,abs(d)**.5);ok=(a>-h)&(b>-h)&(k>-h)&(gx>=0)&(gy>=0)&(gx<COTE)&(gy<COTE)
            X,Y,a,b,k=gx[ok],gy[ok],a[ok],b[ok],k[ok];de=(a>=0)&(b>=0)&(k>=0);li=de|~M[Y,X];X,Y,a,b,k,de=X[li],Y[li],a[li],b[li],k[li],de[li];d1,d2=l[1]-l[0],l[2]-l[0];e1,e2=p[1,:3]-p[0,:3],p[2,:3]-p[0,:3];D=d1[0]*d2[1]-d2[0]*d1[1]
            if abs(D)<1e-12:continue
            T=(e1*d2[1]-e2*d1[1])/D;Bi=(e2*d1[0]-e1*d2[0])/D;I[Y,X,:8]=a[:,None]*p[0]+b[:,None]*p[1]+k[:,None]*p[2];I[Y,X,8:11]=T/np.linalg.norm(T);I[Y,X,11]=1 if np.cross(p[:,5:8].mean(0),T)@Bi>0 else -1;I[Y,X,12]=si+1;M[Y,X]|=de
    ici=I[...,12]>0;D=I[ici].astype(float);P,ao,co,N,T,sg,su=D[:,:3],D[:,3],np.clip(D[:,4],-1,1),D[:,5:8],D[:,8:11],D[:,11],D[:,12].astype(int)-1;N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
    z=np.array([S['zone'] for S in SUBS],dtype='<U12')[su];me=np.array([S['nom'].split('_')[0] for S in SUBS])[su];G=N.copy()
    for si,S in enumerate(SUBS): # les vrais volumes, fins, contre la surface allégée
        k=np.where(su==si)[0];p=P[k];F=[S['f']]+[f for _,f in S['det']];champ=lambda q:np.min([f(q) for f in F],0)
        for nom,f in S['det']:z[k[f(p)<.003]]=nom
        G[k]=gradient(champ,p,.0045)
    cav=np.zeros(len(P))
    for si,S in enumerate(SUBS):
        k=np.where(su==si)[0];p=P[k];F=[S['f']]+[f for _,f in S['det']];champ=lambda q:np.min([f(q) for f in F],0);c0=champ(p)
        for r,w in((.012,1.),(.03,.8)):cav[k]+=w*np.clip((np.mean([champ(p+V(*u)*r) for u in((1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1))],0)-c0)/r*3.2-.16*(r/.03),-1,1)
    G=np.where((G*N).sum(1)[:,None]>.25,G,N);e=.0035;h0=relief(P,me,z);dH=np.stack([relief(P+V(*u)*e,me,z)-h0 for u in((1,0,0),(0,1,0),(0,0,1))],1)/e;dH-=G*(dH*G).sum(1)[:,None];G=G-dH;G/=np.linalg.norm(G,axis=1)[:,None]
    T-=N*(T*N).sum(1)[:,None];T/=np.linalg.norm(T,axis=1)[:,None]+1e-9;B=np.cross(N,T)*sg[:,None];tn=np.stack([(G*T).sum(1),(G*B).sum(1),np.maximum((G*N).sum(1),.15)],1);tn/=np.linalg.norm(tn,axis=1)[:,None]
    x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);print('image remplie à',round(M.mean(),2));est=lambda *n:np.isin(z,n);toile=est('Veste','Pantalon','Col','Capuche','Ourlet','Patte','Poche','Rabat','Empiece','Flanc','Coude','Passant')
    gros,moyen,fin=grain(P,1.3,1),grain(P,4.,2),grain(P,17.,3);froisse=plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4;R_=np.random.default_rng(3).normal(0,1,len(P));bras,jambe,tor=np.char.find(me,'Arm')>=0,np.char.find(me,'Leg')>=0,me=='UpperTorso'
    c=coutures(P,me,z,0);sillon=ligne(c,.0045);fil=ligne(c-.012,.0032)*(np.sin((y+x*.7+zz*.7)*260)>-.2);bas=ss(-1.3,-2.4,y)*jambe+.8*est('Renfort')+.6*(me=='RightFoot')+.5*est('Poche')+.4*((me=='RightLowerArm')&(y>-.3))+.35*ss(-.2,-.5,y)*tor
    tache=ss(.05,.42,gros*.9+moyen*.55+fin*.18+bas*.55-.1);eclab=ss(.42,.56,moyen*.7+fin*.55+gros*.25+bas*.2);use=ss(.10,.42,co+.10*fin);plat=lambda A,fond:(lambda im:(im.__setitem__(ici,A),im)[1])(np.full((COTE,COTE)+A.shape[1:],fond,float))
    dossier=os.path.join(ICI,'..','..','modeles','monstres');sauve=lambda im,f,**k:Image.fromarray((np.clip(im,0,1)[::-1]*255+.5).astype(np.uint8)).save(f,**k)
    cu=est('Gant','Long','Cuir','Botte','Etui','Sangle','Languette');net=est('Peau','Yeux','Verre');ru=np.select([est('Verre'),est('Yeux'),est('Metal','Detail'),est('Torche','Lunettes','Coque'),cu|est('Ceinture'),est('Peau')],[.16,.62,.42,.5,.66,.72],.9)+.05*fin+.06*tache*(1-net)-.10*use*cu
    cartes=dict(NormalMap=plat(tn*.5+.5,0.),RoughnessMap=plat(np.clip(ru,.05,1),.9),MetalnessMap=plat(np.where(est('Metal','Detail'),.9,np.where(est('Torche'),.55,0.)),0.));cartes['NormalMap'][~ici]=(.5,.5,1)
    q=np.full(len(P),9.);r1=tor&est('Veste','Patte','Flanc','Poche');q[r1]=y[r1];k=(me=='RightUpperArm')&est('Veste');q[k]=y[k]-.10;k=(me=='RightLowerArm')&est('Veste','Coude');q[k]=y[k]+.27;k=(me=='RightLowerLeg')&est('Pantalon');q[k]=y[k]+2.2;q[tor&(ax<.06)&(zz<0)]=9;bande=np.abs(q)<.062
    couleurs={}
    for nom,S in SKINS.items():
        C=np.zeros((len(P),3));v=S['v']
        for ns,q_ in((('Veste','Pantalon','Col','Capuche','Ourlet','Patte','Poche','Rabat'),v),(('Empiece','Flanc','Coude','Passant'),v*.60+rgb(40,39,38)*.26),(('Cordon',),v*.35+rgb(60,58,54)*.4),(('Sangle','Coque'),S['g']*.62),(('Languette',),S['b']*.7),(('Masque',),S['m']),(('Gant','Long','Cuir'),S['g']),(('Botte',),S['b']),(('Laine',),S['l']),(('Renfort',),v*.28+rgb(62,54,44)*.62),(('Semelle',),rgb(30,29,29)),(('Lacets',),S['b']*.45),(('Ceinture',),rgb(50,47,45)),(('Etui',),rgb(74,56,42) if nom not in('noir','nuit','os') else rgb(48,48,51)),(('Torche',),S.get('torche',rgb(52,52,54))),(('Metal',),rgb(112,110,104)),(('Detail',),rgb(58,56,52)),(('Peau',),rgb(176,128,100)),(('Yeux',),rgb(196,188,178)),(('Lunettes',),rgb(38,38,41)),(('Verre',),rgb(34,38,43))):C[est(*ns)]=q_
        C[est('Poche','Patte')]*=.95;C[est('Rabat')]*=1.05;C[est('Ourlet','Col')]*=.97;cuir=cu|(toile if S.get('cuir') else False)
        if S.get('reflet'):C[bande]=rgb(196,196,66);C[np.abs(q)<.027]=rgb(196,198,194)
        plat_=C.copy();l=1+.11*gros+.06*moyen+.05*fin+R_*.018+froisse*.13*(toile|cuir);l=np.where(net,1+0*l,l)*np.where(net,.72+.28*ao,.36+.64*ao)*(1+np.where(cav>0,.20,.42)*np.where(net,.0,cav))*(.93+.09*G[:,1]);C=C*l[:,None];C=C*(1-.45*sillon)[:,None]+(fil*.16*(1-net))[:,None]*(v*.5+.35)
        d=np.clip(S['d']*(tache*.62+eclab*.55)*np.maximum(toile|est('Renfort','Masque','Laine'),cuir*.6),0,.9)*(1-net);C=C*(1-d[:,None])+S['s']*(l*d)[:,None];e=use*(.30*cuir+.17*toile+.25*est('Renfort','Metal','Torche','Semelle','Lunettes'));C=C*(1-e[:,None])+(C*1.25+.16)*e[:,None]
        k=est('Peau');u=ax[k]-OE[0];w=y[k]-OE[1];ro=np.sqrt((u/.062)**2+(w/.036)**2);C[k]=C[k]*(1-.40*np.exp(-(ro-.75)**2*5)*(1-.25*fin[k]))[:,None]+rgb(90,30,22)*(.20*np.exp(-(ro-.9)**2*7))[:,None] # cernes, paupières rougies
        F_=FENTE(P[k]);C[k]*=(1-.45*ss(-.030,.004,F_))[:,None];poil=np.exp(-((y[k]-1.571-.16*np.minimum(u,0)+.25*np.maximum(u-.01,0))/.0135)**4)*ss(-.062,-.045,u)*ss(.085,.05,u)*(.62+.38*np.sin((ax[k]*1.2+y[k]*.7)*900));C[k]=C[k]*(1-.85*poil[:,None])+rgb(34,24,20)*(.85*poil)[:,None]
        ci=np.exp(-(((np.abs(u)/.050)**2+np.where(w>0,(w/.0175)**2,(w/.0145)**2)-1.06)/.13)**2);C[k]*=(1-.75*ci*(w>-.004))[:,None] # le bord des cils
        k=est('Yeux');u=ax[k]-OE[0]+.004*np.sign(x[k])*0;w=y[k]-OE[1]-.001;r=np.sqrt(u*u+w*w);C[k]=C[k]*(1-.35*ss(.026,.05,np.abs(u)))[:,None]+rgb(150,40,30)*(.10*ss(.026,.05,np.abs(u)))[:,None];ir=ss(.0235,.0215,r);fi=.75+.25*np.sin(np.arctan2(w,u)*23)*ss(.008,.018,r)
        C[k]=C[k]*(1-ir[:,None])+(rgb(66,50,34)*fi[:,None]*(1.25-.8*ss(.014,.023,r))[:,None])*ir[:,None];C[k]*=(1-.94*ss(.0105,.009,r))[:,None];C[k]*=(1-.55*ss(.004,.022,w))[:,None];C[k]+=.85*ss(.0052,.0036,np.sqrt((u*np.sign(x[k])+.007)**2+(w-.008)**2))[:,None]
        k=est('Verre');C[k]+=(.20*ss(.03,.0,np.abs(y[k]-1.54-.35*x[k]-.03)-.012)+.10*ss(1.47,1.6,y[k]))[:,None]
        im=plat(C,0.);im[~ici]=v*.6;couleurs[nom]=im;pass
        if nom=='noir':calques=[('Ombres et plis (produit)',plat(np.repeat(np.clip(l,0,1)[:,None],3,1),1.),ici*1.,'multiply'),('Coutures',plat(np.zeros((len(P),3)),0.),plat(sillon*.45,0.),None),('Crasse',plat(np.tile(S['s'],(len(P),1)),0.),plat(d,0.),None),('Usure des bords',plat(np.ones((len(P),3)),1.),plat(e*.3,0.),None)];plats=plat_
    return cartes,couleurs,dict(z=z,plat=plat,ici=ici,toile=toile,bande=bande,q=q,calques=calques,plats=plats,est=est),sauve
def objets(): # un objet par morceau, à sa vraie taille
    L=[]
    for k,S in enumerate(SUBS):
        w=(S['v']+V(0,3,0))*AG-V(0,3,0);B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);m=bpy.data.meshes.new('s%d'%k);m.from_pydata(B(w).tolist(),[],S['t'].tolist());m.polygons.foreach_set('use_smooth',[True]*len(S['t']));m.normals_split_custom_set_from_vertices(B(S['n']).tolist());m.uv_layers.new(name='UVMap');o=bpy.data.objects.new('s%d'%k,m);bpy.context.scene.collection.objects.link(o);L.append(o)
        a=np.sort(np.concatenate([S['t'][:,[0,1]],S['t'][:,[1,2]],S['t'][:,[2,0]]]),1);seules=(np.unique(a,axis=0,return_counts=True)[1]==1).sum()
        if seules:print('OUVERT',S['nom'],S['zone'],seules)
    return L
def assembler(objs): # { pièce : sommets, faces, normales, uv par coin }, la gauche en reflet
    R={}
    for o,S in zip(objs,SUBS):
        uv=np.array([l.uv for l in o.data.uv_layers[0].data]).reshape(-1,3,2);w=(S['v']+V(0,3-.055*S['nom'].startswith('Head'),0))*AG-V(0,3,0);R.setdefault(S['nom'],[]).append((w,S['t'],S['n'],uv,S['zone']))
        if S['nom'].startswith('Right'):R.setdefault('Left'+S['nom'][5:],[]).append((w*V(-1,1,1),S['t'][:,::-1],S['n']*V(-1,1,1),uv[:,::-1],S['zone']))
    Q={}
    for nom,L in R.items():
        d=0;t=[]
        for a in L:t.append(a[1]+d);d+=len(a[0])
        Q[nom]=[np.concatenate([a[0] for a in L]),np.concatenate(t),np.concatenate([a[2] for a in L]),np.concatenate([a[3] for a in L])]
    return Q
def maillage(nom,v,t,n,uv,matiere=None):
    B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);m=bpy.data.meshes.new(nom);m.from_pydata(B(v).tolist(),[],t.tolist());m.polygons.foreach_set('use_smooth',[True]*len(t));m.normals_split_custom_set_from_vertices(B(n).tolist());u=m.uv_layers.new(name='UVMap');u.data.foreach_set('uv',uv.reshape(-1).tolist())
    if matiere:m.materials.append(matiere)
    o=bpy.data.objects.new(nom,m);bpy.context.scene.collection.objects.link(o);return o
def matiere(nom,D): # couleur, relief, brillance, métal ; D : le dossier des PNG
    m=bpy.data.materials.new('Survivant_'+nom);m.use_nodes=True;N=m.node_tree.nodes;L=m.node_tree.links.new;b=N['Principled BSDF']
    def im(f,brut):i=N.new('ShaderNodeTexImage');i.image=bpy.data.images.load(os.path.join(D,f));i.image.colorspace_settings.name='Non-Color' if brut else 'sRGB';return i.outputs[0]
    L(im('Survivant_%s_ColorMap.png'%nom,0),b.inputs['Base Color']);L(im('Survivant_RoughnessMap.png',1),b.inputs['Roughness']);L(im('Survivant_MetalnessMap.png',1),b.inputs['Metallic']);q=N.new('ShaderNodeNormalMap');L(im('Survivant_NormalMap.png',1),q.inputs['Color']);L(q.outputs[0],b.inputs['Normal']);return m
def vide():
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
def ecrire():
    vide();L=objets();cartes,couleurs,X,sauve=peindre(L);Q=assembler(L);D=os.path.join(ICI,'..','..','modeles','survivant');T=os.path.join(D,'textures');os.makedirs(T,exist_ok=True)
    for k,im in cartes.items():sauve(im,os.path.join(T,'Survivant_%s.png'%k))
    for k,im in couleurs.items():sauve(im,os.path.join(T,'Survivant_%s_ColorMap.png'%k))
    np.savez_compressed(os.path.join('/tmp','survivant_q.npz'),**{k+'|'+str(i):a for k,q in Q.items() for i,a in enumerate(q)})
    try:psd(X,os.path.join(D,'Survivant_calques.psd'))
    except Exception as e:print('PSD',repr(e))
    vide();J=[];tri={k:len(q[1]) for k,q in Q.items()};off=('Laine','Cuir','Lunettes');print(len(Q),'pièces',sum(tri.values()),'triangles, visibles au plus',sum(v for k,v in tri.items() if k.split('_')[1] not in('Laine','Cuir','Yeux')))
    for nom,q in Q.items():maillage(nom,*q);a,b=q[0].min(0),q[0].max(0);J.append(dict(n=nom,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(q[1])))
    def reperes():
        for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
            bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    reperes();f=os.path.join(ICI,'..','..','modeles','monstres','survivant');json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_materials='NONE')
    for nom in SKINS: # une matière par combinaison : un petit cube qui la porte, que le jeu recopie sur le corps
        vide();J=[];reperes();bpy.ops.mesh.primitive_cube_add(size=.2);o=bpy.context.object;o.name=o.data.name='Matiere';o.data.materials.append(matiere(nom,T));J.append(dict(n='Matiere',t=[.2]*3,c=[0,0,0],tri=12));f=os.path.join(ICI,'..','..','modeles','monstres','pbr_'+nom);json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_image_format='AUTO')
    if not os.environ.get('SEULS'):source(Q,D,T)
def psd(X,f): # le fichier de travail : un calque par matière, un calque de combinaison par variante, les ombres et la crasse au-dessus
    from PIL import Image;from psd_tools import PSDImage;from psd_tools.constants import BlendMode
    P_=PSDImage.new('RGB',(COTE,COTE));plat,est=X['plat'],X['est']
    def calque(nom,c,a,mode=None,vu=True):
        c=np.broadcast_to(np.asarray(c,float),(COTE,COTE,3));im=np.dstack([np.clip(c,0,1),np.clip(a,0,1)]);l=P_.create_pixel_layer(Image.fromarray((im[::-1]*255+.5).astype(np.uint8),'RGBA'),name=nom);l.visible=vu
        if mode:l.blend_mode=BlendMode.MULTIPLY
    m=lambda k:plat(k*1.,0.);tous=X['toile'];calque('Fond (peau, boucle, torche, renforts)',plat(X['plats'],0.),X['ici']*1.)
    for nom,S in SKINS.items():calque('Combinaison '+nom,S['v'],m(tous),vu=nom=='noir')
    calque('Bandes reflechissantes',plat(np.where((np.abs(X['q'])<.027)[:,None],rgb(196,198,194),rgb(196,196,66)),0.),m(X['bande']),vu=False);calque('Cagoule',SKINS['noir']['m'],m(est('Masque')));calque('Gants et poignets',SKINS['noir']['g'],m(est('Gant','Long','Cuir','Laine')));calque('Bottes',SKINS['noir']['b'],m(est('Botte')))
    for nom,c,a,mode in X['calques']:calque(nom,c,a,mode)
    P_.save(f)
OS={'LowerTorso':(None,(0,-.52,0),(0,-.74,0)),'UpperTorso':('LowerTorso',(0,-.52,0),(0,1.04,0)),'Head':('UpperTorso',(0,1.04,0),(0,1.95,0))}
for c_,s_ in(('Right',1),('Left',-1)):
    m_=lambda p:(p[0]*s_,p[1],p[2]);OS.update({c_+'UpperArm':('UpperTorso',m_(E_),m_(C_)),c_+'LowerArm':(c_+'UpperArm',m_(C_),m_(W_)),c_+'Hand':(c_+'LowerArm',m_(W_),m_((.735,-1.15,-.04))),c_+'UpperLeg':('LowerTorso',m_(H_),m_(G_)),c_+'LowerLeg':(c_+'UpperLeg',m_(G_),m_(K_)),c_+'Foot':(c_+'LowerLeg',m_(K_),m_((.275,-2.9,-.3)))})
def poids(membre,v): # { os : poids } : franc au milieu d'un membre, partagé autour des plis
    W={membre:np.ones(len(v))};w=v+V(0,3,0);w=w/AG-V(0,3,0)
    def partage(a,b,k): # k : la part de b
        W[a]=W[a]*(1-k);W[b]=W.get(b,0)+k
    if membre in('UpperTorso','LowerTorso'):k=ss(-.62,-.42,w[:,1]);partage(membre,'LowerTorso' if membre=='UpperTorso' else 'UpperTorso',1-k if membre=='UpperTorso' else k)
    c=membre[:5] if membre.startswith('Right') else membre[:4];m=membre[len(c):]
    plis_={'UpperArm':(('LowerArm',C_[1],-1),),'LowerArm':(('UpperArm',C_[1],1),('Hand',W_[1],-1)),'Hand':(('LowerArm',W_[1],1),),'UpperLeg':(('LowerLeg',G_[1],-1),),'LowerLeg':(('UpperLeg',G_[1],1),('Foot',K_[1],-1)),'Foot':(('LowerLeg',K_[1],1),)}
    for b,y0,s in plis_.get(m,()) if membre!='Head' else ():partage(membre,c+b,ss(-.10,.10,(w[:,1]-y0)*s))
    return W
def source(Q,D,T): # le .blend et les .fbx : un seul corps, un squelette aux noms R15, les accessoires à part
    vide();ad=bpy.data.armatures.new('Squelette');ar=bpy.data.objects.new('Squelette',ad);S=bpy.context.scene;S.collection.objects.link(ar);bpy.context.view_layer.objects.active=ar;ar.select_set(True);bpy.ops.object.mode_set(mode='EDIT');B=lambda p:(p[0]*AG,-p[2]*AG,(p[1]+3)*AG)
    for n,(p,a,b) in OS.items():
        e=ad.edit_bones.new(n);e.head,e.tail=B(a),B(b)
        if p:e.parent=ad.edit_bones[p]
    bpy.ops.object.mode_set(mode='OBJECT');M={k:matiere(k,T) for k in SKINS};G={}
    for nom,q in Q.items():m,k=nom.split('_');G.setdefault({'Corps':'Corps','Yeux':'Acc_Yeux','Lunettes':'Acc_Lunettes','Torche':'Acc_Torche','Pochette':'Acc_Pochette','Laine':'Poignets_Laine','Cuir':'Poignets_Cuir','Long':'Poignets_Longs'}[k],[]).append((m,q))
    for g,L in G.items():
        d=0;v,t,n,uv,W=[],[],[],[],{}
        for m,q in L:
            for b,w in poids(m,q[0]).items():W.setdefault(b,[]).append((d,w))
            v.append(q[0]+V(0,3,0));t.append(q[1]+d);n.append(q[2]);uv.append(q[3]);d+=len(q[0])
        o=maillage(g,np.concatenate(v),np.concatenate(t),np.concatenate(n),np.concatenate(uv),M['noir'])
        for b,l in W.items():
            vg=o.vertex_groups.new(name=b)
            for d0,w in l:
                for i in np.where(w>.001)[0]:vg.add([int(i+d0)],float(w[i]),'REPLACE')
        o.parent=ar;o.modifiers.new('Squelette','ARMATURE').object=ar;o.hide_render=g in('Acc_Yeux','Poignets_Cuir','Poignets_Longs')
    for m in M.values():m.use_fake_user=True
    bpy.ops.file.make_paths_relative() if 0 else None
    def fbx(noms,f):
        for o in bpy.data.objects:o.select_set(o==ar or o.name in noms)
        bpy.ops.export_scene.fbx(filepath=os.path.join(D,f),use_selection=True,object_types={'ARMATURE','MESH'},add_leaf_bones=False,bake_anim=False,mesh_smooth_type='FACE',use_tspace=False,path_mode='STRIP')
    fbx(('Corps',),'Survivant_Corps.fbx')
    for g in G:
        if g!='Corps':fbx((g,),'Survivant_%s.fbx'%g)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(D,'Survivant.blend'),relative_remap=True,compress=True)
MONTRE=dict(noir='LaineM',mousse='Laine',bordeaux='Cuir',nuit='Long',ocre='LongM',os='Laine',cuir='CuirM',cendre='Laine',sarcelle='Cuir',brun='Long') # la manchette ; M : le masque de protection
def apercu(f,tot): # APERCU=sortie.png : la planche, avec les quatre cartes ; POSE=1 : bras et jambes pliés, pour voir les plis des articulations
    import mathutils
    Z=np.load('/tmp/survivant_q.npz');Q={}
    for k in Z.files:a,b=k.split('|');Q.setdefault(a,{})[int(b)]=Z[k]
    T=os.path.join(ICI,'..','..','modeles','survivant','textures');noms=os.environ.get('SKINS','noir mousse bordeaux nuit ocre os').split();dos=os.environ.get('DOS');vide()
    for k,nom in enumerate(noms):
        m=matiere(nom,T);e=bpy.data.objects.new('e',None);bpy.context.scene.collection.objects.link(e);e.location=((len(noms)/2-.5-k)*2.25,0,0);e.rotation_euler=(0,0,math.radians(180 if dos else float(os.environ.get('TOUR',0))));g=MONTRE[nom]
        for n,q in Q.items():
            z=n.split('_')[1]
            if z in('Laine','Cuir','Long') and z!=g.strip('M') or z==('Yeux' if g[-1]=='M' else 'Lunettes'):continue
            maillage(n,q[0],q[1],q[2],q[3],m).parent=e
    S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=24;S.cycles.use_denoising=True;S.render.resolution_x,S.render.resolution_y=1600,800;S.view_settings.view_transform='AgX'
    w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.35,.4,.5,1);w.node_tree.nodes['Background'].inputs[1].default_value=.25
    if os.environ.get('SEUL'):S.render.film_transparent=True # SEUL=1 : sans sol ni fond, pour les vignettes des écrans
    else:bpy.ops.mesh.primitive_plane_add(size=40,location=(0,0,-3))
    for p,e,c,t in(((-4,6,4),500,(1,.85,.65),3),((5,3,2),260,(.6,.75,1),3),((0,-6,5),300,(.7,.8,1),2)):l=bpy.data.lights.new('l','AREA');l.energy,l.color,l.size=e,c,t;o=bpy.data.objects.new('l',l);o.location=p;S.collection.objects.link(o);import mathutils;o.rotation_euler=(mathutils.Vector((0,0,0))-o.location).to_track_quat('-Z','Y').to_euler()
    c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);S.collection.objects.link(o);S.camera=o
    if os.environ.get('GROS'):o.location=(0,4.6,1.2);c.lens=60;v=(0,0,1.25)
    else:o.location=(0,16,.6);c.lens=40;v=(0,0,-.32)
    o.rotation_euler=(mathutils.Vector(v)-o.location).to_track_quat('-Z','Y').to_euler();S.render.filepath=os.path.abspath(f);bpy.ops.render.render(write_still=True);print(tot,'triangles')
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if os.environ.get('APERCU'):apercu(os.environ['APERCU'],0)
    else:corps();ecrire()
