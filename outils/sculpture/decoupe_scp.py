# decoupe_scp.py source.blend sortie : SCP-096 fait par Meshy, debout bras en croix, devient les morceaux du jeu. Objet « scp », images scp_couleur.png et scp_relief.png dans `sortie`.
# Bras baissés, coupé aux articulations avec un débord, cinq visages tirés de sa bouche (de presque fermée au cri), textures recuites (recuire.py).
import bpy,sys,os,json,pickle,numpy as np,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from scipy.spatial import cKDTree
SRC,OUT=sys.argv[1:3];ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import recuire,endroit
bpy.ops.wm.open_mainfile(filepath=SRC);o=bpy.data.objects['scp'];C=bpy.context;C.view_layer.objects.active=o;o.select_set(True)
# la tête garde ses détails, le reste est réduit davantage
nt=len(o.data.polygons);z_={v.index for v in o.data.vertices if v.co.z>.60 and abs(v.co.x)<.10};nz=sum(all(i in z_ for i in p.vertices) for p in o.data.polygons);g=o.vertex_groups.new(name='v');g.add(list(z_),1.,'REPLACE')
m=o.modifiers.new('a','DECIMATE');m.ratio=1-max(nz-4600,0)/nt;m.vertex_group='v';bpy.ops.object.modifier_apply(modifier='a')
m=o.modifiers.new('b','DECIMATE');m.ratio=17500/len(o.data.polygons);m.vertex_group='v';m.invert_vertex_group=True;bpy.ops.object.modifier_apply(modifier='b');o.data.shade_smooth()
me=o.data;me.calc_loop_triangles();B=np.array([v.co for v in me.vertices]);BN=np.array([v.normal for v in me.vertices]);T=np.array([t.vertices[:] for t in me.loop_triangles]);x,y,z=B.T;a=abs(x);print('triangles',len(T),'tête',nz)
ss=lambda t:(lambda t:t*t*(3-2*t))(np.clip(t,0,1))
EP,CO,PO,HA,GE,CH,TA=.150,.507,.715,.115,-.294,-.755,.25  # épaule, coude, poignet, hanche, genou, cheville, taille
def milieu(q):p=B[q];return (p.min(0)+p.max(0))/2
J0={}
for c,s in(('D',-1),('G',1)):
    k=x*s
    J0['epaule'+c]=milieu((abs(k-EP)<.012)&(z>.4))
    J0['coude'+c],J0['poignet'+c]=milieu(abs(k-CO)<.012),milieu(abs(k-PO)<.010)
    J0['hanche'+c],J0['genou'+c],J0['cheville'+c]=[milieu((abs(z-h)<.012)&(k>.008)&(a<.14)) for h in(HA,GE,CH)]
    J0['epaule'+c]=J0['epaule'+c]-np.array((s*.02,0,0))
J0['taille']=milieu((abs(z-TA)<.012)&(a<.14));J0['cou']=np.array((0,.035,.625));print({k:v.round(3).tolist() for k,v in J0.items()})
# bras baissés : l'angle vient peu à peu, l'épaule garde son volume
def pose(P,N,X0):
    P,N=P.copy(),N.copy()
    for s,c in((1,'G'),(-1,'D')):
        k=np.where(X0[:,2]>.35,X0[:,0]*s,-1)  # les bras seulement
        for piv,ang,w,ax in((J0['coude'+c],-9,ss((k-CO+.03)/.06),0),(J0['epaule'+c],79*s,ss((k-.085)/.125)*np.maximum(ss((X0[:,2]-.43)/.08),k>.17),1)):
            t=np.radians(ang)*w;co,si=np.cos(t),np.sin(t)
            if ax==0:t=np.radians(ang)*w;t=-t;co,si=np.cos(t),np.sin(t)
            for A,p in((P,piv),(N,0*piv)):
                q=A-p
                if ax==1:u=np.stack([q[:,0]*co+q[:,2]*si,q[:,1],-q[:,0]*si+q[:,2]*co],1)  # vers le bas, de face
                else:u=np.stack([q[:,0]*co-q[:,1]*si*-s,q[:,0]*si*-s+q[:,1]*co,q[:,2]],1)  # l'avant-bras un peu vers l'avant
                A[:]=p+u
    return P,N
V,N=pose(B,BN,B)
def poser_un(p):return pose(p[None],np.zeros((1,3)),p[None])[0][0]
ech=6.9/(B[:,2].max()-B[:,2].min());bas=B[:,2].min();cy=J0['hancheD'][1]-.02
jeu=lambda p:np.stack([-p[...,0]*ech,(p[...,2]-bas)*ech-3.64,(p[...,1]-cy)*ech],-1);tour=lambda n:np.stack([-n[...,0],n[...,2],n[...,1]],-1)
G,Gn=jeu(V),tour(N)
NOMS=['Head','UpperTorso','LowerTorso']+[c+m for c in('Left','Right') for m in('UpperArm','LowerArm','Hand','UpperLeg','LowerLeg','Foot')];ix={k:i for i,k in enumerate(NOMS)}
L=np.where(z>TA,ix['UpperTorso'],ix['LowerTorso'])
L[((a<.062)&(z>.637+.55*(y-.02)))|((z>.66)&(a<.12))]=ix['Head']
for c,s in(('Left',1),('Right',-1)):
    k=x*s
    for h,m_ in((HA,'UpperLeg'),(GE,'LowerLeg'),(CH,'Foot')):L[(z<h)&(k>=0)]=ix[c+m_]  # orteils compris
    for h,m_ in((EP,'UpperArm'),(CO,'LowerArm'),(PO,'Hand')):L[(k>h)&(z>.4)]=ix[c+m_]
tl=np.array([np.bincount(q,minlength=len(NOMS)).argmax() for q in L[T]])
bv=BVHTree.FromPolygons([Vector(p) for p in G],T.tolist());cf=G[T].mean(1);nf=np.cross(G[T[:,1]]-G[T[:,0]],G[T[:,2]]-G[T[:,0]]);nf/=np.linalg.norm(nf,axis=1)[:,None]+1e-12;nf*=np.sign((nf*Gn[T].mean(1)).sum(1))[:,None]
epais=np.array([bv.ray_cast(Vector(cf[i]-nf[i]*.004),Vector(-nf[i]),.07)[0] is None for i in range(len(T))])
MO,REPOS=[],{}
def visage(P,s):  # la bouche s'allonge ou se referme : ce qui est entre les lèvres est étiré, le menton suit, le cou reste
    zh,zb=.730,.640;f=ss((-.045-P[:,1])/.045)*ss((.075-abs(P[:,0]))/.02)*ss((P[:,2]-.585)/.02);d=np.where(P[:,2]>zh,0,np.where(P[:,2]>zb,(zh-P[:,2]),zh-zb))
    d=np.where(P[:,2]>zh,0,d);return P+np.array((0,0,1))*(d*(1-s)*f)[:,None]+np.array((1,0,0))*(-P[:,0]*np.clip(s-1,0,1)*.45*f*ss((zh-P[:,2])/.03))[:,None]
for i,k in enumerate(NOMS):
    moi=tl==i;mv=np.unique(T[moi]);bord=np.intersect1d(mv,np.unique(T[~moi]));d=cKDTree(G[bord]).query(G)[0];ext=(~moi)&(d[T].max(1)<(.13 if k in('UpperTorso','Head') else .17))&((k!='Head')|(a[T].max(1)<.055))&epais
    cou=(k=='Head')|((k=='UpperTorso')&(z>.60)&(a<.07));G2=G-Gn*np.where(cou,np.minimum(.02+.6*d,.075),np.minimum(.015+.28*d,.07))[:,None];  # au cou, le débord rentre franchement : la tête peut faire demi-tour
    f1,f2=T[moi],T[ext];u=np.unique(f2);re=np.full(len(V),-1);re[mv]=np.arange(len(mv));r2=np.full(len(V),-1);r2[bord]=re[bord];q=u[r2[u]<0];r2[q]=len(mv)+np.arange(len(q))
    idx=np.concatenate([mv,q]);Vk,Nk,Fk=np.concatenate([G[mv],G2[q]]),Gn[idx],np.concatenate([re[f1],r2[f2]]);REPOS[k]=(B[idx],BN[idx],len(Fk));nb=len(Fk)
    b=bmesh.new();vs=[b.verts.new(p) for p in Vk];b.verts.index_update();peau=[]  # le bouchon
    for f in Fk:
        try:peau.append(b.faces.new([vs[j] for j in f]))
        except ValueError:pass
    r=bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0)['faces'];r=bmesh.ops.triangulate(b,faces=r)['faces'];bmesh.ops.recalc_face_normals(b,faces=b.faces);b.normal_update();sens=sum(1 if f.normal.dot(Vector(Nk[f.verts[0].index]))>0 else -1 for f in peau);Fc=np.array([[v.index for v in f.verts][::1 if sens>0 else -1] for f in r],int).reshape(-1,3);b.free()
    if k in('Head','UpperTorso'):Fc=Fc[:0]  # au cou, un bouchon ressortirait
    if k=='LowerTorso' and len(Fc):Fc=Fc[Vk[Fc].mean(1)[:,1]<jeu(J0['hancheD'])[1]+.1]  # ni à la taille
    if len(Fc):W=Vk[Fc];n_=np.cross(W[:,1]-W[:,0],W[:,2]-W[:,0]);n_/=np.linalg.norm(n_,axis=1)[:,None]+1e-12;Fk=np.concatenate([Fk,len(Vk)+np.arange(len(Fc)*3).reshape(-1,3)]);Vk=np.concatenate([Vk,W.reshape(-1,3)]);Nk=np.concatenate([Nk,np.repeat(n_,3,0)])
    Uk=np.zeros((len(Fk),3,2),'f4')
    if k!='Head':MO.append((k,Vk,Nk,Uk,Fk,0));continue
    for nom,s in(('Head',.30),('Quart',.52),('Mi',.78),('Trois',1.05),('Cri',1.36)):
        Vg=Vk+(jeu(visage(B[idx],s))-jeu(B[idx]));fn=lambda A:np.cross(A[Fk[:,1]]-A[Fk[:,0]],A[Fk[:,2]]-A[Fk[:,0]]);un=lambda q:q/(np.linalg.norm(q,axis=1)[:,None]+1e-12);a0,a1=np.zeros_like(Vk),np.zeros_like(Vk)
        for c in range(3):np.add.at(a0,Fk[:,c],fn(Vk));np.add.at(a1,Fk[:,c],fn(Vg))
        sg=np.sign((un(a0)*Nk).sum(1))[:,None];MO.append((nom,Vg,un(Nk+sg*un(a1)-sg*un(a0)),Uk,Fk,0))
b0=BVHTree.FromPolygons([Vector(p) for p in B],T.tolist());yeux=[]
for s in(-1,1):h=b0.ray_cast(Vector((s*.0245,-1,.789)),Vector((0,1,0)))[0];print('œil',tuple(h));yeux.append(jeu(np.array((s*.0245,h.y+.001,.789))).tolist())
J={k:jeu(poser_un(v)).tolist() for k,v in J0.items()}
MO=recuire.recuire(SRC,'scp',MO,REPOS,OUT,relief=OUT+'/scp_relief.png',poil=False)
def mat(nom,q):
    m=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.62
    im=lambda p,c:(lambda n:(setattr(n,'image',bpy.data.images.load(p)),setattr(n.image.colorspace_settings,'name','sRGB' if c else 'Non-Color'),n)[2])(t.nodes.new('ShaderNodeTexImage'))
    t.links.new(im(OUT+'/scp_%s.png'%q,1).outputs[0],b.inputs['Base Color']);n=t.nodes.new('ShaderNodeNormalMap');t.links.new(im(OUT+'/scp_%s_r.png'%q,0).outputs[0],n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal']);return m
MA=[mat('Peau','corps'),None,mat('Visage','tete')];COUL,RAY=[.66,.86,1],.022;Rj=[];tot=0
for nom,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0)),('RepOeilD',yeux[0]),('RepOeilG',yeux[1])):
    v=np.array([[i*.02+p[0],j*.02+p[1],k*.02+p[2]] for i in(-1,1) for j in(-1,1) for k in(-1,1)]);MO.append((nom,v,v,np.full((12,3,2),.001),np.array([[0,1,3],[0,3,2],[4,7,5],[4,6,7],[0,5,1],[0,4,5],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]),0))
for k,Vk,Nk,Uk,Fk,m in MO:
    e=bpy.data.meshes.new(k);e.from_pydata([(float(p),-float(r),float(q)) for p,q,r in Vk],[],Fk.tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(Uk,'f4').ravel());e.materials.append(MA[m]);e.shade_smooth()
    if k[:3]!='Rep':e.normals_split_custom_set([(float(p),-float(r),float(q)) for p,q,r in Nk[Fk].reshape(-1,3)])
    C=bpy.context;C.scene.collection.objects.link(bpy.data.objects.new(k,e));tot+=len(Fk);l,h=Vk.min(0),Vk.max(0);Rj.append(dict(n=k,t=(h-l).tolist(),c=((l+h)/2).tolist(),tri=len(Fk)))
json.dump(dict(pieces=Rj,yeux=yeux,joints=J,coul=COUL,ray=RAY),open(OUT+'/creature.json','w'));pickle.dump(dict(P=[],yeux=yeux,joints=J,coul=COUL,ray=RAY),open(OUT+'/creature.pkl','wb'))
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/creature.blend');bpy.ops.export_scene.gltf(filepath=OUT+'/creature.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False)
print('retournés',endroit.retourner(OUT+'/creature.glb'));print('DECOUPE',tot,{r['n']:r['tri'] for r in Rj if r['n'][:3]!='Rep'})
