# les trois monstres dans un couloir sombre
# usage : trio.py sortie.jpg largeur hauteur echantillons
import bpy,sys,math,mathutils,os,pickle
bpy.ops.wm.read_factory_settings(use_empty=True);s=bpy.context.scene
def charge(n,x,rot):
    with bpy.data.libraries.load(os.path.abspath(n+'.blend')) as (a,b):b.objects=[o for o in a.objects if not o.startswith('Rep')]
    e=bpy.data.objects.new(n,None);s.collection.objects.link(e)
    for o in b.objects:s.collection.objects.link(o);o.parent=e
    d=pickle.load(open(n+'.pkl','rb'));em=bpy.data.materials.new('oeil');em.use_nodes=True;q=em.node_tree.nodes['Principled BSDF'];q.inputs['Emission Color'].default_value=(*d['coul'],1);q.inputs['Emission Strength'].default_value=5
    for y in d['yeux']:bpy.ops.mesh.primitive_uv_sphere_add(radius=d['ray'],location=(y[0],-y[2],y[1]));o=bpy.context.object;o.data.materials.append(em);o.parent=e
    e.location=(x,0,3.64);e.rotation_euler=(0,0,math.radians(rot));return e
W,H,E=int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4])
charge('creature',3.6,-8);charge('chevalier',0,0);charge('cerf',-3.9,8)
s.render.engine='CYCLES';s.cycles.samples=E;s.cycles.use_denoising=True;s.cycles.max_bounces=3;s.render.resolution_x,s.render.resolution_y=W,H;s.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.02,.022,.028,1)
def plan(sz,loc,rot,c):
    bpy.ops.mesh.primitive_plane_add(size=sz,location=loc,rotation=rot);m=bpy.data.materials.new('p');m.use_nodes=True;m.node_tree.nodes['Principled BSDF'].inputs[0].default_value=(*c,1);m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.6;bpy.context.object.data.materials.append(m)
plan(60,(0,0,0),(0,0,0),(.05,.045,.04));plan(60,(0,-5,0),(math.pi/2,0,0),(.09,.075,.06))
def lampe(p,e,c,r):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.color=c;l.size=r;o=bpy.data.objects.new('l',l);o.location=p;s.collection.objects.link(o);o.rotation_euler=(mathutils.Vector((0,0,3.5))-o.location).to_track_quat('-Z','Y').to_euler()
lampe((5,11,9),1500,(1,.88,.70),2);lampe((-9,6,7),500,(.55,.68,1),2);lampe((0,-4,9),350,(1,.45,.3),2)
c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);s.collection.objects.link(o);s.camera=o;c.lens=46;o.location=(0,14.5,3.9);o.rotation_euler=(mathutils.Vector((0,0,3.95))-o.location).to_track_quat('-Z','Y').to_euler()
s.render.filepath=os.path.abspath(sys.argv[1]);s.render.image_settings.file_format='JPEG';bpy.ops.render.render(write_still=True)
