# affiner_cerf.py entree.glb entree.json sortie_dossier : le cerf plus élancé, d'après les remarques du créateur (24 décembre 2026).
# Tout est une déformation douce du modèle reçu, donc textures et triangles ne changent pas : museau long et droit, cou dégagé, col plus bas, bois plus hauts et plus larges, dents rentrées, corps affiné.
# Repère du jeu : x, y (haut), z (l'avant vers -z). Imprime la ligne à recopier dans STATURES.cerf (Catalogue.luau).
import bpy,sys,os,json,math,collections
import numpy as np
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import endroit
SRC,JS,OUT=sys.argv[1:4];CX,SOL=.02,-3.64
def d(v,a,b):t=np.clip((v-a)/(b-a),0,1);return t*t*(3-2*t)
LEVE,LARG,HAUT,PROF=.38,.84,1.03,.86 # la tête monte ; le corps : largeur, hauteur, épaisseur
def corps(p):return np.stack([CX+(p[:,0]-CX)*LARG,SOL+(p[:,1]-SOL)*HAUT,.1+(p[:,2]-.1)*PROF],1)
def torse(p):
    q=p.copy();y=q[:,1];q[:,1]=np.where(y>2.5,2.5+(y-2.5)*.5,y);return corps(q) # le col, rabattu
BASE=corps(np.array([[.05,2.3,0.]]))[0]-np.array([.05,2.3,0.])
def tete(p,bois=True):
    q=p.copy();x,y,z=q.T.copy();mx=-.03
    # les bois : à part du crâne et de sa touffe
    cote=np.where(x>mx,1,-1);bx,by,bz=mx+cote*.36,3.34,-.68;hors=np.sqrt((x-bx)**2+(y-by)**2*1.2+(z-bz)**2)
    est=(d(abs(x-mx),.36,.5)*d(y,3.12,3.24) if bois else 0*x);w=est*d(hors,.03,.45)
    a=np.radians(13)*cote;dx,dy,dz=(x-bx)*1.13,(y-by)*1.30,(z-bz)*.98;X=dx*np.cos(a)-dy*np.sin(a)*.35;Y=dy*np.cos(a)+dx*np.sin(a)
    croc=est*d(-z,1.05,1.5);Y=np.where(y<3.5,Y+croc*(3.5-y)*.45,Y) # l'andouiller de devant ne pend plus devant les yeux
    q[:,0]+=w*(bx+X-x);q[:,1]+=w*(by+Y-y);q[:,2]+=w*(bz+dz-z);f=1-est
    # le museau : plus long, à peine plus étroit, sa pointe moins effilée
    t=np.clip((-.98-z)/.87,0,1.1)*f;s=d(-z,.98,1.3)*f
    q[:,2]-=.36*t**1.15
    axe=2.80-.36*t;dessus=d(y-axe,-.05,.18);q[:,1]+=dessus*(.24*d(t,.15,.9)-.05*np.sin(np.pi*np.clip(t,0,1)))
    q[:,0]=q[:,0]+s*(mx-q[:,0])*(.12-.16*d(t,.6,1))
    joue=d(-z,.35,.7)*(1-d(-z,1.15,1.6))*(1-d(y,2.75,3.0))*f;q[:,0]+=joue*(mx-q[:,0])*.26;q[:,1]+=joue*.05 # moins de volume sous la joue
    # le cou : on tire la tête vers le haut, et ce qu'on découvre s'affine
    l=np.maximum(d(y,1.95,2.85),d(-z,.42,.72));cou=(1-d(-z,.45,.8))*d(y,1.95,2.45)*(1-d(y,2.85,3.2))*f
    q[:,0]+=cou*(.03-q[:,0])*.34;q[:,2]+=cou*(-.12-q[:,2])*.22
    # la tête pique un peu du nez, autour de la nuque
    a=np.radians(7)*l;dy,dz=q[:,1]-3.0,q[:,2]+.35;q[:,1]=3.0+dy*np.cos(a)+dz*np.sin(a);q[:,2]=-.35+dz*np.cos(a)-dy*np.sin(a)
    q[:,1]+=LEVE*l;q[:,2]-=.02*l;return q+BASE
def normale(f,p,n): # la normale suit la déformation
    u=np.cross(n,np.where(abs(n[:,:1])<.9,[[1.,0,0]],[[0,1.,0]]));u/=np.linalg.norm(u,axis=1)[:,None]+1e-12;v=np.cross(n,u);e=2e-3;r=np.cross(f(p+u*e)-f(p-u*e),f(p+v*e)-f(p-v*e));return r/(np.linalg.norm(r,axis=1)[:,None]+1e-15)
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=SRC);J=json.load(open(JS))
jeu=lambda a:np.stack([a[:,0],a[:,2],-a[:,1]],1);ble=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1)
CH=np.array([-.091,2.5,-.385])
def fermer(p):a=math.radians(3.5);y,z=p[:,1]-CH[1],p[:,2]-CH[2];return np.stack([p[:,0],CH[1]+y*math.cos(a)-z*math.sin(a),CH[2]+z*math.cos(a)+y*math.sin(a)],1)
def ilots(o,P):
    k={};rep=[k.setdefault(tuple(np.round(q,4)),i) for i,q in enumerate(P)];par=list(range(len(P)))
    def fd(a):
        while par[a]!=a:par[a]=par[par[a]];a=par[a]
        return a
    for q in o.data.polygons:
        v=[rep[i] for i in q.vertices]
        for a in v[1:]:par[fd(a)]=fd(v[0])
    C=collections.defaultdict(list)
    for i in range(len(P)):C[fd(rep[i])].append(i)
    return C.values()
R=[]
def couleur(o): # la couleur de chaque face, lue dans son image
    im=[x.image for x in o.data.materials[0].node_tree.nodes if x.type=='TEX_IMAGE' and x.image.colorspace_settings.name=='sRGB'][0];W_,H_=im.size;px=np.array(im.pixels[:],'f4').reshape(H_,W_,4)[...,:3];uv=o.data.uv_layers.active.data
    return np.array([px[int(u[1]%1*(H_-1)),int(u[0]%1*(W_-1))] for u in(np.mean([uv[l].uv[:] for l in f.loop_indices],0) for f in o.data.polygons)]),px
def nettoyer(o): # la tête reçue emporte des bouts de chemise et des bouchons noirs, cachés par l'ancien col
    import bmesh
    C_,px=couleur(o);bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();x=[]
    for f in bm.faces:
        c=f.calc_center_median();y,z=c.z,-c.y;r,g,b=C_[f.index]
        if y<3.12 and z>-.44 or y<3.3 and z>-.75 and (r>1.75*g and r>.10 or max(r,g,b)<.06) or y<3.3 and z>-.12:x.append(f)
    bmesh.ops.delete(bm,geom=x,context='FACES')
    bm.to_mesh(o.data);bm.free();print('nettoye',len(x));return px
def nuque(px,mat): # le cou neuf : un fourreau de pelage, de l'intérieur du col jusque sous le crâne
    # niveaux : hauteur, centre z, demi-largeur, demi-profondeur, déjà dans la forme finale
    N=[(1.95,.12,.34,.24),(2.3,.08,.38,.30),(2.6,.0,.385,.385),(2.8,-.03,.36,.415),(3.0,-.06,.325,.405),(3.25,-.10,.305,.39),(3.5,-.15,.315,.39),(3.75,-.20,.335,.41),(3.95,-.30,.30,.38)]
    seg,K_=40,28;ys=np.linspace(N[0][0],N[-1][0],K_);T=[np.interp(ys,[q[0] for q in N],[q[i] for q in N]) for i in(1,2,3)];V_,F_,U_=[],[],[];rg=np.random.default_rng(4);ph=rg.uniform(0,6.28,8)
    for i,y in enumerate(ys):
        for j in range(seg+1):
            a=2*math.pi*(j%seg)/seg;dos=max(0,math.cos(a));m=1+.025*math.sin(5*a+ph[0]+i*.35)+.018*math.sin(11*a+ph[1]-i*.6)+.05*dos*math.sin(i*1.15+ph[2])**2 # des muscles, et la crinière qui déborde dans le dos
            V_.append((.03+math.sin(a)*T[1][i]*m,y,T[0][i]+math.cos(a)*T[2][i]*m));U_.append((j/seg,i/(K_-1)))
    for i in range(K_-1):
        for j in range(seg):p=i*(seg+1)+j;F_.append((p,p+1,p+seg+2,p+seg+1))
    e=bpy.data.meshes.new('Cou');e.from_pydata([(x,-z,y) for x,y,z in V_],[],F_);u=e.uv_layers.new(name='UVMap').data
    for f in e.polygons:
        f.use_smooth=True
        for l in f.loop_indices:u[l].uv=U_[e.loops[l].vertex_index]
    # le pelage : des poils peints, dans les tons relevés sur la tête
    h,w=512,1024;Y,X=np.mgrid[0:h,0:w];img=np.zeros((h,w),'f4');yy=np.zeros((h,w),'f4')
    for _ in range(26000):
        x0,y0=rg.uniform(0,w),rg.uniform(0,h);L_=int(rg.uniform(14,38));ton=rg.uniform(-1,1);pe=rg.normal(0,.16)
        t=np.arange(L_);xx=(x0+t*pe+np.sin(t*.09+x0)*1.2).astype(int)%w;ye=np.clip((y0-t).astype(int),0,h-1);k=np.sin(np.pi*t/L_);img[ye,xx]=img[ye,xx]*(1-k)+ton*k
    tache=sum(np.sin(X*2*np.pi*a/w+Y*b/h*6.28+c) for a,b,c in((2,1.3,.4),(3,2.1,2.),(5,.7,4.)))/3
    dos=np.cos(X/w*2*np.pi);v=.55+.34*img+.12*tache-.20*np.clip(dos,0,1)-.10*(Y/h<.2)
    sombre,clair=np.array([.085,.066,.055]),np.array([.30,.235,.185]);rgb=sombre+(clair-sombre)*np.clip(v,0,1)[...,None]
    i=bpy.data.images.new('cerf_cou',w,h);i.colorspace_settings.name='sRGB';i.pixels.foreach_set(np.concatenate([rgb,np.ones((h,w,1))],2).astype('f4').ravel());i.pack()
    gx,gy=np.gradient(img)[1],np.gradient(img)[0];nn=np.stack([-gx*.5,-gy*.5,np.ones_like(img)],2);nn/=np.linalg.norm(nn,axis=2)[...,None];r=bpy.data.images.new('cerf_cou_r',w,h);r.colorspace_settings.name='Non-Color';r.pixels.foreach_set(np.concatenate([nn*.5+.5,np.ones((h,w,1))],2).astype('f4').ravel());r.pack()
    m=bpy.data.materials.new('Cou');m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.85
    def tx(q):n=t.nodes.new('ShaderNodeTexImage');n.image=q;return n.outputs[0]
    t.links.new(tx(i),b.inputs['Base Color']);n=t.nodes.new('ShaderNodeNormalMap');t.links.new(tx(r),n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal']);e.materials.append(m);o=bpy.data.objects.new('Cou',e);bpy.context.scene.collection.objects.link(o)
    W=np.array(V_);a,b=W.min(0),W.max(0);R.append(dict(n='Cou',t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(F_)*2))
nuque(nettoyer(bpy.data.objects['Head']),None)
def ourlet(o): # des éclats noirs dépassaient du col
    import bmesh
    C_,_=couleur(o);bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();x=[f for f in bm.faces if f.calc_center_median().z>2.3 and max(C_[f.index])<.035];bmesh.ops.delete(bm,geom=x,context='FACES');bm.to_mesh(o.data);bm.free();print('nettoye col',len(x))
ourlet(bpy.data.objects['UpperTorso'])
for o in list(bpy.data.objects):
    if o.type!='MESH' or o.name=='Cou':continue
    n=o.name;P=np.array([v.co for v in o.data.vertices]);P=jeu(P)
    if n in('RepO','RepX','RepY'):f=lambda p:p
    elif n in('Head','Palais','Crocs','OreilleD','OreilleG','RepOeilD','RepOeilG'):f=(lambda p:tete(p,True)) if n=='Head' else (lambda p:tete(p,False))
    elif n=='Machoire':f=lambda p:tete(fermer(p),False)
    elif n=='UpperTorso':f=torse
    elif n=='Arme':c=np.array([[1.458,-.733,-.036]]);v=(corps(c)-c)[0];f=lambda p,v=v:p+v # la hache garde sa taille
    else:f=corps
    if n in('Crocs','Machoire'): # les dents rentrent : à peine visibles gueule fermée, encore là quand elle s'ouvre
        Q=P.copy();nb=0;H=[]
        for i in ilots(o,P):
            s=P[i];h=np.ptp(s[:,1])
            if np.ptp(s[:,2])<.2 and np.ptp(s[:,0])<.2 and len(i)<400: # une dent
                b=s[:,1].max() if n=='Crocs' else s[:,1].min();devant=s[:,2].mean()<-1.45;k=(.92 if h>.14 else .5 if devant else .8);Q[i,1]=b+(s[:,1]-b)*k;nb+=1;H.append(round(float(h),2))
        print('dents',n,nb,sorted(H));P0=P;P=Q
    N=None
    if n[:3]!='Rep':
        o.data.corner_normals;L=np.array([c.vector for c in o.data.corner_normals]);lv=np.array([l.vertex_index for l in o.data.loops]);N=normale(f,P[lv],jeu(L));sens=np.sign((normale(lambda p:p,P[lv],jeu(L))*jeu(L)).sum(1).mean());N*=sens
    if n.startswith('RepOeil'):c=P.mean(0);W=P-c+f(c[None])[0]
    else:W=f(P)
    o.data.vertices.foreach_set('co',ble(W).ravel().astype('f4'));o.data.update()
    if N is not None:o.data.normals_split_custom_set(ble(N).tolist())
    a,b=W.min(0),W.max(0);R.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=sum(len(p.vertices)-2 for p in o.data.polygons)))
J['pieces']=sorted(R,key=lambda r:r['n']);oe={r['n'][-1]:r['c'] for r in R if r['n'].startswith('RepOeil')};J['yeux']=[oe['D'],oe['G']];json.dump(J,open(OUT+'/cerf.json','w'))
bpy.ops.export_scene.gltf(filepath=OUT+'/cerf.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False)
print('retournés',endroit.retourner(OUT+'/cerf.glb'),'haut',max(r['c'][1]+r['t'][1]/2 for r in R).__round__(2))
A=dict(Waist=[[0,.802,.083]],Neck=[[.046,2.364,.213]],Left=[[-.706,2.331,.477],[-.986,.932,.477],[-1.084,-.475,.393],[-.33,.018,.041],[-.454,-1.358,.041],[-.503,-2.994,.041]],Right=[[1.143,2.153,.319],[1.426,.735,.319],[1.52,-.599,.239],[.371,.018,-.165],[.493,-1.331,-.165],[.542,-2.977,-.165]])
V=lambda a:', '.join('V(%s)'%', '.join('%g'%round(x,3) for x in p) for p in np.asarray(a))
print('STATURE',', '.join('%s = %s'%(k,V(corps(np.array(v,float))) if len(v)==1 else '{ %s }'%V(corps(np.array(v,float)))) for k,v in A.items()))
print('STATURE','yeux = { %s }, machoire = %s, oreille = %s'%(V(J['yeux']),V(tete(CH[None],False)),V(tete(np.array([[.385,3.208,-.656]]),False))))
