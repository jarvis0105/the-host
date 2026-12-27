# chateau.py objet … | surfaces | lot : l'habillage propre à chaque architecture du château (nef de pierre grise, cloître de calcaire blond, salle du trône en damas rouge). Même atelier que manoir.py ; lot modeles/chateau/chateau.glb (Chateau3D dans Config.luau).
import manoir as Ma
from manoir import *
import atelier as A,decor as D_
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','chateau');SURF=os.path.join(ICI,'..','..','modeles','surfaces')
def matc(M):
    M=mats(M);M.update(gris1=matiere('gris1','pierre',lin(58,58,64),lin(112,112,118),.85,0,.6),gris2=matiere('gris2','pierre',lin(44,44,50),lin(86,86,94),.85,0,.6),blond1=matiere('blond1','pierre',lin(104,90,68),lin(168,150,118),.85,0,.6),blond2=matiere('blond2','pierre',lin(82,70,52),lin(136,118,90),.85,0,.6),
        chene1=matiere('chene1','bois',lin(26,16,12),lin(62,38,26),.5),chene2=matiere('chene2','bois',lin(40,24,17),lin(86,54,36),.45),noirs=matiere('noirs','metal',lin(14,13,15),lin(30,29,32),.6,.6));return M
def arcature(p,q,M): # un module de soubassement, 4,667 : deux arcs aveugles sur colonnettes, un banc de pierre dessous
    w=4.667;bloc(w,.12,3.6,q,(0,.06,0),arete=0);bloc(w,.5,.7,p,(0,-.12,0),arete=.05,axe=0);bloc(w,.42,.3,p,(0,-.06,3.35),arete=.07,axe=0);bloc(w,.28,.14,q,(0,-.02,3.22),arete=0,axe=0)
    for x in(-w/2,0,w/2):
        if x<w/2:tour([(.17,0),(.17,.1),(.09,.16),(.09,1.28),(.17,1.4),(.2,1.5)],p,(x+(.0 if x==0 else .1),-.12,.7),7)
        else:tour([(.17,0),(.17,.1),(.09,.16),(.09,1.28),(.17,1.4),(.2,1.5)],p,(x-.1,-.12,.7),7)
    for c in(-w/4,w/4): # l'arc brisé, d'un seul trait
        tube([(c+u*1.04,-.07,2.12+math.sqrt(max(1.66**2-(abs(u)*1.04+.62)**2,0))*.72) for u in(-1,-.8,-.55,-.28,0,.28,.55,.8,1)],.11,p,5)
def arcature_grise(M):arcature(M['gris1'],M['gris2'],M)
def arcature_blonde(M):arcature(M['blond1'],M['blond2'],M)
def lambris_gothique(M): # quatre panneaux de chêne à plis de serviette
    b,c=M['chene1'],M['chene2'];w=4.667;bloc(w,.12,3.6,b,(0,.06,0),arete=0);bloc(w,.32,.5,b,(0,-.03,0),arete=.05,axe=0);bloc(w,.42,.2,c,(0,-.06,3.42),arete=.06,axe=0);bloc(w,.24,.18,b,(0,-.02,3.22),arete=0,axe=0)
    for k in range(5):bloc(.2,.2,2.75,b,(-w/2+.1+k*(w-.2)/4,-.04,.5),arete=.03)
    for k in range(4):
        x=-w/2+.1+(k+.5)*(w-.2)/4
        for j in range(-2,3):bloc(.13,.1+.05*(2-abs(j)),2.2+.1*(2-abs(j)),c,(x+j*.17,0,.66-.05*(2-abs(j))),arete=.05)
def pilier(p,q): # douze de haut : un noyau et quatre colonnettes, base et chapiteau feuillagé
    for z,l,h in((0,2.5,.5),(.5,2.1,.35)):bloc(l,l,h,q,(0,0,z),(0,0,0),.1);bloc(l*.78,l*.78,h,p,(0,0,z+.02),(0,0,45),.1)
    tour([(.72,0),(.66,4.7),(.66,9.4)],p,(0,0,.85),12)
    for a in range(4):q_=math.radians(a*90+45);tour([(.3,0),(.34,.12),(.22,.26),(.2,4.6),(.3,4.7),(.3,4.86),(.2,4.96),(.2,9.0),(.3,9.14)],p,(math.cos(q_)*.72,math.sin(q_)*.72,.85),8)
    tour([(.8,0),(.92,.12),(.84,.26),(1.16,.86),(1.25,.95)],q,(0,0,10.0),12)
    for a in range(8):q_=math.radians(a*45);bloc(.34,.16,.62,p,(math.cos(q_)*1.06,math.sin(q_)*1.06,10.3),(0,0,a*45+90),.08)
    bloc(2.5,2.5,.4,p,(0,0,10.95),arete=.08);bloc(2.9,2.9,.65,q,(0,0,11.35),arete=.08)
def pilier_gris(M):pilier(M['gris1'],M['gris2'])
def pilier_blond(M):pilier(M['blond1'],M['blond2'])
def pilier_noir(M):pilier(M['noirs'],M['laiton'])
def croisee(p,q): # une croisée d'ogives, 14 x 14, sous le plafond : son haut à 0, elle descend de 1,7
    def cote(a,b,n=7,l=.42,h=.42):
        A_,B_=Vector(a),Vector(b);d=(B_-A_);L=d.length;ang=math.degrees(math.atan2(d.y,d.x));pts=[]
        for k in range(n+1):u=k/n*2-1;pts.append((A_+d*(k/n),-1.5*abs(u)**2.4))
        tube([(m.x,m.y,z-h*.4) for m,z in pts],h*.55,p,5)
    cote((-7,-7,0),(7,7,0));cote((-7,7,0),(7,-7,0));cote((-7,-7,0),(7,-7,0),5,.5,.5);cote((-7,-7,0),(-7,7,0),5,.5,.5)
    tour([(.2,-.75),(.62,-.6),(.72,-.4),(.6,-.1),(.3,0)],q,(0,0,0),10)
def croisee_grise(M):croisee(M['gris1'],M['gris2'])
def croisee_blonde(M):croisee(M['blond1'],M['blond2'])
D_.D=D=dict(arcature_grise=512,arcature_blonde=512,lambris_gothique=512,pilier_gris=512,pilier_blond=512,pilier_noir=512,croisee_grise=512,croisee_blonde=512)
BUT=dict(pilier_gris=1500,pilier_blond=1500,pilier_noir=1500,croisee_grise=420,croisee_blonde=420,arcature_grise=520,arcature_blonde=520,lambris_gothique=420)
PLAQUES=Ma.PLAQUES
PLAQUES.clear();PLAQUES.update(mur_gris=('pierre_grise',9.333,12,12),mur_gris_linteau=('pierre_grise',8.2,3.4,12),mur_blond=('pierre_blonde',9.333,12,12),mur_blond_linteau=('pierre_blonde',8.2,3.4,12),mur_damas=('damas',9.333,12,6),mur_damas_linteau=('damas',8.2,3.4,6),
    sol_damier=('sol_damier',42,42,14),sol_dalles=('sol_dalles',42,42,14),sol_noir=('sol_noir',42,42,14),chemin_royal=('chemin_royal',5.2,8,-1),chemin_nuit=('chemin_nuit',5.2,8,-1))
def surfaces():
    from scipy.ndimage import gaussian_filter
    from PIL import Image
    R=np.random.default_rng(21);N=1024;c3=lambda *v:np.array(v)/255
    def bruit(sy,sx,h=N,w=N):b=gaussian_filter(R.standard_normal((h,w)).astype('f4'),(sy,sx),mode='wrap');return b/b.std()
    def ecrit(nom,c):Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(os.path.join(SURF,nom+'.jpg'),quality=90)
    y,x=np.mgrid[0:N,0:N].astype('f4')
    def appareil(nom,a,b,joint,rangs,par): # des pierres taillées, chacune son ton ; huit rangs, coupes décalées
        h=N//rangs;ton=np.zeros((N,N),'f4');jt=np.full((N,N),99.,'f4');rel=np.zeros((N,N),'f4')
        for r in range(rangs):
            L=[];x0=int(R.integers(0,N))
            w=R.dirichlet(np.ones(par)*14)*N;c_=np.cumsum(w).astype(int);c_[-1]=N
            d=0
            for e in c_:
                X=(x-x0)%N;m=(y>=r*h)&(y<(r+1)*h)&(X>=d)&(X<e);ton[m]=R.uniform(-1,1);dd=np.minimum(np.minimum(X-d,e-1-X),np.minimum(y-r*h,(r+1)*h-1-y));jt[m]=dd[m];d=e
        wob=bruit(7,7)*1.6;j=np.clip((jt+wob)/5,0,1);bord=np.clip((jt+wob)/22,0,1)
        c=c3(*a)*(1-((ton+1)/2))[...,None]+c3(*b)*((ton+1)/2)[...,None];c=c*(1+.09*bruit(26,26)+.07*bruit(5,5)+.05*bruit(1.2,1.2))[...,None];c=c*(.72+.28*bord)[...,None];c=c*j[...,None]+c3(*joint)*(1-j[...,None])
        c=c*(1-.17*np.clip(bruit(150,10)-.9,0,2)[...,None])*(1-.2*np.clip(bruit(60,60)-1.1,0,2)[...,None]);ecrit(nom,c)
    appareil('pierre_grise',(82,84,92),(116,116,122),(38,38,44),8,5);appareil('pierre_blonde',(138,122,94),(172,154,122),(78,66,48),8,6)
    # le damas : un ogive de feuillage ton sur ton, fil d'or
    u=(x%512)/256-1;v=((y+(x//512%2)*256)%512)/256-1;c=np.ones((N,N,3))*c3(84,14,20);r=np.hypot(u,v*.8);a=np.arctan2(v*.8,u)
    f=np.abs(r-(.72+.12*np.cos(4*a)))<.035;g=r<.42+.16*np.cos(6*a+math.pi/2);k=r<.26+.1*np.cos(6*a+math.pi/2);o=np.abs(np.abs(u)-(.86+.12*np.cos(v*math.pi)))<.028
    c[g]=c3(118,26,30);c[k]=c3(74,10,16);c[f]=c3(140,100,48);c[o]=c3(118,82,40);c[r<.09]=c3(168,122,58);c=c*(1+.05*np.sin(y*1.5)+.05*bruit(1,1)+.07*bruit(60,60))[...,None];c=c*(1-.2*np.clip(bruit(140,16)-.9,0,2)[...,None]);ecrit('damas',c)
    def carreaux(nom,n,teintes,joint,vein,insert=None):
        e=N//n;i,j=(x//e).astype(int),(y//e).astype(int);T=R.uniform(-1,1,(n,n));c=np.zeros((N,N,3));pair=(i+j)%2
        for q in(0,1):c[pair==q]=c3(*teintes[q])
        c=c*(1+.07*T[j,i])[...,None];ve=np.exp(-(bruit(34,34)+.5*bruit(9,9))**2*60);c=c*(1+.05*bruit(40,40)+.03*bruit(1.2,1.2))[...,None]+ve[...,None]*c3(*vein)*.35
        lx,ly=x%e,y%e;d=np.minimum(np.minimum(lx,e-1-lx),np.minimum(ly,e-1-ly));c[d<2.5]=c3(*joint)
        if insert:
            dd=np.minimum(lx,e-lx)+np.minimum(ly,e-ly);c[dd<e*.17]=c3(*insert);c[np.abs(dd-e*.17)<2.5]=c3(*joint)
        c=c*(1-.22*np.clip(bruit(50,50)-.9,0,2)[...,None]);ecrit(nom,c)
    carreaux('sol_damier',4,((158,150,134),(30,29,33)),(18,17,19),(90,88,92));carreaux('sol_noir',4,((38,34,38),(48,40,42)),(120,88,44),(70,60,58),(134,98,48))
    appareil('sol_dalles',(110,100,82),(146,132,106),(58,50,38),5,4)
    H,W=1024,666;y,x=np.mgrid[0:H,0:W].astype('f4')
    def chemin(nom,fond,fond2,or_,creme):
        c=np.ones((H,W,3))*c3(*fond);bd=np.minimum(x,W-1-x)
        for r_ in range(4):
            for q in(0,1): # une fleur de lys brodée, en quinconce
                cx=W/2+(q*2-1)*118*(1 if r_%2==0 else 0);cy=128+r_*256
                if q and r_%2:continue
                X=(x-cx)/74;Y=(((y-cy+H/2)%H)-H/2)/92;AX=np.abs(X)
                m=(AX<.2*(1-np.clip((-Y-.1)/.9,0,1)**1.4)+.02)&(Y>-1)&(Y<.62);l=np.abs(np.hypot((AX-.42)/.3,(Y+.12)/.42)-1)<.3;l&=~((AX<.42)&(Y>.02));b=(AX<.5)&(np.abs(Y-.36)<.075);p=(AX<.32)&(Y>.4)&(Y<.78)&(np.abs(AX-.12-(Y-.4)*.5)<.07)
                c[m|l|b|p]=c3(*or_)
        for i,j,q in((0,14,fond2),(14,24,or_),(24,60,fond2),(60,66,or_),(66,74,fond2)):c[(bd>=i)&(bd<j)]=c3(*q)
        z=np.abs((y%64)/32-1);b=(bd>=28)&(bd<56);c[b&(np.abs((bd-42)/14)+z<.62)]=c3(*creme)
        us=gaussian_filter(R.standard_normal((H,W)),34);us/=us.std();c=c*(1+.07*R.standard_normal((H,W))+.035*np.sin(y*1.7)+.1*us)[...,None];c=c*(1-.12*np.exp(-((x-W/2)/150)**2))[...,None];ecrit(nom,c)
    chemin('chemin_royal',(104,18,24),(48,10,16),(168,122,58),(190,164,112));chemin('chemin_nuit',(26,34,72),(14,16,34),(160,124,66),(186,170,130))
def plaque_(n):
    q,l,h,pas=PLAQUES[n];Ma.PLAQUES[n]=(q,l,h,0) if pas<0 else (q,l,h,pas)
    if n.startswith('sol_'): # un sol : à plat, et son image se répète
        bpy.ops.wm.read_factory_settings(use_empty=True);bm=bmesh.new();f=bm.faces.new([bm.verts.new(p) for p in((-l/2,-h/2,0),(l/2,-h/2,0),(l/2,h/2,0),(-l/2,h/2,0))]);uv=bm.loops.layers.uv.new('UVMap')
        for k,(a,b) in zip(f.loops,((0,0),(l/pas,0),(l/pas,h/pas),(0,h/pas))):k[uv].uv=(a,b)
        r=bmesh.ops.extrude_face_region(bm,geom=[f]);[setattr(v,'co',v.co+Vector((0,0,-.09))) for v in r['geom'] if isinstance(v,bmesh.types.BMVert)];bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        me=bpy.data.meshes.new(n);bm.to_mesh(me);bm.free();o=bpy.data.objects.new(n,me);bpy.context.scene.collection.objects.link(o);m=bpy.data.materials.new('Surface_'+q);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.35 if q!='sol_dalles' else .85
        i=t.nodes.new('ShaderNodeTexImage');i.image=bpy.data.images.load(os.path.join(SURF,q+'.jpg'));t.links.new(i.outputs[0],b.inputs['Base Color']);me.materials.append(m);bpy.ops.export_scene.gltf(filepath=os.path.join(SORTIE,'detail',n+'.glb'),export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=88,export_animations=False);print('MEUBLE',n)
    else:Ma.SORTIE=SORTIE;Ma.plaque(n)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='surfaces':surfaces()
        elif n=='plaques':[plaque_(k) for k in list(PLAQUES)]
        elif n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('for n in D:','for n in [*D,*PLAQUES]:').replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','chateau.json').replace('decor.glb','chateau.glb').replace("'D_'+n","'G_'+n");exec(s);lot()
        else:A.TOUS[n]=lambda M:globals()[n](matc(M));A.PETITS=(n,) if D[n]<1024 else ();A.cuire(n)
