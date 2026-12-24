# voirt.py nom piece sortie "vue" … : aperçu rapide d'une tête (couleurs par sommet)
import sys,importlib,numpy as np,forge,bpy,math,mathutils,os,time
n,pc,out=sys.argv[1:4];M=importlib.import_module(n);p=[x for x in M.PIECES if x.nom==pc][0];p.pas=max(p.pas*.62,.0085) if len(os.environ.get('FIN',''))else p.pas
V,F=p.maille();f=lambda X:np.concatenate([p.d(X[j:j+150000])[0] for j in range(0,len(X),150000)]);h=.006;E=np.array([[1,-1,-1],[-1,-1,1],[-1,1,-1],[1,1,1]],'f4');S=[f(V+e*h) for e in E];N=sum(s[:,None]*e for s,e in zip(S,E));N/=np.linalg.norm(N,axis=1)[:,None]+1e-9
H=.022;co=(sum(f(V+e*H*.577) for e in E)/4)/H;o=0
for hh,w in((.05,1.),(.12,.8),(.28,.5)):o=o+w*np.clip((hh-f(V+N*hh))/hh,0,1)
occ=np.clip(1-o/1.7,0,1);m=p.d(V)[1];inv={v:k for k,v in forge.MATS.items()};C=np.zeros((len(V),4),'f4');C[:,3]=1;R=np.full(len(V),.8,'f4')
for u in np.unique(m):q=m==u;a,b,c=M.peindre(inv[u],V[q],N[q],co[q],occ[q],pc,'');h_=forge.micro(inv[u],V[q],pc);h_=np.clip((h_-h_.mean())/(h_.std()+1e-6),-2.2,2.2);C[q,:3]=a*(1+.085*h_)[:,None];R[q]=b
C[:,:3]=np.clip(C[:,:3],0,1)**2.2;bpy.ops.wm.read_factory_settings(use_empty=True);me=bpy.data.meshes.new('t');me.from_pydata([(float(x),float(-z),float(y)) for x,y,z in V],[],F.tolist());ca=me.color_attributes.new('c','FLOAT_COLOR','POINT');ca.data.foreach_set('color',C.ravel());me.shade_smooth();ob=bpy.data.objects.new('t',me);s=bpy.context.scene;s.collection.objects.link(ob)
mt=bpy.data.materials.new('m');mt.use_nodes=True;t=mt.node_tree;a=t.nodes.new('ShaderNodeVertexColor');a.layer_name='c';b=t.nodes['Principled BSDF'];t.links.new(a.outputs[0],b.inputs['Base Color']);b.inputs['Roughness'].default_value=.55;b.inputs['Metallic'].default_value=.35 if n=='chevalier' else 0;me.materials.append(mt)
s.render.engine='CYCLES';s.cycles.samples=12;s.cycles.use_denoising=True;s.cycles.max_bounces=2;W=int(os.environ.get('W','420'));s.render.resolution_x,s.render.resolution_y=W,W;s.render.threads_mode='FIXED';s.render.threads=1;s.view_settings.view_transform='Standard';w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.10,.10,.11,1)
em=bpy.data.materials.new('o');em.use_nodes=True;b=em.node_tree.nodes['Principled BSDF'];b.inputs[0].default_value=(0,0,0,1);b.inputs['Emission Color'].default_value=(*M.COUL,1);b.inputs['Emission Strength'].default_value=1.2
for y in M.YEUX:bpy.ops.mesh.primitive_uv_sphere_add(radius=M.RAY,location=(y[0],-y[2],y[1]));bpy.context.object.data.materials.append(em)
cam=bpy.data.cameras.new('c');c=bpy.data.objects.new('c',cam);s.collection.objects.link(c);s.camera=c;L=[]
def la(pos,e,col,r):l=bpy.data.lights.new('l','AREA');l.energy=e;l.color=col;l.size=r;x=bpy.data.objects.new('l',l);x.location=pos;s.collection.objects.link(x);x.rotation_euler=(mathutils.Vector((0,.3,2.4))-x.location).to_track_quat('-Z','Y').to_euler()
la((2.2,4,4.6),260,(1,.9,.78),1.);la((-3,-2,4),170,(.6,.72,1),1.);la((-2,4,1.5),30,(1,.8,.7),2)
from PIL import Image
for i,v in enumerate(sys.argv[4:]):
    A,h,dist,fo,ho=[float(x) for x in v.split(',')];A=math.radians(A);cam.lens=fo;dr=mathutils.Vector((math.sin(A),math.cos(A),0));vis=mathutils.Vector((0,.25,h));c.location=vis+dr*dist+mathutils.Vector((0,0,ho));c.rotation_euler=(vis-c.location).to_track_quat('-Z','Y').to_euler();q=f'{out}_{i}.png';s.render.filepath=os.path.abspath(q);bpy.ops.render.render(write_still=True);L.append(Image.open(q).convert('RGB'))
I=Image.new('RGB',(W*len(L),W));[I.paste(x,(k*W,0)) for k,x in enumerate(L)];I.save(out+'.jpg',quality=92);print(n,pc,len(F))
