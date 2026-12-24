# Importer le cerf et SCP-096 dans Roblox Studio

Écrit sans avoir essayé dans Studio : les noms de menus peuvent changer un peu selon ta version.

## Les fichiers
| Fichier | Contenu |
|---|---|
| `cerf_rig.fbx` | Le cerf : 17 os, 19 000 triangles, 9,4 studs de haut. Bouge entièrement. Pas de mâchoire du bas |
| `scp_rig.fbx` | SCP-096 accroupi : 17 os, 19 000 triangles, 4,9 studs. Ne pas le relever, il se déchire |
| `bouffon_rig.fbx` | Le Bouffon : 17 os (dont `Marotte`), 18 500 triangles, 8,7 studs. Bouge entièrement |
| `cerf_rig.glb`, `scp_rig.glb`, `bouffon_rig.glb` | Les mêmes, à prendre si le .fbx s'importe mal |

La texture est dans chaque fichier.

## 1. Importer
1. Ouvre une place **vide** dans Studio, pas celle du jeu : on teste sans rien casser.
2. Onglet **Avatar** (ou **Accueil**) → **Importer 3D** → choisis `cerf_rig.fbx`.
3. Dans la fenêtre, si on te demande un type de rig, prends **Custom**, pas R15 : c'est un seul maillage avec des os, pas un corps en 15 morceaux.
4. Regarde la taille annoncée. Le cerf doit faire environ **9,4 studs** de haut. S'il est 100 fois trop grand ou trop petit, change l'unité du fichier ou l'échelle, puis importe.

## 2. Vérifier les os
1. Dans l'Explorateur, ouvre le modèle, puis `Corps`. Tu dois voir des objets **Bone** : `LowerTorso`, `UpperTorso`, `Head`, `RightUpperArm`, `Hache`…
2. Affichage → **Barre de commandes**, sélectionne le modèle importé, puis colle :
```lua
local m = game.Selection:Get()[1] for _, b in m:GetDescendants() do if b:IsA("Bone") and b.Name == "LeftUpperArm" then b.CFrame *= CFrame.Angles(math.rad(45), 0, 0) end end
```
Le bras gauche doit bouger **avec la peau**. Ctrl+Z pour annuler. S'il n'y a aucun Bone, recommence avec le `.glb`.

## 3. L'animer
Onglet **Avatar** → **Éditeur d'animation** → clique sur le modèle. S'il le refuse, ajoute dans le modèle un `AnimationController`, avec un `Animator` dedans, et réessaie.

## 4. Avant de l'utiliser dans le jeu
- Le cerf est déjà dans le jeu depuis la version 41, découpé par `outils/sculpture/decoupe_meshy.py`. Ne remplace pas un monstre à la main : ses gestes, sa hache et le jumpscare attendent 15 morceaux séparés, pas un maillage à os.
- Vérifie les droits de ta formule Meshy (crédit obligatoire ou non).
- SCP-096 : crédit obligatoire, licence CC BY-SA 3.0 (voir `CREDITS.md`).
