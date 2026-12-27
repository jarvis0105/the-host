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
def avant(P):y=P[...,1];f=uni(.06,cap(P,C_,W_,.148,.098),sup(P,(.70,-.2,.02),(.142,.24,.138)));return np.maximum(f-.027*plis(P,2.7,3.1)*ss(-.48,-.3,y),-.575-y)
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
def corps(): # le côté droit est à +X ; la gauche est son reflet, à l'écriture. Budget : moins de 8 000 triangles visibles
    U,B,H='UpperTorso_Corps','LowerTorso_Corps','Head_Corps';y=lambda P:P[...,1]
    tailler(U,'Veste',torse,(-.8,-.66,-.5),(.8,1.12,.5),.02,620,(('Patte',patte),('Poche',poche),('Detail',zips)));tailler(U,'Col',mantelet,(-.56,.74,-.46),(.56,1.24,.5),.018,330,(('Metal',boutons),))
    tailler(B,'Pantalon',bassin,(-.56,-1.2,-.42),(.56,-.38,.42),.022,200);tailler(B,'Ceinture',ceinture,(-.56,-.68,-.42),(.56,-.52,.42),.015,150);tailler(B,'Metal',boucle,(-.2,-.7,-.4),(.2,-.5,-.24),.0085,90)
    tailler('LowerTorso_Pochette','Etui',etui,(.24,-.8,-.4),(.56,-.46,-.05),.010,70);tailler('LowerTorso_Torche','Torche',torche,(-.44,-.86,-.4),(-.26,-.4,-.2),.0085,130)
    tailler(H,'Peau',peau,(-.3,1.42,-.34),(.3,1.68,0),.014,50);tailler(H,'Masque',cagoule,(-.36,.96,-.42),(.36,1.94,.36),.016,420);tailler(H,'Capuche',capuche,(-.46,.8,-.46),(.46,2.04,.58),.018,560);tailler(H,'Ourlet',bord,(-.32,1.1,-.46),(.32,1.9,0),.012,230)
    tailler('Head_Yeux','Yeux',yeux,(-.14,1.48,-.32),(.14,1.6,-.25),.006,72);tailler('Head_Yeux','Sourcil',sourcils,(-.17,1.56,-.32),(.17,1.64,-.24),.006,48);tailler('Head_Lunettes','Lunettes',lunettes,(-.34,1.4,-.44),(.34,1.72,.02),.012,230);tailler('Head_Lunettes','Verre',verre,(-.3,1.44,-.42),(.3,1.68,-.04),.012,90)
    tailler('RightUpperArm_Corps','Veste',epaule,(.32,-.24,-.28),(.94,.94,.32),.018,270);tailler('RightUpperArm_Corps','Poche',pochebras,(.7,.16,-.14),(1.0,.5,.18),.012,40)
    tailler('RightLowerArm_Corps','Veste',avant,(.48,-.76,-.24),(.94,.18,.26),.016,230);tailler('RightHand_Corps','Gant',main,(.52,-1.3,-.32),(.92,-.54,.16),.0098,470)
    tailler('RightLowerArm_Laine','Laine',lambda P:np.maximum(manche(P,.012),np.maximum(y(P)+.5,-.69-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.012,90,(('Laine',lambda P:np.maximum(manche(P,.012+.010*np.sin(np.arctan2(P[...,2]+.03,P[...,0]-.73)*24)),np.maximum(y(P)+.5,-.69-y(P)))),))
    tailler('RightLowerArm_Cuir','Cuir',lambda P:np.maximum(manche(P,.016),np.maximum(y(P)+.49,-.71-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.012,90,(('Cuir',lambda P:np.maximum(manche(P,.012+.012*np.maximum(creux(y(P)+.52,.016),creux(y(P)+.66,.016))),np.maximum(y(P)+.49,-.71-y(P)))),))
    tailler('RightLowerArm_Long','Long',lambda P:np.maximum(manche(P,.018+.028*ss(-.6,-.34,y(P))),np.maximum(y(P)+.33,-.71-y(P))),(.5,-.74,-.26),(.98,-.28,.24),.013,130,(('Long',lambda P:np.maximum(manche(P,.034+.014*ss(-.6,-.34,y(P))),np.abs(y(P)+.5)-.022)),))
    tailler('RightUpperLeg_Corps','Pantalon',cuisse,(-.04,-2,-.32),(.56,-.52,.32),.019,290,(('Renfort',genou),));tailler('RightUpperLeg_Corps','Poche',pochecuisse,(.32,-1.46,-.18),(.6,-1.04,.18),.013,70)
    tailler('RightLowerLeg_Corps','Pantalon',tibia,(.02,-2.5,-.28),(.52,-1.5,.28),.018,280,(('Renfort',genou),));tailler('RightLowerLeg_Corps','Botte',tige,(.1,-2.82,-.2),(.44,-2.24,.24),.014,110,(('Lacets',lambda P:lacets(P,0)-.010),))
    tailler('RightFoot_Corps','Botte',pied,(.1,-2.98,-.5),(.44,-2.48,.24),.014,210,(('Lacets',lambda P:lacets(P,1)-.014),));tailler('RightFoot_Corps','Semelle',lambda P:uni(.06,sup(P,(.275,-2.94,-.21),(.15,.065,.255),3.6),sup(P,(.275,-2.94,.055),(.13,.065,.14),3.6),0*P[...,0]+9) if 0 else np.maximum(np.maximum(uni(.06,sup(P,(.275,-2.94,-.21),(.15,.065,.255),3.6),sup(P,(.275,-2.94,.055),(.13,.065,.14),3.6)),-3.-P[...,1]),P[...,1]+2.905),(.1,-3.02,-.5),(.45,-2.88,.24),.013,110,(('Semelle',semelle),))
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
SORTIE=os.environ.get('SORTIE')
def coutures(P,me,z,zone_poche): # la distance à la couture la plus proche
    x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);c=np.full(len(P),9.);e=lambda *n:np.isin(z,n);tor,ua,la,ul,ll=[me==k for k in('UpperTorso','RightUpperArm','RightLowerArm','RightUpperLeg','RightLowerLeg')]
    def coud(ou,d):c[ou]=np.minimum(c[ou],np.abs(d[ou]))
    v=e('Veste');p=e('Pantalon');coud(tor&v,y-.54+.10*ax);coud(tor&v&(zz>0),x);coud(tor&v,ax-.36-.05*y);coud(tor&v,y+.47);coud(e('Patte'),ax-.04);coud(e('Capuche'),ax-.13-.03*y);coud(e('Ourlet'),ouverture(P)-.03)
    coud(ua&v,y-.5-.35*(x-.6));coud((ua|la)&v&(zz>0),x-.68);coud(ua&v,y-.03);coud((ul|ll)&p&(x>.25),zz-.01);coud((me=='LowerTorso')&p&(zz<0),x);coud(ll&p,y+2.37)
    k=e('Renfort');coud(k,np.maximum(np.abs(x-.255)-.128,np.abs(y+1.77)-.165));k=e('Poche')&ul;coud(k,np.maximum(np.abs(zz)-.108,np.abs(y+1.26)-.145));coud(k,y+1.175);k=e('Poche')&ua;coud(k,np.maximum(np.abs(zz-.02)-.08,np.abs(y-.33)-.105));coud(k,y-.39);coud(e('Ceinture'),np.abs(y+.6)-.044)
    b=e('Botte');coud(b,y+2.33);coud(b&(me=='RightFoot'),zz+.27);coud(b&ll,np.abs(x-.272)-.06);coud(e('Etui'),y+.625);coud(e('Gant'),y+.955);return c
def relief(P,me,z): # la hauteur des petits plis, du tissage et des sillons
    dur=np.isin(z,('Peau','Yeux','Verre','Sourcil','Metal','Torche','Lunettes'));return (1-dur)*(.0042*(plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4)+.0010*grain(P,17.,3)-.005*ligne(coutures(P,me,z,0),.0055))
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
    G=np.where((G*N).sum(1)[:,None]>.25,G,N);e=.0035;h0=relief(P,me,z);dH=np.stack([relief(P+V(*u)*e,me,z)-h0 for u in((1,0,0),(0,1,0),(0,0,1))],1)/e;dH-=G*(dH*G).sum(1)[:,None];G=G-dH;G/=np.linalg.norm(G,axis=1)[:,None]
    T-=N*(T*N).sum(1)[:,None];T/=np.linalg.norm(T,axis=1)[:,None]+1e-9;B=np.cross(N,T)*sg[:,None];tn=np.stack([(G*T).sum(1),(G*B).sum(1),np.maximum((G*N).sum(1),.15)],1);tn/=np.linalg.norm(tn,axis=1)[:,None]
    x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);print('image remplie à',round(M.mean(),2));est=lambda *n:np.isin(z,n);toile=est('Veste','Pantalon','Col','Capuche','Ourlet','Patte','Poche')
    gros,moyen,fin=grain(P,1.3,1),grain(P,4.,2),grain(P,17.,3);froisse=plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4;R_=np.random.default_rng(3).normal(0,1,len(P));bras,jambe,tor=np.char.find(me,'Arm')>=0,np.char.find(me,'Leg')>=0,me=='UpperTorso'
    c=coutures(P,me,z,0);sillon=ligne(c,.0045);fil=ligne(c-.012,.0032)*(np.sin((y+x*.7+zz*.7)*260)>-.2);bas=ss(-1.3,-2.4,y)*jambe+.8*est('Renfort')+.6*(me=='RightFoot')+.5*est('Poche')+.4*((me=='RightLowerArm')&(y>-.3))+.35*ss(-.2,-.5,y)*tor
    tache=ss(.05,.42,gros*.9+moyen*.55+fin*.18+bas*.55-.1);eclab=ss(.42,.56,moyen*.7+fin*.55+gros*.25+bas*.2);use=ss(.10,.42,co+.10*fin);plat=lambda A,fond:(lambda im:(im.__setitem__(ici,A),im)[1])(np.full((COTE,COTE)+A.shape[1:],fond,float))
    dossier=os.path.join(ICI,'..','..','modeles','monstres');sauve=lambda im,f,**k:Image.fromarray((np.clip(im,0,1)[::-1]*255+.5).astype(np.uint8)).save(f,**k)
    cu=est('Gant','Long','Cuir','Botte','Etui');net=est('Peau','Yeux','Verre','Sourcil');ru=np.select([est('Verre'),est('Yeux'),est('Metal','Detail'),est('Torche','Lunettes'),cu|est('Ceinture'),est('Peau')],[.16,.3,.42,.5,.66,.72],.9)+.05*fin+.06*tache*(1-net)-.10*use*cu
    cartes=dict(NormalMap=plat(tn*.5+.5,0.),RoughnessMap=plat(np.clip(ru,.05,1),.9),MetalnessMap=plat(np.where(est('Metal','Detail'),.9,np.where(est('Torche'),.55,0.)),0.));cartes['NormalMap'][~ici]=(.5,.5,1)
    q=np.full(len(P),9.);r1=tor&est('Veste','Patte');q[r1]=y[r1];k=(me=='RightUpperArm')&est('Veste');q[k]=y[k]-.10;k=(me=='RightLowerArm')&est('Veste');q[k]=y[k]+.27;k=(me=='RightLowerLeg')&est('Pantalon');q[k]=y[k]+2.2;q[tor&(ax<.06)&(zz<0)]=9;bande=np.abs(q)<.062
    couleurs={}
    for nom,S in SKINS.items():
        C=np.zeros((len(P),3));v=S['v']
        for ns,q_ in((('Veste','Pantalon','Col','Capuche','Ourlet','Patte','Poche'),v),(('Masque',),S['m']),(('Gant','Long','Cuir'),S['g']),(('Botte',),S['b']),(('Laine',),S['l']),(('Renfort',),v*.28+rgb(62,54,44)*.62),(('Semelle',),rgb(30,29,29)),(('Lacets',),S['b']*.45),(('Ceinture',),rgb(50,47,45)),(('Etui',),rgb(74,56,42) if nom not in('noir','nuit','os') else rgb(48,48,51)),(('Torche',),S.get('torche',rgb(52,52,54))),(('Metal',),rgb(112,110,104)),(('Detail',),rgb(58,56,52)),(('Peau',),rgb(214,160,122)),(('Yeux',),rgb(22,18,18)),(('Sourcil',),rgb(52,36,28)),(('Lunettes',),rgb(38,38,41)),(('Verre',),rgb(34,38,43))):C[est(*ns)]=q_
        C[est('Poche','Patte')]*=.96;C[est('Ourlet','Col')]*=.97;cuir=cu|(toile if S.get('cuir') else False)
        if S.get('reflet'):C[bande]=rgb(196,196,66);C[np.abs(q)<.027]=rgb(196,198,194)
        plat_=C.copy();l=1+.11*gros+.06*moyen+.05*fin+R_*.018+froisse*.13*(toile|cuir);l=np.where(net,1+0*l,l)*np.where(net,.72+.28*ao,.42+.58*ao)*(1-.10*np.clip((tn[:,2]<.8)*1.,0,1));C=C*l[:,None];C=C*(1-.45*sillon)[:,None]+(fil*.16*(1-net))[:,None]*(v*.5+.35)
        d=np.clip(S['d']*(tache*.62+eclab*.55)*np.maximum(toile|est('Renfort','Masque','Laine'),cuir*.6),0,.9)*(1-net);C=C*(1-d[:,None])+S['s']*(l*d)[:,None];e=use*(.30*cuir+.17*toile+.25*est('Renfort','Metal','Torche','Semelle','Lunettes'));C=C*(1-e[:,None])+(C*1.25+.16)*e[:,None]
        k=est('Peau');C[k]*=(1-.22*ss(1.50,1.485,y[k])-.25*ss(1.59,1.615,y[k]))[:,None];k=est('Verre');C[k]+=(.20*ss(.03,.0,np.abs(y[k]-1.565-.35*x[k]-.03)-.012)+.10*ss(1.5,1.62,y[k]))[:,None]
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
        uv=np.array([l.uv for l in o.data.uv_layers[0].data]).reshape(-1,3,2);w=(S['v']+V(0,3,0))*AG-V(0,3,0);R.setdefault(S['nom'],[]).append((w,S['t'],S['n'],uv,S['zone']))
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
    source(Q,D,T)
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
    if os.environ.get('GROS'):z=float(os.environ['GROS']);o.location=(0,6.4,z-.05);c.lens=60;v=(0,0,z) # GROS=1.75 : la tête et les épaules ; GROS : la hauteur visée
    else:o.location=(0,16,.6);c.lens=40;v=(0,0,-.32)
    o.rotation_euler=(mathutils.Vector(v)-o.location).to_track_quat('-Z','Y').to_euler();S.render.filepath=os.path.abspath(f);bpy.ops.render.render(write_still=True);print(tot,'triangles')
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    if os.environ.get('APERCU'):apercu(os.environ['APERCU'],0)
    else:corps();ecrire()
