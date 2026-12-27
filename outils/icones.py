# python3 outils/icones.py [noms…] : les images des menus (modeles/menus, fond transparent) et la pièce d'or du jeu (modeles/piece/piece.glb), tout depuis nos modèles.
# tete_cerf, tete_bouffon, tete_creature, corps_…, survivant, piece, pile1 à 3, coffre1 à 3, liste, rayons, modele (la pièce en 3D)
import sys,os,math,json
import bpy
from mathutils import Vector
from PIL import Image,ImageDraw,ImageFilter
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..');SORTIE=os.environ.get('SORTIE',R+'/modeles/menus/') # SORTIE=ecrans/ : pour les aperçus, comme les vignettes « peau: » et « arme: »
b=lambda p:Vector((p[0],-p[2],p[1]))
def neuf():
    bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene
    S.render.engine='CYCLES';S.cycles.samples=40;S.cycles.use_denoising=True;S.render.film_transparent=True;S.cycles.max_bounces=4
    S.view_settings.view_transform='Standard';S.render.image_settings.file_format='PNG';S.render.image_settings.color_mode='RGBA'
    w=bpy.data.worlds.new('w');S.world=w;w.use_nodes=True;return S
def monde(c,e):
    n=bpy.context.scene.world.node_tree.nodes['Background'];n.inputs[0].default_value=(*c,1);n.inputs[1].default_value=e
def mat(c,metal=0,rug=.5,lueur=0):
    m=bpy.data.materials.new('m');m.use_nodes=True;q=m.node_tree.nodes['Principled BSDF'];q.inputs['Base Color'].default_value=(*c,1);q.inputs['Metallic'].default_value=metal;q.inputs['Roughness'].default_value=rug
    if lueur:q.inputs['Emission Color'].default_value=(*c,1);q.inputs['Emission Strength'].default_value=lueur
    return m
def lampe(p,e,t,c,cible):
    a=bpy.data.lights.new('l','AREA');a.energy=e;a.size=t;a.color=c;o=bpy.data.objects.new('l',a);o.location=p;o.rotation_euler=(Vector(cible)-Vector(p)).to_track_quat('-Z','Y').to_euler();bpy.context.scene.collection.objects.link(o)
def camera(p,cible,focale,l,h):
    S=bpy.context.scene;c=bpy.data.cameras.new('c');c.lens=focale;c.clip_end=300;o=bpy.data.objects.new('c',c);o.location=p;o.rotation_euler=(Vector(cible)-Vector(p)).to_track_quat('-Z','Y').to_euler();S.collection.objects.link(o);S.camera=o;S.render.resolution_x,S.render.resolution_y=l,h
def rendre(nom,rogner=True,cote=512,fondu=0):
    S=bpy.context.scene;S.render.filepath='/tmp/_icone%d.png'%os.getpid();bpy.ops.render.render(write_still=True);i=Image.open('/tmp/_icone%d.png'%os.getpid()).convert('RGBA')
    if rogner:
        i=i.crop(i.getchannel('A').point(lambda v:255 if v>12 else 0).getbbox())
    i.thumbnail((cote,cote),Image.LANCZOS)
    if fondu: # le bas s'efface dans l'image
        a=i.getchannel('A');g=Image.new('L',i.size,255);d=ImageDraw.Draw(g);h=i.height
        for y in range(int(h*(1-fondu)),h):d.line([(0,y),(i.width,y)],int(255*(h-y)/(h*fondu)))
        from PIL import ImageChops;i.putalpha(ImageChops.multiply(a,g))
    i.save(SORTIE+nom+'.png',optimize=True);print(nom,i.size)
def perso(fichier,nom,corps=False):
    neuf();bpy.ops.import_scene.gltf(filepath=R+'/modeles/monstres/'+fichier+'.glb');O=[o for o in bpy.context.scene.objects if o.type=='MESH']
    CRI=dict(cerf=(),bouffon=(),creature=('Head','Quart','Mi','Trois'))[nom] if nom in('cerf','bouffon','creature') else ()
    for o in list(O):
        n=o.name.split('.')[0]
        if n.startswith('Rep') and not n.startswith('RepOeil') or nom=='bouffon' and n in('Quart','Mi','Trois','Cri') or nom=='creature' and n in('Head','Quart','Trois','Cri'):o.hide_render=True;O.remove(o)
        elif n.startswith('RepOeil'):
            o.hide_render=True
            if nom=='cerf': # une braise ronde à la place du repère
                p=sum((o.matrix_world@Vector(q) for q in o.bound_box),Vector())/8;bpy.ops.mesh.primitive_uv_sphere_add(radius=.05,location=p);bpy.context.object.data.materials.append(mat((1,.015,.01),0,.5,2.2))
    tete=next(o for o in O if o.name.split('.')[0] in(('Mi',) if nom=='creature' else('Head',)));c=[tete.matrix_world@Vector(q) for q in tete.bound_box];mil=sum(c,Vector())/8;ht=max(q.z for q in c)-min(q.z for q in c)
    bas=min((o.matrix_world@Vector(q)).z for o in O for q in o.bound_box);haut=max((o.matrix_world@Vector(q)).z for o in O for q in o.bound_box);print(nom,'tete',tuple(mil),ht,'corps',bas,haut,[o.name for o in O][:40])
    d={'cerf':1.15,'bouffon':1.0,'creature':1.5}.get(nom,1)
    froid,chaud=(.75,.85,1),(1,.72,.5)
    if corps:
        H=haut-bas;m=Vector((mil.x,mil.y,(bas+haut)/2+H*.12));camera(m+Vector((H*({'cerf':-.6}.get(nom,.4)),H*1.45,-H*.12)),m,46,900,1100)
    else:
        L=ht*d;m=mil+Vector((0,0,ht*({'cerf':.12}.get(nom,-.05))));camera(m+Vector((L*({'cerf':-.62}.get(nom,.7)),L*3.4,-L*.25)),m,{'cerf':66}.get(nom,74),900,900)
        H=ht*2
    k=(H/3)**2
    lampe(m+Vector((H*.9,H*1.3,H*.9)),190*k,H*.5,(1,.93,.84),m);lampe(m+Vector((-H*1.2,-H*.4,H*.9)),420*k,H*.5,(1,.25,.12) if nom!='creature' else froid,m);lampe(m+Vector((H*1.3,-H*.7,H*.5)),260*k,H*.4,froid,m);lampe(m+Vector((-H,H*1.2,-H*.4)),45*k,H*.6,chaud,m)
    monde((.35,.4,.5),.35)
    rendre(('corps_' if corps else 'tete_')+nom,cote=1000 if corps else 900,fondu=.12 if corps else .2)
OR,CREUX=(1.0,.60,.09),(.80,.36,.03)
def jeton(nom='j',seg=48,jeu=False): # la pièce debout, axe selon X : corps creusé, bord et trait en relief
    def solide(n,V,F,m,lisse=True):
        me=bpy.data.meshes.new(n);me.from_pydata(V,[],F);me.materials.append(m);o=bpy.data.objects.new(n,me);bpy.context.scene.collection.objects.link(o)
        import bmesh;x=bmesh.new();x.from_mesh(me);bmesh.ops.recalc_face_normals(x,faces=x.faces);x.to_mesh(me);x.free()
        return o
    e,E,r=.045,.085,.385
    V=[];F=[]
    P=[(-e,r),(-E,r+.02),(-E,.465),(-E*.62,.5),(E*.62,.5),(E,.465),(E,r+.02),(e,r)]
    for i in range(seg):
        a=2*math.pi*i/seg
        for x,q in P:V.append((x,q*math.cos(a),q*math.sin(a)))
    n=len(P)
    for i in range(seg):
        for j in range(n-1):F.append((i*n+j,i*n+j+1,(i+1)%seg*n+j+1,(i+1)%seg*n+j))
    bord=solide('Relief',V,F,mat(OR,.55,.32))
    V=[(x,(r+.01)*math.cos(2*math.pi*i/seg),(r+.01)*math.sin(2*math.pi*i/seg)) for x in(-e,e) for i in range(seg)];F=[tuple(range(seg)),tuple(range(seg,2*seg))]
    fond=solide('Corps',V,F,mat(CREUX,.5,.42))
    barres=[]
    for s in(-1,1): # le trait frappé au milieu, biseauté
        h,l,t=.215,.07,.02;V=[(s*(e-.005),-l,-h),(s*(e-.005),l,-h),(s*(e-.005),l,h),(s*(e-.005),-l,h),(s*(E-.002),-l+t,-h+t),(s*(E-.002),l-t,-h+t),(s*(E-.002),l-t,h-t),(s*(E-.002),-l+t,h-t)]
        barres.append(solide('b',V,[(0,1,2,3),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)],mat(OR,.55,.32)))
    bpy.ops.object.select_all(action='DESELECT')
    for o in barres+[bord]:o.select_set(True)
    bpy.context.view_layer.objects.active=bord;bpy.ops.object.join()
    if not jeu:
        for o in(bord,fond):
            for p in o.data.polygons:p.use_smooth=False
        q=bord.modifiers.new('b','BEVEL');q.width=.008;q.segments=2;q.limit_method='ANGLE'
    return bord,fond
def copie(paire,place,rot,ech=1):
    from mathutils import Euler,Matrix
    for o in paire:
        c=o.copy();bpy.context.scene.collection.objects.link(c);c.matrix_world=Matrix.Translation(place)@Euler(rot).to_matrix().to_4x4()@Matrix.Scale(ech,4)
def lumiere_or(m,H):
    lampe(m+Vector((-H*.7,-H*1.6,H*1.5)),60*H*H,H,(1,.96,.86),m);lampe(m+Vector((H*1.4,-H*.6,H*.4)),34*H*H,H*.6,(1,.8,.5),m);lampe(m+Vector((0,H,H*1.2)),40*H*H,H,(1,.9,.7),m);monde((1,.86,.6),.55)
def pieces(nom):
    neuf();p=jeton();q=math.pi/2
    if nom=='piece':
        copie(p,(0,0,0),(0,math.radians(-7),math.radians(76)));m=Vector((0,0,0));H=1;camera(m+Vector((0,-3,0)),m,75,600,600);cote=256
    else:
        import random;g=random.Random(3);n=int(nom[-1]);tas=[[3,2],[5,4],[8,6,5]][n-1]
        for k,h in enumerate(tas):
            x=[-.62,.62,.05][k];y=[.25,.3,.75][k]
            for i in range(h):copie(p,(x+g.uniform(-.045,.045),y+g.uniform(-.04,.04),.085+i*.172),(0,q,g.uniform(0,6)))
        copie(p,(0,-.35,.62+.06*n),(0,math.radians(-9),math.radians(78)),1.12+.1*n);m=Vector((0,0,.62));H=1.8;camera(m+Vector((0,-6,1.1)),m,60,800,700);cote=420
    for o in p:o.hide_render=True
    lumiere_or(m,H);rendre(nom,cote=cote)
def boite(t,c,m,arr=.03,rot=(0,0,0)):
    bpy.ops.mesh.primitive_cube_add(size=1,location=c,rotation=rot);o=bpy.context.object;o.scale=t;bpy.ops.object.transform_apply(location=False,rotation=False);q=o.modifiers.new('b','BEVEL');q.width=arr;q.segments=3;o.data.materials.append(m);return o
def coffre(k):
    neuf();T=[((.20,.215,.25),(.55,.57,.62)),((.62,.05,.04),(1.,.56,.12)),((.36,.09,.62),(.80,.80,.9))][k-1];peau,fer=mat(T[0],.1,.5),mat(T[1],.75,.32);noir=mat((.02,.02,.025),0,.6)
    boite((2,1.2,.86),(0,0,.43),peau,.05)
    import bmesh # le couvercle bombé
    n=14;V=[];r=.6
    for x in(-1,1):
        for i in range(n+1):
            a=math.pi*i/n;V.append((x,-math.cos(a)*r,.93+math.sin(a)*.42))
    F=[tuple(range(n+1)),tuple(range(n+1,2*n+2))]+[(i,i+1,n+2+i,n+1+i) for i in range(n)]+[(0,n+1,2*n+1,n)]
    me=bpy.data.meshes.new('c');me.from_pydata(V,[],F);me.materials.append(peau);o=bpy.data.objects.new('c',me);bpy.context.scene.collection.objects.link(o);x=bmesh.new();x.from_mesh(me);bmesh.ops.recalc_face_normals(x,faces=x.faces);x.to_mesh(me);x.free();q=o.modifiers.new('b','BEVEL');q.width=.04;q.segments=3;q.limit_method='ANGLE'
    boite((1.96,1.16,.05),(0,0,.895),noir,.01)
    for x in(-.8,.8): # les ferrures suivent le bombé
        boite((.2,1.27,.9),(x,0,.43),fer,.03)
        V=[(x+dx,-math.cos(math.pi*i/n)*(r+.035),.93+math.sin(math.pi*i/n)*.455) for dx in(-.1,.1) for i in range(n+1)];me=bpy.data.meshes.new('f');me.from_pydata(V,[],[(i,i+1,n+2+i,n+1+i) for i in range(n)]);me.materials.append(fer);o=bpy.data.objects.new('f',me);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('s','SOLIDIFY');q.thickness=.05
        for z in(.12,.74):
            bpy.ops.mesh.primitive_uv_sphere_add(radius=.045,location=(x,-.645,z));bpy.context.object.data.materials.append(fer)
    boite((.42,.12,.46),(0,-.62,.82),fer,.04);boite((.08,.06,.2),(0,-.68,.8),noir,.02)
    boite((1.05,.03,.3),(0,-.605,.3),mat(tuple(min(1,v*1.7+.05) for v in T[0]),.1,.45),.01)
    m=Vector((0,0,.62));camera(m+Vector((-2.0,-5.4,1.9)),m,62,800,700)
    lampe(m+Vector((-2,-3.4,3.4)),420,2,(1,.97,.92),m);lampe(m+Vector((3,-1.4,1)),200,1.4,(.8,.88,1),m);lampe(m+Vector((0,3,3)),260,2,(1,1,1),m);monde((.7,.75,.9),.6);rendre('coffre%d'%k,cote=460)
def liste():
    neuf();bois,papier,fer,vert,gris=mat((.42,.20,.08),0,.6),mat((.93,.92,.88),0,.8),mat((.6,.62,.66),.8,.3),mat((.05,.62,.25),0,.5),mat((.62,.63,.66),0,.8)
    boite((1.5,.1,2),(0,0,0),bois,.05);boite((1.28,.03,1.7),(0,-.065,-.08),papier,.01);boite((.62,.12,.2),(0,-.09,.93),fer,.04);boite((.3,.1,.16),(0,-.08,1.06),fer,.05)
    for k in range(3):
        z=.45-k*.5
        boite((.62,.02,.07),(.24,-.09,z+.07),gris,.01);boite((.44,.02,.06),(.15,-.09,z-.09),gris,.01)
        boite((.09,.04,.2),(-.44,-.1,z-.02),vert,.01,(0,math.radians(-42),0));boite((.09,.04,.36),(-.30,-.1,z+.05),vert,.01,(0,math.radians(36),0))
    m=Vector((0,0,.05));camera(m+Vector((-2.2,-6,1.)),m,68,700,800);lampe(m+Vector((-2,-3.4,3.4)),420,2,(1,.97,.92),m);lampe(m+Vector((3,-2,1)),160,1.4,(.8,.88,1),m);monde((.8,.82,.9),.6);rendre('liste',cote=300)
def rayons(): # un soleil blanc : sa couleur vient du jeu (ImageColor3)
    n=1024;i=Image.new('L',(n*2,n*2),0);d=ImageDraw.Draw(i)
    for k in range(18):
        a=2*math.pi*(k+.25)/18;h=math.pi/18*.92;d.polygon([(n,n)]+[(n+math.cos(a+s)*n*1.6,n+math.sin(a+s)*n*1.6) for s in(-h/1,h/1)] if False else [(n,n),(n+math.cos(a-h/2*1.02)*n*1.6,n+math.sin(a-h/2*1.02)*n*1.6),(n+math.cos(a+h/2*1.02)*n*1.6,n+math.sin(a+h/2*1.02)*n*1.6)],fill=255)
    i=i.resize((512,512),Image.LANCZOS).filter(ImageFilter.GaussianBlur(1));p=i.load()
    for y in range(512):
        for x in range(512):q=math.hypot(x-255.5,y-255.5)/256;p[x,y]=int(p[x,y]*max(0,1-q)**.7)
    o=Image.new('RGBA',(512,512),(255,255,255,0));o.putalpha(i);o.save(SORTIE+'rayons.png',optimize=True)
def modele(): # la pièce du jeu : deux morceaux et trois repères, comme les autres lots
    neuf();p=jeton(seg=24,jeu=True)
    for n,c in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,0,1))):
        bpy.ops.mesh.primitive_cube_add(size=.02,location=c);bpy.context.object.name=n;bpy.context.object.data.name=n
    for o,n in zip(p,('PieceRelief','PieceCorps')):o.name=n;o.data.name=n
    T={o.name:sum(len(f.vertices)-2 for f in o.data.polygons) for o in bpy.context.scene.objects if o.type=='MESH'};print(T)
    f=R+'/modeles/piece/piece.glb';bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',export_yup=True)
    q=[]
    for o in bpy.context.scene.objects:
        c=[o.matrix_world@Vector(v) for v in o.bound_box];a=[min(v[i] for v in c) for i in range(3)];z=[max(v[i] for v in c) for i in range(3)]
        x=lambda v:[v[0],v[2],-v[1]];q.append(dict(n=o.name,t=[round(z[0]-a[0],4),round(z[2]-a[2],4),round(z[1]-a[1],4)],c=[round(v,4) for v in x([(s+t)/2 for s,t in zip(a,z)])]))
    json.dump(dict(pieces=q),open(R+'/modeles/piece/piece.json','w'))
def arme(nom,sortie):
    neuf();bpy.ops.import_scene.gltf(filepath=R+'/modeles/monstres/armes.glb');o=None
    for q in bpy.context.scene.objects:
        if q.type=='MESH':
            if q.name.split('.')[0]==nom:o=q
            else:q.hide_render=True
    c=[o.matrix_world@Vector(q) for q in o.bound_box];m=sum(c,Vector())/8;H=max((q-m).length for q in c);camera(m+Vector((H*1.6,H*4.4,H*.9)),m,62,700,700)
    k=(H/3)**2;lampe(m+Vector((H*2,H*3,H*2.4)),900*k,H,(1,.95,.88),m);lampe(m+Vector((-H*3,H,H*1.5)),700*k,H,(.7,.82,1),m);monde((.6,.65,.8),.7);rendre(sortie,cote=460)
def faire(n):
    if n[:5]=='peau:':q=n.split(':');perso(q[1],q[2]);os.replace(SORTIE+'tete_'+q[2]+'.png',SORTIE+'art_'+q[3]+'.png')
    elif n[:5]=='arme:':q=n.split(':');arme(q[1],'art_'+q[2])
    elif n[:5]=='tete_':perso(n[5:],n[5:])
    elif n[:6]=='corps_':perso(n[6:],n[6:],True)
    elif n[:4]=='pile' or n=='piece':pieces(n)
    elif n[:6]=='coffre':coffre(int(n[-1]))
    else:dict(liste=liste,rayons=rayons,modele=modele)[n]()
for n in sys.argv[1:] or 'tete_cerf tete_bouffon tete_creature corps_cerf corps_bouffon corps_creature piece pile1 pile2 pile3 coffre1 coffre2 coffre3 liste rayons modele'.split():faire(n)
