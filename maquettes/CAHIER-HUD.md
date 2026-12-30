# Cahier des charges des deux HUD

> Version 124 : le chasseur voit ses deux mains, plus de paupières au départ ; au hall, vote et temps tout en haut, couleurs vives (`apercus/hall-124.jpg`).
> Version 110 : plus aucune phrase en partie, pour personne. Le temps, un point par survivant, la poche, une ligne en bas. Le reste s'entend. Ce qui suit et qui parle d'alertes, de noms ou de capacités est ancien.

Code : `Hud.client.luau` (les écrans), `Interface.luau` (police, couleurs, dessins), `Client.client.luau` (boutons au doigt).
Le HUD ne fait que lire ce que le serveur publie. Il n'ajoute ni règle, ni événement, ni attribut côté serveur.

## Règles communes en partie (version 79)
- **Rien ne s'affiche s'il ne sert pas maintenant.** Souffle plein, sac vide, copains en forme, consigne déjà lue : l'écran se vide.
- Ni plaque (sauf un fond translucide derrière le temps, version 82), ni plan, ni liste de joueurs, ni portrait. Un léger fondu sombre derrière la consigne et le sac.
- Une police, Oswald (version 93), en 34, 27, 20 et 17. Des traits de 3 px. Marge de 28 px.
- Une information ne se dit qu'une fois : des traits **ou** un nombre.
- Blanc = information. Ambre = butin, copain pris. Rouge = danger. Gris = fini ou secondaire.
- **Le centre reste libre.** Le danger ne s'écrit jamais (« COUCOU ! » et ses voisines retirées par le créateur le 24 décembre 2026).
- Une animation répond toujours à un changement et dure moins d'une seconde.

## Cerf : prédateur, silencieux
| Zone | Contenu | Lit |
|---|---|---|
| Autour du centre | Un arc par bruit entendu dans le dos ou sur le côté (trois au plus, quatre secondes), avec sa distance ; rien si le bruit est devant : la maison le montre déjà | effets `bruit` et `leurre` |
| Haut centre | Temps (rouge à la fin) ; dessous, ratons encore debout et valeur déjà sortie, en négatif | `Reste`, `Libres`, `Argent` |
| Haut gauche | Le nom du chasseur ; dessous, trois barres : un raton est près | `Proximite` |
| Haut droite | La consigne, huit secondes | `Consigne` |
| Bas centre | Une ligne rouge qui se remplit en 30 secondes : pleine, il voit où étaient les voleurs. Plus aucune capacité (version 110) | `Vision` |
| Dans la maison | Lueur ambre d'un raton au sac plein ou qui porte le gros lot ; rien s'il est caché | `Sac`, `SacMax`, `Porte`, `Statut`, `Cache` |
| Départ | Deux paupières qui s'ouvrent, sans texte | `Reveil` |

## Ratons : les mêmes traits, sans dessin
| Zone | Contenu | Lit |
|---|---|---|
| Haut gauche | Rien | |
| Haut centre | Temps ; dessous, la somme déjà sortie, en ambre ; au début, « Il part en chasse dans n s » | `Reste`, `Argent`, `Lache` |
| Tout l'écran | Gauche, droite et haut ambre quand le cerf approche, rouges quand il est là, avec un éclair et une caméra saccadée. Rien en bas, pas de dessin. | `Danger` |
| Haut droite | La consigne, ambre quand c'est une aide. L'aide des premières parties prend sa place 10 s. | `Sac`, `Consigne` |
| Bas gauche | Flèche et distance de la camionnette, si le sac n'est pas vide ou si on porte le gros lot | position, `Porte` |
| Bas centre | Le souffle ; dans une cachette, l'air qui reste ; un mot sur le bruit seulement en portant seul le gros lot ; « Lancer » si j'ai un objet | `Endurance`, `Air`, `Porte`, `Projectile` |
| Bas droite | Le sac : la valeur et un trait par place, ambre quand il est plein, effacés quand il est vide. Le nom du gros lot reste au-dessus tant qu'on le porte. | `Sac`, `SacMax`, `Porte` |

## Qui regarde
Éliminé, ou venu du hall avec L : le temps et la somme en haut, et en bas une seule barre : précédent, le nom, suivant, « Hall ». Un éliminé a en plus « Faire claquer un placard ». Rien pendant le film de fin.

## Téléphone
- Boutons ronds de 53 px (62 px pour l'action principale), en deux arcs autour du **saut de Roblox**, qu'il ne faut jamais recouvrir. Réglages : `arc` et `angle` dans `creerAction`, `Client.client.luau`.
- Recharge : un anneau de traits autour du bouton, les secondes au centre.
- **La même grille que l'ordinateur**, flèche de la camionnette comprise.

## Menus et hub
- **L'écran du hall** ([image](../apercus/ecrans-91.jpg)), d'après la maquette du créateur : le milieu reste libre. En haut à gauche, la fiche sur une seule ligne (visage, nom, niveau, chance d'être le chasseur, pièces) ; un clic ouvre le rôle et la difficulté. En haut au milieu, le vote sur trois photos et le temps. À droite, à mi-hauteur : Paramètres, Amis, Quitter, puis emotes, micro, pause, cadeau en icônes. En bas : Boutique, Inventaire, Quêtes, et « Je suis prêt », le seul bouton ambre.
- **La boutique** : une seule colonne de rayons qui défile ; l'article au milieu, grand, dans un rond de lumière dorée ; à droite, des vignettes de 58 px dont le contour dit la rareté, une coche verte sur ce qu'on possède ; « Acheter » plein, « Essayer » en simple contour.
- La fenêtre : une carte sombre aux coins arrondis, bord fin. Composants dans `Interface.luau`, ne pas refaire un style dans un menu : `UI.carte`, `UI.contour`, `UI.regle`, `UI.jauge`, `UI.badge`, `UI.bouton`, `UI.choix`.
- Un seul bouton ambre plein par écran, pour l'action principale. Ambre aussi pour ce qui est choisi, rouge pour le danger.
- Le résultat d'une partie : une carte en bas, sept secondes, sans rien bloquer. Jamais de grand écran de fin.
- Une fenêtre ouverte assombrit la place. Au doigt, elle prend toute la hauteur.

## À ne pas changer
Centre libre, séparation nette des deux rôles ; en partie, la sobriété ; dans les menus, une police, des cartes sombres, une couleur d'action.

**En partie, depuis la version 91** (remplace les emplacements décrits plus haut) : temps, état et survivants en haut au milieu ; sac, camionnette et fil à droite ; ligne d'endurance en bas au milieu.
