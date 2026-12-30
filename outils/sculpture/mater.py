# Rend mats et usés les chasseurs déjà sculptés : gris, os, cuir sombre, les rouges ramenés au bordeaux séché (#8F2D2D), plus aucun brillant. La forme et les triangles ne changent pas.
# python3 mater.py <dossier des originaux> : lit cerf.glb, bouffon.glb, creature.glb et leurs skins, écrit dans modeles/monstres. À lancer une seule fois sur un modèle sorti d'un sculpteur (deux passages l'assombriraient deux fois).
import io,json,os,struct,sys
import numpy as np
from PIL import Image,ImageFilter
ICI=os.path.dirname(os.path.abspath(__file__));VERS=os.path.join(ICI,'..','..','modeles','monstres')
#          force de la couleur gardée, clarté, plafond des clairs
REGLE=dict(cerf=(.55,1.04,.70),bouffon=(.62,.80,.66),creature=(.50,.74,.58))
def couleur(im,q):
    sat,clair,haut=q;a=np.asarray(im.convert('RGB'),float)/255;L=a@np.array([.3,.59,.11]);mx,mn=a.max(-1),a.min(-1);s=(mx-mn)/(mx+1e-6)
    rouge=np.clip((a[...,0]-np.maximum(a[...,1],a[...,2]))/(mx+1e-6)*2.4-.5,0,1) # les vrais rouges
    b=L[...,None]+(a-L[...,None])*sat # presque gris
    sec=L[...,None]*np.array([1.62,.72,.70]) # le bordeaux séché, à la même clarté
    b=b*(1-rouge[...,None]*.85)+sec*rouge[...,None]*.85
    flou=np.asarray(Image.fromarray((np.clip(L,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(max(2,im.width//150))),float)/255
    b*=(1+np.clip((L-flou)*2.2,-.35,.3))[...,None] # les creux plus noirs, les arêtes usées : c'est ce relief qui se lit de loin
    n=np.random.default_rng(4).normal(0,1,(im.height//4+1,im.width//4+1));n=np.asarray(Image.fromarray(((np.clip(n,-2,2)+2)*63).astype(np.uint8)).resize(im.size,Image.BICUBIC),float)/126-1
    b*=clair*(1+.05*n)[...,None];b=np.where(b>haut*.8,haut*.8+(b-haut*.8)*.4,b)
    return Image.fromarray((np.clip(b,0,1)*255+.5).astype(np.uint8))
def mat(im):
    a=np.asarray(im.convert('RGB'),float);a[...,1]=np.clip(a[...,1]*.18+206,214,250);a[...,2]*=.12 # G : rugosité ; B : métal
    return Image.fromarray(a.astype(np.uint8))
def traiter(f,nom):
    b=open(f,'rb').read();l=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+l]);B=b[28+l:]
    role={}
    for m in j['materials']:
        p=m['pbrMetallicRoughness'];src=lambda t:j['textures'][t['index']]['source']
        if 'baseColorTexture' in p:role[src(p['baseColorTexture'])]='c'
        if 'metallicRoughnessTexture' in p:role[src(p['metallicRoughnessTexture'])]='m'
    vues=[B[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']] for v in j['bufferViews']]
    for i,im in enumerate(j['images']):
        if i in role:
            x=Image.open(io.BytesIO(vues[im['bufferView']]));o=io.BytesIO();(couleur(x,REGLE[nom.split('_')[0]]) if role[i]=='c' else mat(x)).save(o,'JPEG',quality=93,subsampling=0);vues[im['bufferView']]=o.getvalue();im['mimeType']='image/jpeg'
    N=b''
    for v,d in zip(j['bufferViews'],vues):
        N+=b'\0'*(-len(N)%4);v['byteOffset'],v['byteLength']=len(N),len(d);N+=d
    N+=b'\0'*(-len(N)%4);j['buffers'][0]['byteLength']=len(N);J=json.dumps(j,separators=(',',':')).encode();J+=b' '*(-len(J)%4)
    open(os.path.join(VERS,nom+'.glb'),'wb').write(struct.pack('<4sII',b'glTF',2,28+len(J)+len(N))+struct.pack('<I4s',len(J),b'JSON')+J+struct.pack('<I4s',len(N),b'BIN\0')+N)
if __name__=='__main__':
    for f in sorted(os.listdir(sys.argv[1])):
        if f.endswith('.glb') and f.split('.')[0].split('_')[0] in REGLE:traiter(os.path.join(sys.argv[1],f),f[:-4]);print(f)
