# peindre.py dossier_brut dossier_sortie : transforme les rendus en vieilles huiles (touche, craquelures, vernis) et peint les paysages. Images carrées : le jeu leur rend leur format.
import sys,os,numpy as np
from PIL import Image,ImageFilter,ImageDraw
B,O=sys.argv[1:3];R=np.random.default_rng(7);lis=lambda f:Image.open(f'{B}/{f}.png')
def bruit(h,w,p,oct=5):
    a=np.zeros((h,w));k=1
    for i in range(oct):
        g=R.random((max(2,h//p+2),max(2,w//p+2)));a+=k*np.asarray(Image.fromarray((g*255).astype('u1')).resize((w,h),3),float)/255;k*=.5;p=max(2,p//2)
    return (a-a.min())/(a.max()-a.min())
def kuwahara(a,r=4): # la touche : chaque point prend la moyenne de son quartier le plus uni
    H,W,_=a.shape;p=np.pad(a,((r+1,r),(r+1,r),(0,0)),'edge');S1=p.cumsum(0).cumsum(1);S2=(p**2).cumsum(0).cumsum(1)
    n=(r+1)**2;m=[];v=[]
    for dy in(0,r):
        for dx in(0,r):
            y0,y1,x0,x1=dy,dy+r+1,dx,dx+r+1
            f=lambda s:s[y1:y1+H,x1:x1+W]-s[y0:y0+H,x1:x1+W]-s[y1:y1+H,x0:x0+W]+s[y0:y0+H,x0:x0+W]
            k=f(S1)/n;m.append(k);v.append((f(S2)/n-k*k).sum(2))
    i=np.argmin(np.stack(v),0);return np.take_along_axis(np.stack(m),i[None,...,None],0)[0]
def craquelures(h,w,n=420):
    q=R.random((n,2))*[h,w];y,x=np.mgrid[0:h:2,0:w:2];x=x+18*bruit(*x.shape,40);y=y+18*bruit(*y.shape,40);d1=np.full(x.shape,1e9);d2=d1.copy()
    for a,b in q:
        d=np.hypot(y-a,x-b);d2=np.minimum(d2,np.maximum(d1,d));d1=np.minimum(d1,d)
    c=np.clip(1-(d2-d1)/1.7,0,1)*(bruit(*x.shape,90)>.42);return np.asarray(Image.fromarray((c*255).astype('u1')).resize((w,h),2),float)/255
def huile(im,nom,vernis=(1.0,.9,.72)):
    im=im.convert('RGB');a=np.asarray(im,float)/255;h,w=a.shape[:2];a=np.clip(kuwahara(a,4),0,1);a=np.clip(kuwahara(a,2),0,1)
    g=a.mean(2);a=a*np.array(vernis)+np.array([.03,.021,.012])
    st=bruit(h,w*1,10,3);st=np.asarray(Image.fromarray((st*255).astype('u1')).filter(ImageFilter.GaussianBlur(1)),float)/255
    ty=np.gradient(st,axis=0)*2.2+np.gradient(g,axis=0)*-.5;a=a*(1+np.clip(ty,-.12,.14))[...,None] # l'épaisseur de la pâte
    y,x=np.mgrid[0:h,0:w];a*=(1+.035*np.sin(x*1.9)*np.sin(y*1.9))[...,None];a*=(1-.55*craquelures(h,w))[...,None]
    e=np.hypot((x/w-.5)*1.25,(y/h-.5)*1.25);a*=np.clip(1.12-1.15*e**2,.15,1)[...,None]
    Image.fromarray((np.clip(a,0,1)*255).astype('u1')).resize((768,768),1).save(f'{O}/{nom}.jpg',quality=88)
def degrade(h,w,haut,bas):
    t=np.linspace(0,1,h)[:,None,None];return np.broadcast_to(np.array(haut)*(1-t)+np.array(bas)*t,(h,w,3)).copy()
def lune(a,cx,cy,r):
    h,w=a.shape[:2];y,x=np.mgrid[0:h,0:w];d=np.hypot(x-cx,y-cy);n=bruit(h,w,40);a+=(np.clip(r-d+1,0,1)*(.75+.25*n))[...,None]*np.array([.86,.84,.7])+(np.exp(-np.maximum(d-r,0)/(r*1.6))*.34)[...,None]*np.array([.62,.68,.72])
def arbres(a,n,larg,teinte,bas,rng):
    h,w=a.shape[:2];m=Image.new('L',(w,h));d=ImageDraw.Draw(m)
    for _ in range(n):
        x=rng.random()*w;l=larg*(.6+.8*rng.random());p=rng.normal(0,.03);y0=bas*h+rng.random()*h*.05;pts=[]
        for t in np.linspace(0,1,14):pts.append((x+p*t*h+np.sin(t*9+x)*l*.25,y0-t*h*1.05,l*(1-.45*t)*(1+.7*np.exp(-t*22))))
        d.polygon([(a_-c/2,b) for a_,b,c in pts]+[(a_+c/2,b) for a_,b,c in pts[::-1]],fill=255)
        for _ in range(int(9+rng.random()*8)): # les branches nues
            i=int(4+rng.random()*9);u,v,c=pts[i];s=1 if rng.random()<.5 else -1;L=h*(.06+.13*rng.random());q=c*.3;an=-.5+rng.random()*.5
            for k in range(7):
                u2,v2=u+s*L/7*np.cos(an),v+L/7*np.sin(an);d.line((u,v,u2,v2),fill=255,width=max(1,int(q*(1-k/8))))
                if k in(2,4):d.line((u2,v2,u2+s*L*.18,v2-L*.2),fill=255,width=max(1,int(q*.4)))
                u,v=u2,v2;an-=.09*rng.random()
    k=np.asarray(m.filter(ImageFilter.GaussianBlur(.8)),float)[...,None]/255;a[:]=a*(1-k)+np.array(teinte)*k
def sol(a,y0,t0,t1):
    h,w=a.shape[:2];li=(y0+.03*(bruit(4,w,180)[1]-.5))*h;y=np.arange(h)[:,None];k=np.clip(y-li[None],0,1)[...,None];n=bruit(h,w,26)[...,None];p=np.clip((y/h-y0)/(1-y0),0,1)[...,None]
    a[:]=a*(1-k)+(np.array(t0)*(1-p)+np.array(t1)*p)*(.6+.8*n)*k
def poser(a,im,x,y,haut,teinte=None,force=1,yeux=None): # une silhouette, à peine sortie de la nuit
    f=haut/im.height;im=im.resize((int(im.width*f),haut),1);q=np.asarray(im,float)/255;h,w=q.shape[:2];x-=w//2;y0=max(y,0);y1=min(y+h,a.shape[0]);x0,x1=max(x,0),min(x+w,a.shape[1]);q=q[y0-y:y1-y,x0-x:x1-x]
    k=q[...,3:]*force;c=q[...,:3] if teinte is None else np.array(teinte)*(1-.25)+q[...,:3]*.25*0.5;z=a[y0:y1,x0:x1];z[:]=z*(1-k)+c*k
    if yeux is not None:
        r=(q[...,0]>.75)&(q[...,1]<.55)&(q[...,3]>.5);z[r]=yeux
def foret(h,w,s,cerf=None):
    rng=np.random.default_rng(s);a=degrade(h,w,(.035,.05,.085),(.20,.235,.25));lune(a,w*.68,h*.2,h*.06);n=bruit(h,w,120)
    for k,(c,l,t) in enumerate(((26,6,(.17,.2,.215)),(18,11,(.11,.135,.15)))):arbres(a,c,l*h/600,t,.76,rng);a[:]=a*.86+np.array([.17,.2,.21])*(.14+.12*n[...,None])
    sol(a,.72,(.13,.15,.15),(.03,.035,.03))
    if cerf:poser(a,lis('ombre'),int(w*cerf[0]),int(h*cerf[1]),int(h*cerf[2]),(.05,.055,.06),.94,(.95,.13,.05))
    arbres(a,5,26*h/600,(.02,.024,.026),1.0,rng);return a
im=lambda a:Image.fromarray((np.clip(a,0,1)*255).astype('u1'))
for n in('cerf','cerf_hante','bouffon','creature'):
    if os.path.exists(f'{B}/{n}.png'):huile(lis(n).resize((760,980),1),n)
huile(im(foret(760,1030,3,(.44,.47,.27))),'foret')
# Le lac : la montagne, son reflet, une barque vide.
h,w=760,1030;a=degrade(h,w,(.04,.06,.11),(.26,.27,.27));lune(a,w*.3,h*.17,h*.05);y=np.arange(h)[:,None]
for k,(b,am,t) in enumerate(((.4,.2,(.15,.18,.22)),(.47,.12,(.09,.115,.13)),(.52,.05,(.045,.06,.06)))):
    c=(b-am*(bruit(4,w,[300,190,60][k],6)[1]-.35))*h;m=np.clip(y-c[None],0,1)[...,None];a=a*(1-m)+np.array(t)*m
e=int(h*.56);r=a[e-(h-e):e][::-1].copy();sh=(6*np.sin(np.arange(h-e)**.8*1.3)*np.linspace(.2,2.2,h-e)).astype(int);r=np.stack([np.roll(q,s,0) for q,s in zip(r,sh)]);a[e:]=r*.72+np.array([.01,.02,.03]);a[e-1:e+2]+=.09
I=im(a);d=ImageDraw.Draw(I);bx,by=int(w*.6),int(h*.77);d.polygon([(bx-92,by-12),(bx+96,by-15),(bx+72,by+17),(bx-66,by+18)],fill=(24,19,16));d.line((bx-92,by-12,bx+96,by-15),fill=(96,82,60),width=4);d.line((bx+22,by-8,bx+88,by-54),fill=(40,32,26),width=5);d.ellipse((bx-80,by+15,bx+84,by+30),fill=(9,12,15));huile(I,'lac')
# Le couloir : la maison elle-même, peinte. Quelqu'un attend au bout.
if os.path.exists(B+'/couloir.png'):
    a=np.asarray(lis('couloir').convert('RGB').resize((760,980),1),float)/255*1.25;poser(a,lis('ombre'),382,430,150,(.03,.025,.025),.95,(.95,.13,.05));huile(im(a),'couloir')
# La fenêtre : de loin, on croit voir dehors. De près, on voit qui regarde dedans.
a=foret(980,760,11);v=lis('vitre');poser(a,v,400,360,620,None,.62);a=a*.8+np.array([.05,.06,.065])
I=im(a).filter(ImageFilter.GaussianBlur(.7));a=np.asarray(I,float)/255;n=bruit(980,760,60);a+=(.09*np.clip(n-.45,0,1))[...,None]
I=im(a);d=ImageDraw.Draw(I)
def bois(x0,y0,x1,y1):d.rectangle((x0,y0,x1,y1),fill=(92,74,54));d.rectangle((x0+4,y0+4,x1-4,y1-4),fill=(120,98,72));d.line((x1-3,y0,x1-3,y1),fill=(44,34,26),width=5);d.line((x0,y1-3,x1,y1-3),fill=(44,34,26),width=5)
for q in((0,0,54,980),(706,0,760,980),(0,0,760,54),(0,900,760,980),(366,54,396,900),(54,470,706,500)):bois(*q)
huile(I,'fenetre',(1,.95,.84))
