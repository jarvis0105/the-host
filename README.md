# Trash Bandits

Jeu Roblox d'horreur-comédie en multijoueur : **un cerf chasseur contre un à quatre ratons voleurs**, tous joués par de vraies personnes. Les ratons partent de la décharge, vident la maison et rapportent le butin. Le cerf les écoute, les met à terre et les capture.

**Pour reprendre le projet :** [CONTEXTE.md](CONTEXTE.md) (objectif, audit, décisions, reste à faire).

![Aperçu calculé hors de Roblox](apercus/refonte.jpg)

## Ouvrir le jeu
Ouvre **`PasChezMoi.rbxl`** dans Roblox Studio, puis **Play**. Seul, tu es un raton ; choisis « Plutôt cerf » dans JOUER pour être le cerf. À plusieurs : onglet Test → Clients et serveurs.

## Où va chaque script
| Fichier | Emplacement dans Studio | Type | Rôle |
|---|---|---|---|
| `Config.luau` | ReplicatedStorage → `Config` | ModuleScript | Tous les réglages, numéros des achats |
| `Catalogue.luau` | ReplicatedStorage → `Catalogue` | ModuleScript | Articles de la boutique |
| `Interface.luau` | ReplicatedStorage → `Interface` | ModuleScript | Couleurs, boutons, icônes |
| `Maison.server.luau` | ServerScriptService → `Maison` | Script | Maison, corps, déroulé des manches |
| `Partie.luau` | ServerScriptService → `Partie` | ModuleScript | Butin, vies, capacités, choix du cerf |
| `Economie.luau` | ServerScriptService → `Economie` | ModuleScript | Boutique, Robux, cadeau, quêtes, classement |
| `Sauvegarde.luau` | ServerScriptService → `Sauvegarde` | ModuleScript | Lecture et écriture des fiches |
| `Salon.luau` | ServerScriptService → `Salon` | ModuleScript | File publique, salons privés |
| `Hub.luau` | ServerScriptService → `Hub` | ModuleScript | Décharge de nuit (le hub), et kit de meubles de la maison |
| `Client.client.luau` | StarterPlayer → StarterPlayerScripts → `Client` | LocalScript | Vue, touches, animations, jumpscare |
| `Hud.client.luau` | StarterPlayer → StarterPlayerScripts → `Hud` | LocalScript | HUD du raton et HUD du cerf (règles dans `maquettes/CAHIER-HUD.md`) |
| `Menu.client.luau` | StarterPlayer → StarterPlayerScripts → `Menu` | LocalScript | Menus, boutique, inventaire, quêtes, paramètres, voix |

Les corps sont dans `ServerStorage.Modeles` ; `modeles/bandits.luau` les refabrique. Si tu changes le terrain dans `Maison`, augmente `TERRAIN_VERSION`.

## Touches
| Raton | | Cerf | |
|---|---|---|---|
| Maj | Courir (bruyant) | Clic | Coup de hache |
| Ctrl ou C | Discret (muet) | E | Capturer, ouvrir, fouiller |
| Clic | Frapper, lancer | 1 | Flair : traces fraîches |
| E | Voler, se cacher, relever un copain | 2 | Charge (gare aux murs) |
| G | Capacité de ta classe | 3 | Piège à loup (3 au plus) |
| T / H | Boule puante / fromage | 4 | Cadenas sur le butin proche |
| F / B | Lampe / emote | 5 | Embuscade : silence, puis coup double |

À la décharge : **M** ouvre le menu. En partie, **M** ouvre la pause (la partie continue) : paramètres et, pour les ratons, quitter la partie. Dans la boutique, **Essayer** fait porter un article douze secondes, sans rien enregistrer.

**Quêtes du jour** : trois par jour, les mêmes pour tous, payées toutes seules. La liste est `Quetes` dans `Config.luau` (texte, but, pièces) ; le serveur compte et paie dans `Economie.luau`. **Inventaire** : seulement ce qu'on possède, pour s'équiper ; l'établi de l'atelier l'ouvre aussi.

Codes cadeaux : la liste `CODES` est en haut de `Economie.luau` (`RATON` = 100 pièces, `POUBELLE` = 150). Un code par compte ; change-les avant de publier.

 **V** sert à parler si tu as choisi « Touche V ».

## Règles
- Manche de 5 min, de 2 à 5 joueurs. Le compte à rebours dure 15 s, 5 s si l'équipe est complète.
- Les ratons gagnent en rapportant 3 à 6 objets selon leur nombre. Au dernier objet, l'alarme laisse 90 s.
- Le **Diadème maudit** (un par manche) remplit un sac entier mais compte double ; le cerf est prévenu quand on le prend.
- Chaque livraison rend un cœur et tout le souffle. Avec un copain dans le cercle, elle vaut 25 % de plus.
- Le cerf gagne s'il capture tout le monde ou si le temps s'écoule.
- Quatre cœurs. À zéro, le raton est à terre 14 s : un copain peut le relever, le cerf peut le capturer. Première capture : cage à la cave. Deuxième : éliminé.
- **La maison sert aux deux camps.** Des lattes grincent dans les couloirs : le cerf entend un raton qui marche ou court dessus, pas un raton discret ; le raton entend le cerf, sauf en Embuscade. Chaque porte a sa voix, celle de la cave est en métal.
- **Cachettes** : armoires, dessous des lits, baignoires. Sous un lit ou dans une baignoire, on voit par une fente mais les yeux brillent, et le cerf peut fouiller avec E.
- Classes : **Costaud** (5 places), **Ombre** (peu bruyante), **Cerveau** (voit les prix), **Chaos** (faux bruits).
- Le cerf est choisi ainsi : ticket « Rôle : le cerf », puis volontaires, puis celui qui ne l'a pas été depuis le plus longtemps.
- Si quelqu'un part, son butin reste par terre et la partie continue. Si le cerf part, les ratons gagnent.

## Publier et configurer
1. Fichier → Publier sur Roblox. Nombre maximum de joueurs : **5**.
2. Paramètres du jeu → Sécurité → **activer l'accès aux API** (sauvegarde).
3. Paramètres du jeu → Communication → **activer le micro**. Seuls les comptes autorisés par Roblox ont la voix.
4. Remplir le questionnaire de contenu en déclarant le **sang** (cartoon) et la **peur**.
5. Classement : dans le Creator Hub, déclarer le magasin ordonné `TrashBandits_Butin` pour l'onglet Global de Roblox. Le panneau du hub marche sans cela.

## Achats en Robux
Crée-les dans le Creator Hub → Monétisation, puis recopie leurs numéros dans `Config` :
- **Game Passes** (achetés une fois) : `Passes.vip`, `Passes.fourrures`.
- **Developer Products** (rachetables) : les cinq lignes de `Packs`.

Un numéro à 0 affiche « Bientôt » et ne vend rien. Rien n'est donné avant la confirmation de Roblox et l'écriture de la fiche. Les objets utiles s'achètent aussi en pièces ; les skins n'avantagent personne. Le VIP double les pièces, pas la force.

## Tests
En Studio, Play, puis colle un fichier de `tests/` dans la barre de commandes côté serveur. Chacun répond « TOUT BON » ou l'erreur :
- `test_manche.luau` : une manche entière.
- `test_achats.luau` : reçus Robux avec un faux magasin.
- `test_sauvegarde.luau` : verrou des fiches et choix du cerf.
