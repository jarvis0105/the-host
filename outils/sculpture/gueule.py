# la gueule ouverte de la planche, en relief : la dernière image du jumpscare
from sculpt import *
import types
v=Vue.__new__(Vue);n='t_gueule';v.cx,v.ysol,v.k,v.sens=644,382,322.,-1
v.m=np.asarray(Image.open(n+'_m.png')).astype('f4')/255;v.z=np.asarray(Image.open(n+'_z.png')).astype('f4')/65535;v.d=v.z*0;v.brut=np.asarray(Image.open(n+'_4.png').convert('RGB')).astype('f4')/255;v.pleine()
v.Y=lambda y:(382-np.asarray(y))/v.k
C=Corps(300,2048);N,M=84,134;H,W=v.m.shape;yy,xx=np.meshgrid(np.linspace(2,H-3,N+1),np.linspace(2,W-3,M+1),indexing='ij');Z=G(v.z,1.6);z=v.lit(Z,xx,yy);from scipy.ndimage import binary_fill_holes as plein,binary_closing as ferme;MP=G(plein(ferme(v.m>.45,iterations=14)).astype('f4'),1.);q=v.lit(MP,xx,yy)>.5
V=np.stack([v.X(xx),v.Y(yy),-.42*z],-1).reshape(-1,3);F=quads(N,M);F=F[q.reshape(-1)[F].all(1)];
import scipy.sparse as sp,scipy.sparse.csgraph as cg # et pas de miettes
E=np.r_[F[:,[0,1]],F[:,[1,2]]];_,r=cg.connected_components(sp.coo_matrix((np.ones(len(E)),(E[:,0],E[:,1])),(len(V),)*2),False);c=np.bincount(r[F[:,0]],minlength=r.max()+1);F=F[c[r[F[:,0]]]>120]
g=np.unique(F);i=np.full(len(V),-1);i[g]=np.arange(len(g))
th,tw=1100,1850;Y,X=np.meshgrid(np.linspace(2,H-3,th),np.linspace(2,W-3,tw),indexing='ij');t=eclaire(v.coul(X,Y),.62,1.12);gy,gx=np.gradient(Z);pente=G(np.hypot(gx,gy)*v.k*.42,1.5);t=t*np.clip(1.25-v.lit(pente,X,Y)*.55,.03,1)[...,None]*np.clip(G(v.m,2.)[np.clip(Y.astype(int),0,H-1),np.clip(X.astype(int),0,W-1)]*1.6-.5,.02,1)[...,None];UV=np.stack([(xx-2)/(W-5),(yy-2)/(H-5)],-1).reshape(-1,2)
C.ajoute('Gueule',V[g],i[F][:,::-1],UV[g],t,normale(v.lit(v.h,X,Y,2)*1.0));JOINTS={}
