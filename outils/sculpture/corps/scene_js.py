# scene_js.py corps.blend(sans .blend) sortie largeur hauteur échantillons  puis des images : nom=clé:valeur;…  — le vrai modèle, éclairé comme au cinéma
# clés : v tête (Head, Mi, Cri) · p tête levée(+) ou baissée · r tête penchée · l tête tournée · a angle de caméra · h hauteur visée par rapport aux yeux · d distance · f focale · c hauteur de la caméra par rapport à la visée · y yeux
import bpy,sys,math,mathutils,os,pickle
n,out,W,H,E=sys.argv[1],sys.argv[2],*[int(x) for x in sys.argv[3:6]]
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(n+'.blend'));s=bpy.context.scene;d=pickle.load(open(n+'.pkl','rb'));V=mathutils.Vector;K=lambda p:V((p[0],-p[2],p[1]))
s.render.engine='CYCLES';s.cycles.samples=E;s.cycles.use_denoising=True;s.cycles.max_bounces=3;s.render.resolution_x,s.render.resolution_y=W,H;s.render.threads_mode='FIXED';s.render.threads=int(os.environ.get('FILS','1'));s.view_settings.view_transform='Standard';s.view_settings.look='None';s.render.image_settings.file_format='PNG';s.render.film_transparent=not os.environ.get('FICHE');s.render.image_settings.color_mode='RGBA'
fam='cerf' if n.startswith('cerf') else n;fiche=os.environ.get('FICHE')
for o in list(bpy.data.objects):
    if o.name.startswith('Rep'):bpy.data.objects.remove(o)
w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;b=w.node_tree.nodes['Background'].inputs;b[0].default_value=(.0065,.0055,.0065,1) if fiche else (.010,.006,.007,1);b[1].default_value=1
cou=K(d['joints']['cou']);par=bpy.data.objects.new('par',None);s.collection.objects.link(par);par.location=cou
em=bpy.data.materials.new('oeil');em.use_nodes=True;t=em.node_tree;t.nodes.clear();e=t.nodes.new('ShaderNodeEmission');lw=t.nodes.new('ShaderNodeLayerWeight');lw.inputs[0].default_value=.35;r=t.nodes.new('ShaderNodeValToRGB');c=d['coul']
r.color_ramp.elements[0].color=(min(1,c[0]*1.0+.06),c[1]*1.0+(.10 if c[1]<.5 else .02),c[2]+(.07 if c[2]<.5 else 0),1);r.color_ramp.elements[1].position=.85;r.color_ramp.elements[1].color=(c[0]*.62,c[1]*.45,c[2]*.55,1);t.links.new(lw.outputs['Facing'],r.inputs[0]);t.links.new(r.outputs[0],e.inputs[0]);e.inputs[1].default_value=1.15 if max(c)>0 else 0;m=t.nodes.new('ShaderNodeOutputMaterial');t.links.new(e.outputs[0],m.inputs[0])
yeux=[]
if os.environ.get('LARMES'): # les gouttes d'outils/larmes.mjs, remises à l'échelle de la sculpture
    import json
    ma=bpy.data.materials.new('eau');ma.use_nodes=True;b_=ma.node_tree.nodes['Principled BSDF'].inputs;b_['Base Color'].default_value=(.75,.88,.95,1);b_['Roughness'].default_value=.04;b_['Transmission Weight'].default_value=.75;b_['IOR'].default_value=1.33
    KI_=mathutils.Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
    for p in json.load(open(os.environ['LARMES'])):
        if p['m']!='Glass':continue
        bpy.ops.mesh.primitive_uv_sphere_add(radius=.5,segments=20,ring_count=12);o=bpy.context.object;[setattr(g,'use_smooth',True) for g in o.data.polygons];m2=ma.copy();m2.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value=1-p['tr'];o.data.materials.append(m2)
        r=p['r'];x,y,z=p['p'];M=mathutils.Matrix(((r[0],r[1],r[2],x/1.2),(r[3],r[4],r[5],(y+3.64)/1.2-3.64),(r[6],r[7],r[8],z/1.2),(0,0,0,1)));o.matrix_world=KI_@M@mathutils.Matrix.Diagonal((*[v/1.2 for v in p['s']],1))
for y in d['yeux']:
    bpy.ops.mesh.primitive_uv_sphere_add(radius=d['ray'],segments=48,ring_count=24,location=K(y));o=bpy.context.object;bpy.ops.object.shade_smooth();o.data.materials.append(em);o.parent=par;o.matrix_parent_inverse=mathutils.Matrix.Translation(-cou);yeux.append(o)
    l=bpy.data.lights.new('y','POINT');l.energy=(.55 if c[2]<.5 else .35) if max(c)>0 else 0;l.color=c;l.shadow_soft_size=.02;q=bpy.data.objects.new('y',l);s.collection.objects.link(q);q.location=K(y)+V((0,.13 if fam!='bouffon' else .16,0));q.parent=par;q.matrix_parent_inverse=mathutils.Matrix.Translation(-cou)
T={x:bpy.data.objects[x] for x in('Head','Quart','Mi','Trois','Cri') if x in bpy.data.objects}
PORTES=[bpy.data.objects[x] for x in('Machoire','Palais','OreilleD','OreilleG','PaupiereD','PaupiereG') if x in bpy.data.objects]
for o in [*T.values(),*PORTES]:o.parent=par;o.matrix_parent_inverse=mathutils.Matrix.Translation(-cou)
if fiche and 'Arme' in bpy.data.objects: # l'arme baissée, pour tenir dans l'image
    g_=K(d['joints']['poignetD'])+V((-.10,0,-.34));pv=bpy.data.objects.new('pv',None);s.collection.objects.link(pv);pv.location=g_;bpy.context.view_layer.update();o=bpy.data.objects['Arme'];o.parent=pv;o.matrix_parent_inverse=mathutils.Matrix.Translation(-g_);pv.rotation_euler=(math.radians(-38),0,0)
cam=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cam);s.collection.objects.link(co);s.camera=co
def lampe(e,col,r):l=bpy.data.lights.new('l','AREA');l.energy=e;l.color=col;l.size=r;o=bpy.data.objects.new('l',l);s.collection.objects.link(o);return o
G=(lampe(1,(1,.80,.66),.8),lampe(1,(1,.30,.22) if fam!='creature' else (.62,.70,1),1.),lampe(1,(1,.62,.50) if fam!='creature' else (1,.70,.66),1.),lampe(1,(1,.75,.68),2.5))
if fiche:
    bpy.ops.mesh.primitive_plane_add(size=80,location=(0,0,-3.64));p=bpy.data.materials.new('sol');p.use_nodes=True;q=p.node_tree.nodes['Principled BSDF'].inputs;q[0].default_value=(.030,.027,.030,1);q['Roughness'].default_value=.75;bpy.context.object.data.materials.append(p)
FORCE=dict(cerf=2.2,bouffon=2.2,creature=1.55)[fam]
def vers(o,p):o.rotation_euler=(p-o.location).to_track_quat('-Z','Y').to_euler()
for a in sys.argv[6:]:
    nom,q=a.split('=');q=dict(x.split(':') for x in q.split(';'));g=lambda k,z:float(q.get(k,z))
    v_=q.get('v','Head')
    for k,o in T.items():o.hide_render=k!=(v_ if v_ in T else 'Head')
    if 'Machoire' in bpy.data.objects:
        j_=K(d['joints']['machoire'])-cou;o=bpy.data.objects['Machoire'];o.matrix_parent_inverse=mathutils.Matrix.Translation(j_)@mathutils.Matrix.Rotation(math.radians(-dict(Head=2,Mi=20,Cri=40)[v_]),4,'X')@mathutils.Matrix.Translation(-j_-cou)
    par.rotation_euler=mathutils.Euler((math.radians(g('p',0)),math.radians(g('r',0)),math.radians(g('l',0))),'XYZ');bpy.context.view_layer.update()
    for o in yeux:k=g('y',1);o.scale=(k,k,k)
    mil=(yeux[0].matrix_world.translation+yeux[1].matrix_world.translation)/2;an=math.radians(g('a',0));dr=V((math.sin(an),math.cos(an),0));ct=V((dr.y,-dr.x,0));vis=(V((0,0,g('h',0))) if fiche else mil+V((g('x',0),0,g('h',0))));D=g('d',4);cam.lens=g('f',50);cam.clip_start=.01
    co.location=vis+dr*D+V((0,0,g('c',0)));vers(co,vis);z=V((0,0,1))
    if fiche:pos=(dr*5+ct*4+z*5,-dr*4-ct*4+z*4,-dr*4+ct*4.5+z*3.5,dr*7-ct*3+z*1);pu=(520,340,300,120);cible=V((0,0,.3))
    else:pos=(dr*2.1+ct*1.9+z*2.5,-dr*1.8-ct*2.2+z*1.3,-dr*1.6+ct*2.3+z*1.7,dr*3.2-ct*1.0-z*1.6);pu=(62,75,70,11);cible=mil+V((0,0,-.25))
    for o,p,e in zip(G,pos,pu):o.location=(V((0,0,0)) if fiche else mil)+p;o.data.energy=e*FORCE*g('e',1);vers(o,cible)
    s.render.filepath=os.path.abspath(out+nom+'.png');bpy.ops.render.render(write_still=True)
