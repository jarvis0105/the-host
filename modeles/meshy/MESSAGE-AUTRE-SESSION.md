# À faire : améliorer la map, le hub, les monstres et les ratons de « Don't Wake the Deer »

Tu reçois un jeu Roblox déjà jouable (version 48). C'est une horreur-comédie : un chasseur contre un à quatre ratons voleurs. Je te demande des **modèles 3D en .glb** pour le rendre plus beau. Une autre session Claude les découpe, les réduit et les pose dans le jeu.

## Regarde d'abord
- `apercus/lieux-45.jpg` et `plans-45.jpg` : les trois maps, de l'intérieur et vues de dessus
- `apercus/hall.jpg` et `place.jpg` : le hub
- `apercus/gueule-48.jpg`, `scp-46.jpg`, `cri-47.jpg`, `bouffon-42.jpg` : les monstres
- `apercus/raton.jpg` et `ratons-skins.jpg` : les ratons actuels, en cubes
- `consignes/MESHY-MAPS-ET-HUB.md` : la liste des objets, avec tailles et styles
- `consignes/MESHY-MAPS-ET-RATONS.md` : la description des ratons

## Par ordre de priorité
1. **Le raton de base.** C'est le héros et il est encore en cubes. Un seul modèle d'abord ; les trois autres classes viendront après.
2. **Le hall du hub :** lustre, cheminée, rampe d'escalier, bannières (centre vide), pickup rouillé.
3. **Le château :** colonne de 24 studs, balustrade, orgue, siège de seigneur, torche, ossuaire.
4. **Les Backrooms :** peu d'objets, banals et dérangeants (photocopieur, classeur, fontaine à eau, néon).
5. **Le manoir :** chaise à bascule, plan de travail, poêle.
6. **Les monstres :** ils viennent d'être refaits. Ne change ni leur allure ni leurs proportions. Une seule amélioration utile : la lèvre du haut du cerf (`modeles/cerf.glb`, pièce `Head`), qui a des lambeaux et des dents peintes.

## Règles techniques
- Un fichier .glb par objet, textures incluses (couleur, relief, rugosité), 2 048 pixels au plus.
- **Triangles :** 500 à 6 000 par objet, 15 000 au plus pour le raton entier. Roblox refuse plus de 20 000 par morceau, et le jeu doit rester fluide sur téléphone.
- Échelle : 1 unité = 1 stud. Un raton fait environ 5 studs. Les tailles sont dans la liste.
- Objet posé à l'origine, dessous à hauteur 0, face vers l'avant (-Z), Y vers le haut.
- Faces tournées vers l'extérieur : Roblox n'affiche pas l'envers.
- Les lits, les tables de réunion et les baignoires doivent rester **vides dessous ou dedans** : les ratons s'y cachent.
- **Raton :** debout, bras écartés à 45°, mains ouvertes et vides, queue écartée des jambes. Nu : les tenues viennent de la boutique. Si tu le découpes : `Head`, `UpperTorso`, `LowerTorso`, puis `Left` et `Right` + `UpperArm`, `LowerArm`, `Hand`, `UpperLeg`, `LowerLeg`, `Foot`, et `Tail`.

## Style
- Décor semi-réaliste travaillé : bois veiné, métal usé, lumière chaude dedans, nuit bleue dehors.
- 70 % horreur, 20 % fantaisie drôle, 10 % surnaturel. Ni pastel, ni enfantin.
- **Peu d'objets.** On vient d'en retirer plus d'un tiers, les maps étaient encombrées. Remplace, n'ajoute pas.
- Les trois maps doivent rester très différentes : une maison, une cathédrale, un labyrinthe.

## À ne pas faire
- Copier un modèle ou une image d'un autre jeu ou d'un film, ou utiliser une marque.
- Refaire les murs, les escaliers ou les plans : les passages, les cachettes et le chemin du chasseur en dépendent.
- Mettre du texte sur les objets : il est écrit dans le jeu.
- Modifier les scripts : le code est tenu par l'autre session.

## Pour commencer
Fais **trois modèles de test** : le raton de base, le lustre du hall et la colonne du château. Montre-les en image sous plusieurs angles et donne les .glb. On les essaie dans le jeu avant de faire la suite.
