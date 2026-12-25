# cerf_os.py source.glb source.json sortie : le cerf à crâne nu. Le corps, les bois et les oreilles viennent du cerf d'avant (version 67 : git show 7693e69:modeles/monstres/cerf.glb) ;
# le crâne et la mâchoire de crane_cerf.py ; la crinière et les lambeaux sont faits ici. Imprime la ligne à recopier dans STATURES.cerf (Catalogue.luau).
import bpy,sys,os,json,math,numpy as np
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import crane_cerf as K,pattes_cerf as PC,endroit
from recuire import bruit,poils
SRC,JS,OUT=sys.argv[1:4];TA=int(os.environ.get('TA',2048));rg=np.random.default_rng(12);V=lambda *a:np.array(a,float)
jeu=lambda a:np.stack([a[:,0],a[:,2],-a[:,1]],1);ble=lambda a:np.stack([a[:,0],-a[:,2],a[:,1]],1);ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=SRC);O=bpy.data.objects
def lire(o):
    m=o.data;m.calc_loop_triangles();m.corner_normals;L=np.array([l.vertices for l in m.loop_triangles]);Q=np.array([l.loops for l in m.loop_triangles]);v=jeu(np.array([x.co for x in m.vertices]));n=jeu(np.array([c.vector for c in m.corner_normals]))[Q];u=np.array([x.uv for x in m.uv_layers.active.data])[Q];return v,L,n,u
def image(nom):i=next(i for i in bpy.data.images if i.name==nom);w,h=i.size;a=np.empty(w*h*4,'f4');i.pixels.foreach_get(a);return a.reshape(h,w,4)[...,:3]
def nor(a):return a/(np.linalg.norm(a,axis=-1,keepdims=True)+1e-12)
def porter(f,v,L,n,e=1e-3): # les normales suivent la déformation
    p=v[L].reshape(-1,3);J=np.stack([(f(p+d*e)-f(p-d*e))/(2*e) for d in np.eye(3)],-1);C=np.stack([np.cross(J[:,:,1],J[:,:,2]),np.cross(J[:,:,2],J[:,:,0]),np.cross(J[:,:,0],J[:,:,1])],-1);return f(v),nor(np.einsum('nij,nj->ni',C,n.reshape(-1,3))).reshape(n.shape)
# --- le corps : le dos se casse en avant au-dessus de la ceinture, les bras s'allongent
Y0,LON,ANG,Z0=.95,1.75,math.radians(42),.10
def plier(p):
    p=np.atleast_2d(np.asarray(p,float));s=p[:,1]-Y0;t=np.clip(s/LON,0,1);a=ANG*t;k=LON/ANG;y=Y0+k*np.sin(a);z=Z0-k*(1-np.cos(a));r=np.maximum(s-LON,0);y=np.where(s<0,p[:,1],y+r*np.cos(a));z=np.where(s<0,Z0,z-r*np.sin(a));d=(p[:,2]-Z0)*(1+.10*ss(.5,1,t));x=p[:,0]*(1+.10*ss(.45,.9,t)) # l'épine, puis l'écart à l'épine
    return np.stack([x,y+d*np.sin(a),z+d*np.cos(a)],1)
AV=dict(Waist=[V(.003,.935,.085)],Neck=[V(.042,2.62,.05)],Left=[V(-.59,2.51,.424),V(-.825,1.069,.424),V(-.907,-.38,.352),V(-.274,.128,.049),V(-.378,-1.29,.049),V(-.419,-2.975,.049)],Right=[V(.963,2.327,.288),V(1.201,.866,.288),V(1.28,-.508,.22),V(.315,.128,-.128),V(.417,-1.262,-.128),V(.458,-2.957,-.128)])
ALL=1.10;EP={c:plier(AV[c][0])[0]+V(s*.10,-.08,-.06) for c,s in(('Left',-1),('Right',1))}
def bras(c,p):q=np.asarray(p,float)-AV[c][0];return EP[c]+q*V(1.04,ALL,1.04)
MAIN={'Left':1.45,'Right':1.22}
def main(c,p):w=bras(c,AV[c][2]);return w+(np.asarray(p,float)-AV[c][2])*MAIN[c]
R=[] # (nom, sommets, faces, normales par coin, uv par coin, matière)
MAT={}
for n in('LowerTorso','UpperTorso',*[c+m for c in('Left','Right') for m in('UpperArm','LowerArm','Hand')],'Arme','RepO','RepX','RepY'):
    v,L,N,U=lire(O[n]);c='Left' if n[:4]=='Left' else 'Right'
    f=plier if n=='UpperTorso' else (lambda p:bras(c,p)) if n.endswith('Arm') else (lambda p:main(c,p)) if n.endswith('Hand') else (lambda p:p+(main('Right',V(1.23,-.75,-.02))-V(1.23,-.75,-.02))) if n=='Arme' else (lambda p:p)
    if n=='UpperTorso':TORSE=(v,L,N,U)
    v,N=porter(f,v,L,N);R.append([n,v,L,N,U,'corps'])
# la manche descendait sous le coude : bras plié, elle dépassait comme un tuyau. Ce qui est plus bas passe à l'avant-bras, avec un recouvrement
for c in('Left','Right'):
    h,b=(next(r for r in R if r[0]==c+m) for m in('UpperArm','LowerArm'));y=h[1][h[2]].mean(1)[:,1]-bras(c,AV[c][1])[1];bas=y<.20;reste=y>-.13;print(c,'manche',bas.sum(),'sur',len(y))
    b[1:5]=np.concatenate([b[1],h[1]]),np.concatenate([b[2],h[2][bas]+len(b[1])]),np.concatenate([b[3],h[3][bas]]),np.concatenate([b[4],h[4][bas]]);h[2],h[3],h[4]=h[2][reste],h[3][reste],h[4][reste]
for r in R: # les sommets devenus inutiles s'en vont : la taille des pièces en dépend
    u,i=np.unique(r[2],return_inverse=True);r[1]=r[1][u];r[2]=i.reshape(-1,3)
# --- la tête : le crâne au bout d'un cou qui plonge
SK=.94;NU=plier(AV['Neck'][0])[0];H0=NU+V(-.02,.36,-.40);PI=math.radians(9)
def poser(p):p=np.asarray(p,float)*SK;y,z=p[...,1],p[...,2];return np.stack([p[...,0],y*math.cos(PI)+z*math.sin(PI),z*math.cos(PI)-y*math.sin(PI)],-1)+H0
def maigrir(v,t,c):
    m=bpy.data.meshes.new('m');m.from_pydata(v.tolist(),[],t.tolist());o=bpy.data.objects.new('m',m);bpy.context.scene.collection.objects.link(o);q=o.modifiers.new('d','DECIMATE');q.ratio=min(1,c/len(t));e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh();e.calc_loop_triangles();r=np.array([x.co for x in e.vertices]),np.array([x.vertices for x in e.loop_triangles]);bpy.data.objects.remove(o);return r
A=[] # morceaux de l'atlas de la tête : nom, v finale, faces, normales, v locale, matière, ombre
def grad(f,v,e):return nor(np.stack([f(v+V(*d)*e)-f(v-V(*d)*e) for d in np.eye(3)],-1))
for nom,liste in K.morceaux().items():
    for f,lo,hi,pas,c,m in liste:
        v,t=maigrir(*K.tirer(f,lo,hi,pas),c);n=grad(f,v,pas*.8);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
        if (g*n[t[:,0]]).sum()<0:t=t[:,::-1]
        ao=np.mean([np.clip(f(v+n*h)/h,0,1) for h in(.03,.07,.14)],0) if m==0 else np.ones(len(v));W=poser(v);A.append((nom,W,t,nor(poser(n)-poser(0*n))[t],v,m,ao,None))
print('crane',sum(len(a[2]) for a in A))
# les bois : pris sur l'ancienne tête, replantés sur les pivots
v,L,N,U=lire(O['Head']);TETE=image('cerf_tete');CX=-.035
def lue(im,u):h,w=im.shape[:2];return im[np.clip((u[...,1]%1*h).astype(int),0,h-1),np.clip((u[...,0]%1*w).astype(int),0,w-1)]
c=v[L].mean(1);co=lue(TETE,U.mean(1));lum=co.max(1);par=np.arange(len(v));cle={};rep=np.array([cle.setdefault(tuple(q),i) for i,q in enumerate(np.round(v,4))])
garde=((c[:,1]>3.98)&(abs(c[:,0]-CX)>.24)|(abs(c[:,0]-CX)>.62)&(c[:,1]>3.8))
for s in(1,-1):
    k=garde&((c[:,0]-CX)*s>0);t=L[k];u,i=np.unique(t,return_inverse=True);w=v[u];bas=w[w[:,1]<w[abs(w[:,0]-CX)<.62][:,1].min()+.10];bas=bas[abs(bas[:,0]-CX)<.62].mean(0);but=poser((K.PED+V(.03,.03,.0))*V(s,1,1));A.append(('Head',(w-bas)*V(1.06,1.04,1.06)+but,i.reshape(-1,3),N[k],w,3,np.ones(len(u)),U[k]));print('bois',s,k.sum(),bas.round(2))
OR=V(.40,.27,-.20)
for n,s in(('OreilleD',1),('OreilleG',-1)):
    v,L,N,U=lire(O[n]);piv=V(.38*s,3.727,-.685);A.append((n,(v-piv)*1.0+poser(OR*V(s,1,1)),L,N,v,4,np.ones(len(v)),U))
# le dépliage commun
d=0;vv,ff=[],[]
for a in A:vv.append(a[1]);ff.append(a[2]+d);d+=len(a[1])
vv,ff=np.concatenate(vv),np.concatenate(ff);me=bpy.data.meshes.new('a');me.from_pydata(vv.tolist(),[],ff.tolist());b=bpy.data.objects.new('a',me);bpy.context.scene.collection.objects.link(b);bpy.context.view_layer.objects.active=b;b.select_set(True);me.uv_layers.new(name='UVMap')
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(64),island_margin=.0015,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
uv=np.empty(len(me.loops)*2,'f4');me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,3,2);assert len(uv)==len(ff);i0=0
for a in A:
    if a[5] in(3,4):uv[i0:i0+len(a[2])]*=.62 # les bois et les oreilles laissent la place au visage
    i0+=len(a[2])
me.uv_layers[0].data.foreach_set('uv',uv.ravel());bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(margin=.002,rotate=True,scale=True,shape_method='AABB');bpy.ops.object.mode_set(mode='OBJECT')
me.uv_layers[0].data.foreach_get('uv',u:=np.empty(len(me.loops)*2,'f4'));uv=u.reshape(-1,3,2);uv=(uv-uv.min((0,1)))/(uv.max((0,1))-uv.min((0,1))).max()*.994+.003;bpy.data.objects.remove(b)
# --- la peinture : la place de chaque point de l'image sur le modèle
def etaler(uv,T): # pour chaque pixel : la face, les poids
    face=np.full((T,T),-1,int);B=np.zeros((T,T,3),'f4');q=uv*T-.5
    for i,(a,b,c) in enumerate(q):
        x0,y0=np.floor(np.minimum(np.minimum(a,b),c)-1).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(a,b),c)+1).astype(int);x0,y0=max(x0,0),max(y0,0);x1,y1=min(x1,T-1),min(y1,T-1);D=(b[0]-a[0])*(c[1]-a[1])-(c[0]-a[0])*(b[1]-a[1])
        if abs(D)<1e-9 or x1<x0 or y1<y0:continue
        X,Y=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));l1=((X-a[0])*(c[1]-a[1])-(c[0]-a[0])*(Y-a[1]))/D;l2=((b[0]-a[0])*(Y-a[1])-(X-a[0])*(b[1]-a[1]))/D;l0=1-l1-l2;e=1.5/math.sqrt(abs(D));ok=(np.minimum(np.minimum(l0,l1),l2)>-e);S=face[y0:y1+1,x0:x1+1];dedans=np.minimum(np.minimum(l0,l1),l2)>=0;ok&=dedans|(S<0);S[ok]=i;B[y0:y1+1,x0:x1+1][ok]=np.stack([l0,l1,l2],-1)[ok]
    return face,B
F,BA=etaler(uv,TA);img=np.full((TA,TA,3),.05,'f4');ru=np.full((TA,TA),.8,'f4');rel=np.zeros((TA,TA,3),'f4')+V(.5,.5,1);i0=0
C=lambda *h:np.array(h,'f4')
for nom,W,t,N,loc,m,ao,Uo in A:
    k=(F>=i0)&(F<i0+len(t));fi=F[k]-i0;w=BA[k][:,:,None];p=(loc[t][fi]*w).sum(1);o=(ao[t][fi]*w[...,0]).sum(1);nn=nor((N[fi]*w).sum(1));i0+=len(t)
    if m==0:
        def haut(q):
            fente=np.abs(bruit(q*V(4,4,2.2)+bruit(q*9,31)[:,None]*.35,21));f2=np.abs(bruit(q*V(9,9,5)+bruit(q*17,32)[:,None]*.3,22));return .25*bruit(q*26,23)+.20*bruit(q*64,24)-1.5*(1-ss(0,.035,fente))-.7*(1-ss(0,.05,f2))*ss(.1,.5,bruit(q*5,25))
        h=haut(p);fente=1-ss(0,.03,np.abs(bruit(p*V(4,4,2.2)+bruit(p*9,31)[:,None]*.35,21)));x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]
        c=C(.78,.72,.59)*(1+.09*bruit(p*4,1)+.06*bruit(p*15,2)+.05*bruit(p*60,3))[:,None]
        tache=ss(.05,.75,bruit(p*3.1,4)+.35*bruit(p*11,5));c=c*(1-.42*tache[:,None])+C(.40,.29,.17)*.42*tache[:,None]
        creux=1-ss(.30,.92,o);c=c*(1-.86*creux[:,None])+C(.10,.055,.035)*.86*creux[:,None];c*=(1-.72*fente)[:,None]
        sang=ss(.10,.6,bruit(p*V(7,3,7),6)+.5*ss(-1.15,-1.75,z)+.35*ss(-.05,-.30,y)-.35)*.72;c=c*(1-sang[:,None])+C(.23,.045,.03)*sang[:,None] # la gueule, tachée
        chair=ss(-.32,-.06,z+.16*bruit(p*6,7)+.05*bruit(p*22,8));c=c*(1-chair[:,None])+(C(.17,.06,.045)*(1+.4*bruit(p*V(30,8,30),9))[:,None])*chair[:,None] # ce qui reste de peau, vers la nuque
        q=np.stack([x,y,z],1)-K.O;d=q@K.NO;r=np.sqrt(np.maximum((q*q).sum(1)-d*d,0));noir=(1-ss(.165,.205,r))*(1-ss(-.02,.07,d))*(nom=='Head');nz=(1-ss(.055,.10,np.sqrt(x**2+((y+.03)*.6)**2)))*ss(-1.38,-1.5,z)*(1-ss(.0,.12,y-.05))*(nom=='Head')*ss(.02,-.25,nn[:,1]*0+(o-.8));c*=(1-.97*np.maximum(noir,nz))[:,None];ro=.62+.2*creux
    elif m==1:
        haut=lambda q:.3*bruit(q*V(60,14,60),40);h=haut(p);e=np.clip(np.minimum(abs(p[:,1]+.20),abs(p[:,1]+.45))/.16,0,1);c=(C(.30,.17,.09)*(1-e)[:,None]+C(.80,.72,.52)*e[:,None])*(1+.10*bruit(p*V(70,10,70),41))[:,None];ro=np.full(len(p),.35)
    elif m==2:haut=lambda q:.6*bruit(q*50,50);c=(C(.006,.004,.004) if nom=='Head' else C(.16,.055,.065))*(1+.3*bruit(p*30,51))[:,None];ro=np.full(len(p),.95 if nom=='Head' else .38)
    else:
        haut=None;c=lue(TETE,(Uo[fi]*w).sum(1))
        if m==3:pied=ss(4.35,3.95,p[:,1])*(abs(p[:,0]-CX)<.65);g=c.max(1);c=np.where((g<.30)[:,None]&(p[:,1]<4.4)[:,None],C(.36,.28,.19)*(1+.3*bruit(p*20,60))[:,None],c);c=c*(1-.55*pied[:,None])
        ro=np.full(len(p),.72 if m==3 else .9)
    img[k]=c;ru[k]=ro
    if haut: # le relief fin, rangé dans le repère de la texture
        e=.0035;H=np.stack([haut(p+V(*q)*e)-haut(p-V(*q)*e) for q in np.eye(3)],1)/(2*e)*.0032;n2=nor(nn-(H-(H*nn).sum(1)[:,None]*nn));P3=W[t];U3=uv[i0-len(t):i0];e1,e2=P3[:,1]-P3[:,0],P3[:,2]-P3[:,0];u1,u2=U3[:,1]-U3[:,0],U3[:,2]-U3[:,0];D=u1[:,0]*u2[:,1]-u2[:,0]*u1[:,1];D=np.where(abs(D)<1e-12,1e-12,D);Tg=(e1*u2[:,1:2]-e2*u1[:,1:2])/D[:,None];Bt=(e2*u1[:,0:1]-e1*u2[:,0:1])/D[:,None];T_=Tg[fi];T_=nor(T_-(T_*nn).sum(1)[:,None]*nn);B_=np.cross(nn,T_);B_*=np.sign((B_*Bt[fi]).sum(1))[:,None];rel[k]=np.stack([(n2*T_).sum(1),(n2*B_).sum(1),(n2*nn).sum(1)],1)*.5+.5
i0=0;G={}
for nom,W,t,N,loc,m,ao,Uo in A:G.setdefault(nom,[]).append((W,t,N,uv[i0:i0+len(t)]));i0+=len(t)
def joindre(L):
    d=0;a,b,c,e=[],[],[],[]
    for v,t,n,u in L:a.append(v);b.append(t+d);c.append(n);e.append(u);d+=len(v)
    return [np.concatenate(x) for x in(a,b,c,e)]
for nom,L in G.items():R.append([nom,*joindre(L),'tete'])
# --- la crinière : des mèches pleines (trois pans), et le fourreau du cou. L'image : les trois quarts de poils, le reste d'étoffe à carreaux
MW=1024;Y,X=np.mgrid[0:MW,0:MW];p=np.stack([X.ravel()/MW,np.zeros(MW*MW),Y.ravel()/MW],1);g=lambda fx,fy,s:bruit(np.stack([p[:,0]*fx+.02*np.sin(p[:,2]*9),p[:,2]*fy,p[:,1]],1),s).reshape(MW,MW)
fil=.5*g(260,7,70)+.4*g(110,4,71)+.3*g(34,2,72);v_=Y/MW;poil=C(.185,.135,.100)*(np.clip(1+.8*fil,.12,2.4)*(.30+1.05*v_**.9)*(.75+.5*np.floor(X/MW*9)%3/2))[...,None];gx=np.gradient(fil,axis=1);gy=np.gradient(fil,axis=0)
ca,cb=(np.sin(X*2*np.pi/64)>0)*1.,(np.sin(Y*2*np.pi/64)>0)*1.;drap=(C(.30,.035,.03)*(ca*cb)[...,None]+C(.12,.022,.02)*(ca+cb-2*ca*cb)[...,None]+C(.03,.02,.02)*((1-ca)*(1-cb))[...,None])*(1+.25*g(300,300,73)+.3*g(14,14,74))[...,None]*(1-.5*v_[...,None])
et=X>=MW*.76;mane=np.where(et[...,None],drap,poil)[::-1];mr=nor(np.stack([-gx*1.1,gy*1.1,np.ones_like(gx)],-1));mr=np.where(et[...,None],V(0,0,1),mr)[::-1]*.5+.5
def meche(p,n,dr,l,w,etoffe=False,courbe=.25):
    n=nor(V(*n));dr=nor(V(*dr));cs=nor(np.cross(n,dr));k=4;v=[];nn=[];u=[];u0=rg.uniform(.78,.93) if etoffe else rg.uniform(.02,.62);lu=.05 if etoffe else .10
    for i in range(k):
        s=i/(k-1);e=(1-s**1.6) if not etoffe else (1-.55*s);h=nor(n+dr*s*.6);c=p+dr*l*s+V(0,-1,0)*l*courbe*s*s+n*l*.10*math.sin(s*2.6);e=max(e,.02)
        for q,(a,b) in enumerate(((-1,0),(0,.42 if not etoffe else .06),(1,0))):v.append(c+cs*a*w*.5*e+h*b*w*e);nn.append(nor(h+cs*a*.55));u.append((u0+lu*(q*.5),1-s*.97-.01))
    v,nn,u=map(np.array,(v,nn,u));t=[]
    for i in range(k-1):
        a=i*3
        for x,y in((0,1),(1,2),(2,0)):t+=[(a+x,a+3+x,a+3+y),(a+x,a+3+y,a+y)]
    t=np.array(t);g_=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);c=v.reshape(-1,3,3).mean(1).repeat(3,0)
    if (g_*(v[t].mean(1)-c[t].mean(1))).sum()<0:t=t[:,::-1]
    return v,t,nn[t],u[t]
def semer(v,L,N,nb,poids,ecart):
    a=np.linalg.norm(np.cross(v[L[:,1]]-v[L[:,0]],v[L[:,2]]-v[L[:,0]]),axis=1)*poids;pris=[]
    for i in rg.choice(len(L),nb*30,p=a/a.sum()):
        b=rg.dirichlet((1,1,1));p=b@v[L[i]]
        if all(np.linalg.norm(p-q[0])>ecart for q in pris):pris.append((p,nor(b@N[i]),i))
        if len(pris)>=nb:break
    return pris
v,L,N,U=TORSE;c=v[L].mean(1);w,Nw=porter(plier,v,L,N);dos=ss(-.1,.35,c[:,2]);haut_=ss(1.72,2.25,c[:,1]);CR=[]
for p,n,i in semer(w,L,Nw,330,haut_*(.35+.9*dos),.06):
    q=c[i];d=ss(.0,.4,q[2])*ss(.75,.1,abs(q[0]-.1));o=V(p[0]*.35,-1,.55) if q[2]>.12 else V(p[0]*.25,-1,-.12);o=o-n*(o@n)*.75+n*.22;CR.append(meche(p-n*.05,n,o+rg.normal(0,.16,3),rg.uniform(.32,.54)+.34*d,rg.uniform(.09,.17)))
print('criniere',len(CR))
# les lambeaux de la chemise, à l'ourlet et sous les épaules
im=image('cerf_corps');cu=lue(im,U.mean(1));rouge=(cu[:,0]>1.7*cu[:,1])&(cu[:,0]>.05)
for p,n,i in semer(w,L,Nw,34,rouge*(c[:,1]<1.18)*(c[:,1]>.55)+1e-9,.10):CR.append(meche(p-n*.01,n,V(0,-1,0)+n*.12+rg.normal(0,.08,3),rg.uniform(.30,.75),rg.uniform(.12,.22),True,.1))
R.append(['Criniere',*joindre(CR),'cou'])
# le cou : un fourreau de la poitrine à la nuque, hérissé
B=[plier(V(.02,2.10,.06))[0],plier(V(.02,2.62,.04))[0],H0+V(0,-.02,.16),poser(V(0,.10,-.22)),poser(V(0,.12,-.42))];ra=[(.40,.36),(.36,.36),(.30,.35),(.26,.30),(.16,.18)];sg,kk=26,17;tt=np.linspace(0,4,kk);from scipy.interpolate import PchipInterpolator as PI_
cc=PI_(range(5),np.array(B))(tt);rr=PI_(range(5),np.array(ra))(tt);v=[];n=[];u=[]
for i in range(kk):
    d=nor(cc[min(i+1,kk-1)]-cc[max(i-1,0)]);x_=V(1,0,0);h_=nor(np.cross(x_,d))
    for j in range(sg+1):a=2*math.pi*(j%sg)/sg;m=1+.05*math.sin(5*a+i*.7);n.append(nor(x_*math.sin(a)/rr[i][0]+h_*math.cos(a)/rr[i][1]));v.append(cc[i]+x_*math.sin(a)*rr[i][0]*m+h_*math.cos(a)*rr[i][1]*m);u.append((.02+.72*abs(2*(j/sg)-1),.30+.6*i/kk))
v,n,u=map(np.array,(v,n,u));t=np.array([q for i in range(kk-1) for j in range(sg) for a in[i*(sg+1)+j] for q in((a,a+1,a+sg+2),(a,a+sg+2,a+sg+1))]);g_=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]]);t=t if (g_*n[t[:,0]]).sum()>0 else t[:,::-1];CO=[(v,t,n[t],u[t])];ax=nor(cc[3]-cc[0]);avant=v[t].mean(1)
haut_=ss(0,.15,(avant-B[0])@ax)*(1-ss(.0,.10,(avant-poser(V(0,.10,-.16)))@ax))
for p,m,i in semer(v,t,n[t],290,haut_,.06):
    dessus=ss(-.1,.7,m[1]);o=-ax*1.0+V(0,-.45*(1-dessus),0)+V(np.sign(p[0])*.25*dessus,0,0);o=o-m*(o@m)*.6+m*(.20+.18*dessus);CO.append(meche(p-m*.05,m,o+rg.normal(0,.15,3),rg.uniform(.30,.46)+.22*dessus+.22*ss(.2,-.7,m[1]),rg.uniform(.08,.15)))
R.append(['Cou',*joindre(CO),'cou']);print('cou',len(CO))
# --- les pattes : une image à part, les quatre cinquièmes pour la peau et la corne, une bande de poils et une de toile pour les mèches
print('pattes');PA=[]
for c,s in(('Left',-1),('Right',1)):
    h=AV[c][3];AV[c][4:]=[h+PC.GENOU*V(s,1,1),h+PC.JARRET*V(s,1,1)]
    for nom,L_ in PC.FORMES.items():
        for k,(f,lo,hi,pas,cb) in enumerate(L_):
            v,t=maigrir(*K.tirer(f,lo,hi,pas),cb);n=grad(f,v,pas*.8);g_=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
            if (g_*n[t[:,0]]).sum()<0:t=t[:,::-1]
            ao=np.mean([np.clip(f(v+n*d)/d,0,1) for d in(.03,.08)],0);PA.append((c+nom,v,t,n[t],k,s,ao,h))
vv,ff,d=[],[],0
for a in PA:vv.append(a[1]+V(0,0,3*len(vv)));ff.append(a[2]+d);d+=len(a[1])
vv,ff=np.concatenate(vv),np.concatenate(ff);me=bpy.data.meshes.new('p');me.from_pydata(vv.tolist(),[],ff.tolist());b=bpy.data.objects.new('p',me);bpy.context.scene.collection.objects.link(b);bpy.ops.object.select_all(action='DESELECT');bpy.context.view_layer.objects.active=b;b.select_set(True);me.uv_layers.new(name='UVMap')
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.003,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
me.uv_layers[0].data.foreach_get('uv',u:=np.empty(len(me.loops)*2,'f4'));up=u.reshape(-1,3,2);up=(up-up.min((0,1)))/(up.max((0,1))-up.min((0,1)))*V(.80,.994)+.003;bpy.data.objects.remove(b)
TP=1024;F,BA=etaler(up,TP);ip=np.full((TP,TP,3),.06,'f4');rp=np.full((TP,TP),.88,'f4');np_=np.zeros((TP,TP,3),'f4')+V(.5,.5,1);i0=0;PT={}
for nom,v,t,N_,kk_,s,ao,h in PA:
    k=(F>=i0)&(F<i0+len(t));fi=F[k]-i0;w=BA[k][:,:,None];p=(v[t][fi]*w).sum(1);o=(ao[t][fi]*w[...,0]).sum(1);nn=nor((N_[fi]*w).sum(1));c,ro,ha=PC.peindre(nom[5 if s>0 else 4:],kk_,p,90 if s>0 else 190);ip[k]=c*(.45+.55*ss(.2,.9,o))[:,None];rp[k]=ro
    e=.004;H=np.stack([ha(p+q*e)-ha(p-q*e) for q in np.eye(3)],1)/(2*e)*.0030;n2=nor(nn-(H-(H*nn).sum(1)[:,None]*nn));m_=V(s,1,1);P3=(v*m_)[t];U3=up[i0:i0+len(t)];n2,nn=n2*m_,nn*m_
    if s<0:t=t[:,::-1];N_=N_[:,::-1];U3=U3[:,::-1];P3=P3[:,::-1]
    e1,e2=P3[:,1]-P3[:,0],P3[:,2]-P3[:,0];u1,u2=U3[:,1]-U3[:,0],U3[:,2]-U3[:,0];D=u1[:,0]*u2[:,1]-u2[:,0]*u1[:,1];D=np.where(abs(D)<1e-12,1e-12,D);Tg=(e1*u2[:,1:2]-e2*u1[:,1:2])/D[:,None];Bt=(e2*u1[:,0:1]-e1*u2[:,0:1])/D[:,None];T_=Tg[fi];T_=nor(T_-(T_*nn).sum(1)[:,None]*nn);B_=np.cross(nn,T_);B_*=np.sign((B_*Bt[fi]).sum(1))[:,None];np_[k]=np.stack([(n2*T_).sum(1),(n2*B_).sum(1),(n2*nn).sum(1)],1)*.5+.5
    PT.setdefault(nom,[]).append((v*m_+h,t,N_*m_,U3));i0+=len(t)
def bande(a,x0,x1,y0,y1):a[:,int(x0*TP):int(x1*TP)]=y0[np.arange(TP)[:,None]*MW//TP,np.linspace(*y1,int(x1*TP)-int(x0*TP)).astype(int)] # recopie une bande de l'image de la crinière
bande(ip,.81,.93,mane,(0,240));bande(np_,.81,.93,mr,(0,240));X_=np.arange(int(.94*TP),TP);ip[:,X_]=(C(.115,.108,.088)*(1+.18*np.sin(X_*1.7)[None]*np.sin(np.arange(TP)*1.7)[:,None]+.25*rg.normal(0,1,(TP,len(X_)))*.5)[...,None])*(.55+.45*np.arange(TP)/TP)[:,None,None];np_[:,X_]=V(.5,.5,1)
def touffes(nom,nb,poids,ecart,dirf,l,w,toile=False,enf=.03):
    v,t,N_,_=joindre([q[:4] for q in PT[nom][:1]]);h=AV['Left' if nom[0]=='L' else 'Right'][3];c=v[t].mean(1)-h
    for p,n,i in semer(v,t,N_,nb,poids(c)+1e-9,ecart):
        a,b_,g_,u=meche(p-n*enf,n,dirf(p-h,n)+n*.16+rg.normal(0,.10,3),rg.uniform(*l),rg.uniform(*w),toile,.12);u=np.array(u,float);u[...,0]=(.945+(u[...,0]-.78)/.20*.05) if toile else .815+u[...,0]/.72*.11;PT[nom].append((a,b_,g_,u))
for c in('Left','Right'):
    touffes(c+'UpperLeg',46,lambda q:ss(-.02,-.10,q[:,1]-PC.ourlet(q))*ss(-1.20,-1.0,q[:,1]),.095,lambda p,n:V(0,-1,0),(.22,.40),(.10,.17))
    touffes(c+'UpperLeg',14,lambda q:ss(.10,.05,q[:,1]-PC.ourlet(q))*ss(.0,.03,q[:,1]-PC.ourlet(q)),.13,lambda p,n:V(0,-1,0),(.20,.75),(.07,.17),True,.0)
    touffes(c+'LowerLeg',22,lambda q:ss(-.0,.18,(q-PC.GENOU)@V(0,.7,.7)+.05)*ss(-1.95,-1.7,q[:,1]),.09,lambda p,n:V(0,-.8,.35),(.20,.34),(.08,.14))
    touffes(c+'Foot',12,lambda q:(q[:,1]>-2.35)*(q[:,2]>.50),.055,lambda p,n:V(0,-1,.12),(.16,.30),(.06,.10))
    touffes(c+'Foot',26,lambda q:ss(-3.12,-3.22,q[:,1])*ss(-3.52,-3.42,q[:,1]),.055,lambda p,n:V(0,-1,-.12),(.16,.27),(.07,.12))
for nom,L_ in PT.items():R.append([nom,*joindre(L_),'pattes']);print(nom,sum(len(q[1]) for q in L_))
# --- la chemise en lambeaux, sur l'image du corps : des accrocs sombres
def pyr(h,w,g):
    q=np.random.default_rng(g);a=np.zeros((h,w));from scipy.ndimage import zoom
    for n,k in((14,1),(34,.55),(90,.3)):a+=k*zoom(q.random((n,n)),(h/n,w/n),order=1)[:h,:w]
    return (a-a.min())/(a.max()-a.min())
hh,ww=im.shape[:2];etoffe=(im[...,0]>1.7*im[...,1])&(im[...,0]>.05);from scipy.ndimage import gaussian_filter as GF
etoffe=GF(etoffe.astype('f4'),5)>.45;b_=pyr(hh,ww,5);tr=ss(.62,.645,b_)*etoffe;bord=(ss(.585,.62,b_)*(1-ss(.62,.645,b_)))*etoffe;fur=C(.085,.062,.05)*(1+.5*pyr(hh,ww,9)[...,None]);cor=im*(1-tr[...,None])+fur*tr[...,None];cor=cor*(1-.35*bord[...,None])+C(.42,.36,.30)*.10*bord[...,None]
# --- écrire
for y in(1,-1):
    c='D' if y==1 else 'G';e=poser((K.O-K.NO*.02)*V(y,1,1));h=.022;q=np.array([(a,b_,d) for a in(-h,h) for b_ in(-h,h) for d in(-h,h)]);t=np.array([(0,1,3),(0,3,2),(4,6,7),(4,7,5),(0,4,5),(0,5,1),(2,3,7),(2,7,6),(0,2,6),(0,6,4),(1,5,7),(1,7,3)]);gn=nor(np.cross(q[t[:,1]]-q[t[:,0]],q[t[:,2]]-q[t[:,0]]));t=np.where(((gn*q[t].mean(1)).sum(1)>0)[:,None],t,t[:,::-1]);gn=nor(q[t].mean(1));R.append(['RepOeil'+c,q+e,t,np.repeat(gn[:,None],3,1),np.zeros((12,3,2))+.5,'corps'])
relc=image('cerf_corps_r');bpy.ops.wm.read_factory_settings(use_empty=True)
def tx(nom,a,lin=False):
    h,w=a.shape[:2];i=bpy.data.images.new(nom,w,h);i.colorspace_settings.name='Non-Color' if lin else 'sRGB';i.pixels.foreach_set(np.concatenate([np.clip(a,0,1),np.ones((h,w,1))],2).astype('f4').ravel());i.pack();return i
def matiere(nom,c,r,ro=None):
    m=bpy.data.materials.new(nom);m.use_nodes=True;t=m.node_tree;b=t.nodes['Principled BSDF'];b.inputs['Roughness'].default_value=.85
    def im_(i):n=t.nodes.new('ShaderNodeTexImage');n.image=i;return n.outputs[0]
    t.links.new(im_(c),b.inputs['Base Color']);n=t.nodes.new('ShaderNodeNormalMap');t.links.new(im_(r),n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal'])
    if ro is not None:s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(im_(ro),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness'])
    return m
M=dict(corps=matiere('Peau',tx('cerf_corps',cor),tx('cerf_corps_r',relc,1)),tete=matiere('Visage',tx('cerf_tete',img),tx('cerf_tete_r',rel,1),tx('cerf_tete_m',np.stack([0*ru,ru,0*ru],-1),1)),cou=matiere('Cou',tx('cerf_cou',mane),tx('cerf_cou_r',mr,1)),pattes=matiere('Pattes',tx('cerf_pattes',ip),tx('cerf_pattes_r',np_,1),tx('cerf_pattes_m',np.stack([0*rp,rp,0*rp],-1),1)))
J=json.load(open(JS));J['pieces']=[]
for nom,v,t,n,u,m in R:
    e=bpy.data.meshes.new(nom);e.from_pydata(ble(v).tolist(),[],np.asarray(t).tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(u,'f4').ravel());e.polygons.foreach_set('use_smooth',[True]*len(t));e.normals_split_custom_set(ble(n.reshape(-1,3)).tolist());e.materials.append(M[m]);o=bpy.data.objects.new(nom,e);bpy.context.scene.collection.objects.link(o)
    a,b=v[np.unique(t)].min(0),v[np.unique(t)].max(0);J['pieces'].append(dict(n=nom,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=len(t)))
J['pieces'].sort(key=lambda r:r['n']);oe={r['n'][-1]:r['c'] for r in J['pieces'] if r['n'].startswith('RepOeil')};J['yeux']=[oe['D'],oe['G']];json.dump(J,open(OUT+'/cerf.json','w'))
bpy.ops.export_scene.gltf(filepath=OUT+'/cerf.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False);print('retournés',endroit.retourner(OUT+'/cerf.glb'),'triangles',sum(r['tri'] for r in J['pieces']),{r['n']:r['tri'] for r in J['pieces'] if r['tri']>4000})
T=lambda p:'V(%s)'%', '.join('%g'%round(float(x),3) for x in p)
def art(c):a=AV[c];return [EP[c],bras(c,a[1]),bras(c,a[2]),*a[3:]]
print('STATURE Waist = %s, Neck = %s, Left = { %s }, Right = { %s },'%(T(AV['Waist'][0]),T(NU),', '.join(map(T,art('Left'))),', '.join(map(T,art('Right')))));print('STATURE yeux = { %s }, rayon = 0.038, couleur = rgb(255, 26, 10), machoire = %s, oreille = %s },'%(', '.join(map(T,J['yeux'])),T(poser(K.GOND*V(0,1,1))),T(poser(OR))))
