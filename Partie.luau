-- Trash Bandits — règles de la manche : butin, décharge, vies, classes des ratons, capacités du cerf.
-- À mettre dans ServerScriptService (ModuleScript nommé Partie). Le script Maison lui passe ses outils dans `o`.
-- Tout est décidé ici, côté serveur : le client ne fait que demander « j'utilise la capacité n ».
return function(o)
	local CONFIG, etat, racine, rgb = o.CONFIG, o.etat, o.racine, o.rgb
	local V, M = Vector3.new, Enum.Material
	local Bo, Cy = Enum.PartType.Ball, Enum.PartType.Cylinder
	local VIOLET, ROUGE, VERT, NOIR = rgb(168, 92, 255), rgb(224, 24, 44), rgb(92, 220, 96), rgb(22, 18, 28)
	local DEBOUT = CFrame.Angles(0, 0, math.rad(90))
	local P = {}

	local tableau = o.tableau -- lu par les deux HUD

	---------------------------------------------------------------- Butin

	-- { nom, valeur, places dans le sac, pièces : { taille, position, couleur, matière, forme } }
	local BUTINS = {
		{ "Télé", 40, 2, { { V(3, 1.9, 0.3), V(0, 0.4, 0), NOIR }, { V(2.7, 1.6, 0.1), V(0, 0.45, -0.18), rgb(96, 70, 170), M.Neon }, { V(1.2, 0.2, 0.9), V(0, -0.65, 0), NOIR } } },
		{ "Tableau de maître", 45, 2, { { V(2.4, 2.8, 0.25), V(0, 0.4, 0), rgb(196, 146, 60), M.Metal }, { V(1.9, 2.3, 0.1), V(0, 0.4, -0.12), rgb(60, 34, 74) }, { V(0.8, 0.9, 0.06), V(0, 0.6, -0.18), rgb(214, 170, 130) } } },
		{ "Sac de billets", 35, 1, { { V(1.7, 1.5, 1.5), V(0, 0, 0), rgb(156, 104, 58), M.Fabric }, { V(0.7, 0.5, 0.7), V(0, 0.95, 0), rgb(156, 104, 58), M.Fabric }, { V(0.7, 0.9, 0.1), V(0, 0, -0.78), VERT, M.Neon } } },
		{ "Coffret à bijoux", 38, 1, { { V(1.7, 0.8, 1.1), V(0, -0.2, 0), rgb(120, 30, 60), M.Wood }, { V(1.8, 0.2, 1.2), V(0, 0.3, 0), rgb(220, 170, 70), M.Metal }, { V(0.5, 0.5, 0.5), V(0, 0.65, 0), rgb(120, 230, 255), M.Neon } } },
		{ "Console", 28, 1, { { V(1.9, 0.5, 1.3), V(0, -0.2, 0), rgb(236, 232, 240) }, { V(1.1, 0.35, 0.6), V(0.3, 0.3, -0.5), NOIR }, { V(0.16, 0.16, 0.16), V(0.6, 0.52, -0.5), ROUGE, M.Neon } } },
		{ "Jerrican", 16, 1, { { V(1.3, 1.7, 0.7), V(0, 0, 0), rgb(190, 26, 34) }, { V(0.8, 0.25, 0.3), V(-0.1, 1.05, 0), rgb(150, 18, 26) }, { V(0.3, 0.4, 0.3), V(0.5, 1, 0), NOIR } } },
		{ "Meule de fromage", 14, 1, { { V(1, 1.8, 1.8), V(0, 0, 0), rgb(250, 190, 60), nil, Cy }, { V(1.02, 0.4, 0.4), V(0, 0.35, 0.3), rgb(214, 146, 34), nil, Cy }, { V(1.02, 0.3, 0.3), V(0, -0.4, -0.2), rgb(214, 146, 34), nil, Cy } } },
		{ "Grille-pain", 18, 1, { { V(1.7, 1.1, 0.9), V(0, 0, 0), rgb(170, 174, 186), M.Metal }, { V(1.1, 0.5, 0.2), V(0, 0.65, 0), rgb(196, 140, 84) }, { V(0.2, 0.4, 0.2), V(0.92, 0, 0), NOIR } } },
		{ "Vase Ming", 42, 1, { { V(1.5, 1.5, 1.5), V(0, 0, 0), rgb(232, 236, 244), nil, Bo }, { V(0.36, 1.56, 1.56), V(0, 0, 0), rgb(44, 84, 190), nil, Cy, true }, { V(0.8, 0.6, 0.6), V(0, 0.95, 0), rgb(232, 236, 244), nil, Cy, true }, { V(0.2, 0.95, 0.95), V(0, 1.4, 0), rgb(44, 84, 190), nil, Cy, true }, { V(0.25, 0.9, 0.9), V(0, -0.8, 0), rgb(44, 84, 190), nil, Cy, true } } },
		{ "Gramophone", 48, 2, { { V(1.6, 0.7, 1.6), V(0, -0.4, 0), rgb(126, 80, 48), M.Wood }, { V(0.08, 1.3, 1.3), V(0, 0, 0), NOIR, nil, Cy, true }, { V(0.5, 0.45, 0.45), V(0, 0.8, 0), rgb(240, 184, 60), M.Metal, Cy }, { V(0.4, 0.9, 0.9), V(0.35, 0.95, 0), rgb(240, 184, 60), M.Metal, Cy }, { V(0.35, 1.5, 1.5), V(0.7, 1.1, 0), rgb(240, 184, 60), M.Metal, Cy } } },
		{ "Pendule", 26, 1, { { V(1.3, 1.5, 0.7), V(0, 0, 0), rgb(126, 80, 48), M.Wood }, { V(1.6, 0.25, 0.95), V(0, 0.85, 0), rgb(92, 58, 40), M.Wood }, { V(1.6, 0.25, 0.95), V(0, -0.8, 0), rgb(92, 58, 40), M.Wood }, { V(0.95, 0.95, 0.08), V(0, 0.15, -0.38), rgb(240, 226, 190) }, { V(0.1, 0.4, 0.06), V(0, 0.3, -0.44), NOIR }, { V(0.3, 0.1, 0.06), V(0.12, 0.12, -0.44), NOIR } } },
		{ "Trophée de bowling", 30, 1, { { V(1, 0.5, 1), V(0, -0.5, 0), NOIR }, { V(0.3, 0.7, 0.3), V(0, 0.1, 0), rgb(240, 184, 60), M.Metal }, { V(1, 1, 1), V(0, 0.9, 0), rgb(240, 184, 60), M.Metal, Bo } } },
	}

	-- Une forme ronde de taille inégale devient un ovale ; la sixième case est `true` (cylindre debout) ou une rotation.
	do
		local OR, OR_S, BOIS, CUIR = rgb(222, 166, 58), rgb(160, 108, 36), rgb(112, 62, 36), rgb(64, 40, 30)
		local R = CFrame.Angles
		local function ajouter(nom, valeur, taille, pieces)
			table.insert(BUTINS, { nom, valeur, taille, pieces })
			return pieces
		end
		local lingots = ajouter("Lingots d'or", 55, 2, {})
		for k, p in { V(-0.62, -0.5, 0), V(0, -0.5, 0), V(0.62, -0.5, 0), V(-0.31, -0.14, 0), V(0.31, -0.14, 0), V(0, 0.22, 0) } do
			table.insert(lingots, { V(0.56, 0.26, 1.5), p, k % 2 == 0 and OR or rgb(236, 184, 78), M.Metal })
			table.insert(lingots, { V(0.42, 0.34, 1.36), p, rgb(246, 204, 104), M.Metal })
		end
		ajouter("Violon", 46, 2, {
			{ V(0.3, 1.1, 1.1), V(0, -0.5, 0), rgb(150, 70, 30), M.Wood, Cy, R(0, math.pi / 2, 0) }, { V(0.3, 0.84, 0.84), V(0, 0.22, 0), rgb(150, 70, 30), M.Wood, Cy, R(0, math.pi / 2, 0) }, { V(0.6, 0.6, 0.28), V(0, -0.1, 0), rgb(134, 60, 26), M.Wood },
			{ V(0.18, 1.5, 0.12), V(0, 0.9, -0.16), rgb(28, 20, 18), M.Wood }, { V(0.24, 0.34, 0.24), V(0, 1.72, -0.1), CUIR, M.Wood }, { V(0.5, 0.07, 0.07), V(0, 1.66, -0.1), CUIR, M.Wood }, { V(0.5, 0.07, 0.07), V(0, 1.8, -0.1), CUIR, M.Wood },
			{ V(0.36, 0.12, 0.12), V(0, -0.34, -0.2), rgb(214, 176, 120), M.Wood }, { V(0.22, 0.4, 0.08), V(0, -0.74, -0.2), rgb(28, 20, 18), M.Wood }, { V(0.03, 2, 0.03), V(-0.05, 0.5, -0.25), rgb(214, 210, 196), M.Metal }, { V(0.03, 2, 0.03), V(0.05, 0.5, -0.25), rgb(214, 210, 196), M.Metal },
			{ V(0.06, 2.5, 0.06), V(0.78, 0.3, -0.1), CUIR, M.Wood, nil, R(0, 0, 0.18) }, { V(0.03, 2.3, 0.05), V(0.68, 0.28, -0.1), rgb(226, 220, 204), M.Fabric, nil, R(0, 0, 0.18) },
		})
		local oeuf = ajouter("Œuf de tsar", 58, 1, {
			{ V(1.1, 1.5, 1.1), V(0, 0.35, 0), rgb(24, 88, 74), M.Glass, Bo }, { V(0.1, 1.13, 1.13), V(0, 0.35, 0), OR, M.Metal, Cy, true }, { V(0.07, 0.98, 0.98), V(0, 0.72, 0), OR, M.Metal, Cy, true }, { V(0.07, 0.98, 0.98), V(0, -0.02, 0), OR, M.Metal, Cy, true },
			{ V(0.26, 0.3, 0.26), V(0, 1.16, 0), ROUGE, M.Glass, Bo }, { V(0.14, 0.7, 0.7), V(0, -0.46, 0), OR, M.Metal, Cy, true },
		})
		for k = 0, 5 do
			local a = R(0, k * math.pi / 3, 0)
			table.insert(oeuf, { V(0.16, 0.16, 0.1), a * V(0, 0.35, -0.56), rgb(236, 232, 222), M.Glass, nil, a * R(0, 0, math.pi / 4) })
			if k % 2 == 0 then
				table.insert(oeuf, { V(0.1, 0.5, 0.12), a * V(0, -0.72, -0.34), OR_S, M.Metal, nil, a * R(0.35, 0, 0) })
			end
		end
		local chandelier = ajouter("Chandelier d'argent", 34, 1, {
			{ V(0.14, 1, 1), V(0, -0.85, 0), rgb(168, 170, 178), M.Metal, Cy, true }, { V(0.16, 0.6, 0.6), V(0, -0.72, 0), rgb(196, 198, 206), M.Metal, Cy, true }, { V(1.3, 0.16, 0.16), V(0, 0, 0), rgb(168, 170, 178), M.Metal, Cy, true }, { V(0.34, 0.26, 0.34), V(0, 0, 0), rgb(206, 208, 214), M.Metal, Bo },
			{ V(1.7, 0.12, 0.12), V(0, 0.36, 0), rgb(168, 170, 178), M.Metal },
		})
		for k = -1, 1 do
			local y = k == 0 and 0.72 or 0.5
			table.insert(chandelier, { V(0.12, 0.42, 0.42), V(k * 0.8, y, 0), rgb(206, 208, 214), M.Metal, Cy, true })
			table.insert(chandelier, { V(0.6, 0.2, 0.2), V(k * 0.8, y + 0.34, 0), rgb(232, 222, 196), M.SmoothPlastic, Cy, true })
			table.insert(chandelier, { V(0.12, 0.24, 0.12), V(k * 0.8, y + 0.74, 0), rgb(255, 176, 80), M.Neon, Bo })
		end
		ajouter("Nain de jardin", 20, 1, {
			{ V(1, 1, 0.9), V(0, -0.3, 0), rgb(44, 70, 104), M.SmoothPlastic, Bo }, { V(1.02, 0.14, 0.92), V(0, -0.4, 0), CUIR, M.SmoothPlastic }, { V(0.2, 0.2, 0.08), V(0, -0.4, -0.48), OR, M.Metal }, { V(0.68, 0.64, 0.64), V(0, 0.4, 0), rgb(206, 150, 118), M.SmoothPlastic, Bo },
			{ V(0.62, 0.8, 0.36), V(0, 0.08, -0.28), rgb(226, 222, 212), M.Fabric, Bo }, { V(0.2, 0.18, 0.2), V(0, 0.42, -0.36), rgb(190, 104, 84), M.SmoothPlastic, Bo }, { V(0.09, 0.1, 0.06), V(-0.15, 0.54, -0.29), NOIR, nil, Bo }, { V(0.09, 0.1, 0.06), V(0.15, 0.54, -0.29), NOIR, nil, Bo },
			{ V(0.24, 0.78, 0.78), V(0, 0.68, 0), rgb(150, 34, 34), M.Fabric, Cy, true }, { V(0.34, 0.56, 0.56), V(0, 0.92, 0), rgb(150, 34, 34), M.Fabric, Cy, true }, { V(0.36, 0.34, 0.34), V(0.05, 1.2, 0), rgb(150, 34, 34), M.Fabric, Cy, R(0, 0, math.rad(82)) }, { V(0.3, 0.16, 0.16), V(0.14, 1.46, 0), rgb(150, 34, 34), M.Fabric, Cy, R(0, 0, math.rad(66)) },
			{ V(0.36, 0.24, 0.6), V(-0.26, -0.82, -0.08), rgb(48, 34, 28), M.SmoothPlastic, Bo }, { V(0.36, 0.24, 0.6), V(0.26, -0.82, -0.08), rgb(48, 34, 28), M.SmoothPlastic, Bo },
		})
		ajouter("Appareil photo", 32, 1, {
			{ V(1.6, 0.86, 0.6), V(0, 0, 0), rgb(34, 32, 34), M.Leather }, { V(1.62, 0.2, 0.62), V(0, 0.52, 0), rgb(176, 178, 184), M.Metal }, { V(0.5, 0.26, 0.5), V(0, 0.72, 0), rgb(176, 178, 184), M.Metal }, { V(0.36, 0.76, 0.76), V(0, -0.02, -0.44), rgb(176, 178, 184), M.Metal, Cy, R(0, math.pi / 2, 0) },
			{ V(0.24, 0.62, 0.62), V(0, -0.02, -0.66), NOIR, M.Metal, Cy, R(0, math.pi / 2, 0) }, { V(0.06, 0.46, 0.46), V(0, -0.02, -0.78), rgb(70, 96, 140), M.Glass, Cy, R(0, math.pi / 2, 0) }, { V(0.12, 0.24, 0.24), V(0.56, 0.68, 0), rgb(120, 122, 128), M.Metal, Cy, true }, { V(0.1, 0.18, 0.18), V(-0.56, 0.66, 0), ROUGE, M.SmoothPlastic, Cy, true },
			{ V(0.1, 0.7, 0.14), V(-0.9, 0.34, 0), CUIR, M.Leather, nil, R(0, 0, 0.3) }, { V(0.1, 0.7, 0.14), V(0.9, 0.34, 0), CUIR, M.Leather, nil, R(0, 0, -0.3) },
		})
		ajouter("Jambon entier", 22, 1, {
			{ V(1.5, 1.05, 1), V(-0.15, 0, 0), rgb(150, 66, 52), M.SmoothPlastic, Bo, R(0, 0, -0.2) }, { V(1.1, 0.7, 0.66), V(0.5, 0.18, 0), rgb(168, 82, 62), M.SmoothPlastic, Bo, R(0, 0, 0.35) }, { V(0.7, 0.2, 0.2), V(1.02, 0.42, 0), rgb(232, 222, 200), M.SmoothPlastic, Cy, R(0, 0, 0.45) }, { V(0.26, 0.24, 0.24), V(1.32, 0.66, 0.08), rgb(232, 222, 200), nil, Bo }, { V(0.26, 0.24, 0.24), V(1.38, 0.5, -0.08), rgb(232, 222, 200), nil, Bo },
			{ V(0.12, 0.76, 0.76), V(-0.82, -0.14, 0), rgb(232, 186, 170), M.SmoothPlastic, Cy, R(0, 0, -0.2) }, { V(0.14, 0.46, 0.46), V(-0.84, -0.14, 0), rgb(190, 88, 76), M.SmoothPlastic, Cy, R(0, 0, -0.2) }, { V(0.06, 1.08, 1.03), V(-0.1, 0, 0), rgb(222, 206, 170), M.Fabric, Cy, R(0, 0, 0.1) }, { V(0.06, 0.96, 0.92), V(0.24, 0.08, 0), rgb(222, 206, 170), M.Fabric, Cy, R(0, 0, 0.2) },
		})
		ajouter("Poisson qui chante", 24, 1, {
			{ V(2.3, 1.2, 0.2), V(0, 0, 0.12), BOIS, M.Wood }, { V(2.1, 1, 0.08), V(0, 0, 0), rgb(140, 84, 50), M.Wood }, { V(1.4, 0.62, 0.42), V(-0.08, 0.04, -0.18), rgb(78, 104, 84), M.SmoothPlastic, Bo }, { V(1.1, 0.34, 0.4), V(-0.1, -0.1, -0.22), rgb(196, 186, 150), M.SmoothPlastic, Bo },
			{ V(0.4, 0.44, 0.1), V(0.72, 0.18, -0.16), rgb(58, 80, 66), nil, nil, R(0, 0, 0.7) }, { V(0.4, 0.44, 0.1), V(0.72, -0.1, -0.16), rgb(58, 80, 66), nil, nil, R(0, 0, -0.7) }, { V(0.6, 0.3, 0.08), V(-0.05, 0.38, -0.16), rgb(58, 80, 66), nil, nil, R(0, 0, 0.2) },
			{ V(0.17, 0.17, 0.1), V(-0.5, 0.14, -0.37), rgb(236, 226, 190), nil, Bo }, { V(0.09, 0.09, 0.08), V(-0.52, 0.14, -0.42), NOIR, nil, Bo }, { V(0.24, 0.08, 0.2), V(-0.74, -0.04, -0.22), rgb(120, 40, 40), nil, Bo }, { V(0.26, 0.14, 0.05), V(0.7, -0.44, -0.06), OR, M.Metal },
		})
	end

	-- La pièce maîtresse, une par manche : elle remplit un sac à elle seule et compte double.
	-- Un diadème ouvert derrière, haut devant : bandeau d'or noirci, fleurons, perles, et deux bois de cerf autour d'un rubis.
	local DIADEME = { "Diadème maudit", 120, 3, {} }
	do
		local OR, SOMBRE, OS = rgb(232, 178, 66), rgb(122, 80, 28), rgb(238, 230, 212)
		local pieces, R = DIADEME[4], CFrame.Angles
		local function poser(taille, cf, couleur, matiere, forme)
			table.insert(pieces, { taille, cf.Position, couleur, matiere, forme, cf.Rotation })
		end
		for k = -5, 5 do
			local cf = R(0, k * 0.42, 0) * CFrame.new(0, 0, -1) -- le bandeau fait les trois quarts du tour
			local h = 0.95 - math.abs(k) * 0.13 -- plus haut devant
			poser(V(0.46, 0.34, 0.12), cf * CFrame.new(0, -0.5, 0), OR, M.Metal)
			poser(V(0.47, 0.07, 0.18), cf * CFrame.new(0, -0.34, 0), SOMBRE, M.Metal)
			poser(V(0.47, 0.07, 0.18), cf * CFrame.new(0, -0.66, 0), SOMBRE, M.Metal)
			if k ~= 0 then
				poser(V(0.09, h, 0.09), cf * CFrame.new(0, -0.32 + h / 2, 0), OR, M.Metal)
				poser(V(0.2, 0.2, 0.08), cf * CFrame.new(0, -0.36 + h * 0.62, 0) * R(0, 0, math.pi / 4), OR, M.Metal)
				poser(V(0.17, 0.17, 0.17), cf * CFrame.new(0, -0.26 + h, 0), OS, M.SmoothPlastic, Bo)
			end
			poser(V(0.15, 0.15, 0.08), cf * CFrame.new(0, -0.5, -0.07) * R(0, 0, math.pi / 4), k % 2 == 0 and rgb(170, 18, 34) or OS, M.Glass)
		end
		local devant = CFrame.new(0, 0, -1.02)
		poser(V(0.62, 0.62, 0.1), devant * CFrame.new(0, 0.12, 0) * R(0, 0, math.pi / 4), OR, M.Metal)
		poser(V(0.44, 0.44, 0.16), devant * CFrame.new(0, 0.12, -0.04) * R(0, 0, math.pi / 4), SOMBRE, M.Metal)
		poser(V(0.32, 0.4, 0.26), devant * CFrame.new(0, 0.12, -0.12), ROUGE, M.Neon, Bo)
		for _, s in { -1, 1 } do -- { x, y, longueur, angle }
			for _, d in { { 0.24, 0.72, 0.6, 0.42 }, { 0.44, 1.14, 0.46, 0.12 }, { 0.36, 1.46, 0.34, -0.35 }, { 0.5, 0.84, 0.36, 1.05 }, { 0.62, 1.24, 0.3, 0.8 } } do
				poser(V(0.1, d[3], 0.1), devant * CFrame.new(s * d[1], d[2], 0) * R(0, 0, -s * d[4]), OR, M.Metal)
			end
		end
	end

	local function hauteurSol(p)
		return p.Y > 13 and o.BALCON or p.Y < -1 and o.CAVE or p.Z < -57 and 0 or 1
	end
	local function deposer(objet, p)
		objet.CFrame = CFrame.new(p.X, hauteurSol(p) + 1, p.Z) * CFrame.Angles(0, math.random() * 6, 0)
		objet.Parent = o.manche().maison.dossier
		objet.ProximityPrompt.Enabled = true
	end
	local function places(e)
		local n = 0
		for _, b in e.sac or {} do
			n += b:GetAttribute("Places")
		end
		return n
	end
	local function capacite(joueur, e)
		return CONFIG.Places + (joueur:GetAttribute("Classe") == "Carry" and CONFIG.PlacesCostaud or 0)
	end
	-- Le sac se voit sur le dos : plus il est gros, plus le raton vaut la peine d'être poursuivi.
	local function majSac(joueur)
		local e = etat[joueur]
		local noms = {}
		for _, b in e.sac or {} do
			table.insert(noms, b:GetAttribute("Nom") .. ":" .. b:GetAttribute("Places") .. ":" .. b:GetAttribute("Valeur"))
		end
		joueur:SetAttribute("Sac", table.concat(noms, "|"))
		joueur:SetAttribute("SacMax", capacite(joueur, e))
		local corps = o.corpsDe(joueur)
		local dos = corps and corps:FindFirstChild("UpperTorso")
		if not dos then
			return
		end
		local ancien = corps:FindFirstChild("SacButin")
		if ancien then
			ancien:Destroy()
		end
		local n = places(e)
		if n > 0 and joueur:GetAttribute("Classe") ~= "Carry" then
			local t = 0.9 + n * 0.32
			local sac = o.creerPart({ Name = "SacButin", Size = V(t * 1.1, t * 1.2, t), Color = joueur:GetAttribute("CouleurSac") or rgb(156, 104, 58), Material = joueur:GetAttribute("MatiereSac") or M.Fabric, CanCollide = false, CanQuery = false, CanTouch = false, Anchored = false, Massless = true }, nil)
			sac.CFrame = dos.CFrame * CFrame.new(0, 0, dos.Size.Z / 2 + t / 2)
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = dos, sac, sac
			sac.Parent = corps
		end
	end

	local function creerButin(def, position)
		local maison = o.manche().maison
		local objet = o.creerPart({ Name = "Butin", Size = V(2, 2, 2), Transparency = 1, CanCollide = false }, maison.dossier)
		objet:SetAttribute("Nom", def[1])
		objet:SetAttribute("Valeur", def[2])
		objet:SetAttribute("Places", def[3])
		objet:SetAttribute("Compte", def == DIADEME and 2 or 1)
		for _, d in def[4] do
			local ovale = d[5] == Bo and not (d[1].X == d[1].Y and d[1].Y == d[1].Z)
			local p = o.creerPart({ Name = "Morceau", Size = d[1], CFrame = objet.CFrame * CFrame.new(d[2]) * (d[6] == true and DEBOUT or d[6] or CFrame.identity), Color = d[3], Material = d[4] or M.SmoothPlastic, Shape = not ovale and d[5] or nil, Anchored = false, CanCollide = false, Massless = true }, objet)
			if ovale then
				Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
			end
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = objet, p, p
		end
		o.lumiere(objet, def == DIADEME and 16 or 8, def == DIADEME and 2 or 1.2, rgb(255, 196, 96))
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = def[1], def[1] .. "  $" .. def[2] .. (def == DIADEME and "  (compte double)" or "")
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.5, 7, false
		prompt.Parent = objet
		prompt.PromptButtonHoldBegan:Connect(function(joueur)
			local m = o.manche()
			if objet:GetAttribute("Protege") and m and m.proprio and m.intrus[joueur] == "actif" then
				o.effetClient:FireClient(m.proprio, "leurre", objet.Position)
				o.alerte({ m.proprio }, "On force un de tes cadenas !", ROUGE, 2)
			end
		end)
		o.brancher(prompt, function(joueur)
			local m, e, h = o.manche(), etat[joueur], racine(joueur)
			if not (m and not m.finie and m.intrus[joueur] == "actif" and e and h) or e.cache or not objet.Parent then
				return
			end
			if places(e) + def[3] > capacite(joueur, e) then
				o.alerte({ joueur }, "Sac plein ! File à la camionnette", nil, 2)
				return
			end
			prompt.Enabled = false
			o.eclat(objet.Position, { rgb(255, 196, 96), VIOLET }, 22, { lumineux = true, vitesse = 8, taille = 0.35 })
			objet:SetAttribute("Protege", nil)
			prompt.HoldDuration = 0.5
			local chaine = objet:FindFirstChild("Chaine")
			if chaine then
				chaine:Destroy()
			end
			objet.Parent = nil -- dans le sac
			table.insert(e.sac, objet)
			majSac(joueur)
			if def == DIADEME and m.proprio then -- le prendre se paie : le cerf sait où ça s'est passé
				o.effetClient:FireClient(m.proprio, "leurre", h.Position)
				o.alerte({ m.proprio }, "On vole le Diadème maudit !", ROUGE, 3)
			end
			o.jouerSon("tiroir", h.Position, 0.5)
			o.bruit(joueur, CONFIG.PorteeBruit.tiroir)
		end)
		deposer(objet, position)
		return objet
	end

	-- Six objets de plus que demandé, tirés au sort : le cerf ne peut pas tous les garder.
	function P.semer(lieux, quota, rng)
		local m = o.manche()
		m.butins, m.pieges, m.traces, m.livres, m.quota, m.argent = {}, {}, {}, 0, quota, 0
		tableau:SetAttribute("Quota", quota)
		tableau:SetAttribute("Livres", 0)
		tableau:SetAttribute("Argent", 0)
		local melange = table.clone(BUTINS)
		rng:Shuffle(melange)
		for k = 1, math.min(quota + 6, #lieux) do
			table.insert(m.butins, creerButin(k == 1 and DIADEME or melange[(k - 2) % #melange + 1], table.remove(lieux, rng:NextInteger(1, #lieux))))
		end
	end

	-- Le musée du hub : le vrai butin, sur un socle. Rend le nom, la valeur et les places ; k = 0 : le diadème.
	function P.exposer(parent, cf, k)
		local def = k == 0 and DIADEME or BUTINS[k]
		for _, d in def[4] do
			local ovale = d[5] == Bo and not (d[1].X == d[1].Y and d[1].Y == d[1].Z)
			local p = o.creerPart({ Name = "Hub", Size = d[1], CFrame = cf * CFrame.new(d[2]) * (d[6] == true and DEBOUT or d[6] or CFrame.identity), Color = d[3], Material = d[4] or M.SmoothPlastic, Shape = not ovale and d[5] or nil, CanCollide = false, CanQuery = false, CastShadow = false }, parent)
			if ovale then
				Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
			end
		end
		return def[1], def[2], def[3]
	end

	-- Tout tomber par terre (capture, départ, mise à terre) ; `un` : un seul objet, sur un simple coup.
	function P.lacher(joueur, un)
		local e, m = etat[joueur], o.manche()
		if not (e and e.sac and #e.sac > 0) then
			return
		end
		local h = racine(joueur)
		local ici = h and h.Position.Y > -60 and h.Position or e.derniereposition or V(0, 1, 0)
		for k = #e.sac, un and #e.sac or 1, -1 do
			local objet = table.remove(e.sac, k)
			if m then
				local a = math.random() * 6.28
				deposer(objet, ici + V(math.cos(a) * 1.8, 0, math.sin(a) * 1.8))
			else
				objet:Destroy()
			end
		end
		if joueur.Parent then
			majSac(joueur)
		end
	end

	---------------------------------------------------------------- Choix de la partie : lieu et difficulté

	-- Chacun vote dans JOUER ; le plus demandé gagne, le hasard départage. L'administrateur présent dans la partie décide.
	local function voter(joueurs, cle, options, rng)
		local voix, meilleurs, haut = {}, {}, 0
		for _, j in joueurs do
			local v = j:GetAttribute(cle)
			if options[v] then
				voix[v] = (voix[v] or 0) + (P.estAdmin(j) and 100 or 1)
				haut = math.max(haut, voix[v])
			end
		end
		for id in options do
			if (voix[id] or 0) == haut then
				table.insert(meilleurs, id)
			end
		end
		table.sort(meilleurs)
		return meilleurs[rng:NextInteger(1, #meilleurs)], haut > 0
	end
	P.lieu, P.diff = "manoir", CONFIG.Difficultes.normal
	function P.regler(joueurs, maison, rng)
		local diff, choisie = voter(joueurs, "Difficulte", CONFIG.Difficultes, rng)
		diff = choisie and diff or "normal"
		P.diff = CONFIG.Difficultes[diff]
		if not maison.lieu then -- déjà choisi si un départ vient d'être annulé
			maison.lieu = voter(joueurs, "Lieu", CONFIG.Lieux, rng)
			o.lieu(maison.lieu, maison)
		end
		P.lieu = maison.lieu
	end
	function P.prime(joueur) -- les pièces suivent la difficulté, pour les ratons seulement
		local m = o.manche()
		return m and m.diff and m.intrus[joueur] and m.diff.gains or 1
	end

	---------------------------------------------------------------- Administration : les noms de Config.Admins et personne d'autre, vérifiés ici à chaque ordre

	function P.estAdmin(joueur)
		for _, nom in type(joueur) ~= "table" and CONFIG.Admins or {} do
			if nom:lower() == joueur.Name:lower() then -- jamais DisplayName : n'importe qui peut prendre le même
				return true
			end
		end
		return false
	end
	local ADMIN = {}
	function ADMIN.lancer(joueur)
		if not o.manche() then
			tableau:SetAttribute("Presse", true)
			joueur:SetAttribute("EnFile", true)
			return "Départ dans un instant"
		end
	end
	function ADMIN.ratons(_, m)
		if m then
			m.victoire = true
			return "Victoire des ratons"
		end
	end
	function ADMIN.cerf(_, m)
		if m then
			m.fin = os.clock()
			return "Victoire du cerf"
		end
	end
	function ADMIN.dieu(joueur)
		local e = etat[joueur]
		e.dieu = not e.dieu or nil
		joueur:SetAttribute("Dieu", e.dieu)
		return e.dieu and "Invincible" or "De nouveau mortel"
	end
	function ADMIN.geler(_, m)
		if m and type(m.proprio) == "table" then
			m.gele = not m.gele
			o.vitesseProprio()
			return m.gele and "Cerf bot gelé" or "Cerf bot libéré"
		end
	end
	function ADMIN.pieces(_, _, cible)
		if etat[cible] then
			etat[cible].pieces.Value += 1000
			return "1000 pièces pour " .. cible.DisplayName
		end
	end
	function ADMIN.ticket(_, _, cible)
		if etat[cible] then
			etat[cible].stock.ticket = (etat[cible].stock.ticket or 0) + 1
			return cible.DisplayName .. " sera le cerf"
		end
	end
	function ADMIN.expulser(joueur, _, cible)
		if cible ~= joueur then
			cible:Kick("Expulsé par un administrateur.")
			return cible.DisplayName .. " est expulsé"
		end
	end
	function ADMIN.camion(joueur, m)
		if m and m.intrus[joueur] == "actif" then
			o.teleporter(joueur, CFrame.new(CONFIG.Decharge + V(0, 3, 0)))
			return "À la camionnette"
		end
	end
	function ADMIN.butin(joueur, m)
		for _, b in m and m.intrus[joueur] == "actif" and m.butins or {} do
			if b.Parent == m.maison.dossier then
				o.teleporter(joueur, CFrame.new(b.Position + V(0, 3, 2)))
				return b:GetAttribute("Nom")
			end
		end
	end
	function P.admin(joueur, d)
		local ordre = P.estAdmin(joueur) and type(d) == "table" and type(d[1]) == "string" and ADMIN[d[1]]
		if ordre then
			local cible = type(d[2]) == "number" and game:GetService("Players"):GetPlayerByUserId(d[2]) or joueur
			o.alerte({ joueur }, ordre(joueur, o.manche(), cible) or "Impossible maintenant", rgb(255, 190, 60), 2)
		end
	end

	---------------------------------------------------------------- Les camionnettes : point de départ des ratons, dépôt du butin, et refuge

	local LIMITE, ZONE = -85, CONFIG.Decharge -- le cerf ne passe pas la palissade
	local ranger
	P.depart = ZONE
	function P.decharge(maison)
		ranger = o.convoi({ rgb = rgb, bloc = o.bloc, lumiere = o.lumiere, panneau = o.panneau, dossier = maison.dossier, zone = ZONE, route = CONFIG.Route, chauffeur = function(k)
			return o.creerCorps("intrus", ({ "Brain", "Chaos", "Carry" })[k])
		end })
	end

	local function livrer(joueur, e, m)
		local total, copain, avant = 0, false, m.livres
		for _, objet in e.sac do
			total += objet:GetAttribute("Valeur")
			m.livres += objet:GetAttribute("Compte")
		end
		-- Chargée, la camionnette file vers l'horizon. À la dernière livraison, tout le convoi part, les ratons libres à l'arrière : c'est le film de fin.
		local dernier = m.livres >= m.quota
		local partants, equipage, cerf = ranger(e.sac, dernier), {}, nil
		if dernier then
			m.pause = math.max(m.pause, os.clock() + CONFIG.Route.film)
			for j, s in m.intrus do
				if s == "actif" and racine(j) then
					table.insert(equipage, j.Character)
				end
			end
			cerf = m.proprio and m.proprio.Character
			task.delay(0.4, function() -- dans le film jouent leurs doubles : les vrais attendent dans un coin du parking, hors champ
				for k, perso in { cerf, table.unpack(equipage) } do
					local humain = perso.Parent and perso:FindFirstChildOfClass("Humanoid")
					if humain then
						humain.WalkSpeed = 0
						perso:PivotTo(CFrame.new(ZONE + V(k * 3 - 48, 3, 0)))
					end
				end
			end)
		end
		o.effetClient:FireAllClients("depart", partants, dernier, equipage, cerf)
		table.clear(e.sac)
		majSac(joueur)
		-- À deux dans le cercle, la prise vaut un quart de plus ; et chaque livraison remet d'aplomb.
		for j, s in m.intrus do
			local hj = j ~= joueur and s == "actif" and racine(j)
			copain = copain or hj and ((hj.Position - ZONE) * V(1, 0, 1)).Magnitude < 9.5
		end
		if copain then
			total = math.floor(total * 1.25)
			o.alerte({ joueur }, "Travail d'équipe : +25 % !", VERT, 2)
		end
		e.endurance, e.vie = 100, math.min(e.vie + 1, CONFIG.Vies)
		joueur:SetAttribute("Vie", e.vie)
		m.argent += total
		tableau:SetAttribute("Livres", m.livres)
		tableau:SetAttribute("Argent", m.argent)
		o.gagner(joueur, total, "butin")
		o.quete(joueur, "objet", m.livres - avant)
		o.effetClient:FireClient(joueur, "livre", total)
		o.eclat(racine(joueur).Position, { VERT, rgb(255, 200, 90) }, 60, { lumineux = true })
		o.jouerSon("couine", racine(joueur).Position, 0.6)
		if m.livres >= m.quota then
			m.victoire = true
		else
			if m.proprio then
				o.alerte({ m.proprio }, "Ils ont sorti du butin : " .. m.livres .. " / " .. m.quota, ROUGE, 2.5)
			end
			if m.livres >= m.quota - 1 and not m.alarme then
				o.alarmer(m.maison) -- le dernier objet : tout le monde panique
			end
		end
	end

	---------------------------------------------------------------- Vies et mise à terre

	function P.vitesse(joueur)
		local e, t = etat[joueur], os.clock()
		if t < (e.entrave or 0) then
			return 0
		end
		local v = CONFIG.VitesseIntrus[joueur:GetAttribute("Allure") or "marche"]
		if t < (e.force or 0) then
			return v * 1.15
		end
		local costaud = joueur:GetAttribute("Classe") == "Carry"
		v *= 1 - math.min(places(e) * (costaud and 0.02 or CONFIG.PoidsButin), 0.35)
		return t < (e.elan or 0) and v * 1.2 or v
	end

	local function reveler(joueur, vie) -- fin de la mise à terre
		local e = etat[joueur]
		if not e then
			return
		end
		if e.aTerre then
			e.aTerre:Destroy()
			e.mou:Destroy()
			e.aTerre, e.mou = nil, nil
		end
		local h, corps = racine(joueur), o.corpsDe(joueur)
		if h then
			h.Anchored = false
		end
		if corps then
			o.voiler(corps, false)
		end
		if vie then
			o.manche().intrus[joueur] = "actif"
			e.vie, e.invulnerable, e.elan, e.entrave = vie, os.clock() + 3, os.clock() + 3, 0
			joueur:SetAttribute("Vie", vie)
			o.changerAllure(joueur, "marche")
		end
	end
	P.reveler = reveler

	local function mettreATerre(joueur, h, elan)
		local e, m = etat[joueur], o.manche()
		m.intrus[joueur] = "aterre"
		joueur:SetAttribute("DeboutA", workspace:GetServerTimeNow() + CONFIG.DureeATerre) -- le cerf voit le temps qu'il lui reste
		P.lacher(joueur)
		h.Anchored = true
		local corps = o.corpsDe(joueur)
		o.voiler(corps, false) -- touché en pleine ombre : le corps par terre doit se voir
		e.mou = o.corpsMou(corps:Clone(), corps:GetPivot(), m.maison.dossier, elan * 0.35 + V(0, 8, 0), CONFIG.DureeATerre + 1)
		o.voiler(corps, true)
		local ancre = o.creerPart({ Name = "ATerre", Size = V(2, 1, 2), Position = h.Position - V(0, 1, 0), Transparency = 1, CanCollide = false }, m.maison.dossier)
		e.aTerre = ancre
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = joueur.DisplayName, "Capturer / Relever"
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 1.3, 9, false
		prompt.Parent = ancre
		o.brancher(prompt, function(autre)
			if o.manche() ~= m or m.finie or autre == joueur or m.intrus[joueur] ~= "aterre" then
				return
			elseif autre == m.proprio then
				if os.clock() < m.sonne then
					return -- sonné, il ne capture personne
				end
				reveler(joueur)
				o.attraper(joueur)
			elseif m.intrus[autre] == "actif" then
				reveler(joueur, 2)
				o.gagner(autre, CONFIG.Gains.Liberer, "relever")
				o.alerte({ autre, joueur }, "Debout ! On file !", VERT, 1.8)
			end
		end)
		o.alerte({ joueur }, "À terre ! Un copain peut te relever…", ROUGE, 3)
		if m.proprio then
			o.alerte({ m.proprio }, "Il est à terre : capture-le ! (maintiens E)", ROUGE, 3)
		end
		task.delay(CONFIG.DureeATerre, function()
			if o.manche() == m and not m.finie and e.aTerre == ancre and m.intrus[joueur] == "aterre" then
				reveler(joueur, 1)
				o.alerte({ joueur }, "Tu te relèves de justesse !", VERT, 2)
			end
		end)
	end

	function P.manger(joueur) -- fromage : un cœur, une seule bouchée à la fois
		local m, e = o.manche(), etat[joueur]
		if not (m and e) or m.finie or m.intrus[joueur] ~= "actif" then
			return
		elseif e.vie >= CONFIG.Vies then
			o.alerte({ joueur }, "Tu es déjà en pleine forme", nil, 1.5)
		elseif o.consommer(joueur, "fromage") then
			e.vie += 1
			joueur:SetAttribute("Vie", e.vie)
			o.jouerSon("couine", racine(joueur).Position, 0.5)
		else
			o.alerte({ joueur }, "Plus de fromage (boutique)", nil, 1.8)
		end
	end

	function P.degats(joueur, n, origine)
		local m, e, h = o.manche(), etat[joueur], racine(joueur)
		if not (m and e and h) or m.finie or e.dieu or m.intrus[joueur] ~= "actif" or os.clock() < (e.invulnerable or 0) then
			return false
		end
		e.vie = math.max(e.vie - n, 0)
		e.invulnerable = os.clock() + CONFIG.Invulnerable
		joueur:SetAttribute("Vie", e.vie)
		o.effetClient:FireClient(joueur, "touche")
		o.jouerSon("bonk", h.Position, 1)
		o.jouerSon("couine", h.Position, 0.8)
		o.eclat(h.Position, { rgb(150, 10, 20) }, 22, { taille = 0.4, vitesse = 14 })
		o.eclabousser(V(h.Position.X, hauteurSol(h.Position), h.Position.Z), m.maison.dossier, 0.8)
		local fuite = origine and (h.Position - origine) * V(1, 0, 1) or V(0, 0, 1)
		local elan = (fuite.Magnitude > 0.1 and fuite.Unit or Vector3.xAxis) * 30 + V(0, 20, 0)
		if e.vie == 0 then
			mettreATerre(joueur, h, elan)
			return true
		end
		-- Culbute : le corps roule une seconde, un objet tombe du sac, puis il détale.
		P.lacher(joueur, true)
		e.entrave, e.elan = os.clock() + 0.6, os.clock() + 3
		local corps = o.corpsDe(joueur)
		if corps then
			o.voiler(corps, false)
			o.corpsMou(corps:Clone(), corps:GetPivot(), m.maison.dossier, elan, 0.9)
			o.voiler(corps, true)
			task.delay(0.9, function()
				if corps.Parent and m.intrus[joueur] ~= "aterre" then
					o.voiler(corps, false)
				end
			end)
		end
		return true
	end

	---------------------------------------------------------------- Capacités

	-- Geste du corps : chaque client le dessine, daté pour que tous voient la même image.
	function P.pose(joueur, nom)
		joueur:SetAttribute("PoseA", workspace:GetServerTimeNow())
		joueur:SetAttribute("Pose", nom)
	end
	local CERF, RATON = {}, {}
	function CERF.flair(joueur, h, _, m) -- les traces fraîches brillent
		o.jouerSon("renifle", h.Position, 1)
		local points = {}
		for _, t in m.traces do
			if os.clock() - t[2] < 14 then
				table.insert(points, t[1])
			end
		end
		o.effetClient:FireClient(joueur, "traces", points)
		P.pose(joueur, #points > 0 and "flair" or "eternue")
		o.alerte({ joueur }, #points > 0 and "Des traces fraîches…" or "Rien. Ils se terrent.", ROUGE, 1.8)
		return true
	end
	function CERF.charge(joueur, h, _, m)
		o.jouerSon("grogne", h.Position, 1)
		P.pose(joueur, "charge")
		o.effetClient:FireAllClients("charge", joueur.Character)
		task.spawn(function()
			local fin, lance = os.clock() + 1.2, false
			o.vitesse(joueur, 46)
			while os.clock() < fin and o.manche() == m and not m.finie and os.clock() > m.sonne do
				local v = (h.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude
				lance = lance or v > 32
				if lance and v < 7 then
					o.sonner(joueur, h, { duree = 1.4, repit = 4 }) -- le mur a gagné : les bois restent plantés dedans, puis sortent d'un coup
					P.pose(joueur, "mur")
					task.delay(1, o.jouerSon, "couine", h.Position, 1)
					o.jouerSon("os", h.Position, 1)
					return
				end
				for j, s in m.intrus do
					local hj = racine(j)
					if s == "actif" and hj and not etat[j].cache and (hj.Position - h.Position).Magnitude < 5.5 and P.degats(j, 2, h.Position) then
						o.effetClient:FireClient(joueur, "frappe", true)
					end
				end
				task.wait(0.05)
			end
			if o.manche() == m and m.proprio == joueur then
				o.vitesseProprio()
			end
		end)
		return true
	end
	function CERF.piege(joueur, h, _, m)
		if #m.pieges >= CONFIG.PiegesMax then
			o.alerte({ joueur }, "Tous tes pièges sont posés (" .. CONFIG.PiegesMax .. ")", nil, 1.8)
			return false
		end
		local sol = V(h.Position.X, hauteurSol(h.Position), h.Position.Z) + h.CFrame.LookVector * V(3, 0, 3)
		local base = o.creerPart({ Name = "Piege", Size = V(0.2, 3, 3), CFrame = CFrame.new(sol + V(0, 0.1, 0)) * DEBOUT, Color = rgb(70, 66, 80), Material = M.Metal, Shape = Cy, CanCollide = false }, m.maison.dossier)
		for k = 0, 9 do
			local a = k * math.pi / 5
			local dent = Instance.new("WedgePart")
			dent.Size, dent.Color, dent.Material = V(0.18, 0.7, 0.4), rgb(176, 172, 190), M.Metal
			dent.Anchored, dent.CanCollide = true, false
			dent.CFrame = CFrame.new(sol + V(math.cos(a) * 1.4, 0.45, math.sin(a) * 1.4)) * CFrame.Angles(0, -a + math.pi / 2, 0)
			dent.Parent = base
		end
		o.creerPart({ Name = "Plaque", Size = V(0.1, 0.9, 0.9), CFrame = CFrame.new(sol + V(0, 0.25, 0)) * DEBOUT, Color = ROUGE, Material = M.Neon, Shape = Cy, CanCollide = false }, base)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = "Piège à loup", "Désamorcer"
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 1.6, 6, false
		prompt.Parent = base
		o.brancher(prompt, function(autre)
			local k = table.find(m.pieges, base)
			if k and m.intrus[autre] == "actif" then
				table.remove(m.pieges, k)
				base:Destroy()
				o.jouerSon("metal", sol, 0.7)
				o.gagner(autre, 5, "piege")
			end
		end)
		table.insert(m.pieges, base)
		o.jouerSon("metal", sol, 0.6)
		P.pose(joueur, "piege")
		return true
	end
	function CERF.cadenas(joueur, h, _, m) -- enchaîne le butin le plus proche
		local proche, d = nil, 16
		for _, objet in m.butins do
			if objet.Parent and not objet:GetAttribute("Protege") and (objet.Position - h.Position).Magnitude < d then
				proche, d = objet, (objet.Position - h.Position).Magnitude
			end
		end
		if not proche then
			o.alerte({ joueur }, "Aucun objet à enchaîner ici", nil, 1.8)
			return false
		end
		proche:SetAttribute("Protege", true)
		proche.ProximityPrompt.HoldDuration = CONFIG.CadenasForce
		local chaine = Instance.new("Model")
		chaine.Name = "Chaine"
		for _, angle in { 45, -45 } do
			for k = -3, 3 do
				o.creerPart({ Name = "Maillon", Size = V(0.5, 0.26, 0.2), CFrame = proche.CFrame * CFrame.Angles(0, 0, math.rad(angle)) * CFrame.new(k * 0.52, 0, -0.95), Color = rgb(150, 146, 164), Material = M.Metal, CanCollide = false }, chaine)
			end
		end
		o.creerPart({ Name = "Cadenas", Size = V(0.7, 0.7, 0.3), CFrame = proche.CFrame * CFrame.new(0, 0, -1.1), Color = ROUGE, Material = M.Metal, CanCollide = false }, chaine)
		chaine.Parent = proche
		o.jouerSon("metal", proche.Position, 0.9)
		P.pose(joueur, "cadenas")
		task.delay(CONFIG.CadenasDuree, function()
			if chaine.Parent then
				chaine:Destroy()
				proche:SetAttribute("Protege", nil)
				proche.ProximityPrompt.HoldDuration = 0.5
			end
		end)
		return true
	end
	local function regard(joueur, allume)
		local corps = o.corpsDe(joueur)
		for _, p in corps and corps.Details:GetChildren() or {} do
			if p.Name == "Eyes" then
				p.Color, p.Material = allume and rgb(255, 26, 34) or NOIR, allume and M.Neon or M.SmoothPlastic
				local lueur = p:FindFirstChildOfClass("PointLight")
				if lueur then
					lueur.Enabled = allume
				end
			end
		end
	end
	local function finEmbuscade(joueur)
		if joueur:GetAttribute("Embuscade") then
			joueur:SetAttribute("Embuscade", nil)
			regard(joueur, true)
		end
	end
	function CERF.embuscade(joueur) -- yeux éteints, pas muets : le prochain coup fait le double
		joueur:SetAttribute("EmbuscadeFin", workspace:GetServerTimeNow() + CONFIG.EmbuscadeDuree)
		joueur:SetAttribute("Embuscade", true)
		P.pose(joueur, "embuscade")
		regard(joueur, false)
		task.delay(CONFIG.EmbuscadeDuree, finEmbuscade, joueur)
		return true
	end
	function P.puissanceCoup(joueur) -- dégâts du coup de hache
		local surprise = joueur:GetAttribute("Embuscade") == true
		return surprise and 4 or 2, function()
			finEmbuscade(joueur)
		end
	end

	function RATON.Carry(joueur, h, e)
		e.force, e.endurance = os.clock() + 6, 100
		o.eclat(h.Position, { rgb(255, 170, 60) }, 20, { lumineux = true, taille = 0.4 })
		return true
	end
	function RATON.Sneak(joueur, h)
		local corps = o.corpsDe(joueur)
		o.eclat(h.Position, { VIOLET, NOIR }, 30, { taille = 0.6, vitesse = 7 })
		if corps then
			o.voiler(corps, true)
			joueur:SetAttribute("Ombre", true)
			task.delay(5, function()
				joueur:SetAttribute("Ombre", nil)
				local m = o.manche()
				if corps.Parent and m and m.intrus[joueur] ~= "aterre" then
					o.voiler(corps, false)
				end
			end)
		end
		return true
	end
	function RATON.Brain(joueur, _, _, m)
		local liste = {}
		for _, objet in m.butins do
			if objet.Parent then
				table.insert(liste, objet)
			end
		end
		o.effetClient:FireClient(joueur, "reperage", liste)
		return true
	end
	function RATON.Chaos(joueur, h, _, m) -- hurle au mégaphone : trois faux bruits, et le cerf sursaute s'il est tout près
		joueur:SetAttribute("Geste", os.clock())
		o.jouerSon("sifflet", h.Position, 1)
		o.jouerSon("couine", h.Position, 1)
		if m.proprio then
			for k = 1, 3 do
				task.delay(k * 0.6, function()
					if o.manche() == m and m.proprio then
						local p = o.centre(math.random(1, CONFIG.Colonnes * CONFIG.Rangees)) + V(0, 3, 0)
						o.jouerSon("verre", p, 0.8)
						o.effetClient:FireClient(m.proprio, "leurre", p)
						m.proprio:SetAttribute("Bruit", os.clock())
					end
				end)
			end
			local hp = racine(m.proprio)
			if hp and (hp.Position - h.Position).Magnitude < 14 and os.clock() > m.repit then
				o.sonner(m.proprio, hp, { duree = 1.2, repit = 6 })
			end
		end
		return true
	end

	function P.pouvoir(joueur, n)
		local m, e, h = o.manche(), etat[joueur], racine(joueur)
		if not (m and e and h) or m.finie or e.cache then
			return
		end
		local cerf = m.proprio == joueur
		if cerf and (os.clock() < m.reveil or os.clock() < m.sonne) or not cerf and (m.intrus[joueur] ~= "actif" or n ~= 1) then
			return
		end
		local def = cerf and CONFIG.CapacitesCerf[n] or not cerf and CONFIG.Classes[joueur:GetAttribute("Classe")]
		if not def then
			return
		end
		e.recharges = e.recharges or {}
		if os.clock() < (e.recharges[n] or 0) then
			return
		end
		if (cerf and CERF[def.id] or RATON[def.id])(joueur, h, e, m) then
			e.recharges[n] = os.clock() + def.recharge
			joueur:SetAttribute("Recharge" .. n, workspace:GetServerTimeNow() + def.recharge)
		end
	end

	---------------------------------------------------------------- Le cerf joué par l'ordinateur

	-- Pour les règles, c'est un joueur comme un autre : une table avec les mêmes noms (Character, GetAttribute, DisplayName…). Ses attributs sont
	-- posés sur son corps, où le script client les lit (étiquette « CerfBot »). Il ne triche pas : il voit devant lui, il entend, il se souvient.
	local PathfindingService = game:GetService("PathfindingService")
	function P.creerBot()
		local modele = Instance.new("Model")
		modele.Name = "CerfBot"
		local h = o.creerPart({ Name = "HumanoidRootPart", Size = V(2, 2, 1), Position = V(0, -200, 0), Transparency = 1, Anchored = false }, modele)
		local tete = o.creerPart({ Name = "Head", Size = V(1, 1, 1), Position = V(0, -198.4, 0), Transparency = 1, Anchored = false, CanCollide = false, Massless = true }, modele)
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = h, tete, tete
		local humain = Instance.new("Humanoid")
		humain.RigType, humain.HipHeight, humain.RequiresNeck = Enum.HumanoidRigType.R15, 2, false -- ni jambes ni cou : le corps qu'on voit est posé dessus
		humain.DisplayDistanceType, humain.Parent = Enum.HumanoidDisplayDistanceType.None, modele
		modele.PrimaryPart, modele.Parent = h, workspace
		h:SetNetworkOwner(nil)
		modele:AddTag("CerfBot")
		modele:SetAttribute("Classe", "Carry")
		local bot = { Character = modele, DisplayName = "Le cerf", Name = "CerfBot", UserId = 0, Parent = modele }
		function bot.GetAttribute(_, nom)
			return modele:GetAttribute(nom)
		end
		function bot.SetAttribute(_, nom, valeur)
			modele:SetAttribute(nom, valeur)
		end
		function bot.entendre() end -- ce que le serveur dirait à l'écran du cerf ; P.piloter l'écoute
		etat[bot] = { equipe = {}, stock = {}, passes = {}, endurance = 100, prochainBruit = 0, etape = 99 }
		return bot
	end
	function P.retirerBot(bot)
		etat[bot] = nil
		bot.Parent = nil
		bot.Character:Destroy()
	end

	-- `lieux` : où il fait sa ronde.
	function P.piloter(bot, m, lieux)
		local R, palier = { patience = CONFIG.BotCerf.patience }, -1
		local function doser() -- plus la partie avance, plus il est dangereux
			local d = m.diff
			local c = math.clamp(math.max(m.livres / m.quota, 1 - (m.fin - os.clock()) / d.duree), 0, 1)
			c = d.cerf[1] + (d.cerf[2] - d.cerf[1]) * c
			if math.abs(c - palier) > 0.05 then
				palier = c
				for nom, b in CONFIG.BotCerf.crescendo do
					R[nom] = b[1] + (b[2] - b[1]) * c
				end
				P.elan = R.vitesse + d.vitesse
				o.vitesseProprio()
			end
		end
		doser()
		local h, humain = racine(bot), bot.Character:FindFirstChildOfClass("Humanoid")
		local chemin = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 6, AgentCanJump = true })
		local portes = {}
		for _, p in m.maison.dossier:GetChildren() do
			if p.Name == "Porte" and p:FindFirstChildOfClass("ProximityPrompt") then
				table.insert(portes, p)
				local passe = Instance.new("PathfindingModifier") -- une porte fermée n'arrête pas son chemin : il l'ouvre
				passe.PassThrough, passe.Parent = true, p
			end
		end
		local proie, vueA, piste, pause = nil, -math.huge, nil, 0 -- qui il chasse, quand il l'a vu, où il va voir, jusqu'à quand il ne fait rien
		local ronde, cachette, capture, charge = nil, nil, nil, 0
		local traque, fuite, ruse = nil, V(0, 0, 0), 0 -- pièces à fouiller après l'avoir perdu, vers où il filait, prochaine ruse permise
		bot.entendre = function(nom, a)
			local p = nom == "leurre" and a or nom == "bruit" and a and a:FindFirstChild("HumanoidRootPart") and a.HumanoidRootPart.Position or nom == "traces" and a[#a]
			if p then -- un bruit donne une direction, pas une position exacte
				-- Les bruits se font concurrence : il garde sa piste, sauf si c'est le même raton, un bruit plus proche, ou s'il n'entend plus rien depuis un moment.
				-- Déjà en route, il ne se remet pas à réfléchir : sinon un raton qui court le ferait hésiter à chaque pas.
				local t, source = os.clock(), nom == "bruit" and a or nil
				if not piste or source and source == piste[3] or t > (piste[4] or 0) + R.patience or (p - h.Position).Magnitude < (piste[1] - h.Position).Magnitude then
					piste = { p + (nom == "bruit" and V(math.random(-6, 6), 0, math.random(-6, 6)) or V(0, 0, 0)), piste and math.max(piste[2], t) or t + R.reaction, source, t }
				end
			elseif nom == "frappe" and a then
				pause = os.clock() + R.repit -- il savoure son coup : le temps de filer
			end
		end

		local function degage(vers, perso) -- rien entre ses yeux et ce point
			local filtre = RaycastParams.new()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { bot.Character, perso }, true
			local yeux = h.Position + V(0, 1.6, 0)
			return workspace:Raycast(yeux, vers - yeux, filtre) == nil
		end
		local function regarder()
			local meilleur, distance = nil, math.huge
			for j, s in m.intrus do
				local hj, e = racine(j), etat[j]
				if s == "actif" and hj and e and not e.cache and not j:GetAttribute("Ombre") and hj.Position.Z > LIMITE + 1 then
					local d = hj.Position - h.Position
					local portee = j:GetAttribute("Allure") == "discret" and CONFIG.PorteeDiscret or R.vue
					if d.Magnitude < math.min(portee, distance) and (d.Magnitude < 8 or d.Unit:Dot(h.CFrame.LookVector) > 0.25) and degage(hj.Position, j.Character) then
						meilleur, distance = j, d.Magnitude
					end
				end
			end
			return meilleur, distance
		end

		local points, rang, but, calculeA = {}, 1, nil, 0
		local bloqueA, bloqueP = os.clock(), h.Position
		local function aller(p) -- renvoie vrai quand il y est, faux s'il n'y a pas de chemin
			local t = os.clock()
			p = V(math.clamp(p.X, -62, 62), p.Y, math.max(p.Z, LIMITE + 4))
			if (h.Position - p).Magnitude < 5 then
				return true
			end
			if not but or (p - but).Magnitude > 4 or t > calculeA + 5 then
				but, calculeA = p, t
				local ok = pcall(chemin.ComputeAsync, chemin, h.Position, p)
				if not ok or chemin.Status ~= Enum.PathStatus.Success then
					points = {}
					return false
				end
				points, rang = chemin:GetWaypoints(), 2
			end
			while points[rang] and ((points[rang].Position - h.Position) * V(1, 0, 1)).Magnitude < 2.4 do
				rang += 1
			end
			local w = points[rang]
			if not w then
				but = nil
				return #points > 0
			end
			humain.Jump = w.Action == Enum.PathWaypointAction.Jump
			humain:MoveTo(w.Position)
			if (h.Position - bloqueP).Magnitude > 3 then
				bloqueA, bloqueP = t, h.Position
			elseif t > bloqueA + 1.2 and humain.WalkSpeed > 0 then -- coincé contre un meuble : il saute et recalcule ; s'il insiste, on le pose au point suivant
				humain.Jump, but = true, nil
				if t > bloqueA + 4 then
					bot.Character:PivotTo(CFrame.new(w.Position + V(0, 4, 0)) * h.CFrame.Rotation)
					bloqueA = t
				end
			end
			return nil
		end
		local function capacite(n, chance)
			if math.random() < chance then
				P.pouvoir(bot, n)
			end
		end
		local function ouvrir() -- seulement les portes sur son chemin : passer à côté d'une porte ne l'ouvre pas
			local but2 = points[rang + 1] or points[rang]
			local sens = but2 and (but2.Position - h.Position) * V(1, 0, 1) or h.CFrame.LookVector * V(1, 0, 1)
			if sens.Magnitude < 0.5 then
				return
			end
			sens = sens.Unit
			for _, porte in portes do
				local prompt = porte:FindFirstChildOfClass("ProximityPrompt")
				local d = porte.Position - h.Position
				local avant = d:Dot(sens)
				local cote = ((d - sens * avant) * V(1, 0, 1)).Magnitude
				if prompt and prompt.ActionText == "Ouvrir" and math.abs(d.Y) < 5 and avant > 0 and avant < 6 and cote < 3 and h.AssemblyLinearVelocity.Magnitude > 4 and o.actions[prompt] then
					o.actions[prompt](bot)
				end
			end
		end

		local function fouiller(t, chance) -- une cachette tout près, s'il y en a une
			local pres = {}
			for _, a in m.maison.armoires do
				local ecart = a.Position - h.Position
				if ecart.Magnitude < 18 and math.abs(ecart.Y) < 6 then
					table.insert(pres, a)
				end
			end
			cachette = pres[1] and math.random() < chance and { pres[math.random(#pres)], t + 7 } or nil
			return cachette ~= nil
		end
		local function voisines(vers) -- les deux pièces les plus proches de là où il filait
			local vise, choix = h.Position + (vers.Magnitude > 1 and vers.Unit * 18 or V(0, 0, 0)), {}
			for _, l in lieux do
				if (l - h.Position).Magnitude > 8 then
					table.insert(choix, l)
				end
			end
			table.sort(choix, function(a, b)
				return (a - vise).Magnitude < (b - vise).Magnitude
			end)
			return choix[1], choix[2]
		end

		local function agir(t)
			-- 1. Un raton à terre : il va le ramasser. Même délai qu'un joueur, le temps qu'un copain arrive.
			local gisant, loin = nil, 70
			for j, s in m.intrus do
				local e = etat[j]
				local d = s == "aterre" and e and e.aTerre and (e.aTerre.Position - h.Position).Magnitude or math.huge
				if d < loin then
					gisant, loin = e.aTerre, d
				end
			end
			if gisant then
				local prompt = gisant:FindFirstChildOfClass("ProximityPrompt")
				if loin > 6 then
					capture = nil
					if aller(gisant.Position) ~= false then
						return
					end
				else
					humain:MoveTo(h.Position)
					capture = capture or t
					if t > capture + (prompt and prompt.HoldDuration or 1.3) + 0.4 and prompt and o.actions[prompt] then
						capture, pause = nil, t + R.repit
						o.actions[prompt](bot)
					end
					return
				end
			end
			capture = nil

			-- 2. Il en voit un : il fonce, il frappe.
			local vu, d = regarder()
			if vu then
				if proie ~= vu then
					pause = math.max(pause, t + R.reaction)
					if t > vueA + 8 then
						o.rugir(h.Position)
					end
				end
				proie, vueA, piste, cachette, ronde = vu, t, nil, nil, nil
				local cible = racine(vu).Position
				fuite, traque = racine(vu).AssemblyLinearVelocity * V(1, 0, 1), nil
				local devant = cible + fuite * math.min(d / 40, 0.5) -- il coupe la route au lieu de courir derrière
				if t < pause then
					humain:MoveTo(h.Position)
				elseif d < CONFIG.PorteeFrappe * 0.8 then
					h.CFrame = CFrame.lookAt(h.Position, V(cible.X, h.Position.Y, cible.Z))
					humain:MoveTo(cible)
					o.frapper(bot)
				else
					if d < 30 and math.abs(cible.Y - h.Position.Y) < 4 then
						humain:MoveTo(devant) -- en ligne droite : rien ne le gêne
						if d > 13 and math.random() < R.charge and t > (etat[bot].recharges[2] or 0) then
							P.pouvoir(bot, 2)
							charge = t + 1.25 -- lancé, il ne tourne plus : on l'esquive, et le mur l'assomme
							humain:MoveTo(h.Position + (devant - h.Position).Unit * 60)
						end
					else
						aller(cible)
					end
				end
				piste = { cible, t, vu.Character, t }
				return
			end
			if t < pause then
				humain:MoveTo(h.Position)
				return
			end

			-- 3. Il l'a perdu, ou il a entendu quelque chose : il va voir, et ouvre parfois une cachette tout près.
			if piste and t > piste[2] then
				local reste = (piste[1] - h.Position).Magnitude
				if not proie and t > ruse and reste > 14 and reste < 45 then -- il a entendu sans être vu : parfois, il se tait et vient quand même
					ruse = t + 10
					capacite(5, R.ruse)
				end
				local arrive = aller(piste[1])
				if arrive == nil and t < piste[2] + 14 then
					return
				end
				local poursuivait = proie ~= nil and t < vueA + 14
				piste, proie, pause = nil, nil, t + (poursuivait and 0.3 or 0.7)
				traque = poursuivait and { fin = t + CONFIG.BotCerf.traque, voisines(fuite) } or nil
				if not fouiller(t, poursuivait and R.fouille or R.fouille / 2) and not poursuivait then
					capacite(1, 0.5)
				end
				return
			end
			if cachette then
				local placard = cachette[1]
				if (placard.Position - h.Position).Magnitude < 8 then
					humain:MoveTo(h.Position)
					P.pose(bot, "flair")
					pause = t + 1
					cachette = nil
					task.delay(0.8, function()
						if o.manche() == m and not m.finie then
							o.jouerSon("porte", placard.Position, 0.9)
							o.surArmoire(bot, placard)
						end
					end)
				elseif aller(placard.Position + (placard:GetAttribute("Sortie") or V(-1, 0, 0)) * 4) == false or t > cachette[2] then
					cachette = nil
				end
				return
			end

			-- Il ne lâche pas l'affaire : il passe les pièces vers lesquelles sa proie filait.
			if traque then
				local arrive = traque[1] and aller(traque[1])
				if not traque[1] or t > traque.fin then
					traque = nil
				elseif arrive ~= nil then
					table.remove(traque, 1)
					pause = t + (arrive and 0.5 or 0.1)
					if arrive then
						fouiller(t, R.fouille / 2)
					end
				end
				return
			end

			-- 4. Sa ronde : souvent vers ce qu'il reste à voler, parfois vers les cages.
			if not ronde then
				local restes, enCage = {}, false
				for _, b in m.butins do
					if b.Parent == m.maison.dossier and b.ProximityPrompt.Enabled then
						table.insert(restes, b.Position)
					end
				end
				for _, s in m.intrus do
					enCage = enCage or s == "cage"
				end
				local tirage = math.random()
				ronde = enCage and #m.ordre > 1 and tirage < 0.3 and V(16, o.CAVE + 1, 8) or #restes > 0 and tirage < 0.65 and restes[math.random(#restes)] or lieux[math.random(#lieux)]
			end
			local arrive = aller(ronde)
			if arrive ~= nil then
				ronde, pause = nil, t + (arrive and 0.6 + math.random() * 1.6 or 0.2)
				if arrive then
					capacite(4, 0.35)
					capacite(3, 0.3)
					capacite(5, 0.12)
				end
			end
		end

		while o.manche() == m and not m.finie and not m.victoire and h.Parent do -- victoire : il est dans le film
			local t = os.clock()
			if t < m.reveil or t < m.sonne then
				bloqueA = t
			elseif t > charge then
				doser()
				ouvrir()
				agir(t)
			end
			task.wait(0.1)
		end
		if not h.Parent then
			bot.Parent = nil -- tombé hors du monde : comme un joueur qui part
		end
	end

	---------------------------------------------------------------- Triche

	-- Un joueur ne peut pas avancer plus vite que son budget : 36 studs par seconde (le sprint le plus rapide en fait 26), 60 d'avance
	-- pour la charge du cerf et les à-coups du réseau. Au-delà, il revient à sa dernière place sûre. Renvoie faux dans ce cas.
	-- shortcut: ne voit ni les murs traversés ni le vol lent ; ajouter un rayon entre deux positions si des tricheurs passent les murs.
	function P.controler(joueur)
		local m, e, h = o.manche(), etat[joueur], racine(joueur)
		if type(joueur) == "table" or not (m and e and h) or m.finie or m.intrus[joueur] ~= "actif" and m.proprio ~= joueur then -- le bot : c'est nous qui le bougeons
			return true
		end
		local t = os.clock()
		if h.Anchored or not e.sur then -- ancré : seul le serveur le déplace
			e.sur, e.surTemps = h.CFrame, t
			return true
		end
		local permis = (e.credit or 60) + (t - e.surTemps) * 36
		if t > (e.grace or 0) then
			permis = math.min(permis, 60)
		end
		local fait = ((h.Position - e.sur.Position) * V(1, 0, 1)).Magnitude
		e.surTemps = t
		if fait > permis then
			e.credit = permis
			joueur.Character:PivotTo(joueur.Character:GetPivot() - (h.Position - e.sur.Position))
			return false
		end
		e.credit, e.sur = permis - fait, h.CFrame
		return true
	end

	---------------------------------------------------------------- Qui est le cerf ?

	-- Ticket d'abord ; sinon les volontaires, puis ceux qui ne l'ont pas été depuis le plus longtemps. Jamais deux fois de suite si on peut l'éviter.
	function P.choisirCerf(joueurs, etats, numero, rng)
		local meilleur, score = 1, -math.huge
		for k, j in joueurs do
			local e = etats[j]
			local attente = e.dernierCerf and math.min(numero - e.dernierCerf, 8) or 8
			local s = attente + rng:NextNumber() + (e.preference == "cerf" and 6 or e.preference == "raton" and -6 or 0)
			s += (attente == 1 and -15 or 0) + ((e.stock.ticket or 0) > 0 and 100 or 0)
			if s > score then
				meilleur, score = k, s
			end
		end
		return meilleur
	end

	---------------------------------------------------------------- Vie de la manche

	function P.preparerJoueur(joueur, raton)
		local e = etat[joueur]
		e.sac, e.recharges, e.entrave, e.force, e.elan, e.invulnerable, e.v = {}, {}, 0, 0, 0, 0, nil
		e.vie, e.poursuite = CONFIG.Vies, 0
		joueur:SetAttribute("Vie", raton and e.vie or nil)
		joueur:SetAttribute("Statut", raton and "actif" or nil)
		joueur:SetAttribute("Embuscade", nil)
		joueur:SetAttribute("Ombre", nil)
		for n = 1, 5 do
			joueur:SetAttribute("Recharge" .. n, nil)
		end
		majSac(joueur)
	end

	-- Dix fois par seconde.
	local prochaineTrace = 0
	function P.tic()
		local m, t = o.manche(), os.clock()
		for j in m.intrus do -- avant tout le reste : une livraison ne compte pas depuis une position refusée
			P.controler(j)
		end
		if m.proprio then
			P.controler(m.proprio)
		end
		local hp = m.proprio and racine(m.proprio)
		if hp and hp.Position.Z < LIMITE and hp.Position.Y > -60 then -- les camionnettes sont aux ratons
			m.proprio.Character:PivotTo(CFrame.new(math.clamp(hp.Position.X, -38, 38), hp.Position.Y, LIMITE + 5) * hp.CFrame.Rotation)
			o.alerte({ m.proprio }, "Ça pue trop par là. Garde ta maison !", nil, 1.6)
		end
		local tracer = t > prochaineTrace
		if tracer then
			prochaineTrace = t + 0.6
			while m.traces[1] and t - m.traces[1][2] > CONFIG.Lieux[m.lieu].traces do
				table.remove(m.traces, 1)
			end
		end
		local libres, plusProche = 0, math.huge
		for j, s in m.intrus do
			if j.Parent then
				j:SetAttribute("Statut", s)
			end
			libres += (s == "actif" or s == "aterre") and 1 or 0
			local h, e = racine(j), etat[j]
			if e then
				j:SetAttribute("Poursuite", s == "actif" and t < (e.poursuite or 0) or nil) -- lance la musique de poursuite
			end
			if s == "actif" and h and e then
				e.derniereposition = h.Position
				local v = P.vitesse(j)
				if v ~= e.v then
					e.v = v
					o.vitesse(j, v)
				end
				if hp then
					local d = (h.Position - hp.Position).Magnitude
					-- Caché dans une armoire : le cerf ne sent rien. Discret : seulement de tout près.
					if not e.cache and (j:GetAttribute("Allure") ~= "discret" or d < CONFIG.PorteeDiscret) then
						plusProche = math.min(plusProche, d)
					end
					-- Poursuite : tous deux courent, proches et au même étage. Elle retombe après trois secondes ; une embuscade reste muette.
					if d < 30 and not e.cache and math.abs(h.Position.Y - hp.Position.Y) < 9 and h.AssemblyLinearVelocity.Magnitude > 10 and hp.AssemblyLinearVelocity.Magnitude > 10 and not m.proprio:GetAttribute("Embuscade") then
						e.poursuite, m.poursuite = t + 3, t + 3
					end
				end
				if tracer and h.AssemblyLinearVelocity.Magnitude > 3 and j:GetAttribute("Allure") ~= "discret" and h.Position.Z > LIMITE then
					table.insert(m.traces, { V(h.Position.X, hauteurSol(h.Position) + 0.08, h.Position.Z), t })
				end
				for k = #m.pieges, 1, -1 do
					local p = m.pieges[k]
					local ecart = h.Position - p.Position
					if math.abs(ecart.Y) < 6 and (ecart * V(1, 0, 1)).Magnitude < 1.9 and P.degats(j, 1, nil) then
						table.remove(m.pieges, k)
						p:Destroy()
						e.entrave = t + CONFIG.PiegeDuree
						o.jouerSon("metal", h.Position, 1)
						o.alerte({ j }, "CLAC ! Un piège à loup", ROUGE, 2)
						if m.proprio then
							o.effetClient:FireClient(m.proprio, "leurre", h.Position)
							o.alerte({ m.proprio }, "Un raton est pris dans ton piège !", ROUGE, 2.5)
						end
					end
				end
				if #e.sac > 0 and h.Position.Y > -5 and ((h.Position - ZONE) * V(1, 0, 1)).Magnitude < 9.5 then
					livrer(j, e, m)
				end
			end
		end
		tableau:SetAttribute("Libres", libres)
		if m.proprio and m.proprio.Parent then
			m.proprio:SetAttribute("Pieges", #m.pieges)
			m.proprio:SetAttribute("Poursuite", t < (m.poursuite or 0) or nil)
			m.proprio:SetAttribute("Proximite", plusProche < 14 and 3 or plusProche < 28 and 2 or plusProche < 48 and 1 or 0)
		end
	end

	-- Fin de manche : les corps à terre se relèvent, les sacs se vident.
	function P.ranger(joueur)
		reveler(joueur)
		local e = etat[joueur]
		if e then
			for _, objet in e.sac or {} do
				objet:Destroy()
			end
			e.sac = {}
		end
		for _, nom in { "Vie", "Statut", "Sac", "SacMax", "Embuscade", "EmbuscadeFin", "DeboutA", "Pose", "Reveil", "Poursuite", "Ombre", "Proximite", "Pieges", "Recharge1", "Recharge2", "Recharge3", "Recharge4", "Recharge5" } do
			joueur:SetAttribute(nom, nil)
		end
	end

	return P
end
