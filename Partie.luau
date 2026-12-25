-- Trash Bandits — règles de la manche : butin, décharge, vies, classes des ratons, capacités du cerf.
-- À mettre dans ServerScriptService (ModuleScript nommé Partie). Le script Maison lui passe ses outils dans `o`.
-- Tout est décidé ici, côté serveur : le client ne fait que demander « j'utilise la capacité n ».
-- Les lieux : la même charpente, un autre endroit. Repeint la maison déjà construite, change le sol, l'air et ce qu'on y trouve.
-- `o` : { maison, terrain, bloc, lattes, mur, boiserie, oublier } ; sans maison, on remet seulement le sol et l'air du manoir.
local TERRE = {
	manoir = { Grass = Color3.fromRGB(52, 62, 42), LeafyGrass = Color3.fromRGB(58, 58, 40), Ground = Color3.fromRGB(74, 62, 50), Mud = Color3.fromRGB(44, 36, 30) },
	neige = { Grass = Color3.fromRGB(196, 208, 226), LeafyGrass = Color3.fromRGB(182, 196, 218), Ground = Color3.fromRGB(156, 166, 186), Mud = Color3.fromRGB(116, 122, 138) },
	chateau = { Grass = Color3.fromRGB(44, 50, 46), LeafyGrass = Color3.fromRGB(48, 48, 44), Ground = Color3.fromRGB(62, 60, 64), Mud = Color3.fromRGB(38, 36, 40) },
	backrooms = { Grass = Color3.fromRGB(128, 116, 68), LeafyGrass = Color3.fromRGB(136, 122, 72), Ground = Color3.fromRGB(120, 106, 66), Mud = Color3.fromRGB(96, 84, 52) },
}
-- Le décor fixe (haies, portail, arbres…) que les Backrooms retirent : rendu avant la maison suivante.
local retires = {}
local function rendre()
	for _, q in retires do
		q.Parent = workspace.Decor
	end
	table.clear(retires)
end
-- De quoi bâtir l'extérieur d'un lieu : des blocs pleins, droits ou ronds, rangés dans la maison (donc détruits avec elle).
local function chantier(o)
	local B = {}
	function B.bloc(l, h, p, x, y, z, couleur, matiere, rot, nom) -- y : le bas
		local q = o.bloc(o.maison.dossier, Vector3.new(l, h, p), Vector3.zero, couleur, matiere, nom or "Rempart")
		q.CFrame = CFrame.new(x, y + h / 2, z) * (rot or CFrame.identity)
		q.CastShadow = l * h * p > 200
		return q
	end
	function B.decor(...) -- ni collision ni ombre
		local q = B.bloc(...)
		q.CanCollide, q.CanQuery, q.CastShadow = false, false, false
		return q
	end
	function B.rond(d, h, x, y, z, couleur, matiere, nom) -- cylindre debout
		local q = o.bloc(o.maison.dossier, Vector3.new(h, d, d), Vector3.zero, couleur, matiere, nom or "Rempart", Enum.PartType.Cylinder)
		q.CFrame = CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2)
		q.CastShadow = d * h > 200
		return q
	end
	function B.raser(noms, test) -- abat ce qui porte un de ces noms, et ce que `test` désigne
		for _, p in o.maison.dossier:GetChildren() do
			if p:IsA("BasePart") and (noms[p.Name] or test(p, p.Position.Y - p.Size.Y / 2)) then
				p:Destroy()
			end
		end
	end
	return B
end
local LIEUX = {} -- [lieu] = fonction(maison, piece, est, o, rng)

-- L'intérieur, commun à tous les lieux : papier rayé au-dessus d'un lambris crème à panneaux, plafonds clairs, damier de l'entrée au salon,
-- tapis à médaillons. Chaque lieu le repeint ensuite à sa façon. Les motifs sont des formes simples, blanches, teintées ici.
LIEUX.MOTIFS = { rayures = "rbxassetid://131310841128645", parquet = "rbxassetid://8538260847", planches = "rbxassetid://1310764884", damier = "rbxassetid://10630078103", losanges = "rbxassetid://107560841612556",
	papier = "rbxassetid://7155674549", coulure = "rbxassetid://6217156141", ruissellement = "rbxassetid://11697065002", fuite = "rbxassetid://4571977428", moisi = "rbxassetid://12969181851",
	relief = "rbxassetid://135270505646625", crepi = "rbxassetid://110632403556197", treillis = "rbxassetid://96947613328020", humide = "rbxassetid://17612497253", fissure = "rbxassetid://12969168784", lezarde = "rbxassetid://7785978998", bords = "rbxassetid://5319504754", usure = "rbxassetid://134556364798367", ombre = "rbxassetid://137565666411683" }
LIEUX.PEINTS = { Plinthe = true, Lambris = true, Cadre = true, Moulure = true }
function LIEUX.motif(p, face, nom, couleur, u, v, transparence)
	local x = Instance.new("Texture")
	x.Name, x.Texture, x.Face, x.Color3 = nom, LIEUX.MOTIFS[nom], face, couleur
	x.StudsPerTileU, x.StudsPerTileV, x.Transparency = u, v, transparence
	x.Parent = p
	return x
end
-- La patine : ce que les années laissent. L'ombre s'amasse au pied des murs et dans les coins, l'eau coule du plafond, le sol s'use au milieu. Aucune pièce de plus, seulement des images posées sur les faces.
-- { ombre du pied des murs, bords des sols et plafonds, usure du sol, couleur de l'usure, part des murs salis, leur transparence, ce qui les salit }. Plus c'est grand, moins ça se voit.
-- Les traces qui couvrent toute la largeur (« coulure ») restent très pâles : coupées net au bout d'un pan de mur, elles dessinaient des rectangles.
LIEUX.PATINE = {
	manoir = { 0.42, 0.1, 0.94, Color3.fromRGB(40, 24, 16), 0.2, 0.8, { "coulure" } },
	chateau = { 0.34, 0, 0.88, Color3.fromRGB(24, 24, 28), 0.5, 0.5, { "fissure", "fuite", "lezarde" } },
	backrooms = { 0.5, 0, 0.84, Color3.fromRGB(58, 42, 20), 0.45, 0.42, { "fuite", "humide", "fuite" } },
}
LIEUX.MURS = { PapierPeint = true, Mur = true, Pilier = true, Niveau = true }
function LIEUX.patine(maison, id)
	local rng, F, BLANC = Random.new(), Enum.NormalId, Color3.new(1, 1, 1)
	for n, p in maison.dossier:GetDescendants() do
		if n % 1500 == 0 then
			task.wait()
		end
		if not p:IsA("BasePart") or p:IsA("MeshPart") or p.Transparency > 0.1 then
			continue
		end
		local s, q = p.Size, p.Position
		local ombre, bords, usure, terne, part, sale, salissures = table.unpack(LIEUX.PATINE[id])
		if p.Name == "Sol" and s.X * s.Z > 100 or p.Name == "Niveau" and s.Y < 0.5 and s.X * s.Z > 300 then
			local t = LIEUX.motif(p, F.Top, "usure", terne, 23, 23, usure)
			t.OffsetStudsU, t.ZIndex = rng:NextNumber(0, 23), 3
			if p.Name == "Sol" then -- une seule image pour la pièce : le sombre tombe pile dans ses coins
				LIEUX.motif(p, F.Top, "bords", BLANC:Lerp(terne, 0.6), s.X, s.Z, bords).ZIndex = 4
			end
		elseif p.Name == "Plafond" and s.X * s.Z > 60 then
			if p.Material == Enum.Material.Plaster and id ~= "backrooms" then
				LIEUX.motif(p, F.Bottom, "crepi", p.Color:Lerp(BLANC, 0.1), 9, 13, 0)
			end
			LIEUX.motif(p, F.Bottom, "bords", BLANC:Lerp(terne, 0.6), 28, math.min(s.Z, 28), math.max(bords, 0.15)).ZIndex = 3
		elseif LIEUX.MURS[p.Name] and s.Y > 7 and math.max(s.X, s.Z) > 2 and math.min(s.X, s.Z) < 3 then
			local enX = s.X > s.Z
			local long, faces = math.max(s.X, s.Z), {}
			if p.Name == "PapierPeint" then -- une feuille collée : une seule face se voit, celle qui porte déjà le motif
				local t = p:FindFirstChildWhichIsA("Texture")
				faces[1] = t and t.Face or nil
			end
			for _, e in faces[1] and {} or { 1, -1 } do -- un mur : ses deux côtés, sauf celui qui donne dehors
				local bord = enX and q.Z + e * 2 or q.X + e * 2
				if p.Name == "Pilier" or math.abs(bord) < (p.Name == "Niveau" and 98 or enX and 56 or 42) then
					table.insert(faces, enX and (e > 0 and F.Back or F.Front) or not enX and (e > 0 and F.Right or F.Left))
				end
			end
			for _, face in faces do
				LIEUX.motif(p, face, "ombre", BLANC, long, s.Y, ombre).ZIndex = 4
				if rng:NextNumber() < part then -- les traces partent du haut : l'image fait toute la hauteur du mur
					local nom = salissures[rng:NextInteger(1, #salissures)]
					local brise = nom ~= "coulure" and nom ~= "humide" -- une seule image par pan, ses bords sont vides
					local t = LIEUX.motif(p, face, nom, BLANC, brise and math.max(long, 11) or rng:NextNumber(9, 15), s.Y, math.min(sale + (brise and 0.2 or rng:NextNumber(0, 0.2)), 0.9))
					t.ZIndex = 3
					t.OffsetStudsU = brise and 0 or rng:NextNumber(0, 9)
				end
			end
		end
	end
end
function LIEUX.interieur(maison, bloc)
	local C, V, M, BLANC = Color3.fromRGB, Vector3.new, Enum.Material, Color3.new(1, 1, 1)
	local CREME, PANNEAU, CLAIR, PLAFOND = C(170, 152, 122), C(194, 177, 146), C(204, 189, 158), C(196, 180, 150)
	local d, tapis = maison.dossier, {}
	local function decor(taille, cf, couleur, matiere, nom)
		local p = bloc(d, taille, cf.Position, couleur, matiere, nom)
		p.CFrame, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = cf, false, false, false, false
		return p
	end
	for n, p in d:GetDescendants() do
		if n % 1500 == 0 then
			task.wait()
		end
		if p:IsA("Texture") then
			local mur = p.Parent
			if mur and (mur.Name == "PapierPeint" or mur.Name == "Mur" or mur.Name == "Salon") then -- sans parent : le parquet qu'on vient d'ôter
				p.Name, p.Texture, p.Color3 = "rayures", LIEUX.MOTIFS.rayures, mur.Color:Lerp(BLANC, 0.1)
				p.StudsPerTileU, p.StudsPerTileV, p.Transparency = 21, 21, 0.45
			end
		elseif not p:IsA("BasePart") then
			continue
		elseif p.Name == "Plinthe" or p.Name == "Cadre" then
			p.Color, p.Material = CLAIR, M.SmoothPlastic
		elseif p.Name == "Lambris" and p.Material ~= M.CeramicTiles then
			local s, enX = p.Size, p.Size.X > p.Size.Z
			local long, ep = math.max(s.X, s.Z), math.min(s.X, s.Z)
			p.Color, p.Material = s.Y > 2.35 and CREME or s.Y > 1 and PANNEAU or CLAIR, M.SmoothPlastic
			if s.Y > 2.35 and s.Y < 2.5 and long > 2.4 then -- des panneaux en relief, de la même largeur partout
				local nb = math.max(math.floor(long / 4.2 + 0.5), 1)
				local pas = long / nb
				for k = 1, nb do
					local e = (k - 0.5) * pas - long / 2
					decor(enX and V(pas - 0.7, 1.6, ep + 0.14) or V(ep + 0.14, 1.6, pas - 0.7), CFrame.new(p.Position + (enX and V(e, 0, 0) or V(0, 0, e))), PANNEAU, M.SmoothPlastic, "Moulure")
				end
			end
		elseif p.Name == "Plafond" or p.Name == "PlafondEtage" or p.Name == "Salon" and p.Material == M.WoodPlanks and p.Size.X > 50 then
			p.Color, p.Material = PLAFOND, M.Plaster -- le dessus reste le parquet de l'étage
		elseif p.Name == "Sol" and p.Position.Z > 28 and p.Position.X < 14 then
			local parquet = p:FindFirstChildWhichIsA("Texture")
			if parquet then
				parquet:Destroy()
			end
			p.Color, p.Material, p.Reflectance = C(98, 32, 36), M.Marble, 0.05
			LIEUX.motif(p, Enum.NormalId.Top, "damier", C(214, 194, 158), 7, 7, 0)
		elseif p.Material == M.Carpet and p.Size.Y < 0.2 and p.Size.X * p.Size.Z > 6 then
			table.insert(tapis, p)
		end
	end
	for _, p in tapis do
		local dessus = true -- seulement la nappe du dessus : les autres ne montrent que leur bord
		for _, q in tapis do
			if q ~= p and (q.Position - p.Position).Magnitude < 0.3 and q.Position.Y > p.Position.Y then
				dessus = false
				break
			end
		end
		if dessus and p.Size.X ~= p.Size.Z then
			local s, OR = p.Size, C(206, 170, 104)
			LIEUX.motif(p, Enum.NormalId.Top, "losanges", OR, 11, 6.2, 0.8)
			local large, long = math.min(s.X, s.Z), math.max(s.X, s.Z)
			local cote = math.min(large * 0.5, 3)
			local nb = math.max(math.floor(long / (large * 2.2) + 0.5), 1)
			for k = 1, nb do
				local e = (k - 0.5) * long / nb - long / 2
				local cf = p.CFrame * CFrame.new(s.X < s.Z and 0 or e, s.Y / 2 + 0.01, s.X < s.Z and e or 0) * CFrame.Angles(0, math.pi / 4, 0)
				decor(V(cote, 0.04, cote), cf, C(214, 194, 158), M.Carpet, "Medaillon")
				decor(V(cote * 0.72, 0.05, cote * 0.72), cf * CFrame.new(0, 0.01, 0), p.Color:Lerp(Color3.new(), 0.4), M.Carpet, "Medaillon")
				decor(V(cote * 0.3, 0.06, cote * 0.3), cf * CFrame.new(0, 0.02, 0) * CFrame.Angles(0, math.pi / 4, 0), OR, M.Carpet, "Medaillon")
			end
		end
	end
end
-- Fluidité : une pièce plus petite qu'une assiette ne projette pas d'ombre utile, et rien de fixe n'a besoin de surveiller les contacts.
LIEUX.SAILLIE = { Cadre = 0.05, Lambris = 0.03, Plinthe = 0.05, Moulure = 0.07 }
LIEUX.RETRAIT = { Piece = true, Rempart = true, Camionnette = true, Pilier = true, MurGarage = true, Armoire = true, PlafondEtage = true }
function LIEUX.alleger(d)
	for n, p in d:GetDescendants() do
		if n % 1500 == 0 then
			task.wait()
		end
		if p:IsA("BasePart") then
			local s = p.Size
			local petit = math.min(s.X, s.Y, s.Z)
			-- Deux faces exactement au même niveau scintillent quand on bouge. Les meubles rentrent d'un cheveu, chacun le sien ; les cadres ressortent de leur mur.
			local cran = p.Anchored and (LIEUX.SAILLIE[p.Name] or LIEUX.RETRAIT[p.Name] and petit > 0.12 and -0.014 * (n % 5 + 1)) or 0
			if cran ~= 0 then
				p.Size = s + Vector3.one * cran
			end
			local moyen = s.X + s.Y + s.Z - petit - math.max(s.X, s.Y, s.Z)
			if p.CastShadow and moyen * math.max(s.X, s.Y, s.Z) < 2.5 then
				p.CastShadow = false
			end
			if p.Anchored and not p.CanCollide then
				p.CanTouch = false
			end
		end
	end
end
function LIEUX.contraster(maison, r) -- r : une ligne de Lampes (Config). Toujours les mêmes lampes pour tout le monde, et rien ne change en cours de partie : ce n'est jamais un signal
	local vues = {}
	for k, l in maison.lampes do
		local meurt = k % r.une == 0
		if not vues[l.lumiere] then -- plusieurs dalles partagent parfois la même lumière
			vues[l.lumiere] = true
			l.lumiere.Brightness *= meurt and r.reste or r.force
			l.lumiere.Range *= meurt and 0.8 or r.portee
			if meurt and l.part.Material == Enum.Material.Neon then
				l.teinte = l.part.Color:Lerp(Color3.new(), 0.55)
				l.part.Color = l.teinte
			end
		end
	end
end
---------------------------------------------------------------- Meubles et façades propres à chaque lieu
-- Chaque lieu remplace une partie des meubles du manoir par les siens, au même endroit et dans la même boîte de collision : ni le chemin du bot
-- ni les cachettes ne bougent. LIEUX.MEUBLES[lieu][modèle] = fonction(b, r) ; b : bloc posé par son dessous, r : cylindre (axe « x », « z » ou debout).
-- Repère du meuble : au sol, au milieu, le dos vers -Z.
LIEUX.MEUBLES = {}
LIEUX.BAIN = { chateau = "Auge de pierre", manoir = "Baquet", backrooms = "Bacs à linge" } -- le nom de la cachette, sinon « Baignoire »
do
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local FER, CHENE, OMBRE, OR, LAITON = C(44, 42, 48), C(72, 46, 32), C(44, 29, 22), C(176, 134, 58), C(150, 112, 54)
	local PIERRE, SAPIN, NOIR, ROUILLE = C(98, 94, 100), C(140, 94, 58), C(20, 19, 21), C(108, 62, 40)
	local function deux(f)
		f(-1)
		f(1)
	end
	local function tonneau(r, x, y, z, d, h)
		r(d * 0.86, h, x, y, z, CHENE, M.Wood)
		r(d, h * 0.62, x, y + h * 0.19, z, CHENE:Lerp(OMBRE, 0.25), M.WoodPlanks)
		for _, k in { 0.08, 0.34, 0.62, 0.88 } do
			r(d * (k > 0.2 and k < 0.8 and 1.04 or 0.92), 0.16, x, y + h * k - 0.08, z, FER, M.CorrodedMetal)
		end
	end
	LIEUX.MEUBLES.chateau = {
		Baignoire = function(b, r)
			b(8.6, 0.6, 3.8, 0, 0, 0, PIERRE:Lerp(NOIR, 0.3), M.Slate)
			b(7.6, 0.1, 2.8, 0, 1.9, 0, C(16, 24, 28), M.Glass)
			deux(function(s)
				b(8.8, 2, 0.6, 0, 0.6, s * 1.6, PIERRE, M.Cobblestone)
				b(0.6, 2, 2.8, s * 4.1, 0.6, 0, PIERRE, M.Cobblestone)
				b(0.4, 2.2, 0.12, s * 2.2, 0.5, 1.94, FER, M.CorrodedMetal)
			end)
			b(3, 0.4, 4.2, 3, 2.6, 0, PIERRE:Lerp(NOIR, 0.15), M.Slate, 0, 6, 0) -- le couvercle, à moitié tiré
			b(1.2, 1.2, 0.1, 0, 1, 1.94, C(120, 26, 34), M.Fabric, 0, 0, 45)
		end,
		ChauffeEau = function(b, r)
			tonneau(r, 0, 0, 0, 2.5, 3.4)
			tonneau(r, 0.1, 3.4, 0, 2.3, 3)
			b(1.8, 0.2, 0.9, 0, 7.4, -0.8, OMBRE, M.Wood)
			r(0.5, 0.9, -0.4, 7.6, -0.8, C(120, 96, 60), M.Metal)
			r(0.34, 0.6, 0.4, 7.6, -0.8, C(226, 214, 184))
		end,
		MachineLaver = function(b, r)
			b(3, 1.7, 2.4, 0, 0, 0, CHENE, M.WoodPlanks)
			r(2.4, 3, 0, 1.7, 0, CHENE:Lerp(OMBRE, 0.3), M.WoodPlanks, "x")
			deux(function(s)
				b(0.3, 1.8, 2.5, s, 0, 0, FER, M.CorrodedMetal)
				r(2.5, 0.3, s, 1.7, 0, FER, M.CorrodedMetal, "x")
			end)
			b(0.7, 0.8, 0.2, 0, 1.2, 1.24, OR, M.Metal)
		end,
		Frigo = function(b, r) -- un râtelier d'armes
			b(4, 0.5, 1.4, 0, 0, -0.6, OMBRE, M.Wood)
			b(4, 0.4, 0.4, 0, 5, -1, OMBRE, M.Wood)
			deux(function(s)
				b(0.4, 5.6, 0.5, s * 1.8, 0, -1, OMBRE, M.Wood)
			end)
			for k = -1, 1 do
				r(0.2, 6.6, k * 1.1, 0.4, -0.5, CHENE, M.Wood)
				b(0.12, 1.1, 0.4, k * 1.1, 6.8, -0.5, C(150, 152, 160), M.Metal, 45, 0, 0)
				b(k == 0 and 1.2 or 0.9, 0.7, 0.1, k * 1.1 + 0.3, 5.9, -0.5, C(130, 132, 140), M.Metal)
			end
			r(2.2, 0.3, 1.1, 1.7, 0.2, C(112, 24, 32), M.Wood, "z")
			r(0.6, 0.4, 1.1, 2.5, 0.3, OR, M.Metal, "z")
		end,
		Fauteuil = function(b, r) -- un siège de seigneur
			b(3.4, 0.5, 3, 0, 1.7, 0, CHENE, M.Wood)
			b(2.6, 0.5, 2.4, 0, 2.1, 0.2, C(112, 24, 32), M.Fabric)
			b(3.2, 5.6, 0.4, 0, 1.9, -1.4, CHENE, M.Wood)
			b(2.2, 3.4, 0.16, 0, 3, -1.14, C(112, 24, 32), M.Fabric)
			b(0.9, 0.9, 0.1, 0, 4.4, -1.04, OR, M.Metal, 0, 0, 45)
			deux(function(s)
				b(0.5, 1.8, 3, s * 1.5, 0, 0, OMBRE, M.Wood)
				b(0.5, 0.4, 2.8, s * 1.6, 3.5, 0, CHENE, M.Wood)
				b(0.4, 1.4, 0.4, s * 1.6, 2.1, 1.1, OMBRE, M.Wood)
				b(0.5, 0.8, 0.5, s * 1.5, 7.4, -1.4, OR, M.Metal, 0, 45, 0)
			end)
		end,
		Plante = function(b, r) -- un brasero presque éteint
			for k = 0, 2 do
				local a = k * 2.094
				b(0.24, 3.4, 0.24, math.cos(a) * 0.8, 0, math.sin(a) * 0.8, FER, M.CorrodedMetal, math.sin(a) * -14, 0, math.cos(a) * 14)
			end
			r(2, 0.5, 0, 2.7, 0, FER, M.CorrodedMetal)
			r(2.6, 0.5, 0, 3.1, 0, FER, M.CorrodedMetal)
			r(2.2, 0.12, 0, 3.54, 0, C(150, 48, 20), M.Neon)
			for k = 0, 3 do
				b(0.6, 0.4, 0.5, math.cos(k * 1.7) * 0.6, 3.5, math.sin(k * 1.7) * 0.6, NOIR, M.Slate, k * 20, k * 50, 12)
			end
		end,
		Gramophone = function(b, r) -- un lutrin, un grimoire, une bougie
			b(1.6, 0.3, 1.6, 0, 0, 0, OMBRE, M.Wood)
			b(0.4, 3.4, 0.4, 0, 0.3, 0, CHENE, M.Wood)
			b(2.4, 0.2, 1.8, 0, 3.7, 0, CHENE, M.Wood, 24, 0, 0)
			deux(function(s)
				b(1, 0.2, 1.4, s * 0.52, 3.9, 0.02, C(206, 190, 150), nil, 24, 0, s * 5)
			end)
			r(0.3, 0.8, 1, 4.2, -0.5, C(226, 214, 184))
			b(0.14, 0.24, 0.14, 1, 5.05, -0.5, C(255, 178, 84), M.Neon)
		end,
		Cuisiniere = function(b, r) -- le chaudron sur ses braises
			b(3.4, 0.5, 3.2, 0, 0, 0, PIERRE, M.Cobblestone)
			b(2, 0.16, 2, 0, 0.5, 0, C(190, 64, 22), M.Neon)
			for k = 0, 2 do
				b(0.4, 0.4, 2.4, 0, 0.55 + k * 0.1, 0, OMBRE, M.Wood, 0, k * 60, 0)
			end
			r(2.4, 1.5, 0, 1.3, 0, FER, M.CorrodedMetal)
			r(2.7, 0.3, 0, 2.7, 0, NOIR, M.Metal)
			r(2.2, 0.1, 0, 2.94, 0, C(92, 104, 44), M.Glass)
			deux(function(s)
				b(0.24, 5, 0.24, s * 1.4, 0.4, 0, FER, M.CorrodedMetal, 0, 0, s * 8)
			end)
			b(2.4, 0.24, 0.24, 0, 5.2, 0, FER, M.CorrodedMetal)
			b(0.1, 2.3, 0.1, 0, 2.9, 0, FER, M.Metal)
		end,
		Tele = function(b, r) -- un coffre, un écu et deux épées
			b(5.8, 2, 1.8, 0, 0, 0, CHENE, M.WoodPlanks)
			b(6, 0.4, 2, 0, 2, 0, OMBRE, M.Wood)
			deux(function(s)
				b(0.3, 2.1, 1.9, s * 2, 0, 0, FER, M.CorrodedMetal)
				b(0.24, 4, 0.1, s * 0.1, 2.6, -0.5, C(156, 158, 166), M.Metal, 0, 0, s * 38)
				b(1, 0.18, 0.2, s * -0.96, 3.3, -0.5, OR, M.Metal, 0, 0, s * 38)
			end)
			b(1.8, 1.7, 0.2, 0, 3.6, -0.3, C(112, 24, 32), M.Metal)
			b(1.27, 1.27, 0.2, 0, 2.97, -0.3, C(112, 24, 32), M.Metal, 0, 0, 45)
			b(0.7, 0.7, 0.1, 0, 3.8, -0.16, OR, M.Metal, 0, 0, 45)
		end,
	}
	LIEUX.MEUBLES.manoir = { -- le mobilier de chalet qui se mêle à celui du manoir
		Baignoire = function(b, r) -- un long baquet de douves, cerclé de cuivre
			b(8, 0.4, 3.4, 0, 0.2, 0, SAPIN, M.WoodPlanks)
			b(7.6, 0.1, 3, 0, 2, 0, C(92, 128, 132), M.Glass)
			for k = -4, 4 do
				deux(function(s)
					b(0.9, 2.5, 0.35, k * 0.92, 0.2, s * 1.75, k % 2 == 0 and SAPIN or SAPIN:Lerp(OMBRE, 0.3), M.Wood)
				end)
			end
			for k = -1, 1 do
				deux(function(s)
					b(0.35, 2.5, 1.14, s * 4.2, 0.2, k * 1.12, k == 0 and SAPIN or SAPIN:Lerp(OMBRE, 0.3), M.Wood)
				end)
			end
			for _, y in { 0.6, 2 } do
				deux(function(s)
					b(8.8, 0.24, 0.12, 0, y, s * 1.96, C(164, 92, 54), M.Metal)
					b(0.12, 0.24, 4, s * 4.42, y, 0, C(164, 92, 54), M.Metal)
				end)
			end
			b(2.4, 0.2, 1, -2.4, 0, 2.6, SAPIN, M.Wood)
		end,
		ChauffeEau = function(b, r) -- un poêle à bois
			b(2.6, 0.3, 2.4, 0, 0, 0, C(92, 84, 78), M.Slate)
			b(2.2, 3, 2, 0, 0.7, 0, NOIR, M.Metal)
			b(2.6, 0.3, 2.4, 0, 3.7, 0, C(38, 36, 38), M.Metal)
			b(1.3, 1, 0.1, 0, 1.6, 1.02, C(255, 124, 44), M.Neon)
			for k = -1, 1 do
				b(0.12, 1.1, 0.14, k * 0.4, 1.56, 1.06, NOIR, M.Metal)
			end
			b(0.3, 0.16, 0.3, 0.86, 2, 1.1, LAITON, M.Metal)
			r(0.7, 7.4, 0, 4, -0.4, C(38, 36, 38), M.Metal)
			r(0.9, 0.2, 0, 7, -0.4, LAITON, M.Metal)
			r(1, 0.8, 0.5, 4, 0.5, C(164, 92, 54), M.Metal)
		end,
		MachineLaver = function(b, r) -- le bois pour l'hiver
			for y = 0, 2 do
				for x = 0, 3 - y do
					r(0.86, 2.6 - (x + y) % 2 * 0.3, (x - (3 - y) / 2) * 0.86, y * 0.75, 0, C(104, 70, 46):Lerp(OMBRE, (x + y) % 3 * 0.18), M.Wood, "z")
					r(0.66, 0.06, (x - (3 - y) / 2) * 0.86, 0.1 + y * 0.75, 1.32 - (x + y) % 2 * 0.15, C(206, 164, 108), M.Wood, "z")
				end
			end
			b(0.2, 2.4, 0.2, 0.5, 2.6, 0, SAPIN, M.Wood, 0, 0, 24)
			b(0.9, 0.7, 0.2, 0.9, 2.3, 0, C(120, 122, 130), M.Metal, 0, 0, 24)
		end,
		Frigo = function(b, r) -- un garde-manger, un jambon pendu à côté
			b(3.4, 6, 2.4, -0.2, 0.4, -0.3, SAPIN, M.WoodPlanks)
			b(3.8, 0.3, 2.8, -0.2, 6.4, -0.3, OMBRE, M.Wood)
			deux(function(s)
				b(1.4, 5.2, 0.12, -0.2 + s * 0.78, 0.8, 0.94, SAPIN:Lerp(OMBRE, 0.25), M.Wood)
				b(0.9, 1.6, 0.1, -0.2 + s * 0.78, 3.7, 1, C(52, 44, 38), M.DiamondPlate)
				b(0.16, 0.5, 0.2, -0.2 + s * 0.2, 2.8, 1.06, LAITON, M.Metal)
			end)
			b(0.08, 1.4, 0.08, 1.8, 4.9, 0.4, C(190, 170, 130), M.Fabric)
			b(0.7, 1.4, 0.6, 1.8, 3.6, 0.4, C(142, 66, 50), nil, 0, 20, 8)
			b(0.3, 0.6, 0.3, 1.9, 3.1, 0.4, C(226, 214, 190), nil, 0, 0, 8)
			r(1.2, 1, 0.4, 6.7, -0.3, C(206, 196, 176), M.Fabric)
		end,
		Fauteuil = function(b, r) -- une chaise à bascule et son plaid
			deux(function(s)
				b(0.3, 0.3, 4, s * 1.4, 0.1, 0, SAPIN, M.Wood, 4, 0, 0)
				b(0.3, 2, 0.3, s * 1.4, 0.3, 1.1, SAPIN, M.Wood)
				b(0.3, 5.2, 0.3, s * 1.4, 0.3, -1.3, SAPIN, M.Wood, -10, 0, 0)
				b(0.4, 0.24, 2.8, s * 1.4, 3.2, 0, SAPIN, M.Wood)
			end)
			b(3, 0.3, 2.8, 0, 2, 0, SAPIN, M.WoodPlanks)
			for k = -2, 2 do
				b(0.3, 2.8, 0.16, k * 0.52, 2.3, -1.4, SAPIN:Lerp(OMBRE, 0.2), M.Wood, -10, 0, 0)
			end
			b(2.4, 0.4, 2.4, 0, 2.3, 0.1, C(132, 32, 34), M.Fabric)
			b(2, 1.9, 0.2, 0.2, 3.6, -1.56, C(132, 32, 34), M.Fabric, -10, 0, 0)
			for k = -1, 1 do
				b(0.2, 0.42, 2.42, k * 0.7, 2.3, 0.1, C(38, 34, 40), M.Fabric)
			end
			b(2.42, 0.42, 0.2, 0, 2.3, 0.5, C(222, 210, 186), M.Fabric)
		end,
		Gramophone = function(b, r) -- les skis de la maison
			b(2.8, 0.3, 1.2, 0, 0, 0, OMBRE, M.Wood)
			b(2.8, 0.3, 0.4, 0, 4, -0.7, OMBRE, M.Wood)
			for k = 0, 2 do
				local ton = ({ C(168, 52, 40), C(58, 92, 112), C(196, 152, 66) })[k + 1]
				b(0.42, 6.6, 0.12, k * 0.9 - 0.9, 0.3, -0.36, ton, M.Wood, -4, 0, 0)
				b(0.42, 0.7, 0.12, k * 0.9 - 0.9, 6.8, -0.42, ton, M.Wood, 24, 0, 0)
			end
			deux(function(s)
				b(0.6, 1.2, 0.7, s * 0.6, 0.3, 0.5, C(76, 48, 34), M.Leather)
				b(0.6, 0.5, 1.2, s * 0.6, 0.3, 0.8, C(76, 48, 34), M.Leather)
			end)
		end,
		Tele = function(b, r) -- la grosse radio, sur une malle
			b(5, 2, 1.9, 0, 0, 0, SAPIN:Lerp(OMBRE, 0.4), M.WoodPlanks)
			b(5.2, 0.3, 2.1, 0, 2, 0, OMBRE, M.Wood)
			b(3.2, 2, 1.4, 0, 2.3, 0, C(112, 66, 40), M.Wood)
			r(1.4, 3.2, 0, 3.6, 0, C(112, 66, 40), M.Wood, "x")
			b(1.4, 1.4, 0.1, -0.7, 2.6, 0.72, C(196, 172, 122), M.Fabric)
			b(1, 0.6, 0.1, 0.9, 3.3, 0.72, C(255, 196, 110), M.Neon)
			deux(function(s)
				r(0.4, 0.16, 0.9 + s * 0.3, 2.6, 0.76, LAITON, M.Metal, "z")
			end)
		end,
	}
	local GRIS, BEIGE, TOILE = C(112, 114, 108), C(166, 156, 122), C(152, 142, 112)
	LIEUX.MEUBLES.backrooms = {
		Baignoire = function(b, r) -- deux bacs roulants de blanchisserie
			deux(function(s)
				local x = s * 2.2
				b(4, 0.3, 3.4, x, 0.6, 0, GRIS, M.Metal)
				deux(function(q)
					b(4, 1.8, 0.2, x, 0.8, q * 1.7, TOILE, M.Fabric)
					b(0.2, 1.8, 3.4, x + q * 1.95, 0.8, 0, TOILE, M.Fabric)
					b(4.2, 0.2, 0.26, x, 2.5, q * 1.7, GRIS, M.Metal)
					b(0.26, 0.2, 3.6, x + q * 1.95, 2.5, 0, GRIS, M.Metal)
					r(0.6, 0.3, x + q * 1.5, 0, 1.3, NOIR, M.Rubber, "x")
				end)
				b(3.4, 0.6, 2.8, x, 1.5, 0, C(178, 172, 150), M.Fabric, 0, s * 8, 4)
				b(1.8, 0.5, 1.4, x + 0.4, 2, 0.3, C(146, 134, 100), M.Fabric, 8, 30, 6)
			end)
		end,
		ChauffeEau = function(b, r) -- la fontaine à eau
			b(2, 4.6, 1.8, 0, 0, 0, BEIGE, M.SmoothPlastic)
			b(1.4, 1, 0.1, 0, 2.8, 0.92, C(74, 70, 58), M.SmoothPlastic)
			deux(function(s)
				b(0.3, 0.3, 0.3, s * 0.36, 3.4, 1, s > 0 and C(150, 52, 46) or C(64, 92, 140))
			end)
			r(1.7, 2, 0, 5, 0, C(120, 148, 150), M.Glass)
			r(1, 0.5, 0, 4.6, 0, C(120, 148, 150), M.Glass)
			b(3, 0.06, 2.4, 0.4, 0.02, 1.4, C(58, 48, 28), M.Glass, 0, 14, 0)
		end,
		MachineLaver = function(b, r) -- une photocopieuse
			b(3, 2.8, 2.6, 0, 0, 0, BEIGE, M.SmoothPlastic)
			b(3.2, 0.5, 2.8, 0, 2.9, 0, GRIS, M.SmoothPlastic)
			b(2.6, 0.12, 2.2, -0.1, 3.4, 0, C(66, 66, 62), M.SmoothPlastic)
			b(0.8, 0.1, 0.5, 1, 3.42, 1, C(150, 190, 120), M.Neon)
			for k = 0, 2 do
				b(2.6, 0.7, 0.1, 0, 0.3 + k * 0.84, 1.32, BEIGE:Lerp(NOIR, 0.12), M.SmoothPlastic)
			end
			b(0.9, 0.04, 1.2, 0.3, 0.03, 1.9, C(214, 208, 184), nil, 0, 30, 0)
		end,
		Frigo = function(b, r) -- une armoire de bureau
			b(4, 7, 2, 0, 0, -0.5, GRIS, M.Metal)
			deux(function(s)
				b(1.86, 6.5, 0.1, s * 0.96, 0.3, 0.54, GRIS:Lerp(NOIR, 0.12), M.Metal)
				b(0.14, 0.7, 0.16, s * 0.24, 3.3, 0.64, C(170, 170, 164), M.Metal)
			end)
			b(1.4, 0.9, 1.2, -0.8, 7, -0.5, C(134, 106, 68), M.Cardboard, 0, 12, 0)
			b(1.1, 0.5, 0.04, 0.96, 5.2, 0.62, C(206, 198, 160))
		end,
		Plante = function(b, r) -- des chaises empilées
			for k = 0, 3 do
				b(2, 0.18, 1.9, 0, 1.7 + k * 0.55, k * 0.12, C(120, 78, 44):Lerp(NOIR, k % 2 * 0.2), M.Fabric)
				b(2, 1.3, 0.16, 0, 2.4 + k * 0.55, -0.9 + k * 0.12, C(120, 78, 44):Lerp(NOIR, k % 2 * 0.2), M.Fabric, -8, 0, 0)
			end
			deux(function(s)
				b(0.16, 5, 0.16, s * 1.06, 0, -0.9, GRIS, M.Metal, -4, 0, 0)
				b(0.16, 3.4, 0.16, s * 1.06, 0, 0.9, GRIS, M.Metal, 4, 0, 0)
			end)
		end,
		Gramophone = function(b, r) -- le téléphone est décroché depuis longtemps
			b(2.4, 2.8, 1.8, 0, 0, 0, BEIGE:Lerp(NOIR, 0.2), M.Wood)
			b(1.4, 0.5, 1.2, -0.3, 2.8, 0, C(62, 58, 50), M.SmoothPlastic, 8, 0, 0)
			b(0.9, 0.06, 0.7, -0.2, 3.3, 0.1, C(150, 144, 124), nil, 8, 0, 0)
			b(0.08, 1.5, 0.08, 1.3, 1.5, 0.3, C(48, 44, 40))
			b(0.3, 1.1, 0.3, 1.3, 0.5, 0.3, C(62, 58, 50), M.SmoothPlastic, 0, 0, 12)
		end,
		Bibliotheque = function(b, r) -- un rayonnage de métal, des cartons sans étiquette
			deux(function(s)
				deux(function(q)
					b(0.2, 8.8, 0.2, s * 2.8, 0, q * 0.85, GRIS, M.Metal)
				end)
			end)
			for k = 0, 4 do
				b(5.8, 0.14, 1.9, 0, 0.4 + k * 2, 0, GRIS, M.Metal)
				if k < 4 then
					b(1.6, 1.3 - k % 2 * 0.3, 1.4, -1.8 + k % 3 * 0.5, 0.54 + k * 2, 0, C(134, 106, 68), M.Cardboard, 0, k * 9 - 12, 0)
					if k ~= 2 then
						b(1.4, 1 + k % 2 * 0.4, 1.3, 1.3 - k % 2 * 0.6, 0.54 + k * 2, 0.1, C(120, 94, 58), M.Cardboard, 0, 14 - k * 11, 0)
					end
				end
			end
		end,
		GrandeCheminee = function(b, r) -- ici, il n'y a jamais eu de feu : un mur de plus, une bouche d'aération, une horloge arrêtée
			local mur = b(10.6, 23.2, 4.6, 0, 0, -0.6, C(194, 172, 112), M.SmoothPlastic)
			mur.Name = "Niveau"
			for _, f in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
				LIEUX.motif(mur, f, "papier", C(194, 172, 112), 5, 5, 0)
			end
			b(10.8, 0.7, 4.8, 0, 0, -0.6, C(146, 130, 90), M.SmoothPlastic)
			b(3, 1.8, 0.14, -2.4, 1.4, 1.74, C(120, 114, 94), M.Metal)
			for k = 0, 4 do
				b(2.6, 0.12, 0.1, -2.4, 1.62 + k * 0.32, 1.84, C(52, 48, 40), M.Metal)
			end
			r(2, 0.24, 1.6, 8, 1.8, C(206, 200, 176), M.SmoothPlastic, "z")
			b(0.1, 0.8, 0.06, 1.6, 9, 1.96, NOIR)
			b(0.08, 0.6, 0.06, 1.84, 8.9, 1.96, NOIR, nil, 0, 0, -70)
		end,
	}
end
local BALAYES = { Garniture = true, Tableau = true, Salon = true, ["Deer Head Sculptur"] = true } -- ce qui était posé sur l'ancien meuble
function LIEUX.mobilier(maison, id, bloc, choix)
	local d, n = maison.dossier, 0
	if not choix then
		return
	end
	local restes = {}
	for _, p in d:GetChildren() do
		if BALAYES[p.Name] and p:IsA("BasePart") then
			table.insert(restes, p)
		end
	end
	for _, m in d:GetChildren() do
		local dessiner = m:IsA("Model") and choix[m.Name]
		if dessiner == nil or not m:IsA("Model") then
			continue
		end
		local repere, t = m:GetPivot(), m:GetExtentsSize()
		if math.abs(repere.LookVector.X) > 0.7 then -- les dimensions sont celles du monde
			t = Vector3.new(t.Z, t.Y, t.X)
		end
		for _, p in restes do
			local ici = p.Parent and repere:PointToObjectSpace(p.Position)
			if ici and math.abs(ici.X) < t.X / 2 + 0.3 and math.abs(ici.Z) < t.Z / 2 + 0.3 and ici.Y > -0.2 and ici.Y < t.Y + 4 then
				p:Destroy()
			end
		end
		if not dessiner then -- ce meuble n'existe pas dans ce lieu : sa boîte s'en va avec lui
			for _, p in d:GetChildren() do
				if p.Name == "Boite" and ((p.Position - repere.Position) * Vector3.new(1, 0, 1)).Magnitude < 0.3 and p.Position.Y - p.Size.Y / 2 < repere.Position.Y + 1 and p.Position.Y + p.Size.Y / 2 > repere.Position.Y then
					p:Destroy()
				end
			end
			m:Destroy()
			continue
		end
		local neuf = Instance.new("Model")
		neuf.Name = m.Name == "GrandLustre" and m.Name or m.Name .. "_" .. id -- le client balance les lustres par leur nom
		local function mettre(taille, cf, couleur, matiere, forme)
			local p = bloc(neuf, taille, Vector3.zero, couleur, matiere, "Piece", forme)
			p.CFrame, p.CanCollide, p.CanTouch = repere * cf, false, false
			p.CastShadow = taille.X * taille.Y * taille.Z > 3
			return p
		end
		dessiner(function(l, h, p, x, y, z, couleur, matiere, rx, ry, rz)
			return mettre(Vector3.new(l, h, p), CFrame.new(x, y + h / 2, z) * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0)), couleur, matiere)
		end, function(diametre, h, x, y, z, couleur, matiere, axe)
			local cf = axe == "x" and CFrame.new(x, y + diametre / 2, z) or axe == "z" and CFrame.new(x, y + diametre / 2, z) * CFrame.Angles(0, math.pi / 2, 0) or CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, 0, math.pi / 2)
			return mettre(Vector3.new(h, diametre, diametre), cf, couleur, matiere, Enum.PartType.Cylinder)
		end, function(nom) -- une pièce de l'ancien meuble, qu'on garde avec sa lumière
			local q = m:FindFirstChild(nom)
			if q then
				q.Parent = neuf
			end
			return q
		end, repere)
		m:Destroy()
		neuf:SetAttribute("Repere", repere) -- un modèle neuf a son pivot au milieu : on garde le pied du meuble et son sens
		neuf.Parent = d
		n += 1
		if n % 30 == 0 then
			task.wait()
		end
	end
	for _, a in LIEUX.BAIN[id] and maison.armoires or {} do
		local invite = a:FindFirstChildOfClass("ProximityPrompt")
		if invite and invite.ObjectText == "Baignoire" then
			invite.ObjectText = LIEUX.BAIN[id]
		end
	end
	for _, p in id == "chateau" and d:GetChildren() or {} do -- ni carrelage, ni porcelaine, ni chaudière au château
		if p.Name == "Lambris" and p.Material == Enum.Material.CeramicTiles then
			p.Color, p.Material = Color3.fromRGB(84, 80, 88), Enum.Material.Cobblestone
		elseif p.Name == "Chaudiere" then
			p.Color, p.Material = p.Size.X > 2 and Color3.fromRGB(92, 88, 94) or p.Color, p.Size.X > 2 and Enum.Material.Cobblestone or p.Material
		elseif p.Name == "Meuble" and p.Material == Enum.Material.SmoothPlastic and p.Color.B > 0.7 then
			p.Color, p.Material = Color3.fromRGB(104, 100, 106), Enum.Material.Slate
		end
	end
end
local function decorer(id, o)
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	for nom, couleur in TERRE[o.neige and "neige" or id] do
		o.terrain:SetMaterialColor(M[nom], couleur)
	end
	local maison = o.maison
	if not maison then
		return
	end
	local rng, d = Random.new(), maison.dossier
	local function piece(taille, cf, couleur, matiere, nom)
		local p = o.bloc(d, taille, cf.Position, couleur, matiere, nom)
		p.CFrame, p.CanCollide, p.CanQuery, p.CastShadow = cf, false, false, false
		return p
	end
	local function est(p, couleur) -- même couleur, à l'arrondi près
		return (p.Color.R - couleur.R) ^ 2 + (p.Color.G - couleur.G) ^ 2 + (p.Color.B - couleur.B) ^ 2 < 1e-4
	end
	LIEUX[id](maison, piece, est, o, rng)
end
-- Rend gene(pied) : vrai si un passage s'ouvre à moins de 7 studs.
function LIEUX.passages(d)
	local portes = {}
	for _, p in d:GetDescendants() do
		if p:IsA("BasePart") and (p.Name == "Porte" or p.Name == "Mur" and p.Size.Y < 5) then -- un battant, ou le linteau d'un passage ouvert
			table.insert(portes, p.Position)
		end
	end
	return function(pied)
		for _, q in portes do
			if math.abs(q.Y - pied.Y) < 12 and ((q - pied) * Vector3.new(1, 0, 1)).Magnitude < 7 then
				return true
			end
		end
		return false
	end
end
-- Le manoir : du bois sombre et chaud, du fer, du cuir, un carrelage ciré où la lumière traîne. Rien n'est ajouté : tout est dans les matières.
function LIEUX.manoir(maison, _, est, o, rng)
	local C, M = Color3.fromRGB, Enum.Material
	local BOIS, FONCE, PLAFOND, ROUGE = C(112, 60, 42), C(66, 30, 25), C(54, 35, 27), C(108, 20, 25)
	local FONCES = { Rambarde = true, Barreau = true, Poutre = true, Poteau = true, Marche = true, Limon = true }
	for n, p in maison.dossier:GetDescendants() do
		if n % 1500 == 0 then
			task.wait()
		end
		if p:IsA("Texture") then
			if p.Name == "rayures" and p.Parent.Name == "PapierPeint" then -- un papier gaufré, vieil or, au-dessus du lambris
				p.Name, p.Texture, p.Color3 = "relief", LIEUX.MOTIFS.relief, C(168, 138, 88)
				p.StudsPerTileU, p.StudsPerTileV, p.Transparency = 4.6, 7.6, 0
			elseif p.Name == "rayures" or p.Name == "damier" then
				p:Destroy()
			elseif p.Parent.Name == "Sol" then
				p.Color3 = p.Color3:Lerp(C(96, 54, 36), 0.7)
			elseif p.Name == "losanges" then
				p.Texture, p.Color3, p.Transparency = LIEUX.MOTIFS.treillis, C(186, 150, 140), 0
				p.StudsPerTileU, p.StudsPerTileV = 5, 5
			end
		elseif p:IsA("BasePart") then
			local q = p.Position
			local dedans = math.abs(q.X) < 42.6 and math.abs(q.Z) < 56.6 and q.Y < 24.5
			if p.Name == "Medaillon" then
				p:Destroy() -- le tapis a maintenant son propre dessin
			elseif p.Name == "PapierPeint" then
				p.Color, p.Material = C(150, 122, 78), M.SmoothPlastic
			elseif p.Name == "Mur" or p.Name == "Salon" and p:FindFirstChild("rayures") then
				p.Color, p.Material = BOIS:Lerp(FONCE, rng:NextNumber(0, 0.28)), M.WoodPlanks
			elseif LIEUX.PEINTS[p.Name] and p.Material == M.SmoothPlastic then
				p.Color, p.Material = p.Name == "Moulure" and C(92, 42, 33) or FONCE, M.Wood
			elseif p.Name == "Plafond" or p.Name == "PlafondEtage" or p.Material == M.Plaster and p.Size.X > 50 then
				p.Color, p.Material = PLAFOND, M.WoodPlanks
			elseif p.Material == M.Marble and p.Name == "Sol" then
				p.Color, p.Material, p.Reflectance = C(98, 54, 36), M.CeramicTiles, 0.12
			elseif p.Name == "Sol" then
				p.Color, p.Reflectance = p.Color:Lerp(C(86, 48, 32), 0.75), 0.05
			elseif p.Name == "Tableau" and (est(p, C(150, 112, 52)) or est(p, C(168, 124, 48))) then -- les cadres : du noyer, seule la plaque reste en laiton
				p.Color, p.Material = C(78, 46, 30), M.Wood
			elseif p.Material == M.Carpet and p.Size.Y < 0.2 and p.Name ~= "Medaillon" and p.Color.G < 0.5 then
				p.Color = ROUGE:Lerp(C(58, 12, 18), p.Position.Y % 0.1 * 6)
			elseif not dedans and (est(p, o.mur) or p.Material == M.WoodPlanks and p.Color.B > p.Color.R * 1.25) then -- dehors, du rondin sombre
				p.Color = C(98, 62, 40):Lerp(Color3.new(), rng:NextNumber(0, 0.16))
			elseif o.neige and p.Material == M.RoofShingles then
				p.Color, p.Material = C(222, 230, 242), M.Snow
			elseif dedans and (FONCES[p.Name] or est(p, o.boiserie)) then
				p.Color, p.Material = FONCE:Lerp(BOIS, rng:NextNumber(0.1, 0.35)), M.Wood
			end
		end
	end
	for _, l in maison.lampes do -- des bougies, pas des ampoules
		l.teinte = C(255, 196, 124)
		l.part.Color, l.lumiere.Color = C(255, 214, 156), C(255, 172, 96)
	end
end
function LIEUX.chateau(maison, piece, est, o, rng) -- pierre, vitraux, bannières… et des armures vides.
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local PIERRE, SOMBRE, VITRAUX = C(112, 108, 114), C(66, 62, 70), { C(132, 34, 44), C(44, 62, 132), C(168, 118, 44), C(52, 104, 72) }
	local d = maison.dossier
	local B = LIEUX.remparts(o, PIERRE, SOMBRE, VITRAUX, rng)
	for n, p in d:GetDescendants() do
		if n % 1500 == 0 then
			task.wait()
		end
		if p.Name == "Rempart" then
			continue
		elseif p:IsA("Texture") then
			if p.Name == "damier" then -- marbre noir et ivoire
				p.Color3 = C(138, 126, 108)
			elseif p.Name == "rayures" or p.Parent and p.Parent.Name == "Sol" then
				p:Destroy()
			end
		elseif p:IsA("BasePart") then
			if p.Name == "PapierPeint" or p.Name == "Mur" or p:FindFirstChild("rayures") then
				p.Color, p.Material = PIERRE:Lerp(SOMBRE, rng:NextNumber(0, 0.35)), M.Cobblestone
			elseif LIEUX.PEINTS[p.Name] and p.Material == M.SmoothPlastic then -- boiseries de chêne noirci, panneaux bordeaux
				if p.Name == "Moulure" then
					p.Color = C(92, 24, 30)
				else
					p.Color, p.Material = p.Color.R > 0.7 and C(72, 48, 34) or C(50, 34, 27), M.Wood
				end
			elseif p.Name == "Plafond" or p.Name == "PlafondEtage" or p.Material == M.Plaster and p.Size.X > 50 then
				p.Color, p.Material = C(66, 50, 42), M.WoodPlanks
			elseif p.Material == M.Marble then
				p.Color, p.Reflectance = C(32, 28, 34), 0.1
			elseif est(p, o.mur) or p.Material == M.WoodPlanks and p.Color.B > p.Color.R * 1.25 then
				p.Color, p.Material = PIERRE:Lerp(SOMBRE, rng:NextNumber(0.1, 0.5)), M.Cobblestone
			elseif est(p, o.boiserie) then
				p.Color = SOMBRE
			elseif p.Name == "Sol" then
				p.Color, p.Material, p.Reflectance = C(78, 76, 84), M.Slate, 0.04
			elseif p.Material == M.RoofShingles then
				p.Color = C(36, 34, 46)
			elseif p.Material == M.Neon and (p.Name == "Croisee" or p.Name == "Vitre" or p.Name == "VitreBow" or p.Name == "OeilDeBoeuf") then
				p.Color = VITRAUX[rng:NextInteger(1, #VITRAUX)]
			elseif p.Name == "Rideau" then
				p.Color = C(84, 22, 30)
			elseif p.Name == "Tableau" and (est(p, C(150, 112, 52)) or est(p, C(168, 124, 48))) then -- des cadres de fer, plus de dorure
				p.Color, p.Material = C(54, 48, 46), M.CorrodedMetal
			elseif (p.Material == M.Wood or p.Material == M.WoodPlanks) and p.Color.R > 0.3 then -- tout le bois noircit
				p.Color = p.Color:Lerp(C(44, 29, 24), 0.55)
			elseif p.Material == M.Carpet and p.Size.Y < 0.2 and p.Name ~= "Medaillon" then
				p.Color = p.Color:Lerp(C(74, 12, 20), 0.6)
			end
		end
	end
	B.torches(maison)
	for _, l in maison.lampes do -- la lumière des torches
		l.teinte = C(255, 150, 74)
		l.part.Color, l.lumiere.Color = l.teinte, l.teinte
	end
	-- Le long des murs : une armure là où il y a la place, une bannière entre deux.
	local armures, gene = 0, LIEUX.passages(d)
	for k, m in table.clone(maison.murs) do
		local base, normale, long = m[1], m[2], m[3]
		if typeof(m[4]) == "number" then
			local pose = false
			for _, x in armures < 6 and { 9, -9, 6.5, -6.5, 4, -4, 0 } or {} do
				local pied = base + normale * 2.5 + (long and V(x, 0, 0) or V(0, 0, x))
				if not pose and not gene(pied) and maison.libre(pied + V(0, 4.2, 0), long and V(4.8, 6, 2.8) or V(2.8, 6, 4.8)) then
					local corps = o.armure()
					if corps then
						pose, armures = true, armures + 1
						corps:PivotTo(CFrame.lookAlong(pied + V(0, corps:GetAttribute("Bas") or 0, 0), normale))
						corps.Name, corps.Parent = "Armure", d
					end
				end
			end
			if not pose and k % 2 == 0 then
				local x = rng:NextNumber(-6, 6)
				for _ = 1, 8 do -- jamais devant une porte
					x = gene(base + normale * 2.5 + (long and V(x, 0, 0) or V(0, 0, x))) and rng:NextNumber(-9, 9) or x
				end
				local cf = CFrame.lookAlong(base + normale * 0.86 + (long and V(x, 0, 0) or V(0, 0, x)), normale)
				piece(V(2.6, 0.18, 0.18), cf * CFrame.new(0, 10.4, 0), C(150, 114, 52), M.Metal, "Banniere")
				piece(V(2.2, 5, 0.08), cf * CFrame.new(0, 7.9, 0), C(112, 24, 32), M.Fabric, "Banniere")
				piece(V(0.9, 0.9, 0.06), cf * CFrame.new(0, 8.6, -0.06) * CFrame.Angles(0, 0, math.pi / 4), C(176, 134, 58), M.Fabric, "Banniere")
				piece(V(0.7, 0.8, 0.08), cf * CFrame.new(-0.7, 5.1, 0) * CFrame.Angles(0, 0, 0.14), C(96, 20, 28), M.Fabric, "Banniere") -- le bas, mité
			end
		end
	end
end
-- Le château vu de dehors : plus un toit du manoir. Donjon, créneaux, tours rondes, châtelet à herse, douves.
function LIEUX.remparts(o, PIERRE, SOMBRE, VITRAUX, rng)
	local C, V, M, A = Color3.fromRGB, Vector3.new, Enum.Material, CFrame.Angles
	local B = chantier(o)
	local bloc, decor, rond = B.bloc, B.decor, B.rond
	local X, Z, HAUT, FER, ARDOISE = 43.2, 57.2, 25, C(38, 36, 42), C(44, 42, 54)
	B.raser({ Croisee = true, Tour = true, Rive = true, OeilDeBoeuf = true, Volet = true, BowWindow = true, VitreBow = true, Croisillon = true, ToitBow = true, ToitPorche = true, Chaise = true, Pot = true, Fleurs = true, PlancheEntree = true }, function(p, bas)
		return bas > 24.2 or p.Position.Z > 56.6 and (p.Name == "Manoir" or p.Name == "Poteau" or p.Name == "Rambarde" or p.Name == "Barreau" or p.Name == "Deco" or p.Name == "Vitre")
	end)
	local function pierre(k)
		return PIERRE:Lerp(SOMBRE, k or rng:NextNumber(0.1, 0.5))
	end
	local function creneaux(x1, x2, z1, z2, y) -- corbeaux, parapet et merlons autour d'un rectangle
		for _, c in { { x2 - x1 + 2, 1.4, (x1 + x2) / 2, z2 + 0.6, true }, { x2 - x1 + 2, 1.4, (x1 + x2) / 2, z1 - 0.6, true }, { 1.4, z2 - z1 + 2, x2 + 0.6, (z1 + z2) / 2 }, { 1.4, z2 - z1 + 2, x1 - 0.6, (z1 + z2) / 2 } } do
			bloc(c[1], 1, c[2], c[3], y - 1, c[4], SOMBRE, M.Slate)
			bloc(c[1], 2.4, c[2] - (c[5] and 0.4 or 0), c[3], y, c[4], pierre(0.3), M.Cobblestone)
			local long = c[5] and c[1] or c[2]
			local n = math.floor(long / 4.8)
			for k = 0, n do
				local e = -long / 2 + 1.1 + k * (long - 2.2) / n
				bloc(c[5] and 2.2 or 1.2, 2, c[5] and 1.2 or 2.2, c[3] + (c[5] and e or 0), y + 2.4, c[4] + (c[5] and 0 or e), pierre(), M.Cobblestone)
			end
		end
	end
	local function ogive(cf, l, h, couleur) -- `cf` : milieu de l'appui, +Z vers le dehors
		local function p(taille, x, y, z, teinte, matiere, tourne)
			local q = decor(taille.X, taille.Y, taille.Z, 0, 0, 0, teinte, matiere)
			q.CFrame = cf * CFrame.new(x, y, z) * A(0, 0, tourne and math.pi / 4 or 0)
		end
		local pointe = l * 0.707
		p(V(l + 1, h + 0.8, 0.5), 0, h / 2, 0.1, SOMBRE, M.Slate)
		p(V(pointe + 0.8, pointe + 0.8, 0.5), 0, h + 0.1, 0.1, SOMBRE, M.Slate, true)
		p(V(l, h, 0.3), 0, h / 2, 0.3, couleur, M.Neon)
		p(V(pointe, pointe, 0.28), 0, h, 0.3, couleur, M.Neon, true)
		p(V(0.2, h + pointe * 0.6, 0.2), 0, h / 2 + pointe * 0.3, 0.42, FER, M.Metal)
		p(V(l, 0.2, 0.2), 0, h * 0.5, 0.42, FER, M.Metal)
	end
	local function toitRond(d, h, x, y, z) -- une pointe d'ardoise, en gradins
		for k = 0, 6 do
			rond(d * (1 - k / 7), h / 7 + 0.05, x, y + k * h / 7, z, ARDOISE:Lerp(FER, k % 2 * 0.4), M.Slate)
		end
		decor(0.3, 5, 0.3, x, y + h - 0.4, z, FER, M.Metal)
		decor(2.6, 1.5, 0.12, x + 1.4, y + h + 2.9, z, C(132, 28, 38), M.Fabric)
	end
	local function tour(x, z, d, y, h, n)
		rond(d, h, x, y, z, pierre(0.28), M.Cobblestone)
		rond(d + 1.4, 0.8, x, y + h - 3.6, z, SOMBRE, M.Slate)
		rond(d + 2.2, 2.8, x, y + h - 2.8, z, pierre(0.2), M.Cobblestone)
		for k = 1, n do
			local a = k / n * math.pi * 2
			local q = bloc(2, 1.8, 1.2, 0, 0, 0, pierre(), M.Cobblestone)
			q.CFrame = CFrame.new(x, y + h + 0.9, z) * A(0, a, 0) * CFrame.new(0, 0, d / 2 + 0.4)
		end
	end
	-- La terrasse qui ferme l'étage, et le chemin de ronde.
	bloc(X * 2, 1.4, Z * 2, 0, HAUT, 0, C(74, 72, 80), M.Slate)
	creneaux(-X, X, -Z, Z, HAUT + 1)
	-- Fenêtres en ogive et contreforts.
	local n = 0
	local function vitrail()
		n += 1
		return n % 4 == 0 and C(40, 46, 78) or VITRAUX[rng:NextInteger(1, #VITRAUX)]
	end
	for _, s in { -1, 1 } do
		for k = 0, 2 do
			local x = s * (20 + k * 8)
			ogive(CFrame.new(x, 4.6, Z), 2.6, 5, vitrail())
			ogive(CFrame.new(x, 16.4, Z), 2.2, 4, vitrail())
			ogive(CFrame.new(x, 16.4, -Z) * A(0, math.pi, 0), 2.2, 4, vitrail())
		end
		for k = 0, 3 do
			bloc(1.8, 19, 2.2, s * (16 + k * 8), 0, Z + 1, pierre(0.4), M.Cobblestone)
			bloc(1.8, 2.4, 1.4, s * (16 + k * 8), 18.4, Z + 0.7, SOMBRE, M.Slate, A(-0.5, 0, 0))
		end
		for _, z in { -40, -20, 0, 20, 40 } do
			ogive(CFrame.new(s * X, 16.4, z) * A(0, s * math.pi / 2, 0), 2.2, 4, vitrail())
		end
		-- Une grosse tour ronde à chaque angle de la rue, une échauguette suspendue à ceux du jardin.
		rond(16.4, 5, s * 48.2, 0, 58.2, SOMBRE, M.Cobblestone)
		tour(s * 48.2, 58.2, 14.4, 4, 35, 10)
		tour(s * 48.2, 58.2, 8.6, 39, 9, 0)
		toitRond(11.4, 12, s * 48.2, 48, 58.2)
		for k, y in { 10, 19, 28 } do
			ogive(CFrame.new(s * 48.2, y, 58.2) * A(0, s * (k - 2) * 0.5, 0) * CFrame.new(0, 0, 7), 1.6, 3.4, vitrail())
		end
		rond(5, 2, s * X, 15, -Z, SOMBRE, M.Slate)
		tour(s * X, -Z, 8, 17, 15, 6)
		toitRond(8, 9, s * X, 32, -Z)
	end
	-- Le donjon, assez avancé pour dépasser des créneaux quand on arrive par la rue.
	bloc(30, 29, 30, 0, HAUT + 1.4, 30, pierre(0.35), M.Cobblestone)
	creneaux(-15, 15, 15, 45, HAUT + 30.4)
	for k = 0, 7 do
		bloc(22 - k * 2.8, 3, 22 - k * 2.8, 0, HAUT + 30.4 + k * 3, 30, ARDOISE:Lerp(FER, k % 2 * 0.4), M.Slate)
	end
	for _, s in { -1, 1 } do
		ogive(CFrame.new(s * 10, 38, 45), 2.4, 6, vitrail())
		ogive(CFrame.new(s * 15, 38, 30) * A(0, s * math.pi / 2, 0), 2.4, 6, vitrail())
	end
	local function disque(d, ep, z, couleur, matiere)
		local q = rond(d, ep, 0, 0, 0, couleur, matiere)
		q.CFrame, q.CanCollide = CFrame.new(0, 43.4, z) * A(0, math.pi / 2, 0), false
	end
	disque(11.4, 0.8, 45.2, SOMBRE, M.Slate) -- la rosace
	disque(9.8, 0.6, 45.5, C(150, 30, 46), M.Neon)
	disque(5.4, 0.6, 45.6, C(48, 66, 150), M.Neon)
	disque(2, 0.7, 45.7, C(214, 158, 58), M.Neon)
	for k = 0, 3 do
		decor(0.3, 9.8, 0.3, 0, 38.5, 45.95, FER, M.Metal, A(0, 0, k * math.pi / 4))
	end
	-- Le châtelet : deux tours, une herse relevée, un passage voûté jusqu'à la porte.
	for _, s in { -1, 1 } do
		tour(s * 10.6, 63, 9, 0, 21, 8)
		ogive(CFrame.new(s * 10.6, 15, 67.4), 1.2, 2.6, vitrail())
		decor(3, 8.6, 0.16, s * 10.6, 5.4, 67.7, C(118, 24, 34), M.Fabric) -- bannière : un écu d'or
		decor(3.4, 0.24, 0.24, s * 10.6, 14, 67.7, C(150, 114, 52), M.Metal)
		decor(1.3, 1.3, 0.1, s * 10.6, 9.4, 67.82, C(190, 146, 62), M.Fabric, A(0, 0, math.pi / 4))
		decor(1.1, 1.1, 0.14, s * 10.6 - 0.8, 4.9, 67.7, C(104, 20, 30), M.Fabric, A(0, 0, math.pi / 4))
		decor(1.1, 1.1, 0.14, s * 10.6 + 0.8, 4.9, 67.7, C(104, 20, 30), M.Fabric, A(0, 0, math.pi / 4))
		bloc(3.4, 3.4, 2.6, s * 5.6, 11, 64.6, pierre(0.4), M.Cobblestone, A(0, 0, math.pi / 4)).CanCollide = false -- le bas de la voûte
	end
	bloc(14, 5.4, 3, 0, 13.4, 64.6, pierre(0.25), M.Cobblestone)
	bloc(14.6, 0.8, 3.8, 0, 18.4, 64.6, SOMBRE, M.Slate)
	for k = -2, 2 do
		bloc(1.8, 1.8, 1.2, k * 2.9, 19.2, 65.6, pierre(), M.Cobblestone)
	end
	bloc(23, 1, 7.6, 0, 14.4, 60.4, SOMBRE, M.Slate) -- le plafond du passage
	for k = -4, 4 do
		decor(0.34, 5, 0.34, k * 1.3, 9.6, 63.2, FER, M.Metal)
		decor(0.6, 0.6, 0.34, k * 1.3, 9.3, 63.2, FER, M.Metal, A(0, 0, math.pi / 4))
	end
	for _, y in { 10.6, 12.6 } do
		decor(11, 0.3, 0.4, 0, y, 63.2, FER, M.Metal)
	end
	-- Les douves, noires, où se reflètent les vitraux ; des gargouilles au bord du vide.
	for _, s in { -1, 1 } do
		local eau = decor(24.4, 0.1, 6.6, s * 28.2, 0.12, 66.4, C(16, 26, 36), M.Glass)
		eau.Reflectance = 0.22
		for _, r in { { 26, 0.9, 63 }, { 26, 0.9, 69.8 } } do
			bloc(r[1], 0.9, r[2], s * 28.2, 0, r[3], SOMBRE, M.Cobblestone)
		end
		for _, e in { -1, 1 } do
			bloc(0.9, 0.9, 6, s * 28.2 + e * 12.6, 0, 66.4, SOMBRE, M.Cobblestone)
		end
		for _, x in { 17, 36 } do
			local cf = CFrame.new(s * x, HAUT + 1.2, Z + 2.6)
			for _, g in { { V(1.2, 1.3, 2.6), V(0, 0, 0), 0 }, { V(1, 0.9, 1.1), V(0, 0.7, 1.6), 0 }, { V(0.3, 0.6, 0.3), V(-0.35, 1.3, 1.5), 0 }, { V(0.3, 0.6, 0.3), V(0.35, 1.3, 1.5), 0 }, { V(0.2, 2.2, 1.4), V(-0.9, 1.2, -0.5), 0.5 }, { V(0.2, 2.2, 1.4), V(0.9, 1.2, -0.5), -0.5 } } do
				decor(g[1].X, g[1].Y, g[1].Z, 0, 0, 0, SOMBRE, M.Slate).CFrame = cf * CFrame.new(g[2]) * A(0, 0, g[3])
			end
		end
	end
	function B.torches(maison) -- quatre vraies flammes à l'entrée
		for _, p in { { 5.7, 67.2 }, { 15.6, 66.2 } } do
			for _, s in { -1, 1 } do
				local x, z = s * p[1], p[2]
				decor(0.3, 1.8, 0.3, x, 6.2, z, FER, M.Metal, A(0.3, 0, 0))
				decor(0.8, 0.4, 0.8, x, 7.8, z + 0.2, FER, M.Metal)
				local flamme = decor(0.5, 0.9, 0.5, x, 8.2, z + 0.2, C(255, 170, 80), M.Neon, A(0, 0.6, 0), "Flamme")
				decor(0.28, 0.6, 0.28, x, 8.9, z + 0.2, C(255, 214, 130), M.Neon, A(0, 0.2, 0.2), "Flamme")
				table.insert(maison.lampes, { part = flamme, lumiere = o.lumiere(flamme, 20, 1.5, C(255, 150, 74)) })
			end
		end
	end
	return B
end
function LIEUX.backrooms(maison, piece, est, o, rng) -- le même papier peint partout, une moquette humide, des néons ; plus une seule fenêtre
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local PAPIER, MOQUETTE, DALLE, NEON = C(194, 172, 112), C(102, 86, 58), C(152, 144, 118), C(255, 242, 202)
	local ENLEVES = { Tableau = true, Rideau = true, Garniture = true, Volet = true, Moulure = true, Lambris = true, Medaillon = true, Poutre = true }
	local d, plafonds, lustres = maison.dossier, {}, {}
	LIEUX.niveau(o, maison, rng, PAPIER, MOQUETTE, DALLE, NEON)
	for n, p in d:GetDescendants() do
		if n % 1500 == 0 then
			task.wait()
		end
		if not p.Parent or p.Name == "Niveau" then
			continue -- parti avec son tableau, ou déjà à sa couleur
		elseif p:IsA("Texture") then
			if p.Name == "rayures" then -- le même motif en creux, répété jusqu'au vertige
				p.Name, p.Texture = "papier", LIEUX.MOTIFS.papier
				p.Color3, p.Transparency, p.StudsPerTileU, p.StudsPerTileV = PAPIER, 0, 5, 5
			elseif p.Parent.Name == "Sol" then
				p:Destroy()
			end
		elseif p:IsA("BasePart") then
			local tapis = p.Name ~= "Sol" and (p.Material == M.Fabric or p.Material == M.Carpet) and p.Size.Y < 0.45 and p.Position.Y > 0.9 and p.Position.Y < 1.6
			if (ENLEVES[p.Name] or tapis or p.Name == "Salon" and p.Material == M.Fabric) and not p:FindFirstChildWhichIsA("ProximityPrompt", true) then
				p:Destroy()
			elseif p.Name == "PapierPeint" or p.Name == "Mur" or (p:FindFirstChild("rayures") or p:FindFirstChild("papier")) then
				p.Color, p.Material = PAPIER, p.Name == "PapierPeint" and p.Material or M.SmoothPlastic
			elseif p.Name == "Plinthe" or p.Name == "Cadre" then
				p.Color = C(146, 130, 90)
			elseif p.Name == "Porte" or p.Name == "Relief" then
				p.Color, p.Material = p.Name == "Porte" and C(134, 118, 78) or C(150, 134, 92), M.SmoothPlastic
			elseif p.Name == "Sol" then
				p.Color, p.Material, p.Reflectance = MOQUETTE:Lerp(C(110, 96, 58), rng:NextNumber(0, 0.5)), M.Carpet, 0.04 -- trempée : un reste de néon y traîne
			elseif p.Name == "Plafond" then
				p.Color, p.Material = DALLE, M.Plaster
				table.insert(plafonds, p)
			elseif p.Position.Y > 9 and p.Position.Y < 13.2 and (p.Name == "Fil" or p.Name == "Douille" or p.Name == "Lampe" or p.Name == "Ampoule" or p.Name == "Piece") then
				table.insert(lustres, p)
			elseif p.Material == M.Neon and (p.Name == "Croisee" or p.Name == "Vitre" or p.Name == "VitreBow" or p.Name == "OeilDeBoeuf") then
				p.Color, p.Material = C(172, 154, 86), M.SmoothPlastic
			elseif p.Name == "Croisee" or est(p, o.mur) or p.Material == M.WoodPlanks and p.Color.B > p.Color.R * 1.25 then
				p.Color = C(172, 154, 86)
			elseif est(p, o.boiserie) then
				p.Color = C(172, 158, 108)
			elseif p.Material == M.RoofShingles then
				p.Color = C(122, 108, 62)
			elseif p.Parent.Name == "Canape" or p.Parent.Name == "Fauteuil" then -- du cuir brun, fatigué
				p.Color, p.Material = C(66, 42, 30):Lerp(C(38, 25, 20), rng:NextNumber(0, 0.5)), M.Leather
			elseif p.Material ~= M.Neon and p.Material ~= M.Glass then -- les meubles déteignent
				p.Color = p.Color:Lerp(C(158, 140, 88), (p.Name == "Poutre" or p.Material == M.Wood or p.Material == M.WoodPlanks) and 0.66 or 0.42)
			end
		end
	end
	for _, l in maison.lampes do -- chaque lampe devient une dalle lumineuse au plafond
		local p = l.part.Position
		l.teinte = NEON
		l.part.Color, l.lumiere.Color = NEON, NEON
		for _, q in p.Y > 1 and p.Y < 13 and plafonds or {} do
			local e = p - q.Position
			if q.Position.Y < 16 and math.abs(e.X) < q.Size.X / 2 - 2 and math.abs(e.Z) < q.Size.Z / 2 - 2 then
				local dalle = piece(V(5, 0.2, 2.4), CFrame.new(p.X, q.Position.Y - q.Size.Y / 2 - 0.08, p.Z), NEON, M.Neon, "Neon")
				piece(V(5.3, 0.16, 2.7), dalle.CFrame * CFrame.new(0, 0.05, 0), C(150, 144, 120), M.Metal, "Neon")
				local neuve = l.lumiere:Clone() -- un lustre voisin a pu emporter l'ancienne : Roblox interdit de replacer un objet détruit
				l.lumiere:Destroy()
				neuve.Parent, l.lumiere, l.part = dalle, neuve, dalle
				for _, r in lustres do -- l'ancien lustre s'en va
					local ecart = (r.Position - p) * V(1, 0, 1)
					if r.Parent and ecart.Magnitude < 3.4 and r.Position.Y > 9 then
						r:Destroy()
					end
				end
				break
			end
		end
	end
	local function rail(l, p, x, z) -- la grille du faux plafond : de longs rails d'un bout à l'autre, les murs les coupent
		piece(V(l, 0.1, p), CFrame.new(x, 12.95, z), C(168, 158, 122), M.SmoothPlastic, "Rail")
	end
	for k = -9, 4 do
		rail(83, 0.22, 0, k * 5.6 + 0.4)
	end
	for k = -7, 7 do
		local x = k * 5.6
		if x > -14 and x < -6.5 then -- la cage d'escalier reste ouverte
			rail(0.22, 33, x, -39)
			rail(0.22, 30, x, 13)
		else
			rail(0.22, 84, x, -14)
		end
	end
	for _, a in d:GetChildren() do -- les appliques dont la lumière est montée au plafond
		if a.Name == "Applique" and not a:FindFirstChildWhichIsA("Light", true) then
			a:Destroy()
		end
	end
	local axe = {} -- le couloir : une file de dalles jusqu'au bout, branchées sur les lampes déjà là
	for _, l in maison.lampes do
		if math.abs(l.part.Position.X) < 5 and l.part.Position.Y > 11 and l.part.Position.Y < 14 then
			table.insert(axe, l)
		end
	end
	for z = 24, -52, -9 do
		local pres, loin = nil, 1e3
		for _, l in axe do
			local e = math.abs(l.part.Position.Z - z)
			if e < loin then
				pres, loin = l, e
			end
		end
		if pres and loin > 5 then
			local dalle = piece(V(5, 0.2, 2.4), CFrame.new(pres.part.Position.X, 12.8, z), NEON, M.Neon, "Neon")
			piece(V(5.3, 0.16, 2.7), dalle.CFrame * CFrame.new(0, 0.05, 0), C(150, 144, 120), M.Metal, "Neon")
			table.insert(maison.lampes, { part = dalle, lumiere = pres.lumiere, teinte = NEON })
		end
	end
	for k, l in maison.lampes do -- un tube sur sept est en fin de vie, toujours les mêmes : le client les fait grésiller (UI.ambiance)
		if k % 7 == 3 and l.part.Name == "Neon" then
			l.part:AddTag("NeonFatigue")
		end
	end
	-- Contre les murs : des piliers sans raison, des classeurs gris, des cadres où l'on ne voit plus rien.
	local gene, compte = LIEUX.passages(d), { 0, 0, 0 }
	local MAX, LARGE = { 10, 9, 9 }, { 3, 2.4, 3.4 }
	for k, m in table.clone(maison.murs) do
		local quoi = k % 3 + 1
		for _, x in typeof(m[4]) == "number" and compte[quoi] < MAX[quoi] and { 8, -8, 5, -5 } or {} do
			local pied = m[1] + m[2] * 1.6 + (m[3] and V(x, 0, 0) or V(0, 0, x))
			if not gene(pied) and maison.libre(pied + V(0, 5, 0), m[3] and V(LARGE[quoi], 8, 1.4) or V(1.4, 8, LARGE[quoi])) then
				compte[quoi] += 1
				local cf = CFrame.lookAlong(pied, m[2])
				if quoi == 1 then
					local pilier = piece(V(2.6, 12.4, 1.8), cf * CFrame.new(0, 6.4, 0), PAPIER, M.SmoothPlastic, "Pilier")
					pilier.CanCollide = true
					for _, f in { Enum.NormalId.Front, Enum.NormalId.Left, Enum.NormalId.Right } do
						LIEUX.motif(pilier, f, "papier", PAPIER, 6, 6, 0)
					end
					piece(V(2.9, 1.2, 2.1), cf * CFrame.new(0, 0.8, 0), C(146, 130, 90), M.Wood, "Pilier")
				elseif quoi == 2 then
					local GRIS = C(92, 94, 90)
					piece(V(2, 5.4, 1.9), cf * CFrame.new(0, 2.9, 0), GRIS, M.Metal, "Classeur").CanCollide = true
					for t = 0, 3 do
						piece(V(1.8, 1.16, 0.1), cf * CFrame.new(0, 0.95 + t * 1.28, -0.98), GRIS:Lerp(C(40, 40, 38), 0.18), M.Metal, "Classeur")
						piece(V(0.6, 0.12, 0.14), cf * CFrame.new(0, 1.2 + t * 1.28, -1.08), C(170, 168, 158), M.Metal, "Classeur")
					end
				else
					local mur = cf * CFrame.new(0, 7, 0.78) * CFrame.Angles(0, 0, rng:NextNumber(-0.06, 0.06))
					piece(V(3, 4, 0.2), mur, C(62, 40, 28), M.Wood, "CadreVide")
					piece(V(2.3, 3.3, 0.12), mur * CFrame.new(0, 0, -0.09), C(24, 21, 18), M.Fabric, "CadreVide")
				end
				break
			end
		end
	end
	for _, m in maison.murs do -- du papier qui se décolle
		local x = rng:NextNumber(-8, 8)
		if typeof(m[4]) == "number" and rng:NextNumber() < 0.7 and not gene(m[1] + (m[3] and V(x, 0, 0) or V(0, 0, x))) then
			local cf = CFrame.lookAlong(m[1] + m[2] * 0.79 + (m[3] and V(x, 0, 0) or V(0, 0, x)), m[2])
			piece(V(0.9, 2.6, 0.06), cf * CFrame.new(1.6, 10, -0.2) * CFrame.Angles(-0.2, 0, 0.1), PAPIER:Lerp(C(255, 255, 255), 0.12), M.Fabric, "Lambeau")
		end
	end
end

-- Les Backrooms n'ont pas de dehors : la rue, le jardin et la maison sont dans une seule salle jaune, trop grande. Le seul trou du mur donne sur la vraie nuit, là où attendent les camionnettes.
function LIEUX.niveau(o, maison, rng, PAPIER, MOQUETTE, DALLE, NEON)
	local C, M = Color3.fromRGB, Enum.Material
	local B = chantier(o)
	local PLINTHE, HAUT = C(146, 130, 90), 13.05 -- le même plafond bas partout ; il ferme aussi le trou de l'escalier et le grand salon
	B.raser({ Croisee = true, Tour = true, Toit = true, Rive = true, OeilDeBoeuf = true, Volet = true, BowWindow = true, VitreBow = true, Croisillon = true, ToitBow = true, ToitPorche = true, Chaise = true, Pot = true, Fleurs = true, PlancheEntree = true, Palissade = true, Soubassement = true }, function(p, bas)
		return bas > 24.2 or p.Position.Z > 56.6 and (p.Name == "Manoir" or p.Name == "Poteau" or p.Name == "Rambarde" or p.Name == "Barreau" or p.Name == "Vitre") or p.Name == "Manoir" and p.Color.R < 0.4 and math.abs(p.Position.X) > 42.2 and p.Position.Y > 11 and p.Size.Z > 50
	end)
	local GARDE = { Hub = true, Barriere = true, Cabane = true, ToitCabane = true, Poubelle = true, Dechet = true, Nain = true, Rue = true, Trottoir = true, Allee = true, Marquage = true, Barbecue = true, Braises = true }
	for _, q in workspace.Decor:GetChildren() do
		local p = q:IsA("Model") and q:GetPivot().Position or q:IsA("BasePart") and q.Position
		if p and not GARDE[q.Name] and math.abs(p.X) < 69 and p.Z > -84 and p.Z < 99 and (q:IsA("Model") or q.Name == "Haie" or q.Name == "Grille" or q.Name == "Massif" or q.Name == "Lierre" or q.Name == "Citrouille" or q.Name == "Voiture" or q.Name == "Pilier" or q.Name == "Boule" or q.Name == "BoiteAuxLettres" or q.Name == "Reverbere" or q.Name == "Piquet" or q.Name == "Rail" or q.Name == "Panneau" or q.Name == "Deco" and (p - Vector3.new(10.6, 4.8, 69.6)).Magnitude < 3) then
			table.insert(retires, q)
			q.Parent = nil
		end
	end
	local function mur(l, p, x, z, y, h) -- du papier peint jusqu'au plafond, une plinthe au pied
		local q = B.bloc(l, h or HAUT, p, x, y or 0, z, PAPIER, M.SmoothPlastic, nil, "Niveau")
		q.CastShadow = false
		for _, face in l > p and { Enum.NormalId.Front, Enum.NormalId.Back } or { Enum.NormalId.Left, Enum.NormalId.Right } do
			LIEUX.motif(q, face, "papier", PAPIER, 6, 6, 0)
		end
		if not y then
			B.decor(l + 0.3, 1.1, p + 0.3, x, 0.3, z, PLINTHE, M.Wood, nil, "Niveau")
		end
		return q
	end
	local function sol(x1, x2, z1, z2, haut)
		local q = B.bloc(x2 - x1, 0.4, z2 - z1, (x1 + x2) / 2, haut - 0.4, (z1 + z2) / 2, MOQUETTE, M.Carpet, nil, "Niveau")
		q.CastShadow = false
	end
	sol(-41.5, 41.5, 70.6, 97.5, 0.62) -- la rue, sous la moquette
	sol(-41.5, 41.5, 56.8, 70.6, 0.16)
	sol(-9.2, 9.2, -84, -75.2, 0.14)
	for _, s in { -1, 1 } do
		sol(s < 0 and -65.5 or 43.2, s < 0 and -43.2 or 65.5, -28.6, 57, 0.14)
		sol(s < 0 and -65.5 or 9.2, s < 0 and -9.2 or 65.5, -84, -57, 0.14)
		mur(1, 41, s * 41.6, 77.2) -- la salle d'arrivée
		mur(24, 1, s * 54, 57.4)
		mur(1, 142, s * 65.6, -13.4) -- le long du jardin
		mur(43.6, 1, s * 43.8, -84.4) -- le fond, ouvert au milieu
	end
	mur(84, 1, 0, 97.6)
	local plafond = B.bloc(132.4, 1, 183, 0, HAUT, 6.6, DALLE, M.CeramicTiles, nil, "Niveau")
	plafond.CastShadow = false
	-- Des cloisons qui ne ferment rien, des piliers sans raison ; jamais sur l'axe de la porte ni aux points d'arrivée.
	for _, c in { { 1, 13, -15, 73 }, { 12, 1, -27, 80 }, { 1, 14, 24, 66 }, { 14, 1, 31, 86 }, { 1, 9, 15.6, 91 }, { 1, 10, -31, 63.4 } } do
		mur(c[1], c[2], c[3], c[4])
	end
	for _, c in { { -22, 90 }, { 22, 76 }, { 34, 74 }, { -36, 90 } } do
		mur(3.6, 3.6, c[1], c[2])
	end
	-- Les néons, au cordeau. Un sur six est mort. Quelques-uns éclairent vraiment et sautent avec les autres.
	local n = 0
	local function neon(x, z, vrai)
		n += 1
		local mort = not vrai and n % 6 == 0
		local q = B.decor(7, 0.3, 3, x, HAUT - 0.24, z, mort and C(120, 114, 88) or NEON, mort and M.SmoothPlastic or M.Neon, nil, "Niveau")
		B.decor(7.5, 0.2, 3.5, x, HAUT - 0.16, z, C(150, 144, 120), M.Metal, nil, "Niveau")
		if vrai then
			table.insert(maison.lampes, { part = q, lumiere = o.lumiere(q, 44, 1.3, NEON), teinte = NEON })
		end
	end
	for _, z in { 63, 77, 91 } do
		for k = -2, 2 do
			neon(k * 15, z, z ~= 77 and k % 2 == 0 or z == 77 and k % 2 ~= 0)
		end
	end
	for _, s in { -1, 1 } do
		for k = -4, 3 do
			neon(s * 54, k * 15 + 3, k % 3 == 0)
		end
		neon(s * 20, -72, true)
		neon(s * 42, -72)
	end
	-- La sortie : verte, la seule couleur du coin.
	local sortie = o.panneau(maison.dossier, Vector3.new(9, 3, 0.4), Vector3.new(0, 11, -83.6), C(24, 96, 58), "SORTIE", 120)
	sortie.TextColor3 = C(224, 255, 226)
	local boitier = sortie.Parent.Parent
	boitier.Name = "Niveau"
	o.lumiere(boitier, 26, 1.4, C(92, 220, 130))
end

return function(o)
	local CONFIG, etat, racine, rgb = o.CONFIG, o.etat, o.racine, o.rgb
	local V, M = Vector3.new, Enum.Material
	local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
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

	-- Le gros lot, un par lieu : { nom, valeur, taille hors tout, pièces }. Trop lourd pour un sac : il se porte à bout de bras, mieux à deux.
	local GROS = {}
	do
		local R, OR, BOIS, FER = CFrame.Angles, rgb(206, 156, 62), rgb(112, 62, 36), rgb(70, 72, 80)
		local d90 = R(0, math.pi / 2, 0)
		local laque, ivoire = rgb(22, 20, 24), rgb(238, 230, 212)
		local piano = {
			{ V(4.6, 0.9, 1.6), V(0, 0.1, -0.9), laque }, { V(3.9, 0.9, 1.2), V(-0.35, 0.1, 0.5), laque }, { V(2.5, 0.9, 1), V(-1.05, 0.1, 1.5), laque },
			{ V(4.66, 0.08, 1.66), V(0, -0.24, -0.9), OR, M.Metal }, { V(3.96, 0.08, 1.26), V(-0.35, -0.24, 0.5), OR, M.Metal }, { V(3.4, 0.06, 2.4), V(-0.4, 0.57, 0.1), rgb(168, 118, 52), M.Metal },
			{ V(4.3, 0.24, 0.9), V(0, -0.1, -2), laque }, { V(3.8, 0.14, 0.7), V(0, 0.08, -2.02), ivoire }, { V(3.8, 0.1, 0.08), V(0, 0.14, -1.66), rgb(150, 24, 34), M.Fabric },
			{ V(4.2, 0.12, 2.9), V(0.1, 1.42, 0.25), laque, nil, nil, R(0, 0, 0.42) }, { V(0.1, 1.5, 0.1), V(1.5, 1.2, -0.2), OR, M.Metal, nil, R(0, 0, 0.1) }, { V(1.7, 0.75, 0.08), V(0, 0.95, -1.35), laque, nil, nil, R(-0.3, 0, 0) },
			{ V(1.2, 0.6, 0.04), V(0, 1, -1.42), ivoire, nil, nil, R(-0.3, 0, 0) }, { V(0.12, 0.7, 0.4), V(0, -0.85, -1.2), OR, M.Metal },
		}
		for _, p in { V(-1.9, -0.95, -1.2), V(1.9, -0.95, -1.2), V(-0.9, -0.95, 1.4) } do
			table.insert(piano, { V(1.1, 0.4, 0.4), p, laque, nil, Cy, true })
			table.insert(piano, { V(0.24, 0.3, 0.3), p - V(0, 0.55, 0), OR, M.Metal, Cy, true })
		end
		for k = 0, 12 do
			if k % 7 ~= 2 and k % 7 ~= 6 then
				table.insert(piano, { V(0.13, 0.12, 0.42), V(-1.74 + k * 0.29, 0.2, -1.9), laque })
			end
		end
		GROS.manoir = { "Piano à queue", 150, V(4.8, 3.2, 4.4), piano }
		local poil, clair, creme = rgb(92, 60, 40), rgb(118, 80, 54), rgb(196, 160, 118)
		local ours = {
			{ V(3.6, 0.3, 3.4), V(0, -1.55, 0), BOIS, M.Wood }, { V(3.8, 0.12, 3.6), V(0, -1.42, 0), rgb(76, 40, 24), M.Wood }, { V(1.5, 0.36, 0.06), V(0, -1.55, -1.72), OR, M.Metal },
			{ V(2.4, 2.2, 1.9), V(0, -0.35, 0.3), poil }, { V(1.5, 1.6, 0.3), V(0, -0.4, -0.72), creme }, { V(2.7, 0.7, 2.1), V(0, -1.05, 0.25), clair },
			{ V(1.7, 1.3, 1.4), V(0, 1.05, 0.05), poil }, { V(0.9, 0.6, 0.7), V(0, 0.82, -0.9), creme }, { V(0.46, 0.3, 0.2), V(0, 1.02, -1.28), NOIR }, { V(0.6, 0.1, 0.1), V(0, 0.66, -1.24), NOIR },
			{ V(3, 0.2, 0.3), V(0, 0.42, -0.1), rgb(170, 40, 44), M.Fabric }, { V(0.5, 1, 0.24), V(0.5, 0, -0.95), rgb(170, 40, 44), M.Fabric, nil, R(0, 0, 0.14) },
		}
		for _, s in { -1, 1 } do
			for _, q in {
				{ V(0.5, 0.5, 0.36), V(s * 0.68, 1.72, 0.1), poil }, { V(0.28, 0.28, 0.1), V(s * 0.68, 1.72, -0.12), creme }, { V(0.2, 0.22, 0.08), V(s * 0.42, 1.24, -0.68), rgb(255, 176, 60), M.Neon }, { V(0.5, 0.14, 0.14), V(s * 0.42, 1.46, -0.66), rgb(58, 36, 26), nil, nil, R(0, 0, s * 0.35) },
				{ V(0.76, 0.76, 1.7), V(s * 1.35, 0.05, -0.5), poil, nil, nil, R(0.35, 0, 0) }, { V(0.8, 0.8, 0.3), V(s * 1.35, 0.36, -1.4), clair, nil, nil, R(0.35, 0, 0) }, { V(0.95, 0.85, 1.7), V(s * 0.8, -1, -0.85), poil }, { V(0.8, 0.7, 0.12), V(s * 0.8, -1, -1.74), creme },
			} do
				table.insert(ours, q)
			end
			for g = -1, 1 do
				table.insert(ours, { V(0.12, 0.12, 0.3), V(s * 1.35 + g * 0.24, 0.24, -1.66), ivoire })
			end
		end
		GROS.ours = { "Ours empaillé", 150, V(3.8, 3.6, 3.6), ours }
		local velours, sombre = rgb(132, 24, 38), rgb(94, 16, 28)
		local trone = {
			{ V(3.2, 0.3, 2.9), V(0, -1.65, 0), rgb(86, 84, 94), M.Slate }, { V(2.6, 0.4, 2.2), V(0, -0.75, -0.05), OR, M.Metal }, { V(2.2, 0.36, 1.9), V(0, -0.45, -0.1), velours, M.Fabric },
			{ V(2.6, 2.7, 0.4), V(0, 0.45, 0.95), OR, M.Metal }, { V(1.9, 2, 0.16), V(0, 0.4, 0.7), velours, M.Fabric }, { V(1.35, 1.35, 0.4), V(0, 1.55, 0.95), OR, M.Metal, nil, R(0, 0, math.pi / 4) }, { V(0.62, 0.62, 0.2), V(0, 1.62, 0.7), rgb(190, 26, 44), M.Neon, nil, R(0, 0, math.pi / 4) },
			{ V(2.62, 0.14, 2.24), V(0, -0.96, -0.05), rgb(140, 98, 34), M.Metal },
		}
		for _, x in { -0.6, 0, 0.6 } do
			for _, y in { -0.1, 0.6 } do
				table.insert(trone, { V(0.16, 0.16, 0.1), V(x, y, 0.6), OR, M.Metal, nil, R(0, 0, math.pi / 4) })
			end
		end
		for _, s in { -1, 1 } do
			for _, q in {
				{ V(0.4, 0.3, 2), V(s * 1.3, 0.3, -0.1), OR, M.Metal }, { V(0.44, 0.12, 1.5), V(s * 1.3, 0.5, -0.05), velours, M.Fabric }, { V(0.56, 0.56, 0.56), V(s * 1.3, 0.34, -1.15), OR, M.Metal, Bo }, { V(0.3, 1, 0.3), V(s * 1.3, -0.3, -0.95), OR, M.Metal },
				{ V(0.36, 0.7, 0.36), V(s * 1.1, -1.2, -0.95), OR, M.Metal }, { V(0.36, 0.7, 0.36), V(s * 1.1, -1.2, 0.9), OR, M.Metal }, { V(0.5, 0.5, 0.5), V(s * 1.3, 2, 0.95), OR, M.Metal, Bo }, { V(0.1, 1.9, 0.1), V(s * 0.98, 0.4, 0.64), sombre, M.Fabric },
			} do
				table.insert(trone, q)
			end
		end
		GROS.chateau = { "Trône du roi", 150, V(3.2, 3.8, 3), trone }
		local rouge, vitre = rgb(176, 36, 40), rgb(196, 226, 232)
		local machine = {
			{ V(2.8, 3.5, 1.9), V(0, 0.05, 0.15), rouge, M.Metal }, { V(2.9, 0.2, 2), V(0, 1.8, 0.15), rgb(120, 22, 28), M.Metal }, { V(2.7, 0.24, 1.7), V(0, -1.76, 0.15), NOIR, M.Metal }, { V(1.8, 2.5, 0.1), V(-0.36, 0.4, -0.84), rgb(40, 44, 52) },
			{ V(1.74, 0.36, 0.12), V(-0.36, 1.4, -0.88), vitre, M.Neon }, { V(1.8, 0.5, 0.12), V(-0.36, -1.25, -0.86), NOIR, M.Metal }, { V(0.56, 0.4, 0.08), V(0.96, 0.9, -0.84), rgb(120, 220, 150), M.Neon }, { V(0.5, 0.9, 0.08), V(0.96, 0.1, -0.84), rgb(196, 198, 204), M.Metal }, { V(0.3, 0.08, 0.06), V(0.96, 0.4, -0.9), NOIR }, { V(0.46, 0.3, 0.1), V(0.96, -0.7, -0.84), NOIR },
		}
		for r = 0, 3 do
			table.insert(machine, { V(1.74, 0.06, 0.2), V(-0.36, 0.84 - r * 0.5, -0.92), rgb(150, 154, 160), M.Metal })
			for k = 0, 3 do
				table.insert(machine, { V(0.36, 0.26, 0.26), V(-0.99 + k * 0.42, 1.05 - r * 0.5, -0.96), ({ rgb(236, 170, 48), rgb(70, 150, 110), rgb(226, 222, 210), rgb(64, 104, 176) })[(k + r) % 4 + 1], M.Metal, Cy, true })
			end
		end
		GROS.backrooms = { "Distributeur", 150, V(2.9, 3.8, 2.2), machine }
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
	function P.plein(joueur)
		local e = etat[joueur]
		return e ~= nil and #e.sac > 0 and places(e) >= P.capacite(joueur, e)
	end
	local function capacite(joueur, e)
		return CONFIG.Places + (joueur:GetAttribute("Classe") == "Carry" and CONFIG.PlacesCostaud or 0) + (joueur:GetAttribute("Outil") == "outil_sacoche" and CONFIG.PlacesSacoche or 0)
	end
	P.capacite = capacite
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
		local article = Catalogue.ParId[joueur:GetAttribute("SacChoisi") or ""]
		local costaud = joueur:GetAttribute("Classe") == "Carry" -- il a déjà le sien : un sac acheté passe par-dessus
		for _, p in corps:GetDescendants() do -- le jet pack laisse la place au butin
			if p.Name == "Dorsal" then
				if p:GetAttribute("Avant") then
					p:SetAttribute("Avant", n > 0 and 1 or 0) -- caché : il reviendra ainsi
				else
					p.Transparency = n > 0 and 1 or 0
				end
			end
		end
		if n > 0 and (article or not costaud or corps:GetAttribute("Cape")) then
			Catalogue.poserSac(corps, article, costaud and 2.2 + n * 0.12 or 0.9 + n * 0.32, o.accrocher, "SacButin")
		end
	end

	local function assembler(objet, pieces)
		for _, d in pieces do
			local ovale = d[5] == Bo and not (d[1].X == d[1].Y and d[1].Y == d[1].Z)
			local p = o.creerPart({ Name = "Morceau", Size = d[1], CFrame = objet.CFrame * CFrame.new(d[2]) * (d[6] == true and DEBOUT or d[6] or CFrame.identity), Color = d[3], Material = d[4] or M.SmoothPlastic, Shape = not ovale and d[5] or nil, Anchored = false, CanCollide = false, Massless = true }, objet)
			if ovale then
				Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
			end
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = objet, p, p
		end
	end
	local function creerButin(def, position)
		local maison = o.manche().maison
		local objet = o.creerPart({ Name = "Butin", Size = V(2, 2, 2), Transparency = 1, CanCollide = false }, maison.dossier)
		objet:SetAttribute("Nom", def[1])
		objet:SetAttribute("Valeur", def[2])
		objet:SetAttribute("Places", def[3])
		objet:SetAttribute("Compte", def == DIADEME and 2 or 1)
		assembler(objet, def[4])
		o.lumiere(objet, def == DIADEME and 16 or 8, def == DIADEME and 2 or 1.2, rgb(255, 196, 96))
		objet:AddTag("Butin") -- le client le retrouve sans parcourir les milliers de pièces de la maison
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = def[1], def[1] .. "  $" .. def[2] .. (def == DIADEME and "  (compte double)" or "")
		prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = 0.5, 7, false
		prompt.Parent = objet
		prompt.PromptButtonHoldBegan:Connect(function(joueur)
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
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
			if e.gros then
				o.alerte({ joueur }, "Tu as les pattes prises !", nil, 1.6)
				return
			elseif places(e) + def[3] > capacite(joueur, e) then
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

	-- Le gros lot. `porteurs` : le premier le tient, l'objet suit son corps ; chaque client le dessine entre les deux quand ils sont deux.
	local function majGros(g)
		local tenu, h = g.porteurs[1], g.porteurs[1] and racine(g.porteurs[1])
		if g.lien then
			g.lien:Destroy()
			g.lien = nil
		end
		g.objet.Anchored, g.objet.Massless = not h, true
		if h then
			local l = Instance.new("Weld")
			l.Name, l.Part0, l.Part1 = "Lien", h, g.objet
			l.C0 = CFrame.new(0, g.objet.Size.Y / 2 - CONFIG.GrosLot.sol, -g.objet.Size.Z / 2 - 1.4)
			l.Parent = g.objet
			g.lien = l
		end
		for k = 1, 2 do
			g.objet:SetAttribute("Porteur" .. k, g.porteurs[k] and g.porteurs[k].UserId or nil)
		end
		g.objet.ProximityPrompt.ActionText = tenu and "Prendre l'autre bout" or "Soulever : " .. g.def[1] .. "  $" .. g.def[2]
		for _, j in g.porteurs do
			j:SetAttribute("Porte", g.def[1] .. ":" .. g.def[2] .. ":" .. #g.porteurs)
		end
	end
	local function lacherGros(joueur, ou, muet)
		local e, m = etat[joueur], o.manche()
		local g = m and m.gros
		if not (e and e.gros) then
			return false
		end
		e.gros = nil
		joueur:SetAttribute("Porte", nil)
		local k = g and table.find(g.porteurs, joueur)
		if not k then
			return false
		end
		table.remove(g.porteurs, k)
		majGros(g)
		if not g.porteurs[1] then
			local h = racine(joueur)
			local p = ou or h and h.Position.Y > -60 and h.Position + h.CFrame.LookVector * 2.4 or e.derniereposition or V(0, 1, 0)
			g.objet.CFrame = CFrame.new(p.X, hauteurSol(p) + g.objet.Size.Y / 2, p.Z) * CFrame.Angles(0, h and math.atan2(-h.CFrame.LookVector.X, -h.CFrame.LookVector.Z) or 0, 0)
			if not muet then
				o.jouerSon("bonk", g.objet.Position, 1.2)
				o.effetClient:FireAllClients("chute", g.objet.Position)
				o.bruit(joueur, CONFIG.PorteeBruit.porte)
			end
		end
		return true
	end
	local function soulever(joueur)
		local m, e, h = o.manche(), etat[joueur], racine(joueur)
		local g = m and m.gros
		if not (g and not m.finie and m.intrus[joueur] == "actif" and e and h) or e.cache or not g.objet.Parent then
			return
		elseif e.gros then
			lacherGros(joueur)
			return
		elseif #g.porteurs >= 2 then
			return
		end
		table.insert(g.porteurs, joueur)
		e.gros, e.derniereposition = g, h.Position
		majGros(g)
		o.changerAllure(joueur, "marche")
		o.jouerSon("tiroir", h.Position, 0.8)
		if #g.porteurs == 2 then
			o.alerte(g.porteurs, "À deux, ça roule !", VERT, 1.8)
		elseif not g.vu then -- la première fois, toute la bande est prévenue
			g.vu = true
			for j, s in m.intrus do
				if j ~= joueur and s == "actif" then
					o.alerte({ j }, joueur.DisplayName .. " porte le gros lot : va l'aider !", rgb(255, 190, 60), 3)
				end
			end
		end
	end
	local function semerGros(m, lieux, rng)
		local def = GROS[m.lieu == "manoir" and rng:NextNumber() < 0.5 and "ours" or m.lieu]
		rng:Shuffle(lieux)
		local ici
		for _, p in lieux do -- au rez-de-chaussée, là où il tient
			if p.Y > -1 and p.Y < 6 and p.Z > -56 then
				ici = ici or p
				if m.maison.libre(V(p.X, 1.8 + def[3].Y / 2, p.Z), def[3] - V(0, 0.8, 0)) then
					ici = p
					break
				end
			end
		end
		if not ici then
			return
		end
		table.remove(lieux, table.find(lieux, ici))
		local objet = o.creerPart({ Name = "Butin", Size = def[3], CFrame = CFrame.new(ici.X, hauteurSol(ici) + def[3].Y / 2, ici.Z) * CFrame.Angles(0, rng:NextInteger(0, 3) * math.pi / 2, 0), Transparency = 1, CanCollide = false }, m.maison.dossier)
		for nom, valeur in { Nom = def[1], Valeur = def[2], Places = 99, Compte = CONFIG.GrosLot.compte, Gros = true } do
			objet:SetAttribute(nom, valeur)
		end
		assembler(objet, def[4])
		o.lumiere(objet, 12, 1, rgb(255, 196, 96))
		objet:AddTag("Butin")
		objet:AddTag("GrosLot")
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.HoldDuration, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = def[1], CONFIG.GrosLot.maintien, CONFIG.GrosLot.portee, false
		prompt.Parent = objet
		o.brancher(prompt, soulever)
		m.gros = { objet = objet, def = def, porteurs = {}, portes = {}, prochain = 0 }
		for _, p in m.maison.dossier:GetChildren() do
			if p.Name == "Porte" then
				table.insert(m.gros.portes, p)
			end
		end
		majGros(m.gros)
	end
	-- Une porte fermée s'ouvre quand on marche dessus, raton ou chasseur : pas de touche à chercher en pleine fuite. E sert à la refermer.
	local function pousser(m)
		if not CONFIG.PortesPoussees then
			return
		end
		if not m.portes then
			m.portes = {}
			for _, p in m.maison.dossier:GetChildren() do
				if p.Name == "Porte" and p:FindFirstChildOfClass("ProximityPrompt") then
					table.insert(m.portes, p)
				end
			end
		end
		local function essayer(j)
			local h = racine(j)
			local v = h and not h.Anchored and h.AssemblyLinearVelocity * V(1, 0, 1)
			if not v or v.Magnitude < 2 then
				return
			end
			local sens, portee = v.Unit, 4 + v.Magnitude * 0.15 -- plus on court, plus tôt elle s'ouvre
			for _, porte in m.portes do
				local prompt, d = porte:FindFirstChildOfClass("ProximityPrompt"), porte.Position - h.Position
				local avant = (d * V(1, 0, 1)):Dot(sens)
				if math.abs(d.Y) < 5 and avant > 0 and avant < portee and ((d - sens * avant) * V(1, 0, 1)).Magnitude < 3 and prompt and prompt.ActionText == "Ouvrir" and o.actions[prompt] then
					o.actions[prompt](j)
				end
			end
		end
		for j, s in m.intrus do
			if s == "actif" and not etat[j].cache then
				essayer(j)
			end
		end
		if typeof(m.proprio) == "Instance" and os.clock() > m.reveil then
			essayer(m.proprio)
		end
	end
	-- Dix fois par seconde : qui le tient encore, et le vacarme.
	local function ticGros(m, t)
		local g = m.gros
		for _, j in table.clone(g.porteurs) do
			local h, e = racine(j), etat[j]
			local avant = e and e.derniereposition
			if not (h and e) or m.intrus[j] ~= "actif" or e.cache or avant and (h.Position - avant).Magnitude > 14 then
				lacherGros(j, avant)
			end
		end
		local a, b = g.porteurs[1], g.porteurs[2]
		if b and (racine(a).Position - racine(b).Position).Magnitude > CONFIG.GrosLot.ecart then
			lacherGros(b)
			o.alerte({ a, b }, "Trop loin l'un de l'autre !", ROUGE, 1.8)
			b = nil
		end
		local h = a and racine(a)
		local v = h and h.AssemblyLinearVelocity * V(1, 0, 1) or V(0, 0, 0)
		if v.Magnitude < 2 then
			return
		end
		if t > g.prochain then
			g.prochain = t + CONFIG.GrosLot.cadence
			local discret = b and a:GetAttribute("Allure") == "discret"
			if not discret then
				o.jouerSon("craquement", h.Position, b and 0.25 or 0.6)
				o.bruit(a, b and CONFIG.GrosLot.bruitDeux or CONFIG.GrosLot.bruitSeul)
			end
		end
	end

	-- Six objets de plus que demandé (sauf contrat), tirés au sort : le cerf ne peut pas tous les garder.
	function P.semer(lieux, quota, rng)
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		local m = o.manche()
		local equipe = {}
		for j in m.intrus do
			table.insert(equipe, j)
		end
		P.garer(equipe)
		m.butins, m.pieges, m.traces, m.livres, m.quota, m.argent = {}, {}, {}, 0, quota, 0
		m.contrat, m.debut = P.contrat, os.clock()
		tableau:SetAttribute("Quota", quota)
		tableau:SetAttribute("Livres", 0)
		tableau:SetAttribute("Argent", 0)
		semerGros(m, lieux, rng)
		local melange = table.clone(BUTINS)
		rng:Shuffle(melange)
		for k = 1, math.min(quota + (m.contrat.choix or 6), #lieux) do
			table.insert(m.butins, creerButin(k == 1 and DIADEME or melange[(k - 2) % #melange + 1], table.remove(lieux, rng:NextInteger(1, #lieux))))
		end
		if m.contrat.prix then -- jamais le diadème : il vaut déjà double
			local objet = m.butins[2]
			local valeur = objet:GetAttribute("Valeur") * m.contrat.prix
			objet:SetAttribute("Valeur", valeur)
			objet.ProximityPrompt.ActionText = objet:GetAttribute("Nom") .. "  $" .. valeur .. "  (commande)"
			m.commande = objet:GetAttribute("Nom")
		end
		if P.plans and P.plans.nocturne then
			P.plans.nocturne(m, lieux, P, o)
		end
	end

	-- Le grand hall du hub, à l'ouest de la décharge : on arrive ici. L'escalier au nord, le passage vers la décharge à l'est, la porte de garage à l'ouest, sur la forêt.
	-- `d` : le dossier du hub, caché pendant les parties. Mêmes outils que Hub.place.
	-- La matière de la décharge et du hall : papier gaufré, parquet, tapis à treillis, rouille qui coule, béton fendu. Des images posées sur les grandes faces, aucune pièce de plus.
	-- La rouille doit rester une exception : tout le hub portait la même. Chaque pièce de tôle prend une matière selon ce qu'elle est ; une grande caisse sur quatre reste rouillée. Rend ce que porte chaque caisse.
	local function varier(d)
		local M, NOIR, caisses, vues = Enum.Material, Color3.new(), {}, { 0, 0 }
		for _, p in d:GetDescendants() do
			if not p:IsA("Part") or p.Name ~= "Hub" or p.Material ~= M.CorrodedMetal then
				continue
			end
			local s = p.Size
			local petit, grand = math.min(s.X, s.Y, s.Z), math.max(s.X, s.Y, s.Z)
			local moyen = s.X + s.Y + s.Z - petit - grand
			if p.Shape == Enum.PartType.Cylinder then
				vues[1] += 1
				p.Material = vues[1] % 3 == 0 and M.CorrodedMetal or M.Metal
			elseif moyen < 1.4 then
				p.Material = M.Metal -- poutres, montants : de l'acier peint
			elseif s.Y <= 1 and moyen >= 4 then
				p.Material, p.Color = M.RoofShingles, p.Color:Lerp(NOIR, 0.15)
			else
				vues[2] += 1
				local genre = moyen < 6 and "peint" or ({ "peint", "delave", "moisi", "rouille" })[vues[2] % 4 + 1]
				p.Material, caisses[p] = genre == "rouille" and M.CorrodedMetal or M.Metal, genre
			end
		end
		return caisses
	end
	function P.vieillir(d)
		local F, M, C, BLANC, rng = Enum.NormalId, Enum.Material, Color3.fromRGB, Color3.new(1, 1, 1), Random.new(12)
		local caisses, murs = varier(d), 0
		for _, p in d:GetDescendants() do
			if not p:IsA("Part") or p.Shape ~= Enum.PartType.Block or p.Transparency > 0.05 or p.Name ~= "Hub" then
				continue
			end
			local s, m, hall = p.Size, p.Material, p.Position.X < -56
			local plat = s.Y <= math.min(s.X, s.Z)
			local large, haut = plat and s.X or math.max(s.X, s.Z), plat and s.Z or s.Y
			if large * haut < 34 or math.min(large, haut) < 3.4 then
				continue
			end
			local function poser(face, nom, couleur, u, v, voile, rang)
				local t = LIEUX.motif(p, face, nom, couleur, u, v, voile)
				t.ZIndex = rang or 1
				return t
			end
			if plat then
				if m == M.WoodPlanks then
					local dessous = p.Position.Y > 8
					poser(dessous and F.Bottom or F.Top, dessous and "planches" or "parquet", p.Color:Lerp(BLANC, dessous and 0.3 or 0.42), 9, 9, 0)
					if not dessous then
						poser(F.Top, "usure", C(24, 15, 11), 21, 21, 0.72, 3).OffsetStudsU = rng:NextNumber(0, 20)
					end
				elseif m == M.Carpet then
					poser(F.Top, "treillis", BLANC:Lerp(p.Color, 0.35), 4.6, 4.6, 0)
					poser(F.Top, "usure", C(30, 16, 14), 13, 13, 0.7, 3)
				elseif m == M.Concrete or m == M.Asphalt then
					poser(F.Top, "usure", p.Color:Lerp(C(14, 12, 14), 0.6), rng:NextNumber(13, 24), rng:NextNumber(13, 24), 0.6, 2).OffsetStudsU = rng:NextNumber(0, 16)
					if rng:NextNumber() < 0.45 then -- une seule fente par dalle
						poser(F.Top, rng:NextNumber() < 0.5 and "fissure" or "lezarde", BLANC, math.max(large, 9), math.max(haut, 9), 0.25, 3)
					end
				elseif m == M.DiamondPlate then
					poser(F.Top, "usure", C(40, 38, 40), 14, 14, 0.6, 2)
				end
			else
				for _, face in s.X > s.Z and { F.Front, F.Back } or { F.Left, F.Right } do
					if m == M.WoodPlanks and hall and s.Y > 15 then -- les murs du hall : un vieux papier au-dessus du lambris
						poser(face, "relief", C(126, 84, 52), 8, 8, 0)
						poser(face, "coulure", BLANC, 14, s.Y, 0.62, 2).OffsetStudsU = rng:NextNumber(0, 13)
						poser(face, "ombre", BLANC, large, s.Y, 0.3, 3)
					elseif m == M.WoodPlanks then
						poser(face, "planches", p.Color:Lerp(BLANC, 0.34), 7, 7, 0)
						poser(face, "ombre", BLANC, large, s.Y, 0.45, 3)
					elseif m == M.Plaster then -- le club : un papier gaufré violet
						poser(face, "relief", p.Color:Lerp(BLANC, 0.25), 6, 6, 0)
						poser(face, "ombre", BLANC, large, s.Y, 0.35, 3)
					elseif caisses[p] then -- la tôle des conteneurs : laquée, délavée, moisie ou rouillée
						local genre = caisses[p]
						if genre == "rouille" then
							poser(face, "ruissellement", C(150, 82, 46), rng:NextNumber(9, 14), s.Y, 0.45, 2).OffsetStudsU = rng:NextNumber(0, 7)
						elseif genre == "delave" then
							poser(face, "coulure", p.Color:Lerp(BLANC, 0.55), rng:NextNumber(10, 15), s.Y, 0.55, 2).OffsetStudsU = rng:NextNumber(0, 9)
						elseif genre == "moisi" then
							poser(face, "moisi", C(96, 116, 84), rng:NextNumber(10, 15), s.Y, 0.45, 2).OffsetStudsU = rng:NextNumber(0, 9)
						end
						poser(face, "ombre", BLANC, large, s.Y, 0.4, 3)
					elseif m == M.Brick or m == M.Concrete then -- deux murs voisins ne portent pas la même trace
						murs += 1
						local trace = ({ "humide", "coulure", "lezarde" })[murs % 3 + 1]
						poser(face, trace, BLANC, trace == "lezarde" and math.max(large, 12) or 11, s.Y, 0.4, 2)
						poser(face, "ombre", BLANC, large, s.Y, 0.5, 3)
					end
				end
			end
		end
	end
	function P.hall(d, h)
		local C, V, Cy = Color3.fromRGB, Vector3.new, Enum.PartType.Cylinder
		local NOYER, SOMBRE, NOIR, VELOURS, GALON, LAITON, CIRE, FLAMME = C(84, 50, 34), C(50, 31, 24), C(22, 20, 22), C(116, 18, 26), C(196, 150, 70), C(168, 128, 62), C(226, 206, 170), C(255, 178, 84)
		local ROUILLE, FER = C(118, 58, 36), C(58, 56, 60)
		local groupes = {}
		local SCULPTES = { Horloge = "hub_horloge", Malle = "hub_malle", Globe = "hub_globe", Gramophone = "hub_gramophone", Telescope = "hub_telescope", Bibliotheque = "bibliotheque", Fauteuil = "fauteuil" }
		local centre = CFrame.new(h.HUB + V(-79, 0, 0.5))
		local rng = Random.new(31)
		local function ici(x, y, z, angle)
			return centre * CFrame.new(x, y, z) * CFrame.Angles(0, math.rad(angle or 0), 0)
		end
		local function b(taille, cf, couleur, matiere, forme)
			local p = h.bloc(d, taille, cf.Position, couleur, matiere, "Hub", forme)
			p.CFrame = cf
			p.CastShadow = taille.Magnitude > 5 and matiere ~= M.Neon
			return p
		end
		local function vu(...) -- décor pur : ni choc, ni ombre
			local p = b(...)
			p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
			return p
		end
		local function invisible(taille, cf)
			local p = b(taille, cf, NOIR)
			p.Transparency, p.CanQuery, p.CastShadow = 1, false, false
		end
		local function bougie(part, portee, force) -- le script Menu fait trembler ces lumières
			local l = h.lumiere(part, portee, force, FLAMME)
			l.Name = "LueurBougie"
		end
		local function meuble(nom, x, z, angle, y, t)
			local m = h.poserDecor(nom, ici(x, y or 0.3, z, angle), t or 1, d)
			if m and SCULPTES[nom] then
				table.insert(groupes, { SCULPTES[nom], ici(x, y or 0.3, z, angle), nil, { m } })
			end
		end
		local function sculpter(nom, cf, echelle, batir) -- les cubes que bâtit cette fonction laisseront la place à un objet sculpté (modeles/props)
			local n = #d:GetChildren()
			batir()
			local neufs = {}
			for k, p in d:GetChildren() do
				if k > n then
					table.insert(neufs, p)
				end
			end
			table.insert(groupes, { nom, cf, echelle, neufs })
		end

		---------------- Sol, murs, plafond : 42 sur 36, 21 de haut
		for k = 0, 5 do -- un parquet large, chaque lame d'un ton
			b(V(42, 0.6, 5.96), ici(0, 0, -15 + k * 6), SOMBRE:Lerp(NOYER, 0.2 + k * 37 % 5 * 0.12), M.WoodPlanks).Reflectance = 0.04
		end
		local function mur(x, y, z, l, haut, prof)
			b(V(l, haut, prof), ici(x, y + haut / 2, z), C(52, 38, 36), M.WoodPlanks)
		end
		mur(0, 0, -18.4, 43.6, 22, 0.8) mur(0, 0, 18.4, 43.6, 22, 0.8)
		mur(-21.4, 0, -10.75, 0.8, 22, 15.3) mur(-21.4, 0, 15.75, 0.8, 22, 5.3) mur(-21.4, 12, 5, 0.8, 10, 16.2) -- autour du garage : de -3,1 à 13,1
		mur(21.4, 0, -11.2, 0.8, 22, 14.6) mur(21.4, 0, 11.2, 0.8, 22, 14.6) mur(21.4, 8.2, 0, 0.8, 13.8, 7.8) -- autour du passage
		b(V(44, 0.8, 38), ici(0, 22.4, 0), SOMBRE, M.WoodPlanks)
		for k = -2, 2 do
			b(V(0.9, 1.1, 36), ici(k * 8.4, 21.5, 0), NOYER:Lerp(NOIR, 0.35), M.Wood)
		end
		for _, z in { -6, 6 } do
			b(V(42, 0.8, 0.8), ici(0, 21.3, z), NOYER:Lerp(NOIR, 0.35), M.Wood)
		end
		for _, s in { -1, 1 } do -- le toit, qu'on voit dépasser des conteneurs
			b(V(46, 0.8, 23.4), ici(0, 27.6, s * 10) * CFrame.Angles(math.rad(s * 28), 0, 0), C(40, 38, 48), M.Slate)
			b(V(0.7, 10, 18), ici(s * 21.4, 24.6, 0), C(66, 44, 36), M.WoodPlanks).CanCollide = false
		end
		b(V(3, 9, 3), ici(-12, 30, 11), C(88, 60, 54), M.Brick)
		-- Boiserie basse, moulures et pilastres. { x, z, longueur, angle } : le mur est derrière.
		local function boiserie(x, z, long, angle, y)
			local cf = ici(x, y or 0.3, z, angle)
			vu(V(long, 5, 0.3), cf * CFrame.new(0, 2.5, 0.1), NOYER, M.WoodPlanks)
			vu(V(long, 0.4, 0.6), cf * CFrame.new(0, 5.1, 0.2), SOMBRE, M.Wood)
			vu(V(long, 0.8, 0.5), cf * CFrame.new(0, 0.4, 0.2), SOMBRE, M.Wood)
			local n = math.max(1, math.floor(long / 3.4))
			for k = 1, n do
				vu(V(long / n - 0.9, 3, 0.12), cf * CFrame.new((k - (n + 1) / 2) * long / n, 2.9, 0.28), NOYER:Lerp(SOMBRE, 0.55), M.Wood)
			end
		end
		boiserie(0, 17.9, 42, 180) boiserie(0, -17.9, 42, 0)
		boiserie(-20.9, -10.75, 14.4, 90) boiserie(-20.9, 15.8, 4.4, 90) boiserie(20.9, -11, 14, -90) boiserie(20.9, 11, 14, -90)
		for _, q in { { -20.6, -17.6 }, { 20.6, -17.6 }, { -20.6, 17.6 }, { 20.6, 17.6 }, { -8, 17.7 }, { 8, 17.7 }, { -20.7, -3.6 }, { -20.7, 13.6 }, { 20.7, -4.5 }, { 20.7, 4.5 } } do
			vu(V(1.2, 21, 1.2), ici(q[1], 11, q[2]), SOMBRE, M.Wood)
			vu(V(1.7, 1.1, 1.7), ici(q[1], 0.8, q[2]), NOYER:Lerp(NOIR, 0.4), M.Wood)
			vu(V(1.8, 0.9, 1.8), ici(q[1], 20.4, q[2]), LAITON:Lerp(NOIR, 0.35), M.Wood)
		end

		---------------- Le grand escalier, et sa galerie
		local GAL, PAS = 7.5, 0.6 -- hauteur du plancher de la galerie, hauteur d'une marche
		local barres = { [-1] = {}, [1] = {} } -- la rampe de chaque côté, et ses barreaux
		for k = 1, 12 do
			local y, large = k * PAS + 0.3, k < 4 and 15 - k * 1.2 or 11
			b(V(large, y, 1.02), ici(0, y / 2, 1 - k), SOMBRE:Lerp(NOYER, 0.35), M.Wood)
			sculpter("hub_marche", ici(0, y - 0.46, 0.93 - k), V((large + 0.3) / 10, 1, 1), function()
				vu(V(large + 0.3, 0.16, 1.2), ici(0, y + 0.02, 1.06 - k), NOYER, M.Wood)
				vu(V(5.6, 0.1, 1.22), ici(0, y + 0.12, 1.06 - k), VELOURS, M.Carpet)
			end)
			vu(V(5.62, PAS, 0.08), ici(0, y - PAS / 2 + 0.1, 1.68 - k), VELOURS:Lerp(NOIR, 0.18), M.Carpet)
			vu(V(6, 0.12, 0.12), ici(0, y - PAS + 0.26, 1.76 - k), LAITON, M.Metal) -- la tringle
			if k >= 4 then
				for _, s in { -1, 1 } do
					table.insert(barres[s], vu(V(0.36, 2.6, 0.36), ici(s * 5.2, y + 1.3, 1 - k), NOYER:Lerp(NOIR, 0.25), M.Wood))
				end
			end
		end
		for _, s in { -1, 1 } do
			local bas, haut = ici(s * 5.2, 5.5, -2.6).Position, ici(s * 5.2, GAL + 2.9, -11.2).Position
			local rampe = b(V(0.7, 0.5, (haut - bas).Magnitude + 0.5), CFrame.lookAt(bas:Lerp(haut, 0.5), haut), SOMBRE, M.Wood)
			rampe.CanQuery = false
			table.insert(barres[s], rampe)
			table.insert(groupes, { "rampe_escalier", ici(s * 5.2, 2.75, -6.95), V(1, 1.04, 0.99), barres[s] })
			sculpter("hub_pilier_escalier", ici(s * 5.6, 0.3, -2.4), V(1.15, 1.35, 1.15), function() -- le départ de rampe, et son globe de bougies
				b(V(1.3, 5.4, 1.3), ici(s * 5.6, 3, -2.4), SOMBRE, M.Wood)
				b(V(1.7, 0.4, 1.7), ici(s * 5.6, 5.8, -2.4), LAITON, M.Metal)
				for q = -1, 1 do
					vu(V(0.36, 1.2 - math.abs(q) * 0.3, 0.36), ici(s * 5.6 + q * 0.5, 6.5, -2.4), CIRE, M.SmoothPlastic)
					vu(V(0.2, 0.5, 0.2), ici(s * 5.6 + q * 0.5, 7.3 - math.abs(q) * 0.2, -2.4), FLAMME, M.Neon)
				end
			end)
			-- La galerie, de chaque côté du palier
			b(V(15.6, 0.7, 6.6), ici(s * 13.2, GAL - 0.35, -14.7), NOYER, M.WoodPlanks)
			b(V(15.6, 0.9, 0.7), ici(s * 13.2, GAL - 0.5, -11.3), SOMBRE, M.Wood)
			for n = 0, 2 do -- trois travées de garde-corps, de 4,6 studs
				local milieu = 13.1 + (n - 1) * 4.6
				sculpter("hub_rampe", ici(s * milieu, GAL, -11.4), V(4.6 / 6, 0.89, 1), function()
					b(V(4.6, 0.4, 0.6), ici(s * milieu, GAL + 2.9, -11.4), SOMBRE, M.Wood)
					for k = -1, 1 do
						vu(V(0.36, 2.8, 0.36), ici(s * (milieu + k * 1.5), GAL + 1.4, -11.4), NOYER:Lerp(NOIR, 0.25), M.Wood)
					end
				end)
			end
			invisible(V(15.2, 2.8, 0.4), ici(s * 13.2, GAL + 1.4, -11.4))
			for _, x in { 5.8, 20.4 } do
				sculpter("hub_pilier_escalier", ici(s * x, GAL, -11.4), V(0.8, 0.88, 0.8), function()
					b(V(0.9, 3.8, 0.9), ici(s * x, GAL + 1.9, -11.4), SOMBRE, M.Wood)
					vu(V(0.7, 0.7, 0.7), ici(s * x, GAL + 4, -11.4), LAITON, M.Metal, Enum.PartType.Ball)
				end)
			end
			b(V(1, GAL, 1), ici(s * 12.8, GAL / 2, -11.6), SOMBRE, M.Wood)
			vu(V(3.4, 0.5, 0.5), ici(s * 12.8, GAL - 1.1, -11.6), SOMBRE, M.Wood)
		end
		b(V(11, GAL, 6.6), ici(0, GAL / 2, -14.7), NOYER, M.WoodPlanks)
		vu(V(40, 0.06, 3.2), ici(0, GAL + 0.05, -14.6), VELOURS, M.Carpet)
		-- Le vitrail au-dessus du palier : la lune, un cerf noir devant.
		local vitre = ici(0, 15.2, -17.8)
		sculpter("hub_vitrail", ici(0, 9.7, -17.75), V(1.12, 1.12, 1), function()
			b(V(9, 10.6, 0.5), vitre, SOMBRE, M.Wood)
			for x = -1, 1 do
				for y = -1, 1 do
					vu(V(2.5, 3, 0.1), vitre * CFrame.new(x * 2.7, y * 3.2, 0.28), (x + y) % 2 == 0 and C(74, 98, 156) or C(96, 58, 118), M.Neon)
				end
			end
			vu(V(0.1, 4.6, 4.6), vitre * CFrame.new(0, 1.8, 0.36) * DEBOUT * CFrame.Angles(0, 0, math.rad(90)) * CFrame.Angles(0, math.rad(90), 0), C(232, 226, 206), M.Neon, Cy)
			for _, q in { { 0, -2.4, 2.4, 2.4, 0 }, { 0, -0.4, 1, 2, 0 }, { 0, 0.8, 1.1, 1.2, 0 } } do
				vu(V(q[3], q[4], 0.1), vitre * CFrame.new(q[1], q[2], 0.46), NOIR)
			end
			for _, s in { -1, 1 } do
				for _, q in { { 0.8, 1.9, 0.24, 1.7, -34 }, { 1.5, 2.9, 0.22, 1.5, 4 }, { 1, 2.5, 0.2, 1.1, 24 }, { 1.95, 2.3, 0.2, 1, -48 } } do
					vu(V(q[3], q[4], 0.1), vitre * CFrame.new(s * q[1], q[2], 0.46) * CFrame.Angles(0, 0, math.rad(s * q[5])), NOIR)
				end
			end
		end)
		h.lumiere(vu(V(0.4, 0.4, 0.4), ici(0, 14, -16.6), C(120, 140, 210), M.Neon), 16, 0.7, C(126, 146, 226)).Parent.Transparency = 1

		---------------- Tapis de velours : de la porte de garage au passage, et jusqu'à l'escalier
		vu(V(52, 0.08, 6.4), ici(5, 0.36, 0), GALON, M.Fabric) vu(V(52.1, 0.1, 5.6), ici(5, 0.37, 0), VELOURS, M.Carpet)
		vu(V(10, 0.09, 12), ici(0, 0.37, 8), GALON, M.Fabric) vu(V(9.2, 0.12, 11.2), ici(0, 0.37, 8), VELOURS:Lerp(NOIR, 0.12), M.Carpet)
		for k, t in { 5.4, 4, 2.4 } do -- le médaillon où l'on arrive
			vu(V(t, 0.14 + k * 0.02, t), ici(0, 0.37, 8, 45), k % 2 == 1 and GALON or VELOURS, M.Carpet)
		end

		---------------- Bannières : un signe par chasseur. Personne n'explique.
		local function banniere(cf, signe, t)
			local function q(l, haut, prof, x, y, z, couleur, matiere, r)
				return vu(V(l, haut, prof) * t, cf * CFrame.new(x * t, y * t, z * t) * CFrame.Angles(0, 0, math.rad(r or 0)), couleur, matiere or M.Fabric)
			end
			sculpter("hub_banniere", cf * CFrame.new(0, -9.2 * t, 0.15 * t), V(1.1, 1.04, 0.9) * t, function()
				q(4.6, 0.3, 0.3, 0, 0, 0.3, LAITON, M.Metal)
				q(3.8, 8, 0.12, 0, -4, 0.3, C(150, 24, 32)) q(3.1, 7.6, 0.14, 0, -3.8, 0.31, C(112, 14, 24))
				for _, s in { -1, 1 } do
					q(0.6, 0.6, 0.6, s * 2.4, 0, 0.3, LAITON, M.Metal)
					q(0.14, 8, 0.16, s * 1.66, -4, 0.32, GALON)
					q(1.9, 1.9, 0.12, s * 0.95, -8, 0.29, C(150, 24, 32), nil, 45)
				end
			end)
			if signe == 1 then -- la ramure
				q(0.8, 1.2, 0.1, 0, -4.9, 0.42, GALON) q(0.5, 0.5, 0.1, 0, -5.6, 0.42, GALON, nil, 45)
				for _, s in { -1, 1 } do
					q(0.2, 1.5, 0.1, s * 0.6, -3.9, 0.42, GALON, nil, s * -36) q(0.2, 1.2, 0.1, s * 1.05, -2.9, 0.42, GALON, nil, s * 6) q(0.18, 0.9, 0.1, s * 0.62, -3.2, 0.42, GALON, nil, s * 20)
					q(0.2, 0.2, 0.12, s * 0.2, -4.8, 0.44, C(220, 40, 36), M.Neon)
				end
			elseif signe == 2 then -- l'épée
				q(0.36, 3.6, 0.1, 0, -4.4, 0.42, GALON) q(0.26, 0.26, 0.1, 0, -6.2, 0.42, GALON, nil, 45) q(1.9, 0.26, 0.1, 0, -2.6, 0.42, GALON) q(0.24, 0.9, 0.1, 0, -2.1, 0.42, GALON) q(0.44, 0.44, 0.12, 0, -1.5, 0.42, C(150, 30, 34), nil, 45)
			else -- la main aux doigts trop longs
				q(0.9, 0.9, 0.1, 0, -5.4, 0.42, GALON) q(0.4, 1, 0.1, 0, -6.2, 0.42, GALON)
				for k = -2, 2 do
					q(0.16, 2.6 - math.abs(k) * 0.4, 0.1, k * 0.42, -4 - math.abs(k) * 0.24, 0.42, GALON, nil, k * -9)
				end
			end
		end
		banniere(ici(-9.6, 20, -17.9), 2, 1) banniere(ici(9.6, 20, -17.9), 3, 1) banniere(ici(20.9, 19.6, 0, -90), 1, 1.1)
		banniere(ici(-20.9, 20, -10.4, 90), 1, 1) banniere(ici(20.9, 18, -11, -90), 2, 0.9) banniere(ici(20.9, 18, 11, -90), 3, 0.9)
		for _, s in { -1, 1 } do -- tentures du mur sud, de part et d'autre de la cheminée
			banniere(ici(s * 14.4, 19, 17.9, 180), s == 1 and 1 or 2, 0.9)
		end

		---------------- Deux lustres de bougies, des appliques, le feu
		for _, x in { -9.5, 9.5 } do
			sculpter("hub_lustre", ici(x, 12.6, 3), V(1.2, 1.2, 1.2), function()
				h.poserDecor("GrandLustre", ici(x, 21, 3), 1.15, d)
				bougie(vu(V(0.4, 0.4, 0.4), ici(x, 11.4, 3), FLAMME, M.Neon), 30, 1.35)
			end)
		end
		for _, q in { { -18, -11, 0, 0 }, { 18, -11, 0, 0 }, { 0, 0, 0, 1 } } do
			if q[4] == 0 then -- une bougie de chaque côté, sous la galerie
				b(V(1.3, 3, 1.3), ici(q[1], 1.8, -16.4), SOMBRE, M.Wood)
				vu(V(0.4, 1.2, 0.4), ici(q[1], 3.9, -16.4), CIRE)
				bougie(vu(V(0.22, 0.5, 0.22), ici(q[1], 4.8, -16.4), FLAMME, M.Neon), 15, 0.9)
			end
		end
		sculpter("hub_cheminee", ici(0, 0.3, 15.7, 180), V(0.95, 0.9, 0.8), function()
			meuble("GrandeCheminee", 0, 16.4, 180)
			bougie(vu(V(0.3, 0.3, 0.3), ici(0, 2.4, 13), FLAMME, M.Neon), 20, 1.1)
		end)

		---------------- Meubles : peu, contre les murs. Les passages restent libres.
		meuble("Bibliotheque", -15.4, 16.6, 180) meuble("Bibliotheque", 15.4, 16.6, 180)
		meuble("Horloge", 19.4, 7.2, -90) meuble("Fauteuil", -6.4, 11.6, 150) meuble("Fauteuil", 6.4, 11.6, -150)
		meuble("Gueridon", 9.4, 13.4, 0) meuble("Bibliotheque", -10.4, -16.8, 0) meuble("Bibliotheque", 10.4, -16.8, 0)
		meuble("Malle", 18.6, -7.6, -90) meuble("Globe", -17.6, -6.4, 40) meuble("Gramophone", 9.4, 13.4, 200, 2.7, 0.8)
		meuble("Telescope", 17, -14, 160, GAL + 0.1) meuble("Fauteuil", -17, -14.6, 60, GAL + 0.1) meuble("Plante", 18.8, 15.2, 0)

		---------------- Le passage vers la décharge
		b(V(12.6, 0.6, 7.8), ici(26.6, 0, 0), C(70, 66, 76), M.Concrete)
		b(V(9.4, 0.5, 8.6), ici(26.2, 8.4, 0), SOMBRE, M.WoodPlanks)
		for _, s in { -1, 1 } do
			b(V(9.4, 8.2, 0.5), ici(26.2, 4.2, s * 4.1), C(66, 44, 36), M.WoodPlanks)
			b(V(1.2, 8.4, 0.9), ici(21.4, 4.3, s * 4), SOMBRE, M.Wood)
			b(V(1, 8.6, 0.9), ici(31, 4.3, s * 4), SOMBRE, M.Wood)
			vu(V(0.3, 7.6, 3.6), ici(23.6, 4.1, s * 3.75) * CFrame.Angles(0, math.rad(90 - s * 6), 0), NOYER, M.WoodPlanks) -- les battants, rabattus
		end
		b(V(1.2, 1.1, 9), ici(21.3, 8.5, 0), SOMBRE, M.Wood) b(V(1, 1.1, 9), ici(31, 8.6, 0), SOMBRE, M.Wood)
		h.lumiere(vu(V(0.8, 0.5, 0.8), ici(26.4, 7.9, 0), FLAMME, M.Neon), 16, 1.1, FLAMME)
		for _, q in { { 20.6, 9.9, -90, "LA DÉCHARGE" }, { 31.7, 9.9, 90, "LE HALL" } } do
			local e = h.panneau(d, V(7.6, 1.7, 0.3), Vector3.zero, SOMBRE, q[4], 60)
			e.FontFace, e.TextColor3 = Font.new("rbxasset://fonts/families/SpecialElite.json"), C(255, 206, 132)
			e.Parent.Parent.CFrame = ici(q[1], q[2], 0, q[3])
		end

		---------------- La porte de garage, relevée, et la forêt derrière
		sculpter("hub_porte_garage", ici(-21.3, 0.3, 5, 90), V(1.02, 1.03, 1.2), function()
			for _, z in { -2.9, 12.9 } do
				b(V(1.4, 12.4, 0.9), ici(-21.4, 6.2, z), FER, M.CorrodedMetal)
			end
			b(V(1.6, 1.2, 17), ici(-21.4, 12.2, 5), FER, M.CorrodedMetal)
		end)
		for k = 0, 4 do -- les panneaux, remontés sous le plafond ; le dernier pend encore un peu
			vu(V(2.1, 0.24, 15.2), ici(-19.4 + k * 2.2, 13 + (k == 0 and -0.5 or 0), 5) * CFrame.Angles(0, 0, math.rad(k == 0 and 26 or 0)), C(104, 74, 54):Lerp(ROUILLE, k % 2 * 0.4), M.CorrodedMetal)
		end
		for _, z in { -2.7, 12.7 } do
			vu(V(11, 0.2, 0.3), ici(-15.4, 12.8, z), FER, M.Metal)
			for _, x in { -18, -10.4 } do
				vu(V(0.16, 8.4, 0.16), ici(x, 17, z), FER, M.Metal)
			end
		end
		b(V(2.6, 0.5, 15.4), ici(-22.6, 0, 5), C(74, 70, 78), M.Concrete)
		b(V(36, 0.6, 40), ici(-41.4, -0.05, 2), C(48, 44, 42), M.Ground)
		for _, z in { 2.6, 8.2 } do -- les ornières
			vu(V(35, 0.06, 1.3), ici(-41, 0.27, z), C(34, 30, 30), M.Mud)
		end
		for k = 1, 16 do -- feuilles mortes, cailloux
			vu(V(1.2, 0.05, 0.8) * rng:NextNumber(0.5, 1.4), ici(rng:NextNumber(-56, -25), 0.29, rng:NextNumber(-15, 20), k * 47), k % 3 == 0 and C(92, 88, 92) or C(94, 54, 32), M.Slate)
		end
		for k, q in { { -32, -21, 26 }, { -44, -20, 32 }, { -55, -15, 27 }, { -61, -5, 34 }, { -60, 6, 28 }, { -62, 17, 36 }, { -52, 25, 30 }, { -40, 27, 33 }, { -29, 27, 25 }, { -72, -14, 38 }, { -74, 1, 42 }, { -73, 14, 37 } } do -- les sapins du hub, le long de la clairière
			h.sapin(q[1] - 79, q[2], q[3], C(26, 36, 46):Lerp(C(40, 52, 58), k % 3 * 0.4))
		end
		for k = 0, 3 do -- la brume, en nappes entre les rangées d'arbres
			local nappe = vu(V(0.2, 7 + k * 3, 44), ici(-44 - k * 6, 3 + k * 1.4, 3, k % 2 * 8 - 4), C(142, 152, 186), M.SmoothPlastic)
			nappe.Transparency = 0.9 - k * 0.04
		end
		h.lumiere(vu(V(0.4, 0.4, 0.4), ici(-52, 9, 4), C(150, 168, 220), M.Neon), 34, 1.2, C(130, 152, 226)).Parent.Transparency = 1 -- la lune, au fond
		for _, q in { { 0.4, 40, 0, -57.6, 2 }, { 36, 0.4, 0, -41, -17.6 }, { 36, 0.4, 0, -41, 21.6 } } do -- on regarde la forêt, on n'y entre pas
			invisible(V(q[1], 30, q[2]), ici(q[4], 15, q[5]))
		end
		sculpter("hub_pickup", ici(-37, 0.25, 5.4, 298), V(1, 1, 1), function()
			P.pickup(h, ici(-37, 0.25, 5.4, 118), b, vu)
		end)
		LIEUX.alleger(d) -- la décharge comprise
		if P.plans then
			P.plans.habillerHall(groupes, d)
		end
	end

	-- Le vieux pickup rouge, rouillé, un seul phare. L'avant regarde -Z.
	function P.pickup(h, cf, b, vu)
		local C, V, Cy = Color3.fromRGB, Vector3.new, Enum.PartType.Cylinder
		local ROUGE, MANGE, NOIR, CHROME, VERRE = C(124, 30, 26), C(104, 54, 34), C(24, 22, 24), C(132, 128, 124), C(52, 62, 72)
		local function q(l, haut, prof, x, y, z, couleur, matiere, rx, rz, plein)
			return (plein and b or vu)(V(l, haut, prof), cf * CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx or 0), 0, math.rad(rz or 0)), couleur, matiere or M.CorrodedMetal)
		end
		q(4.4, 0.6, 14.6, 0, 1.5, 0, NOIR, M.Metal)
		q(4.6, 1.7, 4.4, 0, 2.9, -5, ROUGE, nil, 0, 0, true) q(4, 0.5, 4.2, 0, 3.9, -4.9, ROUGE, nil, 3) q(0.5, 0.2, 4, 0, 4.2, -4.9, MANGE, nil, 3) -- le capot
		q(5.8, 2, 4.6, 0, 2.9, -0.6, ROUGE, nil, 0, 0, true) q(5.2, 1.6, 3.6, 0, 4.6, -0.4, VERRE, M.Glass, 0, 0, true).Reflectance = 0.15
		q(5.5, 0.4, 3.9, 0, 5.6, -0.3, ROUGE, nil, 0, 0, true) q(4.6, 0.24, 3, 0, 5.86, -0.2, MANGE)
		for _, s in { -1, 1 } do
			q(0.4, 1.9, 0.4, s * 2.5, 4.6, -2.2, ROUGE, nil, 16) q(0.4, 1.7, 0.5, s * 2.55, 4.6, 1.4, ROUGE) q(0.3, 1.7, 0.3, s * 2.62, 4.6, -0.3, ROUGE)
			q(1.3, 0.9, 4, s * 2.7, 3.1, -5.2, ROUGE) q(1.3, 0.8, 1.2, s * 2.72, 2.5, -7, ROUGE, nil, -24) q(1.3, 0.8, 1.4, s * 2.72, 2.5, -3.2, ROUGE, nil, 28) -- les ailes rondes
			q(1.2, 0.8, 3, s * 2.8, 3, 4.6, ROUGE) q(1.2, 0.7, 1.2, s * 2.8, 2.6, 2.8, ROUGE, nil, -34) q(1.2, 0.7, 1.2, s * 2.8, 2.6, 6.4, ROUGE, nil, 34)
			q(0.8, 0.24, 5, s * 3, 1.7, -0.9, NOIR, M.DiamondPlate) q(0.3, 1.7, 6.4, s * 2.5, 3.5, 4.8, ROUGE, nil, 0, 0, true) q(0.44, 0.24, 6.5, s * 2.5, 4.4, 4.8, MANGE)
			q(0.06, 1.7, 0.08, s * 2.93, 2.9, -2.3, NOIR) q(0.06, 1.7, 0.08, s * 2.93, 2.9, 1.2, NOIR) q(0.12, 0.14, 0.6, s * 2.98, 3.4, 0.7, CHROME, M.Metal) q(0.2, 0.7, 0.5, s * 3.4, 4.3, -2.3, CHROME, M.Metal) q(0.7, 0.1, 0.1, s * 3.1, 4.2, -2.2, NOIR, M.Metal)
			q(0.08, 0.8, 1.5, s * 2.94, 2.4, -0.2, MANGE, nil, 14) q(0.08, 0.5, 0.8, s * 2.94, 3.4, -1.6, MANGE, nil, 40) q(0.08, 0.8, 1.7, s * 2.68, 3.4, 4, MANGE, nil, -10)
			for _, z in { -5.2, 4.6 } do
				local plat = s == 1 and z > 0 and 0.12 or 0 -- un pneu à plat
				b(V(1, 2.9, 2.9), cf * CFrame.new(s * 2.7, 1.42 - plat, z), NOIR, M.Rubber, Cy)
				vu(V(1.06, 1.5, 1.5), cf * CFrame.new(s * 2.7, 1.42 - plat, z), MANGE, M.CorrodedMetal, Cy) vu(V(1.14, 0.6, 0.6), cf * CFrame.new(s * 2.7, 1.42 - plat, z), CHROME, M.Metal, Cy)
			end
			vu(V(0.4, 1.1, 1.1), cf * CFrame.new(s * 2.5, 3.3, -7.3) * CFrame.Angles(0, math.rad(90), 0), CHROME, M.Metal, Cy)
			vu(V(0.44, 0.8, 0.8), cf * CFrame.new(s * 2.5, 3.3, -7.34) * CFrame.Angles(0, math.rad(90), 0), s == 1 and C(255, 214, 140) or C(40, 38, 40), s == 1 and M.Neon or M.Glass, Cy)
		end
		q(3.6, 1.6, 0.3, 0, 2.9, -7.2, NOIR, M.Metal)
		for k = -3, 3 do
			q(0.2, 1.5, 0.2, k * 0.5, 2.9, -7.36, CHROME, M.Metal)
		end
		q(4, 0.24, 0.3, 0, 3.8, -7.3, CHROME, M.Metal) q(6.4, 0.6, 0.4, 0, 1.6, -7.8, CHROME:Lerp(MANGE, 0.4), M.CorrodedMetal, 0, 2) q(6, 0.5, 0.4, 0, 1.6, 8.2, CHROME:Lerp(MANGE, 0.5))
		q(5, 0.3, 6.4, 0, 2.6, 4.8, C(78, 58, 44), M.WoodPlanks, 0, 0, true) q(5, 1.7, 0.3, 0, 3.5, 1.7, ROUGE) q(5, 0.24, 1.7, 0, 2.5, 8.8, ROUGE, nil, 14) -- le hayon, baissé
		q(1.9, 1.9, 1.9, -1.1, 3.7, 3.2, C(108, 82, 58), M.WoodPlanks) q(2, 0.3, 2, -1.1, 3.9, 3.2, C(66, 48, 36), M.Wood) q(1.7, 1.4, 1.8, 1.1, 3.4, 5.6, C(32, 30, 36), M.Fabric, 12, 20) q(1.6, 1.2, 1.6, -0.8, 3.3, 6, C(38, 35, 42), M.Fabric, -8, -14)
		vu(V(0.8, 2.6, 2.6), cf * CFrame.new(1.3, 3.9, 3) * CFrame.Angles(0, 0, math.rad(70)), NOIR, M.Rubber, Cy)
		local phare = Instance.new("SpotLight")
		phare.Range, phare.Brightness, phare.Angle, phare.Color, phare.Face = 30, 1.8, 58, C(255, 214, 150), Enum.NormalId.Front
		local source = q(0.3, 0.3, 0.3, 2.5, 3.3, -7.6, NOIR)
		source.Name, source.Transparency, phare.Parent = "PhareDuPickup", 1, source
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
		if lacherGros(joueur) and un then
			return
		end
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
		return meilleurs[rng:NextInteger(1, #meilleurs)], haut > 0, #meilleurs == 1
	end
	function P.prevu(joueurs) -- le lieu qui partirait maintenant, affiché pendant l'attente
		local id, _, sur = voter(joueurs, "Lieu", CONFIG.Lieux, Random.new())
		return sur and CONFIG.Lieux[id].nom or "Lieu au hasard"
	end
	P.lieu, P.diff, P.contrat, P.duree = "manoir", CONFIG.Difficultes.normal, {}, 14
	local function chasseur() -- celui du lieu en cours : ses réglages, puis son nom interne
		return CONFIG.chasseur(P.lieu)
	end
	P.chasseur = chasseur
	function P.cri() -- le sien, ou celui qu'un joueur a acheté : { son, vitesse }
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		local m = o.manche()
		local e = m and m.proprio and etat[m.proprio]
		local a = e and Catalogue.ParId[e.equipe.cri or ""]
		return a and { a.son[1], a.son[3] } or chasseur().cri
	end
	function P.decorer(id, maison, meteo) -- sans maison, seulement le sol
		if maison and P.plans then
			P.plans.agencer(maison, id, o)
		end
		decorer(id, { neige = meteo == "neige", maison = maison, terrain = workspace.Terrain, bloc = o.bloc, lumiere = o.lumiere, panneau = o.panneau, lattes = o.lattes, mur = o.BARDAGE, boiserie = o.BOISERIE,
			oublier = function(p)
				o.actions[p:FindFirstChildOfClass("ProximityPrompt")] = nil
			end,
			armure = function() -- une armure complète, épée en main, et personne dedans
				local corps = o.creerCorps("proprio", 1, {}, true, "chevalier")
				for _, p in corps and corps:GetDescendants() or {} do
					if p:IsA("BasePart") and p:GetAttribute("Membre") and p.Transparency == 1 then
						p:Destroy() -- les visages qui crient : une armure n'en a pas besoin
					elseif p:IsA("BasePart") then
						p.Anchored, p.CanCollide = true, false
						if p.Name == "Eyes" then
							p.Color, p.Material = NOIR, M.SmoothPlastic
						end
					elseif p:IsA("Light") or p:IsA("AnimationController") then
						p:Destroy()
					end
				end
				return corps
			end })
		if maison then
			LIEUX.mobilier(maison, id, o.bloc, P.plans and P.plans.meubles(id, LIEUX.MEUBLES[id]) or LIEUX.MEUBLES[id])
			if P.plans then
				P.plans.vider(maison, id) -- avant de bâtir : les murs neufs prennent la place libérée
				P.plans.batir(maison, id, o, id == "backrooms" and rgb(194, 172, 112) or rgb(120, 116, 104), LIEUX.motif)
				P.plans.habiller(maison, id, o)
			end
			LIEUX.patine(maison, id)
			if P.plans then
				P.plans.epurer(maison, id)
				P.plans.sculpter(maison, id)
				P.plans.meubler(maison, id)
				P.plans.dehors(maison, id, o)
				P.plans.sonner(maison, id)
			end
		end
	end
	local reperer
	P.alleger = LIEUX.alleger
	function P.regler(joueurs, maison, rng, secours) -- secours : le lieu imposé quand celui des joueurs n'a pas pu se construire
		reperer(joueurs)
		local diff, choisie = voter(joueurs, "Difficulte", CONFIG.Difficultes, rng)
		diff = choisie and diff or "normal"
		local id, c = nil, {}
		local novice = false -- la première partie se joue sans règle en plus
		for _, j in joueurs do
			local e = etat[j]
			novice = novice or (e.faits.manche or 0) < 3 -- d'abord les règles, les surprises ensuite
		end
		local nuit, prime = 1, 1
		if P.plans and P.plans.nuit then
			nuit, prime = P.plans.nuit(joueurs)
		end
		P.nuit = nuit
		if not novice and (nuit >= CONFIG.Nuits.contrat or rng:NextNumber() < CONFIG.ChanceContrat) then
			local noms = {}
			for nom in CONFIG.Contrats do
				table.insert(noms, nom)
			end
			table.sort(noms)
			id = noms[rng:NextInteger(1, #noms)]
			c = CONFIG.Contrats[id]
		end
		local base = CONFIG.Difficultes[diff]
		P.contrat, P.diff = c, setmetatable({ duree = base.duree + (c.duree or 0), quota = base.quota + (c.quota or 0), gains = base.gains * (c.gains or 1) * prime, ouie = c.ouie }, { __index = base })
		tableau:SetAttribute("Contrat", id)
		tableau:SetAttribute("Gele", nil)
		tableau:SetAttribute("Diff", diff)
		if not maison.lieu then -- déjà choisi si un départ vient d'être annulé
			maison.lieu = secours or voter(joueurs, "Lieu", CONFIG.Lieux, rng)
			P.lieu = maison.lieu -- avant le décor : certains décors regardent qui habite là
			local meteo = CONFIG.meteo(P.lieu, math.random())
			P.duree = meteo == "neige" and CONFIG.Lieux[P.lieu].neige or CONFIG.Lieux[P.lieu].traces -- des traces, en secondes
			P.decorer(maison.lieu, maison, meteo)
			P.alleger(maison.dossier)
			LIEUX.contraster(maison, CONFIG.Lampes[P.lieu])
			tableau:SetAttribute("Meteo", meteo)
		end
		P.lieu = maison.lieu
	end
	function P.prime(joueur, raison) -- les pièces suivent la difficulté et le contrat, pour les ratons seulement ; une récompense annoncée se paie telle quelle
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		local m = o.manche()
		if raison == "quete" or raison == "succes" or raison == "rang" or not (m and m.diff) then
			return 1
		end
		local niveau = m.intrus[joueur] and type(m.proprio) == "table" and m.proprio:GetAttribute("Niveau") or 1
		return (m.intrus[joueur] and m.diff.gains or 1) * (1 + (niveau - 1) * CONFIG.BotCerf.niveau.gain) * (type(joueur) ~= "table" and joueur:GetAttribute("Ami") and 1 + CONFIG.BonusAmi or 1)
	end
	function reperer(joueurs) -- qui joue avec un ami Roblox ; la question part sur le réseau, la partie ne l'attend pas
		for _, j in joueurs do
			j:SetAttribute("Ami", nil)
		end
		for a = 1, #joueurs do
			for b = a + 1, #joueurs do
				local j, k = joueurs[a], joueurs[b]
				task.spawn(function()
					local ok, amis = pcall(function()
						return j:IsFriendsWithAsync(k.UserId)
					end)
					if ok and amis then
						for _, q in { j, k } do
							if q.Parent and not q:GetAttribute("Ami") then
								q:SetAttribute("Ami", true)
								task.delay(9, o.alerte, { q }, "Un ami dans la partie : +" .. CONFIG.BonusAmi * 100 .. " % de pièces", nil, 3)
							end
						end
					end
				end)
			end
		end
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
			tableau:SetAttribute("Gele", m.gele or nil)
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
			return cible.DisplayName .. " sera le chasseur"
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
	function ADMIN.temps(_, m)
		if m then
			m.fin += 60
			return "Une minute de plus"
		end
	end
	function ADMIN.courant(_, m)
		if m then
			o.couperCourant(m.maison, not m.maison.courantCoupe)
			return m.maison.courantCoupe and "Courant coupé" or "Courant rétabli"
		end
	end
	-- `qui` va près de `ou`. En partie, seulement entre ratons libres, ou jusqu'au chasseur : personne ne sort de sa cage par là.
	local function rejoindre(qui, ou, m)
		local h, libre = racine(ou), not m or m.intrus[qui] == "actif" and (m.intrus[ou] == "actif" or ou == m.proprio)
		if h and libre and qui ~= ou and (m or not qui:GetAttribute("EnPartie") and not ou:GetAttribute("EnPartie")) then
			o.teleporter(qui, h.CFrame * CFrame.new(0, 1, ou == (m and m.proprio) and 22 or 5))
			return true
		end
	end
	function ADMIN.vers(joueur, m, cible)
		return rejoindre(joueur, cible, m) and "Près de " .. cible.DisplayName
	end
	function ADMIN.amener(joueur, m, cible)
		return rejoindre(cible, joueur, m) and cible.DisplayName .. " est là"
	end
	function ADMIN.chasseur(joueur, m)
		return m and m.proprio and rejoindre(joueur, m.proprio, m) and "Il est juste devant toi"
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
	local ranger, garer
	P.depart = ZONE
	function P.decharge(maison)
		rendre()
		LIEUX.interieur(maison, o.bloc)
		ranger, garer = o.convoi({ rgb = rgb, bloc = o.bloc, lumiere = o.lumiere, panneau = o.panneau, dossier = maison.dossier, zone = ZONE, van = P.plans and P.plans.van, route = CONFIG.Route, chauffeur = function(k)
			return o.creerCorps("intrus", ({ "Brain", "Chaos", "Carry" })[k])
		end })
	end

	function P.charger(...)
		return ranger(...)
	end
	function P.garer(equipe)
		garer(equipe)
	end
	local function livrer(joueur, e, m)
		local total, copain, avant = 0, false, m.livres
		local g = e.gros
		if g then -- le gros lot passe devant, et rapporte autant à celui qui tenait l'autre bout
			local porteurs = table.clone(g.porteurs)
			for _, j in porteurs do
				lacherGros(j, nil, true)
				o.quete(j, "gros", 1)
				if j ~= joueur then
					o.gagner(j, g.def[2], "butin")
					o.effetClient:FireClient(j, "livre", g.def[2])
				end
			end
			table.insert(e.sac, 1, g.objet)
			m.gros = nil
		end
		for _, objet in e.sac do
			total += objet:GetAttribute("Valeur")
			m.livres += objet:GetAttribute("Compte")
		end
		-- Chargée, la camionnette file vers l'horizon. À la dernière livraison, tout le convoi part, les ratons libres à l'arrière : c'est le film de fin.
		local dernier = m.livres >= m.quota
		P.troubler(CONFIG.Sommeil.livraison, ZONE) -- un moteur qui démarre
		local partants, equipage, cerf = ranger(e.sac, dernier, joueur), {}, nil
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
		if e.chargeOk and e.aides and not e.aides.premiere then
			e.aides.premiere = true
			o.gagner(joueur, CONFIG.PrimePremiere)
			o.alerte({ joueur }, "Première livraison : +" .. CONFIG.PrimePremiere .. " pièces. Tu connais le métier !", rgb(255, 200, 90), 4)
		end
		o.effetClient:FireClient(joueur, "livre", total)
		o.eclat(racine(joueur).Position, { VERT, rgb(255, 200, 90) }, 60, { lumineux = true })
		o.jouerSon("couine", racine(joueur).Position, 0.6)
		if m.livres >= m.quota then
			m.victoire = true
		else
			if m.proprio then
				o.alerte({ m.proprio }, "Ils ont sorti du butin : " .. m.livres .. " / " .. m.quota, ROUGE, 2.5)
			end
			if m.livres >= m.quota - CONFIG.ResteAlarme and not m.alarme then
				o.alarmer(m.maison) -- presque fini : tout le monde panique
			end
		end
	end

	---------------------------------------------------------------- Vies et mise à terre

	local function talent(joueur, k) -- ce qu'apporte le talent k à ce raton
		local t = CONFIG.Talents[k]
		return ((etat[joueur].talents or {})[t.id] or 0) * t.pas
	end
	function P.vitesse(joueur)
		local e, t = etat[joueur], os.clock()
		if t < (e.entrave or 0) then
			return 0
		end
		local v = CONFIG.VitesseIntrus[joueur:GetAttribute("Allure") or "marche"] * (1 + talent(joueur, 1))
		if e.gros then -- à bout de bras : au pas quand on est seul, presque normalement à deux
			local G = CONFIG.GrosLot
			return math.min(v, CONFIG.VitesseIntrus.marche * (1 + talent(joueur, 1)) * (#e.gros.porteurs > 1 and G.deux or joueur:GetAttribute("Classe") == "Carry" and G.costaud or G.seul))
		elseif t < (e.force or 0) then
			return v * 1.15
		end
		local poids = (joueur:GetAttribute("Classe") == "Carry" and CONFIG.PoidsCostaud or CONFIG.PoidsButin) * (1 + talent(joueur, 4)) * (joueur:GetAttribute("Outil") == "outil_haltere" and CONFIG.Haltere or 1)
		v *= 1 - math.min(places(e) * math.max(poids, CONFIG.PoidsMin), 0.35)
		return v * (t < (e.elan or 0) and 1.2 or t < (e.fuite or 0) and CONFIG.Frisson.vitesse or 1)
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
		for autre, s in m.intrus do
			if autre ~= joueur and s == "actif" then -- seul, personne ne viendra : on ne le promet pas
				o.alerte({ joueur }, "À terre ! Un copain peut te relever…", ROUGE, 3)
				break
			end
		end
		if m.proprio then
			o.alerte({ m.proprio }, "Il est à terre : capture-le !", ROUGE, 3)
		end
		task.delay(CONFIG.DureeATerre, function()
			if o.manche() == m and not m.finie and e.aTerre == ancre and m.intrus[joueur] == "aterre" then
				reveler(joueur, 1)
				o.alerte({ joueur }, "Tu te relèves de justesse !", VERT, 2)
			end
		end)
	end

	function ADMIN.soigner(_, m, cible)
		local e, s = etat[cible], m and m.intrus[cible]
		if e and s == "aterre" then
			reveler(cible)
		end
		if e and (s == "actif" or s == "aterre") then
			e.vie = CONFIG.Vies
			cible:SetAttribute("Vie", e.vie)
			return cible.DisplayName .. " est en pleine forme"
		end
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
		e.vie = (CONFIG.CoupMortel and origine or not origine and m.contrat.mortel) and 0 or math.max(e.vie - n, 0) -- origine : le chasseur ; sans origine, un piège à loup
		e.invulnerable = os.clock() + CONFIG.Invulnerable
		joueur:SetAttribute("Vie", e.vie)
		e.nuit.recu = (e.nuit.recu or 0) + 1
		if e.vie == 0 and CONFIG.CaptureDirecte then -- plus d'attente par terre : le chasseur l'a
			o.attraper(joueur)
			return true
		end
		o.jouerSon("bonk", h.Position, 1)
		o.jouerSon("couine", h.Position, 0.8)
		o.eclat(h.Position, { rgb(150, 10, 20) }, 22, { taille = 0.4, vitesse = 14 })
		o.eclabousser(h.Position, m.maison.dossier, 0.8)
		local fuite = origine and (h.Position - origine) * V(1, 0, 1) or V(0, 0, 1)
		local elan = (fuite.Magnitude > 0.1 and fuite.Unit or Vector3.xAxis) * 30 + V(0, 20, 0)
		if e.vie == 0 then
			o.effetClient:FireClient(joueur, "touche")
			mettreATerre(joueur, h, elan)
			o.effetClient:FireClient(joueur, "aterre", e.mou)
			return true
		end
		-- Culbute : le corps roule une seconde, un objet tombe du sac, puis il détale.
		P.lacher(joueur, true)
		e.entrave, e.elan = os.clock() + 0.6, os.clock() + 3
		local corps, mou = o.corpsDe(joueur), nil
		if corps then
			o.voiler(corps, false)
			mou = o.corpsMou(corps:Clone(), corps:GetPivot(), m.maison.dossier, elan, 0.9)
			o.voiler(corps, true)
			task.delay(0.9, function()
				if corps.Parent and m.intrus[joueur] ~= "aterre" then
					o.voiler(corps, false)
				end
			end)
		end
		o.effetClient:FireClient(joueur, "touche", mou)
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
			if os.clock() - t[2] < P.duree then
				table.insert(points, t[1])
			end
		end
		o.effetClient:FireClient(joueur, "traces", points)
		local R, vus = CONFIG.Revele, 0
		for j, s in m.intrus do
			local hj, e = s == "actif" and racine(j), etat[j]
			local d = hj and (hj.Position - h.Position).Magnitude or math.huge
			if e and d < (type(joueur) == "table" and R.bot or R.portee) and not e.cache and not j:GetAttribute("Ombre") and (j:GetAttribute("Allure") ~= "discret" or d < CONFIG.PorteeDiscret) then
				vus += 1
				e.revele = os.clock() + R.duree
				j:SetAttribute("Revele", true)
				if type(joueur) == "table" then
					o.effetClient:FireClient(joueur, "leurre", hj.Position) -- le bot y va voir ; le raton, prévenu, a le temps de bouger
				end
			end
		end
		P.pose(joueur, (#points > 0 or vus > 0) and "flair" or "eternue")
		o.alerte({ joueur }, vus > 0 and "Tu les sens : ils brillent !" or #points > 0 and "Des traces fraîches…" or "Rien. Ils se terrent.", ROUGE, 1.8)
		return true
	end
	local function devant(joueur, h, m) -- où il fonce : la Créature file droit sur le raton qu'elle voit, le Bouffon devant lui
		local droit = (h.CFrame.LookVector * V(1, 0, 1)).Unit
		if select(2, chasseur()) ~= "creature" then
			return droit
		end
		local vise, loin = droit, 55
		for j, s in m.intrus do
			local hj = s == "actif" and not etat[j].cache and not j:GetAttribute("Ombre") and racine(j)
			local d = hj and (hj.Position - h.Position) or V(0, 0, 0)
			local plat = d * V(1, 0, 1)
			if hj and plat.Magnitude > 1 and plat.Magnitude < loin and math.abs(d.Y) < 5 and plat.Unit:Dot(droit) > 0.7 then
				local filtre = RaycastParams.new()
				filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { joueur.Character, j.Character }, true
				if not workspace:Raycast(h.Position, d, filtre) then
					vise, loin = plat.Unit, plat.Magnitude
				end
			end
		end
		return vise
	end
	-- Les lampes sautent autour de lui, une fois toutes les 0,4 s au plus : pas de clignotement dangereux pour les épileptiques.
	local function clignoter(h, m, touchees, rayon, allumees)
		for _, l in m.maison.lampes do
			local pres = (l.part.Position - h.Position).Magnitude < rayon
			if pres or touchees[l] then
				touchees[l] = pres or nil
				l.lumiere.Enabled = not m.maison.courantCoupe and (not pres or math.random() < allumees)
			end
		end
	end
	local function gresiller(h, m, duree)
		task.spawn(function()
			local fin, touchees = os.clock() + duree, {}
			while os.clock() < fin and o.manche() == m and not m.finie do
				clignoter(h, m, touchees, 38, 0.4)
				task.wait(0.4)
			end
			for l in touchees do
				l.lumiere.Enabled = not m.maison.courantCoupe
			end
		end)
	end
	function CERF.charge(joueur, h, _, m)
		local qui, id = chasseur()
		local duree, allure, assomme, droit = table.unpack(qui.charge)
		if type(joueur) == "table" then -- l'ordinateur poursuit déjà vite : sa charge gagne peu de terrain, mais elle met à terre et finit parfois dans un mur
			local c = CONFIG.BotCerf.gardiens[id].charge
			duree, allure = c[1], c[2] * CONFIG.VitesseIntrus.sprint
		end
		o.jouerSon(id == "cerf" and "grogne" or id == "bouffon" and "grelot" or "coupure", h.Position, 1)
		P.pose(joueur, "charge")
		o.effetClient:FireAllClients("charge", joueur.Character, duree)
		if id == "creature" then
			gresiller(h, m, duree)
		end
		local elan
		if droit then -- une fois lancé, il ne tourne plus : un pas de côté suffit
			local sens = devant(joueur, h, m)
			local attache = Instance.new("Attachment")
			attache.Parent = h
			elan = Instance.new("LinearVelocity")
			elan.Attachment0, elan.RelativeTo, elan.VectorVelocity = attache, Enum.ActuatorRelativeTo.World, sens * allure
			elan.ForceLimitsEnabled, elan.ForceLimitMode, elan.MaxAxesForce = true, Enum.ForceLimitMode.PerAxis, V(60000, 0, 60000) -- la chute reste libre
			elan.Parent = h
			task.delay(duree + 0.1, function() -- quoi qu'il arrive
				attache:Destroy()
				elan:Destroy()
			end)
		end
		task.spawn(function()
			local fin, lance, cliquetis = os.clock() + duree, false, 0
			o.vitesse(joueur, allure)
			while os.clock() < fin and o.manche() == m and not m.finie and os.clock() > m.sonne do
				local v = (h.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude
				lance = lance or v > allure * 0.7
				if lance and v < 7 then
					if elan then
						elan:Destroy()
					end
					o.sonner(joueur, h, { duree = assomme, repit = 4 }) -- le mur a gagné : la tête reste plantée dedans, puis sort d'un coup
					P.pose(joueur, "mur")
					task.delay(1, o.jouerSon, "couine", h.Position, 1)
					o.jouerSon(id == "bouffon" and "grelot" or "os", h.Position, 1)
					return
				end
				if id == "bouffon" and os.clock() > cliquetis then
					cliquetis = os.clock() + 0.24
					o.jouerSon("grelot", h.Position, 1.1, 1.5, 200)
				end
				for j, s in m.intrus do
					local hj = racine(j)
					if s == "actif" and hj and not etat[j].cache and (hj.Position - h.Position).Magnitude < 5.5 and P.degats(j, 2, h.Position) then
						o.effetClient:FireClient(joueur, "frappe", true)
					end
				end
				task.wait(0.05)
			end
			if elan then
				elan:Destroy()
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
		local _, qui = chasseur()
		local function morceau(taille, place, couleur, matiere, forme)
			o.creerPart({ Name = "Plaque", Size = taille, CFrame = CFrame.new(sol) * place, Color = couleur, Material = matiere, Shape = forme or Enum.PartType.Block, CanCollide = false }, base)
		end
		if qui == "bouffon" then -- une boîte à surprise : le couvercle entrouvert, une tête sur son ressort
			base.Transparency = 1
			morceau(V(1.9, 1.1, 1.9), CFrame.new(0, 0.55, 0), rgb(92, 40, 128), M.Wood)
			for k = 0, 3 do
				morceau(V(0.7, 0.7, 0.06), CFrame.Angles(0, k * math.pi / 2, 0) * CFrame.new(0, 0.55, -0.96) * CFrame.Angles(0, 0, math.pi / 4), rgb(232, 178, 52), M.Metal)
				morceau(V(0.12, 0.7 - k * 0.06, 0.7 - k * 0.06), CFrame.new(0, 1.2 + k * 0.2, 0) * CFrame.Angles(0, 0, math.rad(90 + (k % 2 * 2 - 1) * 9)), rgb(170, 172, 184), M.Metal, Cy)
			end
			morceau(V(1.9, 0.14, 1.9), CFrame.new(0, 1.5, 0.95) * CFrame.Angles(math.rad(-64), 0, 0), rgb(92, 40, 128), M.Wood)
			morceau(V(0.8, 0.8, 0.8), CFrame.new(0, 2.2, 0), rgb(240, 234, 222), M.SmoothPlastic, Enum.PartType.Ball)
			morceau(V(0.26, 0.26, 0.26), CFrame.new(0, 2.2, -0.42), ROUGE, M.Neon, Enum.PartType.Ball)
		elseif qui == "creature" then -- une flaque d'encre, des doigts qui en dépassent
			base.Color, base.Material = rgb(14, 13, 17), M.Glass
			for k = 0, 4 do
				local a = k * 1.257
				morceau(V(0.12, 1.3 + k % 2 * 0.5, 1.5), CFrame.new(math.cos(a) * 1.1, 0.07 + k * 0.006, math.sin(a) * 1.1) * CFrame.Angles(0, a, math.pi / 2), rgb(14, 13, 17), M.Glass, Cy)
				morceau(V(0.16, 0.8, 0.16), CFrame.new((k - 2) * 0.3, 0.42 - math.abs(k - 2) * 0.08, 0.1) * CFrame.Angles(math.rad(-24), 0, math.rad((k - 2) * -13)), rgb(186, 180, 166), M.SmoothPlastic)
			end
		else
			for k = 0, 9 do
				local a = k * math.pi / 5
				local dent = Instance.new("WedgePart")
				dent.Size, dent.Color, dent.Material = V(0.18, 0.7, 0.4), rgb(176, 172, 190), M.Metal
				dent.Anchored, dent.CanCollide = true, false
				dent.CFrame = CFrame.new(sol + V(math.cos(a) * 1.4, 0.45, math.sin(a) * 1.4)) * CFrame.Angles(0, -a + math.pi / 2, 0)
				dent.Parent = base
			end
			o.creerPart({ Name = "Plaque", Size = V(0.1, 0.9, 0.9), CFrame = CFrame.new(sol + V(0, 0.25, 0)) * DEBOUT, Color = ROUGE, Material = M.Neon, Shape = Cy, CanCollide = false }, base)
		end
		local prompt = Instance.new("ProximityPrompt")
		prompt.ObjectText, prompt.ActionText = chasseur().piege, "Désamorcer"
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
		base:AddTag("Piege")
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
		local _, qui = chasseur()
		local function attache(taille, x, y, z, tour, couleur, matiere)
			o.creerPart({ Name = "Maillon", Size = taille, CFrame = proche.CFrame * CFrame.Angles(0, 0, math.rad(tour)) * CFrame.new(x, y, z), Color = couleur, Material = matiere, CanCollide = false }, chaine)
		end
		if qui == "bouffon" then -- un paquet cadeau
			local RUBAN = rgb(206, 44, 92)
			attache(V(3.6, 0.42, 0.14), 0, 0, -0.95, 0, RUBAN, M.Fabric) attache(V(3.6, 0.42, 0.14), 0, 0, -0.96, 90, RUBAN, M.Fabric)
			for _, c in { -1, 1 } do
				attache(V(1.1, 0.62, 0.3), c * 0.62, 0.1, -1.12, c * 22, RUBAN, M.Fabric) attache(V(0.32, 1.1, 0.12), c * 0.3, -0.7, -1.08, c * 16, RUBAN, M.Fabric)
			end
			attache(V(0.5, 0.5, 0.42), 0, 0, -1.16, 0, rgb(236, 180, 56), M.Fabric)
		elseif qui == "creature" then -- de la moisissure
			for k = 0, 13 do
				local t = 0.36 + k * 5 % 7 * 0.09
				attache(V(t, t, 0.2), 0.1 + k * 0.09, 0, -0.86 - k % 4 * 0.05, k * 137, ({ rgb(108, 124, 76), rgb(58, 66, 48), rgb(150, 158, 120) })[k % 3 + 1], M.Grass)
			end
		else
			for _, angle in { 45, -45 } do
				for k = -3, 3 do
					o.creerPart({ Name = "Maillon", Size = V(0.5, 0.26, 0.2), CFrame = proche.CFrame * CFrame.Angles(0, 0, math.rad(angle)) * CFrame.new(k * 0.52, 0, -0.95), Color = rgb(150, 146, 164), Material = M.Metal, CanCollide = false }, chaine)
				end
			end
			o.creerPart({ Name = "Cadenas", Size = V(0.7, 0.7, 0.3), CFrame = proche.CFrame * CFrame.new(0, 0, -1.1), Color = ROUGE, Material = M.Metal, CanCollide = false }, chaine)
		end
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
	local function regard(joueur, allume) -- les yeux, et le tube au néon de la Créature
		local corps = o.corpsDe(joueur)
		for _, p in corps and corps.Details:GetChildren() or {} do
			if p.Name == "Eyes" or p.Name == "Tube" then
				p:SetAttribute("Teinte", p:GetAttribute("Teinte") or p.Color)
				p.Color, p.Material = allume and p:GetAttribute("Teinte") or NOIR, allume and M.Neon or M.SmoothPlastic
				local lueur = p:FindFirstChildOfClass("PointLight")
				if lueur then
					lueur.Enabled = allume
				end
			end
		end
	end
	function P.statue(joueur) -- le Bouffon, figé en pleine pièce
		return joueur ~= nil and joueur:GetAttribute("Embuscade") == true and select(2, chasseur()) == "bouffon"
	end
	local function figer(joueur, oui)
		local humain = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
		if humain then
			humain.AutoRotate = not oui -- sinon il pivote avec le regard du joueur
		end
		if o.manche() then
			o.vitesseProprio()
		end
	end
	local function finEmbuscade(joueur)
		if joueur:GetAttribute("Embuscade") then
			local statue = P.statue(joueur)
			joueur:SetAttribute("Embuscade", nil)
			regard(joueur, true)
			if statue then
				joueur:SetAttribute("Pose", nil)
				figer(joueur, false)
			end
		end
	end
	function CERF.embuscade(joueur, h, _, m, duree) -- yeux éteints, pas muets : elle finit au prochain coup
		joueur:SetAttribute("EmbuscadeFin", workspace:GetServerTimeNow() + duree)
		joueur:SetAttribute("Embuscade", true)
		local _, id = chasseur()
		P.pose(joueur, id == "bouffon" and "statue" or "embuscade")
		regard(joueur, false)
		if id == "bouffon" then
			figer(joueur, true)
		elseif id == "creature" then
			o.jouerSon("coupure", h.Position, 0.7)
			gresiller(h, m, duree)
		end
		local jeton = joueur:GetAttribute("EmbuscadeFin")
		task.delay(duree, function()
			if joueur:GetAttribute("EmbuscadeFin") == jeton then
				finEmbuscade(joueur)
			end
		end)
		return true
	end
	function P.puissanceCoup(joueur) -- dégâts du coup de hache
		local surprise = joueur:GetAttribute("Embuscade") == true
		if P.statue(joueur) then
			figer(joueur, false) -- il se tourne vers sa proie pendant l'élan
			joueur:SetAttribute("Pose", nil)
		end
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
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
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
		if cerf and (os.clock() < m.reveil or os.clock() < m.sonne) or not cerf and (CONFIG.RatonSobre or m.intrus[joueur] ~= "actif" or n ~= 1) then
			return
		end
		if cerf and P.statue(joueur) then -- toute autre touche le fait bouger ; la 5, elle, ne fait que ça
			finEmbuscade(joueur)
			if n == 5 then
				return
			end
		end
		local def = cerf and CONFIG.capacite(P.lieu, n) or not cerf and CONFIG.Classes[joueur:GetAttribute("Classe")]
		if not def then
			return
		end
		e.recharges = e.recharges or {}
		if os.clock() < (e.recharges[n] or 0) then
			return
		end
		if (cerf and CERF[def.id] or RATON[def.id])(joueur, h, e, m, def.duree or CONFIG.EmbuscadeDuree) then
			e.recharges[n] = os.clock() + def.recharge
			joueur:SetAttribute("Recharge" .. n, workspace:GetServerTimeNow() + def.recharge)
		end
	end

	---------------------------------------------------------------- Le cerf joué par l'ordinateur

	-- Pour les règles, c'est un joueur comme un autre : une table avec les mêmes noms (Character, GetAttribute, DisplayName…). Ses attributs sont
	-- posés sur son corps, où le script client les lit (étiquette « CerfBot »). Il ne triche pas : il voit devant lui, il entend, il se souvient.
	local PathfindingService = game:GetService("PathfindingService")
	function P.creerBot(joueurs) -- `joueurs` : les ratons, dont les rangs donnent son niveau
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
		local rangs = {}
		for _, j in joueurs or {} do
			table.insert(rangs, etat[j] and etat[j].rang or 1)
		end
		modele:SetAttribute("Niveau", math.min(CONFIG.niveauBot(rangs) + (P.nuit or 1) - 1, 10))
		tableau:SetAttribute("Niveau", modele:GetAttribute("Niveau"))
		local bot = { Character = modele, DisplayName = chasseur().nom, Name = "CerfBot", UserId = 0, Parent = modele }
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
	-- Le sommeil. `m.sommeil` : { jauge, dernier bruit, réveil au plus tard } tant qu'il dort, sinon rien.
	local SOMMEIL = CONFIG.Sommeil
	function P.endormir(m, jauge)
		local c, joue = m.proprio, typeof(m.proprio) == "Instance"
		local limite = joue and SOMMEIL.joueur - (o.consommer(c, "cafe") and SOMMEIL.cafe or 0) or nil
		m.couche = m.couche or o.manche().apparitionProprio.Position
		m.reveil, m.sommeil = math.huge, { jauge or 0, os.clock(), limite and os.clock() + limite }
		m.ronfle = os.clock() + 2
		c:SetAttribute("Reveil", workspace:GetServerTimeNow() + (limite or 9999))
		P.pose(c, "dort")
		tableau:SetAttribute("Sommeil", jauge or 0)
		o.vitesseProprio()
	end
	function P.reveiller()
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		local m = o.manche()
		if not (m and m.sommeil and m.proprio) then
			return
		end
		m.sommeil, m.reveil = nil, os.clock() + SOMMEIL.lever
		m.prochaineFrappe = m.reveil
		m.proprio:SetAttribute("Reveil", workspace:GetServerTimeNow() + SOMMEIL.lever)
		m.proprio:SetAttribute("Pose", nil)
		tableau:SetAttribute("Sommeil", nil)
		for j, s in m.intrus do
			if s ~= "parti" then
				o.alerte({ j }, chasseur().nom .. " est réveillé… COURS !", ROUGE, 2.5)
			end
		end
		local h = racine(m.proprio)
		if h then
			o.rugir(h.Position)
		end
		task.delay(SOMMEIL.lever + 0.05, function()
			if o.manche() == m and not m.finie then
				o.vitesseProprio()
			end
		end)
	end
	-- Un bruit pendant son sommeil. À plusieurs, chacun pèse un peu moins. Rend vrai s'il dormait.
	function P.troubler(force, ou)
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		local m = o.manche()
		local h = m and m.sommeil and not m.finie and racine(m.proprio)
		if not h then
			return false
		end
		m.sommeil[1] += force * (m.contrat.sommeil or 1) * math.clamp(1.5 - (ou - h.Position).Magnitude / 80, 0.5, 1.5) / math.sqrt(math.max(#m.ordre, 1))
		m.sommeil[2] = os.clock()
		if m.sommeil[1] >= 100 then
			P.reveiller()
			o.effetClient:FireClient(m.proprio, "leurre", ou) -- il sait d'où venait le bruit de trop
		end
		return true
	end
	local function dormir(m, t) -- dix fois par seconde
		local z, h = m.sommeil, racine(m.proprio)
		if t > z[2] + SOMMEIL.calme then
			z[1] = math.max(z[1] - SOMMEIL.baisse * 0.1, 0)
		end
		tableau:SetAttribute("Sommeil", math.floor(z[1] / 4) * 4)
		if z[3] and t > z[3] then
			P.reveiller()
		elseif h and t > m.ronfle then -- son ronflement dit où il est ; il s'accélère quand il va se réveiller
			m.ronfle = t + 4.6 - z[1] * 0.025
			o.jouerSon("renifle", h.Position, 0.9, 0.42 + z[1] * 0.002, 90)
		end
	end
	-- Éliminé, on hante : un placard claque loin des copains, et le chasseur y va.
	function P.hanter(joueur)
		local m, e, t = o.manche(), etat[joueur], os.clock()
		if not (m and e and m.proprio) or m.finie or m.intrus[joueur] ~= "attrape" or t < (e.hante or 0) then
			return
		elseif m.sommeil then
			o.alerte({ joueur }, "Il dort : ne le réveille pas !", nil, 1.6)
			return
		end
		local choix, loin = nil, 0
		for _, a in m.maison.armoires do
			local pres = 60
			for j, s in m.intrus do
				local h = s == "actif" and racine(j)
				pres = h and math.min(pres, (h.Position - a.Position).Magnitude) or pres
			end
			pres += math.random() * 25
			if pres > loin then
				choix, loin = a, pres
			end
		end
		if choix then
			e.hante = t + CONFIG.Hanter
			joueur:SetAttribute("Hante", workspace:GetServerTimeNow() + CONFIG.Hanter)
			o.jouerSon("porte", choix.Position, 1.2, 0.8)
			o.effetClient:FireClient(m.proprio, "leurre", choix.Position)
			o.alerte({ joueur }, "Un placard claque : il va voir", nil, 1.8)
		end
	end
	function P.retirerBot(bot)
		etat[bot] = nil
		tableau:SetAttribute("Niveau", nil)
		bot.Parent = nil
		bot.Character:Destroy()
	end

	-- `lieux` : où il fait sa ronde.
	function P.piloter(bot, m, lieux)
		local R, palier = { patience = CONFIG.BotCerf.patience }, -1
		local G = CONFIG.BotCerf.gardiens[select(2, chasseur())]
		local niveau = ((bot:GetAttribute("Niveau") or 1) - 1) / (CONFIG.BotCerf.niveau.max - 1) -- 0 au premier niveau, 1 au dernier
		local RONDE, POURSUITE = CONFIG.BotCerf.ronde, CONFIG.BotCerf.poursuite
		RONDE, POURSUITE = RONDE[1] + (RONDE[2] - RONDE[1]) * niveau, POURSUITE[1] + (POURSUITE[2] - POURSUITE[1]) * niveau
		local cap, lourd = nil, 0 -- sa direction, et jusqu'à quand un virage le ralentit
		local function allure(genre, part)
			P.visee = CONFIG.VitesseIntrus[genre] * part * (os.clock() < lourd and G.virage or 1)
		end
		local depuis = 0 -- quand la poursuite a commencé
		local function poursuivre() -- lent d'abord, puis il allonge le pas : plus on traîne devant lui, plus il est près
			allure("sprint", (POURSUITE + m.diff.vitesse) * (0.78 + 0.22 * math.clamp((os.clock() - depuis) / CONFIG.BotCerf.lancee, 0, 1)))
		end
		local dernier = nil
		local function peser(h, dt) -- une masse : il s'ébranle, il ralentit, jamais d'à-coup
			local bouge = not dernier or (h.Position - dernier).Magnitude > 0.05
			dernier = h.Position
			local v = bouge and P.elan or math.min(P.elan or 0, 4)
			local ecart = (P.visee or 0) - v
			v += math.clamp(ecart, -CONFIG.BotCerf.masse[2] * dt, CONFIG.BotCerf.masse[1] * dt)
			if math.abs(v - (P.elan or 0)) > 0.02 then
				P.elan = v
				o.vitesseProprio()
			end
		end
		local function doser() -- plus la partie avance, mieux il voit et plus il insiste
			local d = m.diff
			local c = math.clamp(math.max(m.livres / m.quota, 1 - (m.fin - os.clock()) / d.duree), 0, 1)
			c = d.cerf[1] + (d.cerf[2] - d.cerf[1]) * c
			if math.abs(c - palier) > 0.05 then
				palier = c
				for nom, b in CONFIG.BotCerf.crescendo do
					R[nom] = (b[1] + (b[2] - b[1]) * c) * (1 - niveau) + (b[3] + (b[4] - b[3]) * c) * niveau
				end
			end
		end
		doser()
		allure("marche", RONDE)
		P.elan = 0
		o.vitesseProprio()
		local h, humain = racine(bot), bot.Character:FindFirstChildOfClass("Humanoid")
		-- Un chemin à pied d'abord ; en sautant seulement s'il n'y en a pas d'autre.
		local chemin, bond = PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 6, AgentCanJump = false }), PathfindingService:CreatePath({ AgentRadius = 2, AgentHeight = 6, AgentCanJump = true })
		for _, chute in { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll } do
			humain:SetStateEnabled(chute, false)
		end
		local gond, pivot = Instance.new("AlignOrientation"), Instance.new("Attachment") -- quand il se tourne sur place, il pivote au lieu de sauter d'un angle à l'autre
		pivot.Parent = h
		gond.Mode, gond.Attachment0, gond.MaxTorque, gond.Responsiveness, gond.Enabled = Enum.OrientationAlignmentMode.OneAttachment, pivot, math.huge, 9, true
		gond.MaxAngularVelocity = CONFIG.BotCerf.pivot -- le corps entier pivote, lourdement : on a le temps de passer dans son dos
		gond.CFrame = h.CFrame.Rotation
		gond.Parent = h
		humain.AutoRotate = false
		local function tourner(cf) -- rien : il regarde où il marche
			humain.AutoRotate = false -- le Pantin la rallume en sortant de sa pose
			local sens = h.AssemblyLinearVelocity * V(1, 0, 1)
			if cf or sens.Magnitude > 1.5 then
				gond.CFrame = (cf or CFrame.lookAlong(Vector3.zero, sens)).Rotation
			end
		end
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
		local guet = 1.4 -- combien de temps il reste à écouter
		local calme = os.clock() -- la dernière fois qu'il a entendu quelque chose
		local balaie = nil -- son orientation quand il commence à jeter un œil autour de lui
		local traque, fuite, ruse = nil, V(0, 0, 0), 0 -- pièces à fouiller après l'avoir perdu, vers où il filait, prochaine ruse permise
		bot.entendre = function(nom, a)
			calme = os.clock()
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
			local meilleur, distance, bord = nil, math.huge, math.cos(math.rad(R.cone / 2))
			for j, s in m.intrus do
				local hj, e = racine(j), etat[j]
				if s == "actif" and hj and e and not e.cache and not j:GetAttribute("Ombre") and hj.Position.Z > LIMITE + 1 then
					local d = hj.Position - h.Position
					local portee = j:GetAttribute("Allure") == "discret" and CONFIG.PorteeDiscret or R.vue
					if d.Magnitude < math.min(portee, distance) and (d.Magnitude < 5 and portee > CONFIG.PorteeDiscret or d.Unit:Dot(h.CFrame.LookVector) > (j == proie and d.Magnitude < 14 and os.clock() < vueA + 0.6 and 0.1 or bord)) and degage(hj.Position, j.Character) then
						meilleur, distance = j, d.Magnitude
					end
				end
			end
			return meilleur, distance
		end

		local function libre(vers, perso) -- la place de passer, à hauteur de meuble et sur toute sa largeur
			local filtre = RaycastParams.new()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { bot.Character, perso }, true
			local d = (vers - h.Position) * V(1, 0, 1)
			local cote = d.Magnitude > 1 and d.Unit:Cross(Vector3.yAxis) * 1.3 or Vector3.zero
			for _, e in { cote, -cote } do
				if workspace:Raycast(h.Position + e - V(0, 1.6, 0), d, filtre) then
					return false
				end
			end
			return true
		end
		local function plein(vers) -- du sol tout le long : couper un virage ne doit pas le jeter dans l'escalier
			local filtre = RaycastParams.new()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { bot.Character }, true
			for k = 1, 3 do
				if not workspace:Raycast(h.Position:Lerp(vers, k / 4), V(0, -5.5, 0), filtre) then
					return false
				end
			end
			return true
		end
		local points, rang, but, calculeA = {}, 1, nil, 0
		local bloqueA, bloqueP, suivi = os.clock(), h.Position, 0
		local function aller(p) -- renvoie vrai quand il y est, faux s'il n'y a pas de chemin
			local t = os.clock()
			p = V(math.clamp(p.X, -62, 62), p.Y, math.max(p.Z, LIMITE + 4))
			if t > suivi + 0.35 then -- il s'était arrêté exprès : il n'est pas coincé
				bloqueA, bloqueP = t, h.Position
			end
			suivi = t
			if (h.Position - p).Magnitude < 5 then
				return true
			end
			if not but or (p - but).Magnitude > 4 and t > calculeA + 0.4 or t > calculeA + 5 then
				but, calculeA = p, t
				local trouve
				for _, essai in { chemin, bond } do
					local ok = pcall(essai.ComputeAsync, essai, h.Position, p)
					if ok and essai.Status == Enum.PathStatus.Success then
						trouve = essai
						break
					end
				end
				if not trouve then
					points = {}
					return false
				end
				points, rang = trouve:GetWaypoints(), 2
				-- Pendant le calcul, il a avancé : on saute les points déjà derrière lui, sinon il fait demi-tour.
				while points[rang + 1] and (points[rang + 1].Position - h.Position).Magnitude <= (points[rang + 1].Position - points[rang].Position).Magnitude do
					rang += 1
				end
			end
			while points[rang] and ((points[rang].Position - h.Position) * V(1, 0, 1)).Magnitude < 2.4 do
				rang += 1
			end
			for _ = 1, 2 do -- il coupe les virages quand la voie est libre, au lieu de marcher de point en point
				local s, q = points[rang + 1], points[rang]
				if not (s and q.Action == Enum.PathWaypointAction.Walk and s.Action == Enum.PathWaypointAction.Walk and math.abs(s.Position.Y - q.Position.Y) < 0.4 and math.abs(s.Position.Y + 3 - h.Position.Y) < 1.5) then
					break
				end
				local la = V(s.Position.X, h.Position.Y, s.Position.Z)
				if (la - h.Position).Magnitude > 14 or not libre(la) or not plein(la) then
					break
				end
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
				humain.Jump, but = t > bloqueA + 2.6, nil -- il recalcule d'abord ; il ne saute que s'il insiste
				if t > bloqueA + 5 then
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

		local regarde
		local function viser(j) -- vers qui sa tête se tourne, pour l'écran des joueurs ; jamais en Embuscade
			local id = j and not bot:GetAttribute("Embuscade") and j.UserId or nil
			if id ~= regarde then
				regarde = id
				bot:SetAttribute("Vise", id)
			end
		end
		local function agir(t)
			tourner(nil)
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
				allure("marche", CONFIG.BotCerf.enquete) -- sans courir : le temps qu'un copain le relève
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
				viser(vu)
				if proie ~= vu then -- sa tête pivote vers lui ; le corps ne suit qu'après
					local neuf = t > vueA + 8
					depuis = neuf and t + R.repere or depuis
					pause = math.max(pause, t + (neuf and R.repere or R.reaction))
					if neuf then
						task.delay(R.repere, function()
							if o.manche() == m and not m.finie and h.Parent then
								o.rugir(h.Position)
							end
						end)
					end
				end
				proie, vueA, piste, cachette, ronde, balaie = vu, t, nil, nil, nil, nil
				poursuivre()
				if d > 22 and P.statue(bot) then -- sa proie s'éloigne : inutile de rester figé
					P.pouvoir(bot, 5)
				end
				local cible = racine(vu).Position
				fuite, traque = racine(vu).AssemblyLinearVelocity * V(1, 0, 1), nil
				local devant = cible + fuite * math.min(d / 40, 0.5) -- il coupe la route au lieu de courir derrière
				if t < pause then
					humain:MoveTo(h.Position)
				elseif d < CONFIG.PorteeFrappe * 0.8 or cible.Y > h.Position.Y and ((cible - h.Position) * V(1, 0, 1)).Magnitude < 5.5 and d < 11 then -- perché sur un meuble : la hache monte
					tourner(CFrame.lookAt(h.Position, V(cible.X, h.Position.Y, cible.Z)))
					humain:MoveTo(cible)
					if not CONFIG.CaptureDirecte then
						o.frapper(bot)
					end
				else
					if d < 30 and math.abs(cible.Y - h.Position.Y) < 4 and libre(cible, vu.Character) then
						devant = libre(devant, vu.Character) and devant or cible
						humain:MoveTo(devant) -- en ligne droite : rien ne le gêne
						local sens = (devant - h.Position) * V(1, 0, 1)
						if d > 13 and math.random() < R.charge and h.CFrame.LookVector:Dot(sens.Unit) > 0.96 and (not G.couloir or degage(h.Position + sens.Unit * G.couloir, vu.Character)) and t > (etat[bot].recharges[2] or 0) then
							P.pouvoir(bot, 2)
							charge = t + G.charge[1] + 0.05 -- lancé, il ne tourne plus : on l'esquive, et le mur l'assomme
							humain:MoveTo(h.Position + (devant - h.Position).Unit * 60)
						end
					elseif aller(cible) == false then -- perché, sans chemin jusqu'à lui : il vient au pied du meuble
						humain:MoveTo(V(cible.X, h.Position.Y, cible.Z))
					end
				end
				piste = { cible, t, vu.Character, t }
				return
			end
			viser(nil)
			if t < pause then
				humain:MoveTo(h.Position)
				if balaie then -- il jette un œil : d'un côté, puis de l'autre
					tourner(balaie * CFrame.Angles(0, math.sin((pause - t) / math.max(guet, 1) * math.pi * 2) * 0.9, 0)) -- une seule fois, lentement, quelle que soit la pause
				end
				return
			end
			balaie = nil

			-- 3. Il l'a perdu, ou il a entendu quelque chose : il va voir, et ouvre parfois une cachette tout près.
			if piste and t > piste[2] then
				if proie then
					poursuivre() -- jusqu'à l'endroit où il l'a vu pour la dernière fois
				else
					allure("marche", CONFIG.BotCerf.enquete)
				end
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
				piste, proie, pause, balaie = nil, nil, t + (poursuivait and 2.6 or 2), h.CFrame.Rotation
				guet = pause - t
				allure("marche", CONFIG.BotCerf.enquete)
				if poursuivait then
					o.jouerSon(chasseur().sons[1], h.Position, 1)
				end
				traque = poursuivait and { fin = math.max(vueA + R.memoire, t + 2.5), voisines(fuite) } or nil -- à toi de retenir ton souffle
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

			allure("marche", RONDE)
			-- Plus rien à entendre, personne à garder : il retourne se coucher.
			if not m.alarme and (m.siestes or 0) < SOMMEIL.siestes and t > math.max(calme, vueA) + SOMMEIL.rendort then
				local libreEncore = true
				for _, s in m.intrus do
					libreEncore = libreEncore and s ~= "cage" and s ~= "aterre"
				end
				local arrive = libreEncore and aller(m.couche)
				if arrive then
					m.siestes, ronde = (m.siestes or 0) + 1, nil
					humain:MoveTo(h.Position)
					P.endormir(m, 30)
					for j, s in m.intrus do
						if s == "actif" then
							o.alerte({ j }, chasseur().nom .. " se rendort… Plus un bruit.", VERT, 2.5)
						end
					end
				elseif arrive == false then
					calme = t -- le chemin est coupé, ou il a quelqu'un à garder
				end
				if arrive ~= false then
					return
				end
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
				local jardin = m.maison.promenade
				ronde = jardin and math.random() < CONFIG.BotCerf.dehors and jardin[math.random(#jardin)] or enCage and #m.ordre > 1 and tirage < 0.3 and V(16, o.CAVE + 1, 8) or #restes > 0 and tirage < 0.65 and restes[math.random(#restes)] or lieux[math.random(#lieux)]
			end
			local arrive = aller(ronde)
			if arrive ~= nil then
				guet = 1.8 + math.random() * 2
				ronde, pause = nil, t + (arrive and guet or 0.2)
				if arrive then
					balaie = h.CFrame.Rotation -- il s'arrête, il écoute, sa tête fait le tour de la pièce
					capacite(4, 0.35)
					capacite(3, 0.3)
					capacite(5, 0.12)
				end
			end
		end

		local lampes, saut = {}, 0
		while o.manche() == m and not m.finie and not m.victoire and h.Parent do -- victoire : il est dans le film
			local t = os.clock()
			if G.neons and t > saut and t > m.reveil then
				saut = t + 0.4
				clignoter(h, m, lampes, G.neons, 0.65)
			end
			local v = h.AssemblyLinearVelocity * V(1, 0, 1)
			if G.virage and v.Magnitude > 4 then
				if cap and v.Unit:Dot(cap) < 0.95 then
					lourd = t + 0.5
				end
				cap = v.Unit
			end
			if t < m.reveil or t < m.sonne then
				bloqueA = t
			elseif t > charge then
				doser()
				ouvrir()
				agir(t)
				peser(h, 0.1)
			end
			task.wait(0.1)
		end
		gond:Destroy() -- la suite (film, fête) le place elle-même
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

	local function sauter(joueur, part)
		local h = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
		if h then
			h.UseJumpPower, h.JumpHeight = false, CONFIG.Saut * part
		end
	end
	-- Le culot : `quoi`, une ligne de Config (Culot, Esquive). Renvoie faux si c'est trop tôt ou trop souvent.
	local function oser(joueur, quoi, phrase)
		local e, r, t = etat[joueur], CONFIG[quoi], os.clock()
		local d = e.culot[quoi] or { 0, 0 }
		if t < d[1] or d[2] >= r.max then
			return false
		end
		e.culot[quoi] = { t + r.repit, d[2] + 1 }
		o.gagner(joueur, r.pieces, quoi)
		o.alerte({ joueur }, phrase .. " +" .. math.round(r.pieces * P.prime(joueur, quoi)), nil, 1.4)
		return true
	end
	function P.mimer(joueur, id) -- la touche B : un signal, une emote qu'on possède, ou celle qui est équipée
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		if CONFIG.RatonSobre and joueur:GetAttribute("EnPartie") and joueur:GetAttribute("Role") == "intrus" then
			return
		end
		local e, signal = etat[joueur], nil
		for _, s in CONFIG.Signaux do
			signal = signal or s.id == id and s
		end
		if signal then
			if os.clock() < (e.signalA or 0) then
				return
			end
			e.signalA = os.clock() + 1.5
			joueur:SetAttribute("Signal", signal.id .. ":" .. math.floor(os.clock() * 10))
		end
		if joueur:GetAttribute("Cache") or joueur:GetAttribute("Ombre") or signal and joueur:GetAttribute("Statut") == "aterre" then
			return -- un geste, ou des larmes qui jaillissent d'une armoire, le trahiraient
		end
		local a = type(id) == "string" and e.possede[id] and Catalogue.ParId[id]
		a = signal or a and a.slot == "emote" and a or id ~= "danse" and Catalogue.ParId[(e.essai or e.equipe).emote or ""]
		joueur:SetAttribute("Emote", a and (a.geste or a.anim) or 507771019)
		joueur:SetAttribute("EmoteBoucle", not a or a.boucle == true)
		joueur:SetAttribute("EmoteDepart", os.clock())
		if not signal then
			P.narguer(joueur)
		end
	end
	function P.narguer(joueur) -- une emote sous le nez du chasseur : il sait où tu es, et ça paie
		local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
		local m = o.manche()
		local h, hp = racine(joueur), m and m.proprio and racine(m.proprio)
		if not (h and hp) or m.finie or m.intrus[joueur] ~= "actif" or etat[joueur].cache or os.clock() < m.reveil or m.proprio:GetAttribute("Embuscade") then
			return
		end
		local d = h.Position - hp.Position
		local filtre = RaycastParams.new()
		filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { joueur.Character, m.proprio.Character }, true
		if d.Magnitude < CONFIG.Culot.portee and not workspace:Raycast(hp.Position + V(0, 1.6, 0), d - V(0, 1.6, 0), filtre) and oser(joueur, "Culot", "Quel culot !") then
			o.effetClient:FireClient(m.proprio, "leurre", h.Position)
		end
	end
	function P.esquiver(joueur, hp) -- la hache vient de passer sans le toucher
		local h, e = racine(joueur), etat[joueur]
		if h and (h.Position - hp).Magnitude < CONFIG.Esquive.portee and h.AssemblyLinearVelocity.Magnitude > 6 and oser(joueur, "Esquive", "Esquivé !") then
			e.endurance = math.min(e.endurance + CONFIG.Esquive.souffle, 100)
		end
	end
	function P.preparerJoueur(joueur, raton)
		local e = etat[joueur]
		e.sac, e.recharges, e.entrave, e.force, e.elan, e.invulnerable, e.v = {}, {}, 0, 0, 0, 0, nil
		e.vie, e.poursuite, e.nuit, e.gros, e.fuite, e.revele = CONFIG.Vies, 0, {}, nil, 0, nil
		joueur:SetAttribute("Revele", nil)
		joueur:SetAttribute("Fuite", nil)
		joueur:SetAttribute("Frisson", nil)
		e.culot = {}
		joueur:SetAttribute("Vie", raton and e.vie or nil)
		joueur:SetAttribute("Statut", raton and "actif" or nil)
		joueur:SetAttribute("Embuscade", nil)
		joueur:SetAttribute("Ombre", nil)
		for n = 1, 5 do
			joueur:SetAttribute("Recharge" .. n, nil)
		end
		majSac(joueur)
		if raton then
			joueur:SetAttribute("Griffes", talent(joueur, 3))
			if joueur:GetAttribute("Outil") == "outil_balle" then
				joueur:SetAttribute("Projectile", "Balle")
			end
			sauter(joueur, 1 + talent(joueur, 2))
		end
	end

	-- L'aide des premières parties : une phrase quand la situation arrive, une seule fois par compte, jamais deux d'affilée. Les plus urgentes d'abord.
	local function aider(joueur, id, quand)
		local e, t = etat[joueur], os.clock()
		if quand and not e.aides[id] and t > (e.prochaineAide or 0) then
			e.aides[id], e.prochaineAide = true, t + 11
			o.effetClient:FireClient(joueur, "aide", id)
		end
	end
	function P.conseiller(j, m, s, d) -- d : distance au chasseur
		local e, t = etat[j], os.clock()
		if type(j) == "table" or not (e and e.chargeOk and e.aides) or t < m.debut + 6 then
			return
		elseif s == "chasseur" then
			aider(j, "cadran", t > m.reveil + 10)
			aider(j, "cachette", t > m.reveil + 45)
		elseif s == "actif" and not e.cache then
			local aTerre = false
			for _, x in m.intrus do
				aTerre = aTerre or x == "aterre"
			end
			aider(j, "sommeil", m.sommeil ~= nil and m.sommeil[1] > 12)
			aider(j, "poursuite", t < (e.poursuite or 0))
			aider(j, "proche", d < 40 and t > m.reveil and j:GetAttribute("Allure") ~= "discret")
			aider(j, "copain", aTerre)
			aider(j, "touche", e.vie < CONFIG.Vies)
			aider(j, "souffle", e.endurance < 5)
			aider(j, "lancer", j:GetAttribute("Projectile") ~= nil)
			aider(j, "gros", m.gros ~= nil and (racine(j).Position - m.gros.objet.Position).Magnitude < 13)
			aider(j, "sac", #e.sac > 0)
			aider(j, "butin", t > m.debut + 9 and #e.sac == 0)
		end
	end

	-- Les surnoms de fin de partie : le meilleur de chaque ligne de Surnoms, un seul par joueur.
	function P.surnoms(joueurs)
		local liste, pris = {}, {}
		for _, s in CONFIG.Surnoms do
			local meilleur, record = nil, s.min - 1
			for _, j in joueurs do
				local n = 0
				for _, r in s.raisons do
					n += etat[j] and etat[j].nuit[r] or 0
				end
				if not pris[j] and n > record then
					meilleur, record = j, n
				end
			end
			if meilleur then
				pris[meilleur] = true
				table.insert(liste, meilleur.DisplayName .. " : " .. s.nom .. " (" .. (s.mot == "$" and "$" .. record or record .. " " .. s.mot .. (record > 1 and "s" or "")) .. ")")
			end
		end
		for _, j in joueurs do
			if not pris[j] then
				table.insert(liste, j.DisplayName .. " : " .. CONFIG.SurnomDefaut)
			end
		end
		return liste
	end

	-- Le contrat de la partie : annoncé quand l'arrivée est passée, puis ses pannes de courant.
	local function contrat(m, t)
		local c = m.contrat
		if c.nom and not m.annonce and t > m.debut + 5.5 then
			m.annonce = true
			local tous = m.proprio and type(m.proprio) ~= "table" and { m.proprio } or {}
			for j in m.intrus do
				table.insert(tous, j)
			end
			o.alerte(tous, c.nom .. ". " .. (m.commande and c.effet:format(m.commande) or c.effet), rgb(255, 190, 60), 5)
		end
		if c.coupures and m.diff.duree - m.fin + t > 25 then
			if m.noir and t > m.noir then
				m.noir = nil
				o.couperCourant(m.maison, false)
			elseif t > (m.panne or 0) and not m.noir and not m.maison.courantCoupe then -- pas pendant une coupure du chasseur
				m.noir, m.panne = t + CONFIG.DureeCoupure, t + CONFIG.DureeCoupure + math.random(c.coupures[1], c.coupures[2])
				o.couperCourant(m.maison, true)
				o.jouerSon("coupure", nil, 0.7)
			end
		end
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
		if m.sommeil and m.proprio then
			dormir(m, t)
		end
		local tracer = t > prochaineTrace
		if tracer then
			prochaineTrace = t + 0.6
			while m.traces[1] and t - m.traces[1][2] > P.duree do
				table.remove(m.traces, 1)
			end
		end
		pousser(m)
		if m.gros then
			ticGros(m, t)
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
			if e and e.revele and (s ~= "actif" or e.cache or t > e.revele) then
				e.revele = nil
				j:SetAttribute("Revele", nil)
			end
			if s == "actif" and h and e then
				e.derniereposition = h.Position
				-- La peur donne des jambes : il court, il s'éloigne d'un chasseur réveillé. Une embuscade reste muette.
				local loin, va = hp and (h.Position - hp.Position) or V(0, 0, 0), h.AssemblyLinearVelocity * V(1, 0, 1)
				if hp and t > m.reveil and loin.Magnitude < CONFIG.Frisson.portee and math.abs(loin.Y) < 9 and va.Magnitude > 10 and va:Dot(loin) > 0 and j:GetAttribute("Allure") == "sprint" and not e.gros and not e.cache and not m.proprio:GetAttribute("Embuscade") then
					e.fuite = t + CONFIG.Frisson.reste
				end
				if CONFIG.CaptureDirecte and hp and not (e.cache or m.sommeil or m.gele) and t > math.max(m.reveil, m.sonne) and (loin * V(1, 0, 1)).Magnitude < CONFIG.Contact and loin.Y > -4 and loin.Y < 9 then -- il le touche : c'est fini
					local filtre = RaycastParams.new()
					filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { m.proprio.Character, j.Character }, true
					if not workspace:Raycast(hp.Position + V(0, math.max(loin.Y, 0), 0), h.Position - hp.Position - V(0, math.max(loin.Y, 0), 0), filtre) and P.degats(j, 9, hp.Position) then
						local _, surgir = P.puissanceCoup(m.proprio)
						surgir()
						o.effetClient:FireClient(m.proprio, "frappe", true)
						continue
					end
				end
				-- Le frisson se sent aussi à côté du dormeur, moins fort. Par paliers, pour ne pas inonder le réseau.
				local peur = hp and not m.proprio:GetAttribute("Embuscade") and math.clamp((CONFIG.Frisson.portee - loin.Magnitude) / 20, 0, m.sommeil and 0.6 or 1) or 0
				j:SetAttribute("Frisson", peur > 0 and math.ceil(peur * 5) / 5 or nil)
				j:SetAttribute("Fuite", t < (e.fuite or 0) and j:GetAttribute("Allure") == "sprint" or nil)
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
				P.conseiller(j, m, s, hp and (h.Position - hp.Position).Magnitude or math.huge)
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
						o.alerte({ j }, "CLAC ! " .. chasseur().piege, ROUGE, 2)
						if m.proprio then
							o.effetClient:FireClient(m.proprio, "leurre", h.Position)
							o.alerte({ m.proprio }, "Un raton est pris dans ton piège !", ROUGE, 2.5)
						end
					end
				end
				if (#e.sac > 0 or e.gros) and h.Position.Y > -5 and ((h.Position - ZONE) * V(1, 0, 1)).Magnitude < 9.5 then
					livrer(j, e, m)
				end
			end
		end
		contrat(m, t)
		if m.proprio then
			P.conseiller(m.proprio, m, "chasseur", 0)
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
			e.sac, e.gros = {}, nil
		end
		if type(joueur) ~= "table" then
			sauter(joueur, 1)
		end
		for _, nom in { "Revele", "Fuite", "Frisson", "Porte", "Griffes", "Vie", "Statut", "Sac", "SacMax", "Embuscade", "EmbuscadeFin", "DeboutA", "Pose", "Reveil", "Poursuite", "Ombre", "Proximite", "Pieges", "Recharge1", "Recharge2", "Recharge3", "Recharge4", "Recharge5" } do
			joueur:SetAttribute(nom, nil)
		end
	end

	return P
end
