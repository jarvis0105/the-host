// La couleur d'un modèle importé ne doit pas dépendre du relief (panne « SurfaceAppearance » de Roblox) : CONFIG.aplatir, sans rien lire d'interdit aux scripts.
const M=await import("./monde.mjs"),S=await import("./strict.mjs");M.modeles();await import("./gui.mjs");
M.G.t.fixe=(o,k,v)=>{o.pr[k]=v};
M.charger("Relief",`local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local function essai(uri)
	local p, s = Instance.new("MeshPart"), Instance.new("SurfaceAppearance")
	fixe(s, "ColorMapContent", { Uri = uri })
	s.Parent = p
	C.aplatir(p)
	return p.TextureID, p:FindFirstChildOfClass("SurfaceAppearance") ~= nil
end
local image, reste = essai("rbxassetid://42")
assert(image == "rbxassetid://42" and not reste, "la couleur se perd")
local _, garde = essai("")
assert(garde, "relief retiré sans rien pour le remplacer")
-- les murs, sols et portes : leur relief est mis de côté, étiqueté, et suit les copies de la pièce
local p, s = Instance.new("MeshPart"), Instance.new("SurfaceAppearance")
p.Name = "mur_gris"
fixe(s, "ColorMapContent", { Uri = "rbxassetid://43" })
s.Parent = p
C.aplatir(p)
local boite = game:GetService("ReplicatedStorage"):FindFirstChild("Reliefs")
assert(p.TextureID == "rbxassetid://43" and not p:FindFirstChildOfClass("SurfaceAppearance"), "la couleur seule doit rester sur la pièce")
assert(boite and boite:FindFirstChild("mur_gris") and p:GetAttribute("Relief") == "mur_gris" and p:HasTag("Relief"), "relief pas mis de côté")`,M.scr);
for(const k of S.fautes.keys())console.log("RATE",k);console.log(S.fautes.size?"RATE":"TOUT BON : relief");process.exit(S.fautes.size?1:0)
