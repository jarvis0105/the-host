# donjon.py objet … | lot : les passages bas (grille d'aération, trappe de service, brèche), le donjon du château, ses butins, et les quatre armes. Lot modeles/donjon/donjon.glb (Donjon3D dans Config.luau). Ne passe pas par patine.py : déjà éteint.
# Studs, le pied à l'origine, l'avant regarde -Y ici et +Z dans Roblox. Un « _volet » ou un « _tiroir » est la partie qui bouge : même origine que son cadre. Les trois passages ont le même vide : 3 de large, 2,9 de haut (GABARIT, Maison.server.luau).
import atelier as A,decor as D_
from decor import *
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','donjon');os.makedirs(SORTIE+'/detail',exist_ok=True)
G=random.Random(9)
def mats_(M):
    m=matiere;return dict(M,fonte=m('fonte','metal',lin(29,30,33),lin(60,61,65),.8,.3),rouille_=m('rouille_','metal',lin(40,33,30),lin(84,62,48),.9,.2),vide=m('vide','metal',lin(5,5,6),lin(9,9,10),1.),moellon=m('moellon','pierre',lin(48,48,52),lin(98,97,98),.95),moellon2=m('moellon2','pierre',lin(36,36,40),lin(74,73,75),.95),
        terre=m('terre','pierre',lin(34,32,31),lin(66,62,58),1.),vieux=m('vieux','bois',lin(30,22,17),lin(72,54,40),.85),vieux2=m('vieux2','bois',lin(24,18,14),lin(52,39,30),.9),peau_=m('peau_','cuir',lin(48,34,24),lin(92,68,48),.9),parch=m('parch','papier',lin(110,96,70),lin(150,134,102),.95),cire_=m('cire_','cuir',lin(62,20,20),lin(98,36,34),.7),
        acier_=m('acier_','metal',lin(34,36,40),lin(92,94,98),.55,.6),noir_=m('noir_','metal',lin(18,19,21),lin(40,41,44),.7,.3),poly=m('poly','cuir',lin(22,23,26),lin(46,47,51),.85),jaune_=m('jaune_','cuir',lin(110,84,34),lin(160,126,58),.8),noyer_=m('noyer_','bois',lin(40,25,17),lin(92,60,40),.7),
        frene=m('frene','bois',lin(92,66,42),lin(148,112,76),.75),bande=m('bande','tissu',lin(34,29,26),lin(66,56,48),.95),rouge_=m('rouge_','metal',lin(52,16,16),lin(104,36,33),.7,.1),eti=m('eti','papier',lin(96,88,72),lin(138,128,108),.95),caout=m('caout','cuir',lin(14,14,15),lin(30,30,31),.9))
def rivet(m,x,y,z,r=.07):sphere(r,m,(x,y,z),(1,.55,1),seg=7)
def cadre(M,m,e=.36,p=.42): # le tour d'un passage, scellé dans le mur
    for s in(-1,1):bloc(e,p,3.6,m,(s*(1.5+e/2),-p/2+.06,0),arete=.05)
    bloc(3+2*e,p,e,m,(0,-p/2+.06,3.05),arete=.05);bloc(3+2*e,p,.16,m,(0,-p/2+.06,0),arete=.04)
def passage_grille(M): # une bouche d'aération en fonte : l'épaisseur du conduit se voit
    cadre(M,M['fonte']);bloc(3,.06,2.95,M['vide'],(0,.02,.12),arete=0);[bloc(.07,.34,2.9,M['noir_'],(s*1.46,-.15,.14),arete=0) for s in(-1,1)];bloc(2.9,.34,.07,M['noir_'],(0,-.15,2.98),arete=0)
    for s in(-1,1):[rivet(M['rouille_'],s*1.68,-.37,z) for z in(.3,1.25,2.2,3.22)]
    [rivet(M['rouille_'],x,-.37,3.23) for x in(-.8,0,.8)]
def passage_grille_volet(M):
    f=M['fonte'];[bloc(.16,.14,2.84,f,(s*1.39,-.33,.17),arete=.03) for s in(-1,1)];[bloc(2.9,.14,.16,f,(0,-.33,z),arete=.03) for z in(.17,2.85)]
    for k in range(9):bloc(2.66,.05,.27,M['rouille_'] if k in(2,6) else f,(0,-.33,.36+k*.275),(34,0,G.uniform(-.6,.6) if k!=6 else 2.2),.01)
    bloc(.08,.1,2.6,f,(0,-.40,.3),arete=.02);[bloc(.34,.16,.2,M['rouille_'],(s*.95,-.37,2.88),arete=.03) for s in(-1,1)];tube([(-.3,-.42,.42),(-.3,-.56,.46),(.3,-.56,.46),(.3,-.42,.42)],.035,M['rouille_'],6)
def passage_trappe(M): # une trappe de service, bois renforcé de fer
    cadre(M,M['vieux2'],.34);bloc(3,.06,2.95,M['vide'],(0,.02,.12),arete=0);[bloc(.07,.34,2.9,M['vieux2'],(s*1.46,-.15,.14),arete=0) for s in(-1,1)]
    for s in(-1,1):[bloc(.42,.06,.42,M['fonte'],(s*1.66,-.38,z),arete=.02) for z in(.02,3.0)];[rivet(M['rouille_'],s*1.66,-.42,z,.055) for z in(.22,3.2)]
def passage_trappe_volet(M):
    for k in range(5):bloc(.56,.16,2.84,M['vieux'] if k%2 else M['vieux2'],(-1.15+k*.575,-.32,.18),(0,0,G.uniform(-.4,.4)),.035)
    for z in(.55,2.35):bloc(2.75,.07,.26,M['fonte'],(-.03,-.42,z),arete=.02);[rivet(M['rouille_'],x,-.46,z+.13,.05) for x in(-1.2,-.6,0,.6,1.15)];tube([(-1.46,-.40,z-.05),(-1.46,-.40,z+.31)],.09,M['fonte'],8)
    bloc(.3,.08,.5,M['fonte'],(1.12,-.43,1.35),arete=.03);tube([(.8,-.5,1.6),(1.42,-.5,1.6)],.05,M['rouille_'],6);sphere(.075,M['rouille_'],(.8,-.5,1.6),seg=7)
def passage_breche(M): # des pierres ont cédé : bords inégaux, gravats, terre
    bloc(3.5,.06,3.25,M['vide'],(0,.02,0),arete=0);P=[(-1.95,.0,.95,.85),(-2.0,.8,1.0,.8),(-1.85,1.6,.8,.75),(-1.95,2.35,.95,.8),(-1.35,3.0,1.1,.72),(-.3,3.12,1.05,.75),(.75,3.02,1.05,.7),(1.75,2.9,.95,.8),(1.95,2.1,.85,.8),(1.88,1.35,.8,.75),(2.0,.62,1.0,.75),(1.92,-.02,.85,.66)]
    for i,(x,z,l,h) in enumerate(P):bloc(l,.62+G.uniform(-.1,.16),h,M['moellon'] if i%3 else M['moellon2'],(x,-.2+G.uniform(-.05,.05),z),(G.uniform(-4,4),G.uniform(-5,5),G.uniform(-5,5)),.1,2)
    for x,y,t in((-1.2,-.75,.42),(-.4,-1.0,.3),(.9,-.8,.5),(1.5,-1.15,.28),(.2,-.6,.22),(-1.75,-1.1,.25)):bloc(t,t*.8,t*.62,M['moellon2'],(x,y,-.02),(G.uniform(-15,15),G.uniform(-15,15),G.uniform(0,90)),.06,1)
    sphere(1,M['terre'],(0,-.55,-.02),(1.9,.75,.12),seg=12)
def passage_breche_volet(M): # la pierre descellée : on la fait pivoter
    bloc(1.5,.4,1.35,M['moellon'],(-.72,-.22,.05),(0,2,3),.12,2);bloc(1.35,.42,1.2,M['moellon2'],(.74,-.2,.03),(0,-3,-2),.12,2);bloc(1.9,.4,1.2,M['moellon'],(-.35,-.21,1.42),(0,-2,2),.12,2)
# ---- le donjon
def voute(M): # une travée de couloir : deux piles engagées et leur arc, 8 de large entre les murs
    a=M['moellon'];b=M['moellon2']
    for s in(-1,1):
        bloc(1.1,1.7,.7,b,(s*3.55,0,0),arete=.08)
        for k in range(5):bloc(.86+G.uniform(-.04,.04),1.42+G.uniform(-.05,.05),1.02,a if k%2 else b,(s*3.6,0,.7+k*1.03),(0,0,G.uniform(-1.5,1.5)),.08,1)
        bloc(1.05,1.65,.34,b,(s*3.52,0,5.86),arete=.08)
    for k in range(11):t=math.radians(9+k*16.2);bloc(1.06,1.4,.92,a if k%2 else b,(math.cos(t)*3.5,0,5.9+math.sin(t)*3.55),(0,-(math.degrees(t)-90),0),.07)
def grille_cellule(M): # une cellule fermée : barreaux forgés, une porte restée entrouverte
    f=M['fonte'];r=M['rouille_']
    for z in(.15,4.4,8.6):bloc(8,.22,.26,f,(0,0,z),arete=.03)
    for k in range(15):
        x=-3.85+k*.55
        if not -.2<x<2.6:tube([(x,0,0),(x,0,9)],.085,f if k%4 else r,7);sphere(.13,f,(x,0,4.53),seg=6)
    for x in(-.25,2.65):tube([(x,0,0),(x,0,9)],.14,f,8)
    c,s=math.cos(math.radians(-38)),math.sin(math.radians(-38));p=lambda u,z:(2.65-u*c,u*s,z) # la porte
    for u in(.15,.7,1.25,1.8,2.35,2.75):tube([p(u,.4),p(u,7.6)],.075,f,7)
    for z in(.5,4.1,7.5):tube([p(.1,z),p(2.8,z)],.11,r if z==4.1 else f,6)
    q=p(2.5,3.7);bloc(.6,.3,.7,r,q,(0,0,38),.04)
def chaines(M): # deux anneaux scellés, des fers qui pendent
    f=M['fonte'];r=M['rouille_']
    for s in(-1,1):
        bloc(.6,.18,.6,f,(s*1.1,-.08,6.2),arete=.04);[rivet(r,s*1.1+x,-.18,6.5+z,.05) for x in(-.2,.2) for z in(-.2,.2)];tube([(s*1.1+math.cos(t)*.22,-.3,6.32+math.sin(t)*.22) for t in[k*math.pi/4 for k in range(9)]],.05,f,5)
        n=9 if s<0 else 6
        for k in range(n): # un maillon sur deux est tourné
            z=6.0-k*.34;w=(.10,0) if k%2 else (0,.10);tube([(s*1.1+math.cos(t)*w[0]*1.2,-.3+math.cos(t)*w[1]*1.2,z+math.sin(t)*.21) for t in[i*math.pi/3 for i in range(7)]],.036,r if k%3 else f,4)
        z=6.0-n*.34-.1;tube([(s*1.1+math.cos(t)*.3,-.3+math.sin(t)*.26,z) for t in[k*math.pi/5 for k in range(11)]],.075,f,6)
def soupirail(M): # une meurtrière barrée, en haut d'un mur ; la lumière vient du jeu
    a=M['moellon'];b=M['moellon2'];bloc(3.4,.5,.5,b,(0,-.1,0),arete=.08);bloc(3.4,.5,.5,a,(0,-.1,2.2),arete=.08);[bloc(.6,.5,1.8,a if s>0 else b,(s*1.4,-.1,.45),arete=.08) for s in(-1,1)];[tube([(x,-.1,.4),(x,-.1,2.3)],.07,M['rouille_'],7) for x in(-.7,-.23,.23,.7)]
def coffre_fer(M): # bois sombre cerclé de fer
    v=M['vieux'];w=M['vieux2'];f=M['fonte'];r=M['rouille_']
    for k in range(3):bloc(3.7,2.1,.66,v if k%2 else w,(0,0,.14+k*.67),arete=.05,axe=0)
    bloc(3.55,1.95,.1,M['vide'],(0,0,2.1),arete=0)
    for x in(-1.35,0,1.35):bloc(.3,2.22,2.1,f,(x,0,.1),arete=.03);[rivet(r,x,-1.14,z,.06) for z in(.35,1.1,1.85)]
    for x in(-1,1):
        for y in(-1,1):bloc(.4,.4,.42,f,(x*1.72,y*.95,0),arete=.05)
        tube([(x*1.86,-.4,1.3),(x*2.02,-.4,1.05),(x*2.02,.4,1.05),(x*1.86,.4,1.3)],.06,r,6)
    bloc(.62,.1,.75,r,(0,-1.13,1.25),arete=.04);bloc(.1,.06,.24,M['vide'],(0,-1.2,1.42),arete=.01)
def coffre_fer_tiroir(M): # son couvercle bombé
    f=M['fonte'];r=M['rouille_'];n=7;P=[(math.cos(math.pi*k/n),math.sin(math.pi*k/n)) for k in range(n+1)]
    for k in range(n):
        (y0,z0),(y1,z1)=P[k],P[k+1];y,z=(y0+y1)/2*1.02,(z0+z1)/2*.86;an=math.degrees(math.atan2((z1-z0)*.86,(y1-y0)*1.05));bloc(3.72,math.hypot((y1-y0)*1.05,(z1-z0)*.86)+.05,.13,M['vieux'] if k%2 else M['vieux2'],(0,-y,2.2+z-.06),(-an+180,0,0),.02,axe=0)
        for x in(-1.35,0,1.35):bloc(.32,math.hypot((y1-y0)*1.12,(z1-z0)*.93)+.03,.06,f,(x,-y*1.07,2.2+z*1.09),(-an+180,0,0),.01)
    [bloc(.1,2.0,.5,M['vieux2'],(s*1.8,0,2.22),arete=.02) for s in(-1,1)];bloc(3.72,2.12,.1,M['vieux2'],(0,0,2.18),arete=.02);bloc(.36,.16,.5,r,(0,-1.14,2.0),arete=.04)
def bourse(M): # une bourse de cuir nouée
    tour([(.28,0),(.44,.08),(.5,.26),(.40,.44),(.17,.56),(.14,.62),(.25,.74),(.20,.77)],M['peau_'],(0,0,0),14);tube([(math.cos(t)*.175,math.sin(t)*.175,.585) for t in[k*math.pi/4 for k in range(9)]],.03,M['bande'],5);tube([(.17,0,.58),(.36,-.12,.42),(.42,-.2,.2)],.018,M['bande'],4)
def parchemin(M): # un rouleau scellé
    tube([(-.62,0,.13),(.62,0,.13)],.13,M['parch'],12);tube([(-.55,-.2,.10),(.5,-.24,.10)],.10,M['parch'],10);bloc(.12,.42,.03,M['cire_'],(0,-.06,.25),(0,0,4),.01);tour([(.11,0),(.12,.03),(.07,.05)],M['cire_'],(0,-.04,.27),10)
# ---- les armes : le canon vers +Y (l'arrière du meuble, -Z dans Roblox), l'origine à la main
def pistolet(M):
    a=M['acier_'];n=M['noir_'];w=M['noyer_'];bloc(.23,1.5,.27,a,(0,.3,.2),arete=.045,seg=2);bloc(.17,1.46,.06,a,(0,.3,.455),arete=.025);bloc(.2,1.24,.17,n,(0,.24,.03),arete=.03,seg=2)
    tube([(0,1.0,.335),(0,1.1,.335)],.075,n,12);tube([(0,1.085,.335),(0,1.105,.335)],.045,M['vide'],10);tube([(0,.45,.10),(0,.92,.10)],.055,a,8)
    [bloc(.245,.028,.2,n,(0,-.36+k*.06,.23),(-10,0,0),.006) for k in range(6)];bloc(.12,.34,.12,n,(.075,.18,.30),arete=.02) # stries, fenêtre d'éjection
    bloc(.05,.12,.09,n,(0,.96,.50),(0,0,0),.015);[bloc(.055,.1,.1,n,(s*.055,-.36,.50),arete=.012) for s in(-1,1)]
    bloc(.20,.44,.84,n,(0,-.30,-.70),(-15,0,0),.05,2);[bloc(.05,.36,.66,w,(s*.105,-.30,-.62),(-15,0,0),.022,2) for s in(-1,1)];[tour([(.035,0),(.03,.02)],a,(s*.13,-.27+q*.075,-.30+q*.24),8,(0,90*s,0)) for s in(-1,1) for q in(-1,1)]
    tube([(0,.36,.03),(0,.39,-.06),(0,.385,-.14),(0,.33,-.21),(0,.22,-.25),(0,.06,-.255),(0,-.08,-.20)],.026,n,6);tube([(0,.13,.03),(0,.15,-.08),(0,.20,-.16)],.026,a,6);bloc(.07,.14,.17,a,(0,-.44,.34),(28,0,0),.02);bloc(.24,.48,.06,n,(0,-.415,-.75),(-15,0,0),.02);bloc(.03,.16,.05,a,(-.125,-.02,.1),arete=.01)
def taser(M):
    p=M['poly'];j=M['jaune_'];a=M['acier_'];n=M['noir_'];bloc(.34,1.12,.38,p,(0,.2,.05),arete=.08,seg=2);bloc(.25,.95,.1,p,(0,.16,.40),arete=.04,seg=2);[bloc(.02,.62,.09,j,(s*.172,.18,.22),(0,0,0),.006) for s in(-1,1)]
    bloc(.37,.26,.42,n,(0,.80,.03),arete=.05,seg=2);[bloc(.13,.05,.13,j,(s*.09,.935,.17),arete=.01) for s in(-1,1)];[tube([(s*.135,.9,.10),(s*.135,1.03,.10)],.028,a,6) for s in(-1,1)];bloc(.1,.1,.07,n,(0,.62,.49),arete=.015);[bloc(.045,.09,.07,n,(s*.06,-.24,.49),arete=.01) for s in(-1,1)]
    bloc(.29,.42,.84,p,(0,-.24,-.72),(-13,0,0),.08,2);[bloc(.305,.03,.03,n,(0,-.02-.055*k,-.16-k*.13),(-13,0,0),.01) for k in range(4)];[bloc(.012,.24,.5,n,(s*.148,-.27,-.56),(-13,0,0),.006) for s in(-1,1)]
    tube([(0,.34,.05),(0,.37,-.04),(0,.36,-.12),(0,.29,-.19),(0,.17,-.215),(0,.04,-.2)],.03,p,6);bloc(.09,.07,.19,j,(0,.16,-.14),(12,0,0),.02);bloc(.08,.13,.05,j,(-.16,-.12,.37),arete=.012);tube([(0,-.44,-.66),(.1,-.56,-.78),(.02,-.52,-.98),(-.08,-.42,-.80)],.016,n,4)
def batte(M):
    tour([(.03,-1.74),(.17,-1.73),(.205,-1.68),(.19,-1.62),(.115,-1.55),(.105,-1.2),(.112,-.7),(.135,-.25),(.175,.2),(.215,.65),(.238,1.05),(.242,1.4),(.225,1.62),(.17,1.72),(.06,1.755)],M['frene'],(0,0,0),18)
    for k in range(13):z=-1.5+k*.075;tour([(.112,0),(.128,.012),(.128,.058),(.112,.07)],M['bande'],(0,0,z),12,(3,0,0))
    tour([(.225,0),(.229,.01),(.229,.05),(.225,.06)],M['noir_'],(0,0,.82),18);[bloc(.05,.012,.3,M['noyer_'],(math.sin(t)*.238,-math.cos(t)*.238,z),(0,4,math.degrees(t)),0) for t,z in((.4,1.1),(2.1,1.25),(3.6,.98))] # des coups dans le bois
def extincteur(M):
    r=M['rouge_'];n=M['noir_'];a=M['acier_'];c=M['caout'];tour([(.36,-.86),(.40,-.83),(.40,-.72),(.385,-.70)],n,(0,0,0),20);tour([(.35,-.78),(.40,-.72),(.40,.52),(.385,.66),(.32,.80),(.2,.90),(.13,.94),(.13,1.0)],r,(0,0,0),22)
    tour([(.10,.98),(.15,1.0),(.15,1.10),(.10,1.12),(.09,1.24)],a,(0,0,0),12);bloc(.16,.3,.16,a,(0,-.03,1.14),arete=.03);bloc(.13,.86,.05,n,(0,-.26,1.27),(-4,0,0),.02);bloc(.13,.80,.05,n,(0,-.24,1.44),(9,0,0),.02);[bloc(.02,.2,.2,n,(s*.07,.06,1.27),arete=.005) for s in(-1,1)]
    tour([(.095,0),(.10,.02),(.10,.07),(.08,.09)],a,(.10,.04,1.12),14,(0,90,0));tour([(.075,.0),(.0,.004)],M['eti'],(.192,.04,1.12),12,(0,90,0));bloc(.006,.012,.065,M['rouge_'],(.2,.05,1.12),(30,0,0),0);tube([(-.09,.05,1.36),(.13,.05,1.36)],.018,a,5);tube([(.13+math.cos(t)*.055,.05,1.36+math.sin(t)*.055) for t in[k*math.pi/4 for k in range(9)]],.012,a,4)
    tube([(0,.12,1.12),(0,.30,1.14),(0,.50,1.0),(0,.55,.6),(0,.50,.1),(0,.46,-.2)],.05,c,8);tour([(.05,0),(.065,.04),(.06,.12),(.10,.44),(.115,.46),(.09,.47)],n,(0,.46,-.2),12,(180,0,0));bloc(.2,.1,.08,n,(0,.42,-.12),arete=.02)
    P=[(math.sin(t)*.404,-math.cos(t)*.404) for t in[-.55+k*.18 for k in range(7)]];surface(lambda u,v:(P[int(round(u*6))][0],P[int(round(u*6))][1],-.25+v*.42),7,2,M['eti'],ep=.004);[tour([(.402,0),(.408,.01),(.408,.05),(.402,.06)],n,(0,0,z),20) for z in(-.5,.42)]
D_.D=D=dict(passage_grille=512,passage_grille_volet=512,passage_trappe=512,passage_trappe_volet=512,passage_breche=512,passage_breche_volet=512,voute=512,grille_cellule=512,chaines=512,soupirail=512,coffre_fer=512,coffre_fer_tiroir=512,bourse=512,parchemin=512,pistolet=512,taser=512,batte=512,extincteur=512)
BUT=dict(passage_grille=700,passage_grille_volet=700,passage_trappe=520,passage_trappe_volet=900,passage_breche=1100,passage_breche_volet=420,voute=1500,grille_cellule=1700,chaines=1300,soupirail=620,coffre_fer=1300,coffre_fer_tiroir=900,bourse=420,parchemin=360,pistolet=1500,taser=1300,batte=1100,extincteur=1600)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','donjon.json').replace('decor.glb','donjon.glb').replace("'D_'+n","'J_'+n");exec(s);lot()
        else:G.seed(9);A.TOUS[n]=lambda M:globals()[n](mats_(plus(M)));A.PETITS=(n,);A.cuire(n)
