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
    "nef_mur": ("haven", "rustic_stone_wall", (92, 94, 101), 0.22, 0.95),
    "nef_sol": ("haven", "monastery_stone_floor", (62, 63, 68), 0.25, 0.9),
    "nef_taille": ("haven", "plaster_grey_04", (82, 83, 88), 0.2, 1.1),
    "nef_voute": ("haven", "stone_wall_05", (42, 45, 52), 0.15, 0.9),
    "sejour_mur": ("papier", "damas", (78, 61, 48), 0.3, 1.0),
    "sejour_sol": ("haven", "dark_wooden_planks", (64, 53, 43), 0.6, 0.9),
    "sejour_bois": ("haven", "wood_table_001", (54, 42, 35), 0.25, 0.6),
    "sejour_brique": ("haven", "brick_wall_10", (76, 52, 42), 0.6, 0.8),
    "bureaux_mur": ("papier", "rayures", (146, 133, 92), 0.3, 1.0),
    "bureaux_sol": ("ambient", "Carpet013", (88, 76, 52), 0.0, 0.42),
    "bureaux_haut": ("ambient", "OfficeCeiling001", (104, 101, 88), 0.3, 1.5),
}


def lire(url):
    return urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "curl/8"}), timeout=60).read()


def bruit(n, echelle, graine):
    """Des taches douces qui se raccordent d'un carreau à l'autre, entre 0 et 1."""
    f = np.fft.fft2(np.random.default_rng(graine).standard_normal((n, n)))
    k = np.hypot(np.fft.fftfreq(n)[:, None], np.fft.fftfreq(n)[None]) * n
    a = np.fft.ifft2(f * np.exp(-(k / echelle) ** 2)).real
    a = (a - a.mean()) / a.std()
    return np.clip(a / 4 + 0.5, 0, 1)


def papier(nom, n=1024):
    """Un papier peint à nous : un motif gaufré, le même dans la couleur et dans le relief, vieilli."""
    y, x = np.mgrid[0:n, 0:n] / n
    doux = lambda v, e: 1 / (1 + np.exp(-v / e))
    if nom == "rayures":  # Backrooms : bandes fines, et une bande sur deux porte de petits chevrons
        u = x * 8 % 1
        bande = doux(0.25 - abs(u - 0.5), 0.012)
        filet = doux(0.012 - abs(abs(u - 0.5) - 0.3), 0.004)
        v = (y * 16 + abs(u - 0.5) * 1.6) % 1
        chevron = doux(0.16 - abs(v - 0.5), 0.03) * doux(0.17 - abs(u - 0.5), 0.012)
        haut = 0.35 * bande + 0.5 * filet + 0.65 * chevron
    else:  # damas : une ogive, son cœur et ses feuilles, en quinconce
        haut = np.zeros((n, n))
        for dx, dy in ((0, 0), (0.5, 0.5)):
            u, v = (x * 4 + dx) % 1 - 0.5, (y * 3 + dy) % 1 - 0.5
            large = 0.4 * np.cos(np.pi * np.clip(v, -0.5, 0.5)) ** 1.6
            haut = np.maximum(haut, doux(0.018 - abs(abs(u) - large), 0.006))
            r, a = np.hypot(u, v * 0.8), np.arctan2(v * 0.8, u)
            haut = np.maximum(haut, doux(0.13 + 0.055 * np.cos(6 * a) - r, 0.008) * doux(r - 0.045, 0.006))
            haut = np.maximum(haut, doux(0.05 * np.cos(np.pi * np.clip((abs(v) - 0.32) / 0.2, -0.5, 0.5)) - abs(u), 0.006) * (abs(abs(v) - 0.32) < 0.1))
    grain, use, tache = bruit(n, 220, 1), bruit(n, 14, 2), bruit(n, 5, 3)
    c = 128 * (1 - (0.16 if nom == "rayures" else -0.13) * haut) * (1 + 0.1 * (grain - 0.5)) * (1 + 0.1 * (use - 0.5)) * (1 - 0.05 * np.clip(tache - 0.6, 0, 1) * 4)
    h = haut * 5 + grain * 1.2
    gx, gy = (np.roll(h, 1, 1) - np.roll(h, -1, 1)) / 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2
    z = np.sqrt(gx ** 2 + gy ** 2 + 1)
    tout = np.stack([c * (1 + 0.05 * (1 - use)), c, c * (0.94 + 0.1 * use)], 2), (np.stack([gx / z, gy / z, 1 / z], 2) + 1) * 127.5, np.repeat((205 - 45 * haut + 30 * (use - 0.5))[..., None], 3, 2)
    images = []
    for a in tout:
        b = io.BytesIO()
        Image.fromarray(np.clip(a, 0, 255).astype("uint8")).save(b, "PNG")
        images.append(b.getvalue())
    return images


def sources(genre, nom):
    if genre == "papier":
        return papier(nom)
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
    if nom == "bureaux_sol":  # une moquette humide : de larges auréoles
        a *= (1 - 0.16 * np.clip(bruit(len(a), 4, 7) - 0.55, 0, 1) * 3 - 0.12 * (bruit(len(a), 12, 8) - 0.5))[..., None]
    Image.fromarray(np.clip(a * np.array(teinte), 0, 255).astype("uint8")).save(f"{ICI}/{nom}_couleur.jpg", quality=92)
    Image.open(io.BytesIO(relief)).convert("RGB").save(f"{ICI}/{nom}_relief.jpg", quality=94)
    r = np.asarray(Image.open(io.BytesIO(rugosite)).convert("L"), float)
    Image.fromarray(np.clip(r, 110, 245).astype("uint8")).save(f"{ICI}/{nom}_rugosite.jpg", quality=92)  # ni miroir, ni reflet brûlé
    print(nom, source)
