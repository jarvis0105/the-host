# photos_salles.py plan : une photo par salle d'une architecture (l'appareil choisit seul le meilleur coin), dans ecrans/salles_<plan>_<n>.jpg, et photos_<plan>.json (numéro, nom, place, direction) pour planche_lieu.py.
# D'abord : DEHORS=1 INFOS=1 MEUBLES=1 PLAN=nef node lieux.mjs chateau > plan_nef.txt. ESSAI=3 : trois photos seulement.
import sys,json,os,math,random
plan=sys.argv[1];LIEU={'sejour':'manoir','bibliotheque':'manoir','reception':'manoir','nef':'chateau','cloitre':'chateau','colonnes':'chateau'}.get(plan,'backrooms')
json.dump({"taille":[640,400],"ambiante":.34 if LIEU!='backrooms' else .3,"lustres":1.4,"expo":1.15,"ciel":[[.05,.07,.16],[.015,.02,.05]],"fichiers":['dehors_%s.json'%plan],"oeil":[0,6,80],"vise":[0,6,40],"focale":16,"torche":[180,160,1]},open('scene_s_%s.json'%plan,'w'))
sys.argv=['x','scene_s_%s.json'%plan,'/tmp/s_%s.png'%plan,'1','10'];exec(open('affiche.py',encoding='utf-8').read().split("if __name__=='__main__':bpy.ops")[0])
S.render.threads_mode='FIXED';S.render.threads=int(os.environ.get('FILS','1'));S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=90;S.render.use_persistent_data=True
R3=K.to_3x3();dg=bpy.context.evaluated_depsgraph_get();torche=bpy.data.objects.get('t');rnd=random.Random(3)
infos=[(' '.join(m[:-3]),*map(float,m[-3:])) for m in (t.split(' @ ')[1].split() for t in open('plan_%s.txt'%plan) if ' @ ' in t)]
def genre(x,z,l,y):
    for q,a,b,c in infos:
        if q[0].isupper() and abs(b-y)<2.5 and abs(a-x)<l and abs(c-z)<l:return q
import numpy as np
from mathutils.bvhtree import BVHTree
def arbre(): # toute la scène en un seul arbre : des milliers de fois plus vite que de viser objet par objet
    P=[];T=[];Q=[];n=0
    for k,o in enumerate(o for o in S.objects if o.type=='MESH' and not o.hide_render):
        m=o.data;v=np.empty(len(m.vertices)*3,'f4');m.vertices.foreach_get('co',v);v=v.reshape(-1,3);M_=np.array(o.matrix_world);v=v@M_[:3,:3].T+M_[:3,3];m.calc_loop_triangles();t=np.empty(len(m.loop_triangles)*3,'i4');m.loop_triangles.foreach_get('vertices',t);P.append(v);T.append(t.reshape(-1,3)+n);Q.append(np.full(len(t)//3,k));n+=len(v)
    return BVHTree.FromPolygons(np.concatenate(P).tolist(),np.concatenate(T).tolist(),all_triangles=True),np.concatenate(Q)
BV,QUI=arbre()
def tir(p,d,l=200):
    h=BV.ray_cast(R3@mu.Vector(p),R3@mu.Vector(d),l);return (h[3],int(QUI[h[2]])) if h[0] else (l,-1)
def choisir(x,z,rx,rz,sol,h=5.4):
    mieux=None
    for _ in range(90):
        p=(x+rnd.uniform(-rx,rx),sol+h,z+rnd.uniform(-rz,rz));b=tir(p,(0,-1,0),20)
        if not(-3.4 if sol<0 and LIEU=='backrooms' else -.9)<b[0]-h<.9 or min(tir(p,(math.cos(a),0,math.sin(a)),30)[0] for a in[k*math.pi/4 for k in range(8)])<1.6:continue
        for k in range(12):
            a=k*math.pi/6;n=set();s=0;bas=0;pres=0
            for i in range(-4,5):
                for v in(-.42,-.2,0,.22):
                    t=a+i*.2;d=(math.cos(t)*math.cos(v),math.sin(v),math.sin(t)*math.cos(v));q=tir(p,d,60)
                    e=(p[0]+d[0]*q[0]-x,p[2]+d[2]*q[0]-z);dedans=abs(e[0])<rx+3 and abs(e[1])<rz+3
                    s+=min(q[0],34)*(1 if dedans else .45);pres+=q[0]<5;n.add(q[1])
            note=s/36+len(n)*.9-pres*1.3
            if mieux is None or note>mieux[0]:mieux=(note,p,a)
    return mieux
OE='ouest','centre','est';RG='au fond','au fond du milieu',"vers l'entrée","à l'entrée"
CENTRE={'nef':'La nef','cloitre':'Le cloître','colonnes':'Les colonnes'}.get(plan,'Le hall')
V=[]
for j,z in enumerate((35,-7,-49,-91)):
    for i,x in enumerate((-42,0,42)):
        g=genre(x,z,20,1);g={'Buanderie':"Salle d'armes"}.get(g,g) if LIEU=='chateau' else g
        if LIEU=='backrooms':nom={'dedale':'Bureaux','bassins':'Bassins','hotel':'Hôtel'}[plan]+', '+OE[i]+' '+RG[3-j]
        elif i==1:nom="L'entrée" if j==0 else CENTRE+(' '+RG[3-j] if j<3 else ', fond')
        elif plan=='bibliotheque' and i==2 and not g:nom='Rayonnages'
        elif plan=='reception' and i==2 and j in(1,2):nom='Salle de réception'
        else:nom=g or ('Grand salon' if (i,j)==(0,0) else 'Salon')
        V.append((nom,x,z,17,17,1))
A=LIEU=='backrooms'
V+=[('Annexe ouest' if A else 'La serre',-75,-91,8,17,1),('Annexe est' if A else 'Le garage',75,-91,8,17,1),('Le parking' if A else 'Le cimetière' if LIEU=='chateau' else 'Le jardin',0,-119,46,6,0)]
if not A:
    V+=[('Étage : galerie',-20,24,38,8,14.2),('Étage : couloir',0,-49,3,55,14.2)]+[('Étage : '+(genre(x,z,20,14) or 'pièce').lower(),x,z,17,17,14.2) for x,z in((-26,-7),(26,-7),(26,-49),(-26,-91),(26,-91))]
V+=[('Sous-sol, ouest',-17,-14,17,17,-11),('Sous-sol, est',25,-14,17,17,-11),*([] if A else [('Sous-sol, réserve',20,-52,12,14,-11)]),('Sous-sol, tunnel',0,-95,2.5,30,-11)]
sortie=[]
bpy.ops.mesh.primitive_plane_add(size=1600,location=(0,0,-.05));terrain=bpy.context.object;terrain.data.materials.append(mat((.11,.12,.1),False,'Grass')) # le terrain de Roblox, absent de l'export
def photo(nom,p,vise,n=None):
    n=n or len(sortie)+1;A_=R3@mu.Vector(p);B_=R3@mu.Vector(vise);cam.location=A_;cam.rotation_euler=(B_-A_).to_track_quat('-Z','Y').to_euler()
    terrain.hide_render=LIEU=='backrooms' or nom not in('La façade','Le jardin','Le cimetière')
    if torche:torche.location=A_;torche.rotation_euler=cam.rotation_euler
    S.render.filepath=os.path.join(D,'ecrans','salles_%s_%d.jpg'%(plan,n));bpy.ops.render.render(write_still=True);q=dict(n=n,nom=nom,p=p,a=math.atan2(vise[2]-p[2],vise[0]-p[0]));sortie[n-1:n]=[q];json.dump(sortie,open('photos_%s.json'%plan,'w'));print('PHOTO',plan,n,nom,flush=True)
DEHORS_=((12,8,-133),(-14,7,-108)) # la cour : un point fixe
R_=os.environ.get('REPRISE') # REPRISE=1 : la cour et le sous-sol des Backrooms seulement
if R_:
    sortie=json.load(open('photos_%s.json'%plan));k=[q['n'] for q in sortie if q['nom'] in('Le parking','Le cimetière','Le jardin')][0]
    if A:sortie=sortie[:k]
    photo(sortie[k-1]['nom'],*DEHORS_,k);V=[v for v in V if A and v[5]<0]
elif not A and not os.environ.get('NOMS'):photo('La façade',(-14,7,102),(1,13,57))
MOTS=[m for m in os.environ.get('NOMS','').split(',') if m] # NOMS="Étage,Annexe" : seulement ces salles, à leur numéro
if MOTS:sortie=json.load(open('photos_%s.json'%plan))
for nom,x,z,rx,rz,sol in V[:int(os.environ.get('ESSAI','99'))]:
    if MOTS and not any(nom.startswith(m) for m in MOTS):continue
    if nom in('Le parking','Le cimetière','Le jardin'):photo(nom,*DEHORS_);continue
    m=choisir(x,z,rx,rz,sol)
    if not m:print('sans place',plan,nom,flush=True);continue
    p,a=m[1],m[2];photo(nom,p,(p[0]+math.cos(a)*20,p[1]-1.6,p[2]+math.sin(a)*20),next((q['n'] for q in sortie if MOTS and abs(q['p'][0]-x)<rx+1 and abs(q['p'][2]-z)<rz+1 and abs(q['p'][1]-sol-5.4)<1),None))
