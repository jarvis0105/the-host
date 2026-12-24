# atelier.py meuble … : modèle un meuble semi-réaliste, cuit sa matière dans une image et écrit modeles/meubles/detail/<meuble>.glb ; « lot » les réunit dans meubles.glb, le seul fichier envoyé sur Roblox. Il faut Python avec bpy, numpy.
# Unités : studs, l'avant regarde +Z dans Roblox. Mêmes boîtes que les meubles en cubes de Hub.luau : cachettes et chemin du bot ne changent pas.
import bpy,bmesh,sys,os,math,random
from mathutils import Vector,Matrix,noise
ICI=os.path.dirname(os.path.abspath(__file__));SORTIE=os.path.join(ICI,'..','..','modeles','meubles');COTE=1024;PETITS=('lampe','tableau','fenetre','commode','table_basse','rideau','poutre')
def lin(r,g,b):return tuple((v/255)**2.2 for v in(r,g,b))+(1,)
MAT={}
def matiere(nom,genre,c1,c2,rug=.6,metal=0,grain=1.):
    """genre : bois (veines le long de l'axe du morceau), tissu, cuir, metal, papier, pierre, abat"""
    if nom in MAT:return MAT[nom]
    m=MAT[nom]=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;N=t.nodes;L=t.links.new
    def n(k,**p):
        x=N.new(k)
        for a,v in p.items():setattr(x,a,v)
        return x
    def bruit(vec,ech,det=5,rou=.6,dis=0):
        x=n('ShaderNodeTexNoise');x.inputs['Scale'].default_value=ech;x.inputs['Detail'].default_value=det;x.inputs['Roughness'].default_value=rou;x.inputs['Distortion'].default_value=dis;L(vec,x.inputs['Vector']);return x.outputs[0]
    def carte(v,a,b,c=0,d=1):
        x=n('ShaderNodeMapRange');[x.inputs[k].__setattr__('default_value',w) for k,w in(('From Min',a),('From Max',b),('To Min',c),('To Max',d))];L(v,x.inputs['Value']);return x.outputs[0]
    def calc(op,a,b):
        x=n('ShaderNodeMath',operation=op)
        for k,v in enumerate((a,b)):
            if isinstance(v,(int,float)):x.inputs[k].default_value=v
            else:L(v,x.inputs[k])
        return x.outputs[0]
    def melange(f,a,b):
        x=n('ShaderNodeMix',data_type='RGBA')
        L(f,x.inputs[0]) if not isinstance(f,float) else setattr(x.inputs[0],'default_value',f)
        for k,v in((6,a),(7,b)):
            if isinstance(v,tuple):x.inputs[k].default_value=v
            else:L(v,x.inputs[k])
        return x.outputs[2]
    # « grain » : coordonnées propres à chaque morceau, posées par ajoute() : le fil du bois suit la longueur de la pièce
    co=n('ShaderNodeAttribute',attribute_name='grain').outputs['Vector'];alea=n('ShaderNodeAttribute',attribute_name='alea').outputs['Fac']
    def etire(x,y,z):
        q=n('ShaderNodeMapping');q.inputs['Scale'].default_value=(x,y,z);L(co,q.inputs['Vector']);return q.outputs[0]
    if genre=='bois':
        large=bruit(etire(.16,1.5,1.5),1.3,3,.5,.6);fin=bruit(etire(.5,14,14),1.6,6,.7);pore=bruit(etire(1.2,34,34),1.2,2,.5)
        an=n('ShaderNodeTexWave',wave_type='BANDS',bands_direction='Y');an.inputs['Scale'].default_value=.9;an.inputs['Distortion'].default_value=7;an.inputs['Detail'].default_value=3;an.inputs['Detail Scale'].default_value=.8;L(etire(.12,1,1),an.inputs['Vector'])
        f=calc('ADD',calc('ADD',calc('MULTIPLY',carte(large,.3,.7),.45),calc('MULTIPLY',an.outputs[1],.3)),calc('MULTIPLY',carte(fin,.3,.7),.3))
        f=calc('ADD',f,calc('MULTIPLY',calc('SUBTRACT',alea,.5),.35));coul=melange(carte(f,.1,1.),c1,c2);trait=carte(pore,.32,.44);coul=melange(trait,tuple(v*.35 for v in c1[:3])+(1,),coul)
        haut=calc('ADD',calc('MULTIPLY',fin,.5),calc('MULTIPLY',trait,.5));r=calc('ADD',rug-.1,calc('MULTIPLY',fin,.25));force=.16
    elif genre=='tissu':
        w=[]
        for d in'XY':
            x=n('ShaderNodeTexWave',wave_type='BANDS',bands_direction=d);x.inputs['Scale'].default_value=9;x.inputs['Distortion'].default_value=.6;L(co,x.inputs['Vector']);w.append(x.outputs[1])
        trame=calc('MULTIPLY',w[0],w[1]);tache=bruit(co,.9,4);coul=melange(carte(tache,.3,.7),c1,c2);coul=melange(carte(trame,0,1,.72,1.),tuple(v*.5 for v in c1[:3])+(1,),coul);haut=calc('ADD',trame,calc('MULTIPLY',bruit(co,3,4),1.2));r=carte(tache,0,1,rug,min(rug+.1,1));force=.3
    elif genre=='cuir':
        v=n('ShaderNodeTexVoronoi',feature='DISTANCE_TO_EDGE');v.inputs['Scale'].default_value=9;L(co,v.inputs['Vector']);cr=carte(v.outputs[0],0,.12);use=bruit(co,1.1,6,.65);coul=melange(carte(use,.35,.72),c1,c2);coul=melange(carte(cr,0,1,.7,1.),tuple(q*.5 for q in c1[:3])+(1,),coul);haut=calc('ADD',cr,calc('MULTIPLY',use,1.5));r=calc('SUBTRACT',rug,calc('MULTIPLY',use,.25));force=.22
    elif genre=='pierre':
        b=bruit(co,1.6,8,.7);g=bruit(co,9,4);coul=melange(carte(b,.32,.68),c1,c2);coul=melange(carte(g,.3,.6,.65,1.),tuple(q*.5 for q in c1[:3])+(1,),coul);haut=calc('ADD',b,calc('MULTIPLY',g,.4));r=carte(b,0,1,rug,1.);force=.6
    elif genre=='papier':
        ray=bruit(etire(1,30,1),1.5,2);coul=melange(carte(ray,.3,.7),c1,c2);haut=ray;r=carte(ray,0,1,rug,rug+.1);force=.15
    else: # métal, abat-jour
        b=bruit(co,2.2,6,.65);coul=melange(carte(b,.35,.7),c1,c2);haut=bruit(co,18,3);r=carte(b,.3,.7,rug-.1,rug+.18);force=.05
    p=N['Principled BSDF'];bp=n('ShaderNodeBump');bp.inputs['Strength'].default_value=force*grain;bp.inputs['Distance'].default_value=.05;L(haut,bp.inputs['Height']);L(bp.outputs[0],p.inputs['Normal']);p.inputs['Metallic'].default_value=metal
    # usure : les arêtes s'éclaircissent, les creux gardent la crasse
    ao=n('ShaderNodeAmbientOcclusion');ao.inputs['Distance'].default_value=.55;ao.samples=8;coul=melange(carte(ao.outputs[1],.25,.95),tuple(q*.28 for q in c1[:3])+(1,),coul)
    L(coul,p.inputs['Base Color']);L(r,p.inputs['Roughness']);e=n('ShaderNodeEmission');m['e']=e.name
    val=n('ShaderNodeCombineColor');L(r,val.inputs[1]);val.inputs[2].default_value=metal;val.inputs[0].default_value=1;m['c']=coul.node.name;m['v']=val.name
    return m
O=[]
def ajoute(me,mat,loc=(0,0,0),rot=(0,0,0),axe=None,lisse=True):
    o=bpy.data.objects.new('p',me);bpy.context.scene.collection.objects.link(o)
    dims=[max(v.co[k] for v in me.vertices)-min(v.co[k] for v in me.vertices) for k in range(3)];axe=dims.index(max(dims)) if axe is None else axe
    g=me.attributes.new('grain','FLOAT_VECTOR','POINT');d=Vector([random.uniform(0,40) for _ in range(3)]);q=[axe,(axe+1)%3,(axe+2)%3]
    for i,v in enumerate(me.vertices):g.data[i].vector=Vector((v.co[q[0]],v.co[q[1]],v.co[q[2]]))+d
    a=me.attributes.new('alea','FLOAT','POINT');x=random.random()
    for i in range(len(me.vertices)):a.data[i].value=x
    me.materials.clear();me.materials.append(mat)
    for f in me.polygons:f.use_smooth=lisse
    o.matrix_world=Matrix.Translation(loc)@Matrix.Rotation(math.radians(rot[2]),4,'Z')@Matrix.Rotation(math.radians(rot[1]),4,'Y')@Matrix.Rotation(math.radians(rot[0]),4,'X');O.append(o);return o
def bloc(l,p,h,mat,loc,rot=(0,0,0),arete=.05,seg=1,axe=None): # l largeur X, p profondeur Y, h hauteur ; loc : le milieu du dessous
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bmesh.ops.scale(bm,vec=(l,p,h),verts=bm.verts)
    a=min(arete,min(l,p,h)*.42)
    if a>0:bmesh.ops.bevel(bm,geom=bm.edges[:],offset=a,segments=seg,profile=.6,affect='EDGES')
    me=bpy.data.meshes.new('b');bm.to_mesh(me);bm.free();return ajoute(me,mat,Vector(loc)+Matrix.Rotation(math.radians(rot[2]),3,'Z')@Matrix.Rotation(math.radians(rot[1]),3,'Y')@Matrix.Rotation(math.radians(rot[0]),3,'X')@Vector((0,0,h/2)),rot,axe)
def tour(profil,mat,loc,seg=16,rot=(0,0,0)): # profil : [(rayon, hauteur)]
    bm=bmesh.new();R=[[bm.verts.new((r*math.cos(2*math.pi*k/seg),r*math.sin(2*math.pi*k/seg),z)) for k in range(seg)] for r,z in profil]
    for A,B in zip(R,R[1:]):
        for k in range(seg):bm.faces.new((A[k],A[(k+1)%seg],B[(k+1)%seg],B[k]))
    bm.faces.new(R[0][::-1]);bm.faces.new(R[-1]);me=bpy.data.meshes.new('t');bm.to_mesh(me);bm.free();return ajoute(me,mat,loc,rot,2)
def coussin(l,p,h,mat,loc,rot=(0,0,0),gonfle=.35,plis=.05,n=5,creux=None):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=2);bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=n,use_grid_fill=True);d=random.uniform(0,50)
    for v in bm.verts:
        x,y,z=v.co;f=lambda a:(1-abs(a)**4)
        c=Vector((x*l/2*(1-.05*(1-f(y)*f(z))),y*p/2*(1-.05*(1-f(x)*f(z))),z*h/2*(1-gonfle+gonfle*(f(x)*f(y))**.5)))
        q=noise.noise(Vector((x*1.6*l/3+d,y*1.6*p/3,z)))*plis+noise.noise(Vector((x*5+d,y*5,z*2)))*plis*.35
        if creux and z>0:q-=creux*math.exp(-(x*x*2.2+y*y*3))
        v.co=c+Vector((0,0,1 if z>0 else -1))*q*(1 if abs(z)>.5 else .3)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('c');bm.to_mesh(me);bm.free();return ajoute(me,mat,loc,rot,0)
def passepoil(l,p,mat,loc,rot=(0,0,0),r=.045): # la couture qui borde un coussin
    pts=[(math.copysign(abs(math.cos(a))**.22,math.cos(a))*l/2,math.copysign(abs(math.sin(a))**.22,math.sin(a))*p/2) for a in[2*math.pi*k/24 for k in range(24)]];bm=bmesh.new();R=[]
    for k,(x,y) in enumerate(pts):
        n=Vector((x/l,y/p,0)).normalized();R.append([bm.verts.new((x+n.x*r*math.cos(b),y+n.y*r*math.cos(b),r*math.sin(b))) for b in[2*math.pi*j/3 for j in range(3)]])
    for k in range(24):
        A,B=R[k],R[(k+1)%24]
        for j in range(3):bm.faces.new((A[j],B[j],B[(j+1)%3],A[(j+1)%3]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('q');bm.to_mesh(me);bm.free();return ajoute(me,mat,loc,rot,0)
def panneau(l,h,mat,loc,cadre=.22,ep=.12,rot=0): # panneau à cadre et plate-bande, vu de face (-Y)
    c,s=math.cos(math.radians(rot)),math.sin(math.radians(rot));P=lambda x,y,z:(loc[0]+x*c-y*s,loc[1]+x*s+y*c,loc[2]+z);R=(0,0,rot)
    for x in(-1,1):bloc(cadre,ep,h,mat,P(x*(l-cadre)/2,0,0),R,.035)
    for z in(0,h-cadre):bloc(l-2*cadre,ep,cadre,mat,P(0,0,z),R,.035)
    bloc(l-2*cadre-.1,ep*.6,h-2*cadre-.1,mat,P(0,ep*.12,cadre+.05),R,.09,1)
def pied(mat,loc,h,r=.17):tour([(r*.55,0),(r*.7,h*.08),(r*.5,h*.2),(r*.95,h*.5),(r*.7,h*.72),(r*1.1,h*.8),(r*1.1,h)],mat,loc,12)
def bouton(mat,loc,r=.13):tour([(r*.4,0),(r*.4,.08),(r,.15),(r*.85,.25),(r*.3,.29)],mat,loc,12,(90,0,0))
def palette():
    return dict(noyer=matiere('noyer','bois',lin(46,28,19),lin(112,70,42),.5),chene=matiere('chene','bois',lin(74,48,30),lin(146,100,62),.55),rouge=matiere('porte','bois',lin(66,20,18),lin(126,44,34),.45),
        velours=matiere('velours','tissu',lin(74,18,24),lin(116,34,38),.9),couture=matiere('couture','cuir',lin(40,14,14),lin(64,22,20),.7),lin=matiere('lin','tissu',lin(158,136,102),lin(192,172,136),.95),
        cuir=matiere('cuir','cuir',lin(66,36,24),lin(128,76,46),.5),laiton=matiere('laiton','metal',lin(120,84,38),lin(196,150,78),.36,1),fer=matiere('fer','metal',lin(30,30,32),lin(62,60,60),.5,1),
        papier=matiere('papier','papier',lin(176,158,120),lin(208,192,156),.9),abat=matiere('abat','tissu',lin(196,160,108),lin(226,194,142),.95,0,.5),pierre=matiere('pierre','pierre',lin(74,70,68),lin(136,128,120),.8),verre=matiere('emaille','metal',lin(30,58,66),lin(52,92,98),.2))
def livres(M,l,x0,y,z,h,graine): # chaque livre a son épaisseur, sa hauteur, son cuir ; deux ou trois penchent
    r=random.Random(graine);T=[(92,30,28),(52,64,52),(120,86,48),(42,48,66),(134,112,78),(70,40,30),(96,72,56)];x=x0
    while x<x0+l-.2:
        e=r.uniform(.17,.36);H=h*r.uniform(.72,.97);p=r.uniform(1.0,1.25);t=T[r.randrange(7)];m=matiere('livre%d_%d_%d'%t,'cuir',lin(*[v*.7 for v in t]),lin(*t),.65);pen=r.choice([0,0,0,0,9]) if x>x0+.6 else 0
        if x+e+(.3 if pen else 0)>x0+l:break
        bloc(e,p,H,m,(x+e/2+(.12 if pen else 0),y+(1.25-p)/2,z),(0,-pen,0),0);bloc(e*.7,p*.94,H*.93,M['papier'],(x+e/2+(.12 if pen else 0),y+(1.25-p)/2+.06,z+H*.045),(0,-pen,0),0,1)
        if r.random()<.45:
            for q in(.2,.78):bloc(e+.012,.03,.05,M['laiton'],(x+e/2+(.12 if pen else 0)-math.sin(math.radians(pen))*H*q,y+(1.25-p)/2-p/2,z+H*q),(0,-pen,0),0,1)
        x+=e+(.34 if pen else .012)
# ---- les meubles
def canape(M):
    for x in(-1,1):
        for y in(-1,1):pied(M['noyer'],(x*4.3,y*1.3,0),.55,.2)
    bloc(9.4,3.3,.35,M['noyer'],(0,0,.5),arete=.08);bloc(9.2,3.2,.75,M['velours'],(0,0,.8),arete=.16,seg=2)
    for k in(-1,0,1):
        coussin(2.72,2.75,.85,M['velours'],(k*2.72,-.25,1.9),creux=.13,plis=.07);passepoil(2.66,2.7,M['couture'],(k*2.72,-.25,2.12))
        coussin(2.72,1.95,.8,M['velours'],(k*2.72,.95,3.0),(74,0,0),plis=.09);passepoil(2.62,1.85,M['couture'],(k*2.72,.68,3.05),(74,0,0))
    bloc(9.0,.6,2.6,M['velours'],(0,1.4,1.2),(-7,0,0),.2,2);bloc(8.6,.3,.22,M['noyer'],(0,1.72,3.76),(-7,0,0),.08)
    for x in(-1,1):
        bloc(.85,3.3,1.7,M['velours'],(x*4.4,-.02,.9),arete=.2,seg=2);tour([(.3,-1.72),(.47,-1.64),(.5,-1.5),(.5,1.5),(.47,1.62),(.3,1.68)],M['velours'],(x*4.42,0,2.72),14,(90,0,0));tour([(.02,0),(.3,.02),(.36,.08),(.2,.14)],M['noyer'],(x*4.42,-1.68,2.72),14,(90,0,0))
        for k in range(7):tour([(.05,0),(.05,.03),(.02,.05)],M['laiton'],(x*4.4+(k-3)*.12,-1.67,1.05),6,(90,0,0))
    coussin(1.35,1.3,.5,M['lin'],(-3.3,.1,2.95),(62,0,24),plis=.08,n=4);coussin(1.25,1.2,.48,M['cuir'],(3.35,.15,2.9),(60,0,-20),plis=.07,n=4)
def fauteuil(M):
    for x in(-1,1):
        for y in(-1,1):pied(M['noyer'],(x*1.55,y*1.25,0),.6,.18)
    bloc(3.7,3.1,.9,M['cuir'],(0,0,.55),arete=.16,seg=2);coussin(2.5,2.6,.85,M['cuir'],(0,-.25,1.8),creux=.14,plis=.07);passepoil(2.44,2.54,M['couture'],(0,-.25,2.0))
    bloc(3.3,.7,3.5,M['cuir'],(0,1.15,1.3),(-9,0,0),.28,2);coussin(2.5,2.7,.6,M['cuir'],(0,.92,3.05),(80,0,0),plis=.05)
    for a in range(3):
        for b in range(3+a%2):tour([(.09,0),(.08,.04),(.02,.07)],M['couture'],((b-(2+a%2)/2)*.72,.46+a*.11,2.4+a*.62),8,(80,0,0))
    for x in(-1,1):
        bloc(.7,3.0,1.55,M['cuir'],(x*1.55,0,.8),arete=.2,seg=2);tour([(.26,-1.55),(.4,-1.46),(.42,-1.3),(.42,1.2),(.34,1.4)],M['cuir'],(x*1.58,0,2.45),14,(90,0,0));tour([(.02,0),(.24,.02),(.28,.07),(.14,.12)],M['noyer'],(x*1.58,-1.52,2.45),12,(90,0,0))
        bloc(.42,.8,1.5,M['cuir'],(x*1.5,.75,3.0),(-9,0,x*10),.18,2)
def bibliotheque(M):
    b=M['noyer'];bloc(5.9,2.05,.5,b,(0,0,0),arete=.07);bloc(5.4,.14,8.4,b,(0,.8,.5),arete=.02,seg=1)
    for x in(-1,1):
        bloc(.32,1.8,8.4,b,(x*2.62,0,.5),arete=.05);bloc(.42,.16,8.2,M['chene'],(x*2.62,-.93,.6),arete=.05)
        for q in(-.09,.09):bloc(.05,.05,7.6,b,(x*2.62+q,-1.02,.9),arete=.015,seg=1)
    for k in range(5):bloc(4.95,1.68,.18,b,(0,0,.5+k*2.04),arete=.03)
    for k in range(4):
        z=.68+k*2.04
        if k==1:
            livres(M,2.5,-2.4,-.05,z,1.7,31);tour([(.2,0),(.42,.12),(.52,.5),(.3,.86),(.2,1.0),(.27,1.1)],M['verre'],(1.0,-.1,z),16);bloc(1.0,.7,.22,M['cuir'],(1.95,-.2,z),(0,0,8),.04);bloc(.9,.62,.18,matiere('livrex','cuir',lin(36,46,38),lin(52,64,52),.65),(1.95,-.2,z+.22),(0,0,-12),.04)
        else:livres(M,4.75,-2.4,-.05,z,1.75,k*7+3)
    bloc(5.8,2.0,.22,b,(0,0,8.7),arete=.05);bloc(6.1,2.2,.2,M['chene'],(0,0,8.92),arete=.07);bloc(5.6,1.8,.16,b,(0,0,9.12),arete=.05)
def lampe(M):
    tour([(.85,0),(.86,.08),(.7,.16),(.3,.24),(.14,.4),(.1,.7),(.17,.8),(.1,.92),(.085,2.6),(.16,2.7),(.16,2.82),(.085,2.92),(.075,4.9),(.15,5.0),(.08,5.1),(.08,5.6)],M['laiton'],(0,0,0),18)
    a=tour([(1.18,5.0),(1.2,5.06),(.72,6.5),(.7,6.54)],M['abat'],(0,0,0),24);tour([(1.2,4.97),(1.23,5.0),(1.23,5.07),(1.19,5.1)],M['laiton'],(0,0,0),24);tour([(.71,6.5),(.74,6.52),(.74,6.58),(.7,6.6)],M['laiton'],(0,0,0),24)
def porte(M):
    r=M['rouge'];w,h=6.6,7.96
    for x in(-1,1):bloc(.95,.4,h,r,(x*(w-.95)/2,0,0),arete=.03)
    for z,e in((0,1.15),(3.5,.75),(h-.95,.95)):bloc(w-1.9,.4,e,r,(0,0,z),arete=.03,axe=0)
    for z,e in((1.12,2.41),(4.22,2.82)):bloc(.6,.4,e,r,(0,0,z),arete=.03)
    for f in(-1,1):
        for x in(-1,1):
            for z,e in((1.15,2.35),(4.25,2.76)):
                bloc(1.98,.1,e-.1,r,(x*1.32,f*.03,z+.05),arete=.02,seg=1)
                bloc(1.5,.12,e-.6,r,(x*1.32,f*.1,z+.3),arete=.06,seg=2)
        bloc(.5,.05,1.5,M['laiton'],(2.75,f*.21,3.0),arete=.05);tour([(.12,0),(.11,.2),(.26,.3),(.3,.44),(.2,.56),(.04,.6)],M['laiton'],(2.75,f*.22,4.0),16,(90 if f<0 else -90,0,0));bloc(.09,.03,.22,M['fer'],(2.75,f*.235,3.35),arete=.02,seg=1)
    for z in(1.2,6.4):bloc(.12,.46,.7,M['laiton'],(-w/2+.02,0,z),arete=.03)
def commode(M):
    b=M['noyer']
    for x in(-1,1):
        for y in(-1,1):pied(b,(x*1.55,y*.8,0),.5,.17)
    bloc(3.6,2.05,2.75,b,(0,0,.45),arete=.06);bloc(3.85,2.3,.12,M['chene'],(0,0,3.2),arete=.05);bloc(3.7,2.18,.12,b,(0,0,3.3),arete=.05)
    for k in range(3):
        z=.58+k*.88;bloc(3.25,.16,.78,M['chene'],(0,-1.03,z),arete=.05);bloc(2.75,.08,.44,b,(0,-1.1,z+.17),arete=.04)
        for x in(-1,1):bouton(M['laiton'],(x*.85,-1.13,z+.39),.11)
def table_basse(M):
    for x in(-1,1):
        for y in(-1,1):pied(M['noyer'],(x*2.05,y*1.0,0),1.4,.2)
    for k in range(5):bloc(5,.54,.24,M['chene'],(0,(k-2)*.555,1.4),arete=.035)
    for y in(-1,1):bloc(4.2,.14,.32,M['noyer'],(0,y*1.05,1.1),arete=.03)
    for x in(-1,1):bloc(.14,2.0,.32,M['noyer'],(x*2.05,0,1.1),arete=.03)
    bloc(4.0,1.9,.14,M['noyer'],(0,0,.4),arete=.03)
    bloc(1.1,.8,.2,M['cuir'],(-1.5,.2,1.64),(0,0,14),.04);bloc(1.0,.72,.16,matiere('livrex','cuir',lin(36,46,38),lin(52,64,52),.65),(-1.5,.2,1.84),(0,0,-8),.04);tour([(.3,0),(.34,.04),(.12,.1),(.1,.5),(.2,.56),(.2,.62)],M['laiton'],(1.2,-.1,1.64),14);tour([(.12,0),(.13,.55),(.05,.66)],M['papier'],(1.2,-.1,2.24),12)
def cheminee(M):
    p=M['pierre'];r=random.Random(4)
    for x in(-1,1):
        z=0
        while z<4.6:
            h=r.uniform(.5,.85);bloc(1.5+r.uniform(-.08,.08),2.0+r.uniform(-.08,.08),h-.03,p,(x*2.7,0,z),(0,0,r.uniform(-1.5,1.5)),.1,2);z+=h
    for k in range(7):bloc(1.02,1.95,1.0,p,((k-3)*1.0,0,4.7+(.12 if k==3 else 0)),(0,(k-3)*4,0),.09,2)
    bloc(7.4,2.6,.5,M['noyer'],(0,-.1,5.85),arete=.09);bloc(7.0,2.3,.18,M['noyer'],(0,-.1,5.68),arete=.05)
    z=6.35
    for q in range(6):
        w=5.6;x=-w/2+(q%2)*-.0
        while x<w/2-.3:
            l=min(r.uniform(1.0,1.9),w/2-x);bloc(l-.04,1.5+r.uniform(-.1,.1),.93,p,(x+l/2,.2,z),(0,0,r.uniform(-1.2,1.2)),.1,2);x+=l
        z+=.95
    bloc(7.2,3.6,.4,p,(0,-.6,0),arete=.1);bloc(4.2,.2,4.6,matiere('suie','pierre',lin(14,12,12),lin(34,28,26),.95),(0,.9,.3),arete=.02,seg=1)
    for k in range(4):tour([(.2,-1.3),(.24,-1.2),(.22,0),(.24,1.2),(.2,1.3)],matiere('buche','bois',lin(24,16,12),lin(74,48,32),.95),((k%2-.5)*.7,-.1+(k//2)*.1,.85+(k//2)*.42),9,(0,90,(k-1.5)*14))
    for x in(-1,1):tour([(.1,0),(.1,1.3),(.18,1.4),(.18,1.6),(.05,1.7)],M['fer'],(x*1.5,-.9,.4),10)
def tableau(M):
    d=M['laiton']
    for x in(-1,1):bloc(.38,.24,5.4,M['noyer'],(x*2.1,0,0),arete=.08);bloc(.1,.1,4.8,d,(x*1.88,-.12,.3),arete=.03)
    for z in(0,5.02):bloc(4.58,.24,.38,M['noyer'],(0,0,z),arete=.08);bloc(3.86,.1,.1,d,(0,-.12,z+(.32 if z==0 else -.04)),arete=.03)
def lambris(M): # un module de mur, 4,66 studs ; six font une pièce
    b=M['noyer'];w=4.667;bloc(w,.12,3.6,b,(0,.06,0),arete=0);bloc(w,.3,.55,b,(0,-.02,0),arete=.06,axe=0);bloc(w,.2,.12,b,(0,-.04,.55),arete=0,axe=0);bloc(w,.42,.16,M['chene'],(0,-.06,3.5),arete=.06,axe=0);bloc(w,.24,.2,b,(0,-.02,3.3),arete=0,axe=0)
    for x in(-1,1):
        for q in(-1,1):bloc(.2,.16,2.6,b,(x*w/4+q*.93,-.02,.7),arete=0)
        for z in(.7,3.1):bloc(2.06,.16,.2,b,(x*w/4,-.02,z),arete=0)
        bloc(1.5,.14,2.05,b,(x*w/4,.0,.97),arete=.1,seg=1)
def fenetre(M):
    b=M['noyer'];w=5.8
    for x in(-1,1):bloc(.5,.4,5.6,b,(x*2.65,0,0),arete=.07)
    for z in(0,5.1):bloc(4.8,.4,.5,b,(0,0,z),arete=.07)
    bloc(6.4,.95,.2,M['chene'],(0,-.25,-.12),arete=.06);bloc(6.2,.6,.3,b,(0,-.08,5.6),arete=.08)
    bloc(.2,.2,4.6,b,(0,0,.5),arete=.04);bloc(4.8,.2,.18,b,(0,0,2.7),arete=.04)
    for x in(-1,1):bloc(.12,.16,4.6,b,(x*1.2,0,.5),arete=.03)
def rideau(M):
    bm=bmesh.new();nu,nv=34,8;G=[]
    for i in range(nu+1):
        u=i/nu;R=[]
        for j in range(nv+1):
            v=j/nv;serre=1-.42*math.exp(-((v-.42)/.16)**2);x=(u-.0)*2.3*serre;y=math.sin(u*math.pi*11+math.sin(v*3)*.5)*(.17+.05*v)*(.75+.25*serre);R.append(bm.verts.new((x,y,7.2*(1-v))))
        G.append(R)
    for i in range(nu):
        for j in range(nv):bm.faces.new((G[i][j],G[i][j+1],G[i+1][j+1],G[i+1][j]))
    f=bmesh.ops.duplicate(bm,geom=bm.faces[:])['geom'];F=[q for q in f if isinstance(q,bmesh.types.BMFace)];[setattr(v,'co',v.co+Vector((0,.05,0))) for v in f if isinstance(v,bmesh.types.BMVert)];bmesh.ops.reverse_faces(bm,faces=F)
    me=bpy.data.meshes.new('r');bm.to_mesh(me);bm.free();o=ajoute(me,M['velours'],(0,0,0),axe=2);o['garde']=1;bloc(1.5,.55,.14,M['laiton'],(.72,.02,4.1),arete=.05)
def plaque(nom,l,h,sol=False): # une surface qui répète son image : son matériau vient de modeles/surfaces, rien à cuire
    bpy.ops.wm.read_factory_settings(use_empty=True);bm=bmesh.new()
    P=[(-l/2,-h/2,0),(l/2,-h/2,0),(l/2,h/2,0),(-l/2,h/2,0)] if sol else [(-l/2,0,0),(l/2,0,0),(l/2,0,h),(-l/2,0,h)];f=bm.faces.new([bm.verts.new(p) for p in P]);uv=bm.loops.layers.uv.new('UVMap');t=(l,h) if nom=='tapis' else (8,8) if sol else (11,11)
    for k,(a,b) in zip(f.loops,((0,0),(l/t[0],0),(l/t[0],h/t[1]),(0,h/t[1]))):k[uv].uv=(a,b)
    r=bmesh.ops.extrude_face_region(bm,geom=[f]);d=Vector((0,0,-.09 if nom=='tapis' else -.06) if sol else (0,.06,0));[setattr(v,'co',v.co+d) for v in r['geom'] if isinstance(v,bmesh.types.BMVert)];bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(nom,me);bpy.context.scene.collection.objects.link(o);m=bpy.data.materials.new('Surface_'+('tapis' if nom=='tapis' else 'parquet' if sol else 'enduit'));m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=1. if nom=='tapis' else .45 if sol else .92;q='tapis' if nom=='tapis' else 'parquet' if sol else 'enduit'
    def tx(f):x=t.nodes.new('ShaderNodeTexImage');x.image=bpy.data.images.load(os.path.join(ICI,'..','..','modeles','surfaces',f+'.jpg'));return x
    t.links.new(tx(q).outputs[0],b.inputs['Base Color'])
    if nom!='tapis':y=tx(q+'_nor');y.image.colorspace_settings.name='Non-Color';w=t.nodes.new('ShaderNodeNormalMap');t.links.new(y.outputs[0],w.inputs['Color']);t.links.new(w.outputs[0],b.inputs['Normal'])
    me.materials.append(m)
    bpy.ops.export_scene.gltf(filepath=os.path.join(SORTIE,'detail',nom+'.glb'),export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False);print('MEUBLE',nom)
PLAQUES=dict(tapis=(12,8,True),sol=(28,28,True),enduit=(9.333,9.4),linteau=(8.2,3.4))
def assembler(): # tout dans meubles.glb, avec les trois repères qui disent au jeu l'échelle et le sens ; meubles.json : tailles et places, pour les tests
    import json
    bpy.ops.wm.read_factory_settings(use_empty=True);P=[];tot=0
    for n in list(TOUS)+list(PLAQUES):
        bpy.ops.import_scene.gltf(filepath=os.path.join(SORTIE,'detail',n+'.glb'));L=list(bpy.context.selected_objects);o=[x for x in L if x.type=='MESH'][0];o.name=o.data.name=n
        for m in o.data.materials:
            q=bpy.data.materials.get('Surface_enduit') if m.name.startswith('Surface_enduit') else None
            if q and q is not m:o.data.materials[0]=q
        o.data.calc_loop_triangles();V=[v.co for v in o.data.vertices];a=[min(v[k] for v in V) for k in range(3)];z=[max(v[k] for v in V) for k in range(3)];tot+=len(o.data.loop_triangles)
        P.append(dict(n=n,t=[z[0]-a[0],z[2]-a[2],z[1]-a[1]],c=[(a[0]+z[0])/2,(a[2]+z[2])/2,-(a[1]+z[1])/2],tri=len(o.data.loop_triangles)))
    for n,c in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,0,1))):bpy.ops.mesh.primitive_cube_add(size=.04,location=c);o=bpy.context.object;bpy.ops.object.transform_apply(location=True);o.name=o.data.name=n;P.append(dict(n=n,t=[.04]*3,c=[c[0],c[2],-c[1]],tri=12))
    json.dump(dict(pieces=P),open(os.path.join(SORTIE,'meubles.json'),'w'));f=os.path.join(SORTIE,'meubles.glb');bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False)
    print('LOT',len(P),'morceaux',tot,'triangles','%.2f Mo'%(os.path.getsize(f)/1e6),{p['n']:p['tri'] for p in P})
def armoire(M): # une cachette : 5,1 de large, 9,7 de haut ; ses deux portes regardent l'avant
    b=M['noyer'];c=M['chene'];bloc(5.1,3.5,.55,b,(0,0,0),arete=.07);bloc(4.5,3.0,8.5,b,(0,0,.55),arete=.04);bloc(5.1,3.5,.35,b,(0,0,9.0),arete=.08);bloc(5.5,3.8,.28,c,(0,0,9.35),arete=.10);bloc(4.6,3.1,.2,b,(0,0,9.62),arete=.05)
    for x in(-1,1):
        bloc(.3,.22,8.2,c,(x*2.18,-1.56,.7),arete=.06);tour([(.02,0),(.16,.03),(.20,.12),(.16,.2),(.02,.24)],M['laiton'],(x*2.18,-1.66,9.17),12,(90,0,0))
        X=x*1.02
        for z,h in((.75,2.5),(3.45,5.35)):
            for q in(-1,1):bloc(.26,.2,h,b,(X+q*.80,-1.58,z),arete=.03)
            for w in(z,z+h-.28):bloc(1.36,.2,.28,b,(X,-1.58,w),arete=.03)
            bloc(1.28,.16,h-.62,c,(X,-1.55,z+.31),arete=.12)
        bloc(.09,.04,.62,M['laiton'],(x*.14,-1.70,4.6),arete=.02);tour([(.05,0),(.05,.05),(.11,.12),(.09,.2),(.02,.23)],M['laiton'],(x*.14,-1.70,4.85),12,(90,0,0))
        for z in(1.5,7.6):bloc(.1,.12,.5,M['laiton'],(x*1.98,-1.66,z),arete=.02)
    for x in(-1.5,0,1.5):bloc(.7,.2,.14,c,(x,-1.6,9.05),arete=.05)
def lit(M): # assez haut pour se glisser dessous
    b=M['noyer'];c=M['chene'];li=M['lin'];ro=M['velours']
    for x in(-1,1):
        tour([(.30,0),(.34,.1),(.24,.25),(.30,.8),(.30,5.0),(.20,5.15),(.32,5.4),(.24,5.7),(.06,5.86)],b,(x*3.0,4.6,0),14);tour([(.30,0),(.34,.1),(.24,.25),(.30,.8),(.30,2.7),(.20,2.82),(.30,3.02),(.05,3.2)],b,(x*3.0,-4.6,0),14);bloc(.22,8.8,.7,b,(x*2.95,0,1.3),arete=.05)
    bloc(5.6,.22,3.3,b,(0,4.6,1.4),arete=.04);bloc(5.8,.36,.36,c,(0,4.6,4.65),arete=.1);bloc(5.6,.22,1.3,b,(0,-4.6,1.3),arete=.04);bloc(5.8,.34,.26,c,(0,-4.6,2.55),arete=.08)
    for k in(-1,0,1):bloc(1.55,.16,2.5,c,(k*1.82,4.46,1.85),arete=.12);bloc(1.55,.16,.8,c,(k*1.82,-4.72,1.55),arete=.1)
    coussin(5.7,8.9,1.0,li,(0,0,2.25),gonfle=.12,plis=.05,n=6);coussin(6.35,6.2,1.35,ro,(0,-1.45,2.25),gonfle=.10,plis=.13,n=8);coussin(6.3,1.3,.42,li,(0,1.75,2.88),gonfle=.25,plis=.07,n=5)
    for x in(-1,1):coussin(2.5,1.6,.75,li,(x*1.42,3.45,3.05),(14,0,x*4),plis=.09,n=5)
    coussin(1.8,1.1,.5,M['cuir'],(.25,2.55,3.35),(28,0,6),plis=.06,n=4)
def foyer(M): # la cheminée ouverte des deux côtés, au milieu du grand séjour
    p=M['pierre'];r=random.Random(9)
    for k in range(4):
        for y in(-1,1):bloc(2.05,2.05,1.18,p,((k-1.5)*2.0,y*1.0,0),(0,0,r.uniform(-1.5,1.5)),.12)
    for x in(-1,1):
        z=1.15
        while z<5.9:
            h=min(r.uniform(.75,1.15),6.1-z);bloc(1.85+r.uniform(-.1,.12),3.4+r.uniform(-.12,.12),h-.03,p,(x*3.1,0,z),(0,0,r.uniform(-1.6,1.6)),.13);z+=h
    bloc(9.0,4.4,.42,M['noyer'],(0,0,6.18),arete=.09);bloc(8.6,4.0,.40,M['chene'],(0,0,5.85),arete=.07)
    z=6.6
    for q in range(6):
        x=-2.7
        while x<2.4:
            l=min(r.uniform(1.2,2.1),2.7-x);bloc(l-.04,3.0+r.uniform(-.12,.12),.90,p,(x+l/2,0,z),(0,0,r.uniform(-1,1)),.12);x+=l
        z+=.92
    bloc(4.2,2.5,.14,matiere('suie','pierre',lin(14,12,12),lin(34,28,26),.95),(0,0,1.14),arete=.02)
    for k in range(4):tour([(.20,-1.5),(.26,-1.4),(.23,0),(.26,1.4),(.2,1.5)],matiere('buche','bois',lin(24,16,12),lin(74,48,32),.95),(0,(k%2-.5)*.75,1.5+(k//2)*.42),9,(0,90,(k-1.5)*13))
    for x in(-1,1):
        for y in(-1,1):tour([(.1,0),(.1,1.1),(.18,1.2),(.18,1.4),(.05,1.5)],M['fer'],(x*1.7,y*1.0,1.2),10)
def poutre(M):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bmesh.ops.scale(bm,vec=(13,.9,.7),verts=bm.verts);bmesh.ops.subdivide_edges(bm,edges=[e for e in bm.edges if abs(e.verts[0].co.x-e.verts[1].co.x)>1],cuts=12);bmesh.ops.bevel(bm,geom=[e for e in bm.edges if abs(e.verts[0].co.x-e.verts[1].co.x)>.1 and len(e.link_faces)==2 and e.calc_face_angle(0)>1],offset=.07,segments=1,affect='EDGES')
    for v in bm.verts:v.co+=Vector((0,noise.noise(Vector((v.co.x*.7,v.co.y*3,2)))*.05,noise.noise(Vector((v.co.x*.7,v.co.z*3,7)))*.05))
    me=bpy.data.meshes.new('x');bm.to_mesh(me);bm.free();ajoute(me,M['noyer'],(0,0,0),axe=0)
TOUS=dict(armoire=armoire,lit=lit,foyer=foyer,poutre=poutre,lambris=lambris,fenetre=fenetre,rideau=rideau,canape=canape,fauteuil=fauteuil,bibliotheque=bibliotheque,lampe=lampe,porte=porte,commode=commode,table_basse=table_basse,cheminee=cheminee)
def cuire(nom):
    global O;O=[];MAT.clear();random.seed(nom);bpy.ops.wm.read_factory_settings(use_empty=True);S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=6;S.cycles.use_denoising=False
    TOUS[nom](palette());bpy.ops.object.select_all(action='DESELECT')
    for o in O:o.select_set(True)
    bpy.context.view_layer.objects.active=O[0];bpy.ops.object.join();o=bpy.context.object;o.name=nom;bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    if nom!='rideau':bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(60),island_margin=.002,area_weight=.2);bpy.ops.object.mode_set(mode='OBJECT')
    im={};COTE=512 if nom in PETITS else 1024
    w=o.modifiers.new('w','WEIGHTED_NORMAL');w.keep_sharp=False;bpy.ops.object.modifier_apply(modifier='w')
    for k in('tex','mr','nor'):
        i=im[k]=bpy.data.images.new(nom+'_'+k,COTE,COTE,alpha=False);i.colorspace_settings.name='sRGB' if k=='tex' else 'Non-Color'
        for s in o.material_slots:
            t=s.material.node_tree;N=t.nodes;x=N.get('cible') or N.new('ShaderNodeTexImage');x.name='cible';x.image=i;N.active=x;sor=N['Material Output'];e=N[s.material['e']]
            if k=='nor':t.links.new(N['Principled BSDF'].outputs[0],sor.inputs[0])
            else:
                src=N[s.material['c']];t.links.new(src.outputs[2] if k=='tex' else N[s.material['v']].outputs[0],e.inputs[0]);t.links.new(e.outputs[0],sor.inputs[0])
        S.render.bake.margin=6;S.render.bake.use_clear=True;bpy.ops.object.bake(type='NORMAL' if k=='nor' else 'EMIT')
    m=bpy.data.materials.new('Meuble_'+nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF']
    def tx(k):x=t.nodes.new('ShaderNodeTexImage');x.image=im[k];return x.outputs[0]
    t.links.new(tx('tex'),b.inputs['Base Color']);q=t.nodes.new('ShaderNodeNormalMap');t.links.new(tx('nor'),q.inputs['Color']);t.links.new(q.outputs[0],b.inputs['Normal']);s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(tx('mr'),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness']);t.links.new(s.outputs[2],b.inputs['Metallic'])
    o.data.materials.clear();o.data.materials.append(m)
    for a in('grain','alea'):o.data.attributes.remove(o.data.attributes[a])
    o.data.calc_loop_triangles();os.makedirs(os.path.join(SORTIE,'detail'),exist_ok=True);f=os.path.join(SORTIE,'detail',nom+'.glb');bpy.ops.export_scene.gltf(filepath=f,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False)
    print('MEUBLE',nom,'triangles',len(o.data.loop_triangles),'taille',[round(v,2) for v in o.dimensions],'%.2f Mo'%(os.path.getsize(f)/1e6))
if __name__=='__main__':
    for n in sys.argv[1:] or [*TOUS,*PLAQUES,'lot']:assembler() if n=='lot' else plaque(n,*PLAQUES[n]) if n in PLAQUES else cuire(n)
