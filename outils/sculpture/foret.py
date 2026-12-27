# foret.py : python foret.py <chasseur en pose.glb> <sortie.jpg> [affiche|large|profil|gueule] [échantillons] : le cerf dans un bois mort, brume et contre-jour. ECH=1.5 : plus grand.
# Image de présentation : la brume en volume n'existe pas dans Roblox (le jeu a Atmosphere, voir Ambiances).
import sys,os,bpy,math,numpy as np
from mathutils import Vector
f,out=sys.argv[1:3];vue=sys.argv[3] if len(sys.argv)>3 else 'affiche';N=int(sys.argv[4]) if len(sys.argv)>4 else 24;ECH=float(os.environ.get('ECH','1'))
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;bpy.ops.import_scene.gltf(filepath=f);O=[o for o in S.objects if o.type=='MESH'];s=min((o.matrix_world@v.co).z for o in O for v in o.data.vertices)
b=lambda p:Vector((p[0],-p[2],p[1]));g=np.random.default_rng(4)
# caméra, cible, focale, largeur, hauteur
V=dict(affiche=((1.0,-1.3,-8.0),(.10,.85,-1.2),32,1000,1250),large=((-2.5,-1.6,-15),(0,1.2,0),34,1500,1000),profil=((-9.5,.6,-2.4),(0,.6,-1.),36,1200,1000),gueule=((-2.1,1.7,-6.6),(.1,1.75,-2.6),50,1000,1000))[vue]
def mat(c,r,ech=6,bosse=.6):
    m=bpy.data.materials.new('m');m.use_nodes=True;t=m.node_tree;q=t.nodes['Principled BSDF'];n=t.nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=ech;n.inputs['Detail'].default_value=9;q.inputs['Base Color'].default_value=(*c,1);q.inputs['Roughness'].default_value=r;u=t.nodes.new('ShaderNodeBump');u.inputs['Strength'].default_value=bosse;t.links.new(n.outputs[0],u.inputs['Height']);t.links.new(u.outputs[0],q.inputs['Normal']);return m
ec,so=mat((.020,.020,.021),.95),mat((.030,.031,.033),.9,3,1.)
bpy.ops.mesh.primitive_grid_add(x_subdivisions=160,y_subdivisions=160,size=70,location=(0,0,s));o=bpy.context.object;o.data.materials.append(so)
for v in o.data.vertices:v.co.z+=.10*math.sin(v.co.x*1.3+math.sin(v.co.y*.9))*math.sin(v.co.y*1.1)-.06
C=bpy.data.curves.new('bois','CURVE');C.dimensions='3D';C.bevel_depth=1;C.bevel_resolution=2
def branche(p,d,l,r,k): # un tronc tordu, qui se divise
    n=26 if k==0 else 12;w=C.splines.new('POLY');w.points.add(n-1);p=np.array(p,float)
    for i in range(n):
        t=i/(n-1);w.points[i].co=(*p,1);w.points[i].radius=r*(1-.72*t)*g.uniform(.86,1.14)
        if k<3 and i>(n*.4 if k==0 else 1) and g.random()<(.30,.28,.2)[k]:e=d+g.normal(0,.75,3);e[2]=abs(e[2])*.6;branche(p,e/np.linalg.norm(e),l*g.uniform(.25,.5),r*(1-.72*t)*.55,k+1)
        d=d+g.normal(0,.075+.05*k,3);d/=np.linalg.norm(d);p=p+d*l/(n-1)
for x,z,r in[(-3.3,1.5,.30),(3.6,2.2,.36),(-5.6,5.5,.4),(6.4,6.5,.42),(1.9,8.5,.3),(-2.3,11,.33),(-8.5,9,.45),(9.5,11,.4),(4.6,14,.4),(-5.4,17,.4),(.4,19,.36),(-11,15,.5),(12,17,.5),(-3.9,-4.4,.20)]:branche((x,-z,s-.2),np.array((g.normal(0,.06),0,1.)),g.uniform(13,17),r,0)
for i in range(420): # herbes mortes
    x,z=g.uniform(-9,9),g.uniform(-6.5,12)
    if abs(x-1)<.7 and z<-5:continue
    w=C.splines.new('POLY');w.points.add(3);h=g.uniform(.25,.8);a=g.normal(0,.35,2)
    for i in range(4):t=i/3;w.points[i].co=(x+a[0]*t*t,-z+a[1]*t*t,s-.05+h*t,1);w.points[i].radius=.013*(1-.9*t)
C.materials.append(ec);S.collection.objects.link(bpy.data.objects.new('bois',C))
def l(p,e,t,c,cible=(0,1.2,-.6)):
    a=bpy.data.lights.new('l','AREA');a.energy=e;a.size=t;a.color=c;o=bpy.data.objects.new('l',a);o.location=b(p);o.rotation_euler=(b(cible)-b(p)).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(o)
l((1.2,s+7.5,13),3000,3.2,(.78,.87,1.));l((-4.6,s+8.2,3.2),520,.8,(.80,.88,1.));l((4.8,s+7.,2.6),380,.8,(.80,.88,1.)) # le contre-jour découpe la ramure et les filaments
l((-2.2,s+7.2,-7.4),150,.9,(.93,.96,1.),(0,1.9,-2.2));l((2.0,s+1.2,-7.6),14,1.2,(.8,.88,1.)) # un filet de face, pour l'os
for o in O: # deux braises presque éteintes
    if o.name[:7]=='RepOeil':
        m=bpy.data.materials.new('oeil');m.use_nodes=True;q=m.node_tree.nodes['Principled BSDF'];q.inputs['Emission Color'].default_value=(1,.30,.12,1);q.inputs['Emission Strength'].default_value=5;o.data.materials.clear();o.data.materials.append(m)
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.020,.024,.030,1)
bpy.ops.mesh.primitive_cube_add(size=1,location=(0,-5,s+8));o=bpy.context.object;o.scale=(60,38,18);m=bpy.data.materials.new('v');m.use_nodes=True;t=m.node_tree;t.nodes.clear();v=t.nodes.new('ShaderNodeVolumeScatter');v.inputs['Density'].default_value=.019;v.inputs['Anisotropy'].default_value=.35;v.inputs['Color'].default_value=(.86,.92,1,1);u=t.nodes.new('ShaderNodeOutputMaterial');t.links.new(v.outputs[0],u.inputs['Volume']);o.data.materials.append(m)
c=bpy.data.cameras.new('c');c.lens=V[2];c.sensor_fit='HORIZONTAL';c.clip_end=200;o=bpy.data.objects.new('c',c);o.location=b(V[0]);o.rotation_euler=(b(V[1])-b(V[0])).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(o);S.camera=o
S.render.engine='CYCLES';S.cycles.samples=N;S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.cycles.volume_bounces=0;S.render.resolution_x,S.render.resolution_y=int(V[3]*ECH),int(V[4]*ECH);S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast';S.view_settings.exposure=.3;S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=93;S.render.filepath=out;bpy.ops.render.render(write_still=True)
