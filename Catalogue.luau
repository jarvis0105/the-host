-- Trash Bandits — tout ce qui se vend. À mettre dans ReplicatedStorage (ModuleScript nommé Catalogue).
-- Rien ici ne rend plus fort, sauf l'onglet « Pratique » : de petits coups de pouce, payés en pièces et usés à la partie suivante.
local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
local C = {}
local V, M, Cy, Bo = Vector3.new, Enum.Material, Enum.PartType.Cylinder, Enum.PartType.Ball

-- Costumes : ce qu'un skin ajoute au corps. { membre, taille, place depuis son centre, couleur, matière, forme, rotation en degrés }.
-- Mesurés sur le Costaud et sur le cerf ; `costumer` les met à l'échelle des autres corps. Neon : ne brille qu'à la décharge, en partie il trahirait le raton.
local T, B, FACE = "Head", "UpperTorso", V(0, 90, 0)
local function carton() -- une vraie boîte retournée sur la tête : le visage sort par un trou, les rabats pendent
	local BRUN, SOMBRE, BANDE = rgb(190, 146, 98), rgb(146, 106, 66), rgb(212, 180, 130)
	local l = {
		{ T, V(2.9, 0.1, 2.5), V(0, 1.95, 0.1), BRUN, M.Cardboard }, { T, V(2.9, 2.6, 0.1), V(0, 0.65, 1.3), BRUN, M.Cardboard },
		{ T, V(2.9, 0.72, 0.1), V(0, 1.6, -1.12), BRUN, M.Cardboard }, { T, V(2.9, 0.55, 0.1), V(0, -0.38, -1.12), BRUN, M.Cardboard },
		{ T, V(0.5, 0.03, 2.54), V(0, 2.01, 0.1), BANDE }, { T, V(0.5, 0.6, 0.03), V(0, 1.68, -1.18), BANDE },
		{ T, V(2.9, 0.07, 0.8), V(0, -0.86, -1.42), SOMBRE, M.Cardboard, nil, V(-42, 0, 0) }, { T, V(2.9, 0.07, 0.8), V(0, -0.86, 1.6), SOMBRE, M.Cardboard, nil, V(42, 0, 0) },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.1, 2.6, 2.5), V(s * 1.4, 0.65, 0.1), BRUN, M.Cardboard })
		table.insert(l, { T, V(0.52, 1.4, 0.1), V(s * 1.19, 0.55, -1.12), BRUN, M.Cardboard })
		table.insert(l, { T, V(0.8, 0.07, 2.4), V(s * 1.72, -0.86, 0.1), SOMBRE, M.Cardboard, nil, V(0, 0, s * -38) })
		for k = 0, 2 do -- l'étiquette imprimée sur le côté
			table.insert(l, { T, V(0.03, 0.09, 0.62 - k * 0.14), V(s * 1.46, 0.1 - k * 0.17, 0.62), SOMBRE })
		end
	end
	return l
end
local function gilet() -- gilet et casque de chantier (le casque s'efface si on porte un autre chapeau)
	local JAUNE, GRIS, NOIR = rgb(244, 208, 26), rgb(206, 208, 204), rgb(36, 34, 32)
	local l = {
		{ B, V(2.46, 1.5, 1.5), V(0, 0, 0), JAUNE, M.Fabric }, { B, V(0.07, 1.5, 0.05), V(0, 0, -0.76), NOIR },
		{ B, V(2.5, 0.2, 1.54), V(0, -0.14, 0), GRIS, M.Fabric }, { B, V(2.5, 0.2, 1.54), V(0, -0.54, 0), GRIS, M.Fabric },
		{ T, V(2.42, 0.5, 2.96), V(0, 1.2, 0), JAUNE, nil, nil, nil, "Casque" }, { T, V(2.1, 0.34, 2), V(0, 1.6, 0), JAUNE, nil, nil, nil, "Casque" }, { T, V(1.5, 0.22, 1.44), V(0, 1.86, 0), JAUNE, nil, nil, nil, "Casque" },
		{ T, V(2.72, 0.12, 2.9), V(0, 1, -0.14), rgb(226, 184, 16), nil, nil, nil, "Casque" }, { T, V(0.34, 0.16, 2.1), V(0, 1.96, 0), rgb(255, 224, 70), nil, nil, nil, "Casque" },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { B, V(0.2, 0.72, 1.53), V(s * 0.62, 0.38, 0), GRIS, M.Fabric })
		table.insert(l, { B, V(0.05, 1.5, 1.54), V(s * 0.3, 0, 0), NOIR, M.Fabric })
		table.insert(l, { B, V(0.62, 0.14, 1.4), V(s * 0.8, 0.8, 0), JAUNE, M.Fabric })
		table.insert(l, { T, V(0.16, 0.1, 1.7), V(s * 0.62, 1.8, 0), rgb(255, 224, 70), nil, nil, nil, "Casque" })
	end
	return l
end
local function passoire() -- une vraie passoire : des trous, deux anses, une jugulaire en métal
	local FER, CLAIR, TROU = rgb(158, 162, 168), rgb(186, 190, 196), rgb(58, 60, 68)
	local l = { { T, V(0.16, 3, 3), V(0, 1.08, 0), CLAIR, M.Metal, Cy, V(0, 0, 90) } }
	for k, r in { 2.9, 2.6, 2.2, 1.7 } do
		table.insert(l, { T, V(0.3, r, r), V(0, 0.98 + k * 0.28, 0), k % 2 == 0 and FER or FER:Lerp(CLAIR, 0.4), M.Metal, Cy, V(0, 0, 90) })
		for q = 0, 11 do
			local a = q * math.pi / 6 + k * 0.26
			if k < 4 then
				table.insert(l, { T, V(0.14, 0.13, 0.05), V(math.sin(a) * r / 2, 1 + k * 0.28, -math.cos(a) * r / 2), TROU, nil, nil, V(0, -math.deg(a), 0) })
			end
		end
	end
	table.insert(l, { T, V(0.16, 1.05, 1.05), V(0, 2.24, 0), CLAIR, M.Metal, Cy, V(0, 0, 90) }) -- le pied, en l'air
	table.insert(l, { T, V(0.17, 0.8, 0.8), V(0, 2.25, 0), TROU, M.Metal, Cy, V(0, 0, 90) })
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.5, 0.12, 0.14), V(s * 1.66, 1.02, -0.32), CLAIR, M.Metal })
		table.insert(l, { T, V(0.5, 0.12, 0.14), V(s * 1.66, 1.02, 0.32), CLAIR, M.Metal })
		table.insert(l, { T, V(0.14, 0.12, 0.78), V(s * 1.9, 1.02, 0), CLAIR, M.Metal })
		table.insert(l, { T, V(0.08, 1.5, 0.14), V(s * 1.12, 0.3, -0.3), FER, M.Metal })
	end
	return l
end
local function couvercle()
	local TOLE = rgb(142, 148, 152)
	return {
		{ T, V(0.16, 3, 3), V(0, 1.5, 0), TOLE:Lerp(rgb(0, 0, 0), 0.25), M.Metal, Cy, V(0, 0, 84) }, { T, V(0.3, 2.6, 2.6), V(0, 1.66, 0), TOLE, M.Metal, Cy, V(0, 0, 84) },
		{ T, V(0.24, 1.5, 1.5), V(0, 1.86, 0), TOLE:Lerp(rgb(255, 255, 255), 0.12), M.Metal, Cy, V(0, 0, 84) },
		{ T, V(0.7, 0.12, 0.16), V(0, 2.2, 0), rgb(52, 54, 60), M.Metal, nil, V(0, 0, -6) }, { T, V(0.12, 0.26, 0.16), V(-0.3, 2.08, 0), rgb(52, 54, 60), M.Metal }, { T, V(0.12, 0.26, 0.16), V(0.3, 2.04, 0), rgb(52, 54, 60), M.Metal },
	}
end
local function bonnet() -- tiré jusque sur les yeux
	local LAINE, REVERS, FIL = rgb(38, 98, 186), rgb(52, 120, 214), rgb(26, 74, 150)
	local l = {
		{ T, V(2.24, 0.6, 2.1), V(0, 1.3, 0), LAINE, M.Fabric }, { T, V(2.02, 0.4, 1.9), V(0, 1.7, 0), LAINE, M.Fabric }, { T, V(1.6, 0.3, 1.5), V(0, 1.98, 0), LAINE, M.Fabric }, { T, V(1, 0.2, 0.94), V(0, 2.18, 0), LAINE, M.Fabric },
		{ T, V(2.4, 0.5, 2.9), V(0, 0.92, -0.02), REVERS, M.Fabric },
	}
	for k = -4, 4 do -- les côtes
		table.insert(l, { T, V(0.06, 0.48, 2.95), V(k * 0.26, 0.92, -0.02), FIL, M.Fabric })
		table.insert(l, { T, V(2.45, 0.48, 0.06), V(0, 0.92, k * 0.25), FIL, M.Fabric })
	end
	return l
end
local function fete() -- un cône à bandes, un pompon, et l'élastique sous le menton
	local ROUGE, BLEU, FIL = rgb(214, 50, 54), rgb(72, 150, 214), rgb(172, 112, 60)
	local l = { { T, V(0.14, 1.9, 1.9), V(0, 1.32, 0), ROUGE, M.Cardboard, Cy, V(0, 0, 90) }, { T, V(0.5, 0.5, 0.5), V(0, 3.34, 0), rgb(255, 186, 60), M.Fabric, Bo } }
	for k = 0, 8 do
		local r = 1.62 - k * 0.165
		table.insert(l, { T, V(0.22, r, r), V(0, 1.46 + k * 0.21, 0), k % 3 == 0 and BLEU or ROUGE, M.Cardboard, Cy, V(0, 0, 90) })
		if k % 3 == 1 and r > 0.4 then -- la bande monte de travers
			table.insert(l, { T, V(r * 0.7, 0.1, 0.05), V(0.05, 1.46 + k * 0.21, -r / 2), BLEU, nil, nil, V(0, 0, 20) })
		end
	end
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.08, 1.9, 0.09), V(s * 1.08, 0.4, -0.3), FIL })
	end
	return l
end
-- Les nœuds de la ramure du cerf (côté droit, depuis le centre de la tête).
local NOEUDS = { V(0.95, 1.75, 0.3), V(1.75, 2.35, 0.35), V(2.2, 3.2, 0.1), V(1.05, 2.95, 0.05), V(2.6, 2.6, 0.05), V(0.8, 1.85, -0.75) }
-- Les mêmes nœuds sur la ramure sculptée, gauche puis droite, depuis la tête. TAILLE et CREUX ramènent un accessoire fait pour la tête en cubes sur la tête sculptée.
local SCULPTE, TAILLE, CREUX = false, V(0.6, 0.6, 0.79), V(0, 0.14, -0.1)
local RAMURE = {
	[-1] = { V(-0.84, 1.17, -0.23), V(-1.46, 1.59, -0.27), V(-1.8, 2.05, -0.49), V(-0.73, 1.53, -0.39), V(-2.04, 1.89, -0.43), V(-0.28, 1.35, -0.69) },
	[1] = { V(0.84, 1.17, -0.23), V(1.46, 1.59, -0.27), V(1.8, 2.05, -0.49), V(0.73, 1.53, -0.39), V(2.04, 1.89, -0.43), V(0.28, 1.35, -0.69) },
}
local function noeud(k, s)
	return SCULPTE and (RAMURE[s][k] - CREUX) / TAILLE or NOEUDS[k] * V(s, 1, 1)
end
local function fil(l, chemin, couleur, epais) -- un câble qui pend de nœud en nœud ; renvoie le creux de chaque portée
	local creux = {}
	for k = 1, #chemin - 1 do
		local a, b = noeud(chemin[k][1], chemin[k][2]), noeud(chemin[k + 1][1], chemin[k + 1][2])
		creux[k] = (a + b) / 2 - V(0, 0.3 + (b - a).Magnitude * 0.12, 0.25)
		for _, bout in { { a, creux[k] }, { creux[k], b } } do
			local d = bout[2] - bout[1]
			table.insert(l, { T, V(d.Magnitude + 0.06, epais, epais), (bout[1] + bout[2]) / 2, couleur, nil, nil, V(0, math.deg(math.atan2(-d.Z, math.sqrt(d.X ^ 2 + d.Y ^ 2))) * (d.X < 0 and -1 or 1), math.deg(math.atan2(d.Y, d.X))) })
		end
	end
	return creux
end
local CHEMIN = { { 5, 1 }, { 3, 1 }, { 2, 1 }, { 1, 1 }, { 4, 1 }, { 4, -1 }, { 1, -1 }, { 2, -1 }, { 3, -1 }, { 5, -1 } }
local function renne()
	local ROUGE, BLANC, OR = rgb(178, 24, 32), rgb(232, 226, 214), rgb(240, 184, 60)
	local l = {
		{ T, V(0.52, 0.52, 0.52), V(0, 0.46, -1.42), rgb(255, 30, 30), M.Neon, Bo },
		{ B, V(0.46, 2.7, 2.1), V(0, 1.02, 0), ROUGE, M.Fabric, Cy, V(0, 0, 90) }, { B, V(0.14, 2.76, 2.16), V(0, 1.06, 0), BLANC, M.Fabric, Cy, V(0, 0, 90) },
		{ B, V(0.5, 1.5, 0.16), V(0.62, 0.3, -0.86), ROUGE, M.Fabric, nil, V(0, 0, 6) }, { B, V(0.52, 0.16, 0.18), V(0.65, -0.1, -0.86), BLANC, M.Fabric, nil, V(0, 0, 6) }, { B, V(0.52, 0.16, 0.18), V(0.68, -0.36, -0.86), BLANC, M.Fabric, nil, V(0, 0, 6) },
	}
	for k = -2, 2 do -- les grelots
		table.insert(l, { B, V(0.32, 0.32, 0.32), V(k * 0.42, 0.84 + math.abs(k) * 0.07, -1.12 + math.abs(k) * 0.13), OR, M.Metal, Bo })
	end
	local TONS = { rgb(255, 60, 50), rgb(80, 230, 90), rgb(255, 200, 60), rgb(70, 150, 255) }
	for k, creux in fil(l, CHEMIN, rgb(34, 46, 38), 0.09) do
		table.insert(l, { T, V(0.34, 0.34, 0.34), creux - V(0, 0.17, 0), TONS[k % 4 + 1], M.Neon, Bo })
	end
	for k in NOEUDS do
		for _, s in { -1, 1 } do
			table.insert(l, { T, V(0.32, 0.32, 0.32), noeud(k, s) - V(0, 0.28, 0.14), TONS[(k + (s > 0 and 1 or 0)) % 4 + 1], M.Neon, Bo })
		end
	end
	return l
end
local function guirlande() -- arrachée à un sapin : la moitié des ampoules ne marche plus
	local VERT, MORT = rgb(38, 66, 42), rgb(64, 60, 58)
	local l, TONS = {}, { rgb(255, 80, 60), MORT, rgb(255, 200, 70), MORT, rgb(90, 200, 110), MORT }
	for k, creux in fil(l, CHEMIN, VERT, 0.09) do
		local ton = TONS[k % 6 + 1]
		table.insert(l, { T, V(0.3, 0.3, 0.3), creux - V(0, 0.16, 0), ton, ton ~= MORT and M.Neon or M.Glass, Bo })
	end
	local bas, gauche = noeud(5, 1), noeud(2, -1)
	table.insert(l, { T, V(0.08, 1.3, 0.08), bas - V(0, 0.62, 0), VERT })
	table.insert(l, { T, V(0.22, 0.3, 0.14), bas - V(0, 1.35, 0), rgb(30, 28, 30) }) -- la prise, arrachée
	for k, q in { { 0.36, 24 }, { -0.36, -24 } } do -- un ruban rouge déchiré, noué au bois gauche
		table.insert(l, { T, V(0.62, 0.36, 0.1), gauche + V(q[1], 0.05, -0.35), rgb(150, 22, 30), M.Fabric, nil, V(0, 0, q[2]) })
		table.insert(l, { T, V(0.2, 0.7 + k * 0.2, 0.08), gauche + V(q[1] * 0.5, -0.45 - k * 0.1, -0.35), rgb(128, 18, 26), M.Fabric, nil, V(0, 0, q[2] * 0.6) })
	end
	return l
end
local function noel()
	local ROUGE, BLANC = rgb(176, 24, 32), rgb(230, 224, 212)
	return {
		{ T, V(1.72, 0.42, 1.6), V(0, 1.42, -0.05), BLANC, M.Fabric }, { T, V(1.46, 0.6, 1.36), V(0, 1.86, -0.02), ROUGE, M.Fabric },
		{ T, V(1.16, 0.6, 1.08), V(0.08, 2.32, 0.02), ROUGE, M.Fabric, nil, V(0, 0, -10) }, { T, V(0.82, 0.62, 0.78), V(0.3, 2.76, 0.05), ROUGE, M.Fabric, nil, V(0, 0, -30) },
		{ T, V(0.8, 0.46, 0.5), V(0.72, 2.94, 0.05), ROUGE, M.Fabric, nil, V(0, 0, -62) }, { T, V(0.5, 0.5, 0.5), V(1.02, 2.62, 0.05), BLANC, M.Fabric, Bo },
	}
end
local function hante()
	local MOUSSE, PIED, NOIR = rgb(84, 112, 52), rgb(214, 200, 168), rgb(12, 10, 12)
	local l = { { T, V(1.62, 0.2, 0.3), V(0, 1.06, -0.9), rgb(34, 28, 26), M.Fabric } } -- les sourcils d'une seule barre : il ne rit jamais
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.12, 0.46, 0.46), V(s * 0.45, 0.8, -0.95), rgb(196, 255, 226), M.Neon, Cy, FACE })
		table.insert(l, { T, V(0.14, 0.13, 0.13), V(s * 0.45, 0.8, -0.96), NOIR, nil, Cy, FACE })
		for k in NOEUDS do
			local p = noeud(k, s)
			table.insert(l, { T, V(0.5, 0.16, 0.46), p + V(0, 0.2, 0), MOUSSE:Lerp(NOIR, k % 3 * 0.12), M.Grass })
			table.insert(l, { T, V(0.14, 0.4 + k % 3 * 0.16, 0.1), p + V(s * 0.1, -0.35, 0), MOUSSE:Lerp(NOIR, 0.2), M.Grass })
			if (k + (s > 0 and 1 or 0)) % 2 == 0 then -- un champignon
				local g = 0.8 + k % 3 * 0.2
				table.insert(l, { T, V(0.4 * g, 0.15 * g, 0.15 * g), p + V(0, 0.2 + 0.24 * g, -0.05), PIED, nil, Cy, V(0, 0, 90) })
				table.insert(l, { T, V(0.2 * g, 0.6 * g, 0.6 * g), p + V(0, 0.2 + 0.5 * g, -0.05), k % 3 == 0 and rgb(150, 44, 34) or rgb(146, 98, 58), nil, Cy, V(0, 0, 90) })
				table.insert(l, { T, V(0.12 * g, 0.36 * g, 0.36 * g), p + V(0, 0.2 + 0.64 * g, -0.05), k % 3 == 0 and rgb(172, 58, 44) or rgb(170, 122, 76), nil, Cy, V(0, 0, 90) })
			end
		end
		table.insert(l, { B, V(0.7, 0.24, 1.1), V(s * 0.9, 1.02, 0), MOUSSE, M.Grass }) -- la mousse sur les épaules
	end
	for k, q in { { -0.7, 0.2, 12 }, { 0.62, -0.4, -9 }, { 0.75, 0.45, 20 } } do -- la chemise rapiécée
		table.insert(l, { B, V(0.52, 0.5, 0.06), V(q[1], q[2], -0.64), ({ rgb(72, 66, 58), rgb(94, 78, 52), rgb(58, 62, 66) })[k], M.Fabric, nil, V(0, 0, q[3]) })
	end
	return l
end

-- Les deux autres chasseurs : le corps du cerf, dépouillé, puis rhabillé. Mêmes mesures, donc mêmes gestes, même portée, même place dans les portes.
local ROUGE_OEIL = rgb(255, 26, 34)
local function armure() -- une armure vide, très digne, au panache trop grand
	local ACIER, SOMBRE, CLAIR, NOIR, OR, ROUGE, ROUGE2 = rgb(142, 146, 156), rgb(82, 84, 94), rgb(176, 180, 190), rgb(10, 9, 12), rgb(224, 172, 48), rgb(164, 24, 30), rgb(198, 30, 38)
	local l = {
		-- le heaume : creux, deux yeux au fond
		{ T, V(1.76, 0.46, 1.8), V(0, 1.34, 0), ACIER, M.Metal }, { T, V(1.42, 0.3, 1.46), V(0, 1.7, 0), ACIER, M.Metal }, { T, V(1.76, 1.6, 1), V(0, 0.42, 0.42), ACIER, M.Metal },
		{ T, V(1.5, 1.5, 0.7), V(0, 0.42, -0.35), NOIR, M.Fabric }, { T, V(1.5, 0.3, 1.5), V(0, -0.42, 0.05), SOMBRE, M.Metal },
		-- la visière : UI.gueule la relève au jumpscare, avec tout ce qui s'appelle Visiere
		{ T, V(1.8, 0.24, 0.5), V(0, 1.1, -0.74), CLAIR, M.Metal, nil, nil, "Visiere" }, { T, V(1.72, 0.2, 0.44), V(0, 0.52, -0.8), CLAIR, M.Metal, nil, nil, "Visiere" }, { T, V(1.5, 0.22, 0.42), V(0, -0.3, -0.78), CLAIR, M.Metal, nil, nil, "Visiere" }, { T, V(0.2, 0.36, 0.2), V(0, 0.84, -0.96), CLAIR, M.Metal, nil, nil, "Visiere" },
		-- la cuirasse, et le tabard à la croix, devant comme derrière
		{ B, V(2.6, 1.4, 1.46), V(0, 0.36, 0), ACIER, M.Metal }, { B, V(2.3, 0.62, 1.36), V(0, -0.54, 0), SOMBRE, M.Metal }, { B, V(1.7, 0.2, 1.62), V(0, 1.04, 0), ROUGE, M.Fabric },
		{ B, V(2.36, 0.26, 1.72), V(0, -0.92, 0), rgb(96, 56, 34), M.Leather }, { B, V(0.42, 0.36, 0.1), V(0, -0.92, -0.88), OR, M.Metal },
	}
	for _, z in { -1, 1 } do
		table.insert(l, { B, V(1.7, 2, 0.08), V(0, 0.08, z * 0.77), ROUGE, M.Fabric })
		table.insert(l, { B, V(1.66, 0.8, 0.08), V(0, -1.42, z * 0.8), ROUGE, M.Fabric, nil, V(z * 3, 0, 0) })
		for _, s in { -1, 1 } do
			table.insert(l, { B, V(0.14, 2, 0.1), V(s * 0.8, 0.08, z * 0.78), OR, M.Fabric })
			table.insert(l, { B, V(0.14, 0.8, 0.1), V(s * 0.78, -1.42, z * 0.81), OR, M.Fabric, nil, V(z * 3, 0, 0) })
			if z < 0 then -- deux épées croisées, brodées point par point
				for k = -3, 3 do
					table.insert(l, { B, V(0.16, 0.16, 0.05), V(s * k * 0.15, 0.2 + k * 0.17, -0.83), OR, M.Fabric })
				end
				table.insert(l, { B, V(0.36, 0.1, 0.05), V(s * 0.38, -0.12, -0.835), OR, M.Fabric, nil, V(0, 0, s * 42) })
			end
		end
		table.insert(l, { B, V(1.66, 0.12, 0.1), V(0, -1.78, z * 0.82), OR, M.Fabric, nil, V(z * 3, 0, 0) })
	end
	for k = 0, 8 do -- le panache : un arc du front jusqu'à la nuque
		local a = math.rad(-36 + k * 22)
		table.insert(l, { T, V(0.44 - k % 2 * 0.05, 0.72, 0.52), V(0.05, 1.32 + math.cos(a) * 1.12, 0.36 + math.sin(a) * 1.12), k % 2 == 0 and ROUGE or ROUGE2, M.Fabric, nil, V(math.deg(a), 0, 0) })
	end
	table.insert(l, { T, V(0.38, 0.8, 0.34), V(0.05, 0.62, 1.34), ROUGE, M.Fabric, nil, V(10, 0, 0) })
	for k = -2, 2 do -- la grille
		table.insert(l, { T, V(0.17, 0.72, 0.3), V(k * 0.31, 0.12, -0.88 + math.abs(k) * 0.05), CLAIR, M.Metal, nil, nil, "Visiere" })
	end
	for _, s in { -1, 1 } do
		local cote = s < 0 and "Left" or "Right"
		table.insert(l, { T, V(0.38, 0.16, 0.1), V(s * 0.4, 0.82, -0.72), ROUGE_OEIL, M.Neon, nil, V(0, 0, s * 12), "Eyes" })
		table.insert(l, { T, V(0.14, 0.5, 0.5), V(s * 0.94, 0.72, -0.2), CLAIR, M.Metal, nil, nil, "Visiere" }) -- la charnière
		table.insert(l, { cote .. "UpperArm", V(1.3, 0.24, 1.3), V(s * 0.02, 0.86, 0), CLAIR, M.Metal }) -- les spallières, en quatre lames
		table.insert(l, { cote .. "UpperArm", V(1.5, 0.3, 1.5), V(s * 0.08, 0.6, 0), ACIER, M.Metal })
		table.insert(l, { cote .. "UpperArm", V(1.62, 0.3, 1.6), V(s * 0.13, 0.3, 0), CLAIR, M.Metal })
		table.insert(l, { cote .. "UpperArm", V(1.5, 0.16, 1.5), V(s * 0.1, 0.08, 0), ACIER, M.Metal })
		table.insert(l, { cote .. "LowerArm", V(1.04, 0.34, 1.04), V(0, 0.62, 0), CLAIR, M.Metal }) -- le coude
		table.insert(l, { cote .. "LowerArm", V(1.16, 0.6, 1.16), V(0, -0.34, 0), ACIER, M.Metal })
		table.insert(l, { cote .. "LowerLeg", V(1.02, 0.44, 0.34), V(0, 0.66, -0.42), CLAIR, M.Metal }) -- la genouillère
		table.insert(l, { cote .. "LowerLeg", V(1.02, 0.9, 1.04), V(0, -0.1, 0), ACIER, M.Metal })
		for k = 0, 1 do
			table.insert(l, { cote .. "Foot", V(0.94 - k * 0.2, 0.3 - k * 0.08, 0.5), V(0, 0, -0.62 - k * 0.38), k == 0 and ACIER or CLAIR, M.Metal }) -- la poulaine
		end
	end
	for k = -3, 3 do -- ce qu'il y a derrière la visière
		table.insert(l, { T, V(0.12, 0.26 + k % 2 * 0.1, 0.1), V(k * 0.17, 0.42, -0.72), rgb(226, 214, 184), nil, nil, V(0, 0, 45) })
		table.insert(l, { T, V(0.12, 0.26 + (k + 1) % 2 * 0.1, 0.1), V(k * 0.17, 0.02, -0.72), rgb(226, 214, 184), nil, nil, V(0, 0, 45) })
	end
	return l
end
local function difforme() -- un crâne trop gros sur trop d'os, des lambeaux de papier peint, et un tube au néon planté en travers
	local OS, PAPIER, NOIR, CREME, CHAIR = rgb(48, 38, 32), rgb(206, 170, 62), rgb(8, 7, 8), rgb(222, 206, 160), rgb(196, 150, 134)
	local l = {
		{ B, V(3.3, 0.36, 0.6), V(0, 0.74, 0.1), OS, M.Fabric, nil, V(0, 0, 5) }, { B, V(2.1, 0.6, 0.9), V(0, 0.8, 0.14), OS, M.Fabric }, -- les clavicules, de travers
		{ B, V(0.6, 0.8, 0.6), V(-0.1, 1.36, 0.06), OS, M.Fabric, nil, V(-10, 0, 14) }, { T, V(0.54, 0.9, 0.56), V(-0.06, 0.36, 0.1), OS, M.Fabric, nil, V(8, 0, -16) }, -- le cou, cassé
		-- le crâne : large, posé de travers
		{ T, V(1.96, 1.5, 1.7), V(0.08, 2.14, 0), CREME, M.Plaster, nil, V(0, 0, -7) }, { T, V(1.62, 0.26, 1.4), V(0.18, 2.98, 0), CREME, M.Plaster, nil, V(0, 0, -7) }, { T, V(1.5, 0.3, 1.3), V(-0.02, 1.3, -0.1), CREME:Lerp(NOIR, 0.12), M.Plaster, nil, V(0, 0, -7) },
		{ T, V(0.5, 0.56, 0.1), V(-0.4, 2.2, -0.84), NOIR, nil, nil, V(0, 0, -7) }, { T, V(0.5, 0.56, 0.1), V(0.5, 2.32, -0.84), NOIR, nil, nil, V(0, 0, -7) }, { T, V(0.2, 0.2, 0.1), V(0.02, 1.8, -0.84), NOIR, nil, nil, V(0, 0, 38) },
		-- la gueule, décrochée
		{ T, V(1.06, 1.1, 0.7), V(-0.04, 0.96, -0.42), CHAIR, M.Plaster, nil, V(0, 0, -7) }, { T, V(0.76, 0.84, 0.1), V(-0.03, 1.02, -0.79), NOIR, nil, nil, V(0, 0, -7), "Bouche" },
		{ T, V(0.07, 0.5, 0.05), V(-0.62, 2.7, -0.84), rgb(150, 112, 84), nil, nil, V(0, 0, 24) }, { T, V(0.07, 0.34, 0.05), V(-0.5, 2.4, -0.85), rgb(150, 112, 84), nil, nil, V(0, 0, -30) }, -- la fêlure
		-- le tube, froid, qui le traverse
		{ B, V(3, 0.26, 0.26), V(0.1, 0.3, -0.66), rgb(150, 246, 246), M.Neon, Cy, V(0, 0, 36), "Tube" }, { B, V(3, 0.26, 0.26), V(0.1, 0.3, 0.72), rgb(150, 246, 246), M.Neon, Cy, V(0, 0, 36), "Tube" },
		-- les lambeaux jaunes
		{ B, V(0.8, 0.5, 1), V(-0.98, 0.98, 0.1), PAPIER, M.Fabric, nil, V(0, 0, 12) }, { B, V(0.8, 0.26, 0.2), V(-0.5, -0.36, -0.46), PAPIER, M.Fabric, nil, V(0, 0, -10) }, { B, V(0.6, 0.5, 0.2), V(0.55, -0.3, -0.44), PAPIER, M.Fabric, nil, V(0, 0, -20) }, { B, V(0.7, 0.4, 0.2), V(0.3, -0.5, 0.5), PAPIER, M.Fabric, nil, V(0, 0, 14) },
		{ "LeftUpperArm", V(0.7, 0.66, 0.7), V(0, -0.24, 0), PAPIER, M.Fabric, nil, V(0, 0, 9) }, { "RightUpperArm", V(0.66, 0.4, 0.7), V(0, 0.3, 0), PAPIER, M.Fabric, nil, V(0, 0, -8) }, { "RightLowerArm", V(0.64, 0.5, 0.66), V(0, -0.1, 0), PAPIER, M.Fabric, nil, V(0, 0, 7) }, { "LeftLowerArm", V(0.62, 0.4, 0.64), V(0, -0.36, 0), PAPIER, M.Fabric, nil, V(0, 0, -6) },
		{ "LeftUpperLeg", V(0.64, 0.5, 0.62), V(0, -0.1, 0), PAPIER, M.Fabric, nil, V(0, 0, 8) }, { "RightLowerLeg", V(0.62, 0.44, 0.62), V(0, 0.1, 0), PAPIER, M.Fabric, nil, V(0, 0, -7) },
	}
	for _, x in { -1, 1 } do
		table.insert(l, { T, V(0.16, 0.18, 0.06), V(0.05 + x * 0.45, 2.26 + x * 0.06, -0.9), rgb(255, 255, 246), M.Neon, nil, V(0, 0, -7), "Eyes" })
		for _, z in { -0.66, 0.72 } do -- les culots du tube
			table.insert(l, { B, V(0.26, 0.32, 0.32), V(0.1 + x * 1.26, 0.3 + x * 0.92, z), rgb(150, 152, 156), M.Metal, Cy, V(0, 0, 36) })
		end
	end
	for k = -2, 2 do -- des dents plates, trop nombreuses
		if k ~= 1 then -- il en manque une
			table.insert(l, { T, V(0.13, 0.2, 0.06), V(0.02 + k * 0.15, 1.34, -0.83), CREME, nil, nil, V(0, 0, -7), "DentHaute" })
		end
		table.insert(l, { T, V(0.13, 0.17, 0.06), V(-0.07 + k * 0.15, 0.7, -0.83), CREME:Lerp(NOIR, 0.12), nil, nil, V(0, 0, -7), "DentBasse" })
	end
	for k = 0, 3 do -- les côtes, et l'échine
		table.insert(l, { B, V(1.62 - k * 0.12, 0.13, 0.16), V(0, 0.4 - k * 0.3, -0.38), rgb(74, 60, 50), nil, nil, V(0, 0, k % 2 * 8 - 4) })
		table.insert(l, { B, V(0.3, 0.22, 0.4), V(0.04 * k, 0.72 - k * 0.4, 0.44), rgb(74, 60, 50) })
	end
	for _, s in { -1, 1 } do
		local cote = s < 0 and "Left" or "Right"
		table.insert(l, { cote .. "LowerArm", V(0.66, 0.4, 0.66), V(0, 0.72, 0), OS, M.Fabric, nil, V(0, 30, 0) })
		table.insert(l, { cote .. "LowerLeg", V(0.62, 0.44, 0.66), V(0, 0.72, -0.05), OS, M.Fabric, nil, V(0, 30, 0) })
		for k = -1, 2 do -- quatre doigts jusqu'aux genoux
			table.insert(l, { cote .. "Hand", V(0.13, 0.9, 0.13), V(s * 0.05, -0.5, k * 0.17 - 0.08), OS, nil, nil, V(k * -5, 0, s * -4) })
			table.insert(l, { cote .. "Hand", V(0.1, 0.8, 0.1), V(s * -0.02, -1.24, k * 0.24 - 0.2), rgb(74, 60, 50), nil, nil, V(14 - k * 5, 0, s * 5) })
		end
		for k = -1, 1 do
			table.insert(l, { cote .. "Foot", V(0.14, 0.14, 0.9), V(k * 0.19, -0.08, -0.6), OS, nil, nil, V(0, k * -10, 0) })
		end
	end
	return l
end

---------------------------------------------------------------- Le grand vestiaire
-- Carnet de pièces. p(membre, taille, place, couleur, matière, rotation, forme, nom) en ajoute une ; d(…) la pose des deux côtés, en miroir :
-- « UpperArm », « LowerLeg »… y deviennent Left puis Right.
local PAIRES = { UpperArm = true, LowerArm = true, Hand = true, UpperLeg = true, LowerLeg = true, Foot = true, Avant = true, Arriere = true, Aile = true }
local function carnet()
	local l = {}
	local function p(membre, taille, place, couleur, matiere, r, forme, nom)
		table.insert(l, { membre, taille, place, couleur, matiere, forme, r, nom })
	end
	local function d(membre, taille, place, couleur, matiere, r, forme, nom)
		for s = -1, 1, 2 do
			p(PAIRES[membre] and (s < 0 and "Left" or "Right") .. membre or membre, taille, place * V(s, 1, 1), couleur, matiere, r and V(r.X, r.Y * s, r.Z * s), forme, nom)
		end
	end
	return l, p, d
end
local BAS, PLAT, COIN = "LowerTorso", V(0, 0, 90), V(0, 0, 45)
-- Un arc de cercle en petites pièces, face à soi : le croissant de lune s'amincit vers ses pointes.
local function croissant(p, membre, centre, rayon, epais, couleur, matiere, tourne)
	for k = -4, 4 do
		local a = math.rad(k * 17 + (tourne or 0))
		local e = epais * (1 - math.abs(k) * 0.2)
		p(membre, V(rayon * 0.34, e, epais * 0.4), centre + V(math.sin(a), -math.cos(a), 0) * (rayon - e / 2), couleur, matiere, V(0, 0, math.deg(a)))
	end
end
local function etoile(p, membre, centre, t, couleur, matiere) -- deux carrés croisés
	p(membre, V(t, t * 0.3, 0.05), centre, couleur, matiere)
	p(membre, V(t * 0.3, t, 0.05), centre, couleur, matiere)
	p(membre, V(t * 0.44, t * 0.44, 0.07), centre, couleur, matiere, COIN)
end

-- Les skins des ratons (redessinés en version 58). La règle : on doit reconnaître chacun à sa silhouette, de loin, sans lire son nom.
-- Trois couleurs et un accent, une grande forme sur la tête ou les épaules, jamais un simple dessin collé sur le ventre.
local function pic(f, membre, place, h, large, couleurs, matiere, rx, rz) -- une pointe en trois morceaux qui s'amincissent
	local axe = CFrame.Angles(math.rad(rx), 0, math.rad(rz))
	for k, c in couleurs do
		f(membre, V(large * (1.2 - k * 0.32), h * 0.46, large * (1.2 - k * 0.32)), place + axe * V(0, h * (k - 1) * 0.36, 0), c, matiere, V(rx, 45, rz))
	end
end
local function coulures(p, couleurs, matiere, haut, avant) -- ce qui dégouline du crâne : la nappe, puis des gouttes de longueurs inégales
	p(T, V(2.14, 0.3, 1.94), V(0, haut, 0.04), couleurs[1], matiere) p(T, V(1.6, 0.24, 1.4), V(-0.08, haut + 0.24, 0), couleurs[2], matiere)
	for k, h in { 0.62, 0.34, 0.24, 0.42, 0.86 } do
		p(T, V(0.3, h, 0.18), V(-1.2 + k * 0.4, haut - h / 2, avant), couleurs[1 + k % 2], matiere)
		p(T, V(0.34, 0.2, 0.22), V(-1.2 + k * 0.4, haut - h, avant), couleurs[1 + k % 2], matiere)
		p(T, V(0.18, h * 1.3, 0.3), V(k % 2 * 2.2 - 1.1, haut - h * 0.65, -0.8 + k * 0.32), couleurs[1 + (k + 1) % 2], matiere)
	end
end
local function minuit() -- le chat noir du quartier : une grande mèche d'argent, un col relevé, la queue baguée
	local l, p, d = carnet()
	local ARGENT, BLEU, NOIR = rgb(204, 214, 240), rgb(84, 92, 158), rgb(24, 24, 44)
	for k = 0, 3 do -- la mèche retombe sur un œil
		p(T, V(0.5, 0.26, 0.7 - k * 0.08), V(0.5 - k * 0.32, 1.56 - k * 0.1 + (k == 0 and 0.06 or 0), -0.5 - k * 0.16), k % 2 == 0 and ARGENT or ARGENT:Lerp(BLEU, 0.35), M.Carpet, V(-18, 0, 16 + k * 10))
	end
	p(T, V(0.3, 0.62, 0.16), V(-0.62, 1.0, -0.98), ARGENT, M.Carpet, V(0, 0, 20))
	d(B, V(0.95, 0.62, 0.16), V(0.6, 0.92, -0.62), NOIR, M.Fabric, V(-16, -14, 24)) p(B, V(2.2, 0.72, 0.18), V(0, 1.0, 0.66), NOIR, M.Fabric, V(14, 0, 0)) d(B, V(0.16, 0.7, 1.2), V(1.12, 0.96, 0.02), NOIR, M.Fabric, V(0, 0, -10))
	d(B, V(0.95, 0.09, 0.18), V(0.6, 1.2, -0.68), BLEU, M.Fabric, V(-16, -14, 24))
	p(B, V(0.34, 0.34, 0.12), V(0, 0.5, -0.76), ARGENT, M.Metal, COIN)
	for k = 0, 2 do
		p(BAS, V(1.02, 1.02, 0.3), V(0, 0.02 - k * 0.04, 1.5 + k * 0.72), k % 2 == 0 and ARGENT or BLEU, M.Carpet)
	end
	return l
end
local function miel() -- le pot renversé sur la tête, des alvéoles, et une abeille qui ne lâche pas l'affaire
	local l, p, d = carnet()
	local MIEL, CLAIR, CIRE, NOIR = rgb(238, 158, 24), rgb(255, 200, 70), rgb(196, 110, 20), rgb(38, 30, 26)
	coulures(p, { MIEL, CLAIR }, M.Glass, 1.36, -0.98)
	for k, q in { { 0, 0.08 }, { 0.48, 0.34 }, { 0.48, -0.2 }, { -0.48, 0.34 }, { -0.48, -0.2 }, { 0, -0.46 }, { 0, 0.62 } } do -- une alvéole : trois barres croisées
		for a = 0, 2 do
			p(B, V(0.48, 0.28, 0.08 + a * 0.004), V(q[1], q[2], -0.69), k % 3 == 1 and CLAIR or k % 3 == 2 and MIEL or CIRE, nil, V(0, 0, a * 60))
		end
	end
	p(T, V(0.36, 0.34, 0.56), V(0.5, 1.98, -0.1), CLAIR, M.Carpet, V(0, 24, 0)) -- l'abeille
	for k = -1, 1, 2 do
		p(T, V(0.38, 0.36, 0.1), V(0.5 - k * 0.05, 1.98, -0.1 + k * 0.12), NOIR, M.Carpet, V(0, 24, 0)) p(T, V(0.4, 0.05, 0.24), V(0.5 + k * 0.28, 2.24, -0.06), rgb(226, 240, 250), M.Glass, V(0, 24, k * 28))
	end
	p(T, V(0.26, 0.26, 0.16), V(0.36, 2, -0.42), NOIR, nil, V(0, 24, 0))
	d("UpperArm", V(1.36, 0.24, 1.32), V(0, 0.56, 0), MIEL, M.Glass) d("UpperArm", V(0.26, 0.7, 0.14), V(0.2, 0.2, -0.62), CLAIR, M.Glass) d("LowerArm", V(1.38, 0.5, 1.38), V(0, -0.36, 0), MIEL, M.Glass)
	return l
end
local function bonbon() -- sucre d'orge : des rayures qui s'enroulent, deux sucettes pour oreilles
	local l, p, d = carnet()
	local BLANC, ROSE, FRAISE = rgb(255, 248, 250), rgb(255, 140, 190), rgb(224, 40, 96)
	d(T, V(0.16, 0.6, 0.16), V(0.72, 1.6, 0.1), BLANC, nil, V(0, 0, -10))
	for k, r in { 1.3, 0.98, 0.66, 0.32 } do -- la spirale : quatre disques, décalés
		d(T, V(0.26 + k * 0.05, r, r), V(0.86 - k * 0.02, 2.24 + k % 2 * 0.05, 0.1), k % 2 == 1 and FRAISE or BLANC, nil, FACE, Cy)
	end
	for k = 0, 2 do
		for _, m in { "UpperArm", "LowerArm" } do
			d(m, V(1.5, 0.2, 1.36), V(0, 0.42 - k * 0.42, 0), BLANC, nil, V(0, 0, 14))
		end
		d("LowerLeg", V(1.24, 0.16, 1.18), V(0, 0.28 - k * 0.32, 0), BLANC, nil, V(0, 0, 14))
		p(BAS, V(1.04, 1.04, 0.28), V(0, -0.02 - k * 0.02, 1.5 + k * 0.72), BLANC, M.Carpet)
	end
	d(B, V(0.62, 0.62, 0.24), V(0.46, 0.66, -0.76), FRAISE, M.Fabric, V(0, 0, 45)) d(B, V(0.26, 0.6, 0.12), V(0.22, 0.16, -0.72), FRAISE, M.Fabric, V(0, 0, 14)) p(B, V(0.36, 0.36, 0.34), V(0, 0.66, -0.8), ROSE, M.Fabric) -- le papier noué en gros nœud
	for k = 0, 8 do -- vermicelles de sucre sur le crâne
		p(T, V(0.26, 0.08, 0.08), V(-0.8 + k * 0.2, 1.34, -0.6 + k * 5 % 7 * 0.19), ({ FRAISE, rgb(120, 214, 230), rgb(255, 220, 96) })[k % 3 + 1], nil, V(0, k * 50, 0))
	end
	return l
end
local function radioactif() -- pelage de suie, côtes qui luisent, masque à gaz et piquants sur l'échine
	local l, p, d = carnet()
	local VERT, PALE, NOIR, JAUNE, GOMME = rgb(140, 255, 40), rgb(214, 255, 140), rgb(18, 24, 18), rgb(246, 206, 30), rgb(44, 50, 46)
	p(T, V(1.06, 0.72, 0.8), V(0, -0.12, -1.06), GOMME, M.Rubber) p(T, V(0.2, 0.62, 0.62), V(0, -0.14, -1.52), rgb(120, 126, 120), M.Metal, FACE, Cy) p(T, V(0.24, 0.4, 0.4), V(0, -0.14, -1.55), NOIR, nil, FACE, Cy)
	d(T, V(0.56, 0.62, 0.62), V(0.72, -0.26, -1.12), JAUNE, M.Metal, V(0, -30, 0), Cy) d(T, V(0.6, 0.4, 0.4), V(0.74, -0.26, -1.13), VERT, M.Neon, V(0, -30, 0), Cy)
	d(T, V(0.14, 0.24, 1.5), V(1.03, 0.1, -0.2), GOMME, M.Rubber)
	for k, q in { { 0, 1.42, -0.62, -24, 0.8 }, { 0, 1.52, 0, 0, 1.15 }, { 0, 1.36, 0.6, 26, 0.95 } } do
		pic(p, T, V(q[1], q[2], q[3]), q[5], 0.46, { rgb(40, 92, 26), VERT, PALE }, M.Neon, q[4], 0)
	end
	for k = 0, 2 do -- l'échine, puis les côtes
		pic(p, B, V(0, 0.66 - k * 0.56, 0.7), 0.9 - k * 0.14, 0.42, { rgb(40, 92, 26), VERT, PALE }, M.Neon, 62, 0)
		d(B, V(0.76 - k * 0.1, 0.15, 0.1), V(0.52 - k * 0.04, 0.46 - k * 0.38, -0.7), VERT, M.Neon, V(0, 0, 16))
	end
	p(B, V(0.18, 1.3, 0.1), V(0, 0.02, -0.71), VERT, M.Neon)
	pic(d, "UpperArm", V(0.46, 0.5, 0.1), 0.8, 0.4, { rgb(40, 92, 26), VERT, PALE }, M.Neon, 10, -48)
	d("LowerArm", V(1.38, 0.3, 1.38), V(0, 0.1, 0), JAUNE, M.Metal) d("LowerArm", V(0.34, 0.31, 1.4), V(0.2, 0.1, 0), NOIR, M.Metal)
	return l
end
local function pharaon() -- l'idole volée dans une tombe : la coiffe rayée, le grand collier, le cobra
	local l, p, d = carnet()
	local CLAIR, OCRE, BLEU, ROUGE, TURQUOISE = rgb(255, 208, 84), rgb(176, 112, 24), rgb(28, 62, 150), rgb(196, 30, 44), rgb(44, 186, 178)
	p(T, V(2.2, 0.4, 2.02), V(0, 1.24, 0.06), CLAIR, M.Metal) p(T, V(1.9, 0.34, 1.7), V(0, 1.56, 0.12), BLEU, M.Metal) p(T, V(1.4, 0.26, 1.3), V(0, 1.82, 0.16), CLAIR, M.Metal)
	for k = 0, 5 do -- les pans du némès s'évasent jusqu'aux épaules
		d(T, V(0.36, 0.38, 1.24 + k * 0.05), V(1.14 + k * 0.07, 1.06 - k * 0.36, 0.2), k % 2 == 0 and BLEU or CLAIR, M.Metal)
	end
	p(T, V(0.24, 0.7, 0.2), V(0, 1.7, -1.02), CLAIR, M.Metal) p(T, V(0.52, 0.4, 0.16), V(0, 1.98, -1.08), CLAIR, M.Metal) p(T, V(0.3, 0.22, 0.42), V(0, 2.2, -1.18), OCRE, M.Metal) d(T, V(0.08, 0.08, 0.06), V(0.1, 2.24, -1.4), ROUGE, M.Neon)
	p(T, V(0.26, 0.8, 0.26), V(0, -0.86, -1.02), BLEU, M.Metal, V(-12, 0, 0)) p(T, V(0.3, 0.14, 0.3), V(0, -0.7, -1.02), CLAIR, M.Metal, V(-12, 0, 0)) -- la fausse barbe
	for k, q in { { 2.42, 0.3, CLAIR }, { 2.1, 0.26, TURQUOISE }, { 1.7, 0.24, ROUGE }, { 1.24, 0.22, BLEU }, { 0.76, 0.2, CLAIR } } do -- le collier, rang par rang
		p(B, V(q[1], q[2], 0.16 + (5 - k) * 0.02), V(0, 0.86 - k * 0.22, -0.7), q[3], M.Metal)
	end
	p(B, V(0.44, 0.44, 0.2), V(0, -0.42, -0.74), ROUGE, M.Glass, COIN) p(B, V(0.6, 0.6, 0.14), V(0, -0.42, -0.73), CLAIR, M.Metal, COIN)
	d("UpperArm", V(1.4, 0.34, 1.36), V(0, 0.42, 0), BLEU, M.Metal) d("UpperArm", V(1.42, 0.12, 1.38), V(0, 0.64, 0), CLAIR, M.Metal)
	d("LowerArm", V(1.4, 0.56, 1.4), V(0, 0, 0), CLAIR, M.Metal) d("LowerArm", V(1.42, 0.16, 1.42), V(0, 0, 0), TURQUOISE, M.Metal)
	p(BAS, V(0.8, 0.9, 0.14), V(0, -0.5, -0.66), BLEU, M.Metal) p(BAS, V(0.3, 0.92, 0.16), V(0, -0.5, -0.67), CLAIR, M.Metal) p(BAS, V(2.36, 0.24, 1.3), V(0, 0.02, 0), CLAIR, M.Metal)
	return l
end
local function galaxie() -- l'anneau d'une planète autour de la tête, des lunes en orbite, la nuit dans la fourrure
	local l, p, d = carnet()
	local MAUVE, ROSE, CYAN, BLANC, SABLE = rgb(126, 72, 220), rgb(255, 122, 214), rgb(120, 230, 255), rgb(255, 250, 255), rgb(255, 206, 150)
	local axe = CFrame.Angles(math.rad(16), 0, math.rad(-16))
	for k = 0, 17 do -- l'anneau : deux bandes de couleurs, penchées, avec un vide entre elles
		local a = k * math.pi / 9
		local rx, ry, rz = (axe * CFrame.Angles(0, a, 0)):ToEulerAnglesXYZ()
		for q, r in { 1.98, 2.34 } do
			p(T, V(q == 1 and 0.72 or 0.86, 0.07, q == 1 and 0.26 or 0.2), V(0, 0.98, 0.05) + axe * V(math.sin(a) * r, 0, math.cos(a) * r), q == 1 and SABLE or k % 3 == 0 and CYAN or ROSE, M.Neon, V(math.deg(rx), math.deg(ry), math.deg(rz)))
		end
	end
	for _, q in { { 0.4, 2.7, 0.62, rgb(255, 150, 110) }, { 3.7, 2.62, 0.42, CYAN }, { 5.3, 2.7, 0.3, BLANC } } do
		p(T, V(q[3], q[3], q[3]), V(0, 1.02, 0.05) + axe * V(math.sin(q[1]) * q[2], 0, math.cos(q[1]) * q[2]), q[4], nil, nil, Bo)
	end
	d(T, V(0.5, 0.36, 0.5), V(0.62, 1.4, 0.1), MAUVE, M.Carpet) p(T, V(1.4, 0.3, 1.2), V(0, 1.4, 0.1), MAUVE:Lerp(ROSE, 0.3), M.Carpet)
	for k = 0, 4 do -- la voie lactée traverse le ventre en biais
		p(B, V(0.62, 0.34 - math.abs(k - 2) * 0.07, 0.08), V(-0.84 + k * 0.42, 0.44 - k * 0.24, -0.69), k % 2 == 0 and ROSE or MAUVE, M.Neon, V(0, 0, -30))
		p(B, V(0.1, 0.1, 0.1), V(-0.7 + k * 0.36, 0.62 - k * 0.32, -0.75), BLANC, M.Neon, COIN)
	end
	for k, q in { { "UpperArm", 0.3, 0.2 }, { "LowerArm", 0.1, -0.2 }, { "UpperLeg", 0.2, 0.1 }, { "LowerLeg", -0.1, 0.1 } } do
		d(q[1], V(0.15, 0.15, 0.08), V(q[2], q[3], q[1]:find("Arm") and -0.66 or -0.58), k % 2 == 0 and CYAN or BLANC, M.Neon, COIN) d(q[1], V(0.09, 0.09, 0.08), V(-q[2], -q[3] - 0.2, q[1]:find("Arm") and -0.66 or -0.58), BLANC, M.Neon, COIN)
	end
	for k = 0, 2 do
		p(BAS, V(1.04, 1.04, 0.24), V(0, -0.02, 1.5 + k * 0.72), ({ ROSE, MAUVE, CYAN })[k + 1], M.Neon)
	end
	return l
end
local function diamant() -- une armure de cristaux : de grands éclats sur la tête, les épaules et l'échine
	local l, p, d = carnet()
	local FOND, BLEU, BLANC = rgb(48, 128, 200), rgb(110, 208, 250), rgb(236, 252, 255)
	local TROIS = { FOND, BLEU, BLANC }
	pic(p, T, V(0, 1.5, -0.1), 1.9, 0.56, TROIS, M.Glass, -4, 0) pic(d, T, V(0.5, 1.4, 0), 1.35, 0.48, TROIS, M.Glass, 0, -20) pic(d, T, V(0.92, 1.22, 0.1), 1, 0.42, TROIS, M.Glass, 4, -46) pic(p, T, V(0, 1.3, 0.7), 1.2, 0.46, TROIS, M.Glass, 40, 0)
	pic(d, "UpperArm", V(0.14, 0.62, 0), 1.35, 0.56, TROIS, M.Glass, 0, -16) pic(d, "UpperArm", V(0.52, 0.44, 0.2), 1.1, 0.46, TROIS, M.Glass, 14, -52) pic(d, "UpperArm", V(0.42, 0.44, -0.34), 0.8, 0.38, TROIS, M.Glass, -26, -36)
	pic(d, "LowerArm", V(0.6, 0.2, 0), 0.8, 0.4, TROIS, M.Glass, 0, -34)
	for k = 0, 2 do
		pic(p, B, V(0, 0.7 - k * 0.56, 0.7), 1.2 - k * 0.2, 0.5, TROIS, M.Glass, 58, 0)
	end
	p(B, V(1.16, 1.16, 0.12), V(0, 0.04, -0.7), FOND, M.Glass, COIN) p(B, V(0.88, 0.88, 0.2), V(0, 0.04, -0.72), BLEU, M.Glass, COIN) p(B, V(0.62, 0.62, 0.28), V(0, 0.04, -0.74), BLEU:Lerp(BLANC, 0.5), M.Glass, COIN) p(B, V(0.3, 0.3, 0.34), V(0, 0.04, -0.75), BLANC, M.Neon, COIN)
	d(B, V(0.7, 0.2, 0.2), V(0.72, 0.66, -0.7), BLEU, M.Glass, V(0, 0, 24)) d(B, V(0.6, 0.2, 0.2), V(0.72, -0.56, -0.7), BLEU, M.Glass, V(0, 0, -24))
	d("LowerLeg", V(0.62, 0.62, 0.2), V(0, 0.2, -0.56), BLEU, M.Glass, COIN) d("LowerLeg", V(0.34, 0.34, 0.28), V(0, 0.2, -0.57), BLANC, M.Glass, COIN)
	return l
end
local function flamme() -- un raton de charbon : la braise court dans ses fissures, le feu lui sert de crinière
	local l, p, d = carnet()
	local ROUGE, ORANGE, JAUNE = rgb(214, 40, 14), rgb(255, 122, 22), rgb(255, 226, 96)
	local TROIS = { ROUGE, ORANGE, JAUNE }
	pic(p, T, V(0, 1.4, -0.3), 1.9, 0.6, TROIS, M.Neon, 10, 0) pic(d, T, V(0.44, 1.34, -0.1), 1.45, 0.54, TROIS, M.Neon, 8, -14) pic(d, T, V(0.88, 1.1, 0.1), 1.1, 0.48, TROIS, M.Neon, 8, -34)
	pic(p, T, V(0, 1.3, 0.5), 1.6, 0.6, TROIS, M.Neon, 34, 0) pic(d, T, V(0.5, 1.0, 0.8), 1.1, 0.46, TROIS, M.Neon, 48, -14)
	pic(d, "UpperArm", V(0.1, 0.58, 0), 1.2, 0.54, TROIS, M.Neon, 4, -14) pic(d, "UpperArm", V(0.5, 0.4, 0.1), 0.95, 0.46, TROIS, M.Neon, 12, -46) pic(d, "LowerArm", V(0.6, 0, 0.2), 0.75, 0.38, TROIS, M.Neon, 20, -40)
	for k = 0, 2 do
		pic(p, BAS, V(0, 0.2, 1.3 + k * 0.7), 1 + k * 0.2, 0.62, TROIS, M.Neon, 34, 0)
	end
	for k, q in { { 0, 0.5, 0.7, 12 }, { -0.16, 0.06, 0.6, -34 }, { 0.12, -0.3, 0.56, 30 }, { 0.52, 0.2, 0.56, -62 }, { -0.62, -0.24, 0.5, 58 }, { 0.62, -0.4, 0.44, 48 }, { -0.62, 0.5, 0.48, -50 } } do -- les fissures partent du cœur
		p(B, V(0.13, q[3], 0.08), V(q[1], q[2], -0.7), k % 2 == 0 and JAUNE or ORANGE, M.Neon, V(0, 0, q[4]))
	end
	p(B, V(0.5, 0.5, 0.16), V(0, 0.04, -0.7), ORANGE, M.Neon, COIN) p(B, V(0.28, 0.28, 0.2), V(0, 0.04, -0.71), JAUNE, M.Neon, COIN)
	for _, m in { "LowerArm", "LowerLeg" } do
		local z = m == "LowerArm" and -0.67 or -0.57
		d(m, V(0.1, 0.6, 0.08), V(0.12, 0.1, z), ORANGE, M.Neon, V(0, 0, 24)) d(m, V(0.1, 0.44, 0.08), V(-0.14, -0.2, z), ROUGE, M.Neon, V(0, 0, -40))
	end
	return l
end
local OR, OR_SOMBRE = rgb(248, 196, 66), rgb(186, 126, 28)
local function roi() -- couronne fermée sur velours, col d'hermine, collier de l'ordre des Poubelles
	local l, p, d = carnet()
	local VELOURS, HERMINE, TACHE = rgb(120, 22, 52), rgb(246, 242, 232), rgb(30, 26, 30)
	p(T, V(2.2, 0.4, 1.98), V(0, 1.28, 0.02), HERMINE, M.Carpet, nil, nil, "Casque") p(T, V(2.04, 0.26, 1.84), V(0, 1.58, 0.02), OR, M.Metal, nil, nil, "Casque") p(T, V(1.7, 0.66, 1.5), V(0, 1.9, 0.02), VELOURS, M.Fabric, nil, nil, "Casque")
	for k = -1, 1 do
		for _, z in { -0.9, 0.94 } do
			p(T, V(0.34, 0.5, 0.14), V(k * 0.78, 1.92, z), OR, M.Metal, nil, nil, "Casque") p(T, V(0.24, 0.24, 0.18), V(k * 0.78, 2.2, z), OR, M.Metal, COIN, nil, "Casque")
		end
	end
	p(T, V(0.2, 0.18, 1.9), V(0, 2.3, 0.02), OR, M.Metal, nil, nil, "Casque") p(T, V(1.9, 0.18, 0.2), V(0, 2.3, 0.02), OR, M.Metal, nil, nil, "Casque") p(T, V(0.42, 0.42, 0.42), V(0, 2.58, 0.02), rgb(90, 160, 255), M.Glass, nil, Bo, "Casque")
	for k = -1, 1 do
		p(T, V(0.24, 0.24, 0.12), V(k * 0.52, 1.58, -0.92), k == 0 and rgb(90, 160, 255) or rgb(222, 40, 60), M.Glass, COIN, nil, "Casque")
	end
	p(B, V(2.7, 0.52, 1.66), V(0, 0.76, 0), HERMINE, M.Carpet) d(B, V(0.62, 1.1, 0.2), V(0.56, 0.28, -0.76), HERMINE, M.Carpet, V(0, 0, -18)) -- le col retombe devant
	for k, q in { { 0.4, 0.8 }, { 1.0, 0.7 }, { 0.66, 0.4 }, { 0.46, 0.04 } } do
		d(B, V(0.1, 0.24, 0.1), V(q[1], q[2], k < 3 and -0.86 or -0.87), TACHE, M.Carpet)
	end
	d("UpperArm", V(1.5, 0.36, 1.46), V(0, 0.56, 0), HERMINE, M.Carpet) d("UpperArm", V(0.1, 0.22, 0.1), V(0.1, 0.56, -0.72), TACHE, M.Carpet) d("UpperArm", V(0.1, 0.22, 0.1), V(0.74, 0.56, 0.2), TACHE, M.Carpet)
	d("LowerArm", V(1.4, 0.3, 1.4), V(0, 0.2, 0), OR, M.Metal) d("LowerLeg", V(1.22, 0.2, 1.2), V(0, 0.3, 0), OR, M.Metal)
	p(B, V(0.2, 0.66, 0.66), V(0, -0.18, -0.8), OR, M.Metal, FACE, Cy) p(B, V(0.24, 0.42, 0.42), V(0, -0.18, -0.81), OR_SOMBRE, M.Metal, FACE, Cy) p(B, V(0.24, 0.24, 0.3), V(0, -0.18, -0.82), rgb(222, 40, 60), M.Glass, COIN)
	p(BAS, V(2.46, 0.3, 1.36), V(0, 0.06, 0), VELOURS, M.Fabric) p(BAS, V(0.5, 0.4, 0.16), V(0, 0.06, -0.7), OR, M.Metal)
	return l
end
local function lune() -- gris de lune et cratères ; un grand croissant dans le dos, d'où pendent trois étoiles
	local l, p, d = carnet()
	local LUEUR, CRATERE, FOND = rgb(255, 244, 190), rgb(140, 150, 186), rgb(108, 116, 156)
	for k = -7, 7 do -- le croissant s'ouvre vers le haut, plus épais en bas
		local a = math.rad(k * 15)
		local e = 0.86 * math.cos(a * 0.8) ^ 0.7 + 0.08
		p(T, V(0.62, e, 0.3), V(math.sin(a) * (2.05 - e / 2), 0.96 - math.cos(a) * (2.05 - e / 2), 1.15), LUEUR, M.Neon, V(0, 0, math.deg(a)))
	end
	for k, q in { { -1.9, 0.5 }, { 1.9, 0.76 } } do
		p(T, V(0.05, q[2], 0.05), V(q[1], 0.9 - q[2] / 2, 1.1), rgb(210, 214, 236)) etoile(p, T, V(q[1], 0.8 - q[2], 1.1), 0.5, LUEUR, M.Neon)
	end
	etoile(p, T, V(0, 1.52, -0.92), 0.56, LUEUR, M.Neon) -- celle du front
	local function cratere(membre, x, y, z, t, face) -- un anneau clair, un fond sombre
		local cote = face and FACE or nil
		p(membre, V(0.1, t, t), V(x, y, z), rgb(236, 240, 255), nil, cote, Cy) p(membre, V(0.12, t * 0.68, t * 0.68), V(x, y, z), CRATERE, nil, cote, Cy) p(membre, V(0.13, t * 0.36, t * 0.36), V(x, y - t * 0.08, z), FOND, nil, cote, Cy)
	end
	cratere(B, -0.42, 0.3, -0.68, 0.72, true) cratere(B, 0.46, -0.1, -0.68, 0.94, true) cratere(B, -0.4, -0.46, -0.68, 0.46, true) cratere(B, 0.5, 0.58, -0.68, 0.34, true)
	for s = -1, 1, 2 do
		local c = s < 0 and "Left" or "Right"
		cratere(c .. "UpperArm", s * 0.62, 0.16, -0.12 * s, 0.7) cratere(c .. "UpperArm", s * 0.1, 0.2, -0.6, 0.5, true) cratere(c .. "UpperLeg", s * 0.16, 0, -0.55, 0.5, true) cratere(T, s * 1.0, 0.9, 0.3, 0.5)
	end
	return l
end
local function dechet() -- il est tombé dans le fût : il porte le fût
	local l, p, d = carnet()
	local BAVE, BAVE2, JAUNE, NOIR, OS_ = rgb(160, 240, 44), rgb(112, 196, 26), rgb(232, 176, 28), rgb(30, 27, 24), rgb(232, 226, 206)
	p(B, V(1.9, 2.72, 2.72), V(0, -0.1, 0.06), JAUNE, M.CorrodedMetal, PLAT, Cy)
	for k = -1, 1 do -- trois cercles de tôle
		p(B, V(0.16, 2.86, 2.86), V(0, -0.1 + k * 0.86, 0.06), k == 0 and rgb(176, 122, 22) or NOIR, M.Metal, PLAT, Cy)
	end
	for k = 0, 5 do -- le danger : un triangle noir, un point d'exclamation
		p(B, V(0.96 - k * 0.17, 0.15, 0.1), V(0, -0.52 + k * 0.14, -1.32), NOIR)
	end
	p(B, V(0.12, 0.3, 0.12), V(0, -0.14, -1.34), JAUNE) p(B, V(0.12, 0.11, 0.12), V(0, -0.4, -1.34), JAUNE)
	for k, h in { 0.7, 0.3, 0.52, 0.24, 0.6 } do -- ça déborde
		local a = (k - 3) * 0.5
		p(B, V(0.42, h, 0.2), V(math.sin(a) * 1.38, 0.86 - h / 2, 0.06 - math.cos(a) * 1.38), k % 2 == 0 and BAVE2 or BAVE, M.Glass, V(0, -math.deg(a), 0))
	end
	p(B, V(0.24, 2.6, 2.6), V(0, 0.84, 0.06), BAVE, M.Glass, PLAT, Cy)
	coulures(p, { BAVE2, BAVE }, M.Glass, 1.36, -0.98)
	p(T, V(0.1, 0.1, 1.5), V(0.1, 1.84, -0.1), OS_, nil, V(0, 66, 0)) p(T, V(0.46, 0.14, 0.4), V(-0.66, 1.86, -0.42), OS_, nil, V(0, 66, 0)) p(T, V(0.1, 0.18, 0.1), V(-0.74, 1.88, -0.5), NOIR) p(T, V(0.6, 0.1, 0.3), V(0.86, 1.84, 0.26), OS_, nil, V(0, -24, 0)) -- l'arête et sa tête
	for k = 0, 2 do
		p(T, V(0.62 - k * 0.12, 0.08, 0.1), V(-0.2 + k * 0.32, 1.85, -0.24 + k * 0.14), OS_, nil, V(0, -24, 0))
	end
	d("LowerArm", V(1.38, 0.4, 1.38), V(0, -0.4, 0), BAVE2, M.Glass) d("Foot", V(1.06, 0.2, 1.24), V(0, -0.04, 0), BAVE2, M.Glass)
	return l
end
local function ombre() -- une capuche vide, deux yeux, et des lambeaux qui flottent
	local l, p, d = carnet()
	local TISSU, BORD, PALE = rgb(30, 27, 42), rgb(62, 54, 88), rgb(140, 122, 196)
	p(T, V(2.3, 0.4, 2.3), V(0, 1.44, 0.12), TISSU, M.Fabric) p(T, V(1.7, 0.4, 1.8), V(0, 1.76, 0.28), TISSU, M.Fabric) p(T, V(0.9, 0.5, 1), V(0, 2.06, 0.66), TISSU, M.Fabric, V(-24, 0, 0)) p(T, V(0.44, 0.44, 0.8), V(0, 2.04, 1.2), TISSU, M.Fabric, V(24, 0, 0)) -- la pointe retombe
	d(T, V(0.24, 2.3, 2.2), V(1.16, 0.4, 0.16), TISSU, M.Fabric, V(0, 0, 4)) p(T, V(2.3, 2.2, 0.24), V(0, 0.4, 1.22), TISSU, M.Fabric)
	p(T, V(2.44, 0.22, 0.2), V(0, 1.34, -1.06), BORD, M.Fabric) d(T, V(0.22, 2.1, 0.22), V(1.18, 0.34, -1), BORD, M.Fabric, V(0, 0, 4))
	p(T, V(1.98, 0.62, 0.14), V(0, 0.5, -0.92), rgb(8, 7, 12)) d(T, V(0.46, 0.2, 0.1), V(0.44, 0.5, -1.02), rgb(244, 238, 255), M.Neon, V(0, 0, 16)) d(T, V(0.2, 0.1, 0.1), V(0.76, 0.62, -1.02), PALE, M.Neon, V(0, 0, 40)) -- rien, sauf un regard
	p(B, V(2.6, 0.5, 1.6), V(0, 0.78, 0), TISSU, M.Fabric) p(B, V(0.34, 0.34, 0.16), V(0, 0.66, -0.84), PALE, M.Metal, COIN)
	for k = -2, 2 do -- la cape en lambeaux, devant et derrière
		local h = 1.1 + (k + 2) * 7 % 4 * 0.22
		p(B, V(0.5, h + 0.7, 0.12), V(k * 0.5, 0.6 - h / 2, 0.8 + math.abs(k) * 0.04), k % 2 == 0 and TISSU or BORD, M.Fabric, V(10, 0, k * 4))
		if k ~= 0 then
			p(B, V(0.46, h, 0.12), V(k * 0.5, 0.74 - h / 2, -0.76), k % 2 == 0 and TISSU or BORD, M.Fabric, V(-4, 0, k * 4))
		end
	end
	for k = 0, 2 do
		d("LowerArm", V(0.42, 0.7 + k % 2 * 0.3, 0.12), V(-0.4 + k * 0.42, -0.2, 0.68), k % 2 == 0 and TISSU or BORD, M.Fabric, V(24, 0, 0)) p(BAS, V(0.3, 0.74 - k * 0.12, 0.3), V((k - 1) * 0.36, 0.4 + k * 0.1, 1.7 + k * 0.7), BORD, M.Fabric, V(40, 45, 0))
	end
	return l
end
local function epice() -- la maison en pain d'épice : le toit sur la tête, un croc dans l'oreille, des boutons en bonbon
	local l, p, d = carnet()
	local GLACE, ROUGE, VERT, BISCUIT = rgb(255, 250, 240), rgb(222, 44, 52), rgb(60, 170, 82), rgb(150, 86, 40)
	for s = -1, 1, 2 do -- le toit : deux pans, leurs tuiles de sucre
		p(T, V(1.7, 0.2, 2.4), V(s * 0.66, 1.84, 0.04), BISCUIT, M.Sandstone, V(0, 0, s * -42)) p(T, V(1.74, 0.14, 2.5), V(s * 0.72, 1.95, 0.04), GLACE, nil, V(0, 0, s * -42))
		for k = 0, 2 do
			p(T, V(0.3, 0.2, 0.3), V(s * (0.34 + k * 0.42), 2.36 - k * 0.38, -0.7 + k % 2 * 0.9), ({ ROUGE, VERT, rgb(255, 206, 70) })[(k + s + 2) % 3 + 1], M.Glass, V(0, 0, s * -42))
		end
		for k = 0, 3 do -- la neige pend au bord
			p(T, V(0.2, 0.3 + k % 2 * 0.2, 0.18), V(s * (0.3 + k * 0.34), 2.16 - k * 0.32, -1.2), GLACE)
		end
	end
	p(T, V(1.4, 0.9, 1.7), V(0, 1.5, 0.04), BISCUIT, M.Sandstone) p(T, V(0.44, 0.44, 0.1), V(0, 1.66, -0.86), rgb(255, 206, 90), M.Neon) p(T, V(0.08, 0.46, 0.14), V(0, 1.66, -0.88), GLACE) p(T, V(0.46, 0.08, 0.14), V(0, 1.66, -0.88), GLACE)
	p(T, V(0.4, 0.86, 0.4), V(0.72, 2.3, 0.5), ROUGE, M.Brick) p(T, V(0.5, 0.18, 0.5), V(0.72, 2.74, 0.5), GLACE)
	for k = -3, 3 do -- le glaçage en zigzag
		local z = k % 2 == 0 and 30 or -30
		d("LowerArm", V(0.34, 0.12, 0.1), V(k * 0.19, 0.12, -0.66), GLACE, nil, V(0, 0, z)) d("LowerLeg", V(0.3, 0.12, 0.1), V(k * 0.16, 0, -0.56), GLACE, nil, V(0, 0, z)) p(B, V(0.42, 0.13, 0.1), V(k * 0.34, -0.62, -0.68), GLACE, nil, V(0, 0, z))
	end
	d("LowerArm", V(0.1, 0.12, 1.3), V(0.66, 0.12, 0), GLACE)
	for k = 0, 1 do
		p(B, V(0.26, 0.46, 0.46), V(0, 0.22 - k * 0.52, -0.74), k == 1 and VERT or ROUGE, M.Glass, FACE, Cy)
	end
	d(B, V(0.66, 0.5, 0.24), V(0.42, 0.72, -0.78), ROUGE, M.Fabric, V(0, 0, 16)) p(B, V(0.3, 0.34, 0.3), V(0, 0.7, -0.82), GLACE, M.Fabric)
	return l
end
local function ecureuil() -- une cupule de gland pour béret, les joues pleines, et une queue plus grande que lui
	local l, p, d = carnet()
	local ROUX, CLAIR, CREME, BOIS_ = rgb(182, 84, 34), rgb(226, 138, 72), rgb(250, 230, 192), rgb(104, 66, 36)
	d(T, V(0.6, 0.8, 0.34), V(0.78, 1.6, 0.08), ROUX, M.Carpet, V(0, 0, -10)) d(T, V(0.3, 0.5, 0.1), V(0.78, 1.56, -0.12), CREME, M.Carpet, V(0, 0, -10)) d(T, V(0.3, 0.6, 0.2), V(0.92, 2.2, 0.1), rgb(96, 46, 26), M.Carpet, V(0, 0, -14))
	p(T, V(2.04, 0.5, 1.76), V(0, 1.2, 0.05), ROUX, M.Carpet)
	p(T, V(0.36, 1.3, 1.3), V(0, 1.6, -0.1), BOIS_, M.Fabric, PLAT, Cy) p(T, V(0.3, 0.96, 0.96), V(0, 1.86, -0.1), BOIS_:Lerp(CLAIR, 0.2), M.Fabric, PLAT, Cy) p(T, V(0.16, 0.42, 0.16), V(0.06, 2.14, -0.1), BOIS_, M.Wood, V(0, 0, -16))
	d(T, V(0.5, 0.5, 0.6), V(0.8, -0.16, -0.86), CREME, M.Carpet, V(0, -24, 0)) d(T, V(0.17, 0.3, 0.1), V(0.1, -0.5, -1.28), rgb(255, 252, 240)) -- il a des provisions
	for k, q in { { -0.1, 2.2, 1.1 }, { 0.5, 2.8, 1.4 }, { 1.3, 3.1, 1.7 }, { 2.2, 3.1, 1.9 }, { 3.1, 3, 1.9 }, { 3.9, 3.2, 1.7 }, { 4.3, 3.9, 1.3 }, { 4.1, 4.6, 0.9 } } do -- le panache monte plus haut que la tête, puis s'enroule
		p(BAS, V(q[3], 1.06, q[3] * 0.84), V(0, q[1], q[2]), k % 2 == 0 and CLAIR or ROUX, M.Carpet, V(k * 7, 0, 0)) p(BAS, V(q[3] * 0.46, 0.9, 0.24), V(0, q[1], q[2] + q[3] * 0.44), CREME, M.Carpet, V(k * 7, 0, 0))
	end
	for k = -1, 1 do -- le plastron
		p(B, V(0.52, 0.7, 0.16), V(k * 0.42, 0.52 - math.abs(k) * 0.02, -0.7), CREME, M.Carpet, V(-8, 0, k * -16))
	end
	p(B, V(0.66, 0.74, 0.56), V(0, -0.24, -0.94), rgb(206, 138, 62), M.Wood) p(B, V(0.82, 0.3, 0.72), V(0, 0.2, -0.94), BOIS_, M.Fabric) p(B, V(0.14, 0.24, 0.14), V(0, 0.44, -0.94), BOIS_, M.Wood) p(B, V(0.24, 0.2, 0.24), V(0, -0.68, -0.94), BOIS_, M.Wood) -- son gland
	return l
end
local function renard() -- grandes oreilles noires, collerette blanche, écharpe de chasseur volée au chasseur
	local l, p, d = carnet()
	local ROUX, BLANC, NOIR, VERT, VERT2 = rgb(234, 108, 30), rgb(255, 246, 232), rgb(46, 30, 30), rgb(36, 84, 62), rgb(214, 176, 92)
	p(T, V(2.04, 0.5, 1.76), V(0, 1.2, 0.05), ROUX, M.Carpet)
	for k, c in { ROUX, ROUX, NOIR, NOIR } do -- l'oreille, en quatre marches
		d(T, V(0.86 - k * 0.17, 0.36, 0.4), V(0.7 + k * 0.05, 1.36 + k * 0.3, 0.1), c, M.Carpet, V(0, 0, -6))
	end
	d(T, V(0.4, 0.66, 0.1), V(0.76, 1.76, -0.14), BLANC, M.Carpet, V(0, 0, -6))
	p(T, V(0.62, 0.4, 0.8), V(0, -0.06, -1.44), BLANC, M.Carpet) p(T, V(0.54, 0.16, 0.84), V(0, 0.2, -1.42), ROUX, M.Carpet) p(T, V(0.32, 0.24, 0.18), V(0, 0.14, -1.92), NOIR)
	d(T, V(0.5, 0.36, 0.6), V(1.16, 0.12, -0.3), BLANC, M.Carpet, V(0, 0, -20)) d(T, V(0.44, 0.34, 0.5), V(1.12, -0.24, -0.34), BLANC, M.Carpet, V(0, 0, -36))
	for k, q in { { 1.6, 0.9 }, { 2.2, 1.3 }, { 2.9, 1.46 }, { 3.5, 1.24 } } do
		p(BAS, V(q[2], q[2], 0.8), V(0, -0.2 + k * 0.12, q[1]), k == 4 and BLANC or ROUX, M.Carpet, V(-8, 0, 0))
	end
	p(BAS, V(0.9, 0.9, 0.5), V(0, 0.36, 4), BLANC, M.Carpet) p(BAS, V(0.5, 0.5, 0.4), V(0, 0.42, 4.4), BLANC, M.Carpet)
	p(B, V(2.44, 0.46, 1.5), V(0, 0.76, 0), VERT, M.Fabric) p(B, V(2.46, 0.1, 1.52), V(0, 0.78, 0), VERT2, M.Fabric) -- l'écharpe
	p(B, V(0.56, 1.2, 0.18), V(0.5, 0.14, -0.78), VERT, M.Fabric, V(-3, 0, 6)) p(B, V(0.58, 0.12, 0.2), V(0.55, -0.22, -0.79), VERT2, M.Fabric, V(-3, 0, 6)) p(B, V(0.58, 0.12, 0.2), V(0.52, 0.02, -0.79), VERT2, M.Fabric, V(-3, 0, 6)) p(B, V(0.6, 0.5, 0.3), V(0.42, 0.68, -0.8), VERT, M.Fabric, V(0, 0, 20))
	for k = -1, 1 do
		p(B, V(0.14, 0.24, 0.12), V(0.58 + k * 0.18, -0.56, -0.8), VERT2, M.Fabric)
	end
	return l
end
local function panda() -- panda roux : oreilles blanches, masque, bavoir sombre, et une branche de bambou dans le dos
	local l, p, d = carnet()
	local ROUX, CREME, SOMBRE, VERT, FEUILLE = rgb(188, 70, 30), rgb(255, 240, 220), rgb(54, 28, 30), rgb(112, 168, 62), rgb(142, 204, 84)
	p(T, V(2.04, 0.5, 1.76), V(0, 1.2, 0.05), ROUX, M.Carpet)
	d(T, V(0.9, 0.62, 0.4), V(0.94, 1.36, 0.1), CREME, M.Carpet, V(0, 0, -18)) d(T, V(0.62, 0.3, 0.38), V(1.02, 1.78, 0.1), CREME, M.Carpet, V(0, 0, -18)) d(T, V(0.5, 0.56, 0.1), V(0.96, 1.42, -0.12), SOMBRE, M.Carpet, V(0, 0, -18))
	d(T, V(0.46, 0.3, 0.14), V(0.46, 0.92, -0.86), CREME, M.Carpet, V(0, 0, 10)) d(T, V(0.24, 0.9, 0.16), V(0.8, 0.0, -0.82), ROUX, M.Carpet, V(0, 0, 14)) d(T, V(0.56, 0.62, 0.5), V(1.14, -0.02, -0.34), CREME, M.Carpet, V(0, 0, -22))
	for k = 0, 2 do -- le bavoir sombre, en pointe et ébouriffé
		d(B, V(0.62, 1.5 - k * 0.4, 0.14), V(0.26 + k * 0.32, 0.14 + k * 0.18, -0.68), SOMBRE, M.Carpet, V(0, 0, k * -8))
	end
	for k = 0, 5 do
		local t = ({ 0.94, 1.16, 1.3, 1.36, 1.24, 0.9 })[k + 1]
		p(BAS, V(t, t, 0.54), V(0, -0.24 + k * 0.09, 1.3 + k * 0.52), k == 5 and SOMBRE or k % 2 == 0 and ROUX or CREME:Lerp(ROUX, 0.3), M.Carpet)
	end
	for k = 0, 3 do -- le bambou, en travers du dos, noué par une corde
		p(B, V(0.28, 1.08, 0.28), V(-1.42 + k * 0.9, -0.3 + k * 0.86, 0.96), VERT, nil, V(0, 0, -46)) p(B, V(0.36, 0.12, 0.36), V(-1.05 + k * 0.9, 0.08 + k * 0.86, 0.96), FEUILLE, nil, V(0, 0, -46))
	end
	for k, q in { { 1.9, 2.5, 20 }, { 1.2, 2.5, -50 }, { 2.1, 2, 70 } } do
		p(B, V(0.24, 0.9, 0.07), V(q[1], q[2], 0.96 + k * 0.05), FEUILLE, M.Fabric, V(0, 0, q[3]))
	end
	p(B, V(0.2, 2.2, 0.1), V(0, 0.1, -0.78), rgb(206, 176, 120), M.Fabric, V(0, 0, -52))
	return l
end
local function neon() -- une crête de tubes, un casque audio, une visière d'un bord à l'autre
	local l, p, d = carnet()
	local ROSE, CYAN, NOIR = rgb(255, 60, 190), rgb(60, 236, 255), rgb(22, 20, 32)
	for k = 0, 5 do -- la crête
		local h = ({ 0.7, 1.1, 1.36, 1.3, 1, 0.66 })[k + 1]
		p(T, V(0.3, h, 0.2), V(0, 1.24 + h / 2, -0.82 + k * 0.34), k % 2 == 0 and ROSE or CYAN, M.Neon, V(-16 + k * 9, 0, 0))
	end
	p(T, V(0.5, 0.2, 2), V(0, 1.32, 0.04), NOIR, M.Metal)
	d(T, V(0.42, 1.06, 1.06), V(1.16, 0.54, 0.12), NOIR, M.Metal, nil, Cy) d(T, V(0.46, 0.8, 0.8), V(1.17, 0.54, 0.12), CYAN, M.Neon, nil, Cy) d(T, V(0.5, 0.56, 0.56), V(1.17, 0.54, 0.12), NOIR, M.Metal, nil, Cy) d(T, V(0.18, 0.8, 0.3), V(1.1, 1.1, 0.12), NOIR, M.Metal)
	p(T, V(2.08, 0.62, 0.3), V(0, 0.5, -0.9), NOIR, M.Glass) p(T, V(1.94, 0.13, 0.08), V(0, 0.62, -1.08), CYAN, M.Neon) p(T, V(1.5, 0.09, 0.08), V(-0.12, 0.42, -1.08), ROSE, M.Neon) p(T, V(0.16, 0.09, 0.08), V(0.82, 0.42, -1.08), ROSE, M.Neon)
	d(B, V(0.11, 1.4, 0.1), V(0.98, 0.02, -0.68), CYAN, M.Neon) p(B, V(2.06, 0.11, 0.1), V(0, -0.68, -0.68), CYAN, M.Neon)
	for k = 0, 4 do -- l'égaliseur, sur le ventre
		local h = ({ 0.4, 0.86, 0.6, 1.02, 0.5 })[k + 1]
		p(B, V(0.22, h, 0.1), V(-0.6 + k * 0.3, -0.5 + h / 2, -0.7), k % 2 == 0 and ROSE or CYAN, M.Neon)
	end
	d("UpperArm", V(1.4, 0.13, 1.36), V(0, 0.4, 0), ROSE, M.Neon) d("UpperArm", V(1.4, 0.13, 1.36), V(0, 0.14, 0), CYAN, M.Neon) d("LowerArm", V(1.4, 0.6, 1.4), V(0, 0, 0), NOIR, M.Metal) d("LowerArm", V(1.44, 0.12, 1.44), V(0, 0.2, 0), CYAN, M.Neon) d("LowerArm", V(1.44, 0.12, 1.44), V(0, -0.2, 0), ROSE, M.Neon)
	d("LowerLeg", V(1.24, 0.13, 1.22), V(0, 0.24, 0), CYAN, M.Neon) d("Foot", V(1.06, 0.14, 1.24), V(0, -0.1, 0), ROSE, M.Neon)
	for k = 0, 2 do
		p(BAS, V(1.06, 1.06, 0.14), V(0, -0.02 - k * 0.02, 1.5 + k * 0.72), k % 2 == 0 and CYAN or ROSE, M.Neon)
	end
	return l
end

-- Les chapeaux. Une pièce ronde posée à plat : disque(d, haut, y, couleur…).
local function coiffe()
	local l, p, d = carnet()
	return l, p, d, function(large, haut, y, couleur, matiere, x, z, incline)
		p(T, V(haut, large, large), V(x or 0, y, z or 0), couleur, matiere, incline and incline + PLAT or PLAT, Cy)
	end
end
-- Un bonnet qui penche : des tronçons de plus en plus fins le long d'un arc, qui retombe du côté droit.
local function pointe(p, tons, bas, large, bout, tombe)
	local place, a = V(0, bas, 0.02), 0
	for k = 0, 8 do
		local t = large + (bout - large) * k / 8
		local axe = V(math.sin(math.rad(a)), math.cos(math.rad(a)), 0)
		p(T, V(t, 0.36, t * 0.94), place, tons[k % #tons + 1], M.Fabric, V(0, 0, -a))
		a += tombe * math.min(k, 5) / 5
		place += (axe + V(math.sin(math.rad(a)), math.cos(math.rad(a)), 0)) * 0.155
	end
	return place
end
local function hautdeforme()
	local l, _, _, disque = coiffe()
	local NOIR = rgb(26, 24, 30)
	disque(2.9, 0.14, 1.12, NOIR, M.Fabric) disque(2.1, 0.3, 1.32, rgb(168, 92, 255), M.Fabric) disque(2.04, 1.7, 2.1, NOIR, M.Fabric) disque(2.16, 0.12, 2.96, NOIR, M.Fabric)
	return l
end
local function couronne()
	local l, p, _, disque = coiffe()
	disque(2.64, 0.46, 1.28, OR, M.Metal) disque(2.74, 0.12, 1.06, OR_SOMBRE, M.Metal) disque(2.2, 0.5, 1.38, rgb(142, 26, 44), M.Fabric)
	for n = 0, 7 do
		local a = n * math.pi / 4
		local r = V(math.sin(a), 0, -math.cos(a))
		p(T, V(0.46, 0.6 + n % 2 * 0.2, 0.14), r * 1.24 + V(0, 1.72, 0), OR, M.Metal, V(0, -math.deg(a), 0))
		p(T, V(0.22, 0.22, 0.22), r * 1.24 + V(0, 2.1 + n % 2 * 0.1, 0), n % 2 == 0 and rgb(255, 60, 66) or rgb(96, 180, 255), M.Glass, nil, Bo)
	end
	return l
end
local function lunettes()
	local l, p, d = carnet()
	local NOIR = rgb(20, 18, 24)
	d(T, V(0.8, 0.46, 0.14), V(0.46, 0.44, -0.98), NOIR, M.Glass) d(T, V(0.3, 0.07, 0.03), V(0.34, 0.54, -1.06), rgb(190, 196, 214), nil, V(0, 0, 24)) p(T, V(0.3, 0.1, 0.12), V(0, 0.52, -0.98), NOIR) d(T, V(0.1, 0.12, 1.1), V(0.99, 0.52, -0.44), NOIR)
	return l
end
local function feutre() -- le chapeau mou des voleurs de cinéma : calotte pincée, bord qui tombe devant
	local l, p, d, disque = coiffe()
	local GRIS, SOMBRE, RUBAN = rgb(92, 84, 94), rgb(66, 60, 70), rgb(24, 22, 26)
	disque(3, 0.13, 1.12, GRIS, M.Fabric) p(T, V(2, 0.12, 0.62), V(0, 1.02, -1.42), GRIS, M.Fabric, V(-22, 0, 0)) disque(2.5, 0.12, 1.2, SOMBRE, M.Fabric)
	disque(2.3, 0.34, 1.4, RUBAN, M.Fabric) disque(2.22, 0.5, 1.8, GRIS, M.Fabric) p(T, V(0.34, 0.36, 0.3), V(1.06, 1.42, 0), RUBAN, M.Fabric)
	d(T, V(0.74, 0.34, 1.6), V(0.5, 2.14, 0.06), GRIS, M.Fabric, V(0, 0, 12)) p(T, V(0.5, 0.2, 1.4), V(0, 2.06, 0.06), SOMBRE, M.Fabric)
	p(T, V(0.12, 0.9, 0.3), V(1.18, 1.84, -0.1), rgb(226, 62, 54), nil, V(20, 0, -10)) p(T, V(0.13, 0.5, 0.16), V(1.2, 1.94, -0.06), rgb(255, 160, 90), nil, V(20, 0, -10)) -- une plume
	return l
end
local function explorateur() -- feutre à large bord, délavé et taché, la calotte creusée, une corde pour ruban
	local l, p, d, disque = coiffe()
	local CUIR, CLAIR, OMBRE, CORDE = rgb(98, 66, 42), rgb(126, 90, 58), rgb(62, 42, 30), rgb(168, 134, 88)
	disque(3.3, 0.14, 1.12, CUIR, M.Fabric) disque(2.7, 0.13, 1.21, CLAIR, M.Fabric)
	d(T, V(0.16, 0.14, 1.9), V(1.62, 1.26, 0), CUIR, M.Fabric, V(0, 0, 38)) p(T, V(1.7, 0.12, 0.5), V(0, 1.03, -1.6), CUIR, M.Fabric, V(-18, 0, 0)) p(T, V(1.7, 0.12, 0.4), V(0, 1.03, 1.58), CUIR, M.Fabric, V(18, 0, 0))
	disque(2.24, 0.2, 1.36, OMBRE, M.Leather) disque(2.3, 0.08, 1.4, CORDE, M.Fabric) disque(2.12, 0.6, 1.72, CUIR, M.Fabric)
	d(T, V(0.72, 0.36, 1.7), V(0.52, 2.12, 0.04), CUIR, M.Fabric, V(0, 0, 10)) p(T, V(0.44, 0.22, 1.5), V(0, 2.04, 0.04), OMBRE, M.Fabric) p(T, V(1.3, 0.3, 0.3), V(0, 1.98, -0.86), CLAIR, M.Fabric, V(-20, 0, 0))
	-- L'usure : une pièce cousue, des taches, un accroc sur le bord.
	p(T, V(0.5, 0.36, 0.05), V(-0.56, 1.76, -1), CLAIR, M.Fabric, V(-4, 26, 8)) p(T, V(0.05, 0.3, 0.07), V(-0.56, 1.76, -1.02), CORDE, M.Fabric, V(-4, 26, 8))
	p(T, V(0.44, 0.03, 0.3), V(0.84, 1.285, -0.84), OMBRE, M.Fabric, V(0, 34, 0)) p(T, V(0.34, 0.03, 0.5), V(-1.12, 1.285, 0.4), OMBRE, M.Fabric, V(0, -20, 0)) p(T, V(0.24, 0.16, 0.16), V(1.2, 1.1, -1.12), rgb(20, 16, 16), nil, V(0, 45, 0))
	d(T, V(0.07, 0.9, 0.07), V(1.04, 0.62, -0.5), OMBRE, M.Leather, V(0, 0, 6)) -- la jugulaire, défaite
	return l
end
local function casse() -- bonnet noir roulé, et la lampe des cambrioleurs
	local l, p, d, disque = coiffe()
	local NOIR, ROULE = rgb(36, 36, 44), rgb(56, 56, 66)
	p(T, V(2.2, 0.6, 2), V(0, 1.4, 0.02), NOIR, M.Fabric) p(T, V(1.96, 0.36, 1.76), V(0, 1.84, 0.02), NOIR, M.Fabric) p(T, V(1.4, 0.24, 1.3), V(0, 2.1, 0.02), NOIR, M.Fabric)
	p(T, V(2.36, 0.4, 2.7), V(0, 1.08, -0.1), ROULE, M.Fabric)
	for k = -4, 4 do
		p(T, V(0.07, 0.42, 2.74), V(k * 0.25, 1.08, -0.1), NOIR, M.Fabric) p(T, V(2.4, 0.42, 0.07), V(0, 1.08, k * 0.27 - 0.1), NOIR, M.Fabric)
	end
	p(T, V(2.42, 0.14, 2.76), V(0, 1.34, -0.1), rgb(206, 66, 44), M.Fabric) p(T, V(0.6, 0.5, 0.2), V(0, 1.4, -1.5), rgb(70, 72, 80), M.Metal)
	p(T, V(0.16, 0.38, 0.38), V(0, 1.4, -1.62), rgb(255, 240, 186), M.Neon, FACE, Cy)
	return l
end
local function casquette() -- la visière de travers, l'autocollant encore dessus
	local l, p, d, disque = coiffe()
	local ROUGE, BLANC = rgb(214, 44, 48), rgb(240, 236, 226)
	p(T, V(2.16, 0.5, 2), V(0, 1.3, 0.04), ROUGE, M.Fabric) p(T, V(1.94, 0.36, 1.76), V(0, 1.7, 0.04), ROUGE, M.Fabric) p(T, V(1.4, 0.2, 1.3), V(0, 1.94, 0.04), ROUGE, M.Fabric) disque(0.3, 0.12, 2.08, BLANC, M.Fabric)
	p(T, V(1.2, 0.76, 0.1), V(0.05, 1.42, -1), BLANC, M.Fabric, V(-8, 0, 0)) p(T, V(1.9, 0.14, 1.3), V(0.26, 1.08, -1.32), ROUGE, M.Fabric, V(4, -16, 0)) p(T, V(1.5, 0.13, 0.4), V(0.44, 1.05, -1.98), ROUGE, M.Fabric, V(4, -16, 0))
	disque(0.44, 0.04, 1.18, OR, M.Metal, 0.62, -1.62) p(T, V(0.44, 0.44, 0.05), V(0.05, 1.42, -1.07), rgb(34, 32, 40), M.Fabric, V(-8, 0, 45)) p(T, V(0.2, 0.2, 0.05), V(0.05, 1.42, -1.1), ROUGE, M.Fabric, V(-8, 0, 45))
	return l
end
local function marmite() -- émaillée rouge, à l'envers, la louche encore accrochée
	local l, p, d, disque = coiffe()
	local EMAIL, CREME, NOIR = rgb(196, 42, 40), rgb(240, 230, 210), rgb(40, 38, 42)
	disque(2.98, 0.18, 0.98, CREME) disque(2.8, 1.1, 1.6, EMAIL, M.Metal) disque(2.66, 0.2, 2.24, EMAIL:Lerp(NOIR, 0.2), M.Metal) disque(2.1, 0.06, 2.36, NOIR, M.Metal)
	d(T, V(0.4, 0.16, 0.9), V(1.6, 1.34, 0), NOIR, M.Metal) d(T, V(0.16, 0.16, 0.9), V(1.8, 1.34, 0), NOIR, M.Metal)
	for k, q in { { -0.5, 1.5 }, { 0.36, 1.9 }, { 0.8, 1.36 } } do
		p(T, V(0.24 + k * 0.05, 0.2, 0.05), V(q[1], q[2], -1.4 + math.abs(q[1]) * 0.16), CREME, nil, V(0, -q[1] * 26, k * 20)) -- les éclats
	end
	p(T, V(0.1, 1.8, 0.1), V(-1.62, 1.2, 0.62), rgb(170, 174, 180), M.Metal, V(-8, 0, 10)) p(T, V(0.5, 0.34, 0.5), V(-1.44, 0.24, 0.74), rgb(150, 154, 160), M.Metal, nil, Bo)
	return l
end
local function beignet() -- il flotte tout seul au-dessus de la tête
	local l, p = carnet()
	local PATE, ROSE = rgb(222, 158, 88), rgb(255, 128, 190)
	local TONS = { rgb(255, 236, 90), rgb(96, 210, 255), rgb(255, 255, 255), rgb(140, 232, 110) }
	for k = 0, 13 do
		local a = k * math.pi / 7
		local r, tour = V(math.sin(a), 0, -math.cos(a)), V(0, -math.deg(a), 0)
		p(T, V(0.58, 0.42, 0.62), r * 0.98 + V(0, 2.04, 0), PATE, M.Fabric, tour) p(T, V(0.58, 0.18, 0.66), r * 0.98 + V(0, 2.28, 0), ROSE, nil, tour) p(T, V(0.3, 0.2 + k % 3 * 0.08, 0.06), r * 1.3 + V(0, 2.16, 0), ROSE, nil, tour)
		p(T, V(0.24, 0.06, 0.07), r * (0.86 + k % 3 * 0.14) + V(0, 2.39, 0), TONS[k % 4 + 1], nil, V(0, k * 67, 0)) p(T, V(0.07, 0.24, 0.05), r * 1.34 + V(0, 2.22, 0), TONS[(k + 2) % 4 + 1], nil, V(0, -math.deg(a), k * 50))
	end
	return l
end
local function helice()
	local l, p, d, disque = coiffe()
	local TONS = { rgb(222, 50, 52), rgb(255, 200, 50), rgb(54, 128, 222), rgb(70, 178, 84) }
	for k = 0, 3 do
		local x, z = k % 2 * 2 - 1, k // 2 * 2 - 1
		p(T, V(1.12, 0.5, 1.02), V(x * 0.56, 1.28, z * 0.51), TONS[k + 1], M.Fabric) p(T, V(0.98, 0.36, 0.88), V(x * 0.49, 1.68, z * 0.44), TONS[k + 1], M.Fabric) p(T, V(0.66, 0.22, 0.6), V(x * 0.33, 1.94, z * 0.3), TONS[k + 1], M.Fabric)
	end
	p(T, V(1.7, 0.12, 0.9), V(0, 1.08, -1.38), TONS[3], M.Fabric, V(6, 0, 0)) p(T, V(0.12, 0.6, 0.12), V(0, 2.3, 0), rgb(120, 122, 130), M.Metal) p(T, V(0.3, 0.3, 0.3), V(0, 2.62, 0), TONS[1], nil, nil, Bo)
	for _, s in { -1, 1 } do
		p(T, V(1.2, 0.07, 0.4), V(s * 0.66, 2.6, s * 0.16), TONS[2], nil, V(s * 16, -14, 0)) p(T, V(0.3, 0.08, 0.42), V(s * 1.22, 2.6, s * 0.3), TONS[1], nil, V(s * 16, -14, 0))
	end
	return l
end
local function viking()
	local l, p, d, disque = coiffe()
	local FER, CLOU, CORNE = rgb(132, 134, 142), rgb(196, 160, 84), rgb(236, 222, 190)
	p(T, V(2.2, 0.5, 2.04), V(0, 1.34, 0.02), FER, M.Metal) p(T, V(1.94, 0.4, 1.78), V(0, 1.76, 0.02), FER, M.Metal) p(T, V(1.34, 0.28, 1.24), V(0, 2.06, 0.02), FER, M.Metal)
	p(T, V(2.32, 0.24, 2.7), V(0, 1.1, -0.1), CLOU, M.Metal) p(T, V(0.24, 1.2, 2.1), V(0, 1.7, 0.02), CLOU, M.Metal) p(T, V(0.3, 0.86, 0.14), V(0, 0.82, -1.36), CLOU, M.Metal)
	for k = -2, 2 do
		p(T, V(0.16, 0.16, 0.12), V(k * 0.44, 1.1, -1.48), rgb(236, 210, 140), M.Metal, nil, Bo)
	end
	d(T, V(0.3, 0.6, 0.6), V(1.2, 1.5, 0), CLOU, M.Metal) d(T, V(0.66, 0.5, 0.5), V(1.54, 1.6, 0), CORNE, nil, V(0, 0, 18)) d(T, V(0.42, 0.66, 0.42), V(1.92, 1.96, 0), CORNE, nil, V(0, 0, -16)) d(T, V(0.3, 0.56, 0.3), V(1.92, 2.46, 0), CORNE:Lerp(FER, 0.2), nil, V(0, 0, 10)) d(T, V(0.16, 0.4, 0.16), V(1.8, 2.84, 0), rgb(120, 104, 88), nil, V(0, 0, 24))
	return l
end
local function magicien() -- un grand cône bleu nuit qui plie, semé d'étoiles
	local l, p, d, disque = coiffe()
	local BLEU, OR2 = rgb(52, 48, 148), rgb(255, 214, 92)
	disque(3.3, 0.14, 1.08, BLEU, M.Fabric, 0, -0.04) disque(2.24, 0.34, 1.32, OR2, M.Fabric)
	for k = 0, 6 do
		local r = 2.06 - k * 0.27
		disque(r, 0.42, 1.62 + k * 0.32 - math.max(k - 4, 0) * 0.1, BLEU:Lerp(rgb(120, 70, 210), k % 2 * 0.25), M.Fabric, math.max(k - 2, 0) ^ 1.6 * 0.09, 0, V(0, 0, -math.max(k - 2, 0) * 7))
	end
	p(T, V(0.5, 0.5, 0.12), V(0, 1.32, -1.14), OR2, M.Metal, COIN) p(T, V(0.24, 0.24, 0.14), V(0, 1.32, -1.16), rgb(110, 200, 255), M.Glass, COIN)
	etoile(p, T, V(-0.44, 1.94, -0.92), 0.36, OR2) etoile(p, T, V(0.4, 2.2, -0.82), 0.28, OR2) etoile(p, T, V(-0.06, 2.62, -0.66), 0.3, OR2) croissant(p, T, V(0.2, 1.84, -1), 0.22, 0.12, OR2, nil, 60)
	return l
end
local function banane() -- la peau, posée comme une pieuvre
	local l, p, d = carnet()
	local JAUNE, CHAIR, BRUN = rgb(252, 214, 52), rgb(252, 238, 182), rgb(96, 66, 34)
	p(T, V(1.9, 0.2, 1.8), V(0, 1.58, 0.02), JAUNE) p(T, V(1.2, 0.3, 1.2), V(0, 1.8, 0.02), JAUNE, nil, V(0, 45, 0)) p(T, V(0.6, 0.5, 0.6), V(0, 2.1, 0.02), JAUNE, nil, V(0, 45, 0)) p(T, V(0.34, 0.5, 0.34), V(0.06, 2.5, 0.02), JAUNE, nil, V(0, 45, -10)) p(T, V(0.24, 0.24, 0.24), V(0.14, 2.82, 0.02), BRUN, nil, V(0, 45, -10))
	d(T, V(0.16, 1.5, 0.9), V(1.32, 0.92, 0.04), JAUNE, nil, V(0, 0, 14)) d(T, V(0.6, 0.16, 0.9), V(1.02, 1.62, 0.04), JAUNE, nil, V(0, 0, -20)) d(T, V(0.4, 0.14, 0.7), V(1.58, 0.16, 0.04), JAUNE, nil, V(0, 0, -30)) d(T, V(0.08, 1.4, 0.7), V(1.22, 0.9, 0.04), CHAIR, nil, V(0, 0, 14))
	p(T, V(0.9, 0.16, 1), V(0, 1.5, -1.06), JAUNE, nil, V(16, 0, 0)) p(T, V(0.86, 0.6, 0.14), V(0, 1.12, -1.56), JAUNE, nil, V(-16, 0, 0)) p(T, V(0.6, 0.14, 0.4), V(0, 0.84, -1.76), JAUNE, nil, V(-20, 0, 0)) p(T, V(0.9, 1.5, 0.16), V(0, 0.86, 1.12), JAUNE, nil, V(14, 0, 0)) p(T, V(0.7, 0.14, 0.4), V(0, 0.12, 1.4), JAUNE, nil, V(-26, 0, 0))
	for k, q in { { -0.3, 1.24, -1.62 }, { 0.2, 1, -1.6 } } do
		p(T, V(0.16, 0.12, 0.06), V(q[1], q[2], q[3]), BRUN, nil, V(-16, 0, 20 * k))
	end
	return l
end
local function dormeur() -- bonnet de nuit rayé, le pompon à l'épaule
	local l, p = carnet()
	local BLEU, BLANC = rgb(88, 124, 206), rgb(240, 238, 246)
	p(T, V(2.36, 0.44, 2.72), V(0, 1.12, -0.1), BLANC, M.Fabric)
	p(T, V(0.6, 0.6, 0.6), pointe(p, { BLEU, BLANC }, 1.46, 2.04, 0.36, 27), rgb(255, 210, 90), M.Fabric, nil, Bo)
	etoile(p, T, V(-0.5, 1.14, -1.49), 0.34, rgb(255, 206, 90))
	return l
end
local function grenouille() -- la capuche : le visage du raton sort de la bouche
	local l, p, d = carnet()
	local VERT, CLAIR, NOIR = rgb(94, 178, 66), rgb(156, 220, 104), rgb(20, 24, 20)
	p(T, V(2.7, 0.56, 2.3), V(0, 1.5, 0.12), VERT, M.Fabric) p(T, V(2.7, 1.8, 0.3), V(0, 0.4, 1.16), VERT, M.Fabric) d(T, V(0.26, 1.9, 1.9), V(1.36, 0.36, 0.3), VERT, M.Fabric) p(T, V(2.2, 0.26, 1.8), V(0, 1.86, 0.12), VERT, M.Fabric)
	p(T, V(2.7, 0.24, 0.5), V(0, 1.42, -1.1), CLAIR, M.Fabric) d(T, V(0.2, 0.34, 0.16), V(0.3, 1.66, -1.32), NOIR, nil, V(0, 0, 0)) p(T, V(2.9, 0.4, 2.1), V(0, -0.62, 0.24), CLAIR, M.Fabric)
	d(T, V(0.92, 0.92, 0.92), V(0.76, 2.2, -0.34), VERT, M.Fabric, nil, Bo) d(T, V(0.2, 0.66, 0.66), V(0.76, 2.24, -0.74), rgb(252, 252, 244), nil, FACE, Cy) d(T, V(0.22, 0.34, 0.34), V(0.7, 2.24, -0.78), NOIR, nil, FACE, Cy) d(T, V(0.24, 0.1, 0.1), V(0.64, 2.34, -0.79), rgb(255, 255, 255), nil, FACE, Cy)
	d(T, V(0.06, 0.4, 0.4), V(1.51, 0.7, -0.2), rgb(240, 140, 130), nil, nil, Cy)
	return l
end
local function canard() -- un canard de bain, très fier, dans sa mousse
	local l, p, d = carnet()
	local JAUNE, OMBRE, BEC, NOIR = rgb(255, 214, 46), rgb(240, 184, 30), rgb(246, 122, 34), rgb(18, 16, 18)
	for k = 0, 8 do
		local a = k * 0.7
		p(T, V(0.6, 0.6, 0.6) * (0.8 + k % 3 * 0.2), V(math.sin(a) * 0.98, 1.44 + k % 2 * 0.1, -math.cos(a) * 0.9), rgb(236, 246, 255), nil, nil, Bo)
	end
	p(T, V(1.4, 0.8, 1.8), V(0, 1.98, 0.1), JAUNE) p(T, V(1.1, 0.3, 1.5), V(0, 2.46, 0.16), JAUNE) p(T, V(0.7, 0.4, 0.4), V(0, 2.44, 1.06), JAUNE, nil, V(-34, 0, 0)) d(T, V(0.2, 0.5, 1), V(0.76, 2.08, 0.24), OMBRE, nil, V(14, 0, 0))
	p(T, V(1.1, 0.98, 1), V(0, 2.96, -0.5), JAUNE) p(T, V(0.8, 0.2, 0.7), V(0, 3.52, -0.5), JAUNE) p(T, V(0.6, 0.18, 0.5), V(0, 2.88, -1.2), BEC) p(T, V(0.44, 0.12, 0.36), V(0, 2.74, -1.14), BEC:Lerp(NOIR, 0.2)) d(T, V(0.08, 0.26, 0.2), V(0.56, 3.1, -0.76), NOIR) d(T, V(0.1, 0.09, 0.08), V(0.57, 3.17, -0.8), rgb(255, 255, 255))
	return l
end
local function perenoel()
	local l, p, d = carnet()
	local ROUGE, BLANC = rgb(204, 32, 40), rgb(248, 244, 238)
	p(T, V(2.4, 0.48, 2.76), V(0, 1.12, -0.1), BLANC, M.Carpet)
	p(T, V(0.72, 0.72, 0.72), pointe(p, { ROUGE, rgb(188, 26, 34) }, 1.46, 2.06, 0.46, 24), BLANC, M.Carpet, nil, Bo)
	d(T, V(0.4, 0.16, 0.08), V(0.24, 1.18, -1.5), rgb(46, 132, 62), nil, V(0, 0, 24)) p(T, V(0.2, 0.2, 0.2), V(0, 1.12, -1.52), ROUGE, nil, nil, Bo) -- un brin de houx
	return l
end
local function bois() -- le serre-tête du réveillon : des bois en peluche et des grelots
	local l, p, d = carnet()
	local BRUN, CLAIR = rgb(132, 84, 48), rgb(188, 132, 80)
	p(T, V(2.2, 0.2, 0.5), V(0, 1.56, 0), rgb(196, 34, 40), M.Fabric) d(T, V(0.2, 1.4, 0.5), V(1.08, 0.88, 0), rgb(196, 34, 40), M.Fabric)
	d(T, V(0.3, 1, 0.3), V(0.62, 2.1, 0), BRUN, M.Carpet, V(0, 0, -16)) d(T, V(0.3, 0.9, 0.3), V(1, 2.86, 0), BRUN, M.Carpet, V(0, 0, -34)) d(T, V(0.28, 0.7, 0.28), V(0.6, 2.86, 0), CLAIR, M.Carpet, V(0, 0, 24)) d(T, V(0.7, 0.28, 0.28), V(1.2, 2.44, 0), CLAIR, M.Carpet, V(0, 0, 24)) d(T, V(0.26, 0.46, 0.26), V(1.4, 3.36, 0), CLAIR, M.Carpet, V(0, 0, -10))
	for k, q in { { 0.72, 1.74, 1 }, { 1.5, 2.5, 2 }, { 0.44, 3.12, 3 } } do
		d(T, V(0.34, 0.34, 0.34), V(q[1], q[2], -0.22), ({ OR, rgb(226, 50, 54), rgb(70, 178, 84) })[k], M.Metal, nil, Bo)
	end
	p(T, V(0.44, 0.44, 0.44), V(0, 0.14, -1.42), rgb(240, 40, 44), M.Neon, nil, Bo)
	return l
end

-- Les tenues. Celles du dos (cape, jet pack) passent sous le sac de butin.
local function bandana(couleur, sombre) -- un torchon de cuisine, à carreaux
	return function()
		local l, p, d = carnet()
		local BLANC = rgb(246, 240, 230)
		p(B, V(2, 0.3, 1.62), V(0, 0.84, 0), couleur, M.Fabric)
		for k = 0, 4 do
			p(B, V(1.9 - k * 0.4, 0.22, 0.12), V(0, 0.68 - k * 0.2, -0.78 + k * 0.012), k % 2 == 0 and couleur or sombre, M.Fabric)
		end
		for k = 0, 2 do -- la trame : des bandes claires, en long et en travers
			p(B, V(1.7 - k * 0.72, 0.07, 0.04), V(0, 0.66 - k * 0.24, -0.86), BLANC, M.Fabric)
			d(B, V(0.07, 0.62 - k * 0.2, 0.04), V(0.1 + k * 0.28, 0.46 + k * 0.1, -0.87), BLANC, M.Fabric)
		end
		p(B, V(0.34, 0.3, 0.26), V(0.86, 0.86, 0.66), sombre, M.Fabric, V(0, 0, 20)) p(B, V(0.2, 0.62, 0.12), V(1.1, 0.56, 0.74), couleur, M.Fabric, V(0, 0, 24)) p(B, V(0.2, 0.5, 0.12), V(0.84, 0.52, 0.76), couleur, M.Fabric, V(0, 0, -8))
		return l
	end
end
local function rayures() -- le pyjama rayé du pénitencier, son numéro et son boulet
	local l, p, d = carnet()
	local NOIR, BLANC, FER = rgb(34, 32, 40), rgb(238, 234, 224), rgb(66, 68, 76)
	for k = 0, 4 do
		local ton = k % 2 == 0 and BLANC or NOIR
		p(B, V(2.44, 0.34, 1.44), V(0, 0.66 - k * 0.33, -0.02), ton, M.Fabric)
		if k < 4 then
			d("UpperArm", V(1.29, 0.31, 1.25), V(0, 0.44 - k * 0.3, 0), ton, M.Fabric) d("UpperLeg", V(1.17, 0.25, 1.15), V(0, 0.34 - k * 0.24, 0), ton, M.Fabric) d("LowerLeg", V(1.17, 0.24, 1.15), V(0, 0.32 - k * 0.22, 0), ton, M.Fabric)
		end
		if k < 3 then
			d("LowerArm", V(1.34, 0.3, 1.34), V(0, 0.36 - k * 0.3, 0), ton, M.Fabric)
		end
	end
	p(BAS, V(2.44, 0.4, 1.3), V(0, 0, 0), NOIR, M.Fabric) p(B, V(1.1, 0.4, 0.06), V(0, 0.36, -0.77), rgb(250, 248, 240)) -- « 0815 », en petits traits
	for _, q in { { -0.36, 0, 0.05, 0.24 }, { -0.24, 0, 0.05, 0.24 }, { -0.3, 0.1, 0.14, 0.05 }, { -0.3, -0.1, 0.14, 0.05 }, { -0.12, 0, 0.05, 0.24 }, { 0.02, 0, 0.05, 0.24 }, { -0.05, 0, 0.12, 0.05 }, { -0.05, 0.1, 0.12, 0.05 }, { -0.05, -0.1, 0.12, 0.05 }, { 0.16, 0, 0.06, 0.24 }, { 0.36, 0.1, 0.16, 0.05 }, { 0.3, 0.05, 0.05, 0.12 }, { 0.36, 0, 0.14, 0.05 }, { 0.42, -0.05, 0.05, 0.12 }, { 0.36, -0.1, 0.16, 0.05 } } do
		p(B, V(q[3], q[4], 0.04), V(-q[1], 0.36 + q[2], -0.81), NOIR)
	end
	p("LeftLowerLeg", V(1.3, 0.2, 1.28), V(0, -0.34, 0), FER, M.Metal) p("LeftLowerLeg", V(0.14, 0.3, 0.14), V(-0.7, -0.34, 0.3), FER, M.Metal) p("LeftLowerLeg", V(0.8, 0.8, 0.8), V(-1.12, -0.22, 0.44), rgb(44, 44, 52), M.Metal, nil, Bo)
	return l
end
local function patron() -- costume croisé, cravate rouge, chaîne en or
	local l, p, d = carnet()
	local NOIR, REVERS, CHEMISE, ROUGE = rgb(40, 38, 50), rgb(62, 58, 76), rgb(246, 244, 240), rgb(196, 30, 40)
	p(B, V(2.46, 1.66, 1.4), V(0, 0, 0), NOIR, M.Fabric)
	for k = 0, 3 do
		p(B, V(1.1 - k * 0.24, 0.24, 0.06), V(0, 0.68 - k * 0.22, -0.72), CHEMISE, M.Fabric)
	end
	d(B, V(0.32, 0.96, 0.08), V(0.46, 0.34, -0.75), REVERS, M.Fabric, V(0, 0, -24)) d(B, V(0.3, 0.2, 0.08), V(0.66, 0.5, -0.76), REVERS, M.Fabric, V(0, 0, 20)) p(B, V(0.26, 0.2, 0.1), V(0, 0.7, -0.77), ROUGE, M.Fabric) p(B, V(0.22, 0.66, 0.07), V(0, 0.3, -0.76), ROUGE, M.Fabric) p(B, V(0.17, 0.17, 0.07), V(0, -0.02, -0.76), ROUGE, M.Fabric, COIN)
	p(B, V(1.9, 0.24, 1.5), V(0, 0.86, 0), CHEMISE, M.Fabric)
	for k = 0, 1 do
		d(B, V(0.05, 0.14, 0.14), V(0.26, -0.26 - k * 0.3, -0.73), OR, M.Metal, FACE, Cy)
	end
	p(B, V(0.4, 0.14, 0.06), V(0.78, 0.18, -0.73), rgb(150, 84, 220), M.Fabric) p(B, V(0.2, 0.2, 0.06), V(0.72, 0.28, -0.73), rgb(150, 84, 220), M.Fabric, COIN) p(B, V(0.7, 0.06, 0.05), V(-0.66, -0.34, -0.74), OR, M.Metal, V(0, 0, 14))
	d("UpperArm", V(1.29, 1.24, 1.25), V(0, 0, 0), NOIR, M.Fabric) d("LowerArm", V(1.34, 0.7, 1.34), V(0, 0.18, 0), NOIR, M.Fabric) d("LowerArm", V(1.36, 0.16, 1.36), V(0, -0.24, 0), CHEMISE, M.Fabric) p("LeftLowerArm", V(1.4, 0.14, 1.4), V(0, -0.38, 0), OR, M.Metal)
	p(BAS, V(2.46, 0.4, 1.32), V(0, 0, 0), rgb(24, 22, 28), M.Leather) p(BAS, V(0.44, 0.34, 0.1), V(0, 0, -0.68), OR, M.Metal) d("UpperLeg", V(1.17, 0.96, 1.15), V(0, 0, 0), NOIR, M.Fabric) d("LowerLeg", V(1.17, 0.9, 1.15), V(0, 0, 0), NOIR, M.Fabric)
	return l
end
local function baroudeur() -- veste sombre aux manches roulées, sangles, ceinture à poches, pantalon rapiécé, bottes
	local l, p, d = carnet()
	local VESTE, OMBRE, CHEMISE, CUIR, TOILE, LAITON = rgb(50, 48, 42), rgb(34, 33, 31), rgb(94, 80, 62), rgb(74, 48, 32), rgb(44, 42, 44), rgb(150, 118, 62)
	p(B, V(2.44, 1.64, 1.38), V(0, 0, 0), VESTE, M.Fabric) p(B, V(0.62, 1.4, 0.05), V(0, 0.1, -0.7), CHEMISE, M.Fabric) p(B, V(0.05, 1.3, 0.07), V(0, 0.1, -0.71), OMBRE, M.Fabric)
	d(B, V(0.3, 0.9, 0.09), V(0.42, 0.36, -0.73), OMBRE, M.Fabric, V(0, 0, -16)) p(B, V(1.96, 0.3, 1.56), V(0, 0.8, 0), OMBRE, M.Fabric)
	d(B, V(0.6, 0.44, 0.12), V(0.78, 0.02, -0.73), VESTE, M.Fabric) d(B, V(0.64, 0.14, 0.15), V(0.78, 0.22, -0.74), OMBRE, M.Fabric) d(B, V(0.1, 0.1, 0.06), V(0.78, 0.18, -0.82), LAITON, M.Metal)
	d(B, V(0.24, 1.68, 0.1), V(0.98, 0.02, -0.8), CUIR, M.Leather) d(B, V(0.26, 0.16, 0.06), V(0.98, 0.5, -0.87), LAITON, M.Metal) p(B, V(0.5, 0.4, 0.05), V(-0.5, -0.42, 0.7), CHEMISE, M.Fabric, V(0, 0, 8)) -- les bretelles du sac, une pièce au dos
	p(BAS, V(2.52, 0.34, 1.42), V(0, 0.1, 0), CUIR, M.Leather) p(BAS, V(0.44, 0.38, 0.1), V(0, 0.1, -0.73), LAITON, M.Metal) p(BAS, V(0.24, 0.2, 0.12), V(0, 0.1, -0.74), OMBRE, M.Leather)
	d(BAS, V(0.5, 0.5, 0.3), V(0.84, 0, -0.8), CUIR, M.Leather) d(BAS, V(0.54, 0.16, 0.34), V(0.84, 0.2, -0.8), OMBRE, M.Leather)
	d("UpperArm", V(1.3, 1.24, 1.26), V(0, 0, 0), VESTE, M.Fabric) d("UpperArm", V(1.38, 0.26, 1.34), V(0, -0.52, 0), CHEMISE, M.Fabric) p("LeftUpperArm", V(0.05, 0.44, 0.5), V(-0.67, 0.12, 0), CHEMISE, M.Fabric, V(10, 0, 0))
	d("LowerArm", V(1.38, 0.24, 1.38), V(0, -0.3, 0), CUIR, M.Leather) d("UpperLeg", V(1.18, 0.98, 1.16), V(0, 0, 0), TOILE, M.Fabric) d("LowerLeg", V(1.18, 0.6, 1.16), V(0, 0.2, 0), TOILE, M.Fabric)
	p("RightUpperLeg", V(0.62, 0.44, 0.06), V(0.04, -0.12, -0.58), CHEMISE, M.Fabric, V(0, 0, 6)) p("LeftLowerLeg", V(0.5, 0.36, 0.06), V(0, 0.26, -0.58), OMBRE, M.Fabric, V(0, 0, -8)) p("LeftUpperLeg", V(0.14, 0.5, 0.6), V(-0.64, 0, 0), OMBRE, M.Fabric)
	d("LowerLeg", V(1.28, 0.62, 1.26), V(0, -0.3, 0), CUIR, M.Leather) d("LowerLeg", V(1.32, 0.12, 1.3), V(0, -0.02, 0), OMBRE, M.Leather) d("LowerLeg", V(1.32, 0.09, 1.3), V(0, -0.36, 0), OMBRE, M.Leather)
	return l
end
local function drap(p, d, couleur, sombre, bord) -- une cape : large en bas, fendue pour la queue
	p(B, V(2.36, 0.24, 0.24), V(0, 0.78, 0.62), couleur, M.Fabric) p(B, V(2.36, 1.2, 0.1), V(0, 0.2, 0.68), couleur, M.Fabric, V(-3, 0, 0))
	d(B, V(1.06, 1.1, 0.1), V(0.76, -0.86, 0.8), couleur, M.Fabric, V(-7, 0, 4)) d(B, V(1.16, 1, 0.1), V(0.86, -1.76, 0.96), couleur, M.Fabric, V(-12, 0, 5))
	for k = 0, 2 do -- les plis
		d(B, V(0.1, 2.7, 0.06), V(0.34 + k * 0.42, -0.72, 0.84), sombre, M.Fabric, V(-8, 0, 3 + k * 2))
	end
	d(B, V(1.2, 0.22, 0.16), V(0.9, -2.24, 1.08), bord, M.Fabric, V(-12, 0, 5))
end
local function heros() -- le rideau du salon, avec sa tringle et ses anneaux
	local l, p, d = carnet()
	local VELOURS, PLI, FRANGE = rgb(122, 26, 34), rgb(82, 14, 24), rgb(204, 156, 70)
	drap(p, d, VELOURS, PLI, FRANGE)
	p(B, V(3.1, 0.14, 0.14), V(0, 0.98, 0.78), rgb(150, 110, 52), M.Metal, nil, Cy) d(B, V(0.24, 0.26, 0.26), V(1.6, 0.98, 0.78), rgb(176, 132, 62), M.Metal, nil, Bo)
	for k = -3, 3 do -- les anneaux, puis les glands de la frange
		p(B, V(0.08, 0.3, 0.3), V(k * 0.36, 0.92, 0.78), rgb(196, 150, 72), M.Metal, nil, Cy)
		p(B, V(0.12, 0.26, 0.1), V(k * 0.42, -2.36, 1.2), FRANGE, M.Fabric)
	end
	d(B, V(0.5, 0.26, 1.3), V(0.9, 0.84, 0), VELOURS, M.Fabric) p(B, V(2, 0.12, 0.12), V(0, 0.62, -0.76), FRANGE, M.Fabric) d(B, V(0.12, 0.6, 0.12), V(0.14, 0.32, -0.78), FRANGE, M.Fabric, V(0, 0, 10)) -- noué par l'embrasse
	return l
end
local function royale() -- le tapis du couloir, avec ses losanges et ses franges
	local l, p, d = carnet()
	local ROUGE, BORD, ECRU = rgb(116, 30, 30), rgb(44, 34, 46), rgb(214, 190, 142)
	drap(p, d, ROUGE, BORD, ECRU)
	d(B, V(0.6, 0.28, 1.4), V(0.86, 0.84, 0), ROUGE, M.Carpet) p(B, V(2.4, 0.3, 0.14), V(0, 0.62, -0.74), ROUGE, M.Carpet) p(B, V(2.4, 0.08, 0.16), V(0, 0.52, -0.74), ECRU, M.Carpet)
	d(B, V(0.14, 0.5, 0.1), V(0.3, 0.6, -0.84), rgb(150, 150, 158), M.Metal, V(0, 0, 16)) -- tenu par une pince à linge
	for k = 0, 2 do -- trois médaillons, de la nuque aux chevilles
		local y, z, penche = 0.24 - k * 0.98, 0.76 + k * 0.13, -4 - k * 4
		for n, q in { { 0.72, ECRU }, { 0.56, BORD }, { 0.3, ECRU } } do
			p(B, V(q[1], q[1], 0.05), V(0, y, z + n * 0.02), q[2], M.Carpet, V(penche, 0, 45))
		end
	end
	for k = -4, 4 do
		p(B, V(0.1, 0.3, 0.06), V(k * 0.38, -2.44, 1.2), ECRU, M.Fabric, V(-12, 0, k * 2))
	end
	return l
end
local function fusee() -- deux extincteurs, du scotch et beaucoup d'espoir. « Dorsal » : caché quand il porte du butin
	local l, p, d = carnet()
	local ROUGE, FER, SANGLE = rgb(210, 48, 40), rgb(150, 154, 164), rgb(54, 48, 50)
	local function q(taille, place, couleur, matiere, r, forme)
		d(B, taille, place, couleur, matiere, r, forme, "Dorsal")
	end
	q(V(1.7, 0.82, 0.82), V(0.6, 0.46, 1.12), ROUGE, M.Metal, PLAT, Cy) q(V(0.3, 0.6, 0.6), V(0.6, 1.44, 1.12), FER, M.Metal, PLAT, Cy) q(V(0.34, 0.34, 0.34), V(0.6, 1.7, 1.12), rgb(250, 206, 60), nil, nil, Bo)
	q(V(0.16, 0.86, 0.86), V(0.6, 0.9, 1.12), FER, M.Metal, PLAT, Cy) q(V(0.2, 0.88, 0.88), V(0.6, 0.1, 1.12), rgb(120, 122, 130), M.Metal, PLAT, Cy) q(V(0.34, 0.56, 0.56), V(0.6, -0.54, 1.12), rgb(70, 72, 80), M.Metal, PLAT, Cy) q(V(0.2, 0.74, 0.74), V(0.6, -0.76, 1.12), rgb(90, 92, 100), M.Metal, PLAT, Cy)
	q(V(0.5, 0.62, 0.04), V(0.6, 0.5, 1.55), rgb(240, 234, 220)) q(V(0.4, 0.12, 0.05), V(0.6, 0.62, 1.56), ROUGE) q(V(0.14, 1.1, 0.14), V(1.06, 0.5, 1.2), rgb(26, 26, 30), nil, V(0, 0, 8)) q(V(0.7, 0.8, 0.1), V(1.2, -0.2, 1.12), FER, M.Metal, V(0, 0, 24)) q(V(0.5, 0.9, 0.3), V(0.1, 0.1, 0.8), FER, M.Metal)
	d(B, V(0.22, 1.66, 0.08), V(0.7, 0, -0.68), SANGLE, M.Leather) d(B, V(0.22, 0.1, 1.4), V(0.7, 0.84, 0), SANGLE, M.Leather) p(B, V(1.3, 0.18, 0.08), V(0, 0.1, -0.7), SANGLE, M.Leather) p(B, V(0.34, 0.3, 0.1), V(0, 0.1, -0.72), rgb(250, 206, 60), M.Metal)
	return l
end
local function manteau() -- la tenue du Père Noël, empruntée
	local l, p, d = carnet()
	local ROUGE, BLANC, NOIR = rgb(200, 30, 38), rgb(248, 244, 238), rgb(30, 28, 32)
	p(B, V(2.46, 1.66, 1.4), V(0, 0, 0), ROUGE, M.Fabric) p(B, V(0.36, 1.66, 0.12), V(0, 0, -0.72), BLANC, M.Carpet) p(B, V(2.1, 0.34, 1.62), V(0, 0.82, 0), BLANC, M.Carpet) p(BAS, V(2.62, 0.42, 1.5), V(0, -0.02, 0), BLANC, M.Carpet)
	p(B, V(2.52, 0.3, 1.5), V(0, -0.5, 0), NOIR, M.Leather) p(B, V(0.56, 0.46, 0.14), V(0, -0.5, -0.78), OR, M.Metal) p(B, V(0.32, 0.24, 0.16), V(0, -0.5, -0.79), NOIR, M.Leather)
	for k = 0, 1 do
		d(B, V(0.08, 0.2, 0.2), V(0.4, 0.42 - k * 0.42, -0.74), OR, M.Metal, FACE, Cy)
	end
	d("UpperArm", V(1.3, 1.24, 1.26), V(0, 0, 0), ROUGE, M.Fabric) d("LowerArm", V(1.35, 0.6, 1.35), V(0, 0.22, 0), ROUGE, M.Fabric) d("LowerArm", V(1.46, 0.32, 1.46), V(0, -0.18, 0), BLANC, M.Carpet) d("UpperLeg", V(1.17, 0.96, 1.15), V(0, 0, 0), ROUGE, M.Fabric) d("LowerLeg", V(1.18, 0.6, 1.16), V(0, -0.16, 0), NOIR, M.Leather) d("LowerLeg", V(1.28, 0.24, 1.26), V(0, 0.24, 0), BLANC, M.Carpet) d("Foot", V(1, 0.3, 1.06), V(0, 0, -0.04), NOIR, M.Leather)
	return l
end

-- Les compagnons : tout petits, posés sur le sol (y = 0), le museau vers -Z. Le script client les fait trotter ; chaque groupe tourne autour de son pivot.
local BLANC_OEIL, PUPILLE = rgb(255, 255, 255), rgb(16, 12, 14)
local function regard(p, d, x, y, z, t) -- deux yeux noirs et leur reflet
	d("Tete", V(t, t * 1.2, 0.05), V(x, y, z), PUPILLE)
	for s = -1, 1, 2 do
		p("Tete", V(t * 0.36, t * 0.36, 0.04), V(x * s + t * 0.18, y + t * 0.24, z - 0.03), BLANC_OEIL)
	end
end
C.carnet, C.regard, C.BETES = carnet, regard, {} -- BETES : celles que seuls les joueurs dessinent, remplies par Interface
local function bete(nom)
	return function()
		return C.BETES[nom]()
	end
end
local function rat() -- brun, les oreilles trop grandes, un bout de fromage qu'il ne lâche pas
	local l, p, d = carnet()
	local POIL, CLAIR, ROSE, FROMAGE = rgb(112, 94, 88), rgb(168, 150, 138), rgb(236, 150, 150), rgb(255, 204, 72)
	p("Corps", V(0.74, 0.62, 1.1), V(0, 0.56, 0.2), POIL, M.Carpet) p("Corps", V(0.62, 0.3, 0.9), V(0, 0.92, 0.26), POIL, M.Carpet) p("Corps", V(0.56, 0.16, 0.9), V(0, 0.26, 0.14), CLAIR, M.Carpet)
	p("Tete", V(0.62, 0.54, 0.56), V(0, 0.78, -0.56), POIL, M.Carpet) p("Tete", V(0.38, 0.32, 0.34), V(0, 0.68, -0.96), CLAIR, M.Carpet) p("Tete", V(0.16, 0.14, 0.1), V(0, 0.78, -1.16), ROSE)
	d("Tete", V(0.46, 0.5, 0.1), V(0.36, 1.2, -0.42), POIL, M.Carpet, V(0, 0, -14)) d("Tete", V(0.3, 0.34, 0.06), V(0.36, 1.2, -0.49), ROSE, nil, V(0, 0, -14))
	p("Tete", V(0.12, 0.12, 0.04), V(0, 0.48, -1.12), BLANC_OEIL)
	for k = -1, 1 do
		d("Tete", V(0.4, 0.02, 0.02), V(0.34, 0.68 + k * 0.05, -1.04), rgb(226, 220, 214), nil, V(0, 0, k * 14))
	end
	regard(p, d, 0.2, 0.88, -0.86, 0.13)
	d("Avant", V(0.18, 0.3, 0.2), V(0.26, 0.15, -0.2), POIL) d("Avant", V(0.2, 0.08, 0.28), V(0.26, 0.04, -0.26), ROSE) d("Arriere", V(0.24, 0.34, 0.34), V(0.3, 0.18, 0.56), POIL) d("Arriere", V(0.2, 0.08, 0.36), V(0.3, 0.04, 0.48), ROSE)
	for k = 0, 4 do
		p("Queue", V(0.15 - k * 0.018, 0.15 - k * 0.018, 0.36), V(0, 0.44 + k * k * 0.05, 0.9 + k * 0.3), ROSE:Lerp(POIL, k % 2 * 0.2), nil, V(-k * 13, 0, 0))
	end
	p("Tete", V(0.34, 0.24, 0.3), V(0.02, 0.44, -1.26), FROMAGE, nil, V(0, 20, 0)) p("Tete", V(0.09, 0.09, 0.03), V(-0.02, 0.48, -1.42), FROMAGE:Lerp(PUPILLE, 0.25), nil, V(0, 20, 0))
	return l, { Tete = V(0, 0.7, -0.3), Queue = V(0, 0.5, 0.74), LeftAvant = V(-0.26, 0.32, -0.2), RightAvant = V(0.26, 0.32, -0.2), LeftArriere = V(-0.3, 0.36, 0.56), RightArriere = V(0.3, 0.36, 0.56) }
end
local function raton() -- le petit frère, à quatre pattes, avec un bandana trop grand
	local l, p, d = carnet()
	local POIL, CLAIR, NOIR, ROUGE = rgb(138, 128, 146), rgb(236, 230, 238), rgb(36, 30, 40), rgb(206, 40, 46)
	p("Corps", V(0.96, 0.76, 1.24), V(0, 0.72, 0.18), POIL, M.Carpet) p("Corps", V(0.8, 0.2, 1.04), V(0, 1.16, 0.2), POIL, M.Carpet) p("Corps", V(0.66, 0.14, 0.9), V(0, 0.31, 0.18), CLAIR, M.Carpet)
	p("Corps", V(1.04, 0.24, 0.34), V(0, 0.96, -0.4), ROUGE, M.Fabric) p("Corps", V(0.6, 0.3, 0.1), V(0, 0.72, -0.5), ROUGE, M.Fabric, V(12, 0, 0)) p("Corps", V(0.3, 0.2, 0.1), V(0, 0.54, -0.52), ROUGE, M.Fabric, V(12, 0, 0))
	p("Tete", V(1.06, 0.84, 0.8), V(0, 1.26, -0.74), POIL, M.Carpet) p("Tete", V(0.8, 0.18, 0.62), V(0, 1.74, -0.72), POIL, M.Carpet) d("Tete", V(0.28, 0.4, 0.5), V(0.56, 1.12, -0.74), CLAIR, M.Carpet, V(0, 0, -12))
	d("Tete", V(0.44, 0.3, 0.08), V(0.27, 1.3, -1.16), NOIR, nil, V(0, 0, -12)) d("Tete", V(0.44, 0.12, 0.08), V(0.27, 1.54, -1.16), CLAIR, nil, V(0, 0, -8)) p("Tete", V(0.44, 0.32, 0.3), V(0, 1.02, -1.24), CLAIR, M.Carpet) p("Tete", V(0.18, 0.14, 0.08), V(0, 1.14, -1.42), NOIR)
	d("Tete", V(0.13, 0.17, 0.05), V(0.25, 1.32, -1.2), BLANC_OEIL) d("Tete", V(0.07, 0.11, 0.05), V(0.23, 1.31, -1.22), PUPILLE)
	d("Tete", V(0.34, 0.34, 0.16), V(0.42, 1.86, -0.66), POIL, M.Carpet, V(0, 0, -10)) d("Tete", V(0.18, 0.2, 0.06), V(0.42, 1.84, -0.76), CLAIR, nil, V(0, 0, -10))
	d("Avant", V(0.3, 0.42, 0.3), V(0.3, 0.24, -0.24), NOIR, M.Carpet) d("Arriere", V(0.34, 0.44, 0.38), V(0.32, 0.24, 0.6), NOIR, M.Carpet) d("Avant", V(0.32, 0.1, 0.38), V(0.3, 0.05, -0.3), NOIR) d("Arriere", V(0.34, 0.1, 0.42), V(0.32, 0.05, 0.54), NOIR)
	for k = 0, 5 do
		local t = 0.46 + math.min(k, 5 - k) * 0.08
		p("Queue", V(t, t, 0.28), V(0, 0.8 + k * k * 0.035, 0.9 + k * 0.23), k % 2 == 0 and POIL or NOIR, M.Carpet, V(-k * 10, 0, 0))
	end
	return l, { Tete = V(0, 1, -0.4), Queue = V(0, 0.8, 0.8), LeftAvant = V(-0.3, 0.46, -0.24), RightAvant = V(0.3, 0.46, -0.24), LeftArriere = V(-0.32, 0.46, 0.6), RightArriere = V(0.32, 0.46, 0.6) }
end
local function herisson() -- il ramasse tout avec ses piquants : une pomme, une feuille, un ticket
	local l, p, d = carnet()
	local PEAU, PIC, POINTE = rgb(214, 176, 134), rgb(94, 68, 52), rgb(232, 214, 184)
	p("Corps", V(0.94, 0.4, 1.2), V(0, 0.38, 0.14), PEAU, M.Carpet) p("Corps", V(1.04, 0.62, 1.26), V(0, 0.76, 0.24), PIC, M.Carpet) p("Corps", V(0.8, 0.26, 1), V(0, 1.16, 0.26), PIC, M.Carpet)
	for rang = 0, 3 do -- quatre rangées de piquants, couchés vers l'arrière
		for k = -2, 2 do
			local x, z = k * 0.22, -0.26 + rang * 0.34 + k % 2 * 0.1
			local haut = 1.3 - math.abs(k) * 0.16 - math.max(rang - 2, 0) * 0.12
			p("Corps", V(0.12, 0.46, 0.12), V(x * 1.15, haut, z), PIC, nil, V(30, 45, -k * 20)) p("Corps", V(0.07, 0.2, 0.07), V(x * 1.4, haut + 0.24, z + 0.13), POINTE, nil, V(30, 45, -k * 20))
		end
		d("Corps", V(0.4, 0.12, 0.12), V(0.6, 0.72, -0.26 + rang * 0.32), PIC, nil, V(0, -30, 14)) d("Corps", V(0.16, 0.07, 0.07), V(0.82, 0.77, -0.13 + rang * 0.32), POINTE, nil, V(0, -30, 14))
	end
	p("Tete", V(0.7, 0.52, 0.46), V(0, 0.56, -0.58), PEAU, M.Carpet) p("Tete", V(0.4, 0.32, 0.3), V(0, 0.48, -0.92), PEAU, M.Carpet) p("Tete", V(0.22, 0.2, 0.2), V(0, 0.54, -1.12), PUPILLE) p("Tete", V(0.76, 0.18, 0.4), V(0, 0.88, -0.5), PIC, M.Carpet)
	d("Tete", V(0.2, 0.2, 0.1), V(0.34, 0.8, -0.66), PEAU) d("Tete", V(0.1, 0.06, 0.05), V(0.26, 0.46, -0.82), rgb(240, 146, 130))
	regard(p, d, 0.2, 0.66, -0.82, 0.13)
	d("Avant", V(0.2, 0.2, 0.26), V(0.3, 0.1, -0.26), PEAU:Lerp(PIC, 0.3)) d("Arriere", V(0.22, 0.2, 0.28), V(0.32, 0.1, 0.52), PEAU:Lerp(PIC, 0.3)) p("Queue", V(0.14, 0.14, 0.2), V(0, 0.42, 0.92), PEAU)
	p("Corps", V(0.38, 0.36, 0.38), V(0.12, 1.7, 0.3), rgb(214, 44, 48), nil, V(8, 20, -10)) p("Corps", V(0.06, 0.16, 0.06), V(0.16, 1.94, 0.32), rgb(96, 62, 38), nil, V(0, 0, -14)) p("Corps", V(0.2, 0.05, 0.12), V(0.28, 1.95, 0.32), rgb(98, 176, 72), nil, V(0, 0, 18))
	p("Corps", V(0.3, 0.04, 0.22), V(-0.34, 1.52, 0.02), rgb(244, 236, 216), nil, V(20, 30, 24))
	return l, { Tete = V(0, 0.56, -0.34), Queue = V(0, 0.42, 0.84), LeftAvant = V(-0.3, 0.22, -0.26), RightAvant = V(0.3, 0.22, -0.26), LeftArriere = V(-0.32, 0.22, 0.52), RightArriere = V(0.32, 0.22, 0.52) }
end
local function tortue() -- sa carapace est un couvercle de poubelle bosselé, avec sa poignée
	local l, p, d = carnet()
	local PEAU, OMBRE, TOLE, BORD = rgb(118, 164, 84), rgb(86, 126, 62), rgb(136, 142, 150), rgb(96, 100, 110)
	p("Corps", V(0.96, 0.3, 1.24), V(0, 0.4, 0.1), rgb(222, 206, 150)) p("Corps", V(0.16, 1.66, 1.66), V(0, 0.62, 0.12), BORD, M.Metal, PLAT, Cy) p("Corps", V(0.2, 1.46, 1.46), V(0, 0.76, 0.12), TOLE, M.Metal, PLAT, Cy) p("Corps", V(0.2, 1.1, 1.1), V(0, 0.94, 0.12), TOLE, M.Metal, PLAT, Cy) p("Corps", V(0.14, 0.7, 0.7), V(0, 1.08, 0.12), BORD, M.Metal, PLAT, Cy)
	d("Corps", V(0.1, 0.22, 0.12), V(0.24, 1.24, 0.12), BORD, M.Metal) p("Corps", V(0.58, 0.1, 0.12), V(0, 1.36, 0.12), BORD, M.Metal)
	p("Corps", V(0.34, 0.06, 0.26), V(-0.34, 1.02, -0.32), rgb(154, 88, 48), M.CorrodedMetal, V(0, 24, 8)) p("Corps", V(0.3, 0.06, 0.2), V(0.4, 0.98, 0.46), rgb(154, 88, 48), M.CorrodedMetal, V(0, -30, -10))
	p("Tete", V(0.34, 0.34, 0.4), V(0, 0.58, -0.86), OMBRE) p("Tete", V(0.6, 0.52, 0.56), V(0, 0.78, -1.2), PEAU) p("Tete", V(0.52, 0.14, 0.46), V(0, 1.08, -1.18), PEAU) p("Tete", V(0.5, 0.2, 0.16), V(0, 0.68, -1.52), PEAU) p("Tete", V(0.3, 0.03, 0.03), V(0, 0.64, -1.61), rgb(52, 74, 40)) d("Tete", V(0.05, 0.05, 0.03), V(0.08, 0.74, -1.61), rgb(52, 74, 40))
	regard(p, d, 0.19, 0.9, -1.5, 0.14) d("Tete", V(0.22, 0.07, 0.06), V(0.19, 1, -1.5), OMBRE) -- des paupières lourdes
	d("Avant", V(0.34, 0.34, 0.4), V(0.52, 0.18, -0.46), PEAU) d("Avant", V(0.36, 0.08, 0.1), V(0.52, 0.05, -0.68), rgb(232, 224, 190)) d("Arriere", V(0.34, 0.32, 0.36), V(0.5, 0.17, 0.7), PEAU) p("Queue", V(0.16, 0.14, 0.34), V(0, 0.4, 1), OMBRE)
	return l, { Tete = V(0, 0.6, -0.66), Queue = V(0, 0.4, 0.84), LeftAvant = V(-0.52, 0.36, -0.46), RightAvant = V(0.52, 0.36, -0.46), LeftArriere = V(-0.5, 0.34, 0.7), RightArriere = V(0.5, 0.34, 0.7) }
end

-- Les outils offerts par les rangs, à la ceinture ou sur l'œil.
local CUIR, LAITON = rgb(120, 72, 42), rgb(214, 164, 72)
local function sacoche()
	local l, p = carnet()
	for k = 0, 4 do -- la bandoulière, de l'épaule à la hanche
		p(B, V(0.5, 0.3, 0.1), V(-0.72 + k * 0.4, 0.62 - k * 0.32, -0.76), CUIR, M.Leather, V(0, 0, -38)) p(B, V(0.5, 0.3, 0.1), V(-0.72 + k * 0.4, 0.62 - k * 0.32, 0.74), CUIR, M.Leather, V(0, 0, -38))
	end
	p(BAS, V(0.6, 1, 1.3), V(1.42, -0.2, 0), CUIR, M.Leather) p(BAS, V(0.66, 0.5, 1.38), V(1.43, 0.12, 0), CUIR:Lerp(rgb(26, 24, 25), 0.3), M.Leather) p(BAS, V(0.1, 0.24, 0.3), V(1.8, -0.1, 0), LAITON, M.Metal)
	return l
end
local function haltere()
	local l, p = carnet()
	p(BAS, V(0.16, 0.16, 1.2), V(-1.44, -0.42, 0), rgb(170, 172, 180), M.Metal) p(BAS, V(0.1, 0.5, 0.26), V(-1.3, -0.18, 0), CUIR, M.Leather)
	for _, c in { -1, 1 } do
		p(BAS, V(0.3, 0.96, 0.96), V(-1.44, -0.42, c * 0.5), rgb(44, 44, 52), M.Metal, V(0, 90, 0), Cy) p(BAS, V(0.2, 0.7, 0.7), V(-1.44, -0.42, c * 0.74), rgb(66, 66, 76), M.Metal, V(0, 90, 0), Cy) p(BAS, V(0.24, 0.3, 0.3), V(-1.44, -0.42, c * 0.76), rgb(200, 48, 44), M.Metal, V(0, 90, 0), Cy)
	end
	return l
end
local function baseball()
	local l, p = carnet()
	p(BAS, V(0.76, 0.5, 0.5), V(0.66, -0.2, -0.86), CUIR, M.Leather) p(BAS, V(0.8, 0.8, 0.8), V(0.66, 0.14, -0.92), rgb(240, 236, 224), nil, nil, Bo)
	for _, c in { -1, 1 } do -- les coutures
		for k = -1, 1 do
			p(BAS, V(0.05, 0.17, 0.05), V(0.66 + c * (0.2 - math.abs(k) * 0.06), 0.16 + k * 0.17, -1.29 + math.abs(k) * 0.05), rgb(196, 40, 44), nil, V(0, 0, c * k * 24))
		end
	end
	return l
end
local function oeilTresor() -- un monocle d'or, et sa chaînette
	local l, p = carnet()
	p(T, V(0.12, 0.92, 0.92), V(-0.44, 0.42, -0.94), LAITON, M.Metal, FACE, Cy) p(T, V(0.16, 0.7, 0.7), V(-0.44, 0.42, -0.94), rgb(96, 210, 255), M.Glass, FACE, Cy) p(T, V(0.18, 0.26, 0.26), V(-0.44, 0.42, -0.95), rgb(255, 214, 90), M.Neon, FACE, Cy)
	for k = 0, 3 do
		p(T, V(0.09, 0.22, 0.09), V(-0.9 - k * 0.03, 0.16 - k * 0.2, -0.86 + k * 0.03), LAITON, M.Metal)
	end
	return l
end

-- Les véhicules du convoi, l'avant vers -Z. Même plancher et même volant pour tous : le film de fin et le chauffeur s'y retrouvent.
-- Les pièces « Feu », « Phare », « Pot » et « Lampe » reçoivent leur lumière ou leur fumée du serveur.
local K, NUIT, VITRE = "Caisse", rgb(26, 24, 25), rgb(70, 92, 108)
local function chassis(p, d, couleur, jante, neuf)
	p(K, V(6.6, 0.5, 11.6), V(0, 1.5, 0), couleur:Lerp(NUIT, 0.35), M.Metal) p(K, V(6.2, 0.2, 7.4), V(0, 1.85, 2), rgb(96, 72, 54), M.WoodPlanks)
	if jante then
		for _, z in { -3.6, 3.4 } do
			d(K, V(0.9, 2.6, 2.6), V(2.9, 1.3, z), NUIT, M.Rubber, nil, Cy) d(K, V(1, 1.2, 1.2), V(2.95, 1.3, z), jante, M.Metal, nil, Cy)
		end
	end
	d(K, V(1, 0.8, 0.2), V(2.4, 2.6, -5.9), rgb(255, 236, 190), M.Neon) d(K, V(0.5, 1.2, 0.2), V(3, 2.6, 5.86), rgb(255, 40, 36), M.Neon, nil, nil, "Feu")
	p(K, V(6.8, 0.8, 0.5), V(0, 1.6, -5.95), neuf or rgb(70, 70, 76), M.Metal) p(K, V(6.8, 0.6, 0.6), V(0, 1.6, 5.95), neuf or rgb(70, 70, 76), M.Metal)
	p(K, V(0.2, 0.2, 0.2), V(0, 2.6, -6.1), rgb(255, 236, 190), M.Neon, nil, nil, "Phare") p(K, V(0.9, 0.4, 0.4), V(2.2, 1.1, 6.2), rgb(60, 58, 62), M.Metal, V(0, 90, 0), Cy, "Pot")
	p(K, V(0.14, 1.3, 1.3), V(-1.5, 4.5, -4), NUIT, M.Rubber, V(50, 0, 90), Cy) -- le volant
end
local function cabine(p, d, couleur, toit, matiere)
	p(K, V(6.4, 2.6, 3.8), V(0, 3, -3.9), couleur, matiere or M.Metal) p(K, V(6.4, 0.3, 3), V(0, 6.8, -3.2), toit or couleur, matiere or M.Metal) p(K, V(6.4, 5.4, 0.3), V(0, 4.4, -2), couleur:Lerp(NUIT, 0.35), M.Metal)
	d(K, V(0.3, 2.5, 0.3), V(3, 5.45, -4.45), couleur, matiere or M.Metal) p(K, V(6.2, 2.4, 0.12), V(0, 5.4, -4.5), VITRE, M.Glass, nil, nil, "Vitre") p(K, V(0.12, 2.4, 2.6), V(3.1, 5.4, -3.2), VITRE, M.Glass, nil, nil, "Vitre") -- rien du côté du chauffeur : vitre baissée
end
local function caisse(p, d, couleur, ouvert, matiere, toit)
	d(K, V(0.3, 5.4, 7.8), V(3.15, 4.4, 1.9), couleur, matiere or M.Metal) p(K, V(6.6, 0.3, 7.8), V(0, 7.2, 1.9), toit or couleur, matiere or M.Metal)
	if ouvert then -- portes arrière grandes ouvertes
		d(K, V(0.25, 5.2, 3), V(4.4, 4.4, 6.6), couleur, matiere or M.Metal, V(0, -62, 0))
	else
		d(K, V(3.05, 5.2, 0.25), V(1.55, 4.4, 5.75), couleur:Lerp(NUIT, 0.12), matiere or M.Metal)
	end
end
function C.fourgon(couleur) -- celui d'origine
	return function(ouvert)
		local l, p, d = carnet()
		chassis(p, d, couleur, rgb(150, 150, 156)) cabine(p, d, couleur) caisse(p, d, couleur, ouvert)
		d(K, V(0.36, 0.5, 11.4), V(3.18, 3, 0), rgb(226, 170, 60), M.Metal)
		-- Un vrai vieux fourgon : capot en pente, calandre, passages de roue, rouille, et une galerie mal ficelée.
		local GRIS, ROUILLE, OMBRE = rgb(118, 116, 116), rgb(106, 58, 36), couleur:Lerp(NUIT, 0.25)
		p(K, V(5.9, 0.9, 1.5), V(0, 4.15, -5.05), couleur, M.Metal, V(-24, 0, 0)) p(K, V(5.6, 0.16, 1.2), V(0, 4.62, -5.15), OMBRE, M.Metal, V(-24, 0, 0))
		for k = 0, 3 do
			p(K, V(3.2, 0.14, 0.18), V(0, 2.3 + k * 0.32, -5.9), GRIS, M.Metal)
		end
		d(K, V(1.3, 1.1, 0.12), V(2.4, 2.6, -5.84), GRIS, M.Metal) d(K, V(0.7, 0.26, 0.2), V(2.4, 1.94, -5.9), rgb(222, 132, 44), M.Neon)
		p(K, V(1.7, 0.6, 0.1), V(0, 1.62, -6.24), rgb(222, 214, 190)) p(K, V(1.7, 0.6, 0.1), V(0, 1.62, 6.28), rgb(222, 214, 190))
		for _, z in { -3.6, 3.4 } do -- ailes et moyeux
			d(K, V(0.4, 0.34, 3.3), V(3.3, 2.78, z), OMBRE, M.Metal) d(K, V(0.4, 0.34, 1), V(3.3, 2.4, z - 1.72), OMBRE, M.Metal, V(-52, 0, 0)) d(K, V(0.4, 0.34, 1), V(3.3, 2.4, z + 1.72), OMBRE, M.Metal, V(52, 0, 0))
			d(K, V(1.08, 0.5, 0.5), V(2.96, 1.3, z), ROUILLE, M.CorrodedMetal, nil, Cy)
		end
		d(K, V(0.5, 0.16, 0.16), V(3.45, 4.5, -4.4), NUIT, M.Metal) d(K, V(0.16, 1.1, 0.6), V(3.78, 4.9, -4.4), NUIT, M.Metal) d(K, V(0.14, 0.18, 0.6), V(3.26, 4, -2.5), GRIS, M.Metal)
		p(K, V(0.08, 1, 1.7), V(3.33, 2.4, -0.4), ROUILLE, M.CorrodedMetal) p(K, V(0.08, 0.7, 2.2), V(-3.33, 2.25, 1), ROUILLE, M.CorrodedMetal) p(K, V(0.08, 0.5, 0.9), V(-3.33, 6.6, 4.8), ROUILLE, M.CorrodedMetal)
		d(K, V(0.16, 0.5, 7), V(3, 7.6, 1.9), NUIT, M.Metal) -- la galerie
		for k = 0, 3 do
			p(K, V(6.1, 0.14, 0.14), V(0, 7.75, -1.2 + k * 2.1), NUIT, M.Metal)
		end
		p(K, V(3.6, 0.9, 5), V(-0.9, 8.3, 1.6), rgb(166, 158, 142), M.Fabric, V(0, 4, 0)) p(K, V(3.7, 0.24, 0.3), V(-0.9, 8.76, 0.4), rgb(126, 62, 54), M.Fabric, V(0, 4, 0)) p(K, V(3.7, 0.24, 0.3), V(-0.9, 8.76, 2.8), rgb(126, 62, 54), M.Fabric, V(0, 4, 0)) -- un matelas
		p(K, V(1.5, 1.3, 1.6), V(1.9, 8.5, 0), rgb(150, 108, 66), M.WoodPlanks, V(0, 14, 0)) p(K, V(0.3, 2.4, 0.3), V(1.9, 8.3, 3.2), rgb(120, 76, 44), M.Wood, V(80, 0, 0)) p(K, V(1.2, 0.2, 1.2), V(1.9, 8.8, 3.4), rgb(120, 76, 44), M.Wood, V(80, 0, 0))
		return l
	end
end
local function glacier(ouvert) -- un cornet géant sur le toit, qui a commencé à fondre
	local l, p, d = carnet()
	local CREME, ROSE, MENTHE, GAUFRE, BRUN = rgb(238, 224, 200), rgb(222, 104, 132), rgb(96, 184, 168), rgb(206, 146, 82), rgb(92, 54, 40)
	chassis(p, d, ROSE, CREME) cabine(p, d, CREME, ROSE) caisse(p, d, CREME, ouvert, nil, ROSE)
	d(K, V(0.36, 1.1, 11.4), V(3.18, 2.5, 0), ROSE, M.Metal) d(K, V(0.38, 0.26, 11.4), V(3.18, 3.2, 0), MENTHE, M.Metal)
	for k = 0, 5 do -- l'auvent du guichet, côté droit et côté gauche
		d(K, V(1.3, 0.14, 0.8), V(3.86, 6.3, -0.2 + k * 0.8), k % 2 == 0 and ROSE or CREME, M.Fabric, V(0, 0, -22)) d(K, V(0.1, 0.4, 0.8), V(4.42, 5.94, -0.2 + k * 0.8), k % 2 == 0 and ROSE or CREME, M.Fabric)
	end
	d(K, V(0.3, 1.9, 4.4), V(3.24, 4.9, 1.8), rgb(255, 214, 150), M.Neon) d(K, V(0.9, 0.16, 4.8), V(3.6, 3.86, 1.8), CREME, M.Metal)
	for k = 0, 2 do
		d(K, V(0.2, 0.5, 0.3), V(3.72, 4.18, 0.4 + k * 1.3), GAUFRE) d(K, V(0.42, 0.42, 0.42), V(3.72, 4.6, 0.4 + k * 1.3), ({ ROSE, BRUN, MENTHE })[k + 1], nil, nil, Bo)
	end
	for k = 0, 4 do -- le cornet
		p(K, V(0.62, 0.7 + k * 0.42, 0.7 + k * 0.42), V(0, 7.7 + k * 0.6, 1.9), GAUFRE:Lerp(BRUN, k % 2 * 0.22), M.Fabric, PLAT, Cy)
	end
	p(K, V(3.1, 2.3, 3.1), V(0, 11.2, 1.9), ROSE, nil, nil, Bo) p(K, V(2.7, 2.7, 2.7), V(0, 11.2, 1.9), ROSE, nil, nil, Bo) p(K, V(2.1, 2.1, 2.1), V(0.3, 12.7, 1.9), MENTHE, nil, nil, Bo) p(K, V(0.7, 0.7, 0.7), V(0.5, 13.9, 1.9), rgb(206, 30, 44), nil, nil, Bo)
	for k, h in { 1, 1.7, 0.7, 1.3 } do
		p(K, V(0.44, h, 0.44), V(math.cos(k * 1.6) * 1.24, 10.6 - h / 2, 1.9 + math.sin(k * 1.6) * 1.24), ROSE)
	end
	p(K, V(0.34, 2.6, 0.34), V(-1, 13, 1.4), GAUFRE, nil, V(0, 0, 24), Cy) p(K, V(2, 0.9, 0.2), V(0, 3.5, -5.9), ROSE, M.Metal) p(K, V(1.6, 0.5, 0.24), V(0, 3.5, -5.92), CREME, M.Metal)
	return l
end
local function beignetier(ouvert) -- un beignet croqué debout sur le toit
	local l, p, d = carnet()
	local BRUN, ROSE, PATE, CREME = rgb(110, 66, 46), rgb(236, 112, 164), rgb(216, 152, 84), rgb(244, 230, 206)
	local TONS = { rgb(255, 226, 84), rgb(92, 200, 240), CREME, rgb(140, 220, 110), rgb(150, 92, 222) }
	chassis(p, d, BRUN, ROSE) cabine(p, d, ROSE, BRUN) caisse(p, d, BRUN, ouvert, nil, ROSE)
	for k = 0, 8 do -- le glaçage coule du toit
		local h = 0.7 + k * 7 % 5 * 0.26
		d(K, V(0.4, h, 0.9), V(3.2, 7.1 - h / 2, -1.5 + k * 0.86), ROSE)
		d(K, V(0.1, 0.12, 0.42), V(3.42, 6.8 - k * 3 % 4 * 0.1, -1.5 + k * 0.86), TONS[k % 5 + 1], nil, V(k * 50, 0, 0))
	end
	for k = 0, 12 do -- quinze parts, moins les deux qu'on a mangées
		local a = math.rad(k * 24 + 76)
		local r = V(math.cos(a), math.sin(a), 0)
		p(K, V(1.5, 1.24, 1.5), V(0, 10, 1.9) + r * 1.95, PATE, M.Fabric, V(0, 0, math.deg(a))) p(K, V(1.3, 1.26, 0.3), V(0, 10, 1.1) + r * 1.95, ROSE, nil, V(0, 0, math.deg(a))) p(K, V(1.3, 1.26, 0.3), V(0, 10, 2.7) + r * 1.95, ROSE, nil, V(0, 0, math.deg(a)))
		for n, z in { 0.92, 2.88 } do
			p(K, V(0.16, 0.5, 0.08), V(0, 10, z) + r * (1.6 + (k * 5 + n) % 4 * 0.24), TONS[(k + n) % 5 + 1], nil, V(0, 0, k * 67))
		end
	end
	d(K, V(0.5, 1.2, 0.5), V(1, 7.8, 1.9), rgb(120, 122, 130), M.Metal) d(K, V(0.3, 1.7, 3.4), V(3.26, 4.6, 2.2), rgb(255, 214, 150), M.Neon)
	for k = 0, 2 do -- trois beignets en vitrine
		d(K, V(0.24, 0.9, 0.9), V(3.4, 4.6, 1.1 + k * 1.1), ({ ROSE, PATE, BRUN })[k + 1], nil, nil, Cy) d(K, V(0.26, 0.3, 0.3), V(3.4, 4.6, 1.1 + k * 1.1), rgb(255, 214, 150), nil, nil, Cy)
	end
	p(K, V(0.2, 1.4, 1.4), V(0, 3.6, -5.84), PATE, nil, FACE, Cy) p(K, V(0.22, 1.2, 1.2), V(0, 3.6, -5.86), ROSE, nil, FACE, Cy) p(K, V(0.24, 0.44, 0.44), V(0, 3.6, -5.88), ROSE:Lerp(NUIT, 0.4), nil, FACE, Cy)
	return l
end
local function bolide() -- bas, large, sans toit : le butin voyage au vent
	local l, p, d = carnet()
	local NOIR, GRIS, CYAN, ROSE = rgb(24, 22, 34), rgb(52, 48, 70), rgb(60, 236, 255), rgb(255, 60, 190)
	chassis(p, d, NOIR, CYAN, GRIS)
	p(K, V(6.4, 1.3, 3.4), V(0, 2.4, -4.1), NOIR, M.Metal) p(K, V(6, 0.6, 2.4), V(0, 3.2, -4.3), NOIR, M.Metal, V(-9, 0, 0)) p(K, V(1.6, 0.7, 1.8), V(0, 3.5, -4.6), GRIS, M.Metal) p(K, V(1.3, 0.4, 0.1), V(0, 3.56, -5.52), ROSE, M.Neon)
	d(K, V(0.4, 1.9, 9.6), V(3.2, 2.8, 0.9), NOIR, M.Metal) d(K, V(0.9, 1, 3), V(3.4, 2.4, 3.4), GRIS, M.Metal) d(K, V(0.9, 1, 2.8), V(3.4, 2.4, -3.6), GRIS, M.Metal) p(K, V(6, 2.1, 0.4), V(0, 2.9, -1.9), GRIS, M.Metal)
	p(K, V(5.8, 1.7, 0.12), V(0, 4.2, -3.9), VITRE, M.Glass, V(34, 0, 0), nil, "Vitre") d(K, V(0.24, 2.1, 0.24), V(2.9, 4.2, -3.9), NOIR, M.Metal, V(34, 0, 0)) d(K, V(0.5, 2.6, 0.5), V(2.6, 4.4, -1.7), NOIR, M.Metal) p(K, V(5.7, 0.4, 0.6), V(0, 5.7, -1.7), NOIR, M.Metal) -- l'arceau
	d(K, V(0.08, 0.16, 9.4), V(3.44, 3.56, 0.9), CYAN, M.Neon) d(K, V(0.08, 0.16, 9.4), V(3.88, 2, 0.6), ROSE, M.Neon) p(K, V(5.4, 0.14, 0.1), V(0, 5.7, -2.02), CYAN, M.Neon) p(K, V(6.6, 0.12, 0.1), V(0, 1.2, -6.22), ROSE, M.Neon)
	d(K, V(1.7, 0.16, 0.12), V(2.3, 3.06, -5.86), CYAN, M.Neon, V(0, 0, 14)) d(K, V(0.12, 0.1, 2.2), V(1.5, 3.62, -4.3), CYAN, M.Neon, V(-9, 0, 0))
	d(K, V(0.3, 1.7, 0.9), V(2.6, 4.4, 5.1), GRIS, M.Metal, V(-14, 0, 0)) p(K, V(7.2, 0.26, 1.5), V(0, 5.3, 5.3), NOIR, M.Metal, V(8, 0, 0)) p(K, V(7.2, 0.1, 0.1), V(0, 5.4, 6.05), ROSE, M.Neon) d(K, V(0.2, 1, 1.7), V(3.6, 5.2, 5.3), GRIS, M.Metal)
	d(K, V(0.9, 0.7, 0.7), V(1.4, 1.2, 6.2), GRIS, M.Metal, V(0, 90, 0), Cy) d(K, V(0.4, 0.44, 0.44), V(1.4, 1.2, 6.5), CYAN, M.Neon, V(0, 90, 0), Cy) p(K, V(5.6, 0.1, 9), V(0, 1.18, 0), ROSE, M.Neon, nil, nil, "Lampe")
	return l
end
local function camionOr(ouvert) -- tout en or, et des diamants là où il restait de la place
	local l, p, d = carnet()
	local SOMBRE, ROUGE, PIERRE = rgb(176, 116, 24), rgb(150, 24, 40), rgb(150, 226, 255)
	chassis(p, d, SOMBRE, OR, OR) cabine(p, d, OR, SOMBRE) caisse(p, d, OR, ouvert, nil, SOMBRE)
	d(K, V(0.36, 0.5, 11.4), V(3.18, 3, 0), ROUGE, M.Metal) d(K, V(0.4, 0.16, 11.4), V(3.18, 3.34, 0), rgb(255, 232, 150), M.Metal) d(K, V(0.4, 0.16, 11.4), V(3.18, 2.66, 0), rgb(255, 232, 150), M.Metal) d(K, V(0.5, 0.24, 7.8), V(3.2, 7, 1.9), rgb(255, 232, 150), M.Metal)
	for k = 0, 6 do -- la calandre, puis la couronne du toit
		p(K, V(0.3, 1.5, 0.2), V(k * 0.6 - 1.8, 3.1, -5.9), k % 2 == 0 and rgb(255, 232, 150) or SOMBRE, M.Metal)
	end
	p(K, V(1.3, 3.6, 3.6), V(0, 8, 1.9), OR, M.Metal, PLAT, Cy) p(K, V(0.3, 3.9, 3.9), V(0, 7.5, 1.9), rgb(255, 232, 150), M.Metal, PLAT, Cy) p(K, V(0.6, 3.1, 3.1), V(0, 8.5, 1.9), ROUGE, M.Fabric, PLAT, Cy)
	for k = 0, 7 do
		local a = k * math.pi / 4
		local r = V(math.sin(a), 0, math.cos(a)) * 1.7
		p(K, V(0.8, 1.2, 0.24), V(0, 9, 1.9) + r, OR, M.Metal, V(0, math.deg(a), 0)) p(K, V(0.44, 0.44, 0.44), V(0, 9.8, 1.9) + r, k % 2 == 0 and PIERRE or rgb(255, 70, 90), M.Glass, V(45, math.deg(a), 45))
	end
	for k = 0, 2 do -- les losanges des flancs
		d(K, V(0.12, 1, 1), V(3.36, 5.2, -0.4 + k * 2.3), PIERRE, M.Glass, V(45, 0, 0)) d(K, V(0.1, 1.4, 1.4), V(3.32, 5.2, -0.4 + k * 2.3), rgb(255, 232, 150), M.Metal, V(45, 0, 0))
	end
	p(K, V(0.5, 1.2, 0.5), V(0, 4.9, -5.4), OR, M.Metal) d(K, V(0.34, 0.5, 0.2), V(0.3, 5.7, -5.4), OR, M.Metal, V(0, 0, -20)) p(K, V(0.8, 0.6, 0.6), V(0, 5.4, -5.4), OR, M.Metal) -- la figurine du capot : un raton
	return l
end
local function traineau() -- un traîneau « emprunté » ; à la proue, un renne en bois qui n'a pas l'air d'accord
	local l, p, d = carnet()
	local ROUGE, SOMBRE, BOISE, BRUN, NEIGE = rgb(186, 28, 36), rgb(128, 16, 26), rgb(140, 92, 54), rgb(112, 70, 42), rgb(244, 246, 250)
	chassis(p, d, SOMBRE, nil, BOISE)
	d(K, V(0.5, 0.4, 13), V(2.9, 0.3, 0.2), OR, M.Metal) d(K, V(0.5, 0.4, 1.8), V(2.9, 0.9, -6.9), OR, M.Metal, V(48, 0, 0)) d(K, V(0.5, 1.5, 0.4), V(2.9, 2.1, -7.6), OR, M.Metal) d(K, V(0.5, 0.4, 1), V(2.9, 2.9, -7.2), OR, M.Metal, V(-30, 0, 0)) -- les patins
	for _, z in { -3.6, 0, 3.6 } do
		d(K, V(0.4, 1.2, 0.4), V(2.9, 0.9, z), OR, M.Metal)
	end
	d(K, V(0.4, 2.2, 10.6), V(3.2, 2.9, 0.3), ROUGE, M.Wood) d(K, V(0.6, 0.34, 10.8), V(3.2, 4.1, 0.3), OR, M.Metal) d(K, V(0.7, 0.3, 10.4), V(3.2, 4.36, 0.3), NEIGE, M.Carpet) p(K, V(6.4, 2.6, 0.5), V(0, 3.1, -5.3), ROUGE, M.Wood, V(12, 0, 0)) p(K, V(6.6, 0.34, 0.7), V(0, 4.5, -5.1), OR, M.Metal)
	p(K, V(6, 2.4, 0.4), V(0, 3.1, -1.9), SOMBRE, M.Wood) p(K, V(2.6, 0.7, 1.8), V(-1.5, 2.4, -2.9), rgb(96, 24, 40), M.Fabric) p(K, V(6.2, 0.3, 0.6), V(0, 4.4, -1.9), OR, M.Metal)
	d(K, V(0.4, 3, 1.4), V(3.2, 4.6, 5), ROUGE, M.Wood) d(K, V(0.5, 0.6, 1.6), V(3.2, 6.2, 5), OR, M.Metal)
	for k = 0, 3 do -- une guirlande sur chaque bord
		d(K, V(0.34, 0.34, 0.34), V(3.56, 3.6 - k % 2 * 0.3, -3.6 + k * 2.4), ({ rgb(255, 210, 80), rgb(80, 200, 110), rgb(90, 170, 255) })[k % 3 + 1], M.Neon, nil, Bo)
	end
	d(K, V(0.14, 1.2, 0.14), V(2.9, 5, -4.8), OR, M.Metal) d(K, V(0.6, 0.7, 0.6), V(2.9, 5.8, -4.8), rgb(255, 206, 110), M.Neon) d(K, V(0.8, 0.2, 0.8), V(2.9, 6.24, -4.8), OR, M.Metal)
	p(K, V(1, 2.2, 1), V(0, 4.3, -6.5), BRUN, M.Wood, V(-24, 0, 0)) p(K, V(1.1, 1.1, 1.5), V(0, 5.7, -7.2), BRUN, M.Wood) p(K, V(0.8, 0.7, 0.8), V(0, 5.5, -8.2), BRUN:Lerp(NEIGE, 0.25), M.Wood) p(K, V(0.5, 0.5, 0.5), V(0, 5.7, -8.7), rgb(255, 40, 44), M.Neon, nil, Bo)
	d(K, V(0.1, 0.34, 0.3), V(0.57, 5.9, -7.6), NEIGE) d(K, V(0.12, 0.18, 0.14), V(0.58, 5.86, -7.68), NUIT) d(K, V(0.5, 0.14, 0.14), V(0.6, 6.16, -7.6), NUIT, nil, V(0, 0, 0)) d(K, V(0.2, 1.4, 0.2), V(0.7, 6.8, -7), BOISE, M.Wood, V(0, 0, -28)) d(K, V(0.18, 0.9, 0.18), V(1.24, 7.5, -7), BOISE, M.Wood, V(0, 0, 14)) d(K, V(0.7, 0.18, 0.18), V(1.3, 7, -7), BOISE, M.Wood, V(0, 0, 20))
	return l
end
local function requin(ouvert) -- la gueule à l'avant, l'aileron sur le toit, la queue derrière
	local l, p, d = carnet()
	local PEAU, DOS, VENTRE, GENCIVE = rgb(92, 116, 138), rgb(64, 84, 106), rgb(222, 226, 228), rgb(156, 40, 52)
	chassis(p, d, DOS, rgb(150, 150, 156)) cabine(p, d, PEAU, DOS) caisse(p, d, PEAU, ouvert, nil, DOS)
	d(K, V(0.36, 1.4, 11.4), V(3.18, 2.4, 0), VENTRE, M.Metal) p(K, V(6.5, 0.9, 1.8), V(0, 4.5, -6.3), PEAU, M.Metal) p(K, V(5.4, 0.8, 1), V(0, 4.55, -7.6), PEAU, M.Metal) p(K, V(3.4, 0.6, 0.7), V(0, 4.6, -8.3), PEAU, M.Metal) p(K, V(6.3, 0.3, 3), V(0, 5.05, -6.2), DOS, M.Metal) -- le museau
	p(K, V(6, 1.9, 0.2), V(0, 3.2, -5.95), rgb(60, 12, 20)) p(K, V(6.5, 0.5, 1.6), V(0, 1.9, -6.5), VENTRE, M.Metal) p(K, V(6, 0.24, 1.4), V(0, 2.24, -6.5), GENCIVE) p(K, V(6, 0.24, 2), V(0, 3.98, -6.6), GENCIVE)
	for k = -3, 3 do -- deux rangées de dents
		p(K, V(0.6, 0.6, 0.2), V(k * 0.82, 3.74, -7.5 + math.abs(k) * 0.12), rgb(250, 248, 238), nil, COIN) p(K, V(0.5, 0.5, 0.2), V(k * 0.82 + 0.1, 2.44, -7.1), rgb(250, 248, 238), nil, COIN)
	end
	for _, z in { -6.9, -6.3 } do
		d(K, V(0.2, 0.5, 0.5), V(2.95, 3.74, z), rgb(250, 248, 238), nil, V(45, 0, 0))
	end
	d(K, V(0.2, 0.9, 0.9), V(3.24, 5.2, -5.6), VENTRE, nil, nil, Cy) d(K, V(0.24, 0.5, 0.5), V(3.26, 5.2, -5.7), NUIT, nil, nil, Cy) d(K, V(0.3, 0.24, 1.3), V(3.26, 5.7, -5.6), DOS, nil, V(-14, 0, 0))
	for k = 0, 2 do -- les ouïes
		d(K, V(0.12, 1.6, 0.18), V(3.36, 5, -0.9 + k * 0.6), DOS:Lerp(NUIT, 0.4), nil, V(16, 0, 0))
	end
	for k = 0, 4 do -- l'aileron, en marches, couché vers l'arrière
		p(K, V(0.5, 0.8, 3.2 - k * 0.6), V(0, 7.6 + k * 0.74, 1.2 + k * 0.42), k == 4 and DOS:Lerp(NUIT, 0.2) or DOS, M.Metal)
		p(K, V(0.44, 0.7, 1.3 - k * 0.1), V(0, 7.7 + k * 0.62, 5.2 + k * 0.46), PEAU, M.Metal)
	end
	d(K, V(2.4, 0.3, 1.8), V(4.2, 3, -1.4), DOS, M.Metal, V(0, 26, -20)) d(K, V(1.1, 0.3, 1.1), V(5.5, 2.5, -0.7), DOS, M.Metal, V(0, 26, -20))
	return l
end
local function ratonMobile(ouvert) -- le visage à l'avant, les oreilles sur le toit, la queue qui dépasse
	local l, p, d = carnet()
	local POIL, CLAIR, NOIR, MASQUE = rgb(128, 120, 140), rgb(232, 228, 238), rgb(26, 23, 32), rgb(44, 38, 54)
	chassis(p, d, NOIR, CLAIR, MASQUE) cabine(p, d, POIL, NOIR, M.Carpet) caisse(p, d, POIL, ouvert, M.Carpet, NOIR)
	d(K, V(0.36, 0.9, 11.4), V(3.18, 2.4, 0), CLAIR, M.Carpet) p(K, V(6.5, 1.3, 0.3), V(0, 3.6, -5.9), MASQUE) d(K, V(1.6, 0.5, 0.36), V(1.7, 4.5, -5.86), CLAIR, nil, V(0, 0, -10))
	d(K, V(1.1, 0.9, 0.2), V(1.7, 3.62, -6.06), rgb(255, 255, 255)) d(K, V(0.46, 0.6, 0.16), V(1.56, 3.6, -6.18), NOIR) d(K, V(0.16, 0.18, 0.08), V(1.66, 3.76, -6.28), rgb(255, 255, 255)) p(K, V(2, 1.3, 1.1), V(0, 2.7, -6.4), CLAIR, M.Carpet) p(K, V(0.8, 0.5, 0.4), V(0, 3.2, -7), NOIR) p(K, V(0.9, 0.12, 0.1), V(0, 2.4, -6.98), NOIR)
	for k = -1, 1 do
		d(K, V(1.7, 0.08, 0.08), V(1.8, 2.7 + k * 0.24, -6.7), NOIR, nil, V(0, 14, k * 8))
	end
	d(K, V(1.7, 1.4, 0.7), V(2.2, 7.6, -3.2), POIL, M.Carpet, V(0, 0, -8)) d(K, V(1.1, 0.7, 0.6), V(2.3, 8.5, -3.2), POIL, M.Carpet, V(0, 0, -8)) d(K, V(0.9, 1, 0.2), V(2.2, 7.7, -3.58), CLAIR, M.Carpet, V(0, 0, -8))
	for k = 0, 5 do -- la queue part du toit et retombe derrière
		p(K, V(1.9 - math.abs(k - 2) * 0.16, 1.5, 1.5), V(0, 8.1 + math.sin(k * 0.62 + 0.3) * 1.6, 4.4 + k * 1.06), k % 2 == 0 and POIL or NOIR, M.Carpet, V(-math.deg(math.cos(k * 0.62 + 0.3)) * 0.7, 0, 0))
	end
	for k = 0, 3 do -- des bandes de poil en bataille sous le toit
		d(K, V(0.44, 0.7 + k % 2 * 0.4, 1.7), V(3.16, 6.8 - k % 2 * 0.2, -0.9 + k * 1.86), NOIR, M.Carpet)
	end
	return l
end

-- Motifs des sacs, dans l'unité du sac (1,1 de large, 1,2 de haut, 1 de profondeur) : { taille, place, couleur, matière, forme, rotation }. Le dos du sac est vers +Z.
local function jute() -- un ballot rond, serré par une corde, avec deux bretelles de cuir
	local CORDE, TOILE, OURLET = rgb(104, 62, 34), rgb(190, 158, 108), rgb(212, 184, 136)
	local l = {
		{ V(1.24, 0.78, 1.12), V(0, -0.16, 0), TOILE, M.Fabric }, { V(0.92, 0.2, 0.84), V(0, 0.66, 0), TOILE, M.Fabric }, { V(0.62, 0.16, 0.56), V(0, 0.8, 0), TOILE, M.Fabric },
		{ V(0.68, 0.11, 0.62), V(0, 0.9, 0), CORDE, M.Fabric }, { V(0.84, 0.16, 0.74), V(0, 1.02, 0), OURLET, M.Fabric }, { V(0.16, 0.12, 0.12), V(0.1, 0.9, 0.34), CORDE, M.Fabric, nil, V(0, 0, 20) },
		-- la feuille, imprimée en brun : cinq pointes et une tige
		{ V(0.26, 0.26, 0.02), V(0, -0.1, 0.565), CORDE, nil, nil, V(0, 0, 45) }, { V(0.2, 0.2, 0.02), V(0, 0.1, 0.566), CORDE, nil, nil, V(0, 0, 45) }, { V(0.3, 0.12, 0.02), V(-0.18, 0.02, 0.567), CORDE, nil, nil, V(0, 0, -30) }, { V(0.3, 0.12, 0.02), V(0.18, 0.02, 0.567), CORDE, nil, nil, V(0, 0, 30) },
		{ V(0.28, 0.1, 0.02), V(-0.15, -0.18, 0.568), CORDE, nil, nil, V(0, 0, 14) }, { V(0.28, 0.1, 0.02), V(0.15, -0.18, 0.568), CORDE, nil, nil, V(0, 0, -14) }, { V(0.05, 0.3, 0.02), V(0, -0.36, 0.569), CORDE },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { V(0.12, 0.7, 0.14), V(s * 0.62, 0.3, -0.3), CORDE, M.Leather, nil, V(0, 0, s * 12) })
		table.insert(l, { V(0.12, 0.7, 0.14), V(s * 0.64, -0.34, -0.3), CORDE, M.Leather, nil, V(0, 0, s * -10) })
	end
	return l
end
local function paquetage() -- le vieux sac de survie : toile et cuir, couverture roulée dessus, corde, gourde et casserole
	local TOILE, CUIR, LAITON, LAINE, CORDE = rgb(78, 74, 50), rgb(92, 58, 36), rgb(160, 126, 66), rgb(104, 40, 38), rgb(172, 140, 94)
	local ROULE = V(0, 0, 0)
	local l = {
		{ V(1.2, 0.5, 1.04), V(0, 0.46, 0.02), TOILE:Lerp(rgb(20, 20, 18), 0.25), M.Fabric }, { V(1.08, 0.12, 0.94), V(0, 0.72, 0), CUIR, M.Leather }, { V(0.84, 0.5, 0.26), V(0, -0.28, 0.6), TOILE, M.Fabric }, { V(0.9, 0.17, 0.3), V(0, 0, 0.6), CUIR, M.Leather },
		{ V(1.62, 0.44, 0.44), V(0, 1, -0.06), LAINE, M.Fabric, Cy, ROULE }, { V(1.64, 0.2, 0.2), V(0, 1, -0.06), rgb(58, 22, 24), M.Fabric, Cy, ROULE }, { V(0.1, 1.24, 0.04), V(0.52, 0, 0.53), CUIR, M.Leather }, { V(0.1, 1.24, 0.04), V(-0.52, 0, 0.53), CUIR, M.Leather },
		{ V(0.12, 0.6, 0.6), V(0.66, 0.02, 0.1), CORDE, M.Fabric, Cy, ROULE }, { V(0.16, 0.34, 0.34), V(0.66, 0.02, 0.1), TOILE, M.Fabric, Cy, ROULE }, { V(0.12, 0.3, 0.12), V(0.7, 0.24, 0.1), CORDE, M.Fabric },
		{ V(0.22, 0.56, 0.56), V(-0.68, -0.14, 0.1), rgb(70, 78, 72), M.Metal, Cy, ROULE }, { V(0.24, 0.14, 0.58), V(-0.68, -0.14, 0.1), CUIR, M.Leather }, { V(0.16, 0.16, 0.16), V(-0.68, 0.22, 0.1), LAITON, M.Metal },
		{ V(0.1, 0.5, 0.5), V(0.1, -0.62, 0.62), rgb(58, 60, 66), M.Metal, Cy, V(0, 90, 0) }, { V(0.08, 0.36, 0.05), V(0.1, -0.3, 0.76), rgb(58, 60, 66), M.Metal }, { V(0.3, 0.22, 0.03), V(-0.2, 0.42, 0.55), rgb(126, 108, 70), M.Fabric, nil, V(0, 0, 8) },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { V(0.12, 0.52, 0.52), V(s * 0.46, 1, -0.06), CUIR, M.Leather, Cy, ROULE }) -- les sangles de la couverture
		table.insert(l, { V(0.12, 0.4, 0.05), V(s * 0.24, 0.06, 0.76), CUIR, M.Leather })
		table.insert(l, { V(0.18, 0.14, 0.05), V(s * 0.24, -0.1, 0.78), LAITON, M.Metal })
		table.insert(l, { V(0.13, 0.1, 0.05), V(s * 0.52, 0.2, 0.56), LAITON, M.Metal })
		table.insert(l, { V(0.13, 1.1, 0.2), V(s * 0.6, 0.06, -0.38), CUIR, M.Leather, nil, V(0, 0, s * 5) })
	end
	return l
end
local function caisse() -- un casier à bouteilles bleu, vide et ajouré
	local BORD, FOND = rgb(52, 124, 216), rgb(16, 42, 86)
	local l = { { V(1.02, 0.02, 0.92), V(0, 0.605, 0), FOND } }
	for _, s in { -1, 1 } do
		table.insert(l, { V(1.26, 0.14, 0.1), V(0, 0.62, s * 0.55), BORD })
		table.insert(l, { V(0.1, 0.14, 1.2), V(s * 0.6, 0.62, 0), BORD })
		table.insert(l, { V(1.24, 0.12, 0.08), V(0, -0.56, s * 0.54), BORD })
		table.insert(l, { V(0.08, 0.12, 1.16), V(s * 0.59, -0.56, 0), BORD })
		for _, z in { -1, 1 } do
			table.insert(l, { V(0.12, 1.2, 0.12), V(s * 0.57, 0, z * 0.52), BORD })
		end
		table.insert(l, { V(0.03, 0.14, 0.4), V(s * 0.555, 0.38, 0), FOND }) -- la poignée
		for x = -2, 2 do -- les trous, au dos et sur les flancs
			for y = 0, 2 do
				table.insert(l, { V(0.02, 0.13, 0.11), V(s * 0.555, -0.38 + y * 0.22, x * 0.18), FOND })
				if s > 0 then
					table.insert(l, { V(0.12, 0.13, 0.02), V(x * 0.19, -0.38 + y * 0.22, 0.505), FOND })
				end
			end
		end
	end
	table.insert(l, { V(0.42, 0.14, 0.03), V(0, 0.38, 0.505), FOND })
	return l
end
local function raye() -- un sac à dos à rayures, les flancs noirs, une boucle de cuir
	local NOIR, BLANC, CUIR = rgb(26, 26, 30), rgb(232, 230, 224), rgb(134, 78, 44)
	local l = {
		{ V(1.16, 1.1, 0.86), V(0, -0.06, -0.06), NOIR, M.Fabric }, { V(0.98, 0.24, 0.9), V(0, 0.68, 0), BLANC, M.Fabric }, { V(0.7, 0.12, 0.7), V(0, 0.84, 0), NOIR, M.Fabric },
		{ V(0.86, 0.52, 0.2), V(0, -0.3, 0.58), BLANC, M.Fabric }, { V(0.8, 0.05, 0.03), V(0, -0.06, 0.69), CUIR, M.Leather }, { V(0.18, 0.24, 0.05), V(0, 0.16, 0.54), CUIR, M.Leather }, { V(0.36, 0.09, 0.12), V(0, 1.04, 0), NOIR, M.Fabric },
	}
	for k = -2, 2 do -- les rayures : le dos, la poche, le rabat
		table.insert(l, { V(0.11, 1.18, 0.02), V(k * 0.22, 0, 0.502), NOIR, M.Fabric })
		table.insert(l, { V(0.1, 0.245, 0.92), V(k * 0.2, 0.68, 0), NOIR, M.Fabric })
		if math.abs(k) < 2 then
			table.insert(l, { V(0.11, 0.525, 0.02), V(k * 0.22, -0.3, 0.682), NOIR, M.Fabric })
		end
	end
	for _, s in { -1, 1 } do
		table.insert(l, { V(0.09, 0.2, 0.12), V(s * 0.16, 0.96, 0), NOIR, M.Fabric })
		table.insert(l, { V(0.13, 1.1, 0.2), V(s * 0.62, 0.06, -0.36), rgb(44, 44, 50), M.Fabric, nil, V(0, 0, s * 5) })
	end
	return l
end
local function poubelle() -- un vrai sac-poubelle : plein de bosses, noué, percé d'un côté
	local NOIR, REFLET, LIEN = rgb(34, 30, 42), rgb(66, 62, 78), rgb(206, 56, 48)
	local l = {
		{ V(1.24, 0.7, 1.1), V(0, -0.2, 0.02), NOIR }, { V(0.9, 0.24, 0.8), V(0, 0.68, 0), NOIR }, { V(0.5, 0.2, 0.46), V(0, 0.86, 0), NOIR }, { V(0.56, 0.1, 0.52), V(0, 0.96, 0), LIEN },
		{ V(0.2, 0.44, 0.34), V(-0.2, 1.16, 0), NOIR, nil, nil, V(0, 20, 28) }, { V(0.2, 0.44, 0.34), V(0.2, 1.16, 0), NOIR, nil, nil, V(0, -20, -28) }, -- les deux oreilles du nœud
		{ V(0.44, 0.5, 0.2), V(-0.28, -0.1, 0.54), NOIR, nil, nil, V(8, 0, 12) }, { V(0.5, 0.4, 0.2), V(0.3, 0.2, 0.5), NOIR, nil, nil, V(-10, 0, -14) }, { V(0.5, 0.3, 0.2), V(0.16, -0.46, 0.52), NOIR, nil, nil, V(12, 0, 6) },
		{ V(0.05, 0.5, 0.03), V(-0.36, 0.14, 0.62), REFLET, nil, nil, V(0, 0, 14) }, { V(0.05, 0.34, 0.03), V(0.36, 0.3, 0.61), REFLET, nil, nil, V(0, 0, -18) }, { V(0.05, 0.3, 0.03), V(0.02, -0.3, 0.63), REFLET, nil, nil, V(0, 0, 40) },
		{ V(0.1, 0.34, 0.3), V(0.6, -0.16, 0.16), rgb(228, 196, 70), nil, nil, V(0, 0, 24) }, { V(0.1, 0.4, 0.12), V(0.7, -0.34, 0.06), rgb(240, 214, 96), nil, nil, V(16, 0, 34) }, { V(0.1, 0.4, 0.12), V(0.7, -0.34, 0.28), rgb(240, 214, 96), nil, nil, V(-16, 0, 34) }, -- une peau de banane dépasse
		{ V(0.1, 0.34, 0.3), V(-0.62, 0.1, -0.1), rgb(196, 190, 180), M.Metal },
	}
	return l
end
local function velours() -- la bourse violette : godets de velours, cordon doré, une grosse pièce brodée
	local VIOLET, SOMBRE, CORDON = rgb(112, 48, 176), rgb(74, 28, 124), rgb(226, 176, 76)
	local l = {
		{ V(1.26, 0.74, 1.14), V(0, -0.18, 0), VIOLET, M.Fabric }, { V(0.92, 0.22, 0.82), V(0, 0.66, 0), VIOLET, M.Fabric }, { V(0.62, 0.12, 0.6), V(0, 0.82, 0), CORDON, M.Fabric }, { V(0.96, 0.26, 0.88), V(0, 1, 0), VIOLET, M.Fabric }, { V(0.7, 0.04, 0.62), V(0, 1.13, 0), SOMBRE, M.Fabric },
		{ V(0.05, 0.62, 0.62), V(0, -0.12, 0.6), CORDON, M.Metal, Cy, V(0, 90, 0) }, { V(0.05, 0.46, 0.46), V(0, -0.12, 0.63), rgb(180, 130, 46), M.Metal, Cy, V(0, 90, 0) }, { V(0.1, 0.26, 0.03), V(0, -0.12, 0.66), CORDON, M.Metal },
		{ V(0.09, 0.6, 0.09), V(-0.3, 0.52, 0.5), CORDON, M.Fabric, nil, V(0, 0, 14) }, { V(0.09, 0.5, 0.09), V(0.34, 0.56, 0.5), CORDON, M.Fabric, nil, V(0, 0, -18) }, { V(0.2, 0.24, 0.2), V(-0.38, 0.16, 0.6), CORDON, M.Fabric }, { V(0.2, 0.24, 0.2), V(0.44, 0.26, 0.56), CORDON, M.Fabric },
	}
	for k = -2, 2 do -- les godets
		table.insert(l, { V(0.07, 1, 0.04), V(k * 0.24, 0.04, 0.545), SOMBRE, M.Fabric, nil, V(0, 0, k * 3) })
		table.insert(l, { V(0.1, 0.3, 0.92), V(k * 0.2, 1, 0), SOMBRE, M.Fabric })
	end
	return l
end
local function lingots() -- la caisse de la banque : tôle dorée, coins rivetés, roue de coffre et trois lingots de trop
	local OR_, OMBRE, FER = rgb(240, 184, 60), rgb(158, 104, 28), rgb(74, 66, 62)
	local l = {
		{ V(1.24, 0.16, 1.14), V(0, 0.6, 0), OMBRE, M.Metal }, { V(1.24, 0.16, 1.14), V(0, -0.56, 0), OMBRE, M.Metal }, { V(0.92, 0.84, 0.06), V(0, 0.02, 0.53), rgb(214, 156, 46), M.Metal },
		{ V(0.1, 0.56, 0.56), V(0, 0.02, 0.6), FER, M.Metal, Cy, V(0, 90, 0) }, { V(0.7, 0.08, 0.06), V(0, 0.02, 0.68), OR_, M.Metal }, { V(0.08, 0.7, 0.06), V(0, 0.02, 0.68), OR_, M.Metal }, { V(0.1, 0.2, 0.2), V(0, 0.02, 0.7), OMBRE, M.Metal, Cy, V(0, 90, 0) },
		{ V(0.62, 0.2, 0.28), V(-0.24, 0.76, 0.18), OR_, M.Metal, nil, V(0, 8, 0) }, { V(0.62, 0.2, 0.28), V(0.26, 0.76, -0.16), OR_, M.Metal, nil, V(0, -12, 0) }, { V(0.62, 0.2, 0.28), V(0, 0.95, 0.02), rgb(255, 208, 92), M.Metal, nil, V(0, 24, 4) },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { V(0.13, 1.1, 0.2), V(s * 0.6, 0.06, -0.38), rgb(92, 58, 36), M.Leather, nil, V(0, 0, s * 4) })
		for _, y in { -0.56, 0.6 } do
			table.insert(l, { V(0.16, 0.16, 0.12), V(s * 0.52, y, 0.58), FER, M.Metal })
		end
	end
	return l
end
local function fleurs() -- un sac à dos bleu semé de fleurs, sangles violettes, poche à boucle
	local BLEU, VIOLET, CUIR, FEUILLE = rgb(44, 104, 142), rgb(112, 60, 150), rgb(132, 74, 44), rgb(76, 150, 74)
	local l = {
		{ V(1, 0.24, 0.9), V(0, 0.68, 0), BLEU, M.Fabric }, { V(0.7, 0.14, 0.66), V(0, 0.86, 0), BLEU, M.Fabric }, { V(1.16, 0.4, 0.2), V(0, 0.44, 0.48), BLEU:Lerp(rgb(255, 255, 255), 0.1), M.Fabric },
		{ V(0.8, 0.5, 0.26), V(0, -0.3, 0.6), BLEU:Lerp(rgb(255, 255, 255), 0.1), M.Fabric }, { V(0.17, 0.52, 0.05), V(0, 0.16, 0.6), CUIR, M.Leather }, { V(0.24, 0.18, 0.05), V(0, 0, 0.63), rgb(190, 160, 90), M.Metal },
		{ V(0.34, 0.09, 0.12), V(0, 1.06, 0), VIOLET, M.Fabric },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { V(0.09, 0.2, 0.12), V(s * 0.16, 0.98, 0), VIOLET, M.Fabric })
		table.insert(l, { V(0.13, 1.1, 0.2), V(s * 0.6, 0.06, -0.36), VIOLET, M.Fabric, nil, V(0, 0, s * 5) })
	end
	-- { x, y, taille, flanc } : cinq pétales, un cœur, une feuille ; au dos, sur la poche et sur chaque flanc.
	local TONS = { rgb(226, 62, 74), rgb(255, 178, 52), rgb(236, 112, 170), rgb(240, 236, 224) }
	for k, q in { { -0.36, 0.42, 0.9, nil, 0.59 }, { 0.34, 0.46, 1, nil, 0.59 }, { -0.42, 0.04, 0.8, nil, 0.51 }, { 0.43, 0.06, 0.8, nil, 0.51 }, { -0.2, -0.3, 1.1, nil, 0.74 }, { 0.2, -0.24, 0.9, nil, 0.74 }, { -0.48, -0.42, 0.7, nil, 0.51 }, { 0.49, -0.42, 0.8, nil, 0.51 },
		{ 0.16, 0.3, 1.1, 1 }, { 0, -0.22, 1, 1 }, { 0.28, -0.4, 0.8, 1 }, { 0.16, 0.3, 1.1, -1 }, { 0, -0.22, 1, -1 }, { 0.28, -0.4, 0.8, -1 } } do
		local flanc, g = q[4], q[3]
		local function coller(x, y, c, couleur, tour, relief)
			table.insert(l, { flanc and V(0.02 + relief, c, c) or V(c, c, 0.02 + relief), flanc and V(flanc * 0.555, q[2] + y, q[1] + x) or V(q[1] + x, q[2] + y, q[5]), couleur, M.Fabric, nil, flanc and V(tour, 0, 0) or V(0, 0, tour) })
		end
		coller(-0.13 * g, -0.11 * g, 0.1 * g, FEUILLE, 45, 0)
		for n = 0, 3 do
			coller(math.cos(n * 1.571) * 0.085 * g, math.sin(n * 1.571) * 0.085 * g, 0.12 * g, TONS[k % 4 + 1], 0, 0.01)
		end
		coller(0, 0, 0.09 * g, k % 4 == 1 and TONS[1] or TONS[2], 45, 0.03)
	end
	return l
end

C.Onglets = { { "skins", "Skins" }, { "chapeaux", "Chapeaux" }, { "accessoires", "Accessoires" }, { "sacs", "Sacs" }, { "compagnons", "Compagnons" }, { "vehicules", "Véhicules" }, { "trainees", "Traînées" }, { "effets", "Effets, titres" }, { "emotes", "Emotes" }, { "animations", "Démarches" }, { "chasseur", "Chasseur" }, { "pratique", "Pratique" }, { "robux", "Robux" } }

-- slot : une seule chose équipée par emplacement. passe : offert à ceux qui ont ce Game Pass, invendable en pièces. rang : offert à ce rang.
-- reserve : gardé pour une prochaine nouveauté. Ni montré ni vendu, sauf à ceux qui l'ont déjà ; retirer le mot suffit à le sortir.
C.Articles = {
	{ id = "pelage_nuit", onglet = "skins", nom = "Raton minuit", prix = 100, slot = "pelage", couleur = rgb(40, 40, 78), costume = minuit, clair = 0.3, ventre = rgb(150, 158, 204), nuit = rgb(18, 18, 34), effet = "Une mèche d'argent et le col relevé" },
	{ id = "pelage_miel", onglet = "skins", nom = "Raton miel", prix = 100, slot = "pelage", couleur = rgb(204, 142, 62), costume = miel, clair = 0.3, ventre = rgb(255, 226, 150), nuit = rgb(82, 46, 20), effet = "L'abeille est comprise dans le prix" },
	{ id = "pelage_rose", onglet = "skins", nom = "Raton bonbon", prix = 100, slot = "pelage", couleur = rgb(240, 124, 178), costume = bonbon, clair = 0.3, ventre = rgb(255, 226, 238), nuit = rgb(150, 40, 92), effet = "Rayé jusqu'au bout de la queue" },
	{ id = "pelage_toxique", onglet = "skins", nom = "Raton radioactif", prix = 900, slot = "pelage", couleur = rgb(46, 62, 44), clair = 0.16, ventre = rgb(30, 42, 30), nuit = rgb(20, 28, 20), costume = radioactif, effet = "Il brille à la décharge, pas en partie" }, -- l'ancien « Raton toxique » : même identifiant, ceux qui l'ont le gardent
	{ id = "pelage_or", onglet = "skins", nom = "Raton doré", prix = 3000, slot = "pelage", couleur = rgb(238, 178, 52), matiere = M.Metal, clair = 0.18, ventre = rgb(250, 208, 96), nuit = rgb(172, 112, 28), costume = pharaon, effet = "Volé dans une tombe, jamais rendu" },
	{ id = "tenue_eboueur", onglet = "accessoires", nom = "Gilet d'éboueur", prix = 300, slot = "tenue", plat = true, costume = gilet, dessin = "gilet", effet = "Se porte par-dessus ton pelage" },
	{ id = "tete_carton", onglet = "chapeaux", nom = "Carton sur la tête", prix = 450, slot = "tete", costume = carton, dessin = "carton", effet = "Personne ici. Juste un carton." },
	{ id = "pelage_galaxie", onglet = "skins", nom = "Raton galaxie", passe = "fourrures", slot = "pelage", couleur = rgb(38, 24, 92), clair = 0.2, ventre = rgb(26, 16, 66), nuit = rgb(14, 10, 38), costume = galaxie, effet = "Avec la Garde-robe : une planète rien qu'à lui" },
	{ id = "pelage_diamant", onglet = "skins", nom = "Bandit de diamant", prix = 4000, slot = "pelage", couleur = rgb(140, 218, 246), matiere = M.Glass, clair = 0.5, ventre = rgb(222, 246, 255), nuit = rgb(62, 134, 186), costume = diamant, effet = "Volé pièce par pièce, porté d'un coup" },
	{ id = "pelage_flamme", onglet = "skins", nom = "Bandit de flammes", prix = 1500, slot = "pelage", couleur = rgb(56, 34, 32), clair = 0.14, ventre = rgb(38, 24, 24), nuit = rgb(24, 16, 18), costume = flamme, effet = "Il brille à la décharge, pas en partie" },
	{ id = "pelage_roi", onglet = "skins", nom = "Roi de minuit", prix = 1800, slot = "pelage", couleur = rgb(44, 50, 112), clair = 0.25, ventre = rgb(168, 176, 220), nuit = rgb(22, 22, 52), costume = roi, effet = "La couronne s'efface sous un autre chapeau" },
	{ id = "pelage_lune", onglet = "skins", nom = "Lumière de la lune", prix = 1200, slot = "pelage", couleur = rgb(186, 194, 222), clair = 0.3, ventre = rgb(214, 220, 240), nuit = rgb(58, 66, 112), costume = lune, effet = "Un croissant derrière la tête" },
	{ id = "pelage_dechet", plat = true, onglet = "skins", nom = "Déchet toxique", prix = 700, slot = "pelage", couleur = rgb(112, 122, 62), clair = 0.25, ventre = rgb(176, 192, 104), nuit = rgb(58, 46, 66), costume = dechet, effet = "Tombé dans le fût. Il a gardé le fût" },
	{ id = "pelage_ombre", onglet = "skins", nom = "Ombre", prix = 900, slot = "pelage", couleur = rgb(56, 50, 74), clair = 0.4, ventre = rgb(100, 92, 124), nuit = rgb(30, 27, 38), costume = ombre, effet = "L'air invisible. Seulement l'air." },
	{ id = "pelage_epice", onglet = "skins", nom = "Pain d'épice", prix = 600, slot = "pelage", couleur = rgb(172, 104, 52), clair = 0.12, ventre = rgb(196, 126, 68), nuit = rgb(132, 76, 38), costume = epice, effet = "Glaçage maison, ne pas croquer" },
	{ id = "pelage_ecureuil", onglet = "skins", nom = "Écureuil", prix = 650, slot = "pelage", couleur = rgb(178, 86, 38), clair = 0.2, ventre = rgb(250, 230, 192), nuit = rgb(108, 52, 28), costume = ecureuil, effet = "Un raton très bien déguisé" },
	{ id = "pelage_renard", onglet = "skins", nom = "Renard", prix = 650, slot = "pelage", couleur = rgb(234, 112, 34), clair = 0.15, ventre = rgb(255, 246, 232), nuit = rgb(48, 32, 32), costume = renard, effet = "Rusé, donc à sa place" },
	{ id = "pelage_panda", onglet = "skins", nom = "Panda roux", prix = 800, slot = "pelage", couleur = rgb(182, 68, 30), clair = 0.12, ventre = rgb(255, 240, 220), nuit = rgb(56, 30, 32), costume = panda, effet = "Avec sa tige de bambou" },
	{ id = "pelage_neon", onglet = "skins", nom = "Bandit néon", prix = 1500, slot = "pelage", couleur = rgb(40, 38, 58), clair = 0.12, ventre = rgb(58, 54, 84), nuit = rgb(24, 22, 34), costume = neon, effet = "Ses tubes s'éteignent en partie" },
	{ id = "cerf_cendre", onglet = "chasseur", nom = "Cerf de cendre", prix = 350, slot = "cerf", couleur = rgb(84, 82, 92), chemise = rgb(52, 58, 74), effet = "Quand tu es le cerf" },
	{ id = "cerf_vert", onglet = "chasseur", nom = "Bûcheron vert", prix = 200, slot = "cerf", couleur = rgb(92, 58, 42), chemise = rgb(22, 92, 40), effet = "Quand tu es le cerf" },
	{ id = "cerf_blanc", onglet = "chasseur", nom = "Cerf blanc", prix = 700, slot = "cerf", couleur = rgb(214, 208, 214), chemise = rgb(96, 30, 130), yeux = rgb(190, 110, 255), effet = "Quand tu es le cerf" },
	{ id = "cerf_noel", onglet = "chasseur", nom = "Rodolf", prix = 600, slot = "cerf", nez = true, couleur = rgb(124, 82, 52), chemise = rgb(30, 92, 56), costume = renne, effet = "Quand tu es le cerf : joyeux Noël" },
	{ id = "cerf_hante", onglet = "chasseur", nom = "Bûcheron hanté", prix = 1200, slot = "cerf", couleur = rgb(74, 68, 62), chemise = rgb(118, 62, 44), costume = hante, ramure = true, yeux = rgb(196, 255, 226), effet = "Quand tu es le cerf : il ne cligne jamais" },
	{ id = "cerf_demon", onglet = "chasseur", nom = "Cerf des braises", passe = "fourrures", slot = "cerf", couleur = rgb(34, 24, 28), chemise = rgb(214, 74, 16), yeux = rgb(255, 36, 8), effet = "Avec la Garde-robe" },

	{ id = "chapeau_haut", onglet = "chapeaux", nom = "Haut-de-forme", prix = 150, slot = "tete", partout = true, costume = hautdeforme, effet = "Sur ta tête, partout" },
	{ id = "couronne", onglet = "chapeaux", nom = "Couronne", prix = 800, slot = "tete", partout = true, costume = couronne, effet = "Roi des poubelles" },
	{ id = "tete_voleur", onglet = "chapeaux", nom = "Chapeau de voleur", prix = 200, slot = "tete", costume = feutre, effet = "En feutre mou, comme au cinéma" },
	{ id = "tete_explorateur", onglet = "chapeaux", nom = "Chapeau d'explorateur", prix = 400, slot = "tete", costume = explorateur, effet = "Il a vu plus de greniers que toi" },
	{ id = "tete_casse", onglet = "chapeaux", nom = "Bonnet de cambriolage", prix = 180, slot = "tete", costume = casse, effet = "Avec une lampe frontale… éteinte" },
	{ id = "tete_casquette", onglet = "chapeaux", nom = "Casquette de rue", prix = 150, slot = "tete", costume = casquette, effet = "L'autocollant est resté dessus" },
	{ id = "tete_marmite", onglet = "chapeaux", nom = "Pot de cuisine", prix = 160, slot = "tete", costume = marmite, effet = "La louche est comprise" },
	{ id = "tete_beignet", onglet = "chapeaux", nom = "Halo de beignet", prix = 600, slot = "tete", costume = beignet, effet = "Un ange, mais glacé à la fraise" },
	{ id = "tete_helice", onglet = "chapeaux", nom = "Casquette à hélice", prix = 250, slot = "tete", costume = helice, effet = "Ne vole pas. On a essayé." },
	{ id = "tete_viking", onglet = "chapeaux", nom = "Casque viking", prix = 450, slot = "tete", costume = viking, effet = "Pour les pillages sérieux" },
	{ id = "tete_magicien", onglet = "chapeaux", nom = "Chapeau de magicien", prix = 500, slot = "tete", costume = magicien, effet = "Fait disparaître l'argenterie" },
	{ id = "tete_banane", onglet = "chapeaux", nom = "Peau de banane", prix = 100, slot = "tete", costume = banane, effet = "Trouvée au fond du bac" },
	{ id = "tete_nuit", onglet = "chapeaux", nom = "Bonnet de nuit", prix = 170, slot = "tete", costume = dormeur, effet = "Le vol était prévu à minuit" },
	{ id = "tete_grenouille", onglet = "chapeaux", nom = "Capuche grenouille", prix = 400, slot = "tete", costume = grenouille, effet = "Coâ ? Rien. Circulez." },
	{ id = "tete_canard", onglet = "chapeaux", nom = "Canard en caoutchouc", prix = 350, slot = "tete", costume = canard, effet = "Dans sa mousse" },
	{ id = "tete_noel", onglet = "chapeaux", nom = "Bonnet du Père Noël", prix = 300, slot = "tete", costume = perenoel, effet = "Le raton, cette fois, pas le cerf" },
	{ id = "tete_bois", onglet = "chapeaux", nom = "Cornes de Noël", prix = 300, slot = "tete", costume = bois, effet = "Pour vexer le chasseur" },
	{ id = "casserole", onglet = "chapeaux", nom = "Casque passoire", prix = 120, slot = "tete", costume = passoire, effet = "Protection symbolique" },
	{ id = "couvercle", bas = -0.3, onglet = "chapeaux", nom = "Couvercle", passe = "collection", slot = "tete", costume = couvercle, dessin = "couvercle", effet = "Avec le Pack Collectionneur" },
	{ id = "lunettes", onglet = "accessoires", nom = "Lunettes noires", prix = 100, slot = "visage", costume = lunettes, effet = "Sur ton nez, partout" },
	{ id = "cou_rouge", onglet = "accessoires", nom = "Torchon rouge", prix = 100, slot = "cou", costume = bandana(rgb(206, 34, 42), rgb(158, 20, 30)), effet = "Pris sur la porte du four, noué au cou" },
	{ id = "cou_bleu", onglet = "accessoires", nom = "Torchon bleu", prix = 100, slot = "cou", costume = bandana(rgb(44, 96, 200), rgb(28, 66, 150)), effet = "Il sent encore la vaisselle" },
	{ id = "tenue_prison", onglet = "accessoires", nom = "Pyjama de prison", prix = 350, slot = "tenue", rase = true, costume = rayures, effet = "Boulet compris, il ne ralentit pas" },
	{ id = "tenue_boss", onglet = "accessoires", nom = "Costume du patron", prix = 750, slot = "tenue", rase = true, costume = patron, effet = "Cravate rouge, chaîne en or" },
	{ id = "tenue_explorateur", onglet = "accessoires", nom = "Tenue de baroudeur", prix = 650, slot = "tenue", rase = true, costume = baroudeur, effet = "Raccommodée quatre fois" },
	{ id = "tenue_noel", onglet = "accessoires", nom = "Tenue du Père Noël", prix = 700, slot = "tenue", rase = true, costume = manteau, effet = "Il entre aussi par la cheminée" },
	{ id = "dos_heros", onglet = "accessoires", nom = "Rideau du salon", prix = 500, slot = "dos", cape = true, costume = heros, effet = "Décroché avec sa tringle" },
	{ id = "dos_roi", onglet = "accessoires", nom = "Tapis volant", prix = 900, slot = "dos", cape = true, costume = royale, effet = "Volé, pas volant : tenu par deux pinces" },
	{ id = "dos_fusee", onglet = "accessoires", nom = "Extincteurs jumeaux", prix = 1000, slot = "dos", costume = fusee, effet = "En cas de feu aux fesses. Cachés quand ton sac est plein." },
	{ id = "bonnet", onglet = "chapeaux", nom = "Bonnet trop bas", prix = 130, slot = "tete", costume = bonnet, dessin = "bonnet", effet = "Cambrioleur mal réveillé" },
	{ id = "chapeau_fete", onglet = "chapeaux", nom = "Chapeau de fête", prix = 90, slot = "tete", costume = fete, dessin = "cone", effet = "Bon anniversaire. Cours." },
	{ id = "bois_guirlande", onglet = "accessoires", nom = "Guirlande abîmée", prix = 250, slot = "coiffe", costume = guirlande, dessin = "ampoule", effet = "Dans les bois du cerf" },
	{ id = "bois_noel", onglet = "accessoires", nom = "Bonnet de Noël", prix = 350, slot = "coiffe", costume = noel, dessin = "noel", effet = "Sur la tête du cerf" },
	-- Le rayon du chasseur. arme : `piece` est son nom dans modeles/monstres/armes.glb. cri : { son, volume, vitesse }. empreinte : { couleur, matière, combien d'éclats }. Rien de tout cela ne change la portée, la force ni le bruit.
	{ id = "bouffon_nuit", onglet = "chasseur", nom = "Bouffon de minuit", prix = 800, slot = "bouffon", couleur = rgb(35, 64, 124), effet = "Quand tu es le Bouffon, au château" },
	{ id = "bouffon_or", onglet = "chasseur", nom = "Bouffon du trésor", prix = 1400, slot = "bouffon", couleur = rgb(184, 136, 42), effet = "Quand tu es le Bouffon : il a tout dépensé en tissu" },
	{ id = "poele", onglet = "chasseur", nom = "Poêle en fonte", prix = 300, slot = "arme", piece = "Poele", effet = "Remplace ton arme. La Créature garde ses griffes" },
	{ id = "arme_batte", onglet = "chasseur", nom = "Batte cloutée", prix = 450, slot = "arme", piece = "Batte", dessin = "batte", effet = "Le raton a apporté la balle" },
	{ id = "arme_panneau", onglet = "chasseur", nom = "Panneau arraché", prix = 650, slot = "arme", piece = "Panneau", dessin = "panneau", effet = "Il est écrit STOP. Personne ne l'a lu" },
	{ id = "arme_guitare", onglet = "chasseur", nom = "Guitare cassée", prix = 900, slot = "arme", piece = "Guitare", dessin = "guitare", effet = "Le dernier concert s'est mal fini" },
	{ id = "cri_cotillon", onglet = "chasseur", nom = "Cri : cotillon", prix = 250, slot = "cri", son = { 9117241455, 2.2, 0.8 }, dessin = "megaphone", effet = "Il se réveille, il souffle, il tue l'ambiance" },
	{ id = "cri_camion", onglet = "chasseur", nom = "Cri : dix-huit roues", prix = 400, slot = "cri", son = { 9114075649, 1.5, 0.85 }, dessin = "megaphone", effet = "Un klaxon, et il n'a pas de camion" },
	{ id = "cri_elephant", onglet = "chasseur", nom = "Cri : éléphant", prix = 500, slot = "cri", son = { 9114300941, 2.4, 0.75 }, dessin = "megaphone", effet = "Personne ne sait d'où ça sort" },
	{ id = "cri_brume", onglet = "chasseur", nom = "Cri : corne de brume", prix = 700, slot = "cri", son = { 9119077419, 1.3, 0.8 }, dessin = "megaphone", effet = "Toute la maison vibre" },
	{ id = "pas_feuilles", onglet = "chasseur", nom = "Pas : feuilles mortes", prix = 250, slot = "empreinte", trace = { rgb(150, 84, 34), M.Fabric, 4 }, dessin = "patte", effet = "Il traîne la forêt derrière lui" },
	{ id = "pas_sang", onglet = "chasseur", nom = "Pas : semelles rouges", prix = 450, slot = "empreinte", trace = { rgb(120, 8, 14), M.SmoothPlastic, 1 }, dessin = "patte", effet = "Du jus de tomate. Sans doute" },
	{ id = "pas_braises", onglet = "chasseur", nom = "Pas : braises", prix = 800, slot = "empreinte", trace = { rgb(255, 96, 20), M.Neon, 5 }, dessin = "patte", effet = "Le parquet n'a rien demandé" },

	{ id = "sac_jute", onglet = "sacs", nom = "Butin de ferme", prix = 180, slot = "sac", couleur = rgb(190, 158, 108), motif = jute, effet = "Toile de jute et bretelles de cuir" },
	{ id = "sac_explorateur", onglet = "sacs", nom = "Sac de survie", prix = 380, slot = "sac", couleur = rgb(78, 74, 50), motif = paquetage, effet = "Gourde vide, couverture râpée" },
	{ id = "sac_caisse", onglet = "sacs", nom = "Casier à bouteilles", prix = 250, slot = "sac", couleur = rgb(38, 102, 192), matiere = M.SmoothPlastic, motif = caisse, effet = "Emprunté à la supérette" },
	{ id = "sac_raye", onglet = "sacs", nom = "Sac rayé", prix = 220, slot = "sac", couleur = rgb(226, 222, 212), motif = raye, effet = "Rayé, comme dans les films" },
	{ id = "sac_fleurs", onglet = "sacs", nom = "Cartable fleuri", prix = 420, slot = "sac", couleur = rgb(44, 104, 142), motif = fleurs, effet = "Quelqu'un le cherche encore" },
	{ id = "sac_poubelle", onglet = "sacs", nom = "Sac-poubelle", prix = 80, slot = "sac", couleur = rgb(34, 30, 42), motif = poubelle, effet = "Noué deux fois, percé une fois" },
	{ id = "sac_violet", onglet = "sacs", nom = "Sac violet", prix = 200, slot = "sac", couleur = rgb(140, 60, 220), motif = velours, effet = "Une bourse de velours, taille raton" },
	{ id = "sac_or", onglet = "sacs", nom = "Sac doré", prix = 500, slot = "sac", couleur = rgb(240, 184, 60), matiere = Enum.Material.Metal, motif = lingots, effet = "Discrétion zéro" },

	{ id = "emote_salut", onglet = "emotes", nom = "Coucou", prix = 80, slot = "emote", anim = 507770239, effet = "Touche B" },
	{ id = "emote_rire", onglet = "emotes", nom = "Fou rire", prix = 120, slot = "emote", anim = 507770818, effet = "Touche B" },
	{ id = "emote_hourra", onglet = "emotes", nom = "Hourra", prix = 120, slot = "emote", anim = 507770677, effet = "Touche B" },
	{ id = "emote_montre", onglet = "emotes", nom = "C'est lui !", prix = 100, slot = "emote", anim = 507770453, effet = "Touche B" },
	{ id = "emote_triste", onglet = "emotes", nom = "Gros chagrin", prix = 200, slot = "emote", geste = "triste", effet = "Touche B : de vraies larmes" },
	{ id = "emote_tremousse", onglet = "emotes", nom = "Trémoussement", prix = 300, slot = "emote", geste = "tremousse", effet = "Touche B" },
	{ id = "emote_encourager", onglet = "emotes", nom = "Allez, les poubelles !", prix = 150, slot = "emote", geste = "encourager", effet = "Touche B : allez, allez !" },
	{ id = "emote_groove", onglet = "emotes", nom = "Pas du voleur", prix = 250, slot = "emote", geste = "groove", effet = "Touche B" },
	{ id = "emote_shuffle", onglet = "emotes", nom = "Shuffle", prix = 300, slot = "emote", geste = "shuffle", effet = "Touche B : il court sur place, vite" },
	{ id = "emote_robot", onglet = "emotes", nom = "Grille-pain possédé", prix = 300, slot = "emote", geste = "robot", effet = "Touche B : bip" },
	{ id = "emote_reverence", onglet = "emotes", nom = "Révérence royale", prix = 350, slot = "emote", geste = "reverence", effet = "Touche B : mes hommages" },
	{ id = "emote_tornade", onglet = "emotes", nom = "Cyclone d'ordures", prix = 400, slot = "emote", geste = "tornade", effet = "Touche B : les déchets suivent" },
	{ id = "emote_salto", onglet = "emotes", nom = "Cabriole de gouttière", prix = 450, slot = "emote", geste = "salto", effet = "Touche B : et il retombe dessus" },
	{ id = "emote_guitare", onglet = "emotes", nom = "Solo de poêle", prix = 600, slot = "emote", geste = "guitare", effet = "Touche B : une guitare de récup'" },
	{ id = "emote_levitation", onglet = "emotes", nom = "Sieste flottante", prix = 800, slot = "emote", geste = "levitation", effet = "Touche B : il médite au-dessus du sol" },
	{ id = "emote_billets", onglet = "emotes", nom = "Pluie de billets", prix = 550, slot = "emote", geste = "billets", effet = "Il jette la recette de la nuit" },
	{ id = "emote_lune", onglet = "emotes", nom = "Marche lunaire", prix = 450, slot = "emote", geste = "lune", effet = "Il avance. Non, il recule" },
	{ id = "emote_plongeon", onglet = "emotes", nom = "Plongeon", prix = 500, slot = "emote", geste = "plongeon", effet = "La tête la première dans la poubelle" },
	{ id = "emote_dodo", onglet = "emotes", nom = "Dodo debout", prix = 400, slot = "emote", geste = "dodo", effet = "Il imite le patron" },
	{ id = "emote_chef", onglet = "emotes", nom = "Chef d'orchestre", prix = 350, slot = "emote", geste = "chef", effet = "La symphonie des casseroles" },
	{ id = "emote_danse2", onglet = "emotes", nom = "Danse du bac", prix = 250, slot = "emote", anim = 507776043, boucle = true, effet = "Touche B" },
	{ id = "emote_danse3", onglet = "emotes", nom = "Danse du butin", prix = 350, slot = "emote", anim = 507777268, boucle = true, effet = "Touche B" },

	-- Visibles à la décharge et sur le podium, jamais pendant la partie : ils trahiraient les ratons.
	{ id = "effet_mouches", onglet = "effets", nom = "Nuage de mouches", prix = 150, slot = "effet", couleur = rgb(20, 18, 24), effet = "À la décharge et à la fête" },
	{ id = "effet_etincelles", onglet = "effets", nom = "Étincelles violettes", prix = 300, slot = "effet", couleur = rgb(178, 96, 255), lumineux = true, effet = "À la décharge et à la fête", reserve = true },
	{ id = "effet_braises", onglet = "effets", nom = "Braises", prix = 450, slot = "effet", couleur = rgb(255, 96, 30), lumineux = true, effet = "À la décharge et à la fête" },
	{ id = "effet_billets", onglet = "effets", nom = "Pluie de billets", prix = 700, slot = "effet", couleur = rgb(96, 214, 100), anime = "billets", effet = "À la décharge et à la fête" },

	{ id = "effet_miettes", onglet = "effets", nom = "Miettes de biscuit", prix = 120, slot = "effet", couleur = rgb(214, 160, 92), anime = "miettes", effet = "À la décharge et à la fête" },
	{ id = "effet_cendres", onglet = "effets", nom = "Cendres du grenier", prix = 180, slot = "effet", couleur = rgb(134, 130, 128), fumee = true, effet = "À la décharge et à la fête", reserve = true },
	{ id = "effet_statique", onglet = "effets", nom = "Électricité statique", prix = 350, slot = "effet", couleur = rgb(150, 220, 255), anime = "statique", effet = "À la décharge et à la fête", reserve = true },
	{ id = "effet_vertige", onglet = "effets", nom = "Étoiles du choc", prix = 400, slot = "effet", couleur = rgb(255, 208, 74), anime = "vertige", effet = "À la décharge et à la fête", reserve = true },
	{ id = "effet_etoiles", onglet = "effets", nom = "Poussière d'étoiles", passe = "fourrures", slot = "effet", couleur = rgb(255, 214, 120), lumineux = true, effet = "Avec la Garde-robe" },
	-- Traînées : semées derrière soi, à la décharge seulement (en partie, elles mèneraient le chasseur droit au raton).
	{ id = "trainee_poussiere", onglet = "trainees", dessin = "nuage", nom = "Plâtre du plafond", prix = 100, slot = "trainee", couleur = rgb(196, 176, 148), anime = "poussiere", effet = "Pour les départs en trombe" },
	{ id = "trainee_slime", onglet = "trainees", dessin = "boule", nom = "Gelée oubliée", prix = 200, slot = "trainee", couleur = rgb(120, 220, 60), anime = "slime", effet = "Ça colle un peu" },
	{ id = "trainee_argent", onglet = "trainees", dessin = "liasse", nom = "Comète d'argent", prix = 450, slot = "trainee", couleur = rgb(214, 222, 240), anime = "argent", effet = "Elle suit chaque foulée" },
	{ id = "trainee_etoile", onglet = "trainees", dessin = "etoile", nom = "Étoiles de sapin", prix = 300, slot = "trainee", couleur = rgb(255, 214, 84), anime = "etoile", effet = "Une par enjambée" },
	{ id = "trainee_arc", onglet = "trainees", dessin = "arc", nom = "Pots de peinture", prix = 800, slot = "trainee", couleur = rgb(255, 120, 160), anime = "arc", effet = "Les six couleurs, bien rangées" },
	{ id = "trainee_feu", onglet = "trainees", dessin = "flamme", nom = "Boîte d'allumettes", prix = 500, slot = "trainee", couleur = rgb(255, 118, 30), anime = "feu", effet = "Ne brûle pas la pelouse" },
	{ id = "trainee_confetti", onglet = "trainees", dessin = "confetti", nom = "Factures déchirées", prix = 250, slot = "trainee", couleur = rgb(244, 98, 120), anime = "confetti", effet = "La fête, tout le temps" },
	{ id = "trainee_comete", onglet = "trainees", dessin = "comete", nom = "Phare cassé", prix = 600, slot = "trainee", couleur = rgb(96, 170, 255), anime = "comete", effet = "Une longue queue bleue" },
	{ id = "trainee_eclair", onglet = "trainees", dessin = "eclair", nom = "Éclair néon", prix = 700, slot = "trainee", couleur = rgb(80, 240, 255), anime = "eclair", effet = "Un zigzag qui grésille" },
	{ id = "trainee_coeur", onglet = "trainees", dessin = "coeur", nom = "Cœurs", prix = 300, slot = "trainee", couleur = rgb(255, 84, 120), anime = "coeur", effet = "Ils montent en se balançant" },
	{ id = "trainee_aurore", onglet = "trainees", dessin = "aurore", nom = "Aurore", prix = 900, slot = "trainee", couleur = rgb(96, 240, 176), anime = "aurore", effet = "Un rideau de lumière ondule derrière toi" },
	{ id = "trainee_bulle", onglet = "trainees", dessin = "bulle", nom = "Bulles", prix = 220, slot = "trainee", couleur = rgb(170, 220, 255), anime = "bulle", effet = "Une odeur de lessive" },
	{ id = "trainee_neige", onglet = "trainees", dessin = "flocon", nom = "Neige", prix = 350, slot = "trainee", couleur = rgb(236, 246, 255), anime = "neige", effet = "Il neige, mais seulement sur toi" },
	{ id = "trainee_pattes", onglet = "trainees", dessin = "patte", nom = "Pattes de voleur", prix = 350, slot = "trainee", couleur = rgb(255, 214, 96), anime = "pattes", effet = "Des empreintes qui brillent. Mauvaise idée, pour un voleur" },
	{ id = "trainee_ordures", onglet = "trainees", dessin = "poubelle", nom = "Poubelle trouée", prix = 300, slot = "trainee", couleur = rgb(250, 212, 60), anime = "ordures", effet = "Bananes, arêtes et canettes" },
	{ id = "trainee_feuilles", onglet = "trainees", dessin = "feuille", nom = "Bourrasque d'automne", prix = 350, slot = "trainee", couleur = rgb(236, 142, 40), anime = "feuilles", effet = "Le vent te suit partout" },
	{ id = "trainee_musique", onglet = "trainees", dessin = "note", nom = "Fanfare", prix = 450, slot = "trainee", couleur = rgb(84, 186, 246), anime = "musique", effet = "On t'entend venir, sans un bruit" },
	{ id = "trainee_champignons", onglet = "trainees", dessin = "champignon", nom = "Champignons", prix = 500, slot = "trainee", couleur = rgb(218, 44, 40), anime = "champignons", effet = "Ne pas goûter" },
	{ id = "trainee_fantomes", onglet = "trainees", dessin = "fantome", nom = "Petits fantômes", prix = 650, slot = "trainee", couleur = rgb(236, 240, 255), anime = "fantomes", effet = "Les anciens cambrioleurs" },
	{ id = "trainee_givre", onglet = "trainees", dessin = "cristal", nom = "Pas de givre", prix = 700, slot = "trainee", couleur = rgb(110, 200, 250), anime = "givre", effet = "La glace pousse sous tes pattes" },
	{ id = "trainee_police", onglet = "trainees", dessin = "ruban", nom = "Scène de crime", prix = 850, slot = "trainee", couleur = rgb(255, 206, 30), anime = "police", effet = "Ils te suivent, mais de loin" },
	{ id = "trainee_butin", onglet = "trainees", dessin = "liasse", nom = "Sac percé", prix = 1100, slot = "trainee", couleur = rgb(255, 198, 50), anime = "butin", effet = "Tu perds tout ce que tu voles" },
	{ id = "trainee_anneaux", onglet = "trainees", dessin = "anneau", nom = "Portails", prix = 1300, slot = "trainee", couleur = rgb(70, 236, 255), anime = "anneaux", effet = "Un par foulée. Ils ne mènent nulle part" },
	-- Compagnons : ils suivent leur raton, même en partie, et disparaissent dès qu'il se cache ou marche discrètement.
	{ id = "compagnon_rat", onglet = "compagnons", nom = "Rat", prix = 500, slot = "compagnon", animal = rat, effet = "Il garde son fromage pour lui" },
	{ id = "compagnon_raton", onglet = "compagnons", nom = "Mini raton", prix = 1200, slot = "compagnon", animal = raton, effet = "Le petit frère. Il apprend vite." },
	{ id = "compagnon_herisson", onglet = "compagnons", nom = "Pelote à épingles", prix = 700, slot = "compagnon", animal = herisson, effet = "Tout reste accroché à ses piquants" },
	{ id = "compagnon_tortue", onglet = "compagnons", nom = "Tortue", prix = 900, slot = "compagnon", animal = tortue, effet = "Sa carapace vient d'une poubelle" },
	{ id = "compagnon_canard", onglet = "compagnons", nom = "Canard en cavale", prix = 600, slot = "compagnon", animal = bete("canard"), effet = "Il en a eu assez d'être lancé" },
	{ id = "compagnon_renardeau", onglet = "compagnons", nom = "Renardeau", prix = 800, slot = "compagnon", animal = bete("renardeau"), effet = "Tout en oreilles" },
	{ id = "compagnon_chat", onglet = "compagnons", nom = "Chat de gouttière", prix = 900, slot = "compagnon", animal = bete("chat"), effet = "Un œil en moins, sept vies en plus" },
	{ id = "compagnon_crapaud", onglet = "compagnons", nom = "Prince crapaud", prix = 1000, slot = "compagnon", animal = bete("crapaud"), effet = "Couronné, mais personne ne l'embrasse" },
	{ id = "compagnon_aspirateur", onglet = "compagnons", nom = "Aspirateur évadé", prix = 1300, slot = "compagnon", animal = bete("aspirateur"), effet = "Il nettoie derrière toi. Les preuves aussi" },
	{ id = "compagnon_chouette", onglet = "compagnons", nom = "Chouette à lunettes", prix = 1500, slot = "compagnon", animal = bete("chouette"), effet = "Elle vole, dans les deux sens du mot" },
	{ id = "compagnon_souris", onglet = "compagnons", nom = "Chauve-souris peureuse", prix = 1600, slot = "compagnon", animal = bete("souris"), effet = "Elle a peur du noir. Elle vole avec sa lanterne" },
	{ id = "compagnon_poubelle", onglet = "compagnons", nom = "Poubelle affamée", prix = 1800, slot = "compagnon", animal = bete("poubelle"), effet = "Elle mord. Elle a déjà mangé une chaussette" },
	{ id = "compagnon_fantome", onglet = "compagnons", nom = "Fantôme stagiaire", prix = 2000, slot = "compagnon", animal = bete("fantome"), effet = "Il flotte et tient mal son pied de biche" },
	{ id = "compagnon_faon", onglet = "compagnons", nom = "Le petit du patron", prix = 2500, slot = "compagnon", animal = bete("faon"), effet = "Il dort debout. Surtout, ne pas le réveiller" },
	-- Véhicules : celui de chaque raton prend une place du convoi, pour tout le monde. Même coffre, même vitesse.
	{ id = "vehicule_glace", onglet = "vehicules", nom = "Glaces tièdes", prix = 900, slot = "vehicule", vehicule = glacier, mots = "GLACES\nTIÈDES", couleur = rgb(222, 104, 132), effet = "Garé dans le convoi, il part avec ton butin" },
	{ id = "vehicule_beignet", onglet = "vehicules", nom = "Beignets d'hier", prix = 900, slot = "vehicule", vehicule = beignetier, mots = "BEIGNETS\nD'HIER", couleur = rgb(236, 112, 164), effet = "Quelqu'un a déjà croqué l'enseigne" },
	{ id = "vehicule_traineau", onglet = "vehicules", nom = "Traîneau", prix = 1500, slot = "vehicule", vehicule = traineau, decouvert = true, couleur = rgb(186, 28, 36), effet = "Le renne de bois n'est pas d'accord" },
	{ id = "vehicule_requin", onglet = "vehicules", nom = "Camion requin", prix = 1800, slot = "vehicule", vehicule = requin, couleur = rgb(92, 116, 138), effet = "Il mord la poussière, puis la route" },
	{ id = "vehicule_raton", onglet = "vehicules", nom = "Raton-mobile", prix = 2200, slot = "vehicule", vehicule = ratonMobile, couleur = rgb(128, 120, 140), effet = "Entièrement recouverte de poils" },
	{ id = "vehicule_neon", onglet = "vehicules", nom = "Enseigne sur roues", prix = 2800, slot = "vehicule", vehicule = bolide, decouvert = true, couleur = rgb(60, 236, 255), effet = "Pas plus rapide. Mais regarde-le." },
	{ id = "vehicule_or", onglet = "vehicules", nom = "Camion en or", prix = 5000, slot = "vehicule", vehicule = camionOr, couleur = rgb(248, 196, 66), effet = "Discret, comme toujours" },
	{ id = "titre_butin", onglet = "effets", nom = "Maître du butin", passe = "collection", slot = "titre", dessin = "sac", effet = "Au-dessus de ta tête, et au générique" },
	{ id = "titre_cauchemar", onglet = "effets", nom = "Cauchemar des bois", passe = "collection", slot = "titre", dessin = "cerf", effet = "Au-dessus de ta tête, et au générique" },

	-- Gagnés en jouant : le rang les donne (Rangs, dans Config). Ni pièces ni Robux.
	{ id = "titre_rang3", onglet = "effets", nom = "Monte-en-l'air", rang = 3, slot = "titre", dessin = "couronne", effet = "Titre offert au rang Monte-en-l'air" },
	{ id = "titre_rang5", onglet = "effets", nom = "Perceur de coffres", rang = 5, slot = "titre", dessin = "couronne", effet = "Titre offert au rang Perceur de coffres" },
	{ id = "titre_rang7", onglet = "effets", nom = "Légende des poubelles", rang = 7, slot = "titre", dessin = "couronne", effet = "Titre offert au rang Légende des poubelles" },

	-- Mouvements seulement : la vitesse ne change pas. { repos, marche, course } du catalogue officiel Roblox.
	{ id = "allure_pointe", onglet = "animations", nom = "Pointe des pattes", prix = 300, slot = "demarche", allure = "pointe", effet = "Faux furtif : même vitesse, même bruit" },
	{ id = "allure_lourd", onglet = "animations", nom = "Dandinement lourd", prix = 300, slot = "demarche", allure = "lourd", effet = "Même vitesse, l'air plus fatigué" },
	{ id = "allure_pantin", onglet = "animations", nom = "Pantin de bois", prix = 350, slot = "demarche", allure = "pantin", effet = "Raide comme un piquet, même vitesse" },
	{ id = "allure_boite", onglet = "animations", nom = "Survivant", prix = 250, slot = "demarche", allure = "boite", effet = "Il boite, mais ne ralentit pas" },
	{ id = "allure_zombie", onglet = "animations", nom = "Démarche zombie", prix = 400, slot = "demarche", anims = { 616158929, 616168032, 616163682 }, effet = "Repos, marche et course" },
	{ id = "allure_ninja", onglet = "animations", nom = "Démarche ninja", prix = 500, slot = "demarche", anims = { 656117400, 656121766, 656118852 }, effet = "Repos, marche et course" },
	{ id = "allure_robot", onglet = "animations", nom = "Démarche robot", prix = 400, slot = "demarche", anims = { 616088211, 616095330, 616091570 }, effet = "Repos, marche et course" },
	{ id = "allure_cartoon", onglet = "animations", nom = "Démarche cartoon", prix = 450, slot = "demarche", anims = { 742637544, 742640026, 742638842 }, effet = "Repos, marche et course" },

	-- Outils : offerts par le rang, un à la fois, jamais à vendre.
	{ id = "outil_oeil", onglet = "pratique", nom = "Œil au trésor", rang = 2, slot = "outil", costume = oeilTresor, dessin = "oeil", effet = "Raton : une flèche dorée vers le plus beau butin que ton sac peut prendre" },
	{ id = "outil_balle", onglet = "pratique", nom = "Balle de baseball", rang = 3, slot = "outil", costume = baseball, dessin = "balle", effet = "Raton : tu arrives avec, et tout ce que tu lances part plus fort" },
	{ id = "outil_haltere", onglet = "pratique", nom = "Haltère", rang = 4, slot = "outil", costume = haltere, dessin = "force", effet = "Raton : le butin te ralentit 30 % de moins" },
	{ id = "outil_sacoche", onglet = "pratique", nom = "Sacoche", rang = 5, slot = "outil", costume = sacoche, dessin = "sac", effet = "Raton : une place de plus dans le sac" },

	{ id = "chaussettes", onglet = "pratique", nom = "Chaussettes", prix = 60, conso = true, effet = "Raton : tes pas s'entendent 40 % moins loin" },
	{ id = "energie", onglet = "pratique", nom = "Boisson volée", prix = 50, conso = true, effet = "Raton : tu cours 40 % plus longtemps" },
	{ id = "fromage", onglet = "pratique", nom = "Fromage", prix = 60, conso = true, effet = "Raton (touche H) : soigne une blessure" },
	{ id = "crochet", onglet = "pratique", nom = "Crochet", prix = 120, conso = true, effet = "Raton : ouvre ta propre cage, une fois" },
	{ id = "boule", onglet = "pratique", nom = "Boule puante", prix = 90, conso = true, effet = "Raton (touche T) : le chasseur s'étouffe 2 s" },
	{ id = "cafe", onglet = "pratique", nom = "Café noir", prix = 60, conso = true, effet = "Chasseur : réveillé 8 s plus tôt" },
	{ id = "ticket", onglet = "pratique", nom = "Rôle : le chasseur", prix = 400, conso = true, effet = "Tu es le chasseur à la prochaine partie" },
}
-- Rareté : seulement l'allure et le prix, jamais un avantage. Les consommables n'en ont pas.
C.Raretes = { { "COMMUN", rgb(150, 146, 156) }, { "RARE", rgb(74, 140, 214) }, { "ÉPIQUE", rgb(160, 84, 255) }, { "LÉGENDAIRE", rgb(255, 184, 74) } }
function C.rarete(a)
	return not a.conso and C.Raretes[a.rang and (a.rang > 6 and 4 or a.rang > 4 and 3 or 2) or (a.passe or a.prix >= 700) and 4 or a.prix >= 400 and 3 or a.prix >= 200 and 2 or 1] or nil
end
C.Essai = { trainee = true, compagnon = true, pelage = true, tete = true, visage = true, cou = true, dos = true, effet = true, demarche = true, emote = true, tenue = true, sac = true } -- ce qui se voit sur la place
-- Teint un corps et lui met son costume. accrocher(corps, { membre }, propriétés, décalage, dossier) : celui du serveur soude, celui des portraits pose.
local RATON = { Head = V(1.08, 1.1, 1.08), UpperTorso = V(2.32, 1.59, 1.17), LowerTorso = V(2.38, 0.37, 1.17) }
for nom, t in { UpperArm = V(1.21, 1.16, 1.17), LowerArm = V(1.26, 1.04, 1.26), Hand = V(1.19, 0.29, 1.25), UpperLeg = V(1.11, 0.92, 1.09), LowerLeg = V(1.11, 0.87, 1.09), Foot = V(0.94, 0.29, 0.93) } do
	RATON["Left" .. nom], RATON["Right" .. nom] = t, t
end
-- Le corps des ratons, refait par-dessus celui du modèle : pelage gris jusqu'aux genoux, gros ventre blanc, tête arrondie par paliers, grands yeux,
-- museau à moustaches, doigts et orteils, queue touffue. Rend la fin du travail, à faire après le pelage (il reconnaît le visage à ses tailles d'origine).
function C.raton(corps, accrocher)
	local NOIR, BLANC, u, crane = rgb(26, 23, 32), rgb(232, 228, 238), nil, nil
	for _, p in corps.Details:GetChildren() do -- le crâne, 2 x 1,5 x 1,6 avant la mise à l'échelle
		local s = p:IsA("BasePart") and p.Size
		if s and math.abs(s.Y / s.X - 0.75) < 0.01 and math.abs(s.Z / s.X - 0.8) < 0.01 then
			crane, u = p, s.X / 2
		end
	end
	if not crane then
		return function() end
	end
	-- Des bras et des jambes de bête, pas des caissons : plus fins vers le bout, les épaules rentrées contre le buste.
	local rentre = corps.UpperTorso.Size.X * 0.06
	local FIN = { UpperArm = V(0.84, 1, 0.86), LowerArm = V(0.72, 1, 0.76), Hand = V(0.8, 1, 0.86), LowerLeg = V(0.8, 1, 0.84), Foot = V(0.92, 1, 1.12) }
	for cote, sens in { Left = 1, Right = -1 } do
		for nom, e in FIN do
			local p = corps:FindFirstChild(cote .. nom)
			if p then
				p.Size *= e
				if nom:find("Arm") or nom == "Hand" then
					local pas = Vector3.new(sens * rentre, 0, 0)
					for _, q in corps.Details:GetChildren() do -- ce qu'il tient suit la patte
						local lien = q:FindFirstChildOfClass("WeldConstraint")
						if lien and lien.Part0 == p then
							lien:Destroy()
							q.CFrame += pas
							local w = Instance.new("WeldConstraint")
							w.Part0, w.Part1, w.Parent = p, q, q
						end
					end
					p.CFrame += pas
				end
			end
		end
		local attache = corps.UpperTorso:FindFirstChild(cote .. "ShoulderRigAttachment")
		if attache then
			attache.CFrame += Vector3.new(sens * rentre, 0, 0)
		end
	end
	local gris = (crane.Color.R + crane.Color.G + crane.Color.B) / 3 -- un vrai gris de raton ; le mauve d'origine tournait au rose sous les lampes
	local poil, avant = Color3.new(gris, gris * 0.98, gris * 0.99), crane.Color
	for _, p in corps:GetDescendants() do
		if p:IsA("BasePart") then
			local n = p.Parent == corps and p.Name or ""
			if n:find("UpperArm") or n:find("UpperLeg") or n:find("Torso") then
				p:SetAttribute("Pelage", 0)
			end
			if p:GetAttribute("Pelage") then
				p.Color = poil:Lerp(Color3.new(1, 1, 1), p:GetAttribute("Pelage"))
			elseif p.Color == avant then -- la queue et les épaules
				p.Color = poil
				p:SetAttribute("Pelage", 0)
			elseif p.Color == rgb(84, 78, 96) then
				p.Color = rgb(84, 78, 76)
				p:SetAttribute("Pelage", -0.3) -- plus foncé que le poil, et il suit les skins
			end
		end
	end
	local function poser(membre, nom, taille, cf, couleur, matiere, clair)
		local p = accrocher(corps, { membre }, { Name = nom, Size = taille, Color = couleur or poil, Material = matiere or M.Carpet, CastShadow = false }, cf, "Details")
		if p and not couleur then
			p:SetAttribute("Pelage", clair or 0)
		end
		return p
	end
	local function t(nom, taille, x, y, z, couleur, r, matiere, clair) -- sur la tête, aux cotes du modèle
		return poser(T, nom, taille * u, CFrame.new(V(x, y + 0.35, z) * u) * CFrame.Angles(0, 0, math.rad(r or 0)), couleur, matiere, clair)
	end
	-- La tête : des plaques de plus en plus petites arrondissent le cube, sans le perdre.
	t("Rond", V(1.62, 1.16, 0.2), 0, 0.02, 0.86)
	t("Rond", V(1.16, 0.8, 0.16), 0, 0.02, 1)
	t("Rond", V(1.1, 0.16, 0.86), 0, 1.06, 0.06)
	t("Museau", V(0.66, 0.2, 0.52), 0, -0.76, -0.96, BLANC)
	t("Museau", V(0.6, 0.3, 0.2), 0, -0.4, -1.36, BLANC)
	t("Truffe", V(0.5, 0.32, 0.26), 0, -0.17, -1.44, NOIR, 0, M.SmoothPlastic)
	t("Truffe", V(0.16, 0.07, 0.04), -0.1, -0.08, -1.58, rgb(150, 146, 160), 0, M.SmoothPlastic)
	t("Museau", V(0.24, 0.07, 0.06), 0.3, -0.52, -1.33, NOIR, 34, M.SmoothPlastic) -- le sourire en coin
	t("Croc", V(0.1, 0.15, 0.06), 0.15, -0.64, -1.45, rgb(250, 248, 240), 0, M.SmoothPlastic)
	for _, c in { -1, 1 } do
		t("Rond", V(0.16, 1.16, 1), c * 1.04, 0.06, 0.24)
		t("Masque", V(0.12, 0.5, 0.5), c * 1.03, 0.02, -0.54, NOIR)
		t("Masque", V(0.4, 0.34, 0.16), c * 1.02, -0.16, -0.72, NOIR, c * -30)
		t("Joue", V(0.62, 0.2, 0.7), c * 1.36, -0.34, 0.02, BLANC, c * -24) -- les joues finissent en pointes
		t("Joue", V(0.5, 0.18, 0.6), c * 1.3, -0.62, 0, BLANC, c * -40)
		for k = 0, 1 do
			t("Moustache", V(0.74, 0.045, 0.045), c * 0.78, -0.34 - k * 0.16, -1.2, rgb(60, 56, 66), c * (8 - k * 18), M.SmoothPlastic)
		end
		local o = t("Pavillon", V(0.4, 0.22, 0.34), c * 0.82, 1.5, 0.1, rgb(84, 78, 76), c * -14) -- le bout rond de l'oreille
		if o then
			o:SetAttribute("Vie", "Oreille")
			o:SetAttribute("Pelage", -0.3)
		end
	end
	-- Le ventre et les hanches : une poire, pas une armoire.
	local buste, bassin = corps.UpperTorso.Size, corps.LowerTorso.Size
	poser(B, "Ventre", V(buste.X * 0.76, buste.Y * 0.74, 0.24), CFrame.new(0, -buste.Y * 0.12, -buste.Z / 2), BLANC)
	poser(B, "Ventre", V(buste.X * 0.56, buste.Y * 0.54, 0.44), CFrame.new(0, -buste.Y * 0.16, -buste.Z / 2), BLANC)
	poser(B, "Ventre", V(buste.X * 1.07, buste.Y * 0.56, buste.Z * 1.05), CFrame.new(0, -buste.Y * 0.2, 0.01))
	poser(B, "Ventre", V(buste.X * 0.4, buste.Y * 0.3, 0.2), CFrame.new(0, buste.Y * 0.4, -buste.Z / 2 - 0.02), BLANC) -- le jabot
	poser(B, "Epaule", V(buste.X * 0.7, 0.26, buste.Z * 0.86), CFrame.new(0, buste.Y / 2 + 0.06, 0.02)) -- la nuque descend vers les épaules
	poser(B, "Epaule", V(buste.X * 0.46, 0.3, buste.Z * 0.7), CFrame.new(0, buste.Y / 2 + 0.24, 0.04))
	poser("LowerTorso", "Ventre", V(bassin.X * 1.05, bassin.Y * 1.5, bassin.Z * 1.08), CFrame.new(0, bassin.Y * 0.1, 0.01))
	if corps.Name == "CorpsCarry" then -- le ballot du Costaud : de la toile qui pèse et qui plisse, fermée par une corde
		for _, p in corps.Details:GetChildren() do
			local lien = p:FindFirstChildOfClass("WeldConstraint")
			if lien and lien.Part0 == corps.UpperTorso and (corps.UpperTorso.CFrame:PointToObjectSpace(p.Position)).Z > buste.Z / 2 then
				p:Destroy()
			end
		end
		local toile, corde, fond = rgb(135, 89, 51), rgb(196, 164, 112), buste.Z / 2
		for k, q in { { -1.12, 0.34, 1.7, 1.25 }, { -0.72, 0.56, 2.25, 1.75 }, { -0.12, 0.72, 2.4, 1.9 }, { 0.46, 0.5, 2.15, 1.66 }, { 0.86, 0.36, 1.7, 1.3 }, { 1.12, 0.24, 1.15, 0.9 }, { 1.52, 0.3, 1.2, 0.95 }, { 1.72, 0.18, 0.86, 0.66 } } do
			poser(B, "Ballot", V(q[3], q[2], q[4]), CFrame.new(0, q[1], fond + q[4] / 2 + 0.02) * CFrame.Angles(0, math.rad(k % 3 - 1) * 3, 0), k % 2 == 0 and toile or toile:Lerp(NOIR, 0.13), M.Fabric)
		end
		poser(B, "Ballot", V(0.98, 0.2, 0.78), CFrame.new(0, 1.3, fond + 0.45), corde, M.Fabric)
		poser(B, "Ballot", V(0.12, 0.62, 0.1), CFrame.new(0.22, 1.02, fond + 0.94) * CFrame.Angles(-0.3, 0, 0.25), corde, M.Fabric)
		poser(B, "Ballot", V(0.12, 0.5, 0.1), CFrame.new(-0.16, 1.05, fond + 0.94) * CFrame.Angles(-0.3, 0, -0.3), corde, M.Fabric)
		poser(B, "Ballot", V(0.72, 0.62, 0.06), CFrame.new(-0.52, -0.2, fond + 1.94) * CFrame.Angles(0, 0, 0.12), rgb(112, 62, 58), M.Fabric) -- une pièce recousue
		for k = -1, 1 do
			poser(B, "Ballot", V(0.05, 0.16, 0.05), CFrame.new(-0.52 + k * 0.24, 0.12, fond + 1.96) * CFrame.Angles(0, 0, 0.12), corde, M.Fabric)
		end
	end
	for _, cote in { "Left", "Right" } do
		local main, pied = corps:FindFirstChild(cote .. "Hand"), corps:FindFirstChild(cote .. "Foot")
		for k = -1, 1 do
			local m, p = main and main.Size, pied and pied.Size
			if m then
				poser(cote .. "Hand", "Doigt", V(m.X * 0.24, 0.3, m.Z * 0.26), CFrame.new(k * m.X * 0.32, -m.Y / 2 - 0.08, -m.Z * 0.3) * CFrame.Angles(0.3, 0, 0), NOIR, M.Leather)
			end
			if p then
				poser(cote .. "Foot", "Orteil", V(p.X * 0.28, p.Y * 0.8, 0.34), CFrame.new(k * p.X * 0.33, -p.Y * 0.1, -p.Z / 2 - 0.1), rgb(40, 36, 44), M.Leather)
			end
		end
	end
	return function()
		local GONFLE = { 1.05, 1.34, 1.6, 1.72, 1.62, 1.36, 1.1 }
		for _, p in corps.Details:GetChildren() do
			local vie = p:GetAttribute("Vie")
			local k = vie and tonumber(vie:sub(6))
			if vie == "Oeil" then
				p.Size *= V(1.4, 1.42, 1)
			elseif vie == "Pupille" then
				p.Size *= V(1.55, 1.45, 1)
			elseif vie == "Reflet" then
				p.Size *= V(1.5, 1.5, 1)
			elseif k and vie:sub(1, 5) == "Queue" then
				p.Size *= V(GONFLE[k] or 1, GONFLE[k] or 1, 1)
			end
		end
	end
end
-- Un cube aux arêtes vives devient un bloc aux arêtes adoucies (« Bloc », dans le lot des ratons). Sans le lot, ou si la pièce est ronde ou lumineuse, elle reste.
function C.doux(p)
	local modele = game:GetService("ReplicatedStorage"):FindFirstChild("BlocDoux")
	if not (modele and p and p:IsA("Part") and p.Shape == Enum.PartType.Block and p.Material ~= M.Neon) then
		return p
	end
	local q = modele:Clone()
	q.Name, q.Size, q.Color, q.Material, q.Transparency, q.CFrame = p.Name, p.Size, p.Color, p.Material, p.Transparency, p.CFrame
	q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.Massless, q.CastShadow = p.Anchored, false, false, false, true, p.CastShadow
	local lien = p:FindFirstChildOfClass("WeldConstraint")
	if lien then
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = lien.Part0, q, q
	end
	q.Parent = p.Parent
	p:Destroy()
	return q
end
function C.costumer(corps, a, accrocher, enJeu)
	local bois = a.slot == "cerf" or a.slot == "coiffe"
	if a.slot == "pelage" or a.slot == "cerf" then
		for _, p in corps:GetDescendants() do
			if p:IsA("BasePart") then
				local pelage, chemise = p:GetAttribute("Pelage"), a.chemise and p:GetAttribute("Chemise")
				if pelage then
					p.Color = pelage < 0 and a.couleur:Lerp(Color3.new(), -pelage * 1.3) or a.couleur:Lerp(Color3.new(1, 1, 1), pelage * (a.clair or 1))
					p.Material = a.matiere or p.Material
				elseif chemise then
					p.Color = a.chemise:Lerp(Color3.new(), chemise)
				elseif p:GetAttribute("Teint") then
					p.Color = a[p:GetAttribute("Teint")] or p.Color -- les ratons sculptés : le ventre et les joues, puis le masque et les pattes
				elseif a.ventre and p.Color == rgb(232, 228, 238) then -- le ventre et les joues, puis le masque et les pattes
					p.Color = a.ventre
				elseif a.nuit and (p.Color == rgb(26, 23, 32) or p.Color == rgb(84, 52, 30)) then -- et les bretelles du Costaud
					p.Color = a.nuit
				end
			end
		end
	end
	local couverts = {} -- les membres qu'un vêtement enveloppe
	for _, q in corps:GetAttribute("Modele") and (a.rase or a.plat) and a.costume() or {} do
		local r = RATON[q[1]]
		if q[1] ~= T and q[2].X > r.X * 0.9 and q[2].Y > r.Y * 0.1 then
			couverts[q[1]] = true
		end
	end
	for _, p in next(couverts) and corps.Details:GetChildren() or {} do
		local lien = p:FindFirstChildOfClass("WeldConstraint")
		local membre = lien and lien.Part0
		if membre and couverts[membre.Name] and (p.Name == "Rond" or p.Name == "Masque" and membre.Name:find("Lower")) then -- le corps rentre sous le tissu
			local s, w = membre.Size * 0.97, Instance.new("WeldConstraint")
			lien:Destroy()
			p.Size = V(math.min(p.Size.X, s.X), math.min(p.Size.Y, s.Y * 1.1), math.min(p.Size.Z, s.Z))
			p.CFrame = membre.CFrame
			w.Part0, w.Part1, w.Parent = membre, p, p
		end
	end
	local perche = a.slot == "tete" and corps:GetAttribute("Role") == "proprio" -- un haut-de-forme sur le cerf : entre les bois
	local recul, avance = Vector3.zero, 0
	for _, p in a.costume and corps:GetDescendants() or {} do
		local lien = p:IsA("BasePart") and p:FindFirstChildOfClass("WeldConstraint")
		if lien and (a.rase and p.Name == "Meche" or (a.rase or a.plat) and p.Name == "Ventre") and lien.Part0.Name ~= "Head" then
			p:Destroy() -- le vêtement couvre les mèches et le ventre
		elseif a.cape and p.Name == "Ballot" then
			p:Destroy() -- le Costaud choisit : sa cape, et un sac seulement quand il porte du butin
		elseif p.Name == "Ventre" then
			avance = corps:GetAttribute("Modele") and 0.42 or 0.2 -- un ventre rond : ce qui se porte devant avance d'autant
		elseif a.slot == "dos" and p:IsA("BasePart") and p.Color == rgb(135, 89, 51) then
			recul = V(0, 0, 1.5) -- le Costaud a déjà son sac : le jet pack s'accroche dessus
		end
	end
	local sculpte, rond = corps:GetAttribute("Sculpte"), corps:GetAttribute("Modele")
	SCULPTE = sculpte
	if rond and (a.slot == "tete" or a.slot == "pelage") then -- un chapeau ou une coiffe : il quitte sa casquette ou ses loupes
		for _, q in a.costume and a.costume() or {} do
			if q[1] == T and q[3].Y > 1.2 then
				for _, p in corps.Details:GetChildren() do
					if p.Name == "Coiffe" then
						p:Destroy()
					end
				end
				break
			end
		end
	end
	for _, q in a.costume and a.costume() or {} do
		local membre = corps:FindFirstChild(q[1])
		if sculpte and a.slot == "cerf" then
			continue -- tout est peint sur la sculpture
		elseif sculpte and a.ramure and (q[1] ~= T or q[3].Y < 1.2 or q[5] == M.Grass) then
			continue -- le visage, la chemise et la mousse sont déjà peints sur la sculpture
		elseif sculpte and bois then
			local r, buste = q[7] or Vector3.zero, q[1] == B
			accrocher(corps, { q[1] }, { Name = "Costume", Size = q[2] * (buste and 0.5 or 0.6), Color = q[4], Material = q[5] or M.SmoothPlastic, Shape = q[6] or Enum.PartType.Block, CastShadow = false },
				CFrame.new(buste and q[3] * 0.5 + V(-0.04, 0.37, -0.06) or q[3] * TAILLE + CREUX) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)), "Accessoires")
			continue
		end
		if membre and not ((q[8] == "Casque" or a.slot == "pelage" and q[1] == T and q[3].Y > 1.3) and corps:GetAttribute("Coiffe")) then
			local e, r = bois and Vector3.one or perche and Vector3.one * (sculpte and 0.48 or 0.72) or membre.Size / RATON[q[1]], q[7] or Vector3.zero
			if rond and q[1] == T then
				e *= 1.1 -- une plus grosse tête que celle des cubes
			elseif rond and not q[1]:find("Torso") then
				e *= V(0.92, 1, 0.92) -- des pattes rondes : ce qui les serre se resserre
			end
			local place = q[3] * e + (q[8] == "Dorsal" and recul * e or perche and V(0, sculpte and 0.78 or (corps:GetAttribute("Sommet") or 1) - 0.72, sculpte and -0.2 or 0) or q[1] == B and q[3].Z < -0.5 and q[3].Y < 0.5 and V(0, 0, -avance) or rond and q[1] == T and q[3].Y > 1.2 and V(0, a.bas or a.slot == "pelage" and -0.17 or 0, 0) or Vector3.zero) -- le crâne sculpté est plus bas que la casquette qu'il portait
			local k = (e.X + e.Y + e.Z) / 3 -- la place suit chaque axe, la taille garde ses proportions quand la pièce est tournée
			local matiere = q[5] or M.SmoothPlastic
			C.doux(accrocher(corps, { q[1] }, { Name = q[8] == "Dorsal" and "Dorsal" or "Costume", Size = q[7] and q[2] * k or q[2] * e, Color = q[4], Material = enJeu and not bois and matiere == M.Neon and M.SmoothPlastic or matiere, Shape = q[6] or Enum.PartType.Block, CastShadow = false },
				CFrame.new(place) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)), "Accessoires"))
		end
	end
end
-- Un sac de butin sur le dos, de côté `t` : la poche, puis son motif.
function C.poserSac(corps, a, t, accrocher, dossier)
	local cape = corps:GetAttribute("Cape") -- sur une cape, le sac se porte bas et plus petit : on voit les deux
	t *= cape and 0.62 or 1
	local bas = cape and -0.95 or 0
	local dos = corps.UpperTorso.Size.Z / 2 + t / 2 + (cape and 0.3 or 0)
	local function mettre(nom, taille, place, couleur, matiere, forme, r)
		r = r or Vector3.zero
		return C.doux(accrocher(corps, { B }, { Name = nom, Size = taille * t, Color = couleur, Material = matiere or M.SmoothPlastic, Shape = forme or Enum.PartType.Block }, CFrame.new(place * t + V(0, bas, dos)) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)), dossier))
	end
	mettre("Poche", V(1.1, 1.2, 1), Vector3.zero, a and a.couleur or rgb(156, 104, 58), a and a.matiere or M.Fabric)
	for _, q in a and a.motif and a.motif() or {} do
		mettre("Motif", q[1], q[2], q[3], q[4], q[5], q[6])
	end
end
-- Tout ce qu'un joueur a équipé, sur le corps de son rôle.
function C.vetir(corps, role, equipe, accrocher, enJeu)
	corps:SetAttribute("Cape", C.ParId[equipe.dos or ""] and C.ParId[equipe.dos].cape)
	corps:SetAttribute("Coiffe", equipe.tete) -- un vrai chapeau remplace le casque du gilet
	if corps:GetAttribute("Chasseur") then
		return -- l'armure et la créature n'ont ni bois ni chemise : les skins du cerf restent au vestiaire
	end
	for _, id in equipe do
		local a = C.ParId[id]
		if a and (a.costume or a.slot == "pelage" or a.slot == "cerf") and (a.slot == "cerf" or a.slot == "coiffe" or a.partout) == (role == "proprio" or a.partout) then
			C.costumer(corps, a, accrocher, enJeu)
		end
	end
end
-- Monte une liste du carnet en pièces ancrées (compagnon, véhicule en vitrine). Rend le modèle, et pour chaque pièce { groupe, repère }.
function C.monter(l, nom)
	local m, poses = Instance.new("Model"), {}
	m.Name = nom or "Modele"
	for _, q in l do
		local p, r = Instance.new("Part"), q[7] or Vector3.zero
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = q[8] or "Morceau", true, false, false, false, false
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.Size, p.Color, p.Material, p.Shape = q[2], q[4], q[5] or M.SmoothPlastic, q[6] or Enum.PartType.Block
		p.CFrame = CFrame.new(q[3]) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z))
		p.Parent = m
		p = C.doux(p)
		table.insert(poses, { p, q[1], p.CFrame })
	end
	return m, poses
end
-- Les lieux en miniature, pour la page JOUER. Façade vers -Z, comme les véhicules.
C.Miniatures = {}
do
	local BOIS, OMBRE, FENETRE, NEIGE = rgb(112, 72, 46), rgb(58, 38, 34), rgb(255, 200, 96), rgb(232, 238, 248)
	local CY, TORD = Enum.PartType.Cylinder, V(0, 0, 90)
	local function sapin(p, x, z, h, couleur, neige)
		p("", V(0.24, 0.7, 0.24), V(x, 0.35, z), OMBRE)
		for k = 0, 2 do
			p("", V(1.5 - k * 0.42, h / 3, 1.5 - k * 0.42), V(x, 0.6 + h * (k + 0.5) / 3, z), couleur)
			p("", V(1.52 - k * 0.42, 0.09, 1.52 - k * 0.42), V(x, 0.62 + h * (k + 1) / 3, z), neige or couleur)
		end
	end
	local function toit(p, x, y, z, l, prof, haut, couleur, penche) -- quatre marches de moins en moins larges
		for k = 0, 3 do
			p("", V(l, haut / 4 + 0.02, prof * (1 - k * 0.24)), V(x, y + haut * (k + 0.5) / 4, z), couleur, nil, penche)
		end
	end
	function C.Miniatures.hasard() -- un point d'interrogation en cubes, sur son socle
		local l, p = carnet()
		for y, rang in { ".###.", "#...#", "....#", "..##.", "..#..", ".....", "..#.." } do
			for x = 1, 5 do
				if rang:sub(x, x) == "#" then
					p("", V(0.92, 0.92, 0.92), V(3 - x, 8 - y, 0), rgb(255, 178, 40))
				end
			end
		end
		p("", V(6.4, 0.5, 3), V(0, 0, 0), rgb(70, 46, 36))
		p("", V(5.6, 0.3, 2.4), V(0, 0.36, 0), rgb(96, 64, 46))
		return l
	end
	function C.Miniatures.manoir() -- deux tours, un perron, toutes les lampes allumées
		local l, p, d = carnet()
		p("", V(9.4, 0.4, 7), V(0, -0.2, 0), rgb(52, 84, 58))
		p("", V(1.2, 0.06, 2.4), V(0, 0.03, -2.4), rgb(120, 112, 112))
		p("", V(5, 2.8, 3), V(0, 1.4, 0.4), rgb(150, 98, 66))
		toit(p, 0, 2.8, 0.4, 5.4, 3.5, 1.5, rgb(74, 48, 62))
		d("", V(1.5, 4, 1.5), V(2.7, 2, -0.8), rgb(134, 86, 60))
		for k = 0, 2 do
			d("", V(1.8 - k * 0.55, 0.5, 1.8 - k * 0.55), V(2.7, 4.25 + k * 0.5, -0.8), rgb(86, 56, 72))
		end
		d("", V(0.7, 0.9, 0.1), V(2.7, 3, -1.56), FENETRE, M.Neon)
		d("", V(0.7, 0.9, 0.1), V(2.7, 1.3, -1.56), FENETRE, M.Neon)
		d("", V(0.6, 0.8, 0.1), V(1.35, 1.7, -1.12), FENETRE, M.Neon)
		p("", V(0.9, 1.5, 0.12), V(0, 0.8, -1.14), rgb(66, 34, 34))
		p("", V(1.9, 0.18, 0.9), V(0, 1.75, -1.5), rgb(74, 48, 62))
		d("", V(0.14, 1.7, 0.14), V(0.8, 0.85, -1.8), rgb(222, 206, 186))
		d("", V(1.5, 0.7, 0.6), V(3.6, 0.35, -2.9), rgb(44, 96, 58))
		d("", V(0.9, 0.7, 0.6), V(1.6, 0.35, -2.9), rgb(44, 96, 58))
		return l
	end
	function C.Miniatures.chateau() -- herse levée, tours rondes, vitraux et bannières
		local l, p, d = carnet()
		local PIERRE, SOMBRE = rgb(126, 124, 140), rgb(92, 90, 108)
		p("", V(9.4, 0.4, 7), V(0, -0.2, 0), rgb(46, 58, 58))
		p("", V(9.4, 0.08, 1.1), V(0, 0.02, -2.5), rgb(38, 66, 104))
		p("", V(1.6, 0.16, 2.4), V(0, 0.1, -2.4), BOIS)
		p("", V(5.4, 2.9, 3), V(0, 1.45, 0.6), PIERRE)
		p("", V(2.4, 5.4, 2), V(0, 2.7, 1), SOMBRE)
		d("", V(4.2, 1.7, 1.7), V(2.9, 2.1, -0.6), PIERRE, nil, TORD, CY)
		d("", V(0.4, 2, 2), V(2.9, 4.3, -0.6), SOMBRE, nil, TORD, CY)
		for k = 0, 2 do
			d("", V(0.5, 0.45, 0.5), V(2.2 + k * 0.7, 4.7, -1.2), PIERRE)
			p("", V(0.5, 0.45, 0.5), V((k - 1) * 0.85, 5.6, 0.2), PIERRE)
			d("", V(0.42, 0.4, 0.4), V(0.55 + k * 0.62, 3.1, -0.75), SOMBRE)
		end
		p("", V(1.4, 1.9, 0.12), V(0, 0.95, -0.95), rgb(16, 14, 22))
		for k = -1, 1 do
			p("", V(0.1, 0.8, 0.12), V(k * 0.4, 1.5, -1.02), rgb(70, 66, 78))
		end
		d("", V(0.55, 1.2, 0.1), V(1.35, 1.75, -0.94), rgb(168, 92, 255), M.Neon)
		p("", V(0.8, 0.8, 0.1), V(0, 4.3, -0.04), rgb(255, 120, 90), M.Neon, V(0, 0, 45))
		d("", V(0.7, 1.7, 0.1), V(2.9, 2.6, -1.5), rgb(158, 24, 36))
		return l
	end
	function C.Miniatures.backrooms() -- deux murs jaunes, un poteau, des néons, une sortie qui n'en est pas une
		local l, p = carnet()
		local JAUNE, PLINTHE, MOQUETTE = rgb(214, 190, 98), rgb(176, 152, 74), rgb(150, 128, 72)
		p("", V(9.4, 0.4, 7), V(0, -0.2, 0), MOQUETTE)
		p("", V(9.4, 4.8, 0.4), V(0, 2.4, 3.3), JAUNE)
		p("", V(0.4, 4.8, 6.6), V(4.5, 2.4, 0), rgb(196, 172, 84))
		p("", V(9, 0.3, 0.1), V(-0.2, 0.15, 3.06), PLINTHE)
		p("", V(3, 4.8, 0.4), V(-3.2, 2.4, 0.6), rgb(204, 180, 90))
		p("", V(1, 4.8, 1), V(2.9, 2.4, 0.2), JAUNE)
		p("", V(1.1, 0.3, 1.1), V(2.9, 0.15, 0.2), PLINTHE)
		p("", V(1.3, 2.6, 0.1), V(0.5, 1.3, 3.06), rgb(24, 22, 18))
		p("", V(1.4, 0.55, 0.14), V(0.5, 3.15, 3.02), rgb(70, 220, 110), M.Neon)
		for k = -1, 1 do
			p("", V(1.7, 0.12, 0.7), V(k * 2.9 - 0.2, 4.85, -1 + k * k * 1.4), rgb(255, 250, 220), M.Neon)
		end
		return l
	end
end

-- Ce que les clients dessinent, rangé en attributs sur le joueur. Effet et traînée se taisent en partie : ils trahiraient les ratons.
function C.annoncer(joueur, perso, equipe, calme)
	local function choix(slot)
		return C.ParId[equipe[slot] or ""]
	end
	local effet, trainee, compagnon = choix("effet"), choix("trainee"), choix("compagnon")
	joueur:SetAttribute("SacChoisi", equipe.sac)
	joueur:SetAttribute("Demarche", equipe.demarche)
	joueur:SetAttribute("Titre", equipe.titre and choix("titre").nom)
	joueur:SetAttribute("EffetAnime", calme and effet and effet.anime or nil)
	joueur:SetAttribute("Trainee", calme and trainee and trainee.anime or nil)
	joueur:SetAttribute("Compagnon", compagnon and compagnon.id)
	joueur:SetAttribute("Vehicule", equipe.vehicule)
	joueur:SetAttribute("Outil", equipe.outil)
	if not (calme and effet and not effet.anime and perso:FindFirstChild("UpperTorso")) then
		return
	end
	local pe = Instance.new("ParticleEmitter")
	pe.Name, pe.Color, pe.LightEmission = "Trainee", ColorSequence.new(effet.couleur), effet.lumineux and 1 or 0
	pe.Size = NumberSequence.new(effet.lumineux and 0.3 or 0.2)
	pe.Rate, pe.Lifetime, pe.Speed, pe.SpreadAngle = 14, NumberRange.new(0.8, 1.6), NumberRange.new(1, 3), Vector2.new(180, 180)
	if effet.fumee then
		pe.Texture, pe.Size, pe.Transparency = "rbxasset://textures/particles/smoke_main.dds", NumberSequence.new(0.5), NumberSequence.new(0.55)
	end
	pe.Acceleration = V(0, effet.fumee and -1 or 2, 0)
	pe.Parent = perso.UpperTorso
end
-- Le corps d'un chasseur : { ce que deviennent les membres : { échelle, couleur, matière }, costume, haut du crâne, hauteur des yeux, manche et gant vus à la première personne }.
local FER, OS = { V(0.96, 1, 0.96), rgb(84, 88, 100), M.Metal }, { V(0.42, 1.04, 0.44), rgb(48, 38, 32), M.Fabric }
C.Chasseurs = {
	bouffon = { membres = { UpperTorso = FER, LowerTorso = FER, Arm = FER, Leg = FER, Hand = FER, Foot = FER }, costume = armure, sommet = 1.9, visage = 0.5, manche = rgb(142, 146, 156), gants = rgb(82, 84, 94) },
	chevalier = { membres = { UpperTorso = FER, LowerTorso = FER, Arm = FER, Leg = FER, Hand = FER, Foot = FER }, costume = armure, sommet = 1.9, visage = 0.5, manche = rgb(142, 146, 156), gants = rgb(82, 84, 94) }, -- les armures vides du château
	creature = { membres = { UpperTorso = { V(0.52, 1, 0.56), OS[2], M.Fabric }, LowerTorso = { V(0.5, 1.5, 0.56), OS[2], M.Fabric }, Arm = OS, Leg = OS, Hand = { V(0.42, 0.9, 0.44), OS[2], M.Fabric }, Foot = { V(0.6, 0.9, 0.9), OS[2], M.Fabric } }, costume = difforme, sommet = 3.1, visage = 1.8, manche = OS[2], gants = rgb(74, 60, 50) },
}
-- Les chasseurs sculptés (modeles/monstres/*.glb), envoyés une fois sur Roblox : leurs numéros sont Modeles3D, dans Config. Sans eux, les corps en cubes restent.
-- Une articulation par ligne, depuis le centre du corps : épaule, coude, poignet, hanche, genou, cheville. Tout est mesuré sur la sculpture.
local STATURES = {
	cerf = { Waist = V(0.003, 0.935, 0.085), Neck = V(0.042, 2.62, 0.05), Left = { V(-0.59, 2.51, 0.424), V(-0.825, 1.069, 0.424), V(-0.907, -0.38, 0.352), V(-0.274, 0.128, 0.049), V(-0.378, -1.29, 0.049), V(-0.419, -2.975, 0.049) }, Right = { V(0.963, 2.327, 0.288), V(1.201, 0.866, 0.288), V(1.28, -0.508, 0.22), V(0.315, 0.128, -0.128), V(0.417, -1.262, -0.128), V(0.458, -2.957, -0.128) },
		yeux = { V(0.181, 3.422, -1.124), V(-0.251, 3.431, -1.151) }, rayon = 0.034, couleur = rgb(255, 26, 10), machoire = V(-0.054, 2.935, -0.286), oreille = V(0.38, 3.727, -0.685) },
	bouffon = { Waist = V(0, 1.599, 0.037), Neck = V(0.047, 2.915, -0.429), Left = { V(-0.552, 2.614, -0.751), V(-0.799, 1.379, -0.751), V(-0.88, 0.223, -0.82), V(-0.184, 0.713, -0.295), V(-0.322, -0.818, -0.295), V(-0.373, -2.876, -0.274) }, Right = { V(0.564, 2.579, -0.335), V(0.789, 1.454, -0.335), V(0.861, 0.41, -0.436), V(0.277, 0.713, -0.148), V(0.404, -0.707, -0.148), V(0.478, -2.729, -0.131) },
		yeux = { V(0.349, 3.544, -1.296), V(0.152, 3.544, -1.296) }, rayon = 0.03, couleur = rgb(0, 0, 0) },
	chevalier = { Waist = V(0, -0.1, 0), Neck = V(0, 1.72, 0), Left = { V(-0.9, 1.36, 0.02), V(-1.13, 0.3, 0.07), V(-1.2, -0.7, -0.02), V(-0.3, -0.66, 0), V(-0.42, -1.92, -0.02), V(-0.46, -3.22, 0.04) }, Right = { V(0.9, 1.36, 0.02), V(1.13, 0.3, 0.07), V(1.2, -0.7, -0.02), V(0.3, -0.66, 0), V(0.42, -1.92, -0.02), V(0.46, -3.22, 0.04) },
		yeux = { V(0.128, 2.232, -0.262), V(-0.128, 2.232, -0.262) }, rayon = 0.058, couleur = rgb(255, 13, 5) },
	creature = { Waist = V(0.001, 0.794, 0.028), Neck = V(-0, 2.251, -0.056), Left = { V(-0.505, 2.045, 0.042), V(-0.809, 0.614, 0.07), V(-0.963, -0.163, -0.108), V(-0.228, 0.272, 0.073), V(-0.294, -1.32, -0.079), V(-0.325, -3.11, 0.208) }, Right = { V(0.505, 2.031, 0.038), V(0.819, 0.601, 0.07), V(0.973, -0.175, -0.103), V(0.242, 0.272, 0.078), V(0.308, -1.32, -0.079), V(0.34, -3.109, 0.211) },
		yeux = { V(0.095, 2.888, -0.651), V(-0.095, 2.888, -0.66) }, rayon = 0.022, couleur = rgb(168, 219, 255) },
}
local MEMBRES = { "Shoulder", "Elbow", "Wrist", "Hip", "Knee", "Ankle" }
local STATURE, SOL = 1.2, -3.64 -- agrandis depuis les pieds, pour dominer les ratons d'une tête et demie
local function grandir(p)
	return V(p.X * STATURE, SOL + (p.Y - SOL) * STATURE, p.Z * STATURE)
end
C.Sculptures = {} -- [nom] = { { membre, maillage, place depuis le centre du corps } }
-- Va chercher les modèles, tous à la fois ; `patience` : secondes à attendre au plus.
function C.charger(numeros, patience)
	local reste = 0
	for nom, numero in numeros do
		if numero > 0 then
			reste += 1
			task.spawn(function()
				local ok, modele = pcall(function()
					return game:GetService("InsertService"):LoadAsset(numero)
				end)
				local l = {}
				for _, p in ok and modele:GetDescendants() or {} do
					if p:IsA("MeshPart") then
						l[p.Name] = p
					end
				end
				if l.RepO and l.RepX and l.RepY then -- trois repères minuscules : l'origine et deux axes, quoi que l'import ait fait de l'échelle
					local o = l.RepO.Position
					local x, y = l.RepX.Position - o, l.RepY.Position - o
					local k, base = 1 / x.Magnitude, CFrame.fromMatrix(o, x.Unit, y.Unit)
					local pieces = {}
					for _, r in l.RepOeilD and l.RepOeilG and { l.RepOeilD, l.RepOeilG } or {} do -- la place des yeux, si le modèle la donne
						pieces.yeux = pieces.yeux or {}
						table.insert(pieces.yeux, base:PointToObjectSpace(r.Position) * k)
					end
					for membre, p in l do
						if membre:sub(1, 3) ~= "Rep" then
							local cf = base:ToObjectSpace(p.CFrame)
							p.Name, p.Size, p.Anchored = "Sculpture", p.Size * k * STATURE, false
							p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, true
							p:SetAttribute("Membre", membre)
							table.insert(pieces, { membre, p, cf.Rotation + grandir(cf.Position * k) })
						end
					end
					C.Sculptures[nom] = pieces
				else
					warn("Modèle 3D absent, corps en cubes à la place : " .. nom .. (ok and "" or " (" .. tostring(modele) .. ")"))
				end
				reste -= 1
			end)
		end
	end
	local debut = os.clock()
	while reste > 0 and os.clock() - debut < patience do
		task.wait(0.1)
	end
end
-- Les morceaux portés par la tête. VISAGES : une seule tête visible à la fois. CHARNIERES : { ce qu'il faut dans STATURES, le pivot, axe de rotation vers X }.
local PORTES = { Palais = true, Crocs = true, Cou = true } -- simplement fixés à la tête
local VISAGES = { Quart = true, Mi = true, Trois = true, Cri = true }
local function oreille(cote)
	return { "oreille", function(d)
		return CFrame.new(d.oreille * V(cote, 1, 1))
	end }
end
local function paupiere(k, cote) -- une rotation vue dans un miroir : l'axe garde X et change Y et Z
	return { "paupiere", function(d)
		local axe = (d.paupiere * V(1, cote, cote)).Unit
		local z = axe:Cross(Vector3.yAxis).Unit
		return CFrame.fromMatrix(d.yeux[k], axe, z:Cross(axe), z)
	end }
end
local CHARNIERES = {
	Machoire = { "machoire", function(d)
		return CFrame.new(d.machoire)
	end },
	OreilleD = oreille(1), OreilleG = oreille(-1), PaupiereD = paupiere(1, 1), PaupiereG = paupiere(2, -1),
}
-- Habille un corps de chasseur : ses articulations vont là où sont celles de la sculpture, ses membres deviennent invisibles et portent chacun leur morceau.
local function sculpter(corps, id, pieces, accrocher, nez)
	local d, racine, liens = STATURES[id], corps.HumanoidRootPart, {}
	local centre = { [racine] = Vector3.zero }
	for _, l in corps:GetDescendants() do
		if l:IsA("AnimationConstraint") then
			liens[l.Name] = l
		end
	end
	corps.Details:ClearAllChildren()
	local function placer(nom, ou)
		local l = liens[nom]
		local parent, membre = l.Attachment0.Parent, l.Attachment1.Parent
		ou = ou and grandir(ou) or centre[parent] + l.Attachment0.Position
		l.Attachment0.Position = ou - centre[parent]
		centre[membre] = ou - l.Attachment1.Position
		membre.CFrame, membre.Transparency = racine.CFrame * CFrame.new(centre[membre]), 1
	end
	placer("Root")
	placer("Waist", d.Waist)
	placer("Neck", d.Neck)
	for _, cote in { "Left", "Right" } do
		for k, nom in MEMBRES do
			placer(cote .. nom, d[cote][k])
		end
	end
	for _, q in ipairs(pieces) do
		local charniere, visage = CHARNIERES[q[1]], VISAGES[q[1]]
		if q[1] == "Arme" then -- posée plus tard, à la place de la hache en cubes
			corps:SetAttribute("Arme", CFrame.new(-centre[corps.RightHand]) * q[3])
			continue
		end
		local membre, p = corps:FindFirstChild((charniere or visage or PORTES[q[1]]) and "Head" or q[1]), q[2]:Clone()
		if visage then
			p.Transparency = 1 -- la même tête, la gueule de plus en plus ouverte : le client en montre une à la fois (UI.vivant, UI.jumpscare)
		end
		p.CFrame = racine.CFrame * q[3]
		local pivot = charniere and d[charniere[1]] and charniere[2](d)
		if pivot then -- le squelette du visage : mâchoire, oreilles, paupières tournent chacune sur la leur (UI.vivant)
			local axe, w = racine.CFrame * (pivot.Rotation + grandir(pivot.Position)), Instance.new("Weld")
			w.Name, w.C0, w.C1 = q[1] == "Machoire" and "Charniere" or "Pivot", membre.CFrame:ToObjectSpace(axe), p.CFrame:ToObjectSpace(axe)
			w:SetAttribute("Repos", w.C0) -- UI.vivant la fait bouger ; le jumpscare repart de là (UI.redresser)
			w.Part0, w.Part1, w.Parent = membre, p, p
		else
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = membre, p, p
		end
		p.Parent = corps.Details
		if q[1] == "RightHand" then
			corps:SetAttribute("Paume", membre.CFrame:PointToObjectSpace(p.Position)) -- c'est là qu'il tient sa hache
		end
	end
	local tete = centre[corps.Head]
	for _, y in pieces.yeux or d.yeux do
		accrocher(corps, { T }, { Name = "Eyes", Size = Vector3.one * d.rayon * 2 * STATURE, Color = d.couleur, Material = M.Neon, Shape = Bo, CastShadow = false }, CFrame.new(grandir(y) - tete), "Details")
	end
	if nez then -- Rodolf : le nez rouge, au bout du museau
		accrocher(corps, { T }, { Name = "Nez", Size = Vector3.one * 0.34, Color = rgb(255, 34, 30), Material = M.Neon, Shape = Bo, CastShadow = false }, CFrame.new(grandir(V(-0.06, 2.84, -2.12)) - tete), "Details")
	end
	return grandir((pieces.yeux or d.yeux)[1]).Y - tete.Y
end
function C.deguiser(corps, id, accrocher, skin)
	local d = C.Chasseurs[id]
	id = d and id or "cerf"
	local a = C.ParId[skin or ""]
	skin = a and a.slot == id and C.Sculptures[skin] and skin or nil -- un skin ne va qu'à son chasseur
	local pieces = C.Sculptures[skin or id]
	if pieces then
		corps:SetAttribute("Chasseur", d and id)
		corps:SetAttribute("Visage", sculpter(corps, id, pieces, accrocher, skin and a.nez))
		corps:SetAttribute("Sculpte", skin or id)
		for _, p in corps.Details:GetChildren() do
			if p.Name == "Eyes" then
				p.Color = skin and a.yeux or p.Color
				local lueur = Instance.new("PointLight")
				lueur.Range, lueur.Brightness, lueur.Color, lueur.Parent = 5, 0.4, p.Color, p
			end
		end
		return
	end
	if not d then
		return -- le cerf : rien à changer
	end
	corps:SetAttribute("Chasseur", id)
	corps:SetAttribute("Sommet", d.sommet)
	corps:SetAttribute("Visage", d.visage)
	corps.Details:ClearAllChildren()
	for _, p in corps:GetChildren() do
		local q = p:IsA("BasePart") and (d.membres[p.Name] or d.membres[p.Name:sub(-3)] or d.membres[p.Name:sub(-4)])
		if q then
			p.Size, p.Color, p.Material = p.Size * q[1], q[2], q[3]
		end
	end
	for _, q in d.costume() do
		local r = q[7] or Vector3.zero
		local p = accrocher(corps, { q[1] }, { Name = q[8] or "Costume", Size = q[2], Color = q[4], Material = q[5] or M.SmoothPlastic, Shape = q[6] or Enum.PartType.Block, CastShadow = q[5] ~= M.Neon },
			CFrame.new(q[3]) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)), "Details")
		if p and q[8] == "Eyes" then
			local lueur = Instance.new("PointLight")
			lueur.Range, lueur.Brightness, lueur.Color, lueur.Parent = 5, 0.4, q[4], p
		end
	end
end
-- L'arme sculptée d'un chasseur remplace les cubes de `hache`, dans le même modèle : ce qui cache la hache les cache ensemble. La Créature n'a que ses griffes.
function C.armer(corps, hache, arme) -- `arme` : celle de la boutique, si le lot est chargé
	local place, nom = corps:GetAttribute("Arme"), corps:GetAttribute("Sculpte")
	if not (nom and hache) then
		return
	end
	for _, p in hache:GetDescendants() do
		if p:IsA("BasePart") then
			p.Transparency = 1
		end
	end
	local autre = place and C.ParId[arme or ""] and C.Sculptures.armes and C.ParId[arme].piece
	if autre then -- la poigne est à l'origine du modèle : elle va dans la paume, l'arme pointe devant
		place = CFrame.new(corps:GetAttribute("Paume") or Vector3.zero) * CFrame.Angles(math.rad(-115), 0, 0) * CFrame.new(-grandir(Vector3.zero))
	end
	for _, q in ipairs(place and C.Sculptures[autre and "armes" or nom] or {}) do
		if q[1] == (autre or "Arme") then
			if autre then
				place *= q[3]
				corps:SetAttribute("Arme", place) -- la vue à la première personne la reprend
			end
			local p, w = q[2]:Clone(), Instance.new("WeldConstraint")
			p.CFrame = corps.RightHand.CFrame * place
			w.Part0, w.Part1, w.Parent = corps.RightHand, p, p
			p.Parent = hache
		end
	end
end
-- Les ratons sculptés (modeles/monstres/ratons.glb, fait par outils/sculpture/ratons.py), à la place des cubes de C.raton, sur les mêmes articulations.
-- Aucune texture : une pièce par zone de couleur, que les skins repeignent. Sans le lot, les cubes restent.
do
	local GRIS, MASQUE, CREME, CUIR = 0, rgb(44, 36, 40), rgb(196, 170, 140), rgb(84, 52, 30)
	-- Cotes du membre dans le modèle ; la tête, elle, garde ses proportions.
	local COTES = { UpperTorso = V(1.7, 1.45, 0.9), LowerTorso = V(1.75, 0.36, 0.9), UpperArm = V(0.75, 1.1, 0.76), LowerArm = V(0.68, 1, 0.74), Hand = V(0.7, 0.28, 0.8), UpperLeg = V(0.88, 0.88, 0.86), LowerLeg = V(0.7, 0.83, 0.74), Foot = V(0.7, 0.28, 0.92) }
	-- { nom dans le jeu, couleur ou part de pelage, matière, « Vie » }
	local ZONES = {
		Poil = { "Rond", GRIS }, MecheA = { "Meche", 0.07 }, MecheB = { "Meche", -0.13 }, Noir = { "Masque", MASQUE }, Blanc = { "Joue", CREME }, Ventre = { "Ventre", CREME }, Bretelles = { "Bretelle", CUIR, M.Leather },
		Truffe = { "Truffe", rgb(22, 19, 22), M.SmoothPlastic }, Bouche = { "Museau", rgb(30, 22, 24), M.SmoothPlastic }, Croc = { "Croc", rgb(240, 232, 212), M.SmoothPlastic }, Moustache = { "Moustache", rgb(206, 200, 196), M.SmoothPlastic }, Griffe = { "Griffe", rgb(92, 80, 72), M.SmoothPlastic },
		Sourcil = { "Sourcil", CREME, nil, "Sourcil" }, Oreille = { "Oreille", -0.45, nil, "Oreille" }, Pavillon = { "Pavillon", rgb(150, 62, 70), nil, "Oreille" },
	}
	-- { lot, zone, membre, couleur, matière } ; sur la tête, à l'échelle du crâne ; ailleurs, en studs
	local CLASSES = {
		CorpsCarry = { { "Casquette_Calotte", T, rgb(30, 28, 34), M.Fabric, "Coiffe" }, { "Casquette_Visiere", T, rgb(30, 28, 34), M.Fabric, "Coiffe" }, { "Ballot_Toile", B, rgb(135, 89, 51), M.Fabric, "Ballot" }, { "Ballot_Corde", B, rgb(196, 164, 112), M.Fabric, "Ballot" }, { "Ballot_Piece", B, rgb(112, 62, 58), M.Fabric, "Ballot" } },
		CorpsSneak = { { "Lunettes_Verres", T, rgb(12, 12, 16), M.Glass }, { "Lunettes_Monture", T, rgb(20, 18, 22), M.SmoothPlastic } },
		CorpsBrain = { { "Loupes_Sangle", T, rgb(60, 44, 36), M.Leather, "Coiffe" }, { "Loupes_Bague", T, rgb(118, 92, 58), M.Metal, "Coiffe" }, { "Loupes_Verre", T, rgb(128, 96, 200), M.Glass, "Coiffe" } },
		CorpsChaos = { { "Casquette_Calotte", T, rgb(176, 28, 34), M.Fabric, "Coiffe" }, { "Casquette_Visiere", T, rgb(140, 18, 26), M.Fabric, "Coiffe" }, { "Casquette_Ecusson", T, rgb(232, 224, 210), M.Fabric, "Coiffe" }, { "Megaphone_Corps", "RightHand", rgb(226, 220, 208), M.SmoothPlastic }, { "Megaphone_Pavillon", "RightHand", rgb(180, 28, 34), M.SmoothPlastic }, { "Megaphone_Fond", "RightHand", rgb(40, 34, 40), M.SmoothPlastic } },
	}
	local PEINTS = { Rond = true, Masque = true, Joue = true, Ventre = true, Oreille = true, Pavillon = true, Queue = true }
	-- { « Vie », taille, place, couleur }, en crâne : l'œil est une bille enfoncée dans l'orbite
	local YEUX = { { "Oeil", V(0.44, 0.44, 0.24), V(0.52, 0.3, -0.7), rgb(238, 236, 244) }, { "Pupille", V(0.34, 0.39, 0.2), V(0.485, 0.3, -0.745), rgb(16, 12, 18) }, { "Reflet", V(0.09, 0.1, 0.05), V(0.44, 0.35, -0.835), rgb(255, 255, 255) } }
	local QUEUE = { { 0.8, 0.6, -0.1 }, { 1.05, 0.98, -0.12 }, { 1.24, 1.38, -0.2 }, { 1.3, 1.8, -0.28 }, { 1.2, 2.2, -0.3 }, { 0.98, 2.58, -0.26 }, { 0.76, 2.9, -0.18 } } -- { grosseur, recul, hauteur }, en crâne
	function C.modeler(corps)
		local lot, poils = {}, require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).PoilRatons or 0
		local POIL = poils > 0 and "rbxassetid://" .. poils or ""
		for _, q in C.Sculptures.ratons or {} do
			lot[q[1]] = q
		end
		if not lot.Boule then
			return false
		end
		if not game:GetService("ReplicatedStorage"):FindFirstChild("BlocDoux") then -- les joueurs s'en servent aussi : compagnons, vignettes
			local b = lot.Bloc[2]:Clone()
			b.Name, b.Parent = "BlocDoux", game:GetService("ReplicatedStorage")
		end
		local u, origine = corps.Head.Size.X * 0.97, grandir(Vector3.zero)
		local gris = corps.UpperTorso.Color
		local poil = Color3.new(gris.R * 0.78, gris.G * 0.74, gris.B * 0.82) -- un gris ardoise, à peine violet
		local function mettre(nom, piece, membre, echelle, place, couleur, matiere, vie, taille)
			local q = lot[piece]
			local p, w = q[2]:Clone(), Instance.new("WeldConstraint")
			local pelage = type(couleur) == "number" and couleur
			p.Name, p.Size = nom, taille or q[2].Size / STATURE * echelle
			p.Color, p.Material = pelage and (pelage < 0 and poil:Lerp(Color3.new(), -pelage * 1.3) or poil:Lerp(Color3.new(1, 1, 1), pelage)) or couleur, matiere or M.Carpet
			p.CFrame = membre.CFrame * CFrame.new(taille and place or (q[3].Position - origine) / STATURE * echelle + place)
			p.CastShadow = nom ~= "Meche" and nom ~= "Moustache" and not taille
			p:SetAttribute("Patte", nom == "Masque" and membre.Name or nil) -- la vue à la première personne la reprend
			p:SetAttribute("Pelage", pelage or nil)
			p:SetAttribute("Teint", couleur == MASQUE and "nuit" or couleur == CUIR and "nuit" or couleur == CREME and "ventre" or nil)
			p:SetAttribute("Vie", vie)
			if PEINTS[nom] and p:IsA("MeshPart") then
				p.TextureID = POIL -- une image transparente : la couleur du skin se voit au travers
			end
			w.Part0, w.Part1, w.Parent = membre, p, p
			p.Parent = corps.Details
		end
		corps.Details:ClearAllChildren()
		for cote, sens in { Left = 1, Right = -1 } do -- des épaules tombantes de bête : les bras partent de plus près du cou, et de plus bas
			local pas = V(sens * corps[cote .. "UpperArm"].Size.X * 0.2, corps.UpperTorso.Size.Y * -0.1, 0)
			for _, nom in { "UpperArm", "LowerArm", "Hand" } do
				corps[cote .. nom].CFrame += pas
			end
			corps.UpperTorso[cote .. "ShoulderRigAttachment"].CFrame += pas
		end
		for nom in lot do
			local membre, zone = nom:match("^(%a+)_(%a+)$")
			local cote = zone and zone:match("[DG]$")
			local z = zone and (ZONES[zone] or cote and ZONES[zone:sub(1, -2)])
			membre = z and corps:FindFirstChild(membre)
			if membre and (zone ~= "Bretelles" or corps.Name == "CorpsCarry") then
				local tete = membre.Name == T
				local e = tete and Vector3.one * u or membre.Size / (COTES[membre.Name] or COTES[membre.Name:gsub("^Left", ""):gsub("^Right", "")])
				if not (tete or membre.Name:find("Torso")) then
					e = V(math.min(e.X, 1.12), math.min(e.Y, 1.2), math.min(e.Z, 1.12)) -- le Costaud est gros, pas musclé
				end
				mettre(z[1], nom, membre, e, Vector3.zero, z[2], z[3], z[4])
			end
		end
		for _, q in CLASSES[corps.Name] or {} do
			local tete = q[2] == T
			mettre(q[5] or "Classe", q[1], corps[q[2]], Vector3.one * (tete and u or 1), Vector3.zero, q[3], q[4])
		end
		for _, q in YEUX do
			for _, c in { -1, 1 } do
				mettre(q[1], "Boule", corps.Head, u, q[3] * V(c, 1, 1) * u, q[4], M.SmoothPlastic, q[1], q[2] * u)
			end
		end
		for k, q in QUEUE do
			local place = V(0, q[3], q[2]) * u
			mettre("Queue", "Queue" .. k, corps.LowerTorso, V(q[1], q[1], 1.05) * u, place, k % 2 == 1 and GRIS or MASQUE, nil, "Queue" .. k)
		end
		for _, p in corps:GetChildren() do
			if p:IsA("BasePart") then
				p.Transparency = 1
			end
		end
		corps:SetAttribute("Modele", true)
		return true
	end
end
-- Dans la galerie des portraits : un mannequin par skin sculpté (la boutique).
function C.vestiaire(galerie, mannequin)
	for _, a in C.Articles do
		if a.slot == "arme" and C.Sculptures.armes or (a.slot == "cerf" or a.slot == "bouffon") and C.Sculptures[a.id] then
			local vieux = galerie:FindFirstChild(a.id)
			if vieux then
				vieux:Destroy()
			end
			local m = mannequin("proprio", 1, { [a.slot] = a.id }, a.slot == "bouffon" and "bouffon" or "cerf")
			m.Name, m.Parent = a.id, galerie
		end
	end
end
C.ParId = {}
for _, a in C.Articles do
	C.ParId[a.id] = a
	if a.slot == "coiffe" then
		a.reserve = true -- faites pour les anciens bois en cubes : elles flottent à côté des vrais. Qui en a déjà une la garde.
	end
end
return C
