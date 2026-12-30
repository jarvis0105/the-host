# Une vue du jeu, calculée hors de Roblox. python3 vue.py nom fichier.json oeil visée [ambiante] : écrit ecrans/vue_nom.png
# Le hall : `SCULPTURES=1 MEUBLES=1 node maison_run.mjs`, puis python3 vue.py arrivee hub.json 0,8,166 0,9.5,110
# Un lieu, comme le voit un raton (il n'a pas de lampe, seulement une lueur) : `MEUBLES=1 PLAN=sejour node lieux.mjs manoir`, puis python3 vue.py repas lieu_sejour.json -39,5,-53 -24,3,-38
# TAILLE=1280,720 ECH=1 RAYS=12 : plus net, plus long. Plusieurs vues à la fois : OMP_NUM_THREADS=1 devant chacune.
import json,os,subprocess,sys
nom,fichier,oeil,vise=sys.argv[1:5];hall=fichier=='hub.json'
P=lambda s:[float(x) for x in s.split(',')]
json.dump({"taille":[int(x) for x in os.environ.get('TAILLE','800,450').split(',')],"ambiante":float(sys.argv[5]) if len(sys.argv)>5 else .22 if hall else .25,"lustres":1.0 if hall else float(os.environ.get("LUSTRES","1.4")),"expo":0.8 if hall else 1.1,
 "ciel":[[.05,.07,.16],[.015,.02,.05]],"fichiers":[fichier],"oeil":P(oeil),"vise":P(vise),"focale":18 if hall else 17,"torche":[0 if hall else float(os.environ.get("LUEUR","90")),160,1],"lampes":[],"spots":json.load(open("hub_spots.json")) if hall and os.path.exists("hub_spots.json") else []},open(f'scene_vue_{nom}.json','w'))
r=subprocess.run(['python3','affiche.py',f'scene_vue_{nom}.json',f'ecrans/vue_{nom}.png',os.environ.get('ECH','.8'),os.environ.get('RAYS','8')],capture_output=True,text=True)
sys.exit(r.stderr[-600:] if r.returncode else 0)
