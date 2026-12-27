# Des « repeints de pudeur » : Roblox interdit la nudité, même dans une peinture. Les corps nus deviennent des tuniques, sur les ombres du tableau ; rien n'est rogné.
# python3 draper.py <dossier des originaux> → modeles/tableaux/dante.jpg et chevalier.jpg
import sys,os
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
S=sys.argv[1];O=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','modeles','tableaux')
flou=lambda a,r:np.asarray(Image.fromarray(np.clip(a*255,0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(r)),float)/255
def bruit(h,l,px,py,g):return np.asarray(Image.fromarray((g.random((h//py+2,l//px+2))*255).astype('uint8')).resize((l,h),Image.BICUBIC),float)/255
def zone(h,l,pts):
    i=Image.new('L',(l,h),0);ImageDraw.Draw(i).polygon([tuple(p) for p in pts],fill=255);return np.asarray(i,float)/255
def etoffe(a,pts,couleur,peau,sauf=(),angle=70,plis=.2,garde=.45,graine=1,serre=3,large=26,force=1.15,reste=.08,opaque=1,ferme=9,robe=None,bord=1.2):
    h,l=a.shape[:2];z=zone(h,l,pts)
    for s in sauf:z=z*(1-zone(h,l,s))
    m=z*peau;m=np.asarray(Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.MaxFilter(ferme)).filter(ImageFilter.MinFilter(ferme)),float)/255*z
    m=flou(m,bord);y,x=np.mgrid[0:h,0:l];L=a@[.3,.59,.11];lisse=flou(L,9)*(1-garde)+flou(L,1.6)*garde;ref=np.average(lisse,weights=z*peau+1e-9)
    g=np.random.default_rng(graine);r=np.radians(angle);on=(flou(bruit(h,l,150,150,g),20)-.5)*(60 if robe is not None else 170);on2=(flou(bruit(h,l,60,60,g),8)-.5)*(14 if robe is not None else 50)
    u=x*np.cos(r)+y*np.sin(r);v=-x*np.sin(r)+y*np.cos(r)+on+on2
    def crete(lv,lu): # des plis de longueur, d'écart et de force inégaux : une crête de bruit étiré
        n=g.random((400,400));a,b=v/lv+200,u/lu+200;i0,j0=np.floor(a).astype(int),np.floor(b).astype(int);fa,fb=a-i0,b-j0;fa,fb=fa*fa*(3-2*fa),fb*fb*(3-2*fb);q=lambda i,j:n[i%400,j%400]
        w=(q(i0,j0)*(1-fb)+q(i0,j0+1)*fb)*(1-fa)+(q(i0+1,j0)*(1-fb)+q(i0+1,j0+1)*fb)*fa;return w
    n1,n2=crete(large,large*7),crete(large*.4,large*4);t=1+plis*1.5*((n1-.5)*1.6+(n2-.5)*.6)+.07*(bruit(h,l,serre,serre,g)-.5)
    if robe is not None: # les vrais plis de la robe de Dante, tournés dans le sens du corps
        th,tl=robe.shape;mi=lambda k,n:np.abs((k.astype(int)+n*40)%(2*n)-n+.5).astype(int).clip(0,n-1);t=flou(robe[mi(u*1.0+graine*97,th),mi(v*1.0+graine*61,tl)]/2,.7)*2
        t=1+(t-1)*plis*5
    c=np.asarray(couleur,float)/255;o=c[None,None]*((lisse/ref)**force*t)[...,None];o=o*(1-reste)+a*reste;m=m*opaque;return a*(1-m[...,None])+np.clip(o,0,1)*m[...,None]
def dante():
    a=np.asarray(Image.open(S+'/dante.jpg').convert('RGB'),float)/255;R,G,B=a[...,0],a[...,1],a[...,2];peau=((R>G*1.04)&(G>B*1.02)&(R>.10)).astype(float)
    q=a[560:1200,112:236]@[.3,.59,.11];q=q/flou(q,45);robe=np.clip(q/q.mean(),.45,1.6)
    MAIN=[(993,795),(1045,792),(1072,900),(1064,926),(1012,922),(998,870)]
    fond=[[(870,270),(1280,270),(1280,1010),(1120,1010),(1110,640),(1090,560),(1010,505),(880,490)]]
    for f in fond:a=etoffe(a,f,(30,20,15),peau,plis=.12,garde=.7,large=30,force=.6,reste=.16,bord=26)
    a=etoffe(a,[(1040,1055),(1125,1045),(1190,1090),(1215,1180),(1205,1215),(1100,1260),(1035,1215),(1015,1180)],(74,66,54),peau,angle=20,graine=5,robe=robe)
    # celui qui mord : une tunique brun rouge, des braies de laine
    a=etoffe(a,[(478,840),(466,930),(415,1010),(395,1090),(325,1160),(235,1230),(190,1310),(255,1345),(305,1262),(425,1192),(440,1140),(515,1058),(572,985),(640,985),(712,992),(640,1030),(596,1058),(606,1118),(690,1098),(810,1076),(890,1062),(932,1012),(936,968),(885,915),(800,870),(700,838),(640,812),(556,812)],(92,78,54),peau,angle=25,graine=2,large=30,robe=robe)
    a=etoffe(a,[(300,555),(345,525),(410,500),(470,500),(530,462),(640,448),(745,485),(775,520),(752,560),(768,600),(745,645),(706,700),(690,726),(560,775),(465,790),(436,690),(428,632),(372,642),(300,622),(288,600)],(96,44,30),peau,angle=62,graine=3,large=28,robe=robe)
    # celui qui est mordu : braies sombres, longue tunique de lin
    a=etoffe(a,[(830,1180),(1000,1190),(1045,1280),(1062,1395),(1025,1425),(930,1408),(880,1365),(790,1440),(730,1460),(620,1446),(500,1442),(425,1440),(415,1365),(560,1345),(620,1330),(700,1340),(745,1290),(790,1230)],(70,60,46),peau,angle=8,graine=4,large=28,robe=robe)
    a=etoffe(a,[(850,790),(858,752),(892,706),(896,664),(960,630),(1040,618),(1100,592),(1106,640),(1066,694),(1004,764),(1000,805),(1002,905),(1062,922),(1062,985),(1056,1065),(1048,1115),(1012,1200),(960,1262),(880,1290),(812,1250),(800,1180),(812,1105),(850,1062),(926,1014),(938,974),(884,915),(836,880),(826,840)],(74,82,88),peau,[MAIN],angle=78,graine=6,large=30,robe=robe)
    Image.fromarray((a*255).astype('uint8')).resize((1024,1284),Image.LANCZOS).save(O+'/dante.jpg',quality=91)
def chevalier():
    a=np.asarray(Image.open(S+'/chevalier.png').convert('RGB').resize((1600,1000),Image.LANCZOS),float)/255;R,G,B=a[...,0],a[...,1],a[...,2]
    peau=((R>=G*.985)&(R-G<.34)&(G>B*.8)&(a.mean(2)>.2)&~((R-G<.05)&(G-B>.13))).astype(float)
    ROSE,MAUVE,CREME,CORAIL,BLEU,JAUNE=(222,166,176),(178,152,186),(226,212,186),(214,150,126),(160,174,200),(222,198,136)
    F=[([(785,190),(860,180),(920,250),(922,290),(892,345),(775,345),(755,262),(775,215)],ROSE,60),([(462,340),(460,290),(498,258),(548,232),(566,262),(545,312)],MAUVE,40),
     ([(478,402),(545,392),(596,402),(604,600),(606,800),(520,810),(458,705),(452,600),(446,480)],MAUVE,80),([(240,482),(300,452),(334,470),(324,595),(256,595)],CREME,75),([(306,482),(345,438),(425,470),(446,560),(456,700),(430,790),(400,700),(330,610),(316,600)],CORAIL,70),
     ([(100,606),(230,616),(300,586),(352,608),(388,645),(420,720),(420,800),(385,792),(296,790),(280,730),(244,768),(190,800),(100,725)],MAUVE,65),([(180,772),(260,740),(336,768),(430,818),(485,790),(500,720),(530,690),(530,760),(482,880),(300,880),(190,850)],CREME,15),([(20,716),(130,720),(200,790),(200,856),(90,850),(70,790)],CREME,10),
     ([(716,706),(800,632),(856,636),(890,680),(905,740),(870,780),(820,840),(806,910),(768,980),(716,905),(692,800),(650,740),(700,735),(742,778),(790,736)],JAUNE,75),([(850,640),(925,620),(925,740),(880,760)],ROSE,70),([(785,484),(850,425),(905,440),(905,484),(830,494)],CREME,30),
     ([(882,288),(950,262),(1004,288),(990,360),(882,344)],BLEU,60),([(902,470),(960,415),(1000,396),(1054,436),(1090,500),(1100,604),(975,596),(955,520)],BLEU,75),([(1052,452),(1112,436),(1154,520),(1206,572),(1120,600),(1094,520)],ROSE,60),([(1112,452),(1170,405),(1245,410),(1292,490),(1276,540),(1180,548)],MAUVE,70),
     ([(1046,722),(1108,676),(1172,694),(1206,756),(1385,795),(1395,860),(1250,860),(1150,840),(1092,910),(1022,890),(1024,800)],ROSE,35),([(1330,696),(1425,686),(1435,745),(1335,750)],CORAIL,20)]
    for k,(p,c,g) in enumerate(F):a=etoffe(a,p,c,peau,angle=g,graine=k+20,plis=.17,garde=.38,large=20,force=1,reste=.2,serre=4,ferme=5)
    Image.fromarray((a*255).astype('uint8')).resize((1280,800),Image.LANCZOS).save(O+'/chevalier.jpg',quality=91)
for f in(sys.argv[2:] or['dante','chevalier']):globals()[f]()
