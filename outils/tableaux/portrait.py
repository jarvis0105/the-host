# portrait.py modele.glb sortie.png [sens angle yeux distance descente] : le buste d'un chasseur, éclairé comme un vieux portrait ; peindre.py en fait une huile. Il faut Python avec bpy.
# yeux : « x,y,z,rayon,r,v,b;… », les mêmes repères que STATURES (Catalogue.luau). Bouffon : 1 12 ; cerf : 1 24 "0.33,2.853,-1.684,0.05,1,.1,.04;-0.277,2.853,-1.684,0.05,1,.1,.04" 8.6 .28 ;
# Créature : 1 -16 "0.09,3.498,-1.008,0.012,.9,.95,1;-0.09,3.498,-1.008,0.012,.9,.95,1" 5.6 .3
import bpy,math,sys
from mathutils import Vector
f,o=sys.argv[1:3];bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=f)
for x in list(bpy.data.objects):
    if x.type!='MESH':continue
    n=x.name.split('.')[0]
    if n in('Quart','Mi','Trois','Cri','Arme') or n.startswith('Rep'):bpy.data.objects.remove(x)
    else:print(n,[round(v,2) for v in x.dimensions],[round(v,2) for v in (sum((x.matrix_world@Vector(c) for c in x.bound_box),Vector())/8)])
H=[x for x in bpy.data.objects if x.type=='MESH' and x.name.startswith('Head')][0];P=[H.matrix_world@Vector(c) for c in H.bound_box];c=sum(P,Vector())/8;t=max(p.z for p in P)-min(p.z for p in P)
S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=40;S.cycles.use_denoising=False;S.render.resolution_x,S.render.resolution_y=700,900;S.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;b=w.node_tree.nodes['Background'].inputs;b[0].default_value=(.02,.016,.014,1);b[1].default_value=1
front=float(sys.argv[3]) if len(sys.argv)>3 else -1;a=math.radians(float(sys.argv[4]) if len(sys.argv)>4 else 14)
vis=c+Vector((0,0,-t*float(sys.argv[7] if len(sys.argv)>7 else .3)));dr=Vector((math.sin(a),front*math.cos(a),0));cote=Vector((dr.y,-dr.x,0))
bpy.ops.mesh.primitive_plane_add(size=40,location=vis-dr*3.2);p=bpy.context.object;p.rotation_euler=dr.to_track_quat('Z','Y').to_euler();m=bpy.data.materials.new('f');m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.085,.05,.032,1);p.data.materials.append(m)
def L(pos,e,col,r):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.color=col;l.size=r;q=bpy.data.objects.new('l',l);q.location=pos;S.collection.objects.link(q);q.rotation_euler=(vis-q.location).to_track_quat('-Z','Y').to_euler()
L(vis+dr*3.4+cote*3.4+Vector((0,0,2.8)),300,(1,.8,.55),1.1);L(vis-dr*2+cote*-3.2+Vector((0,0,1.4)),90,(.7,.5,.4),1);L(vis+dr*5-cote*2,24,(1,.8,.6),3)
for q in(sys.argv[5].split(';') if len(sys.argv)>5 else []):
    x,y,z,r,cr,cv,cb=[float(v) for v in q.split(',')];bpy.ops.mesh.primitive_uv_sphere_add(radius=r,location=(x,-z,y));m=bpy.data.materials.new('o');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=(0,0,0,1);b.inputs['Emission Color'].default_value=(cr,cv,cb,1);b.inputs['Emission Strength'].default_value=5;bpy.context.object.data.materials.append(m)
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));S.collection.objects.link(cam);S.camera=cam;cam.data.lens=62;cam.location=vis+dr*float(sys.argv[6] if len(sys.argv)>6 else t*3.7)+Vector((0,0,t*.1));cam.rotation_euler=(vis-cam.location).to_track_quat('-Z','Y').to_euler();S.render.filepath=o;bpy.ops.render.render(write_still=True)
