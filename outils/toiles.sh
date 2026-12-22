# Aperçu des tableaux (après « node toiles.mjs ») : ecrans/toiles.png
r(){ bash rendre.sh ecrans/t_$1.png ecrans/T_$1.json $2 $3 $4; }
(r foret 0,2.6,7 0,3,-10 25 & r manoir 0,1.2,9 0,2,-10 31 & wait); (r nature 0.3,2.4,7.4 0,0.5,-1 25 & r barque 0,2.6,8.4 0,1.6,-5 25 & wait); (r cene 0,1.7,13 0,0.9,-2 29 & r maitre 0,0.4,9.4 0,1.2,-3 26 & wait)
python - <<'P'
from PIL import Image
R={'foret':4.6/3.4,'manoir':4.6/3.4,'maitre':3.6/5,'nature':4.2/3.2,'barque':4.6/3.4,'cene':6.2/3.2}
s=Image.new('RGB',(2400,1080)); x=y=0
for n,q in R.items():
    i=Image.open(f'ecrans/t_{n}.png').convert('RGB').resize((960,540)); l=int(540*q)
    if l<960: i=i.crop(((960-l)//2,0,(960+l)//2,540))
    if x+i.width>2400: x=0;y+=540
    s.paste(i,(x,y)); x+=i.width+4
s.save('ecrans/toiles.png')
P
