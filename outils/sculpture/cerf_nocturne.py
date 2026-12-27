# cerf_nocturne.py <dossier> [noms…] : le cerf décharné (corps noir, os pâle, griffes, ramure de bois mort) et ses skins, au format de modeles/monstres.
# Un seul corps continu, coupé en pièces au repos, comme la Créature (creature_ecorchee.py, dont il reprend le torse et les bras). Imprime la ligne STATURES.cerf.
# Les filaments sont de fines mèches en volume, pas des plans transparents : Roblox montre mal la transparence des images.
import bpy,sys,os,json,math,time,numpy as np
from multiprocessing import Pool
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI)
import creature_ecorchee as C,crane_cerf as K,pattes_cerf as PC,endroit
from creature_ecorchee import V,F,ss,nor,cap,ell,uni,moins,inter,tub,mus,bruit,fil,corde
OUT=sys.argv[1] if len(sys.argv)>1 else '.';t0=time.time();dit=lambda *a:print(*a,round(time.time()-t0),'s',flush=True)
rg=np.random.default_rng(12);ble=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1);T_CORPS,T_TETE=2048,2048
# ---- le squelette, côté droit
C.EPAULE,C.COUDE,C.POIGNET=V(.72,2.30,-.44),V(1.00,.66,-.12),V(1.12,-1.10,-.34)
C.HANCHE=V(.25,.30,.10);HA=V(.25,.26,.08);FIN=1.10 # FIN : les pattes, amincies
GE,JA=HA+PC.GENOU,HA+PC.JARRET
NU=V(0,2.60,-.62);H0=V(.05,3.00,-1.30);SK=.94;PI,RO=math.radians(9),math.radians(-4) # la tête au bout du cou, un peu de travers
def poser(p):
    p=np.asarray(p,float)*SK;y,z=p[...,1],p[...,2];y,z=y*math.cos(PI)+z*math.sin(PI),z*math.cos(PI)-y*math.sin(PI);x=p[...,0];return np.stack([x*math.cos(RO)-y*math.sin(RO),x*math.sin(RO)+y*math.cos(RO),z],-1)+H0
# ---- le corps
def torse(P):
    m=C.tronc(P);y,z=P[:,1],P[:,2];m=m+.030*ss(.62,.95,y)*ss(1.55,1.15,y)+.012*ss(2.6,2.2,y) # la taille creusée
    x=np.abs(P[:,0]);q=np.stack([x,y,P[:,2]],1)
    for i in range(9):t=i/8;m=uni(.03,m,cap(q,(0,1.05+1.45*t,.225+.10*np.sin(np.pi*min(1,t*1.15))-.32*ss(.35,1,t)),(0,1.00+1.45*t,.33+.13*np.sin(np.pi*min(1,t*1.1))-.32*ss(.35,1,t)),.040,.020)) # les épines du dos percent
    return m
CO=[V(0,2.30,-.42),V(.03,2.62,-.60),V(.10,2.90,-.88),V(.07,3.00,-1.16),V(.05,3.02,-1.36)]
def cou(P):
    m=tub(P,CO,[.25,.185,.150,.155,.17],.08)
    for i in range(7):
        t=i/6*3.3;k=min(int(t),3);p=C.le(CO[k],CO[k+1],t-k);m=uni(.03,m,ell(P,p+V(0,.155-.012*i*.3,.06),(.034,.062,.045)))
    for s in(1,-1):m=uni(.035,m,tub(P,[V(.10*s,2.40,-.66),V(.06+.13*s,2.70,-.92),V(.06+.17*s,2.88,-1.24)],[.040,.034,.044],.03),tub(P,[V(.22*s,2.42,-.40),V(.10+.14*s,2.80,-.72),V(.05+.17*s,3.04,-1.2)],[.04,.036,.04],.03))
    a=np.arctan2(P[:,0]-.06,P[:,1]-2.8);return m-.010*corde(a*9+4*P[:,2]+bruit(P*4,6))
DOIGTS=[(.150,.98,.15),(.050,1.14,.04),(-.055,1.06,-.08),(-.150,.86,-.20)];PLIE=((.10,.26,.28),(.05,.36,.34)) # droite, gauche
def griffes(P,plie): # la main d'os : la paume et les doigts, puis les griffes seules. x : dos de la main, y : haut, z : pouce
    q=P-C.POIGNET;q=np.stack([q[:,0],q[:,1],-q[:,2]],1);g=bruit(P*6,17);u=[]
    m=uni(.05,cap(q,(0,.06,0),(0,-.12,0),.066,.070),ell(q,(.005,-.30,0),(.078,.29,.205)),ell(q,(-.045,-.24,.12),(.060,.17,.085)));m=moins(.06,m,ell(q,(-.10,-.32,.01),(.035,.12,.07)))
    def doigt(b,l,ec,r,pl,ax=0.):
        p=[V(*b)];an=0
        for i,k in enumerate((.42*l,.33*l,.25*l)):an+=pl[i];h=np.cos(an);d=V(-np.sin(an)*np.cos(ax),-h*np.cos(ec),h*np.sin(ec)+np.sin(an)*np.sin(ax));p.append(p[-1]+d*k)
        f=uni(.016,cap(q,p[0],p[1],r*1.18,r*.86),cap(q,p[1],p[2],r*.90,r*.74),cap(q,p[2],p[3],r*.76,r*.62));f=uni(.026,f,*[ell(q,p[i],(r*1.10,r*1.40,r*1.10)) for i in(1,2)])
        an+=.30;h=np.cos(an);d2=V(-np.sin(an)*np.cos(ax),-h*np.cos(ec),h*np.sin(ec)+np.sin(an)*np.sin(ax));an+=.40;h=np.cos(an);d3=V(-np.sin(an)*np.cos(ax),-h*np.cos(ec),h*np.sin(ec)+np.sin(an)*np.sin(ax));e=.24+.12*l
        u.append(uni(.012,cap(q,p[3]-d*r*.9,p[3]+d2*e*.5,r*.80,r*.56),cap(q,p[3]+d2*e*.5,p[3]+d2*e*.5+d3*e*.55,r*.56,r*.06)));return f,p
    for i,(z,l,ec) in enumerate(DOIGTS):f,p=doigt((0,-.50+.035*abs(i-1.2),z),l,ec,.055,[plie[0]*(1+.12*i),plie[1]*(1+.1*i),plie[2]]);m=uni(.032,m,f,cap(q,(.045,.02,z*.35),p[0]+V(.050,.02,0),.018,.028))
    f,p=doigt((-.01,-.16,.13),.68,.80,.062,[.22,plie[1]*.7,plie[2]*.8],.5);m=uni(.045,m,f);return m-.004*g-.0035*bruit(P*17,18),np.minimum.reduce(u)
def main(P,k):a,b=griffes(P,PLIE[k]);return np.minimum(a,b)
def patte(f,e):
    def g(P):q=P-HA;return f(q)+e
    return g
def jambe(P):q=P-HA;return uni(.05,PC.jambe(q)+.022,cap(q,PC.GENOU+V(0,.02,-.12),PC.GENOU+V(0,-.10,-.10),.085,.06))
def pied(P):q=P-HA;return uni(.05,PC.canon(q)+.018,PC.sabot(q))
def cuisse(P):q=P-HA;y=q[:,1];return PC.cuisse_nue(q)+.055+.065*ss(-.55,.15,y)+.010*fil(np.arctan2(q[:,2],q[:,0])*7+y*2,bruit(P*3,24))
OS=dict(tronc=(torse,(-.98,-.10,-.95),(.98,2.75,.62)),cou=(cou,(-.45,2.0,-1.62),(.55,3.35,-.05)),
 bras=(C.bras,*C.boite(C.EPAULE,C.COUDE,m=.36)),avant=(C.avant,*C.boite(C.COUDE,C.POIGNET,m=.26)),main=(None,C.POIGNET+V(-1.5,-2.5,-1.35),C.POIGNET+V(.35,.18,1.1)),
 cuisse=(cuisse,HA+V(-.45,-1.62,-.85),HA+V(.50,.40,.50)),tibia=(jambe,HA+V(-.25,-2.50,-.85),HA+V(.45,-.95,.80)),pied=(pied,HA+V(-.25,-3.80,-.75),HA+V(.58,-1.80,.85)))
SOUDE=dict(cou=.10,bras=.07,avant=.05,main=.035,cuisse=.20,tibia=.05,pied=.04)
MEMBRES=[('tronc',1),('cou',1)]+[(n,s) for n in('bras','avant','main','cuisse','tibia','pied') for s in(1,-1)]
def loc(P,s):return (P*V(s,1,1)+(0 if s>0 else 1)*.02*np.stack([bruit(P*1.7,90),bruit(P*1.7,91),bruit(P*1.7,92)],1)).astype(F)
def os_(n,s,P):
    f,lo,hi=OS[n];q=loc(P,s);lo,hi=V(*lo),V(*hi);d=np.linalg.norm(np.maximum(np.maximum(lo-q,q-hi),0),axis=1);r=d+.12;k=d<=0
    if k.any():r[k]=main(q[k],0 if s>0 else 1) if n=='main' else f(q[k])
    return r
def corps(P):
    m=None;L={}
    for n,s in MEMBRES:d=os_(n,s,P);L[n,s]=d;m=d if m is None else uni(SOUDE[n],m,d)
    return m-.007*bruit(P*8,9)*ss(-.1,.4,bruit(P*1.8,12)),L
def piece(P,n,s):
    m,L=corps(P)
    if n in('haut','bas'):h=(1 if n=='haut' else -1)*(.72-P[:,1]);return np.maximum(inter(.008,m,L['tronc',1]-(.02 if n=='haut' else .04)),np.minimum(h-.07,np.linalg.norm(P-V(0,.72,.1),axis=1)-.18))
    return inter(.008,m,L[n,s]-(.035 if n=='cuisse' else .018))
# ---- la tête : le crâne d'avant, des dents en aiguilles, une ramure de bois mort
def peau_(q):return ss(.00,.10,(q[:,2]+.98)*.55+.42*bruit(q*V(2.6,3.4,2.2),310)+.16*bruit(q*V(9,14,6),311)-.10*ss(.25,.5,q[:,1])) # le crâne n'est pas un masque : de la peau séchée y tient encore
def crane(P):return K.crane(P)-((.017*peau_(P.reshape(-1,3).astype(F))).reshape(P.shape[:-1])+(.012*bruit((P*2.4).reshape(-1,3),4)+.006*bruit((P*9).reshape(-1,3),14)).reshape(P.shape[:-1]))
def aiguilles(P,haut):
    g=np.random.default_rng(5 if haut else 8);L=[]
    for s in(1,-1):
        for j,a in enumerate(np.linspace(.80,1.93 if haut else 1.86,15)):
            if g.random()<.10:continue
            w=np.interp(a,(.8,1.36,1.65,1.95),(.19,.135,.10,.055) if haut else (.225,.142,.09,.03))*s;y=np.interp(a,(.8,1.4,1.95),(-.15,-.18,-.25)) if haut else np.interp(a,(.8,1.4,1.9),(-.42,-.45,-.47));l=(g.uniform(.10,.24)+(.17 if j in(10,13) else .06*(j%3==0)))*(1 if haut else .85);l*=.45 if g.random()<.1 else 1
            b=V(w,y,-a);c=b+V(s*g.uniform(-.01,.04),(-l if haut else l),g.normal(0,.035));L.append(K.dent(P,b,c,g.uniform(.017,.026),g.uniform(-.2,.6)))
    return np.minimum.reduce(L)
def courbe(P,pts,r):
    from scipy.interpolate import PchipInterpolator as I
    pts=np.array(pts,float);t=np.arange(len(pts));u=np.linspace(0,len(pts)-1,len(pts)*3-2);p=I(t,pts)(u);w=I(t,r)(u);m=None;f=P.reshape(-1,3)
    for a,b,c,d in zip(p,p[1:],w,w[1:]):k=cap(f,a,b,c,d);m=k if m is None else uni(.03,m,k)
    return m.reshape(P.shape[:-1])
BOIS={1:[([(.235,.44,-.52),(.36,.74,-.44),(.66,1.00,-.22),(1.06,1.08,-.05),(1.42,1.32,-.16),(1.60,1.72,-.40),(1.52,1.98,-.66)],[.105,.098,.085,.090,.068,.045,.010]),
  ([(.33,.68,-.46),(.36,.86,-.74),(.28,1.14,-.90),(.36,1.40,-.92)],[.062,.050,.036,.008]),([(.66,1.0,-.22),(.62,1.34,-.30),(.78,1.62,-.22),(.70,1.92,-.34)],[.066,.052,.036,.008]),([(1.06,1.08,-.05),(1.12,1.40,.06),(1.02,1.70,.02),(1.14,1.94,-.08)],[.066,.046,.034,.007]),
  ([(.78,1.62,-.22),(.95,1.76,-.32),(.98,1.90,-.44)],[.030,.022,.006]),([(1.42,1.32,-.16),(1.66,1.30,-.34),(1.78,1.42,-.50)],[.044,.032,.007]),([(1.12,1.40,.06),(1.30,1.52,.14)],[.028,.006]),([(.50,.88,-.34),(.56,.76,-.12),(.70,.72,.06)],[.040,.028,.006])],
 -1:[([(.235,.44,-.52),(.40,.70,-.40),(.62,.92,-.30),(.98,1.16,-.34),(1.22,1.22,-.18),(1.52,1.44,-.10),(1.60,1.60,-.06)],[.120,.112,.094,.100,.078,.070,.052]),
  ([(.36,.62,-.42),(.46,.78,-.72),(.40,1.02,-.98),(.24,1.18,-1.06)],[.064,.052,.040,.008]),([(.62,.92,-.30),(.50,1.24,-.26),(.58,1.50,-.40),(.40,1.80,-.36),(.44,1.96,-.42)],[.070,.056,.042,.028,.007]),([(.98,1.16,-.34),(1.0,1.46,-.52),(.90,1.72,-.50),(1.04,1.90,-.64)],[.062,.046,.032,.007]),
  ([(1.22,1.22,-.18),(1.36,1.06,.02),(1.58,1.04,.10)],[.050,.036,.007]),([(1.60,1.60,-.06),(1.66,1.74,-.08)],[.030,.004]),([(1.57,1.58,-.08),(1.54,1.76,-.12)],[.026,.004]),([(1.61,1.58,-.02),(1.72,1.66,.04)],[.024,.004]),([(.58,1.50,-.40),(.72,1.62,-.52)],[.026,.005])]}
GENRE='mort' # comment pousse la ramure d'un skin
def tordre(P,s): # on déforme l'espace : le contraire de ce qu'on voit
    x,y,z=P[...,0],P[...,1],P[...,2];w=ss(.6,1.1,y);g=GENRE;k=(P*1.7).reshape(-1,3);b=lambda n:bruit(k,n).reshape(x.shape)
    x=x*(1+.22*w)+w*.07*b(60);z=z-w*.20*(y-.7)+w*.07*b(61);y=y+w*.05*b(62) # serrés et couchés : ils passent les portes
    if g=='large':x=.62+(x-.62)*(1-.13*w)
    if g=='trapu':y=y+w*.24*np.maximum(y-.8,0)
    if g=='droit':z=z+w*.25*(y-.7)
    if g=='tombe':y=y+w*.35*np.maximum(x-.5,0)**1.3
    if g=='flamme':x=x+w*.10*np.sin(y*7+s)
    return np.stack([x,y,z],-1)
def ramure(P,s):
    q=tordre(P*V(s,1,1),s);L=BOIS[s][:]
    if GENRE=='casse' and s<0:L=L[:3]+L[5:8];L[0]=(L[0][0][:4]+[(1.14,1.22,-.26)],L[0][1][:4]+[.05]);L=L[:3]
    m=np.minimum.reduce([courbe(q,*b) for b in L]) if len(L)<2 else None
    if m is None:
        m=courbe(q,*L[0])
        for b in L[1:]:m=uni(.045,m.ravel(),courbe(q,*b).ravel()).reshape(m.shape)
    f=q.reshape(-1,3);r=(.020*np.abs(bruit(f*V(9,2.6,9)+bruit(f*3,63)[:,None]*.5,64))+.011*bruit(f*V(24,8,24),65)+.012*bruit(f*5,66)).reshape(m.shape);noeud=ss(.42,.6,bruit(f*3.1,67)).reshape(m.shape);return m+r-.022*noeud
OR=V(.29,.21,-.29) # sous la surface du crâne : dehors, l'oreille flottait
def oreille(P): # une feuille déchirée, repère : le pivot
    q=P.reshape(-1,3);t=np.clip(q@nor(V(.66,-.22,.58)),0,.95);w=.13*np.sin(np.pi*np.clip(t/.95,0,1)**.7)+.02+.035*ss(.30,.0,t);a=q-t[:,None]*nor(V(.66,-.22,.58));n=nor(V(-.1,.9,-.3));h=a@n;b=np.linalg.norm(a-h[:,None]*n,axis=1);m=np.maximum(b-w+.05*np.maximum(bruit(q*V(9,3,9),70),0),np.abs(h+.9*b*b-.02)-.018);return m.reshape(P.shape[:-1])
def tirer(f,lo,hi,pas,p):
    n=[int((h-l)/pas)+1 for l,h in zip(lo,hi)];g=np.stack(np.meshgrid(*[l+pas*np.arange(k) for l,k in zip(lo,n)],indexing='ij'),-1).astype(F);from skimage.measure import marching_cubes
    d=np.concatenate(p.map(_b,[(f,x) for x in np.array_split(g.reshape(-1,3),48)],chunksize=1)).reshape(n);v,t,_,_=marching_cubes(d,0,spacing=(pas,)*3);return v+V(*lo),t
CHAMPS={};FO={}
def _b(a):
    f,P=a
    if f[0] in CHAMPS:return CHAMPS[f[0]](P,*f[1:])
    if f[0]=='piece':
        n,s=f[1:] # loin de l'os, inutile de tout calculer
        k=np.ones(len(P),bool) if n in('haut','bas') else os_(n,s,P)<.09;r=np.full(len(P),.1,F)
        if k.any():r[k]=piece(P[k],n,s)
        return r
    if f[0]=='corps':return corps(P)[0]
    if f[0]=='main':return griffes(loc(P,f[1]),PLIE[0 if f[1]>0 else 1])[1]
    return {'crane':crane,'dentsH':lambda q:aiguilles(q,1),'dentsB':lambda q:aiguilles(q,0),'fond':lambda q:np.linalg.norm(K.sym(q)-(K.O-K.NO*.33),axis=-1)-.235,'machoire':machoire,'langue':K.langue,'boisD':lambda q:ramure(q,1),'boisG':lambda q:ramure(q,-1),'oreD':lambda q:oreille(q),'oreG':lambda q:oreille(q*V(-1,1,1))}[f[0]](P)
def machoire(P):f=P.reshape(-1,3).astype(F);m=K.machoire(P);return (uni(.03,m.ravel(),sinew(f))-.013*peau_(f)).reshape(m.shape)
def sinew(f): # le muscle de la joue, en lambeaux : il part de la mâchoire et file sous la pommette
    q=np.stack([np.abs(f[:,0]),f[:,1],f[:,2]],1);m=None
    for a,b,r in(((.290,-.42,-.56),(.330,-.02,-.60),.024),((.285,-.44,-.66),(.345,-.04,-.68),.020),((.270,-.45,-.76),(.345,-.06,-.76),.014),((.297,-.38,-.48),(.315,.02,-.50),.030)):k=cap(q,V(*a),V(*b),r*1.25,r*.7);m=k if m is None else uni(.03,m,k)
    return m-.008*bruit(f*V(20,5,20),312)
def par(p,f,P):return np.concatenate(p.map(_b,[(f,x) for x in np.array_split(P.astype(F),16)],chunksize=1))
def maigrir(v,t,c):
    m=bpy.data.meshes.new('m');m.from_pydata(v.tolist(),[],t.tolist());o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,c/len(t));e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();r=np.array([x.co for x in e.vertices]),np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o);return r
def gros(v,t): # rien que le plus gros morceau
    from scipy.sparse import coo_matrix;from scipy.sparse.csgraph import connected_components as cc
    _,l=cc(coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),(len(v),)*2));t=t[l[t[:,0]]==np.argmax(np.bincount(l))];u,i=np.unique(t,return_inverse=True);return v[u],i.reshape(-1,3)
def grad(p,f,v,e):d=par(p,f,v);return d,nor(np.stack([par(p,f,v+V(*(np.eye(3)[i]*e)))-d for i in range(3)],1))
# ---- le dépliage et l'image
def deplier(A,marge):
    d=0;vv,ff=[],[]
    for i,a in enumerate(A):vv.append(a['v']+V(0,0,8*i));ff.append(a['t']+d);d+=len(a['v'])
    vv,ff=np.concatenate(vv),np.concatenate(ff);me=bpy.data.meshes.new('a');me.from_pydata(vv.tolist(),[],ff.tolist());b=bpy.data.objects.new('a',me);bpy.context.scene.collection.objects.link(b);bpy.ops.object.select_all(action='DESELECT');bpy.context.view_layer.objects.active=b;b.select_set(True);me.uv_layers.new(name='UVMap')
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=marge,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT');u=np.empty(len(me.loops)*2,F);me.uv_layers[0].data.foreach_get('uv',u);bpy.data.objects.remove(b);u=u.reshape(-1,3,2);return (u-u.min((0,1)))/(u.max((0,1))-u.min((0,1))).max()*.994+.003
def etaler(uv,T):
    face=np.full((T,T),-1,'i4');B=np.zeros((T,T,3),F);q=uv*T-.5
    for i,(a,b,c) in enumerate(q):
        x0,y0=np.floor(np.minimum(np.minimum(a,b),c)-1).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(a,b),c)+1).astype(int);x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,T-1),min(y1,T-1);D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(D)<1e-9 or x1<x0 or y1<y0:continue
        X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));l1=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D;l2=((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/D;l0=1-l1-l2;e=1.5/math.sqrt(abs(D));mi=np.minimum(np.minimum(l0,l1),l2);S=face[y0:y1+1,x0:x1+1];ok=(mi>-e)&((mi>=0)|(S<0));S[ok]=i;B[y0:y1+1,x0:x1+1][ok]=np.stack([l0,l1,l2],-1)[ok]
    return face,B
mel=lambda c,d,t:c*(1-np.asarray(t)[:,None])+np.asarray(d,F)*np.asarray(t)[:,None]
# couleurs en lumière réelle ; un skin change ces teintes et la pousse des bois
PEAUX={'cerf':dict(),
 'cerf_cendre':dict(cuir=(.040,.042,.050),bout=(.13,.13,.15),os=(.20,.185,.18),griffe=(.16,.15,.15),etoffe=(.06,.08,.12),braise=(.95,.30,.05),bois='casse'),
 'cerf_vert':dict(cuir=(.030,.028,.018),bout=(.11,.10,.05),os=(.42,.37,.22),griffe=(.40,.35,.22),etoffe=(.03,.17,.045),mousse=(.075,.125,.025),bois='trapu'),
 'cerf_blanc':dict(cuir=(.50,.48,.50),bout=(.78,.76,.78),os=(.80,.76,.70),griffe=(.10,.07,.12),etoffe=(.14,.03,.30),bois='large'),
 'cerf_noel':dict(cuir=(.060,.032,.016),bout=(.20,.11,.05),os=(.60,.36,.08),griffe=(.60,.38,.10),etoffe=(.34,.012,.02),bois='droit'),
 'cerf_hante':dict(cuir=(.050,.066,.050),bout=(.16,.20,.14),os=(.34,.40,.28),griffe=(.30,.36,.25),etoffe=(.13,.075,.04),mousse=(.10,.15,.07),bois='tombe'),
 'cerf_demon':dict(cuir=(.016,.010,.010),bout=(.06,.03,.025),os=(.045,.030,.028),griffe=(.05,.03,.03),etoffe=(.36,.06,.006),braise=(1.,.20,.02),lave=1,bois='flamme')}
BASE=dict(cuir=(.016,.015,.015),bout=(.074,.066,.060),os=(.70,.685,.640),griffe=(.62,.585,.50),etoffe=(.050,.030,.028),bois='mort')
lue=lambda P,e,g:np.abs(bruit(P*e+bruit(P*e*2.1,g+1)[:,None]*.4,g))
def feu(c,p,S,g,l=.05,e=5):f=ss(l,0,lue(p,e,g))*ss(-.05,.4,bruit(p*1.6,g+3));return mel(c,np.array(S['braise']),f),f
def h_corps(q):return .0042*bruit(q*V(24,4.5,24),201)+.0026*bruit(q*V(60,9,60),202)-.0055*ss(.10,0,np.abs(bruit(q*V(11,2.4,11)+.5*bruit(q*4,205)[:,None],203)))+.0012*bruit(q*80,204)
def peindre_corps(p,o1,o2,gr,n,S): # une écorce noire ; la main pâlit vers les griffes
    y=p[:,1];b1,b2=bruit(p*2.2,211),bruit(p*7,212);f=bruit(p*V(24,4.5,24),201)+.6*bruit(p*V(60,9,60),202);cr=ss(.10,0,np.abs(bruit(p*V(11,2.4,11)+.5*bruit(p*4,205)[:,None],203)))
    c=np.tile(np.array(S['cuir'],F),(len(p),1));bout=np.array(S['bout']);c=mel(c,bout,np.clip(.20+.30*f+.18*b1,0,.8)*(1-.8*cr));c=c*np.clip(1-.75*o2,.2,1)[:,None]*np.clip(1-.6*np.maximum(o1,0),.2,1)[:,None];c=mel(c,bout*1.5,.45*ss(.05,.5,-o1))
    ma=n=='main'
    if ma:
        lo=C.POIGNET[1]-y;c=mel(c,np.array(S['griffe'])*.13*(1+.3*b2)[:,None],.45*ss(.5,1.2,lo));g=ss(.012,.0,gr);t=ss(1.05,1.60,lo+.10*b2);o=(np.array(S['griffe'])*(1+.16*bruit(p*V(50,8,50),213)+.1*b2)[:,None])*(.20+.80*t)[:,None];c=mel(c,o,g)
    if n=='pied':k=ss(HA[1]-3.30,HA[1]-3.48,y);c=mel(c,np.array(S['griffe'])*.10*(1+.4*bruit(p*V(40,8,40),214))[:,None],k)
    ro=.86-.12*ss(0,.6,f)-(.36*ss(.012,0,gr) if ma else 0)
    if S.get('lave'):c,_=feu(c,p,S,240,.030,3.2)
    if 'mousse' in S:c=mel(c,np.array(S['mousse'])*(1+.4*b2)[:,None],.6*ss(.15,.5,bruit(p*3,231)))
    return c,ro
def h_os(q):return .0022*bruit(q*26,23)+.0014*bruit(q*64,24)-.0085*ss(.028,0,np.abs(bruit(q*V(4,4,2.2)+bruit(q*9,31)[:,None]*.35,21)))*ss(.05,.40,bruit(q*2.3,35))-.004*ss(.05,0,np.abs(bruit(q*V(9,9,5)+bruit(q*17,32)[:,None]*.3,22)))*ss(.0,.35,bruit(q*3.1,36))
def h_bois(q):return .0050*bruit(q*V(26,6,26),41)+.003*bruit(q*V(60,14,60),42)-.007*ss(.08,0,np.abs(bruit(q*V(10,2.5,10),43)))
def peindre_tete(q,quoi,o1,o2,S):
    N=len(q);b1,b2,b3=bruit(q*3.1,4),bruit(q*11,5),bruit(q*40,3);os=np.array(S['os'])
    if quoi in('crane','machoire'):
        fe=ss(.020,0,np.abs(bruit(q*V(4,4,2.2)+bruit(q*9,31)[:,None]*.35,21)))*ss(.05,.40,bruit(q*2.3,35));c=os*(1+.09*b2+.06*b3)[:,None];c=mel(c,os*V(.50,.46,.40),.42*ss(.05,.75,b1+.35*b2));c=mel(c,(.045,.034,.028),.90*ss(.08,.72,o2));c=mel(c,(.05,.035,.03),.6*ss(.1,.6,o1));c=mel(c,(.035,.028,.024),.72*fe)
        pe=peau_(q);pe=np.maximum(pe,ss(.02,.0,sinew(q.astype(F)))) if quoi=='machoire' else pe;fb=bruit(q*V(30,9,24),313);cu=np.array(S['cuir']);ch=cu*1.6+V(.042,.020,.016)*(S['bois']!='flamme');c=mel(c,ch*(1+.5*fb+.3*b2)[:,None]*(1-.6*np.clip(o2,0,1))[:,None],.93*pe);c=mel(c,(.085,.034,.026),.5*ss(.0,.35,pe)*ss(.9,.5,pe));c=mel(c,cu,.85*ss(-.42,-.10,q[:,2]+.16*b1+.06*b2)) # la peau séchée s'arrête en lambeaux sur le museau
        c=mel(c,(.10,.05,.035),.5*ss(-1.2,-1.8,q[:,2])*ss(-.05,.5,b1)) # la gueule, brunie
        x=np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1)-K.O;d=x@K.NO;r=np.sqrt(np.maximum((x*x).sum(1)-d*d,0));c=mel(c,(.002,.002,.002),(ss(.225,.165,r)*ss(.10,-.01,d) if quoi=='crane' else 0*d));ro=.70-.1*b1
        if 'mousse' in S:c=mel(c,np.array(S['mousse'])*(1+.4*b2)[:,None],.75*ss(.10,.5,b1+.3*b2)*ss(-.2,.3,q[:,1]))
        if 'braise' in S:c,_=feu(c,q,S,250,.045,4.2)
        return c,ro
    if quoi=='dents':
        t=ss(.0,.16,np.minimum(np.abs(q[:,1]+.20),np.abs(q[:,1]+.45)));c=mel(np.tile(V(.13,.08,.045),(N,1)),np.clip(os*V(1.05,1.0,.86),0,.8) if os[0]>.1 else V(.35,.28,.2),t)*(1+.12*bruit(q*V(70,10,70),41))[:,None];return c,np.full(N,.34)
    if quoi=='langue':return np.tile(V(.040,.016,.018),(N,1))*(1+.3*bruit(q*30,51))[:,None],np.full(N,.40)
    if quoi=='fond':return np.full((N,3),.001),np.full(N,.98)
    if quoi=='ore':return np.tile(np.array(S['cuir'])*1.3,(N,1))*(1+.5*b2)[:,None],np.full(N,.9)
    f=bruit(q*V(26,6,26),41);haut=ss(.55,1.5,q[:,1]);c=os*V(.36,.31,.26)*(1+.45*f+.25*b1)[:,None];c=mel(c,os*V(.95,.93,.90),np.clip(.60*haut+.30*ss(.1,.6,b1),0,.9)*(1-.6*ss(.10,0,np.abs(bruit(q*V(10,2.5,10),43)))));c=mel(c,(.030,.024,.020),.75*ss(.05,.7,o2)+.25*ss(.65,.45,q[:,1])) # mi-os, mi-bois mort
    if 'mousse' in S:c=mel(c,np.array(S['mousse'])*(1+.4*b2)[:,None],.7*ss(.1,.5,b1+.3*b2))
    if 'braise' in S:c,_=feu(c,q,S,250,.045,4.2)
    return c,.84-.08*f
def meche(p,n,dr,l,w,u0,lu,courbe=.30,k=4):
    n,dr=nor(V(*n)),nor(V(*dr));cs=nor(np.cross(n,dr)+1e-6);v,nn,u=[],[],[];ph=rg.uniform(0,6);am=rg.uniform(.02,.09)*l
    for i in range(k):
        s=i/(k-1);e=max((1-s**1.3)*(.7+.6*math.sin(math.pi*min(1,s*1.4))*.5),.05);c=p+dr*l*s+V(0,-1,0)*l*courbe*s*s+n*l*.10*math.sin(s*2.6)+cs*am*math.sin(ph+s*5);h=nor(n+dr*s*.5)
        for q,(a,b) in enumerate(((-1,0),(0,.8),(1,0))):v.append(c+cs*a*w*.5*e+h*b*w*.5*e);nn.append(nor(n*1.6+h*.5+cs*a*.25));u.append((u0+lu*q*.5,.985-s*.97))
    v,nn,u=map(np.array,(v,nn,u));t=[]
    for i in range(k-1):
        for x,y in((0,1),(1,2),(2,0)):a=i*3;t+=[(a+x,a+3+x,a+3+y),(a+x,a+3+y,a+y)]
    t=np.array(t);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);c=v.reshape(-1,3,3).mean(1).repeat(3,0)
    if (g*(v[t].mean(1)-c[t].mean(1))).sum()<0:t=t[:,::-1]
    return v,t,nn[t],u[t]
def semer(v,L,n,nb,poids,ecart): # par touffes, avec des plages nues entre elles
    nb=int(nb*.62);poids=poids*ss(-.25,.35,bruit((v[L].mean(1)*2.4).astype(F),300))+1e-9;a=np.linalg.norm(np.cross(v[L[:,1]]-v[L[:,0]],v[L[:,2]]-v[L[:,0]]),axis=1)*poids;pris=[]
    for i in rg.choice(len(L),nb*25,p=a/a.sum()):
        b=rg.dirichlet((1,1,1));p=b@v[L[i]]
        if all(np.linalg.norm(p-q[0])>ecart for q in pris):pris.append((p,nor(b@n[L[i]])))
        if len(pris)>=nb:break
    return pris
def joindre(L):
    d=0;a,b,c,e=[],[],[],[]
    for v,t,n,u in L:a.append(v);b.append(np.asarray(t)+d);c.append(n);e.append(u);d+=len(v)
    return [np.concatenate(x) for x in(a,b,c,e)]
def fabriquer(p,S):
    global GENRE;A=FO.setdefault('corps',[])
    NOMS=dict(bras='UpperArm',avant='LowerArm',main='Hand',cuisse='UpperLeg',tibia='LowerLeg',pied='Foot');TRI=dict(bras=1100,avant=1000,main=2500,cuisse=1300,tibia=1000,pied=2000)
    if not A:
        for n,s,nom,c,pas in [('haut',1,'UpperTorso',5200,.016),('bas',1,'LowerTorso',1100,.016),('cou',1,'Cou',1500,.014)]+[(n,s,('Right' if s>0 else 'Left')+NOMS[n],TRI[n],.0115 if n=='main' else .0135) for n in TRI for s in(1,-1)]:
            b=OS['tronc' if n in('haut','bas') else n];lo,hi=V(*b[1])-.05,V(*b[2])+.05
            if n=='haut':lo[1]=.45
            if n=='bas':hi[1]=.95
            if s<0:lo,hi=V(-hi[0],lo[1],lo[2]),V(-lo[0],hi[1],hi[2])
            v,t=maigrir(*gros(*tirer(('piece',n,s),lo,hi,pas,p)),c);d,nn=grad(p,('corps',),v,.012);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
            if (g*nn[t[:,0]]).sum()<0:t=t[:,::-1]
            A.append(dict(nom=nom,v=v,t=t,n=nn,q=(n,s)))
        dit('corps',sum(len(a['t']) for a in A))
        FO['uv']=uv=deplier(A,.0025);FO['et']=etaler(uv,T_CORPS);FO['pt']=[];f,B=FO['et'];i0=0
        for a in A:
            nt=len(a['t']);m=(f>=i0)&(f<i0+nt);fi=f[m]-i0;w=B[m][:,:,None];x=(a['v'][a['t']][fi]*w).sum(1);nl=nor((a['n'][a['t']][fi]*w).sum(1));d,n2=grad(p,('corps',),x,.007);x=x-nl*np.clip(d,-.02,.02)[:,None];n2[(n2*nl).sum(1)<.25]=nl[(n2*nl).sum(1)<.25]
            f0=np.minimum(par(p,('corps',),x),0);o1=1-(par(p,('corps',),x+n2*.015)-f0)/.015;o2=1-(par(p,('corps',),x+n2*.09)-f0)/.09;gr=par(p,('main',a['q'][1]),x) if a['q'][0]=='main' else np.ones(len(x));e=.003;H=np.stack([h_corps(x+V(*q)*e)-h_corps(x-V(*q)*e) for q in np.eye(3)],1)/(2*e)*(np.where(gr<.01,.25,1)[:,None]);n3=nor(n2-(H-(H*n2).sum(1)[:,None]*n2))
            a['u']=uv[i0:i0+nt];FO['pt'].append((m,fi,x,nl,n3,np.clip(o1*2,-1,1),np.clip(o2*1.3,-1,1),gr));i0+=nt
        dit('corps lu')
    im=np.full((T_CORPS,)*2+(3,),.03,F);ru=np.full((T_CORPS,)*2,.85,F);rel=np.zeros((T_CORPS,)*2+(3,),F)+V(.5,.5,1)
    for a,(m,fi,x,nl,n3,o1,o2,gr) in zip(A,FO['pt']):c,r=peindre_corps(x*V(a['q'][1],1,1) if a['q'][0]=='main' else x,o1,o2,gr,a['q'][0],S);im[m]=np.clip(c,0,1)**(1/2.2);ru[m]=np.clip(r,.1,1);rel[m]=tangente(a,fi,nl,n3)
    TE={'corps':(boucher(im,FO['et'][0]),boucher(rel,FO['et'][0]),boucher(ru,FO['et'][0]))}
    # la tête
    GENRE=S['bois'];_p=Pool(4);A2=[];AB=((-.64,-.44,-2.1),(.64,.68,.18))
    for nom,f,lo,hi,pas,c,quoi in(('Head','crane',*AB,.0135,5600,'crane'),('Head','dentsH',(-.28,-.80,-2.08),(.28,-.06,-.70),.0085,1900,'dents'),('Head','fond',(-.62,-.2,-1.0),(.62,.50,-.2),.022,240,'fond'),('Head','boisD',(.0,.30,-1.3),(2.0,2.25,.4),.0155,3300,'bois'),('Head','boisG',(-2.0,.30,-1.3),(.0,2.25,.4),.0155,3300,'bois'),
      ('Machoire','machoire',(-.42,-.62,-2.05),(.42,.12,-.22),.0125,2500,'machoire'),('Machoire','dentsB',(-.32,-.58,-2.04),(.32,.12,-.70),.0085,1600,'dents'),('Machoire','langue',(-.12,-.52,-1.7),(.12,-.28,-.5),.014,360,'langue'),('OreilleD','oreD',(-.15,-.50,-.3),(.90,.30,.80),.0105,420,'ore'),('OreilleG','oreG',(-.90,-.50,-.3),(.15,.30,.80),.0105,420,'ore')):
        v,t=tirer((f,),lo,hi,pas,_p);v,t=maigrir(*(gros(v,t) if quoi in('crane','machoire','bois') else (v,t)),c);d,nn=grad(_p,(f,),v,.010);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
        if (g*nn[t[:,0]]).sum()<0:t=t[:,::-1]
        A2.append(dict(nom=nom,v=v,t=t,n=nn,f=(f,),quoi=quoi,e=.62 if quoi in('ore','fond','langue') else .85 if quoi=='bois' else 1))
    uv=deplier(A2,.002);f,B=etaler(uv,T_TETE);im=np.full((T_TETE,)*2+(3,),.05,F);ru=np.full((T_TETE,)*2,.8,F);rel=np.zeros((T_TETE,)*2+(3,),F)+V(.5,.5,1);i0=0
    for a in A2:
        nt=len(a['t']);m=(f>=i0)&(f<i0+nt);fi=f[m]-i0;w=B[m][:,:,None];x=(a['v'][a['t']][fi]*w).sum(1);nl=nor((a['n'][a['t']][fi]*w).sum(1));d,n2=grad(_p,a['f'],x,.007);x=x-nl*np.clip(d,-.02,.02)[:,None];k=(n2*nl).sum(1)<.25;n2[k]=nl[k]
        o1=1-par(_p,a['f'],x+n2*.018)/.018;o2=1-par(_p,a['f'],x+n2*.10)/.10;h={'bois':h_bois}.get(a['quoi'],h_os)
        if a['quoi'] in('crane','machoire','bois'):e=.003;H=np.stack([h(x+V(*q)*e)-h(x-V(*q)*e) for q in np.eye(3)],1)/(2*e);n2=nor(n2-(H-(H*n2).sum(1)[:,None]*n2))
        c,r=peindre_tete(x,a['quoi'],np.clip(o1*2,-1,1),np.clip(o2*1.3,-1,1),S);a['u']=uv[i0:i0+nt];im[m]=np.clip(c,0,1)**(1/2.2);ru[m]=np.clip(r,.1,1);rel[m]=tangente(a,fi,nl,n2);i0+=nt
    TE['tete']=(boucher(im,f),boucher(rel,f),boucher(ru,f));_p.close();dit('tete',sum(len(a['t']) for a in A2))
    R={a['nom']:('corps',[(a['v'],a['t'],a['n'][a['t']],a['u'])]) for a in A}
    base=lambda n:OR*V(1 if n[-1]=='D' else -1,1,1)
    for a in A2:
        o=base(a['nom']) if 'Oreille' in a['nom'] else V(0,0,0);R.setdefault(a['nom'],('tete',[]))[1].append((poser(a['v']+o),a['t'],nor(poser(a['n'])-poser(0*a['n']))[a['t']],a['u']))
    # l'image des filaments : suie en bas, brun d'herbe morte au bout ; à droite, l'étoffe
    M=512;Y,X=np.mgrid[0:M,0:M]/M;p_=np.stack([X.ravel(),Y.ravel()*0,Y.ravel()],1);g=lambda a,b,s:bruit(p_*V(a,1,b),s).reshape(M,M);fi=.5*g(170,6,70)+.4*g(70,4,71);s=Y[...,None]
    poil=(np.array(S['cuir'])*.85*(1-s**1.7)+np.array(S['bout'])*1.25*s**1.7)*np.clip(1+.7*fi+.35*(np.floor(X*11)%3-1),.2,2.2)[...,None]
    if S.get('lave'):poil=poil+np.array(S['braise'])*(.55*s**6)
    ca=(np.sin(X*2*np.pi*16)>0)*1.;cb=(np.sin(Y*2*np.pi*16)>0)*1.;dr=np.array(S['etoffe'])*(.18+.45*ca[...,None]+.37*cb[...,None])*(1+.4*g(40,40,74))[...,None]*(1-.6*s)
    im=np.where(X[...,None]>.80,dr,poil)[::-1];TE['cou']=(np.clip(im,0,1)**(1/2.2),nor(np.stack([-np.gradient(fi,axis=1)*.6,np.gradient(fi,axis=0)*.6,np.ones_like(X)],-1))[::-1]*.5+.5,np.full((M,M),1.))
    global rg;rg=np.random.default_rng(12);D={a['nom']:a for a in A};PO={}
    def touffes(nom,vers,nb,poids,ec,dirf,l,w,courbe=.3,etoffe=False):
        a=D[nom];c=a['v'][a['t']].mean(1)
        for x,n in semer(a['v'],a['t'],a['n'],nb,np.maximum(poids(c),0)+1e-9,ec):u0=.83 if etoffe else rg.uniform(.02,.72);PO.setdefault(vers,[]).append(meche(x-n*.02,n,V(*dirf(x))+n*.16+.42*V(*[bruit(x[None].astype(F)*2.1,301+i)[0] for i in range(3)])+rg.normal(0,.09,3),rg.uniform(*l)*(1+.35*(rg.random()<.10)),rg.uniform(*w),u0,.12 if etoffe else .05,courbe))
    dos=lambda c:ss(-.25,.25,c[:,2]);ax=lambda c:np.abs(c[:,0])
    touffes('UpperTorso','Criniere',250,lambda c:ss(1.7,2.35,c[:,1])*(.25+dos(c)+.9*ss(.35,.75,ax(c))),.045,lambda x:(x[0]*.5,-.75,.55),(.30,.72),(.030,.070),.45)
    touffes('UpperTorso','Criniere',70,lambda c:ss(.6,1.2,c[:,1])*dos(c)*ss(.3,.05,ax(c)),.05,lambda x:(0,-.8,.6),(.18,.44),(.025,.055),.4)
    touffes('UpperTorso','Criniere',26,lambda c:ss(2.0,2.3,c[:,1])*ss(.2,.5,ax(c)),.09,lambda x:(x[0]*.2,-1,-.1),(.35,1.0),(.07,.16),.15,True) # ce qui reste de la chemise
    touffes('LowerTorso','LowerTorso',58,lambda c:ss(.75,.55,c[:,1])*ss(.02,.12,c[:,1]),.05,lambda x:(x[0]*.3,-1,.12*np.sign(x[2])),(.28,.72),(.035,.080),.25);touffes('LowerTorso','LowerTorso',12,lambda c:ss(.7,.5,c[:,1])*ss(.15,.25,c[:,1]),.10,lambda x:(x[0]*.2,-1,0),(.35,.85),(.08,.15),.1,True)
    touffes('Cou','Cou',150,lambda c:ss(-1.42,-1.2,c[:,2])*(.35+ss(-.05,.2,c[:,1]-(2.72+.36*ss(-.4,-1.2,c[:,2])))),.04,lambda x:(x[0]*.6,-.35,.9),(.26,.60),(.026,.060),.55);touffes('Cou','Cou',46,lambda c:ss(2.95,2.7,c[:,1])*ss(-.5,-.8,c[:,2]),.05,lambda x:(0,-1,.1),(.22,.55),(.022,.05),.3)
    for s in('Left','Right'):
        k=1 if s=='Right' else -1;ep=lambda c,h,b:ss(b,h,c[:,1])
        touffes(s+'UpperArm',s+'UpperArm',44,lambda c:ep(c,2.35,1.4)+.8*ss(1.05,.75,c[:,1])*ss(-.25,-.05,c[:,2]),.05,lambda x:(k*.35,-.85,.35),(.24,.60),(.026,.060),.35);touffes(s+'LowerArm',s+'LowerArm',38,lambda c:ss(-.5,.7,c[:,1])*ss(-.35,-.10,c[:,2]),.05,lambda x:(k*.2,-.7,.65),(.20,.52),(.022,.052),.45)
        touffes(s+'UpperLeg',s+'UpperLeg',46,lambda c:ss(-1.2,-.7,c[:,1])*(.4+ss(-.1,.2,c[:,2])),.055,lambda x:(k*.15,-1,.25),(.24,.52),(.028,.066),.25);touffes(s+'LowerLeg',s+'LowerLeg',26,lambda c:ss(-1.95,-1.4,c[:,1])*ss(-.3,.1,c[:,2]),.05,lambda x:(k*.1,-.75,.6),(.18,.42),(.022,.05),.35);touffes(s+'Foot',s+'Foot',24,lambda c:ss(-2.95,-3.05,c[:,1])*ss(-3.36,-3.2,c[:,1]),.045,lambda x:(k*.1,-1,-.1),(.14,.30),(.024,.05),.1)
    for nom,L in PO.items():
        if nom in R:R[nom][1][0]=(*R[nom][1][0],'corps');R[nom]=(R[nom][0],R[nom][1]+[(*q,'cou') for q in L])
        else:R[nom]=('cou',[(*q,'cou') for q in L])
    return R,TE
def tangente(a,fi,nl,n2):
    Q=a['v'][a['t']];U=a['u'] if 'u' in a else None;e1,e2=Q[:,1]-Q[:,0],Q[:,2]-Q[:,0];u1,u2=U[:,1]-U[:,0],U[:,2]-U[:,0];D=u1[:,0]*u2[:,1]-u2[:,0]*u1[:,1];D=np.where(abs(D)<1e-12,1e-12,D);Tg=(e1*u2[:,1:2]-e2*u1[:,1:2])/D[:,None];Bt=(e2*u1[:,0:1]-e1*u2[:,0:1])/D[:,None];T=Tg[fi];T=nor(T-(T*nl).sum(1)[:,None]*nl);B=np.cross(nl,T);B*=np.sign((B*Bt[fi]).sum(1))[:,None];return np.stack([(n2*T).sum(1),(n2*B).sum(1),(n2*nl).sum(1)],1)*.5+.5
def boucher(im,f):
    from scipy.ndimage import distance_transform_edt as edt
    if 'ii' not in FO or FO['ii'][0] is not f:FO['ii']=(f,tuple(edt(f<0,return_distances=False,return_indices=True)))
    return im[FO['ii'][1]]
def ecrire(nom,R,TE):
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
    def tx(n,a,lin=False):h,w=a.shape[:2];i=bpy.data.images.new(n,w,h);i.colorspace_settings.name='Non-Color' if lin else 'sRGB';i.pixels.foreach_set(np.concatenate([np.clip(a,0,1),np.ones((h,w,1))],2).astype(F).ravel());i.pack();return i
    M={}
    for k,(a,r,u) in TE.items():
        m=M[k]=bpy.data.materials.new('Cerf_%s_%s'%(k,nom));m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];q=lambda i:(lambda n:(setattr(n,'image',i),n.outputs[0])[1])(t.nodes.new('ShaderNodeTexImage'));t.links.new(q(tx('cerf_'+k,a)),b.inputs['Base Color']);n=t.nodes.new('ShaderNodeNormalMap');t.links.new(q(tx('cerf_%s_r'%k,r,1)),n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal']);s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(q(tx('cerf_%s_m'%k,np.stack([0*u,u,0*u],-1),1)),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness'])
    h=.02;q=np.array([(a,b,d) for a in(-h,h) for b in(-h,h) for d in(-h,h)]);t=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]);g=nor(np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]));t=np.where(((g*q[t].mean(1)).sum(1)>0)[:,None],t,t[:,::-1]);g=np.repeat(nor(q[t].mean(1))[:,None],3,1);R=dict(R)
    for n,o in(('RepOeilD',YEUX[0]),('RepOeilG',YEUX[1]),('RepO',V(0,0,0)),('RepX',V(1,0,0)),('RepY',V(0,1,0))):R[n]=('corps',[(q+o,t,g,np.zeros((12,3,2))+.5)])
    J=dict(pieces=[],ray=.014,coul=[.6,.12,.05])
    return R,M,J
YEUX=[poser((K.O-K.NO*.075)*V(s,1,1)+V(0,-.01,0)) for s in(1,-1)]
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for nom in sys.argv[2:] or list(PEAUX):
        S={**BASE,**PEAUX[nom]}
        with Pool(4) as p:R,TE=fabriquer(p,S)
        R,M,J=ecrire(nom,R,TE);tot=0
        for n,(at,G) in R.items():
            G=[(*g,at)[:5] for g in G];mats=sorted({g[4] for g in G});v,t,nn,u=joindre([g[:4] for g in G]);uu,i=np.unique(t,return_inverse=True);v=v[uu];t=i.reshape(-1,3)
            e=bpy.data.meshes.new(n);e.from_pydata(ble(v).tolist(),[],t.tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(u,F).ravel());e.polygons.foreach_set('use_smooth',[True]*len(t));e.normals_split_custom_set(ble(np.asarray(nn).reshape(-1,3)).tolist())
            for k in mats:e.materials.append(M[k])
            e.polygons.foreach_set('material_index',np.concatenate([np.full(len(g[1]),mats.index(g[4])) for g in G]).astype('i4'));e.validate();o=bpy.data.objects.new(n,e);bpy.context.scene.collection.objects.link(o);a,b=v.min(0),v.max(0);J['pieces'].append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)));tot+=len(t)
        f='%s/%s.glb'%(OUT,nom);bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False);J['pieces'].sort(key=lambda r:r['n']);J['yeux']=[y.tolist() for y in YEUX];json.dump(J,open('%s/%s.json'%(OUT,nom),'w'));print('retournés',endroit.retourner(f));dit(nom,'triangles',tot,os.path.getsize(f)//1024,'Ko')
    Tt=lambda p:'V(%s)'%', '.join('%g'%round(float(x),3) for x in p);mem=lambda s:', '.join(Tt(q*V(s,1,1)) for q in(C.EPAULE,C.COUDE,C.POIGNET,HA,GE,JA));print('STATURE cerf = { Waist = %s, Neck = %s, Left = { %s }, Right = { %s },\n\t\tyeux = { %s, %s }, rayon = 0.014, couleur = rgb(150, 40, 20), machoire = %s, oreille = %s },'%(Tt(V(0,.80,.10)),Tt(NU),mem(-1),mem(1),Tt(YEUX[0]),Tt(YEUX[1]),Tt(poser(K.GOND*V(0,1,1))),Tt(poser(OR))))
