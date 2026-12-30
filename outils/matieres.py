"""Les matières PBR du jeu (MaterialVariant), depuis des bibliothèques libres (CC0) : Poly Haven et ambientCG.
python3 outils/matieres.py          télécharge, teinte, écrit modeles/matieres/<nom>_{couleur,relief,rugosite}.jpg
Puis : envoi « matieres » ; numéros dans outils/matieres.json ; `node matieres_modele.mjs` en fait un modèle, à envoyer avec « matieres_modele », numéro dans Matieres3D (Config.luau).
La teinte du lieu est dans l'image : la pièce, elle, devient blanche. Le relief doit être au format OpenGL."""
import io, os, sys, urllib.request, zipfile
import numpy as np
from PIL import Image
ICI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../modeles/matieres")
HAVEN = "https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/{0}/{0}_{1}_1k.jpg"
# nom : source, teinte moyenne voulue (0 à 255), part de la couleur d'origine gardée, contraste
LISTE = {
    "nef_mur": ("haven", "medieval_blocks_03", (92, 94, 101), 0.3, 0.8),
    "nef_sol": ("ambient", "Tiles093", (62, 63, 68), 0.45, 0.62),
    "nef_taille": ("haven", "painted_plaster_wall", (82, 83, 88), 0.3, 1.3),
    "nef_voute": ("haven", "concrete_wall_006", (42, 45, 52), 0.25, 0.8),
    "sejour_mur": ("haven", "plaster_grey_04", (55, 47, 41), 0.3, 1.0),
    "sejour_sol": ("haven", "dark_wooden_planks", (64, 53, 43), 0.6, 0.9),
    "sejour_bois": ("haven", "wood_table_001", (54, 42, 35), 0.25, 0.6),
    "sejour_brique": ("haven", "brick_wall_10", (76, 52, 42), 0.6, 0.8),
    "bureaux_mur": ("haven", "plaster_grey_04", (146, 133, 92), 0.3, 0.9),
    "bureaux_sol": ("haven", "large_floor_tiles_02", (60, 59, 58), 0.4, 0.9),
    "bureaux_plafond": ("haven", "ceiling_interior", (58, 57, 53), 0.3, 0.8),
}


def lire(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "curl/8"}), timeout=60).read()


def sources(genre, nom):
    if genre == "haven":
        return [lire(HAVEN.format(nom, k)) for k in ("diff", "nor_gl", "rough")]
    z = zipfile.ZipFile(io.BytesIO(lire(f"https://ambientcg.com/get?file={nom}_1K-JPG.zip")))
    return [z.read(f"{nom}_1K-JPG_{k}.jpg") for k in ("Color", "NormalGL", "Roughness")]


import concurrent.futures as cf
NOMS = sys.argv[1:] or list(LISTE)
with cf.ThreadPoolExecutor(6) as ex:
    LUS = dict(zip(NOMS, ex.map(lambda n: sources(*LISTE[n][:2]), NOMS)))
for nom in NOMS:
    genre, source, teinte, garde, contraste = LISTE[nom]
    couleur, relief, rugosite = LUS[nom]
    a = np.asarray(Image.open(io.BytesIO(couleur)).convert("RGB"), float)
    gris = a.mean(2, keepdims=True)
    a = gris + (a - gris) * garde
    a = (a / a.mean((0, 1)) - 1) * contraste + 1
    Image.fromarray(np.clip(a * np.array(teinte), 0, 255).astype("uint8")).save(f"{ICI}/{nom}_couleur.jpg", quality=92)
    Image.open(io.BytesIO(relief)).convert("RGB").save(f"{ICI}/{nom}_relief.jpg", quality=94)
    r = np.asarray(Image.open(io.BytesIO(rugosite)).convert("L"), float)
    Image.fromarray(np.clip(r, 110, 245).astype("uint8")).save(f"{ICI}/{nom}_rugosite.jpg", quality=92)  # ni miroir, ni reflet brûlé
    print(nom, source)
