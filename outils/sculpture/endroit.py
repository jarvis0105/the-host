# endroit.py modele.glb … : remet à l'endroit les morceaux dont les faces regardent vers l'intérieur (Roblox n'affiche pas l'envers d'une face ; Blender, si).
# Le sens des triangles et les normales changent ensemble : la texture et le relief peint restent justes. Sans effet sur un modèle déjà bon.
import json,struct,sys
import numpy as np
def lire(f):
    b=open(f,'rb').read();n=struct.unpack('<I',b[12:16])[0];return b[:20+n+8],json.loads(b[20:20+n]),bytearray(b[28+n:])
def vue(j,bn,i):
    a=j['accessors'][i];v=j['bufferViews'][a['bufferView']];t={5126:'<f4',5125:'<u4',5123:'<u2'}[a['componentType']];c={'SCALAR':1,'VEC3':3}[a['type']]
    assert 'byteStride' not in v
    return np.frombuffer(bn,t,a['count']*c,v.get('byteOffset',0)+a.get('byteOffset',0)).reshape(-1,3)
def volume(P,I):return np.einsum('ij,ij->i',P[I[:,0]],np.cross(P[I[:,1]],P[I[:,2]])).sum()/6
def retourner(f):
    tete,j,bn=lire(f);faits=[];vus=set()
    for nd in j['nodes']:
        for p in j['meshes'][nd['mesh']]['primitives'] if 'mesh' in nd else []:
            if nd['name'].startswith('Rep') or p['indices'] in vus:continue
            P=vue(j,bn,p['attributes']['POSITION']).astype(float);P=P-P.mean(0);I=vue(j,bn,p['indices'])
            if volume(P,I.astype(int))<0:
                assert 'TANGENT' not in p['attributes'];vus.add(p['indices'])
                I[:]=I[:,::-1].copy();N=vue(j,bn,p['attributes']['NORMAL']);N*=-1;faits.append(nd['name'])
    if faits:open(f,'wb').write(tete+bytes(bn))
    return faits
if __name__=='__main__':
    for f in sys.argv[1:]:print(f,len(retourner(f)),'morceaux retournés')
