# Les avis de recherche : nos quatre ratons et le cerf, gravés à l'encre sur du papier jauni → modeles/tableaux/avis_*.jpg.
# D'abord, dans outils/ : SCULPTURES=1 node tour_raton.mjs. Puis : python3 tableaux/avis.py
import json,os,subprocess,sys
import numpy as np
from PIL import Image,ImageDraw,ImageFont,ImageFilter
D=os.path.dirname(os.path.dirname(os.path.abspath(__file__)));os.chdir(D);L,H=660,880
POLICE='/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'
for p in os.popen('fc-list | grep -iE "slab|serif|rockwell|alfa" | grep -i bold | cut -d: -f1').read().split('\n'):
    if 'RobotoSlab' in p or 'Rockwell' in p:POLICE=p
rng=np.random.default_rng(7)
def nuage(l,h,pas,g): # un bruit doux
    a=g.random((h//pas+2,l//pas+2));return np.asarray(Image.fromarray((a*255).astype('uint8')).resize((l,h),Image.BICUBIC),float)/255
def papier(g):
    a=np.zeros((H,L,3))+[214,190,146];a*=(1+.16*(nuage(L,H,90,g)-.5)+.1*(nuage(L,H,14,g)-.5)+.05*(g.random((H,L))-.5))[...,None]
    y,x=np.mgrid[0:H,0:L];bord=np.minimum(np.minimum(x,L-1-x),np.minimum(y,H-1-y));a*=(1-.5*np.exp(-bord/34)*(.6+.8*nuage(L,H,40,g)))[...,None]
    for k in range(3): # taches d'humidité
        cx,cy,r=g.integers(60,L-60),g.integers(60,H-60),g.integers(40,100);d=np.hypot(x-cx,y-cy)+18*(nuage(L,H,24,g)-.5);a*=(1-.13*np.exp(-((d-r)/7)**2)-.05*(d<r))[...,None]
    for u in (H//2,): a[u-1:u+1]*=.82;a[u+1:u+3]*=1.07 # le pli
    return a
def gravure(gris,masque,pas=5): # des hachures dont l'épaisseur suit l'ombre
    h,l=gris.shape;y,x=np.mgrid[0:h,0:l];o=1-gris
    t=lambda a:.5+.5*np.sin((x*np.cos(a)+y*np.sin(a))*2*np.pi/pas)
    e=np.maximum(np.clip((o*1.25-t(.8))*5,0,1),np.clip((o*1.25-.55-t(-.8))*5,0,1));e=np.maximum(e,np.clip((o-.8)*8,0,1))
    m=np.asarray(Image.fromarray((masque*255).astype('uint8')).filter(ImageFilter.GaussianBlur(1)),float)/255
    b=np.abs(np.gradient(m)[0])+np.abs(np.gradient(m)[1]);return np.clip(e*m+b*2.4,0,1)
def rendre(k):
    y=-k*6.6+1.15;c=dict(fichiers=['ecrans/tour_raton.json'],oeil=[9,y+.5,-90],vise=[9,y,0],focale=36*90/4.5,taille=[700,700],ambiante=.5,lampes=[[[14,y+8,-20],9000,[1,1,1],3]],ciel=[[0,1,0],[0,1,0]],expo=.9)
    json.dump(c,open(f'ecrans/avis_{k}.json','w'));subprocess.run([sys.executable,'affiche.py',f'ecrans/avis_{k}.json',f'ecrans/avis_{k}.png','1','8'],env=dict(os.environ,ENVERS='1'),capture_output=True)
    a=np.asarray(Image.open(f'ecrans/avis_{k}.png').convert('RGB'),float)/255;m=(a[...,1]-np.maximum(a[...,0],a[...,2]))<.2;i=Image.fromarray((m*255).astype('uint8'));ImageDraw.floodfill(i,(0,0),128);trou=np.asarray(i)==0;g=a.mean(2);g[trou]=.02;return g,(m|trou).astype(float) # le verre des lunettes laissait voir le fond
def cerf():
    i=Image.open('../apercus/cerf-71.jpg').convert('RGB').crop((78,92,400,430)).resize((700,735),Image.LANCZOS);a=np.asarray(i,float)/255;d=np.abs(a-a[4,4]).sum(2);m=np.asarray(Image.fromarray(((d>.17)*255).astype('uint8')).filter(ImageFilter.MedianFilter(5)),float)/255
    return np.clip(a.mean(2)*1.5,0,1),m
def avis(nom,image,masque,prime,ligne,graine):
    g=np.random.default_rng(graine);a=papier(g);h,l=image.shape;w=560;hh=min(h*w//l,500);image=np.asarray(Image.fromarray((image*255).astype('uint8')).resize((w,h*w//l),Image.LANCZOS),float)[:hh]/255;masque=np.asarray(Image.fromarray((masque*255).astype('uint8')).resize((w,h*w//l)),float)[:hh]/255
    v=image[masque>.5];lo,hi=np.percentile(v,3),np.percentile(v,97);e=np.zeros((H,L));x0=(L-w)//2;e[176:176+hh,x0:x0+w]=gravure(np.clip((image-lo)/(hi-lo),0,1)**.8,masque)
    t=Image.new('L',(L,H),0);q=ImageDraw.Draw(t)
    def mot(s,y,large,haut):
        k=haut
        while True:
            f=ImageFont.truetype(POLICE,k);b=q.textbbox((0,0),s,font=f)
            if b[2]-b[0]<=large:break
            k-=2
        q.text(((L-b[2]-b[0])//2,y),s,font=f,fill=255)
    mot('WANTED',36,540,140);q.rectangle((52,168,L-52,172),fill=255);q.rectangle((52,690,L-52,694),fill=255);mot(prime,700,520,96);mot(ligne,808,500,34)
    use=np.clip(nuage(L,H,5,g)*1.5+.25,0,1);e=np.maximum(e,np.asarray(t,float)/255)*np.clip(use+.35,0,1);a=a*(1-e[...,None]*.9)+np.array([38,26,20])*e[...,None]*.9
    for x in (L//2-250,L//2+250): # deux clous
        yy,xx=np.mgrid[0:H,0:L];d=np.hypot(xx-x,yy-22);a[d<8]=[62,58,56];a[d<4]=[120,116,110]
    Image.fromarray(np.clip(a,0,255).astype('uint8')).save(f'../modeles/tableaux/{nom}.jpg',quality=90);print(nom)
if __name__=='__main__':
    from concurrent.futures import ThreadPoolExecutor
    with ThreadPoolExecutor(2) as x:R=list(x.map(rendre,range(4)))
    for k,(nom,prime,ligne) in enumerate([('avis_ballot','$500','LOOT INCLUDED'),('avis_lunettes','$750','DEAD OR ASLEEP'),('avis_loupes','$900','DO NOT FEED'),('avis_casquette','$300','VERY LOUD')]):avis(nom,*R[k],prime,ligne,k+1)
    avis('avis_cerf',*cerf(),'$10,000','GOOD LUCK',9)
