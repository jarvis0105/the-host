# python3 outils/interface.py : les matières des menus et du HUD (modeles/interface), faites par calcul. À envoyer avec « interface ».
import os,numpy as np
from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import gaussian_filter as G,map_coordinates
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','modeles','interface');os.makedirs(D,exist_ok=True)
def bruit(h,l,s,g):r=G(np.random.default_rng(g).normal(size=(h,l)),s,mode='wrap');return r/r.std()
def fibres(h,l,n,g,long=(10,40)): # de petits poils pris dans la pâte
    r=np.random.default_rng(g);im=Image.new('L',(l,h),0);d=ImageDraw.Draw(im)
    for _ in range(n):
        x,y,a,L=r.uniform(0,l),r.uniform(0,h),r.uniform(0,6.28),r.uniform(*long);c=r.uniform(-.6,.6);P=[(x+np.cos(a+c*t)*L*t,y+np.sin(a+c*t)*L*t) for t in np.linspace(0,1,7)];d.line(P,fill=int(r.uniform(60,200)))
    return G(np.asarray(im,float)/255,.5)
def bords(h,l,p):y,x=np.mgrid[0:h,0:l];return np.minimum(np.minimum(x,l-1-x),np.minimum(y,h-1-y))/p
def sauve(a,nom,alpha=None):
    a=np.clip(a,0,255).astype(np.uint8)
    if alpha is None:Image.fromarray(a).save(f'{D}/{nom}.jpg',quality=88)
    else:Image.fromarray(np.dstack([a,np.clip(alpha,0,255).astype(np.uint8)]),'RGBA').save(f'{D}/{nom}.png',optimize=True)
def feuille(h,l,g,base,plis=(),tache=True):
    v=1+.012*bruit(h,l,1.1,g)+.018*bruit(h,l,22,g+1)+.014*bruit(h,l,90,g+2)-.05*fibres(h,l,l*h//2600,g+3)
    b=np.clip(bords(h,l,46)+.14*bruit(h,l,26,g+4),0,1);v*=.88+.12*b**.7
    y,x=np.mgrid[0:h,0:l].astype(float)
    for sens,ou in plis: # un pli : une arête claire, une ombre d'un côté, l'encre un peu usée
        d=(x-ou*l if sens=='v' else y-ou*h)+1.2*bruit(h,l,9,g+7);v+=.055*np.exp(-(d/1.3)**2)-.075*np.exp(-((d-3.5)/4)**2)+np.where(d>0,-.018,.012)*np.exp(-np.abs(d)/120)
    c=np.array(base,float)[None,None]*v[...,None]
    if tache: # un rond de tasse, à peine
        d=np.hypot(x-l*.87,(y-h*.9))/(h*.13)+.012*bruit(h,l,14,g+9);m=np.exp(-((d-1)/.028)**2)*(.5+.5*np.clip(bruit(h,l,30,g+8),0,1))+.10*(d<1);c*=1-m[...,None]*np.array([.10,.19,.30])
    return c
P=(204,191,164)
sauve(feuille(698,1024,3,P,(('v',.5),('h',.5))),'papier')
k=feuille(720,1024,31,(142,108,72),(),False);k*=(1-.10*fibres(720,1024,900,40,(4,14)))[...,None];sauve(k,'kraft')
# la note : un bout de feuille arraché en bas
h,l=192,640;c=feuille(h,l,51,(212,199,172),(),False);x=np.arange(l);r=np.random.default_rng(5);d=G(r.normal(size=l),3,mode='wrap')*9+G(r.normal(size=l),14,mode='wrap')*26;y=np.mgrid[0:h,0:l][0];lim=h-20+d;a=np.clip((lim-y)*1.2,0,1);clair=np.exp(-((lim-6+4*bruit(1,l,2,6)[0]-y)/5.)**2);c=c*(1-.7*clair[...,None])+238*.7*clair[...,None];sauve(c,'note',a*255)
# le surligneur : trois passages serrés, plus dense aux reprises (blanc : la couleur vient du jeu)
h,l=128,512;y,x=np.mgrid[0:h,0:l].astype(float);r=np.random.default_rng(8);a=np.zeros((h,l))
for i,(y0,ep,x0,x1) in enumerate([(34,23,12,498),(64,23,4,506),(95,23,15,492)]):
    o=2.2*np.sin(x/90+i*2)+G(r.normal(size=(1,l)),(0,40),mode='wrap')*18;m=np.clip((ep-np.abs(y-y0-o))/2.2,0,1)*np.clip((x-x0-3*bruit(h,l,(5,1),20+i))/3,0,1)*np.clip((x1-x-3*bruit(h,l,(5,1),30+i))/3,0,1);a=1-(1-a)*(1-m*.84)
a=np.clip(a*(1+.05*bruit(h,l,(1,30),9)),0,1);sauve(np.full((h,l,3),255.),'surligneur',a*255)
# le rond au crayon gras
S=4;im=Image.new('L',(320*S,320*S),0);dr=ImageDraw.Draw(im);t=np.linspace(-.5,6.28+.35,400);R=138+9*np.sin(t*1.5+.6)-10*np.linspace(0,1,400);pts=[((160+rr*np.cos(q))*S,(160+rr*.97*np.sin(q))*S) for rr,q in zip(R,t)]
for i in range(399):w=(5.2+1.6*np.sin(i/38.))*S/1.;dr.line([pts[i],pts[i+1]],fill=255,width=int(w));dr.ellipse([pts[i][0]-w/2,pts[i][1]-w/2,pts[i][0]+w/2,pts[i][1]+w/2],fill=255)
a=np.asarray(im.resize((320,320),Image.LANCZOS),float)/255;a*=np.clip(.86+.32*bruit(320,320,1.2,12),.25,1);sauve(np.full((320,320,3),255.),'rond',a*255)
# le trombone
S=4;im=Image.new('L',(80*S,200*S),0);dr=ImageDraw.Draw(im)
def arc(cx,cy,r,a,b):return [((cx+r*np.cos(q))*S,(cy+r*np.sin(q))*S) for q in np.linspace(a,b,40)]
pi=np.pi;L=[(18*S,60*S)]+[(18*S,160*S)]+arc(40,160,22,pi,0)+[(62*S,34*S)]+arc(44,34,18,0,-pi)+[(26*S,146*S)]+arc(40,146,14,pi,0)+[(54*S,62*S)];dr.line(L,fill=255,width=int(5.2*S),joint='curve');a=np.asarray(im,float)/255
n=G(a,5);gy,gx=np.gradient(n);lum=.62+np.clip((-gx-gy)*34,-.4,.38);c=np.repeat((lum*255)[...,None],3,2)*np.array([.96,.98,1.]);f=lambda q:np.asarray(Image.fromarray(np.clip(q,0,255).astype(np.uint8)).resize((80,200),Image.LANCZOS),float);A=f(a*255);C=np.dstack([f(c[...,i]) for i in range(3)]);sauve(C,'trombone',A)
# le fond des photos : une toise de commissariat, l'ampoule au-dessus
h=l=512;y,x=np.mgrid[0:h,0:l].astype(float);v=.30+.62*np.exp(-(((x-256)/230)**2+((y-190)/240)**2));c=np.array([92,96,92.])[None,None]*v[...,None]
for i in range(1,8):
    q=np.exp(-((y-i*64)/(1.1 if i%2 else 1.7))**2)*(.22 if i%2 else .4);c=c*(1-q[...,None])+np.array([168,170,160.])*q[...,None]*v[...,None]
c*=(1+.05*bruit(h,l,.7,60)+.03*bruit(h,l,40,61))[...,None];sauve(c,'photo')
print({f:os.path.getsize(D+'/'+f)//1024 for f in sorted(os.listdir(D))})
