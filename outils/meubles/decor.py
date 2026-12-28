# decor.py objet … | lot | planche : la suite d'atelier.py. Les objets communs, ceux du château et des Backrooms, réunis dans modeles/decor/decor.glb (Decor3D dans Config.luau).
# Mêmes règles : studs, le dos au mur, l'avant regarde -Y ici et +Z dans Roblox, le pied à l'origine. Chaque objet tient dans la boîte des cubes qu'il remplace.
import atelier as A
from atelier import *
import numpy as np,json
A.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','decor')
def sphere(r,mat,loc,ech=(1,1,1),rot=(0,0,0),seg=10):
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=seg,v_segments=max(5,seg*2//3),radius=r);bmesh.ops.scale(bm,vec=ech,verts=bm.verts);me=bpy.data.meshes.new('s');bm.to_mesh(me);bm.free();return ajoute(me,mat,loc,rot)
def tube(pts,r,mat,seg=8): # un tuyau qui suit des points
    bm=bmesh.new();R=[];P=[Vector(p) for p in pts]
    for k,p in enumerate(P):
        d=(P[min(k+1,len(P)-1)]-P[max(k-1,0)]).normalized();u=d.cross(Vector((0,0,1)) if abs(d.z)<.9 else Vector((1,0,0))).normalized();v=d.cross(u);q=r[k] if isinstance(r,(list,tuple)) else r
        R.append([bm.verts.new(p+u*math.cos(2*math.pi*j/seg)*q+v*math.sin(2*math.pi*j/seg)*q) for j in range(seg)])
    for a,b in zip(R,R[1:]):
        for j in range(seg):bm.faces.new((a[j],a[(j+1)%seg],b[(j+1)%seg],b[j]))
    bm.faces.new(R[0]);bm.faces.new(R[-1][::-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('u');bm.to_mesh(me);bm.free();return ajoute(me,mat,(0,0,0),(0,0,0),2)
def plus(M):
    M.update(os_=matiere('os','pierre',lin(140,122,90),lin(206,190,152),.8,0,.5),roc=matiere('roc','pierre',lin(52,50,54),lin(112,108,112),.85),roc2=matiere('roc2','pierre',lin(38,36,42),lin(82,78,86),.85),trou=matiere('trou','metal',lin(8,7,8),lin(14,12,13),.95),
        nuit=matiere('nuit','tissu',lin(20,24,52),lin(40,48,92),.92),or_=matiere('or','metal',lin(110,78,32),lin(176,132,62),.4,1),cire=matiere('cire','cuir',lin(196,178,138),lin(232,218,184),.6),rouille=matiere('rouille','metal',lin(52,36,28),lin(96,64,44),.75,.6),
        tole=matiere('tole','metal',lin(118,112,88),lin(160,152,120),.5,.25),gris=matiere('gris','metal',lin(70,70,66),lin(108,106,98),.55,.3),noir=matiere('noir','metal',lin(16,16,17),lin(34,33,34),.6),email=matiere('email','cuir',lin(168,162,146),lin(216,210,192),.3,0,.25),
        carreau=matiere('carreau','cuir',lin(54,74,62),lin(88,110,92),.25,0,.3),marbre=matiere('marbre','pierre',lin(120,112,104),lin(190,182,170),.35,0,.25),strat=matiere('strat','bois',lin(118,92,62),lin(160,130,92),.45),eau=matiere('eau','cuir',lin(96,130,140),lin(150,182,188),.15,0,.2),toile=matiere('toile','tissu',lin(70,70,64),lin(104,102,92),.95))
    return M
def cierge(M,x,y,z,h,r=.15):
    tour([(r*1.25,0),(r,.1),(r*.95,h*.8),(r*1.05,h*.93),(r*.6,h)],M['cire'],(x,y,z),8);tour([(.02,0),(.02,.1)],M['trou'],(x,y,z+h),4)
def crane(M,x,y,z,t=1,rot=0):
    c,s=math.cos(math.radians(rot)),math.sin(math.radians(rot));P=lambda a,b,h:(x+(a*c-b*s)*t,y+(a*s+b*c)*t,z+h*t)
    sphere(.42*t,M['os_'],P(0,.08,.56),(.92,1.12,.95),(0,0,rot));bloc(.5*t,.42*t,.36*t,M['os_'],P(0,-.2,.1),(0,0,rot),.1*t,2);bloc(.62*t,.2*t,.16*t,M['os_'],P(0,-.3,.3),(0,0,rot),.07*t)
    for q in(-1,1):sphere(.125*t,M['trou'],P(q*.18,-.365,.55),(1.05,.5,1.1),(0,0,rot),7)
    bloc(.1*t,.08*t,.13*t,M['trou'],P(0,-.4,.3),(0,0,rot),.03*t)
    for q in range(-2,3):bloc(.012*t,.03*t,.13*t,M['trou'],P(q*.08,-.41,.12),(0,0,rot),0)
def tiroir(M,x,y,z,l,h,mat='chene',bt='laiton'):
    bloc(l,.14,h,M[mat],(x,y,z),arete=.05);bloc(l-.3,.06,h-.26,M[mat],(x,y-.08,z+.13),arete=.03);bouton(M[bt],(x,y-.1,z+h/2),.12)
def porte(M,x,y,z,l,h,mat='chene',sens=1):
    panneau(l,h,M[mat],(x,y,z),.2,.14);bouton(M['laiton'],(x+sens*(l/2-.12),y-.06,z+h*.62),.11)
# ---- communs
def plan_travail(M):
    b=M['noyer'];bloc(6.6,2.6,.4,M['noir'],(0,.1,0),arete=.02);bloc(6.8,2.85,2.55,b,(0,0,.35),arete=.04);bloc(7,3.2,.3,M['marbre'],(0,0,2.95),arete=.07,seg=2)
    for x in(-2.22,2.22):
        tiroir(M,x,-1.46,2.2,2.0,.62)
        for q in(-1,1):porte(M,x+q*.51,-1.46,.5,.98,1.6,sens=-q)
    for k in range(3):tiroir(M,0,-1.46,.5+k*.8,2.05,.72)
    for i in range(12):
        for j in range(3):bloc(.55,.1,.5,M['carreau'],(-3.19+i*.58,1.5,3.27+j*.53),arete=.03)
    bloc(7,.16,.14,b,(0,1.46,4.86),arete=.04);tour([(.42,0),(.5,.1),(.5,.62),(.46,.66),(.4,.6)],M['rouille'],(-2.2,.4,3.25),14);tube([(-1.75,.4,3.75),(-.9,.3,3.8)],.05,M['fer'],6)
    bloc(1.5,.95,.12,M['chene'],(1.9,-.2,3.25),(0,0,14),.04);bloc(.22,.9,.03,M['fer'],(1.7,-.2,3.38),(0,0,32),0);bloc(.16,.5,.12,M['noyer'],(2.03,.33,3.37),(0,0,32),.03)
def chaise_bois(M):
    b=M['chene'];n=M['noyer']
    for x in(-1,1):
        tour([(.1,0),(.13,.15),(.09,.3),(.15,1.1),(.1,1.5),(.14,1.95)],b,(x*.78,-.78,0),8);tube([(x*.78,.72,0),(x*.78,.76,2),(x*.82,.98,4.25)],[.11,.13,.09],b);sphere(.13,b,(x*.82,1.0,4.32),seg=8);tube([(x*.78,-.78,.75),(x*.78,.72,.75)],.06,n,6)
    tube([(-.78,0,.75),(.78,0,.75)],.06,n,6);bloc(2.0,1.95,.2,n,(0,-.02,1.92),arete=.07,seg=2);coussin(1.7,1.65,.28,M['paille'] if 'paille' in M else M['lin'],(0,-.04,2.2),plis=.05,n=3)
    bloc(1.66,.14,.42,n,(0,.95,3.72),(-9,0,0),.06);bloc(1.6,.12,.2,n,(0,.8,2.62),(-6,0,0),.05)
    for k in(-2,-1,0,1,2):tube([(k*.3,.82,2.75),(k*.31,.94,3.8)],.05,b,6)
def table(M):
    n=M['noyer'];c=M['chene']
    for k in range(5):bloc(7.7,.9,.26,c,(0,(k-2)*.91,2.72),arete=.03)
    for x in(-1,1):bloc(.34,4.6,.3,n,(x*3.75,0,2.7),arete=.05);bloc(.18,3.3,.42,n,(x*3.2,0,2.28),arete=.03)
    for y in(-1,1):bloc(6.3,.18,.42,n,(0,y*1.7,2.28),arete=.03)
    for x in(-1,1):
        for y in(-1,1):tour([(.2,0),(.3,.12),(.2,.3),(.34,.9),(.38,1.2),(.2,1.7),(.3,1.85),(.3,2.7)],n,(x*3.2,y*1.7,0),12)
def ilot(M):
    b=M['noyer'];bloc(6.0,2.7,.4,M['noir'],(0,0,0),arete=.02);bloc(6.2,3.0,2.6,b,(0,0,.35),arete=.04);bloc(6.6,3.4,.35,M['chene'],(0,0,2.95),arete=.08,seg=2)
    for s in(-1,1):
        for x in(-1,1):porte(M,x*1.52,s*1.5,.5,2.85,2.25,sens=-x) if s<0 else panneau(2.85,2.25,M['chene'],(x*1.52,1.5,.5),.24,.14,180)
    tour([(.45,0),(.55,.05),(.85,.3),(.95,.42),(.86,.4),(.5,.14)],M['noyer'],(-1.6,0,3.3),14)
    for k in range(4):sphere(.27,M['velours'] if k%2 else M['nuitvert'] if 'nuitvert' in M else M['cuir'],(-1.6+math.cos(k*1.6)*.36,math.sin(k*1.6)*.36,3.66+k%2*.06),(1,1,.9),seg=9)
    bloc(1.6,1.0,.14,M['chene'],(1.2,-.2,3.3),(0,0,12),.04);coussin(.95,.5,.5,M['cuir'],(1.2,-.2,3.66),(0,0,12),plis=.03,n=3)
def bureau(M):
    n=M['noyer'];c=M['chene'];bloc(7,3.3,.18,n,(0,0,3.12),arete=.05);bloc(6.7,3.0,.14,n,(0,0,2.98),arete=.04);bloc(5.4,2.2,.03,M['cuir'],(0,-.1,3.3),arete=0)
    for x in(-1,1):
        bloc(2.05,2.8,2.6,n,(x*2.3,0,.4),arete=.04);bloc(2.2,2.95,.22,n,(x*2.3,0,.2),arete=.05)
        for k in range(3):tiroir(M,x*2.3,-1.44,.5+k*.83,1.75,.75)
        for y in(-1,1):panneau(2.4,2.2,c,(x*3.34,0,.6),.22,.1,90) if y>0 else None
    bloc(2.6,.2,1.7,n,(0,1.2,1.3),arete=.03);tiroir(M,0,-1.4,2.55,2.3,.42)
def buffet(M):
    n=M['noyer'];c=M['chene'];bloc(5.9,2.0,.35,n,(0,0,0),arete=.05);bloc(5.7,1.9,2.4,n,(0,0,.35),arete=.03);bloc(6.05,2.15,.24,c,(0,0,2.75),arete=.06,seg=2)
    for k in(-1,0,1):porte(M,k*1.86,-.98,.5,1.74,1.45,sens=1 if k<1 else -1);tiroir(M,k*1.86,-.98,2.02,1.74,.62)
    bloc(5.6,.16,3.1,n,(0,.86,2.99),arete=.02);bloc(6.0,1.5,.3,n,(0,.3,6.0),arete=.1)
    for x in(-1,1):bloc(.24,1.3,3.05,n,(x*2.72,.3,2.99),arete=.04)
    for z in(4.25,5.2):
        bloc(5.3,1.15,.14,c,(0,.35,z),arete=.03)
    for k in range(4):tour([(.02,0),(.42,.03),(.46,.1),(.3,.12)],M['email'],(-1.95+k*1.3,.62,4.86),14,(76,0,0));tour([(.02,0),(.38,.03),(.42,.1),(.28,.12)],M['carreau'],(-1.3+k*.9,.62,5.72),12,(76,0,0)) if k<3 else None
    for k,m in((-1.9,'rouille'),(-.7,'email'),(.6,'rouille'),(1.8,'email')):tour([(.2,0),(.3,.12),(.34,.36),(.24,.56),(.28,.64),(.2,.6)],M[m],(k,.2,2.99),12)
def lavabo(M):
    n=M['noyer'];bloc(2.9,2.1,.25,M['noir'],(0,.15,0),arete=.02);bloc(3.0,2.3,2.4,n,(0,.1,.22),arete=.04);bloc(3.4,2.75,.24,M['marbre'],(0,0,2.62),arete=.06,seg=2);bloc(3.3,.12,.8,M['marbre'],(0,1.3,2.86),arete=.04)
    for x in(-1,1):porte(M,x*.72,-1.1,.4,1.36,2.0,sens=-x)
    tour([(.9,0),(1.0,.12),(.98,.28),(.86,.24),(.5,.1),(.1,.08)],M['email'],(0,-.15,2.84),18);tour([(.06,0),(.06,.03)],M['trou'],(0,-.15,2.92),8)
    tube([(0,1.0,2.86),(0,1.0,3.7),(0,.85,3.95),(0,.5,3.95),(0,.38,3.72)],.1,M['laiton']);
    for x in(-1,1):tour([(.12,0),(.07,.12),(.07,.24),(.2,.28),(.2,.34)],M['laiton'],(x*.55,1.0,2.86),8)
def coffre_fort(M):
    f=matiere('vert','metal',lin(36,48,44),lin(66,82,76),.5,.6)
    for x in(-1,1):
        for y in(-1,1):tour([(.22,0),(.26,.1),(.18,.28)],M['fer'],(x*1.25,y*1.0,0),8)
    bloc(3.2,2.7,3.0,f,(0,.1,.26),arete=.12,seg=2);bloc(2.7,.2,2.5,f,(0,-1.32,.5),arete=.08);bloc(2.2,.08,2.0,f,(0,-1.44,.75),arete=.04)
    for z in(.9,2.4):tour([(.12,0),(.12,.5)],M['laiton'],(-1.42,-1.34,z),8)
    tour([(.4,0),(.44,.06),(.4,.14),(.2,.16),(.18,.24)],M['laiton'],(-.45,-1.46,1.95),16,(90,0,0))
    for k in range(3):tube([(.62+.5*math.cos(k*math.pi/3),-1.68,1.7+.5*math.sin(k*math.pi/3)),(.62-.5*math.cos(k*math.pi/3),-1.68,1.7-.5*math.sin(k*math.pi/3))],.05,M['laiton'],6)
    tour([(.14,0),(.12,.2),(.16,.26),(.05,.3)],M['laiton'],(.62,-1.44,1.7),10,(90,0,0));bloc(1.6,1.0,.1,M['papier'],(-.2,.1,3.26),(0,0,12),.02);bloc(1.5,1.0,.08,M['papier'],(-.15,.15,3.37),(0,0,-5),.02)
def poele(M):
    f=M['noir']
    for x in(-1,1):
        for y in(-1,1):tube([(x*1.25,y*1.05,0),(x*1.0,y*.8,.35),(x*1.05,y*.8,.75)],[.1,.12,.16],f,7)
    bloc(3.0,2.4,.22,f,(0,0,.62),arete=.07);bloc(2.8,2.2,2.8,f,(0,0,.8),arete=.14,seg=2);bloc(3.3,2.7,.24,f,(0,0,3.58),arete=.09,seg=2)
    for x in(-1,1):bloc(.24,.16,1.6,M['fer'],(x*.88,-1.16,1.35),arete=.04)
    for z in(1.35,2.72):bloc(1.55,.16,.24,M['fer'],(0,-1.16,z),arete=.04)
    for k in(-1,0,1):bloc(.1,.1,1.2,M['fer'],(k*.4,-1.18,1.55),arete=.02)
    tour([(.05,0),(.05,.3),(.1,.34),(.08,.42)],M['laiton'],(.95,-1.2,2.1),8,(90,0,0));tour([(.55,0),(.44,.14),(.42,2.3),(.52,2.34),(.52,2.52),(.42,2.56),(.42,7.1)],M['fer'],(0,.5,3.8),14)
    tour([(.42,0),(.5,.1),(.48,.45),(.3,.66),(.12,.7),(.12,.8),(.05,.86)],M['rouille'],(.85,-.5,3.82),12);tube([(1.25,-.6,4.05),(1.55,-.68,4.35)],[.1,.06],M['rouille'],6);tube([(.5,-.5,4.4),(.6,-.5,4.85),(1.1,-.5,4.85),(1.2,-.5,4.4)],.035,M['fer'],5)
def poste_ordi(M):
    n=M['strat'];g=M['tole'];k_=M['noir'];bloc(6.4,2.8,.2,n,(0,0,3.0),arete=.04);bloc(1.9,2.4,2.9,M['gris'],(2,0,.1),arete=.04)
    for k in range(3):bloc(1.7,.1,.86,M['gris'],(2,-1.22,.2+k*.93),arete=.04);bloc(.6,.1,.08,M['fer'],(2,-1.3,.72+k*.93),arete=.02)
    for y in(-1,1):bloc(.24,.24,3.0,M['gris'],(-2.95,y*1.1,0),arete=.03)
    bloc(2.0,1.7,.2,g,(-.5,.3,3.2),arete=.06);bloc(2.7,.5,2.2,g,(-.5,-.36,3.4),arete=.12,seg=2);bloc(2.3,1.3,1.8,g,(-.5,.5,3.55),arete=.3,seg=2);bloc(2.2,.06,1.65,M['trou'],(-.5,-.62,3.72),arete=.02)
    bloc(2.2,.75,.13,g,(-.6,-1.0,3.2),(4,0,0),.04)
    for j in range(3):bloc(1.95,.15,.05,M['email'],(-.62,-.8-j*.2,3.32-j*.014),(4,0,0),.015)
    bloc(.32,.5,.14,g,(.85,-1.0,3.2),arete=.06);tour([(.22,0),(.24,.6),(.2,.58),(.18,.1)],M['email'],(2.5,-.4,3.2),12);livres(M,1.3,1.5,.0,3.2,1.1,3)
def rampe_escalier(M): # la rampe du hall : elle monte de 4,9 sur 8,6 vers le fond (+Y) ; les balustres restent droits
    n=M['noyer'];pente=4.9/8.6;pts=lambda z:[(0,-4.3,z),(0,0,z+2.45),(0,4.3,z+4.9)]
    a=math.degrees(math.atan(pente));L=math.hypot(8.6,4.9)
    o=bloc(.62,L,.3,n,(0,0,0),(a,0,0),.12,2);o.location=(0,0,2.45+2.6);o=bloc(.4,L,.12,n,(0,0,0),(a,0,0),.04);o.location=(0,0,2.45+2.42);o=bloc(.42,L,.22,n,(0,0,0),(a,0,0),.05);o.location=(0,0,2.45+.1)
    for k in range(11):
        y=-3.95+k*.79;z=(y+4.3)*pente;tour([(.15,0),(.15,.34),(.07,.42),(.16,.85),(.17,1.05),(.07,1.6),(.09,1.75),(.06,1.82),(.12,1.95),(.12,2.4)],n,(0,y,z+.14),8)
# ---- manoir
def applique_bois(M):
    n=M['noyer'];f=M['fer'];bloc(.5,.16,1.7,n,(0,-.1,-.6),arete=.07);bloc(.7,.1,1.0,n,(0,-.05,-.25),arete=.06);tube([(0,-.15,.75),(0,-.5,1.02),(0,-.8,.98),(0,-.8,.78)],.06,f,6)
    tour([(.03,.36),(.12,.3),(.14,.2),(.48,.0),(.46,-.06)][::-1],f,(0,-.8,.62),4,(0,0,45));tour([(.36,0),(.46,.05),(.46,.12),(.3,.16)],f,(0,-.8,-.48),4,(0,0,45))
    for x in(-1,1):
        for y in(-1,1):bloc(.06,.06,.98,f,(x*.31,-.8+y*.31,-.36),arete=.0)
    for x in(-1,1):bloc(.03,.62,.03,f,(x*.31,-.8,.1),arete=0);bloc(.62,.03,.03,f,(0,-.8+x*.31,.1),arete=0)
def chevet(M):
    n=M['noyer'];bloc(1.9,1.7,.18,n,(0,0,2.0),arete=.06,seg=2);bloc(1.6,1.45,1.1,n,(0,0,.9),arete=.03);tiroir(M,0,-.74,1.0,1.35,.82)
    for x in(-1,1):
        for y in(-1,1):tour([(.07,0),(.1,.1),(.07,.25),(.13,.8),(.13,.95)],n,(x*.68,y*.6,0),8)
    bloc(.7,.95,.16,M['cuir'],(-.35,-.05,2.18),(0,0,18),.03);bloc(.66,.9,.14,M['velours'],(-.35,-.05,2.34),(0,0,-6),.03);tour([(.22,0),(.26,.05),(.08,.1),(.1,.3),(.16,.34),(.16,.4)],M['laiton'],(.5,.1,2.18),10);cierge(M,.5,.1,2.56,.4,.09)
def gueridon(M):
    n=M['noyer'];tour([(1.05,1.86),(1.1,1.92),(1.06,2.02)],n,(0,0,0),20);tour([(.35,.25),(.2,.5),(.16,.9),(.3,1.3),(.16,1.6),(.4,1.86)],n,(0,0,0),10)
    for k in range(3):
        a=k*2.094+.5;tube([(math.cos(a)*.15,math.sin(a)*.15,.5),(math.cos(a)*.6,math.sin(a)*.6,.4),(math.cos(a)*.95,math.sin(a)*.95,.08)],[.12,.1,.09],n,6)
    f=M['fer'];tour([(.36,0),(.46,.05),(.46,.14),(.3,.18)],f,(0,0,2.0),4,(0,0,45));tour([(.46,0),(.48,.06),(.14,.26),(.12,.36),(.03,.42)],f,(0,0,2.98),4,(0,0,45))
    for x in(-1,1):
        for y in(-1,1):bloc(.06,.06,.9,f,(x*.31,y*.31,2.12),arete=0)
# ---- château
def ossuaire(M):
    p=M['roc'];q=M['roc2'];r=random.Random(3);bloc(5.9,.5,8.8,q,(0,.65,0),arete=.03)
    for x in(-1,1):
        for k in range(7):bloc(.72+r.uniform(-.04,.05),1.75+r.uniform(-.06,.06),1.26,p,(x*2.6,.05,k*1.28),arete=.07)
    for k in range(5):bloc(5.2 if 0<k<4 else 6.0,1.8,.36,p,(0,.0,k*2.15),arete=.07)
    for k in range(4):
        for c in(-1,0,1):
            x=c*1.45;z=.36+k*2.15
            bloc(.16,1.2,1.8,q,(x+.72,.2,z),arete=.03) if c<1 else None
            if (k+c)%3!=1:crane(M,x+r.uniform(-.12,.12),-.15,z,1.12,r.uniform(-28,28))
            else:
                cierge(M,x-.2,-.3,z,.75);cierge(M,x+.22,-.1,z,.45,.17)
                for j in range(3):tube([(x-.45,.25+j*.1,z+.08+j*.12),(x+.45,.2+j*.1,z+.1+j*.12)],[.1,.06][0:1]*2,M['os_'],6)
def siege(M):
    n=M['noyer'];v=M['velours'];bloc(3.3,2.9,.35,n,(0,-.1,1.7),arete=.06);bloc(3.0,.14,.5,n,(0,-1.46,1.2),arete=.04);coussin(2.7,2.3,.5,v,(0,-.25,2.25),creux=.08,plis=.05)
    for x in(-1,1):
        tour([(.2,0),(.28,.1),(.16,.3),(.26,1.0),(.2,1.6),(.24,1.75)],n,(x*1.4,-1.25,0),10);bloc(.36,.36,7.0,n,(x*1.42,1.25,0),arete=.06);tour([(.24,0),(.28,.08),(.14,.2),(.22,.5),(.02,1.0)],n,(x*1.42,1.25,7.0),8)
        tour([(.14,2.0),(.2,2.3),(.12,2.8),(.2,3.3)],n,(x*1.42,-1.2,0),8);bloc(.42,2.7,.24,n,(x*1.42,-.05,3.3),arete=.08,seg=2);sphere(.26,n,(x*1.42,-1.4,3.42),seg=9);bloc(.1,2.0,1.1,n,(x*1.42,0,2.1),arete=.03)
    bloc(2.6,.24,5.2,n,(0,1.25,1.9),arete=.04);bloc(2.1,.14,2.8,v,(0,1.1,3.0),arete=.06)
    for x in(-1,1):bloc(1.75,.32,.42,n,(x*.72,1.25,7.28),(0,x*32,0),.08,2)
    bloc(1.7,.2,.75,n,(0,1.28,6.95),arete=.05);tour([(.2,0),(.26,.1),(.12,.22),(.2,.5),(.02,.85)],n,(0,1.25,7.75),8)
    tour([(.42,0),(.46,.05),(.3,.1),(.3,.05)],M['or_'],(0,1.08,6.5),14,(90,0,0))
    for k in(-1,1):
        for j in range(5):tour([(.05,0),(.05,.03),(.02,.05)],M['or_'],(k*1.0,1.03,3.2+j*.6),6,(90,0,0))
def torche(M):
    f=M['fer'];bloc(.4,.1,1.5,f,(0,-.05,-.8),arete=.03)
    for z in(-.65,.5):tour([(.07,0),(.06,.05),(.02,.07)],f,(0,-.1,z),6,(90,0,0))
    tube([(0,-.1,-.5),(0,-.45,-.7),(0,-.7,-.5),(0,-.7,-.2)],.055,f,6);tour([(.08,-.75),(.1,-.6),(.13,.1),(.2,.3)],M['noyer'],(0,-.7,0),8)
    for z in(-.1,.24):tour([(.17+z*.2,z),(.2+z*.2,z+.03),(.2+z*.2,z+.08),(.16+z*.2,z+.1)],f,(0,-.7,0),10)
    for k in range(6):a=k*math.pi/3;tube([(math.cos(a)*.18,-.7+math.sin(a)*.18,.25),(math.cos(a)*.3,-.7+math.sin(a)*.3,.55),(math.cos(a)*.24,-.7+math.sin(a)*.24,.8)],.03,f,4)
def lit_baldaquin(M):
    n=M['noyer'];b=M['nuit']
    for x in(-1,1):
        for y in(-1,1):tour([(.3,0),(.34,.1),(.22,.3),(.3,1.2),(.3,2.6),(.18,2.8),(.26,3.0),(.17,3.4),(.2,6),(.16,8.2),(.28,8.4),(.24,8.8)],n,(x*3.0,y*4.5,0),10)
        bloc(.24,8.7,.7,n,(x*2.95,0,1.35),arete=.05)
        for y0,l in((2.6,2.6),(-3.6,1.1)):
            coussin(l*1.25,6.0,.4,b,(x*3.0,y0+.8 if y0>0 else y0,5.5),(90,0,90),plis=.32,n=5)
        tour([(.2,0),(.24,.06),(.24,.12),(.2,.18)],M['or_'],(x*3.0,3.4,4.6),8)
    bloc(5.7,.26,4.4,n,(0,4.5,1.5),arete=.05);bloc(5.7,.2,1.2,n,(0,-4.5,1.35),arete=.05)
    for k in(-1,0,1):bloc(1.5,.14,3.2,M['chene'],(k*1.8,4.33,2.5),arete=.12)
    bloc(6.7,9.6,.3,n,(0,0,8.8),arete=.08);bloc(6.4,9.3,.18,n,(0,0,9.1),arete=.06)
    for y in(-1,1):coussin(6.5,1.1,.2,b,(0,y*4.72,8.35),(90,0,0),plis=.1,n=5);bloc(6.4,.08,.1,M['or_'],(0,y*4.84,7.85),arete=.02)
    for x in(-1,1):coussin(9.2,1.1,.2,b,(x*3.3,0,8.35),(90,0,90),plis=.1,n=5)
    coussin(5.6,8.8,1.0,M['lin'],(0,0,2.3),gonfle=.12,n=5);coussin(6.2,6.0,1.3,b,(0,-1.5,2.35),gonfle=.1,plis=.14,n=7);coussin(6.1,1.2,.4,M['lin'],(0,1.7,2.98),plis=.07,n=4)
    for x in(-1,1):coussin(2.5,1.6,.75,M['lin'],(x*1.4,3.3,3.1),(14,0,x*4),plis=.09,n=4)
def gisant(M):
    p=M['roc'];q=M['roc2'];bloc(10,3.7,.5,q,(0,0,0),arete=.1);bloc(9.2,3.0,1.6,p,(0,0,.5),arete=.05);bloc(9.8,3.5,.38,q,(0,0,2.1),arete=.12,seg=2)
    for s in(-1,1):
        for k in range(-3,4):
            tour([(.13,0),(.16,.08),(.1,.16),(.1,1.2),(.16,1.3),(.16,1.45)],q,(k*1.4,s*1.5,.58),7)
    for k in range(-3,3):bloc(1.05,.1,1.15,q,(k*1.4+.7,-1.48,.72),arete=.1)
    z=2.5;coussin(1.5,1.6,.5,p,(-3.7,0,z+.2),plis=.03,n=3);sphere(.52,p,(-3.4,0,z+.72),(1.15,.9,.95),seg=12);bloc(.1,.62,.1,M['trou'],(-3.35,0,z+1.18),(0,-10,0),.02);bloc(.7,.12,.12,q,(-3.2,0,z+1.12),(0,6,0),.03)
    sphere(.95,p,(-2.0,0,z+.42),(1.35,1.05,.72),seg=14);sphere(.8,p,(-.8,0,z+.35),(1.2,.95,.62),seg=12);bloc(.9,1.7,.3,q,(-.35,0,z+.35),arete=.1)
    for s in(-1,1):
        sphere(.42,p,(-2.55,s*1.0,z+.42),(1.1,1,1),seg=9);tube([(-2.5,s*1.1,z+.4),(-1.4,s*1.15,z+.4),(-.95,s*.5,z+.95),(-.9,s*.12,z+1.05)],[.3,.27,.22,.2],p,8)
        tube([(-.2,s*.42,z+.4),(1.2,s*.46,z+.42),(2.5,s*.42,z+.36),(3.7,s*.4,z+.3)],[.46,.4,.33,.26],p,9);sphere(.36,q,(1.75,s*.45,z+.5),(1,1,.9),seg=8);tube([(3.7,s*.4,z+.2),(4.0,s*.42,z+.55),(4.1,s*.46,z+.95)],[.27,.24,.12],p,7)
    bloc(5.0,.34,.1,q,(1.4,0,z+1.0),(0,4,0),.04);bloc(.2,1.4,.18,q,(-1.15,0,z+1.18),arete=.05);tube([(-1.15,0,z+1.26),(-2.0,0,z+1.3)],.1,q,7);sphere(.18,q,(-2.1,0,z+1.3),seg=7)
def coque(profil_,mat,a,b,ech=(1,1),seg=14): # une plaque d'armure : un profil tourné, aplati, tendu du point a au point b
    a,b=Vector(a),Vector(b);d=b-a;L=d.length;o=tour([(r,h*L) for r,h in profil_],mat,(0,0,0),seg)
    for v in o.data.vertices:v.co.x*=ech[0];v.co.y*=ech[1]
    o.matrix_world=Matrix.Translation(a)@Vector((0,0,1)).rotation_difference(d.normalized()).to_matrix().to_4x4();return o
def armure(M): # une vraie armure de plates du XVe siècle, vide, debout sur son socle, les mains sur le pommeau. Rien du monstre : de l'acier, du laiton, du cuir.
    A_=matiere('acier','metal',lin(104,108,114),lin(188,192,198),.38,1);B_=matiere('acier2','metal',lin(78,82,88),lin(146,150,158),.42,1);l=M['laiton'];c=M['cuir'];t=M['trou'];n=M['noyer']
    bloc(2.9,2.7,.3,n,(0,0,0),arete=.06);bloc(2.55,2.35,.16,n,(0,0,.3),arete=.05);bloc(1.1,.05,.2,l,(0,-1.38,.06),arete=.02);z0=.46
    for s in(-1,1):
        x=s*.56
        for k in range(4):sphere(.27-.035*k,(A_,B_)[k%2],(x+s*.05*k,-.1-.2*k,z0+.14-.015*k),(1,1.15,.62),seg=9) # le soleret, en lames
        coque([(.2,0),(.19,.12),(.27,.5),(.31,.68),(.25,.94),(.24,1)],A_,(x,.06,z0+.12),(x,.02,z0+1.62),(1,1.12)) # la grève
        for k,r in enumerate((.27,.34,.27)):coque([(r*.86,0),(r,.35),(r*.92,1)],(B_,A_,B_)[k],(x,-.02,z0+1.52+k*.16),(x,-.02,z0+1.74+k*.16),(1,1.1)) # la genouillère
        sphere(.21,A_,(x+s*.3,-.02,z0+1.8),(.34,1.2,1.25),seg=8);coque([(.3,0),(.36,.3),(.43,.75),(.42,1)],A_,(x,.02,z0+1.98),(x*1.02,.04,z0+3.06),(1,1.08));bloc(.05,.05,.95,A_,(x,-.42,z0+2.02),(-4,0,0),.02)
        bloc(.5,.05,.09,c,(x,.42,z0+2.5),arete=.02)
    for k in range(5):coque([(.98-.07*k,0),(.9-.07*k,1)],(A_,B_)[k%2],(0,.02,z0+2.72+k*.17),(0,.02,z0+2.94+k*.17),(1,.74),18) # la braconnière
    for s in(-1,1):
        for k in range(3):bloc(.62-.05*k,.07,.3,(A_,B_)[k%2],(s*.5,-.72-.03*k,z0+2.62-.2*k),(-7,0,s*5),.05) # les tassettes
    bloc(1.5,.06,.13,c,(0,-.52,z0+3.5),arete=.03);bloc(.24,.08,.22,l,(0,-.56,z0+3.46),arete=.03)
    coque([(.62,0),(.72,.12),(.95,.45),(1.0,.62),(.86,.84),(.55,.97),(.4,1)],A_,(0,.03,z0+3.5),(0,.03,z0+5.28),(1,.7),20) # le plastron
    coque([(.64,0),(.76,.2),(.8,.62),(.3,1)],B_,(0,-.045,z0+3.48),(0,-.075,z0+4.35),(.94,.74),18);tube([(0,.03-q*.7-.005,z0+3.5+h_*1.78) for h_,q in((.1,.76),(.25,.84),(.45,.95),(.62,1.0),(.74,.95),(.86,.83))],.032,A_,6) # la pansière, l'arête
    for x in range(-3,4):sphere(.035,l,(x*.17,-.7+abs(x)*.045,z0+4.72+abs(x)*.02),seg=6)
    for k,r in enumerate((.46,.4,.36)):coque([(r*1.08,0),(r,.6),(r*.98,1)],(B_,A_,B_)[k],(0,.02,z0+5.12+k*.13),(0,.0,z0+5.32+k*.13),(1,.95)) # le gorgerin
    E=lambda s:(s*1.12,.05,z0+4.92);K=lambda s:(s*1.32,-.34,z0+3.86);P=lambda s,h=0:(s*.2,-1.06,z0+3.42+h)
    for s in(-1,1):
        e,k,p=E(s),K(s),P(s,.0 if s<0 else .24)
        coque([(.2,0),(.25,.25),(.24,.8),(.2,1)],B_,(e[0],e[1],e[2]-.05),(k[0],k[1],k[2]+.1),(1,1),10) # le canon du bras
        sphere(.46,A_,(s*1.08,.03,z0+4.98),(.95,1.02,.8),seg=12)
        for q in range(3):sphere(.42-.05*q,(B_,A_)[q%2],(s*(1.16+.05*q),-.01-.05*q,z0+4.78-.17*q),(.9,.98,.42),(0,s*(18+7*q),0),10) # la spalière, en écailles
        tube([(s*.78,-.42,z0+4.98),(s*1.0,-.5,z0+5.12),(s*1.28,-.4,z0+5.12)],.04,l,6);sphere(.075,l,(s*1.1,-.42,z0+5.0),(1,.5,1),seg=7)
        sphere(.27,A_,k,(1,1.05,1),seg=9);sphere(.24,B_,(k[0]+s*.2,k[1]+.02,k[2]),(.35,1.25,1.25),seg=8) # la cubitière
        d=[k[i]+(p[i]-k[i])*.62 for i in range(3)];coque([(.2,0),(.25,.3),(.2,.85),(.19,1)],A_,k,d,(1,1),10);w=[k[i]+(p[i]-k[i])*.97 for i in range(3)];coque([(.31,0),(.24,.4),(.19,.75),(.21,1)],B_,d,w,(1,1),10) # l'avant-bras, le gantelet
        sphere(.21,A_,p,(1,1.1,.86),seg=8)
        for q in range(4):sphere(.075,B_,(p[0]-s*(.02+.0*q)+(q-1.5)*.095,p[1]-.19,p[2]-.02),(.9,1.2,1.5),seg=6)
    bloc(.34,.075,2.72,A_,(0,-1.1,z0+.02),arete=.03);bloc(.1,.095,2.2,B_,(0,-1.1,z0+.5),arete=.02);bloc(1.5,.15,.15,l,(0,-1.1,z0+2.72),arete=.05,seg=2) # l'épée, pointe au socle
    for s in(-1,1):sphere(.1,l,(s*.76,-1.1,z0+2.8),seg=7)
    tour([(.075,0),(.09,.5),(.07,1)],c,(0,-1.1,z0+2.86),8);sphere(.15,l,(0,-1.1,z0+3.92),(1,.8,1),seg=9)
    h=z0+5.86;sphere(.52,A_,(0,.03,h),(.9,1.08,1.02),seg=16);coque([(.46,0),(.5,.3),(.46,1)],B_,(0,.02,h-.52),(0,.02,h-.12),(.92,1.05),14) # l'armet
    coque([(.47,0),(.44,.3),(.3,.62),(.13,.9),(.05,1)],A_,(0,-.12,h-.16),(0,-.86,h-.22),(.92,.86),14) # la visière en bec
    arcs=lambda z,e,q:[(math.sin(math.radians(a))*.47*e,.03-math.cos(math.radians(a))*.565*e,h+z) for a in range(-q,q+1,12)]
    tube(arcs(.15,.985,60),.036,t,6);tube(arcs(.215,.985,72),.034,B_,6);tube(arcs(.09,1.0,72),.03,B_,6) # la fente : du noir, aucun regard
    for q in range(6):sphere(.028,t,(.13+q%3*.075,-.63+q%3*.05,h-.18-q//3*.09),seg=5)
    tube([(0,.03-math.cos(math.radians(a))*.56,h+math.sin(math.radians(a))*.53) for a in range(40,166,14)],.045,A_,6)
    for s in(-1,1):tour([(.09,0),(.09,.05),(.05,.08)],l,(s*.46,.02,h+.02),8,(0,s*90,0))
def chevet_pierre(M):
    p=M['roc'];q=M['roc2'];bloc(1.9,1.7,.3,q,(0,0,0),arete=.06);bloc(1.6,1.4,1.4,p,(0,0,.3),arete=.05);bloc(1.9,1.7,.28,q,(0,0,1.7),arete=.08,seg=2);bloc(.9,.1,.9,q,(0,-.7,.55),arete=.08);crane(M,-.32,.05,1.88,.95,-18);cierge(M,.58,-.25,1.98,.85);cierge(M,.45,.4,1.98,.5,.17)
def colonnette(M): # bout de colonne et ses cierges
    p=M['roc'];q=M['roc2'];tour([(1.1,0),(1.1,.28),(.95,.36),(.98,.5),(.76,.62),(.7,1.4),(.78,1.6),(.92,1.72),(1.05,1.86),(1.12,1.95),(1.12,2.2),(1.0,2.26)],p,(0,0,0),16)
    cierge(M,-.6,-.3,2.26,.6);cierge(M,.6,-.4,2.26,.9);cierge(M,0,.4,2.26,1.3,.2);cierge(M,.45,.35,2.26,.4)
def candelabre(M):
    f=M['fer']
    for k in range(3):a=k*2.094+.5;tube([(0,0,.8),(math.cos(a)*.5,math.sin(a)*.45,.6),(math.cos(a)*.95,math.sin(a)*.75,.1)],[.09,.08,.1],f,6)
    tour([(.1,.5),(.16,.8),(.07,1.0),(.07,2.4),(.18,2.55),(.07,2.7),(.07,4.3),(.2,4.45),(.08,4.6),(.08,5.1),(.3,5.2),(.34,5.3)],f,(0,0,0),10);cierge(M,0,0,5.3,.95,.17)
    for x in(-1,1):tube([(0,0,3.9),(x*.6,0,3.8),(x*1.2,0,4.1),(x*1.3,0,4.6)],[.07,.06,.06,.07],f,6);tour([(.08,0),(.28,.1),(.32,.2)],f,(x*1.3,0,4.55),10);cierge(M,x*1.3,0,4.75,.8)
def balustrade(M): # une travée de 5,1 : le dessous à 0, la main courante à 3,1
    p=M['roc'];q=M['roc2'];bloc(5.1,.85,.4,p,(0,0,0),arete=.06);bloc(5.1,.7,.12,q,(0,0,.4),arete=.03);bloc(5.1,.9,.32,p,(0,0,2.75),arete=.08,seg=2);bloc(5.1,.66,.14,q,(0,0,2.62),arete=.03)
    for k in(-1,0,1):tour([(.26,0),(.26,.14),(.14,.24),(.3,.7),(.28,.95),(.13,1.6),(.2,1.72),(.14,1.8),(.26,1.95),(.26,2.12)],p,(k*1.7,0,.5),9)
    for k in(-1,1):
        x=k*.85;tour([(.2,0),(.2,.14),(.11,.24),(.2,.7),(.11,1.6),(.2,1.95),(.2,2.12)],q,(x,0,.5),7)
def arc(M): # l'arc brisé de la nef, d'une colonne à l'autre : 24,6 de large, la clef à 0, les pieds à -5
    p=M['roc'];q=M['roc2'];n=11
    def courbe(t):x=12.3*(1-t);return x,-5.4*(x/12.3)**2.4
    for s in(-1,1):
        for k in range(n):
            (x1,z1),(x2,z2)=courbe(k/n),courbe((k+1)/n);d=math.degrees(math.atan2(z2-z1,x1-x2));L=math.hypot(x2-x1,z2-z1)
            o=bloc(L+.05,1.25,.95,p if k%2 else q,(0,0,0),(0,s*d,0),.07);o.location=(s*(x1+x2)/2,0,(z1+z2)/2-.5);o=bloc(L+.08,.7,.3,q,(0,0,0),(0,s*d,0),.05);o.location=(s*(x1+x2)/2,0,(z1+z2)/2-1.1)
    bloc(1.3,1.5,1.7,q,(0,0,-1.55),arete=.12,seg=2);tour([(.5,0),(.55,.1),(.3,.2)],p,(0,-.74,-.8),12,(90,0,0))
# ---- Backrooms
def classeur(M):
    g=M['tole']
    for x in(-1,1):
        bloc(1.82,2.0,3.2,g,(x*.94,.05,.05),arete=.04)
        for k in range(3):bloc(1.66,.12,.98,g,(x*.94,-.98,.14+k*1.03),arete=.05);bloc(.6,.12,.1,M['gris'],(x*.94,-1.08,.42+k*1.03),arete=.03);bloc(.5,.04,.24,M['papier'],(x*.94,-1.05,.72+k*1.03),arete=.0)
    bloc(1.1,.8,.1,M['papier'],(-.8,-.1,3.25),(0,0,17),.02);bloc(1.0,.75,.06,M['papier'],(-.75,-.1,3.35),(0,0,-8),.02)
def table_reunion(M):
    t=M['strat'];g=M['gris']
    for y in(-1,1):
        bloc(6,4.55,.24,t,(0,y*2.3,3.05),arete=.05,seg=2);bloc(5.2,.14,.3,g,(0,y*3.9,2.76),arete=.03)
        for x in(-1,1):tube([(x*2.6,y*4.2,0),(x*2.6,y*4.2,2.9)],.11,g,8);tube([(x*2.6,y*.5,0),(x*2.6,y*.5,2.9)],.11,g,8);tour([(.2,0),(.2,.08),(.12,.12)],M['noir'],(x*2.6,y*4.2,0),8)
    bloc(1.0,1.3,.02,M['papier'],(-1.2,-2.5,3.29),(0,0,12),0);bloc(1.0,1.3,.02,M['papier'],(1.4,1.6,3.29),(0,0,-24),0);tour([(.26,0),(.2,.2),(.24,.7),(.2,.66)],M['email'],(1.6,-1.2,3.29),12)
    bloc(1.2,1.0,.24,M['noir'],(0,.2,3.29),arete=.07);bloc(.9,.24,.16,M['noir'],(0,.45,3.55),arete=.06)
def fontaine(M):
    g=M['email'];bloc(1.9,1.7,4.4,g,(0,0,0),arete=.12,seg=2);bloc(1.4,.1,1.3,M['gris'],(0,-.84,2.5),arete=.06);bloc(1.3,.4,.1,M['gris'],(0,-.95,2.45),arete=.03);bloc(1.5,.06,1.7,g,(0,-.86,.35),arete=.06)
    for x in(-1,1):tour([(.08,0),(.08,.24)],M['nuit'] if x<0 else M['velours'],(x*.32,-.86,3.4),8,(90,0,0));bloc(.14,.14,.22,M['noir'],(x*.32,-1.04,3.2),arete=.02)
    tour([(.7,0),(.6,.14),(.4,.25),(.42,.4),(.82,.75),(.86,.9),(.82,1.0),(.86,1.1),(.86,2.0),(.82,2.1),(.86,2.2),(.8,2.45),(.2,2.52)],M['eau'],(0,.05,4.35),16)
# ---- la camionnette, dans les axes du convoi : x, hauteur, z (l'avant vers -z). Trois morceaux : la mécanique et le bois, la tôle peinte (claire, le jeu la teinte), un battant arrière.
def W(x,h,z):return(-x,z,h)
def profil(pts,l,mat,arete=.12,seg=2): # une silhouette (z, hauteur) tirée sur toute la largeur
    bm=bmesh.new();A_=[bm.verts.new((-l/2,z,h)) for z,h in pts];B_=[bm.verts.new((l/2,z,h)) for z,h in pts];bm.faces.new(A_);bm.faces.new(B_[::-1])
    for k in range(len(pts)):bm.faces.new((A_[k],B_[k],B_[(k+1)%len(pts)],A_[(k+1)%len(pts)]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bmesh.ops.bevel(bm,geom=bm.edges[:],offset=arete,segments=seg,profile=.6,affect='EDGES');me=bpy.data.meshes.new('f');bm.to_mesh(me);bm.free();return ajoute(me,mat,(0,0,0),(0,0,0),1)
def van_corps(M):
    n=M['noir'];f=M['fer'];g=M['gris'];ro=M['rouille'];b=M['noyer'];gomme=matiere('gomme','cuir',lin(16,16,17),lin(34,33,33),.92)
    bloc(5.6,11.2,.5,ro,W(0,1.1,0),arete=.08)
    for x in(-1,1):bloc(.35,11.4,.3,n,W(x*3.05,1.45,0),arete=.08)
    for k in range(6):bloc(1.0,7.5,.14,b,W((k-2.5)*1.02,1.82,1.95),arete=.025)
    for z in(-3.6,3.4):
        for x in(-1,1):
            tour([(.62,-.44),(1.12,-.42),(1.26,-.3),(1.3,-.12),(1.3,.12),(1.26,.3),(1.12,.42),(.8,.44),(.76,.3),(.3,.26),(.28,.42),(.05,.46)],gomme if 0 else gomme,W(x*2.92,1.3,z),20,(0,-x*90,0));tour([(.76,.28),(.74,.36),(.5,.3),(.3,.34),(.28,.46),(.08,.5)],g,W(x*2.93,1.3,z),14,(0,-x*90,0))
            for k in range(5):a=k*1.257;tour([(.06,0),(.06,.08)],f,W(x*3.22,1.3+math.sin(a)*.42,z+math.cos(a)*.42),6,(0,-x*90,0))
    for z,h in((-6.0,.62),(6.0,.5)):bloc(6.8,.45,h,g,W(0,1.32,z),arete=.14,seg=2)
    for k in range(7):bloc(3.5,.12,.09,g,W(0,2.16+k*.2,-5.92),arete=.03)
    bloc(3.8,.1,1.6,n,W(0,2.05,-5.86),arete=.04)
    for x in(-1,1):
        bloc(1.3,.2,1.1,g,W(x*2.4,2.42,-5.8),arete=.12,seg=2);bloc(.7,.2,.26,M['or_'],W(x*2.4,1.98,-5.88),arete=.06);bloc(.5,.12,1.45,n,W(x*3.0,2.3,5.8),arete=.06)
        tube([W(x*3.15,4.6,-4.35),W(x*3.6,4.7,-4.4),W(x*3.72,4.75,-4.4)],.05,n,6);bloc(.14,.62,1.05,n,W(x*3.8,4.35,-4.42),arete=.06,seg=2);bloc(.03,.48,.85,M['verre'],W(x*3.8,4.45,-4.1),arete=0)
        bloc(.1,.6,.14,g,W(x*3.26,3.85,-2.55),arete=.04);bloc(.5,3.3,.16,n,W(x*3.15,1.55,-.1),arete=.05)
        for z in(-1.6,.4,2.4,4.4):tube([W(x*2.75,7.3,z),W(x*2.75,7.75,z)],.05,n,5)
        tube([W(x*2.95,7.75,-1.7),W(x*2.95,7.75,5.3)],.07,n,6)
    for k in range(5):tube([W(-2.95,7.72,-1.6+k*1.7),W(2.95,7.72,-1.6+k*1.7)],.06,n,6)
    bloc(1.7,.08,.55,M['email'],W(0,1.36,-6.24),arete=.04);bloc(1.7,.08,.55,M['email'],W(0,1.32,6.27),arete=.04);tube([W(2.2,1.1,4.8),W(2.2,1.1,6.5)],.17,ro,8)
    coussin(3.7,5.2,1.25,M['toile'],W(-.9,8.3,1.6),(0,0,4),gonfle=.3,plis=.2,n=6)
    for z in(.3,2.9):tube([W(-2.75,7.75,z),W(-2.4,8.6,z),W(-.9,8.98,z),W(.6,8.6,z),W(.95,7.75,z)],.06,M['velours'],5)
    bloc(1.5,1.6,1.25,M['chene'],W(1.9,7.78,0),(0,0,12),.04)
    for h in(.12,.98):bloc(1.58,1.68,.14,b,W(1.9,7.78+h,0),(0,0,12),.03)
    tube([W(1.5,7.85,3.4),W(2.3,8.35,5.0)],.1,b,7);bloc(1.2,.12,1.2,b,W(1.9,7.8,2.4),(0,0,20),.04)
    bloc(5.8,1.2,.9,n,W(0,3.6,-4.1),(12,0,0),.2,2);tour([(.62,-.05),(.68,0),(.62,.05),(.56,0)],n,W(-1.5,4.5,-3.75),16,(-40,0,0))
    for x in(-1.5,1.5):coussin(2.2,1.6,.5,M['cuir'],W(x,2.6 if 0 else 3.0,-2.95),plis=.05,n=3) if 0 else None
def van_peint(M):
    p=matiere('peint','cuir',lin(172,170,164),lin(226,224,218),.42,0,.35);q=matiere('peint2','cuir',lin(120,118,112),lin(168,166,160),.5,0,.35)
    # la cabine : deux joues, une calandre, un capot ; l'intérieur reste creux pour le chauffeur
    for x in(-1,1):
        o=profil([(-2.05,1.7),(-2.3,1.7),(-2.45,2.55),(-3.0,2.95),(-3.6,3.05),(-4.2,2.95),(-4.75,2.55),(-4.9,1.75),(-5.85,1.75),(-5.88,3.75),(-5.4,4.1),(-2.05,4.25)],.3,p,.06);o.location.x=-x*3.1
        tube([W(x*3.0,4.15,-4.62),W(x*2.95,6.75,-4.35)],.17,p,8);tube([W(x*3.0,4.2,-2.1),W(x*3.0,6.8,-2.1)],.16,p,6)
        for z in(-3.6,3.4):tube([W(x*3.22,1.45+math.sin(a)*1.6,z+math.cos(a)*1.62) for a in[math.pi*k/9 for k in range(10)]],.17,q,6)
        # la caisse : tôle nervurée
        bloc(.26,7.8,5.35,p,W(x*3.17,1.75,1.9),arete=.08,seg=2)
        for k in range(8):bloc(.1,.34,3.1,p,W(x*3.32,3.75,-1.45+k*.95),arete=.045)
        for h in(3.45,6.95):bloc(.14,7.7,.18,q,W(x*3.31,h,1.9),arete=.05)
        bloc(.1,2.3,.08,q,W(x*3.26,3.55,-3.3),arete=.03)
    profil([(-5.9,1.75),(-5.95,3.6),(-5.7,3.98),(-5.45,3.9),(-5.6,1.75)],6.3,p,.08);profil([(-5.75,3.75),(-5.3,4.18),(-4.45,4.36),(-4.45,4.16),(-5.25,3.95),(-5.65,3.6)],6.3,p,.05)
    profil([(-4.75,6.7),(-4.6,6.95),(-2.0,7.05),(-2.0,6.75)],6.4,p,.08);bloc(6.3,.22,5.3,q,W(0,1.75,-1.62),arete=.04)
    for x in(-1,1):bloc(.75,3.0,.95,q,W(x*2.7,1.85,3.4),arete=.12,seg=2)
    bloc(6.65,7.9,.3,p,W(0,7.05,1.9),arete=.12,seg=2)
    for k in range(4):bloc(6.4,.2,.07,q,W(0,7.33,-1+k*1.95),arete=.03)
    bloc(6.4,.16,.24,q,W(0,6.78,5.75),arete=.04)
def van_battant(M): # charnière à x = 0, il s'étend vers +x
    p=matiere('peint','cuir',lin(172,170,164),lin(226,224,218),.42,0,.35);q=matiere('peint2','cuir',lin(120,118,112),lin(168,166,160),.5,0,.35);bloc(3.05,.2,5.1,p,(1.55,0,0),arete=.06,seg=2)
    for y in(-1,1):
        for h,t in((.3,2.0),(2.75,2.0)):panneau(2.5,t,p,(1.55,y*.1,h),.2,.08,0 if y<0 else 180)
    for h in(.7,4.2):tour([(.12,0),(.12,.5)],M['fer'],(.02,0,h),8);bloc(.8,.08,.16,M['fer'],(.4,-.12,h+.16),arete=.03)
    tube([(2.75,-.18,1.6),(2.75,-.18,3.6)],.05,M['fer'],6);bloc(.2,.16,.3,M['fer'],(2.75,-.14,2.45),arete=.04)
def casier(M): # des vestiaires de bureau : la cachette des Backrooms
    g=M['tole'];n=M['gris'];bloc(4.6,3.0,.35,M['noir'],(0,.05,0),arete=.03);bloc(4.6,3.05,8.35,g,(0,.05,.35),arete=.05);bloc(4.7,3.2,.14,n,(0,.03,8.7),arete=.04)
    for k in(-1,0,1):
        x=k*1.5;bloc(1.42,.12,7.9,g,(x,-1.52,.6),arete=.05);bloc(1.16,.05,7.4,g,(x,-1.58,.85),arete=.03)
        for z in(1.3,1.55,1.8,6.9,7.15,7.4):bloc(.8,.05,.09,M['trou'],(x,-1.6,z),arete=.0);bloc(.84,.08,.06,g,(x,-1.62,z+.1),(24,0,0),0)
        bloc(.16,.14,.6,M['fer'],(x+.48,-1.62,4.2),arete=.04);bloc(.44,.03,.22,M['papier'],(x,-1.61,6.2),arete=0)
    bloc(1.5,1.2,.8,matiere('carton','papier',lin(120,92,58),lin(158,126,84),.9),(-1.1,.2,8.84),(0,0,14),.03)
# ---- le cœur des pièces : ce qu'on contourne, et derrière quoi on se cache
def surface(f,nu,nv,mat,ferme=False,ep=.03): # une étoffe : f(u,v) -> point, u et v de 0 à 1 ; deux faces, un peu d'épaisseur
    bm=bmesh.new();G=[[bm.verts.new(f(i/(nu if ferme else nu-1),j/(nv-1))) for j in range(nv)] for i in range(nu)]
    for i in range(nu if ferme else nu-1):
        for j in range(nv-1):bm.faces.new((G[i][j],G[(i+1)%nu][j],G[(i+1)%nu][j+1],G[i][j+1]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bmesh.ops.solidify(bm,geom=bm.faces[:]+bm.edges[:]+bm.verts[:],thickness=ep);me=bpy.data.meshes.new('e');bm.to_mesh(me);bm.free();return ajoute(me,mat,(0,0,0),(0,0,0),2)
def decoupe(pts,ep,mat,loc=(0,0,0),rot=(0,0,0),arete=.02): # une silhouette (x, z) découpée dans une plaque
    bm=bmesh.new();a=[bm.verts.new((x,-ep/2,z)) for x,z in pts];b=[bm.verts.new((x,ep/2,z)) for x,z in pts];bm.faces.new(a);bm.faces.new(b[::-1])
    for i in range(len(pts)):j=(i+1)%len(pts);bm.faces.new((a[j],a[i],b[i],b[j]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('d');bm.to_mesh(me);bm.free();return ajoute(me,mat,loc,rot)
def linge(M):return matiere('drap','tissu',lin(172,164,146),lin(222,216,200),.95),matiere('drap2','tissu',lin(128,120,108),lin(178,168,150),.95)
def draps(M): # deux draps sur une corde, entre deux poteaux : 7 de long, 7,4 de haut
    a,b=linge(M);n=M['chene']
    for x in(-1,1):
        bloc(.3,.3,7.3,n,(x*3.35,0,0),arete=.05);bloc(.26,1.7,.24,n,(x*3.35,0,6.75),arete=.05);bloc(.34,1.5,.22,n,(x*3.35,0,0),arete=.05)
        for y in(-1,1):bloc(.16,.16,.95,n,(x*3.35,y*.32,6.0),(-y*38,0,0),.03)
    for y in(-.6,.6):tube([(-3.35,y,6.98),(-1.2,y,6.86),(1.2,y,6.86),(3.35,y,6.98)],.035,M['cuir'],5)
    for k,(x0,l,y0,m,bas) in enumerate(((-3.05,3.3,-.6,a,.75),(.45,2.6,-.6,b,1.5),(-2.6,2.5,.6,b,1.15),(.1,3.0,.6,a,.6))):
        def f(u,v,x0=x0,l=l,y0=y0,bas=bas,k=k):
            z=6.86-(6.86-bas)*v;p=.05+.13*v;return Vector((x0+u*l+.05*math.sin(v*7+k),y0+p*math.sin(u*17+k*2)+.08*math.sin(u*6+v*2.5+k)*v,z+.07*math.sin(u*9+k)*v))
        surface(f,18,9,m)
        for q in range(3):bloc(.09,.16,.3,M['noyer'],(x0+l*(.12+.38*q),y0,6.74),arete=.015)
def paravent(M): # trois panneaux de cuir peint, pliés en zigzag
    n=M['noyer'];c=matiere('cuirpeint','cuir',lin(38,44,34),lin(84,88,62),.6)
    for k,(x,g) in enumerate(((-1.92,24),(0,-24),(1.92,24))):
        a=math.radians(g);P=lambda u,v,z:(x+u*math.cos(a)-v*math.sin(a),u*math.sin(a)+v*math.cos(a),z)
        for q in(-1,1):bloc(.2,.2,6.7,n,P(q*.98,0,.0),(0,0,g),.04);sphere(.13,M['laiton'],P(q*.98,0,6.76),seg=7)
        for z,h in((.45,.22),(2.35,.16),(6.2,.3)):bloc(1.8,.16,h,n,P(0,0,z),(0,0,g),.03)
        bloc(1.8,.07,1.72,n,P(0,0,.66),(0,0,g),.02);bloc(1.8,.06,3.72,c,P(0,0,2.5),(0,0,g),.01)
        for z in(2.62,6.02):bloc(1.55,.1,.05,M['or_'],P(0,0,z),(0,0,g),.01)
        for q in(-1,1):bloc(.05,.1,3.42,M['or_'],P(q*.76,0,2.62),(0,0,g),.01)
        for s in(-1,1): # une branche et ses feuilles, à l'or passé
            tube([P(-.1,s*.05,2.8),P(.18,s*.05,3.6),P(-.12,s*.05,4.5),P(.2,s*.05,5.5)],.03,M['or_'],4)
            for q in range(5):sphere(.15,M['or_'],P((-.24,.36)[q%2]+.05*k,s*.05,3.1+q*.5),(1.3,.18,.6),(0,(40,-40)[q%2],g),6)
def rideau_bain(M): # un tub sur pattes, le rideau tiré tout autour. Il y a peut-être quelqu'un.
    a,b=linge(M);e=M['email'];f=M['fer']
    sphere(1,e,(0,0,1.25),(2.55,1.45,.85),seg=16)
    for x in(-1,1):
        for y in(-1,1):tube([(x*1.7,y*.8,.75),(x*1.95,y*1.0,.4),(x*1.9,y*1.0,.1)],[.16,.12,.14],M['laiton'],6);sphere(.17,M['laiton'],(x*1.95,y*1.08,.12),(1.1,1.2,.7),seg=6)
    def r(u,v):
        t=u*2*math.pi;k=1+(.035+.03*v)*math.sin(t*19)+.02*math.sin(t*5+v*3);return Vector((math.cos(t)*2.95*k,math.sin(t)*1.85*k,7.35-6.55*v+.06*math.sin(t*7)*v))
    surface(r,96,7,a,True);tube([(math.cos(t*math.pi/12)*2.95,math.sin(t*math.pi/12)*1.85,7.45) for t in range(25)],.07,M['laiton'],5)
    for x in(-1,1):tube([(x*2.95,0,7.45),(x*2.95,0,12)],.05,M['laiton'],5)
    for k in range(18):t=k*math.pi/9;sphere(.09,M['laiton'],(math.cos(t)*2.95,math.sin(t)*1.85,7.4),(.4,.4,1),seg=5)
def batterie(M): # les cuivres pendus au plafond : le cadre à 3, les chaînes montent à 5,4
    f=M['fer'];c=matiere('cuivre','metal',lin(112,56,34),lin(198,116,72),.34,1);R=[(-2.8,-1.1,3),(2.8,-1.1,3),(2.8,1.1,3),(-2.8,1.1,3),(-2.8,-1.1,3)]
    for a,b in zip(R,R[1:]):tube([a,b],.075,f,6)
    for x in(-1.4,0,1.4):tube([(x,-1.1,3),(x,1.1,3)],.05,f,5)
    for x in(-1,1):
        for y in(-1,1):tube([(x*2.8,y*1.1,3),(x*1.6,y*.3,5.4)],.045,f,5)
    r=random.Random(4)
    for k in range(9):
        x=-2.5+k*.62;y=(-1.1,1.1,0)[k%3] if k%3<2 else 0;l=.35+r.random()*.35;z=3-l;tube([(x,y,3.02),(x+.05,y,2.9),(x,y,z)],.03,f,4)
        if k%3==0: # une casserole, la queue en haut
            bloc(.11,.05,.95,c,(x,y,z-.9),arete=.02);tour([(.02,0),(.42,.02),(.46,.4),(.5,.42),(.44,.44),(.4,.06),(.02,.05)],c,(x,y+.22,z-1.32),12,(90,0,r.uniform(-20,20)))
        elif k%3==1: # une poêle
            bloc(.1,.05,1.05,f,(x,y,z-1.0),arete=.02);tour([(.02,0),(.5,.01),(.62,.13),(.58,.14),(.48,.05),(.02,.04)],f,(x,y+.07,z-1.55),14,(90,0,r.uniform(-25,25)))
        else: # une louche
            tube([(x,y,z),(x,y,z-1.0),(x+.04,y-.05,z-1.15)],.03,c,5);sphere(.2,c,(x+.04,y-.14,z-1.24),(1,1,.75),seg=8)
def ratelier(M): # des armes d'hast et deux épées, debout dans leur râtelier ; un écu contre le pied
    n=M['noyer'];a=matiere('acier','metal',lin(104,108,114),lin(188,192,198),.38,1);h=M['chene'];l=M['laiton']
    for x in(-1,1):bloc(.36,1.5,.3,n,(x*2.9,0,0),arete=.05);bloc(.3,.34,5.6,n,(x*2.9,.1,.3),arete=.05);tour([(.12,0),(.2,.12),(.05,.34)],l,(x*2.9,.1,5.9),8)
    for z in(1.0,5.2):bloc(5.7,.3,.3,n,(0,.1,z),arete=.05)
    bloc(5.6,1.1,.16,n,(0,0,.3),arete=.03)
    for k,x in enumerate((-2.3,-1.15,0,1.15,2.3)):
        if k in(1,3):
            bloc(.32,.07,3.4,a,(x,-.16,1.1),arete=.03);bloc(1.15,.13,.13,l,(x,-.16,4.5),arete=.04);tour([(.07,0),(.08,.4),(.07,.8)],M['cuir'],(x,-.16,4.62),7);sphere(.13,l,(x,-.16,5.5),(1,.8,1),seg=7);continue
        tour([(.085,0),(.08,6.9)],h,(x,-.16,.46),7);tour([(.11,0),(.1,.5),(.13,.55),(.02,1.5)],a,(x,-.16,7.2),6)
        if k!=2: # la hallebarde : la hache, le bec
            decoupe([(-.08,7.15),(-.3,7.2),(-.62,6.82),(-.86,7.1),(-.95,7.55),(-.84,8.0),(-.6,8.22),(-.36,7.92),(-.08,7.95)],.075,a,(x,-.16,0));decoupe([(.08,7.72),(.5,7.66),(.86,7.3),(.5,7.46),(.08,7.4)],.07,a,(x,-.16,0))
        else:
            for q in(-1,1):tube([(x,-.16,7.3),(x+q*.34,-.16,7.5),(x+q*.4,-.16,8.0)],[.06,.05,.01],a,5)
    c=matiere('ecu','bois',lin(40,52,78),lin(78,98,132),.6)
    ecu=[(-.9,2.0),(-.45,2.1),(0,2.04),(.45,2.1),(.9,2.0),(.88,1.2),(.72,.62),(.42,.24),(0,-.02),(-.42,.24),(-.72,.62),(-.88,1.2)]
    decoupe([(x*1.07,z*1.05-.05) for x,z in ecu],.1,a,(-1.6,-.62,.05),(-11,0,0));decoupe(ecu,.16,c,(-1.6,-.64,.08),(-11,0,0));decoupe([(-.12,1.98),(.12,1.98),(.12,.16),(-.12,.16)],.2,M['velours'],(-1.6,-.64,.08),(-11,0,0));decoupe([(-.84,1.42),(.84,1.42),(.8,1.14),(-.8,1.14)],.2,M['velours'],(-1.6,-.64,.08),(-11,0,0))
    tour([(.24,0),(.24,.05),(.1,.12),(.03,.16)],l,(-1.6,-.48,1.36),10,(101,0,0))
CHANDELLES=[(x,y,z) for s in(-1,1) for x,y,z in((s*3.1,0,1.98),(s*3.1-.62,0,1.62),(s*3.1+.62,0,1.62))]
def couvert(M): # ce qu'on pose sur la grande table : le chemin, huit assiettes, deux chandeliers. 13 de long
    a,b=linge(M);e=matiere('etain','metal',lin(84,84,84),lin(146,146,142),.4,1);l=M['laiton'];v=matiere('vin','cuir',lin(30,10,14),lin(70,20,28),.2,0,.2)
    bloc(12.6,1.5,.035,M['velours'],(0,0,0),arete=0)
    for s in(-1,1):
        x=s*3.1;tour([(.42,0),(.44,.06),(.16,.16),(.1,.5),(.17,.62),(.09,.75),(.09,1.4),(.18,1.5),(.18,1.56)],l,(x,0,.03),10)
        for q in(-1,1):tube([(x,0,1.0),(x+q*.4,0,.84),(x+q*.62,0,1.0),(x+q*.62,0,1.18)],.05,l,5);tour([(.06,0),(.17,.06),(.16,.1)],l,(x+q*.62,0,1.16),8)
        cierge(M,x,0,1.56,.46,.1)
        for q in(-1,1):cierge(M,x+q*.62,0,1.24,.42,.1)
    for k in range(4):
        for s in(-1,1):
            x=-5.1+k*3.4;y=s*1.52;tour([(.2,0),(.38,.03),(.62,.09),(.6,.11),(.36,.06),(.02,.05)],e,(x,y,.0),14);tour([(.18,0),(.2,.03),(.05,.08),(.05,.3),(.17,.42),(.2,.72),(.17,.72),(.12,.46),(.02,.4)],e,(x+.86,y-s*.35,0),9)
            for q,w in((-.78,.05),(.55,.07)):bloc(w,.72,.03,e,(x+q,y,.0),arete=.01)
    tour([(.62,0),(.66,.05),(.3,.14),(.28,.2),(.8,.42),(.84,.46),(.76,.46),(.2,.26)],e,(0,0,.03),14)
    for q in range(7):sphere(.2,v if q%2 else M['rouille'],(math.cos(q*.9)*.4*(q>0),math.sin(q*.9)*.4*(q>0),.52+(.18 if q==0 else 0)),seg=7)
    for x,s in((-1.35,1),(1.5,-1)):tour([(.2,0),(.22,.05),(.22,.7),(.08,.95),(.08,1.25),(.1,1.27)],v,(x,s*.35,.03),9)
D=dict(draps=512,paravent=512,rideau_bain=512,batterie=512,ratelier=1024,couvert=1024,casier=512,plan_travail=1024,chaise_bois=1024,table=1024,ilot=1024,bureau=1024,buffet=1024,lavabo=512,coffre_fort=512,poele=512,poste_ordi=1024,rampe_escalier=512,applique_bois=512,chevet=512,gueridon=512,ossuaire=1024,siege=1024,torche=512,lit_baldaquin=1024,gisant=1024,armure=1024,chevet_pierre=512,colonnette=512,candelabre=512,balustrade=512,arc=512,classeur=512,table_reunion=512,fontaine=512,van_corps=1024,van_peint=1024,van_battant=512)
def cuire(n):
    A.TOUS[n]=lambda M:globals()[n](plus(M));A.PETITS=(n,) if D[n]<1024 else ();A.cuire(n)
def lot():
    bpy.ops.wm.read_factory_settings(use_empty=True);R=[];sys.path.append(os.path.join(ICI,'..','sculpture'));import endroit
    for n in D:
        f=os.path.join(SORTIE,'detail',n+'.glb')
        if not os.path.exists(f):print('manque',n);continue
        av=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=f);o=[o for o in bpy.data.objects if o not in av and o.type=='MESH'][0];o.name=o.data.name=n;o.data.materials[0].name='D_'+n;c=D.get(n,1024)
        for t in o.data.materials[0].node_tree.nodes:
            if t.type=='TEX_IMAGE' and t.image and t.image.size[0]>c:t.image.scale(c,c);t.image.pack()
        k=sum(len(p.vertices)-2 for p in o.data.polygons);but=dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200).get(n)
        if but and k>but:
            bpy.context.view_layer.objects.active=o;m=o.modifiers.new('d','DECIMATE');m.ratio=but/k;m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
            if o.data.has_custom_normals:bpy.ops.mesh.customdata_custom_splitnormals_clear()
            for x in bpy.context.selected_objects:x.select_set(False)
            o.select_set(True);bpy.ops.object.shade_smooth_by_angle(angle=.7)
        P=np.array([o.matrix_world@v.co for v in o.data.vertices]);J=np.stack([P[:,0],P[:,2],-P[:,1]],1);a,b=J.min(0),J.max(0);R.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=sum(len(p.vertices)-2 for p in o.data.polygons)))
    for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):
        bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);R.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    json.dump(dict(pieces=R),open(SORTIE+'/decor.json','w'));bpy.ops.export_scene.gltf(filepath=SORTIE+'/decor.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=86,export_animations=False)
    print('retournés',endroit.retourner(SORTIE+'/decor.glb'),'LOT',len(R)-3,'objets',sum(r['tri'] for r in R),'triangles',round(os.path.getsize(SORTIE+'/decor.glb')/1e6,1),'Mo',{r['n']:r['tri'] for r in R[:-3]})
if __name__=='__main__':
    for n in sys.argv[1:]:lot() if n=='lot' else cuire(n)
