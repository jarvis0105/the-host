import*as M from"./monde.mjs";import fs from"fs";
let s=fs.readFileSync(M.D+"Economie.luau","utf8");const cfg=fs.readFileSync(M.D+"Config.luau","utf8");
// chaque quête compte une action que le serveur envoie vraiment
const srv=["Maison.server.luau","Partie.luau","Economie.luau"].map(f=>fs.readFileSync(M.D+f,"utf8")).join("\n");for(const[,r]of cfg.matchAll(/raisons = \{([^}]*)\}/g))for(const[,q]of r.matchAll(/"(\w+)"/g))if(q!=="recu"&&!new RegExp(`(gagner|quete|compter)\\(.*"${q}"`).test(srv))throw Error("quête impossible : "+q);
const t=`
local Fabrique = (function()
${s}
end)()
local Quetes = (function()
${cfg}
end)()
local Regles = Quetes
Quetes = Regles.Quetes
Regles.Packs, Regles.Passes = {}, {}
local function pose(j, k, v) j[k] = v end
local j = { UserId = 7, Parent = true, SetAttribute = pose }
local dits, vetu, paye = {}, 0, 0
local e = { pieces = { Value = 0 }, total = { Value = 0 }, chargeOk = true, possede = {}, equipe = {}, stock = {}, passes = {}, attente = {}, recus = {}, reglages = {}, codes = {}, faits = {}, nuit = {} }
local succes, primes = 0, 0
local E = Fabrique({ CONFIG = Regles, etat = { [j] = e }, rgb = Color3.fromRGB, alerte = function(_, t) table.insert(dits, t) end, flux = function() end, etape = function() end, rhabiller = function() vetu += 1 end, racine = function() end, gagner = function(_, n, raison) if raison == "succes" then succes += n elseif raison == "rang" then primes += n else paye += n assert(raison == "quete") end end, afficherClassement = function() end })
local function code(c) e.prochainCode = nil E.code(j, c) end
E.CODES.RATON, E.CODES.POUBELLE = 100, 150
code("raton") assert(e.pieces.Value == 100 and e.codes.RATON, "accepte")
code("RATON") assert(e.pieces.Value == 100, "pas deux fois")
code("FAUX") assert(e.pieces.Value == 100, "inconnu")
E.code(j, "POUBELLE") assert(e.pieces.Value == 100, "rafale refusee")
e.chargeOk = false code("POUBELLE") assert(e.pieces.Value == 100 and not e.codes.POUBELLE, "fiche pas chargee")
e.chargeOk = true code("POUBELLE") assert(e.pieces.Value == 250, "second code")
E.article(j, "couronne") assert(not e.possede.couronne and e.pieces.Value == 250, "trop cher")
E.article(j, "lunettes") assert(e.possede.lunettes and e.pieces.Value == 150 and vetu == 1, "achat")
E.article(j, "pelage_galaxie") assert(e.equipe.pelage == nil, "passe")
-- quêtes : comptées, payées une seule fois, remises à zéro le lendemain, jamais avant la fiche
local l = E.infos(j).quetes
assert(#l == 3 and l[1].texte ~= l[2].texte and l[2].texte ~= l[3].texte, "trois du jour")
local q for _, x in Quetes do if x.texte == l[1].texte then q = x end end
e.chargeOk = false E.quete(j, q.raisons[1], q.but) assert(E.infos(j).quetes[1].fait == 0, "fiche pas chargee")
e.chargeOk = true E.quete(j, "rien", 99) assert(E.infos(j).quetes[1].fait == 0 and paye == 0, "autre action")
if q.but > 1 then E.quete(j, q.raisons[1], q.but - 1) assert(E.infos(j).quetes[1].fait == q.but - 1 and paye == 0, "presque") end
E.quete(j, q.raisons[1], 5) assert(E.infos(j).quetes[1].fait == q.but and paye == q.pieces, "payee")
E.quete(j, q.raisons[1], q.but) assert(paye == q.pieces, "pas deux fois")
e.quetes.jour -= 1 assert(E.infos(j).quetes[1].fait == 0, "nouveau jour")
-- Roblox ne répond pas pour le passe : l'article porté n'est ni mis ni oublié, puis il revient
do
	local disque = { joueur_8 = { pieces = 5, equipe = { pelage = "pelage_galaxie", tete = "couronne" }, possede = {} } }
	local muet, h, boucle = true, { UserId = 8, Parent = true, SetAttribute = pose }, nil
	game:GetService("DataStoreService").GetDataStore = function() return { UpdateAsync = function(_, k, f) local n = f(disque[k]) if n then disque[k] = n end end } end
	game:GetService("MarketplaceService").UserOwnsGamePassAsync = function() if muet then error("panne") end return true end
	local p = { pieces = { Value = 0 }, total = { Value = 0 }, chargeOk = false, possede = {}, equipe = {}, stock = {}, passes = {}, attente = {}, recus = {}, reglages = {}, codes = {}, etape = 0 }
	local F = Fabrique({ CONFIG = { Talents = Regles.Talents, NiveauxTalent = Regles.NiveauxTalent, Quetes = Quetes, Reputation = Regles.Reputation, Rangs = Regles.Rangs, Succes = Regles.Succes, PiecesSucces = Regles.PiecesSucces, Packs = {}, Passes = { fourrures = { id = 9 } }, Classes = {}, CadeauQuotidien = { base = 1, parJour = 1, joursMax = 7 } }, etat = { [h] = p }, rgb = Color3.fromRGB, alerte = function() end, flux = function() end, etape = function() end, rhabiller = function() end, racine = function() end, gagner = function() end, afficherClassement = function() end, effetClient = { FireClient = function() end } })
	F.charger(h) assert(p.chargeOk and p.equipe.pelage == nil and p.equipe.tete == nil and p.passesDoute, "en doute")
	p.faits.objet, p.aides.butin = 4, true F.partir(h) assert(disque.joueur_8.faits.objet == 4 and disque.joueur_8.aides.butin and disque.joueur_8.equipe.pelage == "pelage_galaxie" and disque.joueur_8.equipe.tete == nil, "pas oublié")
	assert(disque.joueur_8.pieces == 6 and disque.joueur_8.verrou == nil, "pieces ecrites, verrou rendu")
	muet = false p.equipe, p.passes = {}, {} disque.joueur_8.verrou = nil disque.joueur_8.talents = { pattes = 3, dos = 9 }
	F.charger(h) assert(p.faits.objet == 4 and p.aides.butin and p.rang == 1 and p.passes.fourrures and p.equipe.pelage == "pelage_galaxie", "revenu")
	assert(next(p.talents) == nil, "une fiche gonflée ne donne pas de talents au rang 1")
	assert(p.pieces.Value == 12 and disque.joueur_8.verrou, "pieces relues, verrou pris") -- 6 déjà là + 6 du disque, un seul cadeau par jour
	-- Les traînées ne sont plus vendues : leur prix revient une fois, pas deux
	p.pieces.Value, p.possede = 0, {} disque.joueur_8.verrou, disque.joueur_8.pieces, disque.joueur_8.possede, disque.joueur_8.equipe = nil, 0, { "trainee_poussiere", "trainee_anneaux", "couronne" }, { trainee = "trainee_anneaux" }
	F.charger(h) assert(p.pieces.Value == 1400 and p.possede.couronne and not p.possede.trainee_anneaux and not p.equipe.trainee, "remboursé : " .. p.pieces.Value)
	F.partir(h) p.pieces.Value, p.possede = 0, {} F.charger(h) assert(p.pieces.Value == 1400, "remboursé deux fois : " .. p.pieces.Value)
end
-- La carrière : comptée, payée une fois par palier, gardée dans la fiche ; un rang donne son titre, qu'on ne peut pas acheter
do
	e.faits, e.nuit, e.total.Value, e.rang, succes, primes = {}, {}, 0, nil, 0, 0
	E.rang(j, true) assert(e.rang == 1 and j.Rang == Regles.Rangs[1].nom and primes == 0, "premier rang")
	e.pieces.Value = 99999 E.article(j, "titre_rang3") assert(not e.possede.titre_rang3 and e.pieces.Value == 99999, "un titre de rang ne s'achète pas")
	E.quete(j, "objet", 9) assert(succes == 0, "pas encore")
	E.quete(j, "objet", 2) assert(succes == 50, "premier palier : " .. succes)
	E.quete(j, "objet", 1) assert(succes == 50, "une seule fois")
	E.quete(j, "objet", 200) assert(succes == 600, "deux paliers d'un coup : " .. succes)
	assert(E.infos(j).carriere.succes[1] == 212 and e.nuit.objet == 212, "compteurs")
	e.total.Value = 1100 E.quete(j, "butin", 100)
	assert(e.rang == 3 and primes == 300 and e.possede.titre_rang3 and not e.possede.titre_rang5 and E.infos(j).carriere.promu, "deux rangs d'un coup : " .. primes)
	E.article(j, "titre_rang3") assert(e.equipe.titre == "titre_rang3", "porté")
	-- talents : deux points au rang 3, pas un de plus, repris quand on veut ; les outils suivent le rang et ne s'achètent pas
	local function libres() return E.infos(j).carriere.libres end
	e.talents = nil assert(libres() == 2, "deux points au rang 3 : " .. libres())
	e.talents = {} E.talent(j, "faux") assert(libres() == 2, "talent inconnu")
	for _ = 1, 4 do E.talent(j, "pattes") end assert(e.talents.pattes == 2 and libres() == 0, "pas plus que ses rangs")
	E.talent(j, "") assert(libres() == 2 and e.talents.pattes == nil, "repris")
	e.rang = 7 for _ = 1, 5 do E.talent(j, "griffes") end assert(e.talents.griffes == 3 and libres() == 3, "trois niveaux au plus") e.rang, e.talents = 3, {}
	assert(e.possede.outil_oeil and e.possede.outil_balle and not e.possede.outil_haltere, "outils des rangs 2 et 3")
	E.article(j, "outil_haltere") assert(e.equipe.outil == nil and e.pieces.Value >= 99999, "un outil ne s'achète pas")
	E.article(j, "outil_balle") E.article(j, "outil_oeil") assert(e.equipe.outil == "outil_oeil", "un seul outil")
	E.quete(j, "attrape", 1) assert(primes == 300 and E.infos(j).carriere.points == 1140, "réputation du chasseur")
	local partie = game:GetService("ReplicatedStorage"):FindFirstChild("PartieEnCours")
	if not partie then partie = Instance.new("Configuration") partie.Name = "PartieEnCours" partie.Parent = game:GetService("ReplicatedStorage") end
	partie:SetAttribute("Lieu", "chateau") partie:SetAttribute("Diff", "cauchemar")
	E.quete(j, "victoire", 1) E.quete(j, "victoire", 1)
	assert(e.faits.lieu == 1 and e.faits.cauchemar == 2 and e.faits.victoire == 2, "lieux et cauchemar")
	e.chargeOk = false E.quete(j, "objet", 5) assert(e.faits.objet == 212 and e.nuit.objet == 217, "rien dans la fiche avant qu'elle arrive") e.chargeOk = true
end
print("TOUT BON : codes, achats, quêtes et carrière")
`;
try{M.charger("test",t,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,300))}
