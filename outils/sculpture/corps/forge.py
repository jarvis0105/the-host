# Forge : un corps est décrit par des volumes (distances signées) qui se fondent, puis maillé, allégé, déplié et peint point par point.
# Repère : x+ = la droite du personnage, y+ = haut, z- = devant. Le sol est à -3,64.
import numpy as np
from scipy.ndimage import map_coordinates,gaussian_filter,distance_transform_edt
SOL=-3.64
V3=lambda *a:np.array(a,'f4')
_r=np.random.default_rng(7)
def _vol(n,s):
    a=gaussian_filter(_r.standard_normal((n,n,n)),s,mode='wrap').astype('f4');return a/a.std()
_N=_vol(64,1.0)
from scipy.ndimage import spline_filter
_NC=spline_filter(_N,mode='grid-wrap').astype('f4')  # lissé : sans lui, les grandes nuances se voient en carreaux
def bruit(P,f=1.,o=1,g=(1,1,1),dec=0.):
    """bruit lisse, écart type 1 ; g étire les axes ; o octaves"""
    s=0;a=1.;t=0
    for i in range(o):
        q=(np.asarray(P,'f4')*np.array(g,'f4')*f*2**i*4+dec*13.7+i*21.3);s=s+a*(map_coordinates(_NC,q.T%64,order=3,mode='grid-wrap',prefilter=False) if f*2**i<=2.6 else map_coordinates(_N,q.T%64,order=1,mode='grid-wrap'));t+=a*a;a*=.55
    return s/np.sqrt(t)
def crete(P,f,g=(1,1,1),dec=0):return 1-np.minimum(abs(bruit(P,f,1,g,dec))*1.3,1)
lisse=lambda x,a,b:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
melange=lambda a,b,t:a*(1-t[...,None])+b*t[...,None]
def smin(a,b,k):
    if k<=0:return np.minimum(a,b)
    h=np.maximum(k-abs(a-b),0)/k;return np.minimum(a,b)-h*h*k*.25
def smax(a,b,k):return -smin(-a,-b,k)
# --- volumes : chacun rend une fonction P -> distance
def cap(a,b,r1,r2=None):
    a,b=V3(*a),V3(*b);r2=r1 if r2 is None else r2;ab=b-a;l=ab@ab
    def f(P):
        t=np.clip(((P-a)@ab)/l,0,1);return np.linalg.norm(P-a-t[:,None]*ab,axis=1)-(r1+(r2-r1)*t)
    f.b=(np.minimum(a,b)-max(r1,r2),np.maximum(a,b)+max(r1,r2));return f
def rot(rx=0,ry=0,rz=0):
    x,y,z=np.radians([rx,ry,rz]);c,s=np.cos,np.sin
    return (np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]])@np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]])@np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]])).astype('f4')
def ell(c,r,R=None):
    c,r=V3(*c),V3(*r)
    def f(P):
        q=P-c;q=q@R if R is not None else q;k0=np.linalg.norm(q/r,axis=1);k1=np.linalg.norm(q/(r*r),axis=1);return np.where(k0<1e-4,-r.min(),k0*(k0-1)/np.maximum(k1,1e-6))
    m=r.max() if R is not None else r;f.b=(c-m,c+m);return f
def boite(c,h,r=.02,R=None):
    c,h=V3(*c),V3(*h)
    def f(P):
        q=P-c;q=q@R if R is not None else q;q=abs(q)-(h-r);return np.linalg.norm(np.maximum(q,0),axis=1)+np.minimum(q.max(1),0)-r
    m=np.linalg.norm(h) if R is not None else h;f.b=(c-m,c+m);return f
def chaine(pts,rs):
    """une branche lisse par des points, au rayon donné"""
    p=np.array(pts,'f4');n=len(p);t=np.linspace(0,n-1,(n-1)*5+1)
    from scipy.interpolate import CubicSpline
    q=(CubicSpline(np.arange(n),p)(t) if n>2 else np.stack([np.interp(t,np.arange(n),p[:,i]) for i in range(3)],-1)).astype('f4');r=np.interp(t,np.arange(n),rs);C=[cap(q[i],q[i+1],r[i],r[i+1]) for i in range(len(q)-1)]
    def f(P):
        d=C[0](P)
        for c in C[1:]:d=np.minimum(d,c(P))
        return d
    f.b=(q.min(0)-max(rs),q.max(0)+max(rs));return f
def loft(a,b,tab,front=(0,0,-1),ex=2.,bouts=.05):
    """un membre de a vers b : tab = (part, demi-largeur, demi-profondeur devant, derrière, décalage de côté, décalage vers l'avant)"""
    a,b=V3(*a),V3(*b);ax=b-a;L=float(np.linalg.norm(ax));ax=ax/L;fr=V3(*front);fr=fr-ax*(fr@ax);fr/=np.linalg.norm(fr);co=np.cross(fr,ax);co=co if co@V3(1,0,0)>=0 else -co
    T=np.array([list(t)+[0]*(6-len(t)) if len(t)>3 else [t[0],t[1],t[2],t[2],0,0] for t in tab],float)
    from scipy.interpolate import PchipInterpolator
    I=[PchipInterpolator(T[:,0],T[:,i]) for i in range(1,6)];g=np.linspace(T[0,0],T[-1,0],200);G=[i(g) for i in I]
    def f(P):
        q=P-a;t=(q@ax)/L;u=np.clip(t,T[0,0],T[-1,0]);w,da,db,ox,oz=[np.interp(u,g,x).astype('f4') for x in G];x=q@co-ox;z=q@fr-oz;dz=np.where(z>=0,da,db)
        e=(abs(x/w)**ex+abs(z/dz)**ex)**(1/ex);n=np.sqrt((x/(w*w))**2+(z/(dz*dz))**2)+1e-6;d=np.where(e<.05,-np.minimum(w,dz),(e-1)*e/n if ex==2 else (e-1)*np.minimum(w,dz))
        return smax(d,np.maximum(T[0,0]-t,t-T[-1,0])*L,bouts)
    m=T[:,1:4].max()+abs(T[:,4:]).max();p=np.stack([a+ax*L*T[0,0],a+ax*L*T[-1,0]]);f.b=(p.min(0)-m,p.max(0)+m);f.t=lambda P:((P-a)@ax)/L;return f
def coque(f,e):
    g=lambda P:abs(f(P))-e;g.b=(f.b[0]-e,f.b[1]+e);return g
def coupe(f,*plans,k=.01):
    """garde ce qui est du bon côté : chaque plan est une fonction P -> distance, négative dedans"""
    def g(P):
        d=f(P)
        for p in plans:d=smax(d,p(P),k)
        return d
    g.b=f.b;return g
def main(W,L=1.,r=.052,courbe=(38,48,38),griffe=0.,large=.13,paume=.30,ecart=0.,pouce=1.,sens=-1,fins=(1.,.72)):
    """main droite pendante : doigts vers le bas, repliés vers le corps"""
    W=np.array(W,float);S=[('m',loft(W+[0,.05,0],W+[0,-paume,0],[(0,.055,.075,.075,0,0),(.45,.062,.13,.12,0,0),(1,.055,large+.03,large+.02,0,0)]),.03)];G=[]
    for i,zz in enumerate((-large,-large*.33,large*.33,large)):
        p=W+[0,-paume+.03,zz];lo=L*(.17,.19,.175,.14)[i];a=0;e=ecart*(-1.2,-.4,.4,1.2)[i]
        for j,c in enumerate(courbe):
            a+=np.radians(c);d=np.array([sens*np.sin(a),-np.cos(a),e]);d/=np.linalg.norm(d);l=lo*(1,.72,.6)[j];q=p+d*l;ra=r*np.interp(j,[0,2],fins);S.append(('m',cap(p,q,ra,ra*.88),.025));S.append(('m',ell(p,(ra*1.12,)*3),.02));p=q
        if griffe:a+=.25;d=np.array([sens*np.sin(a),-np.cos(a),e]);G.append(('griffe',cap(p-d*.01,p+d*griffe,ra*.72,.006),.01))
    p=W+[-.02*-sens,-.10,-large*.8];d1=np.array([sens*.45,-.62,-.62]);d2=np.array([sens*.85,-.65,-.05]);q=p+d1*.19*L*pouce;t=q+d2*.19*L*pouce
    S+=[('m',cap(p,q,r*1.2,r*1.05),.05),('m',cap(q,t,r*1.02,r*.8),.02)]
    if griffe:G.append(('griffe',cap(t,t+d2*griffe,r*.7,.006),.01))
    return S,G
class Piece:
    """solides : (matière, volume, fondu) ajoutés dans l'ordre ; ('-', volume, fondu) creuse ; relief(P,m) déplace la surface"""
    def __init__(s,os,solides,cible,pas=.03,relief=None,mats=None,miroir=None,marge=.09,nom=None,warp=None):
        s.gauche=False;s.warp=warp;s.os,s.S,s.cible,s.pas,s.rel,s.mats,s.miroir,s.marge,s.nom=os,solides,cible,pas,relief,mats,miroir,marge,nom or os
    def base(s,P):
        P=s.warp(P) if s.warp else P;d=np.full(len(P),9.,'f4');best=np.full(len(P),9.,'f4');m=np.zeros(len(P),'i2')
        for n,f,k in s.S:  # chaque volume n'est calculé que près de lui : bien plus vite
            q=np.where(((P>f.b[0]-.32)&(P<f.b[1]+.32)).all(1))[0]
            if not len(q):continue
            x=f(P[q]).astype('f4')
            if n=='-':d[q]=smax(d[q],-x,k);continue
            i=x<best[q];best[q[i]]=x[i];m[q[i]]=MATS.setdefault(n,len(MATS));d[q]=smin(d[q],x,k)
        return d,m
    def d(s,P):
        d,m=s.base(P)
        if s.mats is not None:m=s.mats(P,m)
        if s.rel is not None:
            q=abs(d)<.16;r=np.zeros(len(P),'f4')
            if q.any():r[q]=s.rel(P[q],m[q])
            d=d-r
        return d,m
    def maille(s):
        from skimage.measure import marching_cubes
        b=[f.b for n,f,k in s.S if n!='-'];a=np.min([x[0] for x in b],0)-s.marge;z=np.max([x[1] for x in b],0)+s.marge;h=s.pas
        g=[np.arange(a[i],z[i]+h,h,dtype='f4') for i in range(3)];sh=[len(x) for x in g];D=np.empty(sh,'f4');yz=np.stack(np.meshgrid(g[1],g[2],indexing='ij'),-1).reshape(-1,2)
        for i in range(0,sh[0],12):
            X=g[0][i:i+12];P=np.concatenate([np.repeat(X,len(yz))[:,None],np.tile(yz,(len(X),1))],1);D[i:i+12]=s.d(P)[0].reshape(len(X),sh[1],sh[2])
        V,F,_,_=marching_cubes(D,0,spacing=(h,)*3);V=V+a
        # sans les éclats
        from scipy.sparse import coo_matrix;from scipy.sparse.csgraph import connected_components
        n,l=connected_components(coo_matrix((np.ones(len(F)*2),(np.r_[F[:,0],F[:,1]],np.r_[F[:,1],F[:,2]])),shape=(len(V),)*2),False);c=np.bincount(l);ok=c[l]>max(c.max()*.02,40);F=F[ok[F[:,0]]]
        return V.astype('f4'),F  # vers dehors : l'inverse, longtemps, faussait le relief et l'ombre peints (peint.py)
def gauche(p):p.gauche=True;return p  # sculptée à droite, ne sert qu'à gauche (p.miroir)
class Nappe:
    """une étoffe : fn(u,v) -> x,y,z ; bord bas déchiré si la fonction le dit"""
    def __init__(s,os,fn,nu,nv,mat,relief=None,nom=None):s.os,s.fn,s.nu,s.nv,s.mat,s.rel,s.nom=os,fn,nu,nv,mat,relief,nom or os;s.miroir=None
    def maille(s):
        U,W=np.meshgrid(np.linspace(0,1,s.nu+1),np.linspace(0,1,s.nv+1),indexing='ij');V=np.stack(s.fn(U,W),-1).reshape(-1,3);i=np.arange(len(V)).reshape(s.nu+1,s.nv+1);a,b,c,d=i[:-1,:-1],i[:-1,1:],i[1:,1:],i[1:,:-1]
        F=np.concatenate([np.stack([a,b,c],-1).reshape(-1,3),np.stack([a,c,d],-1).reshape(-1,3)]);n=len(V);return np.concatenate([V,V+[0,0,.012]]).astype('f4'),np.concatenate([F,F[:,::-1]+n])
    def d(s,P):
        MATS.setdefault(s.mat,len(MATS));return np.zeros(len(P),'f4'),np.full(len(P),MATS[s.mat],'i2')
GRAIN=1.  # la peau de SCP-096 est plus lisse que les autres
def micro(mat,P,nom=''):
    """le grain de la matière, trop fin pour la maille : une hauteur ajoutée au relief peint (et qui l'assombrit dans ses creux)"""
    tete=nom in TETES;b=bruit;MONDE=P if tete and AXE is not None and COU is not None else None
    if tete and AXE is not None:P=(P-AXE[0])@AXE[1]
    if mat=='peau' and GRAIN<1:return GRAIN*(.0030*b(P,13,2)-.0030*lisse(crete(P,7,(1,.55,1),11),.84,.99))
    if mat=='peau':return .0030*b(P,13,2)-.0045*lisse(crete(P,6,(1,.55,1),11),.80,.98)+.0050*lisse(crete(P,1.5,(1,.7,1),3),.84,.97)+.004*b(P,3.5,2,(1,.35,1),4)
    if mat=='poil':  # un pelage ras : des brins fins couchés le long du museau, puis le long du cou
        if tete:return .0026*b(P,11.,2,(2.6,2.6,.24),2)+.0016*b(P,15,1,(2,2,.5),5) if MONDE is None else (1-COU(MONDE))*(.0026*b(P,11.,2,(2.6,2.6,.24),2))+COU(MONDE)*.0034*b(MONDE,9.,2,(2.6,.28,2.6),2)
        return .0038*b(P,8.,2,(2.6,.30,2.6),2)+.0018*b(P,15,1,(2,.5,2),5)
    if mat=='chemise':return .0022*b(P,15,1)+.0085*b(P,1.5,2,(1.5,.55,1.5),6)-.004*lisse(crete(P,1.1,(1,.5,1),8),.85,.98)
    if mat in('jean','linge','etoffe','cape','noir'):return .0024*np.sin((P[:,0]+P[:,1]*.9+P[:,2])*260)*.6+.0075*b(P,1.8,2,(1,1.7,1),6)+.0016*b(P,14,1)
    if mat in('acier','laiton','lame','fer','boucle'):return .0042*b(P,2.6,2,(1,1,1),3)-.0048*lisse(crete(P,3.2,(1,.18,1),6),.90,.99)-.004*lisse(crete(P,2.4,(.25,1,1),9),.92,.99)-.0045*lisse(b(P,9,1,dec=7),1.3,2.2)
    if mat in('cuir','sangle','botte','ceinture','gant','semelle'):return -.0055*lisse(crete(P,4.5,(1,1,1),5),.72,.97)+.0026*b(P,12,2)
    if mat in('bois','corne'):return .0075*b(P,2.6,2,(2.4,.28,2.4) if not tete else (2,.4,2),4)+.0025*b(P,11,1)
    if mat in('main','truffe'):return .0030*b(P,12,2)-.0040*lisse(crete(P,5,(1,.6,1),11),.78,.98)
    return .0015*b(P,10,1)
MATS={'':0}
TETES=('Head','Mi','Cri','Machoire','OreilleD','PaupiereD','Palais');AXE=COU=None  # AXE : (origine, repère) d'une tête penchée, pour que le poil suive le museau (3e axe)

rv=lambda r,g,b:(np.array([r,g,b],'f4')/255)
def fin(c,o,k=1.):return np.clip(c*(o*k)[:,None],0,1)**.74*1.02
class Dessin:
    """un gros plan de face posé sur le visage : des points du dessin et les mêmes points du modèle"""
    def __init__(s,fich,ox,oy,L):
        import os;from PIL import Image;from scipy.interpolate import RBFInterpolator
        i=np.asarray(Image.open(fich).convert('RGB')).astype('f4')/255;s.i=i;g=i@np.array([.3,.6,.1],'f4');s.h=gaussian_filter(g,2)-gaussian_filter(g,14);s.h/=s.h.std();a=np.array(L,float);uv=(a[:,:2]/2-[ox,oy])*4;s.f=RBFInterpolator(a[:,2:],uv,kernel='thin_plate_spline',smoothing=2e-5)
        g=np.linspace(-1.1,1.1,90);h=np.linspace(1.5,3.1,90);X,Y=np.meshgrid(g,h,indexing='ij');s.t=s.f(np.stack([X.ravel(),Y.ravel()],1)).reshape(90,90,2).astype('f4')
    def ou(s,P):
        a=np.stack([(P[:,0]+1.1)/2.2*89,(P[:,1]-1.5)/1.6*89]);return [map_coordinates(s.t[...,k],a,order=1,mode='nearest') for k in(1,0)]
    def coul(s,P):c=s.ou(P);return np.stack([map_coordinates(s.i[...,k],c,order=1,mode='nearest') for k in range(3)],-1)
    def relief(s,P):return np.clip(map_coordinates(s.h,s.ou(P),order=1,mode='nearest'),-2.2,2.2)
