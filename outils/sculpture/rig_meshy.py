# rig_meshy.py cerf|scp dossier_de_travail sortie : squelette aux noms R15 et poids de peau pour un modèle Meshy d'un seul bloc (dossier/meshy/<nom>.blend)
import bpy,sys,os,math,numpy as np,bmesh
from mathutils import Vector,Matrix
from scipy.sparse import coo_matrix,diags
n,D,OUT=sys.argv[1:4];CIBLE=int(os.environ.get('CIBLE','19000'))  # Roblox : 20 000 triangles au plus par MeshPart
R=lambda **k:k
OS=dict(cerf=[  # nom, parent, départ, arrivée, rayon (repère Blender : il regarde vers -Y, sa droite est -X)
 ('LowerTorso',None,(.02,.24,-.07),(.02,.25,.09),.15),('UpperTorso','LowerTorso',(.02,.25,.09),(.05,.20,.44),.18),('Neck','UpperTorso',(.055,.17,.46),(.075,.03,.57),.10),('Head','Neck',(.075,.03,.57),(.08,-.30,.43),.10),
 ('RightUpperArm','UpperTorso',(-.215,.20,.45),(-.295,.17,.11),.075),('RightLowerArm','RightUpperArm',(-.295,.17,.11),(-.35,.17,-.21),.05),('RightHand','RightLowerArm',(-.35,.17,-.21),(-.35,.17,-.35),.05),('Hache','RightHand',(-.35,.12,-.31),(-.47,-.27,-.57),.05),
 ('LeftUpperArm','UpperTorso',(.235,.24,.45),(.285,.28,.11),.075),('LeftLowerArm','LeftUpperArm',(.285,.28,.11),(.355,.18,-.21),.05),('LeftHand','LeftLowerArm',(.355,.18,-.21),(.36,.14,-.40),.05),
 ('RightUpperLeg','LowerTorso',(-.07,.19,-.10),(-.11,.09,-.41),.09),('RightLowerLeg','RightUpperLeg',(-.11,.09,-.41),(-.16,.16,-.80),.08),('RightFoot','RightLowerLeg',(-.16,.16,-.80),(-.17,-.04,-.91),.07),
 ('LeftUpperLeg','LowerTorso',(.10,.24,-.10),(.22,.20,-.41),.09),('LeftLowerLeg','LeftUpperLeg',(.22,.20,-.41),(.24,.27,-.80),.08),('LeftFoot','LeftLowerLeg',(.24,.27,-.80),(.35,.18,-.91),.07)],
 scp=[('LowerTorso',None,(-.05,.40,-.42),(-.05,.47,-.20),.15),('UpperTorso','LowerTorso',(-.05,.47,-.20),(-.02,.45,.22),.14),('Chest','UpperTorso',(-.02,.45,.22),(.02,.08,.55),.17),('Neck','Chest',(.02,.08,.56),(.05,-.12,.66),.08),('Head','Neck',(.05,-.12,.66),(.07,-.22,.90),.15),
 ('RightUpperArm','Chest',(-.27,.03,.52),(-.27,-.18,-.17),.06),('RightLowerArm','RightUpperArm',(-.27,-.20,-.17),(-.07,-.27,.44),.05),('RightHand','RightLowerArm',(-.07,-.27,.45),(-.09,-.24,.74),.05),
 ('LeftUpperArm','Chest',(.28,.03,.50),(.27,-.12,-.20),.06),('LeftLowerArm','LeftUpperArm',(.27,-.18,-.21),(.10,-.26,.44),.05),('LeftHand','LeftLowerArm',(.10,-.26,.45),(.20,-.24,.70),.05),
 ('RightUpperLeg','LowerTorso',(-.17,.36,-.40),(.00,-.28,.13),.11),('RightLowerLeg','RightUpperLeg',(.01,-.33,.16),(-.13,-.12,-.62),.06),('RightFoot','RightLowerLeg',(-.13,-.10,-.64),(-.13,-.50,-.90),.08),
 ('LeftUpperLeg','LowerTorso',(.10,.38,-.40),(.10,-.22,.02),.11),('LeftLowerLeg','LeftUpperLeg',(.10,-.27,.05),(.07,-.11,-.62),.06),('LeftFoot','LeftLowerLeg',(.08,-.09,-.64),(.12,-.50,-.90),.08)],
 bouffon=[('LowerTorso',None,(.15,.27,.20),(.14,.27,.40),.12),('UpperTorso','LowerTorso',(.14,.27,.40),(.10,.10,.66),.15),('Neck','UpperTorso',(.10,.03,.69),(.06,-.10,.74),.08),('Head','Neck',(.06,-.10,.74),(.00,-.20,.90),.12),
 ('RightUpperArm','UpperTorso',(-.03,.09,.60),(-.055,.08,.29),.075),('RightLowerArm','RightUpperArm',(-.055,.08,.29),(-.17,-.17,.30),.05),('RightHand','RightLowerArm',(-.17,-.18,.31),(-.23,-.27,.35),.05),('Marotte','RightHand',(-.215,-.235,.33),(-.27,-.28,.70),.03),
 ('LeftUpperArm','UpperTorso',(.27,-.03,.60),(.285,-.06,.26),.075),('LeftLowerArm','LeftUpperArm',(.285,-.06,.26),(.28,-.155,-.04),.05),('LeftHand','LeftLowerArm',(.28,-.155,-.04),(.255,-.20,-.30),.05),
 ('RightUpperLeg','LowerTorso',(.075,.22,.16),(.02,.09,-.20),.08),('RightLowerLeg','RightUpperLeg',(.02,.09,-.20),(.11,.23,-.70),.06),('RightFoot','RightLowerLeg',(.11,.24,-.72),(-.04,.10,-.91),.07),
 ('LeftUpperLeg','LowerTorso',(.20,.18,.16),(.19,-.03,-.20),.08),('LeftLowerLeg','LeftUpperLeg',(.19,-.03,-.20),(.265,.08,-.72),.06),('LeftFoot','LeftLowerLeg',(.265,.09,-.74),(.23,-.16,-.91),.07)])[n]
bpy.ops.wm.open_mainfile(filepath=D+'/meshy/%s.blend'%n);o=bpy.data.objects[n];C=bpy.context;C.view_layer.objects.active=o;o.select_set(True)
if n=='cerf':  # la tête et le cou d'abord, à part : le jumpscare les montre plein écran
    zone={v.index for v in o.data.vertices if v.co.z>.34 and v.co.z<.70 and v.co.y<.13 and abs(v.co.x-.075)<.20};vg=o.vertex_groups.new(name='visage');vg.add(list(zone),1.,'REPLACE');nz=sum(all(i in zone for i in p.vertices) for p in o.data.polygons)
    m=o.modifiers.new('z','DECIMATE');m.ratio=1-(nz-9000)/len(o.data.polygons);m.vertex_group='visage';bpy.ops.object.modifier_apply(modifier='z');print('visage',nz,len(o.data.polygons))
m=o.modifiers.new('d','DECIMATE');m.ratio=CIBLE/len(o.data.polygons)
if n=='cerf':m.vertex_group='visage';m.invert_vertex_group=True
if n=='bouffon':  # le visage garde ses détails : c'est lui qu'on voit en gros plan
    vg=o.vertex_groups.new(name='visage');vg.add([v.index for v in o.data.vertices if v.co.z>.66 and v.co.y<-.10 and -.10<v.co.x<.12],1.,'REPLACE');m.vertex_group='visage';m.invert_vertex_group=True;m.vertex_group_factor=20
bpy.ops.object.modifier_apply(modifier='d');bpy.ops.object.shade_smooth()
o.vertex_groups.clear()
a=bpy.data.armatures.new('Squelette');A=bpy.data.objects.new('Squelette',a);C.collection.objects.link(A);C.view_layer.objects.active=A;bpy.ops.object.mode_set(mode='EDIT')
for nom,p,d,f,r in OS:
    e=a.edit_bones.new(nom);e.head,e.tail=d,f
    if p:e.parent=a.edit_bones[p]
bpy.ops.object.mode_set(mode='OBJECT')
me=o.data;V=np.array([v.co for v in me.vertices]);N=[x[0] for x in OS];ix={k:i for i,k in enumerate(N)}
def dist(d,f):
    d,f=np.array(d),np.array(f);u=f-d;t=np.clip((V-d)@u/(u@u),0,1);return np.linalg.norm(V-d-t[:,None]*u,axis=1),(V-d)@u/(u@u)
Q=np.stack([dist(d,f)[0]/r for _,_,d,f,r in OS],1)
E=np.array([e.vertices[:] for e in me.edges]);nv=len(V)
if n=='cerf':
    x,y,z=V.T
    # d'abord ce qui est sûr : la hache, la tête et la ramure, les mains, les jambes chacune de leur côté
    dh,th=dist((-.29,.42,-.15),(-.47,-.28,-.57));hache=((dh<.034)&((th<.27)|(th>.47)))|((z<-.36)&(x<-.335)&(y<.05))|((x<-.35)&(z<-.45))|((y>.225)&(x<-.265)&(z<-.10)&(z>-.26))
    ram=(z>.60)&(y<.19)&((abs(x-.075)>.135)|(y<.10)|(z>.70));mus=(y<-.045)&(z>.30)
    Q[:,ix['Hache']]=np.where(hache,0,99);Q[hache]+=9;Q[hache,ix['Hache']]=0
    q=ram|mus;Q[q]+=9;Q[q,ix['Head']]=0
    q=z<-.795;Q[q]+=np.array([0 if 'Foot' in k else 9 for k in N])*~hache[q][:,None];q=(abs(x-.07)<.095)&(y<.10)&(y>-.045)&(z>.37)&(z<.60)&~ram;Q[q]+=5;Q[q,ix['Neck']]=0
    for c,s in(('Right',-1),('Left',1)):
        for k in('UpperLeg','LowerLeg','Foot'):Q[(x-.035)*s<-.02,ix[c+k]]+=9
        Q[(x-.03)*s<.16,ix[c+'LowerArm']]+=9;Q[(x-.03)*s<.16,ix[c+'Hand']]+=9;Q[z>.50,ix[c+'UpperArm']]+=.6
        au_=np.where(z>-.25,.21,np.where(z>-.36,.268,.284)) if s>0 else .23;Q[(z<.0)&((x-.03)*s<au_),ix[c+'Hand']]+=9;Q[(z<.0)&((x-.03)*s<au_),ix[c+'LowerArm']]+=9
        Q[(z<.02)&((x-.03)*s>au_)&(z>-.45)]+=np.array([0 if k in(c+'LowerArm',c+'Hand','Hache') else 9 for k in N])
elif n=='bouffon':
    x,y,z=V.T;dm,tm=dist((-.255,-.262,.60),(-.03,-.105,-.87));sc=((dm<.030)&(z<.52)&(z>-.90))|((z>.49)&(x<-.175)&(y<-.12)&(z<.78)&~((z>.74)&(x>-.19)))
    sc|=(np.linalg.norm(V-np.array((-.265,-.28,.68)),axis=1)<.118)&(x<-.168)
    main_=(z>.265)&(z<.385)&(x<-.13)&(y<-.12);Q[:,ix['Marotte']]=np.where(sc&~main_,0,99);q=sc&~main_;Q[q]+=9;Q[q,ix['Marotte']]=0;Q[main_]+=5;Q[main_,ix['RightHand']]=0
    dc,tc=dist((.05,-.17,.72),(.10,-.02,.68));tete_=(((y<-.13)&(z>.635)&(x<.14))|((z>.747)&(x<.13))|((x<-.066)&(y<-.07)&(z>.60)))&~sc&(x>-.20);cou_=(dc<.058)&(y>=-.13)&(y<-.03)&(z>.62)&(z<.747)  # la collerette reste au buste
    q=tete_|cou_;Q[q]+=9;Q[tete_,ix['Head']]=0;Q[cou_&~tete_,ix['Neck']]=0;q=~q&~sc;Q[q,ix['Head']]+=9;Q[q,ix['Neck']]+=9
    for c,s in(('Right',-1),('Left',1)):
        for k in('UpperLeg','LowerLeg','Foot'):Q[(x-np.where(z<-.55,.19,.12))*s<-.02,ix[c+k]]+=9
    for c in('Right','Left'):Q[z<-.225,ix[c+'UpperLeg']]+=9;Q[z>=-.225,ix[c+'LowerLeg']]+=9  # au-dessus de l'ourlet : une coupe nette
    q=z<-.745;Q[q]+=np.array([0 if 'Foot' in k or k=='Marotte' else 9 for k in N]);q=(z<.40)&(z>-.03)&(x>-.10)&~((x>.235)&(y<.02))&~((x<.0)&(z>.22));Q[q]+=np.array([9 if 'Arm' in k or 'Hand' in k else 0 for k in N])
else:
    im=bpy.data.images[0];px=np.array(im.pixels[:],'f4').reshape(im.size[1],im.size[0],-1)[...,:3].mean(2);uv=np.empty(len(me.loops)*2,'f4');me.uv_layers.active.data.foreach_get('uv',uv);uv=uv.reshape(-1,2);vi=np.empty(len(me.loops),'i4');me.loops.foreach_get('vertex_index',vi)
    lum=np.zeros(nv);np.maximum.at(lum,vi,px[(uv[:,1]*(im.size[1]-1)).astype(int).clip(0,im.size[1]-1),(uv[:,0]*(im.size[0]-1)).astype(int).clip(0,im.size[0]-1)]);x,y,z=V.T
    noir=(lum<.30)&(z>.42)&(y<-.10)&~((abs(x-.035)<.055)&(y<-.30))&~((z>.70)&(y<-.31)&(x>-.06)&(x<.17))
    for c,s in(('Right',-1),('Left',1)):
        h=noir&((x-.04)*s>0);Q[~h,ix[c+'Hand']]=99;Q[h]+=9;Q[h,ix[c+'Hand']]=0
        for k in('UpperArm','LowerArm'):Q[(x-.02)*s<.0,ix[c+k]]+=9;Q[(z>.47)&(y<-.12),ix[c+k]]+=9
    q=(z>.70)&~noir;Q[q]+=9;Q[q,ix['Head']]=0;q=(z>.48)&(y<-.2)&~noir;Q[q]+=9;Q[q,ix['Head']]=0
L=Q.argmin(1)
G0=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),shape=(nv,nv)).tocsr()+diags(np.full(nv,1.5))
for _ in range(12):L=np.asarray(G0@np.eye(len(N))[L]).argmax(1)  # chacun suit la majorité de ses voisins : plus d'îlots
from scipy.sparse.csgraph import connected_components
for _ in range(3):  # un îlot trop petit rejoint le morceau qui l'entoure
    k=L[E[:,0]]==L[E[:,1]];nc,lc=connected_components(coo_matrix((np.ones(k.sum()),(E[k,0],E[k,1])),shape=(nv,nv)),False);ta=np.bincount(lc)
    for c in np.where(ta<40)[0]:
        q=lc==c;v=np.r_[L[E[q[E[:,0]]&~q[E[:,1]],1]],L[E[q[E[:,1]]&~q[E[:,0]],0]]]
        if len(v):L[q]=np.bincount(v).argmax()
W=np.eye(len(N),dtype='f8')[L]
# entre deux os qui ne se touchent pas, la peau est coupée : sinon elle s'étire comme du chewing-gum
par={x[0]:x[1] for x in OS};vois=lambda i,j:i==j or par[N[i]]==N[j] or par[N[j]]==N[i] or (par[N[i]] and par[N[i]]==par[N[j]] and 'Hand' not in N[i]+N[j])
if n=='bouffon' or os.environ.get('DEBOUT'):  # le relever oblige à couper ses mains du visage : il se déchire. Par défaut il reste accroupi, entier
    b=bmesh.new();b.from_mesh(me);b.verts.ensure_lookup_table();ed=[e for e in b.edges if not vois(L[e.verts[0].index],L[e.verts[1].index])];F={f for e in ed for f in e.link_faces};cp=len(F);garde=None
    bmesh.ops.delete(b,geom=list(F),context='FACES_ONLY');
    vu=set()  # les éclats laissés par la coupe
    for v in list(b.verts):
        if v in vu:continue
        c=[v];vu.add(v);t=[v]
        while t:
            for e in t.pop().link_edges:
                if not e.link_faces:continue
                for u in e.verts:
                    if u not in vu:vu.add(u);c.append(u);t.append(u)
        if len(c)<250:
            for u in c:
                for q in list(u.link_faces):b.faces.remove(q)
    bo=[e for e in b.edges if e.is_boundary];r=bmesh.ops.holes_fill(b,edges=bo,sides=0);
    ly=b.loops.layers.uv.active
    for f in r['faces']:  # le bouchon prend la couleur du bord
        for l in f.loops:
            q=[k for k in l.vert.link_loops if k.face not in r['faces']]
            if q:l[ly].uv=q[0][ly].uv
    bmesh.ops.triangulate(b,faces=r['faces']);b.to_mesh(me);print('coupe',cp,'faces, bouchons',len(r['faces']));E=np.array([e.vertices[:] for e in me.edges])
E=E[[vois(L[i],L[j]) for i,j in E]] if n=='bouffon' or os.environ.get('DEBOUT') else E
G=coo_matrix((np.ones(len(E)*2),(np.r_[E[:,0],E[:,1]],np.r_[E[:,1],E[:,0]])),shape=(nv,nv)).tocsr();G=diags(1/np.maximum(np.asarray(G.sum(1)).ravel(),1))@G
rig=np.isin(L,[ix[k] for k in('Head','Hache','Marotte') if k in ix])&(np.asarray(G@W).max(1)>.99);W0=W.copy()
for _ in range(9 if n=='cerf' else 7):W=.4*W+.6*(G@W);W[rig]=.6*W0[rig]+.4*W[rig]
k=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,k,1);w[w<.02]=0;w/=w.sum(1)[:,None]  # quatre os au plus par point, comme Roblox
g=[o.vertex_groups.new(name=x) for x in N]
for i in range(nv):
    for j in range(4):
        if w[i,j]>0:g[k[i,j]].add([i],float(w[i,j]),'REPLACE')
o.parent=A;mod=o.modifiers.new('Squelette','ARMATURE');mod.object=A;o.name='Corps'
print(n,'triangles',len(me.polygons),'os',len(N),{N[i]:int((L==i).sum()) for i in range(len(N))})
T=Matrix.Rotation(math.pi,4,'Z')@Matrix.Scale(dict(cerf=4.95,scp=2.6,bouffon=4.6)[n],4)  # à la taille du jeu, en studs, tourné vers l'avant de Roblox
np.save(D+'/meshy/%s_L.npy'%n,L);bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=os.path.join(D,'meshy',n+'_rig.blend'))
bas=min(v.co.z for v in me.vertices);T=T@Matrix.Translation((0,0,-bas));o.parent=None;me.transform(T);a.transform(T);o.parent=A
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);A.select_set(True);C.view_layer.objects.active=A
bpy.ops.export_scene.fbx(filepath=os.path.join(OUT,n+'_rig.fbx'),use_selection=True,object_types={'ARMATURE','MESH'},add_leaf_bones=False,bake_anim=False,path_mode='COPY',embed_textures=True,mesh_smooth_type='FACE',apply_scale_options='FBX_SCALE_ALL')
bpy.ops.export_scene.gltf(filepath=os.path.join(OUT,n+'_rig.glb'),export_format='GLB',use_selection=True,export_animations=False,export_image_format='JPEG',export_jpeg_quality=92)
