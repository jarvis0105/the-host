# vitrine.py sortie.jpg largeur hauteur zoom nom… : des modèles côte à côte, tels qu'envoyés. zoom : « corps » ou « tete ».
import bpy,sys,os,math,mathutils as mu
o,W,H,z=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4];N=sys.argv[5:];D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','modeles')
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;E=4.4 if z=='corps' else 4.2
for k,n in enumerate(N):
    a=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=n if n.endswith('.glb') else f'{D}/monstres/{n}.glb');x=(k-(len(N)-1)/2)*E
    for q in set(bpy.data.objects)-a:
        if q.name.split('.')[0] in('RepO','RepX','RepY','RepOeilD','RepOeilG','Mi','Cri','Quart','Trois'):bpy.data.objects.remove(q);continue
        q.matrix_world=mu.Matrix.Translation((x,0,0))@mu.Matrix.Rotation(math.radians(-14),4,'Z')@q.matrix_world
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.05,.05,.06,1)
def l(p,e,c,t=3):
    d=bpy.data.lights.new('l','AREA');d.energy=e;d.color=c;d.size=t;q=bpy.data.objects.new('l',d);S.collection.objects.link(q);q.location=p;q.rotation_euler=(mu.Vector((0,0,1.5))-q.location).to_track_quat('-Z','Y').to_euler()
L=len(N)*E;l((-L*.3,9,7),1500*len(N)**.7,(1,.93,.84),L*.5);l((L*.4,-7,6),1300*len(N)**.7,(.6,.72,1),L*.5)
c=bpy.data.objects.new('c',bpy.data.cameras.new('c'));S.collection.objects.link(c);S.camera=c;c.data.type='ORTHO';c.data.sensor_fit='HORIZONTAL';c.data.ortho_scale=L;y=1.15 if z=='corps' else 3.9;c.location=(0,30,y);c.rotation_euler=(math.pi/2,0,math.pi)
S.render.engine='CYCLES';S.cycles.samples=20;S.cycles.use_denoising=True;S.cycles.max_bounces=2;S.render.resolution_x,S.render.resolution_y=W,H;S.view_settings.view_transform='Standard';S.render.filepath=os.path.abspath(o);S.render.image_settings.file_format='JPEG';bpy.ops.render.render(write_still=True)
