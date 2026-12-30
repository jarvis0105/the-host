-- Trash Bandits — lecture et écriture des sauvegardes. À mettre dans ServerScriptService (ModuleScript nommé Sauvegarde).
-- Un seul serveur à la fois tient la fiche d'un joueur (verrou) : passer d'un serveur à l'autre ne peut ni dupliquer ni perdre des pièces.
-- `magasin` est passé en argument : les tests utilisent un faux magasin.
local S = {}
S.BAIL = 150 -- secondes : au-delà, le verrou d'un serveur planté ne compte plus (les serveurs vivants le renouvellent toutes les minutes)

-- Renvoie la fiche ; nil si un autre serveur la tient encore ou si Roblox ne répond pas ; « neuve » en second si elle vient d'être créée.
function S.prendre(magasin, cle, serveur, userId)
	local fiche
	local ok, err = pcall(function()
		magasin:UpdateAsync(cle, function(d)
			fiche = nil -- la fonction peut être rappelée
			d = d or {}
			local v = d.verrou
			if v and v.serveur ~= serveur and os.time() - v.heure < S.BAIL then
				return nil -- on n'écrit rien
			end
			d.verrou = { serveur = serveur, heure = os.time() }
			fiche = d
			return d, { userId }
		end)
	end)
	if not ok then
		warn("Chargement raté : " .. tostring(err))
		return nil
	end
	return fiche
end

-- Écrit la fiche si ce serveur la tient toujours. liberer : le joueur s'en va, le prochain serveur peut la prendre.
function S.ecrire(magasin, cle, serveur, userId, fiche, liberer)
	local ecrit = false
	local ok, err = pcall(function()
		magasin:UpdateAsync(cle, function(d)
			ecrit = false
			if not (d and d.verrou and d.verrou.serveur == serveur) then
				return nil
			end
			local n = table.clone(fiche)
			n.verrou = not liberer and { serveur = serveur, heure = os.time() } or nil
			ecrit = true
			return n, { userId }
		end)
	end)
	if not ok then
		warn("Sauvegarde ratée : " .. tostring(err))
	end
	return ok and ecrit
end

---------------------------------------------------------------- Du décor, rangé ici faute de place dans Hub.luau (200 000 caractères au plus) : l'ascenseur des Backrooms, les boiseries et le plafond du manoir.
local D = {}
-- Les boiseries du manoir : matières de Roblox, un même module sur chaque mur (lambris, cimaise, panneaux en relief, corniche).
D.BOISERIES = { -- mur : l'enduit ; bois : lambris et moulures ; sol : le parquet ; haut : le plafond ; tapis et son filet
	-- Le séjour : un couloir de grand hôtel. Trois valeurs franches, crème, bois presque noir, rouge ; `cadre` : les moulures dorées, `bord` : la bordure des tapis.
	sejour = { mur = { 158, 124, 80 }, bois = { 40, 25, 19 }, sol = { 50, 36, 29 }, haut = { 40, 28, 22 }, poutre = { 44, 28, 21 }, brique = { 74, 48, 38 }, tapis = { 150, 30, 20 }, filet = { 44, 26, 21 }, cadre = { 112, 72, 36 }, bord = { 152, 134, 102 } },
	bibliotheque = { mur = { 62, 68, 79 }, bois = { 64, 44, 35 }, sol = { 86, 66, 53 }, haut = { 44, 37, 33 }, tapis = { 52, 60, 82 }, filet = { 86, 74, 52 } },
	reception = { mur = { 96, 88, 76 }, bois = { 64, 48, 41 }, sol = { 76, 62, 53 }, haut = { 66, 61, 55 }, tapis = { 58, 28, 36 }, filet = { 92, 74, 46 } },
}
function D.boiser(maison, o, S)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local d, T, evite, appliques, tapis, mouilles = maison.dossier, {}, {}, 0, {}, {}
	for nom, c in D.BOISERIES[maison.plan] do
		T[nom] = type(c) == "table" and C(c[1], c[2], c[3]) or c
	end
	local MURS = { papier_bleu = true, papier_bleu_linteau = true, enduit_creme = true, enduit_creme_linteau = true, enduit = true, linteau = true }
	local BOIS = { lambris = true, lambris_sombre = true, lambris_creme = true, poteau = true, poutre = true, balustrade_bois = true }
	local function b(taille, cf, couleur, matiere)
		local p = o.bloc(d, taille, Vector3.zero, couleur, matiere, "Boiserie")
		p.CFrame, p.CanCollide, p.CastShadow = cf, false, taille.Magnitude > 12
		p:SetAttribute("Franc", T.cadre and true)
		return p
	end
	local function nu(p, couleur, matiere) -- la forme sculptée reste, son image s'en va
		p.TextureID, p.Color, p.Material = "", couleur, matiere
		p:RemoveTag("Relief")
		p:SetAttribute("Nu", true)
		p:SetAttribute("Franc", T.cadre and true)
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
		if MURS[piece or ""] and T.cadre then
			p:Destroy() -- le mur est juste derrière, à la bonne couleur
		elseif MURS[piece or ""] then
			nu(p, T.mur, M.Plaster)
		elseif BOIS[piece or ""] then
			nu(p, piece == "poutre" and T.poutre or T.bois, M.Wood) -- au séjour, des poutres plus claires que les planches : le plafond se lit
		elseif piece == "foyer" and T.brique then
			nu(p, T.brique, M.Brick) -- la cheminée : de la brique brune, plus de pierre grise au milieu du bois
		elseif piece == "sol" then
			p:Destroy() -- le vrai plancher est juste dessous
		elseif piece == "tapis" or piece == "tapis_rosace" then
			local r, l, h = p.CFrame:VectorToWorldSpace(V(p.Size.X, 0, 0)), p.CFrame:VectorToWorldSpace(V(0, 0, p.Size.Z)), p.CFrame:VectorToWorldSpace(V(0, p.Size.Y, 0))
			local x, z = math.abs(r.X) + math.abs(l.X) + math.abs(h.X), math.abs(r.Z) + math.abs(l.Z) + math.abs(h.Z)
			if T.cadre then -- presque d'un mur à l'autre
				x, z = x < 8 and x * 1.6 or x, z < 8 and z * 1.6 or z
			end
			table.insert(tapis, { p.Position, x, z })
			p:Destroy()
		elseif p.Name == "Meuble" and p:IsA("BasePart") and p.Material == M.Carpet and p.Size.Y < 0.2 and p.Size.X == p.Size.Z and p.Size.X < 6 then
			p:Destroy() -- les losanges d'un ancien tapis, restés seuls sur le nouveau
		elseif p.Name == "PapierPeint" and p:IsA("BasePart") and p.Material == M.CeramicTiles and T.cadre then
			p:Destroy() -- du carrelage qui dépassait derrière les boiseries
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
					p:SetAttribute("Franc", T.cadre and true)
					local long = math.max(s.X, s.Z)
					local pied = CFrame.lookAlong(q + v * math.min(s.X, s.Z) / 2 - V(0, s.Y / 2, 0), v)
					b(V(long, 0.7, 0.55), pied * CFrame.new(0, s.Y - 0.45, -0.27), T.bois, M.Wood) -- la corniche
					if s.Y > 6 then
						local base = q.Y < 13 and 3.9 or 0
						if base > 0 then
							if T.cadre then
								b(V(long, base, 0.24), pied * CFrame.new(0, base / 2, -0.12), T.bois, M.Wood) -- le bas du mur, partout le même
							end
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
								b(V(large + 0.36, haut + 0.36, 0.2), ou, T.cadre or T.mur:Lerp(T.bois, 0.6), M.Wood)
								b(V(large, haut, 0.3), ou, T.mur:Lerp(Color3.new(1, 1, 1), 0.05), M.Plaster)
								if T.cadre and q.Y < 13 and large > 4 then -- une applique au milieu d'une travée sur deux
									appliques += 1
									if appliques % 2 == 1 and appliques < 26 then
										D.applique(maison, o, ou * CFrame.new(0, 0.6, -0.15))
									end
								end
							end
							if T.cadre and k < nb and base > 0 then -- un pilastre entre deux travées
								b(V(0.9, s.Y - 0.7, 0.7), pied * CFrame.new((k / nb - 0.5) * long, (s.Y - 0.7) / 2, -0.35), T.bois, M.Wood)
							end
						end
					end
				end
			end
		elseif nom == "Sol" and q.Y < 2 then
			local eau = p:FindFirstChild("damier") ~= nil -- cuisine et salle de bain : du vrai carrelage, sans tapis ; ailleurs, le parquet, sans l'image de l'ancien
			for _, t in T.cadre and p:GetChildren() or {} do
				if t:IsA("Texture") then
					t:Destroy()
				end
			end
			if T.cadre and eau then
				table.insert(mouilles, p)
			end
			p.Color, p.Material = T.cadre and eau and C(92, 86, 76) or T.sol, T.cadre and eau and M.CeramicTiles or M.WoodPlanks
			p:SetAttribute("Franc", T.cadre and true)
		elseif nom == "Tapis" and T.cadre and q.Y > 13 then -- celui du couloir de l'étage : le même dessin qu'en bas
			p:ClearAllChildren()
			p.Color, p.Material = T.tapis, M.Carpet
			p:SetAttribute("Franc", true)
		elseif nom == "Plafond" and s.X * s.Z > 60 then
			p.Color = T.haut
		elseif nom == "Caisson" or nom == "Lambris" or nom == "Plinthe" or nom == "Moulure" or nom == "Corniche" then
			p.Color, p.Material = T.bois, M.Wood
		end
	end
	-- Les tapis : un seul par endroit, uni, bordé d'un filet. Ceux du couloir se suivent d'un seul tenant ; un petit pris sous un grand s'en va ; rien sur le carrelage.
	table.sort(tapis, function(a, b)
		return a[2] * a[3] > b[2] * b[3]
	end)
	local poses, couloirs = {}, {}
	for _, t in tapis do
		local q, bon = t[1], true
		if math.abs(q.X) < 2 and t[2] < 8 and q.Y < 2 then
			local e = couloirs[1] or { math.huge, -math.huge }
			couloirs[1] = { math.min(e[1], q.Z - t[3] / 2), math.max(e[2], q.Z + t[3] / 2), q.Y, t[2] }
			continue
		end
		for _, p in mouilles do
			bon = bon and not (q.Y < 2 and math.abs(q.X - p.Position.X) < p.Size.X / 2 and math.abs(q.Z - p.Position.Z) < p.Size.Z / 2)
		end
		for _, a in poses do
			local lx = math.min(q.X + t[2] / 2, a[1].X + a[2] / 2) - math.max(q.X - t[2] / 2, a[1].X - a[2] / 2)
			local lz = math.min(q.Z + t[3] / 2, a[1].Z + a[3] / 2) - math.max(q.Z - t[3] / 2, a[1].Z - a[3] / 2)
			bon = bon and not (math.abs(q.Y - a[1].Y) < 3 and lx > 0.4 and lz > 0.4)
		end
		if bon then
			table.insert(poses, t)
		end
	end
	local e = couloirs[1]
	if e then
		table.insert(poses, { V(0, e[3], (e[1] + e[2]) / 2), e[4], e[2] - e[1] })
	end
	for _, t in poses do
		local ou, x, z, fin = CFrame.new(t[1]), t[2], t[3], T.bord and M.Fabric or M.Carpet
		b(V(x, 0.08, z), ou, T.bord or T.tapis:Lerp(Color3.new(), 0.28), fin)
		b(V(x - (T.bord and 1.3 or 1.8), 0.1, z - (T.bord and 1.3 or 1.8)), ou, T.filet, fin)
		b(V(x - (T.bord and 1.7 or 2.05), 0.12, z - (T.bord and 1.7 or 2.05)), ou, T.tapis, M.Carpet)
	end
end
function D.applique(maison, o, cf) -- un abat-jour plissé sur sa platine ; il tient au mur, la lampe éclaire surtout lui
	local V, M, C = Vector3.new, Enum.Material, Color3.fromRGB
	local LAITON, CHAUD = C(120, 84, 42), C(244, 186, 112)
	local function b(taille, ou, couleur, matiere)
		local p = o.bloc(maison.dossier, taille, Vector3.zero, couleur, matiere, "Applique")
		p.CFrame, p.CanCollide, p.CastShadow = cf * ou, false, false
		return p
	end
	b(V(0.5, 1.5, 0.12), CFrame.new(0, -0.3, -0.06), LAITON, M.Metal)
	b(V(0.14, 0.14, 0.7), CFrame.new(0, -0.6, -0.4), LAITON, M.Metal)
	b(V(0.14, 0.6, 0.14), CFrame.new(0, -0.35, -0.7), LAITON, M.Metal)
	b(V(0.72, 0.5, 0.72), CFrame.new(0, 0.42, -0.7), CHAUD, M.Neon)
	local abat = b(V(0.95, 0.5, 0.95), CFrame.new(0, 0, -0.7), CHAUD, M.Neon)
	table.insert(maison.lampes, { part = abat, lumiere = o.lumiere(abat, 11, 0.8, CHAUD), teinte = CHAUD, fixe = true })
end
-- Le plafond du séjour : de grands panneaux clairs entre des poutres sombres. C'est lui qui éclaire, donc on voit toute la pièce ; les vieux lustres s'en vont.
function D.plafonner(maison, o)
	local V, M, C = Vector3.new, Enum.Material, Color3.fromRGB
	local d, BOIS, CLAIR, MORT = maison.dossier, C(40, 25, 19), C(206, 146, 78), C(74, 58, 42)
	local dalles = {}
	for _, p in d:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Plafond" or p.Name == "PlafondEtage") and p.Size.X * p.Size.Z > 60 then
			table.insert(dalles, p)
		end
	end
	for k = #maison.lampes, 1, -1 do
		local p = maison.lampes[k].part
		local q = p.Position
		if math.abs(q.X) < 63 and q.Z > -112 and q.Z < 56 and (q.Y > 8.8 and q.Y < 13 or q.Y > 20 and q.Z < 13) and p.Name ~= "Applique" then
			maison.lampes[k].lumiere:Destroy()
			table.remove(maison.lampes, k)
		end
	end
	local PARTENT = { Fil = true, Douille = true, Ampoule = true, Flamme = true, Lampe = true, Neon = true, Caisson = true, Colonne = true }
	for _, p in d:GetDescendants() do -- les deux grands lustres du salon ouvert, eux, restent
		local q = p:IsA("BasePart") and p.Position
		if q and math.abs(q.X) < 64.5 and q.Z > -112.5 and q.Z < 56.5 and (q.Y > 8.8 and q.Y < 13.2 or q.Y > 20 and q.Y < 26 and q.Z < 13) then
			local piece = p:GetAttribute("Piece")
			if (PARTENT[p.Name] or piece == "poutre" or piece == "hub_lustre") and not p:FindFirstChildWhichIsA("ProximityPrompt") and not (p.Name == "Colonne" and p.Size.Y > 3) then
				p:Destroy()
			end
		end
	end
	local function sous(x, z, seuil) -- le bas du premier plafond au-dessus de ce point
		local bas = nil
		for _, p in dalles do
			local e = p.Position.Y - p.Size.Y / 2
			if e > seuil and e < seuil + 9 and math.abs(p.Position.X - x) < p.Size.X / 2 + 0.1 and math.abs(p.Position.Z - z) < p.Size.Z / 2 + 0.1 and (not bas or e < bas) then
				bas = e
			end
		end
		return bas
	end
	local function b(taille, ou, couleur, matiere, nom)
		local p = o.bloc(d, taille, ou, couleur, matiere, nom)
		p.CanCollide, p.CastShadow = false, false
		p:SetAttribute("Franc", true)
		return p
	end
	local X = { -63, -42, -21, -6, 6, 21, 42, 63 }
	for _, seuil in { 8, 20 } do -- le rez-de-chaussée, puis l'étage
		local hauts = {}
		for i = 1, 7 do
			hauts[i] = {}
			for j = 1, 12 do
				local x, z, l = (X[i] + X[i + 1]) / 2, -119 + j * 14, X[i + 1] - X[i]
				local y = not (seuil > 8 and (j % 2 == 0 or j > 9 or i == 1 or i == 7)) and sous(x, z, seuil) or nil -- à l'étage, un rang sur deux : plus sombre, plus inquiétant
				for _, e in y and { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } or {} do -- entier sous la même dalle
					y = y and sous(x + e[1] * (l / 2 - 1.2), z + e[2] * 5.8, seuil) == y and y or nil
				end
				hauts[i][j] = y
				if y then
					local vit = seuil > 8 and (i + (j + 1) // 2) % 2 == 0 or seuil == 8 and (i + 2 * j) % 3 == 0 -- un panneau sur trois : des îlots de lumière, du noir entre deux
					local p = b(V(l - 1.6, 0.16, 12.4), V(x, y - 0.1, z), vit and CLAIR or MORT, vit and M.Neon or M.SmoothPlastic, "Lumineux")
					if vit then
						local s = Instance.new("SpotLight")
						s.Face, s.Angle, s.Range, s.Brightness, s.Color, s.Shadows = Enum.NormalId.Bottom, 140, y > 20 and 34 or 32, y > 20 and 0.75 or 0.95, C(255, 214, 150), false
						s:AddTag("Ombre")
						s.Parent = p
						table.insert(maison.lampes, { part = p, lumiere = s, teinte = CLAIR, fixe = true })
					end
				end
			end
		end
		-- Les poutres : d'un seul tenant tant que le plafond continue.
		for i = 1, 8 do
			local debut, niveau = nil, nil
			for j = 1, 13 do
				local y = j < 13 and (hauts[i] and hauts[i][j] or i > 1 and hauts[i - 1][j]) or nil
				if debut and y ~= niveau then
					b(V(1.5, 0.9, (j - debut) * 14 + 1.4), V(X[i], niveau - 0.4, -126 + (debut + j) * 7), BOIS, M.Wood, "Poutre")
					debut = nil
				end
				if y and not debut then
					debut, niveau = j, y
				end
			end
		end
		for j = 1, 13 do
			local debut, niveau = nil, nil
			for i = 1, 8 do
				local y = i < 8 and (hauts[i][j] or hauts[i][j - 1]) or nil
				if debut and y ~= niveau then
					b(V(X[i] - X[debut], 0.76, 1.5), V((X[i] + X[debut]) / 2, niveau - 0.33, -126 + j * 14), BOIS, M.Wood, "Poutre")
					debut = nil
				end
				if y and not debut then
					debut, niveau = i, y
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
D.ascenseur = ascenseur
S.decor = D
return S
