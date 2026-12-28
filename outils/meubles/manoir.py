# manoir.py objet … | surfaces | lot : l'habillage propre à chaque architecture du manoir, d'après les images du créateur (papier bleu rayé, boiseries sombres ou crème, tapis à rosaces, canapé vert, appliques, poteaux tournés).
# Même atelier que decor.py ; lot modeles/manoir/manoir.glb (Manoir3D dans Config.luau). Studs, le pied à l'origine, l'avant regarde -Y ici et +Z dans Roblox.
import decor as D_
from decor import *
import atelier as A
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','manoir');SURF=os.path.join(ICI,'..','..','modeles','surfaces')
def mats(M):
    M=plus(M);M.update(sombre=matiere('sombre','bois',lin(30,17,13),lin(74,42,28),.42),sombre2=matiere('sombre2','bois',lin(44,24,17),lin(98,58,38),.4),creme=matiere('creme','papier',lin(150,132,98),lin(176,158,120),.62,0,.5),creme2=matiere('creme2','papier',lin(164,146,110),lin(188,170,130),.6,0,.5),
        vert=matiere('vert','tissu',lin(8,40,26),lin(22,84,52),.85),vert2=matiere('vert2','cuir',lin(6,26,18),lin(14,48,32),.6),dore=matiere('dore','bois',lin(92,58,28),lin(164,112,58),.4),toile2=matiere('toile2','tissu',lin(206,168,112),lin(240,208,152),.95,0,.4));return M
def lambris_sombre(M):M=dict(M,noyer=M['sombre'],chene=M['sombre2']);lambris(M)
def lambris_creme(M):M=dict(M,noyer=M['creme'],chene=M['creme2']);lambris(M)
def canape_vert(M): # la même assise, le même encombrement ; velours vert, bois doré, un dossier à trois bosses
    M=dict(M,velours=M['vert'],couture=M['vert2'],noyer=M['dore'],lin=M['vert'],cuir=M['vert2']);canape(M)
    P=[(-4.5+k*.45,1.78,3.86+.34*abs(math.sin(k*math.pi/20*3))) for k in range(21)];tube(P,.14,M['dore'],7)
    for x in(-3,0,3):sphere(.24,M['dore'],(x,1.72,4.26),(1.2,.6,.8),seg=8)
def applique_abat(M): # un bras de laiton, un abat-jour de toile ; l'ampoule vient du jeu
    l=M['laiton'];tour([(.05,0),(.34,.02),(.38,.09),(.3,.16),(.05,.2)],l,(0,0,-.1),12,(90,0,0));bloc(.42,.12,1.5,M['sombre2'],(0,-.03,-.85),arete=.06)
    tube([(0,-.15,-.1),(0,-.5,-.42),(0,-.92,-.4),(0,-1.02,-.1),(0,-1.02,.12)],.065,l,7);tour([(.03,0),(.2,.03),(.16,.1),(.1,.14),(.1,.3)],l,(0,-1.02,.1),10)
    tour([(.86,.18),(.84,.2),(.56,1.42),(.54,1.42),(.8,.2),(.82,.18)],M['toile2'],(0,-1.02,0),18)
    for r,z in((.865,.17),(.57,1.4)):tour([(r-.03,0),(r+.02,0),(r+.02,.06),(r-.03,.06)],l,(0,-1.02,z),18)
def poteau(M): # douze de haut : socle à panneaux, fût cannelé, bague, chapiteau
    s,c=M['sombre'],M['sombre2'];bloc(2.3,2.3,.45,s,(0,0,0),arete=.08);bloc(1.9,1.9,2.3,s,(0,0,.45),arete=.06);bloc(2.2,2.2,.3,c,(0,0,2.75),arete=.1)
    for a in range(4):q=math.radians(a*90);bloc(1.2,.1,1.6,c,(math.sin(q)*.95,-math.cos(q)*.95,.8),(0,0,a*90),.05)
    tour([(.85,0),(.95,.12),(.85,.28),(.68,.42),(.66,.6)],c,(0,0,3.05),16);tour([(.56,0),(.52,3.0),(.5,6.0)],s,(0,0,3.6),16)
    for k in range(10):q=k*math.pi/5;bloc(.16,.12,5.4,c,(math.cos(q)*.52,math.sin(q)*.52,3.9),(0,0,math.degrees(q)+90),.04)
    tour([(.6,0),(.72,.1),(.6,.24)],c,(0,0,6.2),16);tour([(.52,0),(.7,.15),(.6,.3),(.95,1.0),(1.05,1.1)],c,(0,0,9.5),16);bloc(2.2,2.2,.35,s,(0,0,10.6),arete=.08);bloc(2.7,2.7,.45,c,(0,0,10.95),arete=.12);bloc(2.3,2.3,.6,s,(0,0,11.4),arete=.05)
    for a in range(4):q=math.radians(a*90+45);sphere(.28,c,(math.cos(q)*1.1,math.sin(q)*1.1,10.45),(1,1,1.1),seg=8)
def balustrade_bois(M): # une travée de 5,1 : le dessous à 0, la main courante à 3,1
    s,c=M['sombre'],M['sombre2'];bloc(5.1,.5,.24,s,(0,0,0),arete=.05,axe=0);bloc(5.1,.62,.26,c,(0,0,2.84),arete=.1,seg=2,axe=0);bloc(5.1,.4,.12,s,(0,0,2.72),arete=.02,axe=0)
    for k in range(8):tour([(.15,0),(.15,.3),(.07,.38),(.16,.8),(.17,1.0),(.07,1.5),(.09,1.65),(.06,1.72),(.12,1.85),(.12,2.5)],c,(-2.23+k*.637,0,.23),8)
D_.D=D=dict(lambris_sombre=512,lambris_creme=512,canape_vert=1024,applique_abat=512,poteau=512,balustrade_bois=512)
BUT=dict(applique_abat=900,poteau=1500,balustrade_bois=900,canape_vert=5000)
PLAQUES=dict(papier_bleu=('papier_bleu',9.333,9.4,6),papier_bleu_linteau=('papier_bleu',8.2,3.4,6),enduit_creme=('enduit_creme',9.333,9.4,11),enduit_creme_linteau=('enduit_creme',8.2,3.4,11),tapis_rosace=('tapis_rosace',12,8,0))
def surfaces():
    from scipy.ndimage import gaussian_filter
    from PIL import Image
    R=np.random.default_rng(11);N=1024;c3=lambda *v:np.array(v)/255
    def bruit(sy,sx,h=N,w=N):b=gaussian_filter(R.standard_normal((h,w)).astype('f4'),(sy,sx),mode='wrap');return b/b.std()
    def ecrit(nom,c):Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(os.path.join(SURF,nom+'.jpg'),quality=90)
    y,x=np.mgrid[0:N,0:N].astype('f4') # le papier : huit studs, huit raies ; passé, taché d'eau, jauni par endroits
    t=(x%128)/128;c=np.ones((N,N,3))*c3(62,78,96);c[t<.42]=c3(96,110,120)
    for a in(.0,.42):c[np.abs(t-a-.03)<.012]=c3(172,164,140);c[np.abs(t-a+.035)%1<.008]=c3(46,64,86)
    u=(t-.71)*128;v=((y+(x//128%2)*64)%128)-64;r=np.hypot(u/11,v/26);an=np.arctan2(v,u);c[r<.72+.28*np.cos(4*an)]=c3(96,120,142);c[(r<.3)]=c3(150,150,138)
    coul=np.clip(bruit(150,5)*.6+bruit(60,14)*.6-.9,0,2)[...,None];tache=np.clip(bruit(46,46)-1.0,0,2)[...,None]
    c=c*(1+.05*bruit(70,70)+.035*bruit(1,1))[...,None];c=c*(1-.2*coul)+c3(120,98,60)*.09*coul;c=c*(1-.18*tache)+c3(150,126,78)*.13*tache;ecrit('papier_bleu',c)
    c=np.ones((N,N,3))*c3(172,156,118);c=c*(1+.06*bruit(60,60)+.05*bruit(9,9)+.045*bruit(1.6,1.6))[...,None];c=c*(1-.16*np.clip(bruit(170,9)-1,0,2)[...,None])*(1-.3*gaussian_filter((np.abs(bruit(44,44))<.01).astype('f4'),.8,mode='wrap')[...,None]);ecrit('enduit_creme',c)
    H,W=1024,1536;y,x=np.mgrid[0:H,0:W].astype('f4');nuit,nuit2,creme,ocre,brique,noir=c3(24,30,48),c3(34,42,64),c3(186,164,124),c3(168,104,50),c3(118,38,30),c3(14,14,20);c=np.ones((H,W,3))*nuit
    bd=np.minimum(np.minimum(x,W-1-x),np.minimum(y,H-1-y))
    def rosace(cx,cy,q,n=8): # deux rangs de pétales, un cœur en étoile
        d=np.hypot(x-cx,y-cy)/q;a=np.arctan2(y-cy,x-cx);p=np.abs(np.cos(a*n/2));g=np.abs(np.sin(a*n/2))
        c[d<.62+.4*p]=creme;c[d<.57+.38*p]=ocre;c[d<.42+.3*g]=creme;c[d<.39+.27*g]=brique;c[d<.36]=noir;c[d<.18+.15*np.abs(np.cos(a*4))]=creme;c[d<.12]=ocre
    def anneau(cx,cy,r,e,q):c[np.abs(np.hypot(x-cx,y-cy)-r)<e]=q
    for cx in(0,W/2,W):
        for cy in(H/2,):anneau(cx,cy,330,3,creme*.6);anneau(cx,cy,300,2,ocre*.6)
    for k in range(12): # étoiles semées entre les rosaces
        cx,cy=W/2+math.cos(k*math.pi/6)*318,H/2+math.sin(k*math.pi/6)*318;d=np.abs(x-cx)+np.abs(y-cy);c[d<20]=creme;c[d<13]=brique
    rosace(W/2,H/2,190,12)
    for sx in(-1,1):
        rosace(W/2+sx*470,H/2,105)
        for sy in(-1,1):rosace(W/2+sx*290,H/2+sy*285,82);rosace(W/2+sx*590,H/2+sy*270,60,6)
    s=np.where((x<116)|(x>W-116),y,x)
    for i,j,q in((0,14,noir),(14,24,brique),(24,96,nuit2),(96,104,creme),(104,116,brique)):c[(bd>=i)&(bd<j)]=q
    b=(bd>=24)&(bd<96);z=np.abs((s%64)/32-1);t=(bd-60)/36;c[b&(np.abs(np.abs(t)+z*.9-.62)<.17)]=creme;c[b&(np.abs(t)+z*.9<.26)]=ocre;c[(np.minimum(x,W-1-x)<96)&(np.minimum(y,H-1-y)<96)&(bd>=24)]=brique
    for sx in(60,W-61):
        for sy in(60,H-61):rosace(sx,sy,30,6)
    use=gaussian_filter(R.standard_normal((H,W)),40);use/=use.std();c=c*(1+.07*R.standard_normal((H,W))+.03*np.sin(y*1.6)+.1*use)[...,None];ecrit('tapis_rosace',c)
def plaque(nom):
    q,l,h,pas=PLAQUES[nom];sol=pas==0;bpy.ops.wm.read_factory_settings(use_empty=True);bm=bmesh.new()
    P=[(-l/2,-h/2,0),(l/2,-h/2,0),(l/2,h/2,0),(-l/2,h/2,0)] if sol else [(-l/2,0,0),(l/2,0,0),(l/2,0,h),(-l/2,0,h)];f=bm.faces.new([bm.verts.new(p) for p in P]);uv=bm.loops.layers.uv.new('UVMap');t=(l,h) if sol else (pas,pas)
    for k,(a,b) in zip(f.loops,((0,0),(l/t[0],0),(l/t[0],h/t[1]),(0,h/t[1]))):k[uv].uv=(a,b)
    r=bmesh.ops.extrude_face_region(bm,geom=[f]);d=Vector((0,0,-.09) if sol else (0,.06,0));[setattr(v,'co',v.co+d) for v in r['geom'] if isinstance(v,bmesh.types.BMVert)];bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new(nom);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(nom,me);bpy.context.scene.collection.objects.link(o);m=bpy.data.materials.new('Surface_'+q);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.95
    i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(os.path.join(SURF,q+'.jpg'));t.links.new(i.outputs[0],b.inputs['Base Color']);me.materials.append(m)
    bpy.ops.export_scene.gltf(filepath=os.path.join(SORTIE,'detail',nom+'.glb'),export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False);print('MEUBLE',nom)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='surfaces':surfaces()
        elif n in PLAQUES:plaque(n)
        elif n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('for n in D:','for n in [*D,*PLAQUES]:').replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','manoir.json').replace('decor.glb','manoir.glb').replace("'D_'+n","'F_'+n");exec(s);lot()
        else:A.TOUS[n]=lambda M:globals()[n](mats(M));A.PETITS=(n,) if D[n]<1024 else ();A.cuire(n)
