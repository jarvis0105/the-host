# sort.py nom [skin] : une maille par membre, repères, matière, .glb .json .blend .pkl (même forme que l'ancien outil, photo.py et trio.py les lisent)
import sys,importlib,pickle,json,os
import numpy as np,bpy
n=sys.argv[1];sk=sys.argv[2] if len(sys.argv)>2 else n;M=importlib.import_module(n);M.PIECES=[p for p in M.PIECES if p.nom in os.environ.get('SEUL',p.nom).split(',')];D=pickle.load(open(n+'_m.pkl','rb'));bpy.ops.wm.read_factory_settings(use_empty=True)
def img(p,c):
    i=bpy.data.images.load(os.path.abspath(p));i.colorspace_settings.name='sRGB' if c else 'Non-Color';return i
m=bpy.data.materials.new('Peau_'+sk);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF']
def noeud(p,c):a=t.nodes.new('ShaderNodeTexImage');a.image=img(p,c);return a.outputs[0]
t.links.new(noeud(sk+'_tex.png',True),b.inputs['Base Color']);q=t.nodes.new('ShaderNodeNormalMap');t.links.new(noeud(n+'_nor.png',False),q.inputs['Color']);t.links.new(q.outputs[0],b.inputs['Normal'])
s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(noeud(n+'_mr.png',False),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness']);t.links.new(s.outputs[2],b.inputs['Metallic']);m.use_backface_culling=False
G={}
def ajoute(os_,V,N,L,T,uv,mi):
    V=V*[-1,1,1] if mi else V;N=N*[-1,1,1] if mi else N;T=T[:,::-1] if mi else T;G.setdefault(os_,[]).append((V,N,L,T,uv))
for p,d in zip(M.PIECES,D):
    dec=np.array(getattr(M,'DECAL',{}).get(p.nom,(0,0,0)));d['V']=d['V']+dec  # sculpté à sa place d'origine, posé plus loin
    if not getattr(p,'gauche',False):ajoute(p.os,d['V'],d['N'],d['L'],d['T'],d['uv'],False)
    if p.miroir:ajoute(p.miroir,d['V'],d['N'],d['L'],d['T'],d['uv'],True)
for nom,o in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0)),('RepOeilD',M.YEUX[0]),('RepOeilG',M.YEUX[1])):  # l'origine, deux axes, et la place des yeux
    V=np.array([[a*.02+o[0],b_*.02+o[1],c*.02+o[2]] for a in(-1,1) for b_ in(-1,1) for c in(-1,1)]);T=np.array([[0,1,3],[0,3,2],[4,7,5],[4,6,7],[0,5,1],[0,4,5],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]);G[nom]=[(V,V,np.arange(8),T,np.full((8,2),.001))]
R=[];tot=0
for os_,L in G.items():
    Vs,Fs,Us,Ns=[],[],[],[];k=0
    for V,N,l,T,uv in L:Vs.append(V);Fs.append(l[T]+k);Us.append(uv[T].reshape(-1,2));Ns.append(N[l[T]].reshape(-1,3));k+=len(V)
    V=np.concatenate(Vs);F=np.concatenate(Fs);U=np.concatenate(Us);N=np.concatenate(Ns);me=bpy.data.meshes.new(os_);me.from_pydata([(float(x),float(-z),float(y)) for x,y,z in V],[],F.tolist());me.uv_layers.new(name='UVMap').data.foreach_set('uv',U.astype('f4').ravel());me.materials.append(m);me.shade_smooth()
    if not os_.startswith('Rep'):me.normals_split_custom_set([(float(x),float(-z),float(y)) for x,y,z in N])
    o=bpy.data.objects.new(os_,me);bpy.context.scene.collection.objects.link(o);tot+=len(F);a,z=V.min(0),V.max(0);R.append(dict(n=os_,t=[float(x) for x in z-a],c=[float(x) for x in (a+z)/2],tri=len(F)))
C=getattr(M,'YEUX_SKIN',{}).get(sk,M.COUL);yeux=[[float(x) for x in y] for y in M.YEUX]
json.dump(dict(pieces=R,yeux=yeux,joints=M.JOINTS,coul=C,ray=M.RAY),open(sk+'.json','w'));pickle.dump(dict(P=[],yeux=yeux,joints=M.JOINTS,coul=C,ray=M.RAY),open(sk+'.pkl','wb'))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(sk+'.blend'));bpy.ops.export_scene.gltf(filepath=os.path.abspath(sk+'.glb'),export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False);print('\n'+sk,'triangles',tot,'glb %.2f Mo'%(os.path.getsize(sk+'.glb')/1e6))
sys.path.append(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'));import endroit;print('à l\'endroit :',len(endroit.retourner(os.path.abspath(sk+'.glb'))),'morceaux')  # Roblox cache l'envers des faces
