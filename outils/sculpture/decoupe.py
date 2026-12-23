import numpy as np, onnxruntime as ort
from PIL import Image
so=ort.SessionOptions();so.intra_op_num_threads=4
bi=ort.InferenceSession('biref.onnx',so);da=ort.InferenceSession('dav2s.onnx',so)
M=np.array([.485,.456,.406],np.float32);E=np.array([.229,.224,.225],np.float32)
def prep(im,s):
    a=np.asarray(im.resize((s[0],s[1]),Image.BICUBIC),np.float32)/255
    return ((a-M)/E).transpose(2,0,1)[None]
def masque(im):
    y=bi.run(None,{bi.get_inputs()[0].name:prep(im,(1024,1024))})[-1][0,0]
    if y.min()<0 or y.max()>1:y=1/(1+np.exp(-y))
    return Image.fromarray((y*255).astype('uint8')).resize(im.size,Image.BICUBIC)
def profondeur(im,L=770):
    w,h=im.size;k=L/max(w,h);s=(max(14,round(w*k/14)*14),max(14,round(h*k/14)*14))
    y=da.run(None,{da.get_inputs()[0].name:prep(im,s)})[0][0]
    y=(y-y.min())/(y.max()-y.min())
    return Image.fromarray((y*65535).astype('uint16')).resize(im.size,Image.BICUBIC)
c=Image.open('corps.webp').convert('RGB');t=Image.open('tetes.webp').convert('RGB')
boites={'cre_dos':(25,65,262,645),'cre_face':(250,65,492,650),'che_dos':(482,30,752,640),'che_face':(740,30,1022,652),'cer_dos':(975,10,1250,625),'cer_face':(1196,10,1500,650)}
for n,b in boites.items():
    im=c.crop(b);im=im.resize((im.width*2,im.height*2),Image.LANCZOS);im.save(n+'.png');masque(im).save(n+'_m.png');profondeur(im).save(n+'_z.png')
for n,b in {'t_cerf':(0,0,645,382),'t_gueule':(649,0,1293,382),'t_che':(0,387,645,768),'t_cre':(649,387,1293,768)}.items():
    im=t.crop(b);im=im.resize((im.width*2,im.height*2),Image.LANCZOS);im.save(n+'.png');masque(im).save(n+'_m.png');profondeur(im).save(n+'_z.png')
