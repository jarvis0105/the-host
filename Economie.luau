-- Trash Bandits — boutique, achats Robux, sauvegarde, cadeau du jour et classement.
-- À mettre dans ServerScriptService (ModuleScript nommé Economie). Le script Maison lui passe ses outils dans `o`.
-- Règle d'or : rien n'est donné tant que Roblox n'a pas confirmé (ProcessReceipt, UserOwnsGamePassAsync) ET que la fiche n'est pas écrite.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
local Sauvegarde = require(script.Parent:WaitForChild("Sauvegarde"))

return function(o)
	local CONFIG, etat, ARTICLES = o.CONFIG, o.etat, Catalogue.ParId
	local STOCK_MAX, RECUS_MAX = 3, 60
	-- Codes cadeaux : { CODE = pièces }. Ici et pas dans Config, que les joueurs pourraient lire. Un code par compte.
	local CODES = {} -- { MOTDEPASSE = 100 } : en majuscules, un code par compte. Vide : la page Codes disparaît des paramètres
	local VERT, OR = o.rgb(92, 220, 96), o.rgb(255, 196, 90)
	local Achat, serveur = Enum.AnalyticsEconomyTransactionType, game.JobId ~= "" and game.JobId or "studio"
	local E, hasard = { CODES = CODES }, Random.new()

	local okMagasin, magasin = pcall(DataStoreService.GetDataStore, DataStoreService, "PasChezMoi_v1") -- ancien nom du jeu : ne pas le changer, les fiches y sont
	local okRang, rang = pcall(DataStoreService.GetOrderedDataStore, DataStoreService, "TrashBandits_Butin")
	if not okMagasin then
		warn("Sauvegarde désactivée : " .. tostring(magasin))
		magasin = nil
	end
	local function cle(joueur)
		return "joueur_" .. joueur.UserId
	end

	---------------------------------------------------------------- Fiche

	local function fiche(e)
		local possede = {}
		for id in e.possede do
			table.insert(possede, id)
		end
		local equipe = table.clone(e.equipe)
		for slot, id in e.attente or {} do -- Roblox n'a pas répondu pour ce passe : on ne l'oublie pas
			equipe[slot] = equipe[slot] or id
		end
		return {
			pieces = e.pieces.Value, total = e.total.Value, possede = possede, equipe = equipe, stock = e.stock,
			jour = e.jour, serie = e.serie, etape = e.etape, recus = e.recus, classe = e.classe, preference = e.preference, reglages = e.reglages, codes = e.codes, quetes = e.quetes, roue = e.roue, faits = e.faits, talents = e.talents, aides = e.aides,
		}
	end
	local function ecrire(joueur, liberer)
		local e = etat[joueur]
		return magasin ~= nil and e ~= nil and e.chargeOk == true and Sauvegarde.ecrire(magasin, cle(joueur), serveur, joueur.UserId, fiche(e), liberer)
	end
	function E.partir(joueur)
		if ecrire(joueur, true) and okRang then
			pcall(rang.SetAsync, rang, tostring(joueur.UserId), etat[joueur].total.Value)
		end
	end

	local function verifierPasses(joueur)
		local e = etat[joueur]
		if not e then
			return
		end
		e.passesDoute, e.attente = nil, e.attente or {}
		for nom, passe in CONFIG.Passes do
			if passe.id ~= 0 and e and not e.passes[nom] then
				local ok, oui = pcall(MarketplaceService.UserOwnsGamePassAsync, MarketplaceService, joueur.UserId, passe.id)
				e.passes[nom] = ok and oui or nil
				e.passesDoute = e.passesDoute or not ok
			end
		end
		for slot, id in e.attente do -- un article de passe dont Roblox n'avait pas encore confirmé l'achat
			if e.passes[ARTICLES[id].passe] then
				e.equipe[slot], e.attente[slot] = e.equipe[slot] or id, nil
			end
		end
	end
	local function aLeDroit(e, article)
		return e.possede[article.id] == true or article.passe ~= nil and e.passes[article.passe] == true
	end

	local function cadeauDuJour(joueur, e)
		local jour, cadeau = os.time() // 86400, CONFIG.CadeauQuotidien
		if e.jour == jour then
			return
		end
		e.serie = e.jour == jour - 1 and (e.serie or 0) % cadeau.joursMax + 1 or 1
		e.jour = jour
		local montant = cadeau.base + cadeau.parJour * (e.serie - 1)
		e.pieces.Value += montant
		o.flux(joueur, montant, Achat.TimedReward, "quotidien")
		o.effetClient:FireClient(joueur, "quotidien", e.serie, montant)
	end

	function E.charger(joueur)
		local e = etat[joueur]
		joueur:SetAttribute("Codes", next(CODES) ~= nil or nil)
		local res = nil
		if not magasin then -- pas « magasin and nil or {} » : en Luau, ça vaut toujours {}
			res = {}
		end
		-- Un autre serveur peut encore tenir la fiche (téléportation, plantage) : on réessaie jusqu'à la fin de son bail.
		local limite = os.clock() + Sauvegarde.BAIL + 20
		while not res and joueur.Parent and os.clock() < limite do
			res = Sauvegarde.prendre(magasin, cle(joueur), serveur, joueur.UserId)
			if not res and game:GetService("RunService"):IsStudio() then -- accès aux API coupé dans Studio : on joue sans fiche. Rien ne sera écrit, le verrou n'est pas à nous.
				o.alerte({ joueur }, "Studio : sauvegarde coupée, rien ne sera gardé", o.rgb(255, 196, 90), 5)
				res = {}
			elseif not res then
				task.wait(4)
			end
		end
		if not joueur.Parent then
			if res and magasin then -- parti pendant le chargement : on rend le verrou sans rien changer
				Sauvegarde.ecrire(magasin, cle(joueur), serveur, joueur.UserId, res, true)
			end
			return
		elseif not res then
			o.alerte({ joueur }, "Sauvegarde injoignable : reviens plus tard, rien n'est perdu", o.rgb(224, 24, 44), 6)
			return
		end
		e.pieces.Value += res.pieces or 0 -- « += » : ce qui a été gagné pendant l'attente s'ajoute
		e.total.Value += res.total or 0
		e.jour, e.serie, e.etape, e.recus = res.jour, res.serie, math.max(e.etape, res.etape or 0), res.recus or {}
		e.reglages = type(res.reglages) == "table" and res.reglages or {}
		e.codes = type(res.codes) == "table" and res.codes or {}
		if type(res.quetes) == "table" and type(res.quetes.faits) == "table" then
			e.quetes = res.quetes
		end
		if type(res.roue) == "table" then
			e.roue = { a = tonumber(res.roue.a), plus = tonumber(res.roue.plus), cles = tonumber(res.roue.cles) }
		end
		if CONFIG.Classes[res.classe] then
			e.classe = res.classe
		end
		e.preference = res.preference or e.preference
		local rendu = 0
		for _, id in res.possede or {} do
			if ARTICLES[id] then
				e.possede[id] = true
			else
				rendu += Catalogue.Rendus[id] or 0 -- la fiche ne le garde pas : il n'est rendu qu'une fois
			end
		end
		if rendu > 0 then
			e.pieces.Value += rendu
			task.delay(6, o.alerte, { joueur }, "Les traînées sont retirées : " .. rendu .. " pièces rendues", nil, 6)
		end
		for id, n in res.stock or {} do
			if ARTICLES[id] and ARTICLES[id].conso then
				e.stock[id] = math.clamp(n, 0, 999) -- un achat en Robux peut dépasser STOCK_MAX
			end
		end
		verifierPasses(joueur)
		for slot, id in res.equipe or {} do
			local a = ARTICLES[id]
			if a and a.slot == slot and aLeDroit(e, a) then -- on ne fait confiance qu'aux articles possédés
				e.equipe[slot] = id
			elseif a and a.slot == slot and a.passe and e.passesDoute then
				e.attente[slot] = id
			end
		end
		e.faits, e.aides = type(res.faits) == "table" and res.faits or {}, type(res.aides) == "table" and res.aides or {}
		joueur:SetAttribute("Nuits", e.faits.suite or 0)
		joueur:SetAttribute("Fidele", e.faits.fidele or 0)
		joueur:SetAttribute("NuitsRecord", e.faits.nuits or 0)
		joueur:SetAttribute("Record", e.faits.record or 0)
		e.chargeOk = true
		E.rang(joueur, true)
		e.talents = {}
		for _, t in CONFIG.Talents do -- jamais plus de points que de rangs gagnés, même si une fiche en dit plus
			for _ = 1, math.min(type(res.talents) == "table" and tonumber(res.talents[t.id]) or 0, CONFIG.NiveauxTalent) do
				E.talent(joueur, t.id)
			end
		end
		cadeauDuJour(joueur, e)
		E.caisses(joueur)
	end

	-- Le verrou se renouvelle avec chaque sauvegarde : une par minute, décalées entre joueurs.
	task.spawn(function()
		while true do
			task.wait(60)
			for _, joueur in Players:GetPlayers() do
				task.spawn(ecrire, joueur, false)
				local e = etat[joueur]
				if e and e.chargeOk and e.passesDoute then -- Roblox n'avait pas répondu : un acheteur ne doit pas perdre son passe pour la soirée
					task.spawn(function()
						verifierPasses(joueur)
						if not e.passesDoute and etat[joueur] == e then
							o.rhabiller(joueur)
						end
					end)
				end
				task.wait(1)
			end
		end
	end)
	game:BindToClose(function()
		local reste = 0
		for _, joueur in Players:GetPlayers() do
			reste += 1
			task.spawn(function()
				E.partir(joueur)
				reste -= 1
			end)
		end
		while reste > 0 do
			task.wait()
		end
	end)

	---------------------------------------------------------------- Boutique en pièces

	function E.consommer(joueur, id)
		local e = etat[joueur]
		if e and (e.stock[id] or 0) > 0 then
			e.stock[id] -= 1
			return true
		end
		return false
	end

	function E.article(joueur, id, porter) -- `porter` : ce que le bouton annonçait. Un double-clic ne remet plus en place ce que le premier vient de changer
		local e, a = etat[joueur], ARTICLES[id]
		if not (e and a) then
			return
		elseif not e.chargeOk then
			o.alerte({ joueur }, "Ta sauvegarde se charge…", nil, 2)
			return
		end
		local function payer()
			if e.pieces.Value < a.prix then
				o.alerte({ joueur }, "Il te manque " .. (a.prix - e.pieces.Value) .. " pièces. Va voler quelque chose !", nil, 2)
				return false
			end
			e.pieces.Value -= a.prix
			o.flux(joueur, -a.prix, Achat.Shop, a.id)
			o.etape(joueur, 4, "Premier achat boutique")
			return true
		end
		if a.reserve and not aLeDroit(e, a) then
			return -- pas encore sorti : un vrai client ne le montre pas
		elseif a.conso then
			if (e.stock[id] or 0) >= STOCK_MAX then
				o.alerte({ joueur }, "Tes poches sont pleines : " .. STOCK_MAX .. " au maximum", nil, 2)
			elseif payer() then
				e.stock[id] = (e.stock[id] or 0) + 1
			end
		elseif aLeDroit(e, a) then
			local mis = e.equipe[a.slot] == id
			if type(porter) == "boolean" and porter == mis then
				return
			end
			e.equipe[a.slot], e.attente[a.slot] = not mis and id or nil, nil
			o.rhabiller(joueur)
		elseif a.passe then
			E.passe(joueur, a.passe)
		elseif a.rang then
			o.alerte({ joueur }, "Offert au rang " .. CONFIG.Rangs[a.rang].nom .. " : vole encore un peu", nil, 2.5)
		elseif payer() then
			e.possede[id] = true
			e.equipe[a.slot] = id
			o.rhabiller(joueur)
			local h = o.racine(joueur)
			if h then
				o.eclat(h.Position + Vector3.new(0, 3, 0), { OR, o.rgb(168, 92, 255) }, 60, { lumineux = true })
			end
		end
	end

	---------------------------------------------------------------- Quêtes du jour : comptées et payées ici, sur ce que le serveur a vu

	local function tirerListe(q) -- cinq tâches ni encaissées ni déjà dans la liste, tant qu'il en reste
		local neuves, encore = {}, {}
		for _, d in CONFIG.Quetes do
			if not q.pris[d.id] then
				table.insert(table.find(q.liste, d.id) and encore or neuves, d.id)
			end
		end
		hasard:Shuffle(neuves)
		table.move(encore, 1, #encore, #neuves + 1, neuves)
		q.liste = table.move(neuves, 1, math.min(#neuves, CONFIG.QuetesParJour), 1, {})
	end
	local function quetesDuJour(e)
		local jour, liste = os.time() // 86400, {}
		local q = e.quetes
		if q and q.pris and q.jour ~= jour then -- finies hier et jamais encaissées : payées quand même
			for _, d in CONFIG.Quetes do
				if table.find(q.liste, d.id) and not q.pris[d.id] and (q.faits[d.id] or 0) >= d.but then
					e.pieces.Value += d.pieces
				end
			end
		end
		if not q or q.jour ~= jour or not q.pris then -- nouveau jour, compteurs à zéro
			e.quetes = { jour = jour, faits = {}, pris = {}, liste = {} }
			tirerListe(e.quetes)
		end
		for k, id in e.quetes.liste do
			for _, d in CONFIG.Quetes do
				liste[k] = d.id == id and d or liste[k]
			end
		end
		return liste
	end
	function E.prendre(joueur, k) -- encaisser une tâche finie
		local e = etat[joueur]
		local q = e and e.chargeOk and quetesDuJour(e)[k]
		if q and not e.quetes.pris[q.id] and (e.quetes.faits[q.id] or 0) >= q.but then
			e.quetes.pris[q.id] = true
			o.gagner(joueur, q.pieces, "quete")
		end
	end
	function E.changer(joueur) -- cinq autres tâches, une fois par jour ; ce qui est fini est encaissé d'abord
		local e = etat[joueur]
		if not (e and e.chargeOk) then
			return
		end
		local liste = quetesDuJour(e)
		if e.quetes.change then
			return
		elseif e.pieces.Value < CONFIG.NouvelleListe then
			o.alerte({ joueur }, "Il te manque " .. (CONFIG.NouvelleListe - e.pieces.Value) .. " pièces. Va voler quelque chose !", nil, 2)
			return
		end
		e.pieces.Value -= CONFIG.NouvelleListe
		o.flux(joueur, -CONFIG.NouvelleListe, Achat.Shop, "liste")
		for k in liste do
			E.prendre(joueur, k)
		end
		e.quetes.change = true
		tirerListe(e.quetes)
	end
	-- La roue du hall. `ici` : il est bien devant. Rend la part où s'arrête chaque anneau, et le lot, si elle tourne ; ce qu'il gagne est écrit tout de suite, l'écran l'annonce quand elle s'arrête.
	local occupee = 0
	function E.tourner(joueur, ici, parle)
		local e, R = etat[joueur], CONFIG.Roue
		if not (e and e.chargeOk) then
			return
		elseif not ici then
			o.alerte({ joueur }, "Approche-toi de la roue", nil, 2)
			return
		elseif os.clock() < occupee then
			o.alerte({ joueur }, "La roue tourne déjà. Attends ton tour", nil, 2)
			return
		end
		e.roue = e.roue or {}
		local r = e.roue
		local libre = os.time() - (r.a or 0) >= R.repos -- `a` : quand il a fait son dernier tour gratuit
		if not libre and (r.plus or 0) < 1 then
			o.alerte({ joueur }, "Un tour par heure. Reviens un peu plus tard", nil, 2.5)
			return
		end
		if libre then
			r.a = os.time()
		else
			r.plus -= 1
		end
		local voix, arrets, lot = parle(), {}, nil
		for a, lots in R.anneaux do
			local parts = {}
			for k, l in lots do
				if voix or not l.vocal then
					table.insert(parts, k)
				end
			end
			arrets[a] = parts[hasard:NextInteger(1, #parts)]
			lot = lots[arrets[a]]
			if not lot.suivant then
				break
			end
		end
		local pieces, article = lot.pieces, nil
		if lot.article then -- un article qu'il n'a pas, de cette rareté ; sinon de la rareté d'en dessous ; sinon des pièces
			local _, choix = Catalogue.chances({ poids = { 1, 1, 1, 1 } }, e.possede)
			for n = lot.article, 1, -1 do
				if choix[n][1] then
					article = choix[n][hasard:NextInteger(1, #choix[n])].id
					e.possede[article] = true
					break
				end
			end
			pieces = not article and 60 or nil
		end
		if pieces then
			e.pieces.Value += pieces -- ni VIP, ni bonus : la roue reste petite
			o.flux(joueur, pieces, Achat.TimedReward, "roue")
		elseif lot.stock then
			e.stock[lot.stock] = (e.stock[lot.stock] or 0) + 1
		elseif lot.vocal then
			r.cles = (r.cles or 0) + 1
		elseif lot.encore then
			r.plus = (r.plus or 0) + 1
		end
		occupee = os.clock() + R.duree * #arrets + 0.8
		o.effetClient:FireAllClients("roue", arrets, joueur.UserId, article)
		return arrets, lot, article
	end
	function E.cle(joueur, ouvrir) -- dépense une clé si le salon s'ouvre vraiment
		local r = etat[joueur] and etat[joueur].roue
		if r and (r.cles or 0) > 0 then
			r.cles -= 1
			if not ouvrir(joueur, true) then
				r.cles += 1
			end
		end
	end
	function E.groupe(joueur) -- la tenue des membres du groupe
		local e = etat[joueur]
		if CONFIG.Groupe == 0 or not (e and e.chargeOk) or e.possede.combi_sarcelle then
			return
		end
		local ok, membre = pcall(joueur.IsInGroupAsync, joueur, CONFIG.Groupe)
		if ok and membre then
			e.possede.combi_sarcelle = true
			e.equipe.combinaison = "combi_sarcelle"
			o.rhabiller(joueur)
			o.alerte({ joueur }, "La tenue du groupe est à toi", OR, 3)
		else
			o.alerte({ joueur }, "Rejoins le groupe sur Roblox, puis reviens ici", nil, 4)
		end
	end
	-- Une caisse. Roblox interdit le hasard payant dans certains pays : sans réponse de lui, on ne vend pas.
	function E.caisses(joueur)
		local ok, regles = pcall(function()
			return game:GetService("PolicyService"):GetPolicyInfoForPlayerAsync(joueur)
		end)
		joueur:SetAttribute("Caisses", ok and regles ~= nil and regles.ArePaidRandomItemsRestricted == false or nil)
	end
	function E.caisse(joueur, k)
		local e, c = etat[joueur], Catalogue.Caisses[k]
		if not (e and c and e.chargeOk and joueur:GetAttribute("Caisses")) then
			return
		end
		local chances, lots = Catalogue.chances(c, e.possede)
		local tirage, lot = hasard:NextNumber() * 100, nil
		for r, part in chances do
			if part > 0 then
				lot = (not lot or tirage > 0) and lots[r] or lot
				tirage -= part
			end
		end
		if not lot then
			o.alerte({ joueur }, "Tu as déjà tout ce qu'elle contient", nil, 2.5)
			return
		elseif e.pieces.Value < c.prix then
			o.alerte({ joueur }, "Il te manque " .. (c.prix - e.pieces.Value) .. " pièces. Va voler quelque chose !", nil, 2)
			return
		end
		e.pieces.Value -= c.prix
		o.flux(joueur, -c.prix, Achat.Shop, "caisse" .. k)
		local a = lot[hasard:NextInteger(1, #lot)]
		e.possede[a.id] = true
		o.effetClient:FireClient(joueur, "caisse", k, a.id)
	end

	-- La carrière : tout ce que le serveur voit passer s'ajoute dans `faits`, pour de bon ; `nuit` repart de zéro à chaque partie (surnoms).
	local function somme(faits, raisons)
		local n = 0
		for _, r in raisons do
			n += faits[r] or 0
		end
		return n
	end
	local function reputation(e)
		local points, k = e.total.Value, 1
		for raison, valeur in CONFIG.Reputation do
			points += (e.faits[raison] or 0) * valeur
		end
		while CONFIG.Rangs[k + 1] and points >= CONFIG.Rangs[k + 1].points do
			k += 1
		end
		return k, points
	end
	function E.rang(joueur, arrive) -- arrive : la fiche vient d'être lue, on ne paie pas des rangs déjà gagnés
		local e = etat[joueur]
		local k = reputation(e)
		local avant = arrive and 0 or e.rang or 0
		if k <= avant then
			return
		end
		e.rang = k
		joueur:SetAttribute("Rang", CONFIG.Rangs[k].nom)
		joueur:SetAttribute("Niveau", k)
		for id, a in ARTICLES do
			e.possede[id] = e.possede[id] or a.rang ~= nil and a.rang <= k or nil
		end
		if not arrive then
			e.nuit.promu = true
			local prime = 0
			for i = avant + 1, k do
				prime += CONFIG.Rangs[i].pieces
			end
			o.gagner(joueur, prime, "rang")
			o.alerte({ joueur }, "Nouveau rang : " .. CONFIG.Rangs[k].nom .. " ! Un point de talent t'attend (menu, Quêtes)", OR, 5)
		end
	end
	local function points(e) -- les points de talent pas encore placés
		local n = (e.rang or 1) - 1
		for _, v in e.talents or {} do
			n -= v
		end
		return n
	end
	function E.talent(joueur, id) -- "" : tout reprendre
		local e = etat[joueur]
		if not (e and e.chargeOk) then
			return
		elseif id == "" then
			e.talents = {}
			return
		end
		for _, t in CONFIG.Talents do
			if t.id == id and points(e) > 0 and (e.talents[id] or 0) < CONFIG.NiveauxTalent then
				e.talents[id] = (e.talents[id] or 0) + 1
			end
		end
	end
	local function compter(joueur, e, raison, n)
		e.faits[raison] = (e.faits[raison] or 0) + n
		for _, s in CONFIG.Succes do
			if table.find(s.raisons, raison) then
				local total = somme(e.faits, s.raisons)
				for k, but in s.paliers do
					if total >= but and total - n < but then
						o.gagner(joueur, CONFIG.PiecesSucces[k], "succes")
						o.alerte({ joueur }, "Succès : " .. s.nom .. " " .. ("I"):rep(k) .. " (+$" .. CONFIG.PiecesSucces[k] * (e.passes.vip and 2 or 1) .. ")", OR, 4)
					end
				end
			end
		end
		E.rang(joueur)
	end

	-- Les nuits de suite : une victoire en ajoute une, une défaite (ou un départ) fait retomber à la moitié. Le record reste.
	-- Une caisse offerte toutes les cinq parties finies : gagnée en jouant, jamais vendue. Rien à perdre, rien qui expire.
	function E.fidele(joueur)
		local e = etat[joueur]
		if not (e and e.chargeOk) then
			return
		end
		local f = e.faits
		f.fidele = (f.fidele or 0) + 1
		if f.fidele >= CONFIG.Fidelite then
			f.fidele = 0
			local chances, lots = Catalogue.chances(Catalogue.Caisses[1], e.possede)
			local tirage, lot = hasard:NextNumber() * 100, nil
			for r, part in chances do
				if part > 0 then
					lot = (not lot or tirage > 0) and lots[r] or lot
					tirage -= part
				end
			end
			if lot then
				local a = lot[hasard:NextInteger(1, #lot)]
				e.possede[a.id] = true
				e.offerte = a.id
				task.delay(12, E.offrir, joueur) -- l'image de fin est passée
			else -- il a déjà tout
				e.pieces.Value += 150
			end
		end
		joueur:SetAttribute("Fidele", f.fidele)
	end
	function E.offrir(joueur)
		local e = etat[joueur]
		if e and e.offerte and joueur.Parent and not joueur:GetAttribute("EnPartie") then
			o.effetClient:FireClient(joueur, "caisse", 1, e.offerte)
			e.offerte = nil
		end
	end

	function E.nuits(joueur, gagne)
		local e = etat[joueur]
		if not (e and e.chargeOk) then
			return 0, 0
		end
		local f = e.faits
		f.suite = gagne and (f.suite or 0) + 1 or (f.suite or 0) // 2
		f.nuits = math.max(f.nuits or 0, f.suite)
		joueur:SetAttribute("Nuits", f.suite)
		joueur:SetAttribute("NuitsRecord", f.nuits)
		return f.suite, f.nuits
	end
	function E.record(joueur, valeur) -- le plus gros butin sorti en une partie ; rend le record, et s'il vient de tomber
		local e = etat[joueur]
		if not (e and e.chargeOk) then
			return 0, false
		end
		local avant = e.faits.record or 0
		e.faits.record = math.max(avant, valeur)
		joueur:SetAttribute("Record", e.faits.record)
		return e.faits.record, avant > 0 and valeur > avant
	end
	function E.quete(joueur, raison, n)
		local e = etat[joueur]
		if e then
			e.nuit = e.nuit or {}
			e.nuit[raison] = (e.nuit[raison] or 0) + n
		end
		if not (e and e.chargeOk) then -- pas avant la fiche : elle remplacerait ce qu'on vient de compter
			return
		end
		compter(joueur, e, raison, n)
		if raison == "victoire" then
			local partie = game:GetService("ReplicatedStorage"):FindFirstChild("PartieEnCours")
			local lieu = partie and partie:GetAttribute("Lieu")
			if lieu and not e.faits["gagne_" .. lieu] then
				e.faits["gagne_" .. lieu] = 1
				compter(joueur, e, "lieu", 1)
			end
			if partie and partie:GetAttribute("Diff") == "cauchemar" then
				compter(joueur, e, "cauchemar", 1)
			end
		end
		for _, q in quetesDuJour(e) do
			local faits = e.quetes.faits
			local avant = faits[q.id] or 0
			if avant < q.but and table.find(q.raisons, raison) then
				faits[q.id] = math.min(avant + n, q.but)
				if faits[q.id] == q.but then
					o.alerte({ joueur }, "Tâche finie : " .. q.texte .. ". Ta prime t'attend au hall", OR, 4)
				end
			end
		end
	end

	function E.code(joueur, saisi)
		local e = etat[joueur]
		if not e or os.clock() < (e.prochainCode or 0) then -- pas d'essais en rafale
			return
		end
		e.prochainCode = os.clock() + 2
		local code = saisi:upper()
		local montant = CODES[code]
		if not e.chargeOk then
			o.alerte({ joueur }, "Ta sauvegarde se charge…", nil, 2)
		elseif not montant then
			o.alerte({ joueur }, "Ce code n'existe pas", nil, 2)
		elseif e.codes[code] then
			o.alerte({ joueur }, "Tu as déjà utilisé ce code", nil, 2)
		else
			e.codes[code] = true -- enregistré dans la même fiche que les pièces
			e.pieces.Value += montant
			o.flux(joueur, montant, Achat.Gameplay, "code")
			o.alerte({ joueur }, "Code accepté : +$" .. montant, VERT, 3)
		end
	end

	---------------------------------------------------------------- Robux : Game Passes et Developer Products

	function E.passe(joueur, nom)
		local passe, e = CONFIG.Passes[nom], etat[joueur]
		if not (passe and e) then
			return
		elseif passe.id == 0 then
			o.alerte({ joueur }, "Bientôt disponible !", OR, 2)
		elseif not e.passes[nom] then
			MarketplaceService:PromptGamePassPurchase(joueur, passe.id)
		end
	end
	function E.pack(joueur, k)
		local pack = CONFIG.Packs[k]
		if not pack then
			return
		elseif pack.id == 0 then
			o.alerte({ joueur }, "Bientôt disponible !", OR, 2)
		elseif not (etat[joueur] and etat[joueur].chargeOk and magasin) then
			o.alerte({ joueur }, "Un instant : ta sauvegarde se charge", nil, 2.5)
		else
			MarketplaceService:PromptProductPurchase(joueur, pack.id)
		end
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(joueur, _, achete)
		if not achete then
			return
		end
		-- L'événement ne suffit pas : on attend que Roblox confirme que le joueur possède bien le passe.
		for _ = 1, 10 do
			local e = etat[joueur]
			if not e then
				return
			end
			local avant = table.clone(e.passes)
			verifierPasses(joueur)
			for nom in e.passes do
				if not avant[nom] then
					o.alerte({ joueur }, CONFIG.Passes[nom].nom .. " : c'est à toi, merci !", OR, 3)
					return
				end
			end
			task.wait(6)
		end
	end)

	MarketplaceService.ProcessReceipt = function(recu)
		local Decision = Enum.ProductPurchaseDecision
		local joueur = Players:GetPlayerByUserId(recu.PlayerId)
		local e = joueur and etat[joueur]
		if not (e and e.chargeOk and magasin) or e.recuEnCours then
			return Decision.NotProcessedYet -- Roblox représentera le reçu
		end
		if table.find(e.recus, recu.PurchaseId) then
			return Decision.PurchaseGranted -- déjà donné et déjà écrit
		end
		local pack
		for _, p in CONFIG.Packs do
			pack = p.id ~= 0 and p.id == recu.ProductId and p or pack
		end
		if not pack then
			warn("Produit inconnu dans Config.Packs : " .. recu.ProductId)
			return Decision.NotProcessedYet
		end
		local function crediter(signe)
			e.pieces.Value += signe * (pack.pieces or 0)
			for id, n in pack.stock or {} do
				e.stock[id] = math.max((e.stock[id] or 0) + signe * n, 0)
			end
		end
		-- Le contenu et le numéro du reçu partent dans la même écriture : l'un ne peut pas exister sans l'autre.
		e.recuEnCours = true
		crediter(1)
		table.insert(e.recus, recu.PurchaseId)
		local retire = #e.recus > RECUS_MAX and table.remove(e.recus, 1) or nil
		local ecrit = ecrire(joueur, false)
		e.recuEnCours = nil
		if not ecrit then
			crediter(-1)
			table.remove(e.recus, table.find(e.recus, recu.PurchaseId))
			if retire then
				table.insert(e.recus, 1, retire)
			end
			return Decision.NotProcessedYet
		end
		if pack.pieces then
			o.flux(joueur, pack.pieces, Achat.IAP, pack.nom)
		end
		o.alerte({ joueur }, pack.nom .. " ! Merci pour ton soutien", OR, 3)
		return Decision.PurchaseGranted
	end

	function E.infos(joueur)
		local e = etat[joueur]
		if not e then
			return nil
		end
		local packs, passes = {}, {}
		for k, p in CONFIG.Packs do
			packs[k] = { nom = p.nom, pieces = p.pieces, effet = p.effet, dispo = p.id ~= 0 }
		end
		for nom, p in CONFIG.Passes do
			passes[nom] = { nom = p.nom, effet = p.effet, dispo = p.id ~= 0, possede = e.passes[nom] == true }
		end
		local quetes = {}
		for k, q in quetesDuJour(e) do
			quetes[k] = { texte = q.texte, icone = q.icone, but = q.but, pieces = q.pieces, fait = e.quetes.faits[q.id] or 0, pris = e.quetes.pris[q.id] == true }
		end
		local k, reputes = reputation(e)
		local carriere = { rang = k, points = reputes, talents = e.talents or {}, libres = points(e), promu = e.nuit ~= nil and e.nuit.promu == true, succes = {} }
		for i, s in CONFIG.Succes do
			carriere.succes[i] = somme(e.faits, s.raisons)
		end
		return { carriere = carriere, quetes = quetes, change = e.quetes.change == true, roue = { reste = math.max(0, (e.roue and e.roue.a or 0) + CONFIG.Roue.repos - os.time()), tours = (e.roue and os.time() - (e.roue.a or 0) < CONFIG.Roue.repos and 0 or 1) + (e.roue and e.roue.plus or 0), cles = e.roue and e.roue.cles or 0 }, charge = e.chargeOk, possede = e.possede, equipe = e.equipe, stock = e.stock, packs = packs, passes = passes, serie = e.serie or 0, reglages = e.reglages, classement = E.classement }
	end

	---------------------------------------------------------------- Classement mondial (même magasin que l'onglet « Global » de Roblox)

	E.classement = {}
	task.spawn(function()
		while true do
			local liste = {}
			local ok, pages = pcall(function()
				return rang:GetSortedAsync(false, 10)
			end)
			if ok then
				for k, entree in pages:GetCurrentPage() do
					local okNom, nom = pcall(Players.GetNameFromUserIdAsync, Players, tonumber(entree.key) or 0)
					liste[k] = { nom = okNom and nom or "Voleur inconnu", total = entree.value }
				end
			end
			if #liste == 0 then -- jeu pas encore publié, ou personne : les joueurs présents
				for j, e in etat do
					if e.total then -- pas le cerf joué par l'ordinateur
						table.insert(liste, { nom = j.DisplayName, total = e.total.Value })
					end
				end
				table.sort(liste, function(a, b)
					return a.total > b.total
				end)
			end
			E.classement = liste
			o.afficherClassement(liste)
			task.wait(ok and #liste > 0 and 120 or 20)
			for _, joueur in Players:GetPlayers() do -- le rang suit les fiches chargées
				local e = etat[joueur]
				if okRang and magasin and e and e.chargeOk and e.total.Value > 0 then
					pcall(rang.SetAsync, rang, tostring(joueur.UserId), e.total.Value)
				end
			end
		end
	end)
	-- Où : dit d'avance à tout le monde, pour que le raton qu'on voit mourir et le corps qui reste soient au même endroit. Rend { place, nom de la pose }.
	function E.chute(genre, hp)
		local V, Players = Vector3.new, game:GetService("Players")
		local filtre, ignores = CONFIG.rayon(), {}
		filtre.RespectCanCollide = true
		for _, j in Players:GetPlayers() do
			table.insert(ignores, j.Character)
		end
		for _, etiquette in { "CerfBot", "Complice" } do
			for _, x in game:GetService("CollectionService"):GetTagged(etiquette) do
				table.insert(ignores, x)
			end
		end
		filtre.FilterDescendantsInstances = ignores
		local function sol(p) -- le sol sous un point, sinon celui du chasseur
			local r = workspace:Raycast(p + V(0, 2, 0), V(0, -12, 0), filtre)
			return V(p.X, r and r.Position.Y or hp.Position.Y - 3, p.Z)
		end
		local sens = (hp.CFrame.LookVector * V(1, 0, 1)).Unit
		local pieds, g = CFrame.lookAlong(sol(hp.Position), sens), CONFIG.gisant(genre)
		local vers = (pieds * CFrame.new(g.ici)).Position - pieds.Position
		vers *= V(1, 0, 1)
		local mur = workspace:Raycast(pieds.Position + V(0, 2, 0), vers.Unit * (vers.Magnitude + 2), filtre) -- jamais dans un mur : le corps reste de ce côté
		local la = sol(pieds.Position + vers.Unit * (mur and math.clamp(mur.Distance - 2, 2, vers.Magnitude) or vers.Magnitude))
		return { CFrame.lookAlong(la + V(0, g.ici.Y, 0), sens) * g.tour, g.nom }
	end
	-- Un mort : la pose étudiée, posé au ras du sol, et plus rien ne bouge.
	function E.coucher(corps, fin, parent)
		local V = Vector3.new
		local pose = CONFIG.pose(fin[2])
		for _, d in corps:GetDescendants() do
			if d:IsA("Light") or d:IsA("AnimationController") or d:IsA("BallSocketConstraint") or d:IsA("ProximityPrompt") then
				d:Destroy()
			elseif d:IsA("BasePart") then
				d.Anchored, d.CanCollide, d.CanTouch, d.CanQuery = true, false, false, false
			end
		end
		if not corps:FindFirstChild("HumanoidRootPart") then
			corps:Destroy()
			return corps
		end
		Catalogue.grimacer(corps, "Clin")
		local poser = CONFIG.articuler(corps)
		poser(fin[1] + V(0, CONFIG.poserAuSol(corps, poser, fin[1], pose), 0), pose)
		corps.Name, corps.Parent = "CorpsMou", parent
		return corps
	end
	-- Une tache de sang sous le point `ici` : un cerne noir, une flaque, des gouttes étirées qui rayonnent, un reflet. `poser(longueur, largeur, cadre, couleur)`.
	-- Chaque goutte cherche le vrai sol sous ses deux bouts, et disparaît s'il n'y en a pas : au bord d'une marche ou contre un meuble, rien ne flotte.
	function E.sang(ici, ampleur, poser)
		local V, rng, n = Vector3.new, Random.new(), 0
		local function solSous(x, z, y, fond) -- la hauteur du sol, ou nil
			local filtre = CONFIG.rayon()
			for _ = 1, 8 do
				local r = workspace:Raycast(V(x, y, z), V(0, -fond, 0), filtre)
				if not r then
					return nil
				end
				local p = r.Instance
				-- Ni une boîte de collision invisible, ni un corps, ni ce qui bouge ou s'emporte (butin, porte, objet à lancer) : on regarde dessous.
				if p.Transparency < 0.9 and p.Anchored and p.Parent and not p.Parent:FindFirstChildOfClass("Humanoid") and math.max(p.Size.X, p.Size.Y, p.Size.Z) >= 3 and p.Name ~= "Morceau" then
					return r.Normal.Y > 0.96 and r.Position.Y or nil
				end
				filtre:AddToFilter(p)
			end
			return nil
		end
		local sol = solSous(ici.X, ici.Z, ici.Y, 9)
		if not sol then
			return
		end
		local function goutte(g, bord, couleur, y)
			n += 1
			poser((g[3] + bord) * ampleur, (g[4] + bord) * ampleur, CFrame.new(ici.X + g[1] * ampleur, y + 0.03 + n * 0.0015, ici.Z + g[2] * ampleur) * CFrame.Angles(0, g[5], 0), couleur)
		end
		local function tient(g) -- le même sol sous le milieu et sous les bords
			local c, s, y = math.cos(g[5]), math.sin(g[5]), nil
			for _, b in { { 0, 0 }, { 0.5, 0 }, { -0.5, 0 }, { 0, 0.5 }, { 0, -0.5 } } do
				local l, w = b[1] * g[3], b[2] * g[4]
				local h = solSous(ici.X + (g[1] + l * c + w * s) * ampleur, ici.Z + (g[2] - l * s + w * c) * ampleur, sol + 1.5, 2)
				if not h or math.abs(h - sol) > 0.3 or y and math.abs(h - y) > 0.06 then
					return nil
				end
				y = h
			end
			return y
		end
		local candidates, gardees = {}, {}
		for k = 1, 11 do
			local a = k * math.pi * 2 / 11 + rng:NextNumber(-0.2, 0.2)
			local d, l = rng:NextNumber(1.5, 2), rng:NextNumber(1, 2.4)
			table.insert(candidates, { math.cos(a) * d, math.sin(a) * d, l, rng:NextNumber(0.5, 0.8), -a })
			if k % 2 == 0 then
				local loin = d + l + rng:NextNumber(0, 0.9)
				table.insert(candidates, { math.cos(a) * loin, math.sin(a) * loin, 0.6, 0.5, -a })
			end
		end
		for _, taille in { 1, 0.6, 0.3 } do -- la flaque rapetisse jusqu'à tenir
			local g = { 0, 0, 3.4 * taille, 3 * taille, 0 }
			local y = tient(g)
			if y then
				table.insert(gardees, { g, y, taille })
				break
			end
		end
		for _, g in candidates do
			local y = tient(g)
			if y then
				table.insert(gardees, { g, y })
			end
		end
		for passe, couleur in { o.rgb(34, 2, 6), o.rgb(142, 8, 16) } do
			for _, d in gardees do
				goutte(d[1], passe == 1 and 0.22 or 0, couleur, d[2])
			end
		end
		if gardees[1] and gardees[1][3] == 1 then
			goutte({ -0.6, -0.5, 0.9, 0.4, 0.6 }, 0, o.rgb(214, 66, 66), gardees[1][2])
		end
	end
	return E
end
