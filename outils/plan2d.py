# plan2d.py sortie.png lieu… : le rez-de-chaussée et l'étage vus de dessus, sans plafond (après `node lieux.mjs <lieu>`). Pour juger d'un coup d'œil si une pièce est encombrée.
import json,sys
from PIL import Image,ImageDraw
E=8;L=sys.argv[2:];im=Image.new('RGB',(112*E*len(L),146*E*2),(12,12,14))
for i,n in enumerate(L):
    l=json.load(open('lieu_%s.json'%n))
    for j,(bas,haut) in enumerate(((.4,11),(13.2,24))):
        d=ImageDraw.Draw(im);q=[]
        for x in l:
            p,s,r=x['p'],x['s'],x['r'];hy=(abs(r[3])*s[0]+abs(r[4])*s[1]+abs(r[5])*s[2])/2
            if (x.get('tr') or 0)>.9 or p[1]+hy<bas or p[1]+hy>haut or p[1]>haut-1 or abs(p[0])>54.5 or p[2]>58 or p[2]<-86 or s[0]*s[1]*s[2]>4e4 or 'Niveau'==x['n'] and j==1 or x['n'] in('PlafondEtage','Rempart'):continue
            q.append((p[1]+hy,x))
        for h,x in sorted(q,key=lambda a:a[0]):
            p,s,r=x['p'],x['s'],x['r'];axes=[(r[0]*s[0],r[6]*s[0]),(r[1]*s[1],r[7]*s[1]),(r[2]*s[2],r[8]*s[2])];axes=sorted(axes,key=lambda a:-(a[0]**2+a[1]**2))[:2]
            o=lambda a,b:((p[0]+a*axes[0][0]+b*axes[1][0]+56+i*112)*E,(p[2]+a*axes[0][1]+b*axes[1][1]+87+j*146)*E)
            k=.55+.45*min(max((h-bas)/6,0),1);c=tuple(int(min(1,v*k*1.35+.03)*255) for v in x['c']);mur=x['n'] in('Mur','PapierPeint','Cloison','Cadre')
            d.polygon([o(-.5,-.5),o(.5,-.5),o(.5,.5),o(-.5,.5)],fill=(235,235,240) if mur else c,outline=None if s[0]*s[2]<1 else tuple(v//2 for v in c))
im.save(sys.argv[1])
