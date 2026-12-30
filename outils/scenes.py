# Aperçu fidèle d'une scène (après « node toiles.mjs ») : la lumière plate d'un ViewportFrame, sans ombres portées.
# python scenes.py nom ex,ey,ez cx,cy,cz champ  ambiant(r,g,b) lumière(r,g,b) [largeur hauteur [direction de la lumière [roulis [sortie]]]]   (demande le module bpy)
import bpy,json,sys,os,math,mathutils as mu
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)));import sculptures
KI=mu.Matrix(((1,0,0,0),(0,0,1,0),(0,-1,0,0),(0,0,0,1)))
n,e,c,fov,am,lu=sys.argv[1:7];W,H=map(int,sys.argv[7:9]) if len(sys.argv)>8 else (1280,760)
v=lambda t:[float(x) for x in t.split(',')]
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;K=mu.Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1)))
def prim(f,**k):
    f(**k);o=bpy.context.object;bpy.ops.object.transform_apply(rotation=True);m=o.data;bpy.data.objects.remove(o);return m
cube=prim(bpy.ops.mesh.primitive_cube_add,size=1);cyl=prim(bpy.ops.mesh.primitive_cylinder_add,radius=.5,depth=1,vertices=32,rotation=(0,math.pi/2,0));sph=prim(bpy.ops.mesh.primitive_uv_sphere_add,radius=.5,segments=28,ring_count=16)
for p in [*cyl.polygons,*sph.polygons]:p.use_smooth=len(p.vertices)<5
wed=bpy.data.meshes.new('w');wed.from_pydata([(-.5,-.5,-.5),(.5,-.5,-.5),(-.5,-.5,.5),(.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)],[],[(0,1,3,2),(2,3,5,4),(0,4,5,1),(0,2,4),(1,5,3)])
D=-mu.Vector(v(sys.argv[9]) if len(sys.argv)>9 else (-.45,-.7,-.8)).normalized();D=(K.to_3x3()@D);A=[x/255 for x in v(am)];L=[x/255 for x in v(lu)];mats={}
def mat(q,neon):
    k=(tuple(round(x,3) for x in q),neon)
    if k in mats:return mats[k]
    m=mats[k]=bpy.data.materials.new('m');m.use_nodes=True;N=m.node_tree.nodes;N.clear();l=m.node_tree.links.new
    g=N.new('ShaderNodeNewGeometry');d=N.new('ShaderNodeVectorMath');d.operation='DOT_PRODUCT';d.inputs[1].default_value=D;l(g.outputs['Normal'],d.inputs[0])
    r=N.new('ShaderNodeMapRange');r.data_type='FLOAT_VECTOR';l(d.outputs['Value'],r.inputs[6]) # 0..1 -> ambiant..ambiant+lumière
    r.inputs[7].default_value=(0,0,0);r.inputs[8].default_value=(1,1,1);r.inputs[9].default_value=[a*x for a,x in zip(A,q)];r.inputs[10].default_value=[min((a+b)*x,1) for a,b,x in zip(A,L,q)]
    E=N.new('ShaderNodeEmission');o=N.new('ShaderNodeOutputMaterial')
    if neon:E.inputs[0].default_value=(*q,1)
    else:l(r.outputs[1],E.inputs[0])
    l(E.outputs[0],o.inputs[0]);return m
def voile(q,tr): # une pièce à demi transparente : l'ombre sous un portrait
    k=('voile',*q,tr)
    if k not in mats:
        m=mats[k]=bpy.data.materials.new('v');m.use_nodes=True;N=m.node_tree.nodes;N.clear();l=m.node_tree.links.new;E=N.new('ShaderNodeEmission');E.inputs[0].default_value=(*q,1);T=N.new('ShaderNodeBsdfTransparent');X=N.new('ShaderNodeMixShader');X.inputs[0].default_value=tr;l(E.outputs[0],X.inputs[1]);l(T.outputs[0],X.inputs[2]);l(X.outputs[0],N.new('ShaderNodeOutputMaterial').inputs[0])
    return mats[k]
def peau(nom): # la sculpture sous la même lumière plate : seule sa couleur compte, comme dans un ViewportFrame
    m=sculptures.maille(nom)
    for t in m.materials:
        if t.name in mats:continue
        mats[t.name]=t;N=t.node_tree.nodes;l=t.node_tree.links.new;im=[x for x in N if x.type=='BSDF_PRINCIPLED'][0].inputs['Base Color'].links[0].from_node
        g=N.new('ShaderNodeNewGeometry');d=N.new('ShaderNodeVectorMath');d.operation='DOT_PRODUCT';d.inputs[1].default_value=D;l(g.outputs['Normal'],d.inputs[0]);im.image.colorspace_settings.name='Non-Color'
        r=N.new('ShaderNodeMapRange');r.data_type='FLOAT_VECTOR';l(d.outputs['Value'],r.inputs[6]);r.inputs[7].default_value=(0,0,0);r.inputs[8].default_value=(1,1,1);r.inputs[9].default_value=A;r.inputs[10].default_value=[a+b for a,b in zip(A,L)]
        q=N.new('ShaderNodeMix');q.data_type='RGBA';q.blend_type='MULTIPLY';q.inputs[0].default_value=1;l(im.outputs[0],q.inputs[6]);l(r.outputs[1],q.inputs[7])
        E=N.new('ShaderNodeEmission');l(q.outputs[2],E.inputs[0]);l(E.outputs[0],[x for x in N if x.type=='OUTPUT_MATERIAL'][0].inputs[0])
    return m
for i,o in enumerate(json.load(open(f'ecrans/S_{n}.json'))):
    if o.get('g'):
        if o['g'].startswith(('ratons/','vestiaire/','mains/')) and o['g']!='mains/Lampe':m=sculptures.maille(o['g']).copy();m.materials.clear();m.materials.append(mat(o['c'],o['m']=='Neon'))
        else:m=peau(o['g'])
        x=bpy.data.objects.new(str(i),m);R=o['r'];x.matrix_world=K@mu.Matrix.Translation(o['p'])@mu.Matrix((R[0:3],R[3:6],R[6:9])).to_4x4()@mu.Matrix.Diagonal((*o['s'],1))@KI;S.collection.objects.link(x);continue
    b=wed if o['w'] else {'Cylinder':cyl,'Ball':sph}.get(o['f'],cube);m=b.copy();m.materials.clear();m.materials.append(voile(o['c'],o['tr']) if o.get('tr',0)>.02 and o['n']=='Pied' else mat(o['c'],o['m']=='Neon'))
    x=bpy.data.objects.new(str(i),m);R=o['r'];x.matrix_world=K@mu.Matrix.Translation(o['p'])@mu.Matrix((R[0:3],R[3:6],R[6:9])).to_4x4()@mu.Matrix.Diagonal((*o['s'],1));S.collection.objects.link(x)
cam=bpy.data.cameras.new('c');co=bpy.data.objects.new('c',cam);S.collection.objects.link(co);S.camera=co
E,T=(K@mu.Vector((*v(e),1))).to_3d(),(K@mu.Vector((*v(c),1))).to_3d();co.location=E;co.rotation_euler=(T-E).to_track_quat('-Z','Y').to_euler();co.rotation_euler.rotate_axis('Z',math.radians(float(sys.argv[10]) if len(sys.argv)>10 else 0));cam.sensor_fit='VERTICAL';cam.angle=math.radians(float(fov))
S.render.engine='CYCLES';S.cycles.samples=16;S.cycles.max_bounces=0;S.cycles.transparent_max_bounces=16;S.cycles.use_denoising=False;S.view_settings.view_transform='Raw';S.render.film_transparent=True;S.render.resolution_x=W;S.render.resolution_y=H;S.render.filepath=__import__('os').path.abspath(f'ecrans/{sys.argv[11] if len(sys.argv)>11 else chr(83)+chr(95)+n}.png');S.render.image_settings.color_mode='RGBA';bpy.ops.render.render(write_still=True)
