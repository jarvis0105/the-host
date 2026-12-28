-- Trash Bandits : un joueur incarne le cerf chasseur, un à quatre joueurs incarnent les ratons voleurs.
-- Les ratons partent du hall, tiennent deux à quatre minutes dans la maison (Durees) et ramassent les pièces ; le chasseur les prend dès qu'il les touche.
-- Ce script construit la maison (différente à chaque manche), habille les joueurs et déroule les manches.
-- Règles et capacités : Partie. Achats et sauvegarde : Economie. Files et parties privées : Salon. Décor de la place : Hub.
-- À mettre dans ServerScriptService (Script). Le décor se construit seul au lancement.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config")) -- tous les réglages, prix et numéros de produits
local LUMINOSITE = 1.1
local CLASSES = { "Carry", "Sneak", "Brain", "Chaos" } -- quatre voix (Cris, Config.luau), et quatre teintes pour les copains de l'ordinateur ; les joueurs ont tous le corps RATON, à la couleur de leur combinaison
local RATON = "Brain"
local HUB = CONFIG.Hub
local LOBBY = CFrame.new(HUB + Vector3.new(0, 4, 25)) -- au milieu de la grande salle, face à la porte de la maison
local C, R, T = CONFIG.Colonnes, CONFIG.Rangees, CONFIG.TailleCase
local H, P, HP = CONFIG.HauteurMur, CONFIG.LargeurPorte, CONFIG.HauteurPorte

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end

local COULEURS = {
	mur = rgb(126, 120, 134),
	facade = rgb(156, 84, 66),
	toit = rgb(74, 54, 84),
	bois = rgb(122, 84, 56),
	boisClair = rgb(186, 140, 96),
	blanc = rgb(226, 218, 202),
	metal = rgb(160, 166, 172),
	noir = rgb(34, 34, 40),
	herbe = rgb(58, 92, 56),
	feuillage = rgb(52, 110, 70),
	lune = rgb(120, 150, 220),
	lampe = rgb(255, 200, 128), -- ampoule chaude
	or_ = rgb(172, 132, 58),
	intrus = rgb(150, 166, 172),
	proprio = rgb(168, 30, 28),
}
local M = Enum.Material
local TOILES = { rgb(124, 52, 44), rgb(58, 74, 86), rgb(168, 132, 72), rgb(74, 86, 62), rgb(92, 62, 74) }

---------------------------------------------------------------- Outils

local function creerPart(props, parent)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	for k, v in props do
		p[k] = v
	end
	-- Ombres partout (lampes et torches les projettent), sauf pour les toutes petites pièces (gain de FPS).
	if props.CastShadow == nil then
		p.CastShadow = p.Size.Magnitude > 4
	end
	p.Parent = parent
	return p
end

-- Raccourci pour le décor : un bloc ancré.
local function bloc(dossier, taille, position, couleur, materiau, nom, forme)
	return creerPart({
		Name = nom or "Deco",
		Size = taille,
		Position = position,
		Color = couleur,
		Material = materiau or Enum.Material.SmoothPlastic,
		Shape = forme or Enum.PartType.Block,
	}, dossier)
end

local function lumiere(part, portee, luminosite, couleur)
	local l = Instance.new("PointLight")
	l.Range = portee
	l.Brightness = luminosite
	l.Color = couleur
	l.Shadows = false
	l.Parent = part
	return l
end

local function creerTexte(parent, largeur, hauteur, texte, distanceMax)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(largeur, hauteur)
	gui.StudsOffset = Vector3.new(0, 2.5, 0)
	gui.MaxDistance = distanceMax or 40
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.PermanentMarker
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = texte
	label.Parent = gui
	gui.Parent = parent
	return label
end

-- Panneau avec un texte sur sa face tournée vers +Z.
local function panneau(dossier, taille, position, couleur, texte, tailleTexte)
	local p = bloc(dossier, taille, position, couleur, Enum.Material.Wood, "Panneau")
	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Back
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.LightInfluence = 0 -- lisible même de nuit
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(0.92, 0.88)
	label.Position = UDim2.fromScale(0.04, 0.06)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.PermanentMarker
	label.TextColor3 = COULEURS.blanc
	label.TextStrokeTransparency = 0.6
	label.TextWrapped = true
	label.TextScaled = true
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize = tailleTexte
	limite.Parent = label
	label.Text = texte
	label.Parent = gui
	gui.Parent = p
	return label
end

-- Effet visuel : une gerbe de particules à un endroit (confettis, étincelles, nuage…), qui disparaît seule.
local Debris = game:GetService("Debris")
local function eclat(position, couleurs, nombre, options)
	options = options or {}
	local support = Instance.new("Part")
	support.Anchored = true
	support.CanCollide = false
	support.CanQuery = false
	support.CanTouch = false
	support.Transparency = 1
	support.Size = Vector3.one
	support.Position = position
	local pe = Instance.new("ParticleEmitter")
	local cles = {}
	for k, c in couleurs do
		table.insert(cles, ColorSequenceKeypoint.new(#couleurs == 1 and (k - 1) or (k - 1) / (#couleurs - 1), c))
	end
	if #cles == 1 then
		table.insert(cles, ColorSequenceKeypoint.new(1, couleurs[1]))
	end
	pe.Color = ColorSequence.new(cles)
	pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, options.taille or 0.6), NumberSequenceKeypoint.new(1, 0) })
	pe.Lifetime = NumberRange.new(0.6, options.duree or 1.4)
	pe.Speed = NumberRange.new(options.vitesse or 12, (options.vitesse or 12) * 1.8)
	pe.SpreadAngle = Vector2.new(180, 180)
	pe.Acceleration = Vector3.new(0, options.gravite or -25, 0)
	pe.Rotation = NumberRange.new(0, 360)
	pe.RotSpeed = NumberRange.new(-200, 200)
	pe.LightEmission = options.lumineux and 1 or 0.3
	pe.Enabled = false
	pe.Parent = support
	support.Parent = workspace
	pe:Emit(nombre)
	Debris:AddItem(support, 3)
end
-- Sons (Creator Store, gratuits, créateurs vérifiés). Remplace un identifiant pour changer un son.
local SONS = {
	cloche = 9113849445,
	musique = 92277043831284, -- ambiance horreur en boucle
	planche = 9120805690,
	bonk = 132937320140224,
	-- Comique et horreur mélangés ; une liste = un son au hasard à chaque fois.
	couine = { 9125994570, 9125994773, 9125994778 }, -- jouet en caoutchouc
	sifflet = 9119197913, -- sifflet à coulisse : quelqu'un tombe
	chute = { 9113480915, 9113480917 },
	os = { 9119559518, 9119560180 },
	verre = { 9114614830, 9114615010 },
	metal = { 9125719520, 9113860586 },
	grelot = 9114826043,
	grogne = { 9114630281, 9114628818, 9114628620 }, -- le chasseur marmonne
	renifle = { 9114850355, 9114850608, 9114850358 },
	frisson = { 1842051776, 1842051779 },
	grince = { 9120839010, 9120839174, 9126263691 },
	coupure = 124307033081669,
	porte = 85624114152325,
	craquement = 9120830503,
	frappe = 9120972321,
	alarme = 131824351927349,
	poing = 132504023010884,
	tiroir = 9120830503,
	rugit = { 9113987603, 9113626413, 9125629454 }, -- créature, brame, fauve : joués graves
	parquet = { 9125563505, 9125563589, 9125563842, 9125563299 }, -- lattes qui grincent
	porteCave = 7309105153,
}
-- shortcut: objets Sound (simples) au lieu de la nouvelle Audio API (AudioPlayer + Emitter + Wire) ; passer à l'Audio API si on veut des effets audio.
local function jouerSon(nom, ou, volume, vitesse, portee)
	local s = Instance.new("Sound")
	local ids = SONS[nom] or nom
	s.SoundId = "rbxassetid://" .. (type(ids) == "table" and ids[math.random(#ids)] or ids)
	s.Volume = volume or 0.8
	s.PlaybackSpeed = (type(ids) == "table" and 0.9 + math.random() * 0.2 or 1) * (vitesse or 1)
	s.RollOffMaxDistance = portee or 120
	if typeof(ou) == "Vector3" then
		local support = Instance.new("Part")
		support.Anchored, support.CanCollide, support.CanQuery, support.CanTouch, support.Transparency = true, false, false, false, 1
		support.Size = Vector3.one
		support.Position = ou
		support.Parent = workspace
		s.Parent = support
		Debris:AddItem(support, 10)
	else
		s.Parent = ou or workspace -- sans pièce : entendu partout
		Debris:AddItem(s, 10)
	end
	s:Play()
end

local CONFETTIS = { rgb(172, 132, 58), rgb(120, 104, 84), rgb(206, 190, 160) } -- poussière dorée

-- Relie une invite (touche E) à son action ; gardée aussi pour l'accès de test de Studio.
local bruit -- défini avec le gameplay : signale un intrus bruyant au propriétaire
local etat = {} -- [joueur] = { pieces, total, chargeOk, sac, vie, cache = armoire, … }
local manche = nil -- nil hors manche
local Partie, Economie, Salon -- modules, branchés plus bas
local actions = {} -- vidé à la fin de chaque manche (toutes ces invites appartiennent à la maison)
local function racine(joueur)
	local perso = joueur.Character
	return perso and perso:FindFirstChild("HumanoidRootPart")
end

local function brancher(prompt, action)
	actions[prompt] = action
	prompt.Style = Enum.ProximityPromptStyle.Custom -- dessinée par le script client
	prompt.Triggered:Connect(function(joueur)
		-- Le client annonce qu'il a appuyé : on vérifie qu'il est vraiment là.
		local h, support = racine(joueur), prompt.Parent
		if not (h and Partie.controler(joueur)) or support and support:IsA("BasePart") and (h.Position - support.Position).Magnitude > prompt.MaxActivationDistance + 10 then
			return
		end
		action(joueur)
	end)
end

-- Tout déplacement voulu par le serveur passe ici : le contrôle des triches (Partie.controler) sait alors qu'il est normal.
local function teleporter(joueur, cf)
	local e, h = etat[joueur], racine(joueur)
	if e and h then
		-- Le client peut encore envoyer une fois son ancienne position : l'aller-retour est permis pendant deux secondes.
		e.credit, e.grace = 60 + 2 * (cf.Position - h.Position).Magnitude, os.clock() + 2
		e.sur, e.surTemps = cf, os.clock()
	end
	if joueur.Character then
		joueur.Character:PivotTo(cf)
	end
end

local function vitesse(joueur, v)
	local h = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
	if h then
		h.WalkSpeed = v
	end
end

-- Sur la place : on se voit de dos (3e personne). Dans la maison : première personne, pour la peur.
local function camera(joueur, premierePersonne)
	joueur:SetAttribute("EnPartie", premierePersonne)
	if premierePersonne then
		joueur.CameraMode = Enum.CameraMode.LockFirstPerson
	else
		joueur.CameraMode = Enum.CameraMode.Classic
		-- Force la caméra à reculer derrière le personnage, puis laisse le joueur zoomer librement.
		joueur.CameraMinZoomDistance = 12
		task.delay(0.5, function()
			if joueur.Parent then
				joueur.CameraMinZoomDistance = 0.5
			end
		end)
	end
end

local function placer(joueur, cf)
	if racine(joueur) then
		teleporter(joueur, cf)
	end
	camera(joueur, cf ~= LOBBY)
end

-- Un joueur mobile peut voir une pub au chargement : on ne le fait jouer qu'une fois vraiment connecté.
local function pret(joueur)
	local ok, presence = pcall(function()
		return joueur.Presence
	end)
	return (not ok or presence == Enum.PlayerPresence.Connected) and racine(joueur) ~= nil
end

---------------------------------------------------------------- Plan de la maison (logique pure, testée au démarrage)

-- Une vraie maison : ces 7 pièces mélangées de part et d'autre d'un long couloir, plus le hall des escaliers, et le grand salon ouvert sur l'entrée (toujours à la même place).
local TYPES_PIECES = { "Cuisine", "Salle à manger", "Chambre", "Chambre", "Bureau", "Salle de bain", "Buanderie" }

local function id(c, r)
	return (r - 1) * C + c
end

local function colRang(i)
	return (i - 1) % C + 1, (i - 1) // C + 1
end

local function cle(a, b)
	if a > b then
		a, b = b, a
	end
	return a .. "-" .. b
end

local function voisins(i)
	local c, r = colRang(i)
	local v = {}
	if c > 1 then table.insert(v, i - 1) end
	if c < C then table.insert(v, i + 1) end
	if r > 1 then table.insert(v, i - C) end
	if r < R then table.insert(v, i + C) end
	return v
end

local function genererPlan(rng)
	local ouvert = {}
	-- Arbre couvrant par parcours en profondeur aléatoire : toutes les pièces sont reliées.
	local vu = { [1] = true }
	local pile = { 1 }
	while #pile > 0 do
		local libres = {}
		for _, v in voisins(pile[#pile]) do
			if not vu[v] then
				table.insert(libres, v)
			end
		end
		if #libres == 0 then
			table.remove(pile)
		else
			local v = libres[rng:NextInteger(1, #libres)]
			vu[v] = true
			ouvert[cle(pile[#pile], v)] = true
			table.insert(pile, v)
		end
	end
	local ajoutees = 0
	for _ = 1, 100 do
		if ajoutees >= CONFIG.PortesEnPlus then
			break
		end
		local i = rng:NextInteger(1, C * R)
		local vs = voisins(i)
		local k = cle(i, vs[rng:NextInteger(1, #vs)])
		if not ouvert[k] then
			ouvert[k] = true
			ajoutees += 1
		end
	end
	-- Hall : pas de porte à l'ouest (les escaliers y sont) ; les ouvertures autour gardent toutes les pièces reliées.
	local hall = id(2, 2)
	ouvert[cle(hall, hall - 1)] = nil
	for _, k in { cle(hall, hall - C), cle(hall, hall + C), cle(hall, hall + 1), cle(1, 2), cle(1, 1 + C), cle(id(2, R - 1), id(2, R)) } do
		ouvert[k] = true
	end
	local sortie = id((C + 1) / 2, R) -- au milieu : l'allée du jardin mène au porche
	-- Le grand salon n'a pas de mur côté entrée ; à l'est, l'escalier de la galerie prend la place de la porte.
	for _, k in { cle(sortie, id(1, R)), cle(id(1, R), id(1, R - 1)), cle(id(3, R), id(3, R - 1)), cle(id(3, R - 1), hall + 1) } do
		ouvert[k] = true
	end
	ouvert[cle(sortie, id(3, R))] = nil
	local melange = table.clone(TYPES_PIECES)
	rng:Shuffle(melange)
	local types, k = {}, 0
	for i = 1, C * R do
		if i == sortie then
			types[i] = "Entrée"
		elseif i == hall then
			types[i] = "Hall"
		elseif i == id(1, R) then
			types[i] = "Salon"
		elseif colRang(i) == 2 then
			types[i] = "Couloir"
		else
			types[i] = melange[k % #melange + 1]
			k += 1
		end
	end
	return { ouvert = ouvert, types = types, sortie = sortie, hall = hall }
end

-- Nombre de portes à franchir depuis `depart` pour atteindre chaque pièce.
local function distances(plan, depart)
	local d = { [depart] = 0 }
	local file, n = { depart }, 1
	while file[n] do
		local a = file[n]
		n += 1
		for _, b in voisins(a) do
			if d[b] == nil and plan.ouvert[cle(a, b)] then
				d[b] = d[a] + 1
				table.insert(file, b)
			end
		end
	end
	return d
end

for graine = 1, 40 do
	local p = genererPlan(Random.new(graine))
	local d = distances(p, 1)
	for i = 1, C * R do
		assert(d[i], "plan " .. graine .. " : pièce " .. i .. " inaccessible")
	end
	local _, rangSortie = colRang(p.sortie)
	assert(table.find(p.types, "Cuisine") and p.types[id(1, R)] == "Salon", "pièces manquantes")
	assert(rangSortie == R, "la sortie doit donner dehors (rangée du bas)")
end

---------------------------------------------------------------- Construction de la maison

local function centre(i) -- dessus du sol, au milieu de la pièce
	local c, r = colRang(i)
	return Vector3.new((c - (C + 1) / 2) * T, 1, (r - (R + 1) / 2) * T)
end

-- Mur de la longueur d'une case, le long de X (le long de Z sinon), avec ou sans ouverture au milieu.
local function mur(dossier, base, leLongDeX, avecPorte, epaisseur, couleur, materiau)
	local function segment(decalage, longueur, hauteur, bas)
		bloc(
			dossier,
			leLongDeX and Vector3.new(longueur, hauteur, epaisseur) or Vector3.new(epaisseur, hauteur, longueur),
			base + (leLongDeX and Vector3.new(decalage, 0, 0) or Vector3.new(0, 0, decalage)) + Vector3.new(0, bas + hauteur / 2, 0),
			couleur,
			materiau,
			"Mur"
		)
	end
	if not avecPorte then
		segment(0, T, H, 0)
		return
	end
	local vide = P + 0.3 -- en retrait derrière l'encadrement : deux faces confondues scintillent
	local cote = (T - vide) / 2
	segment(-(vide + cote) / 2, cote, H, 0)
	segment((vide + cote) / 2, cote, H, 0)
	segment(0, vide, H - HP - 0.15, HP + 0.15) -- linteau
end

-- Textures dessinées (Creator Store, gratuites), teintées par la couleur donnée.
local TEXTURES = { parquet = 8538260847, platre = 5985468938, planches = 1310764884 }
local function texturer(part, face, nom, couleur, taille)
	local x = Instance.new("Texture")
	x.Texture = "rbxassetid://" .. TEXTURES[nom]
	x.Face, x.Color3 = face, couleur
	x.StudsPerTileU, x.StudsPerTileV = taille, taille
	x.Parent = part
end
local function faceVers(normale)
	return normale.Z > 0.5 and Enum.NormalId.Back or normale.Z < -0.5 and Enum.NormalId.Front or normale.X > 0.5 and Enum.NormalId.Right or Enum.NormalId.Left
end

-- Encadrement en bois d'une ouverture (dépasse du mur des deux côtés).
local function cadre(dossier, base, leLongDeX)
	local poteau = leLongDeX and Vector3.new(0.6, HP, 1.5) or Vector3.new(1.5, HP, 0.6)
	local axe = leLongDeX and Vector3.new(1, 0, 0) or Vector3.new(0, 0, 1)
	for _, s in { -1, 1 } do
		bloc(dossier, poteau, base + axe * s * (P / 2 + 0.3) + Vector3.new(0, HP / 2, 0), rgb(82, 58, 43), Enum.Material.Wood, "Cadre")
	end
	local haut = leLongDeX and Vector3.new(P + 1.2, 0.6, 1.5) or Vector3.new(1.5, 0.6, P + 1.2)
	bloc(dossier, haut, base + Vector3.new(0, HP + 0.3, 0), rgb(82, 58, 43), Enum.Material.Wood, "Cadre")
end

-- Porte battante qu'on ouvre et ferme (touche E) : le propriétaire en ferme pour piéger, les intrus la claquent derrière eux.
local TweenService = game:GetService("TweenService")
local function porteBattante(dossier, base, leLongDeX, rng, angle)
	local largeur, hauteur = P - 0.4, HP - 0.04
	local fermee = CFrame.new(base + Vector3.new(0, hauteur / 2, 0)) * (leLongDeX and CFrame.identity or CFrame.Angles(0, math.rad(90), 0))
	-- Rotation autour de la charnière (bord gauche du battant).
	local ouverte = fermee * CFrame.new(-largeur / 2, 0, 0) * CFrame.Angles(0, math.rad(angle), 0) * CFrame.new(largeur / 2, 0, 0)
	local battant = creerPart({ Name = "Porte", Size = Vector3.new(largeur, hauteur, 0.4), Color = rgb(108, 42, 34), Material = Enum.Material.Wood, CastShadow = true }, dossier)
	local estOuverte = false -- toutes fermées au départ : une porte ouverte veut dire que quelqu'un est passé
	battant.CFrame = fermee
	local function souder(props, decalage)
		props.Anchored, props.CanCollide, props.Massless = false, false, true
		local p = creerPart(props, nil)
		p.CFrame = battant.CFrame * decalage
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1 = battant, p
		w.Parent = p
		p.Parent = battant
	end
	for _, z in { -0.26, 0.26 } do
		-- Deux panneaux en relief et une poignée ronde sur chaque face.
		souder({ Name = "Relief", Size = Vector3.new(largeur - 2, 3.4, 0.16), Color = rgb(84, 30, 26), Material = Enum.Material.Wood }, CFrame.new(0, 1.7, z))
		souder({ Name = "Relief", Size = Vector3.new(largeur - 2, 2, 0.16), Color = rgb(84, 30, 26), Material = Enum.Material.Wood }, CFrame.new(0, -2.1, z))
		souder({ Name = "Poignee", Size = Vector3.one * 0.55, Color = rgb(170, 160, 150), Material = Enum.Material.Metal, Shape = Enum.PartType.Ball }, CFrame.new(largeur / 2 - 0.6, -0.4, z * 1.9))
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Porte"
	prompt.ActionText = estOuverte and "Fermer" or "Ouvrir"
	prompt.MaxActivationDistance = 6
	prompt.RequiresLineOfSight = false
	prompt.Parent = battant
	local libre = 0
	-- Chaque porte a sa voix, toujours la même : la cave en métal, l'étage qui couine, le rez-de-chaussée plus grave à l'ouest qu'à l'est. À l'oreille, on sait laquelle.
	local lieu = base.Y < 0 and "porteCave" or "porte"
	local ton = base.Y < 0 and 0.8 or 1 + base.X / 110 + base.Z / 400
	brancher(prompt, function(joueur)
		if os.clock() < libre then
			return
		end
		libre = os.clock() + 0.5
		estOuverte = not estOuverte
		prompt.ActionText = estOuverte and "Fermer" or "Ouvrir"
		battant.CanCollide = false -- ni en pivotant, ni ouverte : elle ne coince personne. Solide une fois refermée.
		task.delay(0.4, function()
			battant.CanCollide = not estOuverte
		end)
		local cerf = manche and joueur == manche.proprio -- il pousse la porte d'un coup d'épaule : on sait que c'est lui
		TweenService:Create(battant, TweenInfo.new(cerf and 0.22 or 0.35, cerf and Enum.EasingStyle.Back or Enum.EasingStyle.Quad), { CFrame = (estOuverte and ouverte or fermee) + (battant:GetAttribute("Decale") or Vector3.zero) }):Play()
		if cerf and estOuverte and not joueur:GetAttribute("Embuscade") then
			jouerSon("frappe", battant.Position, 1, 0.55, 90)
		end
		local doux = joueur:GetAttribute("Role") == "intrus" and joueur:GetAttribute("Allure") ~= "sprint" -- poussée en marchant : pas un bruit
		jouerSon(lieu, battant.Position, doux and 0.15 or 0.9, ton)
		if base.Y > 13 then
			jouerSon("grince", battant.Position, doux and 0.1 or 0.7, ton)
		end
		if not doux then
			bruit(joueur, CONFIG.PorteeBruit.porte)
		end
	end)
	return battant
end

-- Décor posé contre un mur : `normale` pointe vers l'intérieur de la pièce.
local function fenetre(dossier, centreMur, normale, leLongDeX, vueDedans)
	local cadreTaille = leLongDeX and Vector3.new(6, 5, 0.3) or Vector3.new(0.3, 5, 6)
	local vitreTaille = leLongDeX and Vector3.new(5, 4, 0.2) or Vector3.new(0.2, 4, 5)
	local pos = centreMur + Vector3.new(0, 6.5, 0)
	bloc(dossier, cadreTaille, pos + normale * 0.55, COULEURS.blanc)
	local vitre = bloc(dossier, vitreTaille, pos + normale * 0.7, vueDedans and rgb(24, 32, 58) or rgb(232, 184, 104), Enum.Material.Neon, "Vitre")
	local barre = leLongDeX and Vector3.new(0.2, 4, 0.25) or Vector3.new(0.25, 4, 0.2)
	bloc(dossier, barre, pos + normale * 0.8, COULEURS.blanc)
	return vitre
end

-- Un emplacement de tableau, au milieu d'un pan de mur : Salon décide ce qu'on y accroche, selon le lieu (S.accrocher). `grand` : au grand salon.
local function tableau(dossier, centreMur, normale, grand)
	local p = bloc(dossier, Vector3.new(grand and 6 or 4.6, 3.6, 0.3), Vector3.zero, COULEURS.noir, nil, "Tableau")
	p.CFrame = CFrame.lookAlong(centreMur + Vector3.new(0, 6.7, 0) + normale * 0.7, normale)
	p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = 1, false, false, false, false
	p:SetAttribute("Grand", grand and true or nil)
end

-- Meubles : listes de blocs { taille, centre relatif au sol du meuble, couleur, matériau, forme, rotation, "feu" ? }.
-- Un meuble regarde vers +Z ; PIECES le place et le tourne ({ position, blocs, angle }).
-- Ils sont posés dans les coins : le milieu des murs (les portes) et le centre (les objets à voler) restent libres.
local B, Cy, Bo = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
local DEBOUT = CFrame.Angles(0, 0, math.rad(90)) -- cylindre vertical
local PROFOND = CFrame.Angles(0, math.rad(90), 0) -- cylindre dans la profondeur
local V = Vector3.new
local NOYER, CHENE, LAITON = rgb(92, 58, 40), rgb(176, 124, 76), rgb(214, 170, 80)

local function tapis(taille, couleur)
	return {
		{ V(taille.X, 0.1, taille.Z), V(0, 0.05, 0), couleur:Lerp(COULEURS.or_, 0.3), M.Carpet },
		{ V(taille.X - 0.3, 0.06, taille.Z + 0.9), V(0, 0.03, 0), rgb(176, 162, 134), M.Fabric }, -- franges
		{ V(taille.X - 0.8, 0.1, taille.Z - 0.8), V(0, 0.07, 0), couleur, M.Carpet },
		{ V(taille.X - 2.6, 0.1, taille.Z - 2.6), V(0, 0.09, 0), couleur:Lerp(COULEURS.blanc, 0.18), M.Carpet },
	}
end

-- Le grand tapis du salon : gris-bleu, bordure à losanges, médaillon.
local function persan(l, p)
	local FOND, SOMBRE, CLAIR = rgb(72, 70, 80), rgb(38, 36, 46), rgb(164, 152, 136)
	local t = {
		{ V(l, 0.08, p), V(0, 0.04, 0), SOMBRE, M.Carpet }, { V(l - 0.7, 0.08, p - 0.7), V(0, 0.06, 0), CLAIR, M.Carpet }, { V(l - 1, 0.08, p - 1), V(0, 0.08, 0), SOMBRE, M.Carpet },
		{ V(l - 3.4, 0.08, p - 3.4), V(0, 0.1, 0), CLAIR, M.Carpet }, { V(l - 3.7, 0.08, p - 3.7), V(0, 0.12, 0), FOND, M.Carpet },
	}
	for _, d in { { 5.4, CLAIR }, { 5, SOMBRE }, { 3, rgb(112, 50, 50) }, { 1.4, CLAIR } } do
		table.insert(t, { V(d[1], 0.08, d[1]), V(0, 0.14 + #t * 0.003, 0), d[2], M.Carpet, nil, CFrame.Angles(0, math.rad(45), 0) })
	end
	for k = -5, 5 do
		for _, c in { -1, 1 } do
			table.insert(t, { V(0.8, 0.08, 0.8), V(k * (l - 2.4) / 11, 0.11, c * (p / 2 - 1.1)), k % 2 == 0 and rgb(112, 50, 50) or CLAIR, M.Carpet, nil, CFrame.Angles(0, math.rad(45), 0) })
		end
	end
	return t
end

local function cartons()
	local t = {}
	for k, d in { { V(0, 1.1, 0), 8 }, { V(2.5, 1.1, 0.3), -14 }, { V(0.6, 3.3, 0.1), 22 } } do
		local a = CFrame.Angles(0, math.rad(d[2]), 0)
		table.insert(t, { V(2.4, 2.2, 2.4), d[1], rgb(176, 136, 90), M.Cardboard, B, a })
		table.insert(t, { V(2.44, 0.1, 0.5), d[1] + V(0, 1.08, 0), rgb(210, 190, 130), nil, B, a })
	end
	return t
end

local SUD = 180 -- angle d'un meuble en blocs adossé au mur du fond
-- Meubles des pièces, au choix :
--   { "N" | "S" | "O" | "E", place le long du mur, "Modele" } : un modèle de ServerStorage.Modeles adossé à ce mur ;
--   { position, "Modele", angle } : posé librement ;
--   { position, blocs, angle } : dessiné en blocs.
-- Les coins servent de rangement : le milieu des murs (les portes) reste libre.
local PIECES = {
	Hall = {
		lustre = true,
		rideau = rgb(110, 34, 42),
		sol = rgb(206, 166, 128),
		papier = rgb(122, 34, 38),
		meubles = function()
			return {
				{ V(0, 0, 0), tapis(V(5, 0, 27.4), rgb(92, 24, 30)) },
				{ "N", 9, "Horloge" },
				{ "E", 9, "Commode" },
				{ "S", 9.4, "Plante" },
			}
		end,
	},
	Couloir = {
		rideau = rgb(110, 34, 42),
		sol = rgb(206, 166, 128),
		papier = rgb(122, 34, 38),
		meubles = function()
			return {
				{ V(0, 0, 0), tapis(V(5, 0, 27.4), rgb(92, 24, 30)) },
				{ "O", 9, "Bibliotheque" },
				{ "O", -9, "Commode" },
				{ "E", 9.4, "Fauteuil" },
				{ "E", -10, "Horloge" },
				{ V(4.2, 0, 6.2), "Plante" },
			}
		end,
		armoire = true,
	},
	["Entrée"] = {
		rideau = rgb(110, 34, 42),
		sol = rgb(214, 176, 140),
		papier = rgb(122, 34, 38),
		meubles = function()
			return {
				{ V(0, 0, 0), tapis(V(5, 0, 27.4), rgb(92, 24, 30)) },
				{ "N", -7.4, "Horloge" },
				{ "N", 7.6, "Commode" },
				{ "S", -8, "Commode" },
				{ "S", -11.4, "Plante" },
			}
		end,
	},
	Salon = {
		lustre = true,
		rideau = rgb(120, 40, 40),
		sol = rgb(206, 148, 104),
		papier = rgb(122, 34, 38),
		meubles = function()
			return {
				-- Le coin du feu : deux grands canapés face à face, le milieu reste libre (le cerf peut s'y réveiller).
				{ "O", 0, "GrandeCheminee" },
				{ V(-1, 0, 1.4), persan(19, 13) },
				{ V(-2.4, 0, -5.8), "Canape", 0 },
				{ V(-2.4, 0, 8.6), "Canape", 180 },
				{ V(-6, 0, 1.4), "TableBasse", 90 },
				{ V(3.8, 0, -5.8), "Gueridon" },
				{ V(3.8, 0, 8.8), "Gueridon", 180 },
				{ V(8.4, 0, 3.4), "Fauteuil", -98 },
				{ "O", -9.8, "Bibliotheque" },
				{ V(-11.6, 0, 7), "Plante", 20 },
				-- Sous la galerie, de part et d'autre de la porte
				{ "N", -8.6, "Tele" },
				{ "N", 7.6, "Bibliotheque" },
				{ "N", 11.8, "Gramophone" },
				{ "S", 9.6, "Commode" },
				{ "S", 12.4, "Plante" },
				{ V(-8.6, 0, 11.6), "LampePied" },
			}
		end,
	},
	Cuisine = {
		lustre = true,
		rideau = rgb(150, 130, 70),
		sol = rgb(206, 198, 186),
		carreaux = rgb(214, 206, 190), -- carrelage au sol et sur le bas des murs
		papier = rgb(70, 104, 66),
		meubles = function()
			return {
				-- Le coin cuisson, en L
				{ "N", -8.4, "PlanTravail" },
				{ "O", -7.8, "Cuisiniere" },
				-- L'îlot : on tourne autour
				{ V(8, 0, 7.4), tapis(V(9, 0, 7), rgb(70, 74, 78)) },
				{ V(8, 0, 7), "Ilot" },
				{ V(6.6, 0, 9.6), "Tabouret" },
				{ V(9.4, 0, 9.8), "Tabouret", 14 },
				{ "N", 7.4, "Frigo" },
				{ "N", 11.6, "Plante" },
				{ V(-8.4, 0, 7.6), "Table" },
				{ V(-10, 0, 4.4), "ChaiseBois", 0 },
				{ V(-6.6, 0, 10.8), "ChaiseBois", 172 },
				{ "E", -8, "Commode" },
				{ "O", 6.6, "RailHerbes", 5.4 },
				{ "S", 8.6, "PorteAssiettes", 5 },
				{ "S", -9, "HorlogeMurale", 5.4 },
				{ "E", 11.2, "CaissePommes" },
				{ "S", 4.7, "BalaiSeau" },
			}
		end,
	},
	["Salle à manger"] = {
		lustre = true,
		rideau = rgb(84, 30, 46),
		sol = rgb(198, 150, 116),
		papier = rgb(98, 32, 58),
		meubles = function()
			local t = {
				{ V(-7.8, 0, -7.6), tapis(V(11, 0, 9), rgb(58, 40, 62)) },
				{ V(-7.8, 0, -7.6), "Table" },
				{ "S", 9.4, "Commode" },
				{ "S", -10.6, "Gueridon" },
				{ "N", 11, "Plante" },
				{ "O", 7.2, "Buffet" },
				{ "E", 8.8, "Desserte" },
				{ "N", 6.4, "PorteAssiettes", 5 },
				{ "N", -10.4, "HorlogeMurale", 5.2 },
			}
			for _, x in { -2, 2 } do
				table.insert(t, { V(-7.8 + x, 0, -10.8), "ChaiseBois", 0 })
				table.insert(t, { V(-7.8 + x, 0, -4.4), "ChaiseBois", 180 + x * 9 })
			end
			return t
		end,
		armoire = true,
	},
	Chambre = {
		rideau = rgb(70, 62, 110),
		sol = rgb(222, 180, 140),
		papier = rgb(46, 66, 98),
		meubles = function()
			return {
				{ V(-4, 0, -2), tapis(V(17, 0, 10), rgb(122, 26, 34)) },
				{ "N", -9.8, "Lit" },
				{ V(-8.5, 0, -2.2), "Malle" },
				{ "N", -5.2, "Chevet" },
				{ "S", 8.6, "PosteOrdi" },
				{ "S", 9, "Etagere", 6.6 },
				{ "S", -8.6, "Commode" },
				{ "S", -4.8, "AfficheRaton", 4.4 },
				{ "O", 6.4, "AfficheRaton", 4.4 },
				{ "O", 9.4, "Fauteuil" },
				{ "E", 11.6, "Plante" },
				{ "N", 7.6, "PorteManteau", 4.4 },
				{ "E", 7.6, "Valises" },
				{ "O", -9.4, "Raquettes", 5 },
				{ V(11.4, 0, -11.8), cartons(), 0 },
			}
		end,
		armoire = true,
	},
	Bureau = {
		rideau = rgb(40, 66, 48),
		sol = rgb(186, 138, 104),
		papier = rgb(36, 74, 56),
		meubles = function()
			return {
				{ V(0, 0, 2), tapis(V(9, 0, 7), rgb(44, 66, 52)) },
				{ V(-8.8, 0, -8.6), "Bureau", 180 },
				{ V(-8.8, 0, -11.6), "ChaiseBois", 14 },
				{ "S", -9.8, "Bibliotheque" },
				{ "S", 9.8, "Bibliotheque" },
				{ V(8.6, 0, 6.6), "Fauteuil", 205 },
				{ V(4.9, 0, 8), "LampePied" },
				{ "N", 9, "CoffreFort" },
				{ "N", 5.6, "Etagere", 6 },
				{ "O", 7.4, "Classeur" },
				{ "O", -8.8, "CarteMurale", 5 },
				{ V(-5.1, 0, -12), "Globe" },
				{ "N", -9.4, "Barometre", 5.2 },
				{ "S", 5.4, "HorlogeMurale", 5.2 },
				{ "E", 10.6, "Plante" },
				{ V(-5.4, 0, -4.4), { -- dossiers tombés du bureau
					{ V(1, 0.05, 1.3), V(0, 0.16, 0), rgb(214, 202, 176), nil, B, CFrame.Angles(0, 0.5, 0) },
					{ V(1, 0.05, 1.3), V(0.9, 0.2, 0.5), rgb(196, 178, 140), nil, B, CFrame.Angles(0, -0.4, 0) },
					{ V(1.1, 0.05, 1.4), V(-0.6, 0.22, 0.9), rgb(150, 112, 70), M.Cardboard, B, CFrame.Angles(0, 1.1, 0) },
				} },
			}
		end,
		armoire = true,
	},
	["Salle de bain"] = {
		rideau = rgb(160, 160, 158),
		sol = rgb(176, 190, 194),
		carreaux = rgb(150, 176, 178), -- carrelage au sol et sur le bas des murs
		papier = rgb(104, 148, 152),
		meubles = function()
			return {
				{ "N", -8.4, "Baignoire" },
				{ V(-8.4, 0, -6.6), tapis(V(5, 0, 3), rgb(140, 86, 80)) },
				{ "S", 9.6, "Lavabo" },
				{ V(9.6, 0, 12.9), { -- vieux miroir
					{ V(3.2, 3.8, 0.4), V(0, 6.6, 0), NOYER, M.Wood },
					{ V(2.8, 3.4, 0.1), V(0, 6.6, 0.22), rgb(150, 166, 178), M.Glass },
				}, SUD },
				{ V(-9, 0, 11.8), { -- toilettes
					{ V(1.4, 1.5, 1.5), V(0, 0.7, 0.2), COULEURS.blanc, nil, Cy, DEBOUT },
					{ V(0.6, 2.2, 2.2), V(0, 1.6, 0.4), COULEURS.blanc, nil, Cy, DEBOUT },
					{ V(0.2, 2.3, 2.3), V(0, 2, 0.4), CHENE, M.Wood, Cy, DEBOUT },
					{ V(2.4, 2, 0.9), V(0, 2.8, -1), COULEURS.blanc },
					{ V(0.5, 0.15, 0.2), V(0.7, 3.4, -0.5), LAITON, M.Metal },
				}, SUD },
				{ "N", 10.8, "Plante" },
				{ "E", -8, "Chevet" },
				{ "O", 6.8, "ChauffeEau" },
				{ "O", -9, "EtagereBain", 5.2 },
				{ "E", 8.6, "PanierLinge" },
				{ "S", 5.6, "Barometre", 5 },
				{ "S", -9, "Pharmacie", 5.4 },
				{ "E", 9, "EtagereBain", 5 },
			}
		end,
	},
	Buanderie = {
		rideau = rgb(120, 112, 100),
		sol = rgb(150, 150, 156),
		carreaux = rgb(164, 156, 142), -- carrelage au sol et sur le bas des murs
		papier = rgb(132, 122, 112),
		meubles = function()
			local linge = { { V(9, 0.12, 0.12), V(0, 7.6, 0), COULEURS.blanc, nil, Cy } }
			for k, c in { rgb(230, 226, 214), rgb(120, 56, 54), rgb(76, 96, 120), rgb(170, 146, 90) } do
				table.insert(linge, { V(1.6, 2.2 + k % 2, 0.12), V((k - 2.5) * 2.1, 6.4 - k % 2 * 0.5, 0), c, M.Fabric })
			end
			return {
				{ "N", -11.6, "MachineLaver" },
				{ "N", -8.2, "MachineLaver" },
				{ "N", -4.9, "MachineLaver" },
				{ V(8.4, 0, 11), linge },
				{ V(-10.6, 0, 11.6), cartons(), 180 },
				{ "N", 10, "PlanTravail" },
				{ "O", 7, "ChauffeEau" },
				{ "O", -7.4, "EtagereLessive", 5 },
				{ "N", -8.2, "EtagereLessive", 5.8 },
				{ "E", -7.6, "BaquetLinge" },
				{ "E", 6.8, "BalaiSeau" },
				{ V(-5.4, 0, 7.4), "TableRepasser", 24 },
				{ "S", -6.4, "PanierLinge" },
			}
		end,
	},
}

local surArmoire -- défini plus bas (gameplay)

local function armoire(maison, m)
	local dossier = maison.dossier
	local pos = m + V(11.7, 4.7, -7.4) -- à côté de la porte est, jamais devant
	local corps = creerPart({
		Name = "Armoire",
		Size = V(3, 8.6, 4.5),
		Position = pos,
		Color = NOYER,
		Material = M.Wood,
		CanCollide = false, -- le joueur caché est à l'intérieur
	}, dossier)
	bloc(dossier, V(3.5, 0.6, 5.1), pos + V(0, 4.5, 0), NOYER, M.Wood)
	bloc(dossier, V(3.8, 0.3, 5.5), pos + V(0, 4.9, 0), rgb(122, 78, 52), M.Wood) -- corniche
	texturer(corps, Enum.NormalId.Front, "planches", rgb(150, 100, 72), 5)
	texturer(corps, Enum.NormalId.Back, "planches", rgb(150, 100, 72), 5)
	bloc(dossier, V(3.3, 0.6, 4.9), pos - V(0, 4.3, 0), NOYER, M.Wood)
	-- Portes, panneaux et poignées sur la face qui regarde le milieu de la pièce (-X).
	for _, c in { -1, 1 } do
		bloc(dossier, V(0.15, 7.8, 2), pos + V(-1.55, 0, c * 1.08), rgb(122, 78, 52), M.Wood)
		bloc(dossier, V(0.12, 4, 1.4), pos + V(-1.66, 1.4, c * 1.08), rgb(150, 100, 66), M.Wood)
		bloc(dossier, V(0.12, 2, 1.4), pos + V(-1.66, -2.4, c * 1.08), rgb(150, 100, 66), M.Wood)
		bloc(dossier, V(0.3, 0.9, 0.2), pos + V(-1.75, -0.8, c * 0.28), LAITON, M.Metal)
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Armoire"
	prompt.ActionText = "Ouvrir"
	prompt.HoldDuration = 0.4
	prompt.MaxActivationDistance = 7
	prompt.RequiresLineOfSight = false
	prompt.Parent = corps
	brancher(prompt, function(joueur)
		surArmoire(joueur, corps)
	end)
	table.insert(maison.armoires, corps)
end

-- Cachette de coin : un paravent derrière lequel on se recroqueville. `s` = { -1 ou 1, -1 ou 1 } : quel coin de la pièce.
local function recoin(maison, coin, s)
	local dossier = maison.dossier
	local base = CFrame.lookAlong(coin + V(0, 3.2, 0), V(-s[1], 0, -s[2]).Unit)
	local corps = creerPart({ Name = "Armoire", Size = V(2.4, 5, 2.4), CFrame = base, Transparency = 1, CanCollide = false, CastShadow = false }, dossier)
	corps:SetAttribute("Sortie", base.LookVector)
	for k = -1, 1 do
		local cf = base * CFrame.new(k * 2.3, 0.2, -2.1) * CFrame.Angles(0, math.rad(k == 0 and 14 or -14), 0)
		for _, d in { { V(2.3, 6.6, 0.14), V(0, 0, 0), rgb(134, 108, 92), M.Fabric }, { V(0.2, 7, 0.3), V(-1.15, 0, 0), NOYER, M.Wood }, { V(0.2, 7, 0.3), V(1.15, 0, 0), NOYER, M.Wood }, { V(2.3, 0.3, 0.3), V(0, 3.4, 0), NOYER, M.Wood }, { V(2.3, 0.3, 0.3), V(0, -3, 0), NOYER, M.Wood }, { V(1.2, 0.12, 0.2), V(0, 0.6, 0), rgb(196, 150, 90), M.Wood } } do
			local p = bloc(dossier, d[1], Vector3.zero, d[3], d[4], "Paravent")
			p.CFrame, p.CanCollide = cf * CFrame.new(d[2]), false
		end
	end
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText = "Paravent", "Se cacher / fouiller"
	prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.4, 6.5, false
	prompt.Parent = corps
	brancher(prompt, function(joueur)
		surArmoire(joueur, corps)
	end)
	table.insert(maison.armoires, corps)
end

-- Trou de raton au pied d'un mur : une galerie mène à un autre trou, ailleurs dans la maison. Le chasseur est trop gros.
local surTrou -- défini plus bas (gameplay)
local function trouRaton(maison, base, normale)
	local cf = CFrame.lookAlong(base + normale * 0.74, normale)
	local centreTrou
	for k, d in { { 1.5, rgb(150, 112, 78), M.WoodPlanks }, { 1.2, rgb(8, 7, 10), M.SmoothPlastic } } do -- le bord rongé, puis le noir
		local ep = 0.24 + k * 0.1
		centreTrou = bloc(maison.dossier, V(d[1] * 2, 1.7, ep), Vector3.zero, d[2], d[3], "Trou")
		local arc = bloc(maison.dossier, V(ep, d[1] * 2, d[1] * 2), Vector3.zero, d[2], d[3], "Trou", Cy)
		centreTrou.CFrame, arc.CFrame = cf * CFrame.new(0, 0.85, 0), cf * CFrame.new(0, 1.7, 0) * PROFOND
		centreTrou.CanCollide, arc.CanCollide = false, false
	end
	centreTrou.Name = "TrouRaton"
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText = "Trou dans le mur", "Se faufiler"
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 6, false
	prompt.Parent = centreTrou
	brancher(prompt, function(joueur)
		surTrou(joueur, centreTrou)
	end)
	return centreTrou
end

local BARDAGE, BOISERIE = rgb(62, 104, 118), rgb(240, 228, 202) -- manoir bleu pétrole, boiseries crème
local VITRE, VOLET = rgb(232, 184, 104), rgb(38, 60, 74)

local MODELES = game:GetService("ServerStorage"):WaitForChild("Modeles", 10) or Instance.new("Folder")
local FOUILLABLES = { Commode = "Commode", Chevet = "Petit tiroir", Bureau = "Bureau", PlanTravail = "Placard", CoffreFort = "Coffre-fort" }
local DEHORS = require(script.Parent:WaitForChild("Hub")) -- décor : hub, façade, annexes
-- Loin de la carte (la fête de fin est 300 studs plus bas), ou de retour au hall : le sol n'est peut-être pas encore arrivé chez lui (StreamingEnabled), et il tombait dans le vide jusqu'à en mourir.
-- On le tient donc en l'air, on demande à Roblox d'envoyer l'endroit, et on ne le lâche (`libre`) qu'ensuite.
function DEHORS.deposer(joueur, cf, libre)
	local h = racine(joueur)
	if not h then
		return
	end
	h.Anchored = true
	h.AssemblyLinearVelocity = Vector3.zero
	teleporter(joueur, cf)
	camera(joueur, false)
	local jeton = os.clock()
	joueur:SetAttribute("Depose", jeton)
	task.spawn(function()
		pcall(function()
			joueur:RequestStreamAroundAsync(cf.Position, 3)
		end)
		if libre and h.Parent and joueur:GetAttribute("Depose") == jeton then
			h.Anchored = false
		end
	end)
end
DEHORS.meubles(rgb, MODELES)
-- Jardin arrière : deux portes de derrière, un balcon (escalier d'un côté, échelle de l'autre), une cabane où se cacher.
-- C'est une boucle : on peut toujours repartir par un autre chemin que celui d'où vient le propriétaire.
local BALCON = 14.2 -- dessus du plancher du balcon (et, à deux dixièmes près, de l'étage)
local CAVE = -11 -- dessus du sol de la cave
local function jardinArriere(maison, mx, mz)
	local dossier = maison.dossier
	local fond = mz + 27
	local boisGris, boisSombre = rgb(112, 98, 92), rgb(84, 62, 50)
	local function b(taille, position, couleur, materiau, nom, forme)
		return bloc(dossier, taille, position, couleur, materiau, nom or "Jardin", forme)
	end
	local function invisible(taille, cf)
		local p = b(taille, cf.Position, boisGris, nil, "Barriere")
		p.CFrame, p.Transparency, p.CastShadow = cf, 1, false
		return p
	end

	-- Palissade de planches inégales, doublée de murs invisibles : on ne sort que par la porte d'entrée.
	local function palissade(depart, arrivee)
		local dir = arrivee - depart
		local n = math.floor(dir.Magnitude / 4)
		for k = 1, n do
			local h = 8.5 + math.sin(k * 7.3) * 0.7
			b(dir.X ~= 0 and V(3.8, h, 0.4) or V(0.4, h, 3.8), depart + dir * ((k - 0.5) / n) + V(0, h / 2, 0), boisGris:Lerp(boisSombre, k % 3 * 0.3), M.WoodPlanks, "Palissade")
		end
		invisible(V(math.max(math.abs(dir.X), 1), 50, math.max(math.abs(dir.Z), 1)), CFrame.new(depart + dir / 2 + V(0, 25, 0)))
	end
	local bord = mx + 22 -- le jardin passe aussi devant la serre et le garage
	palissade(V(-bord, 0, -mz + 1), V(-bord, 0, -fond - 28))
	palissade(V(bord, 0, -mz + 1), V(bord, 0, -fond - 28))
	palissade(V(-bord, 0, -fond - 28), V(-13, 0, -fond - 28)) -- entre les deux : la route du convoi, que seuls les véhicules prennent
	palissade(V(13, 0, -fond - 28), V(bord, 0, -fond - 28))
	invisible(V(26, 50, 1), CFrame.new(0, 25, -fond - 28))
	palissade(V(-bord, 0, -fond), V(bord, 0, -fond)) -- fermée d'un bout à l'autre
	for _, x in { -T, T } do
		b(V(P + 2, 0.5, 2.4), V(x, 0.25, -mz - 2.4), rgb(120, 114, 116), M.Slate, "Marche")
	end

	-- Balcon sur poteaux, rambarde ouverte côté escalier (ouest) et côté échelle (est).
	local bx, z1, z2 = 14, -mz - 1.2, -mz - 11.2
	b(V(bx * 2, 0.6, z1 - z2), V(0, BALCON - 0.3, (z1 + z2) / 2), rgb(136, 100, 74), M.WoodPlanks, "Balcon")
	for _, x in { -bx + 0.5, -5.5, 5.5, bx - 0.5 } do -- rien au milieu : la trappe de la cave y débouche
		b(V(0.9, BALCON - 0.6, 0.9), V(x, (BALCON - 0.6) / 2, z2 + 0.5), BOISERIE, M.Wood, "Poteau")
	end
	local function rambarde(depart, arrivee)
		local dir = arrivee - depart
		local leLongDeX = dir.X ~= 0
		b(leLongDeX and V(dir.Magnitude, 0.35, 0.4) or V(0.4, 0.35, dir.Magnitude), depart + dir / 2 + V(0, 3.2, 0), BOISERIE, M.Wood, "Rambarde")
		for k = 0, math.floor(dir.Magnitude / 2) do
			b(V(0.3, 3.1, 0.3), depart + dir.Unit * k * 2 + V(0, 1.55, 0), BOISERIE, M.Wood, "Barreau").CanCollide = false
		end
		invisible(leLongDeX and V(dir.Magnitude, 3.2, 0.4) or V(0.4, 3.2, dir.Magnitude), CFrame.new(depart + dir / 2 + V(0, 1.6, 0)))
	end
	rambarde(V(-bx, BALCON, z2 + 0.3), V(bx, BALCON, z2 + 0.3))
	rambarde(V(-bx + 0.2, BALCON, z1), V(-bx + 0.2, BALCON, z2 + 5.4))
	rambarde(V(bx - 0.2, BALCON, z1), V(bx - 0.2, BALCON, -mz - 4))
	rambarde(V(bx - 0.2, BALCON, -mz - 8), V(bx - 0.2, BALCON, z2))

	-- Escalier : les marches se voient, une rampe invisible porte les pieds (la caméra ne saute pas à chaque marche).
	local marches, longueur, ez = 16, 17.6, z2 + 2.6
	for k = 1, marches do
		b(V(1.35, 0.35, 5), V(-bx - longueur + (k - 0.5) * longueur / marches, k * BALCON / marches - 0.18, ez), rgb(136, 100, 74), M.WoodPlanks, "MarcheEscalier").CanCollide = false
	end
	local pente, hypo = math.atan2(BALCON, longueur), math.sqrt(BALCON ^ 2 + longueur ^ 2)
	local milieu = CFrame.new(-bx - longueur / 2, BALCON / 2, ez) * CFrame.Angles(0, 0, pente)
	invisible(V(hypo + 0.6, 0.4, 5), milieu * CFrame.new(0, -0.2, 0))
	for _, c in { -1, 1 } do
		local limon = b(V(hypo, 0.9, 0.35), Vector3.zero, boisSombre, M.Wood, "Limon")
		limon.CFrame, limon.CanCollide = milieu * CFrame.new(0, -0.5, c * 2.5), false
		local main = b(V(hypo, 0.35, 0.35), Vector3.zero, BOISERIE, M.Wood, "Rambarde")
		main.CFrame = milieu * CFrame.new(0, 3, c * 2.4) + V(0, 0.4, 0)
		for k = 1, marches, 3 do
			b(V(0.3, 3.4, 0.3), V(-bx - longueur + (k - 0.5) * longueur / marches, k * BALCON / marches + 1.7, ez + c * 2.4), BOISERIE, M.Wood, "Barreau").CanCollide = false
		end
	end
	-- Échelle de l'autre côté : plus rapide à redescendre, mais on y est sans défense.
	local echelle = Instance.new("TrussPart")
	echelle.Anchored = true
	echelle.Size = V(2, 16, 2)
	echelle.Position = V(bx + 1, 8, -mz - 6)
	echelle.Color, echelle.Material = boisSombre, M.Wood
	echelle.Parent = dossier

	-- Trappe de cave : battants rabattus, un escalier de pierre descend dans le tunnel, et quelque chose luit au fond.
	for _, c in { -1, 1 } do
		b(V(3.1, 0.4, 11), V(c * 5, 0.75, -mz - 9), boisSombre, M.WoodPlanks, "TrappeCave").Orientation = V(0, 0, c * 12)
		b(V(0.5, 0.7, 12.6), V(c * 3.3, 0.35, -mz - 8.3), boisSombre, M.Wood, "TrappeCave")
	end
	b(V(6.6, 0.7, 0.5), V(0, 0.35, -mz - 1.8), boisSombre, M.Wood, "TrappeCave")

	-- Toilettes du jardin : une cachette, avec son toit de travers et sa lune sur la porte.
	armoire(maison, V(mx - 14.4, -0.4, -fond + 12))
	local cabane = maison.armoires[#maison.armoires]
	cabane.ProximityPrompt.ObjectText = "Toilettes du jardin"
	b(V(5.4, 0.5, 6.6), cabane.Position + V(-0.4, 5.6, 0), COULEURS.toit, M.RoofShingles, "ToitCabane").Orientation = V(0, 0, 9)
	b(V(0.1, 1, 1), cabane.Position + V(-1.76, 2.4, 1.08), COULEURS.lampe, M.Neon, "Lune", Cy)

	-- Puits de pierre.
	local puits = V(17, 0, -fond + 7)
	b(V(3, 6, 6), puits + V(0, 1.5, 0), rgb(104, 98, 106), M.Cobblestone, "Puits", Cy).CFrame = CFrame.new(puits + V(0, 1.5, 0)) * DEBOUT
	b(V(0.1, 4.6, 4.6), puits, COULEURS.noir, nil, "Eau", Cy).CFrame = CFrame.new(puits + V(0, 3.02, 0)) * DEBOUT
	for _, c in { -1, 1 } do
		b(V(0.5, 7, 0.5), puits + V(c * 2.7, 3.5, 0), boisSombre, M.Wood, "Puits")
		b(V(4.2, 0.4, 5.4), puits + V(c * 1.7, 7.7, 0), COULEURS.toit, M.RoofShingles, "Puits").Orientation = V(0, 0, -c * 32)
	end
	b(V(5.4, 0.5, 0.5), puits + V(0, 6, 0), boisGris, M.Wood, "Puits", Cy)
	b(V(0.12, 2.4, 0.12), puits + V(0, 4.8, 0), rgb(190, 170, 130), M.Fabric, "Corde")

	-- Arbre mort et son pneu.
	local arbreMort = V(-31, 0, -fond + 5)
	local function branche(l, e, cf)
		b(V(l, e, e), Vector3.zero, rgb(70, 58, 58), M.Wood, "ArbreMort", Cy).CFrame = CFrame.new(arbreMort) * cf * CFrame.new(l / 2, 0, 0)
	end
	branche(13, 2, CFrame.Angles(0, 0, math.rad(86)))
	for _, d in { { 8, 5, 28 }, { 9, 170, 34 }, { 10, 250, 50 }, { 11, 60, 58 }, { 12, 200, 66 } } do
		branche(8 - (d[1] - 8) * 0.8, 0.8, CFrame.new(0.6, d[1], 0) * CFrame.Angles(0, math.rad(d[2]), 0) * CFrame.Angles(0, 0, math.rad(d[3])))
	end
	b(V(0.15, 7, 0.15), arbreMort + V(6, 7, -0.5), rgb(190, 170, 130), M.Fabric, "Corde").CanCollide = false
	b(V(0.9, 3, 3), arbreMort + V(6, 2.4, -0.5), COULEURS.noir, nil, "Pneu", Cy).CanCollide = false
	b(V(1, 1.5, 1.5), arbreMort + V(6, 2.4, -0.5), rgb(70, 66, 74), nil, "Pneu", Cy).CanCollide = false

	-- Fil à linge : les draps cachent la vue.
	for _, x in { 23, 37 } do
		b(V(0.5, 7.4, 0.5), V(x, 3.7, -mz - 12), boisSombre, M.Wood, "FilALinge")
	end
	b(V(14, 0.1, 0.1), V(30, 7, -mz - 12), COULEURS.blanc, nil, "FilALinge").CanCollide = false
	for k, c in { rgb(214, 208, 196), rgb(150, 70, 66), rgb(196, 196, 206) } do
		b(V(3.6, 5, 0.12), V(20.6 + k * 4.6, 4.4, -mz - 12), c, M.Fabric, "Drap").CanCollide = false
	end

	-- Caisses à fouiller.
	for _, pos in { V(-11, BALCON + 1.2, z1 - 1.8), V(-mx + 3, 1.2, -mz - 5) } do
		local caisse = b(V(2.6, 2.4, 2.6), pos, rgb(150, 112, 76), M.WoodPlanks, "Caisse")
		b(V(2.8, 0.3, 2.8), pos + V(0, 1.2, 0), boisSombre, M.Wood, "Caisse")
		table.insert(maison.tiroirs, { boite = caisse, nom = "Caisse" })
	end

	-- Lanternes sur pied, coupées avec le courant. Portée courte : leur lumière ne traverse pas les murs.
	for _, d in { { V(-20, 0, -fond + 8), 17 }, { V(13, 0, -fond + 9), 16 }, { V(31, 0, -fond + 8), 16 }, { V(4, BALCON, z1 - 1.4), 12 } } do
		local pos = d[1]
		b(V(0.4, 7, 0.4), pos + V(0, 3.5, 0), COULEURS.noir, M.Metal, "Lanterne")
		b(V(1.5, 0.3, 1.5), pos + V(0, 8, 0), COULEURS.noir, M.Metal, "Lanterne")
		local verre = b(V(0.9, 1.1, 0.9), pos + V(0, 7.4, 0), COULEURS.lampe, M.Neon, "Lanterne")
		verre.CastShadow = false
		table.insert(maison.lampes, { part = verre, lumiere = lumiere(verre, d[2], 1.5, COULEURS.lampe) })
	end

	-- Où un objet du dehors peut apparaître.
	maison.dehors = { V(9, BALCON + 1, z2 + 4), V(24, 1, -fond + 5), V(-37, 1, -fond + 9) }
end

-- Grande dalle (x1..x2, z1..z2) percée d'un trou { x1, x2, z1, z2 }.
local function dalleTrouee(dossier, x1, x2, z1, z2, y, ep, couleur, materiau, nom, trou)
	local liste = {}
	for _, d in { { x1, x2, z1, trou[3] }, { x1, x2, trou[4], z2 }, { x1, trou[1], trou[3], trou[4] }, { trou[2], x2, trou[3], trou[4] } } do
		if d[2] > d[1] and d[4] > d[3] then
			table.insert(liste, bloc(dossier, V(d[2] - d[1], ep, d[4] - d[3]), V((d[1] + d[2]) / 2, y, (d[3] + d[4]) / 2), couleur, materiau, nom))
		end
	end
	return liste
end

-- Cloison droite de (x1, z1) à (x2, z2). portes = { { position le long du mur, battant ? } }.
local function cloison(dossier, rng, x1, z1, x2, z2, bas, ht, portes, couleur, texture, materiau)
	local enX = z1 == z2
	local u, fin = enX and x1 or z1, enX and x2 or z2
	local function segment(a, b, y1, y2)
		if b - a < 0.05 then
			return
		end
		local p = bloc(dossier, enX and V(b - a, y2 - y1, 1) or V(1, y2 - y1, b - a), enX and V((a + b) / 2, (y1 + y2) / 2, z1) or V(x1, (y1 + y2) / 2, (a + b) / 2), couleur, materiau or M.SmoothPlastic, "Mur")
		if texture then
			for _, face in enX and { Enum.NormalId.Front, Enum.NormalId.Back } or { Enum.NormalId.Left, Enum.NormalId.Right } do
				texturer(p, face, texture, couleur, 10)
			end
			if y1 == bas then
				bloc(dossier, enX and V(b - a, 1.2, 1.3) or V(1.3, 1.2, b - a), V(p.Position.X, bas + 0.6, p.Position.Z), rgb(74, 53, 40), M.Wood, "Plinthe")
				for _, l in { { 2.4, 1.16, 2.4, rgb(104, 76, 55), M.WoodPlanks }, { 0.26, 1.34, 3.7, rgb(74, 53, 40), M.Wood } } do -- soubassement, cimaise
					local q = bloc(dossier, enX and V(b - a, l[1], l[2]) or V(l[2], l[1], b - a), V(p.Position.X, bas + l[3], p.Position.Z), l[4], l[5], "Lambris")
					q.CanCollide, q.CastShadow = false, false
				end
			end
		end
	end
	for _, porte in portes do
		segment(u, porte[1] - P / 2 - 0.15, bas, bas + ht)
		segment(porte[1] - P / 2 - 0.15, porte[1] + P / 2 + 0.15, bas + HP + 0.15, bas + ht)
		local base = enX and V(porte[1], bas, z1) or V(x1, bas, porte[1])
		cadre(dossier, base, enX)
		if porte[2] then
			porteBattante(dossier, base, enX, rng, porte[2])
		end
		u = porte[1] + P / 2 + 0.15
	end
	segment(u, fin, bas, bas + ht)
end

-- Volée droite le long de Z : des marches qu'on voit, une rampe invisible qui porte les pieds.
local function volee(dossier, x1, x2, zBas, zHaut, yBas, yHaut, n, couleur, materiau)
	local cx, dz, dy = (x1 + x2) / 2, (zHaut - zBas) / n, (yHaut - yBas) / n
	for k = 1, n do
		bloc(dossier, V(x2 - x1, 0.35, math.abs(dz) + 0.25), V(cx, yBas + k * dy - 0.18, zBas + (k - 0.5) * dz), couleur, materiau, "Marche").CanCollide = false
		bloc(dossier, V(x2 - x1, dy, 0.15), V(cx, yBas + (k - 0.5) * dy, zBas + (k - 1) * dz), couleur:Lerp(rgb(0, 0, 0), 0.35), materiau, "Marche").CanCollide = false
	end
	local bas, haut = V(cx, yBas, zBas), V(cx, yHaut, zHaut)
	local rampe = bloc(dossier, V(x2 - x1, 0.4, (haut - bas).Magnitude + 0.5), Vector3.zero, couleur, nil, "Rampe")
	rampe.CFrame = CFrame.lookAt((bas + haut) / 2, haut) * CFrame.new(0, -0.2, 0)
	rampe.Transparency, rampe.CastShadow = 1, false
end

-- Une seule ampoule nue au bout de son fil : un halo blanc au centre, les coins et le plafond restent noirs.
local function ampoule(maison, fil, portee, force, lustre)
	local dossier, boule = maison.dossier, nil
	if lustre then
		local l = MODELES[lustre == true and "Lustre" or lustre]:Clone()
		l:PivotTo(CFrame.new(fil) * CFrame.Angles(0, math.rad(20), 0))
		l.Parent, boule = dossier, l.Ampoule
	else
		bloc(dossier, V(0.12, 2.2, 0.12), fil - V(0, 1.1, 0), COULEURS.noir, nil, "Fil")
		bloc(dossier, V(0.5, 0.45, 0.45), fil - V(0, 2.3, 0), COULEURS.noir, M.Metal, "Douille", Cy).Orientation = V(0, 0, 90)
		bloc(dossier, V(0.3, 2.3, 2.3), fil - V(0, 2.35, 0), rgb(56, 66, 60), M.Metal, "Douille", Cy).Orientation = V(0, 0, 90) -- abat-jour de tôle émaillée
		boule = bloc(dossier, V(0.9, 0.9, 0.9), fil - V(0, 2.8, 0), COULEURS.lampe, M.Neon, "Lampe", Bo)
		boule.CastShadow = false
	end
	local l = lumiere(boule, portee or 24, force or 1.3, COULEURS.lampe)
	l:AddTag("Ombre") -- le script client allume les ombres des plus proches
	table.insert(maison.lampes, { part = boule, lumiere = l })
	return boule
end
-- Lampe de mur. La lumière n'est allumée que si `portee` est donnée ; sinon l'abat-jour luit seulement.
local function applique(maison, base, normale, portee)
	local a = MODELES.Applique:Clone()
	a:PivotTo(CFrame.lookAlong(base + normale * 0.62, -normale))
	a.Parent = maison.dossier
	if portee then
		table.insert(maison.lampes, { part = a.Ampoule, lumiere = lumiere(a.Ampoule, portee, 0.8, COULEURS.lampe) })
	end
end

-- Ce qui traîne sur les meubles : sans collision, posé sur le dessus de chaque modèle (+Z : l'avant).
-- { taille, position, couleur, matériau, forme, rotation }, hauteurs mesurées depuis le dessus du meuble.
local poserModele
do
	local CREME, CUIVRE, VERRE = rgb(214, 202, 176), rgb(162, 96, 60), rgb(92, 120, 104)
	local function bougie(x, z, h)
		return { V(0.2, 0.8, 0.8), V(x, 0.1, z), LAITON, M.Metal, Cy, DEBOUT }, { V(h, 0.3, 0.3), V(x, 0.2 + h / 2, z), CREME, M.Plaster, Cy, DEBOUT }, { V(0.14, 0.3, 0.14), V(x, 0.36 + h, z), rgb(255, 176, 84), M.Neon }
	end
	local function livres(x, z)
		return { V(1.1, 0.24, 0.8), V(x, 0.12, z), rgb(110, 44, 40), M.Leather }, { V(1, 0.22, 0.76), V(x, 0.35, z), rgb(52, 74, 62), M.Leather, B, CFrame.Angles(0, 0.3, 0) }, { V(0.92, 0.2, 0.7), V(x, 0.56, z), rgb(150, 116, 62), M.Leather, B, CFrame.Angles(0, -0.2, 0) }
	end
	local function lampe(x, z) -- pied tourné, abat-jour qui éclaire vraiment
		return { V(0.2, 0.8, 0.8), V(x, 0.1, z), LAITON, M.Metal, Cy, DEBOUT }, { V(0.9, 0.36, 0.36), V(x, 0.6, z), rgb(116, 70, 46), M.Wood, Cy, DEBOUT }, { V(1.3, 1, 1.3), V(x, 1.5, z), rgb(255, 206, 128), M.Neon, B, nil, true }, { V(1.5, 0.14, 1.5), V(x, 1, z), CREME, M.Fabric }
	end
	local function liste(...) -- met bout à bout des bougies, des piles et des pièces seules
		return { ... }
	end
	local function plus(t, ...)
		for _, x in { ... } do
			table.insert(t, x)
		end
		return t
	end
	local couverts = liste({ V(6.6, 0.06, 1.3), V(0, 0.03, 0), rgb(112, 40, 42), M.Fabric })
	for _, x in { -2, 2 } do
		for _, z in { -1.5, 1.5 } do
			plus(couverts, { V(0.1, 1.2, 1.2), V(x, 0.05, z), CREME, M.Marble, Cy, DEBOUT }, { V(0.12, 0.7, 0.7), V(x, 0.08, z), rgb(186, 172, 146), M.Marble, Cy, DEBOUT }, { V(0.7, 0.36, 0.36), V(x + 0.95, 0.35, z * 0.75), VERRE, M.Glass, Cy, DEBOUT })
		end
	end
	plus(couverts, bougie(-0.5, 0, 1.1))
	plus(couverts, bougie(0.5, 0, 0.7))
	local etagere = liste({ V(6.2, 0.25, 1.2), V(0, 3, -1), NOYER, M.Wood }, { V(1.8, 0.16, 1.2), V(-1.6, 0.08, 0.5), CHENE, M.Wood }, { V(1.1, 0.6, 0.6), V(-1.7, 0.42, 0.5), rgb(178, 122, 66), M.Plaster, Cy }, { V(1.3, 1, 1), V(1.9, 0.65, 0.2), CUIVRE, M.Metal, Cy, DEBOUT })
	for k = 0, 4 do
		plus(etagere, { V(0.9, 0.66, 0.66), V(-2.4 + k * 1.1, 3.58, -1), k % 2 == 0 and VERRE or CREME, k % 2 == 0 and M.Glass or M.Plaster, Cy, DEBOUT })
		if k < 4 then
			plus(etagere, { V(0.12, 0.7, 0.12), V(-1.9 + k * 1.2, 2.6, -0.6), COULEURS.noir, M.Metal }, { V(0.24, 0.8 + k * 0.1, 0.8 + k * 0.1), V(-1.9 + k * 1.2, 2, -0.6), k % 2 == 0 and CUIVRE or rgb(70, 70, 72), M.Metal, Cy, PROFOND })
		end
	end
	local GARNITURES = {
		Commode = plus(plus(liste({ V(2.7, 0.05, 1.3), V(0, 0.03, 0), CREME, M.Fabric }, { V(0.9, 1.2, 0.12), V(0.85, 0.62, -0.4), LAITON, M.Metal, B, CFrame.Angles(-0.2, -0.2, 0) }, { V(0.7, 1, 0.06), V(0.85, 0.63, -0.32), rgb(58, 48, 42), M.SmoothPlastic, B, CFrame.Angles(-0.2, -0.2, 0) }), livres(0.1, 0.4)), lampe(-1, -0.1)),
		Chevet = liste(lampe(0, -0.1)),
		Table = couverts,
		Bureau = plus(plus(liste({ V(3, 0.05, 1.7), V(0, 0.03, 0.3), rgb(48, 70, 56), M.Leather }, { V(1, 0.04, 1.3), V(-0.3, 0.07, 0.3), CREME, M.SmoothPlastic, B, CFrame.Angles(0, 0.15, 0) }, { V(1, 0.04, 1.3), V(0.5, 0.09, 0.4), CREME, M.SmoothPlastic, B, CFrame.Angles(0, -0.3, 0) }, { V(0.5, 0.4, 0.4), V(1.5, 0.25, -0.4), COULEURS.noir, M.Glass, Cy, DEBOUT }, { V(0.16, 0.9, 0.9), V(-2.3, 0.08, -0.4), LAITON, M.Metal, Cy, DEBOUT }, { V(0.16, 1.4, 0.16), V(-2.3, 0.8, -0.4), LAITON, M.Metal }, { V(1.8, 0.7, 0.7), V(-2.3, 1.6, -0.3), rgb(40, 92, 66), M.Glass, Cy }), livres(2.4, -0.3)), bougie(2.6, 0.8, 0.5)),
		PlanTravail = etagere,
		Cuisiniere = liste({ V(3.4, 0.9, 2.4), V(0, 3.2, -0.3), CUIVRE, M.Metal }, { V(3.7, 0.25, 2.7), V(0, 2.7, -0.3), rgb(74, 53, 40), M.Wood }, { V(1.4, 4, 1.2), V(0, 5.6, -0.8), CUIVRE, M.Metal }), -- la hotte
		MachineLaver = liste({ V(1.1, 0.9, 0.7), V(-0.7, 0.45, 0), rgb(150, 72, 58), M.Cardboard }, { V(1.2, 0.3, 1), V(0.7, 0.15, 0.1), CREME, M.Fabric }, { V(1.1, 0.3, 0.9), V(0.7, 0.45, 0.1), rgb(96, 116, 128), M.Fabric }),
		Bibliotheque = plus(liste({ V(2, 1, 1.3), V(-1.4, 0.5, 0), rgb(134, 104, 70), M.Cardboard }), livres(1.4, 0)),
		Frigo = liste({ V(1.6, 1.5, 0.8), V(-0.9, 0.75, 0.3), rgb(178, 132, 62), M.Cardboard }, { V(1.4, 1, 1), V(1, 0.7, 0), CUIVRE, M.Metal, Cy, DEBOUT }),
		Baignoire = liste({ V(5, 0.14, 0.14), V(0, 2, -1.9), LAITON, M.Metal }, { V(1.8, 2, 0.22), V(-1.1, 1.1, -1.85), CREME, M.Fabric }, { V(1.4, 1.6, 0.22), V(1.2, 1.3, -1.85), rgb(142, 78, 72), M.Fabric }),
	}
	-- Des sons qu'on entend dans la pièce et qui aident à savoir où l'on est, sans voir : { son, volume, distance }.
	local VOIX = { Horloge = { 2111554497, 0.5, 34 }, Frigo = { 171186876, 0.25, 26 }, Cheminee = { 435195821, 0.5, 34 }, GrandeCheminee = { 435195821, 0.6, 44 } }
	-- Se glisser sous un lit ou dans la baignoire. Le corps disparaît, mais deux yeux brillent dans le noir : au cerf de bien regarder.
	-- { nom, place des yeux, où passe le corps par rapport à l'invite }
	local CACHETTES = { Lit = { "Sous le lit", V(0, 0.75, 4.2), V(0, -3.6, -1) }, Baignoire = { "Baignoire", V(-1.5, 2.95, 1.2), V(0, -0.6, 0) } }
	local function cachette(maison, repere, d)
		local z = d[2].Z
		local corps = creerPart({ Name = "Armoire", Size = V(2.4, 3, 2.4), CFrame = repere * CFrame.new(0, 3.2, z - 0.6) * CFrame.Angles(0, math.pi, 0), Transparency = 1, CanCollide = false, CastShadow = false }, maison.dossier)
		corps:SetAttribute("Sortie", corps.CFrame.LookVector)
		corps:SetAttribute("Dedans", d[3])
		for _, x in { -0.32, 0.32 } do
			local oeil = bloc(maison.dossier, V(0.26, 0.26, 0.1), Vector3.zero, rgb(255, 214, 90), M.Neon, "Yeux")
			oeil.CFrame, oeil.Transparency, oeil.CanCollide, oeil.CanQuery, oeil.CastShadow = repere * CFrame.new(d[2] + V(x, 0, 0)), 1, false, false, false
			oeil.Parent = corps
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = d[1], "Se cacher / fouiller"
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.4, 6.5, false
		prompt.Parent = corps
		brancher(prompt, function(joueur)
			surArmoire(joueur, corps)
		end)
		table.insert(maison.armoires, corps)
	end
	function poserModele(maison, modele, repere)
		local dessus = modele:GetExtentsSize().Y
		for _, d in GARNITURES[modele.Name] or {} do
			local p = bloc(maison.dossier, d[1], Vector3.zero, d[3], d[4], "Garniture", d[5])
			p.CFrame = repere * CFrame.new(d[2] + V(0, dessus, 0)) * (d[6] or CFrame.identity)
			p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
			if d[7] then
				table.insert(maison.lampes, { part = p, lumiere = lumiere(p, 13, 0.9, COULEURS.lampe) })
			end
		end
		-- Le meuble lui-même, avec une boîte invisible pour les collisions : bien moins coûteuse que la forme exacte.
		local copie = modele:Clone()
		local t = modele:GetExtentsSize()
		copie:PivotTo(repere)
		copie.Parent = maison.dossier
		for _, p in copie:GetChildren() do
			if p.Name == "Ampoule" then -- petite portée et sans ombre : bien moins cher, et rien ne traverse le mur
				table.insert(maison.lampes, { part = p, lumiere = lumiere(p, 12, 0.9, COULEURS.lampe) })
			elseif p.Name == "Braise" then
				lumiere(p, 13, 1, rgb(255, 140, 60))
			elseif p.Name == "Feu" then
				lumiere(p, modele.Name == "GrandeCheminee" and 26 or 16, 1.6, rgb(255, 140, 60))
				local feu = Instance.new("Fire")
				feu.Size, feu.Heat, feu.Parent = 3, 5, p
			end
		end
		local voix = VOIX[modele.Name]
		if voix then
			local s = Instance.new("Sound")
			s.SoundId, s.Volume, s.Looped, s.RollOffMinDistance, s.RollOffMaxDistance = "rbxassetid://" .. voix[1], voix[2], true, 4, voix[3]
			s.Parent = copie:FindFirstChildWhichIsA("BasePart")
			s:Play()
		end
		if CACHETTES[modele.Name] then
			cachette(maison, repere, CACHETTES[modele.Name])
		end
		local boite = bloc(maison.dossier, t * V(0.92, 1, 0.92), Vector3.zero, COULEURS.noir, nil, "Boite")
		boite.CFrame = repere * CFrame.new(0, t.Y / 2, 0)
		boite.Transparency, boite.CastShadow = 1, false
		boite.CanCollide = modele.Name ~= "ChaiseBois" and not modele:GetAttribute("Passe") -- on bouscule les chaises : jamais coincé contre une table
		if FOUILLABLES[modele.Name] then
			table.insert(maison.tiroirs, { boite = boite, nom = FOUILLABLES[modele.Name] })
		end
	end
end

local function meubler(maison, liste) -- { nom, position, angle }
	for _, d in liste do
		local modele = MODELES:FindFirstChild(d[1])
		if modele then
			poserModele(maison, modele, CFrame.new(d[2]) * CFrame.Angles(0, math.rad(d[3] or 0), 0))
		else
			warn("Modèle de meuble introuvable : " .. d[1])
		end
	end
end
local function meubleEnBlocs(maison, blocs, repere)
	for _, def in blocs do
		bloc(maison.dossier, def[1], Vector3.zero, def[3], def[4], "Meuble", def[5]).CFrame = repere * CFrame.new(def[2]) * (def[6] or CFrame.identity)
	end
end

-- Trous d'escalier, dans le hall (case du milieu, côté ouest) : { x1, x2, z1, z2 }.
local TROU_ETAGE, TROU_CAVE = { -13.5, -7, -22, -2.5 }, { -13.5, -7, -22, -11.5 }

-- Lattes qui grincent : plus sombres et mal jointes, on les voit si on regarde ses pieds. Il reste toujours un côté pour passer.
-- Le raton s'y trahit ; le cerf aussi s'y fait entendre, sauf en embuscade. La boucle de la manche les surveille.
local function lattes(maison, x, y, z)
	for k = -1, 1 do
		local p = bloc(maison.dossier, V(3.4 - k % 2 * 0.5, 0.08, 0.8), V(x, y + 0.05, z + k * 0.92), k == 0 and rgb(52, 36, 28) or rgb(66, 46, 34), M.WoodPlanks, "Latte")
		p.CFrame *= CFrame.Angles(0, math.rad(k * 3), math.rad(k * 0.8))
		p.CanCollide, p.CastShadow = false, false
	end
	table.insert(maison.lattes, V(x, y, z))
end

-- Étage : un long couloir du balcon à la galerie du grand salon, trois chambres d'un côté, deux et l'escalier de l'autre.
local function etage(maison, rng)
	local dossier, y, ht = maison.dossier, 14, 11
	local mur1, mur2 = rgb(122, 40, 42), rgb(46, 74, 78)
	local function c(x1, z1, x2, z2, portes, couleur)
		cloison(dossier, rng, x1, z1, x2, z2, y, ht, portes, couleur or mur1, "platre")
	end
	c(-5, -55.5, -5, 28, { { -42, 100 }, { -23.5 }, { 14, 100 } })
	c(5, -55.5, 5, 28, { { -42, -100 }, { -14, -100 }, { 14, -100 } })
	c(-33, -55.5, 33, -55.5, { { 0, 88 } })
	c(-42, 28, 33, 28, { { 0, 100 } }, rgb(122, 40, 42)) -- au bout du couloir, la galerie du grand salon
	c(-33, -55.5, -33, -28, {}, mur2)
	c(-33, 0, -33, 28, {}, mur2)
	c(33, -55.5, 33, 28, {}, mur2)
	c(-33, -28, -5, -28, {})
	c(5, -28, 33, -28, { { 19, 100 } })
	c(-33, 0, -5, 0, {})
	c(5, 0, 33, 0, { { 19, 100 } })
	c(-14, -28, -14, 0, {})
	bloc(dossier, V(67, 0.3, 85), V(0, y + ht - 0.2, -14), rgb(84, 58, 42), M.WoodPlanks, "PlafondEtage")
	bloc(dossier, V(6, 0.1, 78), V(0, y + 0.06, -14), rgb(84, 26, 34), M.Carpet, "Tapis")
	bloc(dossier, V(5, 0.1, 78.1), V(0, y + 0.08, -14), rgb(112, 34, 42), M.Carpet, "Tapis")
	-- Garde-corps du trou d'escalier.
	for _, d in { { V(0.4, 3.2, 19.5), V(-6.9, y + 1.6, -12.25) }, { V(6.6, 3.2, 0.4), V(-10.3, y + 1.6, -2.3) } } do
		bloc(dossier, d[1], d[2], NOYER, M.WoodPlanks, "Rambarde")
	end
	for k, z in { -46, -14, 18 } do
		ampoule(maison, V(0, y + ht, z), 19, 0.8)
		lattes(maison, k % 2 * 3 - 1.5, y + 0.1, z + 10)
	end
	for _, m in { V(-19, 0, -42), V(19, 0, -42), V(19, 0, -14), V(19, 0, 14), V(-19, 0, 14) } do
		ampoule(maison, m + V(0, y + ht, 0))
	end
	-- Couloir : la galerie des ancêtres.
	for _, z in { -49, -35, -28, -7, 0, 7, 21 } do
		tableau(dossier, V(5.0, y, z), -Vector3.xAxis)
		if z ~= -28 then
			tableau(dossier, V(-5.0, y, z), Vector3.xAxis)
		end
	end
	local m = V(-19, y, -42) -- salle des trophées
	meubler(maison, { { "Cheminee", m + V(0, 0, -11), 0 }, { "Fauteuil", m + V(-5, 0, -2), 160 }, { "Bibliotheque", m + V(-12.2, 0, 4), 90 }, { "Commode", m + V(9.5, 0, 12.2), 180 } })
	meubleEnBlocs(maison, tapis(V(12, 0, 9), rgb(96, 60, 34)), CFrame.new(m))
	for k, texte in { "TRUITE\n(petite)", "PLACE RÉSERVÉE\nAU VOLEUR", "VOISIN\n(non mais)" } do
		local trophee = k ~= 2 and MODELES:FindFirstChild("Trophee")
		if trophee then
			local copie = trophee:Clone()
			copie:PivotTo(CFrame.new(m + V((k - 2) * 7, 7.2, 12)))
			copie.Parent = dossier
		end
		panneau(dossier, V(4, 1.8, 0.3), m + V((k - 2) * 7, k == 2 and 7 or 3.4, 13.2), rgb(104, 68, 40), texte, 50).Parent.Parent.Orientation = V(0, 180, 0)
	end
	m = V(19, y, -42) -- chambre du chasseur
	meubler(maison, { { "Lit", m + V(6, 0, -7), 0 }, { "Chevet", m + V(0.6, 0, -12), 0 }, { "Commode", m + V(-9, 0, -12), 0 }, { "LampePied", m + V(-11.6, 0, 11) } })
	armoire(maison, m)
	m = V(19, y, -14) -- débarras
	meubleEnBlocs(maison, cartons(), CFrame.new(m + V(9, 0, 9)))
	meubleEnBlocs(maison, cartons(), CFrame.new(m + V(-9, 0, -10)) * CFrame.Angles(0, 1, 0))
	meubler(maison, { { "Bibliotheque", m + V(12.2, 0, -7), -90 }, { "PlanTravail", m + V(-7.5, 0, 12), 180 } })
	m = V(19, y, 14) -- bibliothèque
	meubler(maison, { { "Bibliotheque", m + V(-7.5, 0, 12.3), 180 }, { "Bibliotheque", m + V(0, 0, 12.3), 180 }, { "Bibliotheque", m + V(7.5, 0, 12.3), 180 }, { "Fauteuil", m + V(8, 0, -8), -45 }, { "Bureau", m + V(-8, 0, -11.6), 0 } })
	armoire(maison, m)
	m = V(-19, y, 14) -- chambre d'enfant abandonnée
	meubler(maison, { { "Lit", m + V(-8, 0, -7), 0 }, { "Chevet", m + V(-2.6, 0, -12), 0 }, { "Commode", m + V(8, 0, 12.2), 180 } })
	meubleEnBlocs(maison, tapis(V(10, 0, 10), rgb(80, 96, 120)), CFrame.new(m + V(2, 0, 3)))
	meubleEnBlocs(maison, { { V(3, 2.6, 2.2), V(0, 1.6, 0), rgb(150, 116, 84), M.Fabric, Bo }, { V(2, 2, 2), V(0, 3.4, 0), rgb(150, 116, 84), M.Fabric, Bo }, { V(0.3, 0.3, 0.3), V(-0.4, 3.6, -0.9), rgb(255, 60, 40), M.Neon, Bo }, { V(0.4, 0.4, 0.4), V(0.4, 3.6, -0.85), COULEURS.noir, nil, Bo } }, CFrame.new(m + V(11, 0, -10)) * CFrame.Angles(0, math.rad(-140), 0)) -- peluche borgne
end

-- Cave : la chaufferie au pied de l'escalier, la salle des cages, et un tunnel qui remonte par la trappe du jardin.
local function cave(maison, rng, mz)
	local dossier, y, ht = maison.dossier, CAVE, -CAVE
	local pierre = rgb(88, 82, 88)
	local function c(x1, z1, x2, z2, portes)
		cloison(dossier, rng, x1, z1, x2, z2, y, ht, portes or {}, pierre, nil, M.Cobblestone)
	end
	bloc(dossier, V(58, 1, 30), V(4, y - 0.5, 8), rgb(70, 62, 58), M.Concrete, "SolCave")
	bloc(dossier, V(38, 1, 67), V(4, y - 0.5, -39.5), rgb(62, 54, 50), M.Slate, "SolCave")
	c(-24, -6, 4, -6, { { -10.25 }, { 0 } })
	c(4, -6, 32, -6, { { 18 } })
	c(4, -6, 4, 22, { { 8, 100 } })
	c(-24, -6, -24, 22)
	c(32, -6, 32, 22)
	c(-24, 22, 32, 22)
	-- Cage d'escalier et tunnels.
	c(-14, -22, -14, -6)
	c(-6.5, -22, -6.5, -6)
	c(-14, -22.5, -6.5, -22.5)
	c(-4, -72, -4, -6)
	c(4, -72, 4, -6, { { -24 } })
	c(-4, -72, 4, -72)
	c(4, -28, 22, -28)
	c(4, -20, 14, -20)
	c(14, -20, 14, -6)
	c(22, -28, 22, -6)
	-- Terrasse de pierre au-dessus du bout du tunnel, percée sous la trappe.
	dalleTrouee(dossier, -9, 9, -75, -mz - 0.5, -0.95, 2.2, rgb(104, 98, 106), M.Cobblestone, "Terrasse", { -3, 3, -71, -58 })
	volee(dossier, -3, 3, -53, -71, y, 0.15, 14, rgb(112, 104, 104), M.Slate)
	-- À chaque croisement, une flèche peinte : on ne se perd plus.
	for _, f in { { V(-3.4, y + 6, -30), 90, "JARDIN  >" }, { V(3.4, y + 6, -36), -90, "<  JARDIN" }, { V(0, y + 9.7, -5.4), 0, "JARDIN" }, { V(-10.2, y + 9.7, -5.4), 0, "MAISON" }, { V(18, y + 9.7, -5.4), 0, "JARDIN" } } do
		local p = panneau(dossier, V(4.4, 1.3, 0.2), f[1], rgb(196, 164, 84), f[3], 60)
		p.TextColor3 = rgb(40, 28, 20)
		p.Parent.Parent.Orientation = V(0, f[2], 2)
	end
	for z = -46, -12, 10 do -- étais
		for _, s in { -1, 1 } do
			bloc(dossier, V(0.7, ht, 0.7), V(s * 3.2, y + ht / 2, z), NOYER, M.Wood, "Etai")
		end
		bloc(dossier, V(7, 0.8, 0.8), V(0, -0.5, z), NOYER, M.Wood, "Etai")
	end
	ampoule(maison, V(0, -1, -46), 20, 1)
	ampoule(maison, V(0, -1, -20), 16, 0.9)
	ampoule(maison, V(12, -0.4, -24), 18, 1)
	ampoule(maison, V(-6, -0.4, 6), 24, 1.1)
	ampoule(maison, V(18, -0.4, 8), 26, 1.1)

	-- Chaufferie : une chaudière ventrue à la gueule rougeoyante, des tuyaux, des tonneaux, l'établi à pièges.
	local ch = V(-18, y, 15)
	bloc(dossier, V(9, 7, 7), Vector3.zero, rgb(74, 62, 60), M.CorrodedMetal, "Chaudiere", Cy).CFrame = CFrame.new(ch + V(0, 4.5, 0)) * DEBOUT
	for _, h in { 1.2, 4.5, 8 } do
		bloc(dossier, V(0.5, 7.4, 7.4), Vector3.zero, rgb(46, 42, 46), M.Metal, "Chaudiere", Cy).CFrame = CFrame.new(ch + V(0, h, 0)) * DEBOUT
	end
	local face = CFrame.lookAt(ch + V(0, 3, 0), V(-2, y + 3, 4))
	local gueule = bloc(dossier, V(3, 1.8, 0.4), Vector3.zero, rgb(255, 110, 40), M.Neon, "Gueule")
	gueule.CFrame = face * CFrame.new(0, 0, -3.45)
	lumiere(gueule, 15, 1.6, rgb(255, 120, 60))
	for k = -1, 1 do
		bloc(dossier, V(0.25, 2, 0.3), Vector3.zero, COULEURS.noir, M.Metal, "Grille").CFrame = face * CFrame.new(k * 0.8, 0, -3.7)
	end
	bloc(dossier, V(18, 0.9, 0.9), V(-12, -1.2, 19), rgb(110, 74, 58), M.CorrodedMetal, "Tuyau", Cy)
	bloc(dossier, V(26, 0.6, 0.6), Vector3.zero, rgb(110, 74, 58), M.CorrodedMetal, "Tuyau", Cy).CFrame = CFrame.new(-23, -1.6, 8) * PROFOND
	for _, p in { V(-21, y, 1), V(-18, y, -2.6), V(0.6, y, 18.6), V(-3, y, 19.4) } do
		bloc(dossier, V(4, 2.8, 2.8), Vector3.zero, rgb(112, 74, 46), M.Wood, "Tonneau", Cy).CFrame = CFrame.new(p + V(0, 2, 0)) * DEBOUT
		for _, h in { 0.8, 3.2 } do
			bloc(dossier, V(0.3, 2.95, 2.95), Vector3.zero, rgb(60, 56, 60), M.Metal, "Tonneau", Cy).CFrame = CFrame.new(p + V(0, h, 0)) * DEBOUT
		end
	end
	meubler(maison, { { "PlanTravail", V(-22, y, 6), 90 }, { "PlanTravail", V(30.2, y, 8), -90 } })
	panneau(dossier, V(6, 3, 0.3), V(-6, y + 6, 21.3), rgb(150, 120, 80), "RATONS : 0\nMOI : 0\nDEMAIN, ÇA CHANGE", 50).Parent.Parent.Orientation = V(0, 180, 3)

	-- Quatre cages vides, en décor : on ne met plus les ratons en cage.
	for k = 1, 4 do
		local base = V(1.5 + k * 6.4, y, 18.4)
		local fer = rgb(92, 90, 98)
		bloc(dossier, V(5.4, 0.3, 5.4), base + V(0, 0.15, 0), fer, M.DiamondPlate, "Cage")
		bloc(dossier, V(5.4, 0.3, 5.4), base + V(0, 7.6, 0), fer, M.DiamondPlate, "Cage")
		for _, s in { -1, 1 } do
			for _, d in { { V(5.4, 7.4, 0.3), V(0, 3.8, s * 2.6) }, { V(0.3, 7.4, 5.4), V(s * 2.6, 3.8, 0) } } do
				local paroi = bloc(dossier, d[1], base + d[2], fer, nil, "Cage")
				paroi.Transparency, paroi.CastShadow = 1, false
			end
			for e = -2, 2 do
				for _, pos in { V(e * 1.25, 3.8, s * 2.6), V(s * 2.6, 3.8, e * 1.25) } do
					bloc(dossier, V(7.3, 0.28, 0.28), Vector3.zero, fer, M.Metal, "Barreau", Cy).CFrame = CFrame.new(base + pos) * DEBOUT
				end
			end
		end
		bloc(dossier, V(0.9, 1.1, 0.5), base + V(0, 3.6, -2.9), COULEURS.or_, M.Metal, "CadenasCage")
	end
	panneau(dossier, V(9, 2, 0.3), V(17.5, -1.4, 21.2), rgb(150, 44, 40), "PENSION POUR RATONS", 60).Parent.Parent.Orientation = V(0, 180, -2)
end

-- Le couloir : 112 studs d'enfilade, lambris sombres, poutres et portraits qui te suivent. Des renfoncements derrière, pour se cacher.
local function couloir(maison, rng, m, hall, couleur)
	local dossier, sombre = maison.dossier, rgb(58, 38, 34)
	for _, sx in hall and { 1 } or { -1, 1 } do
		local x = m.X + sx * 5.5
		cloison(dossier, rng, x, m.Z - T / 2, x, m.Z + T / 2, 1, H, { { m.Z } }, couleur, "platre")
		for _, sz in { -1, 1 } do
			local z, l = m.Z + sz * (T / 4 + P / 4 + 0.2), T / 2 - P / 2 - 0.6
			for _, d in { { 3.6, 0.14, 1.8, sombre }, { 0.35, 0.34, 3.7, rgb(92, 58, 40) } } do -- lambris et cimaise
				bloc(dossier, V(d[2], d[1], l), V(x - sx * 0.6, 1 + d[3], z), d[4], M.Wood, "Lambris").CanCollide = false
			end
			for k = -1, 1 do
				bloc(dossier, V(0.1, 2.3, 2.3), V(x - sx * 0.7, 2.9, z + k * 3), rgb(74, 48, 42), M.Wood, "Lambris").CanCollide = false
			end
			tableau(dossier, V(x, 1.4, z), V(-sx, 0, 0))
			applique(maison, V(x, 7.4, z + sz * 3.7), V(-sx, 0, 0), sz == sx and 9 or nil)
		end
	end
	for k = 0, 3 do
		local poutre = bloc(dossier, V(hall and 12 or 10.4, 0.9, 0.9), V(m.X, H + 0.5, m.Z - T / 2 + 3.5 + k * 7), sombre, M.Wood, "Poutre")
		poutre.CanCollide = false
	end
end

-- Le grand salon et l'entrée ne font qu'un, sur deux étages. La galerie longe le mur du fond : on y monte par l'escalier de l'entrée,
-- elle rejoint le couloir de l'étage. Un chemin de plus pour semer le cerf, et pour lui un poste de guet au-dessus de tout le monde.
function PIECES.Salon.volume(maison, rng, y)
	local dossier, FONCE, bord = maison.dossier, rgb(74, 50, 36), 35 -- bord : où s'arrête la galerie
	local murs = PIECES.Salon.papier:Lerp(rgb(126, 118, 108), 0.1)
	local function b(taille, position, couleur, materiau, decor)
		local p = bloc(dossier, taille, position, couleur or FONCE, materiau or M.Wood, "Salon")
		if decor then
			p.CanCollide, p.CastShadow = false, false
		end
		return p
	end
	-- Les murs du haut, le plafond et ses poutres
	texturer(b(V(0.4, 11.8, 27.4), V(-41.55, 18.9, 42), murs, M.SmoothPlastic), Enum.NormalId.Right, "platre", murs, 10)
	texturer(b(V(55.4, 11.8, 0.4), V(-14, 18.9, 55.55), murs, M.SmoothPlastic), Enum.NormalId.Front, "platre", murs, 10)
	cloison(dossier, rng, 14, 28.5, 14, 55.4, y, 11, {}, murs, "platre")
	b(V(57, 0.3, 27.5), V(-14, y + 10.8, 42.3), rgb(70, 48, 36), M.WoodPlanks)
	b(V(0.5, 0.9, 27), V(-41.2, 13.2, 42), nil, nil, true)
	b(V(55, 0.9, 0.5), V(-14, 13.2, 55.2), nil, nil, true)
	for k = 0, 7 do
		b(V(0.8, 0.9, 27.2), V(-38.5 + k * 7, y + 10.2, 42), nil, nil, true)
		if k < 7 then
			b(V(0.7, 0.7, bord - 28.6), V(-38.5 + k * 7, 12.7, (bord + 28.6) / 2), nil, nil, true)
		end
	end
	for _, z in { 38, 49 } do
		b(V(55.4, 1.4, 1.1), V(-14, y + 9.8, z), rgb(62, 42, 31), nil, true)
	end
	-- Galerie : poutre de rive, piliers, garde-corps
	b(V(50.2, 1.7, 0.7), V(-16.8, 13.2, bord + 0.1))
	for _, x in { -41, -14, 8.3 } do
		b(V(1.3, 12, 1.3), V(x, 7, bord - 0.4))
		b(V(1.8, 1.2, 1.8), V(x, 1.6, bord - 0.4), nil, nil, true)
		b(V(1.8, 0.7, 1.8), V(x, 12, bord - 0.4), nil, nil, true)
		b(V(1, 10, 1), V(x, y + 5, bord - 0.4))
	end
	b(V(50, 0.4, 0.6), V(-16.8, y + 3.4, bord - 0.4), rgb(104, 70, 48))
	b(V(50, 0.3, 0.4), V(-16.8, y + 0.4, bord - 0.4), nil, nil, true)
	for k = 0, 31 do
		b(V(0.28, 2.9, 0.28), V(-41 + k * 1.57, y + 1.9, bord - 0.4), rgb(104, 70, 48), nil, true)
	end
	local garde = b(V(50, 3.2, 0.3), V(-16.8, y + 1.6, bord - 0.4))
	garde.Transparency, garde.CastShadow = 1, false
	for _, z in { 28.8, 55.2 } do -- pilastres là où les deux pièces se rejoignent
		b(V(1.8, 12, 0.7), V(-14, 7, z), nil, nil, true)
	end
	-- Escalier, contre le mur est ; dessous, un placard où se cacher
	volee(dossier, 8.6, 13.4, 52, bord, 1, y, 17, rgb(116, 76, 50), M.WoodPlanks)
	for k = 1, 17 do
		local z, h = 52 - (k - 0.5), k * (y - 1) / 17
		if z > 37.6 then
			b(V(0.3, h, 1), V(8.5, 1 + h / 2, z), rgb(84, 57, 41), M.WoodPlanks)
		end
		b(V(0.26, 3, 0.26), V(8.5, 2.5 + h, z), rgb(104, 70, 48), nil, true)
	end
	local main = b(V(0.5, 0.4, math.sqrt(17 ^ 2 + (y - 1) ^ 2)), Vector3.zero, rgb(104, 70, 48), nil, true)
	main.CFrame = CFrame.lookAt(V(8.5, (y + 1) / 2 + 3.6, (52 + bord) / 2), V(8.5, y + 3.6, bord))
	b(V(1.2, 5, 1.2), V(8.5, 3.5, 52.4))
	local boule = b(V(1, 1.2, 1), V(8.5, 6.7, 52.4), COULEURS.lampe, M.Neon, true)
	b(V(1.4, 0.24, 1.4), V(8.5, 7.4, 52.4), nil, nil, true)
	table.insert(maison.lampes, { part = boule, lumiere = lumiere(boule, 13, 0.9, COULEURS.lampe) })
	armoire(maison, V(-1.7, 1, 42.4))
	maison.armoires[#maison.armoires].ProximityPrompt.ObjectText = "Placard sous l'escalier"
	-- Deux grands lustres à bougies, des appliques, les ancêtres, et de quoi lire là-haut
	ampoule(maison, V(-28, y + 10.6, 45), 38, 1.15, "GrandLustre")
	ampoule(maison, V(-1, y + 10.6, 46), 28, 0.8, "GrandLustre")
	for k, x in { -24.6, -13.6, -5.6, 5.4 } do
		applique(maison, V(x, y + 5.6, 28), Vector3.zAxis, k % 2 == 1 and 11 or nil)
	end
	for _, z in { 36.6, 50.6 } do
		applique(maison, V(-42, 7.6, z), Vector3.xAxis, 11)
		applique(maison, V(-42, y + 4.4, z), Vector3.xAxis)
	end
	for _, d in { { V(-28.6, y, 28), Vector3.zAxis, true, 2 }, { V(-9.6, y, 28), Vector3.zAxis, true, 1 }, { V(9, y, 28), Vector3.zAxis, true }, { V(-42, y, 54), Vector3.xAxis, false }, { V(14, y, 41), -Vector3.xAxis, false }, { V(14, y, 48), -Vector3.xAxis, false }, { V(-42, 1, 54), Vector3.xAxis, false } } do
		tableau(dossier, d[1], d[2], d[4])
	end
	meubler(maison, { { "Bibliotheque", V(-37.6, y, 29.7), 0 }, { "Bibliotheque", V(-19, y, 29.7), 0 }, { "Plante", V(-33, y, 29.9), 0 }, { "Plante", V(12, y, 30), 0 } })
	lattes(maison, -24, y + 0.1, 32.4)
	for _, x in { -34, -22, -6, 6 } do -- hautes fenêtres côté rue, rideaux tombants
		fenetre(dossier, V(x, y, 56), -Vector3.zAxis, true, true)
		for _, c in { -1, 1 } do
			for k = 0, 1 do
				b(V(0.9, 7.6, 0.3), V(x + c * (3.3 + k * 0.8), y + 5.6, 55 - k * 0.12), PIECES.Salon.rideau:Lerp(COULEURS.noir, k * 0.25), M.Fabric, true)
			end
		end
		b(V(9.6, 1, 0.4), V(x, y + 9.6, 54.9), PIECES.Salon.rideau:Lerp(COULEURS.noir, 0.35), M.Fabric, true)
	end
end

local function construireMaison(plan, rng)
	local dossier = Instance.new("Folder")
	dossier.Name = "Maison"
	local maison = { dossier = dossier, armoires = {}, lattes = {}, lampes = {}, courantCoupe = false, planches = {}, tiroirs = {}, murs = {}, teinteLampe = COULEURS.lampe }
	local largeur, profondeur = C * T, R * T

	for i = 1, C * R do
		task.wait() -- une pièce par image : construire tout d'un coup gèle le serveur
		local c, r = colRang(i)
		local m = centre(i)
		local grand, entree = i == id(1, R), i == plan.sortie -- les deux moitiés du grand salon
		local central = c == 2 and not entree -- le vrai couloir
		local piece = PIECES[plan.types[i]]
		local couleurMur = piece.papier:Lerp(rgb(126, 118, 108), 0.1) -- chaque pièce garde sa couleur, un peu passée
		local couleurSol, demi = (piece.carreaux and piece.sol or piece.sol:Lerp(rgb(186, 98, 44), 0.55)):Lerp(rgb(0, 0, 0), piece.carreaux and 0.15 or 0.4), T / 2
		local matiereSol = piece.carreaux and M.CeramicTiles or M.Wood
		local sols = i == plan.hall and dalleTrouee(dossier, m.X - demi, m.X + demi, m.Z - demi, m.Z + demi, 0.5, 1, couleurSol, matiereSol, "Sol", TROU_CAVE) or { bloc(dossier, Vector3.new(T, 1, T), m - Vector3.new(0, 0.5, 0), couleurSol, matiereSol, "Sol") }
		for _, s in piece.carreaux and {} or sols do
			s.Reflectance = 0.07 -- parquet ciré : les lampes s'y reflètent
			texturer(s, Enum.NormalId.Top, "parquet", piece.sol:Lerp(rgb(206, 116, 58), 0.55), 9)
		end
		-- Les 4 côtés : { base du mur, le long de X ?, ouvert ?, extérieur ?, normale vers la pièce }
		local cotes = {
			{ m - Vector3.new(0, 0, T / 2), true, r > 1 and plan.ouvert[cle(i, i - C)] or r == 1 and c ~= 2, r == 1, Vector3.new(0, 0, 1) },
			{ m + Vector3.new(0, 0, T / 2), true, (r < R and plan.ouvert[cle(i, i + C)]) or i == plan.sortie, r == R, Vector3.new(0, 0, -1) },
			{ m - Vector3.new(T / 2, 0, 0), false, c > 1 and plan.ouvert[cle(i, i - 1)] or c == 1 and r == 1, c == 1, -- au fond à l'ouest : la serre
			 Vector3.new(1, 0, 0) },
			{ m + Vector3.new(T / 2, 0, 0), false, c < C and plan.ouvert[cle(i, i + 1)] or c == C and r == 1, c == C, -- à l'est : le garage
			 Vector3.new(-1, 0, 0) },
		}
		for k, cote in cotes do
			local base, leLongDeX, ouvert, exterieur, normale = cote[1], cote[2], cote[3], cote[4], cote[5]
			if grand and k == 4 or entree and k == 3 then
				continue -- pas de mur entre le salon et l'entrée
			end
			local nu = grand and k == 3 or entree and k == 4 -- la cheminée d'un côté, l'escalier de l'autre : rien au mur
			-- Chaque mur intérieur n'est construit qu'une fois (par la pièce au-dessus ou à gauche).
			if exterieur or k == 2 or k == 4 then
				mur(dossier, base, leLongDeX, ouvert, 1, COULEURS.mur, M.Plaster)
				if ouvert then
					cadre(dossier, base, leLongDeX)
					if not (c == 2 and k == 2) then -- le couloir reste ouvert d'un bout à l'autre ; la porte du porche est à part
						porteBattante(dossier, base, leLongDeX, rng, exterieur and -88 or 100) -- jardin : vers l'intérieur, l'escalier est juste derrière
					end
				end
				if exterieur then
					mur(dossier, base - normale * 0.8, leLongDeX, ouvert, 0.6, BARDAGE, M.WoodPlanks)
					if not ouvert then
						bloc(dossier, leLongDeX and Vector3.new(T, 3.6, 0.5) or Vector3.new(0.5, 3.6, T), base - normale * 1.3 + Vector3.new(0, 0.8, 0), rgb(94, 90, 86), M.Cobblestone, "Soubassement")
						fenetre(dossier, base - normale * 1.6, -normale, leLongDeX)
						local lat = leLongDeX and Vector3.xAxis or Vector3.zAxis
						for _, c in { -1, 1 } do
							bloc(dossier, leLongDeX and Vector3.new(1.8, 5.4, 0.25) or Vector3.new(0.25, 5.4, 1.8), base - normale * 2.2 + lat * c * 4 + Vector3.new(0, 6.5, 0), VOLET, M.WoodPlanks, "Volet")
						end
						if k == 2 then
							-- Bow-window côté rue : la façade avance de part et d'autre du porche.
							local f = base - normale * 3.2
							bloc(dossier, Vector3.new(12, 3.4, 4), f + Vector3.new(0, 1.2, 0), rgb(94, 90, 86), M.Cobblestone, "BowWindow")
							bloc(dossier, Vector3.new(11.4, 6.6, 3.6), f + Vector3.new(0, 6.2, 0), BOISERIE, nil, "BowWindow")
							for _, dx in { -3.6, 0, 3.6 } do
								bloc(dossier, Vector3.new(2.9, 5.2, 0.3), f + Vector3.new(dx, 6.3, 1.75), VITRE, M.Neon, "VitreBow")
								bloc(dossier, Vector3.new(2.9, 0.25, 0.3), f + Vector3.new(dx, 7.4, 1.9), BOISERIE, nil, "Croisillon")
							end
							for e = 0, 2 do
								bloc(dossier, Vector3.new(12.6 - e * 1.8, 0.8, 4.8 - e * 1.2), f + Vector3.new(0, 9.9 + e * 0.75, 0), COULEURS.toit, M.RoofShingles, "ToitBow")
							end
						end
					end
				end
			end
			if not (entree and k == 4) then
				table.insert(maison.murs, { base, normale, leLongDeX, i })
			end
			-- Plâtre brossé et plinthe, de part et d'autre de la porte s'il y en a une.
			local axe = leLongDeX and Vector3.xAxis or Vector3.zAxis
			local function habillage(d, l, bas, ht, ep, sortie, nom, couleur, matiere)
				local taille = leLongDeX and Vector3.new(l, ht, ep) or Vector3.new(ep, ht, l)
				local platre = nom == "PapierPeint"
				local p = bloc(dossier, taille, base + normale * sortie + axe * d + Vector3.new(0, bas + ht / 2, 0), couleur or platre and couleurMur or rgb(74, 53, 40), matiere or platre and M.SmoothPlastic or M.Wood, nom)
				p.CastShadow = false
				if platre then
					texturer(p, faceVers(normale), "platre", couleurMur, 10)
				end
			end
			local bord, montant = T / 2 - 0.6, P / 2 + 0.6
			local pans = { { 0, bord * 2 } }
			if ouvert then
				local l = bord - montant
				pans = { { -(montant + l / 2), l }, { montant + l / 2, l } }
				habillage(0, montant * 2, HP + 0.6, H - HP - 0.6, 0.1, 0.56, "PapierPeint")
			end
			for _, pan in pans do
				local d, l = pan[1], pan[2]
				habillage(d, l, 0, H, 0.1, 0.56, "PapierPeint")
				habillage(d, l, 0, 1.3, 0.3, 0.66, "Plinthe")
				if not central then -- soubassement et sa cimaise, corniche en haut ; le couloir central a déjà les siens
					habillage(d, l, 1.3, 2.4, 0.12, 0.62, "Lambris", piece.carreaux or rgb(104, 76, 55), piece.carreaux and M.CeramicTiles or M.WoodPlanks)
					habillage(d, l, 3.7, 0.26, 0.24, 0.62, "Lambris", rgb(74, 53, 40))
					habillage(d, l, H - 0.6, 0.6, 0.34, 0.68, "Lambris", rgb(74, 53, 40))
				end
			end
			if not ouvert and not nu then
				if piece.lustre then -- une lampe de chaque côté de la fenêtre ou du tableau
					for _, s in { -1, 1 } do
						applique(maison, base + (leLongDeX and Vector3.xAxis or Vector3.zAxis) * s * 11.6 + V(0, 7.2, 0), normale, s > 0 and 9 or nil)
					end
				end
				if exterieur then
					fenetre(dossier, base, normale, leLongDeX, true)
					local lateral = leLongDeX and Vector3.xAxis or Vector3.zAxis
					for _, s in { -1, 1 } do -- trois plis par rideau
						for k = 0, 2 do
							bloc(dossier, leLongDeX and Vector3.new(0.62, 6.4, 0.3) or Vector3.new(0.3, 6.4, 0.62), base + normale * (0.88 + k % 2 * 0.14) + lateral * s * (3.35 + k * 0.55) + Vector3.new(0, 4.8, 0), piece.rideau:Lerp(COULEURS.noir, k % 2 * 0.22), M.Fabric, "Rideau").CastShadow = false
						end
					end
					bloc(dossier, leLongDeX and Vector3.new(9.4, 1.1, 0.4) or Vector3.new(0.4, 1.1, 9.4), base + normale * 1.05 + Vector3.new(0, 8.6, 0), piece.rideau:Lerp(COULEURS.noir, 0.35), M.Fabric, "Rideau").CastShadow = false
					bloc(dossier, leLongDeX and Vector3.new(9, 0.25, 0.25) or Vector3.new(0.25, 0.25, 9), base + normale * 1.1 + Vector3.new(0, 8.1, 0), COULEURS.noir, M.Metal, "Tringle")
					if rng:NextNumber() < 0.35 then
						-- Fenêtre condamnée par des planches de travers : ce propriétaire cache quelque chose.
						for k, angle in { -14, 9, -4 } do
							local pl = bloc(dossier, leLongDeX and Vector3.new(6.4, 0.7, 0.25) or Vector3.new(0.25, 0.7, 6.4), Vector3.zero, rgb(120, 86, 58), M.WoodPlanks, "Planche")
							pl.CFrame = CFrame.new(base + normale * 1.05 + Vector3.new(0, 4.6 + k * 1.1, 0)) * CFrame.fromAxisAngle(normale, math.rad(angle))
						end
					end
				else
					tableau(dossier, base, normale)
					local cote = (rng:NextInteger(0, 1) * 2 - 1) * 5.5
					tableau(dossier, base + (leLongDeX and Vector3.xAxis or Vector3.zAxis) * cote + Vector3.new(0, rng:NextNumber(-0.6, 0.8), 0), normale)
				end
			end
		end

		if c ~= 2 and not grand then
			for _, z in { -8, 8 } do -- poutres, de part et d'autre de la lampe
				bloc(dossier, V(T - 1.4, 0.7, 0.9), m + V(0, H - 0.35, z), rgb(66, 48, 37), M.Wood, "Poutre").CastShadow = false
			end
		end
		if central then
			couloir(maison, rng, m, i == plan.hall, couleurMur)
			lattes(maison, m.X + (i % 2 * 2 - 1) * 2, 1.1, m.Z + 5)
		end
		-- Les pièces sont chaudes, le couloir reste sombre : on y traverse vite, ou on y attend quelqu'un.
		local sombre = central and i ~= plan.hall
		if not grand and not entree then
			local ampoule = ampoule(maison, m + Vector3.new(0, H, 0), sombre and 19 or 26, sombre and 0.8 or 1.35, piece.lustre)
			-- Poussière qui flotte dans le halo.
			local poussiere = Instance.new("ParticleEmitter")
			poussiere.Size, poussiere.Rate = NumberSequence.new(0.07), 3
			poussiere.Lifetime, poussiere.Speed = NumberRange.new(5, 8), NumberRange.new(0.2, 0.6)
			poussiere.SpreadAngle, poussiere.Acceleration = Vector2.new(180, 180), Vector3.new(0, -0.12, 0)
			poussiere.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.4), NumberSequenceKeypoint.new(1, 1) })
			poussiere.LightInfluence, poussiere.LightEmission = 1, 0.4
			poussiere.Parent = ampoule
		end

		for _, meuble in piece.meubles() do
			local repere
			local modele = MODELES:FindFirstChild(type(meuble[1]) == "string" and meuble[3] or type(meuble[2]) == "string" and meuble[2] or "")
			if type(meuble[1]) == "string" then
				-- Adossé : son dos touche le mur, quelle que soit sa profondeur.
				local d = T / 2 - 0.75 - (modele and modele:GetExtentsSize().Z or 2) / 2
				local x, h = meuble[2], meuble[4] or 0
				local cote = meuble[1]
				local pos = cote == "N" and V(x, h, -d) or cote == "S" and V(x, h, d) or cote == "O" and V(-d, h, x) or V(d, h, x)
				repere = CFrame.new(m + pos) * CFrame.Angles(0, math.rad(cote == "N" and 0 or cote == "S" and 180 or cote == "O" and 90 or -90), 0)
			else
				repere = CFrame.new(m + meuble[1]) * CFrame.Angles(0, math.rad(meuble[3] or 0), 0)
			end
			if modele then
				poserModele(maison, modele, repere)
				continue
			end
			if type(meuble[2]) == "string" or type(meuble[1]) == "string" then
				warn("Modèle de meuble introuvable : " .. tostring(meuble[2]) .. " " .. tostring(meuble[3]))
				continue
			end
			for _, def in meuble[2] do
				local p = bloc(dossier, def[1], Vector3.zero, def[3], def[4], "Meuble", def[5])
				p.CFrame = repere * CFrame.new(def[2]) * (def[6] or CFrame.identity)
				if def[7] == "feu" then
					local feu = Instance.new("Fire")
					feu.Size, feu.Heat = 3, 5
					feu.Parent = p
					lumiere(p, 9, 1.3, rgb(255, 140, 70)) -- portée courte et sans ombre : bien moins cher, et rien ne traverse le mur
				end
			end
		end
		if piece.armoire then
			armoire(maison, m)
		end
	end

	-- Plafond du rez-de-chaussée, plancher de l'étage.
	local haut = 1 + H
	for _, d in {
		dalleTrouee(dossier, -largeur / 2 - 1, largeur / 2 + 1, -profondeur / 2 - 1, 28, haut + 0.5, 1, rgb(62, 44, 35), M.WoodPlanks, "Plafond", TROU_ETAGE),
		dalleTrouee(dossier, -largeur / 2 - 1, largeur / 2 + 1, 28, profondeur / 2 + 1, haut + 0.5, 1, rgb(62, 44, 35), M.WoodPlanks, "Plafond", { -41.5, 13.5, 35, 55.5 }), -- ouvert au-dessus du grand salon
	} do
		for _, dalle in d do
			dalle.Color = rgb(92, 60, 42)
			texturer(dalle, Enum.NormalId.Top, "parquet", rgb(206, 128, 78), 9)
		end
	end

	-- Murs extérieurs de l'étage : manoir bleu pétrole aux boiseries crème.
	local H2, y0 = 11, haut + 1
	local sommet = y0 + H2
	local fx, fz = largeur / 2 + 0.8, profondeur / 2 + 0.8 -- faces extérieures
	dalleTrouee(dossier, -fx - 0.8, fx + 0.8, -fz - 0.8, fz + 0.8, y0 - 0.3, 0.9, BOISERIE, nil, "Corniche", { -fx + 0.6, fx - 0.6, -fz + 0.6, fz - 0.6 })
	for _, s in { -1, 1 } do
		cloison(dossier, rng, -fx, s * (fz - 0.5), fx, s * (fz - 0.5), y0, H2, s < 0 and { { 0 } } or {}, BARDAGE, nil, M.WoodPlanks)
		cloison(dossier, rng, s * (fx - 0.5), -fz, s * (fx - 0.5), fz, y0, H2, {}, BARDAGE, nil, M.WoodPlanks)
	end
	etage(maison, rng)
	DEHORS.garnir({ rgb = rgb, y = y0, meubler = function(l) meubler(maison, l) end, applique = function(...) applique(maison, ...) end, bloc = function(...) return bloc(dossier, ...) end })
	PIECES.Salon.volume(maison, rng, y0)
	cave(maison, rng, profondeur / 2)
	-- Escaliers du hall : on monte contre le mur, on descend dessous par l'arrière.
	volee(dossier, TROU_ETAGE[1], TROU_ETAGE[2], -2.5, -22, 1, y0, 18, rgb(150, 108, 78), M.WoodPlanks)
	volee(dossier, TROU_ETAGE[1], TROU_ETAGE[2], -6, -22, CAVE, 1, 15, rgb(104, 82, 70), M.WoodPlanks)
	for k = 1, 18 do -- joue pleine sous les marches, et main courante
		local z, h = -2.5 - (k - 0.5) * 19.5 / 18, k * (y0 - 1) / 18
		bloc(dossier, V(0.3, h, 19.5 / 18), V(-6.9, 1 + h / 2, z), rgb(104, 76, 55), M.WoodPlanks, "Joue")
		if k <= 14 then
			bloc(dossier, V(0.2, 3, 0.2), V(-6.9, 2.5 + h, z), BOISERIE, M.Wood, "Barreau").CanCollide = false
		end
	end
	local rampeMain = bloc(dossier, V(0.4, 0.3, math.sqrt(19.5 ^ 2 + (y0 - 1) ^ 2) * 0.82), Vector3.zero, BOISERIE, M.Wood, "Rambarde")
	rampeMain.CFrame = CFrame.lookAt(V(-6.9, 1 + (y0 - 1) * 0.41 + 3.2, -2.5 - 19.5 * 0.41), V(-6.9, y0 + 3.2, -22))
	rampeMain.CanCollide = false

	jardinArriere(maison, largeur / 2, profondeur / 2)
	-- Le manoir vu de dehors, la serre et le garage (module Hub).
	local dehors = { rgb = rgb, bloc = bloc, lumiere = lumiere, panneau = panneau, dossier = dossier, mur = BARDAGE, fx = fx, fz = fz, y0 = y0, sommet = sommet }
	function dehors.meubler(liste)
		meubler(maison, liste)
	end
	function dehors.armoire(position, nom)
		armoire(maison, position)
		maison.armoires[#maison.armoires].ProximityPrompt.ObjectText = nom
	end
	function dehors.lampe(part, portee, force, couleur)
		table.insert(maison.lampes, { part = part, lumiere = lumiere(part, portee, force, couleur), teinte = couleur })
	end
	DEHORS.manoir(dehors)
	local caches = DEHORS.annexes(dehors)

	-- La porte d'entrée : c'est par là que les ratons arrivent. Elle s'ouvre vers l'intérieur.
	local s = centre(plan.sortie) + Vector3.new(0, 0, T / 2)
	porteBattante(dossier, s, true, rng, 100).Color = rgb(150, 50, 50)
	-- Grand porche en bois sur toute la largeur de la pièce : plancher, poteaux, rambarde, toit avancé, marches.
	local profPorche = 10
	bloc(dossier, Vector3.new(T, 1, profPorche), s + Vector3.new(0, -0.5, profPorche / 2), rgb(150, 105, 70), M.WoodPlanks, "Porche")
	for k = 0, 4 do
		local x = -T / 2 + 0.6 + k * (T - 1.2) / 4
		local _ = k ~= 2 and bloc(dossier, Vector3.new(0.9, HP + 3, 0.9), s + Vector3.new(x, (HP + 3) / 2, profPorche - 0.6), BOISERIE, M.Wood, "Poteau")
	end
	for _, sx in { -1, 1 } do
		-- Rambarde de chaque côté, l'entrée reste libre au milieu.
		local longueur = T / 2 - P / 2 - 2
		local cx = sx * (P / 2 + 2 + longueur / 2)
		bloc(dossier, Vector3.new(longueur, 0.4, 0.4), s + Vector3.new(cx, 3, profPorche - 0.6), BOISERIE, M.Wood, "Rambarde")
		for b = 0, math.floor(longueur / 1.5) do
			bloc(dossier, Vector3.new(0.25, 2.6, 0.25), s + Vector3.new(cx - longueur / 2 + b * 1.5, 1.5, profPorche - 0.6), BOISERIE, M.Wood, "Barreau")
		end
	end
	local auvent = bloc(dossier, Vector3.new(T + 2, 0.6, profPorche + 0.8), Vector3.zero, COULEURS.toit, M.RoofShingles, "ToitPorche")
	auvent.CFrame = CFrame.new(s + Vector3.new(0, HP + 3.6, profPorche / 2 + 1)) * CFrame.Angles(math.rad(12), 0, 0)
	auvent.CastShadow = true
	for k = 1, 3 do
		bloc(dossier, Vector3.new(P + 2, 0.6, 1.6), s + Vector3.new(0, -0.3 - k * 0.3 + 0.3, profPorche + k * 1.6 - 0.8), rgb(130, 92, 60), M.WoodPlanks, "Marche")
	end
	-- Rocking-chair et pot de fleurs sur le porche.
	bloc(dossier, Vector3.new(2.4, 0.4, 2.4), s + Vector3.new(-9, 1.6, 4), rgb(120, 84, 56), M.Wood, "Chaise")
	bloc(dossier, Vector3.new(2.4, 3, 0.4), s + Vector3.new(-9, 3.1, 2.9), rgb(120, 84, 56), M.Wood)
	for _, dx in { -1, 1 } do
		local patin = bloc(dossier, Vector3.new(0.3, 0.3, 3.2), s + Vector3.new(-9 + dx * 1, 0.25, 4), rgb(100, 70, 46), M.Wood)
		patin.CFrame = patin.CFrame * CFrame.Angles(math.rad(8), 0, 0)
		bloc(dossier, Vector3.new(0.3, 1.4, 0.3), s + Vector3.new(-9 + dx * 1, 0.9, 4), rgb(100, 70, 46), M.Wood)
	end
	local lanterne = bloc(dossier, Vector3.new(0.8, 1.2, 0.8), s + Vector3.new(P / 2 + 1.3, HP - 1, 1.6), COULEURS.lampe, M.Neon)
	lumiere(lanterne, 18, 2, rgb(255, 190, 120))
	-- Barricadée, avant que la bande ne passe : les planches pendent encore.
	for _, d in { { -5, 3.4, 74 }, { 5.1, 3, -66 }, { 4.6, 6.6, 24 } } do
		local planche = bloc(dossier, Vector3.new(6, 0.8, 0.3), s + Vector3.new(d[1], d[2], 0.75), rgb(120, 86, 58), M.WoodPlanks, "PlancheEntree")
		planche.CFrame *= CFrame.Angles(0, 0, math.rad(d[3]))
		planche.CanCollide = false
	end
	local avertissement = panneau(dossier, Vector3.new(7, 2.4, 0.3), s + Vector3.new(0, HP + 0.8, 0.6), rgb(200, 180, 60), "DÉFENSE D'ENTRER !", 60)
	avertissement.TextColor3 = rgb(120, 20, 20)
	avertissement.Parent.Parent.Orientation = Vector3.new(0, 0, -4)

	-- Du butin à l'étage et à la cave.
	maison.ailleurs = { V(-19, y0, -38), V(19, y0, 10), V(-17, y0, 17), V(21, y0, -14), V(-10, CAVE, 8), V(20, CAVE, 4), table.unpack(caches) }

	dossier.Parent = workspace
	-- Une fois la maison posée, on cherche la place libre : trous de ratons au pied des murs pleins, paravents dans les coins vides.
	local function libre(position, taille)
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(position), taille) do
			if p.CanCollide or p.Name == "Meuble" or p.Name == "Armoire" then
				return false
			end
		end
		return true
	end
	rng:Shuffle(maison.murs)
	table.sort(maison.murs, function(p, q) -- la façade d'abord : selon le lieu, des murs du dedans tombent, et leurs trous avec
		local a, b = math.max(math.abs(p[1].X) / 41, math.abs(p[1].Z) / 55) >= 1, math.max(math.abs(q[1].X) / 41, math.abs(q[1].Z) / 55) >= 1
		return a and not b
	end)
	table.insert(maison.murs, 1, { V(-33, y0, 6), V(1, 0, 0), false, "etage" })
	table.insert(maison.murs, 3, { V(32, CAVE, 2), V(-1, 0, 0), false, "cave" })
	maison.libre = libre
	local trous, pieces = {}, {}
	for _, d in maison.murs do
		for _, dec in d[4] == "etage" and { 6, 10, 16 } or d[4] == "cave" and { 0, 9 } or { 9, -9, 0 } do
			local base = d[1] + (d[3] and V(dec, 0, 0) or V(0, 0, dec))
			-- Jamais côté escaliers, ni devant une porte, ni deux dans la même pièce.
			if #trous < 8 and not pieces[d[4]] and not (d[4] == plan.hall and d[2].X > 0.5) and (dec ~= 0 or d[4] == "cave") and libre(base + d[2] * 3 + V(0, 2.6, 0), V(3.4, 4, 3.4)) then
				pieces[d[4]] = true
				table.insert(trous, { trouRaton(maison, base, d[2]), CFrame.lookAlong(base + d[2] * 3 + V(0, 3.2, 0), d[2]) })
			end
		end
	end
	maison.trous = trous -- { trou, sortie } : l'agencement d'un lieu peut en abattre (Salon)
	for k = 1, #trous - #trous % 2 do
		trous[k][1]:SetAttribute("Sortie", trous[k + (k % 2 == 1 and 1 or -1)][2])
	end
	local coins, recoins = {}, 0
	for i = 1, C * R do
		for _, s in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
			if not (i == id(1, R) and s[1] > 0 or i == plan.sortie) then -- pas de coin là où le salon s'ouvre
				table.insert(coins, { centre(i) + V(s[1] * 10.8, 0, s[2] * 10.8), s })
			end
		end
	end
	rng:Shuffle(coins)
	table.insert(coins, 1, { V(29, CAVE, -3), { 1, -1 } })
	table.insert(coins, 1, { V(-29.8, y0, -31.2), { -1, 1 } })
	for _, c in coins do
		if recoins < 6 and libre(c[1] + V(0, 3.4, 0), V(4, 5, 4)) then
			recoin(maison, c[1], c[2])
			recoins += 1
		end
	end
	return maison
end

---------------------------------------------------------------- Décor fixe : jardin, clôture, hub

local decor = Instance.new("Folder")
decor.Name = "Decor"

local function poserDecor(nom, cf, taille, parent)
	local modele = MODELES:FindFirstChild(nom)
	if not modele then
		warn("Modèle de décor introuvable : " .. nom)
		return
	end
	local copie = modele:Clone()
	copie:ScaleTo(copie:GetScale() * (taille or 1))
	copie:PivotTo(cf)
	copie.Parent = parent or decor
	return copie
end
local function arbre(position, taille)
	local n = math.floor(math.abs(position.X * 7 + position.Z * 3))
	poserDecor(n % 4 == 0 and "Sapin" or n % 2 == 0 and "ArbreMort" or "ArbreMort2", CFrame.new(position - V(0, 0.4, 0)) * CFrame.Angles(0, n, 0), taille * (0.85 + n % 5 * 0.08))
end

-- Jardin autour de la maison : clôture blanche, ouverte au nord (vers le hub) et au sud (la fuite).
do
	local gx, gz = C * T / 2 + 24, R * T / 2 + 16
	local function cloture(depart, arrivee)
		local dir = arrivee - depart
		local n = math.floor(dir.Magnitude / 6)
		for k = 0, n do
			bloc(decor, Vector3.new(0.6, 3.2, 0.6), depart + dir * (k / n) + Vector3.new(0, 1.6, 0), COULEURS.blanc, nil, "Piquet")
		end
		for _, y in { 1.2, 2.4 } do
			local rail = bloc(decor, Vector3.new(0.3, 0.4, dir.Magnitude), Vector3.zero, COULEURS.blanc, nil, "Rail")
			rail.CFrame = CFrame.lookAt(depart + dir / 2 + Vector3.new(0, y, 0), arrivee + Vector3.new(0, y, 0))
		end
	end
	cloture(Vector3.new(-gx, 0, -gz), Vector3.new(-gx, 0, gz))
	cloture(Vector3.new(gx, 0, -gz), Vector3.new(gx, 0, gz))
	for _, pos in { Vector3.new(-gx + 6, 0, -gz + 6), Vector3.new(gx - 6, 0, -gz + 6), Vector3.new(-gx + 6, 0, gz - 4), Vector3.new(gx - 6, 0, gz - 4), Vector3.new(-gx + 5, 0, 0), Vector3.new(gx - 5, 0, 0) } do
		arbre(pos, 1.1)
	end
	-- Allée en pas japonais : dalles irrégulières posées sur la terre battue.
	do
		local longueur, z0 = 5.6, R * T / 2 + 15.5
		local rngAllee = Random.new(3)
		for k = 0, math.floor(longueur / 2.8) do
			local dalle = bloc(decor, Vector3.new(rngAllee:NextNumber(3.6, 4.6), 0.4, rngAllee:NextNumber(2, 2.5)), Vector3.zero, rgb(112, 106, 100):Lerp(rgb(140, 130, 118), rngAllee:NextNumber()), M.Slate, "Allee")
			dalle.CFrame = CFrame.new(rngAllee:NextNumber(-0.6, 0.6), 0.35, z0 + k * 2.8) * CFrame.Angles(0, rngAllee:NextNumber(-0.2, 0.2), 0)
		end
	end

	-- Jardin d'un propriétaire un peu paranoïaque : chaque coin raconte quelque chose.
	local mx, mz = C * T / 2, R * T / 2
	local function ici(x, y, z)
		return Vector3.new(x, y, z)
	end
	-- Boîte aux lettres penchée près de l'entrée du jardin.
	local poteauBoite = bloc(decor, Vector3.new(0.5, 4, 0.5), ici(10, 2, gz - 2), COULEURS.bois, M.Wood, "BoiteAuxLettres")
	poteauBoite.Orientation = Vector3.new(0, 0, 8)
	bloc(decor, Vector3.new(1.4, 1.4, 2.4), ici(10.3, 4.4, gz - 2), rgb(60, 90, 160), M.Metal).Orientation = Vector3.new(0, 0, 8)
	bloc(decor, Vector3.new(0.2, 1, 0.6), ici(11.1, 5.2, gz - 2.6), rgb(220, 50, 50))
	DEHORS.rue({ rgb = rgb, bloc = function(...) return bloc(decor, ...) end, lumiere = lumiere, mx = mx, mz = mz, gx = gx, gz = gz }) -- haies, voiture, massifs, portail
	-- Cabane de jardin cadenassée, côté ouest.
	local cx, cz = -mx - 8, 14
	bloc(decor, Vector3.new(9, 8, 9), ici(cx, 4, cz), rgb(110, 130, 90), M.WoodPlanks, "Cabane")
	for _, s in { -1, 1 } do
		local toitCabane = bloc(decor, Vector3.new(10, 0.6, 6.6), ici(cx, 9.2, cz + s * 2.4), rgb(80, 60, 50), M.Slate)
		toitCabane.Orientation = Vector3.new(s * 30, 0, 0)
	end
	bloc(decor, Vector3.new(0.3, 6, 3.6), ici(cx + 4.6, 3, cz), rgb(90, 70, 50), M.Wood)
	bloc(decor, Vector3.new(0.4, 1, 0.7), ici(cx + 4.9, 3.4, cz + 1), COULEURS.or_, M.Metal, "Cadenas")
	local chaine = bloc(decor, Vector3.new(0.2, 0.3, 4), ici(cx + 4.85, 3.6, cz), rgb(150, 150, 155), M.Metal)
	chaine.Orientation = Vector3.new(14, 0, 0)
	-- Poubelles renversées, barbecue, nains de jardin qui regardent la maison.
	bloc(decor, Vector3.new(2.4, 3.6, 2.4), ici(mx + 6, 1.8, -20), rgb(70, 90, 70), M.Metal, "Poubelle", Cy).Orientation = Vector3.new(0, 0, 90)
	local renversee = bloc(decor, Vector3.new(3.6, 2.4, 2.4), ici(mx + 9, 1.2, -16.5), rgb(70, 90, 70), M.Metal, "Poubelle", Cy)
	renversee.Orientation = Vector3.new(0, 30, 0)
	bloc(decor, Vector3.new(1.4, 0.4, 1), ici(mx + 11.5, 0.2, -15), rgb(230, 230, 230), nil, "Dechet")
	bloc(decor, Vector3.new(3, 0.4, 2), ici(-mx - 6, 3, -12), COULEURS.noir, M.Metal, "Barbecue")
	bloc(decor, Vector3.new(0.3, 3, 0.3), ici(-mx - 6, 1.5, -12), COULEURS.noir, M.Metal)
	local braises = bloc(decor, Vector3.new(2.6, 0.2, 1.6), ici(-mx - 6, 3.3, -12), rgb(255, 90, 30), M.Neon, "Braises")
	lumiere(braises, 8, 1, rgb(255, 110, 40))
	for k, pos in { ici(-19, 0, mz + 7), ici(19, 0, mz + 7), ici(-mx - 4, 0, -20) } do
		bloc(decor, Vector3.new(1.2, 1.6, 1.2), pos + Vector3.new(0, 0.8, 0), TOILES[k], nil, "Nain", Cy).Orientation = Vector3.new(0, 0, 90)
		bloc(decor, Vector3.new(1, 1, 1), pos + Vector3.new(0, 2, 0), rgb(240, 200, 170), nil, nil, Bo)
		local bonnet = Instance.new("WedgePart")
		bonnet.Anchored = true
		bonnet.Size = Vector3.new(1, 1.4, 1)
		bonnet.Position = pos + Vector3.new(0, 3, 0)
		bonnet.Color = rgb(200, 40, 40)
		bonnet.Parent = decor
	end
	-- Portail en pierre avec l'enseigne du jeu : on la lit depuis la place.
	for _, sx in { -1, 1 } do
		bloc(decor, Vector3.new(3, 11, 3), ici(sx * 9.6, 5.5, gz), rgb(104, 94, 104), M.Cobblestone, "Pilier")
		bloc(decor, Vector3.new(3.8, 0.8, 3.8), ici(sx * 9.6, 11.3, gz), rgb(190, 184, 176), M.Concrete, "Pilier")
		lumiere(bloc(decor, Vector3.one * 1.6, ici(sx * 9.6, 12.5, gz), COULEURS.lampe, M.Neon, "Boule", Bo), 14, 1, COULEURS.lampe)
	end
	local enseigne = panneau(decor, Vector3.new(17, 4, 0.6), ici(0, 11, gz + 0.4), rgb(116, 40, 40), "DON'T WAKE THE DEER", 90)
	enseigne.TextColor3 = rgb(255, 236, 200)
	enseigne.Parent.Parent.Orientation = Vector3.new(0, 0, -2)
	-- La rue passe entre le jardin et la place : haies, trottoirs, chaussée, marquage et réverbères.
	local zRue = gz + 16
	bloc(decor, Vector3.new(400, 0.5, 14), ici(0, 0.1, zRue), rgb(70, 70, 78), M.Asphalt, "Rue")
	for _, s in { -1, 1 } do
		bloc(decor, Vector3.new(400, 0.8, 4), ici(0, 0.15, zRue + s * 9), rgb(176, 172, 166), M.Concrete, "Trottoir")
	end
	for x = -190, 190, 12 do
		bloc(decor, Vector3.new(6, 0.1, 0.6), ici(x, 0.38, zRue), rgb(236, 226, 190), nil, "Marquage").CastShadow = false
	end
	for _, x in { -70, -26, 26, 70 } do
		bloc(decor, Vector3.new(0.6, 14, 0.6), ici(x, 7, zRue - 9), rgb(50, 54, 62), M.Metal, "Reverbere")
		bloc(decor, Vector3.new(0.4, 0.4, 4), ici(x, 14, zRue - 7.2), rgb(50, 54, 62), M.Metal, "Reverbere")
		lumiere(bloc(decor, Vector3.new(1, 0.5, 1.6), ici(x, 13.7, zRue - 5.6), COULEURS.lampe, M.Neon, "Reverbere"), 20, 1, COULEURS.lampe)
	end
	-- Rideau d'arbres autour du terrain : cache le bord du monde.
	local rngArbres = Random.new(5)
	for x = -150, 150, 25 do
		if x ~= 0 then -- la route du convoi passe au milieu
			arbre(ici(x + (math.abs(x) == 25 and x * 0.4 or 0) + rngArbres:NextNumber(-6, 6), 0, -gz - 58 + rngArbres:NextNumber(-8, 4)), rngArbres:NextNumber(1.3, 2))
		end
		arbre(ici(x + rngArbres:NextNumber(-6, 6), 0, HUB.Z + 98 + rngArbres:NextNumber(-4, 8)), rngArbres:NextNumber(1.3, 2))
	end
	for z = -60, 60, 24 do
		for _, sx in { -1, 1 } do
			arbre(ici(sx * (gx + 24 + rngArbres:NextNumber(-6, 6)), 0, z), rngArbres:NextNumber(1.2, 1.8))
		end
	end
end

CONFIG.agrandir(decor) -- la rue et le jardin suivent la maison
decor.Parent = workspace

-- Musique d'ambiance en boucle, entendue partout.
local musique = Instance.new("Sound")
musique.Name = "MusiqueAmbiance"
musique.SoundId = "rbxassetid://" .. SONS.musique
musique.Looped = true
musique.Volume = 0.3
musique.Parent = workspace
musique:Play()

local apparition = workspace:FindFirstChildOfClass("SpawnLocation")
if apparition then
	apparition.CFrame = LOBBY - Vector3.new(0, 3.4, 0)
	apparition.Transparency = 1
	apparition.Duration = 0 -- pas de bouclier Roblox : son nuage de points cachait tout à l'arrivée
	apparition.CanCollide = false
	local decal = apparition:FindFirstChildOfClass("Decal")
	if decal then
		decal:Destroy()
	end
end
-- Sol : vrai terrain d'herbe (avec brins si Terrain.Decoration est activé) au lieu de la plaque plate.
-- En tâche à part : le reste du script (arrivée des joueurs) ne doit pas attendre le terrain.
local function creuserCave(terrain) -- à chaque lancement : la place enregistrée garde un sol plein
	for _, x in { CONFIG.large(Vector3.new(-54, 0, 0)).X, CONFIG.large(Vector3.new(54, 0, 0)).X } do -- terre battue sous la serre et le garage : les brins d'herbe traverseraient le sol
		terrain:FillBlock(CFrame.new(x, -4, CONFIG.large(Vector3.new(0, 0, -42)).Z), Vector3.new(22, 4, 46), Enum.Material.Ground)
	end
	for _, d in { { -28, 36, -32, 24 }, { -8, 8, -74, -32 } } do
		local p, q = CONFIG.large(Vector3.new(d[1], 0, d[3])), CONFIG.large(Vector3.new(d[2], 0, d[4]))
		d = { p.X, q.X, p.Z, q.Z }
		terrain:FillBlock(CFrame.new((d[1] + d[2]) / 2, -6, (d[3] + d[4]) / 2), Vector3.new(d[2] - d[1], 20, d[4] - d[3]), Enum.Material.Air)
	end
	for c = -1, 1 do -- un col taillé en V dans la colline, pour la route du convoi
		terrain:FillBlock(CFrame.new(c * 33, 45, -273) * CFrame.Angles(0, 0, math.rad(-c * 40)), Vector3.new(34, 90, 160), Enum.Material.Air)
	end
end
local TERRAIN_VERSION = 9 -- à augmenter si on change le terrain : il sera refait au lancement
task.spawn(function()
	local terrain = workspace.Terrain
	for nom, couleur in { Grass = rgb(52, 62, 42), LeafyGrass = rgb(58, 58, 40), Ground = rgb(74, 62, 50), Mud = rgb(44, 36, 30) } do
		terrain:SetMaterialColor(Enum.Material[nom], couleur)
	end
	if workspace:GetAttribute("TerrainVersion") == TERRAIN_VERSION then
		creuserCave(terrain)
		return -- déjà enregistré dans la place : démarrage bien plus rapide
	end
	terrain:Clear()
	-- Rempli par carrés de 100 studs avec une pause entre chacun : d'un seul bloc, cela gèle le serveur.
	for x = -200, 100, 100 do
		for z = -310, 190, 100 do
			terrain:FillBlock(CFrame.new(x + 50, -4, z + 50), Vector3.new(100, 4, 100), Enum.Material.Grass)
			task.wait()
		end
	end
	-- Terre battue (sans brins d'herbe) sous la maison, la place et l'allée, pour que rien ne traverse les sols.
	terrain:FillBlock(CFrame.new(0, -4, 0), Vector3.new(C * T + 72, 4, R * T + 8), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(0, -4, -98), Vector3.new(C * T + 72, 4, 92), Enum.Material.Ground)
	terrain:FillBlock(CFrame.new(0, -4, 70), Vector3.new(12, 4, 28), Enum.Material.Ground)
	for x = -150, 150, 100 do
		terrain:FillBlock(CFrame.new(x, -4, 88), Vector3.new(100, 4, 24), Enum.Material.Ground) -- sous la rue
	end
	terrain:FillBlock(CFrame.new(0, -4, HUB.Z + 21), Vector3.new(118, 4, 130), Enum.Material.Mud) -- sous le hall
	terrain:FillBlock(CFrame.new(C * T / 2 + 18.3, -4, 62), Vector3.new(12, 4, 40), Enum.Material.Pavement) -- allée du garage
	-- Collines tout autour : on ne voit plus le bord du monde.
	for k = 0, 17 do
		local a = math.rad(k * 20)
		terrain:FillBall(Vector3.new(math.cos(a) * 255, -38, 20 + math.sin(a) * 272), 64 + k % 3 * 8, Enum.Material.Grass)
		task.wait()
	end
	-- Plaques de terre et de cailloux au hasard dans le jardin : le gazon d'un propriétaire négligent.
	local rng = Random.new(7)
	for _ = 1, 40 do
		local x, z = rng:NextNumber(-110, 110), rng:NextNumber(-70, 66)
		local dansMaison = math.abs(x) < C * T / 2 + 38 and z > -R * T / 2 - 90 and z < R * T / 2 + 6
		if not dansMaison then
			local matiere = rng:NextNumber() < 0.7 and Enum.Material.LeafyGrass or Enum.Material.Mud
			local r = rng:NextNumber(4, 9)
			terrain:FillBlock(CFrame.new(x, -4, z) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Vector3.new(r * 2, 4, r * 1.4), matiere) -- même hauteur que le sol : pas de bosse
		end
	end
	pcall(function()
		terrain.GrassLength = 0.1 -- herbe courte : les clôtures et l'allée restent visibles
	end)
	local sol = workspace:FindFirstChild("Baseplate")
	if sol then
		sol.Transparency = 1
		sol.CanCollide = false
		sol.Position = Vector3.new(0, -40, 0) -- hors de vue (le terrain porte les joueurs)
	end
	workspace:SetAttribute("TerrainVersion", TERRAIN_VERSION)
	creuserCave(terrain)
end)

-- Nuit bleue dehors, pénombre chaude dedans. Mode réaliste : chaque lampe projette de vraies ombres et se reflète sur le métal et le parquet.
Lighting.GlobalShadows, Lighting.ShadowSoftness = true, 0.4
Lighting.ClockTime = 0.4
Lighting.GeographicLatitude = 62 -- soleil face à la façade
Lighting.Brightness = LUMINOSITE
Lighting.Ambient = rgb(36, 39, 54) -- le hall ; chaque lieu a la sienne (Ambiances)
Lighting.ExposureCompensation = -0.25
Lighting.OutdoorAmbient = rgb(62, 60, 96)
Lighting.EnvironmentDiffuseScale = 0.35
Lighting.EnvironmentSpecularScale = 0.6
local function effet(classe)
	local e = Lighting:FindFirstChildOfClass(classe) or Instance.new(classe)
	e.Parent = Lighting
	return e
end
local atmo = effet("Atmosphere")
atmo.Density = 0.34
atmo.Offset = 0.15
atmo.Color = rgb(50, 44, 108) -- nuit bleue tirant sur le violet
local ciel = effet("Sky")
ciel.MoonAngularSize, ciel.SunAngularSize = 0, 0 -- la lune du décor est posée à la main (Hub)
atmo.Decay = rgb(58, 38, 88)
atmo.Glare = 0
atmo.Haze = 1.7
local bloom = effet("BloomEffect")
bloom.Intensity = 0.32
bloom.Size = 30
bloom.Threshold = 1.9
local cc = effet("ColorCorrectionEffect")
cc.Contrast = 0.08
cc.Saturation = 0.04
cc.TintColor = rgb(255, 247, 236)
local flou = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")
if flou then
	flou.Enabled = false -- coûteux et gênant pour repérer les objets
end

---------------------------------------------------------------- État partagé avec les deux HUD

-- Effets joués par les scripts clients : annonce du rôle, silhouette, secousse, alarme, bilan…
-- Le cerf joué par l'ordinateur n'a pas d'écran : ce qu'on lui envoie va à ses oreilles (Partie.piloter).
local effetClient = { evenement = Instance.new("RemoteEvent") }
effetClient.evenement.Name = "Effet"
function effetClient:FireClient(joueur, ...)
	if type(joueur) == "table" then
		joueur.entendre(...)
	else
		self.evenement:FireClient(joueur, ...)
	end
end
function effetClient:FireAllClients(...)
	self.evenement:FireAllClients(...)
end

local tableau = Instance.new("Configuration") -- Statut, Reste, Alarme, Argent, Libres, File…
tableau.Name = "PartieEnCours"
tableau.Parent = game:GetService("ReplicatedStorage")

local SANG, OCRE, MOUSSE = rgb(224, 24, 44), rgb(255, 190, 90), rgb(92, 220, 96)
local function annoncer(texte)
	tableau:SetAttribute("Statut", texte)
end
local function direRole(joueur, texte)
	joueur:SetAttribute("Consigne", texte ~= "" and texte or nil)
end
local function alerte(joueurs, texte, couleur, duree)
	for _, j in joueurs do
		if j.Parent then
			effetClient:FireClient(j, "alerte", texte, couleur or OCRE, duree or 3)
		end
	end
end

-- Mesure de la conversion (tableau de bord Creator Hub) : où les nouveaux joueurs décrochent, d'où viennent et partent les pièces.
local AnalyticsService = game:GetService("AnalyticsService")
local function etape(joueur, n, nom)
	local e = etat[joueur]
	if e and n > e.etape then
		e.etape = n
		pcall(AnalyticsService.LogOnboardingFunnelStepEvent, AnalyticsService, joueur, n, nom)
	end
end
local function flux(joueur, montant, genre, article)
	local sens = montant > 0 and Enum.AnalyticsEconomyFlowType.Source or Enum.AnalyticsEconomyFlowType.Sink
	pcall(AnalyticsService.LogEconomyEvent, AnalyticsService, joueur, sens, "Pieces", math.abs(montant), etat[joueur].pieces.Value, genre.Name, article)
end

local function gagner(joueur, n, raison)
	local e = etat[joueur]
	if e and e.pieces then -- le cerf joué par l'ordinateur n'a pas de fiche
		if raison == "butin" then
			e.total.Value += n -- classement : ce qui a vraiment été volé
		end
		Economie.quete(joueur, raison, raison == "butin" and n or 1)
		n = math.round(n * Partie.prime(joueur, raison) * (e.passes.vip and 2 or 1))
		e.pieces.Value += n
		if manche then
			manche.gains[joueur] = (manche.gains[joueur] or 0) + n
		end
		flux(joueur, n, Enum.AnalyticsEconomyTransactionType.Gameplay, raison)
	end
end

---------------------------------------------------------------- Objets

-- Fouiller fait un peu de bruit, mais on y trouve toujours quelque chose : un plan qui montre le butin le plus proche à travers les murs, à manger (un cœur), des pièces.
local function preparerTiroirs(maison, rng)
	local l = maison.tiroirs
	rng:Shuffle(l)
	for k, tiroir in l do
		local contenu = ({ "plan", "pieces", "coeur" })[k % 3 + 1]
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText = tiroir.nom
		prompt.ActionText = "Fouiller"
		prompt.HoldDuration = 0.8
		prompt.MaxActivationDistance = 7
		prompt.RequiresLineOfSight = false
		prompt.Parent = tiroir.boite
		tiroir.boite.Name = "Tiroir"
		brancher(prompt, function(joueur)
			if not (manche and manche.intrus[joueur] == "actif") or etat[joueur].cache then
				return
			end
			prompt.Enabled = false
			jouerSon("tiroir", tiroir.boite.Position, 0.6)
			bruit(joueur, CONFIG.PorteeBruit.tiroir)
			local e, proche, distance = etat[joueur], nil, math.huge
			for _, q in contenu == "plan" and manche.butins or {} do
				local d = q.objet and not q.faux and q.v >= CONFIG.Pieces.grosse and (q.p - tiroir.boite.Position).Magnitude or math.huge
				if d < distance then
					proche, distance = q.objet, d
				end
			end
			if contenu == "coeur" and e.vie < CONFIG.Vies then
				e.vie, e.endurance = e.vie + 1, 100
				joueur:SetAttribute("Vie", e.vie)
				Economie.quete(joueur, "tiroir", 1)
				alerte({ joueur }, "Un reste de pizza : une blessure en moins", OCRE, 2)
			elseif proche then
				effetClient:FireClient(joueur, "reperage", { proche })
				Economie.quete(joueur, "tiroir", 1)
				alerte({ joueur }, "Un plan ! La grosse pièce la plus proche se voit à travers les murs", OCRE, 2.5)
			else
				gagner(joueur, CONFIG.PiecesTiroir, "tiroir")
				alerte({ joueur }, "+" .. CONFIG.PiecesTiroir .. " pièces au fond du tiroir", OCRE, 1.5)
			end
		end)
	end
end

---------------------------------------------------------------- Objets à lancer (dessinés dans Hub)

local PROJECTILES = DEHORS.PROJECTILES
for nom, def in PROJECTILES do
	local m = Instance.new("Model")
	m.Name = nom
	for k, d in ipairs(def) do
		local p = creerPart({ Name = nom, Size = d[1], CFrame = CFrame.new(d[2]) * (d[6] or CFrame.identity), Color = d[3], Material = d[4], Shape = d[5] or B }, m)
		if d[5] == Bo then
			Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
			p.Shape, p.Size = B, d[1]
		end
		if k == 1 then
			m.PrimaryPart = p
		end
	end
	m.Parent = MODELES
end

local function creerProjectile(nom, cf, maison)
	local m = MODELES[nom]:Clone()
	local base = m.PrimaryPart
	for _, p in m:GetChildren() do
		if p ~= base then
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = base, p, p
			p.Massless, p.CanCollide, p.Anchored = true, false, false
		end
	end
	m.Name = "Projectile"
	m:PivotTo(cf)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText, prompt.ActionText = nom == "Reveil" and "Réveil" or nom, "Prendre"
	prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 6.5, false
	prompt.Parent = base
	brancher(prompt, function(joueur)
		if not (manche and manche.intrus[joueur] == "actif") or etat[joueur].cache then
			return
		elseif joueur:GetAttribute("Projectile") then
			alerte({ joueur }, "Lance d'abord ce que tu tiens (clic)", nil, 1.5)
			return
		end
		joueur:SetAttribute("Projectile", nom)
		actions[prompt] = nil
		m:Destroy()
	end)
	m.Parent = maison.dossier
	return m, base, prompt
end

---------------------------------------------------------------- Horreur-comédie : déguisements, ambiance, pièges

local function tousLesJoueurs()
	local liste = {}
	for j in etat do
		table.insert(liste, j)
	end
	return liste
end

-- Soude un accessoire décoratif sur le premier membre trouvé (noms R15 puis R6).
local function accrocher(perso, noms, props, decalage, nomDossier)
	local membre
	for _, n in noms do
		membre = membre or perso:FindFirstChild(n)
	end
	if not membre then
		return nil
	end
	nomDossier = nomDossier or "Deguisement"
	local dossier = perso:FindFirstChild(nomDossier)
	if not dossier then
		dossier = Instance.new("Folder")
		dossier.Name = nomDossier
		dossier.Parent = perso
	end
	props.Anchored = false
	props.CanCollide = false
	props.Massless = true
	local p = creerPart(props, nil)
	p.CanQuery = false
	p.CanTouch = false
	p.CFrame = membre.CFrame * decalage
	local w = Instance.new("WeldConstraint")
	w.Part0 = membre
	w.Part1 = p
	w.Parent = p
	p.Parent = dossier
	return p
end

local TETE, TORSE, BASSIN, MAIN = { "Head" }, { "UpperTorso", "Torso" }, { "LowerTorso", "Torso" }, { "RightHand", "Right Arm" }

-- Un corps cubique par classe (ServerStorage.Modeles, fabriqués par modeles/bandits.luau).
-- Soude une copie d'un modèle de ServerStorage.Modeles sur un membre ; sa taille suit celle du personnage.
local function accrocherModele(perso, nomMembre, nom, decalage, facteur)
	local membre, modele = perso:FindFirstChild(nomMembre), MODELES:FindFirstChild(nom)
	if not (membre and modele) then
		return nil
	end
	local copie = modele:Clone()
	copie:ScaleTo(copie:GetScale() * (facteur or 1))
	copie:PivotTo(membre.CFrame * decalage)
	for _, p in copie:GetChildren() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = membre, p, p
		end
	end
	copie.Parent = perso:FindFirstChild("Accessoires")
	return copie
end
-- Arme, lampe et skin : posés sur un corps sur mesure (joueur, statue ou portrait).
local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
local BLANC = Color3.new(1, 1, 1)
local function decorer(perso, role, equipe, enJeu)
	local dossier = Instance.new("Folder")
	dossier.Name = "Accessoires"
	dossier.Parent = perso
	local function poser(membre, props, decalage)
		return accrocher(perso, membre, props, decalage, "Accessoires")
	end
	Catalogue.vetir(perso, role, equipe, accrocher, enJeu)
	if role == "proprio" then
		if equipe.arme == "poele" and not Catalogue.Sculptures.armes then
			local prise = CFrame.new(0, -0.2, -0.6)
			poser(MAIN, { Name = "Skin", Size = Vector3.new(0.25, 2.2, 2.2), Color = rgb(34, 32, 34), Material = M.CorrodedMetal, Shape = Cy }, prise * CFrame.new(0, 0, -1.6) * CFrame.Angles(0, 0, math.rad(90)))
			poser(MAIN, { Name = "Skin", Size = Vector3.new(0.3, 0.3, 1.4), Color = COULEURS.bois, Material = M.Wood }, prise)
		else
			Catalogue.armer(perso, accrocherModele(perso, "RightHand", "Hache", CFrame.new(perso:GetAttribute("Paume") or Vector3.new(0, 0.43, 0)) * CFrame.new(0, -0.58, -0.9) * CFrame.Angles(math.rad(-90), 0, 0) * CFrame.Angles(0, math.rad(-90), 0), 1.05), equipe.arme) -- le tranchant vers le bas
		end
	end
end

-- Retouches des corps au lancement : matières, cou du cerf, et plus rien qui tremble.
local function retoucher(corps)
	local cerf = corps.Name == "CorpsChasseur"
	for _, p in corps:GetDescendants() do
		if p:IsA("BallSocketConstraint") then
			p.Enabled = false -- rotules du corps mou : vivantes, elles luttent contre l'animation (corpsMou les rallume)
		elseif p:IsA("AnimationConstraint") then
			p.IsKinematic = true -- sinon c'est la physique du serveur qui tient les membres, et les poses jouées ici ne s'y voient pas : il glisse, raide, en se balançant
		elseif p:IsA("BasePart") and p.Material == M.SmoothPlastic then
			local lien = p:FindFirstChildOfClass("WeldConstraint")
			local membre = lien and lien.Part0 and lien.Part0.Name or p.Name
			local rouge = math.round(p.Color.R * 255)
			if corps.Name == "CorpsBrain" and membre == "RightHand" and p.Parent ~= corps and (rouge == 244 or rouge == 150) then
				p:Destroy() -- le plan que tenait le Cerveau : on aurait dit une carte
				continue
			end
			if p.Parent == corps then
				p.Material = (membre:find("Foot") or cerf and membre:find("Hand")) and M.Leather or cerf and M.Fabric or M.Carpet
			elseif membre ~= "RightHand" and p.Size.Magnitude > 0.9 then
				p.Material = (p:GetAttribute("Pelage") or membre == "Head") and M.Carpet or M.Fabric
			end
			-- Deux faces au même niveau scintillent : bandes de la chemise et anneaux de la queue rentrent un peu.
			if cerf and rouge == 54 then
				p.Size *= V(1, 0.97, 1)
			elseif not cerf and membre == "LowerTorso" and p.Parent ~= corps and not p:GetAttribute("Pelage") then
				p.Size *= V(0.93, 0.93, 1)
			end
		end
	end
	if not cerf then
		return
	end
	-- Le cou d'origine était deux fois plus fin que le torse, avec un collier piqué sur les épaules : encolure épaisse à la place.
	local torse, tete, pelage = corps.UpperTorso, corps.Head, rgb(92, 58, 42)
	for _, p in corps.Details:GetChildren() do
		local lien = p:FindFirstChildOfClass("WeldConstraint")
		if p.Name == "Neck2" or p.Name == "Part" and lien and lien.Part0 == torse and p:GetAttribute("Pelage") then
			p:Destroy()
		end
	end
	-- { membre, taille, position depuis le centre du torse, inclinaison, poil clair } : le bas suit le torse, le haut suit la tête.
	for _, c in {
		{ torse, V(2, 0.5, 1.3), V(0, 1.12, 0.02), 0 }, { torse, V(1.62, 0.6, 1.24), V(0, 1.4, 0), 0 },
		{ tete, V(1.42, 0.95, 1.16), V(0, 1.78, 0), -8 }, { tete, V(1.26, 0.9, 1.08), V(0, 2.25, 0.02), -8 },
		{ torse, V(0.95, 0.75, 0.3), V(0, 1, -0.66), 10, true }, { torse, V(0.5, 0.5, 0.28), V(0, 0.55, -0.68), 6, true },
		{ tete, V(0.8, 1, 0.24), V(0, 1.72, -0.58), -4, true },
		{ torse, V(0.5, 0.7, 0.34), V(-0.72, 1.14, -0.5), 12 }, { torse, V(0.5, 0.7, 0.34), V(0.72, 1.14, -0.5), 12 },
		{ torse, V(0.55, 0.6, 0.45), V(0, 1.42, 0.62), -24 }, { tete, V(0.42, 0.62, 0.4), V(0, 1.98, 0.58), -24 }, { tete, V(0.32, 0.5, 0.34), V(0, 2.42, 0.56), -24 },
	} do
		local p = accrocher(corps, { c[1].Name }, { Name = "Cou", Size = c[2], Color = c[5] and pelage:Lerp(BLANC, 0.16) or pelage, Material = M.Carpet },
			c[1].CFrame:Inverse() * torse.CFrame * CFrame.new(c[3]) * CFrame.Angles(math.rad(c[4]), 0, 0), "Details")
		p:SetAttribute("Pelage", c[5] and 0.16 or 0)
	end
	-- Les bois d'origine se perdaient dans l'ombre : une vraie ramure d'os, en branches épaisses qui s'affinent et pâlissent vers les pointes.
	for _, p in corps.Details:GetChildren() do
		if p.Name == "Bois" then
			p:Destroy()
		end
	end
	local base, pointe = rgb(120, 92, 66), rgb(226, 210, 178)
	-- { départ, arrivée, épaisseur, teinte (0 = base, 1 = pointe) }, côté droit, depuis le centre de la tête : un merrain et cinq andouillers.
	for _, b in {
		{ V(0.34, 1.05, 0.05), V(0.95, 1.75, 0.3), 0.46, 0 }, { V(0.95, 1.75, 0.3), V(1.75, 2.35, 0.35), 0.4, 0.3 }, { V(1.75, 2.35, 0.35), V(2.2, 3.2, 0.1), 0.34, 0.6 }, { V(2.2, 3.2, 0.1), V(2, 4.05, -0.3), 0.24, 1 },
		{ V(0.72, 1.45, 0.2), V(0.8, 1.85, -0.75), 0.26, 0.6 }, { V(0.8, 1.85, -0.75), V(0.74, 2.4, -1.1), 0.18, 1 },
		{ V(1.2, 1.95, 0.32), V(1.05, 2.95, 0.05), 0.27, 0.7 }, { V(1.05, 2.95, 0.05), V(1.12, 3.5, -0.25), 0.18, 1 },
		{ V(1.75, 2.35, 0.35), V(2.6, 2.6, 0.05), 0.26, 0.8 }, { V(2.6, 2.6, 0.05), V(2.95, 3.1, -0.2), 0.17, 1 },
		{ V(2.1, 2.95, 0.15), V(2.65, 3.75, 0.3), 0.2, 1 },
	} do
		for _, cote in { -1, 1 } do
			local miroir = V(cote, 1, 1)
			local de, vers = b[1] * miroir, b[2] * miroir
			accrocher(corps, { "Head" }, { Name = "Bois", Size = V(b[3], b[3], (vers - de).Magnitude + b[3] * 0.6), Color = base:Lerp(pointe, b[4]), Material = M.Limestone },
				CFrame.lookAt((de + vers) / 2, vers), "Details")
		end
	end
	-- Le regard : les yeux du modèle, une fente enfoncée dans la tête, ne se voyaient pas. Orbites creuses, sourcils froncés, deux braises.
	local lueur = corps.Details.Eyes.PointLight
	lueur.Range, lueur.Brightness = 6, 0.6 -- juste son museau : une lueur forte noyait les yeux dans le rouge
	for _, o in {
		{ "Orbite", V(0.58, 0.56, 0.5), V(0.42, 0.86, -0.62), 0, rgb(8, 5, 7), M.Fabric },
		{ "Eyes", V(0.42, 0.24, 0.34), V(0.46, 0.84, -0.78), 18, rgb(255, 26, 34), M.Neon },
		{ "Sourcil", V(0.72, 0.22, 0.6), V(0.38, 1.16, -0.68), 20, rgb(48, 30, 25), M.Carpet },
	} do
		for _, cote in { -1, 1 } do
			accrocher(corps, { "Head" }, { Name = o[1], Size = o[2], Color = o[5], Material = o[6] }, CFrame.new(o[3] * V(cote, 1, 1)) * CFrame.Angles(0, 0, math.rad(o[4] * cote)), "Details")
		end
	end
end
retoucher(MODELES.CorpsChasseur)
DEHORS.pelage(MODELES.CorpsChasseur, true, accrocher)
DEHORS.survivants.batir(MODELES)

-- Un corps sur mesure prêt à porter. Le script client joue ses animations.
local function creerCorps(role, numero, equipe, enJeu, chasseur, joueur) -- `joueur` : pour lui donner la tête de son avatar
	local source = MODELES:FindFirstChild(role == "proprio" and "CorpsChasseur" or "Corps" .. numero)
	if not source then
		warn("Corps introuvable : " .. role .. " " .. tostring(numero))
		return nil
	end
	local corps = source:Clone()
	corps.Name = "Corps"
	corps:SetAttribute("Role", role)
	if role == "proprio" and (enJeu or chasseur) then
		local qui = chasseur or select(2, Partie.chasseur())
		Catalogue.deguiser(corps, qui, accrocher, equipe and equipe[qui])
	end
	if joueur and role ~= "proprio" then
		DEHORS.survivants.coiffer(corps, joueur)
	end
	decorer(corps, role, equipe or {}, enJeu)
	return corps
end

-- Cache ou remontre tout ce qui se voit dans `objet` (sauf `sauf`), en gardant les transparences d'origine.
local function voiler(objet, cache, sauf)
	for _, d in objet:GetDescendants() do
		if (d:IsA("BasePart") or d:IsA("Decal")) and not (sauf and d:IsDescendantOf(sauf)) then
			local avant = d:GetAttribute("Avant")
			if cache and not avant then
				d:SetAttribute("Avant", d.Transparency)
				d.Transparency = 1
			elseif not cache and avant then
				d.Transparency = avant
				d:SetAttribute("Avant", nil)
			end
		end
	end
end

-- Corps mou : les articulations animées sautent, il ne reste que les rotules. Il tombe, roule, puis se fige pour ne plus rien coûter.
local function corpsMou(corps, cf, parent, elan, duree)
	corps:PivotTo(cf)
	for _, d in corps:GetDescendants() do
		if d:IsA("AnimationConstraint") or d:IsA("Motor6D") or d:IsA("Light") or d:IsA("AnimationController") then
			d:Destroy()
		elseif d:IsA("BallSocketConstraint") then
			d.Enabled = true
		elseif d:IsA("BasePart") then
			local membre = d.Parent == corps
			d.Anchored, d.CanCollide, d.Massless = false, membre, not membre
			d.CollisionGroup = "Cadavres"
		end
	end
	local base = corps:FindFirstChild("HumanoidRootPart")
	if base then
		base:Destroy()
	end
	corps.Name = "CorpsMou"
	corps.Parent = parent
	for _, d in corps:GetChildren() do
		if d:IsA("BasePart") then
			d:SetNetworkOwner(nil)
			d.AssemblyLinearVelocity = elan
			d.AssemblyAngularVelocity = V(math.random(-6, 6), math.random(-6, 6), math.random(-6, 6))
		end
	end
	task.delay(duree or 7, function()
		if duree then
			corps:Destroy()
			return
		end
		for _, d in corps:GetDescendants() do
			if d:IsA("BasePart") then
				d.Anchored, d.CanCollide = true, false
			end
		end
	end)
	return corps
end
do
	local PhysicsService = game:GetService("PhysicsService")
	PhysicsService:RegisterCollisionGroup("Cadavres")
	PhysicsService:CollisionGroupSetCollidable("Cadavres", "Cadavres", false) -- les membres d'un même corps se chevauchent
end

local function corpsDe(joueur)
	local d = joueur.Character and joueur.Character:FindFirstChild("Deguisement")
	return d and d:FindFirstChild("Corps")
end

-- Tache de sang façon dessin animé. Le tracé est dans Economie (il reste de la place) : chaque goutte cherche le sol sous elle.
local function eclabousser(ici, dossier, ampleur)
	Economie.sang(ici, ampleur, function(l, h, cf, couleur)
		local p = bloc(dossier, V(0.05, l, h), Vector3.zero, couleur, M.SmoothPlastic, "Tache", Cy)
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		p.CFrame = cf * DEBOUT
	end)
end

-- Le sac acheté, puis ce que les clients dessinent eux-mêmes : démarche, titre, effet, compagnon, véhicule. Costumes et chapeaux sont déjà sur le corps.
local function porterCosmetiques(joueur)
	local e, perso = etat[joueur], corpsDe(joueur)
	local equipe = e and (e.essai or e.equipe)
	if not (perso and equipe) then
		return
	end
	local ancien = perso:FindFirstChild("Cosmetiques")
	if ancien then
		ancien:Destroy()
	end
	local calme = joueur:GetAttribute("EnPartie") ~= true
	Catalogue.annoncer(joueur, perso, equipe, calme)
end

-- L'avatar du joueur devient invisible ; un corps sur mesure est soudé à sa place, pieds au sol. L'avatar garde collisions et déplacements.
local tenues = {} -- [joueur] = { rôle, numéro } porté, ou nil
local function changerTenue(joueur, voulue)
	tenues[joueur] = voulue or nil
	local perso = joueur.Character
	local humanoide = perso and perso:FindFirstChildOfClass("Humanoid")
	local racineP = perso and perso:FindFirstChild("HumanoidRootPart")
	if not (humanoide and racineP) then
		return
	end
	local ancien = perso:FindFirstChild("Deguisement")
	if ancien then
		ancien:Destroy()
	end
	voiler(perso, false)
	perso:ScaleTo(voulue and voulue[1] == "proprio" and 1.25 or 1) -- il est GRAND
	local corps = voulue and creerCorps(voulue[1], voulue[2], etat[joueur] and (etat[joueur].essai or etat[joueur].equipe), joueur:GetAttribute("Role") ~= nil, nil, joueur)
	if corps then
		local dossier = Instance.new("Folder")
		dossier.Name = "Deguisement"
		local pied = humanoide.RigType == Enum.HumanoidRigType.R15 and humanoide.HipHeight + racineP.Size.Y / 2 or 3 * perso:GetScale()
		local w = Instance.new("Weld")
		w.Part0, w.Part1 = racineP, corps.HumanoidRootPart
		w.C0 = CFrame.new(0, corps:GetAttribute("Bas") - pied, -corps:GetAttribute("Avance")) -- la tête au-dessus des pieds, pas la queue
		corps:PivotTo(racineP.CFrame * w.C0)
		w.Parent = corps.HumanoidRootPart
		corps.Parent = dossier
		dossier.Parent = perso
		voiler(perso, true, dossier)
	end
	porterCosmetiques(joueur)
end

-- Hors manche, chacun se promène dans le corps de sa classe : la place est pleine de ratons.
local function deshabiller(joueur)
	joueur:SetAttribute("Role", nil)
	joueur:SetAttribute("Projectile", nil)
	if etat[joueur] then
		changerTenue(joueur, { "intrus", RATON })
	end
end

local function habiller(joueur, role)
	local chasseur, equipe = role == "proprio", etat[joueur] and etat[joueur].equipe or {}
	local skin = Catalogue.ParId[equipe[chasseur and "cerf" or "pelage"] or ""]
	if etat[joueur] then
		etat[joueur].essai = nil -- en partie, on ne porte que ce qu'on possède
	end
	local autre = chasseur and Catalogue.Chasseurs[select(2, Partie.chasseur())]
	joueur:SetAttribute("Manche", autre and autre.manche or chasseur and (skin and skin.chemise or rgb(126, 18, 26)) or skin and skin.couleur or rgb(128, 120, 140))
	joueur:SetAttribute("Gants", autre and autre.gants or chasseur and rgb(44, 28, 26) or rgb(66, 57, 60))
	joueur:SetAttribute("Arme", equipe.arme == "poele" and not Catalogue.Sculptures.armes and "poele" or "hache")
	joueur:SetAttribute("Empreinte", chasseur and equipe.empreinte or nil)
	joueur:SetAttribute("Role", role) -- en dernier : le client lit les teintes à ce moment-là
	changerTenue(joueur, { role, type(joueur) == "table" and joueur:GetAttribute("Classe") or RATON })
	local bras = not chasseur and corpsDe(joueur)
	if bras and bras:FindFirstChild("RightLowerArm") and bras:FindFirstChild("RightHand") then -- ses mains à la première personne : la couleur de sa combinaison
		joueur:SetAttribute("Manche", bras.RightLowerArm.Color)
		joueur:SetAttribute("Gants", bras.RightHand.Color)
	end
end

-- Mannequins décorés comme en partie : modèles des portraits peints par le script client.
local function mannequin(role, numero, equipe, nom)
	local m = creerCorps(role, numero, equipe, nil, nom)
	for _, p in m and m:GetDescendants() or {} do
		if p:IsA("BasePart") then
			p.Anchored = true
		end
	end
	return m
end
do
	local d = Instance.new("Folder")
	d.Name = "PortraitsPasChezMoi"
	Catalogue.charger(CONFIG.Modeles3D, 12)
	DEHORS.survivants.habiller(MODELES, Catalogue)
	for nom, def in { chasseur = { "proprio", 1 }, bouffon = { "proprio", 1 }, creature = { "proprio", 1 }, raton1 = { "intrus", RATON }, poele = { "proprio", 1, { arme = "poele" } } } do
		local m = mannequin(def[1], def[2], def[3], nom)
		if m then
			m.Name, m.Parent = nom, d
		end
	end
	Catalogue.vestiaire(d, mannequin)
	local mains = MODELES:FindFirstChild("CorpsBrain") -- mains et avant-bras de la vue à la première personne
	if mains then
		mains = mains:Clone()
		mains.Name, mains.Parent = "mains", d
	end
	for _, nom in { "Trophee", "Hache", "Vase", "Casserole", "Canard", "Reveil", "Citrouille" } do
		local m = MODELES:FindFirstChild(nom)
		if m then
			m:Clone().Parent = d
		end
	end
	d.Parent = game:GetService("ReplicatedStorage")
end

local function couperCourant(maison, coupe)
	maison.courantCoupe = coupe
	maison.dossier:SetAttribute("Noir", coupe) -- le script client baisse aussi la lumière ambiante
	for _, l in maison.lampes do
		local teinte = maison.teinteLampe == COULEURS.lampe and l.teinte or maison.teinteLampe -- la serre reste verte, sauf pendant l'alarme
		l.lumiere.Enabled = not coupe
		l.lumiere.Color = teinte
		l.part.Color = coupe and rgb(60, 55, 50) or teinte
		l.part.Material = coupe and M.SmoothPlastic or M.Neon
	end
end

-- Pendant la manche : lampes qui grésillent et vieille maison qui craque.
local function ambiance(maison)
	task.spawn(function()
		local rng = Random.new()
		local prochainCraquement, prochainRugit = os.clock() + rng:NextNumber(8, 16), os.clock() + rng:NextNumber(24, 40)
		while manche and manche.maison == maison do
			if not maison.courantCoupe then
				local l = maison.lampes[rng:NextInteger(1, #maison.lampes)]
				local pp = manche.proprio and racine(manche.proprio)
				if pp then -- le plus souvent, c'est la lampe la plus proche du chasseur qui grésille : un signe qu'il arrive
					local pres = 26
					for _, lampe in maison.lampes do
						local d = (lampe.part.Position - pp.Position).Magnitude
						if d < pres and rng:NextNumber() < 0.8 then
							l, pres = lampe, d
						end
					end
				end
				for _ = 1, rng:NextInteger(1, 3) do
					l.lumiere.Enabled = false
					task.wait(0.06)
					l.lumiere.Enabled = not maison.courantCoupe
					task.wait(0.08)
				end
			end
			if not manche then
				return
			end
			if os.clock() > prochainRugit then -- le cerf rugit ; quand il se tait (embuscade) ou dort encore, c'est la forêt qui répond
				prochainRugit = os.clock() + rng:NextNumber(26, 48)
				local pp = manche.proprio and os.clock() > manche.reveil and not manche.proprio:GetAttribute("Embuscade") and racine(manche.proprio)
				local a = rng:NextNumber(0, math.pi * 2)
				local cri = pp and Partie.cri() or { "rugit", 0.62 }
				jouerSon(cri[1], pp and pp.Position or Vector3.new(math.cos(a) * 130, 12, math.sin(a) * 130), pp and 1.6 or 1, cri[2], 420)
			end
			if os.clock() > prochainCraquement then
				prochainCraquement = os.clock() + rng:NextNumber(10, 22)
				local tirage = rng:NextNumber()
				jouerSon(tirage < 0.5 and "craquement" or tirage < 0.85 and "grince" or "frisson", CONFIG.large(centre(rng:NextInteger(1, C * R))) + Vector3.new(0, 8, 0), 0.7)
			end
			task.wait(rng:NextNumber(0.8, 2.5))
		end
	end)
end

-- Tableau électrique dans la pièce de départ du propriétaire : il peut plonger la maison dans le noir.
local function tableauElectrique(maison, piece)
	-- Contre un vrai mur, le plus proche où il y a la place : dans plusieurs architectures, la cloison d'à côté n'existe plus.
	local ici, loin, filtre, invisibles = CFrame.new(CONFIG.large(centre(piece) + V(-13.1, 5, 11))), 99, RaycastParams.new(), {}
	filtre.RespectCanCollide = true
	for k = 0, 51 do
		local sens = ({ Vector3.xAxis, -Vector3.xAxis, Vector3.zAxis, -Vector3.zAxis })[k % 4 + 1]
		local r
		repeat -- à travers les boîtes de collision des meubles, jusqu'à quelque chose qui se voit
			filtre.FilterDescendantsInstances = invisibles
			r = workspace:Raycast(CONFIG.large(centre(piece)) + V(0, 5, 0) + V(sens.Z, 0, sens.X) * (12 - k // 4 * 2), sens * 45, filtre)
			local passe = r and r.Instance.Transparency > 0.5
			if passe then
				table.insert(invisibles, r.Instance)
			end
		until not passe
		local cout = r and r.Instance.Size.Y > 9 and maison.libre(r.Position - sens, V(1.2, 3, 1.2)) and r.Distance + (maison.libre(r.Position - sens * 1.9, V(2.5, 5, 2.5)) and 0 or 40) or 99 -- au pire, au-dessus d'un meuble
		if cout < loin - 3 then
			ici, loin = CFrame.lookAlong(r.Position - sens * 0.3, -sens) * CFrame.Angles(0, math.pi / 2, 0), cout -- sa face vers la pièce
		end
	end
	local boite = creerPart({ Name = "TableauElectrique", Size = Vector3.new(0.6, 3, 2.4), CFrame = ici, Color = rgb(90, 95, 100), Material = M.Metal }, maison.dossier)
	bloc(maison.dossier, Vector3.new(0.3, 0.6, 0.6), (ici * CFrame.new(0.4, 0.6, 0)).Position, rgb(220, 60, 50), M.Neon, "Levier")
	creerTexte(boite, 170, 34, "Tableau électrique", 30)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ObjectText = "Tableau électrique"
	prompt.ActionText = "Couper le courant"
	prompt.MaxActivationDistance = 8
	prompt.RequiresLineOfSight = false
	prompt.Parent = boite
	local recharge = 0
	brancher(prompt, function(joueur)
		if not manche or joueur ~= manche.proprio then
			alerte({ joueur }, "Pas touche, c'est le tableau du chasseur !", nil, 1.5)
			return
		end
		if maison.courantCoupe or os.clock() < recharge then
			alerte({ joueur }, "Le tableau recharge… (" .. math.max(0, math.ceil(recharge - os.clock())) .. " s)", nil, 1.2)
			return
		end
		recharge = os.clock() + CONFIG.RechargeCourant
		couperCourant(maison, true)
		jouerSon("coupure", nil, 0.7)
		eclat(boite.Position, { COULEURS.blanc, rgb(255, 170, 60) }, 40, { lumineux = true, taille = 0.25, vitesse = 18 })
		alerte(tousLesJoueurs(), "Le courant est coupé…", COULEURS.proprio, 2)
		task.delay(CONFIG.DureeCoupure, function()
			if maison.dossier.Parent then
				couperCourant(maison, false)
			end
		end)
	end)
end

---------------------------------------------------------------- Demandes des joueurs

local changerAllure, frapper -- définis plus bas (gameplay)
local function consommer(joueur, id)
	return Economie.consommer(joueur, id)
end

-- Canal entre l'interface (scripts clients) et le serveur. Le serveur revérifie tout.
do
	local canal = Instance.new("Folder")
	canal.Name = "PasChezMoi"
	local action = Instance.new("RemoteEvent")
	action.Name = "Action"
	action.Parent = canal
	local infos = Instance.new("RemoteFunction")
	infos.Name = "Infos"
	infos.Parent = canal
	effetClient.evenement.Parent = canal
	canal.Parent = game:GetService("ReplicatedStorage")
	infos.OnServerInvoke = function(joueur)
		return Economie.infos(joueur)
	end

	function DEHORS.voter(joueur, cle, valeur) -- lieu ou difficulté, au hasard si la valeur est inconnue. Le même vote depuis l'écran et au pied d'une statue
		joueur:SetAttribute(cle, type(valeur) == "string" and CONFIG[cle == "Lieu" and "Lieux" or "Difficultes"][valeur] and valeur or nil)
		local choix = cle == "Lieu" and CONFIG.Lieux[joueur:GetAttribute("Lieu")]
		if choix then
			alerte({ joueur }, "Tu votes pour : " .. choix.nom, nil, 2)
		end
	end
	local function libre(joueur) -- au hall, pas dans une manche en cours
		return joueur:GetAttribute("EnPartie") ~= true
	end
	local REGLAGES = { musique = "number", effets = "number", secousses = "boolean", details = "boolean", tuto = "boolean", pas = "boolean", bascule = "boolean", champ = "number", clarte = "number", taille = "number", vocal = "string", langue = "string" }
	local ACTIONS = {
		article = function(joueur, id)
			if type(id) == "string" and libre(joueur) then
				Economie.article(joueur, id)
			end
		end,
		pack = function(joueur, k)
			if type(k) == "number" then
				Economie.pack(joueur, k)
			end
		end,
		code = function(joueur, saisi)
			if type(saisi) == "string" and #saisi <= 20 then
				Economie.code(joueur, saisi)
			end
		end,
		prendre = function(joueur, k)
			if type(k) == "number" then
				Economie.prendre(joueur, k)
			end
		end,
		caisse = function(joueur, k)
			if type(k) == "number" and libre(joueur) then
				Economie.caisse(joueur, k)
			end
		end,
		liste = function(joueur)
			Economie.changer(joueur)
		end,
		talent = function(joueur, id)
			if type(id) == "string" and libre(joueur) then
				Economie.talent(joueur, id)
			end
		end,
		passe = function(joueur, nom)
			if type(nom) == "string" then
				Economie.passe(joueur, nom)
			end
		end,
		passer = function(joueur)
			joueur:SetAttribute("Passe", true)
		end,
		plongeon = function(joueur)
			Partie.plonger(joueur)
		end,
		arrive = function(joueur)
			Partie.arriver(joueur)
		end,
		hanter = function(joueur)
			Partie.hanter(joueur)
		end,
		file = function(joueur, dedans)
			joueur:SetAttribute("EnFile", dedans == true and libre(joueur) or nil)
		end,
		preference = function(joueur, voulue)
			if (voulue == "auto" or voulue == "cerf" or voulue == "raton") and etat[joueur] then
				etat[joueur].preference = voulue
				joueur:SetAttribute("Preference", voulue)
			end
		end,
		reglage = function(joueur, d)
			local e = etat[joueur]
			if e and type(d) == "table" and type(d[1]) == "string" and REGLAGES[d[1]] == type(d[2]) and (type(d[2]) ~= "string" or #d[2] < 12) and d[2] == d[2] then
				e.reglages[d[1]] = d[2]
			end
		end,
		vote = function(joueur, d)
			if type(d) == "table" and (d[1] == "Lieu" or d[1] == "Difficulte") then
				DEHORS.voter(joueur, d[1], d[2])
			end
		end,
		admin = function(joueur, d)
			Partie.admin(joueur, d)
		end,
		emote = function(joueur, id)
			Partie.mimer(joueur, id)
		end,
		creerPrive = function(joueur)
			Salon.creer(joueur)
		end,
		rejoindrePrive = function(joueur, code)
			Salon.rejoindre(joueur, code)
		end,
		tourner = function(joueur)
			local h = racine(joueur)
			Economie.tourner(joueur, h and DEHORS.roue and (h.Position - DEHORS.roue).Magnitude < CONFIG.Roue.portee, function()
				return Salon.parle(joueur)
			end)
		end,
		vocal = function(joueur)
			Economie.cle(joueur, Salon.creer)
		end,
		groupe = function(joueur)
			Economie.groupe(joueur)
		end,
		quitterPrive = function(joueur)
			Salon.quitterPrive(joueur)
		end,
	}
	-- Essayer : porté douze secondes sur la place, jamais enregistré ni emporté en partie.
	function ACTIONS.essayer(joueur, id)
		local e, a = etat[joueur], type(id) == "string" and Catalogue.ParId[id]
		if not (e and a and Catalogue.Essai[a.slot or ""] and libre(joueur)) then
			return
		end
		local essai = table.clone(e.equipe)
		essai[a.slot], e.essai = id, essai
		if a.slot == "emote" then
			ACTIONS.emote(joueur)
		else
			deshabiller(joueur)
		end
		alerte({ joueur }, "Essai : " .. a.nom, rgb(168, 92, 255), 3)
		task.delay(12, function()
			if e.essai == essai and joueur.Parent then
				e.essai = nil
				if libre(joueur) and a.slot ~= "emote" then
					deshabiller(joueur)
				end
			end
		end)
	end
	local derniere = {}
	action.OnServerEvent:Connect(function(joueur, quoi, valeur)
		if not etat[joueur] then
			return
		end
		-- Déplacement, coup et capacités : hors anti-spam (relâcher la touche doit toujours passer) ; chacun a ses propres limites.
		if quoi == "allure" then
			changerAllure(joueur, valeur)
			return
		elseif quoi == "occupe" then -- une fenêtre ouverte au hall ; la première refermée, un nouveau venu entre dans la danse
			joueur:SetAttribute("Occupe", valeur == true or nil)
			if valeur ~= true and not etat[joueur].accueilli then
				etat[joueur].accueilli = true
				joueur:SetAttribute("EnFile", true)
			end
			return
		elseif quoi == "pret" then -- au hall : inutile d'attendre la fin du compte à rebours pour moi
			if valeur == true and libre(joueur) then
				etat[joueur].accueilli = true
				joueur:SetAttribute("EnFile", true)
			end
			joueur:SetAttribute("Pret", valeur == true or nil)
			return
		elseif quoi == "frapper" then
			frapper(joueur, valeur)
			return
		elseif quoi == "capacite" then
			if type(valeur) == "number" then
				Partie.pouvoir(joueur, valeur)
			end
			return
		end
		-- Anti-spam : une action toutes les 0,15 s par joueur.
		if os.clock() - (derniere[joueur] or 0) < 0.15 then
			return
		end
		derniere[joueur] = os.clock()
		if ACTIONS[quoi] then
			ACTIONS[quoi](joueur, valeur)
		end
	end)
	Players.PlayerRemoving:Connect(function(joueur)
		derniere[joueur] = nil
	end)
end

---------------------------------------------------------------- Gameplay

-- Le propriétaire voit une silhouette rouge à travers les murs, là où un intrus fait du bruit.
function bruit(joueur, portee)
	if not (manche and manche.proprio and manche.intrus[joueur] == "actif") then
		return
	end
	local h, pp = racine(joueur), racine(manche.proprio)
	local quoi
	for nom, p in CONFIG.PorteeBruit do
		quoi = p == portee and (nom == "sprint" and "course" or nom) or quoi
	end
	portee *= (etat[joueur].chaussettes and 0.6 or 1) * (manche.diff.ouie or 1)
	if type(manche.proprio) == "table" then -- l'ordinateur entend mieux à mesure que son niveau monte
		portee *= CONFIG.BotCerf.ouie[1] + (CONFIG.BotCerf.ouie[2] - CONFIG.BotCerf.ouie[1]) * Partie.dur(manche)
	end
	portee *= CONFIG.Flou and 1 + CONFIG.Flou.bruit[1] + math.random() * (CONFIG.Flou.bruit[2] - CONFIG.Flou.bruit[1]) or 1
	portee *= type(manche.proprio) == "table" and Partie.serre(manche) and CONFIG.Etau.ouie or 1
	portee *= manche.maison.haute and CONFIG.Derives.couvre or 1 -- l'eau monte : elle couvre les pas
	if h and pp and (h.Position - pp.Position).Magnitude <= portee then
		etat[joueur].trahi = quoi and { quoi, os.clock() } or etat[joueur].trahi
		effetClient:FireClient(manche.proprio, "bruit", joueur.Character) -- le raton, lui, n'en sait rien : l'écran ne doit pas affirmer qu'il est repéré
		manche.proprio:SetAttribute("Bruit", os.clock())
	end
end

function changerAllure(joueur, allure)
	local v = type(allure) == "string" and CONFIG.VitesseIntrus[allure]
	local e = etat[joueur]
	if not (v and e and manche and manche.intrus[joueur] == "actif") or (allure == "sprint" and e.endurance < 15) then
		return
	end
	joueur:SetAttribute("Allure", allure)
	e.v = nil -- Partie recalcule la vitesse (poids du sac, piège, élan…)
end

-- Appelée 10 fois par seconde : endurance et bruit de course.
local function majCourse(joueur, e, h)
	local v = h.AssemblyLinearVelocity
	local sprinte = joueur:GetAttribute("Allure") == "sprint" and Vector2.new(v.X, v.Z).Magnitude > 10
	e.endurance = math.clamp(e.endurance + (sprinte and (e.energie and -1.8 or -2.5) or 1.2), 0, 100)
	joueur:SetAttribute("Endurance", math.floor(e.endurance / 5) * 5)
	e.bouge = e.bouge or v.Magnitude > 4
	if e.endurance == 0 then
		changerAllure(joueur, "marche")
	end
	if sprinte and os.clock() > e.prochainBruit then
		e.prochainBruit = os.clock() + 0.7
		if math.random() < 0.12 then
			jouerSon("couine", h.Position, 0.35) -- il panique
		end
		bruit(joueur, CONFIG.PorteeBruit.sprint)
	elseif v.Magnitude > 4 and os.clock() > e.prochainBruit then -- la marche : de tout près
		e.prochainBruit = os.clock() + 1.2
		if type(manche.proprio) == "table" then -- un joueur chasseur, lui, a ses oreilles
			bruit(joueur, CONFIG.PorteeBruit.marche)
		end
	end
end

-- Le coup touche devant soi, à portée, sans traverser les murs.
local function aPortee(cf, cible, ignores, portee)
	cf += V(0, math.clamp(cible.Y - cf.Position.Y, 0, 5), 0) -- la hache monte : un raton perché n'est pas à l'abri
	local d = cible - cf.Position
	if d.Magnitude > (portee or CONFIG.PorteeFrappe) or (d.Magnitude > 3 and d.Unit:Dot(cf.LookVector) < 0.35) then
		return false
	end
	local filtre = RaycastParams.new()
	filtre.FilterDescendantsInstances = ignores
	filtre.RespectCanCollide = true
	return workspace:Raycast(cf.Position, d, filtre) == nil
end

-- Sous un lit : le corps ne se voit plus, ses yeux si.
local function yeux(joueur, placard, cache)
	local corps = placard:GetAttribute("Dedans") and corpsDe(joueur)
	if corps then
		voiler(corps, cache)
		for _, p in placard:GetChildren() do
			if p.Name == "Yeux" then
				p.Transparency = cache and 0 or 1
			end
		end
	end
end
local function sortirArmoire(joueur)
	local e = etat[joueur]
	local placard = e and e.cache
	if not placard then
		return
	end
	e.cache, e.prochaineCache = nil, os.clock() + CONFIG.Cachette.repos
	joueur:SetAttribute("Cache", nil)
	placard:SetAttribute("Occupee", nil)
	placard:SetAttribute("Usee", CONFIG.Planque and os.clock() + CONFIG.Planque.usee or nil)
	yeux(joueur, placard, false)
	local h = racine(joueur)
	if h then
		h.Anchored = false
		if placard.Parent then
			teleporter(joueur, CFrame.new(placard.Position + (placard:GetAttribute("Sortie") or -Vector3.xAxis) * 4 - Vector3.yAxis))
		end
	end
end

-- Retour à la place après un délai (jumpscare ou fondu). Le corps attend sous la carte, l'écran est couvert.
local function quitterMaison(joueur, delai, ensuite)
	local m = manche
	m.pause, m.pauseDe = math.max(m.pause, os.clock() + delai + (delai > 1 and CONFIG.Adieu + 0.3 or 1.3)), joueur -- le chasseur finit sa phrase avant la suite
	local h = racine(joueur)
	if h then
		h.Anchored = true
		teleporter(joueur, CFrame.new(0, -200, 0))
	end
	local rentre = false
	local function rentrer() -- au bout du délai, ou dès que l'écran du joueur a fini sa scène
		if rentre then
			return
		end
		rentre = true
		local h2 = joueur.Parent and racine(joueur)
		if manche ~= m or not etat[joueur] then
			return -- la partie est finie : c'est la fête, ou le retour au hall, qui le tient
		end
		if h2 then
			h2.Anchored = false
		end
		deshabiller(joueur)
		DEHORS.deposer(joueur, LOBBY, true)
		vitesse(joueur, CONFIG.VitesseHub)
		ensuite()
	end
	if etat[joueur] then
		etat[joueur].rentrer = rentrer
	end
	task.delay(delai, rentrer)
end

-- Éliminé : son personnage rentre au hall, et sa caméra suit ceux qui tiennent encore (script Client). Un copain de l'ordinateur disparaît sous la carte.
local function eliminer(joueur, delai)
	manche.intrus[joueur] = "attrape"
	if type(joueur) == "table" then
		racine(joueur).Anchored = true
		joueur.Character:PivotTo(CFrame.new(0, -200, 0))
		return
	end
	quitterMaison(joueur, delai, function()
		direRole(joueur, "")
	end)
end

-- Pris : le jumpscare, la phrase du chasseur dans le noir, puis il se retrouve debout, loin du chasseur. Tout seul : ni écran, ni bouton.
local function peutSeRelever(joueur)
	local e = etat[joueur]
	return (e.releves or 0) > 0 or not e.sels and (e.stock.crochet or 0) > 0
end
local function relever(joueur)
	local m, e, h = manche, etat[joueur], racine(joueur)
	if not (m and e and h) or m.finie or m.intrus[joueur] ~= "choix" then
		return
	elseif (e.releves or 0) > 0 then
		e.releves -= 1
	elseif not e.sels and consommer(joueur, "crochet") then
		e.sels = true -- un seul flacon par partie
	else
		eliminer(joueur, 0.2)
		return
	end
	h.Anchored = false
	Partie.reveler(joueur, CONFIG.Vies)
	e.invulnerable = os.clock() + CONFIG.ReleveRepit
	teleporter(joueur, CFrame.lookAlong(Partie.loin(m) + V(0, 3, 0), Vector3.zAxis))
	joueur:SetAttribute("Statut", "actif")
	effetClient:FireClient(joueur, "releve")
	if not peutSeRelever(joueur) then
		task.delay(3.4, alerte, { joueur }, "Dernière vie", SANG, 2.2)
	end
	local autres = tousLesJoueurs()
	table.remove(autres, table.find(autres, joueur))
	alerte(autres, joueur.DisplayName .. " s'est relevé !", MOUSSE, 2.5)
end
-- L'écran « Tu es mort » (Hud) : se réanimer, ou continuer en fantôme. Sans réponse à temps, c'est le fantôme.
function DEHORS.choisir(joueur)
	local m, e = manche, etat[joueur]
	if e.tempsMort then
		return
	end
	e.tempsMort = true
	joueur:SetAttribute("Reserve", (e.releves or 0) + (not e.sels and math.min(e.stock.crochet or 0, 1) or 0))
	joueur:SetAttribute("TempsMort", workspace:GetServerTimeNow() + CONFIG.TempsMort)
	m.pause, m.pauseDe = math.max(m.pause, os.clock() + 0.3), joueur
	task.delay(CONFIG.TempsMort + 0.4, function()
		if manche == m and e.tempsMort and m.intrus[joueur] == "choix" then
			DEHORS.trancher(joueur, false)
		end
	end)
end
function DEHORS.trancher(joueur, debout)
	etat[joueur].tempsMort = nil
	joueur:SetAttribute("TempsMort", nil)
	if debout then
		relever(joueur)
	else
		eliminer(joueur, 0.2)
	end
end
local function reprendre(joueur)
	local m, h = manche, racine(joueur)
	m.intrus[joueur], etat[joueur].choixA, etat[joueur].tempsMort = "choix", os.clock() + 3.5, nil -- pas debout avant : un client pressé ne saute pas sa capture
	m.pause, m.pauseDe = math.max(m.pause, os.clock() + CONFIG.DureeCapture + CONFIG.Adieu + 0.3), joueur
	if h then
		h.Anchored = true
		teleporter(joueur, CFrame.new(0, -200, 0)) -- il attend sous la carte, l'écran est couvert
	end
	task.delay(CONFIG.DureeCapture + CONFIG.Adieu, function()
		if manche == m and etat[joueur] and m.intrus[joueur] == "choix" then
			DEHORS.choisir(joueur)
		end
	end)
end

function surTrou(joueur, trou)
	if not manche or manche.finie then
		return
	end
	if joueur == manche.proprio then
		alerte({ joueur }, "Trop gros pour passer !", nil, 1.5)
		return
	end
	local h, e = racine(joueur), etat[joueur]
	if manche.intrus[joueur] ~= "actif" or not h or e.cache then
		return
	elseif os.clock() < (e.prochainTrou or 0) then
		alerte({ joueur }, "Reprends ton souffle… (" .. math.ceil(e.prochainTrou - os.clock()) .. " s)", nil, 1.2)
		return
	end
	e.prochainTrou = os.clock() + 8 -- pas de va-et-vient infini devant le chasseur
	local sortie = trou:GetAttribute("Sortie")
	if not sortie then
		return -- nombre impair de trous : celui-ci est bouché
	end
	teleporter(joueur, sortie)
	effetClient:FireClient(joueur, "faufile")
	jouerSon("tiroir", trou.Position, 0.5)
	jouerSon("tiroir", sortie.Position, 0.5)
	bruit(joueur, CONFIG.PorteeBruit.tiroir)
end

-- La mise à mort : le chasseur s'arrête le temps de la faire, et le corps reste où il est tombé.
function DEHORS.achever(joueur, h, hp, corps, genre, debout, fin)
	local m, copie = manche, corps and corps:Clone()
	local duree = genre and CONFIG.DureeMises[genre] or 0
	if genre then
		m.occupe = os.clock() + duree + 0.1
		DEHORS.figer()
		task.delay(duree + 0.15, function()
			if manche == m and not m.finie then
				DEHORS.figer()
			end
		end)
		Partie.pose(m.proprio, "mort_" .. genre)
		if m.proprio ~= joueur then
			effetClient:FireClient(m.proprio, "prise", corps, genre, joueur.DisplayName .. (debout and " : PRIS" or " : ÉLIMINÉ"), fin)
		end
	end
	task.delay(duree, function()
		if manche ~= m or not copie then
			return
		end
		if not genre then -- un accident, sans chasseur : il s'effondre sur place
			local r = workspace:Raycast(h.Position, V(0, -9, 0))
			fin = { CFrame.new(h.Position.X, (r and r.Position.Y or h.Position.Y - 3) + 0.72, h.Position.Z) * CFrame.Angles(0, math.random() * 6, math.pi / 2), "cote" }
		end
		eclabousser(fin[1].Position + V(0, 1, 0), m.maison.dossier, 0.36)
		local mort = Economie.coucher(copie, fin, m.maison.dossier)
		if debout then
			task.delay(9, function()
				mort:Destroy()
			end)
		end
	end)
end
local function attraper(joueur)
	if not (manche and (manche.intrus[joueur] == "actif" or manche.intrus[joueur] == "aterre")) or manche.finie or etat[joueur].dieu then
		return
	end
	Partie.lacher(joueur)
	Partie.reveler(joueur)
	sortirArmoire(joueur)
	joueur:SetAttribute("Projectile", nil)
	manche.intrus[joueur] = "attrape"
	local debout, trahi = type(joueur) ~= "table" and peutSeRelever(joueur), etat[joueur].trahi
	etat[joueur].pris = true
	-- Comment il finit : une des façons de ce chasseur (Mises, Config.luau). Sans chasseur (un accident), il tombe, c'est tout.
	local h, corps, hp = racine(joueur), corpsDe(joueur), manche.proprio and racine(manche.proprio)
	local choix = CONFIG.Mises[select(2, Partie.chasseur())]
	local genre = hp and corps and h and (h.Position - hp.Position).Magnitude < 16 and choix[math.random(#choix)] or nil
	if genre then
		if type(manche.proprio) == "table" then -- l'ordinateur se tourne vers lui
			hp.CFrame = CFrame.lookAt(hp.Position, V(h.Position.X, hp.Position.Y, h.Position.Z) + hp.CFrame.LookVector * 0.01)
		end
	end
	local fin = genre and Economie.chute(genre, hp)
	if genre == "ombre" and ((fin[1].Position - hp.Position) * V(1, 0, 1)).Magnitude < 4.6 then -- un mur : pas la place de le traîner
		genre = "gorge"
		fin = Economie.chute(genre, hp)
	end
	if fin then
		fin[3] = h.CFrame -- où il est vraiment : les témoins le voient partir de là
	end
	effetClient:FireClient(joueur, "attrape", manche.proprio and manche.proprio.Character or nil, debout, genre) -- d'abord : rien de ce qui suit ne doit pouvoir l'empêcher
	local cause = trahi and os.clock() - trahi[2] < 20 and CONFIG.Causes[trahi[1]]
	if cause and type(joueur) ~= "table" then -- ce que le serveur a vraiment constaté, en une ligne, une fois l'image revenue
		task.delay(CONFIG.DureeCapture + CONFIG.Adieu + 0.6, alerte, { joueur }, cause, SANG, 2.6)
	end
	if h then
		-- Chacun crie à sa façon, et toute la maison l'entend, d'autant plus étouffé qu'on est loin (UI.mort). Puis le chasseur s'amuse, ou s'excuse.
		for _, j in tousLesJoueurs() do
			if j ~= joueur then
				effetClient:FireClient(j, "mort", h.Position, joueur:GetAttribute("Classe"), select(2, Partie.chasseur()), genre, manche.proprio and manche.proprio.Character or nil, corps, fin)
				if manche.intrus[j] and manche.intrus[j] ~= "parti" then
					alerte({ j }, joueur.DisplayName .. (debout and " s'est fait prendre" or " ne reviendra pas"), OCRE, 2.4)
				end
			end
		end
		DEHORS.achever(joueur, h, hp, corps, genre, debout, fin)
	end
	joueur:SetAttribute("Danger", 1)
	if debout then
		reprendre(joueur)
	else
		etat[joueur].choixA = os.clock() + 3.5
		eliminer(joueur, CONFIG.DureeCapture)
	end
	if manche.proprio then
		gagner(manche.proprio, CONFIG.Gains.Attrape, "attrape")
		alerte({ manche.proprio }, "Voleur attrapé ! +" .. CONFIG.Gains.Attrape .. " pièces", COULEURS.proprio, 2)
	end
end

-- Vitesse du propriétaire selon le moment : au départ ou sonné, il ne bouge pas ; pendant l'alarme, il s'énerve.
local function vitesseProprio()
	local fige = os.clock() < manche.reveil or os.clock() < manche.sonne or os.clock() < (manche.occupe or 0) or Partie.statue(manche.proprio)
	vitesse(manche.proprio, (fige or manche.gele) and 0 or type(manche.proprio) == "table" and Partie.elan or CONFIG.VitesseProprio + (manche.alarme and 2 or 0))
end
DEHORS.figer = vitesseProprio

local function sonner(proprio, h, regle)
	manche.sonne = os.clock() + regle.duree
	manche.repit = manche.sonne + regle.repit
	manche.prochaineFrappe = math.max(manche.prochaineFrappe, manche.sonne)
	vitesseProprio()
	eclat(h.Position + Vector3.new(0, 3, 0), { OCRE, COULEURS.blanc }, 15, { lumineux = true, taille = 0.6 })
	effetClient:FireClient(proprio, "sonne", regle.duree)
	if regle.vitesse then -- un objet en pleine figure : il se protège, et la Créature lève une jambe comme un enfant qui a peur
		Partie.pose(proprio, CONFIG.Lieux[Partie.lieu] and CONFIG.Lieux[Partie.lieu].chasseur == "creature" and "effroi" or "touche")
	end
	jouerSon("renifle", h.Position, 1)
	local corps = corpsDe(proprio)
	if corps and regle.duree >= 2 then
		corpsMou(corps:Clone(), corps:GetPivot(), manche.maison.dossier, h.CFrame.LookVector * -12 + V(0, 10, 0), regle.duree)
		jouerSon("chute", h.Position, 1)
		voiler(corps, true)
		task.delay(regle.duree, function()
			if corps.Parent then
				voiler(corps, false)
			end
		end)
	end
	local m = manche
	task.delay(regle.duree + 0.05, function()
		if manche == m and manche.proprio == proprio then
			vitesseProprio()
		end
	end)
end

-- Il ne reste qu'un intrus : la maison rougeoie et il voit le propriétaire à travers les murs.
local function dernierSurvivant(joueur, persoProprio)
	manche.dernier = joueur
	if not manche.alarme then
		manche.maison.teinteLampe = rgb(255, 110, 74)
		couperCourant(manche.maison, manche.maison.courantCoupe)
	end
	effetClient:FireClient(joueur, "dernier", persoProprio, manche.maison.dossier)
	local autres = tousLesJoueurs()
	table.remove(autres, table.find(autres, joueur))
	alerte(autres, "Il ne reste que " .. joueur.DisplayName .. " !", SANG, 3)
end

-- L'objet part droit devant : il sonne le chasseur, ou fait du bruit là où il tombe (de quoi l'envoyer ailleurs).
local function lancer(joueur, h, direction)
	local nom, m, regle = joueur:GetAttribute("Projectile"), manche, joueur:GetAttribute("Outil") == "outil_balle" and CONFIG.LancerFort or CONFIG.Lancer
	joueur:SetAttribute("Projectile", nil)
	local depart = h.Position + V(0, 1.6, 0)
	local filtre = RaycastParams.new()
	filtre.FilterDescendantsInstances = { joueur.Character }
	filtre.RespectCanCollide = true
	local mur = workspace:Raycast(depart, direction * 3, filtre)
	local objet, base, prompt = creerProjectile(nom, CFrame.lookAlong(mur and depart or depart + direction * 2.2, direction), m.maison)
	prompt.Enabled = false
	base.Anchored, base.CanCollide = false, true
	base:SetNetworkOwner(nil)
	base.AssemblyLinearVelocity = direction * regle.vitesse + V(0, 10, 0)
	base.AssemblyAngularVelocity = V(9, 14, 5)
	jouerSon("frappe", h.Position, 0.6)
	local lien
	lien = base.Touched:Connect(function(touche)
		if touche:IsDescendantOf(joueur.Character) or not touche.CanCollide and not touche:FindFirstAncestorWhichIsA("Model"):FindFirstChildOfClass("Humanoid") then
			return
		end
		lien:Disconnect()
		if manche ~= m or m.finie then
			return
		end
		local def, hp = PROJECTILES[nom], m.proprio and racine(m.proprio)
		jouerSon(def.son, base.Position, 1)
		eclat(base.Position, { def[1][3], def[2][3] }, 26, { taille = 0.45, vitesse = 13 })
		if hp and (hp.Position - base.Position).Magnitude < regle.rayon and os.clock() > m.repit then
			sonner(m.proprio, hp, regle)
			gagner(joueur, CONFIG.Gains.Objet, "lancer")
			effetClient:FireClient(joueur, "frappe", true)
			alerte({ joueur }, def.touche or "En pleine tête !", MOUSSE, 1.6)
		elseif m.proprio then
			for k = 0, def.sonne and 3 or 0 do -- le réveil sonne encore un moment : le meilleur des leurres
				task.delay(k * 1.2, function()
					if base.Parent and manche == m and not m.finie then
						effetClient:FireClient(m.proprio, "leurre", base.Position)
						if k > 0 then
							jouerSon(def.son, base.Position, 1)
						end
					end
				end)
			end
		end
		if def.casse then
			objet:Destroy()
		else
			task.delay(1.5, function()
				if objet.Parent then
					prompt.Enabled = true -- on peut le ramasser et recommencer
				end
			end)
		end
	end)
end

function frapper(joueur, direction)
	local h = racine(joueur)
	if not Partie.controler(joueur) then
		return
	end
	if manche and h and manche.intrus[joueur] == "actif" and joueur:GetAttribute("Projectile") then
		-- Direction envoyée par le client : on ne garde qu'un vecteur propre.
		if not manche.finie and not etat[joueur].cache and typeof(direction) == "Vector3" and direction.Magnitude > 0.5 and direction.Magnitude < 2 then
			joueur:SetAttribute("Geste", os.clock())
			lancer(joueur, h, direction.Unit)
		end
		return
	end
	if not (manche and manche.proprio == joueur and h) or os.clock() < manche.prochaineFrappe then
		return
	end
	manche.prochaineFrappe = os.clock() + CONFIG.RechargeFrappe
	joueur:SetAttribute("Geste", os.clock())
	jouerSon("frappe", h.Position, 0.8)
	local n, revelerCerf = Partie.puissanceCoup(joueur)
	local m = manche
	task.delay(CONFIG.ElanFrappe, function()
		revelerCerf()
		if manche ~= m or m.finie or not h.Parent or os.clock() < m.sonne then
			return -- sonné pendant l'élan : le coup ne part pas
		end
		local touche = false
		for j, s in m.intrus do
			local hj = racine(j)
			if s == "actif" and hj and not etat[j].cache and aPortee(h.CFrame, hj.Position, { joueur.Character, j.Character }) and Partie.degats(j, n, h.Position) then
				touche = true
			elseif s == "actif" and not etat[j].cache then
				Partie.esquiver(j, h.Position)
			end
		end
		effetClient:FireClient(joueur, "frappe", touche)
	end)
end

function surArmoire(joueur, placard)
	if not manche then
		return
	end
	if joueur == manche.proprio then
		if os.clock() < math.max(manche.sonne, manche.reveil) then
			return -- pas encore parti, ou sonné : il n'ouvre rien
		end
		local trouve = false
		for j, s in manche.intrus do
			if s == "actif" and etat[j] and etat[j].cache == placard then
				sortirArmoire(j)
				etat[j].trahi = { "cachette", os.clock() }
				Partie.degats(j, 4) -- trouvé : à terre d'un coup
				trouve = true
			end
		end
		if not trouve then
			alerte({ joueur }, "Vide…", nil, 1.2)
		end
		return
	end
	local e = etat[joueur]
	if manche.intrus[joueur] ~= "actif" or not e then
		return
	end
	if e.cache == placard then
		sortirArmoire(joueur)
	elseif not e.cache and os.clock() < (e.prochaineCache or 0) then
		alerte({ joueur }, "Reprends ton souffle… (" .. math.ceil(e.prochaineCache - os.clock()) .. " s)", nil, 1.2)
	elseif not e.cache and os.clock() < (placard:GetAttribute("Usee") or 0) then
		alerte({ joueur }, "Il connaît cette cachette. Trouves-en une autre", nil, 1.8)
	elseif not e.cache and not placard:GetAttribute("Occupee") then
		local h = racine(joueur)
		if h then
			placard:SetAttribute("Occupee", true)
			e.cache, e.cacheFin = placard, os.clock() + CONFIG.Cachette.duree
			joueur:SetAttribute("Air", workspace:GetServerTimeNow() + CONFIG.Cachette.duree) -- le HUD en fait un trait qui se vide
			h.Anchored = true
			local cf = CFrame.lookAlong(placard.Position, placard:GetAttribute("Sortie") or -Vector3.xAxis) -- face aux portes
			local dedans = placard:GetAttribute("Dedans")
			teleporter(joueur, dedans and cf * CFrame.new(dedans) or cf)
			yeux(joueur, placard, true)
			joueur:SetAttribute("Fente", dedans ~= nil or nil)
			joueur:SetAttribute("Cache", true)
			changerAllure(joueur, "marche")
			alerte({ joueur }, "Caché ! Saute, Maj ou E pour sortir", COULEURS.intrus, 1.8)
		end
	end
end

-- Le dernier tiers : lampes rouges, sirène, le chasseur s'énerve et sent à peu près où sont les ratons (CONFIG.Flaire).
local function alarmer(maison)
	manche.alarme = true
	tableau:SetAttribute("Alarme", true)
	maison.teinteLampe = rgb(255, 40, 46)
	couperCourant(maison, maison.courantCoupe)
	local sirene = Instance.new("Sound")
	sirene.SoundId = "rbxassetid://" .. SONS.alarme
	sirene.Looped = true
	sirene.Volume = 0.25
	sirene.Parent = maison.dossier
	sirene:Play()
	effetClient:FireAllClients("alarme")
	if manche.proprio then
		vitesseProprio()
	end
	alerte(tousLesJoueurs(), "Ça se termine ! Il te sent. Tiens bon !", SANG, 4)
end

Partie = require(script.Parent:WaitForChild("Partie"))({
	CONFIG = CONFIG, etat = etat, tableau = tableau, BALCON = BALCON, CAVE = CAVE, rgb = rgb,
	manche = function()
		return manche
	end,
	racine = racine, vitesse = vitesse, corpsDe = corpsDe, creerPart = creerPart, accrocher = accrocher, bloc = bloc, panneau = panneau, lumiere = lumiere, centre = centre,
	eclat = eclat, eclabousser = eclabousser, jouerSon = jouerSon, brancher = brancher, effetClient = effetClient, alerte = alerte, bruit = bruit, gagner = gagner, quete = function(...)
		Economie.quete(...)
	end,
	sculpte = function(nom)
		return Salon.sculpte(nom)
	end,
	frapper = frapper, surArmoire = surArmoire, actions = actions, rugir = function(ou)
		local cri = Partie.cri()
		jouerSon(cri[1], ou, 2, cri[2], 400)
	end,
	teleporter = teleporter, lattes = lattes, BARDAGE = BARDAGE, BOISERIE = BOISERIE,
	creerCorps = creerCorps, voiler = voiler, corpsMou = corpsMou, changerAllure = changerAllure, attraper = attraper, sonner = sonner, couperCourant = couperCourant, vitesseProprio = vitesseProprio, alarmer = alarmer, consommer = consommer,
})

-- Scènes de fin, loin sous la carte (module Hub) : la tanière des ratons, avec le cerf en cage, et le salon du chasseur.
local FETES = DEHORS.fetes({ rgb = rgb, bloc = bloc, lumiere = lumiere, panneau = panneau, modeles = MODELES, toiles = TOILES })
local function feter(gagnants, perdants, proprio, contreBot)
	if #gagnants == 0 then
		return
	end
	local chasseurGagne = gagnants[1] == proprio
	local o, presents = chasseurGagne and FETES.chasseur or FETES.ratons, {}
	local figurants, cerf, danseurs = {}, nil, 0
	local function installer(j, position, danse, pose)
		if not (j.Parent and racine(j)) then
			return
		end
		habiller(j, j == proprio and "proprio" or "intrus")
		DEHORS.deposer(j, CFrame.lookAlong(o + position, Vector3.zAxis))
		vitesse(j, 0)
		j:SetAttribute("Cache", nil) -- la manche peut finir pendant qu'il est caché
		table.insert(presents, j)
		j:SetAttribute("Danse", danse)
		if table.find(gagnants, j) and corpsDe(j) and etat[j] then -- les vainqueurs fêtent ça avec leur effet
			Catalogue.annoncer(j, corpsDe(j), etat[j].equipe, true)
		end
		if pose then
			Partie.pose(j, pose)
		end
	end
	local function figurant(role, classe, position, danse) -- un corps sans joueur : le cerf bot, et la bande qui complète la danse
		local corps = creerCorps(role, classe, nil, role == "proprio")
		if corps then
			corps.HumanoidRootPart.Anchored = true
			corps:SetAttribute("Danse", danse)
			corps:AddTag("Statue")
			corps:PivotTo(CFrame.lookAlong(o + position + V(0, corps:GetAttribute("Bas"), 0), Vector3.zAxis))
			corps.Parent = workspace
			table.insert(figurants, corps)
		end
		return corps
	end
	if chasseurGagne then
		installer(proprio, V(0, 3.6, -9.6), nil, "victoire")
		for k, j in perdants do
			installer(j, V(15.6 + (k - 1) * 2.6, 3.6, -8 - k % 2 * 2), nil, "boude")
		end
	else
		for k, j in gagnants do
			installer(j, FETES.piste[k] + V(0, 3.6, 0), k)
			danseurs = k
		end
		for k = danseurs + 1, 4 do
			figurant("intrus", CLASSES[(k - 1) % #CLASSES + 1], FETES.piste[k], k)
		end
		for k, j in perdants do
			if j == proprio then
				installer(j, FETES.cage + V(0, 4, 0), nil, "pleure")
				cerf = j.Character
			else -- pris pendant la partie : il regarde les autres danser
				installer(j, V(13.4 + k * 1.5, 3.6, 1.6 - k * 1.9), nil, "boude")
			end
		end
		cerf = cerf or contreBot and figurant("proprio", nil, FETES.cage) or nil
		local arme = cerf and cerf:FindFirstChild("Hache", true)
		if arme then
			arme:Destroy() -- confisquée
		end
	end
	for _, j in presents do
		effetClient:FireClient(j, "fete", o, CONFIG.DureeFete, cerf)
	end
	for _, j in presents do
		j:SetAttribute("Passe", nil)
	end
	for _ = 1, CONFIG.DureeFete do
		local restent = false -- tout le monde a sauté la scène ?
		for _, j in presents do
			restent = restent or j.Parent and not j:GetAttribute("Passe")
		end
		if not restent then
			break
		end
		if not chasseurGagne then
			eclat(o + V(math.random(-12, 12), 17, 2), { COULEURS.or_, OCRE }, 14, { vitesse = 5, taille = 0.25, duree = 3 })
		end
		task.wait(1)
	end
	for _, f in figurants do
		f:Destroy()
	end
	for _, j in presents do
		if j.Parent then
			j:SetAttribute("Danse", nil)
			j:SetAttribute("Pose", nil)
			deshabiller(j)
			DEHORS.deposer(j, LOBBY, true)
			vitesse(j, CONFIG.VitesseHub)
			effetClient:FireClient(j, "fete", nil)
		end
	end
end

local numeroManche = 0
local function jouerManche(joueurs, rng, maison)
	numeroManche += 1
	-- Seul, tu es le raton contre un chasseur joué par l'ordinateur ; ou le chasseur, si tu l'as demandé, contre une bande jouée par l'ordinateur.
	-- À plusieurs, c'est lui aussi, de temps en temps, si personne ne demande le rôle. Jamais à cinq : il n'y a que quatre places de raton.
	local proprio = nil
	local tire, roulette = Partie.tirage(joueurs, etat, numeroManche, rng)
	if not tire then
		proprio = Partie.creerBot(joueurs)
	else
		proprio = table.remove(joueurs, tire)
		etat[proprio].dernierCerf = numeroManche
		consommer(proprio, "ticket")
	end
	local complices = proprio and Partie.creerComplices(joueurs) or {} -- à un ou deux ratons, l'ordinateur complète la bande
	local bande = table.clone(joueurs)
	table.move(complices, 1, #complices, #bande + 1, bande)
	manche = {
		complices = complices,
		proprio = proprio,
		intrus = {}, -- [joueur] = "actif", "choix" (pris, il peut se relever), "attrape" (éliminé) ou "parti" ; "aterre" si CaptureDirecte est coupé
		ordre = table.clone(bande),
		gains = {},
		parts = {}, -- [joueur] = la valeur qu'il a sortie
		maison = maison,
		essai = #joueurs == 0 and #complices == 0, -- le cerf seul en Studio : la manche dure quand même
		prochaineFrappe = os.clock() + CONFIG.DelaiProprio,
		reveil = 0,
		sonne = -math.huge, -- jusqu'à quand le cerf est sonné
		repit = -math.huge, -- jusqu'à quand il ne peut plus l'être
		pause = 0, -- laisse finir le dernier jumpscare avant le bilan
	}
	manche.lieu, manche.diff = Partie.lieu, Partie.diff
	manche.fin = os.clock() + manche.diff.duree + CONFIG.Intro
	tableau:SetAttribute("Lieu", manche.lieu) -- avant le reste : les écrans y lisent qui chasse
	tableau:SetAttribute("EnManche", true)
	tableau:SetAttribute("Alarme", nil)

	-- Les ratons arrivent par la rue, devant la porte d'entrée ; le cerf dort dans une pièce du fond, à l'opposé.
	local pieceCerf, fond = 1, {}
	for i = 1, C * R do
		if colRang(i) ~= 2 and centre(i).Z < -28 then
			table.insert(fond, i)
		end
	end
	pieceCerf = fond[rng:NextInteger(1, #fond)]
	manche.apparitionProprio = CFrame.new(CONFIG.large(centre(pieceCerf)) + V(0, 3, 0))

	for k, j in bande do
		manche.intrus[j] = "actif"
		placer(j, CFrame.lookAlong(V((k - (#bande + 1) / 2) * 4, 3.4, 83), -Vector3.zAxis))
		Partie.poser(j, CFrame.lookAlong(V((k - (#bande + 1) / 2) * 4, 3.4, 83), -Vector3.zAxis), CONFIG.Intro + 3)
		etat[j].endurance, etat[j].prochainBruit, etat[j].bouge = 100, 0, false
		etat[j].energie, etat[j].chaussettes = consommer(j, "energie"), consommer(j, "chaussettes")
		habiller(j, "intrus")
		Partie.preparerJoueur(j, true)
		changerAllure(j, "marche")
		direRole(j, "")
		if #joueurs == 1 and type(proprio) ~= "table" then
			etat[j].releves = (etat[j].releves or 0) + CONFIG.ReleveSeul -- seul face à un vrai joueur
		end
		etape(j, 2, "Premiere manche lancee")
	end
	if proprio then
		placer(proprio, manche.apparitionProprio)
		vitesse(proprio, 0)
		habiller(proprio, "proprio")
		Partie.preparerJoueur(proprio, false)
		tableauElectrique(maison, pieceCerf)
		direRole(proprio, "")
		etape(proprio, 2, "Premiere manche lancee")
		effetClient:FireClient(proprio, "role", Partie.chasseur().nom:upper(), Partie.chasseur().accueil, roulette)
		Partie.debuter(manche)
	end
	ambiance(maison)

	-- Les pièces : autour de repères semés dans chaque pièce, dans les couloirs, à l'étage, à la cave et dehors.
	local lieux = table.clone(maison.dehors)
	maison.passages = {} -- les deux bouts de l'escalier, en bas et en haut
	for _, z in { 0, -25 } do
		for y = 3, manche.lieu == "backrooms" and 3 or 15, 12 do
			table.insert(maison.passages, CONFIG.large(V(-10.3, y, z)))
		end
	end
	for _, l in maison.ailleurs do
		table.insert(lieux, l)
	end
	for i = 1, C * R do
		for _, x in { -9, 0, 9 } do
			for _, z in { -9, 0, 9 } do
				table.insert(lieux, CONFIG.large(centre(i) + V(x, 0, z)) + V(rng:NextNumber(-2, 2), 0, rng:NextNumber(-2, 2)))
			end
		end
	end
	for _, x in { -30, -8, 8, 30 } do -- l'étage : les chambres et la galerie
		for _, z in { -92, -70, -48, -26, -4 } do
			table.insert(lieux, V(x + rng:NextNumber(-2, 2), 15, z))
		end
	end
	Partie.semer(lieux, CONFIG.Objets[math.clamp(#bande, 1, #CONFIG.Objets)] + manche.diff.objets, rng, manche.apparitionProprio.Position)
	for _, j in joueurs do
		effetClient:FireClient(j, "role", CONFIG.Lieux[manche.lieu].nom, (maison.plan and CONFIG.Plans[maison.plan].nom:gsub("^%l", string.upper) .. ", " or "") .. manche.diff.nom:lower() .. ". Tiens " .. manche.diff.duree // 60 .. " min" .. (manche.diff.duree % 60 > 0 and " " .. manche.diff.duree % 60 or "") .. ", ramasse le plus de pièces possible." .. (type(proprio) == "table" and " Chasseur niveau " .. proprio:GetAttribute("Niveau") .. "." or ""), roulette)
	end
	preparerTiroirs(maison, rng)

	-- Des choses à lancer un peu partout.
	local noms = { "Vase", "Casserole", "Canard", "Reveil", "Citrouille" }
	rng:Shuffle(noms)
	for i = 1, C * R do
		local couloir = colRang(i) == 2
		local p = CONFIG.large(centre(i)) + V(couloir and rng:NextNumber(-3, 3) or rng:NextNumber(-9, 9), 0.75, rng:NextNumber(-3, 3))
		creerProjectile(noms[i % #noms + 1], CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), maison)
	end
	local rondes = table.clone(lieux)
	for i = 1, C * R do
		table.insert(rondes, CONFIG.large(centre(i)) + V(0, 3, 0))
	end
	if type(proprio) == "table" or #complices > 0 then -- la carte des bots, tissée pendant l'avance des ratons
		local m = manche
		task.spawn(function()
			local ok, nav = pcall(Partie.plans.tisser, maison, function() -- ce qui bouge n'est pas un mur
				local t = {}
				for _, etiquette in { "CerfBot", "Complice" } do
					for _, x in game:GetService("CollectionService"):GetTagged(etiquette) do
						table.insert(t, x)
					end
				end
				for _, j in Players:GetPlayers() do
					table.insert(t, j.Character)
				end
				return t
			end)
			if ok and manche == m then
				m.nav = nav
				nav.preparer(Partie.depart)
			elseif not ok then
				warn("Carte des bots : " .. tostring(nav))
			end
		end)
	end
	for _, j in complices do
		task.spawn(Partie.piloterComplice, j, manche, rondes)
	end
	if type(proprio) == "table" then
		for i = 1, C * R do -- sa ronde : toutes les pièces, le couloir, le jardin
			table.insert(lieux, CONFIG.large(centre(i)) + V(0, 3, 0))
		end
		local x, z = C * T / 2, R * T / 2 -- et dehors : le jardin de derrière, le devant de la maison, la rue
		maison.promenade = { V(-24, 3, -z - 18), V(26, 3, -z - 16), V(0, 3, -z - 21), V(-18, 3, z + 9), V(18, 3, z + 9), V(0, 3, z + 26) }
		for k, p in maison.promenade do
			maison.promenade[k] = CONFIG.large(p)
		end
		task.spawn(Partie.piloter, proprio, manche, lieux)
	end

	local dernierPas = {} -- [racine] = quand elle pourra de nouveau faire grincer une latte
	local prochainRale = os.clock() + CONFIG.DelaiProprio
	while true do
		local pp = proprio and racine(proprio)
		Partie.tic()
		local cerfMuet = proprio and proprio:GetAttribute("Embuscade")
		if pp and not cerfMuet and os.clock() > prochainRale then
			prochainRale = os.clock() + rng:NextNumber(6, 13)
			jouerSon(Partie.chasseur().sons[rng:NextNumber() < 0.65 and 1 or 2], pp.Position, 1)
		end
		local function grince(h) -- marche-t-il sur une latte ? pas deux fois en une seconde
			local v = h.AssemblyLinearVelocity
			if os.clock() > (dernierPas[h] or 0) and Vector2.new(v.X, v.Z).Magnitude > 5 then
				for _, l in maison.lattes do
					local d = h.Position - l
					if math.abs(d.X) < 1.9 and math.abs(d.Z) < 1.6 and d.Y > 0 and d.Y < 7 then
						dernierPas[h] = os.clock() + 1.1
						jouerSon("parquet", l, 1)
						return true
					end
				end
			end
			return false
		end
		if pp and not cerfMuet then
			grince(pp)
		end
		for j, s in manche.intrus do
			local h = racine(j)
			local e = etat[j]
			if h and s == "actif" and grince(h) then
				bruit(j, CONFIG.PorteeBruit.latte)
			end
			local distance = (pp and h) and (h.Position - pp.Position).Magnitude or math.huge
			if e and e.cache and os.clock() > e.cacheFin then -- on n'attend pas la fin dans une armoire
				local ici = e.cache.Position
				sortirArmoire(j)
				jouerSon("tiroir", ici, 0.8)
				bruit(j, CONFIG.PorteeBruit.tiroir)
				alerte({ j }, "Plus d'air ! Tu as dû sortir", SANG, 2)
			end
			if e and h and s == "actif" then
				majCourse(j, e, h)
				-- Bord rouge : de plus en plus vif quand il approche (paliers, pour ne pas inonder le réseau).
				local niveau = distance < CONFIG.PorteeDanger and 0.3 + math.floor(distance / CONFIG.PorteeDanger * 7) / 10 or 1
				j:SetAttribute("Danger", niveau)
			end
		end
		local libres, vrais, actif, attend = 0, 0, nil, false
		for j, s in manche.intrus do
			libres += (s == "actif" or s == "aterre") and 1 or 0
			vrais += (s == "actif" or s == "aterre") and (type(j) ~= "table" or #joueurs == 0) and 1 or 0 -- sans vrai raton debout, c'est fini : les copains ne jouent pas seuls
			actif = s == "actif" and j or actif
			attend = attend or s == "choix" -- pris, mais il peut encore se relever
		end
		if libres == 1 and actif and type(actif) ~= "table" and proprio and #manche.ordre >= 2 and not manche.dernier and not attend then
			dernierSurvivant(actif, proprio.Character)
		end
		local reste = math.max(0, math.ceil(manche.fin - os.clock()))
		tableau:SetAttribute("Reste", reste)
		if reste <= manche.diff.duree / 3 and reste > 0 and not manche.alarme then
			alarmer(maison)
		end
		if manche.victoire or manche.perdue or vrais == 0 and not attend and not manche.essai or reste <= 0 or (proprio and not proprio.Parent) then
			break
		end
		task.wait(0.1)
	end

	manche.finie = true -- plus de capture pendant qu'on attend la fin du dernier jumpscare
	local survivants, debout = {}, 0
	for j, s in manche.perdue and {} or manche.intrus do
		if s == "actif" and j.Parent and racine(j) then
			table.insert(survivants, j)
			debout += (type(j) ~= "table" or #joueurs == 0) and 1 or 0
		end
	end
	local intrusGagnent, reste = debout > 0, tableau:GetAttribute("Reste") or 0
	manche.victoire = intrusGagnent -- lu par le bot : il est dans le film
	if intrusGagnent then
		Partie.fuir(manche)
	end
	task.wait(math.max(0, manche.pause - os.clock()))
	Partie.solder(manche)
	if proprio and proprio.Parent and not intrusGagnent then
		gagner(proprio, CONFIG.Gains.ProprioGagne, "victoire")
	end
	for _, j in survivants do
		if j.Parent and etat[j] and (manche.parts[j] or 0) > 0 then -- resté caché sans rien ramasser : pas de prime
			gagner(j, CONFIG.Gains.Victoire + (#survivants == 1 and #manche.ordre > 1 and CONFIG.Gains.Dernier or 0), "victoire")
			if not etat[j].pris then
				gagner(j, CONFIG.Gains.Intact, "intact")
			end
		end
	end
	annoncer(intrusGagnent and "Les voleurs gagnent !" or Partie.chasseur().nom .. " gagne !")

	local bilans, gagnants, perdants = {}, {}, {}
	local argent, parts = 0, manche.parts
	for _, n in parts do
		argent += n
	end
	local participants, surnoms = {}, nil
	for _, j in joueurs do
		if manche.intrus[j] ~= "parti" then -- qui a quitté reste tranquille au hall
			table.insert(participants, j)
		end
	end
	if proprio and type(proprio) ~= "table" then
		table.insert(participants, proprio)
	end
	for _, j in participants do
		Economie.quete(j, "manche", 1)
	end
	surnoms = Partie.surnoms(participants)
	for _, j in participants do
		if j.Parent then
			sortirArmoire(j)
			Partie.ranger(j)
			local tenu = table.find(survivants, j) ~= nil
			local gagne = tenu or j == proprio and not intrusGagnent
			local vide = tenu and (parts[j] or 0) == 0
			local gains, moi = manche.gains[j] or 0, nil
			for _, x in surnoms do -- son surnom de la nuit
				moi = moi or x:sub(1, #j.DisplayName + 3) == j.DisplayName .. " : " and x:sub(#j.DisplayName + 4) or nil
			end
			bilans[j] = { -- une ligne posée sur l'image pendant quelques secondes (UI.resultat) : ni écran, ni bouton
				titre = vide and "Vivant, mais les poches vides" or tenu and "Tu as tenu" or j == proprio and (gagne and "La nuit est à toi" or "Ils t'ont échappé") or not intrusGagnent and reste > 0 and "Pris à " .. reste .. " s de la fin" or "Les autres sont sortis sans toi",
				gagne = gagne,
				camp = (tenu or j == proprio and intrusGagnent) and "raton" or "cerf",
				butin = j ~= proprio and #bande > 1 and "Pièces : " .. argent .. ", dont " .. (parts[j] or 0) .. " à toi" or "Pièces : " .. argent,
				gains = gains, surnom = moi,
				voleurs = intrusGagnent, chasseur = proprio and type(proprio) ~= "table" and proprio.DisplayName or Partie.chasseur().nom, qui = select(2, Partie.chasseur()), fete = false,
				vip = etat[j] ~= nil and etat[j].passes.vip == true,
			}
			if j ~= proprio and not vide then
				bilans[j].nuits, bilans[j].record = Economie.nuits(j, tenu)
				bilans[j].meilleur, bilans[j].battu = Economie.record(j, parts[j] or 0)
			end
			if gagne then
				table.insert(gagnants, j)
			else
				table.insert(perdants, j)
			end
			etape(j, 3, "Premiere manche finie")
			if j ~= proprio and not etat[j].bouge then -- parti boire un verre : les parties continuent sans lui
				j:SetAttribute("EnFile", nil)
			end
			direRole(j, "")
			j:SetAttribute("Danger", 1)
		end
	end
	Partie.retirerComplices(manche)
	manche = nil
	tableau:SetAttribute("EnManche", nil)
	tableau:SetAttribute("Alarme", nil)
	maison.dossier:Destroy()
	table.clear(actions)
	if type(proprio) == "table" then
		Partie.retirerBot(proprio)
	end
	for _, j in participants do
		if j.Parent then
			DEHORS.deposer(j, LOBBY, #gagnants == 0) -- à la fête, on ne le lâche qu'au retour
			vitesse(j, CONFIG.VitesseHub)
			if #gagnants == 0 then
				deshabiller(j) -- pas de fête : on se change tout de suite
			end
		end
	end
	for j, bilan in bilans do -- avant la fête : il se lit par-dessus
		if j.Parent then
			bilan.fete = #gagnants > 0
			effetClient:FireClient(j, "resultat", bilan)
		end
	end
	feter(gagnants, perdants, proprio, type(proprio) == "table")
end

---------------------------------------------------------------- Joueurs

local place = nil -- décor de la place, posé plus bas par Hub
Economie = require(script.Parent:WaitForChild("Economie"))({
	CONFIG = CONFIG, etat = etat, rgb = rgb, racine = racine, eclat = eclat, alerte = alerte, flux = flux, gagner = gagner, etape = etape, effetClient = effetClient,
	rhabiller = function(joueur)
		if not joueur:GetAttribute("EnPartie") then
			etat[joueur].essai = nil
			deshabiller(joueur)
		end
	end,
	afficherClassement = function(liste)
		local lignes = { "TOP VOLEURS", "" }
		for k = 1, math.min(8, #liste) do
			table.insert(lignes, k .. ". " .. liste[k].nom .. "   $" .. liste[k].total)
		end
		if place then
			place.classement.Text = table.concat(lignes, "\n")
		end
	end,
})

Salon = require(script.Parent:WaitForChild("Salon"))({
	CONFIG = CONFIG, tableau = tableau, racine = racine, pret = pret, alerte = alerte, VIOLET = rgb(168, 92, 255),
	manche = function()
		return manche
	end,
})

Partie.plans = Salon -- le plan de chaque lieu
local function surPersonnage(joueur, perso)
	local humanoide = perso:WaitForChild("Humanoid")
	humanoide.Died:Connect(function()
		if manche and (manche.intrus[joueur] == "actif" or manche.intrus[joueur] == "aterre") then
			attraper(joueur) -- un raton qui meurt (ou se réinitialise) est attrapé
		end
	end)
	perso:WaitForChild("HumanoidRootPart")
	task.wait() -- laisse Roblox finir de placer le personnage avant de le déplacer
	if manche and manche.proprio == joueur then
		placer(joueur, manche.apparitionProprio)
		vitesseProprio()
		habiller(joueur, "proprio")
	elseif manche and not manche.finie and (manche.intrus[joueur] == "choix" or manche.intrus[joueur] == "actif") then
		-- Personnage réinitialisé : il repart loin du chasseur, ou il attend sous la carte de choisir. Pas au hub.
		placer(joueur, CFrame.new(Partie.loin(manche) + V(0, 3, 0)))
		habiller(joueur, "intrus")
		changerAllure(joueur, "marche")
		if manche.intrus[joueur] == "choix" then
			teleporter(joueur, CFrame.new(0, -200, 0))
			racine(joueur).Anchored = true
		end
	else
		deshabiller(joueur)
		DEHORS.deposer(joueur, LOBBY, true)
	end
end

local function accueillir(joueur)
	camera(joueur, false)
	joueur.DevEnableMouseLock = false -- Maj sert à courir
	joueur.CameraMaxZoomDistance = 20
	local stats = Instance.new("Folder")
	stats.Name = "leaderstats"
	local pieces = Instance.new("IntValue")
	pieces.Name = "Pièces"
	pieces.Parent = stats
	stats.Parent = joueur
	local total = Instance.new("IntValue")
	total.Name = "Butin"
	total.Parent = stats
	local e = { pieces = pieces, total = total, chargeOk = false, possede = {}, equipe = {}, stock = {}, passes = {}, attente = {}, recus = {}, reglages = {}, codes = {}, faits = {}, nuit = {}, etape = 0, endurance = 100, prochainBruit = 0, classe = CLASSES[math.random(#CLASSES)], preference = "auto" }
	etat[joueur] = e
	joueur:SetAttribute("Classe", e.classe)
	joueur:SetAttribute("Preference", e.preference)
	joueur:SetAttribute("Admin", Partie.estAdmin(joueur) or nil)
	Salon.accueillir(joueur)
	task.spawn(function() -- la tête de son avatar arrive de Roblox en une seconde ou deux ; d'ici là, la tête sculptée
		if DEHORS.survivants.demander(joueur) and tenues[joueur] and tenues[joueur][1] ~= "proprio" and not joueur:GetAttribute("Cache") then
			changerTenue(joueur, tenues[joueur])
		end
	end)
	-- La fiche arrive en tâche de fond : on peut se promener en l'attendant.
	task.spawn(function()
		Economie.charger(joueur)
		if etat[joueur] == e then
			joueur:SetAttribute("Preference", e.preference)
			joueur:SetAttribute("FicheChargee", e.chargeOk)
			if e.reglages.tuto and not e.accueilli then -- déjà venu : il joue d'office. Un nouveau lit d'abord sa page
				e.accueilli = true
				joueur:SetAttribute("EnFile", true)
			end
			if joueur:GetAttribute("EnPartie") ~= true then
				joueur:SetAttribute("Classe", e.classe)
				deshabiller(joueur)
			end
		end
	end)
	etape(joueur, 1, "Arrivee sur la place")
	joueur.CharacterAdded:Connect(function(perso)
		surPersonnage(joueur, perso)
	end)
	joueur.CharacterAppearanceLoaded:Connect(function(perso)
		if tenues[joueur] then -- vêtements arrivés après le déguisement : on les cache aussi
			voiler(perso, true, perso:FindFirstChild("Deguisement"))
		end
	end)
	joueur.CharacterRemoving:Connect(function()
		sortirArmoire(joueur)
		Partie.lacher(joueur)
	end)
	if joueur.Character then
		task.spawn(surPersonnage, joueur, joueur.Character)
	end
end
Players.PlayerAdded:Connect(accueillir)
for _, joueur in Players:GetPlayers() do
	task.spawn(accueillir, joueur) -- arrivé pendant la construction du décor
end

Players.PlayerRemoving:Connect(function(joueur)
	sortirArmoire(joueur)
	if manche and manche.intrus[joueur] then -- parti en pleine manche : la moitié de ses pièces reste par terre, les autres continuent
		Partie.lacher(joueur)
		Partie.reveler(joueur)
		manche.intrus[joueur] = "parti"
		if not manche.finie then
			Economie.nuits(joueur, false)
		end
	end
	tenues[joueur] = nil
	DEHORS.survivants.oublier(joueur)
	Economie.partir(joueur)
	etat[joueur] = nil
end)

-- « Quitter la partie » du menu pause, pour les ratons : la moitié de ses pièces tombe, la manche continue. Sans le cerf il n'y a plus de partie.
game:GetService("ReplicatedStorage").PasChezMoi.Action.OnServerEvent:Connect(function(joueur, quoi)
	local s = manche and manche.intrus[joueur]
	if quoi == "sortir" then -- sauter ou courir dans une cachette
		sortirArmoire(joueur)
	elseif quoi == "vu" and etat[joueur] and manche and os.clock() >= (etat[joueur].choixA or 0) then -- son écran a fini de montrer la capture : inutile de le laisser dans le noir
		if s == "choix" then
			DEHORS.choisir(joueur)
		elseif s == "attrape" and etat[joueur].rentrer then
			etat[joueur].rentrer()
			if manche.pauseDe == joueur then
				manche.pause = os.clock() + 0.2
			end
		end
	end
	if (quoi == "reanimer" or quoi == "fantome") and s == "choix" and etat[joueur] and etat[joueur].tempsMort then
		DEHORS.trancher(joueur, quoi == "reanimer")
		return
	end
	if quoi ~= "abandonner" or not etat[joueur] or manche.finie or s ~= "actif" and s ~= "aterre" and s ~= "choix" then
		return
	end
	sortirArmoire(joueur)
	Partie.lacher(joueur)
	Partie.reveler(joueur)
	Partie.ranger(joueur)
	manche.intrus[joueur] = "parti"
	Economie.nuits(joueur, false)
	quitterMaison(joueur, 0.2, function()
		joueur:SetAttribute("Danger", 1)
		direRole(joueur, "")
	end)
end)

-- Accès de test, seulement dans Studio (les tests MCP ne voient pas les variables de ce script).
if RunService:IsStudio() then
	local test = Instance.new("BindableFunction")
	test.Name = "TestPasChezMoi"
	test.OnInvoke = function(action, nom)
		if action == "etat" then
			if not manche then
				return { manche = false }
			end
			local intrus = {}
			for j, s in manche.intrus do
				intrus[j.Name] = s
			end
			return { manche = true, argent = manche.argent, intrus = intrus, proprio = manche.proprio and manche.proprio.Name }
		elseif action == "aller" then -- nom = { joueur, CFrame } : déplacement que le contrôle des triches accepte
			teleporter(nom[1], nom[2])
		elseif action == "attraper" then
			attraper(Players:FindFirstChild(nom))
			return true
		elseif action == "dernier" then -- nom = { joueur, personnage montré en rouge }
			dernierSurvivant(nom[1], nom[2])
		elseif action == "fete" then -- nom = { gagnants, perdants, chasseur }
			feter(nom[1], nom[2], nom[3])
		elseif action == "donner" then -- nom = { joueur, article }
			etat[nom[1]].stock[nom[2]] = 1
		elseif action == "ecrouler" then -- nom = joueur : son corps devient mou là où il est
			local corps = corpsDe(nom)
			corpsMou(corps:Clone(), corps:GetPivot(), manche and manche.maison.dossier or workspace, V(8, 18, 0))
		elseif action == "lancer" then -- nom = { joueur, objet, direction }
			nom[1]:SetAttribute("Projectile", nom[2])
			frapper(nom[1], nom[3])
		elseif action == "pouvoir" then -- nom = { joueur, numéro }
			Partie.pouvoir(nom[1], nom[2])
		elseif action == "essai" then -- la manche continue même sans raton libre
			manche.essai = true
		elseif action == "cerf" then -- nom = joueur ou nil : seul en Studio, il passe d'un camp à l'autre
			manche.proprio, manche.reveil = nom, 0
		elseif action == "degats" then -- nom = { joueur, cœurs }
			etat[nom[1]].invulnerable = 0
			return Partie.degats(nom[1], nom[2])
		elseif action == "relever" then -- nom = joueur, pris
			relever(nom)
		elseif action == "choisirCerf" then -- nom = { faux joueurs, faux états, manche }
			return Partie.choisirCerf(nom[1], nom[2], nom[3], Random.new(1))
		elseif action == "finRepit" then
			manche.repit = 0
		elseif action == "skin" then -- nom = { joueur, rôle, numéro }
			nom[1]:SetAttribute("Classe", nom[3] or nom[1]:GetAttribute("Classe"))
			habiller(nom[1], nom[2])
		elseif action == "aPortee" then -- nom = { CFrame du frappeur, position visée }
			return aPortee(nom[1], nom[2], {})
		elseif action == "declencher" then -- nom = { joueur, invite } : comme si le joueur appuyait sur E
			local f = actions[nom[2]]
			if f and nom[2].Enabled then
				f(nom[1])
			end
			return f ~= nil
		end
	end
	test.Parent = game:GetService("ServerStorage")
end

---------------------------------------------------------------- Le hall (module Hub) et la file (module Salon)

place = DEHORS.place({ CONFIG = CONFIG, HUB = HUB, lieux = CONFIG.Lieux, decor = decor, bloc = bloc, lumiere = lumiere, panneau = panneau, creerCorps = creerCorps, effetClient = effetClient, exposer = Partie.exposer, habiller = Salon.habillerHall, voter = function(joueur, lieu)
	DEHORS.voter(joueur, "Lieu", lieu)
end })
DEHORS.roue = place.roue
Partie.alleger(decor.Hub)
Salon.animer(decor, effetClient, jouerSon)
Partie.vieillir(decor)

---------------------------------------------------------------- Boucle des manches

-- La prochaine maison est construite d'avance : on la voit depuis la place et le départ n'attend pas.
local function preparerMaison()
	local rng = Random.new()
	local maison = construireMaison(genererPlan(rng), rng)
	Partie.decharge(maison)
	Partie.decorer("manoir")
	return rng, maison
end
function DEHORS.tenter(joueurs, rng, maison) -- dans une fonction à part : ce script a presque ses 200 variables
	Salon.fermer()
	local ok, err = pcall(jouerManche, joueurs, rng, maison)
	if not ok then -- une erreur ne doit pas laisser le serveur sans partie : tout le monde rentre, et on recommence
		warn("Manche interrompue : " .. tostring(err))
		local bot = manche and type(manche.proprio) == "table" and manche.proprio
		if manche then
			manche.finie = true
			Partie.retirerComplices(manche)
		end
		manche = nil
		tableau:SetAttribute("EnManche", nil)
		tableau:SetAttribute("Alarme", nil)
		maison.dossier:Destroy()
		table.clear(actions)
		if bot then
			Partie.retirerBot(bot)
		end
		for _, j in tousLesJoueurs() do
			if j:GetAttribute("EnPartie") and racine(j) then
				pcall(sortirArmoire, j)
				pcall(Partie.ranger, j)
				racine(j).Anchored = false
				j:SetAttribute("Danse", nil)
				j:SetAttribute("Cache", nil)
				placer(j, LOBBY)
				deshabiller(j)
				vitesse(j, CONFIG.VitesseHub)
			end
		end
		alerte(tousLesJoueurs(), "Un souci a coupé la partie. On repart !", nil, 4)
	end
end
function DEHORS.regler(joueurs, maison, rng) -- un lieu qui rate ne doit pas figer le serveur sur « départ dans 1 s » : on repart au manoir
	local ok, err = pcall(Partie.regler, joueurs, maison, rng)
	if not ok then
		warn("Lieu impossible : " .. tostring(err))
		task.delay(6, alerte, joueurs, "Ce lieu est en panne : on joue au manoir", nil, 6)
		task.delay(13, alerte, joueurs, tostring(err):sub(-70), nil, 10) -- de quoi le réparer, sur une capture d'écran
		maison.dossier:Destroy()
		table.clear(actions)
		rng, maison = preparerMaison()
		ok, err = pcall(Partie.regler, joueurs, maison, rng, "manoir")
		if not ok then
			warn("Manoir impossible : " .. tostring(err))
		end
	end
	return ok, rng, maison
end
local rng, maison = preparerMaison()

while true do
	local joueurs, besoin = Salon.file(), Salon.besoin()
	tableau:SetAttribute("Prevu", #joueurs > 0 and Partie.prevu(joueurs) or nil)
	Partie.annoncerChances(joueurs, etat, numeroManche + 1)
	if #joueurs < besoin then
		Salon.chercherAilleurs(joueurs)
		task.wait(0.4)
		continue
	end
	-- Si trop de monde sort pendant le compte à rebours, on annule. Tous prêts : on n'attend plus.
	local t = tableau:GetAttribute("Presse") and 2 or CONFIG.Entracte[#joueurs == 1 and "seul" or "plusieurs"]
	while t > 0 and #joueurs >= besoin do
		if #joueurs == 1 and joueurs[1]:GetAttribute("Occupe") and not tableau:GetAttribute("Presse") then -- seul, il a le temps de lire
			tableau:SetAttribute("Depart", nil)
			task.wait(0.3)
		else
			t = Salon.prets(joueurs) and math.min(t, CONFIG.Entracte.pret) or t
			tableau:SetAttribute("Depart", t)
			task.wait(1)
			t -= 1
		end
		joueurs = Salon.file()
		tableau:SetAttribute("Prevu", Partie.prevu(joueurs))
		Partie.annoncerChances(joueurs, etat, numeroManche + 1)
	end
	tableau:SetAttribute("Depart", nil)
	tableau:SetAttribute("Presse", nil)
	for _, j in joueurs do
		j:SetAttribute("Pret", nil)
	end
	if #joueurs < besoin then
		continue
	end
	-- Fondu au noir avant la téléportation, puis on repart avec ceux qui sont encore là.
	for _, j in joueurs do
		effetClient:FireClient(j, "fondu", CONFIG.DureeDepart)
	end
	local noir = os.clock()
	local pret
	pret, rng, maison = DEHORS.regler(joueurs, maison, rng) -- la maison change de lieu pendant que l'écran est noir
	task.wait(math.max(0.1, CONFIG.DureeDepart - os.clock() + noir))
	for k = #joueurs, 1, -1 do
		if not (joueurs[k].Parent and racine(joueurs[k])) then
			table.remove(joueurs, k)
		end
	end
	if not pret or #joueurs < besoin then
		for _, j in joueurs do
			effetClient:FireClient(j, "fondu", 0) -- plus assez de monde : on rallume
		end
		maison.dossier:Destroy() -- son lieu est déjà décoré : une neuve, sinon le prochain choix serait ignoré
		table.clear(actions)
		rng, maison = preparerMaison()
		continue
	end
	DEHORS.tenter(joueurs, rng, maison)
	rng, maison = preparerMaison()
	task.wait(3)
end
