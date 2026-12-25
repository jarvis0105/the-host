-- Trash Bandits — menus du hub (StarterPlayer > StarterPlayerScripts, LocalScript nommé « Menu »).
-- Jouer, boutique, inventaire, quêtes, paramètres, chat vocal, crédits, cadeaux et classement. Le serveur décide de tout : ici on affiche et on demande.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VoiceChatService = game:GetService("VoiceChatService")
local UI = require(ReplicatedStorage:WaitForChild("Interface"))
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local Catalogue = require(ReplicatedStorage:WaitForChild("Catalogue"))
local C, cadre, texte, icone, arrondir, animer, bouton, gauche, lisere = UI.C, UI.cadre, UI.texte, UI.icone, UI.arrondir, UI.animer, UI.bouton, UI.gauche, UI.lisere

local joueur = Players.LocalPlayer
local tableau = ReplicatedStorage:WaitForChild("PartieEnCours")
local canal = ReplicatedStorage:WaitForChild("PasChezMoi")
local action, infos, effet = canal:WaitForChild("Action"), canal:WaitForChild("Infos"), canal:WaitForChild("Effet")
local pieces = joueur:WaitForChild("leaderstats"):WaitForChild("Pièces")

local hub = UI.ecran("Hub", 5)
UI.adapter(hub)
local pages, ouverte = {}, nil -- [nom] = { titre, construire(corps) }
local reglages = { musique = 1, effets = 1, secousses = not GuiService.ReducedMotionEnabled, details = UserInputService.PreferredInput ~= Enum.PreferredInput.Touch, tuto = false, pas = false, bascule = UserInputService.PreferredInput == Enum.PreferredInput.Touch, champ = 0, taille = 1, vocal = "ouvert" }

---------------------------------------------------------------- Accueil : argent et niveau, en haut à droite

-- La liste de joueurs de Roblox tomberait pile sur l'argent ; le classement a son bouton.
pcall(game:GetService("StarterGui").SetCoreGuiEnabled, game:GetService("StarterGui"), Enum.CoreGuiType.PlayerList, false)
local accueil = cadre(hub, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local pied = cadre(accueil, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }) -- le bas de l'écran, caché sous une fenêtre ouverte
local total = joueur.leaderstats:WaitForChild("Butin")
local rafraichir, basculerPage

local argent = UI.panneau(accueil, UDim2.fromOffset(190, 50), UDim2.new(1, -210, 0, 14), nil, 25)
icone(argent, "piece", 32, UDim2.fromOffset(28, 25))
local argentTexte = texte(argent, "", UDim2.fromOffset(84, 34), UDim2.fromOffset(54, 9), 27, C.OS)
bouton(argent, "", C.JAUNE, UDim2.fromOffset(36, 36), UDim2.new(1, -43, 0, 7), function()
	basculerPage("robux")
end, "plus")
-- En haut à gauche : ton raton, ton nom, ton niveau.
local identite = UI.panneau(pied, UDim2.fromOffset(322, 84), UDim2.fromOffset(20, 14), nil, 42)
identite.UIStroke.Color, identite.UIStroke.Transparency = C.JAUNE, 0.45 -- la mienne, comme en partie
local rond = cadre(identite, { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(68, 68), BackgroundColor3 = C.CUIR, ClipsDescendants = true })
arrondir(rond, 34, 2.5, C.JAUNE)
local function majVisage()
	local ancien = rond:FindFirstChildOfClass("ViewportFrame")
	if ancien then
		ancien:Destroy()
	end
	UI.portrait(rond, UI.PORTRAIT[joueur:GetAttribute("Classe") or "Carry"], UDim2.fromScale(1, 1), nil, 5)
end
joueur:GetAttributeChangedSignal("Classe"):Connect(majVisage)
majVisage()
gauche(texte(identite, joueur.DisplayName, UDim2.fromOffset(212, 27), UDim2.fromOffset(88, 7), 24, C.OS))
local niveauTexte = gauche(texte(identite, "", UDim2.fromOffset(90, 21), UDim2.fromOffset(88, 35), 18, C.CREME))
local xpTexte = texte(identite, "", UDim2.fromOffset(122, 20), UDim2.fromOffset(178, 36), 16, C.OS)
xpTexte.TextXAlignment = Enum.TextXAlignment.Right
local barreNiveau = cadre(identite, { Size = UDim2.fromOffset(212, 8), Position = UDim2.fromOffset(88, 63), BackgroundColor3 = C.ETEINT })
arrondir(barreNiveau, 4, 0)
local pleinNiveau = cadre(barreNiveau, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.JAUNE })
arrondir(pleinNiveau, 4, 0)
-- Le niveau n'est qu'une lecture du butin total : 100 $, puis 300, 600, 1000…
local function majPieces()
	argentTexte.Text = tostring(pieces.Value):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	local x = total.Value / 50
	local n = math.floor((1 + math.sqrt(1 + 4 * x)) / 2)
	niveauTexte.Text, xpTexte.Text = "Niveau " .. n, total.Value - 50 * n * (n - 1) .. " / " .. 100 * n .. " XP" -- un dollar volé vaut un point
	animer(pleinNiveau, 0.4, { Size = UDim2.fromScale(math.clamp((x - n * (n - 1)) / (2 * n), 0, 1), 1) })
end
pieces.Changed:Connect(majPieces)
total.Changed:Connect(majPieces)
majPieces()

---------------------------------------------------------------- Fenêtre unique : une page à la fois

-- Une fenêtre ouverte assombrit la place : on ne lit qu'une chose à la fois.
local ombre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.45, Visible = false })
local fenetre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24), Size = UDim2.fromOffset(880, 600), BackgroundColor3 = C.BLANC, BackgroundTransparency = 0.03, Visible = false, Active = true })
arrondir(fenetre, 18, 4, C.CUIR)
local echelleFenetre = Instance.new("UIScale")
echelleFenetre.Parent = fenetre
UI.degrade(fenetre, C.FOND, C.NUIT)
local enseigne = cadre(fenetre, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 54), BackgroundColor3 = C.CUIR }) -- la planche du titre
arrondir(enseigne, 13, 0)
for k, y in { 15, 31, 42 } do -- le fil du bois
	cadre(enseigne, { Position = UDim2.new(0, 14 + k * 9, 0, y), Size = UDim2.new(1, -40 - k * 22, 0, 2), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.78 })
end
local chantier = cadre(fenetre, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }) -- la page Admin seulement
UI.ruban(chantier, UDim2.fromOffset(190, 16), UDim2.new(1, -26, 1, 0), Vector2.new(1, 0.5))
UI.ruban(chantier, UDim2.fromOffset(190, 16), UDim2.fromOffset(26, 0), Vector2.new(0, 0.5))
local dessinPage = icone(fenetre, "chariot", 40, UDim2.fromOffset(44, 35))
local titrePage = gauche(texte(fenetre, "", UDim2.fromOffset(480, 42), UDim2.fromOffset(80, 14), 36, C.OS))
local corps = cadre(fenetre, { Position = UDim2.fromOffset(20, 70), Size = UDim2.new(1, -40, 1, -86), BackgroundTransparency = 1 })
local generation = 0 -- une page remplacée n'écrit plus rien
local function fermer()
	ouverte = nil
	generation += 1
	fenetre.Visible, ombre.Visible, pied.Visible = false, false, true
	joueur:SetAttribute("Fenetre", nil) -- lu par le HUD : son bandeau s'efface derrière une fenêtre
	argent.Parent, argent.Position = accueil, UDim2.new(1, -210, 0, 14)
	GuiService.SelectedObject = nil
end
local fermeture = bouton(fenetre, "", C.CUIR, UDim2.fromOffset(46, 42), UDim2.new(1, -58, 0, 12), fermer, "croix")
fermeture.Modal = true -- en partie, la vue à la première personne tient la souris : une fenêtre ouverte la rend
local function vider()
	generation += 1
	for _, x in corps:GetChildren() do
		x:Destroy()
	end
end
local EN_PARTIE = { tuto = true, admin = true, reglages = true, vocal = true, credits = true }
local function ouvrir(nom)
	local p = pages[nom]
	if not p or joueur:GetAttribute("EnPartie") and not EN_PARTIE[nom] then
		return
	end
	ouverte = nom
	vider()
	titrePage.Text, fenetre.Visible, ombre.Visible, pied.Visible = p[1], true, true, false
	joueur:SetAttribute("Fenetre", true)
	chantier.Visible = nom == "admin"
	UI.dessiner(dessinPage, p[3])
	if not joueur:GetAttribute("EnPartie") then -- une seule bourse à l'écran : elle suit la fenêtre
		argent.Parent, argent.Position = fenetre, UDim2.new(1, -260, 0, 10)
	end
	p[2](corps)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService:Select(corps)
		GuiService.SelectedObject = GuiService.SelectedObject or fermeture
	end
end
function rafraichir(nom)
	if ouverte == nom then
		ouvrir(nom)
	end
end
-- Demande la fiche au serveur ; nil si la page a changé entre-temps.
local function demander()
	local g = generation
	local ok, i = pcall(infos.InvokeServer, infos)
	return ok and g == generation and i or nil
end
local function defilant(parent, taille, position, case)
	local s = cadre(parent, { Classe = "ScrollingFrame", Size = taille, Position = position, BackgroundTransparency = 1, ScrollBarThickness = 8, ScrollBarImageColor3 = C.JAUNE, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y })
	local marge = Instance.new("UIPadding")
	marge.PaddingLeft, marge.PaddingTop, marge.PaddingBottom, marge.Parent = UDim.new(0, 6), UDim.new(0, 6), UDim.new(0, 10), s
	local grille = Instance.new("UIGridLayout")
	grille.CellSize, grille.CellPadding, grille.SortOrder, grille.Parent = case, UDim2.fromOffset(12, 12), Enum.SortOrder.LayoutOrder, s
	return s
end
local function petit(parent, contenu, taille, position, px, couleur)
	local t = texte(parent, contenu, taille, position, px, couleur, UI.CORPS)
	t.TextWrapped = true
	return t
end

---------------------------------------------------------------- Jouer

local DESSIN_CLASSE = { Carry = "force", Sneak = "ombre", Brain = "oeil", Chaos = "megaphone" }
local CIEL = { -- derrière chaque lieu en miniature, le ciel de l'endroit
	hasard = { Color3.fromRGB(74, 52, 116), Color3.fromRGB(34, 28, 58) },
	manoir = { Color3.fromRGB(38, 46, 92), Color3.fromRGB(92, 66, 88) },
	chateau = { Color3.fromRGB(44, 26, 60), Color3.fromRGB(116, 48, 60) },
	backrooms = { Color3.fromRGB(58, 50, 26), Color3.fromRGB(122, 106, 56) },
}
local function ordonner(liste) -- { au hasard, puis les entrées de Config dans l'ordre }
	local t = {}
	for id, d in liste do
		t[d.ordre] = { id, d.court or d.nom }
	end
	return t
end
pages.jouer = { "JOUER", function(p)
	local choisie = joueur:GetAttribute("Classe")
	for id, d in CONFIG.Classes do
		local b = bouton(p, "", C.CUIR, UDim2.fromOffset(200, 148), UDim2.fromOffset((d.ordre - 1) * 212, 0), function()
			action:FireServer("classe", id)
		end)
		if id == choisie then
			UI.choisir(b)
		end
		UI.portrait(b, UI.PORTRAIT[id], UDim2.fromOffset(180, 72), UDim2.fromOffset(10, 2), 6.4)
		texte(b, d.titre, UDim2.new(0.92, 0, 0, 26), UDim2.new(0.04, 0, 0, 70), 24, C.OS)
		petit(b, d.effet, UDim2.new(0.94, 0, 0, 54), UDim2.new(0.03, 0, 0, 93), 17, C.OS)
		icone(b, DESSIN_CLASSE[id], 32, UDim2.fromOffset(24, 24))
	end
	local lieux, voulu = ordonner(CONFIG.Lieux), joueur:GetAttribute("Lieu") or "hasard"
	table.insert(lieux, 1, { "hasard", "Au hasard" })
	gauche(texte(p, "Choisis le lieu", UDim2.fromOffset(300, 26), UDim2.fromOffset(4, 155), 24, C.JAUNE))
	local retenu = gauche(texte(p, voulu == "hasard" and "Aucun choix : ce sera au hasard" or "Ton choix : " .. CONFIG.Lieux[voulu].nom, UDim2.fromOffset(530, 24), UDim2.fromOffset(304, 156), 20, C.OS))
	retenu.TextXAlignment = Enum.TextXAlignment.Right
	local voix = {}
	for _, j in Players:GetPlayers() do
		local v = j:GetAttribute("Lieu") or "hasard"
		voix[v] = (voix[v] or 0) + 1
	end
	for k, d in lieux do
		local pris = d[1] == voulu
		local b = bouton(p, "", C.OS, UDim2.fromOffset(200, 122), UDim2.fromOffset((k - 1) * 212, 188), function()
			retenu.Text = "Envoi au serveur…" -- la page se redessine dès qu'il a répondu
			action:FireServer("vote", { "Lieu", d[1] ~= "hasard" and d[1] })
		end)
		UI.degrade(b, CIEL[d[1]][1], CIEL[d[1]][2])
		UI.objet(b, { id = "lieu_" .. d[1], animal = Catalogue.Miniatures[d[1]] }, UDim2.fromOffset(192, 92), UDim2.fromOffset(4, 2))
		if d[1] ~= "hasard" and voix[d[1]] and #Players:GetPlayers() > 1 then -- qui d'autre le veut
			texte(b, voix[d[1]] .. " voix", UDim2.fromOffset(60, 20), UDim2.fromOffset(134, 4), 17, C.JAUNE)
		end
		texte(b, d[2], UDim2.new(0.94, 0, 0, 24), UDim2.new(0.03, 0, 0, 94), 20, pris and C.JAUNE or C.OS)
		if pris then
			UI.choisir(b)
		end
	end
	local difficulte = joueur:GetAttribute("Difficulte") or "normal"
	UI.choix(p, { { "auto", "Peu importe" }, { "raton", "Plutôt raton" }, { "cerf", "Plutôt chasseur" } }, joueur:GetAttribute("Preference") or "auto", UDim2.fromOffset(414, 46), UDim2.fromOffset(0, 324), function(v)
		action:FireServer("preference", v)
	end)
	UI.choix(p, ordonner(CONFIG.Difficultes), difficulte, UDim2.fromOffset(406, 46), UDim2.fromOffset(430, 324), function(v)
		action:FireServer("vote", { "Difficulte", v })
	end)
	local enFile = joueur:GetAttribute("EnFile") == true
	bouton(p, enFile and "Quitter la file" or "Trouver une partie", enFile and C.CUIR or C.JAUNE, UDim2.fromOffset(414, 74), UDim2.fromOffset(0, 384), function()
		action:FireServer("file", not enFile)
	end, enFile and "croix" or "jouer")
	local gain = CONFIG.Difficultes[difficulte].gains
	local rangs = {}
	for _, j in Players:GetPlayers() do
		if j == joueur or j:GetAttribute("EnFile") then
			table.insert(rangs, j:GetAttribute("Niveau") or 1)
		end
	end
	petit(p, (CONFIG.Lieux[voulu] and CONFIG.Lieux[voulu].detail or "Le lieu le plus demandé l'emporte, sinon c'est le hasard.") .. "\nAvec un ami : +" .. CONFIG.BonusAmi * 100 .. " % de pièces. Sans joueur chasseur : ordinateur niveau " .. CONFIG.niveauBot(rangs) .. " sur " .. CONFIG.BotCerf.niveau.max .. ", il monte avec vos rangs." .. (gain ~= 1 and " Pièces x" .. tostring(gain):gsub("%.", ",") .. "." or ""), UDim2.fromOffset(410, 44), UDim2.fromOffset(4, 464), 14, C.OS)
	local suite = joueur:GetAttribute("Nuits") or 0
	if suite > 0 then -- sa série l'attend
		petit(p, "Nuit " .. suite + 1 .. " : pièces +" .. math.round(CONFIG.Nuits.bonus * 100) * math.min(suite, CONFIG.Nuits.max) .. " %, record " .. (joueur:GetAttribute("NuitsRecord") or suite), UDim2.fromOffset(410, 18), UDim2.fromOffset(4, 510), 16, C.JAUNE)
	end
	local prive = cadre(p, { Position = UDim2.fromOffset(430, 384), Size = UDim2.fromOffset(406, 126), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.3 })
	lisere(prive)
	if tableau:GetAttribute("Prive") then
		texte(prive, "Salon privé", UDim2.fromOffset(380, 24), UDim2.fromOffset(13, 6), 22, C.JAUNE)
		texte(prive, tableau:GetAttribute("Code") or "······", UDim2.fromOffset(380, 46), UDim2.fromOffset(13, 30), 46, C.OS)
		bouton(prive, "Retour au public", C.CUIR, UDim2.fromOffset(300, 40), UDim2.fromOffset(53, 80), function()
			action:FireServer("quitterPrive")
		end)
		return
	end
	bouton(prive, "Créer un salon privé", C.CUIR, UDim2.fromOffset(382, 48), UDim2.fromOffset(12, 10), function()
		action:FireServer("creerPrive")
	end, "cadenas")
	local saisie = cadre(prive, { Classe = "TextBox", Position = UDim2.fromOffset(12, 68), Size = UDim2.fromOffset(190, 48), BackgroundColor3 = C.OS, Text = "", PlaceholderText = "Code", PlaceholderColor3 = C.LAITON, TextColor3 = C.NUIT, FontFace = UI.CORPS, TextSize = 28, ClearTextOnFocus = false })
	arrondir(saisie, 8, 0)
	saisie:GetPropertyChangedSignal("Text"):Connect(function()
		saisie.Text = saisie.Text:upper():gsub("[^%w]", ""):sub(1, 6)
	end)
	bouton(prive, "Rejoindre", C.CUIR, UDim2.fromOffset(180, 48), UDim2.fromOffset(214, 68), function()
		action:FireServer("rejoindrePrive", saisie.Text)
	end)
end, "jouer" }
for _, a in { "Classe", "Preference", "EnFile", "Lieu", "Difficulte", "Nuits" } do
	joueur:GetAttributeChangedSignal(a):Connect(function()
		rafraichir("jouer")
	end)
end
local function suivre(j) -- les voix des autres
	if j ~= joueur then
		j:GetAttributeChangedSignal("Lieu"):Connect(function()
			rafraichir("jouer")
		end)
	end
end
Players.PlayerAdded:Connect(suivre)
for _, j in Players:GetPlayers() do
	suivre(j)
end
tableau:GetAttributeChangedSignal("Code"):Connect(function()
	rafraichir("jouer")
end)

---------------------------------------------------------------- Boutique

local onglet, rang = "skins", 1
local attendu -- { article, déjà possédé, en réserve } : l'achat demandé, fêté quand la fiche du serveur le confirme
local ICONE_SLOT = { bouffon = "bouffon", emote = "danse", effet = "etincelles", demarche = "courir", sac = "sac" }
local ICONE_ID = { chapeau_haut = "chapeau" }
local EN_OBJET = { tete = true, visage = true, cou = true, dos = true, tenue = true, compagnon = true, vehicule = true } -- l'article lui-même, en 3D, plutôt qu'un dessin
local ROBUX_ICONE = { "piece", "piece", "sac", "cerf", "boule" }
local ONGLET_ICONE = { skins = "raton", chapeaux = "chapeau", accessoires = "gilet", compagnons = "patte", vehicules = "camion", trainees = "comete", sacs = "sac", emotes = "danse", effets = "etincelles", animations = "courir", chasseur = "cerf", pratique = "cafe", robux = "couronne" }
-- La boutique et l'inventaire sont le même rayon ; `mien` ne garde que ce que le joueur possède.
local function aMoi(i, a)
	return i.possede[a.id] or a.passe and i.passes[a.passe].possede or (i.stock[a.id] or 0) > 0
end
local function rayon(p, mien)
	local i, rayons = nil, Catalogue.Onglets
	if mien then -- seulement les tiroirs où il y a quelque chose
		i = demander()
		if not i then
			return
		end
		local pleins, ici = {}, false
		for _, a in Catalogue.Articles do
			pleins[a.onglet] = pleins[a.onglet] or aMoi(i, a)
		end
		rayons = {}
		for _, o in Catalogue.Onglets do
			if pleins[o[1]] then
				table.insert(rayons, o)
				ici = ici or o[1] == onglet
			end
		end
		if not ici then
			onglet, rang = rayons[1] and rayons[1][1] or "skins", 1
		end
	end
	local haut = math.min(86.6, 519 / math.ceil(#rayons / 2))
	for k, o in rayons do -- le rayon choisi est en jaune
		local ici = o[1] == onglet
		local b = bouton(p, "", ici and C.JAUNE or C.CUIR, UDim2.fromOffset(78, haut - 8), UDim2.fromOffset((k - 1) % 2 * 84, (k - 1) // 2 * haut), function()
			onglet, rang = o[1], 1
			ouvrir(ouverte)
		end)
		icone(b, ONGLET_ICONE[o[1]], haut < 80 and 32 or 38, UDim2.fromScale(0.5, 0.38))
		local mot = texte(b, o[2], UDim2.fromOffset(74, 18), UDim2.fromOffset(2, haut - 30), 13, ici and C.NUIT or C.OS)
		mot.UIStroke.Enabled = not ici
	end
	i = i or demander()
	if not i then
		return
	end
	-- À gauche l'article choisi tourne dans la lumière ; à droite sa fiche et tout le rayon en vignettes.
	local fiches = {}
	local function carte(nom, detail, prix, etat, surClic, dessiner, vignette, rarete, essayer, cout, sonne)
		table.insert(fiches, { son = sonne, nom = nom, detail = detail, prix = prix, etat = etat, surClic = surClic, dessiner = dessiner, vignette = vignette, rarete = rarete, essayer = essayer, cout = cout })
	end
	local vitrine = cadre(p, { Position = UDim2.fromOffset(174, 0), Size = UDim2.fromOffset(666, 511), BackgroundColor3 = C.BLANC, ClipsDescendants = true })
	UI.degrade(vitrine, C.FOND, C.NUIT)
	lisere(vitrine)
	local lueurs = {}
	for k, d in { 440, 340, 240 } do -- la lueur derrière l'article, de la couleur de sa rareté
		lueurs[k] = cadre(vitrine, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(185, 250), Size = UDim2.fromOffset(d, d), BackgroundColor3 = UI.rgb(255, 176, 92), BackgroundTransparency = 0.93 })
		arrondir(lueurs[k], d / 2, 0)
	end
	local article = cadre(vitrine, { Size = UDim2.fromOffset(370, 511), BackgroundTransparency = 1 })
	local fiche = cadre(vitrine, { Position = UDim2.fromOffset(382, 0), Size = UDim2.fromOffset(268, 511), BackgroundTransparency = 1 })
	local vignettes = cadre(vitrine, { Position = UDim2.fromOffset(382, 160), Size = UDim2.fromOffset(276, 178), BackgroundTransparency = 1, Classe = "ScrollingFrame", ScrollBarThickness = 5, ScrollBarImageColor3 = C.JAUNE, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y })
	local function montrer(k)
		rang = math.clamp(k, 1, #fiches)
		local a = fiches[rang]
		article:ClearAllChildren()
		fiche:ClearAllChildren()
		a.dessiner(article)
		for _, l in lueurs do
			l.BackgroundColor3 = a.rarete and a.rarete[2] or C.JAUNE
		end
		for _, v in vignettes:GetChildren() do
			UI.choisir(v, v.Name ~= tostring(rang))
		end
		gauche(texte(fiche, a.nom, UDim2.fromOffset(268, 42), UDim2.fromOffset(0, 24), 34, C.OS))
		if a.rarete then
			local r = cadre(fiche, { Position = UDim2.fromOffset(0, 72), Size = UDim2.fromOffset(112, 28), BackgroundColor3 = a.rarete[2]:Lerp(C.NUIT, 0.25) })
			arrondir(r, 14, 0)
			texte(r, a.rarete[1], UDim2.fromScale(0.9, 0.76), UDim2.fromScale(0.05, 0.12), 17, C.OS)
		end
		if type(a.detail) == "table" then -- ce que donne un passe, coché
			for n, avantage in a.detail do
				icone(fiche, "coche", 22, UDim2.fromOffset(11, 72 + n * 32), nil, C.JAUNE)
				gauche(texte(fiche, avantage, UDim2.fromOffset(236, 24), UDim2.fromOffset(32, 60 + n * 32), 20, C.OS))
			end
		else
			gauche(petit(fiche, a.detail, UDim2.fromOffset(268, 48), UDim2.fromOffset(0, 107), 17, C.CREME)).TextYAlignment = Enum.TextYAlignment.Top
		end
		if a.cout then
			icone(fiche, "piece", 34, UDim2.fromOffset(17, 362))
			gauche(texte(fiche, tostring(a.cout), UDim2.fromOffset(200, 40), UDim2.fromOffset(44, 342), 34, C.OS))
		end
		local couleur = a.etat == "equipe" and C.MOUSSE or a.etat == "indisponible" and C.ETEINT or C.JAUNE
		bouton(fiche, a.prix, couleur, UDim2.fromOffset(268, 58), UDim2.fromOffset(0, 388), a.surClic)
		if a.essayer then
			bouton(fiche, a.son and "Écouter" or "Essayer", C.CUIR, UDim2.fromOffset(268, 44), UDim2.fromOffset(0, 453), a.essayer)
		end
	end
	local function ranger() -- toutes les vignettes, puis l'article en cours
		vignettes.CanvasSize = UDim2.fromOffset(0, math.ceil(#fiches / 5) * 54) -- cinq par rang ; le quatrième rang dépasse à moitié : on devine que ça défile
		for k, a in fiches do
			local v = bouton(vignettes, "", C.CUIR, UDim2.fromOffset(48, 48), UDim2.fromOffset((k - 1) % 5 * 53, (k - 1) // 5 * 54), function()
				montrer(k)
			end)
			v.Name = tostring(k)
			if a.vignette[3] then
				UI.objet(v, a.vignette[3], UDim2.fromScale(1, 1), UDim2.new())
			else
				icone(v, a.vignette[1], 34, UDim2.fromScale(0.5, 0.5), nil, a.vignette[2])
			end
			if a.rarete then -- une pastille de rareté dans le coin
				arrondir(cadre(v, { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = a.rarete[2] }), 4, 0)
			end
			if a.etat == "equipe" or a.etat == "possede" then
				icone(v, "coche", 16, UDim2.new(1, -8, 1, -8))
			end
		end
		montrer(rang)
		vignettes.CanvasPosition = Vector2.new(0, math.max((rang - 1) // 5 - 1, 0) * 54)
	end
	if onglet == "robux" then
		-- Les prix en Robux s'affichent dans la fenêtre d'achat de Roblox : elle seule fait foi.
		for nom, d in CONFIG.Passes do
			local e = i.passes[nom]
			local vip = nom == "vip"
			local avantages = d.effet:gsub(" et ", ", "):split(", ")
			for n, x in avantages do
				avantages[n] = x:sub(1, 1):upper() .. x:sub(2)
			end
			carte(d.nom, avantages, e.possede and "À toi !" or e.dispo and "Voir le prix" or "Bientôt", e.possede and "equipe" or not e.dispo and "indisponible", function()
				if not e.possede then
					action:FireServer("passe", nom)
				end
			end, function(f)
				if vip then
					UI.portrait(f, "raton1", UDim2.fromOffset(370, 400), UDim2.fromOffset(0, 111), 7)
				end
				icone(f, vip and "couronne" or nom == "collection" and "h_trophee" or "chapeau", vip and 150 or 200, UDim2.fromOffset(185, vip and 105 or 250)).Rotation = vip and -6 or 0
			end, { vip and "couronne" or nom == "collection" and "h_trophee" or "chapeau" })
		end
		for k, d in i.packs do
			carte(d.nom, d.effet or d.pieces .. " pièces", d.dispo and "Voir le prix" or "Bientôt", not d.dispo and "indisponible", function()
				action:FireServer("pack", k)
			end, function(f)
				icone(f, ROBUX_ICONE[k] or "sac", 200, UDim2.fromOffset(185, 250))
			end, { ROBUX_ICONE[k] or "sac" })
		end
		ranger()
		return
	end
	for _, a in Catalogue.Articles do
		if a.onglet ~= onglet or a.reserve and not aMoi(i, a) then
			continue
		end
		local possede = i.possede[a.id] or a.passe and i.passes[a.passe].possede
		if mien and not aMoi(i, a) then
			continue
		end
		local equipe = a.slot and i.equipe[a.slot] == a.id
		local prix = equipe and "Équipé" or possede and "Équiper" or a.passe and CONFIG.Passes[a.passe].nom or a.rang and "Rang " .. a.rang or "Acheter"
		local dessin = a.dessin or a.id == "ticket" and "cerf" or ICONE_ID[a.id] or ICONE_SLOT[a.slot] or a.id
		local function dessiner(f, y)
			local cerf = a.slot == "cerf" or a.slot == "arme" or a.slot == "coiffe" or a.slot == "bouffon"
			local taille, position = y and UDim2.new(1, -12, 0, 190) or UDim2.fromOffset(370, 470), y and UDim2.fromOffset(6, y) or UDim2.fromOffset(0, 20)
			if a.slot == "sac" then
				UI.portrait(f, "raton2", taille, position, nil, a, true)
			elseif cerf or a.slot == "pelage" or a.costume then
				UI.portrait(f, a.slot == "arme" and a.id or cerf and "chasseur" or UI.PORTRAIT[joueur:GetAttribute("Classe") or "Carry"], taille, position, nil, a.slot ~= "arme" and a, true)
			elseif a.vehicule or a.animal then
				UI.objet(f, a, taille, position, true)
			else
				icone(f, dessin, y and 150 or 200, y and UDim2.new(0.5, 0, 0, 145) or UDim2.fromOffset(185, 250), nil, a.couleur)
			end
		end
		if attendu and attendu[1] == a.id then
			if possede and not attendu[2] or a.conso and (i.stock[a.id] or 0) > attendu[3] then
				UI.feter(hub, a.nom, Catalogue.rarete(a), function(f)
					dessiner(f, 52)
				end)
			end
			attendu = nil
		end
		carte(a.nom, a.conso and a.effet .. "\nEn réserve : " .. (i.stock[a.id] or 0) .. " / 3" or a.effet, prix, equipe and "equipe" or possede and "possede" or a.rang and "indisponible", function()
			attendu = { a.id, possede, i.stock[a.id] or 0 }
			action:FireServer("article", a.id)
			task.wait(0.35)
			rafraichir(mien and "inventaire" or "boutique")
		end, dessiner, { a.slot == "pelage" and "raton" or a.slot == "cerf" and "cerf" or dessin, a.couleur, EN_OBJET[a.slot or ""] and a or nil }, Catalogue.rarete(a), Catalogue.Essai[a.slot or ""] and not possede and function()
			action:FireServer("essayer", a.id)
			fermer() -- pour se voir
		end or a.son and function()
			UI.son(a.son[1], a.son[2] * 0.5, a.son[3])
		end, not possede and a.prix, a.son)
	end
	if #fiches == 0 then
		icone(vitrine, ONGLET_ICONE[onglet], 120, UDim2.fromOffset(333, 170), nil, C.ETEINT)
		texte(vitrine, "Ton inventaire est encore vide", UDim2.fromOffset(560, 40), UDim2.fromOffset(53, 256), 28, C.OS)
		bouton(vitrine, "Voir la boutique", C.JAUNE, UDim2.fromOffset(300, 60), UDim2.fromOffset(183, 318), function()
			ouvrir("boutique")
		end)
		return
	end
	ranger()
end
pages.boutique = { "BOUTIQUE", rayon, "h_boutique" }
pages.inventaire = { "INVENTAIRE", function(p)
	rayon(p, true)
end, "h_sacados" }

---------------------------------------------------------------- Quêtes du jour

local carriere = false -- l'onglet ouvert : quêtes du jour, ou carrière
local function avancement(f, y, large, part, fini)
	local barre = cadre(f, { Position = UDim2.fromOffset(126, y), Size = UDim2.fromOffset(large, 18), BackgroundColor3 = C.ETEINT })
	arrondir(barre, 9, 0)
	arrondir(cadre(barre, { Size = UDim2.fromScale(math.clamp(part, 0, 1), 1), BackgroundColor3 = fini and C.MOUSSE or C.JAUNE }), 9, 0)
	return barre
end
local function pageCarriere(p, moi)
	local rang, suite = CONFIG.Rangs[moi.rang], CONFIG.Rangs[moi.rang + 1]
	local f = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 104), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.25 })
	lisere(f)
	arrondir(cadre(f, { Position = UDim2.fromOffset(20, 10), Size = UDim2.fromOffset(84, 84), BackgroundColor3 = C.JAUNE }), 42, 0)
	texte(f, tostring(moi.rang), UDim2.fromOffset(84, 60), UDim2.fromOffset(20, 22), 52, C.NUIT).UIStroke.Enabled = false
	gauche(texte(f, rang.nom, UDim2.fromOffset(400, 40), UDim2.fromOffset(126, 12), 34, C.JAUNE))
	avancement(f, 66, 400, suite and (moi.points - rang.points) / (suite.points - rang.points) or 1)
	gauche(petit(f, suite and "Encore " .. suite.points - moi.points .. " de réputation" or "Dernier rang. Respect.", UDim2.fromOffset(280, 24), UDim2.fromOffset(546, 62), 18, C.CREME))
	if suite then
		gauche(petit(f, "Ensuite : " .. suite.nom, UDim2.fromOffset(280, 24), UDim2.fromOffset(546, 14), 19, C.OS))
		icone(f, "piece", 20, UDim2.fromOffset(556, 50))
		gauche(texte(f, "+" .. suite.pieces .. (suite.points >= 1000 and (moi.rang + 1) % 2 == 1 and " et un titre" or ""), UDim2.fromOffset(240, 22), UDim2.fromOffset(572, 39), 19, C.JAUNE))
	end
	for k, s in CONFIG.Succes do
		local fait, palier = moi.succes[k], 1
		while palier < 3 and fait >= s.paliers[palier] do
			palier += 1
		end
		local but = s.paliers[palier]
		local fini = fait >= but
		local g = cadre(p, { Position = UDim2.fromOffset((k - 1) % 2 * 424, 172 + (k - 1) // 2 * 85), Size = UDim2.fromOffset(416, 77), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.25 })
		lisere(g)
		icone(g, s.icone, 42, UDim2.fromOffset(38, 38))
		gauche(texte(g, s.nom, UDim2.fromOffset(200, 24), UDim2.fromOffset(74, 6), 21, C.OS))
		gauche(petit(g, s.texte:format(but), UDim2.fromOffset(250, 20), UDim2.fromOffset(74, 30), 17, C.CREME))
		for n = 1, 3 do -- trois pastilles : les paliers gagnés
			arrondir(cadre(g, { Position = UDim2.fromOffset(340 + n * 18, 12), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = fait >= s.paliers[n] and C.JAUNE or C.ETEINT }), 6, 0)
		end
		local barre = cadre(g, { Position = UDim2.fromOffset(74, 57), Size = UDim2.fromOffset(230, 9), BackgroundColor3 = C.ETEINT })
		arrondir(barre, 5, 0)
		arrondir(cadre(barre, { Size = UDim2.fromScale(math.min(fait / but, 1), 1), BackgroundColor3 = fini and C.MOUSSE or C.JAUNE }), 5, 0)
		texte(g, fini and "Terminé" or math.min(fait, but) .. " / " .. but .. "   +" .. CONFIG.PiecesSucces[palier], UDim2.fromOffset(104, 22), UDim2.fromOffset(308, 49), 16, fini and C.MOUSSE or C.JAUNE)
	end
end
-- Talents et outil : tout vient des rangs, rien ne s'achète.
local function pageTalents(p, i)
	local moi = i.carriere
	local function demande(quoi, valeur)
		return function()
			action:FireServer(quoi, valeur)
			task.wait(0.35)
			rafraichir("quetes")
		end
	end
	local function ligne(x, k, dessin, nom, detail)
		local f = cadre(p, { Position = UDim2.fromOffset(x, 126 + (k - 1) * 97), Size = UDim2.fromOffset(416, 89), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.25 })
		lisere(f)
		icone(f, dessin, 46, UDim2.fromOffset(40, 44))
		gauche(texte(f, nom, UDim2.fromOffset(220, 26), UDim2.fromOffset(80, 8), 22, C.OS))
		local t = gauche(petit(f, detail, UDim2.fromOffset(222, 40), UDim2.fromOffset(80, 35), 17, C.CREME))
		t.TextYAlignment = Enum.TextYAlignment.Top
		return f
	end
	local tete = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 58), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.25 })
	lisere(tete)
	arrondir(cadre(tete, { Position = UDim2.fromOffset(12, 9), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = moi.libres > 0 and C.JAUNE or C.ETEINT }), 20, 0)
	texte(tete, tostring(moi.libres), UDim2.fromOffset(40, 28), UDim2.fromOffset(12, 15), 26, moi.libres > 0 and C.NUIT or C.OS).UIStroke.Enabled = false
	gauche(texte(tete, moi.libres > 1 and "points à placer" or moi.libres == 1 and "point à placer" or "Prochain point au prochain rang", UDim2.fromOffset(300, 28), UDim2.fromOffset(64, 15), 22, C.OS))
	gauche(petit(tete, "Un point et des outils viennent avec les rangs. Rien ne s'achète.", UDim2.fromOffset(260, 40), UDim2.fromOffset(376, 9), 17, C.CREME))
	local place = 0
	for k, t in CONFIG.Talents do
		local n = moi.talents[t.id] or 0
		place += n
		local bilan = table.concat(t.bilan:format(math.round(math.max(n, 1) * t.pas * t.echelle * 10) / 10):split("."), ",")
		local f = ligne(0, k, t.icone, t.nom, t.texte .. " : " .. bilan .. (n == 0 and " par niveau" or ""))
		for x = 1, CONFIG.NiveauxTalent do
			arrondir(cadre(f, { Position = UDim2.fromOffset(80 + (x - 1) * 62, 64), Size = UDim2.fromOffset(56, 10), BackgroundColor3 = x <= n and C.JAUNE or C.ETEINT }), 5, 0)
		end
		if n >= CONFIG.NiveauxTalent then
			icone(f, "coche", 34, UDim2.fromOffset(374, 44))
		elseif moi.libres > 0 then
			bouton(f, "+", C.JAUNE, UDim2.fromOffset(58, 58), UDim2.fromOffset(345, 15), demande("talent", t.id))
		end
	end
	local k = 0
	for _, a in Catalogue.Articles do
		if a.slot == "outil" then
			k += 1
			local porte, a_moi = i.equipe.outil == a.id, i.possede[a.id]
			local quoi = a.effet:split("Raton : ")[2]
			local f = ligne(424, k, a.dessin, a.nom, quoi:sub(1, 1):upper() .. quoi:sub(2))
			bouton(f, porte and "Porté" or a_moi and "Prendre" or "Rang " .. a.rang, porte and C.MOUSSE or a_moi and C.JAUNE or C.ETEINT, UDim2.fromOffset(100, 46), UDim2.fromOffset(306, 21), demande("article", a.id))
		end
	end
	if place > 0 then
		bouton(tete, "Tout reprendre", C.CUIR, UDim2.fromOffset(170, 42), UDim2.fromOffset(658, 8), demande("talent", ""))
	end
end
pages.quetes = { "QUÊTES", function(p)
	local i = demander()
	if not i then
		return
	end
	UI.choix(p, { { false, "Du jour" }, { true, "Carrière" }, { "talents", i.carriere.libres > 0 and "Talents (" .. i.carriere.libres .. ")" or "Talents" } }, carriere, UDim2.fromOffset(560, 46), UDim2.fromOffset(0, 0), function(v)
		carriere = v
		rafraichir("quetes")
	end)
	if carriere then
		if carriere == true then
			pageCarriere(p, i.carriere)
		else
			pageTalents(p, i)
		end
		return
	end
	for k, q in i.quetes do
		local fini = q.fait >= q.but
		local f = cadre(p, { Position = UDim2.fromOffset(0, 58 + (k - 1) * 134), Size = UDim2.fromOffset(840, 124), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.25 })
		lisere(f)
		arrondir(cadre(f, { Position = UDim2.fromOffset(18, 18), Size = UDim2.fromOffset(88, 88), BackgroundColor3 = C.CUIR }), 44, 0)
		icone(f, q.icone, 58, UDim2.fromOffset(62, 62))
		gauche(texte(f, q.texte, UDim2.fromOffset(500, 36), UDim2.fromOffset(126, 18), 27, C.OS))
		avancement(f, 74, 400, q.fait / q.but, fini)
		gauche(texte(f, q.fait .. " / " .. q.but, UDim2.fromOffset(110, 28), UDim2.fromOffset(540, 69), 22, C.CREME))
		icone(f, fini and "coche" or "piece", 40, UDim2.fromOffset(690, 62))
		gauche(texte(f, fini and "Payée" or "+" .. q.pieces, UDim2.fromOffset(110, 44), UDim2.fromOffset(720, 40), 34, fini and C.MOUSSE or C.JAUNE))
	end
	local reste = 86400 - os.time() % 86400
	petit(p, (i.charge and "" or "Ta fiche se charge encore. ") .. "Payées toutes seules, dès qu'elles sont finies. Trois nouvelles dans " .. reste // 3600 .. " h " .. reste // 60 % 60 .. ".", UDim2.fromOffset(830, 26), UDim2.fromOffset(4, 468), 18, C.CREME)
end, "h_quete" }

---------------------------------------------------------------- Réglages

local function appliquer()
	UI.parler(joueur:GetAttribute("Langue") or reglages.langue)
	UI.musique.Volume, UI.effets.Volume, UI.secousses, UI.details = reglages.musique, reglages.effets, reglages.secousses, reglages.details
	UI.bascule, UI.champ = reglages.bascule, math.clamp(reglages.champ, -8, 12)
	if UI.taille ~= reglages.taille then
		UI.agrandir(math.clamp(reglages.taille, 1, 1.25))
	end
end
local function regler(nom, valeur)
	reglages[nom] = valeur
	appliquer()
	action:FireServer("reglage", { nom, valeur })
end
local function choix(p, y, nom, options, valeur, surChoix)
	gauche(texte(p, nom, UDim2.fromOffset(300, 34), UDim2.fromOffset(4, y + 6), 28, C.OS))
	UI.choix(p, options, valeur, UDim2.fromOffset(#options * 130, 42), UDim2.fromOffset(310, y + 2), surChoix)
end
local VOLUMES = { { 0, "Muet" }, { 0.35, "Bas" }, { 0.7, "Moyen" }, { 1, "Fort" } }
local volet = "options"
pages.reglages = { "PARAMÈTRES", function(p)
	UI.choix(p, { { "options", "Réglages" }, { "touches", "Touches" } }, volet, UDim2.fromOffset(400, 44), UDim2.fromOffset(4, 0), function(v)
		volet = v
		rafraichir("reglages")
	end)
	petit(p, "Version " .. CONFIG.Version, UDim2.fromOffset(300, 20), UDim2.fromOffset(532, 12), 16, C.CREME).TextXAlignment = Enum.TextXAlignment.Right
	if volet == "options" then
		local OUI = { { true, "Oui" }, { false, "Non" } }
		for k, d in {
			{ "Musique", VOLUMES, "musique" }, { "Bruitages", VOLUMES, "effets" },
			{ "Courir", { { false, "Maintenir" }, { true, "Basculer" } }, "bascule" }, -- vaut aussi pour la marche discrète
			{ "Champ de vision", { { -8, "Étroit" }, { 0, "Normal" }, { 10, "Large" } }, "champ" },
			{ "Taille de l'affichage", { { 1, "Normal" }, { 1.2, "Grande" } }, "taille" },
			{ "Secousses et flashs", { { true, "Oui" }, { false, "Doux" } }, "secousses" },
			{ "Détails d'ambiance", OUI, "details" }, -- « Non » : pour un appareil qui rame
			{ "Langue", { { "fr", "Français" }, { "en", "English" } }, "langue" },
		} do
			choix(p, 8 + k * 47, d[1], d[2], d[3] == "langue" and UI.langue or reglages[d[3]], function(v)
				regler(d[3], v)
				rafraichir("reglages")
			end)
		end
	else
		local TOUCHES = {
			"Raton", "Maj : courir    Ctrl / C : discret", "Clic : frapper ou lancer    E : agir", "G : capacité    T : boule puante    H : fromage", "F : lampe    B : emote, maintenu : la roue",
			"Chasseur", "Clic : coup de hache    E : capturer, ouvrir", "1 Flair   2 Charge   3 Piège", "4 Cadenas   5 Embuscade", "M : menu et pause    V : parler",
		}
		for k, t in TOUCHES do
			local colonne, ligne = (k - 1) // 5, (k - 1) % 5
			gauche(petit(p, t, UDim2.fromOffset(410, ligne == 0 and 32 or 28), UDim2.fromOffset(4 + colonne * 424, 70 + ligne * 54), ligne == 0 and 28 or 20, ligne == 0 and C.JAUNE or C.OS))
		end
		petit(p, "Manette : stick gauche enfoncé pour courir, R2 pour frapper, Y pour la capacité, croix haut pour la lampe.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 370), 18, C.OS)
	end
	for k, d in { { "Comment jouer", "tuto" }, { "Chat vocal", "vocal" }, { "Crédits", "credits" }, { "Admin", "admin" }, { "Codes", "codes" } } do
		if (d[2] ~= "codes" or joueur:GetAttribute("Codes") and not joueur:GetAttribute("EnPartie")) and (d[2] ~= "admin" or joueur:GetAttribute("Admin")) then
			bouton(p, d[1], C.CUIR, UDim2.fromOffset(160, 46), UDim2.fromOffset(4 + (k - 1) * 168, 452), function()
				ouvrir(d[2])
			end)
		end
	end
end, "h_rouage" }

---------------------------------------------------------------- Comment jouer : cinq pages, ouvertes toutes seules à la première visite

local leconA = 1
pages.tuto = { "COMMENT JOUER", function(p)
	if not reglages.tuto then
		regler("tuto", true)
		leconA = 1
	end
	local lecon, prefere = CONFIG.Tuto[leconA], UserInputService.PreferredInput
	local appareil = prefere == Enum.PreferredInput.Touch and 3 or prefere == Enum.PreferredInput.Gamepad and 2 or 1
	local scene = UI.panneau(p, UDim2.fromOffset(290, 408), UDim2.fromOffset(4, 6))
	if lecon[2] == "vehicule" then
		icone(scene, "h_camion", 210, UDim2.fromOffset(145, 204))
	else
		UI.portrait(scene, lecon[2], UDim2.fromOffset(280, 396), UDim2.fromOffset(5, 6))
	end
	gauche(texte(p, lecon[1], UDim2.fromOffset(520, 48), UDim2.fromOffset(316, 4), 40, C.JAUNE))
	for k = 1, 3 do
		local d = lecon[k + 2]
		local ligne = UI.panneau(p, UDim2.fromOffset(520, 108), UDim2.fromOffset(316, 66 + (k - 1) * 120))
		icone(ligne, d[1], 60, UDim2.fromOffset(52, 54))
		gauche(petit(ligne, d[2]:gsub("{(%w+)}", function(nom)
			return CONFIG.Touches[nom][appareil]
		end), UDim2.fromOffset(400, 88), UDim2.fromOffset(104, 10), 24, C.OS))
	end
	for k = 1, #CONFIG.Tuto do -- où on en est
		arrondir(cadre(p, { Position = UDim2.fromOffset(94 + (k - 1) * 24, 442), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = k == leconA and C.JAUNE or C.ETEINT }), 7, 0)
	end
	local fin, enPartie = leconA == #CONFIG.Tuto, joueur:GetAttribute("EnPartie")
	local function aller(vers)
		leconA = vers
		ouvrir("tuto")
	end
	bouton(p, fin and (enPartie and "Compris" or "Jouer") or "Suivant", C.JAUNE, UDim2.fromOffset(200, 58), UDim2.fromOffset(636, 428), function()
		if not fin then
			aller(leconA + 1)
		else
			leconA = 1
			if enPartie then
				fermer()
			else
				ouvrir("jouer")
			end
		end
	end)
	bouton(p, leconA > 1 and "Retour" or "Passer", C.CUIR, UDim2.fromOffset(150, 58), UDim2.fromOffset(472, 428), function()
		if leconA > 1 then
			aller(leconA - 1)
		else
			fermer()
		end
	end)
end, "h_patte" }

---------------------------------------------------------------- Administration : visible des administrateurs (Config.Admins), et vérifiée par le serveur à chaque ordre

local cibleAdmin, sur = joueur, false -- `sur` : on a déjà cliqué une fois sur Expulser
local ETATS = { actif = { "libre", C.MOUSSE }, aterre = { "à terre", C.ROUILLE }, cage = { "en cage", C.JAUNE }, attrape = { "éliminé", C.ETEINT } }
pages.admin = { "ADMIN", function(p)
	if not joueur:GetAttribute("Admin") then
		return
	end
	if not cibleAdmin.Parent then
		cibleAdmin = joueur
	end
	local tableau = ReplicatedStorage.PartieEnCours
	local enManche, moi = tableau:GetAttribute("EnManche") == true, cibleAdmin == joueur
	local jeSuis = joueur:GetAttribute("EnPartie") == true
	-- Des boutons en grille. Chacun : { ordre, texte, possible maintenant ?, allumé ? }. Ce qui ne servirait à rien est éteint.
	local function grille(titre, x, y, large, parRang, ordres)
		gauche(texte(p, titre, UDim2.fromOffset(large, 24), UDim2.fromOffset(x, y), 21, C.JAUNE))
		local l = (large - (parRang - 1) * 8) / parRang
		for k, d in ordres do
			local b = bouton(p, d[2], d[4] and C.JAUNE or d[1] == "expulser" and sur and C.SANG or C.CUIR, UDim2.fromOffset(l, 42), UDim2.fromOffset(x + (k - 1) % parRang * (l + 8), y + 30 + (k - 1) // parRang * 48), function()
				if d[3] == false then
					return
				elseif d[1] == "expulser" and not sur then
					sur = true
					rafraichir("admin")
					return
				end
				sur = false
				action:FireServer("admin", { d[1], cibleAdmin.UserId })
				task.delay(0.35, rafraichir, "admin")
			end)
			if d[3] == false then
				b.BackgroundTransparency, b.UIStroke.Transparency = 0.6, 0.6
				for _, t in b:GetDescendants() do
					if t:IsA("TextLabel") then
						t.TextTransparency = 0.6
					end
				end
			end
		end
	end
	-- La partie d'un coup d'œil, tenue à jour tant que la page est ouverte.
	local fiche = UI.panneau(p, UDim2.fromOffset(832, 60), UDim2.fromOffset(4, 0))
	local voyant = cadre(fiche, { Position = UDim2.fromOffset(18, 23), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = enManche and C.MOUSSE or C.ETEINT })
	arrondir(voyant, 7, 0)
	local lieu = CONFIG.Lieux[tableau:GetAttribute("Lieu") or ""]
	gauche(texte(fiche, enManche and (lieu and lieu.nom or "Partie") .. ", " .. (CONFIG.Difficultes[tableau:GetAttribute("Diff") or "normal"] or CONFIG.Difficultes.normal).nom or "Pas de partie en cours", UDim2.fromOffset(400, 26), UDim2.fromOffset(46, 7), 23, C.OS))
	gauche(texte(fiche, #Players:GetPlayers() .. " en ligne, version " .. CONFIG.Version, UDim2.fromOffset(400, 18), UDim2.fromOffset(46, 34), 15, C.CREME))
	local compte = texte(fiche, "", UDim2.fromOffset(330, 34), UDim2.fromOffset(486, 13), 27, C.JAUNE)
	compte.TextXAlignment = Enum.TextXAlignment.Right
	task.spawn(function()
		while compte.Parent and compte:IsDescendantOf(fenetre) do
			local r = tableau:GetAttribute("Reste") or 0
			compte.Text = tableau:GetAttribute("EnManche") and ("%d / %d objets    %d:%02d"):format(tableau:GetAttribute("Livres") or 0, tableau:GetAttribute("Quota") or 0, r // 60, r % 60) or (tableau:GetAttribute("File") or 0) .. " en file"
			task.wait(0.5)
		end
	end)
	-- À gauche : qui est là, et ce qu'on peut faire pour lui.
	gauche(texte(p, "Joueurs", UDim2.fromOffset(300, 24), UDim2.fromOffset(4, 72), 21, C.JAUNE))
	local liste = defilant(p, UDim2.fromOffset(404, 178), UDim2.fromOffset(0, 100), UDim2.new(1, -20, 0, 42))
	for _, j in Players:GetPlayers() do
		local b = bouton(liste, "", j == cibleAdmin and C.JAUNE or C.CUIR, UDim2.fromOffset(380, 42), nil, function()
			cibleAdmin, sur = j, false
			rafraichir("admin")
		end)
		local encre = j == cibleAdmin and C.NUIT or C.OS
		local e = j:GetAttribute("EnPartie") and (j:GetAttribute("Role") == "proprio" and { "chasseur", C.ROUILLE } or ETATS[j:GetAttribute("Statut") or ""]) or { j:GetAttribute("EnFile") and "en file" or "décharge", C.CREME }
		gauche(texte(b, j.DisplayName .. (j == joueur and " (toi)" or ""), UDim2.fromOffset(240, 24), UDim2.fromOffset(14, 9), 20, encre)).UIStroke.Enabled = false
		local s = texte(b, e[1], UDim2.fromOffset(104, 20), UDim2.fromOffset(262, 11), 16, j == cibleAdmin and C.NUIT or e[2])
		s.TextXAlignment, s.UIStroke.Enabled = Enum.TextXAlignment.Right, false
	end
	local vivant = enManche and cibleAdmin:GetAttribute("EnPartie") == true and cibleAdmin:GetAttribute("Role") ~= "proprio"
	grille(moi and "Pour toi" or "Pour " .. cibleAdmin.DisplayName, 4, 290, 392, 2, {
		{ "pieces", "+1000 pièces" }, { "ticket", "Prochain chasseur" },
		{ "soigner", "Soigner, relever", vivant }, { "vers", "Aller à lui", not moi },
		{ "amener", "L'amener ici", not moi }, { "expulser", sur and "Sûr ? Expulser" or "Expulser", not moi },
	})
	-- À droite : la partie, le choix du lieu, puis soi.
	grille("La partie", 424, 72, 412, 3, {
		{ "lancer", "Lancer", not enManche, not enManche }, { "temps", "+1 minute", enManche }, { "geler", tableau:GetAttribute("Gele") and "Dégeler" or "Geler le bot", enManche, enManche and tableau:GetAttribute("Gele") },
		{ "courant", "Courant", enManche }, { "ratons", "Ratons gagnent", enManche }, { "cerf", "Chasseur gagne", enManche },
	})
	gauche(texte(p, "Prochain lieu : ton choix l'emporte", UDim2.fromOffset(412, 24), UDim2.fromOffset(424, 202), 21, C.JAUNE))
	UI.choix(p, ordonner(CONFIG.Lieux), joueur:GetAttribute("Lieu") or "hasard", UDim2.fromOffset(412, 42), UDim2.fromOffset(424, 232), function(v)
		action:FireServer("vote", { "Lieu", joueur:GetAttribute("Lieu") ~= v and v }) -- un second clic rend le hasard
		task.delay(0.35, rafraichir, "admin")
	end)
	UI.choix(p, ordonner(CONFIG.Difficultes), joueur:GetAttribute("Difficulte") or "normal", UDim2.fromOffset(412, 42), UDim2.fromOffset(424, 280), function(v)
		action:FireServer("vote", { "Difficulte", v })
		task.delay(0.35, rafraichir, "admin")
	end)
	grille("Toi, en partie", 424, 338, 412, 2, {
		{ "dieu", "Invincible", nil, joueur:GetAttribute("Dieu") }, { "butin", "Aller au butin", jeSuis }, { "camion", "Aller au camion", jeSuis }, { "chasseur", "Aller au chasseur", jeSuis },
	})
end, "h_rouage" }
joueur:GetAttributeChangedSignal("Dieu"):Connect(function()
	rafraichir("admin")
end)

---------------------------------------------------------------- Chat vocal : celui de Roblox, de proximité. Rien n'est simulé.

-- Roblox crée un AudioDeviceInput dans chaque joueur qui a droit à la voix ; pas d'entrée, pas de voix.
local function monMicro()
	return joueur:FindFirstChildOfClass("AudioDeviceInput")
end
local parler = false
local function majMicro()
	local m = monMicro()
	if m then
		m.Muted = reglages.vocal == "muet" or reglages.vocal == "touche" and not parler
	end
end
joueur.ChildAdded:Connect(function(x)
	if x:IsA("AudioDeviceInput") then
		majMicro()
		rafraichir("vocal")
	end
end)
pages.vocal = { "CHAT VOCAL", function(p)
	local g = generation
	local etat = texte(p, "Vérification…", UDim2.fromOffset(830, 34), UDim2.fromOffset(4, 0), 28, C.JAUNE)
	gauche(etat)
	choix(p, 56, "Mon micro", { { "ouvert", "Ouvert" }, { "touche", "Touche V" }, { "muet", "Coupé" } }, reglages.vocal, function(v)
		regler("vocal", v)
		majMicro()
		rafraichir("vocal")
	end)
	gauche(petit(p, "La voix est de proximité : plus on est loin, moins on s'entend. Le chasseur t'entend aussi… Sur manette, garde R3 enfoncé pour parler ; sur téléphone, touche le micro en bas à droite.", UDim2.fromOffset(830, 44), UDim2.fromOffset(4, 116), 16, C.OS))
	gauche(texte(p, "Qui a le micro", UDim2.fromOffset(400, 28), UDim2.fromOffset(4, 176), 26, C.JAUNE))
	local liste = defilant(p, UDim2.new(1, 0, 0, 220), UDim2.fromOffset(0, 210), UDim2.fromOffset(260, 44))
	for _, j in Players:GetPlayers() do
		local f = cadre(liste, { BackgroundColor3 = C.CUIR })
		arrondir(f, 8, 2, C.LAITON)
		local i = icone(f, "micro", 28, UDim2.fromOffset(22, 22))
		gauche(petit(f, j.DisplayName, UDim2.fromOffset(200, 30), UDim2.fromOffset(46, 7), 18, C.OS))
		task.spawn(function()
			while g == generation and j.Parent do
				local m = j:FindFirstChildOfClass("AudioDeviceInput")
				i.Visible = m ~= nil
				f.UIStroke.Color = m and m.Active and not m.Muted and C.MOUSSE or C.LAITON
				task.wait(0.2)
			end
		end)
	end
	gauche(petit(p, "Pour bloquer ou signaler quelqu'un, passe par le menu de Roblox (Échap).", UDim2.fromOffset(830, 22), UDim2.fromOffset(4, 446), 16, C.OS))
	local ok, permis = pcall(VoiceChatService.IsVoiceEnabledForUserIdAsync, VoiceChatService, joueur.UserId)
	if g ~= generation then
		return
	elseif ok and permis and monMicro() then
		etat.Text, etat.TextColor3 = "Micro prêt", C.MOUSSE
	elseif ok and permis then
		etat.Text = "Voix permise pour toi, mais pas active sur ce serveur"
	else
		etat.Text = "Voix indisponible : active-la dans les réglages de ton compte Roblox"
	end
end, "micro" }

---------------------------------------------------------------- Cadeaux, classement, crédits

pages.cadeaux = { "CADEAU DU JOUR", function(p)
	petit(p, "Reviens chaque jour : le cadeau grossit pendant sept jours. Un jour manqué, et on repart au premier.", UDim2.fromOffset(830, 44), UDim2.fromOffset(4, 0), 18, C.OS)
	local i = demander()
	if not i then
		return
	end
	local cadeau = CONFIG.CadeauQuotidien
	for k = 1, cadeau.joursMax do
		local pris, ici = k <= i.serie, k == i.serie
		local f = cadre(p, { Position = UDim2.fromOffset((k - 1) * 120, 70), Size = UDim2.fromOffset(110, 170), BackgroundColor3 = C.BLANC })
		UI.degrade(f, ici and C.JAUNE or C.CUIR, C.NUIT)
		arrondir(f, 10, ici and 3 or 2, ici and C.JAUNE or C.LAITON)
		texte(f, "Jour " .. k, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 8), 22, C.OS)
		icone(f, pris and "coche" or "cadeau", 62, UDim2.fromOffset(55, 82))
		texte(f, "$" .. cadeau.base + cadeau.parJour * (k - 1), UDim2.new(1, 0, 0, 30), UDim2.fromOffset(0, 128), 28, C.JAUNE)
	end
	petit(p, i.charge and "Cadeau d'aujourd'hui déjà dans ta poche." or "Ta fiche se charge encore : le cadeau arrive avec elle.", UDim2.fromOffset(830, 24), UDim2.fromOffset(4, 262), 18, C.JAUNE)
end, "cadeau" }
pages.codes = { "CODES", function(p)
	icone(p, "ticket", 130, UDim2.fromOffset(420, 90))
	petit(p, "Un code ne sert qu'une fois par joueur. On les annonce sur la page du jeu.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 176), 18, C.OS)
	local saisie = cadre(p, { Classe = "TextBox", Position = UDim2.fromOffset(180, 226), Size = UDim2.fromOffset(300, 62), BackgroundColor3 = C.OS, Text = "", PlaceholderText = "Ton code", PlaceholderColor3 = C.LAITON, TextColor3 = C.NUIT, FontFace = UI.CORPS, TextSize = 28, ClearTextOnFocus = false })
	arrondir(saisie, 8, 0)
	saisie:GetPropertyChangedSignal("Text"):Connect(function()
		saisie.Text = saisie.Text:upper():gsub("[^%w]", ""):sub(1, 20)
	end)
	bouton(p, "Valider", C.JAUNE, UDim2.fromOffset(180, 62), UDim2.fromOffset(494, 226), function()
		if saisie.Text ~= "" then
			action:FireServer("code", saisie.Text)
			saisie.Text = ""
		end
	end)
end, "ticket" }
pages.classement = { "TOP VOLEURS", function(p)
	local i = demander()
	if not i then
		return
	end
	local liste = defilant(p, UDim2.fromScale(1, 1), nil, UDim2.new(1, -20, 0, 42))
	for k, e in i.classement do
		local f = cadre(liste, { LayoutOrder = k, BackgroundColor3 = k == 1 and C.LAITON or C.CUIR })
		arrondir(f, 8, 0)
		texte(f, tostring(k), UDim2.fromOffset(50, 34), UDim2.fromOffset(4, 4), 28, C.JAUNE)
		gauche(petit(f, e.nom, UDim2.fromOffset(480, 28), UDim2.fromOffset(70, 7), 20, C.OS))
		texte(f, "$" .. e.total, UDim2.fromOffset(180, 32), UDim2.new(1, -190, 0, 5), 26, C.MOUSSE)
	end
end, "podium" }
pages.credits = { "CRÉDITS", function(p)
	for k, d in {
		{ "DON'T WAKE THE DEER", 46, C.JAUNE }, { "Idée et direction : Ryaan4980", 26, C.OS }, { "Code, décors et interface : fabriqués avec Claude", 26, C.OS },
		{ "Sons, musiques et animations : bibliothèque Roblox", 26, C.OS }, { "La Créature : d'après « SCP-096 » de Dr Dan, SCP Foundation, licence CC BY-SA 3.0", 20, C.OS }, { "Aucun raton laveur n'a été empaillé pendant le développement.", 20, C.JAUNE }, { "Le cerf, lui, n'a pas voulu répondre à nos questions.", 20, C.JAUNE },
	} do
		texte(p, d[1], UDim2.fromOffset(830, 52), UDim2.fromOffset(4, 30 + (k - 1) * 62), d[2], d[3], k > 1 and UI.CORPS or nil)
	end
end, "raton" }

---------------------------------------------------------------- Colonne de boutons, file, ouverture au clavier et à la manette

function basculerPage(page)
	if page == "robux" then
		onglet = "robux"
		ouvrir("boutique")
	elseif ouverte == page then
		fermer()
	else
		ouvrir(page)
	end
end
-- Le menu : un seul bloc, une ligne par page. { mot, icône, page }
local menu = cadre(pied, { Size = UDim2.fromOffset(230, 304), BackgroundTransparency = 1 })
local echelleMenu, neuf = Instance.new("UIScale"), nil
echelleMenu.Parent = menu
local lignes = {}
for k, d in { { "Jouer", "jouer", "jouer" }, { "Boutique", "h_boutique", "boutique" }, { "Inventaire", "h_sacados", "inventaire" }, { "Quêtes", "h_quete", "quetes" }, { "Paramètres", "h_rouage", "reglages" } } do
	local b = cadre(menu, { Classe = "TextButton", AutoButtonColor = false, Text = "", Position = UDim2.fromOffset(0, (k - 1) * 62), Size = UDim2.fromOffset(230, 56), BackgroundColor3 = k == 1 and C.JAUNE or C.CUIR, BackgroundTransparency = k == 1 and 0 or 0.06 })
	lisere(b)
	b.UIStroke.Color, b.UIStroke.Transparency = UI.H.CARTON, 0.6
	icone(b, d[2], k == 1 and 42 or 36, UDim2.new(0, 34, 0.5, 0))
	gauche(texte(b, d[1], UDim2.new(1, -78, 0.56, 0), UDim2.new(0, 68, 0.22, 0), k == 1 and 30 or 25, k == 1 and C.NUIT or C.OS)).UIStroke.Enabled = k > 1 -- l'action principale, en jaune comme partout
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			animer(b, 0.12, k == 1 and { BackgroundColor3 = C.JAUNE:Lerp(C.BLANC, oui and 0.25 or 0) } or { BackgroundColor3 = C.CUIR:Lerp(C.BLANC, oui and 0.15 or 0), BackgroundTransparency = oui and 0 or 0.06 })
		end)
	end
	b.Activated:Connect(function()
		UI.son(88442833509532, 0.5)
		if d[3] == "boutique" then
			neuf.Visible = false
		end
		basculerPage(d[3])
	end)
	lignes[k] = b
	if d[3] == "boutique" then -- jusqu'à la première visite
		neuf = cadre(b, { Position = UDim2.new(1, -22, 0.5, -6), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.SANG })
		arrondir(neuf, 6, 0)
	end
end
-- Avant le premier objet livré : jouer, la boutique, les paramètres. Inventaire et quêtes arrivent ensuite, quand ils veulent dire quelque chose.
local function trierMenu()
	local rang = 0
	for k, b in lignes do
		b.Visible = total.Value > 0 or k ~= 3 and k ~= 4
		if b.Visible then
			b.Position = UDim2.fromOffset(0, rang * 62)
			rang += 1
		end
	end
end
total.Changed:Connect(trierMenu)
trierMenu()
-- Le micro, à côté du nom. Point vert : on t'entend ; gris : coupé ou absent.
local voixBouton = bouton(pied, "", C.CUIR, UDim2.fromOffset(46, 46), UDim2.fromOffset(354, 14), function()
	basculerPage("vocal")
end, "micro")
local voixPoint = cadre(voixBouton, { Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.ETEINT })
arrondir(voixPoint, 6, 0)

-- En bas à gauche, le passe VIP : son seul avantage, écrit en clair. Caché quand on l'a.
local vip = UI.panneau(pied, UDim2.fromOffset(352, 92), UDim2.new(0, 20, 1, -20), Vector2.new(0, 1))
vip.BackgroundTransparency = 0.1
vip.UIStroke.Color, vip.UIStroke.Transparency = C.JAUNE, 0.45
icone(vip, "couronne", 62, UDim2.fromOffset(48, 44))
gauche(texte(vip, CONFIG.Passes.vip.nom, UDim2.fromOffset(160, 28), UDim2.fromOffset(94, 6), 25, C.JAUNE))
gauche(texte(vip, CONFIG.Passes.vip.effet, UDim2.fromOffset(250, 20), UDim2.fromOffset(94, 34), 17, C.OS))
bouton(vip, "Voir", C.JAUNE, UDim2.fromOffset(96, 28), UDim2.fromOffset(94, 58), function()
	basculerPage("robux")
end)

-- En bas à droite, le classement.
local podium = UI.panneau(pied, UDim2.fromOffset(148, 104), UDim2.new(1, -20, 1, -20), Vector2.new(1, 1))
icone(podium, "h_trophee", 52, UDim2.fromOffset(74, 38))
texte(podium, "Classement", UDim2.fromOffset(132, 26), UDim2.fromOffset(8, 70), 21, C.OS)
cadre(podium, { Classe = "TextButton", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }).Activated:Connect(function()
	basculerPage("classement")
end)

---------------------------------------------------------------- Les titres : au-dessus des têtes, à la décharge seulement

task.spawn(function()
	local plaques = {} -- [joueur] = { plaque, texte }
	while true do
		task.wait(0.5)
		for j, p in plaques do
			if not j.Parent then
				p[1]:Destroy()
				plaques[j] = nil
			end
		end
		for _, j in Players:GetPlayers() do
			local titre = j:GetAttribute("Titre") or j:GetAttribute("Rang") -- sans titre choisi, son rang
			local tete = titre and j:GetAttribute("EnPartie") ~= true and j.Character and j.Character:FindFirstChild("Head")
			local p = plaques[j]
			if tete and not p then
				local g = Instance.new("BillboardGui")
				g.Size, g.StudsOffset, g.MaxDistance, g.ResetOnSpawn, g.Parent = UDim2.fromOffset(250, 38), Vector3.new(0, 4.4, 0), 90, false, joueur.PlayerGui
				local fond = UI.panneau(g, UDim2.fromOffset(246, 34), UDim2.fromOffset(2, 2), nil, 16)
				fond.UIStroke.Color, fond.UIStroke.Transparency, fond.UIStroke.Thickness = C.JAUNE, 0.45, 2
				p = { g, texte(fond, "", UDim2.fromOffset(226, 26), UDim2.fromOffset(10, 4), 22, C.JAUNE), fond.UIStroke }
				local reflet = Instance.new("UIGradient") -- un reflet traverse le titre
				reflet.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 0.86, 0.6)), ColorSequenceKeypoint.new(0.5, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(1, Color3.new(1, 0.86, 0.6)) })
				reflet.Rotation, reflet.Offset, reflet.Parent = 20, Vector2.new(-1, 0), p[2]
				game:GetService("TweenService"):Create(reflet, TweenInfo.new(1.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1), { Offset = Vector2.new(1, 0) }):Play()
				plaques[j] = p
			end
			if p then
				p[1].Enabled, p[1].Adornee = tete ~= nil and tete ~= false, tete or nil
				p[2].Text, p[2].TextColor3 = titre or "", j:GetAttribute("Titre") and C.JAUNE or C.OS
				p[3].Transparency = j:GetAttribute("Titre") and 0.1 or 0.7
			end
		end
	end
end)

---------------------------------------------------------------- Récompense du jour, sous l'argent

local jour = UI.panneau(pied, UDim2.fromOffset(204, 66), UDim2.new(1, -224, 0, 74))
icone(jour, "cadeau", 42, UDim2.fromOffset(34, 33))
gauche(texte(jour, "Récompense du jour", UDim2.fromOffset(134, 22), UDim2.fromOffset(64, 9), 18, C.OS))
local jourTemps = gauche(texte(jour, "", UDim2.fromOffset(134, 26), UDim2.fromOffset(64, 32), 23, C.JAUNE))
cadre(jour, { Classe = "TextButton", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }).Activated:Connect(function()
	basculerPage("cadeaux")
end)

-- Le portail tourne : toutes les pièces bougent en un seul appel, et seulement si on est sur la place.
task.spawn(function()
	local pieces3D, depart, axe = {}, {}, nil
	local ondes, halo = {}, nil
	while true do
		task.wait(1 / 30)
		if not accueil.Visible then
			continue
		end
		local decor = workspace:FindFirstChild("Decor")
		local place = decor and decor:FindFirstChild("Hub")
		if place and not axe then
			for _, p in place:GetChildren() do
				if p.Name == "Spirale" then
					table.insert(pieces3D, p)
					axe = axe or p:GetAttribute("Axe")
				end
			end
			for k, p in axe and pieces3D or {} do
				depart[k] = p.CFrame - axe
			end
			for _, p in axe and place:GetChildren() or {} do
				if p.Name == "Onde" then
					table.insert(ondes, { p, p.CFrame - axe, p:GetAttribute("Rang") })
				end
			end
			halo = place:FindFirstChild("LueurPortail", true)
		end
		if axe then
			local tour, places = CFrame.new(axe) * CFrame.Angles(0, 0, -os.clock() * 0.5), {}
			for k, cf in depart do
				places[k] = tour * cf
			end
			local toutes = table.clone(pieces3D)
			local t = os.clock()
			for k, o in ondes do -- distorsion : chaque anneau respire à contretemps, et ondule le long de son tour
				local v = o[2].Position
				local angle = math.atan2(v.Y, v.X)
				local gonfle = 1 + 0.14 * math.sin(t * 2.6 - o[3] * 1.3) + 0.06 * math.sin(angle * 3 + t * 3.4)
				table.insert(toutes, o[1])
				table.insert(places, CFrame.new(axe) * CFrame.Angles(0, 0, t * 0.25) * (o[2].Rotation + v * Vector3.new(gonfle, gonfle, 1)))
			end
			workspace:BulkMoveTo(toutes, places, Enum.BulkMoveMode.FireCFrameChanged)
			if halo then -- battement lent, avec un sursaut toutes les six secondes
				halo.Brightness = 1.5 + 0.5 * math.sin(t * 2.6) + math.max(0, 1 - t % 6 * 2.5) * 1.6
			end
		end
	end
end)
local flammes, lueur, dalles, bougies = {}, nil, {}, {}
task.spawn(function()
	while true do
		task.wait(0.1)
		if not accueil.Visible then
			continue
		end
		-- Le feu de camp respire, même derrière une fenêtre.
		local decor = workspace:FindFirstChild("Decor")
		local place = decor and decor:FindFirstChild("Hub")
		local t = os.clock()
		if place and not flammes[1] then
			for _, p in place:GetChildren() do
				if p.Name == "Flamme" then
					table.insert(flammes, { p, p.Size, p.CFrame })
				elseif p.Name == "Dalle" then
					table.insert(dalles, { p, p.Color:Lerp(C.NUIT, 0.72), p.Color:Lerp(C.OS, 0.25), 0 })
				end
			end
			lueur = place:FindFirstChild("LueurFeu", true)
			for _, l in place:GetDescendants() do -- les lustres et le feu du hall
				if l.Name == "LueurBougie" then
					table.insert(bougies, { l, l.Brightness })
				end
			end
		end
		for k, q in bougies do
			q[1].Brightness = q[2] * (1 + math.noise(t * 2.6, k * 5.3) * 0.3)
		end
		for k, f in flammes do
			local h = 1 + math.noise(t * 2.2, (k + 3) // 4 * 7.3) * 0.7
			f[1].Size = f[2] * Vector3.new(1, h, 1)
			f[1].CFrame = f[3] + Vector3.new(math.noise(t * 1.6, (k + 3) // 4) * 0.3, f[2].Y * (h - 1) / 2, 0)
		end
		-- La piste de l'arrière-cour : un damier qui change à chaque temps, et la dalle où l'on marche s'allume puis s'éteint doucement.
		local moi = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
		if dalles[1] and moi and (moi.Position - dalles[1][1].Position).Magnitude < 70 then -- de loin, personne ne la voit
			local pieds = {}
			for _, j in Players:GetPlayers() do
				local h = j.Character and j.Character:FindFirstChild("HumanoidRootPart")
				table.insert(pieds, h and h.Position or nil)
			end
			for k, q in dalles do
				local p = q[1].Position
				q[4] = math.max(q[4] - 0.12, (k + math.floor(t * 2)) % 2 * 0.3)
				for _, h in pieds do
					if math.abs(h.X - p.X) < 2 and math.abs(h.Z - p.Z) < 2 and h.Y - p.Y < 7 then
						q[4] = 1
					end
				end
				q[1].Color = q[2]:Lerp(q[3], q[4])
			end
		end
		if lueur then
			lueur.Brightness = 1.7 + math.noise(t * 3, 4) * 0.8
		end
		if not pied.Visible then
			continue
		end
		local reste = 86400 - os.time() % 86400 -- le cadeau change à minuit, heure universelle
		jourTemps.Text = string.format("%02d:%02d:%02d", reste // 3600, reste // 60 % 60, reste % 60)
		local m = monMicro()
		local ouvert = m ~= nil and not m.Muted
		voixPoint.BackgroundColor3 = ouvert and C.MOUSSE or C.ETEINT
	end
end)
-- Au doigt, le pouce gauche occupe le bas : le menu remonte.
local pauseBouton
local vipPossede = false
local function majTactile()
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	menu.AnchorPoint, menu.Position = Vector2.new(0, tactile and 0 or 1), tactile and UDim2.fromOffset(20, 106) or UDim2.new(0, 20, 1, -130)
	echelleMenu.Scale = tactile and 1.35 or 1 -- des lignes assez hautes pour le pouce
	podium.AnchorPoint, podium.Position = Vector2.new(1, tactile and 0 or 1), tactile and UDim2.new(1, -20, 0, 150) or UDim2.new(1, -20, 1, -20) -- le bouton de saut est en bas à droite
	-- Au doigt, la fenêtre prend toute la hauteur : ses boutons grandissent d'autant.
	local v, e = workspace.CurrentCamera.ViewportSize - GuiService:GetGuiInset(), hub:FindFirstChildOfClass("UIScale").Scale
	echelleFenetre.Scale = tactile and math.max(1, math.min((v.Y - 12) / 600, (v.X - 24) / 880) / e) or 1
	fenetre.Position = UDim2.new(0.5, 0, 0.5, 0)
	vip.Visible = not tactile and not vipPossede
	pauseBouton.Visible = tactile and joueur:GetAttribute("EnPartie") == true
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(majTactile)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	task.defer(majTactile) -- après l'échelle du hub
end)
local file = cadre(pied, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(420, 50), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.1, Visible = false })
lisere(file, 25)
local fileTexte = gauche(texte(file, "", UDim2.fromOffset(290, 36), UDim2.fromOffset(14, 7), 26, C.JAUNE))
bouton(file, "Quitter", C.CUIR, UDim2.fromOffset(100, 38), UDim2.fromOffset(312, 6), function()
	action:FireServer("file", false)
end)
local function majFile()
	file.Visible = joueur:GetAttribute("EnFile") == true
	fileTexte.Text = "File " .. (tableau:GetAttribute("File") or 0) .. "/" .. CONFIG.JoueursMax .. " · " .. (tableau:GetAttribute("Prevu") or "")
end
tableau:GetAttributeChangedSignal("Prevu"):Connect(majFile)
joueur:GetAttributeChangedSignal("EnFile"):Connect(function()
	majFile()
	if joueur:GetAttribute("EnFile") then
		fermer() -- place libre : on se promène en attendant
	end
end)
tableau:GetAttributeChangedSignal("File"):Connect(majFile)
majFile()

local K = Enum.KeyCode
local contexte = Instance.new("InputContext")
contexte.Name, contexte.Parent = "TrashBanditsMenu", ReplicatedStorage
local function touche(nom, ...)
	local a = Instance.new("InputAction")
	a.Name = nom
	for _, k in { ... } do
		local lien = Instance.new("InputBinding")
		lien.KeyCode, lien.Parent = k, a
	end
	a.Parent = contexte
	return a
end

---------------------------------------------------------------- Pause : la partie continue derrière

local pause = cadre(hub, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.14, Visible = false })
local centre = cadre(pause, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1000, 560), BackgroundTransparency = 1 })
icone(centre, "raton", 170, UDim2.fromOffset(170, 110))
gauche(texte(centre, "DON'T WAKE", UDim2.fromOffset(400, 78), UDim2.fromOffset(276, 28), 66, C.OS)).Rotation = -3
gauche(texte(centre, "THE DEER", UDim2.fromOffset(400, 92), UDim2.fromOffset(276, 98), 80, C.JAUNE)).Rotation = -3
local liste = UI.panneau(centre, UDim2.fromOffset(300, 400), UDim2.fromOffset(690, 40), nil)
local gens = cadre(liste, { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 1, -50), BackgroundTransparency = 1 })
gauche(texte(liste, "Joueurs", UDim2.fromOffset(260, 32), UDim2.fromOffset(16, 10), 27, C.OS))
local abandon, abandonTexte
local function mettrePause(oui)
	pause.Visible = oui
	for _, x in ReplicatedStorage:GetChildren() do -- un clic dans le menu ne doit pas donner un coup de hache
		if x:IsA("InputContext") and x ~= contexte then
			x.Enabled = not oui
		end
	end
	GuiService.SelectedObject = nil
	if not oui then
		return
	end
	abandon.Visible, abandonTexte.Text = joueur:GetAttribute("Role") == "intrus", "Quitter la partie"
	gens:ClearAllChildren()
	liste.Size = UDim2.fromOffset(300, 64 + #Players:GetPlayers() * 54)
	for k, j in Players:GetPlayers() do
		local f = cadre(gens, { Position = UDim2.fromOffset(10, (k - 1) * 54), Size = UDim2.new(1, -20, 0, 48), BackgroundColor3 = C.CUIR, BackgroundTransparency = 0.55 })
		arrondir(f, 12, 0)
		icone(f, j:GetAttribute("Role") == "proprio" and "cerf" or "raton", 34, UDim2.fromOffset(28, 24))
		gauche(petit(f, j.DisplayName, UDim2.fromOffset(210, 26), UDim2.fromOffset(56, 11), 19, C.OS))
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService:Select(centre)
	end
end
bouton(centre, "Reprendre", C.JAUNE, UDim2.fromOffset(400, 74), UDim2.fromOffset(170, 226), function()
	mettrePause(false)
end)
bouton(centre, "Paramètres", C.CUIR, UDim2.fromOffset(400, 62), UDim2.fromOffset(170, 314), function()
	mettrePause(false)
	ouvrir("reglages")
end, "reglages")
abandon, abandonTexte = bouton(centre, "Quitter la partie", C.CUIR, UDim2.fromOffset(400, 62), UDim2.fromOffset(170, 390), function()
	if abandonTexte.Text == "Quitter la partie" then
		abandonTexte.Text = "Sûr ? Ton butin tombe"
	else
		action:FireServer("abandonner")
		mettrePause(false)
	end
end, "croix")
texte(centre, "La partie continue pendant la pause", UDim2.fromOffset(400, 24), UDim2.fromOffset(170, 470), 18, C.CREME)
local contrat = texte(centre, "", UDim2.fromOffset(560, 24), UDim2.fromOffset(90, 500), 20, C.JAUNE)
local function majContrat()
	local c = CONFIG.Contrats[tableau:GetAttribute("Contrat") or ""]
	contrat.Text = c and "Contrat : " .. (c.prix and c.nom or c.effet) or ""
end
tableau:GetAttributeChangedSignal("Contrat"):Connect(majContrat)
majContrat()
pauseBouton = bouton(hub, "", C.CUIR, UDim2.fromOffset(52, 52), UDim2.fromOffset(292, 8), function()
	mettrePause(not pause.Visible)
end, "reglages")
majTactile()

touche("Menu", K.M, K.ButtonSelect).Pressed:Connect(function()
	if ouverte then
		fermer()
	elseif joueur:GetAttribute("EnPartie") then
		mettrePause(not pause.Visible)
	else
		ouvrir("jouer")
	end
end)
local voix = touche("Parler", K.V, K.ButtonR3)
voix.StateChanged:Connect(function()
	parler = voix:GetState() == true
	majMicro()
end)
-- Téléphone : toucher le micro coupe ou rouvre.
local muet = cadre(UI.ecran("MicroTactile", 6), { Classe = "TextButton", AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, Text = "", Selectable = false })
muet.Activated:Connect(function()
	if monMicro() then
		regler("vocal", reglages.vocal == "muet" and "ouvert" or "muet")
		majMicro()
		rafraichir("vocal")
	end
end)

local function basculer()
	local visible = joueur:GetAttribute("EnPartie") ~= true and joueur:GetAttribute("Film") ~= true
	accueil.Visible = visible
	mettrePause(false)
	majTactile()
	muet.Visible = not visible -- à la décharge, la page Chat vocal suffit
	fermer()
end
joueur:GetAttributeChangedSignal("EnPartie"):Connect(basculer)
joueur:GetAttributeChangedSignal("Film"):Connect(basculer)
basculer()
effet.OnClientEvent:Connect(function(nom, page) -- comptoirs de la décharge
	if nom == "menu" then
		ouvrir(page == "prive" and "jouer" or page)
	end
end)
joueur:GetAttributeChangedSignal("Page"):Connect(function() -- demandé par le script Client
	local page = joueur:GetAttribute("Page")
	if page then
		joueur:SetAttribute("Page", nil)
		ouvrir(page)
	end
end)
---------------------------------------------------------------- La roue : quatre signaux au centre, huit emotes autour. UI.roue(ouvrir, choisir) est appelée par le script Client.

do
	local ecranRoue = UI.ecran("Roue", 6)
	UI.adapter(ecranRoue, 0.6)
	local voile = cadre(ecranRoue, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.45, Visible = false })
	local disque = cadre(voile, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(520, 520), BackgroundTransparency = 1 })
	local possede, equipee, page, survol = {}, nil, 0, nil
	local dessinerRoue
	local function lancer(id)
		if id == "page" then
			page += 1
			dessinerRoue()
			return
		end
		local signal = false
		for _, s in CONFIG.Signaux do
			signal = signal or s.id == id
		end
		if not signal then
			UI.derniereEmote = id
		end
		UI.roue(false)
		action:FireServer("emote", id)
	end
	local function rondelle(id, dessin, nom, taille, x, y, couleur)
		local b = cadre(disque, { Classe = "TextButton", Name = id, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(taille, taille), BackgroundColor3 = UI.H.CHARBON, BackgroundTransparency = 0.12 })
		arrondir(b, taille / 2, 2, couleur)
		icone(b, dessin, taille * 0.44, UDim2.fromScale(0.5, 0.38))
		local t = texte(b, nom, UDim2.fromOffset(taille - 14, taille * 0.32), UDim2.new(0.5, -(taille - 14) / 2, 0.6, 0), taille > 100 and 17 or 15, C.OS)
		t.TextWrapped = true
		local function eclairer(oui)
			survol = oui and id or survol == id and nil or survol
			b.BackgroundColor3, b.ZIndex = oui and C.CUIR or UI.H.CHARBON, oui and 3 or 1
			animer(b, 0.1, { Size = UDim2.fromOffset(taille * (oui and 1.1 or 1), taille * (oui and 1.1 or 1)) })
		end
		b.MouseEnter:Connect(function()
			eclairer(true)
		end)
		b.MouseLeave:Connect(function()
			eclairer(false)
		end)
		b.Activated:Connect(function()
			lancer(id)
		end)
		return b
	end
	function dessinerRoue()
		survol = nil
		disque:ClearAllChildren()
		for k, s in CONFIG.Signaux do
			rondelle(s.id, s.icone, s.texte, 96, (k - 1) % 2 * 104 - 52, (k - 1) // 2 * 104 - 52, C.JAUNE)
		end
		local liste = { { "danse", "danse", "Danse" } }
		for _, a in Catalogue.Articles do
			if a.slot == "emote" and possede[a.id] then
				table.insert(liste, a.id == equipee and 1 or #liste + 1, { a.id, a.dessin or "danse", a.nom })
			end
		end
		local parPage = #liste > 8 and 7 or 8
		page = page % math.ceil(#liste / parPage)
		for k = 1, 8 do
			local e = liste[page * parPage + k]
			if #liste > 8 and k == 8 then
				e = { "page", "plus", (page + 1) .. " / " .. math.ceil(#liste / parPage) }
			end
			local a = (k - 1) * math.pi / 4
			if e then
				rondelle(e[1], e[2], e[3], 116, math.sin(a) * 200, -math.cos(a) * 200, UI.H.ETEINT)
			elseif k == #liste + 1 then
				local t = texte(disque, "D'autres emotes à la boutique", UDim2.fromOffset(120, 60), UDim2.new(0.5, math.sin(a) * 200 - 60, 0.5, -math.cos(a) * 200 - 30), 16, C.CREME)
				t.TextWrapped = true
			end
		end
	end
	function UI.roue(ouvrir, choisir)
		local vise = survol
		if ouvrir and (ouverte or joueur:GetAttribute("Film")) then
			return
		end
		UI.roueOuverte, voile.Visible = ouvrir, ouvrir
		if not ouvrir then
			if choisir and vise and vise ~= "page" then
				lancer(vise)
			end
			return
		end
		page = 0
		dessinerRoue()
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService:Select(disque)
		end
		local ok, i = pcall(infos.InvokeServer, infos) -- ce qu'il possède a pu changer
		if ok and i then
			possede, equipee = i.possede or {}, i.equipe and i.equipe.emote
			if UI.roueOuverte and page == 0 then
				dessinerRoue()
			end
		end
	end
	voile.Activated:Connect(function()
		UI.roue(false)
	end)
	joueur:GetAttributeChangedSignal("EnPartie"):Connect(function()
		UI.roue(false)
	end)
end

-- Réglages enregistrés : appliqués dès que la fiche est là.
local function reprendre()
	local ok, i = pcall(infos.InvokeServer, infos)
	for nom, valeur in ok and i and i.reglages or {} do
		if reglages[nom] ~= nil then
			reglages[nom] = valeur
		end
	end
	vipPossede = ok and i and i.passes.vip.possede or false
	appliquer()
	joueur:SetAttribute("Debutant", ok and i and i.charge and not reglages.pas or nil) -- lu par le HUD : ses premiers pas
	majMicro()
	majTactile()
	if not reglages.tuto and not joueur:GetAttribute("EnPartie") and not ouverte then -- première visite
		ouvrir("tuto")
	end
end
joueur:GetAttributeChangedSignal("FicheChargee"):Connect(reprendre)
if joueur:GetAttribute("FicheChargee") then
	reprendre()
end
