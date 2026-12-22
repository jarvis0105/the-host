# Rendu d'aperçu de tous les modèles dans apercu.png.
# Lancer : blender --background modeles.blend --python apercu.py
import os

import bpy
from mathutils import Vector

DOSSIER = os.path.dirname(os.path.abspath(__file__))
scene = bpy.context.scene
scene.render.engine = "BLENDER_WORKBENCH"
scene.display.shading.color_type = "MATERIAL"
scene.display.shading.light = "STUDIO"
scene.display.shading.show_cavity = True
scene.render.resolution_x, scene.render.resolution_y = 1600, 600
scene.render.filepath = os.path.join(DOSSIER, "apercu.png")

xs = [o.location.x for o in scene.objects if o.type == "MESH"]
milieu = (min(xs) + max(xs)) / 2
bpy.ops.object.camera_add(location=(milieu, -48, 22))
cam = bpy.context.object
cam.data.lens = 19
direction = Vector((milieu, 0, 3)) - cam.location
cam.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
scene.camera = cam
bpy.ops.render.render(write_still=True)
print("APERCU OK")
