-- Trash Bandits — tout le décor construit en blocs : la place, et le kit de meubles de la maison (à la fin). À mettre dans ServerScriptService (ModuleScript nommé Hub).
-- La place est une vraie décharge, de nuit, fermée par des conteneurs empilés. Quatre lieux autour du feu : la boutique (garage) à gauche, l'atelier à droite,
-- le club derrière à gauche, et au fond le départ : le portail et le camion, sous la grande enseigne rouge. Violet : boutique et portail. Orange : tout ce qui éclaire.
-- Le script Maison lui passe ses outils dans `o` ; renvoie { cercle, compte = étiquette du portail, classement = étiquette du panneau }.
local function place(o)
	local rgb, M, V, HUB = o.rgb, Enum.Material, Vector3.new, o.HUB
	local Cy, Bo = Enum.PartType.Cylinder, Enum.PartType.Ball
	local VIOLET, ROUGE, NOIR, ROUILLE, TOLE = rgb(132, 86, 190), rgb(140, 32, 32), rgb(26, 24, 25), rgb(112, 70, 48), rgb(104, 102, 98)
	local DEBOUT = CFrame.Angles(0, 0, math.rad(90))
	local rng = Random.new(21)
	local d = Instance.new("Folder")
	d.Name = "Hub"

	local function b(taille, cf, couleur, matiere, forme, nom)
		local p = o.bloc(d, taille, cf.Position, couleur, matiere, nom or "Hub", forme)
		p.CFrame = cf
		return p
	end
	local function ici(x, y, z, angle)
		return CFrame.new(HUB + V(x, y, z)) * CFrame.Angles(0, math.rad(angle or 0), 0)
	end
	local function neon(taille, cf, couleur, portee)
		local p = b(taille, cf, couleur, M.Neon)
		p.CastShadow = false
		if portee then
			o.lumiere(p, portee, 0.9, couleur)
		end
		return p
	end

	local function sacs(x, z, n, rayon)
		for k = 1, n do
			local h = k > n * 0.65 and 2.4 or 0.9
			local s = 1.8 + rng:NextNumber(0, 1)
			b(V(s, s * 0.8, s), ici(x + rng:NextNumber(-rayon, rayon) / h, h, z + rng:NextNumber(-rayon, rayon) / h) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), rng:NextNumber(-0.4, 0.4)), k % 4 == 0 and rgb(134, 106, 74) or k % 4 == 1 and rgb(58, 62, 60) or rgb(34, 34, 36), k % 4 == 0 and M.Cardboard or M.Rubber)
		end
	end
	local function pneus(x, z, n)
		for k = 0, n - 1 do
			b(V(0.9, 3, 3), ici(x + rng:NextNumber(-0.2, 0.2), 0.45 + k * 0.9, z) * DEBOUT, k % 2 == 0 and NOIR or rgb(40, 39, 40), M.Rubber, Cy)
		end
	end
	local function benne(cf)
		b(V(10, 5, 5), cf * CFrame.new(0, 2.8, 0), rgb(62, 78, 70), M.CorrodedMetal)
		b(V(10.5, 0.5, 5.5), cf * CFrame.new(0, 5.4, 0), rgb(48, 58, 54), M.CorrodedMetal)
		b(V(9.6, 0.4, 4.6), cf * CFrame.new(0, 5.6, 0), NOIR)
		b(V(10, 0.35, 5), cf * CFrame.new(0, 7.8, 3.2) * CFrame.Angles(math.rad(-68), 0, 0), rgb(48, 58, 54), M.CorrodedMetal)
		for _, x in { -4.2, 4.2 } do
			b(V(0.5, 1, 1), cf * CFrame.new(x, 0.5, -1.8), NOIR, nil, Cy)
		end
	end
	local BOIS = { rgb(92, 70, 54), rgb(74, 57, 46), rgb(106, 82, 62), rgb(64, 52, 46) }
	local POUTRE, FER, BETON = rgb(54, 42, 38), rgb(58, 56, 66), rgb(92, 88, 100)
	local CHAUD = rgb(255, 176, 92) -- toutes les ampoules
	local ROUGE_C, BLEU_C, VIOLET_C, VERT_C, ORANGE_C, GRIS_C = rgb(116, 40, 44), rgb(46, 62, 96), rgb(76, 62, 104), rgb(50, 76, 70), rgb(138, 76, 46), rgb(82, 80, 94)
	local CREME, OR = rgb(226, 214, 212), rgb(236, 176, 62)
	local OSWALD = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold)
	local LIEUX = o.LIEUX
	local function lieu(nom, angle)
		return ici(LIEUX[nom].X, 0, LIEUX[nom].Z, angle)
	end
	local function auSol(taille, x, y, z, angle, couleur, matiere, forme)
		local p = b(taille, ici(x, y, z, angle) * (forme and DEBOUT or CFrame.identity), couleur, matiere, forme)
		p.CastShadow, p.CanCollide = false, false
		return p
	end
	local function sansCorps(p) -- vu, jamais touché
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
		return p
	end

	---------------------------------------------------------------- Sol : béton mouillé, fissures, flaques, ordures

	local hasard = Random.new(11) -- à part : le reste du décor ne bouge pas quand on retouche le sol
	local function entre(p, q)
		return hasard:NextNumber(p, q)
	end
	for l = 0, 7 do
		local z, x = -28 + l * 10, -46 + l % 2 * 4
		while x < 46 do
			local large = math.min(rng:NextNumber(10, 15), 50 - x)
			local cx, haut, angle = x + large / 2, 0.08 + rng:NextNumber(0, 0.05), rng:NextNumber(-0.7, 0.7)
			local teinte = rgb(70, 66, 82):Lerp(rgb(50, 47, 62), rng:NextNumber())
			local matiere, genre = rng:NextNumber() < 0.4 and M.Asphalt or M.Concrete, entre(0, 1)
			if genre < 0.2 then -- la dalle a disparu : des planches récupérées à la place
				for k = 0, 4 do
					auSol(V(large - entre(0.3, 1.4), 0.2, 1.82), cx + entre(-0.3, 0.3), haut - entre(0, 0.04), z - 3.9 + k * 1.95, angle + entre(-1.4, 1.4), BOIS[(k + l) % 4 + 1], M.WoodPlanks)
				end
			elseif genre < 0.32 then -- deux tôles boulonnées
				for _, c in { -1, 1 } do
					auSol(V(large / 2 - 0.2, 0.2, 9.5), cx + c * large / 4, haut, z, angle, rgb(74, 74, 84):Lerp(rgb(104, 66, 46), entre(0, 0.5)), M.DiamondPlate)
					for _, q in { -4.3, 4.3 } do
						auSol(V(0.08, 0.5, 0.5), cx + c * (large / 2 - 0.7), haut + 0.12, z + q, 0, rgb(150, 146, 150), M.Metal, Cy)
					end
				end
			elseif genre < 0.56 then -- dalle éclatée : la boue remonte entre les morceaux
				local coupe = entre(0.35, 0.65)
				for k, q in { { -0.5 + coupe / 2, coupe, -0.25 }, { coupe / 2, 1 - coupe, -0.25 }, { -0.5 + (1 - coupe) / 2, 1 - coupe, 0.25 }, { (1 - coupe) / 2, coupe, 0.25 } } do
					auSol(V(large * q[2] - entre(0.4, 0.9), 0.2, entre(4.1, 4.6)), cx + q[1] * large, haut - entre(0, 0.05), z + q[3] * 9.75, angle + entre(-4, 4), teinte:Lerp(NOIR, k % 2 * 0.14), matiere).Reflectance = 0.04
				end
			else
				auSol(V(large - 0.25, 0.2, 9.75), cx, haut, z, angle, teinte, matiere).Reflectance = 0.06 -- luisante : il vient de pleuvoir
			end
			if rng:NextNumber() < 0.5 then -- fissure en quatre brisures
				local fx, fz, fa = cx + rng:NextNumber(-large / 3, large / 3), z - 4.7, rng:NextNumber(-30, 30)
				for _ = 1, 4 do
					local long = rng:NextNumber(1.4, 2.8)
					local dx, dz = math.sin(math.rad(fa)), math.cos(math.rad(fa))
					auSol(V(0.14, 0.03, long + 0.1), fx + dx * long / 2, haut + 0.11, fz + dz * long / 2, fa, rgb(24, 22, 30), M.Slate)
					fx, fz, fa = fx + dx * long, fz + dz * long, fa + rng:NextNumber(20, 55) * (rng:NextNumber() < 0.5 and -1 or 1)
				end
			end
			x += large
		end
	end
	for k, f in { { -8, 7, 13 }, { 6, 12, 9 }, { -14, -8, 8 }, { 20, 9, 10 }, { 3, -14, 9 }, { -27, 6, 8 }, { -4, 28, 11 }, { 32, 26, 8 } } do -- flaques : elles renvoient les lampes
		for q, r in { 1, 0.62, 0.5 } do -- trois ovales qui se chevauchent : un bord irrégulier, pas un rond
			auSol(V(0.1, f[3] * r, f[3] * r * (0.5 + (k + q) % 3 * 0.12)), f[1] + (q - 1) * (k % 2 * 2 - 1) * f[3] * 0.24, 0.22 + k * 0.004 + q * 0.001, f[2] + (q == 2 and 0.16 or q == 3 and -0.2 or 0) * f[3], f[1] * 9 + q * 50, rgb(34, 36, 58), M.Glass, Cy).Reflectance = 0.22
		end
	end
	for k = 1, 14 do -- terre et mousse au pied des conteneurs
		local c, t = k % 2 == 0 and -1 or 1, rng:NextNumber(5, 10)
		auSol(V(0.06, t, t * rng:NextNumber(0.45, 0.8)), c * rng:NextNumber(38, 46), 0.2 + k * 0.002, rng:NextNumber(-30, 40), rng:NextNumber(0, 360), k % 3 == 0 and rgb(50, 60, 44) or rgb(50, 42, 42), k % 3 == 0 and M.Grass or M.Mud, Cy)
	end
	for k = 0, 3 do -- flèches peintes, usées : de l'arrivée vers le portail
		for _, c in { -1, 1 } do
			auSol(V(0.7, 0.03, 3.2), -5.4 + c * 1, 0.235, 22 - k * 9, c * 42, rgb(196, 150, 58), M.Concrete).Transparency = 0.25 + k % 2 * 0.2
		end
	end
	for _, c in { -1, 1 } do -- traces de pneus : un camion est sorti par là
		for k = 0, 8 do
			auSol(V(0.9, 0.02, 3), 15 + c * 1.7 + math.sin(k * 0.35) * 2.4, 0.23, 34 - k * 3.4, math.deg(math.cos(k * 0.35) * -0.22), rgb(24, 22, 26), M.Mud).Transparency = 0.2
		end
	end
	for k = 1, 16 do -- mauvaises herbes dans les joints
		local x, z = entre(-40, 40), -33 + entre(0, 7) // 1 * 10
		for q = -1, 1 do
			local brin = auSol(V(0.12, entre(0.7, 1.5), 0.3), x + q * 0.22, 0.6, z + entre(-0.2, 0.2), k * 50 + q * 40, k % 3 == 0 and rgb(92, 104, 56) or rgb(62, 84, 52), M.Grass)
			brin.CFrame *= CFrame.Angles(math.rad(q * 14), 0, math.rad(q * 16))
		end
	end
	for _, q in { { -17, 21 }, { 26, -2 } } do -- plaques d'égout, avec leurs barres
		auSol(V(0.06, 3.6, 3.6), q[1], 0.24, q[2], 0, rgb(52, 50, 58), M.Metal, Cy)
		for k = -2, 2 do
			auSol(V(2.8 - math.abs(k) * 0.5, 0.04, 0.24), q[1], 0.29, q[2] + k * 0.55, 0, rgb(96, 92, 100), M.Metal)
		end
	end
	for k = 0, 17 do -- pattes de raton : du portail au feu, puis à la boutique
		local versFeu = k < 9
		local t = versFeu and k / 9 or (k - 9) / 9
		local x, z = versFeu and 1 + math.sin(t * 5) or -3 - t * 12, versFeu and -21 + t * 18 or -4 - t * 3
		local angle, cote = versFeu and 0 or 75, k % 2 == 0 and -0.5 or 0.5
		auSol(V(0.04, 0.6, 0.75), x + cote, 0.25, z, angle, rgb(26, 22, 26), M.Mud, Cy)
		for q = -1, 1 do
			auSol(V(0.04, 0.22, 0.3), x + cote + q * 0.24, 0.25, z + 0.5, angle, rgb(26, 22, 26), M.Mud, Cy)
		end
	end
	for k = 1, 36 do -- papiers, cartons aplatis, canettes, éclats de bois
		local x, z, a = rng:NextNumber(-43, 43), rng:NextNumber(-27, 38), rng:NextNumber(0, 360)
		if k % 4 == 0 then
			auSol(V(0.8, 0.4, 0.4), x, 0.36, z, a, k % 8 == 0 and rgb(140, 60, 52) or rgb(150, 148, 142), M.Metal).Shape = Cy
		elseif k % 4 == 1 then
			auSol(V(rng:NextNumber(1.6, 3), 0.1, rng:NextNumber(1.4, 2.2)), x, 0.28, z, a, rgb(118, 92, 66), M.Cardboard)
		else
			auSol(V(rng:NextNumber(0.6, 1.2), 0.06, 0.8), x, 0.27, z, a, k % 4 == 2 and rgb(164, 158, 150) or rgb(80, 62, 50), k % 4 == 2 and M.Fabric or M.Wood)
		end
	end
	for _, q in { { -24, 12, 30 }, { 21, 12, 200 } } do -- cartons de pizza ouverts, une part oubliée
		auSol(V(2.4, 0.18, 2.4), q[1], 0.3, q[2], q[3], rgb(168, 138, 100), M.Cardboard)
		b(V(2.4, 0.14, 2.4), ici(q[1], 1.2, q[2], q[3]) * CFrame.new(0, 0, -1.55) * CFrame.Angles(math.rad(72), 0, 0), rgb(186, 160, 124), M.Cardboard).CanCollide = false
		auSol(V(0.08, 1.7, 1.7), q[1], 0.42, q[2], 0, rgb(206, 158, 78), M.Plaster, Cy)
	end

	---------------------------------------------------------------- Les conteneurs : ce sont les murs de la décharge

	-- 18 de long (axe X), 8,4 de haut, 7,6 de profond. `vu` : côtés visibles (-1, 1), nervurés. `portes` : bout où sont les portes.
	local function conteneur(cf, couleur, vu, portes)
		local sombre = couleur:Lerp(NOIR, 0.45)
		b(V(17.6, 7.8, 7.2), cf * CFrame.new(0, 4.2, 0), couleur, M.CorrodedMetal)
		for k = 0, 3 do
			b(V(0.6, 8.4, 0.6), cf * CFrame.new(k % 2 == 0 and -8.8 or 8.8, 4.2, k < 2 and -3.6 or 3.6), sombre, M.Metal)
		end
		for _, s in vu do
			for _, y in { 0.35, 8.1 } do
				b(V(17.2, 0.6, 0.5), cf * CFrame.new(0, y, s * 3.65), sombre, M.Metal)
			end
			for k = -4, 4 do
				sansCorps(b(V(1, 6.9, 0.3), cf * CFrame.new(k * 1.88, 4.2, s * 3.7), couleur:Lerp(NOIR, 0.2 + k % 2 * 0.06), M.Metal))
			end
		end
		if portes then
			for _, z in { -1, 1 } do
				b(V(0.25, 7.2, 3.1), cf * CFrame.new(portes * 8.9, 4.2, z * 1.65), couleur:Lerp(CREME, 0.08), M.CorrodedMetal)
				b(V(0.24, 7.4, 0.22), cf * CFrame.new(portes * 9.1, 4.2, z * 0.7), rgb(126, 122, 130), M.Metal)
			end
		end
	end
	local A, B2 = { 1 }, { -1, 1 }
	for _, c in { -- { x, étage, z, angle, couleur, faces, portes }
		-- Le fond, de part et d'autre du portail
		{ -18.4, 0, -37, 0, ROUGE_C, A }, { 18.4, 0, -37, 0, GRIS_C, A }, { -37, 0, -37, 0, BLEU_C, A }, { 37, 0, -37, 0, ORANGE_C, A },
		{ -26, 1, -37, 1.5, VIOLET_C, A }, { 27, 1, -37, -1, ROUGE_C, A }, { 44.6, 1, -36, 4, BLEU_C, A }, { -43.6, 1, -36.4, -3, GRIS_C, A },
		{ -33, 2, -37.4, 4, ORANGE_C, A }, { 33, 2, -37.4, -5, VIOLET_C, A }, { -52, 2, -30, 60, GRIS_C, A }, { 53, 2, -28, -62, BLEU_C, A },
		{ -52.4, 3, -8, 88, ROUILLE, A }, { -52, 2, 24, 92, GRIS_C, A }, { 52.6, 2, 30, -92, BLEU_C, A }, { 52.4, 3, 4, -93, GRIS_C, A }, { -52.4, 1, -31, 84, VERT_C, A },
		-- À gauche, puis à droite : la face nervurée regarde la cour
		{ -52, 0, -24, 90, GRIS_C, A }, { -52, 0, -5.4, 90, ROUGE_C, A }, { -52, 0, 13.2, 90, VERT_C, A }, { -52, 0, 31.8, 90, BLEU_C, A },
		{ -52, 1, -13, 92, ORANGE_C, A }, { -51.6, 1, 8, 88, BLEU_C, A }, { -52, 2, -5, 95, VIOLET_C, A }, { -52, 1, 33, 90, ROUGE_C, A },
		{ 52, 0, -24, -90, VERT_C, A }, { 52, 0, -5.4, -90, BLEU_C, A }, { 52, 0, 13.2, -90, ROUGE_C, A }, { 52, 0, 31.8, -90, GRIS_C, A },
		{ 51.6, 1, -16, -88, GRIS_C, A }, { 52, 1, 5, -92, VIOLET_C, A }, { 52, 1, 27, -90, ORANGE_C, A }, { 52, 2, 10, -86, ROUGE_C, A },
		-- Derrière l'arrivée
		{ -37.6, 0, 46, 180, VIOLET_C, A }, { -18.8, 0, 46, 180, ORANGE_C, A }, { 18.8, 0, 46, 180, ROUGE_C, A }, { 37.6, 0, 46, 180, VERT_C, A },
		{ -20, 1, 46, 182, GRIS_C, A }, { 27, 1, 46, 177, VIOLET_C, A },
	} do
		conteneur(ici(c[1], c[2] * 8.4, c[3], c[4]), c[5]:Lerp(NOIR, c[2] * 0.08), c[6], c[7])
	end
	-- Des gens vivent là-haut : fenêtres allumées découpées dans la tôle. { x, y, z, angle }
	for _, f in { { -21, 13, -33.2, 0 }, { -31, 13, -33.2, 0 }, { 45, 13, -32, 4 }, { -36, 21.6, -33.4, 4 }, { 36, 21.6, -33.4, -5 }, { -48.2, 13, -9, 90 }, { -47.6, 13, 11, 90 }, { 48.2, 13, 3, -90 }, { 47.8, 13, 24, -90 }, { -48, 21.4, -3, 95 } } do
		local cf = ici(f[1], f[2], f[3], f[4])
		sansCorps(b(V(3.5, 2.9, 0.2), cf, NOIR, M.Metal))
		sansCorps(neon(V(3, 2.4, 0.2), cf * CFrame.new(0, 0, 0.1), rgb(255, 170, 84)))
		sansCorps(b(V(0.2, 2.4, 0.2), cf * CFrame.new(0, 0, 0.18), NOIR, M.Metal))
		sansCorps(b(V(4.2, 0.2, 1.3), cf * CFrame.new(0, 1.8, 0.7) * CFrame.Angles(math.rad(16), 0, 0), ROUILLE, M.CorrodedMetal)) -- auvent de tôle
	end

	---------------------------------------------------------------- Carcasses, ferraille, camion

	-- Épave : l'avant regarde -Z. `capot` ouvert ou non, `roues` ou posée sur des parpaings.
	local function epave(cf, couleur, capot, roues)
		local sombre = couleur:Lerp(NOIR, 0.4)
		b(V(5.6, 1.4, 12.4), cf * CFrame.new(0, 1.8, 0), couleur, M.CorrodedMetal)
		b(V(5.2, 0.8, 2.8), cf * CFrame.new(0, 2.8, 4.7), couleur, M.CorrodedMetal)
		b(V(4.9, 1.5, 5.2), cf * CFrame.new(0, 3.2, 0.7), rgb(26, 30, 46), M.Glass)
		b(V(5, 0.35, 4), cf * CFrame.new(0, 4.1, 0.9), couleur:Lerp(ROUILLE, 0.4), M.CorrodedMetal)
		for _, x in { -2.4, 2.4 } do
			for _, z in { -1.6, 0.8, 3 } do
				b(V(0.25, 1.9, 0.35), cf * CFrame.new(x, 3.2, z) * CFrame.Angles(math.rad(z == 0.8 and 0 or z < 0 and 28 or -22), 0, 0), sombre, M.Metal)
			end
			b(V(0.2, 0.3, 1), cf * CFrame.new(x * 1.18, 2.1, 0.2), sombre, M.Metal) -- poignée
			b(V(0.9, 0.5, 0.2), cf * CFrame.new(x * 0.82, 2.1, -6.2), rgb(150, 150, 160), M.Glass)
			for _, z in { -3.9, 3.9 } do
				if roues then
					b(V(0.9, 2.3, 2.3), cf * CFrame.new(x * 1.1, 1.15, z), NOIR, M.Rubber, Cy)
					b(V(0.95, 1, 1), cf * CFrame.new(x * 1.1, 1.15, z), rgb(104, 98, 96), M.CorrodedMetal, Cy)
				else
					b(V(1.4, 1.1, 1.6), cf * CFrame.new(x * 0.9, 0.55, z), BETON, M.Concrete)
				end
			end
		end
		b(V(5.8, 0.5, 0.4), cf * CFrame.new(0, 1.4, -6.35), rgb(110, 106, 110), M.Metal)
		b(V(2.6, 0.7, 0.2), cf * CFrame.new(0, 2.1, -6.2), NOIR, M.Metal)
		if capot then -- capot levé, moteur à nu
			b(V(5.2, 0.25, 3.9), cf * CFrame.new(0, 4.1, -2.9) * CFrame.Angles(math.rad(58), 0, 0), couleur, M.CorrodedMetal)
			b(V(2.6, 1, 2.2), cf * CFrame.new(0, 2.7, -4), rgb(70, 68, 74), M.DiamondPlate)
			b(V(0.4, 0.9, 2.4), cf * CFrame.new(0.9, 3.1, -4), rgb(120, 74, 48), M.CorrodedMetal)
		else
			b(V(5.2, 0.6, 4), cf * CFrame.new(0, 2.7, -4) * CFrame.Angles(math.rad(-4), 0, 0), sombre, M.CorrodedMetal)
		end
	end
	local function cube(cf, couleur) -- voiture passée à la presse
		b(V(5, 3.2, 5), cf * CFrame.new(0, 1.6, 0), couleur, M.CorrodedMetal)
		for k = 0, 4 do
			b(V(rng:NextNumber(1.4, 3.4), rng:NextNumber(0.4, 1.2), 0.5), cf * CFrame.Angles(0, k * 1.57, 0) * CFrame.new(rng:NextNumber(-1, 1), rng:NextNumber(0.8, 2.6), 2.5) * CFrame.Angles(0, 0, rng:NextNumber(-0.5, 0.5)), k % 2 == 0 and rgb(120, 116, 120) or couleur:Lerp(NOIR, 0.4), M.Metal)
		end
	end
	local function tas(x, z, rayon, n) -- ferraille : tôles, tuyaux, poutrelles, un frigo dedans
		for k = 1, n do
			local a, r = rng:NextNumber(0, 6.28), rng:NextNumber(0, rayon)
			local h = (1 - r / rayon) * rayon * 0.62
			local cf = ici(x + math.cos(a) * r, h * 0.7 + 0.4, z + math.sin(a) * r) * CFrame.Angles(rng:NextNumber(-0.6, 0.6), rng:NextNumber(0, 6), rng:NextNumber(-0.6, 0.6))
			local teinte = ({ ROUILLE, rgb(88, 84, 92), ORANGE_C, BLEU_C })[k % 4 + 1]
			if k % 5 == 0 then
				b(V(rng:NextNumber(3, 6), 0.6, 0.6), cf, teinte, M.CorrodedMetal, Cy)
			else
				b(V(rng:NextNumber(1.6, 4), rng:NextNumber(0.4, 1.8), rng:NextNumber(1.4, 3.4)), cf, teinte, k % 2 == 0 and M.CorrodedMetal or M.Metal)
			end
		end
	end
	epave(ici(-20, 0, 39, 78), rgb(150, 70, 44), false, true)
	epave(ici(37, 0, 35, -34), rgb(70, 92, 112), true, false)
	epave(ici(-44.5, 0, -30.4, 86), rgb(96, 88, 96), false, true)
	epave(ici(-44.5, 4.3, -30.6, 80), rgb(140, 116, 60), false, true)
	for _, c in { { 45, 0, -29, 10, ROUGE_C }, { 45.4, 3.2, -29, 34, BLEU_C }, { 39.6, 0, -30, -14, ORANGE_C }, { -45, 0, 36, 12, VERT_C }, { -45, 3.2, 36.2, -20, ROUILLE }, { 45, 0, 4, 8, GRIS_C } } do
		cube(ici(c[1], c[2], c[3], c[4]), c[5])
	end
	tas(-39, 34, 5, 20)
	tas(46, 24, 4.4, 14)
	tas(-45.6, 2, 4, 14)
	tas(12, 40, 3.6, 10)
	-- Le camion de la bande : c'est lui qui part en expédition. L'avant regarde -Z.
	do
		local cf, VERT = ici(21.5, 0, -28.6, 90), rgb(58, 88, 74)
		b(V(5.8, 0.8, 16), cf * CFrame.new(0, 1.8, 0), NOIR, M.Metal)
		b(V(6.2, 4.2, 4.2), cf * CFrame.new(0, 4.2, -6), VERT, M.Metal)
		b(V(5.9, 1.9, 3.2), cf * CFrame.new(0, 7.1, -5.7), VERT:Lerp(NOIR, 0.2), M.Metal)
		b(V(5.3, 1.8, 0.3), cf * CFrame.new(0, 6.9, -7.4) * CFrame.Angles(math.rad(-10), 0, 0), rgb(38, 46, 70), M.Glass)
		b(V(6.6, 6.6, 9.4), cf * CFrame.new(0, 5.6, 1.2), VERT:Lerp(ROUILLE, 0.25), M.CorrodedMetal)
		b(V(6.4, 5.4, 2.6), cf * CFrame.new(0, 4.8, 7), VERT:Lerp(NOIR, 0.3), M.CorrodedMetal)
		b(V(5.2, 2.6, 0.3), cf * CFrame.new(0, 4, 8.3), NOIR)
		b(V(6.6, 0.6, 0.6), cf * CFrame.new(0, 1.7, -8.3), rgb(130, 126, 130), M.Metal)
		for _, x in { -1, 1 } do
			for k = 0, 4 do
				b(V(0.3, 6.6, 0.5), cf * CFrame.new(x * 3.4, 5.6, -2.8 + k * 2), VERT:Lerp(NOIR, 0.35), M.Metal)
			end
			b(V(0.2, 1.5, 2), cf * CFrame.new(x * 3.02, 6.9, -5.6), rgb(38, 46, 70), M.Glass)
			for _, z in { -5.6, 2.8, 6 } do
				b(V(1.1, 3, 3), cf * CFrame.new(x * 2.9, 1.5, z), NOIR, M.Rubber, Cy)
				b(V(1.16, 1.3, 1.3), cf * CFrame.new(x * 2.9, 1.5, z), rgb(120, 112, 108), M.CorrodedMetal, Cy)
			end
			neon(V(1, 0.8, 0.2), cf * CFrame.new(x * 2.2, 3, -8.15), rgb(255, 220, 160))
			b(V(0.5, 1, 0.3), cf * CFrame.new(x * 3.5, 6.4, -7.6), NOIR, M.Metal)
		end
		local phare = Instance.new("SpotLight")
		phare.Range, phare.Brightness, phare.Angle, phare.Color, phare.Face = 26, 1.6, 60, rgb(255, 214, 150), Enum.NormalId.Front
		phare.Parent = sansCorps(b(V(0.3, 0.3, 0.3), cf * CFrame.new(0, 3, -8.4), NOIR))
		neon(V(0.9, 0.6, 0.9), cf * CFrame.new(0, 8.4, -5.4), rgb(255, 140, 40))
		local flanc = o.panneau(d, V(7.4, 2.6, 0.1), Vector3.zero, VERT:Lerp(NOIR, 0.5), "TRASH BANDITS", 70)
		flanc.FontFace, flanc.TextColor3 = OSWALD, OR
		flanc.Parent.Parent.CFrame = cf * CFrame.new(-3.62, 6.4, 1.2) * CFrame.Angles(0, math.rad(-90), 0)
		for k = 0, 2 do
			b(V(1.9, 1.7, 1.8), cf * CFrame.new(-1.5 + k * 1.5, 3.4 + k % 2 * 0.5, 8.4) * CFrame.Angles(k, k, 0), rgb(34, 34, 38), M.Rubber)
		end
	end

	---------------------------------------------------------------- Caisses, pneus, sacs, réverbères

	local function caisse(cf, t, couleur)
		b(V(t, t, t), cf * CFrame.new(0, t / 2, 0), couleur, M.WoodPlanks)
		for _, y in { 0.1, 0.9 } do
			b(V(t + 0.24, t * 0.16, t + 0.24), cf * CFrame.new(0, t * y, 0), couleur:Lerp(NOIR, 0.35), M.Wood)
		end
		for _, x in { -1, 1 } do
			b(V(t * 0.16, t, t + 0.2), cf * CFrame.new(x * t * 0.46, t / 2, 0), couleur:Lerp(NOIR, 0.35), M.Wood)
		end
	end
	local BRUT, PEINT = rgb(112, 86, 62), rgb(66, 74, 80)
	for _, c in { { -9.8, 0, -29.4, 3.6, 12, BRUT }, { -9.4, 3.6, -29.6, 2.4, -20, PEINT }, { -20, 0, -4.4, 3.4, 20, BRUT }, { 20.4, 0, -4, 3.2, -14, PEINT }, { -28, 0, 26, 4, 10, BRUT }, { -28.4, 4, 26, 2.8, 34, PEINT }, { 31, 0, 41, 4.4, 8, BRUT } } do
		caisse(ici(c[1], c[2], c[3], c[5]), c[4], c[6])
	end
	for k, t in { { -33, 25 }, { 13, -29.6 }, { -43, 27 }, { 43, 21 }, { -18.6, -26.4 }, { 45, -21 } } do -- fûts de tôle
		b(V(4, 2.7, 2.7), ici(t[1], 2, t[2], t[1] * 7) * DEBOUT, k % 2 == 0 and BLEU_C or ORANGE_C, M.CorrodedMetal, Cy)
		for _, y in { 0.9, 2.1, 3.9 } do
			b(V(0.24, 2.86, 2.86), ici(t[1], y, t[2]) * DEBOUT, ROUILLE, M.CorrodedMetal, Cy)
		end
	end
	pneus(-16, 35, 4)
	pneus(-13, 36.6, 2)
	pneus(29, 36, 3)
	pneus(-22, -24.6, 3)
	pneus(44, -12, 4)
	for _, e in { { 27, 39, 8, 5 }, { -34, 38, 8, 5 }, { 46, 13, 6, 3 }, { -46, -14, 7, 3 } } do
		sacs(e[1], e[2], e[3], e[4])
	end
	benne(ici(21, 0, 39, -8))
	-- Réverbère de chantier : poteau de bois, potence, lanterne de tôle. haut = 0 : lanterne posée contre un mur. `vers` : côté de la potence.
	local function lanterne(x, y, z, haut, portee, vers)
		if haut > 0 then
			b(V(0.8, haut + 1.6, 0.8), ici(x, haut / 2 + 0.8, z), POUTRE, M.Wood)
			b(V(1.5, 0.7, 1.5), ici(x, 0.35, z), BETON, M.Concrete)
			b(V(3.4, 0.4, 0.4), ici(x + vers * 1.5, haut + 1.1, z), POUTRE, M.Wood)
			b(V(2.2, 0.3, 0.3), ici(x + vers * 0.9, haut + 0.2, z) * CFrame.Angles(0, 0, math.rad(vers * 42)), POUTRE, M.Wood)
			x, y = x + vers * 2.7, haut - 0.6
		end
		b(V(1.9, 0.3, 1.9), ici(x, y + 1, z), NOIR, M.CorrodedMetal)
		b(V(1.4, 0.24, 1.4), ici(x, y - 0.8, z), NOIR, M.CorrodedMetal)
		for k = 0, 3 do
			sansCorps(b(V(0.16, 1.6, 0.16), ici(x + (k % 2 - 0.5) * 1.2, y, z + (k // 2 - 0.5) * 1.2), NOIR, M.Metal))
		end
		o.lumiere(neon(V(0.9, 1.3, 0.9), ici(x, y, z), CHAUD), portee, 1.1, CHAUD)
	end
	lanterne(-25, 0, 11, 11, 26, 1)
	lanterne(25, 0, 13, 11, 26, -1)
	lanterne(-34, 0, 5, 10, 22, 1)
	lanterne(34, 0, 2, 10, 22, -1)
	lanterne(-15, 0, 33, 10, 20, 1)

	---------------------------------------------------------------- Le feu dans son fût, un vieux canapé, la bande

	local feu = HUB + V(3.4, 0, -6)
	-- Deux vieux tapis volés sous le feu : on s'y assoit.
	for k, q in { { -1.4, 1.6, 17, 12, 14, rgb(112, 36, 38), rgb(190, 140, 70) }, { 3.4, -2.2, 13, 10, -28, rgb(44, 58, 72), rgb(172, 158, 132) } } do
		local cf = CFrame.new(feu + V(q[1], 0.24 + k * 0.03, q[2])) * CFrame.Angles(0, math.rad(q[5]), 0)
		sansCorps(b(V(q[3], 0.05, q[4]), cf, q[6], M.Carpet))
		for n, c in { { 1.2, q[7] }, { 2, q[6]:Lerp(NOIR, 0.45) }, { 4.4, q[7]:Lerp(q[6], 0.45) }, { 5.2, q[6] } } do -- galons emboîtés
			sansCorps(b(V(q[3] - c[1], 0.05, q[4] - c[1]), cf * CFrame.new(0, n * 0.006, 0), c[2], M.Carpet))
		end
		for _, c in { -1, 1 } do -- franges
			for n = 0, 7 do
				sansCorps(b(V(0.7, 0.04, 0.35), cf * CFrame.new(c * (q[3] / 2 + 0.3), 0, (n - 3.5) * q[4] / 8), rgb(196, 176, 140), M.Fabric))
			end
		end
	end
	-- La cuve, percée de trous où l'on voit la braise.
	b(V(0.3, 8.6, 8.6), CFrame.new(feu + V(0, 0.4, 0)) * DEBOUT, rgb(38, 34, 36), M.Slate, Cy)
	b(V(2.1, 7, 7), CFrame.new(feu + V(0, 1.6, 0)) * DEBOUT, rgb(92, 54, 38), M.CorrodedMetal, Cy)
	for _, y in { 0.8, 2.6 } do
		b(V(0.3, 7.3, 7.3), CFrame.new(feu + V(0, y, 0)) * DEBOUT, rgb(58, 40, 34), M.CorrodedMetal, Cy)
	end
	for k = 0, 11 do
		local a = CFrame.new(feu) * CFrame.Angles(0, k * math.pi / 6, 0)
		sansCorps(neon(V(0.8, 0.45, 0.14), a * CFrame.new(0, 1.7, 3.46) * CFrame.Angles(0, 0, math.rad(k % 2 * 24 - 12)), rgb(255, 112, 34)))
		b(V(1.3, 0.5, 0.3), a * CFrame.new(0, 2.95, 3.3) * CFrame.Angles(math.rad(k % 3 * 6), 0, math.rad(k % 2 * 8 - 4)), rgb(74, 46, 36), M.CorrodedMetal) -- le bord déchiqueté
	end
	local braise = neon(V(0.5, 6.2, 6.2), CFrame.new(feu + V(0, 2.5, 0)) * DEBOUT, rgb(214, 62, 20))
	braise.Shape = Cy
	for k = 0, 13 do -- charbons, les uns éteints, les autres vifs
		local a, r = k * 2.4, 0.7 + k * 0.16
		local cf = CFrame.new(feu + V(math.sin(a) * r, 2.85, math.cos(a) * r)) * CFrame.Angles(a, a * 2, k)
		local c = b(V(0.8, 0.6, 0.7), cf, k % 3 == 0 and rgb(255, 150, 50) or rgb(34, 26, 26), k % 3 == 0 and M.Neon or M.Slate)
		c.CastShadow = false
	end
	for k = 0, 6 do -- le bûcher : des rondins dressés en tente, rouges au bout
		local cf = CFrame.new(feu + V(0, 2.6, 0)) * CFrame.Angles(0, k * 0.898, 0) * CFrame.new(0, 0, 1.9) * CFrame.Angles(math.rad(-27 - k % 2 * 5), 0, 0)
		local long = 4.6 + k % 3 * 0.5
		b(V(long, 0.75, 0.75), cf * CFrame.new(0, long / 2, 0) * DEBOUT, k % 2 == 0 and rgb(58, 40, 30) or rgb(78, 54, 38), M.Wood, Cy)
		sansCorps(neon(V(0.5, 0.8, 0.8), cf * CFrame.new(0, long - 0.3, 0) * DEBOUT, rgb(255, 96, 30))).Shape = Cy
	end
	for k, q in { { 0, 0, 5.6, 2.3, rgb(255, 98, 24) }, { 0.1, 0, 4, 1.5, rgb(255, 184, 64) }, { 1.2, 0.5, 3.8, 1.5, rgb(255, 110, 28) }, { -1.1, 0.7, 3.4, 1.4, rgb(255, 128, 34) }, { -0.2, -1.3, 3.6, 1.5, rgb(255, 104, 26) } } do
		for f = 0, 3 do -- une langue de feu : quatre lames minces en croix, pointues ; le Menu les fait danser
			local l = Instance.new("WedgePart")
			l.Name, l.Size, l.Color, l.Material, l.Transparency = "Flamme", V(0.12, q[3], q[4] / 2), q[5], M.Neon, k == 2 and 0.1 or 0.4
			l.Anchored, l.CanCollide, l.CanQuery, l.CanTouch, l.CastShadow = true, false, false, false, false
			l.CFrame = CFrame.new(feu + V(q[1], 2.7 + q[3] / 2, q[2])) * CFrame.Angles(0, k * 0.7 + f * math.pi / 2, 0) * CFrame.new(0, 0, -q[4] / 4)
			l.Parent = d
		end
	end
	-- Les vraies flammes : des particules, avec les images de feu livrées avec Roblox. { image, par seconde, durée, vitesse, taille de départ et maximum, écart, couleurs, lumière }
	for _, q in {
		{ "fire_main", 34, 0.5, 1.1, 7, 2.2, 3.4, 14, { rgb(255, 214, 120), rgb(255, 120, 30), rgb(150, 26, 10) }, 1 },
		{ "fire_sparks_main", 9, 1.2, 2.4, 9, 0.5, 0.9, 26, { rgb(255, 220, 140), rgb(255, 150, 60), rgb(255, 80, 20) }, 1 },
		{ "smoke_main", 5, 3, 5, 6, 2.5, 8, 10, { rgb(70, 52, 48), rgb(64, 58, 72), rgb(40, 38, 52) }, 0 },
	} do
		local p = Instance.new("ParticleEmitter")
		p.Texture, p.Rate, p.Lifetime, p.Speed = "rbxasset://textures/particles/" .. q[1] .. ".dds", q[2], NumberRange.new(q[3], q[4]), NumberRange.new(q[5] * 0.6, q[5])
		p.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, q[6]), NumberSequenceKeypoint.new(0.35, q[7]), NumberSequenceKeypoint.new(1, q[10] == 1 and 0.2 or q[7] * 1.4) })
		p.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, q[10] == 1 and 0.15 or 0.86), NumberSequenceKeypoint.new(1, 1) })
		p.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, q[9][1]), ColorSequenceKeypoint.new(0.45, q[9][2]), ColorSequenceKeypoint.new(1, q[9][3]) })
		p.EmissionDirection, p.SpreadAngle, p.Acceleration = Enum.NormalId.Right, Vector2.new(q[8], q[8]), V(0.8, 2, 0) -- la braise est un cylindre couché : sa droite est le haut
		p.Rotation, p.RotSpeed, p.LightEmission, p.Parent = NumberRange.new(-25, 25), NumberRange.new(-40, 40), q[10], braise
	end
	local lueur = o.lumiere(sansCorps(b(V(0.4, 0.4, 0.4), CFrame.new(feu + V(0, 8, 0)), CHAUD, M.Neon)), 46, 2.3, rgb(255, 148, 70))
	lueur.Name, lueur.Shadows = "LueurFeu", true -- la seule ombre portée du hub : elle ancre tout le monde au sol
	do -- canapé éventré, caisse-table, fauteuil de voiture
		local cf = CFrame.lookAt(feu + V(10.4, 0, 1.8), feu) -- l'avant regarde le feu
		local TISSU = rgb(96, 44, 52)
		b(V(8.4, 1.4, 3.4), cf * CFrame.new(0, 1.3, 0), TISSU, M.Fabric)
		b(V(8.4, 2.6, 1), cf * CFrame.new(0, 2.9, 1.4) * CFrame.Angles(math.rad(8), 0, 0), TISSU:Lerp(NOIR, 0.15), M.Fabric)
		for _, x in { -1, 1 } do
			b(V(1, 2, 3.5), cf * CFrame.new(x * 4.2, 1.8, 0), TISSU:Lerp(NOIR, 0.25), M.Fabric)
			b(V(3, 0.7, 2.6), cf * CFrame.new(x * 1.75, 2.3, -0.2) * CFrame.Angles(0, 0, math.rad(x * 3)), TISSU:Lerp(CREME, 0.12), M.Fabric)
		end
		b(V(1.2, 0.3, 1), cf * CFrame.new(1.4, 2.7, -0.4), CREME, M.Fabric) -- la mousse sort
		caisse(cf * CFrame.new(-1, 0, -4), 1.9, BRUT)
		local siege = CFrame.lookAt(feu + V(-9, 0, 0.6), feu)
		b(V(3, 1, 3), siege * CFrame.new(0, 1, 0), rgb(40, 40, 52), M.Leather)
		b(V(3, 3.4, 0.8), siege * CFrame.new(0, 2.8, 1.4) * CFrame.Angles(math.rad(12), 0, 0), rgb(40, 40, 52), M.Leather)
		b(V(1.4, 1, 0.7), siege * CFrame.new(0, 4.9, 1.9) * CFrame.Angles(math.rad(12), 0, 0), rgb(52, 52, 66), M.Leather)
	end

	-- Un objet du décor qui ouvre une page du menu.
	local function ouvrePage(part, titre, page)
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText, prompt.Style = titre, titre, Enum.ProximityPromptStyle.Custom
		prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 9, false, part
		prompt.Triggered:Connect(function(joueur)
			o.effetClient:FireClient(joueur, "menu", page)
		end)
	end
	-- Enseigne au néon : plaque noire, tube autour, mot lumineux. Regarde +Z.
	local function neonMot(cf, l, h, mot, couleur, px)
		local e = o.panneau(d, V(l, h, 0.5), Vector3.zero, rgb(24, 20, 32), mot, px)
		e.FontFace, e.TextColor3 = OSWALD, couleur:Lerp(Color3.new(1, 1, 1), 0.45)
		e.Parent.LightInfluence, e.Parent.Brightness, e.Parent.Parent.CFrame = 0, 2, cf
		for _, s in { -1, 1 } do
			sansCorps(neon(V(l + 0.5, 0.24, 0.3), cf * CFrame.new(0, s * (h / 2 + 0.1), 0.2), couleur))
			sansCorps(neon(V(0.24, h + 0.4, 0.3), cf * CFrame.new(s * (l / 2 + 0.1), 0, 0.2), couleur))
		end
		return e
	end
	local function couronne(cf, t) -- regarde +Z
		sansCorps(neon(V(3.2 * t, 0.7 * t, 0.4), cf, OR))
		for k = -1, 1 do
			for _, c in { -1, 1 } do -- une pointe : deux coins dos à dos
				local w = Instance.new("WedgePart")
				w.Size, w.Color, w.Material, w.Anchored = V(0.4, (k == 0 and 2 or 1.6) * t, 0.52 * t), OR, M.Neon, true
				w.CFrame = cf * CFrame.new((k * 1.07 + c * 0.26) * t, (k == 0 and 1.35 or 1.15) * t, 0) * CFrame.Angles(0, math.rad(-c * 90), 0)
				w.Parent = d
				sansCorps(w)
			end
			sansCorps(neon(V(0.5 * t, 0.5 * t, 0.5 * t), cf * CFrame.new(k * 1.07 * t, (k == 0 and 2.4 or 2) * t, 0), rgb(255, 214, 120))).Shape = Bo
		end
	end
	-- Un lieu ouvert en façade (l'avant regarde -Z) : on y entre à pied. l, p, h : longueur, profondeur, hauteur.
	local function batiment(cf, l, p, h, couleur, matiere, clarte)
		local sombre = couleur:Lerp(NOIR, 0.4)
		b(V(l + 1.4, 0.4, p + 1.6), cf * CFrame.new(0, 0.2, -0.3), rgb(84, 78, 88), M.Concrete)
		b(V(l, h, 0.5), cf * CFrame.new(0, h / 2, p / 2), couleur, matiere)
		b(V(l + 1.6, 0.6, p + 2.4), cf * CFrame.new(0, h + 0.3, -0.5) * CFrame.Angles(math.rad(-2), 0, 0), sombre, M.CorrodedMetal)
		for _, x in { -1, 1 } do
			b(V(0.5, h, p), cf * CFrame.new(x * l / 2, h / 2, 0), couleur, matiere)
			b(V(1.2, h + 0.4, 1.2), cf * CFrame.new(x * l / 2, h / 2, -p / 2), sombre, M.Metal)
			b(V(0.7, h, 0.3), cf * CFrame.new(x * l * 0.25, h / 2, p / 2 - 0.35), sombre, M.Metal)
		end
		b(V(l + 1.4, 1.5, 0.8), cf * CFrame.new(0, h - 0.6, -p / 2), sombre, M.Metal)
		for _, x in { -l * 0.24, l * 0.24 } do -- lampes d'usine
			b(V(0.12, 1, 0.12), cf * CFrame.new(x, h - 0.6, 0), NOIR)
			b(V(0.4, 2, 2), cf * CFrame.new(x, h - 1.2, 0) * DEBOUT, rgb(48, 54, 58), M.Metal, Cy)
			local a = neon(V(0.8, 0.5, 0.8), cf * CFrame.new(x, h - 1.6, 0), clarte)
			if x > 0 then
				o.lumiere(a, 22, 1.6, clarte)
			end
		end
	end
	local function socle(cf, couleur) -- présentoir cerclé de lumière
		b(V(0.9, 4.4, 4.4), cf * CFrame.new(0, 0.45, 0) * DEBOUT, rgb(44, 40, 54), M.Metal, Cy)
		sansCorps(neon(V(0.16, 4.6, 4.6), cf * CFrame.new(0, 0.86, 0) * DEBOUT, couleur)).Shape = Cy
		b(V(0.1, 4, 4), cf * CFrame.new(0, 0.92, 0) * DEBOUT, rgb(58, 52, 70), M.Metal, Cy)
	end
	local function statue(role, numero, cf, taille)
		local m = o.creerCorps(role, numero)
		if m then -- seul le bassin est fixé : le script client les fait respirer
			m:ScaleTo(m:GetScale() * taille)
			m.HumanoidRootPart.Anchored = true
			m:AddTag("Statue")
			m:PivotTo(cf * CFrame.new(0, m:GetAttribute("Bas") * taille, 0))
			m.Parent = d
		end
	end
	---------------------------------------------------------------- 1. La boutique : un garage retapé

	do
		local cf = lieu("boutique", -138)
		batiment(cf, 22, 13, 11, rgb(108, 72, 70), M.Brick, CHAUD)
		b(V(20, 1.5, 1.5), cf * CFrame.new(0, 9.4, -5.6), rgb(120, 116, 124), M.Metal, Cy) -- rideau de fer enroulé
		for k = 0, 1 do
			b(V(20, 0.6, 0.2), cf * CFrame.new(0, 8.5 - k * 0.65, -5.9), rgb(104, 100, 110), M.Metal)
		end
		neonMot(cf * CFrame.new(0, 13.8, -6.6) * CFrame.Angles(0, math.pi, 0), 14, 3.8, "BOUTIQUE", rgb(176, 84, 255), 130)
		couronne(cf * CFrame.new(0, 16.8, -6.6) * CFrame.Angles(0, math.pi, 0), 1.15)
		o.lumiere(sansCorps(b(V(0.3, 0.3, 0.3), cf * CFrame.new(0, 12.6, -10), NOIR)), 20, 1.3, rgb(168, 84, 255))
		for _, x in { -4.6, 4.6 } do
			b(V(0.4, 3, 0.4), cf * CFrame.new(x, 12, -5.8), NOIR, M.Metal)
		end
		for x = 0, 4 do -- carrelage en damier
			for z = 0, 1 do
				local dalle = b(V(4, 0.06, 5.6), cf * CFrame.new(-8.2 + x * 4.1, 0.44, -2.6 + z * 5.7), (x + z) % 2 == 0 and rgb(46, 42, 54) or rgb(132, 124, 132), M.CeramicTiles)
				dalle.CastShadow = false
			end
		end
		-- Trois socles : le skin du moment, un haut-de-forme, la couronne du passe VIP.
		for k, c in { rgb(255, 176, 60), rgb(168, 84, 255), rgb(255, 60, 60) } do
			socle(cf * CFrame.new(-6.4 + (k - 1) * 5.6, 0.4, 3), c)
		end
		statue("intrus", "Carry", cf * CFrame.new(-0.8, 1.4, 3), 1.15)
		b(V(3, 0.7, 0.7), cf * CFrame.new(-6.4, 2.8, 3) * DEBOUT, POUTRE, M.Wood, Cy)
		b(V(0.24, 2.8, 2.8), cf * CFrame.new(-6.4, 4.4, 3) * DEBOUT, NOIR, M.Fabric, Cy)
		b(V(2, 1.8, 1.8), cf * CFrame.new(-6.4, 5.5, 3) * DEBOUT, NOIR, M.Fabric, Cy)
		b(V(0.4, 1.9, 1.9), cf * CFrame.new(-6.4, 4.8, 3) * DEBOUT, ROUGE, M.Fabric, Cy)
		b(V(2.6, 1.6, 1.6), cf * CFrame.new(4.8, 2.6, 3) * DEBOUT, rgb(84, 36, 110), M.Fabric, Cy)
		couronne(cf * CFrame.new(4.8, 4.6, 3) * CFrame.Angles(0, math.pi, 0), 0.8)
		-- Étagère des sacs, casquettes au clou.
		for _, y in { 3.2, 6 } do
			b(V(0.4, 0.3, 9), cf * CFrame.new(10.2, y, 1), BOIS[3], M.Wood).Size = V(1.8, 0.3, 9)
		end
		for k, c in { rgb(98, 66, 128), rgb(190, 146, 62), rgb(44, 42, 44), rgb(142, 102, 64), rgb(58, 90, 84), rgb(150, 44, 50) } do
			local y, z = k > 3 and 6 or 3.2, -2 + (k - 1) % 3 * 2.8
			b(V(1.5, 1.6, 1.8), cf * CFrame.new(10, y + 0.95, z), c, k % 2 == 0 and M.Leather or M.Fabric)
			b(V(0.7, 0.5, 0.8), cf * CFrame.new(10, y + 1.95, z), c:Lerp(NOIR, 0.25), M.Fabric)
		end
		for k, c in { rgb(176, 44, 48), rgb(66, 92, 150), rgb(96, 60, 150) } do
			b(V(1.2, 1.3, 1.3), cf * CFrame.new(-10.3, 6, -3 + k * 2), c, M.Fabric, Bo)
			b(V(1, 0.14, 1), cf * CFrame.new(-9.5, 5.8, -3 + k * 2), c:Lerp(NOIR, 0.2), M.Fabric)
		end
		-- Le comptoir, sa caisse, son bocal ; on passe à gauche pour entrer.
		local comptoir = b(V(9, 3, 2), cf * CFrame.new(4.4, 1.9, -5.4), BOIS[2], M.WoodPlanks)
		b(V(9.6, 0.4, 2.6), cf * CFrame.new(4.4, 3.5, -5.4), BOIS[3], M.Wood)
		b(V(1.7, 1, 1.5), cf * CFrame.new(7.2, 4.2, -5.2), rgb(128, 44, 44), M.Metal)
		b(V(1.5, 0.9, 0.5), cf * CFrame.new(7.2, 5.1, -4.8) * CFrame.Angles(math.rad(16), 0, 0), rgb(150, 54, 50), M.Metal)
		b(V(1.3, 0.9, 0.9), cf * CFrame.new(1.4, 4.35, -5.4) * DEBOUT, rgb(180, 200, 204), M.Glass, Cy).Transparency = 0.5
		b(V(0.7, 0.76, 0.76), cf * CFrame.new(1.4, 4.1, -5.4) * DEBOUT, OR, M.Metal, Cy)
		b(V(1.2, 1.2, 1.2), cf * CFrame.new(3.4, 4.3, -5.4), rgb(86, 128, 74), M.Glass, Bo)
		b(V(0.7, 1.3, 1.3), cf * CFrame.new(5.2, 4.05, -5.4) * DEBOUT, rgb(208, 162, 74), M.Plaster, Cy)
		local prix = o.panneau(d, V(3, 3.8, 0.24), Vector3.zero, rgb(38, 44, 42), "SKINS\nCHAPEAUX\nSACS\n\nPAS DE\nCRÉDIT", 60)
		prix.FontFace, prix.TextColor3 = OSWALD, rgb(226, 220, 204)
		prix.Parent.Parent.CFrame = cf * CFrame.new(-9, 2.2, -8.6) * CFrame.Angles(math.rad(-10), math.rad(196), 0)
		ouvrePage(comptoir, "BOUTIQUE", "boutique")
	end

	---------------------------------------------------------------- 2. L'atelier : tenues et réserve

	do
		local cf = lieu("atelier", 138)
		batiment(cf, 21, 12, 10.4, rgb(70, 78, 92), M.CorrodedMetal, rgb(255, 196, 130))
		neonMot(cf * CFrame.new(0, 13, -6.2) * CFrame.Angles(0, math.pi, 0), 13, 3.4, "ATELIER", rgb(255, 150, 40), 120)
		for _, x in { -4.4, 4.4 } do
			b(V(0.4, 2.6, 0.4), cf * CFrame.new(x, 11.4, -5.6), NOIR, M.Metal)
		end
		-- Établi, étau, panneau d'outils.
		local etabli = b(V(10, 0.6, 3), cf * CFrame.new(-4.4, 3.4, 4), BOIS[3], M.Wood)
		for _, x in { -8.8, 0 } do
			b(V(0.8, 3.1, 2.6), cf * CFrame.new(x, 1.9, 4), BOIS[2], M.Wood)
		end
		b(V(9.6, 1, 2.2), cf * CFrame.new(-4.4, 1.3, 4), FER, M.Metal)
		b(V(9.6, 4, 0.2), cf * CFrame.new(-4.4, 6.6, 5.6), rgb(128, 92, 62), M.WoodPlanks)
		for k = 0, 5 do -- clés, marteaux, scie
			local x = -8.4 + k * 1.6
			b(V(0.3, 2 + k % 2 * 0.6, 0.2), cf * CFrame.new(x, 6.5, 5.4), k % 2 == 0 and rgb(150, 146, 152) or BOIS[1], M.Metal)
			b(V(1, 0.5, 0.24), cf * CFrame.new(x, 7.6 + k % 2 * 0.3, 5.4), k % 2 == 0 and rgb(150, 146, 152) or rgb(150, 44, 40), M.Metal)
		end
		b(V(1.2, 1, 1.6), cf * CFrame.new(-0.6, 4.2, 3.4), rgb(52, 86, 110), M.Metal)
		b(V(2.4, 1.2, 1.4), cf * CFrame.new(-7, 4.3, 4.2), rgb(160, 40, 40), M.Metal) -- boîte à outils
		b(V(1.4, 0.24, 0.24), cf * CFrame.new(-7, 5.1, 4.2), rgb(150, 146, 152), M.Metal)
		-- Miroir et cabine d'essayage : ici on se change.
		b(V(4, 7.4, 0.3), cf * CFrame.new(5, 4.3, 5.4), OR:Lerp(NOIR, 0.35), M.Metal)
		b(V(3.4, 6.8, 0.2), cf * CFrame.new(5, 4.3, 5.2), rgb(120, 138, 170), M.Glass).Reflectance = 0.25
		b(V(4.4, 0.24, 0.24), cf * CFrame.new(8.2, 8.4, 2.4) * CFrame.Angles(0, math.rad(90), 0), NOIR, M.Metal)
		for k = 0, 3 do
			b(V(0.4, 6.2, 1), cf * CFrame.new(8.2 + k % 2 * 0.25, 5.2, 0.8 + k), k % 2 == 0 and rgb(120, 34, 42) or rgb(92, 26, 34), M.Fabric)
		end
		socle(cf * CFrame.new(5, 0.4, 1), rgb(255, 150, 40))
		statue("intrus", "Chaos", cf * CFrame.new(5, 1.4, 1), 1.15)
		-- Moteur pendu au palan, bidons, portant de tenues.
		b(V(0.16, 4.4, 0.16), cf * CFrame.new(-7.4, 8, -2.6), rgb(150, 146, 152), M.Metal)
		b(V(3, 1.6, 2), cf * CFrame.new(-7.4, 5, -2.6) * CFrame.Angles(0, 0.4, 0.1), rgb(78, 76, 84), M.DiamondPlate)
		for k = 0, 2 do
			b(V(0.4, 0.5, 0.5), cf * CFrame.new(-8.3 + k * 0.9, 6, -2.4) * DEBOUT, rgb(130, 84, 54), M.CorrodedMetal, Cy)
		end
		b(V(2.2, 1.7, 1.7), cf * CFrame.new(-9, 1.5, -5) * DEBOUT, rgb(150, 44, 40), M.Metal, Cy)
		ouvrePage(etabli, "ATELIER", "inventaire")
	end

	---------------------------------------------------------------- 3. Le club : un conteneur meublé de velours

	do
		local cf = lieu("club", -90)
		batiment(cf, 18, 8, 8.8, VIOLET_C, M.CorrodedMetal, rgb(222, 160, 220))
		neonMot(cf * CFrame.new(0, 11, -4.2) * CFrame.Angles(0, math.pi, 0), 12, 2.9, "CLUB PRIVÉ", rgb(255, 84, 190), 100)
		statue("intrus", "Sneak", cf * CFrame.new(-1, 0.5, 1), 1.2)
		for _, c in { -1, 1 } do
			for k = 0, 3 do
				b(V(0.8, 7, 0.5), cf * CFrame.new(c * (8 - k * 0.72), 4.2, -3.6 - k % 2 * 0.25), k % 2 == 0 and rgb(84, 44, 108) or rgb(62, 34, 82), M.Fabric)
			end
			for _, z in { -6.4, -10 } do
				b(V(0.3, 3, 0.3), cf * CFrame.new(c * 4, 1.5, z), OR, M.Metal)
				b(V(0.7, 0.7, 0.7), cf * CFrame.new(c * 4, 3.2, z), OR, M.Metal, Bo)
			end
			b(V(0.3, 0.3, 3.6), cf * CFrame.new(c * 4, 2.5, -8.2), ROUGE, M.Fabric)
		end
		local passage = b(V(6, 0.08, 8), cf * CFrame.new(0, 0.3, -7.6), rgb(120, 26, 38), M.Fabric)
		passage.CanCollide, passage.CastShadow = false, false
		b(V(3, 3.4, 2.6), cf * CFrame.new(5.6, 2.1, 2.2), rgb(64, 62, 78), M.DiamondPlate) -- le coffre à code
		b(V(0.3, 1.1, 1.1), cf * CFrame.new(5.6, 2.2, 0.8) * CFrame.Angles(0, math.rad(90), 0), OR, M.Metal, Cy)
		b(V(5, 1.2, 2.4), cf * CFrame.new(-5.6, 1.1, 2.4), rgb(110, 34, 60), M.Leather)
		b(V(5, 2, 0.8), cf * CFrame.new(-5.6, 2.4, 3.3), rgb(92, 28, 50), M.Leather)
		local pupitre = b(V(2.4, 3.2, 1.4), cf * CFrame.new(2.4, 2, -2.4), BOIS[2], M.Wood)
		b(V(2.8, 0.3, 1.8), cf * CFrame.new(2.4, 3.7, -2.4) * CFrame.Angles(math.rad(14), 0, 0), BOIS[3], M.Wood)
		ouvrePage(pupitre, "CLUB PRIVÉ", "prive")
	end

	---------------------------------------------------------------- 4. Le départ : le portail, sous l'enseigne

	local P = V(LIEUX.portail.X, 0, -32) -- pied du portail
	local function porte(taille, x, y, z, couleur, matiere)
		return b(taille, ici(P.X + x, y, P.Z + z), couleur, matiere)
	end
	for _, c in { -1, 1 } do
		porte(V(3.4, 14, 1), c * 8.2, 7, -0.6, FER, M.CorrodedMetal)
		porte(V(1.4, 15, 1.8), c * 6.9, 7.5, 0.5, rgb(76, 60, 70), M.CorrodedMetal) -- montants de presse hydraulique
		for k = 0, 3 do
			porte(V(1.7, 0.5, 2.1), c * 6.9, 2 + k * 3.6, 0.5, k % 2 == 0 and OR:Lerp(NOIR, 0.25) or NOIR, M.Metal)
		end
	end
	porte(V(20, 4, 1), 0, 12.6, -0.6, FER, M.CorrodedMetal)
	porte(V(16, 1.6, 2.2), 0, 10.9, 0.6, rgb(76, 60, 70), M.CorrodedMetal)
	porte(V(12.6, 10, 0.4), 0, 5, 0.2, rgb(70, 30, 138), M.Neon).CastShadow = false
	local function spire(x, y, long, epais, angle, couleur, sortie)
		local q = b(V(long, epais, 0.16), ici(P.X + x, 5 + y, P.Z + sortie) * CFrame.Angles(0, 0, angle), couleur, M.Neon)
		q.Name, q.CastShadow, q.CanCollide, q.CanQuery, q.CanTouch = "Spirale", false, false, false, false
	end
	for bras = 0, 2 do
		for k = 0, 10 do
			local a, rayon = bras * math.pi * 2 / 3 + k * 0.42, 0.5 + k * 0.4
			spire(math.cos(a) * rayon, math.sin(a) * rayon, 0.9 + rayon * 0.42, 0.45 + k * 0.05, a + math.pi / 2 + 0.3, rgb(214, 172, 255):Lerp(rgb(116, 58, 206), k / 10), 0.6 - k * 0.012)
		end
	end
	spire(0, 0, 1.3, 1.3, 0.4, rgb(240, 222, 255), 0.66)
	-- Trois anneaux d'éclats : le Menu les gonfle et les dégonfle à contretemps, l'image ondule comme de l'eau.
	for anneau = 1, 3 do
		for k = 0, 9 do
			local a, rayon = k * math.pi / 5 + anneau * 0.3, 1.6 + anneau * 0.95
			local q = b(V(0.55, 0.16, 0.12), ici(P.X + math.cos(a) * rayon, 5 + math.sin(a) * rayon, P.Z + 0.72) * CFrame.Angles(0, 0, a + math.pi / 2), rgb(236, 210, 255), M.Neon)
			q.Name, q.Transparency, q.CastShadow, q.CanCollide, q.CanQuery, q.CanTouch = "Onde", 0.35, false, false, false, false
			q:SetAttribute("Rang", anneau)
		end
	end
	-- Particules : éclats aspirés vers le centre, brume au pied, étincelles qui s'échappent.
	local souffle = porte(V(11, 9, 0.2), 0, 5, 1.2, NOIR)
	souffle.Name, souffle.Transparency, souffle.CanCollide, souffle.CanQuery, souffle.CanTouch, souffle.CastShadow = "Souffle", 1, false, false, false, false
	local function particules(rate, vie, vitesse, taille, couleur, opacite, acceleration, face)
		local e = Instance.new("ParticleEmitter")
		e.Rate, e.Lifetime, e.Speed, e.SpreadAngle, e.Acceleration, e.EmissionDirection = rate, vie, vitesse, Vector2.new(35, 35), acceleration, face
		e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, taille), NumberSequenceKeypoint.new(1, taille * 0.4) })
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, opacite), NumberSequenceKeypoint.new(1, 1) })
		e.Color, e.LightEmission, e.Rotation, e.RotSpeed, e.Parent = ColorSequence.new(couleur, rgb(120, 60, 220)), 0.9, NumberRange.new(0, 360), NumberRange.new(-60, 60), souffle
		return e
	end
	particules(14, NumberRange.new(1.2, 2.2), NumberRange.new(1, 2.5), 0.28, rgb(226, 190, 255), 0.1, V(0, 1.4, 0), Enum.NormalId.Back)
	local brume = particules(5, NumberRange.new(2.5, 4), NumberRange.new(0.6, 1.4), 4.5, rgb(130, 80, 210), 0.82, V(0, -0.5, 0.6), Enum.NormalId.Back)
	brume.Texture, brume.LightEmission = "rbxasset://textures/particles/smoke_main.dds", 0.4
	d:FindFirstChild("Spirale"):SetAttribute("Axe", HUB + V(P.X, 5, P.Z)) -- le Menu fait tourner autour
	local halo = o.lumiere(porte(V(0.4, 0.4, 0.4), 0, 5, 3, rgb(140, 100, 186), M.Neon), 24, 1.6, rgb(160, 96, 255))
	halo.Name, halo.Parent.Transparency = "LueurPortail", 1
	local compte = o.panneau(d, V(15, 2.4, 0.4), HUB + P + V(0, 13.4, 1), rgb(24, 20, 32), "TROUVER UNE PARTIE", 90)
	compte.FontFace, compte.TextColor3, compte.Parent.LightInfluence = OSWALD, rgb(255, 214, 130), 0

	-- L'enseigne, sur son échafaudage, au-dessus des conteneurs. Un peu de travers, comme le reste.
	local HAUT = ici(P.X, 26, P.Z - 0.4) * CFrame.Angles(0, 0, math.rad(4))
	for k = 0, 6 do
		b(V(36 + k % 2 * 1.4, 2.2, 0.6), HAUT * CFrame.new(k % 3 * 0.5 - 0.5, -6.9 + k * 2.3, 0), rgb(56, 40, 42):Lerp(rgb(42, 32, 38), k % 2), M.WoodPlanks)
	end
	for _, x in { -18.6, -6.2, 6.2, 18.6 } do
		b(V(0.9, 25, 0.9), ici(P.X + x, 22, P.Z - 1.4), FER, M.CorrodedMetal)
	end
	for _, c in { -1, 1 } do
		for k = 0, 1 do
			b(V(0.5, 14, 0.5), ici(P.X + c * 12.4, 13 + k * 12, P.Z - 1.6) * CFrame.Angles(0, 0, math.rad(k % 2 == 0 and 62 or -62)), FER, M.CorrodedMetal)
		end
		b(V(1, 16.4, 0.9), HAUT * CFrame.new(c * 18.2, 0, 0.3), POUTRE, M.Wood)
	end
	for _, y in { -8, 8 } do
		b(V(38, 0.9, 0.9), HAUT * CFrame.new(0, y, 0.3), POUTRE, M.Wood)
	end
	for _, x in { -11, 0, 11 } do -- projecteurs en col de cygne
		sansCorps(b(V(0.3, 0.3, 3.6), HAUT * CFrame.new(x, 9, 2), NOIR, M.Metal))
		b(V(1.2, 1.9, 1.9), HAUT * CFrame.new(x, 8.6, 3.9) * DEBOUT, rgb(52, 56, 62), M.CorrodedMetal, Cy)
	end
	local rampe = Instance.new("SpotLight")
	rampe.Range, rampe.Brightness, rampe.Angle, rampe.Color, rampe.Face = 34, 1.3, 120, CHAUD, Enum.NormalId.Front
	rampe.Parent = sansCorps(b(V(0.3, 0.3, 0.3), CFrame.lookAt((HAUT * CFrame.new(0, 9, 9)).Position, (HAUT * CFrame.new(0, -2, 0)).Position), CHAUD))
	o.lumiere(sansCorps(b(V(0.3, 0.3, 0.3), HAUT * CFrame.new(0, -5, 7), NOIR)), 34, 1.5, rgb(255, 40, 40))
	-- Le logo est découpé dans la tôle : une tranche sombre et une face claire décalée. Lettres sur une grille de 5 × 7.
	-- Chaque trait : { x, y, largeur, hauteur, rotation }.
	local LETTRES = {
		T = { { 2.5, 6.3, 5, 1.4 }, { 2.5, 2.8, 1.5, 5.6 } },
		R = { { 0.75, 3.5, 1.5, 7 }, { 2.6, 6.3, 3.4, 1.4 }, { 2.6, 3.3, 3.4, 1.3 }, { 4.2, 4.8, 1.5, 3.2 }, { 3.6, 1.4, 1.5, 3.4, 22 } },
		A = { { 1.25, 3.4, 1.5, 7.1, -11 }, { 3.75, 3.4, 1.5, 7.1, 11 }, { 2.5, 2.4, 2.4, 1.2 }, { 2.5, 6.4, 2, 1.2 } },
		S = { { 2.5, 6.3, 4.6, 1.4 }, { 2.5, 3.5, 4.4, 1.4 }, { 2.5, 0.7, 4.6, 1.4 }, { 0.85, 4.9, 1.5, 2.6 }, { 4.15, 2.1, 1.5, 2.6 } },
		H = { { 0.75, 3.5, 1.5, 7 }, { 4.25, 3.5, 1.5, 7 }, { 2.5, 3.5, 2.4, 1.4 } },
		B = { { 0.75, 3.5, 1.5, 7 }, { 2.5, 6.3, 3.4, 1.4 }, { 2.5, 3.5, 3.4, 1.3 }, { 2.5, 0.7, 3.4, 1.4 }, { 4, 4.9, 1.5, 2.2 }, { 4.2, 2.1, 1.5, 2.4 } },
		N = { { 0.75, 3.5, 1.5, 7 }, { 4.25, 3.5, 1.5, 7 }, { 2.5, 3.5, 1.5, 6.9, 27 } },
		D = { { 0.75, 3.5, 1.5, 7 }, { 2.3, 6.3, 3, 1.4 }, { 2.3, 0.7, 3, 1.4 }, { 4.2, 3.5, 1.5, 4.9 } },
		I = { { 0.75, 3.5, 1.5, 7 } },
	}
	local function motEnRelief(base, mot, x, y, echelle, face, tranche)
		local avance = 0
		for k = 1, #mot do
			local lettre = mot:sub(k, k)
			local penche = CFrame.Angles(0, 0, math.rad((k * 37 % 5 - 2) * 2.2)) -- peintes à la main, aucune droite
			local origine = base * CFrame.new(x + avance * echelle, y + (k * 23 % 3 - 1) * 0.28, 0) * penche
			for n, t in LETTRES[lettre] do
				local cf = origine * CFrame.new(t[1] * echelle, t[2] * echelle, 0) * CFrame.Angles(0, 0, math.rad(t[5] or 0))
				b(V(t[3] * echelle + 0.24, t[4] * echelle + 0.24, 0.55), cf * CFrame.new(0.1, -0.1, 0.55), tranche, M.Metal)
				b(V(t[3] * echelle, t[4] * echelle, 0.3), cf * CFrame.new(0, 0, 0.95 + n * 0.012), face, M.Neon).CastShadow = false
			end
			avance += lettre == "I" and 2.4 or 5.9
		end
	end
	motEnRelief(HAUT, "TRASH", -13, 0.9, 0.9, rgb(255, 34, 34), rgb(70, 8, 12))
	motEnRelief(HAUT, "BANDITS", -16, -6.6, 0.86, rgb(255, 34, 34), rgb(70, 8, 12))
	for k, c in { { -11.4, -7.6, 1.6 }, { -2.6, -7.9, 2.4 }, { 8.6, -7.7, 1.9 }, { 13.2, -7.5, 1.2 } } do -- la peinture a coulé
		sansCorps(neon(V(0.3 + k % 2 * 0.12, c[3], 0.24), HAUT * CFrame.new(c[1], c[2] - c[3] / 2 + 0.9, 0.9), rgb(214, 24, 26)))
	end
	-- La tête de raton, peinte sur un conteneur : la signature de la bande.
	local tete = ici(26.6, 12.2, -33.1, -1)
	local GRIS, FONCE, CLAIR, PLAT = rgb(150, 144, 164), rgb(36, 31, 44), rgb(222, 214, 226), M.SmoothPlastic
	local function trait(large, haut, x, y, sortie, angle, couleur)
		b(V(large, haut, 0.5), tete * CFrame.new(x, y, sortie) * CFrame.Angles(0, 0, math.rad(angle)), couleur, PLAT).CastShadow = false
	end
	local function oreille(x, y, large, haut, sortie, angle, couleur) -- deux coins dos à dos : un triangle
		for q = 0, 1 do
			local w = Instance.new("WedgePart")
			w.Name, w.Size, w.Color, w.Material, w.Anchored, w.CanCollide = "Hub", V(0.5, haut, large / 2), couleur, PLAT, true, false
			w.CFrame = tete * CFrame.new(x, y, sortie) * CFrame.Angles(0, 0, math.rad(angle)) * CFrame.Angles(0, math.rad(90 + q * 180), 0) * CFrame.new(0, 0, -large / 4)
			w.CastShadow, w.Parent = false, d
		end
	end
	for _, c in { -1, 1 } do
		oreille(c * 2.9, 3.6, 3.6, 3.8, 0, -c * 14, GRIS)
		oreille(c * 2.9, 3.3, 2, 2.4, 0.2, -c * 14, FONCE)
		trait(4.4, 4.4, c * 2.4, -0.4, 0, 45, GRIS)
		trait(2.6, 2.6, c * 3.1, -1.2, 0.14, 45, CLAIR) -- joue claire
		trait(3.4, 2.1, c * 2, -0.1, 0.3, c * 16, FONCE) -- masque
		trait(1.9, 0.5, c * 2, 1.5, 0.3, c * 14, CLAIR) -- sourcil
		b(V(0.5, 1.3, 1.3), tete * CFrame.new(c * 1.75, 0, 0.5) * CFrame.Angles(0, math.rad(90), 0), CLAIR, PLAT, Cy)
		b(V(0.5, 0.8, 0.8), tete * CFrame.new(c * 1.6, 0, 0.6) * CFrame.Angles(0, math.rad(90), 0), NOIR, PLAT, Cy)
	end
	trait(5.4, 5.8, 0, 0.2, 0.02, 0, GRIS)
	trait(1.2, 2.6, 0, 1.7, 0.22, 0, FONCE)
	trait(2.4, 2.4, 0, -2, 0.4, 45, CLAIR)
	trait(1.3, 0.8, 0, -1.2, 0.75, 0, NOIR)
	trait(1.2, 0.18, 0, -2.3, 0.62, 0, NOIR)
	-- Le cerf garde le portail, dressé sur une voiture pressée ; la bande se réchauffe au feu.
	cube(ici(-12.4, 0, -21, 20), ROUILLE)
	statue("proprio", nil, CFrame.lookAt(HUB + V(-12.4, 3.2, -21), HUB + V(0, 3.2, 10)), 1.15)
	statue("intrus", "Brain", CFrame.lookAt(HUB + V(9.6, 0.1, -13.4), HUB + V(4, 0.1, 10)), 1.35)

	---------------------------------------------------------------- Au loin : la grue, l'éolienne, les poteaux électriques

	do
		local cf = ici(39, 16.8, -37)
		for k = 0, 3 do
			b(V(0.6, 22, 0.6), cf * CFrame.new(k % 2 == 0 and -1.7 or 1.7, 11, k < 2 and -1.7 or 1.7), ORANGE_C, M.CorrodedMetal)
		end
		for k = 0, 4 do
			b(V(0.35, 5.6, 0.35), cf * CFrame.new(0, 2.2 + k * 4.4, 1.7) * CFrame.Angles(0, 0, math.rad(k % 2 == 0 and 38 or -38)), ORANGE_C, M.CorrodedMetal)
			b(V(0.35, 5.6, 0.35), cf * CFrame.new(-1.7, 2.2 + k * 4.4, 0) * CFrame.Angles(math.rad(k % 2 == 0 and 38 or -38), 0, 0), ORANGE_C, M.CorrodedMetal)
		end
		b(V(5, 3.6, 5), cf * CFrame.new(0, 23.6, 0), rgb(120, 84, 40), M.CorrodedMetal)
		sansCorps(neon(V(3, 1.6, 0.2), cf * CFrame.new(0, 23.8, 2.5), rgb(255, 176, 90)))
		local bout = V(23, 45, -16) -- la flèche passe au-dessus de l'atelier
		local depart, fin = cf.Position + V(0, 25, 0), HUB + bout
		local fleche = CFrame.lookAt((depart + fin) / 2, fin)
		local long = (fin - depart).Magnitude
		for _, y in { -0.8, 0.8 } do
			b(V(0.6, 0.6, long), fleche * CFrame.new(0, y, 0), ORANGE_C, M.CorrodedMetal)
		end
		for k = 0, 7 do
			sansCorps(b(V(0.3, 2.4, 0.3), fleche * CFrame.new(0, 0, -long / 2 + (k + 0.5) * long / 8) * CFrame.Angles(math.rad(k % 2 == 0 and 48 or -48), 0, 0), ORANGE_C, M.CorrodedMetal))
		end
		b(V(4, 3, 3), fleche * CFrame.new(0, -0.6, long / 2 + 2), BETON, M.Concrete)
		sansCorps(b(V(0.2, 17, 0.2), CFrame.new(fin - V(0, 8.5, 0)), NOIR, M.Metal))
		b(V(1.4, 3, 3), CFrame.new(fin - V(0, 17, 0)) * DEBOUT, rgb(70, 68, 78), M.Metal, Cy) -- l'aimant
		epave(CFrame.new(fin - V(0, 22.4, 0)) * CFrame.Angles(math.rad(12), math.rad(50), math.rad(8)), rgb(120, 48, 48), false, true)
	end
	do
		local cf = ici(-24, 16.8, -39)
		for k = 0, 3 do
			local sx, sz = k % 2 == 0 and -1 or 1, k < 2 and -1 or 1
			b(V(0.5, 24, 0.5), cf * CFrame.new(sx * 2, 12, sz * 2) * CFrame.Angles(math.rad(-sz * 5), 0, math.rad(sx * 5)), FER, M.CorrodedMetal)
		end
		for k = 0, 2 do
			local l = 5.4 - k * 1.3
			for _, a in { 0, 90 } do
				b(V(l, 0.35, l * (a == 0 and 0.08 or 0.08)), cf * CFrame.new(0, 5 + k * 7, 0) * CFrame.Angles(0, math.rad(a), 0), FER, M.CorrodedMetal)
			end
			b(V(0.3, 7.6, 0.3), cf * CFrame.new(0, 8 + k * 6, 1.6 - k * 0.5) * CFrame.Angles(0, 0, math.rad(k % 2 == 0 and 26 or -26)), FER, M.CorrodedMetal)
		end
		local moyeu = cf * CFrame.new(0, 25, 2)
		b(V(1.4, 1.8, 1.8), moyeu * CFrame.Angles(0, math.rad(90), 0), ROUILLE, M.CorrodedMetal, Cy)
		for k = 0, 9 do
			sansCorps(b(V(1.7, 5, 0.16), moyeu * CFrame.Angles(0, 0, k * math.pi / 5) * CFrame.new(0, 3.6, 0) * CFrame.Angles(0, math.rad(24), 0), k % 4 == 1 and ROUILLE or rgb(104, 100, 112), M.CorrodedMetal))
		end
		b(V(0.3, 3, 4), moyeu * CFrame.new(0, 0, -5), ROUGE_C, M.CorrodedMetal)
	end

	---------------------------------------------------------------- Cadeau du jour, panneaux, guirlandes

	local paquet = b(V(4, 3.4, 4), ici(LIEUX.cadeau.X, 2.3, LIEUX.cadeau.Z, 24), rgb(96, 58, 150), M.Fabric)
	b(V(5.4, 0.6, 5.4), ici(LIEUX.cadeau.X, 0.3, LIEUX.cadeau.Z, 24), BOIS[1], M.WoodPlanks)
	b(V(4.3, 0.8, 4.3), paquet.CFrame * CFrame.new(0, 1.8, 0), VIOLET, M.Fabric)
	for _, t in { V(0.8, 4.3, 4.4), V(4.4, 4.3, 0.8) } do
		b(t, paquet.CFrame * CFrame.new(0, 0.12, 0), OR, M.Fabric)
	end
	for _, c in { -1, 1 } do
		b(V(1.7, 0.8, 0.7), paquet.CFrame * CFrame.new(c * 0.85, 2.75, 0) * CFrame.Angles(0, 0, math.rad(c * 24)), OR, M.Fabric)
	end
	o.lumiere(paquet, 9, 0.6, CHAUD)
	ouvrePage(paquet, "CADEAU DU JOUR", "cadeaux")

	-- Panneau de tôle sur deux poteaux. Regarde +Z.
	local function affiche(cf, l, h, texte, taille)
		local e = o.panneau(d, V(l, h, 0.5), Vector3.zero, rgb(38, 32, 40), texte, taille)
		e.FontFace, e.TextColor3 = OSWALD, rgb(240, 222, 188)
		e.Parent.Parent.CFrame = cf * CFrame.new(0, 2.2 + h / 2, 0)
		for _, x in { -1, 1 } do
			b(V(0.9, h + 4, 0.9), cf * CFrame.new(x * (l / 2 + 0.4), h / 2 + 2, 0), FER, M.CorrodedMetal)
		end
		for _, y in { 2, 2.4 + h } do
			b(V(l + 1.8, 0.8, 0.9), cf * CFrame.new(0, y, 0), POUTRE, M.Wood)
		end
		o.lumiere(sansCorps(b(V(l * 0.4, 0.3, 0.3), cf * CFrame.new(0, h + 3.2, 1.6), CHAUD, M.Neon)), 15, 1, CHAUD)
		return e
	end
	local tableau = lieu("classement", -90)
	local classement = affiche(tableau, 15, 13, "TOP VOLEURS", 58)
	couronne(tableau * CFrame.new(0, 17, 0.2), 1)
	ouvrePage(classement.Parent.Parent, "CLASSEMENT", "classement")
	local quetes = affiche(lieu("quetes", -146), 11, 8, "QUÊTES DU JOUR\n\nTrois missions,\ntrois récompenses\n", 56)
	for k = -1, 1 do -- avis de recherche punaisés sous le panneau
		b(V(2.2, 1.6, 0.1), lieu("quetes", -146) * CFrame.new(k * 3, 3.1, 0.35) * CFrame.Angles(0, 0, math.rad(k * 5)), rgb(206, 186, 146), M.Cardboard)
		b(V(0.3, 0.3, 0.16), lieu("quetes", -146) * CFrame.new(k * 3, 3.7, 0.45), ROUGE, M.Metal)
	end
	ouvrePage(quetes.Parent.Parent, "QUÊTES", "quetes")
	affiche(ici(-20, 0, -30.6, 8), 9.4, 8, "LE CASSE EN 4 TEMPS\n\n1. Entrez par la porte\n2. Remplissez vos sacs\n3. Filez par-derrière\n4. Évitez le cerf", 48)
	-- Guirlandes tendues entre des poteaux : { x, hauteur, z }.
	local function guirlande(p, q, creux)
		local n = 8
		local function point(t)
			return HUB + p:Lerp(q, t) - V(0, math.sin(t * math.pi) * creux, 0)
		end
		for i = 0, n - 1 do
			local p1, p2 = point(i / n), point((i + 1) / n)
			b(V(0.12, 0.12, (p2 - p1).Magnitude), CFrame.lookAt((p1 + p2) / 2, p2), NOIR)
			if i > 0 then
				b(V(0.55, 0.65, 0.55), CFrame.new(p1 - V(0, 0.45, 0)), CHAUD, M.Neon).CastShadow = false
			end
		end
	end
	guirlande(V(-18, 18, -31.6), V(-21, 12.6, -10), 2.4)
	guirlande(V(18, 18, -31.6), V(22, 11.8, -9), 2.4)
	guirlande(V(-21, 12.6, -9), V(-25, 12, 11), 2.4)
	guirlande(V(22, 11.8, -7), V(25, 12, 13), 3)
	guirlande(V(-25, 12, 11), V(-36, 10.6, 9), 2)
	guirlande(V(25, 12, 13), V(39, 15, 9), 2)
	for k, q in { { V(-21, 12.4, -9), V(25, 12, 13) }, { V(22, 11.8, -8), V(-25, 12, 11) } } do -- elles se croisent au-dessus de la place
		guirlande(q[1], q[2], 1.6 + k * 0.5)
	end

	---------------------------------------------------------------- La place : ce qui la rend habitée

	local ACIER = rgb(150, 148, 156)
	-- Le chariot à restes : un vieux frigo sur roues, son auvent rayé, sa plaque chaude. Un décor, rien à acheter.
	do
		local cf = ici(13.4, 0.2, 28.6, 14) -- l'avant regarde la place
		local CREME, RAYE = rgb(214, 198, 164), rgb(150, 44, 38)
		b(V(9, 0.4, 4.6), cf * CFrame.new(0, 1.5, 0), POUTRE, M.WoodPlanks)
		b(V(8.6, 2.6, 4), cf * CFrame.new(0, 3, 0), rgb(74, 108, 104), M.Metal)
		b(V(8.7, 0.24, 0.12), cf * CFrame.new(0, 2.1, -2.02), CREME, M.Metal)
		b(V(8.7, 0.24, 0.12), cf * CFrame.new(0, 3.9, -2.02), CREME, M.Metal)
		b(V(9.6, 0.3, 5.2), cf * CFrame.new(0, 4.4, -0.2), BOIS[2], M.Wood)
		for _, x in { -3.2, 3.2 } do
			for _, z in { -2.2, 2.2 } do
				b(V(0.5, 2.4, 2.4), cf * CFrame.new(x, 1.2, z) * CFrame.Angles(0, math.rad(90), 0), NOIR, M.Rubber, Cy)
				b(V(0.56, 1.1, 1.1), cf * CFrame.new(x, 1.2, z) * CFrame.Angles(0, math.rad(90), 0), ACIER, M.Metal, Cy)
			end
		end
		for _, x in { -4.5, 4.5 } do
			b(V(0.3, 5.6, 0.3), cf * CFrame.new(x, 7, 1.9), FER, M.Metal)
			b(V(0.3, 4.6, 0.3), cf * CFrame.new(x, 6.6, -2.1), FER, M.Metal)
		end
		for k = 0, 7 do
			b(V(1.3, 0.18, 6.2), cf * CFrame.new(-4.55 + k * 1.3, 9.3, -0.5) * CFrame.Angles(math.rad(-10), 0, 0), k % 2 == 0 and CREME or RAYE, M.Fabric)
			b(V(1.28, 0.9, 0.14), cf * CFrame.new(-4.55 + k * 1.3, 8.4, -3.55), k % 2 == 0 and CREME or RAYE, M.Fabric)
		end
		b(V(2.8, 0.24, 2.2), cf * CFrame.new(-2.6, 4.66, -0.4), NOIR, M.Metal) -- la plaque : trois brochettes, une poêle
		for k = 0, 2 do
			b(V(0.1, 0.1, 2.2), cf * CFrame.new(-3.4 + k * 0.6, 4.94, -0.5), BOIS[3], M.Wood)
			for q = 0, 2 do
				b(V(0.42, 0.36, 0.42), cf * CFrame.new(-3.4 + k * 0.6, 4.98, -1.1 + q * 0.5) * CFrame.Angles(0, k + q, 0), ({ rgb(150, 74, 40), rgb(96, 112, 54), rgb(190, 132, 52) })[(k + q) % 3 + 1], M.Slate)
			end
		end
		b(V(0.24, 1.3, 1.3), cf * CFrame.new(-1.7, 4.9, -0.3) * DEBOUT, FER, M.Metal, Cy)
		b(V(1.4, 1.5, 1.5), cf * CFrame.new(0.4, 5.2, 0.4) * DEBOUT, ACIER, M.Metal, Cy) -- la marmite, sa louche
		b(V(0.1, 1.2, 1.2), cf * CFrame.new(0.4, 5.92, 0.4) * DEBOUT, rgb(134, 96, 44), M.Mud, Cy)
		b(V(0.14, 1.8, 0.14), cf * CFrame.new(0.7, 6.5, 0.5) * CFrame.Angles(0, 0, -0.4), ACIER, M.Metal)
		for k = 0, 3 do -- bocaux et conserves cabossées
			b(V(0.9, 0.66, 0.66), cf * CFrame.new(1.9 + k * 0.76, 5, 1.2) * DEBOUT, ({ rgb(130, 48, 40), rgb(180, 150, 70), rgb(84, 108, 74), rgb(150, 148, 142) })[k + 1], k == 1 and M.Glass or M.Metal, Cy)
		end
		b(V(1.6, 0.16, 1.2), cf * CFrame.new(2.6, 4.66, -1.4) * CFrame.Angles(0, 0.3, 0), rgb(176, 130, 76), M.Cardboard)
		b(V(1, 0.5, 0.5), cf * CFrame.new(2.6, 4.98, -1.4) * CFrame.Angles(0, 0.3, 0), rgb(190, 132, 70), M.Slate) -- un sandwich, déjà mordu
		b(V(0.34, 0.56, 0.56), cf * CFrame.new(3.1, 5.02, -1.5) * CFrame.Angles(0, 0.8, 0), rgb(108, 128, 60), M.Fabric)
		local ardoise = o.panneau(d, V(3.4, 3.4, 0.2), Vector3.zero, rgb(32, 36, 38), "MIDI\nles restes\n\nSOIR\nles restes\ndu midi", 60)
		ardoise.FontFace, ardoise.TextColor3 = OSWALD, CREME
		ardoise.Parent.Parent.CFrame = cf * CFrame.new(-6.6, 2.4, -1.2) * CFrame.Angles(math.rad(8), math.rad(160), 0)
		b(V(3.8, 0.3, 0.5), cf * CFrame.new(-6.6, 0.6, -1.1) * CFrame.Angles(0, math.rad(-20), 0), BOIS[2], M.Wood)
		o.lumiere(neon(V(1.2, 0.5, 0.5), cf * CFrame.new(0, 8.5, -0.4), CHAUD), 24, 1.6, CHAUD)
		b(V(5, 1.4, 2.6), cf * CFrame.new(0.4, 0.7, 4), BOIS[1], M.WoodPlanks) -- une palette, pour dépasser du comptoir
		statue("intrus", "Chaos", cf * CFrame.new(0.4, 1.4, 4), 1.05)
	end

	-- Le salon des tricheurs : une bobine de chantier, des pneus à coussin, une partie de cartes en cours.
	do
		local cf = ici(17.4, 0.2, 11.4, 20)
		for _, y in { 0.2, 2.6 } do
			b(V(0.4, 5, 5), cf * CFrame.new(0, y, 0) * DEBOUT, BOIS[3], M.WoodPlanks, Cy)
		end
		b(V(2.4, 2.4, 2.4), cf * CFrame.new(0, 1.4, 0) * DEBOUT, BOIS[2], M.WoodPlanks, Cy)
		for k = 0, 2 do
			local a = k * 2.1 + 0.5
			local s = cf * CFrame.new(math.cos(a) * 4.5, 0, math.sin(a) * 4.5) * CFrame.Angles(0, -a, 0)
			for q = 0, 1 do
				b(V(0.8, 2.8, 2.8), s * CFrame.new(q * 0.12, 0.4 + q * 0.8, 0) * DEBOUT, rgb(30, 29, 34), M.Rubber, Cy)
			end
			b(V(0.5, 2.3, 2.3), s * CFrame.new(0, 1.8, 0) * DEBOUT, ({ ROUGE, rgb(74, 96, 88), rgb(170, 124, 52) })[k + 1], M.Fabric, Cy)
			for q = -1, 1 do -- sa main de cartes, posée face cachée
				b(V(0.5, 0.05, 0.74), cf * CFrame.new(math.cos(a) * 1.7, 2.84 + q * 0.02, math.sin(a) * 1.7) * CFrame.Angles(0, -a + math.pi / 2 + q * 0.3, 0) * CFrame.new(q * 0.3, 0, 0), k == 1 and rgb(212, 206, 190) or rgb(134, 40, 40), M.Fabric)
			end
			for q = 0, k do -- les mises : des capsules
				b(V(0.12, 0.4, 0.4), cf * CFrame.new(math.cos(a + 0.5) * 1.1, 2.86 + q * 0.12, math.sin(a + 0.5) * 1.1) * DEBOUT, OR, M.Metal, Cy)
			end
		end
		b(V(0.9, 0.6, 0.6), cf * CFrame.new(0, 3.2, 0) * DEBOUT, FER, M.Metal, Cy) -- la lanterne
		o.lumiere(neon(V(0.5, 0.6, 0.5), cf * CFrame.new(0, 3.9, 0), CHAUD), 14, 1.1, CHAUD)
		b(V(0.2, 0.9, 0.9), cf * CFrame.new(0, 4.3, 0) * DEBOUT, FER, M.Metal, Cy)
	end

	-- Le caddie, renversé avec son butin de poubelle.
	do
		local cf = ici(-15.4, 1.9, 7.4, 34) * CFrame.Angles(0, 0, math.rad(82))
		for k = 0, 5 do
			for _, s in { -1, 1 } do
				b(V(0.1, 2.4, 0.1), cf * CFrame.new(s * 1.3, 0.2, -1.9 + k * 0.76), ACIER, M.Metal)
			end
			b(V(2.6, 0.1, 0.1), cf * CFrame.new(0, -1, -1.9 + k * 0.76), ACIER, M.Metal)
		end
		for _, y in { -0.6, 0.2, 1.4 } do
			for _, s in { -1, 1 } do
				b(V(0.12, 0.12, 4), cf * CFrame.new(s * 1.3, y, 0), ACIER, M.Metal)
				b(V(2.6, 0.12, 0.12), cf * CFrame.new(0, y, s * 1.95), ACIER, M.Metal)
			end
		end
		b(V(2.8, 0.34, 0.34), cf * CFrame.new(0, 1.8, 2.3), ROUGE, M.Rubber)
		for _, x in { -1, 1 } do
			for _, z in { -1.5, 1.5 } do
				b(V(0.24, 0.8, 0.8), cf * CFrame.new(x, -1.9, z), NOIR, M.Rubber, Cy)
			end
		end
		for k, q in { { -3, 0.7, 1.4, rgb(150, 74, 60) }, { -4.4, 0.5, 0, rgb(168, 138, 100) }, { -3.6, 0.6, -1.8, rgb(84, 104, 96) }, { -5.4, 0.4, 1.6, rgb(190, 150, 70) } } do
			b(V(1.5 - k * 0.14, q[2] * 1.7, 1.1), ici(-15.4 + q[1], q[2] * 0.85 + 0.25, 7.4 + q[3], k * 37), q[4], k % 2 == 0 and M.Cardboard or M.Metal)
		end
	end

	-- Deux panneaux de route volés : le passage de cerfs a reçu quatre coups de griffes.
	for k, q in { { -8.6, 31, 20, 6 }, { -13.6, 15.6, 18, -9 } } do
		local cf = ici(q[1], 0, q[2], q[3]) * CFrame.Angles(0, 0, math.rad(q[4]))
		b(V(0.34, 8, 0.34), cf * CFrame.new(0, 4, 0), FER, M.CorrodedMetal)
		b(V(1.5, 1.4, 1.4), cf * CFrame.new(0, 0.5, 0) * DEBOUT, rgb(108, 104, 110), M.Concrete, Cy)
		local face = cf * CFrame.new(0, 8, 0.24) * CFrame.Angles(0, 0, math.rad(45))
		b(V(3.6, 3.6, 0.14), face, NOIR, M.Metal)
		b(V(3.2, 3.2, 0.16), face * CFrame.new(0, 0, 0.03), rgb(214, 160, 44), M.Metal)
		local dessin = cf * CFrame.new(0, 7.8, 0.4)
		if k == 1 then -- la silhouette d'un cerf qui saute
			for _, t in { { 1.5, 0.6, 0, 0, 14 }, { 0.36, 1, 0.75, 0.5, -24 }, { 0.7, 0.34, 1, 0.95, -6 }, { 0.16, 1, -0.7, -0.6, 26 }, { 0.16, 1, 0.7, -0.45, 44 }, { 0.12, 0.8, 0.7, 1.4, 20 }, { 0.12, 0.7, 1, 1.4, -14 }, { 0.12, 0.4, 0.5, 1.6, 70 } } do
				b(V(t[1], t[2], 0.08), dessin * CFrame.new(t[3] - 0.2, t[4] - 0.2, 0) * CFrame.Angles(0, 0, math.rad(t[5])), NOIR, M.Metal)
			end
			for g = 0, 3 do
				b(V(0.13, 2.8, 0.06), dessin * CFrame.new(-0.9 + g * 0.5, 0.3, 0.05) * CFrame.Angles(0, 0, math.rad(-24)), rgb(90, 74, 66), M.CorrodedMetal)
			end
		else -- et l'autre prévient : ratons
			for _, t in { { 1.7, 1.1, 0, 0, 0 }, { 0.5, 0.5, -0.6, 0.7, 45 }, { 0.5, 0.5, 0.6, 0.7, 45 } } do
				b(V(t[1], t[2], 0.08), dessin * CFrame.new(t[3], t[4], 0) * CFrame.Angles(0, 0, math.rad(t[5])), NOIR, M.Metal)
			end
			for _, s in { -1, 1 } do
				b(V(0.36, 0.3, 0.06), dessin * CFrame.new(s * 0.42, 0.1, 0.06) * CFrame.Angles(0, 0, math.rad(s * 14)), rgb(214, 160, 44), M.Metal)
			end
		end
	end

	-- Linge qui sèche d'un conteneur à l'autre, et une vapeur qui monte des égouts.
	for k = 0, 8 do
		local t = (k + 0.5) / 9
		local p = HUB + V(-48, 17, 20):Lerp(V(48, 25.4, 2), 0.1 + t * 0.3) - V(0, math.sin((0.1 + t * 0.3) * math.pi) * 4.6 + 1.6, 0)
		sansCorps(b(V(1.8 - k % 3 * 0.4, 2.2 + k % 2 * 0.9, 0.12), CFrame.new(p) * CFrame.Angles(0, 0.18, math.rad(k % 3 * 4 - 4)), ({ ROUGE, rgb(196, 188, 170), rgb(66, 88, 112), rgb(170, 124, 52) })[k % 4 + 1], M.Fabric))
	end
	for _, q in { { -17, 21 }, { 26, -2 } } do
		local v = Instance.new("ParticleEmitter")
		v.Texture, v.Rate, v.Lifetime, v.Speed = "rbxasset://textures/particles/smoke_main.dds", 4, NumberRange.new(3, 5), NumberRange.new(1.5, 2.5)
		v.Size, v.Transparency = NumberSequence.new(1.5, 5), NumberSequence.new(0.86, 1)
		v.Color, v.LightInfluence, v.SpreadAngle = ColorSequence.new(rgb(190, 186, 200)), 0.6, Vector2.new(12, 12)
		v.Parent = sansCorps(b(V(2, 0.1, 2), ici(q[1], 0.3, q[2]), NOIR))
		v.Parent.Transparency = 1
	end
	for k, q in { { -4, 13, 24 }, { 24, 15, 2 }, { 4, 14, 34 } } do -- trop d'ombre au sol : trois nappes de clair de lune, sans ombre portée
		local nappe = sansCorps(b(V(0.2, 0.2, 0.2), ici(q[1], q[2], q[3]), NOIR))
		nappe.Transparency = 1
		o.lumiere(nappe, 34, 0.7, k == 2 and CHAUD or rgb(150, 160, 220))
	end
	for _, l in { { V(-48, 25, -20), V(48, 25, -26) }, { V(-48, 17, 20), V(48, 25.4, 2) }, { V(-48, 26, -2), V(24, 34, -33) } } do -- câbles électriques : trois fils noirs dans le ciel
		for k = 0, 5 do
			local function point(t)
				return HUB + l[1]:Lerp(l[2], t) - V(0, math.sin(t * math.pi) * 5, 0)
			end
			local p1, p2 = point(k / 6), point((k + 1) / 6)
			sansCorps(b(V(0.14, 0.14, (p2 - p1).Magnitude + 0.1), CFrame.lookAt((p1 + p2) / 2, p2), NOIR))
		end
	end

	---------------------------------------------------------------- La forêt, noire, derrière les conteneurs, et la lune

	-- Quatre silhouettes tirées au sort : fourni, élancé, dégarni d'un côté, et mort. Chaque étage est deux coins dos à dos, croisés ou non.
	local function coin(taille, cf, teinte)
		local w = Instance.new("WedgePart")
		w.Name, w.Size, w.Color, w.Material, w.CFrame = "Hub", taille, teinte, M.Grass, cf
		w.Anchored, w.CastShadow, w.CanCollide, w.CanTouch, w.CanQuery, w.Parent = true, false, false, false, false, d
	end
	local rangSapin = 0
	local function sapin(x, z, h, teinte)
		rangSapin += 1
		local sorte = rangSapin % 9 == 4 and "mort" or rangSapin % 3 == 0 and "elance" or rangSapin % 4 == 1 and "degarni" or "fourni"
		local pied = ici(x, 0, z, rng:NextNumber(0, 360)) * CFrame.Angles(math.rad(rng:NextNumber(-4, 4)), 0, math.rad(rng:NextNumber(-4, 4)))
		local tronc = rgb(58, 44, 40):Lerp(rgb(78, 70, 66), rng:NextNumber())
		if sorte == "mort" then
			b(V(h * 0.8, h * 0.05, h * 0.05), pied * CFrame.new(0, h * 0.4, 0) * DEBOUT, rgb(84, 76, 74), M.Wood, Cy)
			for k = 0, 6 do
				local long = h * (0.24 - k * 0.022)
				b(V(long, 0.4, 0.4), pied * CFrame.new(0, h * (0.3 + k * 0.075), 0) * CFrame.Angles(0, k * 2.4, math.rad(24 + k * 5)) * CFrame.new(long / 2, 0, 0), rgb(76, 68, 66), M.Wood).CastShadow = false
			end
			return
		end
		local etages = sorte == "elance" and 5 or sorte == "degarni" and 3 or 4
		local large = sorte == "elance" and 0.3 or sorte == "degarni" and 0.4 or 0.47
		local bas = sorte == "degarni" and 0.4 or 0.17
		teinte = teinte:Lerp(rng:NextNumber() < 0.5 and rgb(58, 74, 52) or rgb(40, 62, 74), rng:NextNumber(0, 0.45))
		b(V(h * (bas + 0.14), h * 0.045, h * 0.045), pied * CFrame.new(0, h * (bas + 0.14) / 2, 0) * DEBOUT, tronc, M.Wood, Cy)
		for k = 0, etages - 1 do
			local t = h * large * (1 - k / etages * 0.82) * rng:NextNumber(0.88, 1.12)
			local pas = (1 - bas) / etages
			local haut = h * pas * 1.65
			local centre = pied * CFrame.new(rng:NextNumber(-0.4, 0.4), h * (bas + pas * k) + haut / 2, rng:NextNumber(-0.4, 0.4)) * CFrame.Angles(0, k * 0.55, 0)
			for q = 0, 3 do
				if not (sorte == "degarni" and k < 2 and q == k) then -- il lui manque des branches
					coin(V(t * (k == etages - 1 and 0.22 or 0.6), haut * (q % 2 == 0 and 1 or 0.93), t / 2), centre * CFrame.Angles(0, q * math.pi / 2, 0) * CFrame.new(0, 0, -t / 4), teinte:Lerp(rgb(74, 98, 92), k * 0.08 + q % 2 * 0.07))
				end
			end
		end
	end
	for k = 0, 7 do
		local c = k % 2 == 0 and -1 or 1
		sapin(c * rng:NextNumber(64, 72), -34 + (k // 2) * 22, rng:NextNumber(32, 44), rgb(30, 40, 56))
	end
	for k = 0, 3 do
		sapin(-42 + k * 28, 92 + rng:NextNumber(0, 6), rng:NextNumber(28, 40), rgb(30, 40, 54))
	end
	for _, p in { { -62, -14 }, { 62, 16 }, { -61, 32 }, { 14, 94 } } do
		o.arbre(HUB + V(p[1], 0, p[2]), 1.8)
	end
	-- La vraie lune est éteinte dans le ciel (script Maison), pour garder celle-ci à cette place.
	local lune = CFrame.lookAt(HUB + V(-84, 74, -110), HUB + V(0, 6, 24))
	for _, q in { { 32, 0, 0, 1.2, rgb(130, 126, 210), 0.88 }, { 24, 0, 0, 0.6, rgb(160, 156, 230), 0.74 }, { 18, 0, 0, 0, rgb(226, 222, 250), 0 }, { 4.2, -3.4, 2.6, -0.4, rgb(196, 192, 228), 0 }, { 2.8, 2.8, 4.2, -0.4, rgb(200, 196, 230), 0 }, { 3.6, 2.2, -3.6, -0.4, rgb(196, 192, 228), 0 } } do
		local p = sansCorps(neon(V(0.4, q[1], q[1]), lune * CFrame.new(q[2], q[3], q[4]) * CFrame.Angles(0, math.rad(90), 0), q[5]))
		p.Shape, p.Transparency = Cy, q[6]
	end

	---------------------------------------------------------------- Cercle de départ, au pied du portail

	local z = Instance.new("Folder")
	z.Name = "ZonesDepart"
	local cercle = HUB + LIEUX.portail
	local function disque(epaisseur, diametre, y, transparence, couleur, nom)
		local p = o.bloc(z, V(epaisseur, diametre, diametre), Vector3.zero, couleur, M.Neon, nom, Cy)
		p.CFrame = CFrame.new(cercle + V(0, y, 0)) * DEBOUT
		p.Transparency, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = transparence, false, false, false, false
		return p
	end
	disque(0.06, 14, 0.26, 0, rgb(150, 100, 220), "Anneau")
	local verre = disque(0.1, 13.2, 0.29, 0.45, rgb(52, 32, 80), "ZoneDepart")
	o.lumiere(verre, 11, 0.5, VIOLET)
	local bas, haut = Instance.new("Attachment"), Instance.new("Attachment")
	bas.Position, haut.Position = Vector3.zero, V(18, 0, 0) -- l'axe X du disque couché est vertical
	bas.Parent, haut.Parent = verre, verre
	for _, largeur in { 13, 10, 7, 4 } do
		local f = Instance.new("Beam")
		f.Attachment0, f.Attachment1, f.Width0, f.Width1 = bas, haut, largeur, largeur * 0.8
		f.FaceCamera, f.Segments, f.LightEmission, f.Color = true, 1, 1, ColorSequence.new(VIOLET)
		f.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.93), NumberSequenceKeypoint.new(0.5, 0.98), NumberSequenceKeypoint.new(1, 1) })
		f.Parent = verre
	end
	z.Parent = workspace
	---------------------------------------------------------------- L'arrière-cour, derrière l'arrivée : le musée du casse, la piste, et le mirador au milieu

	do
		local ACIER, SOL = rgb(126, 122, 130), rgb(60, 57, 72)
		-- Le tour : des conteneurs, comme devant. Au-dessus, quatre murs invisibles : le mirador est assez haut pour sauter dehors.
		for _, c in {
			{ -36, 0, 82, 180, GRIS_C }, { -18, 0, 82, 180, BLEU_C }, { 0, 0, 82, 180, ROUILLE }, { 18, 0, 82, 180, VERT_C }, { 36, 0, 82, 180, ROUGE_C },
			{ -52, 0, 54, 90, ORANGE_C }, { -52, 0, 72, 90, ROUGE_C }, { 52, 0, 54, -90, BLEU_C }, { 52, 0, 72, -90, VIOLET_C },
			{ -28, 1, 82, 181, ROUGE_C }, { 27, 1, 82, 178, BLEU_C }, { -52, 1, 63, 91, VERT_C }, { 52, 1, 64, -88, GRIS_C },
		} do
			conteneur(ici(c[1], c[2] * 8.4, c[3], c[4]), c[5], A)
		end
		for _, m in { { 106, 1, 0, 78.4 }, { 1, 32, -48.4, 64 }, { 1, 32, 48.4, 64 }, { 106, 1, 0, 49.8 } } do
			local mur = b(V(m[1], 40, m[2]), ici(m[3], 28.4, m[4]), NOIR)
			mur.Transparency, mur.CanQuery, mur.CastShadow = 1, false, false
		end
		for k = 0, 11 do -- de grandes dalles, moins soignées que devant
			auSol(V(15, 0.2, 13.6), -40 + k % 6 * 16, 0.08 + k % 3 * 0.02, 57.6 + k // 6 * 14, k % 5 - 2, SOL:Lerp(NOIR, k % 4 * 0.08), M.Concrete).Reflectance = 0.05
		end
		for k, f in { { -12, 60, 9 }, { 14, 72, 8 } } do
			auSol(V(0.1, f[3], f[3] * 0.6), f[1], 0.24, f[2], k * 40, rgb(34, 36, 52), M.Glass, Cy).Reflectance = 0.3
		end
		-- L'entrée : un couloir entre deux conteneurs, un néon dessus, une flèche peinte depuis l'arrivée.
		neonMot(ici(0, 10.4, 41.6, 180), 13, 2.8, "ARRIÈRE-COUR", rgb(255, 150, 40), 90)
		b(V(19, 1.2, 1.2), ici(0, 8.4, 42.3), POUTRE, M.Wood)
		b(V(19, 1.2, 1.2), ici(0, 8.4, 49.6), POUTRE, M.Wood)
		o.lumiere(neon(V(5, 0.3, 0.5), ici(0, 7.6, 46), CHAUD), 20, 1.2, CHAUD)
		for k = 0, 2 do
			for _, c in { -1, 1 } do
				auSol(V(0.7, 0.03, 3.2), c, 0.24, 30 + k * 4.4, c * -42, rgb(196, 150, 58), M.Concrete).Transparency = 0.25 + k % 2 * 0.2
			end
		end

		-- Le musée du casse : le vrai butin, sa valeur et la place qu'il prend. On apprend quoi voler avant d'entrer dans la maison.
		do
			local cf = ici(33, 0, 72, 180)
			b(V(25, 0.4, 11), cf * CFrame.new(0, 0.2, 0), rgb(84, 78, 88), M.Concrete)
			b(V(25, 9.6, 0.5), cf * CFrame.new(0, 4.8, -5.4), rgb(72, 42, 44), M.WoodPlanks)
			b(V(26, 0.5, 12), cf * CFrame.new(0, 9.8, -0.4) * CFrame.Angles(math.rad(3), 0, 0), ROUILLE, M.CorrodedMetal)
			for _, x in { -1, 1 } do
				b(V(0.5, 9.6, 10.4), cf * CFrame.new(x * 12.4, 4.8, 0), rgb(72, 42, 44), M.WoodPlanks)
				b(V(0.9, 9.8, 0.9), cf * CFrame.new(x * 12.2, 4.9, 5.2), POUTRE, M.Wood)
			end
			neonMot(cf * CFrame.new(0, 11.6, 5.6), 17, 2.8, "MUSÉE DU CASSE", rgb(255, 196, 96), 90)
			b(V(19, 0.05, 4), cf * CFrame.new(0, 0.44, 2.6), rgb(112, 36, 38), M.Carpet).CanCollide = false
			for k, n in { 1, 2, 0, 4, 11, 12, 14 } do -- le diadème au milieu ; les autres viennent de la liste de Partie
				local x, milieu = (k - 3.5) * 3.3 - 1.6, n == 0
				if milieu then
					x = 0
				else
					x = ({ -10, -6.7, 0, -3.4, 3.4, 6.7, 10 })[k]
				end
				local haut = milieu and 3 or 2.2
				b(V(2.3, haut, 2.3), cf * CFrame.new(x, 0.4 + haut / 2, -2.6), rgb(50, 44, 52), M.Marble)
				b(V(2.6, 0.24, 2.6), cf * CFrame.new(x, 0.5 + haut, -2.6), OR:Lerp(NOIR, 0.3), M.Metal)
				local nom, valeur, places = o.exposer(d, cf * CFrame.new(x, haut + 1.75, -2.6) * CFrame.Angles(0, math.pi, 0), n)
				local e = o.panneau(d, V(2.9, 1.5, 0.12), Vector3.zero, rgb(38, 32, 40), nom .. "\n$" .. valeur .. ", " .. places .. (places > 1 and " places" or " place") .. (milieu and "\ncompte double" or ""), 60)
				e.FontFace, e.TextColor3 = OSWALD, milieu and OR or rgb(240, 222, 188)
				e.Parent.Parent.CFrame = cf * CFrame.new(x, 1.5, -1.36) * CFrame.Angles(math.rad(-8), 0, 0)
			end
			for _, x in { -6.6, 6.6 } do
				b(V(0.4, 1.5, 1.5), cf * CFrame.new(x, 8.4, 0.4) * DEBOUT, rgb(48, 54, 58), M.Metal, Cy)
				o.lumiere(neon(V(0.7, 0.4, 0.7), cf * CFrame.new(x, 8, 0.4), CHAUD), 18, 1.5, CHAUD)
			end
			for k = -2, 1 do -- le cordon rouge
				b(V(0.24, 2.4, 0.24), cf * CFrame.new(k * 5 + 2.5, 1.6, 0.4), OR, M.Metal)
				if k < 1 then
					b(V(4.8, 0.2, 0.2), cf * CFrame.new(k * 5 + 5, 2.5, 0.4), ROUGE, M.Fabric).CanCollide = false
				end
			end
		end

		-- La piste : des dalles récupérées qui s'allument sous les pas (le Menu les anime), une sono de machines à laver, deux habitués.
		do
			local cf = ici(-32, 0, 66, 90)
			b(V(21, 0.5, 21), cf * CFrame.new(0, 0.25, 0), rgb(40, 38, 46), M.DiamondPlate)
			for x = -2, 2 do
				for z = -2, 2 do
					local dalle = b(V(3.7, 0.16, 3.7), cf * CFrame.new(x * 4, 0.56, z * 4), ({ rgb(112, 58, 40), rgb(116, 84, 40), rgb(48, 74, 78) })[(x + z * 2) % 3 + 1], M.Neon, nil, "Dalle")
					dalle.CastShadow = false
				end
			end
			for _, x in { -1, 1 } do
				for k = 0, 1 do
					local c = cf * CFrame.new(x * 7.6, 2.3 + k * 3.7, -12.4) * CFrame.Angles(0, x * -0.24, 0)
					b(V(3.6, 3.6, 3.2), c, k == 0 and rgb(176, 172, 164) or rgb(120, 146, 150), M.Metal)
					for q, t in { { 2.7, FER }, { 2.2, NOIR }, { 0.8, ACIER } } do
						b(V(0.2, t[1], t[1]), c * CFrame.new(0, -0.2, 1.6 + q * 0.06) * CFrame.Angles(0, math.rad(90), 0), t[2], M.Metal, Cy)
					end
				end
			end
			b(V(8, 3.2, 2.2), cf * CFrame.new(0, 1.9, -12.4), BOIS[2], M.WoodPlanks) -- la table de mixage : deux poubelles, leurs couvercles en platines
			b(V(8.6, 0.3, 2.8), cf * CFrame.new(0, 3.6, -12.4), BOIS[3], M.Wood)
			for _, x in { -2.2, 2.2 } do
				b(V(0.2, 2.2, 2.2), cf * CFrame.new(x, 3.85, -12.4) * DEBOUT, ACIER, M.Metal, Cy)
				b(V(0.24, 0.7, 0.7), cf * CFrame.new(x, 3.88, -12.4) * DEBOUT, ROUGE, M.Metal, Cy)
			end
			neonMot(cf * CFrame.new(0, 11.4, -13.6), 11, 2.8, "LA PISTE", rgb(255, 96, 60), 100)
			for _, x in { -4.6, 4.6 } do
				b(V(0.5, 12, 0.5), cf * CFrame.new(x, 6, -14), FER, M.CorrodedMetal)
			end
			o.lumiere(sansCorps(b(V(0.4, 0.4, 0.4), cf * CFrame.new(0, 7, 0), CHAUD, M.Neon)), 26, 1.7, rgb(255, 140, 80))
			local affichette = o.panneau(d, V(4.4, 2.6, 0.2), Vector3.zero, rgb(38, 32, 40), "TOUCHE B\npour danser", 70)
			affichette.FontFace, affichette.TextColor3 = OSWALD, rgb(240, 222, 188)
			affichette.Parent.Parent.CFrame = cf * CFrame.new(0, 1.9, -11.2)
			for k, q in { { "Chaos", 0, -15.2, 0.6, 2 }, { "Carry", 6, 4, 0.64, 4 } } do -- le DJ et son meilleur client
				local corps = o.creerCorps("intrus", q[1])
				if corps then
					corps.HumanoidRootPart.Anchored = true
					corps:AddTag("Statue")
					corps:SetAttribute("Danse", q[5])
					corps:PivotTo(cf * CFrame.new(q[2], q[4] + corps:GetAttribute("Bas"), q[3]) * CFrame.Angles(0, k == 1 and math.pi or 2.4, 0))
					corps.Parent = d
				end
			end
			b(V(3, 0.6, 2.4), cf * CFrame.new(0, 0.3, -15.2), BOIS[1], M.WoodPlanks) -- son estrade
		end

		-- Le mirador : un échafaudage à grimper, palier par palier. En haut : le manoir par-dessus les conteneurs, et une cloche que tout le hub entend.
		do
			local cx, cz, HAUT_T = 0, 67, 25
			for k = 0, 3 do
				b(V(0.8, HAUT_T + 7, 0.8), ici(cx + (k % 2 - 0.5) * 11, (HAUT_T + 7) / 2, cz + (k // 2 - 0.5) * 11), FER, M.CorrodedMetal)
			end
			for n = 0, 4 do
				for k = 0, 1 do -- croisillons sur deux faces : les deux autres restent ouvertes
					sansCorps(b(V(0.35, 12, 0.35), ici(cx + (k - 0.5) * 11.2, 2.8 + n * 5, cz) * CFrame.Angles(math.rad(n % 2 == 0 and 65 or -65), 0, 0), ORANGE_C, M.CorrodedMetal))
				end
			end
			-- Les paliers montent en tournant : 4,2 studs d'écart, un saut suffit. Le cinquième est sous le trou.
			for n = 1, 5 do
				local angle = CFrame.new(HUB + V(cx, n * 4.2, cz)) * CFrame.Angles(0, (2 - n) * math.pi / 2, 0)
				b(V(4.6, 0.4, 5), angle * CFrame.new(3.1, 0, 2.6), n % 2 == 0 and BOIS[1] or BOIS[3], M.WoodPlanks)
				b(V(4.8, 0.3, 0.3), angle * CFrame.new(3.1, -0.3, 0.3), FER, M.Metal)
				b(V(4.8, 0.3, 0.3), angle * CFrame.new(3.1, -0.3, 4.9), FER, M.Metal)
			end
			caisse(ici(cx + 3.4, 0, cz - 7.6, 14), 2.4, BRUT)
			-- La plate-forme : trois quarts de plancher, le dernier quart est le trou par où l'on arrive.
			local y = HAUT_T
			b(V(5.6, 0.5, 11.6), ici(cx - 3, y, cz), BOIS[2], M.WoodPlanks)
			b(V(6, 0.5, 5.6), ici(cx + 2.8, y, cz + 3), BOIS[4], M.WoodPlanks)
			for _, r in { { 11.6, 0, -5.6, 0 }, { 11.6, 0, 5.6, 0 }, { 11.6, -5.6, 0, 90 }, { 11.6, 5.6, 0, 90 } } do -- garde-corps
				for _, h in { 1.7, 3.2 } do
					b(V(r[1], 0.3, 0.3), ici(cx + r[2], y + h, cz + r[3], r[4]), OR:Lerp(NOIR, 0.35), M.Metal)
				end
			end
			b(V(13.4, 0.5, 13.4), ici(cx, y + 7.6, cz) * CFrame.Angles(math.rad(4), 0, 0), ROUILLE, M.CorrodedMetal)
			o.lumiere(neon(V(0.8, 0.6, 0.8), ici(cx + 2, y + 6.9, cz + 2), CHAUD), 20, 1.2, CHAUD)
			-- La longue-vue, braquée sur le manoir.
			b(V(0.3, 3, 0.3), ici(cx - 3, y + 1.7, cz - 4), ACIER, M.Metal)
			b(V(3.2, 0.8, 0.8), ici(cx - 3, y + 3.5, cz - 4.2, 90) * CFrame.Angles(0, 0, math.rad(6)), OR:Lerp(NOIR, 0.3), M.Metal, Cy)
			-- La cloche : une casserole géante.
			b(V(0.16, 1.6, 0.16), ici(cx - 3, y + 6.6, cz + 2.6), NOIR, M.Metal)
			local cloche = b(V(1.8, 2.4, 2.4), ici(cx - 3, y + 4.9, cz + 2.6) * DEBOUT, OR:Lerp(ROUILLE, 0.35), M.Metal, Cy)
			b(V(0.3, 2.9, 2.9), ici(cx - 3, y + 4, cz + 2.6) * DEBOUT, OR:Lerp(ROUILLE, 0.2), M.Metal, Cy)
			local prompt = Instance.new("ProximityPrompt")
			prompt.ObjectText, prompt.ActionText, prompt.Style = "Cloche", "Sonner", Enum.ProximityPromptStyle.Custom
			prompt.MaxActivationDistance, prompt.RequiresLineOfSight, prompt.Parent = 7, false, cloche
			local prochain = 0
			prompt.Triggered:Connect(function()
				if os.clock() > prochain then -- une fois toutes les quatre secondes, pour les oreilles des autres
					prochain = os.clock() + 4
					o.jouerSon("cloche", cloche.Position, 1.4, 0.7, 260)
				end
			end)
		end
		guirlande(V(-11, 12, 50), V(-22, 12, 78), 2)
		guirlande(V(11, 12, 50), V(20.4, 10, 66.6), 2)
		sacs(14, 77, 6, 4)
		sacs(-13, 76, 5, 3)
		pneus(44, 53, 4)
		tas(43, 58, 4, 8)
		epave(ici(24, 0, 55, 68), rgb(84, 92, 74), true, false)
	end

	d.Parent = o.decor
	return { cercle = cercle, compte = compte, classement = classement }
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
		b(3.9, 1.1, 3.3, 0, 0.4, 0, CUIR, M.Leather)
		b(3.9, 3.2, 0.9, 0, 1.4, -1.35, CUIR, M.Leather, rad(-6))
		b(2.5, 0.6, 2.4, 0, 1.45, 0.4, CUIR:Lerp(CREME, 0.15), M.Leather)
		deux(function(s)
			b(0.85, 1.7, 3.2, s * 1.6, 0.7, 0.1, CUIR, M.Leather)
			b(1, 0.3, 3.3, s * 1.6, 2.35, 0.1, SOMBRE, M.Wood)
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
		b(7, 16.2, 2.4, 0, 7.1, -0.4, CREME:Lerp(PIERRE, 0.5), M.Plaster)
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

---------------------------------------------------------------- Dehors de la maison : le manoir, la serre, le garage et les camionnettes des voleurs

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

-- Le convoi des voleurs, au fond du jardin : trois véhicules moteur allumé, un raton au volant. Chargé, un véhicule file vers l'horizon. On charge le butin par l'arrière de celui du milieu.
-- `o` en plus : zone, panneau. Renvoie ranger(objet) : le butin livré s'empile dans la camionnette, à la vue de tous.
local function convoi(o)
	local M, V, rgb = Enum.Material, Vector3.new, o.rgb
	local Cy, NOIR, VERRE = Enum.PartType.Cylinder, rgb(26, 24, 25), rgb(70, 92, 108)
	local vehicules = {}
	local function fourgon(cf, couleur, mots, ouvert) -- l'arrière regarde +Z
		local van = Instance.new("Model")
		van.Name, van.WorldPivot, van.Parent = "Fourgon", cf, o.dossier
		table.insert(vehicules, { van = van, cf = cf, libre = 0 })
		local chauffeur = o.chauffeur(#vehicules)
		if chauffeur then
			chauffeur:ScaleTo(chauffeur:GetScale() * 0.8)
			chauffeur.HumanoidRootPart.Anchored = true
			chauffeur:AddTag("Statue") -- le script client le fait respirer et saluer
			chauffeur:PivotTo(cf * CFrame.new(-1.5, 2.2 + chauffeur:GetAttribute("Bas") * 0.8, -3))
			chauffeur.Parent = van
		end
		local function p(l, h, pr, x, y, z, teinte, matiere, rot, forme)
			local q = o.bloc(van, V(l, h, pr), Vector3.zero, teinte or couleur, matiere or M.Metal, "Camionnette", forme)
			q.CFrame = cf * CFrame.new(x, y, z) * (rot or CFrame.identity)
			q.CastShadow = l * h * pr > 12
			return q
		end
		local sombre = couleur:Lerp(NOIR, 0.35)
		p(6.6, 0.5, 11.6, 0, 1.5, 0, sombre)
		p(6.2, 0.2, 7.4, 0, 1.85, 2, rgb(96, 72, 54), M.WoodPlanks)
		for _, c in { -1, 1 } do
			p(0.3, 5.4, 7.8, c * 3.15, 4.4, 1.9)
			p(0.36, 0.5, 11.4, c * 3.18, 3, 0, rgb(226, 170, 60)) -- bande jaune
			for _, z in { -3.6, 3.4 } do
				p(0.9, 2.6, 2.6, c * 2.9, 1.3, z, NOIR, M.Rubber, nil, Cy)
				p(1, 1.2, 1.2, c * 2.95, 1.3, z, rgb(150, 150, 156), nil, nil, Cy)
			end
			p(1, 0.8, 0.2, c * 2.4, 2.6, -5.9, rgb(255, 236, 190), M.Neon)
			local feu = p(0.5, 1.2, 0.2, c * 3, 2.6, 5.86, rgb(255, 40, 36), M.Neon)
			if c > 0 then
				o.lumiere(feu, 10, 0.8, rgb(255, 60, 50))
			end
			if ouvert then -- portes arrière grandes ouvertes
				p(0.25, 5.2, 3, c * 4.4, 4.4, 6.6, couleur, nil, CFrame.Angles(0, c * math.rad(-62), 0))
			else
				p(3.05, 5.2, 0.25, c * 1.55, 4.4, 5.75, couleur:Lerp(NOIR, 0.12))
			end
		end
		p(6.6, 0.3, 7.8, 0, 7.2, 1.9)
		p(6.4, 5.4, 0.3, 0, 4.4, -2, sombre) -- cloison
		p(6.4, 2.6, 3.8, 0, 3, -3.9) -- cabine
		p(6.2, 2.4, 0.12, 0, 5.4, -4.5, VERRE, M.Glass).Transparency = 0.75
		p(0.12, 2.4, 2.6, 3.1, 5.4, -3.2, VERRE, M.Glass).Transparency = 0.75 -- rien du côté du chauffeur : vitre baissée
		for _, c in { -1, 1 } do
			p(0.3, 2.5, 0.3, c * 3, 5.45, -4.45)
		end
		p(0.14, 1.3, 1.3, -1.5, 4.5, -4, NOIR, M.Rubber, CFrame.Angles(math.rad(50), 0, 0) * CFrame.Angles(0, 0, math.rad(90)), Cy).CastShadow = false -- le volant
		p(6.4, 0.3, 3, 0, 6.8, -3.2)
		p(6.8, 0.8, 0.5, 0, 1.6, -5.95, rgb(70, 70, 76))
		p(6.8, 0.6, 0.6, 0, 1.6, 5.95, rgb(70, 70, 76))
		local phare = p(0.2, 0.2, 0.2, 0, 2.6, -6.1, rgb(255, 236, 190), M.Neon)
		local faisceau = Instance.new("SpotLight")
		faisceau.Face, faisceau.Range, faisceau.Angle, faisceau.Brightness, faisceau.Parent = Enum.NormalId.Front, 24, 70, 1.6, phare
		local pot = p(0.9, 0.4, 0.4, 2.2, 1.1, 6.2, rgb(60, 58, 62), nil, CFrame.Angles(0, math.rad(90), 0), Cy)
		local fumee = Instance.new("Smoke")
		fumee.Color, fumee.Opacity, fumee.RiseVelocity, fumee.Size, fumee.Parent = rgb(150, 148, 156), 0.08, 1, 0.6, pot
		for _, c in { -1, 1 } do
			local e = o.panneau(van, V(6.6, 2, 0.12), Vector3.zero, couleur, mots, 60)
			e.TextColor3 = rgb(250, 240, 214)
			e.Parent.Parent.CFrame = cf * CFrame.new(c * 3.36, 5.4, 1.9) * CFrame.Angles(0, math.rad(c * 90), 0)
		end
		return p
	end
	local milieu = CFrame.new(o.zone.X, 0, o.zone.Z - 8.2)
	local p = fourgon(milieu, rgb(206, 200, 190), "DÉMÉNAGEMENT\nEXPRESS", true)
	fourgon(CFrame.new(o.zone.X - 17, 0, o.zone.Z - 5) * CFrame.Angles(0, math.rad(-38), 0), rgb(70, 92, 84), "PIZZA\nPAS SUSPECTE")
	fourgon(CFrame.new(o.zone.X + 17, 0, o.zone.Z - 5) * CFrame.Angles(0, math.rad(38), 0), rgb(150, 74, 44), "PLOMBIER\nDE NUIT")
	o.lumiere(p(2.4, 0.2, 1, 0, 6.95, 2, rgb(255, 214, 150), M.Neon), 16, 1.4, rgb(255, 206, 140))
	p(5.4, 0.2, 5, 0, 0.98, 8, rgb(120, 118, 124), M.DiamondPlate, CFrame.Angles(math.rad(20), 0, 0)).CanCollide = false -- rampe
	-- Au sol : la zone où l'on livre, et des cônes
	local function rond(d, h, couleur, matiere, voile, nom)
		local q = o.bloc(o.dossier, V(h, d, d), o.zone + V(0, 0.05 + h / 2, 0), couleur, matiere, nom, Cy)
		q.CFrame *= CFrame.Angles(0, 0, math.rad(90))
		q.CanCollide, q.CastShadow, q.Transparency = false, false, voile
		return q
	end
	rond(19, 0.06, rgb(255, 190, 80), M.Neon, 0.55, "ZoneLivraison")
	rond(17.6, 0.1, rgb(58, 48, 40), M.Mud, 0, "ZoneLivraison")
	for k = 0, 5 do
		local a = math.rad(k * 60 + 30)
		local pied = o.zone + V(math.cos(a) * 9.6, 0, math.sin(a) * 9.6)
		if pied.Z > o.zone.Z - 2 and k ~= 1 then -- pas celui du milieu : c'est par là qu'on court
			for e, d in { 1.5, 1, 0.5 } do
				local q = o.bloc(o.dossier, V(0.8, d, d), pied + V(0, e * 0.8 - 0.4, 0), e == 2 and rgb(240, 236, 226) or rgb(232, 98, 36), M.SmoothPlastic, "Cone", Cy)
				q.CFrame *= CFrame.Angles(0, 0, math.rad(90))
				q.CanCollide = false
			end
		end
	end
	-- Autour : cartons déjà prêts, un diable, deux projecteurs de chantier.
	local function pose(l, h, pr, x, y, z, couleur, matiere, rot)
		local q = o.bloc(o.dossier, V(l, h, pr), Vector3.zero, couleur, matiere, "Camionnette")
		q.CFrame = CFrame.new(o.zone + V(x, y + h / 2, z)) * (rot or CFrame.identity)
		q.CastShadow = l * h * pr > 12
		return q
	end
	local CARTON = rgb(156, 116, 74)
	for k, d in { { -9.6, 0, -6, 2.8 }, { -7.4, 0, -7.6, 2.2 }, { -9.2, 2.8, -6.4, 2 }, { 8.6, 0, -7, 2.6 }, { 28, 0, -8, 3 }, { 25.4, 0, -9, 2.4 }, { 27.4, 3, -8.4, 2 }, { -29, 0, -7, 2.8 } } do
		pose(d[4], d[4], d[4], d[1], d[2], d[3], CARTON:Lerp(NOIR, k % 3 * 0.1), M.Cardboard, CFrame.Angles(0, k * 0.7, 0))
		pose(d[4] + 0.04, 0.06, 0.5, d[1], d[2] + d[4], d[3], rgb(196, 176, 130), nil, CFrame.Angles(0, k * 0.7, 0)).CanCollide = false
	end
	for _, c in { -1, 1 } do
		pose(0.2, 5, 0.2, 9.4 + c * 0.8, 0.3, -3.4, rgb(170, 44, 38), M.Metal, CFrame.Angles(-0.25, 0, 0)).CanCollide = false -- le diable
		pose(0.4, 1.1, 1.1, 9.4 + c * 1.1, 0, -3, NOIR, M.Rubber).CanCollide = false
		pose(0.4, 9, 0.4, c * 25, 0, 6, NOIR, M.Metal)
		local tete = pose(2, 1.2, 0.8, c * 25, 8.6, 6, rgb(60, 58, 62), M.Metal)
		local verre = pose(1.7, 0.9, 0.2, c * 25, 8.75, 5.5, rgb(255, 214, 150), M.Neon)
		o.lumiere(verre, 34, 1.7, rgb(255, 200, 130))
		tete.CanCollide = false
	end
	pose(1.9, 0.2, 1.4, 9.4, 0.3, -3.6, rgb(120, 122, 128), M.Metal).CanCollide = false

	-- La route : plate jusqu'à la colline, puis une montée. Derrière la crête, on ne voit plus rien : c'est l'horizon.
	local r = o.route
	local function dalle(l, h, z1, y1, z2, y2, couleur, matiere, x) -- le dessus passe par les deux points
		local a, b = V(x or 0, y1, z1), V(x or 0, y2, z2)
		local q = o.bloc(o.dossier, V(l, h, (b - a).Magnitude), Vector3.zero, couleur, matiere, "Route")
		q.CFrame, q.CastShadow = CFrame.lookAt((a + b) / 2, b) * CFrame.new(0, -h / 2, 0), false
	end
	dalle(46, 5, r.plat + 1, 0, r.crete, r.haut - 0.1, rgb(54, 56, 40), M.Grass)
	dalle(13, 0.3, -110, 0.16, r.plat, 0.16, rgb(46, 44, 50), M.Asphalt)
	dalle(13, 0.4, r.plat, 0.16, r.crete, r.haut + 0.1, rgb(46, 44, 50), M.Asphalt)
	for k = 0, 13 do
		local z = -114 - k * 8
		local function y(ou)
			return math.max(r.plat - ou, 0) / (r.plat - r.crete) * r.haut + 0.24
		end
		dalle(0.5, 0.1, z, y(z), z - 4, y(z - 4), rgb(214, 196, 140), M.SmoothPlastic)
		if k % 3 == 1 then -- bornes à réflecteur
			for _, c in { -1, 1 } do
				o.bloc(o.dossier, V(0.4, 2.4, 0.4), V(c * 7.6, y(z) + 1.2, z), rgb(226, 220, 206), M.SmoothPlastic, "Route")
				o.bloc(o.dossier, V(0.44, 0.4, 0.44), V(c * 7.6, y(z) + 2, z), rgb(255, 92, 40), M.Neon, "Route")
			end
		end
	end
	for _, q in { { 84, 0.9, rgb(255, 120, 60) }, { 64, 0.8, rgb(255, 132, 66) }, { 46, 0, rgb(255, 176, 104) } } do -- la lune rousse, à moitié couchée
		local disque = o.bloc(o.dossier, V(0.4, q[1], q[1]), V(0, r.haut + 11, r.crete - 95 - q[1] * 0.05), q[3], M.Neon, "LuneRousse", Cy)
		disque.CFrame *= CFrame.Angles(0, math.rad(90), 0)
		disque.Transparency, disque.CastShadow, disque.CanCollide = q[2], false, false
	end

	-- Range le butin dans le premier véhicule présent et rend ceux qui partent (tous, à la dernière livraison).
	return function(objets, dernier)
		local t, choisi = os.clock(), vehicules[1]
		for _, v in vehicules do
			if v.libre <= t and not dernier then -- la dernière fois, toujours celui du milieu : ses portes sont ouvertes, l'équipage saute dedans
				choisi = v
				break
			end
		end
		for n, objet in objets do
			local rang = (n - 1) % 6
			objet.CFrame = choisi.cf * CFrame.new(rang % 3 * 1.95 - 1.95, 2.9 + (n - 1) // 6 * 1.7, 0.2 + rang // 3 * 2.4) * CFrame.Angles(0, math.rad(n * 37 % 50 - 25), 0)
			objet.ProximityPrompt.Enabled, objet.Parent = false, choisi.van
			if not dernier then
				game:GetService("Debris"):AddItem(objet, r.absence / 2) -- parti derrière la crête
			end
		end
		local partants = { choisi.van }
		for _, v in dernier and vehicules or {} do
			if v ~= choisi and v.libre <= t then
				table.insert(partants, v.van)
			end
		end
		choisi.libre = t + r.absence
		return partants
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
end

-- Les lieux : la même charpente, un autre endroit. Repeint la maison déjà construite, change le sol, l'air et ce qu'on y trouve.
-- `o` : { maison, terrain, bloc, lattes, mur, boiserie, oublier } ; sans maison, on remet seulement le sol et l'air du manoir.
local TERRE = {
	manoir = { Grass = Color3.fromRGB(52, 62, 42), LeafyGrass = Color3.fromRGB(58, 58, 40), Ground = Color3.fromRGB(74, 62, 50), Mud = Color3.fromRGB(44, 36, 30) },
	chalet = { Grass = Color3.fromRGB(196, 208, 226), LeafyGrass = Color3.fromRGB(182, 196, 218), Ground = Color3.fromRGB(156, 166, 186), Mud = Color3.fromRGB(116, 122, 138) },
	abandonnee = { Grass = Color3.fromRGB(62, 64, 44), LeafyGrass = Color3.fromRGB(74, 66, 40), Ground = Color3.fromRGB(58, 50, 42), Mud = Color3.fromRGB(34, 32, 28) },
}
local function lieu(id, o)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	for nom, couleur in TERRE[id] do
		o.terrain:SetMaterialColor(M[nom], couleur)
	end
	local maison = o.maison
	if id == "manoir" or not maison then
		return
	end
	local rng, d = Random.new(), maison.dossier
	local function piece(taille, cf, couleur, matiere, nom)
		local p = o.bloc(d, taille, cf.Position, couleur, matiere, nom)
		p.CFrame, p.CanCollide, p.CanQuery, p.CastShadow = cf, false, false, false
		return p
	end
	local chalet = id == "chalet"
	local RONDINS, PIN, NEIGE = C(98, 62, 40), C(158, 108, 68), C(222, 230, 242)
	local function est(p, couleur) -- même couleur, à l'arrondi près
		return (p.Color.R - couleur.R) ^ 2 + (p.Color.G - couleur.G) ^ 2 + (p.Color.B - couleur.B) ^ 2 < 1e-4
	end
	local n = 0
	for _, p in d:GetDescendants() do
		n += 1
		if n % 1500 == 0 then
			task.wait() -- pas tout dans la même image
		end
		if p:IsA("Texture") and p.Parent.Name == "PapierPeint" then
			if chalet then
				p.Color3 = p.Color3:Lerp(PIN, 0.7)
			else
				p.Color3 = p.Color3:Lerp(C(96, 100, 84), 0.62)
			end
		elseif p:IsA("BasePart") then
			local dessus = p.Position.Y + p.Size.Y / 2
			if est(p, o.mur) or p.Material == M.WoodPlanks and p.Color.B > p.Color.R * 1.25 then -- le bardage, les tours et les volets
				p.Color = (chalet and RONDINS or C(94, 92, 84)):Lerp(Color3.new(), rng:NextNumber(0, 0.16))
			elseif est(p, o.boiserie) then
				p.Color = chalet and C(74, 46, 32) or C(142, 136, 120)
			elseif p.Material == M.RoofShingles then
				if chalet then
					p.Color, p.Material = NEIGE, M.Snow
				else
					p.Color = C(56, 60, 48)
				end
			elseif p.Name == "PapierPeint" then
				if chalet then
					p.Color, p.Material = p.Color:Lerp(PIN, 0.75), M.WoodPlanks
				else
					p.Color = p.Color:Lerp(C(82, 86, 70), 0.62)
				end
			elseif p.Name == "Mur" and p.Material == M.SmoothPlastic then -- l'étage et le haut du grand salon
				p.Color = chalet and p.Color:Lerp(PIN, 0.75) or p.Color:Lerp(C(82, 86, 70), 0.62)
				p.Material = chalet and M.WoodPlanks or p.Material
			elseif not chalet and p.Material == M.Neon and (p.Name == "Croisee" or p.Name == "Vitre" or p.Name == "VitreBow" or p.Name == "OeilDeBoeuf") then
				if rng:NextNumber() < 0.85 then -- presque plus rien n'est allumé, et des planches barrent les vitres
					p.Color, p.Material = C(20, 24, 28), M.Slate
					local mince = p.Size.X < p.Size.Z
					for k = 1, p.Name == "Croisee" and 2 or 0 do
						local l = (mince and p.Size.Z or p.Size.X) + 0.8
						piece(V(l, 0.6, p.Size[mince and "X" or "Z"] + 0.7), p.CFrame * CFrame.Angles(0, mince and math.pi / 2 or 0, 0) * CFrame.new(0, k * 1.5 - 2.2, 0) * CFrame.Angles(0, 0, rng:NextNumber(-0.35, 0.35)), C(96, 82, 68), M.WoodPlanks, "Planche")
					end
				end
			elseif not chalet and (p.Name == "Rideau" or p.Name == "Salon" and p.Material == M.Fabric) then
				p.Color = p.Color:Lerp(C(52, 48, 42), 0.7)
			elseif chalet and (p.Name == "Palissade" or p.Name == "Soubassement") and p.Size.X * p.Size.Z > 1 then
				piece(V(p.Size.X + 0.2, 0.35, p.Size.Z + 0.2), CFrame.new(p.Position.X, dessus + 0.1, p.Position.Z), NEIGE, M.Snow, "Neige")
			end
		end
	end
	if chalet then
		-- Quatre rideaux de flocons autour de la maison, jamais dedans.
		for _, r in { { 0, -78, 130, 34 }, { 0, 74, 130, 26 }, { -62, 0, 30, 120 }, { 62, 0, 30, 120 } } do
			local nuage = piece(V(r[3], 1, r[4]), CFrame.new(r[1], 34, r[2]), NEIGE, nil, "Flocons")
			nuage.Transparency = 1
			local f = Instance.new("ParticleEmitter")
			f.Size, f.Rate, f.EmissionDirection = NumberSequence.new(0.22), 70, Enum.NormalId.Bottom
			f.Lifetime, f.Speed, f.SpreadAngle = NumberRange.new(7, 9), NumberRange.new(4, 5.5), Vector2.new(16, 16)
			f.Color, f.LightInfluence, f.LightEmission = ColorSequence.new(NEIGE), 0.6, 0.25
			f.Parent = nuage
		end
		return
	end
	-- Abandonnée : une lampe sur deux est morte, un tiers des portes sont tombées, le plancher grince partout.
	for k = #maison.lampes, 1, -1 do
		local l = maison.lampes[k]
		if #maison.lampes > 8 and rng:NextNumber() < 0.5 then
			l.lumiere.Enabled, l.part.Color, l.part.Material = false, C(52, 48, 44), M.SmoothPlastic
			table.remove(maison.lampes, k)
		end
	end
	for _, p in d:GetChildren() do
		if p.Name == "Porte" and p.Position.Y > 0 and rng:NextNumber() < 0.34 then
			piece(V(p.Size.X, 0.35, p.Size.Y), CFrame.new(p.Position.X, p.Position.Y - p.Size.Y / 2 + 0.24, p.Position.Z) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), C(74, 56, 44), M.WoodPlanks, "PorteTombee")
			o.oublier(p)
			p:Destroy()
		end
	end
	for _, m in maison.murs do -- { pied du mur, vers la pièce, le long de X, pièce } : lierre dehors, planches et toiles d'araignée dedans
		local base, normale, long = m[1], m[2], m[3]
		if typeof(m[4]) == "number" and rng:NextNumber() < 0.6 then
			local x = rng:NextNumber(-9, 9)
			local cf = CFrame.lookAlong(base + normale * 0.78 + (long and V(x, 0, 0) or V(0, 0, x)), normale)
			for k = 1, 3 do -- le papier peint se décolle en lambeaux
				piece(V(rng:NextNumber(0.7, 1.5), rng:NextNumber(1.6, 3.4), 0.06), cf * CFrame.new(k * 1.1 - 2, 9.4 - k * 0.5, -0.12) * CFrame.Angles(-0.12, 0, rng:NextNumber(-0.14, 0.14)), C(112, 106, 84), M.Fabric, "Lambeau")
			end
			for k = 1, 4 do
				piece(V(rng:NextNumber(0.8, 2.2), 0.2, 0.5), cf * CFrame.new(rng:NextNumber(-3, 3), 0.12, -rng:NextNumber(0.6, 2.4)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0), C(70, 56, 46), M.WoodPlanks, "Gravats")
			end
		end
	end
	for _, l in table.clone(maison.lattes) do
		o.lattes(maison, l.X + rng:NextNumber(-1, 1), l.Y, l.Z - 9)
	end
end

---------------------------------------------------------------- Scènes de fin : la tanière des ratons et le salon du chasseur, loin sous la carte

-- `piste` : où dansent les ratons, `cage` : où pleure le cerf, par rapport au centre de la tanière.
local function fetes(o)
	local rgb, bloc, lumiere, panneau, M, V = o.rgb, o.bloc, o.lumiere, o.panneau, Enum.Material, Vector3.new
	local Cy, Bo, DEBOUT = Enum.PartType.Cylinder, Enum.PartType.Ball, CFrame.Angles(0, 0, math.rad(90))
	local FETES = { ratons = V(0, -300, 0), chasseur = V(0, -300, 160), piste = { V(-5.4, 0.15, 1.4), V(5.4, 0.15, 1.4), V(-9.4, 0.15, 0), V(9.4, 0.15, 0) }, cage = V(0, 0.4, -6.5) }
	local d = Instance.new("Folder")
	d.Name = "ScenesDeFin"
	local function decorFete(o, sol, matSol, paroi, matParoi)
		for _, def in {
			{ V(60, 1, 44), V(0, -0.5, 0), sol, matSol }, { V(60, 1, 44), V(0, 24.5, 0), paroi, matParoi },
			{ V(1, 25, 44), V(-30, 12, 0), paroi, matParoi }, { V(1, 25, 44), V(30, 12, 0), paroi, matParoi },
			{ V(60, 25, 1), V(0, 12, -22), paroi, matParoi }, { V(60, 25, 1), V(0, 12, 22), paroi, matParoi },
		} do
			bloc(d, def[1], o + def[2], def[3], def[4], "Salle")
		end
	end
	-- Une cage fermée. c : milieu du sol ; l, p, h : largeur, profondeur, hauteur.
	local function cage(c, l, p, h)
		local fer = rgb(92, 90, 98)
		for _, y in { 0.2, h } do
			bloc(d, V(l, 0.4, p), c + V(0, y, 0), fer, M.DiamondPlate, "Cage")
		end
		local function barreau(x, z)
			bloc(d, V(h - 0.4, 0.3, 0.3), Vector3.zero, fer, M.Metal, "Barreau", Cy).CFrame = CFrame.new(c + V(x, h / 2 + 0.1, z)) * DEBOUT
		end
		local nx, nz = math.round(l / 1.5), math.round(p / 1.5)
		for _, s in { -1, 1 } do
			for e = 0, nx do
				barreau((e / nx - 0.5) * (l - 0.4), s * (p / 2 - 0.2))
			end
			for e = 1, nz - 1 do
				barreau(s * (l / 2 - 0.2), (e / nz - 0.5) * (p - 0.4))
			end
		end
	end
	local function meuble(nom, cf)
		local modele = o.modeles:FindFirstChild(nom)
		if modele then
			local c = modele:Clone()
			c:PivotTo(cf)
			c.Parent = d
		end
	end
	local rng = Random.new(5)

	-- Tanière : tout ce que la bande a emporté, empilé n'importe comment.
	local ici = FETES.ratons
	decorFete(ici, rgb(74, 56, 44), M.Ground, rgb(58, 46, 42), M.Rock)
	for _ = 1, 46 do
		local a, dist = rng:NextNumber(0, 6.28), rng:NextNumber(0, 1)
		local p = V(math.cos(a) * dist * 13, (1 - dist) * 4.4 + 0.2, -17 + math.sin(a) * dist * 4)
		bloc(d, V(0.25, 1.8, 1.8), Vector3.zero, rgb(128, 94, 34), M.Foil, "Piece", Cy).CFrame = CFrame.new(ici + p) * CFrame.Angles(rng:NextNumber(0, 3), rng:NextNumber(0, 3), rng:NextNumber(0, 3))
	end
	for k, c in { 13, 9, 5 } do
		bloc(d, V(c * 2, 1.6, c * 0.62), ici + V(0, k * 1.4 - 0.9, -17), rgb(104, 76, 28), M.Foil, "Tas")
	end
	meuble("Frigo", CFrame.new(ici + V(-9, 2, -16.5)) * CFrame.Angles(0, 0.3, math.rad(14)))
	meuble("Canape", CFrame.new(ici + V(8, 2.6, -17)) * CFrame.Angles(0, -0.2, math.rad(-12)))
	meuble("Horloge", CFrame.new(ici + V(-3.4, 4, -17.6)) * CFrame.Angles(0, 0, math.rad(-18)))
	meuble("Baignoire", CFrame.new(ici + V(-20, 0, -12)) * CFrame.Angles(0, 0.7, 0))
	meuble("LampePied", CFrame.new(ici + V(2.6, 4.4, -17)) * CFrame.Angles(0, 0, math.rad(9)))
	for k = 0, 18 do -- guirlande
		local ampoule = bloc(d, V(0.7, 0.7, 0.7), ici + V(-27 + k * 3, 15.5 - math.abs(math.sin(k * 0.55)) * 2.4, -13), o.toiles[k % #o.toiles + 1], M.Neon, "Guirlande", Bo)
		if k % 6 == 3 then
			lumiere(ampoule, 22, 0.7, rgb(255, 170, 96))
		end
	end
	panneau(d, V(24, 4, 0.4), ici + V(0, 19, -20.8), rgb(120, 84, 56), "IL NE RESTE RIEN.", 110)

	-- Le cerf a droit à sa propre cage, au milieu de la fête, sous une ampoule froide.
	cage(ici + V(0, 0, FETES.cage.Z), 9, 7.6, 11)
	local function projecteur(ou, vers, angle, force, couleur)
		local p = bloc(d, V(1, 1, 1.4), Vector3.zero, rgb(26, 24, 25), M.Metal, "Projecteur")
		p.CFrame = CFrame.lookAt(ici + ou, ici + vers)
		local l = Instance.new("SpotLight")
		l.Face, l.Range, l.Angle, l.Brightness, l.Color, l.Parent = Enum.NormalId.Front, 34, angle, force, couleur, p
	end
	projecteur(V(3, 17, 8), V(0, 5, -6.5), 38, 3.2, rgb(150, 190, 255))
	projecteur(V(-15, 15, 14), V(-6, 1, 0), 60, 2.6, rgb(255, 170, 80))
	projecteur(V(15, 15, 14), V(6, 1, 0), 60, 2.6, rgb(255, 120, 60))
	for k = 0, 7 do -- la piste : des planches jetées sur la terre
		bloc(d, V(3, 0.14, 7.4), ici + V(-10.6 + k * 3.03, 0.07 + k % 2 * 0.02, 1.4), k % 2 == 0 and rgb(112, 80, 56) or rgb(94, 68, 50), M.WoodPlanks, "Piste")
	end
	for _, s in { -1, 1 } do -- la sono : deux machines à laver, le hublot en guise de haut-parleur
		for k = 0, 1 do
			local c = ici + V(s * 14.6, 1.9 + k * 3.5, -3 - k * 0.3)
			bloc(d, V(3.4, 3.4, 3), c, k == 0 and rgb(176, 172, 164) or rgb(120, 146, 150), M.Metal, "Sono")
			for q, t in { { 2.6, rgb(92, 90, 98) }, { 2.1, rgb(26, 24, 25) }, { 0.8, rgb(150, 146, 152) } } do
				bloc(d, V(0.2, t[1], t[1]), Vector3.zero, t[2], M.Metal, "Hublot", Cy).CFrame = CFrame.new(c + V(0, -0.2, 1.5 + q * 0.06)) * CFrame.Angles(0, math.rad(90), 0)
			end
		end
	end

	-- Salon du chasseur : cheminée, tapis, et une belle soirée tranquille.
	ici = FETES.chasseur
	decorFete(ici, rgb(120, 80, 54), M.WoodPlanks, rgb(92, 34, 38), M.WoodPlanks)
	bloc(d, V(26, 0.2, 14), ici + V(-3, 0.1, -9), rgb(60, 78, 58), M.Carpet, "Tapis")
	bloc(d, V(24, 0.2, 12), ici + V(-3, 0.14, -9), rgb(82, 104, 76), M.Carpet, "Tapis")
	meuble("Cheminee", CFrame.new(ici + V(0, 0, -19)) * CFrame.identity)
	meuble("Fauteuil", CFrame.new(ici + V(-8, 0, -13)) * CFrame.Angles(0, 0.4, 0))
	meuble("Bibliotheque", CFrame.new(ici + V(-14, 0, -20.3)))
	meuble("Bibliotheque", CFrame.new(ici + V(-20.5, 0, -20.3)))
	meuble("LampePied", CFrame.new(ici + V(8, 0, -18)))
	for k, x in { -9, 9 } do
		meuble("Trophee", CFrame.new(ici + V(x, 9, -20.2)) * CFrame.Angles(0, math.pi, 0))
		meuble("RatonEmpaille", CFrame.new(ici + V(k * 9 - 13.5, 0, -15)) * CFrame.Angles(0, math.pi + k - 1.5, 0))
	end
	lumiere(bloc(d, V(2, 1, 0.5), ici + V(0, 1.6, -17), rgb(255, 130, 50), M.Neon, "Braises"), 30, 2.4, rgb(255, 150, 80))
	lumiere(bloc(d, V(4, 0.4, 4), ici + V(-4, 23.8, -4), rgb(255, 230, 190), M.Neon, "Plafonnier"), 34, 1.2, rgb(255, 214, 160))
	panneau(d, V(20, 3.6, 0.4), ici + V(0, 15, -20.8), rgb(84, 56, 40), "ENFIN LA PAIX.", 100)
	cage(ici + V(20, 0, -9), 13, 8, 8.4)
	lumiere(bloc(d, V(0.6, 0.6, 0.6), ici + V(20, 9.4, -4), rgb(255, 90, 70), M.Neon, "Alarme", Bo), 13, 1.6, rgb(255, 90, 70))
	d.Parent = workspace
	return FETES
end


return { rue = rue, garnir = garnir, pelage = pelage, fetes = fetes, place = place, meubles = meubles, manoir = manoir, annexes = annexes, convoi = convoi, lieu = lieu, PROJECTILES = PROJECTILES }
