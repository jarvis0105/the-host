# Cahier des charges des deux HUD

Code : `Hud.client.luau` (les écrans), `Interface.luau` (police, couleurs, dessins), `Client.client.luau` (boutons au doigt).
Le HUD ne fait que lire ce que le serveur publie. Il n'ajoute ni règle, ni événement, ni attribut côté serveur.

## Règles communes
- **Sobre, depuis l'étape 24** (demande du créateur : « peu d'HUD enfantin ») : du texte crème et des traits fins, posés sur les bords noirs de l'image. Ni plaque, ni portrait, ni dessin de personnage.
- Police : Special Elite (machine à écrire) pendant la manche, Denk One dans les menus et à la décharge. Tailles : `GEANT, GROS, MOYEN, PETIT` en haut de `Hud.client.luau`.
- Marge de 28 px. La même information n'apparaît jamais deux fois.
- **Le centre reste libre.** La consigne se montre 8 s quand elle change, puis s'efface. Le danger ne s'écrit jamais (« COUCOU ! » et ses voisines retirées par le créateur le 24 décembre 2026) : bords, cœur, souffle et radar le disent.
- Crème = information. Jaune = objectif, recharge active, aide, touche. Ambre = il approche. Rouge = danger. Gris = éteint ou absent.
- Capacités : nom, icône, touche dessous, sans tuile ; active = icône jaune ; en recharge, les secondes à la place de l'icône et un trait qui se remplit.
- Une animation répond toujours à un changement et dure moins d'une seconde.

## Cerf : prédateur, silencieux
| Zone | Contenu | Lit |
|---|---|---|
| Autour du centre | Un arc par bruit entendu dans le dos ou sur le côté (trois au plus, quatre secondes), avec sa distance ; rien si le bruit est devant : la maison le montre déjà | effets `bruit` et `leurre` |
| Haut centre | Temps et butin perdu en rouge | `Reste`, `Livres`, `Quota` |
| Haut gauche | Le nom du chasseur ; dessous, trois barres : un raton est près | `Proximite` |
| Haut droite | Un nom par raton : seul s'il est libre, sinon suivi de son état (« à terre, 9 s », « en cage », « éliminé ») ; dessous, la consigne | `Statut`, `DeboutA` |
| Bas centre | Cinq capacités, aux noms, icônes et couleur du chasseur (`Chasseurs`, `Config.luau`) ; leurs explications pendant le réveil seulement | `Recharge1..5`, `Pieges`, `Embuscade`, `EmbuscadeFin` |
| Dans la maison | Lueur ambre d'un raton au sac plein ou qui porte le gros lot, rouge d'un raton à terre ; rien s'il est discret ou caché | `Sac`, `SacMax`, `Porte`, `Statut`, `Allure`, `Cache` |
| Réveil | Paupières qui s'ouvrent, petit compte à rebours | `Reveil` |

## Ratons : les mêmes traits, sans dessin
| Zone | Contenu | Lit |
|---|---|---|
| Haut gauche | Un nom par copain, et ses cœurs, « à terre, 9 s » ou « en cage » ; sur téléphone, mes cœurs au-dessus | `Classe`, `Vie`, `Statut`, `DeboutA` |
| Haut centre | Temps et butin livré en jaune | `Livres`, `Quota` |
| Tout l'écran | Gauche, droite et haut ambre quand le cerf approche, rouges quand il est là, avec un éclair et une caméra saccadée. Rien en bas, pas de dessin. | `Danger` |
| Haut droite | Plan sur papier ; dessous, la consigne : pour un raton, toujours là, elle dit quoi faire maintenant (chercher, livrer, sac plein) ; pour le chasseur, huit secondes. L'aide des premières parties prend sa place 10 s, liseré jaune, sauf en cage. | positions, `Sac`, `Consigne` |
| Bas gauche | Flèche et distance de la camionnette, si le sac n'est pas vide ou si on porte le gros lot | position, `Porte` |
| Bas centre | Mes cœurs (effacés s'ils sont pleins, 16 s après l'arrivée), le souffle en un trait ; un mot sur le bruit seulement en courant, en étant discret ou en portant seul le gros lot ; quatre capacités | `Allure`, `Porte`, `Endurance`, `Recharge1` |
| Bas droite | Le sac, sur une ligne : dessin, places, valeur ; effacé s'il est vide. Le nom du gros lot reste au-dessus tant qu'on le porte. | `Sac`, `SacMax`, `Porte` |

## Téléphone
- Boutons ronds de 53 px (62 px pour l'action principale), en deux arcs autour du **saut de Roblox**, qu'il ne faut jamais recouvrir. Réglages : `arc` et `angle` dans `creerAction`, `Client.client.luau`.
- Recharge : un anneau de traits autour du bouton, les secondes au centre.
- **La même grille que l'ordinateur** : équipe en haut à gauche, temps au centre, plan à droite. Deux écarts, à cause des pouces : le sac se range sous le plan, la flèche de la camionnette disparaît (le plan suffit).

## Menus et hub
- Les mêmes plaques et tuiles que le HUD, tirées de `Interface.luau` : `UI.panneau`, `UI.lisere`, `UI.bouton`, `UI.choix`. Ne pas refaire un style à part dans un menu.
- Un seul bouton jaune plein par écran pour l'action principale ; dans un choix, l'option retenue est jaune.
- Pas de bois dans le HUD : ardoise (`UI.H.CHARBON`), ambre pour le butin et la camionnette, rouge et orange pour le cerf. Le bois se fond dans la maison.
- Boutique : fond neutre, la couleur vient de la rareté.
- Boutons secondaires couleur bois brûlé (`C.CUIR`) cernés d'ambre, titre de fenêtre sur une planche. Le ruban jaune et noir est réservé à la page Admin.
- Victoire, défaite, capture : une scène 3D fixe d'un côté, le texte de l'autre.
- Une fenêtre ouverte assombrit la place et cache le bandeau du haut. Au doigt, elle prend toute la hauteur.

## À ne pas changer
Polices, palette, centre libre, séparation nette des deux rôles.
