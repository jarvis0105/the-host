# Don't Wake the Deer (ancien nom : Trash Bandits) : contexte de reprise

État au 23 décembre 2026. À lire en premier pour continuer, seul ou avec Claude. Le fonctionnement du jeu (touches, règles, publication) est dans le [README](README.md), les règles des écrans de jeu dans le [cahier du HUD](maquettes/CAHIER-HUD.md).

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
6. Refonte du hub, de la maison et des menus d'après [cette image](maquettes/reference-refonte.webp).
7. Après le premier essai du créateur dans Roblox, le 22 décembre 2026 : marche redressée, manoir à tours, serre et garage, camionnettes à la place de la décharge, cerf joué par l'ordinateur, tiroirs utiles, rugissements, feu et sol du hub ([images](apercus/convoi.jpg)).
8. La fuite : un vrai film de fin de 11 s quand les ratons gagnent ([images](apercus/fuite.jpg)). Idée du trajet en véhicule vue dans *Gamble With Your Friends*, scène et plans à nous.
9. Sensations, d'après un tour des jeux Roblox libres sur GitHub ([sources](CREDITS.md)) : pas du cerf calés sur ses pieds, étouffés par les murs, qui font trembler le sol de près ; gerbes aux coups et quand il finit dans le mur ; poussière de course ; souffle et tics de tête à l'arrêt ; mains à ressort ; orage au loin. Le cerf bot n'hésite plus à chaque bruit.
10. Peur et défaite (23 décembre 2026) : jumpscare en trois temps (des yeux dans le noir, un silence, la gueule plein cadre), écrans « CAPTURÉ », « ÉLIMINÉ » et « DÉFAITE » refaits, cerf bot qui devient plus dangereux au fil de la partie. Icône, miniatures et textes de la page Roblox dans [publication](publication/PAGE.md), bouton « Publier sur Roblox » dans `.github/workflows/publier.yml`.
11. Après une partie du créateur, le 23 décembre 2026 : plus de cadavres au départ, diadème et objets à lancer refaits, réveil (leurre) et citrouille, huit butins de plus tirés au sort ([images](apercus/objets.jpg)), trois difficultés, trois lieux ([images](apercus/lieux.jpg)), panneau admin, numéro de version dans Paramètres. Les lieux gardent la même charpente : `decorer`, au début de `Partie.luau`, repeint la maison pendant l'écran noir et en change les règles (traces plus longues dans la neige, lampes mortes, portes tombées, plus de lattes).
12. Demandes du créateur, le 23 décembre 2026 : fête de fin refaite (le cerf pleure en cage, sans sa hache, les ratons dansent : `fetes` dans `Hub.luau`, `DANSES` et `larmes` dans `Client.client.luau`), arrière-cour au hub (musée du casse, piste, mirador), parties plus longues (quotas de 4 à 8, seconde chance en solo), panneau admin réservé à deux noms, boutons, menu du hub, boutique et écran de victoire repris ([images](apercus/arriere-cour.jpg), [fête](apercus/victoire.jpg)).
13. Demandes du créateur, le 23 décembre 2026, après avoir confirmé que le jeu est fluide chez lui : 38 objets 3D de plus et toutes les pièces garnies, étage compris ([images](apercus/pieces.jpg), `KIT` et `garnir` dans `Hub.luau`), pelage en mèches des ratons et du cerf ([images](apercus/pelage.jpg), `pelage`), place du hub habitée ([image](apercus/place.jpg)), lumière plus claire et moins d'ombres, lampe qui révèle le butin, portes fermées au départ, complice au lieu de la serrure forcée, HUD du raton aéré sur téléphone. 
14. Demande du créateur, le 23 décembre 2026 : on entre par la porte d'entrée. Les ratons arrivent dans la rue, devant le portail ; le cerf dort au fond ; les camionnettes restent derrière. Haies, buis taillés, break du cerf, massifs, grille ([images](apercus/dehors.jpg), `rue` dans `Hub.luau`).
15. Demandes du créateur, le 23 décembre 2026, d'après une maquette HTML à lui : plus de bois sur les bords de l'écran, HUD compact au centre libre ([cahier](maquettes/CAHIER-HUD.md), [images](apercus/hud.jpg)), caméra qui panique quand le cerf est là (`panique` dans `Client.client.luau`), lueur d'un raton au sac plein ou à terre pour le cerf (`majLueurs` dans `Hud.client.luau`, `PorteeLueur` dans `Config.luau` ; le cerf bot n'en profite pas). Puis, sur son retour : une seule grille pour ordinateur et téléphone, pas de phrase qui redit la flèche, statuts en badges, alerte « COUCOU ! », bords rouges plus doux et rien en bas. Puis, d'après une planche à lui : boutons du téléphone en arc autour du saut, recharge en anneau, sac sur une ligne. Puis les menus et le hub dans le même style ([images](apercus/menus.jpg)) : plaques à liseré (`UI.lisere`), boutons à plat, choix groupés (`UI.choix`), place assombrie derrière une fenêtre, fenêtres en pleine hauteur sur téléphone. Puis, d'après une seconde planche à lui : boutons couleur bois, planche de titre, ruban de chantier sur la page Admin, et de vraies scènes 3D sur les écrans de victoire, de défaite et de capture (`UI.SCENES` et `poser` dans `Interface.luau`). Puis, sur son choix : HUD en ardoise sans bois, bois brûlé hors partie, boutique neutre avec pastilles de rareté ; jumpscare à gueule ouverte qui avale la caméra ([images](apercus/jumpscare.jpg), `UI.gueule`).
16. Demandes du créateur, le 23 décembre 2026 : boutique passée de 37 à 65 articles ([images](apercus/costumes.jpg)). Skins (carton, gilet d'éboueur, doré, radioactif à la place du toxique, Rodolf, bûcheron hanté), accessoires des deux camps, quatre sacs à motif, quatre démarches et deux emotes faites maison, quatre effets, titres, Pack Collectionneur. Tout est décrit dans `Catalogue.luau` (`costume`, `motif`) et posé par `C.costumer` et `C.poserSac`, les mêmes pour le corps en jeu et la boutique ; les mouvements sont `DANSES.allures` et `DANSES.effets` dans `Client.client.luau`.
17. Audit du code, le 23 décembre 2026, demandé par le créateur. Corrigé : **la sauvegarde ne se chargeait jamais** depuis le premier commit (`magasin and nil or {}` vaut toujours `{}` en Luau), donc ni pièces gardées ni achat en Robux validé ; un passe payé était oublié si Roblox ne répondait pas à l'arrivée ; une erreur en partie bloquait le serveur (`DEHORS.tenter`) ; le Flair ignorait les traces plus longues du chalet ; un joueur seul pouvait être envoyé vers un serveur déjà en partie ; une emote pouvait trahir un raton caché.
18. Demandes du créateur, le 23 décembre 2026, d'après ses planches : costumes et sacs recalés, scotch retiré, « Bûcheron vert » ajouté ; deux lieux, le château hanté et les Backrooms, avec leurs chasseurs, le Chevalier et la Créature ([costumes](apercus/costumes.jpg), [plans](apercus/chateau-backrooms.jpg)). `Chasseurs` dans `Config.luau`, `C.deguiser` dans `Catalogue.luau`, `LIEUX` et les capacités dans `Partie.luau` (le décor des lieux y est passé, `Hub.luau` était plein).
19. Preset du bot, donné par le créateur le 23 décembre 2026 : « dur mais pas impossible ». Un seul réglage pour les trois chasseurs, en parts des vitesses d'un raton (`BotCerf`, `gardiens` dans `Config.luau`) ; la vitesse ne monte plus pendant la partie, seuls la vue, la mémoire et l'insistance s'affinent. Le bot seulement : un joueur chasseur garde ses vitesses. Le même jour, essai d'un style réaliste, abandonné par le créateur : **on reste en voxel / low-poly**.
20. « Améliore le jeu sur tous les aspects », le 23 décembre 2026. Choix fait d'après les manques de l'audit, sans toucher au style ni au bot : aide des premières parties, contrats, carrière (rangs, succès, titres gagnés), surnoms de fin de partie ([images](apercus/carriere.jpg)). Fluidité : la lampe et le Cerveau relisaient les 4 000 enfants de la maison jusqu'à quinze fois par seconde ; ils passent par des étiquettes (`Butin`, `Piege`). Les récompenses de quête ne sont plus réduites par la difficulté Facile, l'annonce disait un autre montant.
21. Grande liste du créateur, le 23 décembre 2026 : 12 skins, 14 chapeaux, bandanas, tenues, capes, jet pack, 13 traînées, 9 emotes, 4 compagnons, 7 véhicules de convoi, talents et outils ([garde-robe](apercus/garde-robe.jpg), [véhicules](apercus/vehicules.jpg), [écrans](apercus/boutique-talents.jpg)). **Choix fait à sa place, à lui de le confirmer :** il demandait des « stats » et des objets utiles sans dire comment les obtenir ; ils viennent avec les rangs et ne s'achètent jamais, parce que les pièces se vendent en Robux. Tout est dans `Catalogue.luau` (`carnet` décrit les pièces, `C.monter` les assemble), `P.vitesse` et `capacite` dans `Partie.luau`, `E.talent` dans `Economie.luau`, `DANSES.rebord` (s'agripper), `trainees` et `apprivoiser` dans `Client.client.luau`, `carrosser` dans `Hub.luau`. Boutique à douze rayons avec vignettes en 3D (`UI.objet`).
22. « Un peu de réalisme, plus immersif », le 23 décembre 2026. Le style reste voxel : le réalisme vient de la lumière, du son et du corps. **Défaut trouvé au passage : depuis l'étape 14, chaque joueur cachait tout le dossier `Decor` en partie, donc la rue, les haies, le portail, le break et les murs invisibles** ; les ratons arrivaient sur un terrain vide. Seul `Decor.Hub` est caché désormais ([avant et après](apercus/rue.jpg)). Ajouté : météo, flaques, clair de lune aux fenêtres, poussière dans la lampe, buée, écho mesuré autour de la tête, pas selon le sol, pluie étouffée par le toit, ouïe sourde dans une cachette ou après un coup, œil qui s'habitue, lampe qui traîne derrière le regard, réception d'un saut, lustres et plafond ébranlés par le chasseur. Tout est dans « Immersion », à la fin de `Client.client.luau` (`sens` est la table partagée avec l'image) ; `Meteos` dans `Config.luau`.
23. « Améliore le ressenti, les personnages, le gameplay, les interfaces, les zones », le 23 décembre 2026. *Zones* : le château a de vrais remparts, un donjon, une herse, des douves ; les Backrooms ne montrent plus la rue ni le jardin, tout est pris dans un seul niveau jaune ([images](apercus/exterieurs.jpg), `LIEUX.remparts` et `LIEUX.niveau` dans `Partie.luau` ; `retires` et `rendre` y rangent puis rendent le décor de la rue). *Gameplay* : le gros lot, un objet par lieu qu'on porte à deux ([images](apercus/gros-lots.jpg), `GROS` dans `Partie.luau`, `GrosLot` dans `Config.luau`). *Personnages* : clins d'œil, regard, sourcils, oreilles, queue, peur (`sens.vivre` dans `Client.client.luau`, pièces marquées `Vie` par `pelage` dans `Hub.luau`). *Ressenti* : le butin vole jusqu'au sac, la hache siffle quand elle te rate, le sac plein fait tanguer la vue. *Interfaces* : page JOUER refaite avec les lieux en miniature ([image](apercus/jouer.jpg)).
24. Demandes du créateur, le 23 décembre 2026, d'après deux vidéos et deux planches à lui : « le monstre est réaliste, moins cubique », « bruitages qui font réellement peur », « vignette un peu saturée », « peu d'HUD enfantin ». **Cette étape remplace deux règles de style : les chasseurs ne sont plus en cubes, et l'affichage en partie n'est plus en Denk One.** *Chasseurs* : cerf, Chevalier, Créature, six skins de cerf et une gueule, sculptés en maillages texturés d'après ses planches ([monstres](apercus/monstres.jpg), [skins](apercus/skins-cerf.jpg), `modeles/monstres`, `outils/sculpture`) ; `C.charger` et `sculpter` (`Catalogue.luau`) les montent sur les mêmes articulations que les cubes, donc gestes, hache et accessoires suivent. **Ils n'apparaissent qu'une fois envoyés sur Roblox et leurs numéros écrits dans `Modeles3D` (README) ; à 0, les cubes restent.** *Lieux* : papier rayé, lambris, damier, tapis, appliques, une ambiance par lieu ([couloirs](apercus/couloirs.jpg), [pièces](apercus/interieurs.jpg), `LIEUX` dans `Partie.luau`). *Image* : bords noirs, contraste chaud, lampe large, flou dans les virages rapides. *Affichage* : texte et traits fins, sans plaque ni personnage ([image](apercus/hud.jpg)). *Sons* : `UI.hanter` et `Frayeurs`. *Jumpscare* : `UI.jumpscare`, avec un vide avant et un silence total après (`UI.taire`).
25. Demandes du créateur, le 23 décembre 2026, d'après une planche définitive ([image](maquettes/reference-v29.webp)) et cinq conseils (lumière chaude, matériaux distincts, profondeur, pas de grands vides, sons d'ambiance), en gardant l'architecture du manoir. *Chasseurs* resculptés : cerf aux épaules larges, bras fins, jean troué ; Chevalier noir et rouge à cape déchirée ; Créature très maigre aux bras immenses ([images](apercus/monstres.jpg)) ; puis, sur sa description, cerf aux bras plus fins, plus voûté à l'arrêt, hache au fer grossi de moitié ([fiche](apercus/fiche-cerf.jpg)). La hache et l'épée sont sculptées aussi (pièce `Arme`, posée par `C.armer`). Chacun a sa démarche (`DANSES.allures.cerf`, `chevalier`, `creature`). *Ratons* : bras fins, épaules tombantes, queue touffue, ballot de toile ; *fourgon* : calandre, ailes, rouille, galerie chargée ([images](apercus/ratons-fourgon.jpg)). *Lieux* : manoir en bois sombre, carrelage brun, tapis rouge à losanges ; Backrooms à losanges passés, piliers, armoires grises, canapés de cuir ; château plus sombre ([couloirs](apercus/couloirs.jpg), [pièces](apercus/interieurs.jpg), `LIEUX.manoir` et `LIEUX.passages` dans `Partie.luau`). *Fluidité* : `LIEUX.alleger` coupe les ombres des petites pièces et la surveillance des contacts du décor fixe. Hub et HUD non repris.
26. Demandes du créateur, le 23 décembre 2026 : cinq descriptions, une par personnage et une pour le hub. Chaque fiche est l'image du vrai modèle du jeu, corrigé là où il s'écartait du texte. *Créature* : mains bien plus longues, peau plissée et plus pâle ([fiche](apercus/fiche-creature.jpg)). *Chevalier* : grande épée noire à gorge rouge, bandes cramoisies sur l'armure, cape assombrie ([fiche](apercus/fiche-chevalier.jpg)). *Raton explorateur* : chapeau, sac de survie et tenue de baroudeur en boutique, sans effet en jeu ([fiche](apercus/fiche-raton.jpg)). *Hub* : un hall de manoir où l'on arrive, avec escalier, lustres de bougies, bannières, porte de garage sur la forêt et pickup rouillé ([images](apercus/hall.jpg), `P.hall` dans `Partie.luau`) ; aucun stand n'a bougé, deux conteneurs de l'ouest se sont écartés pour le passage.
27. Demandes du créateur, le 23 décembre 2026, d'après une description des Backrooms, un guide en cinq points et des photos de jeux d'horreur en hôtel : « monstres plus réalistes mais pas trop », grain léger, ombre et lumière, lieux bien plus réalistes. *Lieux* : papier et moquette imprimés, crasse, coulures, coins assombris, plafond crépi (`LIEUX.patine` et `PATINE` dans `Partie.luau`, des textures seulement, aucune pièce) ; manoir en papier gaufré vieil or sur bois rouge sombre et tapis à treillis ; Backrooms dans la brume, un néon sur sept en fin de vie ([Backrooms](apercus/backrooms.jpg), [manoir](apercus/manoir.jpg)). *Image* : `UI.ambiance` (`Interface.luau`) règle pénombre, contraste, teinte, brume et grain, d'après `Ambiances` et `GrainImage` dans `Config.luau`. *Chasseurs* : même forme et mêmes triangles, mais une matière fine peinte dans le relief (`micro`, `outils/sculpture/corps/forge.py`) : peau fripée et veinée, acier cabossé et rayé, poil, tissu ([images](apercus/monstres.jpg)) ; les fiches montrent encore la matière d'avant. *Guide* : le jeu avait déjà un modèle par monstre, les articulations, les animations, la lampe à ombres, le chemin calculé du bot, les cœurs et le souffle ; pas de squelette Mixamo, les corps sont déjà articulés par pièces.
28. « À améliorer » : le [bilan](BILAN.md) rendu annoté par le créateur, le 23 décembre 2026 (il en a retiré le carnet de collection : ne pas le faire). *Nom* : « Don't Wake the Deer », proposé parce qu'un autre « Trash Bandits » existe sur Roblox ; **à confirmer par lui**, et à vérifier sur Roblox avant de publier. Les noms internes (sauvegarde, dépôt, fichier) ne changent pas. *Boutique* : les 22 articles qui avaient le même nom que chez l'autre jeu sont renommés, bandanas, capes et jet pack redessinés (les emotes et traînées ne changent que de nom) ; sacs poubelle, violet et doré remodelés ; la cape se voit enfin, le Costaud perd son ballot quand il en porte une ; 13 traînées et effets en réserve ; codes d'essai retirés. *Lieux* : meubles propres à quatre lieux et deux nouvelles façades ([dehors](apercus/exterieurs.jpg), [dedans](apercus/interieurs.jpg)). *Affichage* : voile léger derrière les noms et les cœurs, textes des menus plus gros et plus courts. *Amis* : +20 % de pièces. 25 vieilles images effacées.
29. Bugs vus en ligne par le créateur, le 23 décembre 2026 (version 32.2). *« Départ dans 1 s » sans fin* : aux Backrooms, un néon détruit était replacé, Roblox lève une erreur et la boucle du serveur mourait. Corrigé, et `DEHORS.regler` repart au manoir si un lieu rate. Le simulateur refuse désormais, comme Roblox, de replacer un objet détruit. *Saut* : l'agrippement relançait le joueur près de tout meuble bas ; il ne sert plus que de 5,5 à 8 studs. À confirmer en jeu.
30. Retour du créateur, le 23 décembre 2026, sur la version 32.1 en ligne (version 32.3) : jeu difficile à comprendre, cerf qui se déplace bizarrement, animations ratées, lieu impossible à choisir. *Cerf bot* : il recalculait son chemin en repartant d'un point déjà derrière lui (demi-tours), fonçait en ligne droite dans les meubles et tournait d'un coup sec ; il saute les points dépassés, ne coupe tout droit que si la place est libre (`libre`), et pivote (`AlignOrientation`). *Animations* : la foulée suit la vitesse et la longueur des jambes, à l'envers en reculant, bassin de travers en pas de côté ; pose de saut, de chute et amorti (`UI.saut` dans `Interface.luau`, `DANSES.voler` dans `Client.client.luau`). *Compréhension* : le raton a toujours une phrase qui dit quoi faire, **ce qui remplace « pas de phrase qui redit la flèche » de l'étape 15** ; saut automatique du téléphone coupé. *Lieu* : le vote marchait, c'est le départ bloqué de l'étape 29 qui empêchait de le voir ; le serveur confirme maintenant le lieu demandé. Rien de tout cela n'est vérifié dans Roblox.
31. Demandes du créateur, le 23 décembre 2026 (version 32.4). *Mode d'emploi* : cinq pages à la première visite (`Tuto` dans `Config.luau`) ; ce n'est pas l'entraînement solo guidé, toujours écarté. *Queue* : son rythme multipliait l'horloge, donc elle fouettait à chaque changement de vitesse ; elle pend à l'arrêt, suit les pas en marche. *Pattes sous le sol à la réception* : cause probable, Roblox écrase un instant le personnage ; le corps et la vue remontent d'autant (`UI.voler`, `c.leve`). À confirmer en jeu.
32. Retours du créateur, les 23 et 24 décembre 2026 (version 32.5). *Corps raides qui glissent* : **les cinq corps utilisés en jeu avaient leurs articulations tenues par la physique (`IsKinematic = false`), donc les poses jouées par le client ne se voyaient pas.** Corrigé dans `retoucher` (`Maison.server.luau`) et `modeles/bandits.luau`, contrôlé par `test_monstres.mjs`. Toutes les remarques d'avant sur les animations sont à rejuger après ce correctif. *Sang* : chaque goutte cherche un vrai sol (`E.sang` dans `Economie.luau`, `test_sang.mjs`). *Jumpscare* : départ imprévisible, visage plein cadre d'un coup, morsure. *Textures* : taches adoucies, et `LIEUX.alleger` décale d'un cheveu les faces posées au même niveau, qui scintillaient. *Coup de hache* : la vue reste dans la tête (`UI.tituber`) ; à terre, la caméra suit le raton (`UI.suivre`). *Fuite* : le gros lot voyage sur le toit d'une autre camionnette. *Fin* : le chasseur sculpté pleure (`UI.pleurer`, `UI.larmes` ; les larmes cherchaient une tête en cubes), rugit et montre la cage quand il gagne (`UI.triompher`) ([images](apercus/fins.jpg)). *Effets et titres* : vrais billets, effets visibles à la fête des vainqueurs, titres plus grands et cités au générique. C'est la dernière étape faite.

## Audit

Notes et avis du 23 décembre 2026 (à modifier, à supprimer, à ajouter) : [BILAN.md](BILAN.md).

### Ce qui est solide
- **Boucle complète :** vol, transport, dépôt, mise à terre, capture, cage, sauvetage, résultats. Une manche dure 5 minutes.
- **Jouable seul :** après 18 s d'attente, la partie part avec un cerf joué par l'ordinateur.
- **Le serveur décide de tout :** butin, coups, captures, gains, achats, quêtes.
- **Sauvegarde :** réparée à l'étape 17, jamais essayée dans Roblox. Un seul serveur à la fois tient la fiche d'un joueur, donc ni perte ni doublon de pièces.
- **Achats :** rien n'est donné avant la confirmation de Roblox et l'écriture de la fiche.
- **Contenu :** 5 capacités par chasseur, 3 chasseurs, 5 lieux avec chacun son gros lot, 4 classes de ratons, 7 contrats, 134 articles dont 13 en réserve, 3 titres, 6 points de talent et 4 outils à gagner, 7 rangs, 8 succès, cadeau quotidien, 3 quêtes par jour, codes, classement, salons privés, chat vocal.
- **Vérification :** les contrôles automatiques passent (syntaxe, manches, achats et quêtes, écrans, effets, gestes, construction), et la place contient bien les 12 scripts de ce dossier. Le cerf bot a joué une partie simulée : il entend, vient, frappe et capture.

### Ce qui n'a jamais été vérifié
Le 22 décembre 2026, premier essai dans Studio : le serveur plantait au démarrage (`Lighting.LightingStyle` est interdit aux scripts, il se règle dans la place) et n'accueillait pas un joueur arrivé pendant la construction. Corrigé, puis le créateur a joué une première fois ; ses remarques sont l'étape 7. **Rien depuis l'étape 7, sauf la fluidité de l'étape 12, n'est confirmé dans Roblox** (une partie jouée le 23 décembre, sur une version inconnue ; le créateur trouve la maison différente des images) : les images du dossier `apercus` sont calculées en dehors du jeu. À regarder en premier :
- la marche des ratons, qui se faisait à quatre pattes ;
- le cerf bot dans les portes, les escaliers et la cave : son chemin dépend de Roblox, le simulateur ne le teste pas ;
- le départ des camionnettes, le col taillé dans la colline et le film de fin (cinq plans, réglés dans `fuite`, `Client.client.luau`) ;
- les pas du cerf (rythme et volume), le roulis de la vue pendant une secousse, la force de l'éclair, et si le tonnerre s'entend ;
- le jumpscare (cadrage, volume du cri, durée) et l'écran de défaite avec le cerf dans l'ombre ;
- les flammes du hub (des particules, invisibles dans les aperçus) et les nouveaux sons.

De l'étape 32 : **les corps articulés** d'abord (marche, course, queue, pieds au sol), la caméra quand on est à terre, les effets à la fête, les faces qui scintillaient.

De l'étape 28 : **le bonus entre amis** (Roblox doit répondre qui est ami avec qui ; le simulateur fait semblant), le poids du grand toit du chalet et ce que voit la caméra dessous, les meubles de chaque lieu à hauteur de raton, les capes pendant la course.

De l'étape 27 : **la brume et le grain** d'abord (trop forts ou trop faibles, sur téléphone surtout), les teintes par lieu, les textures posées l'une sur l'autre (`ZIndex`), le poids des textures en mémoire, le clignotement des néons.

De l'étape 26 : **l'arrivée dans le hall** d'abord (la caméra sous les lustres, le seuil entre le hall et la décharge, la montée de l'escalier, si un nouveau trouve la sortie tout seul), la fluidité du hub, plus lourd d'environ 1 260 pièces, et le tremblement des bougies.

De l'étape 25 : la noirceur du manoir (la lumière ambiante a baissé), la hache sculptée vue par le cerf, les trois démarches, les piliers et armoires des Backrooms sur le chemin du bot.

De l'étape 24 : **l'envoi des modèles** d'abord (jamais essayé : rien ne garantit que Roblox garde le nom des pièces, sinon `C.charger` les refuse et les cubes restent), puis les plis aux articulations pendant la course, la taille du cerf sous les portes (9 studs avec la ramure), la place de la hache dans la main, la fluidité des trois chasseurs sur téléphone, la noirceur des bords sur un petit écran, et tous les sons de `Frayeurs`, choisis à la mesure et jamais écoutés en jeu.

De l'étape 23 : **le gros lot à plusieurs** d'abord (le porter dans les portes et l'escalier de la terrasse, la gêne pour la vue quand on est seul, l'écart de 12 studs avec une mauvaise connexion), la fluidité du château, les visages vus de près, le dosage du sifflement de la hache.

De l'étape 22 : **la rue à l'arrivée** d'abord, puis la fluidité sous la pluie (sinon « Détails d'ambiance : Non »), le dosage des sons (réglé sur le niveau mesuré des fichiers, jamais écouté en jeu), la force des rais de lune et de l'éclair, le balancement des lustres, le retard de la lampe.

De l'étape 21 : **s'agripper** d'abord (la prise, le passage du rebord, les endroits où on ne devrait pas monter), les compagnons dans les portes et les escaliers, le film de fin dans un véhicule sans toit, la fluidité de la boutique sur téléphone (21 chapeaux en 3D d'un coup), les capes pendant la course.

De l'étape 20 : la lisibilité de l'aide en pleine action, l'équilibre des contrats (surtout « Livraison express » et « Maison vidée »), le rang gardé après avoir quitté.

De l'étape 19 : le bot en vrai (vitesse, cône de vue, recherche, virages du Chevalier) ; Roblox calcule son chemin, le simulateur non.

De l'étape 18 : la charge en ligne droite (`LinearVelocity`) et ses arrêts contre les murs, la Créature sous les portes, la pose de statue du Chevalier à côté des vraies armures, la lumière des deux lieux, le rythme des néons.

De l'étape 16 : les démarches et les emotes en mouvement, les costumes sur les quatre classes, le sac acheté du Costaud, les titres au-dessus des têtes.

De l'étape 15 : la force des saccades (et que la visée ne dérive pas), la lueur à travers les murs, la lisibilité des tuiles, les poses des personnages dans les trois scènes de fin, et surtout la place des boutons du téléphone autour du vrai bouton de saut (calculée d'après les tailles de Roblox).

De l'étape 14 : l'arrivée dans la rue, la porte d'entrée qui s'ouvre, les murs invisibles de la rue.

De l'étape 13 : la luminosité, les contours de la lampe, le complice à la cave, les mèches pendant les animations.

De l'étape 12 : les danses et les larmes, la montée du mirador, la durée réelle d'une partie, le son de la cloche.

Restent aussi à voir : la fluidité, le téléphone, la manette, une partie à plusieurs, la voix, la sauvegarde.

### Risques, du plus grave au moins grave
| # | Risque | Détail |
|---|---|---|
| 1 | **Fluidité** | Maison : environ 8 200 pièces et 81 lampes. Hub : environ 6 220 pièces et 31 lampes depuis le hall de l'étape 26 (4 800 et 25 avant). À l'étape 12 : 6 300 et 78, 3 700 et 23, fluide chez le créateur ; l'étape 13 n'est pas mesurée. Depuis l'étape 22, la rue et le jardin s'affichent aussi en partie : environ 1 140 pièces et 11 lampes de plus. À l'étape 23, le plus lourd est le château : environ 9 040 pièces et 71 lampes, contre 8 910 et 67 avant (Backrooms : 6 980 et 83). À l'étape 24 : manoir 8 680 pièces, château 9 560 et 76 lampes, Backrooms 6 750 et 88. À l'étape 25, un peu plus lourd en pièces : manoir 8 820 et 86, château 9 700 et 89, Backrooms 6 880 et 91 (corps et départ du convoi compris) ; mais moins d'ombres : 1 755 pièces en projettent au manoir au lieu de 2 097, 1 774 au château au lieu de 2 710. À l'étape 28 : manoir inchangé, chalet environ 8 810 pièces, abandonnée 8 980, château 9 450, Backrooms 6 400. À l'étape 27, mêmes pièces mais environ 890 textures de plus ou changées dans les Backrooms : à surveiller sur téléphone. Chaque chasseur sculpté compte 15 700 à 20 000 triangles en 15 ou 16 pièces, avec une texture de 2 048 pixels. |
| 2 | **Le bot** | Réglé sur le preset de l'étape 19, jamais joué. Calculé en ligne droite, sans obstacle, repéré à 25 studs : sac vide, il touche après environ 190 studs (7 pièces) ; sac plein, 110 (4 pièces). Seul contre lui, un complice ouvre la cage une fois ; la deuxième capture finit la partie. S'il est trop dur : `poursuite` d'abord. Un raton au dernier rang, tous ses points en vitesse et en dos, haltère à la ceinture, reste rattrapé sac plein, mais de très peu (21,4 studs/s contre 21,6) ; avec un ou deux objets, il sème le bot. |
| 3 | **Aide jamais vue par un débutant** | Dix phrases, au bon moment, une fois par compte (étape 20). À vérifier avec quelqu'un qui n'a jamais joué : comprend-il sans qu'on lui parle ? |
| 4 | **Équilibre non testé** | Le cerf ne sent plus les ratons cachés, et un raton discret seulement à moins de 14 studs. Si c'est trop dur pour lui : `PorteeDiscret` dans `Config.luau`. |
| 5 | **Luminosité** | L'éclairage « Realistic » de Roblox peut être plus sombre ou plus clair que les aperçus. |
| 6 | **Objets utiles en Robux** | Les boules puantes et les fromages s'achètent aussi en pièces, mais ils aident en partie. À surveiller. |
| 7 | **Triche** | Les téléportations et la vitesse sont contrôlées, pas la traversée des murs, ni la durée d'appui sur E, ni la portée des invites à 10 studs près. |
| 8 | **Script presque plein** | `Maison.server.luau` : environ 197 000 caractères sur 200 000. `Client.client.luau` : environ 199 200 ; `Hub.luau` : environ 194 600. **`Partie.luau` : environ 192 400 depuis l'étape 30, presque plein aussi.** `Catalogue.luau` : environ 167 800. Il reste de la place dans `Economie.luau`, `Salon.luau` (serveur) et `Interface.luau`, `Menu.client.luau` (joueur) ; pour un gros ajout côté serveur, y déplacer d'abord un morceau de `Partie.luau`. Sortir du code avant d'en ajouter. |

## Décisions à respecter

**Jeu**
- Le cerf est d'abord un vrai joueur. L'ordinateur le joue quand un raton est seul, et dans 30 % des parties à plusieurs si personne ne demande le rôle (décision du 22 décembre 2026, qui remplace « jamais une IA »). Ses cinq capacités restent.
- Le butin se charge dans des camionnettes. Dès qu'un raton y dépose quelque chose, le véhicule file vers l'horizon, un raton au volant ; à la dernière livraison, tout le convoi part.
- Quatre ratons au plus : les cages, les quotas et l'équilibre sont prévus pour ce nombre.
- Pas d'entraînement solo guidé, pas d'endurance pour le cerf, pas de nouvelle architecture.
- La maison doit servir aux deux camps.
- Ne supprimer ni mécanique, ni sauvegarde, ni script qui marche.

**Style**
- Décor et ratons : voxel / low-poly. **Chasseurs : réalistes, d'après les planches du créateur** (décision du 23 décembre 2026, qui remplace « pas de réalisme » pour eux seuls ; il a refusé un essai en boules et en ovales). Comédie horreur sombre, ni pastel ni enfantine. Personnages cubiques, matières travaillées, lumière chaude dans la maison, nuit bleue dehors.
- Ratons nus par défaut. Depuis l'étape 21, tenues, capes et bandanas existent, demandés par le créateur ; aucun raton n'en porte sans l'avoir choisi. Cerf façon wendigo : grande ramure couleur os, deux yeux rouges dans des orbites noires sous des sourcils froncés. Garder la lueur autour très faible : une lueur forte noie les yeux.
- Violet en petites touches seulement. Pas de pierres rondes en guise de chemin.
- Écrans épurés : anthracite, jaune pour agir, rouge pour le danger, Denk One dans les menus, Special Elite en partie, sans plaque ni personnage à l'écran, icônes dessinées maison, aucun emoji.

**Honnêteté et droits**
- Ne pas copier un jeu existant, ni utiliser une marque.
- Ne rien afficher qui n'existe pas : pas de gemmes, de « Manoir hanté » ni de « +20 % de Robux ».
- Ce qui aide en partie (talents, outils) se gagne par les rangs, jamais en pièces ni en Robux. Exceptions déjà là : les consommables du risque 6.
- Le seul avantage du VIP est « Pièces gagnées x2, pour toujours ».

## Reste à faire
1. **Vérifier la sauvegarde dans le jeu publié** : gagner des pièces, quitter, revenir. Il faut l'accès aux API (README). Avant tout achat en Robux.
1. **Regarder un chasseur marcher dans Roblox** : les dix modèles sont envoyés et approuvés, leurs numéros sont dans `Config.luau` (version 32.1). S'il reste en cubes, Roblox a renommé les pièces : lire l'avertissement dans la console (F9).
1. **Ouvrir la place dans Roblox** et regarder la fluidité, la luminosité et le téléphone. Corriger ça avant toute nouveauté.
2. **Jouer à 3 ou 4 vraies personnes**, puis équilibrer avec `Config.luau`.
3. **Régler le cerf bot** (risque 2).
4. **Créer les 3 passes et les 5 produits** dans le Creator Hub, puis recopier leurs numéros dans `Config.luau`. À 0, le jeu affiche « Bientôt ».
5. **Vérifier que le nom « Don't Wake the Deer » est libre** sur Roblox, le donner à l'expérience, puis publier (étapes dans le README).
6. Ensuite seulement : le suivi du retour des joueurs après 1 et 7 jours.

## Reprendre le travail
- **Roblox Studio ralentit beaucoup le PC** (6 Go de mémoire) : ne pas l'ouvrir sans raison. Les outils ci-dessous s'en passent.
- Il faut Node.js. Blender sert aux vues 3D, Chrome et Python (avec Pillow) aux images des écrans.
- Se placer dans `outils/` avant de lancer une commande.

| Commande | Effet |
|---|---|
| `node verif.mjs` | Relit les 12 scripts : syntaxe et noms inconnus |
| `node test_manche.mjs` | Joue des manches simulées |
| `PARTIES="9 6" node test_manche.mjs` | Seulement ces morceaux du scénario, pour en lancer plusieurs à la fois |
| `node test_eco.mjs` | Codes, achats, quêtes, carrière, talents |
| `node test_hud.mjs`, `test_client.mjs`, `test_gestes.mjs` | Écrans de jeu, effets, gestes du cerf |
| `node test_tenues.mjs` | Démarches, emotes, effets, traînées, compagnons |
| `node test_sang.mjs` | Aucune goutte de sang en l'air |
| `CHASSEUR=1 SCULPTURES=1 node test_fete.mjs` | La fête, quand c'est le chasseur qui gagne |
| `node test_saut.mjs` | Foulée, saut, chute, amorti, marche de côté |
| `node test_vie.mjs` | Visages, queue, peur, gros lot porté seul puis à deux (`banc.mjs` : les vrais corps, commun aux deux tests) |
| `node test_monstres.mjs` | Les chasseurs sculptés : pièces, taille, yeux, pieds, hache, et les cubes si un modèle manque |
| `node test_frayeur.mjs` | Sons de peur : respiration, embuscade muette, silences |
| `SCULPTURES=1 QUI=chevalier node test_gestes.mjs` | Les gestes sur un chasseur sculpté (`SCULPTURES=1` devant n'importe quel test : comme si les modèles étaient en ligne) |
| `outils/sculpture` | Refaire un chasseur depuis les planches (voir `LISEZMOI.md` dans ce dossier) |
| `node modeles.mjs` puis `python scenes.py m_<article> …` | Chaque compagnon et chaque véhicule, en image |
| `VEHICULES="vehicule_neon vehicule_or" node test_film.mjs` | Le film de fin dans les véhicules des ratons |
| `node costumes.mjs` puis `python scenes.py c_<article> …` | Chaque article porté, en image ; et les vignettes de la boutique et des lieux (`o_<article>`, `o_lieu_<lieu>`, caméra dans `ecrans/objets.txt`) |
| `node test_immersion.mjs` | Météo, écho, sols, lustres, rue visible, tout rendu en sortant |
| `node immersion_maison.mjs chateau` | Les mêmes mesures dans une vraie maison : fenêtres, lampes, écho pièce par pièce |
| `node test_orage.mjs` | L'éclair, le tonnerre, et la lumière rendue après |
| `node test_film.mjs` puis `bash film.sh ecrans/f.png "0 3 5 8"` | Joue le film de fin sur les vrais corps, puis en rend les images clés (0 à 8) |
| `node test_fete.mjs` | Joue la fête de fin sur les vrais corps |
| `node maison_run.mjs` | Construit la maison et le hub, et écrit les fichiers pour Blender |
| `bash planche.sh accueil raton cerf-tel` | Images des écrans dans `outils/ecrans/` |
| `bash rendre.sh ecrans/x.png decor.json 0,8,166 0,14,104 19 eevee vite terre` | Vue 3D du hub (après `maison_run.mjs`) |
| `node lieux.mjs chalet`, `node vitrine.mjs` | Exporte la maison dans un lieu, ou tous les objets en rang, pour `affiche.py` |
| `node toiles.mjs` puis `bash toiles.sh` | Les tableaux peints de la maison |
| `node toiles.mjs` puis `python scenes.py …` | Une scène de fin, avec la lumière plate de Roblox (réglages en tête du fichier) |
| `bash vues.sh ecrans/x.png maison.json "0,8,166 0,14,104 19 vite terre" "…"` | Plusieurs vues 3D d'un coup, collées en une image |
| `node ecrire_place.mjs` | Met les 12 scripts dans `PasChezMoi.rbxl`, **Studio fermé** |
| `node lire_place.mjs` | Doit afficher 12 fois « identique » |

- L'ordre habituel : modifier un script, lancer les contrôles, `ecrire_place`, `lire_place`, puis commit.
- `ecrire_place` ne sait pas ajouter un treizième script : il faut le créer une fois dans Studio. Il reconnaît chaque script à sa première ligne, à ne pas changer.
- Pour une modification faite dans Studio, recopier le script dans ce dossier, sinon la prochaine écriture l'effacera.
