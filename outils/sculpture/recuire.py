# recuire.py : deux textures neuves pour un modèle Meshy réduit (une pour la tête, une pour le corps), couleur et relief recopiés depuis le modèle entier.
import bpy,numpy as np,math
TAILLE=2048
def recuire(source,n,MO,REPOS,OUT,relief=None,poil=True):  # `relief` : l'image de relief du modèle entier ; `poil` : le pelage et la mâchoire du cerf
    bpy.ops.wm.open_mainfile(filepath=source);S=bpy.context.scene;h=bpy.data.objects[n]
    for x in list(bpy.data.objects):
        if x is not h:bpy.data.objects.remove(x)
    h.hide_render=False;h.data.shade_smooth();im=bpy.data.images.load(OUT+'/%s_meshy_tex.png'%n)
    m=bpy.data.materials.new('src');m.use_nodes=True;t=m.node_tree;t.nodes.clear();a=t.nodes.new('ShaderNodeTexImage');a.image=im;e=t.nodes.new('ShaderNodeEmission');o=t.nodes.new('ShaderNodeOutputMaterial');t.links.new(a.outputs[0],e.inputs[0]);t.links.new(e.outputs[0],o.inputs[0]);h.data.materials.clear();h.data.materials.append(m)
    if relief:
        r=bpy.data.materials.new('rel');r.use_nodes=True;t=r.node_tree;a=t.nodes.new('ShaderNodeTexImage');a.image=bpy.data.images.load(relief);a.image.colorspace_settings.name='Non-Color';q=t.nodes.new('ShaderNodeNormalMap');t.links.new(a.outputs[0],q.inputs['Color']);t.links.new(q.outputs[0],t.nodes['Principled BSDF'].inputs['Normal'])
    S.render.engine='CYCLES';S.cycles.samples=4;S.cycles.use_denoising=False;S.view_settings.view_transform='Standard';UVN={}
    for atlas,noms in(('tete',['Head']),('corps',[k for k in REPOS if k!='Head'])):
        V,N,F,ou,d=[],[],[],{},0;nf=0
        for k in noms:
            v,nn,c=REPOS[k];f=next(x[4] for x in MO if x[0]==k)[:c];V.append(v);N.append(nn);F.append(f+d);ou[k]=(nf,c);d+=len(v);nf+=c
        V,N,F=map(np.concatenate,(V,N,F));me=bpy.data.meshes.new(atlas);me.from_pydata(V.tolist(),[],F.tolist());b=bpy.data.objects.new(atlas,me);S.collection.objects.link(b);me.shade_smooth();me.normals_split_custom_set(N[F].reshape(-1,3).tolist())
        for x in bpy.context.selected_objects:x.select_set(False)
        b.select_set(True);bpy.context.view_layer.objects.active=b;me.uv_layers.new(name='UVMap')
        bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(62),island_margin=.002,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
        uv=np.empty(len(me.loops)*2,'f4');me.uv_layers[0].data.foreach_get('uv',uv);uv=uv.reshape(-1,3,2)
        if atlas=='tete' and poil:  # la ramure se contente de moitié moins de place : tout va au visage
            z=V[F].mean(1);ram=(z[:,2]>.60)&((abs(z[:,0]-.075)>.135)|(z[:,2]>.70));uv[ram]*=.5
        elif 'Arme' in ou:
            uv[ou['Arme'][0]:sum(ou['Arme'])]*=.8
        me.uv_layers[0].data.foreach_set('uv',uv.ravel());bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.select_all(action='SELECT');bpy.ops.uv.pack_islands(margin=.003,rotate=True,scale=True,shape_method='CONCAVE');bpy.ops.object.mode_set(mode='OBJECT')
        me.uv_layers[0].data.foreach_get('uv',u:=np.empty(len(me.loops)*2,'f4'));uv=u.reshape(-1,3,2);uv=(uv-uv.min((0,1)))/max((uv.max((0,1))-uv.min((0,1))).max(),1e-6)*.984+.002;me.uv_layers[0].data.foreach_set('uv',uv.ravel())
        q=bpy.data.materials.new('b');q.use_nodes=True;me.materials.append(q);h.select_set(True);bpy.context.view_layer.objects.active=b
        for suf,ty in(('','EMIT'),('_r','NORMAL')):
            g=bpy.data.images.new(atlas+suf,TAILLE,TAILLE,alpha=False);g.colorspace_settings.name='Non-Color' if suf else 'sRGB';x=q.node_tree.nodes.new('ShaderNodeTexImage');x.image=g;q.node_tree.nodes.active=x
            h.data.materials[0]=r if suf and relief else m;bpy.ops.object.bake(type=ty,use_selected_to_active=True,cage_extrusion=.012 if poil else .004,max_ray_distance=.035 if poil else .012,margin=10,normal_space='TANGENT');g.filepath_raw=OUT+'/%s_%s%s.png'%(n,atlas,suf);g.file_format='PNG';g.save()
            from PIL import Image;p=Image.open(g.filepath_raw).convert('RGB');p.paste((128,128,255) if suf else (30,20,17),(TAILLE-24,0,TAILLE,24));p.save(g.filepath_raw)
        h.select_set(False)
        if atlas=='tete' and poil:
            os_=lambda p:(p[...,2]>.60)&((abs(p[...,0]-.075)>.13)|(p[...,2]>.66));nez=lambda p:(p[...,1]<-.265);f=OUT+'/%s_tete'%n;pos=places(b,TAILLE)
            def meches(p):t=np.clip((p[:,1]+.03)/.10,0,1)*np.clip((.56-p[:,2])/.08,0,1);return poils(p,(0,1,.22),620)*(1-t)+poils(p,(0,.25,-1),560)*t
            a,r=pelage(f+'.png',f+'_r.png',pos,meches,lambda c,p:brun(c)&~os_(p)&~nez(p));a.save(f+'.png');r.save(f+'_r.png')
        for k,(i,c) in ou.items():UVN[k]=uv[i:i+c]
    bpy.ops.wm.read_factory_settings(use_empty=True);R=[]
    for k in('Quart','Mi','Trois','Cri') if not poil else ():UVN[k]=UVN['Head']  # le même visage, étiré
    if not poil:
        for k,Vk,Nk,Uk,Fk,m in MO:
            U=np.full((len(Fk),3,2),(1-8/TAILLE,1-8/TAILLE),'f4');U[:len(UVN[k])]=UVN[k];R.append((k,Vk,Nk,U,Fk,2 if len(UVN[k])==len(UVN['Head']) and k in('Head','Quart','Mi','Trois','Cri') else 0))
        return R
    k,Vk,Nk,Uk,Fk,m=next(x for x in MO if x[0]=='Machoire');me=bpy.data.meshes.new('g');me.from_pydata(Vk.tolist(),[],Fk.tolist());me.uv_layers.new(name='UVMap').data.foreach_set('uv',np.asarray(Uk,'f4').ravel());b=bpy.data.objects.new('g',me);bpy.context.scene.collection.objects.link(b)
    pos=places(b,TAILLE);long=np.linalg.svd((Vk-Vk.mean(0))[::7],full_matrices=False)[2][0];e=7.83/1.898;ok=abs(pos).sum(-1)>1e-6
    a,r=pelage('meshy_tex.png','cerf_nor.png',np.where(ok[...,None],pos/e,0),lambda p:poils(p,long,520)*.8,lambda c,p:brun(c),lisse=26,force=.2,creux=1);a.save(OUT+'/%s_gueule.png'%n);r.save(OUT+'/%s_gueule_r.png'%n)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    for k,Vk,Nk,Uk,Fk,m in MO:
        if k in UVN:
            U=np.full((len(Fk),3,2),(1-8/TAILLE,1-8/TAILLE),'f4');U[:len(UVN[k])]=UVN[k];Uk=U;m=2 if k=='Head' else 0  # les bouchons : un seul point sombre et mat
        R.append((k,Vk,Nk,Uk,Fk,m))
    return R
def bruit(p,g=0):  # bruit de valeurs lissé en 3D, de -1 à 1
    i=np.floor(p).astype(np.int64);f=(p-i).astype('f4');f=f*f*(3-2*f);r=0
    for c in range(8):
        d=np.array([c&1,c>>1&1,c>>2]);q=i+d;h=(q[:,0]*73856093^q[:,1]*19349663^q[:,2]*83492791^g*2654435)&0xffffffff;h=((h^h>>13)*1274126177)&0xffffffff;h=(h^h>>16)&0xffff
        w=np.prod(np.where(d,f,1-f),1);r=r+w*(h/32767.5-1)
    return r.astype('f4')
def poils(P,sens,fin):  # de longues mèches fines dans le sens `sens`
    d=np.array(sens,float);d/=np.linalg.norm(d);a=np.cross(d,(1,0,0) if abs(d[0])<.8 else (0,0,1));a/=np.linalg.norm(a);b=np.cross(d,a);t,u,v=P@d,P@a,P@b
    on=bruit(np.stack([t*30,u*30,v*30],1),9)*.0035;u=u+on  # elles ondulent un peu
    q=lambda e,l,g:bruit(np.stack([t*l,u*e,v*e],1),g)
    return .5*q(fin,46,1)+.35*q(fin*.45,24,2)+.3*q(fin*.16,14,3)
def places(b,taille):  # la place de chaque point de la texture sur le modèle
    S=bpy.context.scene;S.render.engine='CYCLES';S.cycles.samples=1;m=bpy.data.materials.new('p');m.use_nodes=True;t=m.node_tree;t.nodes.clear();g=t.nodes.new('ShaderNodeNewGeometry');e=t.nodes.new('ShaderNodeEmission');o=t.nodes.new('ShaderNodeOutputMaterial')
    t.links.new(g.outputs['Position'],e.inputs[0]);t.links.new(e.outputs[0],o.inputs[0]);i=bpy.data.images.new('pos',taille,taille,alpha=True,float_buffer=True);i.colorspace_settings.name='Non-Color';i.generated_color=(9,9,9,0);x=t.nodes.new('ShaderNodeTexImage');x.image=i;t.nodes.active=x
    b.data.materials.clear();b.data.materials.append(m)
    for y in bpy.context.selected_objects:y.select_set(False)
    b.select_set(True);bpy.context.view_layer.objects.active=b;bpy.ops.object.bake(type='EMIT',margin=4,use_selected_to_active=False);a=np.array(i.pixels[:],'f4').reshape(taille,taille,4)[::-1];return a[...,:3]
def pelage(couleur,relief,pos,melange,masque,lisse=0,force=.32,creux=1.5):
    from PIL import Image;from scipy.ndimage import gaussian_filter as G
    T=pos.shape[0];lire=lambda f:np.asarray(Image.open(f).convert('RGB').resize((T,T),Image.LANCZOS)).astype('f4')/255
    c,n=lire(couleur),lire(relief);k=(abs(pos).max(-1)<8);k&=abs(pos).sum(-1)>1e-6;M=masque(c,pos)*k;M=G(M.astype('f4'),2.5)*k
    if lisse:
        w=G((M>.5).astype('f4'),lisse)+1e-4;c=np.where((M>.5)[...,None],np.stack([G(c[...,j]*(M>.5),lisse)/w for j in range(3)],-1),c)
    i=M>.02;h=np.zeros((T,T),'f4');h[i]=melange(pos[i])
    c=c*(1+force*M*h)[...,None]*(1-.05*M)[...,None]
    gy,gx=np.gradient(h);x=n*2-1;x[...,0]-=np.clip(gx*creux,-.6,.6)*M;x[...,1]+=np.clip(gy*creux,-.6,.6)*M;x/=np.linalg.norm(x,axis=-1,keepdims=True)+1e-6
    f=lambda a:Image.fromarray((np.clip(a,0,1)*255+.5).astype('u1'));return f(c),f(x*.5+.5)
def brun(c):  # la fourrure : ni l'os, ni la chair, ni la truffe
    r,v,b=c[...,0],c[...,1],c[...,2];l=c.mean(-1);return (r-v<.13*(.4+l)*1.6)&(r>b+.008)&(l<.52)
