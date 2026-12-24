# Consignes Meshy : refonte du cerf

Un seul modèle à faire : **le cerf du manoir, sans sa hache**. Ses six skins sont repeints ici d'après lui, et la hache est un objet à part.

## 1. Quoi donner
Choisis **Image to 3D** (image vers 3D). Donne les quatre vues si Meshy en accepte plusieurs, sinon seulement la face :

| Fichier | Vue |
|---|---|
| `ref_cerf_face.png` | De face, la plus importante |
| `ref_cerf_droite.png`, `ref_cerf_gauche.png` | Ses deux côtés |
| `ref_cerf_dos.png` | De dos |
| `ref_cerf_visage.png`, `ref_cerf_visage_profil.png` | Gros plans, pour refaire la tête à part ou pour juger le résultat |
| `cerf_actuel.glb` | Le modèle actuel, pour comparer. Il est coupé en morceaux : ne le donne pas à Meshy |

Sur ces images, les petits trous noirs aux épaules, à la taille et aux genoux sont des **coupures du jeu**, pas des détails à reproduire.

## 2. La consigne, à coller si Meshy accepte un texte

    Wendigo deer lumberjack, standing upright, A-pose, facing forward, empty open hands. Tall gaunt body, long thin arms, slightly hunched back. Realistic deer head, long muzzle, MOUTH WIDE OPEN, separate lower jaw, sharp upper and lower teeth, dark red throat, tongue. Small sunken eyes in dark sockets. Huge symmetrical bone antlers. Torn red and black plaid shirt, open chest with short dark brown fur, ripped dark jeans, worn leather boots. Realistic horror game character, detailed worn materials.

Si Meshy a une case « à éviter » :

    closed mouth, missing lower jaw, human face, axe, weapon, objects in hands, arms touching body, legs fused together, glowing eyes, bright colors, cartoon, low-poly, flat facets, floor, background

## 3. Les réglages
| Réglage | Valeur | Pourquoi |
|---|---|---|
| Pose | **A-pose** | Bras collés au corps = impossible à animer |
| Symétrie | Oui, si proposée. Les bois surtout | |
| Triangles | 60 000 à 100 000 | Je réduis ensuite pour le téléphone. Pas de version « Lite » ni « low-poly » |
| Texture | 2 048 pixels ou plus, PBR si proposé | |
| Éclairage dans la texture | Aucun (« remove lighting », si proposé) | Une ombre peinte resterait fausse dans le noir |
| Squelette, animation | **Non** | C'est fait ici, sur les articulations du jeu |
| Export | **GLB, textures comprises. Pas de STL** | Un STL ne contient aucune couleur |

Fais 3 ou 4 essais sur la forme avant de dépenser des crédits dans la texture.

## 4. Avant de me l'envoyer, vérifie
1. **La mâchoire du bas existe**, séparée de celle du haut, avec un vrai creux entre les deux. C'est ce qui manquait la première fois : j'ai dû en greffer une.
2. Les bras ne touchent pas le corps, les deux jambes sont séparées jusqu'en haut.
3. Les bois sont entiers, sans pointe qui flotte, et à peu près pareils des deux côtés.
4. Les deux yeux sont à la même hauteur.
5. Les mains sont vides, avec des doigts séparés.

Un défaut aux points 1 ou 2 : relance, ça ne se rattrape pas. Un petit défaut ailleurs : envoie quand même.

## 5. Ensuite
Envoie-moi le `.glb`, un personnage par fichier. Je le découpe aux articulations, je règle la mâchoire, les pas, l'arme et le jumpscare, puis je le compare à l'actuel : on garde le meilleur des deux.

Vérifie aussi ce que ta formule Meshy autorise pour un jeu qui gagne de l'argent : ça dépend de l'abonnement.
