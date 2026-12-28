# planche_lieu.py manoir|chateau|backrooms… : une fiche par lieu dans ../apercus/fiche-<lieu>.jpg. En haut, ce que ses trois architectures ont en commun, une seule fois ; puis, pour chacune, son plan et sa grande salle.
# D'abord photos_salles.py (toutes les salles de la première architecture), puis SIGNATURE=1 photos_salles.py pour les trois.
import json,sys,os,subprocess
from PIL import Image,ImageDraw
sys.argv,lieux=['x'],sys.argv[1:]
exec(open('plan_net.py',encoding='utf-8').read().split("for plan in sys.argv[1:]:")[0])
ANNEXES=['Annexe ouest','Annexe est','Sous-sol, ouest','Sous-sol, est']
FICHES=dict( # lieu : titre, architecture qui montre les zones communes, photos communes, { architecture : (rôle, photos propres en plus) }
 manoir=('Le manoir','sejour',lambda n:n not in(6,7,9,10,13),dict(sejour=('Croiser, observer. Une cheminée ouverte des deux côtés, deux salons qui la regardent : on voit loin, on est vu de loin.',[]),bibliotheque=("Se cacher, contourner. Des allées étroites, des rayons de trois hauteurs : les bas laissent voir par-dessus, dans les deux sens.",[]),reception=("Choisir son passage. L'allée d'honneur est rapide et éclairée ; le long des murs, on contourne les tables.",[]))),
 chateau=('Le château hanté','nef',lambda n:n not in(6,9,12,18,19,20,21,22,23),dict(nef=("Prendre un risque. Tout mène à l'autel ; l'allée est nue, les bancs ne cachent qu'à moitié.",[18,21]),cloitre=('Tourner. La galerie est chaude et noire, le jardin bleu et découvert : une boucle, des angles morts.',[18,22]),colonnes=("S'abriter, se repérer. La lumière part du pied des colonnes, une sur deux ; à l'est, un trône entre quatre feux ; à l'ouest, des tombeaux.",[19,22]))),
 backrooms=('Les Backrooms','dedale',lambda n:n==[q['n'] for q in json.load(open('photos_dedale.json')) if q['nom']=='Le parking'][0],dict(dedale=("Chercher, changer de direction. Vue coupée partout ; des lettres pendent aux carrefours.",ANNEXES),bassins=("Surveiller ses pas. L'eau ralentit tout le monde, mais efface les traces des voleurs.",ANNEXES),hotel=('Fouiller. Des couloirs, des portes numérotées, des chambres à deux issues.',ANNEXES))))
def plan_(arch,ph,coupe):
    json.dump(ph,open('/tmp/ph_%s.json'%arch,'w'));subprocess.run(['python3','plan_net.py',arch],env=dict(os.environ,PHOTOS='/tmp/ph_%s.json'%arch),check=True);m=Image.open('plan_photos_%s.png'%arch).convert('RGB');return [m.crop((a,100,b,m.height-70)) for a,b in coupe]
def carte(im,d,f,x,y,w,n,nom,t=26):
    i=Image.open(f).convert('RGB');h=int(i.height*w/i.width);im.paste(i.resize((w,h),Image.LANCZOS),(x,y));r=int(t*.82);d.ellipse((x,y+h+8,x+2*r,y+h+8+2*r),fill=AMBRE);d.text((x+r,y+h+8+r),str(n),font=F(int(t*.8),1),fill=FOND,anchor='mm');d.text((x+2*r+12,y+h+8+r),nom,font=F(t,1),fill=(235,233,226),anchor='lm');return h+2*r+22
L_=3200
for lieu in lieux:
    titre,base,commun,variantes=FICHES[lieu];ph=[q for q in json.load(open('photos_%s.json'%base)) if commun(q['n'])];ph=[dict(q,n=i+1,f='ecrans/salles_%s_%d.jpg'%(base,q['n'])) for i,q in enumerate(ph)]
    im=Image.new('RGB',(L_,12000),FOND);d=ImageDraw.Draw(im);d.text((40,34),titre,font=F(76,1),fill=(240,238,230));y=150
    def bandeau(t,s,y):d.rectangle((0,y,L_,y+92),fill=(30,34,41));d.text((40,y+46),t,font=F(44,1),fill=AMBRE,anchor='lm');d.text((40+d.textlength(t,font=F(44,1))+30,y+48),s,font=F(27),fill=(206,206,200),anchor='lm');return y+112
    y=bandeau('Zones communes','identiques dans les trois versions, montrées une seule fois',y)
    if lieu!='backrooms':
        v=plan_(base,ph,[(20,740),(760,1480),(1500,1932)]);k=900/v[0].width;yy=y
        for i in(v[0],):r=i.resize((900,int(i.height*k)),Image.LANCZOS);im.paste(r,(20,yy));yy+=r.height+10
        k=900/(v[1].width+v[2].width);x=20
        for i in v[1:]:r=i.resize((int(i.width*k),int(i.height*k)),Image.LANCZOS);im.paste(r,(x,yy));x+=r.width
        yy+=int(v[1].height*k);w=(L_-960-3*14)//4;yb=y
        for i,q in enumerate(ph):
            h=carte(im,d,q['f'],950+i%4*(w+14),yb,w,q['n'],q['nom'],22)
            if i%4==3 or i==len(ph)-1:yb+=h
        y=max(yy,yb)+20
    else:
        for i,q in enumerate(ph):h=carte(im,d,q['f'],40+i*820,y,800,q['n'],q['nom'])
        d.text((900,y+120),"Seuls le parking et l'escalier de la cave sont les mêmes.\nAnnexes et sous-sol changent avec chaque version : ils sont dans sa fiche.",font=F(30),fill=(206,206,200),spacing=14);y+=h+20
    for arch,(role,plus) in variantes.items():
        y=bandeau(NOMS[arch][1],role,y);sg=[dict(q,n='ABCD'[q['n']-1]) for q in json.load(open('signe_%s.json'%arch))]
        v=plan_(arch,sg,[(20,740)])[0];r=v.resize((900,int(v.height*900/v.width)),Image.LANCZOS);im.paste(r,(20,y));w=(L_-960-14)//2;yb=y
        for i,q in enumerate(sg):
            h=carte(im,d,'ecrans/signe_%s_%d.jpg'%(arch,i+1),950+i%2*(w+14),yb,w,q['n'],q['nom'],28)
            if i%2:yb+=h
        if plus:
            tous={q[k]:q for q in json.load(open('photos_%s.json'%arch)) for k in('n','nom')};w2=(L_-960-(len(plus)-1)*14)//max(len(plus),4)
            for i,n in enumerate(plus):h=carte(im,d,'ecrans/salles_%s_%d.jpg'%(arch,tous[n]['n']),950+i*(w2+14),yb,w2,'·',tous[n]['nom'],22)
            yb+=h
        y=max(y+r.height,yb)+24
    im=im.crop((0,0,L_,y));im.save('../apercus/fiche-%s.jpg'%lieu,quality=86);print(lieu,im.size)
