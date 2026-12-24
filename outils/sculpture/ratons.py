# ratons.py : le corps des ratons, sculpté par formules et poil par poil → modeles/monstres/ratons.glb (« ratons » dans Modeles3D).
# Une pièce par zone de couleur, teintée dans le jeu, sinon les skins de la boutique ne pourraient plus repeindre le pelage ; par-dessus, une seule image transparente (ratons_poil.png) dessine mèches et ombres.
# Chaque pièce est posée autour du centre de son membre, aux cotes REF ci-dessous ; C.modeler (Catalogue.luau) la met à l'échelle de chaque classe.
import bpy,os,re,sys,math,json,numpy as np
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
def meche(nom,p,n,d,l,w,creux=.1):
    w*=.72 # une mèche : une lame à trois pans qui se courbe vers le bas ; elle prend la lumière de la peau dessous, donc elle s'y fond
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
def tete():
    dents=lambda u,n,a:a*(np.abs((u*n)%1-.5)*2-.5) # les bords de couleur finissent en pointes de poil
    def zone(c): # 0 gris, 1 noir, 2 beige
        x,y,z=np.abs(c[:,0]),c[:,1],c[:,2];m=np.zeros(len(c),int);cl=lambda v:np.clip(v,0,1)
        haut=.76-.42*cl(x-.55);bas=.1-.5*cl(x-.42);y2=y+dents(x,5.5,.07)
        sourcil=(z<-.12)&(y>=haut)&(y2<haut+.27-.22*cl(x-.55))&(x>.1)
        museau=(z<-.5)&(y<.13+.12*cl(.3-x));joue=(y<bas+.02)&(y>-.5)&(z+dents(y,6,.12)<-.3)
        masque=(z+dents(y,5,.16)<-.02)&(y>bas)&(y<haut);raie=(x<.085+.06*cl(y-.5)-.22*cl(y-1.0))&(z<-.2)&(y>.2)&(y<1.32)
        m[sourcil|joue|museau]=2;m[masque]=1;m[(z<-.72)&(y<.2)&(x<.42)]=2;m[raie&~(y<.24)]=1;return m
    volume(('Head.Poil','Head.Noir','Head.Blanc'),crane,(-1.5,-.7,-1.5),(1.5,1.75,1.2),.03,3000,zone)
    A=sym
    volume(('Head.Truffe',),lambda P:uni(.06,sup(P,(0,.2,-1.24),(.18,.12,.13),2.1),sup(P,(0,.12,-1.23),(.09,.09,.09),2)),(-.35,-.05,-1.5),(.35,.45,-.9),.022,240)
    L=[]
    for x,y in((-.27,-.095),(-.2,-.11),(-.12,-.115),(-.04,-.09),(0,-.06),(.04,-.09),(.12,-.115),(.2,-.105),(.28,-.06)):L.append((x,y,surface(crane,x,y)-.004))
    tube('Head.Bouche',L,[.004,.009,.012,.013,.013,.013,.012,.01,.005]);tube('Head.Bouche',[(0,.1,surface(crane,0,.1)-.004),(0,-.05,surface(crane,0,-.05)-.004)],[.012,.012])
    # oreilles : grandes, rondes, le creux rose et deux mèches dedans
    ho=lambda P:(P-V(.68,1.08,.1))@np.array([[math.cos(.3),math.sin(.3),0],[-math.sin(.3),math.cos(.3),0],[0,0,1]])
    def fo(P):q=ho(P);return moins(.05,sup(q,(0,.2,0),(.36,.44,.19),2.2),sup(q,(0,.2,-.19),(.25,.32,.16),2.1))
    volume(('Head.OreilleD',),fo,(.1,.6,-.3),(1.5,2,.5),.026,360)
    volume(('Head.PavillonD',),lambda P:uni(.02,sup(ho(P),(0,.2,-.05),(.255,.325,.05),2.1),pointe(ho(P),(-.12,-.05,-.1),(-.06,.12,-.15),(.02,.3,-.13),.07),pointe(ho(P),(.06,-.05,-.1),(.08,.08,-.15),(.12,.2,-.13),.06)),(.1,.6,-.35),(1.5,2,.3),.022,260)
    for q in('Oreille','Pavillon'):miroir('Head.'+q+'D','Head.'+q+'G')
    boule('Boule',(0,0,0),(1,1,1),16)
# --- ce que porte chaque classe : casquettes, lunettes noires, loupes, mégaphone, ballot
def classes():
    ab=lambda P:np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1);inter=np.maximum
    visiere=lambda P:inter(sup(P+np.stack([P[...,0]*0,P[...,0]**2*.22+np.clip(-P[...,2]-.8,0,1)*.1,P[...,0]*0],-1),(0,1.01,-.9),(.66,.035,.5),2.3),P[...,2]+.56)
    lo,hi=(-1.25,.6,-1.7),(1.25,1.85,1.15);dome('Casquette.Calotte',(0,.93,.1),(.97,.6,.9),[(1.0,.06),(1.045,.05),(1.045,.2),(1.0,.21),(.985,.34),(.93,.52),(.82,.69),(.64,.83),(.42,.93),(.2,.985),(.11,.99),(.1,1.05),(.0,1.06)]);volume(('Casquette.Visiere',),visiere,lo,hi,.022,260)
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
def buste():
    def f(P):
        A=sym(P);return uni(.3,sup(P,(0,-.46,-.08),(1.02,.86,.76),2.1),sup(P,(0,.2,-.02),(.7,.62,.5),2.1),sup(A,(.52,.26,.02),(.34,.38,.38),2),sup(P,(0,.72,.0),(.5,.4,.42),2))
    lo,hi=(-1.3,-1.5,-1.1),(1.3,1.3,1);volume(('UpperTorso.Poil',),f,lo,hi,.045,900)
    def ventre(c):a=np.arctan2(c[:,0],-(c[:,1]+.4));return (c[:,2]<-.1)&((c[:,0]/.68)**2+((c[:,1]+.4)/.92)**2+.13*(np.abs((a*3.6)%1-.5)*2-.5)<1)
    g=lambda P:f(P)-.014;w,q,_=tirer(g,lo,hi,.03);q=q[ventre(w[q].mean(1))];u,i=np.unique(q,return_inverse=True);w,q=w[u],i.reshape(-1,3);w,q,_=maigrir(w,q,np.zeros(len(q),int),420);ajoute('UpperTorso.Ventre',w,q,normales(g,w,.04))
    for q in(-1,1):ruban('UpperTorso.Bretelles',f,lambda h:q*(.56-.1*h),-1.0,2.6,.17,.035)
def bassin():
    def ventre(c):y=c[:,1]*.94-.89;a=np.arctan2(c[:,0],-(y+.4));return (c[:,2]<-.1)&((c[:,0]/.68)**2+((y+.4)/.92)**2+.13*(np.abs((a*3.6)%1-.5)*2-.5)<1)
    f=lambda P:uni(.25,sup(P,(0,-.02,-.06),(1.01,.76,.75),2.1),sup(P,(0,0,.24),(.66,.6,.5),2))
    volume(('LowerTorso.Poil',),f,(-1.2,-.9,-1),(1.2,.9,1.1),.05,420)
    g=lambda P:f(P)-.014;w,q,_=tirer(g,(-1.2,-.9,-1),(1.2,.9,1.1),.03);q=q[ventre(w[q].mean(1))];u,i=np.unique(q,return_inverse=True);w,q=w[u],i.reshape(-1,3);w,q,_=maigrir(w,q,np.zeros(len(q),int),220);ajoute('LowerTorso.Ventre',w,q,normales(g,w,.04))
def membres():
    def m(nom,f,cible,r=.8):volume((nom,),f,(-r,-1.1,-r),(r,.95,r),.034,cible)
    # le bras, court et dodu, finit en pointes de poil au-dessus de la patte noire
    m('RightUpperArm.Poil',lambda P:uni(.05,uni(.12,cap(P,(0,.2,0),(0,-.4,0),.33,.37),sup(P,(0,-.42,0),(.41,.28,.41),2)),*[pointe(P,(.24*math.cos(a),-.42,.24*math.sin(a)),(.36*math.cos(a),-.6,.36*math.sin(a)),(.44*math.cos(a),-.8,.44*math.sin(a)),.13) for a in(.1,1.0,1.9,-.8,2.9)]),520)
    m('RightLowerArm.Noir',lambda P:cap(P,(0,.2,0),(0,-.45,-.01),.23,.22),200,.6)
    m('RightUpperLeg.Poil',lambda P:uni(.05,uni(.2,sup(P,(0,.12,0),(.48,.5,.52),2),cap(P,(0,0,.0),(0,-.4,.0),.38,.33)),*[pointe(P,(.2*math.cos(a),-.45,.2*math.sin(a)),(.32*math.cos(a),-.6,.32*math.sin(a)),(.38*math.cos(a),-.74,.38*math.sin(a)),.11) for a in(.2,1.2,2.1)]),460)
    m('RightLowerLeg.Noir',lambda P:cap(P,(0,.16,.02),(0,-.36,.04),.26,.25),200,.6)
    # la patte : une moufle à quatre doigts ronds et un pouce
    doigts=[((x*.8,-.06,-.1),(x,-.16,-.3+abs(x)*.25),.115) for x in(-.2,-.02,.17)]+[((-.2,.0,.02),(-.33,-.1,-.12),.09)]
    volume(('RightHand.Noir',),lambda P:uni(.045,sup(P,(0,.02,.0),(.3,.22,.3),2.2),cap(P,(0,.05,.0),(0,.3,0),.22,.21),*[cap(P,a,b,r,r*.85) for a,b,r in doigts]),(-.65,-.5,-.7),(.65,.65,.6),.026,420)
    volume(('RightFoot.Noir',),lambda P:uni(.05,sup(P,(0,.02,-.02),(.36,.17,.46),2.3),sup(P,(0,.14,.14),(.27,.24,.28),2.1),*[sup(P,(x,.0,-.44+abs(x)*.3),(.125,.12,.14),2) for x in(-.22,0,.22)]),(-.65,-.35,-.9),(.65,.6,.7),.028,340)
    for q in[k for k in PIECES if k.startswith('Right')]:miroir(q,'Left'+q[5:])
# --- la queue : sept anneaux, chacun à la cote 1 x 1 x .45 ; le bord de chacun finit en grandes pointes sur le suivant
def queue():
    for k in range(1,8):
        n=9;A=[];T=[];rr=[(.4,-.3),(.5,-.05),(.5,.14)] if k<7 else [(.44,-.3),(.42,0),(.26,.3)]
        for r,z in rr:
            for a in range(2*n):t=(a+k*.5)*math.pi/n;A.append((r*math.cos(t),r*math.sin(t),z))
        for q in range(len(rr)-1):
            for a in range(2*n):o,p=q*2*n+a,q*2*n+(a+1)%(2*n);T+=[(o,p,p+2*n),(o,p+2*n,o+2*n)]
        b=(len(rr)-1)*2*n
        if k<7:
            for a in range(n): # une pointe tous les deux sommets, légèrement décollée
                t=(2*a+1+k*.5)*math.pi/n;i=len(A);d=.1*math.sin(a*2.4+k);A+=[(.56*math.cos(t),.56*math.sin(t),.5+d),(.4*math.cos(t),.4*math.sin(t),.12)];x,y,z=b+2*a,b+2*a+1,b+(2*a+2)%(2*n);T+=[(x,y,i),(y,z,i),(z,i+1,i),(i+1,x,i)]
        else:
            i=len(A);A.append((0,.03,.72));T+=[(b+a,b+(a+1)%(2*n),i) for a in range(2*n)]
        A,T=np.array(A,float),np.array(T);N=A*V(1,1,0)+V(0,0,.06 if k<7 else .12);N/=np.linalg.norm(N,axis=1)[:,None]+1e-9;g=np.cross(A[T[:,1]]-A[T[:,0]],A[T[:,2]]-A[T[:,0]]);c=A[T].mean(1)*V(1,1,0)
        if (g[:20]*c[:20]).sum()<0:T=T[:,::-1]
        ajoute('Queue%d'%k,A,T,N)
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
def ecrire():
    J=[];tot=0;peints=[]
    for o in list(bpy.data.objects):bpy.data.objects.remove(o)
    for nom,L in PIECES.items():
        v,t,n,d=[],[],[],0
        for a,b,c in L:v.append(a);t.append(b+d);n.append(c);d+=len(a)
        v,t,n=np.concatenate(v),np.concatenate(t),np.concatenate(n);B=lambda q:np.stack([q[:,0],-q[:,2],q[:,1]],1);cle=nom.replace('.','_');m=bpy.data.meshes.new(cle);m.from_pydata(B(v).tolist(),[],t.tolist());m.polygons.foreach_set('use_smooth',[True]*len(t));N=B(n);m.normals_split_custom_set_from_vertices(N.tolist())
        o=bpy.data.objects.new(cle,m);bpy.context.scene.collection.objects.link(o);peints+=[o] if re.match('Head|Upper|Lower|Right|Queue',nom)and not re.search('Truffe|Bouche|Bretelles',nom) else [];a,b=v.min(0),v.max(0);J.append(dict(n=cle,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)));tot+=len(t)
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
    bpy.ops.wm.read_factory_settings(use_empty=True);tete();classes();buste();bassin();membres();queue();bloc();ecrire()
