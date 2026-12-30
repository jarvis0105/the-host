-- Trash Bandits — tout le décor construit en blocs : la place, et le kit de meubles de la maison (à la fin). À mettre dans ServerScriptService (ModuleScript nommé Hub).
-- Le hub : une seule grande salle de manoir, cent studs sur soixante-dix, trente de haut. On y arrive face au nord : la porte de la maison entre deux escaliers, la galerie et le vitrail au-dessus.
-- À l'ouest la boutique, à l'est la garde-robe, les tâches et le classement, au sud le feu. Une statue par chasseur : on y vote pour son lieu. Rien d'autre : pas de bibelots.
-- Les boîtes posées par `objet` laissent la place aux objets sculptés (Salon.habillerHall) et ne gardent que leurs collisions.
-- Le script Maison lui passe ses outils dans `o` ; renvoie { classement = l'étiquette du panneau }.
local function place(o)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local Cy, Bo, DEBOUT = Enum.PartType.Cylinder, Enum.PartType.Ball, CFrame.Angles(0, 0, math.rad(90))
	local NOYER, SOMBRE, NOIR, VELOURS, GALON, LAITON, FLAMME = C(84, 50, 34), C(50, 31, 24), C(22, 20, 22), C(54, 22, 25), C(120, 94, 52), C(168, 128, 62), C(255, 178, 84)
	local MACHINE = Font.new("rbxasset://fonts/families/SpecialElite.json")
	local L, P, H, GAL, PAS, GIRON = 50, 35, 30, 10.5, 0.6, 1.1 -- demi-largeur, demi-profondeur, hauteur ; plancher de la galerie, hauteur et profondeur d'une marche
	local d, groupes = Instance.new("Folder"), {}
	d.Name = "Hub"
	local centre = CFrame.new(o.HUB + V(0, 0, 15))
	local function ici(x, y, z, angle)
		return centre * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(angle or 0), 0)
	end
	local function b(taille, cf, couleur, matiere, forme)
		local p = o.bloc(d, taille, cf.Position, couleur, matiere, "Hub", forme)
		p.CFrame, p.CastShadow = cf, taille.Magnitude > 5 and matiere ~= M.Neon
		return p
	end
	local function vu(...) -- décor pur : ni choc, ni ombre
		local p = b(...)
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		return p
	end
	local function lueur(cf, portee, force, couleur, nom) -- une lumière sans lampe visible ; « LueurBougie » : le script Menu la fait trembler
		local p = vu(V(0.3, 0.3, 0.3), cf, couleur or FLAMME, M.Neon)
		p.Transparency = 1
		o.lumiere(p, portee, nom and force or force * 0.6, couleur or FLAMME).Name = nom or "LueurBougie" -- les flammes éclairent peu, la lune davantage
		return p
	end
	-- Un objet sculpté, et sa boîte en attendant. `ailleurs` : les autres exemplaires. `leger` : sans collision.
	local function objet(nom, cf, echelle, taille, couleur, ailleurs, leger)
		local boites = {}
		for k, q in { cf, table.unpack(ailleurs or {}) } do
			boites[k] = (leger and vu or b)(taille, q * CFrame.new(0, taille.Y / 2, 0), couleur or NOYER, M.Wood)
		end
		table.insert(groupes, { nom, cf, echelle or V(1, 1, 1), boites, ailleurs })
		return boites[1]
	end
	local function ouvrePage(part, titre, page)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText, prompt.Style = titre, titre, Enum.ProximityPromptStyle.Custom
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 13, false, part
		prompt.Triggered:Connect(function(joueur)
			o.effetClient:FireClient(joueur, "menu", page)
		end)
	end
	local function ecriteau(cf, l, h, texte, px, couleur, fond) -- une planche sombre, un filet de laiton, des lettres de machine à écrire. Regarde +Z
		local e = o.panneau(d, V(l, h, 0.3), Vector3.zero, fond or C(38, 25, 20), texte, px)
		e.FontFace, e.TextColor3, e.Parent.Brightness = MACHINE, couleur or C(255, 206, 132), 1.6
		e.Parent.Parent.CFrame = cf
		for _, s in { -1, 1 } do
			vu(V(l + 0.5, 0.22, 0.5), cf * CFrame.new(0, s * h / 2, 0), LAITON, M.Metal)
			vu(V(0.22, h, 0.5), cf * CFrame.new(s * (l / 2 + 0.1), 0, 0), LAITON, M.Metal)
		end
		return e
	end
	local function peinture(cf, nom, l) -- une toile de CONFIG.Tableaux, large de l ; posée avec son cadre et sa lampe quand les objets sculptés sont là
		table.insert(groupes, { toile = nom, cf = cf * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, math.pi, 0), l = l })
	end
	local function statue(role, numero, chasseur, cf, taille, pnj) -- pnj : qui il est dans CONFIG.Pnj, donc ce qu'il raconte
		local m = o.creerCorps(role, numero, nil, nil, chasseur)
		if m then -- seul le bassin est fixé : le script client les fait respirer
			m:ScaleTo(m:GetScale() * taille)
			m.HumanoidRootPart.Anchored = true
			m:AddTag("Statue")
			m:SetAttribute("Pnj", pnj)
			m:PivotTo(cf * CFrame.new(0, m:GetAttribute("Bas") * taille, 0))
			m.Parent = d
		end
	end

	---------------------------------------------------------------- Sol, murs, plafond

	for k = 0, 6 do -- un parquet large, chaque lame d'un ton
		b(V(L * 2, 0.6, 9.96), ici(0, 0, -30 + k * 10), SOMBRE:Lerp(NOYER, 0.25 + k * 37 % 5 * 0.12), M.WoodPlanks).Reflectance = 0.05
	end
	local PAPIER = C(58, 40, 36)
	for _, s in { -1, 1 } do
		b(V(L * 2 + 1.6, H + 1, 0.8), ici(0, H / 2, s * (P + 0.4)), PAPIER, M.WoodPlanks)
		b(V(0.8, H + 1, P * 2), ici(s * (L + 0.4), H / 2, 0), PAPIER, M.WoodPlanks)
	end
	b(V(L * 2 + 2, 0.8, P * 2 + 2), ici(0, H + 0.4, 0), SOMBRE, M.WoodPlanks)
	local POUTRE = NOYER:Lerp(NOIR, 0.4)
	for _, z in { -25, -10, 6, 22 } do
		b(V(L * 2, 1.5, 1.3), ici(0, H - 0.7, z), POUTRE, M.Wood)
	end
	for _, x in { -34, -12, 12, 34 } do
		b(V(1, 1, P * 2), ici(x, H - 0.4, 0), POUTRE, M.Wood)
	end
	-- Le bas des murs : des panneaux de bois sculptés, tous les cinq studs, et une cimaise.
	local panneaux = { [-1] = {}, [1] = {} }
	for _, q in { { 0, P - 0.12, L, 180 }, { 0, -P + 0.12, L, 0 }, { -L + 0.12, 0, P, 90 }, { L - 0.12, 0, P, -90 } } do
		local cf, demi = ici(q[1], 0.3, q[2], q[4]), q[3]
		vu(V(demi * 2, 0.5, 0.7), cf * CFrame.new(0, 6.5, 0.2), SOMBRE, M.Wood)
		vu(V(demi * 2, 0.8, 0.5), cf * CFrame.new(0, 0.4, 0.2), SOMBRE, M.Wood)
		local n = math.floor(demi * 2 / 5)
		for k = 1, n do
			local ou = cf * CFrame.new((k - (n + 1) / 2) * 5, 0.6, 0)
			if not (q[4] == 0 and math.abs(k - (n + 1) / 2) < 2) then -- pas devant la porte
				table.insert(panneaux[k % 2 * 2 - 1], ou)
			end
		end
	end
	for _, l in panneaux do
		objet("lambris", table.remove(l, 1), V(1.04, 1.5, 1), V(4.9, 5.6, 0.24), NOYER, l, true)
	end
	local function pilier(x, z, haut, large) -- un poteau de bois, son socle et son chapiteau
		b(V(large, haut, large), ici(x, haut / 2 + 0.3, z), SOMBRE, M.Wood)
		vu(V(large + 0.7, 1.4, large + 0.7), ici(x, 1, z), POUTRE, M.Wood)
		vu(V(large + 0.8, 0.9, large + 0.8), ici(x, haut - 0.4, z), LAITON:Lerp(NOIR, 0.35), M.Metal)
		vu(V(large + 0.3, 0.5, large + 0.3), ici(x, haut - 1.4, z), POUTRE, M.Wood)
	end
	for _, s in { -1, 1 } do
		for _, z in { -10, 6, 22 } do
			pilier(s * 34, z, H - 1, 1.7)
			for _, c in { -1, 1 } do -- deux aisseliers, sous la poutre
				vu(V(0.7, 5, 0.7), ici(s * 34 + c * 2, H - 3.4, z) * CFrame.Angles(0, 0, math.rad(c * -42)), POUTRE, M.Wood)
			end
		end
		for _, z in { -24.6, -10, 6, 22, 34.4 } do
			vu(V(0.9, H, 1.6), ici(s * (L - 0.4), H / 2, z), SOMBRE, M.Wood)
		end
		for _, x in { 13, 34 } do
			vu(V(1.6, H, 0.9), ici(s * x, H / 2, P - 0.4), SOMBRE, M.Wood)
			vu(V(1.6, H - GAL, 0.9), ici(s * x, GAL + (H - GAL) / 2, -P + 0.4), SOMBRE, M.Wood)
		end
	end

	---------------------------------------------------------------- Les deux escaliers et la galerie

	local BORD = -P + 10 -- le devant de la galerie
	b(V(L * 2, 0.8, 10), ici(0, GAL - 0.1, -P + 5), NOYER, M.WoodPlanks)
	b(V(L * 2, 1.3, 0.8), ici(0, GAL - 0.7, BORD), SOMBRE, M.Wood)
	vu(V(L * 2 - 2, 0.06, 4.4), ici(0, GAL + 0.34, -P + 5), GALON, M.Fabric)
	vu(V(L * 2 - 2.8, 0.08, 3.7), ici(0, GAL + 0.35, -P + 5), VELOURS, M.Carpet)
	for _, x in { -44, -24.6, -13.4, 13.4, 24.6, 44 } do
		pilier(x, BORD + 0.2, GAL - 1, 1.2)
	end
	local n = math.round(GAL / PAS)
	local rampes, marches, poteaux = {}, {}, {}
	for _, s in { -1, 1 } do
		local x = s * 19
		for k = 1, n do -- de la première marche, au sud, à la galerie
			local y, z = k * PAS + 0.3, BORD + (n - k + 0.5) * GIRON
			b(V(9.4, y, GIRON + 0.02), ici(x, y / 2, z), SOMBRE:Lerp(NOYER, 0.35), M.Wood)
			table.insert(marches, ici(x, y - 0.46, z - 0.06))
			vu(V(5.6, 0.1, GIRON + 0.2), ici(x, y + 0.13, z + 0.06), VELOURS, M.Carpet)
			vu(V(5.62, PAS, 0.08), ici(x, y - PAS / 2 + 0.1, z + GIRON / 2 + 0.1), VELOURS:Lerp(NOIR, 0.18), M.Carpet)
			vu(V(6, 0.12, 0.12), ici(x, y - PAS + 0.26, z + GIRON / 2 + 0.16), LAITON, M.Metal)
		end
		local bas = BORD + n * GIRON
		for _, c in { -1, 1 } do
			for q = 0, 1 do -- la main courante, en deux longueurs
				local z = bas - (q + 0.5) * n * GIRON / 2
				table.insert(rampes, ici(x + c * 4.4, 0.6 + q * GAL / 2, z))
			end
			local a, e = ici(x + c * 4.4, 3.4, bas).Position, ici(x + c * 4.4, GAL + 3.2, BORD).Position
			local barre = b(V(0.5, 3, (e - a).Magnitude), CFrame.lookAt((a + e) / 2 - V(0, 1.2, 0), e - V(0, 1.2, 0)), SOMBRE, M.Wood)
			barre.Transparency = 1 -- on ne passe pas à travers
			table.insert(poteaux, ici(x + c * 4.4, 0.3, bas + 0.7))
			table.insert(poteaux, ici(x + c * 4.7, GAL + 0.3, BORD + 0.2))
		end
	end
	objet("hub_marche", table.remove(marches, 1), V(0.96, 1, 0.9), V(9.6, 0.2, 1.2), NOYER, marches, true)
	objet("rampe_escalier", table.remove(rampes, 1), V(1, 1.06, n * GIRON / 2 / 8.69), V(0.4, 2.6, n * GIRON / 2), SOMBRE, rampes, true)
	objet("hub_pilier_escalier", table.remove(poteaux, 1), V(1, 0.95, 1), V(1.2, 4.4, 1.2), SOMBRE, poteaux)
	local travees = {}
	for _, q in { { -37, 5 }, { 0, 5 }, { 37, 5 } } do -- le garde-corps : cinq travées de chaque côté et au milieu
		local long = q[1] == 0 and 28 or 25.6
		for k = 1, q[2] do
			table.insert(travees, ici(q[1] + (k - 3) * long / 5, GAL + 0.3, BORD + 0.2))
		end
	end
	objet("hub_rampe", table.remove(travees, 1), V(0.9, 0.95, 1), V(5.2, 3.2, 0.5), SOMBRE, travees)

	---------------------------------------------------------------- Au nord : la porte de la maison, et le vitrail au-dessus

	local MUR = -P + 0.3
	b(V(15, 10, 1), ici(0, 5, MUR), NOIR, M.Wood)
	for _, s in { -1, 1 } do
		b(V(1.5, 10, 1.8), ici(s * 7.6, 5, MUR + 0.4), SOMBRE, M.Wood)
		vu(V(0.35, 0.35, 0.8), ici(s * 0.9, 4.6, MUR + 1.2), LAITON, M.Metal)
	end
	objet("porte", ici(-3.35, 0.3, MUR + 0.7), V(1.02, 1.17, 1), V(6.6, 9.3, 0.6), NOYER, { ici(3.35, 0.3, MUR + 0.7) })
	vu(V(13.4, 0.14, 0.3), ici(0, 0.4, MUR + 1.1), C(104, 48, 34), M.SmoothPlastic) -- ce qui filtre dessous, à peine
	lueur(ici(0, 1.4, MUR + 3), 14, 0.5, C(206, 116, 82))
	for _, s in { -1, 1 } do
		objet("applique_bois", ici(s * 11, 6.6, MUR), V(1.4, 1.4, 1.4), V(0.7, 2, 1), LAITON, nil, true)
		lueur(ici(s * 11, 9, MUR + 1.4), 18, 1.1)
	end
	statue("intrus", "Sneak", nil, ici(5.6, 0.3, MUR + 4.4, 150), 1.15, "videuse")
	for x = -1, 1 do -- la lune traverse le vitrail : trois rais froids jusqu'au tapis
		local source = vu(V(0.2, 0.2, 0.2), ici(x * 4, 22 - math.abs(x) * 3, -P + 1.4), C(150, 176, 236), M.Neon)
		source.Transparency = 1
		local haut_, bas_, rai = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		haut_.Parent, bas_.Parent = source, source
		bas_.WorldPosition = ici(x * 9, 0.5, -4 + math.abs(x) * 3).Position
		rai.Attachment0, rai.Attachment1, rai.Width0, rai.Width1, rai.FaceCamera, rai.Segments = haut_, bas_, 3.4, 9, true, 2
		rai.LightEmission, rai.LightInfluence, rai.Color = 1, 0, ColorSequence.new(C(150, 176, 236))
		rai.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.78), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 1) })
		rai.Parent = source
	end
	objet("hub_vitrail", ici(0, GAL + 3.2, -P + 0.4), V(1.7, 1.5, 1), V(13.6, 15, 0.5), C(74, 98, 156), nil, true)
	lueur(ici(0, 20, -P + 5), 46, 2.6, C(140, 164, 232), "LueurLune")
	for _, q in { { -22, "nuit", 8.2 }, { -39, "chasse", 8.2 }, { 22, "stanczyk", 8.2 }, { 39, "chevalier", 9.2 } } do
		peinture(ici(q[1], GAL + 9, -P + 0.6), q[2], q[3])
	end

	---------------------------------------------------------------- Une statue par chasseur : on vote pour son lieu à ses pieds

	for _, q in { { "manoir", 0, GAL + 2.1, -P + 5.4, 0 }, { "chateau", -11, 0.3, -20, 16 }, { "backrooms", 11, 0.3, -20, -16 } } do
		local lieu, cf = o.lieux[q[1]], ici(q[2], q[3], q[4], q[5])
		local socle = b(V(6, 1.4, 6), cf * CFrame.new(0, 0.7, 0), C(46, 42, 46), M.Marble)
		vu(V(6.5, 0.35, 6.5), cf * CFrame.new(0, 1.3, 0), C(66, 60, 62), M.Marble)
		vu(V(6.7, 0.5, 6.7), cf * CFrame.new(0, 0.25, 0), C(34, 31, 34), M.Marble)
		if q[1] == "manoir" then -- sur la galerie : un socle plus haut que la rambarde
			b(V(6.7, 1.8, 6.7), cf * CFrame.new(0, -0.9, 0), C(34, 31, 34), M.Marble)
		end
		statue("proprio", nil, lieu.chasseur or "cerf", cf * CFrame.new(0, 1.45, 0) * CFrame.Angles(0, math.pi, 0), 1)
		-- Jamais de face : un jour chaud et rasant, qui creuse la moitié du corps, et un contre-jour froid qui en découpe le bord.
		for _, f in { { V(-7, 7.6, 0.8), C(255, 170, 100), 2.4, 44, true }, { V(4.6, 9.4, -4.4), C(128, 156, 214), 2.2, 50, false } } do
			local lampe = vu(V(0.3, 0.3, 0.3), CFrame.lookAt((cf * CFrame.new(f[1])).Position, (cf * CFrame.new(0, 5.4, 0)).Position), NOIR, M.SmoothPlastic)
			lampe.Transparency = 1
			local jour = Instance.new("SpotLight")
			jour.Name, jour.Face, jour.Color, jour.Brightness, jour.Angle, jour.Range, jour.Shadows, jour.Parent = "Rasante", Enum.NormalId.Front, f[2], f[3], f[4], 17, f[5], lampe
		end
		if q[1] == "backrooms" then -- un voile de brume à ses pieds ; coupé avec « Détails d'ambiance » (étiquette Volute)
			local sol = vu(V(5, 0.2, 5), cf * CFrame.new(0, 1.7, 0), NOIR, M.SmoothPlastic)
			local e = Instance.new("ParticleEmitter")
			e.Texture, e.Color, e.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(C(168, 172, 184)), 0.8
			e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.35, 0.86), NumberSequenceKeypoint.new(1, 1) })
			e.Size, e.Lifetime, e.Rate = NumberSequence.new(2.6, 5), NumberRange.new(5, 8), 1.6
			e.Speed, e.SpreadAngle, e.Rotation, e.RotSpeed = NumberRange.new(0.15, 0.5), Vector2.new(70, 70), NumberRange.new(0, 360), NumberRange.new(-6, 6)
			sol.Transparency, e.Parent = 1, sol
			sol:AddTag("Volute")
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText, prompt.Style = lieu.nom, "Voter pour ce lieu", Enum.ProximityPromptStyle.Custom
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 10, false, socle
		prompt.Triggered:Connect(function(joueur)
			o.voter(joueur, q[1])
		end)
	end

	---------------------------------------------------------------- Tapis : de l'arrivée à la porte, et vers les deux comptoirs

	local function tapis(l, p, x, z, y)
		vu(V(l, 0.08, p), ici(x, 0.34 + y, z), GALON, M.Fabric)
		vu(V(l - 0.8, 0.1, p - 0.8), ici(x, 0.35 + y, z), VELOURS, M.Carpet)
	end
	tapis(74, 7, 0, 10, 0)
	tapis(10, 52, 0, -7, 0.02)
	for k, t in { 11, 8.4, 5 } do -- le médaillon de l'arrivée
		vu(V(t, 0.14 + k * 0.02, t), ici(0, 0.38, 10, 45), k % 2 == 1 and GALON or VELOURS, M.Carpet)
	end

	---------------------------------------------------------------- À l'ouest : la boutique

	do
		local x = -L
		objet("ilot", ici(x + 9, 0.3, 3.4, 90), V(1, 1, 1), V(6.6, 4, 3.5), NOYER, { ici(x + 9, 0.3, 10, 90), ici(x + 9, 0.3, 16.6, 90) })
		objet("bibliotheque", ici(x + 1.6, 0.3, 3.4, 90), V(1, 1.1, 1), V(6.1, 10, 2.2), SOMBRE, { ici(x + 1.6, 0.3, 10, 90), ici(x + 1.6, 0.3, 16.6, 90) })
		for k, z in { 1.6, 5.6, 9, 13.4, 18 } do -- des piles de pièces, sur le comptoir
			o.exposer(d, ici(x + 9, 5.2, z, 90), ({ 9, 0, 10, 15, 4 })[k])
		end
		local comptoir = b(V(3.8, 4.4, 20), ici(x + 9, 2.4, 10), NOYER, M.Wood)
		comptoir.Transparency = 1
		ouvrePage(comptoir, "BOUTIQUE", "boutique")
		ecriteau(ici(x + 1, 13.6, 10, 90), 15, 3, "BOUTIQUE", 110)
		lueur(ici(x + 7, 12, 10), 26, 1.4)
		statue("intrus", "Carry", nil, ici(x + 5.4, 0.3, 10, -90), 1.15, "marchand")
	end

	---------------------------------------------------------------- À l'est : la garde-robe, les tâches, le classement

	local classement
	do
		local x = L
		objet("armoire", ici(x - 2.2, 0.3, -11, -90), V(1, 1.05, 1), V(5.5, 10, 3.8), SOMBRE, { ici(x - 2.2, 0.3, -17, -90) })
		objet("paravent", ici(x - 5, 0.3, -4.6, -58), V(1.1, 1.2, 1), V(6, 7.4, 0.6), VELOURS)
		local glace = b(V(0.3, 9, 5), ici(x - 0.9, 5.2, -5.4), C(150, 160, 176), M.Glass) -- la psyché
		glace.Reflectance = 0.5
		vu(V(0.24, 10, 6), ici(x - 0.75, 5.2, -5.4), LAITON, M.Metal)
		ouvrePage(glace, "INVENTAIRE", "inventaire")
		ecriteau(ici(x - 1, 13.6, -11, -90), 14, 2.6, "INVENTAIRE", 90)
		lueur(ici(x - 7, 12, -10), 22, 1.4)
		statue("intrus", "Chaos", nil, ici(x - 6.6, 0.3, -14, 80), 1.15, "bricoleur")

		local tache = ecriteau(ici(x - 0.9, 8, 4, -90), 12, 9, "TÂCHES DU JOUR\n\nCinq missions,\ncinq récompenses", 66, C(60, 40, 28), C(176, 138, 92))
		tache.Parent.Parent.Material, tache.Parent.LightInfluence = M.Cardboard, 1
		for k = -1, 1 do -- punaisées dessous
			vu(V(2.4, 1.8, 0.1), ici(x - 1.15, 4.6, 4 + k * 3.4, -90) * CFrame.Angles(0, 0, math.rad(k * 5)), C(206, 186, 146), M.Cardboard)
			vu(V(0.3, 0.3, 0.16), ici(x - 1.25, 5.3, 4 + k * 3.4, -90), C(150, 24, 32), M.Metal)
		end
		ouvrePage(tache.Parent.Parent, "TÂCHES", "quetes")
		classement = ecriteau(ici(x - 0.9, 8.4, 18, -90), 13, 11, "TOP VOLEURS", 58)
		ouvrePage(classement.Parent.Parent, "CLASSEMENT", "classement")
		for _, z in { 4, 18 } do
			vu(V(0.4, 0.4, 3.4), ici(x - 2.4, 15.2, z), LAITON, M.Metal)
			lueur(ici(x - 4.4, 13, z), 20, 1.5)
		end
	end

	---------------------------------------------------------------- La roue, à droite en arrivant : trois anneaux (CONFIG.monterRoue), un tour gratuit par heure. Elle tourne pour tout le monde (script Menu)

	do
		local pied = ici(19, 0.3, 2.5, -52)
		local R = 4.6
		local axe = pied * CFrame.new(0, 7, 0)
		local roue = Instance.new("Model")
		roue.Name = "Roue"
		local repere = vu(V(0.5, 0.5, 0.5), axe, LAITON, M.Metal)
		repere.Transparency, repere.Parent, roue.PrimaryPart = 1, roue, repere
		for a, anneau in o.CONFIG.monterRoue(axe, R) do
			local lots = o.CONFIG.Roue.anneaux[a] or {}
			for k, lot in lots do
				if a == 3 then
					continue -- le centre se passe de mot : on y voit la bête
				end
				local pas, r = 360 / #lots, R * ({ 0.84, 0.52 })[a]
				local mot = o.panneau(anneau, V(a == 1 and 2.5 or 2, 1, 0.06), Vector3.zero, SOMBRE, lot.nom, 46)
				mot.FontFace, mot.TextColor3 = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold), lot.suivant and C(48, 26, 8) or C(232, 224, 208)
				local plaque = mot.Parent.Parent
				plaque.CFrame = axe * CFrame.Angles(0, 0, -math.rad((k - 1) * pas)) * CFrame.new(0, r, R * (0.05 * (a - 1) + 0.035))
				plaque.CastShadow, plaque.CanCollide, plaque.Transparency = false, false, 1
			end
			anneau.Parent = roue
		end
		roue.Parent = d
		for _, s in { -1, 1 } do -- ce qui ne bouge pas : le pied et l'aiguille
			b(V(0.7, 7.4, 0.7), pied * CFrame.new(s * 1.9, 3.5, -0.9) * CFrame.Angles(0, 0, math.rad(s * 12)), NOYER, M.Wood)
		end
		local socle = b(V(7, 0.7, 3), pied * CFrame.new(0, 0.35, -0.5), SOMBRE, M.Wood)
		vu(V(0.5, 1.3, 0.3), axe * CFrame.new(0, R + 0.9, 0.3), C(214, 44, 40), M.Neon)
		vu(V(1.1, 0.4, 0.4), axe * CFrame.new(0, R + 1.6, 0.25), LAITON, M.Metal)
		lueur(axe * CFrame.new(0, 2, 7), 18, 1.1, FLAMME)
		ouvrePage(socle, "LA ROUE", "roue")
		o.roue = axe.Position
	end

	---------------------------------------------------------------- Au sud : le feu, les fauteuils, le cadeau du jour, le salon privé

	do
		local z = P
		local foyer = vu(V(0.4, 0.4, 0.4), ici(0, 2.4, z - 4.4), FLAMME, M.Neon)
		foyer.Name = "Feu"
		o.lumiere(foyer, 32, 2, FLAMME).Name = "LueurBougie"
		objet("hub_cheminee", ici(0, 0.3, z - 3.6, 180), V(1.3, 1.2, 1.1), V(13, 12, 5), C(70, 62, 62))
		b(V(9, H - 12, 4), ici(0, 12 + (H - 12) / 2, z - 2), PAPIER, M.WoodPlanks).CanCollide = false
		peinture(ici(0, 24.4, z - 4.3, 180), "avis_cerf", 4.8)
		tapis(22, 13, 0, z - 13, 0.03)
		objet("canape", ici(0, 0.3, z - 19.6), V(1.1, 1.05, 1.05), V(10.6, 3.2, 4), VELOURS)
		objet("fauteuil", ici(-8.6, 0.3, z - 13, 90), V(1.1, 1.1, 1.1), V(4.2, 3.4, 4), VELOURS, { ici(8.6, 0.3, z - 13, -90) })
		objet("table_basse", ici(0, 0.3, z - 13), V(1.2, 0.85, 1.2), V(6, 2.4, 3.3), SOMBRE)
		statue("intrus", "Brain", nil, ici(-13, 0.3, z - 9, -24), 1.2, "ancien")
		local livres = {}
		for _, x in { -30.6, -24, -17.4, 17.4, 24, 30.6 } do
			table.insert(livres, ici(x, 0.3, z - 1.6, 180))
		end
		objet("bibliotheque", table.remove(livres, 1), V(1.04, 1.25, 1), V(6.2, 11.4, 2.2), SOMBRE, livres)
		objet("hub_horloge", ici(-39.6, 0.3, z - 1.4, 180), V(1.15, 1.15, 1.15), V(3, 10, 2), SOMBRE)
		objet("hub_gramophone", ici(13.4, 3.1, z - 7, 200), V(1, 1, 1), V(1.6, 2.4, 1.6), LAITON, nil, true)
		objet("gueridon", ici(13.4, 0.3, z - 7), V(1.1, 0.82, 1.1), V(2.4, 2.8, 2.4), SOMBRE)

		local paquet = b(V(3, 2.4, 3), ici(39.6, 5.5, z - 5, 24), C(96, 58, 150), M.Fabric)
		vu(V(3.2, 0.6, 3.2), paquet.CFrame * CFrame.new(0, 1.2, 0), C(132, 86, 190), M.Fabric)
		for _, t in { V(0.6, 3.1, 3.3), V(3.3, 3.1, 0.6) } do
			vu(t, paquet.CFrame * CFrame.new(0, 0.1, 0), GALON, M.Fabric)
		end
		for _, c in { -1, 1 } do
			vu(V(1.2, 0.6, 0.5), paquet.CFrame * CFrame.new(c * 0.62, 2, 0) * CFrame.Angles(0, 0, math.rad(c * 24)), GALON, M.Fabric)
		end
		objet("buffet", ici(39.6, 0.3, z - 5, 180), V(1.2, 0.64, 1.3), V(7.2, 4, 3), NOYER)
		ouvrePage(paquet, "CADEAU DU JOUR", "cadeaux")

		objet("bureau", ici(-39.6, 0.3, z - 10, 180), V(1, 1.1, 1), V(7, 3.4, 3.5), NOYER)
		ouvrePage(ecriteau(ici(-39.6, 4.6, z - 10.6, 180) * CFrame.Angles(math.rad(-20), 0, 0), 4.6, 1.7, "SALON PRIVÉ", 60).Parent.Parent, "SALON PRIVÉ", "prive")
		lueur(ici(-38, 7, z - 8), 15, 1)
	end

	---------------------------------------------------------------- Fenêtres sur la lune, et les lustres

	local cadres, rideaux = {}, { {}, {} }
	for _, s in { -1, 1 } do
		for _, z in { -17, 28 } do
			local cf = ici(s * (L - 0.1), 12.4, z, s * -90)
			table.insert(cadres, cf)
			vu(V(7, 12, 0.2), cf * CFrame.new(0, 6.4, 0.05), C(88, 116, 190), M.Neon).Transparency = 0.25
			for k, c in { -1, 1 } do
				table.insert(rideaux[k], cf * CFrame.new(c * 4.3, -0.6, 0.7))
			end
			lueur(cf * CFrame.new(0, 5, 5), 22, 0.9, C(126, 150, 230), "LueurLune")
		end
		peinture(ici(s * (L - 0.6), 21, 6, s * -90), s < 0 and "dante" or "chasse", s < 0 and 7.4 or 6)
	end
	objet("fenetre", table.remove(cadres, 1), V(1.16, 2.1, 1), V(7.4, 12.6, 0.5), SOMBRE, cadres, true)
	for _, l in rideaux do
		objet("rideau", table.remove(l, 1), V(1.3, 1.95, 1.2), V(2.6, 13.6, 0.5), VELOURS, l, true)
	end
	for k, q in { { 0, 2, 2 }, { -23, -3, 1.4 }, { 23, -3, 1.4 }, { -23, 20, 1.4 }, { 23, 20, 1.4 } } do
		local t, haut = q[3], 17 + k % 2 * 0.6
		vu(V(0.2, H - haut - 6 * t, 0.2), ici(q[1], (H + haut + 6 * t) / 2, q[2]), LAITON:Lerp(NOIR, 0.4), M.Metal)
		objet("hub_lustre", ici(q[1], haut, q[2]), V(t, t, t), V(5 * t, 1.4, 5 * t), LAITON, nil, true)
		lueur(ici(q[1], haut - 1.6, q[2]), k == 1 and 52 or 42, k == 1 and 1.8 or 1.35)
	end
	d.Parent = o.decor
	o.habiller(groupes, d, o)
	return { classement = classement, roue = o.roue }
end

---------------------------------------------------------------- Le kit de meubles de la maison : des blocs simples, des détails qui se voient de loin

-- Chaque meuble est dessiné une fois, puis copié. Origine au milieu du sol, l'avant regarde +Z.
-- Pièces nommées : « Ampoule » éclaire et s'éteint avec le courant, « Feu » éclaire et crépite.
local function meubles(rgb, dossier)
	local M, V, Cy, Bo = Enum.Material, Vector3.new, Enum.PartType.Cylinder, Enum.PartType.Ball
	local SOMBRE, BOIS, CLAIR, NOIR = rgb(58, 39, 31), rgb(88, 58, 41), rgb(126, 86, 58), rgb(26, 24, 27)
	local CREME, BLANC, ARDOISE, ROUGE, CUIR = rgb(208, 196, 176), rgb(214, 210, 202), rgb(68, 66, 80), rgb(142, 28, 32), rgb(116, 62, 44)
	local LAITON, PIERRE, FER, VERT, VERT_S = rgb(196, 150, 70), rgb(112, 88, 76), rgb(70, 70, 76), rgb(58, 104, 60), rgb(38, 76, 48)
	local LUEUR = rgb(255, 206, 128)
	local function rad(x, y, z)
		return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
	end
	local modele
	local function piece(taille, cf, couleur, matiere, forme, nom)
		local p = Instance.new("Part")
		p.Name, p.Size, p.CFrame, p.Color, p.Material, p.Shape = nom or "Piece", taille, cf, couleur, matiere or M.SmoothPlastic, forme or Enum.PartType.Block
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, taille.Magnitude > 4 and matiere ~= M.Neon
		p.Parent = modele
		return p
	end
	-- Un bloc posé à la hauteur y (son dessous), un cylindre debout, un disque tourné vers l'avant.
	local function b(l, h, p, x, y, z, couleur, matiere, rot, nom)
		return piece(V(l, h, p), CFrame.new(x, y + h / 2, z) * (rot or CFrame.identity), couleur, matiere, nil, nom)
	end
	local function rond(d, h, x, y, z, couleur, matiere, nom)
		return piece(V(h, d, d), CFrame.new(x, y + h / 2, z) * rad(0, 0, 90), couleur, matiere, Cy, nom)
	end
	local function disque(d, ep, x, y, z, couleur, matiere)
		return piece(V(ep, d, d), CFrame.new(x, y, z) * rad(0, 90), couleur, matiere, Cy)
	end
	local function deux(f) -- à gauche et à droite
		f(-1)
		f(1)
	end
	local function pieds(x, z, h, e, couleur)
		for k = 0, 3 do
			b(e, h, e, k % 2 == 0 and -x or x, 0, k < 2 and -z or z, couleur or SOMBRE, M.Wood)
		end
	end
	local function tiroirs(l, x, y0, h, n, z) -- façades et poignées
		for k = 0, n - 1 do
			b(l, h - 0.14, 0.14, x, y0 + k * h, z, CLAIR, M.Wood)
			b(math.min(l * 0.3, 0.9), 0.14, 0.16, x, y0 + k * h + h / 2 - 0.14, z + 0.12, LAITON, M.Metal)
		end
	end
	local function flamme(x, y, z, h) -- bougie
		rond(0.34, h, x, y, z, CREME)
		b(0.16, 0.36, 0.16, x, y + h, z, LUEUR, M.Neon)
	end
	local function livres(l, x, y, z, haut, p, graine)
		local TEINTES = { rgb(120, 42, 40), rgb(48, 72, 66), rgb(150, 112, 58), rgb(62, 58, 92), rgb(170, 156, 130) }
		local u, k = -l / 2, graine
		while u < l / 2 - 0.4 do
			local e = math.min(0.5 + (k * 7 % 5) * 0.16, l / 2 - u)
			b(e - 0.06, haut * (0.72 + (k * 3 % 4) * 0.08), p, x + u + e / 2, y, z, TEINTES[k % 5 + 1], nil)
			u, k = u + e, k + 1
		end
	end
	local function plaid(x, l) -- à carreaux rouge et noir : une couverture tombe du dossier jusqu'au sol
		for _, d in { { 0.14, 1, 3.78, -1.2 }, { 1.5, 0.14, 2.34, -0.66 }, { 0.14, 2.1, 2.36, 0.42 }, { 1.5, 0.14, 0.95, 1.52 } } do
			b(l, d[1], d[2], x, d[3], d[4], ROUGE, M.Fabric)
			for _, dx in { -0.3, 0.3 } do
				b(l * 0.17, d[1] + 0.03, d[2] + 0.03, x + dx * l, d[3] - 0.015, d[4], NOIR, M.Fabric)
			end
			b(l + 0.03, d[1] < 1 and d[1] + 0.02 or 0.3, d[1] < 1 and 0.3 or d[2] + 0.02, x, d[3] + (d[1] < 1 and -0.01 or 0.6), d[4], NOIR, M.Fabric)
		end
	end
	local function lampe(y) -- pied de laiton, abat-jour qui éclaire
		rond(0.9, 0.18, 0, y, 0, LAITON, M.Metal)
		rond(0.3, 0.9, 0, y + 0.18, 0, LAITON, M.Metal)
		b(1.3, 1.1, 1.3, 0, y + 0.95, 0, LUEUR, M.Neon, nil, "Ampoule")
		b(1.5, 0.16, 1.5, 0, y + 0.86, 0, CREME, M.Fabric)
	end

	-- On passe à travers : tapis, jouets par terre, objets au mur à hauteur de tête.
	local PASSE = { EtagereBain = true, Pharmacie = true, EtagereLessive = true, HachesCroisees = true, PoissonMural = true, Raquettes = true, HorlogeMurale = true, PorteManteau = true, Barometre = true, PorteAssiettes = true, RailHerbes = true, CarteMurale = true, Fusils = true, Dessins = true, TapisPeau = true, CubesTrain = true }
	local KIT, ACCROCHES = {}, { Applique = true, Lustre = true, GrandLustre = true }
	-- Salon
	function KIT.Canape()
		local GRIS, COUSSIN = rgb(66, 64, 74), rgb(84, 82, 94)
		pieds(4.3, 1.3, 0.4, 0.5)
		b(9.6, 1.1, 3.5, 0, 0.4, 0, GRIS, M.Fabric)
		b(9.6, 2.5, 0.9, 0, 1.4, -1.35, GRIS, M.Fabric, rad(-4))
		deux(function(s)
			b(1.1, 2.1, 3.6, s * 4.5, 0.6, 0.05, GRIS:Lerp(NOIR, 0.12), M.Fabric)
			b(1.3, 0.4, 3.7, s * 4.5, 2.6, 0.05, GRIS, M.Fabric)
			b(1.3, 1.3, 0.5, s * 3.1, 2.3, -0.5, s < 0 and CREME or ROUGE, M.Fabric, rad(-16, 0, s * 8))
		end)
		for k = -1, 1 do
			b(2.6, 0.7, 2.6, k * 2.66, 1.5, 0.35, COUSSIN, M.Fabric)
			b(2.5, 1.6, 0.6, k * 2.66, 2.1, -0.75, COUSSIN, M.Fabric, rad(-10))
		end
		plaid(1.7, 2)
	end
	function KIT.Fauteuil()
		pieds(1.6, 1.3, 0.4, 0.45)
		local CUIR = rgb(104, 30, 28) -- un club bordeaux : dossier à oreilles, accoudoirs ronds, coussin tassé
		b(3.9, 1.1, 3.3, 0, 0.4, 0, CUIR, M.Leather)
		b(3.9, 3, 0.9, 0, 1.4, -1.35, CUIR, M.Leather, rad(-6))
		b(3.3, 0.5, 0.8, 0, 4.3, -1.62, CUIR:Lerp(NOIR, 0.14), M.Leather, rad(-6))
		b(2.4, 0.6, 2.4, 0, 1.45, 0.4, CUIR:Lerp(NOIR, 0.2), M.Leather)
		deux(function(s)
			b(0.85, 1.6, 3.2, s * 1.6, 0.7, 0.1, CUIR, M.Leather)
			b(1.1, 0.5, 3.3, s * 1.6, 2.15, 0.1, CUIR:Lerp(NOIR, 0.1), M.Leather)
			b(0.6, 1.5, 0.9, s * 1.7, 2.6, -0.95, CUIR, M.Leather, rad(-6))
		end)
		b(1.5, 1.4, 0.4, 0.2, 2.05, -0.55, ROUGE, M.Fabric, rad(-14, 0, 8))
	end
	function KIT.TableBasse()
		pieds(2.1, 1, 1.3, 0.6)
		b(5, 0.4, 2.8, 0, 1.3, 0, BOIS, M.Wood)
		b(4.2, 0.2, 2, 0, 0.4, 0, SOMBRE, M.Wood)
		rond(1.2, 0.08, -0.3, 1.7, 0.1, LAITON, M.Metal)
		flamme(-0.5, 1.78, 0.2, 0.9)
		flamme(-0.05, 1.78, -0.1, 0.55)
		b(1.1, 0.2, 0.8, -1.7, 1.7, 0.3, rgb(52, 74, 92), nil, rad(0, 14))
		b(1, 0.18, 0.75, -1.7, 1.9, 0.3, rgb(170, 156, 130), nil, rad(0, -8))
		b(0.8, 0.6, 0.8, 1.4, 1.7, 0, SOMBRE)
		for k = 0, 4 do
			piece(V(0.3, 1.1, 0.08), CFrame.new(1.4, 2.6, 0) * rad(0, k * 72) * CFrame.new(0, 0, 0.3) * rad(32), VERT, nil)
		end
	end
	function KIT.Gueridon()
		b(2.4, 0.3, 2.4, 0, 1.9, 0, BOIS, M.Wood)
		b(2, 1.7, 2, 0, 0.2, 0, SOMBRE, M.Wood)
		b(1.6, 0.7, 0.14, 0, 1.05, 1, CLAIR, M.Wood)
		b(0.4, 0.14, 0.16, 0, 1.33, 1.1, LAITON, M.Metal)
		lampe(2.2)
	end
	function KIT.LampePied()
		rond(1.7, 0.25, 0, 0, 0, SOMBRE, M.Metal)
		rond(0.25, 5, 0, 0.25, 0, LAITON, M.Metal)
		b(1.8, 1.4, 1.8, 0, 5.2, 0, LUEUR, M.Neon, nil, "Ampoule")
		b(2, 0.18, 2, 0, 5.1, 0, CREME, M.Fabric)
		b(1.6, 0.14, 1.6, 0, 6.58, 0, CREME, M.Fabric)
	end
	function KIT.Tele()
		pieds(2.6, 0.6, 0.3, 0.3)
		b(6, 1.5, 1.8, 0, 0.3, 0, BOIS, M.Wood)
		b(6.2, 0.2, 2, 0, 1.8, 0, SOMBRE, M.Wood)
		tiroirs(1.8, -1.95, 0.45, 1.25, 1, 0.9)
		tiroirs(1.8, 1.95, 0.45, 1.25, 1, 0.9)
		b(1.7, 1, 0.1, 0, 0.55, 0.88, NOIR)
		b(1.2, 0.3, 0.8, 0, 0.6, 0.6, FER) -- la vieille console
		b(1.6, 0.16, 0.8, 0, 2, -0.1, NOIR)
		b(0.3, 0.5, 0.2, 0, 2.1, -0.2, NOIR)
		b(4.6, 2.7, 0.26, 0, 2.45, -0.1, NOIR)
		b(4.3, 2.4, 0.06, 0, 2.6, 0.05, rgb(30, 36, 52), M.Glass)
		b(0.1, 0.1, 0.08, 2, 2.5, 0.06, rgb(255, 60, 40), M.Neon)
	end
	function KIT.Cheminee()
		b(7.4, 0.4, 3.8, 0, 0, 0.3, PIERRE:Lerp(NOIR, 0.3), M.Slate)
		b(4, 4, 0.4, 0, 0.4, -1.3, NOIR, M.Slate)
		deux(function(s)
			b(1.6, 4.4, 2.9, s * 2.6, 0.4, -0.05, PIERRE, M.Slate)
			for k = 0, 3 do -- pierres d'angle qui dépassent
				b(k % 2 == 0 and 1.76 or 1.2, 0.8, 0.3, s * (k % 2 == 0 and 2.6 or 2.8), 0.7 + k, 1.36, PIERRE:Lerp(CREME, k % 2 == 0 and 0.12 or 0.28), M.Slate)
			end
		end)
		b(6.8, 1.1, 2.9, 0, 4.4, -0.05, PIERRE:Lerp(NOIR, 0.2), M.Slate)
		b(1, 1.2, 0.3, 0, 4.35, 1.4, PIERRE:Lerp(CREME, 0.28), M.Slate)
		b(7.8, 0.5, 3.4, 0, 5.5, 0, SOMBRE, M.Wood)
		b(5.4, 5.6, 2, 0, 6, -0.5, CREME:Lerp(PIERRE, 0.45), M.Plaster)
		b(5.9, 0.6, 2.4, 0, 11, -0.4, SOMBRE, M.Wood)
		-- Le feu, sur deux bûches
		for k, d in { { -0.3, 14 }, { 0.35, -18 } } do
			piece(V(2.6, 0.5, 0.5), CFrame.new(0, 0.7 + k * 0.05, d[1]) * rad(0, d[2]), SOMBRE, M.Wood, Cy)
		end
		b(1.9, 0.5, 0.7, 0, 0.95, 0, rgb(255, 92, 24), M.Neon, nil, "Feu")
		b(0.6, 1.3, 0.5, -0.6, 1, 0, rgb(255, 128, 32), M.Neon)
		b(0.7, 1.8, 0.5, 0.05, 1, -0.1, rgb(255, 184, 62), M.Neon)
		b(0.5, 1.1, 0.5, 0.65, 1, 0.05, rgb(255, 128, 32), M.Neon)
		-- Sur le manteau : bougies et pendule
		flamme(-3, 6, 0.6, 0.9)
		flamme(-2.5, 6, 0.9, 0.5)
		flamme(3, 6, 0.7, 0.7)
		b(1.1, 1, 0.5, 1.6, 6, 1, BOIS, M.Wood)
		disque(0.7, 0.1, 1.6, 6.55, 1.27, CREME)
		-- Le trophée : un cerf, forcément
		b(1.7, 2, 0.3, 0, 7.3, 0.6, SOMBRE, M.Wood)
		b(0.9, 1, 1.1, 0, 7.7, 1.1, CUIR, M.Fabric, rad(24))
		b(0.95, 1, 1.2, 0, 8.4, 1.6, CUIR, M.Fabric)
		b(0.6, 0.6, 0.8, 0, 8.4, 2.4, CUIR:Lerp(CREME, 0.3), M.Fabric)
		deux(function(s)
			b(0.7, 0.3, 0.2, s * 0.75, 8.9, 1.3, CUIR, M.Fabric, rad(0, 0, s * 16))
			for _, t in { { 0.45, 9.5, 1, 24 }, { 0.95, 10.3, 1.3, 40 }, { 0.5, 10.4, 0.8, -4 }, { 1.45, 10.9, 1, 14 }, { 1.4, 10.3, 0.8, 74 } } do
				piece(V(0.24, t[3] + 0.2, 0.24), CFrame.new(s * t[1], t[2], 1.4) * rad(0, 0, -s * t[4]), CREME, M.Plaster)
			end
		end)
	end
	-- La grande cheminée du salon : elle monte jusqu'au plafond du deuxième étage.
	function KIT.GrandeCheminee()
		local CLAIRE = PIERRE:Lerp(CREME, 0.2)
		b(11, 0.5, 4.4, 0, 0, 0.6, PIERRE:Lerp(NOIR, 0.3), M.Slate)
		b(5.4, 4.6, 0.5, 0, 0.5, -1.3, NOIR, M.Slate)
		deux(function(s)
			b(2.2, 5, 3.2, s * 3.6, 0.5, 0, PIERRE, M.Slate)
			for k = 0, 4 do
				b(k % 2 == 0 and 2.5 or 1.7, 0.9, 0.4, s * (k % 2 == 0 and 3.55 or 3.8), 0.6 + k, 1.6, PIERRE:Lerp(CREME, k % 2 == 0 and 0.1 or 0.28), M.Slate)
			end
			for k = 0, 5 do -- chaînes d'angle du conduit
				b(k % 2 == 0 and 1.5 or 1, 1.2, 0.3, s * (k % 2 == 0 and 2.75 or 3), 9 + k * 2.4, 0.86, CLAIRE, M.Slate)
			end
			flamme(s * 4, 7.1, 0.8, 0.9)
			flamme(s * 3.4, 7.1, 1.1, 0.5)
		end)
		b(9.6, 1.1, 3.2, 0, 5.5, 0, PIERRE:Lerp(NOIR, 0.2), M.Slate)
		b(1.2, 1.3, 0.4, 0, 5.4, 1.6, CLAIRE, M.Slate)
		b(10.8, 0.5, 4, 0, 6.6, 0.1, SOMBRE, M.Wood)
		b(7, 16.2, 2.4, 0, 7.1, -0.4, PIERRE:Lerp(CREME, 0.12), M.Cobblestone)
		b(7.8, 0.7, 2.8, 0, 22.6, -0.3, SOMBRE, M.Wood)
		for k, d in { { -0.3, 14 }, { 0.35, -18 }, { 0, 6 } } do
			piece(V(3.4, 0.6, 0.6), CFrame.new(0, 0.7 + k * 0.16, d[1]) * rad(0, d[2]), SOMBRE, M.Wood, Cy)
		end
		b(2.6, 0.5, 0.9, 0, 1.1, 0, rgb(255, 92, 24), M.Neon, nil, "Feu")
		for k, l in { { -0.9, 1.6 }, { -0.35, 2.4 }, { 0.3, 2.9 }, { 0.95, 1.9 } } do
			b(0.6, l[2], 0.5, l[1], 1.1, k % 2 * 0.2 - 0.1, k % 2 == 0 and rgb(255, 184, 62) or rgb(255, 122, 30), M.Neon, rad(0, k * 30, 0))
		end
		b(1.6, 1.4, 0.6, 1.4, 7.1, 1.2, BOIS, M.Wood) -- pendule et photo
		disque(0.9, 0.1, 1.4, 7.85, 1.53, CREME)
		b(1.1, 1.4, 0.14, -1.6, 7.1, 1.2, LAITON, M.Metal, rad(-10))
		-- Le trophée : un cerf, forcément. Très grand.
		b(2.6, 3.2, 0.4, 0, 10.6, 0.95, SOMBRE, M.Wood)
		b(1.5, 1.8, 1.7, 0, 11, 1.7, CUIR, M.Fabric, rad(24))
		b(1.4, 1.6, 1.9, 0, 12.3, 2.5, CUIR, M.Fabric)
		b(0.9, 0.9, 1.3, 0, 12.2, 3.8, CUIR:Lerp(CREME, 0.3), M.Fabric)
		b(0.5, 0.3, 0.2, 0, 12.7, 4.45, NOIR)
		deux(function(s)
			b(0.2, 0.3, 0.3, s * 0.72, 13.1, 3, NOIR, M.Glass)
			b(1.1, 0.45, 0.3, s * 1.15, 13.4, 2.2, CUIR, M.Fabric, rad(0, 0, s * 16))
			for _, t in { { 0.7, 14.7, 1.9, 24 }, { 1.5, 16, 2.2, 40 }, { 0.85, 16.2, 1.4, -4 }, { 2.3, 17, 1.7, 14 }, { 2.2, 15.9, 1.3, 74 }, { 1.5, 17.2, 1.3, 4 } } do
				piece(V(0.36, t[3] + 0.3, 0.36), CFrame.new(s * t[1], t[2], 2.2) * rad(0, 0, -s * t[4]), CREME, M.Plaster)
			end
		end)
	end
	-- Malle de voyage, au pied du lit
	function KIT.Malle()
		b(5, 1.7, 2.2, 0, 0.1, 0, BOIS, M.WoodPlanks)
		b(5.1, 0.7, 2.3, 0, 1.8, 0, SOMBRE, M.Wood)
		deux(function(s)
			b(0.4, 2.46, 2.4, s * 1.6, 0.08, 0, FER, M.Metal)
			b(0.3, 0.5, 0.8, s * 2.6, 1, 0, LAITON, M.Metal)
		end)
		b(0.7, 0.8, 0.2, 0, 1.3, 1.2, LAITON, M.Metal)
	end
	-- Petit bureau : écran, clavier, chaise repoussée
	function KIT.PosteOrdi()
		b(6.4, 0.3, 2.8, 0, 2.9, 0, BOIS, M.Wood)
		b(1.9, 2.8, 2.4, 2, 0.1, 0, SOMBRE, M.Wood)
		tiroirs(1.6, 2, 0.3, 0.84, 3, 1.2)
		deux(function(s)
			b(0.4, 2.9, 0.4, -2.9, 0, s * 1.1, SOMBRE, M.Wood)
		end)
		b(1.2, 0.12, 0.8, -0.5, 3.2, -0.5, NOIR)
		b(0.24, 0.7, 0.2, -0.5, 3.3, -0.6, NOIR)
		b(3.2, 2, 0.2, -0.5, 3.8, -0.5, NOIR)
		b(2.9, 1.7, 0.06, -0.5, 3.95, -0.38, rgb(46, 66, 112), M.Neon)
		b(1.1, 0.24, 0.05, -1.1, 5, -0.34, rgb(150, 180, 230), M.Neon)
		b(1.9, 0.12, 0.7, -0.6, 3.2, 0.7, FER)
		b(0.35, 0.16, 0.5, 0.8, 3.2, 0.7, FER)
		rond(0.5, 0.7, 2.6, 3.2, 0.3, ROUGE)
		livres(1.4, 2.1, 3.2, -0.8, 1.1, 0.8, 2)
	end
	-- Accrochés au mur : une étagère et ses plantes, une affiche de raton
	function KIT.Etagere()
		b(5.6, 0.26, 1.2, 0, 0, 0, SOMBRE, M.Wood)
		deux(function(s)
			b(0.24, 0.8, 0.9, s * 2.2, -0.7, -0.1, FER, M.Metal)
			b(0.9, 0.7, 0.9, s * 1.9, 0.26, 0, s < 0 and rgb(150, 82, 56) or CREME)
			for k = 0, 5 do
				piece(V(0.26, 1.1, 0.08), CFrame.new(s * 1.9, 0.96, 0) * rad(0, k * 60) * rad(k % 2 == 0 and 26 or 52) * CFrame.new(0, 0.5, 0), k % 2 == 0 and VERT or VERT_S)
			end
		end)
		b(1.5, 0.9, 0.8, 0.3, 0.26, 0, NOIR) -- un poste de radio
		disque(0.5, 0.06, 0, 0.74, 0.42, LAITON, M.Metal)
		livres(1, -0.95, 0.26, 0, 1.1, 0.8, 4)
	end
	function KIT.AfficheRaton()
		local GRIS = rgb(150, 148, 156)
		b(3.6, 4.6, 0.1, 0, 0, 0, NOIR, M.Fabric)
		b(3.3, 4.3, 0.06, 0, 0.15, 0.04, rgb(46, 34, 42), M.Fabric)
		b(2.2, 1.7, 0.06, 0, 1.7, 0.08, GRIS)
		b(1.5, 0.6, 0.06, 0, 1.2, 0.08, GRIS)
		b(2.3, 0.62, 0.06, 0, 2.2, 0.12, NOIR)
		b(1, 0.7, 0.06, 0, 1.4, 0.13, CREME)
		b(0.36, 0.26, 0.06, 0, 1.86, 0.17, NOIR)
		b(0.3, 1, 0.06, 0, 2.5, 0.13, CREME)
		deux(function(s)
			b(0.8, 0.8, 0.06, s * 0.8, 3, 0.07, GRIS, nil, rad(0, 0, 45))
			b(0.44, 0.44, 0.06, s * 0.8, 3.16, 0.11, NOIR, nil, rad(0, 0, 45))
			b(0.34, 0.24, 0.06, s * 0.55, 2.4, 0.16, rgb(255, 214, 90), M.Neon)
		end)
		b(2, 0.3, 0.06, 0, 0.6, 0.08, ROUGE, M.Fabric)
	end
	function KIT.Bibliotheque()
		b(5.8, 0.5, 1.9, 0, 0, 0, SOMBRE, M.Wood)
		b(5.4, 8.6, 0.2, 0, 0.5, -0.8, SOMBRE, M.Wood)
		deux(function(s)
			b(0.35, 8.6, 1.8, s * 2.6, 0.5, 0, BOIS, M.Wood)
		end)
		for k = 0, 3 do
			b(4.9, 0.22, 1.7, 0, 0.5 + k * 2.1, 0, BOIS, M.Wood)
			if k == 2 then -- une étagère de bric-à-brac
				livres(2, -1.35, 0.72 + k * 2.1, 0, 1.7, 1.1, 3)
				rond(0.8, 0.9, 0.7, 0.72 + k * 2.1, 0, rgb(58, 88, 120))
				b(0.9, 1.1, 0.14, 1.8, 0.72 + k * 2.1, 0.2, LAITON, M.Metal, rad(-10))
			else
				livres(4.6, 0, 0.72 + k * 2.1, 0, 1.7, 1.1, k + 1)
			end
		end
		b(6, 0.4, 2.1, 0, 8.9, 0, SOMBRE, M.Wood)
	end
	function KIT.Gramophone()
		pieds(0.9, 0.8, 1.9, 0.3)
		b(2.4, 0.3, 2.2, 0, 1.8, 0, BOIS, M.Wood)
		b(1.8, 0.8, 1.7, 0, 2.1, 0, CLAIR, M.Wood)
		rond(1.5, 0.08, 0, 2.9, 0, NOIR)
		rond(0.45, 0.1, 0, 2.93, 0, ROUGE)
		piece(V(0.18, 1.3, 0.18), CFrame.new(-0.5, 3.5, -0.5) * rad(-10, 0, 12), LAITON, M.Metal)
		for k, d in { { 0.5, 0.5 }, { 0.9, 0.4 }, { 1.4, 0.35 }, { 1.9, 0.25 } } do -- le pavillon s'évase vers l'avant
			piece(V(d[2], d[1], d[1]), CFrame.new(-0.6, 4.1 + k * 0.17, -0.7 + k * 0.36) * rad(-24) * rad(0, 90), LAITON:Lerp(rgb(255, 214, 120), k * 0.12), M.Metal, Cy)
		end
		piece(V(0.7, 0.14, 0.14), CFrame.new(1.2, 2.5, 0), LAITON, M.Metal)
	end
	function KIT.Plante()
		b(2, 1.8, 2, 0, 0, 0, BLANC)
		b(2.3, 0.4, 2.3, 0, 1.6, 0, BLANC)
		b(1.9, 0.1, 1.9, 0, 1.95, 0, SOMBRE)
		rond(0.3, 1.6, 0, 2, 0, SOMBRE, M.Wood)
		for k = 0, 8 do -- grandes feuilles qui retombent
			local cf = CFrame.new(0, 3, 0) * rad(0, k * 40 + k // 3 * 14) * rad(k < 3 and 14 or k < 6 and 38 or 62)
			piece(V(0.95, 1.9, 0.14), cf * CFrame.new(0, 1, 0), k % 2 == 0 and VERT or VERT_S)
			piece(V(0.75, 1.1, 0.12), cf * CFrame.new(0, 1.9, 0) * rad(34) * CFrame.new(0, 0.5, 0), k % 2 == 0 and VERT or VERT_S)
		end
	end
	function KIT.Horloge()
		b(2.4, 1.2, 1.6, 0, 0, 0, SOMBRE, M.Wood)
		b(1.8, 5, 1.3, 0, 1.2, 0, BOIS, M.Wood)
		b(1.2, 3.8, 0.1, 0, 1.8, 0.64, NOIR, M.Glass)
		piece(V(0.12, 2.8, 0.1), CFrame.new(0.12, 3.9, 0.74) * rad(0, 0, 5), LAITON, M.Metal)
		disque(0.8, 0.14, 0.25, 2.5, 0.78, LAITON, M.Metal)
		b(2.4, 2.2, 1.6, 0, 6.2, 0, SOMBRE, M.Wood)
		disque(1.8, 0.14, 0, 7.3, 0.8, LAITON, M.Metal)
		disque(1.55, 0.14, 0, 7.3, 0.86, CREME, M.Neon).Color = rgb(190, 170, 130)
		piece(V(0.1, 0.62, 0.06), CFrame.new(0, 7.55, 0.96), NOIR)
		piece(V(0.1, 0.46, 0.06), CFrame.new(0.17, 7.2, 0.96) * rad(0, 0, 60), NOIR)
		deux(function(s)
			piece(V(1.4, 0.35, 1.7), CFrame.new(s * 0.62, 8.65, 0) * rad(0, 0, -s * 24), SOMBRE, M.Wood)
		end)
	end
	-- Cuisine
	local function plan(l, p) -- meuble bas et son marbre
		b(l - 0.2, 0.4, p - 0.4, 0, 0, -0.1, NOIR)
		b(l, 2.7, p - 0.2, 0, 0.4, -0.1, BOIS, M.Wood)
		b(l + 0.2, 0.35, p + 0.1, 0, 3.1, 0, BLANC, M.Marble)
	end
	function KIT.PlanTravail()
		plan(6.8, 3)
		tiroirs(2, -2.2, 0.5, 2.5, 1, 1.4)
		tiroirs(2, 0, 0.5, 0.84, 3, 1.4)
		tiroirs(2, 2.2, 0.5, 2.5, 1, 1.4)
		b(6.8, 1.5, 0.12, 0, 3.45, -1.5, VERT_S, M.CeramicTiles)
	end
	function KIT.Cuisiniere()
		b(3.4, 3.3, 3, 0, 0, 0, FER, M.Metal)
		b(3.5, 0.2, 3.1, 0, 3.3, 0, NOIR, M.Metal)
		b(2.7, 1.7, 0.12, 0, 0.7, 1.5, NOIR, M.Metal)
		b(2, 0.9, 0.1, 0, 1, 1.56, rgb(120, 54, 24), M.Neon)
		b(2.5, 0.16, 0.2, 0, 2.3, 1.65, LAITON, M.Metal)
		for k = 0, 3 do
			disque(0.36, 0.2, -1.2 + k * 0.8, 2.85, 1.55, LAITON, M.Metal)
			rond(1, 0.1, k % 2 == 0 and -0.8 or 0.8, 3.5, k < 2 and -0.65 or 0.75, FER:Lerp(NOIR, 0.4), M.Metal)
		end
		rond(1.2, 0.8, -0.8, 3.6, 0.75, ROUGE, M.Metal) -- la marmite
		rond(1.25, 0.14, -0.8, 4.4, 0.75, FER, M.Metal)
	end
	function KIT.Frigo()
		b(4.2, 7.2, 3, 0, 0.2, -0.1, BLANC)
		b(4, 0.2, 2.8, 0, 0, -0.1, NOIR)
		deux(function(s)
			b(1.98, 4.6, 0.2, s * 1.04, 2.7, 1.45, BLANC:Lerp(Color3.new(1, 1, 1), 0.35))
			b(0.16, 2.4, 0.24, s * 0.24, 3.8, 1.62, FER, M.Metal)
		end)
		b(4.06, 2.2, 0.2, 0, 0.35, 1.45, BLANC:Lerp(Color3.new(1, 1, 1), 0.35))
		b(2.4, 0.16, 0.24, 0, 2.05, 1.62, FER, M.Metal)
		b(0.9, 1.2, 0.1, -1.15, 4.8, 1.56, FER)
		b(0.7, 0.4, 0.08, -1.15, 5.4, 1.6, rgb(90, 170, 210), M.Neon)
		b(0.8, 1, 0.06, 1.2, 5, 1.58, rgb(240, 220, 150), nil, rad(0, 0, 6)) -- « rapporter des croquettes »
		b(0.24, 0.24, 0.1, 1.2, 5.9, 1.6, ROUGE)
	end
	function KIT.Ilot()
		plan(6.4, 3.2)
		deux(function(s)
			b(2.7, 2.2, 0.12, s * 1.5, 0.65, 1.52, CLAIR, M.Wood)
		end)
		rond(1.5, 0.35, -1.6, 3.45, 0, CLAIR, M.Wood)
		for k = 0, 2 do
			piece(V(0.55, 0.55, 0.55), CFrame.new(-1.6 + (k - 1) * 0.42, 3.95, k % 2 * 0.36 - 0.1), k == 1 and VERT or ROUGE, nil, Bo)
		end
		b(1.6, 0.14, 1, 1.3, 3.45, 0.2, CLAIR, M.Wood, rad(0, 12))
		b(0.8, 0.5, 0.5, 1.2, 3.59, 0.2, rgb(214, 160, 88), nil, rad(0, 12)) -- un pain
		b(0.6, 0.8, 0.6, 2.5, 3.45, -0.8, SOMBRE, M.Wood)
		for k = 0, 2 do
			b(0.12, 0.4, 0.14, 2.32 + k * 0.18, 4.2, -0.8, NOIR)
		end
	end
	function KIT.Tabouret()
		pieds(0.55, 0.55, 2.3, 0.22, BOIS)
		b(1.2, 0.12, 1.2, 0, 0.8, 0, SOMBRE, M.Wood)
		b(1.6, 0.3, 1.6, 0, 2.3, 0, CLAIR, M.Wood)
	end
	function KIT.Table()
		pieds(3.3, 1.8, 2.7, 0.6, BOIS)
		b(6.6, 0.5, 3.6, 0, 2.2, 0, SOMBRE, M.Wood)
		b(7.8, 0.35, 4.6, 0, 2.7, 0, BOIS, M.Wood)
	end
	function KIT.ChaiseBois()
		pieds(0.8, 0.8, 1.9, 0.3, BOIS)
		b(2, 0.3, 2, 0, 1.9, 0, BOIS, M.Wood)
		b(1.7, 0.2, 1.7, 0, 2.2, 0.05, ROUGE, M.Fabric)
		deux(function(s)
			b(0.3, 2.3, 0.3, s * 0.82, 2.1, -0.82, SOMBRE, M.Wood)
		end)
		for k = 0, 1 do
			b(1.5, 0.45, 0.2, 0, 3 + k * 0.85, -0.82, CLAIR, M.Wood)
		end
	end
	-- Chambres, bureau, salle d'eau
	function KIT.Lit()
		pieds(2.9, 4.4, 1.5, 0.6) -- assez haut pour se glisser dessous
		b(6.2, 0.6, 9.2, 0, 1.3, 0, BOIS, M.Wood)
		b(5.9, 0.9, 8.8, 0, 1.9, 0, CREME, M.Fabric)
		b(6.36, 0.5, 1.2, 0, 2.55, -1.6, CREME, M.Fabric)
		-- Couverture à carreaux rouges et noirs, qui tombe sur les côtés
		b(6.4, 1.5, 6, 0, 1.55, 1.5, ROUGE, M.Fabric)
		for k = 0, 3 do
			b(0.7, 1.54, 6.04, -2.4 + k * 1.6, 1.53, 1.5, ROUGE:Lerp(NOIR, 0.72), M.Fabric)
			b(6.44, 1.54, 0.7, 0, 1.53, -0.9 + k * 1.6, ROUGE:Lerp(NOIR, 0.72), M.Fabric)
			for q = 0, 3 do
				b(0.71, 0.06, 0.71, -2.4 + k * 1.6, 3.03, -0.9 + q * 1.6, NOIR, M.Fabric)
			end
		end
		deux(function(s)
			b(2.5, 0.7, 1.6, s * 1.45, 2.75, -3.4, BLANC, M.Fabric, rad(-12, s * 4))
			b(0.6, 5, 0.6, s * 3, 0, -4.6, SOMBRE, M.Wood)
			b(0.6, 3, 0.6, s * 3, 0, 4.6, SOMBRE, M.Wood)
			b(1.2, 0.5, 0.4, s * 2.3, 5.2, -4.6, SOMBRE, M.Wood, rad(0, 0, -s * 20))
			b(1.8, 0.16, 0.44, s * 1.4, 3.6, -4.42, CLAIR, M.Wood)
		end)
		b(1.9, 1.1, 0.5, 0.3, 2.9, -2.6, ROUGE, M.Fabric, rad(-24, 6)) -- l'oreiller assorti
		b(0.4, 1.14, 0.54, 0.3, 2.88, -2.6, NOIR, M.Fabric, rad(-24, 6))
		b(6, 3.2, 0.4, 0, 1.8, -4.6, BOIS, M.Wood)
		b(3.6, 0.5, 0.4, 0, 5.4, -4.6, SOMBRE, M.Wood)
		b(6, 1.1, 0.3, 0, 1.6, 4.6, BOIS, M.Wood)
	end
	function KIT.Commode()
		pieds(1.5, 0.8, 0.4, 0.35)
		b(3.5, 2.8, 2, 0, 0.4, 0, BOIS, M.Wood)
		b(3.8, 0.25, 2.3, 0, 3.2, 0, SOMBRE, M.Wood)
		tiroirs(3.1, 0, 0.55, 0.88, 3, 1)
	end
	function KIT.Chevet()
		pieds(0.95, 0.6, 0.5, 0.3)
		b(2.2, 1.9, 1.6, 0, 0.5, 0, BOIS, M.Wood)
		b(2.5, 0.22, 1.9, 0, 2.4, 0, SOMBRE, M.Wood)
		tiroirs(1.8, 0, 0.65, 0.84, 2, 0.8)
	end
	function KIT.Bureau()
		b(7, 0.35, 3.3, 0, 3, 0, SOMBRE, M.Wood)
		deux(function(s)
			b(2, 2.8, 2.8, s * 2.3, 0.2, 0, BOIS, M.Wood)
			tiroirs(1.6, s * 2.3, 0.35, 0.86, 3, 1.4)
		end)
		b(2.8, 1.6, 0.2, 0, 1.3, -1.2, BOIS, M.Wood)
	end
	function KIT.CoffreFort()
		b(3, 0.3, 2.6, 0, 0, 0, NOIR, M.Metal)
		b(3.2, 3, 2.7, 0, 0.3, 0, rgb(58, 74, 70), M.Metal)
		b(2.6, 2.4, 0.2, 0, 0.6, 1.4, rgb(76, 94, 88), M.Metal)
		disque(0.8, 0.3, -0.5, 1.9, 1.55, LAITON, M.Metal)
		disque(0.3, 0.4, -0.5, 1.9, 1.65, NOIR, M.Metal)
		for k = 0, 2 do -- le volant
			piece(V(1.1, 0.12, 0.12), CFrame.new(0.6, 1.8, 1.65) * rad(0, 0, k * 60), LAITON, M.Metal)
		end
		b(1.8, 0.24, 1, -0.2, 3.3, 0, rgb(214, 202, 176), nil, rad(0, 12)) -- dossiers
	end
	function KIT.Baignoire()
		for _, x in { -3.6, 3.6 } do
			for _, z in { -1.3, 1.3 } do
				b(0.5, 0.6, 0.5, x, 0, z, LAITON, M.Metal)
			end
		end
		b(8.6, 0.4, 3.8, 0, 0.5, 0, BLANC)
		b(8, 0.1, 3.2, 0, 2.1, 0, rgb(112, 160, 170), M.Glass)
		deux(function(s)
			b(8.8, 1.9, 0.4, 0, 0.8, s * 1.8, BLANC)
			b(0.4, 1.9, 4, s * 4.2, 0.8, 0, BLANC)
		end)
		b(0.3, 1, 0.3, 3.9, 2.7, 0, LAITON, M.Metal)
		b(0.9, 0.2, 0.24, 3.5, 3.6, 0, LAITON, M.Metal)
		b(0.7, 0.5, 0.5, -3.4, 2.15, 0.4, rgb(250, 200, 50), nil, rad(0, 30)) -- le canard
	end
	function KIT.Lavabo()
		b(3, 2.6, 2.2, 0, 0, -0.1, BOIS, M.Wood)
		tiroirs(1.3, -0.7, 0.3, 2.1, 1, 1)
		tiroirs(1.3, 0.7, 0.3, 2.1, 1, 1)
		b(3.4, 0.5, 2.7, 0, 2.6, 0, BLANC, M.Marble)
		b(2.2, 0.06, 1.5, 0, 3.08, 0.2, rgb(150, 156, 160))
		b(0.24, 0.8, 0.24, 0, 3.1, -0.9, LAITON, M.Metal)
		b(0.24, 0.2, 0.8, 0, 3.8, -0.6, LAITON, M.Metal)
	end
	function KIT.MachineLaver()
		b(3.1, 3.6, 3.1, 0, 0.1, 0, BLANC)
		b(3.1, 0.7, 0.12, 0, 2.95, 1.56, FER)
		disque(2.1, 0.2, 0, 1.6, 1.58, FER, M.Metal)
		disque(1.6, 0.24, 0, 1.6, 1.62, rgb(44, 58, 74), M.Glass)
		disque(0.45, 0.24, 1, 3.3, 1.62, BLANC)
		b(0.2, 0.2, 0.1, -1.1, 3.2, 1.64, VERT, M.Neon)
	end
	-- Lumières accrochées : l'applique contre un mur (son dos à z = 0), le lustre pendu au plafond (son attache à y = 0).
	function KIT.Applique()
		b(0.8, 1.3, 0.16, 0, -0.5, 0.08, SOMBRE, M.Wood)
		b(0.2, 0.2, 0.6, 0, -0.2, 0.4, LAITON, M.Metal)
		b(0.8, 0.95, 0.8, 0, 0, 0.75, LUEUR, M.Neon, nil, "Ampoule")
		b(0.95, 0.14, 0.95, 0, -0.08, 0.75, SOMBRE, M.Metal)
	end
	function KIT.Lustre()
		b(1, 0.3, 1, 0, -0.3, 0, NOIR, M.Metal)
		b(0.2, 2.4, 0.2, 0, -2.6, 0, NOIR, M.Metal)
		b(0.6, 0.6, 0.6, 0, -3.2, 0, LUEUR, M.Neon, nil, "Ampoule")
		for k = 0, 1 do
			b(5, 0.3, 0.3, 0, -3.1, 0, SOMBRE, M.Wood, rad(0, k * 90))
			b(3, 0.24, 0.24, 0, -2.2, 0, SOMBRE, M.Wood, rad(0, 45 + k * 90))
		end
		for k = 0, 7 do
			local r, y = k < 4 and 2.3 or 1.35, k < 4 and -2.8 or -1.95
			local a = math.rad(k * 90 + (k < 4 and 0 or 45))
			b(0.6, 0.12, 0.6, math.cos(a) * r, y, math.sin(a) * r, NOIR, M.Metal)
			b(0.4, 0.62, 0.4, math.cos(a) * r, y + 0.1, math.sin(a) * r, LUEUR, M.Neon)
		end
	end

	-- Le grand lustre du salon : une longue chaîne, deux couronnes de fer, des bougies.
	function KIT.GrandLustre()
		b(1.4, 0.4, 1.4, 0, -0.4, 0, NOIR, M.Metal)
		b(0.24, 6, 0.24, 0, -6.4, 0, NOIR, M.Metal)
		b(0.8, 0.9, 0.8, 0, -7, 0, LUEUR, M.Neon, nil, "Ampoule")
		for _, c in { { 3.6, -7.4, 10 }, { 1.9, -5.6, 6 } } do -- rayon, hauteur, bougies
			for k = 0, c[3] - 1 do
				local cf = CFrame.new(0, c[2], 0) * rad(0, k * 360 / c[3])
				piece(V(2 * c[1] * math.tan(math.pi / c[3]) + 0.1, 0.4, 0.3), cf * CFrame.new(0, 0, c[1]), SOMBRE, M.Wood)
				piece(V(0.18, 0.18, c[1]), cf * CFrame.new(0, 0, c[1] / 2), NOIR, M.Metal)
				piece(V(0.7, 0.12, 0.7), cf * CFrame.new(0, 0.3, c[1]), NOIR, M.Metal)
				piece(V(0.5, 0.95, 0.5), cf * CFrame.new(0, 0.8, c[1]), LUEUR, M.Neon)
			end
		end
	end

	---------------------------------------------------------------- Ce qui habille les pièces. Au mur : le dos à l'arrière, y = 0 en bas de l'objet.

	local TOLE, KRAFT, OS2, BLEU, OCRE = rgb(150, 152, 156), rgb(176, 130, 76), rgb(206, 190, 158), rgb(66, 88, 112), rgb(190, 132, 52)
	local function manche(l, e, x, y, z, rx, rz, couleur, matiere) -- un bâton rond, penché
		return piece(V(l, e, e), CFrame.new(x, y, z) * rad(rx or 0, 0, 90 + (rz or 0)), couleur, matiere, Cy)
	end
	local function boule(d, x, y, z, couleur, matiere)
		return piece(V(d, d, d), CFrame.new(x, y, z), couleur, matiere, Bo)
	end
	local function flacon(x, y, z, h, d, couleur)
		rond(d, h, x, y, z, couleur, M.Glass)
		rond(d * 0.45, h * 0.3, x, y + h, z, couleur, M.Glass)
		rond(d * 0.55, 0.12, x, y + h * 1.3, z, CLAIR, M.Wood)
	end
	local function rouleau(x, y, z, couleur) -- serviette roulée, vue par le bout
		disque(0.62, 1.1, x, y, z, couleur, M.Fabric)
		disque(0.34, 1.14, x, y, z, couleur:Lerp(NOIR, 0.25), M.Fabric)
	end
	function KIT.EtagereBain()
		for k = 0, 1 do
			b(3.8, 0.2, 1.2, 0, 0.5 + k * 1.7, 0, BOIS, M.Wood)
			deux(function(s)
				b(0.14, 0.7, 0.14, s * 1.5, -0.2 + k * 1.7, -0.5, LAITON, M.Metal)
				b(0.14, 0.14, 1, s * 1.5, 0.36 + k * 1.7, 0, LAITON, M.Metal)
			end)
		end
		for k, c in { CREME, ROUGE, CREME } do
			rouleau(-1.4 + (k - 1) * 0.66, 1.02, 0, c)
		end
		rouleau(-1.07, 1.56, 0, rgb(96, 128, 124))
		flacon(0.9, 0.7, 0.1, 0.8, 0.5, VERT_S)
		flacon(1.45, 0.7, -0.1, 0.55, 0.42, CUIR)
		flacon(-1.3, 2.4, 0, 1, 0.55, rgb(120, 74, 40))
		flacon(-0.6, 2.4, 0.1, 0.6, 0.6, rgb(96, 128, 124))
		b(0.8, 0.34, 0.5, 0.2, 2.4, 0.1, CREME)
		rond(0.8, 0.7, 1.2, 2.4, 0, BLANC, M.Marble)
		for k = 0, 2 do
			manche(0.9, 0.1, 1.1 + k * 0.12, 3.3, 0, k * 12 - 12, k * 14 - 14, CLAIR, M.Wood)
		end
	end
	function KIT.PanierLinge()
		rond(2.1, 2, 0, 0.1, 0, rgb(150, 108, 66), M.WoodPlanks)
		for k = 0, 2 do
			rond(2.24, 0.2, 0, 0.1 + k * 0.9, 0, rgb(116, 80, 50), M.Wood)
		end
		boule(1.5, -0.2, 2.1, 0.1, CREME, M.Fabric)
		boule(1.1, 0.5, 2.2, -0.3, ROUGE, M.Fabric)
		b(0.9, 1.4, 0.16, 0.3, 1.2, 1.1, BLEU, M.Fabric, rad(-8, 0, 6))
		b(0.5, 1.7, 0.14, -0.7, 0.9, 1.02, CREME, M.Fabric, rad(-6, -24, -4))
		b(1.2, 0.1, 0.5, 1.4, 0, 1.2, ROUGE, M.Fabric, rad(0, 30)) -- une chaussette par terre
	end
	function KIT.ChauffeEau()
		for k = 0, 2 do
			b(0.24, 0.9, 0.24, math.cos(k * 2.1) * 0.8, 0, math.sin(k * 2.1) * 0.8, FER, M.Metal)
		end
		rond(2.2, 5, 0, 0.8, 0, rgb(162, 94, 58), M.Metal)
		boule(2.16, 0, 5.8, 0, rgb(162, 94, 58), M.Metal)
		for _, y in { 1, 3.2, 5.5 } do
			rond(2.32, 0.24, 0, y, 0, LAITON, M.Metal)
		end
		disque(0.9, 0.2, 0, 4.4, 1.12, LAITON, M.Metal)
		disque(0.7, 0.2, 0, 4.4, 1.16, CREME)
		piece(V(0.08, 0.36, 0.06), CFrame.new(0.08, 4.5, 1.28) * rad(0, 0, -35), ROUGE)
		disque(0.8, 0.14, 0.5, 2.2, 1.3, ROUGE, M.Metal)
		b(0.16, 0.16, 0.6, 0.5, 2.12, 1, FER, M.Metal)
		rond(0.4, 5, 0, 6.6, 0, rgb(162, 94, 58), M.Metal) -- le tuyau file au plafond
		rond(0.3, 5.6, 1.3, 0.2, -0.5, rgb(140, 80, 52), M.Metal)
	end
	function KIT.Pharmacie()
		b(2.6, 3, 0.8, 0, 0, 0, BOIS, M.Wood)
		b(2.2, 2.6, 0.1, 0, 0.2, 0.4, SOMBRE, M.Wood)
		b(2.9, 0.24, 1, 0, 3, 0.05, SOMBRE, M.Wood)
		b(2.1, 0.12, 0.6, 0, 1.4, 0.4, CLAIR, M.Wood)
		flacon(-0.6, 1.52, 0.5, 0.6, 0.4, VERT_S)
		flacon(0, 1.52, 0.5, 0.4, 0.44, rgb(120, 74, 40))
		flacon(-0.3, 0.26, 0.5, 0.7, 0.5, BLEU)
		local porte = CFrame.new(1.3, 1.5, 0.45) * rad(0, 58) -- entrouverte
		piece(V(2.4, 2.8, 0.16), porte * CFrame.new(-1.2, 0, 0), BOIS, M.Wood)
		piece(V(1.9, 2.3, 0.1), porte * CFrame.new(-1.2, 0, 0.06), rgb(150, 170, 178), M.Glass)
	end
	function KIT.EtagereLessive()
		for k = 0, 1 do
			b(5, 0.2, 1.3, 0, k * 1.8, 0, CLAIR, M.WoodPlanks)
			deux(function(s)
				b(0.16, 0.6, 1.1, s * 2.1, k * 1.8 - 0.55, -0.05, FER, M.Metal)
			end)
		end
		for k, q in { { -2, 1.1, 1.2, ROUGE }, { -1, 0.8, 1.4, BLEU }, { 0.1, 1, 1, OCRE }, { 1.1, 0.7, 1.3, CREME }, { 2, 0.8, 0.9, VERT } } do
			b(q[2], q[3], 0.8, q[1], 0.2, 0, q[4], M.Cardboard, rad(0, k * 9 - 24))
			b(q[2] * 0.7, q[3] * 0.4, 0.05, q[1], 0.45, 0.45, CREME)
		end
		for k = 0, 3 do
			rond(0.8, 0.9, -1.9 + k * 1.05, 2, 0, k % 2 == 0 and rgb(120, 150, 150) or CREME, M.Glass)
			rond(0.86, 0.2, -1.9 + k * 1.05, 2.9, 0, FER, M.Metal)
		end
		b(1.1, 0.7, 0.9, 2, 2, 0, KRAFT, M.Cardboard)
	end
	function KIT.TableRepasser()
		b(4.4, 0.24, 1.4, 0.3, 3, 0, CREME, M.Fabric)
		piece(V(0.24, 1.4, 1.4), CFrame.new(-1.9, 3.12, 0) * rad(0, 0, 0), CREME, M.Fabric, Cy).CFrame = CFrame.new(-1.9, 3.12, 0) * rad(0, 0, 90)
		deux(function(s)
			piece(V(0.16, 4.2, 0.16), CFrame.new(0.2, 1.5, s * 0.4) * rad(0, 0, s * 44), TOLE, M.Metal)
			b(0.2, 0.16, 1.5, s * 1.55 + 0.2, 0, 0, TOLE, M.Metal)
		end)
		b(1.1, 0.24, 0.6, 1.3, 3.24, 0, FER, M.Metal, rad(0, 14)) -- le fer
		b(0.9, 0.34, 0.5, 1.36, 3.48, 0, ROUGE, nil, rad(0, 14))
		b(0.8, 0.14, 0.2, 1.36, 4, 0, NOIR, nil, rad(0, 14))
		b(1.7, 0.2, 1.1, -0.7, 3.24, 0, rgb(96, 116, 128), M.Fabric, rad(0, -8))
		b(1.2, 1.2, 0.1, -0.9, 2, 0.74, rgb(96, 116, 128), M.Fabric)
	end
	function KIT.BaquetLinge()
		pieds(1.2, 0.8, 1.5, 0.3, BOIS)
		b(3, 0.24, 2.2, 0, 1.4, 0, BOIS, M.WoodPlanks)
		rond(2.3, 1.5, 0, 1.64, 0, TOLE, M.Metal)
		rond(2.44, 0.16, 0, 3, 0, rgb(176, 178, 180), M.Metal)
		rond(2.1, 0.1, 0, 3.02, 0, rgb(120, 158, 168), M.Glass)
		for k = 0, 7 do
			boule(0.4 + k % 3 * 0.18, math.cos(k * 1.9) * 0.7, 3.14, math.sin(k * 2.3) * 0.7, BLANC)
		end
		b(1.3, 2.4, 0.16, 0.2, 2, -0.6, CLAIR, M.Wood, rad(-16)) -- la planche à laver
		for k = 0, 3 do
			b(1, 0.1, 0.12, 0.2, 3.1 + k * 0.28, -0.6 - k * 0.08, TOLE, M.Metal, rad(-16))
		end
	end
	function KIT.BalaiSeau()
		rond(1.4, 1.3, 0.3, 0, 0.3, TOLE, M.Metal)
		rond(1.52, 0.14, 0.3, 1.26, 0.3, FER, M.Metal)
		rond(1.24, 0.06, 0.3, 1.24, 0.3, rgb(74, 92, 98), M.Glass)
		manche(5.4, 0.16, 0.1, 3, -0.2, -12, 6, CLAIR, M.Wood)
		for k = -2, 2 do
			piece(V(0.16, 1, 0.16), CFrame.new(0.3 + k * 0.16, 0.9, 0.36) * rad(k * 6, 0, k * 9), CREME, M.Fabric)
		end
		manche(5, 0.16, -1, 3.3, -0.3, -9, -5, CUIR, M.Wood)
		b(1.2, 0.3, 0.4, -0.75, 0.9, 0.1, SOMBRE, M.Wood)
		b(1.3, 0.8, 0.44, -0.75, 0.1, 0.1, OCRE, M.Fabric)
	end
	function KIT.HachesCroisees()
		disque(2.3, 0.3, 0, 1.7, 0, SOMBRE, M.Wood)
		disque(1.9, 0.36, 0, 1.7, 0.04, ROUGE, M.Wood)
		disque(0.7, 0.44, 0, 1.7, 0.08, LAITON, M.Metal)
		deux(function(s)
			local cf = CFrame.new(0, 1.7, 0.3 + s * 0.07) * rad(0, 0, s * 42)
			piece(V(0.2, 4, 0.2), cf, CLAIR, M.Wood)
			piece(V(1.1, 0.9, 0.12), cf * CFrame.new(s * 0.4, 1.6, 0), TOLE, M.Metal)
			piece(V(0.2, 1.2, 0.08), cf * CFrame.new(s * 1, 1.6, 0), rgb(206, 208, 210), M.Metal)
		end)
	end
	function KIT.PoissonMural()
		b(4, 1.9, 0.24, 0, 0, 0, SOMBRE, M.Wood)
		b(3.7, 1.6, 0.3, 0, 0.15, 0.02, CLAIR, M.Wood)
		for k, q in { { -1, 0.6 }, { -0.5, 0.9 }, { 0.1, 1.05 }, { 0.7, 0.9 }, { 1.15, 0.6 } } do
			piece(V(0.7, q[2], 0.42), CFrame.new(q[1], 0.98, 0.34), k % 2 == 0 and rgb(70, 104, 92) or rgb(84, 118, 100), M.SmoothPlastic)
			b(0.7, q[2] * 0.3, 0.44, q[1], 0.98 - q[2] / 2, 0.35, OS2)
		end
		piece(V(0.7, 0.7, 0.16), CFrame.new(-1.5, 1, 0.34) * rad(0, 0, 45), rgb(56, 84, 76))
		piece(V(0.7, 0.4, 0.12), CFrame.new(0.1, 1.6, 0.34) * rad(0, 0, -14), rgb(56, 84, 76))
		boule(0.26, 1.2, 1.12, 0.56, BLANC)
		boule(0.15, 1.22, 1.12, 0.66, NOIR)
		b(0.4, 0.12, 0.3, 1.5, 0.76, 0.36, NOIR)
	end
	function KIT.Raquettes()
		deux(function(s)
			local cf = CFrame.new(0, 2.2, s * 0.08) * rad(0, 0, s * 28)
			for k = 0, 7 do
				local a = k * math.pi / 4
				piece(V(0.18, 1.15, 0.14), cf * CFrame.new(math.cos(a) * 0.85, 0.6 + math.sin(a) * 1.3, 0) * rad(0, 0, math.deg(math.atan2(math.cos(a) * 1.3, -math.sin(a) * 0.85)) - 90), CLAIR, M.Wood)
			end
			for k = -2, 2 do
				piece(V(1.4 - math.abs(k) * 0.24, 0.07, 0.06), cf * CFrame.new(0, 0.6 + k * 0.42, 0), OS2, M.Fabric)
			end
			piece(V(0.07, 2.4, 0.06), cf * CFrame.new(0, 0.6, 0), OS2, M.Fabric)
			piece(V(0.2, 1.4, 0.16), cf * CFrame.new(0, -1.3, 0), CLAIR, M.Wood)
		end)
	end
	function KIT.HorlogeMurale()
		b(1.6, 3, 0.7, 0, 0, 0, BOIS, M.Wood)
		b(2, 0.3, 0.9, 0, 3, 0.05, SOMBRE, M.Wood)
		b(1, 0.4, 0.8, 0, 3.3, 0, SOMBRE, M.Wood)
		disque(1.3, 0.12, 0, 2.2, 0.38, LAITON, M.Metal)
		disque(1.1, 0.12, 0, 2.2, 0.43, CREME)
		piece(V(0.07, 0.42, 0.05), CFrame.new(0, 2.36, 0.52), NOIR)
		piece(V(0.07, 0.32, 0.05), CFrame.new(0.13, 2.13, 0.52) * rad(0, 0, 60), NOIR)
		b(1, 1.2, 0.1, 0, 0.2, 0.33, NOIR, M.Glass)
		b(0.07, 1, 0.06, 0.1, 0.4, 0.42, LAITON, M.Metal, rad(0, 0, 8))
		disque(0.42, 0.1, 0.2, 0.42, 0.43, LAITON, M.Metal)
		b(1.2, 0.26, 0.6, 0, -0.26, 0, SOMBRE, M.Wood)
	end
	function KIT.PorteManteau()
		b(5, 0.7, 0.24, 0, 3, 0, BOIS, M.Wood)
		b(5.2, 0.2, 0.9, 0, 3.7, 0.3, SOMBRE, M.Wood)
		for k = -2, 2 do
			b(0.16, 0.16, 0.6, k * 1.05, 3.1, 0.35, LAITON, M.Metal)
			boule(0.24, k * 1.05, 3.2, 0.66, LAITON, M.Metal)
		end
		b(1.8, 2.8, 0.5, -1.5, 0.3, 0.45, ROUGE, M.Fabric) -- le manteau à carreaux
		for k = 0, 2 do
			b(1.84, 0.22, 0.54, -1.5, 0.7 + k * 0.85, 0.45, NOIR, M.Fabric)
		end
		deux(function(s)
			b(0.5, 2.2, 0.44, -1.5 + s * 1.05, 0.6, 0.42, rgb(116, 24, 28), M.Fabric, rad(0, 0, s * 5))
		end)
		b(0.1, 2.6, 0.06, -1.5, 0.4, 0.72, NOIR)
		b(0.5, 2.3, 0.16, 1.05, 0.9, 0.5, OCRE, M.Fabric, rad(0, 0, 3))
		b(0.5, 1.5, 0.16, 1.3, 1.6, 0.62, rgb(160, 106, 40), M.Fabric, rad(0, 0, -6))
		rond(1.3, 0.14, 2.1, 3.2, 0.7, CUIR, M.Fabric)
		rond(0.8, 0.6, 2.1, 3.3, 0.7, CUIR, M.Fabric)
		b(1.1, 0.5, 0.9, 0.3, 3.9, 0.3, KRAFT, M.Cardboard)
	end
	function KIT.Barometre()
		b(1.2, 3.2, 0.24, 0, 0, 0, SOMBRE, M.Wood)
		disque(1.7, 0.3, 0, 1, 0.1, LAITON, M.Metal)
		disque(1.4, 0.3, 0, 1, 0.15, CREME)
		piece(V(0.08, 0.6, 0.05), CFrame.new(0.12, 1.14, 0.33) * rad(0, 0, -36), NOIR)
		disque(0.2, 0.3, 0, 1, 0.22, LAITON, M.Metal)
		b(0.36, 1, 0.14, 0, 2.05, 0.16, CREME)
		b(0.1, 0.7, 0.1, 0, 2.15, 0.22, ROUGE)
	end
	function KIT.PorteAssiettes()
		b(5, 3.2, 0.16, 0, 0, -0.4, SOMBRE, M.Wood)
		deux(function(s)
			b(0.24, 3.4, 1, s * 2.5, 0, 0, BOIS, M.Wood)
		end)
		for k = 0, 2 do
			b(5, 0.2, 1, 0, k * 1.6, 0, BOIS, M.Wood)
			if k < 2 then
				b(4.8, 0.12, 0.1, 0, k * 1.6 + 0.5, 0.42, CLAIR, M.Wood)
			end
		end
		for k = 0, 3 do
			local c = ({ CREME, BLEU, CREME, rgb(150, 66, 50) })[k + 1]
			piece(V(0.12, 1.2, 1.2), CFrame.new(-1.75 + k * 1.16, 0.82, -0.08) * rad(-10) * rad(0, 90), c, M.Marble, Cy)
			piece(V(0.12, 0.7, 0.7), CFrame.new(-1.75 + k * 1.16, 0.82, -0.02) * rad(-10) * rad(0, 90), c:Lerp(BLANC, 0.4), M.Marble, Cy)
		end
		for k = 0, 4 do
			rond(0.56, 0.6, -1.8 + k * 0.9, 1.8, 0, ({ ROUGE, CREME, VERT_S, OCRE, BLEU })[k + 1])
			b(0.1, 0.34, 0.3, -1.47 + k * 0.9, 1.94, 0, CREME)
		end
		rond(1, 0.5, -1.3, 3.4, 0, BLANC, M.Marble)
		rond(0.7, 1, 1.4, 3.4, 0, rgb(162, 94, 58), M.Metal)
	end
	function KIT.RailHerbes()
		b(4.4, 0.24, 0.3, 0, 2.7, 0, SOMBRE, M.Wood)
		for k = -2, 2 do
			b(0.08, 0.4, 0.08, k * 0.9, 2.3, 0.2, FER, M.Metal)
			if k % 2 == 0 then -- un bouquet la tête en bas
				for q = -1, 1 do
					piece(V(0.34, 1.3, 0.24), CFrame.new(k * 0.9 + q * 0.2, 1.7, 0.2) * rad(0, 0, q * 14), q == 0 and VERT or VERT_S)
				end
				b(0.34, 0.16, 0.3, k * 0.9, 2.2, 0.2, CREME, M.Fabric)
			elseif k < 0 then -- la tresse d'ail
				for q = 0, 3 do
					boule(0.46, k * 0.9 + (q % 2 - 0.5) * 0.24, 2.1 - q * 0.34, 0.24, BLANC)
				end
			else
				b(0.12, 1.3, 0.1, k * 0.9, 1, 0.2, rgb(162, 94, 58), M.Metal)
				boule(0.7, k * 0.9, 0.9, 0.24, rgb(162, 94, 58), M.Metal)
			end
		end
	end
	function KIT.CaissePommes()
		b(2.8, 0.2, 1.9, 0, 0, 0, CLAIR, M.WoodPlanks)
		for k = 0, 1 do
			deux(function(s)
				b(2.8, 0.5, 0.16, 0, 0.2 + k * 0.62, s * 0.9, CLAIR, M.WoodPlanks)
				b(0.16, 0.5, 1.9, s * 1.35, 0.2 + k * 0.62, 0, CLAIR, M.WoodPlanks)
			end)
		end
		b(2.5, 0.9, 1.6, 0, 0.2, 0, SOMBRE)
		for k = 0, 8 do
			boule(0.7, -0.9 + k % 4 * 0.6, 1.2 + k // 7 * 0.4, -0.5 + k // 4 * 0.5, k % 3 == 0 and VERT or k % 3 == 1 and ROUGE or rgb(176, 60, 40))
		end
	end
	function KIT.CarteMurale()
		b(4.4, 3.2, 0.2, 0, 0, 0, SOMBRE, M.Wood)
		b(4, 2.8, 0.2, 0, 0.2, 0.04, OS2)
		for k, q in { { -0.9, 1.9, 1.4, 0.7, 12 }, { 0.8, 1.2, 1.5, 0.9, -20 }, { -0.8, 0.8, 1, 0.5, 30 } } do
			b(q[3], q[4], 0.05, q[1], q[2], 0.15 + k * 0.01, k == 2 and rgb(120, 134, 92) or rgb(150, 142, 100), nil, rad(0, 0, q[5]))
		end
		local avant
		for _, q in { V(-1.2, 2.2, 0.3), V(0.2, 1.7, 0.3), V(1.3, 2.3, 0.3), V(0.9, 0.9, 0.3), V(-0.9, 0.9, 0.3) } do
			boule(0.2, q.X, q.Y, q.Z, ROUGE)
			if avant then
				piece(V(0.05, 0.05, (q - avant).Magnitude), CFrame.lookAt((q + avant) / 2, q), ROUGE)
			end
			avant = q
		end
	end
	function KIT.Classeur()
		b(2.2, 5.4, 2, 0, 0, 0, rgb(84, 98, 88), M.Metal)
		for k = 0, 3 do
			local z = k == 2 and 1.2 or 0.1
			b(1.9, 1.15, k == 2 and 2 or 2, 0, 0.18 + k * 1.3, z, rgb(104, 120, 106), M.Metal)
			b(0.8, 0.14, 0.14, 0, 0.6 + k * 1.3, z + 1.05, LAITON, M.Metal)
			b(0.7, 0.3, 0.06, 0, 0.92 + k * 1.3, z + 1.02, CREME)
		end
		for k = 0, 4 do
			b(1.6, 0.5, 0.1, 0, 3.7 + k % 2 * 0.12, 1.3 + k * 0.17, k % 2 == 0 and KRAFT or CREME, M.Cardboard, rad(-8))
		end
		livres(1.2, -0.3, 5.4, 0, 1.1, 0.8, 5)
	end
	function KIT.Globe()
		for k = 0, 2 do
			local a = k * math.pi * 2 / 3
			piece(V(0.24, 2, 0.24), CFrame.new(math.cos(a) * 0.7, 0.9, math.sin(a) * 0.7) * CFrame.Angles(0, -a, 0) * rad(0, 0, -14), SOMBRE, M.Wood)
		end
		rond(2.5, 0.2, 0, 1.9, 0, BOIS, M.Wood)
		boule(2.2, 0, 2.5, 0, rgb(70, 106, 118))
		for k, q in { { 20, 20, 1.1 }, { 100, -10, 0.9 }, { 200, 25, 1.2 }, { 290, -25, 0.8 }, { 340, 50, 0.7 } } do -- les continents, collés sur la sphère
			piece(V(q[3], q[3] * 0.8, 0.2), CFrame.new(0, 2.5, 0) * rad(0, q[1]) * rad(q[2]) * CFrame.new(0, 0, 1.02) * rad(0, 0, k * 24), rgb(150, 142, 92))
		end
		piece(V(0.14, 2.7, 0.14), CFrame.new(0, 2.5, 0) * rad(0, 0, 22), LAITON, M.Metal)
	end
	function KIT.Buffet()
		b(6, 0.4, 2, 0, 0, 0, SOMBRE, M.Wood)
		b(5.8, 2.4, 1.9, 0, 0.4, 0, BOIS, M.Wood)
		b(6.1, 0.24, 2.1, 0, 2.8, 0, SOMBRE, M.Wood)
		for k = -1, 1 do
			b(1.7, 1.3, 0.14, k * 1.85, 0.6, 0.95, CLAIR, M.Wood)
			b(1.7, 0.6, 0.14, k * 1.85, 2.05, 0.95, CLAIR, M.Wood)
			boule(0.22, k * 1.85, 2.35, 1.08, LAITON, M.Metal)
			boule(0.22, k * 1.85 + 0.6, 1.3, 1.08, LAITON, M.Metal)
		end
		b(5.6, 3, 0.2, 0, 3.04, -0.8, SOMBRE, M.Wood)
		deux(function(s)
			b(0.26, 3, 1.3, s * 2.7, 3.04, -0.3, BOIS, M.Wood)
		end)
		for k = 0, 1 do
			b(5.3, 0.16, 1.2, 0, 4.3 + k * 1.5, -0.3, BOIS, M.Wood)
		end
		for k = 0, 3 do
			piece(V(0.12, 1, 1), CFrame.new(-1.8 + k * 1.2, 4.98, -0.5) * rad(-10) * rad(0, 90), k % 2 == 0 and CREME or BLEU, M.Marble, Cy)
			rond(0.6, 0.5, -1.8 + k * 1.2, 3.04, -0.2, k % 2 == 0 and rgb(162, 94, 58) or CREME, k % 2 == 0 and M.Metal or M.Marble)
		end
		b(6.1, 0.3, 1.6, 0, 6, -0.25, SOMBRE, M.Wood)
		flamme(-2.2, 3.04, 0.5, 0.8)
		flamme(2.2, 3.04, 0.5, 1.1)
	end
	function KIT.Desserte()
		deux(function(s)
			b(0.16, 3.2, 0.16, s * 1.5, 0.3, 0.7, LAITON, M.Metal)
			b(0.16, 3.2, 0.16, s * 1.5, 0.3, -0.7, LAITON, M.Metal)
			disque(0.5, 0.2, s * 1.5, 0.26, 0.7, NOIR)
			disque(0.5, 0.2, s * 1.5, 0.26, -0.7, NOIR)
			b(0.16, 0.16, 1.5, s * 1.7, 3.4, 0, LAITON, M.Metal)
		end)
		for k = 0, 1 do
			b(3.3, 0.16, 1.7, 0, 0.8 + k * 1.7, 0, SOMBRE, M.Wood)
			b(3.4, 0.24, 0.1, 0, 0.9 + k * 1.7, 0.85, LAITON, M.Metal)
		end
		flacon(-1.1, 2.66, -0.2, 1.1, 0.5, VERT_S)
		flacon(-0.5, 2.66, 0.2, 0.9, 0.6, rgb(120, 60, 32))
		flacon(0.1, 2.66, -0.3, 1.3, 0.44, CUIR)
		for k = 0, 2 do
			rond(0.36, 0.5, 0.7 + k % 2 * 0.5, 2.66, -0.4 + k * 0.4, rgb(170, 190, 190), M.Glass)
		end
		flacon(-0.9, 0.96, 0, 1, 0.5, ROUGE)
		b(1.1, 0.7, 0.9, 0.5, 0.96, 0, TOLE, M.Metal)
	end
	function KIT.Valises()
		for k, q in { { 3.4, 1.1, CUIR, 0 }, { 2.9, 0.9, rgb(72, 84, 66), 9 }, { 2.3, 0.8, rgb(150, 104, 58), -12 } } do
			local y = ({ 0, 1.1, 2 })[k]
			b(q[1], q[2], 2, 0, y, 0, q[3], M.Leather, rad(0, q[4]))
			b(q[1] + 0.06, 0.1, 2.06, 0, y + q[2] * 0.55, 0, NOIR, M.Leather, rad(0, q[4]))
			deux(function(s)
				piece(V(0.24, q[2] + 0.04, 2.1), CFrame.new(0, y + q[2] / 2, 0) * rad(0, q[4]) * CFrame.new(s * q[1] * 0.3, 0, 0), SOMBRE, M.Leather)
				piece(V(0.3, 0.26, 0.1), CFrame.new(0, y + q[2] * 0.6, 0) * rad(0, q[4]) * CFrame.new(s * q[1] * 0.3, 0, 1.06), LAITON, M.Metal)
			end)
		end
		rond(1.1, 0.12, 0.2, 2.8, 0, OCRE, M.Fabric)
		rond(0.7, 0.5, 0.2, 2.9, 0, OCRE, M.Fabric)
	end
	function KIT.OursServeur() -- un ourson empaillé qui tient un plateau et le regrette
		local POIL, CLAIRE = rgb(98, 64, 44), rgb(154, 112, 78)
		rond(2.8, 0.4, 0, 0, 0, SOMBRE, M.Wood)
		deux(function(s)
			b(0.95, 1.5, 1.1, s * 0.62, 0.4, 0, POIL, M.Carpet)
			b(1, 0.4, 1.4, s * 0.62, 0.4, 0.2, POIL:Lerp(NOIR, 0.3), M.Carpet)
			piece(V(0.75, 1.8, 0.75), CFrame.new(s * 1.35, 3.2, 0.5) * rad(-52, 0, s * -8), POIL, M.Carpet)
			b(0.6, 0.6, 0.3, s * 0.62, 6, 0, POIL, M.Carpet)
			b(0.34, 0.34, 0.1, s * 0.62, 6.1, 0.16, CLAIRE, M.Carpet)
			boule(0.42, s * 0.36, 5.5, 0.72, BLANC)
			boule(0.2, s * 0.32, 5.46, 0.9, NOIR)
			b(0.5, 0.12, 0.1, s * 0.38, 5.82, 0.76, NOIR, nil, rad(0, 0, s * -18))
		end)
		b(2.3, 2.5, 1.6, 0, 1.8, 0, POIL, M.Carpet)
		b(1.5, 1.8, 0.16, 0, 2, 0.78, CLAIRE, M.Carpet)
		b(1.8, 1.6, 1.5, 0, 4.4, 0, POIL, M.Carpet)
		b(0.9, 0.7, 0.6, 0, 4.6, 0.9, CLAIRE, M.Carpet)
		b(0.4, 0.26, 0.2, 0, 5.05, 1.16, NOIR)
		b(0.5, 0.1, 0.1, 0, 4.72, 1.2, NOIR)
		b(0.9, 0.4, 0.2, 0, 4.1, 0.84, ROUGE, M.Fabric) -- nœud papillon
		rond(2.6, 0.12, 0, 3.2, 1.7, TOLE, M.Metal)
		flacon(-0.5, 3.32, 1.7, 0.9, 0.5, VERT_S)
		rond(0.4, 0.5, 0.4, 3.32, 1.9, rgb(170, 190, 190), M.Glass)
	end
	function KIT.TapisPeau()
		local POIL = rgb(110, 74, 50)
		b(4, 0.16, 5.4, 0, 0, 0, POIL, M.Carpet)
		b(3.2, 0.2, 4.4, 0, 0, 0, POIL:Lerp(BLANC, 0.12), M.Carpet)
		deux(function(s)
			b(2, 0.14, 1.2, s * 2.3, 0, 2, POIL, M.Carpet, rad(0, s * -32))
			b(2, 0.14, 1.2, s * 2.3, 0, -2, POIL, M.Carpet, rad(0, s * 28))
			b(0.5, 0.5, 0.3, s * 0.6, 0.8, 3.1, POIL, M.Carpet)
			boule(0.24, s * 0.4, 0.8, 4.1, LUEUR, M.Neon)
			b(0.14, 0.24, 0.14, s * 0.3, 0.02, 4.9, BLANC)
		end)
		b(1.7, 0.9, 1.6, 0, 0, 3.4, POIL, M.Carpet)
		b(0.9, 0.5, 0.8, 0, 0.1, 4.5, POIL:Lerp(BLANC, 0.2), M.Carpet)
		b(0.4, 0.2, 0.16, 0, 0.5, 4.9, NOIR)
	end
	function KIT.PoeleBois()
		for k = 0, 3 do
			b(0.3, 0.8, 0.3, k % 2 * 2 - 1, 0, k // 2 * 1.6 - 0.8, NOIR, M.Metal)
		end
		b(2.9, 3, 2.3, 0, 0.7, 0, rgb(48, 47, 52), M.Metal)
		b(3.3, 0.3, 2.7, 0, 3.7, 0, NOIR, M.Metal)
		b(3.1, 0.24, 2.5, 0, 0.6, 0, NOIR, M.Metal)
		b(2, 1.7, 0.16, 0, 1.4, 1.16, FER, M.Metal)
		b(1.5, 1.1, 0.12, 0, 1.7, 1.22, rgb(255, 132, 48), M.Neon, nil, "Braise")
		for k = -1, 1 do
			b(0.12, 1.2, 0.14, k * 0.46, 1.66, 1.26, NOIR, M.Metal)
		end
		b(0.16, 0.6, 0.2, 0.9, 2, 1.34, LAITON, M.Metal)
		rond(0.9, 7, 0, 4, -0.5, rgb(48, 47, 52), M.Metal)
		rond(1.1, 0.24, 0, 6.4, -0.5, NOIR, M.Metal)
		rond(1, 0.8, 0.8, 4, 0.5, rgb(162, 94, 58), M.Metal) -- la bouilloire
		b(0.6, 0.16, 0.2, 1.4, 4.4, 0.7, rgb(162, 94, 58), M.Metal, rad(0, -20, 24))
	end
	function KIT.Buches()
		deux(function(s)
			b(0.2, 3.4, 1.5, s * 1.9, 0, 0, NOIR, M.Metal)
		end)
		b(4, 0.2, 1.5, 0, 0.2, 0, NOIR, M.Metal)
		for r = 0, 3 do
			for k = 0, 4 - r % 2 do
				disque(0.7, 1.5, -1.42 + k * 0.71 + r % 2 * 0.35, 0.76 + r * 0.62, 0, CUIR:Lerp(SOMBRE, (k + r) % 3 * 0.3), M.Wood)
				disque(0.52, 1.56, -1.42 + k * 0.71 + r % 2 * 0.35, 0.76 + r * 0.62, 0, rgb(196, 150, 96), M.Wood)
			end
		end
	end
	function KIT.Fusils()
		b(4.6, 0.3, 0.3, 0, 0.3, 0, SOMBRE, M.Wood)
		b(4.6, 0.3, 0.3, 0, 1.8, 0, SOMBRE, M.Wood)
		deux(function(s)
			b(0.4, 2.4, 0.24, s * 1.7, 0, -0.05, BOIS, M.Wood)
			b(0.3, 0.2, 0.6, s * 1.4, 0.55, 0.3, LAITON, M.Metal)
			b(0.3, 0.2, 0.6, s * 1.4, 1.65, 0.3, LAITON, M.Metal)
		end)
		for k = 0, 1 do
			local y = 0.95 + k * 1.1
			piece(V(3, 0.16, 0.16), CFrame.new(-0.7, y + 0.06, 0.42), FER, M.Metal, Cy)
			piece(V(3, 0.16, 0.16), CFrame.new(-0.7, y + 0.06, 0.58), FER, M.Metal, Cy)
			b(1.5, 0.3, 0.3, 0.7, y - 0.2, 0.5, CUIR, M.Wood)
			b(1.3, 0.5, 0.26, 1.85, y - 0.4, 0.5, CUIR, M.Wood, rad(0, 0, -10))
		end
	end
	function KIT.MeubleDrap() -- un fauteuil sous un drap : dans le noir, on dirait quelqu'un
		local DRAP = rgb(196, 192, 184)
		b(3.8, 2.2, 3.4, 0, 0.2, 0, DRAP, M.Fabric)
		b(3.6, 2.6, 1.3, 0, 2, -1.1, DRAP, M.Fabric)
		b(3, 0.5, 1.1, 0, 4.5, -1.1, DRAP, M.Fabric)
		deux(function(s)
			b(0.9, 1.1, 3.2, s * 1.6, 2.1, 0, DRAP, M.Fabric)
			b(0.5, 2.4, 0.5, s * 1.85, 0, 1.65, DRAP:Lerp(NOIR, 0.08), M.Fabric, rad(0, 45))
		end)
		for k = 0, 6 do -- les plis
			b(0.44, 1.7 + k % 3 * 0.4, 0.3, -1.7 + k * 0.56, 0, 1.72, DRAP:Lerp(NOIR, k % 2 * 0.12), M.Fabric, rad(-4, k * 11))
		end
		b(4.2, 0.1, 3.9, 0, 0, 0.1, DRAP:Lerp(NOIR, 0.1), M.Fabric, rad(0, 4))
	end
	function KIT.Velo()
		for _, x in { -1.7, 1.7 } do
			for k = 0, 9 do
				local a = k * math.pi / 5
				piece(V(0.72, 0.16, 0.18), CFrame.new(x + math.cos(a) * 1.05, 1.15 + math.sin(a) * 1.05, 0) * CFrame.Angles(0, 0, a + math.pi / 2), NOIR)
			end
			for k = 0, 2 do
				piece(V(0.05, 2.1, 0.05), CFrame.new(x, 1.15, 0) * rad(0, 0, k * 60), TOLE, M.Metal)
			end
			disque(0.26, 0.3, x, 1.15, 0, TOLE, M.Metal)
		end
		local function tube(p, q, e, c)
			piece(V(e, e, (q - p).Magnitude + 0.06), CFrame.lookAt((p + q) / 2, q), c or VERT_S, M.Metal)
		end
		tube(V(-1.7, 1.15, 0), V(-0.8, 2.6, 0), 0.14)
		tube(V(-1.7, 1.15, 0), V(-0.2, 1, 0), 0.14)
		tube(V(-0.2, 1, 0), V(-0.9, 3, 0), 0.18)
		tube(V(-0.8, 2.6, 0), V(1.1, 2.8, 0), 0.18)
		tube(V(-0.2, 1, 0), V(1.15, 2.5, 0), 0.18)
		tube(V(1, 3.4, 0), V(1.7, 1.15, 0), 0.16)
		b(1, 0.26, 0.5, -0.95, 3, 0, CUIR, M.Leather)
		b(0.16, 0.16, 1.7, 0.95, 3.4, 0, TOLE, M.Metal)
		b(1.1, 0.8, 1.2, 1.7, 2.9, 0, rgb(150, 108, 66), M.WoodPlanks)
	end
	function KIT.EchelleBiblio()
		deux(function(s)
			piece(V(0.24, 9, 0.3), CFrame.new(s * 0.9, 4.4, 0) * rad(-10), CLAIR, M.Wood)
			disque(0.5, 0.2, s * 0.9, 0.2, 0.86, NOIR)
		end)
		for k = 0, 6 do
			b(1.8, 0.16, 0.44, 0, 1 + k * 1.15, 0.6 - k * 0.2, BOIS, M.Wood)
		end
	end
	function KIT.Pupitre()
		rond(1.8, 0.3, 0, 0, 0, SOMBRE, M.Wood)
		rond(0.5, 3, 0, 0.3, 0, BOIS, M.Wood)
		piece(V(2.6, 0.2, 1.9), CFrame.new(0, 3.6, 0) * rad(26), BOIS, M.Wood)
		piece(V(2.6, 0.24, 0.2), CFrame.new(0, 3.24, 0.9) * rad(26), SOMBRE, M.Wood)
		deux(function(s)
			piece(V(1.1, 0.24, 1.4), CFrame.new(s * 0.56, 3.8, 0) * rad(26) * rad(0, 0, s * 7), CREME)
			for k = 0, 3 do
				piece(V(0.8, 0.03, 0.06), CFrame.new(s * 0.56, 3.93, 0) * rad(26) * rad(0, 0, s * 7) * CFrame.new(0, 0.01, -0.45 + k * 0.26), SOMBRE)
			end
		end)
		piece(V(0.14, 0.06, 1.7), CFrame.new(0.05, 3.94, 0.1) * rad(26), ROUGE, M.Fabric)
		flamme(1.15, 4.1, -0.6, 0.7)
	end
	function KIT.Telescope()
		for k = 0, 2 do
			local a = k * math.pi * 2 / 3
			piece(V(0.2, 3.7, 0.2), CFrame.new(math.cos(a) * 0.75, 1.75, math.sin(a) * 0.75) * CFrame.Angles(0, -a, 0) * rad(0, 0, 22), CLAIR, M.Wood)
		end
		rond(0.6, 0.5, 0, 3.4, 0, LAITON, M.Metal)
		for k, q in { { 1.6, 0.9, 1.3 }, { 1.5, 0.7, -0.1 }, { 1.1, 0.5, -1.2 } } do
			piece(V(q[1], q[2], q[2]), CFrame.new(0, 4.2, 0) * rad(-24) * CFrame.new(0, 0, q[3]) * rad(0, 90), k == 2 and CUIR or LAITON, k == 2 and M.Leather or M.Metal, Cy)
		end
		piece(V(0.16, 1, 1), CFrame.new(0, 4.2, 0) * rad(-24) * CFrame.new(0, 0, 2.05) * rad(0, 90), rgb(150, 178, 190), M.Glass, Cy)
	end
	function KIT.ChevalBascule()
		local ROBE = rgb(170, 146, 118)
		deux(function(s)
			for k = -2, 2 do
				piece(V(0.24, 0.24, 1.1), CFrame.new(s * 0.7, 0.16 + k * k * 0.1, k * 0.95) * rad(k * -13), ROUGE, M.Wood)
			end
			b(0.36, 1.7, 0.4, s * 0.55, 0.3, 1.1, ROBE, M.Wood, rad(-14))
			b(0.36, 1.7, 0.4, s * 0.55, 0.3, -1.1, ROBE, M.Wood, rad(14))
			boule(0.24, s * 0.42, 3.9, 1.9, LUEUR, M.Neon) -- un œil qui luit un peu trop
			b(0.2, 0.44, 0.2, s * 0.26, 4.3, 1.5, ROBE, M.Wood)
		end)
		b(1.2, 1.1, 2.9, 0, 1.8, 0, ROBE, M.Wood)
		b(1.3, 0.24, 1.1, 0, 2.86, -0.1, ROUGE, M.Leather)
		b(0.8, 1.7, 0.8, 0, 2.4, 1.4, ROBE, M.Wood, rad(24))
		b(0.76, 0.76, 1.5, 0, 3.5, 2, ROBE, M.Wood, rad(16))
		b(0.8, 0.2, 0.3, 0, 3.6, 2.4, SOMBRE, M.Leather, rad(16))
		for k = 0, 3 do
			b(0.24, 0.7, 0.4, 0, 2.9 + k * 0.4, 0.8 + k * 0.17, SOMBRE, M.Fabric, rad(30))
		end
		b(0.24, 1.5, 0.3, 0, 1.3, -1.6, SOMBRE, M.Fabric, rad(18))
	end
	function KIT.MaisonPoupee() -- le manoir en petit ; deux fenêtres allumées
		b(4, 0.3, 2.6, 0, 0, 0, SOMBRE, M.Wood)
		b(3.4, 2.5, 2, 0, 0.3, 0, rgb(54, 92, 102), M.WoodPlanks)
		b(1.1, 3.3, 2.2, -1, 0.3, 0.1, rgb(54, 92, 102), M.WoodPlanks)
		deux(function(s)
			piece(V(2.2, 0.2, 2.4), CFrame.new(0.4 + s * 0.8, 3.3, 0) * rad(0, 0, s * -38), rgb(40, 40, 48), M.Wood)
			piece(V(1, 0.18, 2.4), CFrame.new(-1 + s * 0.34, 4, 0.1) * rad(0, 0, s * -52), rgb(40, 40, 48), M.Wood)
		end)
		for k = 0, 5 do
			local x, y = -1 + k % 3 * 1.1, 0.9 + k // 3 * 1.1
			local z = k % 3 == 0 and 1.22 or 1.02
			b(0.6, 0.7, 0.06, x, y, z, CREME, M.Wood)
			b(0.44, 0.54, 0.06, x, y + 0.08, z + 0.03, (k == 1 or k == 3) and LUEUR or NOIR, (k == 1 or k == 3) and M.Neon or nil)
		end
		b(0.5, 0.3, 0.06, 0.1, 0.3, 1.04, ROUGE, M.Wood)
		b(0.4, 1, 0.4, 1.3, 3, -0.4, CUIR, M.Brick)
	end
	function KIT.CoffreJouets()
		b(3.4, 1.7, 2, 0, 0, 0, rgb(124, 44, 40), M.WoodPlanks)
		b(3.5, 0.24, 2.1, 0, 0.3, 0, OCRE, M.Wood)
		b(3.1, 0.2, 1.7, 0, 1.6, 0, NOIR)
		piece(V(3.4, 0.24, 2), CFrame.new(0, 2.5, -1.3) * rad(72), rgb(124, 44, 40), M.WoodPlanks)
		boule(1.2, -0.8, 1.9, 0, rgb(60, 104, 120))
		b(1.22, 0.24, 1.22, -0.8, 1.8, 0, CREME, nil, rad(0, 45)).Size = V(0.9, 0.24, 0.9)
		b(0.7, 0.7, 0.7, 0.4, 1.7, 0.2, OCRE, M.Wood, rad(0, 20, 12))
		b(0.7, 1, 0.5, 1.1, 1.6, -0.2, rgb(150, 116, 84), M.Carpet) -- un ours en peluche dépasse
		boule(0.8, 1.1, 2.9, -0.2, rgb(150, 116, 84), M.Carpet)
		deux(function(s)
			boule(0.3, 1.1 + s * 0.32, 3.24, -0.2, rgb(150, 116, 84), M.Carpet)
			boule(0.12, 1.1 + s * 0.16, 2.98, 0.18, NOIR)
		end)
	end
	function KIT.CubesTrain()
		for k, q in { { -1.6, 0, ROUGE }, { -0.8, 0.2, VERT }, { -1.2, 0, OCRE, 0.75 }, { 0.1, 1.2, BLEU } } do
			b(0.75, 0.75, 0.75, q[1], q[4] or 0, q[2], q[3], M.Wood, rad(0, k * 23))
		end
		for k = 0, 2 do -- la locomotive et ses deux wagons
			local x = 0.6 + k * 1.15
			b(1, 0.5, 0.7, x, 0.24, -0.7, k == 0 and ROUGE or k == 1 and CLAIR or VERT_S, M.Wood)
			deux(function(s)
				disque(0.36, 0.86, x + s * 0.3, 0.2, -0.7, NOIR)
			end)
		end
		rond(0.3, 0.5, 0.36, 0.74, -0.7, NOIR)
		b(0.44, 0.5, 0.66, 0.84, 0.74, -0.7, SOMBRE, M.Wood)
		boule(0.8, -0.3, 0.4, -1.2, OCRE)
	end
	function KIT.Dessins() -- quatre dessins d'enfant : un raton, le cerf, la maison, la lune
		for k, q in { { -1.4, 1.5, -6 }, { 0.2, 1.7, 4 }, { -0.9, 0, 5 }, { 1.2, 0.1, -9 } } do
			local cf = CFrame.new(q[1], q[2] + 0.7, 0) * rad(0, 0, q[3])
			piece(V(1.4, 1.4, 0.05), cf, CREME)
			local function trait(l, h, x, y, c, a)
				piece(V(l, h, 0.05), cf * CFrame.new(x, y, 0.04) * rad(0, 0, a or 0), c)
			end
			if k == 1 then
				trait(0.8, 0.6, 0, -0.1, rgb(120, 118, 124))
				trait(0.24, 0.24, -0.3, 0.3, rgb(120, 118, 124), 45)
				trait(0.24, 0.24, 0.3, 0.3, rgb(120, 118, 124), 45)
			elseif k == 2 then
				trait(0.5, 0.8, 0, -0.2, rgb(98, 58, 40))
				trait(0.08, 0.5, -0.3, 0.4, rgb(98, 58, 40), 28)
				trait(0.08, 0.5, 0.3, 0.4, rgb(98, 58, 40), -28)
			elseif k == 3 then
				trait(0.8, 0.6, 0, -0.2, BLEU)
				trait(0.6, 0.6, 0, 0.12, ROUGE, 45)
			else
				trait(1.2, 1.2, 0, 0, rgb(44, 52, 84))
			end
			piece(V(0.16, 0.16, 0.12), cf * CFrame.new(k == 2 and 0.06 or 0, 0.6, 0.05), ROUGE)
			if k == 2 then
				trait(0.1, 0.1, -0.1, 0.06, ROUGE)
				trait(0.1, 0.1, 0.12, 0.06, ROUGE)
			elseif k == 4 then
				piece(V(0.06, 0.6, 0.6), cf * CFrame.new(0.1, 0.1, 0.07) * rad(0, 90), OCRE, nil, Cy)
			end
		end
	end

	for nom, dessiner in KIT do
		local ancien = dossier:FindFirstChild(nom)
		if ancien then
			ancien:Destroy()
		end
		modele = Instance.new("Model")
		modele.Name = nom
		modele:SetAttribute("Passe", PASSE[nom])
		dessiner()
		local cf = modele:GetBoundingBox()
		modele.WorldPivot = ACCROCHES[nom] and CFrame.identity or CFrame.new(cf.X, 0, cf.Z) -- au sol, au milieu : le dos touche bien le mur
		modele.Parent = dossier
	end
end

-- Le pelage : des rangs de mèches fines, de longueurs inégales, la pointe un peu décollée. `accrocher` les soude au membre.
local function pelage(corps, cerf, accrocher)
	local V, M, BLANC, NOIR = Vector3.new, Enum.Material, Color3.new(1, 1, 1), Color3.new()
	local FACES = { avant = 180, arriere = 0, gauche = -90, droite = 90 }
	-- Un rang sur une face ; `h` : hauteur dans le membre, de -0.5 (bas) à 0.5 (haut) ; `large` : largeur d'une mèche.
	local function rang(nom, face, h, large, couleur, matiere, teinte)
		local membre = corps:FindFirstChild(nom)
		if not membre then
			return
		end
		local t, cote = membre.Size, face == "gauche" or face == "droite"
		local l, fond = cote and t.Z or t.X, cote and t.X or t.Z
		local n = math.max(2, math.round(l / large))
		for k = 1, n do
			local e = l / n
			local ton = (k * 3 + math.round((h + 0.5) * 10)) % 3 -- trois tons mêlés, toujours les mêmes
			local c, clair = couleur or membre.Color, membre:GetAttribute("Pelage")
			c = ton == 1 and c:Lerp(BLANC, 0.09) or ton == 2 and c:Lerp(NOIR, 0.12) or c
			local long = 0.24 + (k * 5 + math.round((h + 0.5) * 7)) % 4 * 0.07
			local p = accrocher(corps, { nom }, { Name = "Meche", Size = V(e * 1.12, long, 0.1), Color = c, Material = matiere or M.Carpet, CastShadow = false },
				CFrame.Angles(0, math.rad(FACES[face]), 0) * CFrame.new(-l / 2 + e * (k - 0.5), h * t.Y, fond / 2) * CFrame.Angles(math.rad(-9 - ton * 3), 0, math.rad((k % 3 - 1) * 5)) * CFrame.new(0, -long / 2, 0.01 + ton * 0.02), "Details")
			if p and (teinte or clair and not couleur) then
				p:SetAttribute("Pelage", ton == 1 and 1 - (1 - (clair or 0)) * 0.91 or ton == 2 and math.max(0, (clair or 0) - 0.1) or clair or 0)
			end
		end
	end
	local TOUR = { "avant", "arriere", "gauche", "droite" }
	local function tour(nom, h, large, couleur, matiere)
		for _, f in TOUR do
			rang(nom, f, h, large, couleur, matiere)
		end
	end
	if not cerf then
		-- Ce que le client fera vivre (« Vie ») : reconnu à sa taille d'origine, dans modeles/bandits.luau.
		local ech, anneaux = 0, {}
		for _, p in corps.Details:GetChildren() do -- le crâne, 2 x 1,5 x 1,6 studs avant la mise à l'échelle
			local s = p:IsA("BasePart") and p.Size
			ech = s and math.abs(s.Y / s.X - 0.75) < 0.01 and math.abs(s.Z / s.X - 0.8) < 0.01 and s.X / 2 or ech
		end
		for _, p in corps.Details:GetChildren() do
			local lien = p:FindFirstChildOfClass("WeldConstraint")
			local membre, t = lien and lien.Part0, p:IsA("BasePart") and p.Size / ech
			for nom, q in membre == corps:FindFirstChild("Head") and t and { Oeil = V(0.34, 0.36, 0.1), Pupille = V(0.18, 0.24, 0.1), Reflet = V(0.07, 0.08, 0.04), Sourcil = V(0.95, 0.24, 0.2), Oreille = V(0.62, 0.66, 0.4), Pavillon = V(0.36, 0.42, 0.1) } or {} do
				if (t - q).Magnitude < 0.03 then
					p:SetAttribute("Vie", nom)
				end
			end
			if t and membre == corps:FindFirstChild("LowerTorso") and math.abs(t.Z - 0.52) < 0.02 then
				table.insert(anneaux, p)
			end
		end
		table.sort(anneaux, function(a, b)
			return a.Position.Z < b.Position.Z
		end)
		for k, p in anneaux do
			p:SetAttribute("Vie", "Queue" .. k)
		end
		for _, cote in { "Left", "Right" } do
			local dehors = cote == "Left" and "gauche" or "droite"
			tour(cote .. "UpperArm", -0.14, 0.24)
			for _, h in { 0.42, 0.08 } do
				rang(cote .. "UpperArm", dehors, h, 0.3)
				rang(cote .. "UpperArm", "arriere", h, 0.3)
			end
			for _, f in { "arriere", dehors } do -- pattes noires : juste assez de relief pour accrocher la lumière
				rang(cote .. "LowerLeg", f, 0.3, 0.3)
			end
		end
		for _, h in { 0.46, 0.14, -0.18 } do
			rang("UpperTorso", "arriere", h, 0.32)
		end
		rang("UpperTorso", "arriere", -0.42, 0.28)
		rang("UpperTorso", "avant", -0.44, 0.25)
		for _, h in { 0.4, 0.1, -0.22 } do
			rang("Head", "arriere", h, 0.32, corps.UpperTorso.Color:Lerp(NOIR, 0.1), nil, true)
		end
		return
	end
	local POIL, TOILE = Color3.fromRGB(92, 58, 42), Color3.fromRGB(40, 38, 46)
	local function poser(nom, taille, cf, couleur, matiere, attribut)
		local p = accrocher(corps, { nom }, { Name = "Meche", Size = taille, Color = couleur, Material = matiere, CastShadow = false }, cf, "Details")
		if p and attribut then
			p:SetAttribute("Pelage", attribut)
		end
	end
	local torse = corps:FindFirstChild("UpperTorso")
	local t = torse.Size
	for etage = 0, 1 do -- le col hirsute déborde sur la chemise, devant, derrière et sur les épaules
		for k = 0, 15 do
			local a = k * math.pi / 8 + etage * 0.26
			local e, ton = 0.44, (k + etage) % 3
			poser("UpperTorso", V(e, 0.62 + (k * 5 + etage) % 4 * 0.13, 0.2), CFrame.new(math.sin(a) * t.X * (0.4 - etage * 0.05), t.Y / 2 - 0.08 + etage * 0.26, math.cos(a) * (t.Z / 2 + 0.06 - etage * 0.08)) * CFrame.Angles(0, a, 0) * CFrame.Angles(math.rad(-20), 0, math.rad((k % 3 - 1) * 9)) * CFrame.new(0, -0.2, 0),
				ton == 1 and POIL:Lerp(BLANC, 0.1) or ton == 2 and POIL:Lerp(NOIR, 0.18) or POIL, M.Carpet, ton == 1 and 0.1 or 0)
		end
	end
	for _, cote in { "Left", "Right" } do
		local s = cote == "Left" and -1 or 1
		tour(cote .. "LowerArm", -0.36, 0.26, POIL) -- le poil sort des manches
		tour(cote .. "LowerLeg", -0.2, 0.28, TOILE, M.Fabric) -- bas de pantalon effiloché
		local jambe = corps:FindFirstChild(cote .. "UpperLeg")
		if jambe then -- une pièce cousue à chaque cuisse, de travers
			local j = jambe.Size
			local cf = CFrame.new(s * 0.08, -j.Y * 0.12, -j.Z / 2 - 0.04) * CFrame.Angles(0, 0, math.rad(s * 9))
			poser(cote .. "UpperLeg", V(j.X * 0.56, j.X * 0.6, 0.08), cf, s == 1 and Color3.fromRGB(98, 74, 50) or Color3.fromRGB(64, 66, 84), M.Fabric)
			for k = 0, 3 do
				local a = k * math.pi / 2
				poser(cote .. "UpperLeg", V(0.07, 0.24, 0.06), cf * CFrame.new(math.cos(a) * j.X * 0.27, math.sin(a) * j.X * 0.29, -0.04) * CFrame.Angles(0, 0, a + math.pi / 2), Color3.fromRGB(206, 190, 158), M.Fabric)
			end
		end
		for k, q in { { 1.15, 1.72, 0.34, 0.7 }, { 1.62, 2.1, 0.36, 1 }, { 2.35, 2.35, 0.2, 0.6 } } do -- la mousse pend de la ramure
			poser("Head", V(0.16, q[4], 0.12), CFrame.new(s * q[1], q[2] - q[4] / 2 + 0.1, q[3]) * CFrame.Angles(0, k, math.rad(s * k * 3)), k == 2 and Color3.fromRGB(78, 92, 60) or Color3.fromRGB(58, 72, 50), M.Grass)
		end
	end
	for _, f in { "avant", "arriere" } do
		rang("Head", f == "arriere" and f or "arriere", f == "avant" and 0 or 0.3, 0.3, POIL)
	end
end

-- L'étage, pièce par pièce. `o` : { meubler(liste), applique(base, normale, portée), bloc, rgb, y }.
local function garnir(o)
	local V, M, y = Vector3.new, Enum.Material, o.y
	local function salle(x, z, liste) -- { modèle, x, hauteur, z, angle }, depuis le centre de la pièce
		local l = {}
		for _, d in liste do
			table.insert(l, { d[1], V(x + d[2], y + d[3], z + d[4]), d[5] or 0 })
		end
		o.meubler(l)
		for _, dz in { -8.6, 8.6 } do -- poutres apparentes, comme en bas
			o.bloc(V(27, 0.7, 0.9), V(x, y + 10.5, z + dz), o.rgb(74, 52, 39), M.Wood, "Poutre").CastShadow = false
		end
	end
	salle(-19, -42, { -- salle des trophées
		{ "Fauteuil", 5, 0, -2.4, 200 }, { "OursServeur", -11.2, 0, -10.4, 50 }, { "HachesCroisees", -13.1, 5.4, -3.4, 90 }, { "Buches", 7.4, 0, -12.4 }, { "Fusils", 9.6, 6, -13.1 },
		{ "PoissonMural", 13.1, 5.2, -8.4, -90 }, { "Raquettes", 13.1, 4.6, 8.4, -90 }, { "TapisPeau", 0, 0.12, -4.6, 0 }, { "HorlogeMurale", -8.4, 5.4, -13 },
	})
	salle(19, -42, { -- chambre du chasseur
		{ "PorteManteau", -13, 4.2, 7.6, 90 }, { "Fusils", 6, 6.6, -13.1 }, { "PoeleBois", 11.6, 0, 11.4, -135 }, { "Buches", 12.4, 0, 5.8, -90 }, { "TapisPeau", -3, 0.05, 2.4, 25 }, { "Malle", 6, 0, 0.2 },
		{ "HachesCroisees", -8.6, 5.2, 13.1, 180 }, { "Raquettes", 13.1, 5, 0.4, -90 }, { "Barometre", -5.4, 5.2, -13.1 },
	})
	salle(19, -14, { -- débarras : ce qu'on ne jette pas
		{ "MeubleDrap", 6.4, 0, -11.2 }, { "MeubleDrap", -11.2, 0, 6.2, 90 }, { "Velo", 12.6, 0, 1.4, -90 }, { "Valises", -11.6, 0, -6.6, 80 }, { "ChevalBascule", 6.4, 0, 5.4, 205 }, { "Globe", 6, 0, 11.6 },
		{ "Raquettes", 7.6, 4.8, 13.1, 180 }, { "HorlogeMurale", -7.6, 5.2, -13 }, { "EtagereLessive", -13, 5, -8.6, 90 },
	})
	salle(19, 14, { -- bibliothèque
		{ "Bibliotheque", 12.3, 0, 7.4, -90 }, { "Bibliotheque", 12.3, 0, 1.2, -90 }, { "EchelleBiblio", 3.8, 0, 9.6, 180 }, { "Globe", 4.4, 0, -11.6 }, { "Pupitre", -11.4, 0, 6.4, 90 }, { "Telescope", -5.4, 0, 6.2, 150 },
		{ "Barometre", -13.1, 5.2, -6, 90 }, { "CarteMurale", -8, 5.4, -13.1 }, { "LampePied", 11.8, 0, -11.6 }, { "Gueridon", 4.4, 0, -6.2 },
	})
	salle(-19, 14, { -- chambre d'enfant abandonnée
		{ "MaisonPoupee", 5.4, 0, -12.2 }, { "CoffreJouets", 11, 0, -11.8 }, { "ChevalBascule", 9.4, 0, -6, -50 }, { "CubesTrain", 1, 0.2, 3.4, 20 }, { "Dessins", 5.4, 5.2, -13.2 }, { "Dessins", -3, 5, 13.2, 180 },
		{ "Valises", -11.4, 0, 1.4, 90 }, { "HorlogeMurale", 10.6, 5.2, -13 },
	})
	for _, a in { { -25.4, -55, 1 }, { -10, -28.5, -1 }, { 12, -28.5, -1 }, { 28, -27.5, 1 }, { 28, 0.5, 1 }, { -28, 0.5, 1 } } do -- seules les abat-jour luisent : pas de lumière de plus à calculer
		o.applique(V(a[1], y + 6.4, a[2]), V(0, 0, a[3]))
	end
end

---------------------------------------------------------------- Dehors de la maison : le manoir, la serre et le garage

-- `o` : { rgb, bloc, lumiere, dossier }. Tout est posé par son dessous : largeur, hauteur, profondeur, x, y, z.
local function batisseur(o)
	local M, V, K = Enum.Material, Vector3.new, {}
	local Cy = Enum.PartType.Cylinder
	K.BORD, K.TOIT, K.NOIR, K.PIERRE = o.rgb(112, 90, 82), o.rgb(48, 42, 68), o.rgb(26, 24, 25), o.rgb(94, 90, 86)
	function K.b(l, h, p, x, y, z, couleur, matiere, nom, rot)
		local q = o.bloc(o.dossier, V(l, h, p), Vector3.zero, couleur, matiere or M.WoodPlanks, nom or "Manoir")
		q.CFrame = CFrame.new(x, y + h / 2, z) * (rot or CFrame.identity)
		q.CastShadow = l * h * p > 200
		return q
	end
	function K.vu(...) -- décor pur : ni collision ni ombre
		local q = K.b(...)
		q.CanCollide, q.CastShadow = false, false
		return q
	end
	function K.rond(d, h, x, y, z, couleur, matiere, nom, rot) -- cylindre debout, ou tourné par `rot`
		local q = o.bloc(o.dossier, V(h, d, d), Vector3.zero, couleur, matiere or M.Metal, nom or "Manoir", Cy)
		q.CFrame = CFrame.new(x, y + (rot and 0 or h / 2), z) * (rot or CFrame.Angles(0, 0, math.rad(90)))
		q.CastShadow = false
		return q
	end
	function K.coin(taille, cf, couleur, matiere) -- coin : haut du côté +Z
		local w = Instance.new("WedgePart")
		w.Name, w.Size, w.CFrame, w.Color, w.Material, w.Anchored, w.CastShadow = "Toit", taille, cf, couleur or K.TOIT, matiere or M.RoofShingles, true, false
		w.Parent = o.dossier
		return w
	end
	function K.pignon(l, h, p, x, y, z, cote, couleur, matiere) -- deux coins dos à dos : un triangle face à la rue, ou de profil si `cote`
		for _, c in { -1, 1 } do
			if cote then
				K.coin(V(p, h, l / 2), CFrame.new(x, y + h / 2, z + c * l / 4) * CFrame.Angles(0, c > 0 and math.pi or 0, 0), couleur, matiere)
			else
				K.coin(V(p, h, l / 2), CFrame.new(x + c * l / 4, y + h / 2, z) * CFrame.Angles(0, -c * math.pi / 2, 0), couleur, matiere)
			end
		end
	end
	function K.fleche(l, h, x, y, z) -- toit en pointe : quatre triangles minces penchés vers le sommet
		local s = math.sqrt(h * h + l * l / 4)
		for a = 0, 3 do
			local pan = CFrame.new(x, y, z) * CFrame.Angles(0, a * math.pi / 2, 0) * CFrame.new(0, 0, l / 2) * CFrame.Angles(-math.atan2(l / 2, h), 0, 0)
			for _, c in { -1, 1 } do
				K.coin(V(0.5, s, l / 2), pan * CFrame.new(c * l / 4, s / 2, -0.25) * CFrame.Angles(0, -c * math.pi / 2, 0))
			end
		end
	end
	function K.croisee(cf, l, h, allumee) -- fenêtre à croisillons ; `cf` : milieu de l'appui, +Z vers le dehors
		local function p(taille, x, y, z, couleur, matiere)
			local q = o.bloc(o.dossier, taille, Vector3.zero, couleur, matiere, "Croisee")
			q.CFrame, q.CanCollide, q.CastShadow = cf * CFrame.new(x, y, z), false, false
		end
		p(V(l + 0.9, h + 0.9, 0.3), 0, h / 2, 0.1, K.BORD, M.Wood)
		p(V(l, h, 0.3), 0, h / 2, 0.24, allumee and o.rgb(255, 178, 84) or o.rgb(56, 64, 106), M.Neon)
		p(V(0.3, h, 0.3), 0, h / 2, 0.38, K.BORD, M.Wood)
		p(V(l, 0.3, 0.3), 0, h * 0.58, 0.38, K.BORD, M.Wood)
		p(V(l + 1.6, 0.4, 0.9), 0, -0.6, 0.4, K.BORD, M.Wood)
	end
	return K
end

-- Le manoir vu de la rue : grand pignon au milieu avec son œil-de-bœuf, une tour pointue à chaque angle, deux ailes, des fenêtres allumées.
-- `o` en plus : mur (couleur), fx, fz (faces extérieures), y0 (sol de l'étage), sommet (haut des murs).
local function manoir(o)
	local K, M, V, rgb = batisseur(o), Enum.Material, Vector3.new, o.rgb
	local b, vu, MUR, BORD, fx, fz, y0, sommet = K.b, K.vu, o.mur, K.BORD, o.fx, o.fz, o.y0, o.sommet
	local function face(x, y, z, angle)
		return CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(angle), 0)
	end
	for _, s in { -1, 1 } do
		b(fx * 2 + 1.6, 0.9, 0.9, 0, y0 - 0.8, s * (fz + 0.4), BORD, M.Wood) -- bandeau entre les deux étages
		b(0.9, 0.9, fz * 2 + 1.6, s * (fx + 0.4), y0 - 0.8, 0, BORD, M.Wood)
		b(fx * 2 + 3.4, 1, 2, 0, sommet - 0.2, s * (fz + 0.6), BORD, M.Wood)
		b(2, 1, fz * 2 + 3.4, s * (fx + 0.6), sommet - 0.2, 0, BORD, M.Wood)
		-- Toit : une longue pente devant, une derrière, un faîte plat bordé de fer.
		K.coin(V(fx * 2 + 3, 15, 22), CFrame.new(0, sommet + 8.2, s * (fz - 9.5)) * CFrame.Angles(0, s > 0 and math.pi or 0, 0))
		vu(fx * 2 + 3, 0.7, 1, 0, sommet + 15.4, s * (fz - 20.5), BORD, M.Wood)
		vu(fx * 2, 0.25, 0.25, 0, sommet + 18, s * (fz - 20.5), K.NOIR, M.Metal)
		for k = -8, 8 do
			vu(0.25, k % 2 == 0 and 3 or 2.2, 0.25, k * 5, sommet + 15.8, s * (fz - 20.5), K.NOIR, M.Metal)
		end
		-- Fenêtres des côtés, et celles du grenier
		for k, z in { -42, -28, -14, 0, 14, 28, 42 } do
			K.croisee(face(s * (fx + 0.1), y0 + 2.4, z, s * 90), 3.6, 5.6, (k + s) % 3 ~= 0)
		end
		for _, z in { -16, 16 } do
			K.croisee(face(s * (fx + 1.6), sommet + 5, z, s * 90), 3, 3.8, z > 0)
		end
		-- Ailes : trois fenêtres devant, deux derrière de chaque côté du balcon
		for k = 0, 2 do
			K.croisee(face(s * (20.4 + k * 7.2), y0 + 2.4, fz + 0.1, 0), 3.4, 5.6, k ~= (s > 0 and 0 or 1))
			K.croisee(face(s * (20.4 + k * 7.2), y0 + 2.4, -fz - 0.1, 180), 3.4, 5.6, k == 1)
		end
		-- Lucarne dans la pente, devant et derrière
		for _, dz in { 1, -1 } do
			b(6, 7, 9, s * 28, sommet + 2, dz * (fz - 7.5), MUR)
			K.pignon(7.4, 5, 10.4, s * 28, sommet + 9, dz * (fz - 7.2))
			K.croisee(face(s * 28, sommet + 3.6, dz * (fz - 2.9), dz > 0 and 0 or 180), 2.8, 3.6, dz == s)
		end
	end
	b(fx * 2 + 3, 15, fz * 2 - 41, 0, sommet + 0.7, 0, K.TOIT, M.RoofShingles, "Toit")

	-- Corps central, posé sur le porche
	local av, avant = 15, fz + 6
	b(av * 2, sommet - y0 + 0.6, 6, 0, y0 - 0.5, fz + 3, MUR)
	b(av * 2, 11, 24, 0, sommet, fz - 6, MUR)
	for _, y in { y0 - 1, sommet - 0.4, sommet + 10.4 } do
		b(av * 2 + 1.6, 1.1, 1.6, 0, y, avant, BORD, M.Wood)
	end
	for _, c in { -1, 1 } do
		b(1.4, sommet - y0 + 11, 0.9, c * (av - 0.4), y0, avant, BORD, M.Wood)
	end
	for k = -1, 1 do
		K.croisee(face(k * 8.6, y0 + 2, avant, 0), 4.2, 6.8, true)
	end
	for k = -2, 2 do
		K.croisee(face(k * 5.6, sommet + 3.6, avant, 0), 3, 4, k ~= 1)
	end
	K.pignon(av * 2 + 3, 15, 27, 0, sommet + 11.4, fz - 6.6)
	K.pignon(av * 2 - 2, 12.8, 0.6, 0, sommet + 11.6, avant + 0.9, false, MUR, M.WoodPlanks)
	local pente = math.atan2(15, av + 1.5)
	for _, c in { -1, 1 } do -- rives de bois le long du pignon
		vu(math.sqrt(15 ^ 2 + (av + 1.5) ^ 2) + 0.6, 0.9, 1, c * (av + 1.5) / 2, sommet + 11.4 + 7.5 - 0.6, avant + 1.1, BORD, M.Wood, "Rive", CFrame.Angles(0, 0, -c * pente))
	end
	local devant = CFrame.Angles(0, math.rad(90), 0)
	K.rond(6.6, 0.5, 0, sommet + 16.4, avant + 1.2, BORD, M.Wood, "OeilDeBoeuf", devant)
	K.rond(5.4, 0.5, 0, sommet + 16.4, avant + 1.4, rgb(255, 178, 84), M.Neon, "OeilDeBoeuf", devant)
	vu(0.4, 5.4, 0.3, 0, sommet + 13.7, avant + 1.7, BORD, M.Wood)
	vu(5.4, 0.4, 0.3, 0, sommet + 16.2, avant + 1.7, BORD, M.Wood)

	for _, c in { -1, 1 } do
		-- Tours d'angle, dehors : elles ne mordent pas sur les pièces.
		local tx, tz, h = c * (fx + 5.2), fz + 1.2, 40
		b(13.2, 4, 13.2, tx, 0, tz, K.PIERRE, M.Cobblestone, "Tour")
		b(12, h - 4, 12, tx, 4, tz, MUR:Lerp(K.NOIR, 0.12), M.WoodPlanks, "Tour")
		for _, y in { 4, y0 - 0.8, sommet - 0.2, h - 0.6 } do
			b(13.2, 1, 13.2, tx, y, tz, BORD, M.Wood, "Tour")
		end
		for _, a in { -1, 1 } do
			for _, e in { -1, 1 } do
				vu(1, h - 4, 1, tx + a * 5.8, 4, tz + e * 5.8, BORD, M.Wood, "Tour")
			end
		end
		K.fleche(15, 21, tx, h + 0.2, tz)
		vu(0.4, 6, 0.4, tx, h + 19.6, tz, K.NOIR, M.Metal)
		vu(2.6, 0.3, 0.3, tx, h + 23, tz, rgb(172, 132, 58), M.Metal)
		for k, y in { 7, y0 + 2.4, sommet + 4 } do
			K.croisee(face(tx, y, tz + 6.05, 0), 4, 5.6, k ~= (c == 1 and 2 or 1))
			K.croisee(face(tx + c * 6.05, y, tz, c * 90), 4, 5.6, k == 2)
		end
		K.croisee(face(tx, y0 + 2.4, tz - 6.05, 180), 4, 5.6, c > 0)
		-- Cheminées de brique, de part et d'autre du pignon
		b(4, 15, 4, c * 20.5, sommet + 11, fz - 17, rgb(96, 66, 62), M.Brick, "Cheminee")
		b(5, 1, 5, c * 20.5, sommet + 25.6, fz - 17, BORD, M.Concrete, "Cheminee")
		if c > 0 then
			local fumee = Instance.new("Smoke")
			fumee.Color, fumee.Opacity, fumee.RiseVelocity, fumee.Parent = rgb(120, 120, 130), 0.15, 3, b(2, 1, 2, c * 20.5, sommet + 26.4, fz - 17, K.NOIR, M.Slate, "Cheminee")
		end
	end
end

-- Deux annexes à l'arrière : la serre (ouest) et le garage (est). On y entre par la maison et on en sort par le jardin : une boucle de plus de chaque côté.
-- `o` en plus : mur, meubler(liste), armoire(position), lampe(part, portee, force, couleur), panneau. Renvoie où cacher du butin.
local function annexes(o)
	local K, M, V, rgb = batisseur(o), Enum.Material, Vector3.new, o.rgb
	local b, vu, rond = K.b, K.vu, K.rond
	local Z1, Z2 = -55, -29 -- au sud des tours, au nord du jardin
	do -- La serre : verre dépoli, fer vert, plantes trop grandes, lumière froide
		local x1, x2, xm = -63, -43.2, -53
		local FER, VERRE, TERRE = rgb(44, 74, 60), rgb(150, 204, 186), rgb(58, 42, 34)
		local FEUILLES = { rgb(48, 108, 62), rgb(70, 136, 66), rgb(36, 84, 66), rgb(96, 142, 58) }
		b(20, 1, 26, xm, 0, -42, rgb(120, 116, 108), M.Slate, "SolSerre")
		vu(5, 0.08, 26, xm, 1, -42, rgb(150, 132, 112), M.Brick, "SolSerre")
		local function vitrage(l, h, p, x, y, z, rot)
			local q = b(l, h, p, x, y, z, VERRE, M.Glass, "Verriere", rot)
			q.Transparency, q.Reflectance, q.CastShadow = 0.62, 0.08, false
			return q
		end
		b(1, 2.6, 26, x1, 1, -42, rgb(122, 74, 60), M.Brick, "MurSerre")
		vitrage(0.3, 8, 26, x1, 3.6, -42)
		b(20, 2.6, 1, xm, 1, Z2, rgb(122, 74, 60), M.Brick, "MurSerre")
		vitrage(20, 8, 0.3, xm, 3.6, Z2)
		for _, c in { -1, 1 } do -- la façade du jardin, ouverte au milieu
			b(6.2, 2.6, 1, xm + c * 6.9, 1, Z1, rgb(122, 74, 60), M.Brick, "MurSerre")
			vitrage(6.2, 8, 0.3, xm + c * 6.9, 3.6, Z1)
			b(0.7, 10.6, 0.9, xm + c * 3.7, 1, Z1, FER, M.Metal)
		end
		vitrage(6.8, 2.2, 0.3, xm, 9.4, Z1)
		local pente = math.atan2(5, 10)
		for _, c in { -1, 1 } do
			vitrage(11.4, 0.3, 26, xm + c * 5, 14, -42, CFrame.Angles(0, 0, -c * pente)).CanCollide = true
			K.pignon(20, 5, 0.3, xm, 11.6, c > 0 and Z1 or Z2, false, VERRE, M.Glass)
		end
		for k = 0, 6 do
			local z = Z1 + k * 26 / 6
			vu(0.5, 10.6, 0.5, x1, 1, z, FER, M.Metal)
			vu(0.5, 10.6, 0.5, x2, 1, z, FER, M.Metal)
			for _, c in { -1, 1 } do
				vu(11.4, 0.4, 0.4, xm + c * 5, 14, z, FER, M.Metal, nil, CFrame.Angles(0, 0, -c * pente))
			end
		end
		vu(0.6, 0.6, 26, xm, 16.5, -42, FER, M.Metal)
		-- Bacs de terre et jungle ; au milieu, le passage reste libre
		local rng = Random.new(12)
		for _, c in { -1, 1 } do
			local x, z0, l = xm + c * 7, c < 0 and -42 or -50.2, c < 0 and 22 or 8 -- à l'est, la porte de la maison
			b(4.6, 1.7, l, x, 1, z0, rgb(88, 64, 48), M.WoodPlanks, "BacSerre")
			vu(4, 0.2, l - 0.6, x, 2.6, z0, TERRE, M.Mud)
			for k = 1, math.floor(l / 2.2) do
				local px, pz, h = x + rng:NextNumber(-1.2, 1.2), z0 - l / 2 + k * 2.1, rng:NextNumber(1.8, 4.6)
				local teinte = FEUILLES[k % 4 + 1]
				vu(0.3, h, 0.3, px, 2.7, pz, FEUILLES[3], M.Grass)
				for f = 0, 3 do -- grandes feuilles retombantes
					vu(0.9, 0.16, h * 0.75, px, 2.6 + h, pz, teinte:Lerp(K.NOIR, f % 2 * 0.2), M.Grass, "Feuille", CFrame.Angles(0, f * math.pi / 2 + k, 0) * CFrame.Angles(math.rad(-24), 0, 0) * CFrame.new(0, 0, -h * 0.36))
				end
				if k % 3 == 0 then -- champignons qui luisent
					rond(0.9, 0.3, px + 1, 3.5, pz + 0.8, rgb(90, 226, 190), M.Neon)
					vu(0.25, 0.8, 0.25, px + 1, 2.7, pz + 0.8, rgb(210, 220, 200))
				end
			end
		end
		-- La plante du chasseur : elle a faim
		vu(0.7, 4.4, 0.7, -60, 2.6, -31.8, FEUILLES[3], M.Grass)
		for _, c in { -1, 1 } do
			vu(3, 1.1, 3, -60, c > 0 and 7.5 or 6.4, -31.8, rgb(168, 40, 52), M.Fabric, "PlanteCarnivore", CFrame.Angles(math.rad(c > 0 and 24 or -8), 0, 0))
			for k = -2, 2 do
				vu(0.24, 0.6, 0.24, -60 + k * 0.6, 7, -33.2, rgb(238, 230, 210), M.SmoothPlastic, "Dent")
			end
		end
		for _, z in { -49, -36 } do
			vu(0.1, 3, 0.1, xm, 12.9, z, K.NOIR)
			local l = rond(1.6, 1.4, xm, 11.6, z, rgb(170, 255, 200), M.Neon)
			o.lampe(l, 24, 1.1, rgb(140, 236, 170))
		end
		o.meubler({ { "PlanTravail", V(-53, 1, -31), 180 } })
		o.armoire(V(-56.8, 1, -24.8), "Armoire de jardin")
		b(7, 0.5, 2, xm, 0, Z1 - 1.4, K.PIERRE, M.Slate, "Marche")
	end
	do -- Le garage : béton, tubes froids, et le vieux pick-up du cerf
		local x1, x2, xm = 43.2, 63, 53
		local BETON, ROUGE, TOLE = rgb(98, 98, 104), rgb(122, 36, 32), rgb(140, 142, 150)
		b(20, 1, 26, xm, 0, -42, BETON, M.Concrete, "SolGarage")
		b(1, 11, 27, x2, 1, -42, o.mur, M.WoodPlanks, "MurGarage")
		b(20, 11, 1, xm, 1, Z2, o.mur, M.WoodPlanks, "MurGarage")
		for _, c in { -1, 1 } do
			b(4.4, 11, 1, xm + c * 7.8, 1, Z1, o.mur, M.WoodPlanks, "MurGarage")
			b(0.8, 9.4, 1.4, xm + c * 5.8, 1, Z1, K.BORD, M.Wood, "MurGarage")
		end
		b(11.4, 2.2, 1, xm, 9.8, Z1, o.mur, M.WoodPlanks, "MurGarage")
		for k = 0, 1 do -- la porte sectionnelle est restée coincée en haut
			vu(11, 1.4, 0.3, xm, 8.4 - k * 1.2, Z1 + 0.8 + k * 0.1, rgb(150, 50, 50), M.CorrodedMetal, "PorteGarage")
		end
		b(21, 0.6, 27, xm, 12, -42, rgb(70, 66, 74), M.WoodPlanks, "PlafondGarage")
		K.pignon(29, 7, 22, xm, 12.6, -42, true)
		for _, z in { -49, -36 } do
			vu(0.5, 0.3, 7, xm, 11.6, z, TOLE, M.Metal)
			o.lampe(vu(0.3, 0.2, 6.4, xm, 11.4, z, rgb(214, 232, 255), M.Neon), 24, 1.2, rgb(196, 220, 255))
		end
		-- Le pick-up, capot ouvert
		local px, pz = 55.4, -40
		b(6.4, 1.5, 14, px, 2.2, pz, ROUGE, M.CorrodedMetal, "PickUp")
		b(6, 2.6, 4.4, px, 3.7, pz + 0.4, ROUGE, M.CorrodedMetal, "PickUp")
		local vitre = b(5.6, 1.9, 4.5, px, 4, pz + 0.4, rgb(70, 92, 108), M.Glass, "PickUp")
		vitre.Transparency = 0.3
		for _, c in { -1, 1 } do
			b(0.4, 1.3, 5.6, px + c * 3, 3.7, pz - 4.2, ROUGE, M.CorrodedMetal, "PickUp")
			for _, z in { -4.4, 4.6 } do
				rond(2.8, 1, px + c * 2.9, 2.4, pz + z, K.NOIR, M.Rubber, "PickUp", CFrame.identity)
				rond(1.3, 1.1, px + c * 2.95, 2.4, pz + z, TOLE, M.Metal, "PickUp", CFrame.identity)
			end
			vu(1, 0.7, 0.2, px + c * 2.3, 2.8, pz + 7.05, rgb(255, 232, 180), M.Neon, "PickUp")
		end
		b(6, 1.3, 0.4, px, 3.7, pz - 6.9, ROUGE, M.CorrodedMetal, "PickUp")
		vu(5.8, 0.3, 4, px, 5.6, pz + 4.6, ROUGE, M.CorrodedMetal, "Capot", CFrame.Angles(math.rad(-48), 0, 0))
		vu(3.6, 0.9, 3, px, 3.7, pz + 5, rgb(60, 60, 66), M.DiamondPlate, "Moteur")
		-- Pneus, bidons, flaque d'huile, outils au mur
		for k = 0, 2 do
			rond(3, 0.9, 46.4, 1 + k * 0.9, -51.6, k % 2 == 0 and K.NOIR or rgb(44, 42, 46), M.Rubber, "Pneu")
		end
		rond(5, 0.06, 50, 1, -47, rgb(22, 20, 26), M.SmoothPlastic, "Flaque").CanCollide = false
		for k, c in { rgb(150, 50, 44), rgb(196, 148, 54), rgb(60, 88, 110) } do
			b(1.4, 2, 0.9, 60.8, 1, -34 - k * 1.9, c, M.Metal, "Bidon")
		end
		vu(0.3, 4.4, 9, 62.3, 5.4, -42, rgb(126, 92, 62), M.WoodPlanks, "Outils")
		for k = -3, 3 do
			vu(0.2, 1.8 + k % 3 * 0.5, 0.4, 62, 6.4, -42 + k * 1.2, TOLE, M.Metal, "Outils")
			vu(0.3, 0.7, 0.7, 62, 6, -42 + k * 1.2, ({ ROUGE, rgb(196, 148, 54) })[k % 2 + 1], M.Wood, "Outils")
		end
		o.panneau(o.dossier, V(9, 1.8, 0.3), V(xm, 9.6, Z2 - 0.8), rgb(200, 180, 60), "PAS TOUCHE À MON CAMION", 60).Parent.Parent.Orientation = V(0, 180, 1.5)
		o.meubler({ { "PlanTravail", V(47, 1, -31.4), 180 }, { "Etagere", V(44.9, 1, -34.8), 90 } })
		o.armoire(V(49.4, 1, -43.6), "Casier du garage")
		b(12, 0.5, 2, xm, 0, Z1 - 1.4, K.PIERRE, M.Slate, "Marche")
	end
	do -- Devant la serre : le potager et son épouvantail. Devant le garage : le bois du chasseur et son billot.
		local CITROUILLE, PAILLE, ECORCE = rgb(206, 104, 34), rgb(178, 148, 84), rgb(88, 62, 46)
		for k = 0, 3 do
			local z = -61 - k * 5
			vu(15, 0.5, 2.6, -53, 0, z, rgb(58, 42, 34), M.Mud, "Potager")
			for i = 0, 3 do
				local x, d = -58.6 + i * 3.8 + k % 2, 1.4 + (i * 7 + k * 3) % 4 * 0.3
				if k % 2 == 0 then
					rond(d, d * 0.72, x, 0.4, z, CITROUILLE, M.SmoothPlastic, "Citrouille")
					rond(d * 0.8, d * 0.84, x, 0.36, z, rgb(182, 86, 28), M.SmoothPlastic, "Citrouille")
					vu(0.2, 0.5, 0.2, x, 0.4 + d * 0.8, z, rgb(70, 92, 44), M.Grass)
				else
					vu(1.6, 1.1, 1.6, x, 0.4, z, rgb(74, 118, 62), M.Grass, "Chou", CFrame.Angles(0, i, 0))
				end
			end
		end
		b(0.6, 7.4, 0.6, -61, 0, -78.6, ECORCE, M.Wood, "Epouvantail")
		vu(6, 0.5, 0.5, -61, 5.2, -78.6, ECORCE, M.Wood, "Epouvantail")
		vu(2.6, 3, 1.4, -61, 3.2, -78.6, rgb(122, 36, 32), M.Fabric, "Epouvantail")
		vu(1.9, 1.9, 1.7, -61, 6.5, -78.6, PAILLE, M.Fabric, "Epouvantail", CFrame.Angles(0, 0, 0.16))
		for _, c in { -1, 1 } do -- des bois en branches et deux boutons rouges : le chasseur se prend pour un artiste
			vu(0.24, 2.6, 0.24, -61 + c * 1.1, 8.2, -78.6, ECORCE, M.Wood, "Epouvantail", CFrame.Angles(0, 0, -c * 0.5))
			vu(0.24, 1.2, 0.24, -61 + c * 1.9, 9, -78.6, ECORCE, M.Wood, "Epouvantail", CFrame.Angles(0, 0, c * 0.4))
			vu(0.34, 0.34, 0.12, -61 + c * 0.42, 7.4, -77.7, rgb(220, 40, 36), M.SmoothPlastic, "Epouvantail")
		end
		for r = 0, 2 do -- bûches
			for i = 0, 4 - r do
				rond(1.5, 5, 61.4 - r * 0.02, 0.75 + r * 1.3, -61 - i * 1.55 - r * 0.78, i % 2 == 0 and ECORCE or rgb(104, 76, 54), M.Wood, "Buche", CFrame.identity)
			end
		end
		b(5, 4.4, 8.4, 61.4, 0, -64.2, ECORCE, nil, "Boite").Transparency = 1
		rond(3, 2, 53.6, 0, -66, ECORCE, M.Wood, "Billot")
		rond(2.7, 0.06, 53.6, 2, -66, rgb(186, 146, 98), M.Wood, "Billot").CanCollide = false
		vu(0.3, 3.4, 0.3, 54.4, 2.4, -66, rgb(150, 108, 70), M.Wood, "Hachette", CFrame.Angles(0, 0, -0.5))
		vu(1.5, 1, 0.24, 53.5, 1.9, -66, rgb(160, 164, 172), M.Metal, "Hachette", CFrame.Angles(0, 0, -0.5))
	end
	return { V(-50, 1, -37), V(48, 1, -40), V(-55.6, 1, -51), V(50, 1, -52) }
end

-- La rue et le devant du manoir : c'est par là que les ratons arrivent. `o` : { rgb, bloc (dans le décor), lumiere, mx = demi-largeur, mz = façade, gx, gz = bord du jardin }.
local function rue(o)
	local M, V, rgb, mz, gz = Enum.Material, Vector3.new, o.rgb, o.mz, o.gz
	local Cy, NOIR, BOIS, BRAISE = Enum.PartType.Cylinder, rgb(28, 27, 32), rgb(84, 62, 50), rgb(255, 170, 70)
	local rng = Random.new(9)
	local function b(l, h, p, x, y, z, couleur, matiere, rot, forme, nom) -- y : le centre
		local q = o.bloc(V(l, h, p), V(x, y, z), couleur, matiere, nom or "Haie", forme)
		if rot then
			q.CFrame *= rot
		end
		q.CastShadow = l * h * p > 14
		return q
	end
	local function a(x, y, z)
		return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
	end
	local FEUILLES = { rgb(44, 78, 46), rgb(56, 94, 50), rgb(70, 108, 56), rgb(38, 66, 44) }
	local function feuille()
		return FEUILLES[rng:NextInteger(1, 4)]
	end
	-- Une haie : muret de pierre, cœur sombre, puis des touffes inégales. Mal taillée : elle appartient à un cerf.
	local function haie(x1, x2, z)
		local l, x = x2 - x1, (x1 + x2) / 2
		b(l, 1.1, 2.8, x, 0.55, z, rgb(92, 88, 96), M.Cobblestone)
		b(l + 0.3, 0.24, 3.1, x, 1.2, z, rgb(120, 114, 118), M.Slate)
		b(l - 0.4, 2.8, 1.9, x, 2.7, z, rgb(30, 52, 36), M.Grass)
		local n = math.max(2, math.round(l / 2.1))
		for k = 1, n do
			local e = l / n
			local cx = x1 + e * (k - 0.5)
			local h = 2.6 + rng:NextNumber(0, 0.7)
			b(e * 1.06, h, 2.3 + rng:NextNumber(0, 0.5), cx, 1.3 + h / 2, z, feuille(), M.LeafyGrass, a(0, rng:NextNumber(-7, 7), rng:NextNumber(-3, 3)))
			b(e * 0.7, 0.6, 1.5, cx + rng:NextNumber(-0.4, 0.4), 1.4 + h, z + rng:NextNumber(-0.3, 0.3), feuille(), M.LeafyGrass, a(0, rng:NextNumber(-30, 30), rng:NextNumber(-8, 8)))
			for _, c in { -1, 1 } do
				b(e * 0.6, 1, 0.5, cx + rng:NextNumber(-0.5, 0.5), rng:NextNumber(1.9, 3.4), z + c * 1.35, feuille(), M.LeafyGrass, a(0, rng:NextNumber(-16, 16), rng:NextNumber(-20, 20)))
			end
			if k % 3 == 1 then -- une branche a échappé au sécateur, une autre a fleuri
				b(0.14, 1.5, 0.14, cx, 2.1 + h, z, BOIS, M.Wood, a(rng:NextNumber(-16, 16), 0, rng:NextNumber(-20, 20)))
				b(0.55, 0.45, 0.55, cx + 0.1, 2.8 + h, z, feuille(), M.LeafyGrass, a(0, 30, 20))
				for q = 0, 1 do
					b(0.36, 0.36, 0.2, cx + 0.5 - q * 0.8, 2.6 + q * 0.7, z + 1.66, k % 2 == 0 and rgb(196, 70, 74) or rgb(222, 206, 176), M.Fabric, a(0, 0, 45))
				end
			end
		end
	end
	local z = gz + 2.6
	haie(-o.gx, -15.4, z)
	haie(15.4, o.mx + 1, z)
	haie(o.mx + 15, o.gx, z)
	-- De part et d'autre du portail, deux buis taillés à la hache : le cerf, et son repas préféré.
	for _, s in { -1, 1 } do
		b(3.6, 1.6, 3.6, s * 13.4, 0.8, z, rgb(92, 88, 96), M.Cobblestone)
		b(4, 0.3, 4, s * 13.4, 1.7, z, rgb(120, 114, 118), M.Slate)
		b(2.6, 1.5, 2.4, s * 13.4, 2.6, z, FEUILLES[1], M.LeafyGrass)
		b(2.9, 2.5, 2.7, s * 13.4, 4.4, z, FEUILLES[2], M.LeafyGrass)
		b(s < 0 and 1.2 or 1, s < 0 and 1.3 or 0.8, 1.3, s * 13.4, 3.9, z + 1.7, FEUILLES[3], M.LeafyGrass)
		b(0.5, 0.36, 0.3, s * 13.4, s < 0 and 4.3 or 4.1, z + 2.4, NOIR, M.Slate)
		for _, c in { -1, 1 } do
			b(0.44, 0.4, 0.2, s * 13.4 + c * 0.72, 5, z + 1.42, s < 0 and rgb(255, 60, 44) or rgb(240, 232, 214), s < 0 and M.Neon or M.SmoothPlastic, a(0, 0, s < 0 and c * 16 or 0))
			if s < 0 then
				for _, t in { { 1.1, 6.6, 2.2, -34 }, { 2, 7.8, 1.9, -12 }, { 1.95, 7.3, 1.4, -72 }, { 1.2, 7.4, 1.2, 14 } } do -- sa ramure : du bois mort
					b(0.3, t[3], 0.3, s * 13.4 + c * t[1], t[2], z, rgb(150, 128, 98), M.Wood, a(0, 0, c * t[4]))
				end
			else
				b(0.9, 0.9, 0.7, s * 13.4 + c, 5.9, z, FEUILLES[2], M.LeafyGrass, a(0, 0, 45))
				b(1.05, 0.8, 0.12, s * 13.4 + c * 0.72, 4.95, z + 1.36, FEUILLES[4]:Lerp(NOIR, 0.6), M.LeafyGrass, a(0, 0, c * -12))
			end
		end
	end
	-- La grille du portail, restée ouverte : deux battants de fer.
	for _, s in { -1, 1 } do
		local cf = CFrame.new(s * 8, 0, gz) * a(0, s * 72)
		local function fer(l, h, x, y)
			local q = b(l, h, 0.24, 0, 0, 0, rgb(44, 42, 50), M.Metal, nil, nil, "Grille")
			q.CFrame, q.CanCollide = cf * CFrame.new(-s * x, y, 0), false
		end
		fer(6.4, 0.3, 3.2, 1)
		fer(6.4, 0.3, 3.2, 6)
		for k = 0, 6 do
			fer(0.24, 7 + math.sin(k / 6 * math.pi) * 1.4, 0.2 + k, 4)
			local pointe = b(0.44, 0.44, 0.24, 0, 0, 0, rgb(44, 42, 50), M.Metal, nil, nil, "Grille")
			pointe.CFrame, pointe.CanCollide = cf * CFrame.new(-s * (0.2 + k), 7.6 + math.sin(k / 6 * math.pi) * 0.7, 0) * a(0, 0, 45), false
		end
	end
	-- Massifs au pied de la façade, lierre qui grimpe, citrouilles sur les marches.
	for _, s in { -1, 1 } do
		b(24, 0.5, 2.6, s * 28, 0.3, mz + 4.4, rgb(58, 44, 38), M.Ground, nil, nil, "Massif")
		b(24.6, 0.7, 0.4, s * 28, 0.4, mz + 5.8, rgb(120, 114, 118), M.Cobblestone, nil, nil, "Massif")
		for k = 0, 8 do
			local x, h = s * (17.6 + k * 2.6), rng:NextNumber(1, 1.9)
			b(1.7, h, 1.5, x, 0.5 + h / 2, mz + 4.4, feuille(), M.LeafyGrass, a(0, k * 31, 0), nil, "Massif").CanCollide = false
			for q = 0, 2 do
				b(0.4, 0.4, 0.4, x - 0.5 + q * 0.5, 0.7 + h, mz + 4.8 - q * 0.4, ({ rgb(196, 70, 74), rgb(222, 206, 176), rgb(196, 140, 60) })[k % 3 + 1], M.Fabric, a(20, q * 40, 45), nil, "Massif").CanCollide = false
			end
		end
		for k = 0, 21 do -- le lierre suit l'angle de la tour, plus rare en montant
			local h = k * 0.85
			b(rng:NextNumber(1, 2.2), rng:NextNumber(0.8, 1.4), 0.24, s * (44 + rng:NextNumber(0, 1) * math.max(0.6, 5 - h * 0.24)), 1 + h, mz + 8.2, feuille(), M.LeafyGrass, a(0, 0, rng:NextNumber(-30, 30)), nil, "Lierre").CanCollide = false
		end
		local cx, cz = s * 5.8, mz + 11.4
		b(1.9, 1.5, 1.9, cx, 0.95, cz, rgb(190, 98, 34), M.SmoothPlastic, nil, nil, "Citrouille")
		b(2.1, 1.2, 1.4, cx, 0.95, cz, rgb(206, 110, 40), M.SmoothPlastic, nil, nil, "Citrouille")
		b(0.3, 0.6, 0.3, cx, 1.9, cz, rgb(76, 84, 46), M.Wood, a(0, 0, 16), nil, "Citrouille")
		for _, c in { -1, 1 } do
			b(0.4, 0.4, 0.12, cx + c * 0.45, 1.2, cz + 0.96, BRAISE, M.Neon, a(0, 0, 45), nil, "Citrouille")
		end
		o.lumiere(b(1.1, 0.24, 0.12, cx, 0.7, cz + 0.96, BRAISE, M.Neon, nil, nil, "Citrouille"), 9, 0.9, BRAISE)
	end
	-- La voiture du cerf : un vieux break, une ramure ficelée sur la galerie.
	local cf = CFrame.new(o.mx + 7.8, 0, 73)
	local function v(l, h, p, x, y, zz, couleur, matiere, rot, forme)
		local q = b(l, h, p, 0, 0, 0, couleur, matiere or M.Metal, nil, forme, "Voiture")
		q.CFrame = cf * CFrame.new(x, y, zz) * (rot or CFrame.identity)
		return q
	end
	local ROUGE, CHROME, VERRE = rgb(128, 42, 38), rgb(156, 152, 156), rgb(52, 68, 84)
	v(6.4, 1.5, 13, 0, 1.9, 0, ROUGE)
	v(6.1, 0.9, 13.1, 0, 2.7, 0, ROUGE:Lerp(NOIR, 0.12))
	v(5.6, 0.3, 4, 0, 3.25, -4.2, ROUGE, nil, a(3))
	for _, s in { -1, 1 } do
		v(0.14, 0.9, 12, s * 3.2, 2.1, 0, rgb(112, 78, 50), M.Wood) -- les flancs en bois
		v(0.18, 0.16, 12.4, s * 3.22, 2.62, 0, CHROME)
		for _, zz in { -2.1, 1.1, 4.2, 6.3 } do
			v(0.3, 1.8, 0.3, s * 2.75, 4.1, zz, ROUGE, nil, a(zz < -2 and 24 or 0))
		end
		for _, zz in { -0.4, 2.7, 5.3 } do
			v(0.12, 1.4, 2.4, s * 2.72, 4.05, zz, VERRE, M.Glass)
			v(0.2, 0.2, 0.7, s * 3.26, 2.95, zz + 0.4, CHROME)
		end
		for _, zz in { -4, 4.5 } do
			v(0.9, 2.5, 2.5, s * 2.9, 1.25, zz, NOIR, M.Rubber, nil, Cy)
			v(0.96, 1.4, 1.4, s * 2.92, 1.25, zz, CHROME, nil, nil, Cy)
			v(0.4, 0.3, 3.2, s * 3.1, 2.65, zz, ROUGE:Lerp(NOIR, 0.3))
		end
		v(0.7, 0.4, 0.4, s * 3.4, 3.5, -2.2, ROUGE) -- rétroviseur
		v(0.2, 0.4, 5.6, s * 2.2, 5.3, 2, NOIR)
		v(1, 0.9, 0.2, s * 2.3, 2.5, 6.6, rgb(200, 40, 36), M.Neon)
		v(1.3, 1.3, 0.2, s * 2.3, 2.4, -6.5, CHROME)
		local phare = v(0.95, 0.95, 0.2, s * 2.3, 2.4, -6.6, rgb(255, 240, 200), M.Neon)
		local faisceau = Instance.new("SpotLight")
		faisceau.Face, faisceau.Range, faisceau.Angle, faisceau.Brightness, faisceau.Parent = Enum.NormalId.Front, 26, 45, 2, phare
		for _, t in { { 0.8, 6.3, 0.4, 2.2, 58 }, { 1.9, 7, 0.4, 1.7, 14 }, { 1.5, 6.9, 1, 1.4, -20 } } do -- la ramure
			v(0.32, t[4], 0.32, s * t[1], t[2], 1 + t[3], rgb(206, 190, 158), M.Limestone, a(-20, 0, s * -t[5]))
		end
	end
	v(5.2, 0.26, 8.6, 0, 5, 2.2, ROUGE:Lerp(NOIR, 0.1))
	v(5, 1.5, 0.12, 0, 4.1, -2.4, VERRE, M.Glass, a(24))
	v(4.8, 1.3, 0.12, 0, 4.1, 6.4, VERRE, M.Glass)
	v(3.2, 0.8, 0.2, 0, 2.4, -6.55, NOIR)
	for k = -2, 2 do
		v(0.12, 0.8, 0.24, k * 0.6, 2.4, -6.6, CHROME)
	end
	for _, zz in { -6.8, 6.8 } do
		v(6.7, 0.5, 0.5, 0, 1.4, zz, CHROME)
	end
	v(1.8, 0.7, 0.1, 0, 2, 6.62, rgb(222, 214, 190))
	for _, zz in { 0.4, 3.6 } do
		v(4.8, 0.2, 0.3, 0, 5.55, zz, NOIR)
	end
	v(4.4, 0.12, 0.3, 0, 5.9, 1.2, rgb(190, 132, 52), M.Fabric) -- la sangle
	-- Au bord de la rue : poubelles du voisin, sac éventré, bouche d'incendie.
	for k, x in { -21, -23.6 } do
		b(2.8, 2, 2, x, 2, gz + 6.4, rgb(70, 84, 76), M.CorrodedMetal, a(0, 0, 90), Cy, "Rue")
		b(0.24, 2.3, 2.3, x + (k == 1 and 0.3 or 0), k == 1 and 3.6 or 3.4, gz + 6.4, rgb(104, 104, 110), M.Metal, a(0, 0, k == 1 and 78 or 90), Cy, "Rue")
	end
	b(1.8, 1.2, 1.6, -18.8, 1.1, gz + 6.2, NOIR, M.Fabric, a(0, 20, 8), nil, "Rue")
	for k = 0, 3 do
		b(0.7, 0.16, 0.5, -17.6 + k * 0.6, 0.65, gz + 5.6 + k % 2, ({ rgb(196, 140, 60), rgb(206, 200, 190), rgb(150, 74, 44), rgb(96, 120, 70) })[k + 1], M.Cardboard, a(0, k * 47), nil, "Rue").CanCollide = false
	end
	for _, q in { { 1.9, 1, 1.6 }, { 0.5, 1.5, 0.7 }, { 0.6, 0.8, 2.9 } } do
		b(q[1], q[2], q[2], 22, q[3], gz + 6.4, rgb(166, 48, 40), M.Metal, a(0, 0, 90), Cy, "Rue")
	end
	b(1.7, 0.5, 0.5, 22, 1.9, gz + 6.4, rgb(196, 160, 70), M.Metal, nil, Cy, "Rue")
	-- Bornes invisibles : on arrive ici, on ne part pas en ville.
	for _, q in { { 1, 40, -41.5, gz + 5 }, { 1, 40, 41.5, gz + 5 }, { 84, 1, 0, gz + 24.5 } } do
		local mur = b(q[1], 40, q[2], q[3], 20, q[4], NOIR, nil, nil, nil, "Barriere")
		mur.Transparency, mur.CastShadow, mur.CanQuery = 1, false, false
	end
end

---------------------------------------------------------------- Objets à lancer et lieux

-- { son, casse, touche = message, pièces : { taille, position, couleur, matière, forme, rotation } }. La première pièce porte les collisions.
-- Une boule de taille inégale devient un ovale (SpecialMesh).
local PROJECTILES = {}
do
	local V, M, C = Vector3.new, Enum.Material, Color3.fromRGB
	local Bo, Cy = Enum.PartType.Ball, Enum.PartType.Cylinder
	local DEBOUT = CFrame.Angles(0, 0, math.rad(90))
	local function tour(...) -- empile des disques { hauteur du milieu, épaisseur, diamètre, couleur, matière } : la silhouette d'un objet tourné
		local t = {}
		for _, d in { ... } do
			table.insert(t, { V(d[2], d[3], d[3]), V(0, d[1], 0), d[4], d[5], Cy, DEBOUT })
		end
		return t
	end
	local BLEU, NUIT, OR = C(36, 74, 112), C(22, 44, 74), C(196, 152, 70)
	-- Une vraie amphore : pied étroit, panse, épaule, col, lèvre dorée, deux anses.
	local vase = tour(
		{ 0.05, 0.5, 1.3, BLEU, M.Marble }, { -0.7, 0.12, 0.72, OR, M.Metal }, { -0.58, 0.16, 0.56, NUIT, M.Marble }, { -0.42, 0.2, 0.82, BLEU, M.Marble }, { -0.26, 0.16, 1.08, BLEU, M.Marble },
		{ 0.34, 0.12, 1.2, OR, M.Metal }, { 0.45, 0.14, 1.04, BLEU, M.Marble }, { 0.58, 0.14, 0.76, BLEU, M.Marble }, { 0.8, 0.34, 0.46, NUIT, M.Marble }, { 1, 0.1, 0.66, OR, M.Metal }, { 1.03, 0.1, 0.48, C(12, 14, 20), M.Slate })
	for _, s in { -1, 1 } do
		table.insert(vase, { V(0.34, 0.1, 0.12), V(s * 0.4, 0.88, 0), OR, M.Metal, nil, CFrame.Angles(0, 0, s * -0.3) })
		table.insert(vase, { V(0.1, 0.42, 0.12), V(s * 0.54, 0.66, 0), OR, M.Metal, nil, CFrame.Angles(0, 0, s * 0.12) })
	end
	for k = 0, 5 do -- une frise de losanges autour de la panse
		local a = CFrame.Angles(0, k * math.pi / 3, 0)
		table.insert(vase, { V(0.24, 0.24, 0.08), a * V(0, 0.06, -0.64), C(214, 196, 152), M.Marble, nil, a * CFrame.Angles(0, 0, math.pi / 4) })
	end
	vase.son, vase.casse = "verre", true
	PROJECTILES.Vase = vase

	local FONTE, CUIVRE, BOIS = C(48, 47, 50), C(176, 100, 60), C(74, 46, 32)
	local poele = tour({ 0, 0.66, 1.42, CUIVRE, M.Metal }, { -0.36, 0.1, 1.3, FONTE, M.Metal }, { 0.36, 0.1, 1.54, C(206, 134, 88), M.Metal }, { 0.4, 0.06, 1.32, C(20, 18, 18), M.Slate }, { 0.34, 0.05, 1.3, C(150, 70, 34), M.SmoothPlastic })
	for _, d in {
		{ V(0.5, 0.16, 0.3), V(0.86, 0.22, 0), FONTE, M.Metal }, { V(1.1, 0.2, 0.26), V(1.56, 0.32, 0), BOIS, M.Wood, nil, CFrame.Angles(0, 0, 0.12) }, { V(0.14, 0.26, 0.32), V(2.1, 0.39, 0), FONTE, M.Metal, nil, CFrame.Angles(0, 0, 0.12) },
		{ V(0.09, 0.09, 0.09), V(0.76, 0.24, 0.09), OR, M.Metal, Bo }, { V(0.09, 0.09, 0.09), V(0.76, 0.24, -0.09), OR, M.Metal, Bo }, { V(0.2, 0.14, 0.5), V(-0.78, 0.18, 0), FONTE, M.Metal },
	} do
		table.insert(poele, d)
	end
	poele.son = "metal"
	PROJECTILES.Casserole = poele

	-- Le canard de bain, en vieux caoutchouc : un œil de travers et un nœud papillon.
	local JAUNE, OMBRE, BEC = C(222, 172, 44), C(186, 134, 30), C(196, 88, 30)
	PROJECTILES.Canard = {
		son = "couine", touche = "COUIC ! En pleine tête",
		{ V(1.6, 0.95, 1.15), V(0.1, 0, 0), JAUNE, M.SmoothPlastic, Bo }, { V(1.3, 0.5, 0.95), V(0.1, -0.28, 0), OMBRE, M.SmoothPlastic, Bo },
		{ V(0.7, 0.4, 0.5), V(0.82, 0.28, 0), JAUNE, M.SmoothPlastic, Bo, CFrame.Angles(0, 0, 0.75) }, { V(0.5, 0.6, 0.6), V(-0.4, 0.38, 0), JAUNE, M.SmoothPlastic, Bo }, { V(0.92, 0.9, 0.9), V(-0.5, 0.82, 0), JAUNE, M.SmoothPlastic, Bo },
		{ V(0.9, 0.5, 0.2), V(0.18, 0.08, 0.54), OMBRE, M.SmoothPlastic, Bo, CFrame.Angles(0, 0, 0.25) }, { V(0.9, 0.5, 0.2), V(0.18, 0.08, -0.54), OMBRE, M.SmoothPlastic, Bo, CFrame.Angles(0, 0, 0.25) },
		{ V(0.5, 0.14, 0.52), V(-1, 0.82, 0), BEC, M.SmoothPlastic, Bo, CFrame.Angles(0, 0, -0.12) }, { V(0.38, 0.12, 0.42), V(-0.94, 0.7, 0), C(150, 60, 22), M.SmoothPlastic, Bo, CFrame.Angles(0, 0, 0.16) },
		{ V(0.16, 0.3, 0.3), V(-0.84, 1, 0.24), C(240, 234, 220), M.SmoothPlastic, Bo }, { V(0.16, 0.3, 0.3), V(-0.84, 1, -0.24), C(240, 234, 220), M.SmoothPlastic, Bo }, { V(0.1, 0.15, 0.15), V(-0.92, 1.02, 0.2), C(14, 12, 12), M.SmoothPlastic, Bo }, { V(0.1, 0.15, 0.15), V(-0.92, 0.94, -0.29), C(14, 12, 12), M.SmoothPlastic, Bo },
		{ V(0.16, 0.3, 0.34), V(-0.72, 0.38, 0.2), C(142, 32, 34), M.Fabric, nil, CFrame.Angles(0.3, 0, 0.3) }, { V(0.16, 0.3, 0.34), V(-0.72, 0.38, -0.2), C(142, 32, 34), M.Fabric, nil, CFrame.Angles(-0.3, 0, 0.3) }, { V(0.2, 0.17, 0.17), V(-0.74, 0.38, 0), C(104, 20, 24), M.Fabric },
	}

	-- Le réveil : deux cloches, un marteau, des aiguilles à minuit moins cinq. Celui-là s'entend de loin.
	local EMAIL, ACIER = C(120, 34, 34), C(176, 176, 182)
	PROJECTILES.Reveil = {
		son = "metal", sonne = true, touche = "DRRRING ! En pleine tête",
		{ V(0.6, 1.36, 1.36), V(0, 0, 0), EMAIL, M.Metal, Cy, CFrame.Angles(0, math.pi / 2, 0) }, { V(0.1, 1.42, 1.42), V(0, 0, -0.3), ACIER, M.Metal, Cy, CFrame.Angles(0, math.pi / 2, 0) }, { V(0.1, 1.2, 1.2), V(0, 0, -0.33), C(236, 224, 190), M.SmoothPlastic, Cy, CFrame.Angles(0, math.pi / 2, 0) },
		{ V(0.08, 0.5, 0.05), V(0, 0.22, -0.4), C(18, 16, 18), M.Metal }, { V(0.09, 0.36, 0.05), V(-0.1, 0.16, -0.41), C(18, 16, 18), M.Metal, nil, CFrame.Angles(0, 0, 0.52) }, { V(0.16, 0.16, 0.1), V(0, 0, -0.4), OR, M.Metal, Bo },
		{ V(0.05, 0.16, 0.05), V(0, 0.48, -0.39), EMAIL }, { V(0.05, 0.16, 0.05), V(0, -0.48, -0.39), EMAIL }, { V(0.16, 0.05, 0.05), V(0.48, 0, -0.39), EMAIL }, { V(0.16, 0.05, 0.05), V(-0.48, 0, -0.39), EMAIL },
		{ V(0.62, 0.44, 0.62), V(-0.42, 0.82, 0), ACIER, M.Metal, Bo, CFrame.Angles(0, 0, 0.45) }, { V(0.62, 0.44, 0.62), V(0.42, 0.82, 0), ACIER, M.Metal, Bo, CFrame.Angles(0, 0, -0.45) }, { V(0.07, 0.4, 0.07), V(0, 0.82, 0), C(60, 58, 62), M.Metal }, { V(0.24, 0.18, 0.18), V(0, 1.02, 0), OR, M.Metal },
		{ V(0.16, 0.42, 0.16), V(-0.42, -0.72, 0), OR, M.Metal, nil, CFrame.Angles(0, 0, -0.5) }, { V(0.16, 0.42, 0.16), V(0.42, -0.72, 0), OR, M.Metal, nil, CFrame.Angles(0, 0, 0.5) },
	}

	-- La balle de baseball : deux arcs de couture rouge.
	local balle = { son = "frappe", touche = "STRIKE !", { V(1, 1, 1), V(0, 0, 0), C(240, 236, 224), M.SmoothPlastic, Bo } }
	for k = 0, 9 do
		local a, c = (k % 5 - 2) * 0.42, k < 5 and 1 or -1
		table.insert(balle, { V(0.2, 0.05, 0.05), V(c * (0.47 - math.abs(a) * 0.2), math.sin(a) * 0.44, -0.2 - math.cos(a) * 0.12), C(196, 40, 44), M.SmoothPlastic, nil, CFrame.Angles(0, c * 1, c * a) })
	end
	PROJECTILES.Balle = balle

	-- La citrouille : huit côtes, une queue tordue, et un sourire qui n'est plus tout frais.
	local citrouille = { son = "craquement", casse = true, { V(1.1, 1.05, 1.1), V(0, 0, 0), C(176, 84, 24), M.SmoothPlastic, Bo } }
	for k = 0, 7 do
		local a = CFrame.Angles(0, k * math.pi / 4, 0)
		table.insert(citrouille, { V(0.62, 1.08, 0.7), a * V(0, 0, -0.42), k % 2 == 0 and C(204, 104, 32) or C(186, 90, 26), M.SmoothPlastic, Bo, a })
	end
	for _, d in {
		{ V(0.24, 0.4, 0.22), V(0.04, 0.62, 0), C(74, 84, 44), M.Wood, nil, CFrame.Angles(0, 0, -0.25) }, { V(0.4, 0.05, 0.3), V(0.26, 0.54, 0.1), C(62, 88, 42), M.Grass, nil, CFrame.Angles(0, 0.4, -0.3) },
		{ V(0.24, 0.24, 0.12), V(-0.27, 0.16, -0.72), C(28, 14, 8), M.SmoothPlastic, nil, CFrame.Angles(0, 0.35, math.pi / 4) }, { V(0.24, 0.24, 0.12), V(0.27, 0.16, -0.72), C(28, 14, 8), M.SmoothPlastic, nil, CFrame.Angles(0, -0.35, math.pi / 4) },
		{ V(0.7, 0.14, 0.12), V(0, -0.18, -0.75), C(28, 14, 8), M.SmoothPlastic }, { V(0.14, 0.12, 0.14), V(-0.14, -0.14, -0.76), C(204, 104, 32), M.SmoothPlastic }, { V(0.14, 0.12, 0.14), V(0.16, -0.22, -0.76), C(204, 104, 32), M.SmoothPlastic },
	} do
		table.insert(citrouille, d)
	end
	PROJECTILES.Citrouille = citrouille

	-- Les armes : pistolet, taser, batte, extincteur, et rien d'autre. À usage unique ; comment elles frappent : Partie.degainer.
	local FONTE, BOIS_, ROUGE_ = C(46, 46, 50), C(104, 78, 54), C(104, 38, 36)
	local NOIR_, CROSSE, CANON = C(34, 35, 38), C(48, 38, 32), C(58, 60, 64)
	PROJECTILES.Pistolet = { -- un vieux pistolet de gardien, usé : le canon vers l'avant (-Z)
		son = "metal", arme = true,
		{ V(0.24, 0.3, 1.5), V(0, 0.32, -0.3), CANON, M.Metal },
		{ V(0.2, 0.2, 1.3), V(0, 0.1, -0.24), NOIR_, M.Metal }, { V(0.22, 0.82, 0.42), V(0, -0.3, 0.3), CROSSE, M.Wood, nil, CFrame.Angles(math.rad(-14), 0, 0) },
		{ V(0.12, 0.12, 0.12), V(0, 0.32, -1.07), C(12, 12, 13), M.Metal, Cy, CFrame.Angles(0, math.pi / 2, 0) }, { V(0.07, 0.07, 0.42), V(0, -0.16, -0.12), NOIR_, M.Metal }, { V(0.07, 0.24, 0.07), V(0, -0.05, -0.32), NOIR_, M.Metal },
		{ V(0.06, 0.2, 0.08), V(0, -0.02, -0.04), CANON, M.Metal, nil, CFrame.Angles(0.3, 0, 0) }, { V(0.05, 0.09, 0.1), V(0, 0.51, -0.95), NOIR_, M.Metal }, { V(0.16, 0.09, 0.08), V(0, 0.51, 0.36), NOIR_, M.Metal },
		{ V(0.26, 0.2, 0.05), V(0, 0.32, 0.2), NOIR_, M.Metal }, { V(0.26, 0.2, 0.05), V(0, 0.32, 0.3), NOIR_, M.Metal }, { V(0.12, 0.2, 0.1), V(0, 0.42, 0.5), CANON, M.Metal, nil, CFrame.Angles(-0.4, 0, 0) },
	}
	PROJECTILES.Taser = { -- un boîtier trapu, deux dents d'acier au bout, une bande ocre passée
		son = "metal", arme = true,
		{ V(0.36, 0.42, 1.1), V(0, 0.24, -0.2), NOIR_, M.SmoothPlastic },
		{ V(0.3, 0.8, 0.4), V(0, -0.32, 0.22), NOIR_, M.SmoothPlastic, nil, CFrame.Angles(math.rad(-10), 0, 0) }, { V(0.38, 0.14, 0.7), V(0, 0.3, -0.16), C(142, 112, 56), M.SmoothPlastic },
		{ V(0.4, 0.46, 0.22), V(0, 0.24, -0.84), C(52, 53, 56), M.SmoothPlastic }, { V(0.06, 0.2, 0.16), V(-0.11, 0.24, -1), CANON, M.Metal }, { V(0.06, 0.2, 0.16), V(0.11, 0.24, -1), CANON, M.Metal },
		{ V(0.1, 0.2, 0.1), V(0, -0.06, -0.12), CANON, M.Metal }, { V(0.16, 0.06, 0.24), V(0, 0.48, 0.12), CANON, M.Metal },
	}
	PROJECTILES.Batte = {
		son = "frappe", arme = true, touche = "CRAC !", -- la première pièce est droite : c'est elle qui donne son sens à l'objet
		{ V(0.12, 2.6, 0.12), V(0, 0, 0), BOIS_, M.Wood },
		{ V(1.2, 0.46, 0.46), V(0, 1.1, 0), BOIS_, M.Wood, Cy, CFrame.Angles(0, 0, math.pi / 2) }, { V(0.08, 0.4, 0.4), V(0, 1.73, 0), BOIS_, M.Wood, Cy, CFrame.Angles(0, 0, math.pi / 2) }, { V(0.4, 0.41, 0.41), V(0, 0.32, 0), BOIS_, M.Wood, Cy, CFrame.Angles(0, 0, math.pi / 2) }, { V(0.4, 0.35, 0.35), V(0, -0.06, 0), BOIS_, M.Wood, Cy, CFrame.Angles(0, 0, math.pi / 2) }, { V(0.4, 0.29, 0.29), V(0, -0.44, 0), BOIS_, M.Wood, Cy, CFrame.Angles(0, 0, math.pi / 2) },
		{ V(1.0, 0.25, 0.25), V(0, -1.12, 0), C(58, 44, 38), M.Fabric, Cy, CFrame.Angles(0, 0, math.pi / 2) }, { V(0.12, 0.4, 0.4), V(0, -1.66, 0), BOIS_, M.Wood, Cy, CFrame.Angles(0, 0, math.pi / 2) },
	}
	PROJECTILES.Extincteur = {
		son = "metal", arme = true, touche = "BONG !",
		{ V(0.56, 1.6, 0.56), V(0, 0, 0), ROUGE_, M.Metal },
		{ V(1.7, 0.86, 0.86), V(0, 0, 0), ROUGE_, M.Metal, Cy, CFrame.Angles(0, 0, math.pi / 2) }, { V(0.8, 0.8, 0.8), V(0, 0.86, 0), ROUGE_, M.Metal, Bo }, { V(0.24, 0.34, 0.24), V(0, 1.3, 0), FONTE, M.Metal },
		{ V(0.9, 0.12, 0.2), V(0.2, 1.5, 0), FONTE, M.Metal }, { V(0.14, 1.3, 0.14), V(0.5, 0.7, 0), C(28, 28, 30), M.SmoothPlastic, nil, CFrame.Angles(0, 0, 0.12) }, { V(0.02, 0.7, 0.6), V(0, 0, -0.43), C(206, 200, 186), M.SmoothPlastic, nil, CFrame.Angles(0, math.pi / 2, 0) },
	}
end

---------------------------------------------------------------- Scènes de fin : la tanière des ratons et le salon du chasseur, loin sous la carte


---------------------------------------------------------------- Les voleurs : un seul corps pour tous, le survivant (outils/sculpture/survivant.py)

-- Des boîtes aux noms de Roblox (R15), tenues par des AnimationConstraint que le script client fait bouger ; la sculpture se pose dessus, une pièce par zone.
local survivants = {}
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local AGRANDI = 1.1 -- comme AG dans survivant.py : tout grandit depuis les pieds
local function placer(p, cote)
	return CFrame.new(p.X * AGRANDI * cote, (p.Y + 3) * AGRANDI - 3, p.Z * AGRANDI)
end
local SURVIVANT = { -- membre = { centre, taille, zone sans la sculpture } ; le côté droit
	LowerTorso = { Vector3.new(0, -0.74, 0), Vector3.new(0.86, 0.5, 0.58), "Pantalon" }, UpperTorso = { Vector3.new(0, 0.18, 0), Vector3.new(0.9, 1.46, 0.58), "Veste" }, Head = { Vector3.new(0, 1.5, 0), Vector3.new(0.62, 0.86, 0.66), "Peau" },
	UpperArm = { Vector3.new(0.575, 0.32, 0.03), Vector3.new(0.27, 0.86, 0.27), "Veste" }, LowerArm = { Vector3.new(0.635, -0.32, 0.01), Vector3.new(0.23, 0.66, 0.23), "Veste" }, Hand = { Vector3.new(0.66, -0.9, -0.04), Vector3.new(0.2, 0.6, 0.36), "Gant" },
	UpperLeg = { Vector3.new(0.24, -1.26, 0), Vector3.new(0.4, 0.98, 0.42), "Pantalon" }, LowerLeg = { Vector3.new(0.265, -2.16, 0.02), Vector3.new(0.32, 0.94, 0.34), "Pantalon" }, Foot = { Vector3.new(0.275, -2.84, -0.14), Vector3.new(0.28, 0.32, 0.6), "Botte" },
}
local LIENS = { -- { de, vers, nom, point } : les plis de la sculpture
	{ "HumanoidRootPart", "LowerTorso", "Root", Vector3.new(0, -0.74, 0) }, { "LowerTorso", "UpperTorso", "Waist", Vector3.new(0, -0.52, 0) }, { "UpperTorso", "Head", "Neck", Vector3.new(0, 1.04, 0) },
	{ "UpperTorso", "UpperArm", "Shoulder", Vector3.new(0.545, 0.66, 0.02) }, { "UpperArm", "LowerArm", "Elbow", Vector3.new(0.615, -0.02, 0.04) }, { "LowerArm", "Hand", "Wrist", Vector3.new(0.66, -0.62, -0.03) },
	{ "LowerTorso", "UpperLeg", "Hip", Vector3.new(0.22, -0.8, 0) }, { "UpperLeg", "LowerLeg", "Knee", Vector3.new(0.255, -1.72, -0.02) }, { "LowerLeg", "Foot", "Ankle", Vector3.new(0.275, -2.62, 0.05) },
}
-- Quatre corps : celui des joueurs (Brain), et trois teintes jamais vendues pour les copains de l'ordinateur et les habitants du hall.
function survivants.batir(modeles)
	for _, nom in { "Brain", "Carry", "Sneak", "Chaos" } do
		local m = Instance.new("Model")
		local function part(n, d, s)
			local p = Instance.new("Part")
			p.Name, p.Size, p.CFrame, p.Material, p.TopSurface, p.BottomSurface = n, d[2] * AGRANDI, placer(d[1], s), Enum.Material.Fabric, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			p.CanCollide, p.CanTouch, p.CanQuery, p.Massless, p.Transparency = false, false, false, true, d[3] and 0 or 1
			p:SetAttribute("Zone", d[3])
			p.Parent = m
		end
		part("HumanoidRootPart", { Vector3.new(0, -3 + 3 / AGRANDI, 0), Vector3.new(2, 2, 1) / AGRANDI }, 1)
		for n, d in SURVIVANT do
			if d[1].X == 0 then
				part(n, d, 1)
			else
				part("Left" .. n, d, -1)
				part("Right" .. n, d, 1)
			end
		end
		for _, l in LIENS do
			for cote, s in l[4].X == 0 and { [""] = 1 } or { Left = -1, Right = 1 } do
				local a, b, ici = m:FindFirstChild(cote .. l[1]) or m[l[1]], m[cote .. l[2]], placer(l[4], s)
				local p, q, c = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("AnimationConstraint")
				p.Name, p.CFrame, p.Parent = cote .. l[3] .. "A", a.CFrame:Inverse() * ici, a
				q.Name, q.CFrame, q.Parent = cote .. l[3] .. "B", b.CFrame:Inverse() * ici, b
				c.Name, c.IsKinematic, c.Attachment0, c.Attachment1, c.Parent = cote .. l[3], true, p, q, b
			end
		end
		local details, moteur, animateur = Instance.new("Folder"), Instance.new("AnimationController"), Instance.new("Animator")
		details.Name, details.Parent = "Details", m
		animateur.Parent, moteur.Parent = moteur, m
		m.Name, m.PrimaryPart = "Corps" .. nom, m.HumanoidRootPart
		m:SetAttribute("Bas", 3)
		m:SetAttribute("Avance", 0)
		local ancien = modeles:FindFirstChild(m.Name)
		if ancien then
			ancien:Destroy()
		end
		m.Parent = modeles
	end
end
-- Un modèle du compte, par son numéro : seulement ses pièces visibles. Jamais ses scripts, ni rien de ce qu'ils pourraient cacher.
local function apporter(numero)
	local ok, modele = pcall(function()
		return game:GetService("InsertService"):LoadAsset(numero)
	end)
	local l = {}
	for _, p in ok and modele:GetDescendants() or {} do
		if p:IsA("BasePart") and p.Transparency < 1 and p.Name:sub(1, 3) ~= "Rep" then
			table.insert(l, p)
		end
	end
	if #l == 0 then
		warn("Skins : le modèle " .. numero .. " ne se charge pas" .. (ok and " (aucune pièce visible)" or " : " .. tostring(modele)))
	end
	return l
end
local function preparer(p, os, repere, cf)
	for _, x in p:GetChildren() do
		if not x:IsA("SurfaceAppearance") then
			x:Destroy()
		end
	end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CFrame = false, false, false, false, true, cf
	p:SetAttribute("Os", os)
	p:SetAttribute("Tete", os == "Head" or nil)
	p:SetAttribute("Place", repere.CFrame:ToObjectSpace(cf))
end
-- Au démarrage, le serveur n'attend les modèles que douze secondes (Catalogue.charger). Celui qui arrive après est posé quand même, et ceux qui sont au hall se rhabillent :
-- sans ça, un skin lent restait introuvable toute la vie du serveur, et « Porter » ne changeait rien.
function survivants.attendre(Catalogue, noms, poser)
	local function la()
		for _, nom in noms do
			if nom and not Catalogue.Sculptures[nom] then
				return false
			end
		end
		return true
	end
	if la() then
		poser()
		return
	end
	task.spawn(function()
		for _ = 1, 180 do
			task.wait(1)
			if la() then
				poser()
				survivants.tard()
				return
			end
		end
		warn("Tenue jamais arrivée : " .. tostring(noms[2] or noms[1]))
	end)
end
function survivants.tard() end -- remplacée par Maison : rhabille ceux qui sont au hall
-- ReplicatedStorage.Skins : un dossier par skin (Catalogue.SKINS), avec Corps, Accessoires, Shirt et Pants. Catalogue.combiner y prend tout ce qu'il pose.
function survivants.ranger(repos, Catalogue, matieres)
	local skins, racine = Instance.new("Folder"), repos.HumanoidRootPart
	skins.Name = "Skins"
	for nom, s in Catalogue.SKINS do
		local dossier, corps, plus = Instance.new("Folder"), Instance.new("Folder"), Instance.new("Folder")
		dossier.Name, corps.Name, plus.Name = nom, "Corps", "Accessoires"
		corps.Parent, plus.Parent = dossier, dossier
		for classe, q in { Shirt = { "ShirtTemplate", s.chemise }, Pants = { "PantsTemplate", s.pantalon } } do
			local habit = Instance.new(classe)
			habit[q[1]] = (q[2] or 0) > 0 and "rbxassetid://" .. q[2] or ""
			habit.Parent = dossier
		end
		if type(s.corps) == "string" then
			survivants.attendre(Catalogue, { "survivant", s.corps, s.teinte and "pbr_" .. s.teinte }, function()
				for _, q in Catalogue.Sculptures[s.corps] do
					local os, piece = q[1]:match("^(%a+)_(%a+)$")
					local membre = os and repos:FindFirstChild(os)
					if membre then
						local p = q[2]:Clone()
						p.Name, p.Size = piece, Catalogue.reduire(p.Size)
						preparer(p, os, membre, racine.CFrame * Catalogue.reduire(q[3]))
						Catalogue.mater(p)
						p.Transparency = piece == "Visiere" and 0.68 or 0
						p.CastShadow = piece ~= "Visiere"
						if s.teinte then
							Catalogue.teindre(p, matieres:FindFirstChild(s.teinte))
						end
						p.Parent = corps
					end
				end
			end)
		end
		if type(s.corps) == "number" and s.corps > 0 then -- un corps entier du créateur : ramené à la taille du nôtre, les pieds au sol, chaque pièce sur le membre dont elle porte le nom
			local l, bas, haut = {}, Vector3.one * math.huge, Vector3.one * -math.huge
			for _, p in apporter(s.corps) do
				local os = p.Name:match("^(%a+)")
				if os and repos:FindFirstChild(os) then
					local c, t = p.CFrame, p.Size / 2
					local large = Vector3.new(math.abs(c.RightVector.X) * t.X + math.abs(c.UpVector.X) * t.Y + math.abs(c.LookVector.X) * t.Z, math.abs(c.RightVector.Y) * t.X + math.abs(c.UpVector.Y) * t.Y + math.abs(c.LookVector.Y) * t.Z, math.abs(c.RightVector.Z) * t.X + math.abs(c.UpVector.Z) * t.Y + math.abs(c.LookVector.Z) * t.Z)
					bas, haut = bas:Min(c.Position - large), haut:Max(c.Position + large)
					table.insert(l, { p, os })
				end
			end
			if #l > 0 then
				local k = survivants.HAUTEUR / (haut.Y - bas.Y)
				local sol = Vector3.new((bas.X + haut.X) / 2, bas.Y, (bas.Z + haut.Z) / 2)
				for _, q in l do
					local p, os = q[1], q[2]
					local cf = racine.CFrame * (CFrame.new((p.Position - sol) * k - Vector3.new(0, 3, 0)) * p.CFrame.Rotation)
					CONFIG.aplatir(p, nom .. "_")
					p.Size *= k
					preparer(p, os, repos[os], cf)
					p.Name = p.Name:match("_(%a+)$") or "Corps"
					Catalogue.mater(p, p:GetAttribute("Sorte"))
					p.Parent = corps
				end
			end
		end
		for n, a in s.accessoires or {} do
			local membre, l = repos:FindFirstChild(a.os or "Head"), (a.id or 0) > 0 and apporter(a.id) or {}
			local premier, tour, k = l[1], a.tour or Vector3.zero, a.taille or 1
			local origine = premier and premier.CFrame
			local place = membre and membre.CFrame * (a.place or CFrame.identity) * CFrame.Angles(math.rad(tour.X), math.rad(tour.Y), math.rad(tour.Z))
			for m, p in membre and l or {} do
				local ecart = origine:ToObjectSpace(p.CFrame)
				CONFIG.aplatir(p, nom .. n .. "_" .. m .. "_")
				p.Size *= k
				preparer(p, membre.Name, membre, place * (CFrame.new(ecart.Position * k) * ecart.Rotation))
				p.Name = "Accessoire" .. n
				Catalogue.mater(p, a.sorte)
				p.Parent = plus
			end
			for _, vieux in premier and a.remplace and string.split(a.remplace, " ") or {} do -- seulement si le nouveau est vraiment arrivé
				for _, p in corps:GetChildren() do
					if p.Name == vieux then
						p:Destroy()
					end
				end
			end
		end
		dossier.Parent = skins
	end
	skins.Parent = matieres.Parent
end
survivants.HAUTEUR = 5.3 -- du sol au sommet du crâne, en studs
-- Pose la sculpture quand elle est arrivée (Catalogue.charger), puis donne à chacun sa teinte. Sans elle, les boîtes restent.
function survivants.habiller(modeles, Catalogue)
	local matieres = Instance.new("Folder") -- partagées avec les joueurs : la boutique s'en sert aussi
	matieres.Name = "Matieres"
	for nom, numero in CONFIG.Modeles3D do
		local quoi = numero > 0 and nom:match("^pbr_(.+)$")
		if quoi then
			survivants.attendre(Catalogue, { nom }, function()
				local l = Catalogue.Sculptures[nom]
				if l[1] then
					local p = l[1][2]
					p.Name, p.Parent = quoi, matieres
					if not p:FindFirstChildOfClass("SurfaceAppearance") and p.TextureID == "" then
						warn("Combinaison sans matière : " .. quoi)
					end
				end
			end)
		end
	end
	matieres.Parent = game:GetService("ReplicatedStorage")
	survivants.ranger(modeles.CorpsBrain, Catalogue, matieres)
	survivants.attendre(Catalogue, { "survivant" }, function()
		for _, nom in { "Brain", "Carry", "Sneak", "Chaos" } do
			local m = modeles["Corps" .. nom]
			for _, q in Catalogue.Sculptures.survivant do
				local membre, quoi = q[1]:match("^(%a+)_(%a+)$")
				membre = membre and m:FindFirstChild(membre)
				if membre then
					local p, w, corps = q[2]:Clone(), Instance.new("WeldConstraint"), quoi == "Corps"
					p.Name, p.Size, p.CFrame = quoi, Catalogue.reduire(q[2].Size), m.HumanoidRootPart.CFrame * Catalogue.reduire(q[3])
					local visage = membre.Name == "Head" and not corps and not Catalogue.coupe(quoi)
					p.CastShadow, p.Transparency = not visage, visage and quoi ~= "Calme" and 1 or 0
					p:SetAttribute("Tete", membre.Name == "Head" or nil)
					p:SetAttribute("Zone", corps and (membre:GetAttribute("Zone") or "Veste") or visage and "Visage" or quoi)
					if membre.Name:find("Hand") or membre.Name:find("LowerArm") then -- gant, manche et poignets : la vue à la première personne les reprend
						p:SetAttribute("Patte", membre.Name)
						p:SetAttribute("Tour", q[3].Rotation)
					end
					w.Part0, w.Part1, w.Parent = membre, p, p
					p.Parent = m.Details
					membre.Transparency = 1
				end
			end
			Catalogue.combiner(m, Catalogue.COMBINAISONS[nom])
		end
	end)
end

-- La tête de chacun : celle de son avatar Roblox, avec ses cheveux et ce qu'il porte sur la tête, posée sur la combinaison. Les copains de l'ordinateur gardent la tête sculptée, comme un joueur dont l'avatar n'arrive pas.
local HAUT_TETE, MENTON = 0.9, 1.57 -- toutes ramenées à la même hauteur ; le bas de la tête, au-dessus de la racine
local TEINT = Color3.fromRGB(186, 180, 176) -- ce que la pénombre laisse d'une peau
function survivants.demander(joueur) -- rend vrai si la tête est prête
	if not CONFIG.TeteAvatar then
		return false -- capuche et masque pour tous : on ne voit que les yeux (demande du créateur)
	end
	local Players = game:GetService("Players")
	for essai = 1, 3 do
		local ok, m = pcall(function()
			local d = Players:GetHumanoidDescriptionFromUserIdAsync(joueur.UserId)
			d.HeadScale = 1
			local a, m = Players:CreateHumanoidModelFromDescriptionAsync(d, Enum.HumanoidRigType.R15), Instance.new("Model")
			local tete, garde = a.Head, {}
			garde[tete] = CFrame.identity
			for _, l in a:GetDescendants() do -- { objet, tête, décalage } : un accessoire est soudé dans un sens ou dans l'autre
				if l:IsA("Weld") and l.Part0 and l.Part1 and (l.Part0 == tete or l.Part1 == tete) and l.Parent:FindFirstAncestorOfClass("Accessory") then
					local sens = l.Part1 == tete
					garde[sens and l.Part0 or l.Part1] = sens and l.C1 * l.C0:Inverse() or l.C0 * l.C1:Inverse()
				end
			end
			for p, c in garde do
				for _, x in p:GetDescendants() do -- ni articulation, ni script : seulement ce qui se voit, et FaceControls
					if x:IsA("JointInstance") or x:IsA("Constraint") or x:IsA("WeldConstraint") or x:IsA("Attachment") or x:IsA("LuaSourceContainer") or x:IsA("Light") or x:IsA("Highlight") or x:IsA("ParticleEmitter") or x:IsA("Sparkles") or x:IsA("Fire") then
						x:Destroy()
					elseif x:IsA("SurfaceAppearance") then -- un visage n'éclaire pas : ni lueur, ni blanc pur sous les lustres
						x.EmissiveStrength, x.Color = 0, TEINT
					elseif x:IsA("Decal") then
						x.Color3 = TEINT
					end
				end
				p.Reflectance = 0
				if p.Material == Enum.Material.Neon then
					p.Material = Enum.Material.SmoothPlastic
				end
				p.Color = Color3.new(p.Color.R * TEINT.R, p.Color.G * TEINT.G, p.Color.B * TEINT.B)
				p.Name = p == tete and "TeteAvatar" or "PorteTete"
				p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
				p.CFrame, p.Parent = c, m
			end
			tete.Color = Color3.new(d.HeadColor.R * TEINT.R, d.HeadColor.G * TEINT.G, d.HeadColor.B * TEINT.B)
			m.PrimaryPart = tete
			m:ScaleTo(math.clamp(HAUT_TETE / tete.Size.Y, 0.4, 1.6))
			a:Destroy()
			return m
		end)
		if not joueur.Parent then
			return false -- déjà reparti
		elseif ok then
			survivants.tetes[joueur] = m
			return true
		end
		if not ok and essai == 3 then
			warn("Tête de " .. joueur.Name .. " : " .. tostring(m))
		end
		task.wait(2 * essai)
	end
	return false
end
survivants.tetes = {} -- [joueur] = sa tête, prête à être copiée
function survivants.oublier(joueur)
	if survivants.tetes[joueur] then
		survivants.tetes[joueur]:Destroy()
		survivants.tetes[joueur] = nil
	end
end
function survivants.coiffer(corps, joueur)
	local source, details = survivants.tetes[joueur], corps:FindFirstChild("Details")
	if not (source and details) then
		return
	end
	for _, p in details:GetChildren() do
		if p:GetAttribute("Tete") then
			p:Destroy()
		end
	end
	corps.Head.Transparency = 1
	local m = source:Clone()
	local tete = m.TeteAvatar
	local vers = corps.HumanoidRootPart.CFrame * CFrame.new(0, MENTON + tete.Size.Y / 2, 0) * tete.CFrame:Inverse()
	for _, p in m:GetChildren() do
		local w = Instance.new("WeldConstraint")
		p.CFrame = vers * p.CFrame
		w.Part0, w.Part1, w.Parent, p.Parent = corps.Head, p, p, details
	end
	m:Destroy()
end

---------------------------------------------------------------- Passages bas, donjon et armes sculptés (modeles/donjon)

local donjon = {}
-- Trois allures, un seul vide : 3 studs sur 2,9 (Gabarit). { lot, nom, charnière depuis le pied, angle ouvert }
donjon.GABARIT = Vector3.new(3, 2.9, 1.6)
local PASSAGES = {
	grille = { "passage_grille", "Grille d'aération", CFrame.new(0, 2.98, 0.33), CFrame.Angles(math.rad(-68), 0, 0) },
	trappe = { "passage_trappe", "Trappe de service", CFrame.new(-1.46, 1.6, 0.4), CFrame.Angles(0, math.rad(-74), 0) },
	breche = { "passage_breche", "Brèche", CFrame.new(-1.5, 0, 0.2), CFrame.Angles(0, math.rad(-46), 0) },
}
local volets = setmetatable({}, { __mode = "k" }) -- [trou] = { volet, fermé, ouvert }
function donjon.passages(maison, o, poser)
	local d = maison.dossier
	for k = #maison.tiroirs, 1, -1 do -- un meuble retiré d'un sous-sol laissait sa boîte : un tiroir s'ouvrait dans le vide
		local b, reste = maison.tiroirs[k].boite, false
		for _, x in b.Transparency > 0.5 and workspace:GetPartBoundsInBox(b.CFrame, b.Size) or {} do
			reste = reste or x.Transparency < 0.5 and x.Size.Magnitude > b.Size.Magnitude * 0.3 and (x.Position - b.Position).Magnitude < b.Size.Magnitude * 0.6 and x.Name ~= "Mur" and x.Name ~= "SolCave" and x.Name ~= "Butin"
		end
		if b.Transparency > 0.5 and not reste then
			b:Destroy()
			table.remove(maison.tiroirs, k)
		end
	end
	for k, t in maison.trous do
		local trou = t[1]
		if not trou:IsDescendantOf(d) then
			continue
		end
		local p = PASSAGES[maison.lieu == "chateau" and "breche" or maison.lieu == "backrooms" and "grille" or trou.Position.Y < -1 and "grille" or k % 2 == 1 and "trappe" or "grille"]
		local mur = trou.CFrame * CFrame.new(0, -0.85, 0.24) -- au ras du mur
		local pied = mur * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, maison.lieu == "chateau" and 0.3 or 0) -- l'avant des meubles est vers +Z ; au château, par-dessus le soubassement
		if poser(p[1], pied, nil, d) then
			for _, x in d:GetChildren() do
				if x.Name == "Trou" and (x.Position - trou.Position).Magnitude < 3 then
					x:Destroy()
				end
			end
			trou.Transparency = 1
			local v = poser(p[1] .. "_volet", pied, nil, d)
			volets[trou] = { v, v.CFrame, pied * p[3] * p[4] * p[3]:Inverse() * pied:Inverse() * v.CFrame }
		end
		local g = Instance.new("Part") -- le gabarit : ce vide-là, partout le même. Invisible, il ne sert qu'à vérifier (scenario.luau)
		g.Name, g.Size, g.CFrame, g.Transparency = "Gabarit", donjon.GABARIT, mur * CFrame.new(0, 1.6, -0.8), 1
		g.Anchored, g.CanCollide, g.CanQuery, g.CanTouch, g.CastShadow, g.Parent = true, false, false, false, false, trou
		trou:FindFirstChildOfClass("ProximityPrompt").ObjectText = p[2]
	end
end
function donjon.battre(trou) -- le volet s'ouvre au passage, puis retombe
	local v = volets[trou]
	if not v then
		return
	end
	local T = game:GetService("TweenService")
	T:Create(v[1], TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = v[3] }):Play()
	task.delay(0.8, function()
		if v[1].Parent then
			T:Create(v[1], TweenInfo.new(0.5, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), { CFrame = v[2] }):Play()
		end
	end)
end
-- Les armes en blocs laissent la place aux sculptées, dans chaque réserve où l'on vient les copier.
function donjon.armer(sculpte, reserves)
	for nom, cle in { Pistolet = "pistolet", Taser = "taser", Batte = "batte", Extincteur = "extincteur" } do
		local q = sculpte(cle)
		for _, r in q and reserves or {} do
			local ancien = r:FindFirstChild(nom)
			if ancien then
				local m, base, p = Instance.new("Model"), ancien.PrimaryPart:Clone(), q[1]:Clone()
				base:ClearAllChildren()
				base.Transparency, base.CastShadow, base.Parent = 1, false, m
				p.Name, p.CFrame, p.Anchored, p.Parent = nom, q[2], base.Anchored, m
				m.Name, m.PrimaryPart = nom, base
				ancien:Destroy()
				m.Parent = r
			end
		end
	end
end
-- Le sous-sol du château : des cellules, des voûtes, des torches rares. Tout est dans un dossier « Donjon », pour régler l'ambiance d'un coup.
function donjon.batir(maison, S, o)
	local V, C, M, large, sol = Vector3.new, Color3.fromRGB, Enum.Material, CONFIG.large, -11
	local dossier = Instance.new("Folder")
	dossier.Name, dossier.Parent = "Donjon", maison.dossier
	local PIERRE, NOIRE = C(58, 58, 63), C(40, 40, 45)
	for _, x in maison.dossier:GetChildren() do -- ni suspension électrique, ni paravent dans un cachot
		if (x.Name == "Fil" or x.Name == "Lampe" or x.Name == "Douille" or x.Name == "Paravent" or x.Name == "Panneau") and x:IsA("BasePart") and x.Position.Y < -1 then
			x:Destroy()
		end
	end
	for k = #maison.lampes, 1, -1 do
		if not maison.lampes[k].part:IsDescendantOf(maison.dossier) then
			table.remove(maison.lampes, k)
		end
	end
	local function poser(nom, x, z, angle, y, echelle)
		local ou = CFrame.new(x, sol + (y or 0), z) * CFrame.Angles(0, math.rad(angle or 0), 0)
		local p = S.poser(nom, ou, echelle)
		if p then
			p.Parent = dossier
		end
		return ou, p
	end
	local function bloc(taille, ou, couleur, matiere, solide)
		local p = S.bloc(taille, ou, couleur, matiere, solide, "Donjon")
		p.Parent = dossier
		return p
	end
	local function torche(x, z, angle)
		local ou = poser("torche", x, z, angle, 5.6)
		local feu = S.lumiere(ou * CFrame.new(0, 0.62, 0.7), 19, 1.7, C(255, 156, 84), V(0.3, 0.55, 0.3))
		feu.Name = "Applique"
	end
	local function boite(x, z, l, p, h) -- solide et invisible : ni bot, ni butin, ni voleur derrière des barreaux
		bloc(V(l, h, p), CFrame.new(x, sol + h / 2, z), PIERRE, M.Slate, true).Transparency = 1
	end
	local ouest, milieu, est, sud, nord = large(V(-23.4, 0, 0)).X, large(V(3.6, 0, 0)).X, large(V(31.4, 0, 0)).X, large(V(0, 0, 21.5)).Z, large(V(0, 0, -5.4)).Z
	-- Trois cellules au fond, leurs grilles entrouvertes sur du noir.
	local n = math.max(math.floor((milieu - ouest) / 9.5), 2)
	local l = (milieu - ouest) / n
	for k = 1, n do
		local x = ouest + (k - 0.5) * l
		poser("grille_cellule", x, sud - 5.6, 180, 0, V((l - 0.9) / 8, 1.14, 1))
		poser("chaines", x + (k % 2 - 0.5) * 2, sud - 0.25, 180)
		boite(x, sud - 2.7, l, 5.4, 10)
		if k < n then
			bloc(V(0.9, 10.4, 5.6), CFrame.new(ouest + k * l, sol + 5.2, sud - 2.8), PIERRE, M.Cobblestone, true)
		end
		bloc(V(l - 0.9, 0.06, 5.2), CFrame.new(x, sol + 0.04, sud - 2.6), C(36, 33, 30), M.Ground)
	end
	-- Le couloir : une voûte tous les quinze studs, une torche sur deux.
	for k, z in { -16, -29, -42, -55 } do
		local q = large(V(0, 0, z))
		poser("voute", q.X, q.Z, 0, 0, V(0.93, 1, 1))
		if k % 2 == 1 then
			torche(q.X + 3.6, q.Z - 4, -90)
		end
	end
	for _, q in { { ouest, 0.3 }, { est, 0.62 } } do -- des arcs contre les murs, pour la profondeur
		local x = q[1] < 0 and ouest + 0.35 or est - 0.35
		poser("voute", x, nord + (sud - nord) * q[2], 90, 0, V(1.1, 1, 0.8))
	end
	-- L'autre salle : ce qu'on y garde encore.
	local cx = (milieu + est) / 2
	poser("coffre_fer", est - 2.2, sud - 6, -90)
	boite(est - 2.2, sud - 6, 2.4, 3.8, 3)
	poser("chaines", cx + 5, sud - 0.25, 180)
	poser("chaines", ouest + 5, nord + 0.25, 0)
	torche(cx - 4, sud - 0.3, 180)
	torche(cx + 4, nord + 0.3, 0)
	torche((ouest + milieu) / 2 + 5, nord + 0.3, 0)
	for x = math.ceil(ouest / 6) * 6, est, 6 do -- de grandes dalles, leurs joints
		bloc(V(0.09, 0.05, sud - nord), CFrame.new(x, sol + 0.03, (sud + nord) / 2), C(24, 24, 27), M.Slate)
	end
	for z = math.ceil(nord / 6) * 6, sud, 6 do
		bloc(V(est - ouest, 0.05, 0.09), CFrame.new((ouest + est) / 2, sol + 0.028, z), C(24, 24, 27), M.Slate)
	end
	torche(milieu - 0.9, (sud + nord) / 2 - 7, -90)
	-- Deux soupiraux : un peu de lune, très haut. Le reste est noir, mais on y distingue une silhouette.
	for _, q in { { ouest + 0.45, (sud + nord) / 2 - 2, 90 }, { est - 0.45, (sud + nord) / 2 - 3, -90 } } do
		local ou = poser("soupirail", q[1], q[2], q[3], 7.2)
		bloc(V(2.1, 1.7, 0.08), ou * CFrame.new(0, 1.35, 0.12), C(74, 88, 112), M.Neon)
		S.projeter(ou * CFrame.new(0, 1.4, 0.8) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(-38), 0, 0), 34, 2.2, C(150, 172, 210), 62).Parent = dossier
	end
	for _, q in { { ouest + 9, nord + 6, 3.2 }, { cx + 2, nord + 8, 2.4 }, { milieu - 6, nord + 11, 2 } } do -- l'eau qui suinte
		local f = bloc(V(0.05, q[3] * 2, q[3] * 1.5), CFrame.new(q[1], sol + 0.05, q[2]) * CFrame.Angles(0, 0, math.pi / 2), C(22, 24, 28), M.SmoothPlastic)
		f.Shape, f.Reflectance, f.Transparency = Enum.PartType.Cylinder, 0.06, 0.3
	end
	bloc(V(milieu - ouest + est - milieu, 0.12, sud - nord), CFrame.new((ouest + est) / 2, -0.66, (sud + nord) / 2), NOIRE, M.Cobblestone)
	S.brume((ouest + milieu) / 2, (sud + nord) / 2, milieu - ouest - 4, 14, C(120, 124, 134), sol - 0.5)
	S.brume(cx, (sud + nord) / 2, est - milieu - 4, 14, C(120, 124, 134), sol - 0.5)
end

---------------------------------------------------------------- Les grandes salles : une fonction, une lumière et un parcours par architecture

-- Appelée une fois la maison montée et agrandie, en vraies mesures (Partie.luau, P.decorer). X : poser, placer (avec sa collision), degage.
local SIGNATURES = {}
local function signature(maison, o, X)
	local V, C, M, d, Y = Vector3.new, Color3.fromRGB, Enum.Material, maison.dossier, 1
	local S = { d = d, V = V, C = C, M = M }
	local function cf(x, z, angle, y)
		return CFrame.new(x, Y + (y or 0), z) * CFrame.Angles(0, math.rad(angle or 0), 0)
	end
	S.cf = cf
	function S.mettre(nom, x, z, angle, y, force) -- rien ne s'empile : la place doit être libre (`force` : on sait qu'elle l'est)
		local ou = cf(x, z, angle, y)
		if force or X.degage(ou, X.TAILLES[nom], 0.7) then
			return X.placer(nom, ou)
		end
	end
	function S.poser(nom, ou, echelle)
		return X.poser(nom, ou, echelle, d)
	end
	function S.bloc(taille, ou, couleur, matiere, solide, nom)
		local p = o.bloc(d, taille, Vector3.zero, couleur, matiere, nom or "Agencement")
		p.CFrame, p.CanCollide, p.CastShadow = ou, solide == true, taille.Magnitude > 6
		return p
	end
	-- Une vraie source : petite, chaude, posée quelque part. `fixe` : le tri des lampes du lieu ne l'éteint pas.
	function S.lumiere(ou, portee, force, teinte, taille)
		local p = S.bloc(taille or V(0.3, 0.36, 0.3), ou, teinte, M.Neon, false, "Neon")
		p.CastShadow = false
		table.insert(maison.lampes, { part = p, lumiere = o.lumiere(p, portee, force, teinte), teinte = teinte, fixe = true })
		return p
	end
	function S.projeter(ou, portee, force, teinte, angle) -- un faisceau, dans la direction de `ou`
		local p = S.bloc(V(0.2, 0.2, 0.2), ou, teinte, M.SmoothPlastic, false, "Projecteur")
		p.Transparency, p.CastShadow = 1, false
		local l = Instance.new("SpotLight")
		l.Range, l.Brightness, l.Color, l.Angle, l.Shadows, l.Face, l.Parent = math.min(portee, 60), force, teinte, angle, false, Enum.NormalId.Front, p
		return p
	end
	local CHAUD = C(255, 170, 94)
	S.CHAUD = CHAUD
	function S.libre(x, z, l, p, h)
		return X.degage(cf(x, z), V(l, h, p), 0.9)
	end
	-- Un contre-jour : une petite source chaude derrière un meuble ou une cachette, qu'on ne voit pas ; la silhouette se découpe devant.
	function S.contrejour(x, z, y, teinte, force)
		local p = S.bloc(V(0.2, 0.2, 0.2), cf(x, z, 0, y or 2.6), teinte or C(255, 158, 86), M.SmoothPlastic, false, "ContreJour")
		p.Transparency, p.CastShadow = 1, false
		o.lumiere(p, 12, force or 0.9, p.Color)
	end
	function S.lampadaire(x, z)
		if S.mettre("lampe", x, z) then
			S.lumiere(cf(x, z, 0, 5.5), 26, 2.3, CHAUD, V(0.5, 0.7, 0.5))
		end
	end
	function S.banquier(x, y, z, angle) -- posée sur une table
		local ou = cf(x, z, angle, y)
		S.poser("lampe_banquier", ou)
		S.lumiere(ou * CFrame.new(0, 1.12, 0.1), 13, 1.3, C(255, 214, 140), V(1, 0.08, 0.16))
	end
	function S.brasero(x, z)
		if S.mettre("brasero", x, z) then
			local p = S.lumiere(cf(x, z, 0, 5), 25, 1.8, C(255, 148, 80), V(1.1, 0.3, 1.1))
			local feu = Instance.new("Fire")
			feu.Size, feu.Heat, feu.Parent = 2.4, 5, p
		end
	end
	function S.tapis(x, z, l, p, bord, fond)
		for k, q in { { 0, bord }, { 0.7, fond } } do
			S.bloc(V(l - q[1] * 2, 0.05 + k * 0.02, p - q[1] * 2), cf(x, z, 0, 0.05), q[2], M.Carpet, false, "TapisDeSalle").CastShadow = false
		end
	end
	function S.retirer(x1, x2, z1, z2, noms) -- les meubles d'une autre pièce, avec leur boîte, leur lampe, et la cachette qui était dessous
		local otes = {}
		for _, m in d:GetChildren() do
			if m:IsA("Model") and noms[m.Name:gsub("_%l+$", "")] then
				local p = (m:GetAttribute("Repere") or m:GetPivot()).Position
				if p.Y < 13 and p.Y > -1 and p.X > x1 and p.X < x2 and p.Z > z1 and p.Z < z2 then
					table.insert(otes, p)
					m:Destroy()
				end
			end
		end
		local function pres(q, r)
			for _, p in otes do
				if ((q - p) * V(1, 0, 1)).Magnitude < r and math.abs(q.Y - p.Y) < 6 then
					return true
				end
			end
			return false
		end
		for _, b in d:GetChildren() do
			if b.Name == "Boite" and b:IsA("BasePart") and pres(b.Position, 0.7) then
				b:Destroy()
			end
		end
		for k = #maison.armoires, 1, -1 do
			local a = maison.armoires[k]
			if a:GetAttribute("Dedans") and a:IsDescendantOf(d) and pres(a.Position, 7) then
				table.remove(maison.armoires, k)
				a:Destroy()
			end
		end
		for k = #maison.lampes, 1, -1 do
			if not maison.lampes[k].part:IsDescendantOf(d) then
				table.remove(maison.lampes, k)
			end
		end
		for k = #maison.tiroirs, 1, -1 do
			if not maison.tiroirs[k].boite:IsDescendantOf(d) then
				table.remove(maison.tiroirs, k)
			end
		end
	end
	function S.vider(x1, x2, z1, z2) -- ce qui reste d'une ancienne scène au milieu de la salle
		for _, p in d:GetChildren() do
			local q = p:IsA("BasePart") and p.Position
			if q and q.X > x1 and q.X < x2 and q.Z > z1 and q.Z < z2 and q.Y > 1.05 and q.Y < 9 and p.Size.X < 12 and p.Size.Z < 12 and not p:FindFirstChildWhichIsA("ProximityPrompt") and not p:FindFirstChildWhichIsA("Light") then
				p:Destroy()
			end
		end
	end
	function S.couper(places) -- la dalle la plus proche de chaque point, au bout d'un couloir : elle bourdonne, puis se coupe net (UI.faiblir). Toujours les mêmes, chasseur ou pas
		for _, q in places do
			local mieux, loin = nil, 22
			for _, l in maison.lampes do
				local e = l.part.Name == "Neon" and l.lumiere.Parent == l.part and l.part.Position.Y > 9 and ((l.part.Position - V(q[1], 0, q[2])) * V(1, 0, 1)).Magnitude or 99
				if e < loin then
					mieux, loin = l, e
				end
			end
			if mieux then
				mieux.fixe = true
				mieux.part:SetAttribute("Coupure", true)
				mieux.part:AddTag("NeonFatigue")
				local s = Instance.new("Sound")
				s.Name, s.SoundId, s.Volume, s.RollOffMinDistance, s.RollOffMaxDistance, s.Looped, s.Playing, s.Parent = "Bourdon", "rbxassetid://9112823813", 0.4, 6, 46, true, true, mieux.part
			end
		end
	end
	for _, p in d:GetChildren() do -- des cartons de déménagement, d'un autre jeu
		if p.Name == "Meuble" and p:IsA("BasePart") and math.abs(p.Size.X - 2.42) < 0.03 and p.Position.Y > 0 then
			p:Destroy()
		end
	end
	-- La brume au ras du sol : de grandes volutes lentes, froides. Le client les coupe avec « Détails d'ambiance » (étiquette Volute). Elle ne dit rien du chasseur.
	function S.brume(x, z, l, p, teinte, y)
		local sol = S.bloc(V(l, 0.2, p), cf(x, z, 0, y or 0.6), teinte, M.SmoothPlastic, false, "Volute")
		sol.Transparency, sol.CastShadow, sol.CanQuery, sol.CanTouch = 1, false, false, false
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Color, e.LightInfluence = "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(teinte), 0.7
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.9), NumberSequenceKeypoint.new(0.7, 0.9), NumberSequenceKeypoint.new(1, 1) })
		e.Size, e.Lifetime, e.Rate = NumberSequence.new(9, 14), NumberRange.new(10, 15), math.clamp(l * p / 700, 0.4, 1.4)
		e.Speed, e.SpreadAngle, e.Rotation, e.RotSpeed = NumberRange.new(0.2, 0.5), Vector2.new(80, 80), NumberRange.new(0, 360), NumberRange.new(-4, 4)
		e.Parent = sol
		sol:AddTag("Volute")
	end
	-- Une cachette de plus là où il n'y en avait aucune à moins de 30 studs : une armoire (un casier aux Backrooms) contre le mur le plus proche.
	local function combler(combien, cibles) -- `cibles` : là où la voie lente manquait d'abri (outils/exposition.py)
		local nom, D = maison.lieu == "backrooms" and "casier" or "armoire", 30 -- la place est mesurée sur le plus grand ; l'allure vient ensuite
		local f, filtre, prises, places = X.TAILLES[nom], X.rayon(), {}, {}
		filtre.RespectCanCollide = true
		local function seule(q) -- la distance de l'abri le plus proche, au même niveau
			local pres = 999
			for _, l in { maison.armoires, prises } do
				for _, a in l do
					if a.Position.Y > 0 and a.Position.Y < 12 then
						pres = math.min(pres, ((a.Position - q) * V(1, 0, 1)).Magnitude)
					end
				end
			end
			return pres
		end
		for x = -57, 57, 3 do
			for z = -105, 51, 3 do
				local q = V(x, 6, z)
				local loin = seule(q)
				for n, c in cibles do
					local e = ((c - q) * V(1, 0, 1)).Magnitude
					if e < 13 and loin > 11 then
						table.insert(places, { q, 1000 - n * 50 - e, n })
					end
				end
				if loin > D then
					table.insert(places, { q, loin })
				end
			end
		end
		table.sort(places, function(a, b)
			return a[2] == b[2] and (a[1].X * 200 + a[1].Z < b[1].X * 200 + b[1].Z) or a[2] > b[2]
		end)
		local servies = {}
		for _, e in places do
			if #prises >= combien + #cibles then
				break
			elseif e[3] and not servies[e[3]] and seule(e[1]) > 11 or not e[3] and seule(e[1]) > D then
				for k = 0, 3 do
					local tour = CFrame.new(e[1]) * CFrame.Angles(0, k * math.pi / 2, 0)
					local r = workspace:Raycast(e[1], tour.LookVector * 9, filtre)
					local pied = r and math.abs(r.Normal:Dot(tour.LookVector)) > 0.95 and CFrame.new(r.Position + r.Normal * (f.Z / 2 + 0.5) - V(0, 5, 0)) * tour.Rotation
					local bas = pied and workspace:Raycast((pied * CFrame.new(0, 5, 0)).Position, V(0, -8, 0), filtre)
					if bas and math.abs(bas.Position.Y - Y) < 0.4 and math.abs(pied.X) < 61 and X.degage(pied, f, 1.4) and X.degage(pied * CFrame.new(0, 0, f.Z / 2 + 2.6), V(5, 5, 4.6), 0.8) and S.poser(X.cachette and maison.lieu == "backrooms" and X.cachette(maison.plan, pied.Position) or nom, pied) then
						local corps = S.bloc(V(3, 8.6, 4.5), pied * CFrame.new(0, 4.7, 0) * CFrame.Angles(0, math.pi / 2, 0), C(72, 50, 36), M.Wood, false, "Armoire")
						corps.Transparency, corps.CastShadow = 1, false
						corps:SetAttribute("Sortie", -pied.LookVector)
						local invite = Instance.new("ProximityPrompt")
						invite.ObjectText, invite.ActionText, invite.HoldDuration, invite.MaxActivationDistance, invite.RequiresLineOfSight, invite.Parent = "Armoire", "Ouvrir", 0.4, 7, false, corps
						o.brancher(invite, function(joueur)
							o.surArmoire(joueur, corps)
						end)
						table.insert(maison.armoires, corps)
						table.insert(prises, corps)
						servies[e[3] or 0] = true
						break
					end
				end
			end
		end
	end
	donjon.passages(maison, o, X.poser)
	if maison.lieu == "chateau" and X.sculpte("voute") then
		donjon.batir(maison, S, o)
	end
	local f = SIGNATURES[maison.plan or ""]
	if f then
		f(S, maison, o, Random.new())
	end
	combler(maison.lieu == "backrooms" and 4 or 3, ({
		bibliotheque = { V(36, 6, -24), V(52, 6, -40) }, bassins = { V(33, 6, -108), V(36, 6, 14) }, hotel = { V(0, 6, -53), V(-42, 6, -15), V(42, 6, -91) },
	})[maison.plan or ""] or {})
	if maison.lieu == "chateau" then
		SIGNATURES.empierrer(maison, o)
		SIGNATURES.lanternes(S, maison)
		SIGNATURES.demeler(S)
	end
	if maison.lieu == "manoir" and SIGNATURES.BOISERIES[maison.plan or ""] then
		SIGNATURES.boiser(maison, o)
	end
	-- Un sol ciré accroche les lampes, juste assez pour qu'on voie où elles sont.
	local cire = maison.lieu == "chateau" and 0.025 or maison.lieu ~= "backrooms" and 0.03 or 0
	for _, p in cire > 0 and d:GetChildren() or {} do
		if p:IsA("BasePart") and (p.Name == "Sol" or p.Name == "Sculpte" and p.Size.X > 15 and p.Size.Z > 15 and p.Size.Y < 0.4) and p.Position.Y > 0 and p.Position.Y < 2 then
			p.Reflectance = cire
		end
	end
end
-- Le grand séjour : une cheminée ouverte des deux côtés, deux salons qui la regardent, rien entre eux. On voit loin, on est vu de loin. Un repère à chaque coin.
function SIGNATURES.sejour(S)
	local V, CHAUD = S.V, S.CHAUD
	S.retirer(20, 63, -70, 14, { Lit = true, Chevet = true, Malle = true, Bureau = true, ChaiseBascule = true, Fauteuil = true, PosteOrdi = true, CoffreFort = true, LampePied = true })
	S.vider(35, 50, -16, 2)
	S.vider(35, 50, -56, -36)
	for _, s in { -1, 1 } do
		local z = -28 + s * 16.5
		S.poser("tapis", S.cf(42, z, 0, 0.07), V(2, 0.6, 1.9))
		S.mettre("canape", 42, z + s * 6.4, s > 0 and 180 or 0)
		S.mettre("fauteuil", 33, z - s * 1, 90)
		S.mettre("fauteuil", 51, z - s * 1, -90)
		S.mettre("table_basse", 42, z)
		S.lampadaire(50.4, z + s * 6.8)
		S.projeter(CFrame.lookAt(V(42, 2.4, -28 + s * 2), V(42, 1, -28 + s * 20)), 36, 4.6, S.C(255, 136, 66), 110) -- la lueur du foyer, de chaque côté
	end
	for _, q in { { 42, -55 }, { 42, -1.4 }, { 24, -66 }, { 60, -40 }, { 60, -16 }, { 24, 10 } } do
		S.contrejour(q[1], q[2])
	end
	S.lumiere(S.cf(42, -28, 0, 1.6), 28, 2.6, S.C(255, 134, 62), V(3, 0.4, 1))
	for _, q in { { "hub_telescope", 33, -64, 200 }, { "hub_horloge", 58, -66, 0 }, { "hub_globe", 58, 8, 200 }, { "hub_gramophone", 27, 8, 140 } } do
		S.mettre(q[1], q[2], q[3], q[4])
		S.lampadaire(q[2] + (q[2] > 42 and -4.4 or 4.4), q[3])
	end
	S.banquier(42, 2.9, 0, 0) -- laissée allumée, au bout du salon
end
-- La bibliothèque : des allées étroites, des rayons bas qu'on surveille, et deux coins où quelqu'un lisait encore tout à l'heure.
function SIGNATURES.bibliotheque(S)
	S.retirer(20, 63, -70, 14, { ChaiseBascule = true, Fauteuil = true, PosteOrdi = true, LampePied = true })
	S.poser("tapis", S.cf(33, -62, 0, 0.07), S.V(1.5, 0.6, 1.3))
	if S.mettre("table", 33, -62) then
		S.mettre("chaise_bois", 31, -65.4, 0)
		S.mettre("chaise_bois", 35, -58.6, 180)
		S.banquier(31, 4 - 1, -62, 0)
		S.banquier(35, 4 - 1, -62, 180)
	end
	S.mettre("fauteuil", 56, -64, -60)
	S.mettre("gueridon", 53, -66)
	S.lampadaire(59.6, -66.4)
	S.mettre("fauteuil", 58, 10, 200)
	S.lampadaire(54, 11.6)
	for _, q in { { 27, -57, 10 }, { 60.6, -18, 30 } } do
		S.mettre("livres_pile", q[1], q[2], q[3])
	end
	S.lampadaire(-2.6, 10)
	for _, q in { { 33, -48 }, { 57, -48 }, { 33, -20 }, { 57, -20 }, { 33, 6 }, { 24, -34 } } do -- derrière les rayons : leurs bords se détachent
		S.contrejour(q[1], q[2], 3.4)
	end
	for _, q in { { 21, -20 }, { 45, -34 }, { 45, -6 } } do -- au bout des allées : un îlot de lumière, le reste au noir
		S.lampadaire(q[1], q[2])
	end
end
-- La réception : une allée d'honneur d'un bout à l'autre, l'accueil au fond, une table de chaque côté. Au milieu on va vite et on est vu ; le long des murs, on contourne les chaises.
function SIGNATURES.reception(S)
	local V, C = S.V, S.C
	S.retirer(20, 63, -70, 14, { ChaiseBascule = true, Fauteuil = true, PosteOrdi = true, Bureau = true, Chevet = true, CoffreFort = true })
	S.tapis(37, -24.5, 33, 7, C(92, 74, 44), C(48, 16, 20))
	if S.mettre("comptoir", 57, -24.5, -90) then
		S.banquier(57, 4.2, -28.6, -90)
		S.banquier(57, 4.2, -20.4, -90)
	end
	S.mettre("plante", 60.6, -34)
	S.mettre("plante", 60.6, -15)
	for _, x in { 26, 38, 50 } do
		for _, s in { -1, 1 } do
			if S.mettre("candelabre", x, -24.5 + s * 5.2, s > 0 and 180 or 0) then
				S.lumiere(S.cf(x, -24.5 + s * 5.2, 0, 6.75), 13, 0.95, S.CHAUD, V(0.16, 0.34, 0.16))
			end
		end
	end
	for _, x in { 34, 50 } do
		S.poser("hub_lustre", S.cf(x, -24.5, 0, 8.4), V(0.64, 0.5, 0.64))
		S.lumiere(S.cf(x, -24.5, 0, 10), 24, 1.15, S.CHAUD, V(0.8, 0.5, 0.8))
	end
	for _, z in { -42, -7 } do -- la lumière tombe sur les nappes, pas sur les murs
		S.projeter(CFrame.lookAt(V(42, 12, z), V(42, 0, z + 0.1)), 18, 2, C(255, 190, 120), 95)
	end
	S.mettre("hub_gramophone", 27, 9, 140)
	for _, x in { 30, 54 } do -- des dessertes entre les tables et l'allée : le long des murs, on n'est plus vu du milieu
		S.mettre("buffet", x, -50.6, 180)
		S.mettre("buffet", x, 1.6, 0)
	end
end
-- La nef : tout mène à l'autel. L'allée est éclairée et nue ; les bancs ne cachent qu'à moitié.
function SIGNATURES.nef(S)
	local V, C, LUNE = S.V, S.C, S.C(150, 178, 240)
	S.poser("autel", S.cf(0, -105.6))
	for k = 0, 2 do -- les marches : la même pente que la pierre
		S.bloc(V(15 - k * 2, 0.55, 8 - k * 1.4), S.cf(0, -105.6 - k * 0.4, 0, 0.275 + k * 0.55), C(90, 90, 98), S.M.Slate, true, "Marche").Transparency = 1
	end
	S.bloc(V(7.8, 3.2, 3.2), S.cf(0, -106.8, 0, 3.2), C(90, 90, 98), S.M.Slate, true, "Boite").Transparency = 1
	for _, s in { -1, 1 } do
		for k = 0, 2 do
			S.lumiere(S.cf(s * (2.2 + k * 0.5), -106.6 - k * 0.2, 0, 5.5 + k * 0.28), k == 1 and 20 or 8, k == 1 and 1.6 or 0.6, S.CHAUD, V(0.14, 0.3, 0.14))
		end
		S.brasero(s * 10.4, -101)
		S.brasero(s * 8, 9)
		for k = 0, 4 do
			S.mettre("banc_eglise", s * 8.4, -90 + k * 8, 180)
		end
	end
	for k, z in { -86, -52, -18 } do -- la lune, par les fenêtres hautes : trois lames froides en travers de l'allée
		local s = k % 2 == 0 and 1 or -1
		local haut, bas = V(s * 17, 23, z - 6), V(-s * 1.5, 1, z + 3)
		S.projeter(CFrame.lookAt(haut, bas), 52, 2, LUNE, 78) -- large et faible : pas de rond tranché au sol
		local lame = S.bloc(V(2.6, 0.3, (haut - bas).Magnitude), CFrame.lookAt((haut + bas) / 2, bas), LUNE, S.M.Neon, false, "Rayon")
		lame.Transparency, lame.CastShadow = 0.91, false
	end
	for _, z in { -94, -68, -42, -16, 8 } do
		S.brume(0, z, 34, 24, C(150, 168, 198))
	end
end
-- Le cloître : le jardin est bleu, la galerie est chaude et noire. On tourne autour, on ne traverse qu'à découvert.
function SIGNATURES.cloitre(S)
	local V, LUNE = S.V, S.C(140, 172, 245)
	for _, z in { -46, -21, 4 } do
		S.projeter(CFrame.lookAt(V(6, 44, z - 8), V(0, 1, z)), 60, 3.6, LUNE, 58)
	end
	for _, q in { { -17, -66 }, { 17, -66 }, { 17, 10 }, { -17, 10 } } do
		S.brasero(q[1], q[2])
	end
	for _, z in { -58, -28, -20 } do
		S.mettre("banc_eglise", 19.2, z, -90)
	end
	S.mettre("banc_eglise", -19.2, -78, 90)
	for _, z in { -58, -34, -10, 10 } do
		S.brume(0, z, 40, 24, S.C(140, 164, 204))
	end
end
-- Deux meubles l'un dans l'autre : le plus petit s'en va, avec sa boîte.
function SIGNATURES.demeler(S)
	local L = {}
	for _, p in S.d:GetDescendants() do
		if p:IsA("MeshPart") and p.Name == "Sculpte" and (p.Parent:IsA("Model") or p:GetAttribute("Piece") == "armure" or p:GetAttribute("Piece") == "armoire") and p.Position.Y > 0 and p.Transparency < 1 then
			local a, s = p.CFrame, p.Size * 0.43
			local e = S.V(math.abs(a.RightVector.X) * s.X + math.abs(a.UpVector.X) * s.Y + math.abs(a.LookVector.X) * s.Z, 0, math.abs(a.RightVector.Z) * s.X + math.abs(a.UpVector.Z) * s.Y + math.abs(a.LookVector.Z) * s.Z)
			table.insert(L, { p, p.Position - e, p.Position + e, p.Size.X * p.Size.Y * p.Size.Z })
		end
	end
	table.sort(L, function(a, b)
		return a[4] > b[4]
	end)
	for i, a in L do
		for j = 1, i - 1 do
			local b = L[j]
			local m = a[1].Parent
			if m and b[1].Parent and (m ~= b[1].Parent or m == S.d) and math.abs(a[1].Position.Y - b[1].Position.Y) < 5 and a[2].X < b[3].X and a[3].X > b[2].X and a[2].Z < b[3].Z and a[3].Z > b[2].Z and not m:FindFirstChildWhichIsA("ProximityPrompt", true) then
				if m == S.d then -- une statue seule, sans meuble autour
					if a[1]:GetAttribute("Piece") == "armure" then
						a[1]:Destroy()
					end
					break
				end
				local q = (m:GetAttribute("Repere") or m:GetPivot()).Position
				S.retirer(q.X - 0.1, q.X + 0.1, q.Z - 0.1, q.Z + 0.1, { [m.Name:gsub("_%l+$", "")] = true })
				break
			end
		end
	end
end
-- Une lanterne de fer par travée, bien alignées : une flaque chaude au sol, une ombre sous chaque meuble. Les mêmes pour tout le monde.
function SIGNATURES.lanternes(S, maison)
	local V, C, M = S.V, S.C, S.M
	local FER, FEU = C(34, 34, 38), C(246, 190, 112)
	for i, x in maison.plan == "colonnes" and { -52, -31, 0, 31, 52 } or { -52, -32, 32, 52 } do
		for k = 0, 5 do
			local z, bon = -98 + k * 28 + i % 2 * 14, nil
			for _, e in { 0, 4, -4, 7, -7 } do -- sous un vrai plafond, et rien dessous
				local haut = not bon and z + e < 52 and S.libre(x, z + e, 2.4, 2.4, 10) and workspace:Raycast(V(x, 6, z + e), V(0, 9, 0))
				if haut and haut.Position.Y > 11 then
					bon = CFrame.new(x, 9.6, z + e)
				end
			end
			if bon then
				S.bloc(V(0.12, 3, 0.12), bon * CFrame.new(0, 2.2, 0), FER, M.Metal, false, "Lanterne")
				S.bloc(V(1.5, 0.22, 1.5), bon * CFrame.new(0, 0.85, 0), FER, M.Metal, false, "Lanterne")
				for _, q in { { -1, -1 }, { -1, 1 }, { 1, -1 }, { 1, 1 } } do
					S.bloc(V(0.12, 1.6, 0.12), bon * CFrame.new(q[1] * 0.52, 0, q[2] * 0.52), FER, M.Metal, false, "Lanterne")
				end
				local p = S.bloc(V(0.6, 0.9, 0.6), bon, FEU, M.Neon, false, "Lampe") -- rien dessous : le fond de la cage ferait de l'ombre partout
				p.CastShadow = false
				local l = Instance.new("SpotLight")
				l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows = Enum.NormalId.Bottom, 132, 32, 2.8, FEU, false
				l:AddTag("Ombre")
				l.Parent = p
				table.insert(maison.lampes, { part = p, lumiere = l, teinte = FEU, fixe = true })
			end
		end
	end
end
-- Le château, comme les bureaux : des matières de Roblox, aucune image, un seul module répété. Par version : l'appareil des murs, la pierre de taille, le soubassement, le sol, le tapis.
SIGNATURES.PIERRES = {
	nef = { mur = { 98, 100, 108 }, taille = { 82, 83, 88 }, bas = { 38, 41, 49 }, sol = { 54, 56, 63 }, tapis = { 68, 32, 34 } },
	cloitre = { mur = { 111, 107, 101 }, taille = { 128, 123, 114 }, bas = { 52, 51, 52 }, sol = { 78, 77, 76 }, tapis = { 30, 36, 66 } },
	colonnes = { mur = { 84, 82, 88 }, taille = { 104, 104, 109 }, bas = { 32, 34, 40 }, sol = { 42, 44, 51 }, tapis = { 68, 32, 34 } },
}
function SIGNATURES.empierrer(maison, o)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local d, T = maison.dossier, {}
	for nom, c in SIGNATURES.PIERRES[maison.plan] or SIGNATURES.PIERRES.nef do
		T[nom] = C(c[1], c[2], c[3])
	end
	local BOIS, FER, evite, NUES = C(48, 32, 26), C(44, 44, 49), {}, { chateau_colonne = true, arc = true, balustrade = true }
	local function b(taille, cf, couleur, matiere)
		local p = o.bloc(d, taille, Vector3.zero, couleur, matiere, "Appareil")
		p.CFrame, p.CanCollide, p.CastShadow = cf, false, taille.Magnitude > 12
		return p
	end
	for _, p in d:GetDescendants() do -- ni montant devant une fenêtre, ni devant un tableau
		if p:IsA("BasePart") and (p.Name == "Vitre" or p.Name == "Toile") then
			table.insert(evite, p.Position)
		elseif p:IsA("BasePart") and p.Material == M.CorrodedMetal and p.Name == "Relief" then -- les pentures des portes : du fer, pas de la rouille
			p.Color, p.Material = FER, M.Metal
		end
	end
	for n, p in d:GetChildren() do
		if n % 300 == 0 then
			task.wait()
		end
		if p:IsA("MeshPart") and NUES[p:GetAttribute("Piece") or ""] then -- colonnes, arcs, balustrades : leur forme, dans la même pierre que le reste
			p.TextureID, p.Color, p.Material = "", p:GetAttribute("Piece") == "balustrade" and T.bas:Lerp(T.taille, 0.4) or T.taille, M.Concrete
			p:RemoveTag("Relief")
			p:SetAttribute("Nu", true)
		end
		if not p:IsA("BasePart") or p.Name == "Sculpte" or p.Name == "Rempart" then
			continue
		end
		local q, s, nom = p.Position, p.Size, p.Name
		if math.abs(q.X) > 64 or q.Z < -113.5 or q.Z > 57.5 or q.Y < -0.5 or q.Y > 27 then
			continue
		end
		if nom == "PapierPeint" then
			p:Destroy()
		elseif nom == "Mur" and p.Transparency < 1 and q.Y > 1 and math.min(s.X, s.Z) < 1.3 and math.max(s.X, s.Z) > 1.5 and s.Y > 2 then
			p.Color, p.Material = T.mur, M.Brick
			for _, x in p:GetChildren() do
				if x:IsA("Texture") then
					x:Destroy()
				end
			end
			for _, sens in { -1, 1 } do
				local v = s.X > s.Z and V(0, 0, sens) or V(sens, 0, 0)
				local loin = q + v * 3
				if math.abs(loin.X) < 63.5 and loin.Z > -112.5 and loin.Z < 57 then -- pas le côté du jardin
					local long = math.max(s.X, s.Z)
					local pied = CFrame.lookAlong(q + v * math.min(s.X, s.Z) / 2 - V(0, s.Y / 2, 0), v)
					if s.Y > 6 then
						if q.Y < 13 then -- soubassement, plinthe, cordon
							b(V(long, 3.4, 0.3), pied * CFrame.new(0, 1.7, -0.15), T.bas, M.Slate)
							b(V(long, 0.7, 0.6), pied * CFrame.new(0, 0.35, -0.3), T.taille, M.Limestone)
							b(V(long, 0.34, 0.56), pied * CFrame.new(0, 3.5, -0.28), T.taille, M.Limestone)
						end
						b(V(long, 0.8, 0.7), pied * CFrame.new(0, s.Y - 0.5, -0.35), T.taille, M.Limestone)
						local nb = math.max(1, math.round(long / 10))
						for k = 0, nb do -- un pilastre à chaque bout, et tous les huit studs
							local ou = pied * CFrame.new((k / nb - 0.5) * (long - 0.9), s.Y / 2, -0.24)
							local bon = true
							for _, e in evite do
								local l = ou:PointToObjectSpace(e)
								bon = bon and not (math.abs(l.X) < 3.9 and math.abs(l.Z) < 2 and math.abs(l.Y) < s.Y / 2)
							end
							if bon then
								b(V(0.9, s.Y - 0.2, 0.48), ou, T.taille, M.Limestone)
							end
						end
					else -- au-dessus d'une porte
						b(V(long, 0.8, 0.7), pied * CFrame.new(0, s.Y - 0.5, -0.35), T.taille, M.Limestone)
					end
				end
			end
		elseif nom == "Lambris" or nom == "Plinthe" or nom == "Moulure" then
			if s.Y < 2.6 and q.Y < 6 then
				p:Destroy() -- l'ancien soubassement, dessous
			else
				p.Color, p.Material = T.taille, M.Limestone
			end
		elseif nom == "Cadre" then
			p.Color, p.Material = T.taille, M.Limestone
		elseif nom == "Sol" and q.Y < 2 then
			p.Color, p.Material, p.Reflectance = T.sol, M.Marble, 0.025
			if s.X * s.Z > 200 then -- de grandes dalles : un joint sombre tous les sept studs
				for axe, l in { s.X, s.Z } do
					local autre, nb = axe == 1 and s.Z or s.X, math.max(1, math.round(l / 7))
					for k = 1, nb do
						local e = (k / nb - 0.5) * l
						b(axe == 1 and V(0.09, 0.04, autre) or V(autre, 0.04, 0.09), CFrame.new(q + V(axe == 1 and e or 0, s.Y / 2, axe == 1 and 0 or e)), T.sol:Lerp(Color3.new(), 0.55), M.Slate).CastShadow = false
					end
				end
			end
		elseif (nom == "Plafond" or nom == "PlafondEtage") and s.X * s.Z > 60 then
			for _, t in p:GetChildren() do
				if t:IsA("Texture") then
					t:Destroy()
				end
			end
			p.Color, p.Material = T.bas, M.Slate
			if nom == "Plafond" and q.Y > 11 and q.Y < 15 then -- les nervures, en pierre de taille, d'un appui à l'autre
				for axe, l in { s.X, s.Z } do
					local autre, nb = axe == 1 and s.Z or s.X, math.max(1, math.round(l / 14))
					for k = 0, nb do
						local e = (k / nb - 0.5) * (l - 1)
						b(axe == 1 and V(1, 0.7, autre) or V(autre, 0.62, 1), CFrame.new(q + V(axe == 1 and e or 0, -s.Y / 2 - 0.3, axe == 1 and 0 or e)), T.taille, M.Limestone)
					end
				end
			end
		elseif nom == "Poutre" and not p.CanCollide and q.Y < 14 then
			p:Destroy()
		elseif (p.Material == M.Carpet or p.Material == M.Fabric) and s.Y < 0.2 and q.Y < 1.6 and s.Z > 20 and s.X > 5 and s.X < 6.3 then -- le chemin d'un bout à l'autre : uni, deux filets d'or éteint
			if p.Material == M.Carpet then
				b(V(7, 0.08, s.Z), CFrame.new(q + V(0, 0.03, 0)), T.tapis, M.Carpet)
				for _, e in { -2.9, 2.9 } do
					b(V(0.24, 0.09, s.Z), CFrame.new(q + V(e, 0.035, 0)), C(120, 94, 48), M.Carpet)
				end
			end
			p:Destroy()
		elseif nom == "Marche" then
			p.Color, p.Material = T.taille:Lerp(T.bas, 0.35), M.Limestone
		elseif p.Material == M.Slate and (nom == "Agencement" or nom == "Salon" or nom == "Colonne") and p.Transparency < 1 then
			p.Color, p.Material = p.Color.R > 0.33 and T.taille or T.bas, p.Color.R > 0.33 and M.Limestone or M.Slate
		elseif (p.Material == M.Wood or p.Material == M.WoodPlanks) and p.Color.R > 0.24 and nom ~= "Porte" then
			local solive = nom == "Salon" and q.Y > 10.5 and q.Y < 13 -- les solives de la galerie
			p.Color, p.Material = solive and T.taille or BOIS, solive and M.Limestone or p.Material
		end
	end
	for _, l in maison.lampes do -- la flamme éclaire sans tout repeindre en orange
		if not l.fixe then
			l.teinte = C(255, 196, 136)
			l.lumiere.Color = l.teinte
		end
	end
end
-- Le manoir, même principe : les matières de Roblox, plus aucune image collée sur les murs, les sols ni les tapis. Un module répété : lambris, cimaise, panneaux en relief ton sur ton, corniche.
SIGNATURES.BOISERIES = { -- mur : l'enduit ; bois : lambris et moulures ; sol : le parquet ; haut : le plafond ; tapis et son filet
	sejour = { mur = { 78, 61, 48 }, bois = { 66, 45, 34 }, sol = { 80, 60, 46 }, haut = { 47, 39, 34 }, poutre = { 88, 62, 45 }, brique = { 74, 48, 38 }, tapis = { 66, 31, 34 }, filet = { 88, 68, 42 } },
	bibliotheque = { mur = { 62, 68, 79 }, bois = { 64, 44, 35 }, sol = { 86, 66, 53 }, haut = { 44, 37, 33 }, tapis = { 52, 60, 82 }, filet = { 86, 74, 52 } },
	reception = { mur = { 96, 88, 76 }, bois = { 64, 48, 41 }, sol = { 76, 62, 53 }, haut = { 66, 61, 55 }, tapis = { 58, 28, 36 }, filet = { 92, 74, 46 } },
}
function SIGNATURES.boiser(maison, o)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local d, T, evite = maison.dossier, {}, {}
	for nom, c in SIGNATURES.BOISERIES[maison.plan] do
		T[nom] = type(c) == "table" and C(c[1], c[2], c[3]) or c
	end
	local MURS = { papier_bleu = true, papier_bleu_linteau = true, enduit_creme = true, enduit_creme_linteau = true, enduit = true, linteau = true }
	local BOIS = { lambris = true, lambris_sombre = true, lambris_creme = true, poteau = true, poutre = true, balustrade_bois = true }
	local function b(taille, cf, couleur, matiere)
		local p = o.bloc(d, taille, Vector3.zero, couleur, matiere, "Boiserie")
		p.CFrame, p.CanCollide, p.CastShadow = cf, false, taille.Magnitude > 12
		return p
	end
	local function nu(p, couleur, matiere) -- la forme sculptée reste, son image s'en va
		p.TextureID, p.Color, p.Material = "", couleur, matiere
		p:RemoveTag("Relief")
		p:SetAttribute("Nu", true)
	end
	for _, p in d:GetDescendants() do -- ni montant devant une fenêtre, ni devant un tableau
		if p:IsA("BasePart") and (p.Name == "Vitre" or p.Name == "Toile" or p.Name == "Porte") then
			table.insert(evite, p.Position)
		end
	end
	for n, p in d:GetChildren() do
		if n % 900 == 0 then
			task.wait()
		end
		local piece = p:IsA("MeshPart") and p:GetAttribute("Piece")
		if MURS[piece or ""] then
			nu(p, T.mur, M.Plaster)
		elseif BOIS[piece or ""] then
			nu(p, piece == "poutre" and T.poutre or T.bois, M.Wood) -- au séjour, des poutres plus claires que les planches : le plafond se lit
		elseif piece == "foyer" and T.brique then
			nu(p, T.brique, M.Brick) -- la cheminée : de la brique brune, plus de pierre grise au milieu du bois
		elseif piece == "sol" then
			p:Destroy() -- le vrai plancher est juste dessous
		elseif piece == "tapis" or piece == "tapis_rosace" then -- uni, bordé d'un filet
			local r, l = p.CFrame:VectorToWorldSpace(V(p.Size.X, 0, 0)), p.CFrame:VectorToWorldSpace(V(0, 0, p.Size.Z))
			local h = p.CFrame:VectorToWorldSpace(V(0, p.Size.Y, 0))
			local x, z = math.abs(r.X) + math.abs(l.X) + math.abs(h.X), math.abs(r.Z) + math.abs(l.Z) + math.abs(h.Z)
			local ou = CFrame.new(p.Position + V(0, n % 7 * 0.012, 0)) -- deux tapis qui se croisent ne scintillent pas
			b(V(x, 0.08, z), ou, T.tapis:Lerp(Color3.new(), 0.28), M.Carpet)
			b(V(x - 1.8, 0.1, z - 1.8), ou, T.filet, M.Carpet)
			b(V(x - 2.05, 0.12, z - 2.05), ou, T.tapis, M.Carpet)
			p:Destroy()
		end
		if piece or not p:IsA("BasePart") or p.Name == "Rempart" then
			continue
		end
		local q, s, nom = p.Position, p.Size, p.Name
		if math.abs(q.X) > 64 or q.Z < -113.5 or q.Z > 57.5 or q.Y < -0.5 or q.Y > 27 then
			continue
		end
		if nom == "Mur" and p.Transparency < 1 and q.Y > 1 and math.min(s.X, s.Z) < 1.3 and math.max(s.X, s.Z) > 1.5 and s.Y > 2 then
			for _, sens in { -1, 1 } do
				local v = s.X > s.Z and V(0, 0, sens) or V(sens, 0, 0)
				local loin = q + v * 3
				if math.abs(loin.X) < 63.5 and loin.Z > -112.5 and loin.Z < 57 then -- pas le côté du jardin
					p.Color, p.Material = T.mur, M.Plaster
					local long = math.max(s.X, s.Z)
					local pied = CFrame.lookAlong(q + v * math.min(s.X, s.Z) / 2 - V(0, s.Y / 2, 0), v)
					b(V(long, 0.7, 0.55), pied * CFrame.new(0, s.Y - 0.45, -0.27), T.bois, M.Wood) -- la corniche
					if s.Y > 6 then
						local base = q.Y < 13 and 3.9 or 0
						if base > 0 then
							b(V(long, 0.26, 0.62), pied * CFrame.new(0, base, -0.31), T.bois, M.Wood)
						end
						local nb = math.max(1, math.round(long / 9))
						local large, haut = long / nb - 1.1, s.Y - base - 2.6
						for k = 1, nb do -- une plaque en saillie par travée : c'est son ombre qui dessine le mur
							local ou = pied * CFrame.new(((k - 0.5) / nb - 0.5) * long, base + haut / 2 + 0.75, -0.13)
							local bon = large > 1.4
							for _, e in evite do
								local l = ou:PointToObjectSpace(e)
								bon = bon and not (math.abs(l.X) < large / 2 + 2 and math.abs(l.Z) < 2 and math.abs(l.Y) < s.Y / 2)
							end
							if bon then
								b(V(large + 0.36, haut + 0.36, 0.2), ou, T.mur:Lerp(T.bois, 0.6), M.Wood)
								b(V(large, haut, 0.3), ou, T.mur:Lerp(Color3.new(1, 1, 1), 0.05), M.Plaster)
							end
						end
					end
				end
			end
		elseif nom == "Sol" and q.Y < 2 then
			p.Color, p.Material = T.sol, M.WoodPlanks
		elseif nom == "Plafond" and s.X * s.Z > 60 then
			p.Color = T.haut
		elseif nom == "Caisson" or nom == "Lambris" or nom == "Plinthe" or nom == "Moulure" or nom == "Corniche" then
			p.Color, p.Material = T.bois, M.Wood
		end
	end
end
-- La salle aux colonnes : la lumière part du pied des colonnes, une sur deux. Elles servent de repères, puis d'abri.
function SIGNATURES.colonnes(S, maison)
	local V, C = S.V, S.C
	S.retirer(-63, 63, -112, 14, { PosteOrdi = true, Lavabo = true, MachineLaver = true, PlanTravail = true, Etagere = true })
	local fais = 0
	for _, p in S.d:GetChildren() do
		if p.Name == "Sculpte" and p:IsA("BasePart") and p.Size.Y > 11 and p.Size.Y < 13 and math.max(p.Size.X, p.Size.Z) < 4 and p.Position.Y > 5 and p.Position.Y < 9 then
			local q = p.Position
			if (math.round(q.X / 21) + math.round(q.Z / 21)) % 2 == 0 and fais < 16 and q.Z < 16 then
				fais += 1
				local vers = V(q.X > 0 and -1 or 1, 0, 0)
				local pied = V(q.X, 1.15, q.Z) + vers * 2.4
				S.projeter(CFrame.lookAt(pied, V(q.X, 13, q.Z) + vers * 0.6), 24, 6.5, C(255, 158, 92), 62)
				local coupe = S.bloc(V(0.34, 0.1, 0.5), CFrame.new(pied - V(0, 0.08, 0)), C(226, 116, 44), S.M.Neon, false, "Neon")
				coupe.CastShadow = false
			end
		end
	end
	for _, q in { { -42, -14 }, { 0, -88 }, { 0, -8 }, { 42, 4 } } do -- la moitié ouest n'était que des colonnes : des gisants, et la même brume
		S.brume(q[1], q[2], 36, 26, C(128, 132, 146))
	end
	local tombes = 0
	for _, q in { { -42, -46 }, { -42, -16 }, { -12, -88 }, { 10.5, -73 }, { -42, 4 }, { -42, -80 }, { 42, -14 }, { -16, -20 } } do -- la première place libre l'emporte, quatre en tout
		if tombes < 4 and (S.mettre("sarcophage", q[1], q[2], 0) or S.mettre("sarcophage", q[1], q[2], 90)) then
			tombes += 1
		end
	end
	S.mettre("pleureuse", -31.5, -60, 0)
	-- Dans la plus grande trouée, un trône entre quatre feux : on le voit de partout, on n'est caché de nulle part.
	S.tapis(42, -65, 16, 16, C(84, 68, 42), C(44, 15, 19))
	S.mettre("siege", 42, -69, 0)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			S.brasero(42 + x * 6.4, -65 + z * 6.4)
		end
	end
end
-- Les bureaux : quelques postes dos à dos, bien alignés, et une lettre pendue à chaque carrefour.
function SIGNATURES.dedale(S, maison, o, rng)
	local V, C, M = S.V, S.C, S.M
	local cases = {}
	for i = 0, 5 do
		for j = 0, 7 do
			if i ~= 2 and i ~= 3 then -- l'allée du milieu reste libre
				table.insert(cases, { -52.5 + i * 21, -101.5 + j * 21 })
			end
		end
	end
	rng:Shuffle(cases)
	local n = 0
	for _, q in cases do
		local x, z = q[1], q[2]
		if n < 7 and S.mettre("poste_bureau", x, z + 2.1, 0) then
			n += 1
			local deux = n % 3 ~= 0 and S.mettre("poste_bureau", x, z - 2.1, 180)
			for _, s in deux and { 1, -1 } or { 1 } do
				local boite = S.bloc(V(5.2, 3, 2.8), S.cf(x, z + s * 2.1, s > 0 and 0 or 180, 1.5), C(60, 60, 62), M.Metal, false, "Boite") -- son tiroir s'ouvre du côté de la chaise
				boite.Transparency = 1
				table.insert(maison.tiroirs, { boite = boite, nom = "Bureau" })
				if rng:NextNumber() < 0.8 then
					S.mettre("chaise_bureau", x + rng:NextNumber(-1, 1), z + s * 5.8, (s > 0 and 180 or 0) + rng:NextNumber(-25, 25))
				end
			end
			if n % 2 == 0 then -- un écran resté allumé
				local ou = S.cf(x, z + 2.1)
				local ecran = S.bloc(V(1.5, 1.15, 0.04), ou * CFrame.new(-0.95, 4.12, 0.31) * CFrame.Angles(0, math.rad(4), 0), C(120, 140, 170), M.Neon, false, "Ecran")
				ecran.CastShadow = false
				o.lumiere(ecran, 9, 0.9, ecran.Color)
			end
		end
	end
	for _, p in S.d:GetChildren() do -- les lattes qui grincent disparaissent sous la moquette ; l'escalier de la cave est en tôle
		if (p.Name == "Latte" or p.Name == "Marche") and p:IsA("BasePart") and p.Position.Y > -14 and p.Position.Y < 3 then
			p.Color, p.Material = p.Name == "Latte" and C(88, 76, 52) or C(62, 62, 66), p.Name == "Latte" and M.Carpet or M.DiamondPlate
			p:SetAttribute("Franc", true)
		end
	end
	S.couper({ { 0, -105 }, { -56, 14 }, { 56, -63 } })
	for k, q in { { -21, -70 }, { 21, -70 }, { -21, -28 }, { 21, -28 }, { -21, 14 }, { 21, 14 } } do
		for _, s in { 0, 1 } do
			local p = o.panneau(S.d, V(2.6, 1.7, 0.12), Vector3.zero, C(74, 58, 28), string.char(64 + k), 80).Parent.Parent
			p.CFrame, p.CanCollide, p.CastShadow = CFrame.new(q[1], 11.4, q[2]) * CFrame.Angles(0, s * math.pi, 0) * CFrame.new(0, 0, 0.07), false, false
		end
	end
end
-- Les piscines : le bord se lit d'un coup d'œil. Une ligne sombre sur la margelle, la profondeur écrite, des échelles, et l'eau qui éclaire d'en bas.
function SIGNATURES.bassins(S, maison, o)
	local V, C, M = S.V, S.C, S.M
	SIGNATURES.vestiaires(S)
	for n, q in maison.bassins or {} do
		local x, z, l, p = (q[1] + q[2]) / 2, (q[3] + q[4]) / 2, q[2] - q[1], q[4] - q[3]
		for _, s in { -1, 1 } do
			S.bloc(V(l + 0.8, 0.06, 0.4), CFrame.new(x, 2.43, z + s * (p / 2 + 0.2)), C(28, 37, 50), M.CeramicTiles)
			S.bloc(V(0.4, 0.06, p), CFrame.new(x + s * (l / 2 + 0.2), 2.43, z), C(28, 37, 50), M.CeramicTiles)
		end
		if n == 1 then -- le grand bassin s'enfonce vers le fond de la salle
			S.bloc(V(l, 0.05, p * 0.45), CFrame.new(x, 1.12, z - p * 0.275), C(24, 34, 48), M.CeramicTiles)
			for _, e in { { -40, 1 }, { -20, 1 }, { 4, 1 }, { 30, 1 } } do
				S.brume(x, z + e[1], l * 0.9, 22, C(126, 142, 164), 1.5)
			end
			S.bloc(V(l, 0.05, p * 0.12), CFrame.new(x, 1.11, z + p * 0.01), C(32, 45, 62), M.CeramicTiles)
		end
		for k = 0, n == 1 and 3 or 1 do -- les projecteurs sous l'eau
			local s = S.bloc(V(0.14, 0.5, 2.2), CFrame.new(q[1] + 1.38, 1.4, q[3] + p * (k + 0.5) / (n == 1 and 4 or 2)), C(122, 152, 188), M.Neon, false, "Neon")
			s.CastShadow = false
			table.insert(maison.lampes, { part = s, lumiere = o.lumiere(s, 34, 3.2, C(114, 144, 182)), teinte = C(122, 152, 188), fixe = true })
		end
		for k, e in n == 1 and { { q[1], z - 24, 90, "1,20 M" }, { q[1], z + 30, 90, "1,20 M" }, { q[2], z - 6, -90, "1,20 M" } } or { { q[2], z, -90, "1,20 M" } } do
			S.poser("echelle_piscine", CFrame.new(e[1], 2.35, e[2]) * CFrame.Angles(0, math.rad(e[3]), 0))
			local plaque = o.panneau(S.d, V(3, 1, 0.06), Vector3.zero, C(28, 37, 50), e[4], 60).Parent
			plaque.Parent.CFrame = CFrame.new(e[1] + (e[3] > 0 and -1.5 or 1.5), 2.45, e[2] + 4) * CFrame.Angles(0, math.rad(e[3] > 0 and -90 or 90), 0) * CFrame.Angles(math.rad(-90), 0, 0)
			plaque.Parent.CanCollide, plaque.Parent.CastShadow = false, false
		end
	end
end
-- Les douches et les vestiaires, dans la salle sèche, au nord-ouest : deux rangs de casiers dos à dos, des bancs entre eux.
function SIGNATURES.vestiaires(S)
	local V, C, M = S.V, S.C, S.M
	for _, z in { -98, -90, -82, -64, -56, -48 } do -- des cabines de douche ouvertes le long du mur : on s'y glisse, on n'y est pas à l'abri
		if S.libre(-59, z, 5.4, 0.8, 6) then
			S.bloc(V(5.4, 6.2, 0.5), S.cf(-59.6, z, 0, 3.1), C(112, 122, 118), M.CeramicTiles, true, "Cabine")
			S.bloc(V(0.2, 0.2, 1.6), S.cf(-61.6, z + 4, 0, 7.4), C(70, 74, 74), M.Metal)
			S.bloc(V(0.9, 0.14, 0.9), S.cf(-61, z + 4, 0, 7.2), C(70, 74, 74), M.Metal)
		end
	end
	for _, z in { -95, -78, -55 } do
		S.bloc(V(9, 0.3, 1.5), S.cf(-40, z, 0, 1.75), C(66, 48, 34), M.WoodPlanks, true, "Banc")
		for _, s in { -1, 1 } do
			S.bloc(V(0.3, 1.6, 1.2), S.cf(-40 + s * 3.8, z, 0, 0.8), C(44, 48, 48), M.Metal)
		end
	end
end
-- L'hôtel : une applique entre les portes numérotées, un hall d'accueil, et dans chaque chambre ce qu'un client a laissé.
function SIGNATURES.hotel(S, maison, o, rng)
	local V, C, Y0 = S.V, S.C, 1.06
	for k, q in maison.portes or {} do
		local le = q[3] and V(1, 0, 0) or V(0, 0, 1)
		if k % 2 == 0 then
			local ou = CFrame.lookAlong(q[1] + le * 4 + V(0, 6.6, 0), -q[2])
			S.poser("applique_bois", ou)
			local p = S.lumiere(ou * CFrame.new(0, 0, 0.9), 20, 2.6, C(255, 168, 88), V(0.34, 0.5, 0.34))
			p.Name = "Applique"
		end
	end
	S.couper({ { -21, -107 }, { 21, -107 }, { 52, -34 } })
	for k, q in maison.portes or {} do -- sous une porte sur quatre, quelqu'un a laissé la lumière. Elle ne s'ouvrira pas.
		if k % 4 == 1 then
			local rai = S.bloc(V(0.12, 0.07, 3.3), CFrame.lookAlong(q[1] * V(1, 0, 1) + V(0, Y0, 0) + q[2] * 0.12, q[2]) * CFrame.Angles(0, math.pi / 2, 0), C(255, 206, 140), S.M.Neon, false, "Rai")
			rai.CastShadow = false
			o.lumiere(rai, 7, 0.7, C(255, 190, 116))
		end
	end
	S.mettre("comptoir", -14, 47, 90)
	S.banquier(-14, 4.2, 43.4, 90)
	S.mettre("plante", -14, 53.4)
	S.mettre("canape", 0, 37.6, 0)
	local n = 0
	for _, x in { -42, 0, 42 } do
		for _, z in { -91, -53, -15, 22 } do
			if not (x == 0 and z == 22) then
				n += 1
				local genre = n % 4
				S.contrejour(x - 7, z + 5, 5, C(255, 180, 110), 0.7) -- le coin le plus noir de la chambre
				local ex, ez = x + rng:NextNumber(-2, 2), z + rng:NextNumber(-2, 2)
				if genre == 0 or genre == 2 then -- le lit défait, et la lampe restée allumée
					local cote = rng:NextInteger(0, 1) * 180
					if S.mettre("lit", ex, ez, cote) then
						local c = S.cf(ex, ez, cote) * CFrame.new(4.7, 0, -3.8)
						if S.mettre("chevet", c.X, c.Z, cote) then
							S.lumiere(c * CFrame.new(0, 3.3, 0), 21, 2, C(255, 178, 104), V(0.6, 0.7, 0.6))
						end
					elseif S.mettre("table", ex, ez) then
						S.banquier(ex, 3, ez, 0)
						S.mettre("chaise_bois", ex, ez + 3.6, 180)
					end
				elseif genre == 1 then
					S.mettre("hub_malle", ex, ez, rng:NextNumber(0, 360))
					S.mettre("chaise_bois", ex + 4.6, ez + 2, rng:NextNumber(0, 360))
				else
					S.mettre("commode", ex, ez, 0)
					S.mettre("chaise_bois", ex - 4.4, ez, 90)
				end
			end
		end
	end
end

-- L'arrivée aux Backrooms : un ascenseur. Le serveur bâtit la cabine et ouvre les portes ; la descente (étages, chiffres, secousses, bruit) se joue chez chaque joueur (fin de Hud.client.luau).
local ascenseur = { duree = 5.6, large = 10.6, porte = 5 }
function ascenseur.batir(maison, o)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local T, SOL, L = maison.teintes, 0.62, ascenseur.large
	-- La salle d'arrivée prend les matières du lieu ; le perron et l'enseigne de l'ancienne maison s'en vont.
	for _, p in maison.dossier:GetDescendants() do
		local q = p:IsA("BasePart") and p.Position
		if not q or q.Z < 57 or q.Z > 99 or math.abs(q.X) > 90 or q.Y < -1 or q.Y > 14 then
			continue
		elseif p.Name == "Marche" or p.Name == "Porche" or p.Name == "Panneau" or p.Name == "Deco" or p.Name == "Niveau" and q.Y > 12.4 and math.abs(q.X) < 5 and q.Z > 70 then
			p:Destroy()
		elseif T and p.Name == "Niveau" and q.Y < 12 then
			local habit = p.Size.Y < 0.5 and T.sol or p.Size.Y > 9 and T.mur or T.bas
			p:ClearAllChildren()
			p.Color, p.Material, p.Reflectance = habit[1], habit[2], habit[3] or 0
			p:SetAttribute("Franc", habit[4])
		end
	end
	for k = #maison.lampes, 1, -1 do
		if not maison.lampes[k].part.Parent then
			table.remove(maison.lampes, k)
		end
	end
	local cabine = Instance.new("Model")
	cabine.Name, cabine.Parent = "Ascenseur", maison.dossier
	cabine:SetAttribute("Duree", ascenseur.duree)
	cabine:AddTag("Ascenseur")
	local ACIER, SOMBRE, NUIT = C(112, 114, 118), C(52, 53, 57), C(16, 16, 18)
	local function b(l, h, p, x, y, z, couleur, matiere, solide, nom, parent) -- y : le bas, au-dessus du sol
		local q = o.bloc(parent or cabine, V(l, h, p), V(x, SOL + y + h / 2, z), couleur, matiere or M.Metal, nom or "Cabine")
		q.CanCollide, q.CastShadow = solide == true, solide == true
		q:SetAttribute("Franc", true)
		return q
	end
	local mur, sol = T and T.mur or { ACIER, M.Metal }, T and T.sol or { SOMBRE, M.Metal }
	b(125, 0.5, 19.2, 0, -0.38, 66, sol[1], sol[2], true, "Sol") -- un seul sol, de la porte de l'ascenseur à celle des lieux
	for _, s in { -1, 1 } do
		b(L + 1.5 - ascenseur.porte, 12.45, 1, s * (L + 1.5 + ascenseur.porte) / 2, 0, 76, mur[1], mur[2], true) -- la façade, côté couloir
		b(1, 12.45, 16.4, s * (L + 1), 0, 84.7, mur[1], mur[2], true)
		b(0.5, 9.7, 1.5, s * (ascenseur.porte + 0.1), 0, 76, SOMBRE)
		b(0.2, 10.9, 15.6, s * (L + 0.4), 0, 84.5, NUIT)
		for k = 0, 3 do -- des tôles pliées, un joint noir entre deux
			b(0.24, 6.4, 3.6, s * (L + 0.24), 4, 78.8 + k * 3.8, ACIER)
			b(0.3, 3.2, 3.6, s * (L + 0.22), 0.5, 78.8 + k * 3.8, SOMBRE, M.DiamondPlate)
		end
		b(0.3, 0.3, 14.6, s * (L - 0.25), 3.7, 84.5, C(134, 128, 112))
		b(L - ascenseur.porte - 0.4, 10.4, 0.2, s * (L + ascenseur.porte + 0.4) / 2, 0.2, 76.6, ACIER)
	end
	b(ascenseur.porte * 2, 2.75, 1, 0, 9.7, 76, mur[1], mur[2], true)
	b(ascenseur.porte * 2 + 1.2, 0.4, 1.5, 0, 9.55, 76, SOMBRE)
	b(L * 2 + 3, 12.45, 1, 0, 0, 93.2, mur[1], mur[2], true)
	b(L * 2 + 1, 10.9, 0.2, 0, 0, 92.6, NUIT)
	for k = -2, 2 do
		b(4, 6.4, 0.24, k * 4.2, 4, 92.44, ACIER)
		b(4, 3.2, 0.3, k * 4.2, 0.5, 92.42, SOMBRE, M.DiamondPlate)
	end
	b(L * 2 - 1, 0.3, 0.3, 0, 3.7, 91.9, C(134, 128, 112))
	b(L * 2 + 1, 0.12, 16.6, 0, 0, 84.4, C(44, 44, 47), M.DiamondPlate, true)
	b(ascenseur.porte * 2, 0.16, 1.1, 0, 0, 75.9, C(134, 128, 112), M.Metal, true) -- le seuil
	b(L * 2 + 1, 0.3, 16.4, 0, 10.9, 84.7, SOMBRE, M.Metal, true)
	for _, x in { -5, 5 } do
		for _, z in { 80.6, 88.6 } do
			local dalle = b(4.4, 0.12, 2, x, 10.8, z, C(226, 228, 218), M.Neon, false, "Dalle")
			b(4.8, 0.2, 2.4, x, 10.76, z, NUIT)
			dalle.Position -= V(0, 0.08, 0)
			local l = o.lumiere(dalle, 17, 0.85, C(236, 236, 220))
			l.Name, l.Shadows = "Lueur", x < 0 and z < 84
		end
	end
	-- Les boutons, et l'étage écrit au-dessus de la porte, dedans et dehors.
	b(1.3, 3.6, 0.12, 7.4, 3, 76.76, SOMBRE)
	for k = 0, 9 do
		b(0.32, 0.32, 0.12, 7.4 + (k % 2 - 0.5) * 0.56, 3.4 + k // 2 * 0.6, 76.84, k == 0 and C(255, 170, 70) or C(150, 146, 132), k == 0 and M.Neon or M.SmoothPlastic)
	end
	for _, s in { 1, -1 } do
		local etage = o.panneau(cabine, V(2.8, 1, 0.16), V(0, 0, 0), NUIT, "9", 60)
		etage.Name, etage.TextColor3, etage.Font = "Etage", C(255, 160, 62), Enum.Font.RobotoMono
		local boite = etage.Parent.Parent
		boite.CFrame = CFrame.new(0, SOL + (s > 0 and 10.3 or 10.9), 76 + s * 0.7) * CFrame.Angles(0, s > 0 and 0 or math.pi, 0)
		boite.Material, boite.CanCollide = M.Metal, false
	end
	-- Deux battants percés d'une fente vitrée : c'est par là qu'on voit défiler les étages.
	for _, s in { -1, 1 } do
		local function piece(l, h, x, y, couleur, matiere)
			local q = b(l, h, 0.3, s * x, y, 76, couleur, matiere, true, "Battant")
			q:SetAttribute("Cote", s)
			q:AddTag("Battant")
			return q
		end
		piece(5, 3.3, 2.5, 0.1, ACIER)
		piece(5, 1.7, 2.5, 7.9, ACIER)
		piece(1.7, 4.5, 0.85, 3.4, ACIER)
		piece(1.9, 4.5, 4.05, 3.4, ACIER)
		piece(1.4, 4.5, 2.4, 3.4, C(120, 128, 126), M.Glass).Transparency = 0.72
	end
	b(ascenseur.porte * 2, 9.7, 0.2, 0, 0, 74.4, C(26, 25, 24), M.Concrete, false, "Puits")
	for k = 0, 2 do -- la lumière de chaque étage, et sa dalle de béton
		b(ascenseur.porte * 2, 1.1, 0.2, 0, k * 4, 74.62, C(236, 214, 150), M.Neon, false, "Palier")
	end
end
function ascenseur.partir(maison, duree)
	local cabine = maison.dossier:FindFirstChild("Ascenseur")
	if not cabine then
		return
	end
	cabine:SetAttribute("Duree", duree)
	cabine:SetAttribute("Depart", workspace:GetServerTimeNow())
	task.wait(duree)
	local battants = {}
	for _, p in cabine:GetChildren() do
		if p.Name == "Puits" or p.Name == "Palier" then
			p:Destroy()
		elseif p.Name == "Battant" then
			p.CanCollide, p.CanQuery = false, false
			table.insert(battants, p)
		end
	end
	task.wait(2) -- chaque joueur les a vus glisser ; pour qui arriverait après, elles sont déjà rangées dans le mur
	for _, p in battants do
		p.Position += Vector3.new(p:GetAttribute("Cote") * (ascenseur.porte - 0.1), 0, 0)
	end
	cabine:SetAttribute("Ouvert", true)
end

-- Les vraies matières des lieux (Matieres3D, outils/matieres_modele.mjs), chargées comme un modèle une fois le serveur parti : si Roblox refuse, le jeu garde ses matières d'origine. Ne jamais les écrire dans la place.
task.spawn(function()
	local dit = ""
	for essai = 1, CONFIG.Matieres3D > 0 and 4 or 0 do
		local ok, m = pcall(function()
			return game:GetService("InsertService"):LoadAsset(CONFIG.Matieres3D)
		end)
		local n = 0
		for _, v in ok and m:GetDescendants() or {} do
			if v:IsA("MaterialVariant") then
				v.Parent = game:GetService("MaterialService")
				n += 1
			end
		end
		if n > 0 then
			return
		end
		dit = ok and "vide" or tostring(m)
		task.wait(8 * essai)
	end
	if CONFIG.Matieres3D > 0 then
		warn("Matières des lieux pas chargées : " .. dit)
	end
end)

return { ascenseur = ascenseur, donjon = donjon, signature = signature, survivants = survivants, rue = rue, garnir = garnir, pelage = pelage, place = place, meubles = meubles, manoir = manoir, annexes = annexes, PROJECTILES = PROJECTILES }
