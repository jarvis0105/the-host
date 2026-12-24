# ratons.py : le corps des ratons, sculpté par formules et poil par poil → modeles/monstres/ratons.glb (« ratons » dans Modeles3D).
# Aucune texture : une pièce par zone de couleur, teintée dans le jeu, sinon les skins de la boutique ne pourraient plus repeindre le pelage.
# Chaque pièce est posée autour du centre de son membre, aux cotes REF ci-dessous ; C.modeler (Catalogue.luau) la met à l'échelle de chaque classe.
import bpy,os,sys,math,json,numpy as np
from mathutils import Vector
from skimage.measure import marching_cubes
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI)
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
def meche(nom,p,n,d,l,w,creux=.1): # une mèche : une lame à trois pans qui se courbe vers le bas ; elle prend la lumière de la peau dessous, donc elle s'y fond
    n=n/np.linalg.norm(n);d=d-n*(d@n)*.0;d=d/np.linalg.norm(d);c=np.cross(n,d);c/=np.linalg.norm(c)+1e-9;h=np.cross(d,c);A=[]
    for k,(s,e) in enumerate(((0,.8),(.45,1),(1,0))):
        o=p-n*.035+d*l*s+n*l*creux*math.sin(s*2.4)*.5
        if e==0:A.append(o);break
        for a,b in((-1,0),(1,0),(0,.45)):A.append(o+c*a*w*.5*e+h*b*w*.5*e*(1 if h@n>0 else -1))
    T=[]
    for a,b in((0,2),(2,1),(1,0)) if nom.startswith(('Queue','Head')) else ((0,2),(2,1)):T+=[(a,b,b+3),(a,b+3,a+3),(a+3,b+3,6)]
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
def tete():
    def f(P):
        A=P.copy();A[...,0]=np.abs(P[...,0])
        m=uni(.22,sup(A,(0,.4,.06),(1.0,.8,.84),2.7),sup(A,(.74,-.02,-.02),(.44,.42,.52),2.2),cap(A,(0,.12,-.55),(0,.04,-1.2),.46,.25),cap(A,(0,-.16,-.5),(0,-.14,-1.06),.26,.17))
        m=uni(.14,m,sup(A,(.46,.78,-.62),(.42,.13,.22),2)) # l'arcade
        m=moins(.16,m,sup(A,(.46,.46,-1.02),(.29,.27,.2),2)) # l'orbite
        m=moins(.05,m,sup(A,(0,-.115,-1.3),(.34,.018,.34),2)) # la fente de la bouche
        return m+bruit(P,3.2)*.022*np.clip((P[...,2]+1.05)*3,0,1)
    def zone(c): # 0 gris, 1 noir, 2 blanc
        x,y,z=np.abs(c[:,0]),c[:,1],c[:,2];g=bruit(c,7,2)*.05;y=y+g;x=x+g;m=np.zeros(len(c),int)
        haut=.72-.30*np.clip(x-.55,0,1);bas=.24-.62*np.clip(x-.42,0,1);sourcil=(z<-.1)&(y>=haut)&(y<haut+.26-.1*np.clip(x-.6,0,1))&(x>.12)
        joue=(y<bas+.02)&(y>-.45)&(x>.5)&(z<.42);mus=(z<-.62)&(y<.27-.35*np.clip(x-.2,0,1))|(z<-.45)&(y<.0)
        masque=(z<-.12)&(y>bas)&(y<haut);raie=(x<.1+.05*np.clip(y,0,1))&(z<-.35)&(y>.18)&(y<1.02)
        m[sourcil|joue|mus]=2;m[masque&~((z<-.95)&(y<.22))]=1;m[raie]=1;return m
    v,t,n=volume(('Head.Poil','Head.Noir','Head.Blanc'),f,(-1.5,-.75,-1.65),(1.5,1.4,1.1),.032,2500,zone)
    zz=lambda k:(lambda c:(zone(c)==k)*1.)
    arr=lambda p,m:vers(p[0]*.35,-.25,1)(p,m)
    semer(v,t,n,120,lambda c:(zone(c)==0)*((c[:,2]>-.55)|(c[:,1]>.9))*(c[:,1]>-.3),arr,ton('Head.MecheA','Head.MecheB'),(.28,.46),(.09,.14),graine=2)
    semer(v,t,n,46,lambda c:(zone(c)==2)*(np.abs(c[:,0])>.62)*(c[:,1]<.32),lambda p,m:V(np.sign(p[0])*1,-.5,.35),['Head.Blanc'],(.28,.5),(.1,.16),graine=3)
    semer(v,t,n,30,lambda c:(zone(c)==1)*(np.abs(c[:,0])>.66),lambda p,m:vers(np.sign(p[0])*.6,-.5,.8)(p,m),['Head.Noir'],(.16,.28),(.1,.15),graine=4)
    semer(v,t,n,12,lambda c:(c[:,1]<-.28)*(c[:,2]<-.35)*(c[:,2]>-1),vers(0,-.8,.6),['Head.Blanc'],(.14,.22),(.09,.13),graine=5) # le menton
    for k in range(5):a=(k-2)*.3;meche('Head.MecheB' if k%2 else 'Head.MecheA',V(math.sin(a)*.22,1.16,-.32+.05*(k%2)),V(0,1,-.2),V(math.sin(a)*.8,.75,.35+.1*(k%2)),.36-.04*abs(k-2),.13,.1) # l'épi
    # la truffe : deux ailes, deux narines luisantes
    f2=lambda P:moins(.03,uni(.07,sup(P,(0,.17,-1.4),(.2,.13,.15),2.2),cap(np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1),(.12,.13,-1.38),(.15,.12,-1.32),.09,.07)),sup(np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1),(.1,.12,-1.52),(.045,.035,.07),2))
    volume(('Head.Truffe',),f2,(-.35,-.05,-1.65),(.35,.4,-1.1),.02,260)
    tube('Head.Bouche',[(0,.08,-1.47),(0,-.02,-1.46),(0,-.09,-1.45)],[.014,.016,.014])
    tube('Head.Bouche',[(-.36,-.03,-1.02),(-.29,-.1,-1.2),(-.13,-.125,-1.4),(0,-.1,-1.45),(.13,-.125,-1.4),(.29,-.1,-1.2),(.38,.02,-1.0)],[.01,.02,.022,.022,.022,.02,.01])
    f3=lambda P:sup(P,(.2,-.16,-1.33),(.035,.075,.03),1.6);volume(('Head.Croc',),f3,(.1,-.3,-1.45),(.3,0,-1.2),.012,30)
    for s in(-1,1):
        for k in range(4):y=.06-k*.045;tube('Head.Moustache',[(s*.2,y,-1.24+k*.03),(s*.62,y+.05-k*.05,-1.22+k*.05),(s*(1.05-k*.06),y-.02-k*.12,-1.02+k*.05)],[.011,.008,.002],3)
    # sourcils : une touffe blanche, animée ; dessinée à droite puis en miroir
    fs=lambda P:cap(P,(.2,.83,-.8),(.86,.76,-.62),.085,.05)+bruit(P,8)*.012;v,t,n=volume(('Head.SourcilD',),fs,(0,.6,-1),(1.1,1.05,-.4),.022,150)
    semer(v,t,n,13,lambda c:(c[:,2]<-.6)*1.,lambda p,m:V(.75,.28,-.18),['Head.SourcilD'],(.16,.26),(.08,.12),graine=6)
    # oreilles : un cornet arrondi, le creux devant, la frange claire
    ho=lambda P:(P-V(.72,1.2,.1))@np.array([[math.cos(.26),math.sin(.26),0],[-math.sin(.26),math.cos(.26),0],[0,0,1]])
    def fo(P):
        q=ho(P);return moins(.05,sup(q,(0,.18,0),(.36,.46,.17),2.2),sup(q,(0,.2,-.17),(.25,.34,.15),2.1))
    v,t,n=volume(('Head.OreilleD',),fo,(.1,.6,-.3),(1.4,2,.5),.026,230)
    semer(v,t,n,16,lambda c:(ho(c)[:,1]<.42)*(c[:,1]>1.05)*1.,lambda p,m:vers(.2,1,.25)(p,m),['Head.OreilleD'],(.16,.27),(.08,.13),graine=7)
    fp=lambda P:sup(ho(P),(0,.2,-.045),(.25,.34,.06),2.1);v,t,n=volume(('Head.PavillonD',),fp,(.1,.6,-.3),(1.4,2,.3),.026,70)
    for k in range(6):a=-1+k*.4;meche('Head.PavillonD',V(.66+a*.17,1.06+abs(a)*.05,-.06),V(0,.1,-1),V(-a*.2-.12,1,-.3),.3,.09,.1)
    for q in('Sourcil','Oreille','Pavillon'):miroir('Head.'+q+'D','Head.'+q+'G')
    boule('Boule',(0,0,0),(1,1,1),12)
# --- ce que porte chaque classe : casquettes, lunettes noires, loupes, mégaphone, ballot
def classes():
    ab=lambda P:np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);inter=np.maximum
    visiere=lambda P:inter(sup(P+np.stack([P[...,0]*0,P[...,0]**2*.22+np.clip(-P[...,2]-.8,0,1)*.1,P[...,0]*0],-1),(0,.98,-.98),(.78,.04,.56),2.3),P[...,2]+.62)
    lo,hi=(-1.25,.6,-1.7),(1.25,1.85,1.15);dome('Casquette.Calotte',(0,.9,.07),(1.07,.76,.95),[(1.0,.06),(1.045,.05),(1.045,.2),(1.0,.21),(.985,.34),(.93,.52),(.82,.69),(.64,.83),(.42,.93),(.2,.985),(.11,.99),(.1,1.05),(.0,1.06)]);volume(('Casquette.Visiere',),visiere,lo,hi,.022,260)
    dome('Casquette.Ecusson',(0,.9,.07),(1.085,.775,.965),[(1.0,.2),(.99,.34),(.935,.52),(.83,.68),(.72,.77)],(-2.12,-1.02),8)
    verre=lambda P:sup(ab(P)-V(0,0,1)*(np.abs(P[...,0:1])*.12),(.47,.47,-1.1),(.41,.27,.05),2.7)
    volume(('Lunettes.Verres',),verre,(-1.1,.1,-1.3),(1.1,.9,-.8),.022,240)
    for q in(-1,1):tube('Lunettes.Monture',[(q*.84,.58,-1.0),(q*1.04,.57,-.75),(q*1.07,.55,-.2),(q*1.03,.42,.1)],[.045,.045,.04,.03],6)
    tube('Lunettes.Monture',[(-.16,.6,-1.13),(0,.63,-1.15),(.16,.6,-1.13)],[.04,.035,.04],6);tube('Lunettes.Monture',[(-.86,.7,-1.03),(-.45,.755,-1.13),(-.1,.68,-1.12),(.1,.68,-1.12),(.45,.755,-1.13),(.86,.7,-1.03)],[.035]*6,6)
    dome('Loupes.Sangle',(0,.98,.06),(.94,1,.83),[(.95,-.1),(1.03,-.09),(1.0,.09),(.92,.1)])
    x_=lambda P:ab(P)-V(.42,1.02,-.93);cy=lambda P,r,h:inter(np.hypot(x_(P)[...,0],x_(P)[...,1]+x_(P)[...,2]*-.2)-r,np.abs(x_(P)[...,2])-h)
    volume(('Loupes.Bague',),lambda P:moins(.02,cy(P,.33,.15)-.02,cy(P+V(0,0,.14),.245,.13)),(-.95,.5,-1.3),(.95,1.5,-.6),.024,460);volume(('Loupes.Verre',),lambda P:sup(ab(P),(.42,1.0,-1.0),(.27,.27,.07),2),(-.95,.5,-1.3),(.95,1.5,-.6),.024,200)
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
def buste():
    def f(P):
        A=P.copy();A[...,0]=np.abs(P[...,0])
        m=uni(.3,sup(P,(0,-.22,-.02),(.9,.72,.56),2.5),sup(P,(0,.34,.0),(.72,.52,.44),2.4),sup(A,(.6,.4,0),(.32,.3,.34),2.2),sup(P,(0,.78,.04),(.46,.34,.36),2.2),sup(P,(0,-.3,-.2),(.62,.5,.5),2.2))
        return m+bruit(P,3.4,1)*.02
    lo,hi=(-1.3,-1.2,-1),(1.3,1.3,.9);v,t,n=volume(('UpperTorso.Poil',),f,lo,hi,.04,760)
    ventre=lambda c:(c[:,2]<-.12)&(((np.abs(c[:,0])+bruit(c,7,3)*.05)/.6)**2+((c[:,1]+.2)/.78)**2<1)
    g=lambda P:f(P)-.018;w,s,_=tirer(g,lo,hi,.04);s=s[ventre(w[s].mean(1))];u,i=np.unique(s,return_inverse=True);w,s=w[u],i.reshape(-1,3);w,s,_=maigrir(w,s,np.zeros(len(s),int),240);ajoute('UpperTorso.Ventre',w,s,normales(g,w,.04))
    semer(w,s,normales(g,w,.04),44,lambda c:np.ones(len(c)),vers(0,-1,-.1),['UpperTorso.Ventre'],(.24,.4),(.08,.13),graine=11)
    for k in range(9):a=(k-4)*.3;meche('UpperTorso.Ventre',V(math.sin(a)*.36,.58-abs(k-4)*.03,-.38-.07*math.cos(a)),V(math.sin(a),.2,-1),V(math.sin(a)*.5,-1,-.45),.36-.03*abs(k-4),.16,.2) # le jabot
    for q in(-1,1):ruban('UpperTorso.Bretelles',f,lambda h:q*(.56-.1*h),-1.0,2.6,.17,.085)
    hors=lambda c:(~ventre(c))*(c[:,1]<.75)*(c[:,1]>-.8)*1.
    semer(v,t,n,150,hors,vers(0,-1,.12),ton('UpperTorso.MecheA','UpperTorso.MecheB'),(.3,.52),(.09,.14),graine=12)
def bassin():
    f=lambda P:uni(.2,sup(P,(0,-.02,.0),(.86,.42,.55),2.5),sup(P,(0,.1,-.12),(.62,.4,.5),2.2))+bruit(P,3.4,4)*.018
    v,t,n=volume(('LowerTorso.Poil',),f,(-1.1,-.7,-.9),(1.1,.7,.8),.045,340);semer(v,t,n,54,lambda c:(c[:,1]<.25)*(c[:,1]>-.3)*1.,vers(0,-1,.1),ton('LowerTorso.MecheA','LowerTorso.MecheB'),(.26,.42),(.09,.14),graine=13)
def membres():
    def m(nom,f,lo,hi,cible,nb,ou,noms,l=(.22,.38),w=(.07,.11),g=20,dire=vers(0,-1,.25)):
        v,t,n=volume((nom,),f,lo,hi,.032,cible);semer(v,t,n,nb,ou,dire,noms,l,w,graine=g)
    rond=lambda c,r,n=2.4,k=0:(lambda P:sup(P,c,r,n)+bruit(P,4,k)*.014)
    f=lambda P:uni(.14,sup(P,(0,.3,0),(.36,.36,.37),2.3),cap(P,(0,.2,0),(0,-.52,0),.33,.29))+bruit(P,4,5)*.014
    m('RightUpperArm.Poil',f,(-.6,-1,-.6),(.6,.8,.6),260,48,lambda c:(c[:,1]>-.62)*(c[:,0]>-.12)*1.,ton('RightUpperArm.MecheA','RightUpperArm.MecheB'))
    f=lambda P:uni(.1,cap(P,(0,.42,0),(0,-.45,-.01),.2,.19),sup(P,(0,-.1,.02),(.235,.3,.24),2.2))+bruit(P,4.4,6)*.012
    m('RightLowerArm.Noir',f,(-.5,-.9,-.5),(.5,.9,.5),220,26,lambda c:((c[:,2]>.0)|(c[:,0]>.08))*(c[:,1]>-.35)*(c[:,1]<.4),['RightLowerArm.Noir'],(.18,.3),(.07,.1),21)
    f=lambda P:uni(.16,sup(P,(0,.12,0),(.44,.42,.44),2.4),cap(P,(0,0,0),(0,-.42,-.02),.4,.33))+bruit(P,4,7)*.016
    m('RightUpperLeg.Poil',f,(-.7,-1,-.7),(.7,.8,.7),260,42,lambda c:(c[:,1]>-.55)*(c[:,0]>-.2)*1.,ton('RightUpperLeg.MecheA','RightUpperLeg.MecheB'),(.24,.38),(.08,.12),22)
    f=lambda P:uni(.12,cap(P,(0,.34,.0),(0,-.36,.03),.24,.21),sup(P,(0,-.02,.05),(.255,.28,.25),2.2))+bruit(P,4.4,8)*.012
    m('RightLowerLeg.Noir',f,(-.6,-.8,-.6),(.6,.8,.6),220,24,lambda c:((c[:,2]>.0)|(c[:,0]>.08))*(c[:,1]>-.25)*1.,['RightLowerLeg.Noir'],(.18,.3),(.08,.11),23)
    # la main : une paume, quatre longs doigts et un pouce, comme celle d'un vrai raton
    doigts=[((x*.8,-.02,-.12),(x,-.12,-.4+abs(x+.02)*.35),(x*1.06,-.3,-.53+abs(x+.02)*.4)) for x in(-.24,-.08,.09,.25)]+[((-.2,0,.02),(-.38,-.12,-.1),(-.4,-.26,-.2))]
    f=lambda P:uni(.05,sup(P,(0,.04,.0),(.29,.2,.3),2.4),cap(P,(0,.05,.0),(0,.3,0),.2,.19),*[uni(.02,cap(P,a,b,.095,.075),cap(P,b,c,.075,.055)) for a,b,c in doigts])
    volume(('RightHand.Noir',),f,(-.65,-.6,-.85),(.65,.6,.6),.022,520)
    for a,b,c in doigts:b,c=V(*b),V(*c);d=(c-b)/np.linalg.norm(c-b);tube('RightHand.Griffe',[c+d*.02,c+d*.09+V(0,-.005,-.01),c+d*.16+V(0,-.03,.02)],[.034,.026,.004],5)
    ort=[(x,-.03,-.42+abs(x)*.25) for x in(-.27,-.1,.08,.26)]
    f=lambda P:uni(.07,sup(P,(0,0,-.04),(.32,.15,.44),2.5),sup(P,(0,.12,.18),(.23,.22,.24),2.2),*[cap(P,(x*.85,-.01,z+.2),(x,-.045,z-.1),.11,.085) for x,_,z in ort])
    volume(('RightFoot.Noir',),f,(-.6,-.35,-.9),(.6,.55,.7),.026,360)
    for x,_,z in ort:tube('RightFoot.Griffe',[(x,-.03,z-.14),(x,-.05,z-.24),(x,-.11,z-.31)],[.036,.027,.004],5)
    for q in[k for k in PIECES if k.startswith('Right')]:miroir(q,'Left'+q[5:])
    for q in[k for k in PIECES if k.startswith('Right')and('Leg'in k or'Foot'in k)and 0]:pass
# --- la queue : sept anneaux touffus, chacun à la cote 1 x 1 x .45, la pointe des mèches vers l'arrière (+Z)
def queue():
    for k in range(1,8):
        nom='Queue%d'%k;a,b=(.5,.5) if k<7 else (.5,.2);pts=(lambda P,a=a,b=b,k=k:cap(P,(0,0,-.16),(0,0,.16 if k<7 else .34),.5 if k<7 else .5,.47 if k<7 else .14)*1.+bruit(P,3.6,k)*.02+np.maximum(np.abs(P[...,2])-.36 if k<7 else P[...,2]*0-1,0)*2.2)
        v,t,n=volume((nom,),pts,(-.75,-.75,-.8),(.75,.75,.9),.05,110);semer(v,t,n,21 if k<7 else 12,lambda c:(np.hypot(c[:,0],c[:,1])>.2)*(c[:,2]>-.3)*(c[:,2]<.3),lambda p,m:V(0,-.12,1)+m*.32,[nom],(.2,.36),(.15,.22),graine=40+k)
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
def ecrire():
    J=[];tot=0
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
    for nom,L in PIECES.items():
        v,t,n,d=[],[],[],0
        for a,b,c in L:v.append(a);t.append(b+d);n.append(c);d+=len(a)
        v,t,n=np.concatenate(v),np.concatenate(t),np.concatenate(n);B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);cle=nom.replace('.','_');m=bpy.data.meshes.new(cle);m.from_pydata(B(v).tolist(),[],t.tolist());m.polygons.foreach_set('use_smooth',[True]*len(t));N=B(n);m.normals_split_custom_set_from_vertices(N.tolist())
        o=bpy.data.objects.new(cle,m);bpy.context.scene.collection.objects.link(o);a,b=v.min(0),v.max(0);J.append(dict(n=cle,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)));tot+=len(t)
    for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
        bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    f=os.path.join(ICI,'..','..','modeles','monstres','ratons');json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_materials='NONE')
    print(len(J)-3,'pièces',tot,'triangles',{q['n']:q['tri'] for q in J})
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True);tete();classes();buste();bassin();membres();queue();bloc();ecrire()
