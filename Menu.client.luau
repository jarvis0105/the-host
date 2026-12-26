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
-- Le dossier du casse : le papier se lit, le ruban se clique, le surligneur dit ce qui est choisi. Composants dans Interface.
local C, P, cadre, icone, arrondir, animer, bouton, gauche, feuille, filet = UI.C, UI.P, UI.cadre, UI.imprime, UI.arrondir, UI.animer, UI.bouton, UI.gauche, UI.feuille, UI.filet
local function texte(parent, contenu, taille, position, px, couleur, police)
	return UI.texte(parent, contenu, taille, position, px, couleur or P.ENCRE, police)
end
local function barre(parent, x, y, large, haut, part, couleur) -- une jauge tracée au stylo, remplie à l'encre
	local fond = filet(cadre(parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(large, haut), BackgroundTransparency = 1 }))
	return cadre(fond, { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(math.clamp(part, 0, 1), -4 * math.clamp(part, 0, 1), 1, -4), BackgroundColor3 = couleur or P.ENCRE })
end
local function cliche(parent, taille, position, fond) -- une photo : bord blanc, fond sombre
	local f = cadre(parent, { Size = taille, Position = position, BackgroundColor3 = Color3.fromRGB(231, 226, 214) })
	local d = Instance.new("UIStroke")
	d.Color, d.Transparency, d.Parent = P.ENCRE, 0.7, f
	local vue = UI.matiere(f, "photo", { Position = UDim2.fromOffset(8, 8), Size = fond or UDim2.new(1, -16, 1, -16), BackgroundColor3 = Color3.fromRGB(50, 53, 50), BackgroundTransparency = 0, ScaleType = Enum.ScaleType.Crop })
	return f, vue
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

---------------------------------------------------------------- Accueil : argent et niveau, en haut à droite

-- La liste de joueurs de Roblox tomberait pile sur l'argent ; le classement a son bouton.
pcall(game:GetService("StarterGui").SetCoreGuiEnabled, game:GetService("StarterGui"), Enum.CoreGuiType.PlayerList, false)
local accueil = cadre(hub, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local pied = cadre(accueil, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }) -- le bas de l'écran, caché sous une fenêtre ouverte
local total = joueur.leaderstats:WaitForChild("Butin")
local rafraichir, basculerPage

local argent = feuille(accueil, UDim2.fromOffset(196, 46), UDim2.new(1, -216, 0, 14))
icone(argent, "piece", 30, UDim2.fromOffset(26, 23))
local argentTexte = texte(argent, "", UDim2.fromOffset(100, 34), UDim2.fromOffset(48, 7), 29)
bouton(argent, "", C.JAUNE, UDim2.fromOffset(36, 34), UDim2.new(1, -42, 0, 6), function()
	basculerPage("robux")
end, "plus")
-- En haut à gauche : ta fiche de police, ton nom, ton niveau.
local identite = feuille(pied, UDim2.fromOffset(338, 100), UDim2.fromOffset(20, 16))
identite.Rotation = -1
local _, rond = cliche(identite, UDim2.fromOffset(80, 88), UDim2.fromOffset(8, 6), UDim2.new(1, -12, 1, -12))
rond.Position = UDim2.fromOffset(6, 6)
UI.matiere(identite, "trombone", { Position = UDim2.fromOffset(38, -16), Size = UDim2.fromOffset(17, 42), Rotation = 5, ZIndex = 4 })
local function majVisage()
	local ancien = rond:FindFirstChildOfClass("ViewportFrame")
	if ancien then
		ancien:Destroy()
	end
	UI.portrait(rond, UI.PORTRAIT[joueur:GetAttribute("Classe") or "Carry"], UDim2.fromScale(1, 1), nil, 5)
end
joueur:GetAttributeChangedSignal("Classe"):Connect(majVisage)
majVisage()
gauche(texte(identite, joueur.DisplayName, UDim2.fromOffset(226, 32), UDim2.fromOffset(100, 10), 28))
local niveauTexte = gauche(texte(identite, "", UDim2.fromOffset(100, 24), UDim2.fromOffset(100, 43), 21, P.ROUGE, UI.GRAS))
local xpTexte = texte(identite, "", UDim2.fromOffset(122, 22), UDim2.fromOffset(204, 44), 18, P.PASSE, UI.CORPS)
xpTexte.TextXAlignment = Enum.TextXAlignment.Right
local pleinNiveau = barre(identite, 100, 73, 226, 13, 0)
-- Le niveau n'est qu'une lecture du butin total : 100 $, puis 300, 600, 1000…
local function majPieces()
	argentTexte.Text = tostring(pieces.Value):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	local x = total.Value / 50
	local n = math.floor((1 + math.sqrt(1 + 4 * x)) / 2)
	niveauTexte.Text, xpTexte.Text = "Niveau " .. n, total.Value - 50 * n * (n - 1) .. " / " .. 100 * n .. " XP" -- un dollar volé vaut un point
	local part = math.clamp((x - n * (n - 1)) / (2 * n), 0, 1)
	animer(pleinNiveau, 0.4, { Size = UDim2.new(part, -4 * part, 1, -4) })
end
pieces.Changed:Connect(majPieces)
total.Changed:Connect(majPieces)
majPieces()

---------------------------------------------------------------- Fenêtre unique : une page à la fois

-- Une fenêtre ouverte assombrit la place : on ne lit qu'une chose à la fois.
local ombre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.45, Visible = false })
local fenetre = cadre(hub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 24), Size = UDim2.fromOffset(880, 600), BackgroundTransparency = 1, Visible = false, Active = true })
local echelleFenetre = Instance.new("UIScale")
echelleFenetre.Parent = fenetre
-- Une chemise kraft, son onglet qui porte le titre, et la feuille du jour posée dedans.
local KRAFT = Color3.fromRGB(142, 108, 72)
cadre(fenetre, { Position = UDim2.fromOffset(6, 52), Size = UDim2.new(1, 0, 1, -44), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.6, ZIndex = -2 })
local onglet3 = cadre(fenetre, { Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(400, 60), BackgroundColor3 = KRAFT, ZIndex = -1 })
arrondir(onglet3, 10, 0)
UI.matiere(fenetre, "kraft", { Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -44), BackgroundColor3 = KRAFT, BackgroundTransparency = 0, ScaleType = Enum.ScaleType.Crop, ZIndex = -1 })
UI.matiere(fenetre, "papier", { Position = UDim2.fromOffset(9, 55), Size = UDim2.new(1, -18, 1, -64), BackgroundColor3 = P.PAPIER, BackgroundTransparency = 0, ScaleType = Enum.ScaleType.Crop, ZIndex = 0 })
local chantier = cadre(fenetre, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false }) -- la page Admin seulement
UI.ruban(chantier, UDim2.fromOffset(190, 14), UDim2.new(1, -26, 1, 0), Vector2.new(1, 0.5))
local dessinPage = icone(fenetre, "", 32, UDim2.fromOffset(46, 23))
local titrePage = gauche(texte(fenetre, "", UDim2.fromOffset(326, 38), UDim2.fromOffset(76, 6), 33))
local corps = cadre(fenetre, { Position = UDim2.fromOffset(20, 70), Size = UDim2.new(1, -40, 1, -86), BackgroundTransparency = 1 })
local generation = 0 -- une page remplacée n'écrit plus rien
local occupe = false
local function majOccupe() -- seul dans le hall, le départ attend qu'on ait fini de lire : une fenêtre, ou le bilan
	local oui = ouverte ~= nil or joueur:GetAttribute("Bilan") == true
	if oui ~= occupe then
		occupe = oui
		action:FireServer("occupe", oui)
	end
end
joueur:GetAttributeChangedSignal("Bilan"):Connect(majOccupe)
local function fermer()
	ouverte = nil
	generation += 1
	fenetre.Visible, ombre.Visible, pied.Visible = false, false, true
	joueur:SetAttribute("Fenetre", nil) -- lu par le HUD : son bandeau s'efface derrière une fenêtre
	argent.Parent, argent.Position = accueil, UDim2.new(1, -216, 0, 14)
	GuiService.SelectedObject = nil
	majOccupe()
end
local fermeture = bouton(fenetre, "", C.CUIR, UDim2.fromOffset(44, 38), UDim2.new(1, -44, 0, 0), fermer, "croix")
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
	majOccupe()
	vider()
	titrePage.Text, fenetre.Visible, ombre.Visible, pied.Visible = p[1], true, true, false
	joueur:SetAttribute("Fenetre", true)
	chantier.Visible = nom == "admin"
	UI.dessiner(dessinPage, p[3], nil, P.ENCRE, KRAFT)
	if not joueur:GetAttribute("EnPartie") then -- une seule bourse à l'écran : elle suit la fenêtre
		argent.Parent, argent.Position = fenetre, UDim2.new(1, -252, 0, -6)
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
	local s = cadre(parent, { Classe = "ScrollingFrame", Size = taille, Position = position, BackgroundTransparency = 1, ScrollBarThickness = 8, ScrollBarImageColor3 = P.ENCRE, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y })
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
local MARQUEUR = Font.fromEnum(Enum.Font.PermanentMarker) -- écrit à la main au bas des photos, nulle part ailleurs
pages.jouer = { "MA PARTIE", function(p)
	-- Où : quatre photos de repérage. La bonne est surlignée, un trombone dessus.
	local lieux, voulu = ordonner(CONFIG.Lieux), joueur:GetAttribute("Lieu") or "hasard"
	table.insert(lieux, 1, { "hasard", "Au hasard" })
	local retenu
	local voix = {}
	for _, j in Players:GetPlayers() do
		local v = j:GetAttribute("Lieu") or "hasard"
		voix[v] = (voix[v] or 0) + 1
	end
	for k, d in lieux do
		local pris = d[1] == voulu
		local b, vue = cliche(p, UDim2.fromOffset(200, 170), UDim2.fromOffset((k - 1) * 213, 2), UDim2.new(1, -16, 0, 116))
		b.Rotation = ({ -1.2, 0.8, -0.6, 1.1 })[k]
		local ciel = cadre(vue, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BLANC, BackgroundTransparency = 0.15 })
		UI.degrade(ciel, CIEL[d[1]][1], CIEL[d[1]][2])
		UI.objet(vue, { id = "lieu_" .. d[1], animal = Catalogue.Miniatures[d[1]] }, UDim2.fromScale(1, 1), UDim2.new())
		if pris then
			UI.surligner(b, UDim2.fromOffset(180, 36), UDim2.fromOffset(10, 128))
			UI.matiere(b, "trombone", { Position = UDim2.fromOffset(158, -14), Size = UDim2.fromOffset(20, 50), Rotation = 6, ZIndex = 4 })
		end
		texte(b, d[2], UDim2.new(1, -24, 0, 32), UDim2.fromOffset(12, 130), 27, P.ENCRE, MARQUEUR)
		if d[1] ~= "hasard" and voix[d[1]] and #Players:GetPlayers() > 1 then -- qui d'autre le veut
			UI.bande(b, voix[d[1]] .. " voix", 15, UDim2.fromOffset(12, 98), nil, UI.R.JAUNE).ZIndex = 3
		end
		local clic = cadre(b, { Classe = "TextButton", Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 })
		for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			clic[signal]:Connect(function()
				animer(b, 0.12, { BackgroundColor3 = oui and Color3.fromRGB(255, 250, 238) or Color3.fromRGB(231, 226, 214) })
			end)
		end
		clic.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			retenu.Text = "Envoi au serveur…" -- la page se redessine dès qu'il a répondu
			action:FireServer("vote", { "Lieu", d[1] ~= "hasard" and d[1] })
		end)
	end
	-- Qui : les quatre ratons.
	local choisie = joueur:GetAttribute("Classe")
	for id, d in CONFIG.Classes do
		local b = filet(cadre(p, { Classe = "TextButton", AutoButtonColor = false, Text = "", Position = UDim2.fromOffset((d.ordre - 1) * 213, 184), Size = UDim2.fromOffset(200, 96), BackgroundColor3 = P.ENCRE, BackgroundTransparency = 1 }))
		UI.choisir(b, id ~= choisie)
		UI.portrait(b, UI.PORTRAIT[id], UDim2.fromOffset(78, 88), UDim2.fromOffset(2, 4), 6)
		gauche(texte(b, d.titre, UDim2.fromOffset(116, 26), UDim2.fromOffset(80, 8), 23))
		local e = gauche(petit(b, d.effet, UDim2.fromOffset(114, 54), UDim2.fromOffset(80, 36), 19, P.PASSE))
		e.TextYAlignment = Enum.TextYAlignment.Top
		for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			b[signal]:Connect(function()
				animer(b, 0.12, { BackgroundTransparency = oui and 0.9 or 1 })
			end)
		end
		b.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			action:FireServer("classe", id)
		end)
	end
	local difficulte = joueur:GetAttribute("Difficulte") or "normal"
	UI.choix(p, { { "auto", "Peu importe" }, { "raton", "Plutôt raton" }, { "cerf", "Plutôt chasseur" } }, joueur:GetAttribute("Preference") or "auto", UDim2.fromOffset(413, 44), UDim2.fromOffset(0, 292), function(v)
		action:FireServer("preference", v)
	end)
	UI.choix(p, ordonner(CONFIG.Difficultes), difficulte, UDim2.fromOffset(413, 44), UDim2.fromOffset(426, 292), function(v)
		action:FireServer("vote", { "Difficulte", v })
	end)
	local enFile = joueur:GetAttribute("EnFile") == true
	bouton(p, enFile and "Je fais une pause" or "Je joue", enFile and C.CUIR or C.JAUNE, UDim2.fromOffset(413, 78), UDim2.fromOffset(0, 350), function()
		action:FireServer("file", not enFile)
	end, enFile and "croix" or "jouer")
	local gain = CONFIG.Difficultes[difficulte].gains
	local rangs = {}
	for _, j in Players:GetPlayers() do
		if j == joueur or j:GetAttribute("EnFile") then
			table.insert(rangs, j:GetAttribute("Niveau") or 1)
		end
	end
	retenu = gauche(texte(p, voulu == "hasard" and "Aucun choix : ce sera au hasard" or "Ton choix : " .. CONFIG.Lieux[voulu].nom, UDim2.fromOffset(409, 24), UDim2.fromOffset(2, 436), 21))
	gauche(petit(p, (CONFIG.Lieux[voulu] and CONFIG.Lieux[voulu].detail or "Le lieu le plus demandé l'emporte, sinon c'est le hasard.") .. "\nSans joueur chasseur : ordinateur niveau " .. CONFIG.niveauBot(rangs) .. " sur " .. CONFIG.BotCerf.niveau.max .. "." .. (gain ~= 1 and " Pièces x" .. tostring(gain):gsub("%.", ",") .. "." or ""), UDim2.fromOffset(409, 44), UDim2.fromOffset(2, 462), 18, P.PASSE))
	local suite = joueur:GetAttribute("Nuits") or 0
	gauche(petit(p, suite > 0 and "Nuit " .. suite + 1 .. " : pièces +" .. math.round(CONFIG.Nuits.bonus * 100) * math.min(suite, CONFIG.Nuits.max) .. " %, record " .. (joueur:GetAttribute("NuitsRecord") or suite) or "Avec un ami : +" .. CONFIG.BonusAmi * 100 .. " % de pièces.", UDim2.fromOffset(409, 24), UDim2.fromOffset(428, 482), 20, suite > 0 and P.ROUGE or P.PASSE)) -- sa série l'attend
	local prive = filet(cadre(p, { Position = UDim2.fromOffset(426, 350), Size = UDim2.fromOffset(413, 124), BackgroundTransparency = 1 }))
	if tableau:GetAttribute("Prive") then
		texte(prive, "Salon privé", UDim2.fromOffset(380, 24), UDim2.fromOffset(13, 6), 22, P.PASSE)
		texte(prive, tableau:GetAttribute("Code") or "······", UDim2.fromOffset(380, 46), UDim2.fromOffset(13, 30), 46, P.ROUGE)
		bouton(prive, "Retour au public", C.CUIR, UDim2.fromOffset(300, 40), UDim2.fromOffset(53, 80), function()
			action:FireServer("quitterPrive")
		end)
		return
	end
	bouton(prive, "Inviter un ami", C.CUIR, UDim2.fromOffset(190, 48), UDim2.fromOffset(12, 10), function()
		if not UI.inviter() then
			retenu.Text = "Les invitations sont indisponibles ici"
		end
	end)
	bouton(prive, "Créer un salon", C.CUIR, UDim2.fromOffset(187, 48), UDim2.fromOffset(214, 10), function()
		action:FireServer("creerPrive")
	end)
	local saisie = cadre(prive, { Classe = "TextBox", Position = UDim2.fromOffset(12, 66), Size = UDim2.fromOffset(190, 48), BackgroundColor3 = Color3.fromRGB(231, 226, 214), Text = "", PlaceholderText = "Code", PlaceholderColor3 = P.PASSE, TextColor3 = P.ENCRE, FontFace = UI.HUD, TextSize = 28, ClearTextOnFocus = false })
	filet(saisie)
	saisie:GetPropertyChangedSignal("Text"):Connect(function()
		saisie.Text = saisie.Text:upper():gsub("[^%w]", ""):sub(1, 6)
	end)
	bouton(prive, "Rejoindre", C.CUIR, UDim2.fromOffset(187, 48), UDim2.fromOffset(214, 66), function()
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
local ONGLET_ICONE = { skins = "raton", chapeaux = "chapeau", accessoires = "gilet", compagnons = "patte", vehicules = "camion", sacs = "sac", emotes = "danse", effets = "etincelles", animations = "courir", chasseur = "cerf", pratique = "cafe", robux = "couronne" }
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
		local b = cadre(p, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = UDim2.fromOffset(80, haut - 4), Position = UDim2.fromOffset((k - 1) % 2 * 84, (k - 1) // 2 * haut), BackgroundColor3 = P.ENCRE, BackgroundTransparency = 1 })
		if ici then
			UI.surligner(b, UDim2.fromScale(1, 1), UDim2.new())
		end
		icone(b, ONGLET_ICONE[o[1]], haut < 80 and 32 or 38, UDim2.fromScale(0.5, 0.36))
		texte(b, o[2], UDim2.fromOffset(78, 21), UDim2.fromOffset(1, haut - 28), 18, P.ENCRE, ici and UI.GRAS or UI.CORPS)
		for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			b[signal]:Connect(function()
				animer(b, 0.1, { BackgroundTransparency = oui and not ici and 0.9 or 1 })
			end)
		end
		b.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			onglet, rang = o[1], 1
			ouvrir(ouverte)
		end)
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
	local vitrine = cadre(p, { Position = UDim2.fromOffset(174, 0), Size = UDim2.fromOffset(666, 511), BackgroundTransparency = 1 })
	cadre(vitrine, { Position = UDim2.fromOffset(0, 4), Size = UDim2.fromOffset(1, 500), BackgroundColor3 = P.ENCRE, BackgroundTransparency = 0.6 })
	local photo, vue = cliche(vitrine, UDim2.fromOffset(350, 486), UDim2.fromOffset(16, 8), UDim2.new(1, -16, 1, -60)) -- la pièce à conviction : l'article tourne devant la toise
	photo.Rotation = -0.8
	UI.matiere(photo, "trombone", { Position = UDim2.fromOffset(286, -16), Size = UDim2.fromOffset(24, 60), Rotation = -4, ZIndex = 4 })
	local article = cadre(vue, { Position = UDim2.fromOffset(-18, -22), Size = UDim2.fromOffset(370, 470), BackgroundTransparency = 1 })
	local legende = texte(photo, "", UDim2.new(1, -30, 0, 36), UDim2.new(0, 15, 1, -44), 27, P.ENCRE, MARQUEUR)
	local cachet -- la rareté, au tampon sur la photo
	local fiche = cadre(vitrine, { Position = UDim2.fromOffset(384, 0), Size = UDim2.fromOffset(276, 511), BackgroundTransparency = 1 })
	local vignettes = cadre(vitrine, { Position = UDim2.fromOffset(384, onglet == "robux" and 146 or 122), Size = UDim2.fromOffset(282, onglet == "robux" and 194 or 218), BackgroundTransparency = 1, Classe = "ScrollingFrame", ScrollBarThickness = 5, ScrollBarImageColor3 = P.ENCRE, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.Y })
	local function montrer(k)
		rang = math.clamp(k, 1, #fiches)
		local a = fiches[rang]
		article:ClearAllChildren()
		fiche:ClearAllChildren()
		a.dessiner(article)
		for _, v in vignettes:GetChildren() do
			UI.choisir(v, v.Name ~= tostring(rang))
		end
		gauche(texte(fiche, a.nom, UDim2.fromOffset(270, 42), UDim2.fromOffset(0, 8), 34))
		legende.Text = a.etat == "equipe" and "Sur toi" or a.etat == "possede" and "À toi" or "Pièce n° " .. rang
		if cachet then
			cachet:Destroy()
		end
		cachet = a.rarete and UI.tampon(photo, a.rarete[1], 30, UDim2.fromOffset(94, 398), a.rarete[2]:Lerp(C.BLANC, 0.25), -9, 150)
		if cachet then
			cachet.ZIndex = 3
		end
		UI.regle(fiche, 0, 54, 270)
		if type(a.detail) == "table" then -- ce que donne un passe, coché
			for n, avantage in a.detail do
				icone(fiche, "coche", 22, UDim2.fromOffset(11, 48 + n * 30))
				gauche(texte(fiche, avantage, UDim2.fromOffset(238, 26), UDim2.fromOffset(32, 35 + n * 30), 21, P.ENCRE, UI.CORPS))
			end
		else
			gauche(petit(fiche, a.detail, UDim2.fromOffset(270, 56), UDim2.fromOffset(0, 62), 20, P.PASSE)).TextYAlignment = Enum.TextYAlignment.Top
		end
		if a.cout then
			icone(fiche, "piece", 32, UDim2.fromOffset(17, 368))
			gauche(texte(fiche, tostring(a.cout), UDim2.fromOffset(200, 42), UDim2.fromOffset(42, 348), 38))
		end
		local couleur = a.etat == "equipe" and C.MOUSSE or a.etat == "indisponible" and C.ETEINT or C.JAUNE
		bouton(fiche, a.prix, couleur, UDim2.fromOffset(276, 58), UDim2.fromOffset(0, 392), a.surClic)
		if a.essayer then
			bouton(fiche, a.son and "Écouter" or "Essayer", C.CUIR, UDim2.fromOffset(276, 42), UDim2.fromOffset(0, 456), a.essayer)
		end
	end
	local function ranger() -- toutes les vignettes, puis l'article en cours
		vignettes.CanvasSize = UDim2.fromOffset(0, math.ceil(#fiches / 5) * 54) -- cinq par rang, quatre rangs visibles
		for k, a in fiches do
			local v = filet(cadre(vignettes, { Classe = "TextButton", AutoButtonColor = false, Text = "", BackgroundColor3 = Color3.fromRGB(231, 226, 214), BackgroundTransparency = 0.45, Size = UDim2.fromOffset(48, 48), Position = UDim2.fromOffset(2 + (k - 1) % 5 * 54, 2 + (k - 1) // 5 * 54) }))
			v.Activated:Connect(function()
				UI.son(88442833509532, 0.5)
				montrer(k)
			end)
			v.Name = tostring(k)
			if a.vignette[3] then
				UI.objet(v, a.vignette[3], UDim2.fromScale(1, 1), UDim2.new())
			else
				UI.icone(v, a.vignette[1], 34, UDim2.fromScale(0.5, 0.5), nil, a.vignette[2]) -- en couleur : c'est elle qui distingue deux skins
			end
			if a.rarete then -- une pastille de rareté dans le coin
				arrondir(cadre(v, { Position = UDim2.fromOffset(4, 4), Size = UDim2.fromOffset(8, 8), BackgroundColor3 = a.rarete[2] }), 1, 0)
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
					UI.portrait(f, "raton1", UDim2.fromOffset(370, 360), UDim2.fromOffset(0, 100), 7)
				end
				UI.icone(f, vip and "couronne" or nom == "collection" and "h_trophee" or "chapeau", vip and 150 or 200, UDim2.fromOffset(185, vip and 105 or 250)).Rotation = vip and -6 or 0
			end, { vip and "couronne" or nom == "collection" and "h_trophee" or "chapeau" })
		end
		for k, d in i.packs do
			carte(d.nom, d.effet or d.pieces .. " pièces", d.dispo and "Voir le prix" or "Bientôt", not d.dispo and "indisponible", function()
				action:FireServer("pack", k)
			end, function(f)
				UI.icone(f, ROBUX_ICONE[k] or "sac", 200, UDim2.fromOffset(185, 250))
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
			local taille, position = y and UDim2.fromScale(1, 1) or UDim2.fromOffset(370, 450), y and UDim2.new() or UDim2.fromOffset(0, 14)
			if a.slot == "sac" then
				UI.portrait(f, "raton2", taille, position, nil, a, true)
			elseif cerf or a.slot == "pelage" or a.costume then
				UI.portrait(f, a.slot == "arme" and a.id or cerf and "chasseur" or UI.PORTRAIT[joueur:GetAttribute("Classe") or "Carry"], taille, position, nil, a.slot ~= "arme" and a, true)
			elseif a.vehicule or a.animal then
				UI.objet(f, a, taille, position, true)
			else
				UI.icone(f, dessin, y and 150 or 200, y and UDim2.fromScale(0.5, 0.5) or UDim2.fromOffset(185, 235), nil, a.couleur)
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
pages.boutique = { "BOUTIQUE", rayon, "h_boutique" }
pages.inventaire = { "INVENTAIRE", function(p)
	rayon(p, true)
end, "h_sacados" }

---------------------------------------------------------------- Quêtes du jour

local carriere = false -- l'onglet ouvert : quêtes du jour, ou carrière
local function pageCarriere(p, moi)
	local rang, suite = CONFIG.Rangs[moi.rang], CONFIG.Rangs[moi.rang + 1]
	local f = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 104), BackgroundTransparency = 1 })
	UI.matiere(f, "rond", { Position = UDim2.fromOffset(8, 2), Size = UDim2.fromOffset(98, 98), ImageColor3 = P.ROUGE })
	texte(f, tostring(moi.rang), UDim2.fromOffset(84, 58), UDim2.fromOffset(15, 24), 56, P.ROUGE)
	gauche(texte(f, rang.nom, UDim2.fromOffset(400, 42), UDim2.fromOffset(126, 14), 38))
	barre(f, 126, 64, 400, 18, suite and (moi.points - rang.points) / (suite.points - rang.points) or 1)
	gauche(petit(f, suite and "Encore " .. suite.points - moi.points .. " de réputation" or "Dernier rang. Respect.", UDim2.fromOffset(290, 24), UDim2.fromOffset(546, 61), 20, P.PASSE))
	if suite then
		gauche(petit(f, "Ensuite : " .. suite.nom, UDim2.fromOffset(290, 24), UDim2.fromOffset(546, 10), 21, P.ENCRE))
		icone(f, "piece", 20, UDim2.fromOffset(556, 48))
		gauche(texte(f, "+" .. suite.pieces .. (suite.points >= 1000 and (moi.rang + 1) % 2 == 1 and " et un titre" or ""), UDim2.fromOffset(250, 24), UDim2.fromOffset(572, 36), 21, P.ROUGE))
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
		gauche(petit(g, s.texte:format(but), UDim2.fromOffset(340, 22), UDim2.fromOffset(64, 32), 19, P.PASSE))
		for n = 1, 3 do -- trois cases : les paliers gagnés
			local c = filet(cadre(g, { Position = UDim2.fromOffset(328 + n * 20, 12), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = P.ROUGE, BackgroundTransparency = fait >= s.paliers[n] and 0 or 1 }))
			c.UIStroke.Transparency = 0.3
		end
		barre(g, 64, 60, 220, 12, fait / but, fini and P.VERT)
		texte(g, fini and "Terminé" or math.min(fait, but) .. " / " .. but .. "   +" .. CONFIG.PiecesSucces[palier], UDim2.fromOffset(112, 22), UDim2.fromOffset(296, 55), 19, fini and P.VERT or P.ENCRE, UI.GRAS)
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
		local t = gauche(petit(f, detail, UDim2.fromOffset(226, 44), UDim2.fromOffset(72, 36), 19, P.PASSE))
		t.TextYAlignment = Enum.TextYAlignment.Top
		return f
	end
	local tete = cadre(p, { Position = UDim2.fromOffset(0, 58), Size = UDim2.fromOffset(840, 58), BackgroundTransparency = 1 })
	UI.matiere(tete, "rond", { Position = UDim2.fromOffset(8, 2), Size = UDim2.fromOffset(52, 52), ImageColor3 = moi.libres > 0 and P.ROUGE or P.PASSE })
	texte(tete, tostring(moi.libres), UDim2.fromOffset(40, 34), UDim2.fromOffset(14, 13), 32, moi.libres > 0 and P.ROUGE or P.PASSE)
	gauche(texte(tete, moi.libres > 1 and "points à placer" or moi.libres == 1 and "point à placer" or "Prochain point au prochain rang", UDim2.fromOffset(290, 30), UDim2.fromOffset(72, 15), 25))
	gauche(petit(tete, "Un point et des outils viennent avec les rangs. Rien ne s'achète.", UDim2.fromOffset(260, 44), UDim2.fromOffset(376, 8), 19, P.PASSE))
	local place = 0
	for k, t in CONFIG.Talents do
		local n = moi.talents[t.id] or 0
		place += n
		local bilan = table.concat(t.bilan:format(math.round(math.max(n, 1) * t.pas * t.echelle * 10) / 10):split("."), ",")
		local f = ligne(0, k, t.icone, t.nom, t.texte .. " : " .. bilan .. (n == 0 and " par niveau" or ""))
		for x = 1, CONFIG.NiveauxTalent do
			filet(cadre(f, { Position = UDim2.fromOffset(72 + (x - 1) * 62, 78), Size = UDim2.fromOffset(56, 9), BackgroundColor3 = P.ROUGE, BackgroundTransparency = x <= n and 0 or 1 }))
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
pages.quetes = { "TÂCHES", function(p)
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
		local f = cadre(p, { Position = UDim2.fromOffset(0, 62 + (k - 1) * 132), Size = UDim2.fromOffset(840, 126), BackgroundTransparency = 1 })
		UI.regle(f, 0, 0, 838)
		local case = filet(cadre(f, { Position = UDim2.fromOffset(12, 40), Size = UDim2.fromOffset(42, 42), BackgroundTransparency = 1 }), 2)
		case.UIStroke.Transparency = 0.15
		if fini then
			UI.dessiner(UI.icone(f, "", 52, UDim2.fromOffset(36, 56)), "h_coche", nil, P.ROUGE, P.PAPIER)
		end
		icone(f, q.icone, 56, UDim2.fromOffset(110, 61))
		local dit = gauche(texte(f, q.texte, UDim2.fromOffset(500, 40), UDim2.fromOffset(156, 20), 31, fini and P.PASSE or P.ENCRE))
		dit.TextWrapped = false
		barre(f, 156, 74, 400, 20, q.fait / q.but, fini and P.VERT)
		gauche(texte(f, q.fait .. " / " .. q.but, UDim2.fromOffset(110, 30), UDim2.fromOffset(572, 69), 24, P.PASSE, UI.CORPS))
		if fini then
			UI.tampon(f, "Payée", 38, UDim2.fromOffset(748, 60), P.VERT, -8, 146)
		else
			icone(f, "piece", 34, UDim2.fromOffset(706, 60))
			gauche(texte(f, "+" .. q.pieces, UDim2.fromOffset(110, 46), UDim2.fromOffset(730, 40), 40))
		end
	end
	local reste = 86400 - os.time() % 86400
	petit(p, (i.charge and "" or "Ta sauvegarde se charge. ") .. "Payées toutes seules, dès qu'elles sont finies. Trois nouvelles dans " .. reste // 3600 .. " h " .. reste // 60 % 60 .. ".", UDim2.fromOffset(830, 26), UDim2.fromOffset(4, 474), 20, P.PASSE)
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
pages.reglages = { "PARAMÈTRES", function(p)
	UI.choix(p, { { "options", "Réglages" }, { "touches", "Touches" } }, volet, UDim2.fromOffset(400, 44), UDim2.fromOffset(4, 0), function(v)
		volet = v
		rafraichir("reglages")
	end)
	petit(p, "Version " .. CONFIG.Version, UDim2.fromOffset(300, 20), UDim2.fromOffset(532, 12), 18, P.PASSE).TextXAlignment = Enum.TextXAlignment.Right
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
			"Raton", "Maj : courir    Espace x2 : plonger", "Clic : lancer    E : agir", "F : lampe",
			"Chasseur", "Clic : coup de hache    E : capturer, ouvrir", "1 Flair   2 Charge   3 Piège", "4 Cadenas   5 Embuscade", "M : menu et pause    V : parler",
		}
		for k, t in TOUCHES do
			local colonne, ligne = (k - 1) // 5, (k - 1) % 5
			gauche(petit(p, t, UDim2.fromOffset(410, ligne == 0 and 32 or 28), UDim2.fromOffset(4 + colonne * 424, 70 + ligne * 54), ligne == 0 and 30 or 22, ligne == 0 and P.ROUGE or P.ENCRE))
		end
		petit(p, "Manette : stick gauche enfoncé pour courir, R2 pour frapper, Y pour la capacité, croix haut pour la lampe.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 370), 20, P.PASSE)
	end
	for k, d in { { "Comment jouer", "tuto" }, { "Chat vocal", "vocal" }, { "Crédits", "credits" }, { "Admin", "admin" }, { "Codes", "codes" } } do
		if (d[2] ~= "codes" or joueur:GetAttribute("Codes") and not joueur:GetAttribute("EnPartie")) and (d[2] ~= "admin" or joueur:GetAttribute("Admin")) then
			bouton(p, d[1], C.CUIR, UDim2.fromOffset(160, 46), UDim2.fromOffset(2 + (k - 1) * 169, 456), function()
				ouvrir(d[2])
			end)
		end
	end
end, "h_rouage" }

---------------------------------------------------------------- Comment jouer : à la première visite, une seule page et « Jouer » (page 0) ; les six autres sont dans Paramètres

local leconA = 1
pages.tuto = { "COMMENT JOUER", function(p)
	if not reglages.tuto then
		regler("tuto", true)
		leconA = 0
	end
	local lecon, prefere = CONFIG.Tuto[leconA] or CONFIG.Accueil, UserInputService.PreferredInput
	local appareil = prefere == Enum.PreferredInput.Touch and 3 or prefere == Enum.PreferredInput.Gamepad and 2 or 1
	local photo, scene = cliche(p, UDim2.fromOffset(290, 412), UDim2.fromOffset(6, 4), UDim2.new(1, -16, 1, -60))
	photo.Rotation = -1.2
	texte(photo, leconA == 0 and "Premier casse" or leconA .. " / " .. #CONFIG.Tuto, UDim2.fromOffset(250, 36), UDim2.new(0, 20, 1, -46), 28, P.ENCRE, MARQUEUR)
	if lecon[2] == "vehicule" then
		UI.icone(scene, "h_camion", 190, UDim2.fromScale(0.5, 0.5))
	else
		UI.portrait(scene, lecon[2], UDim2.fromScale(1, 1), UDim2.new())
	end
	gauche(texte(p, lecon[1], UDim2.fromOffset(516, 50), UDim2.fromOffset(322, 4), 42))
	for k = 1, 3 do
		local d = lecon[k + 2]
		local ligne = cadre(p, { Size = UDim2.fromOffset(516, 112), Position = UDim2.fromOffset(322, 64 + (k - 1) * 118), BackgroundTransparency = 1 })
		UI.regle(ligne, 0, 0, 516)
		icone(ligne, d[1], 60, UDim2.fromOffset(52, 54))
		gauche(petit(ligne, d[2]:gsub("{(%w+)}", function(nom)
			return CONFIG.Touches[nom][appareil]
		end), UDim2.fromOffset(410, 92), UDim2.fromOffset(104, 11), 27, P.ENCRE))
	end
	local fin, enPartie = leconA == #CONFIG.Tuto, joueur:GetAttribute("EnPartie")
	local function aller(vers)
		leconA = vers
		ouvrir("tuto")
	end
	if leconA == 0 then
		bouton(p, "Jouer", C.JAUNE, UDim2.fromOffset(300, 70), UDim2.fromOffset(536, 418), function()
			leconA = 1
			fermer() -- il joue déjà : tout le hall part ensemble
		end, "jouer")
		bouton(p, "Les règles", C.CUIR, UDim2.fromOffset(180, 58), UDim2.fromOffset(340, 424), function()
			aller(1)
		end)
		return
	end
	bouton(p, fin and (enPartie and "Compris" or "Jouer") or "Suivant", C.JAUNE, UDim2.fromOffset(200, 58), UDim2.fromOffset(636, 428), function()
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
end, "h_patte" }

---------------------------------------------------------------- Administration : visible des administrateurs (Config.Admins), et vérifiée par le serveur à chaque ordre

local cibleAdmin, sur = joueur, false -- `sur` : on a déjà cliqué une fois sur Expulser
local ETATS = { actif = { "libre", C.MOUSSE }, aterre = { "à terre", C.ROUILLE }, choix = { "pris", C.JAUNE }, attrape = { "éliminé", C.ETEINT } }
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
		gauche(texte(p, titre, UDim2.fromOffset(large, 24), UDim2.fromOffset(x, y), 22, P.ROUGE))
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
				b.BackgroundTransparency, b.UIStroke.Transparency = 0.7, 0.8
				for _, t in b:GetDescendants() do
					if t:IsA("TextLabel") then
						t.TextTransparency = 0.45
					end
				end
			end
		end
	end
	-- La partie d'un coup d'œil, tenue à jour tant que la page est ouverte.
	local fiche = filet(cadre(p, { Size = UDim2.fromOffset(832, 60), Position = UDim2.fromOffset(4, 0), BackgroundTransparency = 1 }))
	cadre(fiche, { Position = UDim2.fromOffset(18, 23), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = enManche and P.VERT or P.PASSE })
	local lieu = CONFIG.Lieux[tableau:GetAttribute("Lieu") or ""]
	gauche(texte(fiche, enManche and (lieu and lieu.nom or "Partie") .. ", " .. (CONFIG.Difficultes[tableau:GetAttribute("Diff") or "normal"] or CONFIG.Difficultes.normal).nom or "Pas de partie en cours", UDim2.fromOffset(400, 28), UDim2.fromOffset(46, 6), 25))
	gauche(texte(fiche, #Players:GetPlayers() .. " en ligne, version " .. CONFIG.Version, UDim2.fromOffset(400, 20), UDim2.fromOffset(46, 34), 17, P.PASSE, UI.CORPS))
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
	gauche(texte(p, "Joueurs", UDim2.fromOffset(300, 24), UDim2.fromOffset(4, 72), 22, P.ROUGE))
	local liste = defilant(p, UDim2.fromOffset(404, 178), UDim2.fromOffset(0, 100), UDim2.new(1, -20, 0, 42))
	for _, j in Players:GetPlayers() do
		local b = bouton(liste, "", j == cibleAdmin and C.JAUNE or C.CUIR, UDim2.fromOffset(380, 42), nil, function()
			cibleAdmin, sur = j, false
			rafraichir("admin")
		end)
		local encre = j == cibleAdmin and P.ENCRE or C.OS
		local e = j:GetAttribute("EnPartie") and (j:GetAttribute("Role") == "proprio" and { "chasseur", C.ROUILLE } or ETATS[j:GetAttribute("Statut") or ""]) or { j:GetAttribute("EnFile") and "en file" or "hall", C.CREME }
		gauche(texte(b, j.DisplayName .. (j == joueur and " (toi)" or ""), UDim2.fromOffset(240, 26), UDim2.fromOffset(14, 8), 23, encre, UI.GRAS)).UIStroke.Enabled = false
		local s = texte(b, e[1], UDim2.fromOffset(104, 20), UDim2.fromOffset(262, 11), 19, j == cibleAdmin and P.ENCRE or e[2], UI.CORPS)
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
	gauche(texte(p, "Prochain lieu : ton choix l'emporte", UDim2.fromOffset(412, 24), UDim2.fromOffset(424, 202), 22, P.ROUGE))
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
	local etat = texte(p, "Vérification…", UDim2.fromOffset(830, 36), UDim2.fromOffset(4, 0), 30, P.ROUGE)
	gauche(etat)
	choix(p, 56, "Mon micro", { { "ouvert", "Ouvert" }, { "touche", "Touche V" }, { "muet", "Coupé" } }, reglages.vocal, function(v)
		regler("vocal", v)
		majMicro()
		rafraichir("vocal")
	end)
	gauche(petit(p, "La voix est de proximité : plus on est loin, moins on s'entend. Le chasseur t'entend aussi… Sur manette, garde R3 enfoncé pour parler ; sur téléphone, touche le micro en bas à droite.", UDim2.fromOffset(830, 50), UDim2.fromOffset(4, 114), 20, P.PASSE))
	gauche(texte(p, "Qui a le micro", UDim2.fromOffset(400, 28), UDim2.fromOffset(4, 176), 27))
	local liste = defilant(p, UDim2.new(1, 0, 0, 220), UDim2.fromOffset(0, 210), UDim2.fromOffset(260, 44))
	for _, j in Players:GetPlayers() do
		local f = filet(cadre(liste, { BackgroundTransparency = 1 }), 2)
		local i = icone(f, "micro", 28, UDim2.fromOffset(22, 22))
		gauche(petit(f, j.DisplayName, UDim2.fromOffset(200, 30), UDim2.fromOffset(46, 7), 21, P.ENCRE))
		task.spawn(function()
			while g == generation and j.Parent do
				local m = j:FindFirstChildOfClass("AudioDeviceInput")
				i.Visible = m ~= nil
				f.UIStroke.Color = m and m.Active and not m.Muted and P.VERT or P.ENCRE
				task.wait(0.2)
			end
		end)
	end
	gauche(petit(p, "Pour bloquer ou signaler quelqu'un, passe par le menu de Roblox (Échap).", UDim2.fromOffset(830, 24), UDim2.fromOffset(4, 446), 19, P.PASSE))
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

pages.cadeaux = { "CADEAU DU JOUR", function(p)
	petit(p, "Reviens chaque jour : le cadeau grossit pendant sept jours. Un jour manqué, et on repart au premier.", UDim2.fromOffset(830, 44), UDim2.fromOffset(4, 0), 21, P.PASSE)
	local i = demander()
	if not i then
		return
	end
	local cadeau = CONFIG.CadeauQuotidien
	for k = 1, cadeau.joursMax do
		local pris, ici = k <= i.serie, k == i.serie
		local f = filet(cadre(p, { Position = UDim2.fromOffset((k - 1) * 120 + 2, 70), Size = UDim2.fromOffset(110, 176), BackgroundTransparency = 1 }))
		UI.choisir(f, not ici)
		texte(f, "Jour " .. k, UDim2.new(1, -8, 0, 28), UDim2.fromOffset(4, 8), 25)
		icone(f, "cadeau", 58, UDim2.fromOffset(55, 82))
		texte(f, "$" .. cadeau.base + cadeau.parJour * (k - 1), UDim2.new(1, -8, 0, 34), UDim2.fromOffset(4, 130), 30)
		if pris then
			UI.tampon(f, "Pris", 28, UDim2.fromOffset(55, 84), P.ROUGE, -14, 84)
		end
	end
	petit(p, i.charge and "Cadeau d'aujourd'hui déjà dans ta poche." or "Ta sauvegarde se charge : le cadeau arrive avec elle.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 268), 23, P.ENCRE)
end, "cadeau" }
pages.codes = { "CODES", function(p)
	icone(p, "ticket", 130, UDim2.fromOffset(420, 90))
	petit(p, "Un code ne sert qu'une fois par joueur. On les annonce sur la page du jeu.", UDim2.fromOffset(830, 28), UDim2.fromOffset(4, 176), 21, P.PASSE)
	local saisie = cadre(p, { Classe = "TextBox", Position = UDim2.fromOffset(180, 226), Size = UDim2.fromOffset(300, 62), BackgroundColor3 = Color3.fromRGB(231, 226, 214), Text = "", PlaceholderText = "Ton code", PlaceholderColor3 = P.PASSE, TextColor3 = P.ENCRE, FontFace = UI.HUD, TextSize = 28, ClearTextOnFocus = false })
	filet(saisie)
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
		local f = cadre(liste, { LayoutOrder = k, BackgroundTransparency = 1 })
		if k == 1 then
			UI.surligner(f, UDim2.new(1, 0, 1, 2), UDim2.fromOffset(0, -1))
		end
		texte(f, tostring(k), UDim2.fromOffset(50, 34), UDim2.fromOffset(4, 4), 30, P.ROUGE)
		gauche(petit(f, e.nom, UDim2.fromOffset(480, 30), UDim2.fromOffset(70, 6), 24, P.ENCRE))
		local s = texte(f, "$" .. e.total, UDim2.fromOffset(180, 34), UDim2.new(1, -196, 0, 4), 28)
		s.TextXAlignment = Enum.TextXAlignment.Right
		cadre(f, { Position = UDim2.new(0, 0, 1, 5), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = P.ENCRE, BackgroundTransparency = 0.7 })
	end
end, "podium" }
pages.credits = { "CRÉDITS", function(p)
	for k, d in {
		{ "DON'T WAKE THE DEER", 46, P.ROUGE }, { "Idée et direction : Ryaan4980", 26, P.ENCRE }, { "Code, décors et interface : fabriqués avec Claude", 26, P.ENCRE },
		{ "Sons, musiques et animations : bibliothèque Roblox", 26, P.ENCRE }, { "Voix des chasseurs : synthèse vocale", 26, P.ENCRE }, { "La Créature : d'après « SCP-096 » de Dr Dan, SCP Foundation, licence CC BY-SA 3.0", 20, P.ENCRE }, { "Aucun raton laveur n'a été empaillé pendant le développement.", 20, P.ROUGE }, { "Le cerf, lui, n'a pas voulu répondre à nos questions.", 20, P.ROUGE },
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
-- L'écran du hall. En haut, où l'on va et quand ; en bas, trois étiquettes ; à gauche la partie et la chance d'être le chasseur ; à droite les emotes et les amis.
-- Chaque touche est écrite sur son étiquette, au clavier seulement.
local capuchons, groupes = {}, {}
local function groupe(ancre, position, taille, doigt) -- doigt : son échelle au téléphone
	local g, e = cadre(pied, { AnchorPoint = ancre, Position = position, Size = taille, BackgroundTransparency = 1 }), Instance.new("UIScale")
	e.Parent = g
	table.insert(groupes, { e, doigt, g, position })
	return g
end
local function etiquette(parent, mot, dessin, lettre, taille, position, surClic, couleur)
	local b, t = bouton(parent, mot, couleur or C.CUIR, taille, position, surClic, dessin)
	if lettre then
		t.Size += UDim2.fromOffset(-32, 0)
		local c = cadre(b, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = Color3.fromRGB(231, 226, 214), ZIndex = 3 })
		arrondir(c, 4, 0)
		texte(c, lettre, UDim2.fromScale(1, 1), UDim2.new(), 21, P.ENCRE, UI.GRAS).ZIndex = 4
		table.insert(capuchons, c)
	end
	return b, t
end
local bas = groupe(Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -20), UDim2.fromOffset(704, 56), 1.3)
local neuf
for k, d in { { "Inventaire", "h_sacados", "I", "inventaire" }, { "Boutique", "h_boutique", "G", "boutique" }, { "Tâches", "h_quete", "T", "quetes" } } do
	local b = etiquette(bas, d[1], d[2], d[3], UDim2.fromOffset(({ 246, 226, 208 })[k], 56), UDim2.fromOffset(({ 0, 258, 496 })[k], 0), function()
		if d[4] == "boutique" then
			neuf.Visible = false
		end
		basculerPage(d[4])
	end)
	b.Rotation = ({ -0.6, 0.4, -0.3 })[k] -- collées à la main
	if d[4] == "boutique" then -- jusqu'à la première visite
		neuf = cadre(b, { Position = UDim2.new(0, -5, 0, -5), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = C.SANG })
		arrondir(neuf, 6, 0)
		neuf.ZIndex = 3
	end
end

-- En haut : trois photos, une voix chacun. Pendant une partie, ce qu'il en reste et de quoi la regarder.
local vote = groupe(Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 12), UDim2.fromOffset(536, 190), 1.2)
local _, voteMot = UI.bande(vote, "", 26, UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0), UI.R.NOIR)
local photos = {}
for k, d in ordonner(CONFIG.Lieux) do
	local b, vue = cliche(vote, UDim2.fromOffset(168, 134), UDim2.fromOffset((k - 1) * 184, 52), UDim2.new(1, -16, 0, 88))
	b.Rotation = ({ -1.1, 0.6, 1.2 })[k]
	local ciel = cadre(vue, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.BLANC, BackgroundTransparency = 0.15 })
	UI.degrade(ciel, CIEL[d[1]][1], CIEL[d[1]][2])
	UI.objet(vue, { id = "lieu_" .. d[1], animal = Catalogue.Miniatures[d[1]] }, UDim2.fromScale(1, 1), UDim2.new())
	local fluo = UI.surligner(b, UDim2.fromOffset(150, 28), UDim2.fromOffset(9, 100))
	texte(b, d[2], UDim2.new(1, -20, 0, 27), UDim2.fromOffset(10, 101), 23, P.ENCRE, MARQUEUR)
	local f, mot = UI.bande(b, "1 voix", 16, UDim2.fromOffset(14, 70), nil, UI.R.JAUNE)
	f.ZIndex = 3
	local clic = cadre(b, { Classe = "TextButton", Text = "", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 })
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
		clic[signal]:Connect(function()
			animer(b, 0.12, { BackgroundColor3 = oui and Color3.fromRGB(255, 250, 238) or Color3.fromRGB(231, 226, 214) })
		end)
	end
	clic.Activated:Connect(function()
		UI.son(88442833509532, 0.5)
		action:FireServer("vote", { "Lieu", joueur:GetAttribute("Lieu") ~= d[1] and d[1] }) -- un second clic retire sa voix
	end)
	photos[d[1]] = { b, fluo, f, mot }
end
local regard = etiquette(vote, "Regarder", "oeil", "L", UDim2.fromOffset(236, 52), UDim2.fromOffset(150, 52), function()
	joueur:SetAttribute("Regarde", true) -- la caméra est dans le script Client
end, C.JAUNE)

-- À gauche : la partie (raton, rôle, difficulté, salon privé), et la vraie chance d'être tiré au sort, calculée par le serveur.
local gaucheHall = groupe(Vector2.new(0, 0), UDim2.fromOffset(20, 178), UDim2.fromOffset(240, 230), 1.15)
etiquette(gaucheHall, "Ma partie", "jouer", "P", UDim2.fromOffset(240, 52), UDim2.new(), function()
	basculerPage("jouer")
end)
local chance = feuille(gaucheHall, UDim2.fromOffset(240, 158), UDim2.fromOffset(0, 68))
chance.Rotation = -0.8
icone(chance, "cerf", 40, UDim2.fromOffset(34, 40))
local chanceDit = gauche(petit(chance, "Ta chance d'être le chasseur", UDim2.fromOffset(160, 50), UDim2.fromOffset(66, 14), 20, P.ENCRE))
local chanceMot = texte(chance, "", UDim2.fromOffset(200, 48), UDim2.fromOffset(20, 60), 46, P.ROUGE)
local sur = 0 -- jusqu'à quand un second clic achète
local ticket
for _, a in Catalogue.Articles do
	ticket = a.id == "ticket" and a or ticket
end
local prochainBouton, prochainMot
prochainBouton, prochainMot = bouton(chance, "Être le prochain", C.CUIR, UDim2.fromOffset(212, 38), UDim2.fromOffset(14, 110), function()
	if os.clock() > sur then -- deux clics : le premier dit le prix
		sur = os.clock() + 3
		prochainMot.Text = ticket.prix .. " pièces ?"
		task.delay(3.1, function()
			if os.clock() > sur then
				prochainMot.Text = "Être le prochain"
			end
		end)
	else
		sur = 0
		prochainMot.Text = "Être le prochain"
		action:FireServer("article", "ticket")
	end
end)

-- À droite : les réglages et la pause en haut, les emotes et les amis au milieu.
local coin = groupe(Vector2.new(1, 0), UDim2.new(1, -20, 0, 152), UDim2.fromOffset(196, 48), 1.15)
etiquette(coin, "", "h_rouage", nil, UDim2.fromOffset(48, 48), UDim2.fromOffset(148, 0), function()
	basculerPage("reglages")
end)
local afk, afkMot = etiquette(coin, "Pause", nil, nil, UDim2.fromOffset(136, 48), UDim2.new(), function()
	action:FireServer("file", joueur:GetAttribute("EnFile") ~= true)
end)
local droite = groupe(Vector2.new(1, 0.5), UDim2.new(1, -20, 0.5, 20), UDim2.fromOffset(228, 168), 1.15)
etiquette(droite, "Emotes", "danse", "B", UDim2.fromOffset(228, 50), UDim2.new(), function()
	UI.roue(true)
end)
etiquette(droite, "Inviter", "raton", nil, UDim2.fromOffset(228, 50), UDim2.fromOffset(0, 60), function()
	if not UI.inviter() then
		UI.son(9118027586, 0.3)
	end
end)
local prime = feuille(droite, UDim2.fromOffset(228, 38), UDim2.fromOffset(0, 118))
petit(prime, "Avec un ami : +" .. math.round(CONFIG.BonusAmi * 100) .. " % de pièces", UDim2.fromOffset(212, 26), UDim2.fromOffset(8, 6), 19, P.ENCRE)

-- Le micro, sous la fiche. Point vert : on t'entend ; gris : coupé ou absent.
local voixBouton = bouton(pied, "", C.CUIR, UDim2.fromOffset(44, 40), UDim2.fromOffset(20, 126), function()
	basculerPage("vocal")
end, "micro")
local voixPoint = cadre(voixBouton, { Position = UDim2.new(1, -12, 0, 0), Size = UDim2.fromOffset(12, 12), BackgroundColor3 = C.ETEINT })
arrondir(voixPoint, 6, 0)

-- Le passe VIP, en bas à gauche : son seul avantage, écrit en clair. Seulement s'il est en vente, et tant qu'on ne l'a pas.
local vip = cadre(pied, { Size = UDim2.fromOffset(340, 100), Position = UDim2.new(0, 20, 1, -14), AnchorPoint = Vector2.new(0, 1), BackgroundTransparency = 1 })
UI.matiere(vip, "note", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = P.PAPIER, BackgroundTransparency = CONFIG.Images.note == 0 and 0 or 1, ZIndex = 0 }, Rect.new(24, 24, 616, 120))
icone(vip, "couronne", 56, UDim2.fromOffset(44, 44))
gauche(texte(vip, CONFIG.Passes.vip.nom, UDim2.fromOffset(140, 30), UDim2.fromOffset(86, 10), 27))
gauche(texte(vip, CONFIG.Passes.vip.effet, UDim2.fromOffset(240, 24), UDim2.fromOffset(86, 50), 19, P.PASSE, UI.CORPS))
bouton(vip, "Voir", C.JAUNE, UDim2.fromOffset(84, 32), UDim2.fromOffset(242, 10), function()
	basculerPage("robux")
end)

local function majHall()
	local enCours, depart, joue = tableau:GetAttribute("EnManche") == true, tableau:GetAttribute("Depart"), joueur:GetAttribute("EnFile") == true
	local voix, mien, seul = {}, joueur:GetAttribute("Lieu"), #Players:GetPlayers() == 1
	for _, j in Players:GetPlayers() do
		local v = j:GetAttribute("EnFile") and j:GetAttribute("Lieu")
		if v then
			voix[v] = (voix[v] or 0) + 1
		end
	end
	for id, q in photos do
		local n = voix[id] or 0
		q[1].Visible, q[2].Visible = not enCours, mien == id
		q[4].Text = n > 0 and n .. " voix" or "" -- vide, l'étiquette s'efface
	end
	local reste, libres = tableau:GetAttribute("Reste") or 0, tableau:GetAttribute("Libres") or 0
	voteMot.Text = enCours and string.format("Partie en cours  %d:%02d  %d debout", reste // 60, reste % 60, libres)
		or not joue and "En pause : tu ne pars pas" or depart and "Vote pour le lieu  0:" .. string.format("%02d", depart) or "Vote pour le lieu"
	regard.Visible = enCours
	afkMot.Text = joue and "Pause" or "Je joue"
	UI.teinter(afk, joue and UI.R.NOIR or UI.R.JAUNE)
	chanceDit.Text = seul and "Seul, c'est l'ordinateur qui chasse" or "Ta chance d'être le chasseur"
	chanceMot.Text = seul and "" or (joue and joueur:GetAttribute("Chance") or 0) .. " %"
	prochainBouton.Visible = not seul
	chance.Size = UDim2.fromOffset(240, seul and 78 or 158)
end
for _, a in { "EnManche", "Depart", "Reste", "Libres", "Statut" } do
	tableau:GetAttributeChangedSignal(a):Connect(majHall)
end
for _, a in { "EnFile", "Chance" } do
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
	majHall()
end)
Players.PlayerRemoving:Connect(function()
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
				UI.teinter(p[3], j:GetAttribute("Titre") and UI.R.JAUNE or UI.R.NOIR)
			end
		end
	end
end)

---------------------------------------------------------------- Récompense du jour, sous l'argent

local jour = feuille(pied, UDim2.fromOffset(196, 66), UDim2.new(1, -216, 0, 72))
jour.Rotation = 1.2
icone(jour, "cadeau", 40, UDim2.fromOffset(32, 33))
gauche(texte(jour, "Cadeau du jour", UDim2.fromOffset(128, 24), UDim2.fromOffset(60, 8), 21, P.ENCRE, UI.CORPS))
local jourTemps = gauche(texte(jour, "", UDim2.fromOffset(128, 28), UDim2.fromOffset(60, 32), 26, P.ROUGE))
cadre(jour, { Classe = "TextButton", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }).Activated:Connect(function()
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
	for _, q in groupes do
		q[1].Scale = tactile and q[2] or 1
	end
	for _, c in capuchons do
		c.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	end
	bas.Position = UDim2.new(0.5, 0, 1, tactile and -8 or -20)
	prime.Visible = not tactile -- le bouton de saut est juste dessous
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

local pause = cadre(hub, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(3, 3), BackgroundColor3 = C.NUIT, BackgroundTransparency = 0.14, Visible = false })
local centre = cadre(pause, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1000, 560), BackgroundTransparency = 1 })
local logo = UI.texte(centre, "Don't Wake the Deer", UDim2.fromOffset(560, 70), UDim2.fromOffset(60, 92), 58, C.OS)
gauche(logo)
cadre(centre, { Position = UDim2.fromOffset(60, 168), Size = UDim2.fromOffset(500, 2), BackgroundColor3 = UI.H.ROUGE })
local liste = feuille(centre, UDim2.fromOffset(300, 400), UDim2.fromOffset(660, 92))
liste.Rotation = 1.2
UI.matiere(liste, "trombone", { Position = UDim2.fromOffset(244, -18), Size = UDim2.fromOffset(24, 60), Rotation = 4, ZIndex = 4 })
local gens = cadre(liste, { Position = UDim2.fromOffset(0, 62), Size = UDim2.new(1, 0, 1, -62), BackgroundTransparency = 1 })
gauche(texte(liste, "Joueurs", UDim2.fromOffset(200, 34), UDim2.fromOffset(20, 16), 31))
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
	liste.Size = UDim2.fromOffset(300, 84 + #Players:GetPlayers() * 50)
	for k, j in Players:GetPlayers() do
		local f = cadre(gens, { Position = UDim2.fromOffset(20, (k - 1) * 50), Size = UDim2.new(1, -40, 0, 46), BackgroundTransparency = 1 })
		UI.regle(f, 0, 0, 260)
		icone(f, j:GetAttribute("Role") == "proprio" and "cerf" or "raton", 30, UDim2.fromOffset(16, 24))
		gauche(petit(f, j.DisplayName, UDim2.fromOffset(210, 28), UDim2.fromOffset(42, 10), 23, P.ENCRE))
	end
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService:Select(centre)
	end
end
bouton(centre, "Reprendre", C.JAUNE, UDim2.fromOffset(400, 74), UDim2.fromOffset(60, 200), function()
	mettrePause(false)
end)
bouton(centre, "Paramètres", C.CUIR, UDim2.fromOffset(340, 56), UDim2.fromOffset(60, 290), function()
	mettrePause(false)
	ouvrir("reglages")
end, "reglages")
abandon, abandonTexte = bouton(centre, "Quitter la partie", C.CUIR, UDim2.fromOffset(340, 56), UDim2.fromOffset(60, 356), function()
	if UI.lu(abandonTexte) == "Quitter la partie" then
		abandonTexte.Text = "Sûr ? Ton butin tombe"
	else
		action:FireServer("abandonner")
		mettrePause(false)
	end
end, "croix")
gauche(UI.texte(centre, "La partie continue pendant la pause", UDim2.fromOffset(500, 26), UDim2.fromOffset(60, 428), 22, C.CREME, UI.CORPS))
local contrat = gauche(UI.texte(centre, "", UDim2.fromOffset(560, 28), UDim2.fromOffset(60, 458), 23, C.JAUNE))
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
for lettre, page in { I = "inventaire", G = "boutique", T = "quetes", P = "jouer" } do -- au hall seulement : en partie, `ouvrir` refuse
	touche("Page" .. lettre, K[lettre]).Pressed:Connect(function()
		if accueil.Visible and not UserInputService:GetFocusedTextBox() then
			basculerPage(page)
		end
	end)
end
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
	fermer()
end
joueur:GetAttributeChangedSignal("EnPartie"):Connect(basculer)
joueur:GetAttributeChangedSignal("Regarde"):Connect(basculer)
joueur:GetAttributeChangedSignal("Film"):Connect(basculer)
basculer()
effet.OnClientEvent:Connect(function(nom, page) -- les comptoirs du hall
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
		local b = cadre(disque, { Classe = "TextButton", Name = id, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0.5, y), Size = UDim2.fromOffset(taille, taille), BackgroundColor3 = UI.R.NOIR })
		arrondir(b, taille / 2, 2, couleur)
		UI.dessiner(icone(b, "", taille * 0.4, UDim2.fromScale(0.5, 0.36)), dessin, nil, C.OS, UI.R.NOIR)
		local t = texte(b, nom, UDim2.fromOffset(taille - 16, taille * 0.32), UDim2.new(0.5, -(taille - 16) / 2, 0.58, 0), taille > 100 and 20 or 18, C.OS, UI.CORPS)
		t.TextWrapped = true
		local function eclairer(oui)
			survol = oui and id or survol == id and nil or survol
			b.BackgroundColor3, b.ZIndex = oui and UI.R.ROUGE or UI.R.NOIR, oui and 3 or 1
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
