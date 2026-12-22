# Cahier des charges des deux HUD

Code : `Hud.client.luau` (les écrans), `Interface.luau` (police, couleurs, dessins), `Client.client.luau` (boutons au doigt).
Le HUD ne fait que lire ce que le serveur publie. Aucune règle, aucun événement et aucun attribut n'a changé.

## Règles communes
- Police : Denk One partout pendant la manche. Quatre tailles : 44 (temps, sac), 28 (alertes), 20 (étape, noms), 17 (détails, touches).
- Marge de 24 px. Plaques anthracite sans bordure, une par sujet. La même information n'apparaît jamais deux fois.
- Crème = information. Jaune = objectif, recharge active, aide. Rouge = danger seulement. Gris = éteint ou absent.
- Capacités : un rond sombre par capacité, icône crème, touche dedans en bas, nom au-dessus ; active = icône jaune ; en recharge, les secondes et une barre.
- Alerte : pastille rouge sombre, puis rouge vif au dernier niveau.
- Une animation répond toujours à un changement et dure moins d'une seconde.

## Cerf : prédateur, silencieux
| Zone | Contenu | Lit |
|---|---|---|
| Bas gauche | Radar et sa ramure (la ramure donne la **distance**), puis la **direction** du bruit | `Proximite`, `Bruit`, effets `bruit` et `leurre` |
| Haut centre | Temps, butin perdu en rouge, alerte « Un raton est proche » puis « Il est là ! » | `Reste`, `Livres`, `Quota`, `Proximite` |
| Haut gauche | Portrait et « Le cerf » (pas de cœurs, il n'en a pas ; caché sur téléphone) | |
| Haut droite | Une tête par raton (secondes à terre, en cage, éliminé), « 1 / 4 libre » ; dessous, l'objectif | `Statut`, `DeboutA` |
| Bas centre | Cinq capacités ; une explication à la fois | `Recharge1..5`, `Pieges`, `Embuscade`, `EmbuscadeFin` |
| Réveil | Paupières qui s'ouvrent, petit compte à rebours | `Reveil` |

## Ratons : cartoon, chaleureux
| Zone | Contenu | Lit |
|---|---|---|
| Haut gauche | Ma tête, ma classe, mes cœurs ; copains avec cœurs, ou « À terre : 9 s pour l'aider », « En cage : à libérer » | `Classe`, `Vie`, `Statut`, `DeboutA` |
| Haut centre | Temps, butin livré en jaune ; dessous, trois griffures et « Le cerf approche » | `Livres`, `Quota`, `Danger` |
| Tout l'écran | Quand le cerf approche : bords rouges et bois noirs qui se referment | `Danger` |
| Haut droite | Plan sur papier, puis l'objectif (une seule ligne, la prochaine étape) | positions, `Sac`, `Consigne` |
| Bas gauche | Direction de la décharge | position |
| Bas centre | Bruit et souffle, quatre capacités | `Allure`, `Endurance`, `Recharge1` |
| Bas droite | Le sac : places, valeur, objets qui dépassent | `Sac`, `SacMax` |

## Téléphone
- Boutons ronds de 53 px au moins, trois colonnes à droite, au-dessus du saut de Roblox. Les capacités s'y posent avec leur recharge.
- Radar en haut à gauche, plan en haut à droite, sac au centre : rien à lire sous les pouces.

## À ne pas changer
Têtes de ratons expressives, ramure du radar, sac à la couronne, police, palette, séparation nette des deux rôles.
