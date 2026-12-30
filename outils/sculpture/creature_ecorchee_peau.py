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
def reseau(p,e,g): # des veines fines qui se ramifient : la ligne de partage d'un bruit tordu à deux échelles ; 0 à 1
    w=np.stack([bruit(p*e*1.1,g+1)+.5*bruit(p*e*2.6,g+5),bruit(p*e*1.1,g+2)+.5*bruit(p*e*2.6,g+6),bruit(p*e*1.1,g+3)+.5*bruit(p*e*2.6,g+7)],1);q=p*V(e,e*.34,e)+.42*w;return ss(.034,.004,np.abs(bruit(q,g)))*ss(-.45,.25,bruit(p*e*.5,g+4))
cellules=C.cellules
VEINES={'tete':6.,'tronc':3.4,'bras':4.6,'avant':5.4,'main':7.,'cuisse':3.6,'tibia':4.6,'pied':7.}
def grain(n,p): # la hauteur du relief fin, en unités du jeu : il ne va que dans l'image de relief
    f=.55 if n=='tete' else .8 if n in('main','pied') else 1.;pl=.45+.75*ss(-.3,.5,bruit(p*2.7,108)) # plus marqué par plages
    h=.0015*bruit(p*21,101)+.0010*bruit(p*V(58,40,58),102)+.0006*bruit(p*120,103)
    h=h-.0019*ss(.34,.10,cellules(p*50,104)) # les pores
    h=h-.0011*ss(.13,.0,np.abs(bruit(p*V(17,46,17)+.9*bruit(p*7,105)[:,None],106)+.2*bruit(p*31,109))) # les ridules
    f=f*(1-(.40 if n=='tete' else .70)*C.NET);ve=1-.6*C.NET
    return f*pl*h+ve*.0040*reseau(p,VEINES[n],110)+ve*.0018*reseau(p,VEINES[n]*2.1,120)
def peau(n,p,cr,cr2,o): # p : au repos, côté droit ; cr, cr2 : creux fins et larges
    x,y,z=np.abs(p[:,0]),p[:,1],p[:,2];N=len(p);b1,b2,b3=bruit(p*2.1,41),bruit(p*7,42),bruit(p*31,43);ta=ss(.05,.55,bruit(p*3.3+1.2*bruit(p*2,130)[:,None],131))
    c=np.tile(V(.56,.525,.505),(N,1))*(1+.13*b2+.10*b3+.07*bruit(p*75,132))[:,None]
    # les plages : bleu froid, rose, jaune de vieux bleu, vert de maladie dans les creux
    c=mel(c,(.33,.36,.46),.62*ss(-.1,.7,b1)+.25*ss(.1,.6,bruit(p*4.3,44)));c=mel(c,(.54,.31,.29),.55*ss(.05,.65,bruit(p*2.7,45)));c=mel(c,(.52,.45,.29),.30*ss(.2,.7,bruit(p*2.4,133)))
    ve_=ss(-.35,.45,bruit(p*1.9,71))*(.35+.55*ss(-.15,.35,cr2))
    if n=='tronc':ve_=np.maximum(ve_,.55*ss(1.75,1.35,y)*ss(.35,.55,y)*ss(.34,.15,x))
    if n=='tete':ve_=ve_*ss(3.25,2.9,y)
    c=mel(c,(.33,.37,.25),.60*ve_);c=mel(c,(.25,.12,.20),.55*ta*ss(-.2,.5,bruit(p*1.3,134))) # des bleus
    if n=='cuisse':cr2=cr2*.45;cr=cr*.75 # les sillons se lisent par l'ombre, pas par la peinture
    # rougeurs aux jointures, là où la peau frotte
    J=dict(bras=((C.COUDE,.26),(C.EPAULE,.2)),avant=((C.COUDE,.26),(C.POIGNET,.20)),main=((C.POIGNET,.15),),cuisse=((C.GENOU,.30),),tibia=((C.GENOU,.28),(C.CHEVILLE,.26)),pied=((C.CHEVILLE,.25),),tronc=(),tete=())[n]
    for q,ray in J:c=mel(c,(.50,.20,.18),.55*ss(ray,ray*.2,np.linalg.norm(p-q,axis=1)+.06*b2)*(.55+.45*b2))
    c=mel(c,(.185,.145,.145),.72*ss(.05,.90,cr2));c=mel(c,(.100,.058,.062),.84*ss(.05,.70,cr));c=mel(c,(.74,.68,.60),.62*ss(.05,.6,-cr)) # noir violacé au fond, ivoire sur l'os
    v1,v2=reseau(p,VEINES[n],110),reseau(p,VEINES[n]*2.1,120);c=mel(c,(.17,.19,.33),.50*v1);c=mel(c,(.38,.12,.18),.42*v2*ss(-.1,.4,bruit(p*2.2,135)))
    gr=ss(.30,.12,cellules(p*17,136));c=mel(c,(.22,.13,.10),.55*gr*ss(.05,.5,bruit(p*3.6,137))) # des taches de vieillesse
    po=ss(.34,.10,cellules(p*46,104));c=mel(c,(.20,.10,.10),.30*po*ss(-.4,.4,bruit(p*5,142)));c=mel(c,(.45,.10,.10),.30*ss(.35,.8,bruit(p*58,138)+.5*bruit(p*24,141))*ss(.1,.6,bruit(p*3.1,139))) # les pores, les petits vaisseaux éclatés
    if C.NET: # de loin, seuls comptent les grands creux : les taches s'effacent
        pr=np.tile(V(.52,.475,.43),(N,1))*(1+.10*b2+.14*b1)[:,None];pr=mel(pr,(.20,.17,.185),.55*ss(.0,.7,bruit(p*1.6,152)));pr=mel(pr,(.105,.085,.090),.86*ss(.05,.75,cr2));pr=mel(pr,(.045,.030,.034),.86*ss(.05,.55,cr));pr=mel(pr,(.70,.62,.52),.50*ss(.08,.6,-cr));c=c*(1-.60*C.NET)+pr*.60*C.NET # version 122 : ni pâle ni unie, l'os clair, les creux presque noirs
    hu=ss(-.1,.6,bruit(p*3.9,140));ru=.66-.24*hu+.08*b2+.10*b3+.12*po-.06*v1;sang=np.zeros(N) # sèche par plages, grasse ailleurs
    if n=='tete':
        q=C.loc(p);X,Y,f=np.abs(q[:,0]),q[:,1],q[:,2];ym,hy,wx,D=C.bouche_(o);s=C.cadre(q[:,0],Y,o)
        ec=.10*bruit(q*2.6,51)+.05*bruit(q*8,52)+.10*corde((f+.10*X+.10*Y)*17)*ss(-.2,-.4,Y)
        jo=ss(.32,.70,X+ec+.12*ss(-.9,-1.6,Y))*ss(-.22,-.60,Y+ec-.10*(f-.5))*ss(-.42,-.22,f+ec)*ss(-2.0-1.15*D,-1.6-D,Y+.25*ec)*ss(.05,.20,s+ec*.5)
        go=ss(-1.66-D,-1.80-D,Y)*ss(.46-.06*(Y+1.8+D),.30,X+ec*.6)*ss(-.35,-.05,f)*ss(-3.75,-3.35,Y-.5*X);sang=np.maximum(jo,go*(.25+.65*o))
        la=ss(.26,.12,np.abs(X-.44-.10*ss(-.2,-1.2,Y)+ec*.8))*ss(-.12,-.24,Y)*ss(-1.35-.6*D,-.7,Y)*ss(.55,.8,f)*ss(.0,.12,s)*ss(-.35,.25,bruit(q*V(9,1.1,3),53));sang=np.maximum(sang,la*.62) # les larmes de sang, en filets
        re=np.linalg.norm((np.stack([X,Y,f],1)-C.OEIL)*V(.92,1.05,.75),axis=1);oe=ss(.56,.27,re+.6*ec);c=mel(c,(.115,.030,.045),.94*oe);ru=ru*(1-.6*oe)
        c=mel(c,(.055,.008,.012),ss(.32,.265,np.linalg.norm(np.stack([X,Y,f],1)-C.OEIL,axis=1))*.9)
        nez=np.exp(-((X/.19)**2+((Y+.56)/.18)**2))*ss(1.0,1.25,f);c=mel(c,(.085,.050,.058),.88*np.clip(nez*1.35,0,1)*(.8+.3*b2));ru=ru-.14*nez
        lv=ss(.14,.04,np.abs(s-.045)+.03*b2)*ss(.6,.8,f);c=mel(c,(.27,.125,.135),.66*lv);ru=ru-.30*lv
        ore=ss(.88,1.0,X)*ss(.42,.30,np.abs(Y+.12))*ss(.25,.1,f);c=mel(c,(.20,.07,.09),.75*ore*ss(-.35,.35,cr+cr2+.25))
        ded=ss(.015,-.03,s)*ss(1.4,1.1,f)*(X<wx+.12)*(np.abs(Y-ym)<hy+.12)*(f<C.devant(X,Y,o)-.045)*ss(-.32,-.18,f);c=mel(c,V(.27,.050,.052),.97*ded);c=mel(c,(.040,.008,.010),ded*ss(.55,-.15,f));c=mel(c,(.010,.003,.004),C.NET*.92*ded*ss(.80,.38,f));ru=np.where(ded>.5,.24,ru)
    # la chair à vif, sur les joues et la gorge seulement : rouge sombre au fond des fibres, rouge clair et gras dessus, des lambeaux pâles
    if C.NET:sang=sang*(1-C.NET*(.62-.62*ss(.35,1.,o))) # en chasse, le rouge s'éteint ; il revient avec le cri
    mu=bruit(p*V(17,6,17),56);sang=np.clip(sang+.22*bruit(p*13,143)*ss(.05,.4,sang)*ss(1.,.7,sang),0,1)
    if n=='tete' and sang.any():
        fs=fibres(n,p);co=ss(.38,.95,sang);c=mel(c,(.40,.185,.175),.75*ss(.04,.45,sang)*(.7+.3*b2)) # d'abord la peau enflammée, puis la chair
        vif=V(.215,.034,.034)*(1+.45*mu+.35*b2+.55*fs)[:,None]*(1-.80*ss(.0,.5,cr))[:,None]+V(.30,.18,.155)*(.55*ss(.05,.6,-cr)+.40*ss(.45,.95,fs))[:,None]+V(.10,.08,.03)*ss(.2,.7,bruit(p*9,144))[:,None]
        k=co*(1-.55*ss(.22,.55,bruit(p*V(15,5,15),68)));c=c*(1-k[:,None])+vif*k[:,None];mo=ss(.70,1.,sang)*(1-ss(.2,.6,bruit(p*V(11,5,11),145)));ru=ru*(1-mo)+(.17+.10*b2)*mo+.10*co*(1-mo) # mouillée au centre, sèche au bord
    if n=='main':c=mel(c,(.70,.67,.65),.45*ss(.05,-.35,p[:,1]-C.POIGNET[1])*ss(.5,.0,cr2)) # les mains, blanches
    # les mains et les pieds : clairs, rosis vers le bout, la crasse au fond des plis
    gr=.14*bruit(p*4,57)+.10*bruit(p*17,58);fo=np.zeros(N)
    if n=='main':q=(p-C.POIGNET)/C.MA;fo=.35*ss(.1,-.5,q[:,1]+gr)+.55*ss(-.75,-1.45,q[:,1]+gr)
    if n=='pied':fo=.35*ss(C.CHEVILLE[1]+.2,C.CHEVILLE[1]-.4,y+gr)+.50*ss(-.42,-.62,z-C.DP[2]+gr*.6)
    fo=fo*(1-.7*C.NET)
    c=c*(1-fo[:,None])+c*V(1.04,.80,.76)*fo[:,None];ru=ru-.06*fo
    if C.NET: # en jeu : la peau mate, et le brillant réservé aux plaies, aux lèvres et aux orbites
        mou=np.clip(ss(.55,.30,ru),0,1);ru=ru*(1-C.NET)+C.NET*((.75+.08*b2)*(1-mou)+.28*mou)
    return np.clip(c,0,1),np.clip(ru,.05,1)
MED=[.058,.069] # le creux moyen de la peau : le même zéro pour toutes les pièces, sinon le cou change de teinte
def peindre(nom,v,t,pose,T,n=None):
    o=pose.get('bouche',0);N=len(v)
    if nom=='yeux':
        q=C.loc(C.gauchir(C.repos(v,T['tete'],1),1));s=np.sign(q[:,0]);d=np.stack([np.abs(q[:,0]),q[:,1],q[:,2]],1)-C.OEIL;r=np.hypot(d[:,0]+.012-.030*s,d[:,1]+.018);av=d[:,2]>0;c=np.tile(V(.52,.49,.45),(N,1))*(1-.55*ss(.10,.24,r))[:,None];ve=np.abs(bruit(q*V(9,9,9),61)+.4*bruit(q*22,62));c=mel(c,(.40,.03,.04),.85*ss(.08,.0,ve)*ss(.07,.17,r));c=mel(c,(.30,.05,.06),.70*ss(.12,.22,r))
        i=ss(.098,.088,r)*av;c=mel(c,(.66,.68,.70),.60*i);c=mel(c,(.30,.32,.38),.40*np.exp(-((r-.092)/.010)**2)*av);c=mel(c,(.004,.004,.006),ss(.024,.018,r)*av);return c,np.full(N,.08+.12*C.NET)
    if nom=='dents': # brunes à la racine, tartre par taches, plus pâles à la pointe, fendillées
        q=C.loc(C.gauchir(C.repos(v,T['tete'],1),1));ra=np.minimum(np.abs(q[:,1]-C.arc(0,o,0)[1]),np.abs(q[:,1]-C.arc(0,o,1)[1]));te=bruit(q*V(5,.1,5),146);c=V(.47,.40,.285)*(1+.30*te+.16*bruit(q*V(34,5,34),63))[:,None]
        c=mel(c,(.20,.12,.055),.85*ss(.13,.0,ra+.05*bruit(q*15,147)));c=mel(c,(.26,.17,.07),.55*ss(.1,.55,bruit(q*11,148)));c=mel(c,(.10,.06,.04),.5*ss(.05,.0,np.abs(bruit(q*V(16,3,16),149))));return c,.20+.18*ss(.0,.5,bruit(q*9,150))
    if nom=='bave':return np.tile(V(.50,.46,.42),(N,1)),np.full(N,.05+.15*C.NET)
    if nom=='gencives':
        q=C.loc(C.gauchir(C.repos(v,T['tete'],1),1));b=bruit(q*14,64);ym,hy,wx,D=C.bouche_(o);la=ss(.33,.24,np.abs(q[:,0]-.03))*(q[:,1]<ym+.1)*ss(.92-.36*o,.84-.36*o,q[:,2]+.05*b);c=V(.31,.085,.085)*(1+.30*b+.2*bruit(q*40,65))[:,None];c=mel(c,(.40,.19,.18),.6*ss(.1,.6,bruit(q*V(22,6,22),151)));l=V(.36,.150,.145)*(1+.35*bruit(q*26,152)+.2*b)[:,None];l=mel(l,(.44,.36,.30),.45*ss(-.1,.5,bruit(q*6,153)));c=c*(1-la[:,None])+l*la[:,None]
        return c*(1-.8*C.NET*ss(.55,.20,q[:,2]+.30*o*(q[:,1]<-1.3)))[:,None]*(.35+.65*ss(-.15,.55,q[:,2]+.30*o*(q[:,1]<-1.3)))[:,None],.16+.14*ss(-.2,.5,bruit(q*8,154))+.16*la
    n=creux(v,t) if n is None else n;T_=C.monter(pose) # creux : la forme est-elle proche devant la peau ?
    def occ(ch,d):
        from multiprocessing import Pool
        C._J=(ch,pose,T_)
        with Pool(4) as po:f=np.concatenate(po.map(C._bout,np.array_split(v+n*d,16)))
        return (f-FO.get(ch,0))/(d or 1) # ce qui est caché sous la pièce voisine se découvre quand il bouge : ni plus sombre, ni plus clair
    if nom=='pagne':
        q=C.buste(v,T);b=bruit(q*4,66);tr=np.sin(q[:,0]*150+q[:,2]*150)*np.sin(q[:,1]*150);cr=1-occ('pagne',.03);return V(.075,.064,.054)*(1+.14*tr+.40*b+.25*bruit(q*V(18,5,18),67))[:,None]*(1-.55*ss(.0,.8,cr))[:,None]*(1-.45*ss(.0,-.6,q[:,1]))[:,None],np.full(N,.95)
    if nom=='toile':
        q=C.buste(v,T);b=bruit(q*5,66);tr=np.sin((q[:,0]+q[:,2])*190)*np.sin(q[:,1]*190);cr=1-occ('toile',.03);return V(.050,.050,.058)*(1+.18*tr+.45*b+.25*bruit(q*23,67))[:,None]*(1-.55*ss(.0,.8,cr))[:,None],np.full(N,.9)
    # les creux : sur le corps assemblé
    FO.pop('corps',None);FO['corps']=np.minimum(occ('corps',0.),0)
    ca=C.ss(-.005,-.05,FO['corps']);vu=ca<.01;ne=lambda c:c*(1-ca)+np.median(c[vu])*ca # sous la peau, le relief mesuré ne veut rien dire : ton moyen
    c1=ne(1-occ('corps',.012));c2=ne(1-occ('corps',.05));print('creux moyens',np.median(c1),np.median(c2));c1,c2=c1-MED[0],c2-MED[1];cr=np.clip(c1*2.0,-1,1);cr2=np.clip(c2*1.9,-1,1)
    cr3=ne(1-occ('corps',.17));fin=ne(1-occ('corps',-.055))
    C._J=(pose,T_,o,v,cr,cr2,cr3,fin)
    from multiprocessing import Pool
    with Pool(4) as po:R=po.map(_paquet,[(i,min(N,i+60000)) for i in range(0,N,60000)],chunksize=1)
    R=np.concatenate(R);peindre.grain=R[:,4];return R[:,:3],R[:,3]
FO={}
def valeur(a,q): # la lumière du corps : le visage et les mains clairs, le reste mangé par l'ombre
    y=q[:,1];t=lambda h,b:np.clip((h-y)/(h-b),0,1)
    if a=='tete':z=q[:,2]+C.VOUTE+.45*(y-2.9);n=C.ss(3.42,3.18,y)*C.ss(-.62,-.38,z);return (.52+.36*C.ss(2.55,2.95,y))*(1-.42*n) # la nuque dans l'ombre : claire, elle faisait une capuche
    if a=='tronc':return .23+.29*C.ss(.9,2.45,y)
    if a=='bras':return .50-.18*t(C.EPAULE[1],C.COUDE[1])
    if a=='avant':return .32+.34*t(C.COUDE[1],C.POIGNET[1])**1.6
    return np.full(len(q),dict(main=.70,cuisse=.26,tibia=.26,pied=.34)[a],F)
def _paquet(ab): # les os proches de chaque point, fondus d'après leur distance
    pose,T,o,v,cr,cr2,cr3,fin=C._J;a_,b_=ab;v,cr,cr2,cr3,fin=v[a_:b_],cr[a_:b_],cr2[a_:b_],cr3[a_:b_],fin[a_:b_];S=np.zeros((len(v),5),F);tot=np.zeros(len(v),F)+1e-9
    for os_n in[n for n in T if n not in("bassin","plie")]:
        a=os_n if os_n in('tete','tronc') else os_n[:-1];s=1 if os_n[-1]!='G' else -1;q0=C.place(v,T,os_n,s);lo,hi=C.BOITES[a];d=np.linalg.norm(np.maximum(np.maximum(V(*lo)-q0,q0-V(*hi)),0),axis=1)<.02
        if not d.any():continue
        q0=q0[d];q=C.gauchir(q0,s);k=np.exp(-np.clip(C.os_(os_n,pose)[2](q),0,1)/.038)+1e-7;c,r=peau(a,q,cr[d],cr2[d],o);c=c*(1-C.NET*(1-valeur(a,q)))[:,None];S[d]+=np.column_stack([c,r,grain(a,q0+(0 if s>0 else 23.))])*k[:,None];tot[d]+=k
    S=S/tot[:,None];c=S[:,:3];f=(1-.75*C.NET)*ss(.12,.75,fin)*ss(.25,.6,c.mean(1));c=c*(1-f[:,None]*V(-.02,.22,.27)) # la lumière traverse ce qui est mince : oreilles, bouts de doigts, ailes du nez
    a=ss(.10,.95,cr3);S[:,:3]=c*(1-a[:,None]*V(.80,.85,.84));return S.astype(F) # l'ombre large : orbites, cou, aisselles, dessous des côtes
