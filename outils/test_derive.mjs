// L'eau des bassins, et les bureaux : rien n'y bouge.
import*as M from"./monde.mjs";import fs from"fs";
M.hooks.maxAttentes=600;M.modeles();
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`
arreter();
(function()
local function monter(lieu, plan, graine)
	Partie.plans.voulu = plan
	local rng = Random.new(graine)
	local mz = construireMaison(genererPlan(rng), rng)
	mz.dossier.Name = "Maison"
	Partie.lieu = lieu
	Partie.decorer(lieu, mz)
	return mz
end
local mz, joueur, corps, vue, dit = nil, { UserId = 1, Name = "Ana" }, { Position = V(0, 4, 47), CFrame = CFrame.new(0, 4, 47) }, {}, {}
local m = { intrus = { [joueur] = "actif" }, proprio = nil, butins = {}, finie = false }
local ou, invites = nil, {}
local outils = {
	manche = function() return m end, racine = function(j) return j == joueur and corps or nil end, etat = { [joueur] = {} }, bloc = bloc,
	alerte = function(_, t) table.insert(dit, t) end, jouerSon = function() end, effetClient = { FireClient = function() end },
	teleporter = function(_, cf) ou = cf corps.CFrame, corps.Position = cf, cf.Position end,
	brancher = function(p, f) invites[p] = f end,
}
-- Les bassins : de la vraie eau, sous la margelle, et rien dans la maison une fois la partie rangée
local _, avantA = versees()
mz = monter("backrooms", "bassins", 6)
local pose, vide = versees()
assert(pose >= 2, "de l'eau dans les bassins : " .. pose)
local ondes = 0
for _, e in mz.dossier:GetDescendants() do if e:IsA("BasePart") and e:HasTag("Onde") then ondes += 1 assert(e.Transparency == 1, "la plaque ne se voit pas") end end
assert(ondes == pose, "une eau par plaque : " .. ondes .. " / " .. pose)
mz.dossier:Destroy()
pose, vide = versees()
assert(vide - avantA == pose, "l'eau s'en va avec la maison : " .. vide - avantA)
print("ok eau", pose)
-- Les bureaux : des murs qui ne bougent pas
mz = monter("backrooms", "dedale", 5)
m.maison = mz
local avant = {}
for _, p in mz.dossier:GetDescendants() do if p:IsA("BasePart") and p.CanCollide and p.Name ~= "Porte" then avant[p] = p.Position end end
local n = 0
for p, q in avant do n += 1 assert(p.Parent and p.Position == q, "un mur a bougé : " .. p.Name) end
assert(n > 200, "trop peu de murs : " .. n)
print("ok bureaux :", n, "pièces, rien ne bouge")
mz.dossier:Destroy()
print("TOUT BON : dérives")
end)()
`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.hooks.spawn=true;
{let eau=0,air=0;M.Inst.prototype.FillBlock=(_,__,m)=>{if(m?.Name==="Water")eau++;if(m?.Name==="Air")air++};M.G.t.versees=()=>{const r=[eau,air];return r}}
M.G.t.arreter=()=>{M.hooks.spawn=false};
try{M.charger("Maison",s,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,600),e.stack.split("\n").slice(1,5).join("\n"));process.exit(1)}
