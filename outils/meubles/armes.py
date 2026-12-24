# armes.py nom… | lot : les armes du chasseur vendues en boutique, réunies dans modeles/monstres/armes.glb (« armes » dans Modeles3D). La poigne est à l'origine, l'arme monte vers +Z ici, +Y dans Roblox ; le tranchant regarde -Y.
import decor as Dc
from decor import *
A.SORTIE=S_=os.path.join(ICI,'..','..','modeles','armes')
def manche(M,h0,h1,r,mat):tour([(r*.8,0),(r*1.25,.05),(r*1.2,.16),(r,.24),(r*.92,h1-h0)],mat,(0,0,h0),12)
def bande(M,h0,n,r,mat): # le chatterton, spire par spire
    for k in range(n):tour([(r,0),(r*1.1,.03),(r*1.1,.1),(r,.13)],mat,(0,0,h0+k*.115),10,(4 if k%2 else -4,3,0))
def Poele(M):
    f=M['noir'];r=M['rouille'];tube([(0,0,-.55),(0,.02,.2),(0,0,.95)],[.085,.1,.12],f,10);tour([(.05,0),(.12,.03),(.12,.08),(.05,.11)],f,(0,.055,-.68),10,(90,0,0))
    c=(0,.1,1.78);tour([(.62,0),(.72,.02),(.86,.26),(.9,.27),(.88,.31),(.8,.29),(.67,.07),(.02,.06)],f,c,28,(90,0,0))
    for q in(-1,1):bloc(.14,.1,.16,f,(q*.05,0,.88),(0,q*20,0),.03)
    tour([(.5,0),(.52,.012),(.02,.02)],r,(.06,.035,1.72),18,(90,0,0));sphere(.09,M['fer'],(0,-.02,.98),(1,.5,1))
def Batte(M):
    b=M['chene'];tour([(.13,0),(.2,.05),(.19,.14),(.105,.22),(.11,.8),(.16,1.5),(.235,2.1),(.25,2.7),(.2,2.88),(.05,2.93)],b,(0,0,-.6),16);bande(M,-.42,8,.118,M['lin']);bande(M,1.32,3,.225,M['fer'])
    R=np.random.default_rng(4)
    for k in range(17):
        a=R.random()*6.28;z=.95+R.random()*1.15;d=Vector((math.cos(a),math.sin(a),R.normal(0,.22))).normalized();p=Vector((0,0,z));rr=.16+.08*min(1,(z-.6)/1)
        tube([p+d*rr*.6,p+d*(rr+.2),p+d*(rr+.29)+Vector((0,0,R.normal(0,.05)))],[.024,.022,.004],M['fer'],6);sphere(.045,M['rouille'],p+d*rr,(1,1,1),seg=6)
def Guitare(M):
    r=matiere('laque','cuir',lin(104,12,16),lin(158,24,28),.28,0,.3);n=M['noir'];b=M['noyer'];e=M['email']
    tube([(0,0,-.75),(0,0,1.15)],[.1,.12],b,10)
    for q,(l,h,z,x) in enumerate(((1.0,.72,1.0,0),(.74,.5,1.62,.05))):tour([(.02,0),(l*.62,.02),(l*.66,.07),(l*.66,.25),(l*.62,.3),(.02,.31)],r,(x,.15,z+h*.3),20,(90,0,0))
    for s in(-1,1):sphere(.26,r,(s*.42,0,1.98),(.7,.55,1.25),(0,s*28,0),10)
    bloc(.5,.05,.86,e,(.12,-.17,1.0),(0,0,0),.05);bloc(.4,.07,.1,n,(0,-.2,1.12),arete=.02);bloc(.4,.07,.1,n,(0,-.2,1.42),arete=.02);bloc(.44,.09,.09,M['fer'],(0,-.2,.86),arete=.02)
    for k in range(4):tube([(-.12+k*.08,-.26,.9),(-.12+k*.08,-.2,1.5),(-.09+k*.06,-.15,-.7)],.009,M['fer'],4)
    bloc(.34,.12,.5,b,(0,0,-1.18),(4,0,0),.05)
    for k in range(3):
        for s in(-1,1):tour([(.03,0),(.03,.1),(.06,.12),(.05,.17)],M['laiton'],(s*.17,0,-1.08+k*.15),8,(0,s*90,0))
    for k,(x,z) in enumerate(((.46,2.2),(-.5,1.95))):bloc(.18,.24,.3,M['chene'],(x,0,z),(0,20-k*50,10),.02)
def Panneau(M):
    g=M['gris'];tube([(0,0,-.8),(.01,0,.9),(-.02,.03,2.5)],[.085,.085,.085],g,10);sphere(.2,M['roc'],(0,0,-.88),(1.1,1,.8),(0,0,20),8);bande(M,-.35,7,.095,M['lin'])
    R_=matiere('stop','metal',lin(120,16,20),lin(178,28,32),.5,.2,.6);tour([(.02,0),(.74,.005),(.76,.02),(.76,.05),(.74,.06),(.02,.065)],M['email'],(0,-.08,1.95),8,(90,22.5,0));tour([(.02,0),(.66,.0),(.67,.02),(.02,.025)],R_,(0,-.145,1.95),8,(90,22.5,0))
    e=M['email'];y=-.18;z=1.8;t=.05
    def b_(x,zz,l,h,rot=0):bloc(l,.02,h,e,(x,y,zz),(0,rot,0),0)
    for k,x in enumerate((-.4,-.14,.13,.4)):
        if k==0:b_(x,z,.2,t);b_(x,z+.13,.2,t);b_(x,z+.26,.2,t);b_(x-.075,z+.13,t,.16);b_(x+.075,z,t,.16)
        if k==1:b_(x,z,t,.3);b_(x,z+.26,.2,t)
        if k==2:b_(x,z,.2,t);b_(x,z+.26,.2,t);b_(x-.075,z,t,.3);b_(x+.075,z,t,.3)
        if k==3:b_(x-.075,z,t,.3);b_(x,z+.26,.2,t);b_(x,z+.13,.2,t);b_(x+.075,z+.13,t,.16)
    for s in(-1,1):sphere(.05,M['rouille'],(0,-.18,1.95+s*.52),(1,.5,1),seg=6)
N=dict(Poele=512,Batte=512,Guitare=512,Panneau=512)
def faire(n):
    A.TOUS[n]=lambda M:globals()[n](plus(M));A.PETITS=(n,);A.cuire(n)
def lot_():
    bpy.ops.wm.read_factory_settings(use_empty=True);R=[];sys.path.append(os.path.join(ICI,'..','sculpture'));import endroit
    for n in N:
        av=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=os.path.join(S_,'detail',n+'.glb'));o=[o for o in bpy.data.objects if o not in av and o.type=='MESH'][0];o.name=o.data.name=n;o.data.materials[0].name='A_'+n
        P=np.array([o.matrix_world@v.co for v in o.data.vertices]);J=np.stack([P[:,0],P[:,2],-P[:,1]],1);a,b=J.min(0),J.max(0);R.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=sum(len(p.vertices)-2 for p in o.data.polygons)))
    for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
        bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);R.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    f=os.path.join(ICI,'..','..','modeles','monstres','armes');json.dump(dict(pieces=R),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=86,export_animations=False)
    print('retournés',endroit.retourner(f+'.glb'),'LOT',{r['n']:r['tri'] for r in R[:-3]},round(os.path.getsize(f+'.glb')/1e6,1),'Mo')
if __name__=='__main__':
    for n in sys.argv[1:]:lot_() if n=='lot' else faire(n)
