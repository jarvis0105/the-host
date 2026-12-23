# Sculpture d'un corps d'après des dessins de face et de dos : chaque membre est une peau continue qui suit la silhouette.
import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates as MC, gaussian_filter as G, distance_transform_edt as DT, maximum_filter as MF, binary_erosion, binary_opening, label
from skimage.measure import marching_cubes
SOL=-3.64
class Vue:
    """Un dessin : rgb en ×4, masque et relief en ×2. Toutes les mesures se donnent en ×2."""
    def __init__(s,n,cx,ysol,k,sens,tete=False,ylim=None):
        s.cx,s.ysol,s.k,s.sens=cx,ysol,k,sens
        if tete:
            s.m=np.asarray(Image.open(n+'_r_m.png')).astype('f4')/255;z=np.asarray(Image.open(n+'_r_z.tif')).astype('f4')/65535
            import re;a={'t_cerf':-13,'t_che':-10,'t_cre':-14.6}[n]
            rgb=np.asarray(Image.open(n+'_4.png').convert('RGB').rotate(a,Image.BICUBIC,expand=True)).astype('f4')/255;s.z=z
            q=s.m>.6;b=lambda v,r:G(v*q,r)/(G(q*1.,r)+1e-3);d=(z-b(z,22))*q;s.d=d/(d[q].std()+1e-6)
        else:
            s.m=np.asarray(Image.open(n+'_m.png')).astype('f4')/255;s.d=np.load(n+'_d.npy');rgb=np.asarray(Image.open(n+'_4.png').convert('RGB')).astype('f4')/255
        s.brut=rgb;s.rgb=None
    def pleine(s,garde=None):
        """prolonge les couleurs au-delà du contour, pour que le fond ne bave jamais sur la peau"""
        H,W=s.brut.shape[:2];y,x=np.mgrid[0:H,0:W]
        m=MC(s.m,[y/2,x/2],order=1,mode='nearest')>.75;m=binary_erosion(m,iterations=5)
        i=DT(~m,return_distances=False,return_indices=True);s.rgb=s.brut[i[0],i[1]]
        L=s.rgb@np.array([.3,.6,.1]);s.L=L;s.h=(G(L,1.2)-G(L,9));s.h/=s.h.std()+1e-6
        return s
    def coul(s,x,y):return np.stack([MC(s.rgb[...,c],[np.asarray(y)*2,np.asarray(x)*2],order=1,mode='nearest') for c in range(3)],-1)
    def lit(s,a,x,y,e=1):return MC(a,[np.asarray(y)*e,np.asarray(x)*e],order=1,mode='nearest')
    def X(s,x):return s.sens*(np.asarray(x)-s.cx)/s.k
    def Y(s,y):return SOL+(s.ysol-np.asarray(y))/s.k
    def bords(s,y,c,g=None,d=None,trou=3):
        """de l'axe vers la gauche et la droite, jusqu'au bord du dessin ou à la limite donnée"""
        W=s.m.shape[1];l=MC(s.m,[np.full(W,float(y)),np.arange(W)],order=1,mode='constant')>.5;c=int(round(min(max(c,0),W-1)))
        if not l[c]:
            v=np.where(l)[0]
            if len(v)==0 or abs(v-c).min()>14:return c,c
            c=int(v[abs(v-c).argmin()])
        a=b=c
        while a>0 and (l[a-1] or l[max(0,a-trou)]) and (g is None or a>g):a-=1
        while b<W-1 and (l[b+1] or l[min(W-1,b+trou)]) and (d is None or b<d):b+=1
        return a,b
def pts(l):
    if l is None:return None
    a=np.array(sorted(l),float);return lambda y:np.interp(y,a[:,0],a[:,1])
def lisse(a,s):
    return G(np.pad(a,8,'edge'),s)[8:-8] if s else a
class Corps:
    def __init__(s,dens=200,cote=2048,q=(.68,.72,.5)):s.q=q;s.P=[];s.dens=dens;s.cote=cote
    def ajoute(s,os,V,F,UV,tex,nor,rug=None,nom=''):s.P.append(dict(os=os,V=np.asarray(V,'f8'),F=F,UV=np.asarray(UV,'f8'),tex=tex,nor=nor,nom=nom or os))
    def tube(s,os,geo,y0,y1,c,g=None,d=None,autre=None,prof=((0,1,1,0),(1,1,1,0)),haut=0,bas=0,n=16,m=20,detail=.02,gros=.035,forme=1.,dens=1.,manuel=None,lis=1.2,bout=None,avant=None,teinte=None,etire=.55,nom='',dessus=0):
        """geo : la vue qui donne la forme. autre : (vue, [(y ici, y là-bas)…], c, g, d) pour l'autre face. prof : (part de hauteur, épaisseur devant, derrière, décalage), en parts de la demi-largeur si positif, en studs si négatif."""
        n=max(6,round(n*s.q[0]));m=m if bout else max(12,round(m*s.q[1]/2)*2);cc,gg,dd=pts(c),pts(g),pts(d);k=geo.k
        N=max(int(abs(y1-y0)/3),24);ys=np.linspace(y0,y1,N);B=np.array([geo.bords(y,cc(y),gg and gg(y),dd and dd(y)) for y in ys],float)
        if manuel:  # là où un vêtement cache le membre : largeurs données à la main
            for y,xa,xb in manuel:pass
            mm=np.array(sorted(manuel),float);q=ys<=mm[-1,0] if mm[0,0]<=ys.min()+1 else ys>=mm[0,0];B[q,0]=np.interp(ys[q],mm[:,0],mm[:,1]);B[q,1]=np.interp(ys[q],mm[:,0],mm[:,2])
        xa,xb=lisse(B[:,0],lis),lisse(B[:,1],lis)
        A=None
        if autre:
            v2,cor,c2,g2,d2=autre;cor=np.array(sorted(cor),float);y2=np.interp(ys,cor[:,0],cor[:,1]);c2,g2,d2=pts(c2),pts(g2),pts(d2)
            B2=np.array([v2.bords(y,c2(y),g2 and g2(y),d2 and d2(y)) for y in y2],float)
            if manuel and len(autre)>5:pass
            w2=B2[:,1]-B2[:,0];ok=w2>4
            if ok.any():
                for j in (0,1):B2[:,j]=np.interp(ys,ys[ok],B2[ok,j])
            A=(v2,y2,lisse(B2[:,0],lis),lisse(B2[:,1],lis))
        pf=np.array(prof,float);u=(ys-y0)/(y1-y0)
        W=(xb-xa)/2/k;wl=lisse(W,max(2,N/14))
        ep=lambda i:np.where(np.interp(u,pf[:,0],pf[:,i])>=0,np.interp(u,pf[:,0],pf[:,i])*wl,-np.interp(u,pf[:,0],pf[:,i]))
        Df,Db,zc=ep(1),ep(2),np.interp(u,pf[:,0],pf[:,3])
        # bouts arrondis, cachés dans le membre voisin
        L=abs(y1-y0)/k;r=np.ones(N)
        if haut:t=np.clip(u*L/haut,0,1);r*=np.sqrt(np.clip(1-(1-t)**2,0,1))
        if bas:t=np.clip((1-u)*L/bas,0,1);r*=np.sqrt(np.clip(1-(1-t)**2,0,1))
        Xc=geo.X((xa+xb)/2);Yy=geo.Y(ys)
        def pos(U,T,ajout=0):  # U part de hauteur, T angle (0 = devant)
            I=lambda a:np.interp(U,u,a);sn,cs=np.sin(T),np.cos(T);f=np.sign(sn)*abs(sn)**forme;q=I(r)
            D=np.where(cs>=0,I(Df),I(Db));w=I(W)*q
            x=I(Xc)+f*(w+ajout);z=I(zc)-np.sign(cs)*abs(cs)**forme*(D*q+ajout)
            return x,I(Yy),z
        def ech(U,T):  # où regarder dans les dessins, et combien devant ou derrière
            I=lambda a:np.interp(U,u,a);sn=np.sin(T);f=np.where(np.cos(T)>=0,T,np.sign(T)*(np.pi-abs(T)))/(np.pi/2);S=(1-etire)*sn+etire*f;S=S*.95
            xg=I((xa+xb)/2)+geo.sens*I((xb-xa)/2)*S;yg=I(ys);dev=np.clip(np.cos(T)*2.2+.5,0,1);dev=dev*dev*(3-2*dev)
            if geo.sens>0:dev=1-dev
            if dessus:e=np.clip(U/dessus,0,1);dev=dev*e*e*(3-2*e)
            if A:return xg,yg,I((A[2]+A[3])/2)+A[0].sens*I((A[3]-A[2])/2)*S,I(A[1]),dev
            return xg,yg,None,None,np.ones_like(dev)
        def lire(U,T,quoi):
            xg,yg,x2,y2,p=ech(U,T);f=lambda v,x,y:v.coul(x,y) if quoi=='c' else v.lit(v.d,x,y) if quoi=='d' else v.lit(v.h,x,y,2)
            a=f(geo,xg,yg)
            if x2 is None:return a
            b=f(A[0],x2,y2);p=p[...,None] if quoi=='c' else p;return a*p+b*(1-p)
        Us=np.linspace(0,1,n+1);Ts=np.linspace(-np.pi,np.pi,m+1);U,T=np.meshgrid(Us,Ts,indexing='ij')
        ht=np.clip(lire(U,T,'d'),-2.5,2.5)*gros*np.interp(U,u,np.minimum(W/.35,1))
        x,y,z=pos(U,T,ht)
        if bout is not None:  # bord déchiré : chaque colonne s'arrête à sa hauteur (y du dessin, selon x)
            bf,bb=pts([(b[0],b[1]) for b in bout[0]]),pts([(b[0],b[1]) for b in bout[1]])
            for j in range(m+1):
                xg,_,x2,_,p=ech(np.array([1.]),np.array([Ts[j]]));fin=bf(xg[0]) if p[0]>.5 else bb(x2[0])
                yf=geo.Y(fin) if p[0]>.5 else A[0].Y(fin);h0=y[0,j];t=(h0-y[:,j])/(h0-y[-1,j]);y[:,j]=h0-t*(h0-yf)
        if avant:x,y,z=avant(x,y,z)
        V=np.stack([x,y,z],-1).reshape(-1,3);idx=np.arange((n+1)*(m+1)).reshape(n+1,m+1)
        F=[];a,b,c_,d_=idx[:-1,:-1],idx[:-1,1:],idx[1:,1:],idx[1:,:-1]
        F=np.concatenate([np.stack([a,c_,b],-1).reshape(-1,3),np.stack([a,d_,c_],-1).reshape(-1,3)])
        larg=max(2*np.pi*float(np.mean(np.sqrt((W**2+((Df+Db)/2)**2)/2))),.12);tw,th=int(larg*s.dens*dens)+4,int(L*s.dens*dens)+4
        U2,T2=np.meshgrid(np.linspace(0,1,th),np.linspace(-np.pi,np.pi,tw),indexing='ij')
        if bout is not None:  # la texture suit le bord déchiré
            pass
        tex=lire(U2,T2,'c');h=lire(U2,T2,'h');nor=normale(h*detail*s.dens*dens)
        if teinte:tex=teinte(tex,U2,T2)
        UV=np.stack([(T+np.pi)/(2*np.pi),U],-1).reshape(-1,2);s.ajoute(os,V,F,UV,np.clip(tex,0,1),nor,nom=nom);return s
    def relief(s,os,v,poly,ep=1.,z=None,pas=3,dens=1.,trou=None,detail=.007,cible=700,maxi=None,sym=False,place=None,seuil=.5,plat=0,nom=''):
        """une pièce découpée dans le dessin et gonflée des deux côtés : mains, bois, cornes, armes"""
        from skimage.draw import polygon2mask
        P=np.array(poly,float);x0,y0=np.floor(P.min(0)).astype(int)-4;x1,y1=np.ceil(P.max(0)).astype(int)+4;H,W=y1-y0,x1-x0
        q=polygon2mask((H,W),(P-[x0,y0])[:,::-1]);yy,xx=np.mgrid[0:H,0:W];mm=v.lit(v.m,xx+x0,yy+y0);mm=np.where((xx+x0<0)|(yy+y0<0)|(xx+x0>v.m.shape[1]-1)|(yy+y0>v.m.shape[0]-1),0,mm)
        M=(mm>seuil)&q
        if trou:
            for t in trou:M&=~polygon2mask((H,W),(np.array(t,float)-[x0,y0])[:,::-1])
        lb,nb=label(M)
        if nb>1:
            ta=np.bincount(lb.ravel());ta[0]=0;M=ta[lb]>max(ta)*.02
        D=DT(np.pad(M,1))[1:-1,1:-1];R=MF(D,size=int(max(5,2*D.max()))|1) if D.max()<14 else MF(D,size=25);h=np.sqrt(np.clip(D*(2*R-D),0,None))*ep
        if maxi:h=np.minimum(h,maxi+(h-maxi).clip(0)*.15)
        if plat:h=np.minimum(h,plat)
        gx=np.arange(-2*pas,W+2*pas,pas);gy=np.arange(-2*pas,H+2*pas,pas);hm=h.max()+2*pas;pz=max(pas*.6,hm/14);gz=np.arange(-hm-pz,hm+2*pz,pz)
        hh=MC(G(h,.8),np.meshgrid(gy,gx,indexing='ij'),order=1,mode='constant');dd=MC(DT(np.pad(M,1))[1:-1,1:-1]-DT(np.pad(~M,1,constant_values=True))[1:-1,1:-1],np.meshgrid(gy,gx,indexing='ij'),order=1,mode='constant',cval=-9)
        vol=np.minimum(hh[...,None]-abs(gz)[None,None],dd[...,None]*1.);Vt,F,_,_=marching_cubes(vol,0)
        px=gx[0]+Vt[:,1]*pas+x0;py=gy[0]+Vt[:,0]*pas+y0;pz_=gz[0]+Vt[:,2]*pz
        V=np.stack([v.X(px),v.Y(py),(pz_/v.k)+(z(px,py) if z else 0)],-1);F=F if v.sens>0 else F[:,::-1]
        tw,th=int(W/v.k*s.dens*dens)+2,int(H/v.k*s.dens*dens)+2;yt,xt=np.meshgrid(np.linspace(0,H,th)+y0,np.linspace(0,W,tw)+x0,indexing='ij')
        tex=v.coul(xt,yt);nor=normale(v.lit(v.h,xt,yt,2)*detail*s.dens*dens)
        UV=np.stack([(px-x0)/W,(py-y0)/H],-1)
        if place:V=place(V)
        s.ajoute(os,V,F[:,::-1],np.clip(UV,0.002,.998),np.clip(tex,0,1),nor,nom=nom or 'relief');s.P[-1]['cible']=int(cible*s.q[2]);return s
    def atlas(s):
        c=s.cote;R=sorted(range(len(s.P)),key=lambda i:-s.P[i]['tex'].shape[0]);k=1.
        while True:
            x=y=h=2;ok=True;pl={};h=0
            for i in R:
                a,b=[max(4,int(t*k)) for t in s.P[i]['tex'].shape[:2]]
                if b+4>c:ok=False;break
                if x+b+4>c:x=2;y+=h+4;h=0
                if y+a+4>c:ok=False;break
                pl[i]=(x,y,b,a);x+=b+4;h=max(h,a)
            if ok:break
            k*=.97
        T=np.zeros((c,c,3),'f4');N=np.zeros((c,c,3),'f4');N[:]=(.5,.5,1)
        for i,(x,y,b,a) in pl.items():
            p=s.P[i];f=lambda t:np.asarray(Image.fromarray((np.clip(t,0,1)*255).astype('uint8')).resize((b,a),Image.LANCZOS)).astype('f4')/255
            for D,t in ((T,p['tex']),(N,p['nor'])):D[y-2:y+a+2,x-2:x+b+2]=np.pad(f(t),((2,2),(2,2),(0,0)),'edge')
            u=p['UV'];p['uv']=np.stack([(x+.5+u[:,0]*(b-1))/c,1-(y+.5+u[:,1]*(a-1))/c],-1)
        print('atlas : échelle %.2f'%k);return T,N
def normale(h):
    gy,gx=np.gradient(G(h,.7));n=np.dstack([-gx,gy,np.ones_like(gx)]);n/=np.linalg.norm(n,axis=2)[...,None];return n*.5+.5
def eclaire(t,g=.8,s=1.1):
    """les dessins sont déjà ombrés : on remonte les noirs, sinon le jeu les noircit deux fois"""
    L=(t@np.array([.3,.6,.1]))[...,None];t=L+(t-L)*s;return np.clip(t,0,1)**g
def quads(n,m):
    i=np.arange((n+1)*(m+1)).reshape(n+1,m+1);A,B,C,D=i[:-1,:-1],i[:-1,1:],i[1:,1:],i[1:,:-1];return np.concatenate([np.stack([A,C,B],-1).reshape(-1,3),np.stack([A,D,C],-1).reshape(-1,3)])
def tete(C,v,y0,y1,cx,g,d,fond,av,zc,dos,rel=.4,anneau=True,n=56,m=62,borne=(-.9,.35),voute=None,gamma=.75,gainc=1.,taille=(620,900),pli=1.25,norm=(8,99),nor_=1.3,os='Head',serre=1.,lisr=1.5,poil=None):
    """Tête d'après un gros plan : le relief mesuré devant, le dessin de dos derrière. dos(yy, s) -> couleurs."""
    n,m=round(n*.80),round(m*.80/2)*2;ys=y0+(np.linspace(0,1,n+1)**1.15)*(y1-y0);cc,gg,dd=pts(cx),pts(g),pts(d);B=np.array([v.bords(y,cc(y),gg(y),dd(y)) for y in ys],float)
    if voute:e=np.clip((ys-y0)/voute[0],0,1);w=np.sqrt(1-(1-e)**2)*voute[1];q=ys<y0+voute[0];B[q,0]=cc(ys[q])-w[q];B[q,1]=cc(ys[q])+w[q]
    for j in (0,1):B[:,j]=lisse(B[:,j],1.2)
    x0,x1=int(min(p[1] for p in g)),int(max(p[1] for p in d));q=v.m[y0:y1,x0:x1]>.6;zz=v.z[y0:y1,x0:x1];a,b_=np.percentile(zz[q],norm);R=G(np.clip((v.z-a)/(b_-a),-.6,1.15),lisr)
    I=lambda l,y:np.interp(y,[p[0] for p in l],[p[1] for p in l]);u=np.linspace(0,1,n+1);aa=np.linspace(-1,1,m+1);T=np.sign(aa)*np.pi*abs(aa)**pli
    def geo(yy,TT):
        xm=np.interp(yy,ys,(B[:,0]+B[:,1])/2);w=np.interp(yy,ys,(B[:,1]-B[:,0])/2);sn,cs=np.sin(TT),np.cos(TT);f_=np.where(cs>=0,TT,np.sign(TT)*(np.pi-abs(TT)))/(np.pi/2);return xm,w,sn,cs,.35*f_+.65*sn
    yy,TT=np.meshgrid(ys,T,indexing='ij');xm,w,sn,cs,Sx=geo(yy,TT);r=v.lit(R,xm-w*Sx*.97,yy)
    if anneau:
        ref=np.sort(r[:,m//2-11:m//2+12],1)[:,-3:].mean(1);ref=G(np.pad(ref,12,'edge'),5)[12:-12];r=r-ref[:,None]
    z=np.where(cs>=0,-(I(av,yy)*np.sqrt(np.clip(cs,0,1))+np.clip(r,*borne)*rel*np.clip(cs*1.6,0,1)),-cs*I(fond,yy))+I(zc,yy)
    V=np.stack([v.X(xm)+w/v.k*sn*serre,v.Y(yy),z],-1).reshape(-1,3);th,tw=taille
    Y2,T2=np.meshgrid(np.interp(np.linspace(0,1,th),u,ys),np.sign(np.linspace(-1,1,tw))*np.pi*abs(np.linspace(-1,1,tw))**pli,indexing='ij');xm,w,sn,cs,S2=geo(Y2,T2);X=xm-w*S2*.95;P=np.clip(cs*2+.45,0,1)[...,None];P=P*P*(3-2*P)
    peau=np.clip(v.coul(X,Y2)*gainc,0,1)
    if poil:  # sur les flancs du museau, le dessin s'étire : on y met du pelage, dans le sens de la longueur
        rr=v.lit(R,xm-w*S2*.97,Y2);zz=-(I(av,Y2)*np.sqrt(np.clip(cs,0,1))+np.clip(rr,*borne)*rel*np.clip(cs*1.6,0,1))*v.k;pe=abs(np.gradient(G(zz,2),axis=1))/(abs(np.gradient(X,axis=1))+.15);W_=G(np.clip((pe-1.1)/1.4,0,1),4)[...,None]
        v2,(a0,b0,a1,b1),e2=poil;mi=lambda q,l:abs((q%(2*l))-l);fur=v2.coul(a0+mi(Y2*e2,a1-a0),b0+mi(zz*e2,b1-b0));om=G(v.lit(v.L,X,Y2,2),14)[...,None];fur=fur/fur.mean((0,1))*fur.mean((0,1))*np.clip(om/om.mean(),.55,1.4);peau=peau*(1-W_)+fur*W_
    tex=eclaire(peau*P+dos(Y2,S2)*(1-P),gamma,1.1);nr=normale(v.lit(v.h,X,Y2,2)*P[...,0]*nor_)
    UV=np.stack([np.repeat((aa+1)[None]/2,n+1,0),np.repeat(u[:,None],m+1,1)],-1).reshape(-1,2);C.ajoute(os,V,quads(n,m),UV,np.clip(tex,0,1),nr,nom='tete');C.tetev=V;return V
def oeil(C,v,x,y,dz=0.):
    X,Y=float(v.X(x)),float(v.Y(y));V=C.tetev;q=np.hypot(V[:,0]-X,V[:,1]-Y);q=np.where(V[:,2]<np.median(V[:,2]),q,9);i=np.argsort(q)[:4];return [X,Y,float(V[i,2].mean())+dz]
def pied(C,os,v,xa,lac,L,H,z0,lg,ta,tb,larg=1.,gamma=.75,bout=0.,n=11,m=14,taille=(170,200),gain=1.,ybas=SOL+.012):
    """Un pied, du talon à la pointe. ta, tb : où lire le dessin (x, y) au talon et à la pointe ; lac : angle vers l'extérieur."""
    l=np.linspace(0,1,len(L))if not isinstance(L[0],tuple) else None
    def geo(U,T):
        w=np.interp(U,[p[0] for p in L],[p[1] for p in L]);h=np.interp(U,[p[0] for p in H],[p[1] for p in H]);return v.X(xa)+lac*lg*np.clip(U-.15,0,1)+w*np.sin(T),ybas+h*np.clip(.5+.5*np.cos(T),0,1)**.8,z0-U*lg
    U,T=np.meshgrid(np.linspace(0,1,n+1),np.linspace(-np.pi,np.pi,m+1),indexing='ij');x,y,z=geo(U,T);U2,T2=np.meshgrid(np.linspace(0,1,taille[0]),np.linspace(-np.pi,np.pi,taille[1]),indexing='ij')
    w=np.interp(U2,[p[0] for p in L],[p[1] for p in L]);xi=np.interp(U2,[0,1],[ta[0],tb[0]])+v.sens*w*np.clip(np.sin(T2)*1.,-1,1)*v.k*larg*.92;yi=np.interp(U2,[0,1],[ta[1],tb[1]])+(1-np.cos(T2))*.5*gain*10
    tex=eclaire(v.coul(xi,yi),gamma)*np.clip(.75+.35*np.cos(T2),.35,1)[...,None];C.ajoute(os,np.stack([x,y,z],-1).reshape(-1,3),quads(n,m),np.stack([(T+np.pi)/2/np.pi,U],-1).reshape(-1,2),tex,normale(v.lit(v.h,xi,yi,2)*1.3))
