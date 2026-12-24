# salon.py sortie.png vue [echantillons] : le salon pilote, monté avec les fichiers de modeles/meubles et modeles/surfaces, dans une pièce de 28 studs. vue : large, fauteuil, porte
import bpy,sys,os,math
from mathutils import Vector
I=os.path.dirname(os.path.abspath(__file__));M=os.path.join(I,'..','..','modeles');bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene
C={}
def pose(n,x,y,z=0,r=0,k=1):
    if n not in C:
        bpy.ops.import_scene.gltf(filepath=os.path.join(M,'meubles',n+'.glb'));L=list(bpy.context.selected_objects);C[n]=[o for o in L if o.type=='MESH'][0].data;[bpy.data.objects.remove(o) for o in L]
    o=bpy.data.objects.new(n,C[n]);S.collection.objects.link(o);o.location=(x,y,z);o.rotation_euler=(0,0,math.radians(r));o.scale=(k,abs(k),abs(k));return o
def surf(n,force=1.,teinte=None,rug=.75):
    m=bpy.data.materials.new(n);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=rug
    x=t.nodes.new('ShaderNodeTexImage');x.image=bpy.data.images.load(os.path.join(M,'surfaces',n+'.jpg'));c=x.outputs[0]
    if teinte:q=t.nodes.new('ShaderNodeMix');q.data_type='RGBA';q.blend_type='MULTIPLY';q.inputs[0].default_value=1;t.links.new(c,q.inputs[6]);q.inputs[7].default_value=(*teinte,1);c=q.outputs[2]
    t.links.new(c,b.inputs['Base Color'])
    if os.path.exists(os.path.join(M,'surfaces',n+'_nor.jpg')):
        y=t.nodes.new('ShaderNodeTexImage');y.image=bpy.data.images.load(os.path.join(M,'surfaces',n+'_nor.jpg'));y.image.colorspace_settings.name='Non-Color';q=t.nodes.new('ShaderNodeNormalMap');q.inputs[0].default_value=force;t.links.new(y.outputs[0],q.inputs['Color']);t.links.new(q.outputs[0],b.inputs['Normal'])
    return m
def plan(p,u,v,mat,tu,tv): # p : coin, u et v : côtés
    p,u,v=map(Vector,(p,u,v));me=bpy.data.meshes.new('s');me.from_pydata([p,p+u,p+u+v,p+v],[],[(0,1,2,3)]);uv=me.uv_layers.new()
    for l,(a,b) in zip(uv.data,((0,0),(1,0),(1,1),(0,1))):l.uv=(a*u.length/tu,b*v.length/tv)
    me.materials.append(mat);o=bpy.data.objects.new('s',me);S.collection.objects.link(o);return o
def poutre(x,y,z,l,p,h,mat): # le long de X
    for a in((( x-l/2,y-p/2,z),(l,0,0),(0,0,h)),((x+l/2,y+p/2,z),(-l,0,0),(0,0,h)),((x-l/2,y+p/2,z),(l,0,0),(0,-p,0))):plan(*a,mat,9,2.2)
sol,mur,bois,tapis=surf('parquet',1.,rug=.42),surf('enduit',.8,rug=.92),surf('poutre',1.,rug=.7),surf('tapis',rug=1.)
plan((-14,-14,0),(28,0,0),(0,28,0),sol,8,8);plan((-14,14,12),(28,0,0),(0,-28,0),surf('poutre',1.,(.55,.52,.5)),9,2.4)
def trou(faces):
    for f in faces:plan(*f,mur,11,11)
trou([((-14,14,3.6),(28,0,0),(0,0,8.4)),((-14,-14,3.6),(0,8.6,0),(0,0,8.4)),((-14,0,3.6),(0,14,0),(0,0,8.4)),((-14,-5.4,9.7),(0,5.4,0),(0,0,2.3)),((-14,-5.4,3.6),(0,5.4,0),(0,0,.5)),((14,14,3.6),(0,-10.7,0),(0,0,8.4)),((14,-3.3,3.6),(0,-10.7,0),(0,0,8.4)),((14,3.3,8),(0,-6.6,0),(0,0,4))])
for k in range(6):
    x=-14+4.667*(k+.5)
    pose('lambris',x,13.94)
    pose('lambris',-13.94,x,r=90)
    if abs(x)>3.4:pose('lambris',13.94,x,r=-90)
for y in(-9,-3,3,9):poutre(0,y,11,28,1,1,bois)
poutre(0,13.6,11.3,28,.8,.7,bois);pose('cheminee',0,12.9)
pose('tableau',0,11.93,6.75,k=.85);im=plan((-1.6,11.86,7.1),(3.2,0,0),(0,0,3.9),(lambda m:m)(surf('enduit')),1,1)
q=im.data.materials[0].node_tree;[n for n in q.nodes if n.type=='TEX_IMAGE' and 'nor' not in n.image.name][0].image=bpy.data.images.load(os.path.join(M,'tableaux','foret.jpg'))
for l,(a,b) in zip(im.data.uv_layers[0].data,((.1,0),(.9,0),(.9,1),(.1,1))):l.uv=(a,b)
pose('bibliotheque',-8.6,12.75);pose('bibliotheque',8.6,12.75);pose('canape',-1.2,-.6,r=180);pose('fauteuil',-7.3,5.2,r=52);pose('fauteuil',6.6,5.6,r=-48);pose('table_basse',0,4.6);pose('lampe',-10.4,7.8).visible_shadow=False;pose('commode',12.6,8.2,r=-90);pose('porte',14,0,r=-90);pose('commode',-12.6,-9.5,r=90)
plan((-7,-.5,.04),(14,0,0),(0,9.6,0),tapis,14,9.6)
pose('fenetre',-13.9,-2.7,4.1,90);pose('rideau',-13.4,-6.6,2.6,90,1);pose('rideau',-13.4,1.2,2.6,90,-1);poutre(0,0,-30,1,1,1,bois)
vitre=bpy.data.materials.new('v');vitre.use_nodes=True;v=vitre.node_tree.nodes['Principled BSDF'];v.inputs['Base Color'].default_value=(.02,.04,.09,1);v.inputs['Emission Color'].default_value=(.06,.12,.3,1);v.inputs['Emission Strength'].default_value=1.2;v.inputs['Roughness'].default_value=.05;plan((-14.02,-5.4,4.1),(0,5.4,0),(0,0,5.6),vitre,1,1)
def feu(p,e,c,t=.3,ty='POINT',**k):
    l=bpy.data.lights.new('l',ty);l.energy=e;l.color=c
    if ty=='POINT':l.shadow_soft_size=t
    else:l.size=t
    o=bpy.data.objects.new('l',l);S.collection.objects.link(o);o.location=p
    if 'vers' in k:o.rotation_euler=(Vector(k['vers'])-Vector(p)).to_track_quat('-Z','Y').to_euler()
    return o
feu((0,11.0,2.0),3200,(1,.42,.13),.5);feu((0,12.6,1.5) ,500,(1,.36,.08),.3);feu((-10.4,7.8,5.75),2300,(1,.68,.36),.35);feu((12.4,8.2,5.6),900,(1,.66,.36),.3);feu((-13.2,-2.7,7),2200,(.36,.52,1),4,'AREA',vers=(0,2,0));feu((0,-6,10.4),1500,(1,.74,.5),1.4)
braise=bpy.data.materials.new('b');braise.use_nodes=True;b=braise.node_tree.nodes['Principled BSDF'];b.inputs['Emission Color'].default_value=(1,.3,.05,1);b.inputs['Emission Strength'].default_value=9
for k in range(7):bpy.ops.mesh.primitive_cone_add(vertices=7,radius1=.2,depth=.9+.5*math.sin(k*2.1)**2,location=((k-3)*.27,12.75+.12*(k%2),1.75+.2*(k%3)));bpy.context.object.data.materials.append(braise)
w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.12,.125,.16,1)
V=dict(large=((9.6,-10.8,6.2),(-2.4,8,3.7),20),fauteuil=((.8,.6,4.7),(-9.4,10.4,3.9),26),porte=((-4.5,-1.5,5.2),(13.6,3.6,4.0),27))[sys.argv[2]]
c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);S.collection.objects.link(o);S.camera=o;c.lens=V[2];o.location=V[0];o.rotation_euler=(Vector(V[1])-Vector(V[0])).to_track_quat('-Z','Y').to_euler()
S.render.engine='CYCLES';S.cycles.samples=int(sys.argv[3]) if len(sys.argv)>3 else 24;S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.render.resolution_x,S.render.resolution_y=1280,720;S.view_settings.view_transform='AgX';S.view_settings.exposure=.5;S.render.filepath=os.path.abspath(sys.argv[1]);bpy.ops.render.render(write_still=True)
