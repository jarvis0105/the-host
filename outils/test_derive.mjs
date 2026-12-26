// Les lieux qui se dérèglent (S.deriver) : les murs du labyrinthe ne bougent que dans le dos des joueurs, l'eau des bassins monte et redescend, la porte de trop s'allonge et ressort ailleurs.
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
-- 1. Le labyrinthe
mz = monter("backrooms", "dedale", 5)
m.maison = mz
local avant = 0
for _, p in mz.cloisons do avant += p[3] and 1 or 0 end
Salon.deriver(m, outils)
local function debout()
	local l, n = {}, 0
	for _, p in mz.cloisons do
		if p[3] and p[3][1].Parent then l[p], n = true, n + 1 end
	end
	return l, n
end
local _, reste = debout()
assert(reste == avant - 4, "quatre murs absents au départ : " .. avant - reste)
local total, bouges = 0, 0
for k = 1, 60 do
	corps.Position = V((k * 17) % 70 - 35, 4, (k * 29) % 96 - 48)
	corps.CFrame = CFrame.new(corps.Position) * CFrame.Angles(0, k * 0.9, 0)
	local a = debout()
	total += mz.bouger(true)
	local b, n = debout()
	assert(n >= avant - 4, "trop de murs partis : " .. avant - n)
	for _, p in mz.cloisons do
		if p[3] and a[p] ~= b[p] then
			bouges += 1
			local e = (p[1] - corps.Position) * V(1, 0, 1)
			assert(e.Magnitude >= 13 and (e.Magnitude >= 34 or e.Unit:Dot(corps.CFrame.LookVector) <= 0.1), "un mur a bougé sous ses yeux")
		end
	end
end
assert(bouges > 40, "le labyrinthe ne bouge presque pas : " .. bouges)
print("ok labyrinthe :", avant, "murs,", bouges, "mouvements en 60 fois, jamais sous les yeux")
-- 2. La porte de trop
local T = mz.trop
assert(T, "pas de porte de trop aux Backrooms : " .. #mz.muets .. " murs nus, " .. mz.dossier:GetAttribute("Anomalies"))
assert((T.dehors[1][2].Position - T.dehors[2][2].Position).Magnitude > 34, "les deux portes sont voisines")
local d1 = T.longueur()
invites[T.dehors[1][1]](joueur)
assert(ou.Position.Y < -100 and T.longueur() == d1 + 18, "on n'est pas entré")
invites[T.bout](joueur)
assert((ou.Position - T.dehors[2][2].Position).Magnitude < 0.1, "on ne ressort pas ailleurs")
invites[T.dehors[2][1]](joueur)
assert((ou.Position - T.dehors[2][2].Position).Magnitude < 0.1 and dit[#dit] == "Derrière la porte, il n'y a qu'un mur", "pas de repos entre deux passages")
outils.etat[joueur].prochaineDerive = 0
invites[T.dehors[2][1]](joueur)
assert(ou.Position.Y < -100 and ou.LookVector.Z < -0.9, "entré par l'autre bout")
invites[T.pres](joueur)
assert((ou.Position - T.dehors[1][2].Position).Magnitude < 0.1, "sortie par la première porte")
for _ = 1, 9 do outils.etat[joueur].prochaineDerive = 0 invites[T.dehors[1][1]](joueur) invites[T.pres](joueur) end
assert(T.longueur() == 130, "le couloir dépasse sa longueur")
print("ok porte de trop : de", d1, "à", T.longueur(), "studs, sortie à", math.floor((T.dehors[1][2].Position - T.dehors[2][2].Position).Magnitude), "studs de l'entrée")
mz.dossier:Destroy()
-- 3. Les bassins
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
-- 4. Les erreurs de construction, partout
for plan, q in CONFIG.Plans do
	mz = monter(q.lieu, plan, 7)
	local n = mz.dossier:GetAttribute("Anomalies")
	assert(n >= 1, "aucune anomalie : " .. plan)
	print("ok", plan, n, "anomalies,", #mz.muets, "murs nus en réserve")
	mz.dossier:Destroy()
end
print("TOUT BON : dérives")
end)()
`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.hooks.spawn=true;
M.G.t.arreter=()=>{M.hooks.spawn=false};
try{M.charger("Maison",s,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,600),e.stack.split("\n").slice(1,5).join("\n"));process.exit(1)}
