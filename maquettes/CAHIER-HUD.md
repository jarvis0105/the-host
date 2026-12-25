# Cahier des charges des deux HUD

Code : `Hud.client.luau` (les écrans), `Interface.luau` (police, couleurs, dessins), `Client.client.luau` (boutons au doigt).
Le HUD ne fait que lire ce que le serveur publie. Il n'ajoute ni règle, ni événement, ni attribut côté serveur.

## Règles communes (version 73, le dossier du casse)
- **Le papier se lit, le ruban se clique, le surligneur dit ce qui est choisi.** Pas d'exception : un texte sur ruban noir est un état court, une phrase va sur du papier.
- En partie : des étiquettes de plastique, larges comme leur texte, lisibles devant n'importe quel mur. Ni portrait, ni dessin de personnage.
- Polices : Special Elite titre, Roboto Condensed se lit, Roboto Mono gras sur les rubans (capitales), Permanent Marker sous les photos.
- Marge de 28 px. La même information n'apparaît jamais deux fois.
- **Le centre reste libre.** Le danger ne s'écrit jamais (« COUCOU ! » et ses voisines retirées par le créateur le 24 décembre 2026) : bords, cœur et souffle le disent.
- Ruban noir = état. Jaune = action principale, plein, en cage. Rouge = danger. Gris = éteint. Vert = équipé, gagné.
- Une animation répond toujours à un changement et dure moins d'une seconde.

## Cerf : prédateur, silencieux
| Zone | Contenu | Lit |
|---|---|---|
| Autour du centre | Un arc par bruit entendu dans le dos ou sur le côté (trois au plus, quatre secondes), avec sa distance ; rien si le bruit est devant : la maison le montre déjà | effets `bruit` et `leurre` |
| Haut centre | Temps sur une étiquette (rouge à la fin), une case par objet dessous : rouge, perdu | `Reste`, `Livres`, `Quota` |
| Haut gauche | Le nom du chasseur ; dessous, trois barres : un raton est près | `Proximite` |
| Haut droite | Un nom par raton : seul s'il est libre, sinon suivi de son état (« à terre, 9 s », « en cage », « éliminé ») ; dessous, la consigne | `Statut`, `DeboutA` |
| Bas centre | Cinq capacités, aux noms, icônes et couleur du chasseur (`Chasseurs`, `Config.luau`) ; leurs explications pendant le réveil seulement | `Recharge1..5`, `Pieges`, `Embuscade`, `EmbuscadeFin` |
| Dans la maison | Lueur ambre d'un raton au sac plein ou qui porte le gros lot, rouge d'un raton à terre ; rien s'il est discret ou caché | `Sac`, `SacMax`, `Porte`, `Statut`, `Allure`, `Cache` |
| Réveil | Paupières qui s'ouvrent, petit compte à rebours | `Reveil` |

## Ratons : les mêmes traits, sans dessin
| Zone | Contenu | Lit |
|---|---|---|
| Haut gauche | Une étiquette par raton, la mienne d'abord : noire, rouge blessé, jaune en cage, grise éliminé | `Vie`, `Statut` |
| Haut centre | Temps, cases du butin livré en jaune ; dessous, le sommeil du chasseur | `Livres`, `Quota` |
| Tout l'écran | Gauche, droite et haut ambre quand le cerf approche, rouges quand il est là, avec un éclair et une caméra saccadée. Rien en bas, pas de dessin. | `Danger` |
| Haut droite | Plan sur papier ; dessous, la consigne sur une note déchirée, jaune quand c'est une aide : pour un raton, toujours là, elle dit quoi faire maintenant (chercher, livrer, sac plein) ; pour le chasseur, huit secondes. L'aide des premières parties prend sa place 10 s, sauf en cage. | positions, `Sac`, `Consigne` |
| Bas gauche | Flèche et distance de la camionnette, si le sac n'est pas vide ou si on porte le gros lot | position, `Porte` |
| Bas centre | Le souffle ; un mot sur le bruit seulement en courant, en étant discret ou en portant seul le gros lot ; « Lancer » si j'ai un objet | `Allure`, `Porte`, `Endurance`, `Recharge1` |
| Bas droite | Le sac : une case par place, le compte, la valeur ; l'étiquette jaunit quand il est plein, s'efface quand il est vide. Le nom du gros lot reste au-dessus tant qu'on le porte. | `Sac`, `SacMax`, `Porte` |

## Téléphone
- Boutons ronds de 53 px (62 px pour l'action principale), en deux arcs autour du **saut de Roblox**, qu'il ne faut jamais recouvrir. Réglages : `arc` et `angle` dans `creerAction`, `Client.client.luau`.
- Recharge : un anneau de traits autour du bouton, les secondes au centre.
- **La même grille que l'ordinateur** : équipe en haut à gauche, temps au centre, plan à droite. Deux écarts, à cause des pouces : le sac se range sous le plan, la flèche de la camionnette disparaît (le plan suffit).

## Menus et hub
- La fenêtre : une chemise kraft, le titre sur son onglet, une feuille dedans. Composants dans `Interface.luau`, ne pas refaire un style dans un menu : `UI.feuille`, `UI.filet`, `UI.regle`, `UI.choix`, `UI.bouton`, `UI.bande`, `UI.tampon`, `UI.imprime`.
- Un seul ruban jaune par écran, pour l'action principale.
- Les images 3D sont des photos au bord blanc (`cliche`, `Menu.client.luau`), légèrement de travers ; un trombone au plus par feuille.
- Icônes à l'encre sur le papier. En couleur seulement dans les vignettes de la boutique, où la couleur distingue deux skins.
- Un tampon se réserve à un résultat : rareté, « Payée », « Pris », « À toi ! ».
- Le ruban jaune et noir est réservé à la page Admin.
- Une fenêtre ouverte assombrit la place. Au doigt, elle prend toute la hauteur.

## À ne pas changer
Centre libre, séparation nette des deux rôles, les trois matières et leur sens.
