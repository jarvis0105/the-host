// La marée des bassins, et les couloirs droits des bureaux (BATIR.dedale) : rien ne bouge plus dans les murs.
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
-- Les bassins
mz = monter("backrooms", "bassins", 6)
m.maison = mz
Salon.deriver(m, outils)
assert(#mz.eaux == 4 and mz.eaux[1][1].Transparency == 1, "l'eau se voit avant de monter")
mz.maree(true)
assert(mz.haute and mz.eaux[1][1].Position.Y > 2.4 and mz.eaux[1][1].Transparency < 1, "l'eau n'a pas monté : " .. mz.eaux[1][1].Position.Y)
mz.maree(false)
assert(not mz.haute and mz.eaux[1][1].Position.Y < 1, "l'eau n'est pas redescendue")
print("ok marée")
mz.dossier:Destroy()
-- Les bureaux : des couloirs droits, dégagés d'un bout à l'autre, et des murs qui ne bougent pas
mz = monter("backrooms", "dedale", 5)
m.maison = mz
local murs = 0
for _, p in mz.cloisons do murs += p[3] and 1 or 0 end
assert(murs >= 18, "trop peu de murs : " .. murs)
for _, x in { -28, 0, 28 } do
	for _, p in mz.cloisons do
		assert(not p[3] or math.abs(p[1].X - x) > p[2].X / 2 + 2 or p[2].X < 2 and math.abs(p[1].X - x) > 4, "un mur en travers du couloir " .. x)
	end
end
Salon.deriver(m, outils)
for _, p in mz.cloisons do assert(not p[3] or p[3][1].Parent, "un mur est parti") end
print("ok bureaux :", murs, "murs, couloirs dégagés")
mz.dossier:Destroy()
print("TOUT BON : dérives")
end)()
`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.hooks.spawn=true;
M.G.t.arreter=()=>{M.hooks.spawn=false};
try{M.charger("Maison",s,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,600),e.stack.split("\n").slice(1,5).join("\n"));process.exit(1)}
