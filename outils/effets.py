# effets.py : les planches animées des particules (seize images de 256, lues par Roblox en Grid4x4) et les bruits du cerf, fabriqués par calcul, donc sans licence à citer. Écrit dans modeles/effets.
# Demande numpy, scipy, Pillow et ffmpeg. Envoi : action « Envoyer les modèles 3D », avec « effets », puis recopier les numéros dans Effets (Config.luau).
import numpy as np,os,subprocess,tempfile
from PIL import Image
from scipy.ndimage import map_coordinates as mc,gaussian_filter as gf,distance_transform_edt as edt
S=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','modeles','effets');R=np.random.default_rng(7);T=256
def planche(nom,L):
    o=np.zeros((1024,1024,4));bord=np.minimum.reduce(np.meshgrid(*[np.minimum(np.arange(T),T-1-np.arange(T))]*2));bord=np.clip(bord/10,0,1) # rien ne touche le bord de sa case, sinon il déborde chez la voisine
    for i,(c,a) in enumerate(L):y,x=i//4*T,i%4*T;o[y:y+T,x:x+T,:3]=c[...,None] if c.ndim==2 else c;o[y:y+T,x:x+T,3]=a*bord
    Image.fromarray((np.clip(o,0,1)*255).astype('u1')).save(f'{S}/{nom}.png',optimize=True)
def fumee(): # un vrai petit fluide : une bouffée part du centre, s'enroule sur elle-même et se dissout
    n=T;Y,X=np.mgrid[0:n,0:n].astype(float);k=np.fft.fftfreq(n)*2*np.pi;KX,KY=np.meshgrid(k,k);K2=KX**2+KY**2;K2[0,0]=1
    r=np.hypot(X-n/2,Y-n*.54);f=gf(R.normal(size=(n,n)),16);f/=np.abs(f).max();h=gf(R.normal(size=(n,n)),8);h/=np.abs(h).max();d=np.zeros((n,n))
    for _ in range(26):a,q,m=R.uniform(0,6.3),R.uniform(0,36),R.uniform(13,25);d=np.maximum(d,np.clip(1.5-np.hypot(X-n/2-np.cos(a)*q,Y-n*.54-np.sin(a)*q*.85)/m,0,1)*R.uniform(.7,1)) # des boules serrées, comme un chou-fleur
    d=np.clip(d+h*.22*(d>.05),0,1);u=(X-n/2)/np.maximum(r,8)*np.exp(-(r/70)**2)*1.5+f*1.5;v=(Y-n*.54)/np.maximum(r,8)*np.exp(-(r/70)**2)*1.2+h*1.5-d*.5;L=[]
    for t in range(16):
        q=gf(d,1.2);gy,gx=np.gradient(gf(d,3.2));lum=np.clip(.80+(gx*.5+gy)*6,.5,1.04)-.16*np.clip(q-.6,0,1);L.append((lum,np.clip(q*1.15,0,1)**1.15*(1-t/17)**.8))
        for _ in range(4):
            w=np.gradient(v,axis=1)-np.gradient(u,axis=0);wy,wx=np.gradient(gf(np.abs(w),1.5));m=np.hypot(wx,wy)+1e-6;u+=.16*wy/m*w;v-=.16*wx/m*w;v-=d*.05
            c=[Y-v,X-u];u,v,d=mc(u,c,order=1),mc(v,c,order=1),mc(d,c,order=1);U,V_=np.fft.fft2(u),np.fft.fft2(v);D=(KX*U+KY*V_)/K2;u,v=np.fft.ifft2(U-KX*D).real*.985,np.fft.ifft2(V_-KY*D).real*.985;d*=.994
    planche('fumee',L)
def sang(): # une éclaboussure : des gouttes et des filets qui partent du centre, s'étirent, se séparent et retombent
    Y,X=np.mgrid[0:T,0:T].astype(float);N=95;a=R.uniform(0,2*np.pi,N);s=R.gamma(1.7,3.0,N)+1;r0=np.clip(R.gamma(2,2.4,N),1.6,12)*np.clip(1.25-s/22,.45,1);L=[]
    for t in range(16):
        q=(t+1)*.95;m=np.zeros((T,T))
        for i in range(N):
            for k in range(4): # un filet : quatre perles de plus en plus petites derrière la goutte
                p=q*(1-.075*k*min(t/5,1.6));e=(1-np.exp(-p*.13))/.13;x=T/2+np.cos(a[i])*s[i]*e;y=T*.47+np.sin(a[i])*s[i]*e*.9+.17*p*p;rr=r0[i]*(1-.2*k)*(1-t/26)
                x0,x1,y0,y1=int(max(x-28,0)),int(min(x+28,T)),int(max(y-28,0)),int(min(y+28,T))
                if x1>x0 and y1>y0:m[y0:y1,x0:x1]+=np.exp(-((X[y0:y1,x0:x1]-x)**2+(Y[y0:y1,x0:x1]-y)**2)/(rr*rr*.75))
        al=np.clip((m-.42)*5,0,1);h=gf(np.minimum(m,1.6),1.4);gy,gx=np.gradient(h);lum=np.clip(.62+(gx*.6+gy)*2.6,.3,.95);lum=np.maximum(lum,np.clip((gx*.7+gy*1.1-.155)*9,0,1)) # un reflet mouillé
        L.append((lum,al*np.clip((17-t)/6,0,1)))
    planche('sang',L)
def debris(): # seize éclats différents : esquilles de bois et miettes de plâtre
    Y,X=np.mgrid[0:T,0:T].astype(float);L=[]
    for i in range(16):
        bois=i%2==0;n=R.integers(5,8);an=np.sort(R.uniform(0,2*np.pi,n));rx,ry=(92,R.uniform(9,20)) if bois else (R.uniform(48,78),R.uniform(38,62));P=np.stack([np.cos(an)*rx*R.uniform(.7,1.1,n),np.sin(an)*ry*R.uniform(.6,1.1,n)],1)
        if bois:P=np.array([[-rx,R.uniform(-4,4)],[-rx*.5,-ry],[rx*.35,-ry*.8],[rx,R.uniform(-6,6)],[rx*.5,ry*.5],[rx*.55,ry],[-rx*.6,ry*.9]])
        x,y=X-T/2,Y-T/2;ins=np.zeros((T,T),bool)
        for a,b in zip(P,np.roll(P,-1,0)):ins^=((a[1]>y)!=(b[1]>y))&(x<(b[0]-a[0])*(y-a[1])/((b[1]-a[1]) or 1e-9)+a[0])
        al=gf(ins.astype(float),1.1);h=np.minimum(edt(ins),9);gy,gx=np.gradient(gf(h,1.5));t=gf(R.normal(size=(T,T)),(1.2,26) if bois else (3,3));t/=t.std();L.append((np.clip(.72+(gx*.5+gy)*.3+t*(.10 if bois else .06),.2,1),al))
    planche('debris',L)
F=44100
def ecrire(nom,s):
    s=s/np.abs(s).max()*.89;s[-900:]*=np.linspace(1,0,900);t=tempfile.mktemp('.raw');(s*32767).astype('<i2').tofile(t);subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(F),'-ac','1','-i',t,'-c:a','libvorbis','-q:a','6',f'{S}/{nom}.ogg'],check=True);os.remove(t)
def bande(s,a,b):f=np.fft.rfft(s);q=np.fft.rfftfreq(len(s),1/F);f*=1/(1+(a/np.maximum(q,1))**6)*1/(1+(q/b)**6);return np.fft.irfft(f,len(s))
def frappe(n,t0,modes,bruit_,lo,hi,dur): # un choc : un claquement de bruit très court, puis ce qui se met à sonner
    s=np.zeros(n);i=int(t0*F);t=np.arange(n-i)/F
    for f,a,d in modes:f*=R.uniform(.96,1.05);s[i:]+=a*np.sin(2*np.pi*f*t*(1+.02*np.exp(-t*60))+R.uniform(0,6))*np.exp(-t/d)*(1-np.exp(-t*3500))
    b=bande(R.normal(size=n-i),lo,hi);s[i:]+=bruit_*b/b.std()*np.exp(-t/dur)*(1-np.exp(-t*5000));return s
def salle(s,g=.16): # quelques murs tout près : le bruit sec d'un studio trahirait la synthèse
    o=s.copy()
    for d,a in((.0071,.5),(.0113,.42),(.0187,.36),(.0291,.27),(.0423,.2),(.0610,.13)):k=int(d*F);o[k:]+=g*a*2*bande(s,120,3200)[:-k]
    return o
def sabot(nom,sol):
    n=int(.62*F);bois=sol=='bois'
    corne=[(R.uniform(560,680),.42,.020),(R.uniform(980,1180),.30,.013),(R.uniform(1750,2100),.13,.007)] if bois else [(R.uniform(1050,1250),.46,.016),(R.uniform(2100,2500),.34,.011),(R.uniform(3700,4300),.16,.006)]
    dalle=[(58,1.05,.075),(96,.95,.090),(171,.62,.065),(263,.40,.045),(412,.24,.030)] if bois else [(64,.70,.045),(140,.34,.030)]
    s=frappe(n,.004,corne+dalle,.30 if bois else .36,250 if bois else 500,3400 if bois else 6500,.006);s+=.55*frappe(n,.004+R.uniform(.011,.019),corne,.22,400,4000,.005) # le sabot est fendu : les deux doigts ne touchent pas ensemble
    s+=.10*frappe(n,.075+R.uniform(0,.02),[],1,900,5200,.030);ecrire(nom,salle(s)) # la corne racle en se posant
def machoire(): # ses dents claquent, sèches et creuses, de plus en plus vite puis s'arrêtent
    n=int(1.15*F);s=np.zeros(n);t=.02;p=.105
    while t<.86:s+=R.uniform(.55,1)*frappe(n,t,[(R.uniform(780,900),.5,.012),(R.uniform(1450,1650),.45,.009),(R.uniform(2600,2950),.3,.006),(R.uniform(330,380),.4,.018)],.25,900,6500,.003);t+=p*R.uniform(.86,1.14);p=max(p*.90,.052)
    ecrire('machoire',salle(s,.2))
def berceuse(): # un air à nous, en la mineur, à trois temps, sur un peigne de boîte à musique : le ressort fatigue, l'air ralentit et se désaccorde à la fin
    D=12.0;n=int((D+.4)*F);s=np.zeros(n);H=lambda m:440*2**((m-69)/12);A=[76,72,76,81,None,79,77,74,77,76,None,None,74,71,74,77,None,76,72,69,72,71,None,None,76,72,76,81,None,84,83,80,76,81,None,None];B=[57,64,69,53,57,65,55,59,65,48,55,64,50,57,65,52,56,64,57,64,69,52,59,68,57,64,69,53,57,65,52,59,68,45,57,64]
    t=.05
    for i,(a,b) in enumerate(zip(A,B)):
        u=t/D;f=2**(-.55*max(u-.72,0)**1.6*4/12)
        for m,g in((a,1.),(b+12,.34)):
            if m is None:continue
            k=int((t+R.uniform(0,.008))*F);x=np.arange(n-k)/F;h=H(m)*f*2**(R.normal(0,3)/1200)
            for q,p,d in((1,1,.85),(2.01,.16,.5),(5.42,.24,.16),(6.28,.10,.10),(11.3,.05,.04)):
                if h*q<16000:s[k:]+=g*p*np.sin(2*np.pi*h*q*x)*np.exp(-x/(d*(440/h)**.35))*(1-np.exp(-x*2500))
            s[k:]+=.05*g*bande(R.normal(size=n-k),2500,9000)*np.exp(-x/.004)
        t+=.262*(1+1.5*max(u-.62,0)**1.4*2)
        if t>D-.3:break
    s+=.006*bande(R.normal(size=n),900,4200)*(1+.7*np.sign(np.sin(2*np.pi*9*np.arange(n)/F))) # le ressort qui grince
    o=salle(s,.3);s=o[:int(D*F)];s[-int(.5*F):]*=np.linspace(1,0,int(.5*F));ecrire('berceuse',s);print('berceuse',round(t,1),'s')
# ---- la voix du cerf : un train d'impulsions (la gorge) et du souffle, passés dans un conduit vocal qui change de forme. Un vrai brame est grave, rauque, et sa hauteur casse.
def gorge(f0,rauque): # f0 : hauteur à chaque échantillon ; `rauque` : 0 à 1, une impulsion sur deux s'affaiblit et le rythme tremble
    n=len(f0);f=f0*(1+.022*rauque*np.interp(np.arange(n),np.arange(0,n,260),R.normal(size=len(np.arange(0,n,260)))));ph=np.cumsum(f)/F;k=np.floor(ph).astype(int);u=ph-k
    amp=(1-.55*rauque*(k%2))*(1+.30*rauque*R.normal(size=k.max()+2)[k]);ouv=np.where(u<.62,np.sin(np.pi*u/.62)**2,0);return np.diff(ouv*amp,prepend=0)*18
def conduit(s,cles): # cles : [(instant 0-1, [(fréquence, largeur, force)…])…] ; le spectre est remodelé tranche par tranche
    from scipy.signal import stft,istft
    q,t,Z=stft(s,F,nperseg=2048,noverlap=1536);t=t/t[-1];c=[x[0] for x in cles];env=np.zeros((len(q),len(t)))
    for j in range(len(cles[0][1])):
        fr,la,fo=(np.interp(t,c,[x[1][j][m] for x in cles]) for m in range(3));env+=fo/(1+((q[:,None]-fr)/la)**2)
    return istft(Z*env,F,nperseg=2048,noverlap=1536)[1][:len(s)]
def cave(s,duree,g): # la maison autour : une traîne longue, sourde
    n=int(duree*F);r=bande(R.normal(size=n)*np.exp(-np.arange(n)/F/(duree/5)),90,2600);r/=np.sqrt((r**2).sum());m=len(s)+n;e=np.fft.irfft(np.fft.rfft(s,m)*np.fft.rfft(r,m),m);return np.concatenate([s,np.zeros(n)])+g*e
courbe=lambda n,t,v:np.interp(np.linspace(0,1,n),t,v)
def hurle(): # il monte, tient, casse, et redescend dans le ventre
    n=int(3.7*F);f0=courbe(n,[0,.10,.26,.52,.60,.80,1],[74,96,186,208,132,112,58]);t=np.arange(n)/F;f0=f0*(1+.018*np.sin(2*np.pi*5.1*t)*courbe(n,[0,.3,1],[0,1,.6]));ra=courbe(n,[0,.2,.5,.6,1],[.9,.45,.55,1,1]);g=gorge(f0,ra)+.55*gorge(f0*.5,ra)
    g*=1-.35*ra*(.5+.5*np.sin(2*np.pi*31*t+2*np.sin(2*np.pi*3.3*t)));b=bande(R.normal(size=n),180,5200);s=g/g.std()+.34*b/b.std()*(.4+.6*ra)
    s=conduit(s,[(0,[(250,70,1),(520,110,.6),(1500,260,.16),(2700,500,.05)]),(.25,[(420,90,1),(860,150,.8),(1900,320,.30),(3100,600,.10)]),(.55,[(480,100,1),(980,170,.85),(2050,340,.32),(3200,600,.11)]),(.75,[(330,90,1),(640,140,.7),(1650,320,.20),(2900,600,.06)]),(1,[(210,70,1),(430,110,.5),(1300,300,.10),(2500,600,.03)])])
    s*=courbe(n,[0,.05,.22,.55,.62,.9,1],[0,.35,.85,1,.75,.42,0]);s=np.tanh(1.7*s/np.abs(s).max());ecrire('hurle',cave(s,2.2,.5));print('hurle')
def rire(): # sept secousses de gorge, de plus en plus lentes et basses ; ce n'est pas un rire d'homme
    n=int(3.0*F);s=np.zeros(n);t=.05
    for i in range(7):
        d=.17+.014*i;m=int(d*F);f=np.linspace(128-9*i,92-7*i,m)*R.uniform(.96,1.05);ra=np.full(m,.75);e=np.sin(np.pi*np.linspace(0,1,m)**.6)**1.3;b=bande(R.normal(size=m),350,5200);x=(gorge(f,ra)+.5*gorge(f*.5,ra));x=x/x.std()+(1.1*np.exp(-np.arange(m)/F/.035)+.25)*b/b.std()
        k=int(t*F);s[k:k+m]+=x*e*(1-.085*i)*R.uniform(.85,1.1);t+=d+.085+.035*i*R.uniform(.7,1.2)
        if t>2.7:break
    k=int(min(t+.05,2.5)*F);m=n-k;b=bande(R.normal(size=m),250,3000);s[k:]+=.5*b/b.std()*np.sin(np.pi*np.linspace(0,1,m))**2 # il reprend son souffle
    s=conduit(s,[(0,[(430,90,1),(1010,150,.8),(2100,330,.30),(3300,600,.10)]),(1,[(340,90,1),(800,150,.65),(1800,330,.20),(3000,600,.06)])]);s=np.tanh(1.5*s/np.abs(s).max());ecrire('rire',cave(s,1.3,.34));print('rire')
def souffle(): # une bête lourde qui respire par le nez : l'air entre, un temps, et sort avec un râle. Se répète sans couture.
    n=int(4.76*F);t=np.linspace(0,1,n);inn=np.interp(t,[0,.02,.16,.30,.37,1],[0,.15,.62,.70,0,0]);ex=np.interp(t,[0,.44,.47,.55,.75,.94,1],[0,0,1,.80,.42,.06,0]);b=bande(R.normal(size=n),120,6000);b/=b.std();x=np.arange(n)/F
    A=conduit(b*inn,[(0,[(420,160,1),(1150,260,.8),(2600,500,.45)]),(.35,[(640,180,1),(1500,300,.9),(3000,600,.5)]),(1,[(640,180,1),(1500,300,.9),(3000,600,.5)])]);gr=gorge(courbe(n,[0,.44,.6,1],[52,58,44,36]),np.ones(n));gr/=gr.std()
    B=conduit(b*ex+.55*gr*ex**1.4*(.6+.4*np.sin(2*np.pi*23*x+1.5*np.sin(2*np.pi*2.1*x))),[(0,[(300,110,1),(780,200,.6),(1900,420,.22)]),(.5,[(300,110,1),(780,200,.6),(1900,420,.22)]),(1,[(210,90,1),(560,170,.4),(1500,400,.10)])]);ecrire('souffle',A/np.abs(A).max()*.55+B/np.abs(B).max());print('souffle')
def voix():hurle();rire();souffle()
def comique(): # les bruits des mises à mort : du caoutchouc, des os de xylophone, un estomac. Rien de mouillé.
    x=lambda d:np.arange(int(d*F))/F
    def glisse(d,f,a):t=x(d);h=np.interp(t/d,np.linspace(0,1,len(f)),f);return np.sin(2*np.pi*np.cumsum(h)/F)*np.interp(t/d,np.linspace(0,1,len(a)),a)
    t=x(.62);h=np.interp(t,[0,.62],[190,720]);cran=np.sin(2*np.pi*np.cumsum(np.interp(t,[0,.62],[14,46]))/F);b=bande(R.normal(size=len(t)),700,5200);s=(np.sin(2*np.pi*np.cumsum(h)/F)*.5+np.sin(4*np.pi*np.cumsum(h)/F)*.3)*(.55+.45*np.sign(cran))+.35*b/b.std()*np.maximum(cran,0);ecrire('etire',salle(s*np.interp(t,[0,.1,.62],[.2,.7,1]))) # un ballon qu'on tord
    n=int(1.5*F);s=np.zeros(n);k=glisse(.075,[240,1150],[1,.9,0]);s[:len(k)]+=2.2*k;s+=frappe(n,.002,[(170,1.2,.05)],.9,300,7000,.006)
    for i in range(9):f=1480*2**(-i*2/12);s+=.75*(1-.05*i)*frappe(n,.10+i*.052+.0025*i*i,[(f,.7,.055),(f*2.76,.35,.022),(f*5.4,.18,.010)],.12,1200,8000,.004)
    ecrire('pop',salle(s,.22)) # le bouchon, puis neuf vertèbres, de plus en plus graves
    s=np.concatenate([glisse(.11,[900,1650,1300],[0,1,.7]),glisse(.16,[1300,2100,900],[.7,1,0])]);s=np.sign(s)*np.abs(s)**.6;ecrire('couic',salle(np.concatenate([s,np.zeros(int(.12*F))]))) # un jouet qu'on presse
    d=1.0;t=x(d);r=np.interp(t,[0,d],[2.6,8]);ph=np.cumsum(r)/F;b=bande(R.normal(size=len(t)),260,2600);ecrire('tourne',b/b.std()*np.maximum(np.sin(2*np.pi*ph),0)**2*np.interp(t,[0,d],[.3,1])) # la fronde
    n=int(1.6*F);s=1.6*frappe(n,.0,[(92,1.3,.07),(180,.6,.05)],1.3,150,3800,.03);t=x(.85);g=np.interp(t,[0,.3,.85],[900,1500,620]);q=np.sin(2*np.pi*np.cumsum(g*(1+.05*np.sin(2*np.pi*23*t)))/F)*np.interp(t,[0,.15,.7,.85],[0,.35,.25,0])*(.6+.4*np.sin(2*np.pi*31*t));k=int(.5*F);s[k:k+len(q)]+=q;ecrire('splat',salle(s)) # contre la vitre, puis il glisse en grinçant
    n=int(1.25*F);s=np.zeros(n)
    for i,(o,a) in enumerate(((0,.8),(.2,.9),(.44,1.3))):k=glisse(.17+.05*i,[520-60*i,210,110-15*i,190],[0,1,.9,0]);j=int(o*F);s[j:j+len(k)]+=a*(k+.4*np.sign(k)*np.abs(k)**2)
    ecrire('gloups',salle(s,.2)) # trois bouchées
    n=int(.95*F);f0=courbe(n,[0,.2,.6,1],[96,118,84,62]);g=gorge(f0,courbe(n,[0,1],[.7,1]));s=conduit(g/g.std(),[(0,[(330,90,1),(760,140,.7),(1900,300,.2)]),(.4,[(620,110,1),(1080,160,.9),(2300,330,.25)]),(1,[(380,90,1),(800,150,.6),(1800,300,.15)])])*courbe(n,[0,.06,.7,1],[0,1,.8,0]);ecrire('rot',salle(s,.25));print('comique')
def froisse(): # des billets qu'on fourre dans sa poche : des craquements de papier, puis la toile
    n=int(.55*F);b=bande(R.normal(size=n),1400,7500);b/=b.std();t=np.arange(n)/F;env=np.zeros(n)
    for k in range(26):i=int(np.clip(R.beta(1.6,3)*.42,0,.42)*F);d=int(R.uniform(.004,.018)*F);env[i:i+d*4]+=R.uniform(.2,1)*np.exp(-np.arange(min(d*4,n-i))/d)
    toile=bande(R.normal(size=n),200,1500);ecrire('froisse',salle(b*env+.35*toile/toile.std()*np.exp(-((t-.36)/.09)**2),.1))
def armes(): # le coup de feu (un claquement, l'air qui s'ouvre, la maison qui répond), l'arc du taser, le jet de l'extincteur
    n=int(1.6*F);t=np.arange(n)/F;b=lambda a,c,d:(lambda z:z/z.std())(bande(R.normal(size=n),a,c))*np.exp(-t/d)*(1-np.exp(-t*9000))
    ecrire('tir',salle(1.4*b(900,9000,.012)+1.1*b(120,1400,.05)+.9*np.sin(2*np.pi*(58*t+9*(1-np.exp(-t*40))/40*6))*np.exp(-t/.09)+.16*b(100,1800,.38),.3))
    n=int(1.1*F);t=np.arange(n)/F;s=np.zeros(n);i=0
    while i<n-400:s[i:i+300]+=R.uniform(.5,1)*bande(R.normal(size=300),1500,11000)*np.exp(-np.arange(300)/60);i+=int(F/R.uniform(24,38))
    ecrire('arc',salle((s/s.std()+.25*np.sign(np.sin(2*np.pi*100*t)))*np.minimum(1,(1.1-t)/.25),.12))
    n=int(1.5*F);t=np.arange(n)/F;s=bande(R.normal(size=n),500,9000);env=np.minimum(1,t/.03)*np.where(t<.75,1,np.exp(-(t-.75)/.16))*(1+.15*np.sin(2*np.pi*17*t));ecrire('jet',salle(s/s.std()*env,.12))
def ascenseur(): # une vieille cabine qui descend : le moteur, le câble, un joint tous les quatre mètres ; elle freine, se pose, la cloche (5,6 s), les portes
    D=5.6;n=int(8.4*F);t=np.arange(n)/F;v=np.clip((D-.3-t)/1.4,0,1);env=np.minimum(1,t/.5)*np.sqrt(v);ph=2*np.pi*np.cumsum(46*(.35+.65*v))/F
    s=env*(.55*np.sin(ph)+.4*np.sin(2*ph+.4*np.sin(2*np.pi*3.1*t))+.2*np.sin(3.02*ph)+.12*np.sin(7*ph))
    b=lambda a,c:(lambda z:z/z.std())(bande(R.normal(size=n),a,c))
    s+=env*(.3*b(40,260)+.07*b(700,2600)*(1+.6*np.sin(2*np.pi*2.2*t)))
    x=0.;d=np.cumsum(v)*13/F
    for k in range(1,18):
        i=int(np.searchsorted(d,k*4))
        if i<n-10 and v[i]>.05:s+=.32*frappe(n,i/F,[(92,.8,.09),(310,.3,.05)],.35,200,2500,.03)
    s+=.12*np.sin(2*np.pi*(410*t-22*t**2/2)+3*np.sin(2*np.pi*5*t))*np.exp(-((t-4.3)/.5)**2) # le frein qui chante
    s+=1.1*frappe(n,D-.3,[(58,1,.22),(131,.6,.12),(420,.25,.06)],.5,80,1800,.07)
    s+=.55*frappe(n,D,[(1318,1,.55),(2637,.45,.3),(3960,.2,.16)],.02,2000,6000,.01)
    g=np.clip((t-D-.05)/.12,0,1)*np.clip((D+1.65-t)/.15,0,1);s+=g*(.22*b(150,900)+.09*b(1500,5000)*(1+.7*np.sign(np.sin(2*np.pi*17*t))))
    s+=.8*frappe(n,D+1.65,[(74,1,.16),(205,.5,.09)],.4,100,2200,.05);ecrire('ascenseur',salle(s,.22))
if __name__=='__main__':
    import sys
    if sys.argv[1:]==['ascenseur']:ascenseur();sys.exit()
    if sys.argv[1:]==['armes']:armes();sys.exit()
    if sys.argv[1:]==['froisse']:froisse();sys.exit()
    if sys.argv[1:]==['voix']:voix();sys.exit()
    if sys.argv[1:]==['comique']:comique();sys.exit()
    os.makedirs(S,exist_ok=True);fumee();sang();debris();[sabot(f'sabot_bois{i}','bois') for i in(1,2,3)];[sabot(f'sabot_pierre{i}','pierre') for i in(1,2)];machoire();berceuse();voix()
