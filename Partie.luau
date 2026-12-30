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
	local vues, k = {}, 0
	for _, l in maison.lieu == "manoir" and maison.lampes or {} do -- au plafond, une lumière presque blanche : l'orange reste aux lampes posées, aux bougies et au feu
		if not l.fixe and l.part.Position.Y > 8 and l.teinte then
			l.teinte = l.teinte:Lerp(Color3.fromRGB(206, 210, 222), 0.6)
			l.lumiere.Color = l.lumiere.Color:Lerp(Color3.fromRGB(206, 210, 222), 0.6)
		end
	end
	for _, l in maison.lampes do
		if l.fixe then -- une lampe voulue là, à cette force (signature, Hub.luau)
			continue
		end
		local meurt = vues[l.lumiere] -- plusieurs dalles partagent parfois la même lumière
		if meurt == nil then
			k += 1
			meurt = k % r.une == 0
			if r.vive then
				meurt = k % r.vive ~= 0
			end
			vues[l.lumiere] = meurt
			l.lumiere.Brightness *= meurt and r.reste or r.force
			l.lumiere.Range *= meurt and 0.8 or r.portee
			if r.vive and not meurt then -- d'un quartier à l'autre, plus clair ou presque noir : on se repère à ça
				l.lumiere.Brightness *= 1 + math.clamp(math.noise(l.part.Position.X / 46 + 3.3, l.part.Position.Z / 46 + 7.7) * 1.5, -0.45, 0.45)
			end
		end
		if meurt and l.part.Material == Enum.Material.Neon then -- la dalle s'éteint avec elle
			l.teinte = l.part.Color:Lerp(Color3.new(), 0.86)
			l.part.Color = l.teinte
		end
	end
	LIEUX.percer(maison)
end
-- Au plafond, une ampoule nue éclaire tout pareil, et traverse les murs. Ici elle devient un cône vers le bas : une flaque de lumière au sol, du noir entre deux, une ombre sous chaque meuble.
local CONES = { bassins = { 108, 5, 1.4 }, hotel = { 112, 5.6, 1.4 }, dedale = { 100, 5.6, 1.4 }, nef = { 96, 6.4, 1.6 }, cloitre = { 96, 4.4, 1.5 }, colonnes = { 104, 7.5, 1.6 } } -- ouverture, force, portée
function LIEUX.percer(maison)
	local c, faites = CONES[maison.plan or ""], {}
	for _, l in c and maison.lampes or {} do
		local n, p = l.lumiere, l.lumiere.Parent
		if faites[n] then
			l.lumiere = faites[n]
		elseif not l.fixe and p and p:IsA("BasePart") and n:IsA("PointLight") and p.Position.Y > 8 then -- les appliques et les lampes posées restent des lueurs
			local face, bas = nil, -2
			local axes = { { Enum.NormalId.Right, p.CFrame.RightVector.Y }, { Enum.NormalId.Top, p.CFrame.UpVector.Y }, { Enum.NormalId.Front, p.CFrame.LookVector.Y } }
			local envers = { Enum.NormalId.Left, Enum.NormalId.Bottom, Enum.NormalId.Back }
			for k, a in axes do -- la face qui regarde le sol
				if math.abs(a[2]) > bas then
					face, bas = a[2] < 0 and a[1] or envers[k], math.abs(a[2])
				end
			end
			local s = Instance.new("SpotLight")
			s.Color, s.Enabled, s.Shadows, s.Face, s.Angle = n.Color, n.Enabled ~= false, false, face, c[1]
			s.Brightness, s.Range = n.Brightness * c[2], math.min(n.Range * c[3], 60)
			if maison.lieu == "chateau" and p.Position.Y < 11 then -- une torche collée à son pilier : large et douce, sinon elle brûle la pierre et dessine un rond au sol
				s.Angle, s.Brightness = 150, s.Brightness * 0.3
			end
			s:AddTag("Ombre") -- le client allume les ombres des plus proches
			n:Destroy()
			s.Parent = p
			faites[n], l.lumiere = s, s
		end
	end
end
-- Les teintes : tout ce qui n'est pas une image s'éteint. Rouges vers le bordeaux, jaunes, verts et bleus passés, bois plus sombres. Ni les néons, ni les vitres. Les images des meubles, elles, sont repeintes par outils/meubles/patine.py.
function LIEUX.patiner(maison)
	local seuil = maison.lieu == "backrooms" and 0.45 or 0.3 -- les Backrooms ont déjà leurs propres teintes (NIVEAUX, Salon.luau)
	local function eteindre(c)
		local h, s, v = c:ToHSV()
		if seuil > 0.4 and s > 0.04 and h > 0.19 and h < 0.55 then -- ni vert ni rouge aux Backrooms : un gris neutre, sinon du bleu aux piscines, de la moutarde ailleurs
			return s < 0.25 and Color3.fromHSV(0.6, s * 0.3, v) or Color3.fromHSV(maison.plan == "bassins" and 0.6 or 0.11, 0.6, math.min(v, 0.4))
		end
		if seuil > 0.4 and v > 0.6 then -- portes et cadres restés jaune clair
			return Color3.fromHSV(h, s * 0.7, v * 0.45)
		elseif s < seuil or v < 0.1 then
			return c
		elseif h < 0.035 or h > 0.92 then
			return Color3.fromHSV(0.985, s * 0.74, math.min(v * 0.66, 0.4))
		elseif h < 0.125 then
			return Color3.fromHSV(h, s * 0.8, v * 0.78)
		elseif h < 0.2 then
			return Color3.fromHSV(h, s * 0.62, v * 0.74)
		end
		return Color3.fromHSV(h, s * (h < 0.52 and 0.42 or 0.55), v * 0.68)
	end
	for n, p in maison.dossier:GetDescendants() do
		if n % 4000 == 0 then
			task.wait()
		end
		if maison.lieu == "manoir" and (p.Name == "Plafond" or p.Name == "PlafondEtage") and p:IsA("BasePart") then -- c'est aussi le plancher de l'étage
			p.Color, p.Material = Color3.fromRGB(64, 53, 43), Enum.Material.WoodPlanks
		elseif p:IsA("BasePart") and p:GetAttribute("Franc") then
			continue -- une couleur choisie, au chiffre près (NIVEAUX)
		elseif p:IsA("BasePart") and p.Material ~= Enum.Material.Neon and p.Material ~= Enum.Material.Glass and p.Transparency < 1 then
			p.Color = eteindre(p.Color)
		elseif p:IsA("BasePart") and p.Transparency < 1 then -- les vitraux et enseignes trop vifs ; les lampes chaudes ne changent pas
			local h, s, v = p.Color:ToHSV()
			if s > 0.5 and v > 0.35 and (h > 0.17 or h < 0.03) then
				p.Color = Color3.fromHSV(h, s * 0.7, v * 0.3)
			end
		elseif p:IsA("Texture") then
			p.Color3 = eteindre(p.Color3)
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
		if LIEUX.facades then -- une vraie fenêtre viendra se poser là (LIEUX.parvis)
			local q = decor(l, h, 0.3, 0, 0, 0, couleur, M.Glass, nil, "Ogive")
			q.CFrame = cf * CFrame.new(0, h / 2, 0.3)
			return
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
		for k = 0, LIEUX.facades and -1 or 3 do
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
	if not LIEUX.facades then
	disque(11.4, 0.8, 45.2, SOMBRE, M.Slate) -- la rosace
	disque(9.8, 0.6, 45.5, C(150, 30, 46), M.Neon)
	disque(5.4, 0.6, 45.6, C(48, 66, 150), M.Neon)
	disque(2, 0.7, 45.7, C(214, 158, 58), M.Neon)
	for k = 0, 3 do
		decor(0.3, 9.8, 0.3, 0, 38.5, 45.95, FER, M.Metal, A(0, 0, k * math.pi / 4))
	end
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
-- Ce qu'on voit en arrivant : la façade, la grille, la rue. Bâti après l'agrandissement, donc aux vraies mesures ; `poser(nom, pied, échelle, parent)`, l'avant vers +Z.
-- Rien de fantaisiste ici (demande du créateur, 28 décembre 2026) : ni enseigne, ni buis taillés, ni fleurs, ni bannières, ni vitraux fluo.
function LIEUX.parvis(maison, id, o, poser)
	if not LIEUX.facades then
		return
	end
	local C, V, M, A = Color3.fromRGB, Vector3.new, Enum.Material, CFrame.Angles
	local d, manoir, rng = maison.dossier, id == "manoir", Random.new(5)
	local function pose(nom, cf, e)
		local p = poser(nom, cf, e or V(1, 1, 1), d)
		if p then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, p.Size.Magnitude > 9
		end
		return p
	end
	local function bloc(l, h, p, x, y, z, couleur, matiere) -- y : le bas
		local q = o.bloc(d, V(l, h, p), V(x, y + h / 2, z), couleur, matiere, "Parvis")
		q.CastShadow = false
		return q
	end
	local function borne(l, h, p, x, y, z) -- invisible : on ne traverse pas une grille
		bloc(l, h, p, x, y, z, C(60, 60, 60), M.Concrete).Transparency = 1
	end
	local function pan(nom, x1, x2, y1, y2, z) -- un pan de mur face à la rue, en carreaux de douze
		local nx, ny = math.max(1, math.round((x2 - x1) / 12)), math.max(1, math.round((y2 - y1) / 12))
		local l, h = (x2 - x1) / nx, (y2 - y1) / ny
		for i = 1, nx do
			for j = 1, ny do
				pose(nom, CFrame.new(x1 + (i - 0.5) * l, y1 + (j - 1) * h, z), V(l / 12, h / 12, 1)).CastShadow = false
			end
		end
	end
	-- 1. Le jardin de lotissement s'en va ; il revient avec la maison suivante.
	local PARTENT = { Haie = true, Massif = true, Lierre = true, Citrouille = true, Pilier = true, Boule = true, Grille = true, Marquage = true, BoiteAuxLettres = true, Reverbere = true, Panneau = true, Allee = true, Trottoir = true, Nain = true, WedgePart = true }
	for _, q in workspace.Decor:GetChildren() do
		if q:IsA("BasePart") and q.Position.Z > 56 and q.Position.Z < 107 and (PARTENT[q.Name] or q.Name == "Rue" and q.Size.X < 100 or q.Name == "Deco") then
			table.insert(retires, q)
			q.Parent = nil
		end
	end
	-- 2. La rue : un chemin de terre au manoir, des pavés au château.
	local SOL, TERRE = manoir and C(58, 47, 38) or C(66, 65, 72), manoir and M.Ground or M.Cobblestone
	bloc(442, 0.3, 22, 0, 0.32, 88, SOL, TERRE)
	bloc(9.5, 0.24, 7.4, 0, 0.06, 73.6, SOL:Lerp(C(120, 112, 102), 0.25), manoir and M.Pebble or M.Cobblestone)
	if manoir then
		for _, s in { -1, 1 } do -- deux ornières
			bloc(442, 0.06, 2.2, 0, 0.6, 88 + s * 3.2, SOL:Lerp(Color3.new(), 0.35), M.Mud).CanCollide = false
		end
	end
	-- 3. La clôture, de part et d'autre du portail ; la voiture garde sa place à l'est.
	for _, q in { { -87, -12.8 }, { 12.8, 63 }, { 78, 86 } } do
		local n = math.round((q[2] - q[1]) / 8)
		local l = (q[2] - q[1]) / n
		for k = 1, n do
			local x = q[1] + (k - 0.5) * l
			if manoir then
				pose("grille_fer", CFrame.new(x, 0, 74.6), V(l / 8, 1, 1))
			else
				pose("creneau", CFrame.new(x, 1.6, 74.6), V(l / 8, 1, 1))
				pose("creneau", CFrame.new(x, 1.6, 74.6) * A(0, math.pi, 0), V(l / 8, 1, 1))
				bloc(l, 2, 1.4, x, 0, 74.6, C(84, 84, 92), M.Cobblestone)
			end
		end
		borne(q[2] - q[1], 9, 1.6, (q[1] + q[2]) / 2, 0, 74.6)
	end
	for _, s in { -1, 1 } do
		pose("pilier_portail", CFrame.new(s * 10.7, 0, 74.6))
		borne(4, 12, 4, s * 10.7, 0, 74.6)
		pose("vantail", CFrame.new(s * 8.3, 0.1, 74.2) * A(0, math.rad(90 - s * -14), 0))
	end
	-- Des arbres morts, et des tombes au bord du chemin, en face : trois au manoir ; au château, un cimetière et son caveau (devant lui, il y a les douves).
	local function planter(nom, x, z, e, a, l, h)
		if pose(nom, CFrame.new(x, 0, z) * A(0, a, 0), V(e, e, e)) and l then
			borne(l, h, l, x, 0, z)
		end
	end
	for k, q in { { -52, 68, 1.05 }, { -38, 71, 0.8 }, { 40, 71, 0.9 }, { 57, 68.5, 1.1 }, { -90, 107, 1.35 }, { -31, 104, 1.1 }, { 38, 104, 1.25 }, { 74, 105, 1 } } do
		if manoir or k > 4 then
			planter("arbre_mort", q[1], q[2], q[3], k * 2.3, 1.8, 9)
		end
	end
	for k = 1, manoir and 3 or 6 do
		local s = k % 2 == 0 and 1 or -1
		planter(k % 3 == 0 and "tombe_croix" or "tombe_dalle", -65 + s * (4 + k * 2), 102.5 + k % 3, 0.85, math.pi + rng:NextNumber(-0.16, 0.16), 2, 4)
	end
	if not manoir then
		planter("mausolee", -65, 109, 0.85, math.pi, 9, 9)
	end
	-- 4. Les fenêtres : presque toutes éteintes. Une seule sur cinq garde une lueur.
	local function fenetre(nom, cf, l, h, lueur)
		local e = nom == "fen_haute" and V(l / 3.5, h / 6.8, 1) or V((l + 0.8) / 3.8, (h + 2.4) / 8.6, 1)
		pose(nom, cf * CFrame.new(0, nom == "fen_haute" and -0.75 * e.Y or -0.6 * e.Y, 0), e)
		if lueur then
			local v = bloc(l * 0.98, h * 0.98, 0.06, 0, 0, 0, C(148, 88, 38), M.Neon)
			v.CFrame, v.CanCollide = cf * CFrame.new(0, h / 2, -0.02), false
		end
	end
	local baies = {}
	for _, p in d:GetChildren() do
		if p:IsA("BasePart") and (p.Name == "Croisee" and p.Material == M.Neon or p.Name == "Ogive") then
			table.insert(baies, { p.CFrame, p.Size })
		end
	end
	for _, p in d:GetChildren() do
		local q = p:IsA("BasePart") and p.Position
		if q and (p.Name == "Croisee" or p.Name == "Ogive" or p.Name == "OeilDeBoeuf" or q.Z > 57.2 and q.Z < 76 and (p.Name == "BowWindow" or p.Name == "VitreBow" or p.Name == "Croisillon" or p.Name == "ToitBow" or p.Name == "Volet" or p.Name == "Vitre" or p.Name == "Deco" and p.Material == M.WoodPlanks or p.Name == "Feuille" or p.Name == "Fleurs" or p.Name == "Pot"
			or p.Name == "Chaise" or manoir and (p.Name == "ToitPorche" or p.Name == "Poteau" or p.Name == "Rambarde" or p.Name == "Barreau") or p.Name == "Manoir" and math.abs(q.X) < 3 and q.Y > 38)
			or p.Name == "Rempart" and p.Material == M.Fabric or p.Name == "Rempart" and p.Material == M.Metal and q.Z > 67.4 and q.Y > 13 and q.Y < 15 or not manoir and p.Name == "Rempart" and q.Z > 57 and q.Z < 59.5 and q.Y > 25 and q.Y < 31.5 and math.abs(q.X) < 62) then
			p:Destroy()
		end
	end
	for k, b in baies do
		local pied = b[1] * CFrame.new(0, -b[2].Y / 2, -0.1)
		if pied.Z > 56 and pied.Z < 57.5 then
			pied += V(0, 0, 57.42 - pied.Z) -- devant les carreaux du mur
		end
		if not (manoir and pied.Position.Z > 62 and pied.Position.Y < 24 and math.abs(pied.Position.X) < 15) then -- là, le fronton
			fenetre(manoir and "fen_haute" or "fen_ogive", pied, b[2].X, b[2].Y, k % 5 == 2)
		end
	end
	if manoir then -- 5. Le manoir : de la brique sombre, des chaînages de pierre, un portique
		local BRIQUE, PIERRE, ARDOISE = C(74, 47, 41), C(104, 96, 86), C(40, 40, 46)
		for _, p in d:GetChildren() do
			local q = p:IsA("BasePart") and p.Position
			if q and p.Name ~= "Sculpte" and (math.abs(q.X) > 63.2 or q.Z > 56.6 or q.Z < -112.6 or q.Y > 24.9) and q.Y > 0 and q.Z < 76 then
				if (p.Name == "Mur" or p.Name == "Manoir" or p.Name == "Tour" or p.Name == "Toit") and p.Material == M.WoodPlanks then
					p.Color, p.Material = BRIQUE, M.Brick
				elseif (p.Name == "Manoir" or p.Name == "Tour" or p.Name == "Rive") and p.Material == M.Wood then
					p.Color, p.Material = PIERRE, M.Limestone
				elseif p.Name == "Toit" or p.Material == M.Slate and q.Y > 24 then
					p.Color, p.Material = ARDOISE, M.Slate
				elseif p.Name == "Porche" or p.Name == "Marche" then
					p.Color, p.Material = PIERRE:Lerp(C(60, 58, 56), 0.3), M.Slate
				end
			end
		end
		for _, s in { -1, 1 } do
			local a, b = s > 0 and 4.2 or -62.6, s > 0 and 62.6 or -4.2
			pan("brique", a, b, 0, 13.4, 57.3)
			pan("brique", s > 0 and 22 or -62.6, s > 0 and 62.6 or -22, 14, 25, 57.3)
			pan("brique", s * 69 - 5.4, s * 69 + 5.4, 14.2, 25, 64.06)
			pan("brique", s * 69 - 5.4, s * 69 + 5.4, 25.8, 39.4, 64.06)
			pan("brique", s * 69 - 5.4, s * 69 + 5.4, 5, 13.4, 64.06)
			for _, x in { 30, 42, 54 } do
				fenetre("fen_haute", CFrame.new(s * x, 3.2, 57.42), 3.5, 6.8, s * x == 42)
			end
			for _, x in { 8, 20 } do
				pose("colonne_portique", CFrame.new(s * x, 1, 65), V(1, 0.98, 1))
				borne(2, 12, 2, s * x, 1, 65)
			end
		end
		pan("brique", -4.2, 4.2, 9.6, 13.4, 57.3)
		pan("brique", -21, 21, 14.1, 24.7, 62.86)
		pan("brique", -21, 21, 25.8, 35.3, 62.86)
		bloc(43, 0.9, 9, 0, 13.7, 61.6, PIERRE, M.Limestone)
		pose("fronton", CFrame.new(0, 14.4, 65.2), V(0.92, 0.94, 1))
		pose("rosace", CFrame.new(0, 41.4, 64.4), V(0.56, 0.56, 1))
	else -- 6. Le château : un portail d'ogive sous le donjon, des contreforts, des braseros
		for _, s in { -1, 1 } do
			pan("moellon", s > 0 and 25 or -62.4, s > 0 and 62.4 or -25, 0, 25.2, 57.24)
			for _, x in { 23.6, 36, 48, 60.6 } do
				pose("contrefort", CFrame.new(s * x, 0, 57.3), V(1, 1.02, 0.8))
			end
			borne(3.4, 14, 3.2, s * 6.6, 0, 68.4)
			local feu = CFrame.new(s * 7.4, 0.3, 77.4)
			pose("brasero", feu)
			borne(2.4, 4, 2.4, s * 7.4, 0, 77.4)
			local flamme = bloc(0.7, 0.8, 0.7, s * 7.4, 4.8, 77.4, C(255, 140, 50), M.Neon)
			local feu_ = Instance.new("Fire")
			feu_.Size, feu_.Heat, feu_.Color, feu_.SecondaryColor, feu_.Parent = 4, 7, C(255, 136, 52), C(120, 30, 16), flamme
			flamme.CFrame, flamme.CanCollide, flamme.Name = flamme.CFrame * A(0, 0.7, 0), false, "Flamme"
			table.insert(maison.lampes, { part = flamme, lumiere = o.lumiere(flamme, 30, 1.6, C(255, 140, 64)) })
		end
		pan("moellon", -21.8, 21.8, 26.6, 54.2, 45.06)
		for _, p in d:GetChildren() do
			if p.Name == "Porche" or p.Name == "Marche" and p.Position.Z > 57 then
				p.Color, p.Material = C(84, 84, 92), M.Slate
			end
		end
		for k = 0, 15 do
			pose("creneau", CFrame.new(-60 + k * 8, 25.8, 57.6))
		end
		pose("portail_ogive", CFrame.new(0, 0, 68.6))
		pose("rosace", CFrame.new(0, 42.6, 45.5), V(1.1, 1.1, 1))
	end
end
-- Pose un objet sculpté et la boîte où l'on se cogne. f : largeur, hauteur, profondeur.
local TAILLES = {
	canape = Vector3.new(9.6, 4, 3.8), table_basse = Vector3.new(5, 2.8, 2.8), fauteuil = Vector3.new(4, 4.8, 3.6), gueridon = Vector3.new(2.2, 3.4, 2.2), table_reunion = Vector3.new(6, 3.4, 9), chaise_bois = Vector3.new(2, 4.5, 2),
	bureau = Vector3.new(7, 3.2, 3.5), hub_globe = Vector3.new(2.5, 4, 2.6), hub_telescope = Vector3.new(3, 5.5, 3.7), hub_gramophone = Vector3.new(2, 3, 2), table = Vector3.new(7.8, 3, 4.6), siege = Vector3.new(3.4, 8.6, 3.2),
	tonneau = Vector3.new(3, 3.7, 3.4), candelabre = Vector3.new(3.2, 6.3, 1.4), gisant = Vector3.new(10, 4, 3.7), ratelier = Vector3.new(6.4, 8.7, 1.5), armure = Vector3.new(3.2, 6.9, 2.8), bibliotheque = Vector3.new(6.15, 9.3, 2.3), commode = Vector3.new(3.8, 3.4, 2.6),
	lampe = Vector3.new(1.6, 6.6, 1.6), brasero = Vector3.new(2.6, 4.6, 2.6), banc_eglise = Vector3.new(9.6, 4.4, 2.4), comptoir = Vector3.new(11.6, 4.2, 3.2), poste_bureau = Vector3.new(7.4, 5.3, 3.8), chaise_bureau = Vector3.new(2.2, 4.5, 2.2),
	plante = Vector3.new(1.7, 5, 1.7), livres_pile = Vector3.new(2.4, 1.9, 2), lit = Vector3.new(6.7, 4, 9.9), chevet = Vector3.new(1.9, 3.1, 2), casier = Vector3.new(4.7, 9.6, 3.3), armoire = Vector3.new(5.5, 9.8, 3.8), coffre_fort = Vector3.new(3.2, 3.4, 3.2), sarcophage = Vector3.new(5.4, 3.6, 8.7), pleureuse = Vector3.new(3.4, 7.6, 3.4), buffet = Vector3.new(6, 6.3, 2.4),
	hub_horloge = Vector3.new(2.7, 9, 1.8), ossuaire = Vector3.new(6.05, 9, 2), hub_banniere = Vector3.new(4.4, 9, 0.5), poteau = Vector3.new(2, 10.8, 2), classeur = Vector3.new(3.7, 3.4, 2.2), hub_malle = Vector3.new(5.5, 2.5, 2.5), bouee = Vector3.new(3.5, 3.6, 4.1),
}
local function placer(maison, o, poser, nom, cf, echelle)
	local f = TAILLES[nom]
	local p = poser(nom, cf, echelle, maison.dossier)
	if not p then
		return
	end
	p.CastShadow = f.Y > 3
	if nom ~= "chaise_bois" and nom ~= "chaise_bureau" and nom ~= "hub_banniere" then -- on bouscule les chaises
		local b = o.bloc(maison.dossier, f, Vector3.zero, Color3.fromRGB(60, 50, 44), Enum.Material.Wood, "Boite")
		b.CFrame, b.Transparency, b.CastShadow = cf * CFrame.new(0, f.Y / 2, 0), 1, false
	end
	return p
end
local function degage(cf, f, bas) -- rien de solide dans ce volume, à partir de la cheville (`bas` : au-dessus de la plinthe, pour ce qui s'adosse)
	bas = bas or 0.5
	local a, b = cf.RightVector, cf.LookVector -- la boîte, redressée sur les axes de la maison
	local t = Vector3.new(math.abs(a.X) * f.X + math.abs(b.X) * f.Z, f.Y - bas, math.abs(a.Z) * f.X + math.abs(b.Z) * f.Z)
	for _, p in workspace:GetPartBoundsInBox(CFrame.new(cf.Position + Vector3.new(0, bas + t.Y / 2, 0)), t) do
		if p.CanCollide or p.Name == "Porte" or p:FindFirstChildWhichIsA("ProximityPrompt") then
			return false
		end
	end
	return true
end
-- L'étage : les mêmes pièces composées qu'en bas (un tapis), un seul sujet au milieu, un mur garni. { objet, x, z, angle } depuis le milieu ; murs : { objet, combien }.
LIEUX.ETAGES = {
	manoir = {
		{ -26, -91, { { "canape", -6.5, 0, 90 }, { "canape", 6.5, 0, -90 }, { "table_basse", 0, 0, 90 } }, {} }, -- le petit salon, devant la cheminée
		{ 26, -91, { { "fauteuil", -4.6, 0, 90 }, { "fauteuil", 4.6, 0, -90 }, { "gueridon", 0, 0, 0 } }, { { "commode", 2 }, { "hub_horloge", 1 } } },
		{ 26, -49, { { "table", 0, 0, 90 }, { "chaise_bois", -3.8, -2.2, 90 }, { "chaise_bois", -3.8, 2.2, 90 }, { "chaise_bois", 3.8, -2.2, -90 }, { "chaise_bois", 3.8, 2.2, -90 } }, { { "bibliotheque", 3 }, { "commode", 2 } } },
		{ -26, -7, { { "bureau", 0, 1, 0 }, { "fauteuil", 0, -3.8, 0 }, { "hub_globe", 6, -1.6, 0 }, { "hub_telescope", -6.4, -1.6, 0 } }, { { "bibliotheque", 3 } } },
		{ 26, -7, { { "hub_gramophone", 0, -5, 0 }, { "chaise_bois", -4, 4, 180 }, { "chaise_bois", 0, 4, 180 }, { "chaise_bois", 4, 4, 180 } }, { { "bibliotheque", 2 }, { "hub_horloge", 1 } } }, -- trois chaises, et un gramophone qui les regarde
	},
	chateau = {
		{ -26, -91, { { "siege", -4.6, 1, 180 }, { "siege", 4.6, 1, 180 }, { "candelabre", 0, 1, 180 } }, { { "hub_banniere", 4 } } },
		{ 26, -91, { { "gisant", 0, 0, 0 }, { "candelabre", -7.6, 4, 0 }, { "candelabre", 7.6, 4, 0 }, { "candelabre", -7.6, -4, 180 }, { "candelabre", 7.6, -4, 180 } }, { { "hub_banniere", 4 } } },
		{ 26, -49, { { "table", 0, 0, 90 }, { "chaise_bois", -3.8, -2.2, 90 }, { "chaise_bois", -3.8, 2.2, 90 }, { "chaise_bois", 3.8, -2.2, -90 }, { "chaise_bois", 3.8, 2.2, -90 } }, { { "ossuaire", 3 }, { "hub_banniere", 4 } } },
		{ -26, -7, { { "ratelier", -5, 0, -90 }, { "ratelier", 5, 0, 90 } }, { { "armure", 2 }, { "hub_banniere", 4 } } },
		{ 26, -7, { { "siege", 0, -5, 0 }, { "candelabre", -4.4, -5, 0 }, { "candelabre", 4.4, -5, 0 } }, { { "ossuaire", 3 }, { "hub_banniere", 3 } } },
	},
}
function LIEUX.etages(maison, id, o, poser)
	local V, C, M, d, Y = Vector3.new, Color3.fromRGB, Enum.Material, maison.dossier, 14.2
	-- Les bibelots de l'ancien étage : cheval à bascule, train, cartons, peau de bête, médaillons. Avec la boîte qui arrêtait les joueurs.
	local OTES = { ChevalBascule = true, CubesTrain = true, TapisPeau = true, PlanTravail = true, Meuble = true, Medaillon = true }
	local boites = {}
	for _, p in d:GetChildren() do
		if p.Name == "Boite" and p.Position.Y > 13 then
			table.insert(boites, p)
		end
	end
	for _, m in d:GetChildren() do
		local pos = OTES[m.Name:gsub("_" .. id .. "$", "")] and (m:IsA("Model") and (m:GetAttribute("Repere") or m:GetPivot()).Position or m:IsA("BasePart") and m.Position)
		if pos and pos.Y > 13.9 and pos.Y < 24 and pos.Z < 14 and math.abs(pos.X) < 48 and not m:FindFirstChildWhichIsA("ProximityPrompt", true) then
			for _, b in m:IsA("Model") and boites or {} do
				if ((b.Position - pos) * V(1, 0, 1)).Magnitude < 0.6 then
					b:Destroy()
				end
			end
			m:Destroy()
		end
	end
	if not poser("chaise_bois", CFrame.new(0, -400, 0), nil, nil) or id == "chateau" and maison.plan ~= "colonnes" then
		return -- lots absents, ou tribunes ouvertes sur la nef : elles ont déjà leurs arcs
	end
	local function passe(cf, l) -- aucune porte derrière ni à côté
		for _, p in d:GetChildren() do
			local e = p.Name == "Porte" and cf:PointToObjectSpace(p.Position)
			if e and math.abs(e.Y) < 8 and math.abs(e.X) < l / 2 + 3.8 and math.abs(e.Z) < 5 then
				return false
			end
		end
		return true
	end
	for n, salle in LIEUX.ETAGES[id] do
		local centre = CFrame.new(salle[1], Y, salle[2])
		if n % 2 == 0 then
			task.wait()
		end
		if id == "manoir" then
			poser("tapis", centre * CFrame.new(0, 0.05, 0), V(1.8, 0.6, 2.7), d)
		else
			for k, teinte in { C(132, 98, 44), C(62, 12, 18), C(132, 98, 44), C(84, 16, 22) } do
				local marge = ({ 0, 0.6, 2.2, 2.5 })[k]
				local t = o.bloc(d, V(21.6 - marge * 2, 0.06 + k * 0.02, 21.6 - marge * 2), (centre * CFrame.new(0, 0.05, 0)).Position, teinte, M.Carpet, "TapisDeSalle")
				t.CanCollide, t.CastShadow = false, false
			end
		end
		for _, q in salle[3] do
			local cf = centre * CFrame.new(q[2], 0.08, q[3]) * CFrame.Angles(0, math.rad(q[4]), 0)
			if degage(cf, TAILLES[q[1]]) then
				placer(maison, o, poser, q[1], cf)
			end
		end
		local filtre = RaycastParams.new()
		filtre.RespectCanCollide = true
		for n, q in salle[4] do
			if n > 1 then -- un seul mur garni par chambre
				break
			end
			local f, mieux = TAILLES[q[1]], nil
			for k = 0, 3 do -- le mur qui en accepte le plus, à la file
				local mur = centre * CFrame.Angles(0, k * math.pi / 2, 0) -- l'avant (+Z) vers le milieu
				local file = {}
				for u = -18, 18, 0.75 do
					local r = workspace:Raycast((mur * CFrame.new(u, 6, -8)).Position, -mur.LookVector * -16, filtre)
					local cf = r and mur * CFrame.new(u, 0, -8 - r.Distance + f.Z / 2 + 0.45)
					local dernier = file[#file]
					if cf and r.Distance > 6 and #file < q[2] and (not dernier or u - dernier[2] >= f.X + (q[1] == "hub_banniere" and 2.2 or 0.05)) and passe(cf, f.X) and degage(cf, V(f.X + 1.6 * (dernier and 0 or 1), f.Y, f.Z), 1.4) and degage(cf * CFrame.new(0, 0, f.Z / 2 + 1.8), V(f.X, 5, 3), 1.4) then
						table.insert(file, { cf, u })
					end
				end
				if #file > 0 and (not mieux or #file > #mieux) then
					mieux = file
				end
			end
			for _, x in mieux or {} do
				placer(maison, o, poser, q[1], x[1] * CFrame.new(0, q[1] == "hub_banniere" and 1.2 or 0, 0))
			end
		end
	end
end
-- Les deux annexes des Backrooms : la serre et le garage du manoir n'ont rien à y faire. Des murs nus, et un seul sujet chacune.
LIEUX.ANNEXES = { -- mur, sol, plafond ; ouest, est : { objet, x, z, angle } depuis le milieu de l'annexe
	dedale = { { rgb = { 146, 133, 92 }, m = "Concrete" }, { rgb = { 88, 76, 52 }, m = "Carpet" }, { rgb = { 104, 101, 88 }, m = "Plaster" }, { { "fauteuil", -7, -10, 90 }, { "fauteuil", -7, -4, 90 }, { "fauteuil", -7, 2, 90 }, { "fauteuil", -7, 8, 90 } }, { { "table_reunion", 1, 0, 0 }, { "chaise_bois", 1, 6.6, 180 } } }, -- une salle d'attente ; une réunion pour un seul
	bassins = { { rgb = { 126, 137, 132 }, m = "CeramicTiles" }, { rgb = { 112, 121, 116 }, m = "CeramicTiles" }, { rgb = { 84, 94, 91 }, m = "Plaster" }, { { "bouee", 0, 0, 30 } }, { { "canape", 2, 8, 0 } } },
	nef = { { rgb = { 92, 92, 98 }, m = "Brick" }, { rgb = { 66, 66, 72 }, m = "Slate" }, { rgb = { 40, 34, 32 }, m = "WoodPlanks" }, { { "ratelier", -7, -6, 90 }, { "ratelier", -7, 4, 90 } }, { { "tonneau", 6, -4, 0 }, { "tonneau", 6, 1, 0 }, { "tonneau", 6, 6, 0 } } }, -- une salle d'armes, un cellier : ni serre ni pick-up au château
	hotel = { { rgb = { 142, 128, 100 }, m = "Plaster" }, { rgb = { 62, 20, 23 }, m = "Carpet" }, { rgb = { 92, 84, 70 }, m = "Plaster" }, { { "canape", -6.6, 0, 90 }, { "table_basse", -1, 0, 90 } }, { { "hub_malle", 5, -6, -90 }, { "hub_malle", 5, 0, -90 }, { "hub_malle", 5, 6, -90 } } },
}
function LIEUX.annexes(maison, o, poser)
	local V, M, d, A = Vector3.new, Enum.Material, maison.dossier, LIEUX.ANNEXES[maison.lieu == "chateau" and "nef" or maison.plan]
	if not A then
		return
	end
	local lampe = {}
	for _, l in maison.lampes do
		lampe[l.part] = l
	end
	local function peindre(p, h)
		p.Color, p.Material, p.Transparency, p.Reflectance = Color3.fromRGB(table.unpack(h.rgb)), M[h.m], 0, 0
		for _, t in p:GetChildren() do
			if t:IsA("Texture") then
				t:Destroy()
			end
		end
	end
	local HABITS = { MurSerre = 1, MurGarage = 1, SolSerre = 2, SolGarage = 2, PlafondGarage = 3 }
	for _, p in d:GetChildren() do
		local q = p:IsA("BasePart") and p.Position or p:IsA("Model") and p:GetPivot().Position
		local montant = p:IsA("BasePart") and p.Material == M.Metal and math.abs(p.Size.Y - 10.6) < 0.1 -- la serre avait des poteaux verts jusque contre la maison
		if not q or math.abs(q.X) < (montant and 60 or 64.4) or math.abs(q.X) > 85 or q.Z > -69.5 or q.Z < -113.4 or q.Y < 0 or q.Y > 22 or p.Name == "Niveau" or p.Name == "Butin" or p.Name == "Armoire" then
			continue
		end
		local garde = false
		for _, a in maison.armoires do
			garde = garde or p.Name == "Sculpte" and ((a.Position - q) * V(1, 0, 1)).Magnitude < 2.4
		end
		if HABITS[p.Name] and p:IsA("BasePart") then
			if p.Name == "MurSerre" then -- le muret sous les vitres devient un mur
				p.Size = V(p.Size.X, 12, p.Size.Z)
				p.Position = V(q.X, 7, q.Z)
			end
			peindre(p, A[HABITS[p.Name]])
		elseif lampe[p] then -- un tube au plafond
			p.Size, p.Color, p.Material = V(3, 0.25, 6), Color3.fromRGB(255, 246, 214), M.Neon
			p.CFrame = CFrame.new(q.X, 12, q.Z)
			lampe[p].teinte, lampe[p].lumiere.Color = p.Color, p.Color
		elseif not garde then
			p:Destroy()
		end
	end
	for k, s in { -1, 1 } do
		local milieu = CFrame.new(s * 74, 1, -91)
		peindre(o.bloc(d, V(21, 0.4, 41), (milieu * CFrame.new(0, 11.6, 0)).Position, Color3.new(), M.Plaster, "Niveau"), A[3])
		for _, q in A[3 + k] do
			local cf = milieu * CFrame.new(q[2], 0, q[3]) * CFrame.Angles(0, math.rad(q[4]), 0)
			if degage(cf, TAILLES[q[1]]) then
				placer(maison, o, poser, q[1], cf)
			end
		end
	end
end
function LIEUX.backrooms(maison, piece, est, o, rng) -- le même papier peint partout, une moquette humide, des néons ; plus une seule fenêtre
	local C, V, M = Color3.fromRGB, Vector3.new, Enum.Material
	local PAPIER, MOQUETTE, DALLE, NEON = C(194, 172, 112), C(102, 86, 58), C(152, 144, 118), C(255, 242, 202)
	local ENLEVES = { Tableau = true, Rideau = true, Garniture = true, Volet = true, Moulure = true, Lambris = true, Medaillon = true, Poutre = true, Planche = true, Tringle = true }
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
	-- Contre les murs : quelques piliers sans raison, et rien d'autre. Le vide est le décor (demande du créateur, version 80).
	local gene, compte = LIEUX.passages(d), 0
	for k, m in table.clone(maison.murs) do
		for _, x in typeof(m[4]) == "number" and k % 4 == 1 and compte < 7 and { 8, -8, 5, -5 } or {} do
			local pied = m[1] + m[2] * 1.6 + (m[3] and V(x, 0, 0) or V(0, 0, x))
			if not gene(pied) and maison.libre(pied + V(0, 5, 0), m[3] and V(3, 8, 1.4) or V(1.4, 8, 3)) then
				compte += 1
				local cf = CFrame.lookAlong(pied, m[2])
				local pilier = piece(V(2.6, 12.4, 1.8), cf * CFrame.new(0, 6.4, 0), PAPIER, M.SmoothPlastic, "Pilier")
				pilier.CanCollide = true
				for _, f in { Enum.NormalId.Front, Enum.NormalId.Left, Enum.NormalId.Right } do
					LIEUX.motif(pilier, f, "papier", PAPIER, 6, 6, 0)
				end
				piece(V(2.9, 1.2, 2.1), cf * CFrame.new(0, 0.8, 0), C(146, 130, 90), M.Wood, "Pilier")
				break
			end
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
		p = p and require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).petit(p) -- la rue, elle, est déjà étirée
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
	end
	mur(131.2, 1, 0, -84.4) -- le fond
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
	-- La sortie : ambre sur brun, la seule couleur du coin.
	local sortie = o.panneau(maison.dossier, Vector3.new(9, 3, 0.4), Vector3.new(0, 11, -83.6), C(74, 58, 28), "SORTIE", 120)
	sortie.TextColor3 = C(255, 236, 200)
	local boitier = sortie.Parent.Parent
	boitier.Name = "Niveau"
	o.lumiere(boitier, 26, 1.4, C(196, 154, 69))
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

	---------------------------------------------------------------- Ce qu'on ramasse : des billets, une cassette, un portefeuille, une montre, un coffret. Posés, immobiles, sans lueur ; E pour les prendre.

	local OR, OR_SOMBRE = rgb(255, 196, 74), rgb(176, 112, 28)
	local function hauteurSol(p)
		return p.Y > 13 and o.BALCON or p.Y < -1 and o.CAVE or CONFIG.petit(p).Z < -57 and 0 or 1
	end
	local SECOURS = { billets = { V(1.4, 0.4, 0.7), rgb(96, 110, 84) }, cassette = { V(1.7, 0.26, 0.96), rgb(22, 22, 25) }, portefeuille = { V(1.3, 0.3, 0.95), rgb(74, 44, 28) }, montre = { V(0.9, 0.24, 2.4), rgb(120, 120, 126) }, coffret = { V(1.7, 1, 1.15), rgb(80, 38, 26) } } -- si le lot n'a pas chargé
	-- `cf` : le dessous de l'objet. `prendre` : ce qui arrive quand un voleur appuie sur E.
	local function creerTrouvaille(m, genre, valeur, cf, prendre)
		local f = CONFIG.Trouvailles[genre]
		local ici = P.lieu == "chateau" and f.chateau -- pas de billets neufs dans un donjon
		local objet = P.plans and P.plans.poser and P.plans.poser(ici and ici[1] or genre, cf, nil, m.maison.dossier)
		if not objet then
			local t = SECOURS[genre]
			objet = o.creerPart({ Size = t[1], CFrame = cf * CFrame.new(0, t[1].Y / 2, 0), Color = t[2], Material = M.SmoothPlastic, CanCollide = false, CanQuery = false, CanTouch = false }, m.maison.dossier)
		end
		objet.Name = "Butin"
		objet:SetAttribute("Valeur", valeur)
		local eclat = Instance.new("ParticleEmitter") -- un reflet, pas une lueur : le client en tire un de temps en temps, tout près seulement
		eclat.Name, eclat.Texture, eclat.Color, eclat.LightEmission = "Reflet", "rbxasset://textures/particles/sparkles_main.dds", ColorSequence.new(rgb(196, 200, 206)), 0.6
		eclat.Rate, eclat.Lifetime, eclat.Speed = 0, NumberRange.new(0.35, 0.5), NumberRange.new(0)
		eclat.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.3), NumberSequenceKeypoint.new(1, 0) })
		eclat.Parent = objet
		local e = Instance.new("ProximityPrompt")
		e.ActionText, e.HoldDuration, e.MaxActivationDistance, e.RequiresLineOfSight, e.Parent = ici and ici[2] or f.nom, CONFIG.Pieces.geste, CONFIG.Pieces.portee, false, objet
		o.brancher(e, prendre)
		objet:AddTag("Butin") -- le client la retrouve sans parcourir les milliers de pièces de la maison
		return objet
	end
	local function empocher(joueur, m, q)
		local e, k = etat[joueur], table.find(m.butins, q)
		if not k or not q.objet or m.finie or m.intrus[joueur] ~= "actif" or e.cache then
			return
		end
		table.remove(m.butins, k)
		for _, x in q.objet:GetChildren() do
			o.actions[x] = nil
		end
		q.objet:Destroy()
		q.objet = nil
		e.poche += q.v
		m.argent += q.v
		joueur:SetAttribute("Poche", e.poche)
		tableau:SetAttribute("Argent", m.argent)
		e.ramasse += 1
		if q.v >= CONFIG.Pieces.grosse then
			o.quete(joueur, "gros", 1)
		end
		local f = CONFIG.Trouvailles[q.genre]
		o.effetClient:FireClient(joueur, "piece", q.v, P.lieu == "chateau" and f.chateau and f.chateau[2] or f.nom)
	end
	-- `p` : le sol où se tenir pour le prendre (les bots y vont) ; `cf` : là où il est posé, par terre ou sur un meuble.
	local function poserTrouvaille(m, genre, p, cf, valeur, faux)
		local q = { p = p, v = valeur or CONFIG.Trouvailles[genre].valeur, genre = genre, faux = faux }
		q.objet = creerTrouvaille(m, genre, q.v, cf, function(joueur)
			empocher(joueur, m, q)
		end)
		table.insert(m.butins, q)
		return q
	end
	-- Un tiroir s'ouvre : la vraie façade du meuble glisse de « fermé » à « ouvert », et la liasse, soudée au fond, vient avec elle. À prendre avec E.
	local GLISSE = TweenInfo.new(0.42, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	function P.tirer(joueur, tiroir, genre)
		local m, h, c = o.manche(), racine(joueur), tiroir.boite
		if not (m and h) then
			return
		end
		local vrai, q
		if P.plans and P.plans.tirette then
			vrai, q = P.plans.tirette(c)
		end
		local ouvert, ici, creux, trou, fixe -- où il finit ; où est la liasse, tiroir fermé ; la taille et la place du noir qu'il découvre
		if vrai then
			local base, ou, t = q[3].CFrame * q[4], q[1][1] * q[2], q[1][2] * q[2]
			vrai.CFrame = base * q[5]
			if q[1][3] == true then -- un couvercle : il se lève sur ses charnières, au dos
				fixe, ouvert = true, base * CFrame.new(ou) * CFrame.Angles(math.rad(-64), 0, 0) * CFrame.new(-ou) * q[5]
				creux, trou = V(t.X - 0.5, 0.06, t.Z - 0.4), base * CFrame.new(ou + V(0, 0.02, t.Z / 2))
				ici = trou * CFrame.new(0, 0.04, -0.1)
			else
				local course = math.min(t.Z * 0.75, 1.5)
				ouvert = base * CFrame.new(0, 0, course) * q[5]
				creux, trou = V(t.X - 0.12, t.Y - 0.12, 0.04), base * CFrame.new(ou.X, q[1][3] * q[2].Y, ou.Z - 0.02)
				ici = base * CFrame.new(ou + V(0, 0.02, -course * 0.5))
			end
		elseif tiroir.nom == "Caisse" then -- son couvercle, une planche de la caisse elle-même, glisse de côté
			local t = c.Size
			vrai = c:Clone()
			for _, x in vrai:GetChildren() do
				if not x:IsA("Texture") then
					x:Destroy()
				end
			end
			vrai.Name, vrai.Size, vrai.CFrame, vrai.Anchored, vrai.CanCollide, vrai.CanQuery, vrai.CanTouch = "Tirette", V(t.X, 0.16, t.Z), c.CFrame * CFrame.new(0, t.Y / 2 + 0.08, 0), true, false, false, false
			vrai.Parent = m.maison.dossier
			fixe, ouvert = true, c.CFrame * CFrame.new(-t.X * 0.62, t.Y / 2 + 0.02, 0) * CFrame.Angles(0, 0, math.rad(20))
			creux, trou = V(t.X - 0.3, 0.05, t.Z - 0.3), c.CFrame * CFrame.new(0, t.Y / 2 + 0.01, 0)
			ici = trou * CFrame.new(0.15, 0.03, 0)
		else -- pas de tiroir à lui (coffre-fort, meuble resté en cubes) : on en taille un à sa mesure, dans sa couleur et sa matière
			local t, modele, loin = c.Size, nil, 0
			for _, x in workspace:GetPartBoundsInBox(c.CFrame, t) do
				local d = x.Size.Magnitude
				if x ~= c and x.Transparency < 0.5 and d > loin and d < t.Magnitude * 1.4 and (x.Position - c.Position).Magnitude < 2 then
					modele, loin = x, d
				end
			end
			local uni = modele and not (modele:IsA("MeshPart") and modele.TextureID ~= "")
			local teinte, matiere = uni and modele.Color or tiroir.nom == "Coffre-fort" and rgb(52, 62, 59) or P.lieu == "backrooms" and rgb(98, 99, 100) or rgb(54, 38, 29), uni and modele.Material or (tiroir.nom == "Coffre-fort" or P.lieu == "backrooms") and M.Metal or M.Wood
			local l, haut, long = t.X * 0.72, math.clamp(t.Y * 0.24, 0.5, 0.9), math.min(t.Z * 0.8, 2)
			local face = c.CFrame * CFrame.new(0, t.Y * 0.14, t.Z / 2)
			local function planche(taille, ou, couleur, metal)
				local p = o.creerPart({ Name = "Tirette", Size = taille, CFrame = face * CFrame.new(ou), Color = couleur or teinte, Material = metal and M.Metal or matiere, CanCollide = false, CanQuery = false, CanTouch = false }, m.maison.dossier)
				if vrai then
					local w = Instance.new("WeldConstraint")
					w.Part0, w.Part1, w.Parent = vrai, p, p
					p.Anchored, p.Massless = false, true
				end
				return p
			end
			vrai = planche(V(l, haut, 0.12), V(0, 0, 0.02))
			for _, x in uni and modele:GetChildren() or {} do
				if x:IsA("Texture") or x:IsA("SurfaceAppearance") then
					x:Clone().Parent = vrai
				end
			end
			planche(V(l - 0.2, 0.06, long), V(0, -haut / 2 + 0.08, -long / 2))
			planche(V(0.06, haut * 0.7, long), V(-l / 2 + 0.12, -haut * 0.1, -long / 2))
			planche(V(0.06, haut * 0.7, long), V(l / 2 - 0.12, -haut * 0.1, -long / 2))
			planche(V(l * 0.3, 0.09, 0.12), V(0, 0.05, 0.12), rgb(118, 96, 60), true)
			local course = long * 0.72
			ouvert = face * CFrame.new(0, 0, 0.02 + course)
			creux, trou, ici = V(l - 0.1, haut - 0.1, 0.05), face, face * CFrame.new(0, -haut / 2 + 0.12, -course * 0.5)
		end
		o.creerPart({ Name = "Tirette", Size = creux, CFrame = trou, Color = rgb(10, 9, 9), Material = M.SmoothPlastic, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false }, m.maison.dossier)
		if genre then
			local v = CONFIG.Trouvailles[genre].valeur
			local b = poserTrouvaille(m, genre, h.Position - V(0, 3, 0), ici, v * (v >= CONFIG.Pieces.grosse and m.contrat.prix or 1)).objet
			local t = { b.Size.X, b.Size.Y, b.Size.Z } -- elle tient entière dans le tiroir : un peu réduite s'il est étroit
			table.sort(t)
			local k = fixe and 1 or math.min(1, (creux.X - 0.3) / t[3], ((ouvert.Position - vrai.Position).Magnitude - 0.2) / t[2])
			b.Size, b.CFrame = b.Size * k, b.CFrame - V(0, t[1] * (1 - k) / 2, 0)
			if not fixe then -- soudée au tiroir : elle ne flotte pas et ne traverse rien
				local w = Instance.new("WeldConstraint")
				w.Part0, w.Part1, w.Parent = vrai, b, b
				b.Anchored, b.Massless = false, true
			end
			local e = b:FindFirstChildOfClass("ProximityPrompt")
			e.Enabled = false
			task.delay(0.42, function()
				if e.Parent then
					e.Enabled = true
				end
			end)
		end
		game:GetService("TweenService"):Create(vrai, GLISSE, { CFrame = ouvert }):Play()
	end
	-- Des places où un corps tient debout, par rangs de cinq au plus, autour de chaque repère.
	local function semis(m, lieux, rng, assez)
		local places, total = {}, 0
		lieux = table.clone(lieux)
		rng:Shuffle(lieux)
		for _, ici in lieux do
			if total > assez then
				break
			end
			local sol = hauteurSol(ici)
			if sol > 13 and P.lieu == "backrooms" then -- rien au-dessus de leur plafond
				continue
			end
			for _, axe in rng:NextNumber() < 0.5 and { V(1, 0, 0), V(0, 0, 1) } or { V(0, 0, 1), V(1, 0, 0) } do
				local rang = {}
				local function passe(k) -- un sol, et la place d'un corps
					local p = V(ici.X, sol, ici.Z) + axe * k * 3.6
					local porte = sol < 1 and sol > -1 -- dehors, c'est le terrain
					for _, x in workspace:GetPartBoundsInBox(CFrame.new(p - V(0, 0.4, 0)), V(1, 0.6, 1)) do
						porte = porte or x.CanCollide
					end
					return porte and m.maison.libre(p + V(0, 2.4, 0), V(2.6, 3, 2.6)) and p
				end
				for _, sens in { 1, -1 } do -- du repère vers les bouts : il s'arrête au premier mur, il ne le traverse pas
					for k = sens == 1 and 0 or 1, 2 do
						local p = (k == 0 or passe((k - 0.5) * sens)) and passe(k * sens)
						if not p then
							break
						end
						table.insert(rang, p)
					end
				end
				if #rang > 2 then
					table.insert(places, rang)
					total += #rang
					break
				end
			end
		end
		return places
	end
	-- Où poser : sur un meuble (les points « Dessus » de Salon.luau), ou par terre, contre un mur. Rend { p, cf, haut }.
	local function rangements(m, rng)
		local l, filtre = {}, CONFIG.rayon()
		filtre.RespectCanCollide = true
		for _, a in m.maison.dossier:GetDescendants() do
			if a.Name == "Dessus" and a:IsA("Attachment") then
				local w = a.Parent.CFrame * a.Position
				local sol, mieux, loin = hauteurSol(w), nil, 8
				if w.Y - sol > 0.8 and w.Y - sol < 4.6 then
					for _, rang in m.places do
						for _, p in rang do
							local d = math.abs(p.Y - sol) < 0.1 and ((p - w) * V(1, 0, 1)).Magnitude or 99
							if d < loin then
								mieux, loin = p, d
							end
						end
					end
				end
				local vers = mieux and w + V(0, 0.6, 0) - (mieux + V(0, 4.4, 0))
				local mur = vers and workspace:Raycast(mieux + V(0, 4.4, 0), vers, filtre)
				if vers and not (mur and mur.Distance < vers.Magnitude - 2.4) then -- pas de l'autre côté d'une cloison
					local face = a.Parent.CFrame.LookVector
					table.insert(l, { p = mieux, cf = CFrame.new(w) * CFrame.Angles(0, math.atan2(-face.X, -face.Z) + math.rad(rng:NextNumber(-24, 24)), 0), haut = true, porte = a.Parent })
				end
			end
		end
		for k = 0, #m.places * 2 - 1 do -- les deux bouts de chaque rang
			local rang = m.places[k // 2 + 1]
			local p, mieux, loin = rang[k % 2 == 0 and 1 or #rang], nil, 11
			for _, d in { V(1, 0, 0), V(-1, 0, 0), V(0, 0, 1), V(0, 0, -1) } do
				local r = workspace:Raycast(p + V(0, 0.7, 0), d * 11, filtre)
				if r and r.Distance < loin and r.Instance.Name ~= "Porte" then
					mieux, loin = d, r.Distance
				end
			end
			local ici = mieux and p + mieux * math.max(loin - 1.5, 0) or p
			table.insert(l, { p = p + (ici - p) * math.max(0, 1 - 2.5 / math.max((ici - p).Magnitude, 0.01)), cf = CFrame.new(ici) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0) })
		end
		-- Ce qui est déjà là : un tapis le soulève, un vase ou un couvert le chasse.
		for _, x in m.maison.dossier:GetDescendants() do
			if x:IsA("BasePart") and (x.Transparency < 1 or x.CanCollide) then
				local ou, r, demi, cadre = x.Position, x.Size.Magnitude / 2 + 0.9, x.Size / 2, nil
				for _, q in l do
					local w = q.cf.Position
					if x ~= q.porte and not q.pris and (w - ou).Magnitude < r then
						cadre = cadre or x.CFrame
						local d, u = cadre:PointToObjectSpace(w), cadre.UpVector
						local dessus = ou.Y + math.abs(cadre.RightVector.Y) * demi.X + math.abs(u.Y) * demi.Y + math.abs(cadre.LookVector.Y) * demi.Z - w.Y
						if math.abs(d.X) < demi.X + 0.7 and math.abs(d.Y) < demi.Y + 0.7 and math.abs(d.Z) < demi.Z + 0.7 and dessus > 0.01 then
							local dessous = 2 * (ou.Y - w.Y) - dessus
							if dessus < 0.4 then
								q.leve = math.max(q.leve or 0, dessus)
							elseif dessous < 1 and not (q.haut and x.Transparency == 1) then -- la boîte d'un meuble sculpté n'est pas un obstacle
								q.pris = true
							end
						end
					end
				end
			end
		end
		return l
	end
	local function ramasser(copain, h, m) -- les copains de l'ordinateur : ils se penchent en passant. Un joueur appuie sur E
		for k = #m.butins, 1, -1 do
			local q = m.butins[k]
			if m.vises[q] == copain and ((h.Position - q.p) * V(1, 0, 1)).Magnitude < 3.6 and math.abs(h.Position.Y - q.p.Y - 3) < 4 then
				m.vises[q] = nil
				empocher(copain, m, q)
			end
		end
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
	-- `lieux` : les repères de la maison. Montres et coffrets sont plutôt près de l'endroit d'où part le chasseur (`lit`).
	function P.semer(lieux, n, rng, lit)
		local m, l = o.manche(), {}
		m.butins, m.vises, m.argent = {}, {}, 0
		m.contrat, m.debut = P.contrat, os.clock()
		tableau:SetAttribute("Argent", 0)
		m.places = semis(m, lieux, rng, 165)
		n = math.max(math.round(n * (m.contrat.part or 1)), 6)
		local caches = math.min(math.round(n * CONFIG.Caches), math.floor(#m.maison.tiroirs * 0.7))
		local genres, cumul = {}, 0 -- combien de chaque : des parts fixes, pas un tirage
		for _, genre in { "coffret", "montre", "portefeuille", "billets", "cassette" } do
			cumul += CONFIG.Trouvailles[genre].part * n
			while #genres < math.round(cumul) and #genres < n do
				table.insert(genres, genre)
			end
		end
		m.caches = {} -- ce qui dort dans les tiroirs : jamais les coffrets, qu'on voit de loin
		for k = #genres, 1, -1 do
			if #m.caches < caches and genres[k] ~= "coffret" and (k % 2 == 0 or k <= caches - #m.caches + 1) then
				table.insert(m.caches, table.remove(genres, k))
			end
		end
		rng:Shuffle(m.caches)
		n = #genres
		local possibles = rangements(m, rng)
		rng:Shuffle(possibles)
		-- Les armes d'abord, sinon le butin prend tous les meubles : jamais par terre, ni dans un couloir, ni près d'une autre arme.
		local armes, meuble = {}, false
		for _, q in possibles do
			meuble = meuble or q.haut
		end
		for ecart = 60, 12, -16 do
			for _, q in possibles do
				local w = q.cf.Position
				local bon = #armes < #(CONFIG.Armes[P.lieu] or CONFIG.Armes.manoir) and not q.pris and (q.haut or not meuble) and w.Y > 0 and math.abs(CONFIG.petit(w).X) >= CONFIG.TailleCase / 2
				for _, a in bon and armes or {} do
					bon = bon and (a.Position - w).Magnitude > ecart
				end
				if bon then
					q.pris = true
					table.insert(armes, q.cf * CFrame.new(0, (q.leve or 0) + 0.18, 0) * CFrame.Angles(0, 0, math.pi / 2)) -- couchée
				end
			end
		end
		m.rateliers = armes
		for passage = 1, 3 do -- sur les meubles, loin les uns des autres, puis plus serrés ; par terre seulement si les meubles sculptés n'ont pas chargé
			for _, q in possibles do
				local bon = #l < n and not q.pris and (q.haut or passage == 3 and (#l == 0 or not l[1].haut))
				for _, x in bon and l or {} do
					bon = bon and (x.cf.Position - q.cf.Position).Magnitude > (passage == 1 and 12 or passage == 2 and 5 or 14)
				end
				if bon then
					q.pris = true
					table.insert(l, q)
				end
			end
		end
		table.sort(l, function(a, b)
			return (a.p - lit).Magnitude < (b.p - lit).Magnitude
		end)
		local riches = 0 -- les précieux d'abord : la liste en a gardé l'ordre
		for _, g in genres do
			riches += (g == "coffret" or g == "montre") and 1 or 0
		end
		riches = math.min(riches, #l)
		for k = 1, riches do -- un sur deux tout près de lui, les autres au hasard : ils passent en tête de liste
			local autre = k % 2 == 1 and k or rng:NextInteger(k, #l)
			l[k], l[autre] = l[autre], l[k]
		end
		local reste = {}
		table.move(genres, riches + 1, #genres, 1, reste)
		rng:Shuffle(reste)
		table.move(reste, 1, #reste, riches + 1, genres)
		for k, q in l do
			local f = CONFIG.Trouvailles[genres[k]]
			poserTrouvaille(m, genres[k], q.p, q.cf + V(0, q.leve or 0, 0), f.valeur * (f.valeur >= CONFIG.Pieces.grosse and m.contrat.prix or 1))
		end
		P.flacons(m, possibles, rng)
		if P.plans and P.plans.nocturne then
			P.plans.nocturne(m, lieux, P, o)
		end
	end

	---------------------------------------------------------------- Les armes : où elles attendent, et ce qu'elles font

	-- Un coup, au centre de l'écran. `vers` : le regard. Le serveur seul dit si le chasseur est touché : portée, écart au viseur, aucun mur.
	local function lacher(joueur, nom) -- l'arme a servi : elle reste en main le temps du geste
		task.delay(0.4, function()
			if joueur:GetAttribute("Projectile") == nom then
				joueur:SetAttribute("Projectile", nil)
			end
		end)
	end
	-- Un copain prend un coup : au sol, des étoiles, puis debout, et tranquille un moment. Il ne perd ni vie ni butin.
	function P.assommer(joueur, vers)
		local e, t, K = etat[joueur], os.clock(), CONFIG.KO
		local h = racine(joueur)
		if not h or t < (e.koRepit or 0) or t < (e.invulnerable or 0) then
			return false
		end
		e.koRepit, e.entrave, e.v = t + K.copain + K.repit, t + K.copain, nil
		joueur:SetAttribute("KO", workspace:GetServerTimeNow() + K.copain)
		P.pose(joueur, "ko" .. math.floor(K.copain * 10 + 0.5))
		o.effetClient:FireAllClients("ko", joueur.Character, K.copain)
		return true
	end
	function P.degainer(joueur, h, vers, nom)
		local m, r, e = o.manche(), CONFIG.Arme[nom], etat[joueur]
		if os.clock() < (e.arme or 0) then
			return
		end
		e.arme = os.clock() + (nom == "Poing" and CONFIG.KO.recharge or 0.9)
		local oeil, cible = h.Position + V(0, 1.6, 0), m.proprio and racine(m.proprio)
		local filtre = CONFIG.rayon()
		filtre.RespectCanCollide = true
		filtre.FilterDescendantsInstances = { joueur.Character, cible and cible.Parent }
		local mur = workspace:Raycast(oeil, vers * r.portee, filtre)
		local bout, touche, copain, pres = mur and mur.Position or oeil + vers * r.portee, false, nil, r.portee
		local function essayer(h2, haut) -- vrai s'il est devant, à portée, sans mur, et plus près que le précédent
			local d = h2.Position + V(0, haut, 0) - oeil
			local loin = d:Dot(vers)
			local ecart = d - vers * loin
			ecart = V(ecart.X, math.max(math.abs(ecart.Y) - 2.5, 0), ecart.Z).Magnitude -- viser la jambe ou le cou, c'est pareil
			if loin > -1 and loin < pres and ecart < r.large and not workspace:Raycast(oeil, d, filtre) then
				pres, bout = loin, h2.Position + V(0, 1.5, 0)
				return true
			end
			return false
		end
		touche = cible ~= nil and os.clock() > m.reveil and essayer(cible, 1)
		for j, s in r.ami and m.intrus or {} do
			local hj = j ~= joueur and s == "actif" and not etat[j].cache and racine(j)
			if hj and essayer(hj, 0) then
				copain, touche = j, false
			end
		end
		if copain then
			o.effetClient:FireAllClients("arme", nom, (CFrame.lookAlong(oeil, vers) * CFrame.new(0.55, -0.45, -1.8)).Position, bout, racine(copain), joueur, 0.3)
			P.assommer(copain, vers)
			o.bruit(joueur, r.bruit)
			if nom ~= "Poing" then
				lacher(joueur, nom)
			end
			return
		elseif nom == "Poing" and touche then -- à mains nues, on ne le fait tomber qu'une fois de temps en temps : sinon, plus de chasseur
			touche = os.clock() > (m.poingA or 0) and os.clock() > m.repit and e.endurance >= CONFIG.KO.souffle
			if touche then
				m.poingA, e.endurance = os.clock() + CONFIG.KO.encore, e.endurance - CONFIG.KO.souffle
			end
		end
		o.effetClient:FireAllClients("arme", nom, (CFrame.lookAlong(oeil, vers) * CFrame.new(0.55, -0.45, -1.8)).Position, bout, touche and cible or nil, joueur, r.duree) -- lueurs, fumée et bruits : chez chacun (Hud)
		if nom ~= "Poing" and (nom ~= "Batte" or touche) then
			lacher(joueur, nom)
		end
		if touche then
			o.sonner(m.proprio, cible, r)
			o.gagner(joueur, CONFIG.Gains.Objet, "lancer")
			o.effetClient:FireClient(joueur, "frappe", true)
		else
			o.bruit(joueur, r.bruit)
		end
	end

	---------------------------------------------------------------- Les flacons, et les surprises de la partie

	local function invite(objet, action, nom, geste, faire)
		local e = Instance.new("ProximityPrompt")
		e.ActionText, e.ObjectText, e.HoldDuration, e.MaxActivationDistance, e.RequiresLineOfSight, e.Parent = action, nom, geste, CONFIG.Pieces.portee, false, objet
		o.brancher(e, faire)
	end
	local function piece(m, forme, taille, cf, couleur, matiere, voile)
		return o.creerPart({ Name = "Surprise", Shape = forme, Size = taille, CFrame = cf, Color = couleur, Material = matiere, Transparency = voile or 0, CanCollide = false, CanQuery = false, CanTouch = false }, m.maison.dossier)
	end
	-- Une place libre, sur un meuble de préférence, loin de tout ce que `eviter` contient.
	local function place(l, eviter, ecart)
		for passage = 1, 2 do
			for _, q in l do
				local bon = not q.pris and (q.haut or passage == 2)
				for _, p in bon and eviter or {} do
					bon = bon and (p - q.cf.Position).Magnitude > ecart
				end
				if bon then
					q.pris = true
					return q
				end
			end
		end
		return nil
	end
	function P.flacons(m, possibles, rng)
		m.restes = possibles
		local sortes, poses = table.clone(CONFIG.Flacons), {}
		sortes.nombre = nil
		rng:Shuffle(sortes)
		for k = 1, CONFIG.Flacons.nombre do
			local f, q = sortes[(k - 1) % #sortes + 1], place(possibles, poses, 34)
			if not q then
				break
			end
			table.insert(poses, q.cf.Position)
			local ici = q.cf + V(0, q.leve or 0, 0)
			local verre = piece(m, Cy, V(0.9, 0.62, 0.62), ici * CFrame.new(0, 0.45, 0) * DEBOUT, rgb(176, 190, 186), M.Glass, 0.55)
			local reste = {
				piece(m, Cy, V(0.62, 0.5, 0.5), ici * CFrame.new(0, 0.35, 0) * DEBOUT, f.couleur, M.SmoothPlastic, 0.05),
				piece(m, Cy, V(0.36, 0.3, 0.3), ici * CFrame.new(0, 1.05, 0) * DEBOUT, rgb(176, 190, 186), M.Glass, 0.45),
				piece(m, Cy, V(0.26, 0.34, 0.34), ici * CFrame.new(0, 1.3, 0) * DEBOUT, rgb(92, 62, 38), M.Wood),
				piece(m, Bo, V(0.72, 0.36, 0.72), ici * CFrame.new(0, 0.2, 0), rgb(44, 42, 40), M.Metal),
			}
			verre.Name = "Flacon"
			invite(verre, "Boire", f.nom, 0.3, function(joueur)
				local e = etat[joueur]
				if not e or m.finie or m.intrus[joueur] ~= "actif" or e.cache or not verre.Parent then
					return
				end
				o.jouerSon(9114172114, verre.Position, 0.8)
				verre:Destroy()
				for _, x in reste do
					x:Destroy()
				end
				e.flacon = { f, os.clock() + f.duree }
				if f.id == "souffle" then
					e.endurance = 100
				end
				o.effetClient:FireClient(joueur, "flacon", f.id)
			end)
		end
	end
	function P.effet(joueur, id) -- ce qu'il a bu agit-il encore ?
		local q = etat[joueur] and etat[joueur].flacon
		return q and q[1].id == id and os.clock() < q[2] and q[1] or nil
	end

	local SURPRISES = {}
	function SURPRISES.telephone(m, r)
		local eux, hp = {}, m.proprio and racine(m.proprio)
		for j, s in m.intrus do
			local h = s == "actif" and racine(j)
			if h then
				table.insert(eux, h.Position)
			end
		end
		if hp then
			table.insert(eux, hp.Position)
		end
		local q = place(m.restes or {}, eux, 46) or place(m.restes or {}, eux, 24)
		if not q then
			return nil
		end
		local ici, NOIRCI, LAITON = q.cf + V(0, q.leve or 0, 0), rgb(20, 19, 20), rgb(142, 108, 58)
		local socle = piece(m, nil, V(1.5, 0.34, 1.3), ici * CFrame.new(0, 0.17, 0), NOIRCI, M.SmoothPlastic)
		local l = {
			piece(m, nil, V(1.1, 0.5, 0.8), ici * CFrame.new(0, 0.5, 0.12), NOIRCI, M.SmoothPlastic),
			piece(m, Cy, V(0.12, 0.72, 0.72), ici * CFrame.new(0, 0.5, -0.36) * CFrame.Angles(math.rad(-38), 0, 0) * CFrame.Angles(0, math.rad(90), 0), LAITON, M.Metal),
			piece(m, Cy, V(0.14, 0.34, 0.34), ici * CFrame.new(0, 0.53, -0.4) * CFrame.Angles(math.rad(-38), 0, 0) * CFrame.Angles(0, math.rad(90), 0), rgb(214, 204, 184), M.SmoothPlastic),
		}
		local combine = {}
		for _, x in { { Cy, V(1.5, 0.26, 0.26), V(0, 0.98, 0.12) }, { Bo, V(0.5, 0.42, 0.5), V(-0.78, 0.9, 0.12) }, { Bo, V(0.5, 0.42, 0.5), V(0.78, 0.9, 0.12) } } do
			table.insert(combine, piece(m, x[1], x[2], ici * CFrame.new(x[3]), NOIRCI, M.SmoothPlastic))
		end
		socle.Name = "Telephone"
		local fini = false
		local function raccrocher()
			fini = true
			for _, x in combine do
				x:Destroy()
			end
			for _, x in socle:GetChildren() do
				if x:IsA("ProximityPrompt") then
					o.actions[x] = nil
				end
				x:Destroy()
			end
		end
		invite(socle, "Décrocher", "Téléphone", r.geste, function(joueur)
			local e = etat[joueur]
			if fini or not e or m.finie or m.intrus[joueur] ~= "actif" or e.cache then
				return
			end
			raccrocher()
			o.jouerSon(r.decroche, socle.Position, 1)
			e.poche += r.prix
			e.ramasse += 1
			m.argent += r.prix
			joueur:SetAttribute("Poche", e.poche)
			tableau:SetAttribute("Argent", m.argent)
			o.effetClient:FireClient(joueur, "piece", r.prix)
		end)
		task.spawn(function() -- il sonne, et le chasseur l'entend aussi
			local fin = os.clock() + r.duree
			while not fini and os.clock() < fin and o.manche() == m and not m.finie and socle.Parent do
				o.jouerSon(r.son, socle.Position + V(0, 0.5, 0), 1.6, 1, 240)
				if m.proprio and os.clock() > m.reveil then
					o.effetClient:FireClient(m.proprio, "leurre", socle.Position)
				end
				for _ = 1, 12 do -- le combiné tremble
					for k, x in combine do
						if x.Parent then
							x.CFrame *= CFrame.new(0, (k % 2 == 0 and 0.03 or -0.03), 0) * CFrame.Angles(0, 0, math.rad(math.random(-2, 2)))
						end
					end
					task.wait(0.09)
				end
				task.wait(3.4)
			end
			if not fini then
				raccrocher()
			end
		end)
		return true
	end
	function SURPRISES.noir(m, r)
		if m.maison.courantCoupe or m.contrat.coupures then
			return nil
		end
		o.couperCourant(m.maison, true)
		return function()
			if m.maison.courantCoupe then
				o.couperCourant(m.maison, false)
				o.jouerSon(9116276946, nil, 0.5)
			end
		end
	end
	function SURPRISES.brume()
		return function() end
	end
	function SURPRISES.fureur(m)
		if not m.proprio or os.clock() < m.reveil then
			return nil
		end
		o.vitesseProprio()
		return o.vitesseProprio
	end
	local derniere -- jamais deux fois de suite la même
	function P.surprise(m, t, forcee) -- dix fois par seconde
		local S = CONFIG.Surprises
		if not S or not m.debut then
			return
		end
		if not m.surprises then
			local a, b = m.reveil, m.fin or t + m.diff.duree
			m.surprises = { a + (b - a) * (S.quand[1] + math.random() * (S.quand[2] - S.quand[1])) }
			if m.diff.duree >= S.deux then
				m.surprises[2] = m.surprises[1] + (b - a) * 0.3
			end
		end
		local en = m.surprise
		if en and t > en.fin then
			m.surprise = nil
			tableau:SetAttribute("Surprise", nil)
			if type(en.rendre) == "function" then
				en.rendre()
			end
		elseif not en and (forcee or m.surprises[1] and t > m.surprises[1]) and not m.finie then
			if not forcee then
				table.remove(m.surprises, 1)
			end
			local noms = {}
			for nom in SURPRISES do
				if nom ~= derniere then
					table.insert(noms, nom)
				end
			end
			table.sort(noms)
			local nom = forcee or noms[math.random(1, #noms)]
			local r = S[nom]
			m.surprise = { nom = nom, fin = t + r.duree + 2 }
			if nom ~= "telephone" then
				o.jouerSon(r.son, nil, 0.9)
			end
			task.delay(nom == "telephone" and 0 or 2, function() -- le bruit d'abord : on a le temps de lever la tête
				local moi = m.surprise
				if o.manche() ~= m or m.finie or not moi or moi.nom ~= nom then
					return
				end
				local rendre = SURPRISES[nom](m, r)
				if not rendre then -- pas possible ici : une autre, tout de suite
					m.surprise, derniere = nil, nom
					table.insert(m.surprises, 1, os.clock())
					return
				end
				derniere, moi.rendre, moi.actif = nom, rendre, true
				tableau:SetAttribute("Surprise", nom)
				if nom == "fureur" then -- la vitesse du chasseur se lit dans m.surprise
					o.vitesseProprio()
				end
			end)
		end
	end
	function P.sous(m, nom) -- la surprise en cours, si c'est celle-là
		local s = m and m.surprise
		return s and s.actif and s.nom == nom and CONFIG.Surprises[nom] or nil
	end
	function P.trouble(m) -- ce qu'il reste de la vue du bot (et des copains) dans le noir ou la brume
		local r = P.sous(m, "noir") or P.sous(m, "brume")
		return r and r.vue or 1
	end

	-- La matière du hall : papier gaufré, parquet, tapis à treillis, planches au plafond. Des images posées sur les grandes faces, aucune pièce de plus.
	function P.vieillir(d)
		local F, M, C, BLANC, rng = Enum.NormalId, Enum.Material, Color3.fromRGB, Color3.new(1, 1, 1), Random.new(12)
		for _, p in d:GetDescendants() do
			if not p:IsA("Part") or p.Shape ~= Enum.PartType.Block or p.Transparency > 0.05 or p.Name ~= "Hub" then
				continue
			end
			local s, m = p.Size, p.Material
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
			if plat and m == M.WoodPlanks then
				local dessous = p.Position.Y > 25
				poser(dessous and F.Bottom or F.Top, dessous and "planches" or "parquet", p.Color:Lerp(BLANC, dessous and 0.3 or 0.42), 9, 9, 0)
				if not dessous then
					poser(F.Top, "usure", C(24, 15, 11), 21, 21, 0.72, 3).OffsetStudsU = rng:NextNumber(0, 20)
				end
			elseif plat and m == M.Carpet then
				poser(F.Top, "treillis", p.Color:Lerp(BLANC, 0.16), 4.6, 4.6, 0)
				poser(F.Top, "usure", C(30, 16, 14), 13, 13, 0.7, 3)
			elseif not plat and m == M.WoodPlanks and s.Y > 15 then -- les murs : un vieux papier au-dessus du lambris
				for _, face in s.X > s.Z and { F.Front, F.Back } or { F.Left, F.Right } do
					poser(face, "relief", C(134, 82, 54), 9, 9, 0)
					poser(face, "coulure", BLANC, 17, s.Y, 0.66, 2).OffsetStudsU = rng:NextNumber(0, 13)
					poser(face, "ombre", BLANC, large, s.Y, 0.3, 3)
				end
			end
		end
	end
	function P.exposer(parent, cf, k) -- sur le comptoir de la boutique : des piles de pièces
		for i = 0, 2 do
			for y = 0, (k * 3 + i * 5) % 6 + 2 do
				local p = o.creerPart({ Name = "Hub", Size = V(0.16, 0.9, 0.9), CFrame = cf * CFrame.new(i - 1, y * 0.17 - 0.75, (i % 2) * 0.5) * DEBOUT, Color = y % 2 == 0 and OR or OR_SOMBRE, Material = M.Metal, Shape = Cy, CanCollide = false, CanQuery = false, CastShadow = false }, parent)
				p.Reflectance = 0.1
			end
		end
	end

	-- Pris, il perd une part de sa poche (moins avec la doublure) ; un piège lui en prend un peu. Ce qui tombe se ramasse. `un` : un simple coup.
	function P.lacher(joueur, un)
		local e, m, C = etat[joueur], o.manche(), CONFIG.Pieces
		if joueur.Parent then
			joueur:SetAttribute("Perdu", 0)
		end
		if not (e and m and m.butins and (e.poche or 0) > 0) then
			return
		end
		local perdu = math.ceil(e.poche * (un and C.piege or C.perte) * (joueur:GetAttribute("Outil") == "outil_sacoche" and CONFIG.Doublure or 1))
		e.poche -= perdu
		m.argent -= perdu
		if joueur.Parent then
			joueur:SetAttribute("Poche", e.poche)
			joueur:SetAttribute("Perdu", perdu)
		end
		tableau:SetAttribute("Argent", m.argent)
		local h = racine(joueur)
		local ici = h and h.Position.Y > -60 and h.Position or e.derniereposition
		if not ici then
			return
		end
		local n = perdu > 40 and 2 or 1
		for k = 1, n do -- une liasse ou deux, pas une traînée
			local a = k / n * 6.28
			local v, p = perdu // n + (k <= perdu % n and 1 or 0), V(ici.X + math.cos(a) * 2.6, hauteurSol(ici) + 0.06, ici.Z + math.sin(a) * 2.6)
			if v > 0 then
				poserTrouvaille(m, "billets", p, CFrame.new(p) * CFrame.Angles(0, a * 2.3, 0), v)
			end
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
	local function lieuDe(joueurs, rng) -- sans aucun vote, une toute première partie se joue au manoir : une vraie maison, plus facile à lire qu'un labyrinthe
		local id, vote, sur = voter(joueurs, "Lieu", CONFIG.Lieux, rng)
		for _, j in vote and {} or joueurs do
			if (etat[j].faits.manche or 0) == 0 then
				return "manoir", true
			end
		end
		return id, sur
	end
	function P.prevu(joueurs) -- le lieu qui partirait maintenant, affiché pendant l'attente
		local id, sur = lieuDe(joueurs, Random.new())
		return sur and CONFIG.Lieux[id].nom or "Lieu au hasard"
	end
	P.lieu, P.contrat = "manoir", {}
	P.diff = setmetatable({ duree = CONFIG.Durees[1], gains = 1 }, { __index = CONFIG.Difficultes.normal })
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
		LIEUX.facades = P.plans and P.plans.sculpte("fen_ogive") ~= nil
		if maison and P.plans then
			P.plans.agencer(maison, id, o)
		end
		decorer(id, { neige = meteo == "neige", maison = maison, terrain = workspace.Terrain, bloc = o.bloc, lumiere = o.lumiere, panneau = o.panneau, lattes = o.lattes, mur = o.BARDAGE, boiserie = o.BOISERIE,
			oublier = function(p)
				o.actions[p:FindFirstChildOfClass("ProximityPrompt")] = nil
			end,
			armure = P.plans and P.plans.armure or function() end })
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
				P.plans.accrocher(maison, id, o)
				P.plans.dehors(maison, id, o)
				P.plans.sonner(maison, id)
			end
			for k = #maison.armoires, 1, -1 do -- le lit ou la baignoire a pu partir : on ne se cache pas sous du vide
				local cache, la = maison.armoires[k], false
				if cache:GetAttribute("Dedans") then
					for _, x in maison.dossier:GetChildren() do
						la = la or x:IsA("Model") and (x.Name:find("^Lit") or x.Name:find("^Baignoire")) and ((x:GetAttribute("Repere") or x:GetPivot()).Position - cache.Position).Magnitude < 7
					end
					if not la then
						table.remove(maison.armoires, k):Destroy()
					end
				end
			end
			CONFIG.agrandir(maison.dossier)
			for _, l in maison.lampes do
				l.lumiere.Range = math.min(l.lumiere.Range * 1.42, 60)
			end
			local large = CONFIG.large
			for _, L in { maison.lattes, maison.dehors, maison.ailleurs } do
				for k, p in L do
					L[k] = large(p)
				end
			end
			for _, m in maison.murs do
				m[1] = large(m[1])
			end
			for _, t in maison.trous do
				t[2] += large(t[2].Position) - t[2].Position
			end
			if P.plans then
				P.plans.garnir(maison, id, o)
				if id == "backrooms" then
					LIEUX.annexes(maison, o, P.plans.poser)
					o.ascenseur.batir(maison, o)
				else
					LIEUX.etages(maison, id, o, P.plans.poser)
					LIEUX.annexes(maison, o, P.plans.poser)
					LIEUX.parvis(maison, id, o, P.plans.poser)
				end
				if P.plans.sculpte("banc_eglise") then
					o.signature(maison, o, {
						poser = P.plans.poser, sculpte = P.plans.sculpte, cachette = P.plans.cachette, degage = degage, TAILLES = TAILLES, rayon = CONFIG.rayon,
						placer = function(nom, cf, echelle)
							return placer(maison, o, P.plans.poser, nom, cf, echelle)
						end,
					})
				end
				P.plans.inonder(maison)
			end
		end
	end
	local reperer
	P.alleger, P.patiner = LIEUX.alleger, LIEUX.patiner
	P.contraster = LIEUX.contraster -- pour les images (outils/lieux.mjs)
	function P.regler(joueurs, maison, rng, secours) -- secours : le lieu imposé quand celui des joueurs n'a pas pu se construire
		reperer(joueurs)
		for _, j in game:GetService("Players"):GetPlayers() do -- le choix d'un admin ne vaut qu'une fois
			j:SetAttribute("Version", nil)
		end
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
		P.contrat, P.diff = c, setmetatable({ duree = CONFIG.Durees[math.clamp(#joueurs, 1, #CONFIG.Durees)] + (c.duree or 0), gains = base.gains * (c.gains or 1) * prime, ouie = c.ouie }, { __index = base })
		tableau:SetAttribute("Contrat", id)
		tableau:SetAttribute("Gele", nil)
		tableau:SetAttribute("Diff", diff)
		if not maison.lieu then -- déjà choisi si un départ vient d'être annulé
			maison.lieu = secours or lieuDe(joueurs, rng)
			P.lieu = maison.lieu -- avant le décor : certains décors regardent qui habite là
			local meteo = CONFIG.meteo(P.lieu, math.random())
			P.decorer(maison.lieu, maison, meteo)
			LIEUX.patiner(maison)
			P.alleger(maison.dossier)
			LIEUX.contraster(maison, CONFIG.Lampes[maison.plan or ""] or CONFIG.Lampes[P.lieu])
			tableau:SetAttribute("Meteo", meteo)
		end
		P.lieu = maison.lieu
	end
	function P.prime(joueur, raison) -- les pièces suivent la difficulté et le contrat, pour les ratons seulement ; une récompense annoncée se paie telle quelle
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
			return "Victoire des voleurs"
		end
	end
	function ADMIN.cerf(_, m)
		if m then
			m.perdue = true
			return "Victoire du chasseur"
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
	function ADMIN.butin(joueur, m) -- devant une montre ou un coffret
		for _, q in m and m.intrus[joueur] == "actif" and m.butins or {} do
			if q.objet and not q.faux and q.v >= CONFIG.Pieces.grosse then
				o.teleporter(joueur, CFrame.new(q.p + V(0, 3, 5)))
				return CONFIG.Trouvailles[q.genre].nom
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
	-- `qui` va près de `ou`. En partie, seulement entre ratons libres, ou jusqu'au chasseur.
	local function rejoindre(qui, ou, m)
		local h, libre = racine(ou), not m or m.intrus[qui] == "actif" and (m.intrus[ou] == "actif" or ou == m.proprio)
		if h and libre and qui ~= ou and (m or not qui:GetAttribute("EnPartie") and not ou:GetAttribute("EnPartie")) then
			o.teleporter(qui, h.CFrame * CFrame.new(0, 1, ou == (m and m.proprio) and 22 or 5))
			return true
		end
	end
	function ADMIN.version(joueur, _, _, plan) -- l'architecture de la prochaine partie, avec le lieu qui va avec ; n'importe quoi d'autre rend le hasard
		local p = type(plan) == "string" and CONFIG.Plans[plan]
		P.plans.impose = p and plan or nil
		joueur:SetAttribute("Version", p and plan or nil)
		if p then
			joueur:SetAttribute("Lieu", p.lieu)
			return "Prochaine partie : " .. p.court
		end
		return "Version au hasard"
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
			o.alerte({ joueur }, ordre(joueur, o.manche(), cible, d[2]) or "Impossible maintenant", rgb(255, 190, 60), 2)
		end
	end
	-- « /admin » dans le chat ouvre le panneau, au hall, en partie ou en spectateur. Le message ne part chez personne ; pour un autre joueur, il ne se passe rien.
	do
		local commande = Instance.new("TextChatCommand")
		commande.Name, commande.PrimaryAlias, commande.AutocompleteVisible = "Admin", "/admin", false
		commande.Triggered:Connect(function(source)
			local joueur = source and game:GetService("Players"):GetPlayerByUserId(source.UserId)
			if joueur and P.estAdmin(joueur) then
				o.effetClient:FireClient(joueur, "menu", "admin")
			end
		end)
		commande.Parent = game:GetService("TextChatService")
	end

	---------------------------------------------------------------- D'où l'on part, où l'on se relève, et l'aube

	local LIMITE = CONFIG.large(V(0, 0, -85)).Z -- la palissade du fond, fermée d'un bout à l'autre
	P.depart = V(0, 0, 83) -- la rue, devant le portail
	-- L'arrivée : ancré jusqu'à ce que son écran s'ouvre (« arrive »). Sinon l'appareil du joueur renvoyait parfois son ancienne place, et il restait côté hall, de l'autre côté de la route, derrière le mur invisible.
	function P.poser(joueur, cf, attente)
		local h, e = racine(joueur), etat[joueur]
		if not h or not e or type(joueur) == "table" then
			return
		end
		h.Anchored, h.AssemblyLinearVelocity = true, Vector3.zero
		o.teleporter(joueur, cf)
		joueur:SetAttribute("Depose", nil) -- le retour au hall d'avant ne doit pas le relâcher
		local jeton = {}
		e.pose = jeton
		task.spawn(function()
			pcall(function()
				joueur:RequestStreamAroundAsync(cf.Position, 3)
			end)
		end)
		task.delay(attente, function()
			if e.pose == jeton then
				P.arriver(joueur)
			end
		end)
	end
	function P.arriver(joueur)
		local h, e = racine(joueur), etat[joueur]
		if e and e.pose then
			e.pose = nil
			if h and not e.cache then
				h.Anchored = false
			end
		end
	end
	function P.decharge(maison)
		rendre()
		LIEUX.interieur(maison, o.bloc)
	end
	-- Où se relever : une pièce loin du chasseur, jamais deux fois sous son nez.
	function P.loin(m)
		local hp, mieux, note = m.proprio and racine(m.proprio), P.depart, -1
		for _, rang in m.places or {} do
			local p = rang[1]
			local d = hp and (p - hp.Position).Magnitude + math.random() * 24 or 0
			if p.Y > -2 and p.Y < 4 and d > note then
				mieux, note = p, d
			end
		end
		return mieux
	end
	-- La paie : ce qu'on a en poche, puis chaque seconde tenue debout, même pour qui s'est fait prendre avant la fin.
	function P.solder(m)
		for j, s in m.intrus do
			local e = etat[j]
			if e and s ~= "parti" and j.Parent then
				if (e.poche or 0) > 0 then
					m.parts[j] = e.poche
					o.gagner(j, e.poche, "butin")
					o.quete(j, "trouvaille", e.ramasse)
				end
				if e.ramasse > 0 then -- qui n'a rien tenté n'est pas payé pour attendre
					o.gagner(j, math.round(math.min(e.tenu, m.diff.duree) * CONFIG.Gains.Seconde), "temps")
					if e.chargeOk and e.aides and not e.aides.premiere then
						e.aides.premiere = true
						o.gagner(j, CONFIG.PrimePremiere)
					end
				end
			end
		end
	end
	-- 0:00 : l'aube. Le chasseur s'arrête net, le jour passe aux fenêtres, et c'est fini.
	function P.fuir(m)
		m.pause = math.max(m.pause, os.clock() + CONFIG.Aube)
		for _, qui in { m.proprio } do
			local h = racine(qui)
			if h then
				h.Anchored = true -- rendu par DEHORS.deposer
			end
		end
		o.effetClient:FireAllClients("aube")
	end

	---------------------------------------------------------------- Vies et mise à terre

	local function talent(joueur, k) -- ce qu'apporte le talent k à ce raton
		local t = CONFIG.Talents[k]
		return ((etat[joueur].talents or {})[t.id] or 0) * t.pas
	end
	P.talent = talent
	function P.dansEau(p, m) -- les pieds dans un bassin des piscines
		for _, q in p.Y > 0 and p.Y < 5.2 and m.maison.bassins or {} do
			if p.X > q[1] and p.X < q[2] and p.Z > q[3] and p.Z < q[4] then
				return true
			end
		end
		return false
	end
	function P.vitesse(joueur)
		local e, t = etat[joueur], os.clock()
		if t < (e.entrave or 0) then
			return 0
		end
		local v = CONFIG.VitesseIntrus[joueur:GetAttribute("Allure") or "marche"] * (1 + talent(joueur, 1))
		if t < (e.force or 0) then
			return v * 1.15
		end
		if e.eau then
			v *= CONFIG.Eau.vitesse
		end
		local bu, rage = P.effet(joueur, "vitesse"), P.sous(o.manche(), "fureur")
		v *= (bu and bu.vitesse or 1) * (rage and rage.voleurs or 1)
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
			e.trahi = origine and e.trahi or { "piege", os.clock() }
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

	---------------------------------------------------------------- Le clic du chasseur

	-- La silhouette d'un voleur, à sa taille normale : invisible, sans contact, seuls les clics du chasseur la voient.
	function P.cibler(joueur, oui)
		local h = racine(joueur)
		local c = h and h.Parent:FindFirstChild("Hitbox")
		if c and not oui then
			c:Destroy()
		elseif h and oui and not c then
			c = Instance.new("Part")
			c.Name, c.Size, c.CFrame = "Hitbox", V(2.2, 5.4, 1.6), h.CFrame * CFrame.new(0, -0.2, 0)
			c.Transparency, c.CanCollide, c.CanTouch, c.CanQuery, c.Massless, c.CollisionGroup = 1, false, false, true, true, "Cible"
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent, c.Parent = h, c, c, h.Parent
		end
	end
	local function degagee(a, b, hp, h) -- pas de mur entre les deux
		local filtre = CONFIG.rayon()
		filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { hp.Parent, h.Parent }, true
		return not workspace:Raycast(a, b - a, filtre)
	end
	-- CaptureToggleEvent : le chasseur a cliqué sur ce corps. Le client propose, tout est revérifié ici.
	function P.cliquer(joueur, corps)
		local m, C, t = o.manche(), CONFIG.Capture, os.clock()
		if not m or m.finie or m.proprio ~= joueur or joueur:GetAttribute("IsHunter") ~= true or not CONFIG.CaptureDirecte or t < (m.clicA or 0) or typeof(corps) ~= "Instance" then
			return
		end
		m.clicA = t + C.repos
		local hp = racine(joueur)
		if not hp or t < math.max(m.reveil, m.sonne, m.occupe or 0) or not P.controler(joueur) then
			return
		end
		for j, s in m.intrus do
			local h, e = racine(j), etat[j]
			if s == "actif" and h and h.Parent == corps and e and not e.cache and (h.Position - hp.Position).Magnitude <= C.serveur and degagee(hp.Position + V(0, 1, 0), h.Position, hp, h) then
				if t < (e.invulnerable or 0) then
					P.esquiver(j, hp.Position)
				elseif P.degats(j, 9, hp.Position) then
					o.effetClient:FireClient(joueur, "frappe", true) -- son clic a porté : secousse, éclat, sang
				end
				return
			end
		end
	end
	---------------------------------------------------------------- Capacités

	-- Geste du corps : chaque client le dessine, daté pour que tous voient la même image.
	-- Le plongeon, un second saut en l'air : la poussée se fait chez le joueur (UI.plonger) ; ici, le souffle, le bruit, et l'instant où il est insaisissable.
	function P.plonger(joueur)
		local m, e, t, D = o.manche(), etat[joueur], os.clock(), CONFIG.Plongeon
		local dedans = m ~= nil and m.intrus[joueur] == "actif" and not m.finie
		if t < (e.plongeA or 0) or dedans and t < (e.entrave or 0) or dedans and (e.cache or e.endurance < D.mini) or not dedans and joueur:GetAttribute("EnPartie") then
			return
		end
		e.plongeA = t + D.repit - 0.3 -- le réseau
		P.pose(joueur, "plonge")
		if dedans then
			e.endurance = math.max(e.endurance - D.souffle, 0)
			e.invulnerable = math.max(e.invulnerable or 0, t + D.esquive)
			o.bruit(joueur, D.bruit)
		end
	end
	function P.pose(joueur, nom)
		joueur:SetAttribute("PoseA", workspace:GetServerTimeNow())
		joueur:SetAttribute("Pose", nom)
	end
	-- Les lampes sautent autour de la Créature, une fois toutes les 0,4 s au plus : pas de clignotement dangereux pour les épileptiques.
	local function clignoter(h, m, touchees, rayon, allumees)
		for _, l in m.maison.lampes do
			local pres = (l.part.Position - h.Position).Magnitude < rayon
			if pres or touchees[l] then
				touchees[l] = pres or nil
				l.lumiere.Enabled = not m.maison.courantCoupe and (not pres or math.random() < allumees)
			end
		end
	end
	-- Son seul don (CONFIG.Vision) : toutes les 45 secondes, il voit où étaient les voleurs à cet instant, jamais où ils vont ensuite.
	-- Caché, c'est l'endroit où l'on était quelques secondes avant d'entrer dans la cachette : elle ne trahit pas.
	function P.voir(m, t)
		local points = {}
		for j, s in m.intrus do
			local e, h = etat[j], s == "actif" and racine(j)
			local p = h and e and (e.cache and (e.avant or e.ici) or not e.cache and h.Position)
			if p then
				table.insert(points, V(p.X, hauteurSol(p), p.Z))
				o.effetClient:FireClient(j, "vision")
			end
		end
		m.vision = t + CONFIG.Vision.delai
		m.proprio:SetAttribute("Vision", workspace:GetServerTimeNow() + CONFIG.Vision.delai)
		o.effetClient:FireClient(m.proprio, "vision", points)
	end

	---------------------------------------------------------------- Le cerf joué par l'ordinateur

	-- Pour les règles, c'est un joueur comme un autre : une table avec les mêmes noms (Character, GetAttribute, DisplayName…). Ses attributs sont
	-- posés sur son corps, où le script client les lit (étiquette « CerfBot »). Il ne triche pas : il voit devant lui, il entend, il se souvient.
	local PathfindingService = game:GetService("PathfindingService")
	local function automate(etiquette, nom, numero, classe)
		local modele = Instance.new("Model")
		modele.Name = etiquette
		local h = o.creerPart({ Name = "HumanoidRootPart", Size = V(2, 2, 1), Position = V(0, -200, 0), Transparency = 1, Anchored = false }, modele)
		local tete = o.creerPart({ Name = "Head", Size = V(1, 1, 1), Position = V(0, -198.4, 0), Transparency = 1, Anchored = false, CanCollide = false, Massless = true }, modele)
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = h, tete, tete
		local humain = Instance.new("Humanoid")
		humain.RigType, humain.HipHeight, humain.RequiresNeck = Enum.HumanoidRigType.R15, 2, false -- ni jambes ni cou : le corps qu'on voit est posé dessus
		humain.DisplayDistanceType, humain.Parent = Enum.HumanoidDisplayDistanceType.None, modele
		for _, chute in { Enum.HumanoidStateType.FallingDown, Enum.HumanoidStateType.Ragdoll, Enum.HumanoidStateType.Swimming } do
			humain:SetStateEnabled(chute, false)
		end
		modele.PrimaryPart, modele.Parent = h, workspace
		h:SetNetworkOwner(nil)
		modele:AddTag(etiquette)
		modele:SetAttribute("Classe", classe)
		modele:SetAttribute("Nom", nom)
		local bot = { Character = modele, DisplayName = nom, Name = etiquette, UserId = numero, Parent = modele }
		function bot.GetAttribute(_, cle)
			return modele:GetAttribute(cle)
		end
		function bot.SetAttribute(_, cle, valeur)
			modele:SetAttribute(cle, valeur)
		end
		function bot.entendre() end -- ce que le serveur dirait à son écran ; P.piloter l'écoute
		etat[bot] = { equipe = {}, stock = {}, passes = {}, possede = {}, faits = {}, endurance = 100, prochainBruit = 0, etape = 99 }
		return bot
	end
	local function franchir(m) -- une porte fermée n'arrête pas leur chemin : ils l'ouvrent
		for _, p in m.maison.dossier:GetChildren() do
			if p.Name == "Porte" and p:FindFirstChildOfClass("ProximityPrompt") and not p:FindFirstChildOfClass("PathfindingModifier") then
				local passe = Instance.new("PathfindingModifier")
				passe.PassThrough, passe.Parent = true, p
			end
		end
	end
	function P.creerBot(joueurs) -- `joueurs` : les ratons, dont les rangs donnent son niveau
		local bot, rangs = automate("CerfBot", chasseur().nom, 0, "Carry"), {}
		for _, j in joueurs or {} do
			table.insert(rangs, etat[j] and etat[j].rang or 1)
		end
		bot:SetAttribute("Niveau", math.min(CONFIG.niveauBot(rangs) + (P.nuit or 1) - 1, 10))
		tableau:SetAttribute("Niveau", bot:GetAttribute("Niveau"))
		return bot
	end
	-- Le départ : il laisse quelques secondes aux ratons, il crie, et la chasse commence.
	function P.debuter(m)
		local c = m.proprio
		local delai = CONFIG.DelaiProprio + CONFIG.Intro - (typeof(c) == "Instance" and o.consommer(c, "cafe") and CONFIG.Cafe or 0) - (P.contrat.avance or 0)
		m.reveil, m.prochaineFrappe = os.clock() + delai, os.clock() + delai
		c:SetAttribute("Reveil", workspace:GetServerTimeNow() + delai)
		tableau:SetAttribute("Lache", workspace:GetServerTimeNow() + delai)
		o.vitesseProprio()
		task.delay(delai + 0.05, function()
			local h = o.manche() == m and not m.finie and racine(c)
			if h then
				o.vitesseProprio()
				o.rugir(h.Position)
				for j, s in m.intrus do
					if s ~= "parti" then
						o.effetClient:FireClient(j, "dire", "debut", 3.5)
					end
				end
				local parole = CONFIG.Paroles[select(2, chasseur())].depart
				if (parole or 0) > 0 then -- il parle à toute la maison
					o.jouerSon(parole, nil, 1.4)
				end
			end
		end)
	end
	function P.serre(m) -- l'étau : le dernier tiers, ou un seul voleur encore debout
		return CONFIG.Etau and (m.alarme or tableau:GetAttribute("Libres") == 1) or false
	end
	function P.dur(m) -- 0 au premier niveau du bot, 1 au dernier ; un joueur chasseur n'a pas de niveau
		return type(m.proprio) == "table" and (((m.proprio:GetAttribute("Niveau") or 1) - 1) / (CONFIG.BotCerf.niveau.max - 1)) ^ 0.55 or 0
	end
	-- Éliminé, on hante : un placard claque loin des copains, et le chasseur y va.
	function P.hanter(joueur)
		local m, e, t = o.manche(), etat[joueur], os.clock()
		if not (m and e and m.proprio) or m.finie or m.intrus[joueur] ~= "attrape" or t < (e.hante or 0) then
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
			o.quete(joueur, "hante", 1)
			o.jouerSon("porte", choix.Position, 1.2, 0.8)
			o.effetClient:FireClient(m.proprio, "leurre", choix.Position)
		end
	end
	function P.retirerBot(bot)
		etat[bot] = nil
		tableau:SetAttribute("Niveau", nil)
		bot.Parent = nil
		bot.Character:Destroy()
	end

	-- Les copains : à un ou deux ratons, l'ordinateur complète la bande (Complices, Config.luau). Ils volent le petit butin, paniquent, se font prendre.
	-- Mêmes règles que tout le monde : même vitesse, même sac, même bruit. Pris, ils ne se relèvent pas.
	function P.creerComplices(joueurs)
		local classes, noms, liste = {}, table.clone(CONFIG.Complices.noms), {}
		local prises = {}
		for _, j in joueurs do
			prises[j:GetAttribute("Classe") or ""] = true
		end
		for id in CONFIG.Classes do
			if not prises[id] then
				table.insert(classes, id)
			end
		end
		table.sort(classes)
		Random.new():Shuffle(classes)
		Random.new():Shuffle(noms)
		for k = 1, math.max(CONFIG.Complices.bande - #joueurs, 0) do
			table.insert(liste, automate("Complice", noms[k], -k, classes[(k - 1) % #classes + 1]))
		end
		return liste
	end
	function P.retirerComplices(m)
		for _, bot in m and m.complices or {} do
			etat[bot] = nil
			bot.Parent = nil
			bot.Character:Destroy()
		end
	end
	-- La voix d'un raton (Cris, Config.luau), au plus une toutes les huit secondes. Elle ne prévient pas l'ordinateur ; un joueur chasseur, lui, l'entend de près.
	function P.dire(joueur, quoi, chance)
		local e, h, t = etat[joueur], racine(joueur), os.clock()
		local cris = CONFIG.Cris[joueur:GetAttribute("Classe") or ""]
		if e and h and cris and cris[quoi] and t > (e.voixA or 0) and math.random() < (chance or 1) then
			e.voixA = t + 8
			o.jouerSon(cris[quoi][1], h, cris[quoi][2], cris[quoi][3] * (0.96 + math.random() * 0.08), 60)
		end
	end
	-- Notre carte d'abord (S.tisser) ; le calcul de Roblox seulement si elle manque.
	function P.tracer(m, de, vers, essais, peur)
		local points = m.nav and m.nav.chemin(de, vers, peur)
		if points then
			return points
		end
		for _, essai in essais do
			local ok = pcall(essai.ComputeAsync, essai, de, vers)
			if ok and essai.Status == Enum.PathStatus.Success then
				return essai:GetWaypoints()
			end
		end
		return nil
	end
	function P.piloterComplice(bot, m, lieux)
		local C, h, humain, e = CONFIG.Complices, racine(bot), bot.Character:FindFirstChildOfClass("Humanoid"), etat[bot]
		local chemins = { PathfindingService:CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = false }), PathfindingService:CreatePath({ AgentRadius = 1.6, AgentHeight = 5, AgentCanJump = true }) }
		franchir(m)
		local points, rang, but, calculeA, bloqueA, bloqueP = {}, 1, nil, 0, os.clock(), h.Position
		local peur = nil -- ce que son chemin contourne : le chasseur, s'il sait où il est
		local function aller(p) -- vrai : il y est ; faux : pas de chemin
			local t = os.clock()
			if ((h.Position - p) * V(1, 0, 1)).Magnitude < 4.5 and math.abs(h.Position.Y - p.Y) < 5 then
				return true
			end
			if not but or (p - but).Magnitude > 4 or t > calculeA + 6 then
				but, calculeA = p, t
				points, rang = P.tracer(m, h.Position, p, chemins, peur) or {}, 2
				if not points[1] then
					but = nil
					return false
				end
			end
			while points[rang] and ((points[rang].Position - h.Position) * V(1, 0, 1)).Magnitude < 2.2 do
				rang += 1
			end
			local w = points[rang]
			if not w then
				but = nil
				return true
			end
			humain.Jump = w.Action == Enum.PathWaypointAction.Jump
			humain:MoveTo(w.Position)
			if (h.Position - bloqueP).Magnitude > 3 then
				bloqueA, bloqueP = t, h.Position
			elseif t > bloqueA + 1.4 and humain.WalkSpeed > 0 then -- coincé contre un meuble : il saute, recalcule, et au pire on le pose au point suivant
				humain.Jump, but = true, nil
				if t > bloqueA + 5 then
					bot.Character:PivotTo(CFrame.new(w.Position + V(0, 4, 0)) * h.CFrame.Rotation)
					bloqueA = t
				end
			end
			return nil
		end
		local function menace() -- où est le chasseur, s'il le voit ou s'il est tout près
			local hp = m.proprio and racine(m.proprio)
			if not hp or os.clock() < m.reveil or m.proprio:GetAttribute("Embuscade") then
				return nil
			end
			local d = hp.Position - h.Position
			if d.Magnitude < C.sent or d.Magnitude < C.vue * P.trouble(m) and workspace:Raycast(h.Position + V(0, 1.4, 0), d, (function()
				local filtre = CONFIG.rayon()
				filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { bot.Character, m.proprio.Character }, true
				return filtre
			end)()) == nil then
				return hp.Position
			end
			return nil
		end
		local function refuge(danger) -- loin de lui, sans passer devant lui
			local mieux, note = h.Position, -math.huge
			for _, p in lieux do
				local vers, fuite = p - h.Position, h.Position - danger
				local n = (p - danger).Magnitude - vers.Magnitude * 0.7 + (vers.Magnitude > 1 and fuite.Magnitude > 1 and vers.Unit:Dot(fuite.Unit) * 26 or 0) + math.random() * 8
				if n > note then
					mieux, note = p, n
				end
			end
			return mieux
		end
		local function la(q) -- encore là
			return q ~= nil and not q.faux and q.objet ~= nil and q.objet.Parent ~= nil
		end
		local function convoite() -- la plus proche, et jamais sous le nez d'un joueur ni du chasseur
			local mieux, note = nil, math.huge
			for _, q in m.butins do
				if la(q) and (not m.vises[q] or m.vises[q] == bot) then
					local n = (q.p - h.Position).Magnitude + (q.v >= CONFIG.Pieces.grosse and C.modeste or 0)
					for j, s in m.intrus do
						local hj = type(j) ~= "table" and s == "actif" and racine(j)
						n += hj and (hj.Position - q.p).Magnitude < 16 and 400 or 0
					end
					n += peur and (peur[1] - q.p).Magnitude < 34 and 300 or 0
					if n < note and n < 380 then
						mieux, note = q, n
					end
				end
			end
			return mieux
		end
		local pause, abri, abriA, cible, flane = os.clock() + 1 + math.random() * 2 + (m.lieu == "backrooms" and CONFIG.Intro - 2 or 0), nil, 0, nil, nil
		local peurA, fige, prises = 0, 0, 0
		local function changer(b)
			if cible then
				m.vises[cible] = nil
			end
			cible = b
			if b then
				m.vises[b] = bot
			end
		end
		while o.manche() == m and not m.finie and m.intrus[bot] == "actif" and h.Parent do
			local t, danger = os.clock(), menace()
			if danger and t > peurA + 6 then -- il vient de le voir : un cri, et parfois ses pattes ne répondent plus
				P.dire(bot, "peur")
				fige = math.random() < C.fige and t + 1.2 or t + 0.25
				abri = nil
			end
			peurA = danger and t or peurA
			peur = danger and { danger, 26, 1.4 } or t < peurA + 9 and peur or nil
			if t < fige then
				humain:MoveTo(h.Position)
			elseif danger or abri and t < peurA + 2.5 then
				if not abri or t > abriA + 3.5 or aller(abri) ~= nil then
					abri, abriA = refuge(danger or h.Position), t
				end
				if e.endurance > 20 and bot:GetAttribute("Allure") ~= "sprint" then
					o.changerAllure(bot, "sprint")
				end
			else
				abri = nil
				if bot:GetAttribute("Allure") == "sprint" then
					o.changerAllure(bot, "marche")
				end
				if t < pause then
					humain:MoveTo(h.Position)
				else
					if not la(cible) then
						changer(convoite())
					end
					if cible then
						local va = aller(cible.p)
						if va then -- il la prend en arrivant (P.tic) ; ils soufflent de temps en temps : le gros est pour les vrais joueurs
							changer(nil)
							prises += 1
							pause = prises % C.places == 0 and os.clock() + C.pause * (0.6 + math.random() * 0.8) or 0
						elseif va == false then
							m.vises[cible], cible = true, nil -- inaccessible : plus personne n'essaie
						end
					else -- plus rien pour lui : il traîne
						flane = flane or lieux[math.random(#lieux)]
						if aller(flane) ~= nil then
							flane, pause = nil, t + 1 + math.random() * 2
						end
					end
				end
			end
			task.wait(0.1)
		end
		changer(nil)
	end

	-- `lieux` : où il fait sa ronde.
	function P.piloter(bot, m, lieux)
		local R, palier = { patience = CONFIG.BotCerf.patience }, -1
		local G = CONFIG.BotCerf.gardiens[select(2, chasseur())]
		local niveau = (((bot:GetAttribute("Niveau") or 1) - 1) / (CONFIG.BotCerf.niveau.max - 1)) ^ 0.55 -- 0 au premier niveau, 1 au dernier ; il progresse surtout dans les premiers
		local RONDE, POURSUITE = CONFIG.BotCerf.ronde, CONFIG.BotCerf.poursuite
		RONDE, POURSUITE = RONDE[1] + (RONDE[2] - RONDE[1]) * niveau, POURSUITE[1] + (POURSUITE[2] - POURSUITE[1]) * niveau
		local cap, lourd = nil, 0 -- sa direction, et jusqu'à quand un virage le ralentit
		local function allure(genre, part)
			P.visee = CONFIG.VitesseIntrus[genre] * part * (os.clock() < lourd and G.virage or 1)
		end
		local depuis = 0 -- quand la poursuite a commencé
		local function poursuivre() -- lent d'abord, puis il allonge le pas : plus on traîne devant lui, plus il est près
			allure("sprint", (POURSUITE + m.diff.vitesse + (P.serre(m) and CONFIG.Etau.pas or 0)) * (0.78 + 0.22 * math.clamp((os.clock() - depuis) / CONFIG.BotCerf.lancee, 0, 1)))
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
		local function flou(v) -- jamais deux fois le même temps de réaction
			local F = CONFIG.Flou
			return F and v * (1 + F.reaction[1] + math.random() * (F.reaction[2] - F.reaction[1])) or v
		end
		local function doser() -- plus la partie avance, mieux il voit et plus il insiste
			local d = m.diff
			local c = math.clamp(1 - (m.fin - os.clock()) / d.duree, 0, 1)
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
			end
		end
		franchir(m)
		local indice = nil -- { où, quand } : la dernière fois qu'il a vu ou entendu quelqu'un
		local passages = {} -- les portes et les pieds d'escalier : là où tout le monde finit par passer
		for _, q in m.maison.passages or {} do
			table.insert(passages, q)
		end
		for _, p in CONFIG.Enchaine and portes or {} do
			table.insert(passages, p.Position - V(0, 1.5, 0))
		end
		for _, t in CONFIG.Enchaine and m.maison.trous or {} do -- les trous des murs : il n'y passe pas, mais il sait où l'on en sort
			table.insert(passages, t[1].Position + t[2].LookVector * 3)
		end
		local proie, vueA, piste, pause = nil, -math.huge, nil, 0 -- qui il chasse, quand il l'a vu, où il va voir, jusqu'à quand il ne fait rien
		local ronde, cachette, capture, flairA = nil, nil, nil, os.clock()
		local guet = 1.4 -- combien de temps il reste à écouter
		local balaie = nil -- son orientation quand il commence à jeter un œil autour de lui
		local traque, fuite = nil, V(0, 0, 0) -- pièces à fouiller après l'avoir perdu, vers où il filait
		local vise = false -- il marche vers ce que sa vision lui a montré
		local acharne = nil -- celui qu'il a vu en dernier : tant qu'il s'en souvient, les bruits lointains des autres ne l'en détournent pas
		bot.entendre = function(nom, a)
			if nom == "vision" and a[1] and os.clock() > vueA + 2 then -- il vient de voir où ils étaient : il va au plus près, d'un bon pas
				table.sort(a, function(x, y)
					return (x - h.Position).Magnitude < (y - h.Position).Magnitude
				end)
				local t = os.clock()
				piste, indice, ronde, cachette, balaie, vise = { a[1] + V(0, 3, 0), t + flou(R.reaction), nil, t }, { a[1], t }, nil, nil, nil, true
				return
			end
			local p = nom == "leurre" and a or nom == "bruit" and a and a:FindFirstChild("HumanoidRootPart") and a.HumanoidRootPart.Position
			if nom == "bruit" and p and acharne and a ~= acharne.Character and os.clock() < vueA + R.memoire and (p - h.Position).Magnitude > 14 then
				return
			end
			if p then
				indice = { p, os.clock() }
			end
			if p then -- un bruit donne une direction, pas une position exacte
				-- Les bruits se font concurrence : il garde sa piste, sauf si c'est le même raton, un bruit plus proche, ou s'il n'entend plus rien depuis un moment.
				-- Déjà en route, il ne se remet pas à réfléchir : sinon un raton qui court le ferait hésiter à chaque pas.
				local t, source = os.clock(), nom == "bruit" and a or nil
				if not piste or source and source == piste[3] or t > (piste[4] or 0) + R.patience or (p - h.Position).Magnitude < (piste[1] - h.Position).Magnitude then
					piste = { p + (nom == "bruit" and V(math.random(-6, 6), 0, math.random(-6, 6)) or V(0, 0, 0)), piste and math.max(piste[2], t) or t + flou(R.reaction), source, t }
				end
			elseif nom == "frappe" and a then
				pause = os.clock() + R.repit -- il savoure son coup : le temps de filer
			end
		end

		local function degage(vers, perso) -- rien entre ses yeux et ce point
			local filtre = CONFIG.rayon()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { bot.Character, perso }, true
			local yeux = h.Position + V(0, 1.6, 0)
			return workspace:Raycast(yeux, vers - yeux, filtre) == nil
		end
		local function regarder()
			local meilleur, distance, mieux, bord = nil, math.huge, math.huge, math.cos(math.rad(R.cone / 2))
			for j, s in m.intrus do
				local hj, e = racine(j), etat[j]
				if s == "actif" and hj and e and not e.cache and not j:GetAttribute("Ombre") then
					local d = hj.Position - h.Position
					local cout = d.Magnitude * (j == proie and CONFIG.BotCerf.tenace or 1) -- il s'acharne : à plusieurs, il ne saute pas de l'un à l'autre
					if d.Magnitude < R.vue * P.trouble(m) and cout < mieux and (d.Magnitude < 5 or d.Unit:Dot(h.CFrame.LookVector) > (j == proie and d.Magnitude < 14 and os.clock() < vueA + 0.6 and 0.1 or bord)) and degage(hj.Position, j.Character) then
						meilleur, distance, mieux = j, d.Magnitude, cout
					end
				end
			end
			return meilleur, distance
		end

		local function libre(vers, perso) -- la place de passer, à hauteur de meuble et sur toute sa largeur
			local filtre = CONFIG.rayon()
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
			local filtre = CONFIG.rayon()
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
			p = V(math.clamp(p.X, -84, 84), p.Y, math.max(p.Z, LIMITE + 4))
			if t > suivi + 0.35 then -- il s'était arrêté exprès : il n'est pas coincé
				bloqueA, bloqueP = t, h.Position
			end
			suivi = t
			if (h.Position - p).Magnitude < 5 then
				return true
			end
			if not but or (p - but).Magnitude > 4 and t > calculeA + 0.4 or t > calculeA + 5 then
				but, calculeA = p, t
				local trouve = P.tracer(m, h.Position, p, { chemin, bond })
				if not trouve then
					points = {}
					return false
				end
				points, rang = trouve, 2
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
				local trahi = etat[vu].trahi
				if not trahi or t > trahi[2] + 8 or trahi[1] == "vu" then -- un bruit l'a amené ici : c'est le bruit, la cause
					etat[vu].trahi = { "vu", t }
				end
				if proie ~= vu then -- sa tête pivote vers lui ; le corps ne suit qu'après
					local neuf = t > vueA + 8
					depuis = neuf and t + R.repere or depuis
					pause = math.max(pause, t + flou(neuf and R.repere or R.reaction))
					if neuf then
						task.delay(R.repere, function()
							if o.manche() == m and not m.finie and h.Parent then
								o.rugir(h.Position)
							end
						end)
					end
				end
				proie, acharne, vueA, piste, cachette, ronde, balaie = vu, vu, t, nil, nil, nil, nil
				poursuivre()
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
					elseif aller(cible) == false then -- perché, sans chemin jusqu'à lui : il vient au pied du meuble
						humain:MoveTo(V(cible.X, h.Position.Y, cible.Z))
					end
				end
				piste = { cible, t, vu.Character, t }
				indice = { cible, t }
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
					allure("marche", vise and CONFIG.BotCerf.vise or CONFIG.BotCerf.enquete)
				end
				local arrive = aller(piste[1])
				if arrive == nil and t < piste[2] + 14 then
					return
				end
				local poursuivait = proie ~= nil and t < vueA + 14
				piste, proie, vise, pause, balaie = nil, nil, false, t + (poursuivait and 2.6 or 2), h.CFrame.Rotation
				guet = pause - t
				allure("marche", CONFIG.BotCerf.enquete)
				if poursuivait then
					o.jouerSon(chasseur().sons[1], h.Position, 1)
				end
				traque = poursuivait and { fin = math.max(vueA + R.memoire, t + 2.5), voisines(fuite) } or nil -- à toi de retenir ton souffle
				local entre = poursuivait and acharne and etat[acharne] and etat[acharne].cache
				if typeof(entre) == "Instance" and entre:IsA("BasePart") and (entre.Position - h.Position).Magnitude < 20 and math.random() < 0.35 + R.fouille then
					cachette = { entre, t + 7 } -- il l'a presque vu y entrer : il va droit dessus
				else
					fouiller(t, poursuivait and R.fouille or R.fouille / 2)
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
			-- 4. Sa ronde : souvent vers ce qu'il reste à voler.
			if not ronde then
				local restes = {}
				for _, q in m.butins do
					if q.objet and not q.faux and q.v >= CONFIG.Pieces.grosse then
						table.insert(restes, q.p + V(0, 3, 0))
					end
				end
				local tirage = math.random()
				local jardin = m.maison.promenade
				-- Trop longtemps sans croiser personne : son instinct le ramène vers quelqu'un, à une pièce près. La partie ne retombe jamais.
				if t > math.max(vueA, flairA) + R.instinct then
					flairA = t
					local proies = {}
					for j, s in m.intrus do
						if s == "actif" and racine(j) then
							table.insert(proies, racine(j).Position)
						end
					end
					local ou = proies[math.random(math.max(#proies, 1))]
					if ou then
						table.sort(lieux, function(a, b)
							return (a - ou).Magnitude < (b - ou).Magnitude
						end)
						ronde = lieux[math.random(math.min(3, #lieux))]
					end
				end
				if not ronde and CONFIG.Enchaine and passages[1] and math.random() < CONFIG.Enchaine.passage then
					ronde = passages[math.random(#passages)]
					if indice and t < indice[2] + 45 then -- une sortie, tout près de l'endroit où il a vu ou entendu quelqu'un
						local pres = table.clone(passages)
						table.sort(pres, function(a, b)
							return (a - indice[1]).Magnitude < (b - indice[1]).Magnitude
						end)
						ronde = pres[math.random(math.min(4, #pres))]
					end
				end
				ronde = ronde or jardin and math.random() < CONFIG.BotCerf.dehors and jardin[math.random(#jardin)] or #restes > 0 and tirage < 0.65 and restes[math.random(#restes)] or lieux[math.random(#lieux)]
			end
			local arrive = aller(ronde)
			if arrive ~= nil then
				guet = 1 + math.random() * 1.4
				ronde, pause = nil, t + (arrive and guet or 0.2)
				if arrive then
					balaie = h.CFrame.Rotation -- il s'arrête, il écoute, sa tête fait le tour de la pièce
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
			else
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
		local p = h.Position
		if p.Z > 97 or p.Z < LIMITE - 14 or math.abs(p.X) > 160 or p.Y < -60 then -- hors de la carte : on ne laisse personne dehors
			P.poser(joueur, CFrame.lookAlong(P.depart + V(0, 3.4, 0), -Vector3.zAxis), 1)
			return false
		end
		e.credit, e.sur = permis - fait, h.CFrame
		return true
	end

	---------------------------------------------------------------- Qui est le cerf ?

	-- Un tirage, et chacun voit sa chance d'avance : plus on attend son tour, plus elle monte. Un ticket passe devant tout le monde ; on ne l'est jamais deux fois de suite si on peut l'éviter.
	local function poids(e, numero)
		local attente = e.dernierCerf and math.min(numero - e.dernierCerf, 8) or 6
		return (attente - 1) * (e.preference == "cerf" and 3 or e.preference == "raton" and 0.25 or 1) * (e.passes and e.passes.chasseur and 2 or 1)
	end
	local function peser(joueurs, etats, numero)
		local parts, total, ticket = {}, 0, false
		for _, j in joueurs do
			ticket = ticket or (etats[j].stock.ticket or 0) > 0
		end
		for k, j in joueurs do
			parts[k] = ticket and (etats[j].stock.ticket or 0) <= 0 and 0 or poids(etats[j], numero) + (ticket and 1 or 0)
			total += parts[k]
		end
		for k in parts do
			parts[k] = total > 0 and parts[k] / total or 1 / #parts
		end
		return parts, ticket
	end
	function P.choisirCerf(joueurs, etats, numero, rng)
		local parts, tirage = peser(joueurs, etats, numero), rng:NextNumber()
		for k, p in parts do
			tirage -= p
			if tirage < 0 and p > 0 then
				return k
			end
		end
		return 1
	end
	-- Le tirage du chasseur, et ce que la roulette en montre : { gens = { { compte, nom, chance } … }, choisi }. Le compte 0 est l'ordinateur. Les chances sont les vraies.
	function P.tirage(joueurs, etats, numero, rng)
		local gens, parts, bot = {}, peser(joueurs, etats, numero), P.partDuBot(joueurs, etats)
		for k, j in joueurs do
			gens[k] = { j.UserId, j.DisplayName, math.round(parts[k] * (1 - bot) * 100) }
		end
		if bot > 0 then
			table.insert(gens, { 0, "L'ordinateur", math.round(bot * 100) })
		end
		local k = rng:NextNumber() < bot and #gens or P.choisirCerf(joueurs, etats, numero, rng)
		return joueurs[k] and k or nil, { gens = gens, choisi = k }
	end
	-- La part que garde l'ordinateur : tout si on est seul ; sinon un peu, quand personne ne demande le rôle. Jamais à cinq, il n'y a que quatre places de raton.
	function P.partDuBot(joueurs, etats)
		if #joueurs < 2 then -- seul : « Plutôt chasseur » le met contre une bande jouée par l'ordinateur
			local e = etats[joueurs[1]]
			return e and (e.preference == "cerf" or (e.stock.ticket or 0) > 0) and CONFIG.Complices.bande > 0 and 0 or 1
		end
		for _, j in joueurs do
			if etats[j].preference == "cerf" or (etats[j].stock.ticket or 0) > 0 then
				return 0
			end
		end
		return #joueurs < CONFIG.JoueursMax and CONFIG.BotCerf.chance or 0
	end
	function P.annoncerChances(joueurs, etats, numero) -- ce qu'affiche le hall : le même calcul que le tirage
		local parts, reste = peser(joueurs, etats, numero), 1 - P.partDuBot(joueurs, etats)
		for k, j in joueurs do
			j:SetAttribute("Chance", math.round(parts[k] * reste * 100))
		end
	end

	---------------------------------------------------------------- Vie de la manche

	local function sauter(joueur, part)
		local h = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
		if h then
			h.UseJumpPower, h.JumpHeight = false, CONFIG.Saut * part
		end
	end
	-- Le culot : `quoi`, une ligne de Config (Culot, Esquive). Renvoie faux si c'est trop tôt ou trop souvent.
	local function oser(joueur, quoi)
		local e, r, t = etat[joueur], CONFIG[quoi], os.clock()
		local d = e.culot[quoi] or { 0, 0 }
		if t < d[1] or d[2] >= r.max then
			return false
		end
		e.culot[quoi] = { t + r.repit, d[2] + 1 }
		o.gagner(joueur, r.pieces, quoi)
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
		local m = o.manche()
		local h, hp = racine(joueur), m and m.proprio and racine(m.proprio)
		if not (h and hp) or m.finie or m.intrus[joueur] ~= "actif" or etat[joueur].cache or os.clock() < m.reveil or m.proprio:GetAttribute("Embuscade") then
			return
		end
		local d = h.Position - hp.Position
		local filtre = CONFIG.rayon()
		filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { joueur.Character, m.proprio.Character }, true
		if d.Magnitude < CONFIG.Culot.portee and not workspace:Raycast(hp.Position + V(0, 1.6, 0), d - V(0, 1.6, 0), filtre) and oser(joueur, "Culot") then
			o.effetClient:FireClient(m.proprio, "leurre", h.Position)
		end
	end
	function P.esquiver(joueur, hp) -- la hache vient de passer sans le toucher
		local h, e = racine(joueur), etat[joueur]
		if h and (h.Position - hp).Magnitude < CONFIG.Esquive.portee and h.AssemblyLinearVelocity.Magnitude > 6 and oser(joueur, "Esquive") then
			e.endurance = math.min(e.endurance + CONFIG.Esquive.souffle, 100)
		end
	end
	function P.preparerJoueur(joueur, raton)
		local e = etat[joueur]
		e.tenu = 0
		joueur:SetAttribute("Portee", raton and talent(joueur, 4) + (joueur:GetAttribute("Outil") == "outil_haltere" and CONFIG.Aimant or 0) or nil) -- lu par le client, qui règle ses invites
		e.poche, e.ramasse, e.recharges, e.entrave, e.force, e.elan, e.invulnerable, e.v, e.trahi = 0, 0, {}, 0, 0, 0, 0, nil, nil
		e.vie, e.poursuite, e.nuit, e.fuite, e.avant, e.ici, e.flacon = CONFIG.Vies, 0, {}, 0, nil, nil, nil
		e.releves, e.sels, e.pris, e.prochaineCache, e.voixA = CONFIG.Releves, nil, nil, nil, 0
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
		joueur:SetAttribute("Poche", raton and 0 or nil)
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
		if not CONFIG.Conseils or type(j) == "table" or not (e and e.chargeOk and e.aides) or t < m.debut + 6 then
			return
		elseif s == "chasseur" then
			aider(j, "cadran", t > m.reveil + 10)
			aider(j, "cachette", t > m.reveil + 45)
		elseif s == "actif" and not e.cache then
			local aTerre = false
			for _, x in m.intrus do
				aTerre = aTerre or x == "aterre"
			end
			aider(j, "poursuite", t < (e.poursuite or 0))
			aider(j, "plonge", t < (e.poursuite or 0))
			aider(j, "proche", d < 40 and t > m.reveil)
			aider(j, "copain", aTerre)
			aider(j, "touche", e.vie < CONFIG.Vies)
			aider(j, "souffle", e.endurance < 5)
			aider(j, "lancer", j:GetAttribute("Projectile") ~= nil)
			aider(j, "sac", e.poche >= 60)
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
			for _, j in tous do
				o.effetClient:FireClient(j, "guide", tableau:GetAttribute("Contrat"))
			end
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
	function P.tic()
		local m, t = o.manche(), os.clock()
		for j in m.intrus do -- avant tout le reste : une pièce ne se ramasse pas depuis une position refusée
			P.controler(j)
		end
		if m.proprio then
			P.controler(m.proprio)
		end
		local hp = m.proprio and racine(m.proprio)
		if hp and t > (m.vision or m.reveil + CONFIG.Vision.delai) then
			P.voir(m, t)
		end
		pousser(m)
		local nage = hp ~= nil and P.dansEau(hp.Position, m)
		if nage ~= (m.nage or false) then
			m.nage = nage
			o.vitesseProprio()
		end
		local dt = math.min(t - (m.ticA or t), 1)
		m.ticA = t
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
				if not e.cache and t > (e.noteA or 0) then -- pour la vision du chasseur : où il était, et où il était juste avant
					e.avant, e.ici, e.noteA = e.ici, h.Position, t + 3
				end
				e.tenu += dt
				e.eau = P.dansEau(h.Position, m)
				local Q = CONFIG.Planque
				if Q and t > m.reveil then -- camper : la maison craque sous lui, et le dit au chasseur
					if not e.coin or ((h.Position - e.coin) * V(1, 0, 1)).Magnitude > Q.rayon or math.abs(h.Position.Y - e.coin.Y) > 8 then
						e.coin, e.craque, e.craquements = h.Position, t + Q.delai * (0.85 + math.random() * 0.3), 0
					elseif t > e.craque then
						e.craquements += 1
						e.craque = t + (e.craquements > 2 and Q.rythme[2] or Q.rythme[1]) * (0.8 + math.random() * 0.4)
						o.jouerSon("parquet", h.Position, 1.2)
						o.bruit(j, Q.portee)
						if e.craquements % 2 == 1 then
							o.effetClient:FireClient(j, "dire", "craque", 0.8)
						end
					end
				end
				-- La peur donne des jambes : il court, il s'éloigne d'un chasseur déjà parti. Une embuscade reste muette.
				local loin, va = hp and (h.Position - hp.Position) or V(0, 0, 0), h.AssemblyLinearVelocity * V(1, 0, 1)
				if hp and t > m.reveil and loin.Magnitude < CONFIG.Frisson.portee and math.abs(loin.Y) < 9 and va.Magnitude > 10 and va:Dot(loin) > 0 and j:GetAttribute("Allure") == "sprint" and not e.cache and not m.proprio:GetAttribute("Embuscade") then
					e.fuite = t + CONFIG.Frisson.reste
				end
				if CONFIG.CaptureDirecte and type(m.proprio) == "table" and hp and not (e.cache or m.gele) and t > math.max(m.reveil, m.sonne, m.occupe or 0) and (loin * V(1, 0, 1)).Magnitude < CONFIG.Contact and loin.Y > -4 and loin.Y < 9 then -- il le touche : c'est fini
					local filtre = CONFIG.rayon()
					filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { m.proprio.Character, j.Character }, true
					if not workspace:Raycast(hp.Position + V(0, math.max(loin.Y, 0), 0), h.Position - hp.Position - V(0, math.max(loin.Y, 0), 0), filtre) and P.degats(j, 9, hp.Position) then
						o.effetClient:FireClient(m.proprio, "frappe", true)
						continue
					end
				end
				-- Le frisson, par paliers, pour ne pas inonder le réseau.
				local peur = hp and not m.proprio:GetAttribute("Embuscade") and math.clamp((CONFIG.Frisson.portee - loin.Magnitude) / 20, 0, 1) or 0
				j:SetAttribute("Frisson", peur > 0 and math.ceil(peur * 5) / 5 or nil)
				j:SetAttribute("Fuite", t < (e.fuite or 0) and j:GetAttribute("Allure") == "sprint" or nil)
				local v = P.vitesse(j)
				if v ~= e.v then
					e.v = v
					o.vitesse(j, v)
				end
				if hp then
					local d = (h.Position - hp.Position).Magnitude
					if not e.cache then -- caché dans une armoire : il ne sent rien
						plusProche = math.min(plusProche, d)
					end
					-- Poursuite : tous deux courent, proches et au même étage. Elle retombe après trois secondes ; une embuscade reste muette.
					if d < 30 and not e.cache and math.abs(h.Position.Y - hp.Position.Y) < 9 and h.AssemblyLinearVelocity.Magnitude > 10 and hp.AssemblyLinearVelocity.Magnitude > 10 and not m.proprio:GetAttribute("Embuscade") then
						e.poursuite, m.poursuite = t + 3, t + 3
					end
				end
				P.conseiller(j, m, s, hp and (h.Position - hp.Position).Magnitude or math.huge)
				if type(j) == "table" and not e.cache then
					ramasser(j, h, m)
				end
			end
		end
		contrat(m, t)
		P.surprise(m, t)
		if m.proprio then
			P.conseiller(m.proprio, m, "chasseur", 0)
		end
		tableau:SetAttribute("Libres", libres)
		if m.proprio and m.proprio.Parent then
			m.proprio:SetAttribute("Poursuite", t < (m.poursuite or 0) or nil)
			m.proprio:SetAttribute("Proximite", plusProche < 14 and 3 or plusProche < 28 and 2 or plusProche < 48 and 1 or 0)
		end
	end

	-- Fin de manche : les corps à terre se relèvent, les poches se vident.
	function P.ranger(joueur)
		reveler(joueur)
		local e = etat[joueur]
		if e then
			e.poche, e.flacon = 0, nil
		end
		tableau:SetAttribute("Surprise", nil)
		if type(joueur) ~= "table" then
			sauter(joueur, 1)
		end
		for _, nom in { "Fuite", "Frisson", "Griffes", "Vie", "Statut", "Poche", "Embuscade", "EmbuscadeFin", "DeboutA", "Pose", "Reveil", "Poursuite", "Ombre", "Proximite", "Pieges", "Recharge1", "Recharge2", "Recharge3", "Recharge4", "Recharge5" } do
			joueur:SetAttribute(nom, nil)
		end
	end

	return P
end
