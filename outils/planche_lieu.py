# planche_lieu.py plan… : une grande image par architecture, le plan numéroté à gauche, une photo de chaque salle à droite. Après photos_salles.py ; écrit ../apercus/salles-<plan>.jpg
import json,sys,os,subprocess
from PIL import Image,ImageDraw
sys.argv,plans=['x'],sys.argv[1:]
exec(open('plan_net.py',encoding='utf-8').read().split("for plan in sys.argv[1:]:")[0])
for plan in plans:
    subprocess.run(['python3','plan_net.py',plan],env=dict(os.environ,PHOTOS='1'),check=True)
    lieu,nom=NOMS[plan];ph=json.load(open('photos_%s.json'%plan));m=Image.open('plan_photos_%s.png'%plan)
    # le rez-de-chaussée en haut, l'étage et le sous-sol dessous
    H=m.height;col=[(20,740)]+([(760,1480),(1500,1932)] if lieu!='Les Backrooms' else [(760,1192)]);v=[m.crop((a,100,b,H-70)) for a,b in col]
    g=Image.new('RGB',(1180,3000),FOND);k=1160/v[0].width;y=10;r=v[0].resize((1160,int(v[0].height*k)),Image.LANCZOS);g.paste(r,(10,y));y+=r.height+20
    bas=v[1:];w=sum(i.width for i in bas);k=min(1140/w,.98);x=10
    for i in bas:r=i.resize((int(i.width*k),int(i.height*k)),Image.LANCZOS);g.paste(r,(x,y));x+=r.width+20
    y+=int(bas[0].height*k)+30;d=ImageDraw.Draw(g);x=20
    for c,t in((MUR,'mur'),(AMBRE,'porte'),(VERT,'cachette'),(BLEU,'trou'),((255,206,84),'objet à voler'),((122,62,52),'escalier'),((214,66,58),'photo')):
        d.rounded_rectangle((x,y-11,x+22,y+11),4,fill=c);d.text((x+30,y),t,font=F(22),fill=(210,210,206),anchor='lm');x+=62+d.textlength(t,font=F(22))
    g=g.crop((0,0,1180,y+30));n=len(ph);C=4 if n>15 else 3;R=-(-n//C);W=640;h=400+52
    im=Image.new('RGB',(1180+C*(W+16)+24,130+max(g.height,R*(h+14))+20),FOND);d=ImageDraw.Draw(im);d.text((30,34),nom,font=F(60,1),fill=(240,238,230));d.text((30+d.textlength(nom,font=F(60,1))+26,62),lieu,font=F(32),fill=(150,152,156));im.paste(g,(10,130))
    for i,q in enumerate(ph):
        X=1200+i%C*(W+16);Y=130+i//C*(h+14);im.paste(Image.open('ecrans/salles_%s_%d.jpg'%(plan,q['n'])),(X,Y));d.ellipse((X,Y+406,X+42,Y+448),fill=(214,66,58));d.text((X+21,Y+427),str(q['n']),font=F(22,1),fill=(255,255,255),anchor='mm');d.text((X+54,Y+427),q['nom'],font=F(26,1),fill=(235,233,226),anchor='lm')
    im.save('../apercus/salles-%s.jpg'%plan,quality=86);print(plan,n,im.size)
