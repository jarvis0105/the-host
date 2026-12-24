// Les larmes (UI.larmier) sur les trois chasseurs sculptés et sur un raton : ecrans/L_<qui>.json, à passer à affiche.py. Contrôle qu'elles collent à la joue, puis tombent.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);await import("./gui.mjs");
M.charger("Larmes",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local G = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
local function piece(taille, couleur, materiau, forme, parent) local p = Instance.new("Part") p.Size, p.Color, p.Material, p.Shape, p.Parent = taille, couleur, materiau or Enum.Material.SmoothPlastic, forme or Enum.PartType.Block, parent return p end
for _, qui in { "chasseur", "chevalier", "creature", "raton1" } do
	local m = G:FindFirstChild(qui):Clone() m:PivotTo(CFrame.new()) m.Name = "L_" .. qui m.Parent = workspace
	local f = Instance.new("Folder") f.Name = "Pleurs" f.Parent = m
	local anime = UI.larmier(piece, f, m)
	for k = 0, 130 do anime(k * 0.04, -4.4) end
end`,M.scr);
for(const v of M.workspace.ch.filter(x=>/^L_/.test(x.pr.Name))){const o=M.exporter(v,"ecrans/"+v.pr.Name+".json",p=>p.pr.Size);const y=v.desc().filter(x=>x.pr.Name==="Eyes").map(x=>x.pr.CFrame.p);console.log(v.pr.Name,o.length,"yeux",y.map(p=>[p.X,p.Y,p.Z].map(n=>n.toFixed(2)).join()).join(" "),"gouttes",v.FindFirstChild("Pleurs").ch.length)}
process.exit()
