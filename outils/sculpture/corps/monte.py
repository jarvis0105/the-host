# monte.py nom [cote] : maille en parallèle, allège et déplie dans Blender, range tout dans nom_m.pkl
import sys,importlib,pickle,time,os
os.environ['OMP_NUM_THREADS']='1'
import numpy as np
from multiprocessing import Pool
n=sys.argv[1];M=importlib.import_module(n);M.PIECES=[p for p in M.PIECES if p.nom in os.environ.get('SEUL',p.nom).split(',')]
def un(i):
    V,F=M.PIECES[i].maille();return V,F
if __name__=='__main__':
    t0=time.time()
    with Pool(4) as p:R=p.map(un,range(len(M.PIECES)),chunksize=1)
    print('mailles %.0fs'%(time.time()-t0),sum(len(f) for _,f in R),flush=True)
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True);O=[]
    for i,(p,(V,F)) in enumerate(zip(M.PIECES,R)):
        me=bpy.data.meshes.new('p%d'%i);me.from_pydata([(float(x),float(-z),float(y)) for x,y,z in V],[],F.tolist());o=bpy.data.objects.new('p%d'%i,me);bpy.context.scene.collection.objects.link(o)
        if hasattr(p,'cible'):
            k=o.modifiers.new('d','DECIMATE');k.ratio=min(1,p.cible/len(F));dg=bpy.context.evaluated_depsgraph_get();m2=bpy.data.meshes.new_from_object(o.evaluated_get(dg));o.modifiers.clear();o.data=m2
        o.data.shade_smooth();O.append(o)
    bpy.ops.object.select_all(action='DESELECT')
    for o in O:o.select_set(True)
    bpy.context.view_layer.objects.active=O[0];bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=np.radians(62),island_margin=.0015,area_weight=.3,correct_aspect=False,scale_to_bounds=False)
    bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale()
    # le visage mérite plus de texture que les bottes
    bpy.ops.object.mode_set(mode='OBJECT')
    for o,p in zip(O,M.PIECES):
        k=getattr(M,'FIN',{}).get(p.nom,1.)
        if k!=1:
            l=o.data.uv_layers.active.data;a=np.empty(len(l)*2,'f4');l.foreach_get('uv',a);l.foreach_set('uv',a*k)
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(margin=.0018,rotate=True);bpy.ops.object.mode_set(mode='OBJECT')
    out=[]
    for o,p in zip(O,M.PIECES):
        me=o.data;me.calc_loop_triangles();T=np.array([t.loops[:] for t in me.loop_triangles]);vi=np.empty(len(me.loops),'i4');me.loops.foreach_get('vertex_index',vi);uv=np.empty(len(me.loops)*2,'f4');me.uv_layers.active.data.foreach_get('uv',uv);co=np.empty(len(me.vertices)*3,'f4');me.vertices.foreach_get('co',co);nn=np.empty(len(me.vertices)*3,'f4');me.vertices.foreach_get('normal',nn)
        c=co.reshape(-1,3)[:,[0,2,1]]*[1,1,-1];nn=nn.reshape(-1,3)[:,[0,2,1]]*[1,1,-1];out.append(dict(os=p.os,nom=p.nom,V=c,N=nn,L=vi,T=T,uv=uv.reshape(-1,2)))
    pickle.dump(out,open(n+'_m.pkl','wb'));print({p['nom']:len(p['T']) for p in out},'total',sum(len(p['T'])*(2 if q.miroir else 1) for p,q in zip(out,M.PIECES)),'%.0fs'%(time.time()-t0))
