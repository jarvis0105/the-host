# python3 tour_raton.py sortie.jpg : la planche de tour_raton.mjs. L'envers des faces est caché, comme dans Roblox (ROSE=1 : en rose).
import json,sys,subprocess,os
from PIL import Image
D=os.path.dirname(os.path.abspath(__file__));os.chdir(D);P=json.load(open('ecrans/tour_raton.json'));n=round((-min(p['p'][1] for p in P)-2.5)/6.6)+1;cy=-(n-1)*3.3+.75;H=n*6.6+1.2;W=25
c=dict(fichiers=['ecrans/tour_raton.json'],oeil=[0,cy+3,-90],vise=[0,cy,0],focale=36*90/max(H,W),taille=[int(os.environ.get('LARGE','1500')),int(int(os.environ.get('LARGE','1500'))*H/W)],ambiante=.22,lampes=[[[6,cy+16,-26],11000,[1,.9,.76],3],[[-16,cy+4,-20],5200,[.75,.84,1],4]],ciel=[[.045,.05,.065],[.03,.034,.045]],expo=.6)
json.dump(c,open('ecrans/tour_scene.json','w'));e=dict(os.environ)
if 'ROSE' not in e:e['ENVERS']='1'
subprocess.run([sys.executable,'affiche.py','ecrans/tour_scene.json','ecrans/tour_raton.png','1',os.environ.get('N','10')],env=e,capture_output=True);Image.open('ecrans/tour_raton.png').convert('RGB').save(sys.argv[1],quality=88)
