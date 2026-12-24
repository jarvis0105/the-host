# armure.py : la statue du château, d'un seul tenant et allégée, d'après modeles/monstres/chevalier.glb (40 000 triangles). Épée plantée devant elle, visière noire. Pied à l'origine, avant vers +Z.
import bpy,os,math,json
import numpy as np
from mathutils import Matrix,Vector
ICI=os.path.dirname(os.path.abspath(__file__));M=os.path.join(ICI,'..','..','modeles')
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=M+'/monstres/chevalier.glb');L=[]
for o in list(bpy.data.objects):
    if o.type!='MESH':continue
    n=o.name.split('.')[0]
    if n in('Mi','Cri') or n.startswith('Rep'):bpy.data.objects.remove(o);continue
    o.data.transform(o.matrix_world);o.parent=None;o.matrix_world=Matrix();L.append((n,o))
for n,o in L:
    s=1 if n.startswith('Right') else -1
    if n.endswith(('LowerArm','Hand')): # les deux mains se rejoignent sur la garde
        c=Vector((s*1.19,-.05,.4));q=Vector((0,0,-1)).rotation_difference(Vector((s*.12,1.0,.5))-c);o.data.transform(Matrix.Translation(c)@q.to_matrix().to_4x4()@Matrix.Translation(-c))
    if n=='Arme':o.data.transform(Matrix.Translation((0,1.12,.42))@Matrix.Rotation(-math.pi/2,4,'X')@Matrix.Translation((-1.1,0,1.04)))
bpy.ops.object.select_all(action='DESELECT')
for _,o in L:o.select_set(True)
bpy.context.view_layer.objects.active=L[0][1];bpy.ops.object.join();o=bpy.context.object;o.data.transform(Matrix.Rotation(math.pi,4,'Z')@Matrix.Translation((0,0,-min(v.co.z for v in o.data.vertices))))
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=.001);bpy.ops.object.mode_set(mode='OBJECT')
k=sum(len(p.vertices)-2 for p in o.data.polygons);m=o.modifiers.new('d','DECIMATE');m.ratio=5000/k;m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
if o.data.has_custom_normals:bpy.ops.mesh.customdata_custom_splitnormals_clear()
bpy.ops.object.shade_smooth_by_angle(angle=.8);o.name=o.data.name='armure'
os.makedirs(M+'/decor/detail',exist_ok=True)
for t in o.data.materials[0].node_tree.nodes:
    if t.type=='TEX_IMAGE' and t.image and t.image.size[0]>1024:t.image.scale(1024,1024);t.image.pack()
bpy.ops.export_scene.gltf(filepath=M+'/decor/detail/armure.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False);print('ARMURE',k,'->',len(o.data.polygons),[round(x,2) for x in o.dimensions])
