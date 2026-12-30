# Sources et crédits

Tour des jeux et outils Roblox publiés sur GitHub, le 22 décembre 2026 : une centaine de dépôts triés d'après leur description, 23 téléchargés, les plus proches du jeu lus. Seuls ceux dont la licence permet un usage commercial ont servi. **Aucun modèle, image ni script n'a été copié tel quel** : les techniques ont été réécrites pour Trash Bandits.

## Ce qui est dans le jeu
| Dans Trash Bandits | D'après | Licence |
|---|---|---|
| Souffle (inspiration rapide, expiration lente, court vide), poids d'une hanche à l'autre : `respirer`, `demarche` | [Virtual3D/roblox-npc-motion](https://github.com/Virtual3D/roblox-npc-motion), courbe reprise | MIT |
| Choc en trois temps, éclat bref puis traits freinés puis miettes : `GERBES` | [Frxctured/roblox-vfxmith](https://github.com/Frxctured/roblox-vfxmith), notes de technique | MIT |
| Mains portées par un ressort, au même poids quelle que soit la fluidité | [Sleitnick/RbxUtil](https://github.com/Sleitnick/RbxUtil), idée | MIT |
| Secousses coupées si l'appareil demande moins de mouvement | [Judash399/SimpleShaker](https://github.com/Judash399/SimpleShaker), idée | MIT |
| Bruits en concurrence pour le cerf bot, pas étouffés par les murs | [MaxQiisagayassrigger/sounder](https://github.com/MaxQiisagayassrigger/sounder), idées | MIT |
| Tonnerre : `rbxasset://sounds/HalloweenLightning.wav`, son livré avec Roblox | repéré dans [last-bus-home](https://github.com/MaxQiisagayassrigger/last-bus-home) | (Roblox) |
| Pluie, vent de grenier, gouttes, lustre, souffle court, pas selon le sol, réception, hache qui siffle, butin pris | Compte ProSoundEffects du Creator Store de Roblox (« Courtesy of Pro Sound Effects »), libre d'usage dans Roblox | (Roblox) |
| Grondement, respirations, bruits au loin, cris du jumpscare : `Frayeurs` ; cris des ratons : `Cris` ; os, chocs et chutes des mises à mort : `Effets` (`Config.luau`) | Comptes ProSoundEffects et APMOfficial du Creator Store de Roblox, libres d'usage dans Roblox | (Roblox) |
| Papier peint à rayures, damier, tapis à losanges : `LIEUX.MOTIFS` dans `Partie.luau`, copiés dans `outils/textures` pour les aperçus | Creator Store de Roblox : itapiie (131310841128645), 1og (10630078103), AXZY STUDIO, « GRID1 » (107560841612556) | (Roblox) |
| Papier des Backrooms, papier gaufré, crépi, tapis à treillis, taches, coulures, fissures, usure, ombres et grain : mêmes endroits | Creator Store de Roblox : algamyte (7155674549), Jingjongdoodoo (135270505646625), Skaap101 (110632403556197), natethegamer1467 (96947613328020), Bonki_Power (6217156141), Drowsy_Bugs (11697065002), BERxERK (4571977428), Myzicx (12969181851, 12969168784), Bennett_gamingfart (17612497253), nazran11 (7785978998), vaniIIamochi (5319504754), ProfessionalBloxxer7 (134556364798367), baconuser1500 (137565666411683), bphillips2017 (122228596629378) | (Roblox) |
| Police Special Elite, pour l'affichage en partie | Police livrée avec Roblox | (Roblox) |
| Voix des lieux (feu, gouttes, moteurs, néons, cloches) : `Voix` dans `Config.luau` | Catalogue de Roblox, compte ProSoundEffects | (Roblox) |
| *La Nuit étoilée* (Van Gogh, 1889), *Stańczyk* (Matejko, 1862), *Scène de chasse sous la neige* (Courbet, 1864), *Dante et Virgile* (Bouguereau, 1850) : `modeles/tableaux` | Domaine public, reproductions de [Wikimedia Commons](https://commons.wikimedia.org). Drapés ajoutés par nos soins sur *Dante et Virgile*. | Domaine public |
| *Le Chevalier aux fleurs* (Rochegrosse, 1894) : `modeles/tableaux/chevalier.jpg` | Domaine public, reproduction de [Standard Ebooks](https://standardebooks.org/artworks/georges-antoine-rochegrosse/le-chevalier-aux-fleurs). Drapés ajoutés par nos soins. | Domaine public |
| Dialogues des chasseurs et des voleurs (`dit_*`, `Dits` dans `Config.luau`) | Voix de synthèse (Gemini, de Google), traitées par `outils/voix.py` | (synthèse) |
| Voix du guide (`dit_guide_*`) | Voix de synthèse Kokoro-82M, de hexgrad | Apache 2.0 |
| Voix des chasseurs (« I'm so sorry », le cri du départ et les chuchotements) : `modeles/effets`, `Paroles` dans `Config.luau` | Voix de synthèse (synthèse vocale Gemini, de Google), rendues plus graves et mises en écho par nos soins. Aucune vraie personne n'est imitée. | |
| Bruits de dessin animé des mises à mort (bouchon, élastique, gloups, rot) : `modeles/effets`, `Effets` dans `Config.luau` | Calculés par nos soins (`python3 outils/effets.py comique`) | |
| La Créature : `modeles/monstres/creature.glb`, `outils/sculpture/creature_employe.py` | D'après [« SCP-096 »](https://scp-wiki.wikidot.com/scp-096) de Dr Dan, SCP Foundation. Jusqu'à la version 71, modèle fait par le créateur avec Meshy (`modeles/meshy/scp_debout.fbx`). Depuis la 72, refaite par nos scripts sans rien reprendre de l'ancien ; le crédit reste par prudence, elle garde la peau pâle et la bouche démesurée | **CC BY-SA 3.0** : ce modèle-là est partagé sous la même licence. Garder ce crédit ici et dans le jeu (page Crédits) |
| Objets du hub et des lieux : `modeles/props/props.glb` | Dix-huit modèles fournis par le créateur, faits par une IA à partir de nos consignes, allégés par `outils/props/lot.py`. |
| Décor des lieux et camionnettes : `modeles/decor` | Modelé par nos scripts (`outils/meubles/decor.py`) |
| Le cerf, ses skins, le Chevalier et la gueule : `modeles/monstres` | Sculptés par nos scripts (`outils/sculpture`) d'après trois planches fournies par le créateur ([v29](maquettes/reference-v29.webp), [corps](maquettes/reference-monstres.webp), [têtes](maquettes/reference-tetes.webp)) | (à toi, si les planches le sont) |

Les scripts de sculpture lisent les planches avec trois modèles libres, absents du jeu et du dépôt : [Depth Anything V2 Small](https://huggingface.co/onnx-community/depth-anything-v2-small) (Apache 2.0, le relief), [BiRefNet lite](https://huggingface.co/onnx-community/BiRefNet_lite-ONNX) (MIT, le détourage), [Real-ESRGAN general x4v3](https://huggingface.co/gagni/real-esrgan-general-x4v3-onnx) (BSD 3 clauses, l'agrandissement).

## Regardé et écarté
| Dépôt | Pourquoi |
|---|---|
| Roblox-Monster-Pack (21 monstres, dont un cerf) | Style coloré et enfantin, contraire à nos règles ; notre cerf est plus abouti |
| roblox-food-thief (cambriolage à plusieurs) | Contient des restaurants de vraies marques ; un jeu existant ne se copie pas |
| Pack de roblox-vfxmith (environ 1 200 effets) | Textures et sons d'autres créateurs, droits incertains pour un jeu payant |
| EasyVFX (textures CC0) | Utilisable, mais chaque image doit d'abord être publiée sur ton compte Roblox |
| buildthomas/Rain (pluie, Apache 2.0) | Bonne base, mais la fluidité n'est pas encore mesurée |
| Dynamic-Footsteps | Un message au serveur à chaque pas : trop coûteux, et falsifiable |
| Dépôts sans licence | Sans licence, tous les droits sont réservés |

## Idées gardées pour plus tard
Après le premier vrai test à plusieurs, dans cet ordre :
1. **La règle du soir** (idée de *last-bus-home*) : une consigne tirée au sort à chaque manche, « ne réveille pas les portraits ». La casser ne fait pas perdre, elle change la manche. Peu de code, beaucoup de rejouabilité.
2. **Fouille en éventail** (idée de *sounder*) : le cerf bot vérifie deux endroits autour de sa dernière piste. À faire seulement s'il se révèle trop facile.
3. **Pluie au hub**, si la fluidité le permet.

## Licence MIT des sources
Copyright (c) 2026 Virtual3D · Copyright (c) 2026 Frxctured · Copyright (c) 2026 Judash399 · Copyright (c) 2026 MaxQiisagayassrigger · Copyright (c) 2026 Stephen Leitnick

> Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the "Software"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions:
>
> The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software.
>
> THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.

Dessins de l'icône et des miniatures 1 à 5 (`modeles/affiches`) : faits avec Nilo, générateur d'images, le 30 décembre 2026, d'après nos personnages. Vues des lieux : le jeu.

## Matières des murs et des sols
Toutes en CC0 ; teinte et contraste repris par `outils/matieres.py`.
- [Poly Haven](https://polyhaven.com/textures) : Rustic Stone Wall, Monastery Stone Floor, Stone Wall 05, Plaster Grey 04, Dark Wooden Planks, Wood Table 001, Brick Wall 10.
- [ambientCG](https://ambientcg.com) : Carpet013, OfficeCeiling001.
- Papiers peints du séjour et des bureaux : dessinés par `outils/matieres.py`.
