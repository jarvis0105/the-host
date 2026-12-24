# portrait.py corps.blend sortie.png angle,hauteur_visée,distance,focale [l h] [sans fond] : un chasseur sculpté, éclairé comme un vieux portrait. Lancer depuis le dossier des .blend (outils/sculpture).
import bpy,sys,math,mathutils,os,pickle
n,out=sys.argv[1],os.path.abspath(sys.argv[2]);a,h,dist,foc=[float(x) for x in sys.argv[3].split(',')];W,H=(int(sys.argv[4]),int(sys.argv[5])) if len(sys.argv)>5 else (620,800);nu=len(sys.argv)>6
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(n+'.blend'));s=bpy.context.scene;d=pickle.load(open(n+'.pkl','rb'))
[bpy.data.objects.remove(bpy.data.objects[x]) for x in os.environ.get('SANS','').split() if x in bpy.data.objects]
s.render.engine='CYCLES';s.cycles.samples=24;s.cycles.use_denoising=True;s.cycles.max_bounces=3;s.render.resolution_x,s.render.resolution_y=W,H;s.render.threads_mode='FIXED';s.render.threads=2;s.view_settings.view_transform='Standard';s.render.film_transparent=nu
w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;b=w.node_tree.nodes['Background'].inputs;b[0].default_value=(.02,.015,.012,1);b[1].default_value=1
em=bpy.data.materials.new('oeil');em.use_nodes=True;b=em.node_tree.nodes['Principled BSDF'];b.inputs[0].default_value=(0,0,0,1);b.inputs['Emission Color'].default_value=(*d.get('coul',(1,1,1)),1);b.inputs['Emission Strength'].default_value=float(os.environ.get('YEUX','.7'))
for y in d['yeux']:
    bpy.ops.mesh.primitive_uv_sphere_add(radius=d.get('ray',.028),location=(y[0],-y[2],y[1]));bpy.context.object.data.materials.append(em)
t=math.radians(a);dr=mathutils.Vector((math.sin(t),math.cos(t),0));cote=mathutils.Vector((dr.y,-dr.x,0));vis=mathutils.Vector((0,0,h))
if not nu:
    bpy.ops.mesh.primitive_plane_add(size=30,location=-dr*3+vis);p=bpy.context.object;p.rotation_euler=dr.to_track_quat('Z','Y').to_euler();m=bpy.data.materials.new('f');m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.10,.062,.036,1);p.data.materials.append(m)
def lampe(pos,e,col,r):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.color=col;l.size=r;o=bpy.data.objects.new('l',l);o.location=pos;s.collection.objects.link(o);o.rotation_euler=(vis-o.location).to_track_quat('-Z','Y').to_euler()
lampe(vis+dr*3.4+cote*3.6+mathutils.Vector((0,0,3)),260,(1,.8,.55),1.1);lampe(vis-dr*2+cote*-3.4+mathutils.Vector((0,0,1.4)),60,(.6,.7,1),1);lampe(vis+dr*5-cote*2,22,(1,.8,.6),3)
cam=bpy.data.cameras.new('c');cam.lens=foc;co=bpy.data.objects.new('c',cam);s.collection.objects.link(co);s.camera=co;co.location=vis+dr*dist+mathutils.Vector((0,0,.15));co.rotation_euler=(vis-co.location).to_track_quat('-Z','Y').to_euler()
s.render.image_settings.color_mode='RGBA' if nu else 'RGB';s.render.filepath=out;bpy.ops.render.render(write_still=True)
