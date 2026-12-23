-- Economie avec de faux services : un reçu n'est accepté qu'une fois la fiche écrite, et jamais donné deux fois. Côté serveur, dans Studio.
local source = game.ServerScriptService.Economie.Source
local joueur = { UserId = 7, Parent = true, DisplayName = "Test" }
local recu -- la fonction ProcessReceipt posée par le module
local panne = false
local marche = setmetatable({}, { __newindex = function(_, k, v) if k == "ProcessReceipt" then recu = v end end })
rawset(marche, "PromptGamePassPurchaseFinished", { Connect = function() end })
rawset(marche, "UserOwnsGamePassAsync", function() return false end)
local magasin = {}
local services = {
	Players = { GetPlayers = function() return {} end, GetPlayerByUserId = function(_, id) return id == 7 and joueur or nil end },
	DataStoreService = { GetDataStore = function() return magasin end, GetOrderedDataStore = function() return {} end },
	MarketplaceService = marche, ReplicatedStorage = game.ReplicatedStorage,
}
local fauxJeu = setmetatable({ GetService = function(_, n) return services[n] end, BindToClose = function() end }, { __index = function(_, k) return game[k] end })
local ecrits = {}
local fausseSauvegarde = { BAIL = 1, ecrire = function(_, _, _, _, fiche) if panne then return false end table.insert(ecrits, fiche) return true end }
local fauxScript = { Parent = { WaitForChild = function() return "SAUVEGARDE" end } }
local f = assert(loadstring(source))
setfenv(f, setmetatable({ game = fauxJeu, script = fauxScript, task = { spawn = function() end, wait = task.wait }, require = function(m) return m == "SAUVEGARDE" and fausseSauvegarde or require(m) end }, { __index = getfenv() }))
local e = { pieces = { Value = 10 }, total = { Value = 0 }, chargeOk = true, possede = {}, equipe = {}, stock = {}, passes = {}, recus = {}, reglages = {}, codes = {} }
local E = f()({
	CONFIG = { Packs = { { id = 11, pieces = 500, nom = "Sac" }, { id = 12, stock = { boule = 2 }, nom = "Panier" } }, Passes = {}, Classes = {}, CadeauQuotidien = {} },
	etat = { [joueur] = e }, rgb = Color3.fromRGB, alerte = function() end, flux = function() end, etape = function() end, rhabiller = function() end, racine = function() end, afficherClassement = function() end,
})
local D = Enum.ProductPurchaseDecision
local function acheter(produit, id, qui) return recu({ PlayerId = qui or 7, ProductId = produit, PurchaseId = id }) end
panne = true
assert(acheter(11, "A") == D.NotProcessedYet and e.pieces.Value == 10 and #e.recus == 0, "écriture ratée : rien donné, reçu refusé")
panne = false
assert(acheter(11, "A") == D.PurchaseGranted and e.pieces.Value == 510, "donné")
assert(ecrits[#ecrits].pieces == 510 and table.find(ecrits[#ecrits].recus, "A"), "contenu et reçu dans la même écriture")
assert(acheter(11, "A") == D.PurchaseGranted and e.pieces.Value == 510, "pas deux fois")
assert(acheter(12, "B") == D.PurchaseGranted and e.stock.boule == 2, "objets")
assert(acheter(99, "C") == D.NotProcessedYet, "produit inconnu")
assert(acheter(11, "D", 8) == D.NotProcessedYet, "joueur absent")
e.chargeOk = false
assert(acheter(11, "E") == D.NotProcessedYet and e.pieces.Value == 510, "fiche pas chargée")
e.chargeOk = true
-- Boutique en pièces : pas assez, article à passe jamais vendu, équipement réservé aux possesseurs.
e.pieces.Value = 100
E.article(joueur, "couronne") assert(not e.possede.couronne and e.pieces.Value == 100, "trop cher")
E.article(joueur, "lunettes") assert(e.possede.lunettes and e.pieces.Value == 0 and e.equipe.visage == "lunettes", "acheté et porté")
E.article(joueur, "pelage_galaxie") assert(e.equipe.pelage == nil, "sans le passe, rien")
E.article(joueur, "n'importe quoi")
-- Codes : une seule fois par compte, jamais avec une fiche pas chargée.
local function code(c) e.prochainCode = nil E.code(joueur, c) end
E.CODES.RATON, E.CODES.POUBELLE = 100, 150
code("raton") assert(e.pieces.Value == 100 and e.codes.RATON, "code accepté, sans tenir compte des majuscules")
code("RATON") assert(e.pieces.Value == 100, "pas deux fois")
code("FAUX") assert(e.pieces.Value == 100, "inconnu")
e.chargeOk = false code("POUBELLE") assert(e.pieces.Value == 100 and not e.codes.POUBELLE, "fiche pas chargée")
return "TOUT BON : achats"
