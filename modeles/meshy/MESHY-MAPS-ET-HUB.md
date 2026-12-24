# Consignes Meshy : les trois maps et le hub

## Avant de commencer
- **Meshy fait un objet à la fois, pas une map.** Un manoir entier sortirait en un bloc plein : pas d'intérieur, pas de portes, impossible d'y marcher. On garde donc nos plans et on remplace ce qu'il y a dedans, pièce par pièce.
- **Commence par les 6 objets du test** (partie 1), puis envoie-les-moi. Je les pose dans le jeu avant que tu dépenses le reste de tes crédits.
- L'ordre des tableaux compte : en haut, ce qu'on voit le plus souvent dans une partie.

## Réglages, les mêmes pour tout
| Réglage | Valeur |
|---|---|
| Texture | PBR (couleur, relief, rugosité), 2 048 pixels |
| Triangles | 10 000 à 30 000. Je réduis ensuite pour le téléphone |
| Export | GLB ou FBX avec les textures, un zip par objet |
| Nom du fichier | celui du tableau, exactement : `chateau_orgue.zip` |

**Chaque consigne se compose de trois morceaux collés à la suite :** la phrase du tableau + le style du lieu + la fin commune.

**La fin commune :**

    Single isolated object, front view, no floor, no wall, no background, no characters. Realistic horror game prop, detailed worn materials, aged and slightly dirty, clean solid shapes, no thin floating parts, no fire, no light, no text, no logo. Not low-poly, not cartoon.

**Exemple complet, prêt à coller (chateau_orgue) :**

    Tall gothic pipe organ, blackened carved wood, tarnished metal pipes, broken keyboard. Haunted medieval castle style, cold grey stone, black iron, dark oak, faded midnight blue cloth. Single isolated object, front view, no floor, no wall, no background, no characters. Realistic horror game prop, detailed worn materials, aged and slightly dirty, clean solid shapes, no thin floating parts, no fire, no light, no text, no logo. Not low-poly, not cartoon.

**Taille :** largeur x hauteur x profondeur, en studs (un raton fait environ 5 studs). Meshy ne respecte pas les chiffres : c'est la **forme générale** qui doit coller. Un objet carré là où le tableau dit « long et bas » sera à refaire.

**Meilleur résultat :** fais d'abord dessiner l'objet par une IA d'images avec la même consigne (en ajoutant `plain grey background, three-quarter view`), puis donne l'image à Meshy (image vers 3D). Ton cerf vient d'une image, et c'est le plus réussi.

---

## 1. Le test : 6 objets
`hub_lustre`, `hub_pickup`, `manoir_chaise_bascule`, `chateau_colonne`, `chateau_orgue`, `backrooms_rayonnage`

---

## 2. Le hub, partie 1 : le hall du manoir
C'est la première chose qu'un joueur voit : à faire en premier après le test.

**Style du lieu :**

    Old hunting manor style, dark walnut wood, deep red velvet, aged brass, warm and unsettling.

| Nom | Phrase | Taille |
|---|---|---|
| hub_lustre | Large round two-tier wooden wheel chandelier with iron chains and many unlit wax candles | 8 x 7 x 8 |
| hub_cheminee | Massive fieldstone fireplace with a thick wooden mantel, burnt logs, soot, tall stone chimney above | 6 x 23 x 11, très haute |
| hub_rampe | Straight section of carved dark wooden staircase railing with turned balusters | 6 x 3,5 x 0,5 |
| hub_pilier_escalier | Square carved wooden newel post with a round brass ball on top | 1,5 x 5 x 1,5 |
| hub_marche | Single wide wooden stair step with a red carpet strip in the middle and brass rod | 10 x 0,6 x 1,5 |
| hub_vitrail | Tall gothic stained glass window in a dark wooden frame, a leafless tree with a stag head shape, blue and purple glass | 8 x 10 x 0,6 |
| hub_banniere | Long hanging red velvet banner with worn gold trim and split pointed ends, brass rod on top, blank center | 4 x 9 x 0,4 |
| hub_horloge | Tall grandfather clock, dark walnut, brass pendulum, cracked glass | 2,7 x 9 x 1,8 |
| hub_globe | Antique world globe on a turned wooden stand | 2,5 x 4 x 2,6 |
| hub_gramophone | Antique gramophone with a large brass horn on a small wooden box | 2 x 3 x 2 |
| hub_telescope | Antique brass telescope on a wooden tripod | 3 x 5,5 x 3,7 |
| hub_malle | Old travel trunk, dark leather, iron straps, brass lock, closed | 5,5 x 2,5 x 2,5 |
| hub_porte_garage | Rusty steel frame around a large garage opening, empty inside, only the frame | 17 x 12 x 1,5 |

Les trois bannières portent un dessin (cerf, Bouffon, Créature) : **laisse le centre vide**, je les peins dessus.

## 3. Le hub, partie 2 : la décharge de nuit
**Style du lieu :**

    Junkyard camp built by raccoon thieves, rusty corrugated metal, recycled planks, patched and improvised, funny but dirty.

| Nom | Phrase | Taille |
|---|---|---|
| hub_pickup | Rusty old 1960s red pickup truck, open tailgate, dented, flat dirty tires, no brand | 7 x 6 x 16 |
| hub_conteneur | Rusty shipping container, dark red corrugated steel, dents, closed doors | 10 x 9 x 22 |
| hub_boutique | Small market stall made of scrap wood and corrugated metal, empty counter, sloped roof, blank sign board | 16 x 11 x 9 |
| hub_atelier | Open workshop shed made of planks and scrap metal, tool wall, heavy workbench, blank sign board | 16 x 11 x 9 |
| hub_chariot | Old food cart on four wheels, faded green paint, red and white striped awning, wooden counter | 10 x 9 x 6 |
| hub_feu | Low round stone and scrap metal fire pit with stacked burnt logs, no flames | 6 x 3 x 6 |
| hub_canape | Broken red sofa found in the trash, torn fabric, one missing cushion | 9 x 3,5 x 4 |
| hub_touret | Wooden cable spool used as a table | 5 x 3 x 5 |
| hub_bidon | Old rusty oil drum | 2,5 x 3,5 x 2,5 |
| hub_eolienne | Old farm windmill on a metal lattice tower, rusty blades | 8 x 26 x 6 |
| hub_grue | Small rusty junkyard crane with a cab and a long arm, hook hanging | 8 x 30 x 24 |
| hub_epave | Crushed old car wreck, no wheels, no windows, rust | 7 x 4 x 13 |
| hub_tas_ordures | Pile of trash bags, broken wood, tires and scrap metal | 9 x 5 x 7 |
| hub_panneau_quetes | Large wooden notice board with a small metal roof, empty board | 9 x 8 x 1 |

**Tous les textes restent dans le jeu** (« Boutique », « Atelier »…) : Meshy écrit mal. Demande toujours des panneaux vides.

---

## 4. Le manoir
Le canapé, l'armoire, le lit, la bibliothèque, la commode, les portes et les fenêtres ont déjà été refaits (version 38 et suivantes). Voici ce qui reste en cubes.

**Style du lieu :**

    Old hunting manor style, dark walnut wood, deep red velvet, aged brass, warm and unsettling.

| Nom | Phrase | Taille | Nombre dans la map |
|---|---|---|---|
| manoir_applique | Small brass wall sconce with a cream glass shade | 1,3 x 1,8 x 0,9 | 15 |
| manoir_plante | Dry dying fern in a cracked clay pot | 1,7 x 2,8 x 1,7 | 14 |
| manoir_chaise_bascule | Old wooden rocking chair with a red tartan blanket | 4,3 x 5,5 x 4,8 | 9 |
| manoir_plan_travail | Old kitchen counter with cupboards below and a thick worn wooden top | 7 x 5 x 3,2, long | 7 |
| manoir_chaise | Simple old wooden dining chair | 2,3 x 4,4 x 2,3 | 7 |
| manoir_chevet | Small walnut nightstand with one drawer | 2 x 2,9 x 2 | 5 |
| manoir_gueridon | Small round pedestal side table, dark wood | 2,2 x 3,3 x 2,2 | 4 |
| manoir_table | Long farmhouse dining table, scratched | 7,8 x 3 x 4,6 | 2 |
| manoir_bureau | Antique writing desk with drawers and green leather top | 7 x 3,2 x 3,3 | 2 |
| manoir_trophee | Mounted deer head with large antlers on a wooden plaque | 2,7 x 5 x 2,5 | 2 |
| manoir_poele | Black cast iron wood stove with a tall chimney pipe | 4,2 x 11 x 4,2, très haut | 1 |
| manoir_cuisiniere | Antique black cast iron kitchen range, brass rails | 3,3 x 4,5 x 3,5 | 1 |
| manoir_baignoire | Long wooden bathtub with copper bands, **open and empty inside** | 9 x 2,7 x 5,1 | 1 |
| manoir_ours | Taxidermy standing brown bear holding a small tray, dusty fur | 5,1 x 6,6 x 4,9 | 1 |

## 5. Le château hanté
Ici, tout est à faire. C'est la map qui y gagnera le plus.

**Style du lieu :**

    Haunted medieval castle style, cold grey stone, black iron, dark oak, faded midnight blue cloth.

| Nom | Phrase | Taille | Nombre |
|---|---|---|---|
| chateau_torche | Black iron wall torch holder with burnt wood | 1,2 x 2,5 x 0,7 | 24 |
| chateau_ossuaire | Tall stone shelf niche packed with skulls and bones | 5,9 x 9,1 x 1,9 | 15 |
| chateau_brasero | Iron brazier on three legs, full of dead charcoal | 2,6 x 4,1 x 2,6 | 14 |
| chateau_coffre | Iron-bound medieval oak chest, closed | 3,7 x 3,3 x 2,4 | 13 |
| chateau_colonne | Round gothic stone column with a carved capital and a square base | 4 x 13 x 4 | la nef |
| chateau_siege | High-backed medieval lord chair, carved black oak, torn blue velvet | 4,4 x 8,2 x 4,2, dossier très haut | 9 |
| chateau_vierge_de_fer | Iron maiden standing slightly open, rusted, dark inside | 2,6 x 8,9 x 1,7 | 4 |
| chateau_candelabre | Tall floor candelabra, black iron, melted candles | 3 x 6,8 x 1,8 | 4 |
| chateau_lit | Four-poster medieval bed, midnight blue canopy, **empty space under the bed** | 6,8 x 9,5 x 9,8 | 4 |
| chateau_gisant | Stone tomb with a sleeping knight statue lying on top, hands on his sword | 10 x 3,5 x 3,7, long et bas | 2 |
| chateau_lustre | Round black iron chandelier with candles and chains | 7,9 x 7,6 x 7,9 | 2 |
| chateau_orgue | Tall gothic pipe organ, blackened carved wood, tarnished metal pipes, broken keyboard | 6,2 x 23 x 11,5, très haut | 1 |
| chateau_trone | Gothic royal throne on a small stone step, black carved wood, torn red velvet | 5 x 9 x 5 | 1 |
| chateau_chaudron | Large black cauldron hanging over dead embers on an iron stand | 3,2 x 5,4 x 3,7 | 1 |
| chateau_ratelier | Wooden weapon rack with old swords and spears | 4,2 x 7,9 x 1,8 | 1 |
| chateau_porte | Heavy arched oak castle door with iron straps and a ring handle, door panel only | 6,6 x 8 x 0,8 | partout |

Pas d'armure de chevalier : celle du jeu est déjà faite.

## 6. Les Backrooms
Le contraire du château : **banal, propre de loin, dérangeant de près.** Peu d'objets, c'est voulu.

**Style du lieu :**

    Abandoned 1990s office style, yellowed beige plastic, dull grey metal, damp stains, boring and unsettling.

| Nom | Phrase | Taille | Nombre |
|---|---|---|---|
| backrooms_chaises | Stack of three old office visitor chairs, brown fabric, metal legs | 2,5 x 5,4 x 2,3 | 12 |
| backrooms_classeur | Grey metal filing cabinet with drawers, one slightly open, dents | 3,7 x 3,3 x 2,2 | 10 |
| backrooms_rayonnage | Metal storage shelf with plain cardboard boxes | 5,8 x 8,8 x 1,9 | 6 |
| backrooms_fauteuil | Worn brown leather waiting room armchair | 3,8 x 4,8 x 4,3 | 6 |
| backrooms_neon | Square ceiling office light panel, yellowed plastic cover, metal frame | 4 x 0,4 x 4, plat | partout |
| backrooms_vestiaires | Row of grey metal lockers, closed doors, rust at the bottom | 2,6 x 7,6 x 1,7 | 4 |
| backrooms_photocopieur | Large 1990s office photocopier, beige plastic | 3,2 x 3,5 x 4 | 3 |
| backrooms_table_reunion | Long meeting table made of two joined desks, **empty space underneath** | 6,1 x 4 x 9,2 | 2 |
| backrooms_canape | 1990s brown leather waiting room sofa, stained | 10,3 x 3,9 x 3,8 | 2 |
| backrooms_fontaine | Old office water cooler, yellowed plastic, empty bottle | 3,8 x 7 x 3,5 | 2 |
| backrooms_ordinateur | Office desk with an old beige CRT computer, black screen | 6,4 x 5,8 x 2,8 | 2 |
| backrooms_armoire | Grey metal office cabinet, two closed doors | 4 x 7,9 x 2,2 | 1 |
| backrooms_telephone | Old beige office phone on a small table, handset hanging off | 2,8 x 3,4 x 1,8 | 1 |
| backrooms_distributeur | 1990s vending machine, dirty glass, almost empty | 5 x 8 x 4 | 1 |

---

## 7. Murs, sols et plafonds : pas dans Meshy
Il faut des **images qui se répètent**, à demander à une IA d'images, carrées, 1 024 x 1 024 :

    Seamless tileable texture, flat front view, even lighting, no shadows, no objects, realistic: [matière]

| Nom | Matière |
|---|---|
| hub_mur | dark walnut wood wall panels |
| hub_tole | rusty dark red corrugated metal |
| hub_beton | cracked wet concrete with oil stains |
| chateau_mur | cold grey castle stone blocks with dark mortar |
| chateau_sol | worn uneven stone floor slabs |
| backrooms_mur | faded yellow 1990s wallpaper with a subtle pattern, light damp stains |
| backrooms_sol | old damp beige office carpet |
| backrooms_plafond | stained white office ceiling tiles |

Pour vérifier : pose l'image deux fois côte à côte. Si on voit la couture, refais-la.

## 8. À vérifier avant de m'envoyer un objet
- Il est seul, sans sol ni mur collé derrière.
- Il a la bonne forme générale (haut, long ou plat, comme dans le tableau).
- Les lits et la table de réunion sont **vides dessous**, la baignoire est **creuse** : les ratons s'y cachent.
- Aucune lettre, aucune marque.
- Le dos n'est pas fondu ou troué.

Je m'occupe du reste : réduction des triangles, taille exacte, pose dans le jeu à la place des anciens. Les cachettes, les passages et le chemin du chasseur ne changent pas.

## Droits
Aucune image tirée d'un autre jeu ou d'un film comme modèle. Vérifie que ta formule Meshy autorise un jeu qui gagne de l'argent.
