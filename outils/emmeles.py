# emmeles.py [filtre] : compte les triangles du voleur qui traversent ceux du chasseur, à chaque instant d'une mise à mort vue par un copain (après IMAGES=1 SERRE=1 node test_morts.mjs).
# La main et l'avant-bras gauches serrent : ils ont le droit de toucher. Tout le reste (tête, bois, buste, jambes, bras droit) doit donner 0.
import sys,json,glob,bpy,mathutils
from mathutils.bvhtree import BVHTree
from sculptures import maille
filtre=sys.argv[1] if len(sys.argv)>1 else '';faute=0;arbres={}
C=mathutils.Matrix(((1,0,0,0),(0,0,-1,0),(0,1,0,0),(0,0,0,1))) # axes de Roblox vers ceux de Blender
def arbre(x):
    r,p,s=x['r'],x['p'],x['s'];M=mathutils.Matrix(((r[0],r[1],r[2],p[0]),(r[3],r[4],r[5],p[1]),(r[6],r[7],r[8],p[2]),(0,0,0,1)))
    G=C@M@C.inverted()@mathutils.Matrix.Diagonal((s[0],s[2],s[1],1))
    if not x.get('g'): # un bloc : le voleur de secours, à la taille d'un avatar
        return BVHTree.FromPolygons([G@mathutils.Vector((a-.5,b-.5,c-.5)) for a in(0,1) for b in(0,1) for c in(0,1)],[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)])
    m=maille(x['g']);return BVHTree.FromPolygons([G@v.co for v in m.vertices],[tuple(q.vertices) for q in m.polygons])
for f in sorted(glob.glob('mort_temoin_*_decor.json')):
    if filtre not in f:continue
    L=json.load(open(f));lui=[x for x in L if x.get('g') and x.get('q')=='Lui'];proie=[x for x in L if x.get('q')=='Raton' and x['tr']<.9];t={}
    A=[(x['g'],arbre(x)) for x in lui if x['g'].split('/')[1]not in('LeftHand','LeftLowerArm') and x['tr']<.9]
    for x in proie:
        a=arbre(x)
        for nom,b in A:
            n=len(a.overlap(b))
            if n:k=nom.split('/')[1]+'>'+x['n'];t[k]=t.get(k,0)+n
    faute+=bool(t);print('RATE' if t else 'ok  ',f[12:-11],len(lui),len(proie),t or '')
print('RATE' if faute else "TOUT BON : rien ne se traverse");sys.exit(bool(faute))
