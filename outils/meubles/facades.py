# facades.py objet … | surfaces | plaques | lot : l'extérieur du manoir et du château (fenêtres, portique, portail d'ogive, grille, contreforts, braseros, murs). Même atelier que chateau.py ; lot modeles/facades/facades.glb (Facades3D dans Config.luau).
# Studs, le pied à l'origine, l'avant regarde -Y ici et +Z dans Roblox.
import chateau as C_
from chateau import *
import atelier as A,decor as D_,manoir as Ma
A.SORTIE=D_.SORTIE=Ma.SORTIE=C_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','facades');os.makedirs(SORTIE+'/detail',exist_ok=True)
def matf(M):
    M=matc(M);M.update(taille=matiere('taille','pierre',lin(92,86,78),lin(150,142,130),.88,0,.6),taille2=matiere('taille2','pierre',lin(64,60,56),lin(112,106,98),.9,0,.6),vitre=matiere('vitre','cuir',lin(8,10,15),lin(22,27,38),.12,0,.1),
        chassis=matiere('chassis','bois',lin(16,13,12),lin(40,33,29),.6),forge=matiere('forge','metal',lin(12,12,14),lin(34,33,36),.55,.7),os_=matiere('os_','pierre',lin(120,108,88),lin(186,172,146),.8,0,.5),
        rubis=matiere('rubis','cuir',lin(58,8,14),lin(104,20,26),.2,0,.1),azur=matiere('azur','cuir',lin(10,20,52),lin(26,46,92),.2,0,.1),ambre=matiere('ambre','cuir',lin(96,58,16),lin(150,98,34),.2,0,.1),braise=matiere('braise','cuir',lin(150,52,12),lin(240,130,40),.9,0,.6));return M
def fen_haute(M): # la fenêtre du manoir : 4,6 x 8,4, encadrement de pierre, fronton cintré, châssis à guillotine, vitre noire
    p,q,b=M['taille'],M['taille2'],M['chassis'];bloc(3.5,.1,6.8,M['vitre'],(0,.1,.75),arete=0)
    for s in(-1,1):bloc(.62,.62,6.9,p,(s*2.02,0,.6),arete=.07);bloc(.78,.74,.5,q,(s*2.02,0,.55),arete=.06);bloc(.78,.74,.42,q,(s*2.02,0,6.95),arete=.06);bloc(.2,.3,6.6,b,(s*1.62,-.02,.8),arete=.03)
    bloc(5.3,1.0,.36,p,(0,-.12,.22),arete=.08);bloc(4.8,.72,.28,q,(0,-.02,-.04),arete=.06);[bloc(.42,.66,.5,q,(s*1.8,-.02,-.5),arete=.08) for s in(-1,1)]
    bloc(4.9,.7,.6,p,(0,0,7.36),arete=.07);bloc(5.4,1.0,.3,q,(0,-.12,7.94),arete=.07)
    tubep([(math.cos(a)*2.5,-.2,8.1+math.sin(a)*.95) for a in[math.pi*k/12 for k in range(13)]],.17,p,6);decoupe([(math.cos(math.pi*k/12)*2.45,8.15+math.sin(math.pi*k/12)*.9) for k in range(13)],.4,q,(0,0,0));bloc(.6,.9,1.3,p,(0,-.1,7.5),arete=.09)
    bloc(3.4,.3,.22,b,(0,-.06,4.1),arete=.03)
    for z in(.8,7.1):bloc(3.4,.28,.2,b,(0,-.02,z),arete=.03)
    for x in(-.54,.54):bloc(.1,.2,6.4,b,(x,-.02,.9),arete=.02)
    for z in(2.4,5.6):bloc(3.3,.2,.1,b,(0,-.02,z),arete=.02)
def tubep(pts,r,mat,seg=6): # un tuyau dans le plan de la façade : pas de torsion là où il monte droit
    P=[Vector(p) for p in pts];bm=bmesh.new();R_=[];ferme=(P[0]-P[-1]).length<1e-4
    if ferme:P=P[:-1]
    n=len(P)
    for i,p in enumerate(P):
        d=(P[(i+1)%n]-P[i-1]) if ferme or 0<i<n-1 else (P[1]-P[0] if i==0 else P[-1]-P[-2]);d.y=0;d.normalize();u=Vector((-d.z,0,d.x));R_.append([bm.verts.new(p+(u*math.cos(2*math.pi*k/seg)+Vector((0,1,0))*math.sin(2*math.pi*k/seg))*r) for k in range(seg)])
    for i in range(n if ferme else n-1):
        a,b=R_[i],R_[(i+1)%n];[bm.faces.new((a[k],a[(k+1)%seg],b[(k+1)%seg],b[k])) for k in range(seg)]
    if not ferme:bm.faces.new(R_[0]);bm.faces.new(R_[-1])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('t');bm.to_mesh(me);bm.free();ajoute(me,mat)
def arcs(l,z,h,r,mat,y=0,n=9): # un arc brisé, d'une naissance à l'autre
    R=l*.92;pts=[]
    for k in range(-n,n+1):u=k/n;pts.append((u*l/2,y,z+math.sqrt(max(R*R-(abs(u)*l/2+R-l/2)**2,0))*h))
    tubep(pts,r,mat,6);return pts
def fen_ogive(M): # la fenêtre du château : 4,4 x 9,4, deux lancettes et un oculus, plombs, vitrail éteint
    p,q=M['gris1'],M['gris2'];R=3.8*.92;f=[(-1.9,.6),(1.9,.6)]+[(u*1.9,6+math.sqrt(max(R*R-(abs(u)*1.9+R-1.9)**2,0))) for u in[1-k/8 for k in range(17)]];decoupe(f,.1,M['vitre'],(0,.12,0),arete=0)
    for s in(-1,1):bloc(.6,.7,5.6,p,(s*2.1,0,.5),arete=.08);tour([(.2,0),(.2,.2),(.13,.34),(.13,4.7),(.24,4.95),(.24,5.2)],q,(s*1.72,-.26,.6),8)
    arcs(4.2,6,1,.34,p);arcs(4.9,6.1,1,.16,q,-.22);bloc(5.2,1.0,.45,q,(0,-.1,.1),(0,0,0),.1);bloc(.3,.44,5.4,p,(0,0,.6),arete=.05)
    for s in(-1,1):
        P=[(s*.95+u*.8,-.02,5.4+math.sqrt(max(1.47**2-(abs(u)*.8+.67)**2,0))) for u in[k/6-1 for k in range(13)]];tubep(P,.13,p,5)
        for k,m in enumerate(('rubis','azur','ambre')):bloc(.62,.06,.62,M[m],(s*.95,.03,1.3+k*1.55),(0,45,0),0)
        for z in(1.9,3.45,5.0):bloc(1.6,.1,.07,M['forge'],(s*.95,.0,z),arete=0)
    tubep([(math.cos(a)*.56,-.02,7.35+math.sin(a)*.56) for a in[math.pi*k/7 for k in range(15)]],.13,p,5);bloc(.7,.05,.7,M['rubis'],(0,.04,7.0),(0,45,0),0)
def colonne_portique(M): # treize de haut : piédestal, fût cannelé, chapiteau à volutes
    p,q=M['taille'],M['taille2'];bloc(2.5,2.5,.4,q,(0,0,0),arete=.08);bloc(2.2,2.2,1.7,p,(0,0,.4),arete=.08);bloc(2.5,2.5,.3,q,(0,0,2.1),arete=.08)
    tour([(1.0,0),(1.04,.16),(.86,.3),(.92,.44),(.78,.56)],q,(0,0,2.4),14);tour([(.74,0),(.76,3),(.62,8.4)],p,(0,0,2.9),14)
    for a in range(12):q_=math.radians(a*30);tube([(math.cos(q_)*.76,math.sin(q_)*.76,3.0),(math.cos(q_)*.64,math.sin(q_)*.64,11.2)],.07,p,4)
    tour([(.66,0),(.76,.1),(.66,.2),(.9,.6)],q,(0,0,11.25),14)
    for s in(-1,1):tube([(s*(.86+.3*math.cos(a)*(1-a/11)),-.6,11.75+.3*math.sin(a)*(1-a/11)) for a in[k*.8 for k in range(11)]],.09,q,5);bloc(.3,1.3,.3,q,(s*.95,0,11.6),arete=.08)
    bloc(2.3,2.0,.3,q,(0,0,12.0),arete=.07);bloc(2.0,1.8,.7,p,(0,0,12.3),arete=.06)
def fronton(M): # 26 de large : entablement, denticules, triangle, et un crâne de cerf au tympan
    p,q=M['taille'],M['taille2'];bloc(25,2.2,1.1,p,(0,0,0),arete=.08);bloc(25.6,2.7,.4,q,(0,0,1.1),arete=.08);[bloc(.5,.4,.45,p,(-12+k*1,-1.25,.75),arete=.04) for k in range(25)]
    decoupe([(-12.4,1.4),(12.4,1.4),(0,6.4)],1.4,p,(0,.3,0))
    for s in(-1,1):tube([(s*12.9,-.5,1.7),(0,-.5,6.95)],.42,q,6);tube([(s*12.4,-.9,1.9),(0,-.9,6.9)],.2,p,5)
    bloc(1.5,1.5,1.0,q,(0,-.2,6.7),arete=.1);tour([(.5,0),(.7,.3),(.3,.8),(.5,1.2),(.15,2.0)],p,(0,-.2,7.7),10)
    o=M['os_'];y=-.75;sphere(.62,o,(0,y,3.55),(1,.7,.9),seg=12);tour([(.46,0),(.3,.9),(.24,1.35)],o,(0,y-.05,3.45),9,(188,0,0));[sphere(.2,M['trou'],(s*.3,y-.36,3.5),(1,.6,1.1),seg=8) for s in(-1,1)]
    for s in(-1,1):
        tube([(s*.4,y,3.95),(s*1.2,y-.1,4.5),(s*2.4,y-.1,4.55),(s*3.5,y,4.0)],[.17,.15,.12,.04],o,6)
        for x,z,h in((1.0,4.4,1.1),(1.8,4.6,.75),(2.6,4.5,.45)):tube([(s*x,y-.05,z),(s*(x+.1),y-.15,z+h)],[.1,.03],o,5)
def portail_ogive(M): # seize de large, dix-huit de haut, passage de huit : quatre rouleaux d'arc sur colonnettes, un gâble et sa rose aveugle
    p,q=M['gris1'],M['gris2']
    for s in(-1,1):
        bloc(3.4,3.2,14.5,p,(s*6.6,.6,0),arete=.12);bloc(3.9,3.6,1.2,q,(s*6.6,.5,0),arete=.12);bloc(3.8,3.4,.5,q,(s*6.6,.5,8.2),arete=.08);bloc(2.2,2.2,2.4,p,(s*6.6,.2,14.5),arete=.1);tour([(1.2,0),(1.0,.5),(.14,3.6),(.3,3.8),(.05,4.3)],q,(s*6.6,.2,16.8),8)
        for k in range(3):x=s*(4.2+k*.42);y=.9-k*.62;tour([(.3,0),(.3,.4),(.17,.62),(.17,7.0),(.32,7.4),(.32,7.8)],q if k%2 else p,(x,y,.5),9)
    for k in range(4):arcs(8.2+k*.86,8.2,1,.3,p if k%2 else q,1.0-k*.55)
    R=11*.92;L=[(u*5.5,8.2+math.sqrt(max(R*R-(abs(u)*5.5+R-5.5)**2,0))) for u in[k/8-1 for k in range(17)]];decoupe(L+[(5.6,14.3),(0,20.2),(-5.6,14.3)],1.0,p,(0,.9,0))
    for s in(-1,1):
        tube([(s*6.0,-.2,13.6),(0,-.2,20.6)],.3,q,6)
        for k in range(1,5):u=k/5;sphere(.34,p,(s*6.0*(1-u),-.3,13.9+7*u),(1,.8,1.2),seg=7)
    tour([(.5,0),(.22,.7),(.6,1.2),(.1,2.2)],q,(0,-.1,20.3),8)
def vantail(M): # une grille de fer forgé, 7,4 de large, pivot à x=0, elle s'étend vers +x
    f=M['forge'];bloc(.34,.34,9.2,f,(.1,0,.2),arete=.04);bloc(.28,.28,8.4,f,(7.2,0,.2),arete=.04);[bloc(7.2,.2,.24,f,(3.65,0,z),arete=.03) for z in(.6,2.5,6.9)]
    for k in range(1,10):
        x=.1+k*.71;h=7.4+1.5*math.sin(k/10*math.pi);tube([(x,0,.6),(x,0,h)],.075,f,5);tour([(.02,0),(.2,.18),(.02,.8)],f,(x,0,h-.05),4)
        if k<9:tube([(x+.36+.24*math.cos(a)*(1-a/9),-.02,1.55+.5*math.sin(a)*(1-a/12)) for a in[j*.9 for j in range(8)]],.05,f,4)
    tube([(3.65+1.15*math.cos(a),-.05,4.7+1.15*math.sin(a)) for a in[math.pi*k/9 for k in range(19)]],.1,f,5)
    for s in(-1,1):tube([(3.65+s*.2,-.1,4.3),(3.65+s*.7,-.1,5.0),(3.65+s*.55,-.1,5.6)],[.12,.09,.04],f,5);tube([(3.65+s*.62,-.1,4.95),(3.65+s*1.0,-.1,5.3)],[.08,.03],f,4)
    decoupe([(3.4,4.5),(3.9,4.5),(3.78,3.75),(3.65,3.6),(3.52,3.75)],.2,f,(0,-.1,0))
def grille_fer(M): # une travée de 8 : un muret, un poteau, des lances
    p,q,f=M['taille'],M['taille2'],M['forge'];bloc(8,1.5,1.3,p,(0,0,0),arete=.08);bloc(8,1.9,.3,q,(0,0,1.3),arete=.07);bloc(1.5,1.7,1.0,q,(-4,0,1.5),arete=.1);tour([(.26,0),(.2,.5),(.16,4.6),(.34,4.9),(.1,5.6)],f,(-4,0,2.4),7)
    for z in(2.2,5.9):bloc(8,.16,.2,f,(0,0,z),arete=.02)
    for k in range(9):x=-3.2+k*.8;tube([(x,0,1.6),(x,0,6.7)],.07,f,5);tour([(.02,0),(.19,.16),(.02,.75)],f,(x,0,6.6),4)
def pilier_portail(M): # douze de haut, coiffé d'une urne voilée
    p,q=M['taille'],M['taille2'];bloc(3.9,3.9,1.1,q,(0,0,0),arete=.12);[bloc(3.3,3.3,1.5,p,(0,0,1.1+k*1.55),(0,0,(k%2)*.8-.4),.12) for k in range(5)];bloc(2.2,.2,5.4,q,(0,-1.66,2),arete=.08);bloc(3.9,3.9,.4,q,(0,0,8.85),arete=.1);bloc(4.4,4.4,.5,p,(0,0,9.25),arete=.12);bloc(2.4,2.4,.6,q,(0,0,9.75),arete=.1)
    tour([(.6,0),(.35,.3),(.95,1.1),(1.1,1.8),(.8,2.3),(.95,2.5),(.4,3.0),(.12,3.4)],p,(0,0,10.35),14)
def contrefort(M): # vingt-deux de haut, trois retraits et un pinacle
    p,q=M['gris1'],M['gris2']
    for z,h,l,e in((0,8,2.6,3.6),(8,7,2.2,2.6),(15,4.5,1.9,1.8)):
        bloc(l,e,h,p,(0,-e/2,z),arete=.1);tube([(-l/2,-e+.1,z+h),(l/2,-e+.1,z+h)],.2,q,5);decoupe([(-.1,0),(-.1,1.2),(-1.05,0)],l+.3,q,(0,0,z+h),(0,0,90),.03)
    bloc(3.2,4.2,1.1,q,(0,-1.9,0),arete=.12);bloc(1.5,1.5,1.6,p,(0,-.9,19.6),arete=.08);tour([(1.05,0),(.85,.3),(.1,3.2)],q,(0,-.9,21.1),4,(0,0,45))
def brasero(M): # cinq de haut : un trépied, une vasque, des braises
    f=M['forge']
    for a in range(3):q_=a*2.0944+.5;tube([(math.cos(q_)*1.2,math.sin(q_)*1.2,0),(math.cos(q_)*.55,math.sin(q_)*.55,1.8),(math.cos(q_)*.85,math.sin(q_)*.85,3.6)],.13,f,6)
    tube([(math.cos(a)*.6,math.sin(a)*.6,1.8) for a in[math.pi*k/6 for k in range(13)]],.07,f,5);tour([(.3,0),(.9,.3),(1.3,.9),(1.42,1.3),(1.5,1.34),(1.4,1.4),(1.2,1.05)],f,(0,0,3.3),14);[sphere(.36,M['braise'],(math.cos(k*1.3)*.7*(k>0),math.sin(k*1.3)*.7*(k>0),4.45+.12*(k%2)),(1,1,.7),seg=6) for k in range(6)]
def rosace(M): # douze de large : un cercle de pierre, douze rayons, du verre éteint ; son centre à l'origine
    p,q=M['gris1'],M['gris2'];C=lambda r,n=28:[(math.cos(2*math.pi*k/n)*r,0,math.sin(2*math.pi*k/n)*r) for k in range(n+1)]
    decoupe([(math.cos(2*math.pi*k/28)*5.4,math.sin(2*math.pi*k/28)*5.4) for k in range(28)],.12,M['vitre'],(0,.2,0),arete=0);tubep(C(5.6),.55,p,7);tubep([(x,-.4,z) for x,_,z in C(6.1)],.2,q,5);tubep(C(1.5,16),.24,p,6)
    for k in range(12):
        a=2*math.pi*k/12;tube([(math.cos(a)*1.5,0,math.sin(a)*1.5),(math.cos(a)*4.0,0,math.sin(a)*4.0)],.15,p,5);b=a+math.pi/12;x,z=math.cos(b)*4.1,math.sin(b)*4.1
        tubep([(x+math.cos(t)*.95,0,z+math.sin(t)*.95) for t in[math.pi*j/6 for j in range(13)]],.13,p,5);sphere(.62,M['rubis' if k%2 else 'azur'],(x,.12,z),(1,.1,1),seg=10);sphere(.5,M['ambre' if k%3 else 'rubis'],(math.cos(b)*2.5,.12,math.sin(b)*2.5),(1,.1,1),seg=8)
def creneau(M): # une travée de 8 : corbeaux, larmier, parapet, deux merlons
    p,q=M['gris1'],M['gris2'];[bloc(.8,1.2,1.0,q,(-3+k*2,-.4,-1.0),arete=.12) for k in range(4)];bloc(8,1.9,.5,q,(0,-.35,0),arete=.08);bloc(8,1.3,1.9,p,(0,-.45,.5),arete=.08)
    for x in(-2,2):bloc(2.5,1.3,2.1,p,(x,-.45,2.4),arete=.1);bloc(2.9,1.7,.35,q,(x,-.45,4.5),arete=.08)
D_.D=C_.D=D=dict(fen_haute=512,fen_ogive=512,colonne_portique=512,fronton=1024,portail_ogive=1024,vantail=512,grille_fer=512,pilier_portail=512,contrefort=512,brasero=256,rosace=512,creneau=512)
BUT=dict(fen_haute=520,fen_ogive=900,colonne_portique=1100,fronton=2600,portail_ogive=2800,vantail=1700,grille_fer=620,pilier_portail=900,contrefort=520,brasero=700,rosace=2200,creneau=420)
PLAQUES.clear();PLAQUES.update(brique=('brique',12,12,12),moellon=('moellon',12,12,12))
def surfaces():
    from scipy.ndimage import gaussian_filter
    from PIL import Image
    R=np.random.default_rng(5);N=1024;c3=lambda *v:np.array(v)/255;y,x=np.mgrid[0:N,0:N].astype('f4')
    def bruit(s,t=None):b=gaussian_filter(R.standard_normal((N,N)).astype('f4'),(s,t or s),mode='wrap');return b/b.std()
    def appareil(nom,a,b,joint,rangs,par,egal,j0): # `egal` : des briques toutes pareilles ; sinon des pierres de tailles mêlées
        h=N/rangs;ton=np.zeros((N,N),'f4');jt=np.full((N,N),99.,'f4')
        for r in range(rangs):
            x0=int(R.integers(0,N)) if not egal else (r%2)*N/par/2;w=(np.ones(par)/par if egal else R.dirichlet(np.ones(par)*9))*N;c_=np.cumsum(w);c_[-1]=N;d=0
            for e in c_:
                X=(x-x0)%N;m=(y>=r*h)&(y<(r+1)*h)&(X>=d)&(X<e);ton[m]=R.uniform(-1,1);jt[m]=np.minimum(np.minimum(X-d,e-X),np.minimum(y-r*h,(r+1)*h-y))[m];d=e
        j=np.clip((jt+bruit(5)*j0*.35-j0*.5)/(j0*.6),0,1);bord=np.clip(jt/(j0*4),0,1);u=(ton+1)/2;c=c3(*a)*(1-u)[...,None]+c3(*b)*u[...,None];c*=(1+.1*bruit(24)+.08*bruit(4)+.06*bruit(1.1))[...,None];c*=(.74+.26*bord)[...,None];c=c*j[...,None]+c3(*joint)*(1-j[...,None])
        c*=(1-.2*np.clip(bruit(130,9)-.9,0,2)[...,None])*(1-.22*np.clip(bruit(60)-1,0,2)[...,None]);Image.fromarray((np.clip(c,0,1)*255).astype('uint8')).save(os.path.join(SURF,nom+'.jpg'),quality=90)
    appareil('brique',(66,38,34),(98,58,48),(46,42,40),24,10,True,4);appareil('moellon',(70,72,80),(112,112,118),(34,34,40),7,5,False,9)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='surfaces':surfaces()
        elif n=='plaques':[Ma.plaque(k) for k in PLAQUES]
        elif n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('for n in D:','for n in [*D,*PLAQUES]:').replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','facades.json').replace('decor.glb','facades.glb').replace("'D_'+n","'F_'+n");exec(s);lot()
        else:A.TOUS[n]=lambda M:globals()[n](matf(M));A.PETITS=(n,) if D[n]<1024 else ();A.cuire(n)
