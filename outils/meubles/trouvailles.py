# trouvailles.py objet … | lot : ce qu'on ramasse dans la maison (billets, cassette, portefeuille, montre, coffret). Même atelier que facades.py ; lot modeles/trouvailles/trouvailles.glb (Trouvailles3D dans Config.luau).
# Studs, le dessous à 0 : posés à plat, jamais debout ni en l'air. Un peu plus grands que nature, pour se voir dans le noir sans briller.
import atelier as A,decor as D_
from decor import *
A.SORTIE=D_.SORTIE=SORTIE=os.path.join(ICI,'..','..','modeles','trouvailles');os.makedirs(SORTIE+'/detail',exist_ok=True)
def matt(M):
    m=matiere;return dict(M,billet=m('billet','papier',lin(84,98,74),lin(146,158,126),.85),billet2=m('billet2','papier',lin(48,64,48),lin(78,96,72),.85),clair=m('clair','papier',lin(170,164,140),lin(206,200,176),.9),coque=m('coque','cuir',lin(12,12,14),lin(30,30,33),.45,0,.3),bobine=m('bobine','cuir',lin(120,118,112),lin(170,166,156),.6,0,.2),
        ruban=m('ruban','cuir',lin(26,14,10),lin(44,26,18),.3,0,.2),encre=m('encre','cuir',lin(16,20,48),lin(26,32,70),.8,0,.1),rouge_=m('rouge_','cuir',lin(110,22,22),lin(146,40,34),.7,0,.1),cuir_=m('cuir_','cuir',lin(40,22,13),lin(88,52,30),.55),cuir2=m('cuir2','cuir',lin(26,15,10),lin(58,34,22),.55),
        acier_=m('acier_','metal',lin(92,92,96),lin(168,168,172),.32,.9),cadran=m('cadran','papier',lin(188,180,158),lin(220,212,190),.5),terne=m('terne','metal',lin(70,52,26),lin(136,104,54),.45,.85),acajou=m('acajou','bois',lin(34,15,10),lin(88,42,26),.42),velours=m('velours','tissu',lin(48,8,14),lin(92,22,30),.95))
def feuille(l,p,z,tour_,froisse,mat,graine,x=0,y=0,cadre=None): # un billet froissé : une grille plissée
    R=random.Random(graine);a=math.radians(tour_);ph=[R.uniform(0,6.28) for _ in range(6)]
    def f(u,v,d=0):
        X,Y=(u-.5)*l,(v-.5)*p;h=froisse*(math.sin(X*6+Y*5+ph[0])*.5+math.sin(X*11-Y*8+ph[1])*.3+abs(math.sin(X*3.1+ph[2]))*.6)+max(0,abs(u-.5)-.33)*froisse*5*(1 if (u>.5)==(ph[3]>3) else .2)
        return(x+X*math.cos(a)-Y*math.sin(a),y+X*math.sin(a)+Y*math.cos(a),z+max(h,0)+d)
    surface(f,9,4,mat,ep=.02)
    for u0,u1,v0,v1,m in cadre or():surface(lambda u,v:f(u0+(u1-u0)*u,v0+(v1-v0)*v,.024),7,3,m,ep=.004)
def billets(M): # une liasse froissée, deux billets partis à côté
    dessus=((.07,.93,.12,.88,M['clair']),(.1,.9,.17,.83,M['billet']),(.38,.62,.2,.8,M['billet2']))
    feuille(1.35,.62,.02,38,.05,M['billet'],3,.42,.3,dessus);feuille(1.35,.62,.03,-28,.06,M['billet2'],9,-.4,-.3)
    for k in range(4):feuille(1.4,.64,.08+k*.055,4+k*5-9,.035,M['billet2' if k%2 else 'clair'],20+k)
    feuille(1.4,.64,.31,8,.045,M['billet'],31,0,0,dessus);bloc(.2,.72,.4,M['clair'],(-.02,0,.05),(0,0,8),arete=.03)
def cassette(M): # une VHS : deux bobines derrière leur fenêtre, une étiquette écrite à la main
    n=M['coque'];bloc(1.75,.98,.22,n,(0,0,0),arete=.035);bloc(1.69,.92,.05,n,(0,0,.21),arete=.015);bloc(1.75,.12,.27,M['trou'],(0,-.44,0),arete=.02)
    bloc(.62,.4,.02,M['trou'],(0,.06,.255),arete=0)
    for s in(-1,1):
        bloc(.36,.4,.02,M['ruban'],(s*.5,.06,.255),arete=0);tour([(.17,0),(.17,.02),(.1,.022),(.1,.005)],M['bobine'],(s*.5,.06,.262),12)
        for k in range(6):a=k*math.pi/3;bloc(.05,.04,.02,M['bobine'],(s*.5+math.cos(a)*.085,.06+math.sin(a)*.085,.268),(0,0,k*60),arete=0)
    bloc(.6,.36,.012,M['clair'],(0,.06,.272),arete=0);bloc(.6,.07,.006,M['rouge_'],(0,.2,.283),arete=0)
    for k,l in enumerate((.42,.3,.38)):bloc(l,.022,.005,M['encre'],(-.27+l/2,.12-k*.08,.284),(0,0,(-2,1,2)[k]),arete=0)
def portefeuille(M): # un vieux portefeuille entrouvert, deux billets qui dépassent
    c,d=M['cuir_'],M['cuir2'];bloc(1.3,.95,.1,c,(0,0,0),arete=.045);bloc(1.2,.84,.05,d,(0,.01,.09),arete=.02)
    feuille(1.12,.5,.13,3,.02,M['billet'],5,.1,.32);feuille(1.1,.5,.15,-4,.02,M['clair'],6,-.02,.27)
    bloc(1.3,.95,.09,c,(0,0,.19),(7,0,0),arete=.045);bloc(.34,.24,.06,d,(0,-.44,.17),arete=.03);tour([(.06,0),(.06,.03),(.03,.05)],M['terne'],(0,-.46,.23),8)
    for s in(-1,1):bloc(.018,.8,.012,d,(s*.58,0,.285),(7,0,0),arete=0)
    bloc(1.14,.018,.012,d,(0,-.41,.235),arete=0);bloc(.28,.4,.03,M['clair'],(.5,-.3,.0),(0,0,24),arete=0)
def montre(M): # une montre d'homme, posée sur le flanc de son bracelet
    a,c=M['acier_'],M['cuir2'];tour([(.44,0),(.5,.05),(.5,.16),(.45,.22),(.42,.23)],a,(0,0,.05),20);tour([(.41,0),(.41,.012)],M['cadran'],(0,0,.262),20);tour([(.5,0),(.5,.04),(.43,.06),(.43,.0)],a,(0,0,.24),20)
    for k in range(12):t=k*math.pi/6;bloc(.03,.09 if k%3 else .13,.012,M['trou'],(math.sin(t)*.33,math.cos(t)*.33,.272),(0,0,-30*k),arete=0)
    bloc(.035,.24,.012,M['trou'],(.06,.09,.283),(0,0,-34),arete=0);bloc(.025,.33,.012,M['trou'],(-.13,.06,.288),(0,0,66),arete=0);tour([(.05,0),(.05,.02)],a,(0,0,.28),8);bloc(.12,.1,.1,a,(.54,0,.1),arete=.03)
    for s,l in((1,1.15),(-1,1.3)):
        for x in(-.24,.24):bloc(.08,.2,.14,a,(x,s*.5,.06),arete=.03)
        surface(lambda u,v:((u-.5)*(.44-.1*v),s*(.5+l*v),.16+math.sin(v*3.1)*.12*(1 if s>0 else .6)-.12*v),3,7,c,ep=.05)
        for k in range(2 if s>0 else 5):tour([(.026,0),(.026,.02)],M['trou'],(0,s*(.95+k*.14),.2-k*.012),6)
    bloc(.42,.24,.05,a,(0,1.66,.06),arete=.02);bloc(.28,.14,.06,c,(0,1.66,.06),arete=0)
def coffret(M): # un coffret d'acajou fermé, coins et serrure de laiton terni
    b,t=M['acajou'],M['terne'];bloc(1.7,1.15,.62,b,(0,0,.05),arete=.04);bloc(1.78,1.23,.09,b,(0,0,0),arete=.03);bloc(1.74,1.19,.05,M['trou'],(0,0,.66),arete=0)
    bloc(1.78,1.23,.2,b,(0,0,.7),arete=.07);bloc(1.5,.95,.06,b,(0,0,.89),arete=.03)
    for x in(-1,1):
        for y in(-1,1):bloc(.2,.2,.2,t,(x*.8,y*.52,.0),arete=.02);bloc(.2,.2,.24,t,(x*.8,y*.52,.69),arete=.03)
    bloc(.26,.05,.3,t,(0,-.59,.5),arete=.02);tour([(.035,0),(.035,.02)],M['trou'],(0,-.615,.66),8,(90,0,0));bloc(.03,.02,.09,M['trou'],(0,-.615,.56),arete=0)
    tube([(-.22,0,.95),(-.18,0,1.06),(.18,0,1.06),(.22,0,.95)],.035,t,5)
D_.D=D=dict(billets=256,cassette=256,portefeuille=256,montre=256,coffret=512)
BUT=dict(billets=700,cassette=500,portefeuille=520,montre=640,coffret=560)
if __name__=='__main__':
    for n in sys.argv[1:]:
        if n=='lot':
            s=open(os.path.join(ICI,'decor.py'),encoding='utf-8').read();s=s[s.index('def lot():'):s.index("if __name__")].replace('dict(ossuaire=3600,lit_baldaquin=4500,van_corps=5000,plan_travail=3000,buffet=2600,gisant=2600,armure=5200)','BUT').replace('decor.json','trouvailles.json').replace('decor.glb','trouvailles.glb').replace("'D_'+n","'T_'+n");exec(s);lot()
        else:A.TOUS[n]=lambda M:globals()[n](matt(plus(M)));A.PETITS=(n,);A.cuire(n)
