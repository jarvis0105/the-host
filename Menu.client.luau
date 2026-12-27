-- Trash Bandits — menus du hub (StarterPlayer > StarterPlayerScripts, LocalScript nommé « Menu »).
-- Raton, boutique, inventaire, quêtes, paramètres, chat vocal, crédits, cadeaux et classement. Le serveur décide de tout : ici on affiche et on demande.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VoiceChatService = game:GetService("VoiceChatService")
local UI = require(ReplicatedStorage:WaitForChild("Interface"))
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local Catalogue = require(ReplicatedStorage:WaitForChild("Catalogue"))
-- Des cartes sombres sur la nuit ; l'ambre dit ce qui est choisi ou ce qui agit, rien d'autre. Composants dans Interface.
local C, P, cadre, icone, arrondir, animer, bouton, gauche, carte, contour = UI.C, UI.P, UI.cadre, UI.picto, UI.arrondir, UI.animer, UI.bouton, UI.gauche, UI.carte, UI.contour
local function texte(parent, contenu, taille, position, px, couleur, police)
	return UI.texte(parent, contenu, taille, position, px, couleur or P.TEXTE, police)
end
local function survoler(b, repos, actif) -- souris et manette
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			animer(b, 0.12, { BackgroundColor3 = oui and (actif or P.SURVOL) or repos or P.CARTE })
		end)
	end
end

local joueur = Players.LocalPlayer
local tableau = ReplicatedStorage:WaitForChild("PartieEnCours")
local canal = ReplicatedStorage:WaitForChild("PasChezMoi")
local action, infos, effet = canal:WaitForChild("Action"), canal:WaitForChild("Infos"), canal:WaitForChild("Effet")
local pieces = joueur:WaitForChild("leaderstats"):WaitForChild("Pièces")

local hub = UI.ecran("Hub", 5)
UI.adapter(hub)
local pages, ouverte = {}, nil -- [nom] = { titre, construire(corps) }
local reglages = { musique = 1, effets = 1, secousses = not GuiService.ReducedMotionEnabled, details = UserInputService.PreferredInput ~= Enum.PreferredInput.Touch, tuto = false, pas = false, bascule = UserInputService.PreferredInput == Enum.PreferredInput.Touch, champ = 0, taille = 1, vocal = "ouvert" }

---------------------------------------------------------------- Accueil : tout ce qui est à soi, dans un seul bloc en haut à gauche

-- La liste de joueurs de Roblox tomberait pile sur l'argent ; le classement a son bouton.
pcall(game:GetService("StarterGui").SetCoreGuiEnabled, game:GetService("StarterGui"), Enum.CoreGuiType.PlayerList, false)
local accueil = cadre(hub, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local pied = cadre(accueil, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }) -- le bas de l'écran, caché sous une fenêtre ouverte
local total = joueur.leaderstats:WaitForChild("Butin")
local rafraichir, basculerPage

-- En haut à gauche, un seul bloc : ton raton, ton nom, ton niveau, tes pièces, le cadeau du jour, et ta chance d'être le chasseur.
local identite = carte(pied, UDim2.fromOffset(390, 138), UDim2.new(1, -28, 0, 24), Vector2.new(1, 0))
identite.BackgroundTransparency = 0.12
local echelleFiche = Instance.new("UIScale")
echelleFiche.Parent = identite
local rond = cadre(identite, { Position = UDim2.fromOffset(18, 16), Size = UDim2.fromOffset(50, 50), BackgroundColor3 = P.SURVOL })
arrondir(rond, 10, 0)
local function majVisage()
	if not rond:FindFirstChildOfClass("ImageLabel") then -- la tête de son avatar, donnée par Roblox
		arrondir(cadre(rond, { Classe = "ImageLabel", Name = "Tete", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "rbxthumb://type=AvatarHeadShot&id=" .. joueur.UserId .. "&w=150&h=150" }), 10, 0)
	end
end
majVisage()
gauche(texte(identite, joueur.DisplayName, UDim2.fromOffset(126, 21), UDim2.fromOffset(78, 16), 17))
local niveauTexte = gauche(texte(identite, "", UDim2.fromOffset(120, 17), UDim2.fromOffset(78, 38), 14, P.AMBRE, UI.GRAS))
local pleinNiveau = UI.jauge(identite, UDim2.fromOffset(78, 59), UDim2.fromOffset(126, 4), 0)
local argent = carte(identite, UDim2.fromOffset(150, 44), UDim2.fromOffset(326, 19))
argent.BackgroundColor3 = P.SURVOL
UI.icone(argent, "piece", 24, UDim2.fromOffset(22, 22))
Instance.new("UIScale", argent)
argent.AnchorPoint = Vector2.new(1, 0)
local argentTexte = gauche(texte(argent, "", UDim2.fromOffset(68, 28), UDim2.fromOffset(40, 8), 20))
bouton(argent, "", UI.V.VERT, UDim2.fromOffset(30, 30), UDim2.new(1, -36, 0, 7), function()
	basculerPage("robux")
end, "plus")
-- Le niveau n'est qu'une lecture du butin total : 100 $, puis 300, 600, 1000…
local function majPieces()
	argentTexte.Text = tostring(pieces.Value):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	local x = total.Value / 50
	local n = math.floor((1 + math.sqrt(1 + 4 * x)) / 2)
	niveauTexte.Text = "Niveau " .. n
	local part = math.clamp((x - n * (n - 1)) / (2 * n), 0, 1)
	animer(pleinNiveau, 0.4, { Size = UDim2.fromScale(part, 1) })
end
pieces.Changed:Connect(majPieces)
total.Changed:Connect(majPieces)
majPieces()

---------------------------------------------------------------- Fenêtre unique : une page à la fois

-- Une fenêtre ouverte assombrit la place : on ne lit qu'une chose à la fois.
local ombre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.35, Visible = false })
local fenetre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24), Size = UDim2.fromOffset(880, 600), BackgroundTransparency = 1, Visible = false, Active = true })
local echelleFenetre = Instance.new("UIScale")
echelleFenetre.Parent = fenetre
arrondir(cadre(fenetre, { Position = UDim2.fromOffset(-20, -10), Size = UDim2.new(1, 40, 1, 20), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.03, ZIndex = -1 }), 20, 1, P.SURVOL)
local dessinPage = icone(fenetre, "", 26, UDim2.fromOffset(20, 31))
local titrePage = gauche(texte(fenetre, "", UDim2.fromOffset(430, 36), UDim2.fromOffset(46, 13), 28))
local resteFenetre = texte(fenetre, "", UDim2.fromOffset(190, 20), UDim2.new(0.5, -95, 0, 22), 15, P.DOUX, UI.CORPS) -- fenêtre ouverte, on voit encore quand ça part
local corps = cadre(fenetre, { Position = UDim2.fromOffset(20, 70), Size = UDim2.new(1, -40, 1, -86), BackgroundTransparency = 1 })
local generation = 0 -- une page remplacée n'écrit plus rien
local occupe = false
local function majOccupe() -- seul dans le hall, le départ attend qu'on ait fini de lire sa fenêtre
	local oui = ouverte ~= nil 
	if oui ~= occupe then
		occupe = oui
		action:FireServer("occupe", oui)
	end
end
local function fermer()
	ouverte = nil
	hub.DisplayOrder = 5
	generation += 1
	fenetre.Visible, ombre.Visible, pied.Visible = false, false, true
	joueur:SetAttribute("Fenetre", nil) -- lu par le HUD : son bandeau s'efface derrière une fenêtre
	argent.Parent, argent.Position = identite, UDim2.fromOffset(326, 19)
	GuiService.SelectedObject = nil
	argent.UIScale.Scale = 0.8
	majOccupe()
end
local fermeture = bouton(fenetre, "", UI.V.ROUGE, UDim2.fromOffset(44, 44), UDim2.new(1, -46, 0, 8), fermer, "croix")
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
	hub.DisplayOrder = nom == "admin" and 40 or 5 -- le panneau passe devant tout, même un film
	majOccupe()
	vider()
	titrePage.Text, fenetre.Visible, ombre.Visible, pied.Visible = p[1], true, true, false
	joueur:SetAttribute("Fenetre", true)
	UI.dessiner(dessinPage, p[3], nil, P.AMBRE, P.FOND)
	fenetre.Position = UDim2.new(0.5, 0, 0.5, 14)
	animer(fenetre, 0.22, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quint)
	if not joueur:GetAttribute("EnPartie") then -- une seule bourse à l'écran : elle suit la fenêtre
		argent.Parent, argent.Position = fenetre, UDim2.new(1, -58, 0, 6)
		argent.UIScale.Scale = 1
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
	local s = cadre(parent, { Classe = "ScrollingFrame", Size = taille, Position = position, BackgroundTransparency = 1, ScrollBarThickness = 5, ScrollBarImageColor3 = P.DOUX, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y })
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

---------------------------------------------------------------- Mon raton : qui l'on est, contre qui, avec qui. Le lieu se choisit au hall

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
pages.raton = { "Mon personnage", function(p)
	local lui = carte(p, UDim2.fromOffset(414, 286), UDim2.fromOffset(0, 4))
	local habit = joueur.Character and joueur.Character:FindFirstChild("Deguisement")
	habit = habit and habit:FindFirstChild("Corps")
	UI.portrait(lui, UI.entier(habit) and habit or "raton1", UDim2.fromOffset(394, 270), UDim2.fromOffset(10, 8), nil, nil, true)
	local tenue = carte(p, UDim2.fromOffset(414, 286), UDim2.fromOffset(426, 4))
	gauche(texte(tenue, "Tous les voleurs se valent", UDim2.fromOffset(370, 28), UDim2.fromOffset(22, 20), 22))
	local suite0 = gauche(petit(tenue, "Le même corps et les mêmes règles pour tous. La combinaison change l'allure, jamais la partie.", UDim2.fromOffset(370, 66), UDim2.fromOffset(22, 56), 17, P.DOUX))
	suite0.TextYAlignment = Enum.TextYAlignment.Top
	bouton(tenue, "Mes objets", C.CUIR, UDim2.fromOffset(370, 50), UDim2.fromOffset(22, 150), function()
		ouvrir("inventaire")
	end)
	bouton(tenue, "Voir la boutique", C.CUIR, UDim2.fromOffset(370, 50), UDim2.fromOffset(22, 212), function()
		ouvrir("boutique")
	end)
	local difficulte = joueur:GetAttribute("Difficulte") or "normal"
	gauche(texte(p, "Ton rôle", UDim2.fromOffset(300, 22), UDim2.fromOffset(2, 306), 17, P.DOUX, UI.CORPS))
	UI.choix(p, { { "auto", "Peu importe" }, { "raton", "Voleur" }, { "cerf", "Chasseur" } }, joueur:GetAttribute("Preference") or "auto", UDim2.fromOffset(414, 46), UDim2.fromOffset(0, 332), function(v)
		action:FireServer("preference", v)
	end)
	gauche(texte(p, "Difficulté", UDim2.fromOffset(300, 22), UDim2.fromOffset(428, 306), 17, P.DOUX, UI.CORPS))
	UI.choix(p, ordonner(CONFIG.Difficultes), difficulte, UDim2.fromOffset(414, 46), UDim2.fromOffset(426, 332), function(v)
		action:FireServer("vote", { "Difficulte", v })
	end)
	local gain, rangs = CONFIG.Difficultes[difficulte].gains, {}
	for _, j in Players:GetPlayers() do
		if j == joueur or j:GetAttribute("EnFile") then
			table.insert(rangs, j:GetAttribute("Niveau") or 1)
		end
	end
	local suite, n = joueur:GetAttribute("Nuits") or 0, #Players:GetPlayers()
	local duree = CONFIG.Durees[math.clamp(n, 1, #CONFIG.Durees)]
	-- À gauche, ce qui t'attend : la durée, la bande, l'ordinateur, ta série.
	local infosJeu = carte(p, UDim2.fromOffset(414, 116), UDim2.fromOffset(0, 394))
	gauche(texte(infosJeu, duree // 60 .. " min" .. (duree % 60 > 0 and " " .. duree % 60 or "") .. " à tenir", UDim2.fromOffset(380, 26), UDim2.fromOffset(18, 12), 21))
	gauche(petit(infosJeu, (n < CONFIG.Complices.bande and "L'ordinateur complète la bande. " or "") .. "Chasseur ordinateur : niveau " .. CONFIG.niveauBot(rangs) .. " sur " .. CONFIG.BotCerf.niveau.max .. (gain ~= 1 and ", pièces x" .. tostring(gain):gsub("%.", ",") or ""), UDim2.fromOffset(380, 38), UDim2.fromOffset(18, 42), 15, P.DOUX))
	gauche(texte(infosJeu, suite > 0 and "Nuit " .. suite + 1 .. " : pièces +" .. math.round(CONFIG.Nuits.bonus * 100) * math.min(suite, CONFIG.Nuits.max) .. " %, record " .. (joueur:GetAttribute("NuitsRecord") or suite) or "Avec un ami : +" .. CONFIG.BonusAmi * 100 .. " % de pièces", UDim2.fromOffset(380, 20), UDim2.fromOffset(18, 84), 16, suite > 0 and P.AMBRE or P.DOUX, UI.CORPS))
	local prive = carte(p, UDim2.fromOffset(414, 116), UDim2.fromOffset(426, 394))
	if tableau:GetAttribute("Prive") then
		gauche(texte(prive, "Salon privé", UDim2.fromOffset(180, 22), UDim2.fromOffset(18, 14), 16, P.DOUX, UI.CORPS))
		gauche(texte(prive, tableau:GetAttribute("Code") or "······", UDim2.fromOffset(200, 48), UDim2.fromOffset(18, 42), 40, P.AMBRE))
		bouton(prive, "Retour au public", C.CUIR, UDim2.fromOffset(180, 46), UDim2.fromOffset(220, 35), function()
			action:FireServer("quitterPrive")
		end)
		return
	end
	bouton(prive, "Inviter un ami", C.CUIR, UDim2.fromOffset(190, 44), UDim2.fromOffset(12, 11), function()
		if not UI.inviter() then
			UI.son(9118027586, 0.3)
		end
	end)
	bouton(prive, "Créer un salon", C.CUIR, UDim2.fromOffset(190, 44), UDim2.fromOffset(212, 11), function()
		action:FireServer("creerPrive")
	end)
	local saisie = contour(cadre(prive, { Classe = "TextBox", Position = UDim2.fromOffset(12, 62), Size = UDim2.fromOffset(190, 44), BackgroundColor3 = P.FOND, Text = "", PlaceholderText = "Code", PlaceholderColor3 = P.DOUX, TextColor3 = P.TEXTE, FontFace = UI.HUD, TextSize = 20, ClearTextOnFocus = false }), 10)
	saisie:GetPropertyChangedSignal("Text"):Connect(function()
		saisie.Text = saisie.Text:upper():gsub("[^%w]", ""):sub(1, 6)
	end)
	bouton(prive, "Rejoindre", C.CUIR, UDim2.fromOffset(190, 44), UDim2.fromOffset(212, 62), function()
		action:FireServer("rejoindrePrive", saisie.Text)
	end)
end, "raton" }
for _, a in { "Preference", "EnFile", "Difficulte", "Nuits" } do
	joueur:GetAttributeChangedSignal(a):Connect(function()
		rafraichir("raton")
	end)
end
tableau:GetAttributeChangedSignal("Code"):Connect(function()
	rafraichir("raton")
end)

---------------------------------------------------------------- Boutique

local onglet, rang = "skins", 1
local hauteurRayons = 0 -- où l'on en était dans la colonne
local attendu -- { article, déjà possédé, en réserve } : l'achat demandé, fêté quand la fiche du serveur le confirme
local ICONE_SLOT = { bouffon = "bouffon", emote = "danse", effet = "etincelles", demarche = "courir", sac = "sac" }
local ICONE_ID = { chapeau_haut = "chapeau" }
local EN_OBJET = { tete = true, visage = true, cou = true, dos = true, tenue = true, compagnon = true, vehicule = true } -- l'article lui-même, en 3D, plutôt qu'un dessin
local ROBUX_ICONE = { "piece", "piece", "sac", "cerf", "boule" }
local ONGLET_ICONE = { skins = "raton", chapeaux = "chapeau", accessoires = "gilet", compagnons = "patte", vehicules = "camion", sacs = "sac", emotes = "danse", effets = "etincelles", animations = "courir", chasseur = "cerf", pratique = "cafe", robux = "couronne" }
-- La boutique et l'inventaire sont le même rayon ; `mien` ne garde que ce que le joueur possède.
local TEINTES = { "GRIS" } -- les rayons, chacun sa couleur
local SANS_CORPS = { pelage = true, tete = true, visage = true, tenue = true, dos = true, cou = true } -- faits pour l'ancien corps des voleurs : ils ne se portent plus sur le survivant
local function aMoi(i, a)
	if SANS_CORPS[a.slot or ""] or a.id == "compagnon_raton" or a.id == "vehicule_raton" then
		return false
	end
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
	if not mien then -- un rayon dont plus rien n'est en vente ne se montre pas
		rayons = {}
		for _, o in Catalogue.Onglets do
			local vend = o[1] == "robux"
			for _, a in Catalogue.Articles do
				vend = vend or a.onglet == o[1] and not a.reserve
			end
			if vend then
				table.insert(rayons, o)
			end
		end
	end
	local colonne = cadre(p, { Classe = "ScrollingFrame", Size = UDim2.fromOffset(158, 511), BackgroundTransparency = 1, ScrollBarThickness = 3, ScrollBarImageColor3 = P.DOUX, CanvasSize = UDim2.fromOffset(0, #rayons * 48 - 6), ScrollingDirection = Enum.ScrollingDirection.Y })
	for k, o in rayons do -- une seule colonne : un dessin dans son carré de couleur, un mot ; le rayon choisi prend toute la couleur
		local ici, teinte = o[1] == onglet, UI.V[TEINTES[(k - 1) % #TEINTES + 1]]
		local b = cadre(colonne, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(144, 42), Position = UDim2.fromOffset(3, 3 + (k - 1) * 48), BackgroundColor3 = P.CARTE })
		if ici then
			UI.relief(b, teinte, 11)
		else
			arrondir(b, 11, 0)
			arrondir(cadre(b, { Position = UDim2.fromOffset(6, 5), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = teinte }), 9, 0)
			survoler(b, P.CARTE)
		end
		icone(b, ONGLET_ICONE[o[1]], 23, UDim2.fromOffset(22, ici and 19 or 21), nil, C.BLANC, teinte)
		local mot = gauche(texte(b, o[2], UDim2.fromOffset(98, 19), UDim2.fromOffset(45, ici and 10 or 12), 15, P.TEXTE, UI.CORPS))
		if ici then
			UI.graver(mot, 1.5)
		end
		b.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			onglet, rang = o[1], 1
			hauteurRayons = colonne.CanvasPosition.Y
			ouvrir(ouverte)
		end)
	end
	colonne.CanvasPosition = Vector2.new(0, hauteurRayons)
	i = i or demander()
	if not i then
		return
	end
	-- À gauche l'article choisi tourne dans la lumière ; à droite sa fiche et tout le rayon en vignettes.
	local fiches = {}
	local function presenter(nom, detail, prix, etat, surClic, dessiner, vignette, rarete, essayer, cout, sonne)
		table.insert(fiches, { son = sonne, nom = nom, detail = detail, prix = prix, etat = etat, surClic = surClic, dessiner = dessiner, vignette = vignette, rarete = rarete, essayer = essayer, cout = cout })
	end
	local vitrine = cadre(p, { Position = UDim2.fromOffset(170, 0), Size = UDim2.fromOffset(670, 511), BackgroundTransparency = 1 })
	local photo = carte(vitrine, UDim2.fromOffset(362, 511), UDim2.new(), nil, 16) -- l'article tourne dans un rond de lumière dorée
	photo.ClipsDescendants, photo.BackgroundColor3 = true, Color3.fromRGB(30, 29, 34)
	for k = 1, 14 do -- le projecteur : des disques l'un sur l'autre, de plus en plus petits
		local d = 540 - k * 34
		arrondir(cadre(photo, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(181, 238), Size = UDim2.fromOffset(d, d), BackgroundColor3 = Color3.fromRGB(255, 196, 104), BackgroundTransparency = 0.95 }), 300, 0)
	end
	arrondir(cadre(photo, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(181, 446), Size = UDim2.fromOffset(230, 34), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.62 }), 60, 0) -- son ombre au sol
	local article = cadre(photo, { Position = UDim2.fromOffset(-34, 4), Size = UDim2.fromOffset(430, 500), BackgroundTransparency = 1 })
	local legende = texte(photo, "", UDim2.fromOffset(200, 22), UDim2.fromOffset(81, 480), 16, P.DOUX, UI.CORPS)
	local cachet -- la rareté, en badge dans le coin
	local fiche = cadre(vitrine, { Position = UDim2.fromOffset(380, 0), Size = UDim2.fromOffset(284, 511), BackgroundTransparency = 1 })
	local vignettes = cadre(vitrine, { Position = UDim2.fromOffset(380, onglet == "robux" and 146 or 104), Size = UDim2.fromOffset(290, onglet == "robux" and 194 or 232), BackgroundTransparency = 1, Classe = "ScrollingFrame", ScrollBarThickness = 4, ScrollBarImageColor3 = P.DOUX, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y })
	local function montrer(k)
		rang = math.clamp(k, 1, #fiches)
		local a = fiches[rang]
		article:ClearAllChildren()
		fiche:ClearAllChildren()
		a.dessiner(article)
		for _, v in vignettes:GetChildren() do
			v.UIStroke.Thickness, v.BackgroundColor3 = v.Name == tostring(rang) and 3 or 1.6, v.Name == tostring(rang) and P.SURVOL or P.CARTE
			v.UIStroke.Transparency = v.Name == tostring(rang) and 0 or 0.45
		end
		gauche(texte(fiche, a.nom, UDim2.fromOffset(276, 36), UDim2.fromOffset(2, 6), 26))
		legende.Text = a.etat == "equipe" and "Sur toi" or a.etat == "possede" and "À toi" or rang .. " / " .. #fiches
		if cachet then
			cachet:Destroy()
		end
		cachet = a.rarete and UI.badge(photo, a.rarete[1], 15, UDim2.fromOffset(72, 28), a.rarete[2], 112)
		if cachet then
			cachet.ZIndex = 3
		end
		if type(a.detail) == "table" then -- ce que donne un passe, coché
			for n, avantage in a.detail do
				icone(fiche, "coche", 18, UDim2.fromOffset(11, 48 + n * 30), nil, P.VERT, P.FOND)
				gauche(texte(fiche, avantage, UDim2.fromOffset(238, 26), UDim2.fromOffset(32, 35 + n * 30), 17, P.TEXTE, UI.CORPS))
			end
		else
			gauche(petit(fiche, a.detail, UDim2.fromOffset(276, 52), UDim2.fromOffset(2, 44), 16, P.DOUX)).TextYAlignment = Enum.TextYAlignment.Top
		end
		if a.cout then
			UI.icone(fiche, "piece", 26, UDim2.fromOffset(15, 364))
			gauche(texte(fiche, tostring(a.cout), UDim2.fromOffset(200, 42), UDim2.fromOffset(36, 344), 28))
		end
		local couleur = a.etat == "equipe" and C.MOUSSE or a.etat == "indisponible" and C.ETEINT or C.JAUNE
		bouton(fiche, a.prix, couleur, UDim2.fromOffset(280, 54), UDim2.fromOffset(0, 394), a.surClic)
		if a.essayer then
			bouton(fiche, a.son and "Écouter" or "Essayer", UI.V.BLEU, UDim2.fromOffset(280, 46), UDim2.fromOffset(0, 462), a.essayer)
		end
	end
	local function ranger() -- toutes les vignettes, puis l'article en cours
		vignettes.CanvasSize = UDim2.fromOffset(0, math.ceil(#fiches / 4) * 70) -- quatre par rang, trois rangs visibles
		for k, a in fiches do
			local v = contour(cadre(vignettes, { Classe = "TextButton", AutoButtonColor = false, Text = "", BackgroundColor3 = P.CARTE, Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(3 + (k - 1) % 4 * 70, 3 + (k - 1) // 4 * 70) }), 11)
			v.UIStroke.Color = a.rarete and a.rarete[2] or P.DOUX -- son contour dit la rareté
			v.Activated:Connect(function()
				UI.son(88442833509532, 0.5)
				montrer(k)
			end)
			v.Name = tostring(k)
			if a.vignette[3] then
				UI.objet(v, a.vignette[3], UDim2.fromScale(1, 1), UDim2.new())
			else
				UI.icone(v, a.vignette[1], 38, UDim2.fromScale(0.5, 0.5), nil, a.vignette[2]) -- en couleur : c'est elle qui distingue deux skins
			end
			if a.etat == "equipe" or a.etat == "possede" then
				local rond = cadre(v, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -3, 0, 3), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = P.VERT, ZIndex = 4 }) -- déjà à soi
				arrondir(rond, 9, 0)
				icone(rond, "coche", 12, UDim2.fromScale(0.5, 0.5), nil, P.NOIR, P.VERT)
			end
		end
		montrer(rang)
		vignettes.CanvasPosition = Vector2.new(0, math.max((rang - 1) // 4 - 1, 0) * 70)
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
			presenter(d.nom, avantages, e.possede and "À toi !" or e.dispo and "Voir le prix" or "Bientôt", e.possede and "equipe" or not e.dispo and "indisponible", function()
				if not e.possede then
					action:FireServer("passe", nom)
				end
			end, function(f)
				if vip then
					UI.portrait(f, "raton1", UDim2.fromOffset(430, 380), UDim2.fromOffset(0, 110), 7)
				end
				UI.icone(f, vip and "couronne" or nom == "collection" and "h_trophee" or "chapeau", vip and 150 or 200, UDim2.fromOffset(215, vip and 105 or 255)).Rotation = vip and -6 or 0
			end, { vip and "couronne" or nom == "collection" and "h_trophee" or "chapeau" })
		end
		for k, d in i.packs do
			presenter(d.nom, d.effet or d.pieces .. " pièces", d.dispo and "Voir le prix" or "Bientôt", not d.dispo and "indisponible", function()
				action:FireServer("pack", k)
			end, function(f)
				UI.icone(f, ROBUX_ICONE[k] or "sac", 200, UDim2.fromOffset(215, 255))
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
			local taille, position = y and UDim2.fromScale(1, 1) or UDim2.fromOffset(430, 474), y and UDim2.new()
			if a.slot == "sac" then
				UI.portrait(f, "raton1", taille, position, nil, a, true)
			elseif cerf or a.slot == "combinaison" or a.costume then
				UI.portrait(f, a.slot == "arme" and a.id or cerf and "chasseur" or "raton1", taille, position, nil, a.slot ~= "arme" and a, true)
			elseif a.vehicule or a.animal then
				UI.objet(f, a, taille, position, true)
			else
				UI.icone(f, dessin, y and 150 or 200, y and UDim2.fromScale(0.5, 0.5) or UDim2.fromOffset(215, 255), nil, a.couleur)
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
		presenter(a.nom, a.conso and a.effet .. "\nEn réserve : " .. (i.stock[a.id] or 0) .. " / 3" or a.effet, prix, equipe and "equipe" or possede and "possede" or a.rang and "indisponible", function()
			attendu = { a.id, possede, i.stock[a.id] or 0 }
			action:FireServer("article", a.id)
			task.wait(0.35)
			rafraichir(mien and "inventaire" or "boutique")
		end, dessiner, { a.slot == "combinaison" and "raton" or a.slot == "cerf" and "cerf" or dessin, a.couleur, EN_OBJET[a.slot or ""] and a or nil }, Catalogue.rarete(a), Catalogue.Essai[a.slot or ""] and not possede and function()
			action:FireServer("essayer", a.id)
			fermer() -- pour se voir
		end or a.son and function()
			UI.son(a.son[1], a.son[2] * 0.5, a.son[3])
		end, not possede and a.prix, a.son)
	end
	if #fiches == 0 then
		photo.Visible = false
		icone(vitrine, ONGLET_ICONE[onglet], 120, UDim2.fromOffset(333, 170))
		texte(vitrine, "Ton inventaire est encore vide", UDim2.fromOffset(560, 40), UDim2.fromOffset(53, 256), 30)
		bouton(vitrine, "Voir la boutique", C.JAUNE, UDim2.fromOffset(300, 60), UDim2.fromOffset(183, 318), function()
			ouvrir("boutique")
		end)
		return
	end
	ranger()
end
pages.boutique = { "Boutique", rayon, "h_boutique" }
pages.inventaire = { "Inventaire", function(p)
	rayon(p, true)
end, "h_sacados" }

---------------------------------------------------------------- Quêtes du jour

local carriere = false -- l'onglet ouvert : quêtes du jour, ou carrière
local function pageCarriere(p, moi)
	local rang, suite = CONFIG.Rangs[moi.rang], CONFIG.Rangs[moi.rang + 1]
	local f = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 104), BackgroundTransparency = 1 })
	local numero = cadre(f, { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(88, 88), BackgroundColor3 = P.CARTE })
	arrondir(numero, 44, 3, P.AMBRE)
	texte(numero, tostring(moi.rang), UDim2.fromScale(1, 0.56), UDim2.fromScale(0, 0.22), 44, P.AMBRE)
	gauche(texte(f, rang.nom, UDim2.fromOffset(400, 42), UDim2.fromOffset(126, 14), 38))
	UI.jauge(f, UDim2.fromOffset(126, 64), UDim2.fromOffset(400, 8), suite and (moi.points - rang.points) / (suite.points - rang.points) or 1)
	gauche(petit(f, suite and "Encore " .. suite.points - moi.points .. " de réputation" or "Dernier rang. Respect.", UDim2.fromOffset(290, 24), UDim2.fromOffset(546, 61), 20, P.DOUX))
	if suite then
		gauche(petit(f, "Ensuite : " .. suite.nom, UDim2.fromOffset(290, 24), UDim2.fromOffset(546, 10), 21, P.TEXTE))
		icone(f, "piece", 20, UDim2.fromOffset(556, 48))
		gauche(texte(f, "+" .. suite.pieces .. (suite.points >= 1000 and (moi.rang + 1) % 2 == 1 and " et un titre" or ""), UDim2.fromOffset(250, 24), UDim2.fromOffset(572, 36), 21, P.AMBRE))
	end
	for k, s in CONFIG.Succes do
		local fait, palier = moi.succes[k], 1
		while palier < 3 and fait >= s.paliers[palier] do
			palier += 1
		end
		local but = s.paliers[palier]
		local fini = fait >= but
		local g = cadre(p, { Position = UDim2.fromOffset((k - 1) % 2 * 430, 172 + (k - 1) // 2 * 86), Size = UDim2.fromOffset(410, 82), BackgroundTransparency = 1 })
		UI.regle(g, 0, 0, 410)
		icone(g, s.icone, 42, UDim2.fromOffset(30, 42))
		gauche(texte(g, s.nom, UDim2.fromOffset(230, 26), UDim2.fromOffset(64, 6), 23))
		gauche(petit(g, s.texte:format(but), UDim2.fromOffset(340, 22), UDim2.fromOffset(64, 32), 19, P.DOUX))
		for n = 1, 3 do -- trois cases : les paliers gagnés
			local c = contour(cadre(g, { Position = UDim2.fromOffset(328 + n * 20, 12), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = P.AMBRE, BackgroundTransparency = fait >= s.paliers[n] and 0 or 1 }))
			c.UIStroke.Transparency = 0.3
		end
		UI.jauge(g, UDim2.fromOffset(64, 60), UDim2.fromOffset(220, 8), fait / but, fini and P.VERT)
		texte(g, fini and "Terminé" or math.min(fait, but) .. " / " .. but .. "   +" .. CONFIG.PiecesSucces[palier], UDim2.fromOffset(112, 22), UDim2.fromOffset(296, 55), 19, fini and P.VERT or P.TEXTE, UI.GRAS)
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
		local f = cadre(p, { Position = UDim2.fromOffset(x, 122 + (k - 1) * 98), Size = UDim2.fromOffset(410, 94), BackgroundTransparency = 1 })
		UI.regle(f, 0, 0, 410)
		icone(f, dessin, 46, UDim2.fromOffset(32, 48))
		gauche(texte(f, nom, UDim2.fromOffset(222, 28), UDim2.fromOffset(72, 8), 24))
		local t = gauche(petit(f, detail, UDim2.fromOffset(226, 44), UDim2.fromOffset(72, 36), 19, P.DOUX))
		t.TextYAlignment = Enum.TextYAlignment.Top
		return f
	end
	local tete = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 58), BackgroundTransparency = 1 })
	arrondir(cadre(tete, { Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = P.CARTE }), 24, 2, moi.libres > 0 and P.AMBRE or P.SURVOL)
	texte(tete, tostring(moi.libres), UDim2.fromOffset(40, 28), UDim2.fromOffset(12, 14), 24, moi.libres > 0 and P.AMBRE or P.DOUX)
	gauche(texte(tete, moi.libres > 1 and "points à placer" or moi.libres == 1 and "point à placer" or "Prochain point au prochain rang", UDim2.fromOffset(290, 30), UDim2.fromOffset(72, 15), 25))
	gauche(petit(tete, "Un point et des outils viennent avec les rangs. Rien ne s'achète.", UDim2.fromOffset(260, 44), UDim2.fromOffset(376, 8), 19, P.DOUX))
	local place = 0
	for k, t in CONFIG.Talents do
		local n = moi.talents[t.id] or 0
		place += n
		local bilan = table.concat(t.bilan:format(math.round(math.max(n, 1) * t.pas * t.echelle * 10) / 10):split("."), ",")
		local f = ligne(0, k, t.icone, t.nom, t.texte .. " : " .. bilan .. (n == 0 and " par niveau" or ""))
		for x = 1, CONFIG.NiveauxTalent do
			contour(cadre(f, { Position = UDim2.fromOffset(72 + (x - 1) * 62, 78), Size = UDim2.fromOffset(56, 9), BackgroundColor3 = P.AMBRE, BackgroundTransparency = x <= n and 0 or 1 }))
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
			local quoi = a.effet:split("Voleur : ")[2]
			local f = ligne(424, k, a.dessin, a.nom, quoi:sub(1, 1):upper() .. quoi:sub(2))
			bouton(f, porte and "Porté" or a_moi and "Prendre" or "Rang " .. a.rang, porte and C.MOUSSE or a_moi and C.JAUNE or C.ETEINT, UDim2.fromOffset(100, 46), UDim2.fromOffset(306, 21), demande("article", a.id))
		end
	end
	if place > 0 then
		bouton(tete, "Tout reprendre", C.CUIR, UDim2.fromOffset(170, 42), UDim2.fromOffset(658, 8), demande("talent", ""))
	end
end
pages.quetes = { "Tâches", function(p)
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
	for k, q in i.quetes do -- une liste à cocher
		local fini = q.fait >= q.but
		local f = carte(p, UDim2.fromOffset(840, 120), UDim2.fromOffset(0, 62 + (k - 1) * 132), nil, 14)
		arrondir(cadre(f, { Position = UDim2.fromOffset(20, 24), Size = UDim2.fromOffset(72, 72), BackgroundColor3 = fini and P.VERT:Lerp(P.CARTE, 0.75) or P.SURVOL }), 14, 0)
		icone(f, fini and "h_coche" or q.icone, 40, UDim2.fromOffset(56, 60), nil, fini and P.VERT, P.SURVOL)
		local dit = gauche(texte(f, q.texte, UDim2.fromOffset(520, 30), UDim2.fromOffset(114, 26), 22, fini and P.DOUX or P.TEXTE))
		dit.TextWrapped = false
		UI.jauge(f, UDim2.fromOffset(114, 72), UDim2.fromOffset(400, 8), q.fait / q.but, fini and P.VERT)
		gauche(texte(f, q.fait .. " / " .. q.but, UDim2.fromOffset(110, 22), UDim2.fromOffset(534, 65), 17, P.DOUX, UI.CORPS))
		if fini then
			UI.badge(f, "Payée", 18, UDim2.fromOffset(758, 60), P.VERT, 110)
		else
			UI.icone(f, "piece", 28, UDim2.fromOffset(714, 60))
			gauche(texte(f, "+" .. q.pieces, UDim2.fromOffset(96, 36), UDim2.fromOffset(736, 42), 28))
		end
	end
	local reste = 86400 - os.time() % 86400
	petit(p, (i.charge and "" or "Ta sauvegarde se charge. ") .. "Payées toutes seules, dès qu'elles sont finies. Trois nouvelles dans " .. reste // 3600 .. " h " .. reste // 60 % 60 .. ".", UDim2.fromOffset(830, 26), UDim2.fromOffset(4, 474), 20, P.DOUX)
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
	gauche(texte(p, nom, UDim2.fromOffset(300, 34), UDim2.fromOffset(4, y + 5), 27))
	UI.regle(p, 0, y + 46, 838, 0.82)
	UI.choix(p, options, valeur, UDim2.fromOffset(#options * 130, 38), UDim2.fromOffset(310, y + 3), surChoix)
end
local VOLUMES = { { 0, "Muet" }, { 0.35, "Bas" }, { 0.7, "Moyen" }, { 1, "Fort" } }
local volet = "options"
pages.reglages = { "Paramètres", function(p)
	UI.choix(p, { { "options", "Réglages" }, { "touches", "Touches" } }, volet, UDim2.fromOffset(400, 44), UDim2.fromOffset(4, 0), function(v)
		volet = v
		rafraichir("reglages")
	end)
	petit(p, "Version " .. CONFIG.Version, UDim2.fromOffset(300, 20), UDim2.fromOffset(532, 12), 18, P.DOUX).TextXAlignment = Enum.TextXAlignment.Right
	if volet == "options" then
		local OUI = { { true, "Oui" }, { false, "Non" } }
		for k, d in {
			{ "Musique", VOLUMES, "musique" }, { "Bruitages", VOLUMES, "effets" },
			{ "Courir", { { false, "Maintenir" }, { true, "Basculer" } }, "bascule" },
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
			"Voleur", "Maj : courir    Espace x2 : plonger", "Clic : lancer    E : agir", 
			"Chasseur", "Clic : frapper    E : ouvrir, fouiller", "1 Flair   2 Charge   3 Piège", "4 Cadenas   5 Embuscade", "M : menu et pause    V : parler",
		}
		for k, t in TOUCHES do
			local colonne, ligne = (k - 1) // 5, (k - 1) % 5
			gauche(petit(p, t, UDim2.fromOffset(410, ligne == 0 and 32 or 28), UDim2.fromOffset(4 + colonne * 424, 70 + ligne * 54), ligne == 0 and 30 or 22, ligne == 0 and P.AMBRE or P.TEXTE))
		end
		petit(p, "Manette : stick gauche enfoncé pour courir, R2 pour lancer ou frapper, X pour agir.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 370), 20, P.DOUX)
	end
	for k, d in { { "Comment jouer", "tuto" }, { "Chat vocal", "vocal" }, { "Crédits", "credits" }, { "Admin", "admin" }, { "Codes", "codes" } } do
		if (d[2] ~= "codes" or joueur:GetAttribute("Codes") and not joueur:GetAttribute("EnPartie")) and (d[2] ~= "admin" or joueur:GetAttribute("Admin")) then
			bouton(p, d[1], C.CUIR, UDim2.fromOffset(160, 46), UDim2.fromOffset(2 + (k - 1) * 169, 456), function()
				ouvrir(d[2])
			end)
		end
	end
end, "h_rouage" }

---------------------------------------------------------------- Comment jouer : à la première visite, une seule page (page 0) ; les six autres sont dans Paramètres

local leconA = 1
pages.tuto = { "Comment jouer", function(p)
	if not reglages.tuto then
		regler("tuto", true)
		leconA = 0
	end
	local lecon, prefere = CONFIG.Tuto[leconA] or CONFIG.Accueil, UserInputService.PreferredInput
	local appareil = prefere == Enum.PreferredInput.Touch and 3 or prefere == Enum.PreferredInput.Gamepad and 2 or 1
	local scene = carte(p, UDim2.fromOffset(300, 412), UDim2.fromOffset(2, 4), nil, 16)
	if leconA > 0 then
		texte(scene, leconA .. " / " .. #CONFIG.Tuto, UDim2.fromOffset(200, 22), UDim2.new(0, 50, 1, -34), 16, P.DOUX, UI.CORPS)
	end
	if lecon[2] == "vehicule" then
		icone(scene, "h_camion", 170, UDim2.fromScale(0.5, 0.48), nil, P.AMBRE)
	else
		UI.portrait(scene, lecon[2], UDim2.new(1, 0, 1, -40), UDim2.fromOffset(0, 6))
	end
	gauche(texte(p, lecon[1], UDim2.fromOffset(516, 50), UDim2.fromOffset(322, 4), 42))
	for k = 1, 3 do
		local d = lecon[k + 2]
		local ligne = cadre(p, { Size = UDim2.fromOffset(516, 112), Position = UDim2.fromOffset(322, 64 + (k - 1) * 118), BackgroundTransparency = 1 })
		UI.regle(ligne, 0, 0, 516)
		icone(ligne, d[1], 60, UDim2.fromOffset(52, 54))
		gauche(petit(ligne, d[2]:gsub("{(%w+)}", function(nom)
			return CONFIG.Touches[nom][appareil]
		end), UDim2.fromOffset(410, 92), UDim2.fromOffset(104, 11), 27, P.TEXTE))
	end
	local fin = leconA == #CONFIG.Tuto
	local function aller(vers)
		leconA = vers
		ouvrir("tuto")
	end
	if leconA == 0 then
		bouton(p, "Compris", C.JAUNE, UDim2.fromOffset(300, 62), UDim2.fromOffset(536, 424), function()
			leconA = 1
			fermer() -- la partie part toute seule
		end)
		bouton(p, "Les règles", C.CUIR, UDim2.fromOffset(180, 58), UDim2.fromOffset(340, 424), function()
			aller(1)
		end)
		return
	end
	bouton(p, fin and "Compris" or "Suivant", C.JAUNE, UDim2.fromOffset(200, 58), UDim2.fromOffset(636, 428), function()
		if not fin then
			aller(leconA + 1)
		else
			leconA = 1
			fermer()
		end
	end)
	bouton(p, leconA > 1 and "Retour" or "Passer", C.CUIR, UDim2.fromOffset(150, 58), UDim2.fromOffset(472, 428), function()
		if leconA > 1 then
			aller(leconA - 1)
		else
			fermer()
		end
	end)
end, "h_perso" }

---------------------------------------------------------------- Administration : visible des administrateurs (Config.Admins), et vérifiée par le serveur à chaque ordre

local cibleAdmin, sur = joueur, false -- `sur` : on a déjà cliqué une fois sur Expulser
local ETATS = { actif = { "libre", C.MOUSSE }, aterre = { "à terre", C.ROUILLE }, choix = { "pris", C.JAUNE }, attrape = { "éliminé", C.ETEINT } }
pages.admin = { "Admin", function(p)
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
		gauche(texte(p, titre, UDim2.fromOffset(large, 24), UDim2.fromOffset(x, y), 22, P.AMBRE))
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
				UI.reteindre(b, P.SURVOL, 0)
				for _, t in b:GetDescendants() do
					if t:IsA("TextLabel") then
						t.TextTransparency = 0.45
					end
				end
			end
		end
	end
	-- La partie d'un coup d'œil, tenue à jour tant que la page est ouverte.
	local fiche = contour(cadre(p, { Size = UDim2.fromOffset(832, 60), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1 }))
	cadre(fiche, { Position = UDim2.fromOffset(18, 23), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = enManche and P.VERT or P.DOUX })
	local lieu = CONFIG.Lieux[tableau:GetAttribute("Lieu") or ""]
	gauche(texte(fiche, enManche and (lieu and lieu.nom or "Partie") .. ", " .. (CONFIG.Difficultes[tableau:GetAttribute("Diff") or "normal"] or CONFIG.Difficultes.normal).nom or "Pas de partie en cours", UDim2.fromOffset(400, 28), UDim2.fromOffset(46, 6), 25))
	gauche(texte(fiche, #Players:GetPlayers() .. " en ligne, version " .. CONFIG.Version, UDim2.fromOffset(400, 20), UDim2.fromOffset(46, 34), 17, P.DOUX, UI.CORPS))
	local compte = texte(fiche, "", UDim2.fromOffset(330, 34), UDim2.fromOffset(486, 13), 27)
	compte.TextXAlignment = Enum.TextXAlignment.Right
	task.spawn(function()
		while compte.Parent and compte:IsDescendantOf(fenetre) do
			local r = tableau:GetAttribute("Reste") or 0
			compte.Text = tableau:GetAttribute("EnManche") and ("$%d, %d objets    %d:%02d"):format(tableau:GetAttribute("Argent") or 0, tableau:GetAttribute("Livres") or 0, r // 60, r % 60) or (tableau:GetAttribute("File") or 0) .. " en file"
			task.wait(0.5)
		end
	end)
	-- À gauche : qui est là, et ce qu'on peut faire pour lui.
	gauche(texte(p, "Joueurs", UDim2.fromOffset(300, 24), UDim2.fromOffset(4, 72), 22, P.AMBRE))
	local liste = defilant(p, UDim2.fromOffset(404, 178), UDim2.fromOffset(0, 100), UDim2.new(1, -20, 0, 42))
	for _, j in Players:GetPlayers() do
		local b = bouton(liste, "", j == cibleAdmin and C.JAUNE or C.CUIR, UDim2.fromOffset(380, 42), nil, function()
			cibleAdmin, sur = j, false
			rafraichir("admin")
		end)
		local encre = j == cibleAdmin and P.NOIR or P.TEXTE
		local e = j:GetAttribute("EnPartie") and (j:GetAttribute("Role") == "proprio" and { "chasseur", C.ROUILLE } or ETATS[j:GetAttribute("Statut") or ""]) or { j:GetAttribute("EnFile") and "en file" or "hall", C.CREME }
		gauche(texte(b, j.DisplayName .. (j == joueur and " (toi)" or ""), UDim2.fromOffset(240, 26), UDim2.fromOffset(14, 8), 23, encre, UI.GRAS)).UIStroke.Enabled = false
		local s = texte(b, e[1], UDim2.fromOffset(104, 20), UDim2.fromOffset(262, 11), 19, j == cibleAdmin and P.NOIR or e[2], UI.CORPS)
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
		{ "courant", "Courant", enManche }, { "ratons", "Voleurs gagnent", enManche }, { "cerf", "Chasseur gagne", enManche },
	})
	gauche(texte(p, "Prochain lieu : ton choix l'emporte", UDim2.fromOffset(412, 24), UDim2.fromOffset(424, 202), 22, P.AMBRE))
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
pages.vocal = { "Chat vocal", function(p)
	local g = generation
	local etat = texte(p, "Vérification…", UDim2.fromOffset(830, 36), UDim2.fromOffset(4, 0), 30, P.AMBRE)
	gauche(etat)
	choix(p, 56, "Mon micro", { { "ouvert", "Ouvert" }, { "touche", "Touche V" }, { "muet", "Coupé" } }, reglages.vocal, function(v)
		regler("vocal", v)
		majMicro()
		rafraichir("vocal")
	end)
	gauche(petit(p, "La voix est de proximité : plus on est loin, moins on s'entend. Le chasseur t'entend aussi… Sur manette, garde R3 enfoncé pour parler ; sur téléphone, touche le micro en bas à droite.", UDim2.fromOffset(830, 50), UDim2.fromOffset(4, 114), 20, P.DOUX))
	gauche(texte(p, "Qui a le micro", UDim2.fromOffset(400, 28), UDim2.fromOffset(4, 176), 27))
	local liste = defilant(p, UDim2.new(1, 0, 0, 220), UDim2.fromOffset(0, 210), UDim2.fromOffset(260, 44))
	for _, j in Players:GetPlayers() do
		local f = contour(cadre(liste, { BackgroundTransparency = 1 }))
		local i = icone(f, "micro", 28, UDim2.fromOffset(22, 22))
		gauche(petit(f, j.DisplayName, UDim2.fromOffset(200, 30), UDim2.fromOffset(46, 7), 21, P.TEXTE))
		task.spawn(function()
			while g == generation and j.Parent do
				local m = j:FindFirstChildOfClass("AudioDeviceInput")
				i.Visible = m ~= nil
				f.UIStroke.Color = m and m.Active and not m.Muted and P.VERT or P.TEXTE
				task.wait(0.2)
			end
		end)
	end
	gauche(petit(p, "Pour bloquer ou signaler quelqu'un, passe par le menu de Roblox (Échap).", UDim2.fromOffset(830, 24), UDim2.fromOffset(4, 446), 19, P.DOUX))
	local ok, permis = pcall(VoiceChatService.IsVoiceEnabledForUserIdAsync, VoiceChatService, joueur.UserId)
	if g ~= generation then
		return
	elseif ok and permis and monMicro() then
		etat.Text, etat.TextColor3 = "Micro prêt", P.VERT
	elseif ok and permis then
		etat.Text = "Voix permise pour toi, mais pas active sur ce serveur"
	else
		etat.Text = "Voix indisponible : active-la dans les réglages de ton compte Roblox"
	end
end, "micro" }

---------------------------------------------------------------- Cadeaux, classement, crédits

pages.cadeaux = { "Cadeau du jour", function(p)
	petit(p, "Reviens chaque jour : le cadeau grossit pendant sept jours. Un jour manqué, et on repart au premier.", UDim2.fromOffset(830, 44), UDim2.fromOffset(4, 0), 21, P.DOUX)
	local i = demander()
	if not i then
		return
	end
	local cadeau = CONFIG.CadeauQuotidien
	for k = 1, cadeau.joursMax do
		local pris, ici = k <= i.serie, k == i.serie
		local f = contour(cadre(p, { Position = UDim2.fromOffset((k - 1) * 120 + 2, 70), Size = UDim2.fromOffset(110, 176), BackgroundTransparency = 1 }))
		UI.choisir(f, not ici)
		texte(f, "Jour " .. k, UDim2.new(1, -8, 0, 28), UDim2.fromOffset(4, 8), 25)
		icone(f, "cadeau", 58, UDim2.fromOffset(55, 82))
		texte(f, "$" .. cadeau.base + cadeau.parJour * (k - 1), UDim2.new(1, -8, 0, 34), UDim2.fromOffset(4, 130), 30)
		if pris then
			UI.badge(f, "Pris", 14, UDim2.fromOffset(55, 118), P.VERT, 70)
		end
	end
	petit(p, i.charge and "Cadeau d'aujourd'hui déjà dans ta poche." or "Ta sauvegarde se charge : le cadeau arrive avec elle.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 268), 23, P.TEXTE)
end, "cadeau" }
pages.codes = { "Codes", function(p)
	icone(p, "ticket", 130, UDim2.fromOffset(420, 90))
	petit(p, "Un code ne sert qu'une fois par joueur. On les annonce sur la page du jeu.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 176), 21, P.DOUX)
	local saisie = cadre(p, { Classe = "TextBox", Position = UDim2.fromOffset(180, 226), Size = UDim2.fromOffset(300, 62), BackgroundColor3 = P.FOND, Text = "", PlaceholderText = "Ton code", PlaceholderColor3 = P.DOUX, TextColor3 = P.TEXTE, FontFace = UI.HUD, TextSize = 28, ClearTextOnFocus = false })
	contour(saisie)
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
pages.classement = { "Top voleurs", function(p)
	local i = demander()
	if not i then
		return
	end
	local liste = defilant(p, UDim2.fromScale(1, 1), nil, UDim2.new(1, -20, 0, 42))
	for k, e in i.classement do
		local f = cadre(liste, { LayoutOrder = k, BackgroundTransparency = 1 })
		if k == 1 then
			arrondir(cadre(f, { Size = UDim2.new(1, 0, 1, 2), Position = UDim2.fromOffset(0, -1), BackgroundColor3 = P.CARTE }), 8, 0)
		end
		texte(f, tostring(k), UDim2.fromOffset(50, 34), UDim2.fromOffset(4, 4), 30, P.AMBRE)
		gauche(petit(f, e.nom, UDim2.fromOffset(480, 30), UDim2.fromOffset(70, 6), 24, P.TEXTE))
		local s = texte(f, "$" .. e.total, UDim2.fromOffset(180, 34), UDim2.new(1, -196, 0, 4), 28)
		s.TextXAlignment = Enum.TextXAlignment.Right
		cadre(f, { Position = UDim2.new(0, 0, 1, 5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = P.TEXTE, BackgroundTransparency = 0.7 })
	end
end, "podium" }
pages.credits = { "Crédits", function(p)
	for k, d in {
		{ "DON'T WAKE THE DEER", 46, P.AMBRE }, { "Idée et direction : Ryaan4980", 26, P.TEXTE }, { "Code, décors et interface : fabriqués avec Claude", 26, P.TEXTE },
		{ "Sons, musiques et animations : bibliothèque Roblox", 26, P.TEXTE }, { "Voix des chasseurs et des voleurs : synthèse vocale", 26, P.TEXTE }, { "La Créature : d'après « SCP-096 » de Dr Dan, SCP Foundation, licence CC BY-SA 3.0", 20, P.TEXTE }, { "Aucun cerf n'a été réveillé pendant le développement.", 20, P.AMBRE }, { "Le cerf, lui, n'a pas voulu répondre à nos questions.", 20, P.AMBRE },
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
-- L'écran du hall. En haut, où l'on va et quand ; en bas, les quatre pages ; à gauche, la chance d'être le chasseur ; à droite, les pièces, les emotes et les amis.
-- Chaque touche est écrite dans son coin, au clavier seulement.
local capuchons, groupes = {}, {}
local function groupe(ancre, position, taille, doigt, ailleurs) -- doigt, ailleurs : son échelle et sa place au téléphone
	local g, e = cadre(pied, { AnchorPoint = ancre, Position = position, Size = taille, BackgroundTransparency = 1 }), Instance.new("UIScale")
	e.Parent = g
	table.insert(groupes, { e, doigt, g, position, ailleurs or position })
	return g
end
local function capuchon(b, lettre)
	local c = cadre(b, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 7), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.45, ZIndex = 3 })
	arrondir(c, 6, 0)
	texte(c, lettre, UDim2.fromScale(1, 0.7), UDim2.fromScale(0, 0.15), 13, C.BLANC, UI.GRAS).ZIndex = 4
	table.insert(capuchons, c)
end
local function pastille(parent, mot, dessin, lettre, taille, position, surClic, couleur) -- le dessin au-dessus du mot, ou à côté si le bouton est bas
	local haute = taille.Y.Offset > 60
	couleur = couleur or UI.V.BLEU
	local b, tranche = UI.relief(cadre(parent, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = taille, Position = position or UDim2.new() }), couleur, haute and 16 or 11)
	if dessin then
		icone(b, dessin, haute and 32 or 22, haute and UDim2.new(0.5, 0, 0, 27) or UDim2.new(0, mot == "" and taille.X.Offset / 2 or 26, 0.5, -tranche / 2), nil, C.BLANC, couleur)
	end
	local x = haute and 6 or dessin and 46 or 8
	local t = texte(b, mot, UDim2.new(1, -x - (haute and 6 or lettre and 32 or 8), 0, 20), haute and UDim2.new(0, 6, 1, -30) or UDim2.new(0, x, 0.5, -10 - tranche / 2), haute and 17 or 16)
	UI.graver(t)
	if dessin and not haute then
		gauche(t)
	end
	b.Activated:Connect(surClic)
	if lettre then
		capuchon(b, lettre)
	end
	return b, t
end
-- À gauche : le nom du jeu, puis tout ce qu'on peut faire, en une colonne. Une seule ligne en ambre : partir.
local bas = groupe(Vector2.zero, UDim2.fromOffset(28, 24), UDim2.fromOffset(276, 560), 1.32, UDim2.fromOffset(20, 10))
local enseigne = cadre(bas, { Size = UDim2.fromOffset(276, 112), BackgroundTransparency = 1 })
for k, l in { "DON'T WAKE", "THE DEER" } do
	local t = gauche(texte(enseigne, l, UDim2.fromOffset(276, 40), UDim2.fromOffset(0, (k - 1) * 39), 40, P.TEXTE, Font.new("rbxasset://fonts/families/SpecialElite.json")))
	t.AutoLocalize = false
end
gauche(texte(enseigne, "Version " .. CONFIG.Version:match("^[%d%.]+") .. ", en test", UDim2.fromOffset(276, 15), UDim2.fromOffset(1, 84), 13, P.DOUX, UI.CORPS))
local colonne = cadre(bas, { Position = UDim2.fromOffset(0, 122), Size = UDim2.fromOffset(276, 440), BackgroundTransparency = 1 })
local function jeSuisPret()
	if not joueur:GetAttribute("EnFile") then
		action:FireServer("file", true)
	elseif tableau:GetAttribute("Depart") then
		action:FireServer("pret", joueur:GetAttribute("Pret") ~= true)
	end
end
local neuf, prets_, y = nil, {}, 0
for _, d in {
	{ "Je suis prêt", "R", jeSuisPret, UI.V.VERT }, { "Rôle et salon privé", "P", "raton" }, { "Survivants", nil, "skins" }, { "Chasseurs", nil, "chasseur" },
	{ "Boutique", "G", "boutique" }, { "Inventaire", "I", "inventaire" }, { "Tâches", "T", "quetes" }, { "Paramètres", nil, "reglages" },
} do
	local fort = d[4] ~= nil
	local b, t = pastille(colonne, d[1], nil, d[2], UDim2.fromOffset(276, fort and 52 or 40), UDim2.fromOffset(0, y), type(d[3]) == "function" and d[3] or function()
		if d[3] == "skins" or d[3] == "chasseur" then -- deux raccourcis vers leur rayon
			onglet, rang = d[3], 1
			ouvrir("boutique")
			return
		elseif d[3] == "boutique" then
			neuf.Visible = false
		end
		basculerPage(d[3])
	end, d[4])
	gauche(t).Position += UDim2.fromOffset(8, 0)
	y += fort and 62 or 46
	if fort then
		table.insert(prets_, { b, t })
	elseif d[3] == "boutique" then -- jusqu'à la première visite
		neuf = cadre(b, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 4, 0.5, 0), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = P.AMBRE, ZIndex = 3 })
		arrondir(neuf, 3, 0)
	end
end

-- En bas à droite : où l'on va, quand, et qui est prêt.
local vote = groupe(Vector2.new(1, 1), UDim2.new(1, -28, 1, -24), UDim2.fromOffset(440, 238), 1.24, UDim2.new(1, -16, 1, -8))
local depart_ = carte(vote, UDim2.fromScale(1, 1), UDim2.new())
depart_.BackgroundTransparency = 0.12
gauche(texte(depart_, "Prochain lieu", UDim2.fromOffset(200, 15), UDim2.fromOffset(18, 15), 13, P.DOUX, UI.CORPS))
local lieuMot = gauche(texte(depart_, "", UDim2.fromOffset(280, 28), UDim2.fromOffset(18, 31), 25))
local voteTemps = texte(depart_, "", UDim2.fromOffset(110, 40), UDim2.fromOffset(312, 20), 36)
voteTemps.TextXAlignment = Enum.TextXAlignment.Right
local pouls = Instance.new("UIScale")
pouls.Parent = voteTemps
local pret, pretMot = pastille(depart_, "Je suis prêt", nil, "R", UDim2.fromOffset(404, 44), UDim2.fromOffset(18, 178), jeSuisPret, UI.V.VERT)
table.insert(prets_, { pret, pretMot })
local voteMot = texte(depart_, "", UDim2.fromOffset(404, 20), UDim2.fromOffset(18, 190), 16, P.DOUX, UI.CORPS)

-- Trois lieux sur une ligne, une voix chacun. Pendant une partie, ce qu'il en reste et de quoi la regarder.
local lieux = {}
for k, d in ordonner(CONFIG.Lieux) do -- une vraie vue de chaque lieu (outils/photos_lieux.py), son nom dessous, ses voix dans le coin
	local place = UDim2.fromOffset(18 + (k - 1) * 137, 72)
	local b = cadre(vote, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(130, 92), Position = place, BackgroundColor3 = CIEL[d[1]][2] })
	arrondir(b, 14, 1, P.TEXTE)
	local vue = cadre(b, { Classe = "ImageLabel", Name = "Img_lieu_" .. d[1], Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CONFIG.Photos[d[1]] > 0 and "rbxassetid://" .. CONFIG.Photos[d[1]] or "", ScaleType = Enum.ScaleType.Crop })
	arrondir(vue, 14, 0)
	local pied_ = cadre(b, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = Color3.fromRGB(6, 7, 14) })
	arrondir(pied_, 14, 0)
	local fondu = UI.degrade(pied_, C.BLANC, C.BLANC)
	fondu.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0.15) })
	local nom = UI.graver(texte(b, d[2], UDim2.new(1, -12, 0, 17), UDim2.new(0, 6, 1, -23), 15), 1)
	local cachet = cadre(b, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -7, 0, 7), Size = UDim2.fromOffset(52, 19), BackgroundColor3 = UI.V.VERT, Visible = false, ZIndex = 3 })
	arrondir(cachet, 5, 0)
	local mot = UI.graver(texte(cachet, "", UDim2.new(1, -6, 0, 13), UDim2.fromOffset(3, 3), 12))
	mot.ZIndex = 4
	b.Activated:Connect(function()
		UI.son(88442833509532, 0.5)
		action:FireServer("vote", { "Lieu", joueur:GetAttribute("Lieu") ~= d[1] and d[1] }) -- un second clic retire sa voix
	end)
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			animer(b, 0.15, { Position = place - UDim2.fromOffset(0, oui and 2 or 0) }, Enum.EasingStyle.Quint)
		end)
	end
	lieux[d[1]] = { b, nom, mot, cachet }
end
local reprise = cadre(vote, { Size = UDim2.fromOffset(404, 150), Position = UDim2.fromOffset(18, 72), BackgroundTransparency = 1 })
reprise.Visible = false
local repriseTemps = gauche(texte(reprise, "", UDim2.fromOffset(150, 44), UDim2.fromOffset(0, 4), 40))
local repriseMot = gauche(texte(reprise, "", UDim2.fromOffset(300, 20), UDim2.fromOffset(0, 56), 16, P.DOUX, UI.CORPS))
pastille(reprise, "Regarder la partie", "oeil", "L", UDim2.fromOffset(404, 44), UDim2.fromOffset(0, 106), function()
	joueur:SetAttribute("Regarde", true) -- la caméra est dans le script Client
end)

-- Dessous, dans le même bloc : la vraie chance d'être tiré au sort comme chasseur, calculée par le serveur.
UI.regle(identite, 18, 77, 356)
icone(identite, "cerf", 24, UDim2.fromOffset(34, 103))
local chanceDit = gauche(texte(identite, "Chasseur", UDim2.fromOffset(150, 18), UDim2.fromOffset(56, 84), 14, P.DOUX, UI.CORPS))
local chanceMot = texte(identite, "", UDim2.fromOffset(60, 24), UDim2.fromOffset(148, 84), 20, P.AMBRE)
chanceMot.TextXAlignment = Enum.TextXAlignment.Right
local chanceJauge, chanceFond = UI.jauge(identite, UDim2.fromOffset(56, 112), UDim2.fromOffset(152, 4), 0)
local sur = 0 -- jusqu'à quand un second clic achète
local ticket
for _, a in Catalogue.Articles do
	ticket = a.id == "ticket" and a or ticket
end
local prochainBouton, prochainMot
prochainBouton, prochainMot = bouton(identite, "Être le prochain", UI.V.VIOLET, UDim2.fromOffset(150, 36), UDim2.fromOffset(220, 85), function()
	if joueur:GetAttribute("EnFile") and #Players:GetPlayers() == 1 then -- seul : pas de tirage, il choisit son camp
		action:FireServer("preference", joueur:GetAttribute("Preference") == "cerf" and "raton" or "cerf")
	elseif os.clock() > sur then -- deux clics : le premier dit le prix
		sur = os.clock() + 3
		prochainMot.Text = ticket.prix .. " pièces ?"
		task.delay(3.1, function()
			if os.clock() > sur and UI.lu(prochainMot) == ticket.prix .. " pièces ?" then
				prochainMot.Text = "Être le prochain"
			end
		end)
	else
		sur = 0
		prochainMot.Text = "Être le prochain"
		action:FireServer("article", "ticket")
	end
end)

-- En haut à droite, une barre discrète : inviter, emotes, micro, pause, réglages. Rien que des icônes ; le mot vient quand on passe dessus.
local barre = cadre(groupe(Vector2.new(1, 0), UDim2.new(1, -28, 0, 172), UDim2.fromOffset(250, 50), 1.5, UDim2.new(1, -16, 0, 196)), { Size = UDim2.fromOffset(250, 50), BackgroundTransparency = 1 })
local barreMot = texte(barre, "", UDim2.fromOffset(250, 18), UDim2.fromOffset(0, 56), 14, P.TEXTE, UI.CORPS)
barreMot.TextXAlignment = Enum.TextXAlignment.Right
local function outil(k, mot, dessin, surClic, couleur) -- un bouton de la barre
	local b = UI.relief(cadre(barre, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(44, 42), Position = UDim2.fromOffset(4 + (k - 1) * 49.5, 4) }), couleur, 11)
	if dessin then
		icone(b, dessin, 25, UDim2.new(0.5, 0, 0.5, -2), nil, C.BLANC, couleur)
	end
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			barreMot.Text = oui and (type(mot) == "function" and mot() or mot) or ""
		end)
	end
	b.Activated:Connect(surClic)
	return b
end
outil(1, "Inviter un ami : +" .. math.round(CONFIG.BonusAmi * 100) .. " % de pièces", "raton", function()
	if not UI.inviter() then
		UI.son(9118027586, 0.3)
	end
end, UI.V.VERT)
outil(2, "Emotes", "danse", function()
	UI.roue(true)
end, UI.V.ORANGE)
local voixBouton = outil(3, "Chat vocal", "h_micro", function() -- point vert : on t'entend ; gris : coupé ou absent
	basculerPage("vocal")
end, UI.V.BLEU)
local voixPoint = cadre(voixBouton, { Position = UDim2.new(1, -12, 0, 6), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = P.DOUX })
arrondir(voixPoint, 4, 0)
local afk = outil(4, function()
	return joueur:GetAttribute("EnFile") and "Passer mon tour" or "Reprendre"
end, nil, function()
	action:FireServer("file", joueur:GetAttribute("EnFile") ~= true)
end, UI.V.VIOLET)
local afkTraits = {}
for k, x in { -5, 5 } do
	afkTraits[k] = cadre(afk, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, -2), Size = UDim2.fromOffset(5, 18), BackgroundColor3 = P.TEXTE })
	arrondir(afkTraits[k], 2, 0)
end
outil(5, "Paramètres", "h_rouage", function()
	basculerPage("reglages")
end, UI.V.GRIS)

-- Le passe VIP, en bas à gauche : son seul avantage, écrit en clair. Seulement s'il est en vente, et tant qu'on ne l'a pas.
-- Le journal, en bas à gauche : qui arrive, qui part, qui est prêt. Quatre lignes, et elles s'effacent.
local journal = cadre(pied, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 28, 1, -24), Size = UDim2.fromOffset(330, 84), BackgroundTransparency = 1 })
local lignes = {}
local function noter(mot_)
	for _, t in lignes do
		t.Position -= UDim2.fromOffset(0, 21)
	end
	local t = gauche(texte(journal, mot_, UDim2.fromOffset(330, 16), UDim2.fromOffset(0, 66), 14, P.DOUX, UI.CORPS))
	table.insert(lignes, t)
	if #lignes > 4 then
		table.remove(lignes, 1):Destroy()
	end
	task.delay(25, function()
		if t.Parent then
			animer(t, 1.5, { TextTransparency = 1 })
		end
	end)
end
local vip = carte(pied, UDim2.fromOffset(300, 78), UDim2.new(0.5, 0, 1, -24), Vector2.new(0.5, 1))
icone(vip, "couronne", 34, UDim2.fromOffset(36, 39), nil, P.AMBRE)
gauche(texte(vip, CONFIG.Passes.vip.nom, UDim2.fromOffset(120, 24), UDim2.fromOffset(66, 14), 19))
gauche(texte(vip, CONFIG.Passes.vip.effet, UDim2.fromOffset(150, 30), UDim2.fromOffset(66, 38), 14, P.DOUX, UI.CORPS)).TextWrapped = true
bouton(vip, "Voir", UI.V.JAUNE, UDim2.fromOffset(68, 40), UDim2.fromOffset(218, 19), function()
	basculerPage("robux")
end)

local battu -- la dernière seconde qui a fait battre le compte à rebours
local function majHall()
	local enCours, depart, joue = tableau:GetAttribute("EnManche") == true, tableau:GetAttribute("Depart"), joueur:GetAttribute("EnFile") == true
	local voix, mien, seul = {}, joueur:GetAttribute("Lieu"), #Players:GetPlayers() == 1
	for _, j in Players:GetPlayers() do
		local v = j:GetAttribute("EnFile") and j:GetAttribute("Lieu")
		if v then
			voix[v] = (voix[v] or 0) + 1
		end
	end
	for id, q in lieux do
		local n = voix[id] or 0
		q[1].Visible = not enCours
		q[1].UIStroke.Color, q[1].UIStroke.Thickness = mien == id and P.AMBRE or P.TEXTE, mien == id and 2 or 1
		q[1].UIStroke.Transparency = mien == id and 0 or 0.8
		q[3].Text = n > 0 and not seul and n .. " voix" or mien == id and "Choisi" or ""
		q[4].Visible = q[3].Text ~= ""
	end
	local reste, libres = tableau:GetAttribute("Reste") or 0, tableau:GetAttribute("Libres") or 0
	local tete, plus = nil, 0
	for id, n in voix do
		if n > plus then
			tete, plus = id, n
		end
	end
	lieuMot.Text = enCours and "Partie en cours" or tete and CONFIG.Lieux[tete].nom or "Au hasard"
	reprise.Visible, repriseTemps.Text, repriseMot.Text = enCours, string.format("%d:%02d", reste // 60, reste % 60), "En cours, " .. libres .. " debout"
	voteTemps.Text = not enCours and joue and depart and string.format("0:%02d", depart) or ""
	voteTemps.TextColor3 = depart and (depart <= 3 and P.ROUGE or depart <= 5 and P.AMBRE) or P.TEXTE
	if not enCours and joue and depart and depart <= 5 and depart ~= battu then -- les cinq dernières secondes battent
		pouls.Scale = depart <= 3 and 1.35 or 1.2
		animer(pouls, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
	end
	battu = depart
	voteMot.Text = not joue and "En pause : tu ne pars pas" or not enCours and not depart and "On attend du monde" or ""
	local prets, tous = 0, 0
	for _, j in Players:GetPlayers() do
		tous += j:GetAttribute("EnFile") and 1 or 0
		prets += j:GetAttribute("EnFile") and j:GetAttribute("Pret") and 1 or 0
	end
	pret.Visible = not enCours and joue and depart ~= nil
	for _, q in prets_ do -- le même bouton, dans la colonne et dans le panneau
		q[2].Text = not joue and "Reprendre" or (joueur:GetAttribute("Pret") and "Prêt" or "Je suis prêt") .. (tous > 1 and "  " .. prets .. "/" .. tous or "")
		UI.reteindre(q[1], joueur:GetAttribute("Pret") and joue and UI.V.GRIS or UI.V.VERT)
	end
	resteFenetre.Text = not enCours and joue and depart and "Départ dans " .. string.format("0:%02d", depart) or ""
	for _, x in afkTraits do
		x.BackgroundColor3 = joue and P.TEXTE or P.AMBRE
	end
	local chasse = joueur:GetAttribute("Preference") == "cerf"
	local part = seul and (chasse and 100 or 0) or joue and joueur:GetAttribute("Chance") or 0
	chanceDit.Text = seul and (chasse and "Tu es le chasseur" or "Tu es un voleur") or "Chasseur"
	chanceDit.Position = UDim2.fromOffset(56, seul and 95 or 84)
	chanceMot.Text = seul and "" or part .. " %"
	chanceFond.Visible = not seul
	animer(chanceJauge, 0.4, { Size = UDim2.fromScale(part / 100, 1) })
	if os.clock() > sur then
		prochainMot.Text = seul and (chasse and "Jouer un voleur" or "Jouer le chasseur") or "Être le prochain"
	end
end
for _, a in { "EnManche", "Depart", "Reste", "Libres", "Statut" } do
	tableau:GetAttributeChangedSignal(a):Connect(majHall)
end
for _, a in { "EnFile", "Chance", "Preference" } do
	joueur:GetAttributeChangedSignal(a):Connect(majHall)
end
local function suivreHall(j)
	for _, a in { "Lieu", "EnFile", "Pret" } do
		j:GetAttributeChangedSignal(a):Connect(majHall)
	end
	j:GetAttributeChangedSignal("Pret"):Connect(function()
		if j:GetAttribute("Pret") and j ~= joueur then
			noter(j.DisplayName .. " est prêt")
		end
	end)
end
for _, j in Players:GetPlayers() do
	suivreHall(j)
end
Players.PlayerAdded:Connect(function(j)
	suivreHall(j)
	noter(j.DisplayName .. " arrive")
	majHall()
end)
Players.PlayerRemoving:Connect(function(j)
	noter(j.DisplayName .. " s'en va")
	task.defer(majHall)
end)
majHall()

---------------------------------------------------------------- Les titres : au-dessus des têtes, au hall seulement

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
				local f, mot = UI.bande(g, "", 20, UDim2.fromScale(0.5, 0.5), Vector2.new(0.5, 0.5))
				p = { g, mot, f }
				plaques[j] = p
			end
			if p then
				p[1].Enabled, p[1].Adornee = tete ~= nil and tete ~= false, tete or nil
				if UI.lu(p[2]) ~= (titre or "") then
					p[2].Text = titre or ""
				end
				UI.teinter(p[3], j:GetAttribute("Titre") and P.AMBRE or P.FOND)
			end
		end
	end
end)

---------------------------------------------------------------- Récompense du jour, sous l'argent

local jour = pastille(identite, "", "cadeau", nil, UDim2.fromOffset(38, 38), UDim2.fromOffset(332, 17), function()
	basculerPage("cadeaux")
end, UI.V.ROSE)
jour.BackgroundColor3 = P.SURVOL
local bougies = {}
task.spawn(function()
	while true do
		task.wait(0.1)
		if not accueil.Visible then
			continue
		end
		local decor = workspace:FindFirstChild("Decor")
		local salle = decor and decor:FindFirstChild("Hub")
		local t = os.clock()
		if salle and not bougies[1] then
			for _, l in salle:GetDescendants() do -- les lustres, les appliques et le feu
				if l.Name == "LueurBougie" then
					table.insert(bougies, { l, l.Brightness })
				end
			end
		end
		for k, q in bougies do
			q[1].Brightness = q[2] * (1 + math.noise(t * 2.6, k * 5.3) * 0.22)
		end
		if not pied.Visible then
			continue
		end
		local m = monMicro()
		local ouvert = m ~= nil and not m.Muted
		voixPoint.BackgroundColor3 = ouvert and P.VERT or P.DOUX
	end
end)
-- Au doigt, le pouce gauche occupe le bas : le menu remonte.
local pauseBouton
local vipPossede = false
local function majTactile()
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	for _, q in groupes do
		q[1].Scale, q[3].Position = tactile and q[2] or 1, tactile and q[5] or q[4]
	end
	echelleFiche.Scale = tactile and 1.3 or 1
	argent.UIScale.Scale = argent.Parent == identite and 0.8 or 1
	for _, c in capuchons do
		c.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	end
	enseigne.Visible, colonne.Position = not tactile, UDim2.fromOffset(0, tactile and 0 or 122) -- au doigt, pas la place pour le titre
	journal.Visible = not tactile
	-- Au doigt, la fenêtre prend toute la hauteur : ses boutons grandissent d'autant.
	local v, e = workspace.CurrentCamera.ViewportSize - GuiService:GetGuiInset(), hub:FindFirstChildOfClass("UIScale").Scale
	echelleFenetre.Scale = tactile and math.max(1, math.min((v.Y - 12) / 600, (v.X - 24) / 880) / e) or 1
	fenetre.Position = UDim2.new(0.5, 0, 0.5, 0)
	vip.Visible = not tactile and not vipPossede and CONFIG.Passes.vip.id ~= 0
	pauseBouton.Visible = tactile and joueur:GetAttribute("EnPartie") == true
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(majTactile)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	task.defer(majTactile) -- après l'échelle du hub
end)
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

local pause = cadre(hub, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.12, Visible = false })
local centre = cadre(pause, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1000, 560), BackgroundTransparency = 1 })
local logo = UI.texte(centre, "Don't Wake the Deer", UDim2.fromOffset(560, 60), UDim2.fromOffset(60, 100), 46, P.TEXTE)
gauche(logo)
local liste = carte(centre, UDim2.fromOffset(300, 400), UDim2.fromOffset(660, 104), nil, 16)
local gens = cadre(liste, { Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -58), BackgroundTransparency = 1 })
gauche(texte(liste, "Joueurs", UDim2.fromOffset(200, 26), UDim2.fromOffset(20, 18), 20))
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
	liste.Size = UDim2.fromOffset(300, 70 + #Players:GetPlayers() * 50)
	for k, j in Players:GetPlayers() do
		local f = cadre(gens, { Position = UDim2.fromOffset(20, (k - 1) * 50), Size = UDim2.new(1, -40, 0, 46), BackgroundTransparency = 1 })
		UI.regle(f, 0, 0, 260)
		icone(f, j:GetAttribute("Role") == "proprio" and "cerf" or "raton", 30, UDim2.fromOffset(16, 24))
		gauche(petit(f, j.DisplayName, UDim2.fromOffset(210, 28), UDim2.fromOffset(42, 10), 23, P.TEXTE))
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService:Select(centre)
	end
end
bouton(centre, "Reprendre", C.JAUNE, UDim2.fromOffset(340, 64), UDim2.fromOffset(60, 196), function()
	mettrePause(false)
end)
bouton(centre, "Paramètres", C.CUIR, UDim2.fromOffset(340, 56), UDim2.fromOffset(60, 272), function()
	mettrePause(false)
	ouvrir("reglages")
end, "reglages")
abandon, abandonTexte = bouton(centre, "Quitter la partie", UI.V.ROUGE, UDim2.fromOffset(340, 56), UDim2.fromOffset(60, 340), function()
	if UI.lu(abandonTexte) == "Quitter la partie" then
		abandonTexte.Text = "Sûr ? Ton butin tombe"
	else
		action:FireServer("abandonner")
		mettrePause(false)
	end
end, "croix")
gauche(UI.texte(centre, "La partie continue pendant la pause", UDim2.fromOffset(500, 26), UDim2.fromOffset(60, 416), 17, P.DOUX, UI.CORPS))
local contrat = gauche(UI.texte(centre, "", UDim2.fromOffset(560, 28), UDim2.fromOffset(60, 446), 18, P.AMBRE))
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
		ouvrir("raton")
	end
end)
for lettre, page in { I = "inventaire", G = "boutique", T = "quetes", P = "raton" } do -- au hall seulement : en partie, `ouvrir` refuse
	touche("Page" .. lettre, K[lettre]).Pressed:Connect(function()
		if accueil.Visible and not UserInputService:GetFocusedTextBox() then
			basculerPage(page)
		end
	end)
end
touche("Pret", K.R).Pressed:Connect(function()
	if accueil.Visible and not ouverte and not UserInputService:GetFocusedTextBox() then
		jeSuisPret()
	end
end)
touche("Regarder", K.L, K.ButtonL1).Pressed:Connect(function()
	local oui = joueur:GetAttribute("Regarde") == true
	if oui or accueil.Visible and tableau:GetAttribute("EnManche") and not UserInputService:GetFocusedTextBox() then
		joueur:SetAttribute("Regarde", not oui or nil)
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
	local visible = joueur:GetAttribute("EnPartie") ~= true and joueur:GetAttribute("Film") ~= true and joueur:GetAttribute("Regarde") ~= true
	accueil.Visible = visible
	mettrePause(false)
	majTactile()
	muet.Visible = not visible -- au hall, la page Chat vocal suffit
	if ouverte == "admin" then
		ouvrir("admin") -- le panneau survit au départ et à la fin d'une partie
	else
		fermer()
	end
end
joueur:GetAttributeChangedSignal("EnPartie"):Connect(basculer)
joueur:GetAttributeChangedSignal("Regarde"):Connect(basculer)
joueur:GetAttributeChangedSignal("Film"):Connect(basculer)
basculer()
effet.OnClientEvent:Connect(function(nom, page) -- les comptoirs du hall
	if nom == "menu" then
		ouvrir((page == "prive" or page == "jouer") and "raton" or page)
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
		local b = cadre(disque, { Classe = "TextButton", Name = id, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(taille, taille), BackgroundColor3 = P.CARTE })
		arrondir(b, taille / 2, couleur == C.JAUNE and 2 or 1, couleur == C.JAUNE and P.AMBRE or P.SURVOL)
		icone(b, dessin, taille * 0.38, UDim2.fromScale(0.5, 0.36))
		local t = texte(b, nom, UDim2.fromOffset(taille - 16, taille * 0.32), UDim2.new(0.5, -(taille - 16) / 2, 0.58, 0), taille > 100 and 16 or 14, P.TEXTE, UI.CORPS)
		t.TextWrapped = true
		local function eclairer(oui)
			survol = oui and id or survol == id and nil or survol
			b.BackgroundColor3, b.ZIndex = oui and P.SURVOL or P.CARTE, oui and 3 or 1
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
				local t = texte(disque, "D'autres emotes à la boutique", UDim2.fromOffset(120, 60), UDim2.new(0.5, math.sin(a) * 200 - 60, 0.5, -math.cos(a) * 200 - 30), 19, C.CREME, UI.CORPS)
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
