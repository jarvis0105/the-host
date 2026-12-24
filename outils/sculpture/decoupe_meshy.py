# decoupe_meshy.py cerf|bouffon dossier_travail dossier_greffe sortie (bouffon : cinq visages, du sourire au cri, sans rien déchirer ; dossier_greffe = ses images couleur, relief, rugosité)
# : le modèle à os devient les morceaux du jeu (mêmes noms que sort.py), debout et droit, avec la mâchoire et le palais sculptés par cerf.py (GREFFE=1, couleurs « meshy »)
import bpy,sys,os,math,json,pickle,numpy as np,bmesh
from mathutils import Vector,Matrix
from scipy.spatial import cKDTree
n,D,GR,OUT=sys.argv[1:5]
bpy.ops.wm.open_mainfile(filepath=D+'/meshy/%s_rig.blend'%n);A=bpy.data.objects['Squelette'];o=bpy.data.objects['Corps'];PB=A.pose.bones
OUTIL=dict(cerf='Hache',bouffon='Marotte')[n];BOUF=n=='bouffon'
def maj():bpy.context.view_layer.update()
def vise(nom,v):
    b=PB[nom];M=(b.tail-b.head).normalized().rotation_difference(Vector(v).normalized()).to_matrix().to_4x4();tourne_(b,M)
def tourne_(b,M):h=b.head.copy();b.matrix=Matrix.Translation(h)@M@Matrix.Translation(-h)@b.matrix;maj()
X=lambda a:Matrix.Rotation(math.radians(a),4,'X')
# au repos dans le jeu : droit, bras le long du corps, jambes verticales, la hache à l'horizontale devant lui
Y=lambda a:Matrix.Rotation(math.radians(a),4,'Y');L=np.load(D+'/meshy/%s_L.npy'%n);noms=[g.name for g in o.vertex_groups]
if BOUF:  # la marotte est une canne de neuf studs : raccourcie derrière la main, un peu allongée devant
    b=A.data.bones['Marotte'];h=np.array(b.head_local);u=np.array(b.tail_local)-h;u/=np.linalg.norm(u);vs=o.data.vertices;q=[i for i in range(len(vs)) if L[i]==noms.index('Marotte')]
    for i in q:
        p=np.array(vs[i].co);t=(p-h)@u;t2=t*.30 if t<0 else t+.20*min(t/.17,1);vs[i].co=Vector(p+u*(t2-t))
    tourne_(PB['UpperTorso'],Y(6)@X(-20));tourne_(PB['Neck'],Y(12)@X(4))
else:
    tourne_(PB['UpperTorso'],Y(-7)@X(-17));tourne_(PB['Neck'],Y(7)@X(9))
for c,s in(('Right',-1),('Left',1)):
    vise(c+'UpperArm',(.20*s,0,-1));vise(c+'LowerArm',(.07*s,-.06,-1));vise(c+'UpperLeg',(.09*s,0,-1));vise(c+'LowerLeg',(.03*s,.0,-1));
    if not BOUF:vise(c+'Foot',(.05*s,-1,-.42))
    else:b=PB[c+'Foot'];h=b.head.copy();b.matrix=Matrix.Translation(h)@A.data.bones[c+'Foot'].matrix_local.to_3x3().to_4x4();maj()
vise('LeftHand',(0,-.1,-1));b=PB[OUTIL];M=(b.tail-b.head).normalized().rotation_difference(Vector((0,-1,0))).to_matrix().to_4x4();tourne_(PB['RightHand'],M)
e=o.evaluated_get(bpy.context.evaluated_depsgraph_get());me=e.data;V=np.array([v.co for v in me.vertices]);N=np.array([v.normal for v in me.vertices]);me.calc_loop_triangles();T=np.array([t.loops[:] for t in me.loop_triangles]);LV=np.empty(len(me.loops),'i4');me.loops.foreach_get('vertex_index',LV);UV=np.empty(len(me.loops)*2,'f4');me.uv_layers.active.data.foreach_get('uv',UV);UV=UV.reshape(-1,2)
VERS={'Neck':'Head',OUTIL:'Arme'};P_=[VERS.get(k,k) for k in noms]
H=dict(cerf=7.83,bouffon=7.0)[n];ech=H/1.898;cx,cy=PB['LowerTorso'].head.x,PB['LowerTorso'].head.y-.01;corps=~np.isin(L,[noms.index(OUTIL)]);bas=V[corps,2].min()
jeu=lambda p:np.stack([-(p[...,0]-cx)*ech,(p[...,2]-bas)*ech-3.64,(p[...,1]-cy)*ech],-1)
G=jeu(V);Gn=np.stack([-N[:,0],N[:,2],N[:,1]],-1)
nom_=np.array([sorted(set(P_)).index(P_[l]) for l in L]);NP=sorted(set(P_));MT=PB['Head'].matrix@A.data.bones['Head'].matrix_local.inverted()
if BOUF:  # le repère du visage, penché : r vers sa gauche, u vers le front ; la mâchoire est ce qui est sous le sourire
    BR=np.array([v.co for v in o.data.vertices]);EY=np.array((.0035,0,.7635));rr=np.array((.806,0,.592));uu=np.array((-.592,0,.806));fr_=lambda p:((p-EY)@rr,(p-EY)@uu)
    r_,u_=fr_(BR);LH=lambda x:np.interp(x,(-.060,-.045,-.035,-.020,-.005,.010,.025,.040,.055,.065),(-.004,-.020,-.029,-.040,-.044,-.044,-.040,-.030,-.016,-.006))  # la lèvre du haut, relevée de face
TV=LV[T];tl=np.array([np.bincount(x,minlength=len(NP)).argmax() for x in nom_[TV]])
from mathutils.bvhtree import BVHTree as BV_
bvg=BV_.FromPolygons([Vector(p) for p in G],[list(map(int,x)) for x in TV]);cf=G[TV].mean(1);nf_=np.cross(G[TV[:,1]]-G[TV[:,0]],G[TV[:,2]]-G[TV[:,0]]);nf_/=np.linalg.norm(nf_,axis=1)[:,None]+1e-12
if (nf_*Gn[TV[:,0]]).sum()<0:nf_=-nf_
def ep(i):h=bvg.ray_cast(Vector(cf[i]-nf_[i]*.004),Vector(-nf_[i]),.11);return h[0] is None
epais=np.array([ep(i) for i in range(len(TV))])  # un tissu mince ne déborde pas : rentré, il ressortirait de l'autre côté
NOIR=None;VIDE=np.zeros(len(TV),bool)
if BOUF:  # les yeux et la gueule : un seul point de la texture, noir et mat. Rien ne s'y reflète
    from PIL import Image;im_=Image.open(GR+'/bouffon_couleur.png').convert('RGB');px=np.asarray(im_).astype('f4')/255;lu=px.mean(-1);uvi=lambda q:(np.clip(((1-q[...,1])*2048).astype(int),0,2047),np.clip((q[...,0]*2048).astype(int),0,2047));ld=lu[uvi(UV[T])].max(1)
    R3,U3=r_[TV],u_[TV];oeil=((abs(R3+.024)<.0165)|(abs(R3-.029)<.0165)).all(1)&(U3>-.013).all(1)&(U3<.018).all(1);bou=(R3>-.040).all(1)&(R3<.057).all(1)&(U3<LH(R3)+.004).all(1)&(U3>np.interp(R3,(-.040,-.033,-.020,0,.010,.025,.040,.055),(-.022,-.034,-.051,-.064,-.066,-.058,-.042,-.017))).all(1);prof=BR[TV][:,:,1].max(1)<-.12
    VIDE=prof&(tl==NP.index('Head'))&((oeil&(ld<.45))|(bou&((ld<.30)|(BR[TV][:,:,1].mean(1)>np.interp(abs(R3.mean(1)-.008),(0,.05),(-.231,-.203))))))
    from scipy.ndimage import uniform_filter;a,b=np.unravel_index(uniform_filter(lu,41).argmin(),lu.shape);a,b=np.clip(a,24,2023),np.clip(b,24,2023);NOIR=((b+.5)/2048,1-(a+.5)/2048)
    for q,c in(('couleur',(0,0,0)),('relief',(128,128,255)),('mr',(255,255,0))):
        i_=Image.open(GR+'/bouffon_%s.png'%q).convert('RGB');i_.paste(c,(int(b)-20,int(a)-20,int(b)+20,int(a)+20));i_.save(OUT+'/bouffon_%s.png'%q)
    print('VIDE',VIDE.sum())
BR=np.array([v.co for v in o.data.vertices]) if not BOUF else BR;RN=np.array([v.normal for v in o.data.vertices]);REPOS={}  # au repos, avant la pose : c'est là qu'on recopie la couleur de l'original
MO=[]  # (membre, V, N, uv par coin, F, matière)
for i,k in enumerate(NP):
    moi=tl==i;mv=np.unique(TV[moi]);bord=np.intersect1d(mv,np.unique(TV[~moi]));d=np.full(len(V),9.);kd=cKDTree(G[bord]) if len(bord) else None
    if kd:d=kd.query(G)[0]
    ext=(~moi)&(d[TV].max(1)<(.10 if k in('Arme','UpperTorso') else .20))  # le morceau déborde chez son voisin, un peu rentré : pas de trou quand l'articulation plie
    if k!='Head' and k!='Arme':ext&=tl!=NP.index('Arme') if 'Arme' in NP else True
    ext&=epais
    G2=G-Gn*np.minimum(.010+.20*d,.06)[:,None]*(d<9)[:,None]
    if not BOUF and k in('Head','UpperTorso'):  # au cou, le débord rentre franchement : sinon les deux peaux se mélangent quand la tête bouge
        pc=jeu(np.array(PB['Neck'].head));pres=np.linalg.norm(G-pc,axis=1)<1.0;G2=np.where(pres[:,None],G-Gn*np.minimum(.035+.6*d,.13)[:,None]*(d<9)[:,None],G2)
    f1=TV[moi];f2=TV[ext];u=np.unique(f2) if len(f2) else np.array([],int);re=np.full(len(V),-1);re[mv]=np.arange(len(mv));r2=np.full(len(V),-1);r2[bord]=re[bord];q=u[r2[u]<0];r2[q]=len(mv)+np.arange(len(q))
    Vk=np.concatenate([G[mv],G2[q]]);Nk=np.concatenate([Gn[mv],Gn[q]]);Fk=np.concatenate([re[f1],r2[f2]]) if len(f2) else re[f1];Uk=np.concatenate([UV[T[moi]],UV[T[ext]]]) if len(f2) else UV[T[moi]]
    # le bouchon au bout
    b=bmesh.new();vs=[b.verts.new(p) for p in Vk];b.verts.ensure_lookup_table();b.verts.index_update();uvv={};peau=[]
    for f,u3 in zip(Fk,Uk):
        for a,t in zip(f,u3):uvv.setdefault(int(a),t)
        try:peau.append(b.faces.new([vs[a] for a in f]))
        except ValueError:pass
    br=[x for x in b.edges if x.is_boundary];r=bmesh.ops.holes_fill(b,edges=br,sides=0)['faces'];r=bmesh.ops.triangulate(b,faces=r)['faces'];bmesh.ops.recalc_face_normals(b,faces=b.faces);b.normal_update();sens=sum((1 if f.normal.dot(Vector(Nk[f.verts[0].index]))>0 else -1) for f in peau);Fc=np.array([[v.index for v in f.verts][::1 if sens>0 else -1] for f in r],int).reshape(-1,3);b.free()  # tout retourner d'un coup est possible : on compare à la peau
    if BOUF and k in('UpperTorso','LeftUpperArm','RightUpperArm'):Fc=Fc[:0]  # sous la collerette, un bouchon ressortirait
    if k=='Head' and len(Fc):Fc=Fc[Vk[Fc].mean(1)[:,1]>jeu(np.array(PB['Neck'].head))[1]+.35]  # ni au bas du cou
    if not BOUF and k=='UpperTorso' and len(Fc):Fc=Fc[np.linalg.norm(Vk[Fc].mean(1)-jeu(np.array(PB['Neck'].head)),axis=1)>1.1]  # la tête qui tourne découvrait un bouchon sombre
    if len(Fc):  # ses propres points, pour qu'il ait ses propres normales
        W=Vk[Fc];nf=np.cross(W[:,1]-W[:,0],W[:,2]-W[:,0]);nf/=np.linalg.norm(nf,axis=1)[:,None]+1e-12;Uk=np.concatenate([Uk,np.array([[NOIR if NOIR and k=='Head' else uvv.get(int(a),(0,0)) for a in f] for f in Fc])]);Fk=np.concatenate([Fk,len(Vk)+np.arange(len(Fc)*3).reshape(-1,3)]);Vk=np.concatenate([Vk,W.reshape(-1,3)]);Nk=np.concatenate([Nk,np.repeat(nf,3,0)])
    if BOUF and k=='Head':  # du sourire au cri : le bas du visage descend, les joues se creusent, les orbites s'élargissent ; la peau s'étire, rien ne s'ouvre
        Uk[:moi.sum()][VIDE[moi]]=NOIR;mi=np.array(MT.inverted());src=np.concatenate([BR[mv],BR[q]]);ncap=len(Vk)-len(src)
        if ncap:pw=np.stack([-Vk[len(src):,0]/ech+cx,Vk[len(src):,2]/ech+cy,(Vk[len(src):,1]+3.64)/ech+bas],-1);src=np.concatenate([src,pw@mi[:3,:3].T+mi[:3,3]])
        ss=lambda t:(lambda t:t*t*(3-2*t))(np.clip(t,0,1));R0,U0=fr_(src);LR=np.interp(abs(R0-.008),(0,.030,.052,.07),(.013,.020,.044,.06));w=ss((LH(R0)-U0)/LR)*ss((-.128-src[:,1])/.05)*ss((.085-abs(R0-.008))/.035);mt=np.array(MT)
        for nom,g in(('Head',0.),('Quart',.25),('Mi',.5),('Trois',.75),('Cri',1.)):
            P=src-uu*(w*g*.082)[:,None]-rr*((R0-.008)*w*g*.26)[:,None]+np.array((0,1,0))*(w*g*.010)[:,None]
            for ox in(-.024,.029):d2=((R0-ox)/.017)**2+((U0-.003)/.017)**2;z=np.exp(-d2*.55)*g*(src[:,1]<-.12);P=P+rr*((R0-ox)*z*.34)[:,None]+uu*((U0-.003)*z*.50)[:,None]
            Vg=Vk+(jeu(P@mt[:3,:3].T+mt[:3,3])-jeu(src@mt[:3,:3].T+mt[:3,3]));Ng=Nk.copy()
            if g:
                fn=lambda A:np.cross(A[Fk[:,1]]-A[Fk[:,0]],A[Fk[:,2]]-A[Fk[:,0]])
                a0,a1=np.zeros_like(Vk),np.zeros_like(Vk)
                for c in range(3):np.add.at(a0,Fk[:,c],fn(Vk));np.add.at(a1,Fk[:,c],fn(Vg))
                un=lambda x:x/(np.linalg.norm(x,axis=1)[:,None]+1e-12);sg=np.sign((un(a0)*Nk).sum(1))[:,None];Ng=un(Nk+sg*un(a1)-sg*un(a0))
            MO.append((nom,Vg,Ng,Uk,Fk,0))
        continue
    REPOS[k]=(np.concatenate([BR[mv],BR[q]]),np.concatenate([RN[mv],RN[q]]),len(TV[moi])+len(f2));MO.append((k,Vk,Nk,Uk,Fk,0))
if BOUF:
    from mathutils.bvhtree import BVHTree
    t0=LV[T];bv=BVHTree.FromPolygons([Vector(p) for p in BR],[list(map(int,x)) for x in t0]);
    def devant(r,u,rec):
        p=EY+rr*r+uu*u;h=bv.ray_cast(Vector((p[0],-1,p[2])),Vector((0,1,0)));return np.array((p[0],(h[0].y if h[0] else -.23)+rec,p[2]))
else:
    # la greffe : mâchoire et palais
    sys.path[:0]=[GR];os.environ['GREFFE']='1';import importlib;os.chdir(GR);C=importlib.import_module('cerf');ECH=1.35
    def pose(p,brut,a):  # du repère de la mâchoire sculptée à la tête du modèle
        q=(np.asarray(p)-C.JC)@C.RJ*ECH/ech;a=math.radians(a);W=np.stack([-q[...,0],-(math.cos(a)*q[...,2])-math.sin(a)*q[...,1],-math.sin(a)*q[...,2]+math.cos(a)*q[...,1]],-1)
        return W+(np.array(brut) if brut else 0)
    HI=(.094,.0,.462);mt=np.array(MT)
    for d in pickle.load(open('cerf_m.pkl','rb')):
        a=25 if d['nom']=='Machoire' else 18.5;W=pose(d['V'],HI,a);W=W@mt[:3,:3].T+mt[:3,3];Vk=jeu(W);w=pose(d['N']+C.JC,None,a)@mt[:3,:3].T;Nk=np.stack([-w[:,0],w[:,2],w[:,1]],-1);Nk/=np.linalg.norm(Nk,axis=1)[:,None]+1e-9;MO.append((d['nom'],Vk,Nk,d['uv'][d['T']],d['L'][d['T']],1))

pt=lambda p:[float(x) for x in jeu(np.array(MT@Vector(p)))];os_=lambda b:[float(x) for x in jeu(np.array(PB[b].head))]
y1,y2=(pt(devant(-.0265,.0,-.002)),pt(devant(.0265,.0,-.002))) if BOUF else (pt((.0413,-.1715,.5690)),pt((.1505,-.1625,.5625)));yeux=[y1,y2] if y1[0]>0 else [y2,y1]
if yeux[0][0]<0:yeux=yeux[::-1]
J={**({} if BOUF else {'machoire':pt(HI)}),'taille':os_('UpperTorso'),'cou':os_('Neck')};J['taille'][0]=0.
for a,b in(('epaule','UpperArm'),('coude','LowerArm'),('poignet','Hand'),('hanche','UpperLeg'),('genou','LowerLeg'),('cheville','Foot')):J[a+'D'],J[a+'G']=os_('Right'+b),os_('Left'+b)
COUL=[0,0,0] if BOUF else [1,.07,.02];RAY_=.030 if BOUF else .034
if not BOUF:im=bpy.data.images[0];im.filepath_raw=OUT+'/%s_meshy_tex.png'%n;im.file_format='PNG';im.save()
if BOUF:bpy.ops.wm.read_factory_settings(use_empty=True)
else:  # la réduction étirait la texture d'origine aux coutures : de nouveaux dépliages, et la couleur recopiée depuis le modèle entier
    sys.path.append(os.path.dirname(os.path.abspath(__file__)));import recuire;MO=recuire.recuire(D+'/meshy/%s.blend'%n,n,MO,REPOS,OUT)
def mat(nom,tex,nor=None,mr=None):
    m=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.78;m.use_backface_culling=False
    def im(p,c):x=t.nodes.new('ShaderNodeTexImage');x.image=bpy.data.images.load(os.path.abspath(p));x.image.colorspace_settings.name='sRGB' if c else 'Non-Color';return x.outputs[0]
    t.links.new(im(tex,1),b.inputs['Base Color'])
    if nor:q=t.nodes.new('ShaderNodeNormalMap');t.links.new(im(nor,0),q.inputs['Color']);t.links.new(q.outputs[0],b.inputs['Normal'])
    if mr:s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(im(mr,0),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness']);t.links.new(s.outputs[2],b.inputs['Metallic'])
    return m
MA=[mat('Peau_bouffon',OUT+'/bouffon_couleur.png',OUT+'/bouffon_relief.png',OUT+'/bouffon_mr.png')] if BOUF else [mat('Peau',OUT+'/%s_corps.png'%n,OUT+'/%s_corps_r.png'%n),mat('Gueule',OUT+'/%s_gueule.png'%n,OUT+'/%s_gueule_r.png'%n,'cerf_mr.png'),mat('Visage',OUT+'/%s_tete.png'%n,OUT+'/%s_tete_r.png'%n)]
if not BOUF:  # la mâchoire greffée ressemblait à deux planches : une neuve, sur mesure
    import machoire_cerf;MO=[x for x in MO if x[0]!='Machoire']+[machoire_cerf.batir(OUT)];MA.append(mat('Machoire',OUT+'/cerf_machoire.png',OUT+'/cerf_machoire_r.png',OUT+'/cerf_machoire_m.png'))
for nom,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0)),('RepOeilD',yeux[0]),('RepOeilG',yeux[1])):
    v=np.array([[a*.02+p[0],b_*.02+p[1],c*.02+p[2]] for a in(-1,1) for b_ in(-1,1) for c in(-1,1)]);f=np.array([[0,1,3],[0,3,2],[4,7,5],[4,6,7],[0,5,1],[0,4,5],[2,3,7],[2,7,6],[0,2,6],[0,6,4],[1,5,7],[1,7,3]]);MO.append((nom,v,v,np.full((12,3,2),.001),f,0))
Rj=[];tot=0
for k,Vk,Nk,Uk,Fk,m in MO:
    x=bpy.data.meshes.new(k);x.from_pydata([(float(a),float(-c),float(b)) for a,b,c in Vk],[],Fk.tolist());x.uv_layers.new(name='UVMap').data.foreach_set('uv',Uk.astype('f4').ravel());x.materials.append(MA[m]);x.shade_smooth()
    if not k.startswith('Rep'):x.normals_split_custom_set([(float(a),float(-c),float(b)) for a,b,c in Nk[Fk].reshape(-1,3)])
    bpy.context.scene.collection.objects.link(bpy.data.objects.new(k,x));tot+=len(Fk);a,z=Vk.min(0),Vk.max(0);Rj.append(dict(n=k,t=[float(q) for q in z-a],c=[float(q) for q in(a+z)/2],tri=len(Fk)))
json.dump(dict(pieces=Rj,yeux=yeux,joints=J,coul=COUL,ray=RAY_),open(OUT+'/%s.json'%n,'w'));pickle.dump(dict(P=[],yeux=yeux,joints=J,coul=COUL,ray=RAY_),open(OUT+'/%s.pkl'%n,'wb'))
bpy.ops.wm.save_as_mainfile(filepath=OUT+'/%s.blend'%n);bpy.ops.export_scene.gltf(filepath=OUT+'/%s.glb'%n,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False)
sys.path.append(os.path.dirname(os.path.abspath(__file__)));import endroit;print('retournés',endroit.retourner(OUT+'/%s.glb'%n));print('DECOUPE',tot,{r['n']:r['tri'] for r in Rj if r['n'][:3]!='Rep'})
