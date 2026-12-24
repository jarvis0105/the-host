-- Réglages de Trash Bandits. À mettre dans ReplicatedStorage (ModuleScript nommé Config) : le serveur et les deux HUD le lisent.
local CONFIG = {
	Version = "57 (24/12/2026)", -- écrite dans Paramètres : dit quel fichier est ouvert
	Admins = { "antoninbretaud", "Ryaan4980" }, -- noms d'utilisateur Roblox (celui après le @, pas le nom affiché) : eux seuls ont le panneau admin
	-- cerf : { début, fin } de la montée en puissance du bot (0 à 1) ; vitesse : en plus ; quota : objets en plus ; gains : pièces des ratons.
	-- cerf : où commence et finit le crescendo du bot ; vitesse : ajoutée à sa poursuite (à 1, il court exactement comme un raton).
	Difficultes = {
		facile = { ordre = 1, nom = "Facile", duree = 420, cerf = { 0, 0.5 }, vitesse = -0.08, quota = -2, gains = 0.7 },
		normal = { ordre = 2, nom = "Normal", duree = 360, cerf = { 0, 1 }, vitesse = 0, quota = 0, gains = 1 },
		cauchemar = { ordre = 3, nom = "Cauchemar", duree = 330, cerf = { 0.5, 1 }, vitesse = 0.02, quota = 1, gains = 1.5 },
	},
	-- Contrats : une règle change, tirée au sort au départ. Jamais quand un des joueurs fait sa première partie. Tous les champs sont facultatifs :
	-- duree et quota s'ajoutent, gains multiplie les pièces des ratons, ouie la portée des bruits ; prix : la valeur d'un objet désigné ;
	-- coupures : secondes entre deux pannes ; mortel : un piège met à terre comme la hache ; choix : objets en plus du quota (6 d'habitude) ; sommeil : ce que vaut un bruit pour le réveiller.
	ChanceContrat = 0.7,
	Contrats = {
		commande = { nom = "Commande spéciale", effet = "%s : payé triple", prix = 3 },
		express = { nom = "Livraison express", effet = "Une minute de moins, ratons payés x1,5", duree = -60, gains = 1.5 },
		panne = { nom = "Quartier en panne", effet = "Le courant saute souvent, ratons payés x1,25", coupures = { 26, 40 }, gains = 1.25 },
		oreilles = { nom = "Oreilles fines", effet = "On entend les ratons de plus loin, ratons payés x1,3", ouie = 1.35, gains = 1.3 },
		perces = { nom = "Pièges mortels", effet = "Un piège à loup met à terre, ratons payés x1,25", mortel = true, gains = 1.25 },
		videe = { nom = "Maison vidée", effet = "Un objet de moins à livrer, mais bien moins de choix", quota = -1, choix = 2 },
		lourd = { nom = "Sommeil lourd", effet = "Il faut deux fois plus de bruit pour le réveiller, ratons payés x0,8", sommeil = 0.5, gains = 0.8 },
	},
	-- traces : secondes pendant lesquelles le chasseur peut les suivre. chasseur : qui habite là (Chasseurs, plus bas) ; sinon, le cerf.
	Lieux = {
		manoir = { ordre = 1, nom = "Le manoir", traces = 14, neige = 26, detail = "Un manoir de chasse. S\'il neige, tes traces durent. Gros lot : un piano ou un ours." }, -- neige : durée des traces quand il neige
		chateau = { ordre = 2, nom = "Le château hanté", court = "Le château", traces = 14, chasseur = "bouffon", detail = "Des armures vides veillent. Le Bouffon, lui, n'est pas vide. Gros lot : le trône du roi." },
		backrooms = { ordre = 3, nom = "Les Backrooms", court = "Backrooms", traces = 14, chasseur = "creature", detail = "Quand les néons sautent, la Créature est là. Gros lot : un distributeur." },
	},
	-- La météo d'un lieu : { nom, chance }, tirée au départ ; sinon, ciel clair. Elle se voit et s'entend, elle ne change aucune règle, sauf la neige : les traces y durent plus longtemps.
	Meteos = {
		manoir = { { "pluie", 0.35 }, { "neige", 0.3 }, { "brume", 0.2 } },
		chateau = { { "pluie", 0.6 }, { "brume", 0.25 } }, backrooms = {},
	},
	-- La lumière de chaque lieu, en partie : pénombre, contraste et saturation en plus, teinte. `brume` remplace le voile du dehors : début, fin (en studs) et couleur ; au-delà, on ne voit plus rien.
	Ambiances = {
		manoir = { ambiante = Color3.fromRGB(50, 50, 66), contraste = 0.14, saturation = -0.04, teinte = Color3.fromRGB(255, 244, 230) },
		chateau = { ambiante = Color3.fromRGB(40, 48, 88), contraste = 0.17, saturation = -0.02, teinte = Color3.fromRGB(240, 242, 255) },
		backrooms = { ambiante = Color3.fromRGB(84, 77, 50), contraste = 0.14, saturation = -0.14, teinte = Color3.fromRGB(255, 250, 230), brume = { 14, 88, Color3.fromRGB(56, 47, 24) } },
	},
	-- Les habitants de la décharge (corps posés par Hub.luau, attribut Pnj) : on leur parle avec E. `ton` : la hauteur de leur couinement. {nom} : celui du joueur.
	Pnj = {
		marchand = { nom = "Marcel", ton = 0.85, "Tout est tombé d'un camion, {nom}. Le mien.", "Satisfait ou satisfait. Je rembourse pas.", "Un chapeau, ça protège de rien. Mais on meurt élégant.", "Tu me ramènes le trône du château, je te fais un prix." },
		bricoleur = { nom = "Boulon", ton = 1.2, "Le moteur ? Il marche. C'est la voiture qui manque.", "Essaie devant le miroir. Lui, il ment pas.", "J'ai réparé la lampe. Enfin, elle clignote moins.", "Si ça fait « clic », recule." },
		videuse = { nom = "Mirza", ton = 1.05, "T'es sur la liste ? Moi non plus.", "Marche doucement, {nom}. Celui qui court, on l'entend. Celui qu'on entend, on le retrouve pas.", "Pas de sac plein à l'intérieur. Ça brille, il voit à travers les murs." },
		cuisinier = { nom = "Gaston", ton = 0.95, "Le plat du jour, c'est hier.", "C'est du poulet. Je crois. Ça a eu des plumes.", "Mange, {nom}. On court mieux le ventre plein que le sac plein." },
		ancien = { nom = "Le Vieux", ton = 0.62, "J'étais cinq, dans mon équipe. J'ai toujours la clé du fourgon.", "Quand la maison se tait, compte jusqu'à trois. Puis cours.", "Il ne chasse pas pour manger. Il chasse pour que ça se taise.", "Les Backrooms ? J'y ai laissé une chaussure. Elle marche encore." },
		dj = { nom = "DJ Poubelle", ton = 1.35, "Quoi ? PARLE PLUS FORT !", "Celui-là, je l'ai samplé dans un broyeur.", "Danse, {nom} ! Même lui, ça l'énerve. Et ça paie !" },
		danseur = { nom = "Bébert", ton = 0.78, "Je m'arrête quand la musique s'arrête.", "J'ai plus de genoux depuis mardi." },
		-- Le cerf du portail : dans l'ordre, puis il se rendort. `son` : { nom dans SONS (Maison), volume, vitesse }.
		cerf = { nom = "Il dort", action = "Toucher", { "…", "renifle", 0.8, 0.6 }, { "Hmmf.", "grogne", 1, 0.7 }, { "…{nom}.", "grogne", 1.4, 0.5 }, { "NE. ME. RÉVEILLE. PAS.", "rugit", 2.2, 0.6, reveil = true } },
		-- Le pickup du hall : klaxon, démarreur, puis la radio, toute seule.
		pickup = { nom = "Vieux pickup", action = "Klaxonner", { "TUUUT", 9114402481, 0.9, 0.8 }, { "…rrr… rrr… clonk.", 9125345489, 1, 0.75 }, { "« …kkrr… si vous m'entendez… il est déjà dans la… kkrr… »", 9118027586, 0.9, 0.8 }, { "Batterie à plat. La radio, elle, continue.", 9118027586, 0.5, 0.6 } },
	},
	Break = { attente = 3, coups = 5, repos = 60 }, -- la voiture du cerf, dans la rue : son alarme part après `attente` secondes et l'attire ; puis `repos` secondes
	-- Ce qu'on entend près des choses : { son, volume, portée, vitesse }. `courant` : se tait quand le courant est coupé. `une` : un meuble (ou une lampe) sur `une`.
	-- `glas` : ce qui sonne quand il reste une minute ; sans lui, le courant du lieu faiblit.
	Voix = {
		manoir = {
			meubles = {
				Horloge = { 2111554497, 0.5, 34 },
				Cheminee = { 9112780438, 0.5, 34 }, GrandeCheminee = { 9112780438, 0.7, 48, 0.92 }, PoeleBois = { 9112780438, 0.35, 24, 1.1 },
				Baignoire = { 9126190860, 0.4, 24 }, ChauffeEau = { 9126190860, 0.35, 28, 0.85 }, PosteOrdi = { 9112889082, 0.12, 18, 1.2, courant = true },
			},
			glas = { 9113804436, 1.1, 220, 0.9 },
		},
		chateau = {
			meubles = {
				Cheminee = { 9112780438, 0.5, 34 }, PoeleBois = { 9112780438, 0.35, 24 }, Applique = { 9112780438, 0.22, 18, 1.25, une = 4 },
				GrandeCheminee = { 9113203961, 0.12, 46, 0.6 }, -- le vent dans les tuyaux de l'orgue
				Baignoire = { 9126190860, 0.45, 28, 0.85 }, ChauffeEau = { 9126190860, 0.45, 34, 0.75 },
			},
			glas = { 9113804573, 1.1, 220, 0.75 },
		},
		backrooms = {
			meubles = {
				GrandeCheminee = { 9112889325, 0.35, 44, 0.7, courant = true }, Frigo = { 9112889082, 0.2, 26, courant = true }, PosteOrdi = { 9112889082, 0.14, 18, 1.2, courant = true },
				ChauffeEau = { 9126190860, 0.4, 30, 0.8 }, Lavabo = { 9126190860, 0.35, 24 },
			},
			lampes = { 9112823813, 0.2, 30, une = 5, courant = true }, -- le bourdonnement des néons, partout et nulle part
		},
	},
	-- L'éclairage retenu, sur quatre comparés en image : des ombres froides et des îlots de lumière chaude. Une lampe sur `une` se meurt et ne garde que `reste` de sa force ; les autres brillent plus et plus loin.
	Lampes = {
		manoir = { une = 4, reste = 0.25, force = 1.45, portee = 1.1 },
		chateau = { une = 4, reste = 0.25, force = 1.45, portee = 1.1 }, backrooms = { une = 2, reste = 0.15, force = 1.25, portee = 1 },
	},
	GrainImage = 0.82, -- transparence du grain de l'image en partie : 1 l'enlève
	DureeAlarme = 90, -- temps restant (au plus) une fois l'alarme partie
	ResteAlarme = 2, -- elle part quand il ne manque plus que ce nombre d'objets
	-- Le titre du jeu : le chasseur dort, et c'est le bruit des ratons qui le réveille. Chaque bruit remplit une jauge de 0 à 100, plus fort de près ; le silence la vide.
	Sommeil = {
		parStud = 0.15, -- ce que vaut un bruit, par stud de portée (PorteeBruit) : courir remplit la jauge en huit secondes environ
		leurre = 34, livraison = 20, -- un objet lancé, le diadème pris, un cadenas forcé ; le moteur d'une camionnette
		calme = 2, baisse = 3, -- après deux secondes de silence, trois points de moins par seconde
		joueur = 25, cafe = 8, -- un vrai joueur ne dort jamais plus longtemps ; le café noir l'avance
		lever = 1.6, -- entre le cri et le premier pas : le temps de filer
		rendort = 40, siestes = 2, -- le bot, s'il n'entend ni ne voit plus rien pendant ce temps, retourne se coucher
	},
	DelaiProprio = 13, -- le propriétaire reste figé au début : les intrus ont le temps de se disperser
	VitesseHub = 16,
	VitesseIntrus = { discret = 8, marche = 14, sprint = 22 },
	VitesseProprio = 18, -- plus rapide qu'un intrus qui marche, moins qu'un intrus qui sprinte
	PorteeFrappe = 8,
	RechargeFrappe = 0.9,
	ElanFrappe = 0.34, -- il s'arme, on le voit venir, puis il frappe : les dégâts tombent quand le coup arrive. Plus long = plus facile à esquiver
	PorteeBruit = { sprint = 60, marche = 14, porte = 42, latte = 34, tiroir = 26, tinte = 16 }, -- distance à laquelle le propriétaire repère le bruit
	Colonnes = 3,
	Rangees = 4,
	TailleCase = 28,
	HauteurMur = 12,
	LargeurPorte = 7,
	HauteurPorte = 8,
	PortesPoussees = true, -- une porte fermée s'ouvre quand on marche vers elle ; false : il faut appuyer sur E à chacune
	PortesEnPlus = 3, -- ouvertures en plus du strict nécessaire : des boucles pour semer le propriétaire
	Gains = { Victoire = 40, Attrape = 25, Objet = 10, ProprioGagne = 50, Assomme = 15, Dernier = 30, Liberer = 15 }, -- Dernier : si le dernier raton libre gagne, en plus
	BonusAmi = 0.2, -- jouer avec au moins un ami Roblox dans la partie : 20 % de pièces en plus, pour les deux
	-- Se défendre. Le poing gagne une seconde, le marteau en gagne trois mais casse. Après chaque coup, un répit
	-- commun à tous les intrus : même à cinq, on ne peut pas bloquer le propriétaire indéfiniment.
	Poing = { portee = 6, recharge = 1.2, endurance = 15, duree = 0.9, repit = 4 },
	DelaiComplice = 12, -- seul contre le cerf : secondes en cage avant qu'un complice vienne ouvrir, une seule fois
	DureeCage = 45, -- temps pour libérer un raton en cage ; à la deuxième capture, il est éliminé
	Marteau = { portee = 8, recharge = 0.9, endurance = 0, duree = 3, repit = 8, coups = 2 },
	LancerFort = { duree = 1.9, repit = 5, vitesse = 106, rayon = 5.5 }, -- avec la balle de baseball
	Lancer = { duree = 1.4, repit = 5, vitesse = 78, rayon = 4.5 }, -- objet lancé : sonne un peu, et le bruit attire le chasseur là où il tombe
	Boule = { duree = 2, repit = 8, rayon = 12, recharge = 20 }, -- pouvoir du raton
	-- Butin et vies
	JoueursMin = 2, -- un cerf et un raton ; seul, on joue contre le bot (BotCerf)
	JoueursMax = 5, -- un cerf et quatre ratons
	Quotas = { 7, 8, 9, 10 }, -- objets à rapporter selon le nombre de ratons
	Places = 3, -- places dans le sac
	PlacesCostaud = 2, -- en plus pour le Costaud
	-- Le gros lot : un objet par partie, différent selon le lieu, trop lourd pour un sac. Vitesses en parts de la marche ; bruits en studs, un par `cadence` secondes.
	-- ecart : au-delà, le second lâche. sol : du centre du raton à ses pattes, moins un peu (l'objet flotte à peine).
	GrosLot = { compte = 2, maintien = 0.8, portee = 9, seul = 0.55, costaud = 0.72, deux = 0.95, ecart = 12, bruitSeul = 44, bruitDeux = 20, cadence = 1.3, sol = 2.5 },
	PoidsButin = 0.05, -- vitesse perdue par place occupée
	PoidsCostaud = 0.02, -- la même chose pour le Costaud
	PoidsMin = 0.015, -- ni le talent ni l'haltère ne descendent plus bas
	-- Talents des ratons : un point par rang gagné, repris quand on veut. Jamais contre des pièces : elles se vendent en Robux.
	-- `pas` : ce qu'apporte chaque niveau. Pattes et ressort en part de la valeur normale, dos en part du poids, griffes en studs.
	NiveauxTalent = 3,
	Talents = {
		{ id = "pattes", nom = "Pattes agiles", texte = "Vitesse", pas = 0.015, bilan = "+%s %%", echelle = 100, icone = "courir" },
		{ id = "ressort", nom = "Ressorts", texte = "Hauteur de saut", pas = 0.08, bilan = "+%s %%", echelle = 100, icone = "ressort" },
		{ id = "griffes", nom = "Griffes", texte = "Prise", pas = 0.7, bilan = "+%s cm", echelle = 28.6, icone = "patte" },
		{ id = "dos", nom = "Dos solide", texte = "Poids du butin", pas = -0.12, bilan = "%s %%", echelle = 100, icone = "sac" },
	},
	Saut = 7.2, -- hauteur d'un saut, en studs (celle de Roblox)
	-- S'agripper : en l'air face à un rebord, le raton se hisse. haut : au-dessus du sol, sans talent ; bras : au-dessus de ses pieds.
	Grimpe = { haut = 8, bas = 5.5, bras = 3.4, repit = 0.6 }, -- sous `bas`, un saut normal suffit : pas de second élan
	-- Les outils, un seul à la fois, offerts par le rang (articles « outil_… » du Catalogue).
	Haltere = 0.7, -- part du poids qui reste
	PlacesSacoche = 1,
	CoupMortel = true, -- un seul coup du chasseur (hache, charge) met à terre ; false : un cœur par coup, comme avant
	Hanter = 15, -- secondes entre deux bruits d'un raton éliminé
	Vies = 2, -- deux pièges à loup : blessé, puis à terre
	-- Le cerf joué par l'ordinateur : quand un raton est seul, et parfois quand personne ne demande à être le cerf (jamais à cinq).
	BotCerf = {
		chance = 0.3, -- part des parties à plusieurs, si personne ne veut le rôle
		attenteSeul = 5, -- secondes à attendre un autre joueur avant de lancer une partie seul
		-- Le même cerveau pour les trois gardiens. Les vitesses sont des parts de celles d'un raton au sac vide : dur, mais pas impossible.
		-- Son niveau : 1 si tous les ratons sont au premier rang, puis `parRang` de plus par rang de moyenne. Il monte donc plus vite qu'eux : à haut rang, mieux vaut venir à plusieurs.
		niveau = { max = 10, parRang = 1.5, gain = 0.04 }, -- gain : pièces en plus pour les ratons, par niveau au-dessus du premier
		-- Ci-dessous, deux valeurs : { au niveau 1, au niveau 10 }.
		ronde = { 0.64, 0.78 }, -- de la marche : on peut l'observer et se faufiler
		enquete = 0.85, -- de la marche : il va voir un bruit, il fouille, il vient chercher un raton à terre
		poursuite = { 0.74, 0.9 }, -- du sprint : il ne court pas, il vient. Un sac plein ou un souffle à bout suffisent à se faire prendre
		lancee = 6, -- secondes de poursuite avant d'être à pleine allure
		masse = { 9, 20 }, -- studs/s gagnés, puis perdus, par seconde : il s'ébranle et s'arrête sans à-coup
		pivot = 3.4, -- radians par seconde, au plus : tout son corps tourne d'un bloc
		dehors = 0.2, -- part de ses rondes dans le jardin ou dans la rue
		-- Il s'affine pendant la partie : selon le butin livré ou le temps passé (le plus avancé des deux). Jamais sa vitesse.
		-- { niveau 1 au début, niveau 1 à la fin, niveau 10 au début, niveau 10 à la fin }
		crescendo = {
			cone = { 66, 76, 92, 104 }, -- degrés, devant lui ; rien dans le dos, rien à travers les murs
			vue = { 44, 52, 64, 74 }, -- distance à laquelle il voit un raton qui marche ; discret : PorteeDiscret
			memoire = { 5, 7, 11, 15 }, -- secondes à chercher après avoir perdu quelqu'un de vue
			repere = { 1.2, 1, 0.6, 0.45 }, -- il vient de voir quelqu'un : sa tête pivote d'abord, le corps ne bouge pas encore
			reaction = { 0.6, 0.45, 0.25, 0.12 }, -- temps avant d'aller vers un bruit
			repit = { 2.2, 1.8, 1.2, 0.95 }, -- pause après un coup réussi
			fouille = { 0.08, 0.2, 0.4, 0.62 }, -- chance d'ouvrir une cachette près de l'endroit où il a perdu quelqu'un
			ruse = { 0, 0, 0.1, 0.35 }, -- chance d'approcher un bruit en Embuscade (jamais au début)
			charge = { 0.015, 0.03, 0.055, 0.11 }, -- chance de charger, dix fois par seconde, quand la voie est libre
		},
		patience = 2.5, -- secondes sans nouveau bruit avant de lâcher une piste pour un bruit plus lointain
		-- Ce que chaque gardien y change. charge : { durée, part du sprint d'un raton } ; virage : sa vitesse quand il tourne ;
		-- couloir : il ne charge que si la voie est libre sur cette longueur ; neons : distance où les lampes sautent à son passage.
		gardiens = {
			cerf = { charge = { 1.2, 1 } },
			bouffon = { charge = { 2.6, 1.02 }, virage = 0.85 },
			creature = { charge = { 2, 1 }, couloir = 36, neons = 24 },
		},
	},
	-- Le culot paie. Narguer : une emote en pleine vue du chasseur ; il accourt, les copains en profitent. Esquive : sa hache passe à moins de `portee` studs sans toucher.
	Culot = { portee = 45, pieces = 10, repit = 20, max = 5 },
	Esquive = { portee = 11, pieces = 4, souffle = 25, repit = 3, max = 8 },
	Invulnerable = 2.5, -- après un coup
	DureeATerre = 14, -- le cerf doit capturer avant, sinon le raton se relève
	PorteeDiscret = 14, -- un raton discret n'est senti par le cerf qu'en dessous de cette distance
	-- Capacités du cerf : touche du clavier et bouton de manette, lus par les commandes et par le HUD.
	CapacitesCerf = {
		{ id = "flair", touche = Enum.KeyCode.One, bouton = Enum.KeyCode.ButtonY, nom = "Flair", recharge = 22, effet = "Montre les traces fraîches" },
		{ id = "charge", touche = Enum.KeyCode.Two, bouton = Enum.KeyCode.ButtonL2, nom = "Charge", recharge = 14, effet = "Fonce. Attention aux murs" },
		{ id = "piege", touche = Enum.KeyCode.Three, bouton = Enum.KeyCode.ButtonR1, nom = "Piège", recharge = 16, effet = "Immobilise un raton" },
		{ id = "cadenas", touche = Enum.KeyCode.Four, bouton = Enum.KeyCode.ButtonL1, nom = "Cadenas", recharge = 28, effet = "Enchaîne le butin proche" },
		{ id = "embuscade", touche = Enum.KeyCode.Five, bouton = Enum.KeyCode.ButtonB, nom = "Embuscade", recharge = 32, effet = "Silence total : il ne t'entend pas venir" },
	},
	-- Les chasseurs : même force, même vitesse, mêmes touches. Deux capacités changent de forme ; `court` tient sous le bouton.
	-- charge : { durée, vitesse, secondes sonné par un mur, en ligne droite ? } ; jouée par l'ordinateur, elle est dans BotCerf.gardiens. sons : ce qu'on entend quand il rôde, et son cri { son, vitesse }.
	Chasseurs = {
		cerf = { nom = "Le cerf", un = "un cerf affamé", accueil = "Des bandits fouillent ta maison. Écoute, traque, capture.", victoire = "Le cerf a défendu sa maison !", charge = { 1.2, 46, 1.5 }, sons = { "grogne", "renifle" }, cri = { "rugit", 0.8 }, capacites = {} },
		bouffon = { -- on l'entend toujours arriver : le danger, c'est quand ses grelots se taisent
			nom = "Le Bouffon", un = "un bouffon qui joue encore", accueil = "Le roi est mort, le spectacle continue. Trouve ton public.", victoire = "Le Bouffon a eu le dernier mot !",
			charge = { 1.7, 44, 1.5, true }, sons = { "grelot", "grince" }, cri = { "grelot", 0.6 },
			capacites = { [2] = { nom = "Révérence", court = "Salut", effet = "Tout droit, à grand bruit" }, [5] = { nom = "Pantin", court = "Pantin", effet = "Figé et muet, puis tu frappes. 5 pour en sortir", duree = 10 } },
		},
		creature = {
			nom = "La Créature", un = "quelque chose de trop grand", accueil = "Ils sont entrés. Ils ne savent pas encore qu'on ne sort pas.", victoire = "La Créature garde tout le monde.",
			charge = { 0.7, 64, 1.5, true }, sons = { "frisson", "os" }, cri = { "rugit", 0.5 },
			capacites = { [2] = { nom = "Glissement", court = "Glisse", effet = "File droit sur un raton en vue" }, [5] = { nom = "Grésillement", court = "Néons", effet = "Les néons sautent, on ne te situe plus", duree = 5 } },
		},
	},
	-- Les bruits qui font peur (banque de Roblox, liste dans CREDITS.md), choisis à la mesure : graves, rugosité, montée. { son, volume, vitesse, début en secondes }
	Frayeurs = {
		fond = { 9114353374, 0.55 }, -- un grondement presque inaudible : on ne le remarque que quand il s'arrête
		loin = { { 9116638811, 0.5, 0.72 }, { 9116637317, 2.2, 0.8 }, { 9114039516, 2, 0.7 }, { 9114039101, 1.6, 0.62 }, { 9113988064, 1.5, 0.5 } }, -- rien à voir avec lui : ni ses pas, ni une latte
		tous = { 24, 55 }, -- secondes entre deux bruits au loin
		vu = { 9041752524, 0.75 }, -- il vient de te voir
		souffle = { cerf = { 9113985466, 0.6, 0.85 }, bouffon = { 9113985451, 0.7, 0.8 }, creature = { 9113983944, 3.2, 0.7 } }, -- sa respiration, collée à lui
		portee = 40, -- au-delà, on ne l'entend plus respirer
		morsure = { 9125474518, 1.7, 0.62, 0.4 }, -- le second choc, quand il mord
		attente = { 9114039642, 1.5, 1, 1.5 }, -- le souffle qu'on aspire, dans le noir, avant le cri
		cri = {
			cerf = { { 9113985604, 2.2, 0.86 }, { 9125474518, 1.6, 0.8, 0.4 }, { 9041752524, 1.1 } },
			bouffon = { { 9125474518, 2, 1.18, 0.4 }, { 9043345732, 1.8 }, { 9041752524, 1.1 } },
			creature = { { 9125474518, 2.1, 1.08, 0.4 }, { 9113980319, 2.3, 0.8, 0.2 }, { 9041752524, 1.1 } },
		},
	},
	PiegesMax = 3,
	PiegeDuree = 2.5,
	CadenasForce = 4, -- secondes pour forcer un cadenas
	CadenasDuree = 60,
	EmbuscadeDuree = 7,
	-- Classes des ratons : un avantage permanent et une capacité (touche G).
	Classes = {
		Carry = { id = "Carry", ordre = 1, titre = "LE COSTAUD", nom = "Coup de rein", recharge = 24, effet = "5 places, pas 3. G : 6 s sans poids" },
		Sneak = { id = "Sneak", ordre = 2, titre = "L'OMBRE", nom = "Disparaître", recharge = 28, effet = "On t'entend de bien moins loin. G : invisible 5 s" },
		Brain = { id = "Brain", ordre = 3, titre = "LE CERVEAU", nom = "Repérage", recharge = 20, effet = "Voit les prix de loin. G : le butin à travers les murs" },
		Chaos = { id = "Chaos", ordre = 4, titre = "LE CHAOS", nom = "Mégaphone", recharge = 22, effet = "Fouille en silence. G : trois faux bruits" },
	},
	CompteARebours = 10, -- dans le cercle de lumière
	PiecesTiroir = 15,
	DureeCapture = 3.8, -- jumpscare, avant le retour à la place
	DureeDepart = 1.6, -- fondu au noir, avant d'arriver dans la maison
	DureeFete = 8, -- petit film de fin : les gagnants dansent, les perdants regardent depuis une cage
	PorteeLueur = 70, -- le cerf voit briller, à travers les murs, un raton au sac plein ou à terre ; jamais un raton discret ou caché. 0 = jamais
	PorteeDanger = 30, -- distance à laquelle le bord de l'écran des intrus commence à rougir
	RechargeCourant = 45,
	DureeCoupure = 7,
	CadeauQuotidien = { base = 40, parJour = 20, joursMax = 7 },
	-- Trois quêtes par jour, les mêmes pour tout le monde. `raisons` : ce que le serveur compte (Economie.quete) ; il paie tout seul quand c'est fini.
	Quetes = {
		{ id = "objets", texte = "Charge 4 objets dans la camionnette", raisons = { "objet" }, but = 4, pieces = 60, icone = "sac" },
		{ id = "copains", texte = "Relève ou libère 2 copains", raisons = { "relever", "liberation" }, but = 2, pieces = 60, icone = "raton" },
		{ id = "parties", texte = "Joue 3 parties", raisons = { "manche" }, but = 3, pieces = 50, icone = "jouer" },
		{ id = "tiroirs", texte = "Fouille 4 tiroirs", raisons = { "tiroir" }, but = 4, pieces = 40, icone = "piece" },
		{ id = "gros", texte = "Livre un gros lot", raisons = { "gros" }, but = 1, pieces = 70, icone = "force" },
		{ id = "argent", texte = "Vole pour 250 $ de butin", raisons = { "butin" }, but = 250, pieces = 70, icone = "liasse" },
		{ id = "coups", texte = "Touche le cerf 3 fois", raisons = { "coup", "lancer" }, but = 3, pieces = 60, icone = "casserole" },
		{ id = "gagner", texte = "Gagne une partie", raisons = { "victoire" }, but = 1, pieces = 50, icone = "couronne" },
		{ id = "cerf", texte = "Dans la peau du cerf, attrape 2 ratons", raisons = { "attrape" }, but = 2, pieces = 80, icone = "cerf" },
	},
	-- L'aide des premières parties : chaque phrase sort une seule fois par compte, quand la situation arrive (P.conseiller, dans Partie).
	-- Entre accolades, une touche : le HUD écrit celle du clavier, de la manette ou du téléphone.
	Aides = {
		sommeil = "Sous le temps : son sommeil. Arrête de courir, la jauge redescend. Pleine, il se lève.",
		butin = "Le butin brille en or sous ta lampe ({lampe}). Pour le voler, {tenir}.",
		gros = "Trop gros pour ton sac ! Seul, on avance au pas et tout craque. À deux, ça roule.",
		sac = "Plus ton sac est lourd, plus tu es lent. Livre en plusieurs voyages.",
		proche = "Il entend ta course de loin. En discret ({discret}), tu ne fais aucun bruit, sauf sac plein.",
		poursuite = "Coupe sa vue : tourne, passe une porte, cache-toi dans une armoire.",
		touche = "Un piège te blesse et fait tomber du butin. Une livraison soigne une blessure.",
		narguer = "Un copain est chargé ? Danse sous le nez du chasseur : il te suit, et ça paie.",
		souffle = "À bout de souffle ! Marche un instant, il revient vite.",
		copain = "Un copain est à terre. Va près de lui et {tenir} pour le relever.",
		lancer = "Lance-le ({frapper}). Sur le chasseur, ça l'étourdit ; ailleurs, le bruit l'attire.",
		cadran = "Un point rouge sur ton cadran, à gauche : un bruit vient de là.",
		cachette = "Ils se cachent dans les armoires, sous les lits, dans les baignoires. Fouille.",
	},
	-- Le mode d'emploi, ouvert à la première visite, puis dans Paramètres. { titre, image, trois phrases avec leur dessin }
	Tuto = {
		{ "Tu es un raton voleur", "raton1", { "h_butin", "Entrez dans la maison et volez assez d'objets avant la fin du temps." }, { "oeil", "Le chasseur dort. Chaque bruit remplit sa jauge : pleine, il se réveille." }, { "h_fleche", "En partie, une phrase à l'écran te dit toujours quoi faire." } },
		{ "1. Trouve le butin", "raton3", { "lampe", "Allume ta lampe ({lampe}) : ce qui se vole brille en or." }, { "poing", "Approche-toi, puis {tenir} pour le prendre." }, { "h_poubelle", "Sac plein, tu es lent et le chasseur te voit briller. Va livrer." } },
		{ "2. Livre-le", "vehicule", { "h_camion", "Les camionnettes attendent derrière la maison. Le plan les montre." }, { "h_patte", "Va jusqu'à elles avec ton butin : il se charge tout seul." }, { "h_coeur", "Chaque livraison soigne une blessure." } },
		{ "3. Échappe au chasseur", "chasseur", { "courir", "Courir ({courir}) s'entend de loin." }, { "discret", "Marcher discrètement ({discret}) ne fait aucun bruit, sauf sac plein : il tinte." }, { "ombre", "Il te poursuit ? Coupe sa vue, puis cache-toi : armoire, lit, baignoire." } },
		{ "4. Reste en vie", "raton2", { "h_coeur", "Un cœur par raton : il rougit quand l'un de vous est à terre. Un seul coup du chasseur suffit, ou deux pièges." }, { "h_terre", "Un copain à terre ? Va près de lui et {tenir} pour le relever." }, { "h_pris", "Capturé, tu vas en cage à la cave. Un copain peut t'ouvrir." } },
	},
	Touches = { -- { clavier, manette, téléphone }
		lampe = { "F", "croix, haut", "bouton lampe" }, discret = { "Ctrl", "B", "bouton des pas" }, frapper = { "clic", "R2", "bouton du poing" }, courir = { "Maj", "stick gauche enfoncé", "bouton courir" }, tenir = { "maintiens E", "maintiens X", "garde le doigt dessus" },
	},
	-- La carrière. Rangs : la réputation, c'est le butin volé en tout, plus ce que rapporte chaque action (Reputation) ; `pieces` est versé en y arrivant.
	Reputation = { victoire = 50, attrape = 40, relever = 25, liberation = 25 },
	Rangs = {
		{ points = 0, nom = "Fouille-poubelles", pieces = 0 },
		{ points = 300, nom = "Chapardeur", pieces = 100 },
		{ points = 1000, nom = "Monte-en-l'air", pieces = 200 },
		{ points = 2500, nom = "Cambrioleur", pieces = 300 },
		{ points = 5000, nom = "Perceur de coffres", pieces = 500 },
		{ points = 10000, nom = "Cerveau du casse", pieces = 800 },
		{ points = 20000, nom = "Légende des poubelles", pieces = 1500 },
	},
	-- Succès : trois paliers chacun, payés tout seuls. `raisons` : ce que le serveur compte, comme pour les quêtes.
	PiecesSucces = { 50, 150, 400 },
	Succes = {
		{ nom = "Déménageur", texte = "Livre %d objets", raisons = { "objet" }, paliers = { 10, 50, 200 }, icone = "sac" },
		{ nom = "Bande gagnante", texte = "Gagne %d parties", raisons = { "victoire" }, paliers = { 3, 15, 50 }, icone = "couronne" },
		{ nom = "Ange gardien", texte = "Relève ou libère %d copains", raisons = { "relever", "liberation" }, paliers = { 5, 20, 75 }, icone = "raton" },
		{ nom = "Batterie de cuisine", texte = "Touche le chasseur %d fois", raisons = { "coup", "lancer" }, paliers = { 5, 30, 100 }, icone = "casserole" },
		{ nom = "Curieux", texte = "Fouille %d tiroirs", raisons = { "tiroir" }, paliers = { 20, 100, 300 }, icone = "piece" },
		{ nom = "Gardien", texte = "Chasseur : attrape %d ratons", raisons = { "attrape" }, paliers = { 5, 25, 80 }, icone = "cerf" },
		{ nom = "Tour du quartier", texte = "Lieux où tu as gagné : %d", raisons = { "lieu" }, paliers = { 1, 2, 3 }, icone = "ticket" },
		{ nom = "Même pas peur", texte = "Gagne %d parties en Cauchemar", raisons = { "cauchemar" }, paliers = { 2, 8, 25 }, icone = "boule" },
	},
	-- Le surnom de fin de partie : un par joueur, au meilleur de chaque ligne, dans l'ordre. `mot` : l'unité, écrite avec le compte.
	Surnoms = {
		{ nom = "Ange gardien", raisons = { "relever", "liberation" }, min = 1, mot = "sauvetage" },
		{ nom = "Gros bras", raisons = { "gros" }, min = 1, mot = "gros lot" },
		{ nom = "Roi du butin", raisons = { "butin" }, min = 60, mot = "$" },
		{ nom = "Gardien féroce", raisons = { "attrape" }, min = 1, mot = "capture" },
		{ nom = "Main lourde", raisons = { "coup", "lancer" }, min = 2, mot = "coup" },
		{ nom = "Aimant à hache", raisons = { "recu" }, min = 2, mot = "coup" },
		{ nom = "Vide-tiroirs", raisons = { "tiroir" }, min = 2, mot = "tiroir" },
		{ nom = "Petites mains", raisons = { "butin" }, min = 1, mot = "$" },
	},
	SurnomDefaut = "Touriste",
	Decharge = Vector3.new(0, 0, -97), -- où l'on livre le butin : la camionnette, au fond du jardin
	-- La route du convoi : plate jusqu'à z = plat, puis elle monte à `haut` jusqu'à z = crete. absence : secondes avant qu'un véhicule parti soit revenu.
	Route = { axe = -150, plat = -165, crete = -225, haut = 9, absence = 15, film = 11.7 },
	-- Le hub : son centre (le feu de camp), puis chaque lieu par rapport à lui. Le décor et la minimap lisent les mêmes chiffres.
	Hub = Vector3.new(0, 0, 135), -- côté rue : la façade se voit dès l'arrivée
	LieuxHub = {
		portail = Vector3.new(0, 0, -23), boutique = Vector3.new(-30, 0, -13), atelier = Vector3.new(31, 0, -12), club = Vector3.new(-42, 0, 17),
		classement = Vector3.new(43, 0, 13), quetes = Vector3.new(27, 0, 27), cadeau = Vector3.new(-20, 0, 23),
	},
	-- Game Passes (Creator Hub > Monétisation > Passes) ; id 0 = pas encore créé, donc invendable.
	Passes = {
		vip = { id = 0, nom = "Passe VIP", effet = "Pièces gagnées x2, pour toujours" },
		fourrures = { id = 0, nom = "Garde-robe", effet = "Raton galaxie et Poussière d'étoiles" },
		collection = { id = 0, nom = "Pack Collectionneur", effet = "Titre Maître du butin, titre Cauchemar des bois et Couvercle de poubelle" },
	},
	-- Developer Products (Creator Hub > Monétisation > Produits) ; id 0 = pas encore créé.
	Packs = {
		{ id = 0, pieces = 500, nom = "Petit sac de pièces" },
		{ id = 0, pieces = 1500, nom = "Coffre de pièces" },
		{ id = 0, pieces = 5000, nom = "Montagne de pièces" },
		-- Rôle et pouvoirs : ajoutés à la réserve du joueur (les mêmes s'achètent aussi en pièces, pour rester juste).
		{ id = 0, stock = { ticket = 1 }, nom = "Être le chasseur", effet = "Tu es le chasseur à la prochaine partie" },
		{ id = 0, stock = { boule = 2, fromage = 2 }, nom = "Panier du voleur", effet = "2 boules puantes et 2 fromages" },
	},
}
-- Les chasseurs sculptés (modeles/monstres), envoyés sur Roblox par l'action GitHub « Envoyer les modèles 3D » : elle affiche les lignes à recopier ici.
-- À 0, le corps en cubes reste. Les « cerf_… » sont les skins de la boutique.
CONFIG.Meubles3D = 122959368490622 -- le lot de meubles et de murs du manoir (modeles/meubles/meubles.glb), envoyé par la même action (« meubles »). À 0, ou s'il ne charge pas, les meubles en cubes restent.
CONFIG.Props3D = 89946810143186 -- les objets du hub, du château et des Backrooms (modeles/props/props.glb), envoyés de la même façon (« props »). À 0, les cubes restent.
CONFIG.Decor3D = 79854001628224 -- la suite, faite par nos scripts (modeles/decor/decor.glb, « decor ») : cuisine, tables, château, bureaux, camionnettes. À 0, les cubes restent.
CONFIG.Modeles3D = {
	cerf = 98560928311067, bouffon = 103474926589342, chevalier = 113176842592691, creature = 70516346350369,
	cerf_cendre = 128967786312727, cerf_vert = 111567437630031, cerf_blanc = 122049648821495, cerf_noel = 107208749539072, cerf_hante = 120838639469539, cerf_demon = 118302413225943,
	bouffon_nuit = 130156448580208, bouffon_or = 108713617445207, armes = 90097682113036,
}
-- Les tableaux peints (modeles/tableaux), envoyés par la même action (« tableaux ») : recopier leurs numéros ici. À 0, l'ancien tableau en 3D reste.
CONFIG.Tableaux = { cerf = 134781772898859, cerf_hante = 109745956650876, chevalier = 118538082336469, creature = 98874322198215, couloir = 136642138676755, fenetre = 105875859353941, foret = 120418419516928, lac = 87948722235054 }
-- Les illustrations des écrans de fin (modeles/ecrans), envoyées par la même action (« ecrans »). À 0, la scène en cubes reste.
CONFIG.Affiches = {
	victoire = 84112340296212,
	defaite_cerf = 134625851468037,
	defaite_bouffon = 90476384519764,
	defaite_creature = 131780885737018,
	capture_cerf = 103028621984677,
	capture_bouffon = 131521579057790,
	capture_creature = 123380025213530,
	elimine_cerf = 81237424566546,
	elimine_bouffon = 88546311458715,
	elimine_creature = 138046417682994,
}
-- Quelle peinture remplace quel sujet de la maison.
CONFIG.Toiles = { chasseur = "cerf", raton5 = "chevalier", raton3 = "creature", raton1 = "couloir", raton2 = "fenetre", foret = "foret", manoir = "couloir", nature = "fenetre", barque = "lac", maitre = "cerf_hante" }
-- La météo d'une partie : `tirage` entre 0 et 1.
function CONFIG.meteo(lieu, tirage)
	for _, m in CONFIG.Meteos[lieu or ""] or {} do
		if tirage < m[2] then
			return m[1]
		end
		tirage -= m[2]
	end
	return "clair"
end
-- Qui chasse dans ce lieu, et sa capacité n : celle du cerf, avec ce que ce chasseur en change.
function CONFIG.chasseur(lieu)
	local id = CONFIG.Lieux[lieu or ""] and CONFIG.Lieux[lieu].chasseur or "cerf"
	return CONFIG.Chasseurs[id], id
end
function CONFIG.capacite(lieu, n)
	local base = CONFIG.CapacitesCerf[n]
	return base and setmetatable(table.clone(CONFIG.chasseur(lieu).capacites[n] or {}), { __index = base })
end
-- Le niveau du chasseur joué par l'ordinateur, d'après les rangs des ratons (une liste de nombres, de 1 à 7).
function CONFIG.niveauBot(rangs)
	local total, n = 0, CONFIG.BotCerf.niveau
	for _, r in rangs do
		total += r
	end
	return math.clamp(math.round(1 + (total / math.max(#rangs, 1) - 1) * n.parRang), 1, n.max)
end
return CONFIG
