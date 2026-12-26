# cadres.py nom … | lot : un cadre doré par peinture, à ses proportions exactes, avec sa plaque et sa lampe de tableau → modeles/cadres/cadres.glb (Cadres3D dans Config.luau).
# Le milieu de la toile est à l'origine, l'avant regarde -Y ici et +Z dans Roblox, le mur est à y = 0. Dimensions de la toile en studs : les mêmes que CADRES dans Salon.luau (lues dans cadres.json).
import decor as D_
from decor import *
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','cadres')
TOILE=dict(nuit=(5.4,5.4/1.263),chasse=(5.4,5.4/1.216),dante=(4.0,4.0/.7975),stanczyk=(5.4,5.4/1.344),chevalier=(6.2,6.2/1.6))
def mats(M):
    M=plus(M);M.update(dore=matiere('dore','metal',lin(164,116,48),lin(202,152,70),.36,1,.5),ombre=matiere('ombre','bois',lin(26,17,11),lin(50,32,20),.6),plaque=matiere('plaque','metal',lin(140,104,48),lin(196,156,84),.3,1));return M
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
def cadre(M,l,h):
    g=M['dore'];n=lambda L,p:max(3,round(L/p))
    moulure(l,h,[(-.05,.0),(-.05,.2),(.02,.24),(.12,.24),(.14,.2)],M['ombre'],.6) # la marie-louise, sombre
    moulure(l,h,[(.12,.16),(.13,.27),(.17,.31),(.22,.31),(.26,.27),(.27,.2)],g,.055,lambda c,t,L,o,k:.05*abs(math.cos(t*n(L,.2)*math.pi/2)) if 1<k<4 else 0) # un rang de perles
    def feuilles(c,t,L,o,k): # des feuilles couchées dans la gorge, plus serrées vers les coins
        if not 1<=k<=7:return 0
        u=(o-.27)/.42;s=abs(t)*n(L,.46)/2;f=s-math.floor(s);return .085*math.sin(math.pi*min(max(u,0),1))*(abs(math.sin(math.pi*(f-.35*u)))**.6-.35)
    moulure(l,h,[(.26,.2),(.3,.25),(.36,.27),(.42,.3),(.48,.34),(.54,.39),(.6,.44),(.66,.48),(.7,.5)],g,.065,feuilles)
    moulure(l,h,[(.69,.44),(.71,.54),(.77,.58),(.84,.57),(.89,.5),(.9,.36),(.96,.32),(.98,.0)],g,.075,lambda c,t,L,o,k:.03*math.sin(t*n(L,.26)*math.pi+o*9) if 1<k<4 else 0) # le jonc cordé
    for sx in(-1,1):
        for sz in(-1,1):coquille(sx*(l/2+.52),sz*(h/2+.52),.62,{(1,1):45,(1,-1):135,(-1,-1):225,(-1,1):315}[sx,sz],g)
    coquille(0,h/2+.62,.56,0,g);[coquille(s*(l/2+.6),0,.44,s*90,g) for s in(-1,1)]
    bloc(1.7,.08,.3,M['plaque'],(0,-.6,-h/2-.72),arete=.03);[sphere(.035,g,(s*.76,-.65,-h/2-.57),seg=5) for s in(-1,1)] # la plaque, sur le bas du cadre
    # la lampe : deux bras de laiton, un tube
    for s in(-1,1):tube([(s*.5,-.1,h/2+.95),(s*.5,-.35,h/2+1.25),(s*.5,-1.05,h/2+1.3),(s*.5,-1.3,h/2+1.12)],.035,M['laiton'],6)
    r=.13;o=tour([(r,-l*.24),(r*1.12,-l*.24+.05),(r,-l*.24+.1),(r,l*.24-.1),(r*1.12,l*.24-.05),(r,l*.24)],M['laiton'],(0,-1.3,h/2+1.04),10,(0,90,0))
for k,(l,h) in TOILE.items():globals()['cadre_'+k]=(lambda l,h:lambda M:cadre(M,l,h))(l,h)
D_.D=D={'cadre_'+k:1024 for k in TOILE};BUT={k:5200 for k in D}
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','cadres.json').replace('decor.glb','cadres.glb').replace("'D_'+n","'C_'+n").replace("dict(n=n,t=","dict(n=n,toile=TOILE.get(n[6:]),t=").replace('c=D.get(n,1024)','c=1024');exec(s);lot()
        else:A.TOUS[n]=lambda M:globals()[n](mats(M));A.PETITS=();A.cuire(n)
