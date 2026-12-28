# plan_net.py plan… : un plan d'architecte lisible de chaque architecture (murs blancs, portes, cachettes, escaliers, noms des pièces), une image par plan dans ../apercus/plans-<plan>.jpg.
# D'abord : INFOS=1 MEUBLES=1 PLAN=nef node lieux.mjs chateau > plan_nef.txt
import json,sys,glob,os
from PIL import Image,ImageDraw,ImageFont
P=4;E=P*2 # pixels par stud, dessinés deux fois plus grand
NOMS={'sejour':('Le manoir','Le grand séjour'),'bibliotheque':('Le manoir','La bibliothèque'),'reception':('Le manoir',"La salle de réception"),'nef':('Le château hanté','La nef'),'cloitre':('Le château hanté','Le cloître'),'colonnes':('Le château hanté','La salle aux colonnes'),'dedale':('Les Backrooms','Les bureaux'),'bassins':('Les Backrooms','Les piscines'),'hotel':('Les Backrooms',"L'hôtel")}
SOL={'Le manoir':(66,54,47),'Le château hanté':(48,54,74),'Les Backrooms':(74,67,40)}
F=lambda n,b=0:ImageFont.truetype(sorted(glob.glob('/usr/share/fonts/truetype/dejavu/DejaVuSans%s.ttf'%('-Bold' if b else '')))[0],n)
FOND=(14,16,20);MUR=(232,232,228);AMBRE=(224,170,82);VERT=(110,205,130);BLEU=(96,160,225)
X0,X1,Z0,Z1=-90,90,-132,72
def boite(x):
    p,s,r=x['p'],x['s'],x['r'];h=sum(abs(r[3+i])*s[i] for i in range(3))/2
    return p[1]-h,p[1]+h
def poly(x):
    p,s,r=x['p'],x['s'],x['r'];A=sorted([(r[0]*s[0],r[6]*s[0]),(r[1]*s[1],r[7]*s[1]),(r[2]*s[2],r[8]*s[2])],key=lambda a:-(a[0]**2+a[1]**2))[:2]
    return [((p[0]+a*A[0][0]+b*A[1][0]-X0)*E,(p[2]+a*A[0][1]+b*A[1][1]-Z0)*E) for a,b in((-.5,-.5),(.5,-.5),(.5,.5),(-.5,.5))]
def niveau(l,infos,sol,lieu,plan,titre):
    im=Image.new('RGB',((X1-X0)*E,(Z1-Z0)*E),FOND);d=ImageDraw.Draw(im);q=[]
    haut=sol+11;coupe=sol+4.6;etage=sol>10;cave=sol<0
    for x in l:
        if (x.get('tr') or 0)>.9: continue
        a,b=boite(x);s=x['s'];n=x['n'];p=x['p']
        if b<sol-.7 or a>coupe or n in('Nappe','Route','Feuille','Toit','Barreau','Rempart','Flamme','Haie','Rue','Trottoir','Herbe','Terrain'): continue
        plan_=b-a<1.2
        if plan_ and b<sol+.9 and s[0]*s[2]>30 or n in('Niveau',) and plan_: q.append((0+b*.001,'sol',x));continue
        mur=(n in('Mur','Cloison','Manoir','Salon','MurSerre','MurGarage','Niveau','PapierPeint','MurCave','Dehors','Soubassement') or 'ur' in n[:3]) and b-a>5 and b>coupe
        if mur: q.append((9,'mur',x))
        elif b>sol+.25: q.append((2+min(b,coupe)*.01,'esc' if 'Marche' in n else 'obj',x))
    base=SOL[lieu]
    for _,g,x in sorted(q,key=lambda t:t[0]):
        c=tuple(int(min(1,v)*255) for v in x['c']);o=poly(x)
        if g=='sol':
            eau=x['n'] in('Eau','Bassin','Maree') or c[2]>c[0]*1.3 and c[2]>110 and lieu=='Les Backrooms'
            d.polygon(o,fill=(44,112,128) if eau else tuple((base[i]*3+int(c[i]*.45))//4 for i in range(3)))
        elif g=='mur': d.polygon(o,fill=MUR,outline=MUR)
        elif g=='esc': d.polygon(o,fill=(122,62,52),outline=(190,120,100))
        else:
            k=tuple(int(base[i]*.55+c[i]*.5) for i in range(3));d.polygon(o,fill=k,outline=tuple(min(255,v+38) for v in k) if x['s'][0]*x['s'][2]>1 else None)
    pt=lambda x,z:((x-X0)*E,(z-Z0)*E);ici=lambda y:sol-1<y<haut+1
    for quoi,x,y,z in infos:
        if not ici(y): continue
        a,b=pt(x,z)
        if quoi=='porte': d.ellipse((a-7,b-7,a+7,b+7),fill=AMBRE)
        elif quoi=='trou': d.rectangle((a-8,b-8,a+8,b+8),fill=BLEU,outline=(10,10,12),width=2)
    for quoi,x,y,z in infos:
        if quoi=='cachette' and ici(y):
            a,b=pt(x,z);d.ellipse((a-13,b-13,a+13,b+13),fill=VERT,outline=(10,20,12),width=3)
    for quoi,x,y,z in infos:
        if quoi=='piece' and ici(y):
            a,b=pt(x,z);d.ellipse((a-5,b-5,a+5,b+5),fill=(255,206,84))
    # les photos de photos_salles.py : leur numéro, et de quel côté regarde l'appareil
    import math
    ph=json.load(open('photos_%s.json'%plan)) if os.environ.get('PHOTOS') else []
    for q in ph:
        x,y,z=q['p']
        if not(sol-1<y-4<haut-2): continue
        a,b=pt(x,max(-124,min(z,64)));d.polygon([(a,b)]+[(a+math.cos(q['a']+t)*62,b+math.sin(q['a']+t)*62) for t in(-.5,-.25,0,.25,.5)],fill=(214,66,58))
    for q in ph:
        x,y,z=q['p']
        if not(sol-1<y-4<haut-2): continue
        a,b=pt(x,max(-124,min(z,64)));d.ellipse((a-24,b-24,a+24,b+24),fill=(214,66,58),outline=(255,255,255),width=4);d.text((a,b),str(q['n']),font=F(28,1),fill=(255,255,255),anchor='mm')
    if ph:
        im=im.crop((int((-54-X0)*E),0,int((54-X0)*E),im.height)) if cave else im;ImageDraw.Draw(im).text((24,20),titre,font=F(40,1),fill=AMBRE)
        return im.resize((im.width//2,im.height//2),Image.LANCZOS)
    # les noms
    def mot(t,x,z,n=26):
        t=str(t)
        f=F(n,1);a,b=pt(x,z);w=d.textlength(t,font=f);d.rounded_rectangle((a-w/2-12,b-n*.75,a+w/2+12,b+n*.75),10,fill=(14,16,20));d.text((a,b),t,font=f,fill=(240,238,230),anchor='mm')
    genres={}
    for quoi,x,y,z in infos:
        if quoi[0].isupper() and ici(y):
            k=(max(-1,min(1,round(x/42))),max(0,min(3,int((z+112)//42))));genres.setdefault(k,quoi)
    if not cave and lieu!='Les Backrooms':
        for (i,j),g in genres.items():
            if not(plan=='colonnes' and not etage and j==1): mot(g,i*42,-91+j*42-11)
        if not etage:
            mot('Entrée',0,46);mot('Grand salon',-42,28) if (-1,3) not in genres else 0
            for i in(-1,1):
                for j in range(4):
                    if (i,j) not in genres and (i,j)!=(-1,3) and not(plan=='reception' and i==1 and j in(1,2)): None if plan=='colonnes' else mot('Rayonnages' if plan=='bibliotheque' and i==1 else 'Salon',i*42,-91+j*42-11)
            c={'nef':'La nef','cloitre':'Le cloître (à ciel ouvert)','colonnes':'Les colonnes','sejour':'Hall','bibliotheque':'Hall','reception':'Hall'}[plan];mot(c,2,-60 if plan!='cloitre' else -28,30)
            if plan=='reception': mot('Réception',42,-28,30)
    if not etage and not cave: B=lieu=='Les Backrooms';mot('ANNEXE' if B else 'SERRE',-75,-118,20);mot('ANNEXE' if B else 'GARAGE',75,-118,20);mot('ENTRÉE' if B else 'RUE : ENTRÉE',0,68,22);None if B else mot('JARDIN',0,-126,22)
    if cave: im=im.crop((int((-54-X0)*E),0,int((54-X0)*E),im.height))
    d=ImageDraw.Draw(im);d.text((24,20),titre,font=F(40,1),fill=AMBRE)
    return im.resize((im.width//2,im.height//2),Image.LANCZOS)
for plan in sys.argv[1:]:
    lieu,nom=NOMS[plan];l=json.load(open('lieu_%s.json'%plan));infos=[]
    for t in open('plan_%s.txt'%plan):
        if ' @ ' in t:
            m=t.split(' @ ')[1].split();infos.append((' '.join(m[:-3]),*map(float,m[-3:])))
    v=[niveau(l,infos,1,lieu,plan,'Rez-de-chaussée')]
    if lieu!='Les Backrooms': v.append(niveau(l,infos,14.2,lieu,plan,'Étage'))
    v.append(niveau(l,infos,-11,lieu,plan,'Sous-sol'))
    w=sum(i.width for i in v)+20*(len(v)+1);im=Image.new('RGB',(w,v[0].height+170),FOND);d=ImageDraw.Draw(im)
    d.text((30,26),nom,font=F(46,1),fill=(240,238,230));d.text((32+d.textlength(nom,font=F(46,1))+22,46),lieu,font=F(26),fill=(150,152,156))
    x=20
    for i in v: im.paste(i,(x,100));x+=i.width+20
    x=34;y=im.height-36
    for c,t in((MUR,'mur'),(AMBRE,'porte'),(VERT,'cachette'),(BLEU,'trou dans un mur'),((255,206,84),'objets à voler (un tirage)'),((122,62,52),'escalier'),*(((44,112,128),'eau'),)*(plan=='bassins')):
        d.rounded_rectangle((x,y-11,x+22,y+11),4,fill=c);d.text((x+32,y),t,font=F(22),fill=(210,210,206),anchor='lm');x+=70+d.textlength(t,font=F(22))
    im.save('plan_photos_%s.png'%plan) if os.environ.get('PHOTOS') else im.save('../apercus/plans-%s.jpg'%plan,quality=88)
