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
local function medaille()
	local OR, OR2 = rgb(255, 206, 74), rgb(176, 112, 22)
	return {
		{ B, V(0.2, 0.9, 0.06), V(-0.27, 0.36, -0.74), rgb(108, 44, 168), M.Fabric, nil, V(0, 0, 30) }, { B, V(0.2, 0.9, 0.06), V(0.27, 0.36, -0.74), rgb(108, 44, 168), M.Fabric, nil, V(0, 0, -30) },
		{ B, V(0.12, 0.86, 0.86), V(0, -0.22, -0.78), OR, M.Metal, Cy, FACE }, { B, V(0.14, 0.62, 0.62), V(0, -0.22, -0.79), OR2, M.Metal, Cy, FACE },
		{ B, V(0.3, 0.3, 0.06), V(0, -0.22, -0.86), OR, M.Metal, nil, V(0, 0, 45) },
	}
end
local function radioactif() -- le trèfle, noir sur le ventre, et quelques touffes qui brillent
	local VERT, NOIR = rgb(158, 255, 46), rgb(14, 26, 12)
	local l = { { B, V(0.1, 0.3, 0.3), V(0, -0.02, -0.72), NOIR, nil, Cy, FACE } }
	for k = 0, 2 do
		local a = math.rad(k * 120)
		table.insert(l, { B, V(0.34, 0.2, 0.06), V(math.sin(a) * 0.32, -0.02 + math.cos(a) * 0.32, -0.72), NOIR, nil, nil, V(0, 0, -k * 120) })
		table.insert(l, { B, V(0.5, 0.2, 0.06), V(math.sin(a) * 0.5, -0.02 + math.cos(a) * 0.5, -0.72), NOIR, nil, nil, V(0, 0, -k * 120) })
		table.insert(l, { T, V(0.2, 0.1, 0.44), V((k - 1) * 0.42, 1.31, 0.1 + k % 2 * 0.2), VERT, M.Neon }) -- la crête
	end
	for _, s in { -1, 1 } do
		table.insert(l, { T, V(0.08, 0.3, 0.26), V(s * 0.96, 0.7, -0.4), VERT, M.Neon, nil, V(20, 0, 0) })
		table.insert(l, { s < 0 and "LeftUpperArm" or "RightUpperArm", V(0.1, 0.34, 0.34), V(s * 0.6, 0.2, 0), VERT, M.Neon, nil, V(24, 0, 0) })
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
local function fil(l, chemin, couleur, epais) -- un câble qui pend de nœud en nœud ; renvoie le creux de chaque portée
	local creux = {}
	for k = 1, #chemin - 1 do
		local a, b = NOEUDS[chemin[k][1]] * V(chemin[k][2], 1, 1), NOEUDS[chemin[k + 1][1]] * V(chemin[k + 1][2], 1, 1)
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
	for k, n in NOEUDS do
		for _, s in { -1, 1 } do
			table.insert(l, { T, V(0.32, 0.32, 0.32), V(n.X * s, n.Y - 0.28, n.Z - 0.14), TONS[(k + (s > 0 and 1 or 0)) % 4 + 1], M.Neon, Bo })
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
		table.insert(l, { T, V(0.12, 0.46, 0.46), V(s * 0.45, 0.8, -0.95), rgb(196, 255, 226), M.Neon, Cy, FACE })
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

C.Onglets = { { "skins", "Skins" }, { "accessoires", "Accessoires" }, { "sacs", "Sacs" }, { "emotes", "Emotes" }, { "effets", "Effets, titres" }, { "animations", "Animations" }, { "pratique", "Pratique" }, { "robux", "Robux" } }

-- slot : une seule chose équipée par emplacement. passe : offert à ceux qui ont ce Game Pass, invendable en pièces. rang : offert à ce rang.
C.Articles = {
	{ id = "pelage_nuit", onglet = "skins", nom = "Raton minuit", prix = 250, slot = "pelage", couleur = rgb(44, 40, 66), effet = "Pelage de ton raton" },
	{ id = "pelage_miel", onglet = "skins", nom = "Raton miel", prix = 250, slot = "pelage", couleur = rgb(204, 142, 62), effet = "Pelage de ton raton" },
	{ id = "pelage_rose", onglet = "skins", nom = "Raton bonbon", prix = 400, slot = "pelage", couleur = rgb(232, 120, 176), effet = "Pelage de ton raton" },
	{ id = "pelage_toxique", onglet = "skins", nom = "Raton radioactif", prix = 900, slot = "pelage", couleur = rgb(84, 214, 26), clair = 0.16, ventre = rgb(122, 240, 44), nuit = rgb(18, 66, 14), costume = radioactif, effet = "Il brille à la décharge, pas en partie" }, -- l'ancien « Raton toxique » : même identifiant, ceux qui l'ont le gardent
	{ id = "pelage_or", onglet = "skins", nom = "Raton doré", prix = 3000, slot = "pelage", couleur = rgb(238, 178, 52), matiere = M.Metal, clair = 0.18, ventre = rgb(250, 208, 96), nuit = rgb(172, 112, 28), costume = medaille, effet = "Pour ceux qui ont tout volé" },
	{ id = "tenue_eboueur", onglet = "skins", nom = "Gilet d'éboueur", prix = 300, slot = "tenue", costume = gilet, dessin = "gilet", effet = "Se porte par-dessus ton pelage" },
	{ id = "tete_carton", onglet = "skins", nom = "Carton sur la tête", prix = 450, slot = "tete", costume = carton, dessin = "carton", effet = "Personne ici. Juste un carton." },
	{ id = "pelage_galaxie", onglet = "skins", nom = "Raton galaxie", passe = "fourrures", slot = "pelage", couleur = rgb(112, 58, 214), effet = "Avec la Garde-robe" },
	{ id = "cerf_cendre", onglet = "skins", nom = "Cerf de cendre", prix = 350, slot = "cerf", couleur = rgb(84, 82, 92), chemise = rgb(52, 58, 74), effet = "Quand tu es le cerf" },
	{ id = "cerf_vert", onglet = "skins", nom = "Bûcheron vert", prix = 200, slot = "cerf", couleur = rgb(92, 58, 42), chemise = rgb(22, 92, 40), effet = "Quand tu es le cerf" },
	{ id = "cerf_blanc", onglet = "skins", nom = "Cerf blanc", prix = 700, slot = "cerf", couleur = rgb(214, 208, 214), chemise = rgb(96, 30, 130), effet = "Quand tu es le cerf" },
	{ id = "cerf_noel", onglet = "skins", nom = "Rodolf", prix = 600, slot = "cerf", couleur = rgb(124, 82, 52), chemise = rgb(30, 92, 56), costume = renne, effet = "Quand tu es le cerf : joyeux Noël" },
	{ id = "cerf_hante", onglet = "skins", nom = "Bûcheron hanté", prix = 1200, slot = "cerf", couleur = rgb(74, 68, 62), chemise = rgb(118, 62, 44), costume = hante, effet = "Quand tu es le cerf : il ne cligne jamais" },
	{ id = "cerf_demon", onglet = "skins", nom = "Cerf des braises", passe = "fourrures", slot = "cerf", couleur = rgb(34, 24, 28), chemise = rgb(214, 74, 16), effet = "Avec la Garde-robe" },

	{ id = "chapeau_haut", onglet = "accessoires", nom = "Haut-de-forme", prix = 150, slot = "tete", effet = "Sur ta tête, partout" },
	{ id = "couronne", onglet = "accessoires", nom = "Couronne", prix = 800, slot = "tete", effet = "Roi des poubelles" },
	{ id = "casserole", onglet = "accessoires", nom = "Casque passoire", prix = 120, slot = "tete", costume = passoire, effet = "Protection symbolique" },
	{ id = "couvercle", onglet = "accessoires", nom = "Couvercle", passe = "collection", slot = "tete", costume = couvercle, dessin = "couvercle", effet = "Avec le Pack Collectionneur" },
	{ id = "lunettes", onglet = "accessoires", nom = "Lunettes noires", prix = 100, slot = "visage", effet = "Sur ton nez, partout" },
	{ id = "bonnet", onglet = "accessoires", nom = "Bonnet trop bas", prix = 130, slot = "tete", costume = bonnet, dessin = "bonnet", effet = "Cambrioleur mal réveillé" },
	{ id = "chapeau_fete", onglet = "accessoires", nom = "Chapeau de fête", prix = 90, slot = "tete", costume = fete, dessin = "cone", effet = "Bon anniversaire. Cours." },
	{ id = "bois_guirlande", onglet = "accessoires", nom = "Guirlande abîmée", prix = 250, slot = "coiffe", costume = guirlande, dessin = "ampoule", effet = "Dans les bois du cerf" },
	{ id = "bois_noel", onglet = "accessoires", nom = "Bonnet de Noël", prix = 350, slot = "coiffe", costume = noel, dessin = "noel", effet = "Sur la tête du cerf" },
	{ id = "poele", onglet = "accessoires", nom = "Poêle en fonte", prix = 300, slot = "arme", effet = "Remplace la hache du cerf" },

	{ id = "sac_jute", onglet = "sacs", nom = "Butin de ferme", prix = 180, slot = "sac", couleur = rgb(190, 158, 108), motif = jute, effet = "Toile de jute et bretelles de cuir" },
	{ id = "sac_caisse", onglet = "sacs", nom = "Casier à bouteilles", prix = 250, slot = "sac", couleur = rgb(38, 102, 192), matiere = M.SmoothPlastic, motif = caisse, effet = "Emprunté à la supérette" },
	{ id = "sac_raye", onglet = "sacs", nom = "Sac rayé", prix = 220, slot = "sac", couleur = rgb(226, 222, 212), motif = raye, effet = "Rayé, comme dans les films" },
	{ id = "sac_fleurs", onglet = "sacs", nom = "Cartable fleuri", prix = 420, slot = "sac", couleur = rgb(44, 104, 142), motif = fleurs, effet = "Quelqu'un le cherche encore" },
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

	{ id = "chaussettes", onglet = "pratique", nom = "Chaussettes", prix = 60, conso = true, effet = "Raton : tes pas s'entendent 40 % moins loin" },
	{ id = "energie", onglet = "pratique", nom = "Boisson volée", prix = 50, conso = true, effet = "Raton : tu cours 40 % plus longtemps" },
	{ id = "fromage", onglet = "pratique", nom = "Fromage", prix = 60, conso = true, effet = "Raton (touche H) : rend un cœur" },
	{ id = "crochet", onglet = "pratique", nom = "Crochet", prix = 120, conso = true, effet = "Raton : ouvre ta propre cage, une fois" },
	{ id = "boule", onglet = "pratique", nom = "Boule puante", prix = 90, conso = true, effet = "Raton (touche T) : le chasseur s'étouffe 2 s" },
	{ id = "cafe", onglet = "pratique", nom = "Café noir", prix = 60, conso = true, effet = "Chasseur : réveillé 3 s plus tôt" },
	{ id = "ticket", onglet = "pratique", nom = "Rôle : le chasseur", prix = 400, conso = true, effet = "Tu es le chasseur à la prochaine partie" },
}
-- Rareté : seulement l'allure et le prix, jamais un avantage. Les consommables n'en ont pas.
C.Raretes = { { "COMMUN", rgb(150, 146, 156) }, { "RARE", rgb(74, 140, 214) }, { "ÉPIQUE", rgb(160, 84, 255) }, { "LÉGENDAIRE", rgb(255, 184, 74) } }
function C.rarete(a)
	return not a.conso and C.Raretes[a.rang and (a.rang > 6 and 4 or a.rang > 4 and 3 or 2) or (a.passe or a.prix >= 700) and 4 or a.prix >= 400 and 3 or a.prix >= 200 and 2 or 1] or nil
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
		if membre and not (q[8] and corps:GetAttribute("Coiffe")) then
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
	corps:SetAttribute("Coiffe", equipe.tete) -- un vrai chapeau remplace le casque du gilet
	if corps:GetAttribute("Chasseur") then
		return -- l'armure et la créature n'ont ni bois ni chemise : les skins du cerf restent au vestiaire
	end
	for _, id in equipe do
		local a = C.ParId[id]
		if a and (a.costume or a.slot == "pelage" or a.slot == "cerf") and (a.slot == "cerf" or a.slot == "coiffe") == (role == "proprio") then
			C.costumer(corps, a, accrocher, enJeu)
		end
	end
end
-- Le corps d'un chasseur : { ce que deviennent les membres : { échelle, couleur, matière }, costume, haut du crâne, hauteur des yeux, manche et gant vus à la première personne }.
local FER, OS = { V(0.96, 1, 0.96), rgb(84, 88, 100), M.Metal }, { V(0.42, 1.04, 0.44), rgb(48, 38, 32), M.Fabric }
C.Chasseurs = {
	chevalier = { membres = { UpperTorso = FER, LowerTorso = FER, Arm = FER, Leg = FER, Hand = FER, Foot = FER }, costume = armure, sommet = 1.9, visage = 0.5, manche = rgb(142, 146, 156), gants = rgb(82, 84, 94) },
	creature = { membres = { UpperTorso = { V(0.52, 1, 0.56), OS[2], M.Fabric }, LowerTorso = { V(0.5, 1.5, 0.56), OS[2], M.Fabric }, Arm = OS, Leg = OS, Hand = { V(0.42, 0.9, 0.44), OS[2], M.Fabric }, Foot = { V(0.6, 0.9, 0.9), OS[2], M.Fabric } }, costume = difforme, sommet = 3.1, visage = 1.8, manche = OS[2], gants = rgb(74, 60, 50) },
}
function C.deguiser(corps, id, accrocher)
	local d = C.Chasseurs[id]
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
C.ParId = {}
for _, a in C.Articles do
	C.ParId[a.id] = a
end
return C
