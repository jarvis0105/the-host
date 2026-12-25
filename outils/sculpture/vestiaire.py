# vestiaire.py : les costumes et chapeaux des ratons, taillés sur leur vrai corps → modeles/monstres/vestiaire.glb (« vestiaire » dans Modeles3D).
# Chaque article est une fonction ; P(membre, couleur, matière, signe) ouvre une pièce. La liste des pièces et de leurs couleurs est écrite dans CONFIG.Vestiaire (Config.luau).
# Cotes : la tête en unités de crâne, le reste dans COTES (C.modeler, Catalogue.luau). Signes : « C » s'efface sous un vrai chapeau, « D » se cache quand le raton porte du butin.
# python3 vestiaire.py            : tout refaire ; python3 vestiaire.py bonnet couronne : seulement contrôler que ces articles se font
import bpy,os,re,sys,math,json,numpy as np
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import ratons as K,raton_meshy as RM
from ratons import V,sup,cap,uni,moins,bruit,sym,pointe
ARTICLES={};LISTE={};COURANT=[None]
def article(id):
    def d(f):ARTICLES[id]=f;return f
    return d
def P(membre,couleur,mat='Fabric',signe=''):
    l=LISTE.setdefault(COURANT[0],[])
    for k,q in enumerate(l):
        if q==(membre,couleur,mat,signe):return '%s_%d'%(COURANT[0],k+1)
    l.append((membre,couleur,mat,signe));return '%s_%d'%(COURANT[0],len(l))
T,B,LT='Head','UpperTorso','LowerTorso'
# --- formes
def poser(nom,A,T_,N=None,M=None,c=(0,0,0)):
    A=np.asarray(A,float);T_=np.asarray(T_,int)
    if N is None:N=norm(A,T_)
    if M is not None:A,N=A@M.T,N@M.T
    K.ajoute(nom,A+V(*c),T_,N)
def norm(A,T_):
    g=np.cross(A[T_[:,1]]-A[T_[:,0]],A[T_[:,2]]-A[T_[:,0]]);N=np.zeros_like(A)
    for k in range(3):np.add.at(N,T_[:,k],g)
    return N/(np.linalg.norm(N,axis=1)[:,None]+1e-9)
def rot(x=0,y=0,z=0):
    x,y,z=map(math.radians,(x,y,z));c,s=math.cos,math.sin
    return np.array([[1,0,0],[0,c(x),-s(x)],[0,s(x),c(x)]])@np.array([[c(y),0,s(y)],[0,1,0],[-s(y),0,c(y)]])@np.array([[c(z),-s(z),0],[s(z),c(z),0],[0,0,1]])
def tour(nom,pr,c=(0,0,0),ex=1,ez=1,seg=24,M=None,forme=None,choix=None,arc=(0,360)): # un objet tourné ; pr : [rayon, hauteur] ; forme(angle, rang, xyz) le déforme ; choix(angle, y) → nom, pour les rayures
    a0,a1=math.radians(arc[0]),math.radians(arc[1]);plein=abs(a1-a0)>6.28;n=seg if plein else seg+1;A=[]
    for k,(r,y) in enumerate(pr):
        for q in range(n):
            t=a0+(a1-a0)*q/seg;p=V(r*math.cos(t)*ex,y,r*math.sin(t)*ez);A.append(forme(t,k,p) if forme else p)
    F=[]
    for k in range(len(pr)-1):
        for q in range(seg):
            a,b=k*n+q,k*n+(q+1)%n;F+=[(a,a+n,b+n),(a,b+n,b)]
    A,F=np.array(A),np.array(F);z=(np.linalg.norm(np.cross(A[F[:,1]]-A[F[:,0]],A[F[:,2]]-A[F[:,0]]),axis=1)>1e-9);F=F[z];N=norm(A,F)
    if choix:
        m=A[F].mean(1);L=[choix(math.atan2(p[2]/ez,p[0]/ex),p[1]) for p in m]
        for nm in dict.fromkeys(L):
            s=F[[x==nm for x in L]];u,i=np.unique(s,return_inverse=True);poser(nm,A[u],i.reshape(-1,3),N[u],M,c)
    else:poser(nom,A,F,N,M,c)
def tube(nom,pts,rs,seg=8,bout=True,M=None,c=(0,0,0)):
    if np.isscalar(rs):rs=[rs]*len(pts)
    if bout:
        p=[V(*q) for q in pts];d0=(p[0]-p[1])/np.linalg.norm(p[0]-p[1]);d1=(p[-1]-p[-2])/np.linalg.norm(p[-1]-p[-2]);pts=[p[0]+d0*rs[0]*.6]+p+[p[-1]+d1*rs[-1]*.6];rs=[rs[0]*.02]+list(rs)+[rs[-1]*.02]
    n0=len(K.PIECES.get(nom,[]));K.tube(nom,pts,rs,seg)
    if M is not None:
        v,t,n=K.PIECES[nom].pop();K.ajoute(nom,v@M.T+V(*c),t,n@M.T)
def courbe(pts,n=14): # Catmull-Rom : une ligne souple par quelques points
    p=[V(*q) for q in pts];p=[2*p[0]-p[1]]+p+[2*p[-1]-p[-2]];R=[]
    for k in range(1,len(p)-2):
        for t in np.linspace(0,1,max(2,n//(len(p)-3)),endpoint=False):a,b,c,d=p[k-1:k+3];R.append(.5*(2*b+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return R+[p[-2]]
def anneau(nom,c,r,ep,ex=1,ez=1,M=None,seg=28,bosse=0,arc=(0,360),h=1): # un tore ; bosse : la fourrure
    n=8;pr=[(0,0)]*(n+1)
    def f(t,k,p):q=2*math.pi*k/n;e=ep*(1+bosse*math.sin(t*9+k*2.1)*.5+bosse*math.sin(t*17+k*3.7)*.35);R_=r+e*math.cos(q);return V(R_*math.cos(t)*ex,-e*math.sin(q)*h,R_*math.sin(t)*ez)
    tour(nom,pr,c,1,1,seg,M,f,None,arc)
def bille(nom,c,r,seg=10):K.boule(nom,c,(r,r,r) if np.isscalar(r) else r,seg)
def bloc(nom,c,t,r=(0,0,0),b=.12): # une caisse aux arêtes rondes
    b=min(b,min(t)/2.2);h=V(*t)/2;A=[];F=[];N=[]
    for ax in range(3):
        u,w=[(1,2),(2,0),(0,1)][ax]
        for s in(-1,1):
            i=len(A)
            for x,y in((-1,-1),(1,-1),(1,1),(-1,1)):p=V(0,0,0);p[ax]=s*h[ax];p[u]=x*(h[u]-b);p[w]=y*(h[w]-b);n=V(0,0,0);n[ax]=s;A.append(p);N.append(n)
            F+=[(i,i+1,i+2),(i,i+2,i+3)]
    A,N=np.array(A),np.array(N);I={tuple(np.round(np.concatenate([p,n]),5)):k for k,(p,n) in enumerate(zip(A,N))}
    def som(ax,sg):p=V(*[sg[k]*(h[k]-(0 if k==ax else b)) for k in range(3)]);n=V(0,0,0);n[ax]=sg[ax];return I[tuple(np.round(np.concatenate([p,n]),5))]
    for ax in range(3):
        u,w=[(1,2),(2,0),(0,1)][ax]
        for su in(-1,1):
            for sw in(-1,1):
                g=lambda a,s:som(a,[s if k==ax else su if k==u else sw for k in range(3)]);q=(g(u,-1),g(u,1),g(w,1),g(w,-1));F+=[(q[0],q[1],q[2]),(q[0],q[2],q[3])]
    for x in(-1,1):
        for y in(-1,1):
            for z in(-1,1):F.append(tuple(som(k,(x,y,z)) for k in range(3)))
    F=np.array(F);g=np.cross(A[F[:,1]]-A[F[:,0]],A[F[:,2]]-A[F[:,0]]);k=(g*A[F].mean(1)).sum(1)<0;F[k]=F[k][:,::-1];poser(nom,A,F,N,rot(*r),c)
def nappe(nom,f,nu=14,nv=12,ep=.03,choix=None): # une étoffe : f(u, v) → point, u et v de 0 à 1 ; recto et verso
    A=np.array([f(u,v) for v in np.linspace(0,1,nv+1) for u in np.linspace(0,1,nu+1)]);n=nu+1;F=[]
    for j in range(nv):
        for i in range(nu):o=j*n+i;F+=[(o,o+1,o+n+1),(o,o+n+1,o+n)]
    F=np.array(F);N=norm(A,F);L=[choix(((k//2)%nu+.5)/nu,((k//2)//nu+.5)/nv) for k in range(len(F))] if choix else [nom]*len(F)
    for s in(1,-1):
        for nm in dict.fromkeys(L):
            q=F[[x==nm for x in L]];u_,i=np.unique(q,return_inverse=True);i=i.reshape(-1,3);poser(nm,(A+N*ep*s/2)[u_],i if s>0 else i[:,::-1],N[u_]*s)
def lame(nom,pts,larg,haut=(0,0,1),creux=.2,ep=.03,n=4): # une bande qui se courbe : mèche, pétale, ruban, cravate
    p=[V(*q) for q in pts];m=len(p)
    def f(u,v):
        k=v*(m-1);i=min(int(k),m-2);t=k-i;c=p[i]*(1-t)+p[i+1]*t;d=p[i+1]-p[i];d/=np.linalg.norm(d)+1e-9;l=np.cross(d,V(*haut));l/=np.linalg.norm(l)+1e-9;h=np.cross(l,d);w=larg[i]*(1-t)+larg[i+1]*t;x=u*2-1;return c+l*x*w/2+h*(-x*x*creux*w)
    nappe(nom,f,n,m-1,ep)
def etoile(nom,c,r,ep=.05,n=5,M=None,creux=.45):
    A=[(0,0,-ep),(0,0,ep)]+[((r if k%2==0 else r*creux)*math.sin(k*math.pi/n),(r if k%2==0 else r*creux)*math.cos(k*math.pi/n),0) for k in range(2*n)];F=[]
    for k in range(2*n):a,b=2+k,2+(k+1)%(2*n);F+=[(0,a,b),(1,b,a)]
    A,F=np.array(A,float),np.array(F);A2=A[F].reshape(-1,3);F2=np.arange(len(A2)).reshape(-1,3);poser(nom,A2,F2,None,M,c)
def cristal(nom,p,d,l,w,n=6): # facettes franches
    d=V(*d);d/=np.linalg.norm(d);a=np.cross(d,V(.3,.2,.9));a/=np.linalg.norm(a);b=np.cross(d,a);A=[];L=[(w*.7,0),(w,l*.25),(w*.86,l*.7)]
    for r,h in L:A+=[V(*p)+d*h+(a*math.cos(t)+b*math.sin(t))*r for t in np.arange(n)*2*math.pi/n]
    A.append(V(*p)+d*l+a*w*.2);F=[]
    for k in range(2):
        for q in range(n):o,s=k*n+q,k*n+(q+1)%n;F+=[(o,s,s+n),(o,s+n,o+n)]
    F+=[(2*n+q,2*n+(q+1)%n,3*n) for q in range(n)];A=np.array(A);F=np.array(F);A2=A[F].reshape(-1,3);F2=np.arange(len(A2)).reshape(-1,3);g=np.cross(A2[F2[:,1]]-A2[F2[:,0]],A2[F2[:,2]]-A2[F2[:,0]]);ax=V(*p)+np.outer((A2[F2].mean(1)-V(*p))@d,d)
    if ((A2[F2].mean(1)-ax)*g).sum()<0:F2=F2[:,::-1]
    poser(nom,A2,F2)
def masse(nom,f,lo,hi,cible=400,pas=.04,noms=None,zone=None):K.volume(noms or (nom,),f,lo,hi,pas,cible,zone)
def flamme(nom,p,l,w,pl=(.15,0),seg=6): # une mèche de feu qui ondule
    p=V(*p);tube(nom,[p,p+V(pl[0]*.6,l*.35,pl[1]*.6),p+V(-pl[0]*.4,l*.7,pl[1]),p+V(pl[0],l,pl[1]*1.4)],[w*.7,w,w*.55,w*.05],seg)
# --- le corps, pour tailler dessus
CORPS={}
def corps():
    if not CORPS:
        for m,(v,t) in RM.corps().items():CORPS[m]=K.affiner(v,t,2 if m in(B,LT,'UpperLeg','UpperArm') else 1)
        v,t=K.affiner(*RM.sans_oreilles(*RM.tete()));CORPS['Tete']=(RM.tet(v),t)
    return CORPS
def etoffe(m,ep,zone,cible=600,cote=''): # une épaisseur posée sur le corps ; zone(centres) → nom de pièce ou None. m sans côté : les deux, par reflet
    v,t=corps()[m];N=norm(v,t);w=v+N*ep;c=v[t].mean(1);L=zone(c);tot=sum(x is not None for x in L)
    for nm in dict.fromkeys(L):
        if nm is None:continue
        q=t[[x==nm for x in L]];u,i=np.unique(q,return_inverse=True);K.peau((nm,),w[u],i.reshape(-1,3),max(12,int(cible*len(q)/tot)))
def membre(m,ep,f,cible=300): # un membre pair : f(centre, côté) → (couleur, matière) ou None
    for cote,s in(('Right',1),('Left',-1)):
        v,t=corps()[m];N=norm(v,t);w=(v+N*ep)*V(s,1,1);q=t if s>0 else t[:,::-1];c=v[t].mean(1);L=[f(p) for p in c];tot=sum(x is not None for x in L)
        for k in dict.fromkeys(L):
            if k is None:continue
            z=q[[x==k for x in L]];u,i=np.unique(z,return_inverse=True);K.peau((P(cote+m,*k),),w[u],i.reshape(-1,3),max(12,int(cible*len(z)/tot)))
def devant(m,x,y,ep=.03,dos=False):
    v,t=corps()[m]
    if dos:return -K.devant(v*V(1,1,-1),t[:,::-1],x,y)+ep
    return K.devant(v,t,x,y)-ep
def ligne(m,pts,ep=.03,dos=False):return [V(x,y,devant(m,x,y,ep,dos)) for x,y in pts]
def fini():
    for nom in[k for k in K.PIECES]:pass
exec(open(os.path.join(ICI,'vestiaire_articles.py'),encoding='utf-8').read())
def usure(): # une image qui se répète sans couture : trame, plis, taches et griffures, en noir et blanc transparents
    from PIL import Image
    n=512;r=np.random.default_rng(3);fx=np.fft.fftfreq(n)*n;X,Y=np.meshgrid(fx,fx)
    def g(a,b,e=1):F=np.fft.fft2(r.normal(size=(n,n)));d=np.hypot(X,Y*e);z=np.real(np.fft.ifft2(F*np.exp(-((d-a)/b)**2)));return z/z.std()
    v=g(3,3)*.12+g(9,7)*.08-.05+g(50,40)*.09+g(70,40,.12)*.08+g(70,40,8)*.08;s=g(14,10,.1);v-=np.clip(np.abs(s)-2.3,0,1)*.5;u,w=np.meshgrid(np.arange(n),np.arange(n));v+=((u//3+w//3)%2-.5)*.05
    v=np.clip(v,-1,1);im=np.zeros((n,n,4),np.uint8);im[...,:3]=np.where(v<0,12,250)[...,None];im[...,3]=(np.where(v<0,-v*.62,v*.11)*255).clip(0,255);Image.fromarray(im,'RGBA').save(os.path.join(ICI,'..','..','modeles','monstres','vestiaire_usure.png'))
def deplier(m,co): # à plat par la face la plus proche : l'image fait 1,3 unité
    u=m.uv_layers.new(name='UVMap').data
    for p in m.polygons:
        a=int(np.argmax(np.abs(np.array(p.normal))));i,j=[(1,2),(0,2),(0,1)][a]
        for l in p.loop_indices:q=co[m.loops[l].vertex_index];u[l].uv=(q[i]/1.3,q[j]/1.3)
def orienter(): # Roblox n'affiche que l'endroit d'une face : chaque morceau est tourné du côté d'où l'on voit le plus loin, corps compris
    from mathutils.bvhtree import BVHTree
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    par={};tour_=0
    for nom in K.PIECES:id,k=nom.rsplit('_',1);par.setdefault((id,LISTE[id][int(k)-1][0]),[]).append(nom)
    for (id,m),noms in par.items():
        g=[x for n in noms for x in K.PIECES[n]];b=m.replace('Right','').replace('Left','');v0,t0=corps()['Tete' if m==T else b if b in CORPS else B];v0=v0*V(-1 if m.startswith('Left') else 1,1,1)
        A=[v0];F=[t0];d=len(v0)
        for v,t,_ in g:A.append(v);F.append(t+d);d+=len(v)
        arbre=BVHTree.FromPolygons(np.concatenate(A).tolist(),np.concatenate(F).tolist())
        for n in noms:
            for i,(v,t,nn) in enumerate(K.PIECES[n]):
                u,j=np.unique(v.round(5),axis=0,return_inverse=True);j=j.reshape(-1);q=j[t];c=connected_components(coo_matrix((np.ones(len(q)*2),(np.r_[q[:,0],q[:,1]],np.r_[q[:,1],q[:,2]])),shape=(len(u),)*2),directed=False)[1][q[:,0]];t=t.copy();nn=nn.copy();w=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);l=np.linalg.norm(w,axis=1);w=w/(l[:,None]+1e-12);p=v[t].mean(1)
                for k in np.unique(c):
                    z=np.flatnonzero((c==k)&(l>1e-9))
                    if not len(z):continue
                    e=z[np.linspace(0,len(z)-1,min(40,len(z))).astype(int)];s=0
                    for x in e:
                        a_,b_=[(lambda h:4 if h[3] is None else min(h[3],4))(arbre.ray_cast((p[x]+w[x]*o*.004).tolist(),(w[x]*o).tolist())) for o in(1,-1)];s+=(a_-b_)*l[x]
                    if s<0:z=np.flatnonzero(c==k);t[z]=t[z][:,::-1];nn[np.unique(t[z])]*=-1;tour_+=1
                K.PIECES[n][i]=(v,t,nn)
    print('morceaux retournés',tour_)
def ecrire(noms):
    J=[];tot=0;D=os.path.join(ICI,'..','..','modeles','monstres')
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
    for nom,L in K.PIECES.items():
        v,t,n,d=[],[],[],0
        for a,b,c in L:v.append(a);t.append(b+d);n.append(c);d+=len(a)
        v,t,n=np.concatenate(v),np.concatenate(t),np.concatenate(n);Bl=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);m=bpy.data.meshes.new(nom);co=Bl(v);m.from_pydata(co.tolist(),[],t.tolist());m.polygons.foreach_set('use_smooth',[True]*len(t));m.normals_split_custom_set_from_vertices(Bl(n).tolist());deplier(m,co)
        o=bpy.data.objects.new(nom,m);bpy.context.scene.collection.objects.link(o);a,b=v.min(0),v.max(0);J.append(dict(n=nom,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)));tot+=len(t)
    for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
        bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    json.dump(dict(pieces=J),open(D+'/vestiaire.json','w'));bpy.ops.export_scene.gltf(filepath=D+'/vestiaire.glb',export_format='GLB',export_yup=True,export_materials='NONE')
    c=os.path.join(ICI,'..','..','Config.luau');s=open(c,encoding='utf-8').read();l=['CONFIG.Vestiaire = { -- écrit par outils/sculpture/vestiaire.py : { membre, couleur, matière, signe }, dans l\'ordre des pièces du lot « vestiaire »']
    for id,q in LISTE.items():l.append('\t%s = { %s },'%(id,', '.join('{ "%s", 0x%06X, "%s"%s }'%(a,b,d,', "%s"'%e if e else '') for a,b,d,e in q)))
    b='\n'.join(l+['}'])
    if 'CONFIG.Vestiaire = {' in s:s=re.sub(r'CONFIG\.Vestiaire = \{.*?\n\}',lambda _:b,s,count=1,flags=re.S)
    else:s=s.replace('CONFIG.PoilRatons = ',b+'\nCONFIG.PoilRatons = ',1)
    open(c,'w',encoding='utf-8').write(s);print(len(J)-3,'pièces',tot,'triangles',{i:sum(q['tri'] for q in J if q['n'].rsplit('_',1)[0]==i) for i in LISTE})
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True);seuls=sys.argv[1:]
    for id,f in ARTICLES.items():
        if seuls and id not in seuls:continue
        COURANT[0]=id;f()
    usure();orienter();ecrire(seuls)
