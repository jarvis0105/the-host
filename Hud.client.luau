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
local FIN = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Medium) -- une seule police en partie, fine et nette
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
-- Le vocabulaire du HUD : un mot fin, sans plaque. Blanc : une information ; ambre : le butin, la cage ; rouge : le danger ; gris : fini.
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
	bandes[y] = UI.voile(nuit, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.3), Visible = false }, y == 0 and 90 or -90, { { 0, 0.12 }, { 0.5, 0.62 }, { 1, 1 } })
end
local haut = groupe(commun, UDim2.fromOffset(460, 96), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0))
local tempsBande, temps = bande(haut, "5:00", 34, UDim2.new(0.5, 0, 0, 2), Vector2.new(0.5, 0))
local rangeeButin = groupe(haut, UDim2.fromOffset(300, 32), UDim2.new(0.5, 0, 0, 62))
local objectif, objectifFin = groupe(commun, UDim2.fromOffset(260, 60), UDim2.new(), Vector2.new(1, 0)), 0
objectif.Visible = false
UI.voile(objectif, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 90, 1, 2), ZIndex = 0 }, 0, { { 0, 1 }, { 0.5, 0.74 }, { 1, 1 } }) -- un fondu, pas une plaque : lisible même devant un néon
local function montrerObjectif() -- huit secondes ; elle reste pour un raton au premier rang, qui apprend encore
	objectifFin = (estCerf() or (joueur:GetAttribute("Niveau") or 1) > 1) and os.clock() + 8 or math.huge
	bond(objectif, 1.06)
end
local etape -- le texte de la consigne
local conseil, conseilFin = nil, 0 -- l'aide des premières parties, écrite à la place de la consigne
local function tailleObjectif() -- une ligne si elle tient, sinon deux
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local long = conseil or etape.Text:find("\n", 1, true) -- une aide, ou les premiers pas et leur titre
	objectif.Size = long and UDim2.fromOffset(tactile and 430 or 300, tactile and 66 or 112) or UDim2.fromOffset(tactile and 480 or 300, (tactile and #etape.Text < 48 or #etape.Text < 28) and 40 or 62)
	etape.TextColor3 = long and H.JAUNE or BLANC
	etape.TextXAlignment = tactile and Enum.TextXAlignment.Center or Enum.TextXAlignment.Right
end
etape = mot(objectif, "", UDim2.fromOffset(212, 46), UDim2.fromOffset(12, 7), 20, BLANC)
etape.TextYAlignment = Enum.TextYAlignment.Top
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
		t = t or pris >= (joueur:GetAttribute("SacMax") or CONFIG.Places) and "Sac plein, tu brilles : file à la camionnette" or pris > 0 and "Porte ton butin aux camionnettes, derrière la maison" or "Cherche ce qui brille en or sous ta lampe"
	end
	if UI.lu(etape) ~= t then
		etape.Text = t
		tailleObjectif()
		montrerObjectif()
	end
end
-- Un trait par objet à sortir, sous le temps : ambre quand les ratons l'ont livré, rouge quand le chasseur l'a perdu.
local compte
local function majButins()
	local livres, quota = tableau:GetAttribute("Livres") or 0, tableau:GetAttribute("Quota") or 0
	if #butins ~= quota then
		rangeeButin:ClearAllChildren()
		table.clear(butins)
		local pas = math.min(26, 240 / quota)
		for k = 1, quota do
			butins[k] = cadre(rangeeButin, { AnchorPoint = CENTRE, Position = UDim2.fromOffset(150 + (k - (quota + 1) / 2) * pas, 4), Size = UDim2.fromOffset(pas - 5, 3), BackgroundColor3 = BLANC })
			arrondir(butins[k], 2, 0)
		end
		local _
		_, compte = bande(rangeeButin, livres .. "/" .. quota, 17, UDim2.fromOffset(156 + quota * pas / 2, 4), Vector2.new(0, 0.5), GRIS)
	end
	if compte then
		compte.Text = livres .. "/" .. quota
	end
	for k, b in butins do
		b.BackgroundColor3, b.BackgroundTransparency = k > livres and BLANC or estCerf() and H.ROUGE or H.JAUNE, k > livres and 0.72 or 0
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
local statutTexte = UI.texte(statut, "", UDim2.new(1, -28, 0.7, 0), UDim2.new(0, 14, 0.17, 0), 25, UI.P.ENCRE, UI.HUD)

-- Une seule ligne d'alerte, sous l'étape : elle arrive avec un petit rebond et s'efface.
local alerte = groupe(commun, UDim2.fromOffset(720, 40), UDim2.new(0.5, 0, 0, 160))
alerte.Visible = false
local alerteBande, alerteTexte = bande(alerte, "", 27, UDim2.fromScale(0.5, 0.5), CENTRE)
local jeton = 0

local EFFETS = {}
function EFFETS.alerte(contenu, couleur, duree)
	jeton += 1
	local ici = jeton
	alerteTexte.Text, alerte.Visible = contenu, true
	teinter(alerteBande, couleur.R > 0.6 and couleur.G < 0.45 and H.ROUGE or couleur.R > 0.8 and couleur.B < 0.5 and H.JAUNE or couleur.G > couleur.R + 0.15 and Color3.fromRGB(126, 206, 134) or BLANC)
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
-- Les ratons, les mêmes signes pour les deux camps : un point chacun, le sien d'abord. Blanc, il va bien ; rouge, blessé ; ambre, en cage ; éteint, éliminé.
-- Un nom ne s'écrit que s'il lui arrive quelque chose : tant qu'il est en cage, ou quelques secondes s'il est éliminé.
local function listeRatons(parent, droite)
	local g = groupe(parent, UDim2.fromOffset(300, 130), UDim2.new(), Vector2.new(droite and 1 or 0, 0))
	local bord, points, noms, vus = droite and 1 or 0, {}, {}, {}
	for k = 1, CONFIG.JoueursMax - 1 do
		points[k] = cadre(g, { AnchorPoint = Vector2.new(bord, 0), Size = UDim2.fromOffset(9, 9), BackgroundColor3 = BLANC })
		arrondir(points[k], 5, 0)
		local f, l = bande(g, "", 18, UDim2.new(bord, 0, 0, 0), Vector2.new(bord, 0))
		noms[k] = { cadre = f, texte = l }
	end
	return g, function()
		local l, blesse, rang = ratons(), (joueur:GetAttribute("Vie") or CONFIG.Vies) < CONFIG.Vies, 0
		table.sort(l, function(a, b)
			return a == joueur and b ~= joueur or b ~= joueur and a ~= joueur and a.UserId < b.UserId
		end)
		for k, p in points do
			local j, dit, couleur = l[k], "", BLANC
			p.Visible = j ~= nil and (#l > 1 or droite or blesse)
			if j then
				local s, etat = j:GetAttribute("Statut") or "actif", etatDe(j)
				local blesseIci = j == joueur and blesse and s == "actif"
				couleur = s == "cage" and H.JAUNE or (s == "aterre" or blesseIci) and H.ROUGE or s ~= "actif" and GRIS or BLANC
				if vus[j] == nil or vus[j][1] ~= s then
					if vus[j] and s ~= "actif" then
						bond(p, 2)
					end
					vus[j] = { s, os.clock() }
				end
				if etat ~= "" and (s == "cage" or s == "aterre" or os.clock() - vus[j][2] < 6) or blesseIci then
					dit = (j == joueur and "Toi" or j.DisplayName) .. " : " .. (etat ~= "" and etat or "blessé")
				end
				p.Position = UDim2.new(bord, (k - 1) * 17 * (droite and -1 or 1), 0, 4)
				p.BackgroundColor3, p.BackgroundTransparency = couleur, couleur == GRIS and 0.6 or 0
			end
			local n = noms[k]
			if UI.lu(n.texte) ~= dit then
				n.texte.Text = dit
			end
			n.texte.TextColor3 = couleur
			if dit ~= "" then
				n.cadre.Position = UDim2.new(bord, 0, 0, 22 + rang * 25)
				rang += 1
			end
		end
		return rang
	end
end
local equipe, majEquipe = listeRatons(raton, false)
-- Le sommeil du chasseur, sous le temps : l'œil s'ouvre à mesure que la jauge monte. Réveillé, elle disparaît.
local sommeil = groupe(raton, UDim2.fromOffset(200, 34), UDim2.new(), Vector2.new(0.5, 0))
UI.voile(sommeil, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 40, 1, 2), ZIndex = 0 }, 0, { { 0, 1 }, { 0.5, 0.74 }, { 1, 1 } }) -- un fondu, pas une plaque : lisible même devant un néon
local sommeilPlein, sommeilFond = jauge(sommeil, 170, 3, UDim2.fromOffset(100, 4), CENTRE, BLANC)
sommeilFond.BackgroundColor3, sommeilFond.BackgroundTransparency = BLANC, 0.75
local sommeilBande, sommeilMot = bande(sommeil, "", 17, UDim2.fromOffset(100, 11), Vector2.new(0.5, 0))
local sommeilVu = 0
local function majSommeil()
	local z = tableau:GetAttribute("Sommeil")
	sommeil.Visible = z ~= nil
	if z then
		sommeilMot.Text = z < 34 and ((joueur:GetAttribute("Niveau") or 1) > 1 and "" or "Il dort") or z < 68 and "Il remue…" or "Il va se réveiller !"
		sommeilMot.TextColor3 = z < 34 and BLANC or z < 68 and H.JAUNE or H.ROUGE
		animer(sommeilPlein, 0.15, { Size = UDim2.fromScale(z / 100, 1), BackgroundColor3 = sommeilMot.TextColor3 })
		if z > sommeilVu + 5 then
			bond(sommeilFond, 1.12)
		end
		sommeilVu = z
	end
end
tableau:GetAttributeChangedSignal("Sommeil"):Connect(majSommeil)
majSommeil()
cadre(sommeilFond, { AnchorPoint = CENTRE, Position = UDim2.fromScale(CONFIG.Sommeil.guet.seuil / 100, 0.5), Size = UDim2.fromOffset(2, 9), BackgroundColor3 = BLANC }) -- passé ce trait, il lève la tête
-- « Ne bouge plus » : il a remué dans son sommeil, il écoute. Le seul mot en grand de tout l'affichage, parce que c'est le seul ordre qu'on ne doit pas rater.
local guet = groupe(raton, UDim2.fromOffset(600, 110), UDim2.new(0.5, 0, 0.3, 0), CENTRE)
guet.Visible = false
local guetBande, guetMot = bande(guet, "", 46, UDim2.fromOffset(300, 40), CENTRE)
local guetPlein, guetFond = jauge(guet, 240, 3, UDim2.fromOffset(300, 86), CENTRE, H.ROUGE)
guetFond.BackgroundColor3, guetFond.BackgroundTransparency = BLANC, 0.75
local guetNumero, ecoute = 0, false -- ecoute : la maison retient son souffle avec nous
joueur:GetAttributeChangedSignal("Guet"):Connect(function()
	local depart, duree = joueur:GetAttribute("Guet"), tableau:GetAttribute("GuetDuree")
	if not (depart and duree) then
		return
	end
	guetNumero += 1
	local n = guetNumero
	guet.Visible, guetFond.Visible, guetMot.Text = true, false, "Ne bouge plus"
	teinter(guetBande, BLANC)
	bond(guetBande, 1.25)
	UI.vibrer("UINotification")
	local coeur = UI.son(9043365842, 0.8, 0.85)
	while n == guetNumero and joueur:GetAttribute("Guet") == depart and tableau:GetAttribute("Sommeil") do
		local reste = depart + duree - workspace:GetServerTimeNow()
		if reste < -1.5 then
			break -- le serveur s'est tu : on n'affiche rien qu'on ne sache pas
		elseif reste <= duree and not ecoute then
			ecoute, guetFond.Visible = true, true
			teinter(guetBande, H.ROUGE)
			UI.vibrer("GameplayCollision")
		end
		guetPlein.Size = UDim2.fromScale(math.clamp(reste / duree, 0, 1), 1)
		task.wait()
	end
	coeur:Destroy()
	task.wait(0.12) -- le réveil et la fin de l'écoute arrivent ensemble
	if n ~= guetNumero then
		return
	end
	ecoute, guetFond.Visible = false, false
	if tableau:GetAttribute("Sommeil") then
		guetMot.Text = "Il replonge"
		teinter(guetBande, H.VERT)
		task.wait(1.1)
	end
	guet.Visible = guet.Visible and n ~= guetNumero
end)
do -- Tant qu'il dort, la maison respire avec lui : la lumière baisse à chaque inspiration. Plus sa jauge monte, plus c'est rapide et profond. Un joueur attentif sent venir le réveil sans lire l'écran.
	local souffle = Instance.new("ColorCorrectionEffect")
	souffle.Name, souffle.Enabled, souffle.Parent = "SouffleMaison", false, game:GetService("Lighting")
	local phase, force, retenu = 0, 0, 0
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
			retenu += ((ecoute and 1 or 0) - retenu) * math.min(dt * 6, 1) -- pendant qu'il écoute, les couleurs s'en vont
			souffle.Brightness -= 0.03 * retenu
			souffle.Contrast += 0.16 * retenu
			souffle.Saturation -= 0.62 * retenu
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
local souffle, fondSouffle = jauge(marche, 150, 3, UDim2.fromOffset(150, 10), CENTRE, BLANC)
fondSouffle.BackgroundColor3, fondSouffle.BackgroundTransparency = BLANC, 0.75
au("Endurance", function()
	local e = joueur:GetAttribute("Endurance") or 100
	animer(souffle, 0.12, { Size = UDim2.fromScale(e / 100, 1), BackgroundColor3 = e < 25 and H.ROUGE or BLANC })
	fondSouffle.Visible = e < 100 -- plein, il n'apprend rien
end)
local function majPas()
	local porte = joueur:GetAttribute("Porte")
	local seul = porte and porte:sub(-1) == "1"
	local vu, fuite = joueur:GetAttribute("Revele"), joueur:GetAttribute("Fuite")
	pasTexte.Text = vu and "Tu brilles, il te voit !" or seul and "Trop lourd, tout craque" or fuite and "La peur te donne des ailes" or "" -- courir s'entend, mais seulement s'il est à portée : ne jamais l'affirmer
	teinter(pasBande, not vu and not seul and fuite and H.JAUNE or (vu or seul) and H.ROUGE or BLANC)
end
au("Allure", majPas)
au("Porte", majPas)
au("Revele", majPas)
au("Fuite", majPas)

-- Le sac : sa valeur, puis une case par place. Le nom et le prix de l'objet passent au-dessus quand on le ramasse.
local sac = groupe(raton, UDim2.fromOffset(170, 44), UDim2.new(1, -MARGE, 1, -MARGE), Vector2.new(1, 1))
local echelleSac = Instance.new("UIScale")
echelleSac.Parent = sac
UI.voile(sac, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 60, 1, 2), ZIndex = 0 }, 0, { { 0, 1 }, { 0.5, 0.74 }, { 1, 1 } }) -- un fondu, pas une plaque : lisible même devant un néon
local _, sacValeur = bande(sac, "", 27, UDim2.new(1, 0, 0, 0), Vector2.new(1, 0))
local cases = {}
local prisBande, nomPris = bande(raton, "", 18, UDim2.new(1, -MARGE, 1, -MARGE - 52), Vector2.new(1, 1))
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
			teinter(prisBande, BLANC)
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
			teinter(prisBande, H.JAUNE)
			bond(prisBande, 1.15)
		end
		fondre(prisBande, 0.1, 0)
	elseif UI.lu(nomPris):sub(1, 16) == "Dans les pattes " then
		nomPris.Text = ""
	end
	local plein = pris >= max
	sacValeur.Text = total > 0 and "$" .. total or "" -- vide : des traits éteints suffisent
	sacValeur.TextColor3 = H.JAUNE
	while #cases < max do -- un trait par place, sous la valeur
		local c = cadre(sac, { AnchorPoint = Vector2.new(1, 0), Size = UDim2.fromOffset(20, 3), BackgroundColor3 = BLANC })
		arrondir(c, 2, 0)
		table.insert(cases, c)
	end
	for k, c in cases do
		c.Visible, c.Position = k <= max, UDim2.new(1, (k - max) * 25, 0, 40)
		c.BackgroundColor3, c.BackgroundTransparency = plein and H.JAUNE or BLANC, k <= pris and 0 or 0.72
		if k <= pris and k > sacVu then
			bond(c, 1.8)
		end
	end
	sacVu = pris
end
au("Sac", majSac)
au("SacMax", majSac)
au("Porte", majSac)

-- Le plan : quelques traits, la rue en haut, la camionnette en bas.
local plan = groupe(raton, UDim2.fromOffset(150, 176), UDim2.new(), Vector2.new(1, 0))
local fondPlan = cadre(plan, { Position = UDim2.fromOffset(8, 0), Size = UDim2.fromOffset(134, 170), BackgroundColor3 = H.CHARBON, BackgroundTransparency = 0.45 })
arrondir(fondPlan, 10, 0)
local ECHELLE = 0.9 -- pixels par stud
local function surCarte(p)
	return UDim2.fromOffset(75 - math.clamp(p.X, -60, 60) * ECHELLE, 64 - math.clamp(p.Z, -100, 58) * ECHELLE)
end
do
	local T = CONFIG.TailleCase
	arrondir(cadre(plan, { AnchorPoint = CENTRE, Position = surCarte(Vector3.zero), Size = UDim2.fromOffset(CONFIG.Colonnes * T * ECHELLE + 4, CONFIG.Rangees * T * ECHELLE + 4), BackgroundTransparency = 1 }), 3, 1, GRIS)
	for c = 1, CONFIG.Colonnes do
		for l = 1, CONFIG.Rangees do
			local p = Vector3.new((c - (CONFIG.Colonnes + 1) / 2) * T, 0, (l - (CONFIG.Rangees + 1) / 2) * T)
			cadre(plan, { AnchorPoint = CENTRE, Position = surCarte(p), Size = UDim2.fromOffset(T * ECHELLE - 2, T * ECHELLE - 2), BackgroundColor3 = BLANC, BackgroundTransparency = c == 2 and 0.94 or 0.84 }) -- le couloir se voit mieux
		end
	end
	icone(plan, "h_camion", 20, surCarte(CONFIG.Decharge), nil, BLANC)
end
local moi = groupe(plan, UDim2.fromOffset(24, 24), UDim2.new())
moi.ZIndex = 5
icone(moi, "h_fleche", 20, UDim2.fromScale(0.5, 0.5), nil, H.JAUNE)
-- L'œil au trésor (outil offert par un rang) : une flèche autour de nous sur le plan, et la pastille du retour tant que le sac est vide.
local filon = groupe(plan, UDim2.fromOffset(58, 58), UDim2.new())
filon.ZIndex, filon.Visible = 5, false
arrondir(cadre(filon, { AnchorPoint = CENTRE, Position = UDim2.fromOffset(29, 9), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = H.CHARBON }), 9, 0)
icone(filon, "h_fleche", 14, UDim2.fromOffset(29, 9), nil, H.JAUNE)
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
	arrondir(p, diametre, 0)
	return p
end

-- Le retour : une flèche vers la camionnette et sa distance, seulement quand le sac a quelque chose à livrer.
local retour, but = bande(raton, "", 20, UDim2.new(0, MARGE, 1, -MARGE), Vector2.new(0, 1), nil, 30)
local versRetour = icone(retour, "h_fleche", 18, UDim2.new(0, 10, 0.5, 0), nil, H.JAUNE)

-- Où se trouve `position` pour celui qui regarde : à droite, vers le bas de l'écran, distance.
local function autour(h, position)
	local v = camera.CFrame.LookVector
	local avant = Vector3.new(v.X, 0, v.Z).Unit
	local d = (position - h.Position) * Vector3.new(1, 0, 1)
	return d:Dot(avant:Cross(Vector3.yAxis)), -d:Dot(avant), d.Magnitude
end

-- Le danger ne s'écrit pas : les bords, le cœur, le souffle et la caméra le disent (script Client).

-- Dépôt : la valeur s'envole vers les baluchons du haut.
function EFFETS.livre(total)
	if joueur:GetAttribute("Debutant") then
		pasFaits.livrer = true
		joueur:SetAttribute("Debutant", nil)
		ReplicatedStorage:WaitForChild("PasChezMoi"):WaitForChild("Action"):FireServer("reglage", { "pas", true })
		majEtape()
	end
	UI.son(93529351909119, 0.8)
	local f = bande(raton, "+$" .. total, 46, UDim2.fromScale(0.5, 0.5), CENTRE, H.JAUNE)
	bond(f, 1.25)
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
	bande(g, "$" .. objet:GetAttribute("Valeur"), 20, UDim2.fromScale(0.5, 0.5), CENTRE, H.JAUNE)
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
			local p = repere(H.JAUNE, 10)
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
local approche, approcheMot = bande(cerf, "", 17, UDim2.new(), nil, GRIS, 40)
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

local proies, majProies = listeRatons(cerf, true)
proies.Position = UDim2.new(1, -MARGE, 0, 20)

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
		colorer(c, BLANC)
	end
end
tableau:GetAttributeChangedSignal("Lieu"):Connect(majChasseur)
majChasseur()
local aideNote = groupe(cerf, UDim2.fromOffset(700, 40), UDim2.new())
local aide = mot(aideNote, "", UDim2.fromScale(1, 0.8), UDim2.fromScale(0, 0.1), 22, BLANC)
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
	haut.Visible, bandes[0].Visible, bandes[1].Visible, statut.Visible = dedans, dedans, dedans, not dedans and statutTexte.Text ~= "" and not joueur:GetAttribute("Film") and not joueur:GetAttribute("Fenetre")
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
		local y = rond and 0 or -2
		c.image.Size = UDim2.fromOffset(rond and 38 or 30, rond and 38 or 30)
		c.image.Position, c.compte.Position, c.barre.Position = UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, 12)
		c.disque.Position = c.compte.Position
	end
	-- Au doigt, le pouce gauche marche et le droit appuie : tout ce qui se lit monte ou se centre.
	nomBande.Position = UDim2.fromOffset(tactile and MARGE + 10 or MARGE, tactile and 12 or MARGE - 8)
	approche.Position = nomBande.Position + UDim2.fromOffset(0, 27)
	for k, m in machoires do -- les pièges restants : à droite de la tuile, ou sous le chiffre, dans l'anneau du bouton rond
		local d = k - (CONFIG.PiegesMax + 1) / 2
		m.Position = pouvoirs[3].rond and UDim2.new(0.5, d * 9, 0.5, 22) or UDim2.new(0.5, 24, 0.5, -4 + d * 9)
	end
	-- Une seule grille pour tous les écrans : l'équipe en haut à gauche, le temps au centre, le plan à droite, le sac en bas.
	-- Au doigt, les boutons prennent le bas à droite : le sac se range sous le plan, et la consigne passe sous le temps.
	equipe.Position = UDim2.fromOffset(tactile and MARGE + 10 or MARGE, 20)
	legendeFin = dedans and os.clock() + (role == "proprio" and CONFIG.DelaiProprio + 12 or 16) or 0
	sommeil.Position = UDim2.new(0.5, 0, 0, 80)
	aideNote.Position = UDim2.new(0.5, 0, 1, tactile and -40 or -MARGE - 132)
	local e = plan:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	e.Parent, e.Scale = plan, tactile and 0.66 or 0.8
	plan.Position = UDim2.new(1, -MARGE, 0, 12)
	objectif.AnchorPoint = Vector2.new(tactile and 0.5 or 1, 0)
	objectif.Position = tactile and UDim2.new(0.5, 0, 0, role == "proprio" and 96 or 122) or UDim2.new(1, -MARGE, 0, role == "proprio" and 128 or 160)
	tailleObjectif()
	etape.Position, etape.Size = UDim2.fromOffset(0, 4), UDim2.new(1, 0, 1, -6)
	montrerObjectif()
	sac.AnchorPoint, sac.Position, echelleSac.Scale = Vector2.new(1, tactile and 0 or 1), tactile and UDim2.new(1, -MARGE, 0, 140) or UDim2.new(1, -MARGE, 1, -MARGE), tactile and 0.72 or 1
	prisBande.AnchorPoint, prisBande.Position = Vector2.new(1, tactile and 0 or 1), tactile and UDim2.new(1, -MARGE, 0, 176) or UDim2.new(1, -MARGE, 1, -MARGE - 52)
	marche.Position = tactile and UDim2.new(0.5, -40, 1, -22) or UDim2.new(0.5, 0, 1, -MARGE - 116)
	majSac()
	majMain()
end
au("EnPartie", basculer)
au("Role", basculer)
au("Film", basculer)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(basculer)
local function majStatut()
	local d = tableau:GetAttribute("Depart")
	statutTexte.Text = d and "DÉPART DANS " .. d .. " · " .. (tableau:GetAttribute("Prevu") or "") or tableau:GetAttribute("EnManche") and "Partie en cours : la prochaine arrive" or tableau:GetAttribute("Statut") or ""
	statutTexte.TextColor3 = d and UI.P.ROUGE or UI.P.ENCRE
	statut.Visible = statutTexte.Text ~= "" and not haut.Visible and not joueur:GetAttribute("Film") and not joueur:GetAttribute("Fenetre")
end
joueur:GetAttributeChangedSignal("Fenetre"):Connect(majStatut) -- hors partie, le bandeau du haut laisse la place à la fenêtre ouverte, et disparaît quand il n'a rien à dire
for _, a in { "Statut", "Depart", "EnManche", "Prevu" } do
	tableau:GetAttributeChangedSignal(a):Connect(majStatut)
end
majStatut()
tableau:GetAttributeChangedSignal("Reste"):Connect(function()
	local reste = tableau:GetAttribute("Reste") or 0
	temps.Text = string.format("%d:%02d", reste // 60, reste % 60)
	teinter(tempsBande, (tableau:GetAttribute("Alarme") or reste <= 30) and H.ROUGE or BLANC)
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
				points[j] = points[j] or repere(BLANC, 8)
				points[j].Position = surCarte(hj.Position)
				points[j].BackgroundColor3 = j:GetAttribute("Statut") == "cage" and H.JAUNE or BLANC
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
