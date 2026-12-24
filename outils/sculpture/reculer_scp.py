# reculer_scp.py creature.glb : la mâchoire de SCP-096 avance moins (remarque du créateur). Une seule fois par modèle reçu.
import bpy,sys,os,json
import numpy as np
sys.path.append(os.path.dirname(os.path.abspath(__file__)));import endroit
B=sys.argv[1];bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=B);J=json.load(open(B[:-4]+'.json'))
def d(v,a,b):t=np.clip((v-a)/(b-a),0,1);return t*t*(3-2*t)
for n in('Head','Quart','Mi','Trois','Cri'):
    o=bpy.data.objects[n];P=np.array([v.co for v in o.data.vertices]);z,y=-P[:,1],P[:,2];w=(1-d(y,2.38,2.72))*d(-z,.25,.5);z2=np.where(z<-.25,-.25+(z+.25)*(1-.27*w),z);P[:,1]=-z2;o.data.vertices.foreach_set('co',P.ravel().astype('f4'));o.data.update()
    G=np.stack([P[:,0],P[:,2],-P[:,1]],1);a,b=G.min(0),G.max(0);[p.update(t=(b-a).tolist(),c=((a+b)/2).tolist()) for p in J['pieces'] if p['n']==n];print('RECUL',n,abs(z2-z).max().round(3))
json.dump(J,open(B[:-4]+'.json','w'));bpy.ops.export_scene.gltf(filepath=B,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False);print('RECUL',endroit.retourner(B))
