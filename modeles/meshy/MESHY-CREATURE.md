# Consignes Meshy : refonte de la Créature (SCP-096)

Un seul modèle à faire : **SCP-096 debout**.

## 1. Quoi donner
Choisis **Image to 3D** (image vers 3D). Donne les quatre vues si Meshy en accepte plusieurs, sinon seulement la face :

| Fichier | Vue |
|---|---|
| `ref_creature_face.png` | De face, la plus importante |
| `ref_creature_droite.png`, `ref_creature_gauche.png` | Ses deux côtés |
| `ref_creature_dos.png` | De dos |
| `ref_creature_visage.png`, `ref_creature_visage_profil.png` | Gros plans, pour refaire la tête à part ou pour juger le résultat |
| `creature_actuelle.glb` | Le modèle actuel, pour comparer. Il est coupé en morceaux : ne le donne pas à Meshy |

Sur ces images, les petits trous noirs aux épaules, à la taille et aux genoux sont des **coupures du jeu**, pas des détails à reproduire.

## 2. La consigne, à coller si Meshy accepte un texte

    Extremely emaciated pale humanoid monster, standing upright, A-pose, facing forward. Very long thin arms reaching the knees, open hands, five long separate fingers, dark stained hands and forearms. Visible ribs, hollow stomach, narrow shoulders, long neck. Elongated bald skull, deep dark eye sockets, tiny nose, MOUTH HALF OPEN with a dark throat and small teeth, loose jaw. Pale grey ivory skin, fine wrinkles, subtle veins, matte. Straight legs, bare feet flat on the ground. Realistic horror game character, detailed skin.

Si Meshy a une case « à éviter » :

    crouching, sitting, hands on face, hands touching body, bent knees, muscular body, clothes, black gloves, hair, closed mouth, pure white skin, blood, cartoon, low-poly, flat facets, floor, background

## 3. Les réglages
| Réglage | Valeur | Pourquoi |
|---|---|---|
| Pose | **A-pose** | Bras collés au corps = impossible à animer |
| Symétrie | Oui, si proposée | |
| Triangles | 60 000 à 100 000 | Je réduis ensuite pour le téléphone. Pas de version « Lite » ni « low-poly » |
| Texture | 2 048 pixels ou plus, PBR si proposé | |
| Éclairage dans la texture | Aucun (« remove lighting », si proposé) | Une ombre peinte resterait fausse dans le noir |
| Squelette, animation | **Non** | C'est fait ici, sur les articulations du jeu |
| Export | **GLB, textures comprises. Pas de STL** | Un STL ne contient aucune couleur |

Fais 3 ou 4 essais sur la forme avant de dépenser des crédits dans la texture.

## 4. Avant de me l'envoyer, vérifie
1. **Il est debout, les mains loin du visage et du corps.** La première version avait les mains fondues dans la tête.
2. La bouche est entrouverte, avec un vrai creux dedans. Je l'étire ensuite jusqu'au cri : fermée, elle ne s'ouvrira pas.
3. Les doigts sont séparés les uns des autres.
4. Les deux jambes sont droites, séparées, pieds à plat.
5. La peau est gris ivoire, pas blanc pur : blanc, on ne voit plus le relief sous la lampe.

Un défaut aux points 1, 2 ou 4 : relance, ça ne se rattrape pas. Un petit défaut ailleurs : envoie quand même.

## Droits, important
SCP-096 vient de « SCP-096 », de Dr Dan, SCP Foundation, sous licence **CC BY-SA 3.0**. Le crédit est déjà dans le jeu et doit y rester, et le modèle refait suit la même licence : d'autres auront le droit de le reprendre. Ne donne à Meshy aucune image tirée d'un autre jeu ou d'un film, seulement celles de ce dossier.

## 5. Ensuite
Envoie-moi le `.glb`, un personnage par fichier. Je le découpe aux articulations, je règle la mâchoire, les pas, l'arme et le jumpscare, puis je le compare à l'actuel : on garde le meilleur des deux.

Vérifie aussi ce que ta formule Meshy autorise pour un jeu qui gagne de l'argent : ça dépend de l'abonnement.
