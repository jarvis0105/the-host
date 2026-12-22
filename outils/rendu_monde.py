# blender -b -P rendu_monde.py -- sortie.png fichier.json[,...] ex,ey,ez cx,cy,cz [focale] [eevee] [ambiance]
import bpy,json,sys,math,mathutils as mu
a=sys.argv[sys.argv.index('--')+1:];out,fs,e,c=a[:4];foc=float(a[4]) if len(a)>4 else 22;ee='eevee' in a;ouvre='coupe' in a
for x in list(bpy.data.objects):bpy.data.objects.remove(x)
S=bpy.context.scene;K=mu.Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
def prend(f,**k):
    f(**k);o=bpy.context.object;bpy.ops.object.transform_apply(rotation=True);m=o.data;bpy.data.objects.remove(o);return m
cube=prend(bpy.ops.mesh.primitive_cube_add,size=1);cyl=prend(bpy.ops.mesh.primitive_cylinder_add,radius=.5,depth=1,vertices=20,rotation=(0,math.pi/2,0));sph=prend(bpy.ops.mesh.primitive_uv_sphere_add,radius=.5,segments=14,ring_count=8)
w=bpy.data.meshes.new('w');w.from_pydata([(-.5,-.5,-.5),(.5,-.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)],[],[(0,1,3,2),(2,3,5,4),(0,4,5,1),(0,2,4),(1,5,3)])
mats={};VITE='vite' in a or 'pres' in a
VEINE={'CeramicTiles':(1.5,1.5,.1),'Wood':(.12,3.2,.5),'WoodPlanks':(.12,2.6,.45),'CorrodedMetal':(1.1,1.1,1.1),'Metal':(.5,2,.18),'DiamondPlate':(3,3,.3),'Mud':(.45,.45,.6),'Ground':(1.2,1.2,.6),'LeafyGrass':(1.8,1.8,.8),'Grass':(1.6,1.6,.7),'Slate':(.8,.8,.55),'Rock':(.8,.8,.6),'Concrete':(1.4,1.4,.25),'Cobblestone':(.9,.9,.5),'Brick':(.9,.9,.35),'Fabric':(5,5,.22),'Leather':(3,3,.25),'Cardboard':(.3,2.5,.2),'Plaster':(1.2,1.2,.12),'Asphalt':(2,2,.3),'Marble':(.35,.35,.25),'Carpet':(7,7,.3)}
def mat(c,neon,m='',axe=0,trav=1):
    k=(tuple(round(v,2) for v in c),neon,m if ee else '',axe if ee else 0,trav if ee else 0)
    if k in mats:return mats[k]
    t=mats[k]=bpy.data.materials.new('m');l=[v**2.2 for v in c];t.diffuse_color=(*l,1)
    if not ee:return t
    t.use_nodes=True;N=t.node_tree.nodes;Lk=t.node_tree.links.new;b=N['Principled BSDF'];b.inputs['Base Color'].default_value=(*l,1);b.inputs['Roughness'].default_value=.12 if m=='Glass' else .5 if 'Metal' in m else .85
    if neon:b.inputs['Emission Color'].default_value=(*l,1);b.inputs['Emission Strength'].default_value=1.6 if max(c)-min(c)<.62 else .55;return t
    if m not in VEINE or VITE:return t
    a,q,f=VEINE[m];tc=N.new('ShaderNodeTexCoord');mp=N.new('ShaderNodeMapping');sc=[q]*3;sc[axe]=a;mp.inputs['Scale'].default_value=sc
    oi=N.new('ShaderNodeObjectInfo');Lk(tc.outputs['Object'],mp.inputs['Vector']);cb=N.new('ShaderNodeCombineXYZ');mm=N.new('ShaderNodeMath');mm.operation='MULTIPLY';mm.inputs[1].default_value=40;Lk(oi.outputs['Random'],mm.inputs[0]);[Lk(mm.outputs[0],cb.inputs[z]) for z in range(3)];Lk(cb.outputs[0],mp.inputs['Location'])
    n=N.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=1;n.inputs['Detail'].default_value=6;n.inputs['Roughness'].default_value=.65;Lk(mp.outputs[0],n.inputs['Vector'])
    r=N.new('ShaderNodeMapRange');r.inputs['From Min'].default_value=.3;r.inputs['From Max'].default_value=.7;r.inputs['To Min'].default_value=1-f;r.inputs['To Max'].default_value=1+f*.5;Lk(n.outputs[0],r.inputs['Value']);v=r.outputs[0]
    if m=='WoodPlanks':
        sp=N.new('ShaderNodeSeparateXYZ');Lk(tc.outputs['Object'],sp.inputs[0]);d=N.new('ShaderNodeMath');d.operation='PINGPONG';d.inputs[1].default_value=.55;Lk(sp.outputs[trav],d.inputs[0]);g=N.new('ShaderNodeMapRange');g.inputs['From Min'].default_value=.0;g.inputs['From Max'].default_value=.07;g.inputs['To Min'].default_value=.3;Lk(d.outputs[0],g.inputs['Value']);x=N.new('ShaderNodeMath');x.operation='MULTIPLY';Lk(v,x.inputs[0]);Lk(g.outputs[0],x.inputs[1]);v=x.outputs[0]
    if m=='CeramicTiles':
        sp=N.new('ShaderNodeSeparateXYZ');Lk(tc.outputs['Object'],sp.inputs[0])
        for q in {axe,trav}:
            d=N.new('ShaderNodeMath');d.operation='PINGPONG';d.inputs[1].default_value=.6;Lk(sp.outputs[q],d.inputs[0]);g=N.new('ShaderNodeMapRange');g.inputs['From Max'].default_value=.05;g.inputs['To Min'].default_value=.45;Lk(d.outputs[0],g.inputs['Value']);x=N.new('ShaderNodeMath');x.operation='MULTIPLY';Lk(v,x.inputs[0]);Lk(g.outputs[0],x.inputs[1]);v=x.outputs[0]
    h=N.new('ShaderNodeVectorMath');h.operation='SCALE';h.inputs[0].default_value=l
    if m=='CorrodedMetal':
        mx=N.new('ShaderNodeMix');mx.data_type='VECTOR';rp=N.new('ShaderNodeMapRange');rp.inputs['From Min'].default_value=.48;rp.inputs['From Max'].default_value=.6;Lk(n.outputs[0],rp.inputs['Value']);Lk(rp.outputs[0],mx.inputs['Factor']);mx.inputs[4].default_value=l;mx.inputs[5].default_value=(.16,.062,.026);Lk(mx.outputs[1],h.inputs[0])
    Lk(v,h.inputs['Scale']);Lk(h.outputs[0],b.inputs['Base Color']);bp=N.new('ShaderNodeBump');bp.inputs['Strength'].default_value=.35;bp.inputs['Distance'].default_value=.12;Lk(v,bp.inputs['Height']);Lk(bp.outputs[0],b.inputs['Normal'])
    return t
L=mu.Vector(eval('('+e+')'));cache={}
P=[p for f in fs.split(',') for p in json.load(open(f,encoding='utf-8'))]
if 'vite' in a: # vue large : rien derrière la caméra, ni les petites choses à l'intérieur de la maison
    ey=mu.Vector(eval('('+e+')'));vd=(mu.Vector(eval('('+c+')'))-ey).normalized();P=[p for p in P if (mu.Vector(p['p'])-ey).dot(vd)>-6 and (p['p'][2]>90 or max(p['s'])>2 and (p['p'][2]>52 or p['p'][1]>24))]
if 'pres' in a: # une seule pièce : bien plus rapide
    ct=eval('('+c+')');P=[p for p in P if all(abs(p['p'][i]-ct[i])-max(p['s'])/2<R for i,R in (((0,34),(1,17),(2,26)) if 'grand' in a else ((0,20),(1,14),(2,20))))]
for p in P:
    if ouvre and p['p'][1]>float(a[a.index('coupe')+1]):continue
    fantome=p['tr']>.6
    if fantome and not p.get('txt'):continue
    r=p['r'];M=mu.Matrix(((r[0],r[1],r[2],p['p'][0]),(r[3],r[4],r[5],p['p'][1]),(r[6],r[7],r[8],p['p'][2]),(0,0,0,1)))
    neon=p['m']=='Neon';z=p['s'];o3=sorted(range(3),key=lambda q:-z[q]);k=(p['f'],p['w'],tuple(round(v,2) for v in p['c']),p['m'],tuple(round(v,1) for v in z))
    if k not in cache:
        me=(w if p['w'] else {'Cylinder':cyl,'Ball':sph}.get(p['f'],cube)).copy();me.materials.clear();me.materials.append(mat(p['c'],neon,p['m'],o3[0],o3[1]));me.transform(mu.Matrix.Diagonal((*z,1)));cache[k]=me
    if not fantome:
        o=bpy.data.objects.new('p',cache[k]);S.collection.objects.link(o);o.matrix_world=K@M
    if p.get('txt'):
        cu=bpy.data.curves.new('t','FONT');cu.body=p['txt'];cu.align_x=cu.align_y='CENTER';n=p['txt'].split('\n');cu.size=min(p['s'][1]*.8/len(n),p['s'][0]*1.7/max(map(len,n)))
        o=bpy.data.objects.new('t',cu);S.collection.objects.link(o);o.matrix_world=K@M@mu.Matrix.Translation((0,0,p['s'][2]/2+.05));cu.materials.append(mat(p['tc'],False))
    if ee and p.get('l'):
        d=bpy.data.lights.new('l','POINT');d.energy=p['l'][0]**2*p['l'][1]*(9 if 'dedans' in a else 6);d.color=[v**2.2 for v in p['l'][2]];d.use_shadow=False;d.shadow_soft_size=.4;d.use_custom_distance=True;d.cutoff_distance=p['l'][0]*1.3;o=bpy.data.objects.new('l',d);S.collection.objects.link(o);o.matrix_world=K@M@mu.Matrix.Translation((0,0,0))
if 'terre' in a: # le terrain du hub
    for cc,z,y,m in (((.36,.31,.27),(118,.2,100),-.1,'Mud'),((.24,.29,.23),(400,.2,300),-.25,'Grass')):
        me=cube.copy();me.materials.clear();me.transform(mu.Matrix.Diagonal((*z,1)));me.materials.append(mat(cc,False,m));o=bpy.data.objects.new('sol',me);S.collection.objects.link(o);o.matrix_world=K@mu.Matrix.Translation((0,y,141))
    d=bpy.data.lights.new('lune','SUN');d.energy=.55;d.color=(.72,.68,1);d.angle=.12;o=bpy.data.objects.new('lune',d);S.collection.objects.link(o);o.rotation_euler=(.7,.35,.4)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));S.collection.objects.link(cam);S.camera=cam;cam.data.lens=foc;cam.data.clip_end=900
A=K.to_3x3()@L;B=K.to_3x3()@mu.Vector(eval('('+c+')'));cam.location=A;cam.rotation_euler=(B-A).to_track_quat('-Z','Y').to_euler()
S.render.resolution_x,S.render.resolution_y=(960,540) if 'pres' in a or 'vite' in a else (1200,675);S.view_settings.view_transform='AgX' if 'dedans' not in a else 'Standard'
wd=bpy.data.worlds.new('w');S.world=wd;wd.use_nodes=True;wd.node_tree.nodes['Background'].inputs[0].default_value=(.016,.015,.055,1) if 'dedans' not in a else (.03,.022,.045,1);wd.node_tree.nodes['Background'].inputs[1].default_value=1
if ee:
    S.render.engine='BLENDER_EEVEE';S.eevee.taa_render_samples=8 if 'pres' in a or 'vite' in a else 24;S.view_settings.exposure=.9 if 'dedans' in a else .75
else:
    S.render.engine='BLENDER_WORKBENCH';d=S.display.shading;d.light='STUDIO';d.color_type='MATERIAL';d.show_cavity=True;d.show_shadows=True;S.view_settings.exposure=1
S.render.filepath=out;bpy.ops.render.render(write_still=True)
