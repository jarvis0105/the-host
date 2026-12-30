# tenues.py [nom…] : les tenues à corps entier, d'après la planche du créateur (docteur de la peste, furtif, pompier rouge et bleu, opérateur, voyou) → modeles/monstres/tenue_<nom>.glb, une image à elle seule par tenue ; une autre couleur du même corps : pbr_<variante>.glb.
# Même corps, mêmes axes et mêmes articulations que survivant.py : seule la coupe change. La tête nue et ses expressions restent celles de survivant.glb. Moins de 8 000 triangles visibles, tête comprise.
# APERCU=x.png python3 tenues.py : la planche face et dos, sans rien refaire.
import sys,os,math,json,bpy,numpy as np
import survivant as S
from survivant import *
PLANCHE=None;MM=os.path.join(ICI,'..','..','modeles','monstres');X=lambda P:np.abs(P[...,0]);Y=lambda P:P[...,1];ZZ=lambda P:P[...,2]
sym=lambda P:np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)
def T(nom,zone,f,lo,hi,pas,cible,det=(),seul=False):
    S.tailler(nom,zone,f,lo,hi,pas,cible,det);S.SUBS[-1]['seul']=seul;n=len(S.SUBS[-1]['t'])
    if n>cible*1.5+30:print('LOURD',nom,zone,n,'pour',cible)
def boite(P,c,r,n=6):return sup(P,c,r,n)
def coupe(f,a,b):return lambda P:np.maximum(f(P),np.maximum(a-P[...,1],P[...,1]-b))
def anneau(f,e,y,h):return lambda P:np.maximum(f(P)-e,np.abs(P[...,1]-y)-h)
def loin(P,f,c,s=-1): # une poche plate posée sur f : le rectangle c = (x, y, demi-largeur, demi-hauteur), devant (s=-1) ou derrière
    return np.maximum(np.maximum(np.abs(P[...,0]-c[0])-c[2],np.abs(P[...,1]-c[1])-c[3]),np.maximum(f(P)-c[4],P[...,2]*-s+.05))
def poches(f,L,k=.012): # chaque poche et son rabat
    def g(P):
        d=9.
        for x,y,w,h,e in L:d=np.minimum(d,uni(k,loin(P,f,(x,y,w,h,e)),loin(P,f,(x,y+h*.72,w*1.06,h*.30,e+.014))))
        return d
    return g
def tuyau(P,pts,r):return uni(.01,*[cap(P,a,b,r,r) for a,b in zip(pts,pts[1:])])
# ---- les membres communs, avec une épaisseur
def bras(e=0,f=.018,y0=-.15):
    def g(P):q=uni(.08,cap(P,(.47,.655,.028),(.60,.545,.02),.134+e,.134+e),cap(P,(.612,.50,.02),(.70,.0,.04),.134+e,.143+e));return np.maximum(q-f*plis(P,2.5,2)*(.3+ss(.45,.05,Y(P)))*ss(-.14,-.02,Y(P)),y0-Y(P))
    return g
def avantbras(e=0,f=.014,bas=-.575,poignet=.080):
    def g(P):q=uni(.06,cap(P,(.69,.0,.045),(.722,-.27,.005),.142+e,.138+e),cap(P,(.722,-.27,.005),W_,.110+e,poignet+e*.6));return np.maximum(q-f*plis(P,2.6,3.1)*ss(bas+.02,bas+.16,Y(P)),bas-Y(P))
    return g
def haut_jambe(e=0,f=.019):
    def g(P):q=uni(.08,cap(P,H_,(.262,-1.74,-.01),.198+e,.172+e),sup(P,(.246,-1.12,-.01),(.200+e,.45,.215+e)));return np.maximum(q-f*plis(P,2.5,.9)*(.35+ss(-1.15,-1.6,Y(P)))*ss(-1.88,-1.75,Y(P)),-1.9-Y(P))
    return g
def bas_jambe(e=0,f=.018,bas=-2.46,large=.0,serre=.05):
    def g(P):y=Y(P);q=uni(.08,cap(P,(.262,-1.70,-.01),(.27,-2.2,.0),.172+e,.158+e+large),cap(P,(.27,-2.2,.0),(.274,bas+.06,.0),.158+e+large,.150+e+large));return np.maximum(q-f*plis(P,2.5,2.2)*(.3+ss(-1.9,-2.2,y))+serre*ss(bas+.12,bas-.01,y),bas-y)
    return g
def bottes(tri=(150,230,110),haut=-2.28):
    tige_=lambda P:np.maximum(uni(.05,cap(P,(.27,-2.2,.03),K_,.130,.112),cap(P,(.27,-2.6,.04),(.272,-2.72,.0),.115,.12)),np.maximum(Y(P)-haut,-2.78-Y(P)))
    T('RightLowerLeg_Corps','Botte',tige_,(.08,-2.82,-.2),(.46,haut+.04,.24),.014,tri[0],(('Lacets',lambda P:lacets(P,0)-.010),))
    T('RightFoot_Corps','Botte',pied,(.1,-2.98,-.5),(.44,-2.48,.24),.014,tri[1],(('Lacets',lambda P:lacets(P,1)-.014),));T('RightFoot_Corps','Semelle',lambda P:np.maximum(np.maximum(uni(.06,sup(P,(.275,-2.94,-.21),(.15,.065,.255),3.6),sup(P,(.275,-2.94,.055),(.13,.065,.14),3.6)),-3.-Y(P)),Y(P)+2.905),(.1,-3.02,-.5),(.45,-2.88,.24),.013,tri[2],(('Semelle',semelle),))
def gants(tri=430,det=()):T('RightHand_Corps','Gant',main,(.54,-1.24,-.30),(.90,-.54,.14),.0098,tri,det)
def base_bassin(tri=230,e=0):T('LowerTorso_Corps','Pantalon',lambda P:bassin(P)-e,(-.6,-1.24,-.46),(.6,-.06,.46),.022,tri)
def bonnet(P):
    x,y,z=P[...,0],P[...,1],P[...,2];a=np.arctan2(z,x+1e-9);c=.006*np.cos(a*34);w=1.665+.07*ss(-.1,.25,z)*-1+.03*ss(.05,-.25,z)
    return uni(.02,np.maximum(lisse(P)-.046-c*.6-.035*ss(1.72,1.9,y),w-.03-y),np.maximum(lisse(P)-.070-c,np.abs(y-w)-.058))
def cagoule_(h):return lambda P:np.maximum(moins(.012,uni(.05,lisse(P)-.026,cap(P,(0,1.0,.02),(0,1.25,.02),.185,.19))-.008*plis(P,3.2,2.5)*ss(1.5,1.38,Y(P)),fente(P,h,.190)),.93-Y(P))
def tete_masquee(h,tri=430):T('Head_Masque','Masque',cagoule_(h),(-.36,.88,-.46),(.36,1.98,.38),.013,tri);T('Head_Bonnet','Bonnet',bonnet,(-.44,1.5,-.46),(.44,2.12,.46),.013,470)
def tronc(l,p,ep,f,g,bas=.0): # un vêtement de buste : demi-largeur, profondeur, épaisseur d'épaule
    return lambda P:np.maximum(uni(.10,sup(P,(0,.29,0),(l,.61,p),2.5),sup(P,(0,-.36,0),(l+bas,.42,p+.022),2.8),cap(np.stack([X(P),Y(P),ZZ(P)],-1),(0,.74,.03),(.43,.655,.03),.150+ep,.142+ep))-f*plis(P,2.3,g),-.63-Y(P))
def jupe(l,p,bas,haut=-.46,f=.012,n=2.9):return lambda P:np.maximum(np.maximum(sup(P,(0,-.70,0),(l,.66,p),n)-f*plis(P,2.3,8),bas-Y(P)),Y(P)-haut)
def ceinturon(f,y=-.60,h=.052,e=.026,tri=170,boite_=True):
    T('LowerTorso_Corps','Ceinture',anneau(f,e,y,h),(-.62,y-.1,-.5),(.62,y+.1,.5),.015,tri)
    zc=-float(-min(z for z in np.linspace(-.6,0,240) if f(V(0,y,z)[None])[0]-e<0));S.zc=zc
    if boite_:T('LowerTorso_Corps','Metal',lambda P:boucle(P-V(0,y+.6,zc+.312)),(-.2,y-.1,zc-.09),(.2,y+.1,zc+.07),.0085,80)
def bourses(f,L,tri=70,y=-.62): # des étuis carrés à la ceinture : (angle autour du corps, largeur, hauteur)
    for a,w,h in L:
        a=math.radians(a);u=V(math.sin(a),0,-math.cos(a));r=[k for k in np.linspace(.8,.1,300) if f((V(0,y,0)+u*k)[None])[0]<0][0];c=u*(r+.045)+V(0,y-.03,0);co,si=math.cos(a),math.sin(a)
        def g(P,c=c,co=co,si=si,w=w,h=h):q=P-c;q=np.stack([q[...,0]*co+q[...,2]*si,q[...,1],-q[...,0]*si+q[...,2]*co],-1);return uni(.006,sup(q,(0,0,0),(w,h,.062),5),sup(q,(0,h*.55,-.006),(w*1.07,h*.48,.066),6))
        T('LowerTorso_Corps','Etui',g,c-.24,c+.24,.012,tri)
def capuche_(P): # rabattue : deux épaisseurs de toile, ouvertes vers le haut, la pointe entre les omoplates
    z=ZZ(P);f=uni(.09,sup(P,(0,.98,.235),(.315,.135,.165),2.6),sup(P,(0,.80,.325),(.215,.215,.075),2.3));f=moins(.03,f,sup(P,(0,1.13,.215),(.235,.13,.115),2.6));return f-.010*plis(P,3.4,1.1)-.006*np.cos(X(P)*38)*ss(1.0,.7,Y(P))
def col_(P): # le col de toile, froncé, collé au cou
    a=np.arctan2(ZZ(P),P[...,0]+1e-9);f=uni(.05,sup(P,(0,.90,.03),(.345,.13,.29),2.3),sup(P,(0,1.00,.03),(.262,.115,.255),2.2))-.009*np.sin(a*17+3*np.sin(a*4))*ss(.80,.95,Y(P))-.007*plis(P,3.6,6);return np.maximum(f,.80+.10*X(P)-Y(P))
LAMPE=lambda dz:(lambda P:boitier(P-V(0,0,dz)),lambda P:lentille(P-V(0,0,dz)))
def bandes(teinte,L): # des bandes ternies { membre : hauteurs } : jaune sali au bord, gris au milieu
    def g(C,P,z,me,N):
        ok=np.isin(z,('Veste','Pantalon','Jupe','Manche','Patte'))
        for m,H in L.items():
            for h in H:
                d=np.abs(P[:,1]-h);k=(me==m)&ok;C[k&(d<.066)]=teinte;C[k&(d<.030)]=rgb(112,110,100)
        return C
    return g
# ==== 05 : l'opérateur
def operateur():
    v=tronc(.446,.322,.012,.014,5);S.torse=v;b=jupe(.462,.352,-.98)
    col=lambda P:col_(P)-.006
    pv=poches(v,[(.205,.36,.115,.115,.030),(-.205,.36,.115,.115,.030)]);T('UpperTorso_Corps','Veste',lambda P:uni(.008,v(P),pv(P)),(-.72,-.7,-.5),(.72,1.12,.5),.018,820,(('Patte',lambda P:np.maximum(np.maximum(v(P)-.014,np.abs(P[...,0]-.02)-.045),ZZ(P)+.05)),('Metal',lambda P:np.min([sup(P,(.02,h,-.33),(.014,.014,.06),2) for h in(.62,.44,.26,.08,-.10,-.28)],0))))
    T('UpperTorso_Corps','Col',col,(-.5,.7,-.46),(.5,1.26,.5),.018,300);T('UpperTorso_Capuche','Capuche',lambda P:capuche_(P)-.004,(-.42,.46,.0),(.42,1.28,.66),.018,300)
    y=np.linspace(-.44,.86,8);x=.225+.03*y;z=np.zeros(8)
    for s in(-1,1):
        for f in(-1,1):sangle(np.stack([s*(x-.034),y,z+f*.8],1),np.stack([s*(x+.034),y,z+f*.8],1),np.tile(V(0,0,-f),(8,1)),.03)
    a=np.linspace(0,2*math.pi,20,endpoint=False);u=np.stack([np.sin(a),0*a,np.cos(a)],1);sangle(-u*.85+V(0,.135,0),-u*.85+V(0,.20,0),u,.034,True)
    for q in S.SUBS:
        if q['nom']=='UpperTorso_Harnache':q['nom']='UpperTorso_Corps'
    l,g=LAMPE(-.012);T('UpperTorso_Corps','Lampe',l,(-.32,.28,-.5),(-.12,.56,-.33),.0075,60,(('Verre',g),))
    base_bassin();pb=poches(b,[(.225,-.79,.135,.125,.026),(-.225,-.79,.135,.125,.026)]);T('LowerTorso_Corps','Jupe',lambda P:uni(.008,b(P),pb(P)),(-.6,-1.04,-.52),(.6,-.4,.52),.019,420);ceinturon(b,-.58)
    T('RightUpperArm_Corps','Veste',bras(.008),(.32,-.24,-.3),(.96,.96,.34),.018,300);T('RightUpperArm_Corps','Poche',lambda P:np.maximum(bras(.008)(P)-.022,sup(P,(.86,.30,.02),(.14,.115,.1),6)),(.7,.14,-.14),(1.02,.46,.18),.013,40);T('RightLowerArm_Corps','Veste',avantbras(.006),(.48,-.7,-.26),(.98,.24,.3),.016,250);gants()
    j=haut_jambe();pj=lambda P:uni(.008,np.maximum(j(P)-.034,sup(P,(.47,-1.28,.0),(.14,.17,.14),7)),np.maximum(j(P)-.048,sup(P,(.47,-1.14,.0),(.15,.045,.15),7)))
    T('RightUpperLeg_Corps','Pantalon',j,(-.04,-2,-.34),(.6,-.52,.34),.019,310);T('RightUpperLeg_Corps','PocheP',pj,(.32,-1.5,-.2),(.66,-1.04,.2),.013,80);T('RightLowerLeg_Corps','Pantalon',bas_jambe(),(.0,-2.52,-.32),(.56,-1.46,.32),.018,290,(('Genou',lambda P:np.maximum(bas_jambe()(P)-.012,sup(P,(.26,-1.80,-.25),(.135,.20,.17),6))),));bottes();tete_masquee(.043)
# ==== 06 : le voyou
def voyou():
    c=tronc(.485,.352,.040,.0,5,.0);bourre=lambda P,k=15.2,g=0:.030*np.abs(np.cos((Y(P)+.02*np.sin(X(P)*9+g))*k/1.0))**.55-.006*plis(P,5.2,3)
    ouvert=lambda P:sup(P,(0,.18,-.42),(.118,1.1,.30),6)
    doud=lambda P:np.maximum(moins(.02,c(P)-bourre(P)+.012,ouvert(P)),-.52-Y(P));sweat=tronc(.415,.292,.0,.012,9);S.torse=sweat
    T('UpperTorso_Doudoune','Doudoune',doud,(-.78,-.62,-.52),(.78,1.0,.52),.019,1150,(('Fermeture',lambda P:np.maximum(np.maximum(doud(P)-.004,np.abs(X(P)-.135)-.016),np.maximum(ZZ(P)+.1,Y(P)-.80))),));T('UpperTorso_Corps','Sweat',lambda P:np.maximum(sup(P,(0,.16,-.02),(.40,.80,.292),2.6),np.maximum(np.abs(P[...,0])-.25,np.maximum(ZZ(P)+.12,np.abs(Y(P)-.13)-.74))),(-.32,-.7,-.42),(.32,.95,.0),.02,130)
    T('UpperTorso_Capuche','Sweat',lambda P:uni(.03,col_(P)-.022,capuche_(P-V(0,.02,.05))-.012),(-.52,.46,-.46),(.52,1.32,.72),.018,560)
    for s in(-1,1):T('UpperTorso_Corps','Cordon',lambda P,s=s:tuyau(P,((s*.075,.86,-.335),(s*.085,.62,-.345),(s*.075,.40,-.325)),.016),(s*.08-.06,.34,-.42),(s*.08+.06,.94,-.26),.011,60)
    base_bassin();o=jupe(.462,.352,-.735,-.42,.006);T('LowerTorso_Corps','Sweat',o,(-.6,-.82,-.5),(.6,-.34,.5),.02,190,(('Cote',lambda P:np.maximum(o(P)-.004,Y(P)+.645)),))
    e=bras(.036,0.);m=lambda P:e(P)-bourre(P,14.5)*ss(-.16,-.05,Y(P))+.012;T('RightUpperArm_Corps','Doudoune',m,(.3,-.24,-.36),(1.04,1.0,.4),.018,420);a=avantbras(.026,0.,-.50,.095);T('RightLowerArm_Corps','Doudoune',lambda P:a(P)-bourre(P,17.)*ss(-.50,-.40,Y(P))+.010,(.46,-.6,-.32),(1.02,.26,.36),.017,330);T('RightLowerArm_Corps','Sweat',lambda P:np.maximum(cap(P,C_,W_,.118,.098)-.004,np.maximum(Y(P)+.44,-.62-Y(P))),(.56,-.68,-.2),(.92,-.4,.16),.013,90)
    gants(430,(('Doigt',lambda P:np.maximum(main(P)-.001,Y(P)+.985)),))
    j=haut_jambe(-.002,.022);T('RightUpperLeg_Corps','Pantalon',j,(-.04,-2,-.34),(.6,-.52,.34),.019,310);T('RightUpperLeg_Corps','PocheP',lambda P:np.maximum(j(P)-.026,sup(P,(.46,-1.36,.03),(.14,.15,.13),7)),(.32,-1.56,-.18),(.64,-1.16,.22),.013,60);T('RightLowerLeg_Corps','Pantalon',bas_jambe(-.004,.024,-2.70,.0,.02),(.0,-2.76,-.32),(.56,-1.46,.32),.018,330)
    bk=lambda P:uni(.06,sup(P,(.275,-2.86,-.21),(.135,.105,.24),2.6),sup(P,(.275,-2.79,.03),(.120,.16,.14),2.6),cap(P,(.275,-2.66,.03),(.275,-2.78,-.05),.118,.118));T('RightFoot_Corps','Basket',lambda P:np.maximum(bk(P),-2.93-Y(P)),(.1,-2.98,-.5),(.45,-2.5,.24),.014,240,(('Lacets',lambda P:lacets(P,1)-.012),('Bande',lambda P:np.maximum(bk(P)-.006,np.maximum(np.abs(Y(P)+2.80+.25*(ZZ(P)+.1))-.022,np.abs(ZZ(P)+.06)-.10)))));T('RightFoot_Corps','Gomme',lambda P:np.maximum(np.maximum(uni(.06,sup(P,(.275,-2.93,-.21),(.152,.075,.258),3.6),sup(P,(.275,-2.93,.055),(.133,.075,.145),3.6)),-3.-Y(P)),Y(P)+2.885),(.1,-3.02,-.5),(.45,-2.86,.24),.013,110)
    et=lambda P:uni(.01,sup(P,(.500,-1.02,-.03),(.050,.20,.105),4),np.maximum(cap(P,(.505,-1.16,-.03),(.50,-1.30,-.04),.062,.045),0*Y(P)-1));cr=lambda P:uni(.008,sup(P,(.505,-.80,.045),(.030,.085,.050),4),sup(P,(.505,-.84,-.03),(.032,.045,.10),5))
    T('RightUpperLeg_Holster','Holster',et,(.40,-1.4,-.2),(.6,-.76,.14),.012,170,(),True);T('RightUpperLeg_Holster','Arme',cr,(.44,-.94,-.18),(.57,-.68,.14),.0095,110,(),True)
    for h in(-1.02,-1.20):T('RightUpperLeg_Holster','Holster',anneau(j,.018,h,.024),(-.04,h-.06,-.36),(.6,h+.06,.36),.013,90,(),True)
    tete_masquee(.052)
# ==== 03, 04 : le pompier
def feu():
    v=tronc(.468,.345,.018,.012,5);S.torse=v;b=jupe(.488,.382,-1.02,-.44,.010,3.1);mt=lambda P:montant(P,1.03,.232)
    pv=poches(v,[(.215,.44,.10,.125,.036),(-.24,-.22,.12,.11,.028),(.24,-.22,.12,.11,.028)]);T('UpperTorso_Corps','Veste',lambda P:uni(.02,uni(.008,v(P),pv(P)),mt(P)),(-.74,-.7,-.52),(.74,1.2,.5),.019,960,(('Patte',lambda P:np.maximum(np.maximum(v(P)-.015,np.abs(P[...,0]-.03)-.07),np.maximum(ZZ(P)+.05,Y(P)-.95))),('Metal',lambda P:np.maximum(v(P)-.034,np.min([sup(P,(.03,h,-.36),(.060,.018,.09),6) for h in(.66,.40,-.06,-.40)],0)))))
    y=np.linspace(-.40,.88,8);x=.245+.02*y;z=np.zeros(8)
    for s in(-1,1):
        for f in(-1,1):sangle(np.stack([s*(x-.042),y,z+f*.8],1),np.stack([s*(x+.042),y,z+f*.8],1),np.tile(V(0,0,-f),(8,1)),.034)
    for q in S.SUBS:
        if q['nom']=='UpperTorso_Harnache':q['nom']='UpperTorso_Corps'
    l,g=LAMPE(-.035);T('UpperTorso_Corps','Lampe',lambda P:uni(.006,l(P),cap(P,(-.245,.50,-.42),(-.245,.66,-.40),.012,.009)),(-.33,.28,-.53),(-.12,.7,-.34),.0075,90,(('Verre',g),))
    base_bassin(230,.0);T('LowerTorso_Corps','Jupe',b,(-.62,-1.08,-.54),(.62,-.38,.54),.021,230);ceinturon(b,-.585,.045,.022);bourses(b,((44,.075,.095),(-44,.075,.095)),70)
    zz=S.zc;T('LowerTorso_Corps','Metal',lambda P:np.maximum(np.abs(np.sqrt(((P[...,0]-.20)/.045)**2+((Y(P)+.76)/.085)**2)-1)*.045-.011,np.abs(ZZ(P)-zz-.015)-.012),(.13,-.87,zz-.05),(.27,-.64,zz+.08),.0065,90)
    T('RightUpperArm_Corps','Veste',bras(.022,.012),(.3,-.24,-.32),(1.0,.98,.36),.018,310);T('RightLowerArm_Corps','Veste',avantbras(.022,.010,-.60,.108),(.46,-.68,-.3),(1.0,.26,.32),.017,270);gants()
    j=haut_jambe(.022,.014);T('RightUpperLeg_Corps','Pantalon',j,(-.06,-2,-.36),(.62,-.5,.36),.02,310);T('RightUpperLeg_Corps','PocheP',lambda P:uni(.008,np.maximum(j(P)-.030,sup(P,(.49,-1.32,.0),(.14,.16,.14),7)),np.maximum(j(P)-.044,sup(P,(.49,-1.19,.0),(.15,.045,.15),7))),(.34,-1.54,-.2),(.68,-1.10,.2),.013,80)
    bj=bas_jambe(.020,.012,-2.66,.018,.0);T('RightLowerLeg_Corps','Pantalon',bj,(.0,-2.72,-.34),(.58,-1.46,.34),.019,310,(('Genou',lambda P:np.maximum(bj(P)-.014,sup(P,(.26,-1.86,-.25),(.145,.20,.19),6))),));bottes((70,250,120),-2.5)
    # tête : cagoule ignifugée, demi-masque respirateur, écran, casque
    T('Head_Masque','Masque',cagoule_(.085),(-.36,.88,-.46),(.36,1.98,.38),.014,330)
    resp=lambda P:uni(.018,np.maximum(np.maximum(lisse(P)-.062,sup(P,(0,1.335,-.32),(.150,.150,.20),2.6)),0*Y(P)-1),cap(P,(0,1.355,-.33),(0,1.335,-.455),.072,.066),cap(sym(P),(.10,1.33,-.29),(.165,1.285,-.375),.050,.056));T('Head_Respirateur','Caoutchouc',resp,(-.26,1.14,-.56),(.26,1.52,-.1),.011,420,(('Metal',lambda P:np.maximum(np.abs(np.hypot(P[...,0],Y(P)-1.336)-.058)-.010,ZZ(P)+.44)),('Fente',lambda P:np.maximum(np.hypot(P[...,0],Y(P)-1.336)-.042,ZZ(P)+.45)),))
    cadre_=lambda P:np.maximum(lisse(P)-.070,np.maximum(np.abs(sup(P,(0,1.545,-.30),(.235,.115,.32),3.4))-.018,ZZ(P)+.04));T('Head_Respirateur','Caoutchouc',cadre_,(-.36,1.36,-.46),(.36,1.74,.0),.0115,230)
    T('Head_Visiere','Vitre',lambda P:np.maximum(np.maximum(np.abs(lisse(P)-.055)-.006,sup(P,(0,1.545,-.30),(.222,.103,.30),3.4)),ZZ(P)+.06),(-.34,1.40,-.44),(.34,1.70,.0),.010,130)
    def ca(P):
        x,y,z=P[...,0],Y(P),ZZ(P);d=np.maximum(sup(P,(0,1.675,.03),(.375,.385,.43),2.25),1.665-y);Q=np.stack([x,y+.15*ss(.02,.60,z)+.05*ss(-.3,-.6,z),z],-1);bo=sup(Q,(0,1.675,.09),(.44,.030,.55),2.25);ar=np.maximum(np.minimum(np.abs(x),np.abs(np.abs(x)-.18-.0*y))-.020,np.maximum(sup(P,(0,1.675,.03),(.395,.408,.452),2.25),1.70-y))
        return uni(.016,d,bo,ar)
    ec=lambda P:uni(.01,np.maximum(sup(P,(0,1.86,-.385),(.095,.125,.055),3.2),0*Y(P)-1));T('Head_Casque','Casque',ca,(-.54,1.40,-.62),(.54,2.14,.72),.0145,620,(('Jaune',lambda P:np.maximum(ca(P)-.006,np.maximum(np.abs(Y(P)-1.755)-.026,np.abs(np.mod(np.arctan2(P[...,0],-ZZ(P))+.35,.7)-.35)*.4-.085))),));T('Head_Casque','Ecusson',ec,(-.14,1.7,-.48),(.14,2.02,-.28),.011,90,(('Jaune',lambda P:np.maximum(ec(P)-.004,np.abs(np.hypot(P[...,0],Y(P)-1.87)-.052)-.010)),))
# ==== 01 : le docteur de la peste
def peste():
    v=tronc(.418,.296,.0,.011,7);S.torse=v
    T('UpperTorso_Corps','Veste',v,(-.7,-.7,-.46),(.7,1.0,.46),.02,480,(('Patte',lambda P:np.maximum(np.maximum(v(P)-.014,np.abs(P[...,0])-.10),ZZ(P)+.05)),('Metal',lambda P:np.min([np.maximum(v(P)-.028,sup(sym(P),(.075,h,-.30),(.024,.018,.09),4)) for h in(.10,-.08,-.26,-.44)],0))))
    def pel(P): # la pèlerine, aux bords déchirés
        x,y,z=P[...,0],Y(P),ZZ(P);a=np.arctan2(z,x+1e-9);t=ss(.95,.15,y);R=np.stack([x/(1+.0*t),y,z],-1);d=uni(.07,sup(R,(0,.56,.02),(.72,.52,.41),2.25),sup(P,(0,1.0,.02),(.27,.16,.26),2.1))-.020*np.sin(a*11+1.5*np.sin(a*3))*ss(.85,.2,y)-.006*plis(P,3,4)
        bas=.235+.030*np.sin(a*7)+.035*np.abs(np.sin(a*16+1))+.018*np.sin(a*41);return np.maximum(np.maximum(d,-(d+.030)*1.0-9*(y>.72)),bas-y)
    T('UpperTorso_Pelerine','Pelerine',pel,(-.80,.12,-.5),(.80,1.22,.54),.017,900,(('Metal',lambda P:np.min([np.maximum(pel(P)-.016,sup(sym(P),(.05,h,-.40),(.040,.012,.12),4)) for h in(.78,.62,.46)],0)),))
    base_bassin(200);b=jupe(.418,.318,-.90,-.46,.009,2.5);T('LowerTorso_Corps','Jupe',b,(-.56,-.98,-.48),(.56,-.4,.48),.021,200);ceinturon(b,-.60,.050,.022);bourses(b,((52,.085,.100),(-52,.085,.100)),70)
    def pan(haut,bas,lo,dech): # un pan de manteau, taillé pour un os ; ouvert devant
        def g(P):
            x,y,z=P[...,0],Y(P),ZZ(P);t=ss(-.7,-2.5,y);Q=np.stack([(x-.205)/(1+.22*t),y,z/(1+.30*t)],-1);d=sup(Q,(0,-1.5,0),(.245,2.2,.285),2.8)-.013*np.sin(x*22+z*13+y)*ss(-.9,-1.7,y);d=np.maximum(d,-x-.004)
            d=np.maximum(d,-np.maximum(d+.040,0*y-1)-9*(y>lo));d=np.maximum(d,-sup(P,(0,-1.9,-.42),(.07,1.2,.26),4)) # creux dessous, ouvert devant
            a=np.arctan2(z,x-.2);return np.maximum(np.maximum(d,y-haut),bas+dech*(.045*np.abs(np.sin(a*4.3+.7))+.05*np.abs(np.sin(a*9))+.02*np.sin(a*23))-y)
        return g
    T('RightUpperLeg_Pan','Pan',pan(-.66,-1.86,-1.62,0),(-.06,-1.92,-.5),(.64,-.6,.5),.019,360);T('RightLowerLeg_Pan','Pan',pan(-1.66,-2.60,-1.76,1),(-.06,-2.66,-.52),(.66,-1.6,.52),.018,520)
    T('RightUpperArm_Corps','Veste',bras(-.002,.012),(.32,-.24,-.28),(.94,.94,.32),.018,250);T('RightLowerArm_Corps','Veste',avantbras(-.006,.010),(.48,-.66,-.24),(.96,.24,.28),.017,180)
    cr=lambda P:np.maximum(manche(P,.018+.055*ss(-.62,-.26,Y(P))),np.maximum(Y(P)+.25+.03*np.sin(np.arctan2(ZZ(P),P[...,0]-.72)*2),-.69-Y(P)));T('RightLowerArm_Corps','Cuir',cr,(.48,-.74,-.28),(1.0,-.2,.28),.0135,190,(('Ceinture',lambda P:np.maximum(cr(P)-.012,np.minimum(np.abs(Y(P)+.36),np.abs(Y(P)+.56))-.018)),));gants()
    j=haut_jambe(-.022,.012);T('RightUpperLeg_Corps','Pantalon',j,(-.02,-2,-.32),(.56,-.56,.32),.021,170);T('RightLowerLeg_Corps','Pantalon',bas_jambe(-.018,.010,-2.3,0,.02),(.04,-2.36,-.28),(.52,-1.5,.28),.021,130);bottes((170,230,110),-2.06)
    # tête : capuche serrée, masque d'os, chapeau
    cg=lambda P:np.maximum(moins(.03,uni(.09,sup(P,(0,1.56,.05),(.325,.375,.35),2.2),cap(P,(0,.98,.05),(0,1.30,.05),.30,.265))-.014*plis(P,2.4,1.1),sup(P,(0,1.49,-.36),(.235,.36,.25),2.5)),.90-Y(P));T('Head_Capuchon','Capuchon',cg,(-.46,.84,-.46),(.46,2.0,.52),.016,430)
    def be(P):
        q=sym(P);f=np.maximum(uni(.05,lisse(P)-.030),ZZ(P)+.02);f=uni(.06,f,cap(P,(0,1.45,-.26),(0,1.33,-.47),.122,.082),cap(P,(0,1.33,-.47),(0,1.10,-.72),.082,.018));f=moins(.012,f,cap(P,(-.09,1.255,-.52),(.09,1.255,-.52),.004,.004));return np.maximum(f,1.18-.30*ss(-.30,-.40,ZZ(P))-Y(P))
    lu=lambda P:(lambda q:np.maximum(np.abs(np.hypot(q[...,0]-.108,Y(P)-1.535)-.060)-.014,np.abs(ZZ(P)+.325)-.045))(sym(P));ve=lambda P:(lambda q:np.maximum(np.hypot(q[...,0]-.108,Y(P)-1.535)-.056,np.abs(ZZ(P)+.315)-.030))(sym(P))
    T('Head_Bec','Os',be,(-.32,.98,-.80),(.32,1.94,.04),.0125,560,(('Couture',lambda P:np.maximum(be(P)-.001,np.maximum(np.abs(P[...,0])-.006,ZZ(P)+.30))),));T('Head_Bec','Metal',lu,(-.22,1.44,-.40),(.22,1.66,-.24),.0095,260);T('Head_Bec','Verre',ve,(-.20,1.45,-.37),(.20,1.64,-.26),.0105,90)
    def ch(P):
        x,y,z=P[...,0],Y(P),ZZ(P);a=np.arctan2(z,x+1e-9);r=np.hypot(x,z);Q=np.stack([x,y-.020*np.sin(a*2+.6)*ss(.3,.7,r)+.05*ss(.35,.75,r),z],-1);return uni(.022,sup(Q,(0,1.765,.02),(.74,.022,.74),2.05),np.maximum(sup(P,(0,1.90,.03),(.315,.235,.325),4.5),1.74-y))
    T('Head_Chapeau','Chapeau',ch,(-.84,1.6,-.82),(.84,2.2,.86),.016,480,(('Ruban',lambda P:np.maximum(ch(P)-.010,np.maximum(np.abs(Y(P)-1.825)-.035,np.hypot(P[...,0],ZZ(P))-.36))),))
# ==== 02 : le furtif
def furtif():
    v=tronc(.422,.292,.010,.004,2);S.torse=v
    def plaque_(L,e,f): # des plaques en relief, chanfreinées : (x, y, demi-largeur, demi-hauteur, penchant)
        def g(P):
            q=sym(P);d=9.
            for x,y,w,h,a in L:u=q[...,0]-x;k=Y(P)-y-a*u;d=np.minimum(d,np.maximum(np.abs(u)-w,np.abs(k)-h))
            return np.maximum(np.maximum(f(P)-e,d),f(P)-e+.030*ss(-.020,.0,d))
        return g
    pec=plaque_([(.170,.52,.155,.150,.30)],.052,v);abd=plaque_([(.095,.255,.092,.060,.42),(.095,.105,.090,.060,.42),(.090,-.045,.086,.060,.42),(.084,-.195,.080,.058,.42),(.275,.16,.070,.10,.6),(.262,-.07,.066,.10,.6),(.250,-.30,.060,.09,.6)],.036,v)
    T('UpperTorso_Corps','Veste',v,(-.7,-.7,-.46),(.7,1.0,.46),.021,380);T('UpperTorso_Corps','Plaque',lambda P:np.maximum(pec(P),ZZ(P)+.02),(-.4,.3,-.42),(.4,.8,.0),.012,360);T('UpperTorso_Corps','Plaque',lambda P:np.maximum(abd(P),ZZ(P)+.02),(-.42,-.46,-.42),(.42,.42,.0),.0115,760)
    def cape_(P):
        x,y,z=P[...,0],Y(P),ZZ(P);t=ss(.9,-1.05,y);zc=.335+.12*t+.026*np.cos(x*17)*t+.010*np.sin(x*31+y*2)*t-.60*x*x*(1-.35*t);bas=-1.02+.16*np.abs(np.sin(x*6.6))+.035*np.abs(np.sin(x*19+1))-.05;f=np.maximum(np.maximum(np.abs(z-zc)-.017,X(P)-.44-.10*t),np.maximum(bas-y,y-.92))
        return uni(.05,f,np.maximum(uni(.07,sup(P,(0,.82,.03),(.60,.20,.335),2.3),sup(P,(0,.99,.03),(.285,.13,.285),2.1))-.012*plis(P,2.4,3),.71+.13*X(P)+.10*ss(-.0,-.3,z)-y))
    T('UpperTorso_Cape','Cape',cape_,(-.74,-1.2,-.44),(.74,1.2,.68),.0185,760)
    b=lambda P:bassin(P);T('LowerTorso_Corps','Pantalon',b,(-.6,-1.24,-.46),(.6,-.06,.46),.022,210);cb=lambda P:sup(P,(0,-.66,0),(.408,.50,.318),2.6);ceinturon(cb,-.60,.062,.022);bourses(cb,((26,.052,.075),(50,.058,.080),(74,.058,.080),(-26,.052,.075),(-50,.058,.080),(-74,.058,.080)),50,-.60)
    e=bras(-.006,.006);ep=lambda P:np.minimum(np.maximum(e(P)-.060,sup(P,(.60,.60,.02),(.21,.115,.24),4)),np.maximum(e(P)-.042,sup(P,(.69,.40,.02),(.21,.095,.24),5)));T('RightUpperArm_Corps','Veste',e,(.32,-.24,-.3),(.96,.96,.34),.018,230);T('RightUpperArm_Corps','Plaque',lambda P:np.maximum(ep(P),.50-P[...,0]),(.46,.24,-.24),(.96,.88,.28),.0135,230)
    a=avantbras(-.008,.005);gd=lambda P:np.maximum(np.maximum(a(P)-.036,sup(P,(.80,-.27,.0),(.16,.235,.20),5)),0*Y(P)-1);ai=lambda P:np.min([np.maximum(np.abs(ZZ(P)-.09-.05*0)-.012,np.maximum(np.maximum(.80-P[...,0],P[...,0]-.905+.9*np.abs(Y(P)-h-.02)),np.abs(Y(P)-h)-.055)) for h in(-.14,-.27,-.40)],0);T('RightLowerArm_Corps','Veste',a,(.48,-.66,-.24),(.96,.24,.28),.017,200);T('RightLowerArm_Corps','Plaque',lambda P:uni(.004,gd(P),ai(P)),(.62,-.54,-.24),(.96,.0,.24),.0115,260);gants()
    j=haut_jambe(-.014,.008);cu_=lambda P:np.minimum(np.maximum(j(P)-.030,sup(P,(.27,-1.10,-.22),(.135,.20,.17),6)),np.maximum(j(P)-.026,sup(P,(.27,-1.44,-.22),(.125,.10,.17),6)));T('RightUpperLeg_Corps','Pantalon',j,(-.02,-2,-.32),(.58,-.54,.32),.019,250);T('RightUpperLeg_Corps','Plaque',cu_,(.1,-1.6,-.34),(.44,-.86,.0),.0125,170)
    k=bas_jambe(-.012,.006,-2.42,0,.03);ge=lambda P:np.minimum(np.maximum(k(P)-.050,sup(P,(.262,-1.76,-.2),(.125,.135,.19),3.4)),np.maximum(k(P)-.032,sup(P,(.268,-2.10,-.2),(.105,.185,.17),5)));T('RightLowerLeg_Corps','Pantalon',k,(.02,-2.48,-.3),(.54,-1.46,.3),.018,220);T('RightLowerLeg_Corps','Plaque',ge,(.1,-2.34,-.34),(.44,-1.56,.0),.0125,210);bottes((130,230,110))
    T('LeftUpperLeg_Holster','Holster',lambda P:uni(.01,sup(P,(-.475,-1.06,.0),(.050,.17,.085),4.5),sup(P,(-.475,-.92,.0),(.055,.05,.09),5)),(-.6,-1.3,-.14),(-.38,-.8,.14),.012,90,(),True)
    # tête : une cagoule rigide sans oreilles ni emblème ; l'arcade et l'arête du nez marquées
    def cw(P):
        q=sym(P);f=uni(.05,lisse(P)-.032,cap(P,(0,1.0,.02),(0,1.25,.02),.195,.198));f=uni(.022,f,cap(q,(.02,1.560,-.318),(.19,1.640,-.215),.030,.024),cap(P,(0,1.58,-.325),(0,1.44,-.372),.020,.030),cap(q,(.05,1.375,-.31),(.215,1.43,-.19),.024,.018),cap(P,(0,1.90,-.14),(0,1.80,.24),.022,.024));f=moins(.016,f,cap(q,(.055,1.522,-.375),(.165,1.560,-.315),.034,.030));f=moins(.008,f,cap(q,(.0,1.350,-.352),(.075,1.342,-.318),.007,.006));return np.maximum(f,.93-Y(P))
    T('Head_Cagoule','Cagoule',cw,(-.36,.88,-.46),(.36,2.0,.38),.0115,760,());T('Head_Cagoule','Regard',lambda P:(lambda q:np.maximum(lisse(P)-.026,np.maximum(np.abs(Y(P)-1.534-.30*(q[...,0]-.11))-.021+.10*np.abs(q[...,0]-.105),np.abs(q[...,0]-.112)-.048)))(sym(P)),(-.2,1.48,-.40),(.2,1.60,-.2),.0075,60)
# ==== couleurs
A_,AR,BO=rgb(40,42,47),rgb(58,62,70),rgb(74,36,36) # anthracite, ardoise, bordeaux séché
NEUTRE=dict(v=A_,m=rgb(38,38,41),g=rgb(38,35,33),b=rgb(38,34,31),l=A_,s=rgb(70,62,50),d=.5,h=rgb(30,28,27))
JAUNE=rgb(118,100,42)
def feu_peint(C,P,z,me,N):
    C=bandes(JAUNE,dict(UpperTorso=(.10,),LowerTorso=(-.90,),RightUpperArm=(.14,),RightLowerArm=(-.42,),RightLowerLeg=(-2.36,)))(C,P,z,me,N);return C
def voyou_peint(C,P,z,me,N):
    k=(z=='Doudoune')&(me=='RightUpperArm')&(P[:,1]>.02)&(P[:,1]<.40);C[k]=rgb(66,34,34);return C
TENUES=dict(
 operateur=(operateur,{'operateur':dict(NEUTRE,toile='serge',v=rgb(56,57,58),p=rgb(84,79,67),d=.6,zones=dict(Jupe=rgb(56,57,58),Capuche=rgb(50,51,52),Col=rgb(48,49,50),Masque=rgb(26,27,29),Bonnet=rgb(34,35,37),PocheP=rgb(80,75,63),Genou=rgb(70,65,55)))}),
 voyou=(voyou,{'voyou':dict(NEUTRE,toile='coton',v=rgb(47,48,51),p=rgb(47,48,51),d=.55,peint=voyou_peint,zones=dict(Fermeture=rgb(104,94,74),Cote=rgb(60,34,34),Doudoune=rgb(37,38,42),Sweat=rgb(72,40,40),Cordon=rgb(110,100,88),Masque=rgb(27,28,30),Bonnet=rgb(36,36,38),PocheP=rgb(45,46,49),Doigt=rgb(170,130,108),Basket=rgb(66,34,33),Gomme=rgb(92,86,78),Bande=rgb(98,90,80),Holster=rgb(33,31,30),Arme=rgb(44,45,48)))}),
 feu=(feu,{'feu':dict(NEUTRE,toile='ciree',v=rgb(92,40,38),p=rgb(88,40,38),d=.75,s=rgb(44,34,30),peint=feu_peint,zones=dict(Jupe=rgb(92,40,38),Masque=rgb(44,41,40),PocheP=rgb(80,37,35),Genou=rgb(48,44,42),Casque=rgb(84,36,34),Ecusson=rgb(58,46,34),Jaune=JAUNE,Caoutchouc=rgb(30,31,33),Fente=rgb(12,12,13),Vitre=rgb(112,118,118))),
          'feu_bleu':dict(NEUTRE,toile='ciree',v=rgb(42,48,64),p=rgb(40,45,59),d=.7,s=rgb(52,46,38),g=rgb(58,50,40),peint=feu_peint,zones=dict(Jupe=rgb(42,48,64),Masque=rgb(40,41,46),PocheP=rgb(37,42,55),Genou=rgb(42,42,44),Casque=rgb(36,37,41),Ecusson=rgb(66,64,58),Jaune=JAUNE,Caoutchouc=rgb(30,31,33),Fente=rgb(12,12,13),Vitre=rgb(112,118,118)))}),
 peste=(peste,{'peste':dict(NEUTRE,toile='cuir',cuir=1,v=rgb(38,36,36),p=rgb(34,33,34),d=.5,s=rgb(74,64,52),froisse=.16,zones=dict(Jupe=rgb(38,36,36),Pan=rgb(37,35,35),Pelerine=rgb(38,36,36),Capuchon=rgb(34,33,34),Cuir=rgb(42,36,32),Etui=rgb(64,46,36),Ceinture=rgb(60,44,35),Metal=rgb(54,52,50),Os=rgb(132,124,107),Couture=rgb(66,58,46),Verre=rgb(20,22,22),Chapeau=rgb(36,34,33),Ruban=rgb(56,44,35)))}),
 rodeur=(furtif,{'rodeur':dict(NEUTRE,toile='technique',v=rgb(46,48,53),p=rgb(47,49,54),d=.4,s=rgb(74,70,64),g=rgb(34,34,36),zones=dict(Plaque=rgb(40,41,45),Cape=rgb(38,38,41),Cagoule=rgb(31,32,35),Regard=rgb(150,150,144),Fente=rgb(17,17,19),Etui=rgb(52,50,48),Ceinture=rgb(56,53,49),Holster=rgb(35,33,32)))}))
S.TOILE+=['Jupe','Capuche','Sweat','Doudoune','Bonnet','PocheP','Genou','Cordon','Manche','Couture','Cote'];S.CUIRS+=['Basket','Holster','Ceinture'];S.CUIRS.remove('Harnais');S.TOILE+=['Harnais','Pelerine','Pan','Cape'];S.METAUX+=['Arme','Fermeture']
def faire(nom):
    fn,VAR=TENUES[nom];bpy.ops.wm.read_factory_settings(use_empty=True);S.SUBS.clear();fn();F=[q['f'] for q in S.SUBS]
    def tout(P):
        d=np.full(P.shape[:-1],9.);Q=np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)
        for q in S.SUBS:d=np.minimum(d,q['f'](Q if q['nom'].startswith('Right') else P))
        return d
    S.tout=tout;S.SKINS=VAR;S.GROS_TETE=1.35;vide();L=objets();cartes,couleurs,_,sauve=None,None,None,None
    cartes,couleurs,_,sauve=S.peindre(L);Q=assembler(L);D='/tmp/tenue_'+nom;os.makedirs(D,exist_ok=True)
    for k,im in cartes.items():sauve(im,os.path.join(D,'Survivant_%s.png'%k))
    for k,im in couleurs.items():sauve(im,os.path.join(D,'Survivant_%s_ColorMap.png'%k))
    np.savez_compressed('/tmp/tenue_%s.npz'%nom,**{k+'|'+str(i):a for k,q in Q.items() for i,a in enumerate(q)});tri={k:len(q[1]) for k,q in Q.items()};print('TENUE',nom,len(Q),'pièces',sum(tri.values()),'triangles',tri,flush=True)
    def reperes(J):
        for n,p in(('RepO',(0,0,0)),('RepX',(1,0,0)),('RepY',(0,1,0))):bpy.ops.mesh.primitive_cube_add(size=.04,location=(p[0],-p[2],p[1]));o=bpy.context.object;o.name=o.data.name=n;bpy.ops.object.transform_apply(location=True);J.append(dict(n=n,t=[.04]*3,c=list(p),tri=12))
    def sortir(f,J):json.dump(dict(pieces=J),open(f+'.json','w'));bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=92)
    for k,var in enumerate(VAR):
        vide();J=[];m=matiere(var,D)
        if k==0:
            for n,q in Q.items():maillage(n,*q,m);a,b=q[0].min(0),q[0].max(0);J.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(q[1])))
            reperes(J);sortir(os.path.join(MM,'tenue_'+nom),J);vide();J=[]
        if k or nom=='base':bpy.ops.mesh.primitive_cube_add(size=.2);o=bpy.context.object;o.name=o.data.name='Matiere';o.data.materials.append(m);J.append(dict(n='Matiere',t=[.2]*3,c=[0,0,0],tri=12));reperes(J);sortir(os.path.join(MM,'pbr_'+var),J)
def planche(f):
    import mathutils
    vide();O=PLANCHE or [('peste','peste'),('rodeur','rodeur'),('feu','feu'),('feu','feu_bleu'),('operateur','operateur'),('voyou','voyou')];Z0=np.load('/tmp/survivant_q.npz');dos=float(os.environ.get('TOUR',0));TX=os.path.join(ICI,'..','..','modeles','survivant','textures');seuls=os.environ.get('SKINS');O=[o for o in O if not seuls or o[1] in seuls.split()]
    for k,(t,var) in enumerate(O):
        e=bpy.data.objects.new('e',None);bpy.context.scene.collection.objects.link(e);e.location=((len(O)/2-.5-k)*float(os.environ.get("PAS",2.15)),0,0);e.rotation_euler=(0,0,math.radians(dos))
        for src,m in((Z0,matiere('noir',TX) if Z0.files else None),(np.load('/tmp/tenue_%s.npz'%t),matiere(var,'/tmp/tenue_'+t))):
            G={}
            for q in src.files:a,b=q.split('|');G.setdefault(a,{})[int(b)]=src[q]
            for n,q in G.items():
                if src is Z0 and n not in('Head_Corps','Head_Calme'):continue
                o=maillage(n,q[0],q[1],q[2],q[3],m);o.parent=e
                if n=='Head_Visiere':
                    v=m.copy();v.node_tree.nodes['Principled BSDF'].inputs['Alpha'].default_value=.22;o.data.materials[0]=v
    Sc=bpy.context.scene;Sc.render.engine='CYCLES';Sc.cycles.samples=24;Sc.cycles.use_denoising=True;Sc.render.resolution_x,Sc.render.resolution_y=int(os.environ.get('W',1700)),int(os.environ.get('H',720));Sc.view_settings.view_transform='AgX'
    w=bpy.data.worlds.new('w');Sc.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.4,.45,.52,1);w.node_tree.nodes['Background'].inputs[1].default_value=.42;bpy.ops.mesh.primitive_plane_add(size=60,location=(0,0,-3))
    for p,en,c,t in(((-5,7,5),760,(1,.9,.76),3),((6,4,2),360,(.68,.8,1),3),((0,-6,5),420,(.75,.85,1),2)):l=bpy.data.lights.new('l','AREA');l.energy,l.color,l.size=en,c,t;o=bpy.data.objects.new('l',l);o.location=p;Sc.collection.objects.link(o);o.rotation_euler=(mathutils.Vector((0,0,0))-o.location).to_track_quat('-Z','Y').to_euler()
    c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);Sc.collection.objects.link(o);Sc.camera=o;g=os.environ.get('GROS')
    if g:o.location=(0,float(os.environ.get('LOIN',11)),float(g));c.lens=float(os.environ.get('LENS',50));vi=(0,0,float(g))
    else:o.location=(0,float(os.environ.get("LOIN",16)),.5);c.lens=float(os.environ.get("LENS",41));vi=(0,0,-.32)
    o.rotation_euler=(mathutils.Vector(vi)-o.location).to_track_quat('-Z','Y').to_euler();Sc.render.filepath=os.path.abspath(f);bpy.ops.render.render(write_still=True)
if __name__=='__main__':
    if os.environ.get('APERCU'):planche(os.environ['APERCU'])
    else:
        for n in sys.argv[1:] or TENUES:faire(n)
