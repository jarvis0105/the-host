# patine.py [lot…] : repeint les images d'un lot déjà fait (modeles/<lot>/<lot>.glb) : rouges en bordeaux, bois assombris, verts et bleus éteints, crasse au bas des murs et des meubles, motifs adoucis, et le tour de chaque case de l'atlas rempli (plus de coutures).
# À lancer juste après l'étape « lot » de meubles, manoir, chateau, decor ou signature : elle repart des couleurs vives. Un lot déjà repeint est refusé (marque « patine » dans le fichier).
import json,struct,sys,io,os
import numpy as np
from PIL import Image,ImageFilter
ICI=os.path.dirname(os.path.abspath(__file__));MODELES=os.path.join(ICI,'..','..','modeles')
def tsv(a):
    h=np.asarray(Image.fromarray((a*255).astype('uint8')).convert('HSV')).astype('f')/255;return h[...,0]*360,h[...,1],h[...,2]
def rgb(h,s,v):
    return np.asarray(Image.fromarray((np.stack([(h%360)/360,s.clip(0,1),v.clip(0,1)],-1)*255).astype('uint8'),'HSV').convert('RGB')).astype('f')/255
def bruit(n,m,graine,grain): # taches douces, de 0 à 1
    r=np.random.default_rng(graine).random((grain,grain));i=Image.fromarray((r*255).astype('uint8')).resize((m,n),Image.BICUBIC);return np.asarray(i).astype('f')/255
def bande(h,a,b,d=12): # 1 entre a et b degrés, fondu sur d
    x=np.abs((h-(a+b)/2+180)%360-180);return ((b-a)/2+d-x).clip(0,d)/d
def commun(a): # la règle générale
    h,s,v=tsv(a);c=(s/.3).clip(0,1)
    rouge=bande(h,-22,12,6)*c;bois=bande(h,20,42,7)*c;or_=bande(h,46,66,5)*c;vert=bande(h,78,185,10)*c;bleu=bande(h,196,262,10)*c
    h=np.where(rouge>.5,356,h)
    return rgb(h,s*(1-.3*rouge-.24*bois-.35*or_-.6*vert-.5*bleu),v*(.92-.32*rouge-.24*bois-.2*or_-.36*vert-.26*bleu))
def ton(teinte,sat,force,fond=0): # une seule teinte, en gardant le dessin
    def f(a):
        h,s,v=tsv(a);return rgb(np.full_like(h,teinte),np.full_like(s,sat)*(.7+.6*s),fond+v*force)
    return f
def dalles(a): # le damier devient une pierre usée, encore humide : on devine les carreaux, on ne les compte plus
    v=a.mean(-1);n,m=v.shape;t=bruit(n,m,5,9)*.6+bruit(n,m,6,40)*.4
    w=.15+v*.13+(t-.5)*.11-.05*(t>.62);return rgb(np.full_like(v,222),np.full_like(v,.13),w)
def damas(a):
    h,s,v=tsv(a);o=bande(h,28,60,8)*(s>.3);return rgb(np.where(o>.5,36,357),s*np.where(o>.5,.5,.52),v*np.where(o>.5,.42,.5))
def noir(a):
    h,s,v=tsv(a);return rgb(h,s*.45,v*.62+.03)
def terni(s_,v_): 
    def f(a):
        h,s,v=tsv(a);return rgb(h,s*s_,v*v_)
    return f
PROPRE={'canape_vert':ton(58,.3,.52),'porte':ton(20,.52,.52),'papier_bleu':ton(44,.24,.5),'papier_bleu_linteau':ton(44,.24,.5),'enduit_creme':terni(.95,.6),'enduit_creme_linteau':terni(.95,.6),'enduit':ton(62,.16,.72),
 'lambris_creme':ton(26,.46,.34),'lambris':terni(.8,.72),'sol_damier':dalles,'sol_noir':noir,'mur_damas':damas,'mur_damas_linteau':damas,'mur_blond':terni(.6,.62),'mur_blond_linteau':terni(.6,.62),'arcature_blonde':terni(.6,.66),
 'pilier_blond':terni(.6,.68),'croisee_blonde':terni(.6,.62),'sol_dalles':terni(.55,.58),'mur_gris':terni(.8,.72),'mur_gris_linteau':terni(.8,.72),'pilier_noir':noir,'lampe':terni(.8,.8),'applique_abat':terni(.8,.82),
 'chemin_royal':lambda a:commun(a)*.86,'chemin_nuit':lambda a:commun(a)*.8,'tapis':lambda a:commun(a)*.86,'tapis_rosace':lambda a:commun(a)*.8,'torche':lambda a:a,'candelabre':terni(.9,.85)}
def doux(f,c=.72,s_=.82): # un motif trop contrasté : on resserre les valeurs autour de leur moyenne, on le devine encore
    def g(a):
        a=f(a);m=a.reshape(-1,3).mean(0);a=m+(a-m)*c;l=a.mean(-1,keepdims=True);return l+(a-l)*s_
    return g
def calme(f,s_=.72,v_=1.): # cuirs et bois qui viraient à l'orange sous les lampes
    def g(a):
        a=f(a);l=a.mean(-1,keepdims=True);return (l+(a-l)*s_)*v_
    return g
for q,c in(('tapis',.72),('tapis_rosace',.62),('chemin_royal',.66),('chemin_nuit',.68),('mur_damas',.62),('mur_damas_linteau',.62),('sol_damier',.8),('sol_noir',.72)):PROPRE[q]=doux(PROPRE[q],c)
PROPRE['onde']=lambda a:a
PROPRE['placard']=terni(.9,1.25)
for q in('canape','fauteuil','canape_vert','table_basse','commode','lit','chaise_bois','table','buffet','bureau','poteau','balustrade_bois'):PROPRE[q]=calme(PROPRE.get(q,commun))
SECS={'enduit','papier_bleu','enduit_creme','mur_gris','mur_blond','mur_damas','tapis','tapis_rosace','chemin_royal','chemin_nuit','sol_damier','sol_dalles','sol_noir','parquet','lampe','lampe_banquier','livres_pile','torche','applique_abat','applique_bois','croisee_grise','croisee_blonde'}
class Lot:
    def __init__(s,f):
        b=open(f,'rb').read();n=struct.unpack('<I',b[12:16])[0];s.j=json.loads(b[20:20+n]);s.b=b[28+n:]
    def vue(s,i): v=s.j['bufferViews'][i];o=v.get('byteOffset',0);return s.b[o:o+v['byteLength']]
    def tab(s,i):
        a=s.j['accessors'][i];t={5121:'u1',5123:'u2',5125:'u4',5126:'f4'}[a['componentType']];k={'SCALAR':1,'VEC2':2,'VEC3':3}[a['type']];v=s.j['bufferViews'][a['bufferView']]
        o=v.get('byteOffset',0)+a.get('byteOffset',0);assert v.get('byteStride') in(None,np.dtype(t).itemsize*k);return np.frombuffer(s.b,t,a['count']*k,o).reshape(-1,k)
    def ecrire(s,f,neuves):
        out=b''
        for k,v in enumerate(s.j['bufferViews']):
            d=neuves[k] if k in neuves else s.vue(k);out+=b'\0'*(-len(out)%4);v['byteOffset']=len(out);v['byteLength']=len(d);out+=d
        out+=b'\0'*(-len(out)%4);s.j['buffers']=[{'byteLength':len(out)}];t=json.dumps(s.j,separators=(',',':')).encode();t+=b' '*(-len(t)%4)
        open(f,'wb').write(b'glTF'+struct.pack('<II',2,28+len(t)+len(out))+struct.pack('<I',len(t))+b'JSON'+t+struct.pack('<I',len(out))+b'BIN\0'+out)
def hauteurs(lot,prim,n): # la hauteur, en studs au-dessus du pied, de chaque point de l'image ; l'infini là où rien n'est peint
    P=lot.tab(prim['attributes']['POSITION']);U=lot.tab(prim['attributes']['TEXCOORD_0'])*n;I=lot.tab(prim['indices']).reshape(-1,3);H=np.full((n,n),1e9,'f');y=P[:,1]-P[:,1].min();haut=y.max()
    for t in I:
        if y[t].min()>1.6: continue
        a,b,c=U[t];x0,y0=np.floor(U[t].min(0)).astype(int)-1;x1,y1=np.ceil(U[t].max(0)).astype(int)+2;x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,n),min(y1,n);D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(D)<1e-6 or x1<=x0 or y1<=y0: continue
        X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5);u=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D;w=((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/D
        k=(u>-.03)&(w>-.03)&(u+w<1.03);z=y[t[0]]+u*(y[t[1]]-y[t[0]])+w*(y[t[2]]-y[t[0]]);R=H[y0:y1,x0:x1];R[k]=np.minimum(R[k],z[k])
    return H,haut
def border(lot,prims,n,images): # le tour de chaque case prend la couleur de son bord : vu de loin, plus de couture noire ou claire. Rend None pour une image qui se répète.
    from scipy.ndimage import distance_transform_edt
    C=np.zeros((n,n),bool)
    for p in prims:
        U=lot.tab(p['attributes']['TEXCOORD_0'])
        if U.max()>1.002 or U.min()<-.002:return None
        U=U*n;I=lot.tab(p['indices']).reshape(-1,3)
        for t in I:
            a,b,c=U[t];x0,y0=np.maximum(np.floor(U[t].min(0)).astype(int),0);x1,y1=np.minimum(np.ceil(U[t].max(0)).astype(int)+1,n);D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
            if abs(D)<1e-9 or x1<=x0 or y1<=y0:continue
            X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5);u=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D;w=((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/D;C[y0:y1,x0:x1]|=(u>=-1e-6)&(w>=-1e-6)&(u+w<=1+1e-6)
    if C.mean()>.985 or not C.any():return None
    i=distance_transform_edt(~C,return_distances=False,return_indices=True);return [q[i[0],i[1]] if q.shape[0]==n else q for q in images]
# Le relief des grandes surfaces (murs, sols), déduit de leur image : { force du creux, rugosité là où c'est sombre, là où c'est clair }. Pierre humide : les creux luisent.
RELIEF={'enduit':(1.6,.95,.86),'enduit_creme':(1.6,.95,.86),'papier_bleu':(1.1,.92,.8),'mur_gris':(3.4,.5,.86),'mur_blond':(3.4,.62,.9),'mur_damas':(1.4,.95,.78),'parquet':(2.2,.8,.5),'sol_damier':(1.8,.24,.52),'sol_dalles':(3,.4,.74),'sol_noir':(1.6,.3,.46)}
def relief(a,q):
    v=a.mean(-1);v=(v-v.min())/max(1e-6,np.ptp(v));dx=(np.roll(v,-1,1)-np.roll(v,1,1))*q[0];dy=(np.roll(v,-1,0)-np.roll(v,1,0))*q[0];l=np.sqrt(dx*dx+dy*dy+1);nor=np.stack([-dx/l,dy/l,1/l],-1)*.5+.5
    r=q[1]+(q[2]-q[1])*np.clip((v-np.percentile(v,5))/(np.percentile(v,95)-np.percentile(v,5)+1e-6),0,1);return nor,np.stack([np.ones_like(r),r,np.zeros_like(r)],-1)
def main(nom):
    f=os.path.join(MODELES,nom,nom+'.glb');lot=Lot(f);j=lot.j;ex=j['asset'].setdefault('extras',{})
    if ex.get('patine'): print('DEJA REPEINT',nom,': refaire le lot d’abord');return
    prims={}
    for m in j['meshes']:
        for p in m['primitives']:
            if 'material' in p: prims.setdefault(p['material'],[]).append(p)
    neuves={};faits=0
    for k,m in enumerate(j['materials']):
        court=m['name'].split('_',1)[1]
        tel=nom=='props' and court not in('banniere','marche') # le reste de ce lot sert au hall : couleurs gardées, bords remplis
        i=j['images'][j['textures'][m['pbrMetallicRoughness']['baseColorTexture']['index']]['source']]
        a=np.asarray(Image.open(io.BytesIO(lot.vue(i['bufferView']))).convert('RGB')).astype('f')/255;n=a.shape[0];a=a if tel else PROPRE.get(court,commun)(a)
        if not tel and court not in SECS and court.replace('_linteau','') not in SECS and a.shape[0]==a.shape[1]:
            for p in prims.get(k,[]):
                H,haut=hauteurs(lot,p,n);t=bruit(n,n,3,24)*.6+bruit(n,n,4,90)*.4;bas=min(1.5,haut*.4)
                g=((1-H/bas).clip(0,1)**.8*(.35+.9*t)).clip(0,.8)[...,None];a=a*(1-g)+np.array([.105,.09,.075])*g # humidité et poussière qui remontent du sol
        lots=[(i['bufferView'],a.clip(0,1)*255)]
        for t in(m['pbrMetallicRoughness'].get('metallicRoughnessTexture'),m.get('normalTexture')):
            if t:v=j['images'][j['textures'][t['index']]['source']]['bufferView'];lots.append((v,np.asarray(Image.open(io.BytesIO(lot.vue(v))).convert('RGB')).astype('f')))
        bords=border(lot,prims.get(k,[]),n,[q for _,q in lots]) if a.shape[0]==a.shape[1] and prims.get(k) else None;faits+=bords is not None
        for (v,q),b in zip(lots,bords or[q for _,q in lots]):
            if b is q and v!=i['bufferView']:continue
            if v==i['bufferView'] and court.replace('_linteau','') in RELIEF and 'normalTexture' not in m:
                for q_,x in zip(('n','mr'),relief(b/255,RELIEF[court.replace('_linteau','')])):
                    o=io.BytesIO();Image.fromarray((x*255).astype('uint8')).save(o,'JPEG',quality=91,subsampling=0);j['bufferViews'].append({'buffer':0});neuves[len(j['bufferViews'])-1]=o.getvalue()
                    j['images'].append({'mimeType':'image/jpeg','name':court+'_'+q_,'bufferView':len(j['bufferViews'])-1});j['textures'].append({'source':len(j['images'])-1,**({'sampler':0} if j.get('samplers') else {})});t_={'index':len(j['textures'])-1}
                    if q_=='n':m['normalTexture']=t_
                    else:m['pbrMetallicRoughness'].update(metallicRoughnessTexture=t_,metallicFactor=1,roughnessFactor=1)
            o=io.BytesIO();Image.fromarray(b.round().astype('uint8')).save(o,'JPEG',quality=91,subsampling=0);neuves[v]=o.getvalue()
    ex['patine']=1;lot.ecrire(f,neuves);print('REPEINT',nom,len(neuves),'images,',faits,'planches bordées,',os.path.getsize(f)//1024,'Ko')
for x in sys.argv[1:] or['meubles','manoir','chateau','decor','signature','props']: main(x)
