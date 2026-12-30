# Sépare le tiroir (ou le couvercle) des meubles qui se fouillent : une pièce à part, « commode_tiroir », avec sa caisse, taillée dans le meuble lui-même, donc exactement sa couleur et sa matière.
# python3 tiroirs.py : à relancer après patine.py, avant l'envoi des lots meubles, decor, signature et props. Sans effet sur un meuble déjà séparé. Écrit aussi outils/meubles/tiroirs.txt, à recopier dans TIRETTES (Salon.luau).
import json,os,struct,sys
import numpy as np
M=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..','modeles')
# lot, pièce : la façade (x0,x1,y0,y1), à partir de quelle profondeur elle commence, et de combien la caisse s'enfonce ; « haut » : un couvercle, tout ce qui est au-dessus
D={('meubles','commode'):((-1.66,1.66,2.3,3.15),.9,1.7),('decor','bureau'):((1.4,3.2,2.1,2.95),1.2,2.1),('decor','plan_travail'):((-1.1,1.1,2.05,2.86),1.3,2.0),('decor','chevet'):((-.72,.72,.98,1.84),.6,1.1),('decor','chevet_pierre'):((-.47,.47,.53,1.47),.6,1.0),
   ('decor','classeur'):((-1.8,-.09,2.17,3.2),.9,1.5),('signature','poste_bureau'):((1.66,3.14,2.08,2.82),1.35,2.1),('props','hub_malle'):('haut',1.6)}
T={5126:'<f4',5125:'<u4',5123:'<u2',5121:'u1'};N={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}
def groupes(P,I): # les morceaux qui ne se touchent pas
    k={};w=np.array([k.setdefault(tuple(q),len(k)) for q in np.round(P,3)]);a=np.arange(len(k));T_=w[I].reshape(-1,3)
    while 1:
        b=a.copy();m=b[T_].min(1)
        for c in range(3):np.minimum.at(b,T_[:,c],m)
        b=b[b]
        if (b==a).all():return a[T_[:,0]]
        a=b
def boite(a,b,uv,V,U,Nn,F): # une planche ; `uv` : trois points de la façade, d'où elle prend son bois
    a,b=np.array(a,float),np.array(b,float)
    for ax in range(3):
        for s in(0,1):
            u,v=(ax+1)%3,(ax+2)%3;c=[]
            for p,q in((0,0),(1,0),(1,1),(0,1)):
                x=a.copy();x[ax]=(a,b)[s][ax];x[u]=(a,b)[p][u];x[v]=(a,b)[q][v];c.append(x)
            n=np.zeros(3);n[ax]=1 if s else -1;o=len(V)
            for x,(p,q) in zip(c,((0,0),(1,0),(1,1),(0,1))):V.append(x);Nn.append(n);U.append(uv[0]+(uv[1]-uv[0])*(.08+.4*p)+(uv[2]-uv[0])*(.08+.4*q))
            F+=[[o,o+1,o+2],[o,o+2,o+3]] if s else [[o,o+2,o+1],[o,o+3,o+2]]
def faire(lot):
    f=os.path.join(M,lot,lot+'.glb');b=open(f,'rb').read();l=struct.unpack('<I',b[12:16])[0];j=json.loads(b[20:20+l]);B=b[28+l:];J=json.load(open(f[:-3]+'json'));dit=[]
    vues=[B[v.get('byteOffset',0):v.get('byteOffset',0)+v['byteLength']] for v in j['bufferViews']]
    def arr(i):a=j['accessors'][i];return np.frombuffer(vues[a['bufferView']],T[a['componentType']],a['count']*N[a['type']],a.get('byteOffset',0)).reshape(-1,N[a['type']])
    def mettre(prim,P,Nn,U,I,neuf):
        for cle,x,t,ty in(('POSITION',P,5126,'VEC3'),('NORMAL',Nn,5126,'VEC3'),('TEXCOORD_0',U,5126,'VEC2'),(None,I.reshape(-1,1),5125,'SCALAR')):
            x=np.asarray(x,'<f4' if t==5126 else '<u4');a=dict(componentType=t,count=len(x),type=ty)
            if cle=='POSITION':a.update(min=x.min(0).tolist(),max=x.max(0).tolist())
            if neuf:vues.append(x.tobytes());j['bufferViews'].append(dict(buffer=0,target=34962 if cle else 34963));a['bufferView']=len(vues)-1;j['accessors'].append(a);k=len(j['accessors'])-1
            else:
                k=prim['attributes'][cle] if cle else prim['indices'];v=j['accessors'][k]['bufferView'];vues[v]=x.tobytes();a['bufferView']=v;j['accessors'][k]=a
            if cle:prim['attributes'][cle]=k
            else:prim['indices']=k
    noms=[n['name'] for n in j['nodes']]
    for (q,nom),r in D.items():
        if q!=lot or nom+'_tiroir' in noms:continue
        nd=j['nodes'][noms.index(nom)];prim=j['meshes'][nd['mesh']]['primitives'][0];P,Nn,U=(arr(prim['attributes'][c]) for c in('POSITION','NORMAL','TEXCOORD_0'));I=arr(prim['indices']).ravel().astype(int);F=I.reshape(-1,3);g=groupes(P,I);pris=np.zeros(len(F),bool);facade=None;large=0
        for x in np.unique(g):
            v=P[F[g==x].ravel()];lo,hi=v.min(0),v.max(0)
            if r[0]=='haut':ok=lo[1]>=r[1]-.02 or lo[1]>1 and hi[1]>1.9 and hi[2]-lo[2]>1 or lo[1]>1.2 and hi[1]>2.2
            else:(x0,x1,y0,y1),z,_=r;ok=lo[0]>=x0 and hi[0]<=x1 and lo[1]>=y0 and hi[1]<=y1 and lo[2]>=z
            if ok:
                pris|=g==x;s=np.prod((hi-lo)[:2])
                if s>large:large,facade=s,(lo,hi,x)
        assert pris.any(),nom
        def garder(m):o,i=np.unique(F[m],return_inverse=True);return list(P[o]),list(Nn[o]),list(U[o]),[list(t) for t in i.reshape(-1,3)]
        V,Nx,Ux,Fx=garder(pris)
        if r[0]!='haut':
            lo,hi,x=facade;tr=F[g==x];aire=[np.linalg.norm(np.cross(P[t[1]]-P[t[0]],P[t[2]]-P[t[0]])) for t in tr];uv=[U[k].astype(float) for k in tr[int(np.argmax(aire))]]
            w0,w1,b0,b1,z1,z0=lo[0]+.09,hi[0]-.09,lo[1]+.05,hi[1]-.14,lo[2]+.03,lo[2]-r[2];e=.07
            fd=b0+(b1-b0)*.42 # le fond est haut : debout, on voit ce qu'il y a dedans
            for a,c in(((w0+e,fd,z0+e),(w1-e,fd+e,z1)),((w0,b0,z0),(w0+e,b1,z1)),((w1-e,b0,z0),(w1,b1,z1)),((w0+e,b0,z0),(w1-e,b1,z0+e))):boite(a,c,uv,V,Ux,Nx,Fx)
            dit.append(f'{nom} = {{ V({(w0+w1)/2:.3g}, {fd+e:.3g}, {z1:.3g}), V({hi[0]-lo[0]:.3g}, {hi[1]-lo[1]:.3g}, {r[2]:.3g}), {(lo[1]+hi[1])/2:.3g} }}') # au milieu de la façade, sur le fond ; largeur, hauteur, profondeur ; milieu de la façade
        else:lo,hi=np.min(V,0),np.max(V,0);dit.append(f'{nom} = {{ V(0, {lo[1]:.3g}, {lo[2]:.3g}), V({hi[0]-lo[0]:.3g}, {hi[1]-lo[1]:.3g}, {hi[2]-lo[2]:.3g}), true }}')
        a,b_,c,i=garder(~pris);neuf=dict(attributes={},material=prim['material']);mettre(neuf,np.array(V),np.array(Nx),np.array(Ux),np.array(Fx),True);mettre(prim,np.array(a),np.array(b_),np.array(c),np.array(i),False)
        j['meshes'].append(dict(name=nom+'_tiroir',primitives=[neuf]));j['nodes'].append(dict(mesh=len(j['meshes'])-1,name=nom+'_tiroir'));j['scenes'][0]['nodes'].append(len(j['nodes'])-1)
        def fiche(n,V,k):lo,hi=np.min(V,0),np.max(V,0);return dict(n=n,t=(hi-lo).astype(float).tolist(),c=((hi+lo)/2).astype(float).tolist(),tri=k)
        J['pieces']=[fiche(nom,a,len(i)) if x['n']==nom else x for x in J['pieces']]+[fiche(nom+'_tiroir',V,len(Fx))]
        print(lot,nom,'tiroir',len(Fx),'triangles, reste',len(i))
    if not dit:return []
    X=b''
    for v,d in zip(j['bufferViews'],vues):X+=b'\0'*(-len(X)%4);v['byteOffset'],v['byteLength']=len(X),len(d);X+=d
    X+=b'\0'*(-len(X)%4);j['buffers'][0]['byteLength']=len(X);s=json.dumps(j,separators=(',',':')).encode();s+=b' '*(-len(s)%4)
    open(f,'wb').write(struct.pack('<4sII',b'glTF',2,28+len(s)+len(X))+struct.pack('<I4s',len(s),b'JSON')+s+struct.pack('<I4s',len(X),b'BIN\0')+X);json.dump(J,open(f[:-3]+'json','w'));return dit
R=[x for l in dict.fromkeys(k[0] for k in D) for x in faire(l)]
if R:open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'tiroirs.txt'),'w').write(',\n'.join(R)+'\n');print('\n'.join(R))
