// Peint les scènes de UI.TOILES hors de Roblox : ecrans/T_*.json, à passer à toiles.sh.
import fs from "fs";
const src=fs.readFileSync("maison_run.mjs","utf8");
const M=await import("./monde.mjs");let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
try{M.charger("Maison",s,M.scr)}catch(e){console.log("maison",e.message)}
await import("./gui.mjs");
const gal=M.RS.FindFirstChild("PortraitsPasChezMoi");
const c=fs.readFileSync("../Client.client.luau","utf8").replace(/\r/g,"");const i=c.indexOf("local function poserToile"),j=c.indexOf("\nend\n",i)+5;
const code=`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local rgb, galerie = UI.rgb, game:GetService("ReplicatedStorage"):WaitForChild("PortraitsPasChezMoi")
${c.slice(i,j)}
for nom, toile in UI.TOILES do local vue = Instance.new("ViewportFrame") vue.Name = "T_" .. nom vue.Parent = workspace local monde = Instance.new("WorldModel") monde.Parent = vue poserToile(vue, monde, toile) end`;
M.charger("Toiles",code,M.scr);
for(const v of M.workspace.ch.filter(x=>x.pr.Name.startsWith("T_"))){const o=M.exporter(v,"ecrans/"+v.pr.Name+".json",p=>/Part$/.test(p.c));console.log(v.pr.Name,o.length)}
