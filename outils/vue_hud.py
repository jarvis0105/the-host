# python3 vue_hud.py nef sejour : après « fins.sh » sur fps_<plan>, ajoute à ecrans/fin_fps_<plan>.png la correction de couleur du lieu et la vignette (ecrans/bord_<plan>.png). Le HUD ensuite : FOND=file://… node ecrans.mjs raton.
from PIL import Image
import numpy as np,sys,re
c=open('../Config.luau').read();q=[(0,.66),(.05,.86),(.12,.96),(.18,1),(.82,1),(.88,.96),(.95,.86),(1,.66)];X,Y=zip(*q)
for n in sys.argv[1:]:
    m=re.search(r'\t%s = \{ ambiante.*?contraste = ([\d.-]+), saturation = ([\d.-]+), teinte = Color3.fromRGB\((\d+), (\d+), (\d+)'%n,c);k,s=float(m[1]),float(m[2]);t=np.array([int(m[i])/255 for i in(3,4,5)])
    a=np.asarray(Image.open('ecrans/fin_fps_%s.png'%n).convert('RGB').resize((1280,720)),float)/255
    g=a@[.299,.587,.114];a=g[...,None]+(a-g[...,None])*(1+s);a=np.clip(((a-.5)*(1+k)+.5)*t,0,1)
    h,w,_=a.shape;v=np.interp(np.linspace(0,1,w),X,Y)[None,:]*np.interp(np.linspace(0,1,h),X,Y)[:,None]
    Image.fromarray((a*v[...,None]*255).astype('uint8')).save('ecrans/bord_%s.png'%n)
