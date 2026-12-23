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
local function carton()
	local BRUN, SOMBRE, BANDE, NOIR = rgb(178, 134, 86), rgb(134, 96, 58), rgb(214, 186, 136), rgb(16, 14, 18)
	local l = {
		{ T, V(2.8, 2.2, 2.6), V(0, 0.55, -0.25), BRUN, M.Cardboard },
		{ T, V(1.3, 0.07, 2.5), V(-1.75, 1.9, -0.25), SOMBRE, M.Cardboard, nil, V(0, 0, -38) }, { T, V(1.3, 0.07, 2.5), V(1.85, 1.42, -0.25), SOMBRE, M.Cardboard, nil, V(0, 0, -28) }, -- les rabats
		{ T, V(0.44, 0.75, 0.04), V(0, 1.3, -1.56), BANDE }, { T, V(0.44, 0.04, 2.6), V(0, 1.66, -0.25), BANDE },
		{ T, V(2.1, 0.62, 0.05), V(0, 0.52, -1.55), NOIR }, -- la fente
	}
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.42, 0.4, 0.04), V(s * 0.45, 0.52, -1.59), rgb(250, 250, 250) })
		table.insert(l, { T, V(0.17, 0.24, 0.04), V(s * 0.4, 0.5, -1.62), NOIR })
		for k = -1, 1, 2 do -- « haut », en deux flèches sur chaque côté
			table.insert(l, { T, V(0.04, 0.7, 0.12), V(s * 1.42, 0.5, -0.25 + k * 0.42), SOMBRE })
			table.insert(l, { T, V(0.04, 0.12, 0.4), V(s * 1.42, 0.8, -0.38 + k * 0.42), SOMBRE, nil, nil, V(45, 0, 0) })
			table.insert(l, { T, V(0.04, 0.12, 0.4), V(s * 1.42, 0.8, -0.12 + k * 0.42), SOMBRE, nil, nil, V(-45, 0, 0) })
		end
	end
	return l
end
local function gilet() -- un jaune passé et taché : du fluo se verrait de trop loin
	local JAUNE, GRIS, SALE = rgb(188, 176, 52), rgb(186, 188, 184), rgb(112, 96, 48)
	local l = {
		{ B, V(2.46, 1.5, 1.5), V(0, 0, 0), JAUNE, M.Fabric }, { B, V(0.07, 1.5, 0.05), V(0, 0, -0.76), rgb(44, 42, 40) },
		{ B, V(2.5, 0.17, 1.54), V(0, -0.12, 0), GRIS, M.Fabric }, { B, V(2.5, 0.17, 1.54), V(0, -0.48, 0), GRIS, M.Fabric },
		{ B, V(0.46, 0.34, 0.05), V(0.62, 0.22, -0.8), rgb(160, 148, 42), M.Fabric }, { B, V(0.3, 0.2, 0.04), V(-0.95, -0.3, -0.785), SALE, M.Fabric, nil, V(0, 0, 14) },
		{ B, V(0.34, 0.16, 0.04), V(0.95, 0.08, -0.77), SALE, M.Fabric, nil, V(0, 0, -20) }, { B, V(0.6, 0.3, 0.04), V(0.5, 0.3, 0.77), SALE, M.Fabric, nil, V(0, 0, 9) },
	}
	for _, s in { -1, 1 } do
		table.insert(l, { B, V(0.19, 0.72, 1.53), V(s * 0.62, 0.38, 0), GRIS, M.Fabric })
		table.insert(l, { B, V(0.62, 0.14, 1.4), V(s * 0.8, 0.8, 0), JAUNE, M.Fabric })
	end
	return l
end
local function medaille()
	local OR, OR2 = rgb(255, 206, 74), rgb(176, 112, 22)
	return {
		{ B, V(0.1, 0.9, 0.06), V(-0.27, 0.36, -0.74), rgb(150, 22, 34), M.Fabric, nil, V(0, 0, 30) }, { B, V(0.1, 0.9, 0.06), V(0.27, 0.36, -0.74), rgb(150, 22, 34), M.Fabric, nil, V(0, 0, -30) },
		{ B, V(0.12, 0.86, 0.86), V(0, -0.22, -0.78), OR, M.Metal, Cy, FACE }, { B, V(0.14, 0.62, 0.62), V(0, -0.22, -0.79), OR2, M.Metal, Cy, FACE },
		{ B, V(0.3, 0.3, 0.06), V(0, -0.22, -0.86), OR, M.Metal, nil, V(0, 0, 45) },
	}
end
local function radioactif()
	local VERT, JAUNE, NOIR = rgb(158, 255, 46), rgb(246, 208, 40), rgb(20, 20, 18)
	local l = { { B, V(0.08, 1.2, 1.2), V(0, -0.02, -0.72), JAUNE, nil, Cy, FACE }, { B, V(0.1, 0.26, 0.26), V(0, -0.02, -0.74), NOIR, nil, Cy, FACE } }
	for k = 0, 2 do -- le trèfle
		local a = math.rad(k * 120)
		table.insert(l, { B, V(0.34, 0.3, 0.05), V(math.sin(a) * 0.36, -0.02 + math.cos(a) * 0.36, -0.76), NOIR, nil, nil, V(0, 0, -k * 120) })
		table.insert(l, { T, V(0.2, 0.1, 0.44), V((k - 1) * 0.42, 1.31, 0.1 + k % 2 * 0.2), VERT, M.Neon }) -- la crête
	end
	for _, m in { "LeftUpperArm", "RightUpperArm" } do
		local s = m == "LeftUpperArm" and -1 or 1
		for k, q in { { 0.3, 0.2, 0.3 }, { -0.1, -0.24, 0.42 }, { -0.36, 0.22, 0.24 } } do
			table.insert(l, { m, V(0.1, q[3], q[3]), V(s * 0.6, q[1], q[2]), VERT, M.Neon, nil, V(k * 20, 0, 0) })
			table.insert(l, { m, V(q[3], q[3], 0.1), V(q[2], q[1], -0.58), VERT, M.Neon, nil, V(0, 0, k * 25) })
		end
	end
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.08, 0.3, 0.26), V(s * 0.96, 0.7, -0.4), VERT, M.Neon, nil, V(20, 0, 0) })
		table.insert(l, { B, V(0.3, 0.4, 0.08), V(s * 0.9, 0.3, -0.58), VERT, M.Neon, nil, V(0, 0, s * 15) })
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
	local LAINE, REVERS, FIL = rgb(58, 74, 92), rgb(82, 102, 122), rgb(44, 56, 72)
	local l = {
		{ T, V(2.2, 0.9, 2.05), V(0, 1.35, 0), LAINE, M.Fabric }, { T, V(1.8, 0.4, 1.65), V(0, 1.95, 0), LAINE, M.Fabric }, { T, V(1.1, 0.24, 1), V(0, 2.24, 0.05), LAINE, M.Fabric },
		{ T, V(2.34, 0.42, 2.24), V(0, 0.88, -0.02), REVERS, M.Fabric }, { T, V(0.62, 0.62, 0.62), V(0.05, 2.5, 0.05), rgb(196, 186, 168), M.Fabric, Bo },
		{ T, V(0.5, 0.36, 0.05), V(0.62, 1.4, -1.04), rgb(120, 62, 50), M.Fabric, nil, V(0, 0, -8) }, -- une pièce cousue
	}
	for k = -4, 4 do -- les côtes du revers
		table.insert(l, { T, V(0.05, 0.4, 2.28), V(k * 0.26, 0.88, -0.02), FIL, M.Fabric })
	end
	return l
end
local function fete() -- un cône de travers, trop petit, tenu par un élastique
	local ROSE, JAUNE, BLEU = rgb(214, 62, 96), rgb(255, 206, 70), rgb(70, 170, 214)
	local l, pente = {}, math.rad(-12)
	for k = 0, 7 do
		local h = 1.42 + k * 0.23
		table.insert(l, { T, V(0.26, 1.34 - k * 0.165, 1.34 - k * 0.165), V(0.3 - math.sin(pente) * (k * 0.23), h, -0.05), k % 3 == 0 and JAUNE or k % 3 == 1 and ROSE or BLEU, M.Cardboard, Cy, V(0, 0, 78) })
	end
	for k, x in { -0.18, 0.02, 0.2 } do
		table.insert(l, { T, V(0.1, 0.5, 0.1), V(0.7 + x, 3.24, -0.05), ({ ROSE, JAUNE, BLEU })[k], nil, nil, V(0, 0, -x * 160 - 12) })
	end
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.05, 1.7, 0.06), V(s * 1.06, 0.55, -0.32), rgb(236, 232, 224) })
	end
	return l
end
local function scotch() -- du ruban gris en travers du front, le bout qui dépasse
	local GRIS, CLAIR = rgb(150, 152, 154), rgb(184, 186, 186)
	return {
		{ T, V(2.02, 0.34, 1.76), V(0, 1.02, -0.02), GRIS, nil, nil, V(0, 0, 4) }, { T, V(2.05, 0.06, 1.79), V(0, 1.1, -0.02), CLAIR, nil, nil, V(0, 0, 4) },
		{ T, V(0.95, 0.32, 0.05), V(-0.2, 0.98, -0.96), CLAIR, nil, nil, V(0, 0, -24) }, { T, V(0.95, 0.3, 0.05), V(-0.2, 0.98, -0.99), GRIS, nil, nil, V(0, 0, 28) },
		{ T, V(0.06, 0.34, 0.9), V(1.18, 0.98, 0.72), GRIS, nil, nil, V(0, -28, -12) }, { T, V(0.4, 0.62, 0.05), V(0.62, 0.72, -0.98), GRIS, nil, nil, V(0, 0, 10) },
	}
end
-- Les nœuds de la ramure du cerf (côté droit, depuis le centre de la tête).
local NOEUDS = { V(0.95, 1.75, 0.3), V(1.75, 2.35, 0.35), V(2.2, 3.2, 0.1), V(1.05, 2.95, 0.05), V(2.6, 2.6, 0.05), V(0.8, 1.85, -0.75) }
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
	for k, n in NOEUDS do -- une guirlande dans les bois
		for _, s in { -1, 1 } do
			table.insert(l, { T, V(0.34, 0.34, 0.34), V(n.X * s, n.Y - 0.3, n.Z - 0.12), TONS[(k + (s > 0 and 1 or 0)) % 4 + 1], M.Neon, Bo })
		end
	end
	return l
end
local function guirlande() -- arrachée à un sapin : la moitié des ampoules ne marche plus
	local VERT, MORT = rgb(38, 66, 42), rgb(64, 60, 58)
	local l, TONS = {}, { rgb(255, 80, 60), MORT, rgb(255, 200, 70), MORT, rgb(90, 200, 110), MORT }
	local CHEMIN = { { 5, 1 }, { 3, 1 }, { 2, 1 }, { 1, 1 }, { 4, 1 }, { 4, -1 }, { 1, -1 }, { 2, -1 }, { 3, -1 } }
	for k = 1, #CHEMIN - 1 do
		local a, b = NOEUDS[CHEMIN[k][1]] * V(CHEMIN[k][2], 1, 1), NOEUDS[CHEMIN[k + 1][1]] * V(CHEMIN[k + 1][2], 1, 1)
		local creux = (a + b) / 2 - V(0, 0.3 + (b - a).Magnitude * 0.12, 0.25) -- le fil pend entre deux branches
		for _, bout in { { a, creux }, { creux, b } } do
			local d = bout[2] - bout[1]
			table.insert(l, { T, V(d.Magnitude + 0.06, 0.09, 0.09), (bout[1] + bout[2]) / 2, VERT, nil, nil, V(0, math.deg(math.atan2(-d.Z, math.sqrt(d.X ^ 2 + d.Y ^ 2))) * (d.X < 0 and -1 or 1), math.deg(math.atan2(d.Y, d.X))) })
		end
		local ton = TONS[k % 6 + 1]
		table.insert(l, { T, V(0.3, 0.3, 0.3), creux - V(0, 0.16, 0), ton, ton ~= MORT and M.Neon or M.Glass, Bo })
	end
	local bas = NOEUDS[5]
	table.insert(l, { T, V(0.08, 1.3, 0.08), bas - V(0, 0.62, 0), VERT })
	table.insert(l, { T, V(0.22, 0.3, 0.14), bas - V(0, 1.35, 0), rgb(30, 28, 30) }) -- la prise, arrachée
	for k, q in { { 0.36, 24 }, { -0.36, -24 } } do -- un ruban rouge déchiré, noué au bois gauche
		table.insert(l, { T, V(0.62, 0.36, 0.1), V(-1.75 + q[1], 2.4, 0), rgb(150, 22, 30), M.Fabric, nil, V(0, 0, q[2]) })
		table.insert(l, { T, V(0.2, 0.7 + k * 0.2, 0.08), V(-1.75 + q[1] * 0.5, 1.9 - k * 0.1, 0), rgb(128, 18, 26), M.Fabric, nil, V(0, 0, q[2] * 0.6) })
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
		table.insert(l, { T, V(0.12, 0.46, 0.46), V(s * 0.45, 0.8, -0.95), rgb(236, 232, 196), M.Neon, Cy, FACE })
		table.insert(l, { T, V(0.14, 0.13, 0.13), V(s * 0.45, 0.8, -0.96), NOIR, nil, Cy, FACE })
		for k, n in NOEUDS do
			local p = V(n.X * s, n.Y, n.Z)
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

-- Motifs des sacs, dans l'unité du sac (1,1 de large, 1,2 de haut, 1 de profondeur) : { taille, place, couleur, matière, forme, rotation }. Le dos du sac est vers +Z.
local function jute()
	local CORDE, FEUILLE, TOILE = rgb(96, 66, 38), rgb(74, 98, 48), rgb(176, 142, 94)
	local l = {
		{ V(0.5, 0.2, 0.46), V(0, 0.66, 0), TOILE, M.Fabric }, { V(0.58, 0.09, 0.54), V(0, 0.68, 0), CORDE, M.Fabric }, { V(0.86, 0.2, 0.74), V(0, 0.83, 0), TOILE, M.Fabric },
		{ V(0.05, 0.36, 0.05), V(0.14, 0.5, 0.34), CORDE, M.Fabric, nil, V(-36, 0, 12) }, { V(0.05, 0.3, 0.05), V(-0.1, 0.52, 0.33), CORDE, M.Fabric, nil, V(-36, 0, -10) },
		{ V(0.04, 0.68, 0.02), V(0, -0.06, 0.51), FEUILLE }, { V(0.13, 0.24, 0.02), V(0, 0.28, 0.51), FEUILLE },
		{ V(0.3, 0.26, 0.03), V(0.36, -0.42, 0.5), rgb(128, 98, 60), M.Fabric, nil, V(0, 0, 9) },
	}
	for k = 0, 2 do
		for _, s in { -1, 1 } do
			table.insert(l, { V(0.26, 0.11, 0.02), V(s * 0.14, -0.24 + k * 0.19, 0.51), FEUILLE, nil, nil, V(0, 0, s * 38) })
		end
	end
	return l
end
local function caisse()
	local BLEU, BORD, FOND, FENTE = rgb(58, 104, 122), rgb(76, 126, 144), rgb(28, 48, 58), rgb(18, 26, 32)
	local l = { { V(1.02, 0.02, 0.92), V(0, 0.6, 0), FOND } }
	for _, s in { -1, 1 } do
		table.insert(l, { V(1.24, 0.12, 0.08), V(0, 0.6, s * 0.54), BORD }) -- le rebord
		table.insert(l, { V(0.08, 0.12, 1.16), V(s * 0.59, 0.6, 0), BORD })
		table.insert(l, { V(0.02, 0.13, 0.4), V(s * 0.555, 0.38, 0), FENTE }) -- les poignées
		table.insert(l, { V(0.05, 0.05, 0.46), V(s * 0.57, 0.47, 0), BORD })
		for k = -1, 1, 2 do
			table.insert(l, { V(0.03, 0.9, 0.08), V(s * 0.56, -0.12, k * 0.34), BORD })
		end
		table.insert(l, { V(0.08, 0.98, 0.03), V(s * 0.46, -0.08, 0.51), BORD })
	end
	for k, q in { { -0.1, 0.42, 24 }, { 0.02, 0.24, -30 }, { -0.04, 0.05, 20 }, { 0.1, -0.1, -48 } } do -- la fissure
		table.insert(l, { V(0.035, 0.24 - k * 0.015, 0.02), V(q[1], q[2], 0.51), FENTE, nil, nil, V(0, 0, q[3]) })
	end
	table.insert(l, { V(0.5, 0.13, 0.03), V(0.08, -0.3, 0.515), rgb(168, 168, 160), nil, nil, V(0, 0, 14) }) -- réparée au scotch
	table.insert(l, { V(0.12, 0.5, 0.12), V(-0.26, 0.82, 0.1), rgb(206, 160, 62), M.Metal, nil, V(0, 0, 12) }) -- ce qui dépasse
	table.insert(l, { V(0.36, 0.44, 0.07), V(0.2, 0.76, -0.12), rgb(112, 70, 40), M.Wood, nil, V(8, 0, -14) })
	table.insert(l, { V(0.26, 0.34, 0.08), V(0.2, 0.76, -0.1), rgb(168, 190, 196), nil, nil, V(8, 0, -14) })
	return l
end
local function raye()
	local NOIR, BLANC = rgb(24, 24, 28), rgb(226, 222, 212)
	local l = { { V(0.46, 0.2, 0.42), V(0, 0.66, 0), BLANC, M.Fabric }, { V(0.54, 0.09, 0.5), V(0, 0.68, 0), rgb(120, 84, 48), M.Fabric }, { V(0.8, 0.2, 0.7), V(0, 0.83, 0), NOIR, M.Fabric } }
	for k = 0, 2 do
		table.insert(l, { V(1.13, 0.2, 1.03), V(0, -0.4 + k * 0.4, 0), NOIR, M.Fabric })
	end
	return l
end
local function fleurs() -- le rideau du salon, avec ses franges
	local OR, FEUILLE = rgb(198, 150, 70), rgb(86, 104, 62)
	local l = { { V(1.14, 0.08, 1.04), V(0, 0.52, 0), OR, M.Fabric }, { V(1.14, 0.05, 1.04), V(0, -0.5, 0), OR, M.Fabric } }
	for k = -3, 3 do
		table.insert(l, { V(0.07, 0.15, 1.05), V(k * 0.165, -0.6, 0), k % 2 == 0 and OR or rgb(160, 116, 50), M.Fabric })
	end
	for _, z in { -0.2, 0.2 } do -- les anses en bois
		for _, s in { -1, 1 } do
			table.insert(l, { V(0.07, 0.4, 0.07), V(s * 0.25, 0.78, z), rgb(104, 66, 38), M.Wood, nil, V(0, 0, s * 14) })
		end
		table.insert(l, { V(0.44, 0.07, 0.07), V(0, 0.97, z), rgb(104, 66, 38), M.Wood })
	end
	-- Des roses : quatre pétales, un cœur, deux feuilles ; au dos, puis une sur chaque flanc.
	for k, q in { { -0.27, 0.24, 1 }, { 0.27, 0.05, 1.15 }, { -0.2, -0.26, 0.9 }, { 0.02, 0, 1.2, 1 }, { 0.02, 0, 1.2, -1 } } do
		local flanc, g = q[4], q[3]
		local ton = k % 2 == 0 and rgb(226, 188, 162) or rgb(206, 112, 104)
		local function coller(x, y, l1, h, couleur, tour, relief)
			table.insert(l, { flanc and V(0.02 + relief, h, l1) or V(l1, h, 0.02 + relief), flanc and V(flanc * 0.555, q[2] + y, q[1] + x) or V(q[1] + x, q[2] + y, 0.505), couleur, M.Fabric, nil, flanc and V(tour, 0, 0) or V(0, 0, tour) })
		end
		for _, s in { -1, 1 } do
			coller(s * 0.16 * g, -0.13 * g, 0.2 * g, 0.09 * g, FEUILLE, s * 30, 0)
		end
		coller(0, 0, 0.3 * g, 0.15 * g, ton, 45, 0.02)
		coller(0, 0, 0.3 * g, 0.15 * g, ton, -45, 0.024)
		coller(0, 0, 0.26 * g, 0.12 * g, ton, 0, 0.03)
		coller(0, 0, 0.1 * g, 0.1 * g, rgb(120, 40, 44), 45, 0.045)
	end
	return l
end

C.Onglets = { { "skins", "Skins" }, { "accessoires", "Accessoires" }, { "sacs", "Sacs" }, { "emotes", "Emotes" }, { "effets", "Effets, titres" }, { "animations", "Animations" }, { "pratique", "Pratique" }, { "robux", "Robux" } }

-- slot : une seule chose équipée par emplacement. passe : offert à ceux qui ont ce Game Pass, invendable en pièces.
C.Articles = {
	{ id = "pelage_nuit", onglet = "skins", nom = "Raton minuit", prix = 250, slot = "pelage", couleur = rgb(44, 40, 66), effet = "Pelage de ton raton" },
	{ id = "pelage_miel", onglet = "skins", nom = "Raton miel", prix = 250, slot = "pelage", couleur = rgb(204, 142, 62), effet = "Pelage de ton raton" },
	{ id = "pelage_rose", onglet = "skins", nom = "Raton bonbon", prix = 400, slot = "pelage", couleur = rgb(232, 120, 176), effet = "Pelage de ton raton" },
	{ id = "pelage_toxique", onglet = "skins", nom = "Raton radioactif", prix = 900, slot = "pelage", couleur = rgb(108, 168, 40), clair = 0.35, ventre = rgb(196, 236, 120), nuit = rgb(28, 42, 22), costume = radioactif, effet = "Il brille à la décharge, pas en partie" }, -- l'ancien « Raton toxique » : même identifiant, ceux qui l'ont le gardent
	{ id = "pelage_or", onglet = "skins", nom = "Raton doré", prix = 3000, slot = "pelage", couleur = rgb(232, 170, 44), matiere = M.Metal, clair = 0.3, ventre = rgb(255, 226, 146), nuit = rgb(96, 58, 16), costume = medaille, effet = "Pour ceux qui ont tout volé" },
	{ id = "tenue_eboueur", onglet = "skins", nom = "Gilet d'éboueur", prix = 300, slot = "tenue", costume = gilet, dessin = "gilet", effet = "Se porte par-dessus ton pelage" },
	{ id = "tete_carton", onglet = "skins", nom = "Carton sur la tête", prix = 450, slot = "tete", costume = carton, dessin = "carton", effet = "Personne ici. Juste un carton." },
	{ id = "pelage_galaxie", onglet = "skins", nom = "Raton galaxie", passe = "fourrures", slot = "pelage", couleur = rgb(112, 58, 214), effet = "Avec la Garde-robe" },
	{ id = "cerf_cendre", onglet = "skins", nom = "Cerf de cendre", prix = 350, slot = "cerf", couleur = rgb(84, 82, 92), chemise = rgb(52, 58, 74), effet = "Quand tu es le cerf" },
	{ id = "cerf_blanc", onglet = "skins", nom = "Cerf blanc", prix = 700, slot = "cerf", couleur = rgb(214, 208, 214), chemise = rgb(96, 30, 130), effet = "Quand tu es le cerf" },
	{ id = "cerf_noel", onglet = "skins", nom = "Rodolf", prix = 600, slot = "cerf", couleur = rgb(124, 82, 52), chemise = rgb(30, 92, 56), costume = renne, effet = "Quand tu es le cerf : joyeux Noël" },
	{ id = "cerf_hante", onglet = "skins", nom = "Bûcheron hanté", prix = 1200, slot = "cerf", couleur = rgb(74, 68, 62), chemise = rgb(118, 62, 44), costume = hante, effet = "Quand tu es le cerf : il ne cligne jamais" },
	{ id = "cerf_demon", onglet = "skins", nom = "Cerf des braises", passe = "fourrures", slot = "cerf", couleur = rgb(34, 24, 28), chemise = rgb(214, 74, 16), effet = "Avec la Garde-robe" },

	{ id = "chapeau_haut", onglet = "accessoires", nom = "Haut-de-forme", prix = 150, slot = "tete", effet = "Sur ta tête, partout" },
	{ id = "couronne", onglet = "accessoires", nom = "Couronne", prix = 800, slot = "tete", effet = "Roi des poubelles" },
	{ id = "casserole", onglet = "accessoires", nom = "Casque passoire", prix = 120, slot = "tete", effet = "Protection symbolique" },
	{ id = "couvercle", onglet = "accessoires", nom = "Couvercle", passe = "collection", slot = "tete", costume = couvercle, dessin = "couvercle", effet = "Avec le Pack Collectionneur" },
	{ id = "lunettes", onglet = "accessoires", nom = "Lunettes noires", prix = 100, slot = "visage", effet = "Sur ton nez, partout" },
	{ id = "bonnet", onglet = "accessoires", nom = "Bonnet trop bas", prix = 130, slot = "tete", costume = bonnet, dessin = "bonnet", effet = "Cambrioleur mal réveillé" },
	{ id = "chapeau_fete", onglet = "accessoires", nom = "Chapeau de fête", prix = 90, slot = "tete", costume = fete, dessin = "cone", effet = "Bon anniversaire. Cours." },
	{ id = "scotch", onglet = "accessoires", nom = "Bandeau de scotch", prix = 60, slot = "tete", costume = scotch, dessin = "scotch", effet = "Ça tient. À peu près." },
	{ id = "bois_guirlande", onglet = "accessoires", nom = "Guirlande abîmée", prix = 250, slot = "coiffe", costume = guirlande, dessin = "ampoule", effet = "Dans les bois du cerf" },
	{ id = "bois_noel", onglet = "accessoires", nom = "Bonnet de Noël", prix = 350, slot = "coiffe", costume = noel, dessin = "noel", effet = "Sur la tête du cerf" },
	{ id = "poele", onglet = "accessoires", nom = "Poêle en fonte", prix = 300, slot = "arme", effet = "Remplace la hache du cerf" },

	{ id = "sac_jute", onglet = "sacs", nom = "Butin de ferme", prix = 180, slot = "sac", couleur = rgb(176, 142, 94), motif = jute, effet = "Toile de jute, cordon et feuilles" },
	{ id = "sac_caisse", onglet = "sacs", nom = "Bac fissuré", prix = 250, slot = "sac", couleur = rgb(58, 104, 122), matiere = M.SmoothPlastic, motif = caisse, effet = "Trouvé à la déchetterie" },
	{ id = "sac_raye", onglet = "sacs", nom = "Le Classique", prix = 220, slot = "sac", couleur = rgb(226, 222, 212), motif = raye, effet = "Rayé, comme dans les films" },
	{ id = "sac_fleurs", onglet = "sacs", nom = "Rideau du salon", prix = 420, slot = "sac", couleur = rgb(116, 44, 46), motif = fleurs, effet = "Il ne manquera à personne" },
	{ id = "sac_poubelle", onglet = "sacs", nom = "Sac-poubelle", prix = 80, slot = "sac", couleur = rgb(34, 30, 42), effet = "Couleur de ton sac de butin" },
	{ id = "sac_violet", onglet = "sacs", nom = "Sac violet", prix = 200, slot = "sac", couleur = rgb(140, 60, 220), effet = "Couleur de ton sac de butin" },
	{ id = "sac_or", onglet = "sacs", nom = "Sac doré", prix = 500, slot = "sac", couleur = rgb(240, 184, 60), matiere = Enum.Material.Metal, effet = "Discrétion zéro" },

	{ id = "emote_salut", onglet = "emotes", nom = "Coucou", prix = 80, slot = "emote", anim = 507770239, effet = "Touche B" },
	{ id = "emote_rire", onglet = "emotes", nom = "Fou rire", prix = 120, slot = "emote", anim = 507770818, effet = "Touche B" },
	{ id = "emote_hourra", onglet = "emotes", nom = "Hourra", prix = 120, slot = "emote", anim = 507770677, effet = "Touche B" },
	{ id = "emote_montre", onglet = "emotes", nom = "C'est lui !", prix = 100, slot = "emote", anim = 507770453, effet = "Touche B" },
	{ id = "emote_triste", onglet = "emotes", nom = "Gros chagrin", prix = 200, slot = "emote", geste = "triste", effet = "Touche B : de vraies larmes" },
	{ id = "emote_tremousse", onglet = "emotes", nom = "Trémoussement", prix = 300, slot = "emote", geste = "tremousse", effet = "Touche B" },
	{ id = "emote_danse2", onglet = "emotes", nom = "Danse du bac", prix = 250, slot = "emote", anim = 507776043, boucle = true, effet = "Touche B" },
	{ id = "emote_danse3", onglet = "emotes", nom = "Danse du butin", prix = 350, slot = "emote", anim = 507777268, boucle = true, effet = "Touche B" },

	-- Visibles à la décharge et sur le podium, jamais pendant la partie : ils trahiraient les ratons.
	{ id = "effet_mouches", onglet = "effets", nom = "Nuage de mouches", prix = 150, slot = "effet", couleur = rgb(20, 18, 24), effet = "À la décharge" },
	{ id = "effet_etincelles", onglet = "effets", nom = "Étincelles violettes", prix = 300, slot = "effet", couleur = rgb(178, 96, 255), lumineux = true, effet = "À la décharge" },
	{ id = "effet_braises", onglet = "effets", nom = "Braises", prix = 450, slot = "effet", couleur = rgb(255, 96, 30), lumineux = true, effet = "À la décharge" },
	{ id = "effet_billets", onglet = "effets", nom = "Pluie de billets", prix = 700, slot = "effet", couleur = rgb(96, 214, 100), effet = "À la décharge" },

	{ id = "effet_miettes", onglet = "effets", nom = "Miettes de biscuit", prix = 120, slot = "effet", couleur = rgb(214, 160, 92), anime = "miettes", effet = "À la décharge" },
	{ id = "effet_cendres", onglet = "effets", nom = "Cendres du grenier", prix = 180, slot = "effet", couleur = rgb(134, 130, 128), fumee = true, effet = "À la décharge" },
	{ id = "effet_statique", onglet = "effets", nom = "Électricité statique", prix = 350, slot = "effet", couleur = rgb(150, 220, 255), anime = "statique", effet = "À la décharge" },
	{ id = "effet_vertige", onglet = "effets", nom = "Étoiles du choc", prix = 400, slot = "effet", couleur = rgb(255, 208, 74), anime = "vertige", effet = "À la décharge" },
	{ id = "effet_etoiles", onglet = "effets", nom = "Poussière d'étoiles", passe = "fourrures", slot = "effet", couleur = rgb(255, 214, 120), lumineux = true, effet = "Avec la Garde-robe" },
	{ id = "titre_butin", onglet = "effets", nom = "Maître du butin", passe = "collection", slot = "titre", dessin = "sac", effet = "Titre : à la décharge et en fin de partie" },
	{ id = "titre_cauchemar", onglet = "effets", nom = "Cauchemar des bois", passe = "collection", slot = "titre", dessin = "cerf", effet = "Titre : à la décharge et en fin de partie" },

	-- Mouvements seulement : la vitesse ne change pas. { repos, marche, course } du catalogue officiel Roblox.
	{ id = "allure_pointe", onglet = "animations", nom = "Pointe des pattes", prix = 300, slot = "demarche", allure = "pointe", effet = "Faux furtif : même vitesse, même bruit" },
	{ id = "allure_lourd", onglet = "animations", nom = "Dandinement lourd", prix = 300, slot = "demarche", allure = "lourd", effet = "Même vitesse, l'air plus fatigué" },
	{ id = "allure_pantin", onglet = "animations", nom = "Pantin de bois", prix = 350, slot = "demarche", allure = "pantin", effet = "Raide comme un piquet, même vitesse" },
	{ id = "allure_boite", onglet = "animations", nom = "Survivant", prix = 250, slot = "demarche", allure = "boite", effet = "Il boite, mais ne ralentit pas" },
	{ id = "allure_zombie", onglet = "animations", nom = "Démarche zombie", prix = 400, slot = "demarche", anims = { 616158929, 616168032, 616163682 }, effet = "Repos, marche et course" },
	{ id = "allure_ninja", onglet = "animations", nom = "Démarche ninja", prix = 500, slot = "demarche", anims = { 656117400, 656121766, 656118852 }, effet = "Repos, marche et course" },
	{ id = "allure_robot", onglet = "animations", nom = "Démarche robot", prix = 400, slot = "demarche", anims = { 616088211, 616095330, 616091570 }, effet = "Repos, marche et course" },
	{ id = "allure_cartoon", onglet = "animations", nom = "Démarche cartoon", prix = 450, slot = "demarche", anims = { 742637544, 742640026, 742638842 }, effet = "Repos, marche et course" },

	{ id = "chaussettes", onglet = "pratique", nom = "Chaussettes", prix = 60, conso = true, effet = "Raton : tes pas s'entendent 40 % moins loin" },
	{ id = "energie", onglet = "pratique", nom = "Boisson volée", prix = 50, conso = true, effet = "Raton : tu cours 40 % plus longtemps" },
	{ id = "fromage", onglet = "pratique", nom = "Fromage", prix = 60, conso = true, effet = "Raton (touche H) : rend un cœur" },
	{ id = "crochet", onglet = "pratique", nom = "Crochet", prix = 120, conso = true, effet = "Raton : ouvre ta propre cage, une fois" },
	{ id = "boule", onglet = "pratique", nom = "Boule puante", prix = 90, conso = true, effet = "Raton (touche T) : le cerf s'étouffe 2 s" },
	{ id = "cafe", onglet = "pratique", nom = "Café noir", prix = 60, conso = true, effet = "Cerf : réveillé 3 s plus tôt" },
	{ id = "ticket", onglet = "pratique", nom = "Rôle : le cerf", prix = 400, conso = true, effet = "Tu es le cerf à la prochaine partie" },
}
-- Rareté : seulement l'allure et le prix, jamais un avantage. Les consommables n'en ont pas.
C.Raretes = { { "COMMUN", rgb(150, 146, 156) }, { "RARE", rgb(74, 140, 214) }, { "ÉPIQUE", rgb(160, 84, 255) }, { "LÉGENDAIRE", rgb(255, 184, 74) } }
function C.rarete(a)
	return not a.conso and C.Raretes[(a.passe or a.prix >= 700) and 4 or a.prix >= 400 and 3 or a.prix >= 200 and 2 or 1] or nil
end
C.Essai = { pelage = true, tete = true, visage = true, effet = true, demarche = true, emote = true, tenue = true, sac = true } -- ce qui se voit sur la place
-- Teint un corps et lui met son costume. accrocher(corps, { membre }, propriétés, décalage, dossier) : celui du serveur soude, celui des portraits pose.
local RATON = { Head = V(1.08, 1.1, 1.08), UpperTorso = V(2.32, 1.59, 1.17), LeftUpperArm = V(1.21, 1.16, 1.17), RightUpperArm = V(1.21, 1.16, 1.17) }
function C.costumer(corps, a, accrocher, enJeu)
	local bois = a.slot == "cerf" or a.slot == "coiffe"
	if a.slot == "pelage" or a.slot == "cerf" then
		for _, p in corps:GetDescendants() do
			if p:IsA("BasePart") then
				local pelage, chemise = p:GetAttribute("Pelage"), a.chemise and p:GetAttribute("Chemise")
				if pelage then
					p.Color = a.couleur:Lerp(Color3.new(1, 1, 1), pelage * (a.clair or 1))
					p.Material = a.matiere or p.Material
				elseif chemise then
					p.Color = a.chemise:Lerp(Color3.new(), chemise)
				elseif a.ventre and p.Color == rgb(232, 228, 238) then -- le ventre et les joues, puis le masque et les pattes
					p.Color = a.ventre
				elseif a.nuit and p.Color == rgb(26, 23, 32) then
					p.Color = a.nuit
				end
			end
		end
	end
	for _, q in a.costume and a.costume() or {} do
		local membre = corps:FindFirstChild(q[1])
		if membre then
			local e, r = bois and Vector3.one or membre.Size / RATON[q[1]], q[7] or Vector3.zero
			local k = (e.X + e.Y + e.Z) / 3 -- la place suit chaque axe, la taille garde ses proportions quand la pièce est tournée
			local matiere = q[5] or M.SmoothPlastic
			accrocher(corps, { q[1] }, { Name = "Costume", Size = q[7] and q[2] * k or q[2] * e, Color = q[4], Material = enJeu and not bois and matiere == M.Neon and M.SmoothPlastic or matiere, Shape = q[6] or Enum.PartType.Block, CastShadow = false },
				CFrame.new(q[3] * e) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)), "Accessoires")
		end
	end
end
-- Un sac de butin sur le dos, de côté `t` : la poche, puis son motif.
function C.poserSac(corps, a, t, accrocher, dossier)
	local dos = corps.UpperTorso.Size.Z / 2 + t / 2
	local function mettre(nom, taille, place, couleur, matiere, forme, r)
		r = r or Vector3.zero
		return accrocher(corps, { B }, { Name = nom, Size = taille * t, Color = couleur, Material = matiere or M.SmoothPlastic, Shape = forme or Enum.PartType.Block }, CFrame.new(place * t + V(0, 0, dos)) * CFrame.Angles(math.rad(r.X), math.rad(r.Y), math.rad(r.Z)), dossier)
	end
	mettre("Poche", V(1.1, 1.2, 1), Vector3.zero, a and a.couleur or rgb(156, 104, 58), a and a.matiere or M.Fabric)
	for _, q in a and a.motif and a.motif() or {} do
		mettre("Motif", q[1], q[2], q[3], q[4], q[5], q[6])
	end
end
-- Tout ce qu'un joueur a équipé, sur le corps de son rôle.
function C.vetir(corps, role, equipe, accrocher, enJeu)
	for _, id in equipe do
		local a = C.ParId[id]
		if a and (a.costume or a.slot == "pelage" or a.slot == "cerf") and (a.slot == "cerf" or a.slot == "coiffe") == (role == "proprio") then
			C.costumer(corps, a, accrocher, enJeu)
		end
	end
end
C.ParId = {}
for _, a in C.Articles do
	C.ParId[a.id] = a
end
return C
