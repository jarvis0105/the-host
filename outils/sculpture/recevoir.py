# recevoir.py <dossier des .glb à squelette> [cerf bouffon creature] : les chasseurs rendus par l'autre session du créateur, remis à la façon du jeu.
# Le jeu articule des morceaux rigides (C.sculpter) : le squelette et ses poids s'en vont, les morceaux gardent leur place. Les globes des yeux aussi : le jeu dessine les siens sur RepOeilD/G, qui clignent.
import bpy,sys,os,json,math
from mathutils import Matrix,Vector
import numpy as np
ICI=os.path.dirname(os.path.abspath(__file__));sys.path.append(ICI);import endroit
M=os.path.join(ICI,'..','..','modeles','monstres');NOMS=dict(EarLeft='OreilleG',EarRight='OreilleD')
for q in sys.argv[2:] or ['cerf','bouffon','creature']:
    bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=os.path.join(sys.argv[1],q+'.glb'));R=[];oe={}
    for o in list(bpy.data.objects):
        if o.type!='MESH' or o.name in('EyeLeft','EyeRight') or not len(o.data.polygons) or o.name.startswith('Ico'):bpy.data.objects.remove(o);continue
        mw=o.matrix_world.copy();o.parent=None
        for m in list(o.modifiers):o.modifiers.remove(m)
        o.vertex_groups.clear();o.data.transform(mw);o.matrix_world.identity();n=NOMS.get(o.name,o.name);o.name=o.data.name=n
        if q=='bouffon' and (n in('Head','Quart','Mi','Trois','Cri') or n.startswith('RepOeil')): # le masque regardait un peu de côté : bien en face, pour le jumpscare
            p=Vector((.144,.74,3.04));o.data.transform(Matrix.Translation(p)@Matrix.Rotation(math.radians(12),4,'Z')@Matrix.Rotation(math.radians(-9),4,'Y')@Matrix.Translation(-p))
        P=np.array([v.co for v in o.data.vertices]);J=np.stack([P[:,0],P[:,2],-P[:,1]],1);a,b=J.min(0),J.max(0);R.append(dict(n=n,t=(b-a).tolist(),c=((a+b)/2).tolist(),tri=sum(len(p.vertices)-2 for p in o.data.polygons)))
        if n.startswith('RepOeil'):oe[n[-1]]=((a+b)/2).tolist()
    if q=='bouffon': # deux yeux à la même hauteur, et rien qui brille au fond : du vide (demande du créateur)
        h=(oe['D'][1]+oe['G'][1])/2
        for c in'DG':
            r=bpy.data.objects['RepOeil'+c];r.data.transform(Matrix.Translation((0,0,h-oe[c][1])));oe[c][1]=h;next(x for x in R if x['n']=='RepOeil'+c)['c'][1]=h
        t=bpy.data.objects['Head'];im=[x.image for x in t.data.materials[0].node_tree.nodes if x.type=='TEX_IMAGE' and x.image.colorspace_settings.name=='sRGB'][0];W,H_=im.size;px=np.array(im.pixels[:],'f4').reshape(H_,W,4);uv=t.data.uv_layers.active.data;nb=0
        for f in t.data.polygons:
            c=f.center
            if c.y>.9 and min(math.hypot(c.x-oe[k][0],(c.z-h)*.85) for k in'DG')<.034:
                U=np.array([[uv[l].uv.x*W,uv[l].uv.y*H_] for l in f.loop_indices]);x0,y0=np.floor(U.min(0)).astype(int)-1;x1,y1=np.ceil(U.max(0)).astype(int)+1;X,Y=np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5);A_,B_,C_=U[:3];d=(B_[1]-C_[1])*(A_[0]-C_[0])+(C_[0]-B_[0])*(A_[1]-C_[1])
                if abs(d)<1e-9:continue
                u=((B_[1]-C_[1])*(X-C_[0])+(C_[0]-B_[0])*(Y-C_[1]))/d;v=((C_[1]-A_[1])*(X-C_[0])+(A_[0]-C_[0])*(Y-C_[1]))/d;m=(u>-.15)&(v>-.15)&(u+v<1.15);px[Y[m].astype(int)%H_,X[m].astype(int)%W,:3]=.004;nb+=1
        im.pixels.foreach_set(px.ravel());im.update();im.pack();print('RECU orbites noircies',nb)
    f=os.path.join(M,q);j=json.load(open(f+'.json'));j['pieces']=sorted(R,key=lambda r:r['n']);j['yeux']=[oe['D'],oe['G']];json.dump(j,open(f+'.json','w'))
    bpy.ops.export_scene.gltf(filepath=f+'.glb',export_format='GLB',export_yup=True,export_image_format='JPEG',export_jpeg_quality=90,export_animations=False,export_skins=False)
    print('RECU',q,len(R),'morceaux',sum(r['tri'] for r in R if r['n'][:3]!='Rep'),'triangles',round(os.path.getsize(f+'.glb')/1e6,1),'Mo','retournés',endroit.retourner(f+'.glb'))
