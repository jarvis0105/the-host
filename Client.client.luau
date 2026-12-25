-- Trash Bandits — script client « Client » (StarterPlayer > StarterPlayerScripts, LocalScript)
-- Vue à la première personne, touches, animations, invites « E », grands moments (rôle, capture, bilan) et mode spectateur.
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

---------------------------------------------------------------- Lampe torche, mains et objets tenus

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

-- Lampe torche accrochée à la caméra : elle suit exactement le regard (haut/bas compris).
local support = piece(Vector3.one * 0.2, PAPIER, nil, nil, camera)
support.Transparency = 1
local torche = Instance.new("SpotLight")
torche.Face = Enum.NormalId.Front
torche.Range = 60
torche.Angle = 76
torche.Brightness = 6
torche.Color = rgb(255, 236, 200)
torche.Shadows = true
torche.Parent = support
local halo = Instance.new("SpotLight") -- le bord doux du faisceau : on voit aussi où l'on met les pieds
halo.Face, halo.Range, halo.Angle, halo.Brightness, halo.Color, halo.Shadows, halo.Parent = Enum.NormalId.Front, 34, 135, 1.3, torche.Color, false, support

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
for _, nom in { "Vase", "Casserole", "Canard", "Reveil", "Citrouille", "LampeTorche" } do -- la main seule : l'objet vient de VRAIS
	MAINS[nom] = { { Vector3.one * 0.85, PEAU, CFrame.new(0, -0.25, 0.1), nil, BOULE }, { Vector3.new(1.8, 0.62, 0.62), ENCRE, CFrame.new(0, -0.35, 1.2) * TOURNE, Enum.Material.Fabric, CYLINDRE } }
end
local manches, gants = {}, {} -- repeintes aux couleurs du skin porté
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
	LampeTorche = { "LampeTorche", CFrame.new(0, 0.15, -0.6) },
}
local verre -- la vitre de la lampe : elle s'allume et s'éteint avec elle
local function modele(nom, gauche)
	local parts = {}
	local function ajouter(p, cf, transparence)
		table.insert(parts, { p, cf, transparence })
	end
	-- Les pattes sculptées, si le lot est là : elles remplacent la main et le bras ; l'objet à lancer reste le sien.
	local lot, groupe = corps and corps:FindFirstChild("Poignes"), nom == "LampeTorche" and "Lampe" or nom == "poing" and (gauche and "LibreG" or "Libre") or nom ~= "arme" and nom ~= "poele" and "Coupe"
	local zero = groupe and lot and lot:FindFirstChild("Zero")
	for _, q in zero and lot:GetChildren() or {} do
		local quoi = q.Name == groupe and "" or q.Name:sub(1, #groupe) == groupe and q.Name:sub(#groupe + 1)
		if quoi and (quoi == "" or quoi == "Main" or quoi == "Griffe" or quoi == "Poil" or quoi == "Verre") then
			local p = q:Clone()
			p.CastShadow, p.Color, p.Parent = false, quoi == "" and p.Color or rgb(30, 25, 25), camera
			ajouter(p, (groupe == "Coupe" and CFrame.new(0, 0.24, -0.3) or CFrame.identity) * CFrame.new(-zero:GetAttribute("Place").Position) * q:GetAttribute("Place"))
			verre = quoi == "Verre" and p or verre
			table.insert(quoi == "Main" and gants or quoi == "Poil" and manches or {}, p)
		end
	end
	-- Vraie main et vrai avant-bras (ceux des personnages), doigts vers l'avant.
	local function membre(nomMembre, taille, cf, liste, matiere)
		local p = membres[(gauche and "Left" or "Right") .. nomMembre]
		for _, q in pattes and pattes:GetChildren() or {} do
			if q:GetAttribute("Patte") == p.Name then -- sculptée : à ses proportions, les doigts dans le prolongement du bras
				p = q
				taille = nomMembre == "Hand" and q.Size * 1.15 or taille
				cf *= nomMembre == "Hand" and CFrame.new(0, 0, -0.25) * CFrame.Angles(math.rad(-12), 0, 0) or CFrame.identity
			end
		end
		p = p:Clone()
		p:ClearAllChildren()
		p.TextureID, p.Material, p.Size = "", matiere, taille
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
	local vrai = not (zero and groupe == "Lampe") and corps and VRAIS[nom] and corps:FindFirstChild(VRAIS[nom][1])
	if vrai then
		local copie = vrai:Clone()
		copie:PivotTo(VRAIS[nom][2])
		for _, p in copie:GetDescendants() do
			if p:IsA("BasePart") then
				p.CastShadow, p.Anchored, p.CanCollide = false, true, false
				ajouter(p, p.CFrame)
			end
		end
		copie.Parent = camera
	end
	if nom == "arme" and membres then -- un chasseur sculpté voit ses propres mains, et son arme à lui
		function MAINS.ganter(double)
			local paume = CFrame.new(0, 0.7, 0.45) * CFrame.Angles(math.rad(38), math.rad(12), 0) * CFrame.Angles(math.rad(90), 0, 0)
			for k = #parts, 3, -1 do
				parts[k][1]:Destroy()
				parts[k] = nil
			end
			local place = double:GetAttribute("Arme")
			local lame = double:FindFirstChild("Hache", true)
			lame = place and lame and lame:FindFirstChild("Sculpture")
			if lame then
				lame = lame:Clone()
				lame:ClearAllChildren()
				lame.Anchored, lame.CastShadow, lame.LocalTransparencyModifier, lame.Parent = true, false, 0, camera
				ajouter(lame, paume * CFrame.new(-(double:GetAttribute("Paume") or Vector3.zero)) * place)
			end
			for _, q in double.Details:GetChildren() do
				local k = ({ RightLowerArm = 1, RightHand = 2 })[q:GetAttribute("Membre") or ""]
				if k then
					local p = q:Clone()
					for _, w in p:GetChildren() do
						if w:IsA("WeldConstraint") then
							w:Destroy()
						end
					end
					p.Anchored, p.CastShadow, p.LocalTransparencyModifier, p.Parent = true, false, 0, camera
					parts[k][1]:Destroy()
					parts[k] = { p, CFrame.new(0, 0.7, 0.45) * CFrame.Angles(math.rad(38), math.rad(12), 0) * CFrame.new(0, 0, k == 1 and 1.02 or 0) * CFrame.Angles(math.rad(90), 0, 0) * double[q:GetAttribute("Membre")].CFrame:ToObjectSpace(q.CFrame).Rotation }
				end
			end
		end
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
local poingGauche, poingDroit, arme = modele("poing", true), modele("poing"), modele("arme")
local poele = modele("poele")
local lances = {} -- ce qu'on tient avant de le lancer
for _, nom in { "Vase", "Casserole", "Canard", "Reveil", "Citrouille" } do
	lances[nom] = modele(nom)
end
local lampeTenue = modele("LampeTorche", true)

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
	victoire = { math.huge, UI.triompher },
	boude = { math.huge, function(t) -- en cage : bras croisés, il tape du pied et fait non de la tête
		return { Waist = A(-8), Neck = A(-16, math.sin(t * 2.2) * 26), LeftShoulder = A(42, 0, 30), RightShoulder = A(52, 0, -30), LeftElbow = A(96), RightElbow = A(88), RightAnkle = A(math.max(math.sin(t * 9), 0) * 24) }
	end },
	pleure = { math.huge, UI.pleurer },
	dort = { math.huge, UI.dormir },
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
		local buste = (c.sabots and 3 or 13) + course * 13 + choc * 4 + c.souffle * 3
		p.Waist, p.Neck = A(-buste, -s * 15 * pas, -k * 4 * pas), A(buste - 7 + c.souffle * 2 + c.fixe * 9, c.guette + s * 7 * pas, c.casse + 11 * (1 - pas) * (1 - c.fixe)) -- au repos, la tête penche ; dès qu'il a vu quelqu'un, elle se redresse
		p.LeftShoulder, p.LeftElbow = A((c.sabots and 8 or 20) - s * (c.sabots and 25 or 32) * pas - c.souffle * 2, 0, -9 - c.souffle * 3), A((c.sabots and 12 or 24) + math.max(-s, 0) * 26 * pas)
		p.RightShoulder, p.RightElbow = A(16 + s * 13 * pas - c.souffle * 2, 0, 10 + c.souffle * 3), A(26 + course * 22)
		p.RightWrist = A(-56 + pas * 26, -10 - pas * 24, 0) -- à l'arrêt, la hache pend ; en marche, la lame de biais : on la voit de face
	end,
	bouffon = function(p, c, s, k, pas, t) -- un pantin qui danse : il rebondit, tout pend et suit en retard, la tête ballotte
		local saut, retard = math.abs(k) * pas, math.sin((c.phase or 0) - 0.9)
		local function jambe(sens)
			return { 7 + s * sens * 29 * pas, 9 + math.max(k * sens, 0) * 58 * pas, nil, -sens * 5 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, A(0, s * 9 * pas, k * 3 * pas), -0.1 * pas - (1 - saut) * 0.12 * pas)
		p.Waist, p.Neck = A(-13 - c.souffle * 2, -s * 15 * pas, -k * 9 * pas), A(9 + c.souffle, c.guette * 0.8 + s * 7 * pas, retard * 13 * pas)
		p.LeftShoulder, p.LeftElbow = A(9 - retard * 27 * pas, 0, -15 - saut * 14 - c.souffle * 2), A(24 + retard * 16 * pas)
		p.RightShoulder, p.RightElbow = A(6 + retard * 12 * pas, 0, 13 + saut * 6 + c.souffle * 2), A(22 + pas * 10)
		p.RightWrist = A(-24, -26, 0)
	end,
	creature = function(p, c, s, k, pas, t) -- elle marche les bras ballants ; en course, le buste se tord et les épaules lancent les bras
		local course, choc = math.clamp((c.v - 13) / 6, 0, 1), math.max(math.cos(2 * (c.phase or 0) - 0.5), 0) ^ 3 * pas
		local tic = c.casse / 16 * (1 - pas)
		local function jambe(sens)
			return { 15 + course * 11 + s * sens * (22 + course * 13) * pas, 24 + math.max(k * sens, 0) * (34 + course * 48) * pas, nil, -sens * 4 }
		end
		jambes(p, c, { jambe(1), jambe(-1) }, A(-course * 6, s * (8 + course * 7) * pas, k * 5 * pas), -choc * (0.03 + course * 0.03))
		local buste, tors = 5 + course * 13 + choc * (3 + course * 3) + c.souffle * 3 - c.fixe * 5, s * (12 + course * 19) * pas
		p.Waist, p.Neck = A(-buste, -tors, -k * (3 + course * 6) * pas + tic * 3), A(buste - 5 - choc * course * 5, c.guette + tors * 0.85, -tic * 9 + c.casse)
		local bras, plie = s * (20 + course * 42) * pas, 12 + course * 40
		p.LeftShoulder, p.LeftElbow = A(9 + course * 14 - bras + c.souffle * 2, -tors * 0.3, -8 - course * 9 - c.souffle * 3), A(plie + math.max(-s, 0) * 26 * pas)
		p.RightShoulder, p.RightElbow = A(9 + course * 14 + bras + c.souffle * 2, -tors * 0.3, 8 + course * 9 + c.souffle * 3), A(plie + math.max(s, 0) * 26 * pas)
	end,
	boite = function(p, c, s, k, pas, t) -- la patte gauche ne plie plus : il la jette de côté, puis tombe dessus
		local appui, jete = math.max(-k, 0) * pas, math.max(k, 0) * pas
		jambes(p, c, { { s * 20 * pas, 2, nil, -4 - jete * 20 }, { 16 - s * 32 * pas, 30 + appui * 44 } }, A(0, 0, 5 + appui * 12 - jete * 6), jete * 0.16)
		p.Waist, p.Neck = A(-12 - appui * 12, 0, -4 - appui * 8), A(10 + appui * 6, 0, appui * 6)
		p.LeftShoulder, p.LeftElbow = A(14 + s * 6 * pas, 0, 6), A(8) -- une main sur la cuisse, l'autre fait balancier
		p.RightShoulder, p.RightElbow = A(18 + appui * 30, 0, 22 + appui * 44), A(46 - appui * 24)
	end,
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
-- Effets portés à la décharge, faits de petites pièces : { nombre, matière, mouvement(pièce, rang, corps, temps, c) }. Le serveur n'en demande jamais pendant une partie.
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
	DANSES.trainees = UI.TRAINEES -- décrites dans Interface
	-- Un nuage de pièces accroché à un corps (effet, traînée, décor d'une emote) : refait quand `nom` change, détruit quand il n'y en a plus.
	function DANSES.nuee(c, cle, nom, modele)
		local n = c[cle]
		if (n and n.nom) ~= nom then
			if n then
				n.dossier:Destroy()
				c[cle], n = nil, nil
			end
			if modele then
				n = { nom = nom, dossier = Instance.new("Folder"), pieces = {}, nes = {}, rang = 0 }
				n.dossier.Name, n.dossier.Parent = "Effet", workspace
				for k = 1, modele[1] do
					n.pieces[k] = piece(Vector3.one * 0.1, BLANC, Enum.Material[modele[cle == "trace" and 4 or 2]], cle == "trace" and modele[5] or nil, n.dossier)
					n.pieces[k].Transparency = cle == "trace" and 1 or 0
				end
				c[cle] = n
			end
		end
		return n
	end
	function DANSES.semer(corps, c, t)
		local nom = c.joueur and c.joueur:GetAttribute("Trainee")
		local modele = DANSES.trainees[nom or ""]
		local n = DANSES.nuee(c, "trace", modele and nom, modele)
		local gauche, droite = corps:FindFirstChild("LeftFoot"), corps:FindFirstChild("RightFoot")
		if not (n and gauche and droite and c.racine) then
			return
		end
		local ici = c.racine.Position
		ici = Vector3.new(ici.X, math.min(gauche.Position.Y - gauche.Size.Y / 2, droite.Position.Y - droite.Size.Y / 2), ici.Z)
		local avant = n.avant or ici
		local pas = (ici - avant).Magnitude
		if pas > 14 or not n.avant then
			n.avant = ici -- téléporté : on ne tire pas un trait à travers la place
		elseif pas > 1.25 then
			n.rang += 1
			n.nes[n.rang % (modele[1] // modele[2])] = { t, CFrame.lookAt((avant + ici) / 2, ici), n.rang, pas }
			n.avant = ici
		end
		for k, p in n.pieces do
			local ne = n.nes[(k - 1) // modele[2]]
			local u = ne and (t - ne[1]) / modele[3] or 1
			if u < 1 then
				p.Transparency = 0
				modele[6](p, (k - 1) % modele[2] + 1, u, ne[2], ne[3], t, ne[4])
			elseif p.Transparency < 1 then
				p.Transparency = 1
			end
		end
	end
	-- Le compagnon : une pièce maîtresse par groupe (corps, tête, queue, pattes), le reste soudé dessus ; il ne coûte que sept déplacements par image.
	local GABARIT = 1.25 -- dessinés tout petits, montrés un peu plus grands
	function DANSES.apprivoiser(corps, c, t, dt)
		local j = c.joueur
		local nom = not c.cerf and j and j:GetAttribute("Compagnon") or nil
		if nom and (j:GetAttribute("Cache") or j:GetAttribute("Ombre") or j:GetAttribute("Allure") == "discret" or j:GetAttribute("Film") or not c.racine or (c.racine.Position - camera.CFrame.Position).Magnitude > 90) then
			nom = nil -- jamais là quand son raton se cache
		end
		local b = c.bete
		if (b and b.nom) ~= nom then
			if b then
				b.modele:Destroy()
				c.bete, b = nil, nil
			end
			local a = Catalogue.ParId[nom or ""]
			if a and a.animal then
				local liste, pivots, vol = a.animal()
				local modele, poses = Catalogue.monter(liste, "Compagnon")
				b = { nom = nom, modele = modele, pivots = pivots, vol = vol, groupes = {}, phase = 0, v = 0, graine = j.UserId % 7 }
				for _, q in poses do
					q[1].Size *= GABARIT
					q[3] = CFrame.new(q[3].Position * (GABARIT - 1)) * q[3]
					q[1].CFrame = q[3]
					local maitre = b.groupes[q[2]]
					if maitre then
						local w = Instance.new("WeldConstraint")
						w.Part0, w.Part1, w.Parent = maitre[1], q[1], q[1]
						q[1].Anchored, q[1].Massless = false, true
					else
						b.groupes[q[2]] = { q[1], q[3] }
					end
				end
				modele.Parent = workspace
				c.bete = b
			end
		end
		if not b then
			return
		end
		local r = c.racine.CFrame
		local pied = corps:FindFirstChild("LeftFoot")
		local sol = pied and math.min(pied.Position.Y, corps.RightFoot.Position.Y) - pied.Size.Y / 2 or r.Y - 3
		local place = r * Vector3.new(2.1, 0, 2.3)
		local but = Vector3.new(place.X, sol, place.Z)
		local ici = b.ici or but
		if (but - ici).Magnitude > 18 then
			ici = but
		end
		local ecart = (but - ici) * Vector3.new(1, 0, 1)
		local v = ecart.Magnitude > (b.v > 0.5 and 0.35 or 1.1) and math.min(ecart.Magnitude * 5, 30) or 0
		b.v += (v - b.v) * math.min(dt * 10, 1)
		if ecart.Magnitude > 0.01 then
			ici += ecart.Unit * math.min(b.v * dt, ecart.Magnitude)
		end
		ici = Vector3.new(ici.X, ici.Y + (but.Y - ici.Y) * math.min(dt * 12, 1), ici.Z) -- il monte les marches avec un temps de retard
		b.ici = ici
		b.phase += dt * (b.v > 0.6 and 5 + b.v * 0.9 or 0)
		local vers = b.v > 0.6 and ecart.Magnitude > 0.05 and ecart or (r.Position - ici) * Vector3.new(1, 0, 1) -- à l'arrêt, il lève le museau vers son raton
		local cap = math.atan2(-vers.X, -vers.Z)
		local tourne = (cap - (b.cap or cap) + math.pi) % (2 * math.pi) - math.pi
		b.cap = (b.cap or cap) + tourne * math.min(dt * 9, 1)
		local allure = math.clamp(b.v / 6, 0, 1)
		local s, k = math.sin(b.phase), math.cos(b.phase)
		local souffle = math.sin(t * 2.6) * 0.02
		local haut, tour, roulis, pique = math.abs(k) * 0.16 * allure, 0, k * 0.05 * allure, s * 0.06 * allure
		if b.vol then -- il plane à hauteur d'épaule, penché vers l'avant quand il file
			haut, roulis, pique = b.vol + math.sin(t * 2.2 + b.graine) * 0.2, math.clamp(-tourne, -1, 1) * 0.5, -0.32 * allure
		elseif b.pivots.brosses then
			haut, roulis, pique = 0, 0, 0
		end
		if c.mime then -- son raton danse : lui aussi
			haut += math.abs(math.sin(t * 7)) * 0.7
			tour, roulis = t * 5, math.sin(t * 7) * 0.2
		elseif allure < 0.1 then -- toutes les huit secondes : une pirouette, ou il s'ébroue
			local u, fois = (t + b.graine) % 8, (t + b.graine) // 8 % 2
			if u < 0.8 and fois == 0 then
				local e = u / 0.8
				haut += math.sin(e * math.pi) * 0.9
				tour = e * e * (3 - 2 * e) * math.pi * 2
			elseif u < 0.7 and fois == 1 then
				roulis = math.sin(u * 48) * 0.2 * (1 - u / 0.7)
			end
		end
		local base = CFrame.new(ici + Vector3.new(0, haut, 0)) * CFrame.Angles(0, b.cap + tour, 0) * CFrame.Angles(pique, 0, roulis)
		local aile = b.vol and math.sin(t * (b.vol < 1.5 and 4 or 13 + allure * 5)) * (b.vol < 1.5 and 0.3 or 0.6) or math.abs(math.sin(t * 16)) * (c.mime and 0.8 or allure * 0.7)
		local tours = {
			Corps = CFrame.new(0, souffle, 0),
			Tete = CFrame.Angles((1 - allure) * (0.16 + math.sin(t * 0.9) * 0.1) - s * 0.08 * allure, (1 - allure) * math.clamp(math.sin(t * 0.6) * 2, -1, 1) * 0.45, (1 - allure) * math.sin(t * 0.37) * 0.14),
			Queue = CFrame.Angles(math.sin(t * 1.3) * 0.08 * (1 - allure), math.sin(t * 3.4 + b.phase) * (0.18 + 0.2 * allure), 0),
			LeftAile = CFrame.Angles(0, 0, -aile), RightAile = CFrame.Angles(0, 0, aile),
			LeftAvant = CFrame.Angles(s * 0.75 * allure, 0, 0), RightAvant = CFrame.Angles(-s * 0.75 * allure, 0, 0), LeftArriere = CFrame.Angles(-s * 0.75 * allure, 0, 0), RightArriere = CFrame.Angles(s * 0.75 * allure, 0, 0),
		}
		if b.pivots.brosses then
			tours.LeftAvant, tours.RightAvant = CFrame.Angles(0, -t * 9, 0), CFrame.Angles(0, t * 9, 0)
		end
		for groupe, q in b.groupes do
			local pivot = CFrame.new((b.pivots[groupe] or Vector3.zero) * GABARIT)
			q[1].CFrame = base * pivot * (tours[groupe] or CFrame.identity) * pivot:Inverse() * q[2]
		end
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
	return function(cf, angles)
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

local finCharge = 0 -- la vue du cerf s'élargit jusque-là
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
-- Ce que « Immersion », plus bas, partage avec l'image : le retard de la lampe, la chute, l'abri (0 dehors, 1 sous un toit).
local sens = { regard = CFrame.identity, vy = 0, bas = 0, elan = 0, abri = 1, vent = 0.35, panne = 0, creux = 0, file = Instance.new("BlurEffect") }
sens.file.Name, sens.file.Size, sens.file.Parent = "Mouvement", 0, Lighting

local function image(dt)
	local cf = camera.CFrame
	local dedans = enPartie() and not joueur:GetAttribute("Film") and not UI.dehors
	do -- la lampe a un poids : elle suit le regard avec un temps de retard, tremble dans une main qui a peur, et faiblit quand il est là
		local t, proche = os.clock(), joueur:GetAttribute("Danger") or 1
		local main = 0.4 + (UI.secousses and math.max(0.75 - proche, 0) * 3 or 0)
		sens.regard = sens.regard:Lerp(cf - cf.Position, 1 - math.exp(-dt * 16))
		support.CFrame = CFrame.new((cf * CFrame.new(0.4, -0.3, 0)).Position) * sens.regard * CFrame.Angles(math.rad(math.noise(t * 1.3, 5) * main), math.rad(math.noise(t * 1.1, 9) * main), 0)
		if t > sens.panne then
			sens.panne, sens.creux = t + 1.5 + math.random() * 4, t + 0.04 + math.random() * 0.09
		end
		torche.Brightness = UI.secousses and proche < 0.5 and t < sens.creux and 1.8 or 6
		-- Un regard qui tourne vite laisse une traînée ; jamais à l'arrêt, ni en marchant droit. L'écart de la lampe donne la vitesse.
		local ecart = math.acos(math.clamp(sens.regard.LookVector:Dot(cf.LookVector), -1, 1))
		sens.file.Size = dedans and UI.secousses and UI.details and math.clamp((ecart - 0.07) * 38, 0, 9) or 0
	end
	if sens.suivre then
		sens.suivre(cf)
		sens.frayeur.tic()
	end
	torche.Enabled = (dedans or UI.dehors) and joueur:GetAttribute("TorcheEteinte") ~= true
	halo.Enabled = torche.Enabled

	local perso = joueur.Character
	local humanoide = perso and perso:FindFirstChildOfClass("Humanoid")
	local racine = perso and perso:FindFirstChild("HumanoidRootPart")
	local torcheTete = perso and perso:FindFirstChild("Head") and perso.Head:FindFirstChild("Torche")
	if torcheTete then
		torcheTete.Enabled = false -- la lampe de la caméra la remplace chez toi
	end
	local v = racine and Vector2.new(racine.AssemblyLinearVelocity.X, racine.AssemblyLinearVelocity.Z).Magnitude or 0
	local sprinte = joueur:GetAttribute("Allure") == "sprint" and v > 16 and dedans
	temps += dt * math.max(v * 0.55, 1.5)
	local porte = dedans and joueur:GetAttribute("Porte") ~= nil -- le gros lot : les deux pattes prises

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
	local jet = r == "intrus" and dedans and not cache and not porte and joueur:GetAttribute("Projectile") or nil
	for nom, poser in lances do
		poser(nom == jet and tenue * CFrame.new(1.3, -1.25 + math.sin(temps) * 0.06, -2.3) * CFrame.Angles(math.rad(8), math.rad(-12), 0) or nil)
	end
	local eclaire, court = r == "intrus" and dedans and not cache and not porte, r == "intrus" and dedans and v > 10 -- la lampe reste en patte, même éteinte : il n'a qu'elle
	if verre and sens.verre ~= torche.Enabled then
		sens.verre = torche.Enabled
		verre.Material, verre.Color = sens.verre and Enum.Material.Neon or Enum.Material.Glass, sens.verre and rgb(255, 240, 206) or rgb(70, 72, 74)
	end
	sens.baisse = (sens.baisse or 0) + ((torche.Enabled and 0 or 1) - (sens.baisse or 0)) * math.min(dt * 9, 1)
	local foulee = court and math.sin(temps) or 0
	lampeTenue(eclaire and tenue * CFrame.new(-1.2 + foulee * 0.05, -0.96 + math.sin(temps + 1) * 0.05 - sens.baisse * 0.3 - math.abs(foulee) * 0.06, -1.86 + foulee * 0.1) * CFrame.Angles(math.rad(6 - sens.baisse * 26 + foulee * 4), math.rad(-9 + foulee * 3), math.rad(foulee * 5)) or nil)
	-- La patte droite, vide, se voit quand il court ou qu'il a peur ; la gauche tient toujours la lampe.
	local b = math.sin(temps)
	coup = math.min(coup + dt / (r == "proprio" and CONFIG.ElanFrappe + 0.29 or 0.45), 1)
	local frappe = math.sin(math.min(coup * 1.6, 1) * math.pi)
	local effort = porte and math.sin(temps * 0.5) * 0.06 or 0
	poingGauche(porte and tenue * CFrame.new(-1.35, -1.35 + effort, -2.2) * CFrame.Angles(math.rad(24), math.rad(-14), 0) or court and not eclaire and tenue * CFrame.new(-1.15, -1.15 + b * 0.3, -1.9 - b * 0.55) * CFrame.Angles(math.rad(b * 18), math.rad(-12), 0) or nil)
	poingDroit(porte and tenue * CFrame.new(1.35, -1.35 - effort, -2.2) * CFrame.Angles(math.rad(24), math.rad(14), 0) or effroi > 0.35 and not court and not cache and not jet and tenue * CFrame.new(0.62, -1.02, -1.75) * CFrame.Angles(math.rad(38), math.rad(38), 0) or court and not jet and tenue * CFrame.new(1.15, -1.15 - b * 0.3, -1.9 + b * 0.55) * CFrame.Angles(math.rad(-b * 18), math.rad(12), 0) or nil)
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
	arme(not avecPoele and pose or nil)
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
		local pas = dedans and v > 2 and math.min(v / 16, 1.4) * (1 + (porte and 1.3 or 0.6 * (sens.charge or 0))) or 0 -- plus le sac est lourd, plus on tangue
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
		if (choc > 0.001 or panique.force > 0.01 or effroi > 0) and dedans and camera.CameraType == Enum.CameraType.Custom then
			panique.ecart = CFrame.Angles(math.rad(p.X * 1.3), math.rad(p.Y * 1.7), math.rad(p.Z * 3 + math.noise(h, 3) * choc * 5 + (UI.secousses and tremble * 0.35 or 0)))
			camera.CFrame = cf * panique.ecart
		end
		humanoide.CameraOffset = Vector3.new(math.sin(temps * 0.5) * 0.1 * pas, math.abs(math.cos(temps * 0.5)) * 0.16 * pas + sens.bas + (dedans and sens.leve or 0) + (dedans and math.sin(os.clock() * 1.9) * 0.03 or 0), 0) + bruitCam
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
	camera.FieldOfView -= battement * 0.9
	local champ = not dedans and 70 or sprinte and 88 or r == "proprio" and os.clock() < finCharge and UI.secousses and 98 or r == "proprio" and 78 or 77
	champ += dedans and UI.champ or 0
	camera.FieldOfView += (champ - camera.FieldOfView) * math.min(dt * 7, 1)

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
local function demarche(c, cerf, t, discret)
	local v = c.v or 0
	local pas, course = math.clamp(v / 9, 0, 1), math.clamp((v - 15) / 6, 0, 1)
	local s, k = math.sin(c.phase or 0), math.cos(c.phase or 0)
	local souffle = respirer(t * (cerf and 0.21 or 0.33))
	local amplitude = (cerf and 27 or 34 + course * 12) * pas
	local plie = discret and 24 or cerf and 7 or 10 -- pattes de bête, jamais tout à fait tendues
	local penche = cerf and 11 + course * 5 or discret and 24 or 7 + course * 9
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
		else -- pattes ramenées devant lui, prêtes à chiper
			local frisson = peur > 0.05 and math.noise(t * 17, sens * 3) * 9 * peur or 0
			p[nom .. "Shoulder"] = A(20 + bras + souffle * 2 + peur * 30 * (1 - course) + frisson, 0, 9 * sens)
			p[nom .. "Elbow"] = A(58 + course * 22 - bras * 0.4 + peur * 30 * (1 - course) - frisson + (pas < 0.1 and math.sin(t * 5 + sens) * 5 or 0))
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
	if c.genre and not discret then -- à pas de loup, tout le monde se ressemble : on doit pouvoir lire qui se cache
		DANSES.allures[c.genre](p, c, s, k, pas, t)
	end
	if not cerf and c.joueur and c.joueur:GetAttribute("Porte") then -- le gros lot à bout de bras, le dos en arrière
		local peine = math.sin(t * 9) * 2
		p.Waist, p.Neck = A(9, 0, k * 4 * pas), A(-5, guette * 0.4)
		for nom, sens in { Left = 1, Right = -1 } do
			p[nom .. "Shoulder"], p[nom .. "Elbow"] = A(62 + peine * sens, 0, 10 * sens), A(20 - peine)
		end
	end
	local vraie = CONFIG.Pas[c.genre or "raton"] and c.articulations.Root and c.articulations.LeftAnkle and CONFIG.marcher(p, c, v, t, UI.auSol(c), discret and 0.55 or cerf and CONFIG.guetter(p, c, t) or math.clamp(peur * 0.3 + (c.recu or 0), 0, 1)) -- les démarches achetées gardent leurs angles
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
local function coupDeBras(t) -- le raton lance ; les chasseurs : UI.coup
	local a = t < 0.1 and t / 0.1 or t < 0.18 and 1 - (t - 0.1) / 0.08 * 1.6 or -0.6 * (1 - (t - 0.18) / 0.27)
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
		local controleur = double:FindFirstChildOfClass("AnimationController")
		local animateur = controleur and controleur:FindFirstChildOfClass("Animator")
		if not animateur then
			return
		end
		local cerf = double:GetAttribute("Role") == "proprio"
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
		if hanche and genou and cheville then
			l1, l2 = (hanche.Attachment1.Position - genou.Attachment0.Position).Magnitude, (genou.Attachment1.Position - cheville.Attachment0.Position).Magnitude
		end
		if j == joueur and double:GetAttribute("Sculpte") and MAINS.ganter then
			MAINS.ganter(double)
		end
		corpsAnimes[double] = { corps = double, genre = achetee and achetee.allure or cerf and (double:GetAttribute("Chasseur") or "cerf") or nil, articulations = articulations, pistes = pistes, joueur = j, racine = racineJ, cerf = cerf, l1 = l1, l2 = l2, sabots = cerf and not double:GetAttribute("Chasseur") and double:GetAttribute("Sculpte") ~= nil, phase = math.random() * 6, decale = math.random() * 9, geste = j and j:GetAttribute("Geste"), depart = j and j:GetAttribute("EmoteDepart"), animateur = animateur }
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
				poser(c, demarche(c, c.cerf, maintenant + c.decale, c.joueur and c.joueur:GetAttribute("Allure") == "discret"))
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
			local fin = c.cerf and CONFIG.ElanFrappe + 0.55 or 0.45
			if coupDepuis < fin then
				poser(c, c.cerf and UI.coup(coupDepuis, c.genre, CONFIG.ElanFrappe) or coupDeBras(coupDepuis), math.min(coupDepuis / 0.05, (fin - coupDepuis) / (c.cerf and 0.25 or 0.12), 1))
			end
			if c.joueur then
				local geste, t, force = gesteDe(c.joueur)
				if geste then
					local p = geste[2](t, c)
					if (c.genre == "creature" or c.sabots) and p.Root and p.LeftHip and geste ~= POSES.mur then
						UI.ancrer(p, c, 2)
					elseif p.Root and p.LeftHip and geste[1] < math.huge then
						p.Root += Vector3.yAxis * (2.29 - c.l1 - c.l2) * (1 - p.LeftHip.UpVector.Y) -- `plier` compte sur des jambes de 2,29 ; celles des sculptures sont plus longues
					end
					poser(c, p, force)
				end
			end
			if (c.leve or 0) > 0.01 and c.articulations.Root then -- jamais les pattes dans le plancher
				c.articulations.Root.Transform += Vector3.yAxis * c.leve
			end
		end
	end)
	-- Un pied touche le sol. Le cerf : un pas lourd, étouffé s'il y a un mur entre nous, et le plancher tremble quand il est tout près. Le raton qui court : un peu de poussière.
	local filtrePas = RaycastParams.new()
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
			for _, b in game:GetService("CollectionService"):GetTagged("CerfBot") do -- le cerf joué par l'ordinateur porte ses attributs sur son corps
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
			if not double:IsDescendantOf(workspace) then
				corpsAnimes[double] = nil
				for _, reste in { c.pleurs or false, c.eclats and c.eclats.dossier or false, c.decor and c.decor.dossier or false, c.trace and c.trace.dossier or false, c.bete and c.bete.modele or false } do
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
				DANSES.semer(double, c, os.clock())
				DANSES.apprivoiser(double, c, os.clock(), dt)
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
				c.geste, c.coup = geste, os.clock()
				if c.cerf and sens.froler then
					sens.froler(c)
				end
			end
		end
	end)
end

---------------------------------------------------------------- Tableaux de la maison

-- Portraits de la maison : un vrai personnage du jeu, éclairé comme une vieille toile. { modèle, visée depuis la tête, distance }
local PORTRAITS = {
	chasseur = { "chasseur", Vector3.new(0, 0.1, 0), 6.4 }, raton1 = { "raton1", Vector3.new(0, -0.5, 0), 5.2 }, raton2 = { "raton2", Vector3.new(0, -0.5, 0), 5.2 },
	raton3 = { "raton3", Vector3.new(0, -0.5, 0), 5 }, raton5 = { "raton5", Vector3.new(0, -0.6, 0), 5.4 },
	RatonEmpaille = { "RatonEmpaille", Vector3.zero, 6.5, 0.9 }, Trophee = { "Trophee", Vector3.zero, 8.5, 0.35 },
	recherche = { "raton2", Vector3.new(0, 0.05, 0), 5.4, 0, true },
}
local galerie = ReplicatedStorage:WaitForChild("PortraitsPasChezMoi", 20)
local suivis = {} -- [vue] = { modèle, mur, angle de base }
local function peindre(hote, nom)
	local hante = nom:sub(-1) == "!" -- le portrait s'est rapproché pendant qu'on avait le dos tourné
	local toile = UI.TOILES[nom]
	local numero = CONFIG.Tableaux[CONFIG.Toiles[hante and nom:sub(1, -2) or nom] or ""] or 0
	if numero > 0 then -- une vraie peinture ; hantée, elle s'est rapprochée et a viré au rouge
		hote.ClipsDescendants = true
		cadre(hote, { Classe = "ImageLabel", Size = UDim2.fromScale(hante and 1.35 or 1, hante and 1.35 or 1), AnchorPoint = Vector2.new(0.5, 0.42), Position = UDim2.fromScale(0.5, 0.42), BackgroundColor3 = rgb(26, 19, 16), Image = `rbxthumb://type=Asset&id={numero}&w=420&h=420`, ImageColor3 = hante and rgb(255, 120, 100) or BLANC })
		return
	end
	local d = PORTRAITS[hante and nom:sub(1, -2) or nom] or {}
	local source = galerie and galerie:FindFirstChild(d[1] or "chasseur")
	if not source then
		return
	end
	-- Un ViewportFrame reste noir sur un mur du monde : l'interface passe chez le joueur, collée au même mur.
	local gui = hote:FindFirstAncestorWhichIsA("SurfaceGui")
	local mur = gui.Adornee or gui.Parent
	gui.Adornee, gui.ResetOnSpawn, gui.Parent = mur, false, ecran
	local affiche = d[5]
	local vue = cadre(hote, { Classe = "ViewportFrame", Size = affiche and UDim2.fromScale(0.84, 0.6) or UDim2.fromScale(1, 1), Position = affiche and UDim2.fromScale(0.08, 0.19) or UDim2.new(), BackgroundColor3 = affiche and rgb(150, 128, 92) or rgb(26, 19, 16), Ambient = hante and rgb(60, 10, 8) or affiche and rgb(150, 140, 120) or rgb(150, 128, 108), LightColor = hante and rgb(255, 60, 40) or rgb(255, 214, 160), LightDirection = hante and Vector3.new(0, 1, 0.6) or Vector3.new(0.8, -0.7, 0.9), ImageColor3 = affiche and rgb(196, 170, 126) or rgb(236, 214, 178) })
	local monde = Instance.new("WorldModel")
	monde.Parent = vue
	if toile then
		UI.peindre(vue, monde, toile)
	else
		local m = source:Clone()
		m:PivotTo(CFrame.Angles(0, d[4] or 0, 0))
		m.Parent = monde
		local tete = m:FindFirstChild("Head")
		local vise = (tete and tete.Position or m:GetBoundingBox().Position) + d[2] + Vector3.new(0, hante and 0.55 or 0, 0)
		local cam = Instance.new("Camera")
		cam.FieldOfView = 40
		cam.CFrame = CFrame.lookAt(vise + Vector3.new(0, 0, -d[3] * (hante and 0.75 or 1)), vise)
		cam.Parent = vue
		vue.CurrentCamera = cam
		suivis[vue] = { m, mur, m:GetPivot(), gui }
	end
	if affiche then
		hote.BackgroundTransparency, hote.BackgroundColor3 = 0, rgb(168, 146, 106)
		for _, mot in { { "RECHERCHÉ", 0.03 }, { "MORT OU EMPAILLÉ", 0.83 } } do
			cadre(hote, { Classe = "TextLabel", BackgroundTransparency = 1, Size = UDim2.fromScale(0.9, 0.13), Position = UDim2.fromScale(0.05, mot[2]), FontFace = POLICE, Text = mot[1], TextScaled = true, TextColor3 = rgb(44, 26, 20) })
		end
	end
	for _, angle in { 90, 0 } do -- vernis noirci sur les bords
		local ombre = cadre(hote, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = NUIT, ZIndex = 3 })
		local fondu = Instance.new("UIGradient")
		fondu.Rotation = angle
		fondu.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(0.25, 0.95), NumberSequenceKeypoint.new(0.75, 0.95), NumberSequenceKeypoint.new(1, 0.15) })
		fondu.Parent = ombre
	end
end
local function dessiner(hote, nom)
	if PORTRAITS[nom:gsub("!", "")] or UI.TOILES[nom] then
		hote:ClearAllChildren()
		peindre(hote, nom)
	else
		UI.dessiner(hote, nom)
	end
end
local icone = UI.icone
-- Le serveur marque les toiles de la maison (étiquette et attribut « Icone ») : on les peint ici, et on repeint quand l'attribut change.
do
	local CollectionService = game:GetService("CollectionService")
	local function suivre(d)
		if d:GetAttribute("Icone") ~= nil then
			dessiner(d, d:GetAttribute("Icone"))
			d:GetAttributeChangedSignal("Icone"):Connect(function()
				dessiner(d, d:GetAttribute("Icone"))
			end)
		end
	end
	CollectionService:GetInstanceAddedSignal("Icone"):Connect(suivre)
	for _, d in CollectionService:GetTagged("Icone") do
		task.spawn(suivre, d)
	end
end

-- Les portraits tournent la tête vers celui qui passe ; les plus vieux se rapprochent quand on leur tourne le dos.
task.spawn(function()
	while true do
		task.wait(0.1)
		local ici = enPartie() and camera.CFrame
		for vue, d in suivis do
			if not vue.Parent then
				suivis[vue] = nil
			elseif not d[2]:IsDescendantOf(workspace) then -- maison démolie
				suivis[vue] = nil
				d[4]:Destroy()
			elseif ici and (d[2].Position - ici.Position).Magnitude < 9 then -- les plus proches seulement : chaque portrait qui bouge est redessiné
				local normale = Vector3.FromNormalId(d[4].Face)
				local vers = (ici.Position - d[2].Position).Unit
				if vers:Dot(normale) > 0.05 then
					local angle = math.clamp(vers:Dot(normale:Cross(Vector3.yAxis)), -0.75, 0.75)
					if math.abs(angle - (d[5] or 0)) > 0.03 then
						d[5] = (d[5] or 0) + (angle - (d[5] or 0)) * 0.25
						d[1]:PivotTo(d[3] * CFrame.Angles(0, d[5], 0))
					end
				end
			end
		end
		for _, t in ici and game:GetService("CollectionService"):GetTagged("Icone") or {} do
			local gui = t:GetAttribute("Hante") and t:FindFirstAncestorWhichIsA("SurfaceGui")
			local mur = gui and gui.Adornee
			if mur then
				local d = mur.Position - ici.Position
				if d.Magnitude < 16 and d.Unit:Dot(ici.LookVector) < -0.2 then
					t:SetAttribute("Hante", nil) -- une seule fois
					t:SetAttribute("Icone", t:GetAttribute("Icone") .. "!")
				end
			end
		end
	end
end)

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
local discret = creerAction("Discret", { K.LeftControl, K.C, K.ButtonB }, "discret", 2, 189, "intrus")
local frapper = creerAction("Frapper", { K.MouseLeftButton, K.ButtonR2 }, "poing", 1, 135, nil)
local lampe = creerAction("Lampe", { K.F, K.DPadUp }, "lampe", 1, 87, nil)
local danser = creerAction("Danser", { K.B, K.DPadDown }, "danse", 2, 85, nil)
-- Capacités : cinq pour le cerf (1 à 5), aucune pour le raton. Le HUD lit les mêmes touches.
local PLACES_CERF = { { 2, 189 }, { 1, 183 }, { 2, 163 }, { 2, 137 }, { 2, 111 } } -- la charge près du pouce
for n, d in CONFIG.CapacitesCerf do
	local a = creerAction("Cerf" .. n, { d.touche, d.bouton }, d.id, PLACES_CERF[n][1], PLACES_CERF[n][2], "proprio")
	a.Pressed:Connect(function()
		if role() == "proprio" and enPartie() then
			action:FireServer("capacite", n)
		end
	end)
end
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
		if t[1].Name == "Danser" then -- on ne danse pas dans l'urgence : petit, en haut, à gauche du plan
			t[1].Position, t[1].Size = role() == "proprio" and enPartie() and UDim2.fromOffset(250, 40) or UDim2.new(1, -150, 0, 40), UDim2.fromOffset(56, 56) -- à droite, le chasseur lit les noms des ratons
		end
	end
	for _, t in tactiles do
		t[1].Visible = tactile and (enPartie() and (t[2] == nil or t[2] == role()) and not (role() == "intrus" and (t[1].Name == "Danser" or t[1].Name == "Frapper" and not joueur:GetAttribute("Projectile"))) or t[1].Name == "Danser" and not enPartie()) -- la roue des emotes, à la décharge aussi
	end
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(majTactile)
joueur:GetAttributeChangedSignal("Projectile"):Connect(majTactile) -- le bouton « lancer » n'existe que les pattes pleines
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(majTactile)

-- « Basculer » (UI.bascule, d'office au doigt) : un appui lance la course ou la marche discrète, un autre l'arrête. À l'arrêt depuis un instant, la course retombe.
local tenue, envoyee
local function majAllure()
	local a = UI.bascule and tenue or not UI.bascule and (courir:GetState() and "sprint" or discret:GetState() and "discret") or "marche"
	envoyee = a
	action:FireServer("allure", a)
	for b, quoi in { Courir = "sprint", Discret = "discret" } do -- le bouton tactile reste allumé tant que ça dure
		local bouton = jeu:FindFirstChild(b)
		if bouton then
			bouton.BackgroundColor3 = a == quoi and JAUNE or UI.H.CHARBON
		end
	end
end
task.spawn(function()
	local immobile = 0
	while true do
		task.wait(0.2)
		local humain = tenue and joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
		immobile = humain and humain.MoveDirection.Magnitude < 0.1 and immobile + 1 or 0
		if tenue and (not enPartie() or tenue == "sprint" and (immobile >= 3 or (joueur:GetAttribute("Endurance") or 100) <= 0)) then
			tenue = nil
			majAllure()
		end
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
	local filtre, pret = RaycastParams.new(), 0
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
		if humain and humain.FloorMaterial == Enum.Material.Air and t - auSol < 0.13 and t - saute > 0.5 and humain:GetState() == Enum.HumanoidStateType.Freefall and not joueur:GetAttribute("Cache") and not joueur:GetAttribute("Porte") then
			saute = t
			humain:ChangeState(Enum.HumanoidStateType.Jumping)
		elseif humain and humain.FloorMaterial ~= Enum.Material.Air then
			saute = t
		end
	end)
	UserInputService.JumpRequest:Connect(function()
		local perso = joueur.Character
		local h, humain = perso and perso:FindFirstChild("HumanoidRootPart"), perso and perso:FindFirstChildOfClass("Humanoid")
		if not (h and humain) or h.Anchored or os.clock() < pret or not enPartie() or joueur:GetAttribute("Statut") ~= "actif" or joueur:GetAttribute("Cache") or joueur:GetAttribute("Porte")
			or humain.FloorMaterial ~= Enum.Material.Air or h.AssemblyLinearVelocity.Y > 14 then -- un saut normal d'abord
			return
		end
		filtre.FilterDescendantsInstances = { perso }
		local sens = (humain.MoveDirection.Magnitude > 0.1 and humain.MoveDirection or h.CFrame.LookVector) * Vector3.new(1, 0, 1)
		local pied = humain.RigType == Enum.HumanoidRigType.R15 and humain.HipHeight + h.Size.Y / 2 or 3
		local monte = sens.Magnitude > 0.1 and DANSES.rebord(h, pied, sens.Unit, joueur:GetAttribute("Griffes") or 0)
		if monte then
			pret = os.clock() + CONFIG.Grimpe.repit
			h.AssemblyLinearVelocity = sens.Unit * 8 + Vector3.new(0, math.sqrt(2 * workspace.Gravity * (monte + 0.8)), 0)
			son(SONS.craquement, 0.3)
		end
	end)
end
courir.Pressed:Connect(sortirCachette)
for a, quoi in { [courir] = "sprint", [discret] = "discret" } do
	a.StateChanged:Connect(function()
		if role() ~= "intrus" then
			return
		elseif UI.bascule then
			if not a:GetState() then
				return
			end
			tenue = tenue ~= quoi and quoi or nil
		end
		majAllure()
	end)
end
local prochainCoup = 0
frapper.Pressed:Connect(function()
	if not role() or not enPartie() or os.clock() < prochainCoup or role() == "intrus" and not joueur:GetAttribute("Projectile") then
		return
	end
	prochainCoup = os.clock() + 0.9
	coup = 0
	action:FireServer("frapper", camera.CFrame.LookVector)
end)
lampe.Pressed:Connect(function()
	if enPartie() then
		son(SONS.clic, 0.4)
		action:FireServer("torche", joueur:GetAttribute("TorcheEteinte") == true)
	end
end)

-- Emote équipée (ou la danse offerte) : tout le monde la voit.
-- Un appui bref rejoue la dernière ; maintenue (ou touchée du doigt, ou à la manette), elle ouvre la roue, dessinée par Menu.
do
	local appui
	danser.Pressed:Connect(function()
		if enPartie() and role() == "intrus" then
			return
		end
		if UI.roueOuverte then
			UI.roue(false)
			return
		end
		appui = os.clock()
		local a = appui
		if UserInputService.PreferredInput ~= Enum.PreferredInput.KeyboardAndMouse and UI.roue then
			appui = nil
			UI.roue(true)
			return
		end
		task.delay(0.22, function()
			if appui == a and UI.roue then
				UI.roue(true)
			end
		end)
	end)
	danser.Released:Connect(function()
		if appui and os.clock() - appui < 0.22 then
			action:FireServer("emote", UI.derniereEmote)
		elseif appui and UI.roueOuverte then
			UI.roue(false, true) -- relâchée sur un choix : c'est parti
		end
		appui = nil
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
	local gros = invite.Parent and invite.Parent:GetAttribute("Gros")
	local function libelle()
		return gros and joueur:GetAttribute("Porte") and "Poser" or invite.ActionText
	end
	local nom = texte(rond, libelle(), UDim2.fromOffset(0, 30), nil, 20)
	nom.TextScaled, nom.TextSize, nom.AutomaticSize, nom.LayoutOrder = false, 20, Enum.AutomaticSize.X, 1
	local barre = cadre(g, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, tactile and 66 or 52), Size = UDim2.fromOffset(0, 7), BackgroundColor3 = JAUNE })
	arrondir(barre, 4, 0)
	g.Parent = ecran

	local liens = {
		invite:GetPropertyChangedSignal("ActionText"):Connect(function()
			nom.Text = libelle()
		end),
		joueur:GetAttributeChangedSignal("Porte"):Connect(function()
			nom.Text = libelle()
			if gros and joueur:GetAttribute("Porte") and not tactile then
				task.wait(3)
				g.Enabled = not joueur:GetAttribute("Porte") -- on a compris : le centre redevient libre, la touche marche toujours
			else
				g.Enabled = true
			end
		end),
		invite.PromptButtonHoldBegan:Connect(function()
			animer(barre, invite.HoldDuration, { Size = UDim2.fromOffset(120, 7) }, Enum.EasingStyle.Linear)
		end),
		invite.PromptButtonHoldEnded:Connect(function()
			animer(barre, 0.1, { Size = UDim2.fromOffset(0, 5) })
		end),
		invite.Triggered:Connect(function()
			if invite.Parent and invite.Parent:HasTag("Butin") and not gros and sens.saisir then
				sens.saisir(invite.Parent)
			end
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

local barreVue = cadre(jeu, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(420, 54), BackgroundTransparency = 1, Visible = false })
local cible, nomCible = nil, nil
local function candidats()
	local l = {}
	for _, j in Players:GetPlayers() do
		if j ~= joueur and j:GetAttribute("EnPartie") == true and j.Character then
			table.insert(l, j)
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
	nomCible.Text = j and j.DisplayName or "Regarder la partie"
end
local function tourner(sens)
	local l = candidats()
	if #l > 0 then
		regarder(l[((table.find(l, cible) or (sens > 0 and 0 or 1)) - 1 + sens) % #l + 1])
	end
end
bouton(barreVue, "", SANG, UDim2.fromOffset(54, 54), nil, function()
	tourner(-1)
end, "gauche")
local _, etiquetteVue = bouton(barreVue, " ", CUIR, UDim2.fromOffset(280, 54), UDim2.fromOffset(70, 0), function()
	if cible then
		regarder(nil) -- un clic sur le nom : retour à la place
	else
		tourner(1)
	end
end, "oeil")
nomCible = etiquetteVue
bouton(barreVue, "", SANG, UDim2.fromOffset(54, 54), UDim2.fromOffset(366, 0), function()
	tourner(1)
end, "droite")
for a, sens in { [vuePrecedente] = -1, [vueSuivante] = 1 } do
	a.Pressed:Connect(function()
		if barreVue.Visible then
			tourner(sens)
		end
	end)
end
UI.fantome(barreVue, action)
regarder(nil)
task.spawn(function()
	while true do
		barreVue.Visible = not enPartie() and #candidats() > 0
		if cible and (not cible.Parent or cible:GetAttribute("EnPartie") ~= true) then
			regarder(barreVue.Visible and candidats()[1] or nil)
		end
		task.wait(0.5)
	end
end)

---------------------------------------------------------------- Grands moments : annonce du rôle, capture, alarme, bilan

local scene = ecranGui("Scene", 20, true)
local voile = cadre(scene, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 1 })
local annonce = cadre(voile, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.48), Size = UDim2.fromScale(0.8, 0.4), BackgroundTransparency = 1 })
local intro = texte(annonce, "", UDim2.fromScale(1, 0.16), nil, 44)
local grand = texte(annonce, "", UDim2.fromScale(1, 0.5), UDim2.fromScale(0, 0.18), 120, JAUNE)
local but = texte(annonce, "", UDim2.fromScale(1, 0.14), UDim2.fromScale(0, 0.74), 34)
local function flash(couleur, depart, duree)
	depart = UI.secousses and depart or math.max(depart, 0.8)
	voile.BackgroundColor3 = couleur
	voile.BackgroundTransparency = depart
	animer(voile, duree, { BackgroundTransparency = 1 })
end

local bilan = cadre(scene, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1000, 600), BackgroundTransparency = 1, Visible = false })
adapterA(bilan)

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
		-- shortcut: position lue sur le personnage ; si le placard n'est pas encore atteint à cause du réseau, ses portes restent visibles
		task.wait(0.15)
		camera.CFrame = CFrame.lookAlong(camera.CFrame.Position, h.CFrame.LookVector)
		local filtrage = OverlapParams.new()
		filtrage.FilterDescendantsInstances = { joueur.Character }
		for _, p in fente and {} or workspace:GetPartBoundsInBox(CFrame.new(h.Position), Vector3.new(4.2, 9, 5), filtrage) do
			if p.Name == "Paravent" or p.Size.X < 3.6 and p.Size.Y < 8.8 and p.Name ~= "Mur" and p.Name ~= "Trou" then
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
	for _, q in { { 0, 0.02 }, { 0.05, 0.2 }, { 0.12, 0.54 }, { 0.22, 0.86 }, { 0.34, 1 }, { 0.66, 1 }, { 0.78, 0.86 }, { 0.88, 0.54 }, { 0.95, 0.2 }, { 1, 0.02 } } do
		table.insert(t, NumberSequenceKeypoint.new(q[1], q[2]))
	end
	fondu.Transparency = NumberSequence.new(t)
	fondu.Parent = cadre(vignette, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), ZIndex = -1 })
end

-- Petit viseur au centre : plus facile de viser une poignée ou le propriétaire.
local viseur = cadre(scene, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4, 4), BackgroundColor3 = OS, Visible = false, ZIndex = 0 })
arrondir(viseur, 3, 1.5)

local EFFETS = {}
function EFFETS.sonne(duree)
	secousse, finCharge = 1, 0
	son(SONS.choc, 0.8)
	flash(NUIT, 0.05, duree)
	local flou = Instance.new("BlurEffect")
	flou.Size = 34
	flou.Parent = Lighting
	animer(flou, duree, { Size = 0 })
	Debris:AddItem(flou, duree + 0.1)
end
-- Dernier survivant : le propriétaire et les objets restent visibles à travers les murs.
function EFFETS.dernier(proprio, maison)
	secousse = 0.8
	son(SONS.choc, 0.8)
	local function surligner(cible, couleur)
		local h = Instance.new("Highlight")
		h.Name = "Dernier"
		h.FillColor, h.FillTransparency = couleur, 0.35
		h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		h.Adornee = cible
		h.Parent = scene
	end
	if proprio then
		surligner(proprio, ROUGE)
	end
	for _, o in maison:GetChildren() do
		if o.Name == "Butin" then
			surligner(o, JAUNE)
		end
	end
	voile.BackgroundColor3 = ROUILLE
	voile.BackgroundTransparency = 0.25
	intro.Text, grand.Text, but.Text = "Il ne reste que toi…", "DERNIER SURVIVANT", "Tu le vois à travers les murs. Bonne chance."
	for _, t in { intro, grand, but } do
		t.TextTransparency = 0
		t.UIStroke.Transparency = 0
	end
	task.wait(1.4)
	animer(voile, 0.8, { BackgroundTransparency = 1 })
	for _, t in { intro, grand, but } do
		animer(t, 1, { TextTransparency = 1 })
		animer(t.UIStroke, 1, { Transparency = 1 })
	end
end
-- Passage dans un trou de raton : un clin d'œil noir, la caméra racle le mur.
function EFFETS.faufile()
	flash(Color3.new(), 0, 0.45)
	secousse = 0.5
end
-- Un film : menus cachés, bandes noires de cinéma. Rend de quoi tourner un plan (positions par rapport à `o`), de quoi savoir s'il dure encore, et les bandes.
local film = 0
local function ouvrirFilm(o)
	film += 1
	local ceFilm, bandes = film, {}
	joueur:SetAttribute("Film", true)
	camera.CameraType = Enum.CameraType.Scriptable
	for k, y in { 0, 1 } do
		bandes[k] = cadre(scene, { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(), ZIndex = 3 })
		animer(bandes[k], 0.7, { Size = UDim2.fromScale(1, 0.11) })
	end
	voile.BackgroundColor3, voile.BackgroundTransparency = Color3.new(), 0
	animer(voile, 0.8, { BackgroundTransparency = 1 })
	return function(t, de, vers, de2, vers2, sens)
		if film ~= ceFilm then
			return
		end
		camera.CFrame = CFrame.lookAt(o + de, o + vers)
		animer(camera, t, { CFrame = CFrame.lookAt(o + de2, o + vers2) }, Enum.EasingStyle.Sine, sens)
		task.wait(t)
	end, function()
		return film == ceFilm
	end, bandes
end
-- Le film de fin. `cerf` : son corps, quand les ratons gagnent ; on part de ses larmes, on recule, et on découvre la fête. Sinon, le salon du chasseur.
function EFFETS.fete(o, titre, noms, duree, cerf)
	if not o then
		film += 1
		joueur:SetAttribute("Film", nil)
		camera.CameraType = Enum.CameraType.Custom
		return
	end
	local plan, encore, bandes = ouvrirFilm(o)
	local v = Vector3.new
	sens.gagne = nil
	UI.deFace(encore)
	UI.passer(encore, action)
	UI.air(cerf and "raton" or "chasseur", function() -- les gagnants la gardent jusqu'au bout du bilan
		if joueur:GetAttribute("Film") or sens.gagne and bilan.Visible then
			return true
		end
		if sens.gagne ~= nil then
			return false
		end
		return nil -- le bilan arrive
	end)
	if cerf then
		UI.larmes(piece, o + v(0, 0.45, -6.5), cerf, encore)
		UI.pluie(piece, o, encore)
		if cerf:HasTag("Statue") then -- le cerf bot : ce n'est qu'un corps, il lui faut son geste
			JEUX[cerf] = POSES.pleure[2]
		end
		local t = duree / 12
		local tete = cerf:FindFirstChild("Head", true)
		local h = tete and math.clamp(tete.Position.Y - o.Y, 5, 8) or 6.5 -- chaque chasseur a sa taille
		plan(1.7 * t, v(1.4, h + 0.3, -1.8), v(0, h - 0.2, -6.4), v(0.8, h, -2.4), v(0, h - 0.2, -6.4)) -- il hurle, les barreaux dans les poings
		plan(3.1 * t, v(0.8, 4.6, -1.6), v(0, 4, -6.4), v(0.75, 5.8, 13.5), v(0, 5, -3), Enum.EasingDirection.InOut) -- ses genoux lâchent ; on recule entre deux barreaux : tout le monde danse
		plan(2.3 * t, v(-10, 2.4, 8), v(-5, 3.8, 1), v(9, 3.2, 8), v(4.6, 4, 1)) -- travelling au ras de la piste
		plan(1.8 * t, v(4.4, 6.2, -9.4), v(-1.6, 3.6, 2), v(3, 6.8, -9.9), v(-0.6, 3.8, 2)) -- par-dessus son épaule : ce qu'il voit, lui
	else
		local t = duree / 9
		plan(2.6 * t, v(-12, 1.6, 8), v(0, 6, -12), v(-2.4, 3.8, -3.4), v(0, 6.2, -9.6)) -- au ras du sol, puis droit sur sa gueule ouverte
		plan(2.4 * t, v(-11, 4, -1), v(-8, 4.4, -9), v(10, 4.4, -1), v(8, 4.4, -9)) -- travelling sur les visages
		plan(1.6 * t, v(17, 3.4, 5), v(19, 4.6, -9), v(18.4, 4.6, 0), v(19, 4.8, -9)) -- les perdants derrière les barreaux
	end
	grand.Text, intro.Text, but.Text = titre, "", noms
	for _, x in { grand, but } do
		x.TextTransparency, x.UIStroke.Transparency = 0, 0
	end
	if cerf then
		plan(duree / 12 * 1.9, v(-2, 9.5, 18), v(0, 5, -3), v(0, 6.6, 14), v(0, 5, -3))
	else
		plan(duree / 9 * 1.4, v(3, 9, 15), v(2, 5, -9), v(2, 6.5, 9), v(2, 6, -9))
	end
	if encore() then -- clic : photo souvenir, image figée en sépia
		son(SONS.clic, 1)
		flash(BLANC, 0, 0.5)
		animer(filtre, 0.2, { TintColor = rgb(255, 226, 180), Contrast = 0.15, Saturation = -0.45 })
		task.wait(duree / 12)
	end
	for _, x in { grand, but } do
		animer(x, 0.4, { TextTransparency = 1 })
		animer(x.UIStroke, 0.4, { Transparency = 1 })
	end
	animer(filtre, 0.5, { TintColor = BLANC, Contrast = 0, Saturation = 0 })
	for _, b in bandes do
		b:Destroy()
	end
end
-- Où est une camionnette après `s` studs : elle rejoint l'axe de la route, monte vers la crête et bascule derrière.
local ROUTE = CONFIG.Route
local function surRoute(depart, s)
	local a, b = depart.Position, Vector3.new(0, 0, ROUTE.axe)
	local l = (b - a).Magnitude * 1.03
	local function point(d)
		local p = Vector3.new(0, 0, ROUTE.axe + l - d)
		if d < l then
			local u = d / l
			local w = 1 - u
			p = a * w ^ 3 + (a + depart.LookVector * l / 3) * (3 * w * w * u) + (b + Vector3.new(0, 0, l / 3)) * (3 * w * u * u) + b * u ^ 3
		end
		local montee = math.clamp((ROUTE.plat - p.Z) / (ROUTE.plat - ROUTE.crete), 0, 1) * ROUTE.haut
		return Vector3.new(p.X, montee - math.max(ROUTE.crete - p.Z, 0) * 0.5, p.Z)
	end
	local ici = point(s)
	return CFrame.lookAt(ici, point(s + 1))
end
-- Les cahots de la route : une bosse toutes les 0,9 s, vite amortie (0 à 0,53). Tout ce qui est dans la camionnette saute avec.
local function cahot(t)
	local u = t % 0.9
	return math.exp(-u * 6) * math.abs(math.sin(u * 13))
end
-- La camionnette à `s` studs de sa place. `t` : secondes depuis le démarrage ; `elan` (0 à 1) : force des cahots. Elle se cabre en partant, puis danse sur ses ressorts.
local function rouler(van, chez, s, t, elan)
	elan = elan or math.clamp(t, 0, 1)
	local bosse = cahot(os.clock()) * elan
	local cadre = surRoute(chez, s) * CFrame.new(0, bosse * 0.4, 0) * CFrame.Angles(math.exp(-((t - 0.45) / 0.3) ^ 2) * math.min(t * 4, 1) * 0.09 - bosse * 0.03, 0, math.sin(os.clock() * 3.1) * 0.02 * elan)
	van:PivotTo(cadre)
	return cadre
end
local function volant(t) -- le chauffeur : deux pattes sur le volant, un œil dans le rétroviseur
	local tourne = math.sin(t * 3.1) * 14 + math.sin(t * 7.3) * 5
	return { Waist = A(-6, tourne * 0.4), Neck = A(4, math.sin(t * 1.3) > 0.55 and 48 or -tourne * 0.5), LeftShoulder = A(66 + tourne, 0, 8), RightShoulder = A(66 - tourne, 0, -8), LeftElbow = A(24), RightElbow = A(24) }
end
-- Prépare un départ. `chez` est retenu au premier : au suivant, la camionnette peut être encore sur la route. `tour` arrête le départ d'avant.
local courses = setmetatable({}, { __mode = "k" })
local function atteler(van)
	local c = courses[van] or { chez = van:GetPivot(), tour = 0, solides = {} }
	courses[van] = c
	c.tour += 1
	for _, p in van:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			p.CanCollide = false -- elle ne pousse personne en revenant
			table.insert(c.solides, p)
		end
	end
	local chauffeur = van:FindFirstChild("Corps")
	if chauffeur then
		JEUX[chauffeur] = volant
	end
	local caisse = van:FindFirstChildWhichIsA("BasePart")
	local function bruit(id, volume, vitesse)
		local s = Instance.new("Sound")
		s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMaxDistance, s.SoundGroup = "rbxassetid://" .. id, volume, vitesse or 1, 260, UI.effets
		s.Parent = caisse
		s:Play()
		return s
	end
	return c, bruit, chauffeur
end

-- La fuite : le film de la dernière livraison. Les ratons sautent à l'arrière, le cerf court derrière et prend un sac poubelle dans la figure.
-- Tout dépend du seul temps `t` : véhicules, acteurs et caméra tiennent dans une boucle. Ce sont des doubles, les vrais personnages ne bougent pas.
local FUITE = { depart = 2.5, charge = 2.94, cabine = 3, dedans = 4.1, lance = 6.1, choc = 6.7, horizon = 8.1, fin = 11.2 }
local PLACES = { { 2.2, 4.8, 180 }, { -1.8, 4, -30 }, { 1.9, 2.2, 30 }, { -1.8, 1.7, -30 } } -- x, z, orientation à l'arrière. Le premier reste debout à la porte.
local function doublure(perso, parent, echelle)
	local corps = perso and perso:FindFirstChild("Corps", true)
	local d = corps and corps:Clone()
	if not d then
		return nil
	end
	for _, x in d:GetDescendants() do
		if x:IsA("Weld") and not (x.Part0 and x.Part0:IsDescendantOf(d)) then
			x:Destroy() -- ce qui l'attachait au vrai joueur
		elseif x:IsA("BasePart") then
			x.LocalTransparencyModifier = 0
		end
	end
	d.HumanoidRootPart.Anchored = true
	d:ScaleTo(d:GetScale() * echelle)
	d:AddTag("Statue")
	d.Parent = parent
	return d, (d:GetAttribute("Bas") or 2.6) * echelle
end
local function fuite(vans, equipage, cerf)
	local v = Vector3.new
	local _, encore, bandes = ouvrirFilm(CONFIG.Decharge)
	local debut, t = os.clock(), 0
	local decor = Instance.new("Folder")
	decor.Name, decor.Parent = "Fuite", vans[1].Parent
	local attelages = {}
	for k, van in vans do
		local c, bruit = atteler(van)
		attelages[k] = { van, c.chez, bruit }
	end
	local chez, bruit = attelages[1][2], attelages[1][3]

	-- Les ratons : ils courent, ils sautent, le premier de la liste embarque en dernier.
	local acteurs, arrivees = {}, {}
	for n, perso in equipage do
		local place = PLACES[n]
		local d, bas = doublure(perso, decor, 0.85)
		if d and place then
			local arrive = 2.7 - (n - 1) * 0.42
			table.insert(acteurs, { d, bas, place, arrive })
			table.insert(arrivees, arrive)
			JEUX[d] = function(horloge, c)
				if t < arrive - 0.5 then
					return {} -- il court : la marche suffit
				elseif t < arrive then -- en plein vol, les quatre pattes écartées
					return { Waist = A(-24), Neck = A(20), LeftShoulder = A(150, 0, -24), RightShoulder = A(150, 0, 24), LeftElbow = A(10), RightElbow = A(10), LeftHip = A(-34), RightHip = A(28), LeftKnee = A(-50), RightKnee = A(-60) }
				elseif n > 1 then -- assis par terre : à chaque bosse, il décolle et lève les bras
					local saut = cahot(horloge - n * 0.05)
					local p = { Root = CFrame.new(0, 0.3 + saut * 0.9 - c.l1 - c.l2, 0), Waist = A(6, math.sin(horloge * 1.7 + n) * 8), Neck = A(0, math.sin(horloge * 1.1 + n * 2) * 26) }
					for nom, sens in { Left = 1, Right = -1 } do
						p[nom .. "Hip"], p[nom .. "Knee"], p[nom .. "Ankle"] = A(84 + saut * 24, 0, -8 * sens), A(-14), A(10)
						p[nom .. "Shoulder"], p[nom .. "Elbow"] = A(26 + saut * 230, 0, -(14 + saut * 40) * sens), A(34)
					end
					return p
				elseif t < FUITE.lance - 0.4 or not cerf then -- debout à la porte : il nargue, les pouces aux oreilles
					local b = math.sin(horloge * 9)
					return { Waist = A(-10, b * 14, b * 6), Neck = A(8, -b * 12), LeftShoulder = A(74, 0, -62), RightShoulder = A(74, 0, 62), LeftElbow = A(118 + b * 12), RightElbow = A(118 - b * 12) }
				elseif t < FUITE.lance + 0.4 then -- il arme, puis il lance
					local k = math.clamp((t - FUITE.lance + 0.06) / 0.12, 0, 1)
					return { Waist = A(12 - k * 40, -24 + k * 48), Neck = A(k * 18), LeftShoulder = A(70 - k * 90, 0, -20), LeftElbow = A(20), RightShoulder = A(195 - k * 130, 0, 6), RightElbow = A(50 - k * 45) }
				end
				local b = math.abs(math.sin(horloge * 8)) -- touché ! Il fait la fête, les poings en l'air
				return { Root = CFrame.new(0, -b * 0.3, 0), Waist = A(4), Neck = A(6), LeftHip = A(b * 24), RightHip = A(b * 24), LeftKnee = A(-b * 48), RightKnee = A(-b * 48), LeftAnkle = A(b * 24), RightAnkle = A(b * 24), LeftShoulder = A(150 + b * 20, 0, -18), RightShoulder = A(150 + b * 20, 0, 18), LeftElbow = A(24), RightElbow = A(24) }
			end
		end
	end

	-- Le cerf : il attend au fond du jardin, il charge, il se prend le sac, il reste planté là.
	local chasseur, basCerf = doublure(cerf, decor, 1)
	local tete, sac, ordures = chasseur and chasseur:FindFirstChild("Head", true), nil, {}
	if chasseur then
		JEUX[chasseur] = function(horloge)
			local u = t - FUITE.choc
			if t < FUITE.charge then -- les bras ouverts, il gonfle
				return { Waist = A(8 + math.sin(horloge * 20) * 1.5), Neck = A(6), LeftShoulder = A(24, 0, -52), RightShoulder = A(24, 0, 52), LeftElbow = A(38), RightElbow = A(38) }
			elseif u < 0 then -- il court, les mains tendues vers les portes
				local b = math.sin(horloge * 13) * 14
				return { Waist = A(-30), Neck = A(34), LeftShoulder = A(98 + b, 0, 6), RightShoulder = A(98 - b, 0, -6), LeftElbow = A(16), RightElbow = A(16) }
			elseif u < 0.8 then -- PAF : la tête part en arrière, les bras moulinent
				local k = math.sin(math.min(u / 0.8, 1) * math.pi)
				return { Waist = A(34 * k), Neck = A(30 * k), LeftShoulder = A(80 + u * 500, 0, -40), RightShoulder = A(120 + u * 500, 0, 40), LeftElbow = A(20), RightElbow = A(20), LeftHip = A(40 * k), LeftKnee = A(-30 * k) }
			elseif t < 9.5 then -- il tire sur le sac à deux mains
				local b = math.sin(horloge * 22) * 8
				return { Waist = A(-16 + b, b), Neck = A(-8, b * 2), LeftShoulder = A(96, 0, 34), RightShoulder = A(96, 0, -34), LeftElbow = A(92 + b), RightElbow = A(92 - b) }
			end
			return { Waist = A(6), Neck = A(12), LeftShoulder = A(-10, 0, -26), LeftElbow = A(40), RightShoulder = A(168 + math.sin(horloge * 24) * 12, 0, 12), RightElbow = A(30) } -- le poing vers la lune
		end
		sac = piece(v(1.9, 2, 1.9), rgb(50, 52, 62), nil, BOULE, decor)
		sac.Reflectance = 0.12
		for k = 1, 9 do -- ce qu'il y avait dedans
			ordures[k] = piece(k % 3 == 0 and v(0.9, 0.24, 0.3) or k % 3 == 1 and v(0.7, 0.44, 0.44) or v(0.5, 0.6, 0.1), k % 3 == 0 and rgb(236, 196, 60) or k % 3 == 1 and rgb(176, 60, 50) or rgb(222, 214, 196), nil, k % 3 == 1 and CYLINDRE or nil, decor)
			ordures[k].Transparency = 1
		end
	end
	local function routeCerf()
		return math.max(-33.2, math.min(-14.5 + 24.7 * (t - 3.7), 59.6)) + 2.5 * (1 - math.exp(-4 * math.max(t - FUITE.choc, 0)))
	end

	local pieces = {}
	for k = 1, 18 do -- la paie, sur le plancher
		pieces[k] = { piece(v(0.09, 0.5, 0.5), rgb(255, 196, 64), Enum.Material.Metal, CYLINDRE, decor), k * 137 % 47 / 10 - 2.35, 0.8 + k * 61 % 45 / 10, 0.6 + k * 29 % 13 / 10 }
	end

	-- Les sons, chacun à son heure.
	local moteur
	local heures = {
		{ 0, function() moteur = bruit(SONS.moteur, 1) end },
		{ 0.5, function() bruit(SONS.grogne, 0.9, 0.7) end },
		{ FUITE.depart, function()
			bruit(SONS.pneus, 0.9)
			animer(moteur, 5, { PlaybackSpeed = 1.5 })
		end },
		{ 3.3, function() bruit(SONS.klaxon, 0.8) end },
		{ FUITE.dedans, function() son(SONS.tintement, 0.7) end },
		{ FUITE.lance, function() bruit(SONS.vent, 0.6, 1.8) end },
		{ FUITE.choc, function()
			if chasseur then
				son(SONS.choc, 0.8)
				bruit(SONS.couine, 0.8, 1.2)
				gerbe("choc", tete.Position)
				gerbe("mur", tete.Position)
			end
		end },
		{ 9.5, function() bruit(SONS.grogne, 1, 0.6) end },
		{ 9.7, function() bruit(SONS.klaxon, 0.25, 0.96) end }, -- de loin, juste avant la crête
	}
	local entendu, poudre, champ = 0, 0, camera.FieldOfView
	local yeux = UI.guetteur(decor, chez * v(8.6, 5.6, -70)) -- le dernier plan n'est pas vide

	while encore() and vans[1].Parent and t < FUITE.fin do
		local dt = RunService.Heartbeat:Wait() or 1 / 60
		if chasseur and t > FUITE.choc - 0.1 and t < FUITE.choc + 0.25 then
			debut += dt * 0.65 -- le sac arrive : le temps se fige presque
		end
		yeux(t)
		t = os.clock() - debut
		while heures[entendu + 1] and t >= heures[entendu + 1][1] do
			entendu += 1
			heures[entendu][2]()
		end
		for k = 2, #attelages do -- les deux autres filent devant
			local u = math.max(t + 1 - k * 0.5, 0)
			rouler(attelages[k][1], attelages[k][2], math.min(7 * u * u, 180), u)
		end
		-- La camionnette de l'équipage : elle s'écrase à chaque raton qui atterrit, et elle décolle sur la crête.
		local u = math.max(t - FUITE.depart, 0)
		local s = u < 1.2 and 8 * u * u or 11.5 + 19.2 * (u - 1.2) + 3 * math.max(t - FUITE.horizon, 0) ^ 2
		local caisse = rouler(vans[1], chez, s, u)
		local tasse, vol = 0, math.sin(math.clamp((s - 116) / 24, 0, 1) * math.pi)
		for _, arrive in arrivees do
			local a = math.max(t - arrive, 0)
			tasse += math.exp(-5 * a) * math.sin(15 * a) * 0.34
		end
		caisse *= CFrame.new(0, vol * 1.8 - tasse, 0) * CFrame.Angles(tasse * 0.12, 0, vol * 0.06)
		vans[1]:PivotTo(caisse)
		if t > FUITE.depart and t < FUITE.horizon and t > poudre then -- la terre sous les roues, et sous ses sabots
			poudre = t + 0.09
			gerbe("pas", caisse * v(poudre * 50 % 2 > 1 and 2 or -2, 0.4, 5))
			if chasseur and t > FUITE.charge and t < FUITE.choc then
				gerbe("corne", tete.Position - v(0, 7, 0))
			end
		end

		for n, a in acteurs do
			local d, bas, place, arrive = a[1], a[2], a[3], a[4]
			local tour = n == 1 and math.clamp((t - FUITE.choc - 0.3) / 0.3, 0, 1) * 150 or 0 -- après son lancer, il se tourne vers les copains
			local assise = caisse * CFrame.new(place[1], 1.95 + bas, place[2]) * CFrame.Angles(0, math.rad(place[3] + tour), 0)
			local saute = math.clamp((t - arrive) / 0.5 + 1, 0, 1)
			local course = math.clamp((arrive - 0.5 - t) * 20, 0, 17)
			d:SetAttribute("Vitesse", saute == 0 and course < 17 and 20 or 0)
			d:PivotTo(saute == 1 and assise or (chez * CFrame.new(place[1] * 1.3, bas, 12.5 + course)):Lerp(assise, saute) + v(0, 5 * saute * (1 - saute), 0))
		end
		for k, p in pieces do
			local saut = cahot(os.clock() - k % 5 * 0.03) * math.min(u, 1) * p[4]
			p[1].CFrame = caisse * CFrame.new(p[2], 2.02 + saut * 1.5, p[3]) * CFrame.Angles(saut * 5, k, math.rad(90) + saut * 3)
		end
		if chasseur then
			-- Il part du coin de la pelouse (au milieu, il y a l'escalier de la cave) et rejoint l'axe de la route.
			local sol = surRoute(chez, routeCerf()).Position - v(7 * math.clamp(1 - (t - FUITE.charge) / 1.5, 0, 1), 0, 0)
			chasseur:SetAttribute("Vitesse", t > FUITE.charge and t < FUITE.choc and 25 or 0)
			chasseur:PivotTo(CFrame.new(sol + v(0, basCerf, 0)))
			local main, museau = caisse * v(2, 6, 6), tete.CFrame * v(0, 0.2, -0.9)
			local k = math.clamp((t - FUITE.lance) / (FUITE.choc - FUITE.lance), 0, 1)
			sac.Transparency = t < FUITE.lance - 0.4 and 1 or 0
			sac.CFrame = CFrame.new(main:Lerp(museau, k) + v(0, 6 * k * (1 - k), 0)) * (k == 1 and tete.CFrame.Rotation or CFrame.Angles(t * 9, t * 5, 0))
			for i, o in ordures do
				local e = t - FUITE.choc
				o.Transparency = e > 0 and 0 or 1
				local haut = 7 + (9 + i % 4 * 3) * e - 22 * e * e
				o.CFrame = CFrame.new(sol + v(math.sin(i * 2.4) * (2 + 5 * math.min(e, 1)), math.max(haut, 0.2), math.cos(i * 2.4) * (2 + 4 * math.min(e, 1)))) * CFrame.Angles(haut > 0.2 and e * 9 + i or 0, i, 0)
			end
		end

		camera.CFrame, camera.FieldOfView = UI.cadrer(t, FUITE, chez, caisse, surRoute(chez, s), chasseur and tete.Position, chez * v(0, 0, -62), ROUTE.crete)
	end
	camera.FieldOfView = champ
	if encore() then
		animer(voile, 0.4, { BackgroundTransparency = 0 }) -- la fête s'ouvre sur ce noir
	end
	task.wait(0.5)
	decor:Destroy()
	for _, b in bandes do
		b:Destroy()
	end
	task.wait(4)
	if encore() then -- la fête n'est pas venue : on rend la main
		voile.BackgroundTransparency = 1
		EFFETS.fete()
	end
end

-- Chargée, une camionnette file vers l'horizon, un raton au volant ; vide, elle revient en marche arrière. Chacun l'anime chez lui : c'est fluide, et le serveur n'envoie rien.
-- À la dernière livraison (`dernier`), ceux qui jouent voient la fuite ; pour les autres, la maison est refaite.
function EFFETS.depart(vans, dernier, equipage, cerf)
	if dernier then
		if enPartie() then
			fuite(vans, equipage, cerf)
		end
		return
	end
	for _, van in vans do
		task.spawn(function()
			local c, bruit, chauffeur = atteler(van)
			local tour, moteur = c.tour, bruit(SONS.moteur, 1)
			local function trajet(duree, loi, elan)
				local t0 = os.clock()
				while van.Parent and c.tour == tour and os.clock() - t0 < duree do
					local t = os.clock() - t0
					rouler(van, c.chez, loi(t), t, elan and elan(t))
					RunService.Heartbeat:Wait()
				end
				return van.Parent and c.tour == tour
			end
			task.wait(0.7) -- on voit le butin tomber dedans
			bruit(SONS.pneus, 0.6)
			bruit(SONS.klaxon, 0.5)
			animer(moteur, 5, { PlaybackSpeed = 1.5 })
			if trajet(6.2, function(t)
				return 4.6 * t * t
			end) and trajet(6, function(t)
				return 176 * (1 - t / 6) ^ 2
			end, function(t)
				return 1 - t / 6
			end) then
				van:PivotTo(c.chez)
				for _, p in c.solides do
					p.CanCollide = true
				end
				c.solides = {}
				if chauffeur then
					JEUX[chauffeur] = nil
				end
			end
			moteur:Destroy()
		end)
	end
end
-- Écran noir avant une téléportation : on ne voit jamais le décor sauter.
function EFFETS.fondu(duree)
	bilan.Visible = false
	voile.BackgroundColor3 = Color3.new()
	animer(voile, duree * 0.7, { BackgroundTransparency = 0 })
	task.wait(duree + 0.5)
	if not enPartie() then
		animer(voile, 0.9, { BackgroundTransparency = 1 })
	end
end
-- Annonce du rôle : noir complet, la phrase s'écrit lettre par lettre, puis le nom surgit en grésillant.
function EFFETS.role(nom, objectif)
	local teinte = role() ~= "proprio" and rgb(226, 222, 236) or rgb(214, 24, 34)
	voile.BackgroundColor3 = Color3.new()
	voile.BackgroundTransparency = 0
	local couleurs = { [intro] = intro.TextColor3, [grand] = grand.TextColor3, [but] = but.TextColor3 }
	for _, t in { intro, grand, but } do
		t.Text, t.TextTransparency = "", 0
		t.TextColor3, t.UIStroke.Transparency = t == grand and teinte or rgb(170, 164, 180), 1
	end
	local phrase = role() ~= "proprio" and "Minuit. La maison dort encore…" or "Des griffes sur ton parquet…"
	for k in utf8.codes(phrase) do
		intro.Text = phrase:sub(1, (utf8.offset(phrase, 2, k) or #phrase + 1) - 1)
		task.wait(0.055)
	end
	task.wait(0.7)
	son(SONS.stinger, 0.9)
	secousse = 0.8
	grand.Text = nom
	local place = grand.Position
	for k = 1, 26 do -- le nom tremble et clignote comme une vieille ampoule
		local force = 1 - k / 26
		grand.Position = place + UDim2.fromOffset(math.random(-14, 14) * force, math.random(-9, 9) * force)
		grand.TextTransparency = math.random() < 0.3 * force and 0.85 or 0
		voile.BackgroundColor3 = role() == "proprio" and math.random() < 0.3 * force and rgb(60, 0, 6) or Color3.new()
		task.wait(0.045)
	end
	grand.Position, grand.TextTransparency, voile.BackgroundColor3 = place, 0, Color3.new()
	but.Text = objectif
	task.wait(1.8)
	animer(voile, 1.6, { BackgroundTransparency = 1 })
	for _, t in { intro, grand, but } do
		animer(t, 1.2, { TextTransparency = 1 })
	end
	task.wait(1.3)
	for _, t in { intro, grand, but } do
		t.TextColor3 = couleurs[t]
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
function EFFETS.charge(perso, duree) -- le cerf fonce : le sol tremble autour de lui
	local h = perso and perso:FindFirstChild("HumanoidRootPart")
	if h and enPartie() then
		secousse = math.max(secousse, 1 - (h.Position - camera.CFrame.Position).Magnitude / 60)
		if perso == joueur.Character then
			finCharge = os.clock() + (duree or 1.2)
		end
	end
end
local function adversaire() -- la racine de l'ennemi le plus proche
	local proche, distance = nil, math.huge
	local corps = role() == "intrus" and game:GetService("CollectionService"):GetTagged("CerfBot") or {}
	for _, j in Players:GetPlayers() do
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
-- Jumpscare : noir complet, un râle… puis il est là, crâne et mains en avant, éclairé par en dessous.
-- Le cerf tient sa prise à bout de bras, une seconde, sans perdre la vue ni les commandes. Le corps mou attend la fin pour apparaître chez lui.
function EFFETS.prise(source, mou, legende)
	local main = joueur.Character and joueur.Character:FindFirstChild("Deguisement")
	main = main and main:FindFirstChild("Corps")
	if not (source and main) then
		return
	end
	local function montrer(cache)
		for _, p in mou and mou:GetDescendants() or {} do
			if p:IsA("BasePart") then
				p.LocalTransparencyModifier = cache and 1 or 0
			end
		end
	end
	montrer(true)
	local vue = cadre(scene, { Classe = "ViewportFrame", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 2, Ambient = rgb(96, 78, 74), LightColor = rgb(255, 224, 190), LightDirection = Vector3.new(0.3, -0.6, -1) })
	local monde = Instance.new("WorldModel")
	monde.Parent = vue
	local cam = Instance.new("Camera")
	cam.FieldOfView, cam.CFrame, cam.Parent = 60, CFrame.identity, vue
	vue.CurrentCamera = cam
	local raton, bras = source:Clone(), main:Clone()
	for _, m in { raton, bras } do
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.LocalTransparencyModifier = true, 0
				p.Transparency = p:GetAttribute("Avant") or p.Transparency
			end
		end
	end
	local poser, bouger = articuler(raton), articuler(bras)
	for _, p in bras:GetDescendants() do -- du cerf, on ne garde que l'avant-bras gauche
		local l = p:IsA("BasePart") and p:FindFirstChildOfClass("WeldConstraint")
		local membre = l and l.Part0 and l.Part0.Name or p.Name
		if p:IsA("BasePart") and membre ~= "LeftHand" and membre ~= "LeftLowerArm" then
			p.Transparency = 1
		end
	end
	raton.Parent, bras.Parent = monde, monde
	bouger(CFrame.new(0.5, -3, -4.4), { LeftShoulder = A(98, 0, 14), LeftElbow = A(14), LeftWrist = A(-20) })
	local mot = texte(vue, legende, UDim2.fromScale(0.5, 0.07), UDim2.fromScale(0.25, 0.74), 40, JAUNE)
	son(SONS.couine, 0.9)
	local prise = bras.LeftHand.Position
	local t0, t = os.clock(), 0
	while t < 1.1 and vue.Parent do
		t = os.clock() - t0
		local monte, jete = 1 - math.min(t / 0.14, 1), math.clamp((t - 0.72) / 0.38, 0, 1)
		local cote = t * 26
		-- Le col reste dans le poing ; le reste du corps pend et se débat.
		local col = CFrame.new(prise + Vector3.new(-jete * 5, -monte * 5 + jete * 7, -0.75 - jete * 14)) * A(jete * 260, 180, math.sin(cote * 0.5) * 9 * (1 - jete))
		poser(col * CFrame.new(0, -1.15, 0), {
			Neck = A(-6, math.sin(cote * 0.7) * 24), LeftShoulder = A(70 + math.sin(cote) * 45, 0, -50), RightShoulder = A(70 - math.sin(cote) * 45, 0, 50),
			LeftHip = A(25 + math.sin(cote) * 50), RightHip = A(25 - math.sin(cote) * 50), LeftKnee = A(-40), RightKnee = A(-40),
		})
		if jete > 0 then
			bouger(CFrame.new(0.5, -3 - jete * 3, -4.4), { LeftShoulder = A(98 + jete * 50, 0, 14), LeftElbow = A(14) })
		end
		task.wait()
	end
	montrer(false)
	vue:Destroy()
end
-- Un titre qui s'abat : il arrive trop gros et se plante.
local function abattre(t, angle)
	local e = Instance.new("UIScale")
	e.Scale, e.Parent, t.Rotation = UI.secousses and 1.9 or 1, t, angle
	animer(e, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
end
function EFFETS.attrape(proprio, enCage)
	local ombre
	voile.BackgroundColor3 = Color3.new()
	voile.BackgroundTransparency = 0
	son(SONS.grogne, 0.5)
	local d = proprio and proprio:FindFirstChild("Deguisement")
	local source = d and d:FindFirstChild("Corps") or corps and corps:FindFirstChild("chasseur")
	if source then
		ombre = UI.jumpscare(scene, source, SONS, CONFIG.Frayeurs, function()
			secousse = 1
		end)
	end
	UI.taire(1.2)
	UI.murmure((CONFIG.Murmures[UI.traqueur()] or CONFIG.Murmures.cerf).fin, true)
	task.wait(1.25) -- plus rien, ni image ni son : le vide après le cri
	son(SONS.choc, 0.9)
	UI.son(enCage and 9114884923 or 1839909461, enCage and 1.8 or 0.7) -- la cage se referme, ou un dernier accord
	if ombre then
		ombre.Visible = true
	end
	local fond = cadre(scene, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLANC, ZIndex = 4 })
	UI.degrade(fond, rgb(9, 7, 10), rgb(58, 8, 14))
	local vue = UI.affiche(fond, (enCage and "capture_" or "elimine_") .. UI.traqueur(), 1) or enCage and UI.scene(fond, "capture", 1)
	if vue then
		vue.ZIndex = 4
		if ombre then
			ombre:Destroy()
			ombre = nil
		end
	end
	local mots = cadre(scene, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(vue and 0.74 or ombre and 0.68 or 0.5, 0.52), Size = UDim2.fromOffset(560, 300), BackgroundTransparency = 1, ZIndex = 6 })
	adapterA(mots)
	local titre = texte(mots, enCage and "CAPTURÉ" or "ÉLIMINÉ", UDim2.fromOffset(560, 128), UDim2.fromOffset(0, 20), 118, OS, UI.HUD)
	titre.ZIndex = 7
	abattre(titre, 0)
	local trait = cadre(mots, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(280, 156), Size = UDim2.fromOffset(0, 3), BackgroundColor3 = ROUGE, ZIndex = 7 })
	animer(trait, 0.7, { Size = UDim2.fromOffset(470, 3) })
	texte(mots, enCage and "En cage, à la cave" or CONFIG.chasseur(ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")).nom .. " t'a eu pour de bon", UDim2.fromOffset(540, 38), UDim2.fromOffset(10, 176), 34, ROUGE, UI.HUD).ZIndex = 7
	texte(mots, enCage and "Un copain peut t'ouvrir. Seul, un complice viendra une fois." or "Tu peux regarder la fin de la partie.", UDim2.fromOffset(540, 26), UDim2.fromOffset(10, 224), 22, OS, UI.HUD).ZIndex = 7
	task.wait(2.3)
	fond:Destroy()
	mots:Destroy()
	if ombre then
		ombre:Destroy()
	end
	animer(voile, 0.7, { BackgroundTransparency = 1 })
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
	EFFETS.bilan({ dessin = "cadeau", titre = "CADEAU DU JOUR", texte = "Jour " .. serie .. " d'affilée. Reviens demain, il grossira.", gains = montant, vip = true })
end
function EFFETS.bilan(d)
	for _, enfant in bilan:GetChildren() do
		if enfant:IsA("GuiObject") then
			enfant:Destroy()
		end
	end
	bilan.Visible = true
	local fond = cadre(bilan, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4200, 1500), BackgroundColor3 = BLANC, BackgroundTransparency = 0.08, Active = true, ZIndex = 0 })
	local perdu = d.gagne == false
	if d.camp then
		sens.gagne = d.gagne
		if perdu then
			UI.son(1841714843, 0.3)
		end
	end
	local x = d.camp and 260 or 0 -- fin de partie : les vainqueurs occupent la gauche, le texte passe à droite. Un cadeau, lui, reste au centre.
	UI.degrade(fond, perdu and rgb(10, 5, 8) or NUIT, perdu and rgb(104, 10, 22) or rgb(78, 47, 20)) -- rouge sang, ou l'or du butin
	local echelle = bilan:FindFirstChildOfClass("UIScale").Scale
	local vue = d.camp and UI.affiche(bilan, d.camp == "cerf" and "defaite_" .. UI.traqueur() or "victoire", echelle)
	if vue then
		if perdu and d.camp == "raton" then -- le chasseur, lui, les voit filer
			vue["Affiche_victoire"].ImageColor3 = rgb(96, 84, 110)
		end
	elseif d.camp == "cerf" then
		UI.scene(bilan, "defaite", echelle).ImageColor3 = BLANC
		local nuit = cadre(bilan, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(4200, 1500), BackgroundColor3 = rgb(14, 7, 9) })
		local fondu = Instance.new("UIGradient")
		fondu.Transparency, fondu.Parent = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.95), NumberSequenceKeypoint.new(0.4, 0.95), NumberSequenceKeypoint.new(0.54, 0.22), NumberSequenceKeypoint.new(1, 0.1) }), nuit
	elseif d.camp then -- les ratons fêtent leur butin ; en ombres chinoises pour le cerf qui a perdu
		for k = 0, 11 do -- des rayons derrière eux
			cadre(bilan, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(180, 330), Size = UDim2.fromOffset(46, 2600), Rotation = k * 15, BackgroundColor3 = JAUNE, BackgroundTransparency = 0.93 })
		end
		local vue = UI.scene(bilan, "victoire", echelle, UDim2.fromOffset(760, 640), UDim2.fromOffset(-205, 10))
		vue:SetAttribute("Ombre", perdu)
		if perdu then
			vue.ImageColor3 = rgb(20, 14, 26)
		else
			local hasard = Random.new(7)
			for k = 1, 34 do -- des confettis, retombés autour d'eux
				cadre(bilan, { Position = UDim2.fromOffset(hasard:NextInteger(-150, 520), hasard:NextInteger(-60, 420)), Size = UDim2.fromOffset(8, 14), Rotation = hasard:NextInteger(0, 170), BackgroundColor3 = ({ JAUNE, ROUGE, OS, MOUSSE })[k % 4 + 1], BackgroundTransparency = 0.15 })
			end
		end
	end
	if not d.camp then
		icone(bilan, d.dessin or "couronne", 92, UDim2.fromOffset(500, 58)).Rotation = -4
	end
	local titre = texte(bilan, d.titre, UDim2.fromOffset(700, 122), UDim2.fromOffset(150 + x, 84), d.camp and 124 or 100, perdu and rgb(255, 92, 78) or JAUNE, perdu and UI.HUD or nil)
	titre.ZIndex = 2
	if d.camp then
		abattre(titre, -4)
	else
		titre.Rotation = -4
	end
	texte(bilan, d.texte, UDim2.fromOffset(700, 34), UDim2.fromOffset(150 + x, 212), 29, OS).ZIndex = 2
	local manque = (d.voulu or 0) - (d.livres or 0)
	if perdu and d.camp == "cerf" and manque > 0 then -- si près du but : c'est ce qui donne envie de rejouer
		texte(bilan, manque == 1 and "Il ne manquait qu'un objet !" or "Il manquait " .. manque .. " objets", UDim2.fromOffset(700, 26), UDim2.fromOffset(150 + x, 252), 22, JAUNE).ZIndex = 2
	end
	local tenu = d.nuits and not perdu -- les nuits de suite : la suivante est à un bouton
	if d.nuits then
		texte(bilan, tenu and "Nuits tenues de suite : " .. d.nuits .. ". Record : " .. d.record or "Tu retombes à la nuit " .. d.nuits + 1, UDim2.fromOffset(700, 24), UDim2.fromOffset(150 + x, perdu and 274 or 252), perdu and 16 or 22, perdu and OS or JAUNE).ZIndex = 2
	end
	if d.surnoms then -- ce que chacun a fait de sa nuit, en deux colonnes ; sa propre ligne en jaune
		local seul, rangs = #d.surnoms == 1, math.ceil(#d.surnoms / 2)
		local fond = UI.feuille(bilan, UDim2.fromOffset(560, 14 + rangs * 25), UDim2.fromOffset(220 + x, 584))
		fond.ZIndex = 2
		for k, mots in d.surnoms do
			local moi = mots:sub(1, #joueur.DisplayName + 3) == joueur.DisplayName .. " : "
			texte(fond, mots, UDim2.fromOffset(seul and 540 or 264, 21), UDim2.fromOffset(10 + (k - 1) % 2 * 276, 8 + (k - 1) // 2 * 25), 20, moi and UI.P.ROUGE or UI.P.ENCRE, moi and UI.GRAS or UI.CORPS)
		end
	end
	local titres = {} -- ceux qui portent un titre signent la partie
	for _, j in d.camp and Players:GetPlayers() or {} do
		if j:GetAttribute("Titre") then
			table.insert(titres, j.DisplayName .. ", " .. j:GetAttribute("Titre"))
		end
	end
	if titres[1] then
		texte(bilan, table.concat(titres, "     "), UDim2.fromOffset(700, 18), UDim2.fromOffset(150 + x, 598 + math.ceil(#(d.surnoms or {}) / 2) * 25), 17, JAUNE).ZIndex = 2
	end
	local plaque = UI.feuille(bilan, UDim2.fromOffset(360, 118), UDim2.fromOffset(320 + x, 292))
	plaque.Rotation = -1
	UI.imprime(plaque, "piece", 48, UDim2.fromOffset(110, d.butin and 42 or 59))
	local total = texte(plaque, "+0", UDim2.fromOffset(180, 50), UDim2.fromOffset(146, d.butin and 17 or 34), 52, UI.P.ENCRE)
	total.TextXAlignment = Enum.TextXAlignment.Left
	if d.butin then
		texte(plaque, d.butin, UDim2.fromOffset(330, 26), UDim2.fromOffset(15, 76), 23, UI.P.PASSE, UI.CORPS)
	end
	bouton(bilan, tenu and "Nuit " .. d.nuits + 1 .. " : +" .. math.round(CONFIG.Nuits.bonus * 100) * math.min(d.nuits, CONFIG.Nuits.max) .. " %" or "Continuer", JAUNE, UDim2.fromOffset(250, 64), UDim2.fromOffset(280 + x, 506), function()
		bilan.Visible = false
		if tenu then
			action:FireServer("file", true)
		end
	end)
	bouton(bilan, tenu and "Plus tard" or "Boutique", CUIR, UDim2.fromOffset(180, 64), UDim2.fromOffset(542 + x, 506), function()
		bilan.Visible = false
		joueur:SetAttribute("Page", not tenu and "boutique" or nil) -- le script Menu l'ouvre
	end)
	for k = 1, 20 do
		total.Text = "+" .. math.floor(d.gains * k / 20)
		task.wait(0.03)
	end
	-- Prochain objectif : l'article le moins cher qu'on n'a pas encore. (Le rappel VIP ne sort que si le passe est en vente.)
	local ok, i = pcall(infos.InvokeServer, infos)
	if not ok or not bilan.Visible then
		return
	end
	local prochain
	for _, a in Catalogue.Articles do
		if a.prix and not a.conso and not a.reserve and not i.possede[a.id] and (not prochain or a.prix < prochain.prix) then
			prochain = a
		end
	end
	-- Après une partie, deux jauges côte à côte : le rang, puis l'article. Un cadeau n'a que l'article, au centre.
	local function jauge(gauche, large, mots, part, couleur)
		texte(bilan, mots, UDim2.fromOffset(large, 24), UDim2.fromOffset(gauche + x, 426), 22, couleur or OS, UI.CORPS).ZIndex = 2
		local fond = cadre(bilan, { Position = UDim2.fromOffset(gauche + x, 456), Size = UDim2.fromOffset(large, 10), BackgroundColor3 = ETEINT, ZIndex = 2 })
		arrondir(fond, 5, 0)
		local plein = cadre(fond, { Size = UDim2.fromScale(0, 1), BackgroundColor3 = JAUNE, ZIndex = 2 })
		arrondir(plein, 7, 0)
		animer(plein, 0.6, { Size = UDim2.fromScale(math.clamp(part, 0, 1), 1) })
	end
	if d.camp and i.carriere.promu then
		son(SONS.pieces, 0.7)
	end
	local r, suite = CONFIG.Rangs[i.carriere.rang], CONFIG.Rangs[i.carriere.rang + 1]
	if d.camp then
		local reste = suite and suite.points - i.carriere.points
		jauge(prochain and 250 or 320, prochain and 240 or 360, i.carriere.promu and "Nouveau rang : " .. r.nom .. " !" or suite and suite.nom .. " : encore " .. reste or r.nom,
			suite and (i.carriere.points - r.points) / (suite.points - r.points) or 1, i.carriere.promu and JAUNE)
	end
	if prochain then
		local pieces = joueur.leaderstats["Pièces"].Value
		jauge(d.camp and 510 or 320, d.camp and 240 or 360, pieces >= prochain.prix and prochain.nom .. " : à ta portée !" or prochain.nom .. " : " .. pieces .. " / " .. prochain.prix, pieces / prochain.prix)
	end
	if not d.vip and i.passes.vip.dispo and d.gains > 0 then
		texte(bilan, "Avec le VIP : +" .. d.gains * 2, UDim2.fromOffset(600, 24), UDim2.fromOffset(200 + x, 474), 20, UI.C.CREME)
	end
end
effet.OnClientEvent:Connect(function(nom, ...)
	if EFFETS[nom] then
		EFFETS[nom](...)
	end
end)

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

-- FPS : seules les lampes proches projettent des ombres (c'est ce qui coûte le plus cher).
task.spawn(function()
	while true do
		local ici, proches = camera.CFrame.Position, {}
		for _, l in game:GetService("CollectionService"):GetTagged("Ombre") do
			if l.Parent then
				table.insert(proches, { l, (l.Parent.Position - ici).Magnitude })
			end
		end
		table.sort(proches, function(a, b)
			return a[2] < b[2]
		end)
		for k, p in proches do
			p[1].Shadows = enPartie() and k <= (UserInputService.PreferredInput == Enum.PreferredInput.Touch and 0 or 2) -- la pièce et sa voisine ; aucune sur téléphone
		end
		task.wait(0.5)
	end
end)
-- La lampe sert à chercher : ce que le faisceau touche se révèle, le butin en or, les pièges à loup en rouge. Jamais à travers un mur.
task.spawn(function()
	local contours = {}
	for k = 1, 4 do -- peu et réutilisés : un contour coûte cher sur téléphone
		local h = Instance.new("Highlight")
		h.Name, h.FillTransparency, h.OutlineTransparency, h.DepthMode, h.Enabled, h.Parent = "Faisceau", 0.82, 0.1, Enum.HighlightDepthMode.Occluded, false, workspace
		contours[k] = h
	end
	while true do
		task.wait(0.15)
		local n = 0
		local maison = torche.Enabled and role() == "intrus" and workspace:FindFirstChild("Maison")
		if maison then
			local oeil, regard = camera.CFrame.Position, camera.CFrame.LookVector
			local filtre = RaycastParams.new()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { joueur.Character }, true
			local etiquettes = game:GetService("CollectionService")
			local cibles = etiquettes:GetTagged("Butin")
			table.move(etiquettes:GetTagged("Piege"), 1, CONFIG.PiegesMax, #cibles + 1, cibles)
			for _, p in cibles do -- des étiquettes, pas les milliers d'enfants de la maison sept fois par seconde
				if n < #contours then
					local d = p.Position - oeil
					if d.Magnitude < 42 and d.Unit:Dot(regard) > 0.84 then
						local mur = workspace:Raycast(oeil, d, filtre)
						if not mur or (mur.Position - p.Position).Magnitude < 3.5 then
							n += 1
							local c = p.Name == "Butin" and JAUNE or ROUGE
							contours[n].Adornee, contours[n].FillColor, contours[n].OutlineColor, contours[n].Enabled = p, c, c, true
						end
					end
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
local exterieur = { [workspace:WaitForChild("Decor"):WaitForChild("Hub")] = workspace.Decor, [workspace:WaitForChild("ZonesDepart")] = workspace }
local soleil, ambiance = Lighting.Brightness, Lighting.Ambient
local function penombre() -- et toute la lumière du lieu avec (UI.ambiance)
	local m = workspace:FindFirstChild("Maison")
	local lieu = ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")
	local noir = m and m:GetAttribute("Noir")
	UI.ambiance(enPartie() and (lieu or "manoir") or nil, noir)
	return UI.penombre(lieu, noir)
end
workspace.ChildAdded:Connect(function(m)
	if m.Name == "Maison" then
		m:GetAttributeChangedSignal("Noir"):Connect(function()
			if enPartie() then
				animer(Lighting, 0.4, { Ambient = penombre() })
			end
		end)
	end
end)
local function basculer()
	local dedans = enPartie()
	viseur.Visible, vignette.Visible = dedans, dedans
	local lieu = ReplicatedStorage.PartieEnCours:GetAttribute("Lieu")
	for d, chez in exterieur do
		d.Parent = not dedans and chez or nil
	end
	if sens.entrer then
		sens[dedans and "entrer" or "sortir"]()
	end
	hanter()
	profondeur.Enabled = not dedans
	Lighting.Brightness = dedans and 0 or soleil
	local fond = penombre()
	Lighting.Ambient = dedans and fond or ambiance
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
	animer(filtre, 0.8, dedans and { TintColor = lieu == "chateau" and rgb(248, 241, 244) or rgb(255, 240, 216), Contrast = lieu == "chateau" and 0.14 or 0.22, Saturation = lieu == "backrooms" and 0.06 or 0.2 } or { TintColor = Color3.new(1, 1, 1), Contrast = 0, Saturation = 0 })
	majMusique()
	majTactile()
end
joueur:GetAttributeChangedSignal("EnPartie"):Connect(basculer)
joueur:GetAttributeChangedSignal("Role"):Connect(function()
	majTactile()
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
	local filtre = RaycastParams.new()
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
	local solPas = RaycastParams.new()
	solPas.RespectCanCollide = true
	function sens.fouler(c, v)
		local force = math.clamp((v - 9) / 13, 0, 1) -- la règle des pas de Roblox, plus bas : discret, on n'entend rien
		if force <= 0 then
			return
		end
		solPas.FilterDescendantsInstances = { c.racine.Parent }
		local r = workspace:Raycast(c.racine.Position, V(0, -8, 0), solPas)
		local nom = r and (SOL[r.Material.Name] or "pierre") or "bois"
		if meteo == "neige" and nom == "herbe" then
			nom = "neige"
		end
		pas(c, nom, c.joueur == joueur and force * 0.7 or force)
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
	joueur:GetAttributeChangedSignal("TorcheEteinte"):Connect(function()
		if enPartie() and role() == "intrus" then
			if joueur:GetAttribute("TorcheEteinte") then
				sens.eblouir(-0.35, 2.4)
			else
				sens.eblouir(0.2, 0.5)
			end
		end
	end)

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
	-- La poussière qui danse dans le faisceau : elle ne se voit que là où la lampe l'éclaire.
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

	-- Le clair de lune aux fenêtres : quelques rais, repris par les vitres les plus proches ; un éclair les embrase. Les deux premiers éclairent vraiment (pas sur téléphone).
	local rais, carreaux = {}, {}
	sens.carreaux = carreaux
	for k = 1, 5 do
		local a, b, f = Instance.new("Attachment"), Instance.new("Attachment"), Instance.new("Beam")
		a.Name, b.Name, a.Parent, b.Parent = "Rai", "Rai", workspace.Terrain, workspace.Terrain
		f.Attachment0, f.Attachment1, f.FaceCamera, f.Segments, f.Width0, f.Width1 = a, b, true, 1, 3.4, 6
		f.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.86), NumberSequenceKeypoint.new(0.5, 0.93), NumberSequenceKeypoint.new(1, 1) })
		f.LightEmission, f.LightInfluence, f.Enabled, f.Parent = 0.7, 0, false, a
		rais[k] = { a = a, b = b, f = f }
		if k <= 2 then
			local l = Instance.new("SpotLight")
			l.Face, l.Range, l.Angle, l.Brightness, l.Shadows, l.Enabled, l.Parent = Enum.NormalId.Front, 20, 62, 0.9, false, false, a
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
					r.l.Color = c.teinte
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
		poussiere.Enabled = details and couvert and torche.Enabled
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
---------------------------------------------------------------- Ce qui vit : visages, oreilles, queues, gros lot, butin qui vole dans le sac

do
	local V, etiquettes, rad = Vector3.new, game:GetService("CollectionService"), math.rad
	-- Attache souple : la pièce suit toujours son membre, mais on peut la bouger d'un rien. Chez soi seulement.
	local function assouplir(p)
		local dur = p:FindFirstChildOfClass("WeldConstraint")
		if not (dur and dur.Part0) then
			return nil
		end
		local l = Instance.new("Weld")
		l.Name, l.Part0, l.Part1, l.C0, l.Parent = "Souple", dur.Part0, p, dur.Part0.CFrame:ToObjectSpace(p.CFrame), p
		dur.Enabled = false
		return { p = p, l = l, c0 = l.C0, taille = p.Size, cote = l.C0.X < 0 and -1 or 1 }
	end
	local function visage(double)
		local f = { details = double:FindFirstChild("Details"), yeux = {}, pupilles = {}, sourcils = {}, oreilles = {}, queue = {}, mains = {}, cligne = 0, coup = 0, regardX = 0, regardY = 0, suite = 0 }
		local ou = { Oeil = f.yeux, Pupille = f.pupilles, Reflet = f.pupilles, Sourcil = f.sourcils, Oreille = f.oreilles, Pavillon = f.oreilles }
		local d = double:FindFirstChild("Details")
		for _, p in d and d:GetChildren() or {} do
			local vie = p:GetAttribute("Vie")
			local q = vie and assouplir(p)
			if q and ou[vie] then
				table.insert(ou[vie], q)
			elseif q then
				f.queue[tonumber(vie:sub(6))] = q -- « Queue3 »
			end
			local l = p.Name ~= "Meche" and p:FindFirstChildOfClass("WeldConstraint")
			if l and l.Part0 and l.Part0.Name:find("Hand") then -- le plan du Cerveau, le mégaphone du Chaos
				table.insert(f.mains, p)
			end
		end
		return f
	end
	local function chasseurVu(c) -- le corps du chasseur le plus proche de ce raton ; jamais en embuscade, sa peur le trahirait
		local mieux, distance = nil, 34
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
	local rayon = RaycastParams.new()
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
			if c.visage then
				UI.neutre(c.visage) -- trop loin pour être suivi : aucun morceau d'expression ne doit rester allumé
			end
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
		local vise = c.menace and c.menace.Parent and c.racine and versDegres(c.racine, c.menace.Position, c.cerf and 55 or 75)
		if vise and c.cerf and math.abs(vise) >= 55 then
			vise = nil -- derrière lui : il ne le voit pas
		end
		local de, repos = c.vers or c.cerf and c.guette or 0, c.cerf and c.ronde or 0 -- il part d'où il regardait, et il y revient : jamais d'à-coup
		c.vers = vise and de + (vise - de) * math.min(dt * (c.cerf and 2.6 or 7), 1) or c.vers and math.abs(c.vers - repos) > 1 and c.vers + (repos - c.vers) * math.min(dt * 5, 1) or nil
		if c.cerf then
			return
		end
		local f = c.visage or visage(double)
		c.visage = f
		local prises = c.joueur ~= nil and c.joueur:GetAttribute("Porte") ~= nil
		if prises ~= (f.prises or false) then -- il range ce qu'il tient pour porter le gros lot
			f.prises = prises
			for _, p in f.mains do
				p.LocalTransparencyModifier = prises and 1 or 0
			end
		end
		-- Paupières : un clin d'œil toutes les deux à six secondes, parfois double. La peur les garde grandes ouvertes.
		if t > f.cligne then
			f.coup = t
			f.cligne = t + (math.random() < 0.18 and 0.28 or 2 + math.random() * 4 + c.peur * 3)
		end
		local depuis = t - f.coup
		local etat = depuis < 0.05 and 0.45 or depuis < 0.12 and 0.1 or depuis < 0.17 and 0.5 or 1
		UI.humeur(f, c, t, dt, etat)
		-- Le regard saute d'un point à l'autre, ou reste collé au danger.
		if t > f.suite then
			f.suite = t + 0.5 + math.random() * 2.2
			f.versX, f.versY = (math.random() * 2 - 1) * 0.06, (math.random() * 2 - 1) * 0.035
			local x, y = c.peur > 0.3 and c.vers and -math.clamp(c.vers / 75, -1, 1) * 0.07 or f.versX, c.peur > 0.3 and 0 or f.versY
			if c.peur > 0.3 then
				f.suite = t + 0.12
			end
			if math.abs(x - f.regardX) + math.abs(y - f.regardY) > 0.008 then
				f.regardX, f.regardY = x, y
			end
		end
		-- Oreilles : un frémissement de temps en temps ; couchées quand il a peur.
		local frisson = t % 5.3
		frisson = frisson < 0.35 and math.sin(frisson / 0.35 * math.pi * 3) * 10 or 0
		local couche = math.round(c.peur * 38 + frisson)
		if couche ~= f.couche then
			f.couche = couche
			for _, q in f.oreilles do
				local pied = CFrame.new(q.c0.X, q.c0.Y - 0.25, q.c0.Z)
				q.l.C0 = pied * CFrame.Angles(rad(couche * 0.8), 0, rad(-q.cote * couche * 0.5)) * pied:Inverse() * q.c0
			end
		end
		-- Queue : elle ondule, bat au rythme de la course, et se hérisse.
		local racineQueue = f.queue[1]
		if racineQueue then
			local allure = math.clamp((c.v or 0) / 14, 0, 1)
			-- À l'arrêt elle pend ; un petit coup de temps en temps. En marche, elle suit les pas. La peur la raidit.
			local coup = (t + c.decale * 3) % 9
			coup = coup < 1.6 and math.sin(coup / 1.6 * math.pi) or 0
			local ample = (allure * 5 + (1 - allure) * coup * 8) * (1 - c.peur * 0.8)
			local temps = allure > 0.1 and (c.phase or 0) or t * 4
			f.ample = (f.ample or 0) + (ample - (f.ample or 0)) * 0.12
			local pied = CFrame.new(racineQueue.c0.Position)
			local retour = pied:Inverse()
			for k = 2, 7 do
				local q = f.queue[k]
				if q then
					local u = (k - 1) / 6
					q.l.C0 = pied * CFrame.Angles(rad((c.peur * 20 + allure * 9) * u), rad(math.sin(temps - k * 0.45) * f.ample * (0.5 + u)), 0) * retour * q.c0
				end
			end
			local gonfle = math.round(c.peur * 3) / 3
			if gonfle ~= f.gonfle then
				f.gonfle = gonfle
				for _, q in f.queue do
					q.p.Size = q.taille * V(1 + gonfle * 0.4, 1 + gonfle * 0.4, 1)
				end
			end
		end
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

	-- Le butin saute de sa place dans le sac. On garde une copie le temps que le serveur dise oui.
	local attente, attenteA = nil, 0
	function sens.saisir(objet)
		local m = Instance.new("Model")
		for _, p in objet:GetChildren() do
			if p:IsA("BasePart") then
				local q = p:Clone()
				for _, x in q:GetChildren() do -- ni attache ni lumière : la copie ne doit rien tirer derrière elle
					if not x:IsA("DataModelMesh") then
						x:Destroy()
					end
				end
				q.Anchored, q.CanCollide, q.CastShadow, q.Parent = true, false, false, m
			end
		end
		attente, attenteA = m, os.clock()
	end
	local dernierSac = ""
	joueur:GetAttributeChangedSignal("Sac"):Connect(function()
		local sac = joueur:GetAttribute("Sac") or ""
		local gagne = #sac > #dernierSac
		dernierSac = sac
		local pris = 0
		for _, b in sac:split("|") do
			pris += tonumber(b:split(":")[2]) or 0
		end
		sens.charge = math.min(pris / (joueur:GetAttribute("SacMax") or CONFIG.Places), 1)
		local m = attente
		attente = nil
		if not (gagne and m and os.clock() - attenteA < 2 and #m:GetChildren() > 0) then
			return
		end
		son(SONS.prise, 0.7)
		if UI.secousses then
			camera.FieldOfView -= 2.5
		end
		m.Parent = workspace
		local de, debut = m:GetPivot(), os.clock()
		task.spawn(function()
			while m.Parent do
				local u = (os.clock() - debut) / 0.3
				if u >= 1 then
					break
				end
				local vers = camera.CFrame * CFrame.new(0.9, -1.5, -1.2) * CFrame.Angles(0, u * 5, u * 3)
				local ici = de:Lerp(vers, u * u * (3 - 2 * u))
				m:PivotTo(ici + V(0, math.sin(u * math.pi) * 0.8, 0))
				m:ScaleTo(math.max(1 - u * 0.75, 0.05))
				RunService.RenderStepped:Wait()
			end
			m:Destroy()
		end)
	end)
	function EFFETS.chute(position) -- le gros lot vient de retomber
		local d = (position - camera.CFrame.Position).Magnitude
		if d < 70 and enPartie() then
			gerbe("mur", position)
			secousse = math.max(secousse, 0.9 * (1 - d / 40))
		end
	end

	-- Le gros lot : porté seul, il tangue devant le raton ; à deux, chacun tient un bout. Les copains le voient à travers les murs tant qu'il manque quelqu'un.
	local contour
	RunService.PreSimulation:Connect(function()
		local appel
		for _, objet in enPartie() and etiquettes:GetTagged("GrosLot") or {} do
			local lien, un, deux = objet:FindFirstChild("Lien"), objet:GetAttribute("Porteur1"), objet:GetAttribute("Porteur2")
			local a, b = un and Players:GetPlayerByUserId(un), deux and Players:GetPlayerByUserId(deux)
			local ha = a and a.Character and a.Character:FindFirstChild("HumanoidRootPart")
			local hb = b and b.Character and b.Character:FindFirstChild("HumanoidRootPart")
			if lien and ha then
				local bas, t = objet.Size.Y / 2 - CONFIG.GrosLot.sol, os.clock()
				local v = ha.AssemblyLinearVelocity
				local marche = math.min(V(v.X, 0, v.Z).Magnitude / 8, 1)
				local tangue = CFrame.new(0, math.abs(math.sin(t * 6)) * 0.12 * marche, 0) * CFrame.Angles(math.sin(t * 6) * 0.025 * marche, 0, math.sin(t * 3) * (hb and 0.03 or 0.07) * marche)
				local ecart = hb and (hb.Position - ha.Position) * V(1, 0, 1)
				if ecart and ecart.Magnitude > 1 then
					local milieu = (ha.Position + hb.Position) / 2 + V(0, bas, 0)
					lien.C0 = ha.CFrame:ToObjectSpace(CFrame.lookAt(milieu, milieu + ecart:Cross(V(0, 1, 0))) * tangue)
				else
					lien.C0 = CFrame.new(0, bas, -objet.Size.Z / 2 - 1.4) * tangue
				end
			end
			if un and not deux and un ~= joueur.UserId and role() == "intrus" and joueur:GetAttribute("Statut") == "actif" then
				appel = objet
			end
		end
		if appel and not contour then
			contour = Instance.new("Highlight")
			contour.Name, contour.DepthMode, contour.FillTransparency, contour.OutlineColor, contour.Parent = "Appel", Enum.HighlightDepthMode.AlwaysOnTop, 0.85, JAUNE, scene
			contour.FillColor = JAUNE
		end
		if contour then
			contour.Adornee, contour.Enabled = appel, appel ~= nil
		end
	end)
end

-- Le mur de télés de la décharge grésille.
task.spawn(function()
	while true do
		for _, t in not enPartie() and game:GetService("CollectionService"):GetTagged("Tele") or {} do
			t.Transparency = math.random() < 0.15 and 0.75 or 0
		end
		task.wait(0.12)
	end
end)
basculer()
