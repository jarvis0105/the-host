# creature_ecorchee_jeu.py : python creature_ecorchee_jeu.py <dossier> jeu|pose : le fichier 3D de la Créature écorchée.
#   pose : d'une seule pièce, bras écartés, gueule ouverte, pour la regarder dans n'importe quel lecteur (creature_ecorchee_pose.glb).
#   jeu  : au repos, une pièce par membre au nom de Roblox et cinq visages (creature.glb, creature.json), même format que modeles/monstres. Imprime la ligne STATURES.creature.
# Chaque pièce est taillée dans le même corps continu : au repos, aucune couture ne se voit.
import bpy,sys,os,json,math,time,numpy as np
from multiprocessing import Pool
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import endroit
import creature_ecorchee as C
from creature_ecorchee import V,F,nor,uni,inter
from creature_ecorchee_peau import peindre
OUT,MODE=sys.argv[1],sys.argv[2];JEU=MODE=='jeu';ble=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1);t0=time.time();dit=lambda *a:print(*a,round(time.time()-t0),'s',flush=True)
Z=(0,0,1);X=(1,0,0);APOSE={'brasD':[(Z,24)],'brasG':[(Z,-24)],'avantD':[(Z,6),(X,8)],'avantG':[(Z,-6),(X,8)],'cuisseD':[(Z,5)],'cuisseG':[(Z,-5)],'piedD':[(Z,-4)],'piedG':[(Z,4)],'bouche':1.}
# ---- la pièce d'un os : le corps entier, là où cet os passe
def piece(P,pose,T,quoi):
    m,L=C.corps(P,pose,T,True);q,part=quoi;m=inter(.008,m,L[q]-.018)
    if part:s=1 if part=='haut' else -1;h=s*(C.TAILLE[1]-.10-P[:,1]);m=np.maximum(m+(.006*C.ss(-.02,.03,h) if s<0 else 0),np.minimum(h-.07,np.linalg.norm(P-C.TAILLE+V(0,.1,0),axis=1)-.20)) # les deux moitiés se recouvrent sous le nombril
    return m
C.CHAMPS['piece']=piece
NOMS=dict(bras='UpperArm',avant='LowerArm',main='Hand',cuisse='UpperLeg',tibia='LowerLeg',pied='Foot');TRI=dict(bras=1500,avant=1300,main=2300,cuisse=1500,tibia=1200,pied=1700)
VIS={'Head':0.,'Quart':.25,'Mi':.5,'Trois':.75,'Cri':1.}
L=[] # nom, champ, argument, pose, boîte, finesse, triangles, atlas
te=((-.42,2.25,-1.25),(.42,4.02,.05));gu=((-.32,2.55,-1.15),(.32,3.65,-.45))
def visage(nom,o,pose,b,g):
    L.append((nom,'yeux',None,pose,g,.0075,340,'tete'))
    if o>.05:L.append((nom,'dents',None,pose,g,.0045,1300,'tete'));L.append((nom,'gencives',None,pose,g,.0070,620,'tete'))
if JEU:
    for n,o in VIS.items():p=dict(bouche=o);L.append((n,'piece',('tete',0),p,te,.0092,5600,'tete'));visage(n,o,p,te,gu)
    p=dict(bouche=0.);b=C.BOITES['tronc'];L+=[('UpperTorso','piece',('tronc','haut'),p,((-.95,.5,-.6),(.95,3.0,.5)),.0135,7600,'corps'),('LowerTorso','piece',('tronc','bas'),p,((-.6,-.08,-.4),(.6,1.05,.45)),.0125,2300,'corps')]
    for n,r in NOMS.items():
        for c,cote,s in(('D','Right',1),('G','Left',-1)):lo,hi=(np.array(k,float) for k in C.BOITES[n]);L.append((cote+r,'piece',(n+c,0),p,(lo,hi) if s>0 else (np.array([-hi[0],lo[1],lo[2]]),np.array([-lo[0],hi[1],hi[2]])),.011,TRI[n],'corps'))
else:L.append(('Creature','corps',None,APOSE,((-3.0,-4.45,-1.7),(3.0,4.05,1.4)),.0098,90000,'corps'));visage('Creature',1.,APOSE,te,gu)
def maigrir(v,t,c):
    m=bpy.data.meshes.new('m');m.vertices.add(len(v));m.vertices.foreach_set('co',v.ravel());m.loops.add(t.size);m.loops.foreach_set('vertex_index',t.ravel());m.polygons.add(len(t));m.polygons.foreach_set('loop_start',np.arange(0,t.size,3,dtype='i4'));m.update(calc_edges=True)
    o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,c/len(t));e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();r=np.array([x.co for x in e.vertices],F),np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o);return r
def champ(ch,P,pose,arg): # la distance, sur quatre coeurs
    C._J=(ch,pose,C.monter(pose))+((arg,) if arg else ())
    with Pool(4) as po:return np.concatenate(po.map(C._bout,np.array_split(P.astype(F),16)))
def pente(ch,P,pose,arg,e):d=champ(ch,P,pose,arg);return d,nor(np.stack([champ(ch,P+V(*(np.eye(3)[i]*e)),pose,arg)-d for i in range(3)],1))
bpy.ops.wm.read_factory_settings(use_empty=True);A=[]
# mailler() ne connaît pas l'argument d'une pièce : une version du champ par pièce
for i,(n,ch,arg,pose,b,pas,c,at) in enumerate(L):
    k=ch if arg is None else 'p%d'%i
    if arg is not None:C.CHAMPS[k]=lambda P,po,T,arg=arg:piece(P,po,T,arg)
    v,t=C.mailler(k,pose,b[0],b[1],pas)
    if JEU and ch=='piece': # rien que le plus gros morceau : pas de miettes
        from scipy.sparse import coo_matrix
        from scipy.sparse.csgraph import connected_components
        _,l=connected_components(coo_matrix((np.ones(len(t)*2),(np.r_[t[:,0],t[:,1]],np.r_[t[:,1],t[:,2]])),(len(v),len(v))));g=np.argmax(np.bincount(l));t=t[l[t[:,0]]==g];u,j=np.unique(t,return_inverse=True);v,t=v[u],j.reshape(-1,3)
    v,t=maigrir(v,t,c);d,nn=pente(ch if arg is None else k,v,pose,None,pas*.7);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (g*nn[t[:,0]]).sum()<0:t=t[:,::-1]
    A.append(dict(nom=n,ch=ch,k=k,pose=pose,v=v,t=t,n=nn,at=at))
dit('formes',sum(len(a['t']) for a in A))
def deplier(L,ang,marge):
    d=0;vv,ff=[],[]
    for i,a in enumerate(L):vv.append(a['v']+V(0,0,6*i));ff.append(a['t']+d);d+=len(a['v'])
    vv,ff=np.concatenate(vv),np.concatenate(ff);me=bpy.data.meshes.new('a');me.from_pydata(vv.tolist(),[],ff.tolist());b=bpy.data.objects.new('a',me);bpy.context.scene.collection.objects.link(b);bpy.ops.object.select_all(action='DESELECT');bpy.context.view_layer.objects.active=b;b.select_set(True);me.uv_layers.new(name='UVMap')
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(ang),island_margin=marge,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT');u=np.empty(len(me.loops)*2,F);me.uv_layers[0].data.foreach_get('uv',u);bpy.data.objects.remove(b);u=u.reshape(-1,3,2);return (u-u.min((0,1)))/(u.max((0,1))-u.min((0,1))).max()*.994+.003
def etaler(uv,T):
    pris=np.zeros((T,T),'i2');face=np.full((T,T),-1,'i4');B=np.zeros((T,T,3),F);q=uv*T-.5
    for i,(a,b,c) in enumerate(q):
        x0,y0=np.floor(np.minimum(np.minimum(a,b),c)-1).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(a,b),c)+1).astype(int);x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,T-1),min(y1,T-1);D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(D)<1e-9 or x1<x0 or y1<y0:continue
        Q,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));l1=((Q-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D;l2=((b[0]-a[0])*(Y-a[1])-(Q-a[0])*(b[1]-a[1]))/D;l0=1-l1-l2;e=1.5/math.sqrt(abs(D));mi=np.minimum(np.minimum(l0,l1),l2);S=face[y0:y1+1,x0:x1+1];ok=(mi>-e)&((mi>=0)|(S<0));S[ok]=i;pris[y0:y1+1,x0:x1+1]+=mi>1e-3;B[y0:y1+1,x0:x1+1][ok]=np.stack([l0,l1,l2],-1)[ok]
    return face,B,int((pris>1).sum())
TE={}
for at in('tete','corps'):
    G=[a for a in A if a['at']==at];T=2048 if JEU or at=='tete' else 4096;best=None
    for ang in(66,56,46):
        uv=deplier(G,ang,.0022);f,B,k=etaler(uv,T)
        if best is None or k<best[0]*.6:best=(k,uv,f,B)
        if k<60:break
    k,uv,f,B=best;dit(at,'texels pris deux fois',k);im=np.full((T,T,3),.05,F);ru=np.full((T,T),.8,F);rel=np.zeros((T,T,3),F)+V(.5,.5,1);i0=0
    for a in G:
        t=a['t'];nt=len(t);m=(f>=i0)&(f<i0+nt);fi=f[m]-i0;U3=uv[i0:i0+nt];i0+=nt;w=B[m][:,:,None];p=(a['v'][t][fi]*w).sum(1).astype(F);nl=nor((a['n'][t][fi]*w).sum(1))
        ch='corps' if a['ch']=='piece' else a['k'];d=champ(ch,p,a['pose'],None);p=p-nl*np.clip(d,-.02,.02)[:,None];_,n2=pente(ch,p,a['pose'],None,.0035);loin=(n2*nl).sum(1)<.25;n2[loin]=nl[loin] # la vraie peau est là : on y lit la couleur et le relief
        c,r=peindre('corps' if a['ch']=='piece' else a['ch'],p,None,a['pose'],C.monter(a['pose']),n2);im[m]=np.clip(c,0,1)**(1/2.2);ru[m]=r
        Q=a['v'][t];e1,e2=Q[:,1]-Q[:,0],Q[:,2]-Q[:,0];u1,u2=U3[:,1]-U3[:,0],U3[:,2]-U3[:,0];dd=u1[:,0]*u2[:,1]-u2[:,0]*u1[:,1];dd=np.where(abs(dd)<1e-12,1e-12,dd);Tg=(e1*u2[:,1:2]-e2*u1[:,1:2])/dd[:,None];Bt=(e2*u1[:,0:1]-e1*u2[:,0:1])/dd[:,None];T_=Tg[fi];T_=nor(T_-(T_*nl).sum(1)[:,None]*nl);B_=np.cross(nl,T_);B_*=np.sign((B_*Bt[fi]).sum(1))[:,None];rel[m]=np.stack([(n2*T_).sum(1),(n2*B_).sum(1),(n2*nl).sum(1)],1)*.5+.5;a['u']=U3
    from scipy.ndimage import distance_transform_edt as edt;ii=tuple(edt(f<0,return_distances=False,return_indices=True));TE[at]=(im[ii],rel[ii],ru[ii]);dit(at,'peint')
# ---- écrire
bpy.ops.wm.read_factory_settings(use_empty=True)
def tx(nom,a,lin=False):h,w=a.shape[:2];i=bpy.data.images.new(nom,w,h);i.colorspace_settings.name='Non-Color' if lin else 'sRGB';i.pixels.foreach_set(np.concatenate([np.clip(a,0,1),np.ones((h,w,1))],2).astype(F).ravel());i.pack();return i
def matiere(nom,c,r,ro):
    m=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];q=lambda i:(lambda n:(setattr(n,'image',i),n.outputs[0])[1])(t.nodes.new('ShaderNodeTexImage'))
    t.links.new(q(c),b.inputs['Base Color']);n=t.nodes.new('ShaderNodeNormalMap');t.links.new(q(r),n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal']);s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(q(ro),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness']);return m
M={k:matiere('Crea_'+k,tx('creature_'+k,a),tx('creature_'+k+'_r',r,1),tx('creature_'+k+'_m',np.stack([0*u,u,0*u],-1),1)) for k,(a,r,u) in TE.items()};R={}
for a in A:R.setdefault(a['nom'] if JEU else a['nom']+'_'+a['at'],(a['at'],[]))[1].append((a['v'],a['t'],a['n'][a['t']],a['u']))
BRI=C.mon(C.OEIL+V(-.01,-.008,C.RO-.012))
if JEU:
    h=.006;q=np.array([(a,b,d) for a in(-h,h) for b in(-h,h) for d in(-h,h)]);t=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]);g=nor(np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]));t=np.where(((g*q[t].mean(1)).sum(1)>0)[:,None],t,t[:,::-1]);g=np.repeat(nor(q[t].mean(1))[:,None],3,1)
    for n,o in(('RepOeilD',BRI),('RepOeilG',BRI*V(-1,1,1)),('RepO',V(0,0,0)),('RepX',V(1,0,0)),('RepY',V(0,1,0))):R[n]=('corps',[(q+o,t,g,np.zeros((12,3,2))+.5)])
J=dict(pieces=[],ray=.0075,coul=[.92,.96,1])
for nom,(at,G) in R.items():
    d=0;a_,b_,c_,e_=[],[],[],[]
    for v,t,n,u in G:a_.append(v);b_.append(np.asarray(t)+d);c_.append(n);e_.append(u);d+=len(v)
    v,t,n,u=(np.concatenate(x) for x in(a_,b_,c_,e_));uu,i=np.unique(t,return_inverse=True);v=v[uu];t=i.reshape(-1,3)
    e=bpy.data.meshes.new(nom);e.from_pydata(ble(v).tolist(),[],t.tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(u,F).ravel());e.polygons.foreach_set('use_smooth',[True]*len(t));e.normals_split_custom_set(ble(np.asarray(n).reshape(-1,3)).tolist());e.materials.append(M[at]);e.validate();o=bpy.data.objects.new(nom,e);bpy.context.scene.collection.objects.link(o);a,b=v.min(0),v.max(0);J['pieces'].append(dict(n=nom,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)))
f=OUT+('/creature.glb' if JEU else '/creature_ecorchee_pose.glb')
bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False)
if JEU:J['pieces'].sort(key=lambda r:r['n']);J['yeux']=[(BRI*V(y,1,1)).tolist() for y in(1,-1)];json.dump(J,open(OUT+'/creature.json','w'));print('retournés',endroit.retourner(f))
dit('triangles',sum(r['tri'] for r in J['pieces']),{r['n']:r['tri'] for r in J['pieces'] if r['tri']>1400},os.path.getsize(f)//1024,'Ko')
if JEU:Tt=lambda p:'V(%s)'%', '.join('%g'%round(float(x),3) for x in p);mem=lambda s:', '.join(Tt(q*V(s,1,1)) for q in(C.EPAULE,C.COUDE,C.POIGNET,C.HANCHE,C.GENOU,C.CHEVILLE));print('STATURE creature = { Waist = %s, Neck = %s, Left = { %s }, Right = { %s },\n\t\tyeux = { %s, %s }, rayon = 0.0075, couleur = rgb(235, 245, 255) },'%(Tt(C.TAILLE),Tt(C.COU),mem(-1),mem(1),Tt(BRI),Tt(BRI*V(-1,1,1))))
