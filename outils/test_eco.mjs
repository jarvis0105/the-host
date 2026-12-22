import*as M from"./monde.mjs";import fs from"fs";
let s=fs.readFileSync(M.D+"Economie.luau","utf8");const cfg=fs.readFileSync(M.D+"Config.luau","utf8");
// chaque quête compte une action que le serveur envoie vraiment
const srv=["Maison.server.luau","Partie.luau"].map(f=>fs.readFileSync(M.D+f,"utf8")).join("\n");for(const[,r]of cfg.matchAll(/raisons = \{([^}]*)\}/g))for(const[,q]of r.matchAll(/"(\w+)"/g))if(!new RegExp(`(gagner|quete)\\(.*"${q}"`).test(srv))throw Error("quête impossible : "+q);
const t=`
local Fabrique = (function()
${s}
end)()
local Quetes = (function()
${cfg}
end)().Quetes
local j = { UserId = 7, Parent = true }
local dits, vetu, paye = {}, 0, 0
local e = { pieces = { Value = 0 }, total = { Value = 0 }, chargeOk = true, possede = {}, equipe = {}, stock = {}, passes = {}, recus = {}, reglages = {}, codes = {} }
local E = Fabrique({ CONFIG = { Quetes = Quetes, Packs = {}, Passes = {}, Classes = {}, CadeauQuotidien = {} }, etat = { [j] = e }, rgb = Color3.fromRGB, alerte = function(_, t) table.insert(dits, t) end, flux = function() end, etape = function() end, rhabiller = function() vetu += 1 end, racine = function() end, gagner = function(_, n, raison) paye += n assert(raison == "quete") end, afficherClassement = function() end })
local function code(c) e.prochainCode = nil E.code(j, c) end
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
print("TOUT BON : codes, achats et quêtes")
`;
try{M.charger("test",t,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,300))}
