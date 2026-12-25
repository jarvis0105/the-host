# ratons.py : le corps des ratons, sculpté par formules et poil par poil → modeles/monstres/ratons.glb (« ratons » dans Modeles3D).
# Une pièce par zone de couleur, teintée dans le jeu, sinon les skins de la boutique ne pourraient plus repeindre le pelage ; par-dessus, une seule image transparente (ratons_poil.png) dessine mèches et ombres.
# Chaque pièce est posée autour du centre de son membre, aux cotes REF ci-dessous ; C.modeler (Catalogue.luau) la met à l'échelle de chaque classe.
import bpy,os,re,sys,math,json,numpy as np
from mathutils import Vector
from skimage.measure import marching_cubes
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import raton_meshy as RM
V=lambda *a:np.array(a,float);R=np.random.default_rng(7)
# --- formes : des distances approchées, en numpy, aux axes de Roblox (Y en haut, -Z devant)
def sup(P,c,r,n=2.6):
    q=np.abs((P-V(*c))/V(*r));k=(q**n).sum(-1)**(1/n);return (k-1)*min(r)
def cap(P,a,b,ra,rb):
    a,b=V(*a),V(*b);d=b-a;t=np.clip(((P-a)@d)/(d@d),0,1);return np.linalg.norm(P-(a+t[...,None]*d),axis=-1)-(ra+(rb-ra)*t)
def uni(k,*L):
    m=L[0]
    for l in L[1:]:
        h=np.clip(.5+.5*(l-m)/k,0,1);m=l*(1-h)+m*h-k*h*(1-h)
    return m
def moins(k,m,l):
    h=np.clip(.5-.5*(m+l)/k,0,1);return m*(1-h)-l*h+k*h*(1-h)
def bruit(P,f,g=0): # vagues mêlées, lisses : les grosses touffes sous le poil
    x,y,z=P[...,0]*f+g,P[...,1]*f*.45+g*2.1,P[...,2]*f-g;return (np.sin(x*2.1+np.sin(y*1.7+z)*1.3)*np.sin(z*1.9+np.sin(x*1.3-y)*1.1)+.5*np.sin(x*4.3+y*2.2)*np.sin(z*3.7-y*1.6))/1.5
def tirer(f,lo,hi,pas):
    n=[int((h-l)/pas)+1 for l,h in zip(lo,hi)];g=np.stack(np.meshgrid(*[l+pas*np.arange(k) for l,k in zip(lo,n)],indexing='ij'),-1)
    v,t,_,_=marching_cubes(f(g),0,spacing=(pas,)*3);v=v+V(*lo);e=pas*.5
    nn=np.stack([f(v+V(*d)*e)-f(v-V(*d)*e) for d in((1,0,0),(0,1,0),(0,0,1))],1);nn/=np.linalg.norm(nn,axis=1)[:,None]+1e-9
    c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);
    if (c*nn[t[:,0]]).sum()<0:t=t[:,::-1]
    return v,t,nn
# --- maillages : tout passe par Blender (axes échangés à l'entrée)
PIECES={} # nom : [ (sommets, faces, normales) … ]
def ajoute(nom,v,t,n):PIECES.setdefault(nom,[]).append((np.asarray(v,float),np.asarray(t,int),np.asarray(n,float)))
def maigrir(v,t,z,cible): # réduit d'un bloc puis sépare les zones : aucun jour entre deux couleurs
    m=bpy.data.meshes.new('m');m.from_pydata(v.tolist(),[],t.tolist())
    for k in range(int(z.max())+1):m.materials.append(bpy.data.materials.new('z'))
    m.polygons.foreach_set('material_index',z);o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,cible/len(t))
    e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();V_=np.array([x.co for x in e.vertices]);T_=np.array([x.vertices for x in e.loop_triangles]);Z_=np.array([x.material_index for x in e.loop_triangles]);bpy.data.objects.remove(o);return V_,T_,Z_
def normales(f,v,e=.02):
    n=np.stack([f(v+V(*d)*e)-f(v-V(*d)*e) for d in((1,0,0),(0,1,0),(0,0,1))],1);return n/(np.linalg.norm(n,axis=1)[:,None]+1e-9)
def volume(noms,f,lo,hi,pas,cible,zone=None):
    v,t,_=tirer(f,lo,hi,pas);c=v[t].mean(1);z=zone(c).astype(int) if zone else np.zeros(len(t),int);v,t,z=maigrir(v,t,z,cible);n=normales(f,v,pas)
    for k,nom in enumerate(noms):
        s=t[z==k]
        if len(s):u,i=np.unique(s,return_inverse=True);ajoute(nom,v[u],i.reshape(-1,3),n[u])
    return v,t,n
def meche(nom,p,n,d,l,w,creux=.1):
    w*=.72 # une mèche : une lame à trois pans qui se courbe vers le bas ; elle prend la lumière de la peau dessous, donc elle s'y fond
    n=n/np.linalg.norm(n);d=d-n*(d@n)*.0;d=d/np.linalg.norm(d);c=np.cross(n,d);c/=np.linalg.norm(c)+1e-9;h=np.cross(d,c);A=[]
    for k,(s,e) in enumerate(((0,.8),(.45,1),(1,0))):
        o=p-n*.035+d*l*s+n*l*creux*math.sin(s*2.4)*.5
        if e==0:A.append(o);break
        for a,b in((-1,0),(1,0),(0,.45)):A.append(o+c*a*w*.5*e+h*b*w*.5*e*(1 if h@n>0 else -1))
    T=[]
    for a,b in((0,2),(2,1),(1,0)):T+=[(a,b,b+3),(a,b+3,a+3),(a+3,b+3,6)]
    A=np.array(A);T=np.array(T);g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]]);m=A.mean(0)
    if (g@h).sum()*(1 if h@n>0 else -1)<0 if len(T)<9 else ((A[T].mean(1)-m)*g).sum()<0:T=T[:,::-1]
    N=np.tile(n,(7,1))+(A-m)*1.2/w*.35;N/=np.linalg.norm(N,axis=1)[:,None];ajoute(nom,A,T,N)
def semer(v,t,n,nb,ou,dire,noms,l=(.2,.34),w=(.1,.16),creux=.1,graine=1): # sème des mèches sur une peau, assez loin les unes des autres
    g=np.random.default_rng(graine);a=np.linalg.norm(np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]),axis=1);c=v[t].mean(1);a=a*ou(c);
    if a.sum()<=0:return
    k=g.choice(len(t),min(nb*12,4000),p=a/a.sum());pris=[];ecart=(a.sum()/2/nb)**.5*.8
    for i in k:
        b=g.dirichlet((1,1,1));p=b@v[t[i]]
        if any(np.linalg.norm(p-q)<ecart for q in pris):continue
        m=b@n[t[i]];pris.append(p);d=dire(p,m)+g.normal(0,.13,3);nom=noms(p) if callable(noms) else noms[g.integers(len(noms))];meche(nom,p,m,d,g.uniform(*l),g.uniform(*w),creux)
        if len(pris)>=nb:break
def boule(nom,c,r,seg=10,rot=None):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg,ring_count=max(5,seg*2//3),radius=1);o=bpy.context.object;o.data.calc_loop_triangles();v=np.array([x.co for x in o.data.vertices]);t=np.array([x.vertices for x in o.data.loop_triangles]);bpy.data.objects.remove(o)
    n=v/V(*r);n/=np.linalg.norm(n,axis=1)[:,None];ajoute(nom,v*V(*r)+V(*c),t,n)
def tube(nom,pts,rs,seg=5):
    pts=[V(*p) for p in pts];A,N,T=[],[],[]
    for k,p in enumerate(pts):
        d=pts[min(k+1,len(pts)-1)]-pts[max(k-1,0)];d/=np.linalg.norm(d);u=np.cross(d,V(.13,.97,.2));u/=np.linalg.norm(u);w=np.cross(d,u)
        for s in range(seg):a=s*2*math.pi/seg;m=u*math.cos(a)+w*math.sin(a);A.append(p+m*rs[k]);N.append(m)
    for k in range(len(pts)-1):
        for s in range(seg):a,b=k*seg+s,k*seg+(s+1)%seg;T+=[(a,b,b+seg),(a,b+seg,a+seg)]
    A,T,N=np.array(A),np.array(T),np.array(N);g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]])
    if (g*N[T[:,0]]).sum()<0:T=T[:,::-1]
    ajoute(nom,A,T,N)
def dome(nom,c,r,pr,arc=(0,2*math.pi),seg=22): # une calotte tournée ; pr : [part du rayon, part de la hauteur]
    a=np.linspace(*arc,seg+1);A=np.array([(c[0]+r[0]*q*np.sign(math.cos(t))*abs(math.cos(t))**.86,c[1]+r[1]*h-.1*(1-h)*(-math.sin(t)*0+0),c[2]+r[2]*q*np.sign(math.sin(t))*abs(math.sin(t))**.86) for q,h in pr for t in a]);T=[];n=seg+1
    for k in range(len(pr)-1):
        for q in range(seg):o=k*n+q;T+=[(o,o+n,o+n+1),(o,o+n+1,o+1)]
    T=np.array(T);g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]]);
    if (g*(A[T].mean(1)-V(*c))).sum()<0:T=T[:,::-1]
    N=(A-V(*c))/V(*r)**2;N/=np.linalg.norm(N,axis=1)[:,None]+1e-9;ajoute(nom,A,T,N)
def ruban(nom,f,x,de,a,large,haut,n=16): # une sangle posée sur la peau f, dans le plan x(t), de l'angle de à a
    A,N,T=[],[],[]
    for k,t in enumerate(np.linspace(de,a,n)):
        d=V(0,math.sin(t),-math.cos(t));q=np.linspace(2,0,400);P=V(x(math.sin(t)),0,0)+q[:,None]*d;i=np.argmax(f(P)<haut);p=P[i];m=normales(f,p[None])[0]
        for l,h in((-1,-.05),(-1,0),(1,0),(1,-.05)):A.append(p+V(l*large/2,0,0)+m*h);N.append(m+V(l*.4,0,0))
    for k in range(n-1):
        for q in range(3):o=k*4+q;T+=[(o,o+1,o+5),(o,o+5,o+4)]
    A,N,T=np.array(A),np.array(N),np.array(T);N/=np.linalg.norm(N,axis=1)[:,None];g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]])
    if (g*N[T[:,0]]).sum()<0:T=T[:,::-1]
    ajoute(nom,A,T,N)
def miroir(de,vers): # de droite à gauche
    for v,t,n in PIECES[de]:ajoute(vers,v*V(-1,1,1),t[:,::-1],n*V(-1,1,1))
BAS=V(0,-1,0)
def vers(*d):
    d=V(*d)
    def f(p,n):
        q=d-n*(d@n);l=np.linalg.norm(q);q=q/l if l>.05 else V(0,-.3,.9);return q+n*.14
    return f
ton=lambda a,b=None:(lambda p:(a if math.sin(p[0]*9.1+p[1]*13.7+p[2]*7.3)>0 else b or a))
# --- la tête, en unités de crâne (la moitié de sa largeur) ; l'origine est le centre du membre
sym=lambda P:np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)
def pointe(P,a,b,c,r): # une grosse mèche : deux tronçons qui s'amincissent et se courbent, fondus dans la peau
    return np.minimum(cap(P,a,b,r,r*.62),cap(P,b,c,r*.62,.012))
def crane(P):
    A=sym(P);m=uni(.2,sup(A,(0,.4,.04),(1.03,.84,.88),2.25),sup(A,(.62,.02,-.12),(.5,.44,.6),2.1),sup(P,(0,-.03,-.78),(.43,.31,.48),2.1))
    t=.3;B=(A-V(.46,.7,-.76))@np.array([[math.cos(t),-math.sin(t),0],[math.sin(t),math.cos(t),0],[0,0,1]]);m=uni(.07,m,sup(B,(0,0,0),(.42,.13,.26),2.2)) # l'arcade : lourde, basse vers le nez, elle coupe le haut de l'œil
    m=uni(.05,m,pointe(A,(.86,.12,.2),(1.12,.02,.3),(1.3,-.1,.42),.17),pointe(A,(.8,-.1,.18),(1.04,-.24,.28),(1.16,-.4,.36),.16),pointe(A,(.88,.34,.24),(1.08,.32,.36),(1.24,.27,.52),.13)) # les joues
    return uni(.05,m,pointe(P,(0,1.12,-.1),(.02,1.4,-.12),(.13,1.56,.02),.13),pointe(P,(.17,1.1,-.02),(.27,1.28,.02),(.4,1.36,.14),.11),pointe(P,(-.16,1.1,0),(-.23,1.27,.04),(-.2,1.38,.18),.1)) # l'épi
def surface(f,x,y,de=-2):
    z=np.linspace(de,0,900);P=np.stack([z*0+x,z*0+y,z],-1);return z[np.argmax(f(P)<0)]
def peau(noms,v,t,cible,zone=None): # une forme toute faite (raton_meshy.py) : mêmes zones, même allègement
    z=zone(v[t].mean(1)).astype(int) if zone else np.zeros(len(t),int);v,t,z=maigrir(v,t,z,cible);c=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);n=np.zeros_like(v)
    for k in range(3):np.add.at(n,t[:,k],c)
    n/=np.linalg.norm(n,axis=1)[:,None]+1e-9
    for k,nom in enumerate(noms):
        s=t[z==k]
        if len(s):u,i=np.unique(s,return_inverse=True);ajoute(nom,v[u],i.reshape(-1,3),n[u])
    return v,t,n
def affiner(v,t,n=1): # des triangles plus petits, pour que les bords de couleur soient nets
    import bmesh
    for _ in range(n):
        b=bmesh.new();L=[b.verts.new(p) for p in v];[b.faces.new([L[k] for k in f]) for f in t];bmesh.ops.subdivide_edges(b,edges=b.edges[:],cuts=1,use_grid_fill=True);bmesh.ops.triangulate(b,faces=b.faces[:]);v,t=RM.rendre(b)
    return v,t
def devant(v,t,x,y): # la peau, vue de face
    A,B,C=(v[t[:,k]] for k in range(3));d=(B[:,1]-C[:,1])*(A[:,0]-C[:,0])+(C[:,0]-B[:,0])*(A[:,1]-C[:,1]);d=np.where(abs(d)<1e-12,1e-12,d);a=((B[:,1]-C[:,1])*(x-C[:,0])+(C[:,0]-B[:,0])*(y-C[:,1]))/d;b=((C[:,1]-A[:,1])*(x-C[:,0])+(A[:,0]-C[:,0])*(y-C[:,1]))/d;c=1-a-b;k=(a>=-1e-6)&(b>=-1e-6)&(c>=-1e-6);return (a*A[:,2]+b*B[:,2]+c*C[:,2])[k].min()
def humeurs(F,P): # les expressions : des bouches, des sourcils, des paupières que le client montre ou cache (UI.humeur)
    def z(x,y,ep):
        for k in range(12): # sous le menton, on prolonge la dernière hauteur connue
            try:return devant(*F,x,y+k*.02)-ep
            except ValueError:pass
        return -.9
    def tache(nom,c,forme,ep=.012,n=26,r0=0,anneaux=4): # une forme plate, posée sur le museau : forme(angle) → (x, y)
        A=[(c[0],c[1],z(c[0],c[1],ep))];T=[]
        for k in range(1,anneaux+1):
            for q in range(n):x,y=forme(q*2*math.pi/n);x,y=c[0]+(x-c[0])*k/anneaux,c[1]+(y-c[1])*k/anneaux;A.append((x,y,z(x,y,ep)))
        for q in range(n):T.append((0,1+q,1+(q+1)%n))
        for k in range(anneaux-1):
            for q in range(n):a=1+k*n+q;b=1+k*n+(q+1)%n;T+=[(a,a+n,b+n),(a,b+n,b)]
        A,T=np.array(A),np.array(T);g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]])
        if g[:,2].sum()>0:T=T[:,::-1]
        ajoute(nom,A,T,np.tile(V(0,0,-1),(len(A),1)))
    ov=lambda cx,cy,rx,ry,p=1:(lambda t:(cx+rx*math.cos(t)*(1-.16*math.sin(t)*p),cy+ry*math.sin(t)))
    lune=lambda cx,cy,rx,bas,haut:(lambda t:(cx+rx*math.cos(t),cy+(haut*abs(math.cos(t))**1.6 if math.sin(t)>=0 else haut*abs(math.cos(t))**1.6+bas*math.sin(t))))
    lisere=lambda nom,f,r=.013,n=26:tube(nom,[(*f(q*2*math.pi/n),z(*f(q*2*math.pi/n),.014)) for q in range(n+1)],[r]*(n+1),5)
    f=ov(0,-.195,.1,.12,.3);tache('Head.RondFond',(0,-.2),f);lisere('Head.RondFond',f)
    f=ov(0,-.215,.21,.165);tache('Head.CriFond',(0,-.215),f);lisere('Head.CriFond',f);tache('Head.CriLangue',(0,-.3),ov(0,-.3,.12,.06),.022);g=ov(0,-.215,.17,.12)
    for x in(-.12,-.045,.045,.12):tache('Head.CriDents',(x,-.095),ov(x,-.095,.034,.036,0),.024,8,anneaux=1)
    b=lambda t:(max(-.25,min(.25,.32*math.cos(t))),-.175+max(-.066,min(.066,.1*math.sin(t)))+.012*math.sin(math.cos(t)*11));tache('Head.PeurDents',(0,-.175),b,.012);lisere('Head.PeurFond',b,.016)
    for x in np.linspace(-.18,.18,6):tube('Head.PeurFond',[(x,-.115,z(x,-.115,.018)),(x,-.235,z(x,-.235,.018))],[.007,.007],4)
    tube('Head.PeurFond',[(x,-.175+.018*(1 if k%2 else -1),z(x,-.175,.02)) for k,x in enumerate(np.linspace(-.24,.24,13))],[.009]*13,4)
    f=lune(0,-.15,.27,.17,.05);tache('Head.RireFond',(0,-.21),f);lisere('Head.RireFond',f);tache('Head.RireLangue',(0,-.262),ov(0,-.262,.12,.045),.022);d=lune(0,-.158,.22,.045,.03);tache('Head.RireDents',(0,-.165),d,.024)
    f=ov(0,-.185,.135,.095);tache('Head.SouffleFond',(0,-.185),f);lisere('Head.SouffleFond',f);q=[(0,-.2),(0,-.27),(.012,-.34),(.02,-.41)];w=[.075,.09,.085,.03];A=[];T=[]
    for (x,y),l in zip(q,w):A+=[(x-l,y,z(x,y,.03)),(x,y,z(x,y,.052)),(x+l,y,z(x,y,.03))]
    for k in range(3):
        for e in(0,1):a=k*3+e;T+=[(a,a+1,a+4),(a,a+4,a+3)]
    A,T=np.array(A),np.array(T);c=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]]);T=T[:,::-1] if c[:,2].sum()>0 else T;ajoute('Head.SouffleLangue',A,T,np.tile(V(0,0,-1),(len(A),1)))
    e=lambda x,y,ep=.03:(x,y,min(z(x,y,ep),-.80 if x<.8 else -.6))
    tube('Head.InquietD',[e(.2,.76),e(.36,.71),e(.54,.62),e(.74,.5)],[.03,.052,.046,.014],6);tube('Head.HautD',[e(.24,.63),e(.38,.74),e(.56,.77),e(.76,.66)],[.018,.046,.046,.014],6)
    tube('Head.JoieD',[(x,y,z(x,y,.05)) for x,y in((.3,.2),(.36,.31),(.46,.38),(.57,.38),(.68,.31),(.76,.21))],[.018,.034,.04,.04,.034,.016],6)
    lid=lambda P_:np.maximum(sup(P_,(.52,.33,-.72),(.25,.27,.23),2),(.36-.3*(P_[...,0]-.52))-P_[...,1]);volume(('Head.PaupiereD',),lid,(.2,.2,-1.1),(.85,.7,-.4),.026,170)
    for q in('Inquiet','Haut','Joie','Paupiere'):miroir('Head.'+q+'D','Head.'+q+'G')
def sans_miettes(v,t,z,part=.02): # une tache de couleur isolée prend la couleur d'autour : pas de miettes noires près des oreilles
    from scipy.sparse import coo_matrix
    from scipy.sparse.csgraph import connected_components
    k={};u=np.array([k.setdefault(tuple(q),len(k)) for q in np.round(v,4)])[t];e=np.sort(np.concatenate([u[:,[0,1]],u[:,[1,2]],u[:,[2,0]]]),1);f=np.tile(np.arange(len(t)),3);o=np.lexsort((e[:,1],e[:,0]));e,f=e[o],f[o];p=(e[1:]==e[:-1]).all(1);a,b=f[:-1][p],f[1:][p]
    s=np.linalg.norm(np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]),axis=1);z=z.copy()
    for _ in range(4):
        m=z[a]==z[b];c=connected_components(coo_matrix((np.ones(m.sum()),(a[m],b[m])),shape=(len(t),)*2),directed=False)[1];S=np.bincount(c,s);petit=S[c]<part*s.sum();n=0
        for i in np.unique(c[petit]):
            g=c==i;w=np.concatenate([z[b[g[a]&~g[b]]],z[a[g[b]&~g[a]]]])
            if len(w):z[g]=np.bincount(w).argmax();n+=1
        if not n:break
    return z
def tete():
    dents=lambda u,n,a:a*(np.abs((u*n)%1-.5)*2-.5) # les bords de couleur finissent en pointes de poil
    def zone(c): # aux unités du fichier : 0 gris, 1 noir, 2 beige
        x,y,z=np.abs(c[:,0]),c[:,1],c[:,2];cl=np.clip;m=np.zeros(len(c),int)
        arc=np.where(x<8.8,39.2+.41*x,42.8-(x-8.8)*1.1);bas=np.interp(x,[0,1.6,3,6,9,12],[38.9,38.6,37.7,37.3,36.6,37.8])
        m[(y<bas+dents(x,.55,.8))&(z<-.6+dents(y,.6,2.4))&(y>33.8)]=2
        m[(y>=arc)&(y<arc+3.1-.16*x+dents(x,.5,1.1))&(x>.7)&(x<10.4)&(z<1)]=2
        m[(y>=bas)&(y<arc)&(z<-1.6+dents(y,.5,1.8))&(x<12)]=1
        m[(x<.75+.16*cl(y-39,0,5)-.55*cl(y-45,0,9))&(y>38.8)&(z<0)]=1
        g=m==0;d_=dents(x+z*.35,.42,1.5)+.9*np.sin(y*.9+z*.6)
        m[g&(x<4.4+d_)&(z>-1.5)&(y>34.5+.5*np.clip(3-z,0,9))]=3 # une raie sombre, du front à la nuque
        m[g&(y<39.6+dents(z,.5,1.6)+.5*np.sin(x*1.3))&(x>4)&(m!=3)]=4 # le bas des joues et du crâne, plus clair
        return m
    v,t=RM.tete();o,q=RM.oreille(v,t);w,k=RM.sans_oreilles(v,t);w,k=affiner(w,k);z=sans_miettes(w,k,zone(w[k].mean(1)));w=RM.tet(w);F=(w,k)
    peau(('Head.Poil','Head.Noir','Head.Blanc','Head.Dos','Head.Clair'),w,k,4600,lambda c:z);TETE_=(w,k)
    m0=(w.min(0)+w.max(0))/2;peau(('Head.Poil',),(w-m0)*.95+m0,k,460) # une doublure : deux fentes de la joue, là où l'oreille a été coupée, laissaient voir au travers
    o,q=affiner(o,q);creux=lambda c:0
    w0,k0=RM.sans_oreilles(v,t);w0,k0=affiner(w0,k0);from scipy.spatial import cKDTree
    m=np.zeros_like(w0);g=np.cross(w0[k0[:,1]]-w0[k0[:,0]],w0[k0[:,2]]-w0[k0[:,0]])
    for i in range(3):np.add.at(m,k0[:,i],g)
    m/=np.linalg.norm(m,axis=1)[:,None]+1e-9;c=w0[k0].mean(1);m*=np.sign(((c-c.mean(0))*g).sum()) # la base de l'oreille suivait la peau du crâne, au même niveau : cela clignote. Elle passe dessous.
    d,i=cKDTree(w0).query(o);h=((o-w0[i])*m[i]).sum(1);bas=(d<1.2)&(h<.30);o=o-m[i]*(np.where(bas,.9*np.clip((.30-h)/.30,0,1)+.0,0))[:,None];q=q[~(bas&(h<.12))[q].all(1)];u_,j_=np.unique(q,return_inverse=True);o,q=o[u_],j_.reshape(-1,3) # et ce qui n'était qu'un double du crâne s'en va
    nn=np.cross(o[q[:,1]]-o[q[:,0]],o[q[:,2]]-o[q[:,0]]);nn/=np.linalg.norm(nn,axis=1)[:,None]+1e-9;c=o[q].mean(1);z2=((np.hypot((c[:,0]-9.3)/1.75,(c[:,1]-46.7)/2.25)<1)&(c[:,2]<1.2)).astype(int)
    peau(('Head.OreilleD','Head.PavillonD'),RM.tet(o),q,620,lambda c:z2)
    for q in('Oreille','Pavillon'):miroir('Head.'+q+'D','Head.'+q+'G')
    boule('Head.Truffe',(0,.095,-1.075),(.15,.115,.115),14)
    P=RM.tet;L=[]
    for x,y in((-2.6,35.3),(-1.9,35.05),(-1.1,35.1),(-.4,35.5),(0,35.9),(.4,35.5),(1.1,35.1),(1.9,35.05),(2.7,35.5)):a=P(V(x,y,0));L.append((a[0],a[1],devant(*F,a[0],a[1])-.004))
    tube('Head.Bouche',L,[.004,.01,.013,.013,.013,.013,.013,.01,.005])
    humeurs(F,P)
    print('yeux',[round(devant(*F,*P(V(x,y,0))[:2]),3) for x,y in((5,39.6),(3.6,39.4),(6.6,39.8),(5,38))],P(V(5,39.6,0)))
    boule('Boule',(0,0,0),(1,1,1),16)
# --- ce que porte chaque classe : casquettes, lunettes noires, loupes, mégaphone, ballot
def classes():
    ab=lambda P:np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);inter=np.maximum
    visiere=lambda P:inter(sup(P+np.stack([P[...,0]*0,P[...,0]**2*.22+np.clip(-P[...,2]-.8,0,1)*.1,P[...,0]*0],-1),(0,1.01,-.9),(.66,.035,.5),2.3),P[...,2]+.56)
    lo,hi=(-1.25,.6,-1.7),(1.25,1.85,1.15);dome('Casquette.Calotte',(0,.93,.1),(.97,.6,.9),[(1.0,.02),(1.045,.05),(1.045,.2),(1.0,.21),(.985,.34),(.93,.52),(.82,.69),(.64,.83),(.42,.93),(.2,.985),(.11,.99),(.1,1.05),(.0,1.06)]);volume(('Casquette.Visiere',),visiere,lo,hi,.022,260)
    dome('Casquette.Ecusson',(0,.93,.1),(.985,.612,.913),[(1.0,.2),(.99,.34),(.935,.52),(.83,.68),(.72,.77)],(-2.12,-1.02),8)
    verre=lambda P:sup(ab(P)-V(0,0,1)*(np.abs(P[...,0:1])*.12),(.44,.43,-1.0),(.4,.28,.05),2.7)
    volume(('Lunettes.Verres',),verre,(-1.1,.1,-1.3),(1.1,.9,-.8),.022,240)
    for q in(-1,1):tube('Lunettes.Monture',[(q*.72,.54,-.95),(q*.92,.53,-.68),(q*.97,.5,-.15),(q*.93,.4,.1)],[.035,.035,.03,.025],6)
    tube('Lunettes.Monture',[(-.13,.55,-1.05),(0,.58,-1.07),(.1,.55,-1.03)],[.03,.028,.03],6)
    dome('Loupes.Sangle',(0,.97,.08),(.86,1,.8),[(.95,-.1),(1.03,-.09),(1.0,.09),(.92,.1)])
    x_=lambda P:ab(P)-V(.36,1.05,-.76);cy=lambda P,r,h:inter(np.hypot(x_(P)[...,0],x_(P)[...,1]+x_(P)[...,2]*-.2)-r*.86,np.abs(x_(P)[...,2])-h)
    volume(('Loupes.Bague',),lambda P:moins(.02,cy(P,.33,.15)-.02,cy(P+V(0,0,.14),.245,.13)),(-.95,.5,-1.3),(.95,1.5,-.6),.024,460);volume(('Loupes.Verre',),lambda P:sup(ab(P),(.36,1.035,-.84),(.225,.225,.06),2),(-.95,.5,-1.3),(.95,1.5,-.6),.024,200)
    # le mégaphone, depuis la main droite, en studs ; le ballot et les bretelles du Costaud, depuis son buste
    def tour(nom,pr,sens=1,seg=16):
        A=[(r*math.cos(a*2*math.pi/seg),-.1+r*math.sin(a*2*math.pi/seg),z) for r,z in pr for a in range(seg)];T=[]
        for k in range(len(pr)-1):
            for q in range(seg):a,b=k*seg+q,k*seg+(q+1)%seg;T+=[(a,b,b+seg),(a,b+seg,a+seg)]
        A,T=np.array(A),np.array(T);g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]]);
        d=(g*(A[T].mean(1)*V(1,1,0)+V(0,.1,0))).sum() if sens>0 else (g*V(0,0,-1)).sum()
        if d<0:T,g=T[:,::-1],-g
        N=np.zeros_like(A)
        for k in range(3):np.add.at(N,T[:,k],g)
        N/=np.linalg.norm(N,axis=1)[:,None]+1e-9;ajoute(nom,A,T,N)
    tour('Megaphone.Corps',[(.02,-.2),(.13,-.2),(.15,-.24),(.15,-.5),(.19,-.62),(.26,-.86),(.36,-1.08)]);tour('Megaphone.Pavillon',[(.36,-1.07),(.47,-1.24),(.52,-1.3),(.54,-1.36),(.51,-1.38),(.45,-1.28)]);tour('Megaphone.Fond',[(.46,-1.28),(.3,-1.04),(.12,-.9),(.01,-.9)],-1)
    tube('Megaphone.Fond',[(0,-.22,-.42),(0,-.42,-.4),(0,-.5,-.36)],[.06,.055,.05],6)
    d=.585;pli=lambda P:.05*np.sin(np.arctan2(P[...,0],P[...,2]-d-.9)*9+np.sin(P[...,1]*3)*1.2)*np.clip((P[...,1]+.1)*.9,0,1)*1.
    sac=lambda P:uni(.16,uni(.3,sup(P,(0,-.42,d+.9),(1.2,.95,.92),2.3),sup(P,(.06,.45,d+.78),(.86,.75,.7),2)),cap(P,(.08,1.1,d+.6),(.1,1.36,d+.56),.3,.2),sup(P,(.12,1.62,d+.54),(.42,.24,.36),2))+pli(P)+bruit(P,2.6,3)*.035
    volume(('Ballot.Toile',),sac,(-1.5,-1.6,d-.3),(1.5,2.1,d+2.1),.055,760)
    tube('Ballot.Corde',[(.09+.3*math.cos(a),1.3+.03*math.sin(3*a),d+.57+.28*math.sin(a)) for a in np.linspace(0,6.9,17)],[.05]*17,6);tube('Ballot.Corde',[(.2,1.3,d+.84),(.3,1.05,d+1.05),(.33,.74,d+1.36),(.3,.6,d+1.47)],[.045,.045,.04,.05],6)
    h=lambda P:inter(sac(P)-.03,np.maximum(np.abs(P[...,0]+.5)-.34,np.abs(P[...,1]+.2)-.3)-.02);volume(('Ballot.Piece',),lambda P:inter(h(P),d+1-P[...,2]),(-1.1,-.8,d+.8),(.1,.4,d+2.1),.035,140)
    for a in range(4):
        for k in range(3):
            x,y=((-.5+(k-1)*.24,.12),(-.5+(k-1)*.24,-.52),(-.84,-.2+(k-1)*.2),(-.16,-.2+(k-1)*.2))[a];z=np.linspace(d+2.1,d+1,300);P=np.stack([z*0+x,z*0+y,z],-1);i=np.argmax(sac(P)<0);v_=(0,.07,0) if a<2 else (.07,0,0);p=V(x,y,z[i]+.03);tube('Ballot.Corde',[p-V(*v_),p+V(0,0,.02),p+V(*v_)],[.018]*3,4)
# --- le buste : 1.7 x 1.45 x .9 ; il descend en poire, les épaules tombent
REF=dict(Head=(2,2,2),UpperTorso=(1.7,1.45,.9),LowerTorso=(1.75,.36,.9),UpperArm=(.75,1.1,.76),LowerArm=(.68,1.0,.74),Hand=(.7,.28,.8),UpperLeg=(.88,.88,.86),LowerLeg=(.7,.83,.74),Foot=(.7,.28,.92))
def collerette(nom,v,t,haut,bout,n,ep=.035,jeu=.05,graine=1,axe=(0,0)): # une rangée de pointes de poil qui épousent la peau tout autour, comme un anneau de la queue : au cou, aux coudes, aux genoux
    from mathutils.bvhtree import BVHTree
    b=BVHTree.FromPolygons([tuple(p) for p in v],[tuple(int(k) for k in q) for q in t]);g=np.random.default_rng(graine);an=(np.arange(n)+.5*(graine%2))*2*math.pi/n+g.normal(0,.04,n);d=np.stack([np.cos(an),0*an,np.sin(an)],1);pt=np.arange(n)%2==1;lon=np.where(pt,g.uniform(-jeu,jeu*.6,n),g.uniform(.45,.62,n)*(haut-bout))
    def ray(y): # la distance de l'axe à la peau, à chaque angle
        R_=np.zeros(n)
        for k in range(n):
            for e in range(9): # au bord de la pièce, on reprend la dernière hauteur où il y a de la peau
                q=b.ray_cast(Vector((axe[0]+d[k,0]*3,y[k]+(haut-y[k])*e/8,axe[1]+d[k,2]*3)),Vector((-d[k,0],0,-d[k,2])))
                if q[0] is not None:R_[k]=math.hypot(q[0][0]-axe[0],q[0][2]-axe[1]);break
        return (np.roll(R_,1)+2*R_+np.roll(R_,-1))/4
    y0=np.full(n,haut);yb=bout+lon;A=[]
    RR=[]
    for y,e in((y0,-.03),(haut+(yb-haut)*.35,ep*.75),(haut+(yb-haut)*.75,ep*1.1),(yb,np.where(pt,ep*.9,ep*.5))):RR.append((ray(y)+e,y))
    q=np.min([r for r,_ in RR[1:]],0);q=np.minimum(q,np.minimum(np.roll(q,1),np.roll(q,-1)))-.045;RR.append((q,haut+(yb-haut)*.7)) # le dessous reste derrière le dessus, même là où le membre rétrécit
    for q,y in RR:A.append(np.stack([axe[0]+d[:,0]*q,y,axe[1]+d[:,2]*q],1))
    m=len(A);A=np.concatenate(A);T=[]
    for q in range(m):
        for a in range(n):o,p=q*n+a,q*n+(a+1)%n;w=((q+1)%m)*n;T+=[(o,p,w+(a+1)%n),(o,w+(a+1)%n,w+a)]
    T=np.array(T);x=A[T]
    if np.einsum('ij,ij->i',x[:,0]-A.mean(0),np.cross(x[:,1]-A.mean(0),x[:,2]-A.mean(0))).sum()<0:T=T[:,::-1]
    # le dessous d'une pointe se voit de derrière le genou : ses faces ont leurs propres sommets, tournés vers la peau
    N=np.concatenate([d+V(0,.25 if q<3 else -.1,0) for q in range(m)]);k=len(A);N=np.concatenate([N,np.tile(-d*.6+V(0,-.8,0),(m,1))]);N/=np.linalg.norm(N,axis=1)[:,None];T[-4*n:]+=k;ajoute(nom,np.concatenate([A,A]),T,N)
def buste():
    C=RM.corps();ov=lambda x,y,a:(x/.6)**2+((y+.36)/.98)**2+.12*(np.abs((a*3.6)%1-.5)*2-.5)<1
    def ventre(c,k,d):y=c[:,1]*k+d;return ov(c[:,0],y,np.arctan2(c[:,0],-(y+.36)))&(c[:,2]<-.05)
    for m,k,d,n,nv in(('UpperTorso',1,0,1100,420),('LowerTorso',.965*.972,-.905,700,260)):
        v,t=affiner(*C[m])
        def nuances(c):
            y=c[:,1]*k+d;x=np.abs(c[:,0]);z=np.zeros(len(c),int);den=.13*np.abs((y*5.3+x*1.5)%1-.5)*2-.05*np.abs((y*11.7)%1-.5);z[(c[:,2]>.10)&(x<.46+den+.05*np.sin(y*7))]=1;f=(c[:,0]/.6)**2+((y+.36)/.98)**2;z[(c[:,2]<-.02)&(f<1.95+.5*np.abs((np.arctan2(c[:,0],-(y+.36))*3.1)%1-.5))]=2;return z
        zn=sans_miettes(v,t,nuances(v[t].mean(1)),.05);peau((m+'.Poil',m+'.Dos',m+'.Clair'),v,t,n+300,lambda c:zn);q=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);N=np.zeros_like(v)
        for i in range(3):np.add.at(N,t[:,i],q)
        N/=np.linalg.norm(N,axis=1)[:,None]+1e-9;w=v+N*.016;q=t[ventre(w[t].mean(1),k,d)];u,i=np.unique(q,return_inverse=True);peau((m+'.Ventre',),w[u],i.reshape(-1,3),nv)
    from scipy.spatial import cKDTree
    v,t=affiner(*C['UpperTorso']);q=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);q/=np.linalg.norm(q,axis=1)[:,None]+1e-9;c=v[t].mean(1);qn=q;A=cKDTree(c)
    def lisse(P):d,i=A.query(P,k=8);return ((P[...,None,:]-c[i])*qn[i]).sum(-1).mean(-1)
    for q in(-1,1):ruban('UpperTorso.Bretelles',lisse,lambda h:q*(.5-.1*h),-1.0,2.6,.17,.05)
    for m,z,n in(('UpperArm','Poil',520),('LowerArm','Noir',380),('Hand','Noir',620),('UpperLeg','Poil',520),('LowerLeg','Noir',340),('Foot','Noir',480)):peau(('Right%s.%s'%(m,z),),*C[m],n)
    boule('UpperTorso.Poil',(0,.78,-.02),(.66,.42,.6),16)
    v,t=C['UpperTorso'];w,q,_=PIECES['UpperTorso.Poil'][-1];v,t=np.concatenate([v,w]),np.concatenate([t,q+len(v)])
    collerette('UpperTorso.MecheB',v,t,.99,.60,34,.03,.07,3);collerette('UpperTorso.MecheA',v,t,1.06,.80,30,.035,.05,4) # deux rangs autour du cou
    collerette('RightUpperArm.MecheA',*C['UpperArm'],-.08,-.50,18,.03,.06,5);collerette('RightUpperLeg.MecheB',*C['UpperLeg'],.02,-.40,20,.03,.06,6)
    boule('RightUpperArm.Poil',(0,.16,0),(.335,.36,.35),14);boule('RightLowerArm.Noir',(0,.24,0),(.25,.25,.26),10)
    for q in[k for k in PIECES if k.startswith('Right')]:miroir(q,'Left'+q[5:])
# --- la queue : sept anneaux, chacun à la cote 1 x 1 x .45 ; le bord de chacun finit en grandes pointes sur le suivant
def queue(): # sept anneaux fermés, emboîtés : chacun finit en deux rangs de longues pointes inégales, et le dernier en pinceau. Vu de dos, on voit du poil, pas des disques.
    g=np.random.default_rng(12)
    for k in range(1,8):
        n=26;an=(np.arange(n)+k*.37)*2*math.pi/n+g.normal(0,.035,n);c,s=np.cos(an),np.sin(an);pt=np.arange(n)%2==1;d=g.uniform(-.10,.16,n);e=g.uniform(-.03,.03,n)
        if k<7:P=[(.36,-.34),(.47,-.16),(.505+e*.6,.04),(np.where(pt,.545+e,.47),np.where(pt,.40+d,.16)),(np.where(pt,.36,.40),np.where(pt,.26,.36+d*.8)),(.30,.20),(.20,.30)]
        else:P=[(.40,-.34),(.43,-.10),(.37+e,.14),(np.where(pt,.30,.22),np.where(pt,.42+d,.30)),(np.where(pt,.14,.17),np.where(pt,.46,.62+d)),(.07,.70)]
        R_=[np.stack([c*r,s*r,np.zeros(n)+z],1) for r,z in P];A=np.concatenate(R_+[V(0,0,P[0][1])[None],V(0,0,.34 if k<7 else .98)[None]]);m=len(P);T=[]
        for q in range(m-1):
            for a in range(n):o,p=q*n+a,q*n+(a+1)%n;T+=[(o,p,p+n),(o,p+n,o+n)]
        for a in range(n):p=(a+1)%n;T+=[(p,a,m*n),((m-1)*n+a,(m-1)*n+p,m*n+1)]
        T=np.array(T);x=A[T]
        if np.einsum('ij,ij->i',x[:,0],np.cross(x[:,1],x[:,2])).sum()<0:T=T[:,::-1]
        N=np.concatenate([np.stack([c,s,np.zeros(n)+(.05 if q<3 else .8)],1) for q in range(m)]+[V(0,0,-1)[None],V(0,0,1)[None]]);N/=np.linalg.norm(N,axis=1)[:,None];ajoute('Queue%d'%k,A,T,N)
def bloc(): # un cube aux arêtes adoucies : les costumes, chapeaux, sacs et compagnons s'en servent à la place des cubes vifs (C.doux)
    b=.1;A,N,T={},[],[];v=[]
    def som(ax,s,i,j): # le coin d'une face : axe, côté, et ses deux signes
        p=[0,0,0];u,w=[(1,2),(2,0),(0,1)][ax];p[ax]=s*.5;p[u]=i*(.5-b);p[w]=j*(.5-b);k=(ax,s,i,j)
        if k not in A:A[k]=len(v);v.append(p);n=[0,0,0];n[ax]=s;N.append(n)
        return A[k]
    S=(-1,1)
    for ax in range(3):
        for s in S:q=[som(ax,s,i,j) for i,j in((-1,-1),(1,-1),(1,1),(-1,1))];T+=[(q[0],q[1],q[2]),(q[0],q[2],q[3])]
    for ax in range(3): # les douze chanfreins : entre la face +u et la face +w, le long de ax
        u,w=[(1,2),(2,0),(0,1)][ax]
        for su in S:
            for sw in S:q=[som(u,su,sw,-1),som(u,su,sw,1),som(w,sw,1,su),som(w,sw,-1,su)];T+=[(q[0],q[1],q[2]),(q[0],q[2],q[3])]
    for x in S:
        for y in S:
            for z in S:T.append((som(0,x,y,z),som(1,y,z,x),som(2,z,x,y)))
    v,N,T=np.array(v,float),np.array(N,float),np.array(T);g=np.cross(v[T[:,1]]-v[T[:,0]],v[T[:,2]]-v[T[:,0]]);k=(g*v[T].mean(1)).sum(1)<0;T[k]=T[k][:,::-1];ajoute('Bloc',v,T,N)
def grain(P,k): # un bruit lisse et régulier, en 3D
    from scipy.ndimage import map_coordinates
    if not hasattr(grain,'g'):grain.g=np.random.default_rng(5).random((8,40,40,40))*2-1
    return map_coordinates(grain.g[k],np.moveaxis(P%40,-1,0),order=1,mode='grid-wrap')
def poil(nom,P): # ombre (<0) ou lumière (>0) en chaque point : des rangs de mèches qui se recouvrent, puis les poils fins
    x,y,z=P[...,0],P[...,1],P[...,2]
    if nom.startswith('Head')and'Oreille'not in nom and'Pavillon'not in nom:l=np.arctan2(np.hypot(x,y-.12),-z-.1)*1.5;a,b=x,y;e=1.
    elif nom.startswith('Queue'):l,a,b=z*1.2,x,y;e=1.
    elif 'Oreille'in nom or'Pavillon'in nom:l,a,b=y,x,z;e=1.3
    else:l,a,b=-y,x,z;e=.9
    q=lambda F,L:np.stack([a*F*e,b*F*e,l*L],-1)
    w=grain(q(2.2,1.2),0)*.5;a=a+w*.12;b=b+w*.12
    rang=(l*2.7*e+grain(q(13,.8),1)*.75+grain(q(27,1.1),2)*.5)%1 # des rangs de mèches aux pointes irrégulières, sans trait net
    v=-.4*np.clip((rang-.55)/.45,0,1)**2+.2*np.clip(1-rang/.3,0,1)
    v=v+grain(q(38,2.2),3)*.34+grain(q(21,1.5),4)*.3+grain(q(11,1.2),6)*.16+grain(q(2.4,1.3),5)*.2
    return v
def ombre(nom,P): # les creux : sous la tête, sous les bras, entre les cuisses, autour des yeux
    x,y,z=np.abs(P[...,0]),P[...,1],P[...,2];c=lambda v:np.clip(v,0,1)
    if nom.startswith('Head_'):return .5*c(-y*1.6-.35)+(.3*c((z+.6)*1.2)*c(.5-y) if 'Blanc'in nom else 0)
    if nom.startswith('UpperTorso'):return .6*c((y-.38)*2.2)+.3*c((x-.72)*2.5)*c(1-z*0)
    if nom.startswith('LowerTorso'):return .55*c((-y-.12)*1.8)
    if 'UpperArm'in nom:return .4*c((-P[...,0]-.02)*2.6)+.25*c((-y-.5)*2)
    if 'UpperLeg'in nom:return .5*c((-P[...,0]+.02)*2)+.2*c((-y-.3)*2)
    if 'Hand'in nom or'Foot'in nom:return .35*c(-y*3)
    return 0*y
COTE=1024
def peindre(objs): # déplie tout ensemble, puis peint chaque point de l'image d'après sa place sur le corps
    from PIL import Image,ImageFilter
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:o.select_set(True);o.data.uv_layers.new(name='UVMap')
    bpy.context.view_layer.objects.active=objs[0];bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.003);bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.average_islands_scale();bpy.ops.uv.pack_islands(margin=.003,rotate=True);bpy.ops.object.mode_set(mode='OBJECT')
    V_=np.zeros((COTE,COTE));M=np.zeros((COTE,COTE),bool)
    for o in objs:
        m=o.data;m.calc_loop_triangles();uv=np.array([l.uv for l in m.uv_layers[0].data]);co=np.array([v.co for v in m.vertices]);co=np.stack([co[:,0],co[:,2],-co[:,1]],1)
        for t in m.loop_triangles:
            u=uv[list(t.loops)]*COTE-.5;p=co[list(t.vertices)];lo=np.floor(u.min(0)-1.5).astype(int);hi=np.ceil(u.max(0)+1.5).astype(int);gx,gy=np.meshgrid(np.arange(lo[0],hi[0]+1),np.arange(lo[1],hi[1]+1));d=(u[1,1]-u[2,1])*(u[0,0]-u[2,0])+(u[2,0]-u[1,0])*(u[0,1]-u[2,1])
            if abs(d)<1e-9:continue
            a=((u[1,1]-u[2,1])*(gx-u[2,0])+(u[2,0]-u[1,0])*(gy-u[2,1]))/d;b=((u[2,1]-u[0,1])*(gx-u[2,0])+(u[0,0]-u[2,0])*(gy-u[2,1]))/d;k=1-a-b;h=1.6/max(1,abs(d)**.5);ok=(a>-h)&(b>-h)&(k>-h)&(gx>=0)&(gy>=0)&(gx<COTE)&(gy<COTE)
            if not ok.any():continue
            X,Y=gx[ok],gy[ok];P=a[ok][:,None]*p[0]+b[ok][:,None]*p[1]+k[ok][:,None]*p[2];dedans=(a[ok]>=0)&(b[ok]>=0)&(k[ok]>=0);libre=dedans|~M[Y,X];X,Y,P,dedans=X[libre],Y[libre],P[libre],dedans[libre]
            if len(X):V_[Y,X]=np.where((t_:=poil(o.name,P))>0,t_*(.3 if re.search('Noir|Hand|Foot|Oreille|Queue[246]',o.name) else 1),t_)-ombre(o.name,P);M[Y,X]|=dedans
    v=np.clip(V_,-1,1);A=np.where(v<0,-v*.62,v*.34);g=np.where(v<0,8,255) # du noir ou du blanc, plus ou moins transparent : la couleur du skin reste dessous
    im=np.zeros((COTE,COTE,4),np.uint8);im[...,0]=np.where(v<0,14,255);im[...,1]=np.where(v<0,8,244);im[...,2]=np.where(v<0,16,228);im[...,3]=(A*255).astype(np.uint8);D=os.path.join(ICI,'..','..','modeles','monstres');Image.fromarray(im[::-1],'RGBA').save(os.path.join(D,'ratons_poil.png'));print('image remplie à',round(M.mean(),2))
def ouvertes(v,t): # les arêtes qui n'ont qu'une face : par là, on voit l'envers, que Roblox n'affiche pas
    k={};u=np.array([k.setdefault(tuple(q),len(k)) for q in np.round(v,4)])[t];e=np.sort(np.concatenate([u[:,[0,1]],u[:,[1,2]],u[:,[2,0]]]),1);e=e[e[:,0]!=e[:,1]];return (np.unique(e,axis=0,return_counts=True)[1]==1).sum()
def doubler(v,t,n,prof=.016,fond=True): # une coque ouverte devient une vraie épaisseur : le bord est ourlé, et le dedans a sa propre peau
    k={};c=np.array([k.setdefault(tuple(q),len(k)) for q in np.round(v,4)]);e=np.concatenate([t[:,[0,1]],t[:,[1,2]],t[:,[2,0]]]);u=c[e];cle=np.sort(u,1);ok=u[:,0]!=u[:,1];q,inv,nb=np.unique(cle,axis=0,return_inverse=True,return_counts=True);b=e[ok&(nb[inv.reshape(-1)]==1)];N=len(v)
    V_=[v,v-n*prof];N_=[n,-n];T=[t]+([t[:,::-1]+N] if fond else []);T+=[np.stack([b[:,1],b[:,0],b[:,0]+N],1),np.stack([b[:,1],b[:,0]+N,b[:,1]+N],1)]
    if not fond:N_[1]=n
    return np.concatenate(V_),np.concatenate(T),np.concatenate(N_)
def boucher(): # les coiffes, les sangles, les verres, le ventre : sans cela, on verrait au travers
    for nom,L in PIECES.items():
        if re.match('Casquette|Loupes|Lunettes|Megaphone|Ballot',nom):PIECES[nom]=[doubler(*q) if ouvertes(q[0],q[1]) else q for q in L]
        elif re.search('Torso.(Ventre|Bretelles)',nom):PIECES[nom]=[doubler(*q,.07,False) if ouvertes(q[0],q[1]) else q for q in L]
def ecrire():
    J=[];tot=0;peints=[]
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
    for nom,L in PIECES.items():
        v,t,n,d=[],[],[],0
        for a,b,c in L:v.append(a);t.append(b+d);n.append(c);d+=len(a)
        v,t,n=np.concatenate(v),np.concatenate(t),np.concatenate(n);B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);cle=nom.replace('.','_');m=bpy.data.meshes.new(cle);m.from_pydata(B(v).tolist(),[],t.tolist());m.polygons.foreach_set('use_smooth',[True]*len(t));N=B(n);m.normals_split_custom_set_from_vertices(N.tolist())
        o=bpy.data.objects.new(cle,m);bpy.context.scene.collection.objects.link(o);peints+=[o] if re.match('Head|Upper|Lower|Right|Queue',nom)and not re.search('Truffe|Bouche|Bretelles|Rond|Cri|Peur|Rire|Souffle|Inquiet|Haut|Joie|Paupiere',nom) else [];a,b=v.min(0),v.max(0);J.append(dict(n=cle,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)));tot+=len(t)
    peindre(peints)
    for o in list(bpy.data.objects): # la gauche reprend la peinture de la droite
        if o.name.startswith('Left'):
            w=bpy.data.objects['Right'+o.name[4:]].data;m=o.data;u=m.uv_layers.new(name='UVMap').data;src=w.uv_layers[0].data;D={}
            for p in w.polygons:D[p.index]={w.loops[l].vertex_index:tuple(src[l].uv) for l in p.loop_indices}
            for p in m.polygons:
                for l in p.loop_indices:u[l].uv=D[p.index][m.loops[l].vertex_index]
    for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
        bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    f=os.path.join(ICI,'..','..','modeles','monstres','ratons');json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_materials='NONE')
    print(len(J)-3,'pièces',tot,'triangles',{q['n']:q['tri'] for q in J})
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True);tete();classes();buste();queue();bloc();boucher();ecrire()
