# relief fin des corps (par morceaux) et têtes redressées
import sys,numpy as np
from concurrent.futures import ThreadPoolExecutor
exec(open('decoupe.py').read().split("c=Image.open")[0].replace("bi=ort.InferenceSession('biref.onnx',so);","").replace("so.intra_op_num_threads=4","so.intra_op_num_threads=2"))
from scipy.ndimage import gaussian_filter as G
def fin(n):
    im=Image.open(n+'.png');w,h=im.size;A=np.zeros((h,w));P=np.zeros((h,w));m=np.asarray(Image.open(n+'_m.png'))/255.
    H=int(w*1.05);ys=np.linspace(0,h-H,3).astype(int)
    for y in ys:
        z=np.asarray(profondeur(im.crop((0,y,w,y+H)),728)).astype(float)/65535;q=m[y:y+H]>.6
        b=lambda v,s:G(v*q,s)/(G(q*1.,s)+1e-3)
        d=(z-b(z,26))*q;d/=(d[q].std()+1e-6)
        k=np.minimum(np.arange(H)+1,H-np.arange(H))[:,None]/H
        A[y:y+H]+=d*k;P[y:y+H]+=k
    np.save(n+'_d.npy',(A/np.maximum(P,1e-6)).astype('f4'))
with ThreadPoolExecutor(2) as p:list(p.map(fin,['cre_dos','cre_face','che_dos','che_face','cer_dos','cer_face']))
