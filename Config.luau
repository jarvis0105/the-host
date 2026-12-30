-- Réglages de Trash Bandits. À mettre dans ReplicatedStorage (ModuleScript nommé Config) : le serveur et les deux HUD le lisent.
local CONFIG = {
	Version = "140.1", -- écrite dans Paramètres : dit quel fichier est ouvert
	Admins = { "antoninbretaud", "Ryaan4980" }, -- noms d'utilisateur Roblox (celui après le @, pas le nom affiché) : eux seuls ont le panneau admin
	-- La partie : tenir jusqu'à 0:00 et emporter le plus de valeur possible. Secondes à tenir, selon le nombre de joueurs (chasseur compris). Le dernier tiers, l'alarme sonne et il sent où l'on est.
	Durees = { 120, 150, 180, 210, 240 },
	-- À un ou deux ratons, l'ordinateur complète la bande jusqu'à `bande`. Ces copains prennent le petit butin (`modeste` : combien le prix les retient), au plus `places` à la fois, et soufflent `pause` secondes environ entre deux vols.
	-- vue : d'où ils voient le chasseur ; sent : d'où ils le devinent ; fige : une fois sur combien leurs pattes ne répondent plus en le voyant. bande = 0 : plus de copains.
	Complices = { bande = 3, places = 2, pause = 2.6, modeste = 1.2, vue = 40, sent = 12, fige = 0.3, noms = { "Gus", "Nono", "Zouzou", "Biscotte", "Fripouille", "Moustache" } },
	Objets = { 9, 11, 13, 14 }, -- objets à prendre dans la maison, selon le nombre de voleurs. Ils ne reviennent pas
	-- valeur : en pièces ; part : combien sur l'ensemble. Du plus banal au plus rare.
	Trouvailles = {
		cassette = { nom = "Cassette", valeur = 14, part = 0.24 },
		billets = { nom = "Billets", valeur = 21, part = 0.32, chateau = { "bourse", "Bourse" } },
		portefeuille = { nom = "Portefeuille", valeur = 30, part = 0.2, chateau = { "parchemin", "Parchemin scellé" } },
		montre = { nom = "Montre", valeur = 50, part = 0.14 },
		coffret = { nom = "Coffret", valeur = 90, part = 0.1 },
	},
	-- grosse : à partir de cette valeur, un objet est « précieux » (plan des tiroirs, Œil au trésor, ronde du chasseur) ; portee : distance de l'invite E ; geste : secondes à maintenir ; reflet : distance où il luit un instant ;
	-- perte, piege : la part de sa poche qu'on laisse tomber quand on est pris, ou dans un piège.
	Caches = 0.5, -- part du butin rangée dans les tiroirs : on tire, on voit, on prend
	Pieces = { grosse = 31, portee = 6, geste = 0.35, reflet = 13, perte = 0.5, piege = 0.15 },
	-- Les surprises : une par partie (deux à partir de `deux` secondes de jeu), jamais la même deux parties de suite, annoncées par un bruit deux secondes avant, sans un mot. { durée, réglages }.
	-- telephone : il sonne loin du chasseur, qui vient ; décrocher rapporte `prix`. noir : le courant saute. brume : on ne voit plus à `loin` studs, le bot non plus. fureur : tout le monde accélère.
	Surprises = {
		quand = { 0.3, 0.62 }, deux = 200,
		telephone = { duree = 22, prix = 45, geste = 0.8, son = 9117303963, decroche = 9117145620 },
		noir = { duree = 13, vue = 0.55, son = 9117873165 },
		brume = { duree = 17, loin = 38, vue = 0.4, son = 9113324097 },
		fureur = { duree = 11, voleurs = 1.12, chasseur = 1.1, son = 9112795583 },
	},
	-- Les flacons : `nombre` par maison, bus sur place avec E. Trouvés, jamais vendus. couleur : le liquide, puis la ligne et la teinte de l'écran.
	Flacons = {
		nombre = 3,
		{ id = "vitesse", nom = "Flacon de vitesse", duree = 7, vitesse = 1.25, couleur = Color3.fromRGB(214, 142, 44) },
		{ id = "vision", nom = "Flacon de vision", duree = 9, couleur = Color3.fromRGB(150, 40, 44) }, -- le chasseur, à travers les murs
		{ id = "silence", nom = "Flacon de silence", duree = 14, couleur = Color3.fromRGB(62, 96, 140) }, -- on ne l'entend plus
		{ id = "souffle", nom = "Flacon de souffle", duree = 12, couleur = Color3.fromRGB(206, 200, 184) }, -- courir ne coûte rien
	},
	Mue = { 0.8, 1.6, 2.3, 2.9, nait = 3.4 }, -- la transformation : quatre cassures qu'on a le temps de voir, puis l'instant où, dans un éclair, ce n'est plus lui (DEHORS.muer, EFFETS.mue, geste « mue »)
	Fidelite = 5, -- une caisse offerte toutes les cinq parties finies
	Aube = 4, -- secondes entre 0:00 et la fête : le jour se lève
	-- cerf : où commence et finit le crescendo du bot ; vitesse : ajoutée à sa poursuite (à 1, il court exactement comme un raton) ; objets : butin en plus ou en moins ; gains : pièces des ratons.
	Difficultes = {
		facile = { ordre = 1, nom = "Facile", cerf = { 0, 0.5 }, vitesse = -0.08, objets = 3, gains = 0.7 },
		normal = { ordre = 2, nom = "Normal", cerf = { 0, 1 }, vitesse = 0, objets = 0, gains = 1 },
		cauchemar = { ordre = 3, nom = "Cauchemar", cerf = { 0.5, 1 }, vitesse = 0.02, objets = -2, gains = 1.5 },
	},
	-- Contrats : une règle change, tirée au sort au départ. Jamais quand un des joueurs fait sa première partie. Tous les champs sont facultatifs :
	-- duree s'ajoute, gains multiplie les pièces des ratons, ouie la portée des bruits ; prix : la valeur d'un objet désigné ;
	-- coupures : secondes entre deux pannes ; part : ce qu'il reste du butin ; vitesse : ajoutée à celle du bot.
	ChanceContrat = 0.7,
	Contrats = {
		commande = { nom = "Receleur pressé", effet = "Montres et coffrets valent triple", prix = 3 },
		longue = { nom = "Nuit longue", effet = "Une minute de plus à tenir, voleurs payés x1,3", duree = 60, gains = 1.3 },
		panne = { nom = "Quartier en panne", effet = "Le courant saute souvent, voleurs payés x1,25", coupures = { 26, 40 }, gains = 1.25 },
		oreilles = { nom = "Oreilles fines", effet = "On entend les voleurs de plus loin, voleurs payés x1,3", ouie = 1.35, gains = 1.3 },
		videe = { nom = "Maison vidée", effet = "Moitié moins d'objets, voleurs payés x1,6", part = 0.5, gains = 1.6 },
		presse = { nom = "Il est pressé", effet = "Le chasseur part cinq secondes plus tôt, voleurs payés x1,25", avance = 5, gains = 1.25 },
	},
	-- chasseur : qui habite là (Chasseurs, plus bas) ; sinon, le cerf.
	Lieux = {
		manoir = { ordre = 1, nom = "Le manoir", detail = "Un manoir de chasse, sous la neige ou sous la pluie." },
		chateau = { ordre = 2, nom = "Le château hanté", court = "Le château", chasseur = "bouffon", detail = "Des armures vides veillent. Le Bouffon, lui, n'est pas vide." },
		backrooms = { ordre = 3, nom = "Les Backrooms", court = "Backrooms", chasseur = "creature", detail = "Quand les néons sautent, la Créature est là." },
	},
	-- Trois architectures par lieu, tirées au sort à chaque partie, jamais la même deux fois de suite (Salon.luau, BATIR). `nom` : annoncé au départ.
	-- Les trois cartes finales : une architecture par lieu, la mieux finie. `false` : retour au tirage parmi les neuf (un admin peut toujours en choisir une autre).
	Cartes = { manoir = "sejour", chateau = "nef", backrooms = "dedale" },
	Plans = {
		sejour = { lieu = "manoir", court = "Séjour", nom = "le grand séjour" }, bibliotheque = { lieu = "manoir", court = "Bibliothèque", nom = "la bibliothèque" }, reception = { lieu = "manoir", court = "Réception", nom = "la salle de réception" },
		nef = { lieu = "chateau", court = "Nef", nom = "la nef" }, cloitre = { lieu = "chateau", court = "Cloître", nom = "le cloître" }, colonnes = { lieu = "chateau", court = "Colonnes", nom = "la salle aux colonnes" },
		dedale = { lieu = "backrooms", court = "Bureaux", nom = "les bureaux" }, bassins = { lieu = "backrooms", court = "Piscines", nom = "les piscines" }, hotel = { lieu = "backrooms", court = "Hôtel", nom = "l'hôtel" },
	},
	-- La météo d'un lieu : { nom, chance }, tirée au départ ; sinon, ciel clair. Elle se voit et s'entend, elle ne change aucune règle.
	Meteos = {
		manoir = { { "pluie", 0.35 }, { "neige", 0.3 }, { "brume", 0.2 } },
		chateau = { { "pluie", 0.6 }, { "brume", 0.25 } }, backrooms = {},
	},
	-- La lumière de chaque lieu, en partie (les ratons n'ont pas de lampe : elle doit suffire) : pénombre, contraste et saturation en plus, teinte. `brume` remplace le voile du dehors : début, fin (en studs) et couleur ; au-delà, on ne voit plus rien.
	Ambiances = {
		manoir = { ambiante = Color3.fromRGB(65, 64, 67), contraste = 0.11, saturation = -0.14, teinte = Color3.fromRGB(254, 246, 236), brume = { 70, 325, Color3.fromRGB(8, 8, 9) } },
		chateau = { ambiante = Color3.fromRGB(56, 60, 70), contraste = 0.11, saturation = -0.2, teinte = Color3.fromRGB(236, 241, 252), brume = { 58, 305, Color3.fromRGB(13, 16, 22) } },
		backrooms = { ambiante = Color3.fromRGB(68, 71, 68), contraste = 0.1, saturation = -0.16, teinte = Color3.fromRGB(248, 250, 244), brume = { 44, 182, Color3.fromRGB(8, 9, 9) } },
		-- Une architecture peut avoir la sienne ; sinon, celle de son lieu.
		sejour = { ambiante = Color3.fromRGB(64, 60, 60), contraste = 0.1, saturation = -0.14, teinte = Color3.fromRGB(255, 244, 232), brume = { 67, 299, Color3.fromRGB(8, 7, 7) } },
		bibliotheque = { ambiante = Color3.fromRGB(74, 71, 73), contraste = 0.11, saturation = -0.14, teinte = Color3.fromRGB(254, 246, 236), brume = { 61, 266, Color3.fromRGB(8, 8, 9) } },
		reception = { ambiante = Color3.fromRGB(65, 62, 65), contraste = 0.11, saturation = -0.14, teinte = Color3.fromRGB(254, 245, 234), brume = { 67, 299, Color3.fromRGB(8, 7, 8) } },
		nef = { ambiante = Color3.fromRGB(56, 60, 71), contraste = 0.11, saturation = -0.22, teinte = Color3.fromRGB(234, 240, 253), brume = { 50, 266, Color3.fromRGB(17, 20, 27) } },
		colonnes = { ambiante = Color3.fromRGB(65, 65, 71), contraste = 0.11, saturation = -0.2, teinte = Color3.fromRGB(240, 243, 250), brume = { 50, 240, Color3.fromRGB(12, 13, 16) } },
		cloitre = { ambiante = Color3.fromRGB(53, 60, 76), contraste = 0.11, saturation = -0.2, teinte = Color3.fromRGB(232, 239, 253), brume = { 53, 279, Color3.fromRGB(16, 21, 29) } },
		dedale = { ambiante = Color3.fromRGB(80, 85, 82), contraste = 0.1, saturation = -0.14, teinte = Color3.fromRGB(248, 250, 246), brume = { 62, 247, Color3.fromRGB(6, 7, 7) } },
		bassins = { ambiante = Color3.fromRGB(65, 73, 84), contraste = 0.11, saturation = -0.22, teinte = Color3.fromRGB(240, 245, 252), brume = { 42, 188, Color3.fromRGB(12, 15, 20) } },
		hotel = { ambiante = Color3.fromRGB(78, 73, 70), contraste = 0.11, saturation = -0.16, teinte = Color3.fromRGB(252, 246, 238), brume = { 39, 169, Color3.fromRGB(9, 8, 8) } },
	},
	-- Les habitants du hall (corps posés par Hub.luau, attribut Pnj) : on leur parle avec E. `ton` : la hauteur de leur couinement. {nom} : celui du joueur.
	Pnj = {
		marchand = { nom = "Marcel", ton = 0.85, "Tout est tombé d'un camion, {nom}. Le mien.", "Satisfait ou satisfait. Je rembourse pas.", "Un chapeau, ça protège de rien. Mais on meurt élégant.", "Tu me ramènes le trône du château, je te fais un prix." },
		bricoleur = { nom = "Boulon", ton = 1.2, "Le moteur ? Il marche. C'est la voiture qui manque.", "Essaie devant le miroir. Lui, il ment pas.", "J'ai réparé la lampe. Enfin, elle clignote moins.", "Si ça fait « clic », recule." },
		videuse = { nom = "Mirza", ton = 1.05, "T'es sur la liste ? Moi non plus.", "Marche doucement, {nom}. Celui qui court, on l'entend. Celui qu'on entend, on le retrouve pas.", "Une montre, au milieu du couloir ? Regarde dessous avant." },
		ancien = { nom = "Le Vieux", ton = 0.62, "J'étais cinq, dans mon équipe. J'ai toujours la clé du fourgon.", "Quand la maison se tait, compte jusqu'à trois. Puis cours.", "Il ne chasse pas pour manger. Il chasse pour que ça se taise.", "Les Backrooms ? J'y ai laissé une chaussure. Elle marche encore." },
	},
	Break = { attente = 3, coups = 5, repos = 60 }, -- la voiture du cerf, dans la rue : son alarme part après `attente` secondes et l'attire ; puis `repos` secondes
	-- Ce qu'on entend près des choses : { son, volume, portée, vitesse }. `courant` : se tait quand le courant est coupé. `une` : un meuble (ou une lampe) sur `une`.
	-- `glas` : ce qui sonne quand il reste un tiers du temps ; sans lui, le courant du lieu faiblit.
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
			meubles = {},
			lampes = { 9112823813, 0.24, 34, une = 3, courant = true }, -- plus un meuble : rien que le bourdonnement des néons, partout et nulle part
		},
	},
	-- L'éclairage retenu, sur quatre comparés en image : des ombres froides et des îlots de lumière chaude. Une lampe sur `une` se meurt (avec `vive`, au contraire, une seule sur `vive` tient encore) et ne garde que `reste` de sa force ; les autres restent courtes. Sans ombre portée, une lampe traverse les murs : des portées trop longues s'additionnent d'une pièce à l'autre et éclairent tout (version 99.3).
	Lampes = {
		-- Dans les grandes salles, le plafond se tait : ce sont les lampes posées par `signature` (Hub.luau) qui éclairent.
		manoir = { une = 3, reste = 0.08, force = 1.69, portee = 0.9 }, sejour = { une = 3, reste = 0.08, force = 1.89, portee = 0.86 }, reception = { une = 3, reste = 0.08, force = 1.56, portee = 0.86 }, bibliotheque = { une = 4, reste = 0.1, force = 1.69, portee = 1 },
		nef = { une = 3, reste = 0.06, force = 1.23, portee = 0.82 }, colonnes = { une = 3, reste = 0.06, force = 1.43, portee = 0.86 }, cloitre = { une = 3, reste = 0.06, force = 1.23, portee = 0.8 },
		chateau = { une = 3, reste = 0.08, force = 1.37, portee = 0.84 }, backrooms = { vive = 2, une = 1, reste = 0.05, force = 0.94, portee = 0.82 },
		bassins = { vive = 2, une = 1, reste = 0.05, force = 1.05, portee = 0.86 }, hotel = { vive = 2, une = 1, reste = 0.05, force = 1.56, portee = 0.95 },
	},
	ReliefPBR = false, -- le relief et la brillance des modèles envoyés. Roblox a une panne là-dessus depuis le 23 décembre 2026 (« Failed to load SurfaceAppearance ») : à false, seule la couleur sert, et elle se charge toujours. À remettre à true quand ce sera réparé
	Relief = true, -- relief et brillance (SurfaceAppearance) de tous les modèles envoyés, chasseurs compris : true (tout le monde), "admins" ou false. Vu marcher par le créateur le 28 décembre 2026. Le client vérifie d'abord que Roblox sait les charger ; sinon, la simple couleur reste
	Matieres = { nef = { Mur = { 97618163262133, 117947877145316, 136845176764532 }, Sol = { 100969664767443, 92349790686791, 94292483075369 } } }, -- pierres réalistes : couleur, relief, rugosité (outils/matieres.py). false : les matières de Roblox
	Eau = { vitesse = 0.84 }, -- dans un bassin des piscines, voleurs et chasseur vont moins vite
	GrainImage = 0.84, -- transparence du grain de l'image en partie : 1 l'enlève
	-- La boîte à musique : une par partie, cachée dans la maison. On la remonte sans bouger, puis elle joue : le chasseur vient l'écouter, et reste planté devant tant qu'elle joue (joué par l'ordinateur).
	Berceuse = {
		remonter = 3, duree = 12, tours = 2, -- secondes à tenir la touche, longueur de l'air, et combien de fois le ressort tient
		charme = 12, ouie = 130, -- à moins de `charme` studs, il s'arrête pour écouter ; `ouie` : d'où on l'entend
		repos = 25, -- secondes entre deux airs
	},
	-- Le don du chasseur : toutes les `delai` secondes, il voit où étaient les voleurs à cet instant (P.voir). duree : ce que durent les silhouettes ; nuit, brume : ses yeux dans le noir.
	Vision = { delai = 45, duree = 6, nuit = 0.3, brume = 1.8 },
	Cachette = { duree = 14, repos = 8 }, -- on étouffe : au bout de `duree` secondes on en sort, et pas de nouvelle cachette avant `repos`
	-- Les nuits : chaque victoire de suite des ratons ajoute une nuit. Mieux payée, chasseur plus malin ; à partir de `contrat`, une règle change à tous les coups. Perdre ou partir fait retomber à la moitié.
	Nuits = { bonus = 0.15, max = 5, contrat = 3 },
	DelaiProprio = 7, -- l'avance des voleurs : il marche déjà, mais il ne peut prendre personne
	Intro = 8, -- secondes de roulette et de transformation : personne ne bouge, et rien n'est pris sur l'avance ni sur la durée
	Cafe = 5, -- le café noir (boutique) le fait partir plus tôt
	VitesseHub = 16,
	VitesseIntrus = { marche = 14, sprint = 22 }, -- marcher : presque muet ; courir : il t'entend de loin
	VitesseProprio = 18, -- plus rapide qu'un intrus qui marche, moins qu'un intrus qui sprinte
	PorteeFrappe = 8,
	RechargeFrappe = 0.65,
	ElanFrappe = 0.34, -- il s'arme, on le voit venir, puis il frappe : les dégâts tombent quand le coup arrive. Plus long = plus facile à esquiver
	PorteeBruit = { sprint = 60, marche = 12, porte = 42, latte = 34, tiroir = 26 }, -- distance à laquelle le chasseur repère le bruit
	Colonnes = 3,
	Rangees = 4,
	TailleCase = 28,
	HauteurMur = 12,
	LargeurPorte = 7,
	HauteurPorte = 8,
	PortesPoussees = true, -- une porte fermée s'ouvre quand on marche vers elle ; false : il faut appuyer sur E à chacune
	PortesEnPlus = 3, -- ouvertures en plus du strict nécessaire : des boucles pour semer le propriétaire
	Gains = { Seconde = 0.5, Victoire = 60, Intact = 40, Attrape = 25, Objet = 10, ProprioGagne = 50, Assomme = 15, Dernier = 30, Liberer = 15 }, -- Seconde : par seconde tenue debout ; Victoire : encore debout à la fin ; Intact : sans avoir été pris ; Dernier : seul à avoir tenu
	BonusAmi = 0.2, -- jouer avec au moins un ami Roblox dans la partie : 20 % de pièces en plus, pour les deux
	-- Se défendre. Le poing gagne une seconde, le marteau en gagne trois mais casse. Après chaque coup, un répit
	-- commun à tous les intrus : même à cinq, on ne peut pas bloquer le propriétaire indéfiniment.
	-- Les ratons sont nus face à lui (demande du créateur, version 72) : courir, plonger, se cacher, lancer ce qu'on ramasse. Ni lampe (version 79), ni poing, ni capacité de classe, ni boule puante, ni fromage, ni emote en partie.
	RatonSobre = true,
	Poing = { portee = 6, recharge = 1.2, endurance = 15, duree = 0.9, repit = 4 },
	-- Pris : le jumpscare, la phrase du chasseur dans le noir (`Adieu` secondes), puis on se retrouve debout près des camionnettes, sac perdu. Plus de vie : on regarde les autres.
	Releves = 1, -- fois par partie ; une de plus avec les sels de la boutique
	ReleveSeul = 1, -- une vie de plus pour un raton seul face à un vrai joueur
	Adieu = 2.4,
	ReleveRepit = 4, -- secondes où il ne peut pas être repris
	Marteau = { portee = 8, recharge = 0.9, endurance = 0, duree = 3, repit = 8, coups = 2 },
	-- Les quatre armes, à usage unique : elles se trouvent (deux par partie), ne se vendent jamais. duree : secondes où il titube ; portee ; large : l'écart permis autour du viseur ; bruit : jusqu'où le chasseur l'entend.
	Arme = {
		Pistolet = { duree = 2.6, repit = 5, portee = 95, large = 1.6, bruit = 200 }, -- une seule balle, et toute la maison l'entend
		Taser = { duree = 3.6, repit = 5, portee = 24, large = 2, bruit = 20 }, -- de près, sans bruit, et plus longtemps
		Extincteur = { duree = 2.2, repit = 5, portee = 17, large = 5, bruit = 40 }, -- un nuage : il touche presque à coup sûr, et cache la fuite
		Batte = { duree = 2.4, repit = 5, portee = 9, large = 3.5, bruit = 34, ami = true }, -- elle ne casse que si elle touche
		Poing = { duree = 1.5, repit = 6, portee = 7, large = 2.6, bruit = 16, ami = true }, -- les mains vides
	},
	-- Assommer : `ami`, l'arme touche aussi les copains. copain : combien de temps il reste au sol, puis combien de temps on ne peut plus l'assommer. Le chasseur : `souffle` que coûte un poing qui le touche, `encore` secondes avant le suivant, toute l'équipe comprise.
	KO = { copain = 1.8, repit = 10, recharge = 0.7, souffle = 30, encore = 22 },
	Armes = { manoir = { "Pistolet", "Batte" }, chateau = { "Batte", "Batte" }, backrooms = { "Taser", "Extincteur" } }, -- chacune où elle a sa place : ni pistolet ni extincteur dans un donjon
	TeteAvatar = false, -- true : la tête de l'avatar Roblox au lieu de la capuche et du masque
	Vue = { intrus = { 72, 70, 75 }, proprio = { 82, 80, 85 }, haut = 2.6 }, -- champ de vision : normal, le moins, le plus ; de combien le chasseur regarde de plus haut
	LancerFort = { duree = 1.9, repit = 5, vitesse = 106, rayon = 5.5 }, -- avec la balle de baseball
	Lancer = { duree = 1.4, repit = 5, vitesse = 78, rayon = 4.5 }, -- objet lancé : sonne un peu, et le bruit attire le chasseur là où il tombe
	Boule = { duree = 2, repit = 8, rayon = 12, recharge = 20 }, -- pouvoir du raton
	-- Butin et vies
	JoueursMin = 2, -- un cerf et un raton ; seul, on joue contre le bot (BotCerf)
	JoueursMax = 5, -- un cerf et quatre ratons
	-- Talents des ratons : un point par rang gagné, repris quand on veut. Jamais contre des pièces : elles se vendent en Robux.
	-- `pas` : ce qu'apporte chaque niveau. Pattes et ressort en part de la valeur normale, dos en studs de portée, griffes en studs.
	NiveauxTalent = 3,
	Talents = {
		{ id = "pattes", nom = "Pattes agiles", texte = "Vitesse", pas = 0.015, bilan = "+%s %%", echelle = 100, icone = "courir" },
		{ id = "ressort", nom = "Ressorts", texte = "Hauteur de saut", pas = 0.08, bilan = "+%s %%", echelle = 100, icone = "ressort" },
		{ id = "griffes", nom = "Griffes", texte = "Prise", pas = 0.7, bilan = "+%s cm", echelle = 28.6, icone = "patte" },
		{ id = "dos", nom = "Doigts crochus", texte = "Portée de ramassage", pas = 0.5, bilan = "+%s cm", echelle = 28, icone = "piece" },
	},
	Saut = 7.2, -- hauteur d'un saut, en studs (celle de Roblox)
	-- Le plongeon : un second appui sur Saut en l'air. `vitesse` pendant `duree` : une quinzaine de studs ; `esquive` : secondes pendant lesquelles le chasseur ne peut pas le prendre ; `souffle` : ce que ça coûte.
	Plongeon = { vitesse = 54, duree = 0.42, glisse = 0.26, sol = 0.38, monte = 19, souffle = 25, mini = 6, esquive = 0.55, repit = 1.7, bruit = 34 }, -- glisse, puis sol : le temps passé à plat ventre
	-- S'agripper : en l'air face à un rebord, le raton se hisse. haut : au-dessus du sol, sans talent ; bras : au-dessus de ses pieds.
	Grimpe = { haut = 8, bas = 5.5, bras = 3.4, repit = 0.6 }, -- sous `bas`, un saut normal suffit : pas de second élan
	-- Les outils, un seul à la fois, offerts par le rang (articles « outil_… » du Catalogue).
	Aimant = 2, -- studs de plus pour ramasser
	Doublure = 0.5, -- part de la perte qui reste
	CoupMortel = true, -- un seul coup du chasseur (hache, charge) suffit ; false : un cœur par coup, comme avant
	Contact = 4.6, -- studs : l'ordinateur attrape dès qu'il touche ; un joueur chasseur, lui, doit cliquer sur sa proie (Capture)
	CaptureDirecte = true, -- plus de vie : jumpscare tout de suite (demande du créateur) ; false : d'abord à terre, un copain peut relever
	Hanter = 15, -- secondes entre deux bruits d'un raton éliminé
	Vies = 2, -- deux pièges à loup : blessé, puis pris
	-- Le cerf joué par l'ordinateur : quand un raton est seul, et parfois quand personne ne demande à être le cerf (jamais à cinq).
	-- Quatre réglages contre les parties trop sûres, essayés un par un sur 14 parties simulées (étape 100). `false` en coupe un.
	-- planque : rester `delai` secondes dans un rayon de `rayon` studs fait craquer la maison, de plus en plus souvent ; le bruit porte à `portee`. usee : une cachette quittée ne resert pas avant ce temps.
	Planque = { delai = 16, rayon = 24, rythme = { 10, 6 }, portee = 52, usee = 45 },
	-- Rien n'est tout à fait pareil deux fois : { au moins, au plus }, en part de la portée des bruits et du temps de réaction du bot. Penché du côté du chasseur : égal des deux côtés, il aidait les voleurs (13 parties tenues sur 14 au lieu de 9).
	Flou = { bruit = { -0.08, 0.3 }, reaction = { -0.5, 0.15 } },
	-- Le bot garde les passages (portes, pieds d'escalier, trous) : la part de ses rondes qui y va.
	Enchaine = { passage = 0.5 },
	-- Le dernier tiers, ou le dernier voleur debout : le bot allonge le pas (part du sprint) et entend plus loin.
	Etau = { pas = 0.12, ouie = 1.4 },
	BotCerf = {
		chance = 0.3, -- part des parties à plusieurs, si personne ne veut le rôle
		attenteSeul = 2, -- secondes à attendre un autre joueur avant de lancer le compte à rebours seul
		-- Le même cerveau pour les trois gardiens. Les vitesses sont des parts de celles d'un raton au sac vide : dur, mais pas impossible.
		-- Son niveau : 1 si tous les ratons sont au premier rang, puis `parRang` de plus par rang de moyenne. Il monte donc plus vite qu'eux : à haut rang, mieux vaut venir à plusieurs.
		niveau = { max = 10, parRang = 1.5, parRaton = 1, gain = 0.04 }, -- parRaton : un niveau de plus par copain, sinon il est débordé. gain : pièces en plus pour les ratons, par niveau au-dessus du premier
		-- Ci-dessous, deux valeurs : { au niveau 1, au niveau 10 }.
		ronde = { 0.95, 1.5 }, -- de la marche : on peut l'observer et se faufiler
		vise = 1.5, -- de la marche : il va là où sa vision lui a montré quelqu'un
		enquete = 0.85, -- de la marche : il va voir un bruit, il fouille, il vient chercher un raton à terre
		poursuite = { 0.85, 1.26 }, -- du sprint : il ne court pas, il vient. Un sac plein ou un souffle à bout suffisent à se faire prendre
		ouie = { 0.72, 2.5 }, -- part des distances de PorteeBruit : un débutant peut courir sans l'ameuter
		lancee = 4.5, -- secondes de poursuite avant d'être à pleine allure
		masse = { 9, 20 }, -- studs/s gagnés, puis perdus, par seconde : il s'ébranle et s'arrête sans à-coup
		pivot = 3.4, -- radians par seconde, au plus : tout son corps tourne d'un bloc
		dehors = 0.2, -- part de ses rondes dans le jardin ou dans la rue
		-- Il s'affine pendant la partie : selon le butin livré ou le temps passé (le plus avancé des deux). Jamais sa vitesse.
		-- { niveau 1 au début, niveau 1 à la fin, niveau 10 au début, niveau 10 à la fin }
		crescendo = {
			cone = { 104, 114, 138, 156 }, -- degrés, devant lui ; rien dans le dos, rien à travers les murs
			vue = { 56, 68, 150, 175 }, -- distance à laquelle il voit un raton
			memoire = { 7, 9, 24, 32 }, -- secondes à chercher après avoir perdu quelqu'un de vue
			repere = { 1.2, 1, 0.6, 0.45 }, -- il vient de voir quelqu'un : sa tête pivote d'abord, le corps ne bouge pas encore
			reaction = { 0.6, 0.45, 0.25, 0.12 }, -- temps avant d'aller vers un bruit
			repit = { 3, 2.4, 1.1, 0.9 }, -- pause après un coup réussi
			fouille = { 0.12, 0.2, 0.7, 0.85 }, -- chance d'ouvrir une cachette près de l'endroit où il a perdu quelqu'un
			instinct = { 30, 22, 2, 1 }, -- secondes sans voir personne avant de revenir du côté d'un raton
		},
		tenace = 0.45, -- il garde sa proie tant qu'un autre raton n'est pas deux fois plus près
		patience = 2.5, -- secondes sans nouveau bruit avant de lâcher une piste pour un bruit plus lointain
		-- Ce que chaque gardien y change. virage : sa vitesse quand il tourne ; neons : distance où les lampes sautent à son passage.
		gardiens = {
			cerf = {},
			bouffon = { virage = 0.85 },
			creature = { neons = 24 },
		},
	},
	-- Le culot paie. Narguer : une emote en pleine vue du chasseur ; il accourt, les copains en profitent. Esquive : sa hache passe à moins de `portee` studs sans toucher.
	Culot = { portee = 45, pieces = 10, repit = 20, max = 5 },
	Esquive = { portee = 11, pieces = 4, souffle = 25, repit = 3, max = 8 },
	Invulnerable = 2.5, -- après un coup
	DureeATerre = 14, -- le cerf doit capturer avant, sinon le raton se relève
	-- frappe : l'icône de son coup, au doigt ; teinte : sa couleur ; cri : le bruit qu'il fait au départ.
	Chasseurs = {
		cerf = { nom = "Le cerf", un = "un cerf affamé", accueil = "Des bandits fouillent ta maison. Écoute, traque, capture.", victoire = "Le cerf a défendu sa maison !", sons = { "grogne", "renifle" }, cri = { "rugit", 0.8 },
			teinte = Color3.fromRGB(255, 181, 46), frappe = "griffes" },
		bouffon = { -- on l'entend toujours arriver : le danger, c'est quand ses grelots se taisent
			nom = "Le Bouffon", un = "un bouffon qui joue encore", accueil = "Le roi est mort, le spectacle continue. Trouve ton public.", victoire = "Le Bouffon a eu le dernier mot !",
			sons = { "grelot", "grince" }, cri = { "grelot", 0.6 },
			teinte = Color3.fromRGB(196, 128, 255), frappe = "marotte",
		},
		creature = {
			nom = "La Créature", un = "quelque chose de trop grand", accueil = "Ils sont entrés. Ils ne savent pas encore qu'on ne sort pas.", victoire = "La Créature garde tout le monde.",
			sons = { "frisson", "os" }, cri = { "rugit", 0.5 },
			teinte = Color3.fromRGB(150, 214, 226), frappe = "griffes",
		},
	},
	Rode = { 14, 32 }, -- secondes entre deux répliques, au hasard : le chasseur qui rôde, ou soi-même
	-- Les bruits qui font peur (banque de Roblox, liste dans CREDITS.md), choisis à la mesure : graves, rugosité, montée. { son, volume, vitesse, début en secondes }
	Frayeurs = {
		fond = { 9114353374, 0.55 }, -- un grondement presque inaudible : on ne le remarque que quand il s'arrête
		loin = { { 9116638811, 0.5, 0.72 }, { 9116637317, 2.2, 0.8 }, { 9114039516, 2, 0.7 }, { 9114039101, 1.6, 0.62 }, { 9113988064, 1.5, 0.5 } }, -- rien à voir avec lui : ni ses pas, ni une latte
		tous = { 24, 55 }, -- secondes entre deux bruits au loin
		vu = { 9041752524, 0.75 }, -- il vient de te voir
		souffle = { cerf = { 9113985466, 0.6, 0.85 }, bouffon = { 9113985451, 0.7, 0.8 }, creature = { 9113983944, 3.2, 0.7 } }, -- sa respiration, collée à lui
		portee = 40, -- au-delà, on ne l'entend plus respirer
		morsure = { 9125474518, 1.7, 0.62, 0.4 }, -- le second choc, quand il mord
		cri = {
			cerf = { { 9113985604, 2.2, 0.86 }, { 9125474518, 1.6, 0.8, 0.4 }, { 9041752524, 1.1 } },
			bouffon = { { 9125474518, 2, 1.18, 0.4 }, { 9043345732, 1.8 }, { 9041752524, 1.1 } },
			creature = { { 9125474518, 2.1, 1.08, 0.4 }, { 9113980319, 2.3, 0.8, 0.2 }, { 9041752524, 1.1 } },
		},
	},
	PiegeDuree = 2.5,
	-- Tous les ratons ont le même corps et les mêmes règles ; seule leur voix change (Cris, plus bas).
	Classes = { Carry = true, Sneak = true, Brain = true, Chaos = true },
	Entracte = { seul = 30, plusieurs = 45 }, -- secondes au hall entre deux parties : la boutique, les tâches, le vote. Toujours jusqu'au bout. Seul, il attend aussi qu'on ait fermé sa fenêtre
	PiecesTiroir = 15,
	DureeCapture = 7, -- le jumpscare, puis la mise à mort
	-- Comment chaque chasseur en finit (UI.MORTS, Interface.luau) ; les plus fréquentes sont écrites deux fois. gorge : étranglé à bout de bras ; lancer : plaqué au sol ; ombre : traîné dans le noir, il ne reste rien. DureeMises : secondes pendant lesquelles le chasseur ne bouge pas ; les mêmes que `monde` dans UI.MORTS.
	Mises = { cerf = { "gorge", "gorge", "lancer", "ombre" }, bouffon = { "lancer", "gorge", "ombre" }, creature = { "ombre", "ombre", "gorge", "lancer" } },
	DureeMises = { gorge = 3.3, lancer = 3.2, ombre = 3.1 },
	-- Pourquoi on s'est fait prendre : ce que le serveur a vraiment constaté, en une ligne, une fois debout ou spectateur. Rien si on ne sait pas.
	Causes = {
		course = "Il t'a entendu courir", marche = "Il a entendu tes pas", latte = "Une latte a craqué sous toi", tiroir = "Il t'a entendu fouiller", porte = "Il a entendu une porte",
		vu = "Il t'a vu", cachette = "Il a ouvert ta cachette", piege = "Deux pièges se sont refermés sur toi",
	},
	DureeDepart = 1.6, -- fondu au noir, avant d'arriver dans la maison
	DureeFete = 8, -- petit film de fin : ceux qui ont tenu dansent, les autres boudent
	PorteeLueur = 90, -- le chasseur voit se détacher du noir un voleur à moins de tant de studs ; jamais à travers un mur, jamais caché
	-- La peur : à moins de `portee` studs du chasseur, un raton se crispe et frissonne (l'image, chez tous). S'il file en courant loin de lui, au même étage : `vitesse`, et encore `reste` secondes après.
	Frisson = { portee = 34, vitesse = 1.1, reste = 1.5 },
	PorteeDanger = 30, -- distance à laquelle le bord de l'écran des intrus commence à rougir
	RechargeCourant = 45,
	DureeCoupure = 7,
	CadeauQuotidien = { base = 40, parJour = 20, joursMax = 7 },
	-- Trois quêtes par jour, les mêmes pour tout le monde. `raisons` : ce que le serveur compte (Economie.quete) ; il paie tout seul quand c'est fini.
	Quetes = { -- cinq par jour, à encaisser soi-même
		{ id = "objets", texte = "Vole 8 objets", raisons = { "trouvaille" }, but = 8, pieces = 40, icone = "h_piece" },
		{ id = "intact", texte = "Tiens jusqu'au bout sans te faire prendre", raisons = { "intact" }, but = 1, pieces = 50, icone = "h_coche" },
		{ id = "parties", texte = "Joue 3 parties", raisons = { "manche" }, but = 3, pieces = 30, icone = "jouer" },
		{ id = "tiroirs", texte = "Fouille 4 tiroirs", raisons = { "tiroir" }, but = 4, pieces = 25, icone = "main" },
		{ id = "gros", texte = "Vole 3 montres ou coffrets", raisons = { "gros" }, but = 3, pieces = 40, icone = "h_piece" },
		{ id = "argent", texte = "Rapporte 200 de butin", raisons = { "butin" }, but = 200, pieces = 45, icone = "h_sacados" },
		{ id = "coups", texte = "Touche le chasseur avec 2 objets lancés", raisons = { "lancer" }, but = 2, pieces = 40, icone = "casserole" },
		{ id = "gagner", texte = "Gagne 2 parties", raisons = { "victoire" }, but = 2, pieces = 40, icone = "couronne" },
		{ id = "cerf", texte = "Dans la peau du chasseur, attrape 2 voleurs", raisons = { "attrape" }, but = 2, pieces = 50, icone = "cerf" },
		{ id = "fantome", texte = "En fantôme, claque 3 placards", raisons = { "hante" }, but = 3, pieces = 30, icone = "h_porte" },
	},
	QuetesParJour = 5,
	NouvelleListe = 40, -- pièces, une fois par jour : cinq autres tâches
	TempsMort = 9, -- secondes pour se réanimer ; après, on continue en fantôme
	-- L'aide des premières parties : chaque phrase sort une seule fois par compte, quand la situation arrive (P.conseiller, dans Partie).
	-- Entre accolades, une touche : le HUD écrit celle du clavier, de la manette ou du téléphone.
	Conseils = false, -- les phrases jaunes des premières parties : retirées (demande du créateur, 28 décembre 2026)
	Aides = {
		sac = "Pris, tu laisses tomber la moitié de ton butin.",
		proche = "Il est tout près. Courir s'entend, marcher presque pas.",
		poursuite = "Sors de sa vue, puis cache-toi dans une armoire.",
		touche = "Un piège blesse. Au deuxième, tu es pris.",
		plonge = "En l'air, saute encore : tu plonges sous son bras.",
		souffle = "À bout de souffle ! Marche un peu.",
		copain = "Copain à terre ! Près de lui, {tenir}.",
		lancer = "Lance-le ({frapper}) : sur lui, ça l'étourdit ; ailleurs, ça l'attire.",
		cadran = "Cet arc montre un bruit. Tourne-toi vers lui.",
		cachette = "Fouille les armoires, les lits, les baignoires.",
	},
	-- Les signaux de la roue (B maintenu) : offerts, lus par les ratons seulement. Pour jouer ensemble sans micro. `anim` : le geste, une animation livrée par Roblox.
	Signaux = {
		{ id = "ici", texte = "Par ici !", icone = "h_fleche", anim = 507770239 },
		{ id = "danger", texte = "Il arrive !", icone = "bruit", anim = 507770453 },
		{ id = "aide", texte = "À l'aide !", icone = "h_coeur", anim = 507770239 },
		{ id = "chut", texte = "Plus un bruit…", icone = "ombre", anim = 507770453 },
	},
	PrimePremiere = 100, -- pièces, à la fin de la toute première partie où l'on en a ramassé
	-- Le guide de la première visite (Menu) : `cible`, ce qu'on éclaire ; `biais`, l'angle de la flèche ; `doux`, une lueur plus faible ; `voix`, sa réplique dans Dits. Une touche s'écrit entre crochets.
	Guide = {
		{ voix = "t_bienvenue", titre = "Bienvenue", texte = "Une maison, un chasseur, et toute la nuit devant toi. Viens, je te montre le hall.", bouton = "Commencer" },
		{ voix = "t_vote", cible = "vote", titre = "Choisis le lieu", texte = "Clique sur une photo pour voter. Le lieu le plus demandé gagne." },
		{ voix = "t_quetes", cible = "quetes", titre = "Les tâches", texte = "Ouvre cette page pour voir tes objectifs et gagner des récompenses." },
		{ voix = "t_but", cible = "porte", titre = "Dans la maison", texte = "Tiens jusqu'à 0:00. S'il te touche, tu es pris. Marcher est presque silencieux ; courir [courir] fait du bruit." },
		{ voix = "t_bourse", cible = "bourse", biais = 40, titre = "Tes pièces", texte = "Gagne des pièces en tenant le plus longtemps possible, et en récoltant du butin." },
		{ voix = "t_depart", cible = "vote", biais = -32, doux = true, titre = "Le départ", texte = "La partie démarre à la fin du compte à rebours. Bonne chance !", bouton = "Compris" },
	},
	Touches = { -- { clavier, manette, téléphone }
		frapper = { "clic", "R2", "bouton lancer" }, courir = { "Maj", "stick gauche enfoncé", "bouton courir" }, emote = { "Maintiens B", "Croix bas", "Le bouton danse" }, saut = { "Espace x2", "A x2", "Saut x2" }, agir = { "E", "X", "Toucher" }, tenir = { "maintiens E", "maintiens X", "garde le doigt dessus" },
	},
	-- La carrière. Rangs : la réputation, c'est le butin volé en tout, plus ce que rapporte chaque action (Reputation) ; `pieces` est versé en y arrivant.
	Reputation = { victoire = 50, attrape = 40, intact = 25, relever = 25, liberation = 25 }, -- relever, liberation : l'ancienne cage ; les points gagnés avec elle restent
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
		{ nom = "Déménageur", texte = "Vole %d objets", raisons = { "trouvaille" }, paliers = { 25, 200, 800 }, icone = "piece" },
		{ nom = "Bande gagnante", texte = "Gagne %d parties", raisons = { "victoire" }, paliers = { 3, 15, 50 }, icone = "couronne" },
		{ nom = "Insaisissable", texte = "Tiens %d fois sans te faire prendre", raisons = { "intact" }, paliers = { 3, 15, 50 }, icone = "raton" },
		{ nom = "Batterie de cuisine", texte = "Touche le chasseur %d fois", raisons = { "lancer" }, paliers = { 5, 30, 100 }, icone = "casserole" },
		{ nom = "Curieux", texte = "Fouille %d tiroirs", raisons = { "tiroir" }, paliers = { 20, 100, 300 }, icone = "piece" },
		{ nom = "Gardien", texte = "Chasseur : attrape %d voleurs", raisons = { "attrape" }, paliers = { 5, 25, 80 }, icone = "cerf" },
		{ nom = "Tour du quartier", texte = "Lieux où tu as gagné : %d", raisons = { "lieu" }, paliers = { 1, 2, 3 }, icone = "ticket" },
		{ nom = "Même pas peur", texte = "Gagne %d parties en Cauchemar", raisons = { "cauchemar" }, paliers = { 2, 8, 25 }, icone = "boule" },
	},
	-- Le surnom de fin de partie : un par joueur, au meilleur de chaque ligne, dans l'ordre. `mot` : l'unité, écrite avec le compte.
	Surnoms = {
		{ nom = "Nez creux", raisons = { "gros" }, min = 2, mot = "gros coup" },
		{ nom = "Roi du butin", raisons = { "butin" }, min = 40, mot = "pièce" },
		{ nom = "Gardien féroce", raisons = { "attrape" }, min = 1, mot = "capture" },
		{ nom = "Main lourde", raisons = { "lancer" }, min = 2, mot = "coup" },
		{ nom = "Aimant à ennuis", raisons = { "recu" }, min = 2, mot = "ennui" },
		{ nom = "Vide-tiroirs", raisons = { "tiroir" }, min = 2, mot = "tiroir" },
		{ nom = "Courant d'air", raisons = { "intact" }, min = 1, mot = "nuit sans être pris" },
		{ nom = "Petites mains", raisons = { "butin" }, min = 1, mot = "pièce" },
	},
	SurnomDefaut = "Touriste",
	Hub = Vector3.new(0, 0, 135), -- le hall : la grande salle est quinze studs plus au sud (Hub.luau)
	-- Game Passes (Creator Hub > Monétisation > Passes) ; id 0 = pas encore créé, donc invendable.
	-- La roue du hall (demande du créateur, 27 décembre 2026) : un tour gratuit par heure, seulement devant elle. Très peu de pièces, sinon elle gâche le jeu. Elle ne se paie jamais.
	-- vocal : une clé pour ouvrir un salon où tout le monde a la voix ; retirée du tirage pour un compte sans voix.
	-- Trois anneaux, de l'extérieur au centre. Chaque part d'un anneau a la même chance : ce qu'on voit est vrai. « suivant » fait tourner l'anneau d'après ; `article` : un article qu'on n'a pas, de cette rareté au plus.
	Roue = { portee = 18, duree = 4.2, repos = 3600, -- secondes entre deux tours gratuits (demande du créateur, 28 décembre 2026)
		 anneaux = {
		{
			{ nom = "5 pièces", pieces = 5, dessin = "piece" },
			{ nom = "Chaussettes", stock = "chaussettes", dessin = "chaussettes" },
			{ nom = "Suivant", suivant = true },
			{ nom = "10 pièces", pieces = 10, dessin = "piece" },
			{ nom = "Boisson volée", stock = "energie", dessin = "energie" },
			{ nom = "15 pièces", pieces = 15, dessin = "piece" },
			{ nom = "Suivant", suivant = true },
			{ nom = "Un tour de plus", encore = true, dessin = "ressort" },
		},
		{
			{ nom = "Suivant", suivant = true },
			{ nom = "Flacon de sels", stock = "crochet", dessin = "crochet" },
			{ nom = "30 pièces", pieces = 30, dessin = "piece" },
			{ nom = "Article commun", article = 1, dessin = "cadeau" },
			{ nom = "Salon vocal", vocal = true, dessin = "micro" },
			{ nom = "Café noir", stock = "cafe", dessin = "cafe" },
		},
		{ { nom = "Gros lot", article = 3, dessin = "cadeau" } },
	} },
	-- Le groupe Roblox du jeu : son numéro (dans l'adresse de sa page). Ses membres ont la tenue Sarcelle. À 0, elle n'est montrée nulle part.
	Groupe = 0,
	Passes = {
		vip = { id = 0, nom = "Passe VIP", effet = "Pièces gagnées x2, pour toujours" },
		fourrures = { id = 0, nom = "Garde-robe", effet = "Cerf des braises et Poussière d'étoiles" },
		chasseur = { id = 0, nom = "Chance de chasseur x2", effet = "Le tirage penche vers toi, à chaque partie" },
		collection = { id = 0, nom = "Pack Collectionneur", effet = "Titre Maître du butin et titre Cauchemar des bois" },
	},
	-- Developer Products (Creator Hub > Monétisation > Produits) ; id 0 = pas encore créé.
	Packs = {
		{ id = 0, pieces = 500, nom = "Petit sac de pièces" },
		{ id = 0, pieces = 1500, nom = "Coffre de pièces" },
		{ id = 0, pieces = 5000, nom = "Montagne de pièces" },
		-- Rôle et pouvoirs : ajoutés à la réserve du joueur (les mêmes s'achètent aussi en pièces, pour rester juste).
		{ id = 0, stock = { ticket = 1 }, nom = "Être le chasseur", effet = "Tu es le chasseur à la prochaine partie" },
	},
}
-- Les chasseurs sculptés (modeles/monstres), envoyés sur Roblox par l'action GitHub « Envoyer les modèles 3D » : elle affiche les lignes à recopier ici.
-- À 0, le corps en cubes reste. Les « cerf_… » sont les skins de la boutique.
function CONFIG.aplatir(p, cle) -- un modèle à relief devient un modèle à simple image de couleur (ReliefPBR). Lire `ColorMap` est interdit aux scripts, pas `ColorMapContent`
	local relief = not CONFIG.ReliefPBR and p:FindFirstChildOfClass("SurfaceAppearance")
	if relief and CONFIG.Relief and p.Name:sub(1, 3) ~= "Rep" then -- mis de côté pour le client (EFFETS.relief), qui le pose seulement s'il se charge
		local RS = game:GetService("ReplicatedStorage")
		local boite = RS:FindFirstChild("Reliefs") or Instance.new("Folder")
		boite.Name, boite.Parent = "Reliefs", RS
		cle = (cle or "") .. p.Name
		local r = boite:FindFirstChild(cle) or relief:Clone()
		r.Name, r.Parent = cle, boite
		p:SetAttribute("Relief", cle)
		p:AddTag("Relief")
	end
	local ok, image = pcall(function()
		return relief and relief.ColorMapContent.Uri
	end)
	if ok and image and image ~= "" then
		p.TextureID = image
		relief:Destroy()
	end
end
CONFIG.Meubles3D = 109603188784439 -- le lot de meubles et de murs du manoir (modeles/meubles/meubles.glb), envoyé par la même action (« meubles »). À 0, ou s'il ne charge pas, les meubles en cubes restent.
CONFIG.Props3D = 71642237415430 -- les objets du hub, du château et des Backrooms (modeles/props/props.glb), envoyés de la même façon (« props »). À 0, les cubes restent.
CONFIG.Facades3D = 139212538136808 -- l'extérieur du manoir et du château : fenêtres, portique, portail, grille (modeles/facades/facades.glb, « facades » dans « Envoyer les modèles 3D »). À 0, les anciennes façades
CONFIG.Chateau3D = 76848518643349 -- pierres taillées, damas, soubassements, piliers, croisées d'ogives, sols et tapis du château (modeles/chateau/chateau.glb, « chateau »), faits par outils/meubles/chateau.py. À 0, l'ancien habillage reste.
CONFIG.Manoir3D = 111372927001565 -- papiers, boiseries, tapis à rosaces, poteaux, balustres, canapé vert, appliques (modeles/manoir/manoir.glb, « manoir »), faits par outils/meubles/manoir.py. À 0, l'ancien habillage reste.
CONFIG.Dehors3D = 111451073442900 -- la cour et le sous-sol de chaque lieu (modeles/dehors/dehors.glb, « dehors »), faits par outils/meubles/dehors.py. À 0, ils restent presque vides.
CONFIG.Cadres3D = 90322036786653 -- les cadres dorés des tableaux (modeles/cadres/cadres.glb, « cadres »), faits par outils/meubles/cadres.py. À 0, de simples plaques.
CONFIG.Piece3D = 106265125941645 -- la pièce d'or (modeles/piece/piece.glb, « piece »), faite par outils/icones.py. À 0, deux cylindres.
CONFIG.Signature3D = 74875829378313 -- bancs, comptoir, autel, postes de bureau, lampes et livres des grandes salles (modeles/signature/signature.glb, « signature »), faits par outils/meubles/signature.py. À 0, ces salles gardent leurs meubles d'avant.
-- Le clic du chasseur, en studs et en secondes : à quelle distance il peut le tenter, à quelle distance le serveur l'accepte (le réseau), et le temps entre deux.
CONFIG.Capture = { client = 10, serveur = 12, repos = 0.65 }
CONFIG.Trouvailles3D = 90461675655988 -- billets, cassette, portefeuille, montre, coffret (modeles/trouvailles/trouvailles.glb, « trouvailles »), faits par outils/meubles/trouvailles.py. À 0, des boîtes.
CONFIG.Donjon3D = 93794868758469 -- passages bas, donjon du château, armes (modeles/donjon, « donjon »), faits par outils/meubles/donjon.py. À 0, des blocs.
CONFIG.Decor3D = 114661044647225 -- la suite, faite par nos scripts (modeles/decor/decor.glb, « decor ») : cuisine, tables, château, bureaux, camionnettes. À 0, les cubes restent.
CONFIG.UsureVestiaire = 0 -- l'image d'usure des costumes (vestiaire_usure.png, 119739335148483) : coupée pour la même raison que PoilRatons. À 0, les couleurs sont unies.
CONFIG.Vestiaire = { -- écrit par outils/sculpture/vestiaire.py : { membre, couleur, matière, signe }, dans l'ordre des pièces du lot « vestiaire »
	bonnet = { { "Head", 0x2F4C86, "Fabric" }, { "Head", 0x3B5D9E, "Fabric" }, { "Head", 0xD9D3C4, "Fabric" } },
	casserole = { { "Head", 0x9A9EA4, "Metal" }, { "Head", 0x2A2A30, "Fabric" }, { "Head", 0x5A4634, "Leather" } },
	chapeau_fete = { { "Head", 0xC23440, "Fabric" }, { "Head", 0x3E74B8, "Fabric" }, { "Head", 0xE0B23C, "Fabric" }, { "Head", 0xE8DFCB, "Fabric" }, { "Head", 0x8A6A4A, "Fabric" } },
	chapeau_haut = { { "Head", 0x211F26, "Fabric" }, { "Head", 0x6A4A94, "Fabric" }, { "Head", 0xC8963A, "Metal" } },
	couronne = { { "Head", 0xD2A03A, "Metal" }, { "Head", 0x7A1C2C, "Fabric" }, { "Head", 0x2C6FB0, "Glass" }, { "Head", 0xB02838, "Glass" } },
	couvercle = { { "Head", 0x868A8E, "Metal" }, { "Head", 0x3A3C42, "Metal" } },
	tete_banane = { { "Head", 0xD8AE34, "Fabric" }, { "Head", 0xEADCAE, "Fabric" }, { "Head", 0x5A4022, "Fabric" } },
	tete_beignet = { { "Head", 0xB9803F, "Fabric" }, { "Head", 0xC95C8C, "Fabric" }, { "Head", 0xE8D8A0, "Fabric" }, { "Head", 0x4C8EC0, "Fabric" }, { "Head", 0x6FAF5A, "Fabric" }, { "Head", 0xE0A040, "Fabric" } },
	tete_bois = { { "Head", 0x8A2430, "Fabric" }, { "Head", 0x7A5236, "Fabric" }, { "Head", 0xC8963A, "Metal" }, { "Head", 0xB22A2C, "Fabric" } },
	tete_canard = { { "Head", 0xD9AE2E, "SmoothPlastic" }, { "Head", 0xC8682A, "SmoothPlastic" }, { "Head", 0x1E1C22, "SmoothPlastic" }, { "Head", 0xDCE2E6, "Fabric" }, { "Head", 0xF2F0E8, "SmoothPlastic" } },
	tete_carton = { { "Head", 0xA8804F, "Fabric" }, { "Head", 0x8A663C, "Fabric" }, { "Head", 0xC9B488, "SmoothPlastic" }, { "Head", 0x4A3826, "Fabric" } },
	tete_casquette = { { "Head", 0x9C2A30, "Fabric" }, { "Head", 0x7A1E26, "Fabric" }, { "Head", 0xCFA544, "Metal" }, { "Head", 0xE2DCCB, "Fabric" } },
	tete_casse = { { "Head", 0x232127, "Fabric" }, { "Head", 0x2F2C34, "Fabric" }, { "Head", 0x8A2E28, "Fabric" }, { "Head", 0x56585E, "Metal" }, { "Head", 0xE8DCA8, "Glass" } },
	tete_voleur = { { "Head", 0x5C5862, "Fabric" }, { "Head", 0x201E24, "Fabric" }, { "Head", 0xA83030, "Fabric" } },
	tete_explorateur = { { "Head", 0x7A5A38, "Leather" }, { "Head", 0xB89C6A, "Fabric" }, { "Head", 0x4A3422, "Leather" }, { "Head", 0x9A7A50, "Fabric" } },
	tete_grenouille = { { "Head", 0x5C8A3C, "Fabric" }, { "Head", 0x9CB866, "Fabric" }, { "Head", 0x1E1C22, "SmoothPlastic" }, { "Head", 0xE6E2D2, "SmoothPlastic" }, { "Head", 0xB06A5C, "Fabric" } },
	tete_helice = { { "Head", 0xB23238, "Fabric" }, { "Head", 0xD0A23A, "Fabric" }, { "Head", 0x2F62A6, "Fabric" }, { "Head", 0x3F8A54, "Fabric" }, { "Head", 0x62646A, "Metal" } },
	tete_magicien = { { "Head", 0x34306C, "Fabric" }, { "Head", 0xC79C40, "Metal" }, { "Head", 0x4A8AB8, "Glass" } },
	tete_marmite = { { "Head", 0x8E2A28, "SmoothPlastic" }, { "Head", 0xD9D2C2, "SmoothPlastic" }, { "Head", 0x1E1C22, "Metal" }, { "Head", 0x9A9EA4, "Metal" } },
	tete_noel = { { "Head", 0xA02A2C, "Fabric" }, { "Head", 0xDDD6C8, "Fabric" } },
	tete_nuit = { { "Head", 0x4A6A9C, "Fabric" }, { "Head", 0xC9CCD2, "Fabric" }, { "Head", 0xDDD6C8, "Fabric" }, { "Head", 0xC79C40, "Fabric" } },
	tete_viking = { { "Head", 0x6E7078, "Metal" }, { "Head", 0x8A6A36, "Metal" }, { "Head", 0xCDBE9E, "Fabric" }, { "Head", 0x4A3A2A, "Fabric" } },
	lunettes = { { "Head", 0x18171C, "SmoothPlastic" }, { "Head", 0x0E1016, "Glass" }, { "Head", 0xB8BCC4, "Metal" }, { "Head", 0xE6E6EA, "SmoothPlastic" } },
	tenue_prison = { { "UpperTorso", 0x24222A, "Fabric" }, { "UpperTorso", 0xC9C4B8, "Fabric" }, { "LowerTorso", 0x24222A, "Fabric" }, { "LowerTorso", 0xC9C4B8, "Fabric" }, { "RightUpperArm", 0x24222A, "Fabric" }, { "RightUpperArm", 0xC9C4B8, "Fabric" }, { "LeftUpperArm", 0x24222A, "Fabric" }, { "LeftUpperArm", 0xC9C4B8, "Fabric" }, { "RightLowerArm", 0x24222A, "Fabric" }, { "RightLowerArm", 0xC9C4B8, "Fabric" }, { "LeftLowerArm", 0x24222A, "Fabric" }, { "LeftLowerArm", 0xC9C4B8, "Fabric" }, { "RightUpperLeg", 0xC9C4B8, "Fabric" }, { "RightUpperLeg", 0x24222A, "Fabric" }, { "LeftUpperLeg", 0xC9C4B8, "Fabric" }, { "LeftUpperLeg", 0x24222A, "Fabric" }, { "RightLowerLeg", 0xC9C4B8, "Fabric" }, { "RightLowerLeg", 0x24222A, "Fabric" }, { "LeftLowerLeg", 0xC9C4B8, "Fabric" }, { "LeftLowerLeg", 0x24222A, "Fabric" }, { "UpperTorso", 0xE4DFD0, "Fabric" }, { "UpperTorso", 0x1E1C22, "Fabric" }, { "RightLowerLeg", 0x4A4C52, "Metal" } },
	tenue_boss = { { "UpperTorso", 0x23253A, "Fabric" }, { "UpperTorso", 0x181A28, "SmoothPlastic" }, { "UpperTorso", 0xD9D6CE, "Fabric" }, { "LowerTorso", 0x1B1D2E, "Fabric" }, { "LowerTorso", 0x23253A, "Fabric" }, { "RightUpperArm", 0x23253A, "Fabric" }, { "LeftUpperArm", 0x23253A, "Fabric" }, { "RightLowerArm", 0x23253A, "Fabric" }, { "LeftLowerArm", 0x23253A, "Fabric" }, { "RightLowerArm", 0xD9D6CE, "Fabric" }, { "LeftLowerArm", 0xD9D6CE, "Fabric" }, { "RightUpperLeg", 0x1B1D2E, "Fabric" }, { "LeftUpperLeg", 0x1B1D2E, "Fabric" }, { "RightLowerLeg", 0x1B1D2E, "Fabric" }, { "RightLowerLeg", 0x15131A, "Leather" }, { "LeftLowerLeg", 0x1B1D2E, "Fabric" }, { "LeftLowerLeg", 0x15131A, "Leather" }, { "RightFoot", 0x15131A, "Leather" }, { "LeftFoot", 0x15131A, "Leather" }, { "UpperTorso", 0x9A2028, "Fabric" }, { "UpperTorso", 0xC8963A, "Metal" } },
	tenue_explorateur = { { "UpperTorso", 0x4C4632, "Fabric" }, { "UpperTorso", 0x6E6046, "Fabric" }, { "LowerTorso", 0x37322A, "Fabric" }, { "LowerTorso", 0x4C4632, "Fabric" }, { "RightUpperArm", 0x4C4632, "Fabric" }, { "LeftUpperArm", 0x4C4632, "Fabric" }, { "RightLowerArm", 0x4C4632, "Fabric" }, { "LeftLowerArm", 0x4C4632, "Fabric" }, { "RightLowerArm", 0x6E6046, "Fabric" }, { "LeftLowerArm", 0x6E6046, "Fabric" }, { "RightUpperLeg", 0x37322A, "Fabric" }, { "LeftUpperLeg", 0x37322A, "Fabric" }, { "RightLowerLeg", 0x37322A, "Fabric" }, { "RightLowerLeg", 0x4A2F1C, "Leather" }, { "LeftLowerLeg", 0x37322A, "Fabric" }, { "LeftLowerLeg", 0x4A2F1C, "Leather" }, { "RightFoot", 0x4A2F1C, "Leather" }, { "LeftFoot", 0x4A2F1C, "Leather" }, { "RightLowerLeg", 0x7A5A38, "Leather" }, { "LeftLowerLeg", 0x7A5A38, "Leather" }, { "UpperTorso", 0x4A2F1C, "Leather" }, { "UpperTorso", 0xA07A3A, "Metal" }, { "LowerTorso", 0x4A2F1C, "Leather" }, { "UpperTorso", 0x8A5A3A, "Fabric" }, { "LeftUpperLeg", 0x7A6A48, "Fabric" } },
	tenue_noel = { { "UpperTorso", 0x9A2628, "Fabric" }, { "LowerTorso", 0x9A2628, "Fabric" }, { "RightUpperArm", 0x9A2628, "Fabric" }, { "LeftUpperArm", 0x9A2628, "Fabric" }, { "RightLowerArm", 0x9A2628, "Fabric" }, { "LeftLowerArm", 0x9A2628, "Fabric" }, { "RightLowerArm", 0xDDD6C8, "Fabric" }, { "LeftLowerArm", 0xDDD6C8, "Fabric" }, { "RightUpperLeg", 0x9A2628, "Fabric" }, { "LeftUpperLeg", 0x9A2628, "Fabric" }, { "RightLowerLeg", 0x9A2628, "Fabric" }, { "RightLowerLeg", 0x1D1A1E, "Leather" }, { "LeftLowerLeg", 0x9A2628, "Fabric" }, { "LeftLowerLeg", 0x1D1A1E, "Leather" }, { "RightFoot", 0x1D1A1E, "Leather" }, { "LeftFoot", 0x1D1A1E, "Leather" }, { "RightLowerLeg", 0xDDD6C8, "Fabric" }, { "LeftLowerLeg", 0xDDD6C8, "Fabric" }, { "UpperTorso", 0xDDD6C8, "Fabric" }, { "LowerTorso", 0xDDD6C8, "Fabric" }, { "UpperTorso", 0x1D1A1E, "Leather" }, { "UpperTorso", 0xC8963A, "Metal" } },
	tenue_eboueur = { { "UpperTorso", 0xC9B428, "Fabric" }, { "UpperTorso", 0xB4B6B2, "SmoothPlastic" }, { "UpperTorso", 0x3A3A40, "Metal" }, { "UpperTorso", 0xE4DFD0, "Fabric" }, { "Head", 0xCDA62C, "SmoothPlastic", "C" } },
	cou_rouge = { { "UpperTorso", 0xA02A30, "Fabric" }, { "UpperTorso", 0x741C24, "Fabric" }, { "UpperTorso", 0xD6CEC0, "Fabric" } },
	cou_bleu = { { "UpperTorso", 0x35609A, "Fabric" }, { "UpperTorso", 0x24446F, "Fabric" }, { "UpperTorso", 0xD6CEC0, "Fabric" } },
	dos_heros = { { "UpperTorso", 0x7E1F2A, "Fabric" }, { "UpperTorso", 0xB98E3C, "Metal" }, { "UpperTorso", 0xC29A4A, "Fabric" } },
	dos_roi = { { "UpperTorso", 0x74242A, "Fabric" }, { "UpperTorso", 0x22304E, "Fabric" }, { "UpperTorso", 0xB8924C, "Fabric" }, { "UpperTorso", 0xD3C6A6, "Fabric" }, { "UpperTorso", 0xA58458, "Wood" }, { "UpperTorso", 0x8A8C92, "Metal" } },
	dos_fusee = { { "UpperTorso", 0xA22A2A, "SmoothPlastic", "D" }, { "UpperTorso", 0x8E9298, "Metal", "D" }, { "UpperTorso", 0x232127, "Leather", "D" }, { "UpperTorso", 0xE0D6BC, "SmoothPlastic", "D" }, { "UpperTorso", 0x232127, "Leather" }, { "UpperTorso", 0xC8963A, "Metal" } },
	pelage_nuit = { { "Head", 0xAEB6D0, "Fabric", "C" }, { "UpperTorso", 0x1E1E3A, "Fabric" }, { "UpperTorso", 0x5A5490, "Fabric" }, { "UpperTorso", 0xC4CAD8, "Metal" } },
	pelage_miel = { { "Head", 0xC98A1E, "SmoothPlastic", "C" }, { "Head", 0xE8B84A, "SmoothPlastic", "C" }, { "Head", 0xD9A42C, "Fabric", "C" }, { "Head", 0x1E1C22, "Fabric", "C" }, { "Head", 0xDFE6EA, "Glass", "C" }, { "UpperTorso", 0xD0902A, "SmoothPlastic" }, { "UpperTorso", 0x8A5316, "SmoothPlastic" }, { "UpperTorso", 0xEDBE58, "SmoothPlastic" }, { "RightUpperArm", 0xC98A1E, "SmoothPlastic" }, { "LeftUpperArm", 0xC98A1E, "SmoothPlastic" } },
	pelage_rose = { { "Head", 0xC23A72, "SmoothPlastic", "C" }, { "Head", 0xE8DCE0, "SmoothPlastic", "C" }, { "Head", 0xE6E0D8, "SmoothPlastic", "C" }, { "UpperTorso", 0xB02E64, "Fabric" }, { "RightUpperArm", 0xE8DCE0, "Fabric" }, { "LeftUpperArm", 0xE8DCE0, "Fabric" }, { "RightLowerArm", 0xE8DCE0, "Fabric" }, { "LeftLowerArm", 0xE8DCE0, "Fabric" }, { "RightUpperLeg", 0xE8DCE0, "Fabric" }, { "LeftUpperLeg", 0xE8DCE0, "Fabric" }, { "RightLowerLeg", 0xE8DCE0, "Fabric" }, { "LeftLowerLeg", 0xE8DCE0, "Fabric" } },
	pelage_toxique = { { "Head", 0x2E332C, "Leather" }, { "Head", 0xB89C28, "Metal" }, { "Head", 0x8CC83C, "Glass" }, { "Head", 0x4A4E46, "Metal" }, { "Head", 0x1E1C22, "Fabric" }, { "Head", 0x8FE03A, "Neon", "C" }, { "UpperTorso", 0x8FE03A, "Neon" }, { "RightUpperArm", 0x8FE03A, "Neon" }, { "LeftUpperArm", 0x8FE03A, "Neon" }, { "RightLowerArm", 0xB89C28, "Metal" }, { "LeftLowerArm", 0xB89C28, "Metal" } },
	pelage_or = { { "Head", 0xC9973A, "Metal", "C" }, { "Head", 0x274A86, "Fabric", "C" }, { "Head", 0x9A2A28, "Glass", "C" }, { "UpperTorso", 0xC9973A, "Metal" }, { "UpperTorso", 0x2A6E78, "SmoothPlastic" }, { "UpperTorso", 0x274A86, "SmoothPlastic" }, { "UpperTorso", 0x8E2A2A, "SmoothPlastic" }, { "UpperTorso", 0x9A2430, "Glass" }, { "RightUpperArm", 0xC9973A, "Metal" }, { "RightLowerArm", 0x274A86, "SmoothPlastic" }, { "LeftUpperArm", 0xC9973A, "Metal" }, { "LeftLowerArm", 0x274A86, "SmoothPlastic" }, { "RightLowerArm", 0xC9973A, "Metal" }, { "LeftLowerArm", 0xC9973A, "Metal" }, { "LowerTorso", 0xC9973A, "Metal" }, { "LowerTorso", 0x274A86, "Fabric" } },
	pelage_galaxie = { { "Head", 0xC69A78, "SmoothPlastic", "C" }, { "Head", 0x8A5AA8, "SmoothPlastic", "C" }, { "Head", 0x6E9AC0, "SmoothPlastic", "C" }, { "Head", 0x6A8EC4, "SmoothPlastic", "C" }, { "Head", 0xC9CCD6, "SmoothPlastic", "C" }, { "Head", 0xF0E6B8, "Neon", "C" }, { "UpperTorso", 0xF2ECD0, "Neon" }, { "UpperTorso", 0x8FD0F0, "Neon" }, { "UpperTorso", 0xE09AD8, "Neon" }, { "UpperTorso", 0x5A3AA0, "SmoothPlastic" }, { "UpperTorso", 0xB65CC0, "SmoothPlastic" }, { "RightUpperLeg", 0xF2ECD0, "Neon" }, { "LeftUpperLeg", 0xF2ECD0, "Neon" }, { "RightUpperArm", 0xF2ECD0, "Neon" }, { "LeftUpperArm", 0xF2ECD0, "Neon" } },
	pelage_diamant = { { "Head", 0x8CC8E8, "Glass", "C" }, { "Head", 0xCDEBF6, "Glass", "C" }, { "RightUpperArm", 0x8CC8E8, "Glass" }, { "RightUpperArm", 0xCDEBF6, "Glass" }, { "RightUpperLeg", 0xCDEBF6, "Glass" }, { "LeftUpperArm", 0x8CC8E8, "Glass" }, { "LeftUpperArm", 0xCDEBF6, "Glass" }, { "LeftUpperLeg", 0xCDEBF6, "Glass" }, { "UpperTorso", 0x8CC8E8, "Glass" }, { "UpperTorso", 0xCDEBF6, "Glass" }, { "UpperTorso", 0xAEB6C0, "Metal" }, { "UpperTorso", 0x4C9CD0, "Glass" } },
	pelage_flamme = { { "Head", 0xB8301A, "Neon", "C" }, { "Head", 0xE0701E, "Neon", "C" }, { "Head", 0xF2B63A, "Neon", "C" }, { "UpperTorso", 0xB8301A, "Neon" }, { "UpperTorso", 0xE0701E, "Neon" }, { "UpperTorso", 0xF2B63A, "Neon" }, { "RightUpperArm", 0xE0701E, "Neon" }, { "RightUpperArm", 0xB8301A, "Neon" }, { "RightUpperArm", 0xF2B63A, "Neon" }, { "LeftUpperArm", 0xE0701E, "Neon" }, { "LeftUpperArm", 0xB8301A, "Neon" }, { "LeftUpperArm", 0xF2B63A, "Neon" }, { "UpperTorso", 0xE8802A, "Neon" }, { "RightUpperLeg", 0xE8802A, "Neon" }, { "LeftUpperLeg", 0xE8802A, "Neon" } },
	pelage_roi = { { "Head", 0xC9973A, "Metal", "C" }, { "Head", 0x5E1626, "Fabric", "C" }, { "Head", 0xDDD6C8, "Fabric", "C" }, { "Head", 0x9A2430, "Glass", "C" }, { "Head", 0x2C6FB0, "Glass", "C" }, { "Head", 0x3E78C0, "Glass", "C" }, { "UpperTorso", 0xDDD6C8, "Fabric" }, { "UpperTorso", 0x1E1C22, "Fabric" }, { "UpperTorso", 0xC9973A, "Metal" }, { "UpperTorso", 0x9A2430, "Glass" }, { "RightLowerArm", 0xC9973A, "Metal" }, { "LeftLowerArm", 0xC9973A, "Metal" } },
	pelage_lune = { { "Head", 0xE6DDB0, "Neon" }, { "Head", 0x8E94B0, "Fabric" }, { "UpperTorso", 0xA4ABC6, "SmoothPlastic" }, { "UpperTorso", 0x767E9E, "SmoothPlastic" }, { "RightUpperArm", 0xA4ABC6, "SmoothPlastic" }, { "RightUpperArm", 0x767E9E, "SmoothPlastic" }, { "LeftUpperArm", 0xA4ABC6, "SmoothPlastic" }, { "LeftUpperArm", 0x767E9E, "SmoothPlastic" } },
	pelage_dechet = { { "UpperTorso", 0xB58E22, "Metal" }, { "UpperTorso", 0x25242A, "SmoothPlastic" }, { "UpperTorso", 0x6E4A2A, "CorrodedMetal" }, { "UpperTorso", 0xD9B52C, "SmoothPlastic" }, { "UpperTorso", 0x7FAE2E, "SmoothPlastic" }, { "UpperTorso", 0x25242A, "Leather" }, { "Head", 0x7FAE2E, "SmoothPlastic", "C" }, { "Head", 0xC6C2B4, "SmoothPlastic", "C" } },
	pelage_ombre = { { "Head", 0x24212E, "Fabric", "C" }, { "Head", 0x5C4A84, "Fabric", "C" }, { "Head", 0x131118, "Fabric" }, { "Head", 0xD6CFF0, "Neon" }, { "UpperTorso", 0x24212E, "Fabric" }, { "UpperTorso", 0x7A62B0, "Glass" }, { "UpperTorso", 0x8A8C9A, "Metal" } },
	pelage_epice = { { "Head", 0xE2DACB, "SmoothPlastic", "C" }, { "Head", 0x8A5228, "Fabric", "C" }, { "Head", 0xA0662F, "Fabric", "C" }, { "Head", 0xB03038, "SmoothPlastic", "C" }, { "Head", 0x4E8E4A, "SmoothPlastic", "C" }, { "Head", 0xC79A34, "SmoothPlastic", "C" }, { "Head", 0xE0B040, "Neon", "C" }, { "RightLowerArm", 0xE2DACB, "SmoothPlastic" }, { "LeftLowerArm", 0xE2DACB, "SmoothPlastic" }, { "RightLowerLeg", 0xE2DACB, "SmoothPlastic" }, { "LeftLowerLeg", 0xE2DACB, "SmoothPlastic" }, { "UpperTorso", 0xE2DACB, "SmoothPlastic" }, { "UpperTorso", 0xB03038, "SmoothPlastic" }, { "UpperTorso", 0x4E8E4A, "SmoothPlastic" }, { "UpperTorso", 0xC79A34, "SmoothPlastic" }, { "UpperTorso", 0xA02E34, "Fabric" } },
	pelage_ecureuil = { { "Head", 0x6E4A2A, "Fabric", "C" }, { "Head", 0xC08A4E, "Fabric", "C" }, { "Head", 0xD9C29A, "Fabric" }, { "Head", 0xE8E2D0, "SmoothPlastic" }, { "LeftHand", 0x7A5230, "Fabric" }, { "UpperTorso", 0x9A6A34, "Fabric" }, { "UpperTorso", 0x5E3E22, "Fabric" }, { "LowerTorso", 0x9A4A20, "Fabric" }, { "LowerTorso", 0xC88A4E, "Fabric" } },
	pelage_renard = { { "Head", 0xC4581E, "Fabric", "C" }, { "Head", 0x2A2024, "Fabric", "C" }, { "Head", 0xD9CDBA, "Fabric", "C" }, { "Head", 0xD9CDBA, "Fabric" }, { "UpperTorso", 0x2F5A42, "Fabric" }, { "UpperTorso", 0xB8955A, "Fabric" }, { "LowerTorso", 0xC4581E, "Fabric" }, { "LowerTorso", 0xD9CDBA, "Fabric" } },
	pelage_panda = { { "Head", 0xDCD0BC, "Fabric" }, { "Head", 0x35201E, "Fabric" }, { "UpperTorso", 0x35201E, "Fabric" }, { "UpperTorso", 0x6A8A3C, "Fabric" }, { "UpperTorso", 0x8CA852, "Fabric" }, { "UpperTorso", 0x8A7348, "Leather" } },
	pelage_neon = { { "Head", 0xE04A9C, "Neon", "C" }, { "Head", 0x46C8DC, "Neon", "C" }, { "Head", 0x22212C, "SmoothPlastic" }, { "Head", 0x3A3A48, "Metal" }, { "Head", 0x46C8DC, "Neon" }, { "Head", 0xE04A9C, "Neon" }, { "UpperTorso", 0x46C8DC, "Neon" }, { "UpperTorso", 0xE04A9C, "Neon" }, { "RightUpperArm", 0xE04A9C, "Neon" }, { "RightUpperArm", 0x46C8DC, "Neon" }, { "RightLowerArm", 0xE04A9C, "Neon" }, { "RightLowerLeg", 0x46C8DC, "Neon" }, { "RightFoot", 0xE04A9C, "Neon" }, { "LeftUpperArm", 0xE04A9C, "Neon" }, { "LeftUpperArm", 0x46C8DC, "Neon" }, { "LeftLowerArm", 0xE04A9C, "Neon" }, { "LeftLowerLeg", 0x46C8DC, "Neon" }, { "LeftFoot", 0xE04A9C, "Neon" } },
}
CONFIG.PoilRatons = 0 -- l'image transparente du pelage (ratons_poil.png, 80370983856260) : coupée, Roblox ignore sa transparence et montre ses traits noirs et blancs. Ne pas la remettre telle quelle.
CONFIG.Modeles3D = {
	cerf = 73263056365136, bouffon = 136832583214928, creature = 126261018837223,
	cerf_cendre = 122784940388991, cerf_vert = 118256962392164, cerf_blanc = 102245935458349, cerf_noel = 124902007085606, cerf_hante = 126622352240186, cerf_demon = 119563487204740,
	bouffon_nuit = 88102872906654, bouffon_or = 94722147690212, armes = 90097682113036, survivant = 74679787126727, -- le corps des voleurs, puis ses matières (« survivant » les envoie toutes) ; tenue_* : les tenues à leur propre corps (tenues.py)
	tenue_voyou = 96047067757032, tenue_operateur = 94543841076217, tenue_feu = 91669652977948, tenue_peste = 130064719724420, tenue_rodeur = 106016438282660, pbr_feu_bleu = 75793608256730, pbr_rouille = 87774712346390, pbr_noir = 129631058141416, pbr_mousse = 82694385136316, pbr_bordeaux = 75733810269331, pbr_nuit = 91704846329343, pbr_ocre = 81440771286008, pbr_os = 109216626200962, pbr_cuir = 96554920419228, pbr_cendre = 130839644442812, pbr_sarcelle = 74763192667694, pbr_brun = 100429257661194,
	ratons = 0, vestiaire = 0, mains = 0, -- « ratons » : les corps des quatre classes, sans lui ils restent en cubes ; « mains » : les pattes du raton à la première personne, et la lampe
}
-- Les tableaux (modeles/tableaux), envoyés par la même action (« tableaux ») : { numéro à recopier, largeur sur hauteur, largeur en studs, plaque }. À 0, le mur reste nu.
-- Peintures du domaine public, jamais rognées (CREDITS.md). Roblox interdit la nudité, même peinte : deux d'entre elles portent des drapés ajoutés (outils/tableaux/draper.py). Les avis de recherche viennent de avis.py : tous les ratons se ressemblent, donc un seul visage.
CONFIG.Tableaux = {
	nuit = { 101163141843020, 1.263, 5.4, "Vincent van Gogh, 1889" },
	chasse = { 74180975585339, 1.216, 5.4, "Gustave Courbet, 1864" },
	dante = { 137602852446979, 0.7975, 4, "William Bouguereau, 1850" },
	stanczyk = { 116648271032245, 1.344, 5.4, "Jan Matejko, 1862" },
	chevalier = { 121863603479492, 1.6, 6.2, "Georges Rochegrosse, 1894" },
	avis_raton = { 136465054912831, 0.75 }, avis_cerf = { 140369616274032, 0.75 },
}
-- Ce qu'on accroche dans chaque lieu. Aux Backrooms, rien.
CONFIG.Murs = {
	manoir = { "nuit", "dante", "chasse", "avis_cerf" },
	chateau = { "stanczyk", "nuit", "chevalier" },
}
-- Les particules et les bruits fabriqués par outils/effets.py (modeles/effets), envoyés par la même action (« effets »). À 0 : les particules de Roblox, et le pas de botte d'avant.
CONFIG.Effets = { tir = 113505882498781, arc = 92597378724371, jet = 101077960548515, froisse = 129489650373625, fumee = 79641968872325, sang = 73481280965998, debris = 116872477236644, 
	tension = 9119560180, rupture = 9113542208, dechire = 9113835362, morsure = 9119559740, choc = 9113535051, sol = 9113470178, chute = 9113481839, contre = 9113518403, -- les mises à mort (ProSoundEffects)
	 sabot_bois1 = 125828338144309, sabot_bois2 = 125009956681404, sabot_bois3 = 98586901579468, sabot_pierre1 = 121853482756247, sabot_pierre2 = 135979176616671, machoire = 99052016794258, hurle = 83644551969475, rire = 123367297309394, souffle = 132968887017573, berceuse = 102434961049318 }
-- La voix des chasseurs (modeles/effets/voix_*.ogg, voix de synthèse, voir CREDITS.md) : `depart`, à toute la maison quand il se met en chasse ; `rire`, après une prise ; `fin`, soufflé à l'oreille de celui qu'il vient de prendre ; les autres, de temps en temps, à la place d'une phrase écrite.
CONFIG.Paroles = {
	cerf = { depart = 0, rire = 123367297309394, fin = 72078486415117, 123683933399831, 125106306509419 },
	bouffon = { depart = 0, rire = 80627666026110, fin = 116011865219032, 99929849712938, 83539494207914 },
	creature = { depart = 124035459650927, rire = 71538982154470, fin = 76887047006822, 124035459650927, 97700560055425 },
}
-- Les dialogues, en anglais pour tout le monde (les voix françaises ont été retirées : demande du créateur) : une bande par personnage (modeles/effets/dit_*.ogg, table écrite par outils/voix.py) ; { début, durée } de chaque réplique. À 0, silence.
CONFIG.Dits = {
	bouffon_en = { id = 124343127166402, vision = { { 0.15, 2.22 }, { 2.97, 2.99 }, { 6.55, 3.13 } }, vu = { { 10.28, 2.7 }, { 13.58, 1.23 }, { 15.41, 1.06 } }, perdu = { { 17.07, 3.12 }, { 20.79, 2.78 }, { 24.16, 4.09 } }, rode = { { 28.86, 2.31 }, { 31.77, 2.88 }, { 35.25, 3.36 }, { 39.21, 3.24 }, { 43.05, 4.36 }, { 48.01, 4.36 } }, fin = { { 52.97, 2.41 } } },
	cerf_en = { id = 108820762287978, vision = { { 0.15, 2.55 }, { 3.3, 3.62 }, { 7.52, 2.25 } }, vu = { { 10.37, 1.74 }, { 12.71, 3.06 }, { 16.36, 1.74 } }, perdu = { { 18.71, 1.84 }, { 21.15, 1.64 }, { 23.39, 3.03 } }, rode = { { 27.02, 2.56 }, { 30.18, 2.34 }, { 33.12, 2.22 }, { 35.94, 3.39 }, { 39.93, 2.13 }, { 42.66, 2.28 } }, fin = { { 45.55, 3.07 } } },
	copain1_en = { id = 135036736860747, debut = { { 0.15, 2.63 } }, vision = { { 3.38, 4.4 }, { 8.38, 2.38 } }, vu = { { 11.35, 1.14 }, { 13.09, 1.83 }, { 15.52, 0.96 } }, seme = { { 17.08, 2.32 }, { 20, 3.76 } }, pres = { { 24.36, 1.5 }, { 26.46, 1.04 } }, pris = { { 28.1, 0.98 }, { 29.69, 2.13 } }, releve = { { 32.42, 1.31 }, { 34.33, 1.18 } }, fin = { { 36.11, 1.49 } }, craque = { { 38.2, 3.31 } }, air = { { 42.12, 2.02 } }, usee = { { 44.74, 2.98 } }, butin = { { 48.32, 1.36 }, { 50.28, 0.88 } }, calme = { { 51.76, 1.65 }, { 54.01, 1.69 }, { 56.3, 1.29 }, { 58.19, 1.94 } } },
	copain2_en = { id = 74879611917704, debut = { { 0.15, 3.07 }, { 3.82, 1.74 } }, vision = { { 6.15, 2.1 }, { 8.85, 1.9 } }, vu = { { 11.36, 0.97 }, { 12.93, 0.9 }, { 14.43, 0.75 } }, seme = { { 15.78, 2.29 }, { 18.67, 3.05 } }, pres = { { 22.32, 3.2 }, { 26.12, 1.32 } }, pris = { { 28.04, 1.48 } }, releve = { { 30.12, 1.22 }, { 31.94, 0.96 } }, fin = { { 33.5, 2.56 } }, craque = { { 36.66, 3.09 } }, air = { { 40.35, 1.61 } }, usee = { { 42.57, 3.09 } }, butin = { { 46.26, 1.26 }, { 48.11, 0.76 } }, calme = { { 49.48, 1.48 }, { 51.55, 1.48 }, { 53.63, 1.07 } } },
	creature_en = { id = 115131827739107, vision = { { 0.15, 4.4 }, { 5.15, 2.9 }, { 8.65, 2.32 } }, vu = { { 11.57, 3.32 }, { 15.48, 3.14 }, { 19.22, 3.16 } }, perdu = { { 22.98, 1.97 }, { 25.55, 2.9 }, { 29.06, 3.88 } }, rode = { { 33.53, 2.79 }, { 36.92, 2.72 }, { 40.25, 2.2 }, { 43.05, 2.21 }, { 45.85, 2.54 }, { 48.99, 2.7 } }, fin = { { 52.29, 4.65 } } },
	guide_en = { id = 97311148383694, t_bienvenue = { { 0.15, 5.27 } }, t_vote = { { 6.02, 3.53 } }, t_quetes = { { 10.14, 3.28 } }, t_but = { { 14.02, 3.05 } }, t_bourse = { { 22.16, 4.3 } }, t_depart = { { 27.07, 3.33 } }, commande = { { 30.99, 2.77 } }, longue = { { 34.37, 3.03 } }, panne = { { 38, 2.4 } }, oreilles = { { 41, 2.61 } }, videe = { { 44.21, 4.56 } }, presse = { { 49.38, 2.04 } } },
}
-- Le cri de chaque voleur, selon la voix tirée au sort à l'arrivée : { son, volume, vitesse } (ProSoundEffects). mort, quand il est pris ; peur, quand il voit le chasseur ou se relève.
-- Il vole et livre en silence.
CONFIG.Cris = {
	Carry = { mort = { 9125651408, 0.7, 1 }, peur = { 9125572450, 1.1, 1 } },
	Sneak = { mort = { 9114399183, 2.2, 1 }, peur = { 9114555843, 1.4, 1 } },
	Brain = { mort = { 9125652955, 0.8, 1 }, peur = { 9125572759, 1.5, 1 } },
	Chaos = { mort = { 9114399212, 2.4, 1 }, peur = { 9114399869, 1.2, 1 } },
}
-- Les matières des menus et du HUD (modeles/interface), envoyées par la même action (« interface »). À 0, une couleur unie.
CONFIG.Images = { papier = 78743406696893, kraft = 136722596935068, note = 117381885153465, surligneur = 116839044552492, rond = 101477926533196, trombone = 95063469242783, photo = 103796207724781,
	-- modeles/menus (« menus »), faites par outils/icones.py
	piece = 116713699747098, pile1 = 117221265052655, pile2 = 85430531256527, pile3 = 139791293139611, coffre1 = 127872299973450, coffre2 = 88091069746086, coffre3 = 119881139428871, liste = 132105021361238, rayons = 121398028000929, tete_cerf = 120066449345782, tete_bouffon = 124155570598925, tete_creature = 92997371286020, tete_survivant = 83034634968840, tete_clin = 128148500894726, tete_surprise = 71457447057375, tete_effroi = 84687836614166, tete_souffle = 122510570809123, tete_content = 122075707594133, tete_douleur = 97460944806947,
}
-- Les photos des lieux, pour le vote au hall : de vraies vues du jeu (outils/photos_lieux.py, envoyées avec « ui_lieu_manoir ui_lieu_chateau ui_lieu_backrooms »). À 0, un simple dégradé.
CONFIG.Photos = { manoir = 129512120241417, chateau = 79745842132054, backrooms = 98312036375246 }
-- Les illustrations des écrans de fin (modeles/ecrans), envoyées par la même action (« ecrans »). À 0, la scène en cubes reste.
CONFIG.Affiches = {
	victoire = 105855497601867,
	defaite_cerf = 75059669268144,
	defaite_bouffon = 90476384519764,
	defaite_creature = 126759709278566,
	elimine_cerf = 107370724516411,
	elimine_bouffon = 88546311458715,
	elimine_creature = 111157611827324,
}
---------------------------------------------------------------- Les corps à terre
local function T(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end
-- Prend les articulations d'un corps copié ; rend poser(place, pose, tête levée, mâchoire). Sert aux clients (UI.articuler) et au serveur, pour les morts.
function CONFIG.articuler(double)
	local racine, liens = double:FindFirstChild("HumanoidRootPart"), {}
	local function lier(a, b, avant, apres, cle)
		if a and b and a:IsDescendantOf(double) and b:IsDescendantOf(double) then
			liens[a], liens[b] = liens[a] or {}, liens[b] or {}
			table.insert(liens[a], { b, avant, apres, cle })
			table.insert(liens[b], { a, apres:Inverse(), avant:Inverse(), cle, true })
		end
	end
	local joints = {}
	for _, l in double:GetDescendants() do
		if l:IsA("AnimationConstraint") then
			if l.Attachment0 and l.Attachment1 then
				lier(l.Attachment0.Parent, l.Attachment1.Parent, l.Attachment0.CFrame, l.Attachment1.CFrame:Inverse(), l.Name)
			end
			table.insert(joints, l)
		elseif l:IsA("WeldConstraint") then
			if l.Part0 and l.Part1 then
				lier(l.Part0, l.Part1, l.Part0.CFrame:ToObjectSpace(l.Part1.CFrame), CFrame.identity)
			end
			table.insert(joints, l)
		elseif l:IsA("Weld") then
			lier(l.Part0, l.Part1, l:GetAttribute("Repos") or l.C0, l.C1:Inverse(), l.Name) -- mâchoire, oreilles, paupières : comme au repos
			table.insert(joints, l)
		end
	end
	for _, l in joints do
		l:Destroy()
	end
	local ordre, vu, file = {}, { [racine] = true }, { racine }
	while #file > 0 do
		local p = table.remove(file)
		for _, l in liens[p] or {} do
			if not vu[l[1]] then
				vu[l[1]] = true
				table.insert(ordre, { p, l[1], l[2], l[3], l[4], l[5] })
				table.insert(file, l[1])
			end
		end
	end
	return function(base, pose, leve, machoire)
		racine.CFrame = base
		for _, l in ordre do
			local t = pose[l[5] or ""]
			if l[5] == "Neck" then
				t = (t or CFrame.identity) * T(leve or 0)
			elseif l[5] == "Charniere" then
				t = T(-(machoire or 2))
			end
			l[2].CFrame = l[1].CFrame * l[3] * (t and (l[6] and t:Inverse() or t) or CFrame.identity) * l[4]
		end
	end
end

-- Comment reste un mort. Des poses étudiées, pas la physique : elle pliait les genoux à l'envers et tremblait.
local GISANTS = {
	-- Sur le dos, bien à plat : bras et jambes tournés sur eux-mêmes, pour que coudes et genoux plient au ras du sol.
	flanc = { T(90), 0.72, { Waist = T(0, 0, -5), Neck = T(-3, 40), LeftShoulder = T(0, 0, -116) * T(0, 90), LeftElbow = T(52), RightShoulder = T(0, 0, 38) * T(0, 90), RightElbow = T(30), LeftHip = T(0, 0, -7), LeftKnee = T(-3), RightHip = T(0, 0, 36) * T(0, -90), RightKnee = T(-68) } },
	cote = { T(90), 0.72, { Waist = T(0, 0, 7), Neck = T(-3, -46), LeftShoulder = T(0, 0, -70) * T(0, 90), LeftElbow = T(58), RightShoulder = T(0, 0, 148) * T(0, -90), RightElbow = T(26), LeftHip = T(0, 0, -30) * T(0, 90), LeftKnee = T(-46), RightHip = T(0, 0, 9), RightKnee = T(-3) } },
	-- À plat ventre, les bras devant : il a été tiré par la jambe.
	ventre = { T(-90), 0.72, { Neck = T(4, 62), Waist = T(0, 0, 5), LeftShoulder = T(176, 0, 14), LeftElbow = T(3), RightShoulder = T(179, 0, -34), RightElbow = T(3), LeftHip = T(5, 0, -10), RightHip = T(5, 0, 6), LeftKnee = T(0), RightKnee = T(0), LeftAnkle = T(-68, 0, 12), RightAnkle = T(-64, 0, -14) } },
}
function CONFIG.pose(nom)
	return table.clone(GISANTS[nom][3])
end
-- Où il reste, vu des pieds du chasseur (devant : -Z), hors de portée de ses jambes. Rend { nom, pose, ici, tour }.
function CONFIG.gisant(genre)
	local nom = genre == "lancer" and "cote" or genre == "ombre" and "ventre" or "flanc"
	local g = GISANTS[nom]
	local ici = genre == "lancer" and Vector3.new(-1.5, g[2], -5) or genre == "ombre" and Vector3.new(-0.7, g[2], -5.5) or Vector3.new(-1, g[2], -5.6)
	return { nom = nom, pose = g[3], ici = ici, tour = T(0, genre == "lancer" and 80 or genre == "ombre" and 0 or 122) * g[1] }
end
-- Couché : pose le corps, mesure son point le plus bas, et rend de combien le monter pour qu'il touche le sol. Le serveur et les témoins font le même calcul.
function CONFIG.poserAuSol(corps, poser, place, pose)
	poser(place, pose)
	local bas = math.huge
	for _, d in corps:GetChildren() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" then
			local cf, s = d.CFrame, d.Size / 2
			bas = math.min(bas, d.Position.Y - (math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z) * 0.8) -- des membres ronds dans des boîtes : ils s'enfoncent un peu
		end
	end
	return place.Position.Y - 0.72 - bas -- 0,72 : la demi-épaisseur prévue dans GISANTS
end

---------------------------------------------------------------- La maison agrandie
-- Tout se bâtit sur l'ancien plan (des pièces de 28 studs), puis s'étire d'un coup : 42 studs par pièce, 125 % de sol en plus. La façade ne bouge pas, la maison pousse vers le jardin et sur les côtés.
-- Contre les murs et au milieu des pièces, rien ne change d'un cheveu ; seule une bande, entre les deux, s'allonge. Donc ni meuble déformé, ni jour derrière un tableau, ni marche qui manque.
-- { ancien, nouveau } ; au-delà des bouts, tout suit d'un bloc.
local PLIS = {
	X = { { -42, -63 }, { -37, -58 }, { -33.5, -47.5 }, { -22.5, -36.5 }, { -19, -26 }, { -14, -21 }, { -9, -16 }, { -5.5, -5.5 }, { 5.5, 5.5 }, { 9, 16 }, { 14, 21 }, { 19, 26 }, { 22.5, 36.5 }, { 33.5, 47.5 }, { 37, 58 }, { 42, 63 } },
	Z = { { -56, -112 }, { -51, -107 }, { -47.5, -96.5 }, { -36.5, -85.5 }, { -33, -75 }, { -27, -69 }, { -22.5, -50.5 }, { 0, -28 }, { 5, -23 }, { 8.5, -12.5 }, { 19.5, -1.5 }, { 23, 9 }, { 29.5, 15.5 }, { 34.5, 34.5 }, { 56, 56 } }, -- l'escalier et ses trémies tombent dans une partie qui ne s'étire pas
}
local function plier(axe, v, retour)
	local L, a, b = PLIS[axe], retour and 2 or 1, retour and 1 or 2
	if v <= L[1][a] then
		return v + L[1][b] - L[1][a]
	end
	for k = 2, #L do
		if v <= L[k][a] then
			local p, q = L[k - 1], L[k]
			return p[b] + (v - p[a]) * (q[b] - p[b]) / (q[a] - p[a])
		end
	end
	return v + L[#L][b] - L[#L][a]
end
function CONFIG.large(p) -- de l'ancien plan au vrai
	return Vector3.new(plier("X", p.X), p.Y, plier("Z", p.Z))
end
function CONFIG.petit(p) -- et retour
	return Vector3.new(plier("X", p.X, true), p.Y, plier("Z", p.Z, true))
end
-- Ce qui fait la maison s'étire ; tout le reste se déplace. `vrai` : dans toutes les dimensions, même les plus petites (une marche rejoint toujours la suivante).
local PANS = {}
for _, nom in string.split("Mur Sol Plafond PlafondEtage Salon Niveau PapierPeint Lambris Plinthe Moulure Corniche Soubassement Manoir Rail Poutre Limon Rive Rambarde Terrasse Dehors Cloison SolCave Rue Trottoir Allee Verriere MurSerre SolSerre BacSerre MurGarage SolGarage PlafondGarage Toit Balcon Porche ToitPorche ToitBow BowWindow Habillage Quartier Tapis Rempart Palissade Tringle Agencement Haie Grille Eau Barriere Marquage Rideau Croisillon", " ") do
	PANS[nom] = true
end
local MARCHES = { Marche = true, Joue = true, MarcheEscalier = true }
-- La roue, faite de pièces : la même au hall (Hub) et à l'écran (Menu). `axe` : son centre, face vers +Z ; R : le rayon des parts. Rend un modèle par anneau, puis l'aiguille ; tourner un anneau autour de Z amène ses parts en haut.
CONFIG.RoueRayons = { 1, 0.66, 0.35 } -- le bord de chaque anneau
function CONFIG.monterRoue(axe, R)
	local rgb, M, rendus = Color3.fromRGB, Enum.Material, {}
	local LAITON, FER, OR = rgb(142, 108, 54), rgb(16, 14, 17), { rgb(190, 136, 46), rgb(204, 152, 60) }
	local TEINTES = { { rgb(116, 18, 24), rgb(82, 12, 19) }, { rgb(36, 86, 50), rgb(23, 60, 36) } }
	local function modele(nom, face)
		local m = Instance.new("Model")
		m.Name = nom
		local function piece(classe, taille, cf, couleur, matiere, forme)
			local p = Instance.new(classe)
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Hub", true, false, false, false, false
			p.Size, p.CFrame, p.Color, p.Material = taille, cf, couleur, matiere or M.SmoothPlastic
			if forme then
				p.Shape = forme
			end
			p.Parent = m
			return p
		end
		local moyeu = piece("Part", Vector3.one * 0.1, face, LAITON) -- le repère : tout tourne autour de lui
		moyeu.Transparency, m.PrimaryPart = 1, moyeu
		return m, piece, function(rayon, epais, z, couleur, matiere)
			return piece("Part", Vector3.new(epais * R, rayon * 2, rayon * 2), face * CFrame.new(0, 0, z * R) * CFrame.Angles(0, math.pi / 2, 0), couleur, matiere, Enum.PartType.Cylinder)
		end
	end
	for a, lots in CONFIG.Roue.anneaux do
		local r, face = R * CONFIG.RoueRayons[a], axe * CFrame.new(0, 0, (a - 1) * R * 0.05)
		local anneau, piece, disque = modele("Anneau" .. a, face)
		if a == 1 then -- le cercle de fer, son filet de laiton
			disque(r * 1.12, 0.05, -0.06, LAITON, M.Metal)
			disque(r * 1.1, 0.06, -0.055, FER, M.Metal)
			for k = 1, 24 do
				local t = math.rad(k * 15 + 7.5)
				piece("Part", Vector3.one * R * 0.035, face * CFrame.new(math.sin(t) * r * 1.06, math.cos(t) * r * 1.06, -0.02 * R), LAITON, M.Metal, Enum.PartType.Ball)
			end
		else
			disque(r * 1.05, 0.03, -0.012, FER, M.Metal)
		end
		if not lots[2] then -- le centre : une braise, et la bête à contre-jour
			disque(r, 0.04, 0.004, rgb(122, 66, 18))
			disque(r * 0.86, 0.04, 0.007, rgb(176, 106, 28))
			disque(r * 0.6, 0.04, 0.01, rgb(214, 150, 54))
			piece("Part", Vector3.new(r * 0.46, r * 0.62, R * 0.02), face * CFrame.new(0, -r * 0.26, R * 0.034), FER, nil, Enum.PartType.Ball)
			for _, s in { -1, 1 } do
				piece("Part", Vector3.one * r * 0.1, face * CFrame.new(s * r * 0.13, -r * 0.14, R * 0.05), rgb(255, 44, 30), M.Neon, Enum.PartType.Ball)
				for _, q in { { 0.2, 0.18, 0.52, -26 }, { 0.42, 0.5, 0.46, -44 }, { 0.24, 0.52, 0.36, 14 }, { 0.42, 0.7, 0.28, -4 } } do -- x, y, longueur, penchant : un bois
					piece("Part", Vector3.new(r * 0.07, r * q[3], R * 0.012), face * CFrame.new(s * r * q[1], r * q[2], R * 0.036) * CFrame.Angles(0, 0, math.rad(s * q[4])), FER)
				end
			end
		else
			local pas, N = 360 / #lots, 4 -- quatre éventails par part : un vrai cercle, pas un octogone
			local demi = r * math.tan(math.rad(pas / N / 2))
			for k, lot in lots do
				local teinte, claire = (lot.suivant and OR or TEINTES[a])[k % 2 + 1], nil
				teinte, claire = lot.suivant and OR[1] or teinte, lot.suivant and OR[2] or teinte:Lerp(rgb(255, 255, 255), 0.05)
				for n = 1, N do
					local tour = face * CFrame.Angles(0, 0, -math.rad((k - 1.5) * pas + (n - 0.5) * pas / N))
					for _, s in { -1, 1 } do
						piece("WedgePart", Vector3.new(R * 0.03, r, demi), tour * CFrame.new(s * demi / 2, r / 2, 0) * CFrame.Angles(0, math.rad(s * 90), 0) * CFrame.Angles(math.pi, 0, 0), (n == 2 or n == 3) and claire or teinte)
					end
				end
				piece("Part", Vector3.new(R * 0.02, r, R * 0.02), face * CFrame.Angles(0, 0, -math.rad((k - 0.5) * pas)) * CFrame.new(0, r / 2, R * 0.012), FER, M.Metal)
			end
		end
		rendus[a] = anneau
	end
	-- L'aiguille : une longue pointe d'acier, du bord jusqu'au centre. Elle montre les trois anneaux d'un coup.
	local pointe, piece = modele("Aiguille", axe)
	for _, s in { -1, 1 } do
		piece("WedgePart", Vector3.new(R * 0.02, R * 0.78, R * 0.032), axe * CFrame.new(s * R * 0.016, R * 0.76, R * 0.17) * CFrame.Angles(0, math.rad(s * 90), 0) * CFrame.Angles(math.pi, 0, 0), s < 0 and rgb(226, 226, 230) or rgb(150, 150, 158), M.Metal)
	end
	piece("Part", Vector3.new(R * 0.2, R * 0.07, R * 0.1), axe * CFrame.new(0, R * 1.14, R * 0.13), FER, M.Metal)
	piece("Part", Vector3.new(R * 0.14, R * 0.03, R * 0.11), axe * CFrame.new(0, R * 1.18, R * 0.13), LAITON, M.Metal)
	rendus[4] = pointe
	return rendus
end
function CONFIG.rayon() -- un rayon qui traverse l'eau : elle n'est ni un sol ni un mur
	local r = RaycastParams.new()
	r.IgnoreWater = true
	return r
end
function CONFIG.agrandir(racine)
	local large = CONFIG.large
	local function pan(p)
		local cf, s, vrai = p.CFrame, p.Size, MARCHES[p.Name]
		local mini = vrai and 0 or (PANS[p.Name] or p:GetAttribute("Pan")) and 2.4 or 8.5
		if p:GetAttribute("Ancre") or math.max(s.X, s.Y, s.Z) <= mini then
			local ici = p:GetAttribute("Ancre") or cf.Position
			p.CFrame = cf + (large(ici) - ici)
			return
		end
		local axes, tailles, centre = { cf.RightVector, cf.UpVector, -cf.LookVector }, { s.X, s.Y, s.Z }, cf.Position
		local neuf, a = large(centre), large(centre)
		for k, axe in axes do
			if tailles[k] > mini and math.abs(axe.Y) < 0.9 then
				local u, v = large(centre + axe * tailles[k] / 2), large(centre - axe * tailles[k] / 2)
				local d = u - v
				neuf += (u + v) / 2 - a
				for _, t in p:GetChildren() do -- une ombre peinte d'un bord à l'autre reste d'un bord à l'autre
					if t:IsA("Texture") then
						local f = d.Magnitude / tailles[k]
						local dessus = t.Face == Enum.NormalId.Top or t.Face == Enum.NormalId.Bottom
						if k == 3 and dessus and t.StudsPerTileV > tailles[k] * 0.9 then
							t.StudsPerTileV *= f
						elseif (k == 1 or k == 3 and not dessus) and t.StudsPerTileU > tailles[k] * 0.9 and (k == 1) == (dessus or t.Face == Enum.NormalId.Front or t.Face == Enum.NormalId.Back) then
							t.StudsPerTileU *= f
						end
					end
				end
				tailles[k], axes[k] = d.Magnitude, d.Unit
			end
		end
		p.Size = Vector3.new(tailles[1], tailles[2], tailles[3])
		local x, z = axes[1], axes[3]
		local y = z:Cross(x)
		p.CFrame = y.Magnitude > 0.98 and CFrame.fromMatrix(neuf, x, y.Unit) or cf.Rotation + neuf
	end
	-- Les petites pièces qui se touchent (un paravent, un pick-up en morceaux) voyagent ensemble : elles prennent toutes le même point de repère.
	local petites, cases = {}, {}
	for _, p in racine:GetChildren() do
		if p:IsA("BasePart") and not PANS[p.Name] and not MARCHES[p.Name] and not p:GetAttribute("Grand") and not p:GetAttribute("Pan") and not p:GetAttribute("Ancre") and p.Size.Magnitude < 9 and p.Name ~= "Porte" then
			local cf, d = p.CFrame, p.Size / 2
			local x, y, z = cf.RightVector, cf.UpVector, cf.LookVector
			local e = Vector3.new(math.abs(x.X) * d.X + math.abs(y.X) * d.Y + math.abs(z.X) * d.Z, math.abs(x.Y) * d.X + math.abs(y.Y) * d.Y + math.abs(z.Y) * d.Z, math.abs(x.Z) * d.X + math.abs(y.Z) * d.Y + math.abs(z.Z) * d.Z) + Vector3.one * 0.08
			local q = { p = p, bas = p.Position - e, haut = p.Position + e }
			table.insert(petites, q)
			local cle = p.Position.X // 9 * 1000 + p.Position.Z // 9
			cases[cle] = cases[cle] or {}
			table.insert(cases[cle], q)
		end
	end
	for _, q in petites do
		if q.vu then
			continue
		end
		local groupe, file, bas, haut = {}, { q }, q.bas, q.haut
		q.vu = true
		while #file > 0 do
			local a = table.remove(file)
			table.insert(groupe, a.p)
			bas, haut = bas:Min(a.bas), haut:Max(a.haut)
			for dx = -1, 1 do
				for dz = -1, 1 do
					for _, b in cases[(a.p.Position.X // 9 + dx) * 1000 + a.p.Position.Z // 9 + dz] or {} do
						if not b.vu and a.bas.X < b.haut.X and b.bas.X < a.haut.X and a.bas.Z < b.haut.Z and b.bas.Z < a.haut.Z and a.bas.Y < b.haut.Y and b.bas.Y < a.haut.Y then
							b.vu = true
							table.insert(file, b)
						end
					end
				end
			end
		end
		if #groupe > 1 and math.max(haut.X - bas.X, haut.Z - bas.Z) < 16 then
			for _, p in groupe do
				p:SetAttribute("Ancre", (bas + haut) / 2)
			end
		end
	end
	local n = 0
	for _, q in racine:GetChildren() do
		n += 1
		if n % 400 == 0 then
			task.wait()
		end
		if q:GetAttribute("Grand") then
			continue
		elseif q:IsA("Folder") then
			CONFIG.agrandir(q)
		elseif q:IsA("Model") then
			local t = q:GetExtentsSize()
			if math.max(t.X, t.Z) > 22 then
				CONFIG.agrandir(q)
			else
				local repere = q:GetAttribute("Repere")
				local ici = (repere or q:GetPivot()).Position
				local d = large(ici) - ici
				q:PivotTo(q:GetPivot() + d)
				if repere then
					q:SetAttribute("Repere", repere + d)
				end
			end
		elseif q:IsA("BasePart") then
			local suite = {}
			for _, p in q:GetDescendants() do -- soudé à elle : poignée, maillage de la porte
				if p:IsA("BasePart") then
					suite[p] = q.CFrame:ToObjectSpace(p.CFrame)
				end
			end
			local avant = q.Position
			pan(q)
			for p, place in suite do
				p.CFrame = q.CFrame * place
			end
			if q.Name == "Porte" then
				q:SetAttribute("Decale", q.Position - avant) -- lu quand elle s'ouvre
			elseif typeof(q:GetAttribute("Sortie")) == "CFrame" then
				local s = q:GetAttribute("Sortie")
				q:SetAttribute("Sortie", s + (large(s.Position) - s.Position))
			end
		end
	end
end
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
-- Le niveau du chasseur joué par l'ordinateur, d'après les rangs des ratons (une liste de nombres, de 1 à 7).
function CONFIG.niveauBot(rangs)
	local total, n = 0, CONFIG.BotCerf.niveau
	for _, r in rangs do
		total += r
	end
	return math.clamp(math.round(1 + (total / math.max(#rangs, 1) - 1) * n.parRang + math.max(#rangs - 1, 0) * n.parRaton), 1, n.max)
end
-- L'anglais (lu par UI.traduire, dans Interface). Une ligne : français|anglais. {n} : un nombre ; {autre} : n'importe quoi, traduit à son tour.
-- Le pas. On décide où le pied se pose et combien de temps il y reste, puis on calcule la jambe : le pied ne patine jamais. (Avant, les angles étaient des sinus, et le pied glissait à 70 % de la vitesse.)
-- `haut` : hauteur du bassin debout ; `leve` : hauteur du pied en l'air ; `pointe` : le talon qui se décolle ; `rebond` ; `foulee` : longueur du pas ; `retard` : à quelle vitesse suivent buste, tête, épaules, coudes, poignets.
CONFIG.Pas = {
	raton = { haut = 0.99, leve = 0.22, pointe = 44, rebond = 0.04, foulee = 1.12, sol = 0.9, roulis = 4, retard = { 16, 13, 14, 11, 12 } },
	cerf = { haut = 0.97, leve = 0.3, pointe = 34, rebond = 0.035, foulee = 1, retard = { 9, 6.5, 7, 5, 6 } },
	bouffon = { haut = 0.97, leve = 0.36, pointe = 52, rebond = 0.075, foulee = 0.94, retard = { 11, 5, 6, 4, 4.5 } },
	creature = { haut = 0.95, leve = 0.26, pointe = 40, rebond = 0.03, foulee = 1, retard = { 10, 7, 8, 7, 7 } }, -- `pattes = true` : elle poursuit à quatre pattes
}
do
	local rad, deg = math.rad, math.deg
	local function doux(a, b, x)
		local u = math.clamp((x - a) / (b - a), 0, 1)
		return u * u * (3 - 2 * u)
	end
	local function tourner(x, y, a) -- x vers l'avant, y vers le haut ; un angle positif lève l'avant
		local c, s = math.cos(rad(a)), math.sin(rad(a))
		return x * c - y * s, x * s + y * c
	end
	-- Une patte à deux segments qui doit atteindre (x, y) sous elle. `sens` : 1 le genou plie devant, -1 le coude plie derrière. Rend l'angle des deux segments.
	local function plier(x, y, l1, l2, sens)
		local d, long = math.max(math.sqrt(x * x + y * y), math.abs(l1 - l2) + 0.05), l1 + l2
		if d > long * 0.93 then -- presque tendue : elle freine avant le bout, sinon le genou claque
			d = long * (0.995 - 0.065 * math.exp((0.93 - d / long) / 0.065))
		end
		local vers = math.atan2(x, -y)
		local a = vers + sens * math.acos(math.clamp((l1 * l1 + d * d - l2 * l2) / (2 * l1 * d), -1, 1))
		return deg(a), deg(math.atan2(d * math.sin(vers) - l1 * math.sin(a), d * math.cos(vers) - l1 * math.cos(a)))
	end
	local function segment(v) -- longueur et angle au repos, vu de côté
		return math.sqrt(v.Y * v.Y + v.Z * v.Z), deg(math.atan2(-v.Z, -v.Y))
	end
	local function mesurer(c, sol)
		local art, m = c.articulations, { cotes = {} }
		local bassin = art.Root.Attachment0.Position
		local tronc = art.Root.Attachment1.Position
		for _, nom in { "Left", "Right" } do
			local h, g, a, e, k, w = art[nom .. "Hip"], art[nom .. "Knee"], art[nom .. "Ankle"], art[nom .. "Shoulder"], art[nom .. "Elbow"], art[nom .. "Wrist"]
			if not (h and g and a and e and k and w) then
				return false
			end
			local u, l = g.Attachment0.Position - h.Attachment1.Position, a.Attachment0.Position - g.Attachment1.Position
			local hanche = h.Attachment0.Position - tronc
			local q = { hx = -hanche.Z, hy = hanche.Y }
			q.l1, q.a1 = segment(u)
			q.l2, q.a2 = segment(l)
			local cheville = bassin + hanche + u + l
			local pied = a.Attachment1.Parent
			local peau = c.peaux and c.peaux[pied]
			local milieu = peau and peau[1].Position or Vector3.zero
			q.haut = peau and a.Attachment1.Position.Y - milieu.Y + peau[2].Y or cheville.Y - sol -- chaque semelle à part : au repos, un pied peut être plus haut que l'autre
			q.plante = (peau and peau[2].Z or pied.Size.Z / 2) * 0.9
			q.devant = -(milieu.Z - a.Attachment1.Position.Z) + q.plante -- il pivote sur le bout du pied, pas sur la cheville
			q.cote = hanche.X
			q.bras1, q.b1 = segment(k.Attachment0.Position - e.Attachment1.Position)
			q.bras2, q.b2 = segment(w.Attachment0.Position - k.Attachment1.Position)
			q.epaule = e.Attachment0.Position - art.Waist.Attachment1.Position
			m.cotes[nom] = q
		end
		local g = m.cotes.Left
		m.jambe, m.taille = g.l1 + g.l2, art.Waist.Attachment0.Position - tronc
		m.repos, m.hanche = bassin.Y - sol, bassin.Y - sol + g.hy
		return m
	end
	local function course(v)
		return math.clamp((v - 4) / 14, 0, 1)
	end
	function CONFIG.enjambee(c, v) -- studs par cycle : deux pas
		return (c.l1 + c.l2) * (1.7 + 2.2 * course(v)) * (CONFIG.Pas[c.genre or "raton"] or CONFIG.Pas.raton).foulee
	end
	function CONFIG.marcher(p, c, v, t, sol, tasse) -- `tasse` : de combien il s'accroupit (0 à 1)
		local S = CONFIG.Pas[c.genre or "raton"]
		c.mesure = c.mesure == nil and S and mesurer(c, sol) or c.mesure
		local m = c.mesure
		if not m then
			return false
		end
		local dt = math.clamp(t - (c.pasA or t), 0, 0.05)
		c.pasA = t
		local e, marche = course(v), math.clamp(v / 2.5, 0, 1)
		-- Il se couche dans ses virages et penche quand il accélère.
		local regard = c.racine and c.racine.CFrame.LookVector or -Vector3.zAxis
		local cap = math.atan2(regard.X, regard.Z)
		local vire = dt > 0 and ((cap - (c.cap or cap) + math.pi) % (2 * math.pi) - math.pi) / dt or 0
		c.vire = (c.vire or 0) + (math.clamp(vire, -5, 5) - (c.vire or 0)) * math.min(dt * 5, 1)
		c.elan = (c.elan or 0) + (math.clamp(dt > 0 and (v - (c.vAvant or v)) / dt or 0, -40, 40) - (c.elan or 0)) * math.min(dt * 5, 1)
		c.cap, c.vAvant = cap, v
		-- À quatre pattes : la Créature, quand elle poursuit.
		local but = S.pattes and v > 9 and ((c.fixe or 0) > 0.25 or v > 13) and 1 or 0
		c.pattes = (c.pattes or 0) + (but - (c.pattes or 0)) * math.min(dt * 3.2, 1)
		local q4 = c.pattes * c.pattes * (3 - 2 * c.pattes)
		local appui = (0.64 - 0.29 * e) * (S.sol or 1) * (1 - q4) + 0.28 * q4 -- la part du cycle passée au sol
		local long = CONFIG.enjambee(c, v) * appui * marche
		local base = (c.phase or 0) / (2 * math.pi) - 0.25
		local vague = math.cos(4 * math.pi * (base - appui / 2))
		local penche = -(2 + 5 * e) - math.clamp(c.elan * 0.35, -7, 9) - 34 * q4
		local roule = math.clamp(c.vire * v * 0.16, -11, 11) * (1 - q4 * 0.5)
		local haut = m.repos - (1 - S.haut) * m.jambe - (tasse or 0) * m.jambe * 0.34 - q4 * m.jambe * 0.24 - vague * S.rebond * m.jambe * marche * (e * 1.4 - 0.4)
		local lacet = math.sin(c.phase or 0) * (6 + 5 * e) * marche * (1 - q4)
		local porte = math.sin(2 * math.pi * (base - appui / 2 + 0.25)) * marche * (1 - q4) -- 1 : tout le poids à gauche
		local jambes = {}
		local function poser(u, l, leve, pointe) -- où est l'appui, à l'instant `u` de son cycle : x, y, angle du pied
			if u < appui then
				return l * (0.5 - u / appui), 0, -pointe * doux(0.5, 1, u / appui) * marche
			end
			local w = (u - appui) / (1 - appui)
			local w2, w3, elan = w * w, w * w * w, -l * (1 - appui) / appui -- il repart avec la vitesse qu'il avait au sol, et se repose de même
			return -l / 2 * (2 * w3 - 3 * w2 + 1) + elan * 0.7 * (w3 - 2 * w2 + w) + l / 2 * (3 * w2 - 2 * w3) + elan * 0.4 * (w3 - w2), leve * math.sin(math.pi * w) ^ 1.4 * marche, -pointe * (1 - doux(0.05, 0.8, w)) * marche
		end
		for nom, cote in { Left = 0, Right = 0.5 } do
			local q = m.cotes[nom]
			local x, y, pied = poser((base + (nom == "Right" and 0.5 - 0.32 * q4 or cote)) % 1, long, S.leve * m.jambe * (0.7 + 0.5 * e), S.pointe * (0.6 + 0.4 * e))
			x += (1 - marche) * m.jambe * (nom == "Left" and 0.1 or -0.12) + (0.03 + 0.05 * e) * m.jambe - q4 * m.jambe * 0.1 + q.plante
			local ox, oy = tourner(q.devant, -q.haut, pied)
			local hx, hy = tourner(q.hx, q.hy, penche)
			hx += q.cote * math.sin(rad(lacet))
			jambes[nom] = { q, x - ox - hx, y - oy, hy, pied }
			local portee = (q.l1 + q.l2) * 0.955
			haut = math.min(haut, y * 3 - oy - hy + math.sqrt(math.max(portee * portee - (x - ox - hx) ^ 2, 0.01))) -- la jambe qui porte ne s'étire pas : c'est le bassin qui passe par-dessus ; en l'air, elle le laisse remonter peu à peu
		end
		haut = math.max(haut, m.repos - m.jambe * (0.2 + (tasse or 0) * 0.34 + 0.2 * q4)) -- jamais à plat ventre
		c.bassin = c.bassin and c.bassin + (haut - c.bassin) * math.min(dt * 22, 1) or haut
		haut = c.bassin
		for nom, j in jambes do
			local q = j[1]
			local a, b = plier(j[2], j[3] - haut - j[4], q.l1, q.l2, 1)
			p[nom .. "Hip"] = CFrame.Angles(rad(a - q.a1 - penche), 0, rad(porte * (S.roulis or 3.5) - roule + (nom == "Left" and -2 or 2)))
			p[nom .. "Knee"], p[nom .. "Ankle"] = CFrame.Angles(rad((b - q.a2) - (a - q.a1)), 0, 0), CFrame.Angles(rad(j[5] - (b - q.a2)), 0, rad(nom == "Left" and 2 or -2))
		end
		p.Root = CFrame.new(-porte * m.jambe * 0.035, haut - m.repos, 0) * CFrame.Angles(rad(penche), rad(lacet), rad(roule - porte * (S.roulis or 3.5)))
		p.Waist = CFrame.Angles(-rad(penche + 34 * q4) * 0.55, 0, rad(-roule * 0.5 + porte * 3)) * p.Waist
		p.Neck = CFrame.Angles(0, rad(math.clamp(c.vire * 7, -22, 22)), 0) * p.Neck -- la tête entre la première dans le virage
		if q4 > 0.01 then -- les bras deviennent des pattes
			local dos = -36 - 6 * math.sin(2 * math.pi * base)
			local buste = penche + dos
			local tx, ty = tourner(-m.taille.Z, m.taille.Y, penche)
			local quatre = { Waist = CFrame.Angles(rad(dos), 0, 0), Neck = CFrame.Angles(rad(math.min(-buste - 6, 74)), rad((c.guette or 0) * 0.5), rad(c.casse or 0)) }
			for nom, retard in { Left = 0.52, Right = 0.72 } do
				local q = m.cotes[nom]
				local x, y, main = poser((base + retard) % 1, long, S.leve * m.jambe * 1.2, 40)
				local ex, ey = tourner(-q.epaule.Z, q.epaule.Y, buste)
				ex, ey = ex + tx, ey + ty + haut
				local a, b = plier(x + m.jambe * 0.12, y + 1 - ey, q.bras1, q.bras2, -1)
				quatre[nom .. "Shoulder"] = CFrame.Angles(rad(a - q.b1 - buste), 0, rad(nom == "Left" and -9 or 9))
				quatre[nom .. "Elbow"], quatre[nom .. "Wrist"] = CFrame.Angles(rad((b - q.b2) - (a - q.b1)), 0, 0), CFrame.Angles(rad(66 + main - (b - q.b2)), 0, 0)
			end
			for nom, cf in quatre do
				p[nom] = (p[nom] or CFrame.identity):Lerp(cf, q4)
			end
		end
		-- Rien ne s'arrête en même temps : le buste d'abord, puis la tête et les épaules, enfin les coudes et les mains.
		c.traine = c.traine or {}
		for k, noms in { { "Waist" }, { "Neck" }, { "LeftShoulder", "RightShoulder" }, { "LeftElbow", "RightElbow" }, { "LeftWrist", "RightWrist" } } do
			for _, nom in noms do
				local vise = p[nom]
				if vise then
					local suit = c.traine[nom]
					suit = suit and dt > 0 and suit:Lerp(vise, 1 - math.exp(-S.retard[k] * (1 + q4 * 1.6) * dt)) or suit or vise
					c.traine[nom], p[nom] = suit, suit
				end
			end
		end
		local sprint = c.genre and math.clamp((v - 13) / 6, 0, 1) or 0
		if sprint > 0 and p.Neck and p.Waist then -- lancé, il n'est jamais régulier : la tête tremble, le buste plonge plus ou moins. Les pieds, eux, restent calés sur le sol
			local function n(f, g, a)
				return rad(math.noise(t * f, g) * a * sprint)
			end
			p.Neck *= CFrame.Angles(n(19, 3.3, 3.4), n(15, 8.7, 2.8), n(23, 13.1, 4))
			p.Waist = CFrame.Angles(n(1.3, 21.9, 9), 0, 0) * p.Waist
		end
		return true
	end
end
-- Touché par un objet lancé : { durée, angles à l'instant t }, comme POSES dans Client. La jambe d'appui n'est pas citée : elle reste plantée.
do
	local function A(x, y, z)
		return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
	end
	CONFIG.Poses = {
		effroi = { 1.7, function(t) -- la Créature : sur un pied, l'autre genou remonté, les deux mains devant le visage ; elle tremble, puis regarde entre ses doigts
			local n, voit = math.noise(t * 17, 4.1) * 7, math.clamp((t - 0.8) / 0.4, 0, 1)
			return {
				Waist = A(15 + n * 0.4, -24, 7), Neck = A(-20 + voit * 16, 26 - voit * 10, -10 + voit * 16),
				RightHip = A(84 + n, 0, -12), RightKnee = A(-122 - n), RightAnkle = A(20),
				LeftShoulder = A(98 + n, 0, 26 - voit * 14), LeftElbow = A(112 - voit * 16), LeftWrist = A(38),
				RightShoulder = A(74 - n, 0, -30), RightElbow = A(120), RightWrist = A(44),
			}
		end },
		touche = { 1.1, function(t) -- le cerf et le Bouffon : la tête part, un bras se lève trop tard
			local k = 1 - math.clamp((t - 0.5) / 0.6, 0, 1)
			return { Waist = A(16 * k, 18 * k, 5 * k), Neck = A(26 * k, -28 * k, 16 * k), LeftShoulder = A(118 * k, 0, 14 * k), LeftElbow = A(108 * k) }
		end },
		plonge = { 1.5, function(t) -- il se détend, vole à plat, tape du ventre, glisse, reste par terre ; puis un genou, et debout
			local D = CONFIG.Plongeon
			local function doux(a, b)
				local k = math.clamp((t - a) / (b - a), 0, 1)
				return k * k * (3 - 2 * k)
			end
			local touche, leve = D.duree - 0.06, D.duree + D.glisse + D.sol
			local vol, sol, haut = doux(0, 0.16), doux(touche - 0.08, touche + 0.04), doux(leve, leve + 0.42)
			local choc = math.max(1 - math.abs(t - touche - 0.05) / 0.12, 0)
			local plat, genou = vol * (1 - haut), math.sin(math.clamp((t - leve) / 0.42, 0, 1) * math.pi) -- le genou passe dessous en se relevant
			local pousse = doux(leve - 0.16, leve + 0.1) * (1 - haut) -- les mains reviennent sous les épaules
			local souffle = math.sin(t * 15) * 1.5 * sol * (1 - haut)
			return {
				Root = CFrame.new(0, (-0.4 * (1 - sol) - 2.2 * sol + 0.16 * choc + 0.3 * pousse) * plat - 0.5 * genou * (1 - plat), 0) * A(-84 * plat - 4 * choc),
				Waist = A((10 + souffle) * plat - 26 * pousse + 8 * choc, 0, 0), Neck = A(44 * plat - 10 * choc, 16 * sol * plat, 0),
				LeftShoulder = A((168 - 26 * sol - 56 * pousse) * plat, 0, -10 - 22 * sol * plat), RightShoulder = A((174 - 14 * sol - 66 * pousse) * plat, 0, 10 + 16 * sol * plat),
				LeftElbow = A((8 + 34 * sol + 58 * pousse) * plat), RightElbow = A((4 + 18 * sol + 76 * pousse) * plat),
				LeftHip = A((-12 + 8 * sol) * plat + 86 * genou, 0, -8 * plat), RightHip = A((10 - 8 * sol) * plat + 18 * genou, 0, 10 * plat),
				LeftKnee = A((-14 - 10 * choc) * plat - 96 * genou), RightKnee = A((-34 + 22 * sol) * plat - 62 * genou), LeftAnkle = A(-44 * plat), RightAnkle = A(-40 * plat),
			}
		end },
	}
end
-- À l'arrêt, chaque chasseur a ses manies. Une à la fois, jamais dans le même ordre, et tout cesse dès qu'il voit quelqu'un. `k` : 0 à 1, la manie s'installe puis passe ; `x` : secondes depuis son début. Rend de combien il s'accroupit.
do
	local function A(x, y, z)
		return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
	end
	local function doux(a, b, x)
		local u = math.clamp((x - a) / (b - a), 0, 1)
		return u * u * (3 - 2 * u)
	end
	local function vers(p, nom, cf, k)
		p[nom] = (p[nom] or CFrame.identity):Lerp(cf, k)
	end
	local MANIES = {
		cerf = {
			function(p, k, x) -- il se penche et renifle le parquet, par petits coups
				local coup = math.max(math.sin(x * 11), 0) ^ 4 * 5 * k
				p.Waist, p.Neck = A(-30 * k - coup * 0.4, math.sin(x * 1.1) * 16 * k) * p.Waist, A(-16 * k + coup, math.sin(x * 1.1) * 14 * k) * p.Neck
				return 0.6 * k
			end,
			function(p, k, x) -- il se redresse, et sa tête s'arrête net, trois fois : il a entendu quelque chose
				local cote = x < 1.9 and -40 or x < 3.7 and 36 or 4
				p.Waist, p.Neck = A(9 * k, cote * 0.25 * k) * p.Waist, A(4 * k, cote * k, cote * 0.2 * k) * p.Neck
				return 0
			end,
			function(p, k, x) -- il s'ébroue, puis souffle, la tête basse
				local f = doux(0.6, 0.9, x) * (1 - doux(1.7, 2.1, x)) * k
				local bas = doux(1.9, 2.6, x) * k
				p.Waist, p.Neck = A(-10 * bas, math.sin(x * 24) * 7 * f) * p.Waist, A(-14 * bas, -math.sin(x * 24 - 0.8) * 20 * f, math.sin(x * 24) * 9 * f) * p.Neck
				return 0.15 * bas
			end,
		},
		bouffon = {
			function(p, k, x) -- il salue lentement quelqu'un qui n'est pas là
				vers(p, "LeftShoulder", A(148, 0, -22 + math.sin(x * 4.2) * 15), k)
				vers(p, "LeftElbow", A(34), k)
				p.Neck = A(0, 0, 24 * k) * p.Neck
				return 0
			end,
			function(p, k, x) -- on lâche ses fils : il s'effondre à demi, puis un coup sec le remet debout
				local mou = doux(0.2, 0.55, x) * (1 - doux(4.4, 4.52, x))
				local pend = math.sin(x * 2.2) * 5 * mou
				p.Waist, p.Neck = A(-46 * mou, pend) * p.Waist, A(-24 * mou, 0, pend * 2) * p.Neck
				for nom, sens in { Left = -1, Right = 1 } do
					vers(p, nom .. "Shoulder", A(52 + pend * sens, 0, 4 * sens), mou)
					vers(p, nom .. "Elbow", A(6), mou)
				end
				return 0.75 * mou
			end,
			function(p, k, x) -- sa tête se penche, encore, plus loin qu'une tête ne va
				local loin = doux(0, 4.6, x) * k
				p.Neck, p.Waist = A(0, 0, 58 * loin) * p.Neck, A(-5 * loin, 0, -8 * loin) * p.Waist
				return 0
			end,
		},
		creature = {
			function(p, k, x) -- elle fixe les néons du plafond, les bras un peu ouverts
				p.Waist, p.Neck = A(12 * k) * p.Waist, A(30 * k, 0, math.sin(x * 0.9) * 8 * k) * p.Neck
				vers(p, "LeftShoulder", A(-8, 0, -20), k * 0.8)
				vers(p, "RightShoulder", A(-8, 0, 20), k * 0.8)
				return 0
			end,
			function(p, k, x) -- elle ramène une main trop longue devant son visage et la regarde trembler
				local t = math.noise(x * 13, 2.7) * 9 * k
				vers(p, "RightShoulder", A(74 + t, 18, -12), k)
				vers(p, "RightElbow", A(96 + t), k)
				p.Neck, p.Waist = A(-12 * k, -14 * k) * p.Neck, A(-6 * k, -8 * k) * p.Waist
				return 0.1 * k
			end,
			function(p, k, x) -- un court-circuit : le dos se cambre par secousses, puis plus rien
				local choc = k * (math.floor(x * 7) % 3 == 0 and x < 2.6 and 1 or 0)
				p.Waist, p.Neck = A(14 * choc, 9 * choc, -6 * choc) * p.Waist, A(-20 * choc, -26 * choc, 18 * choc) * p.Neck
				vers(p, "LeftElbow", A(64), choc * 0.8)
				vers(p, "RightElbow", A(48), choc * 0.8)
				return 0.2 * k
			end,
		},
	}
	function CONFIG.guetter(p, c, t)
		local liste = MANIES[c.genre or ""]
		if not liste or (c.v or 0) > 0.8 or c.menace or (c.fixe or 0) > 0.2 or (c.air or 0) > 0 or c.joueur and c.joueur:GetAttribute("Embuscade") then
			c.oisif = nil
			return 0
		end
		c.oisif = c.oisif or t
		local d = t - c.oisif - 1.1
		if d < 0 then
			return 0
		end
		local x = d % 7.4
		local k = doux(0, 0.7, x) * (1 - doux(4.8, 5.8, x))
		return k > 0 and liste[(math.floor(d / 7.4) * 2 + math.floor(c.oisif)) % #liste + 1](p, k, x) or 0
	end
end
-- Icônes maison, dessinées avec des formes, sans emoji ni image (peintes par UI.dessiner, dans Interface). Rend { [nom] = formes }.
function CONFIG.icones(UI)
	local C, rgb = UI.C, UI.rgb
	local NUIT, ETEINT, CUIR, JAUNE, OS, SANG, ROUILLE, MOUSSE = C.NUIT, C.ETEINT, C.CUIR, C.JAUNE, C.OS, C.SANG, C.ROUILLE, C.MOUSSE
	-- Une forme = { x, y, largeur, hauteur, couleur, arrondi (0 à 0.5), rotation } sur une grille de 100. `rot` tourne le dessin entier.
	local GRIS, GRIS_CLAIR, PEAU_, MIEL = rgb(104, 100, 98), rgb(176, 168, 156), rgb(170, 134, 108), rgb(138, 104, 54)
	local function barres(couleur, hauteurs)
		local l = {}
		for k, h in hauteurs do
			l[k] = { k * 25 - 12.5, 50, 13, h, couleur }
		end
		return l
	end
	local ICONES = {
		coeur = { { 32, 36, 44, 44, SANG }, { 68, 36, 44, 44, SANG }, { 50, 50, 50, 50, SANG, 0.12, 45 }, { 28, 30, 12, 12, OS } },
		vide = { { 32, 36, 44, 44, ETEINT }, { 68, 36, 44, 44, ETEINT }, { 50, 50, 50, 50, ETEINT, 0.12, 45 } },
		cerf = { { 18, 22, 9, 40, OS, 0.4, -24 }, { 82, 22, 9, 40, OS, 0.4, 24 }, { 8, 20, 8, 22, OS, 0.4, -60 }, { 92, 20, 8, 22, OS, 0.4, 60 }, { 50, 56, 50, 62, rgb(110, 74, 58), 0.3 }, { 50, 78, 34, 30, OS, 0.4 }, { 37, 52, 13, 11, SANG }, { 63, 52, 13, 11, SANG }, { 50, 72, 16, 10, NUIT } },
		charge = { { 26, 34, 40, 10, OS, 0.5 }, { 20, 52, 34, 10, OS, 0.5 }, { 26, 70, 40, 10, OS, 0.5 }, { 66, 36, 48, 19, SANG, 0.5, 45 }, { 66, 66, 48, 19, SANG, 0.5, -45 } },
		piege = { { 50, 74, 90, 16, GRIS, 0.4 }, { 20, 52, 13, 40, GRIS_CLAIR, 0.2, -20 }, { 40, 48, 13, 40, GRIS_CLAIR, 0.2, -6 }, { 60, 48, 13, 40, GRIS_CLAIR, 0.2, 6 }, { 80, 52, 13, 40, GRIS_CLAIR, 0.2, 20 }, { 50, 72, 26, 12, SANG } },
		cadenas = { { 50, 34, 52, 52, GRIS_CLAIR }, { 50, 36, 28, 32, NUIT }, { 50, 66, 74, 52, JAUNE, 0.15 }, { 50, 62, 15, 15, NUIT }, { 50, 73, 8, 20, NUIT } },
		embuscade = { { 50, 50, 94, 54, ETEINT }, { 50, 50, 36, 36, SANG }, { 50, 50, 15, 28, NUIT }, { 50, 50, 100, 11, OS, 0.5, -32 } },
		force = { { 14, 50, 15, 58, GRIS_CLAIR, 0.25 }, { 29, 50, 13, 78, JAUNE, 0.25 }, { 50, 50, 40, 15, OS, 0.2 }, { 71, 50, 13, 78, JAUNE, 0.25 }, { 86, 50, 15, 58, GRIS_CLAIR, 0.25 } },
		ombre = { { 50, 42, 66, 66, JAUNE }, { 50, 66, 66, 40, JAUNE, 0 }, { 28, 86, 20, 20, JAUNE }, { 50, 86, 20, 20, JAUNE }, { 72, 86, 20, 20, JAUNE }, { 38, 42, 13, 18, NUIT }, { 62, 42, 13, 18, NUIT } },
		megaphone = { rot = -15, { 24, 52, 28, 30, OS, 0.2 }, { 50, 52, 30, 48, SANG, 0.1 }, { 72, 52, 18, 76, SANG, 0.2 }, { 34, 76, 13, 28, GRIS, 0.2, 12 }, { 92, 34, 14, 6, JAUNE, 0.5, -30 }, { 94, 52, 14, 6, JAUNE, 0.5 }, { 92, 70, 14, 6, JAUNE, 0.5, 30 } },
		danse = { { 66, 30, 9, 62, OS, 0.3 }, { 80, 12, 34, 13, OS, 0.3, 14 }, { 50, 66, 38, 30, JAUNE, 0.5, -18 }, { 22, 26, 13, 13, JAUNE }, { 24, 50, 8, 8, SANG } },
		etincelles = { { 44, 48, 12, 70, JAUNE, 0.5 }, { 44, 48, 70, 12, JAUNE, 0.5 }, { 44, 48, 26, 26, OS, 0.2, 45 }, { 82, 20, 8, 28, JAUNE, 0.5 }, { 82, 20, 28, 8, JAUNE, 0.5 }, { 80, 80, 7, 22, SANG, 0.5 }, { 80, 80, 22, 7, SANG, 0.5 } },
		couvercle = { { 50, 26, 26, 14, ETEINT, 0.4 }, { 50, 44, 58, 26, GRIS_CLAIR, 0.5 }, { 50, 60, 90, 18, GRIS, 0.5 } },
		carton = { { 24, 24, 40, 9, rgb(134, 96, 58), 0, -24 }, { 78, 26, 40, 9, rgb(134, 96, 58), 0, 24 }, { 50, 60, 78, 62, rgb(178, 134, 86), 0.06 }, { 50, 56, 56, 18, NUIT, 0.1 }, { 38, 56, 9, 11, OS }, { 62, 56, 9, 11, OS } },
		gilet = { { 50, 52, 66, 76, rgb(204, 190, 56), 0.12 }, { 50, 20, 24, 22, NUIT, 0.5 }, { 50, 58, 66, 9, GRIS_CLAIR, 0 }, { 50, 76, 66, 9, GRIS_CLAIR, 0 }, { 50, 60, 4, 60, NUIT, 0 } },
		bonnet = { { 50, 16, 22, 22, OS }, { 50, 46, 66, 50, rgb(76, 98, 124), 0.5 }, { 50, 60, 66, 24, rgb(76, 98, 124), 0 }, { 50, 76, 80, 20, rgb(112, 136, 162), 0.3 } },
		cone = { { 50, 14, 16, 16, JAUNE }, { 50, 34, 20, 18, SANG, 0.1 }, { 50, 52, 38, 18, JAUNE, 0.1 }, { 50, 70, 56, 18, rgb(70, 170, 214), 0.1 }, { 50, 86, 74, 14, SANG, 0.1 } },
		ampoule = { { 50, 20, 24, 22, rgb(58, 92, 62), 0.15 }, { 50, 58, 50, 60, JAUNE }, { 42, 48, 10, 18, OS, 0.5, 20 } },
		noel = { { 80, 50, 22, 22, OS }, { 62, 30, 42, 22, SANG, 0.4, 28 }, { 44, 48, 56, 46, SANG, 0.35 }, { 44, 78, 78, 20, OS, 0.4 } },
		chapeau = { { 50, 42, 50, 56, ETEINT, 0.1 }, { 50, 58, 50, 13, JAUNE, 0 }, { 50, 72, 92, 14, ETEINT } },
		casserole = { { 88, 48, 32, 10, NUIT, 0.4 }, { 44, 52, 66, 50, GRIS_CLAIR, 0.45 }, { 44, 70, 78, 12, GRIS, 0.4 }, { 30, 46, 8, 8, NUIT }, { 44, 42, 8, 8, NUIT }, { 58, 46, 8, 8, NUIT } },
		lunettes = { { 50, 42, 92, 10, GRIS, 0.3 }, { 27, 54, 40, 34, NUIT, 0.3 }, { 73, 54, 40, 34, NUIT, 0.3 }, { 19, 48, 12, 6, OS, 0.5, -30 }, { 65, 48, 12, 6, OS, 0.5, -30 } },
		bouffon = { { 28, 30, 30, 46, C.VIOLET, 0.4, -34 }, { 72, 30, 30, 46, C.VIOLET, 0.4, 34 }, { 12, 48, 13, 13, JAUNE }, { 88, 48, 13, 13, JAUNE }, { 50, 60, 48, 60, OS, 0.45 }, { 40, 54, 11, 15, NUIT }, { 60, 54, 11, 15, NUIT }, { 50, 74, 26, 6, NUIT }, { 38, 71, 6, 10, NUIT, 0.5, 30 }, { 62, 71, 6, 10, NUIT, 0.5, -30 } },
		poubelle = { { 50, 58, 58, 66, GRIS_CLAIR, 0.12 }, { 50, 24, 72, 12, GRIS, 0.3 }, { 50, 14, 24, 10, GRIS, 0.4 }, { 36, 60, 6, 42, GRIS, 0.4 }, { 50, 60, 6, 42, GRIS, 0.4 }, { 64, 60, 6, 42, GRIS, 0.4 } },
		feuille = { rot = 40, { 50, 42, 46, 62, rgb(236, 142, 40), 0.5 }, { 50, 52, 6, 80, rgb(150, 70, 30), 0.4 }, { 40, 44, 24, 5, rgb(150, 70, 30), 0.4, 35 }, { 60, 44, 24, 5, rgb(150, 70, 30), 0.4, -35 } },
		note = { { 32, 76, 34, 26, rgb(84, 186, 246), 0.5, -16 }, { 46, 46, 9, 64, rgb(84, 186, 246), 0.2 }, { 62, 22, 38, 14, rgb(84, 186, 246), 0.3, 24 } },
		champignon = { { 50, 70, 26, 46, OS, 0.3 }, { 50, 38, 82, 46, SANG, 0.5 }, { 34, 34, 15, 15, OS }, { 60, 28, 13, 13, OS }, { 70, 44, 11, 11, OS } },
		fantome = { { 50, 44, 66, 70, OS, 0.5 }, { 50, 64, 66, 44, OS, 0.15 }, { 38, 42, 12, 18, NUIT }, { 62, 42, 12, 18, NUIT }, { 50, 62, 13, 11, NUIT } },
		cristal = { { 50, 50, 28, 86, rgb(110, 200, 250), 0.2 }, { 26, 62, 20, 56, rgb(180, 232, 255), 0.2, -20 }, { 74, 62, 20, 56, rgb(180, 232, 255), 0.2, 20 }, { 45, 44, 6, 50, C.BLANC, 0.4 } },
		ruban = { rot = -16, { 50, 50, 96, 30, JAUNE, 0.08 }, { 22, 50, 12, 30, NUIT, 0.1, 24 }, { 50, 50, 12, 30, NUIT, 0.1, 24 }, { 78, 50, 12, 30, NUIT, 0.1, 24 } },
		anneau = { { 50, 50, 84, 84, rgb(70, 236, 255) }, { 50, 50, 62, 62, C.VIOLET }, { 50, 50, 42, 42, NUIT } },
		batte = { rot = 40, { 50, 32, 24, 56, MIEL, 0.4 }, { 50, 70, 13, 40, MIEL, 0.3 }, { 50, 91, 20, 8, CUIR, 0.4 }, { 34, 18, 16, 5, GRIS_CLAIR }, { 66, 26, 16, 5, GRIS_CLAIR }, { 34, 36, 16, 5, GRIS_CLAIR }, { 66, 44, 16, 5, GRIS_CLAIR } },
		panneau = { { 50, 72, 9, 54, GRIS_CLAIR, 0.2 }, { 50, 32, 56, 56, SANG, 0.3 }, { 50, 32, 38, 9, OS, 0.2 } },
		guitare = { rot = 38, { 50, 74, 50, 42, SANG }, { 50, 54, 38, 32, SANG }, { 50, 30, 10, 52, CUIR, 0.2 }, { 50, 7, 20, 13, NUIT, 0.3 }, { 50, 76, 22, 6, GRIS_CLAIR, 0.3 }, { 50, 62, 22, 6, GRIS_CLAIR, 0.3 } },
		poele = { rot = -40, { 36, 50, 62, 62, ETEINT }, { 36, 50, 44, 44, NUIT }, { 82, 50, 36, 13, CUIR, 0.4 } },
		nuage = { { 32, 58, 42, 36, OS }, { 68, 58, 42, 36, OS }, { 50, 44, 50, 46, OS }, { 50, 66, 60, 24, OS }, { 88, 80, 12, 12, OS } },
		etoile = { { 50, 32, 22, 48, JAUNE, 0.5 }, { 50, 44, 88, 20, JAUNE, 0.5 }, { 36, 66, 20, 48, JAUNE, 0.5, 34 }, { 64, 66, 20, 48, JAUNE, 0.5, -34 }, { 50, 52, 40, 36, JAUNE, 0.4 } },
		arc = { { 50, 60, 92, 92, SANG }, { 50, 62, 72, 72, JAUNE }, { 50, 64, 52, 52, rgb(70, 150, 230) }, { 50, 66, 30, 30, NUIT }, { 50, 90, 100, 38, NUIT, 0 }, { 14, 74, 26, 18, OS }, { 86, 74, 26, 18, OS } },
		flamme = { { 50, 62, 62, 62, SANG }, { 46, 34, 30, 52, SANG, 0.5, -14 }, { 66, 44, 20, 40, SANG, 0.5, 18 }, { 50, 68, 40, 44, JAUNE }, { 50, 76, 20, 24, OS } },
		confetti = { { 20, 24, 20, 12, SANG, 0.1, 30 }, { 56, 18, 12, 22, JAUNE, 0.1, -20 }, { 82, 40, 20, 12, rgb(80, 180, 230), 0.1, 50 }, { 40, 50, 14, 24, rgb(90, 200, 110), 0.1, 24 }, { 70, 72, 22, 13, SANG, 0.1, -34 }, { 24, 80, 13, 22, JAUNE, 0.1, 40 }, { 50, 88, 12, 12, OS } },
		comete = { { 34, 66, 76, 16, JAUNE, 0.5, -45 }, { 26, 54, 46, 9, OS, 0.5, -45 }, { 46, 78, 46, 9, OS, 0.5, -45 }, { 68, 32, 44, 44, OS }, { 68, 32, 24, 24, JAUNE } },
		eclair = { { 46, 30, 20, 58, JAUNE, 0.1, 26 }, { 50, 51, 48, 16, JAUNE, 0.1, -8 }, { 55, 70, 18, 58, JAUNE, 0.1, 26 } },
		aurore = { { 22, 46, 18, 72, rgb(80, 220, 160), 0.5, 8 }, { 42, 54, 18, 78, rgb(90, 200, 220), 0.5, -6 }, { 62, 46, 18, 76, rgb(130, 130, 230), 0.5, 8 }, { 82, 54, 18, 66, rgb(80, 220, 160), 0.5, -6 } },
		bulle = { { 42, 56, 66, 66, rgb(120, 200, 240) }, { 42, 56, 48, 48, rgb(40, 70, 104) }, { 30, 44, 14, 14, OS }, { 80, 24, 28, 28, rgb(120, 200, 240) }, { 76, 20, 8, 8, OS } },
		flocon = { { 50, 50, 10, 92, OS, 0.5 }, { 50, 50, 10, 92, OS, 0.5, 60 }, { 50, 50, 10, 92, OS, 0.5, -60 }, { 50, 50, 26, 26, rgb(150, 210, 245) } },
		balle = { { 50, 50, 88, 88, OS }, { 22, 50, 9, 58, SANG, 0.5, 8 }, { 78, 50, 9, 58, SANG, 0.5, -8 } },
		patte = { { 50, 66, 52, 44, OS }, { 18, 42, 20, 28, OS, 0.5, -20 }, { 40, 26, 20, 30, OS, 0.5, -6 }, { 62, 26, 20, 30, OS, 0.5, 6 }, { 84, 42, 20, 28, OS, 0.5, 20 } },
		ressort = { { 50, 86, 76, 14, GRIS_CLAIR, 0.3 }, { 50, 70, 60, 11, JAUNE, 0.5, -10 }, { 50, 55, 60, 11, JAUNE, 0.5, 10 }, { 50, 40, 60, 11, JAUNE, 0.5, -10 }, { 50, 24, 76, 14, GRIS_CLAIR, 0.3 }, { 50, 8, 26, 12, OS, 0.5 } },
		camion = { { 40, 46, 70, 50, OS, 0.08 }, { 82, 56, 30, 34, JAUNE, 0.12 }, { 86, 50, 15, 15, NUIT, 0.1 }, { 26, 76, 26, 26, NUIT }, { 76, 76, 26, 26, NUIT }, { 26, 76, 10, 10, OS }, { 76, 76, 10, 10, OS } },
		fromage = { { 50, 60, 84, 46, JAUNE, 0.1 }, { 50, 42, 84, 12, OS, 0.3 }, { 30, 62, 15, 15, MIEL }, { 58, 70, 11, 11, MIEL }, { 74, 56, 13, 13, MIEL } },
		micro = { { 50, 36, 34, 56, C.CREME }, { 50, 60, 58, 8, C.CREME }, { 50, 76, 9, 26, C.CREME }, { 50, 90, 42, 9, C.CREME } },
		reglages = { { 50, 50, 18, 94, C.CREME, 0.2 }, { 50, 50, 94, 18, C.CREME, 0.2 }, { 50, 50, 18, 94, C.CREME, 0.2, 45 }, { 50, 50, 18, 94, C.CREME, 0.2, -45 }, { 50, 50, 66, 66, C.CREME }, { 50, 50, 28, 28, NUIT } },
		jouer = { plat = true, { 50, 50, 98, 98, JAUNE }, { 41, 50, 10, 50, NUIT }, { 57, 39.5, 48, 10, NUIT, 0.5, 31 }, { 57, 60.5, 48, 10, NUIT, 0.5, -31 }, { 49, 50, 18, 34, NUIT, 0.1 }, { 62, 50, 18, 16, NUIT, 0.3 } },
		chariot = { { 14, 20, 28, 10, JAUNE, 0.5 }, { 27, 42, 10, 54, JAUNE, 0.4, -14 }, { 60, 42, 66, 42, JAUNE, 0.12 }, { 59, 72, 60, 10, JAUNE, 0.5 }, { 42, 88, 18, 18, JAUNE }, { 78, 88, 18, 18, JAUNE }, { 46, 42, 5, 34, NUIT, 0 }, { 60, 42, 5, 34, NUIT, 0 }, { 74, 42, 5, 34, NUIT, 0 }, { 60, 42, 58, 5, NUIT, 0 } },
		ticket = { rot = -14, { 50, 50, 92, 54, C.CREME, 0.12 }, { 4, 50, 18, 18, NUIT }, { 96, 50, 18, 18, NUIT }, { 50, 50, 34, 9, NUIT, 0.3 }, { 50, 50, 9, 34, NUIT, 0.3 } },
		liasse = { rot = -16, { 54, 60, 82, 44, rgb(34, 116, 52), 0.1 }, { 50, 48, 84, 46, rgb(84, 204, 84), 0.1 }, { 50, 48, 24, 28, rgb(34, 116, 52) }, { 50, 48, 7, 18, OS, 0.3 }, { 50, 48, 16, 46, JAUNE, 0 } },
		plus = { { 50, 50, 78, 24, OS, 0.3 }, { 50, 50, 24, 78, OS, 0.3 } },
		cadeau = { -- une boîte rouge sombre, son couvercle, son ombre ; un ruban doré et son nœud
			{ 50, 68, 74, 56, rgb(116, 24, 32), 0.06 }, { 30, 68, 34, 56, rgb(150, 34, 42), 0.06 }, { 82, 68, 10, 56, rgb(84, 16, 24), 0.1 },
			{ 50, 46, 74, 5, rgb(66, 12, 18), 0 }, { 50, 37, 88, 17, rgb(172, 44, 50), 0.14 }, { 50, 31, 82, 4, rgb(208, 84, 84), 0.4 },
			{ 50, 68, 14, 56, rgb(204, 152, 58), 0 }, { 46, 68, 4, 56, rgb(240, 202, 118), 0 }, { 50, 37, 16, 17, rgb(224, 174, 78), 0 },
			{ 33, 17, 32, 19, rgb(204, 152, 58), 0.5, 26 }, { 67, 17, 32, 19, rgb(204, 152, 58), 0.5, -26 }, { 33, 18, 16, 8, rgb(122, 80, 24), 0.5, 26 }, { 67, 18, 16, 8, rgb(122, 80, 24), 0.5, -26 }, { 50, 23, 15, 14, rgb(240, 202, 118), 0.4 },
		},
		podium = { { 22, 74, 20, 40, C.CREME, 0.12 }, { 50, 54, 20, 80, C.CREME, 0.12 }, { 78, 66, 20, 56, C.CREME, 0.12 } },
		sac = { { 50, 30, 46, 46, OS }, { 50, 32, 24, 28, NUIT }, { 50, 64, 78, 60, rgb(150, 116, 74), 0.2 }, { 50, 41, 78, 13, OS, 0.3 } },
		piece = { { 50, 50, 90, 90, MIEL }, { 50, 50, 70, 70, JAUNE }, { 50, 50, 14, 38, MIEL }, { 31, 32, 9, 20, OS, 0.5, 40 } },
		couronne = { { 23, 46, 28, 28, JAUNE, 0.12, 45 }, { 50, 38, 36, 36, JAUNE, 0.12, 45 }, { 77, 46, 28, 28, JAUNE, 0.12, 45 }, { 50, 66, 78, 34, JAUNE, 0.2 }, { 50, 78, 78, 11, MIEL, 0.3 }, { 23, 24, 13, 13, SANG }, { 50, 12, 15, 15, JAUNE }, { 77, 24, 13, 13, SANG }, { 50, 60, 14, 14, SANG, 0.2, 45 }, { 28, 62, 9, 9, MOUSSE }, { 72, 62, 9, 9, MOUSSE } },
		bruit = barres(ROUILLE, { 44, 92, 66, 84 }),
		marche = barres(JAUNE, { 24, 46, 34, 40 }),
		courir = { { 34, 46, 36, 50, SANG, 0.3 }, { 60, 62, 66, 32, SANG, 0.5 }, { 53, 80, 86, 15, OS }, { 52, 52, 7, 20, OS, 0.5, 30 }, { 66, 56, 7, 18, OS, 0.5, 30 }, { 34, 24, 36, 10, OS, 0.4 } },
		poing = { { 50, 62, 78, 54, PEAU_, 0.35 }, { 21, 36, 20, 38, PEAU_ }, { 40, 32, 20, 40, PEAU_ }, { 60, 32, 20, 40, PEAU_ }, { 79, 36, 20, 38, PEAU_ }, { 30.5, 38, 3, 28, NUIT }, { 50, 36, 3, 32, NUIT }, { 69.5, 38, 3, 28, NUIT }, { 40, 63, 54, 4, NUIT, 0.5, -8 } },
		lampe = { rot = -35, { 32, 50, 52, 30, CUIR, 0.3 }, { 64, 50, 22, 46, JAUNE, 0.25 }, { 82, 50, 14, 46, JAUNE, 0.5 }, { 34, 44, 14, 8, OS } },
		doigt = { { 40, 38, 22, 62, PEAU_ }, { 56, 68, 56, 50, PEAU_, 0.4 }, { 52, 56, 3, 20, NUIT }, { 67, 56, 3, 20, NUIT } },
		oeil = { { 50, 50, 94, 62, OS }, { 50, 50, 44, 44, JAUNE }, { 50, 50, 22, 22, NUIT }, { 58, 41, 11, 11, OS } },
		gauche = { { 47, 34, 52, 19, OS, 0.5, -45 }, { 47, 66, 52, 19, OS, 0.5, 45 } },
		droite = { { 53, 34, 52, 19, OS, 0.5, 45 }, { 53, 66, 52, 19, OS, 0.5, -45 } },
		croix = { { 50, 50, 88, 23, OS, 0.5, 45 }, { 50, 50, 88, 23, OS, 0.5, -45 } },
		h_coche = { { 28, 62, 40, 13, OS, 0.5, 50 }, { 64, 44, 84, 13, OS, 0.5, -52 } },
		coche = { { 30, 60, 40, 21, MOUSSE, 0.5, 50 }, { 62, 47, 72, 21, MOUSSE, 0.5, -47 } },
		rate = { { 50, 50, 88, 23, ROUILLE, 0.5, 45 }, { 50, 50, 88, 23, ROUILLE, 0.5, -45 } },
		raton = { { 50, 56, 62, 64, rgb(236, 190, 150), 0.42 }, { 50, 30, 70, 38, rgb(52, 58, 78), 0.4 }, { 50, 42, 76, 12, rgb(34, 38, 54), 0.4 }, { 50, 57, 64, 17, rgb(24, 26, 36), 0.3 }, { 37, 57, 11, 9, OS, 0.5 }, { 63, 57, 11, 9, OS, 0.5 } }, -- un cambrioleur : bonnet et loup
		chaussettes = { { 36, 38, 26, 60, ROUILLE, 0.3 }, { 48, 72, 50, 26, ROUILLE, 0.5 }, { 36, 14, 30, 14, OS, 0.3 }, { 36, 34, 26, 8, OS, 0 }, { 36, 50, 26, 8, OS, 0 }, { 66, 72, 16, 22, OS } },
		energie = { { 50, 54, 46, 78, JAUNE, 0.15 }, { 50, 15, 38, 10, GRIS_CLAIR, 0.3 }, { 50, 93, 38, 8, GRIS_CLAIR, 0.3 }, { 46, 44, 12, 30, JAUNE, 0.2, 28 }, { 50, 55, 26, 10, JAUNE, 0.2 }, { 54, 66, 12, 30, JAUNE, 0.2, 28 } },
		crochet = { { 50, 60, 50, 56, rgb(96, 168, 150), 0.34 }, { 50, 70, 38, 30, rgb(168, 226, 200), 0.3 }, { 50, 27, 20, 20, rgb(96, 168, 150), 0.1 }, { 50, 12, 28, 14, CUIR, 0.3 }, { 34, 54, 6, 22, OS, 0.5 } }, -- le flacon de sels
		boule = { { 50, 60, 62, 62, MOUSSE }, { 42, 50, 14, 14, OS }, { 50, 24, 16, 14, CUIR, 0.2 }, { 24, 16, 18, 18, GRIS_CLAIR }, { 76, 14, 22, 22, GRIS_CLAIR }, { 54, 8, 14, 14, GRIS_CLAIR } },
		flair = { { 50, 60, 60, 44, rgb(110, 74, 58), 0.45 }, { 38, 62, 14, 20, NUIT }, { 62, 62, 14, 20, NUIT }, { 22, 22, 9, 30, SANG, 0.5, 20 }, { 50, 16, 9, 30, SANG, 0.5, -14 }, { 78, 22, 9, 30, SANG, 0.5, 20 } },
		cafe = { { 76, 58, 30, 34, OS }, { 76, 58, 14, 18, ROUILLE }, { 44, 62, 60, 54, OS, 0.2 }, { 44, 40, 54, 14, rgb(110, 70, 48) }, { 34, 16, 6, 22, OS, 0.5, 14 }, { 52, 14, 6, 22, OS, 0.5, -14 } },
		maison = { { 50, 42, 60, 60, SANG, 0.1, 45 }, { 50, 68, 64, 50, OS, 0.12 }, { 50, 78, 20, 30, CUIR, 0.3 }, { 30, 62, 13, 13, JAUNE, 0.2 }, { 70, 62, 13, 13, JAUNE, 0.2 } },
	}
	-- Dessins du HUD : à plat, sans contour, os sur charbon. `T` = un trait épais d'un point à un autre.
	do
		local H = UI.H
		local N, F, J = H.CHARBON, H.OS, H.JAUNE
		local function T(x1, y1, x2, y2, e, couleur)
			local dx, dy = x2 - x1, y2 - y1
			return { (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + e, e, couleur or F, 0.5, math.deg(math.atan2(dy, dx)) }
		end
		local GRIS_R, MASQUE = rgb(169, 164, 178), rgb(43, 39, 49)
		-- Tête de raton : libre, à terre (yeux en croix) ou capturé (yeux fermés).
		local function tete(yeux)
			local d = {
				{ 22, 23, 30, 30, GRIS_R, 0.12, 30 }, { 78, 23, 30, 30, GRIS_R, 0.12, -30 }, { 23, 25, 15, 15, N, 0.12, 30 }, { 77, 25, 15, 15, N, 0.12, -30 },
				{ 15, 62, 26, 26, GRIS_R, 0.12, 45 }, { 85, 62, 26, 26, GRIS_R, 0.12, 45 }, { 50, 53, 82, 72, GRIS_R, 0.48 },
				{ 30, 51, 40, 36, F, 0.5, -14 }, { 70, 51, 40, 36, F, 0.5, 14 }, { 30, 55, 36, 25, MASQUE, 0.5, -14 }, { 70, 55, 36, 25, MASQUE, 0.5, 14 },
				{ 50, 73, 32, 28, F, 0.5 }, { 50, 67, 17, 12, N, 0.5 },
			}
			for _, o in yeux do
				table.insert(d, o)
			end
			d.plat = true
			return d
		end
		local function deux(f)
			local l = {}
			for _, x in { 32, 68 } do
				for _, o in f(x) do
					table.insert(l, o)
				end
			end
			return l
		end
		for nom, d in {
			h_libre = tete(deux(function(x)
				return { { x, 54, 15, 15, F }, { x + (x < 50 and 1.5 or -1.5), 54, 7, 7, N } }
			end)),
			h_terre = tete(deux(function(x)
				return { T(x - 5, 49, x + 5, 59, 4.5), T(x + 5, 49, x - 5, 59, 4.5) }
			end)),
			h_pris = tete(deux(function(x)
				return { T(x - 7, 53, x, 57, 4), T(x, 57, x + 7, 53, 4) }
			end)),
			h_coeur = { { 32, 36, 42, 42, H.ROUGE }, { 68, 36, 42, 42, H.ROUGE }, { 50, 50, 46, 46, H.ROUGE, 0.1, 45 } },
			h_butin = { { 50, 63, 78, 62, F, 0.42 }, { 50, 42, 40, 30, F, 0.3 }, { 50, 24, 40, 14, F, 0.3 }, { 38, 17, 13, 18, F, 0.3, -24 }, { 62, 17, 13, 18, F, 0.3, 24 } },
			h_perso = { { 50, 29, 42, 42, F, 0.5 }, { 50, 78, 78, 44, F, 0.42 } },
			h_patte = { { 50, 68, 46, 38, F, 0.5 }, { 18, 46, 19, 26, F, 0.5, -18 }, { 39, 27, 19, 27, F }, { 62, 27, 19, 27, F }, { 83, 46, 19, 26, F, 0.5, 18 } },
			h_micro = { { 50, 34, 28, 48, F }, T(26, 46, 30, 62, 7), T(30, 62, 42, 71, 7), T(42, 71, 58, 71, 7), T(58, 71, 70, 62, 7), T(70, 62, 74, 46, 7), T(50, 74, 50, 90, 7), T(36, 91, 64, 91, 7) },
			h_camion = { { 37, 47, 62, 46, F, 0.12 }, { 80, 55, 28, 30, F, 0.22 }, { 84, 49, 14, 13, N, 0.2 }, { 50, 70, 88, 9, F, 0.3 }, { 28, 76, 25, 25, N, 0.5 }, { 28, 76, 17, 17, F, 0.5 }, { 76, 76, 25, 25, N, 0.5 }, { 76, 76, 17, 17, F, 0.5 }, { 37, 46, 5, 34, N } },
			h_poubelle = { { 50, 63, 60, 62, F, 0.14 }, T(15, 26, 85, 26, 11), { 50, 14, 30, 12, F, 0.3 }, T(38, 46, 39, 80, 5, N), T(50, 46, 50, 80, 5, N), T(62, 46, 61, 80, 5, N) },
			h_fleche = { T(50, 14, 50, 86, 13), T(50, 14, 22, 44, 13), T(50, 14, 78, 44, 13) },
			-- Le Bouffon
			confettis = { { 24, 24, 18, 12, F, 0.1, 30 }, { 56, 16, 18, 12, F, 0.1, -20 }, { 82, 30, 18, 12, F, 0.1, 50 }, { 38, 48, 18, 12, F, 0.1, -40 }, { 70, 54, 18, 12, F, 0.1, 15 }, { 20, 72, 18, 12, F, 0.1, 10 }, { 50, 78, 18, 12, F, 0.1, 60 }, { 80, 82, 18, 12, F, 0.1, -30 } },
			reverence = { { 74, 34, 26, 26, F }, T(64, 42, 36, 46, 18), T(36, 46, 34, 70, 13), T(34, 70, 36, 92, 10), T(36, 60, 14, 90, 10), T(62, 48, 70, 72, 8), T(80, 20, 94, 8, 8), T(70, 20, 64, 6, 8) },
			ressort = { { 50, 78, 66, 38, F, 0.08 }, { 50, 78, 16, 16, N, 0, 45 }, T(38, 56, 62, 50, 7), T(62, 50, 38, 44, 7), T(38, 44, 62, 38, 7), { 50, 22, 32, 30, F }, { 44, 20, 6, 8, N }, { 56, 20, 6, 8, N } },
			noeud = { { 25, 42, 40, 36, F, 0.3, 14 }, { 75, 42, 40, 36, F, 0.3, -14 }, { 24, 42, 16, 14, N, 0.4 }, { 76, 42, 16, 14, N, 0.4 }, { 50, 42, 20, 24, F, 0.3 }, T(44, 54, 30, 90, 11), T(56, 54, 70, 90, 11) },
			pantin = { T(16, 10, 84, 10, 9), T(22, 12, 26, 52, 3), T(50, 12, 50, 26, 3), T(78, 12, 74, 52, 3), { 50, 36, 24, 24, F }, { 50, 60, 24, 28, F, 0.2 }, T(42, 54, 26, 52, 7), T(58, 54, 74, 52, 7), T(44, 72, 38, 94, 8), T(56, 72, 64, 92, 8) },
			marotte = { T(30, 92, 52, 50, 10), { 58, 36, 32, 34, F }, { 52, 34, 6, 9, N }, { 64, 34, 6, 9, N }, T(46, 24, 26, 16, 10), T(58, 20, 60, 4, 10), T(70, 24, 90, 18, 10), { 22, 20, 13, 13, F }, { 92, 24, 13, 13, F } },
			-- La Créature
			glisse = { { 68, 34, 24, 28, F }, T(60, 46, 42, 74, 13), T(58, 50, 88, 58, 7), T(6, 88, 80, 88, 7), T(4, 40, 34, 40, 6), T(2, 56, 28, 56, 6), T(6, 72, 24, 72, 6) },
			flaque = { { 50, 76, 90, 32, F, 0.5 }, { 50, 76, 64, 17, N, 0.5 }, T(36, 74, 30, 38, 8), T(46, 74, 44, 26, 8), T(56, 74, 58, 26, 8), T(66, 74, 72, 38, 8) },
			moisi = { { 40, 42, 44, 40, F, 0.45 }, { 66, 58, 42, 40, F, 0.45 }, { 32, 70, 28, 26, F, 0.5 }, { 72, 28, 20, 20, F }, { 38, 40, 14, 14, N }, { 68, 60, 16, 16, N }, { 52, 74, 8, 8, N }, { 90, 40, 9, 9, F }, { 14, 52, 9, 9, F } },
			neon = { { 50, 50, 92, 22, F, 0.3, -18 }, { 50, 50, 66, 8, N, 0.4, -18 }, T(30, 10, 38, 26, 7), T(56, 4, 56, 20, 7), T(44, 80, 44, 96, 7), T(68, 74, 76, 90, 7) },
			griffes = { T(20, 12, 34, 90, 11), T(44, 8, 52, 94, 12), T(68, 10, 72, 90, 11), T(90, 18, 88, 74, 9) },
			-- Cerf
			flair = { { 50, 38, 86, 40, F, 0.5 }, { 50, 54, 58, 42, F, 0.4 }, { 30, 40, 17, 14, N, 0.5, 24 }, { 70, 40, 17, 14, N, 0.5, -24 }, T(50, 56, 50, 72, 5, N), T(18, 72, 14, 80, 7), T(14, 80, 18, 92, 7), T(82, 72, 86, 80, 7), T(86, 80, 82, 92, 7) },
			charge = { { 68, 62, 38, 34, F, 0.3, 14 }, { 84, 72, 30, 22, F, 0.4, 24 }, { 72, 58, 8, 8, N }, T(60, 46, 54, 26, 8), T(54, 26, 38, 14, 8), T(55, 30, 66, 10, 7), T(74, 46, 82, 28, 8), T(82, 28, 97, 22, 7), T(82, 28, 80, 9, 7), T(8, 48, 36, 48, 8), T(3, 64, 34, 64, 8), T(14, 80, 42, 80, 8) },
			piege = { T(8, 66, 20, 82, 10), T(20, 82, 50, 88, 10), T(50, 88, 80, 82, 10), T(80, 82, 92, 66, 10), { 22, 62, 20, 20, F, 0.06, 45 }, { 41, 70, 20, 20, F, 0.06, 45 }, { 59, 70, 20, 20, F, 0.06, 45 }, { 78, 62, 20, 20, F, 0.06, 45 }, T(22, 60, 26, 42, 8), T(41, 68, 43, 50, 8), T(59, 68, 57, 50, 8), T(78, 60, 74, 42, 8), T(8, 66, 6, 34, 8), T(92, 66, 94, 34, 8), T(50, 20, 50, 36, 8), T(42, 30, 50, 38, 8), T(58, 30, 50, 38, 8) },
			cadenas = { { 50, 34, 44, 52, F, 0.5 }, { 50, 37, 24, 34, N, 0.5 }, { 50, 66, 60, 46, F, 0.16 }, { 50, 61, 15, 15, N }, { 50, 72, 7, 18, N }, T(6, 58, 14, 58, 9), T(6, 76, 14, 76, 9), T(86, 58, 94, 58, 9), T(86, 76, 94, 76, 9) },
			embuscade = { T(8, 28, 42, 46, 9), T(92, 28, 58, 46, 9), { 27, 58, 42, 24, F, 0.5, 20 }, { 73, 58, 42, 24, F, 0.5, -20 }, { 31, 58, 9, 16, N }, { 69, 58, 9, 16, N }, { 34, 86, 8, 8, F }, { 50, 86, 8, 8, F }, { 66, 86, 8, 8, F } },
			hache = { T(26, 90, 64, 22, 10), { 60, 30, 30, 30, F, 0.12, 30 }, { 74, 42, 24, 48, F, 0.4, 30 }, { 58, 52, 14, 16, N, 0.5, 30 } },
			-- Ratons
			oeil = { { 27, 48, 48, 42, F, 0.5, 12 }, { 73, 48, 48, 42, F, 0.5, -12 }, { 50, 46, 24, 18, F, 0.4 }, { 28, 48, 24, 24, N }, { 72, 48, 24, 24, N }, { 32, 44, 9, 9, H.JAUNE }, { 76, 44, 9, 9, H.JAUNE } },
			poing = { { 50, 66, 66, 52, F, 0.36 }, { 24, 42, 17, 40, F }, { 41, 36, 17, 44, F }, { 59, 36, 17, 44, F }, { 76, 42, 17, 40, F }, T(24, 24, 22, 8, 7), T(41, 16, 41, 3, 7), T(59, 16, 59, 3, 7), T(76, 24, 78, 8, 7), T(32.5, 38, 32.5, 54, 4, N), T(50, 34, 50, 54, 4, N), T(67.5, 38, 67.5, 54, 4, N) },
			boule = { { 46, 62, 60, 60, F }, { 64, 32, 20, 18, F, 0.2, 40 }, T(70, 24, 78, 14, 6), T(78, 14, 88, 18, 6), { 91, 20, 13, 13, H.JAUNE }, T(30, 58, 38, 53, 5, N), T(38, 53, 50, 59, 5, N), T(50, 59, 60, 54, 5, N), T(30, 72, 38, 67, 5, N), T(38, 67, 50, 73, 5, N), T(50, 73, 60, 68, 5, N) },
			fromage = { { 50, 70, 88, 34, F, 0.08 }, T(12, 52, 70, 22, 10), T(70, 22, 90, 36, 10), { 60, 44, 56, 22, F, 0.1 }, { 78, 40, 28, 30, F, 0.2 }, T(26, 52, 88, 52, 10), { 30, 72, 16, 16, N }, { 64, 76, 17, 17, N }, { 66, 42, 14, 14, N } },
			force = { { 13, 50, 14, 46, F, 0.3 }, { 28, 50, 14, 70, F, 0.3 }, { 50, 50, 36, 12, F, 0.2 }, { 72, 50, 14, 70, F, 0.3 }, { 87, 50, 14, 46, F, 0.3 } },
			ombre = { { 50, 42, 66, 66, F }, { 50, 62, 66, 40, F, 0 }, { 28, 84, 20, 20, F }, { 50, 84, 20, 20, F }, { 72, 84, 20, 20, F }, { 38, 42, 13, 18, N }, { 62, 42, 13, 18, N } },
			megaphone = { rot = -15, { 24, 52, 28, 30, F, 0.2 }, { 50, 52, 30, 48, F, 0.1 }, { 72, 52, 16, 74, F, 0.2 }, { 34, 76, 13, 28, F, 0.2, 12 }, { 92, 34, 14, 7, H.JAUNE, 0.5, -30 }, { 94, 52, 14, 7, H.JAUNE, 0.5 }, { 92, 70, 14, 7, H.JAUNE, 0.5, 30 } },
			marteau = { T(50, 40, 50, 94, 12), { 50, 26, 72, 32, F, 0.16 }, { 22, 26, 5, 32, N, 0 } , { 78, 26, 5, 32, N, 0 } },
			-- Le menu de la place, tout en jaune
			h_boutique = { { 50, 28, 84, 24, J, 0.2 }, { 18, 42, 21, 22, J }, { 39.5, 42, 21, 22, J }, { 60.5, 42, 21, 22, J }, { 82, 42, 21, 22, J }, { 50, 72, 74, 40, J, 0.08 }, { 64, 76, 20, 32, N, 0.1 }, { 35, 70, 22, 18, N, 0.1 }, T(29, 34, 29, 44, 3, N), T(50, 34, 50, 44, 3, N), T(71, 34, 71, 44, 3, N) },
			h_sacados = { { 50, 20, 36, 28, J, 0.5 }, { 50, 22, 20, 16, N, 0.5 }, { 50, 60, 72, 66, J, 0.28 }, { 50, 74, 46, 26, N, 0.16 }, { 50, 73, 36, 15, J, 0.2 }, T(24, 50, 76, 50, 6, N), { 50, 54, 14, 14, J, 0.3 } },
			h_quete = { { 50, 54, 68, 82, J, 0.1 }, { 50, 14, 36, 18, J, 0.3 }, T(46, 38, 72, 38, 7, N), T(46, 57, 72, 57, 7, N), T(46, 76, 72, 76, 7, N), T(26, 38, 30, 42, 5, N), T(30, 42, 37, 33, 5, N), T(26, 57, 30, 61, 5, N), T(30, 61, 37, 52, 5, N), { 31, 76, 10, 10, N } },
			h_rouage = { { 50, 50, 20, 94, J, 0.2 }, { 50, 50, 94, 20, J, 0.2 }, { 50, 50, 20, 94, J, 0.2, 45 }, { 50, 50, 20, 94, J, 0.2, -45 }, { 50, 50, 68, 68, J }, { 50, 50, 28, 28, N } },
			h_amis = { { 34, 32, 34, 34, J, 0.5 }, { 34, 74, 58, 38, J, 0.42 }, { 72, 36, 28, 28, J, 0.5 }, { 80, 73, 36, 32, J, 0.42 } },
			h_porte = { { 34, 50, 50, 88, J, 0.08 }, { 48, 52, 8, 14, N, 0.3 }, T(66, 50, 94, 50, 9, J), T(82, 36, 95, 50, 9, J), T(82, 64, 95, 50, 9, J) },
			h_piece = { { 50, 50, 92, 92, F, 0.5 }, { 50, 50, 72, 72, N, 0.5 }, { 50, 50, 58, 58, F, 0.5 }, { 50, 50, 10, 34, N, 0.4 } },
			h_appat = { { 50, 58, 70, 70, F, 0.5 }, { 50, 58, 50, 50, N, 0.5 }, { 50, 58, 38, 38, F, 0.5 }, T(50, 4, 50, 22, 7), T(50, 4, 64, 4, 7) },
			h_trophee = { { 50, 30, 50, 44, J, 0.1 }, { 50, 44, 50, 34, J, 0.5 }, T(24, 20, 10, 24, 7, J), T(10, 24, 16, 42, 7, J), T(16, 42, 30, 48, 7, J), T(76, 20, 90, 24, 7, J), T(90, 24, 84, 42, 7, J), T(84, 42, 70, 48, 7, J), { 50, 68, 12, 24, J }, { 50, 86, 46, 14, J, 0.2 }, { 50, 32, 14, 14, N } },
			lancer = { { 40, 62, 46, 46, F }, T(66, 38, 88, 16, 9), T(88, 16, 68, 16, 9), T(88, 16, 88, 36, 9) },
			-- Actions des boutons tactiles
			courir = { { 34, 56, 34, 40, F, 0.3, -8 }, { 60, 68, 58, 24, F, 0.5 }, T(20, 86, 90, 86, 8), T(4, 40, 22, 40, 7), T(2, 56, 14, 56, 7) },
			danse = { { 36, 76, 36, 26, F, 0.5, -16 }, T(52, 74, 52, 16, 9), T(52, 16, 80, 28, 12), T(80, 28, 80, 42, 8) },
			lampe = { rot = -35, { 30, 50, 50, 24, F, 0.3 }, { 62, 50, 18, 40, F, 0.25 }, { 84, 50, 14, 38, H.JAUNE, 0.5 }, { 32, 47, 14, 6, N } },
		} do
			d.plat = true
			ICONES[nom:sub(1, 2) == "h_" and nom or "h_" .. nom] = d
		end
		-- Le butin, en couleurs : ce qui dépasse du sac et ce qui remplit les cases.
		local OR, OR_S, BOIS, ACI = rgb(255, 190, 60), rgb(196, 130, 30), rgb(140, 90, 54), rgb(176, 178, 190)
		for nom, d in {
			["Télé"] = { T(40, 20, 28, 4, 5, ACI), T(58, 20, 72, 4, 5, ACI), { 50, 54, 88, 66, BOIS, 0.12 }, { 42, 54, 60, 50, rgb(124, 188, 206), 0.16 }, { 84, 42, 10, 10, OR }, { 84, 60, 10, 10, OR }, T(28, 46, 40, 38, 5) },
			["Tableau de maître"] = { { 50, 50, 78, 92, OR, 0.06 }, { 50, 50, 58, 72, rgb(70, 92, 110), 0.03 }, { 50, 66, 40, 30, rgb(48, 62, 50), 0.5 }, { 50, 46, 22, 26, F } },
			["Sac de billets"] = { { 50, 62, 80, 66, rgb(156, 104, 58), 0.4 }, { 38, 20, 34, 24, rgb(104, 186, 96), 0.08, -14 }, { 62, 20, 34, 24, rgb(104, 186, 96), 0.08, 12 }, { 50, 34, 50, 12, OR, 0.4 }, T(58, 52, 44, 54, 6), T(44, 54, 56, 66, 6), T(56, 66, 42, 72, 6), T(50, 46, 50, 80, 4) },
			["Coffret à bijoux"] = { { 50, 68, 88, 46, rgb(150, 40, 74), 0.1 }, { 50, 38, 88, 32, rgb(176, 54, 90), 0.3 }, { 50, 54, 88, 8, OR, 0 }, { 50, 60, 18, 20, OR, 0.2 }, { 50, 62, 6, 9, N } },
			["Console"] = { { 50, 54, 92, 44, rgb(236, 232, 240), 0.5 }, { 26, 54, 26, 8, N, 0.3 }, { 26, 54, 8, 26, N, 0.3 }, { 70, 60, 12, 12, H.ROUGE }, { 84, 48, 12, 12, rgb(90, 150, 210) } },
			["Jerrican"] = { { 50, 58, 66, 74, rgb(206, 48, 44), 0.12 }, { 40, 16, 36, 12, rgb(206, 48, 44), 0.3 }, { 76, 18, 14, 20, N, 0.2 }, T(34, 44, 66, 76, 7, rgb(140, 24, 26)), T(66, 44, 34, 76, 7, rgb(140, 24, 26)) },
			["Meule de fromage"] = { { 50, 54, 86, 80, OR }, { 50, 54, 66, 60, rgb(255, 214, 110) }, { 38, 44, 14, 14, OR_S }, { 62, 52, 18, 18, OR_S }, { 44, 70, 12, 12, OR_S } },
			["Grille-pain"] = { { 36, 26, 24, 34, rgb(206, 150, 84), 0.3 }, { 62, 26, 24, 34, rgb(206, 150, 84), 0.3 }, { 50, 62, 86, 58, ACI, 0.26 }, { 50, 40, 66, 7, N, 0.4 }, { 88, 62, 10, 20, N, 0.3 }, { 30, 58, 22, 7, F, 0.5 } },
			["Vase Ming"] = { { 50, 60, 72, 66, F }, { 50, 60, 72, 16, rgb(52, 92, 200), 0.3 }, { 50, 22, 30, 26, F, 0.1 }, { 50, 9, 46, 11, rgb(52, 92, 200), 0.4 }, { 50, 93, 42, 10, rgb(52, 92, 200), 0.3 } },
			["Gramophone"] = { { 40, 82, 66, 28, BOIS, 0.12 }, { 40, 64, 56, 9, N }, T(24, 62, 30, 36, 8, OR_S), { 58, 32, 64, 54, OR, 0.5, -24 }, { 64, 29, 40, 32, OR_S, 0.5, -24 } },
			["Pendule"] = { { 50, 54, 68, 78, BOIS, 0.1 }, { 50, 14, 84, 12, rgb(92, 58, 40), 0.2 }, { 50, 94, 84, 12, rgb(92, 58, 40), 0.2 }, { 50, 46, 50, 50, F }, T(50, 46, 50, 30, 6, N), T(50, 46, 61, 51, 6, N) },
			["Trophée de bowling"] = { { 50, 90, 60, 14, N, 0.2 }, { 50, 76, 14, 24, OR_S, 0.1 }, { 50, 44, 48, 54, OR, 0.42 }, { 50, 24, 56, 14, OR, 0.3 }, T(22, 30, 20, 48, 7, OR), T(20, 48, 34, 58, 7, OR), T(78, 30, 80, 48, 7, OR), T(80, 48, 66, 58, 7, OR), { 42, 40, 9, 24, rgb(255, 226, 150) } },
			["Lingots d'or"] = { { 30, 74, 46, 24, OR_S, 0.12 }, { 74, 74, 42, 24, OR_S, 0.12 }, { 52, 48, 46, 24, OR, 0.12 }, { 52, 43, 34, 7, rgb(255, 226, 150), 0.3 }, { 30, 69, 34, 7, OR, 0.3 }, { 74, 69, 30, 7, OR, 0.3 } },
			["Violon"] = { { 50, 70, 56, 48, rgb(168, 84, 40), 0.5 }, { 50, 46, 42, 34, rgb(168, 84, 40), 0.5 }, { 50, 26, 10, 44, N, 0.2 }, { 50, 8, 18, 12, BOIS, 0.4 }, { 50, 66, 24, 6, F, 0.3 }, { 50, 80, 12, 18, N, 0.2 }, T(88, 12, 82, 90, 5, F) },
			["Œuf de tsar"] = { { 50, 46, 62, 80, rgb(40, 120, 100), 0.5 }, { 50, 46, 60, 10, OR, 0.3 }, { 50, 46, 14, 14, F, 0.1, 45 }, { 50, 24, 40, 6, OR, 0.3 }, { 50, 68, 44, 6, OR, 0.3 }, { 50, 90, 44, 12, OR_S, 0.3 }, { 50, 5, 12, 12, H.ROUGE } },
			["Chandelier d'argent"] = { { 50, 90, 50, 12, ACI, 0.4 }, { 50, 66, 9, 44, ACI }, { 50, 46, 76, 8, ACI, 0.5 }, { 14, 32, 11, 26, F, 0.2 }, { 50, 28, 11, 30, F, 0.2 }, { 86, 32, 11, 26, F, 0.2 }, { 14, 13, 9, 14, OR }, { 50, 7, 9, 14, OR }, { 86, 13, 9, 14, OR } },
			["Nain de jardin"] = { { 50, 78, 62, 40, rgb(64, 94, 140), 0.4 }, { 50, 46, 44, 34, rgb(222, 164, 130), 0.5 }, { 50, 62, 46, 34, F, 0.5 }, { 50, 32, 56, 12, rgb(182, 44, 44), 0.5 }, { 50, 21, 36, 22, rgb(182, 44, 44), 0.4 }, { 54, 9, 16, 18, rgb(182, 44, 44), 0.5 }, { 41, 44, 6, 7, N }, { 59, 44, 6, 7, N } },
			["Appareil photo"] = { { 50, 58, 90, 60, rgb(58, 54, 58), 0.12 }, { 50, 32, 90, 14, ACI, 0.3 }, { 50, 20, 34, 16, ACI, 0.2 }, { 50, 62, 48, 48, ACI }, { 50, 62, 36, 36, N }, { 50, 62, 22, 22, rgb(90, 128, 190) }, { 44, 56, 7, 7, F }, { 82, 20, 12, 10, H.ROUGE, 0.3 } },
			["Jambon entier"] = { { 40, 56, 72, 62, rgb(186, 88, 70), 0.5, -20 }, { 26, 62, 36, 46, rgb(236, 190, 174), 0.5, -20 }, { 26, 62, 18, 26, rgb(200, 96, 82), 0.5, -20 }, T(68, 38, 88, 22, 11, F), { 88, 15, 14, 14, F }, { 94, 25, 14, 14, F } },
			["Poisson qui chante"] = { { 50, 50, 94, 72, BOIS, 0.2 }, { 46, 48, 58, 34, rgb(104, 140, 112), 0.5 }, { 46, 56, 46, 16, F, 0.5 }, { 80, 38, 20, 14, rgb(76, 106, 86), 0.3, -40 }, { 80, 58, 20, 14, rgb(76, 106, 86), 0.3, 40 }, { 28, 44, 9, 9, N }, { 50, 78, 30, 8, OR, 0.2 } },
		} do
			d.plat = true
			ICONES[nom] = d
		end
	end
	return ICONES
end
CONFIG.Mots = [==[
Facile|Easy
Normal|Normal
Cauchemar|Nightmare
Commande spéciale|Special order
{x} : payé triple|{x}: pays triple
Quartier en panne|Blackout
Le courant saute souvent, voleurs payés x1,25|The power keeps failing, thieves earn x1.25
Oreilles fines|Sharp ears
On entend les voleurs de plus loin, voleurs payés x1,3|Thieves are heard from farther, they earn x1.3
Une maison, un chasseur, et toute la nuit devant toi. Viens, je te montre le hall.|One house, one hunter, and the whole night ahead. Come on, let me show you the hall.
Ouvre cette page pour voir tes objectifs et gagner des récompenses.|Open this page to see your goals and earn rewards.
Tiens jusqu'à 0:00. S'il te touche, tu es pris. Marcher est presque silencieux ; courir [courir] fait du bruit.|Last until 0:00. If he touches you, you're caught. Walking is almost silent; running [courir] makes noise.
Gagne des pièces en tenant le plus longtemps possible, et en récoltant du butin.|Earn coins by holding out as long as you can, and by gathering loot.
La partie démarre à la fin du compte à rebours. Bonne chance !|The round starts when the countdown ends. Good luck!
Préparation|Getting ready
Survie|Survival
Récompenses|Rewards
Préparation  •  {n} / {n}|Getting ready  •  {n} / {n}
Survie  •  {n} / {n}|Survival  •  {n} / {n}
Récompenses  •  {n} / {n}|Rewards  •  {n} / {n}
Une maison, un chasseur, et toute la nuit devant toi. Le tour du hall prend une minute.|One house, one hunter, and the whole night ahead. The hall tour takes one minute.
Commencer|Start
Vote pour la carte|Vote for the map
Vote pour un lieu|Vote for a place
Clique sur une photo. À la fin du compte à rebours, la partie part toute seule.|Click a photo. When the countdown ends, the round starts by itself.
Ouvre les tâches|Open the quests
Clique sur le bouton éclairé.|Click the lit button.
Finis-en une pendant tes parties, puis reviens ici prendre ses pièces.|Finish one during your rounds, then come back here for its coins.
Tiens jusqu'à 0:00|Last until 0:00
En marchant, on t'entend à peine ; en courant, de loin. S'il te touche, tu perds la moitié de ton butin. Tu ne te relèves qu'une fois.|Walking, he barely hears you; running, from far away. If he touches you, you lose half your loot. You only get back up once.
Courir|Run
Plonger|Dive
Se cacher|Hide
Ne reste pas en place|Don't stay in one place
Toutes les 45 secondes, le chasseur voit où étaient tous les voleurs, même à travers les murs.|Every 45 seconds, the hunter sees where every thief was, even through walls.
Billets, montres, coffrets : ce que tu voles devient des pièces, et chaque seconde tenue aussi. Dépense-les à la boutique.|Cash, watches, boxes: what you steal turns into coins, and so does every second you last. Spend them at the shop.
Terminer|Finish
Tutoriel|Tutorial
Espace x2|Space x2
Saut x2|Jump x2
Toucher|Tap
Séjour|Lounge
Bibliothèque|Library
Réception|Reception
Nef|Nave
Cloître|Cloister
Colonnes|Columns
Bureaux|Offices
Piscines|Pools
Hôtel|Hotel
Choisis d'abord un lieu pour choisir sa version|Pick a place first to choose its version
Prochaine partie : {x}|Next round: {x}
Version au hasard|Random version
Montre-moi|Show me
aucune réponse|no answer
Choisis le lieu|Pick the place
Clique sur une photo pour voter. Le lieu le plus demandé gagne.|Click a photo to vote. The most wanted place wins.
Tes pièces|Your coins
Tu en gagnes en tenant le plus longtemps possible, et en volant.|You earn them by holding out as long as you can, and by stealing.
Voleur ou chasseur ?|Thief or hunter?
Un tirage désigne le chasseur. Ta chance est écrite ici ; un clic change ton rôle.|A draw picks the hunter. Your odds are written here; one click changes your role.
Les tâches|Quests
Ouvre cette page.|Open this page.
Dès qu'une est finie, viens l'encaisser ici.|When one is done, come and cash it in here.
Cette croix ferme la fenêtre. La touche M aussi.|This cross closes the window. So does the M key.
Dans la maison|In the house
Tiens jusqu'à 0:00. S'il te touche, tu es pris. Marcher ne s'entend presque pas ; courir ({courir}), si.|Last until 0:00. If he touches you, you're caught. Walking is almost silent; running ({courir}) is not.
Il te voit|He sees you
Toutes les 45 secondes, il voit où vous étiez tous. Ne reste jamais en place.|Every 45 seconds, he sees where you all were. Never stay in one place.
Suis la lumière. Un tour gratuit par heure.|Follow the light. One free spin every hour.
Plus tard|Later
À toi|Your turn
Le départ|Departure
La partie part toute seule, à la fin du compte à rebours. Bonne nuit.|The round starts by itself when the countdown ends. Good night.
Passer le guide|Skip the guide
Le toucher suffit à le prendre|Touching a thief is enough to catch them
Toutes les 45 s, tu vois où ils étaient|Every 45 s, you see where they were
Un manoir de chasse, sous la neige ou sous la pluie.|A hunting manor, in the snow or the rain.
Pièges mortels|Deadly traps
Un seul piège à loup et tu es pris, voleurs payés x1,25|One bear trap and you're caught, thieves earn x1.25
Maison vidée|Empty house
le grand séjour|the great hall
la bibliothèque|the library
la salle de réception|the banquet hall
la nef|the nave
le cloître|the cloister
la salle aux colonnes|the hall of pillars
les bureaux|the offices
les piscines|the pools
l'hôtel|the hotel
Le manoir|The Manor
Le château hanté|The Haunted Castle
Le château|The Castle
Les Backrooms|The Backrooms
Tout est tombé d'un camion, {nom}. Le mien.|It all fell off a truck, {nom}. Mine.
Satisfait ou satisfait. Je rembourse pas.|Satisfaction or satisfaction. No refunds.
Un chapeau, ça protège de rien. Mais on meurt élégant.|A hat protects you from nothing. But you die stylish.
Tu me ramènes le trône du château, je te fais un prix.|Bring me the castle's throne and I'll cut you a deal.
Le moteur ? Il marche. C'est la voiture qui manque.|The engine? Works fine. It's the car that's missing.
Essaie devant le miroir. Lui, il ment pas.|Try it in the mirror. The mirror doesn't lie.
J'ai réparé la lampe. Enfin, elle clignote moins.|I fixed the lamp. Well, it flickers less.
Si ça fait « clic », recule.|If it goes "click", step back.
T'es sur la liste ? Moi non plus.|You on the list? Me neither.
Marche doucement, {nom}. Celui qui court, on l'entend. Celui qu'on entend, on le retrouve pas.|Walk softly, {nom}. Runners get heard. The ones who get heard never get found.
Le Vieux|The Old One
J'étais cinq, dans mon équipe. J'ai toujours la clé du fourgon.|There were five of us on my crew. I still have the van key.
Quand la maison se tait, compte jusqu'à trois. Puis cours.|When the house goes quiet, count to three. Then run.
Il ne chasse pas pour manger. Il chasse pour que ça se taise.|He doesn't hunt to eat. He hunts to make it quiet.
Les Backrooms ? J'y ai laissé une chaussure. Elle marche encore.|The Backrooms? I left a shoe there. It's still walking.
Toucher|Touch
Pattes agiles|Quick paws
Vitesse|Speed
Ressorts|Springs
Hauteur de saut|Jump height
Griffes|Claws
Prise|Grip
Dos solide|Strong back
Poids du butin|Loot weight
Flair|Scent
Montre les traces, fait briller les voleurs proches|Shows tracks, makes nearby thieves glow
Charge|Charge
Fonce. Attention aux murs|Rush. Mind the walls
Piège|Trap
Immobilise un voleur|Pins a thief
Cadenas|Padlock
Enchaîne le butin proche|Chains nearby loot
Embuscade|Ambush
Silence total : il ne t'entend pas venir|Total silence: they won't hear you coming
Le cerf|The Deer
un cerf affamé|a starving deer
Des bandits fouillent ta maison. Écoute, traque, capture.|Bandits are in your house. Listen, hunt, capture.
Le cerf a défendu sa maison !|The Deer defended his home!
Le Bouffon|The Jester
un bouffon qui joue encore|a jester who still performs
Le roi est mort, le spectacle continue. Trouve ton public.|The king is dead, the show goes on. Find your audience.
Le Bouffon a eu le dernier mot !|The Jester had the last laugh!
Révérence|Bow
Salut|Bow
Tout droit, à grand bruit|Straight ahead, loudly
Pantin|Puppet
Figé et muet, puis tu frappes. 5 pour en sortir|Frozen and silent, then strike. 5 to exit
La Créature|The Creature
quelque chose de trop grand|something too tall
Ils sont entrés. Ils ne savent pas encore qu'on ne sort pas.|They came in. They don't know yet that nobody leaves.
La Créature garde tout le monde.|The Creature keeps everyone.
Glissement|Glide
Glisse|Glide
File droit sur un voleur en vue|Darts straight at a thief in sight
Grésillement|Static
Néons|Lights
Les néons sautent, on ne te situe plus|The lights fail, nobody can place you
Joue 3 parties|Play 3 rounds
Fouille 4 tiroirs|Search 4 drawers
Touche le chasseur avec 2 objets lancés|Hit the hunter with 2 thrown objects
Dans la peau du cerf, attrape 2 voleurs|As the deer, catch 2 thieves
Ce qui brille en or se vole : {tenir}.|If it glows gold, steal it: {tenir}.
Trop gros pour ton sac. À deux, ça roule.|Too big for your bag. Carry it together.
Sac lourd, voleur lent. Fais plusieurs voyages.|Heavy bag, slow thief. Make several trips.
Sors de sa vue, puis cache-toi dans une armoire.|Break his line of sight, then hide in a wardrobe.
Un piège blesse. Une livraison soigne.|Traps wound. Deliveries heal.
À bout de souffle ! Marche un peu.|Out of breath! Walk a little.
Copain à terre ! Près de lui, {tenir}.|Friend down! Next to them, {tenir}.
Lance-le ({frapper}) : sur lui, ça l'étourdit ; ailleurs, ça l'attire.|Throw it ({frapper}): hit him to stun him, miss to lure him.
Cet arc montre un bruit. Tourne-toi vers lui.|This arc shows a noise. Turn toward it.
Fouille les armoires, les lits, les baignoires.|Search wardrobes, beds and bathtubs.
Tu es un voleur|You are a thief
Les règles|The rules
En partie, une phrase à l'écran te dit toujours quoi faire.|During a round, a line on screen always tells you what to do.
1. Trouve le butin|1. Find the loot
Approche-toi, puis {tenir} pour le prendre.|Get close, then {tenir} to grab it.
2. Livre-le|2. Deliver it
3. Échappe au chasseur|3. Escape the hunter
Courir ({courir}) s'entend de loin.|Running ({courir}) is heard from afar.
Il te poursuit ? Coupe sa vue, puis cache-toi : armoire, lit, baignoire.|Is he chasing you? Break his sight, then hide: wardrobe, bed, bathtub.
4. Reste en vie|4. Stay alive
bouton lancer|throw button
clic|click
Maj|Shift
stick gauche enfoncé|press left stick
bouton courir|run button
maintiens E|hold E
maintiens X|hold X
garde le doigt dessus|keep your finger on it
Fouille-poubelles|Trash digger
Chapardeur|Pilferer
Monte-en-l'air|Cat burglar
Cambrioleur|Burglar
Perceur de coffres|Safecracker
Cerveau du casse|Heist mastermind
Légende des poubelles|Trash legend
Déménageur|Mover
Livre {n} objets|Deliver {n} items
Bande gagnante|Winning crew
Gagne {n} parties|Win {n} rounds
Batterie de cuisine|Kitchen drummer
Touche le chasseur {n} fois|Hit the hunter {n} times
Curieux|Nosy
Fouille {n} tiroirs|Search {n} drawers
Gardien|Keeper
Chasseur : attrape {n} voleurs|Hunter: catch {n} thieves
Tour du quartier|Around the block
Lieux où tu as gagné : {n}|Places where you won: {n}
Même pas peur|Not even scared
Gagne {n} parties en Cauchemar|Win {n} rounds on Nightmare
Roi du butin|Loot king
Gardien féroce|Fierce keeper
Main lourde|Heavy hand
Aimant à ennuis|Trouble magnet
{n} ennuis|{n} mishaps
Vide-tiroirs|Drawer raider
Petites mains|Small paws
Touriste|Tourist
Passe VIP|VIP Pass
Pièces gagnées x2, pour toujours|Coins earned x2, forever
Garde-robe|Wardrobe
Cerf des braises et Poussière d'étoiles|Ember deer and Stardust
Pack Collectionneur|Collector's Pack
Titre Maître du butin et titre Cauchemar des bois|Loot Master title and Nightmare of the Woods title
Petit sac de pièces|Small bag of coins
Coffre de pièces|Chest of coins
Montagne de pièces|Mountain of coins
Être le chasseur|Be the hunter
Tu es le chasseur à la prochaine partie|You're the hunter next round
Skins|Skins
Chapeaux|Hats
Accessoires|Accessories
Sacs|Bags
Véhicules|Vehicles
Effets, titres|Effects, titles
Démarches|Walks
Pratique|Useful
Raton minuit|Midnight raccoon
Raton miel|Honey raccoon
Raton bonbon|Candy raccoon
Raton radioactif|Radioactive raccoon
Il brille au hall, pas en partie|Glows in the lobby, not in rounds
Raton doré|Golden raccoon
Gilet d'éboueur|Garbage vest
Se porte par-dessus ton pelage|Worn over your fur
Carton sur la tête|Box on the head
Personne ici. Juste un carton.|Nobody here. Just a box.
Raton galaxie|Galaxy raccoon
Avec la Garde-robe : une planète rien qu'à lui|With the Wardrobe: a planet of his own
Bandit de diamant|Diamond bandit
Volé pièce par pièce, porté d'un coup|Stolen piece by piece, worn all at once
Bandit de flammes|Flame bandit
Roi de minuit|Midnight king
La couronne s'efface sous un autre chapeau|The crown hides under another hat
Lumière de la lune|Moonlight
Un croissant derrière la tête|A crescent behind the head
Déchet toxique|Toxic waste
Ombre|Shadow
L'air invisible. Seulement l'air.|Looks invisible. Only looks.
Pain d'épice|Gingerbread
Glaçage maison, ne pas croquer|Homemade icing, do not bite
Écureuil|Squirrel
Un raton très bien déguisé|A very well disguised raccoon
Renard|Fox
Rusé, donc à sa place|Sly, so he fits right in
Panda roux|Red panda
Avec sa tige de bambou|Comes with bamboo
Bandit néon|Neon bandit
Ses tubes s'éteignent en partie|His tubes go dark during rounds
Cerf de cendre|Ash deer
Quand tu es le cerf|When you are the deer
Bûcheron vert|Green lumberjack
Cerf blanc|White deer
Rodolf|Rodolf
Quand tu es le cerf : joyeux Noël|When you are the deer: merry Christmas
Bûcheron hanté|Haunted lumberjack
Quand tu es le cerf : il ne cligne jamais|When you are the deer: he never blinks
Cerf des braises|Ember deer
Avec la Garde-robe|With the Wardrobe
Haut-de-forme|Top hat
Sur ta tête, partout|On your head, everywhere
Couronne|Crown
Roi des poubelles|King of trash
Chapeau de voleur|Burglar hat
En feutre mou, comme au cinéma|Soft felt, like in the movies
Chapeau d'explorateur|Explorer hat
Il a vu plus de greniers que toi|It has seen more attics than you
Bonnet de cambriolage|Heist beanie
Avec une lampe frontale… éteinte|With a headlamp… switched off
Casquette de rue|Street cap
L'autocollant est resté dessus|The sticker is still on
Pot de cuisine|Cooking pot
La louche est comprise|Ladle included
Halo de beignet|Donut halo
Un ange, mais glacé à la fraise|An angel, but strawberry-glazed
Casquette à hélice|Propeller cap
Ne vole pas. On a essayé.|Doesn't fly. We tried.
Casque viking|Viking helmet
Pour les pillages sérieux|For serious looting
Chapeau de magicien|Magician hat
Fait disparaître l'argenterie|Makes silverware disappear
Peau de banane|Banana peel
Trouvée au fond du bac|Found at the bottom of the bin
Bonnet de nuit|Nightcap
Le vol était prévu à minuit|The heist was planned for midnight
Capuche grenouille|Frog hood
Coâ ? Rien. Circulez.|Ribbit? Nothing. Move along.
Canard en caoutchouc|Rubber duck
Dans sa mousse|In its bubbles
Bonnet du Père Noël|Santa hat
Le raton, cette fois, pas le cerf|The raccoon this time, not the deer
Cornes de Noël|Christmas antlers
Pour vexer le chasseur|To annoy the hunter
Casque passoire|Colander helmet
Protection symbolique|Symbolic protection
Couvercle|Trash can lid
Avec le Pack Collectionneur|With the Collector's Pack
Lunettes noires|Sunglasses
Sur ton nez, partout|On your nose, everywhere
Torchon rouge|Red dishcloth
Pris sur la porte du four, noué au cou|Taken off the oven door, tied around the neck
Torchon bleu|Blue dishcloth
Il sent encore la vaisselle|Still smells like dishes
Pyjama de prison|Prison pajamas
Boulet compris, il ne ralentit pas|Ball and chain included, no slowdown
Costume du patron|Boss suit
Cravate rouge, chaîne en or|Red tie, gold chain
Tenue de baroudeur|Adventurer outfit
Raccommodée quatre fois|Patched up four times
Tenue du Père Noël|Santa outfit
Il entre aussi par la cheminée|He also comes in through the chimney
Rideau du salon|Living room curtain
Décroché avec sa tringle|Taken down with its rod
Tapis volant|Flying carpet
Volé, pas volant : tenu par deux pinces|Stolen, not flying: held by two clips
Extincteurs jumeaux|Twin extinguishers
En cas de feu aux fesses. Cachés quand ton sac est plein.|In case your tail is on fire. Hidden when your bag is full.
Bonnet trop bas|Beanie too low
Cambrioleur mal réveillé|Half-awake burglar
Chapeau de fête|Party hat
Bon anniversaire. Cours.|Happy birthday. Run.
Guirlande abîmée|Broken string lights
Dans les bois du cerf|In the deer's antlers
Bonnet de Noël|Christmas hat
Sur la tête du cerf|On the deer's head
Poêle en fonte|Cast iron pan
Butin de ferme|Farm loot
Toile de jute et bretelles de cuir|Burlap and leather straps
Sac de survie|Survival pack
Gourde vide, couverture râpée|Empty flask, worn blanket
Casier à bouteilles|Bottle crate
Emprunté à la supérette|Borrowed from the corner shop
Sac rayé|Striped bag
Rayé, comme dans les films|Striped, like in the movies
Cartable fleuri|Flowery schoolbag
Quelqu'un le cherche encore|Someone is still looking for it
Sac-poubelle|Trash bag
Noué deux fois, percé une fois|Tied twice, torn once
Sac violet|Purple bag
Une bourse de velours, taille voleur|A velvet purse, thief size
Sac doré|Golden bag
Discrétion zéro|Zero discretion
Coucou|Hello
Touche B|Press B
Fou rire|Laughing fit
Hourra|Hooray
C'est lui !|It was him!
Gros chagrin|Big cry
Touche B : de vraies larmes|Press B: real tears
Trémoussement|Wiggle
Allez, les poubelles !|Go trash cans!
Touche B : allez, allez !|Press B: go, go!
Pas du voleur|Thief step
Touche B : il court sur place, vite|Press B: running in place, fast
Grille-pain possédé|Possessed toaster
Touche B : bip|Press B: beep
Révérence royale|Royal bow
Touche B : mes hommages|Press B: my respects
Cyclone d'ordures|Garbage cyclone
Touche B : les déchets suivent|Press B: the trash follows
Cabriole de gouttière|Gutter flip
Touche B : et il retombe dessus|Press B: and sticks the landing
Solo de poêle|Frying pan solo
Touche B : une guitare de récup'|Press B: a scrap guitar
Sieste flottante|Floating nap
Touche B : il médite au-dessus du sol|Press B: meditates above the ground
Danse du bac|Bin dance
Danse du butin|Loot dance
Nuage de mouches|Cloud of flies
Au hall et à la fête|In the lobby and at the party
Étincelles violettes|Purple sparks
Braises|Embers
Pluie de billets|Raining cash
Miettes de biscuit|Cookie crumbs
Cendres du grenier|Attic ashes
Électricité statique|Static electricity
Étoiles du choc|Dizzy stars
Poussière d'étoiles|Stardust
Mini raton|Mini raccoon
Pelote à épingles|Pincushion
Tortue|Turtle
Glaces tièdes|Lukewarm ice cream
Garé dans le convoi, il part avec ton butin|Parked in the convoy, it leaves with your loot
Beignets d'hier|Yesterday's donuts
Quelqu'un a déjà croqué l'enseigne|Someone already bit the sign
Traîneau|Sleigh
Le renne de bois n'est pas d'accord|The wooden reindeer disagrees
Camion requin|Shark truck
Il mord la poussière, puis la route|Bites the dust, then the road
Raton-mobile|Raccoon-mobile
Entièrement recouverte de poils|Entirely covered in fur
Enseigne sur roues|Sign on wheels
Pas plus rapide. Mais regarde-le.|Not faster. But look at it.
Camion en or|Golden truck
Discret, comme toujours|Subtle, as always
Maître du butin|Loot Master
Au-dessus de ta tête, et au générique|Above your head, and in the credits
Cauchemar des bois|Nightmare of the Woods
Titre offert au rang {x}|Title given at rank {x}
Pointe des pattes|Tiptoes
Faux furtif : même vitesse, même bruit|Fake sneak: same speed, same noise
Dandinement lourd|Heavy waddle
Même vitesse, l'air plus fatigué|Same speed, looks more tired
Pantin de bois|Wooden puppet
Raide comme un piquet, même vitesse|Stiff as a board, same speed
Survivant|Survivor
Il boite, mais ne ralentit pas|He limps, but doesn't slow down
Démarche zombie|Zombie walk
Repos, marche et course|Idle, walk and run
Démarche ninja|Ninja walk
Démarche robot|Robot walk
Démarche cartoon|Cartoon walk
Œil au trésor|Treasure eye
Voleur : une flèche dorée vers le plus beau butin que ton sac peut prendre|Thief: a golden arrow to the best loot your bag can take
Balle de baseball|Baseball
Voleur : tu arrives avec, et tout ce que tu lances part plus fort|Thief: you arrive with it, and everything you throw flies harder
Haltère|Dumbbell
Voleur : le butin te ralentit 30 % de moins|Thief: loot slows you 30% less
Sacoche|Satchel
Voleur : une place de plus dans le sac|Thief: one more slot in the bag
Chaussettes|Socks
Voleur : tes pas s'entendent 40 % moins loin|Thief: your steps carry 40% less
Boisson volée|Stolen drink
Voleur : tu cours 40 % plus longtemps|Thief: you run 40% longer
Fromage|Cheese
Voleur (touche H) : soigne une blessure|Thief (press H): heals a wound
Crochet|Lockpick
Boule puante|Stink bomb
Voleur (touche T) : le chasseur s'étouffe 2 s|Thief (press T): the hunter chokes for 2 s
Café noir|Black coffee
Rôle : le chasseur|Role: the hunter
Commun|Common
Rare|Rare
Épique|Epic
Mythique|Mythic
Saute pour passer|Jump to skip
On attend les autres…|Waiting for the others…
Encore {n} s|{n} s left
Faire claquer un placard|Slam a cupboard
Télé|TV
Tableau de maître|Old master painting
Sac de billets|Bag of cash
Coffret à bijoux|Jewelry box
Console|Game console
Jerrican|Jerrycan
Meule de fromage|Cheese wheel
Grille-pain|Toaster
Vase Ming|Ming vase
Gramophone|Gramophone
Pendule|Clock
Trophée de bowling|Bowling trophy
Lingots d'or|Gold bars
Violon|Violin
Œuf de tsar|Tsar's egg
Chandelier d'argent|Silver candlestick
Nain de jardin|Garden gnome
Appareil photo|Camera
Jambon entier|Whole ham
Poisson qui chante|Singing fish
Piano à queue|Grand piano
Ours empaillé|Stuffed bear
Trône du roi|King's throne
Distributeur|Vending machine
À toi !|Yours!
Dans ta réserve|In your stash
Il t'a déjà vu|He has already seen you
Ma maison. Pas la tienne.|My house. Not yours.
Nature morte (très morte)|Still life (very still)
Le Radeau de la Poubelle|The Raft of the Trashcan
La Cène des ratons|The Raccoons' Supper
Le maître des lieux|The master of the house
à terre, {n} s|down, {n} s
à terre|down
en cage|caged
éliminé|out
Pouvoir|Power
Clic|Click
Frapper|Hit
Boule|Bomb
Lancer|Throw
Trop lourd, tout craque|Too heavy, everything creaks
Tu brilles, il te voit !|You glow, it sees you!
{a}, ${b}, {n} places|{a}, ${b}, {n} slots
Dans les pattes : {a}, ${b}|In your paws: {a}, ${b}
Avec un ami : +{n} % de pièces.|With a friend: +{n}% coins.
Sur toi|On you
À toi|Yours
Cadeau du jour|Daily gift
Pris|Taken
vide|empty
Toi|You
blessé|wounded
Tu es à terre|You're down
Un copain peut te relever avant la capture|A friend can revive you before you're captured
Debout !|Up!
DÉPART DANS {n} · {x}|STARTING IN {n} · {x}
Trésor|Treasure
En haut|Up
En bas|Down
Ici|Here
Il vient te chercher|He's coming for you
Debout dans {n} s|Up in {n} s
Niveau {n}|Level {n}
JOUER|PLAY
Au hasard|Random
Lieu au hasard|Random place
{n} voix|{n} votes
Peu importe|Any role
Plutôt chasseur|Hunter
Boîte à musique|Music box
Nuit {a} : +{b} %|Night {a}: +{b}%
Nuit {a} : pièces +{b} %, record {c}|Night {a}: coins +{b}%, best {c}
Plus tard|Later
Salon privé|Private room
Salon privé {x}|Private room {x}
Retour au public|Back to public
Rejoindre|Join
Essayer|Try on
Voir le prix|See price
Bientôt|Soon
{n} pièces|{n} coins
Équipé|Equipped
Équiper|Equip
Rang {n}|Rank {n}
Acheter|Buy
En réserve : {n}|In stash: {n}
Ton inventaire est encore vide|Your inventory is still empty
Voir la boutique|Visit the shop
BOUTIQUE|SHOP
INVENTAIRE|INVENTORY
{n} de réputation|{n} reputation
Dernier rang. Respect.|Top rank. Respect.
Ensuite : {x}|Next: {x}
Terminé|Done
{n} points à placer|{n} points to spend
{n} point à placer|{n} point to spend
Prochain point au prochain rang|Next point at next rank
Un point et des outils viennent avec les rangs. Rien ne s'achète.|Ranks give a point and tools. None of it can be bought.
{x} par niveau|{x} per level
Porté|Worn
Enlever|Take off
Prendre|Take
Tout reprendre|Take all back
QUÊTES|QUESTS
Du jour|Daily
Carrière|Career
Talents|Talents
Talents ({n})|Talents ({n})
Payée|Paid
Ta sauvegarde se charge.|Your profile is still loading.
Ta sauvegarde se charge…|Your profile is still loading…
Payées toutes seules, dès qu'elles sont finies. Trois nouvelles dans {x}|Paid automatically as soon as they're done. Three new ones in {x}
Muet|Mute
Moyen|Medium
Fort|Loud
PARAMÈTRES|SETTINGS
Musique|Music
Bruitages|Sounds
Secousses et flashs|Shakes and flashes
Oui|Yes
Doux|Soft
Détails d'ambiance|Ambient details
Non|No
Touches|Controls
Voleur|Thief
Chasseur|Hunter
1 Flair   2 Charge   3 Piège|1 Scent   2 Charge   3 Trap
4 Cadenas   5 Embuscade|4 Padlock   5 Ambush
M : menu et pause    V : parler|M: menu and pause    V: talk
Comment jouer|How to play
COMMENT JOUER|HOW TO PLAY
Chat vocal|Voice chat
CHAT VOCAL|VOICE CHAT
Caisse offerte !|Free crate!
Caisse offerte dans {n} parties|Free crate in {n} games
Caisse offerte dans 1 partie|Free crate in 1 game
1 survivant|1 survivor left
{n} survivants|{n} survivors left
Flacon de vitesse|Vial of speed
Flacon de vision|Vial of sight
Flacon de silence|Vial of silence
Flacon de souffle|Vial of breath
Boire|Drink
Décrocher|Answer
Téléphone|Telephone
Compris|Got it
Jouer|Play
Suivant|Next
Retour|Back
Pas de partie en cours|No round in progress
{n} en ligne, version {x}|{n} online, version {x}
{n} en file|{n} in queue
Joueurs|Players
en file|in queue
hall|lobby
libre|free
chasseur|hunter
{x} (toi)|{x} (you)
Pour toi|For you
Pour {x}|For {x}
+1000 pièces|+1000 coins
Prochain chasseur|Next hunter
Soigner, relever|Heal, revive
Aller à lui|Go to them
L'amener ici|Bring here
Sûr ? Expulser|Sure? Kick
Expulser|Kick
La partie|The round
+1 minute|+1 minute
Dégeler|Unfreeze
Geler le bot|Freeze bot
Courant|Power
Voleurs gagnent|Thieves win
Chasseur gagne|Hunter wins
Prochain lieu : ton choix l'emporte|Next place: your pick wins
Toi, en partie|You, in the round
Invincible|Invincible
Aller au butin|Go to loot
Aller au camion|Go to van
Aller au chasseur|Go to hunter
Vérification…|Checking…
Mon micro|My mic
Ouvert|Open
Touche V|Press V
Coupé|Off
La voix est de proximité : plus on est loin, moins on s'entend. Le chasseur t'entend aussi… Sur manette, garde R3 enfoncé pour parler ; sur téléphone, touche le micro en bas à droite.|Voice is by proximity: the farther you are, the less you're heard. The hunter hears you too… On gamepad, hold R3 to talk; on phone, tap the mic at the bottom right.
Qui a le micro|Who has a mic
Pour bloquer ou signaler quelqu'un, passe par le menu de Roblox (Échap).|To block or report someone, use the Roblox menu (Esc).
Micro prêt|Mic ready
Voix permise pour toi, mais pas active sur ce serveur|Voice is allowed for you, but not active on this server
Voix indisponible : active-la dans les réglages de ton compte Roblox|Voice unavailable: turn it on in your Roblox account settings
CADEAU DU JOUR|DAILY GIFT
Reviens chaque jour : le cadeau grossit pendant sept jours. Un jour manqué, et on repart au premier.|Come back every day: the gift grows for seven days. Miss one and it starts over.
Jour {n}|Day {n}
Cadeau d'aujourd'hui déjà dans ta poche.|Today's gift is already in your pocket.
Ta sauvegarde se charge : le cadeau arrive avec elle.|Your profile is still loading: the gift comes with it.
Un code ne sert qu'une fois par joueur. On les annonce sur la page du jeu.|Each code works once per player. They're announced on the game page.
Ton code|Your code
Valider|Confirm
TOP VOLEURS|TOP THIEVES
CRÉDITS|CREDITS
Idée et direction : Ryaan4980|Idea and direction: Ryaan4980
Code, décors et interface : fabriqués avec Claude|Code, sets and interface: made with Claude
Sons, musiques et animations : bibliothèque Roblox|Sounds, music and animations: Roblox library
La Créature : d'après « SCP-096 » de Dr Dan, SCP Foundation, licence CC BY-SA 3.0|The Creature: based on "SCP-096" by Dr Dan, SCP Foundation, CC BY-SA 3.0 license
Aucun cerf n'a été réveillé pendant le développement.|No deer was woken during development.
Le cerf, lui, n'a pas voulu répondre à nos questions.|The deer declined to answer our questions.
Boutique|Shop
Inventaire|Inventory
Quêtes|Quests
Paramètres|Settings
Voir|View
Classement|Leaderboard
Rang|Rank
Récompense du jour|Daily reward
Quitter|Leave
Quitter la partie|Leave the round
Reprendre|Resume
Sûr ? Ton butin tombe|Sure? You drop your loot
La partie continue pendant la pause|The round goes on while paused
Contrat|Contract
Contrat : {x}|Contract: {x}
Parler|Talk
Courir|Run
Discret|Sneak
Danser|Dance
Poser|Drop
Regarder la partie|Watch the round
Il ne reste que toi…|You're the only one left…
DERNIER SURVIVANT|LAST SURVIVOR
Tu le vois à travers les murs. Bonne chance.|You see him through walls. Good luck.
Minuit. La porte est ouverte…|Midnight. The door is unlocked…
Des griffes sur ton parquet…|Claws on your floorboards…
ÉLIMINÉ|ELIMINATED
Il t'a entendu courir|He heard you running
Il a entendu tes pas|He heard your footsteps
Une latte a craqué sous toi|A floorboard creaked under you
Il t'a entendu fouiller|He heard you looting
Il a entendu une porte|He heard a door
Il t'a vu|He saw you
Il a ouvert ta cachette|He opened your hiding spot
Deux pièges se sont refermés sur toi|Two traps snapped shut on you
Inviter un ami|Invite a friend
Plonger|Dive
Double saut|Double jump
Chance d'être chasseur|Hunter chance
Revoir le guide|Replay the guide
Encore un clic pour quitter|Click again to quit
Quitter le jeu|Quit the game
Créer un salon|Private room
Nouveau rang : {x} !|New rank: {x}!
{x} : encore {n}|{x}: {n} to go
Studio : sauvegarde coupée, rien ne sera gardé|Studio: saving is off, nothing will be kept
Sauvegarde injoignable : reviens plus tard, rien n'est perdu|Saving is unreachable: come back later, nothing is lost
Il te manque {n} pièces. Va voler quelque chose !|You're {n} coins short. Go steal something!
Tes poches sont pleines : {n} au maximum|Your pockets are full: {n} max
Offert au rang {x} : vole encore un peu|Given at rank {x}: steal a little more
Rang {x} ! Un point de talent t'attend (menu, Quêtes)|Rank {x}! A talent point awaits (menu, Quests)
Succès : {x}|Achievement: {x}
Quête finie : {x}|Quest done: {x}
Ce code n'existe pas|This code doesn't exist
Tu as déjà utilisé ce code|You already used this code
Code accepté : +${n}|Code accepted: +${n}
Bientôt disponible !|Coming soon!
Un instant : ta sauvegarde se charge|One moment: your save is loading
{x} : c'est à toi, merci !|{x}: it's yours, thank you!
{x} ! Merci pour ton soutien|{x}! Thanks for your support
Le voyage a raté. Réessaie dans un instant.|The trip failed. Try again in a moment.
Un autre voleur attend : on te l'amène…|Another thief is waiting: bringing you together…
Les parties privées marchent une fois le jeu publié|Private rounds work once the game is published
Pas de place privée libre. Réessaie.|No private room available. Try again.
Un code fait 6 lettres ou chiffres|A code has 6 letters or digits
Aucune partie privée avec ce code|No private round with this code
Le break du cerf|The deer's station wagon
Secouer la voiture|Shake the car
L'alarme part dans {n} secondes : cours !|The alarm goes off in {n} seconds: run!
SORTIE|EXIT
{x}  (compte double)|{x}  (counts double)
Tu as les pattes prises !|Your paws are full!
Prendre l'autre bout|Grab the other end
Soulever : {x}|Lift: {x}
À deux, ça roule !|With two, it rolls!
Trop loin l'un de l'autre !|Too far apart!
{x}  (commande)|{x}  (order)
LE HALL|THE HALL
Un ami dans la partie : +{n} % de pièces|A friend in the round: +{n}% coins
Départ|Starts in
Pistolet|Pistol
Batte|Baseball bat
Taser|Taser
Extincteur|Extinguisher
Départ dans un instant|Starting in a moment
Victoire des voleurs|Thieves win
De nouveau mortel|Mortal again
Cerf bot gelé|Bot frozen
Cerf bot libéré|Bot unfrozen
1000 pièces pour {x}|1000 coins for {x}
{x} sera le chasseur|{x} will be the hunter
{x} est expulsé|{x} was kicked
Une minute de plus|One more minute
Courant coupé|Power off
Courant rétabli|Power back on
Près de {x}|Next to {x}
{x} est là|{x} is here
Il est juste devant toi|He's right in front of you
Impossible maintenant|Not possible right now
Travail d'équipe : +25 % !|Teamwork: +25%!
Capturer / Relever|Capture / Revive
Debout ! On file !|Up! Let's go!
À terre ! Un copain peut te relever…|You're down! A friend can revive you…
Il est à terre : capture-le !|He's down: capture him!
Tu te relèves de justesse !|You get back up just in time!
{x} est en pleine forme|{x} is in great shape
Tu es déjà en pleine forme|You're already in great shape
Plus de fromage (boutique)|Out of cheese (shop)
Des traces fraîches…|Fresh tracks…
Tu les sens : ils brillent !|You smell them: they glow!
Rien. Ils se terrent.|Nothing. They're hiding.
Tous tes pièges sont posés ({x})|All your traps are set ({x})
Piège à loup|Bear trap
Désamorcer|Disarm
Un placard claque : il va voir|A cupboard slams: he goes to look
Quel culot !{x}|What nerve!{x}
Esquivé !{x}|Dodged!{x}
Ça pue trop par là. Garde ta maison !|It stinks too much over there. Guard your house!
Un voleur est pris dans ton piège !|A thief is caught in your trap!
Se cacher / fouiller|Hide / search
Armoire|Wardrobe
Passage|Passage
Grille d'aération|Air vent
Trappe de service|Service hatch
Brèche|Breach
Bourse|Purse
Parchemin scellé|Sealed scroll
Pompier|Firefighter
Il est entré éteindre la cheminée|He came in to put out the fireplace
Docteur de la peste|Plague doctor
Il ne soigne plus personne|He stopped healing people
Rôdeur de minuit|Midnight prowler
Une cape, deux fentes, et rien d'autre|A cape, two slits, nothing else
Homme de main|Hired thug
Doudoune, cagoule, étui vide. Il a tout oublié sauf l'air méchant.|Puffer, balaclava, empty holster. He forgot everything but the scowl.
Opérateur|Operator
Il avait un plan. Il avait.|He had a plan. Had.
Pompier de nuit|Night firefighter
La deuxième équipe. La première n'est pas revenue.|The second crew. The first one never came back.
Se faufiler|Squeeze through
Petit tiroir|Small drawer
Tiroir|Drawer
Fouiller|Search
Ouvrir|Open
Fermer|Close
Porte|Door
Toilettes du jardin|Outhouse
Sous le lit|Under the bed
Baignoire|Bathtub
Placard|Cupboard
Casier|Locker
Rideau|Curtain
JARDIN  >|GARDEN  >
<  JARDIN|<  GARDEN
JARDIN|GARDEN
MAISON|HOUSE
Cage|Cage
Placard sous l'escalier|Cupboard under the stairs
DÉFENSE D'ENTRER !|KEEP OUT!
Un reste de pizza : une blessure en moins|Leftover pizza: one wound less
Un plan ! Le butin le plus proche se voit à travers les murs|A map! The nearest loot glows through the walls
{n} pièces au fond du tiroir|{n} coins at the bottom of the drawer
Réveil|Alarm clock
Casserole|Saucepan
Canard|Duck
Citrouille|Pumpkin
Marteau|Hammer
Lance d'abord ce que tu tiens (clic)|Throw what you're holding first (click)
Tableau électrique|Fuse box
Couper le courant|Cut the power
Pas touche, c'est le tableau du chasseur !|Hands off, that's the hunter's fuse box!
Le tableau recharge… ({x})|The fuse box is recharging… ({x})
Le courant est coupé…|The power is out…
Essai : {x}|Trying on: {x}
Trop gros pour passer !|Too big to fit!
Ça ne passera jamais là-dedans !|That will never fit in there!
Reprends ton souffle… ({x})|Catch your breath… ({x})
{x} : ÉLIMINÉ|{x}: ELIMINATED
Voleur attrapé ! +{n}|Thief caught! +{n}
Il ne reste que {x}|Only {x} is left
En pleine tête !|Right in the head!
COUIC ! En pleine tête|SQUEAK! Right in the head
DRRRING ! En pleine tête|RIIING! Right in the head
Vide…|Empty…
Caché ! Saute, Maj ou E pour sortir|Hidden! Jump, Shift or E to get out
Une mèche d'argent et le col relevé|A silver lock and a turned-up collar
L'abeille est comprise dans le prix|The bee is included in the price
Rayé jusqu'au bout de la queue|Striped right down to the tail
Volé dans une tombe, jamais rendu|Stolen from a tomb, never returned
Tombé dans le fût. Il a gardé le fût|Fell in the barrel. Kept the barrel
Canard en cavale|Runaway duck
Renardeau|Fox cub
Chat de gouttière|Alley cat
Prince crapaud|Toad prince
Aspirateur évadé|Escaped vacuum
Chouette à lunettes|Owl with glasses
Chauve-souris peureuse|Scaredy bat
Poubelle affamée|Hungry trash can
Fantôme stagiaire|Trainee ghost
Le petit du patron|The boss's kid
5. Joue avec les autres|5. Play with the others
Fais du bruit loin des copains : le chasseur te suivra, toi.|Make noise away from your friends: the hunter will follow you.
Maintiens B|Hold B
Croix bas|D-pad down
I'm so sorry|I'm so sorry
Please don't look at me|Please don't look at me
It wasn't me|It wasn't me
I can't stop|I can't stop
Is it five o'clock yet?|Is it five o'clock yet?
I had a desk here|I had a desk here
Don't cry. I tried that|Don't cry. I tried that
Je t'entends respirer|I can hear you breathing
C'est chez moi, ici|This is my home
Cours|Run
Il en manque un|One is missing
J'ai gardé leurs dents|I kept their teeth
Je n'ai jamais dormi|I was never asleep
Tu ne ris pas ?|You're not laughing?
Encore une fois|One more time
Je connais ton prénom|I know your name
Un, deux, trois…|One, two, three…
On a commencé sans toi|We started without you
Regarde, je ne bouge pas|Look, I'm not moving
Le bouton danse|The dance button
Par ici !|Over here!
Il arrive !|He's coming!
À l'aide !|Help!
Plus un bruit…|Not a sound…
Ce qui brille en or se vole. Approche-toi et {tenir}|What glows gold can be stolen. Get close and {tenir}
Danse|Dance
D'autres emotes à la boutique|More emotes in the shop
Réglages|Options
Maintenir|Hold
Basculer|Toggle
Champ de vision|Field of view
Luminosité|Brightness
Sombre|Dark
Claire|Bright
Très claire|Very bright
Étroit|Narrow
Large|Wide
Taille de l'affichage|HUD size
Grande|Large
Clic : lancer    E : agir|Click: throw    E: act
Il jette la recette de la nuit|He throws away the night's takings
Marche lunaire|Moon stroll
Il avance. Non, il recule|He walks forward. No, backwards
Plongeon|Dumpster dive
La tête la première dans la poubelle|Head first into the trash can
Dodo debout|Standing nap
Il imite le patron|He imitates the boss
Chef d'orchestre|Conductor
La symphonie des casseroles|The symphony of pans
Odeur|Scent
Public|Audience
Présence|Presence
Boîte à ressort|Jack-in-the-box
Boîte|Box
Flaque noire|Black puddle
Flaque|Puddle
Confettis|Confetti
Marque les traces, fait briller les voleurs proches|Marks tracks, makes nearby thieves glow
Bondit sur le premier voleur venu|Springs on the first thief to come by
Gros nœud|Big bow
Nœud|Bow
Emballe le butin proche, long à défaire|Wraps nearby loot, slow to undo
Empreintes|Footprints
Traces|Tracks
Montre les pas, fait briller les voleurs proches|Shows footsteps, makes nearby thieves glow
Retient les pattes de qui marche dedans|Holds the paws of whoever steps in it
Moisissure|Mold
Moisi|Mold
Recouvre le butin proche, long à gratter|Covers nearby loot, slow to scrape off
CLAC ! {a}|SNAP! {a}
Les voleurs gagnent !|The thieves win!
{x} gagne !|{x} wins!
Un souci a coupé la partie. On repart !|Something broke the round. Starting again!
Ce lieu est en panne : on joue au manoir|This place is broken: playing at the Manor
DÉPART DANS {n}  ({x})|STARTING IN {n}  ({x})
ATELIER|WORKSHOP
CLASSEMENT|LEADERBOARD
CHAPEAUX|HATS
SACS|BAGS
PAS DE|NO
CRÉDIT|CREDIT
QUÊTES DU JOUR|DAILY QUESTS
Cinq missions,|Five missions,
cinq récompenses|five rewards
SOIR|DINNER
ARRIÈRE-COUR|BACKYARD
compte double|counts double
LA PISTE|DANCE FLOOR
TOUCHE B|PRESS B
Armoire de jardin|Garden cabinet
PAS TOUCHE À MON CAMION|HANDS OFF MY TRUCK
Casier du garage|Garage locker
PAS SUSPECTE|NOT SUSPICIOUS
PLOMBIER|NIGHT
DE NUIT|PLUMBER
IL NE RESTE RIEN.|NOTHING LEFT.
ENFIN LA PAIX.|PEACE AT LAST.
GLACES|ICE CREAM
TIÈDES|LUKEWARM
BEIGNETS|DONUTS
D'HIER|FROM YESTERDAY
PLACE RÉSERVÉE|RESERVED
AU RATON|FOR RACCOON
VOISIN|NEIGHBOR
(non mais)|(seriously)
MOI : 0|ME: 0
Butin|Loot
Pièces|Coins
Langue|Language
Bas|Low
Passer|Skip
Bouffon de minuit|Midnight Jester
Quand tu es le Bouffon, au château|When you are the Jester, at the castle
Bouffon du trésor|Treasure Jester
Quand tu es le Bouffon : il a tout dépensé en tissu|When you are the Jester: he spent it all on fabric
Remplace ton arme. La Créature garde ses griffes|Replaces your weapon. The Creature keeps its claws
Batte cloutée|Spiked bat
Il ne manquait plus que la balle|All it needed was the ball
Panneau arraché|Torn-off road sign
Il est écrit STOP. Personne ne l'a lu|It says STOP. Nobody read it
Guitare cassée|Broken guitar
Le dernier concert s'est mal fini|The last gig ended badly
Cri : cotillon|Roar: party horn
Il se réveille, il souffle, il tue l'ambiance|He wakes up, he blows, he kills the mood
Cri : dix-huit roues|Roar: eighteen-wheeler
Un klaxon, et il n'a pas de camion|A truck horn, and he has no truck
Cri : éléphant|Roar: elephant
Personne ne sait d'où ça sort|Nobody knows where it comes from
Cri : corne de brume|Roar: foghorn
Toute la maison vibre|The whole house shakes
Pas : feuilles mortes|Steps: dead leaves
Il traîne la forêt derrière lui|He drags the forest behind him
Pas : semelles rouges|Steps: red soles
Du jus de tomate. Sans doute|Tomato juice. Probably
Pas : braises|Steps: embers
Le parquet n'a rien demandé|The floor did nothing wrong
Écouter|Listen
Les traînées sont retirées : {n} pièces rendues|Trails are gone: {n} coins refunded
Ce couloir n'était pas là tout à l'heure|That hallway wasn't there before
L'eau monte. Elle couvre le bruit de tes pas|The water is rising. It covers your footsteps
Derrière la porte, il n'y a qu'un mur|Behind the door, there's only a wall
Le couloir t'a recraché|The hallway spat you out
{n} captures|{n} captures
{n} coups|{n} hits
{n} coup|{n} hit
{n} tiroirs|{n} drawers
{n} tiroir|{n} drawer
+{n} et un titre|+{n} and a title
Encore {n} de réputation|{n} reputation to go
Pièces gagnées x2|Coins earned x2
{a} : {b} ({c})|{a}: {b} ({c})
Nuit longue|Long night
Une minute de plus à tenir, voleurs payés x1,3|One more minute to survive, thieves earn x1.3
Moitié moins de butin, voleurs payés x1,6|Half the loot, thieves earn x1.6
Il est pressé|He's in a hurry
Le chasseur part cinq secondes plus tôt, voleurs payés x1,25|The hunter starts five seconds earlier, thieves earn x1.25
Sors de chez moi|Get out of my house
Tiens jusqu'au bout sans te faire prendre|Last the whole round without getting caught
Vole pour 400 $ de butin|Steal $400 worth of loot
Il est tout près. Courir s'entend, marcher presque pas.|He's close. Running is loud, walking barely.
En l'air, saute encore : tu plonges sous son bras.|In mid-air, jump again: you dive under his arm.
Recommence, et reste en vie jusqu'à 0:00|Do it again, and stay alive until 0:00
Un chasseur rôde dans la maison. S'il te touche, tu es pris.|A hunter prowls the house. If he touches you, you're caught.
Va jusqu'à elles : ton butin se charge tout seul, et personne ne peut te le reprendre.|Walk up to them: your loot loads by itself, and nobody can take it back.
À la fin, ce que tu as encore dans ton sac compte aussi, si tu es debout.|At the end, whatever is still in your bag counts too, if you're standing.
Saute, puis saute encore en l'air : tu plonges. De quoi passer sous son bras.|Jump, then jump again in mid-air: you dive. Enough to slip under his arm.
S'il te touche, tu es pris, et ton sac tombe. Deux pièges aussi.|If he touches you, you're caught and your bag drops. Two traps do it too.
Courant d'air|Draft
{n} nuits sans être pris|{n} nights uncaught
{n} nuit sans être pris|{n} night uncaught
Attrape-les tous avant 0:00|Catch them all before 0:00
Reste en vie : à 0:00, ton sac compte aussi|Stay alive: at 0:00, your bag counts too
Reste en vie jusqu'à 0:00|Stay alive until 0:00
Ton souffle|Your breath
Tu les laisses entrer… {n}|You're letting them in… {n}
Il part en chasse dans {n} s|He starts hunting in {n} s
Partie en cours  {x}  {n} debout|Round in progress  {x}  {n} standing
En pause : tu ne pars pas|On a break: you won't be sent in
Je suis prêt|I'm ready
Prêt|Ready
Tu es le chasseur|You're the hunter
Tu es un voleur|You're a thief
Passer mon tour|Sit this one out
On attend du monde|Waiting for players
En cours, {n} debout|In progress, {n} standing
Inviter un ami : +{n} % de pièces|Invite a friend: +{n}% coins
Je suis prêt  {x}|I'm ready  {x}
Prêt  {x}|Ready  {x}
Départ dans {x}|Starting in {x}
Vote pour le lieu|Vote for the place
Vote pour le lieu  {x}|Vote for the place  {x}
Seul, c'est l'ordinateur qui chasse|Alone, the computer hunts you
Être le prochain|Be the next one
{n} pièces ?|{n} coins?
Victoire du chasseur|Hunter wins
{x} est en chasse !|{x} is hunting!
Le chauffeur s'impatiente et klaxonne. Il arrive, file !|The driver loses patience and honks. He's coming, go!
Tu votes pour : {x}|Your vote: {x}
{x} s'est relevé !|{x} got back up!
Plus d'air ! Tu as dû sortir|Out of air! You had to come out
Un voleur s'est enfui|One thief got away
{n} voleurs se sont enfuis|{n} thieves got away
ON T'ATTEND|WAITING FOR YOU
DÉPART DANS {n}|STARTING IN {n}
La remonter|Wind it up
La boîte à musique joue. Il arrive : éloigne-toi !|The music box is playing. He's coming: get away!
Il écoute… Profites-en !|He's listening… Make the most of it!
Voter pour ce lieu|Vote for this place
Regarder|Watch
Inviter|Invite
Tous les voleurs se valent|All thieves are equal
Le même corps et les mêmes règles pour tous. La combinaison change l'allure, jamais la partie.|Same body and same rules for everyone. Your suit changes your look, never the game.
Voix des chasseurs et des voleurs : synthèse vocale|Hunters' and thieves' voices: speech synthesis
Insaisissable|Uncatchable
1 voix|1 vote
Avec un ami : +{n} % de pièces|With a friend: +{n}% coins
pris|caught
Hall|Lobby
Hall  [L]|Lobby  [L]
TÂCHES|TASKS
Tâches|Tasks
Menu|Menu
Salon vocal, si ton compte a la voix|Voice room, if your account has voice
La roue|The wheel
Tourner|Spin
Un tour gratuit par heure. Rien ne s'achète ici.|One free spin an hour. Nothing for sale here.
Tourner ({n})|Spin ({n})
Tour rapide|Fast spin
Qui sera le chasseur ?|Who will be the hunter?
L'ordinateur|The computer
Tu es le chasseur|You are the hunter
L'ordinateur est le chasseur|The computer is the hunter
{nom} est le chasseur|{nom} is the hunter
Elle tourne…|Spinning…
5 pièces|5 coins
15 pièces|15 coins
60 pièces|60 coins
Suivant|Next
Article commun|Common item
Gros lot|Jackpot
Au centre : un article épique que tu n'as pas encore, environ un tour sur {n}|In the center: an epic item you don't own yet, about one spin in {n}
Dans un anneau, toutes les parts ont la même chance. L'or fait tourner l'anneau suivant|Inside a ring, every slice has the same odds. Gold spins the next ring
Prochain tour dans {n} h {n}|Next spin in {n} h {n}
10 pièces|10 coins
20 pièces|20 coins
30 pièces|30 coins
Salon vocal|Voice room
Un tour de plus|One more spin
La roue tourne déjà. Attends ton tour|The wheel is already spinning. Wait your turn
Approche-toi de la roue|Get closer to the wheel
Un tour par heure. Reviens un peu plus tard|One spin per hour. Come back a bit later
Ouvrir le salon|Open the room
Un salon privé où tout le monde a la voix. Il te reste {n} clé|A private room where everyone has voice. {n} key left
Un salon privé où tout le monde a la voix. Il te reste {n} clés|A private room where everyone has voice. {n} keys left
Un salon privé où tout le monde a la voix. La clé se gagne à la roue|A private room where everyone has voice. Win the key on the wheel
Active d'abord la voix dans les réglages de ton compte Roblox|Turn on voice in your Roblox account settings first
Ce salon est réservé aux comptes qui ont la voix|This room is for accounts with voice only
La tenue du groupe|The group outfit
Offerte à tous les membres de notre groupe Roblox|Free for every member of our Roblox group
Rejoins le groupe sur Roblox, puis reviens ici|Join the group on Roblox, then come back here
La tenue du groupe est à toi|The group outfit is yours
Offert par la roue|From the wheel
Sarcelle|Teal
Pour les membres du groupe|For group members
Il sort tout droit du foyer|Straight out of the hearth
La chemise, au moins, est propre|The shirt is clean, at least
Rare, pâle et de mauvaise humeur|Rare, pale and in a bad mood
Joyeux Noël. Cours.|Merry Christmas. Run.
Il ne cligne jamais|He never blinks
Il porte la nuit sur lui|He wears the night
Il a tout dépensé en tissu|He spent it all on fabric
Un grand signe de la main|A big wave
Il se tient les côtes|Holding his sides
Les deux bras en l'air|Both arms in the air
Le doigt tendu vers le coupable|Pointing at the culprit
De vraies larmes|Real tears
Les hanches d'abord|Hips first
Allez, la bande !|Go, team!
Allez, allez, allez !|Go, go, go!
Sans bruit, mais en rythme|Quiet, but on beat
Il court sur place, vite|Running in place, fast
Bip. Bip. Pain.|Beep. Beep. Toast.
Mes hommages|My respects
Cyclone maison|Homemade cyclone
Les papiers suivent|The papers follow
Et il retombe dessus|And sticks the landing
Une guitare de récup'|A salvaged guitar
Il médite au-dessus du sol|Meditating above the ground
Il pleut des billets|Raining cash
Grand plongeon|Big dive
La tête la première|Head first
Danse du grenier|Attic dance
Un pas à gauche, un pas à droite|One step left, one step right
Pour fêter une bonne nuit|To celebrate a good night
Elles te suivent partout au hall|They follow you all over the hall
Tu sens encore le feu de cheminée|You still smell of the fireplace
La fête, version riche|The rich kind of party
Pratique pour te retrouver|Handy for finding you
{n} de butin laissés au sol|{n} of loot left on the floor
Tu joues le chasseur à la prochaine partie|You play the hunter next round
La maison craque sous toi|The house creaks under you
Il t'entend. Change de pièce|He can hear you. Change rooms
Il connaît cette cachette. Trouves-en une autre|He knows this hiding spot. Find another
La nuit est à toi|The night is yours
Ils t'ont échappé|They got away
Émotes|Emotes
Dans la peau du chasseur, attrape 2 voleurs|As the hunter, catch 2 thieves
En fantôme, claque 3 placards|As a ghost, slam 3 closets
Le tirage penche vers toi, à chaque partie|The draw leans your way, every round
Chance de chasseur x2|Hunter chance x2
Caisse ordinaire|Plain crate
Caisse rare|Rare crate
Caisse épique|Epic crate
Tu es mort|You died
Tu as laissé tomber {n} pièces|You dropped {n} coins
Tes poches étaient vides|Your pockets were empty
Réanimer|Revive
Continuer en fantôme|Keep going as a ghost
Aller au lobby|Go to lobby
Encore {n} s, {n} réanimations en réserve|{n} s left, {n} revives in reserve
Encore {n} s, {n} réanimation en réserve|{n} s left, {n} revive in reserve
À la une|Featured
Caisses|Crates
Tenues|Outfits
Extras|Extras
Jamais ce que tu as déjà|Never something you own
Tu as déjà tout ce qu'elle contient|You own everything inside
Tout est à toi|All yours
Tu joues le monstre à la prochaine partie|You play the monster next round
Il manque {n}|{n} short
Porter|Wear
Obtenir plus|Get more
Rien ici pour l'instant|Nothing here yet
Ce que tu achètes ou gagnes arrive dans ces cases.|What you buy or win lands in these slots.
Tâches du jour|Today's tasks
Encaissée|Collected
Prendre +{n}|Take +{n}
Nouvelle liste dans {n} h {n}|New list in {n} h {n}
Changer la liste   {n}|New list   {n}
Tâche finie : {x}. Ta prime t'attend au hall|Task done: {x}. Collect it in the hall
Les voleurs ont tenu|The thieves held out
Le chasseur a gagné|The hunter wins
Personne ne s'est fait prendre|Nobody got caught
1 voleur attrapé|1 thief caught
{n} voleurs attrapés|{n} thieves caught
Ta récompense, x2 avec le VIP|Your reward, x2 with VIP
Ta récompense|Your reward
Hall dans {n}|Hall in {n}
Fais du bruit pour éloigner le chasseur|Make noise to draw the hunter away
Claquer un placard|Slam a closet
Fantôme|Ghost
En vie|Alive
Mort|Dead
Un manoir de chasse. S'il neige, tes traces durent.|A hunting manor. If it snows, your tracks last.
Quand les néons sautent, la Créature est là.|When the lights flicker, the Creature is near.
Trésor : {x}|Treasure: {x}
Receleur pressé|Eager fence
Montres et coffrets valent triple|Watches and boxes are worth triple
Moitié moins d'objets, voleurs payés x1,6|Half the items, thieves earn x1.6
Doigts crochus|Sticky fingers
Portée de ramassage|Pickup range
Appât|Bait
Farce|Prank
Pose un faux objet : qui le prend brille|Drops a fake item: whoever takes it glows
Une montre, au milieu du couloir ? Regarde dessous avant.|A watch, in the middle of the hallway? Check under it first.
Vole {n} objets|Steal {n} items
Vole %d objets|Steal %d items
Vole {n} montres ou coffrets|Steal {n} watches or boxes
Rapporte {n} de butin|Bring back {n} worth of loot
Pris, tu laisses tomber la moitié de ton butin.|When caught, you drop half your loot.
Un piège blesse. Au deuxième, tu es pris.|Traps wound. The second one gets you caught.
Fouille la maison : billets, montres, coffrets. De tout près, {tenir}.|Search the house: cash, watches, boxes. Up close, {tenir}.
S'il te touche, tu es pris, et la moitié de ton butin tombe.|If he touches you, you're caught and drop half your loot.
À 0:00, le jour se lève. Tu es payé pour le temps tenu et pour ton butin.|At 0:00, the sun rises. You're paid for the time you lasted and for your loot.
Tiens jusqu'à 0:00 : chaque seconde debout est payée.|Last until 0:00: every second on your feet is paid.
À la fin, ce que tu as volé s'ajoute à ta paie.|At the end, what you stole is added to your pay.
1. Fouille la maison|1. Search the house
Billets, cassettes, portefeuilles : par terre et sur les meubles. De tout près, {tenir}.|Cash, tapes, wallets: on the floor and on furniture. Up close, {tenir}.
Montres et coffrets valent le plus. Ils sont plutôt près du chasseur.|Watches and boxes are worth the most. They tend to sit near the hunter.
Le plus gros de ta paie vient du temps tenu. Ne meurs pas pour une cassette.|Most of your pay comes from the time you last. Don't die for a tape.
2. Méfie-toi|2. Watch out
Le chasseur pose de faux objets, sur une tache rouge. Si tu en prends un, tu brilles.|The hunter drops fake items, on a red stain. Take one and you glow.
S'il te touche, tu es pris. Deux pièges aussi.|If he touches you, you're caught. Two traps do it too.
Pris, tu laisses tomber la moitié de ton butin. Les copains peuvent le ramasser.|When caught, you drop half your loot. Friends can grab it.
Courir ({courir}) s'entend de loin. Marcher, presque pas.|Running ({courir}) is heard from afar. Walking barely is.
Tu te relèves une fois, loin de lui. Ensuite, tu regardes les autres.|You get back up once, far from him. After that, you watch the others.
Pas de coups : tu n'as que ce que tu ramasses. {frapper} le lance.|No punches: you only have what you pick up. {frapper} throws it.
Nez creux|Sharp nose
C'était un piège ! Il sait où tu es|It was a trap! He knows where you are
Un voleur a mordu à l'appât !|A thief took the bait!
Un plan ! L'objet précieux le plus proche se voit à travers les murs|A map! The nearest valuable shows through the walls
Voleur : une flèche vers la montre ou le coffret le plus proche|Thief: an arrow to the nearest watch or box
Aimant|Magnet
Voleur : prend les objets de plus loin|Thief: grabs items from farther away
Doublure|Lining
Voleur : pris, tu perds deux fois moins de butin|Thief: when caught, you lose half as much loot
Cassette|Tape
Billets|Cash
Portefeuille|Wallet
Montre|Watch
Coffret|Box
Cassette  +{n}|Tape  +{n}
Billets  +{n}|Cash  +{n}
Portefeuille  +{n}|Wallet  +{n}
Montre  +{n}|Watch  +{n}
Coffret  +{n}|Box  +{n}
Aller au butin|Go to loot
Butin : {n}, dont {m} à toi|Loot: {n}, {m} of it yours
Butin : {n}|Loot: {n}
{x}. Tiens {n} min {m}, vole ce que tu peux.|{x}. Last {n} min {m}, steal what you can.
{x}. Tiens {n} min, vole ce que tu peux.|{x}. Last {n} min, steal what you can.
Chasseur : {n} %|Hunter: {n}%
Être le prochain chasseur : {n} pièces|Be the next hunter: {n} coins
Vote pour le prochain lieu|Vote for next map
Amis|Friends
Sûr ?|Sure?
À bientôt !|See you soon!
Rôle et salon|Role and lobby
{x} • Niv. {n}|{x} • Lv. {n}
Chance d'être le chasseur : {n} %|Chance as hunter: {n}%
Livre %d objets|Deliver %d items
Touche le chasseur %d fois|Hit the hunter %d times
Lieux où tu as gagné : %d|Places where you won: %d
Bacs à linge|Laundry bins
Du butin vient de partir : ${n}|Loot just left: ${n}
Expulsé par un administrateur.|Kicked by an administrator.
Entre dans la maison, et vole tout ce qui brille en or.|Get into the house and steal everything that glows gold.
Tiens jusqu'à 0:00, et pars avec le plus de butin possible.|Last until 0:00 and leave with as much loot as you can.
De près, ce qui se vole brille en or, et les pièges en rouge.|Up close, loot glows gold and traps glow red.
Vers la fin, l'alarme sonne : il sent où tu es. Tiens bon !|Near the end, the alarm rings: he senses where you are. Hang on!
Pas de griffes, pas de coups : tu n'as que ce que tu ramasses. {frapper} le lance.|No claws, no punches: all you have is what you pick up. {frapper} throws it.
Ça se termine : tu les sens. Prends-les tous|It's almost over: you sense them. Get them all
Blessé : au prochain piège, tu es pris|Hurt: the next trap gets you caught
Ton rôle|Your role
Difficulté|Difficulty
L'ordinateur complète la bande. Chasseur ordinateur : niveau {n} sur {m}|Computer teammates fill the crew. Computer hunter: level {n} of {m}
L'ordinateur complète la bande. Chasseur ordinateur : niveau {n} sur {m}, pièces x{x}|Computer teammates fill the crew. Computer hunter: level {n} of {m}, coins x{x}
Chasseur ordinateur : niveau {n} sur {m}, pièces x{x}|Computer hunter: level {n} of {m}, coins x{x}
Chasseur ordinateur : niveau {n} sur {m}|Computer hunter: level {n} of {m}
Manette : stick gauche enfoncé pour courir, R2 pour lancer ou frapper, X pour agir.|Gamepad: press left stick to run, R2 to throw or hit, X to interact.
Partie en cours, {n} debout|Game in progress, {n} standing
Seul contre trois voleurs de l'ordinateur|Alone against three computer thieves
Jouer un voleur|Play a thief
Jouer le chasseur|Play the hunter
Cadeau du jour, {n} jours d'affilée|Daily gift, {n} days in a row
Cadeau du jour, {n} jour d'affilée|Daily gift, day {n}
Dernière vie|Last life
{x} s'est fait prendre|{x} got caught
{x} ne reviendra pas|{x} won't be back
Ça se termine ! Il te sent. Tiens bon !|Almost over! He senses you. Hang on!
Vivant, mais les poches vides|Alive, but empty-handed
Tu as tenu|You made it
Personne n'est sorti|Nobody got out
Pris à {n} s de la fin|Caught {n} s from the end
Les autres sont sortis sans toi|The others got out without you
pièces, x2 avec le VIP|coins, x2 with VIP
pièces|coins
Chasseur au prochain tirage|Hunter in the next draw
Mon personnage|My character
Mes objets|My items
Partie en cours|Match in progress
Alarme|Alarm
{n} survivants debout|{n} survivors standing
{n} survivant debout|{n} survivor standing
Endurance {n} %|Stamina {n}%
Maj : courir|Shift: sprint
Stick gauche : courir|Left stick: sprint
Prochain lieu|Next place
Au hasard|Random
Rôle et salon privé|Role and private lobby
Survivants|Survivors
Chasseurs|Hunters
{x} est pris|{x} got caught
{x} arrive|{x} is here
{x} s'en va|{x} left
{x} est prêt|{x} is ready
Un copain|A buddy
Vert mousse|Moss green
Orange rouille|Rust orange
On te voit de loin. Lui aussi.|You can be seen from afar. By him too.
On ne te voit pas venir. Lui, si.|You won't be seen coming. Except by it.
Du vrai cuir, tanné par quelqu'un d'autre|Real leather, tanned by someone else
Les bois, moins le cerf|The woods, minus the deer
Bordeaux|Burgundy
Les taches ne se voient pas dessus|Stains don't show on it
Bleu nuit|Midnight blue
Blanc sale|Dirty white
Il a été blanc, un jour|It was white once
Ocre|Ochre
Un ciré de pêcheur, sans la mer|A fisherman's coat, without the sea
Cuir sombre|Dark leather
Cadeau|Gift
Top voleurs|Top thieves
Butin : ${n}, dont ${m} à toi|Loot: ${n}, ${m} of it yours
Butin : ${n}|Loot: ${n}
Record : {n} pièces|Record: {n} coins
{n} pièces    {x}|{n} coins    {x}
Nuit {n} : +{m} %|Night {n}: +{m}%
{n} min à tenir|{n} min to survive
{n} min {m} à tenir|{n} min {m} to survive
{x}. Tiens {n} min {m}, emporte le plus de butin possible.|{x}. Last {n} min {m}, grab as much loot as you can.
{x}. Tiens {n} min, emporte le plus de butin possible.|{x}. Last {n} min, grab as much loot as you can.
+{n} % de pièces|+{n}% coins
Reviens demain, il grossira|Come back tomorrow, it grows
Cherche ce qui brille en or|Look for what glows gold
Clic : frapper    E : ouvrir, fouiller|Click: strike    E: open, search
]==]
return CONFIG
