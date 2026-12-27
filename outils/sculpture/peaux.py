# Les skins du cerf viennent maintenant de cerf_nocturne.py ; ici, seulement ceux du Bouffon, à passer ensuite par bouffon_membres.py.
# peaux.py [noms…] : les skins des chasseurs, repeints sur le vrai modèle (modeles/monstres/cerf.glb, bouffon.glb). Mêmes maillages, mêmes articulations ; les bois du cerf changent de forme.
import sys,io,json,struct,os,numpy as np
from PIL import Image,ImageDraw
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','modeles','monstres')
def lire(n):
    b=open(f'{D}/{n}.glb','rb').read();l=struct.unpack('<I',b[12:16])[0];return json.loads(b[20:20+l]),bytearray(b[28+l:])
def ecrire(n,j,blocs):
    B=bytearray()
    for v,d in zip(j['bufferViews'],blocs):v['byteOffset']=len(B);v['byteLength']=len(d);B+=d;B+=b'\0'*(-len(B)%4)
    j['buffers']=[{'byteLength':len(B)}];t=json.dumps(j,separators=(',',':')).encode();t+=b' '*(-len(t)%4)
    open(f'{D}/{n}.glb','wb').write(struct.pack('<4sII',b'glTF',2,28+len(t)+len(B))+struct.pack('<I4s',len(t),b'JSON')+t+struct.pack('<I4s',len(B),b'BIN\0')+B)
def bruit(h,w,p,g,oct=4):
    R=np.random.default_rng(g);a=np.zeros((h,w));k=1
    for _ in range(oct):a+=k*np.asarray(Image.fromarray((R.random((max(2,h//p),max(2,w//p)))*255).astype('u1')).resize((w,h),3),float)/255;k*=.5;p=max(2,p//2)
    return (a-a.min())/(a.max()-a.min())
def pas(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def hsv(a):
    M=a.max(2);m=a.min(2);d=M-m+1e-6;r,g,b=a[...,0],a[...,1],a[...,2];h=np.where(M==r,((g-b)/d)%6,np.where(M==g,(b-r)/d+2,(r-g)/d+4))*60;return h,d/(M+1e-6),M
C=lambda x:np.array([int(x[i:i+2],16) for i in(0,2,4)])/255
def teindre(a,m,cible,base,force=1):return a*(1-m[...,None]*force)+np.clip((a@[.3,.59,.11])[...,None]/base*cible,0,1)*(m[...,None]*force)
def braise(a,m,g,couleur,p=46,large=.035): # des fentes qui rougeoient
    h,w=a.shape[:2];n=np.abs(bruit(h,w,p,g,3)-.5);f=(1-pas(0,large,n))*pas(.45,.62,bruit(h,w,190,g+1))*m;c=np.array(couleur);return a*(1-f[...,None])+(c+.25*(1-pas(0,large*.35,n))[...,None])*f[...,None]
# pelage, chemise, jean, os des bois ; vif : deuxième couleur du carreau ; peau : les bras ; bois : comment ils poussent
PEAUX={
 'cerf_cendre':dict(pelage='3a3a40',chemise='46505f',jean='2a2c33',os='34302f',peau='5b5654',braise=(.95,.36,.08),bois='casse'),
 'cerf_vert':dict(pelage='4a3524',chemise='2c7a36',jean='3b4652',os='8f7f58',peau='8a6a52',mousse=1,bois='trapu'),
 'cerf_blanc':dict(pelage='cfc9cb',chemise='6a2f93',jean='2f2b3c',os='efe9dd',peau='c9b6ae',bois='large'),
 'cerf_noel':dict(pelage='6b4426',chemise='b3202a',vif='1f6b37',jean='4a3a30',os='c79a3c',peau='9a7354',bois='droit'),
 'cerf_hante':dict(pelage='565a4c',chemise='6d4a36',jean='3a3f3a',os='a9ad92',peau='767a66',mousse=.8,trous=1,bois='tombe'),
 'cerf_demon':dict(pelage='1c1618',chemise='c4480e',jean='1b1719',os='1d1516',peau='2a1d1d',braise=(1,.3,.03),lave=1,bois='flamme'),
}
def bois(P,genre): # P : sommets de la tête ; seuls les bois bougent
    ou=np.array([.026,-.78,0]);P=P-ou;x,y,z=P.T;w=pas(.42,.72,np.abs(x))*pas(3.75,4.0,y);w=np.maximum(w,pas(4.02,4.25,y));s=np.sign(x);dx=np.abs(x)-.45;dy=y-4;o=P.copy();f=np.random.default_rng(3)
    if genre=='large':o[:,0]+=w*s*np.maximum(dx,0)*.2;o[:,1]+=w*np.maximum(dy,0)*.14
    if genre=='trapu':o[:,1]-=w*np.maximum(dy,0)*.26;o[:,0]-=w*s*np.maximum(dx,0)*.14
    if genre=='droit':o[:,1]+=w*np.maximum(dy,0)*.12;o[:,2]+=w*np.maximum(dy,0)*.18
    if genre=='tombe':o[:,1]-=w*np.maximum(dx,0)**1.3*.55;o[:,2]+=w*np.maximum(dx,0)*.12
    if genre=='flamme':o[:,1]+=w*np.maximum(dy,0)*.34;o[:,0]-=w*s*np.maximum(dy,0)**2*.16;o[:,2]+=w*np.sin(np.maximum(dy,0)*5+s)*.07
    if genre=='casse': # le bois gauche, arraché net
        k=(x<-1.02)|((x<-.5)&(y>4.62));from scipy.spatial import cKDTree as T;r=P[~k&(x<-.45)&(y>3.9)];d,n=T(r).query(P[k],10);e=T(r).query(P[k],1)[0];b=r[n].mean(1);v=P[k]-b;o[k]=b+v/(np.linalg.norm(v,axis=1,keepdims=True)+1e-6)*np.minimum(e,.10)[:,None]*f.uniform(.3,1,(k.sum(),1)) # ce qui dépasse la cassure se resserre en éclats
    return o+ou
def zone(j,V,nom,w,h): # les pixels d'une pièce, d'après son dépliage
    x=[n for n in j['nodes'] if n['name']==nom][0];q=j['meshes'][x['mesh']]['primitives'][0];A=j['accessors'];u=A[q['attributes']['TEXCOORD_0']];t=A[q['indices']]
    U=np.frombuffer(V[u['bufferView']],np.float32).reshape(-1,2)*[w,h];T=np.frombuffer(V[t['bufferView']],{5123:np.uint16,5125:np.uint32}[t['componentType']]).reshape(-1,3);m=Image.new('L',(w,h));d=ImageDraw.Draw(m)
    for a,b,c in T:d.polygon([tuple(U[a]),tuple(U[b]),tuple(U[c])],fill=255,outline=255)
    return np.asarray(m,float)/255
def cerf(nom,p):
    j,B=lire('cerf');V=[bytes(B[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]) for v in j['bufferViews']]
    for i in j['images']:
        n=i['name'];im=Image.open(io.BytesIO(V[i['bufferView']])).convert('RGB');a=np.asarray(im,float)/255;H,Wd=a.shape[:2];sortie=1024
        if n in('cerf_corps','cerf_tete','cerf_cou','cerf_pattes'):
            h,s,v=hsv(a);cloth=(np.minimum(h,360-h)<16)&(s>.52);brun=(h>8)&(h<62)&~cloth;os=(v>.42)&(s<.42)&(h>15)&(h<70)
            if n=='cerf_corps':
                brut,arme=a,zone(j,V,'Arme',Wd,H);m=cloth*1.
                if p.get('vif'):q=pas(.16,.34,v);a=teindre(a,m*(1-q),C(p['vif']),.12);a=teindre(a,m*q,C(p['chemise']),.18)
                else:a=teindre(a,m,C(p['chemise']),.19)
                a=teindre(a,(brun&(v<=.28)&(v>.05)&(s>.2))*1.,C(p['pelage']),.2,.85)
                a=teindre(a,((h>195)&(h<262)&(s>.1))*1.,C(p['jean']),.2,.85);a=teindre(a,(brun&(s>.12)&(v>.28))*1.,C(p['peau']),.42,.8)
                if p.get('lave'):a=braise(a,(brun|(v<.25))*1.,11,p['braise'],60,.02)
                bas=zone(j,V,'LowerTorso',Wd,H)*pas(.55,.4,s);a=a*(1-bas[...,None])+teindre(brut,bas,C(p['jean']),.16)*bas[...,None]
                a=a*(1-arme[...,None])+brut*arme[...,None]
                if p.get('trous'):t=pas(.66,.72,bruit(H,Wd,64,5));a=a*(1-t[...,None]*m[...,None]*.8)
            else:
                if n=='cerf_tete':
                    a=teindre(a,os*1.,C(p['os']),.62);a=teindre(a,(brun&~os)*1.,C(p['pelage']),.2)
                    if p.get('braise'):a=braise(a,os*1.,7,p['braise'],52,.05)
                    if p.get('lave'):a=braise(a,(brun&~os)*1.,9,p['braise'],70,.022)
                    if p.get('mousse'):t=pas(.5,.66,bruit(H,Wd,42,8))*os*p['mousse'];a=teindre(a,t,C('4f6b2c'),.5,.9)
                elif n=='cerf_cou':et=np.broadcast_to(np.arange(Wd)>=Wd*.76,(H,Wd))*1.;a=teindre(a,1-et,C(p['pelage']),.2);a=teindre(a,et,C(p['chemise']),.12) # les mèches, puis une bande d'étoffe
                else: # les pattes : la toile du jean est grise, le poil est brun, la peau nue et la corne restent
                    toile=(s<.33)&(h>25)&(h<75);a=teindre(a,toile*1.,C(p['jean']),.1);a=teindre(a,(brun&~toile)*1.,C(p['pelage']),.19,.9)
                    if p.get('lave'):a=braise(a,brun*1.,13,p['braise'],50,.02)
            sortie=2048 if n in('cerf_corps','cerf_tete') else 1024
        im=Image.fromarray((np.clip(a,0,1)*255).astype('u1'));im=im.resize((min(im.width,sortie),min(im.height,sortie)),1);f=io.BytesIO();im.save(f,'JPEG',quality=86);V[i['bufferView']]=f.getvalue();i['mimeType']='image/jpeg'
    f=json.load(open(f'{D}/cerf.json'))
    for x in j['nodes']:
        if x['name']=='Head':
            q=j['accessors'][j['meshes'][x['mesh']]['primitives'][0]['attributes']['POSITION']];assert not q.get('byteOffset') and not j['bufferViews'][q['bufferView']].get('byteStride')
            P=np.frombuffer(V[q['bufferView']],np.float32).reshape(-1,3);o=bois(P,p['bois']).astype(np.float32);V[q['bufferView']]=o.tobytes();lo,hi=o.min(0),o.max(0);q['min'],q['max']=lo.tolist(),hi.tolist()
            for y in f['pieces']:
                if y['n']=='Head':y['t']=(hi-lo).tolist();y['c']=((hi+lo)/2).tolist()
    for m in j['materials']:m['name']+='_'+nom
    ecrire(nom,j,V);json.dump(f,open(f'{D}/{nom}.json','w'));print(nom,os_taille(nom))
def os_taille(n):return round(os.path.getsize(f'{D}/{n}.glb')/1e6,1)
BOUFFONS={'bouffon_nuit':dict(etoffe='23407c',sombre='15182a',os='d8dbe6',or_='c9ccd6'),'bouffon_or':dict(etoffe='b8882a',sombre='2a1f12',os='f0e6cf',or_='b3202a')}
def bouffon(nom,p):
    j,B=lire('bouffon');V=[bytes(B[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']]) for v in j['bufferViews']]
    for i in j['images']:
        im=Image.open(io.BytesIO(V[i['bufferView']])).convert('RGB');c=i['name']=='bouffon_couleur'
        if c:
            a=np.asarray(im,float)/255;h,s,v=hsv(a);r=((np.minimum(h,360-h)<20)&(s>.38)&(v<.72))*1.;g=((h>25)&(h<52)&(s>.3)&(v>.45))*1.;d=((v<.34)&(r<.5))*1.
            a=teindre(a,r,C(p['etoffe']),.17);a=teindre(a,g,C(p['or_']),.6);a=teindre(a,d*pas(.06,.14,v),C(p['sombre']),.16,.8);im=Image.fromarray((np.clip(a,0,1)*255).astype('u1'))
        else:im=im.resize((1024,1024),1)
        f=io.BytesIO();im.save(f,'JPEG',quality=88);V[i['bufferView']]=f.getvalue();i['mimeType']='image/jpeg'
    for m in j['materials']:m['name']+='_'+nom
    ecrire(nom,j,V);json.dump(json.load(open(f'{D}/bouffon.json')),open(f'{D}/{nom}.json','w'));print(nom,os_taille(nom))
for n in sys.argv[1:] or [*BOUFFONS]:cerf(n,PEAUX[n]) if n in PEAUX else bouffon(n,BOUFFONS[n])
