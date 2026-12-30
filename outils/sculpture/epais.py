# epais.py [nom…] : tous les voleurs, version 133. Une combinaison rembourrée d'un seul bloc : épaules, manches et jambes gonflées, ni cou ni taille, la capuche posée sur les épaules, une visière noire opaque.
# base → modeles/monstres/survivant.glb et une matière par couleur (pbr_*.glb) ; feu, peste, rodeur, operateur, voyou → tenue_<nom>.glb (feu_bleu : pbr_feu_bleu.glb). Même corps partout, mêmes articulations (SURVIVANT, LIENS, Hub.luau).
# APERCU=x.png TOUR=180 python3 epais.py : la planche. Les machines (découpe, allègement, peinture, export) viennent de survivant.py et de tenues.py, écrits pour les corps d'avant.
import sys,os,math,numpy as np
import survivant as S,tenues as U
from survivant import *
from tenues import T,X,Y,ZZ,sym,NEUTRE,JAUNE
S.BRAS=0.;S.TETE=V(1,1,1);DY=.055 # la tête est taillée à sa vraie taille ; reduite() la descend encore de DY
haut=lambda f:(lambda P:f(P-V(0,DY,0)))
mou=lambda P,f,g,k=1.:.030*k*plis(P,f,g) # peu de plis, mais gros et ronds
def torse_(e=0,q=0): # q : bourrelets horizontaux d'une doudoune
    def g(P):
        y=Y(P);s=np.stack([X(P),y,ZZ(P)],-1);f=uni(.17,sup(P,(0,.40,.0),(.49+e,.52,.37+e),2.4),sup(P,(0,-.28,.0),(.575+e,.64,.455+e),2.6),cap(s,(0,.72,.03),(.50,.63,.03),.24+e,.205+e),cap(P,(0,.72,.03),(0,1.00,.04),.47,.40))
        if q:f=f-.040*np.abs(np.sin(y*math.pi/.24+.3))**.7*ss(.86,.70,y)+.012
        return np.maximum(f-mou(P,1.6,.4,.5 if q else .85)+.045*ss(-.74,-.86,y),-.88-y) # l'ourlet serré, par-dessus les hanches : le buste plie sans rien découvrir
    return g
def bras_(e=0,q=0):
    def g(P):
        f=uni(.09,cap(P,(.50,.63,.03),(.62,.52,.02),.200+e,.205+e),cap(P,(.62,.52,.02),C_,.205+e,.190+e))
        if q:f=f-.034*np.abs(np.sin(Y(P)*math.pi/.20+.3))**.7+.010
        return f-mou(P,1.5,2,.3 if q else .7)
    return g
def avant_(e=0,q=0,bas=-.58):
    def g(P):
        y=Y(P);f=uni(.07,cap(P,C_,(.722,-.30,.005),.190+e,.188+e),cap(P,(.722,-.30,.005),(.733,-.52,-.02),.188+e,.165+e))
        if q:f=f-.030*np.abs(np.sin(y*math.pi/.19+.3))**.7+.010
        f=uni(.02,f-mou(P,1.6,3.1,.3 if q else .7)+.055*ss(-.46,-.56,y),0*y+9);return np.maximum(f,bas-y)
    return g
poignet=lambda P:np.maximum(np.maximum(cap(P,(.728,-.45,-.01),W_,.135,.118),-.665-Y(P)),Y(P)+.50)
def hanche(P):return np.maximum(uni(.14,sup(P,(0,-.62,0),(.50,.40,.385),2.4),cap(sym(P),(.235,-.84,0),(.245,-1.0,0),.245,.245))-mou(P,1.9,3,.6),-1.16-Y(P))
def cuisse_(P):return cap(P,(.240,-.86,0),(.262,-1.72,-.01),.255,.228)-mou(P,1.5,.9,.75)*ss(-.75,-.95,Y(P))
def tibia_(P):y=Y(P);return np.maximum(uni(.05,cap(P,(.262,-1.72,-.01),(.270,-2.28,.0),.226,.222),cap(P,(.27,-2.28,0),(.273,-2.42,.01),.222,.200))-mou(P,1.6,2.2,.85)*(.5+ss(-1.9,-2.2,y))+.050*ss(-2.40,-2.52,y),-2.54-y)
gant=lambda P:(lambda c:main(c+(P-c)/V(1.42,1.16,1.24)))(V(.690,-.72,-.03))*1.16
botte=lambda P:np.maximum(uni(.08,pied(P)-.030,cap(P,(.275,-2.40,.03),(.275,-2.72,.0),.155,.158)),-2.945-Y(P))
semelle_=lambda P:np.maximum(np.maximum(uni(.06,sup(P,(.275,-2.94,-.21),(.185,.075,.285),3.6),sup(P,(.275,-2.94,.055),(.165,.075,.175),3.6)),-3.-Y(P)),Y(P)+2.895)
def capuche_ep(P,l=.350,av=0.):return uni(.13,sup(P,(0,1.40,.05-av),(l,.415,.375+av),2.25),cap(P,(0,.98,.05),(0,1.16,.05),.475,.395))-mou(P,1.7,1.1,.62)*ss(.02,.20,np.hypot(P[...,0],ZZ(P)-.05)) # rien au sommet : tous les plis s'y croiseraient
def ouverte(P,c=(0,1.395,-.40),r=(.232,.215,.215),l=.350,av=0.,n=2.6):return np.maximum(moins(.045,capuche_ep(P,l,av),sup(P,(c[0],c[1],c[2]-av),r,n)),.84-Y(P))
visage=lambda P:sup(P,(0,1.38,-.06),(.262,.275,.262),2.3) # ce qu'on voit au fond de la capuche : du noir
def tronc_commun(e=0,q=0,tri=1.):
    t=torse_(e,q);S.torse=t;m=lambda n:int(n*tri)
    T('UpperTorso_Corps','Combi',t,(-.86,-.96,-.62),(.86,1.50,.64),.024,m(760));T('LowerTorso_Corps','Bas',hanche,(-.62,-1.26,-.54),(.62,-.10,.54),.024,330)
    T('RightUpperArm_Corps','Combi',bras_(e,q),(.20,-.32,-.34),(1.0,.96,.38),.021,m(380));T('RightLowerArm_Corps','Combi',avant_(e,q),(.42,-.66,-.30),(1.02,.26,.32),.019,m(340));T('RightLowerArm_Corps','Gant',poignet,(.54,-.72,-.22),(.92,-.44,.20),.015,110);T('RightHand_Corps','Gant',gant,(.44,-1.36,-.40),(.96,-.50,.24),.0125,400)
    T('RightUpperLeg_Corps','Bas',cuisse_,(-.10,-2.02,-.34),(.60,-.52,.34),.021,360);T('RightLowerLeg_Corps','Bas',tibia_,(-.0,-2.60,-.32),(.56,-1.42,.32),.020,360)
    T('RightLowerLeg_Corps','Botte',lambda P:np.maximum(cap(P,(.275,-2.36,.03),(.275,-2.66,.02),.166,.160),Y(P)+2.40),(.04,-2.90,-.24),(.50,-2.34,.26),.017,110);T('RightFoot_Corps','Botte',lambda P:np.maximum(botte(P),Y(P)+2.52),(.04,-2.98,-.56),(.50,-2.46,.28),.0165,230);T('RightFoot_Corps','Semelle',semelle_,(.04,-3.04,-.56),(.52,-2.85,.28),.0165,120)
def fermeture(P):return np.maximum(np.maximum(S.torse(P)-.016,X(P)-.030),np.maximum(ZZ(P)+.05,np.maximum(Y(P)-.86,-.84-Y(P))))
def tete(o=ouverte,tri=760,fond=True):
    T('Head_Capuchon','Capuche',haut(o),(-.66,.80,-.68),(.66,2.0,.68),.0205,tri)
    if fond:T('Head_Fond','Noir',haut(visage),(-.32,1.04,-.40),(.32,1.76,.26),.021,170)
def respirateur(P,y=1.235,z=-.345): # un masque court, une cartouche de chaque côté
    q=sym(P);return uni(.018,sup(P,(0,y,z),(.120,.105,.100),2.6),cap(q,(.085,y-.035,z-.02),(.165,y-.055,z-.055),.052,.060),cap(P,(0,y-.01,z-.08),(0,y-.015,z-.125),.050,.046))
def lunette(P,y=1.445): # la visière : un seul verre large et bombé, serti
    return sup(P,(0,y,-.255),(.205,.105,.125),2.7)
def sertie(P):return np.maximum(sup(P,(0,1.445,-.250),(.228,.128,.112),2.7),-sup(P,(0,1.445,-.34),(.190,.090,.2),2.7))
def masque_noir():
    T('Head_Ecran','Verre',haut(lunette),(-.24,1.36,-.44),(.24,1.62,-.08),.0135,220);T('Head_Ecran','Caoutchouc',haut(sertie),(-.26,1.34,-.42),(.26,1.66,-.08),.0125,260);T('Head_Respirateur','Caoutchouc',haut(respirateur),(-.28,1.06,-.56),(.28,1.44,-.18),.0125,360,(('Filtre',haut(lambda P:np.maximum(respirateur(P)-.004,ZZ(P)+.440))),))
# ==== les six coupes : le même bloc, une idée chacune
def base():tronc_commun();T('UpperTorso_Corps','Rabat',fermeture,(-.10,-.92,-.66),(.10,.98,-.0),.0135,130);tete();masque_noir()
def feu():
    tronc_commun(.012);T('UpperTorso_Corps','Rabat',fermeture,(-.10,-.92,-.66),(.10,.98,-.0),.0135,130);tete();masque_noir()
    T('UpperTorso_Bouteille','Bouteille',lambda P:uni(.02,cap(P,(0,-.10,.50),(0,.44,.49),.125,.125),cap(P,(0,.44,.49),(0,.60,.49),.05,.045),np.maximum(sup(P,(0,.17,.42),(.17,.30,.10),5),0*Y(P)-1)),(-.24,-.32,.26),(.24,.74,.68),.0165,220)
def peste():
    tronc_commun(.02)
    def pel(P):a=np.arctan2(ZZ(P),P[...,0]+1e-9);return np.maximum(uni(.10,sup(P,(0,.70,.03),(.80,.40,.50),2.3),cap(P,(0,.90,.04),(0,1.06,.05),.43,.40))-.020*np.sin(a*9+1)*ss(.85,.45,Y(P)),.36+.035*np.sin(a*5)+.02*np.sin(a*13)-Y(P))
    T('UpperTorso_Pelerine','Pelerine',pel,(-.92,.26,-.62),(.92,1.40,.66),.0225,560)
    j=lambda P:(lambda t:np.maximum(np.maximum(sup(np.stack([(P[...,0]-.225)/(1+.16*t),Y(P),ZZ(P)/(1+.18*t)],-1),(0,-1.10,.0),(.315,.95,.375),2.8)-.014*np.sin(P[...,0]*20+ZZ(P)*8)*ss(-1.0,-1.6,Y(P)),-P[...,0]-.004),np.maximum(Y(P)+.60,-1.74+.03*np.sin(P[...,0]*15)-Y(P))))(ss(-.7,-1.7,Y(P)))
    T('RightUpperLeg_Pan','Pan',j,(-.04,-1.86,-.46),(.62,-.52,.46),.0215,300)
    o=lambda P:ouverte(P,(0,1.36,-.44),(.225,.27,.20),.365,.05);tete(o,820)
    def be(P):
        q=sym(P);f=uni(.05,sup(P,(0,1.42,-.17),(.215,.235,.215),2.3),cap(P,(0,1.36,-.33),(0,1.27,-.52),.120,.082),cap(P,(0,1.27,-.52),(0,1.10,-.76),.082,.020));return np.maximum(moins(.014,f,cap(q,(.100,1.465,-.60),(.100,1.465,-.33),.052,.052)),1.10-Y(P)-.2*ss(-.35,-.6,ZZ(P)))
    T('Head_Bec','Os',haut(be),(-.26,1.0,-.86),(.26,1.76,.10),.0135,520,(('Couture',haut(lambda P:np.maximum(be(P)-.001,np.maximum(X(P)-.006,ZZ(P)+.34)))),));T('Head_Bec','Verre',haut(lambda P:cap(sym(P),(.100,1.465,-.352),(.100,1.465,-.30),.054,.054)),(-.18,1.42,-.44),(.18,1.60,-.22),.011,120)
def rodeur():
    tronc_commun(.006);pl=lambda P:np.maximum(S.torse(P)-.034,np.min([sup(sym(P),(.215,.47,-.36),(.185,.150,.26),5),sup(sym(P),(.165,.11,-.38),(.135,.130,.26),5),sup(sym(P),(.150,-.22,-.40),(.120,.125,.26),5)],0));T('UpperTorso_Corps','Plaque',pl,(-.46,-.42,-.62),(.46,.70,-.08),.0155,430)
    def cape_(P):
        x,y,z=P[...,0],Y(P),ZZ(P);t=ss(.95,-.75,y);zc=.450+.10*t+.024*np.cos(x*14)*t-.42*x*x*(1-.3*t);bas=-.72+.10*np.abs(np.sin(x*6.0));f=np.maximum(np.maximum(np.abs(z-zc)-.024,X(P)-.56-.08*t),np.maximum(bas-y,y-.95))
        return uni(.06,f,np.maximum(uni(.09,sup(P,(0,.76,.04),(.775,.28,.47),2.3),cap(P,(0,.92,.05),(0,1.04,.05),.43,.41))-mou(P,1.8,3,.4),.62+.10*X(P)+.10*ss(0,-.3,z)-y))
    T('UpperTorso_Cape','Cape',cape_,(-.90,-.86,-.60),(.90,1.40,.74),.0225,640)
    tete(lambda P:ouverte(P,(0,1.39,-.42),(.215,.225,.215),.350,.035));T('Head_Regard','Regard',haut(lambda P:(lambda q:np.maximum(visage(P)-.010,np.maximum(np.abs(Y(P)-1.425-.28*(q[...,0]-.10))-.015+.08*np.abs(q[...,0]-.1),np.maximum(np.abs(q[...,0]-.100)-.052,ZZ(P)+.05))))(sym(P))),(-.2,1.36,-.42),(.2,1.58,-.2),.0085,70)
def operateur():
    tronc_commun(.008);gi=lambda P:np.maximum(np.maximum(S.torse(P)-.045,np.maximum(X(P)-.40-.10*ss(-.1,.3,np.abs(ZZ(P))),np.abs(Y(P)-.17)-.40)),0*Y(P)-1);T('UpperTorso_Gilet','Gilet',lambda P:uni(.02,gi(P),*[np.maximum(S.torse(P)-.105,sup(P,(x,-.04,-.42),(.095,.135,.22),6)) for x in(-.225,0,.225)]),(-.66,-.32,-.66),(.66,.66,.60),.021,560)
    tete();masque_noir()
def voyou():
    tronc_commun(.018,1,1.5);T('UpperTorso_Corps','Rabat',fermeture,(-.10,-.92,-.66),(.10,.98,-.0),.0135,110)
    tete(lambda P:ouverte(P,(0,1.385,-.42),(.225,.215,.215)));T('Head_Bandeau','Caoutchouc',haut(lambda P:np.maximum(visage(P)-.026,Y(P)-1.36)),(-.34,1.06,-.42),(.34,1.44,.28),.0165,260);T('Head_Regard','Regard',haut(lambda P:(lambda q:np.maximum(visage(P)-.010,np.maximum(np.abs(Y(P)-1.435)-.014,np.maximum(np.abs(q[...,0]-.095)-.040,ZZ(P)+.05))))(sym(P))),(-.2,1.38,-.42),(.2,1.56,-.2),.0085,70)
# ==== la peinture : une teinte forte, des plis simples, presque rien d'autre
NOIRS=dict(Noir=rgb(9,9,10),Verre=rgb(13,14,16),Caoutchouc=rgb(29,30,32),Filtre=rgb(52,53,55))
def hab(v,bas=None,**z):v=rgb(*v);b=rgb(*bas) if bas else v*.94;return dict(NEUTRE,toile='coton',v=v,p=b,d=.26,s=v*.42+rgb(20,18,16)*.6,g=rgb(38,37,36),b=rgb(38,35,33),froisse=.10,zones=dict(NOIRS,**{'Combi':v,'Bas':b,'Capuche':v*.95,'Rabat':v*.80,**{k:rgb(*c) for k,c in z.items()}}))
def deux_bandes(C,P,z,me,N): # deux bandes mates en tout : une autour de la poitrine et des bras, une aux chevilles
    q=np.full(len(P),9.);k=(me=='UpperTorso')&np.isin(z,('Combi','Rabat'));q[k]=P[k,1]-.10;k=(me=='RightUpperArm');q[k]=P[k,1]-.10;k=(me=='RightLowerLeg')&(z=='Bas');q[k]=P[k,1]+2.22;C[np.abs(q)<.075]=JAUNE*1.06;return C
def surpiqure(C,P,z,me,N):k=(z=='Capuche');C[k]=rgb(70,36,36);k=(z=='Combi')&(me=='RightUpperArm')&(P[:,1]<.24)&(P[:,1]>-.02);C[k]=rgb(70,36,36);return C
COULEURS=dict(noir=hab((58,61,67)),mousse=hab((44,68,50)),bordeaux=hab((98,42,40)),nuit=hab((46,58,84)),ocre=hab((148,118,46)),os=hab((160,155,142)),cuir=hab((74,56,44)),rouille=hab((128,64,34)),cendre=hab((106,108,110)),sarcelle=hab((56,86,84)),brun=hab((112,92,66)))
TENUES=dict(base=(base,COULEURS),
 feu=(feu,{'feu':dict(hab((96,40,38),(48,46,46),Bouteille=(62,60,56)),peint=deux_bandes),'feu_bleu':dict(hab((44,54,78),(40,41,45),Bouteille=(62,60,56)),peint=deux_bandes)}),
 peste=(peste,{'peste':dict(hab((40,38,38),(36,34,34),Pelerine=(35,33,33),Pan=(38,36,36),Os=(138,129,110),Couture=(66,58,46)),d=.5,s=rgb(74,66,54))}),
 rodeur=(rodeur,{'rodeur':hab((62,68,78),(54,58,66),Plaque=(42,45,51),Cape=(34,35,39),Capuche=(36,38,42),Regard=(168,168,160))}),
 operateur=(operateur,{'operateur':hab((104,94,72),(88,80,64),Gilet=(44,46,46))}),
 voyou=(voyou,{'voyou':dict(hab((44,46,51),(50,51,54),Rabat=(74,38,38),Regard=(150,140,128)),peint=surpiqure)}))
S.TOILE+=['Combi','Bas','Rabat','Gilet'];S.CUIRS+=['Bouteille','Caoutchouc','Filtre'];S.METAUX=[m for m in S.METAUX if m!='Verre']
def coutures(P,me,z,_): # une couture d'épaule et une sur la capuche, rien de plus
    c=np.full(len(P),9.);x,y,zz=P[:,0],P[:,1],P[:,2];k=(z=='Capuche')&(zz>-.2);c[k]=np.abs(x[k]);k=(me=='UpperTorso')&(z=='Combi');c[k]=np.minimum(c[k],np.abs(np.abs(x[k])-.43-.05*y[k]));k=(z=='Combi')&(me=='RightLowerArm');c[k]=np.abs(y[k]+.46);k=(z=='Bas')&(me=='RightLowerLeg');c[k]=np.abs(y[k]+2.40);return c
S.coutures=coutures
def relief(P,me,z):dur=np.isin(z,('Verre','Noir','Os','Bouteille','Regard','Semelle'));return (1-dur)*(.0085*plis(P,3.6,1.3)+.0030*plis(P,7.,4)+.0006*grain(P,17.,3)-.006*ligne(coutures(P,me,z,0),.007))
S.relief=relief
U.TENUES=TENUES;U.PLANCHE=[('base','noir'),('base','rouille'),('base','ocre'),('base','mousse'),('feu','feu'),('peste','peste'),('rodeur','rodeur'),('operateur','operateur'),('voyou','voyou')]
def base_finie(): # le corps commun prend la place de survivant.glb ; ses couleurs, celle des pbr_*
    M=U.MM
    for e in('.glb','.json'):os.replace(os.path.join(M,'tenue_base'+e),os.path.join(M,'survivant'+e))
if __name__=='__main__':
    if os.environ.get('APERCU'):
        # la planche de tenues.py, sans la tête nue d'avant
        def charger(f,_=np.load):
            return _(f) if 'survivant_q' not in str(f) else type('Rien',(),dict(files=[]))()
        U.np=type('N',(),{**{k:getattr(np,k) for k in dir(np) if not k.startswith('__')},'load':staticmethod(charger)});U.planche(os.environ['APERCU'])
    else:
        for n in sys.argv[1:] or TENUES:
            U.faire(n)
            if n=='base':base_finie()
