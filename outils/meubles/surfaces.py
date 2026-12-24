# surfaces.py : les images qui se répètent (parquet, enduit, poutre) et le tapis, dans modeles/surfaces. Tous les bords se raccordent. Il faut numpy, scipy, pillow.
import numpy as np,os
from scipy.ndimage import gaussian_filter,zoom
from PIL import Image
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','modeles','surfaces');os.makedirs(D,exist_ok=True);R=np.random.default_rng(7);N=1024
def bruit(sy,sx,n=N,m=None):
    b=gaussian_filter(R.standard_normal((n,m or n)).astype('f4'),(sy,sx),mode='wrap');return b/(b.std()+1e-9)
def ecrit(nom,c,h=None,force=1.):
    Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(os.path.join(D,nom+'.jpg'),quality=90)
    if h is not None:
        gy=(np.roll(h,-1,0)-np.roll(h,1,0))*force;gx=(np.roll(h,-1,1)-np.roll(h,1,1))*force;n=np.dstack([-gx,gy,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2)[...,None];Image.fromarray(((n*.5+.5)*255).astype('uint8')).save(os.path.join(D,nom+'_nor.jpg'),quality=92)
def bois(c1,c2,lames,joints):
    c1,c2=np.array(c1)/255,np.array(c2)/255;e=N//lames;f=np.zeros((N,N),'f4');jeu=np.zeros((N,N),'f4');h=np.zeros((N,N),'f4')
    for k in range(lames):
        s=slice(k*e,(k+1)*e);large=bruit(5,170)[s];fin=bruit(.9,46)[s];pore=bruit(.6,14)[s];an=np.sin((np.arange(e)[:,None]/e*R.uniform(5,9)+bruit(16,210)[s]*.9)*2.2)
        x0=R.integers(0,N);bord=[(x0+N*j//joints)%N for j in range(joints)];ton=np.zeros(N)
        for j,b in enumerate(bord):
            q=np.arange(b,b+N//joints)%N;ton[q]=R.uniform(-.24,.24)
        f[s]=.48+.12*large+.1*an+.06*fin+ton-.16*(pore>1.7);h[s]=.12*fin-.5*(pore>1.7);j=np.zeros((e,N));j[:2]=j[-1:]=1
        for b in bord:j[:,[b-1,b]]=1
        jeu[s]=j;yy=np.minimum(np.arange(e),np.arange(e)[::-1])[:,None];h[s]+=np.minimum(yy/5,1)*2-2*j
    f=np.clip(f,0,1)[...,None];c=c1*(1-f)+c2*f;return c*(1-.72*gaussian_filter(jeu,.7,mode='wrap')[...,None])*(1+.05*bruit(60,60)[...,None]),h
c,h=bois((40,25,17),(116,76,48),8,2);ecrit('parquet',c,h,.55)
c,h=bois((34,23,17),(92,62,42),1,1);ecrit('poutre',c,h,.7)
b=bruit(70,70)*.5+bruit(18,18)*.3+bruit(5,5)*.2;g=bruit(1.4,1.4);fi=np.abs(bruit(40,40))<.012;c=np.array([96,102,90])/255*(1+.085*b+.022*g)[...,None]*(1-.3*gaussian_filter(fi.astype('f4'),.8,mode='wrap')*(bruit(90,90)>.6))[...,None];ecrit('enduit',c,b*1.2+g*.5,.5)
# le tapis, 12 x 8 studs
W,H=1536,1024;y,x=np.mgrid[0:H,0:W].astype('f4');rouge,noir,or_,creme=[np.array(v)/255 for v in((98,24,26),(34,20,22),(152,112,62),(178,156,118))]
bd=np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y));c=np.ones((H,W,3))*rouge;u,v=(x-W/2)/118,(y-H/2)/118
los=np.abs(((u+v)%2)-1)+np.abs(((u-v)%2)-1);a=np.arctan2(((v+1)%2)-1,((u+1)%2)-1);r=np.hypot(((u+1)%2)-1,((v+1)%2)-1)
c[(np.abs(((u+v)%2)-1)<.045)|(np.abs(((u-v)%2)-1)<.045)]=or_*.8;c[r<.26+.12*np.cos(a*8)]=or_;c[r<.17+.05*np.cos(a*8)]=noir;c[r<.07]=creme
for k,(i,j,q) in enumerate(((0,26,noir),(26,34,or_),(34,118,noir),(118,126,creme),(126,150,rouge*.7),(150,156,or_))):c[(bd>=i)&(bd<j)]=q
s=np.where((x<118)|(x>W-118),y,x);b2=(bd>=34)&(bd<118);p=(s%84)/84*2-1;t=(bd-76)/42;rr=np.hypot(p,t);aa=np.arctan2(t,p);c[b2&(rr<.62+.2*np.cos(aa*6))]=rouge;c[b2&(rr<.32)]=or_;c[b2&(rr<.14)]=noir
use=zoom(gaussian_filter(R.standard_normal((H//4,W//4)),14),4,order=1);use/=use.std();fil=R.standard_normal((H,W))*.06+np.sin(y*1.6)*.035;c=c*(1+fil+.09*use)[...,None];c=c*(1-.14*np.clip(use,0,2)[...,None])+.14*np.clip(use,0,2)[...,None]*np.array([.42,.33,.27]);ecrit('tapis',c)
