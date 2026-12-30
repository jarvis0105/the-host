# survivant.py : le corps de tous les voleurs, sculpté par formules → modeles/monstres/survivant.glb (« survivant » dans Modeles3D).
# Un corps fin dans une combinaison trop grande, la capuche relevée, un masque : on ne voit que ses yeux. D'autres têtes pour les tenues (Casque, Peste, Rodeur, Cape), choisies par C.combiner (Catalogue.luau). Une pièce par zone (Veste, Pantalon, Gant, Botte, Peau, Detail…), une par expression (VISAGES) : les skins ne changent que couleur, matière et manchettes.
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
def vol(v,t):return abs(np.einsum('ij,ij->i',v[t[:,0]],np.cross(v[t[:,1]],v[t[:,2]])).sum()/6)
def tailler(nom,zone,f,lo,hi,pas,cible,details=()): # `details` : ce qui se peint et se creuse dans la normal map, sans un triangle de plus
    for essai in range(7): # l'allègement de Blender replie parfois une pièce sur elle-même : on compare le volume et la taille, et on recommence avec une autre trame
        p=pas*(1,.93,1.08,.87,1.15,.8,1.2)[essai];n=[int((h-l)/p)+2 for l,h in zip(lo,hi)];g=np.stack(np.meshgrid(*[l+p*np.arange(k) for l,k in zip(lo,n)],indexing='ij'),-1);d=f(g);d=np.pad(d,1,constant_values=.05)
        v0,t0,_,_=marching_cubes(d,0,spacing=(p,)*3);v0=v0+V(*lo)-p
        m=bpy.data.meshes.new('m');m.from_pydata(v0.tolist(),[],t0.tolist());o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,cible*(1+.04*essai)/len(t0))
        e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();v=np.array([x.co for x in e.vertices]);t=np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o)
        ecart=max(np.abs(v.min(0)-v0.min(0)).max(),np.abs(v.max(0)-v0.max(0)).max());r=vol(v,t)/vol(v0,t0)
        if ecart<.05 and .9<r<1.1:break
    else:print('REPLI',nom,zone,round(float(ecart),3),round(float(r),3))
    N=gradient(f,v,pas*1.2);c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (c*N[t].mean(1)).sum()<0:t=t[:,::-1]
    SUBS.append(dict(nom=nom,zone=zone,f=f,det=details,v=v,t=t,n=N))
def gradient(f,v,k):N=np.stack([f(v+V(*u)*k)-f(v-V(*u)*k) for u in((1,0,0),(0,1,0),(0,0,1))],1);return N/(np.linalg.norm(N,axis=1)[:,None]+1e-9)
# --- le corps : une combinaison de travail ample, serrée à la ceinture, sur des rangers
AG=1.1 # tout est agrandi depuis les pieds à la fin : (x, y, z) -> (x, y + 3, z) * AG - 3
E_,C_,W_,H_,G_,K_=(.62,.66,.02),(.69,-.02,.04),(.735,-.62,-.03),(.22,-.8,0),(.255,-1.72,-.02),(.275,-2.62,.05)
BRAS=.075 # les bras, rapprochés du buste à l'écriture : épaules étroites ; mêmes chiffres dans SURVIVANT et LIENS (Hub.luau)
TETE,PIVOT=V(.75,.83,.80),V(0,1.0,0) # une tête d'homme : un septième du corps. Tout est taillé et peint à l'ancienne taille, puis réduit à l'écriture
def reduite(S):
    if not S['nom'].startswith('Head_'):return S['v'],S['n']
    n=S['n']/TETE;return PIVOT+(S['v']-PIVOT)*TETE,n/np.linalg.norm(n,axis=1)[:,None]
def torse(P): # étroit aux épaules, large en bas : la toile tombe, puis bouffe sur la ceinture
    y,x,z=P[...,1],np.abs(P[...,0]),P[...,2]
    f=uni(.17,sup(P,(0,.34,.0),(.425,.52,.285),2.3),sup(P,(0,-.18,-.01),(.432,.43,.315),2.3),cap(np.stack([x,y,z],-1),(0,.74,.03),(.41,.645,.03),.150,.140),cap(P,(0,.68,.02),(0,.98,-.02),.27,.2))
    f=f-.021*plis(P,2.3,.4)*(.35+ss(.35,-.3,y))+.075*ss(-.38,-.57,y);return np.maximum(f,-.6-y)
def carre(P,tz=1.):x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];return cap(np.stack([x,y,z],-1),(0,.74,.03),(.43,.655,.03),.150,.142)
def montant(P,h,r): # un col droit, ouvert dessus
    return np.maximum(np.maximum(cap(P,(0,.8,.02),(0,h,.01),r+.03,r,(1,1,1.02)),P[...,1]-h),-np.maximum(cap(P,(0,.9,.02),(0,1.4,.01),r-.045,r-.045,(1,1,1.02)),h-.12-P[...,1]))
def vareuse(P): # le pompier : droite, épaisse, lourde ; un rabat, un col montant
    y=P[...,1];f=uni(.10,sup(P,(0,.28,0),(.452,.62,.325),2.7),sup(P,(0,-.36,0),(.462,.42,.352),3.0),carre(P));f=f-.013*plis(P,2.1,5);return np.maximum(uni(.03,f,montant(P,1.10,.262)),-.63-y)
def rabat(P):return np.maximum(np.maximum(vareuse(P)-.016,np.abs(P[...,0]-.05)-.085),np.maximum(P[...,2]+.05,np.maximum(P[...,1]-.95,-.62-P[...,1])))
def agrafes(P):return np.maximum(vareuse(P)-.036,np.min([sup(P,(.05,h,-.36),(.075,.022,.09),6) for h in(.62,.30,-.02,-.34)],0))
def basque(P):f=sup(P,(0,-.70,0),(.468,.60,.366),3.2)-.012*plis(P,2.2,8);return np.maximum(np.maximum(f,-.93-P[...,1]),P[...,1]+.46)
def manteau(P): # le docteur : cintré, boutonné de côté, une courte pèlerine sur les épaules
    y=P[...,1];f=uni(.10,sup(P,(0,.32,0),(.415,.56,.292),2.2),sup(P,(0,-.36,0),(.385,.40,.292),2.4),carre(P));f=f-.010*plis(P,2.6,7)
    a=np.arctan2(P[...,2],P[...,0]+1e-9);p=np.maximum(uni(.08,sup(P,(0,.70,.02),(.600,.36,.372),2.25),sup(P,(0,.96,.02),(.30,.15,.28),2.1))-.016*np.sin(a*13+1)*ss(.75,.40,y),.42+.02*np.sin(a*5)-y);return np.maximum(np.minimum(f,p),-.63-y)
def boutonne(P):return np.min([sup(P,(.13-.02*k,h,-.30),(.026,.026,.05),2.2) for k,h in enumerate((.30,.10,-.10,-.30))],0)
def pansbas(P):t=ss(-.6,-1.0,P[...,1]);f=sup(P/np.stack([1+.05*t,1+0*t,1+.10*t],-1),(0,-.80,0),(.425,.62,.325),2.5)-.010*plis(P,2.6,3);return np.maximum(np.maximum(f,-.88-P[...,1]),P[...,1]+.48)
def pan(P): # le bas du manteau : une moitié par cuisse, jointes au milieu ; elles s'ouvrent quand il court, et ne traversent rien
    y=P[...,1];t=ss(-.7,-1.75,y);Q=np.stack([(P[...,0]-.215)/(1+.10*t),y,P[...,2]/(1+.16*t)],-1);f=uni(.05,sup(Q,(0,-1.2,0),(.232,1.0,.268),2.9),cuisse(P)-.03)-.009*np.sin(P[...,0]*26+P[...,2]*9)*ss(-1.0,-1.6,y)
    return np.maximum(np.maximum(f,-P[...,0]-.004),np.maximum(y+.66,-1.80+.02*np.sin(P[...,0]*17)-y))
def plastron(P): # le rôdeur : ajusté, des protections cousues dans la toile
    y=P[...,1];f=uni(.10,sup(P,(0,.34,0),(.415,.52,.282),2.3),sup(P,(0,-.28,0),(.372,.46,.272),2.3),carre(P));return np.maximum(uni(.03,f-.007*plis(P,3,2),montant(P,1.02,.235)),-.63-y)
def plaques(P): # deux plaques de poitrine, trois rangs dessous, les épaules
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];g=lambda c,r,n=5:sup(np.stack([x,y,z],-1),c,r,n);return np.maximum(plastron(P)-.026,np.min([g((.175,.50,-.3),(.155,.175,.24)),g((.105,.17,-.3),(.088,.105,.24)),g((.105,-.07,-.3),(.088,.105,.24)),g((.105,-.31,-.3),(.088,.105,.24)),g((.30,.02,-.16),(.075,.26,.17)),g((.17,.45,.3),(.15,.26,.24))],0))
def patte(P):return np.maximum(np.maximum(torse(P)-.018,np.abs(P[...,0])-.052),np.maximum(P[...,2]+.05,np.maximum(P[...,1]-.86,-.55-P[...,1])))
def poche(P): # deux poches zippées, en biais
    q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)-V(.25,.37,0);a=math.radians(-32);u=q[...,0]*math.cos(a)-q[...,1]*math.sin(a);v=q[...,0]*math.sin(a)+q[...,1]*math.cos(a);return np.maximum(np.maximum(torse(P)-.014,P[...,2]+.05),np.maximum(np.abs(u)-.125,np.abs(v)-.027))
def zips(P):
    q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)-V(.25,.37,0);a=math.radians(-32);u=q[...,0]*math.cos(a)-q[...,1]*math.sin(a);v=q[...,0]*math.sin(a)+q[...,1]*math.cos(a);return np.maximum(np.maximum(torse(P)-.022,P[...,2]+.05),np.maximum(np.abs(u)-.105,np.abs(v)-.008))
def bassin(P):
    f=uni(.12,sup(P,(0,-.72,.01),(.415,.29,.315)),cap(P,H_,(.225,-1.02,0),.205,.21),cap(P,(-.22,-.8,0),(-.225,-1.02,0),.205,.21));f=f-.028*plis(P,2.2,3)*ss(-.7,-1,P[...,1]);f=uni(.03,f,sup(P,(0,-.47,.0),(.405,.34,.30),2.1)) # une boule de toile monte dans la veste : le buste plie dessus sans jamais découvrir de vide
    return np.maximum(f,-1.05-P[...,1]-.55*np.abs(P[...,0])+.1)
def ceint(P):return uni(.1,sup(P,(0,-.66,.01),(.385,.34,.292)),sup(P,(0,-.55,.01),(.38,.2,.288)))
def ceinture(P):return np.maximum(ceint(P)-.03,np.abs(P[...,1]+.6)-.056)
def harnais(P): # deux bretelles, une sangle sous la poitrine : ce qui dit « un homme équipé » de loin
    ax,y=np.abs(P[...,0]),P[...,1];return np.maximum(np.maximum(torse(P)-.03,np.minimum(np.abs(ax-.205-.05*y)-.045,np.abs(y-.2)-.045)),np.maximum(y-.92,-.26-y))
def boitier(P): # la lampe de poitrine, sur la bretelle gauche ; éteinte : elle ne sert qu'à le reconnaître
    c=(-.222,.40,-.405);return uni(.008,sup(P,c,(.072,.092,.05),5),sup(P,(c[0],c[1]+.10,c[2]+.01),(.022,.03,.022),4))
def lentille(P):return cap(P,(-.222,.42,-.452),(-.222,.42,-.462),.036,.036)
def boucle(P):return uni(.008,np.maximum(sup(P,(0,-.6,-.325),(.088,.064,.03),7),-sup(P,(0,-.6,-.36),(.05,.03,.026),7)),sup(P,(0,-.6,-.318),(.03,.05,.022),6),sup(P,(.13,-.6,-.31),(.03,.066,.03),6),sup(P,(-.13,-.6,-.31),(.03,.066,.03),6))
def etui(P): # à sa droite, une pochette ; à sa gauche, une torche éteinte
    q=P-V(.362,-.63,-.2);c,s_=math.cos(.62),math.sin(.62);q=np.stack([q[...,0]*c+q[...,2]*s_,q[...,1],-q[...,0]*s_+q[...,2]*c],-1)
    f=sup(q,(0,-.05,-.045),(.125,.165,.082),5);f=uni(.006,f,np.maximum(sup(q,(0,.03,-.058),(.133,.09,.086),5),0*f-1));return f
def torche(P):
    a,b=(-.312,-.47,-.29),(-.332,-.79,-.265);return uni(.012,cap(P,a,b,.036,.036),np.maximum(cap(P,(-.309,-.43,-.293),(-.315,-.51,-.287),.052,.047),P[...,1]+.43),np.maximum(np.abs(P[...,1]+.61)-.03,cap(P,a,b,.047,.047)))
def crane(P):
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2]
    f=uni(.1,sup(P,(0,1.56,.0),(.268,.315,.30),2.25),sup(P,(0,1.34,-.07),(.19,.2,.205),2.3),cap(P,(0,1.0,.02),(0,1.35,0),.16,.17));return uni(.045,f,cap(P,(0,1.50,-.272),(0,1.425,-.318),.018,.034),cap(P,(0,1.262,-.2),(0,1.262,-.23),.06,.06))
def peau(P):
    q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);o=uni(.02,sup(q,(.268,1.50,.025),(.034,.068,.044),2.2),sup(q,(.262,1.455,.01),(.028,.04,.03),2))
    return np.maximum(crane(P),1.0-P[...,1])
def cheveux(P): # courts et en désordre : une frange, les tempes dégagées, la nuque couverte
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];a=np.arctan2(z,P[...,0]+1e-9);m=np.sin(a*9+y*7)+.6*np.sin(a*17+1-y*9)
    b=1.70-.05*ss(.12,.24,x)-.10*ss(-.13,-.04,z)*ss(.1,.2,x)*(1-ss(.05,.15,z))-.37*ss(.05,.15,z)+.022*np.sin(P[...,0]*21+1.1)*ss(.1,-.05,z)+.012*m-.06*P[...,0]*ss(0,-.2,z)
    return np.maximum(crane(P)-.030-.055*ss(1.62,1.86,y)-.013*m*ss(1.4,1.6,y),b-y)
def capuche(P): # rabattue : une poche de toile qui pend dans le dos, ouverte vers le haut
    f=uni(.12,sup(P,(0,1.03,.27),(.33,.17,.19),2.2),cap(P,(0,.97,.33),(0,.70,.36),.17,.085,(.72,1,1)));f=moins(.05,f,sup(P,(0,1.20,.24),(.21,.15,.13),2.2))
    return f-.020*plis(P,2.2,1.1)
def lisse(P): # la tête sans oreilles ni bout du nez : ce que le tissu tendu en montre
    return uni(.10,sup(P,(0,1.56,.0),(.268,.315,.30),2.25),sup(P,(0,1.34,-.07),(.19,.2,.205),2.3),cap(P,(0,1.52,-.262),(0,1.425,-.312),.020,.046),cap(P,(0,1.262,-.19),(0,1.262,-.225),.066,.066),cap(P,(0,1.0,.02),(0,1.35,0),.16,.17))
def fente(P,h=.040,l=.185):return sup(P,(0,1.532,-.34),(l,h,.235),3.2) # ce que le masque laisse voir
def masque(P): # une cagoule de toile, tendue sur le nez et la bouche
    f=uni(.05,lisse(P)-.026,cap(P,(0,1.0,.02),(0,1.25,.02),.185,.19));f=f-.007*plis(P,3.4,2.5)*ss(1.5,1.4,P[...,1]);return np.maximum(moins(.012,f,fente(P)),.93-P[...,1])
def capuchon(P): # relevée : elle avance au-dessus du front, et tombe sur les épaules
    f=uni(.10,sup(P,(0,1.60,.065),(.340,.375,.362),2.2),cap(P,(0,1.86,.18),(0,1.90,.27),.13,.06),cap(P,(0,.98,.07),(0,1.32,.07),.330,.285,(1,1,1.05)));f=f-.018*plis(P,1.9,1.1)
    f=moins(.035,f,sup(P,(0,1.51,-.33),(.262,.350,.30),2.5));return np.maximum(f,.90-P[...,1])
def casque(P): # un casque de feu : une calotte basse, une arête, un bord qui descend sur la nuque
    d=np.maximum(sup(P,(0,1.665,.025),(.365,.36,.41),2.2),1.655-P[...,1]);b=sup(P,(0,1.665-.0,.07),(.425,.028,.50),2.3);z=P[...,2];b=sup(np.stack([P[...,0],P[...,1]+.16*ss(.05,.55,z),z],-1),(0,1.665,.07),(.425,.030,.50),2.3)
    return uni(.02,d,b,np.maximum(cap(P,(0,2.02,-.22),(0,2.02,.28),.032,.032),0*z-1),sup(P,(0,1.80,-.37),(.085,.10,.03),4))
def ecran(P):return np.maximum(np.maximum(casque(P)-.012,np.abs(P[...,1]-1.70)-.014),0*P[...,0]-1)
def bec(P): # le masque de cuir et son bec : deux trous pour les yeux
    q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);f=uni(.05,lisse(P)-.028,cap(P,(0,1.0,.02),(0,1.25,.02),.185,.19));f=uni(.05,f,cap(P,(0,1.42,-.25),(0,1.33,-.56),.112,.070),cap(P,(0,1.33,-.56),(0,1.13,-.90),.070,.014))
    f=uni(.012,f,np.maximum(np.abs(np.linalg.norm(q[...,:2]-V(.100,1.53),axis=-1)-.060)-.012,np.abs(P[...,2]+.285)-.035));return np.maximum(moins(.006,f,cap(q,(.100,1.53,-.6),(.100,1.53,-.20),.046,.046)),.93-P[...,1])
def chapeau(P): # large bord, un peu gondolé, calotte basse
    x,y,z=P[...,0],P[...,1],P[...,2];a=np.arctan2(z,x+1e-9);w=y-.018*np.sin(a*2+.6)-.012*np.sin(a*3)-.05*ss(.3,.6,np.hypot(x,z));Q=np.stack([x,w,z],-1)
    return uni(.03,sup(Q,(0,1.735,.02),(.56,.022,.57),2.1),np.maximum(sup(P,(0,1.80,.03),(.292,.25,.312),2.6),1.70-y))
def ruban(P):return np.maximum(chapeau(P)-.010,np.abs(P[...,1]-1.80)-.030)
def cagoule(P): # le rôdeur : tout est couvert, sauf la bouche et le menton
    f=uni(.05,lisse(P)-.030,cap(P,(0,1.0,.02),(0,1.25,.02),.19,.195));f=uni(.02,f,cap(P,(-.15,1.605,-.262),(.15,1.605,-.262),.026,.026));return np.maximum(moins(.014,f,sup(P,(0,1.30,-.36),(.155,.125,.27),2.8)),.93-P[...,1])
def regard(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return np.maximum(cagoule(P)-.006,np.maximum(P[...,2]+.05,np.maximum(np.abs(q[...,1]-1.528-.16*(q[...,0]-.1))-.017,np.abs(q[...,0]-.105)-.048)))
def cape(P): # courte et raide : elle suit le dos et s'arrête aux reins
    x,y,z=P[...,0],P[...,1],P[...,2];t=ss(.9,-.85,y);zc=.335+.10*t+.022*np.cos(x*19)*t-.55*x*x*(1-.25*t);bas=-.80+.10*np.abs(np.sin(x*7.2))-.05;f=np.maximum(np.maximum(np.abs(z-zc)-.020,np.abs(x)-.42-.10*t),np.maximum(bas-y,y-.92))
    return uni(.05,f,np.maximum(uni(.07,sup(P,(0,.80,.03),(.575,.20,.315),2.3),sup(P,(0,.97,.03),(.295,.12,.285),2.1))-.008*plis(P,2.4,3),.70+.10*np.abs(x)-y))
def mantelet(P): # le bas de la capuche, posé sur les épaules comme un col large
    y,z,x=P[...,1],P[...,2],np.abs(P[...,0]);f=uni(.09,sup(P,(0,.90,.03),(.36,.15,.30),2.2),sup(P,(0,1.01,.04),(.285,.13,.275),2.1));f=f-.016*plis(P,2.6,6)
    return np.maximum(np.maximum(f,.845+.12*x-.05*z-y-.03),np.minimum(0*y-1,0))
def boutons(P):q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);return sup(q,(.15,.945,-.318),(.022,.022,.022),2)
def epaule(P):f=uni(.08,cap(P,(.47,.655,.028),(.60,.545,.02),.137,.137),cap(P,(.612,.50,.02),(.70,.0,.04),.134,.143));return np.maximum(f-.018*plis(P,2.5,2)*(.3+ss(.45,.05,P[...,1]))*ss(-.14,-.02,P[...,1]),-.15-P[...,1])
def pochebras(P):return np.maximum(epaule(P)-.026,sup(P,(.86,.33,.02),(.14,.125,.1),6))
def avant(P): # la manche bouffe au-dessus du poignet
    y=P[...,1];f=uni(.06,cap(P,(.69,.0,.045),(.722,-.27,.005),.142,.140),cap(P,(.722,-.27,.005),W_,.112,.080))
    return np.maximum(f-.014*plis(P,2.6,3.1)*ss(-.46,-.3,y),-.575-y)
def manche(P,e):return cap(P,C_,W_,.114,.084)-e
def main(P):P=V(.735,-.64,-.03)+(P-V(.735,-.64,-.03))/1.02;return main_(P+V(-.07,-.02,0)+V(0,.02,0))*1.02
def main_(P):
    f=sup(P,(.668,-.785,-.03),(.05,.115,.092),2.5)
    for z,l,a in((-.1,.105,.05),(-.052,.125,.02),(-.004,.118,0),(.04,.09,-.03)):
        b=V(.668,-.875,z);m=b+V(-.014,-l*.62,-a*.4);f=uni(.014,f,cap(P,b,m,.0265,.025),cap(P,m,m+V(-.045,-l*.5,-a*.3),.025,.02))
    f=uni(.03,f,cap(P,(.655,-.76,-.1),(.635,-.845,-.155),.035,.028),cap(P,(.635,-.845,-.155),(.622,-.905,-.16),.028,.021),cap(P,(.665,-.62,-.03),(.667,-.72,-.03),.072,.066,(1.25,1,.9)))
    return uni(.01,f,sup(P,(.715,-.80,-.03),(.018,.055,.072),4)) # la plaque du dos de la main
def cuisse(P):y=P[...,1];f=uni(.08,cap(P,H_,(.262,-1.74,-.01),.198,.172),sup(P,(.246,-1.12,-.01),(.200,.45,.215)));return np.maximum(f-.019*plis(P,2.5,.9)*(.35+ss(-1.15,-1.6,y))*ss(-1.88,-1.75,y),-1.9-y)
def pochecuisse(P):return uni(.008,np.maximum(cuisse(P)-.034,sup(P,(.49,-1.26,.0),(.14,.165,.13),7)),np.maximum(cuisse(P)-.046,sup(P,(.49,-1.13,.0),(.15,.045,.14),7)))
def tibia(P): # le bas du pantalon retombe sur la botte
    y=P[...,1];f=uni(.08,cap(P,(.262,-1.70,-.01),(.27,-2.2,.0),.172,.160),sup(P,(.274,-2.26,-.005),(.176,.17,.192)));return np.maximum(f-.018*plis(P,2.5,2.2)*(.3+ss(-1.9,-2.2,y))+.050*ss(-2.34,-2.47,y),-2.46-y)
def genou(P):return np.maximum(uni(.05,tibia(P),cuisse(P)*1.)-.02,sup(P,(.26,-1.77,-.25),(.150,.19,.17),6))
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
# --- les expressions : une pièce chacune, une seule visible (UI.VISAGES, Interface.luau). Des bandes posées sur la peau, nettes de loin, sans épaisseur.
def devant(x,y): # le z de la peau
    a,b=np.full(x.shape,-.6),np.full(x.shape,-.06)
    for _ in range(26):m=(a+b)/2;k=crane(np.stack([x,y,m],-1))>0;a,b=np.where(k,m,a),np.where(k,b,m)
    return a
def bande_(nom,zone,x0,x1,haut,bas,h,n=8,m=3): # la surface entre deux courbes, `h` au-dessus de la peau
    x=x0+(x1-x0)*(.5-.5*np.cos(np.linspace(0,math.pi,n)));H,B=haut(x),bas(x);H=np.maximum(H,B);X=np.repeat(x[:,None],m,1);k=np.linspace(0,1,m)[None];Y=B[:,None]*(1-k)+H[:,None]*k
    v=np.stack([X,Y,devant(X,Y)],-1).reshape(-1,3);N=gradient(crane,v,.02);t=[]
    for i in range(n-1):
        for j in range(m-1):a=i*m+j;t+=[(a,a+1,a+m),(a+1,a+m+1,a+m)]
    t=np.array(t);c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);t=t[np.linalg.norm(c,axis=1)>1e-7];c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (c*N[t].mean(1)).sum()<0:t=t[:,::-1]
    SUBS.append(dict(nom='Head_'+nom,zone=zone,f=lambda P:crane(P)-h,det=(),v=v+N*h,t=t,n=N))
rond=lambda u:np.sqrt(np.clip(1-u*u,0,1))
# oeil : hauteur ouverte au-dessus et au-dessous du centre ; iris : rayon ; sourcil : hauteur côté nez, au milieu, côté tempe ; bouche : demi-largeur, coins, haut, bas (haut = bas : un trait) ; dents, larme
VISAGES=dict(
 Calme=dict(oeil=(.0145,.023),iris=.0265,sourcil=(1.566,1.584,1.592),bouche=(.050,-.004,0,0)),
 Clin=dict(oeil=(0,0),iris=0,sourcil=(1.564,1.582,1.590),bouche=(.050,-.004,0,0)),
 Surprise=dict(oeil=(.052,.042),iris=.0225,sourcil=(1.640,1.660,1.640),bouche=(.027,0,.020,.036)),
 Peur=dict(oeil=(.045,.036),iris=.0215,sourcil=(1.648,1.632,1.592),bouche=(.060,-.020,.012,.004),dents=.5),
 Effroi=dict(oeil=(.058,.046),iris=.0155,sourcil=(1.672,1.655,1.612),bouche=(.048,-.010,.022,.066),dents=.2),
 Souffle=dict(oeil=(.018,.030),iris=.0255,sourcil=(1.622,1.612,1.588),bouche=(.036,-.004,.018,.030),dents=.0),
 Content=dict(oeil=(-1,0),iris=0,sourcil=(1.618,1.638,1.615),bouche=(.066,.024,.004,.040),dents=.42),
 Douleur=dict(oeil=(-2,0),iris=0,sourcil=(1.590,1.602,1.612),bouche=(.058,-.018,.022,.016),dents=1,larme=1),
 # version 98 : ce qui fait vivre le visage entre deux grandes expressions
 RegardG=dict(oeil=(.0145,.023),iris=.0265,vers=-.020,sourcil=(1.566,1.584,1.592),bouche=(.046,-.006,0,0)),
 RegardD=dict(oeil=(.0145,.023),iris=.0265,vers=.020,sourcil=(1.566,1.584,1.592),bouche=(.046,-.006,0,0)),
 PeurClin=dict(oeil=(0,0),iris=0,sourcil=(1.640,1.626,1.590),bouche=(.060,-.020,.012,.004),dents=.5),
 Tremble=dict(oeil=(.049,.038),iris=.0190,vers=.005,sourcil=(1.656,1.636,1.590),bouche=(.052,-.027,.010,.009),dents=1),
 Cri=dict(oeil=(-2,0),iris=0,sourcil=(1.588,1.606,1.622),bouche=(.054,-.006,.026,.082),dents=.17),
 Soulage=dict(oeil=(0,0),iris=0,sourcil=(1.632,1.618,1.592),bouche=(.024,0,.009,.013)),
 Effort=dict(oeil=(.027,.026),iris=.0245,sourcil=(1.584,1.606,1.612),bouche=(.046,-.012,.012,.008),dents=1))
def visages():
    X0,Y0,L=.100,1.530,.050
    for nom,q in VISAGES.items():
        a,b=q['oeil'];a,b=(a*(.80 if a<.02 else .52),b*.62) if a>0 else (a,b);ha=lambda x:Y0+a*rond((x-X0)/L)**.85;ba=lambda x:Y0-b*rond((x-X0)/L)
        for s_ in(1,-1):
            g=lambda F,s_=s_:(lambda x:F(x*s_));B=lambda z,x0,x1,H,Q,h,n=8,m=3:bande_(nom,z,*sorted((x0*s_,x1*s_)),g(H),g(Q),h,n,m)
            if a>0:
                B('Blanc',X0-L,X0+L,ha,ba,.005,9);c=X0-.004+s_*q.get('vers',0);i=q['iris']*.80;yc=Y0+(a-b)*.35
                B('Iris',c-i,c+i,lambda x:np.minimum(yc+i*1.12*rond((x-c)/i),ha(x)),lambda x:np.maximum(yc-i*1.12*rond((x-c)/i),ba(x)),.0075,7)
                e=i*.20;B('Reflet',c-e+s_*.4*i,c+e+s_*.4*i,lambda x:yc+i*.42+e*rond((x-c-s_*.4*i)/e),lambda x:yc+i*.42-e*rond((x-c-s_*.4*i)/e),.0095,5,2)
                B('Cil',X0-L-.004,X0+L+.007,lambda x:ha(np.clip(x,X0-L,X0+L))+.0075,lambda x:ha(np.clip(x,X0-L,X0+L))-.004,.0085,9,2)
                if a<.03:B('Paupiere',X0-L,X0+L,lambda x:ha(x)+.016*rond((x-X0)/L),lambda x:ha(x)+.004,.006,8,2) # les yeux lourds
            else:
                u=lambda x:(x-X0)/L;m_={0:lambda x:Y0-.012-.016*rond(u(x)),-1:lambda x:Y0-.010+.030*rond(u(x)),-2:lambda x:Y0+.004-.020*(1-np.abs(u(x)))-.012*u(x)}[a]
                B('Cil',X0-L,X0+L,lambda x:m_(x)+.0065*(.4+.6*rond(u(x))),lambda x:m_(x)-.0065*(.4+.6*rond(u(x))),.006,9,2)
                if a==-2:B('Cil',X0+.012,X0+L+.006,lambda x:Y0-.016-.35*(x-X0-.012)+.004,lambda x:Y0-.016-.35*(x-X0-.012)-.004,.006,4,2) # la paupière du bas, serrée
            i,j,k=q['sourcil'];p=lambda x:np.clip((x-.045)/.112,0,1);l=lambda x:i*(1-p(x))*(1-2*p(x))+4*j*p(x)*(1-p(x))+k*p(x)*(2*p(x)-1)
            B('Sourcil',.045,.157,lambda x:l(x)+.0125*(1-.55*p(x)),lambda x:l(x)-.0125*(1-.55*p(x)),.008,7,2)
            if q.get('larme'):B('Larme',X0+.009,X0+.017,lambda x:0*x+Y0-.02,lambda x:Y0-.125-.012*rond((x-X0-.013)/.009),.006,5,4)
        w,c,h,b=q['bouche'];y=1.338;m=lambda x:y+c*(x/w)**2
        if h+b>0:
            H=lambda x:m(x)+h*rond(x/w)**.8;B=lambda x:m(x)-b*rond(x/w)**.8
            bande_(nom,'Levre',-w-.007,w+.007,lambda x:H(np.clip(x,-w,w))+.007,lambda x:B(np.clip(x,-w,w))-.007,.006,12);bande_(nom,'Bouche',-w,w,H,B,.008,12)
            d=q.get('dents',0)
            if d:bande_(nom,'Blanc',-w*.86,w*.86,lambda x:H(x)-.003,lambda x:H(x)-.003-(H(x)-B(x)-.006)*d,.0115,12,2)
            if d==1:bande_(nom,'Bouche',-w*.8,w*.8,lambda x:(H(x)+B(x))/2+.0022,lambda x:(H(x)+B(x))/2-.0022,.013,8,2)
        else:bande_(nom,'Levre',-w,w,lambda x:m(x)+.0062*(.35+.65*rond(x/w)),lambda x:m(x)-.0062*(.35+.65*rond(x/w)),.005,9,2)
def peau_(o,u): # où le rayon parti de o vers u entre dans la veste
    a,b=np.zeros(len(o)),np.full(len(o),.8)
    for _ in range(26):m=(a+b)/2;k=torse(o+u*m[:,None])>0;a,b=np.where(k,m,a),np.where(k,b,m)
    return o+u*a[:,None]
def sangle(G,D,U,h=.026,ferme=False): # un ruban plat posé sur la veste : bords gauche et droit, direction des rayons
    g,d=peau_(G,U),peau_(D,U);ng,nd=gradient(torse,g,.03),gradient(torse,d,.03);n=len(g);v=np.concatenate([g-ng*.012,g+ng*h,d+nd*h,d-nd*.012]);t=[]
    for i in range(n if ferme else n-1):
        k=(i+1)%n
        for a in range(3):p,q,r,s=a*n+i,a*n+k,(a+1)*n+k,(a+1)*n+i;t+=[(p,q,r),(p,r,s)]
    t=np.array(t);N=np.concatenate([ng+(g-d)*6,ng+(g-d)*2,nd+(d-g)*2,nd+(d-g)*6]);N/=np.linalg.norm(N,axis=1)[:,None];c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (c*N[t].mean(1)).sum()<0:t=t[:,::-1]
    SUBS.append(dict(nom='UpperTorso_Harnache',zone='Harnais',f=lambda P:torse(P)-h,det=(),v=v,t=t,n=N))
def harnacher():
    y=np.linspace(-.44,.86,9);x=.205+.05*y;z=np.zeros(9)
    for s in(-1,1):
        for f in(-1,1):sangle(np.stack([s*(x-.043),y,z+f*.8],1),np.stack([s*(x+.043),y,z+f*.8],1),np.tile(V(0,0,-f),(9,1)))
    a=np.linspace(0,2*math.pi,22,endpoint=False);u=np.stack([np.sin(a),0*a,np.cos(a)],1);sangle(-u*.85+V(0,.157,0),-u*.85+V(0,.243,0),u,.03,True)
def corps(): # le côté droit est à +X ; la gauche est son reflet, à l'écriture. Budget : moins de 8 000 triangles visibles
    U,B,H='UpperTorso_Harnache','LowerTorso_Corps','Head_Corps';y=lambda P:P[...,1]
    tailler(U,'Veste',torse,(-.8,-.66,-.5),(.8,1.12,.5),.02,560,(('Patte',patte),('Poche',poche),('Detail',zips)));tailler(U,'Col',mantelet,(-.56,.74,-.46),(.56,1.32,.5),.018,330,(('Metal',boutons),))
    tailler(B,'Pantalon',bassin,(-.56,-1.2,-.42),(.56,-.06,.42),.022,270);tailler(B,'Ceinture',ceinture,(-.56,-.68,-.42),(.56,-.52,.42),.015,150);tailler(B,'Metal',boucle,(-.2,-.7,-.4),(.2,-.5,-.24),.0085,90)
    tailler('LowerTorso_Pochette','Etui',etui,(.2,-.92,-.48),(.64,-.42,.0),.011,90);harnacher();tailler(U,'Lampe',boitier,(-.32,.28,-.48),(-.12,.56,-.33),.0075,60,(('Verre',lentille),));tailler('LowerTorso_Torche','Torche',torche,(-.44,-.86,-.4),(-.26,-.4,-.2),.0085,130)
    tailler(H,'Peau',peau,(-.36,.96,-.42),(.36,1.92,.36),.013,430,(('Pull',lambda P:np.maximum(peau(P)-.004,P[...,1]-1.21)),));tailler('Head_Capuchon','Capuchon',capuchon,(-.5,.84,-.5),(.5,2.14,.62),.016,560);tailler('Head_Masque','Masque',masque,(-.36,.88,-.46),(.36,1.98,.38),.013,430)
    tailler('Head_Casque','Casque',casque,(-.5,1.44,-.56),(.5,2.12,.66),.014,420,(('Liseret',ecran),));tailler('Head_Bec','Bec',bec,(-.36,.88,-.96),(.36,1.98,.38),.012,560);tailler('Head_Chapeau','Chapeau',chapeau,(-.66,1.6,-.68),(.66,2.14,.7),.014,380,(('Ruban',ruban),))
    tailler('Head_Cagoule','Cagoule',cagoule,(-.36,.88,-.46),(.36,1.98,.38),.013,460,(('Regard',regard),));tailler('UpperTorso_Cape','Cape',cape,(-.72,-1.0,-.42),(.72,1.2,.66),.02,460)
    tailler('UpperTorso_Vareuse','Veste',vareuse,(-.7,-.7,-.5),(.7,1.2,.5),.02,620,(('Patte',rabat),('Metal',agrafes)));tailler('LowerTorso_Basque','Basque',basque,(-.56,-1.0,-.5),(.56,-.4,.5),.022,170)
    tailler('UpperTorso_Manteau','Veste',manteau,(-.72,-.7,-.5),(.72,1.2,.5),.02,680,(('Metal',boutonne),));tailler('LowerTorso_Pans','Pans',pansbas,(-.6,-1.06,-.56),(.6,-.42,.56),.022,200);tailler('RightUpperLeg_Pan','Pan',pan,(-.06,-1.88,-.46),(.64,-.82,.46),.02,210)
    tailler('UpperTorso_Plastron','Veste',plastron,(-.7,-.7,-.46),(.7,1.12,.46),.02,620,(('Plaque',plaques),))
    visages()
    tailler('RightUpperArm_Corps','Veste',epaule,(.32,-.24,-.28),(.94,.94,.32),.018,270);tailler('RightUpperArm_Corps','Poche',pochebras,(.7,.16,-.14),(1.0,.5,.18),.012,40)
    tailler('RightLowerArm_Corps','Veste',avant,(.48,-.76,-.24),(.96,.24,.28),.016,230);tailler('RightHand_Corps','Gant',main,(.52,-1.3,-.32),(.92,-.54,.16),.0098,470)
    tailler('RightLowerArm_Laine','Laine',lambda P:np.maximum(manche(P,.012),np.maximum(y(P)+.5,-.69-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.012,90,(('Laine',lambda P:np.maximum(manche(P,.012+.010*np.sin(np.arctan2(P[...,2]+.03,P[...,0]-.73)*24)),np.maximum(y(P)+.5,-.69-y(P)))),))
    tailler('RightLowerArm_Cuir','Cuir',lambda P:np.maximum(manche(P,.016),np.maximum(y(P)+.49,-.71-y(P))),(.56,-.74,-.2),(.92,-.44,.16),.012,90,(('Cuir',lambda P:np.maximum(manche(P,.012+.012*np.maximum(creux(y(P)+.52,.016),creux(y(P)+.66,.016))),np.maximum(y(P)+.49,-.71-y(P)))),))
    tailler('RightLowerArm_Long','Long',lambda P:np.maximum(manche(P,.018+.028*ss(-.6,-.34,y(P))),np.maximum(y(P)+.33,-.71-y(P))),(.5,-.74,-.26),(.98,-.28,.24),.013,130,(('Long',lambda P:np.maximum(manche(P,.034+.014*ss(-.6,-.34,y(P))),np.abs(y(P)+.5)-.022)),))
    tailler('RightUpperLeg_Corps','Pantalon',cuisse,(-.04,-2,-.34),(.6,-.52,.34),.019,290,(('Renfort',genou),));tailler('RightUpperLeg_Corps','Poche',pochecuisse,(.34,-1.46,-.18),(.66,-1.04,.18),.013,70)
    tailler('RightLowerLeg_Corps','Pantalon',tibia,(.0,-2.52,-.32),(.56,-1.46,.32),.018,280,(('Renfort',genou),));tailler('RightLowerLeg_Corps','Botte',tige,(.1,-2.82,-.2),(.44,-2.24,.24),.014,110,(('Lacets',lambda P:lacets(P,0)-.010),))
    tailler('RightFoot_Corps','Botte',pied,(.1,-2.98,-.5),(.44,-2.48,.24),.014,210,(('Lacets',lambda P:lacets(P,1)-.014),));tailler('RightFoot_Corps','Semelle',lambda P:uni(.06,sup(P,(.275,-2.94,-.21),(.15,.065,.255),3.6),sup(P,(.275,-2.94,.055),(.13,.065,.14),3.6),0*P[...,0]+9) if 0 else np.maximum(np.maximum(uni(.06,sup(P,(.275,-2.94,-.21),(.15,.065,.255),3.6),sup(P,(.275,-2.94,.055),(.13,.065,.14),3.6)),-3.-P[...,1]),P[...,1]+2.905),(.1,-3.02,-.5),(.45,-2.88,.24),.013,110,(('Semelle',semelle),))
# --- la peinture : une image opaque par combinaison, la même découpe pour toutes
rgb=lambda *c:np.array(c,float)/255
SKINS={ # veste et pantalon, pull, gants, rangers, laine, crasse (couleur, dose), bandes réfléchissantes
 'noir':dict(toile='technique',v=rgb(54,57,64),m=rgb(66,66,68),g=rgb(46,46,48),b=rgb(44,41,39),l=rgb(44,45,48),s=rgb(92,88,82),d=.35),'mousse':dict(toile='serge',v=rgb(80,84,68),m=rgb(62,56,48),g=rgb(50,49,47),b=rgb(66,54,44),l=rgb(76,68,56),s=rgb(66,56,38),d=.55),
 'bordeaux':dict(toile='velours',v=rgb(78,50,50),m=rgb(62,54,49),g=rgb(62,50,44),b=rgb(58,47,42),l=rgb(68,56,49),s=rgb(58,40,32),d=.8),'nuit':dict(toile='technique',v=rgb(60,68,82),m=rgb(50,54,62),g=rgb(50,50,51),b=rgb(40,40,43),l=rgb(46,50,58),s=rgb(70,68,64),d=.4,torche=rgb(150,132,72)),
 'ocre':dict(toile='ciree',v=rgb(130,112,80),m=rgb(50,50,51),g=rgb(54,51,47),b=rgb(68,56,46),l=rgb(66,58,47),s=rgb(78,54,26),d=.75),'os':dict(toile='coton',v=rgb(156,151,139),m=rgb(150,144,134),g=rgb(46,46,47),b=rgb(50,48,46),l=rgb(50,50,52),s=rgb(84,74,60),d=1.),
 'cuir':dict(toile='cuir',v=rgb(70,55,46),m=rgb(48,45,43),g=rgb(48,41,37),b=rgb(44,38,35),l=rgb(54,46,40),s=rgb(120,92,66),d=.45,cuir=1),
 'cendre':dict(toile='serge',v=rgb(104,106,108),m=rgb(56,57,59),g=rgb(54,53,51),b=rgb(56,51,47),l=rgb(58,59,61),s=rgb(70,64,56),d=.6),'sarcelle':dict(toile='velours',v=rgb(72,84,83),m=rgb(52,56,57),g=rgb(55,51,47),b=rgb(58,51,45),l=rgb(60,58,54),s=rgb(60,58,46),d=.55),'brun':dict(toile='coton',v=rgb(106,93,75),m=rgb(58,52,47),g=rgb(53,49,46),b=rgb(58,49,42),l=rgb(66,57,49),s=rgb(62,48,34),d=.6),
 'feu':dict(toile='ciree',v=rgb(64,35,35),p=rgb(43,44,48),m=rgb(48,46,45),g=rgb(50,45,42),b=rgb(42,39,38),l=rgb(48,46,46),s=rgb(40,32,28),d=.9,reflet=1,casque=rgb(47,42,42)),
 'peste':dict(toile='cuir',v=rgb(40,37,36),m=rgb(36,34,34),g=rgb(40,34,30),b=rgb(36,32,29),l=rgb(40,37,36),s=rgb(62,54,46),d=.45,cuir=1),
 'rodeur':dict(toile='technique',v=rgb(42,45,52),m=rgb(38,40,45),g=rgb(36,37,41),b=rgb(34,34,37),l=rgb(38,40,45),s=rgb(66,64,62),d=.35,h=rgb(30,32,36),cape=rgb(30,32,37))}
if os.environ.get('SEULS'):SKINS={k:SKINS[k] for k in dict.fromkeys(['noir']+os.environ['SEULS'].split())} # un essai rapide
COTE=1024
def tout(P): # la distance au corps entier, pour les creux où la lumière n'entre pas
    Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);d=np.full(P.shape[:-1],9.)
    for f in(torse,ceinture,bassin,mantelet,crane,epaule,avant,main,cuisse,tibia,tige,pied,semelle,genou,pochecuisse,pochebras,etui,harnais):d=np.minimum(d,f(Q))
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
    v=e('Veste');p=e('Pantalon');coud(tor&v,y-.54+.10*ax);coud(tor&v&(zz>0),x);coud(tor&v,ax-.36-.05*y);coud(tor&v,y+.47);coud(e('Patte'),ax-.04);coud(e('Capuchon'),x);coud(e('Masque','Cagoule')&(zz>-.1),x);coud(e('Bec')&(zz<-.33),x);coud(e('Cape'),ax-.40);coud(e('Plaque'),ax);coud(e('Pans','Basque'),x)
    coud(ua&v,y-.5-.35*(x-.6));coud((ua|la)&v&(zz>0),x-.68);coud(ua&v,y-.03);coud((ul|ll)&p&(x>.25),zz-.01);coud((me=='LowerTorso')&p&(zz<0),x);coud(ll&p,y+2.37)
    k=e('Renfort');coud(k,np.maximum(np.abs(x-.255)-.128,np.abs(y+1.77)-.165));k=e('Poche')&ul;coud(k,np.maximum(np.abs(zz)-.108,np.abs(y+1.26)-.145));coud(k,y+1.175);k=e('Poche')&ua;coud(k,np.maximum(np.abs(zz-.02)-.08,np.abs(y-.33)-.105));coud(k,y-.39);coud(e('Ceinture'),np.abs(y+.6)-.044)
    b=e('Botte');coud(b,y+2.33);coud(b&(me=='RightFoot'),zz+.27);coud(b&ll,np.abs(x-.272)-.06);coud(e('Etui'),y+.625);coud(e('Gant'),y+.955);return c
def relief(P,me,z): # la hauteur des petits plis, du tissage et des sillons
    dur=np.isin(z,('Peau','Blanc','Iris','Reflet','Cil','Paupiere','Sourcil','Levre','Bouche','Larme','Metal','Torche'));return (1-dur)*(.0060*(plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4)+.0010*grain(P,17.,3)-.005*ligne(coutures(P,me,z,0),.0055))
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
    x,y,zz=P[:,0],P[:,1],P[:,2];ax=np.abs(x);print('image remplie à',round(M.mean(),2));est=lambda *n:np.isin(z,n);toile=est('Veste','Pantalon','Col','Capuchon','Patte','Poche','Cape','Masque','Cagoule','Chapeau','Pans','Pan','Basque','Plaque')
    gros,moyen,fin=grain(P,1.3,1),grain(P,4.,2),grain(P,17.,3);froisse=plis(P,5.5,1.3)*.6+plis(P,10.,4)*.4;R_=np.random.default_rng(3).normal(0,1,len(P));bras,jambe,tor=np.char.find(me,'Arm')>=0,np.char.find(me,'Leg')>=0,me=='UpperTorso'
    c=coutures(P,me,z,0);sillon=ligne(c,.0045);fil=ligne(c-.012,.0032)*(np.sin((y+x*.7+zz*.7)*260)>-.2);bas=ss(-1.3,-2.4,y)*jambe+.8*est('Renfort')+.6*(me=='RightFoot')+.5*est('Poche')+.4*((me=='RightLowerArm')&(y>-.3))+.35*ss(-.2,-.5,y)*tor
    tache=ss(.05,.42,gros*.9+moyen*.55+fin*.18+bas*.55-.1);eclab=ss(.42,.56,moyen*.7+fin*.55+gros*.25+bas*.2);use=ss(.10,.42,co+.10*fin);plat=lambda A,fond:(lambda im:(im.__setitem__(ici,A),im)[1])(np.full((COTE,COTE)+A.shape[1:],fond,float))
    dossier=os.path.join(ICI,'..','..','modeles','monstres');sauve=lambda im,f,**k:Image.fromarray((np.clip(im,0,1)[::-1]*255+.5).astype(np.uint8)).save(f,**k)
    cu=est('Gant','Long','Cuir','Botte','Etui','Bec','Casque','Harnais');trait=est('Blanc','Iris','Reflet','Cil','Paupiere','Sourcil','Levre','Bouche','Larme');net=trait|est('Peau');botte=est('Botte');satin=botte|est('Ceinture');ru=np.select([est('Larme'),est('Blanc','Iris','Reflet'),est('Metal','Detail'),est('Torche'),botte,est('Ceinture','Harnais'),cu,est('Semelle'),est('Peau'),est('Plaque')],[.3,.7,.40,.6,.66,.64,.70,.95,.85,.80],.98)+.05*fin+.10*tache*(1-net)-.12*use*(cu|satin);jour=np.clip((G-N)@V(.25,.75,-.6),-1,1) # le relief fin sous une lumière venue d'en haut : peint aussi dans la couleur, pour les endroits où Roblox ne montre pas la normal map
    cartes=dict(NormalMap=plat(tn*.5+.5,0.),MetalnessMap=plat(np.where(est('Metal','Detail'),.9,np.where(est('Torche'),.55,0.)),0.));cartes['NormalMap'][~ici]=(.5,.5,1)
    q=np.full(len(P),9.);r1=tor&est('Veste','Patte');q[r1]=y[r1];k=(me=='RightUpperArm')&est('Veste');q[k]=y[k]-.10;k=(me=='RightLowerArm')&est('Veste');q[k]=y[k]+.27;k=(me=='LowerTorso')&est('Basque');q[k]=y[k]+.80;k=(me=='RightLowerLeg')&est('Pantalon');q[k]=y[k]+2.2;q[tor&(ax<.06)&(zz<0)]=9;bande=np.abs(q)<.062
    couleurs={}
    def etoffe(k): # ce qui distingue une toile d'une autre : son dessin (-1 à 1), sa force, sa brillance
        u=np.where(tor|(me=='LowerTorso'),x,np.where(np.abs(N[:,0])>.7,zz,x));biais=np.sin((y+u*.9)*175);cote=np.sin(u*150);carre=np.maximum(np.cos(y*62)**24,np.cos(u*62)**24)*2-1;gros_=np.sin(u*190)*np.sin(y*190)
        return dict(serge=(biais,.022,.96),velours=(cote,.022,.96),technique=(carre,.018,.95),ciree=(fin,.05,.93),coton=(gros_,.022,.98),cuir=(-ss(.10,.0,np.abs(moyen+.3*fin))*2+.3,.09,.90))[k]
    for nom,S in SKINS.items():
        des,fo,br=etoffe(S.get('toile','serge'));lisse=ss(.85,.45,br)
        cartes[nom+'_RoughnessMap']=plat(np.clip(np.where(toile,br+.05*fin+.12*tache-.10*use,ru),.05,1),.9)
        C=np.zeros((len(P),3));v=S['v']
        for ns,q_ in((('Veste','Pantalon','Col','Patte','Poche'),v),(('Pantalon',),S.get('p',v)),(('Capuchon',),S.get('capuche',v*.84)),(('Masque',),S.get('masque',rgb(40,40,42))),(('Cape',),S.get('cape',v*.8)),(('Casque',),S.get('casque',rgb(74,36,34))),(('Liseret',),rgb(104,96,74)),(('Bec',),rgb(66,55,45)),(('Chapeau',),rgb(34,32,32)),(('Ruban',),rgb(52,30,30)),(('Cagoule',),rgb(36,38,43)),(('Regard',),rgb(12,12,14)),(('Pull',),S['m']),(('Gant','Long','Cuir'),S['g']),(('Botte',),S['b']),(('Laine',),S['l']),(('Renfort',),v*.28+rgb(62,54,44)*.62),(('Semelle',),rgb(30,29,29)),(('Lacets',),S['b']*.45),(('Ceinture',),rgb(50,47,45)),(('Etui',),rgb(82,72,56) if nom in('noir','nuit','cendre') else rgb(56,49,42)),(('Torche',),S.get('torche',rgb(52,52,54))),(('Harnais',),S.get('h',rgb(34,29,26))),(('Lampe',),rgb(44,44,46)),(('Verre',),rgb(150,146,128)),(('Metal',),rgb(82,82,84)),(('Plaque',),v*.72),(('Pans','Pan','Basque'),v),(('Detail',),rgb(70,69,68)),(('Peau',),rgb(186,144,118)),(('Paupiere',),rgb(196,142,112)),(('Blanc',),rgb(136,128,119)),(('Reflet',),rgb(176,176,174)),(('Iris',),rgb(38,26,22)),(('Cil',),rgb(34,24,22)),(('Sourcil','Cheveux'),rgb(62,42,32)),(('Levre',),rgb(122,62,54)),(('Bouche',),rgb(52,18,20)),(('Larme',),rgb(150,206,236))):C[est(*ns)]=q_
        C[est('Poche')&jambe]=S.get('p',v);C[est('Poche','Patte')]*=.96;C[est('Col')]*=.97;cuir=cu|(toile if S.get('cuir') else False)
        if S.get('reflet'):C[bande]=rgb(82,78,54);C[np.abs(q)<.027]=rgb(104,103,97)
        plat_=C.copy();l=1+.11*gros+.06*moyen+.05*fin+R_*.018+froisse*.13*(toile|cuir)+des*fo*toile+jour*np.where(net,0,np.where(satin,.75,.55))+(.34+.3*lisse)*ss(.30,.95,froisse+.5*moyen)*(toile*lisse)+satin*(.22*ss(.35,.95,N[:,1]+.35*froisse)-.10);l=np.where(net,1+0*l,l)*np.where(trait,1.,np.where(net,.62+.38*ao,.42+.58*ao))*(1-.10*np.clip((tn[:,2]<.8)*1.,0,1));C=C*l[:,None];C=C*(1-.45*sillon)[:,None]+(fil*.16*(1-net))[:,None]*(v*.5+.35)
        d=np.clip(S['d']*(tache*.62+eclab*.55)*np.maximum(toile|est('Renfort','Pull','Laine'),cuir*.6),0,.9)*(1-net);C=C*(1-d[:,None])+S['s']*(l*d)[:,None];e=use*(.30*cuir+.17*toile+.25*est('Renfort','Metal','Torche','Semelle'));C=C*(1-e[:,None])+(C*1.25+.16)*e[:,None]
        k=est('Peau');tn_=lambda c,l:np.exp(-(((ax[k]-c[0])/l[0])**2+((y[k]-c[1])/l[1])**2))
        av=1.*(zz[k]<0);rose=av*np.clip(.16*tn_((.15,1.42),(.06,.045))+.40*tn_((0,1.425),(.035,.03)),0,.5);creux_=av*(.34*tn_((.1,1.53),(.085,.06))+.24*tn_((.19,1.36),(.06,.07))+.12*tn_((0,1.285),(.05,.015)));C[k]=(C[k]*(1-rose[:,None])+rgb(214,120,100)*rose[:,None])*(1-creux_)[:,None]*(1-.42*np.exp(-((y[k]-1.53)/.08)**2))[:,None]
        k=est('Cheveux');C[k]*=(1+.22*np.sin(np.arctan2(zz[k],x[k]+1e-9)*34+y[k]*22))[:,None]
        im=plat(C,0.);im[~ici]=v*.6;couleurs[nom]=im;pass
        if nom=='noir':calques=[('Ombres et plis (produit)',plat(np.repeat(np.clip(l,0,1)[:,None],3,1),1.),ici*1.,'multiply'),('Coutures',plat(np.zeros((len(P),3)),0.),plat(sillon*.45,0.),None),('Crasse',plat(np.tile(S['s'],(len(P),1)),0.),plat(d,0.),None),('Usure des bords',plat(np.ones((len(P),3)),1.),plat(e*.3,0.),None)];plats=plat_
    return cartes,couleurs,dict(z=z,plat=plat,ici=ici,toile=toile,bande=bande,q=q,calques=calques,plats=plats,est=est),sauve
def objets(): # un objet par morceau, à sa vraie taille
    L=[]
    for k,S in enumerate(SUBS):
        v_,n_=reduite(S);w=(v_+V(0,3,0))*AG-V(0,3,0);B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);m=bpy.data.meshes.new('s%d'%k);m.from_pydata(B(w).tolist(),[],S['t'].tolist());m.polygons.foreach_set('use_smooth',[True]*len(S['t']));m.normals_split_custom_set_from_vertices(B(n_).tolist());m.uv_layers.new(name='UVMap');o=bpy.data.objects.new('s%d'%k,m);bpy.context.scene.collection.objects.link(o);L.append(o)
        a=np.sort(np.concatenate([S['t'][:,[0,1]],S['t'][:,[1,2]],S['t'][:,[2,0]]]),1);seules=(np.unique(a,axis=0,return_counts=True)[1]==1).sum()
        if seules and S['nom'][5:] not in VISAGES:print('OUVERT',S['nom'],S['zone'],seules)
    return L
def assembler(objs): # { pièce : sommets, faces, normales, uv par coin }, la gauche en reflet
    R={}
    for o,S in zip(objs,SUBS):
        uv=np.array([l.uv for l in o.data.uv_layers[0].data]).reshape(-1,3,2);v_,n_=reduite(S);w=(v_+V(-BRAS*any(m in S['nom'] for m in('Arm','Hand')),3,0))*AG-V(0,3,0);R.setdefault(S['nom'],[]).append((w,S['t'],n_,uv,S['zone']))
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
    L(im('Survivant_%s_ColorMap.png'%nom,0),b.inputs['Base Color']);L(im('Survivant_%s_RoughnessMap.png'%nom,1),b.inputs['Roughness']);L(im('Survivant_MetalnessMap.png',1),b.inputs['Metallic']);q=N.new('ShaderNodeNormalMap');L(im('Survivant_NormalMap.png',1),q.inputs['Color']);L(q.outputs[0],b.inputs['Normal']);return m
def vide():
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
def ecrire():
    vide();L=objets();cartes,couleurs,X,sauve=peindre(L);Q=assembler(L);D=os.path.join(ICI,'..','..','modeles','survivant');T=os.path.join(D,'textures');os.makedirs(T,exist_ok=True)
    for k,im in cartes.items():sauve(im,os.path.join(T,'Survivant_%s.png'%k))
    for k,im in couleurs.items():sauve(im,os.path.join(T,'Survivant_%s_ColorMap.png'%k))
    np.savez_compressed(os.path.join('/tmp','survivant_q.npz'),**{k+'|'+str(i):a for k,q in Q.items() for i,a in enumerate(q)})
    try:psd(X,os.path.join(D,'Survivant_calques.psd'))
    except Exception as e:print('PSD',repr(e))
    vide();J=[];tri={k:len(q[1]) for k,q in Q.items()};print(len(Q),'pièces',sum(tri.values()),'triangles, visibles au plus',sum(v for k,v in tri.items() if k.split('_')[1] not in('Laine','Cuir','Casque','Bec','Chapeau','Cagoule','Cape','Torche','Vareuse','Basque','Manteau','Pans','Pan','Plastron')+tuple(n for n in VISAGES if n!='Effroi')))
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
    calque('Bandes reflechissantes',plat(np.where((np.abs(X['q'])<.027)[:,None],rgb(196,198,194),rgb(196,196,66)),0.),m(X['bande']),vu=False);calque('Pull',SKINS['noir']['m'],m(est('Pull')));calque('Gants et poignets',SKINS['noir']['g'],m(est('Gant','Long','Cuir','Laine')));calque('Bottes',SKINS['noir']['b'],m(est('Botte')))
    for nom,c,a,mode in X['calques']:calque(nom,c,a,mode)
    P_.save(f)
OS={'LowerTorso':(None,(0,-.52,0),(0,-.74,0)),'UpperTorso':('LowerTorso',(0,-.52,0),(0,1.04,0)),'Head':('UpperTorso',(0,1.04,0),(0,1.95,0))}
for c_,s_ in(('Right',1),('Left',-1)):
    m_=lambda p:((p[0]-(BRAS if p[0]>.5 else 0))*s_,p[1],p[2]);OS.update({c_+'UpperArm':('UpperTorso',m_(E_),m_(C_)),c_+'LowerArm':(c_+'UpperArm',m_(C_),m_(W_)),c_+'Hand':(c_+'LowerArm',m_(W_),m_((.735,-1.15,-.04))),c_+'UpperLeg':('LowerTorso',m_(H_),m_(G_)),c_+'LowerLeg':(c_+'UpperLeg',m_(G_),m_(K_)),c_+'Foot':(c_+'LowerLeg',m_(K_),m_((.275,-2.9,-.3)))})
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
    for nom,q in Q.items():m,k=nom.split('_');G.setdefault({**{t:'Tete_'+t for t in('Capuchon','Masque','Casque','Bec','Chapeau','Cagoule')},**{t:'Coupe_'+t for t in('Harnache','Vareuse','Basque','Manteau','Pans','Pan','Plastron')},'Cape':'Cape','Corps':'Corps','Torche':'Acc_Torche','Pochette':'Acc_Pochette','Laine':'Poignets_Laine','Cuir':'Poignets_Cuir','Long':'Poignets_Longs'}.get(k,'Visage_'+k),[]).append((m,q))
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
TETES=dict(feu='Casque Masque Vareuse Basque Pochette',peste='Bec Chapeau Manteau Pans Pan',rodeur='Cagoule Cape Plastron Pochette') # les mêmes listes : TENUES, Catalogue.luau. Les autres : Capuchon Masque Harnache Pochette
MONTRE=dict(feu='Long',peste='Cuir',rodeur='Cuir',noir='Laine',mousse='Laine',bordeaux='Cuir',nuit='Long',ocre='Long',os='Laine',cuir='Cuir',cendre='Laine',sarcelle='Cuir',brun='Long') # la manchette
def apercu(f,tot): # APERCU=sortie.png : la planche, avec les quatre cartes ; POSE=1 : bras et jambes pliés, pour voir les plis des articulations
    import mathutils
    Z=np.load('/tmp/survivant_q.npz');Q={}
    for k in Z.files:a,b=k.split('|');Q.setdefault(a,{})[int(b)]=Z[k]
    T=os.path.join(ICI,'..','..','modeles','survivant','textures');noms=os.environ.get('SKINS','noir mousse bordeaux nuit ocre os').split();dos=os.environ.get('DOS');vide()
    for k,nom in enumerate(noms):
        m=matiere(nom,T);e=bpy.data.objects.new('e',None);bpy.context.scene.collection.objects.link(e);e.location=((len(noms)/2-.5-k)*2.25,0,0);e.rotation_euler=(0,0,math.radians(180 if dos else float(os.environ.get('TOUR',0))));g=MONTRE[nom]
        for n,q in Q.items():
            z=n.split('_')[1]
            if z in('Laine','Cuir','Long') and z!=g or z in VISAGES and z!=os.environ.get('VISAGE','Calme') or z=='Torche' or z not in('Corps','Laine','Cuir','Long') and z not in VISAGES and z not in TETES.get(nom,'Capuchon Masque Harnache Pochette').split():continue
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
