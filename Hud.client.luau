-- Trash Bandits — les deux HUD (StarterPlayer > StarterPlayerScripts, LocalScript nommé « Hud »).
-- Même ossature pour les deux rôles : temps, butin et alerte en haut, l'objectif à droite, les capacités en bas, les sens à gauche.
-- Le centre reste libre. L'objectif et les alertes se montrent quand ils changent, puis s'effacent ; le danger, lui, reste sur les bords de l'écran.
-- Tout se lit dans les attributs publiés par le serveur.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local UI = require(ReplicatedStorage:WaitForChild("Interface"))
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local C, H, cadre, icone, arrondir, animer, gauche = UI.C, UI.H, UI.cadre, UI.icone, UI.arrondir, UI.animer, UI.gauche

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera
local tableau = ReplicatedStorage:WaitForChild("PartieEnCours")
local effet = ReplicatedStorage:WaitForChild("PasChezMoi"):WaitForChild("Effet")
local REBOND, CENTRE = Enum.EasingStyle.Back, Vector2.new(0.5, 0.5)
-- Quatre tailles de texte, une seule marge.
local GEANT, GROS, MOYEN, PETIT, MARGE = 44, 28, 20, 17, 24

local function mot(parent, contenu, taille, position, corps, couleur, ancre)
	local t = UI.texte(parent, contenu, taille, position, corps, couleur or H.OS, UI.HUD)
	t.AnchorPoint, t.UIStroke.Thickness = ancre or Vector2.zero, math.clamp(corps / 14, 1.4, 2.6)
	return t
end
local function groupe(parent, taille, position, ancre)
	return cadre(parent, { Size = taille, Position = position, AnchorPoint = ancre or CENTRE, BackgroundTransparency = 1 })
end
local function plaque(parent, taille, position, ancre, rayon) -- le seul fond du HUD
	local f = groupe(parent, taille, position, ancre)
	f.BackgroundColor3, f.BackgroundTransparency = H.CHARBON, 0.16
	arrondir(f, rayon or 14, 1.5, H.OS)
	f.UIStroke.Transparency = 0.82
	return f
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
	bandes[y] = UI.voile(nuit, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.27), Visible = false }, y == 0 and 90 or -90, { { 0, 0.5 }, { 0.5, 0.78 }, { 1, 1 } })
end
local haut = groupe(commun, UDim2.fromOffset(460, 96), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0))
local plaqueTemps = plaque(haut, UDim2.fromOffset(186, 76), UDim2.fromOffset(230, 38))
local temps = mot(plaqueTemps, "5:00", UDim2.new(1, 0, 0, 44), UDim2.fromOffset(0, 3), 40)
local rangeeButin = groupe(plaqueTemps, UDim2.fromOffset(180, 22), UDim2.new(0.5, 0, 0, 58))
local objectif, objectifFin = plaque(commun, UDim2.fromOffset(236, 60), UDim2.new(), Vector2.new(1, 0)), 0
objectif.Visible = false
local function montrerObjectif() -- huit secondes, le temps de le lire
	objectifFin = os.clock() + 8
	bond(objectif, 1.06)
end
local etape -- le texte de la consigne
local conseil, conseilFin = nil, 0 -- l'aide des premières parties, écrite à la place de la consigne
local function tailleObjectif() -- une ligne si elle tient, sinon deux
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	objectif.Size = conseil and UDim2.fromOffset(tactile and 430 or 290, tactile and 62 or 88) or UDim2.fromOffset(tactile and 400 or 236, (tactile or #etape.Text < 34) and 40 or 60)
	objectif.UIStroke.Color, objectif.UIStroke.Transparency = conseil and H.JAUNE or H.OS, conseil and 0.35 or 0.82
end
etape = mot(objectif, "", UDim2.fromOffset(212, 46), UDim2.fromOffset(12, 7), MOYEN)
etape.TextWrapped = true
local butins, livresVus = {}, 0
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
		-- La flèche et le plan montrent déjà la camionnette : pas de phrase pour le redire.
		t = pris >= (joueur:GetAttribute("SacMax") or CONFIG.Places) and "Sac plein : tu brilles ! File à la camionnette" or pris + livres == 0 and "Fouille la maison et remplis ton sac" or ""
	end
	if etape.Text ~= t then
		etape.Text = t
		tailleObjectif()
		montrerObjectif()
	end
end
-- Un baluchon par objet à sortir : jaune quand les ratons l'ont livré, rouge quand le cerf l'a perdu.
local function majButins()
	local livres, quota = tableau:GetAttribute("Livres") or 0, tableau:GetAttribute("Quota") or 0
	if #butins ~= quota then
		rangeeButin:ClearAllChildren()
		table.clear(butins)
		for k = 1, quota do
			butins[k] = icone(rangeeButin, "h_butin", 20, UDim2.fromOffset(90 + (k - (quota + 1) / 2) * 21, 11))
		end
	end
	for k, b in butins do
		UI.dessiner(b, "h_butin", k > livres and H.ETEINT or estCerf() and H.ROUGE or H.JAUNE)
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
for _, a in { "Consigne", "Sac", "SacMax" } do
	joueur:GetAttributeChangedSignal(a):Connect(majEtape)
end

-- Hors manche : une ligne d'état, dans le style de la place.
local statut = UI.panneau(commun, UDim2.fromOffset(400, 46), UDim2.new(0.5, 0, 0, 8), Vector2.new(0.5, 0), 23)
local statutTexte = UI.texte(statut, "", UDim2.fromScale(0.94, 0.76), UDim2.fromScale(0.03, 0.12), 24)

-- Une seule ligne d'alerte, sous l'étape : elle arrive avec un petit rebond et s'efface.
local alerte = groupe(commun, UDim2.fromOffset(720, 40), UDim2.new(0.5, 0, 0, 160))
alerte.Visible = false
local alerteTexte = mot(alerte, "", UDim2.fromScale(1, 1), UDim2.new(), GROS)
local jeton = 0

local EFFETS = {}
function EFFETS.alerte(contenu, couleur, duree)
	jeton += 1
	local ici = jeton
	alerteTexte.Text, alerteTexte.TextColor3, alerte.Visible = contenu, couleur:Lerp(H.OS, 0.35), true
	animer(alerteTexte, 0.05, { TextTransparency = 0 }) -- un tween, pas une affectation : il annule l'effacement en cours
	animer(alerteTexte.UIStroke, 0.05, { Transparency = 0 })
	bond(alerte, 1.2)
	task.wait(duree)
	if ici == jeton then
		animer(alerteTexte.UIStroke, 0.25, { Transparency = 1 })
		animer(alerteTexte, 0.25, { TextTransparency = 1 }).Completed:Wait()
		if ici == jeton then
			alerte.Visible = false
		end
	end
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

-- La pastille d'alerte, la même pour les deux rôles : elle dit que ça empire, deux secondes, puis laisse l'écran libre.
-- Sombre, ambre, puis rouge. `niveaux` = { texte, largeur }.
local pastilles = {}
local AMBRE = H.JAUNE:Lerp(H.ROUGE, 0.3)
local function pastille(parent, niveaux)
	local p = plaque(parent, UDim2.fromOffset(300, 38), UDim2.new(0.5, 0, 0, 112), CENTRE, 19)
	p.Visible = false
	local t = gauche(mot(p, "", UDim2.new(1, -76, 0, 26), UDim2.fromOffset(62, 6), MOYEN))
	local etat = { cadre = p, fin = 0, vu = 0 }
	table.insert(pastilles, etat)
	return p, function(n)
		local monte = n > etat.vu
		etat.vu = n
		if n == 0 then
			etat.fin = 0
		elseif monte and (n > 1 or os.clock() > etat.fin + 8) then -- il rôde à la limite : pas la peine de le répéter
			local mots = niveaux[n]
			if n == 3 then -- il est là : une réplique au hasard ; celle du sac, seulement s'il y a quelque chose dedans
				mots = mots[math.random(1, (joueur:GetAttribute("Sac") or "") ~= "" and #mots or 1)]
			end
			t.Text, p.Size, p.Visible, etat.fin = mots[1], UDim2.fromOffset(mots[2], 38), true, os.clock() + 2.2
			p.BackgroundColor3 = n == 1 and H.CHARBON or n == 2 and AMBRE or H.ROUGE
			p.BackgroundTransparency = n == 1 and 0.16 or 0.05
			t.TextColor3, t.UIStroke.Enabled = n == 2 and H.CHARBON or H.OS, n ~= 2
			bond(p, 1.18)
		end
	end
end

-- Une capacité, la même pour les deux rôles : une tuile sombre, l'icône, son nom, et sa touche posée sur le bord ; une barre et un chiffre pendant la recharge.
-- `bouton` : le bouton tactile (script Client) dans lequel elle s'installe quand on joue au doigt.
local toutes = {}
local function capacite(parent, nom, dessin, lettre, x, manette, bouton)
	local t = groupe(parent, UDim2.fromOffset(78, 78), UDim2.new(0.5, x, 1, -MARGE - 40))
	local c = { cadre = t, place = t.Position, parent = parent, dessin = dessin, manette = manette, bouton = bouton }
	c.fond = plaque(t, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
	c.nom = mot(c.fond, nom, UDim2.fromOffset(72, 18), UDim2.new(0.5, 0, 0, 57), 14, H.OS, CENTRE) -- « Embuscade » tient à cette taille : tous les noms ont la même hauteur
	c.image = icone(t, "h_" .. dessin, 38, UDim2.fromScale(0.5, 0.5))
	local pastilleTouche = plaque(c.fond, UDim2.fromOffset(#lettre > 1 and 44 or 26, 22), UDim2.fromScale(0.5, 1), nil, 7)
	pastilleTouche.BackgroundTransparency = 0
	c.touche = mot(pastilleTouche, lettre, UDim2.fromScale(1, 0.9), UDim2.fromScale(0.5, 0.5), PETIT, H.JAUNE, CENTRE)
	c.dessinTouche = cadre(pastilleTouche, { Classe = "ImageLabel", AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1 })
	c.disque = cadre(t, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(36, 36), BackgroundColor3 = H.CHARBON, BackgroundTransparency = 0.08, Visible = false })
	arrondir(c.disque, 18, 1.5, H.ETEINT)
	c.compte = mot(t, "", UDim2.fromOffset(34, 26), UDim2.fromScale(0.5, 0.5), 22, H.OS, CENTRE)
	c.plein, c.barre = jauge(t, 46, 4, UDim2.new(0.5, 0, 0.5, 18), CENTRE, H.OS)
	c.barre.Visible = false
	-- Au doigt, la recharge fait le tour du bouton : vingt-quatre traits qui s'allument, comme la couronne du radar.
	c.anneau, c.traits = groupe(t, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5)), {}
	c.anneau.Visible = false
	for k = 1, 24 do
		local a = (k - 0.5) / 24 * 2 * math.pi
		c.traits[k] = cadre(c.anneau, { AnchorPoint = CENTRE, Position = UDim2.new(0.5, math.sin(a) * 31, 0.5, -math.cos(a) * 31), Size = UDim2.fromOffset(4, 6), Rotation = math.deg(a), BackgroundColor3 = H.ETEINT })
		arrondir(c.traits[k], 2, 0)
	end
	table.insert(toutes, c)
	return c
end
local function teinter(c, couleur)
	if c.teinte ~= couleur or c.dessine ~= c.dessin then
		c.teinte, c.dessine = couleur, c.dessin
		UI.dessiner(c.image, "h_" .. c.dessin, couleur)
	end
end
-- fin : heure du serveur ; active : la barre jaune compte ce qu'il reste de l'effet, avant la recharge ; montree : son explication est à l'écran.
local function majCapacite(c, fin, duree, active, montree)
	local reste = (fin or 0) - workspace:GetServerTimeNow()
	c.barre.Visible, c.anneau.Visible, c.disque.Visible = reste > 0 and not c.rond, reste > 0 and c.rond, reste > 0
	c.compte.Text = reste > 0 and tostring(math.ceil(reste)) or ""
	if reste > 0 then
		local part = math.clamp(active and reste / duree or 1 - reste / duree, 0, 1)
		c.plein.Size = UDim2.fromScale(part, 1)
		c.plein.BackgroundColor3 = active and H.JAUNE or H.OS
		if c.rond then
			for k, x in c.traits do
				x.BackgroundColor3 = k <= part * 24 and H.JAUNE or H.ETEINT
			end
		end
	end
	c.compte.TextColor3 = active and H.JAUNE or H.OS
	teinter(c, (active or montree) and H.JAUNE or reste > 0 and H.ETEINT or H.OS)
	if c.attend and reste <= 0 then -- de nouveau prête
		bond(c.image, 1.4)
	end
	c.attend = reste > 0
end

-- État d'un raton : visage, phrase courte et couleur. Les deux HUD disent la même chose avec les mêmes mots.
local VISAGE = { aterre = "h_terre", cage = "h_pris", attrape = "h_pris", parti = "h_pris" }
local function debout(j) -- secondes avant qu'un raton à terre se relève
	return math.max(0, math.ceil((j:GetAttribute("DeboutA") or 0) - workspace:GetServerTimeNow()))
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
local bande = groupe(raton, UDim2.fromOffset(380, 330), UDim2.fromOffset(MARGE - 8, MARGE - 8), Vector2.zero)
local maPlaque = plaque(bande, UDim2.fromOffset(200, 54), UDim2.fromOffset(2, 2), Vector2.zero, 27)
maPlaque.UIStroke.Color, maPlaque.UIStroke.Transparency = H.JAUNE, 0.45 -- la mienne
local function tete(parent, taille, position) -- sur son disque sombre : elle se lit sur tous les murs
	local disque = cadre(parent, { AnchorPoint = CENTRE, Position = position, Size = UDim2.fromOffset(taille * 1.12, taille * 1.12), BackgroundColor3 = H.CHARBON, BackgroundTransparency = 0.16 })
	arrondir(disque, taille, 0)
	return icone(parent, "h_libre", taille, position), disque
end
local maTete = tete(bande, 44, UDim2.fromOffset(30, 29))
local nomClasse = gauche(mot(bande, "", UDim2.fromOffset(130, 24), UDim2.fromOffset(60, 5), MOYEN))
local coeurs = {}
for k = 1, CONFIG.Vies do
	coeurs[k] = icone(bande, "h_coeur", 18, UDim2.fromOffset(48 + k * 21, 40))
end
local function majCoeurs(liste, vie, avant)
	for k, c in liste do
		UI.dessiner(c, "h_coeur", k > vie and H.ETEINT or nil)
		if avant and k > vie and k <= avant then
			bond(c, 1.8)
		end
	end
end
au("Classe", function()
	local t = CONFIG.Classes[joueur:GetAttribute("Classe") or "Carry"].titre
	nomClasse.Text = t:sub(1, 1) .. t:sub(2):lower()
end)
local vieVue = CONFIG.Vies
au("Vie", function()
	local vie = joueur:GetAttribute("Vie") or CONFIG.Vies
	majCoeurs(coeurs, vie, vieVue)
	nomClasse.TextColor3 = vie <= 1 and H.ROUGE or H.OS -- dernier cœur
	vieVue = vie
end)
-- Les copains : visage, nom, puis leurs vies ou ce qui leur arrive.
local copains = {}
for k = 1, CONFIG.JoueursMax - 2 do
	local g = groupe(bande, UDim2.fromOffset(176, 42), UDim2.fromOffset(2, 16 + k * 48), Vector2.zero)
	g.Visible = false
	plaque(g, UDim2.fromOffset(166, 42), UDim2.new(), Vector2.zero, 21)
	local dessinTete = tete(g, 32, UDim2.fromOffset(23, 21))
	local c = { cadre = g, tete = dessinTete, nom = gauche(mot(g, "", UDim2.fromOffset(110, 18), UDim2.fromOffset(48, 3), PETIT)), etat = gauche(mot(g, "", UDim2.fromOffset(110, 17), UDim2.fromOffset(48, 21), PETIT)), coeurs = {} }
	for n = 1, CONFIG.Vies do
		c.coeurs[n] = icone(g, "h_coeur", 13, UDim2.fromOffset(40 + n * 16, 30))
	end
	copains[k] = c
end
local function majBande()
	local k = 0
	for _, j in ratons() do
		local s = j:GetAttribute("Statut") or "actif"
		if j == joueur then
			if maTete:GetAttribute("Etat") ~= s then
				maTete:SetAttribute("Etat", s)
				UI.dessiner(maTete, VISAGE[s] or "h_libre")
				bond(maTete, 1.3)
			end
			continue
		end
		k += 1
		local c = copains[k]
		if not c then
			break
		end
		c.cadre.Visible, c.nom.Text = true, j.DisplayName
		if c.vu ~= s then
			c.vu = s
			UI.dessiner(c.tete, VISAGE[s] or "h_libre", (s == "attrape" or s == "parti") and H.ETEINT or nil)
			bond(c.tete, 1.4)
		end
		local vie = j:GetAttribute("Vie") or CONFIG.Vies
		local debouts = s == "actif"
		if c.vie ~= vie or c.debout ~= debouts then
			c.vie, c.debout = vie, debouts
			majCoeurs(c.coeurs, vie)
			for _, x in c.coeurs do
				x.Visible = debouts
			end
		end
		c.etat.Text = debouts and "" or s == "aterre" and "À terre, " .. debout(j) .. " s" or s == "cage" and "En cage" or s == "attrape" and "Éliminé" or "Parti"
		c.etat.TextColor3 = s == "aterre" and H.JAUNE or s == "cage" and H.OS or H.CENDRE
	end
	for n = k + 1, #copains do
		copains[n].cadre.Visible = false
	end
end

-- Capacités, avec leurs touches.
local DESSIN_CLASSE = { Carry = "force", Sneak = "ombre", Brain = "oeil", Chaos = "megaphone" }
local tuiles = {
	classe = capacite(raton, "", "force", "G", -132, Enum.KeyCode.ButtonY, "Pouvoir"),
	frapper = capacite(raton, "", "poing", "Clic", -44, Enum.KeyCode.ButtonR2, "Frapper"),
	boule = capacite(raton, "Boule", "boule", "T", 44, Enum.KeyCode.ButtonR1, "Boule"),
	fromage = capacite(raton, "Fromage", "fromage", "H", 132, Enum.KeyCode.DPadRight, "Fromage"),
}
au("Classe", function()
	local id = joueur:GetAttribute("Classe") or "Carry"
	tuiles.classe.dessin, tuiles.classe.nom.Text = DESSIN_CLASSE[id], CONFIG.Classes[id].nom
	teinter(tuiles.classe, tuiles.classe.teinte or H.OS)
end)
-- Ce qu'on tient : poing, marteau ou objet à lancer.
local function majMain()
	tuiles.frapper.dessin = joueur:GetAttribute("Projectile") and "lancer" or joueur:GetAttribute("Marteau") and "marteau" or "poing"
	tuiles.frapper.nom.Text = joueur:GetAttribute("Projectile") and "Lancer" or "Frapper"
	teinter(tuiles.frapper, H.OS)
end
au("Projectile", majMain)
au("Marteau", majMain)

-- Souffle et bruit qu'on fait : ils vont ensemble, courir coûte l'un et trahit l'autre.
local marche = groupe(raton, UDim2.fromOffset(300, 20), UDim2.new(0.5, 0, 1, -124))
local pasIcone = icone(marche, "h_patte", 18, UDim2.fromOffset(9, 10))
local pasTexte = mot(marche, "", UDim2.fromOffset(300, 22), UDim2.fromOffset(150, -14), PETIT, nil, CENTRE)
local souffle = jauge(marche, 272, 5, UDim2.fromOffset(300, 10), Vector2.new(1, 0.5), H.JAUNE)
au("Endurance", function()
	local e = joueur:GetAttribute("Endurance") or 100
	animer(souffle, 0.12, { Size = UDim2.fromScale(e / 100, 1), BackgroundColor3 = e < 25 and H.ROUGE or H.JAUNE })
end)
local function majPas()
	local a, porte = joueur:GetAttribute("Allure"), joueur:GetAttribute("Porte")
	local seul = porte and porte:sub(-1) == "1"
	pasTexte.Text = seul and "Trop lourd, tout craque" or a == "sprint" and "On t'entend" or a == "discret" and "Silencieux" or "" -- marcher est normal : rien à dire
	pasTexte.TextColor3 = (seul or a == "sprint") and H.ROUGE or a == "discret" and H.CENDRE or H.OS
	UI.dessiner(pasIcone, "h_patte", pasTexte.TextColor3)
end
au("Allure", majPas)
au("Porte", majPas)

-- Le sac : il gonfle avec le butin, qui dépasse du col. Le nom et le prix de l'objet passent au-dessus quand on le ramasse.
local sac = plaque(raton, UDim2.fromOffset(190, 48), UDim2.new(1, -MARGE, 1, -MARGE), Vector2.new(1, 1), 24)
local echelleSac = Instance.new("UIScale")
echelleSac.Parent = sac
local dessinSac = groupe(sac, UDim2.fromOffset(190, 200), UDim2.fromOffset(34, 46), Vector2.new(0.5, 1))
do
	local e = Instance.new("UIScale")
	e.Scale, e.Parent = 0.32, dessinSac
end
local pivotSac = groupe(dessinSac, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 1), Vector2.new(0.5, 1))
local tailleSac = Instance.new("UIScale")
tailleSac.Parent = pivotSac
local depasse = groupe(pivotSac, UDim2.fromOffset(190, 90), UDim2.fromOffset(95, 34))
local TOILE, TOILE_S, TOILE_C = UI.rgb(128, 95, 61), UI.rgb(98, 70, 43), UI.rgb(152, 116, 78)
for _, f in {
	{ 95, 134, 164, 124, TOILE, 0.44 }, { 122, 138, 108, 116, TOILE_S, 0.44 }, { 86, 134, 142, 122, TOILE, 0.44 }, { 95, 84, 104, 60, TOILE, 0.4 }, { 95, 62, 92, 22, TOILE_C, 0.4 }, { 95, 76, 84, 8, H.JAUNE, 0.5 }, { 46, 160, 22, 4, H.FEUTRE, 0.5, 14 }, { 136, 168, 20, 4, H.FEUTRE, 0.5, -20 },
} do
	local p = cadre(pivotSac, { AnchorPoint = CENTRE, Position = UDim2.fromOffset(f[1], f[2]), Size = UDim2.fromOffset(f[3], f[4]), BackgroundColor3 = f[5], Rotation = f[7] or 0 })
	arrondir(p, 0, 0)
	p.UICorner.CornerRadius = UDim.new(f[6], 0)
end
local sacCompte = mot(sac, "", UDim2.fromOffset(48, 30), UDim2.fromOffset(88, 24), 26, H.OS, CENTRE)
local sacValeur = mot(sac, "", UDim2.fromOffset(62, 28), UDim2.fromOffset(148, 24), 22, H.JAUNE, CENTRE)
local nomPris = mot(sac, "", UDim2.fromOffset(380, 24), UDim2.new(1, 0, 0, -30), MOYEN, H.OS, Vector2.new(1, 0))
nomPris.TextXAlignment = Enum.TextXAlignment.Right
local plein, sacVu = false, 0
local function majSac()
	depasse:ClearAllChildren()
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
			nomPris.TextTransparency, nomPris.UIStroke.Transparency = 0, 0
			animer(nomPris, 3, { TextTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			animer(nomPris.UIStroke, 3, { Transparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		end
		if k <= 3 then -- les trois premiers dépassent du sac
			local i = icone(depasse, objet[1], 58, UDim2.fromOffset(95 + (k - (math.min(#objets, 3) + 1) / 2) * 40, 44 - k % 2 * 6))
			i.Rotation = (k - (math.min(#objets, 3) + 1) / 2) * 16
			if k == #objets and pris > sacVu then
				bond(i, 1.6)
			end
		end
	end
	local gros = joueur:GetAttribute("Porte") -- le gros lot ne va pas dans le sac : son nom et son prix restent au-dessus tant qu'on le tient
	if gros then
		local q = gros:split(":")
		local copie = "Dans les pattes : " .. q[1] .. ", $" .. q[2]
		if nomPris.Text ~= copie then
			nomPris.Text = copie
			bond(nomPris, 1.15)
		end
		animer(nomPris, 0.1, { TextTransparency = 0 })
		animer(nomPris.UIStroke, 0.1, { Transparency = 0 })
	elseif nomPris.Text:sub(1, 16) == "Dans les pattes " then
		nomPris.Text = ""
	end
	plein = pris >= max
	sacCompte.Text, sacCompte.TextColor3 = pris .. "/" .. max, plein and H.JAUNE or H.OS
	sacValeur.Text = total > 0 and "$" .. total or "vide"
	sacValeur.TextColor3 = total > 0 and H.JAUNE or H.CENDRE
	animer(tailleSac, 0.4, { Scale = 0.78 + 0.22 * pris / max }, REBOND)
	sacVu = pris
end
au("Sac", majSac)
au("SacMax", majSac)
au("Porte", majSac)

-- Le plan, sur un bout de papier : les murs, la rue en haut, la camionnette en bas.
local plan = plaque(raton, UDim2.fromOffset(150, 176), UDim2.new(), Vector2.new(1, 0), 8)
plan.BackgroundColor3, plan.BackgroundTransparency, plan.Rotation = H.CARTON, 0, 1.5
for _, p in { { 4, 4, 0.55 }, { 12, 12, 0 } } do -- bord usé, puis la feuille claire
	arrondir(cadre(plan, { Position = UDim2.fromOffset(p[1] / 2, p[1] / 2), Size = UDim2.new(1, -p[1], 1, -p[2]), BackgroundColor3 = H.CARTON:Lerp(p[3] > 0 and H.FEUTRE or H.OS, p[3] > 0 and 0.25 or 0.35) }), 6, 0)
end
local ECHELLE = 0.9 -- pixels par stud
local function surCarte(p)
	return UDim2.fromOffset(75 - math.clamp(p.X, -60, 60) * ECHELLE, 64 - math.clamp(p.Z, -100, 58) * ECHELLE)
end
do
	local T = CONFIG.TailleCase
	arrondir(cadre(plan, { AnchorPoint = CENTRE, Position = surCarte(Vector3.zero), Size = UDim2.fromOffset(CONFIG.Colonnes * T * ECHELLE + 4, CONFIG.Rangees * T * ECHELLE + 4), BackgroundTransparency = 1 }), 3, 3, H.FEUTRE)
	for c = 1, CONFIG.Colonnes do
		for l = 1, CONFIG.Rangees do
			local p = Vector3.new((c - (CONFIG.Colonnes + 1) / 2) * T, 0, (l - (CONFIG.Rangees + 1) / 2) * T)
			cadre(plan, { AnchorPoint = CENTRE, Position = surCarte(p), Size = UDim2.fromOffset(T * ECHELLE - 2, T * ECHELLE - 2), BackgroundColor3 = H.FEUTRE, BackgroundTransparency = c == 2 and 0.55 or 0.78 }) -- le couloir se voit mieux
		end
	end
	icone(plan, "h_camion", 28, surCarte(CONFIG.Decharge), nil, H.ROUGE:Lerp(H.FEUTRE, 0.3))
end
local moi = groupe(plan, UDim2.fromOffset(24, 24), UDim2.new())
moi.ZIndex = 5
arrondir(cadre(moi, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = H.CHARBON }), 12, 0)
icone(moi, "h_fleche", 18, UDim2.fromScale(0.5, 0.5), nil, H.JAUNE)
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
	arrondir(p, diametre, 2, H.CHARBON)
	return p
end

-- Le retour : une flèche vers la camionnette et sa distance, seulement quand le sac a quelque chose à livrer.
local retour = plaque(raton, UDim2.fromOffset(226, 48), UDim2.new(0, MARGE, 1, -MARGE), Vector2.new(0, 1), 24)
arrondir(cadre(retour, { Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = H.JAUNE }), 17, 0)
local versRetour = icone(retour, "h_fleche", 23, UDim2.fromOffset(24, 24), nil, H.CHARBON)
local but = gauche(mot(retour, "Camionnette", UDim2.fromOffset(112, 24), UDim2.fromOffset(50, 12), MOYEN))
local distance = gauche(mot(retour, "", UDim2.fromOffset(54, 24), UDim2.fromOffset(166, 12), MOYEN, H.JAUNE))

-- Où se trouve `position` pour celui qui regarde : à droite, vers le bas de l'écran, distance.
local function autour(h, position)
	local v = camera.CFrame.LookVector
	local avant = Vector3.new(v.X, 0, v.Z).Unit
	local d = (position - h.Position) * Vector3.new(1, 0, 1)
	return d:Dot(avant:Cross(Vector3.yAxis)), -d:Dot(avant), d.Magnitude
end

-- Danger : trois griffures qui se remplissent. Les bords ambre puis rouges, le cœur et la caméra qui panique sont dans le script Client.
local danger, majDanger = pastille(raton, { { "Ça rôde…", 156 }, { "Ça approche", 188 }, { { "COUCOU !", 168 }, { "IL A VU LE SAC", 236 } } })
local griffures = {}
for k = 1, 3 do
	griffures[k] = trait(danger, 11 + k * 12, 9, 6 + k * 12, 29, 5, H.ETEINT)
end
au("Danger", function()
	local d = joueur:GetAttribute("Danger") or 1
	local n = d >= 1 and 0 or d >= 0.7 and 1 or d >= 0.5 and 2 or 3
	majDanger(n)
	for k, g in griffures do
		g.BackgroundColor3 = k <= n and (n == 2 and H.CHARBON or H.OS) or H.ETEINT
	end
end)

-- Repéré : le cerf vient de nous entendre.
local repereTexte = mot(raton, "Repéré !", UDim2.fromOffset(620, 60), UDim2.fromScale(0.5, 0.36), GEANT, H.ROUGE, CENTRE)
repereTexte.TextTransparency, repereTexte.UIStroke.Transparency = 1, 1
function EFFETS.entendu()
	repereTexte.TextTransparency, repereTexte.UIStroke.Transparency, repereTexte.Rotation = 0, 0, -3
	animer(repereTexte, 1.3, { TextTransparency = 1, Rotation = 2 }, Enum.EasingStyle.Quint)
	animer(repereTexte.UIStroke, 1.3, { Transparency = 1 }, Enum.EasingStyle.Quint)
end
-- Dépôt : la valeur s'envole vers les baluchons du haut.
function EFFETS.livre(total)
	UI.son(93529351909119, 0.8)
	local t = mot(raton, "+$" .. total, UDim2.fromOffset(300, 80), UDim2.fromScale(0.5, 0.5), 76, H.JAUNE, CENTRE)
	bond(t, 1.5)
	task.wait(0.7)
	animer(t, 0.6, { Position = UDim2.new(0.5, 0, 0, 65), TextTransparency = 1 })
	animer(t.UIStroke, 0.6, { Transparency = 1 })
	task.wait(0.6)
	t:Destroy()
end

-- Le Cerveau voit le butin et son prix : partout avec sa capacité, tout près sinon.
local prix = {}
local function montrerPrix(objet, duree)
	if prix[objet] or not objet:IsA("BasePart") then
		return
	end
	local g = Instance.new("BillboardGui")
	g.Name, g.Adornee, g.AlwaysOnTop, g.Size, g.StudsOffsetWorldSpace, g.ResetOnSpawn = "Prix", objet, true, UDim2.fromOffset(90, 44), Vector3.new(0, 2, 0), false
	mot(g, "$" .. objet:GetAttribute("Valeur"), UDim2.fromScale(1, 1), nil, GROS, H.JAUNE)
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
			local p = repere(H.JAUNE, 11)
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
mot(aTerre, "Un copain peut te relever avant la capture", UDim2.fromOffset(640, 28), UDim2.fromOffset(0, 60), MOYEN)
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

-- Les sens. La ramure dit la distance : elle s'allume branche après branche, jaune puis rouge. La couronne et le point rouge disent d'où vient le bruit.
local RAYON, PORTEE_SONAR = 60, 90
local sens = groupe(cerf, UDim2.fromOffset(200, 216), UDim2.new())
do
	local e = Instance.new("UIScale")
	e.Scale, e.Parent = 0.86, sens
end
local radar = groupe(sens, UDim2.fromOffset(200, 200), UDim2.fromOffset(92, 132))
local couronne = {}
for k = 1, 40 do
	local a = (k - 0.5) / 40 * 2 * math.pi
	local b = cadre(radar, { AnchorPoint = CENTRE, Size = UDim2.fromOffset(3, 6), Rotation = math.deg(a), BackgroundColor3 = H.CENDRE })
	arrondir(b, 2, 0)
	couronne[k] = { barre = b, angle = a, x = math.sin(a), y = -math.cos(a), long = 0 }
end
local disque = cadre(radar, { AnchorPoint = CENTRE, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(RAYON * 2, RAYON * 2), BackgroundColor3 = H.CHARBON, BackgroundTransparency = 0.1 })
arrondir(disque, RAYON, 0)
icone(disque, "h_fleche", 20, UDim2.fromScale(0.5, 0.5), nil, H.JAUNE)
-- { x1, y1, x2, y2, épaisseur, branche } pour le côté droit, depuis le centre du radar.
local ramure, tetine = {}, groupe(radar, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5))
for _, r in {
	{ 11, -47, 20, -62, 8, 1 }, { 20, -62, 34, -72, 7, 1 }, { 19, -60, 13, -74, 5, 1 },
	{ 34, -72, 45, -87, 6, 2 }, { 31, -70, 30, -86, 5, 2 }, { 34, -72, 52, -73, 5, 2 },
	{ 45, -87, 46, -104, 5, 3 }, { 45, -87, 61, -96, 4, 3 }, { 30, -86, 25, -98, 4, 3 }, { 52, -73, 64, -80, 4, 3 },
} do
	for _, c in { -1, 1 } do
		table.insert(ramure, { trait(tetine, 100 + r[1] * c, 88 + r[2], 100 + r[3] * c, 88 + r[4], r[5], H.OS), r[6] })
	end
end
local chance, majChance = pastille(cerf, { { "Une odeur de poubelle", 278 }, { "Un raton est proche", 258 }, { { "COUCOU !", 172 } } })
icone(chance, "h_libre", 30, UDim2.fromOffset(34, 19))
local flairVu = 0
au("Proximite", function()
	local n = joueur:GetAttribute("Proximite") or 0
	majChance(n)
	for _, b in ramure do
		animer(b[1], 0.35, { BackgroundColor3 = n == 3 and H.ROUGE or b[2] <= n and H.JAUNE or H.OS })
	end
	if n > flairVu then -- il vient de sentir quelqu'un : la ramure frémit, une fois
		bond(tetine, 1.14)
	end
	flairVu = n
end)
local entendu = -math.huge
joueur:GetAttributeChangedSignal("Bruit"):Connect(function()
	entendu = os.clock()
end)
local echos = {} -- { point, position, heure }
local function echo(position)
	local p = cadre(disque, { AnchorPoint = CENTRE, Size = UDim2.fromOffset(13, 13), BackgroundColor3 = H.ROUGE, ZIndex = 4 })
	arrondir(p, 7, 0)
	bond(p, 2)
	table.insert(echos, { p, position, os.clock() })
	if #echos > 12 then
		table.remove(echos, 1)[1]:Destroy()
	end
end
EFFETS.leurre = echo -- vrai bruit ou leurre : le cerf ne sait pas
function EFFETS.bruit(perso)
	local h = perso and perso:FindFirstChild("HumanoidRootPart")
	if h then
		echo(h.Position)
	end
end
local function majSens(h)
	local dernier, force
	for k = #echos, 1, -1 do
		local p, position, heure = table.unpack(echos[k])
		local age = (os.clock() - heure) / 4
		if age >= 1 then
			p:Destroy()
			table.remove(echos, k)
		else
			local x, y, loin = autour(h, position)
			local e = math.min(loin / PORTEE_SONAR, 1) * (RAYON - 7) / math.max(loin, 0.01)
			p.Position = UDim2.new(0.5, x * e, 0.5, y * e)
			p.BackgroundTransparency = age
			if not dernier then -- le plus récent commande la couronne
				dernier, force = math.atan2(x, -y), 1 - age
			end
		end
	end
	local rumeur = math.exp(-(os.clock() - entendu) * 1.6) * 7
	for k, b in couronne do
		local vers = dernier and math.max(0, math.cos(b.angle - dernier)) ^ 7 * force or 0
		local long = math.floor(vers * 22 + rumeur * math.abs(math.sin(k * 1.3 + os.clock() * 17)))
		if long ~= b.long then
			b.long = long
			b.barre.Size = UDim2.fromOffset(3, 6 + long)
			b.barre.BackgroundColor3 = H.CENDRE:Lerp(H.JAUNE, math.min(long / 8, 1))
		end
		local r = RAYON + 8 + long / 2
		b.barre.Position = UDim2.new(0.5, b.x * r, 0.5, b.y * r)
	end
end

-- Qui on est : le portrait et le nom, comme les ratons. Pas de cœurs : le cerf n'en a pas.
local soi = plaque(cerf, UDim2.fromOffset(182, 54), UDim2.fromOffset(MARGE - 6, MARGE - 6), Vector2.zero, 27)
local tete = icone(soi, "cerf", 40, UDim2.fromOffset(32, 26))
local nomChasseur = gauche(mot(soi, "Le cerf", UDim2.fromOffset(114, 26), UDim2.fromOffset(60, 14), MOYEN))

-- Les ratons : une vignette chacun. Libre, sa tête suffit ; sinon les secondes à terre, une cage ou une croix.
local proies = groupe(cerf, UDim2.fromOffset(280, 60), UDim2.new(1, -MARGE, 0, 12), Vector2.new(1, 0))
local places = {}
for k = 1, CONFIG.JoueursMax - 1 do
	local g = plaque(proies, UDim2.fromOffset(60, 58), UDim2.new(1, -60 - 68 * (k - 1), 0, 0), Vector2.zero, 12)
	local p = { cadre = g, tete = icone(g, "h_libre", 44, UDim2.fromOffset(30, 28)) }
	local function badge(nom, largeur, fond)
		local b = cadre(g, { Name = nom, AnchorPoint = CENTRE, Position = UDim2.fromOffset(nom == "Secondes" and 30 or 50, 52), Size = UDim2.fromOffset(largeur, 24), BackgroundColor3 = fond, Visible = false, ZIndex = 3 })
		arrondir(b, 12, 2, H.CHARBON)
		return b
	end
	p.aterre, p.cage, p.attrape = badge("Secondes", 44, H.JAUNE), badge("Cage", 24, H.OS), badge("Croix", 24, H.ROUGE)
	p.etat = mot(p.aterre, "", UDim2.fromScale(1, 0.86), UDim2.fromScale(0, 0.07), PETIT, H.CHARBON)
	p.etat.UIStroke.Enabled = false
	for x = 0, 2 do
		trait(p.cage, 7 + x * 5, 7, 7 + x * 5, 17, 2, H.CHARBON)
	end
	trait(p.cage, 6, 6, 18, 6, 2, H.CHARBON)
	trait(p.cage, 6, 18, 18, 18, 2, H.CHARBON)
	trait(p.attrape, 8, 8, 16, 16, 3, H.OS)
	trait(p.attrape, 16, 8, 8, 16, 3, H.OS)
	places[k] = p
end
local function majProies()
	local l = ratons()
	for k, p in places do
		local j = l[k]
		p.cadre.Visible = j ~= nil
		local s = j and (j:GetAttribute("Statut") or "actif")
		if p.vu ~= s then
			if j then
				UI.dessiner(p.tete, VISAGE[s] or "h_libre", (s == "attrape" or s == "parti") and H.ETEINT or nil)
				bond(p.tete, 1.3)
				p.aterre.Visible, p.cage.Visible, p.attrape.Visible = s == "aterre", s == "cage", s == "attrape" or s == "parti"
				p.cadre.UIStroke.Color = s == "aterre" and H.JAUNE or H.OS
			end
			p.vu = s
		end
		if s == "aterre" then
			p.etat.Text = debout(j) .. " s"
		end
	end
end

-- La lueur : un sac plein brille de loin en ambre, un raton à terre en rouge. Marcher discrètement ou se cacher l'éteint.
local lueurs = {} -- [joueur] = contour
local function lueur(j, h)
	local perso = j:GetAttribute("Role") == "intrus" and j.Character
	local corps, statut = perso and perso:FindFirstChild("HumanoidRootPart"), j:GetAttribute("Statut")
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
		local couleur, contour = h and lueur(j, h), lueurs[j]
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
local function majChasseur() -- le lieu change le chasseur, donc son nom et deux de ses capacités
	local qui, id = CONFIG.chasseur(tableau:GetAttribute("Lieu"))
	nomChasseur.Text = qui.nom
	UI.dessiner(tete, id == "cerf" and "cerf" or "h_embuscade", id ~= "cerf" and H.ROUGE or nil)
	for n, c in pouvoirs do
		c.nom.Text = capaciteDe(n).court or capaciteDe(n).nom
	end
end
tableau:GetAttributeChangedSignal("Lieu"):Connect(majChasseur)
majChasseur()
local hache = capacite(cerf, "", "hache", "", 0, Enum.KeyCode.ButtonR2, "Frapper") -- au doigt seulement : à la souris, on voit la hache dans sa main
local aide = mot(cerf, "", UDim2.fromOffset(620, 28), UDim2.new(0.5, 0, 1, -132), MOYEN, H.OS, CENTRE)
local aideVue
local function expliquer(n)
	if n and n ~= aideVue then
		local d = capaciteDe(n)
		aide.Text = d.nom .. " : " .. d.effet:sub(1, 1):lower() .. d.effet:sub(2)
		bond(aide, 1.12)
	end
	aide.Visible, aideVue = n ~= nil, n
end
local machoires = {}
for k = 1, CONFIG.PiegesMax do
	machoires[k] = cadre(pouvoirs[3].cadre, { AnchorPoint = CENTRE, Position = UDim2.new(0.5, 30, 0.5, -15 + (k - (CONFIG.PiegesMax + 1) / 2) * 11), Size = UDim2.fromOffset(7, 7) })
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
local reveil = mot(cerf, "", UDim2.fromOffset(500, 40), UDim2.fromScale(0.5, 0.42), GROS, H.OS, CENTRE)
local dormait = false
local function majCapacites()
	local maintenant = workspace:GetServerTimeNow()
	local reste = (joueur:GetAttribute("Reveil") or 0) - maintenant
	local dort = reste > 0
	reveil.Text = dort and "Tu te réveilles dans " .. math.ceil(reste) or ""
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
	for _, p in liste do
		local t = Instance.new("Part")
		t.Size, t.Position, t.Color, t.Material, t.Shape = Vector3.new(0.9, 0.1, 0.9), p, H.ROUGE, Enum.Material.Neon, Enum.PartType.Block
		t.Anchored, t.CanCollide, t.CanQuery, t.CanTouch, t.CastShadow, t.Parent = true, false, false, false, false, workspace
		animer(t, 6, { Transparency = 1 }, Enum.EasingStyle.Quint).Completed:Once(function()
			t:Destroy()
		end)
	end
end

---------------------------------------------------------------- Micro : qui parle, et le nôtre

local micro = groupe(commun, UDim2.fromOffset(36, 36), UDim2.new(0.5, -118, 0, 46))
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
	if not cerf.Enabled then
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
		local y = rond and 0 or -16
		c.image.Size = UDim2.fromOffset(rond and 46 or 38, rond and 46 or 38)
		c.image.Position, c.compte.Position, c.barre.Position = UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, y), UDim2.new(0.5, 0, 0.5, 7)
		c.disque.Position = c.compte.Position
	end
	-- Au doigt, le pouce gauche marche et le droit appuie : tout ce qui se lit monte ou se centre.
	sens.AnchorPoint, sens.Position = Vector2.new(0, tactile and 0 or 1), tactile and UDim2.fromOffset(14, 56) or UDim2.new(0, MARGE - 8, 1, -MARGE)
	soi.Position = tactile and UDim2.fromOffset(MARGE + 10, 10) or UDim2.fromOffset(MARGE - 6, MARGE - 6)
	for k, m in machoires do -- les pièges restants : à droite de la tuile, ou sous le chiffre, dans l'anneau du bouton rond
		local d = k - (CONFIG.PiegesMax + 1) / 2
		m.Position = pouvoirs[3].rond and UDim2.new(0.5, d * 9, 0.5, 22) or UDim2.new(0.5, 30, 0.5, -15 + d * 11)
	end
	-- Une seule grille pour tous les écrans : l'équipe en haut à gauche, le temps au centre, le plan à droite, le sac en bas.
	-- Au doigt, les boutons prennent le bas à droite : le sac se range sous le plan, et la consigne passe sous le temps.
	bande.Position = tactile and UDim2.fromOffset(MARGE + 10, 10) or UDim2.fromOffset(MARGE - 8, MARGE - 8)
	aide.Position = UDim2.new(0.5, 0, 1, tactile and -40 or -132)
	local e = plan:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
	e.Parent, e.Scale = plan, tactile and 0.66 or 0.75
	plan.Position = UDim2.new(1, -MARGE, 0, 12)
	objectif.AnchorPoint = Vector2.new(tactile and 0.5 or 1, 0)
	objectif.Position = tactile and UDim2.new(0.5, 0, 0, 93) or UDim2.new(1, -MARGE, 0, role == "proprio" and 84 or 158)
	tailleObjectif()
	etape.Size = UDim2.new(1, -24, 1, -14)
	montrerObjectif()
	sac.AnchorPoint, sac.Position, echelleSac.Scale = Vector2.new(1, tactile and 0 or 1), tactile and UDim2.new(1, -MARGE + 4, 0, 135) or UDim2.new(1, -MARGE, 1, -MARGE), tactile and 0.72 or 1
	nomPris.AnchorPoint, nomPris.Position = Vector2.new(1, tactile and 0.5 or 0), tactile and UDim2.new(0, -12, 0.5, 0) or UDim2.new(1, 0, 0, -30)
	marche.Position = tactile and UDim2.new(0.5, -40, 1, -22) or UDim2.new(0.5, 0, 1, -124)
	majSac()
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
	statutTexte.Text = d and "DÉPART DANS " .. d or tableau:GetAttribute("EnManche") and "Partie en cours : la prochaine arrive" or tableau:GetAttribute("Statut") or ""
	statutTexte.TextColor3 = d and C.JAUNE or C.OS
end
for _, a in { "Statut", "Depart", "EnManche" } do
	tableau:GetAttributeChangedSignal(a):Connect(majStatut)
end
majStatut()
tableau:GetAttributeChangedSignal("Reste"):Connect(function()
	local reste = tableau:GetAttribute("Reste") or 0
	temps.Text = string.format("%d:%02d", reste // 60, reste % 60)
	temps.TextColor3 = (tableau:GetAttribute("Alarme") or reste <= 30) and H.ROUGE or H.OS
	if reste == 30 or reste <= 10 then
		bond(temps, 1.15)
	end
end)

effet.OnClientEvent:Connect(function(nom, ...)
	if EFFETS[nom] then
		EFFETS[nom](...)
	end
end)

local prochain = 0
RunService.Heartbeat:Connect(function()
	local h = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
	if raton.Enabled then -- plein, le sac se balance quand on court
		local ballant = plein and h and h.AssemblyLinearVelocity.Magnitude > 10
		pivotSac.Rotation = ballant and math.sin(os.clock() * 9) * 4 or 0
	end
	if os.clock() < prochain then -- pour le reste, quinze fois par seconde suffisent
		return
	end
	prochain = os.clock() + 1 / 15
	local alarme = false
	for _, p in pastilles do
		p.cadre.Visible = os.clock() < p.fin
		alarme = alarme or p.cadre.Visible
	end
	if conseil and os.clock() > conseilFin then
		conseil = nil
		majEtape()
	end
	-- Au doigt, la consigne et l'alerte partagent la même place : l'alerte passe devant.
	objectif.Visible = haut.Visible and etape.Text ~= "" and os.clock() < objectifFin and not (alarme and objectif.AnchorPoint.X == 0.5)
	if raton.Enabled and h then
		moi.Position = surCarte(h.Position)
		local v = camera.CFrame.LookVector
		moi.Rotation = math.deg(math.atan2(-v.X, v.Z))
		for _, j in Players:GetPlayers() do
			local hj = j ~= joueur and j:GetAttribute("Role") == "intrus" and j.Character and j.Character:FindFirstChild("HumanoidRootPart")
			if hj then
				points[j] = points[j] or repere(H.OS, 14)
				points[j].Position = surCarte(hj.Position)
				points[j].BackgroundColor3 = j:GetAttribute("Statut") == "aterre" and H.ROUGE or H.OS
			elseif points[j] then
				points[j]:Destroy()
				points[j] = nil
			end
		end
		majCapacite(tuiles.classe, joueur:GetAttribute("Recharge1"), CONFIG.Classes[joueur:GetAttribute("Classe") or "Carry"].recharge)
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
			but.Text = charge and "Camionnette" or "Trésor"
			versRetour.Rotation = math.deg(math.atan2(x, -y))
			distance.Text = not charge and math.abs(vers.Y - h.Position.Y) > 8 and (vers.Y > h.Position.Y and "En haut" or "En bas") or loin < 12 and "Ici" or math.floor(loin * 0.28 + 0.5) .. " m" -- un stud : 28 cm
		end
		majBande()
		if aTerre.Visible then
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
