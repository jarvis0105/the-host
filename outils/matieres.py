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
    "sejour_mur": ("papier", "damas", (158, 124, 80), 0.5, 0.8),
    "sejour_tapis": ("papier", "tapis", (150, 30, 20), 1.0, 1.0),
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
    if nom == "tapis":  # un tapis de grand hôtel, dessin à nous : médaillons, volutes et feuilles orange sur rouge, en quinconce
        from PIL import ImageDraw
        g = 4096
        im = Image.new("L", (g, g))
        dessin = ImageDraw.Draw(im)

        def rond(px, py, r):  # huit reflets autour de chaque médaillon, et le même en quinconce
            for x0, y0 in ((0.5, 0.5), (0, 0), (0, 1), (1, 0), (1, 1)):
                for a, b in ((px, py), (py, px)):
                    for i in (1, -1):
                        for j in (1, -1):
                            u, v = (x0 + a * i) * g, (y0 + b * j) * g
                            dessin.ellipse((u - r * g, v - r * g, u + r * g, v + r * g), fill=255)

        def feuille(px, py, t, long, large):  # une goutte, la pointe au bout
            for k in range(60):
                w = k / 59
                rond(px + np.cos(t) * long * w, py + np.sin(t) * long * w, large * np.sin(np.pi * w ** 0.6) ** 0.8 * (1 - 0.5 * w) + 0.0006)

        def tige(px, py, t, long, courbe, gros, fin, feuilles=0):  # courbe(w) : radians par unité de longueur
            pas = 700
            for k in range(pas):
                w = k / pas
                rond(px, py, gros * (1 - w) + fin * w)
                if feuilles and k % (pas // feuilles) == pas // feuilles // 2 and w < 0.62:
                    for c in (1, -1):
                        feuille(px, py, t + c * 0.75, 0.034 * (1 - 0.5 * w), 0.0075 * (1 - 0.4 * w))
                t += courbe(w) * long / pas
                px, py = px + np.cos(t) * long / pas, py + np.sin(t) * long / pas
            rond(px, py, fin * 2.6)

        rond(0, 0, 0.02)
        for t, l in ((0, 0.085), (np.pi / 4, 0.075)):
            feuille(0.028 * np.cos(t), 0.028 * np.sin(t), t, l, 0.017)
        feuille(0.125, 0, 0, 0.05, 0.011)
        rond(0.187, 0, 0.007)
        tige(0.195, 0.0, 0.75, 0.62, lambda w: -5.5 + 9 * w + 30 * w ** 3, 0.0098, 0.0045, 7)  # la grande volute
        tige(0.25, 0.045, 0.1, 0.24, lambda w: 9 + 46 * w ** 2, 0.0078, 0.004, 2)  # celle qui remplit l'entre-deux
        feuille(0.12, 0.12, np.pi / 4, 0.085, 0.017)
        feuille(0.1, 0.1, np.pi / 4, 0.03, 0.009)
        haut = np.asarray(im.resize((n, n), Image.LANCZOS), float) / 255
        grain, use = bruit(n, 260, 1), bruit(n, 9, 2)
        fond, clair = np.array([150, 28, 18.0]), np.array([208, 98, 34.0])
        c = (fond + (clair - fond) * haut[..., None]) * (1 + 0.3 * (grain - 0.5) + 0.16 * (use - 0.5))[..., None]
        h = haut * 2.2 + grain * 3
    elif nom == "rayures":  # Backrooms : bandes fines, et une bande sur deux porte de petits chevrons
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
    if nom != "tapis":
        c = 128 * (1 - (0.16 if nom == "rayures" else -0.13) * haut) * (1 + 0.1 * (grain - 0.5)) * (1 + 0.1 * (use - 0.5)) * (1 - 0.05 * np.clip(tache - 0.6, 0, 1) * 4)
        c = np.stack([c * (1 + 0.05 * (1 - use)), c, c * (0.94 + 0.1 * use)], 2)
        h = haut * 5 + grain * 1.2
    gx, gy = (np.roll(h, 1, 1) - np.roll(h, -1, 1)) / 2, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) / 2
    z = np.sqrt(gx ** 2 + gy ** 2 + 1)
    tout = c, (np.stack([gx / z, gy / z, 1 / z], 2) + 1) * 127.5, np.repeat((205 - 45 * haut + 30 * (use - 0.5))[..., None], 3, 2)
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
    if nom != "sejour_tapis":  # lui a ses vraies couleurs
        a = (a / a.mean((0, 1)) - 1) * contraste + 1
    else:
        a = a / np.array(teinte)
    if nom == "bureaux_sol":  # une moquette humide : de larges auréoles
        a *= (1 - 0.16 * np.clip(bruit(len(a), 4, 7) - 0.55, 0, 1) * 3 - 0.12 * (bruit(len(a), 12, 8) - 0.5))[..., None]
    Image.fromarray(np.clip(a * np.array(teinte), 0, 255).astype("uint8")).save(f"{ICI}/{nom}_couleur.jpg", quality=92)
    Image.open(io.BytesIO(relief)).convert("RGB").save(f"{ICI}/{nom}_relief.jpg", quality=94)
    r = np.asarray(Image.open(io.BytesIO(rugosite)).convert("L"), float)
    Image.fromarray(np.clip(r, 110, 245).astype("uint8")).save(f"{ICI}/{nom}_rugosite.jpg", quality=92)  # ni miroir, ni reflet brûlé
    print(nom, source)
