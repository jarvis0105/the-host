-- Trash Bandits — les deux HUD (StarterPlayer > StarterPlayerScripts, LocalScript nommé « Hud »).
-- Même ossature pour les deux rôles : temps, butin et alerte en haut, l'objectif à droite, les capacités en bas. Ni plan, ni liste de joueurs.
-- Le centre reste libre. L'objectif et les alertes se montrent quand ils changent, puis s'effacent ; le danger, lui, reste sur les bords de l'écran.
-- Pas de plaque ni de personnage : du texte clair et des traits fins, posés sur l'image que ses bords noirs rendent lisible.
-- Tout se lit dans les attributs publiés par le serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UI = require(ReplicatedStorage:WaitForChild("Interface"))
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local FIN = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Medium) -- une seule police en partie, fine et nette
local C, H, cadre, icone, arrondir, animer, gauche = UI.C, UI.H, UI.cadre, UI.icone, UI.arrondir, UI.animer, UI.gauche

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera
local tableau = ReplicatedStorage:WaitForChild("PartieEnCours")
local effet = ReplicatedStorage:WaitForChild("PasChezMoi"):WaitForChild("Effet")
local REBOND, CENTRE = Enum.EasingStyle.Back, Vector2.new(0.5, 0.5)
-- Quatre tailles de texte, une seule marge.
local GEANT, GROS, MOYEN, PETIT, MARGE = 42, 27, 20, 17, 28

local function mot(parent, contenu, taille, position, corps, couleur, ancre)
	local t = UI.texte(parent, contenu, taille, position, corps, couleur or H.OS, FIN)
	t.AnchorPoint, t.UIStroke.Thickness = ancre or Vector2.zero, math.clamp(corps / 14, 1.2, 2.2)
	return t
end
local function groupe(parent, taille, position, ancre)
	return cadre(parent, { Size = taille, Position = position, AnchorPoint = ancre or CENTRE, BackgroundTransparency = 1 })
end
-- Le vocabulaire du HUD : un mot fin, sans plaque. Blanc : une information ; ambre : le butin, un raton pris ; rouge : le danger ; gris : fini.
local BLANC, GRIS = Color3.fromRGB(246, 243, 236), Color3.fromRGB(190, 186, 178)
local function bande(parent, contenu, px, position, ancre, couleur, marge) -- rend le cadre et son texte ; la largeur suit le texte
	ancre, marge = ancre or Vector2.zero, marge or 0
	local f = cadre(parent, { Name = "Mot", Position = position, AnchorPoint = ancre, BackgroundTransparency = 1, AutomaticSize = Enum.AutomaticSize.X })
	local l = cadre(f, { Classe = "TextLabel", BackgroundTransparency = 1, FontFace = FIN, TextSize = px, TextColor3 = couleur or BLANC, AutomaticSize = Enum.AutomaticSize.X, Position = UDim2.fromOffset(marge, 0), Text = contenu })
	l.TextXAlignment = ancre.X == 1 and Enum.TextXAlignment.Right or ancre.X == 0.5 and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	local ombre = Instance.new("UIStroke") -- à peine une ombre : elle suffit devant un mur clair
	ombre.Color, ombre.Thickness, ombre.Transparency, ombre.Parent = H.CHARBON, 1.2, 0.35, l
	local function mesurer()
		local large = math.round(#l.Text:gsub("[\128-\191]", "") * px * 0.47)
		l.Size, f.Size = UDim2.new(0, large, 1, 0), UDim2.fromOffset(large + marge, math.round(px * 1.35))
		f.Visible = l.Text ~= ""
	end
	l:GetPropertyChangedSignal("Text"):Connect(mesurer)
	mesurer()
	return f, l
end
local function teinter(f, couleur)
	f:FindFirstChildOfClass("TextLabel").TextColor3 = couleur
end
local function fondre(f, duree, vers, style, sens) -- efface ou rend un mot
	local l = f:FindFirstChildOfClass("TextLabel")
	animer(l, duree, { TextTransparency = vers }, style, sens)
	animer(l.UIStroke, duree, { Transparency = math.max(vers, 0.35) }, style, sens)
end
-- Un trait épais aux bouts ronds, d'un point à un autre (en pixels dans le parent).
local function trait(parent, x1, y1, x2, y2, epaisseur, couleur)
	local d = Vector2.new(x2 - x1, y2 - y1)
	local f = cadre(parent, { AnchorPoint = CENTRE, Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2), Size = UDim2.fromOffset(d.Magnitude + epaisseur, epaisseur), Rotation = math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = couleur })
	arrondir(f, epaisseur, 0)
	return f
end
local function jauge(parent, largeur, hauteur, position, ancre, couleur)
	local fond = cadre(parent, { AnchorPoint = ancre or CENTRE, Position = position, Size = UDim2.fromOffset(largeur, hauteur), BackgroundColor3 = H.ETEINT })
	arrondir(fond, hauteur, 0)
	local plein = cadre(fond, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = couleur })
	arrondir(plein, hauteur, 0)
	return plein, fond
end
local function bond(objet, de) -- petit rebond quand quelque chose change
	local e = objet:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	e.Parent, e.Scale = objet, de or 1.35
	animer(e, 0.35, { Scale = 1 }, REBOND)
end
local function au(attribut, f) -- appelle f maintenant, puis à chaque changement
	joueur:GetAttributeChangedSignal(attribut):Connect(f)
	f()
end
local function ecranHud(nom)
	local g = UI.ecran(nom, 3)
	UI.adapter(g, 0.72)
	return g
end
local function estCerf()
	return joueur:GetAttribute("Role") == "proprio"
end

---------------------------------------------------------------- Commun : temps, butin, étape, alertes

local commun = ecranHud("Hud")
local nuit = UI.ecran("Voiles", 1, true) -- derrière tout le reste, boutons tactiles compris
local bandes = {}
for y = 0, 1 do
	bandes[y] = UI.voile(nuit, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, y == 0 and 0.17 or 0.08), Visible = false }, y == 0 and 90 or -90, y == 0 and { { 0, 0.55 }, { 0.6, 0.84 }, { 1, 1 } } or { { 0, 0.8 }, { 1, 1 } }) -- juste de quoi lire le temps ; les bords, c'est la vignette (Client) : jamais deux noirs l'un sur l'autre
end
-- En haut au milieu : le temps, et un point par survivant. En bas au milieu : le souffle, une ligne. En haut à droite : la poche.
local haut = groupe(commun, UDim2.fromOffset(300, 112), UDim2.new(0.5, 0, 0, MARGE - 18), Vector2.new(0.5, 0))
local tempsBande, temps = bande(haut, "03:00", 50, UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0))
-- Le temps : de gros chiffres blancs cernés de noir, sans plaque, jamais rouges (demandes du créateur ; version 133, à la place des pixels d'arcade).
temps.TextSize, temps.UIStroke.Thickness, temps.UIStroke.Color, temps.UIStroke.Transparency = 60, 4.5, Color3.new(), 0
temps.FontFace = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
do
	local perdu = 0
	H.heure = temps.Text -- écrite par `compter`, jamais relue sur l'étiquette : les signaux de Roblox arrivent en retard, et l'ancienne heure se réécrivait par-dessus la nouvelle
	function H.reveil(folie) -- `folie` : combien de temps il déraille (une surprise commence)
		perdu = math.max(perdu, os.clock() + (folie or 0))
		local presse = temps.TextColor3 ~= BLANC -- la couleur dit l'urgence au reste du HUD ; à l'écran, il reste blanc
		H.chiffres.Text = os.clock() < perdu and UI.secousses and H.heure:gsub("%d", function()
			return tostring(math.random(0, 9))
		end) or H.heure
		H.chiffres.TextSize = presse and 60 + 5 * math.max(1 - os.clock() % 1 * 4, 0) or 60 -- à la fin, il bat à chaque seconde
	end
	H.chiffres = temps:Clone()
	H.chiffres.Name, H.chiffres.TextColor3, H.chiffres.Parent = "Chiffres", BLANC, haut
	H.chiffres.AutomaticSize, H.chiffres.AnchorPoint, H.chiffres.Position, H.chiffres.Size = Enum.AutomaticSize.None, CENTRE, UDim2.new(0.5, 0, 0, 34), UDim2.fromOffset(240, 84) -- au milieu de l'écran, hors du mot d'origine : celui-ci s'élargit tout seul et le poussait de côté
	temps.TextTransparency, temps.UIStroke.Transparency = 1, 1 -- l'étiquette d'origine reste dessous : elle porte l'heure et la couleur
	task.spawn(function()
		while task.wait(0.08) do
			if joueur:GetAttribute("EnPartie") then
				H.reveil()
			end
		end
	end)
end
local _, debouts = bande(haut, "", 25, UDim2.new(0.5, 0, 0, 64), Vector2.new(0.5, 0), UI.rgb(224, 48, 40)) -- « 3 survivants » : la seule phrase en partie, à la demande du créateur (28 décembre 2026)
local objectif, objectifFin = groupe(commun, UDim2.fromOffset(260, 60), UDim2.new(), Vector2.new(1, 0)), 0
objectif.Visible = false
UI.voile(objectif, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 90, 1, 2), ZIndex = 0 }, 0, { { 0, 1 }, { 0.5, 0.74 }, { 1, 1 } }) -- un fondu, pas une plaque : lisible même devant un néon
local function montrerObjectif() -- huit secondes ; elle reste pour un raton au premier rang, qui apprend encore
	objectifFin = (estCerf() or (joueur:GetAttribute("Niveau") or 1) > 1) and os.clock() + 8 or math.huge
	bond(objectif, 1.06)
end
local etape -- le texte de la consigne
local function tailleObjectif() -- une ligne si elle tient, sinon deux
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	objectif.Size = UDim2.fromOffset(tactile and 480 or 300, (tactile and #etape.Text < 48 or #etape.Text < 28) and 40 or 62)
	etape.TextXAlignment = tactile and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
end
etape = mot(objectif, "", UDim2.fromOffset(212, 46), UDim2.fromOffset(12, 7), 20, BLANC)
etape.TextYAlignment = Enum.TextYAlignment.Top
etape.TextWrapped = true
local function majEtape()
	local t = joueur:GetAttribute("Consigne")
	t = t or "" -- l'écran reste vide : ce qui se passe s'entend (UI.dire)
	if UI.lu(etape) ~= t then
		etape.Text = t
		tailleObjectif()
		montrerObjectif()
	end
end
local function majButins()
	local libres = tableau:GetAttribute("Libres") or 0
	debouts.Text = libres == 1 and "1 survivant" or libres .. " survivants"
	majEtape()
end
for _, a in { "Libres", "Alarme" } do
	tableau:GetAttributeChangedSignal(a):Connect(majButins)
end
for _, a in { "Consigne" } do
	joueur:GetAttributeChangedSignal(a):Connect(majEtape)
end

-- Une seule ligne d'alerte, au hall. En partie, rien ne s'écrit : ce qui mérite d'être lu (un rang, un succès) attend le retour.
local alerte = groupe(commun, UDim2.fromOffset(720, 40), UDim2.new(0.5, 0, 0, 186))
alerte.Visible = false
local alerteBande, alerteTexte = bande(alerte, "", 27, UDim2.fromScale(0.5, 0.5), CENTRE)
local jeton = 0

local EFFETS = {}
local gardees = {}
-- Les dialogues (CONFIG.Dits, bandes faites par outils/voix.py) : une bande par personnage et par langue, chaque réplique y a sa place.
-- `qui` : « chasseur », « copain » (soi), « guide » ; `ou` : une pièce d'où vient la voix, sinon tout contre l'oreille. Renvoie la durée, 0 si rien n'est dit.
do
	local muet, derniere = {}, {} -- jusqu'à quand chacun parle ; la dernière réplique de chaque situation
	local function bandeDe(qui, j)
		if qui == "chasseur" then
			qui = UI.traqueur()
		elseif qui == "copain" then
			local n = j and j.UserId or joueur.UserId
			qui = "copain" .. (n % 2 + 1)
		end
		if qui == "guide" and UI.langue ~= "en" then
			return qui, nil -- il explique des règles : une voix anglaise sous un texte français n'aiderait pas
		end
		return qui, CONFIG.Dits[qui .. "_en"] -- pas de voix françaises (demande du créateur)
	end
	function UI.dire(qui, cle, ou, j)
		local nom, b = bandeDe(qui, j)
		if qui == "copain" and b and not b[cle] then -- cette voix-là ne sait pas le dire : c'est l'autre qu'on entend
			nom, b = bandeDe(qui, { UserId = (j or joueur).UserId + 1 })
		end
		local liste, t = b and b[cle], os.clock()
		if not liste or b.id == 0 or t < (muet[nom] or 0) or UI.captureA and t - UI.captureA < 4 then
			return 0
		end
		local k = math.random(#liste)
		if #liste > 1 and derniere[nom .. cle] == k then
			k = k % #liste + 1
		end
		derniere[nom .. cle] = k
		local q, s = liste[k], Instance.new("Sound")
		s.SoundId, s.Volume, s.SoundGroup = "rbxassetid://" .. b.id, qui == "chasseur" and 1.5 or qui == "guide" and 1.1 or 0.9, UI.effets
		s.PlaybackRegionsEnabled, s.PlaybackRegion = true, NumberRange.new(q[1], q[1] + q[2])
		if ou then
			s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance, s.Volume = Enum.RollOffMode.InverseTapered, 9, 95, 1.7
		end
		s.Name, s.Parent = "Dit", ou or script
		s:Play()
		muet[nom] = t + q[2] + 0.4
		game:GetService("Debris"):AddItem(s, q[2] + 0.6)
		return q[2]
	end
	function UI.chut(nom) -- le guide se tait quand on passe à la suite
		muet[nom] = nil
		for _, s in script:GetChildren() do
			if s.Name == "Dit" then
				s:Destroy()
			end
		end
	end
	function EFFETS.dire(cle, attente)
		task.delay(attente or 0, UI.dire, "copain", cle)
	end
	function EFFETS.guide(cle)
		UI.dire("guide", cle)
	end
	function EFFETS.alarme()
		local d = UI.dire("chasseur", "fin")
		if not estCerf() then
			task.delay(d + 0.5, UI.dire, "copain", "fin")
		end
	end
	function EFFETS.vision() -- il voit où l'on était : sa voix, partout dans la maison, puis la nôtre
		local d = UI.dire("chasseur", "vision")
		if not estCerf() then
			task.delay(d + 0.3, UI.dire, "copain", "vision")
		end
	end
	-- Les autres aussi parlent : poursuivis, on les entend de là où ils sont.
	local function suivre(q, j)
		q:GetAttributeChangedSignal("Poursuite"):Connect(function()
			local perso = q:IsA("Player") and q.Character or q
			local h = q ~= joueur and joueur:GetAttribute("EnPartie") and perso and perso:FindFirstChild("HumanoidRootPart")
			if h and q:GetAttribute("Role") ~= "proprio" then
				UI.dire("copain", q:GetAttribute("Poursuite") and "vu" or "seme", h, j)
			end
		end)
	end
	local CS = game:GetService("CollectionService")
	Players.PlayerAdded:Connect(function(j)
		suivre(j, j)
	end)
	for _, j in Players:GetPlayers() do
		suivre(j, j)
	end
	CS:GetInstanceAddedSignal("Complice"):Connect(function(m)
		suivre(m, { UserId = joueur.UserId + 1 }) -- l'autre voix que la sienne
	end)
	task.spawn(function() -- prêtes avant qu'on en ait besoin
		local liste = {}
		for nom, b in CONFIG.Dits do
			if b.id > 0 and (nom ~= "guide_en" or UI.langue == "en") then
				local s = Instance.new("Sound")
				s.SoundId = "rbxassetid://" .. b.id
				table.insert(liste, s)
			end
		end
		game:GetService("ContentProvider"):PreloadAsync(liste)
	end)
end
function EFFETS.alerte(contenu, couleur, duree)
	if joueur:GetAttribute("EnPartie") and not joueur:GetAttribute("Fenetre") then
		table.insert(gardees, { contenu, couleur, duree })
		if #gardees > 3 then
			table.remove(gardees, 1)
		end
		return
	end
	jeton += 1
	local ici = jeton
	alerteTexte.Text, alerte.Visible = contenu, true
	teinter(alerteBande, couleur.R > 0.6 and couleur.G < 0.45 and H.ROUGE or couleur.G > couleur.R + 0.15 and Color3.fromRGB(126, 206, 134) or BLANC)
	fondre(alerteBande, 0.05, 0) -- un tween, pas une affectation : il annule l'effacement en cours
	bond(alerte, 1.2)
	task.wait(duree)
	if ici == jeton then
		fondre(alerteBande, 0.25, 1)
		task.wait(0.25)
		if ici == jeton then
			alerte.Visible = false
		end
	end
end

joueur:GetAttributeChangedSignal("EnPartie"):Connect(function()
	if not joueur:GetAttribute("EnPartie") then
		task.wait(8) -- après l'image de fin
		for _, q in gardees do
			if joueur:GetAttribute("EnPartie") then
				break
			end
			EFFETS.alerte(q[1], q[2], q[3])
		end
		table.clear(gardees)
	end
end)
function EFFETS.refus() -- pas maintenant : un petit bruit sec
	UI.son(9118027586, 0.3)
end

local AMBRE = H.JAUNE:Lerp(H.ROUGE, 0.3)
-- Une capacité, la même pour les deux rôles : l'icône et sa touche ; un chiffre et un filet prennent sa place pendant la recharge. Le nom s'efface une fois lu.
-- `bouton` : le bouton tactile (script Client) dans lequel elle s'installe quand on joue au doigt.
local toutes, legende, legendeFin = {}, true, 0
local function capacite(parent, nom, dessin, lettre, x, manette, bouton)
	local t = groupe(parent, UDim2.fromOffset(78, 78), UDim2.new(0.5, x * 0.92, 1, -MARGE - 34))
	local c = { cadre = t, place = t.Position, parent = parent, dessin = dessin, manette = manette, bouton = bouton }
	c.fond = groupe(t, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	c.nomBande, c.nom = bande(c.fond, nom, 15, UDim2.new(0.5, 0, 0, -8), CENTRE)
	c.image = icone(t, "", 34, UDim2.fromScale(0.5, 0.5))
	UI.dessiner(c.image, "h_" .. dessin, nil, BLANC, H.CHARBON)
	c.toucheBande, c.touche = bande(c.fond, lettre, 15, UDim2.new(0.5, 0, 0.5, 30), CENTRE, GRIS)
	c.dessinTouche = cadre(c.fond, { Classe = "ImageLabel", AnchorPoint = CENTRE, Position = UDim2.new(0.5, 0, 0.5, 29), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, ZIndex = 3 })
	c.disque = cadre(t, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 1, Visible = false })
	c.compte = mot(t, "", UDim2.fromOffset(46, 34), UDim2.fromScale(0.5, 0.5), 32, H.OS, CENTRE)
	c.plein, c.barre = jauge(t, 30, 2, UDim2.new(0.5, 0, 0.5, 18), CENTRE, H.OS)
	c.barre.Visible = false
	-- Au doigt, la recharge fait le tour du bouton : vingt-quatre traits qui s'allument.
	c.anneau, c.traits = groupe(t, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5)), {}
	c.anneau.Visible = false
	for k = 1, 24 do
		local a = (k - 0.5) / 24 * 2 * math.pi
		c.traits[k] = cadre(c.anneau, { AnchorPoint = CENTRE, Position = UDim2.new(0.5, math.sin(a) * 31, 0.5, -math.cos(a) * 31), Size = UDim2.fromOffset(2, 6), Rotation = math.deg(a), BackgroundColor3 = H.ETEINT })
	end
	table.insert(toutes, c)
	return c
end
local function colorer(c, couleur)
	if c.teinte ~= couleur or c.dessine ~= c.dessin then
		c.teinte, c.dessine = couleur, c.dessin
		UI.dessiner(c.image, "h_" .. c.dessin, nil, couleur, H.CHARBON)
	end
end
-- fin : heure du serveur ; active : la barre jaune compte ce qu'il reste de l'effet, avant la recharge ; montree : son explication est à l'écran.
local function majCapacite(c, fin, duree, active, montree)
	local reste = (fin or 0) - workspace:GetServerTimeNow()
	c.barre.Visible, c.anneau.Visible, c.disque.Visible = reste > 0 and not c.rond, reste > 0 and c.rond, reste > 0
	c.compte.Text = reste > 0 and tostring(math.ceil(reste)) or ""
	c.image.Visible = reste <= 0
	if reste > 0 then
		local part = math.clamp(active and reste / duree or 1 - reste / duree, 0, 1)
		c.plein.Size = UDim2.fromScale(part, 1)
		c.plein.BackgroundColor3 = active and (c.accent or H.JAUNE) or H.OS
		if c.rond then
			for k, x in c.traits do
				x.BackgroundColor3 = k <= part * 24 and (c.accent or H.JAUNE) or H.ETEINT
			end
		end
	end
	c.compte.TextColor3 = active and (c.accent or H.JAUNE) or H.OS
	colorer(c, (active or montree) and (c.accent or H.JAUNE) or reste > 0 and H.ETEINT or BLANC)
	if c.attend and reste <= 0 then -- de nouveau prête
		bond(c.image, 1.4)
	end
	c.attend = reste > 0
end

local function debout(j) -- secondes avant qu'un raton à terre se relève
	return math.max(0, math.ceil((j:GetAttribute("DeboutA") or 0) - workspace:GetServerTimeNow()))
end
---------------------------------------------------------------- HUD des ratons

local raton = ecranHud("HudRaton")
-- Caché : l'air qu'il reste avant de devoir sortir.
local air = groupe(raton, UDim2.fromOffset(200, 34), UDim2.new(0.5, 0, 0.72, 0))
local airPlein, airFond = jauge(air, 170, 3, UDim2.fromOffset(100, 26), CENTRE, BLANC)
airFond.BackgroundColor3, airFond.BackgroundTransparency = BLANC, 0.75
local function majAir()
	air.Visible = joueur:GetAttribute("Cache") == true
	if air.Visible then
		local part = math.clamp(((joueur:GetAttribute("Air") or 0) - workspace:GetServerTimeNow()) / CONFIG.Cachette.duree, 0, 1)
		airPlein.Size, airPlein.BackgroundColor3 = UDim2.fromScale(part, 1), part < 0.35 and H.ROUGE or BLANC
	end
end
-- Capacités, avec leurs touches.
local tuiles = { frapper = capacite(raton, "Lancer", "lancer", "Clic", 250, Enum.KeyCode.ButtonR2, "Frapper") } -- le raton n'a que ce qu'il ramasse
local function majMain() -- rien dans les pattes, rien à l'écran
	tuiles.frapper.cadre.Visible = tuiles.frapper.rond or joueur:GetAttribute("Projectile") ~= nil
end
au("Projectile", majMain)

-- Le souffle : une ligne fine en bas au milieu. Pleine, elle s'efface ; rien d'écrit. 
local marche = groupe(raton, UDim2.fromOffset(300, 40), UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1))
local souffle, souffleFond = jauge(marche, 240, 3, UDim2.fromOffset(150, 34), CENTRE, BLANC)
souffle.AnchorPoint, souffle.Position, souffleFond.BackgroundColor3 = CENTRE, UDim2.fromScale(0.5, 0.5), BLANC -- elle se vide par les deux bouts
do -- le serveur compte par paliers ; à l'écran, la ligne glisse, rougit et s'efface peu à peu
	local niveau, vu, pleinA = 100, 0, -9
	function H.souffler(dt)
		local but_ = joueur:GetAttribute("Endurance") or 100
		niveau += (but_ - niveau) * (1 - math.exp(-dt * 5))
		if niveau < 99 then
			pleinA = os.clock()
		end
		vu += ((os.clock() - pleinA < 0.5 and 1 or 0) - vu) * (1 - math.exp(-dt * 6))
		local vide = math.clamp((45 - niveau) / 35, 0, 1) -- blanche, puis de plus en plus rouge
		local bat = vide > 0.6 and UI.secousses and 0.18 * (0.5 + 0.5 * math.sin(os.clock() * 7)) or 0
		souffle.Size, souffle.BackgroundColor3 = UDim2.fromScale(niveau / 100, 1), BLANC:Lerp(H.ROUGE, vide * vide * (3 - 2 * vide))
		souffle.BackgroundTransparency, souffleFond.BackgroundTransparency = 1 - vu * (0.92 - bat), 1 - vu * 0.2
	end
	RunService.Heartbeat:Connect(H.souffler)
end
-- Un flacon bu : une ligne de sa couleur au-dessus du souffle, qui se vide avec l'effet, et l'image qui en garde la teinte.
do
	local boire = groupe(raton, UDim2.fromOffset(300, 20), UDim2.new(0.5, 0, 1, -30), Vector2.new(0.5, 1))
	local plein, creux = jauge(boire, 160, 4, UDim2.fromOffset(150, 10), CENTRE, BLANC)
	plein.AnchorPoint, plein.Position, creux.BackgroundTransparency, boire.Visible = CENTRE, UDim2.fromScale(0.5, 0.5), 0.8, false
	local image, tour = nil, 0
	local function arreter()
		tour += 1
		boire.Visible = false
		if image then
			local i = image
			image = nil
			animer(i, 0.8, { TintColor = Color3.new(1, 1, 1), Saturation = 0 })
			task.delay(0.9, i.Destroy, i)
		end
	end
	function EFFETS.flacon(id)
		for _, f in CONFIG.Flacons do
			if type(f) == "table" and f.id == id then
				arreter()
				local moi = tour
				image = Instance.new("ColorCorrectionEffect")
				image.Name, image.Parent = "Flacon", game:GetService("Lighting")
				animer(image, 0.4, { TintColor = BLANC:Lerp(f.couleur, 0.24), Saturation = id == "vision" and -0.5 or 0.1 })
				boire.Visible, plein.BackgroundColor3, plein.Size = true, f.couleur:Lerp(BLANC, 0.3), UDim2.fromScale(1, 1)
				animer(plein, f.duree, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
				bond(boire, 1.3)
				if id == "vitesse" then
					UI.son(9113732197, 0.35, 1.8)
				elseif id == "silence" then
					UI.son(9112795571, 0.25, 0.7)
				end
				task.wait(f.duree)
				if tour == moi then
					arreter()
				end
			end
		end
	end
	au("EnPartie", arreter)
end
-- Les surprises (Partie, SURPRISES) : elles se voient et s'entendent, elles ne s'écrivent pas.
do
	local Lighting, dose, avant, rage = game:GetService("Lighting"), 0, nil, nil
	RunService.Heartbeat:Connect(function(dt)
		local quoi = joueur:GetAttribute("EnPartie") and tableau:GetAttribute("Surprise")
		local but_ = quoi == "brume" and 1 or 0
		if but_ == 1 and not avant then
			avant = { Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor }
		end
		if avant then -- elle monte en trois secondes, et repart comme elle est venue
			dose = math.clamp(dose + (but_ * 2 - 1) * dt / 3, 0, 1)
			local k, S = dose * dose * (3 - 2 * dose), CONFIG.Surprises.brume
			Lighting.FogStart = avant[1] + (0 - avant[1]) * k
			Lighting.FogEnd = avant[2] + (S.loin - avant[2]) * k
			Lighting.FogColor = avant[3]:Lerp(Color3.fromRGB(58, 62, 68), k * 0.7)
			if dose == 0 or not joueur:GetAttribute("EnPartie") then
				if dose == 0 then
					Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = avant[1], avant[2], avant[3]
				end
				avant, dose = nil, 0
			end
		end
		if quoi == "fureur" then
			if not rage then
				rage = Instance.new("ColorCorrectionEffect")
				rage.Name, rage.Parent = "Fureur", Lighting
			end
			local bat = UI.secousses and (0.5 + 0.5 * math.sin(os.clock() * 8.4)) ^ 3 or 0.5 -- un cœur, pas un gyrophare
			rage.TintColor, rage.Contrast = BLANC:Lerp(Color3.fromRGB(255, 92, 80), 0.3 + 0.35 * bat), 0.08 + 0.1 * bat
		elseif rage then
			rage:Destroy()
			rage = nil
		end
	end)
	tableau:GetAttributeChangedSignal("Surprise"):Connect(function()
		if tableau:GetAttribute("Surprise") and joueur:GetAttribute("EnPartie") then
			H.reveil(1.1)
			bond(haut, 1.2)
		end
	end)
end
-- La poche : ce que vaut ce qu'on a pris.
local sac = groupe(raton, UDim2.fromOffset(200, 44), UDim2.new(1, -MARGE, 0, MARGE - 6), Vector2.new(1, 0))
local dessinPoche = icone(sac, "piece", 32, UDim2.new(1, -18, 0.5, 0))
local pocheBande, poche = bande(sac, "0", 30, UDim2.new(1, -42, 0.5, 0), Vector2.new(1, 0.5), H.JAUNE)
poche.FontFace = UI.CHIFFRES
local pocheVue = 0
au("Poche", function()
	local n = joueur:GetAttribute("Poche") or 0
	poche.Text = tostring(n)
	teinter(pocheBande, n < pocheVue and H.ROUGE or H.JAUNE) -- il vient d'en perdre
	if n ~= pocheVue then
		bond(pocheBande, n < pocheVue and 1.5 or 1.18)
	end
	pocheVue = n
end)
-- Un objet pris : un froissement, et son nom avec ce qu'il vaut, en petit. Rien ne vole, rien ne tinte.
function EFFETS.piece(valeur)
	bond(dessinPoche, 1.12)
	UI.son(CONFIG.Effets.froisse, 0.5, 0.94 + math.random() * 0.12)
	if math.random() < (valeur >= CONFIG.Pieces.grosse and 0.8 or 0.2) then
		task.delay(0.7, UI.dire, "copain", "butin")
	end
	local f = bande(raton, "+" .. valeur, 20, UDim2.fromScale(0.5, 0.62), CENTRE)
	animer(f, 1.1, { Position = UDim2.fromScale(0.5, 0.6) })
	fondre(f, 0.6, 1)
	task.wait(1.2)
	f:Destroy()
end

-- L'œil au trésor (outil offert par un rang) : une flèche vers la montre ou le coffret le plus proche.
local function tresor(h)
	local mieux, loin = nil, math.huge
	for _, o in joueur:GetAttribute("Outil") == "outil_oeil" and game:GetService("CollectionService"):GetTagged("Butin") or {} do
		local d = (o:GetAttribute("Valeur") or 0) >= CONFIG.Pieces.grosse and (o.Position - h.Position).Magnitude or math.huge
		if d < loin then
			mieux, loin = o, d
		end
	end
	return mieux
end
local retour, but = bande(raton, "", 18, UDim2.new(1, -MARGE, 0, MARGE + 46), Vector2.new(1, 0), nil, 30)
local versRetour = icone(retour, "h_fleche", 18, UDim2.new(0, 10, 0.5, 0), nil, H.JAUNE)

-- Où se trouve `position` pour celui qui regarde : à droite, vers le bas de l'écran, distance.
local function autour(h, position)
	local v = camera.CFrame.LookVector
	local avant = Vector3.new(v.X, 0, v.Z).Unit
	local d = (position - h.Position) * Vector3.new(1, 0, 1)
	return d:Dot(avant:Cross(Vector3.yAxis)), -d:Dot(avant), d.Magnitude
end

-- Le danger ne s'écrit pas : les bords, le cœur, le souffle et la caméra le disent (script Client).

-- Un objet précieux, à travers les murs : celle que montre un plan trouvé dans un tiroir.
local prix = {}
local function montrerPrix(objet, duree)
	if prix[objet] or not objet:IsA("BasePart") then
		return
	end
	local g = Instance.new("BillboardGui")
	g.Name, g.Adornee, g.AlwaysOnTop, g.Size, g.StudsOffsetWorldSpace, g.ResetOnSpawn = "Prix", objet, true, UDim2.fromOffset(90, 44), Vector3.new(0, 2, 0), false
	bande(g, tostring(objet:GetAttribute("Valeur")), 20, UDim2.fromScale(0.5, 0.5), CENTRE, H.JAUNE)
	g.Parent = joueur.PlayerGui
	prix[objet] = g
	task.delay(duree, function()
		prix[objet] = nil
		g:Destroy()
	end)
end
function EFFETS.reperage(liste)
	UI.son(93529351909119, 0.5)
	for _, objet in liste do
		if objet then
			montrerPrix(objet, 7)
		end
	end
end

-- À terre : combien de temps avant de se relever.
local aTerre = groupe(raton, UDim2.fromOffset(640, 150), UDim2.fromScale(0.5, 0.54))
aTerre.Visible = false
local voileTerre = UI.voile(nuit, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 0.6), Visible = false }, 90, { { 0, 1 }, { 0.5, 0.25 }, { 1, 1 } })
mot(aTerre, "Tu es à terre", UDim2.fromOffset(640, 56), UDim2.new(), GEANT, H.ROUGE)
local espoir = mot(aTerre, "Un copain peut te relever avant la capture", UDim2.fromOffset(640, 28), UDim2.fromOffset(0, 60), MOYEN)
local compteTerre = mot(aTerre, "", UDim2.fromOffset(640, 40), UDim2.fromOffset(0, 98), GROS, H.JAUNE)
au("Statut", function()
	aTerre.Visible = joueur:GetAttribute("Statut") == "aterre"
	voileTerre.Visible = aTerre.Visible
	if aTerre.Visible then
		bond(aTerre, 1.2)
	end
end)

---------------------------------------------------------------- HUD du cerf

local cerf = ecranHud("HudCerf")

-- L'ouïe. Un bruit devant soi se voit déjà dans la maison (silhouette ou marque, script Client) ; ici, seulement ceux qu'on a dans le dos ou sur le côté :
-- un arc autour du centre, tourné vers le bruit, épais s'il est proche, avec sa distance. Quatre secondes, puis plus rien : le centre reste libre.
local RAYON, DUREE_ECHO = 150, 4
local oreille = groupe(cerf, UDim2.fromOffset(2, 2), UDim2.fromScale(0.5, 0.5))
local arcs, echos = {}, {} -- echos : { position, heure }, le plus récent à la fin
for k = 1, 3 do -- trois bruits au plus à la fois : au-delà, on ne lit plus rien
	local a = { cadre = groupe(oreille, UDim2.fromOffset(2, 2), UDim2.fromScale(0.5, 0.5)), traits = {} }
	for n = -4, 4 do
		local r = math.rad(n * 6)
		a.traits[n + 5] = cadre(a.cadre, { AnchorPoint = CENTRE, Position = UDim2.fromOffset(math.sin(r) * RAYON, -math.cos(r) * RAYON), Size = UDim2.fromOffset(18, 6), Rotation = n * 6, BackgroundColor3 = H.JAUNE })
		arrondir(a.traits[n + 5], 3, 0)
	end
	a.distance = mot(oreille, "", UDim2.fromOffset(80, 22), UDim2.new(), MOYEN, H.OS, CENTRE)
	a.cadre.Visible, a.distance.Visible = false, false
	arcs[k] = a
end
local function echo(position)
	for k = #echos, 1, -1 do
		if (echos[k][1] - position).Magnitude < 12 then
			table.remove(echos, k) -- le même qui recommence : un seul arc, qui le suit
		end
	end
	table.insert(echos, { position, os.clock() })
	if #echos > #arcs then
		table.remove(echos, 1)
	end
end
EFFETS.leurre = echo -- vrai bruit ou leurre : le chasseur ne sait pas
function EFFETS.bruit(perso)
	local h = perso and perso:FindFirstChild("HumanoidRootPart")
	if h then
		echo(h.Position)
	end
end
local function majSens(h)
	for k, a in arcs do
		local e = echos[k]
		local age = e and (os.clock() - e[2]) / DUREE_ECHO or 1
		local x, y, loin = 0, 0, 0
		if age < 1 then
			x, y, loin = autour(h, e[1])
		end
		local angle = math.atan2(x, -y)
		local vu = age < 1 and math.abs(angle) > math.rad(38) and loin > 3 -- plus près du regard, la marque dans la maison suffit
		a.cadre.Visible, a.distance.Visible = vu, vu
		if vu then
			local proche = math.clamp(1 - loin / 90, 0.15, 1)
			a.cadre.Rotation = math.deg(angle)
			for n, t in a.traits do
				local bout = 1 - math.abs(n - 5) / 5 -- l'arc s'amincit vers ses pointes
				t.Size = UDim2.fromOffset(18, 2 + 12 * proche * bout)
				t.BackgroundColor3 = loin < 28 and H.ROUGE or H.JAUNE
				t.BackgroundTransparency = age * age
			end
			a.distance.Position = UDim2.fromOffset(math.sin(angle) * (RAYON + 34), -math.cos(angle) * (RAYON + 26))
			a.distance.Text = math.floor(loin * 0.28 + 0.5) .. " m"
			a.distance.TextTransparency, a.distance.UIStroke.Transparency = age * age, age * age
		end
	end
	while echos[1] and os.clock() - echos[1][2] > DUREE_ECHO do
		table.remove(echos, 1)
	end
end

-- Quelqu'un est près, sans dire où : trois barres, une à moins de 48 studs, deux à moins de 28, trois, rouges, à moins de 14.
local approche = groupe(cerf, UDim2.fromOffset(40, 24), UDim2.new(), Vector2.new(0, 0))
local barres, approcheVue = {}, 0
for k = 1, 3 do
	barres[k] = cadre(approche, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, k * 9 - 9, 1, -5), Size = UDim2.fromOffset(4, 3 + k * 4), BackgroundColor3 = H.ETEINT })
end
au("Proximite", function()
	local n = joueur:GetAttribute("Proximite") or 0
	for k, b in barres do
		b.BackgroundColor3 = k > n and H.ETEINT or n == 3 and H.ROUGE or H.JAUNE
	end
	if n > approcheVue then
		bond(approche, 1.2)
	end
	approcheVue = n
end)

-- Ses yeux percent le noir : un voleur en vue se détache d'un filet de lumière. Jamais à travers un mur, jamais caché.
local lueurs = {} -- [joueur] = contour
local function lueur(j, h)
	local perso = j:GetAttribute("Role") == "intrus" and j.Character
	local corps, statut = perso and perso:FindFirstChild("HumanoidRootPart"), j:GetAttribute("Statut")
	if corps and statut == "actif" and joueur:GetAttribute("Role") == "proprio" and not j:GetAttribute("Cache") and (corps.Position - h.Position).Magnitude < CONFIG.PorteeLueur then
		return CONFIG.chasseur(tableau:GetAttribute("Lieu")).teinte
	end
	return nil
end
local function majLueurs(h) -- h : le corps du cerf, ou rien pour tout éteindre
	for _, j in UI.bandits() do
		local couleur, contour = h and j ~= joueur and lueur(j, h), lueurs[j]
		if couleur and not (contour and contour.Parent == j.Character) then -- premier passage, ou nouveau corps
			if contour then
				contour:Destroy()
			end
			contour = Instance.new("Highlight")
			contour.Name, contour.DepthMode, contour.FillTransparency, contour.Parent = "Lueur", Enum.HighlightDepthMode.Occluded, 0.88, j.Character
			lueurs[j] = contour
		end
		if contour then
			contour.Enabled = couleur ~= nil and couleur ~= false
			if couleur then
				contour.FillColor, contour.OutlineColor = couleur, couleur
				contour.OutlineTransparency = 0.45
			end
		end
	end
end
Players.PlayerRemoving:Connect(function(j)
	lueurs[j] = nil
end)

local hache = capacite(cerf, "", "hache", "", 0, Enum.KeyCode.ButtonR2, "Frapper") -- au doigt seulement : à la souris, on voit la hache dans sa main
local function majChasseur() -- le lieu change le chasseur : son coup, sa couleur
	local q = CONFIG.chasseur(tableau:GetAttribute("Lieu"))
	hache.dessin, hache.accent = q.frappe, q.teinte
	colorer(hache, BLANC)
end
tableau:GetAttributeChangedSignal("Lieu"):Connect(majChasseur)
majChasseur()
-- Sa vision revient : une ligne fine, en bas au milieu, là où un voleur a son souffle. Pleine, il voit.
local oeilFond = groupe(cerf, UDim2.fromOffset(240, 30), UDim2.new(0.5, 0, 1, -14), Vector2.new(0.5, 1))
local vision = jauge(oeilFond, 240, 3, UDim2.fromOffset(120, 24), CENTRE, UI.P.ROUGE)

local function majVision()
	local maintenant = workspace:GetServerTimeNow()
	local reste = (joueur:GetAttribute("Reveil") or 0) - maintenant
	local dort = reste > 0
	local manque = (joueur:GetAttribute("Vision") or (joueur:GetAttribute("Reveil") or 0) + CONFIG.Vision.delai) - maintenant
	vision.Size = UDim2.fromScale(dort and 0 or 1 - math.clamp(manque / CONFIG.Vision.delai, 0, 1), 1)
end

---------------------------------------------------------------- Micro : qui parle, au hall (en partie, plus d'icône à côté du temps : demande du créateur)

local bulles = {} -- [joueur] = icône au-dessus de sa tête
local function parle(j)
	local a = j:FindFirstChildOfClass("AudioDeviceInput")
	return a ~= nil and a.Active and not a.Muted, a
end

---------------------------------------------------------------- La mire du joueur chasseur : un point ; il s'ouvre et devient ambre quand un clic prendrait quelqu'un

local mire = cadre(nuit, { Name = "Mire", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5), BackgroundColor3 = BLANC, BackgroundTransparency = 0.35, Visible = false })
UI.arrondir(mire, 3, 1, UI.P.NOIR)
local function viser() -- le corps sous le clic (la souris, ou le milieu de l'écran au doigt), à portée et sans mur ; rien sinon
	local moi, camera = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart"), workspace.CurrentCamera
	if not moi or joueur:GetAttribute("IsHunter") ~= true then
		return nil
	end
	local cibles = {}
	for _, j in UI.bandits() do
		local c = j ~= joueur and j:GetAttribute("Role") == "intrus" and not j:GetAttribute("Cache") and j.Character and j.Character:FindFirstChild("Hitbox")
		if c and (c.Position - moi.Position).Magnitude <= CONFIG.Capture.client then
			table.insert(cibles, c)
		end
	end
	if #cibles == 0 then
		return nil
	end
	local souris = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse and UserInputService:GetMouseLocation() or camera.ViewportSize / 2
	local rayon, filtre = camera:ViewportPointToRay(souris.X, souris.Y), CONFIG.rayon()
	filtre.FilterType, filtre.FilterDescendantsInstances, filtre.CollisionGroup = Enum.RaycastFilterType.Include, cibles, "Cible"
	local touche = workspace:Raycast(rayon.Origin, rayon.Direction * 20, filtre)
	local corps = touche and touche.Instance.Parent
	if not corps then
		return nil
	end
	local mur = CONFIG.rayon()
	mur.FilterDescendantsInstances, mur.RespectCanCollide = { joueur.Character, corps }, true
	return not workspace:Raycast(rayon.Origin, touche.Position - rayon.Origin, mur) and corps or nil
end
-- Les cachettes : l'invite dit ce que chacun peut y faire, et le clic du chasseur les ouvre aussi, comme E.
local placard
local function nommer()
	if placard then
		placard.ActionText = joueur:GetAttribute("Role") == "proprio" and "Fouiller" or joueur:GetAttribute("Cache") and "Sortir" or "Se cacher"
	end
end
do
	local invites = game:GetService("ProximityPromptService")
	invites.PromptShown:Connect(function(i)
		if i.Parent and i.Parent.Name == "Armoire" then
			placard = i
			nommer()
		end
	end)
	invites.PromptHidden:Connect(function(i)
		placard = placard ~= i and placard or nil
	end)
	joueur:GetAttributeChangedSignal("Cache"):Connect(nommer)
end
function UI.saisir() -- appelée par Client à chaque clic du chasseur
	local corps = viser()
	if corps then
		game:GetService("ReplicatedStorage"):WaitForChild("CaptureToggleEvent"):FireServer(corps)
	elseif placard then
		local i = placard
		i:InputHoldBegin()
		task.delay(i.HoldDuration + 0.1, function()
			i:InputHoldEnd()
		end)
	end
end

---------------------------------------------------------------- Bascule et mise à jour

local function basculer()
	local dedans, role = joueur:GetAttribute("EnPartie") == true and joueur:GetAttribute("Film") ~= true, joueur:GetAttribute("Role")
	UI.montrer(raton, dedans and role == "intrus")
	UI.montrer(cerf, dedans and role == "proprio")
	mire.Visible = dedans and role == "proprio"
	if not dedans then
		majLueurs(nil)
	end
	UI.montrer(nuit, dedans)
	haut.Visible = dedans or joueur:GetAttribute("Regarde") == true and joueur:GetAttribute("Film") ~= true -- qui regarde voit le temps et le butin
	bandes[0].Visible, bandes[1].Visible = dedans, dedans
	majButins()
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	-- À la manette, la légende montre le vrai bouton (dessin fourni par Roblox, Xbox ou PlayStation).
	local manette = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	local jeu = joueur.PlayerGui:FindFirstChild("Jeu") -- les boutons ronds du script Client
	for _, c in toutes do
		local rond = tactile and jeu and jeu:FindFirstChild(c.bouton)
		if rond then -- au doigt : la même icône et la même recharge, dans le bouton rond
			rond.Icone.Visible = false
		end
		c.cadre.Parent, c.rond = rond or c.parent, rond ~= nil and rond ~= false
		c.cadre.Position = rond and UDim2.fromScale(0.5, 0.5) or c.place
		c.cadre.Visible = if tactile then rond ~= nil and (c.parent == cerf) == (role == "proprio") else c ~= hache
		local image = manette and UserInputService:GetImageForKeyCode(c.manette) or ""
		c.dessinTouche.Image, c.dessinTouche.Visible = image, image ~= ""
		c.touche.Visible, c.fond.Visible = image == "", not rond
		local y = rond and 0 or -2
		c.image.Size = UDim2.fromOffset(rond and 38 or 30, rond and 38 or 30)
		c.image.Position, c.compte.Position, c.barre.Position = UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, 12)
		c.disque.Position = c.compte.Position
	end
	-- Au doigt, le pouce gauche marche et le droit appuie : tout ce qui se lit monte ou se centre.
	approche.Position = tactile and UDim2.fromOffset(MARGE, 104) or UDim2.new(0, MARGE, 1, -MARGE - 30)
	-- Une seule grille pour tous les écrans : le temps au centre, la consigne à gauche, la poche à droite, le souffle en bas.
	-- Au doigt, les boutons prennent le bas à droite et le pouce gauche le bas à gauche : la camionnette et le sac montent, la consigne passe sous le temps.
	legendeFin = dedans and os.clock() + (role == "proprio" and CONFIG.DelaiProprio + 12 or 16) or 0
	objectif.AnchorPoint = Vector2.new(tactile and 0.5 or 0, 0)
	objectif.Position = tactile and UDim2.new(0.5, 0, 0, 134) or UDim2.fromOffset(MARGE + 2, MARGE)
	tailleObjectif()
	etape.Position, etape.Size = UDim2.fromOffset(0, 4), UDim2.new(1, 0, 1, -6)
	montrerObjectif()
	majMain()
end
au("EnPartie", basculer)
au("Role", basculer)
au("Film", basculer)
au("Regarde", basculer)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(basculer)
local function compter()
	local reste = tableau:GetAttribute("Reste") or CONFIG.Durees[1]
	H.heure = string.format("%02d:%02d", reste // 60, reste % 60)
	temps.Text = H.heure
	teinter(tempsBande, (tableau:GetAttribute("Alarme") or reste <= 30) and H.ROUGE or BLANC)
	H.reveil()
	if reste == 30 or reste <= 10 then
		bond(haut, 1.1)
		if reste > 0 and joueur:GetAttribute("EnPartie") then
			UI.son(9113804436, 0.16 + (10 - math.min(reste, 10)) * 0.02, reste % 2 == 0 and 2.6 or 2.3) -- tic, tac
		end
	end
end
tableau:GetAttributeChangedSignal("Reste"):Connect(compter)
compter()

-- Mort, avec une vie en réserve : se réanimer, ou continuer en fantôme (planche du créateur, 27 décembre 2026). Le serveur donne l'heure limite dans « TempsMort ».
do
	local P, gui, fin, lien = UI.P, nil, 0, nil
	local function repondre(quoi)
		if gui then
			UI.son(88442833509532, 0.6)
			ReplicatedStorage.PasChezMoi.Action:FireServer(quoi)
		end
	end
	au("TempsMort", function()
		if gui then
			gui:Destroy()
			gui = nil
			lien:Disconnect()
		end
		fin = joueur:GetAttribute("TempsMort")
		if not fin then
			return
		end
		local qui = CONFIG.Lieux[tableau:GetAttribute("Lieu") or "manoir"].chasseur or "cerf"
		gui = UI.ecran("Mort", 95, true)
		UI.adapter(gui, 0.5)
		local fond = cadre(gui, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2, 2), BackgroundColor3 = BLANC })
		UI.degrade(fond, UI.rgb(96, 10, 16), UI.rgb(20, 3, 8), 0)
		local r = UI.image(gui, "rayons", UDim2.fromOffset(1500, 1500), UDim2.fromScale(0.29, 0.46), nil, UI.rgb(230, 40, 36))
		if r then
			r.ImageTransparency = 0.6
			animer(r, CONFIG.TempsMort + 2, { Rotation = 20 }, Enum.EasingStyle.Linear)
		end
		local tete = UI.image(gui, "tete_" .. qui, UDim2.new(0.52, 0, 0.98, 0), UDim2.new(0.29, 0, 1, 20), Vector2.new(0.5, 1))
		if tete then
			animer(tete, CONFIG.TempsMort, { Size = UDim2.new(0.58, 0, 1.08, 0) }, Enum.EasingStyle.Linear) -- il se penche
		end
		local trace = UI.texte(gui, UI.bilan or "", UDim2.fromOffset(700, 16), UDim2.new(0, 10, 1, -22), 12, P.DOUX, UI.CORPS) -- en tout petit : de quoi savoir, sur une capture d'écran, comment la scène s'est jouée
		trace.TextXAlignment, trace.TextTransparency, trace.ZIndex = Enum.TextXAlignment.Left, 0.35, 4
		local droite = cadre(gui, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.72, 0.5), Size = UDim2.fromOffset(520, 620), BackgroundTransparency = 1 })
		local reste = tableau:GetAttribute("Reste") or 0
		local heure = UI.graver(UI.texte(droite, "", UDim2.fromOffset(520, 50), UDim2.fromOffset(0, 20), 44), 2)
		UI.graver(UI.texte(droite, debouts.Text, UDim2.fromOffset(520, 22), UDim2.fromOffset(0, 72), 18), 1.5).TextColor3 = P.ROUGE
		local titre = UI.hante(UI.graver(UI.texte(droite, "Tu es mort", UDim2.fromOffset(520, 116), UDim2.fromOffset(0, 142), 104), 4))
		titre.TextColor3 = P.ROUGE
		bond(titre, 1.25)
		local perdu = joueur:GetAttribute("Perdu") or 0
		local laisse = cadre(droite, { Position = UDim2.fromOffset(80, 258), Size = UDim2.fromOffset(360, 44), BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.45 }) -- toujours la même ligne, à la même place
		arrondir(laisse, 8, 0)
		local dit = perdu > 0 and perdu .. " de butin laissés au sol" or "Tes poches étaient vides"
		UI.graver(UI.texte(laisse, dit, UDim2.new(1, -20, 0, 26), UDim2.fromOffset(perdu > 0 and 28 or 10, 9), 22), 1.6)
		if perdu > 0 then
			UI.icone(laisse, "piece", 30, UDim2.new(0.5, -#dit * 5 - 4, 0.5, 0))
		end
		local piste = cadre(droite, { Position = UDim2.fromOffset(80, 320), Size = UDim2.fromOffset(360, 8), BackgroundColor3 = P.NOIR, BackgroundTransparency = 0.4 })
		arrondir(piste, 4, 0)
		local barre = cadre(piste, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLANC })
		arrondir(barre, 4, 0)
		local b = UI.bouton(droite, "Réanimer", UI.V.VERT, UDim2.fromOffset(360, 82), UDim2.fromOffset(80, 338), function()
			repondre("reanimer")
		end)
		b.Modal = true -- en partie, la souris est prise par la vue : l'écran la rend
		UI.touche(b, "R", UDim2.new(1, -40, 0.5, -3), nil, 32)
		local n = joueur:GetAttribute("Reserve") or 1
		local compte = UI.graver(UI.texte(droite, "", UDim2.fromOffset(520, 26), UDim2.fromOffset(0, 438), 22), 1.6)
		local x, suite_ = UI.bouton(droite, UI.dernier() and "Aller au lobby" or "Continuer en fantôme", UI.V.GRIS, UDim2.fromOffset(300, 54), UDim2.fromOffset(110, 490), function()
			repondre("fantome")
		end)
		UI.touche(x, "X", UDim2.new(1, -26, 0.5, -2), nil, 24)
		lien = UserInputService.InputBegan:Connect(function(i)
			if i.KeyCode == Enum.KeyCode.R then
				repondre("reanimer")
			elseif i.KeyCode == Enum.KeyCode.X then
				repondre("fantome")
			end
		end)
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
			game:GetService("GuiService").SelectedObject = b
		end
		local ici = gui
		task.spawn(function()
			while gui == ici do
				local t = math.max(fin - workspace:GetServerTimeNow(), 0)
				reste = tableau:GetAttribute("Reste") or 0
				heure.Text = string.format("%d:%02d", reste // 60, reste % 60)
				barre.Size = UDim2.fromScale(math.clamp(t / CONFIG.TempsMort, 0, 1), 1)
				compte.Text = "Encore " .. math.ceil(t) .. " s, " .. n .. (n > 1 and " réanimations en réserve" or " réanimation en réserve")
				local voulu = UI.dernier() and "Aller au lobby" or "Continuer en fantôme" -- il change si le dernier copain tombe entre-temps
				if UI.lu(suite_) ~= voulu then
					suite_.Text = voulu
				end
				compte.TextColor3 = t <= 3 and P.ROUGE or P.TEXTE
				task.wait(0.05)
			end
		end)
	end)
	-- Fantôme : un voile bleu, et qui tient encore, à gauche.
	local spectre = UI.ecran("Fantome", 1, true)
	UI.montrer(spectre, false)
	cadre(spectre, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.rgb(22, 52, 120), BackgroundTransparency = 0.7 })
	local liste = groupe(commun, UDim2.fromOffset(220, 300), UDim2.fromOffset(MARGE, 84), Vector2.zero)
	liste.Visible = false
	local function lister()
		liste:ClearAllChildren()
		local k = 0
		for _, q in UI.bandits() do
			local s = q:GetAttribute("Statut")
			if q:GetAttribute("Role") ~= "proprio" and (q:GetAttribute("EnPartie") or s == "attrape" or s == "choix") then
				local vif, moi = q:GetAttribute("EnPartie") and s ~= "attrape" and s ~= "choix", q == joueur
				local teinte = moi and UI.rgb(122, 190, 255) or vif and P.VERT or P.ROUGE
				local v = cadre(liste, { Position = UDim2.fromOffset(0, k * 58), Size = UDim2.fromOffset(46, 46), BackgroundColor3 = vif and P.DOUX or P.CARTE, ClipsDescendants = true })
				arrondir(v, 8, 2, vif and P.VERT or P.NOIR)
				UI.image(v, "tete_survivant", UDim2.fromScale(1.15, 1.15), UDim2.fromScale(0.5, 0.6), nil, not vif and UI.rgb(110, 108, 124) or nil)
				gauche(UI.graver(UI.texte(liste, moi and "Toi" or q.DisplayName, UDim2.fromOffset(160, 22), UDim2.fromOffset(58, k * 58 + 1), 20)))
				gauche(UI.graver(UI.texte(liste, moi and "Fantôme" or vif and "En vie" or "Mort", UDim2.fromOffset(160, 20), UDim2.fromOffset(58, k * 58 + 25), 17))).TextColor3 = teinte
				k += 1
			end
		end
	end
	au("Regarde", function()
		local oui = joueur:GetAttribute("Regarde") == true and joueur:GetAttribute("Statut") == "attrape"
		UI.montrer(spectre, oui)
		liste.Visible = oui
		if oui then
			task.spawn(function()
				while joueur:GetAttribute("Regarde") and liste.Visible do
					lister()
					task.wait(0.7)
				end
			end)
		end
	end)
end

-- Si le script « Client » s'est arrêté en route, la victime attendrait dans le noir : le HUD montre lui-même le chasseur, et le dit dans la console.
local function secourir()
	warn("Client arrêté : jumpscare joué par le HUD")
	local gui = UI.ecran("Secours", 94, true)
	cadre(gui, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = UI.rgb(6, 4, 8) })
	local galerie = ReplicatedStorage:FindFirstChild("PortraitsPasChezMoi")
	local source = galerie and galerie:FindFirstChild(UI.chasseur())
	local ok, joue = pcall(function() -- la même scène, avec le portrait du chasseur
		return source ~= nil and UI.jumpscare(function(noir)
			gui.Enabled = noir
		end, source, { os = 9119559518 }, CONFIG.Frayeurs, function() end)
	end)
	gui.Enabled = true
	UI.bilan = CONFIG.Version:match("^%S+") .. " hud " .. (ok and joue and "vraie" or tostring(joue):sub(-70))
	if not (ok and joue) then
		UI.surgir(gui, UI.traqueur(), { os = 9119559518 }, CONFIG.Frayeurs, function() end)
	end
	UI.adieu()
	ReplicatedStorage.PasChezMoi.Action:FireServer("vu")
	task.wait(0.4)
	gui:Destroy()
end
-- Les armes, vues par chacun : bref, terni, rien qui reste. canon, bout : deux points ; touche : le tronc du chasseur, s'il est touché ; duree : le temps qu'il titube.
do
	local Debris, M, V = game:GetService("Debris"), Enum.Material, Vector3.new
	local function point(ou, duree)
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Trait", V(0.2, 0.2, 0.2), 1, true, false, false, false, false
		p.CFrame, p.Parent = ou, workspace
		Debris:AddItem(p, duree)
		return p
	end
	local function trait(a, b, epais, couleur, voile, duree)
		local p = point(CFrame.lookAt((a + b) / 2, b), duree)
		p.Size, p.Color, p.Material, p.Transparency = V(epais, epais, (b - a).Magnitude), couleur, M.Neon, voile
		return p
	end
	local function lueur(p, couleur, force, portee, duree)
		local l = Instance.new("PointLight")
		l.Color, l.Brightness, l.Range, l.Parent = couleur, force, portee, p
		Debris:AddItem(l, duree)
	end
	-- r : image, couleur, lumiere propre, taille (de, à), voile (de, à), vie (de, à), vitesse (de, à), angle, freine, pesant
	local function nuee(p, r)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Color, e.LightEmission, e.LightInfluence = r.image or "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(r.couleur), r.lumiere or 0, r.lumiere and 0 or 1
		if r.image == "rbxassetid://" .. CONFIG.Effets.fumee then
			e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
		end
		e.Size = NumberSequence.new(r.taille[1], r.taille[2])
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, r.voile[1]), NumberSequenceKeypoint.new(0.5, (r.voile[1] + 1) / 2), NumberSequenceKeypoint.new(1, 1) })
		e.Lifetime, e.Speed, e.SpreadAngle = NumberRange.new(r.vie[1], r.vie[2]), NumberRange.new(r.vitesse[1], r.vitesse[2]), Vector2.new(r.angle, r.angle)
		e.EmissionDirection, e.Drag, e.Acceleration, e.Rate, e.Rotation, e.Parent = Enum.NormalId.Front, r.freine or 0, V(0, -(r.pesant or 0), 0), 0, NumberRange.new(0, 360), p
		return e
	end
	local FUMEE, ETINCELLE = "rbxassetid://" .. CONFIG.Effets.fumee, "rbxasset://textures/particles/sparkles_main.dds"
	local BLEU, OS_ = Color3.fromRGB(176, 194, 214), Color3.fromRGB(206, 202, 192)
	local function entendre(id, p, volume, portee)
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.RollOffMaxDistance, s.SoundGroup, s.Parent = "rbxassetid://" .. id, volume, portee, UI.effets, p
		s:Play()
	end
	local function choc(bout, vers, couleur, combien) -- des éclats ternes et un peu de poussière, là où ça touche
		local p = point(CFrame.lookAlong(bout, -vers), 1.2)
		nuee(p, { couleur = Color3.fromRGB(96, 90, 82), taille = { 0.3, 1.5 }, voile = { 0.55, 1 }, vie = { 0.3, 0.7 }, vitesse = { 2, 5 }, angle = 50, freine = 3 }):Emit(math.ceil(combien / 2))
		nuee(p, { image = ETINCELLE, couleur = couleur, lumiere = 0.5, taille = { 0.22, 0 }, voile = { 0.1, 1 }, vie = { 0.12, 0.3 }, vitesse = { 9, 20 }, angle = 42, pesant = 40 }):Emit(combien)
		return p
	end
	function EFFETS.arme(nom, canon, bout, touche, _, duree)
		local vers = (bout - canon).Magnitude > 0.1 and (bout - canon).Unit or V(0, 0, -1)
		local p, peu = point(CFrame.lookAlong(canon, vers), 5), UI.details and 1 or 0.5
		if nom == "Pistolet" then
			local feu = trait(canon, canon + vers * 0.8, 0.26, Color3.fromRGB(255, 220, 168), 0.1, 0.06)
			if UI.secousses then
				lueur(feu, Color3.fromRGB(255, 196, 128), 4, 22, 0.06)
			end
			trait(canon + vers, bout, 0.03, Color3.fromRGB(206, 192, 168), 0.55, 0.05)
			nuee(p, { image = FUMEE, couleur = Color3.fromRGB(70, 68, 66), taille = { 0.4, 1.7 }, voile = { 0.5, 1 }, vie = { 0.35, 0.7 }, vitesse = { 3, 7 }, angle = 14, freine = 4 }):Emit(math.ceil(5 * peu))
			choc(bout, vers, Color3.fromRGB(226, 172, 112), math.ceil(12 * peu))
			entendre(CONFIG.Effets.tir, p, 1.6, 400)
		elseif nom == "Taser" then
			entendre(CONFIG.Effets.arc, p, 1.1, 90)
			local droite = p.CFrame.RightVector
			task.spawn(function() -- deux fils qui sautent d'une image à l'autre
				for _ = 1, 6 do
					for s = -1, 1, 2 do
						local avant = canon + droite * s * 0.1
						for k = 1, 4 do
							local ici = canon:Lerp(bout, k / 4) + (k < 4 and V(math.random() - 0.5, math.random() - 0.7, math.random() - 0.5) * 0.5 or droite * s * 0.2)
							trait(avant, ici, 0.025, BLEU, 0.35, 0.045)
							avant = ici
						end
					end
					task.wait(0.06)
				end
			end)
			if touche then -- tant qu'il est pris, de petits arcs courent sur lui : on voit que ça tient
				task.spawn(function()
					local fin = os.clock() + (duree or 2)
					while os.clock() < fin and touche.Parent do
						local a = touche.Position + V(math.random() * 2 - 1, math.random() * 4 - 1.5, math.random() * 2 - 1)
						local b = a + V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 1.8
						local milieu = a:Lerp(b, 0.5) + V(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 0.7
						trait(a, milieu, 0.035, BLEU, 0.25, 0.06)
						trait(milieu, b, 0.025, BLEU, 0.4, 0.06)
						nuee(point(CFrame.new(b), 0.5), { image = ETINCELLE, couleur = BLEU, lumiere = 0.6, taille = { 0.16, 0 }, voile = { 0.1, 1 }, vie = { 0.1, 0.25 }, vitesse = { 3, 9 }, angle = 180, pesant = 30 }):Emit(2)
						task.wait(0.09 + math.random() * 0.12)
					end
				end)
			end
		elseif nom == "Extincteur" then
			entendre(CONFIG.Effets.jet, p, 1.3, 120)
			local jet = nuee(p, { image = FUMEE, couleur = Color3.fromRGB(196, 196, 190), taille = { 0.7, 6.5 }, voile = { 0.12, 1 }, vie = { 1, 2.2 }, vitesse = { 18, 30 }, angle = 13, freine = 3 })
			jet.Rate = 60 * peu
			task.delay(0.65, function()
				jet.Enabled = false
			end)
		elseif nom == "Poing" then
			entendre(9120972321, p, 0.45, 40)
			if touche then
				entendre(9119559518, choc(bout, vers, Color3.fromRGB(150, 122, 92), math.ceil(5 * peu)), 0.8, 70)
			end
		else -- la batte : un arc gris, le temps du coup
			local cadre, a, b = CFrame.lookAlong(canon, vers), Instance.new("Attachment"), Instance.new("Attachment")
			local fil = Instance.new("Trail")
			a.Position, b.Position, a.Parent, b.Parent = V(0, 0, -1.1), V(0, 0, -3.1), p, p
			fil.Attachment0, fil.Attachment1, fil.Color, fil.LightInfluence, fil.Lifetime = a, b, ColorSequence.new(OS_), 0.6, 0.14
			fil.Transparency, fil.Parent = NumberSequence.new(0.72, 1), p
			task.spawn(function()
				local t0 = os.clock()
				repeat
					local u = math.min((os.clock() - t0) / 0.2, 1)
					p.CFrame = cadre * CFrame.new(-0.5, 0.2, 0.8) * CFrame.Angles(math.rad(14 - 26 * u), math.rad(-68 + 136 * u), 0)
					task.wait()
				until u >= 1
			end)
			entendre(9120972321, p, 0.7, 60)
			if touche then
				entendre(9119559518, choc(bout, vers, Color3.fromRGB(150, 122, 92), math.ceil(8 * peu)), 1, 90)
			end
		end
	end
end
-- Quelqu'un est assommé, voleur ou chasseur : des étoiles autour de sa tête. Soi-même : elles tournent devant les yeux, et la vue bascule.
function EFFETS.ko(perso, duree)
	if not (perso and perso.Parent) then
		return
	end
	local camera, moi = workspace.CurrentCamera, perso == joueur.Character
	local double = perso:FindFirstChild("Deguisement")
	double = double and double:FindFirstChild("Corps")
	local tete = double and double:FindFirstChild("Head") or perso:FindFirstChild("HumanoidRootPart")
	if not tete then
		return
	end
	UI.etoiles(function()
		if moi and joueur:GetAttribute("EnPartie") and joueur:GetAttribute("Statut") ~= "mort" then
			return (camera.CFrame * CFrame.new(0, 0.62, -2.6)).Position
		end
		return tete.Parent and tete.Position + Vector3.new(0, tete.Size.Y * 0.75, 0) or nil
	end, duree, moi and 0.55 or math.clamp(tete.Size.Y, 0.9, 1.7))
	if moi and UI.secousses then -- il voit le plafond un instant, puis revient
		local t0 = os.clock()
		RunService:BindToRenderStep("Assomme", Enum.RenderPriority.Camera.Value + 3, function()
			local t = os.clock() - t0
			if t > duree or camera.CameraType ~= Enum.CameraType.Custom then
				RunService:UnbindFromRenderStep("Assomme")
				return
			end
			local k = math.min(t / 0.3, (duree - t) / 0.5, 1)
			k = k * k * (3 - 2 * k)
			camera.CFrame = camera.CFrame * CFrame.new(0, -1.7 * k, 0) * CFrame.Angles(math.rad(26 * k), 0, math.rad(17 * k + math.sin(t * 4) * 3 * k))
		end)
	end
end
-- Ce qu'un voleur tient se voit dans sa main droite, chez tous les autres.
task.spawn(function()
	local tenus = {}
	while task.wait(0.15) do
		for j, m in tenus do
			if not (j.Parent and m[1].Parent and j:GetAttribute("Projectile") == m[2]) then
				m[1]:Destroy()
				tenus[j] = nil
			end
		end
		for _, j in Players:GetPlayers() do
			local nom = j ~= joueur and j:GetAttribute("EnPartie") and not j:GetAttribute("Cache") and j:GetAttribute("Projectile")
			local double = nom and not tenus[j] and j.Character and j.Character:FindFirstChild("Deguisement")
			double = double and double:FindFirstChild("Corps")
			local main, modele = double and double:FindFirstChild("RightHand"), nom and ReplicatedStorage:FindFirstChild("PortraitsPasChezMoi")
			modele = main and modele and modele:FindFirstChild(nom)
			if modele then
				local m = modele:Clone()
				m:PivotTo(main.CFrame * CFrame.new(0, -0.3, -0.15) * CFrame.Angles(math.rad(-90), 0, 0))
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") then
						local w = Instance.new("WeldConstraint")
						p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
						w.Part0, w.Part1, w.Parent = main, p, p
					end
				end
				m.Name, m.Parent = "EnMain", double
				tenus[j] = { m, nom }
			end
		end
	end
end)
effet.OnClientEvent:Connect(function(nom, ...)
	if nom == "attrape" then
		task.delay(0.4, function()
			if os.clock() - (UI.captureA or -99) > 2 or not UI.scene and not UI.bilan then -- la vraie scène n'est pas partie
				secourir()
			end
		end)
	end
	if EFFETS[nom] then
		EFFETS[nom](...)
	end
end)

-- Les signaux de la roue : une bulle au-dessus de la tête, visible à travers les murs, seulement entre ratons (et de tous au hall).
do
	local function montrer(j)
		local s = CONFIG.Signaux[1]
		local id = (j:GetAttribute("Signal") or ""):split(":")[1]
		for _, q in CONFIG.Signaux do
			s = q.id == id and q or s
		end
		local tete = j.Character and j.Character:FindFirstChild("Head")
		if id == "" or not tete or joueur:GetAttribute("EnPartie") and estCerf() or j:GetAttribute("EnPartie") ~= joueur:GetAttribute("EnPartie") or j == joueur and joueur:GetAttribute("EnPartie") then
			return
		end
		local vieille = tete:FindFirstChild("Signal")
		if vieille then
			vieille:Destroy()
		end
		local b = Instance.new("BillboardGui")
		b.Name, b.Size, b.StudsOffsetWorldSpace, b.AlwaysOnTop, b.Adornee = "Signal", UDim2.fromOffset(250, 44), Vector3.new(0, 3, 0), true, tete
		local sur = s.id == "danger" and H.ROUGE or s.id == "aide" and H.JAUNE or BLANC
		local f = bande(b, s.texte, 20, UDim2.fromScale(0.5, 0.5), CENTRE, sur, 28)
		icone(f, s.icone, 20, UDim2.new(0, 11, 0.5, 0))
		b.Parent = tete
		bond(f, 0.5)
		task.delay(3, b.Destroy, b)
	end
	local function suivre(j)
		j:GetAttributeChangedSignal("Signal"):Connect(function()
			montrer(j)
		end)
	end
	for _, j in Players:GetPlayers() do
		suivre(j)
	end
	Players.PlayerAdded:Connect(suivre)
end

local prochain = 0
RunService.Heartbeat:Connect(function()
	local h = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
	if os.clock() < prochain then -- quinze fois par seconde suffisent
		return
	end
	prochain = os.clock() + 1 / 15
	if legende ~= (os.clock() < legendeFin) then -- les noms des capacités : le temps de les apprendre
		legende = not legende
		for _, c in toutes do
			fondre(c.nomBande, legende and 0.1 or 1.2, legende and 0 or 1)
		end
	end
	if mire.Visible then
		local oui = viser() ~= nil
		if oui ~= (mire:GetAttribute("Prise") == true) then
			mire:SetAttribute("Prise", oui)
			UI.animer(mire, 0.1, { Size = UDim2.fromOffset(oui and 9 or 5, oui and 9 or 5), BackgroundColor3 = oui and UI.P.CHOIX or BLANC, BackgroundTransparency = oui and 0 or 0.35 })
		end
	end
	objectif.Visible = haut.Visible and etape.Text ~= "" and os.clock() < objectifFin
	if raton.Enabled and h then
		local or_ = tresor(h)
		retour.Visible = or_ ~= nil
		if or_ then
			local x, y, loin = autour(h, or_.Position)
			local haut_ = or_.Position.Y - h.Position.Y
			versRetour.Rotation = math.deg(math.atan2(x, -y))
			but.Text = "Trésor : " .. (math.abs(haut_) > 8 and (haut_ > 0 and "En haut" or "En bas") or math.floor(loin * 0.28 + 0.5) .. " m") -- un stud : 28 cm
		end
		majLueurs(h)
		majAir()
		if aTerre.Visible then
			local seul = true -- personne pour venir : on ne promet rien
			for _, j in Players:GetPlayers() do
				seul = seul and (j == joueur or j:GetAttribute("Role") ~= "intrus" or j:GetAttribute("Statut") ~= "actif")
			end
			espoir.Text = seul and "Il vient te chercher" or "Un copain peut te relever avant la capture"
			compteTerre.Text = "Debout dans " .. debout(joueur) .. " s"
		end
	elseif cerf.Enabled then
		if h then
			majSens(h)
		end
		majLueurs(h)
		majVision()
	end
end)
-- Un petit micro au-dessus de ceux qui ont la voix ouverte, au hall seulement : en partie, il trahirait les ratons.
task.spawn(function()
	while true do
		for _, j in Players:GetPlayers() do
			local ouvert = parle(j) and j ~= joueur and joueur:GetAttribute("EnPartie") ~= true and j.Character and j.Character:FindFirstChild("Head")
			if ouvert and not bulles[j] then
				local g = Instance.new("BillboardGui")
				g.Name, g.Adornee, g.Size, g.StudsOffsetWorldSpace, g.MaxDistance, g.ResetOnSpawn = "Micro", ouvert, UDim2.fromOffset(34, 34), Vector3.new(0, 3.2, 0), 70, false
				icone(g, "micro", 30, UDim2.fromScale(0.5, 0.5), nil, C.MOUSSE)
				g.Parent = joueur.PlayerGui
				bulles[j] = g
			elseif not ouvert and bulles[j] then
				bulles[j]:Destroy()
				bulles[j] = nil
			end
		end
		for j, g in bulles do
			if not j.Parent then
				g:Destroy()
				bulles[j] = nil
			end
		end
		task.wait(0.25)
	end
end)

-- Fin de manche, on oublie les prix affichés.
tableau:GetAttributeChangedSignal("EnManche"):Connect(function()
	for _, g in prix do
		g.Enabled = false
	end
end)

-- Les vraies matières des trois cartes : couleur, relief, rugosité (outils/matieres.py). Le serveur en charge le modèle après son départ (fin de Hub.luau) ; ici, on ne les pose que si toutes les images du lieu arrivent, sinon celles de Roblox restent.
-- Pour chaque matière : la teinte peinte dans l'image, puis les numéros des images. La pièce ne garde que l'écart entre sa couleur et cette teinte ; trop claire pour elle, elle reste comme avant.
local MATIERES = {
	nef = {
		Brick = { { 92, 94, 101 }, 125525505069420, 87506180804538, 83767927861721 },
		Marble = { { 62, 63, 68 }, 82413651570467, 71095294978705, 105074301988641 },
		Limestone = { { 82, 83, 88 }, 112471625605011, 138179955025917, 127540622488272 },
		Concrete = { { 82, 83, 88 }, 112471625605011, 138179955025917, 127540622488272 },
		Slate = { { 42, 45, 52 }, 107694975196419, 127232182984527, 86867727239977 },
	},
	sejour = {
		Carpet = { { 150, 30, 20 }, 126582930183873, 127062633465325, 78941216646818 },
		Plaster = { { 158, 124, 80 }, 128273220728940, 125982170693831, 101085124024431 },
		WoodPlanks = { { 64, 53, 43 }, 125472437147877, 79089461156814, 118294186051456 },
		Wood = { { 54, 42, 35 }, 112252515681724, 119439641984234, 88436777943804 },
		Brick = { { 76, 52, 42 }, 97201461157759, 120652603969898, 134038233909383 },
	},
	dedale = {
		Concrete = { { 146, 133, 92 }, 89507246058898, 84348265055136, 77371021955214 },
		Carpet = { { 88, 76, 52 }, 87513881392494, 78659585916726, 74466667218807 },
		Plaster = { { 104, 101, 88 }, 112326365446375, 110016812831792, 95534945923427 },
	},
}
task.spawn(function()
	local prets = {}
	local function charger(plan)
		local vues = {}
		for matiere, m in MATIERES[plan] do
			if not game:GetService("MaterialService"):WaitForChild(plan .. "_" .. matiere, 60) then
				return matiere .. " : Missing"
			end
			for k = 2, 4 do
				vues["rbxassetid://" .. m[k]] = true
			end
		end
		local reste, dit = {}, "?"
		for uri in vues do
			table.insert(reste, uri)
		end
		for essai = 1, 4 do
			local bons = {}
			pcall(function()
				game:GetService("ContentProvider"):PreloadAsync(reste, function(uri, etat)
					bons[uri] = etat == Enum.AssetFetchStatus.Success or nil
					dit = not bons[uri] and typeof(etat) == "EnumItem" and etat.Name .. " " .. tostring(uri) or dit
				end)
			end)
			for k = #reste, 1, -1 do
				if bons[reste[k]] then
					table.remove(reste, k)
				end
			end
			if #reste == 0 then
				return nil
			end
			task.wait(essai * 4)
		end
		return dit
	end
	local function poser(p, plan)
		if not p:IsA("BasePart") or p.MaterialVariant ~= "" or p.Transparency >= 1 then
			return
		end
		local m = MATIERES[plan][p.Material.Name]
		if plan == "nef" and p.Name == "Appareil" and p.Size.Y < 0.045 then -- les joints dessinés de l'ancien dallage
			p.Transparency = 1
			return
		elseif not m or math.max(p.Size.X, p.Size.Y, p.Size.Z) < 1 or p:IsA("MeshPart") and (p.TextureID ~= "" or p:FindFirstChildOfClass("SurfaceAppearance")) then
			return
		end
		local r, v, b = p.Color.R * 255 / m[1][1], p.Color.G * 255 / m[1][2], p.Color.B * 255 / m[1][3]
		if math.max(r, v, b) < 1.4 then
			p.MaterialVariant, p.Color = plan .. "_" .. p.Material.Name, Color3.new(math.min(r, 1), math.min(v, 1), math.min(b, 1))
		end
	end
	local suivie, lien = nil, nil
	while true do
		local plan, maison = tableau:GetAttribute("Plan"), workspace:FindFirstChild("Maison")
		if MATIERES[plan] and prets[plan] == nil then
			local mal = charger(plan)
			prets[plan] = not mal
			if mal then
				warn("Matières non posées, celles de Roblox restent : " .. plan .. ", " .. mal)
			end
		end
		-- La maison finit de changer de couleur avant le départ : on attend la partie. Ce qui arrive ensuite, en marchant, passe par le signal.
		if prets[plan] and maison and maison ~= suivie and tableau:GetAttribute("EnManche") and plan == tableau:GetAttribute("Plan") then
			suivie = maison
			if lien then
				lien:Disconnect()
			end
			lien = maison.DescendantAdded:Connect(function(p)
				task.defer(poser, p, plan)
			end)
			for n, p in maison:GetDescendants() do
				if n % 400 == 0 then
					task.wait()
				end
				poser(p, plan)
			end
		end
		task.wait(0.5)
	end
end)

-- La descente en ascenseur (Backrooms). Le serveur donne l'heure du départ et la durée (« ascenseur », Hub.luau) ; tout le reste se passe ici : les étages montent derrière les vitres, les chiffres défilent, la cabine tremble, une lampe lâche, puis les portes s'ouvrent.
task.spawn(function()
	local vue = nil
	local function descendre(cabine)
		local t0, duree = cabine:GetAttribute("Depart"), cabine:GetAttribute("Duree")
		local paliers, battants, lueurs, etages = {}, {}, {}, {}
		for _, p in cabine:GetDescendants() do
			if p.Name == "Palier" then
				table.insert(paliers, { p, p.Position })
			elseif p.Name == "Battant" then
				table.insert(battants, { p, p.Position, p:GetAttribute("Cote") })
			elseif p.Name == "Lueur" then
				table.insert(lueurs, { p, p.Brightness, p.Parent })
			elseif p.Name == "Etage" then
				table.insert(etages, p)
			end
		end
		local function maintenant()
			return workspace:GetServerTimeNow() - t0
		end
		local dedans = joueur:GetAttribute("EnPartie") == true
		local bruit = Instance.new("Sound")
		bruit.SoundId, bruit.Volume, bruit.Parent = "rbxassetid://" .. CONFIG.Effets.ascenseur, 0.9, workspace
		if dedans and CONFIG.Effets.ascenseur > 0 and duree > 3 then
			bruit:Play()
			bruit.TimePosition = math.max(maintenant() + 5.6 - duree, 0) -- la cloche tombe à l'ouverture
		end
		local dist, avant = 0, 0
		repeat
			local t = maintenant()
			local allure = math.clamp((duree - 0.3 - t) / 1.4, 0, 1) -- elle ralentit sur la fin
			dist += allure * math.clamp(t - avant, 0, 0.1) * 13
			avant = t
			for k, q in paliers do
				if q[1].Parent then
					q[1].Position = Vector3.new(q[2].X, q[2].Y - (k - 1) * 4 + (dist + k * 4) % 12 - 1, q[2].Z)
				end
			end
			local reste = math.clamp((duree - 0.4 - t) / (duree - 0.4), 0, 1)
			local dit = tostring(math.ceil(reste * 9))
			if t > duree - 1.5 and t < duree - 0.5 then -- il n'y a plus d'étage à cet endroit
				dit = ("%02d"):format(math.random(0, 99))
			end
			for _, e in etages do
				e.Text = dit
			end
			local noir = UI.secousses and t > duree - 2.1 and t < duree - 1.7
			for k, l in lueurs do
				local force = noir and 0.04 or UI.secousses and k == 1 and math.noise(t * 9, k) > 0.28 and 0.35 or 1
				l[1].Brightness = l[2] * force
				l[3].Transparency = noir and 0.85 or 0
			end
			if dedans and UI.secousses and t < duree then -- on la sent descendre, puis se poser
				local pose = math.max(1 - math.abs(t - duree + 0.3) / 0.25, 0)
				camera.CFrame += Vector3.new(math.noise(t * 11, 1) * 0.05, math.noise(t * 15, 2) * 0.09, 0) * allure + Vector3.new(0, -0.3 * pose, 0)
			end
			local u = math.clamp((t - duree) / 1.7, 0, 1)
			u = u * u * (3 - 2 * u)
			for _, q in battants do
				q[1].Position = q[2] + Vector3.new(q[3] * 4.9 * u, 0, 0)
			end
			RunService.RenderStepped:Wait()
		until maintenant() > duree + 1.8 or not cabine.Parent
		for _, l in lueurs do
			l[1].Brightness, l[3].Transparency = l[2], 0
		end
		task.wait(2)
		bruit:Destroy()
	end
	while true do
		local cabine = game:GetService("CollectionService"):GetTagged("Ascenseur")[1]
		if cabine and cabine ~= vue and cabine:GetAttribute("Depart") then
			vue = cabine
			if not cabine:GetAttribute("Ouvert") then
				local ok, dit = pcall(descendre, cabine)
				if not ok then
					warn("Ascenseur : " .. tostring(dit))
				end
			end
		end
		task.wait(0.1)
	end
end)
