-- À lancer dans Studio (mode Edit) : fabrique les cinq corps cubiques de Trash Bandits dans ServerStorage.Modeles
-- Matières, cou du cerf et rotules sont retouchés au lancement par `retoucher` (script Maison).
-- (CorpsCarry, CorpsSneak, CorpsBrain, CorpsChaos, CorpsChasseur).
local Modeles = game.ServerStorage.Modeles
local V, rad, Mat = Vector3.new, math.rad, Enum.Material
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local FOURRURE, SOMBRE, BLANC, NOIR = rgb(128, 120, 140), rgb(84, 78, 96), rgb(232, 228, 238), rgb(26, 23, 32)
local NEZ_AVANT = CFrame.Angles(0, rad(90), 0)

-- Corps R15 cubique de Roblox, avec articulations animées (AnimationConstraint) et rotules (corps mou).
local function squelette(nom, echelles)
	local m = game.Players:CreateHumanoidModelFromDescriptionAsync(Instance.new("HumanoidDescription"), Enum.HumanoidRigType.R15)
	m.Name = nom
	m.HumanoidRootPart.CFrame = CFrame.new(0, 60, 0)
	m.PrimaryPart = m.HumanoidRootPart
	m.Humanoid:Destroy()
	for _, d in m:GetDescendants() do
		if d:IsA("LuaSourceContainer") or d:IsA("Decal") or d:IsA("Accessory") or d:IsA("CharacterAppearance") or d:IsA("WrapTarget") or d:IsA("FaceControls") or d:IsA("SurfaceAppearance") then
			d:Destroy()
		end
	end
	for membre, e in echelles do
		for _, p in m:GetChildren() do
			if p:IsA("MeshPart") and p.Name:find(membre) then
				p.Size *= e
				for _, a in p:GetChildren() do
					if a:IsA("Attachment") then a.Position *= e end
				end
			end
		end
	end
	-- Chaque liaison redevient une articulation animée doublée d'une rotule.
	local liens = {}
	for _, d in m:GetDescendants() do
		if d:IsA("Motor6D") and d.Part0 and d.Part1 then
			table.insert(liens, { d.Name, d.Part0, d.Part1, d.Part0:FindFirstChild(d.Name .. "RigAttachment"), d.Part1:FindFirstChild(d.Name .. "RigAttachment") })
		elseif d:IsA("AnimationConstraint") then
			table.insert(liens, { d.Name, d.Attachment0.Parent, d.Attachment1.Parent, d.Attachment0, d.Attachment1 })
		end
	end
	for _, d in m:GetDescendants() do
		if d:IsA("Motor6D") or d:IsA("Constraint") or d:IsA("NoCollisionConstraint") then d:Destroy() end
	end
	local place = { [m.HumanoidRootPart] = true }
	for _ = 1, 6 do
		for _, l in liens do
			if place[l[2]] and not place[l[3]] then
				l[3].CFrame = l[4].WorldCFrame * l[5].CFrame:Inverse()
				place[l[3]] = true
			end
		end
	end
	for _, l in liens do
		local a = Instance.new("AnimationConstraint")
		a.IsKinematic = true
		a.Name, a.Attachment0, a.Attachment1, a.Parent = l[1], l[4], l[5], l[3]
		if l[1] ~= "Root" then
			local b = Instance.new("BallSocketConstraint")
			b.Name, b.Attachment0, b.Attachment1 = l[1] .. "BallSocket", l[4], l[5]
			b.LimitsEnabled, b.TwistLimitsEnabled = true, true
			b.UpperAngle = (l[1]:find("Knee") or l[1]:find("Elbow") or l[1]:find("Neck")) and 45 or 80
			b.TwistLowerAngle, b.TwistUpperAngle, b.Parent = -40, 40, l[3]
		end
	end
	local c = Instance.new("AnimationController")
	Instance.new("Animator").Parent = c
	c.Parent = m
	local d = Instance.new("Folder")
	d.Name, d.Parent = "Details", m
	for _, p in m:GetChildren() do
		if p:IsA("BasePart") then p.Material = Mat.SmoothPlastic end
		if p:IsA("MeshPart") then p.TextureID = "" end
	end
	return m, d, #liens
end
local function teindre(m, regles)
	for _, p in m:GetChildren() do
		for _, r in regles do
			if p:IsA("BasePart") and p.Name:find(r[1]) then p.Color = r[2] end
		end
	end
end
local function outil(m, d)
	return function(membre, taille, cf, couleur, materiau, forme)
		local p = Instance.new(forme == "coin" and "WedgePart" or "Part")
		if forme == "cyl" then p.Shape = Enum.PartType.Cylinder elseif forme == "boule" then p.Shape = Enum.PartType.Ball end
		p.Size, p.Color, p.Material = taille, couleur, materiau or Mat.SmoothPlastic
		p.CFrame = m[membre].CFrame * cf
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = m[membre], p, p
		p.Parent = d
		return p
	end
end
-- sommet : hauteur du crâne au-dessus du centre de la tête (chapeaux). Les zones marquées se repeignent avec les skins.
local function finir(m, d, hauteur, sommet)
	local function bornes()
		local b, h = math.huge, -math.huge
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" and p.Name ~= "Bois" then
				local y = p.ExtentsCFrame.Position.Y
				b, h = math.min(b, y - p.ExtentsSize.Y / 2), math.max(h, y + p.ExtentsSize.Y / 2)
			end
		end
		return b, h
	end
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
			p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
			if p.Parent == d then p.CastShadow = p.Size.Magnitude > 1.2 end
		end
	end
	local b, h = bornes()
	m:ScaleTo(hauteur / (h - b))
	m:PivotTo(CFrame.new(0, 60, 0))
	b = bornes()
	m:SetAttribute("Bas", 60 - b)
	m:SetAttribute("Avance", 0)
	m:SetAttribute("Sommet", sommet * m:GetScale())
	m:SetAttribute("Echelle", m:GetScale())
	m:SetAttribute("Queue", true)
	m.HumanoidRootPart.Transparency = 1
	local ancien = Modeles:FindFirstChild(m.Name)
	if ancien then ancien:Destroy() end
	m.Parent = Modeles
end

-- Grosse tête à facettes : masque noir, sourcils blancs, joues en pointe, oreilles bordées de blanc.
local function teteRaton(m, poser, fourrure)
	m.Head.Transparency = 1
	local function t(taille, x, y, z, couleur, rot, forme, materiau)
		return poser("Head", taille, CFrame.new(x, y + 0.35, z) * (rot or CFrame.identity), couleur, materiau, forme)
	end
	t(V(2, 1.5, 1.6), 0, 0, 0, fourrure)
	t(V(1.6, 0.3, 1.3), 0, 0.88, 0.02, fourrure)
	t(V(1.7, 0.3, 1.3), 0, -0.86, 0, BLANC)
	t(V(0.34, 0.75, 0.16), 0, 0.56, -0.82, SOMBRE)
	for _, c in { -1, 1 } do
		t(V(0.95, 0.24, 0.2), c * 0.53, 0.5, -0.8, BLANC, CFrame.Angles(0, 0, rad(c * -13)))
		t(V(0.98, 0.62, 0.2), c * 0.52, 0.08, -0.81, NOIR, CFrame.Angles(0, 0, rad(c * -13)))
		t(V(0.34, 0.36, 0.1), c * 0.46, 0.12, -0.91, rgb(250, 250, 250))
		t(V(0.18, 0.24, 0.1), c * 0.42, 0.1, -0.95, NOIR)
		t(V(0.07, 0.08, 0.04), c * 0.38, 0.17, -1.01, rgb(255, 255, 255), nil, nil, Mat.Neon)
		t(V(0.5, 0.75, 1.1), c * 1.08, -0.3, 0.1, BLANC, CFrame.Angles(0, 0, rad(c * 24)))
		t(V(0.4, 0.4, 0.9), c * 1.24, -0.62, 0.15, fourrure, CFrame.Angles(0, 0, rad(c * 40)))
		t(V(0.62, 0.66, 0.4), c * 0.72, 1.1, 0.1, SOMBRE, CFrame.Angles(0, 0, rad(c * -14)))
		t(V(0.36, 0.42, 0.1), c * 0.72, 1.06, -0.14, BLANC, CFrame.Angles(0, 0, rad(c * -14)))
	end
	t(V(0.9, 0.56, 0.7), 0, -0.42, -0.98, BLANC)
	t(V(0.7, 0.2, 0.5), 0, -0.1, -0.95, fourrure)
	t(V(0.36, 0.24, 0.2), 0, -0.2, -1.36, NOIR)
	t(V(0.44, 0.07, 0.06), 0, -0.56, -1.34, NOIR)
end
local function queue(poser, m, fourrure)
	local y, z, a = -0.15, m.LowerTorso.Size.Z / 2 + 0.2, 0
	for k = 0, 6 do
		local e = k == 6 and 0.55 or k == 0 and 0.6 or 0.85
		poser("LowerTorso", V(e, e, 0.52), CFrame.new(0, y, z) * CFrame.Angles(rad(a), 0, 0), k % 2 == 0 and fourrure or NOIR)
		z += 0.47 * math.cos(rad(a))
		y -= 0.47 * math.sin(rad(a))
		a = 26 - k * 13
	end
end
local function raton(nom, hauteur, fourrure, echelles)
	local m, d, n = squelette(nom, echelles)
	local poser = outil(m, d)
	teindre(m, { { "UpperTorso", fourrure:Lerp(BLANC, 0.5) }, { "UpperArm", fourrure:Lerp(BLANC, 0.4) }, { "LowerArm", NOIR }, { "Hand", NOIR }, { "LowerTorso", NOIR }, { "Leg", NOIR }, { "Foot", rgb(16, 14, 20) } })
	local ut = m.UpperTorso.Size
	poser("UpperTorso", V(ut.X * 0.62, ut.Y * 0.92, 0.12), CFrame.new(0, 0, -ut.Z / 2), BLANC)
	for _, c in { -1, 1 } do -- touffes d'épaules
		poser("UpperTorso", V(0.5, 0.36, ut.Z * 1.06), CFrame.new(c * ut.X * 0.42, ut.Y * 0.47, 0) * CFrame.Angles(0, 0, rad(c * -18)), fourrure)
	end
	teteRaton(m, poser, fourrure)
	queue(poser, m, fourrure)
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p:SetAttribute("Pelage", p.Color == fourrure and 0 or p.Name == "UpperTorso" and 0.5 or p.Name:find("UpperArm") and 0.4 or nil)
		end
	end
	return m, d, poser, n
end

local o = {}
do -- LE COSTAUD : large, casquette, énorme sac de butin
	local m, d, poser, n = raton("CorpsCarry", 5.7, FOURRURE, { Torso = V(1.28, 1, 1.25), UpperArm = V(1.3, 1, 1.25), LowerArm = V(1.35, 1, 1.35), Hand = V(1.3, 1, 1.3), Leg = V(1.2, 0.72, 1.2) })
	table.insert(o, "liaisons " .. n)
	local toile, ut = rgb(150, 98, 54), m.UpperTorso.Size
	poser("Head", V(2.1, 0.5, 1.8), CFrame.new(0, 1.34, 0.05), NOIR)
	poser("Head", V(1.7, 0.14, 0.8), CFrame.new(0, 1.16, -1.1), NOIR)
	poser("UpperTorso", V(2.5, 2.3, 1.7), CFrame.new(0, 0.05, ut.Z / 2 + 0.95), toile)
	poser("UpperTorso", V(2.1, 2.7, 1.4), CFrame.new(0, 0.05, ut.Z / 2 + 0.95), toile:Lerp(NOIR, 0.12))
	poser("UpperTorso", V(0.8, 0.6, 0.8), CFrame.new(0, 1.6, ut.Z / 2 + 0.8), toile)
	poser("UpperTorso", V(1, 0.18, 1), CFrame.new(0, 1.4, ut.Z / 2 + 0.8), rgb(84, 52, 30))
	for _, b in { { 0.85, 0.22, 0.5 }, { 0.85, 0.22, 0 }, { 0.85, 0.22, -0.5 }, { 0.22, 0.6, 0.27, 0.31 }, { 0.22, 0.6, -0.27, -0.31 }, { 0.16, 1.6, 0 } } do -- le « $ » du sac
		poser("UpperTorso", V(b[1], b[2], 0.1), CFrame.new(b[4] or 0, b[3], ut.Z / 2 + 1.84), NOIR)
	end
	for _, c in { -1, 1 } do
		poser("UpperTorso", V(0.24, ut.Y * 1.02, 0.1), CFrame.new(c * ut.X * 0.33, 0, -ut.Z / 2 - 0.08), rgb(84, 52, 30))
	end
	finir(m, d, 5.7, 1.98)
end
do -- L'OMBRE : fine, pelage sombre, lunettes noires
	local m, d, poser = raton("CorpsSneak", 5.3, rgb(96, 92, 112), { Torso = V(0.86, 0.95, 0.9), Arm = V(0.85, 1.05, 0.85), Hand = V(0.9, 1, 0.9), Leg = V(0.85, 0.85, 0.85) })
	for _, c in { -1, 1 } do
		poser("Head", V(0.92, 0.5, 0.14), CFrame.new(c * 0.5, 0.48, -1), rgb(10, 10, 14), Mat.Glass)
		poser("Head", V(0.3, 0.06, 0.04), CFrame.new(c * 0.5 - 0.15, 0.6, -1.08) * CFrame.Angles(0, 0, rad(-28)), rgb(150, 140, 190), Mat.Neon)
		poser("Head", V(0.1, 0.14, 1.1), CFrame.new(c * 1.03, 0.55, -0.5), rgb(10, 10, 14))
	end
	poser("Head", V(0.3, 0.12, 0.14), CFrame.new(0, 0.6, -1), rgb(10, 10, 14))
	finir(m, d, 5.3, 1.42)
end
do -- LE CERVEAU : lunettes d'aviateur, plan de la maison dans la main
	local m, d, poser = raton("CorpsBrain", 5.4, rgb(140, 128, 138), { Torso = V(0.95, 1, 0.95), Leg = V(0.95, 0.8, 0.95) })
	poser("Head", V(2.1, 0.24, 1.7), CFrame.new(0, 1, 0), rgb(60, 44, 36), Mat.Leather)
	for _, c in { -1, 1 } do
		poser("Head", V(0.24, 0.8, 0.8), CFrame.new(c * 0.46, 1.06, -0.9) * NEZ_AVANT, rgb(70, 62, 74), Mat.Metal, "cyl")
		poser("Head", V(0.26, 0.56, 0.56), CFrame.new(c * 0.46, 1.06, -0.93) * NEZ_AVANT, rgb(150, 110, 240), Mat.Glass, "cyl")
	end
	local mh = m.RightHand.Size
	for k, dx in { -0.42, 0.42 } do
		poser("RightHand", V(0.86, 0.05, 1.2), CFrame.new(dx, -mh.Y * 0.5, -0.6) * CFrame.Angles(rad(35), 0, rad(k == 1 and 12 or -12)), rgb(244, 208, 128), Mat.SmoothPlastic)
	end
	for _, l in { { 0.5, 0.05, -0.4 }, { 0.05, 0.6, 0.2 }, { 0.4, 0.05, 0.42 } } do
		poser("RightHand", V(l[1], 0.06, l[2]), CFrame.new(l[3], -mh.Y * 0.5 + 0.02, -0.6) * CFrame.Angles(rad(35), 0, 0), rgb(150, 84, 30))
	end
	finir(m, d, 5.4, 1.42)
end
do -- LE CHAOS : petit, casquette rouge, mégaphone
	local m, d, poser = raton("CorpsChaos", 4.8, rgb(176, 168, 182), { Torso = V(1, 0.88, 1), Leg = V(1, 0.68, 1), Arm = V(1, 0.92, 1) })
	poser("Head", V(2.16, 0.62, 1.84), CFrame.new(0, 1.3, 0.05), rgb(196, 24, 34))
	poser("Head", V(1.7, 0.4, 1.4), CFrame.new(0, 1.7, 0.05), rgb(196, 24, 34))
	poser("Head", V(1.7, 0.14, 0.9), CFrame.new(0, 1.08, -1.2), rgb(150, 14, 26))
	poser("Head", V(0.7, 0.5, 0.08), CFrame.new(0, 1.42, -0.9), BLANC)
	local y = -m.RightHand.Size.Y * 0.4
	for k, t in { 0.4, 0.62, 0.9, 1.25 } do
		poser("RightHand", V(0.36, t, t), CFrame.new(0, y, -0.1 - k * 0.34) * NEZ_AVANT, k == 4 and rgb(196, 24, 34) or BLANC, nil, "cyl")
	end
	poser("RightHand", V(0.06, 1, 1), CFrame.new(0, y, -1.65) * NEZ_AVANT, rgb(40, 34, 46), nil, "cyl")
	finir(m, d, 4.8, 2.26)
end
do -- LE CERF : deux mètres cinquante, chemise à carreaux, yeux de braise
	local m, d = squelette("CorpsChasseur", { UpperTorso = V(1.18, 1.12, 1.1), LowerTorso = V(1.02, 1, 1), UpperArm = V(1.1, 1.15, 1.1), LowerArm = V(1.05, 1.22, 1.05), Hand = V(1.2, 1.25, 1.2), Leg = V(1, 1.1, 1) })
	local poser = outil(m, d)
	local ROUGE, TOILE = rgb(126, 18, 26), rgb(28, 20, 26)
	teindre(m, { { "UpperTorso", ROUGE }, { "Arm", ROUGE }, { "Hand", rgb(44, 28, 26) }, { "LowerTorso", TOILE }, { "Leg", TOILE }, { "Foot", rgb(18, 13, 14) } })
	m.Head.Transparency = 1
	-- Carreaux : bandes sombres en relief, tout autour de chaque morceau de chemise.
	local function carreaux(membre, nx, ny)
		local s = m[membre].Size
		for k = 1, nx do
			local x = (k - (nx + 1) / 2) * s.X / nx
			poser(membre, V(s.X / nx * 0.36, s.Y * 1.002, s.Z * 1.03), CFrame.new(x, 0, 0), rgb(54, 10, 18))
		end
		for k = 1, ny do
			local y = (k - (ny + 1) / 2) * s.Y / ny
			poser(membre, V(s.X * 1.03, s.Y / ny * 0.34, s.Z * 1.045), CFrame.new(0, y, 0), rgb(34, 10, 16))
		end
	end
	carreaux("UpperTorso", 4, 4)
	for _, c in { "Left", "Right" } do
		carreaux(c .. "UpperArm", 2, 3)
		carreaux(c .. "LowerArm", 2, 2)
		local mh = m[c .. "Hand"].Size
		for k = -1, 1 do
			poser(c .. "Hand", V(0.16, 0.5, 0.18), CFrame.new(0, -mh.Y / 2 - 0.16, k * mh.Z * 0.32) * CFrame.Angles(rad(180), 0, 0), NOIR, nil, "coin")
		end
	end
	local ut, lt = m.UpperTorso.Size, m.LowerTorso.Size
	for _, c in { -1, 1 } do -- bretelles
		poser("UpperTorso", V(0.26, ut.Y * 1.03, ut.Z * 1.09), CFrame.new(c * ut.X * 0.27, 0, 0), rgb(20, 15, 20), Mat.Leather)
	end
	poser("LowerTorso", V(lt.X * 1.05, 0.34, lt.Z * 1.08), CFrame.new(0, lt.Y * 0.2, 0), rgb(64, 38, 26), Mat.Leather)
	poser("LowerTorso", V(0.44, 0.42, 0.1), CFrame.new(0, lt.Y * 0.2, -lt.Z * 0.56), rgb(180, 134, 60), Mat.Metal)
	-- Encolure de fourrure, puis la tête de cerf à facettes.
	local PELAGE = rgb(92, 58, 42)
	for k = 0, 11 do
		local a = rad(k * 30)
		poser("UpperTorso", V(0.5, 0.75, 0.34), CFrame.new(math.sin(a) * 0.75, ut.Y / 2 + 0.05, math.cos(a) * 0.52) * CFrame.Angles(0, a, 0) * CFrame.Angles(rad(-24), 0, 0), PELAGE:Lerp(NOIR, k % 2 * 0.35))
	end
	local cerf = Modeles.TeteCerf:Clone()
	cerf:ScaleTo(cerf:GetScale() * 1.25)
	cerf:PivotTo(m.Head.CFrame * CFrame.new(0, 1.25, -0.25) * CFrame.Angles(rad(-4), 0, 0))
	for _, p in cerf:GetChildren() do
		if p:IsA("BasePart") then
			for _, x in p:GetChildren() do
				if x:IsA("SurfaceAppearance") or x:IsA("Decal") then x:Destroy() end
			end
			if p:IsA("MeshPart") then p.TextureID = "" end
			local bois = p.Name:find("Antler") ~= nil
			p.Material = Mat.SmoothPlastic
			p.Color = bois and rgb(104, 62, 44) or p.Name == "Muzzle" and rgb(66, 42, 34) or (p.Name == "Nose") and NOIR or PELAGE
			if p.Name == "Eyes" then
				p.Material, p.Color = Mat.Neon, rgb(255, 26, 34)
				local l = Instance.new("PointLight")
				l.Color, l.Range, l.Brightness, l.Parent = rgb(255, 30, 40), 14, 1.6, p
			elseif bois then
				p.Name = "Bois"
			end
			local w = Instance.new("WeldConstraint")
			w.Part0, w.Part1, w.Parent = m.Head, p, p
			p.Parent = d
		end
	end
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			local r, v, b = p.Color.R * 255, p.Color.G * 255, p.Color.B * 255
			p:SetAttribute("Chemise", r > 120 and v < 30 and p.Material ~= Mat.Neon and 0 or r > 30 and r < 60 and v < 12 and 0.6 or nil)
			p:SetAttribute("Pelage", p.Color == PELAGE and 0 or math.abs(b - 42) < 14 and v > 40 and v < 60 and p.Name == "Part" and 0.01 or nil)
		end
	end
	finir(m, d, 7.4, 2.1)
end

local vu = workspace:FindFirstChild("Expo")
if vu then vu:Destroy() end
vu = Instance.new("Folder")
vu.Name, vu.Parent = "Expo", workspace
for k, nom in { "CorpsCarry", "CorpsSneak", "CorpsBrain", "CorpsChaos", "CorpsChasseur" } do
	local c = Modeles[nom]:Clone()
	for _, p in c:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true end end
	c:PivotTo(CFrame.new(300 - k * 4.6, 60 + c:GetAttribute("Bas"), 300) * CFrame.Angles(0, rad(k == 5 and 0 or -14), 0))
	c.Parent = vu
end
return table.concat(o, ", ") .. " ok"
