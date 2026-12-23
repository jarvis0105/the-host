// Habille un corps avec chaque article porté : ecrans/S_c_<article>.json, à passer à scenes.py. Sur « raton1 » par défaut ; node costumes.mjs raton5 pour un autre.
import fs from "fs";
const M=await import("./monde.mjs");let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
try{M.charger("Maison",s,M.scr)}catch(e){console.log("maison",e.message)}
await import("./gui.mjs");
M.charger("Costumes",`local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
local G = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
local function poser(corps, noms, props, decalage) local q = Instance.new("Part") for n, v in props do q[n] = v end q.Anchored, q.CFrame, q.Parent = true, corps[noms[1]].CFrame * decalage, corps end
local function poserDans(corps, noms, props, decalage) poser(corps, noms, props, decalage) end
-- Le simulateur ne lit pas les attributs de la place : on les remet d'après les couleurs, comme modeles/bandits.luau.
local function marquer(m, cerf)
	local poil = cerf and Color3.fromRGB(92, 58, 42) or m.Name == "raton1" and Color3.fromRGB(128, 120, 140) or m.Name == "raton2" and Color3.fromRGB(96, 92, 112) or m.Name == "raton3" and Color3.fromRGB(140, 128, 138) or Color3.fromRGB(176, 168, 182)
	for _, p in m:GetDescendants() do if p:IsA("BasePart") and p.Material ~= Enum.Material.Neon then
		local r, v, b = math.floor(p.Color.R * 255 + 0.5), math.floor(p.Color.G * 255 + 0.5), math.floor(p.Color.B * 255 + 0.5)
		local proche = math.abs(r - poil.R * 255) + math.abs(v - poil.G * 255) + math.abs(b - poil.B * 255) < 34
		if cerf then
			if r > 120 and v < 30 then p:SetAttribute("Chemise", 0) elseif r > 30 and r < 60 and v < 12 then p:SetAttribute("Chemise", 0.6) elseif proche then p:SetAttribute("Pelage", 0) end
		elseif proche then p:SetAttribute("Pelage", 0) elseif p.Name == "UpperTorso" then p:SetAttribute("Pelage", 0.5) elseif p.Name:find("UpperArm") or p.Name == "Meche" and r > 150 and r < 215 then p:SetAttribute("Pelage", 0.4) end
	end end
end
for _, a in C.Articles do if a.costume or a.motif or a.slot == "pelage" or a.slot == "sac" or a.slot == "cerf" then
local cerf = a.slot == "cerf" or a.slot == "coiffe"
local m = G:FindFirstChild(cerf and "chasseur" or a.slot == "sac" and "raton2" or "${process.argv[2]||"raton1"}"):Clone() marquer(m, cerf) m.Name = "S_c_" .. a.id
if a.slot == "sac" then C.poserSac(m, a, 1.7, poser) else C.costumer(m, a, poser) end
m:PivotTo(CFrame.new()) m.Parent = workspace end end
for id in C.Chasseurs do -- les chasseurs des autres lieux
local m = G.chasseur:Clone() m.Name = "S_c_" .. id
C.deguiser(m, id, poserDans) m:PivotTo(CFrame.new()) m.Parent = workspace end`,M.scr);
for(const v of M.workspace.ch.filter(x=>/^S_c_/.test(x.pr.Name)))console.log(v.pr.Name,M.exporter(v,"ecrans/"+v.pr.Name+".json",p=>p.pr.Size).length);process.exit()
