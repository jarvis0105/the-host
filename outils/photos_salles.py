# photos_salles.py plan : une photo par salle d'une architecture (l'appareil choisit seul le meilleur coin), dans ecrans/salles_<plan>_<n>.jpg, et photos_<plan>.json (numéro, nom, place, direction) pour planche_lieu.py.
# D'abord : DEHORS=1 INFOS=1 MEUBLES=1 PLAN=nef node lieux.mjs chateau > plan_nef.txt. ESSAI=3 : trois photos seulement.
import sys,json,os,math,random
plan=sys.argv[1];LIEU={'sejour':'manoir','bibliotheque':'manoir','reception':'manoir','nef':'chateau','cloitre':'chateau','colonnes':'chateau'}.get(plan,'backrooms')
import re
AMB=re.search(r'\t%s = \{ ambiante = Color3.fromRGB\((\d+), (\d+), (\d+)\).*?brume = \{ (\d+), (\d+), Color3.fromRGB\((\d+), (\d+), (\d+)\)'%{'dedale':'backrooms'}.get(plan,plan),open('../Config.luau',encoding='utf-8').read()) # la pénombre et la brume du jeu (Ambiances)
AMB=[int(x) for x in AMB.groups()];CLAIR=1 if os.environ.get('SIGNATURE') else 2.6 # les petites photos restent un peu plus claires : elles montrent le contenu
PENO=max(.03,sum(AMB[:3])/765*1.5*CLAIR);BRUME=[AMB[3]*CLAIR,AMB[4]*CLAIR,[(x/255)**2.2*2.4 for x in AMB[5:]]]
json.dump({"taille":[640,400],"brume":BRUME,"ambiante":PENO,"lustres":1.4,"expo":1.15,"ciel":[[.05,.07,.16],[.015,.02,.05]],"fichiers":['dehors_%s.json'%plan],"oeil":[0,6,80],"vise":[0,6,40],"focale":16,"torche":[180,160,1]},open('scene_s_%s.json'%plan,'w'))
sys.argv=['x','scene_s_%s.json'%plan,'/tmp/s_%s.png'%plan,'1',os.environ.get('GRAIN','10')];exec(open('affiche.py',encoding='utf-8').read().split("if __name__=='__main__':bpy.ops")[0])
S.render.threads_mode='FIXED';S.render.threads=int(os.environ.get('FILS','1'));S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=90;S.render.use_persistent_data=True
R3=K.to_3x3();dg=bpy.context.evaluated_depsgraph_get();torche=next((o for o in bpy.data.objects if o.type=='LIGHT' and o.data.type=='SPOT' and o.name.split('.')[0]=='t'),None);rnd=random.Random(3)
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
elif not A and not os.environ.get('NOMS') and not os.environ.get('SIGNATURE'):photo('La façade',(-14,7,102),(1,13,57))
# SIGNATURE=1 : seulement la grande salle de cette architecture, à des places choisies (ecrans/signe_<plan>_<n>.jpg, signe_<plan>.json). La pénombre et la brume viennent de Config.luau.
SIGNE=dict(sejour=[('Les deux salons et le foyer',(24,6.6,-52),(46,3.5,-22)),("Le foyer, vu de l'autre salon",(48.5,6.4,3),(41,3,-28)),('Le coin du télescope',(44,6,-52),(32,3.6,-66)),('La longue vue, du sud au nord',(24,6.4,11),(46,3,-66))],
 bibliotheque=[('La table de lecture',(44,6.4,-52),(30,3.4,-66)),('Une allée entre les rayons',(16,6,-43),(20,4.5,6)),("Par-dessus un rayon bas",(12,7,-24),(44,4,-14)),('Le coin du lecteur',(46,6,-54),(60,3,-68))],
 reception=[("L'allée d'honneur",(20,6.4,-24.5),(60,4,-24.5)),("L'accueil",(47,6,-27),(62,4,-23)),('La table du nord',(28,6.4,-30),(46,3,-46)),('La table du sud, le long du mur',(60.5,6.2,9.5),(40,3,-10))],
 nef=[("L'allée centrale",(0,7,2),(0,6,-106)),("L'autel",(4,6.4,-80),(0,5,-106)),('Entre les bancs',(-17,5.6,-72),(8,4,-84)),('Depuis la tribune',(-18,20,-20),(4,3,-80))],
 cloitre=[('Le jardin sous la lune',(8,6,8),(-3,5,-50)),('La galerie',(17.5,6,6),(16,5,-60)),('Le coin de la galerie',(8,6,-58),(20,4,-70)),("Depuis l'étage",(18,20,8),(-4,3,-40))],
 colonnes=[('Le trône entre quatre feux',(39,6.4,-46),(42,3.6,-68)),('Le rythme des colonnes',(-40,6,8),(20,6,-60)),('Lumière rasante',(6,6,-70),(40,6,-96)),('De biais',(56,6,-60),(10,5,-20))],
 dedale=[('Des postes dos à dos',(-22,6.6,-60),(-50,3,-78)),("L'allée du milieu",(0,6.4,40),(-6,6,-60)),('Un carrefour et sa lettre',(-12,6,-84),(-24,8,-66)),('Écrans encore allumés',(22,6.2,-48),(52,3,-24))],
 bassins=[('Le grand bassin et ses arches',(33,6.6,14),(33,3,-60)),('La margelle, la profondeur',(2,6,-50),(10,1.6,-66)),('Le bassin carré',(-24,6.6,30),(-46,3,-10)),('La promenade',(2,6,6),(4,4,-90))],
 hotel=[("L'accueil",(4,6.4,53),(-16,3.6,44)),('Un long couloir',(-21,6,38),(-21,5.6,-60)),('Les portes numérotées',(-21,6,-34),(-34,5.4,-60)),('Une chambre',(-34,6.2,-60),(-46,3,-46))])
if os.environ.get('SIGNATURE'):
    T_=json.load(open('dehors_%s.json'%plan)) # les postes et les portes changent à chaque tirage : on va les chercher
    if plan=='dedale':
        P_=[x for x in T_ if x.get('g')=='signature/poste_bureau' and x['p'][1]<8];n_=0
        for x in P_:
            s_=1 if x['r'][8]*-1>0 else -1;e=(x['p'][0]+6.5,6.4,x['p'][2]+s_*13);d_=(x['p'][0]-.5-e[0],3-e[1],x['p'][2]-e[2])
            if tir(e,mu.Vector(d_).normalized(),30)[0]>10 and tir(e,(0,-1,0),9)[0]>4 and n_<2:SIGNE['dedale'][(0,3)[n_]]=(SIGNE['dedale'][(0,3)[n_]][0],e,(x['p'][0]-.5,3,x['p'][2]));n_+=1
        SIGNE['dedale'][1]=("L'allée du milieu",(10.5,6.4,38),(6,5.6,-60))
    if plan=='hotel':
        SIGNE['hotel'][1]=('Un long couloir',(21,6,36),(21,5.4,-90))
        for x in T_:
            if str(x.get('txt') or '').isdigit() and len(x['txt'])==3:
                v_=(x['r'][2],0,x['r'][8]);l_=(v_[2],0,-v_[0]);e=(x['p'][0]+v_[0]*6+l_[0]*9,6,x['p'][2]+v_[2]*6+l_[2]*9);d_=mu.Vector((x['p'][0]-e[0],-.6,x['p'][2]-e[2])).normalized()
                if tir(e,d_,30)[0]>8.5 and tir(e,(0,-1,0),9)[0]>4:SIGNE['hotel'][2]=('Les portes numérotées',e,(x['p'][0],5.2,x['p'][2]));break
    if torche:torche.data.energy=26
    S.cycles.samples=int(os.environ.get('GRAIN','24'));S.render.resolution_x,S.render.resolution_y=(960,600) if int(os.environ.get('GRAIN','24'))>9 else (560,350);R=[]
    for n,(nom,p,v) in enumerate(SIGNE[plan],1):
        if os.environ.get('N') and str(n) not in os.environ['N']:continue
        A_=R3@mu.Vector(p);B_=R3@mu.Vector(v);cam.location=A_;cam.rotation_euler=(B_-A_).to_track_quat('-Z','Y').to_euler();terrain.hide_render=True
        if torche:torche.location=A_;torche.rotation_euler=cam.rotation_euler
        S.render.filepath=os.path.join(D,'ecrans','signe_%s_%d.jpg'%(plan,n));bpy.ops.render.render(write_still=True);R.append(dict(n=n,nom=nom,p=p,a=math.atan2(v[2]-p[2],v[0]-p[0])));print('SIGNE',plan,n,flush=True)
    if not os.environ.get('N'):json.dump(R,open('signe_%s.json'%plan,'w'))
    sys.exit()
MOTS=[m for m in os.environ.get('NOMS','').split(',') if m] # NOMS="Étage,Annexe" : seulement ces salles, à leur numéro
if MOTS:sortie=json.load(open('photos_%s.json'%plan))
for nom,x,z,rx,rz,sol in V[:int(os.environ.get('ESSAI','99'))]:
    if MOTS and not any(nom.startswith(m) for m in MOTS):continue
    if nom in('Le parking','Le cimetière','Le jardin'):photo(nom,*DEHORS_);continue
    m=choisir(x,z,rx,rz,sol)
    if not m:print('sans place',plan,nom,flush=True);continue
    p,a=m[1],m[2];photo(nom,p,(p[0]+math.cos(a)*20,p[1]-1.6,p[2]+math.sin(a)*20),next((q['n'] for q in sortie if MOTS and abs(q['p'][0]-x)<rx+1 and abs(q['p'][2]-z)<rz+1 and abs(q['p'][1]-sol-5.4)<1),None))
