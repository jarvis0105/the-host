# Don't Wake the Deer

*Ancien nom : Trash Bandits, abandonné parce qu'un autre jeu Roblox le porte déjà. Le dépôt, le fichier de la place et les magasins de sauvegarde gardent les anciens noms.*

Jeu Roblox d'horreur-comédie en multijoueur : **un cerf chasseur contre un à quatre ratons voleurs**, joués par de vraies personnes ; seul, on affronte un cerf joué par l'ordinateur. Les ratons entrent par la porte d'entrée, vident la maison et chargent le butin dans les camionnettes garées derrière. Le cerf les écoute, les met à terre et les capture.

**Pour reprendre le projet :** [CONTEXTE.md](CONTEXTE.md) (objectif, audit, décisions, reste à faire). Sources et licences : [CREDITS.md](CREDITS.md).

![Aperçu calculé hors de Roblox](apercus/couloirs.jpg)

## Ouvrir le jeu
Ouvre **`PasChezMoi.rbxl`** dans Roblox Studio, puis **Play**. Seul, tu es un raton contre le cerf bot ; choisis « Plutôt cerf » dans JOUER pour être le cerf, sans adversaire. À plusieurs : onglet Test → Clients et serveurs.

## Où va chaque script
| Fichier | Emplacement dans Studio | Type | Rôle |
|---|---|---|---|
| `Config.luau` | ReplicatedStorage → `Config` | ModuleScript | Tous les réglages, numéros des achats |
| `Catalogue.luau` | ReplicatedStorage → `Catalogue` | ModuleScript | Articles de la boutique |
| `Interface.luau` | ReplicatedStorage → `Interface` | ModuleScript | Couleurs, boutons, icônes, jumpscare, sons de peur |
| `Maison.server.luau` | ServerScriptService → `Maison` | Script | Maison, corps, déroulé des manches |
| `Partie.luau` | ServerScriptService → `Partie` | ModuleScript | Butin, vies, capacités, choix du cerf, cerf bot |
| `Economie.luau` | ServerScriptService → `Economie` | ModuleScript | Boutique, Robux, cadeau, quêtes, classement |
| `Sauvegarde.luau` | ServerScriptService → `Sauvegarde` | ModuleScript | Lecture et écriture des fiches |
| `Salon.luau` | ServerScriptService → `Salon` | ModuleScript | File publique, salons privés |
| `Hub.luau` | ServerScriptService → `Hub` | ModuleScript | Décharge de nuit (le hub), meubles, façade du manoir, serre, garage, camionnettes |
| `Client.client.luau` | StarterPlayer → StarterPlayerScripts → `Client` | LocalScript | Vue, touches, animations, jumpscare |
| `Hud.client.luau` | StarterPlayer → StarterPlayerScripts → `Hud` | LocalScript | HUD du raton et HUD du cerf (règles dans `maquettes/CAHIER-HUD.md`) |
| `Menu.client.luau` | StarterPlayer → StarterPlayerScripts → `Menu` | LocalScript | Menus, boutique, inventaire, quêtes, paramètres, voix |

Les corps d'origine, en cubes, sont dans `ServerStorage.Modeles` ; `modeles/bandits.luau` les refabrique. Si tu changes le terrain dans `Maison`, augmente `TERRAIN_VERSION`.

## Touches
| Raton | | Cerf | |
|---|---|---|---|
| Maj | Courir (bruyant) | Toucher | Capture tout de suite |
| Ctrl ou C | Discret (muet) | E | Ouvrir, fouiller |
| Clic | Lancer ce qu'on a ramassé | 1 | Flair : traces fraîches, et les ratons proches brillent |
| E | Voler, soulever ou poser le gros lot, se cacher, ouvrir une cage | 2 | Charge (gare aux murs) |
| F | Lampe | 3 | Piège à loup (3 au plus) |
| | | 4 | Cadenas sur le butin proche |
| | | 5 | Embuscade : silence total |

**Ratons sans défense** (version 72) : plus de poing, de marteau, de capacité de classe, de boule puante, de fromage ni d'emote en partie (`RatonSobre` dans `Config.luau`). Il reste la fuite, les cachettes, la lampe et ce qu'on ramasse. Les classes gardent leur avantage permanent.

**S'agripper** : garder Saut appuyé face à un rebord. Le raton se hisse sur un meuble, une camionnette ou le côté d'un escalier, entre 5,5 et 8 studs au-dessus du sol ; plus bas, un saut normal suffit (`Grimpe` dans `Config.luau`). La hache du chasseur monte aussi haut : perché ne veut pas dire à l'abri.

À la décharge : **M** ouvre le menu. En partie, **M** ouvre la pause (la partie continue) : paramètres et, pour les ratons, quitter la partie. Dans la boutique, **Essayer** fait porter un article douze secondes, sans rien enregistrer.

**Lieu et difficulté** : dans JOUER, chacun choisit son lieu sur une miniature en 3D (`Miniatures` dans `Catalogue.luau`) ; le plus demandé gagne. Le lieu retenu s'affiche dans la file et pendant le compte à rebours, et le choix suit le joueur dans un salon privé. Si un lieu ne se construit pas, la partie part au manoir et l'écran le dit. Trois lieux : le manoir, un manoir de chasse ([images](apercus/manoir-35.jpg)) où les traces durent plus longtemps s'il neige ; le château hanté et les Backrooms, qui ont chacun leur chasseur. Facile, Normal, Cauchemar changent la durée, le cerf bot, le nombre d'objets et les pièces des ratons. Réglages : `Lieux` et `Difficultes` dans `Config.luau`.

**Chasseurs** : le cerf au manoir. Mêmes force, vitesse et touches pour les autres. Chacun a ses boutons, sa couleur, son piège (à loup, boîte à ressort, flaque noire) et sa façon d'attacher le butin (cadenas, gros nœud, moisissure), mais les touches 1, 3 et 4 font la même chose ; seules la 2 et la 5 agissent autrement (`Chasseurs` dans `Config.luau`, corps dans `Catalogue.luau`). Leurs capacités en ligne droite ne tournent plus une fois lancées.
| | 2 | 5 |
|---|---|---|
| **Le Bouffon** (château) | Révérence : tout droit, à grand bruit de grelots | Pantin : figé et muet, 10 s au plus (les statues du château, elles, sont des armures vides) |
| **La Créature** (Backrooms ; elle poursuit à quatre pattes) | Glissement : court, vise un raton en vue | Grésillement : les néons sautent autour d'elle, 5 s |

**Rayon « Chasseur »** ([images](apercus/chasseur-56.jpg)), de l'apparence et du son seulement, aucun avantage : six skins de cerf, deux de Bouffon, quatre armes (poêle, batte cloutée, panneau STOP, guitare), quatre cris de réveil, trois traces de pas. Un skin ne se voit que sur son chasseur ; armes, cris et traces vont au cerf comme au Bouffon. La Créature garde ses griffes et n'a pas de skin en vente, à cause de la licence du SCP-096. Bouton « Écouter » pour les cris.

**Chasseurs sculptés** ([la planche](apercus/planche-monstres.jpg), [images](apercus/monstres.jpg), [skins](apercus/skins-cerf.jpg), fiches du [cerf](apercus/fiche-cerf.jpg), du [Chevalier](apercus/fiche-chevalier.jpg) et de la [Créature](apercus/fiche-creature.jpg)) : de vrais maillages texturés, faits d'après les planches du créateur, dans `modeles/monstres/`. Trois chasseurs, six skins de cerf, deux de Bouffon et le lot « armes ». Les skins sont repeints depuis le vrai modèle par `outils/sculpture/peaux.py`, les armes faites par `outils/meubles/armes.py`. Pour en renvoyer un après l'avoir modifié :
1. Onglet Actions → **Envoyer les modèles 3D** → Run workflow. La clé `ROBLOX_API_KEY` doit venir du compte qui possède le jeu, avec l'accès « assets » en lecture et écriture.
2. Recopier les lignes affichées dans `Modeles3D` (`Config.luau`), puis `node ecrire_place.mjs` et publier.
3. Un modèle absent, refusé ou mal importé ne bloque rien : ce chasseur-là reste en cubes, avec un avertissement dans la console.

**Ratons sculptés** ([images](apercus/ratons-72.jpg)) : les quatre classes, leurs accessoires et un bloc aux arêtes douces pour les costumes, dans `modeles/monstres/ratons.glb`, faits par `python3 outils/sculpture/ratons.py` d'après `modeles/meshy/raton.stl`, le modèle du créateur. Pour les renvoyer : la même action, avec « ratons ratons_poil », puis recopier les numéros dans `Modeles3D` et `PoilRatons` (l'image du pelage : **coupée**, à 0, parce que Roblox ignore sa transparence et montre des traits noirs et blancs ; même chose pour `UsureVestiaire`). À 0, ou si le lot ne charge pas, les ratons en cubes reviennent.

**Vestiaire sculpté** ([images](apercus/vestiaire-64.jpg)) : les costumes et chapeaux des ratons, dans `modeles/monstres/vestiaire.glb`, faits par `python3 outils/sculpture/vestiaire.py`. Pour les renvoyer : la même action, avec « vestiaire vestiaire_usure », puis recopier les numéros dans `Modeles3D` et `UsureVestiaire`. À 0, les costumes en blocs reviennent.

**Pattes et lampe du raton** ([images](apercus/mains-72.jpg)) : `modeles/monstres/mains.glb`, fait par `python3 outils/sculpture/poignes.py <dossier>`. Même envoi, avec « mains », numéro dans `Modeles3D`. À 0, les anciennes mains reviennent.

**Meubles sculptés** (manoir, [images](apercus/manoir-38.jpg)) : quatorze meubles et surfaces dans `modeles/meubles/meubles.glb`, faits par `outils/meubles`. Pour les renvoyer : la même action que les modèles, avec « meubles », puis recopier le numéro dans `Meubles3D` (`Config.luau`). À 0, ou s'ils ne chargent pas, les cubes restent.

**Objets sculptés** (hall, château, manoir, Backrooms, [images](apercus/objets-49.jpg)) : dix-huit objets dans `modeles/props/props.glb`, réunis et allégés par `python3 outils/props/lot.py <dossier des .glb>`. Pour les renvoyer : la même action, avec « props », puis recopier le numéro dans `Props3D`. À 0, les cubes restent.

**Décor sculpté, suite** ([images](apercus/decor-50.jpg)) : trente-deux objets et les camionnettes, dans `modeles/decor/decor.glb`, faits par `outils/meubles/decor.py`. Même envoi, avec « decor », numéro dans `Decor3D`. Quel objet remplace quel meuble : `LIEU3D` dans `Salon.luau`.

**Un décor par lieu** : chaque lieu remplace 8 à 9 types de meubles par les siens (`LIEUX.MEUBLES` dans `Partie.luau`), à la même place et dans la même boîte de collision, donc les cachettes et le chemin du bot ne changent pas. Les images de `apercus/interieurs.jpg`, `exterieurs.jpg` et `plans.jpg` montrent encore les cinq lieux d'avant la version 35.

**Trois architectures par lieu** ([images](apercus/lieux-75.jpg)), tirées au sort à chaque partie, jamais deux fois la même de suite, annoncées au départ. Manoir : le grand séjour, la bibliothèque (cinq rangs de livres en quinconce), l'aile effondrée (plus de toit ni d'étage à l'est, un plancher tombé qui sert de rampe, une brèche vers le jardin). Château : la nef, le cloître à ciel ouvert, la salle aux colonnes. Backrooms : les bureaux (un labyrinthe), les bassins, l'entrepôt. Le code est dans `Salon.luau` (`PLANS` : les murs qui tombent ; `BATIR` : ce qu'on monte), les noms et la lumière dans `Plans` et `Ambiances` (`Config.luau`). Peu de meubles partout : `S.vider`. `PLAN=ruine node test_plans.mjs manoir` vérifie que tout se rejoint.

**Des lieux qui se dérèglent** (idées tirées d'un article de Numerama sur les romans d'espaces impossibles, réglages dans `Derives`, code dans `S.deriver` et `S.clocher`, contrôle : `node test_derive.mjs`) :
- *Le labyrinthe* des bureaux déplace ses murs toutes les 26 à 44 s, jamais sous les yeux de quelqu'un, et tout reste relié.
- *Les bassins* débordent : l'eau monte 16 s aux genoux, et les pas portent presque moitié moins loin.
- *La porte de trop*, blanche, donne sur un couloir noir qui s'allonge à chaque passage et ressort ailleurs. Aux Backrooms presque toujours, plus rarement au manoir et au château. Au bout de 22 s dedans, il recrache le raton, et le chasseur l'entend.
- *Des erreurs de construction* : escalier dans le plafond, fenêtre sur des briques, porte à mi-hauteur, table au plafond. Elles ne servent à rien.

**Reconnaître un lieu** : les pièces changent de place, chacun a ses meubles, ses murs et sa lumière. Le manoir mêle papier vieil or et murs de rondins, tapis rouge et peaux, foyer de galets. Le château : orgue, gisants, ossuaires, torches. Les Backrooms : des bureaux, plus rien d'une maison. Tout est dans `Salon.luau` (`TOURNE`, `MEUBLES`, `S.habiller`).

**Cours et sous-sols** ([images](apercus/lieux-71.jpg)) : seize objets dans `modeles/dehors/dehors.glb`, faits par `outils/meubles/dehors.py`, placés par `COUR` et `CAVES` dans `Salon.luau`. Même envoi, avec « dehors », numéro dans `Dehors3D`.

**Particules et bruits maison** : `modeles/effets`, faits par `outils/effets.py`. Même envoi, avec « effets », numéros dans `Effets`.

**HUD** ([images](apercus/hud-74.jpg)) : des mots fins et des traits, sans plaque ; chaque chose ne s'affiche que quand elle sert.

**Menus** ([images](apercus/menus-73.jpg)) : le papier se lit, le ruban se clique, le surligneur dit ce qui est choisi. Les matières sont dans `modeles/interface`, faites par `python3 outils/interface.py`. Même envoi que les modèles, avec « interface », numéros dans `Images`. À 0, une couleur unie.

**Écrans de fin** ([images](apercus/ecrans-54.jpg)) : dix illustrations dans `modeles/ecrans`. Pour en renvoyer une : la même action que les modèles, avec « ecrans » ou « ecran_victoire », puis recopier le numéro dans `Affiches` (`Config.luau`). À 0, l'ancienne scène en cubes revient.

**Tableaux** : huit peintures à l'huile (`modeles/tableaux`), faites par nos scripts d'après les vrais modèles (`outils/tableaux`). En ligne depuis la version 33.1. Pour en renvoyer un : la même action que les modèles, avec « tableaux », puis recopier les numéros dans `Tableaux` (`Config.luau`). À 0, les anciens tableaux en 3D restent.

**Le culot paie** : esquiver la hache de peu rapporte 4 pièces et du souffle. Réglage : `Esquive`.

**Panneau admin** : M → Paramètres → Admin, à la décharge comme en partie. Réservé aux noms d'utilisateur écrits dans `Admins` (`Config.luau`), aujourd'hui `antoninbretaud` et `Ryaan4980`, et à personne d'autre, même dans Studio ; le serveur le revérifie à chaque ordre. C'est le nom de compte (le @), pas le nom affiché : si l'un des deux le change sur Roblox, il faut corriger la liste. En haut, l'état de la partie ; à gauche, les joueurs et ce qu'on peut faire pour celui qui est choisi (pièces, prochain chasseur, soigner, rejoindre, amener, expulser en deux clics) ; à droite, la partie (lancer, +1 minute, geler le bot, courant, victoire), le prochain lieu et sa difficulté, puis soi. Un bouton éteint ne sert à rien à cet instant.

**Hall** ([images](apercus/hall.jpg)) : on arrive dans un vieux manoir, à l'ouest de la décharge. Grand escalier et galerie, lustres de bougies, bannières des trois chasseurs ; la porte de garage donne sur la forêt et un vieux pickup rouge, le passage « La décharge » mène aux stands. Tout est dans `P.hall` et `P.pickup` (`Partie.luau`) ; l'arrivée est `LOBBY` (`Maison.server.luau`).

**La place** ([avant et après](apercus/hub-56.jpg)) : seulement ce qui sert (portail, boutique, atelier, club, classement, quêtes, cadeau, feu). Ne pas y remettre de bibelots, de guirlandes ni d'épaves devant les stands.

**Arrière-cour** : au fond de la décharge, sous le néon. Le musée du casse montre du vrai butin, sa valeur et sa place dans le sac ; la piste s'allume sous les pas ; le mirador se grimpe palier par palier, avec une cloche en haut.

**Habitants** : à la décharge, E fait parler les ratons (Marcel, Boulon, Mirza, Gaston, Le Vieux, DJ Poubelle, Bébert). Toucher quatre fois le cerf du portail est une mauvaise idée. Le pickup du hall klaxonne, et sa radio capte quelque chose. Textes : `Pnj` dans `Config.luau`.

**Le break du cerf** : dans la rue, secouer sa voiture (E) lance son alarme trois secondes plus tard. Elle attire le chasseur dehors ; une fois par minute. Réglages : `Break`.

**Lampe (F)** : elle éclaire loin et entoure ce que son faisceau touche, le butin en or, les pièges à loup en rouge, jamais à travers un mur. Le cerf la voit.

**Portes** : toutes fermées au départ. Marcher vers une porte l'ouvre, sans bruit en marche discrète ; E la referme derrière soi. Ouverte ou en mouvement, elle ne bloque personne (`PortesPoussees` dans `Config.luau`). Le cerf bot n'ouvre que celles de son chemin, d'un coup sec qui s'entend : une porte ouverte veut dire que quelqu'un est passé.

**Langue** : français ou anglais, d'après le compte Roblox, à changer dans Paramètres. Les scripts s'écrivent en français ; le dictionnaire est `CONFIG.Mots`, à la fin de `Config.luau`. La fête de fin se saute avec la touche de saut, si tout le monde le fait.

**Version** : écrite dans Paramètres (`Version` dans `Config.luau`), pour savoir quel fichier est ouvert.

**Contrats** : sept parties sur dix, une règle change (commande payée triple, une minute de moins, courant qui saute, chasseur à l'oreille fine, pièges mortels, maison vidée, chasseur au sommeil lourd). Tiré au sort au départ, annoncé après l'arrivée, rappelé dans la pause ; jamais si un des joueurs a fait moins de trois parties. Réglages : `Contrats` et `ChanceContrat` dans `Config.luau`.

**Aide des premières parties** : une phrase à droite de l'écran (sous le temps, sur téléphone) quand la situation arrive, avec la touche de l'appareil. Chacune sort une seule fois par compte. Textes : `Aides` et `Touches` ; déclencheurs : `P.conseiller` dans `Partie.luau`.

**Roue** : à la décharge, B maintenu (croix bas à la manette, la note en haut à droite sur téléphone) ouvre les emotes possédées. B bref rejoue la dernière. Rien de cela en partie pour les ratons.

**Premiers pas** : pendant la toute première partie d'un compte, la consigne devient une petite liste en trois temps : prendre un objet, marcher sans bruit, livrer. La première livraison rapporte 100 pièces de plus. Réglages : `PremiersPas`, `PrimePremiere`.

**Mode d'emploi** : six pages qui s'ouvrent à la première visite, une fois par compte, puis dans Paramètres → Comment jouer. Textes : `Tuto` dans `Config.luau`, page `tuto` dans `Menu.client.luau`. Le cadeau du jour attend qu'on ait fermé la fenêtre.

**Carrière** (M → Quêtes → Carrière) : sept rangs, d'après le butin volé et les actions, et huit succès à trois paliers, payés tout seuls. Les rangs 3, 5 et 7 donnent un titre, qui ne s'achète pas. Le rang s'affiche au-dessus des têtes à la décharge, sauf si on porte un titre. Réglages : `Rangs`, `Reputation`, `Succes`.

**Talents et outils** (M → Quêtes → Talents), pour les ratons. Ils aident vraiment en partie, donc **ils ne s'achètent pas**, ni en Robux ni en pièces (les pièces se vendent en Robux) : ils viennent avec les rangs.
- *Talents* : un point par rang, six en tout pour douze niveaux, repris gratuitement. Vitesse (+1,5 % par niveau), saut (+8 %), hauteur des rebords (+20 cm), poids du butin (-12 %). Réglages : `Talents`.
- *Outils* : un seul à la fois. Œil au trésor (rang 2, une flèche vers le plus beau butin que le sac peut prendre), balle de baseball (rang 3, lancers plus forts), haltère (rang 4, butin 30 % plus léger), sacoche (rang 5, une place de plus).

**Boutique** : 148 articles, dont 6 gardés en réserve (`reserve = true` dans `Catalogue.luau` : invisibles et impossibles à acheter, sauf pour qui les a déjà ; retirer le mot les met en vente), douze rayons ([skins de raton](apercus/skins-58.jpg), [anciens skins et chapeaux](apercus/garde-robe.jpg), [véhicules](apercus/vehicules.jpg), [écrans](apercus/boutique-talents.jpg)). Tout est décrit dans `Catalogue.luau`.
- *Véhicules* : celui de chaque raton prend une place du convoi, et son butin part dedans. Même coffre, même vitesse.
- *Compagnons* : ils suivent partout, mais disparaissent dès que leur raton se cache ou marche discrètement.
- *Effets* (les traînées ont été retirées en version 75, leur prix rendu en pièces) : à la décharge, et à la fête de fin pour les vainqueurs. Jamais en partie, ils trahiraient les ratons.
- *Titres* : au-dessus des têtes à la décharge, et à côté du nom des vainqueurs dans le film de fin.

**Surnoms** : l'écran de fin dit ce que chacun a fait (« Aimant à hache », « Ange gardien »…). Liste : `Surnoms`.

**Quêtes du jour** : trois par jour, les mêmes pour tous, payées toutes seules. La liste est `Quetes` dans `Config.luau` (texte, but, pièces) ; le serveur compte et paie dans `Economie.luau`. **Inventaire** : seulement ce qu'on possède, pour s'équiper ; l'établi de l'atelier l'ouvre aussi.

Codes cadeaux : la liste `CODES`, en haut de `Economie.luau`, est vide, et la page « Codes » reste cachée tant qu'elle l'est. Pour en ouvrir un : `CODES = { NOM = 100 }` (100 pièces, une fois par compte). Le dépôt se lit : ne l'y écris qu'au moment de le donner.

**Bonus entre amis** : dans la même partie qu'un ami Roblox, chacun des deux gagne 20 % de pièces en plus sur le butin et les actions, pas sur les quêtes, les succès ni les rangs. Réglage : `BonusAmi` dans `Config.luau`.

 **V** sert à parler si tu as choisi « Touche V ».

## Règles
- **Ne réveillez pas le cerf** : le chasseur dort à genoux au fond de la maison. Chaque bruit remplit sa jauge, sous le temps, plus fort de près : courir près de lui le réveille en six secondes environ, marcher prend bien plus longtemps, la marche discrète ne compte pas (sauf sac plein : le butin tinte). Un objet lancé ou une camionnette qui part comptent aussi ; l'alarme du dernier objet le réveille toujours. Deux secondes de silence, et la jauge redescend. Le bot, s'il n'entend ni ne voit plus rien pendant 40 s, retourne se coucher, deux fois au plus. Un vrai joueur chasseur dort 25 s au plus. Réglages : `Sommeil`.
- **La berceuse** : une boîte à musique est cachée dans la maison. Trois secondes à la remonter sans bouger, puis elle joue douze secondes : le chasseur vient l'écouter et s'endort s'il est à moins de 30 studs à la fin. S'il dort déjà, son sommeil redevient profond. Deux tours par partie, sans effet pendant l'alarme. Réglages : `Berceuse`.
- **Les nuits** : chaque victoire de suite ajoute une nuit : +15 % de pièces (75 % au plus), un chasseur plus malin, et une règle qui change à partir de la troisième. Perdre ou partir fait retomber à la moitié ; le record reste. Réglages : `Nuits`.
- **La maison respire** : tant qu'il dort, la lumière suit son souffle, plus vite quand il va se réveiller.
- **Éliminé** : on regarde la partie, et on fait claquer un placard toutes les 15 s pour attirer le chasseur (`Hanter`).
- Manche de 6 min (7 en Facile, 5 min 30 en Cauchemar), de 1 à 5 joueurs. Le compte à rebours dure 10 s, 5 s si l'équipe est complète. Seul, on attend 5 s un autre joueur, puis la partie part avec le cerf bot.
- À plusieurs, le cerf est parfois un bot (30 % des parties, si personne ne demande le rôle). Réglages : `BotCerf` dans `Config.luau`.
- **Le bot suit le niveau des joueurs.** De 1 à 10, d'après la moyenne des rangs des ratons : **il ne court pas, il vient** : lent d'abord, il allonge le pas tant qu'il te voit (`lancee`), sans jamais rattraper un raton qui sprinte sac vide ; un sac plein ou un souffle à bout suffisent à se faire prendre. Une ronde sur cinq passe par le jardin ou la rue (`dehors`). Il voit plus loin, cherche plus longtemps et ruse davantage à mesure que son niveau monte, et les ratons gagnent 4 % de pièces en plus par niveau. Il s'affine aussi pendant la partie, jamais sa vitesse. Il voit devant lui, rien dans le dos ni à travers les murs ; sa tête pivote avant son corps. Tout est dans `BotCerf` et `niveauBot` (`Config.luau`).
- Dès qu'un raton charge du butin, la camionnette file vers l'horizon avec un raton au volant, puis revient. À la dernière livraison, c'est la fuite, un film de 11 s : les ratons sautent à l'arrière, le cerf les poursuit et prend un sac poubelle dans la figure. Si tu changes sa durée, `Route.film` dans `Config.luau` fait attendre le bilan.
- **Touché par un objet lancé**, le chasseur se protège ([image](apercus/effroi-72.jpg)) : la Créature lève une jambe et se cache derrière ses mains (`Poses`).
- **À lancer** : vase, casserole, canard, citrouille, et un réveil qui sonne quelques secondes là où il tombe : le meilleur leurre.
- **Tiroirs** : jamais vides : un plan qui montre le butin le plus proche à travers les murs, un cœur ou des pièces. Fouiller fait un peu de bruit.
- Les ratons gagnent en rapportant 7 à 10 objets selon leur nombre (deux de moins en Facile, un de plus en Cauchemar). Quand il n'en manque plus que deux, l'alarme sonne et laisse 90 s (`Quotas`, `ResteAlarme`).
- Le **gros lot**, un par lieu : piano à queue ou ours empaillé au manoir, trône du roi, distributeur. Il vaut 150 pièces et compte pour deux objets, mais ne rentre dans aucun sac : on le porte. Seul, on avance au pas et tout craque ; un copain prend l'autre bout (E) et on marche presque normalement, sans courir. Un coup, une cachette, ou plus de 12 studs entre les deux, et on lâche. Livré à deux, chacun touche la somme entière. Réglages : `GrosLot` dans `Config.luau`, modèles dans `GROS` (`Partie.luau`).
- Le **Diadème maudit** (un par manche) remplit un sac entier mais compte double ; le cerf est prévenu quand on le prend.
- Chaque livraison soigne une blessure et rend tout le souffle. Avec un copain dans le cercle, elle vaut 25 % de plus.
- Le cerf gagne s'il capture tout le monde ou si le temps s'écoule.
- **Toucher, c'est prendre.** Dès que le chasseur réveillé touche un raton (4,6 studs, sans mur entre eux), c'est le jumpscare, puis la cage : ni coup, ni raton à terre. Caché, on ne risque rien. Un joueur chasseur peut aussi donner un coup de hache, qui porte un peu plus loin. Un piège à loup blesse ; au deuxième, on est pris. En haut à gauche, un point par raton : blanc, il va bien ; rouge, blessé ; ambre, en cage ; éteint, éliminé. Réglages : `CaptureDirecte` et `Contact` dans `Config.luau`. Première capture : cage à la cave (seul contre le cerf bot, un complice vient ouvrir au bout de 12 s, une seule fois ; on ne s'ouvre soi-même qu'avec le crochet de la boutique). Deuxième : éliminé.
- **La maison sert aux deux camps.** Des lattes grincent dans les couloirs : le cerf entend un raton qui marche ou court dessus, pas un raton discret ; le raton entend le cerf, sauf en Embuscade. Chaque porte a sa voix, celle de la cave est en métal.
- **Cachettes** : armoires, dessous des lits, baignoires. On en sort avec E, Saut ou Maj. Sous un lit ou dans une baignoire, on voit par une fente mais les yeux brillent, et le cerf peut fouiller avec E.
- **Orage** : un éclair par minute environ, le même pour tous ; il éclaire la maison un instant, même courant coupé. Avec « Secousses et flashs : Doux », ce n'est qu'une faible lueur.
- **Ouïe du chasseur** : un bruit devant lui se voit à travers les murs ; dans son dos ou sur le côté, un arc autour du centre donne la direction et la distance, quatre secondes. Trois barres sous son nom disent qu'un raton est près, sans dire où.
- **Lueur** : le cerf voit briller à travers les murs, à moins de 70 studs, un raton dont le sac est plein (ambre) ou qui est à terre (rouge). Marcher discrètement ou se cacher éteint la lueur du sac. Réglage : `PorteeLueur` dans `Config.luau`.
- **Frisson** ([image](apercus/peur-66.jpg)) : à moins de 34 studs du chasseur, un raton se crispe et tremble. S'il court en s'éloignant, la peur lui donne 10 % de vitesse. Rien ne trahit une Embuscade. Réglages : `Frisson` dans `Config.luau`.
- **Flair** (Confettis, Empreintes) : les ratons à moins de 60 studs brillent 4 s à travers les murs, à la couleur du chasseur. Marcher discrètement ou se cacher y échappe. Réglages : `Revele`.
- **Météo** : tirée au départ, la même pour tous, et sans effet sur les règles, sauf la neige, qui garde les traces 26 s au lieu de 14. Pluie, brume, neige (au manoir) ou ciel clair ; jamais rien dans les Backrooms. Chances : `Meteos` dans `Config.luau`.
- **Ambiance** : l'écho change avec la taille et le sol de la pièce, la pluie s'étouffe sous le toit, les pas du raton sonnent selon ce qu'il foule. Un pas lourd du chasseur fait bouger les lustres et, s'il marche au-dessus, tomber de la poussière du plafond. Il souffle de la buée dans le froid. En Embuscade, rien de tout cela ne le trahit.
- **Voix de la maison** : horloges, feux, gouttes, moteurs, torches, néons ; chaque lieu a les siennes. Courant coupé, les moteurs se taisent. À une minute de la fin, une cloche sonne (aux Backrooms, le bourdonnement faiblit). Réglages : `Voix` dans `Config.luau`.
- **Affichage au calme** : passé le début de partie, le sac s'efface s'il est vide.
- **Murmures** : une phrase passe à l'écran toutes les 38 à 85 s (« I'm so sorry », « Tu m'as réveillé »…), au hasard : elle ne dit jamais où il est. Une dernière quand il t'a pris. Réglages : `Murmures`.
- **Voix du cerf** : il hurle en voyant quelqu'un (une fois toutes les 40 s au plus), rit quand un raton tombe, et respire lourdement. Sons faits par `python3 outils/effets.py voix`.
- **Peur** : un grondement sourd pendant toute la partie, des bruits au loin quand le chasseur n'est pas là (jamais ses pas ni une latte : ils ne trompent pas), sa respiration à moins de 40 studs, un coup quand il te voit, cinq secondes de silence quand tu l'as semé. En Embuscade, on ne l'entend pas respirer. Sons et volumes : `Frayeurs` dans `Config.luau`.
- **Image** : chaque lieu a sa pénombre, son contraste et sa teinte ; les Backrooms ont une brume qui cache tout au-delà de 120 studs, et quelques néons qui faiblissent, toujours les mêmes, sans rapport avec le chasseur. Un léger grain couvre l'image en partie. « Secousses et flashs : Doux » fige le grain et les néons, « Détails d'ambiance : Non » enlève le grain. Réglages : `Ambiances` et `GrainImage` dans `Config.luau`.
- **Coup de hache** : la vue bascule mais reste dans ta tête. À terre, la caméra sort et suit ton raton là où il a roulé.
- **Jumpscare** ([images](apercus/jumpscares-76.jpg)) : quatre temps, d'après la planche du créateur : il apparaît au bout d'un couloir, il est tout près, il saute, sa gueule prend l'écran. Tout se joue dans le monde, avec de vraies lumières et ombres : `UI.couloir` bâtit un bout de couloir loin au-dessus de la carte, chez le joueur seulement, aux murs du lieu. **Toujours de face** ; à la fin, la tête se penche d'environ 15°, comme sur la planche. Il a les mains nues. Cinq versions (`UI.PEURS`) : complète, il disparaît, il avance à chaque noir, il charge, rien du tout ; jamais deux fois la même de suite, et plus courtes après deux captures. Poses : `UI.POSES` ; cadrages : `UI.GUEULES`. « Secousses et flashs : Doux » : ni secousse, ni noir bref. Si la scène ne peut pas se jouer, l'illustration du chasseur surgit avec le cri, et la console (F9) dit pourquoi.
- **Détails d'ambiance** (Paramètres) : « Non » coupe tout ce qui se dessine (pluie, poussière, clair de lune, lustres), pour un appareil qui rame. Les sons restent.
- **Expressions** ([images](apercus/humeurs-65.jpg)) : surpris quand il aperçoit le chasseur, effrayé de près, dents serrées quand il le sent ou qu'il est à terre, ravi quand il vole, livre ou danse, langue pendante après une longue course. Réglages : `UI.HUMEURS` dans `Interface.luau`.
- **Démarches** ([images](apercus/marche-72.jpg)) : le pied reste planté là où il se pose, le bassin passe par-dessus, le corps penche dans les virages. À l'arrêt, chaque chasseur a trois manies ([images](apercus/manies-72.jpg)), coupées dès qu'il voit quelqu'un. Réglages : `CONFIG.Pas`, `CONFIG.guetter`.
- **Visages** : les ratons clignent des yeux, regardent autour d'eux, remuent les oreilles et la queue. Quand le chasseur est à moins de 34 studs, leurs yeux s'arrondissent et la queue se hérisse ; s'ils le voient, ils tournent la tête vers lui : regarder ses copains renseigne. Jamais si le chasseur est en Embuscade, ni si le raton est caché.
- **Panique** : quand le cerf est tout près, les bords rougissent et la caméra du raton part par saccades. « Secousses et flashs : Doux » la supprime.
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
- **Game Passes** (achetés une fois) : `Passes.vip`, `Passes.fourrures` (Garde-robe), `Passes.collection` (Pack Collectionneur : deux titres et un couvercle, sans effet en jeu).
- **Developer Products** (rachetables) : les cinq lignes de `Packs`.

Un numéro à 0 affiche « Bientôt » et ne vend rien. Rien n'est donné avant la confirmation de Roblox et l'écriture de la fiche. Les objets utiles s'achètent aussi en pièces ; les skins n'avantagent personne. Le VIP double les pièces, pas la force.

## Tests
En Studio, Play, puis colle un fichier de `tests/` dans la barre de commandes côté serveur. Chacun répond « TOUT BON » ou l'erreur :
- `test_manche.luau` : une manche entière.
- `test_achats.luau` : reçus Robux avec un faux magasin.
- `test_sauvegarde.luau` : verrou des fiches et choix du cerf.
