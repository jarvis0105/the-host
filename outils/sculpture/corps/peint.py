# peint.py nom cote : relève chaque point de la texture sur la vraie surface, puis le peint (nom_tex, nom_nor, nom_mr) ; les skins repeignent le même relevé
import sys,importlib,pickle,time,os
import numpy as np
from multiprocessing import Pool
from PIL import Image
from scipy.ndimage import distance_transform_edt
import forge
n=sys.argv[1];C=int(sys.argv[2]) if len(sys.argv)>2 else 1024;SK=sys.argv[3:] ;M=importlib.import_module(n);M.PIECES=[p for p in M.PIECES if p.nom in os.environ.get('SEUL',p.nom).split(',')]
def releve(i):
    d=pickle.load(open(n+'_m.pkl','rb'))[i];p=M.PIECES[i];V,N,L,T,uv=d['V'],d['N'],d['L'],d['T'],d['uv']*C;idx=[];Pp=[];Np=[];Tp=[]
    a=uv[T];lo=np.floor(a.min(1)-1).astype(int).clip(0,C-1);hi=np.ceil(a.max(1)+1).astype(int).clip(0,C-1)
    for t in range(len(T)):
        x,y=np.meshgrid(np.arange(lo[t,0],hi[t,0]+1),np.arange(lo[t,1],hi[t,1]+1));x=x.ravel();y=y.ravel();A,B,D=a[t];den=(B[0]-A[0])*(D[1]-A[1])-(D[0]-A[0])*(B[1]-A[1])
        if abs(den)<1e-9:continue
        px,py=x+.5-A[0],y+.5-A[1];b=(px*(D[1]-A[1])-(D[0]-A[0])*py)/den;c=((B[0]-A[0])*py-px*(B[1]-A[1]))/den;e=.9/max(1,abs(den)**.5)+.02;q=(b>-e)&(c>-e)&(b+c<1+e)
        if not q.any():continue
        b,c=b[q,None],c[q,None];v=L[T[t]];e1,e2=V[v[1]]-V[v[0]],V[v[2]]-V[v[0]];tg=(e1*(D[1]-A[1])-e2*(B[1]-A[1]))/den
        idx.append((C-1-y[q])*C+x[q]);Pp.append(V[v[0]]+b*e1+c*e2);Np.append(N[v[0]]*(1-b-c)+N[v[1]]*b+N[v[2]]*c);Tp.append(np.repeat(tg[None],q.sum(),0)*np.sign(1.));
        Tp[-1]=np.concatenate([Tp[-1],np.full((q.sum(),1),np.sign(den))],1)
    I=np.concatenate(idx);P=np.concatenate(Pp).astype('f4');Nn=np.concatenate(Np).astype('f4');Tg=np.concatenate(Tp).astype('f4');I,k=np.unique(I,return_index=True);P,Nn,Tg=P[k],Nn[k],Tg[k];Nn/=np.linalg.norm(Nn,axis=1)[:,None]+1e-9
    Q=P;G=Nn;m=None;cour=np.zeros(len(P),'f4');occ=np.ones(len(P),'f4')
    def par(f,X):return np.concatenate([f(X[j:j+150000]) for j in range(0,len(X),150000)]) if len(X) else f(X)
    if isinstance(p,forge.Piece):
        f=lambda X:par(lambda Y:p.d(Y)[0],X)
        for _ in range(2):Q=Q-Nn*np.clip(f(Q),-.05,.05)[:,None]
        h=.0045;E=np.array([[1,-1,-1],[-1,-1,1],[-1,1,-1],[1,1,1]],'f4');S=[f(Q+e*h) for e in E];G=sum(s[:,None]*e for s,e in zip(S,E));G/=np.linalg.norm(G,axis=1)[:,None]+1e-9
        g=G@np.zeros(3);bad=(G*Nn).sum(1)<.15;G[bad]=Nn[bad]
        H=.022;cour=(sum(f(Q+e*H*.577) for e in E)/4)/H
        o=0
        for hh,w in((.05,1.),(.12,.8),(.28,.5)):o=o+w*np.clip((hh-f(Q+G*hh))/hh,0,1)
        occ=np.clip(1-o/1.7,0,1)
    elif p.rel is not None:
        h=.006;b=p.rel;g=np.stack([(b(Q+np.eye(3,dtype='f4')[j]*h)-b(Q-np.eye(3,dtype='f4')[j]*h))/(2*h) for j in range(3)],1);g-=Nn*(g*Nn).sum(1)[:,None];G=Nn-g;G/=np.linalg.norm(G,axis=1)[:,None]
    m=par(lambda Y:p.d(Y)[1],Q);inv={v:k for k,v in forge.MATS.items()};mi=np.zeros(len(P),'f4');gm=np.zeros((len(P),3),'f4');e_=.0035
    for u in np.unique(m):
        q=np.where(m==u)[0];X=Q[q];F=lambda Y:par(lambda Z:forge.micro(inv[u],Z,p.nom),Y).astype('f4');mi[q]=F(X)
        for j in range(3):D=np.zeros(3,'f4');D[j]=e_;gm[q,j]=(F(X+D)-F(X-D))/(2*e_)
    gm-=G*(gm*G).sum(1)[:,None];l=np.linalg.norm(gm,axis=1);gm*=(np.minimum(l,1.1)/(l+1e-9))[:,None];G=G-gm;G/=np.linalg.norm(G,axis=1)[:,None]+1e-9
    T_=Tg[:,:3];s_=Tg[:,3];T_=T_-Nn*(T_*Nn).sum(1)[:,None];T_/=np.linalg.norm(T_,axis=1)[:,None]+1e-9;B_=np.cross(Nn,T_)*s_[:,None]
    nt=np.stack([(G*T_).sum(1),(G*B_).sum(1),(G*Nn).sum(1)],1);return dict(I=I,P=Q,N=G,m=m,cour=cour,occ=occ,nt=nt,mi=mi,nom=p.nom,mats=dict(forge.MATS))
def pose(img,I,v):img.reshape(C*C,-1)[I]=v
if __name__=='__main__':
    t0=time.time();K=len(M.PIECES);fich=n+'_r%d.pkl'%C
    if (SK or os.environ.get('VITE')) and os.path.exists(fich):R=pickle.load(open(fich,'rb'))
    else:
        with Pool(4) as p:R=p.map(releve,range(K),chunksize=1)
        pickle.dump(R,open(fich,'wb'))
    vu=np.zeros((C,C),bool)
    for r in R:vu.reshape(-1)[r['I']]=True
    i=distance_transform_edt(~vu,return_distances=False,return_indices=True)
    for sk in SK or ['']:
        T=np.zeros((C,C,3),'f4');Nn=np.zeros((C,C,3),'f4');MR=np.zeros((C,C,2),'f4')
        for r in R:
            inv={v:k for k,v in r['mats'].items()};c=np.zeros((len(r['I']),3),'f4');mr=np.zeros((len(r['I']),2),'f4');mr[:,0]=.8
            for m in np.unique(r['m']):
                q=r['m']==m;a,b,d=M.peindre(inv[m],r['P'][q],r['N'][q],r['cour'][q],r['occ'][q],r['nom'],sk);h_=r['mi'][q];h_=np.clip((h_-h_.mean())/(h_.std()+1e-6),-2.2,2.2);c[q]=a*(1+getattr(M,'MOUCHETIS',.085)*h_)[:,None];mr[q,0]=np.clip(b-.05*h_,.18,1);mr[q,1]=d
            pose(T,r['I'],c);pose(Nn,r['I'],r['nt']*.5+.5);pose(MR,r['I'],mr)
        o=n if not sk else sk;s=lambda a,f:Image.fromarray((np.clip(a[i[0],i[1]],0,1)*255).astype('uint8')).save(f)
        s(T,o+'_tex.png')
        if not sk:s(Nn,o+'_nor.png');s(np.dstack([np.ones((C,C)),MR]),o+'_mr.png')
    print(n,SK,'occupation %.2f'%vu.mean(),'%.0fs'%(time.time()-t0))
