# creature_employe.py sortie : la Créature des Backrooms (version 72), dans la direction de l'image donnée par le créateur, sans la copier : un visage d'homme angoissé, des épaules fibreuses, des mains énormes, l'allure de quelqu'un qui marche sur ses mains. Ni dents, ni crasse, ni néons, ni papier peint (ses demandes) ;
# une mâchoire décrochée, sur charnière comme celle du cerf. Tout est fait par formules, rien ne vient d'un autre modèle. Imprime la ligne à recopier dans STATURES.creature (Catalogue.luau).
import bpy,sys,os,json,math,numpy as np
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import endroit
from crane_cerf import V,cap,ell,uni,moins,tirer
from recuire import bruit
OUT=sys.argv[1];rg=np.random.default_rng(5);ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1));ble=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1);C=lambda *h:np.array(h,'f4')
def nor(a):return a/(np.linalg.norm(a,axis=-1,keepdims=True)+1e-12)
def grad(f,v,e):return nor(np.stack([f(v+V(*d)*e)-f(v-V(*d)*e) for d in np.eye(3)],-1))
sym=lambda P:np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);B3=lambda P,k,s:bruit((P*k).reshape(-1,3),s).reshape(P.shape[:-1])
def tub(P,pts,r,k=.05): # un membre qui suit des points
    r=r if isinstance(r,(list,tuple)) else [r]*len(pts);return uni(k,*[cap(P,a,b,ra,rb) for a,b,ra,rb in zip(pts,pts[1:],r,r[1:])])
# ---- les articulations (côté droit ; le gauche est son reflet)
TAILLE,COU=V(0,.80,.10),V(0,2.62,-.36)
EPAULE,COUDE,POIGNET=V(.76,2.32,-.14),V(1.00,.62,.06),V(1.06,-1.10,-.16)
HANCHE,GENOU,CHEVILLE=V(.25,.30,.10),V(.36,-1.42,-.24),V(.38,-2.92,.32)
OEIL=V(.094,3.505,-.962);RO=.050 # le centre du globe, son rayon
le=lambda a,b,t,d=(0,0,0):V(*a)*(1-t)+V(*b)*t+V(*d) # un point le long d'un membre, un peu décalé
fibre=lambda w,g=0:np.sin(w*58+6*g)*.6*(.65+.35*np.sin(w*17+4*g))+np.sin(w*131+9*g)*.35 # la chair en filaments
# ---- la tête : un visage d'homme, angoissé ; `o` : la bouche, de presque fermée (0) à démesurée (1)
def tete(o):
    D=.56*o;oy=1+.16*o;col=float(ss(.35,1.,o));LEV=.05*min(o*2,1)
    def f(P0):
        P=sym(P0);x,y,z=P[...,0],P[...,1],P[...,2];g=B3(P0,5,3)
        m=uni(.09,ell(P,(0,3.655,-.69),(.232,.275,.31)),tub(P,[(0,3.56,-.80),(0,3.30,-.85)],[.200,.168],.06)) # crâne haut, face longue
        m=uni(.08,m,ell(P,(0,3.36,-.70),(.198,.20,.17)))
        m=uni(.06,m,tub(P,[(0,3.30,-.85),(0,3.10-D*.5,-.87),(0,3.07-D,-.90)],[.165,.128+.03*o,.082],.06),cap(P,(.168,3.30-.12*D,-.70),(.052,3.06-D,-.925),.046,.052)) # la mâchoire descend, la peau suit
        m=uni(.09,m,tub(P,[COU+V(0,-.16,.08),(0,2.90,-.50),(0,3.28,-.62)],[.165,.118,.13],.07)) # un cou trop long
        m=uni(.035,m,tub(P,[(.045,2.50,-.44),(.085,2.86,-.60),(.168,3.30,-.66)],[.032,.036,.030],.03),cap(P,(.028,2.60,-.50),(.040,3.02-D*.25,-.70),.022,.026)) # les cordes du cou, la trachée
        m=uni(.045,m,cap(P,(.105,3.405,-.955),(.212,3.425,-.76),.034,.034),ell(P,(0,3.085-D,-.965),(.056,.046,.045))) # pommette, menton
        m=uni(.030,m,tub(P,[(.030,3.625-.055*col,-1.002-.022*col),(.095,3.605+.012*col,-.990-.018*col),(.180,3.548+.075*col,-.905)],[.022+.012*col,.030+.008*col,.026],.02)) # des sourcils de détresse, hauts au milieu et bas dehors ; quand elle crie, c'est l'inverse : la colère
        m=moins(.07,m,ell(P,(.215,3.24-D*.3,-.925),(.062,.115+D*.3,.11)));m=moins(.040,m,ell(P,(.094,3.505,-1.035),(.076*oy,.068*oy,.085))) # joue creuse, orbite
        m=uni(.022,m,tub(P,[(0,3.555,-.985),(0,3.46,-1.035),(0,3.385,-1.075)],[.020,.021,.027],.02),ell(P,(0,3.368,-1.078),(.032,.028,.036)));m=uni(.016,m,ell(P,(.031,3.355,-1.045),(.022,.022,.030))) # un nez long
        m=moins(.008,m,ell(P,(.017,3.334,-1.066),(.010,.012,.022)))
        # les paupières, posées sur le globe
        q=P-OEIL;d=np.linalg.norm(q,axis=-1);co=np.abs(d-RO-.006)-.009;haut=.033*oy-.10*np.abs(q[...,0]-.002)-.13*q[...,0]*(q[...,0]>0);m=uni(.012,m,np.maximum(np.maximum(co,haut-q[...,1]),q[...,2]-.02),np.maximum(np.maximum(co,q[...,1]+.032*oy-.16*np.abs(q[...,0])),q[...,2]-.02))
        m=uni(.014,m,tub(P,[(.040,3.455,-1.0),(.094,3.428,-1.004),(.150,3.452,-.955)],[.008,.013,.008],.01)) # les cernes
        # la bouche : deux lèvres minces, les coins tombent
        b=3.212+LEV*.5;w=.076+.030*o
        m=moins(.03,m,tub(P,[(.040,3.375,-1.055),(.086,3.275,-1.020),(.112,3.170-D*.15,-.985)],[.008,.012*(1-.5*o),.004],.01))
        m=uni(.014,m,tub(P,[(0,b+.030,-1.028),(w*.55,b+.026,-1.010),(w,b-.006-D*.10,-.958)],[.015,.014,.008],.01),tub(P,[(0,b-.030-D*.96,-1.016+.03*o),(w*.6,b-.028-D*.90,-.996+.03*o),(w,b-.010-D*.45,-.952)],[.017,.015,.009],.01))
        m=moins(.012,m,ell(P,(0,b-D*.49,-1.0),(.056+.036*o,.010+.505*D,.075+.17*o)))
        # les oreilles, décollées
        t=.55*(x-.225)+(z+.66)*.84;u=(x-.225)*.84-.55*(z+.66);v=y-3.475 # le pavillon, tourné vers l'avant : un bord épais, un creux
        ra=np.sqrt((t/.052)**2+((v-.02*(v>0))/(.092-.018*ss(.0,-.09,v)))**2);e=np.maximum((ra-1)*.045,np.abs(u-.012)-.013);e=uni(.012,e,np.sqrt(((ra-.88)*.055)**2+(u-.026)**2)-.012,ell(P,(.205,3.46,-.665),(.030,.055,.040)));m=uni(.022,m,e)
        ri=np.exp(-((y-3.735-.05*np.cos(x*13))/.075)**2)*ss(-.80,-.92,z);m=m+.0055*np.sin((y+.30*np.exp(-(x/.07)**2)*.12)*150)*ri # le front plissé
        st=ss(3.44,3.30,y)*ss(2.55,2.75,y)*ss(.045,.11,x);m=m+(.0025+.006*o)*fibre(np.arctan2(x,-(z+.70))*.55+.10*y,g)*st # les joues et le cou en filaments
        return m+.0035*g+.0015*B3(P0,16,4)
    return f
globe=lambda P0:np.linalg.norm(sym(P0)-OEIL,axis=-1)-RO
# ---- le tronc : large et fibreux en haut, presque rien en bas
def flanc(P):x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];return (y-.52*x)*ss(1.75,2.15,y)+(y+.42*x-.30*z)*(1-ss(1.75,2.15,y))
def buste(P0):
    P=sym(P0);x,y,z=P[...,0],P[...,1],P[...,2]
    m=uni(.14,ell(P,(0,1.96,-.06),(.47,.66,.37)),ell(P,(0,2.30,-.03),(.56,.27,.31)));m=uni(.13,m,tub(P,[(0,.62,.10),(0,1.10,.12),(0,1.5,.08)],[.215,.180,.26],.10))
    m=moins(.12,m,ell(P,(0,1.18,-.32),(.34,.42,.22))) # le ventre, aspiré
    m=uni(.07,m,tub(P,[(.045,2.45,-.40),(.30,2.52,-.33),(.62,2.48,-.20)],[.035,.040,.055],.04),tub(P,[(.14,2.36,.26),(.42,2.30,.30),(.50,1.92,.30),(.20,1.78,.30)],.035,.04)) # clavicules, omoplates
    m=uni(.13,m,tub(P,[(.12,2.06,-.40),(.32,2.14,-.38),(.62,2.30,-.22)],[.10,.105,.075],.08),tub(P,[(.08,2.62,-.18),(.40,2.55,.02),(.66,2.46,-.02)],[.10,.10,.08],.06)) # pectoraux en éventail, trapèzes
    m=uni(.05,m,ell(P,EPAULE+V(-.015,.0,0),(.205,.245,.215))) # l'épaule : un dôme de muscle ; le bras sort dessous
    m=moins(.05,m,cap(P,(0,2.48,-.50),(0,1.72,-.50),.030,.035)) # le sillon du sternum
    for i in range(12):t=i/11;yy=.74+1.86*t;m=uni(.035,m,ell(P,(0,yy,.09+.30*math.sin(math.pi*min(t*1.12,1))),(.045,.052,.075))) # les vertèbres percent
    m=uni(.09,m,tub(P,[(0,2.40,-.20),COU+V(0,.04,0)],[.21,.140],.06))
    g=B3(P0,3.2,8);r_=np.linalg.norm(P-EPAULE-V(-.25,.22,0),axis=-1);ep=ss(.50,.62,x)*ss(1.98,2.1,y);a=np.arctan2(y-2.52,x-.42)
    m=m+.0095*fibre(flanc(P)*.62,g)*(1-ep)*ss(.75,1.2,y)*(1-ss(2.42,2.56,y))+.0055*fibre(a*.55+.30*z+.10*g,g)*ep
    return m+.006*B3(P0,7,8)
def ourlet(P):a=np.arctan2(P[...,2]-.0,P[...,0]-.3);return -.42+.16*B3(np.stack([np.cos(a)*1.4,0*a,np.sin(a)*1.4],-1),1.6,14)
def bassin(P0):
    P=sym(P0);x,y=P0[...,0],P0[...,1];nu=uni(.09,ell(P,(0,.42,.10),(.29,.24,.20)),cap(P,(0,.95,.10),(0,.45,.10),.185,.20),ell(P,(.225,.50,.02),(.085,.12,.10)),ell(P,HANCHE,(.19,.21,.19))) # les os des hanches
    t=nu-.028-.020*np.abs(B3(P0*V(1,2.2,1)+V(0,.5,0)*x[...,None],3.2,9));t=np.maximum(t,y-.60-.05*np.abs(x)-.03*B3(P0*V(1,0,1),5,9));return np.minimum(nu,t) # ce qui reste d'un pantalon
# ---- les membres : longs, lisses, des coudes et des genoux en boule
def brasH(P):
    a,b=EPAULE,COUDE;m=uni(.06,tub(P,[a,le(a,b,.35,(0,0,-.02)),le(a,b,.80),b],[.125,.122,.082,.074],.06),ell(P,b+V(0,.02,.05),(.092,.12,.085)));m=uni(.04,m,ell(P,b+V(.055,.0,.0),(.042,.06,.05)),ell(P,b+V(-.055,.0,.0),(.042,.06,.05)))
    w=np.arctan2(P[...,2]-.0,P[...,0]-a[0]);return m+.0045*fibre(w*.20+.05*P[...,1],B3(P,3,10))+.004*B3(P,8,10)
def brasB(P):
    a,b=COUDE,POIGNET;m=uni(.06,tub(P,[a,le(a,b,.22,(0,0,-.01)),le(a,b,.72),b],[.078,.102,.070,.066],.05),ell(P,b+V(.045,.05,.03),(.036,.045,.036)))
    m=uni(.02,m,cap(P,le(a,b,.55,(0,0,-.075)),le(a,b,.98,(0,0,-.062)),.014,.016));w=np.arctan2(P[...,2]-.0,P[...,0]-1.03);return m+.0035*fibre(w*.20+.05*P[...,1],B3(P,3,11))+.004*B3(P,8,11)
DOIGTS=[(-.150,.96),(-.052,1.08),(.050,1.04),(.145,.88)]
def main(P): # énorme : une paume de battoir, de gros doigts noueux aux ongles épais
    q=P-POIGNET;m=uni(.06,cap(q,(0,.02,0),(0,-.12,0),.066,.070),tub(q,[(0,-.10,0),(-.005,-.44,0)],[.075,.085],.05),cap(q,(-.005,-.42,-.125),(-.005,-.42,.120),.078,.074),cap(q,(0,-.18,-.04),(0,-.40,-.12),.06,.07),cap(q,(0,-.18,.04),(0,-.40,.11),.055,.066))
    for z,l in DOIGTS: # de profil la main est plate : les doigts s'écartent d'avant en arrière
        p=[(-.005,-.42,z),(-.015,-.42-.30*l,z*1.42),(-.055,-.42-.55*l,z*1.62),(-.125,-.42-.74*l,z*1.66)]
        m=uni(.025,m,tub(q,p,[.060,.049,.045,.036],.018),ell(q,p[1],(.056,.058,.056)),ell(q,p[2],(.050,.050,.050)));m=uni(.008,m,cap(q,V(*p[3])+V(.022,.03,0),V(*p[3])+V(-.022,-.065,0),.020,.013)) # l'ongle
        m=uni(.02,m,cap(q,(.045,-.12,z*.35),(.060,-.40,z*.95),.014,.018)) # les tendons du dos de la main
    p=[(-.02,-.14,-.07),(-.05,-.34,-.23),(-.085,-.56,-.325),(-.12,-.74,-.345)];m=uni(.03,m,tub(q,p,[.066,.058,.050,.038],.02),ell(q,p[2],(.054,.054,.054)));m=uni(.008,m,cap(q,V(*p[3])+V(.012,.03,-.012),V(*p[3])+V(-.02,-.06,-.012),.020,.013))
    return m+.0035*B3(P,14,12)
def cuisse(P):
    a,b=HANCHE,GENOU;m=uni(.07,tub(P,[a,le(a,b,.35,(.01,0,-.02)),le(a,b,.85),b],[.165,.148,.094,.088],.06),ell(P,b+V(0,.0,-.045),(.098,.125,.09)));y=P[...,1]
    t=np.maximum(m-.036-.028*np.abs(B3(P*V(1,.8,1)+V(0,.9,0)*P[...,0:1],3.4,13))-.010*B3(P,11,13),ourlet(P)-y);w=np.arctan2(P[...,2],P[...,0]-.3);return np.minimum(m+.004*fibre(w*.2,B3(P,3,13))+.004*B3(P,8,13),t)
def tibia(P):
    a,b=GENOU,CHEVILLE;m=uni(.06,tub(P,[a,le(a,b,.5,(0,0,-.01)),b],[.088,.070,.062],.05),ell(P,le(a,b,.28,(0,0,.06)),(.088,.33,.092)));m=uni(.03,m,cap(P,le(a,b,.05,(0,0,-.07)),le(a,b,.9,(0,0,-.05)),.030,.024),cap(P,le(a,b,.5,(0,0,.08)),le(a,b,1,(0,-.02,.065)),.024,.026),ell(P,b+V(.060,.02,0),(.036,.05,.05)),ell(P,b+V(-.060,.02,0),(.036,.05,.05)))
    return m+.004*B3(P,8,15)
def pied(P): # un long pied d'homme, talon haut, cinq orteils
    m=uni(.06,tub(P,[CHEVILLE,(.385,-3.22,.16),(.40,-3.47,-.16)],[.074,.092,.085],.05),cap(P,CHEVILLE+V(0,-.02,0),(.38,-3.03,.44),.066,.070),cap(P,(.32,-3.51,-.20),(.485,-3.52,-.16),.070,.062))
    for k,(l,e) in enumerate(((.30,.046),(.27,.038),(.25,.036),(.21,.034),(.17,.032))):
        x=.305+k*.052;p=[(x,-3.52,-.20),(x-.012+k*.010,-3.525,-.24-l*.55),(x-.016+k*.014,-3.585,-.24-l)];m=uni(.018,m,tub(P,p,[e+.006,e,e*.86],.015));m=uni(.006,m,cap(P,V(*p[2])+V(0,.026,.01),V(*p[2])+V(0,.010,-.05),.014,.010))
    m=uni(.03,m,*[cap(P,(.385+(k-1.5)*.02,-3.12,.10),(.40+(k-1.5)*.05,-3.44,-.20),.014,.016) for k in range(4)]);return np.maximum(m+.003*B3(P,14,16),-3.64-P[...,1])
# ---- monter
def maigrir(v,t,c):
    m=bpy.data.meshes.new('m');m.from_pydata(v.tolist(),[],t.tolist());o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,c/len(t));e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();r=np.array([x.co for x in e.vertices]),np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o);return r
bpy.ops.wm.read_factory_settings(use_empty=True)
def forme(f,lo,hi,pas,c):
    v,t=maigrir(*tirer(f,lo,hi,pas),c);n=grad(f,v,pas*.8);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (g*n[t[:,0]]).sum()<0:t=t[:,::-1]
    return v,t,n,np.mean([np.clip(f(v+n*d)/d,0,1) for d in(.025,.06,.12)],0)
D=lambda *P:(tuple(np.min(P,0)-.32),tuple(np.max(P,0)+.32))
MEMBRES={'UpperArm':(brasH,*D(EPAULE,COUDE),.0125,1200),'LowerArm':(brasB,*D(COUDE,POIGNET),.0115,1100),'Hand':(main,tuple(POIGNET+V(-.32,-1.45,-.60)),tuple(POIGNET+V(.2,.16,.42)),.0115,2300),'UpperLeg':(cuisse,*D(HANCHE,GENOU),.0145,1100),'LowerLeg':(tibia,*D(GENOU,CHEVILLE),.0115,1000),'Foot':(pied,(.1,-3.70,-.80),(.75,-2.70,.62),.0105,1700)}
# 0 peau, 4 tissu, 7 oeil
TETES={'Head':0.,'Quart':.25,'Mi':.5,'Trois':.75,'Cri':1.}
P_=[(n,tete(o),(-.36,2.30 if o<.8 else 2.24,-1.22),(.36,4.02,-.05),.0098,6400,0,1) for n,o in TETES.items()]+[(n,globe,(-.17,3.43,-1.04),(.17,3.58,-.88),.0085,420,7,1) for n in TETES]+[('UpperTorso',buste,(-1.1,.45,-.75),(1.1,2.90,.72),.0155,7600,0,1),('LowerTorso',bassin,(-.62,.02,-.3),(.62,1.12,.5),.0155,1300,0,1)]
for n,(f,lo,hi,pas,c) in MEMBRES.items():
    for cote,s in(('Left',-1),('Right',1)):P_.append((cote+n,f,lo,hi,pas,c,0,s))
A=[];cache={}
for nom,f,lo,hi,pas,c,m,s in P_:
    k=nom[4:] if nom[:4]=='Left' else nom[5:] if nom[:5]=='Right' else None
    v,t,n,ao=cache[k] if k and k in cache else forme(f,lo,hi,pas,c)
    if k:cache[k]=(v,t,n,ao)
    A.append(dict(nom=nom,v=v,t=t,n=n[t],m=m,s=s,ao=ao))
print('pieces',{a['nom']:len(a['t']) for a in A if len(a['t'])>1500})
def deplier(L,marge,ang):
    d=0;vv,ff=[],[]
    for i,a in enumerate(L):vv.append(a['v']+V(0,0,4*i));ff.append(a['t']+d);d+=len(a['v'])
    vv,ff=np.concatenate(vv),np.concatenate(ff);me=bpy.data.meshes.new('a');me.from_pydata(vv.tolist(),[],ff.tolist());b=bpy.data.objects.new('a',me);bpy.context.scene.collection.objects.link(b);bpy.ops.object.select_all(action='DESELECT');bpy.context.view_layer.objects.active=b;b.select_set(True);me.uv_layers.new(name='UVMap')
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(ang),island_margin=marge,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT');u=np.empty(len(me.loops)*2,'f4');me.uv_layers[0].data.foreach_get('uv',u);bpy.data.objects.remove(b);u=u.reshape(-1,3,2);return (u-u.min((0,1)))/(u.max((0,1))-u.min((0,1))).max()*.994+.003
def etaler(uv,T):
    pris=np.zeros((T,T),int);face=np.full((T,T),-1,int);B=np.zeros((T,T,3),'f4');q=uv*T-.5
    for i,(a,b,c) in enumerate(q):
        x0,y0=np.floor(np.minimum(np.minimum(a,b),c)-1).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(a,b),c)+1).astype(int);x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,T-1),min(y1,T-1);D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(D)<1e-9 or x1<x0 or y1<y0:continue
        X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));l1=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D;l2=((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/D;l0=1-l1-l2;e=1.5/math.sqrt(abs(D));mi=np.minimum(np.minimum(l0,l1),l2);S=face[y0:y1+1,x0:x1+1];ok=(mi>-e)&((mi>=0)|(S<0));S[ok]=i;pris[y0:y1+1,x0:x1+1]+=mi>1e-3;B[y0:y1+1,x0:x1+1][ok]=np.stack([l0,l1,l2],-1)[ok]
    return face,B,int((pris>1).sum())
OUV={n:o for n,o in TETES.items()}
def couleur(a,p,o,nn):
    x,y,z=np.abs(p[:,0]),p[:,1],p[:,2];nom,m,g=a['nom'],a['m'],30 if a['s']>0 else 130;n=len(p)
    if m==7: # le globe : humide, veiné, un iris presque blanc
        q=np.stack([x,y,z],1)-OEIL;d=np.hypot(q[:,0]+.004,q[:,1]+.007);ve=1-ss(0,.10,np.abs(bruit(q*60,g)));c=C(.74,.74,.78)*(1-.25*ss(.025,.05,d))[:,None];c=c*(1-.45*ve*ss(.024,.04,d))[:,None]+C(.55,.12,.14)*.45*(ve*ss(.024,.04,d))[:,None]
        i_=1-ss(.0215,.0235,d);c=c*(1-i_)[:,None]+(C(.50,.62,.86)*(1+.25*np.sin(np.arctan2(q[:,1],q[:,0])*26))[:,None])*i_[:,None];an=np.exp(-((d-.0215)/.0028)**2)+(1-ss(.0065,.0085,d));return c*(1-.9*np.clip(an,0,1))[:,None],np.full(n,.12),None
    def toile(p):t=np.sin((p[:,0]+p[:,2])*170)*np.sin(p[:,1]*170);return C(.085,.085,.105)*(1+.14*t+.35*bruit(p*V(5,2,5),g+2)+.2*bruit(p*30,g+3))[:,None]
    pq=np.stack([x,y,z],1);ga=bruit(pq*3.2,8)
    if nom=='UpperTorso':w=flanc(pq)*.62;ep=ss(.50,.62,x)*ss(1.98,2.1,y);fi=fibre(w,ga)*(1-ep)*(1-ss(2.42,2.56,y))+fibre(np.arctan2(y-2.52,x-.42)*.55+.30*z+.10*ga,ga)*ep
    elif nom in OUV:fi=fibre(np.arctan2(x,-(z+.70))*.55+.10*y,bruit(p*5,3))*ss(3.44,3.30,y)
    else:fi=.6*bruit(p*V(16,2.2,16),g+6)
    pli=lambda q:.55*bruit(q*V(22,60,22),g+7)+.5*bruit(q*75,g+8)
    # la peau : froide, violacée dans les creux, rosée sur les os ; les filaments plus sombres
    c=C(.665,.645,.665)*(1+.08*bruit(p*3,g+9)+.06*bruit(p*17,g+10)+.05*bruit(p*70,g+11))[:,None]
    fo=ss(.0,-.9,fi);c=c*(1-.26*fo)[:,None]+C(.42,.24,.33)*.26*fo[:,None]
    bl=ss(.05,.6,bruit(p*2.4,g+12));c=c*(1-.30*bl)[:,None]+C(.50,.42,.58)*.30*bl[:,None];ro_=ss(.15,.65,bruit(p*2.9,g+22));c=c*(1-.22*ro_)[:,None]+C(.72,.44,.44)*.22*ro_[:,None]
    cr=1-ss(.30,.95,o);c=c*(1-.62*cr)[:,None]+C(.20,.09,.15)*.62*cr[:,None]
    noir=np.zeros(n);fonce=np.zeros(n);gr=.20*bruit(p*4,g+13)+.22*bruit(p*34,g+14)
    if nom.endswith(('LowerArm','Hand')):fonce=ss(.10,-.75,y+gr) # la peau vire au violet noir vers les mains et les pieds : un dégradé, pas des taches
    if nom.endswith(('LowerLeg','Foot')):fonce=ss(-1.95,-2.85,y+gr)
    c=c*(1-.88*fonce)[:,None]+(C(.105,.062,.085)*(1+.5*bruit(p*9,g+15)+.25*bruit(p*40,g+16))[:,None])*.88*fonce[:,None]
    if nom in OUV:
        u=OUV[nom];D=.56*u;e=np.hypot((x-.094)/1.15,(y-3.500))
        cer=(1-ss(.050,.098,e))*ss(-.86,-.93,z);c=c*(1-.66*cer)[:,None]+C(.20,.075,.115)*.66*cer[:,None] # des yeux rougis à force de veiller
        ne=np.exp(-((x/.05)**2+((y-3.362)/.045)**2))*ss(-1.0,-1.05,z);c=c*(1-.78*ne)[:,None]+C(.13,.065,.08)*.78*ne[:,None]
        ch=ss(.10,.17,x+.03*bruit(p*9,g+30))*ss(3.43,3.34,y+.05*bruit(p*5,g+31))*ss(-.60,-.70,z)+ss(3.00-D*.5,2.86-D*.6,y)*ss(2.52,2.66,y)*ss(-.44,-.52,z)*(1-ss(.05,.10,x));ch=np.clip(ch,0,1)*(.50+.38*u)*(.72+.28*np.clip(fi,-1,1));c=c*(1-ch)[:,None]+C(.47,.085,.075)*ch[:,None] # la chair à vif sous une peau trop tendue : les joues, la gorge
        b=3.212+.025*min(u*2,1);bo=np.sqrt((x/(.056+.036*u))**2+((y-b+D*.49)/(.010+.505*D+.004))**2);le_=(1-ss(1.0,1.55 if u<.1 else 1.22,bo))*ss(-.90,-.96,z);c=c*(1-.55*le_)[:,None]+C(.34,.16,.22)*.55*le_[:,None]
        noir=1-ss(1.05,1.16,np.sqrt((x/(.056+.036*u))**2+((y-b+D*.49)/(.010+.505*D))**2+((z+1.0)/(.075+.17*u))**2))
        noir=np.maximum(noir,1-ss(.9,1.15,np.sqrt((x-.017)**2+(y-3.334)**2+(z+1.066)**2)/.013)*1.)
    c=c*(1-.97*noir)[:,None]+C(.016,.008,.011)*.97*noir[:,None];ro=.56-.08*fonce-.1*noir
    if nom.endswith('UpperLeg'):j=ourlet(p)-y<.01
    elif nom=='LowerTorso':j=y<.62+.05*x+.03*bruit(p*V(1,0,1)*5,9)
    else:j=np.zeros(n,bool)
    c=np.where(j[:,None],toile(p),c);ro=np.where(j,.92,ro);return c,ro,pli
TE={}
for cle,L,T in(('tete',[a for a in A if a['nom'] in TETES],2048),('corps',[a for a in A if a['nom'] not in TETES],2048)):
    best=None
    for ang in(66,58,50,42): # un dépliage où aucun triangle n'en recouvre un autre : sinon le noir de la bouche déteint sur la joue
        uv=deplier(L,.0022,ang)*(np.array([1,.945]) if cle=='corps' else 1);F,BA,n2=etaler(uv,T);print(cle,'angle',ang,'texels pris deux fois',n2)
        if best is None or n2<best[0]*.6:best=(n2,uv,F,BA)
        if n2<40:break
    _,uv,F,BA=best;im=np.full((T,T,3),.05,'f4');ru=np.full((T,T),.8,'f4');rel=np.zeros((T,T,3),'f4')+V(.5,.5,1);i0=0
    for a in L:
        t=a['t'];nt=len(t);k=(F>=i0)&(F<i0+nt);fi=F[k]-i0;w=BA[k][:,:,None];p=(a['v'][t][fi]*w).sum(1);o=(a['ao'][t][fi]*w[...,0]).sum(1);nn=nor((a['n'][fi]*w).sum(1));c,ro,ha=couleur(a,p,o,nn);im[k]=c*(.66+.34*ss(.1,.9,o))[:,None];ru[k]=ro;U3=uv[i0:i0+nt];i0+=nt;ms=V(a['s'],1,1)
        n2=nn
        if ha:e=.004;H=np.stack([ha(p+q*e)-ha(p-q*e) for q in np.eye(3)],1)/(2*e)*.0022;n2=nor(nn-(H-(H*nn).sum(1)[:,None]*nn))
        v=a['v']*ms;N_=a['n']*ms;n2,nn=n2*ms,nn*ms
        if a['s']<0:t=t[:,::-1];N_=N_[:,::-1];U3=U3[:,::-1]
        Q=v[t];e1,e2=Q[:,1]-Q[:,0],Q[:,2]-Q[:,0];u1,u2=U3[:,1]-U3[:,0],U3[:,2]-U3[:,0];d=u1[:,0]*u2[:,1]-u2[:,0]*u1[:,1];d=np.where(abs(d)<1e-12,1e-12,d);Tg=(e1*u2[:,1:2]-e2*u1[:,1:2])/d[:,None];Bt=(e2*u1[:,0:1]-e1*u2[:,0:1])/d[:,None];T_=Tg[fi];T_=nor(T_-(T_*nn).sum(1)[:,None]*nn);B_=np.cross(nn,T_);B_*=np.sign((B_*Bt[fi]).sum(1))[:,None];rel[k]=np.stack([(n2*T_).sum(1),(n2*B_).sum(1),(n2*nn).sum(1)],1)*.5+.5
        a.update(fv=v,ft=t,fn=N_,fu=U3,mat=cle)
    from scipy.ndimage import distance_transform_edt as edt;ii=edt(F<0,return_distances=False,return_indices=True);im,ru,rel=(a[tuple(ii)] for a in(im,ru,rel)) # aucun vide entre les îlots : un triangle minuscule y tombait, en noir
    TE[cle]=(im,rel,ru)
# ---- quelques loques au bas du pantalon
W=512;Y,X=np.mgrid[0:W,0:W]/W;g=lambda fx,fy,s:bruit(np.stack([X.ravel()*fx,Y.ravel()*fy,0*X.ravel()],1),s).reshape(W,W);lo=np.abs(np.sin(X*np.pi*12+np.sin(Y*np.pi*16)*.9));pap=C(.50,.41,.18)*(1+.20*(lo>.72)-.10*(lo<.25)+.16*g(5,5,1)+.10*g(40,40,2))[...,None];pap*=(1-.2*Y)[...,None]
drap=C(.115,.118,.135)*(1+.3*g(9,9,4)+.15*g(90,90,5))[...,None];et=(X>.80)[...,None];LAM=np.where(et,drap,pap)[::-1]
def bande(p,n,dr,l,w,u0,lu,courbe): # une lanière : pleine, un peu tordue, le bout déchiré
    n=nor(V(*n));dr=nor(V(*dr));cs=nor(np.cross(n,dr));k=5;v=[];nn=[];u=[]
    for i in range(k):
        s=i/(k-1);c=p+dr*l*s+V(0,-1,0)*l*courbe*s*s+n*(.02+l*.16*math.sin(s*2.4));e=(1-.35*s) if i<k-1 else rg.uniform(.12,.5);tw=cs*math.cos(s*.9)+n*math.sin(s*.9);h=nor(np.cross(tw,-dr))
        for a,b in((-1,0),(0,.05),(1,0)):v.append(c+tw*a*w*.5*e+n*b*w);nn.append(nor(n+tw*a*.4));u.append((u0+lu*(a+1)/2,1-s*.96-.02))
    v,nn,u=map(np.array,(v,nn,u));t=np.array([q for i in range(k-1) for x,y in((0,1),(1,2),(2,0)) for q in((i*3+x,i*3+3+x,i*3+3+y),(i*3+x,i*3+3+y,i*3+y))]);g_=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);cc=v.reshape(-1,3,3).mean(1).repeat(3,0)
    if (g_*(v[t].mean(1)-cc[t].mean(1))).sum()<0:t=t[:,::-1]
    return v,t,nn[t],u[t]
def semer(v,L,N,nb,poids,ecart):
    a=np.linalg.norm(np.cross(v[L[:,1]]-v[L[:,0]],v[L[:,2]]-v[L[:,0]]),axis=1)*poids;pris=[]
    for i in rg.choice(len(L),nb*30,p=a/a.sum()):
        b=rg.dirichlet((1,1,1));p=b@v[L[i]]
        if all(np.linalg.norm(p-q[0])>ecart for q in pris):pris.append((p,nor(b@N[i]),i))
        if len(pris)>=nb:break
    return pris
def joindre(L):
    d=0;a,b,c,e=[],[],[],[]
    for v,t,n,u in L:a.append(v);b.append(np.asarray(t)+d);c.append(n);e.append(u);d+=len(v)
    return [np.concatenate(x) for x in(a,b,c,e)]
R={}
for a in A:R.setdefault((a['nom'],a['mat']),[]).append((a['fv'],a['ft'],a['fn'],a['fu']))
for s,cote in((-1,'Left'),(1,'Right')):
    for nom,nb,y0,y1,etoffe,l in(('UpperLeg',9,-.22,-.55,True,(.18,.42)),):
        b=next(a for a in A if a['nom']==cote+nom);c=b['fv'][b['ft']].mean(1)[:,1]
        # chaque pièce n'a qu'une matière : ces lanières prennent la couleur d'un coin du corps
        for p,n,i in semer(b['fv'],b['ft'],b['fn'],nb,((c<y0)&(c>y1))+1e-9,.10):
            v,t,nn,u=bande(p-n*.015,n,V(0,-1,.10)+n*.15+rg.normal(0,.1,3),rg.uniform(*l),rg.uniform(.07,.15),0,1,.1);R[(cote+nom,'corps')].append((v,t,nn,np.stack([(.905 if etoffe else .952)+u[...,0]*.036,.952+u[...,1]*.04],-1)))
im,rel,ru=TE['corps'] # le coin réservé : toile, puis papier peint
T=2048;z0=int(.95*T)
for x0,x1,sx in((.903,.943,.82),(.950,.990,.1)):
    a_,b_=int(x0*T),int(x1*T);im[z0:,a_:b_]=LAM[np.linspace(0,W-1,T-z0).astype(int)[:,None],np.linspace(sx*W,(sx+.16)*W,b_-a_).astype(int)];rel[z0:,a_:b_]=V(.5,.5,1);ru[z0:,a_:b_]=.9
for y in(1,-1):
    e=(OEIL+V(-.004,-.007,-RO+.004))*V(y,1,1);h=.006;q=np.array([(a,b_,d) for a in(-h,h) for b_ in(-h,h) for d in(-h,h)]);t=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]);gn=nor(np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]));t=np.where(((gn*q[t].mean(1)).sum(1)>0)[:,None],t,t[:,::-1]);gn=nor(q[t].mean(1));cube=(q,t,np.repeat(gn[:,None],3,1),np.zeros((12,3,2))+.5);R[('RepOeil'+('D' if y==1 else 'G'),'corps')]=[(q+e,*cube[1:])]
for nom,o in(('RepO',V(0,0,0)),('RepX',V(1,0,0)),('RepY',V(0,1,0))):R[(nom,'corps')]=[(cube[0]+o,*cube[1:])]
bpy.ops.wm.read_factory_settings(use_empty=True)
def tx(nom,a,lin=False):h,w=a.shape[:2];i=bpy.data.images.new(nom,w,h);i.colorspace_settings.name='Non-Color' if lin else 'sRGB';i.pixels.foreach_set(np.concatenate([np.clip(a,0,1),np.ones((h,w,1))],2).astype('f4').ravel());i.pack();return i
def matiere(nom,c,r=None,ro=None):
    m=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.88
    def im_(i):n=t.nodes.new('ShaderNodeTexImage');n.image=i;return n.outputs[0]
    if isinstance(c,tuple):b.inputs['Base Color'].default_value=(*c,1);return m
    t.links.new(im_(c),b.inputs['Base Color'])
    if r is not None:n=t.nodes.new('ShaderNodeNormalMap');t.links.new(im_(r),n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal'])
    if ro is not None:s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(im_(ro),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness'])
    return m
M={k:matiere('Crea_'+k,tx('creature_'+k,a),tx('creature_'+k+'_r',r,1),tx('creature_'+k+'_m',np.stack([0*u,u,0*u],-1),1)) for k,(a,r,u) in TE.items()}
J=dict(pieces=[],ray=.0075,coul=[.92,.96,1])
for (nom,m),L in R.items():
    v,t,n,u=joindre(L);uu,i=np.unique(t,return_inverse=True);v=v[uu];t=i.reshape(-1,3);e=bpy.data.meshes.new(nom);e.from_pydata(ble(v).tolist(),[],t.tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(u,'f4').ravel());e.polygons.foreach_set('use_smooth',[True]*len(t));e.normals_split_custom_set(ble(np.asarray(n).reshape(-1,3)).tolist());e.materials.append(M[m]);o=bpy.data.objects.new(nom,e);bpy.context.scene.collection.objects.link(o);a,b=v.min(0),v.max(0);J['pieces'].append(dict(n=nom,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)))
J['pieces'].sort(key=lambda r:r['n']);BRI=OEIL+V(-.004,-.007,-RO+.004);J['yeux']=[(BRI*V(y,1,1)).tolist() for y in(1,-1)];json.dump(J,open(OUT+'/creature.json','w'))
bpy.ops.export_scene.gltf(filepath=OUT+'/creature.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False);print('retournés',endroit.retourner(OUT+'/creature.glb'),'triangles',sum(r['tri'] for r in J['pieces']),{r['n']:r['tri'] for r in J['pieces'] if r['tri']>1500})
Tt=lambda p:'V(%s)'%', '.join('%g'%round(float(x),3) for x in p);mem=lambda s:', '.join(Tt(q*V(s,1,1)) for q in(EPAULE,COUDE,POIGNET,HANCHE,GENOU,CHEVILLE))
print('STATURE creature = { Waist = %s, Neck = %s, Left = { %s }, Right = { %s },\n\t\tyeux = { %s, %s }, rayon = 0.0075, couleur = rgb(235, 245, 255) },'%(Tt(TAILLE),Tt(COU),mem(-1),mem(1),Tt(BRI),Tt(BRI*V(-1,1,1))))
