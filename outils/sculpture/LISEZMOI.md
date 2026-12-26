# Sculpter les chasseurs

Deux méthodes, dans deux dossiers. Elles ne servent qu'à refaire ou retoucher un modèle : le jeu utilise déjà les fichiers de `modeles/monstres`.

## Les corps : `corps/`
Depuis la version 29, le cerf, le Chevalier et la Créature sont sculptés en volumes (`forge.py`), d'après `maquettes/reference-v29.webp`. Une description par monstre : `cerf.py` (et ses six skins), `chevalier.py`, `creature.py`. Il faut Python avec `bpy`, `numpy`, `scipy`, `scikit-image` et `pillow`.

| Commande | Effet |
|---|---|
| `python monte.py cerf` | Maillage de chaque membre, allégé |
| `python peint.py cerf 2048` puis `python peint.py cerf 2048 cerf_vert` | La texture ; avec un nom de skin, seulement sa couleur |
| `python sort.py cerf` ou `python sort.py cerf cerf_vert` | Écrit `.glb` et `.json` |
| `python planche.py rendre cerf,chevalier,creature 14 1.6` | Les six temps et les trois vues, éclairés comme au cinéma (`scene_js.py`) |
| `python planche.py monter planche.jpg gras.otf normal.otf` | Assemble la planche |
| `python planche.py plans` | Écrit `UI.PLANS`, à recopier dans `Interface.luau` |
| `python voirt.py cerf Cri vue.jpg "0,2.5,4,60,0"` | Un coup d'œil rapide sur une tête |
| `python photo.py cerf vue.jpg 420 560 10 "0,0.5,9,50"` | Photographie (angle, hauteur visée, distance, focale) |

Le cerf a un crâne (`Head`) et une mâchoire (`Machoire`) sur charnière (`joints.machoire`). Pour le Chevalier et la Créature, chaque tête existe trois fois, `Head`, `Mi`, `Cri` : même crâne, mâchoire de plus en plus ouverte. La pièce `Arme` (hache, épée) remplace les cubes de la hache dans le jeu. Si une articulation bouge, recopier `joints` et `yeux` du `.json` dans `STATURES` (`Catalogue.luau`).

## La gueule du jumpscare : les autres scripts
Ceux-là partent du dessin (`maquettes/reference-monstres.webp`, `maquettes/reference-tetes.webp`), et ne servaient que pour `gueule`, que le jeu n'utilise plus depuis la version 33.

**Préparer un dossier de travail**, hors du dépôt (environ 400 Mo) : ces scripts, les deux planches renommées `corps.webp` et `tetes.webp`, et les trois modèles libres cités dans `CREDITS.md`, renommés `dav2s.onnx`, `biref.onnx` et `esr.onnx`. Il faut Python avec `bpy`, `onnxruntime`, `numpy`, `scipy`, `scikit-image` et `pillow`.

| Ordre | Commande | Effet |
|---|---|---|
| 1 | `decoupe.py`, `redresse.py`, `agrandir.py`, `prep.py` | Découpent les planches, détourent, mesurent le relief, agrandissent |
| 2 | `ecrit.py gueule` | Sculpte (`gueule.py`, sur la base de `sculpt.py`) et peint la texture |
| 3 | `blend.py gueule` | Monte et allège les pièces dans Blender, écrit `gueule.glb` et `gueule.json` |
| 4 | `photo.py gueule vue.jpg 420 520 16 "0,1.2,3.4,40,0"` | Photographie (angle, hauteur visée, distance, focale, hauteur de l'œil) |

Copier ensuite le `.glb` et le `.json` dans `modeles/monstres`, lancer `node test_monstres.mjs`, puis renvoyer le modèle sur Roblox.

À respecter : une pièce par membre, au nom de Roblox (`Head`, `LeftUpperArm`…), 20 000 triangles au plus par pièce, et les trois repères `RepO`, `RepX`, `RepY`, qui permettent au jeu de retrouver l'échelle et le sens après l'import.

## La Créature écorchée (essai, version non mise en jeu)
Il faut Python avec `bpy`, `numpy`, `scipy`, `scikit-image`. Depuis ce dossier, environ une minute et demie par fichier.

| Commande | Effet |
|---|---|
| `python creature_ecorchee_jeu.py <dossier> jeu` | `creature.glb` et `creature.json`, au format de `modeles/monstres` |
| `python creature_ecorchee_jeu.py <dossier> pose` | Le modèle d'une pièce, bras écartés, gueule ouverte |
| `python creature_ecorchee_photo.py <dossier> cri 1` | Une image (`a`, `ados`, `tete`, `tetecri`, `cri`… : liste `VUES`) |

La forme est dans `creature_ecorchee.py` (une fonction par membre), les couleurs dans `creature_ecorchee_peau.py`.
