// Peint les scènes de UI.TOILES et de UI.SCENES hors de Roblox : ecrans/T_*.json, à passer à toiles.sh.
import fs from "fs";
const src=fs.readFileSync("maison_run.mjs","utf8");
const M=await import("./monde.mjs");await import("./acteurs.mjs");let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
try{M.charger("Maison",s,M.scr)}catch(e){console.log("maison",e.message)}
await import("./gui.mjs");
const gal=M.RS.FindFirstChild("PortraitsPasChezMoi");
const code=`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
for lettre, liste in { T_ = UI.TOILES, S_ = UI.SCENES } do for nom, toile in liste do local vue = Instance.new("ViewportFrame") vue.Name = lettre .. nom vue.Parent = workspace local monde = Instance.new("WorldModel") monde.Parent = vue UI.peindre(vue, monde, toile) end end
for _, qui in { "chasseur", "chevalier", "creature" } do local cri = game:GetService("ReplicatedStorage").PortraitsPasChezMoi:FindFirstChild(qui):Clone() cri.Name = qui == "chasseur" and "S_cri" or "S_cri_" .. qui cri:PivotTo(CFrame.new()) UI.gueule(cri) cri.Parent = workspace end
local g = game:GetService("ReplicatedStorage").PortraitsPasChezMoi:FindFirstChild("gueule") if g then local m = Instance.new("Folder") m.Name = "S_gueule" g:Clone().Parent = m m.Parent = workspace end`;
M.charger("Toiles",code,M.scr);
for(const v of M.workspace.ch.filter(x=>/^[TS]_/.test(x.pr.Name))){const o=M.exporter(v,"ecrans/"+v.pr.Name+".json",p=>p.pr.Size);console.log(v.pr.Name,o.length)}
