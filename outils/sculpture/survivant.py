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
PIECES={}
def tailler(nom,f,lo,hi,pas,cible):
    n=[int((h-l)/pas)+2 for l,h in zip(lo,hi)];g=np.stack(np.meshgrid(*[l+pas*np.arange(k) for l,k in zip(lo,n)],indexing='ij'),-1);d=f(g);d=np.pad(d,1,constant_values=.05)
    v,t,_,_=marching_cubes(d,0,spacing=(pas,)*3);v=v+V(*lo)-pas
    m=bpy.data.meshes.new('m');m.from_pydata(v.tolist(),[],t.tolist());o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,cible*.82/len(t))
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();v=np.array([x.co for x in e.vertices]);t=np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o)
    k=pas*.6;N=np.stack([f(v+V(*u)*k)-f(v-V(*u)*k) for u in((1,0,0),(0,1,0),(0,0,1))],1);N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
    c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (c*N[t].mean(1)).sum()<0:t=t[:,::-1]
    PIECES[nom]=(v,t,N)
# --- le corps : une combinaison de travail ample, serrée à la ceinture, sur des rangers
AG=1.1 # tout est agrandi depuis les pieds à la fin : (x, y, z) -> (x, y + 3, z) * AG - 3
E_,C_,W_,H_,G_,K_=(.62,.66,.02),(.69,-.02,.04),(.735,-.62,-.03),(.22,-.8,0),(.255,-1.72,-.02),(.275,-2.62,.05)
pr=lambda P,*c:P-V(*c)
def torse(P):
    y,x,z=P[...,1],np.abs(P[...,0]),P[...,2]
    f=uni(.15,sup(P,(0,.42,.01),(.52,.5,.325),2.5),sup(P,(0,-.2,.0),(.475,.40,.315),2.4),cap(P,(-.47,.66,.03),(.47,.66,.03),.185,.185),cap(P,(0,.7,.02),(0,.98,-.02),.28,.22))
    f=f-.026*plis(P,2.4,.4)*(.3+ss(.35,-.35,y))+.045*ss(-.42,-.56,y);return np.maximum(f,-.6-y)
def patte(P):return np.maximum(np.maximum(torse(P)-.018,np.abs(P[...,0])-.052),np.maximum(P[...,2]+.05,np.maximum(P[...,1]-.86,-.55-P[...,1])))
def poche(P): # deux poches zippées, en biais
    q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)-V(.25,.37,0);a=math.radians(-32);u=q[...,0]*math.cos(a)-q[...,1]*math.sin(a);v=q[...,0]*math.sin(a)+q[...,1]*math.cos(a);return np.maximum(np.maximum(torse(P)-.014,P[...,2]+.05),np.maximum(np.abs(u)-.125,np.abs(v)-.027))
def zips(P):
    q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)-V(.25,.37,0);a=math.radians(-32);u=q[...,0]*math.cos(a)-q[...,1]*math.sin(a);v=q[...,0]*math.sin(a)+q[...,1]*math.cos(a);return np.maximum(np.maximum(torse(P)-.022,P[...,2]+.05),np.maximum(np.abs(u)-.105,np.abs(v)-.008))
def bassin(P):
    f=uni(.12,sup(P,(0,-.7,.01),(.43,.29,.30)),cap(P,H_,(.24,-1.02,0),.215,.21),cap(P,(-.22,-.8,0),(-.24,-1.02,0),.215,.21));f=f-.016*plis(P,2.2,3)*ss(-.7,-1,P[...,1]);return np.maximum(f,-1.05-P[...,1]-.55*np.abs(P[...,0])+.1)
def ceint(P):return uni(.1,sup(P,(0,-.66,.01),(.425,.34,.295)),sup(P,(0,-.55,.01),(.42,.2,.29)))
def ceinture(P):return np.maximum(ceint(P)-.03,np.abs(P[...,1]+.6)-.056)
def boucle(P):return uni(.008,np.maximum(sup(P,(0,-.6,-.325),(.088,.064,.03),7),-sup(P,(0,-.6,-.36),(.05,.03,.026),7)),sup(P,(0,-.6,-.318),(.03,.05,.022),6),sup(P,(.13,-.6,-.31),(.03,.066,.03),6),sup(P,(-.13,-.6,-.31),(.03,.066,.03),6))
def etui(P): # à sa droite, une pochette ; à sa gauche, une torche éteinte
    q=P-V(.40,-.63,-.2);c,s_=math.cos(.62),math.sin(.62);q=np.stack([q[...,0]*c+q[...,2]*s_,q[...,1],-q[...,0]*s_+q[...,2]*c],-1)
    f=sup(q,(0,0,-.03),(.092,.115,.058),5);f=uni(.006,f,np.maximum(sup(q,(0,.045,-.04),(.099,.075,.062),5),0*f-1));return f
def torche(P):
    a,b=(-.345,-.47,-.3),(-.365,-.79,-.275);return uni(.012,cap(P,a,b,.036,.036),np.maximum(cap(P,(-.342,-.43,-.303),(-.348,-.51,-.297),.058,.052),P[...,1]+.43),np.maximum(np.abs(P[...,1]+.61)-.03,cap(P,a,b,.047,.047)))
def crane(P):
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2]
    f=uni(.1,sup(P,(0,1.56,.0),(.268,.315,.30),2.25),sup(P,(0,1.34,-.07),(.19,.2,.205),2.3),cap(P,(0,1.0,.02),(0,1.35,0),.16,.17));return uni(.06,f,cap(P,(0,1.5,-.262),(0,1.41,-.30),.02,.045))
FENTE=lambda P:sup(P,(0,1.548,-.3),(.196,.066,.2),4) # par où l'on voit ses yeux
def peau(P):return np.maximum(crane(P),FENTE(P)-.03)
def cagoule(P):
    x,y=np.abs(P[...,0]),P[...,1];f=crane(P)-.026-.006*plis(P,3.5,4)*ss(1.45,1.3,y);return np.maximum(moins(.012,f,FENTE(P)),np.maximum(P[...,2]+.02+.0*y,1.12-y-9))
def yeux(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return sup(q,(.093,1.538,-.281),(.0235,.040,.018),2.1)
def sourcils(P):q=np.stack([np.abs(P[...,0]),P[...,1]+.10*(np.abs(P[...,0])-.1),P[...,2]],-1);return cap(q,(.058,1.6,-.288),(.132,1.6,-.266),.0115,.0095,(1,1,.8))
def lunettes_(P,e):q=np.stack([P[...,0],P[...,1]+.05*ss(.0,.06,.06-np.abs(P[...,0]))*0,P[...,2]],-1);return np.maximum(crane(P)-e,sup(q,(0,1.555,-.3),(.232,.112,.22),4.5))
def lunettes(P):return np.maximum(uni(.01,lunettes_(P,.085)),-np.maximum(crane(P)-.3,sup(P,(0,1.555,-.42),(.188,.074,.14),4.5)))
def verre(P):return np.maximum(crane(P)-.066,sup(P,(0,1.555,-.3),(.196,.084,.2),4.5))
def ouverture(P):return sup(P,(0,1.52,-.38),(.215,.285,.26),2.6)
def capuche(P):
    y,x,z=P[...,1],np.abs(P[...,0]),P[...,2]
    f=uni(.10,sup(P,(0,1.585,.03),(.325,.365,.36),2.2),cap(P,(0,1.12,.05),(0,1.4,.04),.25,.265),sup(P,(0,1.64,.2),(.21,.27,.24),2),cap(P,(0,1.27,-.07),(0,1.08,-.03),.25,.27))
    f=f+.009*creux(x-.13-.03*y,.012)*ss(1.5,1.7,y)-.018*plis(P,2.4,1.1)*ss(1.55,1.15,y);return np.maximum(moins(.025,f,ouverture(P)),.98-.1*z-y)
def bord(P):return np.maximum(np.maximum(np.abs(ouverture(P)-.016)-.024,capuche(P)-.017),P[...,2]+.02)
def mantelet(P): # le bas de la capuche, posé sur les épaules comme un col large
    y,z,x=P[...,1],P[...,2],np.abs(P[...,0]);f=uni(.09,sup(P,(0,.92,.03),(.43,.19,.35),2.2),sup(P,(0,1.04,.05),(.33,.15,.32),2.1));f=f-.02*plis(P,2.0,6)
    return np.maximum(np.maximum(f,.845+.12*x-.05*z-y-.03),np.minimum(0*y-1,0))
def boutons(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return sup(q,(.15,.945,-.318),(.022,.022,.022),2)
def epaule(P):f=uni(.08,cap(P,(.55,.66,.02),(.61,.58,.02),.185,.18),cap(P,E_,C_,.18,.142));return np.maximum(f-.026*plis(P,2.6,2)*(.35+ss(.45,.05,P[...,1]))*ss(-.14,-.02,P[...,1]),-.15-P[...,1])
def pochebras(P):return np.maximum(epaule(P)-.026,sup(P,(.86,.33,.02),(.14,.125,.1),6))
def avant(P):y=P[...,1];f=uni(.06,cap(P,C_,W_,.148,.098),sup(P,(.70,-.2,.02),(.142,.24,.138)));return f-.027*plis(P,2.7,3.1)*ss(-.62,-.35,y)-.0*y
def manche(P,e):return cap(P,C_,W_,.146,.098)-e
def main(P):P=V(.735,-.64,-.03)+(P-V(.735,-.64,-.03))/1.3;return main_(P+V(-.07,-.02,0)+V(0,.02,0))*1.3
def main_(P):
    f=sup(P,(.668,-.785,-.03),(.05,.115,.092),2.5)
    for z,l,a in((-.1,.105,.05),(-.052,.125,.02),(-.004,.118,0),(.04,.09,-.03)):
        b=V(.668,-.875,z);m=b+V(-.014,-l*.62,-a*.4);f=uni(.014,f,cap(P,b,m,.0265,.025),cap(P,m,m+V(-.045,-l*.5,-a*.3),.025,.02))
    f=uni(.03,f,cap(P,(.655,-.76,-.1),(.635,-.845,-.155),.035,.028),cap(P,(.635,-.845,-.155),(.622,-.905,-.16),.028,.021),cap(P,(.665,-.62,-.03),(.667,-.72,-.03),.072,.066,(1.25,1,.9)))
    return uni(.01,f,sup(P,(.715,-.80,-.03),(.018,.055,.072),4)) # la plaque du dos de la main
def cuisse(P):y=P[...,1];f=uni(.08,cap(P,H_,G_,.21,.162),sup(P,(.245,-1.1,-.01),(.208,.42,.215)));return np.maximum(f-.026*plis(P,2.5,.9)*(.35+ss(-1.15,-1.6,y))*ss(-1.88,-1.75,y),-1.9-y)
def pochecuisse(P):return uni(.008,np.maximum(cuisse(P)-.034,sup(P,(.47,-1.26,.0),(.14,.165,.13),7)),np.maximum(cuisse(P)-.046,sup(P,(.47,-1.13,.0),(.15,.045,.14),7)))
def tibia(P):y=P[...,1];f=uni(.08,cap(P,G_,(.27,-2.3,.02),.168,.158),sup(P,(.27,-2.27,.02),(.178,.17,.178)));return np.maximum(f-.03*plis(P,2.3,2.2)*(.3+ss(-2.0,-2.3,y)),-2.43-y)
def genou(P):return np.maximum(uni(.05,tibia(P),cuisse(P)*1.)-.02,sup(P,(.255,-1.77,-.2),(.152,.19,.16),6))
def tige(P):y=P[...,1];return np.maximum(uni(.05,cap(P,(.27,-2.3,.04),K_,.128,.112),cap(P,(.27,-2.6,.04),(.272,-2.72,.0),.115,.12)),np.maximum(y+2.28,-2.78-y))
def pied(P):
    f=uni(.07,sup(P,(.275,-2.855,-.21),(.135,.12,.235),2.7),sup(P,(.275,-2.8,.03),(.118,.17,.145),2.6),cap(P,(.275,-2.62,.04),(.275,-2.78,-.06),.112,.115));return np.maximum(f+.009*creux(P[...,2]+.27,.012)*ss(-2.9,-2.86,P[...,1]),-2.945-P[...,1])
def semelle(P):
    f=uni(.06,sup(P,(.275,-2.94,-.21),(.15,.065,.255),3.6),sup(P,(.275,-2.94,.055),(.13,.065,.14),3.6));f=np.maximum(f,np.maximum(-3.-P[...,1],P[...,1]+2.905));return np.maximum(f,-(np.maximum(np.abs(np.mod(P[...,2]+.6,.09)-.045)-.014,np.maximum(P[...,1]+2.955,.105-np.abs(P[...,0]-.275)))))
def lacets(P,bas):
    L=[];av=lambda y:-.075 if y>-2.62 else -.075-(-2.62-y)*.95
    for k in range(3):
        y0=(-2.36-k*.095) if not bas else (-2.655-k*.06);y1=y0-(.06 if not bas else .035)
        for a,b in((-1,1),(1,-1)):L.append(cap(P,(.272+a*.045,y0,av(y0)-(.012 if not bas else .038)),(.272+b*.045,y1,av(y1)-(.012 if not bas else .038)),.0095,.0095))
    return uni(.004,*L)
def droite(nom,f,lo,hi,pas,cible): # le côté droit du corps est à +X ; la gauche est son reflet
    m,z=nom.split('_');tailler('Right'+nom,f,lo,hi,pas,cible);v,t,n=PIECES['Right'+nom];PIECES['Left'+nom]=(v*V(-1,1,1),t[:,::-1],n*V(-1,1,1))
def corps():
    T='UpperTorso_';tailler(T+'Veste',torse,(-.8,-.66,-.5),(.8,1.12,.5),.017,2300);tailler(T+'Col',mantelet,(-.56,.74,-.46),(.56,1.24,.5),.015,900);tailler(T+'Patte',patte,(-.08,-.6,-.48),(.08,.9,0),.009,420);tailler(T+'Poche',poche,(-.4,.22,-.46),(.4,.52,-.1),.009,420);tailler(T+'Detail',zips,(-.4,.24,-.46),(.4,.5,-.1),.0065,300);tailler(T+'Metal',boutons,(-.2,.91,-.36),(.2,.98,-.28),.006,120)
    B='LowerTorso_';tailler(B+'Pantalon',bassin,(-.56,-1.2,-.42),(.56,-.38,.42),.019,700);tailler(B+'Cuir',ceinture,(-.56,-.68,-.42),(.56,-.52,.42),.013,460);tailler(B+'Metal',boucle,(-.2,-.7,-.4),(.2,-.5,-.24),.0075,420);tailler(B+'Etui',etui,(.24,-.8,-.4),(.56,-.46,-.05),.009,260);tailler(B+'Torche',torche,(-.44,-.86,-.4),(-.26,-.4,-.2),.0085,420)
    H='Head_';tailler(H+'Peau',peau,(-.3,1.42,-.34),(.3,1.68,0),.012,260);tailler(H+'Masque',cagoule,(-.36,.96,-.42),(.36,1.94,.36),.0145,1500);tailler(H+'Yeux',yeux,(-.14,1.48,-.32),(.14,1.6,-.25),.0055,160);tailler(H+'Sourcil',sourcils,(-.17,1.56,-.32),(.17,1.64,-.24),.0055,140)
    tailler(H+'Lunettes',lunettes,(-.34,1.4,-.44),(.34,1.72,.02),.011,700);tailler(H+'Verre',verre,(-.3,1.44,-.42),(.3,1.68,-.04),.011,300);tailler(H+'Capuche',capuche,(-.46,.8,-.46),(.46,2.04,.58),.016,1700);tailler(H+'Ourlet',bord,(-.32,1.1,-.46),(.32,1.9,0),.011,560)
    y=lambda P:P[...,1]
    droite('UpperArm_Veste',epaule,(.32,-.24,-.28),(.94,.94,.32),.016,900);droite('UpperArm_Poche',pochebras,(.7,.16,-.14),(1.0,.5,.18),.010,220);droite('LowerArm_Veste',avant,(.48,-.76,-.24),(.94,.18,.26),.014,800);droite('Hand_Gant',main,(.52,-1.3,-.32),(.92,-.54,.16),.0098,1000)
    droite('LowerArm_Laine',lambda P:np.maximum(manche(P,.006+.006*np.sin(np.arctan2(P[...,2]+.03,P[...,0]-.73)*22)),np.maximum(y(P)+.5,-.69-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.009,520)
    droite('LowerArm_Cuir',lambda P:np.maximum(manche(P,.012+.010*np.maximum(creux(y(P)+.52,.016),creux(y(P)+.66,.016))),np.maximum(y(P)+.49,-.71-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.010,340)
    droite('LowerArm_Long',lambda P:uni(.008,np.maximum(manche(P,.016+.028*ss(-.6,-.34,y(P))),np.maximum(y(P)+.33,-.71-y(P))),np.maximum(manche(P,.034+.014*ss(-.6,-.34,y(P))),np.abs(y(P)+.5)-.022)),(.5,-.74,-.26),(.98,-.28,.24),.011,560)
    droite('UpperLeg_Pantalon',cuisse,(-.04,-2,-.32),(.56,-.52,.32),.018,900);droite('UpperLeg_Poche',pochecuisse,(.32,-1.46,-.18),(.6,-1.04,.18),.0115,340);droite('LowerLeg_Pantalon',tibia,(.02,-2.5,-.28),(.52,-1.5,.28),.016,900);droite('LowerLeg_Renfort',genou,(.06,-2.0,-.38),(.44,-1.54,-.0),.012,360)
    droite('LowerLeg_Botte',tige,(.1,-2.82,-.2),(.44,-2.24,.24),.013,360);droite('LowerLeg_Lacets',lambda P:lacets(P,0),(.18,-2.66,-.2),(.36,-2.3,-.04),.0068,420);droite('Foot_Botte',pied,(.1,-2.98,-.5),(.44,-2.48,.24),.013,560);droite('Foot_Lacets',lambda P:lacets(P,1),(.18,-2.86,-.36),(.36,-2.6,-.08),.0068,360);droite('Foot_Semelle',semelle,(.1,-3.02,-.5),(.45,-2.88,.24),.011,420)
# --- la peinture : une image opaque par combinaison, la même découpe pour toutes
rgb=lambda *c:np.array(c,float)/255
SKINS={ # veste et pantalon, cagoule, gants, rangers, laine, crasse (couleur, dose), bandes réfléchissantes
 'noir':dict(v=rgb(60,62,67),m=rgb(70,71,74),g=rgb(60,62,66),b=rgb(44,43,44),l=rgb(44,45,48),s=rgb(92,88,82),d=.35),'mousse':dict(v=rgb(74,106,68),m=rgb(62,54,46),g=rgb(50,50,50),b=rgb(82,60,44),l=rgb(92,72,54),s=rgb(66,56,38),d=.55),
 'bordeaux':dict(v=rgb(118,40,46),m=rgb(66,54,48),g=rgb(92,58,42),b=rgb(70,50,42),l=rgb(80,54,42),s=rgb(58,40,32),d=.8),'nuit':dict(v=rgb(44,57,90),m=rgb(44,50,68),g=rgb(54,54,54),b=rgb(38,38,42),l=rgb(40,46,60),s=rgb(70,68,64),d=.35,reflet=1,torche=rgb(150,132,72)),
 'ocre':dict(v=rgb(182,130,44),m=rgb(44,45,48),g=rgb(56,52,48),b=rgb(82,62,46),l=rgb(70,56,40),s=rgb(78,54,26),d=.75),'os':dict(v=rgb(204,202,194),m=rgb(196,190,180),g=rgb(42,42,44),b=rgb(48,46,46),l=rgb(46,46,50),s=rgb(84,74,60),d=1.),
 'cuir':dict(v=rgb(84,56,40),m=rgb(46,42,40),g=rgb(52,40,34),b=rgb(44,36,32),l=rgb(54,42,34),s=rgb(120,92,66),d=.45,cuir=1),
 'cendre':dict(v=rgb(116,120,124),m=rgb(54,56,60),g=rgb(56,54,52),b=rgb(62,54,48),l=rgb(58,60,64),s=rgb(70,64,56),d=.6),'sarcelle':dict(v=rgb(54,102,102),m=rgb(50,56,58),g=rgb(60,52,46),b=rgb(70,56,46),l=rgb(64,60,54),s=rgb(60,58,46),d=.55),'brun':dict(v=rgb(122,96,70),m=rgb(58,50,44),g=rgb(54,48,44),b=rgb(66,50,40),l=rgb(72,58,46),s=rgb(62,48,34),d=.6)}
COTE=1024
def tout(P): # la distance au corps entier, pour les creux où la lumière n'entre pas
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);d=np.full(P.shape[:-1],9.)
    for f in(torse,ceinture,bassin,mantelet,capuche,cagoule,epaule,avant,main,cuisse,tibia,tige,pied,semelle,genou,pochecuisse,pochebras,etui):d=np.minimum(d,f(Q))
    return d
def grain(P,f,g=0):
    v=0
    for k,a in((1,1.),(2.1,.55),(4.3,.32),(8.9,.2)):v=v+a*bru(P[...,[1,2,0]]*1.0,f*k,g+k*3.1)
    return v/2.07
def ligne(d,l=.0055):return np.exp(-(d/l)**2)
def peindre(objs):
    from PIL import Image
    for o in bpy.data.objects:o.select_set(False)
    for o in objs:o.select_set(True)
    bpy.context.view_layer.objects.active=objs[0];bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(70),island_margin=.004);bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(margin=.004,rotate=True);bpy.ops.object.mode_set(mode='OBJECT')
    Z=sorted({o.name.split('_')[1] for o in objs});ME=sorted({o.name.split('_')[0] for o in objs});I=np.zeros((COTE,COTE,8),np.float32);M=np.zeros((COTE,COTE),bool)
    for o in objs:
        m=o.data;m.calc_loop_triangles();uv=np.array([l.uv for l in m.uv_layers[0].data]);v,t,n=PIECES[o.name];P=v
        ao=0
        for h in(.05,.11,.2):ao=ao+np.clip(tout(P+n*h)/h,0,1)/3
        som=np.zeros_like(v);nb=np.zeros(len(v))
        for a,b in((0,1),(1,2),(2,0),(1,0),(2,1),(0,2)):np.add.at(som,t[:,a],v[t[:,b]]);np.add.at(nb,t[:,a],1)
        u=som/np.maximum(nb,1)[:,None]-v;co=-(u*n).sum(1)/(np.linalg.norm(u,axis=1)+.012)
        A=np.concatenate([v,ao[:,None],co[:,None],n[:,2:]],1);zi,mi=Z.index(o.name.split('_')[1]),ME.index(o.name.split('_')[0])
        for q in m.loop_triangles:
            c=uv[list(q.loops)]*COTE-.5;p=A[list(q.vertices)];lo=np.floor(c.min(0)-2).astype(int);hi=np.ceil(c.max(0)+2).astype(int);gx,gy=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1));d=(c[1,1]-c[2,1])*(c[0,0]-c[2,0])+(c[2,0]-c[1,0])*(c[0,1]-c[2,1])
            if abs(d)<1e-9:continue
            a=((c[1,1]-c[2,1])*(gx-c[2,0])+(c[2,0]-c[1,0])*(gy-c[2,1]))/d;b=((c[2,1]-c[0,1])*(gx-c[2,0])+(c[0,0]-c[2,0])*(gy-c[2,1]))/d;k=1-a-b;h=2/max(1,abs(d)**.5);ok=(a>-h)&(b>-h)&(k>-h)&(gx>=0)&(gy>=0)&(gx<COTE)&(gy<COTE)
            X,Y,a,b,k=gx[ok],gy[ok],a[ok],b[ok],k[ok];li=((a>=0)&(b>=0)&(k>=0))|~M[Y,X];X,Y,a,b,k=X[li],Y[li],a[li],b[li],k[li];I[Y,X,:6]=a[:,None]*p[0]+b[:,None]*p[1]+k[:,None]*p[2];I[Y,X,6],I[Y,X,7]=zi+1,mi;M[Y,X]|=(a>=0)&(b>=0)&(k>=0)
    ici=I[...,6]>0;D=I[ici];P,ao,co,nz=D[:,:3].astype(float),D[:,3],np.clip(D[:,4],-1,1),D[:,5];z=np.array([''] + Z)[D[:,6].astype(int)];me=np.array(ME)[D[:,7].astype(int)];x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);print('image remplie à',round(M.mean(),2))
    est=lambda *n:np.isin(z,n);toile=est('Veste','Pantalon','Col','Capuche','Ourlet','Patte','Poche')
    gros,moyen,fin=grain(P,1.3,1),grain(P,4.,2),grain(P,17.,3);froisse=plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4
    R_=np.random.default_rng(3).normal(0,1,len(P))
    # les coutures : un sillon, et le fil clair juste à côté
    c=np.full(len(P),9.);bras,jambe=np.char.find(me,'Arm')>=0,np.char.find(me,'Leg')>=0;tor=me=='UpperTorso'
    def coud(ou,d):c[ou]=np.minimum(c[ou],np.abs(d[ou]))
    v_=est('Veste');coud(tor&v_,y-.54+.10*ax);coud(tor&v_&(zz>0),x);coud(tor&v_,ax-.36-.05*y);coud(tor&v_,y+.47);coud(est('Patte'),ax-.04);coud(est('Capuche'),ax-.13-.03*y);coud(est('Ourlet'),ouverture(P)-.03)
    coud((me=='RightUpperArm')&v_,y-.5-.35*(x-.6));coud(bras&v_&(zz>0),x-.68);coud((me=='RightUpperArm')&v_,y-.03);coud(jambe&est('Pantalon')&(x>.25),zz-.01);coud((me=='LowerTorso')&est('Pantalon')&(zz<0),x);coud(jambe&est('Pantalon'),y+2.37)
    k=est('Renfort');coud(k,np.maximum(np.abs(x-.255)-.128,np.abs(y+1.77)-.165));k=est('Poche')&(me=='RightUpperLeg');coud(k,np.maximum(np.abs(zz)-.108,np.abs(y+1.26)-.145));coud(k,y+1.175);k=est('Poche')&(me=='RightUpperArm');coud(k,np.maximum(np.abs(zz-.02)-.08,np.abs(y-.33)-.105));coud(k,y-.39);coud(est('Cuir')&(me=='LowerTorso'),np.abs(y+.6)-.044)
    coud(est('Botte'),y+2.33);coud(est('Botte')&(me=='RightFoot'),zz+.27);coud(est('Botte')&(me=='RightLowerLeg'),np.abs(x-.272)-.06);coud(est('Etui'),y+.625)
    sillon=ligne(c,.0045);fil=ligne(c-.012,.0032)*(np.sin((y+x*.7+zz*.7)*260)>-.2)
    bas=ss(-1.3,-2.4,y)*jambe+.7*est('Renfort')+.5*((me=='RightLowerArm')&(y>-.3))+.35*ss(-.2,-.5,y)*tor
    tache=ss(.05,.42,gros*.9+moyen*.55+fin*.18+bas*.55-.1);eclab=ss(.42,.56,moyen*.7+fin*.55+gros*.25+bas*.2);use=ss(.10,.42,co+.10*fin)
    sortie=[]
    for nom,S in SKINS.items():
        C=np.zeros((len(P),3));v=S['v'];gr=lambda *n:est(*n)
        for ns,q in((('Veste','Pantalon','Col','Capuche','Ourlet','Patte','Poche'),v),(('Masque',),S['m']),(('Gant','Long','Cuir'),S['g']),(('Botte',),S['b']),(('Laine',),S['l']),(('Renfort',),v*.28+rgb(62,54,44)*.62),(('Semelle',),rgb(30,29,29)),(('Lacets',),S['b']*.45),(('Etui',),rgb(74,56,42) if nom not in('noir','nuit','os') else rgb(48,48,51)),(('Torche',),S.get('torche',rgb(52,52,54))),(('Metal',),rgb(112,110,104)),(('Detail',),rgb(58,56,52)),(('Peau',),rgb(214,160,122)),(('Yeux',),rgb(22,18,18)),(('Sourcil',),rgb(52,36,28)),(('Lunettes',),rgb(38,38,41)),(('Verre',),rgb(34,38,43))):C[gr(*ns)]=q
        C[est('Cuir')&(me=='LowerTorso')]=rgb(50,47,45);C[est('Poche','Patte')]*=.96;C[est('Ourlet','Col')]*=.97
        net=est('Peau','Yeux','Verre','Sourcil');cu=est('Gant','Long','Cuir','Botte','Etui')|(toile if S.get('cuir') else False)
        if S.get('reflet'):
            q=np.full(len(P),9.);q[tor&(v_|est('Patte'))]=(y+.0)[tor&(v_|est('Patte'))];q[(me=='RightUpperArm')&v_]=(y-.10)[(me=='RightUpperArm')&v_];q[(me=='RightLowerArm')&v_]=(y+.27)[(me=='RightLowerArm')&v_];q[(me=='RightLowerLeg')&est('Pantalon')]=(y+2.2)[(me=='RightLowerLeg')&est('Pantalon')];q[tor&(ax<.06)&(zz<0)]=9
            C[np.abs(q)<.062]=rgb(196,196,66);C[np.abs(q)<.027]=rgb(196,198,194)
        l=1+.11*gros+.06*moyen+.05*fin+R_*.018+froisse*.19*(toile|cu);l=np.where(net,1+.0*l,l);l=l*np.where(net,.72+.28*ao,.40+.60*ao);C=C*l[:,None]
        C=C*(1-.45*sillon)[:,None]+(fil*.16*(1-net))[:,None]*(v*.5+.35)
        d=np.clip(S['d']*(tache*.62+eclab*.55)*np.maximum(toile|est('Renfort','Masque','Laine'),cu*.6),0,.9)*(1-net);C=C*(1-d[:,None])+S['s']*(l*d)[:,None]
        e=use*(.30*cu+.17*toile+.25*est('Renfort','Metal','Torche','Semelle','Lunettes'));C=C*(1-e[:,None])+(C*1.25+.16)*e[:,None]
        k=est('Peau');C[k]*=(1-.22*ss(1.50,1.485,y[k])-.25*ss(1.59,1.615,y[k])-.0*ax[k])[:,None];k=est('Verre');C[k]+=(.20*ss(.03,.0,np.abs(y[k]-1.565-.35*x[k]-.03)-.012)+.10*ss(1.5,1.62,y[k]))[:,None]
        im=np.zeros((COTE,COTE,3));im[:]=v*.6;im[ici]=np.clip(C,0,1);f=os.path.join(ICI,'..','..','modeles','monstres','survivant_%s.jpg'%nom);Image.fromarray((im[::-1]*255).astype(np.uint8)).save(f,quality=93)
def ecrire():
    J=[];tot=0
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
    for nom,(v,t,n) in PIECES.items():
        v=(v+V(0,3,0))*AG-V(0,3,0)
        B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);m=bpy.data.meshes.new(nom);m.from_pydata(B(v).tolist(),[],t.tolist());m.polygons.foreach_set('use_smooth',[True]*len(t));m.normals_split_custom_set_from_vertices(B(n).tolist());m.uv_layers.new(name='UVMap')
        o=bpy.data.objects.new(nom,m);bpy.context.scene.collection.objects.link(o);a,b=v.min(0),v.max(0);J.append(dict(n=nom,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)));tot+=len(t)
        s=np.sort(np.concatenate([t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]]),1);seules=(np.unique(s,axis=0,return_counts=True)[1]==1).sum()
        if seules:print('OUVERT',nom,seules)
    objs=[o for o in bpy.data.objects if not o.name.startswith('Left')];peindre(objs)
    for o in list(bpy.data.objects): # la gauche reprend la peinture de la droite
        if o.name.startswith('Left'):
            w=bpy.data.objects['Right'+o.name[4:]].data;m=o.data;u=m.uv_layers[0].data;src=w.uv_layers[0].data;D=[{w.loops[l].vertex_index:tuple(src[l].uv) for l in p.loop_indices} for p in w.polygons]
            for p in m.polygons:
                for l in p.loop_indices:u[l].uv=D[p.index][m.loops[l].vertex_index]
    if os.environ.get('APERCU'):return apercu(os.environ['APERCU'],tot)
    for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
        bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    f=os.path.join(ICI,'..','..','modeles','monstres','survivant');json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_materials='NONE');print(len(J)-3,'pièces',tot,'triangles')
MONTRE=dict(noir='LaineM',mousse='Laine',bordeaux='Cuir',nuit='Long',ocre='LongM',os='Laine',cuir='CuirM',cendre='Laine',sarcelle='Cuir',brun='Long') # la manchette ; M : le masque de protection
def apercu(f,tot):
    L=[o for o in bpy.data.objects if o.type=='MESH'];noms=os.environ.get('SKINS','noir mousse bordeaux nuit ocre os').split();dos=os.environ.get('DOS')
    for k,nom in enumerate(noms):
        m=bpy.data.materials.new(nom);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.72;t=m.node_tree.nodes.new('ShaderNodeTexImage');t.image=bpy.data.images.load(os.path.abspath(os.path.join(ICI,'..','..','modeles','monstres','survivant_%s.jpg'%nom)));m.node_tree.links.new(t.outputs[0],b.inputs['Base Color'])
        e=bpy.data.objects.new('e',None);bpy.context.scene.collection.objects.link(e);e.location=((len(noms)/2-.5-k)*2.25,0,0);e.rotation_euler=(0,0,math.radians(180 if dos else float(os.environ.get('TOUR',0))))
        for o in L:
            z=o.name.split('_')[1];g=MONTRE[nom]
            if 'LowerArm' in o.name and z in('Laine','Cuir','Long') and z!=g.strip('M') or z in(('Yeux','Sourcil') if g[-1]=='M' else('Lunettes','Verre')):continue
            q=o.copy();q.data=o.data.copy();q.data.materials.append(m);q.parent=e;bpy.context.scene.collection.objects.link(q)
    for o in L:bpy.data.objects.remove(o)
    S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=24;S.cycles.use_denoising=True;S.render.resolution_x,S.render.resolution_y=1600,800;S.view_settings.view_transform='AgX'
    w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.35,.4,.5,1);w.node_tree.nodes['Background'].inputs[1].default_value=.25
    bpy.ops.mesh.primitive_plane_add(size=40,location=(0,0,-3))
    for p,e,c,t in(((-4,6,4),500,(1,.85,.65),3),((5,3,2),260,(.6,.75,1),3),((0,-6,5),300,(.7,.8,1),2)):l=bpy.data.lights.new('l','AREA');l.energy,l.color,l.size=e,c,t;o=bpy.data.objects.new('l',l);o.location=p;S.collection.objects.link(o);import mathutils;o.rotation_euler=(mathutils.Vector((0,0,0))-o.location).to_track_quat('-Z','Y').to_euler()
    c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);S.collection.objects.link(o);S.camera=o
    if os.environ.get('GROS'):o.location=(0,4.6,1.2);c.lens=60;v=(0,0,1.25)
    else:o.location=(0,16,.6);c.lens=40;v=(0,0,-.32)
    o.rotation_euler=(mathutils.Vector(v)-o.location).to_track_quat('-Z','Y').to_euler();S.render.filepath=os.path.abspath(f);bpy.ops.render.render(write_still=True);print(tot,'triangles')
if __name__=='__main__':bpy.ops.wm.read_factory_settings(use_empty=True);corps();ecrire()
