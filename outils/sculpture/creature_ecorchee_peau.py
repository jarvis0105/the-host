# creature_ecorchee_peau.py : les couleurs de la Créature écorchée, écrites sur le corps au repos : elles suivent donc la pose et servent aussi à la texture du jeu.
import numpy as np
import creature_ecorchee as C
from creature_ecorchee import V,ss,bruit,corde,F
def mel(c,k,t):t=np.clip(t,0,1)[:,None];return c*(1-t)+np.asarray(k,F)*t
def creux(v,t): # le relief lu sur la forme : + dans un creux, - sur une bosse, à deux échelles
    n=np.zeros_like(v);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    for i in range(3):
        for k in range(3):n[:,k]+=np.bincount(t[:,i],g[:,k],len(v))
    n/=np.linalg.norm(n,axis=1,keepdims=True)+1e-12;return n
def fibres(n,p): # les fibres de la joue, de la pommette vers la mâchoire ; -1 à 1. Le rouge ne va que là : essayé sur tout le corps, refusé par le créateur
    q=C.loc(p);u=(q[:,2]+.10*np.abs(q[:,0])+.10*q[:,1])*34;return np.clip(.7*np.sin(u*2+2.4*bruit(p*3,72))+.45*np.sin(u*5.3+5*bruit(p*3,72))+.25*bruit(p*28,73),-1,1)
def peau(n,p,cr,cr2,o): # p : au repos, côté droit ; cr, cr2 : creux fins et larges
    x,y,z=np.abs(p[:,0]),p[:,1],p[:,2];N=len(p);b1,b2,b3=bruit(p*2.1,41),bruit(p*7,42),bruit(p*31,43)
    c=np.tile(V(.53,.50,.485),(N,1))*(1+.09*b2+.07*b3)[:,None]
    c=mel(c,(.40,.42,.52),.62*ss(-.1,.7,b1)+.18*ss(.1,.6,bruit(p*4.3,44)));c=mel(c,(.60,.40,.39),.42*ss(.05,.65,bruit(p*2.7,45))) # du bleu froid, du rose, par plages
    ve_=ss(-.35,.45,bruit(p*1.9,71))*(.30+.55*ss(-.15,.35,cr2))
    if n=='tronc':ve_=np.maximum(ve_,.55*ss(1.75,1.35,y)*ss(.35,.55,y)*ss(.34,.15,x))
    if n=='tete':ve_=ve_*ss(3.25,2.9,y)
    c=mel(c,(.33,.39,.22),.80*ve_);c=mel(c,(.20,.15,.17),(.80 if n=='tete' else .55)*ss(.06,.80,cr2));c=mel(c,(.17,.065,.10),.85*ss(.05,.65,cr));c=mel(c,(.72,.67,.62),.55*ss(.06,.7,-cr)) # violacé au fond, pâle sur l'os
    ve=np.abs(bruit(p*V(5,2.1,5),46)+.35*bruit(p*V(13,6,13),47));c=mel(c,(.42,.36,.52),.42*ss(.055,.0,ve)*ss(-.2,.4,bruit(p*1.7,48)))
    pi=bruit(p*46,49);c=mel(c,(.36,.23,.25),.45*ss(.45,.8,pi)*ss(.0,.6,bruit(p*3.1,50))) # des piqûres
    ru=.50+.07*b2-.08*ss(.2,.9,cr);sang=np.zeros(N)
    if n in('tete',):
        q=C.loc(p);X,Y,f=np.abs(q[:,0]),q[:,1],q[:,2];ym,hy,wx,D=C.bouche_(o);s=C.cadre(q[:,0],Y,o)
        ec=.10*bruit(q*2.6,51)+.05*bruit(q*8,52)
        ec=ec+.10*corde((f+.10*X+.10*Y)*17)*ss(-.2,-.4,Y);jo=ss(.40,.62,X+ec+.12*ss(-.9,-1.6,Y))*ss(-.30,-.52,Y+ec-.10*(f-.5))*ss(-.42,-.22,f+ec)*ss(-2.0-1.15*D,-1.6-D,Y+.25*ec)*ss(.05,.20,s+ec*.5)
        go=ss(-1.66-D,-1.80-D,Y)*ss(.46-.06*(Y+1.8+D),.30,X+ec*.6)*ss(-.35,-.05,f)*ss(-3.75,-3.35,Y-.5*X);sang=np.maximum(jo,go*(.35+.65*o))
        la=ss(.30,.18,np.abs(X-.44-.10*ss(-.2,-1.2,Y)+ec*.5))*ss(-.12,-.24,Y)*ss(-1.35-.6*D,-.7,Y)*ss(.55,.8,f)*ss(.0,.12,s);sang=np.maximum(sang,la*.62) # les larmes de sang
        r=np.linalg.norm((np.stack([X,Y,f],1)-C.OEIL)*V(.92,1.1,.75),axis=1);oe=ss(.50,.27,r+.4*ec);c=mel(c,(.20,.055,.075),.92*oe);ru=ru*(1-.55*oe)
        c=mel(c,(.10,.012,.018),ss(.30,.265,np.linalg.norm(np.stack([X,Y,f],1)-C.OEIL,axis=1))*.9)
        nez=np.exp(-((X/.21)**2+((Y+.55)/.20)**2))*ss(1.05,1.30,f);c=mel(c,(.085,.055,.065),.90*np.clip(nez*1.35,0,1));ru=ru-.12*nez
        lv=ss(.13,.05,np.abs(s-.045))*ss(.6,.8,f);c=mel(c,(.52,.36,.40),.50*lv);ru=ru-.12*lv
        ore=ss(.90,1.02,X)*ss(.42,.30,np.abs(Y+.12))*ss(.25,.1,f);c=mel(c,(.20,.08,.10),.80*ore*ss(-.35,.35,cr+cr2+.25))
        ded=ss(.015,-.03,s)*ss(1.4,1.1,f)*(X<wx+.12)*(np.abs(Y-ym)<hy+.12)*(f<C.devant(X,Y,o)-.045)*ss(-.32,-.18,f);c=mel(c,V(.30,.030,.040),.97*ded);c=mel(c,(.030,.004,.006),ded*ss(.70,.0,f));ru=np.where(ded>.5,.28,ru)
        c=mel(c,(.62,.30,.33),.30*ss(.045,.0,np.abs(bruit(np.stack([q[:,0]*2.0,Y*1.3,f*1.3],1),53)))*ss(.35,.7,Y))
    # la chair à vif : rouge sombre au fond des fibres, rouge clair dessus, luisante
    mu=bruit(p*V(17,6,17),56);fs=fibres(n,p);vif=V(.36,.026,.030)*(1+.45*mu+.30*b2+.55*fs)[:,None]*(1-.75*ss(.0,.5,cr))[:,None]+V(.34,.17,.16)*(.65*ss(.05,.6,-cr)+.30*ss(.45,.95,fs))[:,None];k=np.clip(sang,0,1)*(1-.45*ss(.25,.6,bruit(p*V(15,5,15),68)));c=c*(1-k[:,None])+vif*k[:,None];ru=ru*(1-k)+.33*k
    # les mains et les pieds : clairs, rosis vers le bout, les ongles sombres
    gr=.14*bruit(p*4,57)+.10*bruit(p*17,58);fo=np.zeros(N)
    if n=='main':q=(p-C.POIGNET)/C.MA;fo=.30*ss(.1,-.5,q[:,1]+gr)+.45*ss(-.75,-1.45,q[:,1]+gr)
    if n=='pied':fo=.30*ss(C.CHEVILLE[1]+.2,C.CHEVILLE[1]-.4,y+gr)+.40*ss(-.42,-.62,z-C.DP[2]+gr*.6)
    c=c*(1-fo[:,None])+c*V(1.02,.70,.68)*fo[:,None];ru=ru-.06*fo
    return np.clip(c,0,1),np.clip(ru,.05,1)
MED=[.058,.069] # le creux moyen de la peau : le même zéro pour toutes les pièces, sinon le cou change de teinte
def peindre(nom,v,t,pose,T,n=None):
    o=pose.get('bouche',0);N=len(v)
    if nom=='yeux':
        q=C.loc(C.repos(v,T['tete'],1));s=np.sign(q[:,0]);d=np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1)-C.OEIL;r=np.hypot(d[:,0]+.015,d[:,1]+.01);av=d[:,2]>0;c=np.tile(V(.62,.60,.585),(N,1));ve=np.abs(bruit(q*V(9,9,9),61)+.4*bruit(q*22,62));c=mel(c,(.50,.05,.06),.65*ss(.09,.0,ve)*ss(.09,.2,r));c=mel(c,(.45,.16,.18),.55*ss(.13,.23,r))
        i=ss(.098,.088,r)*av;c=mel(c,(.66,.68,.70),.60*i);c=mel(c,(.30,.32,.38),.40*np.exp(-((r-.092)/.010)**2)*av);c=mel(c,(.004,.004,.006),ss(.024,.018,r)*av);return c,np.full(N,.08)
    if nom=='dents':
        q=C.loc(C.repos(v,T['tete'],1));return V(.42,.35,.23)*(1+.45*bruit(q*V(30,6,30),63))[:,None]*(.35+.65*ss(.0,.13,np.minimum(np.abs(q[:,1]-(C.arc(0,o,0)[1])),np.abs(q[:,1]-(C.arc(0,o,1)[1])))))[:,None],np.full(N,.20)
    if nom=='gencives':
        q=C.loc(C.repos(v,T['tete'],1));b=bruit(q*14,64);c=V(.36,.055,.070)*(1+.35*b+.2*bruit(q*40,65))[:,None];return c*(.25+.75*ss(.15,.85,q[:,2]+.36*o*(q[:,1]<-1.3)))[:,None],np.full(N,.22)
    n=creux(v,t) if n is None else n;T_=C.monter(pose) # creux : la forme est-elle proche devant la peau ?
    def occ(ch,d):
        from multiprocessing import Pool
        C._J=(ch,pose,T_)
        with Pool(4) as po:return np.concatenate(po.map(C._bout,np.array_split(v+n*d,16)))/d
    if nom=='toile':
        q=C.repos(v,T['tronc'],1);b=bruit(q*5,66);tr=np.sin((q[:,0]+q[:,2])*190)*np.sin(q[:,1]*190);cr=1-occ('toile',.03);return V(.050,.050,.058)*(1+.18*tr+.45*b+.25*bruit(q*23,67))[:,None]*(1-.55*ss(.0,.8,cr))[:,None],np.full(N,.9)
    # les creux : sur le corps assemblé
    c1=1-occ('corps',.012);c2=1-occ('corps',.05);print('creux moyens',np.median(c1),np.median(c2));c1,c2=c1-MED[0],c2-MED[1];cr=np.clip(c1*2.0,-1,1);cr2=np.clip(c2*1.9,-1,1)
    _,L=None,{}
    from multiprocessing import Pool
    L={}
    for os_n in T:
        a=os_n if os_n in('tete','tronc') else os_n[:-1];s=1 if os_n[-1]!='G' else -1;q=C.repos(v,T[os_n],s);lo,hi=C.BOITES[a];d=np.linalg.norm(np.maximum(np.maximum(V(*lo)-q,q-V(*hi)),0),axis=1)<.02
        L[os_n]=(a,s,q,d)
    w={};col=np.zeros((N,3),F);ru=np.zeros(N,F);tot=np.zeros(N,F)+1e-9
    for os_n,(a,s,q,d) in L.items():
        if not d.any():continue
        f=C.os_(os_n,pose)[2];e=np.concatenate([f(x) for x in np.array_split(q[d],max(1,int(d.sum())//80000))]);k=np.exp(-np.clip(e,0,1)/.018)+1e-7;c,r=peau(a,q[d]*V(s,1,1) if 0 else q[d],cr[d],cr2[d],o);col[d]+=c*k[:,None];ru[d]+=r*k;tot[d]+=k
    return col/tot[:,None],ru/tot
