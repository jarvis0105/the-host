import re
# Les chasseurs sculptés dans les rendus : maille(« cerf/Head ») rend le maillage du membre, ramené à une boîte de côté 1 centrée sur 0 (axes de Blender), matière comprise.
import bpy,os,math,mathutils
DOSSIER=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','modeles','monstres');vus={}
def maille(nom):
    modele,membre=nom.split('/');modele,_,combi=modele.partition('@')
    if modele not in vus:
        avant=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=os.path.join(os.path.dirname(DOSSIER),'meubles','meubles.glb') if modele=='meubles' else os.path.join(os.path.dirname(DOSSIER),'manoir','manoir.glb') if modele=='manoir' else os.path.join(os.path.dirname(DOSSIER),'chateau','chateau.glb') if modele=='chateau' else os.path.join(os.path.dirname(DOSSIER),'facades','facades.glb') if modele=='facades' else os.path.join(os.path.dirname(DOSSIER),'trouvailles','trouvailles.glb') if modele=='trouvailles' else os.path.join(os.path.dirname(DOSSIER),'signature','signature.glb') if modele=='signature' else os.path.join(os.path.dirname(DOSSIER),'donjon','donjon.glb') if modele=='donjon' else os.path.join(os.path.dirname(DOSSIER),'piece','piece.glb') if modele=='piece' else os.path.join(os.path.dirname(DOSSIER),'props','props.glb') if modele=='props' else os.path.join(os.path.dirname(DOSSIER),'decor','decor.glb') if modele=='decor' else os.path.join(os.path.dirname(DOSSIER),'dehors','dehors.glb') if modele=='dehors' else os.path.join(os.path.dirname(DOSSIER),'cadres','cadres.glb') if modele=='cadres' else os.path.join(DOSSIER,modele+'.glb'));vus[modele]={}
        for o in set(bpy.data.objects)-avant:
            if o.type=='MESH':
                m=o.data;m.transform(o.matrix_world);c=[[f(v.co[i] for v in m.vertices) for i in range(3)] for f in (min,max)]
                for v in m.vertices:v.co=[(v.co[i]-(c[0][i]+c[1][i])/2)/max(c[1][i]-c[0][i],1e-6) for i in range(3)]
                vus[modele][o.name.split('.')[0]]=m;m.use_fake_user=True;m.transform(mathutils.Matrix.Rotation(math.pi,4,'Z')) # le demi-tour de l'import (monde.mjs)
            bpy.data.objects.remove(o)
    if modele=='survivant': # peint comme dans le jeu, une copie par combinaison
        k=(combi or os.environ.get('COMBI','noir'),membre)
        if k not in peints:
            t=bpy.data.materials.get('combi_'+k[0])
            if not t:
                t=bpy.data.materials.new('combi_'+k[0]);t.use_nodes=True;N=t.node_tree.nodes;L=t.node_tree.links.new;b=[x for x in N if x.type=='BSDF_PRINCIPLED'][0];b.inputs['Roughness'].default_value=.8
                def im(f,q):i=N.new('ShaderNodeTexImage');i.image=bpy.data.images.load(os.path.join(DOSSIER,'..','survivant','textures',f));i.image.colorspace_settings.name=q;return i.outputs[0]
                L(im('Survivant_%s_ColorMap.png'%k[0],'sRGB'),b.inputs['Base Color'])
                if modele=='survivant':q=N.new('ShaderNodeNormalMap');L(im('Survivant_NormalMap.png','Non-Color'),q.inputs['Color']);L(q.outputs[0],b.inputs['Normal'])
            m=vus[modele][membre].copy();m.materials.clear();m.materials.append(t);peints[k]=m
        return peints[k]
    if combi and combi!='x': # une tenue dans une autre teinte (pbr_feu_bleu) : même dépliage, autre image
        k=(modele,combi,membre)
        if k not in peints:
            if combi not in teintes:
                avant=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=os.path.join(DOSSIER,'pbr_'+combi+'.glb'))
                for o in set(bpy.data.objects)-avant:
                    if o.type=='MESH' and o.name.startswith('Matiere'):teintes[combi]=o.data.materials[0]
                    bpy.data.objects.remove(o)
            m=vus[modele][membre].copy();m.materials.clear();m.materials.append(teintes[combi]);peints[k]=m
        return peints[k]
    return vus[modele][membre]

teintes={}
peints={}
def poil(t,c,img='ratons_poil.png'): # l'image transparente des ratons par-dessus la couleur de la pièce, comme MeshPart.TextureID
    opaque=os.environ.get('OPAQUE') # OPAQUE=1 : ce que montre Roblox quand il ignore la transparence
    if not opaque and re.search(r'CONFIG\.%s = 0\b'%('UsureVestiaire' if 'usure' in img else 'PoilRatons'),open(os.path.join(DOSSIER,'..','..','Config.luau'),encoding='utf8').read()):return t # coupée dans le jeu
    k=t.name+img
    if k in peints:return peints[k]
    m=peints[k]=t.copy();N=m.node_tree.nodes;L=m.node_tree.links.new;b=N['Principled BSDF'];i=N.new('ShaderNodeTexImage');i.image=bpy.data.images.load(os.path.join(DOSSIER,img),check_existing=True);i.image.alpha_mode='CHANNEL_PACKED'
    x=N.new('ShaderNodeMix');x.data_type='RGBA';x.inputs[0].default_value=1;opaque or L(i.outputs['Alpha'],x.inputs[0]);q=b.inputs['Base Color'];x.inputs[6].default_value=q.default_value
    if q.is_linked:L(q.links[0].from_socket,x.inputs[6])
    L(i.outputs['Color'],x.inputs[7]);L(x.outputs[2],q);return m
