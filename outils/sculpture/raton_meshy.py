# raton_meshy.py : découpe le raton fait par le créateur avec Meshy (modeles/meshy/raton.stl, sans couleurs) en pièces pour ratons.py, dans les cotes de REF.
import bpy,bmesh,os,math,numpy as np
ICI=os.path.dirname(os.path.abspath(__file__));V=lambda *a:np.array(a,float)
def charger(): # aux axes de Roblox : Y en haut, -Z devant ; 50 unités de haut
    import struct
    b=open(os.path.join(ICI,'..','..','modeles','meshy','raton.stl'),'rb').read();n=struct.unpack('<I',b[80:84])[0];a=np.frombuffer(b,np.dtype([('n','<3f4'),('v','<9f4'),('a','<u2')]),n,84)
    P=a['v'].reshape(-1,3);P=np.stack([-P[:,0],P[:,2],P[:,1]],1).astype(float);u,i=np.unique(P.round(4),axis=0,return_inverse=True);return u,i.reshape(-1,3)
def tourY(a):c,s=math.cos(a),math.sin(a);return np.array([[c,0,s],[0,1,0],[-s,0,c]])
def tourZ(a):c,s=math.cos(a),math.sin(a);return np.array([[c,-s,0],[s,c,0],[0,0,1]])
def couper(v,t,plans): # garde ce qui est du côté de la normale de chaque plan, et rebouche
    b=bmesh.new();L=[b.verts.new(p) for p in v]
    for f in t:
        try:b.faces.new([L[k] for k in f])
        except ValueError:pass
    for p,n in plans:
        r=bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=p,plane_no=n,clear_inner=True,dist=1e-5);e=[x for x in r['geom_cut'] if isinstance(x,bmesh.types.BMEdge)]
        if e:bmesh.ops.holes_fill(b,edges=e,sides=0)
    iles(b);bmesh.ops.triangulate(b,faces=b.faces[:]);return rendre(b)
def retirer(v,t,plans): # l'inverse : enlève ce qui est du bon côté de tous les plans à la fois (un bras), et rebouche
    b=bmesh.new();L=[b.verts.new(p) for p in v]
    for f in t:b.faces.new([L[k] for k in f])
    for p,n in plans:bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=p,plane_no=n,dist=1e-5)
    c=[f for f in b.faces if all((np.array(f.calc_center_median())-V(*p))@V(*n)>0 for p,n in plans)];bmesh.ops.delete(b,geom=c,context='FACES');bmesh.ops.holes_fill(b,edges=[e for e in b.edges if e.is_boundary],sides=0)
    iles(b);bmesh.ops.triangulate(b,faces=b.faces[:]);return rendre(b)
def iles(b): # ne garde que le plus gros morceau
    vus=set();G=[]
    for x in b.verts:
        if x in vus:continue
        p=[x];vus.add(x);g=[]
        while p:
            y=p.pop();g.append(y)
            for e in y.link_edges:
                z=e.other_vert(y)
                if z not in vus:vus.add(z);p.append(z)
        G.append(g)
    G.sort(key=len);bmesh.ops.delete(b,geom=[x for g in G[:-1] for x in g],context='VERTS')
def rendre(b):
    b.verts.ensure_lookup_table();b.verts.index_update();v=np.array([x.co for x in b.verts]);t=np.array([[x.index for x in f.verts] for f in b.faces]);b.free();return v,t
def miroir(v,t): # la moitié droite, recollée à son reflet
    b=bmesh.new();L=[b.verts.new(p) for p in v]
    for f in t:b.faces.new([L[k] for k in f])
    bmesh.ops.bisect_plane(b,geom=b.verts[:]+b.edges[:]+b.faces[:],plane_co=(0,0,0),plane_no=(1,0,0),clear_inner=True,dist=.02);bmesh.ops.triangulate(b,faces=b.faces[:])
    v,t=rendre(b);v[np.abs(v[:,0])<.03,0]=0;n=len(v);W=np.concatenate([v,v*V(-1,1,1)]);T=np.concatenate([t,t[:,::-1]+n]);u,i=np.unique(W.round(4),axis=0,return_inverse=True);T=i.reshape(-1)[T];return u,T[(T[:,0]!=T[:,1])&(T[:,1]!=T[:,2])&(T[:,0]!=T[:,2])]
LACET=13. # il regarde un peu de côté : la tête est remise de face
def tete():
    v,t=charger();v=v-V(1,0,-7);k=v[:,1]>30;R=tourY(math.radians(-LACET))
    v2=v@R.T;v2,t=couper(v2,t,[((0,33.95,0),(0,1,0))]);v2[:,0]-=0
    return miroir(v2,t)
K=.108 # tête : une unité de crâne pour 9,26 unités du fichier
tet=lambda v:(v-V(0,33.2,0))*K+V(0,-.39,0)
def oreille(v,t):return couper(v,t,[((4.8,47.0,0),(4.2,5,0))])
def sans_oreilles(v,t):return couper(v,t,[((s*4.8,47.3,0),(-s*4.2,-5,0)) for s in(-1,1)])
# le corps : la moitié droite et son reflet (la queue d'origine part de côté, celle du jeu la remplace)
CENTRE=dict(UpperTorso=(0,.22,0),LowerTorso=(0,-.69,0),UpperLeg=(.41,-1.19,0),LowerLeg=(.41,-1.78,0),Foot=(.41,-2.29,0)) # raton3, en studs
E3=dict(UpperTorso=(.935,1.007,.911),LowerTorso=(.931,.972,.911),UpperLeg=(.92,1.07,.93),LowerLeg=(.93,1.08,.905),Foot=(1.12,.96,1.05),UpperArm=(.973,.973,.974),LowerArm=(.91,.96,.89),Hand=(.97,.96,.95))
def corps():
    v,t=charger();v=v-V(1,0,-7);tronc=lambda m,p:(p*V(.095,.1024,.095)+V(0,-2.43,0)-V(*CENTRE[m]))/V(*E3[m]);R={}
    bras=V(.868,-.496,0);S=V(7,29.5,-.8)
    aisselle=(V(6.9,28.4,0),V(.64,.72,0));sain=couper(v,t,[((0,0,8.4),(0,0,-1)),((0,33.3,0),(0,-1,0))]);sain=retirer(*sain,[(S+bras*1.6,bras),aisselle]);sain=miroir(*sain)
    for m,a,b in(('UpperTorso',12.6,99),('LowerTorso',10.2,20)):
        w,q=couper(*sain,[((0,a,0),(0,1,0)),((0,b,0),(0,-1,0))]);k=1-.12*np.clip((16.2-w[:,1])/3.6,0,1)**2 if m=='UpperTorso' else 1-.09*np.clip((w[:,1]-14.5)/5,0,1);w=w*np.stack([k,k*0+1,k],1);R[m]=(tronc(m,w),q) # chacun rentre sous l'autre : pas de pli quand il se penche
    for m,a,b in(('UpperLeg',7.2,15.5),('LowerLeg',2.6,9.2),('Foot',-1,3.9)):
        w,q=couper(*sain,[((0,a,0),(0,1,0)),((0,b,0),(0,-1,0)),((.05,0,0),(1,0,0))]);R[m]=(tronc(m,w),q)
    Z=tourZ(math.radians(-60.3))
    for m,a,b,haut in(('UpperArm',-7.4,-.9,.36),('LowerArm',-14,-5.4,.24+6.4*.1024),('Hand',-99,-12.6,.11+13.2*.1024)):
        w,q=couper(v,t,[(S+bras*-b,bras),(S+bras*-a,-bras),aisselle,((0,33,0),(0,-1,0))]);w=(w-S)@Z.T;R[m]=((w*V(.108,.1024,.108)+V(0,haut,0))/V(*E3[m]),q)
    return R
