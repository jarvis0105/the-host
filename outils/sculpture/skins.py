# les skins du cerf : le même maillage, l'atlas repeint (chemise et pelage repérés par leur teinte)
import numpy as np,pickle,sys,shutil,colorsys
from PIL import Image,ImageFilter
T=np.asarray(Image.open('cerf_tex.png').convert('RGB')).astype('f4')/255;d=pickle.load(open('cerf.pkl','rb'));H,W=T.shape[:2]
def zone(noms):
    m=Image.new('L',(W,H));from PIL import ImageDraw;q=ImageDraw.Draw(m)
    for p in d['P']:
        if p['nom'] in noms:
            uv=np.asarray(p['uv']);P=np.stack([uv[:,0]*W,(1-uv[:,1])*H if FLIP else uv[:,1]*H],-1)
            for f in p['F']:q.polygon([tuple(P[i]) for i in f],fill=255)
    return np.asarray(m.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.5))).astype('f4')/255
FLIP=True
mx,mn=T.max(-1),T.min(-1);sat=(mx-mn)/np.maximum(mx,1e-3);R,G,B=T[...,0],T[...,1],T[...,2]
rouge=np.clip((R-np.maximum(G,B)-.055)/.10,0,1)*np.clip((sat-.30)/.18,0,1);noms=sorted({p['nom'] for p in d['P']});print(noms)
Z=zone({'tete','oreille'});AV=np.clip(zone({'encolure'})+.6*zone({'LeftLowerArm','RightLowerArm'}),0,1);rouge=rouge*(1-Z);P=np.clip(Z+AV,0,1)
L=T@np.array([.3,.59,.11],'f4')
def teint(c,ref,g=1.):
    c=np.array(c,'f4')/255;return np.clip((L/ref)[...,None]**g*c,0,1)
SK={'cerf_cendre':((112,110,124),(52,60,86)),'cerf_vert':(None,(30,74,44)),'cerf_blanc':((222,216,224),(74,38,98)),'cerf_noel':((136,94,62),(26,74,50)),'cerf_hante':((86,92,68),(88,60,44)),'cerf_demon':((44,32,34),(154,56,20))}
ref=float((L*rouge).sum()/rouge.sum());rp=float((L*P).sum()/max(P.sum(),1));print('chemise',ref,'pelage',rp)
Image.fromarray((np.stack([rouge,Z,AV],-1)*255).astype('uint8')).resize((900,900)).save('masque.jpg')
for n,(poil,chem) in SK.items():
    t=T*(1-rouge[...,None])+teint(chem,ref*1.05,1.1)*rouge[...,None]
    if poil:q=(P*(1-rouge))[...,None]*.86;t=t*(1-q)+teint(poil,rp*1.25,.9)*q
    if n=='cerf_hante': # la mousse a pris les bois
        r=np.random.default_rng(4).random((64,64)).astype('f4');b=np.asarray(Image.fromarray((r*255).astype('uint8')).resize((W,H),Image.BICUBIC)).astype('f4')/255
        q=(zone({'bois','oreille'})*np.clip((b-.38)/.2,0,1))[...,None]*.85;t=t*(1-q)+np.clip((L/.2)[...,None]*np.array([.20,.30,.10],'f4'),0,1)*q
    Image.fromarray((np.clip(t,0,1)*255).astype('uint8')).save(n+'_tex.png');shutil.copy('cerf_nor.png',n+'_nor.png')
    e=dict(d);e['coul']={'cerf_demon':(1,.12,.02),'cerf_hante':(.7,1,.85),'cerf_blanc':(.75,.4,1)}.get(n,d['coul']);pickle.dump(e,open(n+'.pkl','wb'))
