from concurrent.futures import ThreadPoolExecutor
import numpy as np,onnxruntime as ort,time
from PIL import Image
so=ort.SessionOptions();so.intra_op_num_threads=1
e=ort.InferenceSession('esr.onnx',so);I=e.get_inputs()[0];print(I.name,I.shape,I.type)
def x4(im):
    a=np.asarray(im,np.float32)/255;H,W,_=a.shape;O=np.zeros((H*4,W*4,3),'f4');T,B=192,12
    T,B=104,12;a=np.pad(a,((B,T+B),(B,T+B),(0,0)),'reflect');J=[(y,x) for y in range(0,H,T) for x in range(0,W,T)]
    def un(j):
        y,x=j;return j,e.run(None,{I.name:a[y:y+128,x:x+128].transpose(2,0,1)[None]})[0][0].transpose(1,2,0)
    with ThreadPoolExecutor(4) as p:
        for (y,x),r in p.map(un,J):
            Y,X=min(H,y+T),min(W,x+T);O[y*4:Y*4,x*4:X*4]=r[B*4:(B+Y-y)*4,B*4:(B+X-x)*4]
    return Image.fromarray((np.clip(O,0,1)*255).astype('uint8'))
c=Image.open('corps.webp').convert('RGB');t=Image.open('tetes.webp').convert('RGB')
t0=time.time()
C=x4(c);C.save('corps_x4.png');print(time.time()-t0)
E=x4(t);E.save('tetes_x4.png');print(time.time()-t0)
