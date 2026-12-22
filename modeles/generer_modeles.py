# Modèles 3D de "Pas chez moi !" (style cosy cartoon : formes rondes, arêtes adoucies).
# Lancer : "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python generer_modeles.py
# 1 unité Blender = 1 stud. Chaque modèle part dans son propre .fbx (une pièce par couleur, avec sa matière).
import math
import os

import bpy

DOSSIER = os.path.dirname(os.path.abspath(__file__))


def rgb(r, g, b):
    # Couleur sRGB 0-255 -> linéaire (ce qu'attend la matière Blender).
    def lin(c):
        c /= 255
        return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4

    return (lin(r), lin(g), lin(b), 1)


COULEURS = {
    "Or": rgb(236, 190, 64),
    "Metal": rgb(170, 176, 182),
    "Rouge": rgb(220, 60, 50),
    "Verre": rgb(150, 220, 255),
    "Filament": rgb(255, 180, 80),
    "Bois": rgb(122, 84, 56),
    "BoisClair": rgb(186, 140, 96),
    "Tissu": rgb(80, 110, 160),
    "Coussin": rgb(244, 242, 236),
    "Couverture": rgb(230, 140, 120),
    "Blanc": rgb(232, 236, 240),
    "Terre": rgb(190, 100, 70),
    "Feuilles": rgb(52, 110, 70),
    "Tronc": rgb(96, 66, 46),
    "Noir": rgb(34, 34, 40),
    "Lampe": rgb(255, 214, 160),
}
_matieres = {}


def matiere(nom):
    if nom not in _matieres:
        m = bpy.data.materials.new(nom)
        m.use_nodes = True
        m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = COULEURS[nom]
        m.diffuse_color = COULEURS[nom]
        _matieres[nom] = m
    return _matieres[nom]


def vider():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete()


def boite(dims, pos, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos, rotation=rot)
    o = bpy.context.object
    o.scale = dims
    return o


def cylindre(rayon, hauteur, pos, rot=(0, 0, 0), cotes=20):
    bpy.ops.mesh.primitive_cylinder_add(vertices=cotes, radius=rayon, depth=hauteur, location=pos, rotation=rot)
    return bpy.context.object


def boule(rayon, pos, echelle=(1, 1, 1)):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=10, radius=rayon, location=pos)
    o = bpy.context.object
    o.scale = echelle
    return o


def tore(rayon, epaisseur, pos, rot=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=rayon, minor_radius=epaisseur, major_segments=20, minor_segments=8, location=pos, rotation=rot)
    return bpy.context.object


def piece(objets, nom, couleur, biseau=0.06):
    """Fusionne des formes en un seul mesh d'une couleur, arêtes adoucies, transformations appliquées."""
    bpy.ops.object.select_all(action="DESELECT")
    for o in objets:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objets[0]
    if len(objets) > 1:
        bpy.ops.object.join()
    o = bpy.context.object
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    o.name = o.data.name = nom
    if biseau > 0:
        mod = o.modifiers.new("Biseau", "BEVEL")
        mod.width = biseau
        mod.segments = 2
        mod.limit_method = "ANGLE"
        bpy.ops.object.modifier_apply(modifier="Biseau")
    bpy.ops.object.shade_auto_smooth(angle=math.radians(35))
    o.data.materials.clear()
    o.data.materials.append(matiere(couleur))
    return o


def exporter(objets, fichier):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objets:
        o.select_set(True)
    bpy.ops.export_scene.fbx(
        filepath=os.path.join(DOSSIER, fichier),
        use_selection=True,
        apply_scale_options="FBX_SCALE_ALL",
        axis_forward="-Z",
        axis_up="Y",
        mesh_smooth_type="FACE",
    )


# ------------------------------------------------------------------ Objets à voler (~2 studs)


def cle():
    anneau = tore(0.45, 0.14, (-0.9, 0, 0), (math.radians(90), 0, 0))
    tige = cylindre(0.12, 1.6, (0.25, 0, 0), (0, math.radians(90), 0))
    dent1 = boite((0.18, 0.18, 0.45), (0.85, 0, -0.22))
    dent2 = boite((0.18, 0.18, 0.3), (0.5, 0, -0.15))
    return [piece([anneau, tige, dent1, dent2], "Cle", "Or", 0.02)]


def tournevis():
    manche = cylindre(0.38, 1.2, (-0.6, 0, 0), (0, math.radians(90), 0), 8)  # manche à facettes
    bout = boule(0.38, (-1.2, 0, 0))
    tige = cylindre(0.1, 1.5, (0.75, 0, 0), (0, math.radians(90), 0))
    pointe = boite((0.2, 0.05, 0.22), (1.55, 0, 0))
    return [piece([manche, bout], "Manche", "Rouge", 0.03), piece([tige, pointe], "Tige", "Metal", 0.01)]


def fusible():
    corps = cylindre(0.36, 1.2, (0, 0, 0), (0, math.radians(90), 0))
    capots = [cylindre(0.42, 0.3, (s * 0.72, 0, 0), (0, math.radians(90), 0)) for s in (-1, 1)]
    fil = cylindre(0.04, 1.2, (0, 0, 0), (0, math.radians(90), 0), 8)
    return [piece([corps], "Verre", "Verre", 0.02), piece(capots, "Capots", "Metal", 0.03), piece([fil], "Filament", "Filament", 0)]


# ------------------------------------------------------------------ Meubles (tailles du jeu, posés sur z = 0)


def armoire():
    corps = boite((4.5, 3, 9), (0, 0, 4.5))
    corniche = boite((4.9, 3.3, 0.4), (0, 0, 9.1))
    socle = boite((4.7, 3.1, 0.4), (0, 0, 0.2))
    portes = [boite((2.05, 0.15, 8.0), (s * 1.08, -1.55, 4.6)) for s in (-1, 1)]
    poignees = [boule(0.18, (s * 0.35, -1.7, 4.6)) for s in (-1, 1)]
    return [piece([corps, corniche, socle], "Caisson", "Bois"), piece(portes, "Portes", "BoisClair"), piece(poignees, "Poignees", "Or", 0)]


def canape():
    assise = boite((7, 3, 1.4), (0, 0, 0.9))
    dossier = boite((7, 0.9, 2.4), (0, 1.05, 2.0))
    accoudoirs = [boite((0.9, 3, 2.0), (s * 3.05, 0, 1.2)) for s in (-1, 1)]
    coussins = [boite((2.0, 0.7, 1.8), (x, 0.55, 2.2), (math.radians(-12), 0, 0)) for x in (-1.6, 1.6)]
    pieds = [cylindre(0.15, 0.4, (sx * 3.1, sy * 1.2, 0.2), cotes=8) for sx in (-1, 1) for sy in (-1, 1)]
    return [piece([assise, dossier] + accoudoirs, "Canape", "Tissu", 0.25), piece(coussins, "Coussins", "Coussin", 0.25), piece(pieds, "Pieds", "Bois", 0)]


def lit():
    cadre = boite((6, 9, 1.4), (0, 0, 0.7))
    tete = boite((6, 0.6, 3.6), (0, 4.7, 1.8))
    matelas = boite((5.6, 8.4, 0.8), (0, 0, 1.8))
    couverture = boite((5.8, 5.5, 0.3), (0, -1.4, 2.35))
    oreiller = boite((4, 1.6, 0.6), (0, 3.2, 2.5))
    return [piece([cadre, tete], "Cadre", "Bois"), piece([matelas, oreiller], "Literie", "Coussin", 0.2), piece([couverture], "Couverture", "Couverture", 0.12)]


def frigo():
    corps = boite((4, 3.4, 8), (0, 0, 4))
    separation = boite((4.05, 3.45, 0.08), (0, 0, 5.5))
    poignees = [boite((0.25, 0.25, h), (-1.4, -1.85, z)) for z, h in ((6.8, 1.6), (3.8, 2.4))]
    return [piece([corps], "Frigo", "Blanc", 0.3), piece([separation], "Joint", "Metal", 0), piece(poignees, "Poignees", "Metal", 0.05)]


def plante():
    pot = cylindre(0.8, 1.6, (0, 0, 0.8), cotes=16)
    bord = tore(0.82, 0.12, (0, 0, 1.6))
    feuilles = [boule(1.3, (0, 0, 2.6)), boule(0.9, (0.4, 0.2, 3.7)), boule(0.8, (-0.6, -0.3, 3.3))]
    return [piece([pot, bord], "Pot", "Terre", 0.05), piece(feuilles, "Feuilles", "Feuilles", 0)]


def arbre():
    tronc = cylindre(0.8, 6.6, (0, 0, 3.3), cotes=10)
    feuilles = [boule(4.4, (0, 0, 8.2), (1, 1, 0.9)), boule(3.3, (1.6, 1.1, 11)), boule(2.6, (-1.8, -0.8, 10.4))]
    return [piece([tronc], "Tronc", "Tronc", 0.1), piece(feuilles, "Feuillage", "Feuilles", 0)]


def lampadaire():
    mat = cylindre(0.3, 11, (0, 0, 5.5), cotes=10)
    socle = cylindre(0.7, 0.6, (0, 0, 0.3), cotes=10)
    chapeau = cylindre(1.1, 0.4, (0, 0, 11.2), cotes=10)
    globe = boule(0.75, (0, 0, 10.3))
    return [piece([mat, socle, chapeau], "Lampadaire", "Noir", 0.05), piece([globe], "Globe", "Lampe", 0)]


MODELES = {
    "cle": cle,
    "tournevis": tournevis,
    "fusible": fusible,
    "armoire": armoire,
    "canape": canape,
    "lit": lit,
    "frigo": frigo,
    "plante": plante,
    "arbre": arbre,
    "lampadaire": lampadaire,
}

vider()
x = 0
resume = []
for nom, fabrique in MODELES.items():
    objets = fabrique()
    exporter(objets, nom + ".fbx")
    taille = max(max(o.dimensions) for o in objets)
    for o in objets:  # rangés côte à côte pour l'aperçu
        o.location.x += x
    resume.append((nom, len(objets), round(taille, 1)))
    x += taille + 3
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(DOSSIER, "modeles.blend"))
print("MODELES OK", resume)
