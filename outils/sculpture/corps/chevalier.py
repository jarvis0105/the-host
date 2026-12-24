from forge import *
import forge
MATS=forge.MATS;I=MATS
for m in('acier','noir','corne','cuir','drap','etoffe','lame','gant','laiton'):MATS.setdefault(m,len(MATS))
YEUX=[[.128,2.232,-.262],[-.128,2.232,-.262]];COUL=(1,.03,.02);RAY=.058
def paire(f):
    g=lambda P:f(np.concatenate([abs(P[:,:1]),P[:,1:]],1));b=f.b;m=max(abs(b[0][0]),abs(b[1][0]));g.b=(np.array([-m,b[0][1],b[0][2]]),np.array([m,b[1][1],b[1][2]]));return g
# --- le heaume : un front bombé en deux plaques, une arête qui descend entre les yeux, une visière en pointe fendue au milieu
tabc=lambda e:[(0,.150+e,.235+e,.17+e),(.14,.215+e,.290+e,.24+e),(.34,.275+e,.330+e,.31+e),(.55,.298+e,.345+e,.345+e),(.74,.285+e,.325+e,.345+e),(.89,.210+e,.240+e,.265+e),(1,.085+e,.10+e,.115+e)]
CA,CB=(0,1.66,-.03),(0,2.68,-.0)
crane=loft(CA,CB,tabc(0),ex=2.1,bouts=.05);dedans=loft(CA,CB,tabc(-.045),ex=2.1,bouts=.05);front_=loft(CA,CB,tabc(.026),ex=2.1,bouts=.05)
SOUR=lambda P:P[:,1]-(2.262+.46*abs(P[:,0])-.55*np.clip(.05-abs(P[:,0]),0,1))  # la ligne des sourcils : basse au nez, haute aux tempes
bord=lambda P:-(P[:,1]-1.735+.13*lisse(abs(P[:,0]),.24,.02)*(P[:,2]<-.1)-.12*lisse(P[:,2],-.15,.10))  # la pointe du menton
def heaume(o):
    """o : 0, fermée ; 1, la visière s'est fendue et ses deux moitiés s'écartent"""
    e=lambda P:lisse(P[:,1],2.13,1.72)*lisse(P[:,2],.05,-.12)*o
    def ecarte(f):
        def g(P):k=e(P);Q=P.copy();Q[:,0]=P[:,0]-np.sign(P[:,0])*np.minimum(.085*k,abs(P[:,0]));Q[:,1]=P[:,1]+.030*k;return f(Q)
        g.b=(f.b[0]-V3(.12,.08,0),f.b[1]+V3(.12,0,0));return g
    fente=boite((0,1.80,-.40),(.0125+.0,.235,.20),.006);oeil=paire(ell((.135,2.232,-.40),(.092,.043,.20),rot(0,-18,15)))
    joue=paire(coupe(coque(front_,.012),lambda P:-(abs(P[:,0])-.150-.10*(P[:,1]-2.0)),lambda P:P[:,1]-2.10-.30*(abs(P[:,0])-.2),lambda P:-(P[:,1]-1.86+.25*(abs(P[:,0])-.2)),lambda P:P[:,2]+.02,k=.008))
    S_=[('acier',ecarte(coupe(crane,bord,lambda P:-dedans(P),k=.012)),0),
     ('acier',coupe(front_,lambda P:-SOUR(P),lambda P:P[:,2]-.06-.3*(P[:,1]-2.3),lambda P:-dedans(P),k=.010),0),
     ('acier',paire(cap((.014,2.262,-.372),(.300,2.405,-.190),.024,.017)),.018),('acier',cap((0,2.68,-.10),(0,2.30,-.385),.020,.030),.03),('acier',cap((0,2.30,-.385),(0,2.03,-.372),.030,.014),.02),
     ('-',ecarte(oeil),.010),('-',ecarte(fente),.006),*[('-',ecarte(paire(boite((x,y_,-.36),(.0065,l,.14),.003,rot(0,-20,z_)))),.004) for x,y_,l,z_ in((.085,1.95,.075,3),(.130,1.965,.066,5),(.175,1.985,.052,8))],
     ('noir',loft((0,1.70,-.0),(0,2.55,-.0),[(0,.10,.13,.13),(.35,.19,.19,.21),(.62,.215,.175,.24),(1,.16,.17,.2)]),0),
     ('acier',coupe(lambda P:np.maximum(abs(P[:,0])-.030+.022*np.clip((np.hypot(P[:,1]-2.42,P[:,2]+.06)-.30)/.22,0,1),np.hypot(P[:,1]-2.42,P[:,2]+.06)-(.345+.16*np.clip(np.sin((np.arctan2(P[:,1]-2.42,-(P[:,2]+.06))-.55)*1.5),0,1)))*.8,lambda P:2.44-P[:,1],lambda P:P[:,2]-.22) if 0 else crete_,.012),
     ('acier',paire(cap((.24,2.445,-.04),(.360,2.480,-.04),.105,.088)),.025),('acier',paire(ell((.335,2.472,-.04),(.030,.105,.105),rot(0,0,16))),.012),('acier',paire(cap((.288,2.16,.02),(.325,2.16,.02),.060,.045)),.01)]
    for s_ in(1,-1):S_.append(('corne',chaine([(s_*.34,2.475,-.04),(s_*.50,2.50,-.05),(s_*.70,2.60,-.08),(s_*(.86-.02*(s_<0)),2.82,-.15),(s_*.90,3.08,-.24),(s_*(.82+.03*(s_<0)),3.34-.06*(s_<0),-.31)],[.086,.084,.072,.054,.032,.005]),0))
    # les coups : une entaille sur le front, un éclat au bord
    return S_+[('-',boite((-.150,2.50,-.33),(.006,.115,.10),.002,rot(0,0,28)),.006),('-',boite((-.105,2.46,-.35),(.004,.060,.10),.002,rot(0,0,34)),.004),('-',ell((.215,2.60,-.27),(.060,.050,.045)),.03)]
def crete_(P):  # la crête : une lame courbe, plus haute vers l'arrière
    y,z=P[:,1]-2.42,P[:,2]+.04;a=np.arctan2(y,-z);R_=.300+.235*np.exp(-((a-1.15)/.33)**2);d=np.hypot(y,z);return np.maximum(np.maximum(d-R_,.24-d),abs(P[:,0])-np.clip(.030*(1-(d-.30)/(R_-.28+1e-3)),.004,.030))*.7
crete_.b=(V3(-.05,2.4,-.55),V3(.05,3.0,.35))
tete,mi,crie=heaume(0.),heaume(.45),heaume(1.)
def rt(P,m):
    r=np.zeros(len(P),'f4');q=m==I['acier'];p=P[q];x=abs(p[:,0]);r[q]=.0035*bruit(p,2.2,3)
    s_=SOUR(p);r[q]+=-.007*lisse(abs(s_-.055),.007,0)*(p[:,2]<.0)+.006*lisse(np.hypot(((s_-.030)*1.0),(((x*11)%1)-.5)/11*1.0),.015,.009)*(x>.06)*(p[:,2]<-.02)  # un filet et des rivets le long du sourcil
    r[q]+=-.008*lisse(abs(x-.17),.006,0)*(p[:,1]>2.42)*(p[:,2]<.1)-.008*lisse(abs(x-.215-.10*(p[:,1]-2.0)),.007,0)*(p[:,1]<2.16)*(p[:,2]<-.02)-.007*lisse(abs(p[:,1]-2.165+.12*x),.007,0)*(x>.05)*(p[:,2]<.12)
    q=m==I['corne'];p=P[q];r[q]=.011*np.sin((abs(p[:,0])*.9+p[:,1])*50)*lisse(p[:,1],3.05,2.75)+.004*bruit(p,3,2);return r
# --- torse
corps_=[(0,.52,.38,.37,0,0),(.2,.54,.40,.39,0,0),(.45,.68,.47,.45,0,0),(.68,.84,.51,.52,0,-.03),(.84,.84,.46,.52,0,-.05),(.94,.60,.40,.44,0,-.02),(1,.36,.32,.33,0,0)]
gros=lambda e,l=corps_:[(t[0],t[1]+e,t[2]+e,t[3]+e,t[4],t[5]) for t in l]
A0,A1=(0,-.42,0),(0,1.76,0);tor=loft(A0,A1,corps_,ex=2.2,bouts=.12);torse=[('cuir',tor,0)]
V_=lambda P,y,k:P[:,1]-(y+k*abs(P[:,0])*np.where(P[:,2]<0,1,.25))
torse+=[('acier',coupe(coque(loft(A0,A1,gros(.050),ex=2.2),.022),lambda P:-V_(P,1.10,.62),lambda P:V_(P,1.32,.62)),0),
 ('acier',coupe(coque(loft((0,1.2,0),(0,1.92,0),[(0,.80,.60,.62),(.45,.50,.46,.46),(.75,.40,.41,.38),(1,.43,.44,.40)],bouts=.01),.024),lambda P:-V_(P,1.30,.62),lambda P:V_(P,1.74,.22)),0),
 ('drap',coupe(coque(loft(A0,A1,gros(.03),ex=2.2),.02),lambda P:abs(abs(P[:,0])-.40+.10*(P[:,1]-1))-.085,lambda P:.15-P[:,1]+.05*bruit(P,1.2),lambda P:V_(P,1.16,.62)),0)]
lam=lambda e,y,k,d,pa:('acier',coupe(coque(loft(A0,A1,gros(e),ex=2.2),.030),lambda P:-(P[:,1]-y+.17-k*P[:,0]-.05*abs(P[:,0])-.012*np.sign(np.sin(P[:,0]*17+d))),lambda P:P[:,1]-y-k*P[:,0],pa),0)
torse+=[lam(.046,.98,.05,0,lambda P:P[:,2]*.6-.02),lam(.064,.82,-.07,2,lambda P:P[:,2]*.6-.02),lam(.082,.66,.04,4,lambda P:np.maximum(P[:,2]*.6-.02,-.40-P[:,0])),lam(.100,.50,-.03,1,lambda P:P[:,2]*.6-.02),lam(.118,.33,.10,5,lambda P:np.maximum(P[:,2]*.6-.02,P[:,0]-.34))]  # le ventre : cinq lames posées de travers, deux ont perdu un bout
for s in(1,-1):torse+=[('sangle',coupe(coque(loft(A0,A1,gros(.150),ex=2.2),.020),lambda P,s=s:abs(P[:,1]-.72-s*P[:,0]*.80)*.78-.058,lambda P:P[:,1]-1.42),0)]
MATS.setdefault('sangle',len(MATS))
torse+=[('laiton',coupe(boite((0,.72,-.665),(.10,.10,.028),.015,rot(0,0,45)),lambda P:.050-abs(P[:,0])-abs(P[:,1]-.72)+.02),0)]
def rc(P,m):
    r=np.zeros(len(P),'f4');q=m==I['cuir'];p=P[q];r[q]=-.016*lisse(abs(p[:,0]),.012,0)*(p[:,2]<0)-.014*lisse(abs(((p[:,1]+.42*abs(p[:,0]))*3.4)%1-.5),.05,0)+.012*plis(p)+.004*bruit(p,3,2)
    q=m==I['drap'];r[q]=.020*plis(P[q],1.3,(1.4,.4,1.4));q=m==I['acier'];r[q]=.004*bruit(P[q],2.2,3)+.010*lisse(abs(V_(P[q],1.125,.62)),.022,.014);q=m==I['sangle'];r[q]=.003*bruit(P[q],3,2);return r
plis=lambda P,f=1.,g=(1,1,1):(crete(P,.55*f,g)**2*1.0+crete(P,1.1*f,g,3)**3*.45-.45)
# --- ceinture, tassettes, étoffe
hanche=[(0,.55,.42,.42),(.35,.62,.47,.48),(1,.80,.56,.60)];B0,B1=(0,-.22,0),(0,-1.25,0)
def pans(P):  # panneaux de cuir : ouverts devant, bas déchiqueté
    an=np.arctan2(P[:,0],-P[:,2]);k=abs(an);return np.maximum(.30-k,-(P[:,1]+.98+.13*np.cos(k*7.5)+.03*bruit(P,1.6)))*.8
bas=[('noir',loft((0,-.18,0),(0,-.98,0),[(0,.53,.39,.39),(.5,.56,.40,.42),(1,.50,.33,.36)],ex=2.2,bouts=.12),0),('cuir',coupe(coque(loft(B0,B1,hanche,ex=2.2),.026),pans),0),
 ('acier',coupe(coque(loft((0,-.22,0),(0,-1.0,0),[(0,.58,.45,.45),(1,.76,.55,.58)],ex=2.2),.022),lambda P:-(P[:,1]+.70-.16*abs(np.sin(np.arctan2(P[:,0],-P[:,2])*2.5))),lambda P:.45-abs(np.arctan2(P[:,0],-P[:,2]))),0),
 ('sangle',coupe(coque(loft((0,-.08,0),(0,-.55,0),[(0,.57,.44,.43),(1,.62,.47,.47)],ex=2.2),.034),lambda P:abs(P[:,1]+.29)-.095),0),
 ('laiton',coupe(boite((0,-.29,-.50),(.135,.125,.026),.018),lambda P:.075-np.maximum(abs(P[:,0])-.015,abs(P[:,1]+.29))),0),('laiton',cap((-.02,-.29,-.53),(.12,-.29,-.53),.015),0)]
def rb(P,m):
    r=np.zeros(len(P),'f4');an=np.arctan2(P[:,0],-P[:,2]);q=m==I['cuir'];r[q]=.010*plis(P[q])-.022*lisse(abs(((abs(an[q])-.30)*1.6)%1-.5),.44,.5)+.004*bruit(P[q],3,2);q=m==I['acier'];r[q]=.004*bruit(P[q],2.2,3)-.022*lisse(abs((abs(an[q])*1.6)%1-.5),.44,.5)
    q=m==I['sangle'];r[q]=.004*(abs(abs(P[q,1]+.29)-.07)<.008)+.003*bruit(P[q],3,2)+.016*(((abs(an[q])*4)%1)<.18)*(abs(an[q])>.5);return r
def dents(W,k,s):  # lambeaux : longueur selon la colonne
    x=np.linspace(0,1,200);g=np.random.default_rng(s);n=k;c=np.linspace(0,1,2*n+1);v=np.where(np.arange(2*n+1)%2==0,g.uniform(.40,.86,2*n+1),g.uniform(.90,1.0,2*n+1));return np.interp(W,c,v)
def cape(U,W):
    t=U*dents(W,13,3);a=(W-.5)*2;x=a*(.62+.52*t);z=.52+.50*t**1.3-.14*a*a*(1-t*.5)+(.02+.075*t)*np.sin(a*13+.8*np.sin(t*4));y=1.50-.05*a*a-4.72*t;return x,y,z
def pan(z0,s,L,bas_,sg):
    def f(U,W):
        t=U*dents(W,4,s);a=(W-.5)*2;x=a*(.21+.13*t);z=sg*(z0+bas_*t-.05*a*a+(.012+.035*t)*np.sin(a*6+1.5*t));return (x if sg<0 else -x),-.36-L*t,z
    return f
ret=lambda f:(lambda U,W:(lambda q:(-q[0],q[1],q[2]))(f(U,W)))
coups=lambda P:-.016*lisse(bruit(P,.95,2,dec=21),1.15,1.9)-.007*lisse(crete(P,1.3,(1,.4,1),23),.93,.99)  # bosses et entailles
rdr=lambda P:.012*plis(P,1.4,(1.5,.3,1.5))+.003*bruit(P,6,1)
# --- bras : épaulière à trois lames, pointe, coudière
EP,CO,PO=V3(.90,1.36,.02),V3(1.13,.30,.07),V3(1.20,-.70,-.02)
lame_=lambda c,r,yb,R:coupe(coque(ell(c,r,R),.026),lambda P:-(P[:,1]-yb+.10*(P[:,0]-.95)-.16*np.exp(-((P[:,2])/.13)**2)*-1*(P[:,0]>.95)))
haut=[('noir',loft(EP+[-.04,.04,0],CO,[(-.02,.19,.22,.23),(.2,.215,.235,.24),(.6,.18,.195,.20),(1.02,.15,.16,.17)],bouts=.1),0),
 ('acier',loft((.99,1.30,.0),(1.06,.80,.03),[(0,.20,.22,.22),(.6,.235,.255,.265),(1,.285,.305,.315)],ex=2.8,bouts=.018),0),('acier',loft((.97,1.50,.0),(1.05,1.04,.02),[(0,.22,.24,.24),(.6,.285,.31,.32),(1,.335,.365,.375)],ex=2.8,bouts=.018),0),('acier',loft((.86,1.80,.02),(1.02,1.27,.01),[(0,.10,.14,.14),(.18,.24,.28,.29),(.6,.33,.38,.40),(1,.395,.44,.455)],ex=2.9,bouts=.02),0),
 ('acier',cap((1.14,1.58,.0),(1.17,1.66,.0),.095,.07),.02),('corne',chaine([(1.15,1.62,.0),(1.25,1.76,.0),(1.26,1.95,.0)],[.062,.045,.004]),0),('acier',chaine([(1.18,1.48,-.24),(1.33,1.58,-.36)],[.055,.004]),.03),('acier',chaine([(1.18,1.48,.24),(1.33,1.58,.34)],[.055,.004]),.03)]
# à gauche, une autre épaulière, prise à un mort : plus grosse, bordée, une lame arrachée
haut2=[haut[0],('acier',loft((.99,1.24,.0),(1.08,.66,.03),[(0,.20,.22,.22),(.6,.25,.27,.28),(1,.30,.32,.33)],ex=2.6,bouts=.018),0),
 ('acier',coupe(loft((.98,1.46,.0),(1.07,.90,.02),[(0,.24,.26,.26),(.6,.32,.35,.36),(1,.375,.41,.42)],ex=2.6,bouts=.018),lambda P:-(P[:,1]-.98-.55*np.clip(P[:,2]+.05,-.2,.4)-.02*np.sin(P[:,2]*30))),0),
 ('acier',loft((.82,1.94,.02),(1.05,1.20,.01),[(0,.09,.15,.15),(.18,.27,.33,.34),(.6,.39,.45,.47),(.93,.45,.51,.53),(1,.47,.53,.55)],ex=2.7,bouts=.02),0),('acier',loft((1.03,1.27,.01),(1.055,1.18,.01),[(0,.475,.535,.555),(1,.485,.545,.565)],ex=2.7,bouts=.01),.01),
 ('acier',coupe(coque(ell((.80,1.70,.02),(.24,.44,.40),rot(0,0,14)),.026),lambda P:.62-P[:,0],lambda P:P[:,0]-.86,lambda P:1.72-P[:,1]),0),('corne',chaine([(1.22,1.62,.12),(1.40,1.78,.16),(1.42,2.04,.10)],[.070,.050,.004]),0),('corne',chaine([(1.26,1.50,-.16),(1.42,1.58,-.22),(1.46,1.70,-.24)],[.055,.040,.022]),0)]
def ra(P,m):
    r=np.zeros(len(P),'f4');q=m==I['noir'];r[q]=.030*plis(P[q],1.3,(1,.6,1));q=m==I['acier'];r[q]=.004*bruit(P[q],2.2,3);q=m==I['corne'];r[q]=.003*bruit(P[q],4,2);return r
avant=[('noir',loft(CO,PO,[(-.08,.12,.13,.14),(.5,.12,.13,.13),(1.05,.085,.10,.10)],bouts=.05),0),
 ('acier',loft(CO,PO,[(.02,.175,.18,.185),(.14,.16,.165,.17),(.55,.145,.15,.15),(.86,.115,.13,.13),(.95,.135,.15,.15)],ex=2.3,bouts=.02),0),('-',loft(CO,PO,[(-.2,.15,.16,.16),(.10,.13,.14,.14)],bouts=.01),.01),
 ('acier',coupe(coque(ell((1.17,.27,.06),(.20,.21,.23)),.022),lambda P:-(P[:,0]-1.10)),0),('acier',chaine([(1.33,.30,.08),(1.44,.40,.12)],[.06,.004]),.04),('sangle',loft(CO,PO,[(.40,.158,.165,.165),(.48,.158,.165,.165)],ex=2.3,bouts=.01),0)]
def rv_(P,m):
    r=np.zeros(len(P),'f4');q=m==I['acier'];p=P[q];r[q]=.004*bruit(p,2.2,3)+.012*lisse(abs(p[:,2]+.02),.03,0)*(p[:,0]>1.2)*(p[:,1]<.1);return r
D,_g=main(PO,1.1,.060,(42,52,38),0,.115,.27);mains_=[('gant',b,c) for a,b,c in D]+[('acier',loft(PO+[0,.06,0],PO+[0,-.22,0],[(0,.115,.135,.135),(.5,.085,.145,.145),(1,.07,.15,.15)],bouts=.02),.01)]
def rm(P,m):
    r=.004*bruit(P,3,2);p=P;return r+.010*np.sign(np.sin(p[:,1]*44))*(p[:,0]>PO[0]-.02)*(p[:,1]<PO[1]-.30)*(m==I['gant'])
# --- jambes : genouillère en pointe, grève à arête, soleret
hj,ge,cv=V3(.30,-.62,.0),V3(.42,-1.92,-.03),V3(.46,-3.22,.04)
cuisse=[('noir',loft(hj,ge,[(-.05,.27,.30,.33),(.2,.285,.31,.33),(.6,.235,.255,.25),(1.08,.185,.20,.19)],bouts=.12),0),('acier',coupe(coque(loft(hj,ge,[(0,.33,.355,.38),(.7,.27,.30,.29),(1,.24,.27,.25)],ex=2.1),.024),lambda P:-(P[:,1]+1.58+.10*np.cos((P[:,0]-.36)*9)),lambda P:P[:,1]+.95,lambda P:P[:,2]-.10),0)]
def rcu(P,m):r=np.zeros(len(P),'f4');q=m==I['noir'];r[q]=.030*plis(P[q],1.1,(1,.7,1));q=m==I['acier'];r[q]=.004*bruit(P[q],2.2,3)-.010*lisse(abs(P[q,1]+1.28),.012,0);return r
los=lambda c,a,b,z:(lambda f:f)(coupe(ell((c[0],c[1],c[2]),(a*1.05,b*1.05,z)),lambda P:(abs(P[:,0]-c[0])/a+abs(P[:,1]-c[1])/b-1)*min(a,b)*.75))
mollet=[('acier',loft(ge,cv,[(.10,.215,.245,.20),(.3,.22,.25,.25,0,-.01),(.6,.195,.225,.225),(.84,.175,.205,.19),(.92,.20,.23,.21)],ex=1.75,bouts=.025),0),('noir',loft(ge,cv,[(-.08,.17,.185,.18),(.2,.17,.18,.19)],bouts=.05),0),('noir',loft(ge,cv,[(.8,.15,.16,.17),(1.05,.14,.16,.17)],bouts=.03),0),
 ('acier',los((.42,-1.92,-.10),.235,.30,.25),.0),('acier',los((.42,-1.92,-.10),.15,.20,.29),.01),('acier',coupe(coque(loft(ge,cv,[(.10,.25,.285,.24),(.24,.255,.29,.27)],ex=1.75),.02),lambda P:P[:,1]+2.12-.35*abs(P[:,0]-.43)*(P[:,2]<0),lambda P:-(P[:,1]+2.27-.35*abs(P[:,0]-.43)*(P[:,2]<0))),0)]
def rmo(P,m):
    r=np.zeros(len(P),'f4');q=m==I['acier'];p=P[q];r[q]=.004*bruit(p,2.2,3)-.012*lisse(abs(p[:,1]+2.72-.25*abs(p[:,0]-.45)),.012,0)*(p[:,2]<.1);q=m==I['noir'];r[q]=.02*plis(P[q]);return r
pied=[('acier',loft((.46,-3.32,.24),(.55,-3.38,-.68),[(0,.13,.20,.2),(.15,.17,.28,.2),(.35,.165,.30,.2),(.6,.185,.20,.2),(.85,.165,.15,.15),(1,.08,.08,.1)],front=(0,1,0),ex=2.2,bouts=.08),0),('noir',cap((.46,-3.05,.05),(.46,-3.35,.02),.165,.18),.05),('-',boite((.5,-3.94,-.2),(.6,.32,1.2),.0),.01)]
def rp(P,m):r=np.zeros(len(P),'f4');q=m==I['acier'];p=P[q];r[q]=.003*bruit(p,2.4,3)+.020*(((-p[:,2]*7.5+.6*(p[:,0]-.5)**2*8)%1)-.5)*(p[:,2]<.05)*(p[:,1]>-3.55);return r
# --- l'épée : dans l'axe du poing, le plat sur le côté
C0=PO+V3(-.105,-.34,0)
def lame(P):
    q=P-C0;t=-q[:,2]-.34;w=np.interp(t,[0,.12,.45,.6,3.1,3.75],[.27,.25,.17,.225,.19,.0])*(1+.035*np.sign(np.sin(t*23))*lisse(bruit(P,1.4,2),.5,.9));e=.055*np.clip(1-abs(q[:,1])/np.maximum(w,.01),0,1)+.004;e=e-.022*(abs(q[:,1])<.045)*(t>.55)*(t<2.7);return np.maximum.reduce([abs(q[:,1])-w,abs(q[:,0])-e,t-3.75,-t-.02])*.75
lame.b=(C0+V3(-.08,-.32,-4.14),C0+V3(.08,.32,-.28))
arme=[('lame',lame,0),('acier',chaine([C0+V3(0,.66,-.52),C0+V3(0,.48,-.36),C0+V3(0,.22,-.29),C0+V3(0,0,-.28),C0+V3(0,-.22,-.29),C0+V3(0,-.48,-.36),C0+V3(0,-.66,-.52)],[.012,.066,.062,.095,.062,.066,.012]),0),('sangle',cap(C0+V3(0,0,-.25),C0+V3(0,0,.66),.054,.050),0),('acier',ell(C0+V3(0,0,.74),(.085,.125,.10)),.01)]
def rw(P,m):r=np.zeros(len(P),'f4');q=m==I['sangle'];r[q]=.007*np.sin(P[q,2]*95+P[q,1]*25);q=m==I['lame'];r[q]=.0012*bruit(P[q],4,2);return r
_c=lambda f:(lambda P,m:f(P,m)+np.where(m==I['acier'],coups(P),0))
PIECES=[Piece('Head',tete,7000,.013,_c(rt)),Piece('Mi',mi,6600,.013,_c(rt)),Piece('Cri',crie,7000,.013,_c(rt)),Piece('UpperTorso',torse,3200,.022,_c(rc)),Nappe('UpperTorso',cape,16,36,'etoffe',rdr,'cape'),Piece('LowerTorso',bas,1500,.026,rb),
 Nappe('LowerTorso',ret(pan(.50,5,2.35,.10,-1)),12,16,'etoffe',rdr,'pan'),Piece('RightUpperArm',haut,1500,.022,_c(ra)),gauche(Piece('RightUpperArm',haut2,1600,.022,_c(ra),miroir='LeftUpperArm')),Piece('RightLowerArm',avant,620,.02,_c(rv_),miroir='LeftLowerArm'),
 Piece('RightHand',mains_,900,.015,rm,miroir='LeftHand',marge=.05),Piece('RightUpperLeg',cuisse,520,.024,_c(rcu),miroir='LeftUpperLeg'),Piece('RightLowerLeg',mollet,900,.021,_c(rmo),miroir='LeftLowerLeg'),Piece('RightFoot',pied,460,.022,_c(rp),miroir='LeftFoot'),Piece('Arme',arme,620,.012,rw)]
FIN={'Head':1.4,'Mi':1.05,'Cri':1.3,'UpperTorso':1.1,'cape':.62,'RightHand':.9,'RightFoot':.8,'Arme':.8}
j=lambda x,y,z:([x,y,z],[-x,y,z])
JOINTS={'taille':[0,-.10,0],'cou':[0,1.72,0]}
for n,p in(('epaule',(.90,1.36,.02)),('coude',(1.13,.30,.07)),('poignet',(1.20,-.70,-.02)),('hanche',(.30,-.66,0)),('genou',(.42,-1.92,-.02)),('cheville',(.46,-3.22,.04))):JOINTS[n+'D'],JOINTS[n+'G']=j(*p)
def peindre(mat,P,N,cour,occ,nom,sk):
    n=len(P);b1,b2=bruit(P,.8,3),bruit(P,4,2);o=.26+.74*occ;us=lisse(cour,.10,.62);cr=lisse(-cour,.15,.9);rug=np.full(n,.8,'f4');met=np.zeros(n,'f4');un=lambda c:np.repeat(np.asarray(c,'f4')[None],n,0)
    if mat in('acier','laiton'):
        c1=un(rv(66,60,62) if mat=='acier' else rv(120,104,88))*(1+.16*b1+.08*b2)[:,None];ray=lisse(crete(P,2.2,(1,.35,1),6),.86,.99);c1=melange(c1,un(rv(176,164,154)),np.clip(us*1.15+ray*.35,0,1)*.85)
        sg=lisse(bruit(P,1.0,3,dec=4),.5,1.4);c1=melange(c1,un(rv(76,14,14)),sg*(1-us)*.62);rg=np.zeros(n,'f4')
        if nom=='UpperTorso':rg=lisse(abs(V_(P,1.21,.62)),.075,.06)+lisse(P[:,1],1.60,1.66)
        elif nom=='RightUpperArm':rg=lisse(np.sin(P[:,1]*21+.6),.55,.75)
        elif nom=='RightLowerArm':rg=lisse(abs(P[:,1]+.12),.13,.10)
        elif nom=='RightLowerLeg':rg=lisse(abs(P[:,1]+2.66),.16,.13)
        elif nom=='RightUpperLeg':rg=lisse(abs(P[:,1]+1.28),.13,.10)
        elif nom=='LowerTorso':rg=lisse(P[:,1],-.52,-.46)
        elif nom in forge.TETES:rg=lisse(abs(P[:,0]),.036,.026)*(P[:,1]>2.44)+lisse(abs(SOUR(P)-.030),.026,.020)*(P[:,2]<.0)*(abs(P[:,0])>.03)*.85
        if mat=='acier' and nom!='Arme':rg=np.clip(rg,0,1)*(1-us*.45)*lisse(bruit(P,1.6,3,dec=8),-2.2,-1.4);c1=melange(c1,un(rv(146,14,18))*(1+.18*b1+.12*b2)[:,None],rg*.96)  # les bandes laquées, usées aux arêtes
        met[:]=.40+.32*us-.30*sg;rug[:]=.42+.07*b1+.32*sg-.10*us
    elif mat=='lame':
        w=abs(P[:,1]-C0[1]);c1=un(rv(64,60,66))*(1+.14*bruit(P,3,3,(1,1,.2)))[:,None];c1=melange(c1,un(rv(190,182,178)),np.clip(us+lisse(w,.13,.21),0,1)*.75);c1=melange(c1,un(rv(120,10,12)),lisse(w,.05,.035)*(P[:,2]<C0[2]-.8)*(P[:,2]>C0[2]-3.1)*.9);sg=lisse(bruit(P,1.2,3,(1,1,.4),8),.35,1.)*lisse(-P[:,2],1.2,2.6);c1=melange(c1,un(rv(86,8,8)),sg*.85);met[:]=.35*(1-sg);rug[:]=.36
    elif mat=='noir':c1=un(rv(34,30,33))*(1+.2*b1)[:,None];c1=melange(c1,un(rv(70,60,58)),us*.35);rug[:]=.9
    elif mat=='gant':c1=un(rv(50,43,43))*(1+.2*b1)[:,None];c1=melange(c1,un(rv(110,96,88)),us*.55);rug[:]=.6
    elif mat=='cuir':
        c1=un(rv(62,45,44))*(1+.2*b1)[:,None];c1=melange(c1,un(rv(128,104,92)),np.clip(us*.9,0,1)*.6);c1=melange(c1,un(rv(74,18,18)),lisse(b1,.3,1.6)*.6);rug[:]=.62
    elif mat=='sangle':c1=un(rv(92,34,26))*(1+.2*b1)[:,None];c1=melange(c1,un(rv(170,104,78)),us*.6);rug[:]=.55
    elif mat=='corne':t=lisse(P[:,1],2.55,3.1) if nom in forge.TETES else lisse(P[:,1],1.68,1.95);c1=melange(un(rv(44,34,32)),un(rv(176,150,124)),np.clip(t*.8+us*.4+.12*b2,0,1));rug[:]=.45
    else:
        c1=un(rv(58,6,10))*(1+.16*b1+.10*bruit(P,7,1)*.6)[:,None];c1=c1*(1-.45*lisse(plis(P,1.4,(1.5,.3,1.5)),.1,-.4))[:,None];b_=lisse(P[:,1],-1.2,-3.0);c1=melange(c1,un(rv(30,8,10)),np.clip(b_*.7+.2*b1*b_,0,1));rug[:]=.95
    c1=c1*(1-.45*cr)[:,None];return fin(c1,o),np.clip(rug,.2,1),np.clip(met,0,1)
