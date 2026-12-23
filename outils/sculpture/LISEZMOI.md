# Sculpter les chasseurs

Ces scripts transforment les deux planches du créateur (`maquettes/reference-monstres.webp`, `maquettes/reference-tetes.webp`) en maillages texturés. Ils ne servent qu'à refaire ou retoucher un modèle : le jeu utilise déjà les fichiers de `modeles/monstres`.

**Préparer un dossier de travail**, hors du dépôt (environ 400 Mo) : ces scripts, les deux planches renommées `corps.webp` et `tetes.webp`, et les trois modèles libres cités dans `CREDITS.md`, renommés `dav2s.onnx`, `biref.onnx` et `esr.onnx`. Il faut Python avec `bpy`, `onnxruntime`, `numpy`, `scipy`, `scikit-image` et `pillow`.

| Ordre | Commande | Effet |
|---|---|---|
| 1 | `decoupe.py`, `redresse.py`, `agrandir.py`, `prep.py` | Découpent les planches, détourent, mesurent le relief, agrandissent |
| 2 | `ecrit.py cerf` | Sculpte (`cerf.py`, `chevalier.py`, `creature.py`, `gueule.py`, sur la base de `sculpt.py`) et peint la texture |
| 3 | `skins.py` | Repeint la texture du cerf pour les six skins |
| 4 | `blend.py cerf` | Monte et allège les pièces dans Blender, écrit `cerf.glb` et `cerf.json` |
| 5 | `photo.py cerf vue.jpg 420 520 16 "0,1.2,3.4,40,0"` | Photographie (angle, hauteur visée, distance, focale, hauteur de l'œil) |

Copier ensuite le `.glb` et le `.json` dans `modeles/monstres`, lancer `node test_monstres.mjs`, puis renvoyer le modèle sur Roblox.

À respecter : une pièce par membre, au nom de Roblox (`Head`, `LeftUpperArm`…), 20 000 triangles au plus par pièce, et les trois repères `RepO`, `RepX`, `RepY`, qui permettent au jeu de retrouver l'échelle et le sens après l'import.
