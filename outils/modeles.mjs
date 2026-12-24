// Monte chaque compagnon et chaque véhicule du Catalogue : ecrans/S_m_<article>.json, à passer à scenes.py.
import fs from "fs";
const M=await import("./monde.mjs");await import("./acteurs.mjs");await import("./gui.mjs");
M.charger("Modeles",`local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
for _, a in { { id = "fourgon", vehicule = C.fourgon(Color3.fromRGB(70, 92, 84)) }, table.unpack(C.Articles) } do local f = a.animal or a.vehicule
if f then local m = C.monter((f(a)), "S_m_" .. a.id) m.Parent = workspace end end`,M.scr);
for(const v of M.workspace.ch.filter(x=>/^S_m_/.test(x.pr.Name)))console.log(v.pr.Name,M.exporter(v,"ecrans/"+v.pr.Name+".json",p=>p.pr.Size).length);process.exit()
