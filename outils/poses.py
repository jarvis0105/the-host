# poses.py sortie json angle largeur hauteur [cx cy dist focale] : corps sculptés en pose, éclairage de studio
import bpy,json,sys,math,mathutils as mu
sys.path.insert(0,'/home/user/trash-bandits/outils');import sculptures
o_,f,an,W,H=sys.argv[1],sys.argv[2],float(sys.argv[3]),int(sys.argv[4]),int(sys.argv[5]);R=[float(x) for x in sys.argv[6:]]
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;K=mu.Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)));KI=mu.Matrix(((1,0,0,0),(0,0,1,0),(0,-1,0,0),(0,0,0,1)));L=json.load(open(f));tour=mu.Matrix.Rotation(math.radians(an),4,'Y')
ms={}
def em(c,n):
    k=(tuple(c),n)
    if k not in ms:
        m=ms[k]=bpy.data.materials.new('m');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];l=[v**2.2 for v in c];b.inputs['Base Color'].default_value=(*l,1);b.inputs['Roughness'].default_value=.8
        if n:b.inputs['Emission Color'].default_value=(*l,1);b.inputs['Emission Strength'].default_value=4
    return ms[k]
def prend(g,**k):g(**k);o=bpy.context.object;bpy.ops.object.transform_apply(rotation=True);m=o.data;bpy.data.objects.remove(o);return m
sph=prend(bpy.ops.mesh.primitive_uv_sphere_add,radius=.5,segments=20,ring_count=12);cube=prend(bpy.ops.mesh.primitive_cube_add,size=1);cyl=prend(bpy.ops.mesh.primitive_cylinder_add,radius=.5,depth=1,vertices=24,rotation=(0,math.pi/2,0));wed=bpy.data.meshes.new('w');wed.from_pydata([(-.5,-.5,-.5),(.5,-.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)],[],[(0,1,3,2),(2,3,5,4),(0,4,5,1),(0,2,4),(1,5,3)])
from collections import defaultdict
for p in L:
    if p.get('tr',0)>.9:continue
    r=p['r'];M=mu.Matrix(((r[0],r[1],r[2],0),(r[3],r[4],r[5],p['p'][1]),(r[6],r[7],r[8],p['p'][2]),(0,0,0,1)));cx=p.get('cx',round(p['p'][0]/8.5)*8.5);M[0][3]=p['p'][0]-cx;M=mu.Matrix.Translation((cx,0,0))@tour@M;z=mu.Matrix.Diagonal((*p['s'],1))
    if p.get('g'):o=bpy.data.objects.new('p',sculptures.maille(p['g']));o.matrix_world=K@M@z@KI
    else:me=(wed if p.get('w') else {'Ball':sph,'Cylinder':cyl}.get(p['f'],cube)).copy();me.materials.clear();me.materials.append(em(p['c'],p['m']=='Neon'));o=bpy.data.objects.new('p',me);o.matrix_world=K@M@z
    S.collection.objects.link(o)
S.render.engine='CYCLES';S.cycles.samples=10;S.cycles.use_denoising=True;S.cycles.max_bounces=2;S.render.resolution_x,S.render.resolution_y=W,H;S.view_settings.view_transform='Standard'
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.13,.13,.15,1)
s=bpy.data.lights.new('s','SUN');s.energy=3;s.color=(1,.92,.8);s.angle=.1;o=bpy.data.objects.new('s',s);o.rotation_euler=(math.radians(50),0,math.radians(150));S.collection.objects.link(o)
cx,cy,d,foc=R or (L[0]['p'][0],0,30,50);c=bpy.data.cameras.new('c');c.lens=foc;o=bpy.data.objects.new('c',c);S.collection.objects.link(o);S.camera=o;o.location=(cx,d,cy+d*.08);o.rotation_euler=(mu.Vector((cx,0,cy))-o.location).to_track_quat('-Z','Y').to_euler()
S.render.filepath=o_;S.render.image_settings.file_format='JPEG';bpy.ops.render.render(write_still=True)
