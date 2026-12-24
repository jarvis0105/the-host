# joues.py : le chemin d'une larme sur chaque visage sculpté, de la paupière au menton, depuis le centre de l'œil (à l'échelle du jeu). À recopier dans UI.JOUES (Interface.luau).
import bpy,pickle,mathutils
from mathutils.bvhtree import BVHTree
V=mathutils.Vector
for n,bas in(('cerf',.50),('chevalier',.46),('creature',.62)):
    bpy.ops.wm.open_mainfile(filepath=n+'.blend');d=pickle.load(open(n+'.pkl','rb'));o=bpy.data.objects['Head'];M=o.matrix_world
    b=BVHTree.FromPolygons([M@v.co for v in o.data.vertices],[p.vertices[:] for p in o.data.polygons]);y=max(d['yeux'],key=lambda e:e[0]);r=d.get('ray',.05);L=[]
    for k in range(7):
        h=r*.7+(bas-r*.7)*k/6;best=None
        for x in [y[0]*(1-.05*k)+j*.012 for j in(0,-1,1,-2,2,-3,3)]:  # vu de face ; un peu de côté si le visage fuit
            c=b.ray_cast(V((x,3,y[1]-h)),V((0,-1,0)))
            if c[0] and (best is None or -c[0].y<best[2]-.12):best=(x,y[1]-h,-c[0].y)
        if best:L.append([round((best[i]-y[i])*1.2,3) for i in range(3)])
    print(n,y,r,L)
