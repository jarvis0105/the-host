-- Réglages de Trash Bandits. À mettre dans ReplicatedStorage (ModuleScript nommé Config) : le serveur et les deux HUD le lisent.
local CONFIG = {
	Version = "23 (23 décembre 2026)", -- écrite dans Paramètres : dit quel fichier est ouvert
	Admins = { "antoninbretaud", "Ryaan4980" }, -- noms d'utilisateur Roblox (celui après le @, pas le nom affiché) : eux seuls ont le panneau admin
	-- cerf : { début, fin } de la montée en puissance du bot (0 à 1) ; vitesse : en plus ; quota : objets en plus ; gains : pièces des ratons.
	-- cerf : où commence et finit le crescendo du bot ; vitesse : ajoutée à sa poursuite (à 1, il court exactement comme un raton).
	Difficultes = {
		facile = { ordre = 1, nom = "Facile", duree = 360, cerf = { 0, 0.5 }, vitesse = -0.08, quota = 0, gains = 0.7 },
		normal = { ordre = 2, nom = "Normal", duree = 300, cerf = { 0, 1 }, vitesse = 0, quota = 0, gains = 1 },
		cauchemar = { ordre = 3, nom = "Cauchemar", duree = 270, cerf = { 0.5, 1 }, vitesse = 0.02, quota = 1, gains = 1.5 },
	},
	-- traces : secondes pendant lesquelles le chasseur peut les suivre. chasseur : qui habite là (Chasseurs, plus bas) ; sinon, le cerf.
	Lieux = {
		manoir = { ordre = 1, nom = "Le manoir", traces = 14 },
		chalet = { ordre = 2, nom = "Le chalet", traces = 26 },
		abandonnee = { ordre = 3, nom = "L'abandonnée", traces = 14 },
		chateau = { ordre = 4, nom = "Le château hanté", court = "Le château", traces = 14, chasseur = "chevalier" },
		backrooms = { ordre = 5, nom = "Les Backrooms", court = "Backrooms", traces = 14, chasseur = "creature" },
	},
	DureeAlarme = 90, -- temps restant (au plus) quand il ne manque plus qu'un objet
	DelaiProprio = 13, -- le propriétaire reste figé au début : les intrus ont le temps de se disperser
	VitesseHub = 16,
	VitesseIntrus = { discret = 8, marche = 14, sprint = 22 },
	VitesseProprio = 18, -- plus rapide qu'un intrus qui marche, moins qu'un intrus qui sprinte
	PorteeFrappe = 8,
	RechargeFrappe = 0.9,
	ElanFrappe = 0.15, -- la hache part d'abord en arrière : les dégâts tombent quand elle arrive
	PorteeBruit = { sprint = 60, marche = 14, porte = 42, latte = 34, tiroir = 26 }, -- distance à laquelle le propriétaire repère le bruit
	Colonnes = 3,
	Rangees = 4,
	TailleCase = 28,
	HauteurMur = 12,
	LargeurPorte = 7,
	HauteurPorte = 8,
	PortesEnPlus = 3, -- ouvertures en plus du strict nécessaire : des boucles pour semer le propriétaire
	Gains = { Victoire = 40, Attrape = 25, Objet = 10, ProprioGagne = 50, Assomme = 15, Dernier = 30, Liberer = 15 }, -- Dernier : si le dernier raton libre gagne, en plus
	-- Se défendre. Le poing gagne une seconde, le marteau en gagne trois mais casse. Après chaque coup, un répit
	-- commun à tous les intrus : même à cinq, on ne peut pas bloquer le propriétaire indéfiniment.
	Poing = { portee = 6, recharge = 1.2, endurance = 15, duree = 0.9, repit = 4 },
	DelaiComplice = 12, -- seul contre le cerf : secondes en cage avant qu'un complice vienne ouvrir, une seule fois
	DureeCage = 45, -- temps pour libérer un raton en cage ; à la deuxième capture, il est éliminé
	Marteau = { portee = 8, recharge = 0.9, endurance = 0, duree = 3, repit = 8, coups = 2 },
	Lancer = { duree = 1.4, repit = 5, vitesse = 78, rayon = 4.5 }, -- objet lancé : sonne un peu, et le bruit attire le chasseur là où il tombe
	Boule = { duree = 2, repit = 8, rayon = 12, recharge = 20 }, -- pouvoir du raton
	-- Butin et vies
	JoueursMin = 2, -- un cerf et un raton ; seul, on joue contre le bot (BotCerf)
	JoueursMax = 5, -- un cerf et quatre ratons
	Quotas = { 4, 6, 7, 8 }, -- objets à rapporter selon le nombre de ratons
	Places = 3, -- places dans le sac
	PlacesCostaud = 2, -- en plus pour le Costaud
	PoidsButin = 0.05, -- vitesse perdue par place occupée
	Vies = 4,
	-- Le cerf joué par l'ordinateur : quand un raton est seul, et parfois quand personne ne demande à être le cerf (jamais à cinq).
	BotCerf = {
		chance = 0.3, -- part des parties à plusieurs, si personne ne veut le rôle
		attenteSeul = 18, -- secondes à attendre un autre joueur avant de lancer une partie seul
		-- Le même cerveau pour les trois gardiens. Les vitesses sont des parts de celles d'un raton au sac vide : dur, mais pas impossible.
		ronde = 0.85, -- de la marche : on peut l'observer et se faufiler
		enquete = 1, -- de la marche : il va voir un bruit, il fouille, il vient chercher un raton à terre
		poursuite = 0.98, -- du sprint : le sac vide on le sème à peine, le sac plein il gagne du terrain
		-- Il s'affine pendant la partie : { au début, à la fin }, selon le butin livré ou le temps passé (le plus avancé des deux). Jamais sa vitesse.
		crescendo = {
			cone = { 70, 80 }, -- degrés, devant lui ; rien dans le dos, rien à travers les murs
			vue = { 50, 58 }, -- distance à laquelle il voit un raton qui marche ; discret : PorteeDiscret
			memoire = { 5, 7 }, -- secondes à chercher après avoir perdu quelqu'un de vue
			reaction = { 0.4, 0.2 }, -- temps avant de réagir
			repit = { 1.5, 1.2 }, -- pause après un coup réussi
			fouille = { 0.25, 0.45 }, -- chance d'ouvrir une cachette près de l'endroit où il a perdu quelqu'un
			ruse = { 0, 0.2 }, -- chance d'approcher un bruit en Embuscade (coup double : jamais au début)
			charge = { 0.04, 0.08 }, -- chance de charger, dix fois par seconde, quand la voie est libre
		},
		patience = 2.5, -- secondes sans nouveau bruit avant de lâcher une piste pour un bruit plus lointain
		-- Ce que chaque gardien y change. charge : { durée, part du sprint d'un raton } ; virage : sa vitesse quand il tourne ;
		-- couloir : il ne charge que si la voie est libre sur cette longueur ; neons : distance où les lampes sautent à son passage.
		gardiens = {
			cerf = { charge = { 1.2, 1.04 } },
			chevalier = { charge = { 2.6, 1.08 }, virage = 0.85 },
			creature = { charge = { 2, 1.04 }, couloir = 36, neons = 24 },
		},
	},
	Invulnerable = 2.5, -- après un coup
	DureeATerre = 14, -- le cerf doit capturer avant, sinon le raton se relève
	PorteeDiscret = 14, -- un raton discret n'est senti par le cerf qu'en dessous de cette distance
	-- Capacités du cerf : touche du clavier et bouton de manette, lus par les commandes et par le HUD.
	CapacitesCerf = {
		{ id = "flair", touche = Enum.KeyCode.One, bouton = Enum.KeyCode.ButtonY, nom = "Flair", recharge = 22, effet = "Montre les traces fraîches" },
		{ id = "charge", touche = Enum.KeyCode.Two, bouton = Enum.KeyCode.ButtonL2, nom = "Charge", recharge = 14, effet = "Fonce. Attention aux murs" },
		{ id = "piege", touche = Enum.KeyCode.Three, bouton = Enum.KeyCode.ButtonR1, nom = "Piège", recharge = 16, effet = "Immobilise un raton" },
		{ id = "cadenas", touche = Enum.KeyCode.Four, bouton = Enum.KeyCode.ButtonL1, nom = "Cadenas", recharge = 28, effet = "Enchaîne le butin proche" },
		{ id = "embuscade", touche = Enum.KeyCode.Five, bouton = Enum.KeyCode.ButtonB, nom = "Embuscade", recharge = 32, effet = "Silence, puis coup double" },
	},
	-- Les chasseurs : même force, même vitesse, mêmes touches. Deux capacités changent de forme ; `court` tient sous le bouton.
	-- charge : { durée, vitesse, secondes sonné par un mur, en ligne droite ? } ; jouée par l'ordinateur, elle est dans BotCerf.gardiens. sons : ce qu'on entend quand il rôde, et son cri { son, vitesse }.
	Chasseurs = {
		cerf = { nom = "Le cerf", un = "un cerf affamé", accueil = "Des bandits fouillent ta maison. Écoute, traque, capture.", victoire = "Le cerf a défendu sa maison !", charge = { 1.2, 46, 1.5 }, sons = { "grogne", "renifle" }, cri = { "rugit", 0.8 }, capacites = {} },
		chevalier = {
			nom = "Le Chevalier", un = "un chevalier très susceptible", accueil = "On touche à ton argenterie. L'honneur du gîte est en jeu.", victoire = "Le Chevalier a sauvé l'argenterie !",
			charge = { 1.7, 44, 1.5, true }, sons = { "metal", "grince" }, cri = { "metal", 0.5 },
			capacites = { [2] = { nom = "Charge de garde", court = "Garde", effet = "Tout droit, à grand bruit" }, [5] = { nom = "Fausse statue", court = "Statue", effet = "Figé comme une armure, puis coup double. 5 pour en sortir", duree = 10 } },
		},
		creature = {
			nom = "La Créature", un = "quelque chose de trop grand", accueil = "Ils sont entrés. Ils ne savent pas encore qu'on ne sort pas.", victoire = "La Créature garde tout le monde.",
			charge = { 0.7, 64, 1.5, true }, sons = { "frisson", "os" }, cri = { "rugit", 0.5 },
			capacites = { [2] = { nom = "Glissement", court = "Glisse", effet = "File droit sur un raton en vue" }, [5] = { nom = "Grésillement", court = "Néons", effet = "Les néons sautent, puis coup double", duree = 5 } },
		},
	},
	PiegesMax = 3,
	PiegeDuree = 2.5,
	CadenasForce = 4, -- secondes pour forcer un cadenas
	CadenasDuree = 60,
	EmbuscadeDuree = 7,
	-- Classes des ratons : un avantage permanent et une capacité (touche G).
	Classes = {
		Carry = { id = "Carry", ordre = 1, titre = "LE COSTAUD", nom = "Coup de rein", recharge = 24, effet = "5 places au lieu de 3. G : 6 s sans poids, souffle plein" },
		Sneak = { id = "Sneak", ordre = 2, titre = "L'OMBRE", nom = "Disparaître", recharge = 28, effet = "On t'entend de bien moins loin. G : invisible 5 s" },
		Brain = { id = "Brain", ordre = 3, titre = "LE CERVEAU", nom = "Repérage", recharge = 20, effet = "Voit les prix de loin. G : le butin à travers les murs" },
		Chaos = { id = "Chaos", ordre = 4, titre = "LE CHAOS", nom = "Mégaphone", recharge = 22, effet = "Fouille en silence. G : trois faux bruits, et le cerf sursaute" },
	},
	CompteARebours = 15, -- dans le cercle de lumière
	PiecesTiroir = 15,
	DureeCapture = 3.1, -- jumpscare, avant le retour à la place
	DureeDepart = 1.6, -- fondu au noir, avant d'arriver dans la maison
	DureeFete = 12, -- petit film de fin : les gagnants dansent, les perdants regardent depuis une cage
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
		{ id = "argent", texte = "Vole pour 250 $ de butin", raisons = { "butin" }, but = 250, pieces = 70, icone = "liasse" },
		{ id = "coups", texte = "Touche le cerf 3 fois", raisons = { "coup", "lancer" }, but = 3, pieces = 60, icone = "casserole" },
		{ id = "gagner", texte = "Gagne une partie", raisons = { "victoire" }, but = 1, pieces = 50, icone = "couronne" },
		{ id = "cerf", texte = "Dans la peau du cerf, attrape 2 ratons", raisons = { "attrape" }, but = 2, pieces = 80, icone = "cerf" },
	},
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
		fourrures = { id = 0, nom = "Garde-robe", effet = "Raton galaxie, Cerf des braises et Poussière d'étoiles" },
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
-- Qui chasse dans ce lieu, et sa capacité n : celle du cerf, avec ce que ce chasseur en change.
function CONFIG.chasseur(lieu)
	local id = CONFIG.Lieux[lieu or ""] and CONFIG.Lieux[lieu].chasseur or "cerf"
	return CONFIG.Chasseurs[id], id
end
function CONFIG.capacite(lieu, n)
	local base = CONFIG.CapacitesCerf[n]
	return base and setmetatable(table.clone(CONFIG.chasseur(lieu).capacites[n] or {}), { __index = base })
end
return CONFIG
