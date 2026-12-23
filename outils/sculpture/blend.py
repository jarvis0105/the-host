# monte les pièces dans Blender : une maille par membre, normales, allègement, puis .glb et .blend
import bpy,pickle,sys,numpy as np,bmesh,json
n=sys.argv[1];d=pickle.load(open(n+'.pkl','rb'))
bpy.ops.wm.read_factory_settings(use_empty=True)
def img(p,c=True):
    i=bpy.data.images.load(p);i.colorspace_settings.name='sRGB' if c else 'Non-Color';return i
import os
def matiere():
    m=bpy.data.materials.new('Peau_'+n);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF']
    a=t.nodes.new('ShaderNodeTexImage');a.image=img(os.path.abspath(n+'_tex.png'));t.links.new(a.outputs[0],b.inputs['Base Color'])
    a=t.nodes.new('ShaderNodeTexImage');a.image=img(os.path.abspath(n+'_nor.png'),False);q=t.nodes.new('ShaderNodeNormalMap');t.links.new(a.outputs[0],q.inputs['Color']);t.links.new(q.outputs[0],b.inputs['Normal'])
    b.inputs['Roughness'].default_value=.62
    if os.path.exists(n+'_mr.png'):
        a=t.nodes.new('ShaderNodeTexImage');a.image=img(os.path.abspath(n+'_mr.png'),False);s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(a.outputs[0],s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness']);t.links.new(s.outputs[2],b.inputs['Metallic'])
    m.use_backface_culling=False;return m
mat=matiere();G={}
def gros(V,F): # sans les éclats : tout îlot de moins d'un dixième du plus grand s'en va
    _,iv=np.unique(np.round(V,3),axis=0,return_inverse=True);iv=iv.reshape(-1);par=np.arange(iv.max()+1)
    def f(a):
        while par[a]!=a:par[a]=par[par[a]];a=par[a]
        return a
    for t in F:
        a=f(iv[t[0]]);par[f(iv[t[1]])]=a;par[f(iv[t[2]])]=a
    r=np.array([f(iv[t[0]]) for t in F]);u,c=np.unique(r,return_counts=True);bon=set(u[c>c.max()*.1]);k=np.array([x in bon for x in r]);return F[k]
def maille(nom,V,F,uv,cible):
    me=bpy.data.meshes.new(nom);me.from_pydata([(x,-z,y) for x,y,z in V],[],[tuple(map(int,f)) for f in F]);l=me.uv_layers.new(name='UVMap');vi=np.empty(len(me.loops),'i4');me.loops.foreach_get('vertex_index',vi);l.data.foreach_set('uv',np.asarray(uv)[vi].ravel().astype('f4'))
    o=bpy.data.objects.new(nom,me);bpy.context.scene.collection.objects.link(o)
    if cible:
        s=o.modifiers.new('l','SMOOTH');s.factor=.5;s.iterations=3
        k=o.modifiers.new('d','DECIMATE');k.ratio=min(1,cible/len(F))
        dg=bpy.context.evaluated_depsgraph_get();m2=bpy.data.meshes.new_from_object(o.evaluated_get(dg));o.modifiers.clear();o.data=m2
    b=bmesh.new();b.from_mesh(o.data);bmesh.ops.dissolve_degenerate(b,edges=b.edges[:],dist=1e-5);bmesh.ops.triangulate(b,faces=b.faces[:]);
    bmesh.ops.remove_doubles(b,verts=b.verts[:],dist=2e-4);bmesh.ops.recalc_face_normals(b,faces=b.faces[:]);b.to_mesh(o.data);b.free()
    o.data.shade_smooth();o.data.materials.append(mat);return o
tot=0
# repères : l'origine et trois points connus, pour retrouver l'échelle et le sens après l'import dans Roblox
for nom,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
    d['P'].append(dict(os=nom,nom=nom,V=np.array([[a*.02+p[0],b*.02+p[1],c*.02+p[2]] for a in(-1,1) for b in(-1,1) for c in(-1,1)]),F=np.array([[0,1,3],[0,3,2],[4,7,5],[4,6,7],[0,5,1],[0,4,5],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]),uv=np.full((8,2),.001),cible=None))
for p in d['P']:
    if n.startswith('cerf') and p['nom'] in('relief','bois','arc'):F=gros(np.asarray(p['V']),np.asarray(p['F']));u,k=np.unique(F,return_inverse=True);p['V'],p['uv'],p['F']=np.asarray(p['V'])[u],np.asarray(p['uv'])[u],k.reshape(-1,3)
    o=maille(p['nom'],p['V'],p['F'],p['uv'],p['cible']);G.setdefault(p['os'],[]).append(o)
for os_,L in G.items():
    c=bpy.context;[o.select_set(False) for o in c.scene.objects]
    for o in L:o.select_set(True)
    c.view_layer.objects.active=L[0]
    if len(L)>1:bpy.ops.object.join()
    o=L[0];o.name=os_;o.data.name=os_;tot+=len(o.data.polygons);print(os_,len(o.data.polygons),end=' · ')
print('\ntotal',tot)
bpy.ops.object.select_all(action='DESELECT')
for o in list(bpy.context.scene.objects):o.name='_'+o.name
R=[]
for os_,L in G.items():
    o=L[0];o.name=os_;o.data.name=os_;P_=np.array([v.co[:] for v in o.data.vertices]);a,b=P_.min(0),P_.max(0);R.append(dict(n=os_,t=[float(b[0]-a[0]),float(b[2]-a[2]),float(b[1]-a[1])],c=[float((a[0]+b[0])/2),float((a[2]+b[2])/2),-float((a[1]+b[1])/2)],tri=len(o.data.polygons)))
json.dump(dict(pieces=R,yeux=d['yeux'],joints=d['joints'],coul=d['coul'],ray=d['ray']),open(n+'.json','w'))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(n+'.blend'))
bpy.ops.export_scene.gltf(filepath=os.path.abspath(n+'.glb'),export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False);print('glb',round(os.path.getsize(n+'.glb')/1e6,2),'Mo')
