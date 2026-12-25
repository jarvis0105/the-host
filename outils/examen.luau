-- Joué dans le vrai Roblox, sans joueur (publier.yml, mode « examen ») : monte les ratons avec le code du jeu et rend l'état réel de chaque pièce. Ne modifie rien.
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local R = { fautes = {}, corps = {}, brut = {} }
local CONFIG = require(RS:WaitForChild("Config"))
R.version = CONFIG.Version
local ok, m = pcall(function() return game:GetService("InsertService"):LoadAsset(CONFIG.Modeles3D.ratons) end)
if not ok then
	R.fautes.charger = tostring(m)
	return R
end
local function v3(v) return { math.round(v.X * 1000) / 1000, math.round(v.Y * 1000) / 1000, math.round(v.Z * 1000) / 1000 } end
local function essai(p, k, v) local b, e = pcall(function() p[k] = v end) return b and tostring(p[k]) or tostring(e) end
for _, p in m:GetDescendants() do
	if p:IsA("MeshPart") then
		local e = {}
		for _, x in p:GetChildren() do table.insert(e, x.ClassName) end
		R.brut[p.Name] = { s = v3(p.Size), p = v3(p.Position), r = { p.CFrame:ToOrientation() }, fid = tostring(p.RenderFidelity), dbl = tostring(p.DoubleSided), tex = p.TextureID, e = e, mesh = p.MeshId, mat = p.Material.Name, tr = p.Transparency, pv = v3(p.PivotOffset.Position) }
		if not R.fautes.fidelite then
			R.fautes.fidelite = essai(p, "RenderFidelity", Enum.RenderFidelity.Precise)
			R.fautes.double = essai(p, "DoubleSided", true)
		end
	end
end
local C = require(RS:WaitForChild("Catalogue"))
C.charger({ ratons = CONFIG.Modeles3D.ratons, vestiaire = CONFIG.Modeles3D.vestiaire }, 40)
R.charges = { ratons = C.Sculptures.ratons and #C.Sculptures.ratons or 0, vestiaire = C.Sculptures.vestiaire and #C.Sculptures.vestiaire or 0 }
for _, nom in { "CorpsCarry", "CorpsBrain" } do
	local corps = SS.Modeles[nom]:Clone()
	corps.Parent = workspace
	local b, e = pcall(C.modeler, corps)
	R.fautes[nom] = tostring(e)
	local base, l = corps.UpperTorso.CFrame, {}
	for _, p in corps:GetDescendants() do
		if p:IsA("BasePart") then
			table.insert(l, { n = p.Name, par = p.Parent.Name, c = p.ClassName, s = v3(p.Size), p = v3(base:PointToObjectSpace(p.Position)), tr = p.Transparency, col = p.Color:ToHex(), mat = p.Material.Name, tex = p:IsA("MeshPart") and p.TextureID or nil, mesh = p:IsA("MeshPart") and p.MeshId or nil, ap = p:FindFirstChildOfClass("SurfaceAppearance") ~= nil or nil })
		end
	end
	R.corps[nom] = l
end
return R
