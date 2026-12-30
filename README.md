# The Host

*« L'hôte », nom choisi par le créateur le 28 décembre 2026. Anciens noms : Don't Wake the Deer, Trash Bandits. Le dépôt, le fichier de la place et les magasins de sauvegarde gardent les anciens noms.*

Jeu Roblox d'horreur-comédie en multijoueur : **un chasseur monstrueux contre une bande de voleurs**. Le but des voleurs tient en une phrase : **tenir jusqu'à 0:00 dans la maison, en volant ce qu'on peut dans le décor**. Le chasseur, lui, doit les attraper tous avant. De un à cinq joueurs ; quand on est peu, l'ordinateur complète.

**Pour reprendre le projet :** [CONTEXTE.md](CONTEXTE.md) (objectif, audit, décisions, reste à faire). Sources et licences : [CREDITS.md](CREDITS.md).

![Les menus et les écrans, images calculées hors de Roblox](apercus/ecrans-93.jpg)

## Ouvrir le jeu
Ouvre **`PasChezMoi.rbxl`** dans Roblox Studio, puis **Play**. Seul, tu es un voleur contre l'ordinateur ; « Jouer le chasseur », au hall, te donne trois voleurs de l'ordinateur à attraper. À plusieurs : onglet Test → Clients et serveurs.

## Où va chaque script
| Fichier | Emplacement dans Studio | Type | Rôle |
|---|---|---|---|
| `Config.luau` | ReplicatedStorage → `Config` | ModuleScript | Tous les réglages, numéros des achats |
| `Catalogue.luau` | ReplicatedStorage → `Catalogue` | ModuleScript | Articles de la boutique |
| `Interface.luau` | ReplicatedStorage → `Interface` | ModuleScript | Couleurs, boutons, icônes, jumpscare, sons de peur |
| `Maison.server.luau` | ServerScriptService → `Maison` | Script | Maison, corps, déroulé des manches |
| `Partie.luau` | ServerScriptService → `Partie` | ModuleScript | Butin, vies, capacités, choix du cerf, cerf bot |
| `Economie.luau` | ServerScriptService → `Economie` | ModuleScript | Boutique, Robux, cadeau, quêtes, classement |
| `Sauvegarde.luau` | ServerScriptService → `Sauvegarde` | ModuleScript | Lecture et écriture des fiches ; et, faute de place ailleurs, l'ascenseur et l'habillage du manoir (`S.decor`) |
| `Salon.luau` | ServerScriptService → `Salon` | ModuleScript | Qui joue la prochaine partie, salons privés, architectures et scènes des lieux |
| `Hub.luau` | ServerScriptService → `Hub` | ModuleScript | Le hall, les meubles, la façade du manoir, la serre, le garage |
| `Client.client.luau` | StarterPlayer → StarterPlayerScripts → `Client` | LocalScript | Vue, touches, animations, jumpscare |
| `Hud.client.luau` | StarterPlayer → StarterPlayerScripts → `Hud` | LocalScript | HUD du voleur et HUD du cerf (règles dans `maquettes/CAHIER-HUD.md`) |
| `Menu.client.luau` | StarterPlayer → StarterPlayerScripts → `Menu` | LocalScript | Menus, boutique, inventaire, quêtes, paramètres, voix |

Les corps d'origine, en cubes, sont dans `ServerStorage.Modeles` ; `modeles/bandits.luau` les refabrique. Si tu changes le terrain dans `Maison`, augmente `TERRAIN_VERSION`.

![Planche de conception et d'équilibrage](apercus/planche-94.jpg)

## Touches
| Voleur | | Chasseur | |
|---|---|---|---|
| Marcher | Presque silencieux | Clic (au doigt : son bouton) | Prend celui qu'on vise, à moins de 10 studs |
| Maj (au doigt : un appui, sans garder) | Courir : on t'entend de loin | E | Ouvrir, fouiller |
| Saut, puis Saut en l'air | Plonger : passer sous son bras (coûte du souffle) | Rien à faire | Toutes les 45 s, voir où étaient les voleurs |
| E, de tout près | Prendre un objet (une demi-seconde) |
| E | Se cacher, fouiller, ouvrir | | |
| Clic | Un coup de poing ; avec un objet : s'en servir, ou le lancer | | |

| Au hall | |
|---|---|
| I, G, T | Inventaire, Boutique, Quêtes |
| P | Mon personnage : rôle (voleur ou chasseur), difficulté, salon privé |
| L | Regarder la partie en cours, ou revenir au hall |
| B | Emotes : ouvre et ferme la roue (sur téléphone, bouton « Émotes ») |
| M | Menu ; en partie, la pause (la partie continue) |

**Des coups** (version 133) : mains vides, un clic donne un coup de poing. Il assomme un copain (1,8 s au sol, des étoiles autour de la tête ; il ne perd rien, et personne ne peut le refrapper pendant dix secondes) ou le chasseur (1,5 s, une fois toutes les 22 s pour toute l'équipe, contre 30 de souffle). Batte, taser et extincteur touchent aussi les copains, pas le pistolet. Chaque arme a son geste, à l'écran et sur le corps, et se voit en main. Réglages : `KO` et `Arme` (`Config.luau`) ; code : `P.assommer`, `P.degainer` (`Partie.luau`), `UI.ko`, `UI.etoiles` (`Interface.luau`), `coupDeBras`, `EFFETS.elan` (`Client.client.luau`) ; contrôle : `test_ko.mjs`. Pas d'emote en partie. **Un seul voleur pour tous** (version 80) : même vitesse, même bruit ; la combinaison change l'allure, rien d'autre. Seule la voix varie d'un joueur à l'autre.

**S'agripper** : garder Saut appuyé face à un rebord. Le voleur se hisse sur un meuble ou le côté d'un escalier, entre 5,5 et 8 studs au-dessus du sol ; plus bas, un saut normal suffit (`Grimpe` dans `Config.luau`). La hache du chasseur monte aussi haut : perché ne veut pas dire à l'abri.

Dans la boutique, **Essayer** fait porter un article douze secondes, sans rien enregistrer.

**Lieu et difficulté** : au hall, chacun vote pour un lieu, sur les trois photos du haut (de vraies vues du jeu, `outils/photos_lieux.py`, numéros dans `Photos`) ou au pied d'une statue ; le plus demandé gagne. Sans aucun vote, une toute première partie se joue au manoir, les autres au hasard. Le choix suit le joueur dans un salon privé. Si un lieu ne se construit pas, la partie part au manoir et l'écran le dit. Trois lieux : le manoir, un manoir de chasse ([images](apercus/manoir-35.jpg)) où les traces durent plus longtemps s'il neige ; le château hanté et les Backrooms, qui ont chacun leur chasseur. Facile, Normal, Cauchemar changent le chasseur bot, le nombre d'objets et les pièces des voleurs ; la durée ne dépend que du nombre de joueurs. Réglages : `Lieux` et `Difficultes` dans `Config.luau`.

**Chasseurs** : le cerf au manoir, le Bouffon au château, la Créature aux Backrooms. **Plus aucun pouvoir** (version 110, demande du créateur : ni flair, ni charge, ni piège, ni appât, ni embuscade ; ne pas les remettre). Mêmes règles pour les trois ; seuls le corps, la voix et les bruits changent (`Chasseurs`, `Config.luau`).
- *La vision* (`Vision`, `P.voir` dans `Partie.luau`, `EFFETS.vision` dans `Client`) : toutes les 45 secondes (version 139), il voit à travers les murs où était chaque voleur à cet instant. Les silhouettes ne bougent pas et se défont en six secondes. Un voleur caché apparaît là où il était quelques secondes avant d'entrer dans sa cachette. Le voleur est prévenu : la voix du chasseur, son propre cœur. L'ordinateur, lui, va au plus proche.
- *Ses yeux* : un joueur chasseur voit mieux dans le noir (pénombre relevée, brume repoussée, presque plus de couleurs), et un voleur en vue se détache d'un filet de lumière, jamais à travers un mur (`PorteeLueur`). L'ordinateur voit plus large et plus loin (`cone`, `vue`, `memoire`).

**Rayon « Chasseur »** ([images](apercus/chasseur-56.jpg)), de l'apparence et du son seulement, aucun avantage : six skins de cerf, deux de Bouffon, quatre cris, trois traces de pas. **Plus d'arme en main** (version 98) : les quatre armes sont hors vente et ne se voient plus. Un skin ne se voit que sur son chasseur ; cris et traces vont au cerf comme au Bouffon. La Créature garde ses griffes et n'a pas de skin en vente, à cause de la licence du SCP-096. Bouton « Écouter » pour les cris.

**Chasseurs sculptés** ([la planche](apercus/planche-monstres.jpg), [images](apercus/monstres.jpg), [skins](apercus/skins-cerf.jpg), fiches du [cerf](apercus/fiche-cerf.jpg), du [Chevalier](apercus/fiche-chevalier.jpg) et de la [Créature](apercus/fiche-creature.jpg)) : de vrais maillages texturés, faits d'après les planches du créateur, dans `modeles/monstres/`. Trois chasseurs, six skins de cerf, deux de Bouffon et le lot « armes ». Les skins du cerf sortent de `outils/sculpture/cerf_nocturne.py`, ceux du Bouffon de `peaux.py` puis `bouffon_membres.py`, les armes faites par `outils/meubles/armes.py`. Pour en renvoyer un après l'avoir modifié :
1. Onglet Actions → **Envoyer les modèles 3D** → Run workflow. La clé `ROBLOX_API_KEY` doit venir du compte qui possède le jeu, avec l'accès « assets » en lecture et écriture.
2. Recopier les lignes affichées dans `Modeles3D` (`Config.luau`), puis `node ecrire_place.mjs` et publier.
3. Un modèle absent, refusé ou mal importé ne bloque rien : ce chasseur-là reste en cubes, avec un avertissement dans la console.

**Les voleurs** ([images](apercus/version-135.jpg)) : un corps humain affiné, à quinze membres nommés comme le R15 de Roblox, avec un cou, une taille et une ceinture. Sept couleurs du même corps (capuche et masque), et six skins à leur propre silhouette. 8 000 à 10 000 triangles.

**Les six skins** (version 135) : un dossier chacun dans `ReplicatedStorage.Skins` : `DocteurPeste`, `Furtif`, `PompierRouge`, `PompierBleu`, `Operateur`, `Voyou`, avec `Corps`, `Accessoires`, `Shirt` et `Pants`. Le serveur les crée au démarrage d'après `C.SKINS` (`Catalogue.luau`), le seul endroit à changer ; `C.combiner` habille le joueur avec ce qu'il y trouve, au hall, en partie et en boutique.
- *Changer tout un corps* : `corps = 123456`, le numéro d'un modèle debout, bras le long du corps, dont chaque MeshPart porte le nom d'un membre R15 (`Head`, `UpperTorso`, `LeftUpperArm`…). Il est remis à notre taille, pieds au sol. Un seul maillage d'un bloc ne peut pas bouger : il faut le découper d'abord.
- *Ajouter un accessoire* : `{ id = 123456, os = "Head", place = CFrame.new(0, 0.4, 0), taille = 1, sorte = "cuir", remplace = "Chapeau" }`. `sorte` : tissu, cuir, metal, caoutchouc, os, plastique.
- *Matières* : jamais de reflet, une matière mate selon la sorte (`C.mater`). La rugosité exacte se met dans la `SurfaceAppearance` avant l'envoi : Roblox interdit à un script de la changer.
- *Shirt et Pants* : rangés dans le dossier, mais pas dessinés, parce que nos corps n'ont pas de Humanoid. Mettre le motif sur la texture du modèle.
- *Sécurité* : seules les pièces visibles d'un modèle sont gardées, jamais ses scripts. Un numéro qui ne charge pas laisse l'ancien corps et l'écrit dans la console.
- **Un modèle posé à la main dans Studio disparaît à la publication suivante** : il faut son numéro, ou donner le `.glb` à Claude, qui l'envoie.
- *Contrôles* : `test_corps.mjs`, `test_skins.mjs`.
- *En jeu* : corps bâti par `survivants` (fin de `Hub.luau`), matière et poignets posés par `C.combiner` (`Catalogue.luau`). Roblox n'autorise pas encore à poser des cartes PBR par numéro en partie : le jeu recopie la matière d'un petit modèle importé (dossier `Matieres`). Si l'import n'a gardé que la couleur, le jeu s'en sert.
- *Boutique* : Vert mousse (150), Orange rouille (200), Bordeaux, Bleu nuit, Ocre, Blanc sale, Cuir sombre (800), puis les six skins, de 900 à 1 500 ; le noir est offert. Les copains de l'ordinateur ont trois teintes jamais vendues.

**Relief des modèles** (`Relief = true` dans `Config.luau`) : l'image de couleur sert toujours ; le relief et la brillance s'ajoutent chez chaque joueur, matière par matière, seulement si Roblox arrive à les charger ; si trop d'images manquent, tout le relief est retiré d'un coup, pour rester uniforme (une demande par image, quand une pièce apparaît, trois essais ; un admin lit la raison dans son journal). « Détails d'ambiance : Non » les coupe.

**Meubles sculptés** (manoir, [images](apercus/manoir-38.jpg)) : quatorze meubles et surfaces dans `modeles/meubles/meubles.glb`, faits par `outils/meubles`. Pour les renvoyer : la même action que les modèles, avec « meubles », puis recopier le numéro dans `Meubles3D` (`Config.luau`). À 0, ou s'ils ne chargent pas, les cubes restent.

**Objets sculptés** (hall, château, manoir, Backrooms, [images](apercus/objets-49.jpg)) : dix-huit objets dans `modeles/props/props.glb`, réunis et allégés par `python3 outils/props/lot.py <dossier des .glb>`. Pour les renvoyer : la même action, avec « props », puis recopier le numéro dans `Props3D`. À 0, les cubes restent.

**Décor sculpté, suite** ([images](apercus/decor-50.jpg)) : trente-deux objets, dans `modeles/decor/decor.glb`, faits par `outils/meubles/decor.py`. Même envoi, avec « decor », numéro dans `Decor3D`. Quel objet remplace quel meuble : `LIEU3D` dans `Salon.luau`.

**Un décor par lieu** : chaque lieu remplace 8 à 9 types de meubles par les siens (`LIEUX.MEUBLES` dans `Partie.luau`), à la même place et dans la même boîte de collision, donc les cachettes et le chemin du bot ne changent pas. Les images de `apercus/interieurs.jpg`, `exterieurs.jpg` et `plans.jpg` montrent encore les cinq lieux d'avant la version 35.

**Trois cartes finales** (version 129, `Cartes` dans `Config.luau`) : le grand séjour, la nef, les bureaux. Les six autres versions existent toujours : `Cartes = false` les remet au tirage, et un admin peut en choisir une.

**Trois architectures par lieu** (plans : [séjour](apercus/plans-sejour.jpg), [bibliothèque](apercus/plans-bibliotheque.jpg), [réception](apercus/plans-reception.jpg), [nef](apercus/plans-nef.jpg), [cloître](apercus/plans-cloitre.jpg), [colonnes](apercus/plans-colonnes.jpg), [bureaux](apercus/plans-dedale.jpg), [bassins](apercus/plans-bassins.jpg), [hôtel](apercus/plans-hotel.jpg) ; [images](apercus/lieux-75.jpg)), tirées au sort à chaque partie, jamais deux fois la même de suite, annoncées au départ. Manoir : le grand séjour, la bibliothèque (cinq rangs de livres en quinconce), la salle de réception (deux grandes tables dressées). Château : la nef, le cloître à ciel ouvert, la salle aux colonnes. Backrooms ([images](apercus/backrooms-96.jpg)) : les bureaux ([images](apercus/pilote-117.jpg), salle pilote de la version 117 : matières de Roblox sans image, un seul module répété, un plafonnier par case ; papier peint, moquette et dalles de plafond depuis la version 142), les piscines (tout en bleu, arches carrelées, grand bassin, tambours suspendus), l'hôtel (moquette rouge, chambres, ascenseur) ; bâtis par `S.niveau` (`Salon.luau`). Le code est dans `Salon.luau` (`PLANS` : les murs qui tombent ; `BATIR` : ce qu'on monte), les noms et la lumière dans `Plans` et `Ambiances` (`Config.luau`). Peu de meubles partout : `S.vider`. `PLAN=reception node test_plans.mjs manoir` vérifie que tout se rejoint.

**Des lieux agrandis et rangés** (version 81) : des pièces de 42 studs au lieu de 28, soit 125 % de sol en plus (version 92). Tout se bâtit encore sur l'ancien plan ; `CONFIG.agrandir` (`Config.luau`) étire la maison à la fin, dans une bande entre les murs et le milieu des pièces, sans toucher aux portes ni aux meubles. `CONFIG.large` et `CONFIG.petit` passent d'un plan à l'autre : **toute position écrite en dur dans le jeu en marche doit passer par `large`**. Un seul carrelage et un seul papier par maison, meubles d'équerre.
- *Des pièces simples* (version 109) : une pièce fermée a son sujet au milieu, son tapis, et un seul mur meublé selon ce qu'elle est (rayons de livres, plans de travail, cheminée, bannières). Quatre colonnes seulement dans les espaces ouverts. `S.garnir`, `MURALES` et `PAR_MAISON` (le plafond, pour les téléphones) dans `Salon.luau`.
- *L'eau* (version 110) : celle du terrain de Roblox, avec ses vagues, ses reflets et sa transparence, dans des bassins à margelle et à marches, éclairés par le fond ; un rond à chaque pas. `S.onder` marque où elle est, `S.inonder` la verse une fois la maison agrandie et l'enlève avec elle. **Tout rayon du jeu passe par `CONFIG.rayon()`**, qui traverse l'eau : sinon elle devient un sol. La marée qui montait est retirée.

**Le manoir a trois visages** ([grand séjour](apercus/manoir-145.jpg), version 145 ; [les autres](apercus/manoir-123.jpg), version 123) : couloir de grand hôtel au grand séjour (crème, bois presque noir, tapis rouge, plafond lumineux), gris-bleu à la bibliothèque, pierre claire à la réception. Matières de Roblox, aucune image sur les murs, les sols ni les tapis : lambris, cimaise, panneaux en relief, corniche. Couleurs : `D.BOISERIES` ; pose : `D.boiser`, `D.plafonner` (`Sauvegarde.luau`). Les formes viennent toujours de `outils/meubles/manoir.py` (`TENUES`, `Salon.luau`, `Manoir3D`).

**Le château a trois visages** ([images](apercus/chateau-119.jpg), version 119) : la nef en pierre grise, le cloître en calcaire, la salle aux colonnes presque noire. Matières de Roblox, aucune image : un même module sur chaque mur (soubassement, cordon, corniche, pilastres), de grandes dalles, une lanterne par travée. Couleurs : `SIGNATURES.PIERRES` ; pose : `SIGNATURES.empierrer` et `lanternes` (`Hub.luau`). Le lot `Chateau3D` n'est plus posé.

**Vraies matières** ([avant, après](apercus/matieres-141.jpg), version 141) : murs, sols, plafonds et boiseries des trois cartes finales, en pierre, enduit, bois et brique libres de droits, avec relief et rugosité. Images : `outils/matieres.py` ; modèle : `outils/matieres_modele.mjs`, numéro dans `Matieres3D` (`Config.luau`). Chargées après le départ du serveur, posées seulement si tout arrive ; `Matieres3D = 0` les coupe.

**Séjour abandonné, cimetière, forêt de piliers** ([images](apercus/place2-141.jpg), version 141.1) : des sièges sous des draps et un piano au grand séjour ; arbres morts, tombes et caveau au bord du chemin ; des poteaux serrés au nord-ouest des bureaux. Objets dans le lot « dehors ».

**L'ascenseur des Backrooms** ([images](apercus/ascenseur-142.jpg), version 142) : on y arrive tous ensemble. Les étages défilent derrière les vitres, une lampe lâche, la cloche sonne, et les portes s'ouvrent quand l'élu se transforme. Cabine et portes : `ascenseur` (`Sauvegarde.luau`) ; descente : fin de `Hud.client.luau` ; bruit : `python3 outils/effets.py ascenseur`.

**Lumières et ombres** ([images](apercus/lumiere-118.jpg), version 118) : on voit toute la pièce ; ce sont les ombres qui font le réalisme, pas le noir (`Ambiances`, `Lampes`, `LUMINOSITE` dans `Maison`). Paramètres, « Luminosité » : Normale d'office, Sombre, Claire ou Très claire. Une lampe sans ombre traverse les murs : ne pas rallonger les portées. De trois à dix lampes projettent des ombres, celles qu'on a devant soi d'abord ; trois au plus sur téléphone, aucune s'il rame ; les flammes vacillent ; la lune découpe les fenêtres au sol ; l'ombre du chasseur arrive avant lui à moins de 60 studs (`EFFETS.ombres`, `Client.client.luau`).

**Des cônes de lumière** ([images](apercus/lumieres-116.jpg), version 116) : au château et aux Backrooms, les plafonniers éclairent vers le bas, avec du noir entre deux (`CONES`, `LIEUX.percer`, `Partie.luau`).

**Reconnaître un lieu** : les pièces changent de place, chacun a ses meubles, ses murs et sa lumière. Le manoir : papier rayé ou enduit, boiseries, poteaux tournés. Le château : orgue, gisants, ossuaires, torches. Les Backrooms : peu de choses, mais chacune dit où l'on est (postes de travail, bassins, chambres). Tout est dans `Salon.luau` (`TOURNE`, `MEUBLES`, `S.habiller`).

**Teintes** (version 107) : bordeaux, ambre, bois sombre, pierre humide ; rien de vif. Les lots « meubles », « manoir », « chateau », « decor » et « signature » passent par `outils/meubles/patine.py` avant l'envoi ; ce qui n'est pas une image est éteint au départ de la partie par `LIEUX.patiner` (`Partie.luau`), les Backrooms par `NIVEAUX` (`Salon.luau`).

**Jamais loin d'un abri** : après la construction, `combler` (`Hub.luau`) ajoute trois armoires (quatre aux Backrooms) là où il n'y avait aucune cachette à moins de 30 studs.

**Façades et rue** ([images](apercus/facades-103.jpg), version 103) : le manoir en brique sombre, portique à fronton et grille de fer sur un chemin de terre ; le château en moellons, portail d'ogive, contreforts et braseros sur des pavés. Posées par `LIEUX.parvis` (`Partie.luau`) ; lot `outils/meubles/facades.py`, envoi « facades », numéro dans `Facades3D`. À 0, les anciennes façades.

**Une fiche par lieu** ([manoir](apercus/fiche-manoir.jpg), [château](apercus/fiche-chateau.jpg), [Backrooms](apercus/fiche-backrooms.jpg), version 106) : les zones communes une seule fois, puis la grande salle de chaque architecture et ce qu'elle fait faire au joueur. Tout est dans `SIGNATURES` (`Hub.luau`), posé en dernier.
| Architecture | Ce qu'on y fait |
|---|---|
| Grand séjour | Observer : cheminée ouverte des deux côtés, deux salons, de longues lignes de vue |
| Bibliothèque | Se cacher : allées étroites, rayons de trois hauteurs, coins de lecture |
| Réception | Choisir : l'allée d'honneur, rapide et éclairée, ou les bords, derrière les tables |
| Nef | Se risquer : une allée nue jusqu'à l'autel, des bancs qui cachent à moitié |
| Cloître | Tourner : une galerie sombre autour d'un jardin éclairé par la lune |
| Colonnes | S'abriter : colonnes éclairées par le pied, un trône entre quatre feux, des tombeaux |
| Bureaux | Chercher : postes dos à dos, néons de teintes différentes, une lettre aux carrefours |
| Piscines | Surveiller ses pas : l'eau ralentit (16 %), clapote, et se voit de loin |
| Hôtel | Fouiller : portes numérotées, comptoir, chambres à deux issues |

- *Lumière* : au plafond, une lampe sur trois est morte (une sur deux aux piscines et à l'hôtel) (`Lampes`) ; ce qui éclaire est posé quelque part (`S.lumiere`, `S.projeter`, jamais éteint par le tri). Brume et pénombre par architecture : `Ambiances`.
- *Mobilier* : `outils/meubles/signature.py`, envoi « signature », numéro dans `Signature3D`. À 0, les anciennes salles.
- *Étages, annexes, sous-sols* : `LIEUX.ETAGES`, `LIEUX.ANNEXES` (`Partie.luau`), `CAVES` (`Salon.luau`).

**Cours et sous-sols** ([images](apercus/lieux-71.jpg)) : seize objets dans `modeles/dehors/dehors.glb`, faits par `outils/meubles/dehors.py`, placés par `COUR` et `CAVES` dans `Salon.luau`. Même envoi, avec « dehors », numéro dans `Dehors3D`.

**Particules et bruits maison** : `modeles/effets`, faits par `outils/effets.py`. Même envoi, avec « effets », numéros dans `Effets`.

**HUD** ([image](apercus/minuteur-mue-116.jpg)) : en haut au milieu, le temps en gros chiffres blancs cernés de noir, jamais rouges, sans plaque (version 133), et « 3 survivants » en rouge (la seule phrase permise en partie) ; en haut à droite, la poche ; en bas au milieu, une ligne fine sans texte (le souffle d'un voleur, la prochaine vision du chasseur). Bords à peine assombris (version 120, [vue du joueur](apercus/vue-joueur-120.jpg)). **Aucune autre phrase en partie** (version 110) : ce qui se passe s'entend. Une annonce du hall (rang, succès) attend le retour.

**Polices** (version 124) : Oswald partout ; machine à écrire pour le nom du jeu, les panneaux et les bulles (`UI.MACHINE`).

**Menus** ([images](apercus/ecrans-93.jpg)), d'après les planches du créateur : une seule palette ([images](apercus/menus-125.jpg), version 125, `UI.P`) : fenêtre #12151B, cartes #1B2028, bordures #2E3542, textes #F3F4F6 et #9CA3AF. Un seul accent, l'ambre #C49A45 (version 129) : choisi, survolé, à acheter ; vert, bleu et rouge éteints dans les fenêtres. Icônes d'une seule couleur. La rareté : un filet et des rayons à 15 %. Au hall : le temps tout en haut, trois cartes de vote carrées dessous, bourse et rangée d'icônes à droite, « Être le prochain chasseur » et ta chance à gauche, une barre fine en bas (Inventaire, Boutique, Tâches, Émotes) ([image](apercus/hall-128.jpg)) ; panneaux en verre fumé, contours de 1 px (version 127). Pas de classement à l'écran. Composants : `UI.relief`, `UI.bouton`, `UI.touche`, `UI.image`, `UI.eclairer` (`Interface.luau`), `vitrine` et `onglets` (`Menu.client.luau`). Images : `python3 outils/icones.py`, dans `modeles/menus`, envoyées avec « menus », numéros dans `Images`.

**Matières mates** ([images](apercus/version-130.jpg), version 130) : les trois chasseurs et leurs skins passent par `python3 outils/sculpture/mater.py <dossier des originaux>` (gris, os, cuir sombre, bordeaux séché, aucun brillant) ; **une seule fois par modèle, après l'avoir resculpté**. En marche comme à l'arrêt, chacun reste de travers : `DANSES.travers` (`Client.client.luau`). Les voleurs : tenues éteintes, harnais, sacoche, lampe de poitrine (éteinte, elle n'éclaire rien).

**Attitudes** ([images](apercus/personnages-122.jpg), version 122) : au hall comme dans les menus, personne ne se tient au garde-à-vous. Poses et souffle : `C.attitude` ; lumière et socle des portraits : `C.Rasante`, `C.Penombre`, `C.poserSocle` (`Catalogue.luau`). Chaque combinaison a sa toile et sa brillance (`etoffe`, `outils/sculpture/survivant.py`).

**Caisses** : trois caisses payées en pièces (150, 400, 750), qui donnent un article qu'on n'a pas encore. Les chances affichées sont celles du tirage (`Caisses` et `C.chances`, `Catalogue.luau`). L'onglet n'existe pas dans les pays où Roblox interdit le hasard payant.

**Fin de partie** : qui a gagné, et la récompense, petite, au bas d'une image fixe (`UI.victoire`), six secondes ; un clic la passe. **Ni film, ni danse, ni nombre de survivants ou de voleurs pris : demandes du créateur, ne pas les remettre.** Le cadeau du jour garde la petite carte (`UI.resultat`).

**La roue du hall** ([image](apercus/ecrans-97.jpg)) : à droite en arrivant. Un tour gratuit par heure (`Roue.repos`), seulement devant elle, et elle tourne pour tout le monde. Trois anneaux : une part dorée fait tourner l'anneau suivant, le centre donne un article épique qu'on n'a pas (un tour sur 24). Toutes les parts d'un anneau ont la même chance, donc ce qu'on voit est vrai. Environ 5 pièces par tour, exprès. Lots : `Roue` (`Config.luau`) ; formes : `CONFIG.monterRoue`, la même au hall et à l'écran. Contrôle : `test_roue.mjs`. *Salon vocal* : une clé qui ouvre un salon privé où n'entrent que les comptes qui ont la voix ; elle n'est pas tirée pour un compte sans voix. *Tenue Sarcelle* : offerte aux membres du groupe Roblox ; **écrire le numéro du groupe dans `Groupe` (`Config.luau`)**, à 0 elle n'est montrée nulle part.

**Tableaux** ([images](apercus/tableaux-80.jpg)) : de vraies peintures du domaine public, jamais rognées, une seule fois chacune par partie, loin des portes et sans rien devant (`S.accrocher`, `Salon.luau`). Manoir : *La Nuit étoilée*, *Dante et Virgile*, *Scène de chasse sous la neige*, et des avis de recherche (le cerf). Château : *Stańczyk*, *La Nuit étoilée*, *Le Chevalier aux fleurs*. Backrooms : aucun. Les cinq au hall. Listes et numéros : `Tableaux` et `Murs` (`Config.luau`).
- *Cadres* ([les dix](apercus/cadres-80.jpg)) : deux par toile, à ses proportions, avec plaque et lampe. Le riche pour un grand format (sept fois sur dix), le sobre pour un petit ; la taille se tire au sort à chaque partie, donc un même tableau change d'une partie à l'autre. Baroque, pavillon de chasse, retable, ébène, roses ; chêne, noyer, ébène, frise rouge, ruban. Faits par `outils/meubles/cadres.py`, dans `modeles/cadres` ; pour les voir : `node cadres.mjs`. Même envoi, avec « cadres », numéro dans `Cadres3D`. À 0, de simples plaques.
- *Drapés* : Roblox interdit la nudité, même partielle et même peinte. Les corps nus de deux tableaux portent des vêtements ajoutés par `python3 outils/tableaux/draper.py <dossier des originaux>`. Ne pas envoyer les originaux.
- *Avis de recherche* : `python3 outils/tableaux/avis.py`. Pour renvoyer une image : la même action, avec « tableau_nuit » par exemple.

**Le culot paie** : esquiver la hache de peu rapporte 4 pièces et du souffle. Réglage : `Esquive`.

**Panneau admin** : écrire `/admin` dans le chat, à tout moment (hall, partie, spectateur, film) ; il passe devant tout et reste ouvert quand la partie commence ou finit. Le message n'est montré à personne. Secours si le chat est coupé : M → Paramètres → Admin. Réservé aux noms d'utilisateur écrits dans `Admins` (`Config.luau`), aujourd'hui `antoninbretaud` et `Ryaan4980`, et à personne d'autre, même dans Studio ; le serveur le revérifie à chaque ordre. C'est le nom de compte (le @), pas le nom affiché : si l'un des deux le change sur Roblox, il faut corriger la liste. En haut, l'état de la partie ; à gauche, les joueurs et ce qu'on peut faire pour celui qui est choisi (pièces, prochain chasseur, soigner, rejoindre, amener, expulser en deux clics) ; à droite, la partie (lancer, +1 minute, geler le bot, courant, victoire), le prochain lieu, sa version (bureaux, piscines ou hôtel aux Backrooms ; pour une seule partie) et sa difficulté, puis soi. Un bouton éteint ne sert à rien à cet instant.

**Hall** ([images](apercus/hall-78.jpg), [écran](apercus/hall-81.jpg)) : une seule grande salle de manoir. En face, la porte rouge entre deux escaliers, la galerie et son vitrail, et une statue par chasseur, sans écriteau : E à ses pieds vote pour son lieu. À l'ouest la boutique ; à l'est la garde-robe, les tâches et le classement ; au sud la cheminée, le cadeau et le salon privé. Environ 1 200 pièces, contre 6 220 pour l'ancienne décharge. Tout est dans `place` (`Hub.luau`), les matières dans `P.vieillir` (`Partie.luau`). Ne pas y remettre de bibelots.

**Les parties s'enchaînent** ([écrans](apercus/ecrans-78.jpg)) : dès qu'on arrive au hall, on joue la prochaine. Vote et compte à rebours (30 s seul, 45 s à plusieurs, `Entracte`), toujours jusqu'au bout : **ni bouton « Je suis prêt », ni raccourci, ne pas les remettre** ; partie, résultat, et on recommence. « Pause » laisse passer son tour ; seul, le départ attend qu'on ait fermé sa fenêtre. Un nouveau venu lit d'abord une page.

**Chance d'être le chasseur** : affichée en pour cent, et c'est la vraie (`P.choisirCerf`). Elle monte tant qu'on ne l'a pas été, retombe à zéro juste après, triple si on le demande, tombe au quart si on n'en veut pas. « Être le prochain » (400 pièces) l'assure. L'ordinateur garde 30 % des parties à plusieurs si personne ne veut le rôle.

**Habitants** : au hall, E fait parler Marcel (boutique), Boulon (garde-robe), Mirza (la porte) et Le Vieux (la cheminée). Textes : `Pnj` dans `Config.luau`.

**Le break du cerf** : dans la rue, secouer sa voiture (E) lance son alarme trois secondes plus tard. Elle attire le chasseur dehors ; une fois par minute. Réglages : `Break`.

**Plus de lampe torche** : les lieux sont un peu plus clairs, une faible lueur froide suit la vue, rien d'autre n'éclaire.

**Portes** : toutes fermées au départ. Marcher vers une porte l'ouvre sans bruit, courir la fait claquer ; E la referme derrière soi. Ouverte ou en mouvement, elle ne bloque personne (`PortesPoussees` dans `Config.luau`). Le cerf bot n'ouvre que celles de son chemin, d'un coup sec qui s'entend : une porte ouverte veut dire que quelqu'un est passé.

**Langue** : français ou anglais, d'après le compte Roblox, à changer dans Paramètres. Les scripts s'écrivent en français ; le dictionnaire est `CONFIG.Mots`, à la fin de `Config.luau`.

**Version** : écrite dans Paramètres (`Version` dans `Config.luau`), pour savoir quel fichier est ouvert.

**Contrats** : sept parties sur dix, une règle change (six en tout) (commande payée triple, une minute de plus à tenir, courant qui saute, chasseur à l'oreille fine, maison vidée, chasseur pressé). Tiré au sort au départ, dit par une voix après l'arrivée, rappelé dans la pause ; jamais si un des joueurs a fait moins de trois parties. Réglages : `Contrats` et `ChanceContrat` dans `Config.luau`.

**Aide des premières parties** : coupée (`Conseils = false` dans `Config.luau`), demande du créateur.

**Roue** : au hall, B (croix bas à la manette, « Émotes » sur téléphone) ouvre ou ferme la roue ([image](apercus/version-133.jpg)) : un grand disque gris en six parts, une silhouette dans sa pose par emote (`POSTURES`, `Menu.client.luau`), la page suivante au centre. Celle de Roblox est coupée. Rien de cela en partie pour les voleurs.

**Première partie** : à la fin de la toute première partie d'un compte, 100 pièces de plus (`PrimePremiere`).

**Guide de la première visite** ([images](apercus/guide-112.jpg), version 112), d'après la planche du créateur : six étapes. Le hall vu d'en face, dans l'ombre ; une seule chose éclairée (vote, tâches, porte de la maison, pièces), une flèche dorée qui tape vers elle, une carte à filet bronze avec la tête du cerf. « Passer le guide », × ou N pour partir. La caméra et le corps du joueur sont rendus à la fin (`finir`). Le départ l'attend. À revoir : « ? » à côté de sa fiche, ou Paramètres → Tutoriel. Étapes : `Guide` (`Config.luau`) ; code : fin de `Menu.client.luau` ; contrôle : `test_guide.mjs`.

**Carrière** (M → Quêtes → Carrière) : sept rangs, d'après le butin volé et les actions, et huit succès à trois paliers, payés tout seuls. Les rangs 3, 5 et 7 donnent un titre, qui ne s'achète pas. Le rang s'affiche au-dessus des têtes au hall, sauf si on porte un titre. Réglages : `Rangs`, `Reputation`, `Succes`.

**Talents et outils** (M → Quêtes → Talents), pour les voleurs. Ils aident vraiment en partie, donc **ils ne s'achètent pas**, ni en Robux ni en pièces (les pièces se vendent en Robux) : ils viennent avec les rangs.
- *Talents* : un point par rang, six en tout pour douze niveaux, repris gratuitement. Vitesse (+1,5 % par niveau), saut (+8 %), hauteur des rebords (+20 cm), portée de ramassage (+14 cm). Réglages : `Talents`.
- *Outils* : un seul à la fois. Œil au trésor (rang 2, une flèche vers la montre ou le coffret le plus proche), balle de baseball (rang 3, lancers plus forts), aimant (rang 4, ramasse de plus loin), doublure (rang 5, deux fois moins de pertes quand on est pris).

**Boutique** : environ 165 articles, dont près de la moitié en réserve depuis la version 87 (skins, chapeaux et accessoires taillés pour les ratons laveurs) (`reserve = true` dans `Catalogue.luau` : invisibles et impossibles à acheter, sauf pour qui les a déjà ; retirer le mot les met en vente), douze rayons ([skins de voleur](apercus/skins-58.jpg), [anciens skins et chapeaux](apercus/garde-robe.jpg), [véhicules](apercus/vehicules.jpg), [écrans](apercus/boutique-talents.jpg)). Tout est décrit dans `Catalogue.luau`.
- *Sacs et véhicules* : hors vente depuis la version 92, plus rien ne les utilise en partie.
- *Compagnons* : retirés en version 132, hall compris, ni effacés ni remboursés. **Ne pas les remettre.**
- *Effets* (les traînées ont été retirées en version 75, leur prix rendu en pièces) : au hall. Jamais en partie, ils trahiraient les voleurs.
- *Titres* : au-dessus des têtes au hall, et à côté du nom des vainqueurs dans le film de fin.

**Surnoms** : l'écran de fin dit ce que chacun a fait (« Aimant à ennuis », « Gros bras »…). Liste : `Surnoms`.

**Tâches du jour** : cinq par jour, à encaisser dans la fenêtre Tâches ; on peut changer la liste une fois par jour (`NouvelleListe`, 40 pièces). Une tâche finie et oubliée est payée le lendemain. Liste : `Quetes` dans `Config.luau` ; compte et paie : `Economie.luau`. **Inventaire** : seulement ce qu'on possède, pour s'équiper.

Codes cadeaux : la liste `CODES`, en haut de `Economie.luau`, est vide, et la page « Codes » reste cachée tant qu'elle l'est. Pour en ouvrir un : `CODES = { NOM = 100 }` (100 pièces, une fois par compte). Le dépôt se lit : ne l'y écris qu'au moment de le donner.

**Bonus entre amis** : dans la même partie qu'un ami Roblox, chacun des deux gagne 20 % de pièces en plus sur le butin et les actions, pas sur les quêtes, les succès ni les rangs. Réglage : `BonusAmi` dans `Config.luau`.

 **V** sert à parler si tu as choisi « Touche V ».

## Règles
- **Le but** : tenir jusqu'à 0:00. **La durée dépend du nombre de joueurs** : 2 min seul, puis 2 min 30, 3 min, 3 min 30 et 4 min à cinq (`Durees`). À 0:00, le jour se lève et chacun garde ce qu'il a en poche. Tout le monde pris avant : le chasseur gagne.
- **Peu de joueurs** : à un ou deux voleurs, l'ordinateur ajoute des copains pour être trois (Gus, Nono, Zouzou…). Ils ramassent des pièces, fuient, crient, et se font prendre : ils occupent le chasseur. Seul, on peut aussi être le chasseur, contre trois d'entre eux. À deux vrais joueurs face à face, le voleur a une vie de plus (`ReleveSeul`). Réglages : `Complices` ; `bande = 0` les retire.
- **Le tirage** : tout le monde arrive ensemble dans la rue, libre de bouger. En haut de l'écran, les têtes défilent avec leur vraie chance d'être le chasseur (`Partie.tirage`, `EFFETS.roulette`) ; six secondes plus tard, l'élu se tord et devient la bête là où il se trouve, devant les autres (`DEHORS.muer`). L'ordinateur arrive lui aussi déguisé en survivant. `Intro` : 8 s, prises ni sur l'avance ni sur la durée.
- **La transformation** (version 124, environ cinq secondes) : quatre craquements, quatre poses nettes, éclairées par une lampe qui le suit ; un éclair, puis la bête se déplie en hurlant. Instants : `Mue` ; gestes `mue` et `eveil`, `EFFETS.mue` (`Client.client.luau`), `DEHORS.muer` (`Maison.server.luau`).
- **Les surprises** (version 116) : une par partie, deux à partir de 200 s, au milieu, annoncées par un bruit. *Téléphone* : il sonne, le chasseur l'entend aussi ; décrocher rapporte 45. *Noir* : le courant saute 13 s. *Brume* : on ne voit plus à 38 studs, lui non plus. *Fureur* : tout le monde accélère 11 s. Réglages : `Surprises` ; code : `P.surprise` (`Partie.luau`), image dans `Hud.client.luau`.
- **Les flacons** (version 116) : trois par maison, bus sur place avec E. Vitesse (+25 %, 7 s), vision (le chasseur à travers les murs, 9 s), silence (14 s sans bruit), souffle (12 s de course gratuite). Ils aident en partie, donc ils se trouvent et **ne se vendent jamais**. Réglages : `Flacons`.
- **Une caisse offerte** toutes les cinq parties finies (`Fidelite`) : cinq cases sur l'image de fin, rien qui expire.
- **Le départ** : une fois transformé, l'ordinateur attend 12 s (`DelaiProprio`), puis il crie, et il chasse. Un joueur chasseur peut marcher pendant ce temps (70 % de sa vitesse), sans pouvoir prendre personne. Il voit ses deux mains, et de plus haut qu'un voleur.
- **Le dernier tiers** : lampes rouges, sirène ; le chasseur accélère un peu et entend de plus loin (`Etau`).
- **La boîte à musique** : cachée dans la maison. Trois secondes à la remonter sans bouger, puis elle joue douze secondes : l'ordinateur vient et reste planté devant s'il s'en approche ; un joueur chasseur, lui, voit seulement d'où ça sonne. Deux tours par partie, sans effet pendant l'alarme. Réglages : `Berceuse`.
- **Les nuits** : chaque victoire de suite ajoute une nuit : +15 % de pièces (75 % au plus), un chasseur plus malin, et une règle qui change à partir de la troisième. Perdre ou partir fait retomber à la moitié ; le record reste. Réglages : `Nuits`.
- **Pris** ([images](apercus/morts-85.jpg)) : le jumpscare, une demi-seconde de noir, puis l'écran « Tu es mort » : Réanimer (R), loin du chasseur et avec la moitié de ses pièces, ou Continuer en fantôme (X) ; seul ou dernier vrai voleur debout, ce bouton devient « Aller au lobby ». Neuf secondes pour choisir (`TempsMort`), sinon fantôme. Deux réanimations par partie, trois avec un flacon de sels (`Releves`). Le chasseur parle pendant cet écran (« I'm so sorry », dit et jamais écrit). La victime ne voit pas sa mise à mort de l'extérieur : demande du créateur.
- **Mises à mort** ([images](apercus/morts-85.jpg)) : étranglé (soulevé d'une main à bout de bras, puis lâché), plaqué au sol (il se penche et appuie), traîné (fauché, tiré par la jambe, puis laissé là). **Lisibles de loin** : le chasseur tient sa proie d'un seul bras, à mains nues, loin de sa tête et de ses bois. **Le chasseur, lui, voit autre chose** ([images](apercus/prise-98.jpg), version 98) : un corps à corps à deux mains, le visage de sa proie plein l'écran (nuque, fracas au sol, morsure ; `EFFETS.MAINS` et `EFFETS.saisir`, `Client.client.luau`). **Les témoins voient le vrai meurtre, sans mise en scène** (version 99) : la victime part de sa vraie place, dans la pièce telle qu'elle est, et le corps reste où il tombe ; puis le chasseur tourne la tête vers le vivant le plus proche (`UI.assister`, `UI.partir`, `UI.epier`). Ni lumière, ni voile, ni noir ajoutés. Un peu de sang presque noir, ni chair ni plaie, parce que Roblox réserve la violence crue aux adultes. Tirage : `Mises` ; gestes : `PRISES` et `UI.MORTS` (`Interface.luau`) ; vue du chasseur : `REGARDS`, `EFFETS.prise` (`Client.client.luau`) ; contrôle : `IMAGES=1 SERRE=1 node test_morts.mjs`, puis `python3 emmeles.py cerf` (aucun maillage ne doit traverser l'autre, sauf la main qui serre).
- **Les morts** : le serveur dit d'avance où le corps va rester (`E.chute`), le pose sur le dos (`GISANTS`, `Config.luau`, `E.coucher`). Plus de physique.
- **Cris des voleurs** : de vraies voix, une des quatre tirée au sort à l'arrivée, quand ils sont pris ou qu'ils ont peur (`Cris`). Ils ramassent en silence.
- **Fantôme** : on regarde ceux qui tiennent encore (F pour changer), la liste des joueurs est à gauche, et E fait claquer un placard toutes les 15 s pour attirer le chasseur (`Hanter`).
- De 1 à 5 joueurs : quatre voleurs au plus, et un chasseur.
- **Le bot suit le niveau des joueurs.** De 1 à 10, d'après la moyenne des rangs, et un de plus par copain : **il ne court pas, il vient** : lent d'abord, il allonge le pas tant qu'il te voit (`lancee`), et ne rattrape un voleur qui sprinte sac vide que dans les derniers niveaux ; un sac plein ou un souffle à bout suffisent à se faire prendre. À mesure que son niveau monte, il entend et voit plus loin, cherche plus longtemps et ruse davantage, et les voleurs gagnent 4 % de pièces de plus par niveau. Il voit devant lui, rien dans le dos ni à travers les murs. **Il s'acharne sur un seul voleur** (`tenace`) : les autres en profitent. Une ronde sur cinq passe dehors. Mesuré au niveau 4 sur 28 parties simulées (version 94) : un joueur moyen tient 61 % du temps, un bon joueur 82 %. Tout est dans `BotCerf` et `niveauBot` (`Config.luau`).
- **0:00** : le chasseur s'arrête net, l'aube passe aux fenêtres, quatre secondes, puis retour au hall (`Aube`, `EFFETS.aube`).
- **Touché par un objet lancé**, le chasseur se protège ([image](apercus/effroi-72.jpg)) : la Créature lève une jambe et se cache derrière ses mains (`Poses`).
- **Armes** ([images](apercus/version-131.jpg)) : quatre, et rien d'autre. Trois ou quatre par partie (version 145) : pistolets, batte et extincteur au manoir ; battes et taser au château ; une de chaque aux Backrooms. Couchées sur un meuble, loin l'une de l'autre, jamais dans un couloir ; E pour prendre, clic pour s'en servir, une seule fois. *Pistolet* : une balle, de loin (95 studs), toute la maison l'entend. *Taser* : de près (24 studs), presque sans bruit, 3,6 s. *Extincteur* : un nuage court et large. *Batte* : au contact ; elle ne casse que si elle touche. Le chasseur titube, il ne meurt jamais. Jamais vendues. Le serveur seul dit si le coup porte (`P.degainer`, `P.semer`, `Partie.luau`) ; lueurs, fumée et bruits sont faits chez chaque joueur (`EFFETS.arme`, `Hud.client.luau`), tous brefs, contrôlés par `test_armes.mjs`. Réglages : `Armes`, `Arme` ; bruits : `python3 outils/effets.py armes`.
- **Passages bas** (version 131) : à la place des trous arqués, une trappe de service ou une grille d'aération au manoir, une brèche au château, une grille aux Backrooms. Le volet s'ouvre au passage. Le vide est le même partout, 3 studs sur 2,9 : une pièce invisible « Gabarit » le marque dans chaque passage (`donjon.passages`, `Hub.luau`).
- **Donjon** (version 131) : le sous-sol du château. Cellules, voûtes, chaînes, dalles, soupiraux, torches rares. Tout est rangé dans un dossier « Donjon » de la maison (`donjon.batir`, `Hub.luau`). Au château, les billets deviennent des bourses et les portefeuilles des parchemins ; les commodes, des coffres cerclés de fer.
- **Lot « donjon »** : passages, donjon et armes, faits par `outils/meubles/donjon.py`, dans `modeles/donjon`. Même envoi, avec « donjon », numéro dans `Donjon3D`. À 0, des blocs. Ne passe pas par `patine.py`.
- **Caméras** (version 130, `Vue` dans `Config.luau`) : le voleur voit étroit (70 à 75), le chasseur large (80 à 85) et de 2,6 studs plus haut ; première personne et souris tenue pour les deux, rendue par une fenêtre ouverte. Le voleur flotte un peu en marchant, le chasseur s'écrase sur chaque pied. « Champ de vision » (Paramètres) joue entre ces bornes.
- **À lancer** : plus rien dans les maisons (version 145, demande du créateur) ; seulement la balle de baseball, l'outil de rang 3.
- **Tiroirs** ([images](apercus/version-130.jpg), version 130) : commodes, chevets, bureaux, plans de travail, classeurs, malles, caisses, coffres. E : la vraie façade du meuble glisse (0,42 s, `P.tirer`) et reste ouverte ; la liasse est soudée au fond et se prend avec E. La moitié du butin de la maison y dort (`Caches`). Les autres ne sont jamais vides : un plan qui montre l'objet précieux le plus proche à travers les murs, un cœur ou des pièces. Fouiller fait un peu de bruit. Les tiroirs sont taillés dans les meubles par `python3 outils/meubles/tiroirs.py` (**à relancer après `patine.py`, avant d'envoyer « meubles », « decor », « signature » ou « props »**) ; leurs mesures : `TIRETTES` (`Salon.luau`). Un meuble sans tiroir à lui en reçoit un à sa taille, dans sa couleur et sa matière.
- **Ce qu'on vole** ([images](apercus/trouvailles-104.jpg), version 104) : 9 à 14 objets au plus par maison selon le nombre de voleurs (3 de plus en Facile, 2 de moins en Cauchemar, `Objets`) : cassette (14), billets (21), portefeuille (30), montre (50), coffret (90). La moitié dans les tiroirs, le reste posé seul sur un meuble, jamais par terre ; **immobiles, sans lueur, jamais en file**. L'invite E n'apparaît qu'à 6 studs et jamais à travers un mur, avec un petit reflet de temps en temps. Rien ne réapparaît. Montres et coffrets sont plutôt près de l'endroit d'où part le chasseur. Pris, on laisse tomber la moitié de son butin, en billets ; dans un piège, 15 %. Réglages : `Trouvailles`, `Pieces` ; code : `rangements`, `P.semer` (`Partie.luau`), le plat des meubles : `DESSUS` (`Salon.luau`) ; formes : `outils/meubles/trouvailles.py`, envoi « trouvailles », numéro dans `Trouvailles3D`.
- **La paie** : à la fin, une demi-pièce par seconde tenue debout, 60 si on est encore debout à 0:00, 40 de plus sans avoir été pris, et ce qu'on a volé (`Gains`, `P.solder`). Qui n'a rien pris de la partie ne touche rien. Mesuré en simulation, seul au niveau 4 : environ 290 pièces, dont plus de la moitié vient de la survie.
- **Se faire prendre.** *Un joueur chasseur* doit cliquer sur sa proie : le point au milieu de son écran devient ambre quand le clic porterait (10 studs, sans mur) ; toucher ne suffit pas. *L'ordinateur* prend au contact (4,1 studs). Ensuite c'est le jumpscare. Caché ou en plein plongeon, on ne risque rien. Réglages : `Capture`, `Contact` (`Config.luau`) ; code : `viser` (`Hud.client.luau`), `P.cliquer` (`Partie.luau`).
- **Le plongeon** : Saut une seconde fois en l'air. Une longue poussée à plat, une glissade sur le ventre, un instant par terre, puis on se relève. Un quart du souffle, ou ce qu'il en reste (6 % suffisent), et un instant où il ne peut pas te prendre. Un appui trop tôt est gardé un quart de seconde. On ne peut pas l'enchaîner. Contrôles : `test_plongeon.mjs`, `test_double_saut.mjs`. Réglages : `Plongeon`.
- **La maison sert aux deux camps.** Des lattes, que rien ne distingue, grincent dans les couloirs : le chasseur entend un voleur qui passe dessus ; le voleur entend le chasseur. Chaque porte a sa voix, celle de la cave est en métal.
- **Camper s'entend** : 16 s dans la même zone, et la maison craque, de plus en plus souvent ; le chasseur l'entend, le voleur est prévenu. Une cachette quittée reste fermée 45 s (`Planque`).
- **Les passages** : L'ordinateur garde les portes, les escaliers et les trous de mur autour du dernier endroit où il a vu ou entendu quelqu'un (`Enchaine`). Portée des bruits et temps de réaction varient un peu (`Flou`). Dernier tiers, ou dernier voleur debout : il allonge le pas et entend plus loin (`Etau`).
- **Fouiller** : devant une cachette, le chasseur appuie sur E ou clique ; les portes claquent, et celui qui s'y trouve est pris.
- **Cachettes** : on y regarde toujours vers la pièce. Armoires, dessous des lits, baignoires. On en sort avec E, Saut ou Maj. On n'y respire que 14 s (un trait se vide à l'écran), et il faut 8 s avant la suivante. Sous un lit ou dans une baignoire, on voit par une fente mais les yeux brillent, et le chasseur peut fouiller avec E. Réglages : `Cachette`.
- **Orage** : un éclair par minute environ, le même pour tous ; il éclaire la maison un instant, même courant coupé. Avec « Secousses et flashs : Doux », ce n'est qu'une faible lueur.
- **Ouïe du chasseur** : un bruit devant lui se voit à travers les murs ; dans son dos ou sur le côté, un arc autour du centre donne la direction et la distance, quatre secondes. Trois barres sous son nom disent qu'un voleur est près, sans dire où.
- **Frisson** ([image](apercus/peur-66.jpg)) : à moins de 34 studs du chasseur, un voleur se crispe et tremble. S'il court en s'éloignant, la peur lui donne 10 % de vitesse. Réglages : `Frisson` dans `Config.luau`.
- **Météo** : tirée au départ, la même pour tous et sans effet sur les règles. Pluie, brume, neige (au manoir) ou ciel clair ; jamais rien dans les Backrooms. Chances : `Meteos` dans `Config.luau`.
- **Ambiance** : l'écho change avec la taille et le sol de la pièce, la pluie s'étouffe sous le toit, les pas du voleur sonnent selon ce qu'il foule. Un pas lourd du chasseur fait bouger les lustres et, s'il marche au-dessus, tomber de la poussière du plafond. Il souffle de la buée dans le froid.
- **Voix de la maison** : horloges, feux, gouttes, moteurs, torches, néons ; chaque lieu a les siennes. Courant coupé, les moteurs se taisent. À une minute de la fin, une cloche sonne (aux Backrooms, le bourdonnement faiblit). Réglages : `Voix` dans `Config.luau`.
- **Dialogues** (version 110) : le chasseur parle quand il voit, quand il perd quelqu'un, quand il a sa vision, et quand il rôde (de là où il est) ; les voleurs aussi : poursuite, copain pris, cachette usée, maison qui craque, aube proche. Le guide et les règles du soir ont leur voix, pour qui joue en anglais. **En anglais pour tout le monde : les voix françaises sont retirées, ne pas les remettre** (version 112) ; en français, le guide est muet. Une bande de son par personnage (Roblox limite les envois) ; chaque réplique y a sa place, écrite dans `Dits` (`Config.luau`) par `outils/voix.py`. Jouées par `UI.dire` (`Hud.client.luau`), contrôlées par `test_dits.mjs`. Rythme : `Rode`. **Plus rien d'écrit.** Pour les renvoyer : la même action, avec « dit_cerf_en » par exemple.
- **Voix du cerf** : il hurle en voyant quelqu'un (une fois toutes les 40 s au plus), rit quand un voleur tombe, et respire lourdement. Sons faits par `python3 outils/effets.py voix`.
- **Peur** : un grondement sourd pendant toute la partie, des bruits au loin quand le chasseur n'est pas là (jamais ses pas ni une latte : ils ne trompent pas), sa respiration à moins de 40 studs, un coup quand il te voit, cinq secondes de silence quand tu l'as semé. Sons et volumes : `Frayeurs` dans `Config.luau`.
- **Image** : chaque lieu a sa pénombre, son contraste et sa teinte ; les Backrooms ont une brume qui cache tout au-delà de 120 studs, et quelques néons qui faiblissent, toujours les mêmes, sans rapport avec le chasseur. Un léger grain couvre l'image en partie. « Secousses et flashs : Doux » fige le grain et les néons, « Détails d'ambiance : Non » enlève le grain. Réglages : `Ambiances` et `GrainImage` dans `Config.luau`.
- **Jumpscare** ([images](apercus/jumpscares-100.jpg)) : quatre temps, d'après la planche du créateur : il apparaît au bout d'un couloir, il court et s'arrête tout près, il saute, sa gueule prend l'écran. Aucun noir avant ni pendant. Tout se joue dans le monde, avec de vraies lumières et ombres : `UI.couloir` bâtit un bout de couloir loin au-dessus de la carte, chez le joueur seulement, aux murs du lieu. **Toujours de face** ; à la fin, la tête se penche d'environ 15°, comme sur la planche. Il a les mains nues. Presque tout reste dans l'ombre : contre-jour, ombre portée, ampoule qui lâche. Pendant qu'il court, les plafonniers lâchent un par un derrière lui (version 145, [images](apercus/jumpscares-145.jpg)). **Toujours les quatre mêmes temps** (`UI.PEURS.complet`, version 98), demande du créateur : ne pas remettre de variantes. Poses : `UI.POSES` ; cadrages : `UI.GUEULES`. « Secousses et flashs : Doux » : ni secousse, ni noir bref. Le noir de la scène a son propre écran (« Noir »), qu'aucun autre effet ne touche. Si la scène ne peut pas se jouer, le chasseur bondit en 3D dans une vignette, sans image envoyée, et la console (F9) dit pourquoi.
- **Détails d'ambiance** (Paramètres) : « Non » coupe tout ce qui se dessine (pluie, poussière, clair de lune, lustres), pour un appareil qui rame. Les sons restent.
- **Démarches** ([images](apercus/marche-72.jpg)) : le pied reste planté là où il se pose, le bassin passe par-dessus, le corps penche dans les virages. À l'arrêt, chaque chasseur a trois manies ([images](apercus/manies-72.jpg)), coupées dès qu'il voit quelqu'un. Réglages : `CONFIG.Pas`, `CONFIG.guetter`.
- **Regard** : quand le chasseur est à moins de 34 studs et en vue, un voleur tourne la tête vers lui : regarder ses copains renseigne. Jamais si le voleur est caché.
- **Panique** : quand le cerf est tout près, les bords rougissent et la caméra du voleur part par saccades. « Secousses et flashs : Doux » la supprime.
- Si quelqu'un part, la moitié de son butin reste par terre et la partie continue. Si le chasseur part, les voleurs gagnent.

## Publier et configurer
1. Fichier → Publier sur Roblox. Nombre maximum de joueurs : **5**.
2. Paramètres du jeu → Sécurité → **activer l'accès aux API** (sauvegarde).
3. Paramètres du jeu → Communication → **activer le micro**. Seuls les comptes autorisés par Roblox ont la voix.
4. Remplir le questionnaire de contenu en déclarant la **violence** (mises à mort), le **sang** (un peu, irréaliste) et la **peur**. [Règles de Roblox](https://create.roblox.com/docs/en-us/production/promotion/content-maturity.md).
5. Classement : dans le Creator Hub, déclarer le magasin ordonné `TrashBandits_Butin` pour l'onglet Global de Roblox. Le panneau du hub marche sans cela.

## Achats en Robux
Crée-les dans le Creator Hub → Monétisation, puis recopie leurs numéros dans `Config` :
- **Game Passes** (achetés une fois) : `Passes.vip`, `Passes.fourrures` (Garde-robe), `Passes.chasseur` (Chance de chasseur x2), `Passes.collection` (Pack Collectionneur : deux titres, sans effet en jeu).
- **Developer Products** (rachetables) : les quatre lignes de `Packs`.

Un numéro à 0 affiche « Bientôt » et ne vend rien. Rien n'est donné avant la confirmation de Roblox et l'écriture de la fiche. Les objets utiles s'achètent aussi en pièces ; les skins n'avantagent personne. Le VIP double les pièces, pas la force.

## Tests
En Studio, Play, puis colle un fichier de `tests/` dans la barre de commandes côté serveur. Chacun répond « TOUT BON » ou l'erreur :
- `test_manche.luau` : une manche entière.
- `test_achats.luau` : reçus Robux avec un faux magasin.
- `test_sauvegarde.luau` : verrou des fiches et choix du cerf.
