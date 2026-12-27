# bash outils/visages.sh : les huit expressions du voleur, en vignettes des menus (modeles/menus/tete_*.png). D'abord, une fois : SEULS=mousse python3 outils/sculpture/survivant.py
cd "$(dirname "$0")"; T=$(mktemp -d)
for v in ${1:-Calme Clin Surprise Effroi Souffle Content Douleur}; do echo $v; done | xargs -P2 -I{} sh -c "SEUL=1 GROS=1.62 TOUR=-16 SKINS=\${TENUE:-mousse} VISAGE={} APERCU=$T/{}.png python3 -c \"
import sys,runpy;sys.path.insert(0,'sculpture');sys.argv=['x'];import os
m=runpy.run_path('sculpture/survivant.py',run_name='apercu');m['apercu'](os.environ['APERCU'],0)\" >/dev/null 2>&1"
python3 - $T <<'P'
import sys,glob,os
from PIL import Image,ImageDraw,ImageChops
for f in glob.glob(sys.argv[1]+'/*.png'):
    i=Image.open(f).convert('RGBA');i=i.crop(i.getchannel('A').getbbox());w,h=i.size;a=i.getchannel('A');g=Image.new('L',i.size,255);d=ImageDraw.Draw(g)
    for y in range(int(h*.82),h):d.line([(0,y),(w,y)],int(255*(h-y)/(h*.18)))
    i.putalpha(ImageChops.multiply(a,g));i.thumbnail((620,620));n=os.path.basename(f)[:-4].lower().replace('calme','survivant');i.save('../modeles/menus/tete_'+n+'.png',optimize=True);print(n,i.size)
P
