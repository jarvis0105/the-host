# decoupe_meshy.py cerf dossier_travail dossier_greffe sortie : le modèle à os devient les morceaux du jeu (mêmes noms que sort.py), debout et droit, avec la mâchoire et le palais sculptés par cerf.py (GREFFE=1, couleurs « meshy »)
import bpy,sys,os,math,json,pickle,numpy as np,bmesh
from mathutils import Vector,Matrix
from scipy.spatial import cKDTree
n,D,GR,OUT=sys.argv[1:5]
bpy.ops.wm.open_mainfile(filepath=D+'/meshy/%s_rig.blend'%n);A=bpy.data.objects['Squelette'];o=bpy.data.objects['Corps'];PB=A.pose.bones
def maj():bpy.context.view_layer.update()
def vise(nom,v):
    b=PB[nom];M=(b.tail-b.head).normalized().rotation_difference(Vector(v).normalized()).to_matrix().to_4x4();tourne_(b,M)
def tourne_(b,M):h=b.head.copy();b.matrix=Matrix.Translation(h)@M@Matrix.Translation(-h)@b.matrix;maj()
X=lambda a:Matrix.Rotation(math.radians(a),4,'X')
# au repos dans le jeu : droit, bras le long du corps, jambes verticales, la hache à l'horizontale devant lui
Y=lambda a:Matrix.Rotation(math.radians(a),4,'Y');tourne_(PB['UpperTorso'],Y(-7)@X(-17));tourne_(PB['Neck'],Y(7)@X(9))
for c,s in(('Right',-1),('Left',1)):
    vise(c+'UpperArm',(.20*s,0,-1));vise(c+'LowerArm',(.07*s,-.06,-1));vise(c+'UpperLeg',(.09*s,0,-1));vise(c+'LowerLeg',(.03*s,.0,-1));vise(c+'Foot',(.05*s,-1,-.42))
vise('LeftHand',(0,-.1,-1));b=PB['Hache'];M=(b.tail-b.head).normalized().rotation_difference(Vector((0,-1,0))).to_matrix().to_4x4();tourne_(PB['RightHand'],M)
e=o.evaluated_get(bpy.context.evaluated_depsgraph_get());me=e.data;V=np.array([v.co for v in me.vertices]);N=np.array([v.normal for v in me.vertices]);me.calc_loop_triangles();T=np.array([t.loops[:] for t in me.loop_triangles]);LV=np.empty(len(me.loops),'i4');me.loops.foreach_get('vertex_index',LV);UV=np.empty(len(me.loops)*2,'f4');me.uv_layers.active.data.foreach_get('uv',UV);UV=UV.reshape(-1,2)
noms=[g.name for g in o.vertex_groups];L=np.load(D+'/meshy/%s_L.npy'%n);VERS={'Neck':'Head','Hache':'Arme'};P_=[VERS.get(k,k) for k in noms]
H=7.83;ech=H/1.898;cx,cy=PB['LowerTorso'].head.x,PB['LowerTorso'].head.y-.01;corps=~np.isin(L,[noms.index('Hache')]);bas=V[corps,2].min()
jeu=lambda p:np.stack([-(p[...,0]-cx)*ech,(p[...,2]-bas)*ech-3.64,(p[...,1]-cy)*ech],-1)
G=jeu(V);Gn=np.stack([-N[:,0],N[:,2],N[:,1]],-1)
nom_=np.array([sorted(set(P_)).index(P_[l]) for l in L]);NP=sorted(set(P_));TV=LV[T];tl=np.array([np.bincount(x,minlength=len(NP)).argmax() for x in nom_[TV]])
MO=[]  # (membre, V, N, uv par coin, F, matière)
for i,k in enumerate(NP):
    moi=tl==i;mv=np.unique(TV[moi]);bord=np.intersect1d(mv,np.unique(TV[~moi]));d=np.full(len(V),9.);kd=cKDTree(G[bord]) if len(bord) else None
    if kd:d=kd.query(G)[0]
    ext=(~moi)&(d[TV].max(1)<(.10 if k in('Arme','UpperTorso') else .20))  # le morceau déborde chez son voisin, un peu rentré : pas de trou quand l'articulation plie
    if k!='Head' and k!='Arme':ext&=tl!=NP.index('Arme') if 'Arme' in NP else True
    G2=G-Gn*np.minimum(.010+.20*d,.06)[:,None]*(d<9)[:,None]
    f1=TV[moi];f2=TV[ext];u=np.unique(f2) if len(f2) else np.array([],int);re=np.full(len(V),-1);re[mv]=np.arange(len(mv));r2=np.full(len(V),-1);r2[bord]=re[bord];q=u[r2[u]<0];r2[q]=len(mv)+np.arange(len(q))
    Vk=np.concatenate([G[mv],G2[q]]);Nk=np.concatenate([Gn[mv],Gn[q]]);Fk=np.concatenate([re[f1],r2[f2]]) if len(f2) else re[f1];Uk=np.concatenate([UV[T[moi]],UV[T[ext]]]) if len(f2) else UV[T[moi]]
    # le bouchon au bout
    b=bmesh.new();vs=[b.verts.new(p) for p in Vk];b.verts.ensure_lookup_table();b.verts.index_update();uvv={};peau=[]
    for f,u3 in zip(Fk,Uk):
        for a,t in zip(f,u3):uvv.setdefault(int(a),t)
        try:peau.append(b.faces.new([vs[a] for a in f]))
        except ValueError:pass
    br=[x for x in b.edges if x.is_boundary];r=bmesh.ops.holes_fill(b,edges=br,sides=0)['faces'];r=bmesh.ops.triangulate(b,faces=r)['faces'];bmesh.ops.recalc_face_normals(b,faces=b.faces);b.normal_update();sens=sum((1 if f.normal.dot(Vector(Nk[f.verts[0].index]))>0 else -1) for f in peau);Fc=np.array([[v.index for v in f.verts][::1 if sens>0 else -1] for f in r],int).reshape(-1,3);b.free()  # tout retourner d'un coup est possible : on compare à la peau
    if len(Fc):  # ses propres points, pour qu'il ait ses propres normales
        W=Vk[Fc];nf=np.cross(W[:,1]-W[:,0],W[:,2]-W[:,0]);nf/=np.linalg.norm(nf,axis=1)[:,None]+1e-12;Uk=np.concatenate([Uk,np.array([[uvv.get(int(a),(0,0)) for a in f] for f in Fc])]);Fk=np.concatenate([Fk,len(Vk)+np.arange(len(Fc)*3).reshape(-1,3)]);Vk=np.concatenate([Vk,W.reshape(-1,3)]);Nk=np.concatenate([Nk,np.repeat(nf,3,0)])
    MO.append((k,Vk,Nk,Uk,Fk,0))
# la greffe : mâchoire et palais
sys.path[:0]=[GR];os.environ['GREFFE']='1';import importlib;os.chdir(GR);C=importlib.import_module('cerf');MT=PB['Head'].matrix@A.data.bones['Head'].matrix_local.inverted();ECH=1.35
def pose(p,brut,a):  # du repère de la mâchoire sculptée à la tête du modèle
    q=(np.asarray(p)-C.JC)@C.RJ*ECH/ech;a=math.radians(a);W=np.stack([-q[...,0],-(math.cos(a)*q[...,2])-math.sin(a)*q[...,1],-math.sin(a)*q[...,2]+math.cos(a)*q[...,1]],-1)
    return W+(np.array(brut) if brut else 0)
HI=(.094,.0,.462);mt=np.array(MT)
for d in pickle.load(open('cerf_m.pkl','rb')):
    a=25 if d['nom']=='Machoire' else 18.5;W=pose(d['V'],HI,a);W=W@mt[:3,:3].T+mt[:3,3];Vk=jeu(W);w=pose(d['N']+C.JC,None,a)@mt[:3,:3].T;Nk=np.stack([-w[:,0],w[:,2],w[:,1]],-1);Nk/=np.linalg.norm(Nk,axis=1)[:,None]+1e-9;MO.append((d['nom'],Vk,Nk,d['uv'][d['T']],d['L'][d['T']],1))
pt=lambda p:[float(x) for x in jeu(np.array(MT@Vector(p)))];os_=lambda b:[float(x) for x in jeu(np.array(PB[b].head))]
y1,y2=pt((.0413,-.1715,.5690)),pt((.1505,-.1625,.5625));yeux=[y1,y2] if y1[0]>0 else [y2,y1]
if yeux[0][0]<0:yeux=yeux[::-1]
J={'machoire':pt(HI),'taille':os_('UpperTorso'),'cou':os_('Neck')};J['taille'][0]=0.
for a,b in(('epaule','UpperArm'),('coude','LowerArm'),('poignet','Hand'),('hanche','UpperLeg'),('genou','LowerLeg'),('cheville','Foot')):J[a+'D'],J[a+'G']=os_('Right'+b),os_('Left'+b)
im=bpy.data.images[0];im.filepath_raw=OUT+'/%s_meshy_tex.png'%n;im.file_format='PNG';im.save()
bpy.ops.wm.read_factory_settings(use_empty=True)
def mat(nom,tex,nor=None,mr=None):
    m=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.78;m.use_backface_culling=False
    def im(p,c):x=t.nodes.new('ShaderNodeTexImage');x.image=bpy.data.images.load(os.path.abspath(p));x.image.colorspace_settings.name='sRGB' if c else 'Non-Color';return x.outputs[0]
    t.links.new(im(tex,1),b.inputs['Base Color'])
    if nor:q=t.nodes.new('ShaderNodeNormalMap');t.links.new(im(nor,0),q.inputs['Color']);t.links.new(q.outputs[0],b.inputs['Normal'])
    if mr:s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(im(mr,0),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness']);t.links.new(s.outputs[2],b.inputs['Metallic'])
    return m
MA=[mat('Peau',OUT+'/%s_meshy_tex.png'%n),mat('Gueule','meshy_tex.png','cerf_nor.png','cerf_mr.png')]
for nom,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0)),('RepOeilD',yeux[0]),('RepOeilG',yeux[1])):
    v=np.array([[a*.02+p[0],b_*.02+p[1],c*.02+p[2]] for a in(-1,1) for b_ in(-1,1) for c in(-1,1)]);f=np.array([[0,1,3],[0,3,2],[4,7,5],[4,6,7],[0,5,1],[0,4,5],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]);MO.append((nom,v,v,np.full((12,3,2),.001),f,0))
Rj=[];tot=0
for k,Vk,Nk,Uk,Fk,m in MO:
    x=bpy.data.meshes.new(k);x.from_pydata([(float(a),float(-c),float(b)) for a,b,c in Vk],[],Fk.tolist());x.uv_layers.new(name='UVMap').data.foreach_set('uv',Uk.astype('f4').ravel());x.materials.append(MA[m]);x.shade_smooth()
    if not k.startswith('Rep'):x.normals_split_custom_set([(float(a),float(-c),float(b)) for a,b,c in Nk[Fk].reshape(-1,3)])
    bpy.context.scene.collection.objects.link(bpy.data.objects.new(k,x));tot+=len(Fk);a,z=Vk.min(0),Vk.max(0);Rj.append(dict(n=k,t=[float(q) for q in z-a],c=[float(q) for q in(a+z)/2],tri=len(Fk)))
json.dump(dict(pieces=Rj,yeux=yeux,joints=J,coul=[1,.07,.02],ray=.034),open(OUT+'/%s.json'%n,'w'));pickle.dump(dict(P=[],yeux=yeux,joints=J,coul=[1,.07,.02],ray=.034),open(OUT+'/%s.pkl'%n,'wb'))
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/%s.blend'%n);bpy.ops.export_scene.gltf(filepath=OUT+'/%s.glb'%n,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False)
sys.path.append(os.path.dirname(os.path.abspath(__file__)));import endroit;print('retournés',endroit.retourner(OUT+'/%s.glb'%n));print('DECOUPE',tot,{r['n']:r['tri'] for r in Rj if r['n'][:3]!='Rep'})
