# Consignes Meshy : refonte du raton

Un seul modèle à faire : **le raton nu**. Les quatre classes sont ce même corps, plus ou moins gros ; casquettes, lunettes, sac, skins et chapeaux sont ajoutés ici, dans le jeu.

## 1. Quoi donner
Choisis **Image to 3D** (image vers 3D), pas le texte seul. Donne les quatre vues si Meshy en accepte plusieurs, sinon seulement la face :

| Fichier | Vue |
|---|---|
| `ref_raton_face.png` | De face, la plus importante |
| `ref_raton_droite.png` | Son côté droit |
| `ref_raton_dos.png` | De dos |
| `ref_raton_gauche.png` | Son côté gauche |

N'utilise pas l'image de l'autre raton (celui au bandana rouge) si elle vient d'un jeu ou d'un artiste : le résultat en serait une copie, et le jeu doit gagner de l'argent.

## 2. La consigne, à coller telle quelle

    Stocky anthropomorphic raccoon thief, standing upright, A-pose, facing forward. Big wide head, heavy angry brow cutting the top of the eyes, large glossy black eyes with a thin white edge, small closed mouth, short muzzle, round ears. Pear-shaped body, thick short arms, four-finger paws, short legs. Slate grey fur, black mask, beige brows, muzzle and belly, black paws, bushy ringed tail straight out behind. Hand-painted fur clumps, semi-realistic horror-comedy game character. No clothes, no accessories.

Meshy n'accepte pas toujours un texte avec une image. Dans ce cas, garde la consigne pour l'étape de la texture, ou fais d'abord redessiner la vue de face par une IA d'images avec ce texte.

Si Meshy a une case « à éviter » :

    human anatomy, muscles, abs, cute mascot, plush toy, low-poly, flat facets, long realistic hair strands, smile with teeth, clothes, bandana, hat, bag, weapon, crouching, arms touching body, tail touching legs, floor, background

## 3. Les réglages
| Réglage | Valeur | Pourquoi |
|---|---|---|
| Pose | **A-pose** | Bras collés = impossible à animer |
| Symétrie | Oui, si proposée | Un visage de travers se voit tout de suite |
| Triangles | 30 000 à 60 000 | Je réduis ensuite pour le téléphone. Pas de version « low-poly » |
| Texture | 2 048 pixels, PBR si proposé | |
| Éclairage dans la texture | Aucun (« remove lighting », si proposé) | Une ombre peinte resterait fausse dans le noir |
| Squelette, animation | **Non** | C'est fait ici, sur les articulations du jeu |
| Export | GLB, textures comprises | |

Fais 3 ou 4 essais sur la face avant de dépenser des crédits dans la texture.

## 4. Avant de me l'envoyer, vérifie
1. Les bras ne touchent pas le corps, les jambes ne se touchent pas, et la queue ne touche pas les jambes.
2. On voit les yeux entiers, et les deux sont à la même hauteur.
3. Le gris, le noir et le beige ont des **bords nets**. C'est ce qui permet aux 17 skins de la boutique de le repeindre : si les couleurs se fondent l'une dans l'autre, je ne peux plus les séparer.
4. Vu de dos et de profil, il n'y a ni trou, ni morceau fondu, ni deuxième visage.
5. Aucun accessoire collé dessus.

Un défaut aux points 1 ou 3 : relance, ça ne se rattrape pas. Un petit défaut ailleurs : envoie quand même, je corrige.

## 5. Ensuite
Envoie-moi le `.glb`. Je le découpe aux articulations, je sépare les trois couleurs pour les skins, je refais les yeux en pièces à part pour qu'il cligne et regarde autour de lui, puis je recale les quatre classes et la boutique.

Vérifie aussi ce que ta formule Meshy autorise pour un jeu qui gagne de l'argent : ça dépend de l'abonnement.
