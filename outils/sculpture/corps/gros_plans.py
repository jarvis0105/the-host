# les deux gros plans de la planche, agrandis quatre fois
from PIL import Image
s=open('../agrandir.py').read().split("c=Image.open")[0];exec(s)
p=Image.open('../../../maquettes/reference-v29.webp')
x4(p.crop((345,484,556,876))).save('gp_creature.png');x4(p.crop((1444,486,1671,888))).save('gp_cerf.png')
