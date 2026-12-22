-- Sauvegarde, verrou, reçus Robux et choix du cerf, avec un faux magasin (aucun accès réseau, aucun achat). Côté serveur, dans Studio.
local S = require(game.ServerScriptService.Sauvegarde:Clone())
local donnees, panne = {}, false
local faux = {}
function faux:UpdateAsync(cle, f)
	if panne then error("panne simulée") end
	local copie = donnees[cle] and table.clone(donnees[cle])
	local n = f(copie)
	if n ~= nil then donnees[cle] = n end
	return n
end
-- Un seul serveur tient la fiche.
assert(S.prendre(faux, "a", "s1", 1), "première prise")
assert(S.prendre(faux, "a", "s2", 1) == nil, "s2 attend")
assert(S.ecrire(faux, "a", "s2", 1, { pieces = 999 }) == false and donnees.a.pieces == nil, "s2 n'écrit pas")
assert(S.ecrire(faux, "a", "s1", 1, { pieces = 50 }) and donnees.a.pieces == 50, "s1 écrit")
assert(S.ecrire(faux, "a", "s1", 1, { pieces = 60 }, true) and donnees.a.verrou == nil, "s1 libère")
local f = S.prendre(faux, "a", "s2", 1)
assert(f and f.pieces == 60, "s2 lit la bonne fiche")
-- Serveur planté : son verrou expire.
donnees.a.verrou.heure = os.time() - S.BAIL - 1
assert(S.prendre(faux, "a", "s3", 1), "verrou expiré")
assert(S.ecrire(faux, "a", "s2", 1, { pieces = 0 }) == false, "l'ancien serveur ne peut plus écraser")
panne = true
assert(S.prendre(faux, "a", "s3", 1) == nil and S.ecrire(faux, "a", "s3", 1, { pieces = 1 }) == false, "panne : ni lecture ni écriture")
panne = false

-- Choix du cerf : ticket, volontaire, jamais deux fois de suite.
local test = game.ServerStorage.TestPasChezMoi
local function choisir(etats, n)
	local js, es = {}, {}
	for k, e in etats do js[k] = "j" .. k es["j" .. k] = e end
	return test:Invoke("choisirCerf", { js, es, n })
end
local function e(pref, dernier, ticket) return { preference = pref, dernierCerf = dernier, stock = { ticket = ticket } } end
assert(choisir({ e("auto"), e("auto", 4, 1), e("cerf") }, 5) == 2, "le ticket passe devant")
assert(choisir({ e("auto"), e("cerf"), e("raton") }, 5) == 2, "le volontaire")
assert(choisir({ e("cerf", 4), e("auto", 2) }, 5) == 2, "pas deux fois de suite")
assert(choisir({ e("raton"), e("raton", 4) }, 5) == 1, "personne ne veut : le moins récent")
return "TOUT BON : sauvegarde et choix du cerf"
