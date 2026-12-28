// Le relief chez le joueur (fin de Client.client.luau) : posé quand Roblox sait le charger, absent sinon. ECHOUE : ce que répond le chargement.
import fs from"fs";import*as M from"./monde.mjs";await import("./gui.mjs");
const s=fs.readFileSync("../Client.client.luau","utf8"),i=s.indexOf("-- L'eau : sur le fond, deux couches"),bloc=s.slice(i,s.lastIndexOf("\nbasculer()"));let ko=0;
for(const [etat,attendu] of[["Success",true],["Failure",false]]){
 M.Inst.prototype.PreloadAsync=function(l,f){f("x",M.G.t.Enum?.AssetFetchStatus?.[etat]??etat)};
 M.charger("ReliefClient"+etat,`local RunService, ReplicatedStorage = game:GetService("RunService"), game:GetService("ReplicatedStorage")
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local joueur, UI = { Name = CONFIG.Admins[1] }, { details = true }
local function enPartie() return true end
local boite = ReplicatedStorage:FindFirstChild("Reliefs") or Instance.new("Folder")
boite.Name, boite.Parent = "Reliefs", ReplicatedStorage
if not boite:FindFirstChild("mur_gris") then local r = Instance.new("SurfaceAppearance") r.Name = "mur_gris" r.Parent = boite end
local p = Instance.new("MeshPart") p.Name = "${etat}" p.Parent = workspace p:SetAttribute("Relief", "mur_gris") p:AddTag("Relief")
${bloc}`,M.scr);
 await new Promise(r=>setTimeout(r,50));const p=M.workspace.FindFirstChild(etat),a=!!p.FindFirstChildOfClass("SurfaceAppearance");console.log(a===attendu?"ok":"<<< RATE","chargement",etat,": relief",a?"posé":"absent");if(a!==attendu)ko=1;p.Destroy?.()}
process.exit(ko);
