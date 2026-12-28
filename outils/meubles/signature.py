# signature.py objet … | lot : ce qui donne sa fonction à chaque grande salle (bancs de la nef, comptoir de la réception et de l'hôtel, postes des bureaux, lampes et livres de la bibliothèque, autel). Lot modeles/signature/signature.glb (Signature3D dans Config.luau).
# Studs, le pied à l'origine, l'avant regarde -Y ici et +Z dans Roblox.
import atelier as A,decor as D_
from decor import *
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','signature');os.makedirs(SORTIE+'/detail',exist_ok=True)
def mats_(M):
    m=matiere;return dict(M,chene_=m('chene_','bois',lin(40,22,13),lin(98,60,34),.42),fonce=m('fonce','bois',lin(24,14,10),lin(58,34,22),.45),laiton_=m('laiton_','metal',lin(92,66,26),lin(172,130,62),.35,.95),verre=m('verre','cuir',lin(10,52,34),lin(26,96,64),.2,0,.1),plastique=m('plastique','cuir',lin(120,114,96),lin(160,152,130),.6,0,.2),
        nylon=m('nylon','tissu',lin(34,38,46),lin(62,66,76),.95),acier=m('acier','metal',lin(60,60,62),lin(120,120,122),.4,.9),ecran=m('ecran','cuir',lin(8,12,12),lin(16,24,22),.15,0,.1),feuille=m('feuille','cuir',lin(58,52,24),lin(104,92,44),.8),pot=m('pot','cuir',lin(150,142,122),lin(186,178,156),.6),papier_=m('papier_','papier',lin(186,178,154),lin(222,216,198),.9),
        gris_=m('gris_','pierre',lin(66,66,74),lin(118,118,126),.85,0,.6),blanc_=m('blanc_','tissu',lin(170,164,150),lin(214,208,194),.95),r1=m('r1','cuir',lin(76,20,22),lin(120,38,36),.6),r2=m('r2','cuir',lin(22,40,62),lin(44,70,100),.6),r3=m('r3','cuir',lin(34,58,36),lin(62,92,58),.6),r4=m('r4','cuir',lin(92,66,30),lin(140,104,54),.6))
def banc_eglise(M): # 9 de long : deux joues chantournées, assise, dossier à lames, planche à missels
    b,f=M['chene_'],M['fonce'];bloc(9,1.7,.22,b,(0,-.05,1.55),arete=.05);bloc(9,.24,1.7,b,(0,.86,2.1),(-7,0,0),.05);bloc(9.1,.4,.24,f,(0,.98,3.75),arete=.08);bloc(9,.16,.5,f,(0,.75,.5),arete=.03);bloc(8.8,.5,.12,f,(0,1.2,2.9),arete=.03);bloc(8.8,.7,.16,f,(0,1.5,.35),arete=.04)
    for s in(-1,1):
        decoupe([(-1.0,0),(1.25,0),(1.2,.35),(.95,.5),(1.05,2.4),(1.28,3.9),(1.0,4.3),(.62,4.0),(.6,2.75),(-.1,2.45),(-.85,2.5),(-1.02,2.1),(-.8,1.6),(-.72,.5),(-1.0,.35)],.32,f,(s*4.55,0,0),(0,0,90),.05);tour([(.18,0),(.24,.1),(.1,.24)],f,(s*4.55,1.0,4.25),8)
    for k,m in((-2.6,'r1'),(.4,'r2'),(2.9,'r1')):bloc(.5,.36,.12,M[m],(k,1.2,3.02),(0,0,k*5),.02)
def comptoir(M): # 11 de long : l'accueil. Panneaux, plateau de marbre, registre, sonnette, casier à clés derrière
    b,f,l=M['chene_'],M['fonce'],M['laiton_'];bloc(11,2.6,3.7,b,(0,0,.3),arete=.05);bloc(11.3,2.9,.35,f,(0,0,0),arete=.06);bloc(11.6,3.2,.22,M['gris_'],(0,-.05,4.0),arete=.05);bloc(11.4,3.0,.2,f,(0,-.03,3.82),arete=.05)
    for k in range(4):
        x=-4.1+k*2.73;panneau(2.4,2.7,f,(x,-1.32,.7));bloc(1.5,.06,1.8,b,(x,-1.42,1.15),arete=.02)
    tube([(-5.5,-1.75,.75),(5.5,-1.75,.75)],.09,l,8)
    for x in(-5.2,0,5.2):tube([(x,-1.3,.75),(x,-1.75,.75)],.06,l,6)
    bloc(1.7,1.2,.14,M['r1'],(-1.4,.1,4.22),(0,0,6),.03);bloc(1.55,1.05,.1,M['papier_'],(-1.4,.1,4.34),(0,0,6),.02);tour([(.34,0),(.36,.08),(.3,.22),(.12,.32),(.03,.4)],l,(1.3,-.5,4.22),12)
    bloc(.18,.9,.03,M['r4'],(.3,.1,4.22),(0,0,30),.01)
def lampe_banquier(M): # une lampe de laiton à abat-jour de verre vert ; l'ampoule vient du jeu, à 1,05 de haut
    l=M['laiton_'];tour([(.42,0),(.44,.06),(.36,.12),(.12,.18),(.07,.26),(.07,1.1),(.1,1.16),(.03,1.25)],l,(0,.1,0),12);tube([(-.55,-.02,1.28),(-.3,.06,1.36),(0,.1,1.2),(.3,.06,1.36),(.55,-.02,1.28)],.035,l,5)
    P=[(math.cos(a)*.4,math.sin(a)*.3) for a in[math.pi*k/8 for k in range(9)]];surface(lambda u,v:((v-.5)*1.5,-.08+P[int(round(u*8))][0],1.12+P[int(round(u*8))][1]),9,2,M['verre'],ep=.04);[tour([(.05,0),(.05,.1)],l,(s*.76,-.08,1.36),6,(0,90*s,0)) for s in(-1,1)]
def livres_pile(M): # trois piles par terre, une ouverte
    R=random.Random(4)
    for x,y,n in((-.7,.1,7),(.6,-.3,4),(.3,.9,9)):
        z=0
        for k in range(n):h=R.uniform(.16,.3);a=R.uniform(-22,22);w,d=R.uniform(.85,1.15),R.uniform(.62,.8);bloc(w,d,h,M['r%d'%R.randint(1,4)],(x+R.uniform(-.06,.06),y,z),(0,0,a),.02);bloc(w-.06,d-.03,h*.7,M['papier_'],(x+.05,y,z+h*.15),(0,0,a),0);z+=h
    for s in(-1,1):bloc(.6,.8,.1,M['papier_'],(-.2+s*.3,-1.3,.02),(0,s*-9,12),.02)
def poste_bureau(M): # un box : bureau en L, écran, clavier, dossiers, câbles qui tombent, cloison basse derrière
    p,a=M['plastique'],M['acier'];bloc(7,3.2,.18,p,(0,0,2.9),arete=.05);[bloc(.14,3,2.9,a,(s*3.35,0,0),arete=.02) for s in(-1,1)];bloc(1.6,2.8,2.5,a,(2.4,0,.35),arete=.04)
    for z in(.5,1.3,2.1):bloc(1.45,.08,.7,p,(2.4,-1.42,z),arete=.03);bloc(.5,.08,.08,a,(2.4,-1.5,z+.4),arete=.02)
    bloc(7.2,.3,5.2,M['nylon'],(0,1.75,0),arete=.05);bloc(7.4,.42,.16,a,(0,1.75,5.2),arete=.03);[bloc(.24,.42,5.3,a,(s*3.6,1.75,0),arete=.03) for s in(-1,1)]
    bloc(2.0,1.5,1.7,p,(-.9,.5,3.3),(0,0,4),.12);bloc(1.55,.06,1.2,M['ecran'],(-.95,-.27,3.55),(0,0,4),.03);bloc(1.2,1,.24,p,(-.9,.5,3.08),arete=.05);bloc(1.9,.7,.12,p,(-.95,-.95,3.09),(3,0,2),.03);[bloc(1.7,.09,.05,M['papier_'],(-.95,-1.17+k*.14,3.2),(0,0,2),0) for k in range(4)]
    for k in range(4):bloc(.95,1.3,.09,M['papier_' if k%2 else 'r4'],(1.5,.1,3.09+k*.09),(0,0,k*7-9),.01)
    bloc(.6,.45,.5,M['pot'],(2.9,.4,3.09),arete=.05);[bloc(.7,.03,.5,M['papier_'],(x,1.58,z),(0,r,0),0) for x,z,r in((1.6,4.1,4),(2.4,4.3,-6),(2.0,3.6,2))]
    tube([(-1.2,1.2,3.0),(-1.5,1.4,2.2),(-1.2,1.3,1.0),(-2.0,1.2,.1),(-3.0,.2,.06),(-2.6,-1.8,.06)],.05,M['trou'],5);tube([(-.6,1.2,3.0),(-.9,1.45,1.8),(-.4,1.3,.5),(-.6,.2,.06),(.6,-2.2,.06)],.05,M['trou'],5)
def chaise_bureau(M): # à roulettes, un peu tournée, le dossier fatigué
    n,a,k_=M['nylon'],M['acier'],M['trou'];[bloc(.2,1.3,.12,a,(math.sin(q)*.6,math.cos(q)*.6,.28),(0,0,-math.degrees(q)),.03) for q in[k*math.pi*.4 for k in range(5)]];[sphere(.14,k_,(math.sin(q)*1.15,math.cos(q)*1.15,.14),seg=6) for q in[k*math.pi*.4 for k in range(5)]]
    tour([(.13,0),(.13,1.4)],a,(0,0,.35),8);coussin(2,1.9,.42,n,(0,0,1.75));bloc(.3,.14,1.6,a,(0,1.0,1.9),(-8,0,0),.03);coussin(1.9,1.7,.36,n,(0,1.15,3.75),(97,0,0))
    for s in(-1,1):tube([(s*.9,.2,1.85),(s*1.15,.2,2.0),(s*1.15,.2,2.75)],.06,a,5);bloc(.24,1.2,.12,k_,(s*1.15,0,2.75),arete=.04)
def plante(M): # un ficus de bureau, mort depuis longtemps
    R=random.Random(7);tour([(.62,0),(.8,1.3),(.86,1.4),(.74,1.45),(.72,1.2)],M['pot'],(0,0,0),14);tour([(.7,0),(.66,.1),(0,.16)],M['trou'],(0,0,1.15),12)
    for k in range(7):
        a=k*.9;h=R.uniform(3.2,5);x,y=math.cos(a),math.sin(a);tube([(x*.1,y*.1,1.2),(x*.35,y*.35,h*.6),(x*1.0,y*1.0,h)],.05,M['fonce'],5)
        for j in range(3):q=.55+j*.2;w=R.uniform(-30,30);bloc(.42,.9,.03,M['feuille'],(x*q*1.0+math.cos(a+1.5)*.2,y*q*1.0+math.sin(a+1.5)*.2,1.2+(h-1.2)*(q+.1)),(R.uniform(35,75),w,math.degrees(a)+w),0)
    for k in range(5):bloc(.4,.8,.02,M['feuille'],(R.uniform(-1.3,1.3),R.uniform(-1.3,1.3),.01),(0,0,k*50),0)
def autel(M): # la fin de la nef : trois marches, une table de pierre, une nappe, un crâne de cerf
    g=M['gris_'];bloc(15,8,.55,g,(0,0,0),arete=.08);bloc(13,6.6,.55,g,(0,.4,.55),arete=.08);bloc(11,5.2,.55,g,(0,.8,1.1),arete=.08)
    bloc(7,2.6,2.7,g,(0,1.2,1.65),arete=.1);bloc(7.8,3.2,.45,g,(0,1.2,4.35),arete=.1);[bloc(.6,.2,2.3,g,(x,-.15,1.85),arete=.06) for x in(-3,-1,1,3)];bloc(7.9,1.2,.05,M['blanc_'],(0,1.2,4.8),arete=0);[bloc(.05,1.2,1.6,M['blanc_'],(s*3.95,1.2,3.25),arete=0) for s in(-1,1)]
    o=M['os_'];z=5.35;sphere(.62,o,(0,1.2,z+.2),(.75,.95,.8),seg=12);tour([(.46,0),(.32,.8),(.24,1.3)],o,(0,.95,z+.15),9,(118,0,0));[sphere(.19,M['trou'],(s*.32,.78,z+.28),(.6,1,1),seg=8) for s in(-1,1)]
    for s in(-1,1):
        tube([(s*.3,1.4,z+.6),(s*1.1,1.6,z+1.5),(s*2.0,1.5,z+2.5),(s*2.1,1.2,z+3.7)],[.15,.13,.1,.03],o,6)
        for x,q,h in((.9,1.3,1.0),(1.6,2.0,.9)):tube([(s*x,1.55,z+q),(s*(x+.5),1.1,z+q+h)],[.09,.03],o,5)
    for s in(-1,1):
        for k in range(3):tour([(.2,0),(.2,.5+k*.28),(.05,.55+k*.28)],M['cire'],(s*(2.2+k*.5),1.0+k*.2,4.82),8)
def placard(M): # la cachette des bureaux : un placard mural à deux portes persiennes, peint comme les murs, l'une mal fermée
    p,s,n=matiere('peint','bois',lin(84,79,60),lin(116,109,86),.6),matiere('peint_s','bois',lin(52,48,36),lin(78,72,54),.65),M['trou'];bloc(4.6,2.7,.4,s,(0,.1,0),arete=.03);bloc(4.7,2.8,8.5,n,(0,.12,.4),arete=0);bloc(4.9,3.0,.3,p,(0,.05,8.8),arete=.05)
    bloc(4.8,.14,8.5,p,(0,1.5,.35),arete=.03);[bloc(.16,.08,8.2,s,(x,1.58,.45),arete=.02) for x in(-1.2,0,1.2)] # le dos : certains se voient de derrière
    for k in(-1,1):bloc(.28,2.9,8.6,p,(k*2.32,.05,.3),arete=.04);bloc(.08,2.92,8.4,s,(k*2.47,.05,.4),arete=.02)
    for k in(-1,1):
        o0=len(A.O);[bloc(.22,.16,8.1,p,(k*(1.07+q*.93),-1.42,.55),arete=.03) for q in(-1,1)];[bloc(2.0,.16,h,p,(k*1.07,-1.42,z),arete=.03) for z,h in((.55,.5),(4.4,.3),(8.25,.4))]
        for z0,nb in((1.12,13),(4.8,14)):
            for j in range(nb):bloc(1.72,.05,.3,p,(k*1.07,-1.36,z0+j*.245),(32,0,0),0)
        tour([(.03,0),(.1,.05),(.1,.12),(0,.16)],M['acier'],(k*.26,-1.5,4.5),8,(90,0,0))
def onde(): # l'eau des bassins : une image qui se répète, posée par le jeu en deux couches qui glissent (Client). Une plaque de 8 sur 8 la transporte.
    n=512;y,x=np.mgrid[0:n,0:n]*2*np.pi/n;g=np.random.default_rng(11);h=np.zeros((n,n))
    for k in range(46):
        a,b=g.integers(-9,10,2);f=np.hypot(a,b)
        if f>1:h+=np.sin(a*x+b*y+g.uniform(0,6.3)+.8*np.sin(b*x-a*y))/f**.9
    h/=h.std();c=np.exp(-np.abs(h)*5.5)*.8+np.exp(-np.abs(h-.9)*8)*.3;c=c[...,None];im=np.clip(np.array([12,26,28])*(1+.25*h[...,None])+c*np.array([128,172,168]),0,255).astype('uint8')
    from PIL import Image;f='/tmp/onde.png';Image.fromarray(im).save(f);bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.mesh.primitive_cube_add(size=1);o=bpy.context.object;o.scale=(8,8,.1);bpy.ops.object.transform_apply(scale=True)
    for l in o.data.loops:v=o.data.vertices[l.vertex_index].co;o.data.uv_layers[0].data[l.index].uv=(v.x/8+.5,v.y/8+.5)
    m=bpy.data.materials.new('Onde');m.use_nodes=True;t=m.node_tree;i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(f);t.links.new(i.outputs[0],t.nodes['Principled BSDF'].inputs['Base Color']);o.data.materials.append(m);o.name=o.data.name='onde'
    bpy.ops.export_scene.gltf(filepath=os.path.join(SORTIE,'detail','onde.glb'),export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=92,export_animations=False);print('ONDE')
D_.D=D=dict(banc_eglise=1024,comptoir=1024,lampe_banquier=512,livres_pile=512,poste_bureau=1024,chaise_bureau=512,plante=512,autel=1024,placard=1024,onde=512) # rien sous 512 : tout cela passe devant la caméra
BUT=dict(banc_eglise=520,comptoir=1100,lampe_banquier=420,livres_pile=620,poste_bureau=1200,chaise_bureau=640,plante=620,autel=1900,placard=900)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','signature.json').replace('decor.glb','signature.glb').replace("'D_'+n","'S_'+n");exec(s);lot()
        elif n=='onde':onde()
        else:A.TOUS[n]=lambda M:globals()[n](mats_(plus(M)));A.PETITS=(n,) if D[n]<1024 else ();A.cuire(n)
