# crane_cerf.py : le crâne et la mâchoire du cerf, sculptés par formules d'après l'anatomie d'un vrai cerf (orbites cerclées, arcade, nez ouvert, prémaxillaires fourchus), en plus large et en plus armé.
# Repère du crâne : origine à la nuque, y en haut, le museau vers -z. Unités du jeu, avant mise à l'échelle.
import numpy as np
from skimage.measure import marching_cubes
from recuire import bruit
V=lambda *a:np.array(a,float)
def cap(P,a,b,ra,rb):
    a,b=V(*a),V(*b);d=b-a;t=np.clip(((P-a)@d)/(d@d),0,1);return np.linalg.norm(P-(a+t[...,None]*d),axis=-1)-(ra+(rb-ra)*t)
def ell(P,c,r):k=np.linalg.norm((P-V(*c))/V(*r),axis=-1);return (k-1)*min(r)
def uni(k,*L):
    m=L[0]
    for l in L[1:]:h=np.clip(.5+.5*(l-m)/k,0,1);m=l*(1-h)+m*h-k*h*(1-h)
    return m
def moins(k,m,l):h=np.clip(.5-.5*(m+l)/k,0,1);return m*(1-h)-l*h+k*h*(1-h)
def loft(P,T,n=2.4): # T : (a, y, demi-largeur, demi-hauteur), a = -z croissant
    T=np.array(T);a=-P[...,2];y,w,h=(np.interp(a,T[:,0],T[:,i]) for i in(1,2,3));d=((np.abs(P[...,0]/w)**n+np.abs((P[...,1]-y)/h)**n)**(1/n)-1)*np.minimum(w,h);return np.maximum(d,np.maximum(T[0,0]-a,a-T[-1,0]))
O=V(.335,.175,-.83);NO=V(.60,.10,-.79);NO/=np.linalg.norm(NO) # l'orbite : son centre, là où elle regarde (plus en avant que chez un vrai cerf : on doit la voir de face)
PED=V(.235,.47,-.52) # le pied des bois
def sym(P):return np.stack([np.abs(P[...,0]),P[...,1],P[...,2]],-1)
def crane(P0):
    P=sym(P0);x,y,z=P[...,0],P[...,1],P[...,2]
    m=uni(.12,ell(P,(0,.19,-.36),(.35,.33,.40)),ell(P,(0,.27,-.74),(.37,.22,.36)))
    m=uni(.07,m,loft(P,((.70,.05,.27,.27),(1.0,.03,.235,.235),(1.3,-.05,.165,.18),(1.55,-.12,.125,.12),(1.72,-.17,.10,.075)),2.6))
    m=uni(.05,m,cap(P,(.075,.30,-.80),(.055,.075,-1.50),.085,.040)) # les os du nez, deux pointes au-dessus du trou
    m=uni(.04,m,cap(P,(.115,-.12,-1.42),(.075,-.235,-1.90),.062,.040),cap(P,(.075,-.235,-1.90),(.05,-.265,-1.99),.045,.022)) # la fourche du bout
    q=P-O;h=q@NO;r=np.sqrt(np.maximum((q*q).sum(-1)-h*h,0));m=uni(.09,m,np.sqrt((r-.20)**2+(h+.01)**2)-.045) # le cercle d'os
    m=uni(.12,m,cap(P,(.15,.22,-1.06),(.35,.40,-.90),.02,.045),cap(P,(.35,.40,-.90),(.50,.31,-.64),.045,.02)) # l'arcade : elle tombe sur l'œil, l'air mauvais
    m=uni(.09,m,cap(P,(.15,-.07,-1.30),(.43,-.07,-.78),.02,.055),cap(P,(.43,-.07,-.78),(.36,-.03,-.28),.05,.045)) # la pommette
    m=uni(.06,m,cap(P,PED-V(.03,.18,-.0),PED+V(.03,.05,.0),.10,.085)) # le pivot des bois
    m=uni(.05,m,cap(P,(0,.42,-.05),(.0,.36,-.62),.035,.03),cap(P,(.10,-.02,.02),(.12,-.10,-.06),.09,.07)) # la crête, les condyles
    m=moins(.05,m,ell(P,(.42,.10,-.42),(.16,.17,.19))) # la fosse derrière l'œil
    m=moins(.035,m,cap(P,O+NO*.35,O-NO*.10,.185,.15)) # l'orbite
    m=moins(.03,m,ell(P,(0,-.02,-1.66),(.080,.135,.27))) # le trou du nez
    m=moins(.05,m,ell(P,(.285,.10,-1.17),(.075,.055,.12))) # le larmier
    m=moins(.05,m,ell(P,(0,-.36,-1.12),(.115,.22,.60))) # le palais
    m=moins(.04,m,ell(P,(.25,-.02,-1.32),(.07,.035,.13)))
    x_=P0[...,0];f=bruit(np.stack([P0[...,0]*5,P0[...,1]*5,P0[...,2]*5],-1).reshape(-1,3),3).reshape(m.shape);return m+.010*f
def dent(P,base,bout,r,k=.35): # une canine un peu courbe
    b,c=V(*base),V(*bout);mi=(b+c)/2+V(0,0,-k*np.linalg.norm(c-b)*.35);return np.minimum(cap(P,b,mi,r,r*.72),cap(P,mi,c,r*.72,r*.10))
def dentsH(P0):
    P=sym(P0);L=[]
    for j,a in enumerate(np.linspace(.86,1.36,7)):w=np.interp(a,(.86,1.36),(.185,.135));L.append(dent(P,(w,np.interp(a,(.86,1.36),(-.17,-.19)),-a),(w+.012,np.interp(a,(.86,1.36),(-.335,-.345))-.02*(j%2),-a-.01),.040,0))
    L+=[dent(P,(.105,-.19,-1.62),(.12,-.60,-1.60),.052,.6),dent(P,(.082,-.235,-1.78),(.092,-.46,-1.80),.036,.3),dent(P,(.058,-.255,-1.92),(.055,-.43,-1.96),.030,.2),dent(P,(.115,-.17,-1.48),(.122,-.36,-1.47),.034,.3)];return np.minimum.reduce(L)
GOND=V(.30,-.08,-.34)
def machoire(P0): # deux branches minces qui se rejoignent au menton
    P=sym(P0);m=uni(.05,cap(P,(.30,-.08,-.34),(.295,-.44,-.46),.058,.075),cap(P,(.295,-.20,-.46),(.26,-.40,-.62),.07,.07),cap(P,(.31,-.02,-.50),(.295,-.30,-.56),.03,.06),cap(P,(.295,-.45,-.47),(.225,-.475,-.86),.078,.075),cap(P,(.225,-.46,-.86),(.135,-.475,-1.40),.078,.062),cap(P,(.135,-.475,-1.40),(.05,-.50,-1.80),.062,.05),cap(P,(.05,-.50,-1.80),(.03,-.485,-1.93),.05,.035))
    m=moins(.05,m,ell(P,(.36,-.28,-.50),(.045,.12,.10)));return m+.007*bruit((P0*6).reshape(-1,3),5).reshape(m.shape)
def dentsB(P0):
    P=sym(P0);L=[]
    for j,a in enumerate(np.linspace(.84,1.34,7)):w=np.interp(a,(.84,1.34),(.225,.142));L.append(dent(P,(w,-.42,-a),(w-.008,-.315+.018*(j%2),-a+.01),.036,0))
    L+=[dent(P,(.105,-.46,-1.55),(.135,-.20,-1.55),.042,.5),dent(P,(.066,-.47,-1.74),(.085,-.30,-1.78),.030,.3),dent(P,(.028,-.475,-1.88),(.034,-.33,-1.94),.026,.2)];return np.minimum.reduce(L)
def langue(P):return uni(.04,cap(P,(0,-.40,-.62),(0,-.41,-1.15),.075,.062)*1.,cap(P,(0,-.41,-1.15),(.02,-.385,-1.60),.058,.024))
def tirer(f,lo,hi,pas):
    n=[int((h-l)/pas)+1 for l,h in zip(lo,hi)];g=np.stack(np.meshgrid(*[l+pas*np.arange(k) for l,k in zip(lo,n)],indexing='ij'),-1).astype('f4')
    v,t,_,_=marching_cubes(f(g),0,spacing=(pas,)*3);v=v+V(*lo);return v,t
def fond(P0):P=sym(P0);return ell(P,O-NO*.225,(.19,.19,.13)) # le noir au fond des orbites : sans lui, on voit à travers le crâne
def morceaux(): # nom : [(forme, triangles voulus, matière)] ; matière 0 os, 1 dent, 2 langue
    A=((-.62,-.42,-2.08),(.62,.66,.16));B=((-.42,-.62,-2.05),(.42,.12,-.22));H=((-.25,-.66,-2.05),(.25,-.08,-.76))
    return {'Head':[(crane,*A,.014,7600,0),(dentsH,*H,.0095,1500,1),(fond,(-.62,-.1,-1.1),(.62,.45,-.4),.022,240,2)],'Machoire':[(machoire,*B,.0125,2600,0),(dentsB,(-.3,-.56,-2.02),(.3,-.14,-.76),.0095,1100,1),(langue,(-.12,-.52,-1.7),(.12,-.28,-.5),.014,420,2)]}
