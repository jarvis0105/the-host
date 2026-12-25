# lance des rayons de partout sur les pièces d'une tête : quelle pièce montre son envers en premier ?
import bpy,json,struct,numpy as np,collections,sys
from mathutils.bvhtree import BVHTree
b=open('modeles/monstres/ratons.glb','rb').read();l=struct.unpack('<I',b[12:16])[0];g=json.loads(b[20:20+l]);o=28+l;A=g['accessors'];BV=g['bufferViews']
def rd(i):
    a=A[i];v=BV[a['bufferView']];t={5126:'<f4',5125:'<u4',5123:'<u2'}[a['componentType']];c={'SCALAR':1,'VEC3':3}[a['type']];return np.frombuffer(b,t,a['count']*c,o+v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,c)
V,F,N=[],[],[];d=0
for n in g['nodes']:
    q=n['name'].split('_')
    if q[0]!='Head' or q[1] not in('Poil','Noir','Blanc','OreilleD','OreilleG','PavillonD','PavillonG','Truffe','Bouche'):continue
    p=g['meshes'][n['mesh']]['primitives'][0];v=rd(p['attributes']['POSITION'])+np.array(n.get('translation',[0,0,0]));t=rd(p['indices']).reshape(-1,3).astype(int);V.append(v);F.append(t+d);N+=[n['name']]*len(t);d+=len(v)
V,F=np.concatenate(V),np.concatenate(F);T=BVHTree.FromPolygons(V.tolist(),F.tolist());c=(V.min(0)+V.max(0))/2;r=np.random.default_rng(1);C=collections.Counter();ex={}
G=np.cross(V[F[:,1]]-V[F[:,0]],V[F[:,2]]-V[F[:,0]])
for _ in range(60000):
    u=r.normal(size=3);u/=np.linalg.norm(u);w=r.normal(size=3);w=np.cross(u,w);w/=np.linalg.norm(w);s=c+u*5+w*r.uniform(0,1.3);h=T.ray_cast(s.tolist(),(-u).tolist())
    if h[3] is not None and G[h[2]]@(-u)>0:C[N[h[2]]]+=1;ex.setdefault(N[h[2]],[]).append(np.round(h[0],2).tolist())
print(sum(C.values())/600,'% ',C);[print(k,x[:6]) for k,x in ex.items()]
