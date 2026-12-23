# Cahier des charges des deux HUD

Code : `Hud.client.luau` (les écrans), `Interface.luau` (police, couleurs, dessins), `Client.client.luau` (boutons au doigt).
Le HUD ne fait que lire ce que le serveur publie. Il n'ajoute ni règle, ni événement, ni attribut côté serveur.

## Règles communes
- Police : Denk One partout pendant la manche. Tailles : 40 (temps), 32 (sac), 28 (alertes de jeu), 20 (noms, consigne), 17 (détails, touches).
- Marge de 24 px. Plaques anthracite à liseré crème très léger, une par sujet. La même information n'apparaît jamais deux fois.
- **Le centre reste libre.** La consigne se montre 8 s quand elle change, l'alerte 2,2 s quand le danger monte, puis elles s'effacent.
- Crème = information. Jaune = objectif, recharge active, aide, touche. Ambre = il approche. Rouge = danger. Gris = éteint ou absent.
- Capacités : une tuile par capacité, icône, nom dessous (tous à la même taille), touche posée sur le bord ; active = icône jaune ; en recharge, les secondes sur un disque sombre et une barre.
- Une animation répond toujours à un changement et dure moins d'une seconde.

## Cerf : prédateur, silencieux
| Zone | Contenu | Lit |
|---|---|---|
| Bas gauche | Radar : la ramure donne la **distance**, la couronne et le point rouge la **direction** | `Proximite`, `Bruit`, effets `bruit` et `leurre` |
| Haut centre | Temps et butin perdu en rouge ; dessous, l'alerte brève | `Reste`, `Livres`, `Quota`, `Proximite` |
| Haut gauche | Portrait et « Le cerf » (caché sur téléphone) | |
| Haut droite | Une vignette par raton : rien s'il est libre, sinon un badge (secondes à terre, cage, croix) ; dessous, la consigne | `Statut`, `DeboutA` |
| Bas centre | Cinq capacités ; leurs explications pendant le réveil seulement | `Recharge1..5`, `Pieges`, `Embuscade`, `EmbuscadeFin` |
| Dans la maison | Lueur ambre d'un raton au sac plein ou qui porte le gros lot, rouge d'un raton à terre ; rien s'il est discret ou caché | `Sac`, `SacMax`, `Porte`, `Statut`, `Allure`, `Cache` |
| Réveil | Paupières qui s'ouvrent, petit compte à rebours | `Reveil` |

## Ratons : cartoon, chaleureux
| Zone | Contenu | Lit |
|---|---|---|
| Haut gauche | Ma plaque (liseré jaune), puis une par copain : cœurs, « À terre, 9 s » ou « En cage » | `Classe`, `Vie`, `Statut`, `DeboutA` |
| Haut centre | Temps et butin livré en jaune ; dessous, l'alerte brève et ses trois griffures | `Livres`, `Quota`, `Danger` |
| Tout l'écran | Gauche, droite et haut ambre quand le cerf approche, rouges quand il est là, avec un éclair et une caméra saccadée. Rien en bas, pas de dessin. | `Danger` |
| Haut droite | Plan sur papier ; dessous, la consigne : au départ, sac plein, ou envoyée par le serveur. Jamais pour redire la flèche. L'aide des premières parties prend sa place 10 s, liseré jaune, sauf en cage. | positions, `Sac`, `Consigne` |
| Bas gauche | Flèche et distance de la camionnette, si le sac n'est pas vide ou si on porte le gros lot | position, `Porte` |
| Bas centre | Souffle ; un mot sur le bruit seulement en courant, en étant discret ou en portant seul le gros lot ; quatre capacités | `Allure`, `Porte`, `Endurance`, `Recharge1` |
| Bas droite | Le sac, sur une ligne : dessin, places, valeur. Le nom du gros lot reste au-dessus tant qu'on le porte. | `Sac`, `SacMax`, `Porte` |

## Téléphone
- Boutons ronds de 53 px (62 px pour l'action principale), en deux arcs autour du **saut de Roblox**, qu'il ne faut jamais recouvrir. Réglages : `arc` et `angle` dans `creerAction`, `Client.client.luau`.
- Recharge : un anneau de traits autour du bouton, les secondes au centre.
- **La même grille que l'ordinateur** : équipe en haut à gauche, temps au centre, plan à droite. Trois écarts, à cause des pouces : le sac se range sous le plan, le radar du cerf sous son nom, la flèche de la camionnette disparaît (le plan suffit).

## Menus et hub
- Les mêmes plaques et tuiles que le HUD, tirées de `Interface.luau` : `UI.panneau`, `UI.lisere`, `UI.bouton`, `UI.choix`. Ne pas refaire un style à part dans un menu.
- Un seul bouton jaune plein par écran pour l'action principale ; dans un choix, l'option retenue est jaune.
- Pas de bois dans le HUD : ardoise (`UI.H.CHARBON`), ambre pour le butin et la camionnette, rouge et orange pour le cerf. Le bois se fond dans la maison.
- Boutique : fond neutre, la couleur vient de la rareté.
- Boutons secondaires couleur bois brûlé (`C.CUIR`) cernés d'ambre, titre de fenêtre sur une planche. Le ruban jaune et noir est réservé à la page Admin.
- Victoire, défaite, capture : une scène 3D fixe d'un côté, le texte de l'autre.
- Une fenêtre ouverte assombrit la place et cache le bandeau du haut. Au doigt, elle prend toute la hauteur.

## À ne pas changer
Têtes de ratons expressives, ramure du radar, sac à la couronne, police, palette, séparation nette des deux rôles.
