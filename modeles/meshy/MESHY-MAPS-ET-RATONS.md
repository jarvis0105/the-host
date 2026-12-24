# Consignes Meshy : les maps et les ratons laveurs

## À savoir avant de commencer
- **Meshy ne sait pas faire une map où l'on marche.** Il fait un objet à la fois. Une « maison entière » sortirait en un bloc plein, sans intérieur ni portes. On garde donc nos plans et on remplace ce qu'il y a dedans : meubles, murs, portes.
- **Un objet par génération**, rien autour, pas de sol dessous.

## Réglages pour tout
| Réglage | Valeur |
|---|---|
| Texture | 2 048 pixels, PBR (couleur, relief, rugosité) |
| Triangles | 10 000 à 30 000 pour un objet, 30 000 à 100 000 pour un raton. Je réduis ensuite |
| Export | FBX ou GLB, un zip par objet, nommé comme dans les tableaux |
| Pose (ratons) | A-pose, debout, mains ouvertes et vides, queue écartée des jambes |

## 1. Les maps
Voir [MESHY-MAPS-ET-HUB.md](MESHY-MAPS-ET-HUB.md), plus complet, qui remplace cette partie.

## 2. Les ratons laveurs

**Dépassé pour les ratons depuis la version 62 : suivre `MESHY-RATON.md`.**
Le but : aussi travaillés que le cerf, mais drôles et attachants. Ce sont les héros. Ils sont **nus par défaut** : les tenues viennent de la boutique.

**Commence par un seul raton, le Voleur de base.** Les autres reprennent ses proportions, sinon les costumes ne tomberont pas au même endroit.

### Le raton de base
    Anthropomorphic raccoon thief, standing upright in A-pose, facing forward, about 3 heads tall,
    big round head, short sturdy legs, arms away from the body, open empty hands with five fingers,
    legs apart, large fluffy ringed tail held away from the legs.
    Dense grey fur, black mask around the eyes, white muzzle and eyebrows, dark hands and feet,
    round ears, big expressive nervous eyes, mouth slightly open.
    No clothes, no hat, no bag, no weapon.
    Realistic detailed fur, stylized friendly proportions, dark horror-comedy game character, high quality.
    Avoid: low-poly, blocky, plastic toy, baby animal, on four legs, holding anything, closed fists, tail touching legs.

### Les quatre classes : la même consigne, en ajoutant
| Nom | À ajouter |
|---|---|
| raton_costaud | `same raccoon, very wide shoulders, thick arms, round belly, stubborn face` |
| raton_ombre | `same raccoon, slim and agile, darker charcoal fur, narrow sharp eyes` |
| raton_cerveau | `same raccoon, small body, larger head, clever look, thin whiskers` |
| raton_chaos | `same raccoon, messy spiky fur, one torn ear, crazy wide grin, mismatched eyes` |

### Le sac, à part
    Large bulging burlap loot sack tied with rope, patched, stuffed full, single isolated object,
    realistic game prop, no character

## 3. Ce qui m'attend de mon côté
- **Objets :** réduction, puis pose dans les boîtes des anciens meubles. Les cachettes et le chemin du chasseur ne changent pas.
- **Ratons :** squelette, découpe, visage animé (yeux, oreilles, queue). Le gros du travail est ailleurs : les **134 articles** de la boutique sont faits pour les ratons en cubes. Chapeaux, sacs, capes et skins seront à recaler ou à refaire. À décider avant de les remplacer.
- **Téléphone :** chaque objet détaillé pèse. On avance lieu par lieu, en mesurant.

## Droits
Aucune image tirée d'un autre jeu ou d'un film. Vérifie que ta formule Meshy autorise un jeu qui gagne de l'argent.
