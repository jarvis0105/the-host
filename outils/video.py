# Images d'une séquence animée (Cycles) : python video.py film|couloir dossier début fin pas [échelle] [échantillons]. Reprend là où il s'était arrêté.
import sys,json,os
D=os.path.dirname(os.path.abspath(__file__));q,dos,i0,i1,pas=sys.argv[1],sys.argv[2],*map(int,sys.argv[3:6]);ech=float(sys.argv[6]) if len(sys.argv)>6 else .5;n=int(sys.argv[7]) if len(sys.argv)>7 else 8
IM=json.load(open(D+f'/video_{q}.json'));film=q=='film'
sc={'fichiers':['video_vide.json'] if film else ['maison.json'],'oeil':[0,3,0],'vise':[0,3,-10],'focale':14.5 if film else 24,'expo':.75 if film else 1.1,'fond':.8,'sol':-.35,'lune':[[0,16,-420],34] if film else None,
 'lampes':[[[-14,16,-88],5200,[1,.75,.5],2],[[10,12,-130],2600,[.55,.55,1],2]] if film else [[[.5,9,-24],700,[1,.6,.35],.6],[[0,8,-43],1500,[.35,.45,1],.6],[[0,3,-31],160,[1,.08,.04],.5]]}
if not film:sc['ciel']=[[.01,.01,.03],[.01,.01,.03]];del sc['sol']
json.dump([],open(D+'/video_vide.json','w'));f=f'{dos}/scene_{i0}.json';json.dump(sc,open(f,'w'))
sys.argv=['x',f,'x',str(ech),str(n)];__name__='video';__file__=D+'/affiche.py';exec(open(D+'/affiche.py',encoding='utf-8').read())
S.render.use_persistent_data=True;S.render.threads_mode='FIXED';S.render.threads=1;S.cycles.denoising_quality='FAST';S.cycles.max_bounces=3
objs={}
def pose(p,cle):
    r=p['r'];M=K@mu.Matrix(((r[0],r[1],r[2],p['p'][0]),(r[3],r[4],r[5],p['p'][1]),(r[6],r[7],r[8],p['p'][2]),(0,0,0,1)))
    z=p['s'];o3=sorted(range(3),key=lambda j:-z[j]);k=(p['f'],p['w'],tuple(round(v,2) for v in p['c']),p['m'],tuple(round(v,1) for v in z))
    if k not in cache:
        me=(w if p['w'] else {'Cylinder':cyl,'Ball':sph}.get(p['f'],cube)).copy();me.materials.clear();me.materials.append(mat(p['c'],p['m']=='Neon',p['m'],o3[0],o3[1]));me.transform(mu.Matrix.Diagonal((*z,1)));cache[k]=me
    a=objs.get(cle)
    if not a:
        o=bpy.data.objects.new('p',cache[k]);S.collection.objects.link(o);a=objs[cle]=[o,None]
        if p.get('l'):
            d=bpy.data.lights.new('l','POINT');d.energy=p['l'][0]**2*p['l'][1]*6;d.color=[v**2.2 for v in p['l'][2]];d.shadow_soft_size=.4;a[1]=bpy.data.objects.new('l',d);S.collection.objects.link(a[1])
    a[0].data=cache[k];a[0].matrix_world=M;a[0].hide_render=p['tr']>.6
    if a[1]:a[1].matrix_world=M
def retire(cle):
    for o in objs.pop(cle,[]):
        if o:bpy.data.objects.remove(o)
for i,im in enumerate(IM[:i1]):
    if film:
        for c in im['r']:retire(c)
        for p in im['d']:pose(p,p['id'])
        A=K.to_3x3()@mu.Vector(im['oeil']);B=K.to_3x3()@mu.Vector(im['vise']);cam.location=A;cam.rotation_euler=(B-A).to_track_quat('-Z','Y').to_euler()
    else:
        for j,p in enumerate(im):pose(p,j)
        t=i/24;A=K.to_3x3()@mu.Vector((.5-t*.1,3.2,-22.5-t*.5));B=K.to_3x3()@mu.Vector((0,5.6+t*.35,-36));cam.location=A;cam.rotation_euler=(B-A).to_track_quat('-Z','Y').to_euler()
        ec=1 if i in(30,31,34,35,36) else 0;bpy.data.worlds['w'].node_tree.nodes['Background'].inputs[1].default_value=1
        for o in S.collection.objects:
            if o.name.startswith('k'):
                d=o.data;d['e']=d.get('e',d.energy);d.energy=d['e']*(4 if ec and d.color[2]>.9 else (.35 if i in(8,9,13,46,47,50) else 1))
    out=f'{dos}/{q}_{i:04d}.jpg'
    if i<i0 or (i-i0)%pas or os.path.exists(out):continue
    S.render.image_settings.file_format='JPEG';S.render.image_settings.quality=95;S.render.filepath=out;import time;t0=time.time();bpy.ops.render.render(write_still=True);print('TEMPS',i,round(time.time()-t0,1))
