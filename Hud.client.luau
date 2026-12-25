-- Trash Bandits — les deux HUD (StarterPlayer > StarterPlayerScripts, LocalScript nommé « Hud »).
-- Même ossature pour les deux rôles : temps, butin et alerte en haut, l'objectif à droite, les capacités en bas, les sens à gauche.
-- Le centre reste libre. L'objectif et les alertes se montrent quand ils changent, puis s'effacent ; le danger, lui, reste sur les bords de l'écran.
-- Pas de plaque ni de personnage : du texte clair et des traits fins, posés sur l'image que ses bords noirs rendent lisible.
-- Tout se lit dans les attributs publiés par le serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UI = require(ReplicatedStorage:WaitForChild("Interface"))
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local P, R, bande, teinter = UI.P, UI.R, UI.bande, UI.teinter -- ruban : court et sûr ; papier : une phrase
local C, H, cadre, icone, arrondir, animer, gauche = UI.C, UI.H, UI.cadre, UI.icone, UI.arrondir, UI.animer, UI.gauche

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera
local tableau = ReplicatedStorage:WaitForChild("PartieEnCours")
local effet = ReplicatedStorage:WaitForChild("PasChezMoi"):WaitForChild("Effet")
local REBOND, CENTRE = Enum.EasingStyle.Back, Vector2.new(0.5, 0.5)
-- Quatre tailles de texte, une seule marge.
local GEANT, GROS, MOYEN, PETIT, MARGE = 42, 27, 20, 17, 28

local function mot(parent, contenu, taille, position, corps, couleur, ancre)
	local t = UI.texte(parent, contenu, taille, position, corps, couleur or H.OS, UI.HUD)
	t.AnchorPoint, t.UIStroke.Thickness = ancre or Vector2.zero, math.clamp(corps / 14, 1.2, 2.2)
	return t
end
local function groupe(parent, taille, position, ancre)
	return cadre(parent, { Size = taille, Position = position, AnchorPoint = ancre or CENTRE, BackgroundTransparency = 1 })
end
-- Le dessin gaufré dans une étiquette, à l'encre de son texte.
local function graver(hote, nom, sur)
	UI.dessiner(hote, nom, nil, sur == R.JAUNE and P.ENCRE or H.OS, sur)
end
local function fondre(f, duree, vers, style, sens) -- efface ou rend une étiquette entière
	animer(f, duree, { BackgroundTransparency = vers }, style, sens)
	local t = f:FindFirstChildOfClass("TextLabel")
	animer(t, duree, { TextTransparency = vers }, style, sens)
	animer(t.UIStroke, duree, { Transparency = math.max(vers, 0.45) }, style, sens)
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
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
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
	bandes[y] = UI.voile(nuit, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.3), Visible = false }, y == 0 and 90 or -90, { { 0, 0.12 }, { 0.5, 0.62 }, { 1, 1 } })
end
local haut = groupe(commun, UDim2.fromOffset(460, 96), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0))
local tempsBande, temps = bande(haut, "5:00", 34, UDim2.new(0.5, 0, 0, 0), Vector2.new(0.5, 0))
local rangeeButin = groupe(haut, UDim2.fromOffset(300, 32), UDim2.new(0.5, 0, 0, 72))
local objectif, objectifFin = groupe(commun, UDim2.fromOffset(260, 60), UDim2.new(), Vector2.new(1, 0)), 0
objectif.Visible = false
local billet = UI.matiere(objectif, "note", { Size = UDim2.new(1, 0, 1, 12), BackgroundColor3 = P.PAPIER, BackgroundTransparency = CONFIG.Images.note == 0 and 0 or 1, ZIndex = 0 }, Rect.new(24, 24, 616, 120)) -- une note déchirée ; jaune quand c'est une aide
local function montrerObjectif() -- huit secondes pour le chasseur ; pour un raton, elle reste
	objectifFin = estCerf() and os.clock() + 8 or math.huge
	bond(objectif, 1.06)
end
local etape -- le texte de la consigne
local conseil, conseilFin = nil, 0 -- l'aide des premières parties, écrite à la place de la consigne
local function tailleObjectif() -- une ligne si elle tient, sinon deux
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local long = conseil or etape.Text:find("\n", 1, true) -- une aide, ou les premiers pas et leur titre
	objectif.Size = long and UDim2.fromOffset(tactile and 430 or 300, tactile and 66 or 112) or UDim2.fromOffset(tactile and 430 or 286, (tactile and #etape.Text < 44 or #etape.Text < 26) and 40 or (tactile or #etape.Text < 46) and 62 or 88)
	billet.ImageColor3 = long and Color3.fromRGB(255, 226, 132) or Color3.new(1, 1, 1)
end
etape = UI.texte(objectif, "", UDim2.fromOffset(212, 46), UDim2.fromOffset(12, 7), 23, P.ENCRE, UI.HUD)
etape.TextWrapped = true
local butins, livresVus = {}, 0
-- Premiers pas : `Debutant` est posé par le Menu quand la fiche dit que ce compte n'a pas fini les siens.
local pasFaits, pasVu = {}, 0
local function pasEnCours()
	if not joueur:GetAttribute("Debutant") or joueur:GetAttribute("Role") ~= "intrus" then
		return nil
	end
	for k, q in CONFIG.PremiersPas do
		if not pasFaits[q.fait] then
			return k, q
		end
	end
	return nil
end
local function majEtape()
	local livres, quota = tableau:GetAttribute("Livres") or 0, tableau:GetAttribute("Quota") or 0
	if joueur:GetAttribute("Consigne") then -- en cage : la consigne passe avant l'aide
		conseil = nil
	end
	local t = conseil or joueur:GetAttribute("Consigne")
	if not t and estCerf() then
		t = quota > 0 and quota - livres == 1 and "Un objet de plus et ils gagnent" or "Protège ton butin"
	elseif not t then
		local pris = 0
		for _, b in (joueur:GetAttribute("Sac") or ""):split("|") do
			pris += tonumber(b:split(":")[2]) or 0
		end
		-- Toujours une phrase : à l'essai, la flèche seule ne suffisait pas à comprendre quoi faire.
		local n, pas = pasEnCours()
		if pris > 0 then
			pasFaits.prendre = true
			n, pas = pasEnCours()
		end
		if pas and pris < (joueur:GetAttribute("SacMax") or CONFIG.Places) then
			local i, dire = UserInputService.PreferredInput, UI.langue == "en" and UI.traduire or function(x)
				return x
			end
			t = dire("Premiers pas " .. n .. " / " .. #CONFIG.PremiersPas) .. "\n" .. dire(pas.texte):gsub("{(%w+)}", function(nom)
				return dire(CONFIG.Touches[nom][i == Enum.PreferredInput.Touch and 3 or i == Enum.PreferredInput.Gamepad and 2 or 1])
			end)
		end
		if n and n ~= pasVu then
			pasVu = n
			bond(objectif, 1.15)
		end
		t = t or pris >= (joueur:GetAttribute("SacMax") or CONFIG.Places) and "Sac plein : tu brilles ! File à la camionnette" or pris > 0 and "Porte ton butin aux camionnettes, derrière la maison" or "Cherche ce qui brille en or sous ta lampe"
	end
	if UI.lu(etape) ~= t then
		etape.Text = t
		tailleObjectif()
		montrerObjectif()
	end
end
-- Une case par objet à sortir, sur l'étiquette sous le temps : jaune quand les ratons l'ont livré, rouge quand le chasseur l'a perdu.
local compte
local function majButins()
	local livres, quota = tableau:GetAttribute("Livres") or 0, tableau:GetAttribute("Quota") or 0
	if #butins ~= quota then
		rangeeButin:ClearAllChildren()
		table.clear(butins)
		local f
		f, compte = bande(rangeeButin, livres .. "/" .. quota, 20, UDim2.fromScale(0.5, 0.5), CENTRE, nil, 14 + quota * 15)
		for k = 1, quota do
			butins[k] = cadre(f, { AnchorPoint = CENTRE, Position = UDim2.new(0, 5 + k * 15, 0.5, 0), Size = UDim2.fromOffset(11, 14), BackgroundColor3 = H.ETEINT, ZIndex = 2 })
			arrondir(butins[k], 1, 0)
		end
	end
	if compte then
		compte.Text = livres .. "/" .. quota
	end
	for k, b in butins do
		b.BackgroundColor3 = k > livres and Color3.fromRGB(66, 62, 60) or estCerf() and H.ROUGE or H.JAUNE
		if k <= livres and k > livresVus then
			bond(b, 2)
		end
	end
	livresVus = livres
	majEtape()
end
for _, a in { "Livres", "Quota" } do
	tableau:GetAttributeChangedSignal(a):Connect(majButins)
end
joueur:GetAttributeChangedSignal("Allure"):Connect(function()
	if joueur:GetAttribute("Allure") == "discret" and pasEnCours() then
		task.delay(1.5, function() -- le temps de sentir la différence
			if joueur:GetAttribute("Allure") == "discret" and not pasFaits.discret then
				pasFaits.discret = true
				majEtape()
			end
		end)
	end
end)
for _, a in { "Debutant", "Consigne", "Sac", "SacMax" } do
	joueur:GetAttributeChangedSignal(a):Connect(majEtape)
end

-- Hors manche : une ligne d'état, dans le style de la place.
local statut = UI.feuille(commun, UDim2.fromOffset(440, 44), UDim2.new(0.5, 0, 0, 10), Vector2.new(0.5, 0))
local statutTexte = UI.texte(statut, "", UDim2.new(1, -28, 0.7, 0), UDim2.new(0, 14, 0.17, 0), 25, P.ENCRE, UI.HUD)

-- Une seule ligne d'alerte, sous l'étape : elle arrive avec un petit rebond et s'efface.
local alerte = groupe(commun, UDim2.fromOffset(720, 40), UDim2.new(0.5, 0, 0, 160))
alerte.Visible = false
local alerteBande, alerteTexte = bande(alerte, "", 25, UDim2.fromScale(0.5, 0.5), CENTRE)
local jeton = 0

local EFFETS = {}
function EFFETS.alerte(contenu, couleur, duree)
	jeton += 1
	local ici = jeton
	alerteTexte.Text, alerte.Visible = contenu, true
	teinter(alerteBande, couleur.R > 0.6 and couleur.G < 0.45 and R.ROUGE or couleur.R > 0.8 and couleur.B < 0.5 and R.JAUNE or couleur.G > couleur.R + 0.15 and R.VERT or R.NOIR)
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

function EFFETS.sursaut() -- le cerf du portail a ouvert les yeux : la vue roule un instant, la visée ne bouge pas
	if not UI.secousses then
		return
	end
	local debut = os.clock()
	RunService:BindToRenderStep("Sursaut", Enum.RenderPriority.Camera.Value + 4, function()
		local t = os.clock() - debut
		if t > 0.7 then
			RunService:UnbindFromRenderStep("Sursaut")
			return
		end
		camera.CFrame *= CFrame.Angles(0, 0, math.rad(math.noise(t * 22, 4) * 9 * (1 - t / 0.7)))
	end)
end
function EFFETS.aide(id) -- {touche} devient celle de l'appareil en main
	local prefere = UserInputService.PreferredInput
	local n = prefere == Enum.PreferredInput.Touch and 3 or prefere == Enum.PreferredInput.Gamepad and 2 or 1
	conseil, conseilFin = CONFIG.Aides[id]:gsub("{(%w+)}", function(nom)
		return CONFIG.Touches[nom][n]
	end), os.clock() + 10
	majEtape()
	objectifFin = conseilFin
end

local AMBRE = H.JAUNE:Lerp(H.ROUGE, 0.3)
-- Une capacité, la même pour les deux rôles : l'icône et sa touche ; un chiffre et un filet prennent sa place pendant la recharge. Le nom s'efface une fois lu.
-- `bouton` : le bouton tactile (script Client) dans lequel elle s'installe quand on joue au doigt.
local toutes, legende, legendeFin = {}, true, 0
local function capacite(parent, nom, dessin, lettre, x, manette, bouton)
	local t = groupe(parent, UDim2.fromOffset(78, 78), UDim2.new(0.5, x * 0.86, 1, -MARGE - 34))
	local c = { cadre = t, place = t.Position, parent = parent, dessin = dessin, manette = manette, bouton = bouton }
	c.fond = groupe(t, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	c.tuile = UI.plastique(cadre(c.fond, { AnchorPoint = CENTRE, Position = UDim2.new(0.5, 0, 0.5, -4), Size = UDim2.fromOffset(58, 58) }), R.NOIR)
	arrondir(c.tuile, 3, 0)
	c.nomBande, c.nom = bande(c.fond, nom, 14, UDim2.new(0.5, 0, 0, -14), CENTRE)
	c.image = icone(t, "", 36, UDim2.fromScale(0.5, 0.5))
	UI.dessiner(c.image, "h_" .. dessin, nil, H.OS, R.NOIR)
	c.toucheBande, c.touche = bande(c.fond, lettre, 14, UDim2.new(0.5, 0, 0.5, 29), CENTRE, R.JAUNE)
	c.dessinTouche = cadre(c.fond, { Classe = "ImageLabel", AnchorPoint = CENTRE, Position = UDim2.new(0.5, 0, 0.5, 29), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, ZIndex = 3 })
	c.disque = cadre(t, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 36), BackgroundTransparency = 1, Visible = false })
	c.compte = mot(t, "", UDim2.fromOffset(46, 34), UDim2.fromScale(0.5, 0.5), 32, H.OS, CENTRE)
	c.compte.FontFace = UI.BANDE
	c.plein, c.barre = jauge(t, 46, 4, UDim2.new(0.5, 0, 0.5, 18), CENTRE, H.OS)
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
		UI.dessiner(c.image, "h_" .. c.dessin, nil, couleur, R.NOIR)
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
	colorer(c, (active or montree) and (c.accent or H.JAUNE) or reste > 0 and H.ETEINT or H.OS)
	if c.attend and reste <= 0 then -- de nouveau prête
		bond(c.image, 1.4)
	end
	c.attend = reste > 0
end

local function debout(j) -- secondes avant qu'un raton à terre se relève
	return math.max(0, math.ceil((j:GetAttribute("DeboutA") or 0) - workspace:GetServerTimeNow()))
end
-- Ce qui arrive à un raton : une phrase courte et sa couleur. Les deux HUD le disent avec les mêmes mots. Rien s'il va bien.
local function etatDe(j)
	local s = j:GetAttribute("Statut") or "actif"
	return s == "actif" and "" or s == "aterre" and "à terre, " .. debout(j) .. " s" or s == "cage" and "en cage" or s == "attrape" and "éliminé" or "parti",
		s == "aterre" and H.JAUNE or s == "cage" and H.OS or H.CENDRE
end
local function ratons()
	local l = {}
	for _, j in Players:GetPlayers() do
		if j:GetAttribute("Role") == "intrus" and j:GetAttribute("Statut") then
			table.insert(l, j)
		end
	end
	table.sort(l, function(a, b)
		return a.UserId < b.UserId
	end)
	return l
end

---------------------------------------------------------------- HUD des ratons

local raton = ecranHud("HudRaton")
-- L'équipe, en haut à gauche : une étiquette par raton. Noire, il va bien ; jaune, en cage ; grise, éliminé ou parti. La sienne d'abord, rouge s'il est blessé.
local equipe = groupe(raton, UDim2.fromOffset(300, 140), UDim2.new(), Vector2.zero)
local etiquettes, equipeVue = {}, ""
for k = 1, CONFIG.JoueursMax - 1 do
	local f, t = bande(equipe, "", 19, UDim2.fromOffset(0, (k - 1) * 33), nil, nil, 32)
	etiquettes[k] = { cadre = f, texte = t, coeur = icone(f, "", 17, UDim2.new(0, 17, 0.5, 0)) }
end
local function majEquipe()
	local l, blesse = ratons(), (joueur:GetAttribute("Vie") or CONFIG.Vies) < CONFIG.Vies
	table.sort(l, function(a, b)
		return a == joueur and b ~= joueur or b ~= joueur and a ~= joueur and a.UserId < b.UserId
	end)
	local vue = {}
	for k, e in etiquettes do
		local j, dit, couleur = l[k], "", R.NOIR
		if j then
			local etat = etatDe(j)
			local s = j:GetAttribute("Statut") or "actif"
			couleur = s == "cage" and R.JAUNE or s == "aterre" and R.ROUGE or s ~= "actif" and R.GRIS or j == joueur and blesse and R.ROUGE or R.NOIR
			etat = etat == "" and j == joueur and blesse and "blessé" or etat
			dit = (#l > 1 or etat ~= "") and (j == joueur and "Toi" or j.DisplayName) .. (etat ~= "" and " : " .. etat or "") or ""
		end
		vue[k] = dit
		if UI.lu(e.texte) ~= dit then
			e.texte.Text = dit
		end
		if e.couleur ~= couleur then
			teinter(e.cadre, couleur)
			graver(e.coeur, "h_coeur", couleur)
			if e.couleur and couleur ~= R.NOIR then
				bond(e.cadre, 1.2)
			end
			e.couleur = couleur
		end
	end
end
-- Le sommeil du chasseur, sous le temps : l'œil s'ouvre à mesure que la jauge monte. Réveillé, elle disparaît.
local sommeil = UI.plastique(cadre(raton, { AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.fromOffset(344, 36) }), R.NOIR)
arrondir(sommeil, 2, 0)
local sommeilMot = Instance.new("TextLabel")
sommeilMot.BackgroundTransparency, sommeilMot.FontFace, sommeilMot.TextSize, sommeilMot.TextXAlignment, sommeilMot.Text = 1, UI.BANDE, 17, Enum.TextXAlignment.Left, ""
sommeilMot.Size, sommeilMot.Position = UDim2.new(0, 190, 1, 0), UDim2.fromOffset(12, 0)
sommeilMot:SetAttribute("Capitales", true)
sommeilMot.Parent = sommeil
local sommeilPlein, sommeilFond = jauge(sommeil, 144, 12, UDim2.new(1, -12, 0.5, 0), Vector2.new(1, 0.5), H.OS)
sommeilFond.BackgroundColor3 = Color3.fromRGB(66, 62, 60)
for _, x in { 0.34, 0.68 } do -- les deux seuils : il remue, puis il va se réveiller
	cadre(sommeilFond, { AnchorPoint = CENTRE, Position = UDim2.fromScale(x, 0.5), Size = UDim2.fromOffset(2, 18), BackgroundColor3 = R.NOIR, ZIndex = 3 })
end
local sommeilVu = 0
local function majSommeil()
	local z = tableau:GetAttribute("Sommeil")
	sommeil.Visible = z ~= nil
	if z then
		sommeilMot.Text = z < 34 and "Il dort" or z < 68 and "Il remue…" or "Il va se réveiller !"
		sommeilMot.TextColor3 = z < 34 and H.OS or z < 68 and H.JAUNE or Color3.fromRGB(255, 96, 82)
		animer(sommeilPlein, 0.15, { Size = UDim2.fromScale(z / 100, 1), BackgroundColor3 = sommeilMot.TextColor3 })
		if z > sommeilVu + 5 then
			bond(sommeil, 1.12)
		end
		sommeilVu = z
	end
end
tableau:GetAttributeChangedSignal("Sommeil"):Connect(majSommeil)
majSommeil()
do -- Tant qu'il dort, la maison respire avec lui : la lumière baisse à chaque inspiration. Plus sa jauge monte, plus c'est rapide et profond. Un joueur attentif sent venir le réveil sans lire l'écran.
	local souffle = Instance.new("ColorCorrectionEffect")
	souffle.Name, souffle.Enabled, souffle.Parent = "SouffleMaison", false, game:GetService("Lighting")
	local phase, force = 0, 0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		local z = tableau:GetAttribute("Sommeil")
		local dedans = z and joueur:GetAttribute("EnPartie") and joueur:GetAttribute("Role") == "intrus"
		local but = dedans and (0.35 + 0.65 * z / 100) * (UI.secousses and 1 or 0.4) or 0
		force += (but - force) * math.min(dt * 2, 1)
		souffle.Enabled = force > 0.02
		if souffle.Enabled then
			phase += dt * math.pi * 2 / (4.8 - (z or 0) * 0.029)
			local creux = (0.5 - 0.5 * math.cos(phase)) ^ 2
			souffle.Brightness, souffle.Contrast, souffle.Saturation = -0.055 * creux * force, 0.10 * creux * force, -0.28 * creux * force
		end
	end)
end
-- Capacités, avec leurs touches.
local tuiles = { frapper = capacite(raton, "Lancer", "lancer", "Clic", 0, Enum.KeyCode.ButtonR2, "Frapper") } -- le raton n'a que ce qu'il ramasse
local function majMain() -- rien dans les pattes, rien à l'écran
	tuiles.frapper.cadre.Visible = tuiles.frapper.rond or joueur:GetAttribute("Projectile") ~= nil
end
au("Projectile", majMain)

-- Souffle et bruit qu'on fait : ils vont ensemble, courir coûte l'un et trahit l'autre.
local marche = groupe(raton, UDim2.fromOffset(300, 20), UDim2.new())
local pasBande, pasTexte = bande(marche, "", 17, UDim2.fromOffset(150, -20), CENTRE)
local fondSouffle = UI.plastique(cadre(marche, { AnchorPoint = CENTRE, Position = UDim2.fromOffset(150, 10), Size = UDim2.fromOffset(232, 16) }), R.NOIR)
arrondir(fondSouffle, 2, 0)
local souffle = jauge(fondSouffle, 222, 6, UDim2.fromScale(0.5, 0.5), CENTRE, H.OS)
au("Endurance", function()
	local e = joueur:GetAttribute("Endurance") or 100
	animer(souffle, 0.12, { Size = UDim2.fromScale(e / 100, 1), BackgroundColor3 = e < 25 and H.ROUGE or H.OS })
	fondSouffle.Visible = e < 100 -- plein, il n'apprend rien
end)
local function majPas()
	local a, porte = joueur:GetAttribute("Allure"), joueur:GetAttribute("Porte")
	local seul = porte and porte:sub(-1) == "1"
	local vu, fuite = joueur:GetAttribute("Revele"), joueur:GetAttribute("Fuite")
	pasTexte.Text = vu and "Tu brilles, il te voit !" or seul and "Trop lourd, tout craque" or fuite and "La peur te donne des ailes" or a == "sprint" and "On t'entend" or a == "discret" and "Silencieux" or "" -- marcher est normal : rien à dire
	teinter(pasBande, not vu and not seul and fuite and R.JAUNE or (vu or seul or a == "sprint") and R.ROUGE or R.NOIR)
end
au("Allure", majPas)
au("Porte", majPas)
au("Revele", majPas)
au("Fuite", majPas)

-- Le sac : sa valeur, puis une case par place. Le nom et le prix de l'objet passent au-dessus quand on le ramasse.
local sac = UI.plastique(cadre(raton, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -MARGE, 1, -MARGE), Size = UDim2.fromOffset(200, 46) }), R.NOIR)
arrondir(sac, 2, 0)
local echelleSac = Instance.new("UIScale")
echelleSac.Parent = sac
local function chiffre(taille, px, x)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency, t.FontFace, t.TextSize, t.Text, t.Size, t.AnchorPoint, t.Position, t.TextXAlignment = 1, UI.BANDE, px, "", UDim2.fromOffset(taille, 40), Vector2.new(1, 0.5), UDim2.new(1, x, 0.5, 0), Enum.TextXAlignment.Right
	t:SetAttribute("Capitales", true)
	t.Parent = sac
	return t
end
local sacValeur, sacCompte = chiffre(80, 27, -14), chiffre(50, 19, -98)
local cases = {}
local prisBande, nomPris = bande(raton, "", 18, UDim2.new(1, -MARGE, 1, -MARGE - 54), Vector2.new(1, 1))
local sacVu = 0
local function majSac()
	local max = joueur:GetAttribute("SacMax") or CONFIG.Places
	local objets, pris, total = {}, 0, 0
	for _, b in (joueur:GetAttribute("Sac") or "") ~= "" and joueur:GetAttribute("Sac"):split("|") or {} do
		local nom, places, valeur = table.unpack(b:split(":"))
		table.insert(objets, { nom, tonumber(places), tonumber(valeur) })
		pris += tonumber(places)
		total += tonumber(valeur)
	end
	for k, objet in objets do
		if k == #objets and pris > sacVu then
			nomPris.Text = objet[1] .. ", $" .. objet[3] .. (objet[2] > 1 and ", " .. objet[2] .. " places" or "")
			teinter(prisBande, R.NOIR)
			fondre(prisBande, 0.05, 0)
			task.delay(0.1, fondre, prisBande, 3, 1, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
	end
	local gros = joueur:GetAttribute("Porte") -- le gros lot ne va pas dans le sac : son nom et son prix restent au-dessus tant qu'on le tient
	if gros then
		local q = gros:split(":")
		local copie = "Dans les pattes : " .. q[1] .. ", $" .. q[2]
		if UI.lu(nomPris) ~= copie then
			nomPris.Text = copie
			teinter(prisBande, R.JAUNE)
			bond(prisBande, 1.15)
		end
		fondre(prisBande, 0.1, 0)
	elseif UI.lu(nomPris):sub(1, 16) == "Dans les pattes " then
		nomPris.Text = ""
	end
	local plein = pris >= max
	local encre = plein and P.ENCRE or H.OS
	sac.BackgroundColor3 = plein and R.JAUNE or R.NOIR
	sacCompte.Text, sacCompte.TextColor3 = pris .. "/" .. max, encre
	sacValeur.Text = total > 0 and "$" .. total or "vide"
	sacValeur.TextColor3 = plein and P.ENCRE or total > 0 and H.JAUNE or H.CENDRE
	while #cases < max do
		local c = cadre(sac, { AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(13, 22), BackgroundColor3 = H.OS })
		arrondir(c, 1, 1, H.OS)
		table.insert(cases, c)
	end
	sac.Size = UDim2.fromOffset(max * 18 + 156, 46)
	for k, c in cases do
		c.Visible, c.Position = k <= max, UDim2.new(0, 14 + (k - 1) * 18, 0.5, 0)
		c.BackgroundTransparency, c.BackgroundColor3, c.UIStroke.Color = k <= pris and 0 or 1, encre, encre
		c.UIStroke.Transparency = k <= pris and 0 or 0.55
		if k <= pris and k > sacVu then
			bond(c, 2)
		end
	end
	sacVu = pris
end
au("Sac", majSac)
au("SacMax", majSac)
au("Porte", majSac)

-- Le plan : quelques traits, la rue en haut, la camionnette en bas.
local plan = groupe(raton, UDim2.fromOffset(150, 176), UDim2.new(), Vector2.new(1, 0))
UI.matiere(plan, "papier", { Position = UDim2.fromOffset(4, -4), Size = UDim2.fromOffset(142, 176), BackgroundColor3 = P.PAPIER, BackgroundTransparency = 0, ImageColor3 = Color3.fromRGB(214, 210, 204), ScaleType = Enum.ScaleType.Crop, ZIndex = 0 })
local ECHELLE = 0.9 -- pixels par stud
local function surCarte(p)
	return UDim2.fromOffset(75 - math.clamp(p.X, -60, 60) * ECHELLE, 64 - math.clamp(p.Z, -100, 58) * ECHELLE)
end
do
	local T = CONFIG.TailleCase
	arrondir(cadre(plan, { AnchorPoint = CENTRE, Position = surCarte(Vector3.zero), Size = UDim2.fromOffset(CONFIG.Colonnes * T * ECHELLE + 4, CONFIG.Rangees * T * ECHELLE + 4), BackgroundTransparency = 1 }), 1, 2, P.ENCRE)
	for c = 1, CONFIG.Colonnes do
		for l = 1, CONFIG.Rangees do
			local p = Vector3.new((c - (CONFIG.Colonnes + 1) / 2) * T, 0, (l - (CONFIG.Rangees + 1) / 2) * T)
			cadre(plan, { AnchorPoint = CENTRE, Position = surCarte(p), Size = UDim2.fromOffset(T * ECHELLE - 2, T * ECHELLE - 2), BackgroundColor3 = P.ENCRE, BackgroundTransparency = c == 2 and 1 or 0.8 }) -- le couloir se voit mieux
		end
	end
	UI.imprime(plan, "h_camion", 34, surCarte(CONFIG.Decharge))
end
local moi = groupe(plan, UDim2.fromOffset(24, 24), UDim2.new())
moi.ZIndex = 5
UI.dessiner(icone(moi, "", 22, UDim2.fromScale(0.5, 0.5)), "h_fleche", nil, P.ROUGE, P.PAPIER)
-- L'œil au trésor (outil offert par un rang) : une flèche autour de nous sur le plan, et la pastille du retour tant que le sac est vide.
local filon = groupe(plan, UDim2.fromOffset(58, 58), UDim2.new())
filon.ZIndex, filon.Visible = 5, false
arrondir(cadre(filon, { AnchorPoint = CENTRE, Position = UDim2.fromOffset(29, 9), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = P.FLUO }), 9, 0)
UI.dessiner(icone(filon, "", 14, UDim2.fromOffset(29, 9)), "h_fleche", nil, P.ENCRE, P.FLUO)
local function tresor() -- le plus cher que le sac peut encore prendre
	local mieux, valeur, libre = nil, 0, (joueur:GetAttribute("SacMax") or CONFIG.Places) - sacVu
	for _, o in joueur:GetAttribute("Outil") == "outil_oeil" and game:GetService("CollectionService"):GetTagged("Butin") or {} do
		local v = o:GetAttribute("Valeur") or 0
		if v > valeur and (o:GetAttribute("Places") or 1) <= libre then
			mieux, valeur = o, v
		end
	end
	return mieux
end
local points = {} -- [joueur] = point d'un copain
local function repere(couleur, diametre)
	local p = cadre(plan, { AnchorPoint = CENTRE, Size = UDim2.fromOffset(diametre, diametre), BackgroundColor3 = couleur, ZIndex = 4 })
	arrondir(p, diametre, 1, P.PAPIER)
	return p
end

-- Le retour : une flèche vers la camionnette et sa distance, seulement quand le sac a quelque chose à livrer.
local retour, but = bande(raton, "", 20, UDim2.new(0, MARGE, 1, -MARGE), Vector2.new(0, 1), nil, 40)
local versRetour = icone(retour, "", 22, UDim2.new(0, 21, 0.5, 0))
graver(versRetour, "h_fleche", R.NOIR)

-- Où se trouve `position` pour celui qui regarde : à droite, vers le bas de l'écran, distance.
local function autour(h, position)
	local v = camera.CFrame.LookVector
	local avant = Vector3.new(v.X, 0, v.Z).Unit
	local d = (position - h.Position) * Vector3.new(1, 0, 1)
	return d:Dot(avant:Cross(Vector3.yAxis)), -d:Dot(avant), d.Magnitude
end

-- Le danger ne s'écrit pas : les bords, le cœur, le souffle et la caméra le disent (script Client).

-- Repéré : le cerf vient de nous entendre.
local repereBande = bande(raton, "Repéré !", 44, UDim2.fromScale(0.5, 0.34), CENTRE, R.ROUGE)
fondre(repereBande, 0, 1)
function EFFETS.entendu()
	fondre(repereBande, 0.04, 0)
	repereBande.Rotation = -4
	bond(repereBande, 1.5)
	task.delay(0.5, fondre, repereBande, 0.8, 1, Enum.EasingStyle.Quint)
end
-- Dépôt : la valeur s'envole vers les baluchons du haut.
function EFFETS.livre(total)
	if joueur:GetAttribute("Debutant") then
		pasFaits.livrer = true
		joueur:SetAttribute("Debutant", nil)
		ReplicatedStorage:WaitForChild("PasChezMoi"):WaitForChild("Action"):FireServer("reglage", { "pas", true })
		majEtape()
	end
	UI.son(93529351909119, 0.8)
	local f = bande(raton, "+$" .. total, 60, UDim2.fromScale(0.5, 0.5), CENTRE, R.JAUNE)
	f.Rotation = -3
	bond(f, 1.5)
	task.wait(0.7)
	animer(f, 0.6, { Position = UDim2.new(0.5, 0, 0, 80) })
	fondre(f, 0.6, 1)
	task.wait(0.6)
	f:Destroy()
end

-- Le Cerveau voit le butin et son prix : partout avec sa capacité, tout près sinon.
local prix = {}
local function montrerPrix(objet, duree)
	if prix[objet] or not objet:IsA("BasePart") then
		return
	end
	local g = Instance.new("BillboardGui")
	g.Name, g.Adornee, g.AlwaysOnTop, g.Size, g.StudsOffsetWorldSpace, g.ResetOnSpawn = "Prix", objet, true, UDim2.fromOffset(90, 44), Vector3.new(0, 2, 0), false
	bande(g, "$" .. objet:GetAttribute("Valeur"), 22, UDim2.fromScale(0.5, 0.5), CENTRE, R.JAUNE)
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
			local p = repere(P.FLUO, 11)
			p.Position = surCarte(objet.Position)
			bond(p, 2)
			task.delay(12, p.Destroy, p)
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

-- Qui on est. Pas de cœurs : le cerf n'en a pas.
local nomBande, nomChasseur = bande(cerf, "Le cerf", 21, UDim2.new())
-- Quelqu'un est près, sans dire où : trois barres sous son nom, une à moins de 48 studs, deux à moins de 28, trois, rouges, à moins de 14.
local approche, approcheMot = bande(cerf, "", 17, UDim2.new(), nil, nil, 52)
local barres, approcheVue = {}, 0
for k = 1, 3 do
	barres[k] = cadre(approche, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, -2 + k * 12, 1, -6), Size = UDim2.fromOffset(8, 3 + k * 4), BackgroundColor3 = H.ETEINT })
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

-- Les ratons, un par ligne : leur nom, et ce qui leur arrive.
local proies = groupe(cerf, UDim2.fromOffset(300, 110), UDim2.new(1, -MARGE, 0, 16), Vector2.new(1, 0))
local places = {}
for k = 1, CONFIG.JoueursMax - 1 do
	local g = groupe(proies, UDim2.fromOffset(300, 30), UDim2.fromOffset(0, (k - 1) * 33), Vector2.zero)
	local f, t = bande(g, "", 19, UDim2.fromScale(1, 0), Vector2.new(1, 0))
	places[k] = { cadre = g, bande = f, texte = t }
end
local function majProies()
	local l = ratons()
	for k, p in places do
		local j = l[k]
		p.cadre.Visible = j ~= nil
		if j then
			local s = j:GetAttribute("Statut") or "actif"
			local etat = etatDe(j)
			local dit = j.DisplayName .. (etat ~= "" and " : " .. etat or "")
			if UI.lu(p.texte) ~= dit then
				p.texte.Text = dit
			end
			if p.vu ~= s then
				teinter(p.bande, s == "cage" and R.JAUNE or s == "aterre" and R.ROUGE or s ~= "actif" and R.GRIS or R.NOIR)
				bond(p.bande, 1.1)
				p.vu = s
			end
		end
	end
end

-- La lueur : un raton que le chasseur vient de flairer brille à sa couleur, pour lui à travers les murs, pour ses copains sans les traverser. Sinon, un sac plein brille de loin en ambre, un raton à terre en rouge. Marcher discrètement ou se cacher l'éteint.
local lueurs = {} -- [joueur] = contour
local function lueur(j, h)
	local perso = j:GetAttribute("Role") == "intrus" and j.Character
	local corps, statut = perso and perso:FindFirstChild("HumanoidRootPart"), j:GetAttribute("Statut")
	if corps and j:GetAttribute("Revele") then
		return CONFIG.chasseur(tableau:GetAttribute("Lieu")).teinte
	elseif joueur:GetAttribute("Role") ~= "proprio" then
		return nil
	end
	if not corps or (corps.Position - h.Position).Magnitude > CONFIG.PorteeLueur or j:GetAttribute("Cache") then
		return nil
	elseif statut == "aterre" then
		return H.ROUGE
	elseif statut ~= "actif" or j:GetAttribute("Allure") == "discret" then
		return nil
	end
	if j:GetAttribute("Porte") then
		return AMBRE
	end
	local pris = 0
	for _, b in (j:GetAttribute("Sac") or ""):split("|") do
		pris += tonumber(b:split(":")[2]) or 0
	end
	return pris > 0 and pris >= (j:GetAttribute("SacMax") or CONFIG.Places) and AMBRE or nil
end
local function majLueurs(h) -- h : le corps du cerf, ou rien pour tout éteindre
	for _, j in Players:GetPlayers() do
		local couleur, contour = h and j ~= joueur and lueur(j, h), lueurs[j]
		if couleur and not (contour and contour.Parent == j.Character) then -- premier passage, ou nouveau corps
			if contour then
				contour:Destroy()
			end
			contour = Instance.new("Highlight")
			contour.Name, contour.DepthMode, contour.FillTransparency, contour.Parent = "Lueur", Enum.HighlightDepthMode.AlwaysOnTop, 0.7, j.Character
			lueurs[j] = contour
		end
		if contour then
			contour.Enabled = couleur ~= nil and couleur ~= false
			if couleur then
				contour.DepthMode = Enum.HighlightDepthMode[joueur:GetAttribute("Role") == "proprio" and "AlwaysOnTop" or "Occluded"]
				contour.FillTransparency = j:GetAttribute("Revele") and 0.4 or 0.7
				contour.FillColor, contour.OutlineColor = couleur, couleur
				contour.OutlineTransparency = 0.2 + 0.2 * math.sin(os.clock() * 4)
			end
		end
	end
end
Players.PlayerRemoving:Connect(function(j)
	lueurs[j] = nil
end)

-- Cinq capacités. Leurs explications, une à la fois, seulement pendant le réveil.
local pouvoirs = {}
for n, def in CONFIG.CapacitesCerf do
	pouvoirs[n] = capacite(cerf, def.nom, def.id, tostring(n), (n - 3) * 88, def.bouton, "Cerf" .. n)
end
local function capaciteDe(n)
	return CONFIG.capacite(tableau:GetAttribute("Lieu"), n)
end
local hache = capacite(cerf, "", "hache", "", 0, Enum.KeyCode.ButtonR2, "Frapper") -- au doigt seulement : à la souris, on voit la hache dans sa main
local function majChasseur() -- le lieu change le chasseur : son nom, ses boutons, sa couleur
	local q = CONFIG.chasseur(tableau:GetAttribute("Lieu"))
	nomChasseur.Text, approcheMot.Text = q.nom, q.sent
	hache.dessin = q.frappe
	for n, c in pouvoirs do
		local d = capaciteDe(n)
		c.nom.Text, c.dessin = d.court or d.nom, d.dessin or d.id
	end
	for _, c in { hache, table.unpack(pouvoirs) } do
		c.accent = q.teinte
		teinter(c.toucheBande, q.teinte:Lerp(R.JAUNE, 0.2))
		colorer(c, H.OS)
	end
end
tableau:GetAttributeChangedSignal("Lieu"):Connect(majChasseur)
majChasseur()
local aideNote = UI.feuille(cerf, UDim2.fromOffset(640, 46), UDim2.new(), CENTRE)
local aide = UI.texte(aideNote, "", UDim2.new(1, -30, 0.7, 0), UDim2.new(0, 15, 0.17, 0), 24, P.ENCRE, UI.CORPS)
local aideVue
local function expliquer(n)
	if n and n ~= aideVue then
		local d = capaciteDe(n)
		aide.Text = d.nom .. " : " .. d.effet:sub(1, 1):lower() .. d.effet:sub(2)
		bond(aideNote, 1.06)
	end
	aideNote.Visible, aideVue = n ~= nil, n
end
local machoires = {}
for k = 1, CONFIG.PiegesMax do
	machoires[k] = cadre(pouvoirs[3].cadre, { AnchorPoint = CENTRE, Size = UDim2.fromOffset(5, 5) })
	arrondir(machoires[k], 4, 0)
end
au("Pieges", function()
	for k, m in machoires do
		m.BackgroundColor3 = k <= (joueur:GetAttribute("Pieges") or 0) and H.JAUNE or H.ETEINT
	end
end)

-- Réveil : deux paupières qui s'ouvrent et un petit compte à rebours.
local paupieres = {}
for y = 0, 1 do -- opaque au bord de l'écran, transparent vers le milieu
	paupieres[y] = UI.voile(nuit, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.new(1, 0, 0, 0) }, y == 0 and 90 or -90, { { 0, 0 }, { 0.6, 0.1 }, { 1, 1 } })
end
local _, reveil = bande(cerf, "", 24, UDim2.fromScale(0.5, 0.42), CENTRE)
local dormait = false
local function majCapacites()
	local maintenant = workspace:GetServerTimeNow()
	local reste = (joueur:GetAttribute("Reveil") or 0) - maintenant
	local dort = reste > 0
	reveil.Text = dort and (reste > CONFIG.Sommeil.lever and "Tu dors. Un bruit de trop te réveillera (" .. math.ceil(reste) .. " s au plus)" or "Debout !") or ""
	if dort ~= dormait then
		dormait = dort
		for y = 0, 1 do
			animer(paupieres[y], dort and 0 or 0.7, { Size = UDim2.fromScale(1, dort and 0.34 or 0) })
		end
	end
	-- Le réveil et huit secondes encore : les cinq explications à tour de rôle.
	local lecon = reste > -8 and reste <= CONFIG.DelaiProprio + 1 and 5 - math.clamp(math.floor((reste + 8) / (CONFIG.DelaiProprio + 8) * 5), 0, 4) or nil
	for n, c in pouvoirs do
		local def, active = capaciteDe(n), n == 5 and joueur:GetAttribute("Embuscade") == true
		majCapacite(c, active and joueur:GetAttribute("EmbuscadeFin") or joueur:GetAttribute("Recharge" .. n), active and (def.duree or CONFIG.EmbuscadeDuree) or def.recharge, active, n == lecon)
	end
	expliquer(lecon)
end

function EFFETS.traces(liste)
	local couleurs = CONFIG.chasseur(tableau:GetAttribute("Lieu")).traces
	for k, p in liste do
		local t = Instance.new("Part")
		t.Size, t.Position, t.Color, t.Material, t.Shape = Vector3.new(0.9, 0.1, 0.9), p, couleurs[(k - 1) % #couleurs + 1], Enum.Material.Neon, Enum.PartType.Block
		t.Anchored, t.CanCollide, t.CanQuery, t.CanTouch, t.CastShadow, t.Parent = true, false, false, false, false, workspace
		animer(t, 6, { Transparency = 1 }, Enum.EasingStyle.Quint).Completed:Once(function()
			t:Destroy()
		end)
	end
end

---------------------------------------------------------------- Micro : qui parle, et le nôtre

local micro = groupe(commun, UDim2.fromOffset(36, 36), UDim2.new(0.5, -104, 0, 34))
micro.Visible = false
local dessinMicro = icone(micro, "h_micro", 32, UDim2.fromScale(0.5, 0.5))
local croix, couleurMicro = trait(micro, 6, 6, 30, 30, 5, H.ROUGE), nil
local bulles = {} -- [joueur] = icône au-dessus de sa tête
local function parle(j)
	local a = j:FindFirstChildOfClass("AudioDeviceInput")
	return a ~= nil and a.Active and not a.Muted, a
end

---------------------------------------------------------------- Bascule et mise à jour

local function basculer()
	local dedans, role = joueur:GetAttribute("EnPartie") == true and joueur:GetAttribute("Film") ~= true, joueur:GetAttribute("Role")
	raton.Enabled = dedans and role == "intrus"
	cerf.Enabled = dedans and role == "proprio"
	if not dedans then
		majLueurs(nil)
	end
	nuit.Enabled = dedans
	haut.Visible, bandes[0].Visible, bandes[1].Visible, statut.Visible = dedans, dedans, dedans, not dedans and not joueur:GetAttribute("Film") and not joueur:GetAttribute("Fenetre")
	livresVus = tableau:GetAttribute("Livres") or 0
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
		local y = rond and 0 or -4
		c.image.Size = UDim2.fromOffset(rond and 42 or 32, rond and 42 or 32)
		c.image.Position, c.compte.Position, c.barre.Position = UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, 12)
		c.disque.Position = c.compte.Position
	end
	-- Au doigt, le pouce gauche marche et le droit appuie : tout ce qui se lit monte ou se centre.
	nomBande.Position = UDim2.fromOffset(tactile and MARGE + 10 or MARGE, tactile and 12 or MARGE - 8)
	approche.Position = nomBande.Position + UDim2.fromOffset(0, 37)
	for k, m in machoires do -- les pièges restants : à droite de la tuile, ou sous le chiffre, dans l'anneau du bouton rond
		local d = k - (CONFIG.PiegesMax + 1) / 2
		m.Position = pouvoirs[3].rond and UDim2.new(0.5, d * 9, 0.5, 22) or UDim2.new(0.5, 24, 0.5, -4 + d * 9)
	end
	-- Une seule grille pour tous les écrans : l'équipe en haut à gauche, le temps au centre, le plan à droite, le sac en bas.
	-- Au doigt, les boutons prennent le bas à droite : le sac se range sous le plan, et la consigne passe sous le temps.
	equipe.Position = UDim2.fromOffset(tactile and MARGE + 10 or MARGE, tactile and 12 or MARGE - 8)
	legendeFin = dedans and os.clock() + (role == "proprio" and CONFIG.DelaiProprio + 12 or 16) or 0
	sommeil.Position = UDim2.new(0.5, 0, 0, 104)
	aideNote.Position = UDim2.new(0.5, 0, 1, tactile and -40 or -MARGE - 132)
	local e = plan:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	e.Parent, e.Scale = plan, tactile and 0.66 or 0.9
	plan.Position = UDim2.new(1, -MARGE, 0, 12)
	objectif.AnchorPoint = Vector2.new(tactile and 0.5 or 1, 0)
	objectif.Position = tactile and UDim2.new(0.5, 0, 0, role == "proprio" and 104 or 148) or UDim2.new(1, -MARGE, 0, role == "proprio" and 28 + 33 * math.max(#ratons(), 1) or 176)
	tailleObjectif()
	etape.Position, etape.Size = UDim2.fromOffset(12, 5), UDim2.new(1, -24, 1, -8)
	montrerObjectif()
	sac.AnchorPoint, sac.Position, echelleSac.Scale = Vector2.new(1, tactile and 0 or 1), tactile and UDim2.new(1, -MARGE, 0, 140) or UDim2.new(1, -MARGE, 1, -MARGE), tactile and 0.72 or 1
	prisBande.AnchorPoint, prisBande.Position = Vector2.new(1, tactile and 0 or 1), tactile and UDim2.new(1, -MARGE, 0, 178) or UDim2.new(1, -MARGE, 1, -MARGE - 54)
	marche.Position = tactile and UDim2.new(0.5, -40, 1, -22) or UDim2.new(0.5, 0, 1, -MARGE - 116)
	majSac()
	majMain()
end
au("EnPartie", basculer)
au("Role", basculer)
au("Film", basculer)
joueur:GetAttributeChangedSignal("Fenetre"):Connect(function() -- hors partie, le bandeau du haut laisse la place à la fenêtre ouverte
	statut.Visible = not haut.Visible and not joueur:GetAttribute("Film") and not joueur:GetAttribute("Fenetre")
end)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(basculer)
local function majStatut()
	local d = tableau:GetAttribute("Depart")
	statutTexte.Text = d and "DÉPART DANS " .. d .. " · " .. (tableau:GetAttribute("Prevu") or "") or tableau:GetAttribute("EnManche") and "Partie en cours : la prochaine arrive" or tableau:GetAttribute("Statut") or ""
	statutTexte.TextColor3 = d and P.ROUGE or P.ENCRE
end
for _, a in { "Statut", "Depart", "EnManche", "Prevu" } do
	tableau:GetAttributeChangedSignal(a):Connect(majStatut)
end
majStatut()
tableau:GetAttributeChangedSignal("Reste"):Connect(function()
	local reste = tableau:GetAttribute("Reste") or 0
	temps.Text = string.format("%d:%02d", reste // 60, reste % 60)
	teinter(tempsBande, (tableau:GetAttribute("Alarme") or reste <= 30) and R.ROUGE or R.NOIR)
	if reste == 30 or reste <= 10 then
		bond(tempsBande, 1.12)
	end
end)

effet.OnClientEvent:Connect(function(nom, ...)
	if EFFETS[nom] then
		EFFETS[nom](...)
	end
end)

-- Les signaux de la roue : une bulle au-dessus de la tête, visible à travers les murs, seulement entre ratons (et de tous à la décharge).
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
		local sur = s.id == "danger" and R.ROUGE or s.id == "aide" and R.JAUNE or R.NOIR
		local f = bande(b, s.texte, 21, UDim2.fromScale(0.5, 0.5), CENTRE, sur, 40)
		graver(icone(f, "", 22, UDim2.new(0, 21, 0.5, 0)), s.icone, sur)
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
	if conseil and os.clock() > conseilFin then
		conseil = nil
		majEtape()
	end
	objectif.Visible = haut.Visible and etape.Text ~= "" and os.clock() < objectifFin
	if raton.Enabled then -- au calme, l'écran se vide : un sac vide n'apprend rien, passé le temps de le découvrir
		local debut = os.clock() < legendeFin
		sac.Visible = debut or sacVu > 0 -- le gros lot a sa propre étiquette
	end
	if raton.Enabled and h then
		moi.Position = surCarte(h.Position)
		local v = camera.CFrame.LookVector
		moi.Rotation = math.deg(math.atan2(-v.X, v.Z))
		for _, j in Players:GetPlayers() do
			local hj = j ~= joueur and j:GetAttribute("Role") == "intrus" and j.Character and j.Character:FindFirstChild("HumanoidRootPart")
			if hj then
				points[j] = points[j] or repere(P.ENCRE, 9)
				points[j].Position = surCarte(hj.Position)
				points[j].BackgroundColor3 = j:GetAttribute("Statut") == "cage" and P.ROUGE or P.ENCRE
			elseif points[j] then
				points[j]:Destroy()
				points[j] = nil
			end
		end
		local or_ = tresor()
		filon.Visible = or_ ~= nil
		if or_ then
			local d = or_.Position - h.Position
			filon.Position, filon.Rotation = surCarte(h.Position), math.deg(math.atan2(-d.X, d.Z)) -- la rue est en haut du plan
		end
		local charge = sacVu > 0 or joueur:GetAttribute("Porte") ~= nil
		retour.Visible = (charge or or_ ~= nil) and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch
		if retour.Visible then
			local vers = charge and CONFIG.Decharge or or_.Position
			local x, y, loin = autour(h, vers)
			versRetour.Rotation = math.deg(math.atan2(x, -y))
			local dit = (charge and "Camionnette" or "Trésor") .. " : " .. (not charge and math.abs(vers.Y - h.Position.Y) > 8 and (vers.Y > h.Position.Y and "En haut" or "En bas") or loin < 12 and "Ici" or math.floor(loin * 0.28 + 0.5) .. " m") -- un stud : 28 cm
			if UI.lu(but) ~= dit then
				but.Text = dit
			end
		end
		majEquipe()
		majLueurs(h)
		if aTerre.Visible then
			local seul = true -- personne pour venir : on ne promet rien
			for _, j in ratons() do
				seul = seul and (j == joueur or j:GetAttribute("Statut") ~= "actif")
			end
			espoir.Text = seul and "Il vient te chercher" or "Un copain peut te relever avant la capture"
			compteTerre.Text = "Debout dans " .. debout(joueur) .. " s"
		end
		if joueur:GetAttribute("Classe") == "Brain" then
			for _, o in game:GetService("CollectionService"):GetTagged("Butin") do -- pas les milliers d'enfants de la maison, quinze fois par seconde
				if (o.Position - h.Position).Magnitude < 38 then
					montrerPrix(o, 1)
				end
			end
		end
	elseif cerf.Enabled then
		if h then
			majSens(h)
		end
		majLueurs(h)
		majProies()
		majCapacites()
	end
	-- Voix : jamais inventée, on ne fait que lire l'état du micro Roblox.
	local moiParle, entree = parle(joueur)
	micro.Visible = entree ~= nil and joueur:GetAttribute("EnPartie") == true -- à la décharge, le Menu a sa propre carte
	if micro.Visible then
		croix.Visible = entree.Muted
		local couleur = moiParle and H.JAUNE or entree.Muted and H.CENDRE or H.OS
		if couleurMicro ~= couleur then
			couleurMicro = couleur
			UI.dessiner(dessinMicro, "h_micro", couleur)
		end
	end
end)
-- Un petit micro au-dessus de ceux qui ont la voix ouverte, à la décharge seulement : en partie, il trahirait les ratons.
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
