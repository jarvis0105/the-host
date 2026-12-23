import numpy as np
from PIL import Image,ImageDraw
T={'t_cerf':-13,'t_che':-10,'t_cre':-14.6}
L=[]
for n,a in T.items():
    for s in ('','_m','_z'):
        i=Image.open(n+s+'.png')
        if s=='_z': i=Image.fromarray(np.asarray(i).astype('f4'))
        i.rotate(a,Image.BICUBIC,expand=True).save(n+'_r'+s+('.png' if s!='_z' else '.tif'))
    i=Image.open(n+'_r.png');m=Image.open(n+'_r_m.png');bg=Image.new('RGB',i.size,(70,90,110));bg.paste(Image.eval(i,lambda v:min(255,int(v*1.5))),(0,0),m)
    k=.62;j=bg.resize((int(i.width*k),int(i.height*k)));d=ImageDraw.Draw(j)
    for x in range(0,i.width,50):d.line([(x*k,0),(x*k,j.height)],fill=(255,255,0) if x%100==0 else (110,110,60));d.text((x*k+1,1),str(x) if x%100==0 else '',fill=(255,255,255))
    for y in range(0,i.height,50):d.line([(0,y*k),(j.width,y*k)],fill=(255,255,0) if y%100==0 else (110,110,60));d.text((1,y*k+1),str(y) if y%100==0 else '',fill=(255,255,255))
    L.append(j)
R=Image.new('RGB',(max(j.width for j in L)*2,L[0].height+L[2].height));R.paste(L[0],(0,0));R.paste(L[1],(L[0].width,0));R.paste(L[2],(0,L[0].height));R.save('grille_t.jpg');print(R.size)
