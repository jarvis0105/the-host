# planche.py [rendre] : les six temps de chaque jumpscare et les trois vues, sur les vrais modèles, puis la planche. Les cadrages sont aussi ceux du jeu (UI.PLANS, distances × 1,2, un peu plus près) : `python planche.py plans` les écrit.
import sys,os,subprocess,math
P=dict(  # visage, distance, visée, hauteur de caméra, focale, tête penchée, décalage de côté, tête levée
 cerf=[('Head',7.6,-1.05,.30,62,0,0,0),('Head',4.8,-.55,.12,60,3,.35,0),('Mi',3.4,-.36,-.05,58,8,.35,5),('Cri',2.7,-.40,-.25,56,-5,.15,13),('Cri',2.0,-.42,-.30,46,-8,.10,15),('Cri',1.55,-.41,-.14,42,-10,.05,9)],
 chevalier=[('Head',7.6,-1.05,.25,62,0,0,0),('Head',4.7,-.62,.05,60,-3,-.25,0),('Head',3.2,-.22,-.05,58,-9,-.25,0),('Mi',2.3,-.10,-.10,52,-9,-.10,0),('Cri',1.75,-.09,-.12,46,-11,0,0),('Cri',1.18,-.07,-.12,36,-13,0,0)],
 creature=[('Head',7.4,-1.15,.25,62,0,0,0),('Head',4.7,-.75,.10,60,5,.30,0),('Mi',3.4,-.45,.0,58,11,.30,0),('Cri',2.45,-.38,-.05,56,7,.10,0),('Cri',1.62,-.33,-.10,46,-6,0,0),('Cri',.98,-.25,-.12,34,-9,0,0)])
T=(0,.17,.36,.62,.80,1.12)
if sys.argv[1:]==['plans']:
    PRES=(.9,.8,.74,.76,.76,.78)  # l'écran du jeu est en largeur : on s'approche plus, pour que le visage remplisse la hauteur
    print('UI.PLANS = {')
    for q,l in P.items():
        print('\t'+q+' = {')
        for t,g,(v,d,h,c,f,r,x,p) in zip(T,PRES,l):print('\t\t{ %g, "%s", %g, %g, %g, %g, %g, %g, %g },'%(t,v,round(d*1.2*g,2),round(h*1.2+(.14 if q=='cerf' and v=='Cri' else 0),2),round(c*1.2,2),round(math.degrees(2*math.atan(18/f)),1),r,round(x*1.2,2),p))
        print('\t},')
    print('}');sys.exit()
def cles(l):v,d,h,c,f,r,x,p=l;return f'v:{v};d:{d};h:{h};c:{c};f:{f};r:{r};p:{p};a:{math.degrees(math.atan2(x,d)):.1f}'
LARG=(280,290,292,272,268,360)
def lots(q,e,k=1):
    L=[]
    for i,l in enumerate(P[q]):L.append(([q,'js/%s_'%q,str(int(LARG[i]*k)),str(int(530*k)),str(e),f'{i+1}={cles(l)}'],{}))
    for i,a in enumerate((0,90,180)):L.append(([q,'js/%s_f'%q,str(int(400*k)),str(int(640*k)),str(e),f'{i+1}=a:{a};d:19;h:{dict(cerf=.42,chevalier=-.0,creature=-.25)[q]};f:{dict(cerf=76,chevalier=84,creature=88)[q]};c:.5'],{'FICHE':'1'}))
    return L
if __name__=='__main__' and sys.argv[1:2]==['rendre']:
    from multiprocessing.pool import ThreadPool
    e=int(sys.argv[3]);k=float(sys.argv[4]);L=[x for q in sys.argv[2].split(',') for x in lots(q,e,k)]
    if len(sys.argv)>5:L=[x for x in L if x[0][5].split('=')[0] in sys.argv[5].split(',') and ('FICHE' in x[1])==(len(sys.argv)>6)]
    ThreadPool(4).map(lambda x:subprocess.run([sys.executable,'scene_js.py']+x[0],env={**os.environ,**x[1]},stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL),L)
if __name__=='__main__' and sys.argv[1:2]==['monter']:
    # la planche : une rangée par monstre, trois vues et six images, sur fond noir
    from PIL import Image,ImageDraw,ImageFont,ImageFilter,ImageChops
    import numpy as np
    K=2;W=1920*K;HR=620*K;F=lambda t,g='B':ImageFont.truetype(sys.argv[3+(g!='B')],t*K);R=Image.new('RGB',(W,HR*3),(8,8,10));D=ImageDraw.Draw(R)
    def halo(im,q): # la lueur des yeux déborde un peu, comme dans un objectif
        a=np.asarray(im.convert('RGB'),float)/255;m=(a[...,0]>.86)&(a[...,1]<.62) if q!='creature' else (a.min(2)>.78)&(a[...,2]>.97)
        e=Image.fromarray(((a*m[...,None])*255).astype('u1'));g=ImageChops.add(e.filter(ImageFilter.GaussianBlur(im.width*.014)).point(lambda v:int(v*.75)),e.filter(ImageFilter.GaussianBlur(im.width*.05)).point(lambda v:int(v*.7)));return ImageChops.screen(im.convert('RGB'),g)
    def poser(im,x,y,w,h):R.paste(im.resize((w,h),1),(x,y))
    def vignette(im):
        w,h=im.size;y,x=np.mgrid[0:h,0:w];v=np.clip(1.12-.75*((x/w-.5)**2*1.3+(y/h-.48)**2*1.6)*2,.0,1);return Image.fromarray((np.asarray(im,float)*v[...,None]).clip(0,255).astype('u1'))
    for k,(q,nom) in enumerate((('cerf','CERF'),('chevalier','CHEVALIER'),('creature','CRÉATURE'))):
        y=k*HR
        for i in range(3):
            im=halo(Image.open(f'js/{q}_f{i+1}.png').convert('RGB'),q);w=250*K;h=int(w*1.6);ma=Image.new('L',(w,h),255);z=np.minimum(1,np.minimum(np.arange(w),np.arange(w)[::-1])/(26*K));zz=np.minimum(1,np.minimum(np.arange(h)+1,np.arange(h)[::-1])/(20*K));ma=Image.fromarray((np.outer(zz,z)*255).astype('u1'));R.paste(im.resize((w,h),1),((10+240*i)*K,y+118*K),ma)
        D.text((30*K,y+22*K),'LE ' if q!='creature' else 'LA ',font=F(44),fill=(236,230,226));l=D.textlength('LE ' if q!='creature' else 'LA ',font=F(44));D.text((30*K+l,y+22*K),nom,font=F(44),fill=(214,38,34))
        x0=768*K;D.text((x0,y+34*K),'SÉQUENCE ',font=F(28),fill=(236,230,226));l=D.textlength('SÉQUENCE ',font=F(28));D.text((x0+l,y+34*K),'JUMPSCARE',font=F(28),fill=(214,38,34));l+=D.textlength('JUMPSCARE ',font=F(28));D.text((x0+l,y+38*K),'6 images',font=F(22,'R'),fill=(150,144,142))
        x=x0;h=480*K;t=sum(LARG)
        for i,wl in enumerate(LARG):
            w=int((W-x0-30*K-5*8*K)*wl/t);a=Image.open(f'js/{q}_{i+1}.png').convert('RGBA');fo=Image.new('RGBA',a.size,(4,3,4,255));fo.alpha_composite(a);im=vignette(halo(fo,q));hh=int(im.width*h/w)
            if hh<=im.height:im=im.crop((0,(im.height-hh)//2,im.width,(im.height-hh)//2+hh))
            else:ww=int(im.height*w/h);im=im.crop(((im.width-ww)//2,0,(im.width-ww)//2+ww,im.height))
            poser(im,x,y+92*K,w,h);D.rectangle((x,y+92*K,x+w-1,y+92*K+h-1),outline=(120,92,90),width=K);D.text((x+12*K,y+98*K),str(i+1),font=F(24),fill=(240,236,232));x+=w+8*K
        if k:D.line((0,y,W,y),fill=(64,58,60),width=K)
    R.save(sys.argv[2],quality=90);print(R.size)
