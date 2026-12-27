# creature_ecorchee_scene.py : python creature_ecorchee_scene.py <fichier.glb> <sortie.jpg> <vue> <échantillons> : le fichier 3D mis en scène.
#   vues : plein, plein2, cri, chasse, face_, loin (couloir, contre-jour, brume), dos, profil, tete, face, gueule, bassin, buste, cuisses, main. ECH=1.5 : plus grand.
#   La lumière sous la peau et la brume n'existent que sur l'image : Roblox n'a ni l'une ni l'autre à ce niveau.
import sys,os,bpy,math,numpy as np
from mathutils import Vector
f,out,vue=sys.argv[1:4];N=int(sys.argv[4]);ECH=float(os.environ.get('ECH','1'))
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;bpy.ops.import_scene.gltf(filepath=f);O=[o for o in S.objects if o.type=='MESH']
sol=min((o.matrix_world@v.co).z for o in O for v in o.data.vertices)
b=lambda p:Vector((p[0],-p[2],p[1]))
for m in bpy.data.materials: # un peu de lumière sous la peau, pour les images seulement
    if m.node_tree:
        q=m.node_tree.nodes.get('Principled BSDF')
        if q:q.inputs['Subsurface Weight'].default_value=.10;q.inputs['Subsurface Radius'].default_value=(1,.32,.2);q.inputs['Subsurface Scale'].default_value=.035
# caméra, cible, focale, largeur, hauteur
V=dict(plein=((2.6,-.5,-11.8),(0.05,-.25,-.3),50,1000,1250),plein2=((-3.6,.9,-11.2),(0,-.25,-.3),50,1000,1250),dos=((5.2,.3,10.2),(0,-.25,-.2),50,1000,1250),chasse=((-.5,-.5,-10.2),(-.15,-.15,-.6),36,1000,1250),face_=((0,-.3,-10.6),(0,-.15,-.6),36,1000,1250),loin=((-1.2,-.6,-34),(0,-.4,0),62,1000,1250),profil=((-10.5,.2,-1.6),(0,-.1,.0),44,1300,1100),cri=((3.4,-.4,-11.4),(.1,-.45,-.7),47,1000,1250),
 tete=((1.35,3.05,-5.3),(0,2.98,-1.0),95,1000,1100),face=((-.1,2.95,-5.6),(0,2.93,-1.0),95,1000,1100),gueule=((.75,2.7,-3.7),(0,2.72,-1.2),80,1000,1100),buste=((-2.4,1.9,-6.3),(0,1.55,-.3),50,1000,1100),cuisses=((1.8,-1.2,-6.2),(0,-1.35,0),50,1000,1100),bassin=((.9,-.4,-4.2),(.1,-.1,-.1),50,1000,1100),main=((3.9,-1.2,-3.6),(1.2,-1.6,-.6),50,1000,1100))[vue]
def l(p,e,t,c,cible=(0,1.4,-.4)):
    a=bpy.data.lights.new('l','AREA');a.energy=e;a.size=t;a.color=c;o=bpy.data.objects.new('l',a);o.location=b(p);o.rotation_euler=(b(cible)-b(p)).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(o);return o
def mat(c,r,bosse=0,ech=4.):
    m=bpy.data.materials.new('m');m.use_nodes=True;t=m.node_tree;q=t.nodes['Principled BSDF'];n=t.nodes.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=ech;n.inputs['Detail'].default_value=8;x=t.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.inputs[6].default_value=(*[k*.45 for k in c],1);x.inputs[7].default_value=(*[k*1.5 for k in c],1);t.links.new(n.outputs[0],x.inputs[0]);t.links.new(x.outputs[2],q.inputs['Base Color']);h=t.nodes.new('ShaderNodeMapRange');h.inputs[3].default_value=r-.25;h.inputs[4].default_value=r+.25;t.links.new(n.outputs[0],h.inputs[0]);t.links.new(h.outputs[0],q.inputs['Roughness']);k=t.nodes.new('ShaderNodeBump');k.inputs['Strength'].default_value=.35;k.inputs['Distance'].default_value=.08;t.links.new(n.outputs[0],k.inputs['Height']);t.links.new(k.outputs[0],q.inputs['Normal']);return m
def boite(c,t,m):
    bpy.ops.mesh.primitive_cube_add(size=1,location=(c[0],-c[2],c[1]));o=bpy.context.object;o.scale=(t[0],t[2],t[1]);o.data.materials.append(m);return o
noir=vue in('chasse','loin','face_');gros=noir or vue in('plein','plein2','cri','dos');s=sol;mu=mat((.055,.06,.052),.62,ech=1.3);so=mat((.045,.05,.052),.42,ech=1.6)
bpy.ops.mesh.primitive_plane_add(size=90,location=(0,0,s));bpy.context.object.data.materials.append(so)
if gros and vue!='dos': # un couloir, une porte de lumière au fond
    for x in(-4.6,4.6):boite((x,s+5.5,4),(.3,11,90 if noir else 34),mu)
    boite((0,s+11.2,4),(9.6,.3,90 if noir else 34),mu)
    for z in((-27,-19,-11,3.5,8.5) if noir else (3.5,8.5)):
        for x in(-4.35,4.35):boite((x,s+5.5,z),(.5,11,.7),mu)
        boite((0,s+10.9,z),(9.6,.6,.7),mu)
    if noir: # le jeu : contre-jour, un filet de lumière d'en haut, presque rien de face
        l((.4,s+6.,13.),900,4.2,(.66,.80,.92),(0,.6,0));l((0,s+10.6,1.9),210,1.1,(.80,.90,.95),(0,1.6,-.6));l((-.4,s+10.3,-3.4),62,.7,(.95,.95,.85),(0,2.4,-1));l((0,s+3.4,-8.5),17,1.2,(.9,.95,1),(0,1.5,0))
    else:l((.6,s+5.6,14.),300,3.0,(.70,.86,1.),(0,.4,0));l((-3.6,s+10.4,1.6),210,.9,(.78,.90,1),(.2,1.8,-.4));l((3.9,s+9.6,1.2),190,.8,(.78,.90,1),(0,1.,-.4))
    if not noir:l((-3.4,s+9.4,-5.4),300,.55,(1,.90,.76),(0,1.6,-.6));l((3.4,s+1.0,-6.5),26,1.5,(.55,.70,1.),(0,-.4,0))
else:
    l((-3.2,7.0,-4.4),330,.6,(1,.92,.80));l((4.6,4.2,3.2),430,1.,(.62,.78,1));l((-4.6,2.5,3.6),300,1.,(.62,.78,1));l((2.4,-.4,-6),16,2.5,(.7,.8,1))
    if vue=='dos':l((-5,6,7),420,.8,(1,.92,.80))
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.010,.013,.018,1);w.node_tree.nodes['Background'].inputs[1].default_value=1
if gros and vue!='dos': # la brume
    bpy.ops.mesh.primitive_cube_add(size=1,location=(0,-4,s+5.6));o=bpy.context.object;o.scale=(9.4,88 if noir else 36,11);m=bpy.data.materials.new('v');m.use_nodes=True;t=m.node_tree;t.nodes.clear();v=t.nodes.new('ShaderNodeVolumeScatter');v.inputs['Density'].default_value=.010 if noir else .013;v.inputs['Anisotropy'].default_value=.45;u=t.nodes.new('ShaderNodeOutputMaterial');t.links.new(v.outputs[0],u.inputs['Volume']);o.data.materials.append(m)
c=bpy.data.cameras.new('c');c.lens=V[2];c.sensor_width=36;c.sensor_fit='HORIZONTAL';c.clip_end=200;o=bpy.data.objects.new('c',c);o.location=b(V[0]);o.rotation_euler=(b(V[1])-b(V[0])).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(o);S.camera=o
S.render.engine='CYCLES';S.cycles.samples=N;S.cycles.use_denoising=True;S.cycles.max_bounces=5;S.cycles.volume_bounces=0;S.render.resolution_x,S.render.resolution_y=int(V[3]*ECH),int(V[4]*ECH);S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast';S.view_settings.exposure=.45;S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=93;S.render.filepath=out;bpy.ops.render.render(write_still=True)
