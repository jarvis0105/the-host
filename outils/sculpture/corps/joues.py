# joues.py : le chemin d'une larme sur chaque visage sculpté, de la paupière au menton, depuis le centre de l'œil (à l'échelle du jeu). À recopier dans JOUES (Interface.luau).
import bpy,json,mathutils,os
from mathutils.bvhtree import BVHTree
V=mathutils.Vector;M=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','..','modeles','monstres')
for n,bas,r in(('cerf',.30,.034),('bouffon',.46,.03),('creature',.42,.022)):
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=os.path.join(M,n+'.glb'));o=bpy.data.objects['Head'];b=BVHTree.FromPolygons([v.co for v in o.data.vertices],[p.vertices[:] for p in o.data.polygons]);y=max(json.load(open(os.path.join(M,n+'.json')))['yeux'],key=lambda e:e[0]);L=[]
    for k in range(7):
        h=r*.7+(bas-r*.7)*k/6;best=None
        for x in [y[0]*(1-.05*k)+j*.012 for j in(0,-1,1,-2,2,-3,3)]: # vu de face ; un peu de côté si le visage fuit
            c=b.ray_cast(V((x,3,y[1]-h)),V((0,-1,0)))
            if c[0] and (best is None or -c[0].y<best[2]-.12):best=(x,y[1]-h,-c[0].y)
        if best:L.append([round((best[i]-y[i])*1.2,2) for i in range(3)])
    print('JOUE',n,', '.join('J(%g, %g, %g)'%tuple(q) for q in L))
