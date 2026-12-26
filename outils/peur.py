# peur.py nom… : les instants d'un jumpscare (après IMAGES=1 node test_scenettes.mjs), avec l'image du jeu : teinte, contraste, flou, grain. Écrit ecrans/<nom>.png
import sys,json,subprocess,os
from PIL import Image,ImageFilter,ImageEnhance
import numpy as np
for n in sys.argv[1:]:
    o=f'ecrans/{n}.png';subprocess.run([sys.executable,'affiche.py',n+'.json',o,'1',os.environ.get('SPP','10')],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    q=json.load(open(n+'.json'))['image'];im=Image.open(o).convert('RGB')
    for k in (1,2): # les échos de la tête, un peu plus grands, transparents
        if q.get('echo'):
            z=1+q['echo']*k;w,h=im.size;g=im.resize((int(w*z),int(h*z)));x,y=(g.width-w)//2,(g.height-h)//2;im=Image.blend(im,g.crop((x,y,x+w,y+h)),.36-.14*(k-1))
    im=im.filter(ImageFilter.GaussianBlur(q['flou']*.42));im=ImageEnhance.Color(im).enhance(1+q['sat']);im=ImageEnhance.Contrast(im).enhance(1+q['contraste'])
    a=np.asarray(im).astype(float)*np.array(q['teinte'])+np.random.default_rng(3).normal(0,4,(im.height,im.width,1));Image.fromarray(a.clip(0,255).astype('uint8')).save(o)
