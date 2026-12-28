# Rendu soigné (Cycles, processeur seul) d'une scène : python affiche.py scene.json sortie.png [échelle] [échantillons]. Blender en module : pip install bpy.
# scene.json : { fichiers, oeil, vise, focale, taille, torche, ambiante, lustres, lampes: [[position, puissance, couleur, rayon]], ciel: [bas, haut], lune: [position, rayon], sol, expo, flou }
import sys,json,os
D=os.path.dirname(os.path.abspath(__file__));sc,out=sys.argv[1:3];ech=float(sys.argv[3]) if len(sys.argv)>3 else 1;ech2=int(sys.argv[4]) if len(sys.argv)>4 else 48
C=json.load(open(sc));v=lambda p:','.join(map(str,p))
sys.argv=['x','--',out,','.join(C['fichiers']),v(C['oeil']),v(C['vise']),str(C.get('focale',24)),'eevee']+C.get('mots',[])
src=open(D+'/rendu_monde.py',encoding='utf-8').read().split("cam=bpy.data.objects.new")[0].replace("d.use_custom_distance=True;d.cutoff_distance=p['l'][0]*1.3;","").replace("d.use_shadow=False","d.use_shadow=True")
exec(src)
def lampe(p,w,c,r):
    d=bpy.data.lights.new('k','POINT');d.energy=w;d.color=c;d.shadow_soft_size=r;o=bpy.data.objects.new('k',d);S.collection.objects.link(o);o.location=K.to_3x3()@mu.Vector(p);o.visible_camera=False
for l in C.get('lampes',[]):lampe(*l)
if C.get('torche'): # la lampe du raton, depuis ses yeux : puissance, angle, flou du bord
    f,an,fl=C['torche'];d=bpy.data.lights.new('t','SPOT');d.energy=f;d.color=(1,.84,.6);d.spot_size=math.radians(an);d.spot_blend=fl;d.shadow_soft_size=.15;o=bpy.data.objects.new('t',d);S.collection.objects.link(o);A_=K.to_3x3()@L;B_=K.to_3x3()@mu.Vector(C['vise']);o.location=A_;o.rotation_euler=(B_-A_).to_track_quat('-Z','Y').to_euler()
for cl,p,dr,force,portee,angle,cc in C.get('spots',[]): # les lumières d'un jumpscare (test_scenettes.mjs) : classe, place, direction, force, portée, angle, couleur
    sp=cl!='PointLight';d=bpy.data.lights.new('s','SPOT' if sp else 'POINT');d.energy=force*portee**1.45*(7 if sp else 3);d.color=[q**2.2 for q in cc];d.shadow_soft_size=.12
    if sp:d.spot_size=math.radians(angle);d.spot_blend=.5
    o=bpy.data.objects.new('s',d);S.collection.objects.link(o);o.location=K.to_3x3()@mu.Vector(p);o.rotation_euler=(K.to_3x3()@mu.Vector(dr)).to_track_quat('-Z','Y').to_euler()
def lumineux(c,f):
    t=bpy.data.materials.new('e');t.use_nodes=True;N=t.node_tree.nodes;N.clear();e=N.new('ShaderNodeEmission');e.inputs[0].default_value=(*c,1);e.inputs[1].default_value=f;t.node_tree.links.new(e.outputs[0],N.new('ShaderNodeOutputMaterial').inputs[0]);return t
if C.get('lune'):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=C['lune'][1],segments=48,ring_count=24,location=K.to_3x3()@mu.Vector(C['lune'][0]));o=bpy.context.object;o.data.materials.append(lumineux(C.get('lunecouleur',(1,.86,.62)),C.get('luneforce',1.5)));o.visible_diffuse=o.visible_glossy=False
if 'sol' in C:
    bpy.ops.mesh.primitive_plane_add(size=1600,location=(0,0,C['sol']));o=bpy.context.object;o.data.materials.append(mat((.2,.21,.24),False,'Grass'))
if C.get('ambiante'): # la pénombre de Roblox (Lighting.Ambient) : la même partout, même au fond d'une pièce fermée
    for m in bpy.data.materials:
        b=m.use_nodes and m.node_tree.nodes.get('Principled BSDF')
        if b and not b.inputs['Emission Strength'].default_value:
            q=b.inputs['Base Color'];e=b.inputs['Emission Color'];b.inputs['Emission Strength'].default_value=C['ambiante']
            if q.is_linked:m.node_tree.links.new(q.links[0].from_socket,e)
            else:e.default_value=q.default_value
            if C.get('froid'): # la couleur de cette pénombre
                x=m.node_tree.nodes.new('ShaderNodeVectorMath');x.operation='MULTIPLY';x.inputs[1].default_value=C['froid']
                if q.is_linked:m.node_tree.links.new(q.links[0].from_socket,x.inputs[0])
                else:x.inputs[0].default_value=q.default_value[:3]
                m.node_tree.links.new(x.outputs[0],e)
if C.get('brume'): # Lighting.FogStart, FogEnd, FogColor : la couleur gagne en ligne droite avec la distance
    d0,d1,cb=C['brume']
    for m in bpy.data.materials:
        b=m.use_nodes and m.node_tree.nodes.get('Principled BSDF')
        if not b:continue
        N=m.node_tree.nodes;Lk=m.node_tree.links.new;cd=N.new('ShaderNodeCameraData');r=N.new('ShaderNodeMapRange');r.inputs[1].default_value=d0;r.inputs[2].default_value=d1;Lk(cd.outputs['View Distance'],r.inputs[0])
        f_=b.inputs['Emission Strength'].default_value
        def vers(q,fin,k=1):
            x=N.new('ShaderNodeMix');x.data_type='RGBA';Lk(r.outputs[0],x.inputs[0]);y=N.new('ShaderNodeVectorMath');y.operation='SCALE';y.inputs[3].default_value=k
            if q.is_linked:Lk(q.links[0].from_socket,y.inputs[0])
            else:y.inputs[0].default_value=q.default_value[:3]
            Lk(y.outputs[0],x.inputs[6]);x.inputs[7].default_value=(*fin,1);Lk(x.outputs[2],q)
        vers(b.inputs['Base Color'],(0,0,0));vers(b.inputs['Emission Color'],cb,f_);b.inputs['Emission Strength'].default_value=1
for o in S.objects:
    if o.type=='LIGHT' and o.name.startswith('l'):o.data.energy*=C.get('lustres',1)*(C['faibles'][1] if C.get('faibles') and int(abs(o.location.x*7.3+o.location.y*3.1))%C['faibles'][0]==0 else 1) # faibles : [une lampe sur n, ce qu'il lui reste]
cam=bpy.data.objects.new('c',bpy.data.cameras.new('c'));S.collection.objects.link(cam);S.camera=cam;cam.data.lens=C.get('focale',24);cam.data.clip_end=2000
A=K.to_3x3()@L;B=K.to_3x3()@mu.Vector(C['vise']);cam.location=A;cam.rotation_euler=(B-A).to_track_quat('-Z','Y').to_euler();cam.rotation_euler.rotate_axis('Z',math.radians(C.get('roulis',0)))
if C.get('flou'):cam.data.dof.use_dof=True;cam.data.dof.focus_distance=C['flou'][0];cam.data.dof.aperture_fstop=C['flou'][1]
S.render.resolution_x,S.render.resolution_y=[int(q*ech) for q in C.get('taille',(1920,1080))]
W=bpy.data.worlds.new('w');S.world=W;W.use_nodes=True;N=W.node_tree.nodes;Lk=W.node_tree.links.new;bg=N['Background'];bas,haut=C.get('ciel',((.05,.085,.19),(.006,.01,.04)))
g=N.new('ShaderNodeTexCoord');x=N.new('ShaderNodeSeparateXYZ');r=N.new('ShaderNodeValToRGB');Lk(g.outputs['Generated'],x.inputs[0]);Lk(x.outputs[2],r.inputs[0]);Lk(r.outputs[0],bg.inputs[0]);r.color_ramp.elements[0].color=(*bas,1);r.color_ramp.elements[1].color=(*haut,1);r.color_ramp.elements[1].position=.55;bg.inputs[1].default_value=C.get('fond',1)
S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast';S.view_settings.exposure=C.get('expo',.6)
S.render.engine='CYCLES';S.cycles.samples=ech2;S.cycles.use_denoising=True;S.cycles.max_bounces=4;S.cycles.sample_clamp_indirect=3
S.render.film_transparent=bool(C.get('vide')) # vide : sans fond, pour le poser sur autre chose
S.render.filepath=out
if __name__=='__main__':bpy.ops.render.render(write_still=True)
