import sys,importlib,pickle,json,time;t0=time.time()
n=sys.argv[1];M=importlib.import_module(n);C=M.C;T,N=C.atlas()
from PIL import Image;import numpy as np
Image.fromarray((np.clip(T,0,1)*255).astype('uint8')).save(n+'_tex.png');Image.fromarray((N*255).astype('uint8')).save(n+'_nor.png')
if hasattr(M,'metal'):Image.fromarray((np.clip(M.metal(T),0,1)*255).astype('uint8')).save(n+'_mr.png')
yeux=[y for p in C.P for y in p.get('yeux',[])]
pickle.dump(dict(P=[dict(os=p['os'],nom=p['nom'],V=p['V'],F=p['F'],uv=p['uv'],cible=p.get('cible')) for p in C.P],yeux=yeux,joints=M.JOINTS,coul=getattr(M,'COUL',(1,1,1)),ray=getattr(M,'RAY',.03)),open(n+'.pkl','wb'));print(n,len(C.P),'pièces',sum(len(p['F']) for p in C.P),'triangles bruts %.0fs'%(time.time()-t0))
