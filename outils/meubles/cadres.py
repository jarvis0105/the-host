# cadres.py nom … | lot : deux cadres par peinture, un riche (_1) et un sobre (_2), à ses proportions exactes, avec sa plaque et sa lampe de tableau → modeles/cadres/cadres.glb (Cadres3D dans Config.luau).
# Le milieu de la toile est à l'origine, l'avant regarde -Y ici et +Z dans Roblox, le mur est à y = 0. Dimensions de la toile en studs : les mêmes que CADRES dans Salon.luau (lues dans cadres.json).
import decor as D_
from decor import *
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','cadres')
TOILE=dict(nuit=(5.4,5.4/1.263),chasse=(5.4,5.4/1.216),dante=(4.0,4.0/.7975),stanczyk=(5.4,5.4/1.344),chevalier=(6.2,6.2/1.6))
def mats(M):
    M=plus(M);M.update(dore=matiere('dore','metal',lin(164,116,48),lin(202,152,70),.36,1,.5),ombre=matiere('ombre','bois',lin(26,17,11),lin(50,32,20),.6),plaque=matiere('plaque','metal',lin(140,104,48),lin(196,156,84),.3,1));M.update(ebene=matiere('ebene','bois',lin(12,10,10),lin(34,28,26),.3),clair=matiere('clair','bois',lin(120,88,54),lin(186,148,100),.55),noyer_=matiere('noyer_','bois',lin(48,28,18),lin(96,60,38),.4),creme=matiere('creme','cuir',lin(196,184,156),lin(228,218,194),.45,0,.3),bol=matiere('bol','cuir',lin(74,20,16),lin(112,36,28),.5,0,.3),vieil=matiere('vieil','metal',lin(120,84,34),lin(170,126,60),.45,1,.5),bronze=matiere('bronze','metal',lin(74,64,34),lin(120,104,58),.5,1,.5),rondin=matiere('rondin','bois',lin(62,40,24),lin(118,82,52),.75),corde=matiere('corde','tissu',lin(120,96,60),lin(166,136,92),.9));return M
def moulure(l,h,profil,mat,pas=.13,orne=None): # un profil [(écart au bord de la toile, relief)] tiré sur les quatre côtés, coins à l'onglet ; orne(côté, s, k) : relief en plus
    bm=bmesh.new();anneaux=[];P=[]
    for c,(ax,L) in enumerate((('h',l),('d',h),('b',l),('g',h))):
        n=max(8,int(L/pas))
        for i in range(n):P.append((c,-1+2*i/n,L))
    for c,t,L in P:
        r=[]
        for k,(o,z) in enumerate(profil):
            a,b=l/2+o,h/2+o;x,y=((t*a,b),(a,-t*b),(-t*a,-b),(-a,t*b))[c];z+=orne(c,t,L,o,k) if orne else 0;r.append(bm.verts.new((x,-z,y)))
        anneaux.append(r)
    for r,q in zip(anneaux,anneaux[1:]+anneaux[:1]):
        for k in range(len(profil)-1):bm.faces.new((r[k],r[k+1],q[k+1],q[k]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('m');bm.to_mesh(me);bm.free();return ajoute(me,mat,(0,0,0),(0,0,0),1)
def coquille(x,z,t,rot,mat): # une palmette : sept côtes en éventail, deux volutes
    for k in range(7):
        a=math.radians(rot+(k-3)*24);L=t*(1-.09*abs(k-3));sphere(1,mat,(x+math.sin(a)*L*.55,-.5,z+math.cos(a)*L*.55),(t*.13,.09,L*.52),(0,math.degrees(a),0),8)
    for s in(-1,1):
        a=math.radians(rot+s*104);sphere(t*.24,mat,(x+math.sin(a)*t*.5,-.48,z+math.cos(a)*t*.5),(1,.6,1),seg=8)
    sphere(t*.2,mat,(x,-.54,z),(1,.7,1),seg=8)
def rang(L,p):return max(3,round(L/p))
def marie(l,h,mat):moulure(l,h,[(-.05,.0),(-.05,.2),(.02,.24),(.12,.24),(.14,.2)],mat,.6) # contre la toile, dans tous les cadres
def perles(g,l,h,o=.12,pas=.2,z=.16):moulure(l,h,[(o,z),(o+.01,z+.11),(o+.05,z+.15),(o+.1,z+.15),(o+.14,z+.11),(o+.15,z+.04)],g,.055,lambda c,t,L,q,k:.05*abs(math.cos(t*rang(L,pas)*math.pi/2)) if 1<k<4 else 0)
def fin(M,l,h,haut=0): # la plaque et la lampe : au même endroit partout, sauf sous un fronton
    bloc(1.7,.46,.3,M['plaque'],(0,-.41,-h/2-.72),arete=.03);[sphere(.035,M['dore'],(s*.76,-.65,-h/2-.57),seg=5) for s in(-1,1)]
    for s in(-1,1):tube([(s*.5,-.1,h/2+.9+haut),(s*.5,-.35,h/2+1.25+haut),(s*.5,-1.05,h/2+1.3+haut),(s*.5,-1.3,h/2+1.12+haut)],.035,M['laiton'],6)
    r=.13;tour([(r,-l*.24),(r*1.12,-l*.24+.05),(r,-l*.24+.1),(r,l*.24-.1),(r*1.12,l*.24-.05),(r,l*.24)],M['laiton'],(0,-1.3,h/2+1.04+haut),10,(0,90,0))
def coins(l,h,f,o=.52):
    for sx in(-1,1):
        for sz in(-1,1):f(sx*(l/2+o),sz*(h/2+o),{(1,1):45,(1,-1):135,(-1,-1):225,(-1,1):315}[sx,sz])
# --- les riches
def coquilles(M,l,h): # baroque : feuilles couchées, jonc cordé, palmettes aux coins
    g=M['dore'];marie(l,h,M['ombre']);perles(g,l,h)
    def feuilles(c,t,L,o,k):
        if not 1<=k<=7:return 0
        u=(o-.27)/.42;s=abs(t)*rang(L,.46)/2;f=s-math.floor(s);return .085*math.sin(math.pi*min(max(u,0),1))*(abs(math.sin(math.pi*(f-.35*u)))**.6-.35)
    moulure(l,h,[(.26,.2),(.3,.25),(.36,.27),(.42,.3),(.48,.34),(.54,.39),(.6,.44),(.66,.48),(.7,.5)],g,.065,feuilles)
    moulure(l,h,[(.69,.44),(.71,.54),(.77,.58),(.84,.57),(.89,.5),(.9,.36),(.96,.32),(.98,.0)],g,.075,lambda c,t,L,o,k:.03*math.sin(t*rang(L,.26)*math.pi+o*9) if 1<k<4 else 0)
    coins(l,h,lambda x,z,a:coquille(x,z,.62,a,g));coquille(0,h/2+.62,.56,0,g);[coquille(s*(l/2+.6),0,.44,s*90,g) for s in(-1,1)];fin(M,l,h)
def feuille(x,z,t,rot,mat,y=-.42): # une feuille de chêne : une nervure, trois paires de lobes
    a=math.radians(rot);c,s=math.cos(a),math.sin(a);P=lambda u,v:(x+u*c+v*s,y,z-u*s+v*c);sphere(1,mat,P(0,.5*t),(.1*t,.06,.5*t),(0,rot,0),7)
    for k in range(3):
        for q in(-1,1):sphere(1,mat,P(q*.17*t,(.25+.27*k)*t),(.17*t,.05,.12*t),(0,rot+q*-38,0),6)
def chasse_(M,l,h): # pavillon de chasse : quatre rondins écorcés qui se croisent, feuilles de chêne, un bois de cerf à chaque coin du haut
    b=M['rondin'];marie(l,h,M['ombre']);G=random.Random(5)
    def rondin(a,z,L,vert,r):
        n=9;pts=[];R=[]
        for i in range(n):u=-L/2+L*i/(n-1);d=G.uniform(-.025,.025);pts.append((a+d,-.27,u) if vert else (u,-.33,z+d));R.append(r*G.uniform(.92,1.08)*(.86 if i in(0,n-1) else 1))
        tube(pts,R,b,10)
    for s in(-1,1):rondin(s*(l/2+.42),0,h+2.1,True,.31);rondin(0,s*(h/2+.42),l+2.1,False,.31)
    coins(l,h,lambda x,z,a:[tube([(x-.36*q,-.56,z-.36),(x,-.68,z),(x+.36*q,-.56,z+.36)],.05,M['corde'],6) for q in(-1,1)],.42)
    for s in(-1,1):
        x,z=s*(l/2+.5),h/2+.62;tube([(x,-.5,z),(x+s*.32,-.62,z+.3),(x+s*.42,-.66,z+.72),(x+s*.2,-.62,z+1.08)],[.1,.085,.065,.02],M['os_'],7)
        for p,q in(((x+s*.2,-.58,z+.2),(x+s*.02,-.9,z+.5)),((x+s*.4,-.65,z+.55),(x+s*.78,-.8,z+.82)),((x+s*.41,-.66,z+.78),(x+s*.66,-.7,z+1.16))):tube([p,tuple((a+b)/2+(.03 if i==2 else 0) for i,(a,b) in enumerate(zip(p,q))),q],[.06,.05,.012],M['os_'],6)
        for k in(-1,0,1):feuille(s*(l/2+.42)+k*.05,-h/2-.38,.62,s*(-40)+k*52,M['bronze'],-.62)
    fin(M,l,h)
def retable(M,l,h): # Renaissance : deux colonnes cannelées, un soubassement, un fronton cintré
    g=M['vieil'];o=M['ombre'];marie(l,h,o);perles(g,l,h,.12,.24)
    moulure(l,h,[(.26,.2),(.28,.24),(.34,.24),(.36,.2)],g,.6)
    for s in(-1,1):
        x=s*(l/2+.66);bloc(.66,.3,h+.2,o,(x,-.15,-h/2-.1),arete=.02)
        tour([(.27,0),(.27,.1),(.2,.16),(.25,.24),(.19,.3),(.185,.36),(.165,h-.5),(.2,h-.46),(.17,h-.4),(.28,h-.16),(.28,h-.06),(.24,h)],g,(x,-.42,-h/2),14)
        for k in range(5):a=math.radians(200+k*35);bloc(.035,.05,h-1.2,o,(x+math.cos(a)*.18,-.42+math.sin(a)*.18,-h/2+.55),(0,0,math.degrees(a)+90),.01)
        for k in(-1,0,1):sphere(1,g,(x+k*.14,-.66,h/2-.26),(.08,.06,.14),(0,k*24,0),7)
    W_=l/2+1.06
    for z,d,e in((h/2+.16,.72,.16),(h/2+.32,.6,.26),(h/2+.58,.82,.12)):bloc(W_*2,d,e,g if e<.2 else o,(0,-d/2,z),arete=.03)
    for z,d,e in((-h/2-.28,.72,.14),(-h/2-.98,.6,.7),(-h/2-1.1,.8,.12)):bloc(W_*2,d,e,g if e<.2 else o,(0,-d/2,z),arete=.03)
    n=22;R=lambda k,q:(math.cos(math.pi*k/n)*W_*q,-.0,h/2+.7+math.sin(math.pi*k/n)*.82*q)
    tube([(x,-.36,z) for x,_,z in(R(k,.97) for k in range(n+1))],.1,g,8);decoupe([(x,z) for x,_,z in(R(k,.95) for k in range(n+1))],.3,o,(0,-.16,0));coquille(0,h/2+.95,.62,0,g);[sphere(.17,g,(s*W_*.98,-.42,h/2+.86),seg=9) for s in(-1,1)]
    [feuille(s*1.0,h/2+.82,.5,s*58,g,-.36) for s in(-1,1)];fin(M,l,h,.62)
def ebene(M,l,h): # flamand : ébène à moulures ondées, équerres et médaillons dorés
    b,g=M['ebene'],M['dore'];marie(l,h,g);onde=lambda p,f:lambda c,t,L,o,k:f*math.sin(t*rang(L,p)*math.pi) if 1<=k<=3 else 0
    moulure(l,h,[(.13,.18),(.15,.28),(.2,.3),(.25,.28),(.27,.18)],b,.045,onde(.09,.022));moulure(l,h,[(.27,.18),(.29,.22),(.45,.3),(.62,.36),(.64,.3)],b,.5)
    moulure(l,h,[(.63,.3),(.66,.44),(.74,.5),(.82,.44),(.85,.3)],b,.05,onde(.12,.03));moulure(l,h,[(.85,.28),(.88,.36),(.94,.36),(.97,.0)],b,.5);moulure(l,h,[(.25,.2),(.26,.245),(.29,.245),(.3,.2)],g,.6)
    def equerre(x,z,a):
        bloc(.62,.1,.62,g,(x,-.4,z-.31),arete=.05);sphere(.17,b,(x,-.47,z),(1,.45,1),seg=10)
        for k in range(8):t=math.radians(k*45);sphere(.055,g,(x+math.cos(t)*.22,-.47,z+math.sin(t)*.22),seg=6)
    coins(l,h,equerre,.5);[bloc(.5,.08,.34,g,(x,-.4,z-.17),r,.05) for x,z,r in((0,h/2+.46,(0,0,0)),(l/2+.46,0,(0,90,0)),(-l/2-.46,0,(0,90,0)))];fin(M,l,h)
def rose(x,z,t,mat,y=-.5):
    sphere(.17*t,mat,(x,y-.05,z),(1,.8,1),seg=7)
    for n,r,e in((5,.2,.17),(7,.36,.18)):
        for k in range(n):a=2*math.pi*k/n+n;sphere(1,mat,(x+math.cos(a)*r*t,y+r*.12,z+math.sin(a)*r*t),(e*t,.07,.13*t),(0,-math.degrees(a)+90,0),7)
def roses(M,l,h): # une guirlande de roses et de feuilles, sur une gorge crème et or
    b,g=M['creme'],M['dore'];marie(l,h,g);perles(g,l,h,.12,.17);moulure(l,h,[(.26,.2),(.3,.2),(.38,.17),(.5,.2),(.62,.28),(.72,.38)],b,.5);moulure(l,h,[(.71,.34),(.74,.44),(.8,.47),(.86,.44),(.9,.32),(.94,.0)],g,.07,lambda c,t,L,o,k:.03*abs(math.sin(t*rang(L,.24)*math.pi/2)) if 1<=k<=3 else 0)
    coins(l,h,lambda x,z,a:[rose(x,z,.95,g),*[feuille(x,z,.66,a+q,g,-.4) for q in(180+62,180-62,20,-20)]],.5)
    for k in range(9): # la guirlande retombe au milieu de chaque grand côté
        u=(k-4)/4;x=u*l*.27;d=.12*(1-u*u)
        if k%2==0:rose(x,h/2+.5-d,.5 if k!=4 else .72,g,-.4)
        else:feuille(x,h/2+.5-d,.4,90 if u>0 else -90,g,-.34)
    [(rose(s*(l/2+.5),0,.6,g,-.4),feuille(s*(l/2+.5),.12,.55,0,g,-.34),feuille(s*(l/2+.5),-.12,.55,180,g,-.34)) for s in(-1,1)];fin(M,l,h)
# --- les sobres
def chene(M,l,h): # une planche de chêne clair, large et plate, un filet d'or
    b,g=M['clair'],M['dore'];marie(l,h,g)
    for s in(-1,1):bloc(l+1.72,.34,.74,b,(0,-.17,s*(h/2+.49)-.37),arete=.05,axe=0);bloc(.74,.3,h+.24,b,(s*(l/2+.49),-.15,-h/2-.12),arete=.05,axe=2)
    coins(l,h,lambda x,z,a:[sphere(.05,M['fer'],(x+q*.12,-.35,z+q*.12),seg=6) for q in(-1,1)],.49);fin(M,l,h)
def noyer(M,l,h): # du noyer tourné : une doucine, un rang de perles, des rosaces
    b=M['noyer_'];marie(l,h,M['dore']);perles(b,l,h,.13,.24);moulure(l,h,[(.27,.2),(.32,.24),(.42,.26),(.52,.32),(.62,.44),(.72,.5),(.82,.48),(.86,.36),(.88,.0)],b,.5)
    def rosace(x,z,a):
        bloc(.72,.44,.72,b,(x,-.27,z-.36),arete=.04)
        for k in range(8):t=math.radians(k*45);sphere(1,b,(x+math.cos(t)*.16,-.5,z+math.sin(t)*.16),(.13,.06,.065),(0,-k*45,0),7)
        sphere(.07,M['dore'],(x,-.54,z),seg=7)
    coins(l,h,rosace,.52);fin(M,l,h)
def cassetta(M,l,h): # italien : une frise rouge sombre à clous dorés, entre deux moulures d'or
    b,g=M['bol'],M['vieil'];marie(l,h,g);moulure(l,h,[(.13,.18),(.15,.3),(.21,.34),(.27,.3),(.29,.2)],g,.5);moulure(l,h,[(.28,.22),(.64,.24)],b,.5);moulure(l,h,[(.63,.2),(.65,.34),(.72,.42),(.8,.42),(.85,.3),(.89,.26),(.91,.0)],g,.5)
    for L,f in((l,lambda u,s:(u,s*(h/2+.46))),(h,lambda u,s:(s*(l/2+.46),u))):
        n=rang(L,.62)
        for s in(-1,1):
            for k in range(n+1):
                x,z=f(-L/2+L*k/n,s)
                if not(s<0 and L==l and abs(x)<1):sphere(.07,g,(x,-.24,z),(1,.6,1),seg=7)
    coins(l,h,lambda x,z,a:[feuille(x,z,.36,a+q,g,-.27) for q in(0,90,180,270)],.46);fin(M,l,h)
def ruban(M,l,h): # Louis XVI : crème, un ruban torsadé doré, un nœud au sommet
    b,g=M['creme'],M['dore'];marie(l,h,g);moulure(l,h,[(.13,.18),(.17,.24),(.3,.26),(.42,.24),(.46,.2)],b,.5);moulure(l,h,[(.45,.2),(.47,.3),(.52,.36),(.6,.36),(.65,.3),(.67,.2)],g,.05,lambda c,t,L,o,k:.05*math.sin(t*rang(L,.42)*math.pi+(o-.56)*22) if 1<=k<=4 else 0);moulure(l,h,[(.66,.22),(.7,.32),(.8,.34),(.86,.28),(.88,.0)],b,.5)
    z=h/2+.62
    for s in(-1,1):
        tube([(0,-.42,z),(s*.3,-.5,z+.26),(s*.62,-.46,z+.16),(s*.42,-.44,z-.06),(0,-.42,z)],[.06,.1,.11,.08,.05],g,7);tube([(0,-.4,z),(s*.34,-.44,z-.14),(s*.8,-.4,z-.04),(s*1.1,-.4,z-.16)],[.05,.07,.06,.02],g,6)
    sphere(.1,g,(0,-.5,z),seg=8);coins(l,h,lambda x,z,a:sphere(.16,g,(x,-.32,z),(1,.6,1),seg=9),.56);fin(M,l,h)
MODELES=dict(nuit=(coquilles,chene),chasse=(chasse_,noyer),dante=(retable,ebene),stanczyk=(ebene,cassetta),chevalier=(roses,ruban)) # le riche, puis le sobre
D={}
for k,(l,h) in TOILE.items():
    for n,f in enumerate(MODELES[k]):globals()[f'cadre_{k}_{n+1}']=(lambda f,l,h:lambda M:f(M,l,h))(f,l,h);D[f'cadre_{k}_{n+1}']=1024
D_.D=D;BUT={k:5600 if k[-1]=='1' else 3600 for k in D}
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','cadres.json').replace('decor.glb','cadres.glb').replace("'D_'+n","'C_'+n").replace("dict(n=n,t=","dict(n=n,toile=TOILE.get(n[6:-2]),t=").replace('c=D.get(n,1024)','c=1024');exec(s);lot()
        else:A.TOUS[n]=lambda M:globals()[n](mats(M));A.PETITS=();A.cuire(n)
