# machoire_cerf.py : la mâchoire du bas du cerf, sur mesure pour le museau fait par Meshy (qui n'en avait pas). Unités du jeu, gueule fermée.
# Un seul profil fermé qui file de la gorge au menton (plancher, gencive, gouttière, lèvre, pelage), une langue, des dents. Textures peintes directement dans la grille du profil.
import numpy as np
from PIL import Image
from scipy.interpolate import PchipInterpolator as P
from scipy.ndimage import gaussian_filter as G
import recuire
ip=lambda x,a,b:P(a,b)(x)
CX=-.095
def lofter(nz,nu):
    q=1-(1-np.linspace(0,1,nz))**1.7;z=-(.45+1.19*q);a=-z;w=ip(a,(.44,.8,1.2,1.4,1.5,1.65),(.165,.168,.148,.118,.102,.092));f=np.sqrt(np.clip(1-(np.clip(a-1.50,0,None)/.14)**2,.00001,1))
    y=ip(a,(.44,.64,1.0,1.3,1.44,1.65),(2.575,2.540,2.432,2.345,2.275,2.215))-(1-f)*.03;t=ip(a,(.44,.7,1.0,1.4,1.65),(.20,.20,.172,.135,.105))*(.50+.50*f);w=w*f
    X=[0,.40,.60,.72,.82,.91,.975,1.03,1.05,.88,.48,0];H=[-.050,-.052,-.030,-.002,-.026,-.006,.006,-.018];B=[-.42,-.80,-.97,-1.]  # du plancher au dessous du menton
    L=np.r_[0,.10,.15,.20,.25,.30,.33,.37,.55,.75,.90,1.];px=P(L,X);u=np.linspace(0,1,nu);R=np.zeros((nz,nu,3));
    for i in range(nz):
        s=min(1,w[i]/.09);Y=np.r_[np.array(H)*s,np.array(B)*t[i]];py=P(L,Y);R[i]=np.stack([px(u)*w[i],y[i]+py(u),np.full(nu,z[i])],1)
    M=R.copy();M[:,:,0]*=-1;T=np.concatenate([M[:,::-1][:,:-1],R],1);T[:,:,0]+=CX;return T,np.r_[-u[::-1][:-1],u],dict(z=z,w=w,y=y,s=np.minimum(1,w/.09))  # d'un dessous à l'autre, en passant par la langue
def grille(T,uv):  # points, normales, uv par coin, faces
    n,m,_=T.shape;V=T.reshape(-1,3);I=np.arange(n*m).reshape(n,m);a,b,c,d=I[:-1,:-1],I[:-1,1:],I[1:,1:],I[1:,:-1];F=np.concatenate([np.stack([a,b,c],-1).reshape(-1,3),np.stack([a,c,d],-1).reshape(-1,3)])
    n_=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]]);N=np.zeros_like(V)
    for k in range(3):np.add.at(N,F[:,k],n_)
    return V,N/(np.linalg.norm(N,axis=1)[:,None]+1e-12),uv.reshape(-1,2)[F],F
def batir(OUT):
    TA=2048;A=(0,0,1,.60);LG=(0,.62,.60,.90);DE=(.62,.62,.98,.98)  # la place de chaque morceau : u0, v0, u1, v1 (v vers le bas)
    def place(n,m,b):v,u=np.meshgrid(np.linspace(b[1]+.004,b[3]-.004,n),np.linspace(b[0]+.004,b[2]-.004,m),indexing='ij');return np.stack([u,1-v],-1)
    MO=[];T,U,I=lofter(44,33);g=grille(T,place(*T.shape[:2],A));k=T.shape[1];out=abs(U)>.34;g[1][-2*k:][np.r_[out,out]]=(0,-.18,-.984);MO.append(g)  # au bout, la surface se referme sur une ligne : sa normale n'existe pas, on la donne
    # la langue : large au fond, une pointe un peu relevée, un sillon
    nz,nu=22,17;q=np.linspace(0,1,nz);a=.62+.80*q;w=.078*np.sqrt(np.clip(1-np.clip((q-.62)/.385,0,None)**2,.01,1))*(.85+.15*np.sin(q*3));y=np.interp(a,-I['z'],I['y'])-.045+.016*np.sin(q*2.6)+.030*q**4;TL=np.zeros((nz,nu,3))
    for i in range(nz):
        t=np.linspace(0,2*np.pi,nu);x=np.cos(t);h=np.sin(t);TL[i]=np.stack([CX+x*w[i],y[i]+np.where(h>0,h*.030-.012*np.exp(-(x/.22)**2)*(h>0),h*.02)*min(1,w[i]/.05),np.full(nu,-a[i])],1)
    TL=TL[:,::-1];MO.append(grille(TL,place(nz,nu,LG)))
    # les dents : des cônes un peu courbes, plus grandes devant
    def dent(p,h,r,vers,j):
        n,m=6,9;D=np.zeros((n,m,3));t=np.linspace(0,2*np.pi,m)
        for i in range(n):k=i/(n-1);rr=r*(1-k**1.5)*(1 if i<n-1 else .06)+.0004;D[i]=np.array(p)+np.array((vers[0]*h*.22*k*k,h*k-.012,vers[1]*h*.30*k*k))+np.stack([np.cos(t)*rr,0*t,np.sin(t)*rr],1)
        MO.append(grille(D[:,::-1],place(n,m,DE)))
    at=lambda a,k:(np.interp(a,-I['z'],I['w'])*k,np.interp(a,-I['z'],I['y']))
    rng=np.random.default_rng(4)
    for c in(-1,1):
        for j,a in enumerate(np.linspace(.90,1.36,7)):w_,y_=at(a,.71);dent((CX+c*w_,y_,-a),.034+.010*rng.random()+.034*j/6,.0135,(-c*.3,.6),j)
        w_,y_=at(1.47,.70);dent((CX+c*w_,y_,-1.47),.120,.018,(c*.35,-.5),9)  # le croc
        for a,k in((1.545,.62),(1.585,.30)):w_,y_=at(a,k);dent((CX+c*w_,y_-.002,-a),.046,.0105,(0,-.5),10)
    V,N,Uk,F=[],[],[],[];d=0
    for v,n,u,f in MO:V.append(v);N.append(n);Uk.append(u);F.append(f+d);d+=len(v)
    # la peinture
    im=np.zeros((TA,TA,3),'f4')+.05;ru=np.full((TA,TA),.8,'f4');h=np.zeros((TA,TA),'f4')
    b=[int(k*TA) for k in A];hh,ww=b[3]-b[1],b[2]-b[0];from scipy.ndimage import zoom
    pos=np.stack([zoom(T[...,k],(hh/T.shape[0],ww/T.shape[1]),order=1,grid_mode=True,mode='nearest') for k in range(3)],-1);u=abs(np.interp(np.linspace(0,1,ww),np.linspace(0,1,len(U)),U));e=pos.reshape(-1,3)/4.125
    ss=lambda a_,b_,x:(lambda t:t*t*(3-2*t))(np.clip((x-a_)/(b_-a_),0,1));br=lambda f,g:recuire.bruit(e*f,g).reshape(hh,ww)
    n1,n2,n3=br(30,1),br(110,2),br(420,3);uu=u[None,:]+.012*n2
    poil=recuire.poils(e,(0,.22,1),620).reshape(hh,ww)
    fur=np.array((.335,.280,.232))*(1+.16*n1+.12*n2+.42*poil)[...,None];bout=ss(-1.36,-1.50,pos[...,2]);fur=fur*(1-.35*ss(.75,1,uu)*(1-bout))[...,None]  # plus sombre dessous
    levre=np.array((.125,.088,.082))*(1+.25*n2)[...,None];gen=np.array((.40,.095,.095))*(1+.16*n1+.14*n2)[...,None];sol=np.array((.27,.055,.065))*(1+.2*n1)[...,None]
    vein=np.clip(1-abs(br(60,7))*9,0,1);gen=gen*(1-.35*vein)[...,None]
    def mele(a_,b_,m):return a_*(1-m[...,None])+b_*m[...,None]
    c=mele(sol,gen,ss(.11,.16,uu));c=mele(c,sol*.55,ss(.225,.245,uu)*(1-ss(.26,.28,uu)));c=mele(c,levre,ss(.285,.315,uu));c=mele(c,fur,ss(.36,.42,uu+.03*poil))
    ch=ss(.36,.42,uu);im[b[1]:b[3],b[0]:b[2]]=c;ru[b[1]:b[3],b[0]:b[2]]=.46+.36*ch-.06*(uu<.27);h[b[1]:b[3],b[0]:b[2]]=ch*(poil*.9+.2*n2)+(1-ch)*(.35*n2+.12*n3)
    b=[int(k*TA) for k in LG];hh,ww=b[3]-b[1],b[2]-b[0];pos=np.stack([zoom(TL[...,k],(hh/TL.shape[0],ww/TL.shape[1]),order=1,grid_mode=True,mode='nearest') for k in range(3)],-1);e=pos.reshape(-1,3)/4.125;n1,n3=br(40,5),br(520,6)
    sil=np.exp(-((pos[...,0]-CX)/.010)**2);im[b[1]:b[3],b[0]:b[2]]=np.array((.46,.13,.14))*(1+.14*n1+.14*n3-.45*sil)[...,None];ru[b[1]:b[3],b[0]:b[2]]=.34;h[b[1]:b[3],b[0]:b[2]]=.8*n3
    b=[int(k*TA) for k in DE];hh,ww=b[3]-b[1],b[2]-b[0];k=np.linspace(0,1,hh)[:,None];st=recuire.bruit(np.stack([np.repeat(np.arange(ww)[None],hh,0).ravel()/14,np.repeat(np.arange(hh)[:,None],ww,1).ravel()/160,np.zeros(hh*ww)],1),8).reshape(hh,ww)
    m=ss(.05,.45,k+.06*st);im[b[1]:b[3],b[0]:b[2]]=mele(np.broadcast_to(np.array((.30,.15,.09)),(hh,ww,3)),np.array((.74,.67,.50))*(1+.10*st)[...,None],m);ru[b[1]:b[3],b[0]:b[2]]=.38
    gy,gx=np.gradient(G(h,.8));nor=np.stack([-gx*1.3,gy*1.3,np.ones_like(h)],-1);nor/=np.linalg.norm(nor,axis=-1,keepdims=True);s=lambda a_,n_:Image.fromarray((np.clip(a_,0,1)*255+.5).astype('u1')).save(OUT+'/cerf_%s.png'%n_)
    s(im,'machoire');s(nor*.5+.5,'machoire_r');s(np.stack([0*ru,ru,0*ru],-1),'machoire_m')
    return ('Machoire',np.concatenate(V),np.concatenate(N),np.concatenate(Uk).astype('f4'),np.concatenate(F),3)
