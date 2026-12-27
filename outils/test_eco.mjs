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
local dits, vetu, paye, tirees = {}, 0, 0, {}
local e = { pieces = { Value = 0 }, total = { Value = 0 }, chargeOk = true, possede = {}, equipe = {}, stock = {}, passes = {}, attente = {}, recus = {}, reglages = {}, codes = {}, faits = {}, nuit = {} }
local succes, primes = 0, 0
local E = Fabrique({ CONFIG = Regles, etat = { [j] = e }, rgb = Color3.fromRGB, alerte = function(_, t) table.insert(dits, t) end, flux = function() end, etape = function() end, rhabiller = function() vetu += 1 end, racine = function() end, effetClient = { FireClient = function(_, _, nom, _, id) if nom == "caisse" then table.insert(tirees, id) end end }, gagner = function(_, n, raison) if raison == "succes" then succes += n elseif raison == "rang" then primes += n else paye += n assert(raison == "quete") end end, afficherClassement = function() end })
local function code(c) e.prochainCode = nil E.code(j, c) end
E.CODES.RATON, E.CODES.POUBELLE = 100, 150
code("raton") assert(e.pieces.Value == 100 and e.codes.RATON, "accepte")
code("RATON") assert(e.pieces.Value == 100, "pas deux fois")
code("FAUX") assert(e.pieces.Value == 100, "inconnu")
E.code(j, "POUBELLE") assert(e.pieces.Value == 100, "rafale refusee")
e.chargeOk = false code("POUBELLE") assert(e.pieces.Value == 100 and not e.codes.POUBELLE, "fiche pas chargee")
e.chargeOk = true code("POUBELLE") assert(e.pieces.Value == 250, "second code")
E.article(j, "couronne") assert(not e.possede.couronne and e.pieces.Value == 250, "trop cher")
E.article(j, "emote_rire") assert(e.possede.emote_rire and e.pieces.Value == 130 and vetu == 1, "achat")
E.article(j, "pelage_galaxie") assert(e.equipe.pelage == nil, "passe")
-- quêtes : comptées, payées une seule fois, remises à zéro le lendemain, jamais avant la fiche
local l = E.infos(j).quetes
assert(#l == 5, "cinq du jour : " .. #l) for a = 1, 5 do for b = a + 1, 5 do assert(l[a].texte ~= l[b].texte, "deux fois la même") end end
local q for _, x in Quetes do if x.texte == l[1].texte then q = x end end
e.chargeOk = false E.quete(j, q.raisons[1], q.but) assert(E.infos(j).quetes[1].fait == 0, "fiche pas chargee")
e.chargeOk = true E.quete(j, "rien", 99) assert(E.infos(j).quetes[1].fait == 0 and paye == 0, "autre action")
if q.but > 1 then E.quete(j, q.raisons[1], q.but - 1) E.prendre(j, 1) assert(E.infos(j).quetes[1].fait == q.but - 1 and paye == 0, "presque") end
E.quete(j, q.raisons[1], 5) assert(E.infos(j).quetes[1].fait == q.but and paye == 0, "finie, pas encore encaissée")
E.prendre(j, 1) assert(paye == q.pieces and E.infos(j).quetes[1].pris, "encaissée")
E.prendre(j, 1) E.quete(j, q.raisons[1], q.but) E.prendre(j, 1) E.prendre(j, 99) assert(paye == q.pieces, "pas deux fois")
-- une autre liste : cinq autres, une fois par jour, ce qui était fini est payé d'abord
do
	local avant, reste, d = E.infos(j).quetes, e.pieces.Value, nil
	for _, x in Quetes do if x.texte == avant[2].texte then d = x end end
	E.quete(j, d.raisons[1], d.but) local du = 0 for k, x in E.infos(j).quetes do du += k > 1 and x.fait >= x.but and x.pieces or 0 end
	E.changer(j)
	local neuves = E.infos(j)
	assert(e.pieces.Value == reste - Regles.NouvelleListe and paye == q.pieces + du and neuves.change and #neuves.quetes == 5, "liste changée")
	for _, a in neuves.quetes do for _, b in avant do assert(a.texte ~= b.texte or not b.pris, "déjà encaissée") end end
	E.changer(j) assert(e.pieces.Value == reste - Regles.NouvelleListe, "une fois par jour")
	-- finie mais oubliée : payée le lendemain
	for _, x in Quetes do if x.texte == neuves.quetes[1].texte then d = x end end
	E.quete(j, d.raisons[1], d.but) local oubli = 0 for _, x in E.infos(j).quetes do oubli += x.fait >= x.but and not x.pris and x.pieces or 0 end
	reste = e.pieces.Value e.quetes.jour -= 1 local l2 = E.infos(j) assert(l2.quetes[1].fait == 0 and not l2.change and e.pieces.Value == reste + oubli, "nouveau jour")
	e.quetes = { jour = os.time() // 86400, faits = { objets = 80 } } assert(#E.infos(j).quetes == 5, "une fiche d'avant la version 93")
end
-- les caisses : jamais sans l'accord de Roblox, jamais un doublon, chances vraies, prix juste
do
	local Cat = require(game:GetService("ReplicatedStorage").Catalogue)
	local avant, attributs, elle = e.possede, {}, nil
	j.GetAttribute = function(_, k) return attributs[k] end
	e.possede, e.pieces.Value, tirees = {}, 1000000, {}
	E.caisse(j, 1) assert(e.pieces.Value == 1000000, "interdite dans son pays")
	attributs.Caisses = true E.caisse(j, 9) E.caisse(j, 0) assert(e.pieces.Value == 1000000, "caisse inconnue")
	e.pieces.Value = 149 E.caisse(j, 1) assert(e.pieces.Value == 149 and not next(e.possede), "trop chère") e.pieces.Value = 1000000
	for k, c in Cat.Caisses do
		local s = 0 for _, p in (Cat.chances(c, {})) do s += p end
		assert(math.abs(s - 100) < 0.01, c.nom .. " : " .. s)
	end
	local n, tot, reste = 0, 0, e.pieces.Value
	for _ = 1, 400 do
		E.caisse(j, 1)
		if e.pieces.Value == reste then break end
		assert(e.pieces.Value == reste - 150, "prix") reste = e.pieces.Value n += 1
	end
	for id in e.possede do tot += 1 local a = Cat.ParId[id] assert(a.prix and a.slot and not a.reserve and not a.passe and Cat.rarete(a) ~= Cat.Raretes[4], id) end
	assert(n == tot and n > 20 and #tirees == n, "un doublon : " .. n .. " / " .. tot)
	local ch = Cat.chances(Cat.Caisses[1], e.possede) assert(ch[1] + ch[2] + ch[3] == 0, "vidée")
	e.possede, e.pieces.Value = avant, 130
end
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
	E.quete(j, "objet", 199) assert(succes == 0, "pas encore")
	E.quete(j, "objet", 2) assert(succes == 50, "premier palier : " .. succes)
	E.quete(j, "objet", 1) assert(succes == 50, "une seule fois")
	E.quete(j, "objet", 5800) assert(succes == 600, "deux paliers d'un coup : " .. succes)
	assert(E.infos(j).carriere.succes[1] == 6002 and e.nuit.objet == 6002, "compteurs")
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
	e.chargeOk = false E.quete(j, "objet", 5) assert(e.faits.objet == 6002 and e.nuit.objet == 6007, "rien dans la fiche avant qu'elle arrive") e.chargeOk = true
end
print("TOUT BON : codes, achats, quêtes et carrière")
`;
try{M.charger("test",t,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,300))}
