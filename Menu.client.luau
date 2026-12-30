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
local choixOnglet, majTactile -- les onglets de la page ouverte ; l'échelle au doigt
local pages, ouverte = {}, nil -- [nom] = { titre, construire(corps) }
local reglages = { musique = 1, effets = 1, secousses = not GuiService.ReducedMotionEnabled, details = UserInputService.PreferredInput ~= Enum.PreferredInput.Touch, tuto = false, bascule = UserInputService.PreferredInput == Enum.PreferredInput.Touch, champ = 0, clarte = 0, taille = 1, vocal = "ouvert" }

---------------------------------------------------------------- Accueil : tout ce qui est à soi, dans un seul bloc en haut à gauche

-- La liste de joueurs de Roblox tomberait pile sur l'argent ; le classement a son bouton.
pcall(game:GetService("StarterGui").SetCoreGuiEnabled, game:GetService("StarterGui"), Enum.CoreGuiType.PlayerList, false)
pcall(game:GetService("StarterGui").SetCoreGuiEnabled, game:GetService("StarterGui"), Enum.CoreGuiType.EmotesMenu, false) -- la roue d'emotes de Roblox : la nôtre la remplace
local accueil = cadre(hub, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local pied = cadre(accueil, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }) -- le bas de l'écran, caché sous une fenêtre ouverte
local total = joueur.leaderstats:WaitForChild("Butin")
local rafraichir, basculerPage

-- En haut à gauche, une seule ligne : ta tête, ton nom, ton niveau, ta vraie chance d'être le chasseur, tes pièces. Un clic : ton rôle et la difficulté.
local function panneau(parent, taille, position, ancre) -- un bloc du hall : ardoise translucide, filet clair
	local f = carte(parent, taille, position, ancre)
	f.BackgroundTransparency = 0.24
	return f
end
local bandeau = panneau(pied, UDim2.fromOffset(242, 72), UDim2.fromOffset(24, 14)) -- tout tient dans le cadre, le portrait compris
UI.haut(gauche(UI.graver(texte(bandeau, "Être le prochain chasseur", UDim2.fromOffset(160, 18), UDim2.fromOffset(72, 9), 16))))
UI.image(bandeau, "tete_cerf", UDim2.fromOffset(50, 50), UDim2.fromOffset(38, 36))
do
	local b = bouton(bandeau, tostring(Catalogue.ParId.ticket.prix), UI.V.JAUNE, UDim2.fromOffset(158, 32), UDim2.fromOffset(72, 31), function()
		basculerPage("boutique") -- sa grande carte ouvre la boutique : on n'achète rien d'un clic égaré
	end)
	UI.icone(b, "piece", 20, UDim2.new(0, 44, 0.5, -1))
end
local echelleFiche = Instance.new("UIScale")
echelleFiche.Parent = bandeau
local niveauTexte
-- La bourse, en haut à droite : elle reste là quand une fenêtre s'ouvre. Un clic mène aux pièces.
local argent = cadre(hub, { Classe = "TextButton", AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -28, 0, 22), Size = UDim2.fromOffset(190, 48), BackgroundTransparency = 1, ZIndex = 4 })
arrondir(cadre(argent, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, -22, 0, 36), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.2, ZIndex = 0 }), 12, 1, P.TRAIT)
do
	local plus = cadre(argent, { Position = UDim2.fromOffset(7, 11), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = P.CARTE })
	arrondir(plus, 6, 1, P.TRAIT)
	UI.graver(texte(plus, "+", UDim2.fromScale(1, 1), UDim2.fromScale(0, -0.06), 22))
end
UI.icone(argent, "piece", 46, UDim2.new(1, -22, 0.5, 0))
Instance.new("UIScale", argent)
local argentTexte = texte(argent, "", UDim2.fromOffset(100, 26), UDim2.fromOffset(38, 11), 22, nil, UI.CHIFFRES)
argentTexte.TextXAlignment = Enum.TextXAlignment.Right
argent.Activated:Connect(function()
	UI.son(88442833509532, 0.5)
	basculerPage("robux")
end)
accueil:GetPropertyChangedSignal("Visible"):Connect(function()
	argent.Visible = accueil.Visible
end)
-- Le niveau n'est qu'une lecture du butin total : 100 $, puis 300, 600, 1000…
local function majPieces()
	argentTexte.Text = tostring(pieces.Value):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	local x = total.Value / 50
	local n = math.floor((1 + math.sqrt(1 + 4 * x)) / 2)
	if niveauTexte then
		niveauTexte.Text = joueur.DisplayName .. " • Niv. " .. n
	end
end
pieces.Changed:Connect(majPieces)
total.Changed:Connect(majPieces)
majPieces()

---------------------------------------------------------------- Fenêtre unique : une page à la fois

-- Une fenêtre ouverte assombrit la place : on ne lit qu'une chose à la fois.
local ombre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.28, Visible = false })
local fenetre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24), Size = UDim2.fromOffset(880, 600), BackgroundTransparency = 1, Visible = false, Active = true })
local echelleFenetre = Instance.new("UIScale")
echelleFenetre.Parent = fenetre
local plaque = cadre(fenetre, { Position = UDim2.fromOffset(-20, -10), Size = UDim2.new(1, 40, 1, 20), BackgroundColor3 = P.FOND, ZIndex = -1 })
plaque.BackgroundTransparency = 0.18
arrondir(plaque, 14, 1, P.TRAIT)
local dessinPage = icone(fenetre, "", 28, UDim2.fromOffset(22, 31))
local titrePage = UI.hante(UI.graver(gauche(texte(fenetre, "", UDim2.fromOffset(430, 38), UDim2.fromOffset(48, 12), 30)), 2))
local resteFenetre = texte(fenetre, "", UDim2.fromOffset(150, 22), UDim2.new(1, -220, 0, 22), 16, P.DOUX, UI.CORPS) -- fenêtre ouverte, on voit encore quand ça part
resteFenetre.TextXAlignment = Enum.TextXAlignment.Right
local corps = cadre(fenetre, { Position = UDim2.fromOffset(20, 70), Size = UDim2.new(1, -40, 1, -86), BackgroundTransparency = 1 })
local generation = 0 -- une page remplacée n'écrit plus rien
local occupe = false
local function majOccupe() -- seul dans le hall, le départ attend qu'on ait fini de lire sa fenêtre
	local oui = ouverte ~= nil or UI.guide == true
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
	majTactile()
	joueur:SetAttribute("Fenetre", nil) -- lu par le HUD : son bandeau s'efface derrière une fenêtre
	GuiService.SelectedObject, choixOnglet = nil, nil
	majOccupe()
end
local fermeture = bouton(fenetre, "", UI.V.ROUGE, UDim2.fromOffset(52, 52), UDim2.new(1, -14, 0, -30), fermer, "croix") -- il dépasse du coin
fermeture.ZIndex = 6
local LETTRES = { boutique = "G", inventaire = "I", quetes = "T", raton = "P" }
fermeture.Modal = true -- en partie, la vue à la première personne tient la souris : une fenêtre ouverte la rend
local function vider()
	generation += 1
	for _, x in corps:GetChildren() do
		x:Destroy()
	end
end
local rayonOuvert = { boutique = "une", inventaire = "tenues" } -- l'onglet de chaque page
local neuve, derniere = true, nil -- la page qui s'ouvre est-elle une autre ? sinon, pas d'entrée animée
local EN_PARTIE = { admin = true, reglages = true, vocal = true }
local function ouvrir(nom)
	local p = pages[nom]
	if not p or joueur:GetAttribute("EnPartie") and not EN_PARTIE[nom] then
		return
	end
	ouverte = nom
	fenetre.Size = UDim2.fromOffset(p[4] or 880, 600)
	plaque.Visible = nom ~= "roue"
	ombre.BackgroundTransparency = nom == "roue" and 0.14 or 0.28
	choixOnglet = nil
	hub.DisplayOrder = nom == "admin" and 40 or 5 -- le panneau passe devant tout, même un film
	majOccupe()
	neuve = nom .. (rayonOuvert[nom] or "") ~= derniere or not fenetre.Visible -- la même page qu'on redessine après un achat ne rejoue pas son entrée
	derniere = nom .. (rayonOuvert[nom] or "")
	vider()
	titrePage.Text, fenetre.Visible, ombre.Visible, pied.Visible = p[1], true, true, false
	joueur:SetAttribute("Fenetre", true)
	UI.dessiner(dessinPage, p[3], nil, P.AMBRE, P.FOND)
	titrePage.Visible, dessinPage.Visible = not LETTRES[nom] or nom == "raton", not LETTRES[nom] or nom == "raton" -- ailleurs, les onglets tiennent lieu de titre
	majTactile()
	if neuve then
		fenetre.Position = UDim2.new(0.5, 0, 0.5, 26)
		animer(fenetre, 0.24, { Position = UDim2.new(0.5, 0, 0.5, 12) }, Enum.EasingStyle.Quint)
	end
	p[2](corps)
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService:Select(corps)
		GuiService.SelectedObject = GuiService.SelectedObject or fermeture
	end
end
-- La fiche du joueur, gardée entre deux pages : une page s'ouvre tout de suite avec ce qu'on sait, puis se corrige si le serveur dit autre chose.
local fiche, ficheA = nil, 0
local AVEC_FICHE = { boutique = true, inventaire = true, quetes = true, roue = true, cadeaux = true, classement = true }
local function lire()
	local ok, i = pcall(infos.InvokeServer, infos)
	if ok and i then
		fiche, ficheA = i, os.clock()
	end
	return ok and i or nil
end
local function empreinte(x) -- deux fiches égales ont la même
	if type(x) ~= "table" then
		return tostring(x)
	end
	local l = {}
	for cle, v in x do
		table.insert(l, tostring(cle) .. "=" .. empreinte(v))
	end
	table.sort(l)
	return "{" .. table.concat(l, ",") .. "}"
end
function rafraichir(nom)
	if ouverte == nom then
		if AVEC_FICHE[nom] then
			lire() -- l'ancienne page reste à l'écran pendant ce temps : jamais de fenêtre vide
		end
		if ouverte == nom then
			ouvrir(nom)
		end
	end
end
-- La fiche ; nil si la page a changé entre-temps.
local function demander()
	local g = generation
	if not fiche then
		local i = lire()
		return g == generation and i or nil
	end
	if os.clock() - ficheA > 2 then
		local avant = empreinte(fiche)
		task.spawn(function()
			if lire() and g == generation and empreinte(fiche) ~= avant then
				ouvrir(ouverte)
			end
		end)
	end
	return fiche
end
task.spawn(lire) -- prête avant le premier clic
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
	local ticket
	for _, a in #Players:GetPlayers() > 1 and Catalogue.Articles or {} do -- seul, on choisit son camp juste dessous
		ticket = a.id == "ticket" and a or ticket
	end
	bouton(tenue, ticket and "Être le prochain chasseur : " .. ticket.prix .. " pièces" or "Voir la boutique", C.CUIR, UDim2.fromOffset(370, 50), UDim2.fromOffset(22, 212), function()
		if ticket then
			action:FireServer("article", "ticket")
		else
			ouvrir("boutique")
		end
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

---------------------------------------------------------------- Boutique et inventaire : des onglets, des cartes (planches du créateur, 27 décembre 2026)

local hauteurVue = {} -- [page .. onglet] = où l'on en était
local choisi = {} -- [onglet] = l'article montré en grand dans l'inventaire
local attendu -- { article, déjà possédé, en réserve } : l'achat demandé, fêté quand la fiche du serveur le confirme
local ICONE_SLOT = { bouffon = "bouffon", emote = "danse", effet = "etincelles", demarche = "courir" }
local ROUGE = Color3.fromRGB(196, 46, 40)
local OR = Color3.fromRGB(206, 138, 22)
-- Un onglet regroupe les anciens rayons du catalogue. { id, mot, image ou dessin, rayons }
local RAYONS = {
	{ "une", "À la une", "h_trophee", {} },
	{ "tenues", "Tenues", "h_perso", { "skins", "chapeaux", "accessoires" } },
	{ "chasseur", "Chasseur", "cerf", { "chasseur" } },
	{ "caisses", "Caisses", "h_butin", {} },
	{ "emotes", "Émotes", "danse", { "emotes", "animations" } },
	{ "extras", "Extras", "h_rouage", { "effets", "pratique" } },
	{ "pieces", "Pièces", "h_piece", {} },
}
local SANS_CORPS = { pelage = true, tete = true, visage = true, tenue = true, dos = true, cou = true, sac = true, vehicule = true, arme = true, compagnon = true } -- faits pour l'ancien corps des voleurs : ils ne se portent plus sur le survivant ; ni sac, ni véhicule en partie
local function aMoi(i, a)
	if SANS_CORPS[a.slot or ""] or a.id == "vehicule_raton" then
		return false
	end
	return i.possede[a.id] or a.passe and i.passes[a.passe].possede or (i.stock[a.id] or 0) > 0
end
local function dansRayon(a, r)
	return table.find(r[4], a.onglet) ~= nil and a.id ~= "ticket" -- le ticket a sa grande carte
end
local function dessinDe(a)
	return a.dessin or a.id == "ticket" and "cerf" or ICONE_SLOT[a.slot] or a.id
end
-- L'article en grand dans une carte : un personnage pour ce qui se porte, sinon son dessin. `tourne` : seulement la carte du premier plan.
local function dessiner(f, a, tourne)
	local taille = UDim2.fromScale(1, 1)
	if a.slot == "cerf" or a.slot == "bouffon" or a.slot == "combinaison" then -- une lueur douce derrière lui : des ronds presque invisibles, l'un dans l'autre
		for k = 1, tourne and 10 or 7 do
			local rond = cadre(f, { Name = "Halo", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.45), Size = UDim2.fromScale(0.9 - k * 0.07, 0.9 - k * 0.07), SizeConstraint = Enum.SizeConstraint.RelativeYY, BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.94, ZIndex = 0 })
			local coin = Instance.new("UICorner")
			coin.CornerRadius, coin.Parent = UDim.new(1, 0), rond
		end
	end
	local t = f.Size.Y.Scale * f.Parent.Size.Y.Offset + f.Size.Y.Offset -- en pixels du dessin : la taille à l'écran dépend de l'échelle de la fenêtre
	if a.slot == "arme" then
		UI.portrait(f, a.id, taille, UDim2.new(), nil, false, tourne)
	elseif a.slot == "cerf" or a.slot == "bouffon" then
		UI.portrait(f, "chasseur", taille, UDim2.new(), not tourne and 11 or nil, a, tourne)
	elseif a.slot == "combinaison" then
		UI.portrait(f, "raton1", taille, UDim2.new(), not tourne and 5.4 or nil, a, tourne)
	elseif a.animal then
		UI.objet(f, a, taille, UDim2.new(), tourne)
	elseif a.slot == "emote" then
		UI.image(f, "tete_" .. (a.visage == "Calme" and "survivant" or a.visage:lower()), UDim2.fromScale(0.96, 0.96), UDim2.fromScale(0.44, 0.54)) -- son expression, et ce qu'il fait
		UI.icone(f, a.dessin, 46, UDim2.new(1, -30, 0, 32))
	else
		UI.icone(f, dessinDe(a), math.clamp(t * 0.68, 54, 170), UDim2.fromScale(0.5, 0.5), nil, a.couleur)
	end
end
-- Dessine une chose par image : dix personnages d'un coup figeaient l'écran à l'ouverture.
local aDessiner = {}
local function plusTard(f)
	table.insert(aDessiner, f)
	task.delay(#aDessiner / 60, function() -- la n-ième, n images plus tard
		local g = table.remove(aDessiner, 1)
		if g then
			g()
		end
	end)
end
-- Un reflet traverse la carte. Un dégradé qui glisse, pas une barre penchée : Roblox ne coupe pas au bord ce qui est tourné.
local function reflet(f)
	local l = cadre(f, { Name = "Reflet", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BLANC, ZIndex = 3 })
	arrondir(l, 12, 0)
	local g = Instance.new("UIGradient")
	g.Rotation, g.Offset = 24, Vector2.new(-1, 0)
	g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.42, 1), NumberSequenceKeypoint.new(0.5, 0.68), NumberSequenceKeypoint.new(0.58, 1), NumberSequenceKeypoint.new(1, 1) })
	g.Parent = l
	animer(g, 0.8, { Offset = Vector2.new(1, 0) }, Enum.EasingStyle.Sine).Completed:Once(function()
		l:Destroy()
	end)
end
-- Le sujet d'une carte s'anime : un personnage tourne sur lui-même, un dessin bondit et se balance.
local function eveiller(vue, oui)
	local echelle = vue:FindFirstChildOfClass("UIScale")
	animer(echelle, oui and 0.3 or 0.2, { Scale = oui and 1.07 or 1 }, oui and Enum.EasingStyle.Back or Enum.EasingStyle.Quad)
	for _, q in vue:GetChildren() do
		if q:IsA("ViewportFrame") then
			q:SetAttribute("Vif", oui or nil)
		elseif oui and q:IsA("GuiObject") and q.Name ~= "Chance" and q.Name ~= "Halo" then
			q.Rotation = -7
			animer(q, 0.55, { Rotation = 0 }, Enum.EasingStyle.Elastic)
		end
	end
end
-- Une carte vivante : elle arrive à son tour, se soulève au survol, et de temps en temps l'une d'elles se montre toute seule (au doigt, il n'y a pas de survol).
local vivantes = {}
local function animerCarte(f, vue)
	if vivantes.page ~= generation then
		vivantes = { page = generation, n = 0 }
		local moi = vivantes
		task.spawn(function()
			task.wait(1.4)
			while moi.page == generation and fenetre.Visible do
				local vues = {}
				for _, c in moi do
					if type(c) == "table" and c[1].Parent and not c[1]:GetAttribute("Survol") then
						local s = c[1].Parent
						local y, haut = c[1].AbsolutePosition.Y - s.AbsolutePosition.Y, c[1].AbsoluteSize.Y
						if y > -haut * 0.3 and y + haut * 0.7 < s.AbsoluteSize.Y then
							table.insert(vues, c)
						end
					end
				end
				local c = #vues > 0 and vues[math.random(#vues)]
				if c then
					reflet(c[1])
					eveiller(c[2], true)
				end
				task.wait(1.7)
				if c and c[1].Parent and not c[1]:GetAttribute("Survol") then
					eveiller(c[2], false)
				end
				task.wait(0.5)
			end
		end)
	end
	table.insert(vivantes, { f, vue })
	local e, d = Instance.new("UIScale"), Instance.new("UIScale")
	e.Parent, d.Parent = f, vue
	vivantes.n += 1
	if neuve and vivantes.n <= 15 then
		e.Scale = 0.8
		task.delay((vivantes.n - 1) * 0.028, function()
			animer(e, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
		end)
	end
	local grand = f.Size.X.Offset > 300 and 1.015 or 1.03
	f.MouseEnter:Connect(function()
		f:SetAttribute("Survol", true)
		f.ZIndex, f.UIStroke.Color, f.UIStroke.Thickness = 3, P.CHOIX, 1.5
		animer(e, 0.14, { Scale = grand })
		eveiller(vue, true)
		reflet(f)
	end)
	f.MouseLeave:Connect(function()
		f:SetAttribute("Survol", nil)
		f.ZIndex, f.UIStroke.Color, f.UIStroke.Thickness = 1, P.TRAIT, 1
		animer(e, 0.14, { Scale = 1 })
		eveiller(vue, false)
	end)
end
-- Une carte. d = { teinte, nom, sous, dessiner(f), coin = { mot, couleur } }. Rend la carte ; ses boutons se posent en bas. Trois formes : haute, petite (moins de 270 de large), couchée (l'image à gauche, les mots à droite).
local function vitrine(parent, taille, position, d)
	local l, h = taille.X.Offset, taille.Y.Offset
	local couchee, petite = h < 300 and l > h * 1.3, l < 270
	local f = cadre(parent, { AnchorPoint = Vector2.new(0.5, 0.5), Size = taille, Position = position + UDim2.fromOffset(l / 2, h / 2), BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.18 })
	arrondir(f, 14, 1, P.TRAIT)
	UI.eclairer(f, d.teinte, d.sobre)
	cadre(f, { Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = d.teinte, BackgroundTransparency = 0.15, ZIndex = 2 }) -- la rareté : un filet, pas toute la carte
	local gaucheX = couchee and math.floor(l * 0.48) or 0
	f:SetAttribute("Gauche", gaucheX)
	local bas = petite and (d.sous and 122 or 90) or 138
	local vue = cadre(f, { Position = UDim2.fromOffset(12, 12), Size = couchee and UDim2.new(0, gaucheX - 18, 1, -24) or UDim2.new(1, -24, 1, -bas - 6), BackgroundTransparency = 1 })
	animerCarte(f, vue)
	d.dessiner(vue)
	if couchee then
		local nom = UI.hante(UI.graver(texte(f, d.nom, UDim2.new(1, -gaucheX - 12, 0, 34), UDim2.fromOffset(gaucheX, 36), 26), 2))
		nom.ZIndex = 3
	else
		UI.graver(texte(f, d.nom, UDim2.new(1, -16, 0, petite and 27 or 32), UDim2.new(0, 8, 1, petite and -bas + 5 or -134), petite and 21 or 27), 2).ZIndex = 3
	end
	if d.sous then
		local s = couchee and petit(f, d.sous, UDim2.new(1, -gaucheX - 14, 0, 62), UDim2.fromOffset(gaucheX, 76), 18)
			or petite and petit(f, d.sous, UDim2.new(1, -14, 0, 32), UDim2.new(0, 7, 1, -91), 15)
			or petit(f, d.sous, UDim2.new(1, -24, 0, 36), UDim2.new(0, 12, 1, -98), 20)
		UI.graver(s, 1.4)
		s.FontFace, s.ZIndex, s.TextColor3 = UI.CORPS, 3, P.DOUX
	end
	if d.coin then
		local c = cadre(f, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 8), Size = UDim2.fromOffset(#d.coin[1] * 8 + 20, 24), BackgroundColor3 = d.coin[2] or P.NOIR, BackgroundTransparency = d.coin[2] and 0 or 0.25, ZIndex = 4 })
		arrondir(c, 6, 0)
		UI.graver(texte(c, d.coin[1], UDim2.new(1, -8, 0.88, 0), UDim2.new(0, 4, 0.06, 0), 16)).ZIndex = 5
	end
	return f
end
-- Un bouton au bas d'une carte. prix : un nombre de pièces ; s'il en manque, il le dit au lieu de vendre (sur une petite carte, le prix passe seulement au rouge).
local function auBas(f, mot, couleur, surClic, reserve, prix)
	local gaucheX = f:GetAttribute("Gauche") or 0
	local manque = prix and prix - pieces.Value or 0
	local large = f.Size.X.Offset - (gaucheX > 0 and gaucheX + 12 or 24) - (reserve or 0)
	local court = large < 200
	local b, t = bouton(f, prix and (manque > 0 and not court and "Il manque " .. manque or tostring(prix)) or mot, prix and UI.V.GRIS or couleur, UDim2.fromOffset(large, 42), UDim2.new(0, gaucheX > 0 and gaucheX or 12, 1, -54), surClic)
	b.ZIndex = 4
	if prix then
		local n = manque > 0 and not court and 9 + #tostring(manque) or #tostring(prix)
		UI.icone(b, "piece", 24, UDim2.new(0.5, -n * 4.6 - 14, 0.5, -2))
		t.Position += UDim2.fromOffset(12, 0)
		t.TextColor3 = manque > 0 and P.ROUGE or P.AMBRE
	end
	return b, t
end
local function petitBouton(f, dessin, couleur, surClic) -- carré, à droite du prix
	local b = bouton(f, "", couleur, UDim2.fromOffset(42, 42), UDim2.new(1, -54, 1, -54), surClic, dessin)
	b.ZIndex = 4
	return b
end
-- Les onglets, dans l'en-tête de la fenêtre. Leur touche : 1 à 7.
local function onglets(p, liste, actuel, surChoix)
	local x = 0
	local rang = {}
	for k, o in liste do
		local ici = o[1] == actuel
		local large = 62 + #o[2]:gsub("[\128-\191]", "") * 10
		local b = cadre(p, { Classe = "TextButton", AutoButtonColor = false, Text = "", Position = UDim2.fromOffset(x, -58), Size = UDim2.fromOffset(large, 46), BackgroundColor3 = P.CARTE, BackgroundTransparency = ici and 0 or 1 })
		arrondir(b, 8, 0)
		icone(b, o[3], 24, UDim2.fromOffset(24, 22), nil, ici and P.CHOIX or P.DOUX, P.CARTE) -- un seul trait, une seule couleur ; l'ambre pour l'onglet ouvert
		gauche(texte(b, o[2], UDim2.new(1, -52, 0, 26), UDim2.fromOffset(46, 9), 20, ici and P.TEXTE or P.DOUX))
		if ici then
			cadre(b, { Position = UDim2.new(0, 4, 1, -3), Size = UDim2.new(1, -8, 0, 3), BackgroundColor3 = P.CHOIX })
		end
		for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			b[signal]:Connect(function()
				animer(b, 0.12, { BackgroundTransparency = (ici or oui) and 0 or 1 })
			end)
		end
		rang[k] = o[1]
		b.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			surChoix(o[1])
		end)
			x += large + 8
	end
	choixOnglet = function(n)
		if rang[n] and rang[n] ~= actuel then
			UI.son(88442833509532, 0.5)
			surChoix(rang[n])
		end
	end
	return x
end
-- Une zone qui défile, dont les cartes ne se dessinent qu'en arrivant à l'écran : chaque personnage en 3D coûte cher à un téléphone.
local function defiler(p, position, taille, cle)
	local s = cadre(p, { Classe = "ScrollingFrame", Position = position, Size = taille, BackgroundTransparency = 1, ScrollBarThickness = 6, ScrollBarImageColor3 = P.DOUX, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y })
	local attente, h = {}, taille.Y.Offset
	local function voir()
		hauteurVue[cle] = s.CanvasPosition.Y
		for k = #attente, 1, -1 do
			if attente[k][1] < s.CanvasPosition.Y / math.max(s.AbsoluteSize.Y, 1) * h * (s.AbsoluteSize.Y > 0 and 1 or 0) + h + 80 then
				plusTard(table.remove(attente, k)[2])
			end
		end
	end
	return s, function(y, f)
		table.insert(attente, 1, { y, f })
	end, function(haut) -- tout est posé
		s.CanvasSize = UDim2.fromOffset(0, haut)
		s.CanvasPosition = Vector2.new(0, hauteurVue[cle] or 0)
		voir()
		s:GetPropertyChangedSignal("CanvasPosition"):Connect(voir)
	end
end
local function acheter(a, i, page)
	return function()
		attendu = { a.id, i.possede[a.id], i.stock[a.id] or 0 }
		action:FireServer("article", a.id, not (a.slot and i.equipe[a.slot] == a.id))
		local avant = empreinte(i)
		for _ = 1, 5 do -- dès que le serveur l'a pris en compte, sans attente fixe
			if ouverte ~= page or empreinte(lire()) ~= avant then
				break
			end
			task.wait(0.1)
		end
		if ouverte == page then
			ouvrir(page)
		end
	end
end
local function essai(a) -- se voir avec, ou l'entendre ; rien n'est enregistré
	if a.son then
		return "megaphone", function()
			UI.son(a.son[1], a.son[2] * 0.5, a.son[3])
		end
	elseif Catalogue.Essai[a.slot or ""] then
		return "oeil", function()
			action:FireServer("essayer", a.id)
			fermer()
		end
	end
end
-- La carte d'un article du catalogue, en vente.
local function enVente(parent, taille, position, a, i, plus_tard, coin)
	local rarete, possede = Catalogue.rarete(a), i.possede[a.id] or a.passe and i.passes[a.passe].possede
	local equipe = a.slot and i.equipe[a.slot] == a.id
	local f = vitrine(parent, taille, position, { teinte = rarete and rarete[2] or P.SURVOL, nom = a.nom, sous = (taille.X.Offset >= 270 or a.conso or a.rang or a.passe or a.slot == "demarche" or a.slot == "effet") and a.effet or nil, coin = coin or a.conso and { "En réserve : " .. (i.stock[a.id] or 0) .. " / 3" } or nil, dessiner = function(vue)
		if plus_tard then
			plus_tard(function()
				if vue.Parent then
					dessiner(vue, a)
				end
			end)
		else
			dessiner(vue, a)
		end
	end })
	local dessin, essayer = essai(a)
	essayer = not possede and essayer
	if equipe then
		auBas(f, "Porté", UI.V.GRIS, acheter(a, i, "boutique")).Face.BackgroundTransparency = 0.3
	elseif possede then
		auBas(f, "Porter", UI.V.VERT, acheter(a, i, "boutique"))
	elseif a.passe then
		auBas(f, i.passes[a.passe].dispo and "Voir le prix" or "Bientôt", i.passes[a.passe].dispo and UI.V.VERT or UI.V.GRIS, acheter(a, i, "boutique"), essayer and 50)
	elseif a.rang then
		auBas(f, "Rang " .. a.rang, UI.V.GRIS, acheter(a, i, "boutique"), essayer and 50)
	else
		auBas(f, nil, nil, acheter(a, i, "boutique"), essayer and 50, a.prix)
	end
	if essayer then
		petitBouton(f, dessin, UI.V.BLEU, essayer)
	end
	return f
end
local function image(nom, taille) -- une grande image au milieu de la carte
	return function(vue)
		if not UI.image(vue, nom, UDim2.fromScale(taille or 1, taille or 1), UDim2.fromScale(0.5, 0.5)) then
			UI.icone(vue, nom:sub(1, 4) == "tete" and "cerf" or nom:sub(1, 4) == "pile" and "piece" or "sac", 130, UDim2.fromScale(0.5, 0.5))
		end
	end
end
local function carteCaisse(p, taille, position, k, i)
	local c, r = Catalogue.Caisses[k], Catalogue.Raretes[k]
	local chances = Catalogue.chances(c, i.possede)
	local mots, reste = {}, false
	for n, part in chances do
		if part > 0 then
			reste = true
			local mot = Catalogue.Raretes[n][1]
			table.insert(mots, { mot, part, Catalogue.Raretes[n][2] })
		end
	end
	local couchee = taille.Y.Offset < 300
	local f
	f = vitrine(p, taille, position, { teinte = r[2], nom = c.nom, sous = not reste and "Tu as déjà tout ce qu'elle contient" or not couchee and "Jamais ce que tu as déjà" or nil, dessiner = function(vue)
		UI.image(vue, c.image, couchee and UDim2.fromScale(1, 1) or UDim2.new(0.92, 0, 0, 226), couchee and UDim2.fromScale(0.5, 0.5) or UDim2.new(0.5, 0, 0, 124))
		for n, m in mots do -- les vraies chances, avant d'acheter : Roblox l'exige, et c'est normal
			local y = 244 + (n - 1) * 30
			local l = cadre(couchee and vue.Parent or vue, { Name = "Chance", AnchorPoint = Vector2.new(couchee and 0 or 0.5, 0), Position = couchee and UDim2.new(0.48, 0, 0, 78 + (n - 1) * 30) or UDim2.new(0.5, 0, 0, y), Size = couchee and UDim2.new(0.52, -10, 0, 26) or UDim2.new(1, -36, 0, 26), ZIndex = 3, BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.4 })
			arrondir(l, 6, 0)
			arrondir(cadre(l, { Position = UDim2.fromOffset(8, 7), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = m[3]:Lerp(C.BLANC, 0.25) }), 6, 0)
			gauche(texte(l, m[1], UDim2.new(0.6, 0, 0, 21), UDim2.fromOffset(28, 3), 18))
			local pc = texte(l, (string.format("%.1f", m[2]):gsub("%.0$", ""):gsub("%.", ",")) .. " %", UDim2.new(0.3, 0, 0, 21), UDim2.new(0.7, -10, 0, 3), 18)
			pc.TextXAlignment = Enum.TextXAlignment.Right
		end
	end })
	auBas(f, "Tout est à toi", UI.V.GRIS, function()
		if reste then
			action:FireServer("caisse", k)
		end
	end, nil, reste and c.prix or nil)
	return f
end
local function carteTicket(p, taille, position, i)
	local a = Catalogue.ParId.ticket
	local n = i.stock.ticket or 0
	local f = vitrine(p, taille, position, { teinte = ROUGE, nom = "Être le chasseur", sous = "Tu joues le chasseur à la prochaine partie", dessiner = image("tete_cerf", 1.04), coin = n > 0 and { "En réserve : " .. n .. " / 3" } or nil })
	auBas(f, nil, nil, acheter(a, i, "boutique"), nil, a.prix)
	return f
end
local function cartePasse(p, taille, position, nom, i, d)
	local e = i.passes[nom]
	d.nom, d.sous = CONFIG.Passes[nom].nom, CONFIG.Passes[nom].effet
	local f = vitrine(p, taille, position, d)
	auBas(f, e.possede and "À toi" or e.dispo and "Voir le prix" or "Bientôt", e.dispo and not e.possede and UI.V.VERT or UI.V.GRIS, function()
		if not e.possede then
			action:FireServer("passe", nom)
		end
	end)
	return f
end
local L, H = 1080, 500 -- le dedans de la fenêtre
local function trois(k)
	return UDim2.fromOffset(350, H), UDim2.fromOffset((k - 1) * 364, 0)
end
local function vendable(a, i)
	return not a.reserve and not (SANS_CORPS[a.slot or ""]) and a.id ~= "ticket"
end
pages.boutique = { "Boutique", function(p)
	local ici = rayonOuvert.boutique
	ici = ici == "caisses" and not joueur:GetAttribute("Caisses") and "une" or ici
	local liste = {}
	for _, r in RAYONS do
		if r[1] ~= "caisses" or joueur:GetAttribute("Caisses") then -- interdites dans certains pays : l'onglet n'existe pas
			table.insert(liste, r)
		end
	end
	onglets(p, liste, ici, function(o)
		rayonOuvert.boutique = o
		ouvrir("boutique")
	end)
	local i = demander()
	if not i then
		return
	end
	if attendu then
		local a = Catalogue.ParId[attendu[1]]
		if i.possede[a.id] and not attendu[2] or a.conso and (i.stock[a.id] or 0) > attendu[3] then
			UI.feter(hub, a.nom, Catalogue.rarete(a), function(f)
				dessiner(f, a, true)
			end)
		end
		attendu = nil
	end
	local rang = UserInputService.PreferredInput == Enum.PreferredInput.Touch and 4 or 5 -- au doigt, quatre cartes plus larges : les mots restent lisibles
	local large = rang == 5 and 204 or 258
	local pas = large + 14
	if ici == "une" then
		local s, ajouter, fini = defiler(p, UDim2.fromOffset(-4, 0), UDim2.fromOffset(L + 14, H + 4), "boutiqueune")
		local neufs, jour = {}, os.time() // 86400
		for _, a in Catalogue.Articles do
			if vendable(a, i) and a.prix and not a.conso and a.prix >= 200 and not i.possede[a.id] then
				table.insert(neufs, a)
			end
		end
		local hasard = Random.new(jour) -- la même sélection toute la journée
		for k = #neufs, 2, -1 do
			local q = hasard:NextInteger(1, k)
			neufs[k], neufs[q] = neufs[q], neufs[k]
		end
		local grande = UDim2.fromOffset(349, 236)
		carteTicket(s, grande, UDim2.fromOffset(4, 4), i)
		if joueur:GetAttribute("Caisses") then
			carteCaisse(s, grande, UDim2.fromOffset(367, 4), 2, i)
		else
			cartePasse(s, grande, UDim2.fromOffset(367, 4), "vip", i, { teinte = OR, dessiner = image("pile3") })
		end
		if neufs[1] then
			enVente(s, grande, UDim2.fromOffset(730, 4), neufs[1], i, plusTard, { "Aujourd'hui", UI.V.ROUGE })
		else
			cartePasse(s, grande, UDim2.fromOffset(730, 4), "collection", i, { teinte = P.SURVOL, dessiner = image("coffre3") })
		end
		local n = math.min(#neufs - 1, rang * 2)
		for k = 1, n do
			local haut = 254 + (k - 1) // rang * 240
			enVente(s, UDim2.fromOffset(large, 226), UDim2.fromOffset(4 + (k - 1) % rang * pas, haut), neufs[k + 1], i, function(f)
				ajouter(haut, f)
			end)
		end
		fini(254 + math.ceil(n / rang) * 240)
		return
	elseif ici == "caisses" then
		for k in Catalogue.Caisses do
			local t, o = trois(k)
			carteCaisse(p, t, o, k, i)
		end
		return
	end
	local s, ajouter, fini = defiler(p, UDim2.fromOffset(-4, 0), UDim2.fromOffset(L + 14, H + 4), "boutique" .. ici)
	local y = 4
	if ici == "pieces" then
		local n = 0
		for k, d in i.packs do
			if d.pieces then
				n += 1
				local f = vitrine(s, UDim2.fromOffset(349, 330), UDim2.fromOffset(4 + (n - 1) * 363, y), { teinte = OR, nom = d.pieces .. " pièces", sous = d.nom, dessiner = image("pile" .. n, 0.72 + n * 0.09) })
				auBas(f, d.dispo and "Voir le prix" or "Bientôt", d.dispo and UI.V.VERT or UI.V.GRIS, function()
					action:FireServer("pack", k)
				end)
			end
		end
		y += 344
		for k, nom in { "vip", "chasseur", "fourrures", "collection" } do -- les prix en Robux s'affichent dans la fenêtre d'achat de Roblox : elle seule fait foi
			cartePasse(s, UDim2.fromOffset(258, 300), UDim2.fromOffset(4 + (k - 1) * 272, y), nom, i, { teinte = nom == "chasseur" and ROUGE or P.SURVOL, dessiner = nom == "chasseur" and image("tete_bouffon") or function(vue)
				UI.icone(vue, nom == "vip" and "couronne" or nom == "collection" and "h_trophee" or "chapeau", 110, UDim2.fromScale(0.5, 0.5))
			end })
		end
		fini(y + 310)
		return
	end
	if ici == "chasseur" then
		carteTicket(s, UDim2.fromOffset(531, 210), UDim2.fromOffset(4, y), i)
		cartePasse(s, UDim2.fromOffset(531, 210), UDim2.fromOffset(549, y), "chasseur", i, { teinte = ROUGE, dessiner = image("tete_bouffon", 1.04) })
		y += 224
	end
	local r, k = nil, 0
	for _, x in RAYONS do
		r = x[1] == ici and x or r
	end
	for _, a in Catalogue.Articles do
		if dansRayon(a, r) and (vendable(a, i) or aMoi(i, a)) then
			local haut = y + k // rang * 240
			enVente(s, UDim2.fromOffset(large, 226), UDim2.fromOffset(4 + k % rang * pas, haut), a, i, function(f)
				ajouter(haut, f)
			end)
			k += 1
		end
	end
	fini(y + math.ceil(k / rang) * 240)
end, "h_boutique", 1120 }

-- L'inventaire : tout ce qu'on possède, en cases ; l'article choisi en grand à droite.
pages.inventaire = { "Inventaire", function(p)
	local ici = rayonOuvert.inventaire
	local liste = { RAYONS[2], RAYONS[3], RAYONS[5], RAYONS[6] }
	onglets(p, liste, ici, function(o)
		rayonOuvert.inventaire = o
		ouvrir("inventaire")
	end)
	local plus = bouton(p, "Obtenir plus", UI.V.JAUNE, UDim2.fromOffset(176, 44), UDim2.fromOffset(864, -58), function()
		rayonOuvert.boutique = ici
		ouvrir("boutique")
	end)
	local i = demander()
	if not i then
		return
	end
	local r
	for _, x in liste do
		r = x[1] == ici and x or r
	end
	local miens = {}
	for _, a in Catalogue.Articles do
		if (dansRayon(a, r) or ici == "extras" and a.id == "ticket") and aMoi(i, a) then
			table.insert(miens, a)
		end
	end
	local s, ajouter, fini = defiler(p, UDim2.fromOffset(-4, 0), UDim2.fromOffset(738, H + 4), "inventaire" .. ici)
	local grande, cases = nil, {}
	local function montrer(a)
		choisi[ici] = a.id
		for id, f in cases do
			local mis = i.equipe[Catalogue.ParId[id].slot or ""] == id -- ce qu'on porte est cerné d'orange, ce qu'on regarde de blanc
			f.UIStroke.Color, f.UIStroke.Thickness = mis and P.CHOIX or id == a.id and P.TEXTE or P.TRAIT, (mis or id == a.id) and 1.5 or 1
		end
		if grande then
			grande:Destroy()
		end
		local rarete, porte = Catalogue.rarete(a), a.slot and i.equipe[a.slot] == a.id
		grande = vitrine(p, UDim2.fromOffset(326, H), UDim2.fromOffset(754, 0), { teinte = rarete and rarete[2] or P.SURVOL, nom = a.nom, sous = a.effet, sobre = true, dessiner = function(vue)
			dessiner(vue, a, true)
		end })
		if a.conso then
			auBas(grande, "En réserve : " .. (i.stock[a.id] or 0) .. " / 3", UI.V.GRIS, function() end)
		else
			local _, mot = auBas(grande, porte and "Enlever" or "Porter", porte and UI.V.GRIS or UI.V.VERT, acheter(a, i, "inventaire"))
			mot.TextColor3 = porte and P.VERT or P.TEXTE
		end
	end
	-- Pas de case vide : ce qui reste à trouver prend la place, éteint, avec son prix. Un clic y mène.
	local afaire = {}
	for _, a in Catalogue.Articles do
		if dansRayon(a, r) and vendable(a, i) and a.prix and not a.conso and not i.possede[a.id] then
			table.insert(afaire, a)
		end
	end
	table.sort(afaire, function(a, b)
		return a.prix < b.prix
	end)
	local n = #miens
	for k = 1, math.min(#afaire, math.max(8 - n, (4 - n % 4) % 4)) do
		table.insert(miens, afaire[k])
	end
	local col = #miens > 6 and 4 or 3 -- six articles : trois par rang, deux rangs pleins
	local pas_ = 740 // col -- des cases carrées, 14 px entre elles
	local cote_ = pas_ - 14
	for k, a in miens do
		local place, haut = UDim2.fromOffset(4 + (k - 1) % col * pas_, 4 + (k - 1) // col * pas_), (k - 1) // col * pas_
		if k > n then
			local f = cadre(s, { Classe = "TextButton", AutoButtonColor = false, Text = "", Position = place, Size = UDim2.fromOffset(cote_, cote_), BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.5 })
			arrondir(f, 14, 1, P.TRAIT)
			survoler(f, P.CARTE)
			local vue = cadre(f, { Position = UDim2.fromOffset(14, 16), Size = UDim2.new(1, -28, 1, -94), BackgroundTransparency = 1 })
			ajouter(haut, function()
				if vue.Parent then
					dessiner(vue, a)
				end
			end)
			cadre(f, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.45, ZIndex = 2 })
			texte(f, a.nom, UDim2.new(1, -8, 0, 26), UDim2.new(0, 4, 1, -70), 20, P.DOUX).ZIndex = 3
			local prix = texte(f, tostring(a.prix), UDim2.fromOffset(70, 26), UDim2.new(0.5, -46, 1, -38), 21, P.AMBRE)
			prix.TextXAlignment, prix.ZIndex = Enum.TextXAlignment.Right, 3
			UI.icone(f, "piece", 24, UDim2.new(0.5, 42, 1, -24)).ZIndex = 3
			f.Activated:Connect(function()
				UI.son(88442833509532, 0.5)
				rayonOuvert.boutique = ici
				ouvrir("boutique")
			end)
			continue
		end
		local rarete = Catalogue.rarete(a)
		local f = cadre(s, { Classe = "TextButton", AutoButtonColor = false, Text = "", Position = place, Size = UDim2.fromOffset(cote_, cote_), BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.18 })
		arrondir(f, 14, 1, P.TRAIT)
		cases[a.id] = f
		UI.eclairer(f, rarete and rarete[2] or P.SURVOL)
		local vue = cadre(f, { Position = UDim2.fromOffset(12, 12), Size = UDim2.new(1, -24, 1, -56), BackgroundTransparency = 1 })
		ajouter(haut, function()
			if vue.Parent then
				dessiner(vue, a)
			end
		end)
		UI.graver(texte(f, a.nom, UDim2.new(1, -8, 0, 28), UDim2.new(0, 4, 1, -38), 21), 1.8).ZIndex = 3
		if a.slot and i.equipe[a.slot] == a.id then
			local b = cadre(f, { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(56, 24), BackgroundColor3 = UI.V.VERT, ZIndex = 4 })
			arrondir(b, 5, 1, P.TRAIT)
			UI.graver(texte(b, "Porté", UDim2.new(1, -8, 0, 18), UDim2.fromOffset(4, 2), 14)).ZIndex = 5
		end
		f.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			montrer(a)
		end)
	end
	fini(math.ceil(#miens / col) * pas_)
	local a = table.find(miens, Catalogue.ParId[choisi[ici] or ""]) and Catalogue.ParId[choisi[ici]] or n > 0 and miens[1] or nil
	if not choisi[ici] then -- à l'ouverture, ce qu'on porte
		for _, x in miens do
			a = x.slot and i.equipe[x.slot] == x.id and x or a
		end
	end
	if a then
		montrer(a)
	else -- rien encore : où en trouver
		local f = carte(p, UDim2.fromOffset(326, H), UDim2.fromOffset(754, 0))
		UI.icone(f, "h_sacados", 90, UDim2.fromOffset(163, 170))
		texte(f, "Rien ici pour l'instant", UDim2.fromOffset(290, 30), UDim2.fromOffset(18, 250), 22)
		petit(f, "Ce que tu achètes ou gagnes arrive dans ces cases.", UDim2.fromOffset(270, 44), UDim2.fromOffset(28, 288), 16, P.DOUX)
	end
end, "h_sacados", 1120 }

-- Sous le gain, à la fin d'une partie : cinq cases, une par partie finie ; la cinquième offre une caisse (E.fidele). Rien à acheter, rien qui expire.
function UI.fidele()
	local gui, n = joueur.PlayerGui:FindFirstChild("Resultat"), joueur:GetAttribute("Fidele")
	if not gui or not n then
		return
	end
	local total = CONFIG.Fidelite
	n = n == 0 and total or n
	local f = cadre(gui, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 36, 1, -30), Size = UDim2.fromOffset(250, 66), BackgroundTransparency = 1, ZIndex = 4 })
	gauche(texte(f, n == total and "Caisse offerte !" or "Caisse offerte dans " .. total - n .. (total - n > 1 and " parties" or " partie"), UDim2.fromOffset(250, 22), UDim2.fromOffset(0, 6), 18, n == total and P.AMBRE or P.TEXTE)).ZIndex = 4
	for k = 1, total do
		local c = cadre(f, { Position = UDim2.fromOffset((k - 1) * 40, 42), Size = UDim2.fromOffset(34, 9), BackgroundColor3 = k <= n and P.AMBRE or P.TEXTE, BackgroundTransparency = k <= n and 0 or 0.82, ZIndex = 4 })
		arrondir(c, 2, 0)
		if k == n then -- celle qu'on vient de gagner se remplit sous les yeux
			c.Size = UDim2.fromOffset(0, 9)
			UI.animer(c, 0.5, { Size = UDim2.fromOffset(34, 9) }, Enum.EasingStyle.Quint)
			UI.son(93529351909119, 0.4, 0.8 + k * 0.12)
		end
	end
end
-- Une caisse s'ouvre : elle tremble de plus en plus, un éclair, l'article.
effet.OnClientEvent:Connect(function(nom, k, id)
	if nom ~= "caisse" then
		return
	end
	local a, c = Catalogue.ParId[id], Catalogue.Caisses[k]
	local fond = cadre(hub, { Classe = "TextButton", AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.2, ZIndex = 40 })
	local rayons = UI.image(fond, "rayons", UDim2.fromOffset(900, 900), UDim2.fromScale(0.5, 0.5), nil, Catalogue.rarete(a)[2]:Lerp(C.BLANC, 0.3))
	local coffre = UI.image(fond, c.image, UDim2.fromOffset(330, 270), UDim2.fromScale(0.5, 0.5))
	if rayons and coffre then
		rayons.ImageTransparency = 1
		for t = 1, 40 do
			coffre.Rotation = UI.secousses and math.sin(t * 1.9) * t * 0.28 or 0
			coffre.Size = UDim2.fromOffset(330 + t * 1.6, 270 + t * 1.3)
			rayons.ImageTransparency = 1 - t / 60
			if t % 8 == 0 then
				UI.son(9118027586, 0.25, 0.7 + t / 60)
			end
			task.wait(0.03)
		end
		coffre:Destroy()
	end
	UI.feter(hub, a.nom, Catalogue.rarete(a), function(f)
		dessiner(f, a, true)
	end)
	task.wait(1.9)
	fond:Destroy()
	rafraichir("boutique")
end)

---------------------------------------------------------------- Quêtes du jour

local carriere = false -- l'onglet ouvert : quêtes du jour, ou carrière
local function pageCarriere(p, moi)
	local rang, suite = CONFIG.Rangs[moi.rang], CONFIG.Rangs[moi.rang + 1]
	local f = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 104), BackgroundTransparency = 1 })
	local numero = cadre(f, { Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(88, 88), BackgroundColor3 = P.CARTE })
	arrondir(numero, 44, 2, P.CHOIX)
	texte(numero, tostring(moi.rang), UDim2.fromScale(1, 0.56), UDim2.fromScale(0, 0.22), 44, P.AMBRE)
	UI.hante(gauche(texte(f, rang.nom, UDim2.fromOffset(400, 42), UDim2.fromOffset(126, 14), 38)))
	UI.jauge(f, UDim2.fromOffset(126, 64), UDim2.fromOffset(400, 8), suite and (moi.points - rang.points) / (suite.points - rang.points) or 1)
	gauche(petit(f, suite and "Encore " .. suite.points - moi.points .. " de réputation" or "Dernier rang. Respect.", UDim2.fromOffset(290, 24), UDim2.fromOffset(546, 61), 20, P.DOUX))
	if suite then
		gauche(petit(f, "Ensuite : " .. suite.nom, UDim2.fromOffset(290, 24), UDim2.fromOffset(546, 10), 21, P.TEXTE))
		UI.icone(f, "piece", 22, UDim2.fromOffset(556, 48))
		gauche(texte(f, "+" .. suite.pieces .. (suite.points >= 1000 and (moi.rang + 1) % 2 == 1 and " et un titre" or ""), UDim2.fromOffset(250, 24), UDim2.fromOffset(572, 36), 21, P.AMBRE))
	end
	for k, s in CONFIG.Succes do
		local fait, palier = moi.succes[k], 1
		while palier < 3 and fait >= s.paliers[palier] do
			palier += 1
		end
		local but = s.paliers[palier]
		local fini = fait >= but
		local g = cadre(p, { Position = UDim2.fromOffset((k - 1) % 2 * 430, 172 + (k - 1) // 2 * 86), Size = UDim2.fromOffset(410, 76), BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.18 })
		arrondir(g, 12, 1, P.TRAIT)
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
		local f = cadre(p, { Position = UDim2.fromOffset(x, 122 + (k - 1) * 98), Size = UDim2.fromOffset(410, 92), BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.18 })
		arrondir(f, 12, 1, P.TRAIT)
		icone(f, dessin, 46, UDim2.fromOffset(32, 48))
		gauche(texte(f, nom, UDim2.fromOffset(222, 28), UDim2.fromOffset(72, 8), 24))
		local t = gauche(petit(f, detail, UDim2.fromOffset(226, 44), UDim2.fromOffset(72, 36), 19, P.DOUX))
		t.TextYAlignment = Enum.TextYAlignment.Top
		return f
	end
	local tete = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 58), BackgroundTransparency = 1 })
	arrondir(cadre(tete, { Position = UDim2.fromOffset(8, 4), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = P.CARTE }), 24, 2, moi.libres > 0 and P.CHOIX or P.TRAIT)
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
	onglets(p, { { false, "Tâches du jour", "h_quete" }, { true, "Carrière", "h_trophee" }, { "talents", i.carriere.libres > 0 and "Talents (" .. i.carriere.libres .. ")" or "Talents", "force" } }, carriere, function(v)
		carriere = v
		ouvrir("quetes")
	end)
	if carriere then
		local dessous = cadre(p, { Position = UDim2.fromOffset(0, -46), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
		if carriere == true then
			pageCarriere(dessous, i.carriere)
		else
			pageTalents(dessous, i)
		end
		return
	end
	for k, q in i.quetes do
		local fini = q.fait >= q.but
		local f = cadre(p, { Size = UDim2.fromOffset(840, 76), Position = UDim2.fromOffset(0, 16 + (k - 1) * 84), BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.18 })
		f.Name = "Tache" .. k -- le guide montre la première
		arrondir(f, 12, 1, P.TRAIT)
		arrondir(cadre(f, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = P.FOND }), 8, 0)
		icone(f, fini and "h_coche" or q.icone, 32, UDim2.fromOffset(38, 38), nil, fini and P.VERT or P.TEXTE, P.FOND)
		UI.graver(gauche(texte(f, q.texte, UDim2.fromOffset(470, 28), UDim2.fromOffset(82, 11), 23, q.pris and P.DOUX or P.TEXTE)))
		local compte = texte(f, q.fait .. " / " .. q.but, UDim2.fromOffset(100, 24), UDim2.fromOffset(540, 14), 20, P.DOUX)
		compte.TextXAlignment = Enum.TextXAlignment.Right
		local _, fond = UI.jauge(f, UDim2.fromOffset(82, 50), UDim2.fromOffset(558, 8), q.fait / q.but, P.VERT)
		fond.BackgroundColor3 = P.FOND
		if q.pris then
			gauche(texte(f, "Encaissée", UDim2.fromOffset(130, 28), UDim2.fromOffset(690, 24), 22, P.VERT))
		elseif fini then
			local b = bouton(f, "Prendre +" .. q.pieces, UI.V.VERT, UDim2.fromOffset(160, 48), UDim2.fromOffset(666, 14), function()
				action:FireServer("prendre", k)
				UI.son(93529351909119, 0.8)
				task.wait(0.35)
				rafraichir("quetes")
			end)
			b.ZIndex = 3
		else
			local n = UI.graver(texte(f, "+" .. q.pieces, UDim2.fromOffset(80, 34), UDim2.fromOffset(684, 21), 27, P.AMBRE), 2)
			n.TextXAlignment = Enum.TextXAlignment.Right
			UI.icone(f, "piece", 34, UDim2.fromOffset(792, 38))
		end
	end
	local reste = 86400 - os.time() % 86400
	gauche(texte(p, i.charge and "Nouvelle liste dans " .. reste // 3600 .. " h " .. reste // 60 % 60 or "Ta sauvegarde se charge…", UDim2.fromOffset(280, 26), UDim2.fromOffset(4, 457), 20, P.DOUX, UI.CORPS))
	if not i.change then
		local b, mot = bouton(p, "Changer la liste   " .. CONFIG.NouvelleListe, UI.V.BLEU, UDim2.fromOffset(260, 50), UDim2.fromOffset(580, 446), function()
			action:FireServer("liste")
			task.wait(0.35)
			rafraichir("quetes")
		end)
		mot.Position += UDim2.fromOffset(-16, 0)
		UI.icone(b, "piece", 26, UDim2.new(1, -40, 0.5, -2))
	end
end, "h_quete" }

---------------------------------------------------------------- La roue du hall : cette page ne s'ouvre que devant elle

local tours, ecranRoue, rapide, aide_ = { 0, 0, 0 }, nil, false, false -- où chaque anneau s'est arrêté, en degrés ; la roue dessinée à l'écran ; « tour rapide » ; les explications, ouvertes par « ? »
pages.roue = { "", function(p)
	local i = demander()
	if not i then
		return
	end
	-- La roue, au milieu de l'écran, sans fenêtre : chaque anneau est une vue 3D et ses étiquettes, qu'on fait tourner d'un bloc
	local D, R = 544, 226 -- le côté de la vue, le rayon des parts
	local cx, cy = 560, 214
	UI.hante(UI.graver(texte(p, "La roue", UDim2.fromOffset(500, 54), UDim2.fromOffset(cx - 250, cy - 346), 44), 2))
	texte(p, "Un tour gratuit par heure. Rien ne s'achète ici.", UDim2.fromOffset(500, 22), UDim2.fromOffset(cx - 250, cy - 298), 16, P.DOUX, UI.CORPS)
	local roue = cadre(p, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy), Size = UDim2.fromOffset(D, D), BackgroundTransparency = 1 })
	local vus = { cadres = {} }
	local recul = CFrame.new(0, 0, D / 2 / R / math.tan(math.rad(2)))
	for a, anneau in CONFIG.monterRoue(CFrame.new(), 1) do
		local lots = CONFIG.Roue.anneaux[a] or {}
		local f = cadre(roue, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = -(tours[a] or 0), ZIndex = a })
		local vue = cadre(f, { Classe = "ViewportFrame", Name = "Anneau_" .. a, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Ambient = Color3.fromRGB(176, 166, 170), LightColor = Color3.fromRGB(255, 236, 206), LightDirection = Vector3.new(-0.3, -0.5, -1) })
		local cam = Instance.new("Camera") -- de très loin et très serré : presque sans perspective, les étiquettes tombent juste
		cam.FieldOfView, cam.CFrame, cam.Parent, vue.CurrentCamera = 4, recul, vue, cam
		anneau.Parent = vue
		for k, lot in lots do
			local part = cadre(f, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = (k - 1) * 360 / #lots, ZIndex = 2 })
			local r = R * ({ 0.86, 0.53, 0 })[a]
			if lot.suivant then -- deux chevrons vers le centre : on passe à l'anneau d'après
				for _, y in { 0, 13 } do
					for _, x in { -1, 1 } do
						cadre(part, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x * 9, 0.5, -r + y - 16), Size = UDim2.fromOffset(24, 7), BackgroundColor3 = Color3.fromRGB(70, 40, 10), Rotation = x * -34 })
					end
				end
			elseif a < 3 then
				local g = a == 1 and 40 or 32
				if not (lot.pieces and UI.image(part, lot.pieces > 10 and "pile2" or "pile1", UDim2.fromOffset(g + 12, g + 12), UDim2.new(0.5, 0, 0.5, -r - 16), Vector2.new(0.5, 0.5))) then
					UI.icone(part, lot.dessin, g, UDim2.new(0.5, 0, 0.5, -r - 16))
				end
			end
			if a < 3 then
				local l = a == 1 and 136 or 108
				local mot = UI.graver(texte(part, lot.nom, UDim2.fromOffset(l, 22), UDim2.new(0.5, -l / 2, 0.5, -r + 12), a == 1 and 17 or 15), 1.2)
			end
		end
		vus.cadres[a] = f
	end
	-- Au centre, la bête elle-même
	UI.image(vus.cadres[3], "tete_cerf", UDim2.fromOffset(R * 0.6, R * 0.6), UDim2.new(0.5, 0, 0.5, -R * 0.03), Vector2.new(0.5, 0.5)).ZIndex = 3
	local gros = UI.graver(texte(vus.cadres[3], "Gros lot", UDim2.fromOffset(150, 30), UDim2.new(0.5, -75, 0.5, R * 0.17), 26), 2)
	gros.ZIndex = 5
	ecranRoue = vus

	-- Dessous, le bouton ; à gauche, le tour rapide ; à droite, « ? » et la clé d'un salon vocal
	local part = 1
	for a = 1, 2 do
		local n = 0
		for _, q in CONFIG.Roue.anneaux[a] do
			n += q.suivant and 1 or 0
		end
		part *= #CONFIG.Roue.anneaux[a] / n
	end
	local reste, n = i.roue.reste or 0, i.roue.tours
	if n > 0 then
		local b, mot
		b, mot = bouton(p, "Tourner (" .. n .. ")", UI.V.VERT, UDim2.fromOffset(260, 66), UDim2.fromOffset(cx - 130, cy + 262), function()
			if b:GetAttribute("Lance") then
				return
			end
			b:SetAttribute("Lance", true)
			mot.Text = "Elle tourne…"
			action:FireServer("tourner")
			task.delay(2, function() -- le serveur a refusé (trop loin, quelqu'un la fait déjà tourner) : le bouton revient
				if b.Parent and not vus.lancee then
					b:SetAttribute("Lance", nil)
					mot.Text = "Tourner (" .. n .. ")"
				end
			end)
		end)
	else
		local f = carte(p, UDim2.fromOffset(300, 56), UDim2.fromOffset(cx - 150, cy + 266), nil, 5)
		texte(f, "Prochain tour dans " .. math.max(1, math.ceil(reste / 60)) .. " min", UDim2.fromOffset(280, 28), UDim2.fromOffset(10, 14), 22)
	end
	local case = cadre(p, { Classe = "TextButton", AutoButtonColor = false, Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(cx - 520, cy + 272), Size = UDim2.fromOffset(200, 44) })
	UI.graver(texte(case, "Tour rapide", UDim2.fromOffset(130, 30), UDim2.fromOffset(0, 7), 24), 1)
	local boite = cadre(case, { Position = UDim2.fromOffset(142, 7), Size = UDim2.fromOffset(30, 30), BackgroundColor3 = P.FOND })
	arrondir(boite, 3, 1.5, P.DOUX)
	local coche = cadre(boite, { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = P.AMBRE, Visible = rapide })
	case.Activated:Connect(function()
		rapide = not rapide
		coche.Visible = rapide
		UI.son(88442833509532, 0.4)
	end)
	local dit = carte(p, UDim2.fromOffset(250, 190), UDim2.fromOffset(cx + 330, cy - 200), nil, 5)
	dit.Visible = aide_
	for _, q in { { "Au centre : un article épique que tu n'as pas encore, environ un tour sur " .. math.round(part), 14, 70 }, { "Dans un anneau, toutes les parts ont la même chance. L'or fait tourner l'anneau suivant", 92, 84 } } do
		local t = gauche(petit(dit, q[1], UDim2.fromOffset(222, q[3]), UDim2.fromOffset(14, q[2]), 17, P.TEXTE))
		t.TextYAlignment = Enum.TextYAlignment.Top
	end
	bouton(p, "?", UI.V.BLEU, UDim2.fromOffset(48, 48), UDim2.fromOffset(cx + 330, cy - 262), function()
		aide_ = not aide_
		dit.Visible = aide_
	end)
	local cles = i.roue.cles
	if cles > 0 then
		local bas = carte(p, UDim2.fromOffset(250, 150), UDim2.fromOffset(cx + 330, cy + 160), nil, 5)
		local mot = gauche(petit(bas, cles > 1 and "Un salon privé où tout le monde a la voix. Il te reste " .. cles .. " clés" or "Un salon privé où tout le monde a la voix. Il te reste 1 clé", UDim2.fromOffset(222, 66), UDim2.fromOffset(14, 12), 17, P.TEXTE))
		mot.TextYAlignment = Enum.TextYAlignment.Top
		bouton(bas, "Ouvrir le salon", UI.V.VERT, UDim2.fromOffset(222, 46), UDim2.fromOffset(14, 90), function()
			action:FireServer("vocal")
		end)
	end
	if CONFIG.Groupe > 0 then
		local a = i.possede.combi_sarcelle
		local bas = carte(p, UDim2.fromOffset(200, 150), UDim2.fromOffset(cx - 520, cy + 120), nil, 5)
		gauche(texte(bas, "La tenue du groupe", UDim2.fromOffset(180, 26), UDim2.fromOffset(12, 10), 21))
		petit(bas, "Offerte à tous les membres de notre groupe Roblox", UDim2.fromOffset(176, 48), UDim2.fromOffset(12, 38), 16, P.DOUX)
		bouton(bas, a and "À toi" or "Prendre", a and UI.V.GRIS or UI.V.VERT, UDim2.fromOffset(176, 44), UDim2.fromOffset(12, 94), function()
			if not a then
				action:FireServer("groupe")
				task.wait(0.8)
				rafraichir("roue")
			end
		end)
	end
end, nil, 1160 }
-- Elle tourne pour tous ceux qui sont là ; seul celui qui l'a lancée voit son lot. `arrets` : la part où chaque anneau s'arrête ; `article` : ce que donne un « article ».
effet.OnClientEvent:Connect(function(nom, arrets, qui, article)
	if nom ~= "roue" then
		return
	end
	local moi = qui == joueur.UserId
	local decor = workspace:FindFirstChild("Decor")
	local roue = decor and decor:FindFirstChild("Roue", true)
	if moi and ecranRoue then
		ecranRoue.lancee = true
	end
	local lot
	for a, k in arrets do
		local lots = CONFIG.Roue.anneaux[a]
		lot = lots[k]
		local pas, duree = 360 / #lots, CONFIG.Roue.duree * (moi and rapide and 0.3 or 1) * (lots[2] and 1 or 0.4)
		local ecran, anneau = moi and ecranRoue or nil, roue and roue:FindFirstChild("Anneau" .. a)
		local base = anneau and anneau.PrimaryPart and roue.PrimaryPart and roue.PrimaryPart.CFrame * CFrame.new(0, 0, roue.PrimaryPart.CFrame:PointToObjectSpace(anneau.PrimaryPart.Position).Z)
		local places = {} -- repartir chaque fois de la même place : des milliers de petites rotations bout à bout déformeraient l'anneau
		for _, x in base and anneau:GetDescendants() or {} do
			if x:IsA("BasePart") then
				places[x] = anneau.PrimaryPart.CFrame:ToObjectSpace(x.CFrame)
			end
		end
		local depart = tours[a] % 360
		local arrivee = depart + 360 * (lots[2] and 5 or 1) + ((k - 1) * pas + (lots[2] and (math.random() - 0.5) * pas * 0.7 or 0) - depart) % 360
		local debut, cran, bat = os.clock(), depart // pas, 0
		repeat
			local u = math.min((os.clock() - debut) / duree, 1)
			tours[a] = depart + (arrivee - depart) * (1 - (1 - u) ^ 3)
			local tour = base and base * CFrame.Angles(0, 0, math.rad(tours[a]))
			for x, place in places do
				x.CFrame = tour * place
			end
			if (tours[a] + pas / 2) // pas ~= cran then -- l'aiguille claque à chaque part
				cran, bat = (tours[a] + pas / 2) // pas, 1
				UI.son(88442833509532, 0.3, 0.9 + u * 0.3)
			end
			if ecran and ecran.cadres[a].Parent then
				ecran.cadres[a].Rotation = -tours[a]
				bat *= 0.8
				ecran.cadres[4].Rotation = bat * -1.6
			end
			task.wait()
		until u >= 1
		if lot.suivant then
			UI.son(93529351909119, 0.5, 1.3)
			task.wait(duree * 0.08)
		end
	end
	if moi and lot then
		local a = article and Catalogue.ParId[article]
		local nomLot = a and a.nom or lot.article and "60 pièces" or lot.nom
		UI.feter(hub, nomLot, { "Offert par la roue" }, function(f)
			UI.icone(f, a and "cadeau" or lot.article and "piece" or lot.dessin, 170, UDim2.fromScale(0.5, 0.5))
		end)
		task.wait(2.4)
		if ouverte == "roue" then
			rafraichir("roue")
		elseif lot.encore then
			ouvrir("roue")
		end
	end
end)

---------------------------------------------------------------- Réglages

local function appliquer()
	UI.parler(joueur:GetAttribute("Langue") or reglages.langue)
	UI.musique.Volume, UI.effets.Volume, UI.secousses, UI.details = reglages.musique, reglages.effets, reglages.secousses, reglages.details
	UI.bascule, UI.champ = reglages.bascule, math.clamp(reglages.champ, -8, 12)
	UI.eclaircir(math.clamp(reglages.clarte, -1, 2))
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
			{ "Luminosité", { { -1, "Sombre" }, { 0, "Normale" }, { 1, "Claire" }, { 2, "Très claire" } }, "clarte" },
			{ "Taille de l'affichage", { { 1, "Normal" }, { 1.2, "Grande" } }, "taille" },
			{ "Secousses et flashs", { { true, "Oui" }, { false, "Doux" } }, "secousses" },
			{ "Détails d'ambiance", OUI, "details" }, -- « Non » : pour un appareil qui rame
			{ "Langue", { { "fr", "Français" }, { "en", "English" } }, "langue" },
		} do
			choix(p, 12 + k * 43, d[1], d[2], d[3] == "langue" and UI.langue or reglages[d[3]], function(v)
				regler(d[3], v)
				rafraichir("reglages")
			end)
		end
	else
		local TOUCHES = {
			"Voleur", "Maj : courir    Espace x2 : plonger", "Clic : lancer    E : agir", 
			"Chasseur", "Clic : frapper    E : ouvrir, fouiller", "Le toucher suffit à le prendre", "Toutes les 45 s, tu vois où ils étaient", "M : menu et pause    V : parler",
		}
		for k, t in TOUCHES do
			local colonne, ligne = (k - 1) // 5, (k - 1) % 5
			gauche(petit(p, t, UDim2.fromOffset(410, ligne == 0 and 32 or 28), UDim2.fromOffset(4 + colonne * 424, 70 + ligne * 54), ligne == 0 and 30 or 22, ligne == 0 and P.AMBRE or P.TEXTE))
		end
		petit(p, "Manette : stick gauche enfoncé pour courir, R2 pour lancer ou frapper, X pour agir.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 370), 20, P.DOUX)
	end
	for k, d in { { "Tutoriel", "tuto" }, { "Chat vocal", "vocal" }, { "Admin", "admin" }, { "Codes", "codes" } } do
		if (d[2] ~= "codes" or joueur:GetAttribute("Codes") and not joueur:GetAttribute("EnPartie")) and (d[2] ~= "admin" or joueur:GetAttribute("Admin")) then
			bouton(p, d[1], C.CUIR, UDim2.fromOffset(160, 46), UDim2.fromOffset(2 + (k - 1) * 169, 456), function()
				if d[2] == "tuto" then -- seulement au hall : il en montre l'écran
					UI.guider()
				else
					ouvrir(d[2])
				end
			end)
		end
	end
end, "h_rouage" }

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
			compte.Text = tableau:GetAttribute("EnManche") and ("%d pièces    %d:%02d"):format(tableau:GetAttribute("Argent") or 0, r // 60, r % 60) or (tableau:GetAttribute("File") or 0) .. " en file"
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
		if joueur:GetAttribute("Version") then -- la version choisie était celle de l'ancien lieu
			action:FireServer("admin", { "version", "hasard" })
			task.wait(0.2) -- le serveur ne prend qu'un ordre toutes les 0,15 s
		end
		action:FireServer("vote", { "Lieu", joueur:GetAttribute("Lieu") ~= v and v }) -- un second clic rend le hasard
		task.delay(0.35, rafraichir, "admin")
	end)
	-- La version du lieu : bureaux, piscines ou hôtel, par exemple. Pour une seule partie.
	local versions = {}
	for id, q in CONFIG.Plans do
		if q.lieu == joueur:GetAttribute("Lieu") then
			table.insert(versions, { id, q.court })
		end
	end
	table.sort(versions, function(a, b)
		return a[1] < b[1]
	end)
	if #versions > 0 then
		table.insert(versions, 1, { "hasard", "Au hasard" })
		UI.choix(p, versions, joueur:GetAttribute("Version") or "hasard", UDim2.fromOffset(412, 38), UDim2.fromOffset(424, 278), function(v)
			action:FireServer("admin", { "version", v })
			task.delay(0.35, rafraichir, "admin")
		end)
	else
		gauche(texte(p, "Choisis d'abord un lieu pour choisir sa version", UDim2.fromOffset(412, 20), UDim2.fromOffset(426, 286), 16, P.DOUX, UI.CORPS))
	end
	UI.choix(p, ordonner(CONFIG.Difficultes), joueur:GetAttribute("Difficulte") or "normal", UDim2.fromOffset(412, 42), UDim2.fromOffset(424, 322), function(v)
		action:FireServer("vote", { "Difficulte", v })
		task.delay(0.35, rafraichir, "admin")
	end)
	grille("Toi, en partie", 424, 372, 412, 2, {
		{ "dieu", "Invincible", nil, joueur:GetAttribute("Dieu") }, { "butin", "Aller au butin", jeSuis }, { "chasseur", "Aller au chasseur", jeSuis },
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
---------------------------------------------------------------- Colonne de boutons, file, ouverture au clavier et à la manette

function basculerPage(page)
	if page == "robux" then
		rayonOuvert.boutique = "pieces"
		ouvrir("boutique")
	elseif ouverte == page then
		fermer()
	else
		ouvrir(page)
	end
end
-- L'écran du hall, d'après les références du créateur (étape 135) : le vote tout en haut, le temps énorme dessous ; en bas, la boutique entre l'inventaire et les tâches, ta chance d'être le chasseur à gauche, l'invitation à droite. Pas de cadre autour : le décor reste visible.
-- Chaque touche est écrite dans son coin, au clavier seulement.
local groupes = {}
local function groupe(ancre, position, taille, doigt, ailleurs) -- doigt, ailleurs : son échelle et sa place au téléphone
	local g, e = cadre(pied, { AnchorPoint = ancre, Position = position, Size = taille, BackgroundTransparency = 1 }), Instance.new("UIScale")
	e.Parent = g
	table.insert(groupes, { e, doigt, g, position, ailleurs or position })
	return g
end
local function capuchon(b, lettre)
	UI.touche(b, lettre, UDim2.new(1, -18, 0.5, -2))
end
local function pastille(parent, mot, dessin, lettre, taille, position, surClic, couleur) -- le dessin au-dessus du mot, ou à côté si le bouton est bas
	local haute = taille.Y.Offset > 60
	couleur = couleur or UI.V.GRIS
	local b, tranche = UI.relief(cadre(parent, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = taille, Position = position or UDim2.new() }), couleur, haute and 16 or 11)
	if dessin then
		icone(b, dessin, haute and 32 or 22, haute and UDim2.new(0.5, 0, 0, 27) or UDim2.new(0, mot == "" and taille.X.Offset / 2 or 26, 0.5, -tranche / 2), nil, C.BLANC, couleur)
	end
	local x = haute and 6 or dessin and 46 or 8
	local t = texte(b, mot, UDim2.new(1, -x - (haute and 6 or lettre and 32 or 8), 0, 24), haute and UDim2.new(0, 6, 1, -32) or UDim2.new(0, x, 0.5, -12 - tranche / 2), haute and 19 or 18)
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
local bas = groupe(Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -16), UDim2.fromOffset(700, 62), 1.3, UDim2.new(0.5, 0, 1, -6))
local dock = panneau(bas, UDim2.fromScale(1, 1), UDim2.new()) -- une seule barre fine, de verre fumé
-- Une fine trame de losanges, à peine visible : dessinée, sans image envoyée. Chacun tient dans le bouton, parce qu'un cadre tourné n'est jamais coupé par son parent.
local function losanges(f)
	for x = 0, math.floor((f.Size.X.Offset - 12) / 13) - 1 do
		for y = 0, 1 do
			local q = cadre(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 12 + x * 13 + 1, 0.5, y * 13 - 6), Size = UDim2.fromOffset(9, 9), Rotation = 45, BackgroundTransparency = 1, ZIndex = 0 })
			arrondir(q, 0, 1, P.TEXTE)
			q.UIStroke.Transparency = 0.91
		end
	end
end
local function carteDock(page, mot, lettre, dessin, x, surClic) -- une case de la barre : le dessin, le mot, sa touche au bout
	local b = cadre(dock, { Classe = "TextButton", Name = "Dock_" .. page, AutoButtonColor = false, Text = "", Position = UDim2.fromOffset(x + 8, 8), Size = UDim2.fromOffset(165, 46), BackgroundColor3 = C.BLANC, BackgroundTransparency = 0.22 })
	arrondir(b, 12, 1, P.TRAIT)
	UI.degrade(b, P.CARTE:Lerp(C.BLANC, 0.09), P.CARTE:Lerp(P.NOIR, 0.35)) -- un peu plus clair en haut
	losanges(b)
	local vue = icone(b, dessin, 25, UDim2.fromOffset(27, 23), nil, P.TEXTE, P.CARTE)
	local t = UI.haut(gauche(UI.graver(texte(b, mot, UDim2.fromOffset(88, 22), UDim2.fromOffset(50, 12), 18), 1.2)))
	t.ZIndex = 3
	local cle = UI.touche(b, lettre, UDim2.new(1, -8, 0.5, 0), Vector2.new(1, 0.5), 17) -- ancrée au bout de sa case, et discrète
	cle.BackgroundColor3, cle.UIStroke.Color, cle.UIStroke.Thickness, cle.TextLabel.TextColor3 = P.FOND, P.TRAIT, 1, P.DOUX
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			b.UIStroke.Color, b.UIStroke.Thickness = oui and P.CHOIX or P.TRAIT, oui and 1.5 or 1
			UI.dessiner(vue, dessin, nil, oui and P.CHOIX or P.TEXTE, P.CARTE)
		end)
	end
	b.Activated:Connect(function()
		UI.son(88442833509532, 0.5)
		if surClic then
			surClic()
		else
			basculerPage(page)
		end
	end)
	return b
end
carteDock("inventaire", "Inventaire", "I", "h_perso", 0)
carteDock("boutique", "Boutique", "G", "h_boutique", 173)
carteDock("quetes", "Tâches", "T", "h_quete", 346)
carteDock("emotes", "Émotes", "B", "danse", 519, function()
	UI.roue(true)
end)
-- Pendant une partie, de quoi la regarder. Sinon, rien à presser : la partie part toute seule.
local regarder, regarderMot = pastille(dock, "Regarder", "oeil", "L", UDim2.fromOffset(210, 42), UDim2.fromOffset(245, -52), function()
	joueur:SetAttribute("Regarde", true) -- la caméra est dans le script Client
end)
UI.haut(regarderMot)

-- En bas à gauche : la vraie chance d'être tiré au sort comme chasseur, calculée par le serveur. Un clic : ton rôle et la difficulté.
local coin = groupe(Vector2.new(0, 1), UDim2.new(0, 24, 1, -16), UDim2.fromOffset(242, 72), 1.55, UDim2.fromOffset(16, 238))
panneau(coin, UDim2.fromScale(1, 1), UDim2.new()).ZIndex = 0
UI.image(coin, "tete_creature", UDim2.fromOffset(50, 50), UDim2.fromOffset(38, 36))
local chanceMot = gauche(UI.graver(texte(coin, "", UDim2.fromOffset(160, 27), UDim2.fromOffset(72, 5), 26), 2.5))
local chanceSous = UI.haut(gauche(UI.graver(texte(coin, "", UDim2.fromOffset(160, 18), UDim2.fromOffset(72, 32), 16))))
niveauTexte = gauche(texte(coin, "", UDim2.fromOffset(160, 15), UDim2.fromOffset(72, 52), 13, P.DOUX, UI.CORPS))
majPieces()
cadre(coin, { Classe = "TextButton", Name = "Role", Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2 }).Activated:Connect(function()
	UI.son(88442833509532, 0.5)
	basculerPage("raton")
end)

-- Tout en haut, au milieu : où l'on va, et dans combien de temps.
local vote = groupe(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 0), UDim2.fromOffset(642, 296), 1.1, UDim2.new(0.5, 0, 0, 0))
local cadran = cadre(vote, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 18), Size = UDim2.fromOffset(200, 44), BackgroundTransparency = 1 }) -- le temps, sans plaque : de gros chiffres blancs cernés de noir ; il bat sur place
local voteTemps = UI.graver(texte(cadran, "", UDim2.fromScale(1, 1), UDim2.new(), 46), 4)
voteTemps.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
local cadranMot = UI.haut(UI.graver(texte(vote, "Vote pour la carte", UDim2.fromOffset(300, 16), UDim2.new(0.5, -150, 0, 40), 15, P.TEXTE), 2))
local voteMot = UI.haut(UI.graver(texte(vote, "", UDim2.fromOffset(400, 20), UDim2.new(0.5, -200, 0, 280), 17)))
local pouls = Instance.new("UIScale")
pouls.Parent = cadran

-- Trois lieux sur une ligne, une voix chacun. Pendant une partie, ce qu'il en reste et de quoi la regarder.
local lieux = {}
for k, d in ordonner(CONFIG.Lieux) do -- une vraie vue de chaque lieu (outils/photos_lieux.py), son nom dessous, ses voix dans le coin
	local place = UDim2.fromOffset((k - 1) * 218, 59)
	local b = cadre(vote, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(206, 216), Position = place, BackgroundColor3 = P.CARTE, BackgroundTransparency = 0.22 })
	arrondir(b, 14, 1, P.TRAIT)
	local vue = cadre(b, { Classe = "ImageLabel", Name = "Img_lieu_" .. d[1], Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(192, 170), BackgroundColor3 = CIEL[d[1]][2], Image = CONFIG.Photos[d[1]] > 0 and "rbxassetid://" .. CONFIG.Photos[d[1]] or "", ScaleType = Enum.ScaleType.Crop })
	arrondir(vue, 12, 0)
	local nom = UI.haut(UI.graver(texte(b, d[2], UDim2.new(1, -12, 0, 27), UDim2.new(0, 6, 1, -36), 22), 1.2))
	local cachet = cadre(b, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -13, 0, 13), Size = UDim2.fromOffset(58, 24), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.12, Visible = false, ZIndex = 3 })
	arrondir(cachet, 6, 1, P.TRAIT)
	local mot = texte(cachet, "", UDim2.new(1, -6, 0, 17), UDim2.fromOffset(3, 3), 13, P.TEXTE, Font.new("rbxasset://fonts/families/RobotoMono.json", Enum.FontWeight.Bold)) -- IBM Plex Mono n'existe pas chez Roblox
	mot.ZIndex = 4
	b.Activated:Connect(function()
		UI.son(88442833509532, 0.5)
		action:FireServer("vote", { "Lieu", joueur:GetAttribute("Lieu") ~= d[1] and d[1] }) -- un second clic retire sa voix
	end)
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			local choisi_ = oui or joueur:GetAttribute("Lieu") == d[1]
			b.UIStroke.Color, b.UIStroke.Thickness = choisi_ and P.CHOIX or P.TRAIT, choisi_ and 1.5 or 1
		end)
	end
	lieux[d[1]] = { b, nom, mot, cachet }
end
local reprise = cadre(vote, { Size = UDim2.fromOffset(642, 110), BackgroundTransparency = 1, Visible = false })
local repriseTemps = UI.graver(texte(reprise, "", UDim2.fromOffset(642, 54), UDim2.fromOffset(0, 0), 50), 3)
UI.haut(UI.graver(texte(reprise, "Partie en cours", UDim2.fromOffset(642, 20), UDim2.fromOffset(0, 56), 17)))
local repriseMot = UI.graver(texte(reprise, "", UDim2.fromOffset(642, 20), UDim2.fromOffset(0, 80), 17))
repriseMot.TextColor3 = P.ROUGE

-- À droite, sous la bourse : une rangée d'icônes dans un seul cadre ; leur mot vient quand on passe dessus.
local cote = groupe(Vector2.new(1, 0), UDim2.new(1, -24, 0, 76), UDim2.fromOffset(280, 74), 1.55, UDim2.new(1, -16, 0, 84)) -- tout ce qui est secondaire est ici, nulle part ailleurs
panneau(cote, UDim2.fromOffset(280, 46), UDim2.new())
local coteMot = UI.graver(texte(cote, "", UDim2.fromOffset(280, 17), UDim2.fromOffset(0, 51), 15))
coteMot.TextXAlignment = Enum.TextXAlignment.Right
local function outil(k, mot, dessin, surClic, couleur)
	couleur = couleur or UI.V.GRIS
	local b = UI.relief(cadre(cote, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(34, 32), Position = UDim2.fromOffset(9 + (k - 1) * 38, 7) }), couleur, 8)
	if dessin then
		icone(b, dessin, 20, UDim2.new(0.5, 0, 0.5, -1), nil, C.BLANC, couleur)
	end
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		b[signal]:Connect(function()
			coteMot.Text = oui and (type(mot) == "function" and mot() or mot) or ""
		end)
	end
	b.Activated:Connect(surClic)
	return b
end
outil(2, "Inviter un ami", "h_amis", function()
	if not UI.inviter() then
		UI.son(9118027586, 0.3)
	end
end)
local revoir = outil(1, "Revoir le guide", nil, function()
	UI.guider()
end)
revoir.Name = "RevoirGuide"
UI.graver(texte(revoir, "?", UDim2.fromScale(1, 0.72), UDim2.fromScale(0, 0.1), 26))
outil(5, "Paramètres", "h_rouage", function()
	basculerPage("reglages")
end)
local sortir = 0
outil(7, function()
	return os.clock() < sortir and "Encore un clic pour quitter" or "Quitter le jeu"
end, "h_porte", function() -- deux clics : on ne quitte pas le jeu par erreur
	if os.clock() < sortir then
		joueur:Kick(UI.langue == "en" and UI.traduire("À bientôt !") or "À bientôt !")
		return
	end
	sortir = os.clock() + 3
	coteMot.Text = "Encore un clic pour quitter"
end)
local voixBouton = outil(3, "Chat vocal", "h_micro", function() -- point vert : on t'entend ; gris : coupé ou absent
	basculerPage("vocal")
end)
local voixPoint = cadre(voixBouton, { Position = UDim2.new(1, -11, 0, 5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = P.DOUX })
arrondir(voixPoint, 3, 0)
local afk = outil(4, function()
	return joueur:GetAttribute("EnFile") and "Passer mon tour" or "Reprendre"
end, nil, function()
	action:FireServer("file", joueur:GetAttribute("EnFile") ~= true)
end)
local afkTraits = {}
for k, x in { -4, 4 } do
	afkTraits[k] = cadre(afk, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, -2), Size = UDim2.fromOffset(5, 17), BackgroundColor3 = P.TEXTE })
	arrondir(afkTraits[k], 2, 0)
end

-- Le passe VIP, en bas à droite : son seul avantage, écrit en clair. Seulement s'il est en vente, et tant qu'on ne l'a pas.
-- Le journal, en bas à gauche : qui arrive, qui part, qui est prêt. Quatre lignes, et elles s'effacent.
local journal = cadre(pied, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 28, 1, -116), Size = UDim2.fromOffset(246, 84), BackgroundTransparency = 1 })
local lignes = {}
local function noter(mot_)
	for _, t in lignes do
		t.Position -= UDim2.fromOffset(0, 21)
	end
	local t = gauche(texte(journal, mot_, UDim2.fromOffset(246, 16), UDim2.fromOffset(0, 66), 14, P.DOUX, UI.CORPS))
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
local vip = carte(pied, UDim2.fromOffset(300, 78), UDim2.new(1, -24, 1, -170), Vector2.new(1, 1))
icone(vip, "couronne", 34, UDim2.fromOffset(36, 39), nil, P.AMBRE)
gauche(texte(vip, CONFIG.Passes.vip.nom, UDim2.fromOffset(120, 24), UDim2.fromOffset(66, 14), 19))
gauche(texte(vip, CONFIG.Passes.vip.effet, UDim2.fromOffset(150, 30), UDim2.fromOffset(66, 38), 14, P.DOUX, UI.CORPS)).TextWrapped = true
bouton(vip, "Voir", UI.V.JAUNE, UDim2.fromOffset(68, 40), UDim2.fromOffset(218, 19), function()
	basculerPage("robux")
end)

local battu -- la dernière seconde qui a fait battre le compte à rebours
local function majHall()
	local enCours, depart, joue = tableau:GetAttribute("EnManche") == true, tableau:GetAttribute("Depart"), joueur:GetAttribute("EnFile") == true or UI.guide == true -- pendant le guide, on n'est pas encore inscrit : l'écran montre déjà ce qu'il dira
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
		q[1].UIStroke.Color, q[1].UIStroke.Thickness = mien == id and P.CHOIX or P.TRAIT, mien == id and 1.5 or 1
		q[3].Text = not seul and n .. " voix" or mien == id and "Choisi" or "" -- le compte est toujours là, même à zéro
		q[3].TextColor3 = mien == id and P.AMBRE or P.TEXTE
		q[4].Visible = q[3].Text ~= ""
	end
	local reste, libres = tableau:GetAttribute("Reste") or 0, tableau:GetAttribute("Libres") or 0
	reprise.Visible, repriseTemps.Text, repriseMot.Text = enCours, string.format("%d:%02d", reste // 60, reste % 60), libres .. (libres > 1 and " survivants" or " survivant")
	voteTemps.Text = not enCours and joue and depart and string.format("0:%02d", depart) or ""
	cadran.Visible = voteTemps.Text ~= ""
	cadranMot.Visible = cadran.Visible
	local presse = depart ~= nil and depart <= 5 -- les cinq dernières secondes : il bat
	if not enCours and joue and presse and depart ~= battu then
		pouls.Scale = 1.1
		animer(pouls, 0.8, { Scale = 1 }, Enum.EasingStyle.Sine)
	end
	battu = depart
	voteMot.Text = not joue and "En pause : tu ne pars pas" or not (depart or UI.guide) and "On attend du monde" or "" -- le temps sous trois lieux se comprend sans phrase
	regarder.Visible = enCours
	voteMot.Visible = not enCours
	resteFenetre.Text = not enCours and joue and depart and "Départ dans " .. string.format("0:%02d", depart) or ""
	for _, x in afkTraits do
		x.BackgroundColor3 = joue and P.TEXTE or P.AMBRE
	end
	local chasse = joueur:GetAttribute("Preference") == "cerf"
	local part = seul and (chasse and 100 or 0) or joue and joueur:GetAttribute("Chance") or 0
	chanceMot.Text, chanceSous.Text = seul and (chasse and "Chasseur" or "Voleur") or part .. " %", seul and "Ton rôle" or "Chance d'être chasseur"
	chanceMot.TextColor3 = P.ROUGE
end
for _, a in { "EnManche", "Depart", "Reste", "Libres", "Statut" } do
	tableau:GetAttributeChangedSignal(a):Connect(majHall)
end
for _, a in { "EnFile", "Chance", "Preference" } do
	joueur:GetAttributeChangedSignal(a):Connect(majHall)
end
local function suivreHall(j)
	for _, a in { "Lieu", "EnFile" } do
		j:GetAttributeChangedSignal(a):Connect(majHall)
	end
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

---------------------------------------------------------------- Récompense du jour, à côté de la pause

outil(6, "Cadeau du jour", "cadeau", function()
	basculerPage("cadeaux")
end)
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
function majTactile()
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	-- Au doigt, tout grandit, d'autant plus que l'écran est allongé : un téléphone récent a de la place sur les côtés, une tablette non.
	local v = workspace.CurrentCamera.ViewportSize - GuiService:GetGuiInset()
	local large = v.X / hub:FindFirstChildOfClass("UIScale").Scale
	local allonge = math.clamp((large - 1280) / 600, 0, 1)
	local function doigt(max)
		return 1.05 + (max - 1.05) * allonge
	end
	for _, q in groupes do
		q[1].Scale, q[3].Position = tactile and doigt(q[2]) or 1, tactile and q[5] or q[4]
	end
	echelleFiche.Scale = tactile and doigt(1.55) or 1
	bandeau.Position = tactile and UDim2.fromOffset(16, 6) or UDim2.fromOffset(24, 14)
	argent.UIScale.Scale = tactile and doigt(1.4) or 1
	argent.Position = tactile and UDim2.new(1, -14, 0, 8) or UDim2.new(1, -24, 0, 14)
	journal.Visible = not tactile
	-- Au doigt, la fenêtre prend toute la hauteur : ses boutons grandissent d'autant.
	local e = hub:FindFirstChildOfClass("UIScale").Scale
	local marge = GuiService:GetGuiInset().Y / e -- le vote monte dans la bande des icônes de Roblox : son milieu est libre
	vote.Position = UDim2.new(0.5, 0, 0, 8 - marge)
	echelleFenetre.Scale = tactile and math.max(1, math.min((v.Y - 12) / 650, (v.X - 24) / (fenetre.Size.X.Offset + 60)) / e) or math.min(1, v.X / e / (fenetre.Size.X.Offset + 80))
	fenetre.Position = UDim2.new(0.5, 0, 0.5, tactile and 8 or 12)
	if fenetre.Visible then -- la bourse s'écarte de la croix : on ne ferme plus en visant ses pièces
		local croix = (fenetre.Size.X.Offset / 2 - 14) * echelleFenetre.Scale
		if tactile then -- à droite de la fenêtre s'il y a la place, sinon plus petite
			local place = large / 2 - croix - 52 * echelleFenetre.Scale - 34
			argent.UIScale.Scale = math.clamp(place / 190, 0.6, argent.UIScale.Scale)
		else
			argent.Position = UDim2.new(0.5, croix - 36, 0, 16)
		end
	end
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
-- Une touche écrite à l'écran doit marcher à coup sûr. Avec `faire`, elle arrive par deux chemins, l'action de Roblox et la touche brute, que rien ne peut avaler ; le premier arrivé compte.
local touche
do
	local brutes = {}
	touche = function(nom, faire, ...)
		local a, derniere, par = Instance.new("InputAction"), -1, nil
		a.Name = nom
		local function agir(chemin)
			if (chemin == par or os.clock() - derniere > 0.15) and not UserInputService:GetFocusedTextBox() then
				derniere, par = os.clock(), chemin
				faire()
			end
		end
		for _, k in { ... } do
			local lien = Instance.new("InputBinding")
			lien.KeyCode, lien.Parent = k, a
			brutes[k] = faire and agir
		end
		if faire then
			a.Pressed:Connect(function()
				agir("action")
			end)
		end
		a.Parent = contexte
		return a
	end
	UserInputService.InputBegan:Connect(function(i)
		local bavarde = game:GetService("TextChatService"):FindFirstChildOfClass("ChatInputBarConfiguration")
		if brutes[i.KeyCode] and not (bavarde and bavarde.IsFocused) then -- écrire dans le chat n'est pas appuyer
			brutes[i.KeyCode]("touche")
		end
	end)
end

---------------------------------------------------------------- Pause : la partie continue derrière

local pause = cadre(hub, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.12, Visible = false })
local centre = cadre(pause, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1000, 560), BackgroundTransparency = 1 })
local logo = UI.texte(centre, "THE HOST", UDim2.fromOffset(560, 80), UDim2.fromOffset(60, 80), 60, P.TEXTE, UI.MACHINE)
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

touche("Menu", function()
	if ouverte then
		fermer()
	elseif joueur:GetAttribute("EnPartie") then
		mettrePause(not pause.Visible)
	else
		ouvrir("raton")
	end
end, K.M, K.ButtonSelect)
for lettre, page in { I = "inventaire", G = "boutique", T = "quetes", P = "raton" } do -- au hall seulement : en partie, `ouvrir` refuse
	touche("Page" .. lettre, function()
		if accueil.Visible then
			basculerPage(page)
		end
	end, K[lettre])
end
for n, code in { K.One, K.Two, K.Three, K.Four, K.Five, K.Six, K.Seven } do
	touche("Onglet" .. n, function()
		if ouverte and choixOnglet then
			choixOnglet(n)
		end
	end, code)
end
touche("Regarder", function()
	local oui = joueur:GetAttribute("Regarde") == true
	if oui or accueil.Visible and tableau:GetAttribute("EnManche") then
		joueur:SetAttribute("Regarde", not oui or nil)
	end
end, K.L, K.ButtonL1)
local voix = touche("Parler", nil, K.V, K.ButtonR3)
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

task.spawn(function() -- sa propre fonction : le script frôle les 200 variables
	local ecranRoue = UI.ecran("Roue", 6)
	UI.adapter(ecranRoue, 0.6)
	local voile = cadre(ecranRoue, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.8, Visible = false })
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
	-- Un grand disque gris translucide coupé en six parts ; dans chacune, une silhouette blanche dans sa pose, et son nom dessous. La part visée s'éclaire.
	local PARTS, RAYON, CREUX, PAS = 6, 261, 74, 3
	local parts = {}
	for k = 1, PARTS do
		parts[k] = { traits = {} }
	end
	for y = -RAYON, RAYON - 1, PAS do -- ligne par ligne : chaque part y a un ou deux segments
		local m, depart, avant = y + PAS / 2, nil, nil
		for x = -RAYON, RAYON + 2, 2 do
			local d, part = math.sqrt(x * x + m * m), nil
			if d < RAYON and d > CREUX then
				local a = (math.atan2(x, -m) + math.pi / PARTS) % (2 * math.pi) / (2 * math.pi / PARTS)
				local bord = math.min(a % 1, 1 - a % 1) * 2 * math.pi / PARTS * d
				part = bord > 3 and math.floor(a) % PARTS + 1 or nil -- un jour de six pixels entre deux parts
			end
			if part ~= avant then
				if avant then
					table.insert(parts[avant].traits, cadre(disque, { Position = UDim2.new(0.5, depart, 0.5, y), Size = UDim2.fromOffset(x - depart, PAS), BackgroundColor3 = Color3.fromRGB(56, 58, 64), BackgroundTransparency = 0.26 }))
				end
				depart, avant = x, part
			end
		end
	end
	-- Une silhouette épaisse, comme nos voleurs : angles en degrés, 0 vers le bas, positif vers la droite de l'écran. { bras gauche, avant-bras, bras droit, avant-bras, jambe gauche, jambe droite, penché }
	local POSTURES = {
		danse = { -120, -170, 60, 130, -18, 14, 6 }, emote_salut = { -14, -8, 150, 172, -6, 6, 0 }, emote_rire = { -50, 40, 50, -40, -8, 8, 16 }, emote_hourra = { -155, -170, 155, 170, -14, 14, 0 }, emote_montre = { -16, -10, 92, 92, -10, 12, 0 },
		emote_triste = { -20, 150, 20, -150, -4, 4, -12 }, emote_tremousse = { -70, -140, 70, 10, -24, 6, 10 }, emote_encourager = { -40, 20, 130, 175, -16, 16, -4 }, emote_groove = { -60, 10, 110, 60, -4, 26, -10 }, emote_shuffle = { 40, 120, -40, -110, -34, 30, 8 },
		emote_robot = { -90, -180, 90, 0, -6, 6, 0 }, emote_reverence = { -70, -80, 40, -60, -20, 6, 34 }, emote_tornade = { -92, -92, 92, 92, 0, 30, 0 }, emote_salto = { -160, -170, 160, 170, -50, 50, 150 }, emote_guitare = { -40, 60, 70, -70, -26, 22, -8 },
		emote_levitation = { -60, -70, 60, 70, -70, 70, 0 }, emote_billets = { -130, -110, 130, 110, -10, 10, 0 }, emote_lune = { -30, 10, 30, 60, -30, 4, -12 }, emote_plongeon = { -170, -178, 170, 178, -12, 12, 62 }, emote_dodo = { -10, -4, 10, 4, -3, 3, 20 }, emote_chef = { -110, -160, 100, 150, -8, 8, 0 },
		ici = { -14, -8, 140, 100, -8, 8, 0 }, danger = { -140, -165, 100, 100, -20, 16, -6 }, aide = { -150, -165, 150, 165, -6, 6, 0 }, chut = { -14, -8, 60, -160, -5, 5, 8 },
	}
	local function silhouette(parent, id)
		local q, f = POSTURES[id] or POSTURES.danse, cadre(parent, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -14), Size = UDim2.fromOffset(90, 100), BackgroundTransparency = 1 })
		local function membre(x, y, angle, long, large) -- un trait arrondi de (x, y), dans la direction donnée ; rend son bout
			local a = math.rad(angle)
			local bx, by = x + math.sin(a) * long, y + math.cos(a) * long
			local t = cadre(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((x + bx) / 2, (y + by) / 2), Size = UDim2.fromOffset(large, long + large), Rotation = -angle, BackgroundColor3 = Color3.new(1, 1, 1) })
			arrondir(t, large / 2, 0)
			return bx, by
		end
		local pench = q[7]
		local dx, dy = math.sin(math.rad(pench)), -math.cos(math.rad(pench)) -- du bassin vers la tête
		local bas, haut_ = Vector2.new(45, 58), Vector2.new(45 + dx * 24, 58 + dy * 24)
		membre(bas.X, bas.Y, 180 - pench, 24, 27)
		membre(haut_.X + dx * 13, haut_.Y + dy * 13, 180 - pench, 5, 20)
		for n = 0, 1 do
			local s = n * 2 - 1
			local x, y = membre(haut_.X + s * 11, haut_.Y - 2, q[1 + n * 2] + 0, 15, 11)
			membre(x, y, q[2 + n * 2], 13, 9)
			x, y = membre(bas.X + s * 7, bas.Y + 4, q[5 + n], 17, 13)
			membre(x, y, q[5 + n] * 0.4, 14, 11)
		end
		return f
	end
	local contenus = {}
	local function eclairer(k, oui)
		for _, x in parts[k].traits do
			x.BackgroundColor3, x.BackgroundTransparency = oui and Color3.fromRGB(104, 112, 130) or Color3.fromRGB(56, 58, 64), oui and 0.1 or 0.26
		end
	end
	function dessinerRoue()
		survol = nil
		for _, x in contenus do
			x:Destroy()
		end
		table.clear(contenus)
		local liste = { { "danse", "Danse" } }
		for _, a in Catalogue.Articles do
			if a.slot == "emote" and possede[a.id] then
				table.insert(liste, a.id == equipee and 1 or #liste + 1, { a.id, a.nom })
			end
		end
		for _, s in CONFIG.Signaux do
			table.insert(liste, { s.id, s.texte })
		end
		local pages = math.ceil(#liste / PARTS)
		page = page % pages
		for k = 1, PARTS do
			eclairer(k, false)
			local e, a = liste[page * PARTS + k], (k - 1) * 2 * math.pi / PARTS
			if e then
				local b = cadre(disque, { Classe = "TextButton", Name = e[1], Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * 170, 0.5, -math.cos(a) * 170), Size = UDim2.fromOffset(150, 150), ZIndex = 2 })
				silhouette(b, e[1])
				local t = UI.haut(UI.graver(texte(b, e[2], UDim2.fromOffset(144, 30), UDim2.new(0.5, -72, 0.5, 40), 15, P.TEXTE), 2))
				t.TextWrapped = true
				for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
					b[signal]:Connect(function()
						survol = oui and e[1] or survol == e[1] and nil or survol
						eclairer(k, oui)
					end)
				end
				b.Activated:Connect(function()
					lancer(e[1])
				end)
				table.insert(contenus, b)
			end
		end
		if pages > 1 then -- au centre : la page suivante
			local b = cadre(disque, { Classe = "TextButton", Name = "page", Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(104, 104), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.35, ZIndex = 2 })
			arrondir(b, 52, 1, P.TRAIT)
			UI.graver(texte(b, page + 1 .. " / " .. pages, UDim2.new(1, 0, 0, 26), UDim2.fromOffset(0, 26), 24), 2)
			UI.haut(texte(b, "Suivant", UDim2.new(1, 0, 0, 16), UDim2.fromOffset(0, 56), 14, P.DOUX, UI.CORPS))
			b.Activated:Connect(function()
				lancer("page")
			end)
			table.insert(contenus, b)
		end
	end
	function UI.roue(ouvrir, choisir)
		local vise = survol
		if ouvrir and (ouverte or joueur:GetAttribute("Film")) then
			return
		end
		UI.roueOuverte, voile.Visible = ouvrir, ouvrir
		vote.Visible = not ouvrir -- la roue prend sa place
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
end)

---------------------------------------------------------------- Le guide de la première visite, d'après la planche du créateur : six étapes, le hall dans l'ombre, une seule chose éclairée, une grosse flèche dorée (CONFIG.Guide)

task.spawn(function() -- sa propre fonction : le script frôle les 200 variables
	local ETAPES, camera = CONFIG.Guide, workspace.CurrentCamera
	local BRONZE, OR, FEU = Color3.fromRGB(150, 118, 78), Color3.fromRGB(255, 206, 112), Color3.fromRGB(255, 140, 40)
	local fond, dessus = UI.ecran("GuideVoile", 28), UI.ecran("Guide", 29) -- le voile est en pixels de l'écran, la carte suit l'échelle des menus
	local echelle = UI.adapter(dessus, 0.62)
	local k, lien, depuis, votait, visite = 0, nil, 0, nil, false
	local vuA, vuB, hauteur -- le trou et la carte glissent d'une étape à l'autre
	local pans, halos = {}, {}
	for n = 1, 4 do -- autour du trou : on ne peut cliquer que ce qui est éclairé
		pans[n] = cadre(fond, { Classe = "TextButton", Text = "", AutoButtonColor = false, Selectable = false, BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.38 })
	end
	for n = 0, 4 do -- un liseré net, puis une lueur de braise qui se perd
		local h = cadre(fond, { BackgroundTransparency = 1 })
		arrondir(h, 5, n == 0 and 2 or 3, n == 0 and OR or FEU)
		halos[n] = h
	end
	-- La flèche : des lignes empilées, de la pointe à la queue. Une ombre, un contour, puis l'or, plus clair en haut.
	local fleche = cadre(fond, { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(58, 68), BackgroundTransparency = 1, ZIndex = 5 })
	for c, q in { { FEU, 9, 0.86 }, { FEU, 5, 0.72 }, { Color3.fromRGB(74, 38, 12), 2.5, 0 }, { OR, 0, 0 } } do
		for n = 0, 33 do
			local y = n / 33
			local large = y < 0.6 and y / 0.6 or 0.4 + (y - 0.6) * 0.35
			cadre(fleche, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, y), Size = UDim2.new(large, q[2] * 2, 1 / 33, 1 + q[2] * (n == 0 and 2 or 1)), BackgroundColor3 = c == 4 and Color3.fromRGB(255, 236, 178):Lerp(Color3.fromRGB(226, 142, 44), y) or q[1], BackgroundTransparency = q[3], ZIndex = 4 + c })
		end
	end
	local boite = carte(dessus, UDim2.fromOffset(620, 180), UDim2.new(0.5, 30, 1, -24), Vector2.new(0.5, 1))
	boite.Active, boite.BackgroundColor3 = true, Color3.fromRGB(17, 15, 15)
	boite.UIStroke.Color, boite.UIStroke.Thickness, boite.UIStroke.Transparency = BRONZE, 2, 0
	local filet = cadre(boite, { Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 1, -12), BackgroundTransparency = 1 })
	arrondir(filet, 4, 1, BRONZE)
	filet.UIStroke.Transparency = 0.45
	for x = 0, 1 do
		for y = 0, 1 do -- un losange à chaque coin
			cadre(boite, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, x == 0 and 6 or -6, y, y == 0 and 6 or -6), Size = UDim2.fromOffset(8, 8), Rotation = 45, BackgroundColor3 = BRONZE, ZIndex = 2 })
		end
	end
	local rond_ = cadre(boite, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, -2, 0.46, 0), Size = UDim2.fromOffset(124, 124), BackgroundColor3 = BRONZE, ZIndex = 2 })
	arrondir(rond_, 62, 1, P.TRAIT)
	local tete = cadre(rond_, { Classe = "CanvasGroup", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(114, 114), BackgroundColor3 = Color3.fromRGB(66, 14, 14), ClipsDescendants = true, ZIndex = 3 })
	arrondir(tete, 57, 0)
	UI.degrade(tete, C.BLANC, Color3.fromRGB(70, 60, 60))
	UI.image(tete, "tete_cerf", UDim2.fromScale(1.62, 1.62), UDim2.fromScale(0.5, 0.56), Vector2.new(0.5, 0.5))
	local titre = UI.hante(UI.graver(gauche(texte(boite, "", UDim2.fromOffset(420, 32), UDim2.fromOffset(84, 16), 28)), 1))
	local dit = gauche(petit(boite, "", UDim2.fromOffset(510, 60), UDim2.fromOffset(84, 56), 21, P.TEXTE))
	dit.TextYAlignment, dit.RichText = Enum.TextYAlignment.Top, true
	local compte = texte(boite, "", UDim2.fromOffset(60, 18), UDim2.new(1, -112, 0, 20), 16, P.DOUX, UI.CORPS)
	compte.TextXAlignment = Enum.TextXAlignment.Right
	local aller
	local function finir()
		if not UI.guide then
			return
		end
		UI.guide = false
		k = 0
		fond.Enabled, dessus.Enabled = false, false
		if lien then
			lien:Disconnect()
			lien = nil
		end
		if visite then
			visite = false
			camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
			for _, p in joueur.Character and joueur.Character:GetDescendants() or {} do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = 0
				end
			end
		end
		UI.chut("guide")
		if ouverte then
			fermer()
		end
		bandeau.Visible, cote.Visible, bas.Visible, coin.Visible = true, true, true, true
		majTactile()
		if not reglages.tuto then
			regler("tuto", true)
		end
		majHall()
		majOccupe() -- le serveur l'attendait pour l'inscrire à la prochaine partie
	end
	for n, q in { { "Passer le guide", UDim2.fromOffset(150, 24), UDim2.new(0, 84, 1, -48), 18 }, { "×", UDim2.fromOffset(34, 34), UDim2.new(1, -46, 0, 8), 42 } } do -- deux façons de partir, comme sur la planche
		local b = cadre(boite, { Classe = "TextButton", AutoButtonColor = false, Text = "", BackgroundTransparency = 1, Size = q[2], Position = q[3], ZIndex = 3 })
		local mot_ = texte(b, q[1], UDim2.new(1, 0, 0, 20), UDim2.fromOffset(0, n == 1 and 2 or 4), q[4], P.DOUX, UI.CORPS)
		mot_.TextXAlignment = n == 1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
		b.Activated:Connect(finir)
		for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			b[signal]:Connect(function()
				mot_.TextColor3 = oui and P.TEXTE or P.DOUX
			end)
		end
	end
	local suite, suiteMot = bouton(boite, "Suivant", UI.V.ROUGE, UDim2.fromOffset(180, 42), UDim2.new(1, -200, 1, -58), function()
		aller(k + 1)
	end)
	local function zone(e) -- ce qu'on éclaire : { coin, coin }, en pixels
		if e.cible == "porte" then -- dans la salle : la porte de la maison et les deux statues, vues d'ici
			local a, b = Vector2.new(math.huge, math.huge), Vector2.new(-math.huge, -math.huge)
			for _, x in { -14, 14 } do
				for _, q in { { 0, 131 }, { 14, 118 } } do
					local p = camera:WorldToScreenPoint(Vector3.new(x, q[1], q[2]))
					a, b = Vector2.new(math.min(a.X, p.X), math.min(a.Y, p.Y)), Vector2.new(math.max(b.X, p.X), math.max(b.Y, p.Y))
				end
			end
			return a, b
		end
		local c = ({ vote = vote, bourse = argent, quetes = ouverte and (corps:FindFirstChild("Tache1") or fenetre) or dock:FindFirstChild("Dock_quetes", true) })[e.cible or ""]
		if c and c.AbsoluteSize.X > 0 then
			return c.AbsolutePosition - Vector2.new(8, 8), c.AbsolutePosition + c.AbsoluteSize + Vector2.new(8, 8)
		end
	end
	local lue = false -- la page des tâches a été ouverte pendant l'étape
	local function suivre(dt)
		local e = ETAPES[k]
		if not e then
			return
		end
		lue = lue or ouverte == "quetes"
		if e.cible == "quetes" and lue and not ouverte then -- il a regardé, puis refermé : on continue
			aller(k + 1)
			return
		elseif e.cible == "vote" and not e.doux and joueur:GetAttribute("Lieu") ~= votait then -- il a voté : c'est vu
			votait = joueur:GetAttribute("Lieu")
			if votait then
				task.delay(0.7, function()
					if ETAPES[k] == e then
						aller(k + 1)
					end
				end)
			end
		end
		-- Le hall vu d'en face, toujours le même cadre ; son propre corps ne passe pas devant.
		if visite then
			camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 58.7
			camera.CFrame = CFrame.lookAt(Vector3.new(0, 10, 168), Vector3.new(0, 2, 110))
			for _, p in joueur.Character and joueur.Character:GetDescendants() or {} do
				if p:IsA("BasePart") then
					p.LocalTransparencyModifier = 1
				end
			end
		end
		bandeau.Visible, cote.Visible, journal.Visible, vip.Visible, coin.Visible = false, false, false, false, false
		bas.Visible, argent.Visible = e.cible == "quetes", e.cible == "bourse"
		local v, t, pas = camera.ViewportSize, os.clock(), 1 - math.exp(-(dt or 1) * 12)
		-- La carte est en bas ; elle ne monte que pour laisser voir le menu. La hauteur de l'écran du guide, pas celle de la fenêtre : Roblox garde une bande en haut (58 pixels), et la carte dépassait d'autant.
		local pied_ = (bas.Visible and not ouverte and dock.AbsolutePosition.Y or math.min(dessus.AbsoluteSize.Y, v.Y)) / echelle.Scale - (bas.Visible and not ouverte and 84 or 24)
		if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			pied_ += bas.Visible and not ouverte and 30 or 14
		end
		hauteur = hauteur and hauteur + (pied_ - hauteur) * pas or pied_
		boite.Position = UDim2.new(0.5, 30, 0, hauteur)
		local a, b = zone(e)
		fleche.Visible = a ~= nil
		for n, h in halos do
			h.Visible = a ~= nil and not (e.cible == "porte" and n == 0)
		end
		local m = Vector2.new(v.X / 2, v.Y / 2)
		vuA, vuB = vuA and vuA:Lerp(a or m, pas) or a or m, vuB and vuB:Lerp(b or m, pas) or b or m
		local L = 4000
		for n, q in { { -L, -L, vuA.X, L }, { vuB.X, -L, L, L }, { vuA.X, -L, vuB.X, vuA.Y }, { vuA.X, vuB.Y, vuB.X, L } } do
			pans[n].Position, pans[n].Size = UDim2.fromOffset(q[1], q[2]), UDim2.fromOffset(math.max(q[3] - q[1], 0), math.max(q[4] - q[2], 0))
		end
		if not a then
			return
		end
		local bat = 0.5 + 0.5 * math.sin((t - depuis) * 4)
		for n, h in halos do
			local r = n * 3
			h.Position, h.Size = UDim2.fromOffset(vuA.X - r, vuA.Y - r), UDim2.fromOffset(vuB.X - vuA.X + r * 2, vuB.Y - vuA.Y + r * 2)
			h.UIStroke.Transparency = (n == 0 and 0.2 * bat or 0.4 + n * 0.12 + 0.1 * bat) + (e.doux and (1 - n * 0.15) * 0.3 or 0)
		end
		-- La flèche tape vers la cible : d'en dessous, d'au-dessus si la cible est en bas, ou de biais (`biais`, en degrés).
		local angle = math.rad(e.cible == "quetes" and not ouverte and 180 or e.biais or 0)
		local sens = Vector2.new(math.sin(angle), -math.cos(angle))
		local bout = Vector2.new((vuA.X + vuB.X) / 2, sens.Y > 0 and vuA.Y or vuB.Y)
		if e.biais then
			bout = Vector2.new(e.biais > 0 and vuA.X + 14 or vuB.X - (vuB.X - vuA.X) * 0.3, vuB.Y)
		end
		local recul = (46 + 9 * math.abs(math.sin(t * 4))) * echelle.Scale
		fleche.Size = UDim2.fromOffset(46 * echelle.Scale, 56 * echelle.Scale)
		fleche.Position, fleche.Rotation = UDim2.fromOffset(bout.X - sens.X * recul, bout.Y - sens.Y * recul), math.deg(angle)
	end
	function aller(n)
		local e = ETAPES[n]
		UI.chut("guide")
		if not e or joueur:GetAttribute("EnPartie") then
			finir()
			return
		end
		k, depuis, lue = n, os.clock(), false
		if ouverte then
			fermer()
		end
		votait = joueur:GetAttribute("Lieu")
		titre.Text, compte.Text = e.titre, n .. "/" .. #ETAPES
		local appareil = UserInputService.PreferredInput == Enum.PreferredInput.Touch and 3 or UserInputService.PreferredInput == Enum.PreferredInput.Gamepad and 2 or 1
		local mots, en = e.texte, UI.langue == "en"
		if en then
			mots = UI.traduire(mots)
		end
		dit.Text = mots:gsub("%[(%w+)%]", function(nom) -- une touche, en surbrillance dans la phrase
			local lettre = CONFIG.Touches[nom][appareil]
			return '<mark color="#ECE6DA" transparency="0"><font color="#17140F"> ' .. (en and UI.traduire(lettre) or lettre) .. " </font></mark>"
		end)
		suiteMot.Text = e.bouton or "Suivant"
		UI.son(88442833509532, 0.4)
		task.delay(0.15, function()
			if k == n and UI.guide then
				UI.dire("guide", e.voix)
			end
		end)
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			GuiService.SelectedObject = suite
		end
		suivre()
	end
	function UI.guider(debut)
		if joueur:GetAttribute("EnPartie") or joueur:GetAttribute("Regarde") then
			return
		end
		UI.guide, visite, vuA, vuB, hauteur = true, true, nil, nil, nil
		fermer()
		majOccupe()
		fond.Enabled, dessus.Enabled = true, true
		majHall()
		lien = lien or game:GetService("RunService").RenderStepped:Connect(suivre)
		aller(debut or 1)
	end
	fond.Enabled, dessus.Enabled = false, false
	touche("GuidePasser", finir, K.N)
	joueur:GetAttributeChangedSignal("EnPartie"):Connect(finir)
end)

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
	majMicro()
	majTactile()
	if not reglages.tuto and not joueur:GetAttribute("EnPartie") and not ouverte and not UI.guide then -- première visite
		UI.guider()
	end
end
joueur:GetAttributeChangedSignal("FicheChargee"):Connect(reprendre)
if joueur:GetAttribute("FicheChargee") then
	reprendre()
end

---------------------------------------------------------------- Pour les admins seulement : la version qui tourne, et les dernières erreurs, à photographier

task.spawn(function()
	while not joueur:GetAttribute("Admin") do
		joueur:GetAttributeChangedSignal("Admin"):Wait()
	end
	local gui = UI.ecran("Journal", 98)
	local fond = cadre(gui, { Position = UDim2.new(0, 8, 1, -118), Size = UDim2.fromOffset(620, 110), BackgroundTransparency = 1 })
	local mots = gauche(UI.texte(fond, "", UDim2.fromScale(1, 1), UDim2.new(), 13, P.DOUX, UI.CORPS))
	mots.TextScaled, mots.TextSize, mots.TextWrapped, mots.TextYAlignment, mots.TextTransparency = false, 13, true, Enum.TextYAlignment.Bottom, 0.25
	local journal, version = game:GetService("LogService"), "v" .. CONFIG.Version:match("^%S+")
	local lignes = {}
	local function ecrire(mot, genre)
		if genre == Enum.MessageType.MessageError or genre == Enum.MessageType.MessageWarning then
			mot = mot:sub(1, 170)
			local deja = table.find(lignes, mot)
			if deja or #lignes > 3 then
				table.remove(lignes, deja or 1)
			end
			table.insert(lignes, mot)
		end
		mots.Text = table.concat(lignes, "\n") .. (#lignes > 0 and "\n" or "") .. version
	end
	ecrire("")
	for _, l in journal:GetLogHistory() do
		ecrire(l.message, l.messageType)
	end
	journal.MessageOut:Connect(ecrire)
end)
