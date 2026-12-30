# dehors.py objet … | lot : la cour des camionnettes et le sous-sol, un thème par lieu (lisière et cave à vin, cimetière et crypte, parking et bassins). Même atelier que decor.py ; lot modeles/dehors/dehors.glb (Dehors3D dans Config.luau).
# Studs, le pied à l'origine, l'avant regarde -Y ici et +Z dans Roblox.
import decor as D_
from decor import *
import atelier as A,random
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','dehors');os.makedirs(SORTIE+'/detail',exist_ok=True)
G=random.Random(4)
def mats(M):
    M=plus(M);M.update(ecorce=matiere('ecorce','bois',lin(40,30,24),lin(88,68,52),.95,0,.6),aiguille=matiere('aiguille','tissu',lin(14,26,20),lin(44,66,46),.95,0,.6),mort=matiere('mort','bois',lin(58,52,48),lin(118,108,98),.95,0,.6),coupe=matiere('coupe','bois',lin(150,112,70),lin(196,156,104),.85),
        beton=matiere('beton','pierre',lin(108,106,100),lin(158,154,144),.9,0,.35),jaune=matiere('jaune','cuir',lin(176,128,20),lin(214,164,34),.7),bache=matiere('bache','tissu',lin(74,84,92),lin(124,134,140),.9,0,.5),gomme=matiere('gomme','metal',lin(12,12,13),lin(28,27,27),.9),
        faience=matiere('faience','cuir',lin(186,206,204),lin(222,236,232),.18,0,.1),verre=matiere('verre','cuir',lin(18,34,24),lin(34,66,44),.15),mousse=matiere('mousse','tissu',lin(38,52,28),lin(78,96,50),.95,0,.5));return M
def branche(M,mat,a,d,l,r,n,prof): # une branche qui se tord et se divise
    P=[Vector(a)];d=Vector(d).normalized();k=5
    for i in range(k):d=(d+Vector((G.uniform(-.28,.28),G.uniform(-.28,.28),G.uniform(-.12,.22)))).normalized();P.append(P[-1]+d*l/k)
    tube(P,[r*(1-.75*i/k) for i in range(k+1)],mat,6 if r>.15 else 4)
    if prof:
        for _ in range(n):i=G.randint(2,k);e=(d+Vector((G.uniform(-1,1),G.uniform(-1,1),G.uniform(-.1,.6)))).normalized();branche(M,mat,P[i],e,l*G.uniform(.45,.7),r*(1-.75*i/k)*.75,n,prof-1)
def cone_aig(M,z,r,h,n): # un étage de sapin : des palmes qui retombent, inégales
    bm=bmesh.new();c=bm.verts.new((0,0,z+h));C2=bm.verts.new((0,0,z+h*.35));L=[]
    for i in range(n*2):
        a=math.pi*i/n+G.uniform(-.06,.06);q=r*(1 if i%2==0 else .56)*G.uniform(.84,1.1);L.append(bm.verts.new((math.cos(a)*q,math.sin(a)*q,z+(0 if i%2==0 else h*.24)+G.uniform(-.12,.12))))
    for i in range(n*2):bm.faces.new((L[i],L[(i+1)%(n*2)],c));bm.faces.new((L[(i+1)%(n*2)],L[i],C2))
    me=bpy.data.meshes.new('c');bm.to_mesh(me);bm.free();ajoute(me,M['aiguille'],(G.uniform(-.1,.1),G.uniform(-.1,.1),0))
def sapin(M):
    tube([(0,0,0),(.08,.03,6),(0,0,17)],[.62,.42,.08],M['ecorce'],8)
    for i in range(9):u=i/8;cone_aig(M,2.6+u*14.2,4.3*(1-u)**.85+.55,3.4-1.5*u,9 if i<5 else 7)
def arbre_mort(M):
    G.seed(11);tube([(0,0,0),(.2,.1,2.5),(-.15,.1,5),(.25,-.1,7.4)],[.95,.62,.5,.36],M['mort'],9)
    for k in range(6):a=k*1.05;tube([(0,0,.5),(math.cos(a)*.8,math.sin(a)*.8,.22),(math.cos(a)*1.7,math.sin(a)*1.7,-.1)],[.42,.28,.08],M['mort'],6)
    for a,z,l in((.3,4.6,5.2),(2.4,5.4,4.8),(4.2,6.4,4.6),(5.4,7.1,4.2),(1.3,7.3,5)):branche(M,M['mort'],(.1,0,z),(math.cos(a),math.sin(a),.75),l,.27,2,2)
def tas_buches(M):
    for r in range(4):
        for i in range(6-r):x=(i-(5-r)/2)*1.12+G.uniform(-.05,.05);z=.52+r*.95;L=G.uniform(2.1,2.4);tour([(.5,-L),(.54,-L+.12),(.54,L-.12),(.5,L)],M['ecorce'],(x,0,z),9,rot=(90,0,0)) if 0 else tube([(x,-L,z),(x,L,z)],.53,M['ecorce'],9);[tour([(0,0),(.46,.01),(.44,.05),(0,.06)],M['coupe'],(x,s*L,z),9) if 0 else sphere(.47,M['coupe'],(x,s*L,z),(1,.10,1),seg=9) for s in(-1,1)]
def reverbere(M):
    f=M['noir'];tour([(.75,0),(.75,.25),(.5,.5),(.42,1.3),(.3,1.6),(.2,2),(.17,8.6),(.3,8.8),(.12,9)],f,(0,0,0),10);tube([(0,0,8.7),(0,-.7,9.5),(0,-1.7,9.4)],.09,f,6);tube([(0,0,7.6),(0,-.7,8.4),(0,-1.2,9.3)],.05,f,5)
    tour([(.5,1.15),(.16,1.5),(.05,1.8)],f,(0,-1.7,7.55),6);tour([(.3,0),(.46,1.1)],M['cire'],(0,-1.7,7.6),6);tour([(.36,-.12),(.36,0),(.1,0)],f,(0,-1.7,7.6),6)
def tombe_croix(M):
    r=M['roc'];bloc(2.6,1.3,.5,r,(0,0,0),(0,0,2),.1);bloc(.85,.6,4.6,r,(0,0,.4),(2,3,0),.12,2);bloc(2.7,.55,.8,r,(.1,.05,3.1),(2,3,0),.12,2);sphere(.6,M['mousse'],(-.3,-.35,.55),(1.5,.7,.45),seg=8);sphere(.35,M['mousse'],(.8,-.05,3.85),(1.4,1,.4),seg=7)
def tombe_dalle(M):
    r=M['roc'];bloc(2.7,.7,3.0,r,(0,0,.1),(-5,0,3),.1);tube([(-1.02,-.1,3.02),(1.05,-.1,2.96)],.02,r,4)
    s=[(-1.35,2.9),(-1.1,3.55),(-.5,3.95),(.1,4.0),(.75,3.8),(1.2,3.4),(1.3,2.9)];bm=bmesh.new();F=[[bm.verts.new((x,y,z)) for x,z in s] for y in(-.42,.28)];bm.faces.new(F[0]);bm.faces.new(F[1][::-1]);[bm.faces.new((F[0][i],F[1][i],F[1][(i+1)%7],F[0][(i+1)%7])) for i in range(7)];bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('d');bm.to_mesh(me);bm.free();ajoute(me,r,(0,-.18,0),(0,0,0),0)
    for k in range(3):bloc(1.7-.3*k,.05,.12,M['trou'],(0,-.44+.0*k,2.5-.45*k),(-5,0,3),0)
    bloc(2.7,5,.35,M['roc2'],(0,-3,-.05),(0,0,1),.12);sphere(.7,M['mousse'],(-.9,-.5,.3),(1.4,.8,.5),seg=8);crane(M,.7,-2.3,.28,.8,24)
def pleureuse(M): # une figure voilée, les mains sur le visage : son capuchon est vide
    r=M['roc'];bloc(3.4,3.4,1.2,M['roc2'],(0,0,0),arete=.15);bloc(2.8,2.8,.5,M['roc2'],(0,0,1.2),arete=.12)
    tour([(1.25,0),(1.3,.2),(1.05,1.2),(.85,2.6),(.95,3.6),(1.0,4.1),(.62,4.7),(.3,4.9)],r,(0,0,1.6),14)
    for a in range(9):t=a*.7;tube([(math.cos(t)*1.24,math.sin(t)*1.24,1.65),(math.cos(t)*.98,math.sin(t)*.98,3.4),(math.cos(t)*.82,math.sin(t)*.82,4.9)],[.17,.13,.05],r,5)
    sphere(.78,r,(0,-.12,6.75),(1,1.05,1.12),(14,0,0),12);sphere(.6,M['trou'],(0,-.5,6.62),(.84,.75,1.0),(10,0,0),10);tour([(1.05,0),(.8,.5),(.62,.9)],r,(0,.0,5.6),12)
    for s in(-1,1):tube([(s*.95,0,5.6),(s*1.12,-.65,4.75),(s*.42,-1.1,5.9)],[.3,.3,.17],r,8);[tube([(s*(.12+.13*k),-1.08,5.9),(s*(.10+.12*k),-1.12,6.35),(s*(.08+.1*k),-.98,6.75)],[.07,.065,.04],r,5) for k in range(4)]
    sphere(.7,M['mousse'],(.7,-1.0,1.75),(1.5,.8,.4),seg=8)
def arche_ruine(M):
    r=M['roc'];n=0
    for s in(-1,1):
        for k in range(9 if s<0 else 6):bloc(2.1+G.uniform(-.12,.12),1.9+G.uniform(-.12,.12),1.12,r,(s*5.2+G.uniform(-.06,.06),G.uniform(-.06,.06),k*1.1),(0,0,G.uniform(-3,3)),.12)
        bloc(2.7,2.5,.7,M['roc2'],(s*5.2,0,0),arete=.12)
    for k in range(9): # l'arc brisé ; il manque la moitié droite
        a=math.radians(180-k*8.5);x,z=2.6+math.cos(a)*7.8,9.6+math.sin(a)*7.8
        if k<8:bloc(1.35,1.7,1.35,r,(x,0,z-.6),(0,-(180-k*8.5-90) if 0 else k*8.5,0),.12)
    for p in((3.2,-1.6),(1.1,1.2),(6.9,-1.9)):bloc(1.5,1.3,1.0,r,(p[0],p[1],-.1),(G.uniform(-14,14),G.uniform(-14,14),G.uniform(0,90)),.15)
    for x,z in((-5.2,9.9),(5.1,6.6)):sphere(.8,M['mousse'],(x,-.1,z),(1.3,1.1,.35),seg=8)
def pilier_parking(M):
    bloc(3.2,3.2,14,M['beton'],(0,0,0),arete=.12)
    for k in range(4):bloc(3.3,3.3,.55,M['jaune'] if k%2==0 else M['noir'],(0,0,.35+k*.55),arete=.05)
    for x,y in((-1.5,-1.55),(1.45,-1.5)):bloc(.5,.4,.7,M['roc2'],(x,y,4.6),(0,20,12),.1)
    tube([(1.2,-1.72,2.8),(1.2,-1.72,14)],.12,M['gris'],6);bloc(.7,.3,1,M['gris'],(1.2,-1.75,5.2),arete=.05)
def voiture_bache(M): # une voiture sous sa bâche. Personne ne sait qui l'a garée là
    S_=[(-4.9,0),(-4.95,1.3),(-4.5,2.2),(-2.6,2.6),(-1.3,3.95),(1.6,4.05),(3.1,2.75),(4.7,2.35),(5.0,1.2),(4.95,0)];n=11;bm=bmesh.new();R=[]
    for j in range(n):
        v=-1+2*j/(n-1);e=(1-abs(v)**3.2*.42);w=2.35*math.copysign(abs(v)**.75,v);R.append([bm.verts.new((w+(.10*math.sin(i*2.1+j) if 0<i<9 else (.28 if v>0 else -.28)*(abs(v)>.9)),y*(1-.05*v*v),(z*e if 0<i<9 else 0)+(.06*math.sin(i*1.7+j*2.3) if 0<i<9 else 0))) for i,(y,z) in enumerate(S_)])
    for a,b in zip(R,R[1:]):[bm.faces.new((a[i],a[i+1],b[i+1],b[i])) for i in range(9)]
    for r_,o in((R[0],1),(R[-1],-1)):bm.faces.new(r_ if o>0 else r_[::-1])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('v');bm.to_mesh(me);bm.free();ajoute(me,M['bache'],(0,0,.35),(0,0,0),1)
    for x in(-1,1):
        for y in(-3.1,3.0):tube([(x*1.75,y,.85),(x*2.38,y,.85)],.85,M['gomme'],12)
    tube([(-2.5,-1,1.5),(0,-1.1,4.35),(2.5,-1,1.5)],.05,M['corde'] if 'corde' in M else M['cire'],5)
def tonneau(M):
    tour([(1.15,0),(1.32,.5),(1.46,1.5),(1.46,2.2),(1.32,3.2),(1.15,3.7),(1.05,3.72),(1.05,3.6),(0,3.6)],M['chene'],(0,0,0),14)
    for z,r in((.35,1.31),(1.15,1.45),(2.45,1.46),(3.25,1.33)):tour([(r,0),(r+.05,.03),(r+.05,.24),(r,.27)],M['fer'],(0,0,z),14)
def casier_vin(M):
    n=M['noyer'];bloc(6.4,.12,7,M['noir'],(0,.8,0),arete=0)
    for x in(-3.2,-1.6,0,1.6,3.2):bloc(.16,1.7,7,n,(x,0,0),arete=.04)
    for k in range(6):bloc(6.4,1.7,.14,n,(0,0,.1+k*1.36),arete=.04)
    for i in range(4):
        for k in range(5):
            for q in(-1,0,1):
                if G.random()<.62:x=-2.4+i*1.6+q*.46;z=.52+k*1.36+(0 if q else .02);tube([(x,.6,z),(x,-.45,z),(x,-.75,z),(x,-1.12,z)],[.2,.2,.08,.08],M['verre'],7)
def sarcophage(M):
    r=M['roc'];bloc(4,8.2,.5,M['roc2'],(0,0,0),arete=.12);bloc(3.4,7.6,2.3,r,(0,0,.5),arete=.1);bloc(3.0,7.2,.05,M['trou'],(0,0,2.79),arete=0);bloc(3.8,8.0,.6,r,(.95,.35,2.8),(0,0,9),.12,2);bloc(.6,3.8,.25,M['roc2'],(.95,.4,3.38),(0,0,9),.05);bloc(1.9,.6,.25,M['roc2'],(.95,-.5,3.38),(0,0,9),.05)
    for y in(-2.4,0,2.4):[bloc(.12,1.5,1.4,M['roc2'],(s*1.72,y,.95),arete=.05) for s in(-1,1)]
    for k in range(4):tube([(-1.35,-2.6+k*.16,2.85),(-1.75,-2.65+k*.17,2.95),(-1.95,-2.6+k*.17,2.5)],[.07,.06,.03],M['os_'],5) # des doigts
def echelle_piscine(M):
    for s in(-1,1):tube([(s*.9,1.5,0),(s*.9,1.5,2.6),(s*.9,.8,3.3),(s*.9,0,2.6),(s*.9,0,-3)],.12,M['fer'],8)
    for k in range(4):bloc(1.8,.4,.12,M['fer'],(0,0,-.2-k*.8),arete=.03)
def arche_carreau(M): # une travée de bassin : deux piliers carrelés et leur voûte
    f=M['faience'];j=M['gris']
    for s in(-1,1):
        bloc(1.9,1.9,6.2,f,(s*4.4,0,0),arete=.06);bloc(2.1,2.1,.3,f,(s*4.4,0,6.2),arete=.05)
        for k in range(8):bloc(1.93,1.93,.035,j,(s*4.4,0,.7+k*.75),arete=0)
    for k in range(13):a=math.radians(k*15);bloc(1.02,1.7,1.0,f,(math.cos(a)*4.4*1.0,0,6.6+math.sin(a)*3.0),(0,-(k*15-90),0),.05)
def bouee(M): # un canard gonflable, à moitié crevé. Il sourit encore
    j=M['jaune'];tour([(1.0,0),(1.55,.25),(1.75,.7),(1.5,1.15),(.95,1.3),(.72,.9),(.75,.35),(1.0,0)],j,(0,0,0),16);tube([(0,-1.25,.9),(0,-1.4,1.8),(.12,-1.35,2.5)],[.5,.42,.4],j,9);sphere(.68,j,(.2,-1.42,2.95),(1,1,.92),(0,12,0),11);bloc(.55,.5,.22,matiere('bec','cuir',lin(190,70,20),lin(220,96,30),.6),(.24,-2.1,2.72),(0,10,0),.08)
    for s in(-1,1):sphere(.12,M['trou'],(.2+s*.3,-1.98,3.12),seg=7)
def drap(M,l,p,haut,plis=26): # un drap jeté sur un meuble : haut(x, y) est la hauteur du meuble ; il tombe jusqu'au sol en plis inégaux
    bm=bmesh.new();n,R=104,11;m=matiere('drap','tissu',lin(128,124,114),lin(186,180,168),.95,0,.45);L=[]
    bord=lambda a:(math.copysign(abs(math.cos(a))**.42,math.cos(a))*l/2,math.copysign(abs(math.sin(a))**.42,math.sin(a))*p/2)
    pli=[math.sin(k/n*2*math.pi*plis/2+1.7*math.sin(k/n*2*math.pi*3))*.5+math.sin(k/n*2*math.pi*plis/3.1+2)*.3 for k in range(n)]
    c=bm.verts.new((0,0,haut(0,0)))
    for r in range(1,R+1):
        u=r/R;V=[]
        for k in range(n):x,y=bord(2*math.pi*k/n);x*=u;y*=u;V.append(bm.verts.new((x,y,haut(x,y)+.07*noise.noise(Vector((x*1.3,y*1.3,4)))-(.12 if r==R else 0))))
        L.append(V)
    for t in(.12,.3,.5,.7,.86,1):
        V=[]
        for k in range(n):
            x,y=bord(2*math.pi*k/n);d=Vector((x/l,y/p)).normalized();f=.16*t+(.05+.24*t)*pli[k];V.append(bm.verts.new((x+d.x*f,y+d.y*f,(haut(x,y)-.1)*(1-t)+(.03+.07*(pli[k]+1) if t==1 else 0))))
        L.append(V)
    for k in range(n):bm.faces.new((c,L[0][k],L[0][(k+1)%n]))
    for a,b in zip(L,L[1:]):[bm.faces.new((a[k],b[k],b[(k+1)%n],a[(k+1)%n])) for k in range(n)]
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('d');bm.to_mesh(me);bm.free();ajoute(me,m)
def doux(v,a,b):t=min(max((v-a)/(b-a),0),1);return t*t*(3-2*t)
def drap_canape(M): # le canapé du séjour sous son drap : mêmes 9,8 sur 3,8, assis à la même hauteur
    drap(M,9.6,3.6,lambda x,y:2.35-.12*math.cos(x*2.2)+max(2.0*doux(y,.35,1.1),.95*doux(abs(x),3.6,4.3))-.35*doux(abs(x),4.2,4.9)-.25*doux(y,1.4,1.85)-.18*doux(-y,1.2,1.85),34)
def drap_fauteuil(M):
    drap(M,3.9,3.4,lambda x,y:2.3+max(2.45*doux(y,.3,1.0),.75*doux(abs(x),1.05,1.5))-.3*doux(abs(x),1.55,1.95)-.3*doux(y,1.3,1.75)-.15*doux(-y,1.1,1.7),20)
def piano(M): # un piano droit, le couvercle relevé ; deux touches manquent
    n,l=M['noyer'],M['laiton'];iv=matiere('ivoire','cuir',lin(150,142,122),lin(196,188,166),.5);eb=matiere('ebene_','cuir',lin(12,11,11),lin(26,24,23),.4)
    bloc(5.9,1.5,4.75,n,(0,.35,.1),arete=.06);bloc(6.15,1.75,.2,n,(0,.3,4.85),arete=.06);bloc(6.0,1.7,.28,n,(0,.3,0),arete=.05);bloc(5.9,1.15,.34,n,(0,-.78,2.32),arete=.05)
    for s in(-1,1):bloc(.34,1.2,1.0,n,(s*2.86,-.78,2.32),arete=.08);tour([(.2,0),(.26,.2),(.14,.45),(.17,1.6),(.26,2.0),(.2,2.3)],n,(s*2.72,-1.15,.02),10);bloc(1.5,.08,1.5,n,(s*1.45,-.43,3.3),arete=.03);bloc(1.25,.06,1.2,matiere('soie','tissu',lin(56,18,20),lin(88,32,34),.9),(s*1.45,-.47,3.45),arete=.02)
    for s in(-1,1):tube([(s*2.35,-.42,4.0),(s*2.35,-.75,3.9),(s*2.35,-.95,4.1)],.045,l,5);tour([(.03,0),(.17,.05),(.12,.16)],l,(s*2.35,-.95,4.08),8);tour([(.08,0),(.07,.5),(.02,.55)],M['cire'],(s*2.35,-.95,4.2),7)
    for k in range(36):
        if k in(11,24):continue
        bloc(.142,.92,.1,iv,(-2.63+k*.1503,-.86,2.66),arete=0)
        if k%7 not in(2,6) and k<35:bloc(.085,.56,.1,eb,(-2.555+k*.1503,-.7,2.74),arete=0)
    bloc(5.4,.09,.75,n,(0,-.4,2.75),(-12,0,0),.02);bloc(2.2,.5,.07,n,(0,-.62,3.35),(62,0,0),.02);bloc(1.5,.03,1.0,M['papier'],(.1,-.7,3.38),(-22,0,2),0)
    for x in(-.35,0,.35):tube([(x,-.42,.32),(x,-.85,.2)],.06,l,5)
def mausolee(M): # douze de large, neuf de profond : le caveau de la famille, sa porte de fer et deux colonnes
    r,q,f=M['roc'],M['roc2'],M['noir'];bloc(13,10.5,.5,q,(0,0,0),arete=.1);bloc(12,9.6,.5,q,(0,.2,.5),arete=.1);bloc(10.4,7.6,8.2,r,(0,.9,1.0),arete=.12)
    for s in(-1,1):
        for y in(-2.9,4.7):bloc(1.3,1.2,8.2,q,(s*4.8,y,1.0),arete=.1)
        bloc(1.9,1.9,.5,q,(s*3.1,-3.9,1.0),arete=.08);tour([(.78,0),(.8,.3),(.66,.5),(.62,5.9),(.8,6.3),(.86,6.7)],r,(s*3.1,-3.9,1.5),12);bloc(2.0,2.0,.5,q,(s*3.1,-3.9,8.2),arete=.08)
    bloc(11.6,10.2,.9,q,(0,.1,9.0),arete=.1);bloc(12.4,10.8,.35,r,(0,.1,9.9),arete=.08);decoupe([(-6.1,10.2),(6.1,10.2),(0,13.1)],10.2,r,(0,.1,0))
    for s in(-1,1):tube([(s*6.3,-5.1,10.3),(0,-5.1,13.35)],.24,q,6)
    bloc(3.9,.5,6.4,q,(0,-2.9,1.0),arete=.08);bloc(3.0,.4,5.6,M['trou'],(0,-3.05,1.0),arete=0)
    for x in[-1.25+k*.36 for k in range(8)]:tube([(x,-3.3,1.1),(x,-3.3,6.4)],.055,f,5)
    for z in(1.5,3.6,6.2):bloc(2.9,.14,.16,f,(0,-3.3,z),arete=0)
    tour([(.35,0),(.7,.5),(.6,1.1),(.3,1.4),(.45,1.6),(.1,2.1)],q,(0,-4.4,13.0),10)
    for a in((-4.6,-3.6,1.0),(4.9,3.2,1.0),(-3,-4.6,9.9)):sphere(.8,M['mousse'],a,(1.6,.8,.35),seg=8)
D_.D=D=dict(sapin=512,arbre_mort=512,tas_buches=512,reverbere=256,tombe_croix=512,tombe_dalle=512,pleureuse=512,arche_ruine=512,pilier_parking=512,voiture_bache=512,tonneau=512,casier_vin=512,sarcophage=512,echelle_piscine=256,arche_carreau=512,bouee=256,drap_canape=512,drap_fauteuil=512,piano=512,mausolee=512)
BUT=dict(sapin=700,arbre_mort=1500,tas_buches=1500,reverbere=700,tombe_croix=500,tombe_dalle=900,pleureuse=2200,arche_ruine=1500,pilier_parking=600,voiture_bache=1100,tonneau=600,casier_vin=2000,sarcophage=1100,echelle_piscine=500,arche_carreau=1200,bouee=900,drap_canape=1500,drap_fauteuil=1000,piano=1900,mausolee=1900)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace("[*D,'armure']","[*D]").replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600)','BUT').replace('decor.json','dehors.json').replace('decor.glb','dehors.glb').replace("'D_'+n","'E_'+n");exec(s);lot()
        else:
            G.seed(4);A.TOUS[n]=lambda M:globals()[n](mats(M));A.PETITS=(n,);A.cuire(n)
