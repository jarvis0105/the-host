# Trash Bandits : contexte de reprise

État au 22 décembre 2026. À lire en premier pour continuer, seul ou avec Claude. Le fonctionnement du jeu (touches, règles, publication) est dans le [README](README.md), les règles des écrans de jeu dans le [cahier du HUD](maquettes/CAHIER-HUD.md).

## Objectif
- **Gagner de l'argent avec Roblox**, si possible en passif : Robux gagnés, puis convertis (DevEx). C'est un premier jeu, fait par un débutant en Roblox et en Luau.
- **Le jeu :** horreur-comédie à plusieurs. Un cerf chasseur contre un à quatre ratons voleurs, tous joués par de vraies personnes.
- **Le modèle économique :** cosmétiques et pièces. Rien de payant ne doit rendre plus fort.
- **Le niveau visé :** « un vrai jeu », détaillé et beau, qui reste fluide sur PC et sur téléphone.

## Comment on en est arrivé là
1. Premier concept, « Vole un moteur », abandonné.
2. « Pas chez moi ! » : un propriétaire contre des intrus, dans le genre de *None of Your Business*, sans le copier.
3. Le propriétaire devient un cerf monstrueux et les intrus des ratons laveurs : c'est **Trash Bandits**. Le fichier du jeu et la sauvegarde gardent l'ancien nom (`PasChezMoi`).
4. Les trois lots du cerf : clarté et justice, sensations, spectacle.
5. Deux HUD séparés, un par rôle.
6. Refonte du hub, de la maison et des menus d'après [cette image](maquettes/reference-refonte.webp). C'est la dernière étape faite.

## Audit

### Ce qui est solide
- **Boucle complète :** vol, transport, dépôt, mise à terre, capture, cage, sauvetage, résultats. Une manche dure 5 minutes.
- **Le serveur décide de tout :** butin, coups, captures, gains, achats, quêtes.
- **Sauvegarde :** un seul serveur à la fois tient la fiche d'un joueur, donc ni perte ni doublon de pièces.
- **Achats :** rien n'est donné avant la confirmation de Roblox et l'écriture de la fiche.
- **Contenu :** 5 capacités pour le cerf, 4 classes de ratons, 37 articles, cadeau quotidien, 3 quêtes par jour, codes, classement, salons privés, chat vocal.
- **Vérification :** les contrôles automatiques passent (syntaxe, manches, achats et quêtes, écrans, effets, gestes, construction), et la place contient bien les 12 scripts de ce dossier.

### Ce qui n'a jamais été vérifié
La version actuelle n'a **jamais tourné dans Roblox**. Les images du dossier `apercus` sont calculées en dehors du jeu. Restent à voir en vrai : l'apparence, la fluidité, le téléphone, la manette, une partie à plusieurs, la voix, la sauvegarde, les animations et les sons.

### Risques, du plus grave au moins grave
| # | Risque | Détail |
|---|---|---|
| 1 | **Fluidité** | Maison : environ 5 400 pièces et 68 lampes. Hub : environ 2 700 pièces et 18 lampes. Avant la refonte : 4 500 et 48, 2 500 et 21. |
| 2 | **Il faut 2 joueurs** | Au lancement, un visiteur seul attendra puis partira. L'entraînement solo a été retiré à la demande du créateur. |
| 3 | **Pas de tutoriel** | Une phrase au début, les capacités du cerf expliquées pendant son réveil, un panneau de règles au hub. |
| 4 | **Équilibre non testé** | Le cerf ne sent plus les ratons cachés, et un raton discret seulement à moins de 14 studs. Si c'est trop dur pour lui : `PorteeDiscret` dans `Config.luau`. |
| 5 | **Luminosité** | L'éclairage « Realistic » de Roblox peut être plus sombre ou plus clair que les aperçus. |
| 6 | **Objets utiles en Robux** | Les boules puantes et les fromages s'achètent aussi en pièces, mais ils aident en partie. À surveiller. |
| 7 | **Triche** | Les téléportations et la vitesse sont contrôlées, pas la traversée des murs. |
| 8 | **Script presque plein** | `Maison.server.luau` : environ 197 000 caractères sur 200 000, et environ 192 variables de premier niveau sur 200. Sortir du code avant d'en ajouter. |

## Décisions à respecter

**Jeu**
- Le cerf est toujours un vrai joueur, jamais une IA. Ses cinq capacités restent.
- Quatre ratons au plus : les cages, les quotas et l'équilibre sont prévus pour ce nombre.
- Pas d'entraînement solo guidé, pas d'endurance pour le cerf, pas de nouvelle architecture.
- La maison doit servir aux deux camps.
- Ne supprimer ni mécanique, ni sauvegarde, ni script qui marche.

**Style**
- Comédie horreur sombre, ni pastel ni enfantine. Personnages cubiques, matières travaillées, lumière chaude dans la maison, nuit bleue dehors.
- Ratons sans vêtements. Cerf façon wendigo : grande ramure couleur os, yeux rouges.
- Violet en petites touches seulement. Pas de pierres rondes en guise de chemin.
- Écrans épurés : anthracite, jaune pour agir, rouge pour le danger, une seule police (Denk One), icônes dessinées maison, aucun emoji.

**Honnêteté et droits**
- Ne pas copier un jeu existant, ni utiliser une marque.
- Ne rien afficher qui n'existe pas : pas de gemmes, de « Manoir hanté » ni de « +20 % de Robux ».
- Le seul avantage du VIP est « Pièces gagnées x2, pour toujours ».

## Reste à faire
1. **Ouvrir la place dans Roblox** et regarder la fluidité, la luminosité et le téléphone. Corriger ça avant toute nouveauté.
2. **Jouer à 3 ou 4 vraies personnes**, puis équilibrer avec `Config.luau`.
3. **Trouver une réponse au joueur seul** (risque 2) et ajouter une aide de première partie.
4. **Créer les 2 passes et les 5 produits** dans le Creator Hub, puis recopier leurs numéros dans `Config.luau`. À 0, le jeu affiche « Bientôt ».
5. **Changer les codes cadeaux** en haut de `Economie.luau`, puis publier (étapes dans le README).
6. Ensuite seulement : des succès, puis le suivi du retour des joueurs après 1 et 7 jours.

## Reprendre le travail
- **Roblox Studio ralentit beaucoup le PC** (6 Go de mémoire) : ne pas l'ouvrir sans raison. Les outils ci-dessous s'en passent.
- Il faut Node.js. Blender sert aux vues 3D, Chrome et Python (avec Pillow) aux images des écrans.
- Se placer dans `outils/` avant de lancer une commande.

| Commande | Effet |
|---|---|
| `node verif.mjs` | Relit les 12 scripts : syntaxe et noms inconnus |
| `node test_manche.mjs` | Joue des manches simulées |
| `node test_eco.mjs` | Codes, achats, quêtes |
| `node test_hud.mjs`, `test_client.mjs`, `test_gestes.mjs` | Écrans de jeu, effets, gestes du cerf |
| `node maison_run.mjs` | Construit la maison et le hub, et écrit les fichiers pour Blender |
| `bash planche.sh accueil raton cerf-tel` | Images des écrans dans `outils/ecrans/` |
| `bash rendre.sh ecrans/x.png decor.json 0,8,166 0,14,104 19 eevee vite terre` | Vue 3D du hub (après `maison_run.mjs`) |
| `node ecrire_place.mjs` | Met les 12 scripts dans `PasChezMoi.rbxl`, **Studio fermé** |
| `node lire_place.mjs` | Doit afficher 12 fois « identique » |

- L'ordre habituel : modifier un script, lancer les contrôles, `ecrire_place`, `lire_place`, puis commit.
- `ecrire_place` ne sait pas ajouter un treizième script : il faut le créer une fois dans Studio. Il reconnaît chaque script à sa première ligne, à ne pas changer.
- Pour une modification faite dans Studio, recopier le script dans ce dossier, sinon la prochaine écriture l'effacera.
