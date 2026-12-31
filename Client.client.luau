-- Trash Bandits — script client « Client » (StarterPlayer > StarterPlayerScripts, LocalScript)
-- Vue à la première personne, touches, animations, invites « E », grands moments (rôle, capture, aube) et mode spectateur.
-- Les deux HUD sont dans « Hud », les menus et la boutique dans « Menu ».
-- Le serveur décide de tout : ce script ne fait qu'afficher et envoyer des demandes.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera
joueur.AutoJumpEnabled = false -- sur téléphone, Roblox faisait sauter tout seul devant chaque meuble
local canal = ReplicatedStorage:WaitForChild("PasChezMoi")
local action, infos, effet = canal:WaitForChild("Action"), canal:WaitForChild("Infos"), canal:WaitForChild("Effet")
local ecran = joueur:WaitForChild("PlayerGui")

local UI = require(ReplicatedStorage:WaitForChild("Interface"))
local Catalogue = require(ReplicatedStorage:WaitForChild("Catalogue"))
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local rgb, son, animer, ecranGui, adapterA, cadre, arrondir, texte, bouton = UI.rgb, UI.son, UI.animer, UI.ecran, UI.adapter, UI.cadre, UI.arrondir, UI.texte, UI.bouton
local POLICE = UI.TITRE
local SANG, ROUILLE, MOUSSE = UI.C.SANG, UI.C.ROUILLE, UI.C.MOUSSE
local JAUNE, CUIR, FOND, NUIT = UI.C.JAUNE, UI.C.CUIR, UI.C.FOND, UI.C.NUIT
local OS, BLANC, ETEINT = UI.C.OS, UI.C.BLANC, UI.C.ETEINT
local ROUGE, ENCRE, PAPIER = rgb(214, 28, 34), rgb(18, 14, 20), rgb(250, 240, 222)

local function enPartie()
	return joueur:GetAttribute("EnPartie") == true
end
local function role()
	return joueur:GetAttribute("Role")
end
local SONS = { clic = 88442833509532, pieces = 93529351909119, choc = 1846887425, stinger = 1837950656, vent = 9114057128, grogne = 9114630281, os = 9119559518, couine = 9125994570, craquement = 9120830503, poursuite = 1841476877, moteur = 9125345489, klaxon = 9114402481, pneus = 9113661517, tintement = 9113849445, pas = 9120880067, siffle = 9120742710, prise = 9119669065 }

---------------------------------------------------------------- Mains et objets tenus

local function piece(taille, couleur, materiau, forme, parent)
	local p = Instance.new("Part")
	p.Size = taille
	p.Color = couleur
	p.Material = materiau or Enum.Material.SmoothPlastic
	p.Shape = forme or Enum.PartType.Block
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
	p.Parent = parent
	return p
end
local BOULE, CYLINDRE = Enum.PartType.Ball, Enum.PartType.Cylinder

-- Gerbes de particules, chez soi seulement. Un choc : un éclat très bref, qui se brise en traits vite freinés, puis des miettes (sources dans CREDITS.md).
-- { texture, nombre, vie, vitesse, tailles (début, milieu, fin), couleur, options }
local FUMEE, POINT = "rbxasset://textures/particles/smoke_main.dds", "rbxasset://textures/particles/sparkles_main.dds"
-- La fumée, « sang » et « debris » sont nos planches de seize images (CONFIG.Effets) ; à 0, l'image de Roblox.
local GERBES = {
	pas = { { FUMEE, 3, { 0.35, 0.7 }, { 1, 2.5 }, { 0.3, 0.9, 1.3 }, rgb(120, 108, 96), { voile = 0.72, frein = 3 } } },
	choc = {
		{ POINT, 1, { 0.12, 0.14 }, { 0, 0 }, { 0.6, 3, 0 }, rgb(255, 232, 190), { lueur = 1 } },
		{ POINT, 14, { 0.18, 0.34 }, { 26, 44 }, { 0.5, 0.35, 0 }, rgb(255, 206, 120), { lueur = 1, frein = 9, etire = 1.6 } },
		{ POINT, 8, { 0.5, 0.9 }, { 6, 13 }, { 0.22, 0.16, 0 }, rgb(214, 176, 124), { frein = 2, chute = -30 } },
	},
	mur = {
		{ FUMEE, 12, { 0.7, 1.4 }, { 5, 13 }, { 0.8, 2.6, 3.4 }, rgb(196, 186, 172), { voile = 0.5, frein = 4 } },
		{ "debris", 16, { 0.6, 1.1 }, { 12, 24 }, { 0.5, 0.5, 0.3 }, rgb(150, 104, 66), { frein = 1.5, chute = -45 } },
	},
	sang = { -- la hache a porté
		{ "sang", 3, { 0.4, 0.6 }, { 0.5, 3 }, { 1.6, 3, 3.6 }, rgb(118, 10, 8), { chute = -9, frein = 2 } },
		{ POINT, 9, { 0.4, 0.8 }, { 7, 16 }, { 0.17, 0.13, 0.04 }, rgb(96, 6, 6), { chute = -46, frein = 1 } },
	},
	corne = { { FUMEE, 2, { 0.5, 0.9 }, { 0.8, 2 }, { 0.3, 0.9, 1.2 }, rgb(126, 116, 104), { voile = 0.62, frein = 3 } } }, -- un sabot se pose
}
-- Le plafond qui s'effrite sous les pas du chasseur, l'haleine dans le froid (la sienne, puis la nôtre), l'eau d'une flaque.
GERBES.plafond = {
	{ FUMEE, 3, { 0.9, 1.6 }, { 0.3, 1 }, { 0.4, 1.4, 2 }, rgb(150, 140, 126), { voile = 0.7, frein = 2, chute = -3 } },
	{ "debris", 9, { 0.7, 1.1 }, { 0.5, 2 }, { 0.14, 0.14, 0.12 }, rgb(170, 150, 120), { chute = -26 } },
}
GERBES.buee = { { FUMEE, 3, { 0.7, 1.2 }, { 0.6, 1.4 }, { 0.2, 0.8, 1.3 }, rgb(200, 206, 216), { voile = 0.84, frein = 2 } } }
GERBES.haleine = { { FUMEE, 2, { 0.6, 1 }, { 0.2, 0.5 }, { 0.06, 0.2, 0.34 }, rgb(200, 206, 216), { voile = 0.9, frein = 2 } } }
GERBES.flaque = { { POINT, 7, { 0.2, 0.35 }, { 6, 10 }, { 0.16, 0.12, 0 }, rgb(170, 190, 214), { frein = 1, chute = -40 } } }
local reserves = {} -- quatre supports par gerbe, repris à tour de rôle : rien n'est créé pendant une poursuite
local function gerbe(nom, position)
	local r = reserves[nom]
	if not r then
		r = { rang = 0 }
		reserves[nom] = r
		for k = 1, 4 do
			local a = Instance.new("Attachment")
			a.Name, a.Parent = "Gerbe", workspace.Terrain
			r[k] = { a }
			for _, d in GERBES[nom] do
				local e, o = Instance.new("ParticleEmitter"), d[7]
				local cle = d[1] == FUMEE and "fumee" or d[1] ~= POINT and d[1]
				local planche = cle and CONFIG.Effets[cle] > 0
				e.Enabled, e.Texture = false, planche and "rbxassetid://" .. CONFIG.Effets[cle] or d[1] == FUMEE and FUMEE or POINT
				local ampleur = planche and cle == "fumee" and 1.9 or 1 -- la bouffée n'occupe que la moitié de sa case
				if planche then
					e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
					if cle == "debris" then -- seize éclats différents : chacun garde le sien et tournoie
						e.FlipbookMode, e.FlipbookFramerate, e.FlipbookStartRandom = Enum.ParticleFlipbookMode.Loop, NumberRange.new(0), true
						e.RotSpeed = NumberRange.new(-420, 420)
					end
				end
				e.Lifetime, e.Speed = NumberRange.new(d[3][1], d[3][2]), NumberRange.new(d[4][1], d[4][2])
				e.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, d[5][1] * ampleur), NumberSequenceKeypoint.new(0.35, d[5][2] * ampleur), NumberSequenceKeypoint.new(1, d[5][3] * ampleur) })
				e.Color = ColorSequence.new(d[6])
				e.Transparency = NumberSequence.new(o.voile or 0, o.voile and 1 or 0)
				e.LightEmission, e.LightInfluence = o.lueur or 0, o.lueur and 0 or 1
				e.Drag, e.Acceleration = o.frein or 0, Vector3.new(0, o.chute or 0, 0)
				e.SpreadAngle, e.Rotation = Vector2.new(180, 180), NumberRange.new(0, 360)
				if o.etire then -- un trait dans le sens de sa course
					e.Orientation, e.Squash, e.Rotation = Enum.ParticleOrientation.VelocityParallel, NumberSequence.new(o.etire), NumberRange.new(0)
				end
				e.Parent = a
				table.insert(r[k], e)
			end
		end
	end
	r.rang = r.rang % 4 + 1
	local support = r[r.rang]
	support[1].WorldPosition = position
	for k, d in GERBES[nom] do
		support[k + 1]:Emit(UserInputService.PreferredInput == Enum.PreferredInput.Touch and math.ceil(d[2] / 2) or d[2])
	end
end

-- Pas de lampe : l'œil s'habitue. Une lueur froide et faible suit la caméra, sans ombre, juste de quoi voir où l'on met les pieds.
local support = piece(Vector3.one * 0.2, PAPIER, nil, nil, camera)
support.Transparency = 1
local lueur = Instance.new("PointLight")
lueur.Range, lueur.Brightness, lueur.Color, lueur.Shadows, lueur.Parent = 24, 0.5, rgb(196, 208, 236), false, support

-- Chaque modèle tenu en main : { taille, couleur, décalage, matériau, forme }. L'avant est -Z.
local TOURNE = CFrame.Angles(0, math.rad(90), 0)
local PEAU = rgb(240, 200, 170)
local MAINS = {
	poing = {
		{ Vector3.new(1.9, 0.62, 0.62), ENCRE, CFrame.new(0, 0, 0.9) * TOURNE, Enum.Material.Fabric, CYLINDRE },
		{ Vector3.one * 0.74, ENCRE, CFrame.new(0, 0, 0.1), Enum.Material.Fabric, BOULE },
		{ Vector3.one * 0.8, PEAU, CFrame.new(0, 0, -0.35), nil, BOULE },
		{ Vector3.new(0.3, 0.3, 0.5), PEAU, CFrame.new(-0.3, 0.2, -0.45), nil, BOULE },
	},
	poele = {
		{ Vector3.new(2, 0.7, 0.7), rgb(134, 30, 46), CFrame.new(0, -0.5, 1) * TOURNE, Enum.Material.Fabric, CYLINDRE },
		{ Vector3.one * 0.9, PEAU, CFrame.new(0, -0.4, 0), nil, BOULE },
		{ Vector3.new(0.3, 1.6, 0.3), rgb(120, 70, 40), CFrame.new(0, 0.5, 0), Enum.Material.Wood },
		{ Vector3.new(0.3, 2.2, 2.2), rgb(40, 38, 48), CFrame.new(0, 2.3, 0) * TOURNE, Enum.Material.Metal, CYLINDRE },
	},
	arme = {
		{ Vector3.new(2, 0.7, 0.7), ENCRE, CFrame.new(0, -0.5, 1) * TOURNE, Enum.Material.Fabric, CYLINDRE },
		{ Vector3.one * 0.9, PEAU, CFrame.new(0, -0.4, 0), nil, BOULE },
	},
}
local TENUS = { "Vase", "Casserole", "Canard", "Reveil", "Citrouille", "Pistolet", "Taser", "Batte", "Extincteur" }
for _, nom in TENUS do -- la main seule : l'objet vient de VRAIS
	MAINS[nom] = { { Vector3.one * 0.85, PEAU, CFrame.new(0, -0.25, 0.1), nil, BOULE }, { Vector3.new(1.8, 0.62, 0.62), ENCRE, CFrame.new(0, -0.35, 1.2) * TOURNE, Enum.Material.Fabric, CYLINDRE } }
end
local manches, gants = {}, {} -- repeintes aux couleurs du skin porté
local EFFETS = { manches = {} }
local GRANDES = 0.7 -- les bras à l'écran, face à ceux du corps
local corps = ReplicatedStorage:WaitForChild("PortraitsPasChezMoi", 20)
local membres = corps and corps:WaitForChild("mains", 5)
local pattes = membres and membres:WaitForChild("Details", 3)
local VRAIS = { -- modèles détaillés tenus à la place des pièces simples
	arme = { "Hache", CFrame.new(0, 1.1, 0) * CFrame.Angles(0, math.rad(-90), 0) },
	Vase = { "Vase", CFrame.new(0, 0.75, -0.3) },
	Casserole = { "Casserole", CFrame.new(0, 0.6, -0.3) * CFrame.Angles(0, math.rad(-60), 0) },
	Canard = { "Canard", CFrame.new(0, 0.6, -0.3) * CFrame.Angles(0, math.rad(200), 0) },
	Reveil = { "Reveil", CFrame.new(0, 0.75, -0.35) * CFrame.Angles(0, math.rad(170), 0) },
	Citrouille = { "Citrouille", CFrame.new(0, 0.65, -0.35) * CFrame.Angles(0, math.rad(20), 0) },
	Pistolet = { "Pistolet", CFrame.new(0, 0.5, -0.3) }, Taser = { "Taser", CFrame.new(0, 0.5, -0.3) }, Batte = { "Batte", CFrame.new(0, 1.4, 0) }, Extincteur = { "Extincteur", CFrame.new(0, 0.5, -0.4) },
}
local function modele(nom, gauche)
	local parts = {}
	local function ajouter(p, cf, transparence)
		table.insert(parts, { p, cf, transparence })
	end
	-- Le gant, le poignet et la manche du survivant, à leur vraie place les uns par rapport aux autres : c'est ce qu'on voit le plus de soi.
	local cote, zero = gauche and "Left" or "Right", nil
	for _, q in nom ~= "arme" and nom ~= "poele" and pattes and pattes:GetChildren() or {} do
		zero = q:GetAttribute("Patte") == cote .. "Hand" and q.CFrame.Position - Vector3.new(0, 0.55, 0) or zero
	end
	for _, q in zero and pattes:GetChildren() or {} do
		local membre_ = q:GetAttribute("Patte")
		if membre_ and membre_:sub(1, #cote) == cote then
			local p, tour = q:Clone(), q:GetAttribute("Tour")
			for _, w in p:GetChildren() do
				if w:IsA("WeldConstraint") then
					w:Destroy()
				end
			end
			p.Anchored, p.CastShadow, p.Size, p.Parent = true, false, q.Size * GRANDES, camera
			ajouter(p, CFrame.new(0, nom == "poing" and 0 or -0.2, nom == "poing" and -0.35 or 0.1) * CFrame.Angles(math.rad(nom == "poing" and 84 or 70), 0, 0) * (tour + (q.CFrame.Position - zero) * GRANDES), p.Transparency)
			table.insert(EFFETS.manches, { parts[#parts], membre_, q.Name })
		end
	end
	-- Vraie main et vrai avant-bras (ceux des personnages), doigts vers l'avant.
	local function membre(nomMembre, taille, cf, liste, matiere)
		local p = membres[(gauche and "Left" or "Right") .. nomMembre]
		p = p:Clone()
		p:ClearAllChildren()
		p.Material, p.Size = matiere, taille
		if p:IsA("MeshPart") then -- une simple Part n'a pas de TextureID : l'écrire arrêtait tout ce script (versions 88 à 94)
			p.TextureID = ""
		end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = camera
		ajouter(p, cf * CFrame.Angles(math.rad(90), 0, 0) * (p:GetAttribute("Tour") or CFrame.identity)) -- le demi-tour de l'import, rendu
		table.insert(liste, p)
	end
	for k, d in zero and {} or MAINS[nom] do
		local manche = d[2] == ENCRE or k == 1 and nom == "poele"
		if membres and d[2] == PEAU then
			if d[1].X > 0.7 then
				membre("Hand", Vector3.new(0.5, 1.05, 0.62), d[3] * CFrame.new(0, 0, -0.1), gants, Enum.Material.SmoothPlastic)
			end
		elseif membres and manche then
			if d[5] == CYLINDRE then
				membre("LowerArm", Vector3.new(0.74, 1.9, 0.8), CFrame.new(d[3].Position), manches, Enum.Material.SmoothPlastic)
			end
		elseif not VRAIS[nom] then
			ajouter(piece(d[1], d[2], d[4], d[5], camera), d[3], d[6])
		end
	end
	local vrai = corps and VRAIS[nom] and corps:FindFirstChild(VRAIS[nom][1])
	if vrai then
		local copie = vrai:Clone()
		copie:PivotTo(VRAIS[nom][2])
		for _, p in copie:GetDescendants() do
			if p:IsA("BasePart") then
				p.CastShadow, p.Anchored, p.CanCollide = false, true, false
				ajouter(p, p.CFrame, p.Transparency)
			end
		end
		copie.Parent = camera
	end
	return function(cf) -- nil = caché
		for _, p in parts do
			p[1].Transparency = cf and (p[3] or 0) or 1
			if cf then
				p[1].CFrame = cf * p[2]
			end
		end
	end
end
-- L'arme à l'écran pendant qu'elle sert : `k` va de 0 (le clic) à 1 (elle revient au repos).
function EFFETS.elan(nom, k)
	if k >= 1 then
		return CFrame.identity
	end
	local function de(a, b)
		local x = math.clamp((k - a) / (b - a), 0, 1)
		return x * x * (3 - 2 * x)
	end
	local fin = 1 - de(0.6, 1)
	if nom == "Batte" then -- elle recule sur l'épaule, puis traverse tout l'écran
		local a, f = de(0, 0.18) * (1 - de(0.18, 0.42)), de(0.18, 0.42) * fin
		return CFrame.new(0.5 * a - 2.3 * f, 0.7 * a + 0.35 * f, 0.4 * a - 0.7 * f) * CFrame.Angles(math.rad(28 * a - 62 * f), math.rad(-34 * a + 30 * f), math.rad(-30 * a + 66 * f))
	elseif nom == "Pistolet" then -- il saute dans la main, et retombe
		local f = de(0, 0.07) * (1 - de(0.1, 0.55))
		return CFrame.new(-0.35 * fin, 0.35 * fin + 0.18 * f, 0.5 * f) * CFrame.Angles(math.rad(30 * f), math.rad(6 * fin), 0)
	elseif nom == "Taser" or nom == "Extincteur" then -- tendu, et secoué tant que ça crache
		local f, n = de(0, 0.1) * fin, os.clock() * 40
		return CFrame.new(-0.4 * f + math.noise(n, 1) * 0.07 * f, 0.3 * f + math.noise(n, 2) * 0.07 * f, -0.5 * f) * CFrame.Angles(math.rad(-4 * f), math.rad(8 * f), math.rad(math.noise(n, 3) * 5 * f))
	end
	return CFrame.new(-0.4 * math.sin(k * math.pi), 0.6 * math.sin(k * math.pi), -0.9 * math.sin(k * math.pi))
end
-- Un chasseur voit ses deux vraies mains, avant-bras compris, tendues devant lui. EFFETS.griffer(place gauche, place droite) les pose ; rien : cachées.
function MAINS.ganter(double)
	for _, l in EFFETS.griffes or {} do
		for _, q in l do
			q[1]:Destroy()
		end
	end
	EFFETS.griffes = nil
	if double:GetAttribute("Role") ~= "proprio" then
		return
	end
	local repos = double:Clone()
	CONFIG.articuler(repos)(CFrame.identity, {}) -- debout, bras pendants : les mains vont vers le bas
	local mains = { Left = {}, Right = {} }
	for cote, l in mains do
		local paume = nil
		for _, q in repos.Details:GetChildren() do
			paume = q:GetAttribute("Membre") == cote .. "Hand" and q or paume
		end
		for _, q in paume and repos.Details:GetChildren() or {} do
			local membre = q:GetAttribute("Membre")
			if membre == cote .. "Hand" or membre == cote .. "LowerArm" then
				local p = q:Clone()
				for _, w in p:GetChildren() do
					if w:IsA("WeldConstraint") then
						w:Destroy()
					end
				end
				p.Anchored, p.CastShadow, p.CanCollide, p.CanQuery, p.LocalTransparencyModifier, p.Parent = true, false, false, false, 0, camera
				table.insert(l, { p, CFrame.new(-paume.Position) * q.CFrame, p.Transparency })
			end
		end
	end
	repos:Destroy()
	EFFETS.griffes = mains
end
function EFFETS.griffer(gauche, droite)
	for cote, l in EFFETS.griffes or {} do
		local cf = cote == "Left" and gauche or cote == "Right" and droite or nil
		for _, q in l do
			q[1].Transparency = cf and q[3] or 1
			if cf then
				q[1].CFrame = cf * q[2]
			end
		end
	end
end
-- Ses manches et ses gants à l'écran prennent la matière et les poignets de la combinaison qu'il porte.
function EFFETS.enfiler()
	local corps_ = joueur.Character and joueur.Character:FindFirstChild("Deguisement")
	corps_ = corps_ and corps_:FindFirstChild("Corps")
	local vrais = {}
	for _, q in corps_ and corps_:FindFirstChild("Details") and corps_.Details:GetChildren() or {} do
		if q:GetAttribute("Patte") then
			vrais[q:GetAttribute("Patte") .. q.Name] = q
		end
	end
	for _, m in EFFETS.manches do
		local p, vrai = m[1][1], vrais[m[2] .. m[3]]
		if vrai then
			p.Color, p.TextureID = vrai.Color, vrai.TextureID
			m[1][3] = vrai:GetAttribute("Main") or vrai:GetAttribute("Avant") or vrai.Transparency
			local vieille, neuve = p:FindFirstChildOfClass("SurfaceAppearance"), vrai:FindFirstChildOfClass("SurfaceAppearance")
			if vieille then
				vieille:Destroy()
			end
			if neuve then
				neuve:Clone().Parent = p
			end
			p:SetAttribute("Relief", vrai:GetAttribute("Relief"))
			p:AddTag("Relief")
		end
	end
end
local poingGauche, poingDroit, arme = modele("poing", true), modele("poing"), modele("arme")
local poele = modele("poele")
local lances = {} -- ce qu'on tient avant de le lancer
for _, nom in TENUS do
	lances[nom] = modele(nom)
end
if corps then
	corps.ChildAdded:Connect(function(m) -- l'arme sculptée est arrivée : elle remplace les blocs
		if lances[m.Name] then
			task.wait(0.2)
			lances[m.Name](nil)
			lances[m.Name] = modele(m.Name)
		end
	end)
end

-- Battements de cœur qui montent quand le propriétaire approche (suit le bord rouge).
local coeur = Instance.new("Sound")
coeur.SoundGroup = UI.effets
coeur.SoundId = "rbxassetid://9043365842"
coeur.Looped = true
coeur.Volume = 0
coeur.Parent = script
coeur:Play()

-- Dedans : couleurs froides et contrastées. Sur la place : rien, plein soleil.
local filtre = Instance.new("ColorCorrectionEffect")
filtre.Name = "Interieur"
filtre.Parent = Lighting

---------------------------------------------------------------- Gestes du cerf : des angles posés sur les articulations, par-dessus l'animation

local function A(x, y, z)
	return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
end
-- Jambes pliées de `a` degrés : le bassin descend juste assez pour que les pieds restent au sol.
local function plier(p, a, bassin)
	p.Root = CFrame.new(0, -2.29 * (1 - math.cos(math.rad(a))), 0) * (bassin or CFrame.identity)
	for _, c in { "Left", "Right" } do
		p[c .. "Hip"], p[c .. "Knee"], p[c .. "Ankle"] = A(a), A(-2 * a), A(a)
	end
	return p
end
-- { durée, angles à l'instant t, décalage de l'arme à la première personne }. Bras et cuisse : + = vers l'avant ; buste et tête : - = vers l'avant.
local POSES = {
	mue = { 3.4, function(t) -- il tousse, puis quatre cassures : à chacune le corps part dans une autre position, et ne revient pas (DEHORS.muer)
		local k = 0
		for n, a in ipairs(CONFIG.Mue) do
			k = t >= a and n or k
		end
		local function etape(n)
			if n == 0 then -- plié sur son ventre, une main à la gorge
				local q = math.clamp(t / 0.5, 0, 1)
				local toux = math.max(math.sin(t * 13), 0) * 9 * q
				return { Waist = A(-34 * q - toux), Neck = A(-18 * q - toux), LeftShoulder = A(42 * q, 0, 22 * q), LeftElbow = A(104 * q), RightShoulder = A(96 * q, 0, 16 * q), RightElbow = A(128 * q) }
			elseif n == 1 then -- cambré en arrière, les bras en croix
				return plier({ Waist = A(34), Neck = A(46), LeftShoulder = A(-10, 0, -84), RightShoulder = A(-10, 0, 84), LeftElbow = A(24), RightElbow = A(24) }, 12)
			elseif n == 2 then -- plié en deux, il se tient le crâne
				return plier({ Waist = A(-52, 10), Neck = A(-26), LeftShoulder = A(138, 0, 20), RightShoulder = A(138, 0, -20), LeftElbow = A(112), RightElbow = A(112) }, 30)
			elseif n == 3 then -- un bras tiré vers le ciel, l'autre pend : il est déjà trop grand
				return plier({ Waist = A(18, -24, 14), Neck = A(24, 40, -20), LeftShoulder = CFrame.new(0, -0.2, 0) * A(168, 0, -16), RightShoulder = CFrame.new(0, -0.2, 0) * A(-24, 0, 34), LeftElbow = A(8), RightElbow = A(30) }, 18)
			end
			return plier({ Waist = A(-88), Neck = A(-34), LeftShoulder = CFrame.new(0, -0.2, 0) * A(74, 0, 26), RightShoulder = CFrame.new(0, -0.2, 0) * A(74, 0, -26), LeftElbow = A(122), RightElbow = A(122) }, 74) -- à genoux, plus rien ne bouge
		end
		local p = etape(k)
		if k > 0 then -- il y va d'un coup sec, un peu trop loin, puis tremble à peine : chaque pose se lit
			local depuis = t - CONFIG.Mue[k]
			local u, avant = math.clamp(depuis / 0.16, 0, 1) * (1 + 0.1 * math.max(1 - depuis / 0.3, 0)), etape(k - 1)
			for nom, cf in p do
				p[nom] = (avant[nom] or CFrame.identity):Lerp(cf, u)
			end
			local n = k == 4 and 0.9 or 1.5
			for q, nom in { "Waist", "Neck", "LeftShoulder", "RightShoulder" } do
				p[nom] *= A(math.noise(t * 23, q) * n * 2, math.noise(t * 19, q + 9) * n * 2, 0)
			end
		end
		return p
	end },
	eveil = { 2.7, function(t) -- la bête est là, roulée en boule dans le noir ; elle se déplie d'un coup, hurle, bras ouverts, puis se tasse
		local u = math.clamp((t - 0.55) / 0.22, 0, 1)
		u = 1 - (1 - u) ^ 3
		local bas, fin = 1 - u, math.clamp((t - 2) / 0.6, 0, 1)
		local cri = u * (1 - fin * fin * (3 - 2 * fin))
		local v = cri * (UI.secousses and 1 or 0.3)
		return plier({
			Waist = A(-84 * bas + 26 * cri - 12 * fin + math.sin(t * 41) * 2 * v), Neck = A(-30 * bas + 34 * cri + math.sin(t * 53) * 5 * v, math.sin(t * 37) * 6 * v),
			LeftShoulder = A(112 * bas - 26 * cri, 0, 24 * bas - 78 * cri), RightShoulder = A(112 * bas - 26 * cri, 0, -24 * bas + 78 * cri),
			LeftElbow = A(124 * bas + 38 * cri), RightElbow = A(124 * bas + 38 * cri),
		}, 58 * bas + 12 * cri)
	end },
	flair = { 1.3, function(t) -- le museau en l'air, une main en coupe derrière l'oreille, il balaie la pièce
		return { Waist = A(-14, math.sin(t * 5) * 16), Neck = A(20 + math.sin(t * 30) * 5, math.sin(t * 5) * 30), LeftShoulder = A(35, 0, -75), LeftElbow = A(125) }
	end, CFrame.new(0.4, -1, 0.3) },
	eternue = { 1.3, function(t) -- rien à sentir, sauf la poussière : ah… ah… TCHOUM
		if t < 0.75 then
			local k = t / 0.75 + math.sin(t * 25) * 0.06
			return { Waist = A(16 * k), Neck = A(30 * k), LeftShoulder = A(50 * k, 0, -40 * k), LeftElbow = A(110 * k) }
		end
		local k = 1 - (t - 0.75) / 0.8
		return { Waist = A(-58 * k), Neck = A(-34 * k), LeftShoulder = A(-50 * k, 0, -35 * k), LeftElbow = A(10), RightShoulder = A(-40 * k, 0, 30 * k) }
	end, CFrame.new(0.2, -0.7, 0) * A(-20) },
	charge = { 1.2, function(t) -- tête baissée, les bois devant, les bras rejetés en arrière
		return { Waist = A(-48, 0, math.sin(t * 24) * 4), Neck = A(-26), LeftShoulder = A(-50, 0, -28), RightShoulder = A(-50, 0, 28), LeftElbow = A(25), RightElbow = A(25) }
	end, CFrame.new(0.7, -0.5, 0.9) * A(0, 0, -45) },
	piege = { 0.9, function(t) -- accroupi, il appuie des deux mains sur le ressort
		local appui = math.sin(math.min(t / 0.5, 1) * math.pi) * 14
		return plier({ Waist = A(-42 - appui), Neck = A(12), LeftShoulder = A(72 + appui, 0, 16), RightShoulder = A(72 + appui, 0, -16), LeftElbow = A(18), RightElbow = A(18) }, 58)
	end, CFrame.new(-0.7, -1.8, 0) * A(-45) },
	cadenas = { 1, function(t) -- il croise la chaîne, puis tire un grand coup
		local tire = math.clamp((t - 0.45) / 0.15, 0, 1)
		return { Waist = A(-16 + tire * 30), Neck = A(-6), LeftShoulder = A(78 - tire * 30, 0, 34 - tire * 60), RightShoulder = A(78 - tire * 30, 0, -34 + tire * 60), LeftElbow = A(20 + tire * 75), RightElbow = A(20 + tire * 75) }
	end, CFrame.new(0.3, -1.1, 0.5) * A(0, 0, -20) },
	embuscade = { 1.2, function(t) -- il se tasse et se cache derrière ses mains
		return plier({ Waist = A(-30), Neck = A(-4, math.sin(t * 4) * 14), LeftShoulder = A(74, 0, 26), RightShoulder = A(74, 0, -26), LeftElbow = A(105), RightElbow = A(105) }, 34)
	end, CFrame.new(-0.9, 0.5, 0.5) * A(15, 0, 28) },
	statue = { 10, function(t) -- pendu à ses fils : les coudes hauts, les mains qui tombent. Il oscille à peine, et sa tête finit toujours par pencher vers toi
		local p, k = {}, math.sin(t * 1.1)
		for _, nom in { "Root", "LeftHip", "RightHip", "LeftKnee", "RightKnee", "LeftAnkle", "RightAnkle" } do
			p[nom] = CFrame.identity
		end
		p.Waist, p.Neck = A(-9, k * 3, k * 2.5), A(-12, 0, 14 + math.min(t, 6) * 2 - k * 4)
		p.LeftShoulder, p.RightShoulder = A(20, 0, -58 - k * 3), A(20, 0, 58 - k * 3)
		p.LeftElbow, p.RightElbow, p.LeftWrist = A(78 + k * 4), A(78 - k * 4), A(-62 + k * 8)
		return p
	end },
	mur = { 1.4, function(t) -- les bois plantés dans le mur : il pousse, il tire, il pédale… plop
		if t < 1 then
			local tire = math.abs(math.sin(t * 9))
			return { Root = CFrame.new(0, 0, tire * 0.35), Waist = A(-62 + tire * 10), Neck = A(-22), LeftShoulder = A(135 - tire * 25, 0, -18), RightShoulder = A(135 - tire * 25, 0, 18), LeftElbow = A(tire * 40), RightElbow = A(tire * 40),
				LeftHip = A(math.sin(t * 18) * 35), RightHip = A(-math.sin(t * 18) * 35), LeftKnee = A(-30), RightKnee = A(-30) }
		end
		local k = math.sin((t - 1) / 0.4 * math.pi)
		return { Root = CFrame.new(0, k * 0.8, 0), Waist = A(24 * k), Neck = A(26 * k), LeftShoulder = A(20, 0, -115 * k), RightShoulder = A(20, 0, 115 * k), LeftHip = A(45 * k), RightHip = A(20 * k), LeftKnee = A(-50 * k), RightKnee = A(-70 * k) }
	end, CFrame.new(0.8, -1.4, 0) * A(0, 0, -70) },
	prise = { 1.1, function(t) -- il soulève le raton par le col, le secoue, et le jette par-dessus l'épaule
		local jete = math.clamp((t - 0.7) / 0.15, 0, 1)
		return { Waist = A(-10 + jete * 22, jete * 25), Neck = A(6), LeftShoulder = A(92 + jete * 80, 0, 6 + math.sin(t * 26) * 7 * (1 - jete)), LeftElbow = A(18 + jete * 50) }
	end, CFrame.new(0.5, -1.2, 0) },
	mort_gorge = { UI.MORTS.gorge.monde, function(t, c)
		return UI.epier(UI.MORTS.gorge, t, c)
	end }, -- les mises à mort (UI.MORTS)
	mort_lancer = { UI.MORTS.lancer.monde, function(t, c)
		return UI.epier(UI.MORTS.lancer, t, c)
	end },
	mort_ombre = { UI.MORTS.ombre.monde, function(t, c)
		return UI.epier(UI.MORTS.ombre, t, c)
	end },
	victoire = { math.huge, UI.triompher },
	boude = { math.huge, function(t) -- en cage : bras croisés, il tape du pied et fait non de la tête
		return { Waist = A(-8), Neck = A(-16, math.sin(t * 2.2) * 26), LeftShoulder = A(42, 0, 30), RightShoulder = A(52, 0, -30), LeftElbow = A(96), RightElbow = A(88), RightAnkle = A(math.max(math.sin(t * 9), 0) * 24) }
	end },
	pleure = { math.huge, UI.pleurer },
}
-- Les danses de la bande, à 120 battements par minute : (temps, corps) -> angles. Tous sur le même temps, et le même refrain toutes les quatre mesures.
local function flechir(p, c, a, bassin)
	p.Root = CFrame.new(0, -(c.l1 + c.l2) * (1 - math.cos(math.rad(a))), 0) * (bassin or CFrame.identity)
	for _, cote in { "Left", "Right" } do
		p[cote .. "Hip"], p[cote .. "Knee"], p[cote .. "Ankle"] = A(a), A(-2 * a), A(a)
	end
	return p
end
local DANSES = {
	function(u, c) -- l'essuie-glace : les deux bras en l'air, d'un côté puis de l'autre
		local b = math.sin(u * math.pi / 2)
		return flechir({ Waist = A(0, 0, b * 17), Neck = A(6, 0, -b * 14), LeftShoulder = A(8, 0, -150 + b * 24), RightShoulder = A(8, 0, 150 + b * 24), LeftElbow = A(14), RightElbow = A(14) }, c, 10 + 16 * math.abs(b), A(0, b * 10, b * 7))
	end,
	function(u, c) -- le moulinet : les poings tournent l'un autour de l'autre, un genou puis l'autre
		local b, r = math.sin(u * math.pi), u * math.pi * 3
		local p = flechir({ Waist = A(-14, b * 12), Neck = A(8, -b * 16) }, c, 16)
		p.LeftShoulder, p.RightShoulder = A(52 + math.sin(r) * 16, 0, 20), A(52 - math.sin(r) * 16, 0, -20)
		p.LeftElbow, p.RightElbow = A(78 + math.cos(r) * 18), A(78 - math.cos(r) * 18)
		local cote = b > 0 and "Left" or "Right"
		p[cote .. "Hip"], p[cote .. "Knee"] = A(16 + math.abs(b) * 58), A(-32 - math.abs(b) * 60)
		return p
	end,
	function(u, c) -- le twist : les hanches d'un côté, les épaules de l'autre
		local b = math.sin(u * math.pi)
		return flechir({ Waist = A(-6, -b * 52), Neck = A(4, b * 26), LeftShoulder = A(34 + b * 34, 0, -22), RightShoulder = A(34 - b * 34, 0, 22), LeftElbow = A(74), RightElbow = A(74) }, c, 22 + 10 * math.cos(u * math.pi / 2), A(0, b * 32))
	end,
	function(u, c) -- la toupie : un bras au plafond, l'autre sur la hanche, et un tour complet tous les huit temps
		local b, tour = math.abs(math.sin(u * math.pi / 2)), math.clamp((u % 8 - 6) / 1.6, 0, 1) * 360
		return flechir({ Waist = A(-4, 0, b * 10), Neck = A(12), LeftShoulder = A(16, 0, -(148 + b * 14)), LeftElbow = A(6), RightShoulder = A(-18, 0, 48), RightElbow = A(92) }, c, 8 + 18 * b, A(0, tour))
	end,
}
-- Emotes à nous (Catalogue : geste = …), jouées jusqu'au premier pas.
function DANSES.triste(t, c) -- les poings dans les yeux, un sanglot par seconde
	local s = math.max(0, math.sin(t * 6.3)) ^ 2
	local f = math.sin(t * 9) * 7
	return flechir({ Waist = A(-14 - s * 9), Neck = A(-16 + s * 10, 0, math.sin(t * 1.3) * 7), LeftShoulder = A(84 + f, 0, 34), RightShoulder = A(84 - f, 0, -34), LeftElbow = A(74), RightElbow = A(74) }, c, 12 + s * 14)
end
function DANSES.tremousse(t, c) -- tout le corps s'ébroue comme un chien mouillé, les bras en ailes de pingouin
	local s, b = math.sin(t * 15), math.abs(math.sin(t * 7.5))
	return flechir({ Waist = A(-4, -s * 24, s * 9), Neck = A(8, s * 20, -s * 10), LeftShoulder = A(0, 0, -34 - b * 34), RightShoulder = A(0, 0, 34 + b * 34), LeftElbow = A(18), RightElbow = A(18) }, c, 14 + 12 * b, A(0, s * 20, -s * 7))
end
-- Démarches achetées : elles changent les angles, jamais la vitesse. `s` et `k` : où en est le pas ; `pas` : 0 à l'arrêt, 1 en marche.
local function jambes(p, c, angles, bassin, saut) -- { hanche, genou, cheville, écart } à gauche puis à droite ; le corps se cale sur la jambe la plus longue
	local bas = 0
	for n, nom in { "Left", "Right" } do
		local q = angles[n]
		p[nom .. "Hip"], p[nom .. "Knee"], p[nom .. "Ankle"] = A(q[1], 0, q[4] or 0), A(-q[2]), A(q[3] or q[2] - q[1])
		bas = math.max(bas, c.l1 * math.cos(math.rad(q[1])) + c.l2 * math.cos(math.rad(q[1] - q[2])))
	end
	p.Root = CFrame.new(0, bas - c.l1 - c.l2 + (saut or 0), 0) * bassin
end
DANSES.allures = {
	pointe = function(p, c, s, k, pas, t) -- dressé sur les orteils, penché en avant, les genoux jusqu'au menton
		local function jambe(sens)
			local leve = math.max(k * sens, 0) * pas
			local h = 6 + s * sens * 16 * pas + leve * 46
			return { h, 10 + leve * 86, 10 + leve * 86 - h - 38 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, A(0, 0, k * 3 * pas), 0.22 + math.abs(k) * 0.08 * pas)
		p.Waist, p.Neck = A(-24 - math.abs(s) * 5 * pas, -s * 7 * pas), A(20, math.sin(t * 1.1) * 16 * (1 - pas * 0.6))
		p.LeftShoulder, p.RightShoulder = A(74 + s * 10 * pas, 0, -8), A(74 - s * 10 * pas, 0, 8)
		p.LeftElbow, p.RightElbow = A(82 + math.sin(t * 6) * 5), A(82 - math.sin(t * 6) * 5)
	end,
	lourd = function(p, c, s, k, pas, t) -- écrasé sous une armoire que personne ne voit
		local b = k * pas + math.sin(t * 1.6) * 0.3 * (1 - pas)
		local function jambe(sens)
			return { 22 + s * sens * 18 * pas, 40 + math.max(k * sens, 0) * 26 * pas, nil, -sens * 7 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, CFrame.new(b * 0.22, 0, 0) * A(0, s * 6 * pas, -b * 9))
		p.Waist, p.Neck = A(-24, -s * 6 * pas, -b * 13), A(12, 0, b * 14)
		p.LeftShoulder, p.RightShoulder = A(138 + b * 5, 0, -16), A(138 - b * 5, 0, 16)
		p.LeftElbow, p.RightElbow = A(62), A(62)
	end,
	pantin = function(p, c, s, k, pas, t) -- des pas secs : l'angle claque d'un bout à l'autre
		local sec = math.clamp(s * 3.2, -1, 1) * pas
		local tic = math.clamp(math.sin(t * 1.4) * 9, -1, 1) * (1 - pas)
		jambes(p, c, { { sec * 17, 0 }, { -sec * 17, 0 } }, A(0, sec * 7, math.clamp(k * 3, -1, 1) * 5 * pas))
		p.Waist, p.Neck = A(0, -sec * 5, tic * 3), A(0, sec * 9 + tic * 26, -tic * 5)
		p.LeftShoulder, p.RightShoulder = A(-sec * 6, 0, 13), A(sec * 6, 0, -13)
		p.LeftElbow, p.RightElbow = A(0), A(0)
	end,
	-- Les chasseurs. `c.souffle` : -1 à 1 ; `c.guette` : vers où il regarde. Le corps tombe d'un coup sur le pied qui se pose.
	cerf = function(p, c, s, k, pas, t) -- penché, la tête en avant, les épaules qui roulent
		local course, choc = math.clamp((c.v - 15) / 6, 0, 1), math.max(math.cos(2 * (c.phase or 0) - 0.5), 0) ^ 3 * pas
		local function jambe(sens)
			local leve = math.max(k * sens, 0) * pas
			if c.sabots then -- genou en avant, jarret en arrière : le canon se replie en l'air, et le sabot pousse du bout avant de quitter le sol
				local h = 5 + s * sens * (25 + course * 7) * pas + leve * 11
				local g = 7 + leve * (38 + course * 14)
				return { h, g, g - h - leve * 34 - math.max(-s * sens, 0) * 13 * pas, -sens * 3 }
			end
			local h = 13 + s * sens * (30 + course * 8) * pas
			return { h, 20 + math.max(k * sens, 0) * (44 + course * 18) * pas, nil, -sens * 3 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, A(0, s * 8 * pas, k * 5 * pas), -choc * 0.10)
		local buste = (c.sabots and 9 or 13) + course * (c.sabots and 24 or 13) + choc * 4 + c.souffle * 3
		p.Waist, p.Neck = A(-buste, -s * 15 * pas, -k * 4 * pas), A(buste - 7 + c.souffle * 2 + c.fixe * 9, c.guette + s * 7 * pas, c.casse + 11 * (1 - pas) * (1 - c.fixe) + course * 9) -- au repos, la tête penche ; dès qu'il a vu quelqu'un, elle se redresse
		p.LeftShoulder, p.LeftElbow = A((c.sabots and 8 or 20) - s * (c.sabots and 25 or 32) * pas - c.souffle * 2, 0, -9 - c.souffle * 3), A((c.sabots and 12 or 24) + math.max(-s, 0) * 26 * pas)
		p.RightShoulder, p.RightElbow = A(16 + s * 13 * pas - c.souffle * 2, 0, 10 + c.souffle * 3), A(26 + course * 22)
		if c.sabots then -- décharné : de longs bras dans l'axe, l'un griffe devant, l'autre part derrière
			local bras, plie = s * (22 + course * 38) * pas, 14 + course * 18
			p.LeftShoulder, p.LeftElbow, p.LeftWrist = A(11 + course * 32 - bras - c.souffle * 2, 0, -9 - c.souffle * 3), A(plie + math.max(-s, 0) * 22 * pas), A(7 + course * 10)
			p.RightShoulder, p.RightElbow = A(11 + course * 32 + bras - c.souffle * 2, 0, 10 + c.souffle * 3), A(plie + math.max(s, 0) * 22 * pas)
			if not c.corps:GetAttribute("Arme") then
				p.RightWrist = A(7 + course * 10)
				return
			end
		end
		p.RightWrist = A(-56 + pas * 26, -10 - pas * 24, 0) -- à l'arrêt, la hache pend ; en marche, la lame de biais : on la voit de face
	end,
	bouffon = function(p, c, s, k, pas, t) -- un pantin qui danse : il rebondit, tout pend et suit en retard, la tête ballotte
		local saut, retard, course = math.abs(k) * pas, math.sin((c.phase or 0) - 0.9), math.clamp((c.v - 13) / 6, 0, 1)
		local function jambe(sens)
			return { 7 + s * sens * 29 * pas, 9 + math.max(k * sens, 0) * 58 * pas, nil, -sens * 5 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, A(0, s * 9 * pas, k * 3 * pas), -0.1 * pas - (1 - saut) * 0.12 * pas)
		p.Waist, p.Neck = A(-13 - course * 19 - c.souffle * 2, -s * 15 * pas, -k * 9 * pas), A(9 + course * 17 + c.souffle, c.guette * 0.8 + s * 7 * pas, retard * 13 * pas - course * 11)
		p.LeftShoulder, p.LeftElbow = A(9 - course * 24 - retard * 27 * pas, 0, -15 - saut * 14 - c.souffle * 2), A(24 + retard * 16 * pas) -- en course, la marotte brandie devant, l'autre bras qui flotte derrière
		p.RightShoulder, p.RightElbow = A(6 + course * 82 + retard * 12 * pas, 0, 13 + saut * 6 + c.souffle * 2), A(22 + pas * 10)
		p.RightWrist = A(-24, -26, 0)
	end,
	creature = function(p, c, s, k, pas, t) -- elle marche les bras ballants ; en course, le buste se tord et les épaules lancent les bras
		local course, choc = math.clamp((c.v - 13) / 6, 0, 1), math.max(math.cos(2 * (c.phase or 0) - 0.5), 0) ^ 3 * pas
		local tic = c.casse / 16 * (1 - pas)
		local function jambe(sens)
			return { 15 + course * 11 + s * sens * (22 + course * 13) * pas, 24 + math.max(k * sens, 0) * (34 + course * 48) * pas, nil, -sens * 4 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, A(-course * 6, s * (8 + course * 7) * pas, k * 5 * pas), -choc * (0.03 + course * 0.03))
		local buste, tors = 5 + course * 30 + choc * (3 + course * 3) + c.souffle * 3 - c.fixe * 5, s * (12 + course * 19) * pas
		p.Waist, p.Neck = A(-buste, -tors, -k * (3 + course * 6) * pas + tic * 3), A(buste - 5 - choc * course * 5, c.guette + tors * 0.85, -tic * 9 + c.casse + course * 12)
		local bras, plie = s * (20 + course * 40) * pas, 12 + course * 22
		p.LeftShoulder, p.LeftElbow = A(9 + course * 34 - bras + c.souffle * 2, -tors * 0.3, -8 - course * (9 + math.max(s, 0) * 12) - c.souffle * 3), A(plie + math.max(-s, 0) * 26 * pas)
		p.RightShoulder, p.RightElbow = A(9 + course * 34 + bras + c.souffle * 2, -tors * 0.3, 8 + course * (9 + math.max(-s, 0) * 12) + c.souffle * 3), A(plie + math.max(s, 0) * 26 * pas)
	end,
	boite = function(p, c, s, k, pas, t) -- la patte gauche ne plie plus : il la jette de côté, puis tombe dessus
		local appui, jete = math.max(-k, 0) * pas, math.max(k, 0) * pas
		jambes(p, c, { { s * 20 * pas, 2, nil, -4 - jete * 20 }, { 16 - s * 32 * pas, 30 + appui * 44 } }, A(0, 0, 5 + appui * 12 - jete * 6), jete * 0.16)
		p.Waist, p.Neck = A(-12 - appui * 12, 0, -4 - appui * 8), A(10 + appui * 6, 0, appui * 6)
		p.LeftShoulder, p.LeftElbow = A(14 + s * 6 * pas, 0, 6), A(8) -- une main sur la cuisse, l'autre fait balancier
		p.RightShoulder, p.RightElbow = A(18 + appui * 30, 0, 22 + appui * 44), A(46 - appui * 24)
	end,
}
-- Ce que chaque chasseur garde de tordu, à l'arrêt comme lancé : une épaule plus basse, le dos rond, un bras replié et l'autre qui pend.
DANSES.travers = {
	cerf = { Waist = { -9, 5, -8 }, Neck = { 9, -3, 7 }, RightShoulder = { 9, 0, 5 }, RightElbow = { 40, 0, 0 }, LeftShoulder = { 0, 0, -5 } },
	bouffon = { Waist = { -7, -7, 10 }, Neck = { 6, 4, -15 }, LeftShoulder = { 10, 0, -9 }, LeftElbow = { 46, 0, 0 }, LeftWrist = { -40, 0, 0 } },
	creature = { Waist = { -13, 6, -9 }, Neck = { 13, -4, 9 }, RightShoulder = { 13, 0, 4 }, RightElbow = { 56, 0, 0 }, RightWrist = { 20, 0, 0 }, LeftShoulder = { 0, 0, -4 } },
}
function DANSES.encourager(t, c) -- deux coups de poing au ciel, puis on tape dans ses mains
	local u = t * 2.2 % 4
	local b = math.abs(math.sin(u * math.pi))
	local p
	if u < 2 then
		local g = u < 1
		p = flechir({ Waist = A(-2, g and 12 or -12), Neck = A(16, g and -8 or 8), LeftShoulder = g and A(150 + b * 24, 0, -14) or A(40, 0, 6), RightShoulder = g and A(40, 0, -6) or A(150 + b * 24, 0, 14), LeftElbow = A(g and 60 - b * 58 or 96), RightElbow = A(g and 96 or 60 - b * 58) }, c, 8 + 18 * (1 - b))
	else
		p = flechir({ Waist = A(-10), Neck = A(12, 0, math.sin(t * 4) * 6), LeftShoulder = A(76, 0, -34 + b * 48), RightShoulder = A(76, 0, 34 - b * 48), LeftElbow = A(48), RightElbow = A(48) }, c, 26 - 18 * b)
	end
	p.Root += Vector3.new(0, u < 2 and b * 0.5 or 0, 0)
	return p
end
function DANSES.groove(t, c) -- le bassin part devant, la tête suit, les coudes font le reste
	local u = t * 1.9 * math.pi
	local s, b = math.sin(u / 2), math.abs(math.sin(u / 2))
	local p = flechir({ Waist = A(-8 + b * 10, s * -20, s * 12), Neck = A(4 - b * 16, s * 12, -s * 10), LeftShoulder = A(26 + s * 34, 0, -24), RightShoulder = A(26 - s * 34, 0, 24), LeftElbow = A(84 - s * 12), RightElbow = A(84 + s * 12) }, c, 30 - 18 * b, A(0, s * 14, -s * 9))
	p.Root = CFrame.new(s * 0.45, 0, 0) * p.Root
	return p
end
function DANSES.shuffle(t, c) -- la course sur place : un genou monte, l'autre pied glisse derrière
	local u = t * 4.4 * math.pi / 2
	local s, k = math.sin(u), math.cos(u)
	local p = { Waist = A(-13, s * 12), Neck = A(12, -s * 10), LeftShoulder = A(20 - s * 46, 0, -8), RightShoulder = A(20 + s * 46, 0, 8), LeftElbow = A(92), RightElbow = A(92) }
	local function jambe(sens)
		local leve = math.max(s * sens, 0)
		return { leve * 62 - (1 - leve) * 16 + 4, leve * 84 + 14 }
	end
	jambes(p, c, { jambe(1), jambe(-1) }, A(0, math.sin(u / 4) * 40, 0), math.abs(k) * 0.16)
	return p
end
DANSES.posesRobot = { { 90, 0, 0, 90, 0 }, { 90, 90, 28, 0, 0 }, { 0, 90, 28, 90, -12 }, { 0, 0, -28, 90, 0 }, { 90, 0, -28, 90, 12 }, { 90, 90, 0, 0, 0 } }
function DANSES.robot(t, c) -- d'une pose à l'autre, sans arrondi ; un petit rebond de moteur à chaque arrêt
	local u = t * 1.7
	local n, x = math.floor(u), u % 1
	local de, vers = DANSES.posesRobot[n % 6 + 1], DANSES.posesRobot[(n + 1) % 6 + 1]
	local k = math.clamp(x / 0.22, 0, 1) + (x > 0.22 and math.sin((x - 0.22) * 40) * math.exp(-(x - 0.22) * 12) * 0.07 or 0)
	local q = {}
	for i = 1, 5 do
		q[i] = de[i] + (vers[i] - de[i]) * k
	end
	return flechir({ Waist = A(0, q[3], 0), Neck = A(0, -q[3] * 1.4, q[5]), LeftShoulder = A(q[1], 0, -4), RightShoulder = A(90 - q[1] * 0.8, 0, 4), LeftElbow = A(q[2]), RightElbow = A(q[4]) }, c, 6 + 6 * math.abs(q[5]) / 12, A(0, q[3] * 0.4, 0))
end
function DANSES.reverence(t, c) -- une jambe derrière, un bras au ventre, l'autre balaie le sol. Puis il se redresse, le menton haut
	local u = t % 4.2
	local k = math.clamp(math.min(u / 0.8, (3.3 - u) / 0.8), 0, 1)
	k = k * k * (3 - 2 * k)
	local p = { Waist = A(4 - k * 62, k * 10), Neck = A(8 + k * 16, 0, math.sin(t * 1.5) * 5 * (1 - k)), LeftShoulder = A(34 + k * 16, 0, 34), LeftElbow = A(96), RightShoulder = A(14 + (1 - k) * math.sin(math.min(u, 1) * math.pi) * 70 - k * 34, 0, 14 + k * 62), RightElbow = A(10 + (1 - k) * 20) }
	jambes(p, c, { { 14 + k * 26, 24 + k * 28 }, { 6 - k * 34, 14 + k * 26 } }, A(0, -k * 10, 0))
	return p
end
function DANSES.tornade(t, c) -- il s'enroule, puis tourne de plus en plus vite, sur la pointe
	local k = math.clamp(t / 1.4, 0, 1)
	local p = flechir({ Waist = A(-4, 0, math.sin(t * 5) * 7 * k), Neck = A(10 * k), LeftShoulder = A(4, 0, -20 - k * 66), RightShoulder = A(4, 0, 20 + k * 66), LeftElbow = A(60 - k * 50), RightElbow = A(60 - k * 50) }, c, 30 - k * 18)
	p.Root = CFrame.new(math.sin(t * 2.1) * 0.35 * k, 0, math.cos(t * 1.7) * 0.35 * k) * A(0, 260 * t * t * math.min(1 / math.max(t, 0.01), 1) + math.max(t - 1, 0) * 500) * p.Root
	return p
end
function DANSES.salto(t, c) -- il se ramasse, bascule en arrière en boule, retombe et salue
	local u = t % 2.6
	local vol = math.clamp((u - 0.42) / 0.78, 0, 1)
	local boule = math.sin(vol * math.pi) ^ 0.7
	local appel, choc = u < 0.42 and math.sin(u / 0.42 * math.pi / 2) or 0, u > 1.2 and math.max(1 - (u - 1.2) / 0.4, 0) or 0
	local salut = math.clamp((u - 1.5) / 0.25, 0, 1) * math.clamp((2.6 - u) / 0.2, 0, 1)
	local p = flechir({
		Waist = A(-6 - appel * 26 - boule * 34 - choc * 20), Neck = A(4 + appel * 14 - boule * 12 + salut * 14),
		LeftShoulder = A(18 - appel * 56 + boule * 62 + choc * 40 + salut * 6, 0, -10 - salut * 134), RightShoulder = A(18 - appel * 56 + boule * 62 + choc * 40 + salut * 6, 0, 10 + salut * 134),
		LeftElbow = A(24 + boule * 76), RightElbow = A(24 + boule * 76),
	}, c, 8 + 42 * math.max(appel, choc) + 74 * boule)
	if vol > 0 and vol < 1 then
		p.Root = CFrame.new(0, 13.5 * vol * (1 - vol), 0) * A(vol * vol * (3 - 2 * vol) * 360)
	end
	return p
end
function DANSES.guitare(t, c) -- sur les genoux ou presque, la tête qui claque, la poêle en bandoulière
	local b, s = math.abs(math.sin(t * 5.4)), math.sin(t * 21.6)
	local solo = math.sin(t * 0.9) > 0.3 and 1 or 0
	return flechir({ Waist = A(-6 + solo * 22 + b * 4, 10, solo * 6), Neck = A(6 - b * 30 + solo * 16, -8), LeftShoulder = A(44 + solo * 8, 0, -30), LeftElbow = A(58 + math.sin(t * 3.7) * 12), RightShoulder = A(30, 0, -14), RightElbow = A(74 + s * 16) }, c, 24 + b * 10, A(0, 12, 0))
end
function DANSES.levitation(t, c) -- en tailleur, à un mètre du sol ; il tourne lentement et ne regarde personne
	local k = math.clamp(t / 1.2, 0, 1)
	k = k * k * (3 - 2 * k)
	local p = { Waist = A(3), Neck = A(6 + math.sin(t * 0.8) * 3), LeftShoulder = A(34, 0, -26 * k), RightShoulder = A(34, 0, 26 * k), LeftElbow = A(34 + 14 * k), RightElbow = A(34 + 14 * k) }
	for sens = -1, 1, 2 do
		local nom = sens < 0 and "Left" or "Right"
		p[nom .. "Hip"], p[nom .. "Knee"], p[nom .. "Ankle"] = A(82 * k, 0, 34 * k * sens), CFrame.Angles(0, 0, -0.9 * k * sens) * A(-112 * k), A(10 * k)
	end
	p.Root = CFrame.new(0, k * (1.3 + math.sin(t * 1.6) * 0.22), 0) * A(0, math.max(t - 1, 0) * 24)
	return p
end
function DANSES.billets(t, c) -- une poignée à gauche, une poignée à droite, le menton haut
	local u = t * 2.2 % 2
	local g, b = u < 1, math.sin(u % 1 * math.pi)
	local fort, repos = A(70 + b * 70, 0, -10), A(52, 0, 24)
	return flechir({ Waist = A(-4 + b * 8, g and 16 or -16, 0), Neck = A(14 + b * 6, g and -14 or 14), LeftShoulder = g and fort or repos, RightShoulder = g and A(52, 0, -24) or A(70 + b * 70, 0, 10), LeftElbow = A(g and 90 - b * 84 or 100), RightElbow = A(g and 100 or 90 - b * 84) }, c, 20 - 10 * b, A(0, 0, (g and 1 or -1) * 5))
end
function DANSES.lune(t, c) -- il marche vers l'avant et part vers l'arrière ; au bout, il pivote sur la pointe
	local cycle, u = t // 3.2, t % 3.2
	local s = math.sin(u * math.pi * 1.25)
	local function jambe(sens)
		local plie = math.max(s * sens, 0)
		return { 8 + plie * 26, 6 + plie * 52, plie * 30 - 2 }
	end
	local k = math.clamp((u - 2.6) / 0.5, 0, 1)
	local tour = (cycle + k * k * (3 - 2 * k)) * 180
	local recul = math.min(u, 2.6) / 2.6 * 2.6 - 1.3
	local p = { Waist = A(-8, s * 6), Neck = A(12, 0, s * 5), LeftShoulder = A(-s * 24, 0, -8), RightShoulder = A(s * 24, 0, 8), LeftElbow = A(20), RightElbow = A(20 + 60 * k) }
	jambes(p, c, { jambe(1), jambe(-1) }, A(0, tour, 0))
	p.Root = A(0, cycle % 2 * 180, 0) * CFrame.new(0, 0, recul) * A(0, -cycle % 2 * 180, 0) * p.Root
	return p
end
function DANSES.plongeon(t, c) -- il plonge dans la poubelle : on ne voit plus que les pattes, qui battent
	local k = math.clamp((t - 0.35) / 0.5, 0, 1)
	k = k * k * (3 - 2 * k)
	local bat = math.sin(t * 13) * 24 * k
	local p = { Waist = A(-16 * (1 - k)), Neck = A(10), LeftShoulder = A(150 * k + 20, 0, -8), RightShoulder = A(150 * k + 20, 0, 8), LeftElbow = A(10), RightElbow = A(10) }
	jambes(p, c, { { 10 + bat, 24 - bat * 0.6 }, { 10 - bat, 24 + bat * 0.6 } }, CFrame.identity)
	p.Root = CFrame.new(0, 1.9 * k + math.sin(k * math.pi) * 1.2, 0) * A(-172 * k, 0, math.sin(t * 6) * 4 * k)
	return p
end
function DANSES.dodo(t, c) -- debout, les bras ballants, la tête qui tombe ; il se rattrape en sursaut toutes les cinq secondes
	local u = t % 5
	local chute = math.clamp((u - 1) / 3.2, 0, 1) ^ 2
	local sursaut = u > 4.3 and math.sin((u - 4.3) / 0.7 * math.pi) or 0
	chute *= 1 - math.clamp((u - 4.3) / 0.1, 0, 1)
	local s = math.sin(t * 1.7)
	return flechir({ Waist = A(-10 - chute * 18 + sursaut * 14, 0, s * 4), Neck = A(-14 - chute * 28 + sursaut * 30, 0, s * 8 + chute * 14), LeftShoulder = A(8 + chute * 12 + sursaut * 40, 0, -4 - sursaut * 24), RightShoulder = A(8 + chute * 12 + sursaut * 40, 0, 4 + sursaut * 24), LeftElbow = A(8), RightElbow = A(8) }, c, 10 + chute * 16 - sursaut * 8, A(0, 0, s * (3 + chute * 5)))
end
function DANSES.chef(t, c) -- à quatre temps ; au grand final, les deux bras et tout le corps
	local u, fort = t * 2.4, math.clamp(math.sin(t * 0.8) * 2 - 0.6, 0, 1)
	local x, y = math.sin(u * math.pi), math.abs(math.cos(u * math.pi))
	return flechir({ Waist = A(-6 + fort * y * 16, x * 10, 0), Neck = A(6 + fort * 10 - y * 8, -x * 8, x * 5), LeftShoulder = A(76 + y * 40 * fort, 0, -20 - x * 26 * fort), RightShoulder = A(76 + y * 52, 0, 16 + x * 34), LeftElbow = A(60 - fort * 30), RightElbow = A(52 - y * 30) }, c, 12 + y * 12 * fort)
end
-- Effets portés au hall, faits de petites pièces : { nombre, matière, mouvement(pièce, rang, corps, temps, c) }. Le serveur n'en demande jamais pendant une partie.
local MIETTES = { rgb(214, 160, 92), rgb(176, 118, 62), rgb(236, 196, 132), rgb(206, 92, 78), rgb(94, 158, 178) }
DANSES.effets = {
	billets = { 27, "SmoothPlastic", UI.billets },
	miettes = { 18, "SmoothPlastic", function(p, k, corps, t)
		local u, a = (t * 0.32 + k * 0.618) % 1, k * 2.4 + t * 0.3
		local r = 1 + k % 4 * 0.35
		p.Size = Vector3.new(0.24, 0.07 + k % 3 * 0.06, 0.18) * math.min(1, (1 - u) * 6, u * 10 + 0.1)
		p.Color = MIETTES[k % 5 + 1]
		p.CFrame = CFrame.new(corps.UpperTorso.Position + Vector3.new(math.sin(a) * r + math.sin(t * 3 + k) * 0.15, 3 - u * 5.2, math.cos(a) * r)) * CFrame.Angles(t * 3 + k, k, t * 2)
	end },
	statique = { 12, "Neon", function(p, k, corps, t) -- quatre éclairs de trois brisures, redessinés huit fois par seconde
		local arc, bout = (k - 1) // 3, (k - 1) % 3
		local cran = math.floor(t * 8)
		local n = (cran * 7 + arc * 13) % 23
		p.Transparency = n % 3 == 0 and 0 or 1
		if p.Transparency == 0 then
			local function point(i)
				local a = n * 0.9 + arc * 1.7 + i * 0.32
				local r = 1.55 + (n * (i + 3) * 5 % 7) * 0.07
				return corps.UpperTorso.Position + Vector3.new(math.sin(a) * r, -1.2 + (n + arc * 5) % 9 * 0.4 + i * 0.3 + (i % 2) * 0.28, math.cos(a) * r)
			end
			local de, vers = point(bout), point(bout + 1)
			p.Color = rgb(150, 220, 255)
			p.Size = Vector3.new(0.07, 0.07, (vers - de).Magnitude + 0.04)
			p.CFrame = CFrame.lookAt((de + vers) / 2, vers)
		end
	end },
	vertige = { 20, "SmoothPlastic", function(p, k, corps, t) -- quatre étoiles à cinq branches tournent au-dessus de la tête
		local etoile, branche = (k - 1) // 5, (k - 1) % 5
		local a = t * 2.4 + etoile * math.pi / 2
		local centre = CFrame.new(corps.Head.Position + Vector3.new(math.sin(a) * 1.5, 2.1 + math.sin(a * 2) * 0.18, math.cos(a) * 1.5)) * CFrame.Angles(0, a, math.sin(t * 3 + etoile) * 0.4)
		p.Size, p.Color = Vector3.new(0.17, 0.36, 0.1), rgb(255, 208, 74)
		p.CFrame = centre * CFrame.Angles(0, 0, branche * math.pi * 0.4) * CFrame.new(0, 0.16, 0)
	end },
}
do
	DANSES.decors = UI.DECORS -- les accessoires des emotes, décrits dans Interface
	-- Un nuage de pièces accroché à un corps (effet, décor d'une emote) : refait quand `nom` change, détruit quand il n'y en a plus.
	function DANSES.nuee(c, cle, nom, modele)
		local n = c[cle]
		if (n and n.nom) ~= nom then
			if n then
				n.dossier:Destroy()
				c[cle], n = nil, nil
			end
			if modele then
				n = { nom = nom, dossier = Instance.new("Folder"), pieces = {} }
				n.dossier.Name, n.dossier.Parent = "Effet", workspace
				for k = 1, modele[1] do
					n.pieces[k] = piece(Vector3.one * 0.1, BLANC, Enum.Material[modele[2]], nil, n.dossier)
					n.pieces[k].Transparency = 0
				end
				c[cle] = n
			end
		end
		return n
	end
end
function DANSES.porterEffet(corps, c, t)
	if corps:FindFirstChild("UpperTorso") and corps:FindFirstChild("LowerTorso") and corps:FindFirstChild("Head") then
		for cle, q in { eclats = { c.joueur and c.joueur:GetAttribute("EffetAnime"), DANSES.effets, t }, decor = { c.mime, DANSES.decors, t - (c.mimeA or t) } } do
			local modele = q[2][q[1] or ""]
			local n = DANSES.nuee(c, cle, modele and q[1], modele)
			for k, p in n and n.pieces or {} do
				modele[3](p, k, corps, q[3])
			end
		end
	end
end
-- Les larmes du chagrin (UI.larmier). `c.pleurs` : le dossier des gouttes, détruit avec l'emote.
function DANSES.pleurer(corps, c, t)
	if not c.pleurs then
		c.pleurs = Instance.new("Folder")
		c.pleurs.Name, c.pleurs.Parent = "Pleurs", workspace
		c.couler = UI.larmier(piece, c.pleurs, corps)
	end
	local pied = corps:FindFirstChild("LeftFoot")
	c.couler(t, pied and pied.Position.Y - pied.Size.Y / 2 or -1e4)
end
local function danseBande(n, t, c)
	local u = t * 2 % 64
	if u % 16 >= 12 then -- le refrain : tous ensemble, on saute, les poings en l'air
		local b = math.sin(u * math.pi % math.pi)
		local p = flechir({ Waist = A(4 - b * 6), Neck = A(6 + b * 10), LeftShoulder = A(20, 0, -(118 + b * 40)), RightShoulder = A(20, 0, 118 + b * 40), LeftElbow = A(50 - b * 40), RightElbow = A(50 - b * 40) }, c, 26 * (1 - b))
		p.Root += Vector3.new(0, b * 0.9, 0)
		return p
	end
	return DANSES[(n - 1) % #DANSES + 1](u, c)
end
-- Geste en cours : { durée, angles, arme }, temps écoulé et force (il entre et sort en douceur).
local function gesteDe(j)
	local g = POSES[j:GetAttribute("Pose") or ""]
	local t = g and math.max(workspace:GetServerTimeNow() - (j:GetAttribute("PoseA") or 0), 0)
	if g and t < g[1] then
		return g, t, math.clamp(math.min(t / 0.1, (g[1] - t) / 0.2), 0, 1)
	end
	return nil
end
-- Dans une vignette, aucune articulation ne bouge toute seule : on place chaque membre, et ce qui est collé dessus.
local function articuler(corps)
	local pieces, liens, colles, base = {}, {}, {}, corps.HumanoidRootPart
	for _, d in corps:GetDescendants() do
		if d:IsA("AnimationConstraint") then
			liens[d.Attachment1.Parent] = d
		elseif (d:IsA("WeldConstraint") or d:IsA("Weld")) and d.Part0 and d.Part1 then
			colles[d.Part1] = { d.Part0, d.Part0.CFrame:ToObjectSpace(d.Part1.CFrame) }
		elseif d:IsA("BasePart") then
			table.insert(pieces, d)
		end
	end
	local raide = Catalogue.raidir(corps)
	return function(cf, angles)
		angles = raide and raide(angles, cf.UpVector.Y > 0.6) or angles
		local faits = { [base] = cf }
		local function place(p)
			if not faits[p] then
				local l, c = liens[p], colles[p]
				faits[p] = l and place(l.Attachment0.Parent) * l.Attachment0.CFrame * (angles[l.Name] or CFrame.identity) * l.Attachment1.CFrame:Inverse() or c and place(c[1]) * c[2] or cf
			end
			return faits[p]
		end
		for _, p in pieces do
			p.CFrame = place(p)
		end
	end
end

local secousse, coup = 0, 1 -- secousse de caméra (s'éteint seule) ; avancement du coup d'arme (1 = au repos)
local temps, balanceX, balanceY, phaseCoeur = 0, 0, 0, 0
local elanX, elanY = 0, 0 -- vitesse du ressort qui porte les mains
local ancienRegard = camera.CFrame

-- Le cerf approche : les bords de l'écran virent à l'ambre, puis au rouge, au rythme du cœur. Quand il est là, un éclair rouge et la caméra panique.
local menace = ecranGui("Danger", -3, true)
local rouges = {}
for k, angle in { 0, 180, 90 } do -- gauche, droite, haut : le bas reste net, c'est là qu'on voit le sol et les commandes
	local couche = k <= 2
	rouges[k] = UI.voile(menace, { AnchorPoint = Vector2.new(k == 2 and 1 or 0, 0), Position = UDim2.fromScale(k == 2 and 1 or 0, 0), Size = UDim2.fromScale(couche and 0.2 or 1, couche and 1 or 0.14), BackgroundTransparency = 1 }, angle, { { 0, 0.2 }, { 0.5, 0.75 }, { 1, 1 } })
end
-- `reglage` : la force des saccades (0 = aucune). `ecart` : ce qu'on a ajouté à la caméra, rendu avant que Roblox ne la relise, sinon la visée dériverait.
local panique = { reglage = 1, force = 0, suite = 0, but = Vector3.zero, angle = Vector3.zero, ecart = CFrame.identity, depuis = -math.huge }
local prochainRale = 0
-- Ce que « Immersion », plus bas, partage avec l'image : le retard du regard, la chute, l'abri (0 dehors, 1 sous un toit).
local sens = { regard = CFrame.identity, vy = 0, bas = 0, elan = 0, abri = 1, vent = 0.35, file = Instance.new("BlurEffect") }
sens.file.Name, sens.file.Size, sens.file.Parent = "Mouvement", 0, Lighting

local function image(dt)
	local cf = camera.CFrame
	local dedans = enPartie() and not joueur:GetAttribute("Film") and not UI.dehors and not UI.happe
	do -- un regard qui tourne vite laisse une traînée ; jamais à l'arrêt, ni en marchant droit
		sens.regard = sens.regard:Lerp(cf - cf.Position, 1 - math.exp(-dt * 16))
		support.CFrame = cf
		local ecart = math.acos(math.clamp(sens.regard.LookVector:Dot(cf.LookVector), -1, 1))
		sens.file.Size = dedans and UI.secousses and UI.details and math.clamp((ecart - 0.07) * 38, 0, 9) or 0
	end
	if sens.suivre then
		sens.suivre(cf)
		sens.frayeur.tic()
	end
	lueur.Enabled = dedans or UI.dehors == true or joueur:GetAttribute("Regarde") == true

	local perso = joueur.Character
	local humanoide = perso and perso:FindFirstChildOfClass("Humanoid")
	local racine = perso and perso:FindFirstChild("HumanoidRootPart")
	local v = racine and Vector2.new(racine.AssemblyLinearVelocity.X, racine.AssemblyLinearVelocity.Z).Magnitude or 0
	local sprinte = joueur:GetAttribute("Allure") == "sprint" and v > 16 and dedans
	temps += dt * math.max(v * 0.55, 1.5)

	-- Les mains traînent un peu derrière le regard : elles ont du poids.
	local ecart = ancienRegard:ToObjectSpace(cf)
	ancienRegard = cf
	local rx, ry = ecart:ToOrientation()
	do -- un ressort, réglé en secondes : même poids à 30 et à 120 images par seconde, et un léger rebond à l'arrêt
		local pas = math.min(dt, 1 / 30)
		local parSeconde = 0.119 / math.max(dt, 0.001)
		elanX += ((math.clamp(ry * parSeconde, -0.25, 0.25) - balanceX) * 170 - elanX * 17) * pas
		elanY += ((math.clamp(rx * parSeconde, -0.2, 0.2) - balanceY) * 170 - elanY * 17) * pas
		balanceX += elanX * pas
		balanceY += elanY * pas
	end
	local r = role()
	local effroi = r == "intrus" and dedans and joueur:GetAttribute("Statut") == "actif" and joueur:GetAttribute("Frisson") or 0 -- il est près : les pattes tremblent, par vagues
	local tremble = UI.frisson(os.clock(), effroi)
	local tenue = cf * CFrame.new(balanceX + tremble * 0.035, -balanceY + UI.frisson(os.clock() + 7, effroi) * 0.03, 0) * CFrame.Angles(0, 0, tremble * 0.03)
	local cache = joueur:GetAttribute("Cache") == true
	local jet = r == "intrus" and dedans and not cache and joueur:GetAttribute("Projectile") or nil
	for nom, poser in lances do
		poser(nom == jet and tenue * CFrame.new(1.3, -1.25 + math.sin(temps) * 0.06, -2.3) * EFFETS.elan(nom, coup) * CFrame.Angles(math.rad(8), math.rad(-12), 0) or nil)
	end
	local court = r == "intrus" and dedans and v > 10
	-- Ses mains, toujours en bas de l'image ; elles montent quand il court, ou qu'il a peur.
	local b = math.sin(temps)
	local calme = r == "intrus" and dedans and not cache and joueur:GetAttribute("Statut") == "actif"
	local marche = math.min(v / 16, 1) * 0.1
	coup = math.min(coup + dt / (r == "proprio" and CONFIG.ElanFrappe + 0.29 or 0.45), 1)
	local frappe = math.sin(math.min(coup * 1.6, 1) * math.pi)
	local gauche = effroi > 0.35 and not court and not cache and tenue * CFrame.new(-0.62, -1.06, -1.8) * CFrame.Angles(math.rad(36), math.rad(-38), 0) or court and tenue * CFrame.new(-1.15, -1.15 + b * 0.3, -1.9 - b * 0.55) * CFrame.Angles(math.rad(b * 18), math.rad(-12), 0) or calme and tenue * CFrame.new(-1.25, -1.3 + b * marche, -2.1 - b * marche) * CFrame.Angles(math.rad(16), math.rad(-16), 0) or nil
	local droite = effroi > 0.35 and not court and not cache and not jet and tenue * CFrame.new(0.62, -1.02, -1.75) * CFrame.Angles(math.rad(38), math.rad(38), 0) or court and not jet and tenue * CFrame.new(1.15, -1.15 - b * 0.3, -1.9 + b * 0.55) * CFrame.Angles(math.rad(-b * 18), math.rad(12), 0) or calme and not jet and tenue * CFrame.new(1.25, -1.3 - b * marche, -2.1 + b * marche) * CFrame.Angles(math.rad(16), math.rad(16), 0) or nil
	if r == "intrus" and coup < 1 and not jet then -- les mains vides : le poing part au milieu de l'écran et revient, l'un après l'autre
		local s, k = (EFFETS.nieme or 0) % 2 == 0 and 1 or -1, coup < 0.18 and -0.35 * coup / 0.18 or coup < 0.36 and -0.35 + (coup - 0.18) / 0.18 * 1.35 or (1 - (coup - 0.36) / 0.64) ^ 2
		local poing = tenue * CFrame.new(s * (1.2 - 1.05 * math.max(k, 0)), -1.25 + 0.85 * math.max(k, 0), -2 - 1.9 * k) * CFrame.Angles(math.rad(12), math.rad(s * 14), math.rad(s * -24 * math.max(k, 0)))
		if s > 0 then droite = droite and poing else gauche = gauche and poing end
	end
	poingGauche(gauche)
	poingDroit(droite)
	if r == "proprio" then -- la hache recule, s'abat au moment où le serveur compte le coup, puis remonte
		local e = CONFIG.ElanFrappe
		local t = coup * (e + 0.29)
		frappe = t < e * 0.72 and -0.55 * math.sin(t / (e * 0.72) * math.pi / 2) or t < e and -0.55 + ((t - e * 0.72) / (e * 0.28)) ^ 2 * 1.55 or 1 - (t - e) / 0.29
	end
	local pose = r == "proprio" and dedans and tenue * CFrame.new(2.5 - frappe * 1.9, -2.6 + math.sin(temps) * 0.07 + frappe * 0.7, -3.4 - frappe * 0.4) * CFrame.Angles(math.rad(-15 - frappe * 75), 0, math.rad(-8 + frappe * 30)) or nil
	local geste, _, force = gesteDe(joueur)
	if pose and geste and geste[3] then
		pose *= CFrame.identity:Lerp(geste[3], force)
	end
	local avecPoele = joueur:GetAttribute("Arme") == "poele"
	arme(nil) -- à mains nues
	local g = r == "proprio" and dedans and not avecPoele and EFFETS.griffes
	if g then -- basses et ouvertes au calme ; elles battent l'air quand il court ; elles se jettent en avant quand il frappe
		local elance, coup_ = math.clamp((v - 9) / 8, 0, 1), math.max(frappe, 0)
		local leve, souffle = math.clamp((joueur:GetAttribute("Proximite") or 0) / 3, 0, 1) * 0.22, math.sin(os.clock() * 1.5) * 0.04
		local function main(s)
			local bat = math.sin(temps + (s > 0 and math.pi or 0)) * (0.06 + elance * 0.42)
			return tenue * CFrame.new(s * (1.5 - coup_ * 0.75), -1.62 + leve + souffle + coup_ * 0.7 + math.min(frappe, 0) * -0.6, -2.75 - bat - coup_ * 1.5 + math.min(frappe, 0) * -0.8)
				* CFrame.Angles(math.rad(78 + bat * 16 + leve * 60 - coup_ * 26), math.rad(s * (10 + coup_ * 20)), math.rad(s * -8)) * CFrame.Angles(0, math.rad(s * 42), 0) -- les paumes vers le sol ; 90 : à l'horizontale, les doigts devant
		end
		EFFETS.griffer(main(-1), main(1))
	else
		EFFETS.griffer()
	end
	poele(avecPoele and pose or nil)

	-- Balancement de la marche + secousses. On passe par CameraOffset : toucher camera.CFrame ferait dériver la visée.
	secousse = math.max(secousse - dt * 2.5, 0)
	do -- retomber d'un saut : les genoux plient, un ressort les redresse
		local vy, p = racine and racine.AssemblyLinearVelocity.Y or 0, math.min(dt, 1 / 30)
		if dedans and sens.recevoir and sens.vy < -20 and vy > -6 then
			sens.recevoir(-sens.vy)
		end
		sens.vy = vy
		sens.elan += (-sens.bas * 190 - sens.elan * 16) * p
		sens.bas += sens.elan * p
	end
	if humanoide then
		local pas = dedans and v > 2 and math.min(v / 16, 1.4) or 0
		-- Force au carré : un grand choc claque, un petit se sent à peine. Le roulis, lui, ne touche pas la visée (la direction du regard ne change pas).
		local choc, h = UI.secousses and secousse * secousse or 0, os.clock() * 14
		local bruitCam = Vector3.new(math.noise(h, 1), math.noise(h, 2), 0) * choc * 1.7
		-- Panique : la tête part d'un coup, s'arrête, repart ailleurs. Plus fort en courant ; rien avec le réglage « Doux ».
		local danger = joueur:GetAttribute("Danger") or 1
		local veut = UI.secousses and r == "intrus" and dedans and (danger < 0.5 and (sprinte and 1 or 0.7) or danger < 0.7 and 0.2) or 0
		panique.force += (veut - panique.force) * math.min(dt * 4, 1)
		if os.clock() > panique.suite then
			panique.suite = os.clock() + 0.06 + math.random() * 0.13
			panique.but = Vector3.new(math.random() * 2 - 1, math.random() * 2 - 1, math.random() * 2 - 1) -- tangage, lacet, roulis
		end
		panique.angle = panique.angle:Lerp(panique.but, math.min(dt * 26, 1))
		local p = panique.angle * panique.force * panique.reglage
		local lourd, appui = r == "proprio" and dedans, math.sin(temps * 0.5) * pas * (UI.secousses and 1 or 0)
		local tombe = math.abs(math.cos(temps * 0.5)) ^ (lourd and 4 or 1) * pas -- le chasseur s'écrase sur chaque pied ; le voleur, lui, flotte un peu
		if (choc > 0.001 or panique.force > 0.01 or effroi > 0 or math.abs(appui) > 0.01) and dedans and camera.CameraType == Enum.CameraType.Custom then
			panique.ecart = CFrame.Angles(math.rad(p.X * 1.3), math.rad(p.Y * 1.7), math.rad(p.Z * 3 + appui * (lourd and 1.3 or 0.55) + math.noise(h, 3) * choc * 5 + (UI.secousses and tremble * 0.35 or 0)))
			camera.CFrame = cf * panique.ecart
		end
		humanoide.CameraOffset = Vector3.new(math.sin(temps * 0.5) * (lourd and 0.24 or 0.1) * pas, tombe * (lourd and -0.34 or 0.14) + sens.bas + (dedans and sens.leve or 0) + (dedans and math.sin(os.clock() * 1.9) * 0.03 or 0) + (lourd and CONFIG.Vue.haut or 0), 0) + bruitCam
	end
	-- Le chasseur est tout près : le cœur s'emballe et l'image bat avec lui, encore plus fort quand on est caché.
	local peur = dedans and 1 - (joueur:GetAttribute("Danger") or 1) or 0
	local volume = math.max(peur * 1.8, cache and 0.45 or 0)
	coeur.Volume += (volume - coeur.Volume) * math.min(dt * 5, 1)
	coeur.PlaybackSpeed = 1 + peur * 0.6
	phaseCoeur += dt * (1.1 + peur * 1.3)
	local battement = math.max(math.exp(-(phaseCoeur % 1) * 9), 0.6 * math.exp(-((phaseCoeur - 0.24) % 1) * 11)) * math.max(peur, cache and 0.25 or 0)
	menace.Enabled = peur > 0
	if peur <= 0.5 then
		panique.depuis = -math.huge
	elseif panique.depuis < 0 then
		panique.depuis = os.clock()
	end
	if peur > 0 then
		local eclair = UI.secousses and math.max(1 - (os.clock() - panique.depuis) / 0.6, 0) or 0
		for _, v in rouges do
			v.BackgroundColor3 = peur > 0.5 and rgb(165, 12, 12) or rgb(176, 88, 14)
			v.BackgroundTransparency = 1 - math.min(peur * 0.65 + eclair * 0.35 + (UI.secousses and battement * 0.25 or 0), 1)
		end
		if peur > 0.5 and os.clock() > prochainRale then -- il est sur nous : un râle, pas plus d'un toutes les quatorze secondes
			prochainRale = os.clock() + 14
			son(SONS.grogne, 0.45)
		end
	end
	camera.FieldOfView -= UI.happe and 0 or battement * 0.9
	local vue = CONFIG.Vue[r] -- le voleur voit étroit, le chasseur large ; « Champ de vision » joue entre les deux bornes
	local champ = dedans and vue and math.clamp(vue[1] + UI.champ * 0.25 + (v > 16 and 1.5 or 0), vue[2], vue[3]) or 70
	camera.FieldOfView += UI.happe and 0 or (champ + (os.clock() < (UI.elan or 0) and 5 or 0) - camera.FieldOfView) * math.min(dt * 7, 1)

	-- On voit ses propres jambes en baissant les yeux (Roblox cache tout le corps en première personne).
	if dedans and perso and not cache then
		local tenueP = perso:FindFirstChild("Deguisement")
		local double = tenueP and tenueP:FindFirstChild("Corps")
		for _, p in double and double:GetDescendants() or {} do
			if p:IsA("BasePart") and p.Parent == double and (p.Name:find("Foot") or p.Name:find("Leg")) then
				p.LocalTransparencyModifier = 0
			end
		end
	end

end
RunService:BindToRenderStep("PasChezMoi", Enum.RenderPriority.Camera.Value + 1, image)
RunService:BindToRenderStep("PasChezMoiRendre", Enum.RenderPriority.Camera.Value - 1, function()
	if panique.ecart ~= CFrame.identity then
		if camera.CameraType == Enum.CameraType.Custom then
			camera.CFrame *= panique.ecart:Inverse()
		end
		panique.ecart = CFrame.identity
	end
end)

-- Pas : forts en courant, muets en se faufilant (pour tout le monde, c'est ainsi qu'on repère quelqu'un à l'oreille).
task.spawn(function()
	while true do
		for _, j in Players:GetPlayers() do
			local h = j.Character and j.Character:FindFirstChild("HumanoidRootPart")
			local pas = h and h:FindFirstChild("Running")
			if pas and pas:IsA("Sound") then
				local v = h.AssemblyLinearVelocity
				pas.Volume = math.clamp((Vector2.new(v.X, v.Z).Magnitude - 9) / 13, 0, 1) * 0.5 -- le reste vient du sol foulé (sens.fouler) ; gardé dessous, au cas où un son ne charge pas
			end
		end
		task.wait(0.15)
	end
end)

---------------------------------------------------------------- Animations maison : chaque client anime tous les corps sur mesure

-- Debout, mi-homme mi-bête : le corps marche tout seul, d'après sa vitesse. Le pied le plus bas touche toujours le sol (`l1`, `l2` : cuisse et tibia) ;
-- la tête compense le buste, donc on regarde devant soi. `c` : phase du pas, vitesse, longueurs. Même sens des angles que POSES.
-- Un vrai souffle n'est pas une sinusoïde : on inspire plus vite qu'on n'expire, puis un court vide. `x` : nombre de souffles ; rend -1 (vide) à 1 (plein).
local function respirer(x)
	local p = x % 1
	local k = p < 0.42 and p / 0.42 or p < 0.92 and 1 - (p - 0.42) / 0.5 or 0
	return k * k * (3 - 2 * k) * 2 - 1
end
local function demarche(c, cerf, t)
	local v = c.v or 0
	local pas, course = math.clamp(v / 9, 0, 1), math.clamp((v - 15) / 6, 0, 1)
	local s, k = math.sin(c.phase or 0), math.cos(c.phase or 0)
	local souffle = respirer(t * (cerf and 0.21 or 0.33))
	local amplitude = (cerf and 27 or 34 + course * 12) * pas
	local plie = cerf and 7 or 10 -- pattes de bête, jamais tout à fait tendues
	local penche = cerf and 11 + course * 5 or 7 + course * 9
	local peur = c.peur or 0 -- le chasseur est tout près : il se tasse, ramène les pattes et tremble
	plie, penche = plie + peur * 7 + (c.recu or 0) * 26, penche + peur * 7 + (c.recu or 0) * 14 -- `recu` : il vient de retomber
	local p, bas = {}, 0
	for nom, sens in { Left = 1, Right = -1 } do
		local hanche = plie + s * sens * amplitude
		local genou = 2 * plie + math.max(k * sens, 0) * (cerf and 30 or 50 + course * 16) * pas
		p[nom .. "Hip"], p[nom .. "Knee"], p[nom .. "Ankle"] = A(hanche), A(-genou), A(genou - hanche)
		bas = math.max(bas, c.l1 * math.cos(math.rad(hanche)) + c.l2 * math.cos(math.rad(hanche - genou)))
		local bras = -s * sens * (cerf and 20 or 24 + course * 16) * pas
		if cerf then -- longs bras qui pendent ; celui de la hache bouge moins
			p[nom .. "Shoulder"] = A((nom == "Right" and 12 or 4) + bras * (nom == "Right" and 0.4 or 1) + souffle * 1.5, 0, -7 * sens)
			p[nom .. "Elbow"] = A(nom == "Right" and 38 or 16 + math.max(bras, 0) * 0.5)
		else -- les bras pendent, écartés par l'épaisseur des manches ; en courant, les coudes se plient et les poings pompent le long du corps, l'un devant, l'autre derrière
			local frisson = peur > 0.05 and math.noise(t * 17, sens * 3) * 9 * peur or 0
			local va = -s * sens * (20 * pas + 26 * course)
			p[nom .. "Shoulder"] = A(va - 4 * course + souffle * 2 + peur * 30 * (1 - course) + frisson, 0, -(5 + 3 * pas) * sens)
			p[nom .. "Elbow"] = A(12 + 10 * pas + 44 * course + math.max(va, 0) * 0.5 + peur * 40 * (1 - course) - frisson)
		end
	end
	local guette = pas < 0.1 and math.sin(t * 0.7) * math.abs(math.sin(t * 0.31)) * (cerf and 24 or 32) or 0 -- à l'arrêt, il surveille
	c.ronde = guette
	if c.vers then -- il ne le quitte pas des yeux, même en fuyant ; le cerf bot, lui, fixe le raton qu'il a devant lui
		guette += (c.vers - guette) * (cerf and 1 or peur)
	end
	p.Root = CFrame.new(0, bas - c.l1 - c.l2, 0) * A(0, s * 5 * pas, k * (cerf and 3 or 2) * pas)
	-- À l'arrêt, le poids passe d'une hanche à l'autre, sans rythme reconnaissable ; et la tête du cerf, parfois, se casse d'un coup sur le côté.
	local appui = (1 - pas) * math.clamp(math.noise(t * 0.16, 7.3) * 2.2, -1, 1) * 4
	local casse = cerf and UI.tic(c, t) * (1 - pas * 0.7) or 0
	p.Waist = A(-penche - souffle * 1.2, -s * 9 * pas, -k * 2 * pas + appui)
	p.Neck = A(penche + souffle * 1.2 - (cerf and 2 or 0), guette + s * 4 * pas, casse - appui)
	c.souffle, c.guette, c.casse, c.v = souffle, guette, casse, v
	if c.genre then
		DANSES.allures[c.genre](p, c, s, k, pas, t)
		if not c.statue then -- de travers, toujours : c'est cette silhouette qu'on reconnaît dans la brume
			for nom, q in DANSES.travers[c.genre] or {} do
				p[nom] = (p[nom] or A(0)) * A(q[1], q[2], q[3])
			end
		end
	end
	if c.statue and pas < 0.1 then -- au hall : une attitude, pas un garde-à-vous ; leurs manies passent par-dessus
		for nom, angle in Catalogue.attitude(c.genre or "survivant", t) do
			if nom ~= "Root" and not (nom:find("Hip") or nom:find("Knee") or nom:find("Ankle")) then
				p[nom] = angle
			end
		end
		p.Neck *= A(0, guette * 0.5)
	end
	local vraie = CONFIG.Pas[c.genre or "raton"] and c.articulations.Root and c.articulations.LeftAnkle and CONFIG.marcher(p, c, v, t, UI.auSol(c), cerf and CONFIG.guetter(p, c, t) or math.clamp(peur * 0.3 + (c.recu or 0), 0, 1)) -- les démarches achetées gardent leurs angles
	if math.abs(c.biais or 0) > 1 then -- de côté : le bassin suit les pas, le buste reste face au regard
		p.Root, p.Waist = p.Root * A(0, c.biais), A(0, -c.biais * 0.8) * p.Waist
	end
	if not cerf and peur > 0.05 then UI.crisper(p, peur, course, t) end
	if (c.air or 0) > 0.01 then UI.saut(p, c, t) end
	if cerf then UI.vivant(p, c, t, pas) if not vraie then UI.ancrer(p, c) end end
	return p
end
for nom, d in CONFIG.Poses do
	POSES[nom] = d
end
-- Le voleur frappe : un geste par arme ; tout ce qui se lance garde le même. Rend les angles ; t : secondes depuis le coup.
local function coupDeBras(t, nom, n)
	local function de(a, b)
		local k = math.clamp((t - a) / (b - a), 0, 1)
		return k * k * (3 - 2 * k)
	end
	if nom == "Poing" then -- droite, gauche : le buste se visse derrière le bras
		local s, arme, f = n % 2 == 0 and 1 or -1, de(0, 0.07), de(0.07, 0.15)
		local retour = 1 - de(0.24, 0.44)
		local a, k = arme * (1 - f), f * retour
		local fort, garde = s > 0 and "Right" or "Left", s > 0 and "Left" or "Right"
		return {
			Waist = A(-10 * k, s * (-26 * a + 40 * k), 0), Neck = A(6 * k, s * (18 * a - 30 * k), 0),
			[fort .. "Shoulder"] = A(34 * a + 92 * k, 0, s * (10 * a - 14 * k)), [fort .. "Elbow"] = A(112 * a + 6 * k), [garde .. "Shoulder"] = A(48 * retour, 0, s * 10), [garde .. "Elbow"] = A(116 * retour),
		}
	elseif nom == "Batte" then -- à deux mains, de l'épaule droite au genou gauche
		local arme, f, retour = de(0, 0.09), de(0.09, 0.2), 1 - de(0.34, 0.55)
		local a, k = arme * (1 - f), f * retour
		return {
			Waist = A(6 * a - 22 * k, -46 * a + 52 * k, 0), Neck = A(0, 34 * a - 38 * k, 0),
			RightShoulder = A(128 * a + 62 * k, 0, 34 * a - 44 * k), RightElbow = A(86 * a + 14 * k), LeftShoulder = A(112 * a + 58 * k, 0, 46 * a + 6 * k), LeftElbow = A(74 * a + 26 * k),
		}
	elseif nom == "Pistolet" or nom == "Taser" then -- bras tendus ; le recul remonte dans les épaules, la décharge les fait trembler
		local tient, recul = de(0, 0.05) * (1 - de(0.36, 0.55)), nom == "Pistolet" and de(0, 0.04) * (1 - de(0.06, 0.26)) or 0
		local secoue = nom == "Taser" and math.sin(t * 95) * 2.2 * tient or 0
		return { Waist = A(8 * recul, -10 * tient, secoue), Neck = A(0, 10 * tient, 0), RightShoulder = A((88 + 26 * recul) * tient + secoue, 0, -8 * tient), RightElbow = A(8 * tient + 34 * recul), LeftShoulder = A((84 + 20 * recul) * tient, 0, 26 * tient), LeftElbow = A(24 * tient + 26 * recul) }
	elseif nom == "Extincteur" then -- calé contre la hanche, il pousse en arrière
		local tient = de(0, 0.08) * (1 - de(0.42, 0.55))
		local secoue = math.sin(t * 70) * 2.6 * tient
		return { Waist = A(12 * tient, -16 * tient, secoue), Neck = A(-8 * tient, 14 * tient, 0), RightShoulder = A(30 * tient + secoue, 0, 6 * tient), RightElbow = A(78 * tient), LeftShoulder = A(66 * tient - secoue, 0, 24 * tient), LeftElbow = A(46 * tient) }
	end
	local a = t < 0.1 and t / 0.1 or t < 0.18 and 1 - (t - 0.1) / 0.08 * 1.6 or -0.6 * math.max(1 - (t - 0.18) / 0.27, 0)
	return { Waist = A(-14, -a * 24), Neck = A(10, a * 18), RightShoulder = A(88 - math.max(a, 0) * 50), RightElbow = A(math.max(a, 0) * 100) }
end

local JEUX = setmetatable({}, { __mode = "k" }) -- [corps] = fonction(horloge, c) : les angles d'un acteur le temps d'une scène, posés par-dessus sa marche
do
	local corpsAnimes = {} -- [corps] = { articulations, pistes, joueur, racine, phase… }
	local function charger(animateur, id, boucle, priorite)
		local a = Instance.new("Animation")
		a.AnimationId = "rbxassetid://" .. id
		local p = animateur:LoadAnimation(a)
		p.Looped, p.Priority = boucle, priorite or Enum.AnimationPriority.Movement
		return p
	end
	local function preparer(double, j, racineJ)
		local controleur = double:FindFirstChildOfClass("AnimationController") or double:FindFirstChildOfClass("Humanoid")
		local animateur = controleur and controleur:FindFirstChildOfClass("Animator")
		if not animateur then
			return
		end
		local cerf = double:GetAttribute("Role") == "proprio"
		if cerf then
			UI.precharger({ double })
		end
		local pistes = {}
		local achetee = j and not cerf and Catalogue.ParId[j:GetAttribute("Demarche") or ""]
		if achetee and achetee.anims then
			pistes.repos, pistes.marche, pistes.course = charger(animateur, achetee.anims[1], true), charger(animateur, achetee.anims[2], true), charger(animateur, achetee.anims[3], true)
		end
		local articulations = {}
		for _, d in double:GetDescendants() do
			if d:IsA("AnimationConstraint") then
				articulations[d.Name] = d
			end
		end
		local l1, l2 = 1.1, 1.1
		local hanche, genou, cheville = articulations.LeftHip, articulations.LeftKnee, articulations.LeftAnkle
		if j and not (cheville and articulations.RightAnkle and articulations.Neck and articulations.LeftElbow and articulations.RightElbow) then
			return -- arrivé en morceaux (StreamingEnabled) : on réessaie dans un instant, sinon il glisserait raide toute la partie
		end
		if hanche and genou and cheville then
			l1, l2 = (hanche.Attachment1.Position - genou.Attachment0.Position).Magnitude, (genou.Attachment1.Position - cheville.Attachment0.Position).Magnitude
		end
		if j == joueur and double:GetAttribute("Sculpte") and MAINS.ganter then
			MAINS.ganter(double)
		end
		corpsAnimes[double] = { corps = double, raide = Catalogue.raidir(double), statue = not j and double:HasTag("Statue"), genre = achetee and achetee.allure or cerf and (double:GetAttribute("Chasseur") or "cerf") or nil, articulations = articulations, pistes = pistes, joueur = j, racine = racineJ, cerf = cerf, l1 = l1, l2 = l2, sabots = cerf and not double:GetAttribute("Chasseur") and double:GetAttribute("Sculpte") ~= nil, phase = math.random() * 6, decale = math.random() * 9, geste = j and j:GetAttribute("Geste"), depart = j and j:GetAttribute("EmoteDepart"), animateur = animateur }
	end
	local function jouer(c, nom, allure)
		if c.actuelle ~= nom then
			for n, p in c.pistes do
				if n ~= nom then
					p:Stop(0.2)
				end
			end
			if c.pistes[nom] then
				c.pistes[nom]:Play(0.2)
			end
			c.actuelle, c.allure = nom, nil
		end
		allure = math.round(allure * 10) / 10
		if c.pistes[nom] and (c.allure ~= allure or not c.pistes[nom].IsPlaying) then
			c.allure = allure
			c.pistes[nom]:AdjustSpeed(allure)
		end
	end
	local function poser(c, angles, force)
		for nom, angle in angles do
			local l = c.articulations[nom]
			if l then
				l.Transform = force and l.Transform:Lerp(angle, force) or angle
			end
		end
	end
	RunService.PreSimulation:Connect(function() -- une piste jouée (danse, emote, démarche achetée) vient d'écrire ses angles : le geste passe par-dessus
		local maintenant = os.clock()
		for corps, c in corpsAnimes do
			if not c.pistes[c.actuelle or "repos"] and not (c.emote and c.emote.IsPlaying) then
				poser(c, demarche(c, c.cerf, maintenant + c.decale))
			end
			local danse = (c.joueur or corps):GetAttribute("Danse")
			if danse then
				poser(c, danseBande(danse, workspace:GetServerTimeNow() % 1024, c))
			end
			if JEUX[corps] then
				poser(c, JEUX[corps](maintenant, c))
			end
			if c.mime then
				poser(c, DANSES[c.mime](maintenant - c.mimeA, c))
			end
			local coupDepuis = maintenant - (c.coup or -9)
			local fin = c.cerf and CONFIG.ElanFrappe + 0.55 or 0.55
			if coupDepuis < fin then
				poser(c, c.cerf and UI.coup(coupDepuis, c.genre, CONFIG.ElanFrappe) or coupDeBras(coupDepuis, c.coupNom, c.coups or 0), math.min(coupDepuis / 0.05, (fin - coupDepuis) / (c.cerf and 0.25 or 0.12), 1))
			end
			if c.joueur then
				local geste, t, force = gesteDe(c.joueur)
				if geste then
					local p = geste[2](t, c)
					if (c.genre == "creature" or c.sabots) and p.Root and p.LeftHip and geste ~= POSES.mur and not geste[4] then
						UI.ancrer(p, c, 2)
					elseif p.Root and p.LeftHip and geste[1] < math.huge and not geste[4] then
						p.Root += Vector3.yAxis * (2.29 - c.l1 - c.l2) * (1 - p.LeftHip.UpVector.Y) -- `plier` compte sur des jambes de 2,29 ; celles des sculptures sont plus longues
					end
					poser(c, p, force)
				end
			end
			if c.raide then -- un corps R6 : bras et jambes d'un seul bloc
				local p = {}
				for nom, l in c.articulations do
					p[nom] = l.Transform
				end
				for nom, t in c.raide(p, corps.HumanoidRootPart.CFrame.UpVector.Y > 0.6) do
					c.articulations[nom].Transform = t
				end
			end
			if (c.leve or 0) > 0.01 and c.articulations.Root then -- jamais les pattes dans le plancher
				c.articulations.Root.Transform += Vector3.yAxis * c.leve
			end
		end
	end)
	-- Un pied touche le sol. Le cerf : un pas lourd, étouffé s'il y a un mur entre nous, et le plancher tremble quand il est tout près. Le raton qui court : un peu de poussière.
	local filtrePas = CONFIG.rayon()
	filtrePas.RespectCanCollide = true
	local function poserPied(corps, c, v)
		local j = c.joueur
		if not j or not c.racine or j:GetAttribute("Embuscade") or j:GetAttribute("Ombre") or j:GetAttribute("Cache") then
			return
		end
		local pied = corps:FindFirstChild(math.sin(c.phase) > 0 and "LeftFoot" or "RightFoot")
		if pied and v > (c.cerf and 24 or 17) then
			gerbe("pas", pied.Position)
		end
		if pied and not c.cerf and sens.fouler and enPartie() then
			sens.fouler(c, v)
		end
		if not c.cerf or v < 6 then
			return
		end
		if pied and j:GetAttribute("Empreinte") then
			UI.empreinte(j:GetAttribute("Empreinte"), pied)
		end
		if not c.sonPas then
			local s = Instance.new("Sound")
			s.SoundId, s.RollOffMaxDistance, s.SoundGroup, s.Parent = "rbxassetid://" .. SONS.pas, 120, UI.effets, c.racine
			local sourd = Instance.new("EqualizerSoundEffect")
			sourd.HighGain, sourd.MidGain, sourd.LowGain, sourd.Enabled, sourd.Parent = -26, -7, 2, false, s
			c.sonPas, c.sourd = s, sourd
		end
		local ecart = c.racine.Position - camera.CFrame.Position
		filtrePas.FilterDescendantsInstances = { corps, c.racine.Parent, joueur.Character }
		c.sourd.Enabled = j ~= joueur and workspace:Raycast(camera.CFrame.Position, ecart, filtrePas) ~= nil
		if c.sabots and sens.sabot then -- la corne sur le parquet, par-dessus le poids du corps
			sens.sabot(c, pied, v, c.sourd.Enabled)
		end
		c.sonPas.PlaybackSpeed = 0.94 + math.random() * 0.12
		c.sonPas:Play()
		if sens.ebranler and pied then
			sens.ebranler(pied.Position, math.min(v / 16, 1.6))
		end
		if corps:GetAttribute("Chasseur") == "bouffon" then -- ses grelots, à chaque pas
			if not c.ferraille then
				c.ferraille = c.sonPas:Clone()
				c.ferraille.SoundId, c.ferraille.Volume, c.ferraille.RollOffMaxDistance, c.ferraille.Parent = "rbxassetid://9114826043", 0.5, 90, c.racine
			end
			c.ferraille.PlaybackSpeed = 0.95 + math.random() * 0.25
			c.ferraille:Play()
		end
		if j ~= joueur and enPartie() then
			secousse = math.max(secousse, 0.5 * (1 - ecart.Magnitude / 32))
		end
	end
	local prochain = 0
	RunService.Heartbeat:Connect(function(dt)
		if os.clock() > prochain then -- nouveaux corps : quatre fois par seconde suffit
			prochain = os.clock() + 0.25
			for _, j in Players:GetPlayers() do
				local d = j.Character and j.Character:FindFirstChild("Deguisement")
				local double = d and d:FindFirstChild("Corps")
				local h = j.Character and j.Character:FindFirstChild("HumanoidRootPart")
				if double and h and not corpsAnimes[double] then
					preparer(double, j, h)
				end
			end
			local bots = game:GetService("CollectionService"):GetTagged("CerfBot") -- le chasseur et les copains joués par l'ordinateur portent leurs attributs sur leur corps
			table.move(game:GetService("CollectionService"):GetTagged("Complice"), 1, 9, #bots + 1, bots)
			for _, b in bots do
				local double, h = b:FindFirstChild("Corps", true), b:FindFirstChild("HumanoidRootPart")
				if double and h and b:IsDescendantOf(workspace) and not corpsAnimes[double] then
					preparer(double, b, h)
				end
			end
			for _, statue in game:GetService("CollectionService"):GetTagged("Statue") do
				if statue:IsDescendantOf(workspace) and not corpsAnimes[statue] then
					preparer(statue)
				end
			end
		end
		for double, c in corpsAnimes do
			local a = c.joueur and c.articulations
			if not double:IsDescendantOf(workspace) or a and not (a.Neck:IsDescendantOf(double) and a.LeftAnkle:IsDescendantOf(double) and a.RightElbow:IsDescendantOf(double) and c.racine:IsDescendantOf(workspace)) then -- parti, ou revenu avec des articulations neuves
				corpsAnimes[double] = nil
				for _, reste in { c.pleurs or false, c.eclats and c.eclats.dossier or false, c.decor and c.decor.dossier or false, c.trace and c.trace.dossier or false } do
					if reste then
						reste:Destroy()
					end
				end
				continue
			end
			local v = c.racine and not c.racine.Anchored and Vector2.new(c.racine.AssemblyLinearVelocity.X, c.racine.AssemblyLinearVelocity.Z).Magnitude or double:GetAttribute("Vitesse") or 0
			-- Vitesse lissée et seuils différents à l'aller et au retour : sinon, à 16 pile, le corps saute de la marche à la course à chaque image.
			c.v = (c.v or v) + (v - (c.v or v)) * math.min(dt * 10, 1)
			v = c.v
			local avant = math.floor(c.phase / math.pi - 0.5)
			-- Le pas suit le sol : une foulée longue comme les jambes, à l'envers en reculant, arrêtée en l'air.
			if c.racine and not c.racine.Anchored then
				local vit, cf = c.racine.AssemblyLinearVelocity, c.racine.CFrame
				local devant, cote = vit:Dot(cf.LookVector), vit:Dot(cf.RightVector)
				c.recule = v > 1 and devant < -math.max(math.abs(cote), 1)
				local biais = v > 2 and math.clamp(-math.deg(math.atan2(cote, math.max(math.abs(devant), 0.1))) * (c.recule and -1 or 1), -55, 55) or 0
				c.biais = (c.biais or 0) + (biais - (c.biais or 0)) * math.min(dt * 9, 1)
				UI.voler(double, c, vit.Y, dt)
				if c.joueur == joueur then sens.leve = c.leve end
			else
				c.leve = 0
			end
			local foulee = (c.l1 + c.l2) * 4 * math.sin(math.rad(c.cerf and 30 or 34 + math.clamp((v - 15) / 6, 0, 1) * 12)) * (1.15 + math.clamp((v - 8) / 14, 0, 1) * 0.35) * (c.genre == "cerf" and 1.35 or c.genre == "bouffon" and 1 or c.cerf and 1.05 or 1.2)
			local vrai = CONFIG.Pas[c.genre or "raton"]
			c.phase += dt * (v > 0.6 and (c.air or 0) < 0.5 and math.clamp(v / (vrai and CONFIG.enjambee(c, v) or foulee) * math.pi * 2, vrai and 0 or 3, vrai and 30 or 17) or 0) * (c.recule and -1 or 1)
			if math.floor(c.phase / math.pi - 0.5) ~= avant then -- la jambe est au bout de sa course avant
				poserPied(double, c, v)
			end
			local poseA = c.joueur and c.joueur:GetAttribute("PoseA")
			if poseA ~= c.poseA then
				c.poseA = poseA
				local tete = double:FindFirstChild("Head")
				if tete and c.racine and c.joueur:GetAttribute("Pose") == "mur" then -- les bois dans le plâtre
					gerbe("mur", tete.Position + c.racine.CFrame.LookVector * 2)
					UI.fracas(tete.Position - c.racine.CFrame.LookVector, c.racine.CFrame.LookVector, 9)
				end
			end
			if v > (c.actuelle == "course" and 16.8 or 18.5) then
				jouer(c, "course", v / 18)
			elseif v > (c.actuelle == "marche" and 0.6 or 1.5) then
				jouer(c, "marche", math.max(v / 11, 0.6))
			else
				jouer(c, "repos", 1)
			end
			-- Emote : lancée par le serveur, arrêtée dès qu'on bouge.
			local depart = c.joueur and c.joueur:GetAttribute("EmoteDepart")
			if depart ~= c.depart then
				c.depart = depart
				if c.emote and c.emote.IsPlaying then
					c.emote:Stop(0.2)
				elseif c.mime then
					c.mime = nil
				elseif DANSES[c.joueur:GetAttribute("Emote")] then
					c.mime, c.mimeA = c.joueur:GetAttribute("Emote"), os.clock()
				else
					c.emote = charger(c.animateur, c.joueur:GetAttribute("Emote"), c.joueur:GetAttribute("EmoteBoucle") == true, Enum.AnimationPriority.Action)
					c.emote:Play(0.2)
				end
			elseif v > 2 then
				c.mime = nil
				if c.emote and c.emote.IsPlaying then
					c.emote:Stop(0.2)
				end
			end
			if c.cerf and c.joueur and sens.souffler then
				sens.souffler(double, c, os.clock())
			end
			if sens.vivre then
				sens.vivre(double, c, os.clock(), dt)
			end
			DANSES.porterEffet(double, c, os.clock())
			if c.joueur then
			end
			if c.mime then
				c.mimait = true
				if c.mime == "triste" then
					DANSES.pleurer(double, c, os.clock() - c.mimeA)
				end
			elseif c.mimait then -- on rend chaque articulation, et les larmes sèchent
				c.mimait = nil
				for _, l in c.articulations do
					l.Transform = CFrame.identity
				end
				if c.pleurs then
					c.pleurs:Destroy()
					c.pleurs = nil
				end
			end
			-- Les statues de la place saluent, rient ou montrent du doigt, chacune à son rythme.
			if not c.joueur and double:HasTag("Statue") and not JEUX[double] and not double:GetAttribute("Danse") and double:GetAttribute("Role") == "intrus" and os.clock() > (c.prochainSalut or 0) then
				if c.prochainSalut then
					local p = charger(c.animateur, ({ 507770239, 507770818, 507770677, 507770453 })[math.random(4)], false, Enum.AnimationPriority.Action)
					c.emote = p
					p.Ended:Once(function()
						p:Destroy() -- un personnage n'a droit qu'à 256 pistes
					end)
					p:Play(0.3)
				end
				c.prochainSalut = os.clock() + math.random(6, 16)
			end
			local geste = c.joueur and c.joueur:GetAttribute("Geste")
			if geste ~= c.geste then
				c.geste, c.coup, c.coupNom, c.coups = geste, os.clock(), c.joueur:GetAttribute("GesteNom"), (c.coups or 0) + 1
				if c.cerf and sens.froler then
					sens.froler(c)
				end
			end
		end
	end)
end

local icone = UI.icone

---------------------------------------------------------------- Touches et boutons tactiles

local jeu = ecranGui("Jeu", 2)
adapterA(jeu, 0.72) -- sur un petit téléphone, un bouton garde plus de 50 pixels

-- Une action = un clavier, une manette et un bouton tactile (Input Action System de Roblox).
local contexte = Instance.new("InputContext")
contexte.Name = "PasChezMoi"
contexte.Parent = ReplicatedStorage
local tactiles = {}
-- Boutons au doigt : deux arcs autour du saut de Roblox, sous le pouce droit. L'action principale est la plus grosse.
-- Le HUD y pose ses capacités, avec leur recharge. `arc` : 1 près du saut, 2 plus loin ; `angle` : 90 au-dessus, 180 à gauche.
local function creerAction(nom, touches, dessin, arc, angle, visiblePour)
	local a = Instance.new("InputAction")
	a.Name = nom
	for _, touche in touches do
		local lien = Instance.new("InputBinding")
		lien.KeyCode = touche
		lien.Parent = a
	end
	if dessin then
		local b = cadre(jeu, { Classe = "TextButton", Name = nom, Text = "", BackgroundColor3 = UI.H.CHARBON, BackgroundTransparency = 0.6, AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(nom == "Frapper" and 86 or 74, nom == "Frapper" and 86 or 74), Visible = false })
		arrondir(b, 43, 1, UI.H.OS)
		b.UIStroke.Transparency = 0.55
		icone(b, "h_" .. dessin, 42, UDim2.fromScale(0.5, 0.5))
		local lien = Instance.new("InputBinding")
		lien.UIButton = b
		lien.Parent = a
		table.insert(tactiles, { b, visiblePour, arc, angle })
	end
	a.Parent = contexte
	return a
end
local K = Enum.KeyCode
local courir = creerAction("Courir", { K.LeftShift, K.ButtonL3 }, "courir", 1, 183, "intrus")
local frapper = creerAction("Frapper", { K.MouseLeftButton, K.ButtonR2 }, "poing", 1, 135, nil)
local danser = creerAction("Danser", { K.B, K.DPadDown }, "danse", 2, 85, nil)
local vuePrecedente = creerAction("VuePrecedente", { K.Q, K.DPadLeft })
local vueSuivante = creerAction("VueSuivante", { K.E, K.DPadRight })

-- Le saut de Roblox : son centre et son rayon en pixels, sur petit puis grand écran (tailles de son script TouchJump).
local function majTactile()
	local tactile = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local v, e = workspace.CurrentCamera.ViewportSize, jeu:FindFirstChildOfClass("UIScale").Scale
	local petit = math.min(v.X, v.Y) <= 500
	local sautX, sautY, rayon = (petit and 60 or 110) / e, (petit and 55 or 150) / e, (petit and 35 or 60) / e
	for _, t in tactiles do
		local loin, a = rayon + (t[3] == 1 and 55 or 139), math.rad(t[4])
		t[1].Position = UDim2.new(1, math.cos(a) * loin - sautX, 1, -math.sin(a) * loin - sautY)
		if t[1].Name == "Danser" then -- on ne danse pas dans l'urgence : petit, en haut
			t[1].Position, t[1].Size = role() == "proprio" and enPartie() and UDim2.fromOffset(250, 40) or UDim2.new(1, -150, 0, 40), UDim2.fromOffset(56, 56) -- à droite, le chasseur lit les noms des ratons
		end
	end
	for _, t in tactiles do
		t[1].Visible = tactile and enPartie() and (t[2] == nil or t[2] == role()) and not (role() == "intrus" and (t[1].Name == "Danser")) -- au hall, la roue des emotes a son étiquette
	end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(majTactile)
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(majTactile)

-- « Basculer » (UI.bascule, d'office au doigt) : un appui lance la course, un autre l'arrête. Rien à garder enfoncé : à bout de souffle, il marche, puis repart tout seul.
local tenue, envoyee
local function courseLibre() -- au doigt, toujours, quel que soit le réglage gardé d'un ordinateur
	return UI.bascule or UserInputService.PreferredInput == Enum.PreferredInput.Touch
end
local function majAllure()
	local a = courseLibre() and tenue or not courseLibre() and courir:GetState() and "sprint" or "marche"
	envoyee = a
	action:FireServer("allure", a)
	local bouton = jeu:FindFirstChild("Courir") -- le bouton tactile reste allumé tant que ça dure
	if bouton then
		bouton.BackgroundColor3 = a == "sprint" and JAUNE or UI.H.CHARBON
	end
end
task.spawn(function()
	local vide = false -- à bout de souffle : il marche, puis repart tout seul
	while true do
		task.wait(0.2)
		local souffle = joueur:GetAttribute("Endurance") or 100
		if tenue and not enPartie() then
			tenue = nil
			majAllure()
		elseif tenue and vide and souffle >= 40 then
			vide = false
			majAllure()
		end
		vide = tenue ~= nil and (vide or souffle <= 0)
	end
end)
-- Caché : sauter ou courir fait sortir. Un court délai, sinon la touche encore enfoncée ressort aussitôt.
local cacheDepuis = 0
joueur:GetAttributeChangedSignal("Cache"):Connect(function()
	cacheDepuis = os.clock()
end)
local function sortirCachette()
	if joueur:GetAttribute("Cache") and os.clock() - cacheDepuis > 0.4 then
		action:FireServer("sortir")
	end
end
UserInputService.JumpRequest:Connect(sortirCachette)
-- S'agripper : en l'air face à un rebord (meuble, camionnette, côté d'un escalier), un second élan juste assez fort pour passer dessus. Garder Saut appuyé suffit.
do
	local filtre, pret = CONFIG.rayon(), 0
	filtre.RespectCanCollide = true
	function DANSES.rebord(h, pied, sens, griffes) -- la hauteur à gravir, ou rien
		local bas = h.Position.Y - pied
		local sol = workspace:Raycast(h.Position, Vector3.new(0, -40, 0), filtre)
		local mur = workspace:Raycast(Vector3.new(h.Position.X, bas + 0.2, h.Position.Z), sens * 2.6, filtre)
		if not (sol and mur) then
			return
		end
		local bras = CONFIG.Grimpe.bras
		local dessus = workspace:Raycast(Vector3.new(mur.Position.X, bas + bras, mur.Position.Z) + sens * 0.7, Vector3.new(0, -bras, 0), filtre)
		if not dessus or dessus.Normal.Y < 0.8 or dessus.Position.Y - sol.Position.Y > CONFIG.Grimpe.haut + griffes or dessus.Position.Y - sol.Position.Y < CONFIG.Grimpe.bas then
			return
		end
		local y = dessus.Position.Y
		if workspace:Raycast(dessus.Position, Vector3.new(0, 4, 0), filtre) or workspace:Raycast(Vector3.new(h.Position.X, y + 1.2, h.Position.Z), sens * 3, filtre) then
			return -- pas la place de s'y tenir
		end
		return y - bas
	end
	-- Le pied vient de quitter le rebord : pendant un dixième de seconde, le saut compte encore.
	local auSol, saute = 0, 0
	RunService.Heartbeat:Connect(function()
		local humain = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
		if humain and humain.FloorMaterial ~= Enum.Material.Air then
			auSol = os.clock()
		end
	end)
	UserInputService.JumpRequest:Connect(function()
		local humain = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
		local t = os.clock()
		if humain and humain.FloorMaterial == Enum.Material.Air and t - auSol < 0.13 and t - saute > 0.5 and humain:GetState() == Enum.HumanoidStateType.Freefall and not joueur:GetAttribute("Cache") then
			saute = t
			humain:ChangeState(Enum.HumanoidStateType.Jumping)
		elseif humain and humain.FloorMaterial ~= Enum.Material.Air then
			saute = t
		end
	end)
	-- Le plongeon part sur un vrai appui, pas sur JumpRequest seul : Roblox le répète tant que Saut est tenu, et un double appui rapide s'y perdait.
	-- Un appui trop tôt (il vient de décoller) n'est pas perdu : il est gardé un quart de seconde et part dès que possible.
	local plongeA, demande, appel = 0, -1, 0
	local function peut() -- { corps, humain, sens }, s'il est en l'air et libre de ses gestes
		local perso = joueur.Character
		local h, humain = perso and perso:FindFirstChild("HumanoidRootPart"), perso and perso:FindFirstChildOfClass("Humanoid")
		if not (h and humain) or h.Anchored or role() == "proprio" and enPartie() or enPartie() and (joueur:GetAttribute("Statut") ~= "actif" or joueur:GetAttribute("Cache")) or humain.FloorMaterial ~= Enum.Material.Air then
			return
		end
		filtre.FilterDescendantsInstances = { perso }
		local sens = (humain.MoveDirection.Magnitude > 0.1 and humain.MoveDirection or h.CFrame.LookVector) * Vector3.new(1, 0, 1)
		return sens.Magnitude > 0.1 and h, humain, sens
	end
	local function plonger()
		local t = os.clock()
		if t > demande or t < plongeA or t - auSol < 0.1 or joueur:GetAttribute("Film") or enPartie() and (joueur:GetAttribute("Endurance") or 100) < CONFIG.Plongeon.mini then
			return
		end
		local h, _, sens = peut()
		if h then
			demande, plongeA = -1, t + CONFIG.Plongeon.repit
			UI.plonger(h, sens.Unit)
			action:FireServer("plongeon")
		end
	end
	local function appuyer()
		if peut() then -- déjà en l'air : c'est le second saut
			demande = os.clock() + 0.25
			plonger()
		end
	end
	UserInputService.InputBegan:Connect(function(q)
		if (q.KeyCode == Enum.KeyCode.Space or q.KeyCode == Enum.KeyCode.ButtonA) and not UserInputService:GetFocusedTextBox() then
			appuyer()
		end
	end)
	RunService.Heartbeat:Connect(plonger)
	UserInputService.JumpRequest:Connect(function() -- tenu : il se hisse sur un rebord ; et, au doigt, c'est le seul signe d'un appui
		local t = os.clock()
		local neuf = t - appel > 0.07
		appel = t
		if neuf and UserInputService.PreferredInput == Enum.PreferredInput.Touch then
			appuyer()
		end
		local h, humain, sens = peut()
		if not h or t < plongeA - CONFIG.Plongeon.repit + 1 then -- en plein plongeon
			return
		end
		local pied = humain.RigType == Enum.HumanoidRigType.R15 and humain.HipHeight + h.Size.Y / 2 or 3
		local monte = enPartie() and t > pret and h.AssemblyLinearVelocity.Y <= 14 and DANSES.rebord(h, pied, sens.Unit, joueur:GetAttribute("Griffes") or 0) -- un saut normal d'abord
		if monte then
			pret = t + CONFIG.Grimpe.repit
			h.AssemblyLinearVelocity = sens.Unit * 8 + Vector3.new(0, math.sqrt(2 * workspace.Gravity * (monte + 0.8)), 0)
			son(SONS.craquement, 0.3)
		end
	end)
end
courir.Pressed:Connect(sortirCachette)
courir.StateChanged:Connect(function()
	if role() ~= "intrus" then
		return
	elseif courseLibre() then
		if not courir:GetState() then
			return
		end
		tenue = not tenue and "sprint" or nil
	end
	majAllure()
end)
local prochainCoup = 0
frapper.Pressed:Connect(function()
	if not role() or not enPartie() or os.clock() < prochainCoup or role() == "intrus" and (joueur:GetAttribute("Statut") ~= "actif" or joueur:GetAttribute("Cache") or workspace:GetServerTimeNow() < (joueur:GetAttribute("KO") or 0)) then
		return
	end
	prochainCoup = os.clock() + (role() == "intrus" and CONFIG.KO.recharge or CONFIG.Capture.repos)
	coup, EFFETS.nieme = 0, (EFFETS.nieme or 0) + 1
	action:FireServer("frapper", camera.CFrame.LookVector)
	if role() == "proprio" and UI.saisir then
		UI.saisir() -- dans Hud : sur qui il a cliqué
	end
end)
-- Emote équipée (ou la danse offerte) : tout le monde la voit.
-- B ouvre la roue, B la ferme. Par deux chemins, l'action de Roblox et la touche brute : le premier arrivé compte.
do
	local derniere = -1
	local function basculerRoue()
		if os.clock() - derniere < 0.15 or enPartie() and role() == "intrus" or not UI.roue or UserInputService:GetFocusedTextBox() then
			return
		end
		derniere = os.clock()
		UI.roue(not UI.roueOuverte)
	end
	danser.Pressed:Connect(basculerRoue)
	UserInputService.InputBegan:Connect(function(i)
		local bavarde = game:GetService("TextChatService"):FindFirstChildOfClass("ChatInputBarConfiguration")
		if i.KeyCode == Enum.KeyCode.B and not (bavarde and bavarde.IsFocused) then
			basculerRoue()
		end
	end)
end

---------------------------------------------------------------- Invites « E » : la touche, l'action, et une barre si on doit maintenir

game:GetService("ProximityPromptService").PromptShown:Connect(function(invite, entree)
	if invite.Style ~= Enum.ProximityPromptStyle.Custom then
		return
	end
	local g = Instance.new("BillboardGui")
	g.Name = "Invite"
	g.Adornee = invite.Parent
	g.Size = UDim2.fromOffset(320, 76)
	g.AlwaysOnTop = true
	g.Active = true
	g.ResetOnSpawn = false
	local tactile = entree == Enum.ProximityPromptInputType.Touch
	local touche = tactile and "" or UserInputService:GetStringForKeyCode(entree == Enum.ProximityPromptInputType.Gamepad and invite.GamepadKeyCode or invite.KeyboardKeyCode)
	-- Une petite plaque : la touche en clair, l'action à côté. Au doigt, toute la plaque se touche.
	local rond = cadre(g, { Classe = "TextButton", AutoButtonColor = false, Text = "", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(0, tactile and 60 or 46), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = NUIT, BackgroundTransparency = 0.16 })
	arrondir(rond, 10, 0)
	local marge, rangee = Instance.new("UIPadding"), Instance.new("UIListLayout")
	marge.PaddingLeft, marge.PaddingRight, marge.Parent = UDim.new(0, 8), UDim.new(0, 14), rond
	rangee.FillDirection, rangee.VerticalAlignment, rangee.Padding, rangee.SortOrder, rangee.Parent = Enum.FillDirection.Horizontal, Enum.VerticalAlignment.Center, UDim.new(0, 9), Enum.SortOrder.LayoutOrder, rond
	local cle = cadre(rond, { Classe = "TextLabel", Size = UDim2.fromOffset(tactile and 42 or 32, tactile and 42 or 32), BackgroundColor3 = OS, Text = touche, TextSize = 21, FontFace = POLICE, TextColor3 = NUIT })
	arrondir(cle, 7, 0)
	if tactile then
		icone(cle, "doigt", 32, UDim2.fromScale(0.5, 0.5))
	end
	local e = Instance.new("UIScale")
	e.Scale = 0.4
	e.Parent = rond
	animer(e, 0.18, { Scale = 1 }, Enum.EasingStyle.Back)
	local nom = texte(rond, invite.ActionText, UDim2.fromOffset(0, 30), nil, 20)
	nom.TextScaled, nom.TextSize, nom.AutomaticSize, nom.LayoutOrder = false, 20, Enum.AutomaticSize.X, 1
	local barre = cadre(g, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, tactile and 66 or 52), Size = UDim2.fromOffset(0, 7), BackgroundColor3 = JAUNE })
	arrondir(barre, 4, 0)
	g.Parent = ecran

	local liens = {
		invite:GetPropertyChangedSignal("ActionText"):Connect(function()
			nom.Text = invite.ActionText
		end),
		invite.PromptButtonHoldBegan:Connect(function()
			animer(barre, invite.HoldDuration, { Size = UDim2.fromOffset(120, 7) }, Enum.EasingStyle.Linear)
		end),
		invite.PromptButtonHoldEnded:Connect(function()
			animer(barre, 0.1, { Size = UDim2.fromOffset(0, 5) })
		end),
		invite.Triggered:Connect(function()
			son(SONS.clic, 0.3)
			e.Scale = 0.8
			animer(e, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
		end),
		rond.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				invite:InputHoldBegin()
			end
		end),
		rond.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
				invite:InputHoldEnd()
			end
		end),
	}
	invite.PromptHidden:Once(function()
		for _, l in liens do
			l:Disconnect()
		end
		g:Destroy()
	end)
end)

---------------------------------------------------------------- Regarder la partie en cours (depuis la place)

local tableauVue = ReplicatedStorage:WaitForChild("PartieEnCours")
local barreVue = cadre(jeu, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(500, 50), BackgroundTransparency = 1, Visible = false })
local cible, nomCible = nil, nil
local function candidats() -- ceux qui tiennent encore, puis le chasseur si c'est un joueur
	local l = {}
	for _, j in UI.bandits() do
		if j ~= joueur and j:GetAttribute("EnPartie") == true and j.Character and j:GetAttribute("Statut") ~= "choix" and (j:GetAttribute("Statut") ~= "attrape") then
			table.insert(l, j:GetAttribute("Role") == "intrus" and 1 or #l + 1, j)
		end
	end
	return l
end
local function regarder(j)
	cible = j
	local sujet = (j or joueur).Character and (j or joueur).Character:FindFirstChildOfClass("Humanoid")
	if sujet then
		camera.CameraSubject = sujet
	end
	nomCible.Text = j and j.DisplayName or "Personne"
end
local function tourner(sens)
	local l = candidats()
	if #l > 0 then
		regarder(l[((table.find(l, cible) or (sens > 0 and 0 or 1)) - 1 + sens) % #l + 1])
	end
end
local suivre, etiquetteVue = bouton(barreVue, " ", CUIR, UDim2.fromOffset(290, 50), nil, function()
	tourner(1)
end, "oeil")
nomCible = etiquetteVue
UI.touche(suivre, "F", UDim2.new(1, -24, 0.5, -2), nil, 24)
UI.touche(bouton(barreVue, "Hall", CUIR, UDim2.fromOffset(198, 50), UDim2.fromOffset(302, 0), function()
	joueur:SetAttribute("Regarde", nil)
end), "L", UDim2.new(1, -24, 0.5, -2), nil, 24)
for a, sens in { [vuePrecedente] = -1, [vueSuivante] = 1 } do
	a.Pressed:Connect(function()
		if barreVue.Visible then
			tourner(sens)
		end
	end)
end
UI.fantome(barreVue, action, function()
	tourner(1)
end)
regarder(nil)
-- Regarder : au hall avec le bouton ou L (script Menu, attribut « Regarde ») ; tout seul quand on est éliminé.
joueur:GetAttributeChangedSignal("Regarde"):Connect(function()
	local oui = joueur:GetAttribute("Regarde") == true
	barreVue.Visible = oui
	game:GetService("ProximityPromptService").Enabled = not oui -- E sert à claquer un placard, pas à parler au comptoir où son corps attend
	regarder(oui and candidats()[1] or nil)
	if sens.basculer then
		sens.basculer()
	end
end)
task.spawn(function()
	local dejaVu = false -- une fois par partie : s'il rentre au hall, on le laisse tranquille
	while true do
		task.wait(0.4)
		local enCours, l = tableauVue:GetAttribute("EnManche") == true, candidats()
		if not enCours then
			dejaVu = false
		end
		if joueur:GetAttribute("Regarde") then
			if not enCours or enPartie() or not l[1] then
				joueur:SetAttribute("Regarde", nil)
			elseif not table.find(l, cible) then -- il est pris : au suivant
				regarder(l[1])
			end
		elseif enCours and not dejaVu and not enPartie() and joueur:GetAttribute("Statut") == "attrape" and l[1] and not UI.dernier() and not joueur:GetAttribute("Film") then
			dejaVu = true
			joueur:SetAttribute("Regarde", true)
		end
	end
end)

---------------------------------------------------------------- Grands moments : annonce du rôle, capture, alarme, résultat

local scene = ecranGui("Scene", 20, true)
local voile = cadre(scene, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1 })
local annonce = cadre(voile, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(0.8, 0.4), BackgroundTransparency = 1 })
local intro = texte(annonce, "", UDim2.fromScale(1, 0.16), nil, 44)
local grand = texte(annonce, "", UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.18), 120, JAUNE)
UI.hante(grand)
local but = texte(annonce, "", UDim2.fromScale(1, 0.14), UDim2.fromScale(0, 0.74), 34)
local function flash(couleur, depart, duree)
	depart = UI.secousses and depart or math.max(depart, 0.8)
	voile.BackgroundColor3 = couleur
	voile.BackgroundTransparency = depart
	animer(voile, duree, { BackgroundTransparency = 1 })
end

-- Caché : deux battants à persiennes se referment, on épie entre les lattes. Les vraies portes deviennent invisibles pour soi.
local battants, persiennes = {}, ecranGui("Persiennes", -4, true) -- sous les alertes
for k, ancre in { 0, 1 } do
	local b = cadre(persiennes, { AnchorPoint = Vector2.new(ancre, 0), Position = UDim2.fromScale(ancre == 0 and -0.55 or 1.55, 0), Size = UDim2.fromScale(0.5, 1), BackgroundTransparency = 1, ZIndex = 0 })
	battants[k] = b
	local function planche(x, y, l, h, rotation)
		local p = cadre(b, { Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(l, h), BackgroundColor3 = rgb(40, 25, 20) })
		local ombre = Instance.new("UIGradient")
		ombre.Rotation = rotation
		ombre.Color = ColorSequence.new(BLANC, rgb(70, 60, 66))
		ombre.Parent = p
	end
	local dehors, milieu = ancre == 0 and 0 or 0.7, ancre == 0 and 0.955 or 0
	planche(0, -0.05, 1, 0.27, 90)
	planche(0, 0.78, 1, 0.3, 90)
	planche(dehors, 0, 0.3, 1, ancre * 180)
	planche(milieu, 0, 0.045, 1, 0)
	for n = 0, 5 do
		planche(0.02, 0.245 + n * 0.092, 0.96, 0.036, 90)
	end
end
-- Sous un lit ou dans la baignoire : une simple fente, noire au-dessus et au-dessous.
local fentes = {}
for k, h in { 0.4, 0.27 } do
	fentes[k] = cadre(persiennes, { AnchorPoint = Vector2.new(0, k - 1), Position = UDim2.fromScale(0, k == 1 and -h or 1 + h), Size = UDim2.fromScale(1, h), BackgroundColor3 = rgb(12, 9, 10), ZIndex = 0 })
end
local portesCachees = {}
joueur:GetAttributeChangedSignal("Cache"):Connect(function()
	local cache = joueur:GetAttribute("Cache") == true
	local fente = cache and joueur:GetAttribute("Fente") == true
	for k, f in fentes do
		animer(f, 0.35, { Position = UDim2.fromScale(0, k == 1 and (fente and 0 or -f.Size.Y.Scale) or (fente and 1 or 1 + f.Size.Y.Scale)) }, Enum.EasingStyle.Quint)
	end
	cache = cache and not fente
	for _, b in battants do
		local gauche = b.AnchorPoint.X == 0
		animer(b, 0.35, { Position = UDim2.fromScale(gauche and (cache and 0 or -0.55) or (cache and 1 or 1.55), 0) }, Enum.EasingStyle.Quint)
	end
	for _, p in portesCachees do
		p.LocalTransparencyModifier = 0
	end
	table.clear(portesCachees)
	local h = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
	if (cache or fente) and h then
		-- On regarde dehors, jamais le mur : le côté vient du serveur, et la vue y est tenue une demi-seconde, le temps que le corps arrive.
		local vers, fin = joueur:GetAttribute("Regard") or h.CFrame.LookVector, os.clock() + 0.5
		for _ = 1, 40 do
			camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, vers)
			task.wait()
			if os.clock() > fin or not joueur:GetAttribute("Cache") then
				break
			end
		end
		if not joueur:GetAttribute("Cache") then
			return
		end
		local filtrage = OverlapParams.new()
		filtrage.FilterDescendantsInstances = { joueur.Character }
		for _, p in fente and {} or workspace:GetPartBoundsInBox(CFrame.lookAlong(h.Position, vers) * CFrame.new(0, 0, -0.8), Vector3.new(4.4, 9, 4.6), filtrage) do
			if p.Name == "Paravent" or math.max(p.Size.X, p.Size.Y, p.Size.Z) < 12 and p.Name ~= "Mur" and p.Name ~= "Trou" and p.Name ~= "Sol" then -- le meuble entier : vu de dedans, ses portes faisaient un mur
				p.LocalTransparencyModifier = 1
				table.insert(portesCachees, p)
			end
		end
	end
end)

-- Les bords de l'écran se perdent dans le noir.
local vignette = cadre(ecranGui("Vignette", -5, true), { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = -1 })
for _, angle in { 0, 90 } do
	local fondu = Instance.new("UIGradient")
	fondu.Rotation = angle
	local t = {}
	for _, q in { { 0, 0.66 }, { 0.05, 0.86 }, { 0.12, 0.96 }, { 0.18, 1 }, { 0.82, 1 }, { 0.88, 0.96 }, { 0.95, 0.86 }, { 1, 0.66 } } do
		table.insert(t, NumberSequenceKeypoint.new(q[1], q[2]))
	end
	fondu.Transparency = NumberSequence.new(t)
	fondu.Parent = cadre(vignette, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), ZIndex = -1 })
end

-- Petit viseur au centre : plus facile de viser une poignée ou le propriétaire.
local viseur = cadre(scene, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = OS, Visible = false, ZIndex = 0 })
arrondir(viseur, 3, 1.5)

function EFFETS.sonne(duree)
	secousse = 1
	son(SONS.choc, 0.8)
	flash(NUIT, 0.05, duree)
	local flou = Instance.new("BlurEffect")
	flou.Size = 34
	flou.Parent = Lighting
	animer(flou, duree, { Size = 0 })
	Debris:AddItem(flou, duree + 0.1)
end
-- Passage dans un trou de raton : un clin d'œil noir, la caméra racle le mur.
function EFFETS.faufile()
	flash(Color3.new(), 0, 0.45)
	secousse = 0.5
end
-- 0:00 : le jour se lève. La cloche, une clarté chaude qui gagne tout, puis le noir, le temps de rentrer au hall.
function EFFETS.aube()
	if not (enPartie() or joueur:GetAttribute("Regarde")) then
		return
	end
	son(9113804436, 1, 1.15)
	if role() == "proprio" then
		son(SONS.grogne, 0.8, 0.6)
	end
	animer(filtre, 2.4, { TintColor = rgb(255, 226, 184), Contrast = -0.05, Saturation = -0.1 })
	voile.BackgroundColor3 = rgb(255, 228, 188)
	animer(voile, CONFIG.Aube - 1.2, { BackgroundTransparency = 0.12 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.wait(CONFIG.Aube - 1)
	animer(voile, 0.8, { BackgroundColor3 = Color3.new(), BackgroundTransparency = 0 })
	for _ = 1, 14 do
		if not enPartie() then
			break
		end
		task.wait(0.5)
	end
	task.wait(0.4)
	if voile.BackgroundTransparency < 0.05 then
		animer(voile, 0.6, { BackgroundTransparency = 1 })
	end
end
-- Écran noir avant une téléportation : on ne voit jamais le décor sauter.
function EFFETS.fondu(duree)
	voile.BackgroundColor3 = Color3.new()
	animer(voile, duree * 0.7, { BackgroundTransparency = 0 })
	task.wait(duree + 0.5)
	if not enPartie() then
		animer(voile, 0.9, { BackgroundTransparency = 1 })
	end
end
-- Le début d'une partie : tout le monde est dans la rue, libre de bouger. En haut de l'écran, les têtes défilent, avec la vraie chance de chacun ; l'une s'arrête, et celui-là se transforme sur place (EFFETS.mue, DEHORS.muer).
-- `d` : { gens = { { compte, nom, chance } … }, choisi } (Partie.tirage) ; le compte 0 est l'ordinateur.
local noirSeul = cadre(ecranGui("Noir", 21, true), { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1 }) -- le noir des scènes : à lui seul, aucun autre effet n'y touche
local function noircir(oui)
	noirSeul.BackgroundTransparency = oui and 0 or 1
end
function EFFETS.roulette(d)
	local P, L, H = UI.P, 150, 196
	local toile = cadre(noirSeul, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.13), Size = UDim2.fromOffset(760, 260), BackgroundTransparency = 1 })
	UI.adapter(toile)
	toile.UIScale.Scale *= 0.78 -- le milieu de l'écran reste libre : on marche pendant ce temps
	UI.graver(texte(toile, "Qui sera le chasseur ?", UDim2.fromOffset(760, 36), UDim2.new(), 28, P.TEXTE), 1.2)
	local fenetre = cadre(toile, { Position = UDim2.fromOffset(0, 52), Size = UDim2.fromOffset(760, H + 8), BackgroundColor3 = P.FOND, BackgroundTransparency = 0.45, ClipsDescendants = true })
	UI.arrondir(fenetre, 5)
	local bande, cartes, n = cadre(fenetre, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }), {}, #d.gens
	local but_ = 24 // n * n + d.choisi -- la carte où elle s'arrête
	for k = 1, but_ + 4 do
		local g = d.gens[(k - 1) % n + 1]
		local c = cadre(bande, { Position = UDim2.new(0.5, (k - 0.5) * L - L / 2 + 5, 0, 4), Size = UDim2.fromOffset(L - 10, H), BackgroundColor3 = P.CARTE })
		UI.arrondir(c, 5, 1, P.SURVOL)
		if g[1] == 0 then
			UI.image(c, "tete_" .. UI.traqueur(), UDim2.fromOffset(110, 110), UDim2.fromOffset(15, 10), Vector2.zero)
		else -- la tête du compte, fournie par Roblox : toujours lisible
			cadre(c, { Classe = "ImageLabel", BackgroundColor3 = P.FOND, Position = UDim2.fromOffset(15, 10), Size = UDim2.fromOffset(110, 110), Image = "rbxthumb://type=AvatarHeadShot&id=" .. math.abs(g[1]) .. "&w=150&h=150" })
		end
		local nom = texte(c, g[2], UDim2.new(1, -12, 0, 22), UDim2.fromOffset(6, 126), 18, P.DOUX, UI.CORPS)
		nom.TextTruncate = Enum.TextTruncate.AtEnd
		texte(c, g[3] .. " %", UDim2.new(1, 0, 0, 32), UDim2.fromOffset(0, 152), 28, P.TEXTE)
		cartes[k] = c
	end
	for _, y in { 48, 52 + H + 12 } do -- le repère : un trait au-dessus, un autre dessous, rien sur les visages
		cadre(toile, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(380, y), Size = UDim2.fromOffset(3, 16), BackgroundColor3 = P.ROUGE })
	end
	local t0, duree, cran = os.clock(), n > 1 and 3.4 or 1.6, -1
	local arret = (but_ - 0.5) * L - L / 2 + 5 + (L - 10) / 2
	local depart = arret - (n > 1 and but_ - 2 or 5) * L
	repeat
		local u = math.min((os.clock() - t0) / duree, 1)
		local x = depart + (arret - depart) * (1 - (1 - u) ^ 4)
		bande.Position = UDim2.fromOffset(-x, 0)
		if x // L ~= cran then
			cran = x // L
			son(SONS.clic, 0.25, 0.7 + 0.5 * (1 - u))
		end
		task.wait()
	until u >= 1 or not enPartie()
	son(SONS.stinger, 0.7, 0.8)
	local elu = cartes[but_]
	elu.ZIndex, elu.UIStroke.Color, elu.UIStroke.Thickness = 3, P.ROUGE, 3
	animer(elu, 0.3, { BackgroundColor3 = rgb(74, 16, 20) })
	for k, c in cartes do
		if k ~= but_ then
			animer(c, 0.3, { BackgroundTransparency = 0.7 })
		end
	end
	task.wait(0.9)
	toile:Destroy()
end
function EFFETS.role(_, _, d)
	noirSeul.BackgroundTransparency = 1
	task.wait(0.4)
	action:FireServer("arrive") -- tout de suite : on se promène pendant la roulette
	voile.BackgroundColor3 = Color3.new()
	animer(voile, 0.9, { BackgroundTransparency = 1 })
	local ok, erreur = pcall(function()
		if d and enPartie() then
			task.wait(0.7)
			EFFETS.roulette(d)
			local q = d.gens[d.choisi]
			if q[1] ~= 0 then -- l'ordinateur ne s'annonce pas (demande du créateur)
				local dit = UI.hante(UI.graver(texte(noirSeul.Parent, q[1] == joueur.UserId and "Tu es le chasseur" or q[2] .. " est le chasseur", UDim2.fromScale(0.8, 0.09), UDim2.fromScale(0.1, 0.15), 46, UI.P.TEXTE), 1))
				task.wait(3)
				animer(dit, 0.5, { TextTransparency = 1 })
				task.wait(0.5)
				dit:Destroy()
			end
		end
	end)
	if not ok then
		warn("Roulette : " .. tostring(erreur))
	end
	noirSeul:ClearAllChildren()
end
-- La transformation, vue de chacun. L'élu se voit de l'extérieur, trois secondes et demie ; les autres gardent leurs yeux et leurs jambes.
function EFFETS.mue(perso)
	local h = perso and perso:FindFirstChild("HumanoidRootPart")
	if not h then
		return
	end
	local moi, t0, Lighting = perso == joueur.Character, os.clock(), game:GetService("Lighting")
	local NAIT = CONFIG.Mue.nait -- le corps change dans le noir ; un demi-souffle plus tard, il hurle
	local pres = math.clamp(1.15 - (h.Position - camera.CFrame.Position).Magnitude / 80, 0.15, 1)
	-- Pour tout le monde : on doit voir. Une lumière le suit, l'image rougit à peine ; un éclair cache l'instant où le corps change.
	local image, lampe, jour = Instance.new("ColorCorrectionEffect"), piece(Vector3.one * 0.2, PAPIER, nil, nil, workspace), Instance.new("PointLight")
	image.Name, image.Parent, lampe.Transparency = "Mue", Lighting, 1
	jour.Color, jour.Range, jour.Brightness, jour.Shadows, jour.Parent = rgb(255, 226, 200), 26, 2.6, true, lampe
	Debris:AddItem(image, 7)
	Debris:AddItem(lampe, 6.5)
	local monte = son(9112824558, 0.1, 0.8)
	if monte then
		animer(monte, NAIT, { Volume = 0.9 * pres, PlaybackSpeed = 1.7 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	end
	local devant = h.CFrame * Vector3.new(3.4, 4.6, -6.4)
	lampe.Position = devant
	task.spawn(function()
		for k, a in ipairs(CONFIG.Mue) do
			task.wait(math.max(a - (os.clock() - t0), 0))
			if not h.Parent then
				return
			end
			secousse = math.max(secousse, (0.1 + k * 0.05) * pres)
			image.TintColor = Color3.new(1, 1, 1):Lerp(ROUGE, 0.08 + 0.05 * k)
			animer(image, 0.4, { TintColor = Color3.new(1, 1, 1):Lerp(ROUGE, 0.03 * k) })
			UI.poussiere(workspace, h.Position + Vector3.new(0, -2, 0), 2 + k, 1.2, NUIT, 0.9) -- à ses pieds : elle ne le cache pas
		end
		task.wait(math.max(NAIT - 0.12 - (os.clock() - t0), 0))
		if monte then
			monte:Stop()
		end
		if not h.Parent then
			return
		end
		image.Brightness, image.TintColor = UI.secousses and 0.75 or 0.2, rgb(255, 208, 196)
		animer(image, 0.7, { Brightness = 0, TintColor = Color3.new(1, 1, 1) })
		UI.poussiere(workspace, h.Position, 14, 3.2, NUIT, 1.1)
		jour.Color = rgb(255, 150, 120)
		task.wait(math.max(NAIT + 0.55 - (os.clock() - t0), 0))
		secousse = math.max(secousse, 1.1 * pres)
		son(SONS.choc, 0.9 * pres, 0.55)
		local sol = h.Position - Vector3.new(0, 2.6, 0)
		for k = 0, 7 do -- une couronne de poussière part de ses pieds
			UI.poussiere(workspace, sol + CFrame.Angles(0, k * math.pi / 4, 0).LookVector * 4, 3, 2.2, rgb(58, 52, 48), 1.4)
		end
	end)
	if not moi then
		return
	end
	joueur:SetAttribute("Film", true)
	camera.CameraType = Enum.CameraType.Scriptable
	local face = h.CFrame.LookVector * Vector3.new(1, 0, 1)
	face = face.Magnitude > 0.1 and face.Unit or -Vector3.zAxis
	local filtre_ = CONFIG.rayon()
	filtre_.FilterDescendantsInstances = { perso }
	local ok, erreur = pcall(function()
		-- Un seul plan, de face, en pied, qui recule quand la bête se déplie : on comprend tout du premier coup.
		repeat
			local t = os.clock() - t0
			local u = math.clamp((t - NAIT) / 0.9, 0, 1)
			u = u * u * (3 - 2 * u)
			local angle, loin, haut, vise, champ = 24 - t * 3, 9.6 + u * 4.2, 1.7 - u * 1.9, 0.1 + u * 2.3, 56
			local but = h.Position + Vector3.new(0, vise, 0)
			local vers = CFrame.Angles(0, math.rad(angle), 0) * face * loin + Vector3.new(0, haut - vise, 0)
			local mur = workspace:Raycast(but, vers, filtre_)
			local oeil = mur and mur.Position - vers.Unit * 0.6 or but + vers
			local force = (t > NAIT + 0.55 and math.exp((NAIT + 0.55 - t) * 3) * 0.4 or 0) * (UI.secousses and 1 or 0.1)
			camera.FieldOfView = champ
			camera.CFrame = CFrame.lookAt(oeil, but) * CFrame.new(math.noise(t * 17, 1) * force, math.noise(t * 17, 5) * force, 0) * CFrame.Angles(0, 0, math.noise(t * 13, 8) * force * 0.2)
			task.wait()
		until t > NAIT + 1.9 or not h.Parent or not enPartie()
	end)
	camera.CameraType = Enum.CameraType.Custom
	joueur:SetAttribute("Film", nil)
	if not ok then
		warn("Transformation : " .. tostring(erreur))
	end
end
-- Le cerf entend un craquement du côté du bruit, le même pour un vrai raton et pour un leurre.
local prochaineOreille = 0
local function entendre(position)
	if os.clock() < prochaineOreille then
		return
	end
	prochaineOreille = os.clock() + 1.5 -- un sprint fait du bruit sans arrêt
	local ici = camera.CFrame.Position
	local ecart = position - ici
	local p = piece(Vector3.one * 0.2, PAPIER, nil, nil, workspace)
	p.Transparency = 1
	p.Position = ici + (ecart.Magnitude > 16 and ecart.Unit * 16 or ecart) -- ramené assez près pour bien entendre d'où il vient
	local s = Instance.new("Sound")
	s.SoundId, s.SoundGroup = "rbxassetid://" .. SONS.craquement, UI.effets
	s.Volume, s.PlaybackSpeed, s.RollOffMinDistance = 1.1 - math.min(ecart.Magnitude, 60) / 60 * 0.6, 1.25, 16
	s.Parent = p
	s:Play()
	Debris:AddItem(p, 4)
end
-- Silhouette rouge à travers les murs, là où un intrus vient de faire du bruit.
function EFFETS.bruit(perso)
	if not perso then
		return
	end
	local racineBruit = perso:FindFirstChild("HumanoidRootPart")
	if racineBruit then
		entendre(racineBruit.Position)
	end
	local h = perso:FindFirstChild("Trahi")
	if not h then
		h = Instance.new("Highlight")
		h.Name = "Trahi"
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.FillColor, h.OutlineColor = ROUGE, Color3.new(1, 1, 1)
		h.Parent = perso
	end
	h.FillTransparency, h.OutlineTransparency = 0.15, 0
	local jeton = os.clock()
	h:SetAttribute("Jeton", jeton)
	animer(h, 1.4, { FillTransparency = 1, OutlineTransparency = 1 }, Enum.EasingStyle.Quint)
	task.delay(1.5, function()
		if h.Parent and h:GetAttribute("Jeton") == jeton then
			h:Destroy()
		end
	end)
end
function EFFETS.touche(mou)
	UI.tituber(mou)
	UI.vibrer("GameplayExplosion")
	secousse = 1
	flash(ROUGE, 0.35, 0.5)
	gerbe("sang", (camera.CFrame * CFrame.new(0.3, -0.5, -2.6)).Position)
	if sens.assourdir then
		sens.assourdir()
	end
end
function EFFETS.aterre(mou)
	UI.suivre(joueur, mou)
end
-- Toutes les 45 secondes. Le chasseur : une silhouette là où était chacun, à travers les murs, qui se défait en quelques secondes ; elle ne bouge pas, le voleur si.
-- Le voleur : son cœur, un voile bref. Les voix sont dans Hud.
function EFFETS.vision(points)
	son(SONS.choc, 0.35, 0.6)
	if not points then
		flash(NUIT, 0.55, 0.9)
		secousse = math.max(secousse, 0.3)
		return
	end
	flash(ROUGE, 0.75, 0.8)
	for _, p in points do
		local m = Instance.new("Model")
		for _, d in { { 1.5, 2.1, 0.8, 0, 3.1, 0 }, { 0.62, 2.1, 0.7, -0.4, 1.05, 0 }, { 0.62, 2.1, 0.7, 0.4, 1.05, 0 }, { 0.5, 2, 0.6, -1.05, 3.1, 0 }, { 0.5, 2, 0.6, 1.05, 3.1, 0 }, { 1.05, 1.15, 1.05, 0, 4.8, 0 } } do
			local q = Instance.new("Part")
			q.Size, q.CFrame = Vector3.new(d[1], d[2], d[3]), CFrame.new(p) * CFrame.new(d[4], d[5], d[6])
			q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Material, q.Color, q.Transparency = true, false, false, false, false, Enum.Material.SmoothPlastic, NUIT, 0.6
			q.Parent = m
			animer(q, CONFIG.Vision.duree, { Transparency = 1 })
		end
		local h = Instance.new("Highlight")
		h.DepthMode, h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = Enum.HighlightDepthMode.AlwaysOnTop, ROUGE, Color3.new(1, 1, 1), 0.35, 0.3
		h.Parent, m.Parent = m, workspace
		animer(h, CONFIG.Vision.duree, { FillTransparency = 1, OutlineTransparency = 1 }, Enum.EasingStyle.Quad)
		Debris:AddItem(m, CONFIG.Vision.duree + 0.1)
	end
end
local function adversaire() -- la racine de l'ennemi le plus proche
	local proche, distance = nil, math.huge
	local corps = role() == "intrus" and game:GetService("CollectionService"):GetTagged("CerfBot") or {}
	for _, j in UI.bandits() do
		if j ~= joueur and j.Character and j:GetAttribute("Role") and j:GetAttribute("Role") ~= role() then
			table.insert(corps, j.Character)
		end
	end
	for _, m in corps do
		local h = m:FindFirstChild("HumanoidRootPart")
		local d = h and (h.Position - camera.CFrame.Position).Magnitude or math.huge
		if d < distance then
			proche, distance = h, d
		end
	end
	return proche
end
function EFFETS.flacon(id) -- la ligne et la teinte sont dans Hud
	for _, f in CONFIG.Flacons do
		if type(f) == "table" and f.id == id then
			flash(f.couleur, 0.6, 0.7)
			if id == "vitesse" then
				UI.elan = os.clock() + f.duree -- la vue s'élargit
			elseif id == "vision" then
				local h, cible = Instance.new("Highlight"), adversaire()
				h.DepthMode, h.FillColor, h.OutlineColor, h.FillTransparency, h.OutlineTransparency = Enum.HighlightDepthMode.AlwaysOnTop, ROUGE, ROUGE, 0.55, 0.15
				h.Adornee, h.Parent = cible and cible.Parent, workspace
				animer(h, f.duree, { FillTransparency = 1, OutlineTransparency = 0.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
				Debris:AddItem(h, f.duree)
			end
		end
	end
end
function EFFETS.frappe(touche)
	secousse = touche and 0.8 or 0.25
	UI.vibrer("GameplayCollision")
	local h = touche and adversaire()
	if h then
		local vers = camera.CFrame.Position - h.Position
		gerbe("choc", h.Position + Vector3.new(0, 1, 0) + vers.Unit * math.min(vers.Magnitude * 0.5, 1.6))
	end
	if h and role() == "proprio" then
		gerbe("sang", h.Position + Vector3.new(0, 1.2, 0))
	end
	if touche and role() == "proprio" then -- impact sec : éclat clair (le rouge veut dire « tu es blessé »), os qui craque, vue qui se resserre
		flash(rgb(255, 232, 190), 0.55, 0.16)
		son(SONS.os, 0.8)
		if UI.secousses then
			camera.FieldOfView -= 9
		end
	elseif touche then
		flash(BLANC, 0.6, 0.3)
	end
end
-- Un objet vient de tomber là : le chasseur voit d'où vient le bruit.
function EFFETS.leurre(position)
	entendre(position)
	local p = piece(Vector3.one * 0.2, PAPIER, nil, nil, workspace)
	p.Transparency, p.Position = 1, position
	local g = Instance.new("BillboardGui")
	g.Size, g.AlwaysOnTop, g.Adornee, g.ResetOnSpawn = UDim2.fromOffset(64, 64), true, p, false
	g.Parent = ecran
	icone(g, "bruit", 52, UDim2.fromScale(0.5, 0.5))
	task.wait(2)
	g:Destroy()
	p:Destroy()
end
-- Le joueur chasseur voit la mise à mort au bout de ses propres bras, dans la vraie pièce, avec sa lumière et ses ombres. La caméra suit le geste : elle plonge avec le corps, encaisse les chocs.
-- Lui voit autre chose que les copains : un corps à corps à deux mains, le visage de sa proie plein l'écran (demande du créateur, 97.1). Rien ne se détache, ni chair ni plaie : règle de Roblox.
-- Mêmes champs que UI.MORTS, plus regards : { instant, hauteur du regard en degrés, champ, de combien il se baisse }. Même durée, même endroit où le corps reste.
-- Tout se place depuis son oeil (m.oeil) ; mains(t, m, r) dit où vont ses poignets et vers où pointent ses doigts, et EFFETS.saisir y amène les bras.
do
	local g = UI.gestes
	local T, douce, sec, HAUT = g.T, g.douce, g.sec, Vector3.yAxis
	local REPOS = { Waist = T(-7), LeftShoulder = T(40, 0, -10), RightShoulder = T(40, 0, 10), LeftElbow = T(50), RightElbow = T(50) }
	local function corps(t, ouvre)
		return g.meler(REPOS, {}, 0), 0, ouvre
	end
	local function tendu(t, force) -- il agrippe les poignets qui le serrent : ses bras viennent vers toi
		local p, s = g.lutter(t, force), math.sin(t * 15) * force
		p.LeftShoulder, p.RightShoulder, p.LeftElbow, p.RightElbow = T(84 + s * 8, 0, 20), T(80 - s * 9, 0, -20), T(30 - s * 12), T(34 + s * 10)
		return p
	end
	-- Une prise : au cou à gauche, sur le côté du crâne à droite. `dx` : la main du crâne entraîne la tête.
	local function empoigner(m, r, dx)
		local tete, buste = r.modele.Head.Position, r.modele.UpperTorso.CFrame
		local d = m.oeil.RightVector
		local cou = r.modele.UpperTorso.Position + buste.UpVector * r.modele.UpperTorso.Size.Y * 0.44
		return { cou - d * 0.66 - m.avant * 0.4 + HAUT * 0.16, d * 0.62 + m.avant * 0.8 + HAUT * 0.15 }, { tete + d * (0.82 - dx) - m.avant * (0.3 + dx * 0.5) + HAUT * 0.1, m.avant * (0.75 - dx * 0.5) - d * (0.62 + dx * 0.4) + HAUT * 0.34 }
	end
	EFFETS.MAINS = {
		-- La nuque : une main à la gorge, l'autre sur le crâne. Il serre, ça résiste, un seul coup sec. Il le regarde, puis il ouvre les mains.
		gorge = { meurt = 1.38, chocs = { { 0.26, 0.5 }, { 1.36, 1.3 }, { 2.34, 0.7 } }, gicle = { { 0.28, 0, 4, 4 } },
			sons = { { 0.24, "contre", 1.3 }, { 0.6, "tension", 1.3 }, { 1.34, "rupture", 1.8 }, { 2.3, "sol", 1.5 }, { 2.32, "chute", 1.1 } },
			regards = { { 0, 0, 68 }, { 0.3, -2, 60 }, { 1.3, -1, 43 }, { 1.42, -4, 60 }, { 1.95, -6, 48 }, { 2.36, -42, 62 }, { 2.7, -6, 66 } },
			corps = function(t)
				return corps(t, 0.12 + 0.35 * douce(0.6, 1.25, t))
			end,
			proie = function(t, m, r)
				local force = douce(0.6, 1.25, t) * (t < 1.34 and 1 or 0)
				local cou = m.oeil * Vector3.new(math.sin(t * 47) * 0.035 * force, -0.86 + 0.16 * douce(0.3, 1.2, t) - 0.1 * douce(1.4, 1.7, t), -4.3 + 1.7 * sec(0, 0.26, t))
				local mou = g.inerte(t, 1.3 * math.exp(-math.max(t - 1.36, 0) * 2.2))
				mou.Neck = T(-10, 30, -24) -- la tête est restée de travers
				local pose = tendu(t, 1 - force * 0.5)
				pose.Neck = T(6 * force, -20 * force + math.sin(t * 47) * 1.6 * force, 9 * force)
				return g.tomber(t, 1.98, CFrame.lookAlong(cou, -m.avant) * CFrame.new(0, -r.cou, 0), g.meler(pose, mou, sec(1.3, 1.39, t)), m, 0.36)
			end,
			mains = function(t, m, r)
				local a, b = empoigner(m, r, 0.5 * sec(1.3, 1.39, t))
				return a, b, sec(0.02, 0.26, t) * (1 - douce(1.96, 2.16, t))
			end },
		-- Le fracas : soulevé, contre le sol, deux fois ; puis il appuie jusqu'à ce que ça ne bouge plus.
		lancer = { meurt = 1.5, chocs = { { 0.24, 0.4 }, { 0.8, 1.2 }, { 1.36, 1.5 } }, gicle = { { 0.8, 3, 7, 8 }, { 1.36, 5, 7, 5 } },
			sons = { { 0.22, "contre", 1.2 }, { 0.8, "choc", 1.9 }, { 0.82, "sol", 1.2 }, { 1.36, "choc", 2 }, { 1.38, "rupture", 1.4 }, { 1.7, "tension", 0.8 } },
			regards = { { 0, 0, 66 }, { 0.3, -2, 58 }, { 0.58, 14, 62 }, { 0.82, -50, 58, 1.7 }, { 0.96, -47, 58, 1.5 }, { 1.18, 10, 62 }, { 1.38, -50, 56, 2.1 }, { 1.95, -48, 44, 2.5 }, { 2.2, -42, 58, 1 }, { 2.5, -4, 66 } },
			corps = function(t)
				return corps(t, (t > 0.62 and t < 0.96 or t > 1.22 and t < 2) and 0.5 or 0.12)
			end,
			proie = function(t, m, r)
				local bas = math.max(sec(0.62, 0.8, t) * (1 - douce(0.94, 1.14, t)), sec(1.2, 1.36, t))
				local haut = math.max(douce(0.28, 0.58, t) * (1 - douce(0.6, 0.8, t)), douce(0.94, 1.18, t) * (1 - sec(1.2, 1.36, t)))
				local appuie = douce(1.45, 1.8, t)
				local debout = CFrame.lookAlong(m.oeil * Vector3.new(0, -0.8 + 1.05 * haut, -4.3 + 1.7 * sec(0, 0.24, t)), -m.avant) * T(-14 * haut)
				local sol = CFrame.fromMatrix(Vector3.new(0, (r.sol or m.oeil.Y - 5.4) + 0.62 - 0.05 * appuie, 0) + (m.oeil * Vector3.new(0, 0, -3)) * Vector3.new(1, 0, 1), -m.oeil.RightVector, m.avant) -- sur le dos, il voit son visage
				local lutte = tendu(t, t < 0.8 and 1 or 0.6)
				lutte.LeftHip, lutte.RightHip = T(-10 + math.sin(t * 16) * 20), T(-14 - math.sin(t * 16) * 20)
				return g.tomber(t, 2, debout:Lerp(sol, bas) * CFrame.new(0, -r.cou, 0), g.meler(lutte, g.inerte(t, 0.4), douce(1.38, 1.75, t)), m, 0.32)
			end,
			mains = function(t, m, r)
				local buste = r.modele.UpperTorso
				local u, d, f = buste.CFrame.UpVector, m.oeil.RightVector, buste.CFrame.LookVector
				local p = buste.Position + u * buste.Size.Y * 0.3 + f * 0.75
				return { p - d * 0.75 - u * 0.1, -f * 0.75 + d * 0.5 + m.avant * 0.3 }, { p + d * 0.75 - u * 0.1, -f * 0.75 - d * 0.5 + m.avant * 0.3 }, sec(0.02, 0.24, t) * (1 - douce(1.98, 2.2, t))
			end },
		-- La morsure : attiré contre la gueule, à deux mains ; il secoue. Puis il ouvre les mains.
		ombre = { meurt = 1.3, chocs = { { 0.52, 1.1 }, { 0.92, 0.5 }, { 1.2, 0.5 }, { 1.48, 0.45 } }, gicle = { { 0.54, 3, 5, 5 }, { 1.2, 2, 4, 3 } },
			sons = { { 0.24, "contre", 1.1 }, { 0.5, "morsure", 1.6 }, { 0.86, "dechire", 0.8 }, { 1.2, "rupture", 1.2 }, { 1.46, "tension", 0.9 }, { 2.24, "sol", 1.2 } },
			regards = { { 0, 0, 68 }, { 0.38, 0, 56 }, { 0.54, -4, 66 }, { 1.7, -6, 58 }, { 2.25, -34, 62 }, { 3, 0, 66 } },
			corps = function(t)
				return corps(t, t < 0.5 and douce(0.1, 0.45, t) or t < 1.9 and 0.3 or 0.2)
			end,
			proie = function(t, m, r)
				local mord = sec(0.36, 0.52, t)
				local secoue = math.sin((t - 0.72) * 11.2) * douce(0.7, 0.85, t) * (1 - douce(1.65, 1.9, t))
				local cou = m.oeil * Vector3.new(0.34 * mord + secoue * 0.3, -0.9 + 0.1 * mord, -4.3 + 1.55 * sec(0, 0.24, t) + 1 * mord)
				local pose = g.meler(tendu(t, 1 - douce(0.9, 1.3, t)), g.inerte(t, 1), douce(1, 1.35, t))
				pose.Neck = T(-8 * mord, 10 * mord, (-24 - secoue * 10) * mord) -- la tête part de côté, la gorge offerte
				pose.LeftHip, pose.RightHip = (pose.LeftHip or CFrame.identity) * T(0, 0, secoue * 24), (pose.RightHip or CFrame.identity) * T(0, 0, secoue * 24)
				return g.tomber(t, 1.9, CFrame.lookAlong(cou, -m.avant) * T(0, 0, secoue * 16) * CFrame.new(0, -r.cou, 0), pose, m, 0.4)
			end,
			mains = function(t, m, r)
				local buste = r.modele.UpperTorso
				local u, d = buste.CFrame.UpVector, buste.CFrame.RightVector
				local p = buste.Position + u * buste.Size.Y * 0.2
				return { p + d * (buste.Size.X * 0.5 + 0.55) - m.avant * 0.4, m.avant * 0.85 - d * 0.35 + u * 0.3 }, { p - d * (buste.Size.X * 0.5 + 0.55) - m.avant * 0.4, m.avant * 0.85 + d * 0.35 + u * 0.3 }, sec(0.02, 0.24, t) * (1 - douce(1.88, 2.1, t))
			end },
	}
	local function tourne(a, b) -- la rotation qui amène a sur b
		local axe = a:Cross(b)
		if axe.Magnitude < 1e-4 then
			return CFrame.identity
		end
		return CFrame.fromAxisAngle(axe.Unit, math.atan2(axe.Magnitude, a:Dot(b)))
	end
	-- Les deux bras d'un corps cloné, avant qu'on ne le pose. Rend saisir(cible gauche, cible droite, force) : épaule, coude et poignet vont chercher ce qu'il tient. Du corps, on ne voit que les bras : l'épaule avance s'il le faut.
	function EFFETS.saisir(corps_, oeil)
		local L = {}
		for k, nom in { "Left", "Right" } do
			local b = { groupes = { {}, {}, {} }, cote = k == 1 and -1 or 1 }
			for n, x in { "Shoulder", "Elbow", "Wrist" } do
				local c = corps_:FindFirstChild(nom .. x, true)
				b[n] = c and c:IsA("AnimationConstraint") and c.Attachment1 or nil
			end
			for _, p in corps_:GetDescendants() do
				local l = p:IsA("BasePart") and p:FindFirstChildOfClass("WeldConstraint")
				local membre = l and l.Part0 and l.Part0.Name or p.Name
				local n = p:IsA("BasePart") and table.find({ nom .. "UpperArm", nom .. "LowerArm", nom .. "Hand" }, membre)
				if n then
					table.insert(b.groupes[n], p)
				end
			end
			L[k] = b[1] and b[2] and b[3] and b or false
		end
		return function(gauche, droite, force)
			for k, but in { gauche, droite } do
				local b = L[k]
				if b and force > 0 then
					local function ou(n)
						return (b[n].Parent.CFrame * b[n].CFrame).Position
					end
					local function porter(de, tour, pivot, vers)
						for n = de, 3 do
							for _, p in b.groupes[n] do
								p.CFrame = CFrame.new(vers) * tour * CFrame.new(-pivot) * p.CFrame
							end
						end
					end
					local S, E, W = ou(1), ou(2), ou(3)
					local P1 = W:Lerp(but[1], force)
					local h, l = (E - S).Magnitude, (W - E).Magnitude
					local loin = (P1 - S).Magnitude
					local long = math.clamp(loin, math.abs(h - l) + 0.1, (h + l) * 0.94)
					local dir = (P1 - S).Unit
					local S2 = P1 - dir * long
					local a = (h * h - l * l + long * long) / (2 * long)
					local pli = oeil.RightVector * b.cote * 0.45 - Vector3.yAxis -- le coude tombe, en dehors
					pli = (pli - dir * pli:Dot(dir)).Unit
					local E2 = S2 + dir * a + pli * math.sqrt(math.max(h * h - a * a, 0))
					porter(1, tourne(E - S, E2 - S2), S, S2)
					porter(2, tourne(ou(3) - E2, P1 - E2), E2, E2)
					local main = b[3].Parent.Position - P1
					if main.Magnitude > 0.05 then
						porter(3, CFrame.identity:Lerp(tourne(main, but[2].Unit * main.Magnitude), force), P1, P1)
					end
				end
			end
		end
	end
end
function EFFETS.prise(source, genre, legende, fin)
	local main = joueur.Character and joueur.Character:FindFirstChild("Deguisement")
	main = main and main:FindFirstChild("Corps")
	local M = EFFETS.MAINS[genre or ""]
	if not (source and main and M and fin and source:FindFirstChild("Head")) then
		warn("Mise à mort : rien à montrer au chasseur (" .. tostring(genre) .. ", proie " .. tostring(source) .. ", corps " .. tostring(main) .. ")")
		return
	end
	local monde = Instance.new("Folder")
	monde.Name, monde.Parent = "Prise", workspace
	local bras = main:Clone()
	for _, p in bras:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.LocalTransparencyModifier = true, false, false, false, 0
			p.Transparency = p:GetAttribute("Avant") or p.Transparency
		end
	end
	local arme = bras:FindFirstChild("Hache", true)
	if arme then
		arme:Destroy() -- à mains nues
	end
	local bouger, saisir = articuler(bras), EFFETS.saisir(bras, camera.CFrame)
	for _, p in bras:GetDescendants() do -- du chasseur, on ne garde que les mains et les bras
		local l = p:IsA("BasePart") and p:FindFirstChildOfClass("WeldConstraint")
		local membre = l and l.Part0 and l.Part0.Name or p.Name
		if p:IsA("BasePart") and not membre:find("Hand") and not membre:find("Arm") then
			p.Transparency = 1
		end
	end
	local typeAvant, champAvant, oeil = camera.CameraType, camera.FieldOfView, camera.CFrame.Position
	local base = CFrame.lookAlong(oeil, (joueur.Character.HumanoidRootPart.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit)
	local r = UI.proie(source, monde)
	r.sol = joueur.Character.HumanoidRootPart.Position.Y - 3
	UI.partir(r, source, fin)
	bras.Parent = monde
	local lueur = piece(Vector3.one * 0.2, PAPIER, nil, nil, monde) -- de quoi le voir, même dans une pièce éteinte
	lueur.Transparency = 1
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = 14, 1.5, rgb(255, 214, 180), true, lueur
	local net = Instance.new("DepthOfFieldEffect") -- la pièce se brouille derrière sa proie
	net.Name, net.FocusDistance, net.InFocusRadius, net.NearIntensity, net.FarIntensity, net.Parent = "Prise", 3.5, 3, 0, UserInputService.PreferredInput == Enum.PreferredInput.Touch and 0 or 0.55, game:GetService("Lighting")
	local mot = texte(scene, legende, UDim2.fromScale(0.5, 0.045), UDim2.fromScale(0.25, 0.84), 24, UI.P.TEXTE)
	camera.CameraType, UI.happe = Enum.CameraType.Scriptable, true
	local ok, erreur = pcall(function()
		local t0, t, dits, choc, chocA = os.clock(), 0, 0, 0, 0
		local L, doux = M.regards, not UI.secousses
		while t < UI.MORTS[genre].monde and enPartie() do
			t = os.clock() - t0
			local pose, _, ouvre = M.corps(t)
			bouger(base * CFrame.new(0, -4.75, -0.35), pose, nil, 2 + 20 * (ouvre or 0))
			local m = UI.prises(bras)
			m.avant, m.bouche = base.LookVector, (base * CFrame.new(0, -0.8, -1.7)).Position
			m.fin, m.oeil = UI.reste(fin), base
			UI.eteindre(UI.noirceur(M, t))
			local coup_ = UI.executer(genre, t, r, m, M)
			saisir(M.mains(t, m, r))
			if coup_ then
				choc, chocA = coup_, t
				UI.vibrer("GameplayCollision")
			end
			local k = 1
			while k < #L - 1 and t > L[k + 1][1] do
				k += 1
			end
			local a, b = L[k], L[k + 1]
			local u = math.clamp((t - a[1]) / (b[1] - a[1]), 0, 1)
			u = u * u * (3 - 2 * u)
			local saute = doux and 0 or choc * math.exp(-(t - chocA) * 7) * 3.2
			camera.CFrame = base * CFrame.new(0, -((a[4] or 0) + ((b[4] or 0) - (a[4] or 0)) * u), 0) * CFrame.Angles(math.rad(a[2] + (b[2] - a[2]) * u + (math.random() - 0.5) * saute), math.rad((math.random() - 0.5) * saute), math.rad((math.random() - 0.5) * saute * 1.6))
			camera.FieldOfView = a[3] + (b[3] - a[3]) * u + saute * 1.4
			lueur.CFrame = base * CFrame.new(0.6, 0.9, 0.2)
			mot.TextTransparency = math.clamp(1 - (t - UI.MORTS[genre].monde + 0.9) / 0.3, 0, 1)
			while M.sons[dits + 1] and t >= M.sons[dits + 1][1] do
				dits += 1
				UI.bruitage(M.sons[dits][2], M.sons[dits][3])
			end
			if UI.temoinPrise then
				UI.temoinPrise(camera, monde, t, r)
			end
			task.wait()
		end
	end)
	camera.CameraType, camera.FieldOfView, UI.happe = typeAvant ~= Enum.CameraType.Scriptable and typeAvant or Enum.CameraType.Custom, champAvant, nil
	UI.eteindre(0)
	net:Destroy()
	mot:Destroy()
	monde:Destroy()
	if not ok then
		warn("Mise à mort : " .. tostring(erreur))
	end
end
function UI.trembler(force)
	secousse = math.max(secousse, force)
end
function EFFETS.attrape(proprio)
	UI.captureA = os.clock() -- le HUD le lit : la vraie scène est lancée, qu'il ne la couvre pas
	UI.scene, UI.bilan = nil, nil
	local d, source
	local function secouer()
		secousse = 1
	end
	local fait, joue = pcall(function() -- tout est dedans, préparatifs compris : une erreur au début ne supprime plus la scène et son secours
		voile.BackgroundTransparency = 1 -- le noir de la scène n'appartient qu'à elle : un fondu ou un flash en cours ne peut plus la recouvrir
		noirSeul:ClearAllChildren()
		noircir(false) -- aucun noir avant lui : on passe de la partie au couloir d'un coup
		d = proprio and proprio:FindFirstChild("Deguisement")
		d = d and d:FindFirstChild("Corps")
		source = UI.entier(d) and d or corps and corps:FindFirstChild(UI.chasseur()) -- le sien s'il est là en entier, sinon son portrait
		return source ~= nil and UI.jumpscare(function(noir)
			noircir(noir)
			voile.BackgroundTransparency = 1
		end, source, SONS, CONFIG.Frayeurs, secouer) -- sa mise à mort n'est pas montrée à la victime : le saut, la gueule, un noir bref, l'écran de mort (demande du créateur)
	end)
	local s = fait and UI.scene or {}
	warn(string.format("Capture : %s, corps %s, %d images, chasseur %s, caméra %s, erreur %s", fait and joue and "scène" or "secours", UI.entier(d) and "entier" or source and "portrait" or "absent", s.images or 0, tostring(s.corps), tostring(s.camera), tostring(not fait and joue or s.erreur or "aucune")))
	UI.bilan = CONFIG.Version:match("^%S+") .. (fait and joue and " vraie" or " secours") .. " " .. (UI.entier(d) and "entier" or "portrait") .. " " .. (s.images or 0) .. (fait and not s.erreur and "" or " " .. tostring(not fait and joue or s.erreur):sub(-70))
	if not (fait and joue) then
		UI.happe = nil
		noircir(true)
		UI.surgir(noirSeul, UI.traqueur(), SONS, CONFIG.Frayeurs, secouer)
	end
	if not enPartie() then
		sens.basculer() -- la partie s'est finie pendant ce temps : la lumière du hall, pas celle de la maison
	end
	if not UI.passee then
		UI.taire(0.75)
		UI.adieu()
	end
	UI.passee = nil
	while os.clock() < UI.captureA + 2.25 do -- le serveur n'écoute pas avant 1,9 s
		task.wait()
	end
	task.spawn(function() -- redit tant qu'il n'a pas répondu : un message arrivé trop tôt ne laisse plus personne dans le noir
		for _ = 1, 8 do
			if not enPartie() or joueur:GetAttribute("Statut") == "actif" or joueur:GetAttribute("TempsMort") then
				break
			end
			action:FireServer("vu")
			task.wait(0.4)
		end
	end)
	-- Le serveur le remet debout, ou le rend au hall ; on n'ouvre les yeux qu'après. S'il lui reste une vie, l'écran « Tu es mort » (Hud) passe devant
	local t = os.clock() + CONFIG.TempsMort + 4
	while os.clock() < t and enPartie() and joueur:GetAttribute("Statut") ~= "actif" do
		task.wait(0.05)
	end
	animer(noirSeul, 0.7, { BackgroundTransparency = 1 })
end
function EFFETS.releve() -- debout, loin du chasseur
	voile.BackgroundTransparency = 0
	animer(voile, 0.8, { BackgroundTransparency = 1 })
	local cri = (CONFIG.Cris[joueur:GetAttribute("Classe")] or CONFIG.Cris.Carry).peur
	UI.son(cri[1], cri[2] * 0.7, cri[3])
end
-- Un autre vient d'être pris : son cri, et la mise à mort si on est assez près pour la voir.
function EFFETS.mort(position, classe, qui, genre, chasseur, source, fin)
	UI.mort(position, classe, qui)
	local d = chasseur and chasseur:FindFirstChild("Deguisement")
	d = d and d:FindFirstChild("Corps")
	local loin = (position - camera.CFrame.Position).Magnitude
	if chasseur ~= joueur.Character and loin < 70 then -- un copain y passe, tout près : on le sent dans le sol, et on entend la prise. Pas de voile : on est là, ce n'est pas un film
		UI.trembler(0.15 * (1 - loin / 70))
		UI.bruitage("contre", 0.9 * (1 - loin / 90))
	end
	if d and genre and loin < 130 and chasseur ~= joueur.Character then
		UI.assister(genre, d, source, fin)
	end
end
function EFFETS.alarme()
	if enPartie() then
		secousse = 0.8
		flash(ROUGE, 0.4, 1)
	end
end
function EFFETS.quotidien(serie, montant)
	repeat -- une fenêtre d'abord, le cadeau ensuite : à la première visite, c'est le mode d'emploi
		task.wait(2)
	until not joueur:GetAttribute("Fenetre") and not enPartie()
	UI.resultat({ gains = montant, titre = "Cadeau du jour, " .. serie .. (serie > 1 and " jours" or " jour") .. " d'affilée", butin = "Reviens demain, il grossira" })
end
-- La partie est finie : ce qu'elle a rapporté, et ce qu'il manque pour le rang suivant. Le reste de l'écran est à la fête, ou au hall.
function EFFETS.resultat(d)
	task.delay(1.2, UI.fidele)
	sens.gagne = d.gagne
	if not d.gagne then
		UI.son(1841714843, 0.3)
	end
	UI.resultat(d, function()
		local ok, i = pcall(infos.InvokeServer, infos)
		if not ok or not i then
			return nil
		end
		local r, suite = CONFIG.Rangs[i.carriere.rang], CONFIG.Rangs[i.carriere.rang + 1]
		return { i.carriere.promu and "Nouveau rang : " .. r.nom or suite and suite.nom .. " : encore " .. suite.points - i.carriere.points or r.nom, suite and (i.carriere.points - r.points) / (suite.points - r.points) or 1, i.carriere.promu }
	end)
end
function EFFETS.arme(nom, _, _, touche, tireur) -- le recul : dans l'épaule de celui qui tire, un peu dans le corps de celui qui prend
	if UI.secousses and (tireur == joueur or touche and joueur.Character and touche:IsDescendantOf(joueur.Character)) then
		secousse = math.max(secousse, nom == "Pistolet" and 0.55 or 0.3)
	end
end
effet.OnClientEvent:Connect(function(nom, ...)
	if EFFETS[nom] then
		EFFETS[nom](...)
	end
end)
UI.pret = true -- la capture sait se jouer. Avant, c'était à la dernière ligne : tant qu'elle n'était pas passée, le secours du HUD couvrait la vraie scène

---------------------------------------------------------------- Place ou partie : on bascule tout l'écran d'un coup

local musique = workspace:WaitForChild("MusiqueAmbiance", 10)
local vent = Instance.new("Sound")
vent.SoundId = "rbxassetid://" .. SONS.vent
vent.Looped, vent.Volume, vent.SoundGroup = true, 0, UI.effets
vent.Parent = script
vent:Play()
-- Poursuite : le serveur dit quand elle commence et finit ; l'ambiance s'efface derrière.
local chasse = Instance.new("Sound")
chasse.SoundId = "rbxassetid://" .. SONS.poursuite
chasse.Looped, chasse.Volume, chasse.SoundGroup = true, 0, UI.musique
chasse.Parent = script
chasse:Play()
sens.frayeur = UI.hanter(CONFIG.Frayeurs)
local function hanter()
	local lieu = ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")
	sens.frayeur[enPartie() and "entrer" or "sortir"](lieu and CONFIG.Lieux[lieu].chasseur or "cerf", role() == "intrus")
end
local function majMusique()
	local poursuivi = enPartie() and joueur:GetAttribute("Poursuite") == true
	sens.frayeur.poursuite(poursuivi)
	if poursuivi and chasse.Volume < 0.02 then
		chasse.TimePosition = 0
	end
	animer(chasse, poursuivi and 0.5 or 2.5, { Volume = poursuivi and 0.5 or 0 })
	if musique then
		animer(musique, 1.5, { Volume = poursuivi and 0.06 or enPartie() and 0.24 or 0.08 })
	end
end
joueur:GetAttributeChangedSignal("Poursuite"):Connect(majMusique)

-- Les ombres. Seules les lampes proches en projettent, c'est ce qui coûte le plus cher : leur nombre suit ce que l'appareil tient, de trois à dix ; trois au plus sur téléphone, et aucune s'il rame. Celles qu'on a devant soi passent d'abord : ce sont leurs ombres qu'on voit.
do
	local allumees, image = {}, 1 / 60
	EFFETS.ombres = 4
	RunService.Heartbeat:Connect(function(dt)
		image += (math.min(dt, 0.2) - image) * 0.02
	end)
	task.spawn(function()
		while true do
			local ici, vers, proches, doigt = camera.CFrame.Position, camera.CFrame.LookVector, {}, UserInputService.PreferredInput == Enum.PreferredInput.Touch
			for _, l in game:GetService("CollectionService"):GetTagged("Ombre") do
				if l.Parent then
					local d = l.Parent.Position - ici
					table.insert(proches, { l, d.Magnitude, d.Magnitude - 0.5 * d:Dot(vers) })
				end
			end
			table.sort(proches, function(a, b)
				return a[3] < b[3]
			end)
			EFFETS.ombres = math.clamp(EFFETS.ombres + (image > 1 / 42 and -1 or image < 1 / (doigt and 50 or 56) and 0.25 or 0), doigt and 0 or 3, doigt and 3 or UI.details and 10 or 4)
			local n, vues = enPartie() and EFFETS.ombres // 1 or 0, {}
			for k, p in proches do
				p[1].Shadows = k <= n and p[2] < 80
				if k <= 6 and p[2] < 60 then
					vues[p[1]] = allumees[p[1]] or { p[1].Brightness, p[1].Brightness, k * 3.7 }
				end
			end
			for l, b in allumees do
				if not vues[l] and l.Brightness == b[2] then
					l.Brightness = b[1]
				end
			end
			allumees = vues
			task.wait(0.5)
		end
	end)
	-- Une flamme n'est jamais immobile : les ombres respirent avec elle. Les néons, eux, ont leurs propres pannes (UI.ambiance).
	task.spawn(function()
		while true do
			task.wait(0.07)
			local flamme = enPartie() and ReplicatedStorage.PartieEnCours:GetAttribute("Lieu") ~= "backrooms" and UI.details and UI.secousses
			for l, b in allumees do
				if l.Brightness ~= b[2] then -- le serveur l'a changée : alarme, coupure
					b[1] = l.Brightness
				end
				l.Brightness = b[1] * (flamme and 1 + 0.16 * math.noise(os.clock() * 3.1, b[3]) + 0.08 * math.noise(os.clock() * 11, b[3]) or 1)
				b[2] = l.Brightness
			end
		end
	end)
	-- Son ombre arrive avant lui : une lueur basse, dans son dos, la jette sur le sol et les murs. Jamais en Embuscade, ni pour lui-même.
	local dos = piece(Vector3.one * 0.2, PAPIER, nil, nil, camera)
	dos.Transparency = 1
	local s = Instance.new("SpotLight")
	s.Face, s.Angle, s.Range, s.Brightness, s.Shadows, s.Enabled, s.Parent = Enum.NormalId.Front, 80, 34, 0, true, false, dos
	RunService.Heartbeat:Connect(function(dt)
		local qui = enPartie() and role() ~= "proprio" and UserInputService.PreferredInput ~= Enum.PreferredInput.Touch and sens.menace and sens.menace()
		local loin = qui and (qui.Position - camera.CFrame.Position).Magnitude or 999
		s.Brightness += ((loin < 60 and 1.7 or 0) - s.Brightness) * math.min(dt * 3, 1)
		s.Enabled = s.Brightness > 0.05 and qui ~= nil and qui ~= false
		if s.Enabled then
			local c = qui.CFrame
			local r = workspace:Raycast(c.Position, -c.LookVector * 5, CONFIG.rayon())
			dos.CFrame = CFrame.lookAt(c.Position - c.LookVector * math.max((r and r.Distance or 5.5) - 0.5, 1.6) + Vector3.new(0, -0.6, 0), c.Position + c.LookVector * 10 + Vector3.new(0, 0.6, 0))
			s.Color = (UI.COULOIRS[UI.traqueur()] or UI.COULOIRS.cerf).fond:Lerp(Color3.new(1, 0.86, 0.7), 0.4)
		end
	end)
end
-- Ce qui compte se signale de près : les pièges en rouge, si on regarde vers eux. Jamais à travers un mur.
task.spawn(function()
	local contours = {}
	for k = 1, 4 do -- peu et réutilisés : un contour coûte cher sur téléphone
		local h = Instance.new("Highlight")
		h.Name, h.FillTransparency, h.OutlineTransparency, h.DepthMode, h.Enabled, h.Parent = "Repere", 0.82, 0.1, Enum.HighlightDepthMode.Occluded, false, workspace
		contours[k] = h
	end
	while true do
		task.wait(0.15)
		local n = 0
		local maison = enPartie() and role() == "intrus" and workspace:FindFirstChild("Maison")
		if maison then
			local oeil, regard = camera.CFrame.Position, camera.CFrame.LookVector
			local filtre = CONFIG.rayon()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { joueur.Character }, true
			local etiquettes = game:GetService("CollectionService")
			local cibles = etiquettes:GetTagged("Piege") -- ce qui se ramasse, lui, reste discret
			local vus = {}
			for _, p in cibles do -- des étiquettes, pas les milliers d'enfants de la maison sept fois par seconde
				local d = p.Position - oeil
				if d.Magnitude < 22 and d.Unit:Dot(regard) > 0.7 then
					table.insert(vus, { p, d.Magnitude })
				end
			end
			table.sort(vus, function(a, b)
				return a[2] < b[2]
			end)
			for _, q in vus do -- les plus proches d'abord
				local p = q[1]
				local mur = n < #contours and workspace:Raycast(oeil, p.Position - oeil, filtre)
				if n < #contours and (not mur or (mur.Position - p.Position).Magnitude < 3.5) then
					n += 1
					contours[n].Adornee, contours[n].FillColor, contours[n].OutlineColor, contours[n].Enabled = p, ROUGE, ROUGE, true
				end
			end
		end
		for k = n + 1, #contours do
			contours[k].Enabled, contours[k].Adornee = false, nil
		end
	end
end)
-- FPS : en partie, le hub est retiré de l'affichage (chez soi seulement). La rue et le jardin restent : les ratons y arrivent.
local profondeur = Instance.new("DepthOfFieldEffect") -- la place seulement : la forêt s'adoucit, les personnages restent nets
profondeur.FocusDistance, profondeur.InFocusRadius, profondeur.FarIntensity, profondeur.NearIntensity, profondeur.Parent = 24, 38, 0.16, 0, Lighting
local exterieur = { [workspace:WaitForChild("Decor"):WaitForChild("Hub")] = workspace.Decor }
local soleil, ambiance = Lighting.Brightness, Lighting.Ambient
local function penombre() -- et toute la lumière du lieu avec (UI.ambiance)
	UI.fauve = role() == "proprio" and enPartie()
	local m = workspace:FindFirstChild("Maison")
	local lieu = ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")
	local noir = m and m:GetAttribute("Noir")
	UI.ambiance((enPartie() or joueur:GetAttribute("Regarde")) and (lieu or "manoir") or nil, noir)
	return UI.penombre(lieu, noir)
end
workspace.ChildAdded:Connect(function(m)
	if m.Name == "Maison" then
		m:GetAttributeChangedSignal("Noir"):Connect(function()
			if enPartie() or joueur:GetAttribute("Regarde") then
				animer(Lighting, 0.4, { Ambient = penombre() })
			end
		end)
	end
end)
local function basculer()
	local dedans = enPartie()
	local voit = dedans or joueur:GetAttribute("Regarde") == true -- la lumière de la maison vaut aussi pour qui la regarde
	viseur.Visible, vignette.Visible = dedans, voit
	local lieu = ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")
	for d, chez in exterieur do
		d.Parent = not dedans and chez or nil
	end
	if sens.entrer then
		sens[dedans and "entrer" or "sortir"]()
	end
	hanter()
	profondeur.Enabled = not voit
	Lighting.Brightness = voit and 0 or soleil
	local fond = penombre()
	Lighting.Ambient = voit and fond or ambiance
	animer(vent, 2, { Volume = dedans and sens.vent or 0 })
	if not dedans then
		for _, h in scene:GetChildren() do
			if h:IsA("Highlight") then
				h:Destroy()
			end
		end
	end
	if dedans then
		cible = nil
		regarder(nil)
	end
	animer(filtre, 0.8, voit and { TintColor = lieu == "chateau" and rgb(248, 241, 244) or rgb(255, 240, 216), Contrast = lieu == "chateau" and 0.14 or 0.22, Saturation = lieu == "backrooms" and 0.06 or 0.2 } or { TintColor = rgb(200, 214, 246), Contrast = 0.14, Saturation = -0.42 }) -- au hall : froid, éteint, plus sombre
	majMusique()
	majTactile()
end
sens.basculer = basculer
do -- on patauge, on ne nage pas : un plongeon dans un bassin déclencherait la nage de Roblox
	local function patauger(perso)
		local humain = perso:WaitForChild("Humanoid", 20)
		if humain then
			humain:SetStateEnabled(Enum.HumanoidStateType.Swimming, false)
		end
	end
	joueur.CharacterAdded:Connect(patauger)
	if joueur.Character then
		task.spawn(patauger, joueur.Character)
	end
end
joueur:GetAttributeChangedSignal("EnPartie"):Connect(basculer)
joueur:GetAttributeChangedSignal("Role"):Connect(function()
	majTactile()
	if enPartie() then -- ses yeux changent avec son corps
		animer(Lighting, 1.5, { Ambient = penombre() })
	end
	hanter()
	if role() then
		for _, p in manches do
			p.Color = joueur:GetAttribute("Manche") or ENCRE
			p.Material = p:GetAttribute("Place") and Enum.Material.Carpet or Enum.Material.SmoothPlastic
		end
		for _, p in gants do
			p.Color = joueur:GetAttribute("Gants") or PEAU
			p.Material = Enum.Material.SmoothPlastic
		end
	end
	if role() == "intrus" then
		EFFETS.enfiler()
		task.delay(1.2, EFFETS.enfiler) -- son corps neuf arrive juste après
		majAllure() -- touche déjà enfoncée au départ de la manche
	end
end)
-- L'orage, au loin : un éclair par minute environ, puis le tonnerre. L'heure du serveur sert de graine : tout le monde voit le même éclair, sans rien envoyer.
do
	local tonnerre = Instance.new("Sound")
	tonnerre.SoundId = "rbxasset://sounds/HalloweenLightning.wav" -- livré avec Roblox ; s'il venait à manquer, l'éclair reste muet
	tonnerre.SoundGroup, tonnerre.Parent = UI.effets, script
	local function lueur(force, duree)
		local dedans = enPartie()
		if dedans and sens.eclairer then
			sens.eclairer(force, duree)
			if force > 0.5 then UI.apparaitre(sens.carreaux, CONFIG.chasseur(ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")), camera) end
		end
		local fond = dedans and penombre() or ambiance
		Lighting.Ambient = fond:Lerp(rgb(150, 165, 215), force)
		animer(Lighting, duree, { Ambient = fond })
		task.delay(duree + 0.05, function() -- entre-temps, on a pu entrer dans la maison ou en sortir
			Lighting.Ambient = enPartie() and penombre() or ambiance
		end)
		for _, v in dedans and workspace:FindFirstChild("Maison") and workspace.Maison:GetDescendants() or {} do
			if v.Name == "Vitre" and v:IsA("BasePart") then
				local nuit = v:GetAttribute("Nuit") or v.Color
				v:SetAttribute("Nuit", nuit)
				if nuit.B > nuit.R then -- celles qui donnent sur la nuit
					v.Color = nuit:Lerp(rgb(190, 205, 255), force)
					animer(v, duree, { Color = nuit })
				end
			end
		end
	end
	local function eclair(distance)
		if enPartie() and ReplicatedStorage.PartieEnCours:GetAttribute("Lieu") == "backrooms" then
			return -- il n'y a pas de ciel, là-bas
		end
		local cave = enPartie() and camera.CFrame.Position.Y < -3
		if not cave and not joueur:GetAttribute("Film") then
			if UI.secousses then
				lueur(0.45, 0.12)
				task.wait(0.16)
				lueur(0.7, 0.7)
			else
				lueur(0.2, 1.2) -- « Doux » : une seule lueur, faible
			end
		end
		task.wait(distance)
		if joueur:GetAttribute("Film") then
			return
		end
		tonnerre.Volume, tonnerre.PlaybackSpeed = (cave and 0.12 or 0.4) * (1.2 - distance * 0.25), 0.72 - distance * 0.08
		tonnerre:Play()
	end
	task.spawn(function()
		local vu
		while true do
			local t = workspace:GetServerTimeNow()
			local tranche = math.floor(t / 55)
			local hasard = Random.new(tranche)
			local depuis = t - tranche * 55 - hasard:NextNumber(4, 48)
			if depuis >= 0 and vu ~= tranche then
				vu = tranche
				if depuis < 1 then -- en arrivant, on ne rattrape pas un éclair passé
					eclair(hasard:NextNumber(0.5, 2.6))
				end
			end
			task.wait(0.1)
		end
	end)
end
---------------------------------------------------------------- Immersion : la météo, l'oreille, l'œil et la maison qui réagit. Chez soi seulement ; rien ici ne change une règle.

-- Le serveur tire la météo (« Meteo ») ; le reste se déduit de ce qu'il y a autour de la caméra. « Détails d'ambiance : Non » coupe tout ce qui se dessine.
task.spawn(function()
	local V, M, etiquettes, SoundService = Vector3.new, Enum.Material, game:GetService("CollectionService"), game:GetService("SoundService")
	local tableau = ReplicatedStorage:WaitForChild("PartieEnCours")
	local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
	local expo, densite, brouillard = Lighting.ExposureCompensation, atmosphere and atmosphere.Density or 0, atmosphere and atmosphere.Haze or 0
	local meteo, lieu, froid, prochainSouffle, prochaineGoutte = nil, nil, false, 0, 0
	local function tactile()
		return UserInputService.PreferredInput == Enum.PreferredInput.Touch
	end
	local function boucle(id, parent)
		local s = Instance.new("Sound")
		s.SoundId, s.Looped, s.Volume, s.SoundGroup, s.Parent = "rbxassetid://" .. id, true, 0, UI.effets, parent or script
		return s
	end
	local function ancre(nom, taille) -- un support invisible, que rien ne touche
		local p = Instance.new("Part")
		p.Name, p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = nom, taille, 1, true, false, false, false, false, workspace
		return p
	end
	local filtre = CONFIG.rayon()
	filtre.RespectCanCollide = true
	local function rayon(de, vers)
		return workspace:Raycast(de, vers, filtre)
	end

	-- Les pas du raton, d'après ce qu'il foule. { son, volume, départ } : volumes réglés sur le niveau mesuré de chaque fichier, pour que tous les sols s'entendent aussi loin.
	local SOLS = {
		bois = { { 9125814487, 0.13 }, { 9125817599, 0.1 }, { 9125816417, 0.13 } },
		pierre = { { 9118248886, 0.15 }, { 9118249166, 0.16 }, { 9118249165, 0.16 } },
		tapis = { { 9113531981, 0.9 } },
		herbe = { { 9120063512, 1.35 }, { 9120063866, 1.2 }, { 9120064187, 1.2 } },
		neige = { { 9125964822, 0.34 }, { 9126274119, 2, 0.1 } },
		eau = { { 9125703162, 0.9 }, { 9125702697, 0.35 } },
	}
	local SOL = { Wood = "bois", WoodPlanks = "bois", Carpet = "tapis", Fabric = "tapis", Grass = "herbe", LeafyGrass = "herbe", Ground = "herbe", Mud = "herbe", Snow = "neige" }
	local function pas(c, nom, volume)
		local q = SOLS[nom][math.random(#SOLS[nom])]
		c.sols = c.sols or {}
		local s = c.sols[q[1]]
		if not s then
			s = boucle(q[1], c.racine)
			s.Looped, s.RollOffMinDistance, s.RollOffMaxDistance = false, 5, 150
			c.sols[q[1]] = s
		end
		s.Volume, s.PlaybackSpeed, s.TimePosition = q[2] * volume, 0.92 + math.random() * 0.18, q[3] or 0
		s:Play()
	end
	local solPas = CONFIG.rayon()
	solPas.RespectCanCollide = true
	function sens.fouler(c, v)
		local force = math.clamp((v - 9) / 13, 0, 1) -- la règle des pas de Roblox, plus bas : en marchant, on n'entend presque rien
		if force <= 0 and not (#etiquettes:GetTagged("Onde") > 0 and v > 3) then
			return
		end
		solPas.FilterDescendantsInstances = { c.racine.Parent }
		local r = workspace:Raycast(c.racine.Position, V(0, -8, 0), solPas)
		local nom = r and (SOL[r.Material.Name] or "pierre") or "bois"
		if meteo == "neige" and nom == "herbe" then
			nom = "neige"
		end
		for _, e in etiquettes:GetTagged("Onde") do -- les pieds dans l'eau : ça clapote, même en marchant
			local q = e.CFrame:PointToObjectSpace(c.racine.Position)
			if math.abs(q.X) < e.Size.X / 2 and math.abs(q.Z) < e.Size.Z / 2 and q.Y > -1 and q.Y < 6 then
				nom, force = "eau", math.max(force, 0.45)
				if UI.details then -- un rond à chaque pas
					local rond = Instance.new("Part")
					rond.Shape, rond.Size, rond.CFrame = Enum.PartType.Cylinder, V(0.04, 1.6, 1.6), CFrame.new(c.racine.Position.X, e.Position.Y + 0.12, c.racine.Position.Z) * CFrame.Angles(0, 0, math.pi / 2)
					rond.Material, rond.Color, rond.Transparency = Enum.Material.SmoothPlastic, rgb(190, 222, 216), 0.72
					rond.Anchored, rond.CanCollide, rond.CanQuery, rond.CanTouch, rond.CastShadow, rond.Parent = true, false, false, false, false, scene
					animer(rond, 1.1, { Size = V(0.04, 7, 7), Transparency = 1 })
					game:GetService("Debris"):AddItem(rond, 1.2)
				end
			end
		end
		pas(c, nom, c.joueur == joueur and force * 0.7 or force)
		if nom == "bois" and c.joueur == joueur and lieu == "manoir" and math.random() < 0.05 then -- le parquet craque sous ses propres pas : lui seul l'entend, le chasseur a ses lattes
			local s = boucle(9125563842, c.racine)
			s.Looped, s.Volume, s.PlaybackSpeed = false, 0.1, 0.8 + math.random() * 0.3
			s:Play()
			game:GetService("Debris"):AddItem(s, 3)
		end
		if r and meteo == "pluie" and (c.joueur ~= joueur or not sens.couvert) and (nom == "herbe" or r.Instance.Name == "Rue" or r.Instance.Name == "Trottoir") then
			pas(c, "eau", force * 0.6)
			if UI.details then
				gerbe("flaque", r.Position)
			end
		end
	end

	for nom, cles in { sabotBois = { "sabot_bois1", "sabot_bois2", "sabot_bois3" }, sabotPierre = { "sabot_pierre1", "sabot_pierre2" } } do
		SOLS[nom] = {}
		for _, cle in cles do
			if CONFIG.Effets[cle] > 0 then
				table.insert(SOLS[nom], { CONFIG.Effets[cle], 0.5 })
			end
		end
	end
	function sens.sabot(c, pied, v, sourd) -- sec sur le bois, plus aigu sur la pierre ; un tapis, l'herbe ou la neige l'avalent
		solPas.FilterDescendantsInstances = { c.racine.Parent }
		local r = pied and workspace:Raycast(c.racine.Position, V(0, -9, 0), solPas)
		local sol = r and (SOL[r.Material.Name] or "pierre")
		local nom = sol == "bois" and "sabotBois" or sol == "pierre" and "sabotPierre"
		if nom and #SOLS[nom] > 0 then
			pas(c, nom, math.clamp(v / 16, 0.5, 1.2) * (sourd and 0.35 or 1))
		end
		if r and UI.details and v > 9 and (r.Position - camera.CFrame.Position).Magnitude < 60 then
			gerbe("corne", V(pied.Position.X, r.Position.Y + 0.2, pied.Position.Z))
		end
	end

	-- Ce qui pend au plafond : { attache, pièces et leur place, angle, élan }. Un pas lourd l'ébranle, un ressort le ramène.
	local lampes, bougent = {}, {}
	local function recenserLampes(maison)
		table.clear(lampes)
		table.clear(bougent)
		-- Sous les dalles et les lampes pendues, la lumière se voit descendre jusqu'au sol. Elle s'éteint avec sa lampe.
		for _, l in UI.details and etiquettes:GetTagged("Ombre") or {} do
			local b = l.Parent
			if b and b:IsDescendantOf(maison) and (b.Name == "Neon" or b.Name == "Lampe") and not b:FindFirstChild("Faisceau") then
				local bas = workspace:Raycast(b.Position - V(0, 0.6, 0), V(0, -16, 0), CONFIG.rayon())
				local h, dalle = bas and b.Position.Y - bas.Position.Y or 11, b.Name == "Neon"
				local a0, a1, f = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
				a0.Name, a1.Name, f.Name = "Faisceau", "Faisceau", "Faisceau"
				a0.Parent, a1.Parent = b, b
				a0.WorldPosition, a1.WorldPosition = b.Position - V(0, 0.2, 0), b.Position - V(0, h, 0)
				f.Attachment0, f.Attachment1, f.Width0, f.Width1, f.FaceCamera, f.Segments = a0, a1, dalle and 3.2 or 0.8, dalle and 7.5 or 6, true, 2
				f.LightEmission, f.LightInfluence = 1, 0
				f.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.84), NumberSequenceKeypoint.new(0.4, 0.93), NumberSequenceKeypoint.new(1, 1) })
				local function suivre()
					f.Enabled, f.Color = l.Enabled ~= false and (l.Brightness or 1) > 0.05, ColorSequence.new(l.Color)
				end
				suivre()
				f.Parent = b
				for _, quoi in { "Enabled", "Brightness", "Color" } do
					l:GetPropertyChangedSignal(quoi):Connect(suivre)
				end
			end
		end
		local parPlace = {}
		local function place(p)
			return math.round(p.X * 2) .. ":" .. math.round(p.Z * 2)
		end
		for _, l in etiquettes:GetTagged("Ombre") do
			local b = l.Parent
			if b and b:IsDescendantOf(maison) then
				local modele = b.Parent
				if modele.Name == "Lustre" or modele.Name == "GrandLustre" then
					local t = { attache = modele:GetPivot().Position, tinte = true, pieces = {}, places = {}, x = 0, z = 0, vx = 0, vz = 0 }
					for _, p in modele:GetDescendants() do
						if p:IsA("BasePart") then
							table.insert(t.pieces, p)
							table.insert(t.places, p.CFrame)
						end
					end
					table.insert(lampes, t)
				elseif b.Name == "Lampe" then
					local t = { attache = b.Position + V(0, 2.8, 0), pieces = { b }, places = { b.CFrame }, x = 0, z = 0, vx = 0, vz = 0 }
					parPlace[place(b.Position)] = t
					table.insert(lampes, t)
				end
			end
		end
		for _, p in maison:GetChildren() do
			local t = (p.Name == "Fil" or p.Name == "Douille") and parPlace[place(p.Position)]
			if t and math.abs(p.Position.Y - t.attache.Y) < 4 then
				table.insert(t.pieces, p)
				table.insert(t.places, p.CFrame)
			end
		end
		for k = #lampes, 1, -1 do
			if #lampes[k].pieces < 2 then -- une ampoule vissée, sans fil : elle ne bouge pas
				table.remove(lampes, k)
			end
		end
	end
	local tintement = boucle(9113782484)
	tintement.Looped = false
	local prochainePoussiere, prochainTintement = 0, 0
	function sens.ebranler(position, force) -- le chasseur vient de poser le pied là
		if not UI.details or not enPartie() then
			return
		end
		local oeil = camera.CFrame.Position
		for _, t in lampes do
			local d = t.attache - position
			local loin = V(d.X, 0, d.Z).Magnitude
			if loin < 16 and d.Y > -5 and d.Y < 17 and (t.attache - oeil).Magnitude < 60 then
				local elan = 0.34 * force * (1 - loin / 18)
				local a = math.atan2(d.Z, d.X) + math.random() - 0.5
				t.vx, t.vz = t.vx + math.sin(a) * elan, t.vz - math.cos(a) * elan
				bougent[t] = true
				if t.tinte and elan > 0.12 and os.clock() > prochainTintement then
					prochainTintement = os.clock() + 7
					tintement.Parent, tintement.Volume, tintement.RollOffMaxDistance = t.pieces[1], 0.9, 60
					tintement.PlaybackSpeed, tintement.TimePosition = 0.85 + math.random() * 0.2, 0.15
					tintement:Play()
				end
			end
		end
		local dessus = position.Y - oeil.Y
		if dessus > 5 and dessus < 19 and V(position.X - oeil.X, 0, position.Z - oeil.Z).Magnitude < 16 and os.clock() > prochainePoussiere then -- il marche juste au-dessus : le plafond s'effrite
			prochainePoussiere = os.clock() + 0.4
			local plafond = rayon(V(position.X, oeil.Y, position.Z), V(0, 18, 0))
			if plafond then
				gerbe("plafond", plafond.Position - V(0, 0.2, 0))
			end
		end
	end
	RunService.Heartbeat:Connect(function(dt)
		dt = math.min(dt, 1 / 30)
		for t in bougent do
			t.vx += (-30 * t.x - 0.9 * t.vx) * dt
			t.vz += (-30 * t.z - 0.9 * t.vz) * dt
			t.x, t.z = math.clamp(t.x + t.vx * dt, -0.24, 0.24), math.clamp(t.z + t.vz * dt, -0.24, 0.24)
			local fini = math.abs(t.x) + math.abs(t.z) + (math.abs(t.vx) + math.abs(t.vz)) * 0.2 < 0.003
			local tourne = fini and CFrame.identity or CFrame.new(t.attache) * CFrame.Angles(t.x, 0, t.z) * CFrame.new(-t.attache)
			local places = {}
			for k, cf in t.places do
				places[k] = tourne * cf
			end
			workspace:BulkMoveTo(t.pieces, places, Enum.BulkMoveMode.FireCFrameChanged)
			if fini then
				t.x, t.z, t.vx, t.vz = 0, 0, 0, 0
				bougent[t] = nil
			end
		end
	end)

	-- Retomber d'un saut : les genoux plient, le sol répond.
	local reception = boucle(9113479759)
	reception.Looped = false
	function sens.recevoir(vitesse)
		sens.elan = -math.min(vitesse * 0.08, 4)
		reception.Volume, reception.TimePosition, reception.PlaybackSpeed = math.min(vitesse / 60, 1) * 0.1, 0.46, 1.1 + math.random() * 0.15
		reception:Play()
		task.delay(0.35, function()
			reception:Stop()
		end)
	end

	-- L'oreille : tout s'assourdit derrière la porte d'une armoire, et un instant après un coup.
	local sourdine = Instance.new("EqualizerSoundEffect")
	sourdine.LowGain, sourdine.MidGain, sourdine.HighGain, sourdine.Parent = 0, 0, 0, UI.effets
	local function entendreMieux(duree)
		local cache = joueur:GetAttribute("Cache") == true and enPartie()
		animer(sourdine, duree, { MidGain = cache and -2 or 0, HighGain = cache and -9 or 0 })
	end
	joueur:GetAttributeChangedSignal("Cache"):Connect(function()
		entendreMieux(0.3)
	end)
	function sens.assourdir()
		sourdine.MidGain, sourdine.HighGain = -8, -22
		entendreMieux(1.7)
	end

	-- L'œil : aveugle un instant quand la lumière change d'un coup, puis il s'habitue et tout redevient comme avant.
	function sens.eblouir(ecart, duree)
		Lighting.ExposureCompensation = expo + ecart * (UI.secousses and 1 or 0.5)
		animer(Lighting, duree, { ExposureCompensation = expo })
	end
	-- Ce qui tombe du ciel, autour de la caméra et jamais sous un toit. { cadence, taille, étirement, vitesse, vie, couleur, voile, dispersion }
	local CIEL = {
		pluie = { 260, 0.42, 3, { 66, 78 }, { 0.42, 0.5 }, rgb(176, 194, 222), 0.62, 2 },
		neige = { 70, 0.2, 0, { 4, 6 }, { 5, 7 }, rgb(226, 234, 246), 0.15, 24 },
	}
	local VENT = { pluie = V(15, 0, 6), neige = V(9, 0, 4), brume = V(2, 0, 1), clair = V(6, 0, 2) }
	local nuage, ras, volute = ancre("Averse", V(46, 1, 46)), ancre("Eclaboussures", V(38, 0.2, 38)), ancre("Volutes", V(70, 1, 70))
	local function emetteur(parent, texture, taille, vie, vitesse, couleur, voile)
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Size, e.Lifetime, e.Speed, e.Color = texture, NumberSequence.new(taille), NumberRange.new(vie[1], vie[2]), NumberRange.new(vitesse[1], vitesse[2]), ColorSequence.new(couleur)
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, voile), NumberSequenceKeypoint.new(0.8, voile), NumberSequenceKeypoint.new(1, 1) })
		e.LightEmission, e.LightInfluence, e.Enabled, e.Parent = 0.1, 0.7, false, parent
		return e
	end
	local averse = emetteur(nuage, POINT, 0.4, { 0.4, 0.5 }, { 70, 70 }, PAPIER, 0.6)
	averse.EmissionDirection = Enum.NormalId.Bottom
	local gouttes = emetteur(ras, POINT, 0.22, { 0.12, 0.2 }, { 1, 4 }, rgb(190, 206, 230), 0.45)
	gouttes.EmissionDirection = Enum.NormalId.Top
	local brume = emetteur(volute, FUMEE, 10, { 6, 9 }, { 0.3, 0.9 }, rgb(120, 126, 150), 0.93)
	brume.Rate, brume.EmissionDirection, brume.Rotation, brume.RotSpeed = 7, Enum.NormalId.Top, NumberRange.new(0, 360), NumberRange.new(-8, 8)
	-- La poussière qui danse : elle ne se voit que dans la lumière d'une lampe.
	local grenier = ancre("Poussieres", V(12, 7, 16))
	local poussiere = emetteur(grenier, POINT, 0.055, { 3, 5 }, { 0.1, 0.45 }, rgb(255, 240, 214), 0.35)
	poussiere.Shape, poussiere.ShapeStyle, poussiere.LightEmission, poussiere.LightInfluence = Enum.ParticleEmitterShape.Box, Enum.ParticleEmitterShapeStyle.Volume, 0, 1
	poussiere.SpreadAngle = Vector2.new(180, 180)

	local pluie, vitres = boucle(9112853287), boucle(9112856750, ancre("PluieVitre", Vector3.one))
	vitres.RollOffMinDistance, vitres.RollOffMaxDistance = 4, 30
	local toit = Instance.new("EqualizerSoundEffect") -- la même pluie, dehors puis à travers le toit
	toit.LowGain, toit.MidGain, toit.HighGain, toit.Parent = 0, 0, 0, pluie
	local halete = boucle(9114855267)
	halete.PlaybackSpeed = 1.3
	local goutte = boucle(9126181980, ancre("Goutte", Vector3.one))
	goutte.Looped, goutte.RollOffMinDistance, goutte.RollOffMaxDistance = false, 6, 60

	-- Le clair de lune aux fenêtres : quelques rais, repris par les vitres les plus proches ; un éclair les embrase. Les quatre premiers éclairent vraiment, et les deux plus proches dessinent la croisée au sol (pas sur téléphone).
	local rais, carreaux = {}, {}
	sens.carreaux = carreaux
	for k = 1, 5 do
		local a, b, f = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		a.Name, b.Name, a.Parent, b.Parent = "Rai", "Rai", workspace.Terrain, workspace.Terrain
		f.Attachment0, f.Attachment1, f.FaceCamera, f.Segments, f.Width0, f.Width1 = a, b, true, 1, 3.4, 6
		f.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.5, 0.93), NumberSequenceKeypoint.new(1, 1) })
		f.LightEmission, f.LightInfluence, f.Enabled, f.Parent = 0.7, 0, false, a
		rais[k] = { a = a, b = b, f = f }
		if k <= 4 then
			local l = Instance.new("SpotLight")
			l.Face, l.Range, l.Angle, l.Brightness, l.Shadows, l.Enabled = Enum.NormalId.Front, 28, 58, 1.7, k <= 2, false
			local o = Instance.new("Attachment") -- derrière la vitre : la croisée se découpe sur le plancher
			o.Name, o.Parent, l.Parent = "Lune", workspace.Terrain, o
			rais[k].o = o
			rais[k].l = l
		end
	end
	local function recenserVitres(maison) -- le côté de la vitre où il y a une pièce : rien devant, un plafond au-dessus
		table.clear(carreaux)
		for _, p in maison:GetDescendants() do
			if p.Name == "Vitre" and p:IsA("BasePart") and p.Material == M.Neon then
				local normale = p.Size.X < p.Size.Z and p.CFrame.RightVector or p.CFrame.LookVector
				for _, s in { 1, -1 } do
					local n = normale * s
					if not rayon(p.Position + n * 0.4, n * 2.5) and rayon(p.Position + n * 2, V(0, 16, 0)) then
						local bas = rayon(p.Position + n * 5.5, V(0, -14, 0))
						local c = p.Color
						if bas and bas.Position.Y < 0.7 then -- plus bas que le plancher : c'est le porche
							break
						end
						table.insert(carreaux, { vitre = p, haut = p.Position + n * 0.3, bas = bas and bas.Position or p.Position + n * 5.5 - V(0, 6, 0), teinte = lieu == "chateau" and c:Lerp(Color3.new(1, 1, 1), 0.2) or rgb(150, 176, 236) })
						break
					end
				end
			end
		end
	end
	local function majRais(oeil, visibles)
		table.sort(carreaux, function(a, b)
			return (a.haut - oeil).Magnitude < (b.haut - oeil).Magnitude
		end)
		for k, r in rais do
			local c = visibles and carreaux[k]
			local allume = c ~= nil and c ~= false and (c.haut - oeil).Magnitude < 48 and math.abs(c.haut.Y - oeil.Y) < 10
			r.f.Enabled = allume
			if r.l then
				r.l.Enabled = allume and not tactile()
			end
			if allume and r.c ~= c then
				r.c = c
				r.a.WorldCFrame, r.b.WorldPosition = CFrame.lookAt(c.haut, c.bas), c.bas
				r.f.Color = ColorSequence.new(c.teinte)
				if r.l then
					c.vitre.CastShadow = false
					r.l.Color, r.o.WorldCFrame = c.teinte, CFrame.lookAt(c.haut + (c.vitre.Position - c.haut).Unit * 1.8, c.bas)
				end
			end
		end
		return carreaux[1]
	end
	function sens.eclairer(force, duree) -- l'éclair entre par les fenêtres
		for _, r in rais do
			r.f.Brightness = 1 + force * 7
			animer(r.f, duree, { Brightness = 1 })
			if r.l then
				r.l.Brightness = 0.9 + force * 9
				animer(r.l, duree, { Brightness = 0.9 })
			end
		end
		if force > 0.5 then
			sens.eblouir(-0.25, 1.6)
		end
	end

	-- Dehors : flaques et chaussée luisante sous la pluie, haies blanches sous la neige. Tout est rendu à la sortie.
	local avant, flaques = {}, nil
	local function repeindre(p, props)
		avant[p] = avant[p] or { Color = p.Color, Material = p.Material, Reflectance = p.Reflectance }
		for nom, v in props do
			p[nom] = v
		end
	end
	local function habillerDehors()
		local decor = workspace:FindFirstChild("Decor")
		if not decor then
			return
		end
		local NEIGE, rue = rgb(222, 230, 242), nil
		for _, p in decor:GetChildren() do
			if p:IsA("BasePart") then
				if p.Name == "Rue" and p.Size.X > 100 then
					rue = p
				end
				if meteo == "neige" and (p.Material == M.LeafyGrass or p.Material == M.Grass) then
					repeindre(p, { Color = p.Color:Lerp(NEIGE, 0.72) })
				elseif meteo == "neige" and (p.Name == "Rue" and p.Size.X > 100 or p.Name == "Trottoir" or p.Name == "Allee") then
					repeindre(p, { Color = p.Color:Lerp(NEIGE, 0.8), Material = M.Snow })
				elseif meteo == "pluie" and (p.Name == "Rue" and p.Size.X > 100 or p.Name == "Trottoir" or p.Name == "Allee") then
					repeindre(p, { Color = p.Color:Lerp(Color3.new(), 0.3), Reflectance = 0.16 })
				end
			end
		end
		if meteo == "pluie" and rue and UI.details then
			flaques = Instance.new("Folder")
			flaques.Name, flaques.Parent = "Flaques", workspace
			local rng = Random.new(5)
			for k = 1, 16 do
				local x, z = rng:NextNumber(-40, 40), rue.Position.Z + (k <= 9 and rng:NextNumber(-6, 6) or -rng:NextNumber(14, 24))
				local sol = rayon(V(x, 16, z), V(0, -20, 0))
				if sol and sol.Position.Y < 1 and (sol.Instance == workspace.Terrain or sol.Instance == rue) then
					local l, tour = rng:NextNumber(2.6, 5), rng:NextNumber(-0.5, 0.5)
					for q = 0, 2 do -- trois plaques inégales : une flaque en cubes, pas un disque
						local f = ancre("Flaque", V(l * (1 - q * 0.24), 0.05, l * (0.42 + q * 0.16)))
						f.CFrame = CFrame.new(sol.Position + V(0, 0.03 + q * 0.004, 0)) * CFrame.Angles(0, tour, 0) * CFrame.new((q - 1) * l * 0.18, 0, (1 - q) * l * 0.1)
						f.Color, f.Material, f.Reflectance, f.Transparency, f.Parent = rgb(24, 30, 44), M.SmoothPlastic, 0.42, 0.2, flaques
					end
				end
			end
		end
	end

	function sens.sortir()
		for _, e in { averse, gouttes, brume, poussiere } do
			e.Enabled = false
		end
		for _, s in { pluie, vitres, halete } do
			animer(s, 1, { Volume = 0 })
		end
		for p, props in avant do
			for nom, v in props do
				p[nom] = v
			end
		end
		table.clear(avant)
		if flaques then
			flaques:Destroy()
			flaques = nil
		end
		majRais(Vector3.zero, false)
		table.clear(carreaux)
		table.clear(lampes)
		table.clear(bougent)
		froid, sens.vent = false, 0
		SoundService.AmbientReverb = Enum.ReverbType.NoReverb
		Lighting.ExposureCompensation = expo
		entendreMieux(0.2)
		if atmosphere then
			atmosphere.Density, atmosphere.Haze = densite, brouillard
		end
	end
	function sens.entrer()
		meteo, lieu = tableau:GetAttribute("Meteo") or "clair", tableau:GetAttribute("Lieu")
		local d = CIEL[meteo]
		if d then
			averse.Rate, averse.Size, averse.Squash = d[1] * (tactile() and 0.35 or 1), NumberSequence.new(d[2]), NumberSequence.new(d[3])
			averse.Speed, averse.Lifetime, averse.Color = NumberRange.new(d[4][1], d[4][2]), NumberRange.new(d[5][1], d[5][2]), ColorSequence.new(d[6])
			averse.Orientation = meteo == "pluie" and Enum.ParticleOrientation.VelocityParallel or Enum.ParticleOrientation.FacingCamera
			averse.SpreadAngle = Vector2.new(d[8], d[8])
			averse.Transparency = NumberSequence.new(d[7])
		end
		gouttes.Rate, poussiere.Rate = tactile() and 30 or 90, tactile() and 8 or 26
		workspace.GlobalWind = VENT[meteo] or VENT.clair
		sens.vent = lieu == "backrooms" and 0.04 or (lieu == "manoir" or lieu == nil) and 0.35 or 0.09
		vent.SoundId = "rbxassetid://" .. (sens.vent == 0.09 and 9113203961 or SONS.vent) -- les vieux lieux ont un vent de grenier, enregistré bien plus fort
		vent:Play()
		for _, s in { pluie, vitres, halete } do
			if not s.IsPlaying then
				s:Play()
			end
		end
		habillerDehors()
		task.delay(2, function() -- la maison finit d'arriver pendant l'écran noir
			local maison = enPartie() and workspace:FindFirstChild("Maison")
			if maison then
				recenserLampes(maison)
				recenserVitres(maison)
				maison:GetAttributeChangedSignal("Noir"):Connect(function()
					if enPartie() then
						if maison:GetAttribute("Noir") then
							sens.eblouir(-0.6, 5)
						else
							sens.eblouir(0.5, 1.2)
						end
					end
				end)
			end
		end)
	end

	-- L'écho : on mesure la place libre autour de la tête, comme on le fait à l'oreille.
	local function echo(oeil, plafond, sol)
		local R = Enum.ReverbType
		if lieu == "backrooms" then
			local partie = ReplicatedStorage:FindFirstChild("PartieEnCours")
			if partie and partie:GetAttribute("Plan") == "bassins" then -- du carrelage et de l'eau partout : tout résonne
				return R.StoneCorridor
			end
			return R.CarpettedHallway
		elseif not plafond then
			return R.Plain
		elseif oeil.Y < -3 then
			return R.StoneRoom
		end
		local court, long = 40, 0
		for _, d in { { V(20, 0, 0), V(-20, 0, 0) }, { V(0, 0, 20), V(0, 0, -20) } } do
			local a, b = rayon(oeil, d[1]), rayon(oeil, d[2])
			local l = (a and (a.Position - oeil).Magnitude or 20) + (b and (b.Position - oeil).Magnitude or 20)
			court, long = math.min(court, l), math.max(long, l)
		end
		local carrele = sol and SOL[sol.Material.Name] == nil
		if lieu == "chateau" then
			return long > 24 and R.StoneCorridor or R.StoneRoom
		elseif court < 12 and long > 26 then
			return R.Hallway
		elseif carrele then
			return R.Bathroom
		end
		return court > 24 and R.Room or R.LivingRoom
	end

	function sens.suivre(cf) -- à chaque image : ce qui tombe suit le joueur
		local p, regard = cf.Position, cf.LookVector
		nuage.CFrame = CFrame.new(p.X + regard.X * 12, p.Y + 25, p.Z + regard.Z * 12)
		grenier.CFrame = cf * CFrame.new(0, 0, -9)
	end
	local tour = 0
	local function sonder()
		tour += 1
		local cf = camera.CFrame
		local oeil, details = cf.Position, UI.details
		filtre.FilterDescendantsInstances = { joueur.Character }
		local plafond, sol = rayon(oeil, V(0, 26, 0)), rayon(oeil, V(0, -12, 0))
		local maison = workspace:FindFirstChild("Maison")
		local couvert = plafond ~= nil and maison ~= nil and plafond.Instance:IsDescendantOf(maison) -- un arbre n'est pas un toit
		if couvert ~= sens.lu then -- deux mesures d'accord : passer sous un linteau ne compte pas
			sens.lu, couvert = couvert, sens.couvert == true
		end
		if sens.couvert ~= couvert and sens.couvert ~= nil and lieu ~= "backrooms" then
			sens.eblouir(couvert and 0.22 or -0.3, couvert and 1 or 2.6)
		end
		sens.couvert = couvert
		sens.abri += ((couvert and 1 or 0) - sens.abri) * 0.4
		local dehors, cave = 1 - sens.abri, oeil.Y < -3
		if tour % 3 == 0 then
			SoundService.AmbientReverb = echo(oeil, couvert, sol)
		end
		-- Le ciel
		for _, p in etiquettes:GetTagged("Volute") do
			p:FindFirstChildOfClass("ParticleEmitter").Enabled = details and ((p.Position - oeil) * V(1, 0, 1)).Magnitude < 75
		end
		averse.Enabled = details and not couvert and CIEL[meteo] ~= nil
		gouttes.Enabled = details and not couvert and meteo == "pluie"
		brume.Enabled = details and not couvert and meteo == "brume"
		if sol then
			ras.CFrame, volute.CFrame = CFrame.new(oeil.X, sol.Position.Y + 0.1, oeil.Z), CFrame.new(oeil.X, sol.Position.Y + 1.5, oeil.Z)
		end
		if atmosphere then
			atmosphere.Density = densite + dehors * (meteo == "brume" and 0.2 or meteo == "clair" and 0 or 0.04)
			atmosphere.Haze = brouillard + dehors * (meteo == "brume" and 1.2 or 0)
		end
		if meteo == "pluie" then
			animer(pluie, 0.3, { Volume = cave and 0.1 or 0.45 + dehors * 0.9 })
			animer(toit, 0.3, { MidGain = -7 * sens.abri, HighGain = -20 * sens.abri })
		end
		-- La maison
		local pres = majRais(oeil, details and couvert and not cave)
		if pres and meteo == "pluie" then
			vitres.Parent.CFrame = CFrame.new(pres.haut)
		end
		animer(vitres, 0.3, { Volume = pres and meteo == "pluie" and 1 or 0 })
		poussiere.Enabled = details and couvert
		if (cave or lieu == "chateau") and os.clock() > prochaineGoutte then
			prochaineGoutte = os.clock() + 2.5 + math.random() * 5
			goutte.Parent.CFrame = CFrame.new(oeil + V(math.random(-14, 14), 2, math.random(-14, 14)))
			goutte.Volume, goutte.PlaybackSpeed = 0.7, 0.85 + math.random() * 0.35
			goutte:Play()
		end
		-- Le corps : hors d'haleine on halète, dans le froid on souffle de la buée.
		local manque = role() == "intrus" and joueur:GetAttribute("Statut") == "actif" and math.clamp((40 - (joueur:GetAttribute("Endurance") or 100)) / 40, 0, 1) or 0
		animer(halete, 0.35, { Volume = manque * 0.32 })
		froid = lieu ~= "backrooms" and (not couvert or cave or meteo == "neige")
		if details and froid and os.clock() > prochainSouffle and not joueur:GetAttribute("Film") then
			prochainSouffle = os.clock() + 3.1 - manque * 1.9
			gerbe("haleine", (cf * CFrame.new(0, -0.9, -1.9)).Position)
		end
	end
	function sens.souffler(corps, c, t) -- le cerf aussi respire : on voit son haleine avant de le voir
		if froid and UI.details and not c.joueur:GetAttribute("Embuscade") and not corps:GetAttribute("Chasseur") then
			local n = math.floor(t * 0.42)
			local tete = n ~= c.souffleN and corps:FindFirstChild("Head")
			c.souffleN = n
			if tete and c.racine and (tete.Position - camera.CFrame.Position).Magnitude < 60 then
				gerbe("buee", tete.Position + c.racine.CFrame.LookVector * 1.4 - V(0, 0.3, 0))
			end
		end
	end
	task.spawn(function()
		while true do
			task.wait(0.25)
			if enPartie() and lieu then
				sonder()
			end
		end
	end)
	if enPartie() then
		sens.entrer()
	end
end)
---------------------------------------------------------------- Ce qui vit : le regard, les pièces qui tournent

do
	local V, etiquettes = Vector3.new, game:GetService("CollectionService")
	local function chasseurVu(c, portee) -- le corps du chasseur le plus proche de ce raton ; jamais en embuscade, sa peur le trahirait
		local mieux, distance = nil, portee or 34
		local corps = etiquettes:GetTagged("CerfBot")
		for _, j in Players:GetPlayers() do
			if j:GetAttribute("Role") == "proprio" and j.Character then
				table.insert(corps, j.Character)
			end
		end
		for _, m in corps do
			local h = m:FindFirstChild("HumanoidRootPart")
			local d = h and (h.Position - c.racine.Position).Magnitude or math.huge
			if d < distance and not (Players:GetPlayerFromCharacter(m) or m):GetAttribute("Embuscade") then
				mieux, distance = h, d
			end
		end
		return mieux, distance
	end
	function sens.menace() -- pour son ombre portée
		return (chasseurVu({ racine = { Position = camera.CFrame.Position } }, 60))
	end
	local rayon = CONFIG.rayon()
	rayon.FilterType = Enum.RaycastFilterType.Exclude
	local function enVue(c, h) -- un mur entre eux : il a peur, mais ne montre pas d'où ça vient
		rayon.FilterDescendantsInstances = { c.racine.Parent, h.Parent }
		local yeux = c.racine.Position + V(0, 1.5, 0)
		return not workspace:Raycast(yeux, h.Position + V(0, 1.5, 0) - yeux, rayon)
	end
	local function versDegres(racine, position, max) -- l'angle de cou pour regarder là
		local p = racine.CFrame:PointToObjectSpace(position)
		return math.clamp(math.deg(math.atan2(-p.X, -p.Z)), -max, max)
	end
	function sens.vivre(double, c, t, dt)
		local moi = c.joueur == joueur and enPartie()
		local tete = double:FindFirstChild("Head")
		if moi or not tete or (tete.Position - camera.CFrame.Position).Magnitude > 55 then
			c.peur, c.vers, c.menace = nil, nil, nil
			return
		end
		-- Où il regarde, et combien il a peur : quatre fois par seconde.
		if t > (c.prochainRegard or 0) then
			c.prochainRegard = t + 0.25
			c.veutPeur, c.menace = 0, nil
			if c.cerf then
				local vu = c.joueur and Players:GetPlayerByUserId(c.joueur:GetAttribute("Vise") or 0) -- le bot dit qui il a vu : toute la partie voit sa tête se tourner
				c.menace = vu and vu.Character and vu.Character:FindFirstChild("HumanoidRootPart") or nil
			elseif c.joueur and c.racine and c.joueur:GetAttribute("Statut") == "actif" and not c.joueur:GetAttribute("Cache") and not c.joueur:GetAttribute("Ombre") then
				local h, d = chasseurVu(c)
				c.menace, c.veutPeur = h and enVue(c, h) and h or nil, h and math.clamp((34 - d) / 20, 0, 1) or 0
			end
		end
		c.peur = (c.peur or 0) + ((c.veutPeur or 0) - (c.peur or 0)) * math.min(dt * 3, 1)
		if not c.cerf then
			Catalogue.grimacer(double, UI.expression(c, t, dt), dt)
		end
		local vise = c.menace and c.menace.Parent and c.racine and versDegres(c.racine, c.menace.Position, c.cerf and 55 or 75)
		if vise and c.cerf and math.abs(vise) >= 55 then
			vise = nil -- derrière lui : il ne le voit pas
		end
		local de, repos = c.vers or c.cerf and c.guette or 0, c.cerf and c.ronde or 0 -- il part d'où il regardait, et il y revient : jamais d'à-coup
		c.vers = vise and de + (vise - de) * math.min(dt * (c.cerf and 2.6 or 7), 1) or c.vers and math.abs(c.vers - repos) > 1 and c.vers + (repos - c.vers) * math.min(dt * 5, 1) or nil
	end

	-- La hache siffle et te manque : on la sent passer.
	function sens.froler(c)
		local h = joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
		if role() ~= "intrus" or not (h and c.racine) or not enPartie() or joueur:GetAttribute("Statut") ~= "actif" or (h.Position - c.racine.Position).Magnitude > 12 then
			return
		end
		local vie = joueur:GetAttribute("Vie")
		task.delay(0.24, function()
			if joueur:GetAttribute("Vie") == vie and joueur:GetAttribute("Statut") == "actif" then
				son(SONS.siffle, 0.9)
				secousse = math.max(secousse, 0.45)
				if UI.secousses then
					camera.FieldOfView += 5
				end
			end
		end)
	end

	-- Ce qu'on peut prendre ne bouge pas et ne brille pas : l'invite n'apparaît que tout près, jamais à travers un mur, et un petit reflet passe de temps en temps.
	local filtre, prochain = CONFIG.rayon(), 0
	filtre.RespectCanCollide = true
	RunService.PreSimulation:Connect(function()
		if os.clock() < prochain then
			return
		end
		prochain = os.clock() + 0.2
		local h = enPartie() and joueur.Character and joueur.Character:FindFirstChild("HumanoidRootPart")
		local voleur = h and role() == "intrus" and joueur:GetAttribute("Statut") == "actif" and not joueur:GetAttribute("Cache")
		for _, o in h and etiquettes:GetTagged("Butin") or {} do
			local invite, reflet = o:FindFirstChildOfClass("ProximityPrompt"), o:FindFirstChild("Reflet")
			if invite then
				local oeil = h.Position + Vector3.new(0, 1.2, 0)
				local vers = o.Position + Vector3.new(0, 0.5, 0) - oeil
				local portee = CONFIG.Pieces.portee + (joueur:GetAttribute("Portee") or 0)
				local pres = voleur and vers.Magnitude < CONFIG.Pieces.reflet
				if pres then
					filtre.FilterDescendantsInstances = { joueur.Character }
					local mur = workspace:Raycast(oeil, vers, filtre)
					pres = not mur or mur.Distance > vers.Magnitude - 1.7
				end
				invite.MaxActivationDistance, invite.Enabled = portee, pres == true
				if pres and reflet and math.random() < 0.09 then
					reflet:Emit(1)
				end
			end
		end
	end)
end

-- L'eau : sur le fond, deux couches de lumière qui glissent l'une sur l'autre. Et le relief des murs, des sols et des portes, posé seulement s'il se charge vraiment.
do
	local etiquettes = game:GetService("CollectionService")
	RunService.RenderStepped:Connect(function()
		local t = os.clock()
		for _, e in UI.details and enPartie() and etiquettes:GetTagged("Reflet") or {} do
			local a, b = e:FindFirstChild("Onde1"), e:FindFirstChild("Onde2")
			if a and b then
				a.OffsetStudsU, a.OffsetStudsV = (t * 0.42) % 13, math.sin(t * 0.31) * 1.6
				b.OffsetStudsU, b.OffsetStudsV = math.sin(t * 0.23) * 2.1, (-t * 0.3) % 21
			end
		end
	end)
	task.spawn(function()
		local qui = CONFIG.Relief
		if not qui or not UI.details or qui == "admins" and not table.find(CONFIG.Admins, joueur.Name) then
			return
		end
		local boite = ReplicatedStorage:WaitForChild("Reliefs", 90)
		if not boite then
			return
		end
		-- Beaucoup de pièces partagent la même image : une seule demande par image, et seulement pour ce qui est vraiment dans le monde. Quatre à la fois, trois essais.
		-- Tout ou rien : si une image sur cinq manque, on retire tout le relief déjà posé. Un mur brillant à côté d'un mur mat se voyait bien plus que l'absence de relief.
		local etats, attendent, file, ratees, demandes, coupe = {}, {}, {}, {}, 0, false
		local function image(r)
			local ok, uri = pcall(function()
				return r.ColorMapContent.Uri
			end)
			return ok and uri and uri ~= "" and uri or r.Name
		end
		local function poser(p)
			local r = not coupe and p:IsDescendantOf(workspace) and not p:FindFirstChildOfClass("SurfaceAppearance") and boite:FindFirstChild(p:GetAttribute("Relief") or "")
			if not r then
				return
			end
			local cle = image(r)
			if etats[cle] == true then
				local pose = r:Clone()
				pose.Name, pose.Parent = "ReliefPose", p
			elseif etats[cle] == nil then
				attendent[cle] = attendent[cle] or {}
				if #attendent[cle] == 0 then
					table.insert(file, { cle, r })
					demandes += 1
				end
				table.insert(attendent[cle], p)
			end
		end
		local function essayer(cle, r)
			local dits = {}
			for essai = 1, 3 do
				table.clear(dits)
				local ok = pcall(function()
					game:GetService("ContentProvider"):PreloadAsync({ r }, function(_, etat)
						table.insert(dits, etat == Enum.AssetFetchStatus.Success and "ok" or typeof(etat) == "EnumItem" and etat.Name or "?")
					end)
				end)
				local mal = not ok
				for _, d in dits do
					mal = mal or d ~= "ok"
				end
				if not mal and #dits > 0 then
					etats[cle] = true
					for _, p in attendent[cle] do
						poser(p)
					end
					attendent[cle] = nil
					return
				end
				task.wait(essai * 4)
			end
			etats[cle] = false -- la simple image de couleur reste : rien ne manque à l'écran, sauf le relief
			table.insert(ratees, (dits[1] and table.concat(dits, ",") or "aucune réponse") .. " " .. r.Name)
			if not coupe and #ratees >= 3 and #ratees >= demandes * 0.2 then
				coupe = true
				table.clear(file)
				for _, p in etiquettes:GetTagged("Relief") do
					local x = p:FindFirstChild("ReliefPose")
					if x then
						x:Destroy()
					end
				end
			end
		end
		local function suivre(p)
			poser(p)
			p:GetAttributeChangedSignal("Relief"):Connect(function() -- il a changé de combinaison : l'ancien relief garderait l'ancienne couleur
				local x = p:FindFirstChild("ReliefPose")
				if x then
					x:Destroy()
				end
				poser(p)
			end)
		end
		etiquettes:GetInstanceAddedSignal("Relief"):Connect(function(p)
			task.defer(suivre, p)
		end)
		for _, p in etiquettes:GetTagged("Relief") do
			suivre(p)
		end
		for _ = 1, 4 do
			task.spawn(function()
				while true do
					local q = table.remove(file, 1)
					if q then
						essayer(q[1], q[2])
					else
						task.wait(0.5)
					end
				end
			end)
		end
		local dit = 0
		while true do -- pour les admins : combien, et surtout pourquoi
			task.wait(45)
			if #ratees > dit then
				dit = #ratees
				warn((coupe and "Relief coupé partout, pour rester uniforme : " or "Relief absent : ") .. dit .. " images sur " .. demandes .. " (la couleur, elle, est là). Exemple : " .. ratees[dit])
			end
		end
	end)
end

basculer()
