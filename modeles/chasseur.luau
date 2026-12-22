-- À lancer dans Studio (mode Edit) : fabrique ServerStorage.Modeles.CorpsChasseur, le wendigo en veste rouge.
local M = game.ServerStorage.Modeles
local V, rad = Vector3.new, math.rad
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local Mat = Enum.Material
local m = M.RigChasseur:Clone()
m.Name = "CorpsChasseur"
m.Humanoid:Destroy()
for _, x in m:GetDescendants() do
	if x:IsA("LuaSourceContainer") or x:IsA("WrapTarget") or x:IsA("FaceControls") or x:IsA("Decal") then x:Destroy() end
end
local controleur = Instance.new("AnimationController")
Instance.new("Animator").Parent = controleur
controleur.Parent = m
m.PrimaryPart = m.HumanoidRootPart
m.HumanoidRootPart.PivotOffset = CFrame.identity

-- Silhouette de wendigo : bras et jambes trop longs, taille creusée, épaules larges.
local ETIRE = { UpperArm = V(0.92, 1.38, 0.92), LowerArm = V(0.85, 1.5, 0.85), Hand = V(1.25, 1.35, 1.2), UpperLeg = V(0.9, 1.12, 0.9), LowerLeg = V(0.85, 1.2, 0.85), LowerTorso = V(0.9, 1, 0.85) }
for _, p in m:GetChildren() do
	if p:IsA("MeshPart") then
		for nom, e in ETIRE do
			if p.Name:find(nom) then
				p.Size *= e
				for _, a in p:GetChildren() do
					if a:IsA("Attachment") then a.Position *= e end
				end
			end
		end
	end
end
-- On replace chaque membre au bout du précédent.
local faits = { [m.HumanoidRootPart] = true }
m.HumanoidRootPart.CFrame = CFrame.new(0, 60, 0)
for _ = 1, 8 do
	for _, j in m:GetDescendants() do
		if j:IsA("AnimationConstraint") then
			local a, b = j.Attachment0, j.Attachment1
			if faits[a.Parent] and not faits[b.Parent] then
				b.Parent.CFrame = a.WorldCFrame * b.CFrame:Inverse()
				faits[b.Parent] = true
			elseif faits[b.Parent] and not faits[a.Parent] then
				a.Parent.CFrame = b.WorldCFrame * a.CFrame:Inverse()
				faits[a.Parent] = true
			end
		end
	end
end
m.Head.Transparency = 1
for _, p in m:GetChildren() do -- chair grise, toile sale, bottes boueuses
	if p:IsA("MeshPart") then
		local teinte = p.Name:find("Hand") and rgb(92, 78, 70) or p.Name:find("Leg") and rgb(120, 104, 90) or p.Name:find("Foot") and rgb(96, 74, 64) or rgb(176, 150, 142)
		p.Color = teinte
		local sa = p:FindFirstChildWhichIsA("SurfaceAppearance")
		if sa then sa.Color = teinte elseif p.Name:find("Hand") then p.TextureID, p.Material = "", Mat.Slate end
	end
end

local d = Instance.new("Folder")
d.Name = "Details"
d.Parent = m
local function poser(membre, taille, cf, couleur, materiau, forme)
	local p
	if forme == "coin" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		p.Shape = forme == "cyl" and Enum.PartType.Cylinder or Enum.PartType.Block
		if forme == "boule" then Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere end
	end
	p.Size, p.Color, p.Material, p.CFrame = taille, couleur, materiau or Mat.SmoothPlastic, m[membre].CFrame * cf
	local w = Instance.new("WeldConstraint")
	w.Part0, w.Part1, w.Parent = m[membre], p, p
	p.Parent = d
	return p
end
local OS_, NOIR_, SANG_, LAITON_, CUIR_ = rgb(196, 182, 152), rgb(24, 19, 18), rgb(96, 6, 10), rgb(178, 132, 58), rgb(58, 36, 26)
local function r(a, b) return a + math.random() * (b - a) end
math.randomseed(7)

-- Tête de cerf réaliste, encolure et mâchoire.
local cerf = M.TeteCerf:Clone()
cerf:ScaleTo(cerf:GetScale() * 1.12)
cerf:PivotTo(m.Head.CFrame * CFrame.new(0, 1.15, -0.32) * CFrame.Angles(rad(-6), 0, 0))
for _, p in cerf:GetChildren() do
	if p:IsA("BasePart") then
		if p.Name == "Eyes" then
			p.Material, p.Color = Mat.Neon, rgb(255, 18, 8)
			local l = Instance.new("PointLight")
			l.Color, l.Range, l.Brightness, l.Parent = rgb(255, 40, 24), 13, 1.5, p
		end
		local w = Instance.new("WeldConstraint")
		w.Part0, w.Part1, w.Parent = m.Head, p, p
		p.Parent = d
	end
end
local museau, machoire = d:FindFirstChild("Muzzle"), d:FindFirstChild("Jaw")
local function surTete(monde, taille, couleur, materiau, forme) return poser("Head", taille, m.Head.CFrame:Inverse() * monde, couleur, materiau, forme) end
if museau and machoire then
	local avant = machoire.Position.Z - machoire.Size.Z / 2
	for k = 0, 5 do -- crocs qui dépassent
		for _, c in { -1, 1 } do
			local h = k == 0 and 0.3 or 0.17
			surTete(CFrame.new(c * (0.07 + k * 0.03), machoire.Position.Y + machoire.Size.Y * 0.12 - h * 0.3, avant + 0.1 + k * 0.12) * CFrame.Angles(rad(180), 0, 0), V(0.05, h, 0.07), OS_, Mat.SmoothPlastic, "coin")
		end
	end
	for k = 1, 5 do -- bave de sang
		surTete(CFrame.new(r(-0.14, 0.14), machoire.Position.Y - machoire.Size.Y / 2 - r(0.05, 0.22), avant + r(0.05, 0.4)), V(0.05, r(0.2, 0.5), 0.05), SANG_, Mat.Glass, "boule")
	end
end
-- Lambeaux et ficelles pendus aux bois, avec une clochette et un petit os.
for _, nom in { "RAntler", "LAntler" } do
	local b = d:FindFirstChild(nom)
	if b then
		b.Color = rgb(150, 132, 104)
		for k = 1, 4 do
			local l = r(0.5, 1.2)
			surTete(CFrame.new(b.Position + V(((k - 2.5) * 0.13) * b.Size.X, b.Size.Y * 0.02 - l / 2, 0)) * CFrame.Angles(0, r(0, 3), rad(r(-8, 8))), V(k % 2 == 0 and 0.03 or 0.13, l, 0.03), k % 2 == 0 and rgb(120, 100, 76) or rgb(70, 26, 22), Mat.Fabric, "boule")
		end
	end
end
local ut, lt = m.UpperTorso.Size, m.LowerTorso.Size
local cou = m.UpperTorso.CFrame:ToObjectSpace(m.Head.CFrame).Position + V(0, -0.62, 0)
-- Col et crinière : des dizaines de mèches rêches.
for rang = 0, 5 do
	for k = 1, 22 do
		local a = k / 18 * math.pi * 2 + rang * 0.17
		local rayon = 0.4 + rang * 0.12
		local l = r(0.45, 0.8)
		local cf = CFrame.new(cou + V(math.sin(a) * rayon, 0.34 - rang * 0.13, math.cos(a) * rayon * 0.85)) * CFrame.Angles(0, a, 0) * CFrame.Angles(rad(-38 + rang * 5 + r(-14, 14)), 0, rad(r(-22, 22)))
		poser("UpperTorso", V(r(0.1, 0.18), l, 0.09), cf, rgb(30, 22, 19):Lerp(rgb(92, 72, 58), math.random()), Mat.Fabric, "boule")
	end
end
-- Cage thoracique à nu dans l'ouverture de la veste.
local devant = -ut.Z / 2 + 0.33
poser("UpperTorso", V(0.13, 1.15, 0.1), CFrame.new(cou.X, cou.Y - 1.05, devant - 0.06), OS_, Mat.Slate)
for k = 0, 5 do
	for _, c in { -1, 1 } do
		local y = cou.Y - 0.62 - k * 0.19
		for s = 0, 2 do -- chaque côte se courbe en trois morceaux
			local a = s * 0.42
			poser("UpperTorso", V(0.2, 0.075, 0.09), CFrame.new(c * (0.12 + s * 0.15), y - s * 0.035, devant - 0.05 + s * s * 0.035) * CFrame.Angles(0, c * -a * 0.8, rad(c * -14)), OS_:Lerp(rgb(110, 60, 50), s / 4), Mat.Slate)
		end
	end
end
-- Cartouchière en travers, douilles de laiton.
for k = 0, 13 do
	local u = k / 13
	local x = -0.72 + u * 1.44
	local cf = CFrame.new(x, cou.Y - 0.45 - u * 1.55, devant - 0.12 + x * x * 0.3) * CFrame.Angles(0, -x * 0.5, rad(-47))
	poser("UpperTorso", V(0.17, 0.24, 0.05), cf, CUIR_, Mat.Leather)
	if k % 2 == 0 then
		poser("UpperTorso", V(0.3, 0.1, 0.1), cf * CFrame.new(0, 0, -0.06) * CFrame.Angles(0, 0, rad(90)), LAITON_, Mat.Metal, "cyl")
	end
end
-- Éclaboussures sèches sur la veste.
for k = 1, 12 do
	poser("UpperTorso", V(r(0.1, 0.34), r(0.12, 0.6), 0.05), CFrame.new(r(-0.7, 0.7), cou.Y - r(0.6, 2.3), devant - 0.02), SANG_, Mat.Fabric, "boule")
end
-- Pans de manteau déchirés, tout autour des hanches.
for k = 0, 15 do
	local a = rad(38 + k * 284 / 15)
	local l = r(1.3, 2.5)
	local cf = CFrame.new(-math.sin(a) * lt.X * 0.5, -0.1 - l / 2, -math.cos(a) * lt.Z * 0.58) * CFrame.Angles(0, a, 0) * CFrame.Angles(rad(7), 0, rad(r(-4, 4)))
	local teinte = rgb(98, 36, 26):Lerp(rgb(40, 20, 18), math.random() * 0.8)
	poser("LowerTorso", V(0.36, l * 0.6, 0.06), cf * CFrame.new(0, l * 0.2, 0), teinte, Mat.Fabric)
	poser("LowerTorso", V(0.06, l * 0.4, 0.36), cf * CFrame.new(0, -l * 0.3, 0) * CFrame.Angles(0, rad(k % 2 == 0 and 90 or -90), rad(180)), teinte, Mat.Fabric, "coin")
end
-- Ses trophées à la ceinture : deux queues de raton, un crâne, un trousseau.
for i, c in { -1, 1 } do
	for k = 0, 7 do
		local e = 0.32 * math.sin(0.6 + k / 7 * 2.3) + 0.06
		poser("LowerTorso", V(e, 0.24, e), CFrame.new(c * lt.X * 0.5, -0.1 - k * 0.19, -lt.Z * 0.42 + i * 0.1), k % 2 == 0 and rgb(88, 80, 74) or NOIR_, Mat.Fabric, "boule")
	end
end
poser("LowerTorso", V(0.36, 0.32, 0.36), CFrame.new(0.2, -0.22, -lt.Z * 0.62), OS_, Mat.Slate, "boule")
poser("LowerTorso", V(0.18, 0.16, 0.24), CFrame.new(0.2, -0.32, -lt.Z * 0.62 - 0.18), OS_, Mat.Slate)
for _, c in { -1, 1 } do poser("LowerTorso", V(0.09, 0.1, 0.05), CFrame.new(0.2 + c * 0.09, -0.21, -lt.Z * 0.62 - 0.17), NOIR_, Mat.SmoothPlastic, "boule") end
-- Griffes longues et noires ; bandes sales aux avant-bras.
for _, cote in { "Left", "Right" } do
	local main, bras = m[cote .. "Hand"].Size, m[cote .. "LowerArm"].Size
	for k = 0, 3 do
		poser(cote .. "Hand", V(0.07, 0.62, 0.1), CFrame.new(0, -main.Y * 0.5 - 0.16, (k - 1.5) * main.Z * 0.23) * CFrame.Angles(rad(180 + (k - 1.5) * 7), 0, 0), NOIR_, Mat.Slate, "coin")
	end
	for k = 0, 5 do
		poser(cote .. "LowerArm", V(0.13, bras.X * 1.12, bras.Z * 1.12), CFrame.new(0, bras.Y * (0.05 - k * 0.09), 0) * CFrame.Angles(0, 0, rad(90 + r(-13, 13))), rgb(116, 100, 80):Lerp(k % 3 == 0 and SANG_ or rgb(70, 58, 46), 0.45), Mat.Fabric, "cyl")
	end
end

local function hauteurs()
	local b, h = math.huge, -math.huge
	for _, p in m:GetChildren() do
		if p:IsA("MeshPart") then b, h = math.min(b, p.Position.Y - p.Size.Y / 2), math.max(h, p.Position.Y + p.Size.Y / 2) end
	end
	return b, h
end
for _, p in m:GetDescendants() do
	if p:IsA("BasePart") then
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = false, false, false, false, true
		if p.Parent == d then p.CastShadow = p.Size.Magnitude > 0.9 end
	end
end
m:ScaleTo(1.16)
m:PivotTo(CFrame.new(0, 60, 0))
m:SetAttribute("Bas", 60 - hauteurs())
m:SetAttribute("Avance", 0)
m.HumanoidRootPart.Transparency = 1
local ancien = M:FindFirstChild("CorpsChasseur")
if ancien then ancien:Destroy() end
m.Parent = M
local b, h = hauteurs()
local vu = workspace:FindFirstChild("VuChasseur")
if vu then vu:Destroy() end
vu = m:Clone()
vu.Name = "VuChasseur"
for _, p in vu:GetDescendants() do if p:IsA("BasePart") then p.Anchored = true end end
vu:PivotTo(CFrame.new(300, 60, 260))
vu.Parent = workspace
return "hauteur " .. h - b .. " pièces " .. #d:GetChildren()
