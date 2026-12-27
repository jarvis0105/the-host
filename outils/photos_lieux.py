# photos_lieux.py [lieu…] : les photos des trois lieux pour le vote du hall, prises dans les vrais décors du jeu. Écrit modeles/interface/lieu_<nom>.jpg
# D'abord : MEUBLES=1 PLAN=sejour node lieux.mjs manoir ; PLAN=nef … chateau ; PLAN=dedale … backrooms. À envoyer avec « ui_lieu_manoir ui_lieu_chateau ui_lieu_backrooms », numéros dans Images (Config.luau).
import json,sys,subprocess,os
from PIL import Image,ImageEnhance,ImageFilter
import numpy as np
R=int(os.environ.get('RAYS','24'));ID=[1,0,0,0,1,0,0,0,1]
def bloc(n,s,p,c,m,f='Block'):return {'n':n,'s':s,'p':p,'r':ID,'c':c,'f':f,'m':m,'tr':0,'w':0}
NUIT=[[.10,.13,.30],[.015,.02,.07]]
VUES={ # fichier, œil, visée, focale, ambiante, exposition, ciel, sol, lune, lampes, saturation, contraste
 'manoir':('lieu_sejour.json',[24,7,112],[-3,19,56],20,.24,1.25,NUIT,[.13,.16,.11],(.27,.17),[[[-14,9,84],900,[1,.72,.42],1],[[16,9,84],900,[1,.72,.42],1]],1.18,1.12),
 'chateau':('lieu_nef.json',[-24,6,114],[3,25,56],19,.24,1.2,[[.20,.10,.28],[.03,.015,.07]],[.11,.12,.11],(.66,.2),[[[-12,9,84],1100,[1,.5,.3],1],[[14,9,84],1100,[1,.5,.3],1]],1.2,1.12),
 'backrooms':('lieu_dedale.json',[0,5.6,27],[0,5.7,-60],18,.17,.85,[[.05,.05,.03],[.02,.02,.01]],None,None,[],1.12,1.14)}
for n in sys.argv[1:] or VUES:
    f,oeil,vise,focale,amb,expo,ciel,sol,lune,lampes,sat,con=VUES[n];d=json.load(open(f));json.dump([p for p in d if p['n']!='Fleurs'],open(f'photo_{n}_lieu.json','w'));fichiers=[f'photo_{n}_lieu.json']
    if sol: # la lune se place à l'écran (fractions de la largeur et de la hauteur), très loin derrière
        a=np.array(vise)-np.array(oeil);a=a/np.linalg.norm(a);d=np.cross(a,[0,1,0]);d=d/np.linalg.norm(d);h=np.cross(d,a);lune=(np.array(oeil)+500*(a+d*(lune[0]-.5)*36/focale+h*(.5-lune[1])*36*9/16/focale)).tolist()
        json.dump([bloc('Herbe',[2000,1,2000],[0,-.6,0],sol,'Grass'),bloc('Lune',[58,58,58],lune,[1,.96,.84],'Neon','Ball')],open(f'photo_{n}_decor.json','w'));fichiers.append(f'photo_{n}_decor.json')
    json.dump({"taille":[960,540],"ambiante":amb,"lustres":1.4,"expo":expo,"ciel":ciel,"fichiers":fichiers,"oeil":oeil,"vise":vise,"focale":focale,"torche":[0,160,1],"lampes":lampes},open(f'photo_{n}.json','w'))
    o=f'ecrans/photo_{n}.png';r=subprocess.run([sys.executable,'affiche.py',f'photo_{n}.json',o,'1',str(R)],capture_output=True,text=True)
    if r.returncode:sys.exit(r.stderr[-800:])
    im=Image.open(o).convert('RGB');lueur=im.filter(ImageFilter.GaussianBlur(14)).point(lambda v:max(v-120,0));im=Image.fromarray(np.clip(np.asarray(im).astype(int)+np.asarray(lueur)//2,0,255).astype('uint8')) # les fenêtres et les néons débordent un peu
    im=ImageEnhance.Contrast(ImageEnhance.Color(im).enhance(sat)).enhance(con);w,h=im.size;y,x=np.mgrid[0:h,0:w];v=1-.42*np.clip(np.hypot((x-w/2)/(w/2),(y-h/2)/(h/2))-.55,0,1)
    im=Image.fromarray((np.asarray(im)*v[...,None]).clip(0,255).astype('uint8'));im.save(f'../modeles/interface/lieu_{n}.jpg',quality=92);print(n)
