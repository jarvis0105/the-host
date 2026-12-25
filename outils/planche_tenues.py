# python3 planche_tenues.py sortie.jpg [angle] articles… : des ratons habillés, en rang sous une vraie lumière (après « SCULPTURES=1 node costumes.mjs raton3 »).
import json,sys,subprocess,os,math
out=sys.argv[1];N=sys.argv[2:];TOUR=24
if N[0].lstrip('-').isdigit():TOUR=float(N.pop(0))
D=os.path.dirname(os.path.abspath(__file__));L=[];col=int(os.environ.get('COL','6'));tete=os.environ.get('TETE');dx,dy=(3.7,4.0) if tete else (4.3,6.0)
a=math.radians(TOUR);c,s=math.cos(a),math.sin(a);R=[[c,0,s],[0,1,0],[-s,0,c]]
for k,n in enumerate(N):
    for q in json.load(open(D+f'/ecrans/S_c_{n}.json')):
        if q['n']=='body_geom':continue
        p=[sum(R[i][j]*q['p'][j] for j in range(3)) for i in range(3)]
        if tete and p[1]<.7:continue
        q['p']=[p[0]-(k%col)*dx,p[1]-(k//col)*dy,p[2]];r=q['r'];q['r']=[sum(R[i][m]*r[m*3+j] for m in range(3)) for i in range(3) for j in range(3)];L.append(q)
f='ecrans/S_planche_%s.json'%os.path.basename(out).split('.')[0];json.dump(L,open(D+'/'+f,'w'));l=(len(N)+col-1)//col;w=min(col,len(N));cx=-(w-1)*dx/2;cy=-(l-1)*dy/2+(2.35 if tete else .35);h=l*dy+.3;L_=w*dx+.2
W=1500;H=int(W*h/L_);d=70;sc=dict(fichiers=[f],oeil=[cx,cy+6,-d],vise=[cx,cy,0],focale=36*d/L_*1.0,taille=[W,H],ambiante=.22,lampes=[[[cx+6,cy+14,-22],9000,[1,.9,.76],3],[[cx-16,cy+4,-16],4200,[.75,.84,1],4],[[cx,cy+10,14],5000,[.7,.8,1],2]],ciel=[[.045,.05,.065],[.03,.034,.045]],expo=.75)
j=D+'/'+f.replace('.json','_scene.json');json.dump(sc,open(j,'w'));png=D+'/'+f.replace('.json','.png');subprocess.run([sys.executable,'affiche.py',j,png,os.environ.get('ECH','1'),os.environ.get('N','12')],cwd=D,capture_output=True)
from PIL import Image
Image.open(png).convert('RGB').save(out,quality=88)
