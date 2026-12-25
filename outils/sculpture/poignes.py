# poignes.py sortie : ce que le raton voit de lui en partie (version 72). Trois pattes : celle qui serre la lampe, celle qui porte un objet à lancer, la patte libre et son reflet ; et une vraie lampe de poche cabossée.
# Tout est fait par formules, dans le repère de l'objet tenu : l'avant est -Z. Écrit mains.glb/.json (modeles/monstres). Les poils et la peau sont unis (teintés par le skin) ; seule la lampe a une image.
import sys,os
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);OUT=sys.argv[1]
_s=open(ICI+'/creature_employe.py',encoding='utf8').read();exec(_s[_s.index('import bpy'):_s.index('# ---- les articulations')]);exec(_s[_s.index('# ---- monter'):_s.index('D=lambda *P')]);exec(_s[_s.index('def deplier'):_s.index('OUV={')])
sm=lambda P,i:P[...,i]
def poils(P,m,a,b,r0): # la fourrure : des mèches fines couchées vers la patte, et une collerette de pointes au poignet
    a=V(*a);d=nor(V(*b)-a);t=(P-a)@d;q=P-a-t[...,None]*d;an=np.arctan2(q[...,1],q[...,0]);k=np.stack([np.cos(an)*5.2,np.sin(an)*5.2,t*1.7],-1);m=m-.030*(1-np.abs(B3(k,2.3,31)))**4-.018*(1-np.abs(B3(k*V(1,1,.8),5.0,32)))**3+.028
    u=nor(np.cross(d,V(0,1,0)));w=np.cross(u,d);L=[]
    for i in range(19):g=i*2*np.pi/19+.2*np.sin(i*5.);e=u*math.cos(g)+w*math.sin(g);l=.20+.09*math.sin(i*2.7);L.append(tub(P,[a+d*.16+e*r0*.98,a-d*l*.35+e*r0*1.10,a-d*l+e*r0*(1.0+.12*math.sin(i*4.1))],[.052,.040,.005],.02))
    return uni(.02,m,*L)
def doigt(P,pts,r,griffe=.085): # deux phalanges, des coussinets au bout ; rend la chair et la griffe
    m=tub(P,pts,r,.022);
    for p,q in zip(pts[1:-1],r[1:-1]):m=uni(.02,m,ell(P,p,(q*1.13,)*3))
    e=V(*pts[-1]);d=nor(e-V(*pts[-2]));m=uni(.02,m,ell(P,e-d*.01,(r[-1]*1.12,)*3));return m,e,d
def griffes(P,L,bas):
    o=[]
    for e,d in L:n=nor(np.cross(np.cross(d,bas),d));o.append(tub(P,[e+d*.022-n*.018,e+d*.075-n*.016,e+d*.125+n*.022],[.024,.017,.004],.01))
    return np.minimum.reduce(o)
arc=lambda a,r,z:V(math.cos(math.radians(a))*r,math.sin(math.radians(a))*r,z)
# ---- la patte gauche qui serre la lampe : paume à gauche, les doigts passent dessous et remontent à droite, le pouce est couché dessus
CG=[]
for k in range(4):z=.26-.150*k;CG.append(([arc(196,.265,z+.03),arc(248,.262,z+.005),arc(306,.252,z-.02),arc(372-6*abs(k-1.4),.236,z-.03)],[.076,.070,.062,.052]))
PG=([(-.255,.06,.30),(-.185,.205,.10),(-.075,.246,-.15),(-.035,.238,-.33)],[.088,.076,.062,.050])
AG=((-.275,-.05,.32),(-.86,-1.02,2.35))
def mainG(P):
    m=uni(.07,ell(P,(-.268,-.01,.04),(.085,.19,.33)),tub(P,[(-.255,-.03,.22),(-.30,-.10,.52)],[.135,.135],.05))
    for p,r in CG+[PG]:m=uni(.030,m,doigt(P,p,r)[0])
    for k in range(4):m=uni(.018,m,cap(P,(-.335,.02+.03*k,.34),arc(196,.300,.26-.150*k),.016,.020)) # les tendons
    return np.maximum(m,-(np.hypot(P[...,0],P[...,1])-.176))+.0035*B3(P,13,3)
def griffeG(P):return griffes(P,[doigt(P[:1,:1,:1] if P.ndim==4 else P[:1],*c)[1:] for c in CG],V(-1,.2,0)) if 0 else griffes(P,[(V(*c[0][-1]),nor(V(*c[0][-1])-V(*c[0][-2]))) for c in CG+[PG]],V(-.2,-1,0))
def bras(a,b,r0,r1):return lambda P:poils(P,uni(.06,tub(P,[a,V(*a)*.72+V(*b)*.28,b],[r0,r0*1.16,r1],.08),ell(P,V(*a)+nor(V(*b)-V(*a))*.05,(r0*1.12,)*3)),a,b,r0)
# ---- la droite, en coupe sous l'objet
CD=[([(x*.82,-.30,-.16),(x*1.28,-.235,-.44),(x*1.52,-.04,-.62),(x*1.42,.15,-.655)],[.078,.068,.058,.048]) for x in(-.235,-.080,.080,.235)]
PD=([(-.24,-.27,.12),(-.46,-.20,-.02),(-.60,-.01,-.11),(-.605,.15,-.14)],[.086,.072,.060,.049]);AD=((.03,-.36,.26),(.52,-1.10,2.20))
def mainD(P):
    m=uni(.08,ell(P,(0,-.335,.02),(.27,.085,.27)),tub(P,[(.01,-.33,.12),(.03,-.36,.30)],[.13,.120],.05))
    for p,r in CD+[PD]:m=uni(.032,m,doigt(P,p,r)[0])
    return m+.0035*B3(P,13,4)
# ---- la patte libre : à plat, les doigts à demi pliés
CL=[([(x*.80,.0,-.20),(x*1.18,.045,-.45),(x*1.30,.005,-.66-.05*(1-abs(x)*3)),(x*1.26,-.085,-.79-.06*(1-abs(x)*3))],[.074,.064,.055,.046]) for x in(-.225,-.075,.075,.225)]
PL=([(-.17,-.03,.06),(-.33,-.03,-.13),(-.40,-.06,-.31),(-.385,-.115,-.42)],[.080,.068,.056,.046]);AL=((0,-.02,.20),(.12,-.20,2.05))
def mainL(P):
    m=uni(.08,ell(P,(0,0,-.03),(.245,.095,.27)),tub(P,[(0,-.005,.05),(0,-.02,.36)],[.125,.130],.05))
    for p,r in CL+[PL]:m=uni(.032,m,doigt(P,p,r)[0])
    for x in(-.225,-.075,.075,.225):m=uni(.02,m,cap(P,(x*.35,.085,.16),(x*.80,.060,-.20),.014,.022))
    return m+.0035*B3(P,13,5)
gr=lambda L,b:(lambda P:griffes(P,[(V(*c[0][-1]),nor(V(*c[0][-1])-V(*c[0][-2]))) for c in L],b))
# ---- la lampe : un tube d'aluminium peint en noir, usé jusqu'au métal, une tête évasée crénelée, un bouton, un vieux scotch
def tour(P,L): # un profil tourné autour de Z : [(z, rayon)…]
    r=np.hypot(P[...,0],P[...,1]);z=P[...,2];R_=np.interp(z,[a for a,_ in L],[b for _,b in L]);return np.maximum(r-R_,np.maximum(L[0][0]-z,z-L[-1][0]))*.8
def lampe(P):
    an=np.arctan2(P[...,1],P[...,0]);z=P[...,2]
    m=tour(P,[(-.98,.300),(-.94,.312),(-.80,.300),(-.60,.215),(-.52,.205),(-.50,.185),(-.46,.168),(.52,.168),(.54,.186),(.66,.186),(.70,.170),(.72,.10)])
    m=m+.006*np.cos(an*26)*ss(-.44,-.40,z)*ss(.50,.46,z)*(np.sin(z*150)*.5+.5);m=np.maximum(m,-(np.hypot(P[...,0],P[...,1])-.258+ss(-.98,-.90,z)*.06*0-.0+np.maximum(z+.90,0)*2.2)) # moletage, puis le creux du réflecteur
    cr=np.cos(an*8);m=m+.014*ss(.6,.9,cr)*ss(-.99,-.975,z)*ss(-.86,-.90,z)
    m=uni(.012,m,ell(P,(0,.178,-.30),(.045,.030,.075)));m=uni(.02,m,ell(P,(-.02,-.165,.40),(.10,.012,.08)));return m+.010*np.exp(-(((P[...,0]-.12)/.06)**2+((P[...,1]-.12)/.06)**2+((z-.18)/.09)**2)) # le bouton, une bosse
def verre(P):return tour(P,[(-.955,.262),(-.935,.262)])
B1=lambda a,b,r:(tuple(np.minimum(a,b)-r),tuple(np.maximum(a,b)+r))
P_=[('LampeMain',mainG,(-.52,-.46,-.62),(.42,.46,.72),.0118,3200),('LampeGriffe',griffeG,(-.45,-.45,-.60),(.45,.45,.50),.0075,520),('LampePoil',bras(*AG,.150,.30),*B1(*AG,.42),.0155,3400),
 ('CoupeMain',mainD,(-.75,-.56,-.80),(.52,.30,.68),.0118,3000),('CoupeGriffe',gr(CD+[PD],V(0,0,1)),(-.75,-.2,-.80),(.52,.36,.1),.0075,520),('CoupePoil',bras(*AD,.150,.30),*B1(*AD,.42),.0155,3400),
 ('LibreMain',mainL,(-.52,-.28,-.98),(.42,.24,.58),.0118,3000),('LibreGriffe',gr(CL+[PL],V(0,-1,0)),(-.52,-.32,-1.02),(.42,.1,-.3),.0075,520),('LibrePoil',bras(*AL,.145,.27),*B1(*AL,.40),.0155,3200),
 ('Lampe',lampe,(-.37,-.37,-1.04),(.37,.37,.80),.0105,3400),('LampeVerre',verre,(-.32,-.32,-1.0),(.32,.32,-.88),.012,220)]
A={}
for nom,f,lo,hi,pas,c in P_:v,t,n,ao=forme(f,lo,hi,pas,c);A[nom]=dict(nom=nom,v=v,t=t,n=n[t],ao=ao);print(nom,len(t))
# ---- l'image de la lampe
a=A['Lampe'];T=1024;best=None
for ang in(66,50,40):
    uv=deplier([a],.004,ang);F,BA,n2=etaler(uv,T)
    if best is None or n2<best[0]*.6:best=(n2,uv,F,BA)
    if n2<40:break
_,uv,F,BA=best;im=np.full((T,T,3),.05);k=F>=0;w=BA[k][:,:,None];p=(a['v'][a['t']][F[k]]*w).sum(1);o=(a['ao'][a['t']][F[k]]*w[...,0]).sum(1);z=p[:,2];r=np.hypot(p[:,0],p[:,1])
use=ss(.25,.75,.55*bruit(p*V(7,7,3),2)+.5*bruit(p*24,3)+.75*(1-ss(.35,.95,1-o*.0+0*o))*0+.55*ss(.80,1.0,o)-.18);use=np.maximum(use,ss(-.955,-.975,z));use=np.maximum(use,.8*np.exp(-((np.abs(z+.51)-.0)/.012)**2))
peint=C(.030,.034,.036)*(1+.35*bruit(p*30,4))[:,None];metal=C(.46,.45,.43)*(1+.25*bruit(p*V(60,60,9),5))[:,None];c=peint*(1-use)[:,None]+metal*use[:,None]
rouil=ss(.35,.75,bruit(p*9,6))*use;c=c*(1-.5*rouil)[:,None]+C(.23,.10,.035)*.5*rouil[:,None]
refl=(r<.262)&(z<-.70)&(z>-.965);c=np.where(refl[:,None],C(.80,.78,.70)*(.75+.25*ss(-.72,-.9,z))[:,None],c)
bout=np.exp(-((p[:,0]/.05)**2+((p[:,1]-.195)/.03)**2+((z+.30)/.08)**2))>.45;c=np.where(bout[:,None],C(.42,.055,.035)*(1+.3*bruit(p*30,8))[:,None],c)
sc=(z>.30)&(z<.44+.015*bruit(p*20,9))&(r<.24);c=np.where(sc[:,None],C(.60,.53,.36)*(1+.10*np.sin(z*260)+.12*bruit(p*14,10))[:,None],c)
im[k]=c*(.55+.45*ss(.1,.9,o))[:,None]
from scipy.ndimage import distance_transform_edt as edt;ii=edt(F<0,return_distances=False,return_indices=True);im=im[tuple(ii)];a['uv']=uv
for q in list(A.values()):
    if q['nom'].startswith('Libre'): # la gauche est le reflet de la droite
        d=dict(q,nom=q['nom'].replace('Libre','LibreG'),v=q['v']*V(-1,1,1),t=q['t'][:,::-1],n=(q['n']*V(-1,1,1))[:,::-1]);A[d['nom']]=d
bpy.ops.wm.read_factory_settings(use_empty=True)
def matiere(nom,c,i=None):
    m=bpy.data.materials.new(nom);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.6;b.inputs['Base Color'].default_value=(*c,1)
    if i is not None:h,w=i.shape[:2];g=bpy.data.images.new(nom,w,h);g.pixels.foreach_set(np.concatenate([np.clip(i,0,1)**(1/2.2) if 0 else np.clip(i,0,1),np.ones((h,w,1))],2).astype('f4').ravel());g.pack();n=m.node_tree.nodes.new('ShaderNodeTexImage');n.image=g;m.node_tree.links.new(n.outputs[0],b.inputs['Base Color'])
    return m
srgb=lambda x:np.where(x<.0031308,x*12.92,1.055*np.maximum(x,1e-6)**(1/2.4)-.055)
M={'Main':matiere('Patte',(.045,.038,.040)),'Griffe':matiere('Griffe',(.012,.010,.010)),'Poil':matiere('Poil',(.16,.155,.165)),'Lampe':matiere('mains_lampe',(1,1,1),srgb(im)),'Verre':matiere('Verre',(1,.93,.75))}
J=dict(pieces=[])
def poser(nom,v,t,n,u,m):
    e=bpy.data.meshes.new(nom);e.from_pydata(ble(v).tolist(),[],t.tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(u,'f4').ravel());e.polygons.foreach_set('use_smooth',[True]*len(t));e.normals_split_custom_set(ble(np.asarray(n).reshape(-1,3)).tolist());e.materials.append(m);o=bpy.data.objects.new(nom,e);bpy.context.scene.collection.objects.link(o);x,y=v.min(0),v.max(0);J['pieces'].append(dict(n=nom,t=(y-x).tolist(),c=((x+y)/2).tolist(),tri=len(t)))
for nom,q in A.items():
    cle='Lampe' if nom=='Lampe' else next(k for k in('Main','Griffe','Poil','Verre') if nom.endswith(k));poser(nom,q['v'],q['t'],q['n'],q.get('uv',np.zeros((len(q['t']),3,2))+.5),M[cle])
h=.02;q=np.array([(a_,b_,d) for a_ in(-h,h) for b_ in(-h,h) for d in(-h,h)]);t=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]);gn=nor(np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]));t=np.where(((gn*q[t].mean(1)).sum(1)>0)[:,None],t,t[:,::-1]);gn=nor(q[t].mean(1))
for nom,o in(('RepO',V(0,0,0)),('RepX',V(1,0,0)),('RepY',V(0,1,0)),('Zero',V(0,0,0))):poser(nom,q+o,t,np.repeat(gn[:,None],3,1),np.zeros((12,3,2))+.5,M['Griffe'])
J['pieces'].sort(key=lambda r:r['n']);json.dump(J,open(OUT+'/mains.json','w'));bpy.ops.export_scene.gltf(filepath=OUT+'/mains.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False);print('retournés',endroit.retourner(OUT+'/mains.glb'),'triangles',sum(r['tri'] for r in J['pieces']))
