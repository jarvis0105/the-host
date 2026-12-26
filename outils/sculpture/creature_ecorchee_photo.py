# creature_ecorchee_photo.py : python creature_ecorchee_photo.py <dossier> <vue> [finesse] : une image de la Créature écorchée dans une pose, d'un seul tenant (la peau n'a pas de couture).
import sys,os,time,numpy as np
import creature_ecorchee as C
from creature_ecorchee import V,ss,bruit,corde
from creature_ecorchee_peau import peindre
OUT,VUE=sys.argv[1],sys.argv[2];FIN=float(sys.argv[3]) if len(sys.argv)>3 else 1.
X,Y,Z=(1,0,0),(0,1,0),(0,0,1)
A={'brasD':[(Z,24)],'brasG':[(Z,-24)],'avantD':[(Z,6),(X,8)],'avantG':[(Z,-6),(X,8)],'cuisseD':[(Z,5)],'cuisseG':[(Z,-5)],'piedD':[(Z,-4)],'piedG':[(Z,4)]}
POSES=dict(
 a=dict(A,bouche=0.),acri=dict(A,bouche=1.),
 repos=dict(bouche=0.,tete=[(X,4)]),
 cri=dict(bouche=1.,tronc=[(X,-14)],tete=[(X,4),(Z,-5)],brasD=[(Z,20),(X,18)],brasG=[(Z,-26),(X,30)],avantD=[(X,52),(Z,-10)],avantG=[(X,64),(Z,12)],mainD=[(X,20)],mainG=[(X,14)],doigtsD=((.12,.62,.5),1.5),doigtsG=((.05,.7,.55),1.6),cuisseD=[(X,30),(Z,6)],cuisseG=[(X,-8),(Z,-5)],tibiaD=[(X,-34)],tibiaG=[(X,-22)],piedD=[(X,18)],piedG=[(X,40)]),
 mains=dict(bouche=.12,tronc=[(X,-8)],tete=[(X,-16)],brasD=[(X,78),(Z,34)],brasG=[(X,84),(Z,-34)],avantD=[(X,112),(Z,-40)],avantG=[(X,106),(Z,40)],mainD=[(X,-14)],mainG=[(X,-10)],doigtsD=((.2,.5,.4),1.2),doigtsG=((.2,.5,.4),1.2),cuisseD=[(Z,6)],cuisseG=[(Z,-6)]))
# vue : pose, zone (None = tout), angle, hauteur visée, distance, focale, largeur, hauteur, lumière
VUES=dict(a=('a',None,0,-.1,17,72,760,1000,'studio'),acote=('a',None,60,-.1,17,72,560,1000,'studio'),ados=('a',None,180,-.1,17,72,760,1000,'studio'),
 tete=('a','tete',22,3.25,5.2,105,760,860,'studio'),tetef=('a','tete',0,3.25,5.2,105,760,860,'studio'),profil=('a','tete',88,3.25,5.2,105,760,860,'studio'),
 tetecri=('acri','tete',0,3.0,5.6,112,760,900,'studio'),tetecri3=('acri','tete',38,3.0,5.6,112,760,900,'studio'),buste=('acri','buste',14,2.2,8,60,860,1000,'studio'),mainv=('a','main',70,-1.6,7,110,700,860,'studio'),
 cri=('cri',None,40,-.35,15,64,900,1150,'couloir'),criface=('cri','buste',8,2.1,8,62,900,1100,'couloir'),mains=('mains',None,24,-.1,17,72,760,1150,'couloir'))
nomp,zone,ang,hv,dist,foc,W,H,lum=VUES[VUE];pose=POSES[nomp];T=C.monter(pose);t0=time.time()
part=lambda P,pas,champ='corps':C.mailler(champ,pose,*P,pas)
bornes=[]
for n,b in C.BOITES.items():
    for s,c in((1,'D'),(-1,'G')):
        k=n if n in('tete','tronc') else n+c;q=np.array([[x,y,z] for x in(b[0][0],b[1][0]) for y in(b[0][1],b[1][1]) for z in(b[0][2],b[1][2])])*V(s,1,1);M=T[k];bornes.append(q@M[:3,:3].T+M[:3,3])
B=np.concatenate(bornes);LO,HI=B.min(0),B.max(0)
ct=T['tete'][:3,:3]@np.array([0,3.3,-.65])+T['tete'][:3,3]
if zone=='tete':LO,HI=np.maximum(LO,ct-[.75,1.25,.75]),np.minimum(HI,ct+[.75,.75,.75])
if zone=='buste':LO=np.maximum(LO,[-9,.35,-9])
if zone=='main':LO,HI=np.array([.2,-3.5,-1.6]),np.array([3.,.1,1.6])
pas=(.0042 if zone in('tete','main') else .0062 if zone=='buste' else .0078)/FIN
M=[('corps',*part((LO,HI),pas))]
if zone!='main':
    te=(ct-[.5,.85,.75],ct+[.5,.6,.5])
    for n,p in(('yeux',.004),('dents',.0032),('gencives',.0042)):
        if n in('dents','gencives') and pose['bouche']<.05:continue
        M.append((n,*part(te,p/min(FIN,1.3),n)))
if 'PANTALON' in os.environ and zone in(None,'buste'):M.append(('toile',*part((np.maximum(LO,[-1.3,-1.3,-1.3]),np.minimum(HI,[1.3,.9,1.3])),.0085/FIN,'toile')))
R={}
for n,v,t in M:c,r=peindre(n,v,t,pose,T);R[n]=(v,t,c,r)
np.savez(OUT+'/m_%s.npz'%VUE,**{n+'_'+k:a for n,L in R.items() for k,a in zip('vtcr',L)});print('formes',{n:len(L[1]) for n,L in R.items()},round(time.time()-t0),'s',flush=True)
# ---- photographier
import bpy,math
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;ble=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1);b3=lambda x,y,z:Vector((x,-z,y))
def mat(n):
    m=bpy.data.materials.new(n);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];a=t.nodes.new('ShaderNodeVertexColor');a.layer_name='Col';t.links.new(a.outputs[0],b.inputs['Base Color'])
    r=t.nodes.new('ShaderNodeAttribute');r.attribute_name='Ru';t.links.new(r.outputs['Fac'],b.inputs['Roughness'])
    if n in('corps','gencives'):
        b.inputs['Subsurface Weight'].default_value=.12;b.inputs['Subsurface Radius'].default_value=(.04,.022,.018);b.inputs['Subsurface Scale'].default_value=.6
        g=t.nodes.new('ShaderNodeTexNoise');g.inputs['Scale'].default_value=95;g.inputs['Detail'].default_value=3;u=t.nodes.new('ShaderNodeBump');u.inputs['Strength'].default_value=.16;u.inputs['Distance'].default_value=.01;co=t.nodes.new('ShaderNodeNewGeometry');t.links.new(co.outputs['Position'],g.inputs['Vector']);t.links.new(g.outputs[0],u.inputs['Height']);t.links.new(u.outputs[0],b.inputs['Normal'])
    if n in('yeux','dents','gencives'):b.inputs['Coat Weight'].default_value=.8;b.inputs['Coat Roughness'].default_value=.05
    return m
for n,(v,t,c,r) in R.items():
    me=bpy.data.meshes.new(n);me.vertices.add(len(v));me.vertices.foreach_set('co',ble(v).astype('f4').ravel());me.loops.add(t.size);me.loops.foreach_set('vertex_index',t.ravel());me.polygons.add(len(t));me.polygons.foreach_set('loop_start',np.arange(0,t.size,3,dtype='i4'));me.update(calc_edges=True);me.shade_smooth()
    a=me.color_attributes.new('Col','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.concatenate([c,np.ones((len(c),1))],1).astype('f4').ravel());a=me.attributes.new('Ru','FLOAT','POINT');a.data.foreach_set('value',r.astype('f4'));me.materials.append(mat(n));o=bpy.data.objects.new(n,me);S.collection.objects.link(o)
def lampe(p,cible,e,tai,col):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=tai;l.color=col;o=bpy.data.objects.new('l',l);o.location=b3(*p);o.rotation_euler=(b3(*cible)-o.location).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(o)
def boite_(lo,hi,col,ru=.6):
    x=[(a,b,c) for a in(lo[0],hi[0]) for b in(lo[1],hi[1]) for c in(lo[2],hi[2])];me=bpy.data.meshes.new('b');me.from_pydata([b3(*p) for p in x],[],[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]);m=bpy.data.materials.new('b');m.use_nodes=True;q=m.node_tree.nodes['Principled BSDF'];q.inputs['Base Color'].default_value=(*col,1);q.inputs['Roughness'].default_value=ru;me.materials.append(m);o=bpy.data.objects.new('b',me);S.collection.objects.link(o)
sol=float(R['corps'][0][:,1].min()) if zone is None else C.SOL
an=math.radians(ang);cam=np.array([math.sin(an)*dist,hv,-math.cos(an)*dist]);cx=ct if zone=='tete' else np.array([0,0,0]) if zone!='main' else np.array([1.75,0,-.2])
if zone=='tete':hv=ct[1]-.05-.12*(pose['bouche']>.5)
cible=np.array([cx[0],hv,cx[2]]);cam=cible+np.array([math.sin(an)*dist,.25 if zone else .9,-math.cos(an)*dist]);dr=np.array([math.cos(an),0,math.sin(an)])
k=dist/8;W0=bpy.data.worlds.new('w');S.world=W0;W0.use_nodes=True;fo=W0.node_tree.nodes['Background']
if lum=='studio':
    fo.inputs[0].default_value=(.20,.21,.23,1);fo.inputs[1].default_value=.55;boite_((-60,sol-.1,-60),(60,sol,60),(.10,.105,.115),.8)
    lampe(cible+(cam-cible)*.55-dr*3.4*k+V(0,3.6*k,0),cible,330*k*k,2.4*k,(1,.97,.93));lampe(cible+(cam-cible)*.5+dr*4*k+V(0,.6*k,0),cible,60*k*k,4*k,(.72,.82,1));lampe(cible-(cam-cible)*.5+dr*2.5*k+V(0,3*k,0),cible,330*k*k,2*k,(.85,.92,1))
else:
    fo.inputs[0].default_value=(.10,.13,.17,1);fo.inputs[1].default_value=.10;boite_((-60,sol-.1,-60),(60,sol,60),(.040,.044,.046),.5)
    av=(cible-cam)/np.linalg.norm(cible-cam);av[1]=0;d=dr # un couloir dans l'axe de l'appareil
    for s in(-1,1):
        for i in range(14):
            c=cible+d*s*4.6+av*(-10+i*3.2);me=[]
            q=[c+av*a+V(0,1,0)*(h-c[1]) for a in(-1.55,1.55) for h in(sol,8.2)];m_=bpy.data.meshes.new('mur');m_.from_pydata([b3(*p) for p in(q[0],q[1],q[3],q[2])],[],[(0,1,2,3)]);mt=bpy.data.materials.new('mur');mt.use_nodes=True;u=mt.node_tree.nodes['Principled BSDF'];u.inputs['Base Color'].default_value=(.065,.075,.075,1);u.inputs['Roughness'].default_value=.75;m_.materials.append(mt);S.collection.objects.link(bpy.data.objects.new('mur',m_))
    q=[cible+d*s*4.6+av*a+V(0,1,0)*(8.2-cible[1]) for s in(-1,1) for a in(-12,34)];m_=bpy.data.meshes.new('pl');m_.from_pydata([b3(*p) for p in(q[0],q[1],q[3],q[2])],[],[(0,1,2,3)]);m_.materials.append(mt);S.collection.objects.link(bpy.data.objects.new('pl',m_))
    for i,e in((-.10,1150),(1.35,260),(2.9,260)):p=cible+av*i*9;p[1]=8.0;lampe(p,p-V(0,1,0)+av*.05*(i>0)-av*.12*(i<0),e,1.9,(.90,.97,1))
    lampe(cam+dr*2.5+V(0,1.5,0),cible,230,1.6,(1,.93,.85));lampe(cible+av*6-dr*3+V(0,2,0),cible,420,1.5,(.75,.88,1))
ca=bpy.data.cameras.new('c');ca.lens=foc;ca.sensor_fit='HORIZONTAL';co=bpy.data.objects.new('c',ca);co.location=b3(*cam);co.rotation_euler=(b3(*cible)-co.location).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(co);S.camera=co
S.render.engine='CYCLES';S.cycles.samples=int(os.environ.get('RAYONS',40));S.cycles.use_denoising=True;S.cycles.max_bounces=5;S.render.resolution_x,S.render.resolution_y=W,H;S.render.resolution_percentage=int(os.environ.get('TAILLE',100));S.view_settings.view_transform='AgX';S.view_settings.look='AgX - Medium High Contrast';S.view_settings.exposure=.25;S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=93;S.render.filepath=OUT+'/%s.jpg'%VUE;bpy.ops.render.render(write_still=True);print('photo',VUE,round(time.time()-t0),'s')
