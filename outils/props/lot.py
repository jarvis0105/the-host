# lot.py dossier_glb : réunit les objets faits par une autre session en un seul lot allégé, modeles/props/props.glb (+ props.json pour le simulateur).
# Chaque objet : un maillage, le pied à l'origine, l'avant vers +Z ; tous superposés à l'origine, le jeu les place (S.props dans Salon.luau). Trois repères donnent l'échelle après l'import.
import bpy,sys,os,json,io
import numpy as np
from mathutils import Vector
ICI=os.path.dirname(os.path.abspath(__file__));SRC=sys.argv[1];OUT=os.path.join(ICI,'..','..','modeles','props');sys.path.append(os.path.join(ICI,'..','sculpture'));import endroit
# triangles, côté des images : petits et nombreux d'un côté, uniques et regardés de près de l'autre
PLAN=dict(hub_lustre=(5200,1024),hub_pickup=(7000,1024),manoir_chaise_bascule=(3200,512),chateau_colonne=(2200,512),chateau_orgue=(6500,1024),backrooms_photocopieur=(2600,512),hub_cheminee=(6000,1024),hub_rampe=(2000,512),hub_pilier_escalier=(1000,512),hub_marche=(300,512),
 hub_vitrail=(1200,1024),hub_banniere=(900,512),hub_horloge=(1800,512),hub_globe=(1800,512),hub_gramophone=(2400,512),hub_telescope=(2000,512),hub_malle=(1600,512),hub_porte_garage=(2400,512))
bpy.ops.wm.read_factory_settings(use_empty=True);R=[]
for n in sorted(os.listdir(SRC)):
    n=n[:-4];tri,cote=PLAN.get(n,(2500,512));av=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=os.path.join(SRC,n+'.glb'));N=[o for o in bpy.data.objects if o not in av];o=[o for o in N if o.type=='MESH'][0]
    bpy.context.view_layer.objects.active=o
    for x in bpy.context.selected_objects:x.select_set(False)
    o.select_set(True);mw=o.matrix_world.copy();o.parent=None;o.matrix_world=mw;bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    for x in N:
        if x is not o:bpy.data.objects.remove(x)
    k=sum(len(p.vertices)-2 for p in o.data.polygons)
    if k>tri:
        # d'abord réunir les points doublés aux coutures de l'image, sinon la réduction ouvre des fentes
        bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=.0005);bpy.ops.object.mode_set(mode='OBJECT')
        m=o.modifiers.new('d','DECIMATE');m.ratio=tri/k;m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
    if o.data.has_custom_normals:bpy.ops.mesh.customdata_custom_splitnormals_clear()
    bpy.ops.object.shade_smooth_by_angle(angle=.7)
    o.name=o.data.name=n;mat=o.data.materials[0];mat.name=n
    for t in mat.node_tree.nodes:
        if t.type=='TEX_IMAGE' and t.image and t.image.size[0]>cote:
            im=t.image;im.scale(cote,cote);im.pack()
    P=np.array([v.co for v in o.data.vertices]);J=np.stack([P[:,0],P[:,2],-P[:,1]],1);a,b=J.min(0),J.max(0);R.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=sum(len(p.vertices)-2 for p in o.data.polygons)));print(n,k,'->',R[-1]['tri'],[round(x,1) for x in R[-1]['t']])
for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
    bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);R.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
json.dump(dict(pieces=R),open(OUT+'/props.json','w'));bpy.ops.export_scene.gltf(filepath=OUT+'/props.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=86,export_animations=False)
print('retournés',endroit.retourner(OUT+'/props.glb'));print('LOT',sum(r['tri'] for r in R),'triangles',round(os.path.getsize(OUT+'/props.glb')/1e6,1),'Mo')
