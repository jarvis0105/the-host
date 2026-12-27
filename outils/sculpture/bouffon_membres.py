# bouffon_membres.py <entrée.glb> <sortie.glb> [bouffon|bouffon_nuit|bouffon_or] : refait les avant-bras, les mains et les jambes du Bouffon.
# Tout le reste (têtes, masque, grelots, buste, collerette, poulaines, marotte) est gardé tel quel. Pour un skin : peaux.py d'abord, puis ce script sur son résultat.
import bpy,sys,os,json,math,numpy as np
from multiprocessing import Pool
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI)
_a=sys.argv;sys.argv=[_a[0]]
import cerf_nocturne as N,endroit
sys.argv=_a
from cerf_nocturne import V,F,ss,nor,cap,ell,uni,tub,bruit,mel,ble,corde
le=lambda a,b,t:a*(1-t)+b*t
# les articulations du jeu (STATURES.bouffon)
J=dict(G=(V(-.799,1.379,-.751),V(-.88,.223,-.82),V(-.184,.713,-.295),V(-.322,-.818,-.295),V(-.373,-2.876,-.274)),D=(V(.789,1.454,-.335),V(.861,.41,-.436),V(.277,.713,-.148),V(.404,-.707,-.148),V(.478,-2.729,-.131)))
def plis(P,a,b,g): # le tissu se tasse près des articulations
    d=nor(b-a);t=(P-a)@d;l=np.linalg.norm(b-a);e=nor(np.cross(d,V(0,0,1)));an=np.arctan2((P-a)@np.cross(d,e),(P-a)@e);n=bruit(np.stack([np.sin(an)*1.3,t*7+.8*np.sin(an+g),np.cos(an)*1.3],1),g)
    return (.022*np.abs(n)-.006)*(.35+.65*np.maximum(ss(.35,.0,t/l),ss(.68,1.,t/l)))+.006*bruit(P*6,g+1)
def manche(P,c):
    a,b=J[c][:2];g=10 if c=='G' else 20;d=nor(b-a);m=tub(P,[a-d*.10,a+d*.10,le(a,b,.30),le(a,b,.75),b-d*.02],[.150,.152,.128,.090,.082],.06);m=uni(.05,m,ell(P,a+V(0,0,.09),(.10,.12,.09)));return m-plis(P,a,b,g)
def manchette(P,c): # un cornet de tissu déchiqueté, ouvert sur la main
    a,b=J[c][:2];d=nor(b-a);e=nor(np.cross(d,V(0,0,1)));f=np.cross(d,e);t=(P-b)@d+.20;x,y=(P-b)@e,(P-b)@f;an=np.arctan2(y,x);r=np.sqrt(x*x+y*y);R=.088+.40*np.clip(t,0,1)**1.35+.012*np.sin(an*12);bord=.24+.16*np.abs(np.cos(an*3+(1 if c=='G' else 2)))**1.2+.03*bruit(np.stack([np.cos(an)*3,np.sin(an)*3,0*an],1),33);return np.maximum(np.maximum(np.abs(r-R)*.8-.016,t-bord),-t)
def grelots(P,c):
    a,b=J[c][:2];d=nor(b-a);e=nor(np.cross(d,V(0,0,1)));f=np.cross(d,e);m=np.full(len(P),9.,F)
    for i in range(6):
        an=(i*math.pi-(1 if c=='G' else 2))/3;t=.40
        if i in((1,4) if c=='G' else (2,)):continue # il en a perdu
        R=.088+.40*t**1.35;q=b+d*(t-.20+.03)+(e*math.cos(an)+f*math.sin(an))*R;m=np.minimum(m,np.linalg.norm(P-q,axis=1)-.046);m=np.maximum(m,-(np.maximum(np.abs((P-q)@e)-.006,np.abs((P-q)@d-.035)-.03)))
    return m
def doigt(P,p,r): # gant trop long : la phalange, puis un bout de tissu effilé
    m=None
    for i in range(len(p)-1):k=cap(P,p[i],p[i+1],r[i],r[i+1]);m=k if m is None else uni(.012,m,k)
    return uni(.020,m,*[ell(P,p[i],(r[i]*1.16,)*3) for i in range(1,len(p)-1)])
AX,CE=V(.02,-.035,1.),V(.885,.205,-.56) # le manche de la marotte, au milieu de la main droite
def gantD(P): # refermé sur le manche
    b=J['D'][1];ax=nor(AX);m=uni(.05,cap(P,b+V(0,.06,.0),b+V(.01,-.04,-.05),.066,.074),ell(P,le(b,CE,.62)+V(.055,.02,.0),(.060,.135,.165)))
    for i,z in enumerate((-.135,-.045,.045,.130)):
        o=CE+ax*z;R=.098;p=[b+V(.045,-.05,-.05+z*.7)]+[o+V(math.cos(t)*(R+k),math.sin(t)*(R+k),0) for t,k in((.45,.030),(-.75,.020),(-2.0,.012),(-3.3,.018),(-4.15,.055))];r=.040-.003*abs(i-1);m=uni(.016,m,doigt(P,p,[r*1.05,r*1.06,r,r*.94,r*.72,r*.16]))
    p=[b+V(-.03,-.04,-.10),CE+ax*-.17+V(-.10,.05,0),CE+ax*-.16+V(-.055,-.09,0),CE+ax*-.12+V(.05,-.135,0),CE+ax*-.08+V(.13,-.10,0)];return uni(.03,m,doigt(P,p,[.046,.043,.038,.026,.008]))-.004*bruit(P*13,41)
def gantG(P): # ouvert, des doigts deux fois trop longs
    b=J['G'][1];q=P-b;q=np.stack([-q[:,0],q[:,1],-q[:,2]],1);m=uni(.05,cap(q,(0,.08,0),(0,-.10,0),.064,.066),ell(q,(0,-.27,0),(.066,.25,.175)))
    for i,(z,l,ec) in enumerate(((.125,1.02,.13),(.042,1.20,.03),(-.045,1.12,-.06),(-.125,.90,-.17))):
        p=[V(0,-.12,z*.55),V(0,-.46+.03*abs(i-1.2),z)];an=0
        for k,pl in((.40,.10+.04*i),(.31,.26),(.17,.24),(.12,.10)):an+=pl;h=math.cos(an);p.append(p[-1]+V(-math.sin(an),-h*math.cos(ec),h*math.sin(ec))*l*k)
        m=uni(.026,m,doigt(q,p,[.040,.044,.037,.032,.022,.005]))
    m=uni(.04,m,doigt(q,[V(0,-.10,.10),V(-.03,-.28,.24),V(-.07,-.50,.37),V(-.13,-.66,.42),V(-.18,-.76,.43)],[.046,.044,.036,.024,.006]));return m-.004*bruit(P*13,41)
def cuisse(P,c):
    h,g=J[c][2:4];s=1 if c=='D' else -1;m=tub(P,[h+V(0,.16,0),h,le(h,g,.35),le(h,g,.80),g],[.19,.205,.168,.118,.122],.08);m=uni(.07,m,ell(P,le(h,g,.33)+V(.03*s,0,-.06),(.13,.42,.12)));return uni(.05,m,ell(P,g+V(0,.02,-.05),(.105,.13,.105)))-plis(P,h,g,50 if s>0 else 60)
def tibia(P,c):
    g,p=J[c][3:5];s=1 if c=='D' else -1;m=tub(P,[g,le(g,p,.10),le(g,p,.55),le(g,p,.92),p+V(0,-.04,0)],[.120,.104,.082,.064,.080],.07);m=uni(.06,m,ell(P,g+V(0,.0,-.05),(.105,.12,.105)),ell(P,le(g,p,.24)+V(.02*s,0,.075),(.085,.34,.085)));return m-plis(P,g,p,70 if s>0 else 80)
def bras(P,c):return np.minimum(np.minimum(manche(P,c),manchette(P,c)),grelots(P,c))
N.CHAMPS.update(bras=bras,gantD=gantD,gantG=gantG,cuisse=cuisse,tibia=tibia)
def autour(c,i,j,m):a,b=J[c][i],J[c][j];return np.minimum(a,b)-m,np.maximum(a,b)+m
L=[]
for c,S in(('G','Left'),('D','Right')):
    b=J[c][1];L+=[(S+'LowerArm',('bras',c),*autour(c,0,1,.42),.0095,2600),(S+'Hand',('gant'+c,),*((b+V(-.45,-1.85,-.75),b+V(.75,.22,.45)) if c=='G' else (CE+V(-.30,-.30,-.32),CE+V(.30,.42,.40))),.0085,2300),(S+'UpperLeg',('cuisse',c),*autour(c,2,3,.30),.0125,1300),(S+'LowerLeg',('tibia',c),*autour(c,3,4,.24),.0125,1200)]
h2=lambda h:np.array([(int(h[i:i+2],16)/255)**2.2 for i in(0,2,4)],F)
PAL={'bouffon':('5c2622','211917','c4b9a3','8d6a38'),'bouffon_nuit':('23407c','15182a','d8dbe6','c9ccd6'),'bouffon_or':('b8882a','2a1f12','f0e6cf','b3202a')}
def tisse(p,a,b,n,k): # l'habit d'Arlequin : des losanges cousus ; rend la case (0 ou 1) et la distance à la couture
    d=nor(b-a);e=nor(np.cross(d,V(0,0,1)));q=p-a;an=np.arctan2(q@np.cross(d,e),q@e)/(2*np.pi)*n;t=q@d*k+.10*bruit(p*2.5,90);u,w=an+t,an-t;return (np.floor(u)+np.floor(w))%2,np.minimum(np.abs(u-np.round(u)),np.abs(w-np.round(w)))/k,(u+w)*k
def peindre(p,f,o1,o2,pal):
    et,so,os,ore=map(h2,PAL[pal]);n=len(p);b1,b2,b3=bruit(p*2.3,91),bruit(p*8,92),bruit(p*30,93);k=f[0];crasse=ss(-.35,.65,b1+.45*b2)
    if k[:4]=='gant':
        c=np.tile(os,(n,1))*(1+.08*b2+.06*b3)[:,None];c=mel(c,os*V(.36,.28,.20),.72*crasse);y=J[k[4]][1][1]-p[:,1];lo=y/(1.75 if k[4]=='G' else .40);c=mel(c,(.055,.036,.026),.70*ss(.62,1.,lo+.12*b2));c=mel(c,(.03,.02,.016),.85*ss(.05,.7,o2));ro=np.full(n,.86);tr=0*o1;return c,ro,'gant'
    c_=f[1];i=0 if k=='bras' else 2 if k=='cuisse' else 3;a,b=J[c_][i],J[c_][i+1];ca,cou,le_=tisse(p,a,b,3,(2.5 if i else 2.9));c=np.where(ca[:,None]>.5,et[None],so[None]*1.0);tr=np.sin((p[:,0]+p[:,1])*210)*np.sin((p[:,1]-p[:,2])*210)
    c=c*(1+.10*tr+.16*b2)[:,None];c=mel(c,c*.28+V(.006,.005,.004),.78*crasse);c=mel(c,(.022,.017,.013),.6*ss(.15,.55,bruit(p*V(4,1.6,4),96)));c=mel(c,et*.45+so*.5+V(.03,.028,.022),.35*ss(.2,.7,bruit(p*V(5,2,5),94))) # délavé
    c=mel(c,so*.35,.8*ss(.016,.004,cou));c=mel(c,os*.45,.75*ss(.0075,.004,cou)*(np.sin(le_*110)>.1)) # la couture, ses points
    c=mel(c,(.012,.008,.007),.80*ss(.05,.75,o2));ro=np.full(n,.88)
    if k=='bras':
        x=manchette(p,c_);g=grelots(p,c_);s=manche(p,c_);mc=(x<s);c[mc]=mel(np.tile(et*.62,(mc.sum(),1))*(1+.10*tr[mc]+.2*b2[mc])[:,None],so*.5,.7*np.clip(crasse[mc]+ss(.0,.6,o2[mc])*.6,0,1));gg=g<np.minimum(x,s);c[gg]=(ore*(1+.3*b2[gg])[:,None])*np.clip(1-.7*o2[gg],.2,1)[:,None];ro[gg]=.38
    return c,ro,k
def h_(p,gant):return .0011*np.sin((p[:,0]+p[:,1])*230)*np.sin((p[:,1]-p[:,2])*230)+.0022*bruit(p*22,95)+(.0016*bruit(p*V(60,12,60),96))
if __name__=='__main__':
    E,S=sys.argv[1:3];pal=sys.argv[3] if len(sys.argv)>3 else 'bouffon';bpy.ops.wm.read_factory_settings(use_empty=True);T=1536;f='/tmp/_bouffon.glb'
    with Pool(4) as po:
        A=[]
        for nom,ch,lo,hi,pas,tri in L:
            v,t=N.tirer(ch,lo,hi,pas,po);v,t=N.maigrir(*(v,t),tri);d,nn=N.grad(po,ch,v,.010);g=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
            if (g*nn[t[:,0]]).sum()<0:t=t[:,::-1]
            A.append(dict(nom=nom,v=v,t=t,n=nn,f=ch))
        uv=N.deplier(A,.0025);fa,B=N.etaler(uv,T);im=np.full((T,T,3),.05,F);ru=np.full((T,T),.85,F);rel=np.zeros((T,T,3),F)+V(.5,.5,1);i0=0
        for a in A:
            nt=len(a['t']);m=(fa>=i0)&(fa<i0+nt);fi=fa[m]-i0;w=B[m][:,:,None];x=(a['v'][a['t']][fi]*w).sum(1);nl=nor((a['n'][a['t']][fi]*w).sum(1));d,n2=N.grad(po,a['f'],x,.006);x=x-nl*np.clip(d,-.015,.015)[:,None];k=(n2*nl).sum(1)<.25;n2[k]=nl[k]
            o1=1-N.par(po,a['f'],x+n2*.015)/.015;o2=1-N.par(po,a['f'],x+n2*.07)/.07;e=.003;H=np.stack([h_(x+V(*q)*e,0)-h_(x-V(*q)*e,0) for q in np.eye(3)],1)/(2*e);n2=nor(n2-(H-(H*n2).sum(1)[:,None]*n2));c,r,_=peindre(x,a['f'],np.clip(o1*2,-1,1),np.clip(o2*1.3,-1,1),pal);a['u']=uv[i0:i0+nt];im[m]=np.clip(c,0,1)**(1/2.2);ru[m]=np.clip(r,.1,1);rel[m]=N.tangente(a,fi,nl,n2);i0+=nt
    im,rel,ru=(N.boucher(x,fa) for x in(im,rel,ru))
    bpy.ops.import_scene.gltf(filepath=E);faits={a['nom'] for a in A}
    for o in list(bpy.data.objects):
        if o.name in faits:bpy.data.objects.remove(o)
    def tx(n,a,lin=False):i=bpy.data.images.new(n,T,T);i.colorspace_settings.name='Non-Color' if lin else 'sRGB';i.pixels.foreach_set(np.concatenate([np.clip(a,0,1),np.ones((T,T,1))],2).astype(F).ravel());i.file_format='JPEG';i.pack();return i
    M=bpy.data.materials.new('Bouffon_membres');M.use_nodes=True;t=M.node_tree;b=t.nodes['Principled BSDF'];q=lambda i:(lambda n:(setattr(n,'image',i),n.outputs[0])[1])(t.nodes.new('ShaderNodeTexImage'));t.links.new(q(tx('bouffon_membres',im)),b.inputs['Base Color']);n=t.nodes.new('ShaderNodeNormalMap');t.links.new(q(tx('bouffon_membres_r',rel,1)),n.inputs['Color']);t.links.new(n.outputs[0],b.inputs['Normal']);s=t.nodes.new('ShaderNodeSeparateColor');t.links.new(q(tx('bouffon_membres_m',np.stack([0*ru,ru,0*ru],-1),1)),s.inputs[0]);t.links.new(s.outputs[1],b.inputs['Roughness'])
    for a in A:
        e=bpy.data.meshes.new(a['nom']);e.from_pydata(ble(a['v']).tolist(),[],a['t'].tolist());e.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(a['u'],F).ravel());e.polygons.foreach_set('use_smooth',[True]*len(a['t']));e.normals_split_custom_set_from_vertices(ble(a['n']).tolist());e.materials.append(M);bpy.context.scene.collection.objects.link(bpy.data.objects.new(a['nom'],e))
    bpy.ops.export_scene.gltf(filepath=S,export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False)
    K=json.load(open(E[:-3]+'json'));K['pieces']=[p for p in K['pieces'] if p['n'] not in faits]+[dict(n=a['nom'],t=np.ptp(a['v'],0).tolist(),c=((a['v'].min(0)+a['v'].max(0))/2).tolist(),tri=len(a['t'])) for a in A];K['pieces'].sort(key=lambda r:r['n']);json.dump(K,open(S[:-3]+'json','w'));print('retournés',endroit.retourner(S));N.dit(S,'triangles',sum(p['tri'] for p in K['pieces']),os.path.getsize(S)//1024,'Ko')
