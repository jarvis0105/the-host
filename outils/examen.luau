-- Joué dans le vrai Roblox, sans joueur (publier.yml, mode « examen »). Ne modifie rien.
local RS, CP, AS = game:GetService("ReplicatedStorage"), game:GetService("ContentProvider"), game:GetService("AssetService")
local CONFIG = require(RS:WaitForChild("Config"))
local R = { version = CONFIG.Version, createur = game.CreatorId, genre = tostring(game.CreatorType), images = {}, modeles = {} }
local function image(nom, id)
	local etat = "?"
	pcall(function()
		local l = Instance.new("ImageLabel")
		l.Image = "rbxassetid://" .. id
		CP:PreloadAsync({ l }, function(_, s) etat = tostring(s) end)
	end)
	local ok, e = pcall(function() return AS:CreateEditableImageAsync(Content.fromAssetId(id)) end)
	R.images[nom] = { etat, ok and "lue " .. tostring(e.Size) or tostring(e):sub(1, 160) }
end
for _, n in { "papier", "piece", "tete_cerf", "tete_bouffon", "rayons", "tete_survivant" } do image(n, CONFIG.Images[n]) end
image("photo_manoir", CONFIG.Photos.manoir)
image("affiche", CONFIG.Affiches.elimine_cerf)
for _, n in { "cerf", "bouffon", "creature", "survivant" } do
	local ok, m = pcall(function() return game:GetService("InsertService"):LoadAsset(CONFIG.Modeles3D[n]) end)
	local d = { ok and "charge" or tostring(m):sub(1, 160) }
	for _, p in ok and m:GetDescendants() or {} do
		if p:IsA("MeshPart") and #d < 4 then
			local a = p:FindFirstChildOfClass("SurfaceAppearance")
			local t, et = p.TextureID, "?"
			pcall(function() CP:PreloadAsync({ p }, function(c, s) et ..= " " .. tostring(c) .. "=" .. tostring(s) end) end)
			table.insert(d, p.Name .. " tex=" .. t .. " ap=" .. tostring(a ~= nil) .. " " .. et)
		end
	end
	R.modeles[n] = d
end
return R
