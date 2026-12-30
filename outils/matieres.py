"""Les matières PBR du jeu (MaterialVariant), depuis des bibliothèques libres (CC0) : Poly Haven et ambientCG.
python3 outils/matieres.py          télécharge, teinte, écrit modeles/matieres/<nom>_{couleur,relief,rugosite}.jpg
Puis : envoi « matieres », numéros dans CONFIG.Matieres (Config.luau), et `node ecrire_place.mjs` les écrit dans la place.
La teinte du lieu est dans l'image : la pièce, elle, devient blanche. Le relief doit être au format OpenGL."""
import io, os, sys, urllib.request, zipfile
import numpy as np
from PIL import Image
ICI = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../modeles/matieres")
HAVEN = "https://dl.polyhaven.org/file/ph-assets/Textures/jpg/1k/{0}/{0}_{1}_1k.jpg"
# nom : source, teinte moyenne voulue (0 à 255), part de la couleur d'origine gardée, contraste
LISTE = {
    "nef_mur": ("haven", "medieval_blocks_03", (92, 94, 101), 0.3, 1.15),
    "nef_sol": ("ambient", "Tiles093", (66, 67, 72), 0.45, 1.0),
}


def lire(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "curl/8"}), timeout=60).read()


def sources(genre, nom):
    if genre == "haven":
        return [lire(HAVEN.format(nom, k)) for k in ("diff", "nor_gl", "rough")]
    z = zipfile.ZipFile(io.BytesIO(lire(f"https://ambientcg.com/get?file={nom}_1K-JPG.zip")))
    return [z.read(f"{nom}_1K-JPG_{k}.jpg") for k in ("Color", "NormalGL", "Roughness")]


for nom in sys.argv[1:] or LISTE:
    genre, source, teinte, garde, contraste = LISTE[nom]
    couleur, relief, rugosite = sources(genre, source)
    a = np.asarray(Image.open(io.BytesIO(couleur)).convert("RGB"), float)
    gris = a.mean(2, keepdims=True)
    a = gris + (a - gris) * garde
    a = (a / a.mean((0, 1)) - 1) * contraste + 1
    Image.fromarray(np.clip(a * np.array(teinte), 0, 255).astype("uint8")).save(f"{ICI}/{nom}_couleur.jpg", quality=92)
    Image.open(io.BytesIO(relief)).convert("RGB").save(f"{ICI}/{nom}_relief.jpg", quality=94)
    r = np.asarray(Image.open(io.BytesIO(rugosite)).convert("L"), float)
    Image.fromarray(np.clip(r, 110, 245).astype("uint8")).save(f"{ICI}/{nom}_rugosite.jpg", quality=92)  # ni miroir, ni reflet brûlé
    print(nom, source)
