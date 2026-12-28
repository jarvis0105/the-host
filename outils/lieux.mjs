// une maison par lieu, exportée pour Blender
import fs from"fs";import*as M from"./monde.mjs";
M.modeles();const id=process.argv[2];
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(4)\nlocal mz = construireMaison(genererPlan(rng), rng)\nPartie.decharge(mz)\nlocal n0 = #mz.lampes\nPartie.plans.voulu = ${process.env.PLAN?`"${process.env.PLAN}"`:"nil"} Partie.lieu = "${id}" Partie.decorer("${id}", mz) do local L = require(game:GetService("ReplicatedStorage").Config).Lampes Partie.contraster(mz, L[mz.plan or ""] or L["${id}"]) end Partie.alleger(mz.dossier)\n${process.env.DERIVE?`local j = { UserId = 1 } local h = { Position = V(0, 4, 47), CFrame = CFrame.new(0, 4, 47) } Salon.deriver({ intrus = { [j] = "actif" }, maison = mz, butins = {} }, { manche = function() end, racine = function() return h end, etat = { [j] = {} }, bloc = bloc, alerte = function() end, jouerSon = function() end, effetClient = { FireClient = function() end }, teleporter = function() end, brancher = function() end }) if mz.maree then mz.maree(true) end for _, p in mz.dossier:GetChildren() do if p.Name == "Anomalie" or p.Name == "PorteDeTrop" and p.Size.X > 4 then print(p.Name, p.Position.X, p.Position.Y, p.Position.Z, p.CFrame.LookVector.X, p.CFrame.LookVector.Z) end end`:""}\nprint("lampes", n0, #mz.lampes)\n${process.env.INFOS?`local CLES = { Cuisiniere = "Cuisine", MachineLaver = "Buanderie", Baignoire = "Salle de bain", Buffet = "Salle à manger", Lit = "Chambre", CoffreFort = "Bureau" }
local function dire(quoi, p) p = p.Position or p print("@", quoi, p.X, p.Y, p.Z) end
for _, m in mz.dossier:GetChildren() do local g = m:IsA("Model") and CLES[m.Name:gsub("_" .. "${id}" .. "$", "")] if g then dire(g, (m:GetAttribute("Repere") or m:GetPivot())) end end
for _, a in mz.armoires do if a:IsDescendantOf(mz.dossier) then dire("cachette", a) end end
for _, t in mz.trous do if t[1]:IsDescendantOf(mz.dossier) then dire("trou", t[1]) end end
do local l = table.clone(mz.dehors) for _, q in mz.ailleurs do table.insert(l, q) end for i = 1, C * R do for _, x in { -9, 0, 9 } do for _, z in { -9, 0, 9 } do table.insert(l, CONFIG.large(centre(i) + V(x, 0, z))) end end end for _, x in { -30, -8, 8, 30 } do for _, z in { -92, -70, -48, -26, -4 } do table.insert(l, V(x, 15, z)) end end
local ici = { intrus = {}, maison = mz } manche = ici P = Partie Partie.contrat = {} Partie.semer(l, CONFIG.Objets[3], rng, V(-42, 3, -91)) for _, q in ici.butins do dire("piece", q.p) end manche = nil end
for _, p in mz.dossier:GetDescendants() do if p.Name == "Porte" and p:IsA("BasePart") then dire("porte", p) end end
`:""}`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const o=M.exporter(M.workspace.FindFirstChild("Maison"),"lieu_"+(process.env.PLAN||id)+".json");console.log(id,o.length,o.filter(x=>x.l).length);
