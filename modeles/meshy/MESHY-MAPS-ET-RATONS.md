# Consignes Meshy : les maps et les ratons laveurs

## À savoir avant de commencer
- **Meshy ne sait pas faire une map où l'on marche.** Il fait un objet à la fois. Une « maison entière » sortirait en un bloc plein, sans intérieur ni portes. On garde donc nos plans et on remplace ce qu'il y a dedans : meubles, murs, portes.
- **Un objet par génération**, rien autour, pas de sol dessous.
- Fais d'abord **3 objets de test** (le canapé, l'armoire, l'orgue) et envoie-les : on vérifie dans le jeu avant de dépenser le reste de tes crédits.

## Réglages pour tout
| Réglage | Valeur |
|---|---|
| Texture | 2 048 pixels, PBR (couleur, relief, rugosité) |
| Triangles | 10 000 à 30 000 pour un objet, 30 000 à 100 000 pour un raton. Je réduis ensuite |
| Export | FBX ou GLB, un zip par objet, nommé comme dans les tableaux |
| Pose (ratons) | A-pose, debout, mains ouvertes et vides, queue écartée des jambes |

## 1. Les maps

### Style à coller à la fin de CHAQUE consigne d'objet
    single isolated object, no floor, no background, realistic horror game prop, detailed worn materials,
    aged, slightly dirty, sharp clean silhouette, game-ready, not low-poly, not cartoon, no text, no logo

### Le manoir (manoir de chasse : noyer sombre, velours rouge, cuivre)
| Nom | Consigne |
|---|---|
| canape | Victorian three-seat sofa, dark carved walnut frame, worn deep red velvet, button-tufted back |
| fauteuil | Victorian wingback armchair, dark walnut legs, worn deep red velvet |
| armoire | Tall old wardrobe, dark walnut, two closed doors with carved panels, brass handles |
| lit | Four-poster bed, dark walnut, dusty red blanket, empty space under the bed |
| cheminee | Large stone and dark wood fireplace, burnt logs, black soot, no flames |
| bibliotheque | Tall dark walnut bookcase filled with old leather books |
| horloge | Tall grandfather clock, dark walnut, brass pendulum, cracked glass |
| cuisiniere | Antique black cast iron kitchen stove, brass rails |
| cerf_trophee | Mounted deer skull with large antlers on a dark wooden plaque |

### Le château hanté (pierre froide, fer noir, bougies)
| Nom | Consigne |
|---|---|
| orgue | Gothic pipe organ, blackened wood, tarnished metal pipes, broken keys |
| gisant | Medieval stone tomb with a sleeping king statue lying on top, cracks and moss |
| ossuaire | Stone wall niche packed with skulls and bones |
| armure | Empty standing medieval suit of armor, rusted black steel, on a small stone base |
| torche | Wall-mounted black iron torch holder, burnt wood, no flame |
| trone | Gothic royal throne, black carved wood, torn dark red velvet |
| pantin | Life-size wooden jester puppet slumped on the floor, broken strings, faded burgundy and black costume |
| colonne | Gothic stone column, worn carved capital, plain square base |

### Les Backrooms (bureaux vides, jaune passé, trop banal)
| Nom | Consigne |
|---|---|
| canape_bureau | 1990s brown leather waiting room sofa, worn and stained |
| bureau | 1990s office desk, beige laminate, metal legs, scratched |
| ordinateur | Old beige CRT computer monitor, yellowed plastic, black screen |
| armoire_metal | Grey metal office cabinet, two closed doors, dents and rust |
| fontaine | Old office water cooler, yellowed plastic, empty bottle |
| distributeur | 1990s vending machine, dirty glass, almost empty, no brand |
| photocopieur | 1990s large office photocopier, beige plastic, dusty |

### Les murs et les sols : pas dans Meshy
Il faut des **images qui se répètent**, pas des modèles. À demander à une IA d'images, en 1 024 x 1 024 :

    seamless tileable texture, flat front view, even lighting, no shadows, realistic, [matière]

- Manoir : `dark walnut wood panelling` ; `old gold damask wallpaper, faded` ; `dark herringbone parquet`
- Château : `cold grey castle stone blocks` ; `worn stone floor slabs`
- Backrooms : `faded yellow wallpaper, 1990s office, damp stains` ; `old beige damp office carpet`

## 2. Les ratons laveurs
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
