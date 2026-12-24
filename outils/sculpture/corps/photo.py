# photo.py nom sortie largeur hauteur echantillons  vue…   vue = angle,hauteur_visée,distance[,focale,hauteur_oeil]  (angle 0 = de face)
import bpy,sys,math,mathutils,os,pickle
n,out,W,H,E=sys.argv[1],sys.argv[2],int(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5])
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(n+'.blend'));s=bpy.context.scene;[bpy.data.objects.remove(bpy.data.objects[x]) for x in os.environ.get('SANS','').split() if x in bpy.data.objects];d=pickle.load(open(n+'.pkl','rb'))
s.render.engine='CYCLES';s.cycles.samples=E;s.cycles.use_denoising=True;s.cycles.max_bounces=3;s.render.resolution_x,s.render.resolution_y=W,H;s.render.threads_mode='FIXED';s.render.threads=2;s.view_settings.view_transform='AgX' if 0 else 'Standard'
w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.16,.16,.17,1);w.node_tree.nodes['Background'].inputs[1].default_value=1
em=bpy.data.materials.new('oeil');em.use_nodes=True;b=em.node_tree.nodes['Principled BSDF'];c=d.get('coul',(1,1,1));b.inputs[0].default_value=(0,0,0,1);b.inputs['Roughness'].default_value=.9;b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=1.3
for y in d['yeux']:
    bpy.ops.mesh.primitive_uv_sphere_add(radius=d.get('ray',.028),location=(y[0],-y[2],y[1]));bpy.context.object.data.materials.append(em)
bpy.ops.mesh.primitive_plane_add(size=60,location=(0,0,-3.64));p=bpy.data.materials.new('sol');p.use_nodes=True;p.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(.06,.06,.065,1);bpy.context.object.data.materials.append(p)
cam=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cam);s.collection.objects.link(co);s.camera=co;L=[]
def lampe(pos,e,col,r):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.color=col;l.size=r;o=bpy.data.objects.new('l',l);o.location=pos;s.collection.objects.link(o);return o
lp=[lampe((0,0,0),1300,(1,.93,.82),2.5),lampe((0,0,0),500,(.6,.72,1),2)]
from PIL import Image
for i,v in enumerate(sys.argv[6:]):
    v=[float(x) for x in v.split(',')];a=math.radians(v[0]);h,dist=v[1],v[2];cam.lens=v[3] if len(v)>3 else 60;ho=v[4] if len(v)>4 else h+.4
    dr=mathutils.Vector((math.sin(a),math.cos(a),0));co.location=dr*dist+mathutils.Vector((0,0,ho));vis=mathutils.Vector((0,0,h));co.rotation_euler=(vis-co.location).to_track_quat('-Z','Y').to_euler()
    cote=mathutils.Vector((dr.y,-dr.x,0));lp[0].location=dr*7+cote*4+mathutils.Vector((0,0,5));lp[1].location=-dr*5-cote*5+mathutils.Vector((0,0,4))
    for o in lp:o.rotation_euler=(mathutils.Vector((0,0,.5))-o.location).to_track_quat('-Z','Y').to_euler()
    s.render.filepath=os.path.abspath('_v_'+n+'%d.png'%i);bpy.ops.render.render(write_still=True);L.append(Image.open('_v_'+n+'%d.png'%i).convert('RGB'))
R=Image.new('RGB',(W*len(L),H));[R.paste(x,(k*W,0)) for k,x in enumerate(L)];R.save(out,quality=90)
