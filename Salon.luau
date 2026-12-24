-- Trash Bandits — qui joue avec qui. À mettre dans ServerScriptService (ModuleScript nommé Salon).
-- Public : bouton JOUER ou cercle de lumière ; un joueur resté seul est envoyé vers un serveur où quelqu'un attend.
-- Privé : un serveur réservé et un code à donner aux copains. Les téléportations ne marchent que dans le jeu publié.
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local MemoryStoreService = game:GetService("MemoryStoreService")
local RunService = game:GetService("RunService")
local SocialService = game:GetService("SocialService")
local TeleportService = game:GetService("TeleportService")

return function(o)
	local CONFIG, S = o.CONFIG, {}
	local EN_STUDIO = RunService:IsStudio()
	local LETTRES = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" -- sans I, O, 0 ni 1 : on se les dicte
	local DUREE_CODE = 6 * 3600
	local prive = game.PrivateServerId ~= ""
	o.tableau:SetAttribute("Prive", prive)

	local function dansLeCercle(joueur)
		local h = o.racine(joueur)
		return h ~= nil and ((h.Position - o.cercle) * Vector3.new(1, 0, 1)).Magnitude < 7.5
	end
	-- La file : cercle ou bouton, dans l'ordre d'arrivée.
	local ordre, premierA = {}, nil -- premierA : depuis quand quelqu'un attend
	function S.file()
		for _, j in Players:GetPlayers() do
			local dedans = o.pret(j) and (j:GetAttribute("EnFile") == true or dansLeCercle(j))
			local k = table.find(ordre, j)
			if dedans and not k then
				table.insert(ordre, j)
			elseif not dedans and k then
				table.remove(ordre, k)
			end
		end
		for k = #ordre, 1, -1 do
			if not ordre[k].Parent then
				table.remove(ordre, k)
			end
		end
		local file = table.move(ordre, 1, math.min(#ordre, CONFIG.JoueursMax), 1, {})
		premierA = #file > 0 and (premierA or os.clock()) or nil
		o.tableau:SetAttribute("File", #file)
		return file
	end
	function S.besoin()
		local assez = EN_STUDIO or o.tableau:GetAttribute("Presse") or premierA and os.clock() - premierA > CONFIG.BotCerf.attenteSeul -- personne d'autre : le cerf sera un bot
		return assez and 1 or CONFIG.JoueursMin
	end

	local CHOIX = { Lieu = "Lieux", Difficulte = "Difficultes" }
	local function partir(joueurs, options, donnees) -- chacun emporte ses choix : l'autre serveur ne les connaît pas
		donnees.choix = {}
		for _, j in joueurs do
			donnees.choix[tostring(j.UserId)] = { Lieu = j:GetAttribute("Lieu"), Difficulte = j:GetAttribute("Difficulte") }
		end
		options:SetTeleportData(donnees)
		local ok, err = pcall(TeleportService.TeleportAsync, TeleportService, game.PlaceId, joueurs, options)
		if not ok then
			warn("Téléportation ratée : " .. tostring(err))
			o.alerte(joueurs, "Le voyage a raté. Réessaie dans un instant.", nil, 3)
		end
		return ok
	end

	---------------------------------------------------------------- Public : regrouper les joueurs seuls

	local attente = not EN_STUDIO and MemoryStoreService:GetSortedMap("TrashBandits_Attente") or nil
	local prochain, seulDepuis = 0, nil
	function S.chercherAilleurs(file)
		if #file == 0 then
			seulDepuis = nil
		end
		if not attente or prive or #file ~= 1 or os.clock() < prochain then
			return
		end
		prochain, seulDepuis = os.clock() + 8, seulDepuis or os.clock()
		task.spawn(function()
			local seul = file[1]
			pcall(attente.SetAsync, attente, game.JobId, Players.MaxPlayers - #Players:GetPlayers(), 20, 1)
			if os.clock() - seulDepuis < 15 then
				return
			end
			local ok, liste = pcall(attente.GetRangeAsync, attente, Enum.SortDirection.Ascending, 20)
			for _, s in ok and liste or {} do
				-- Toujours vers l'identifiant le plus petit : deux joueurs seuls ne se croisent pas en échangeant leurs serveurs.
				if s.key < game.JobId and s.value > 0 and seul.Parent and seul:GetAttribute("EnFile") == true and o.manche() == nil then
					o.alerte({ seul }, "Un autre raton attend : on te l'amène…", o.VIOLET, 5)
					local options = Instance.new("TeleportOptions")
					options.ServerInstanceId = s.key
					partir({ seul }, options, { file = true })
					return
				end
			end
		end)
	end

	function S.fermer() -- la partie part : on n'envoie plus personne ici attendre cinq minutes
		if attente and not prive then
			task.spawn(pcall, attente.RemoveAsync, attente, game.JobId)
		end
	end

	---------------------------------------------------------------- Privé

	local codes = not EN_STUDIO and MemoryStoreService:GetHashMap("TrashBandits_Codes") or nil
	local dernier = setmetatable({}, { __mode = "k" })
	local function pasTropVite(joueur)
		if os.clock() - (dernier[joueur] or -10) < 3 then
			return false
		elseif not codes then
			o.alerte({ joueur }, "Les parties privées marchent une fois le jeu publié", nil, 3)
			return false
		end
		dernier[joueur] = os.clock()
		return true
	end
	function S.creer(joueur)
		if not pasTropVite(joueur) then
			return
		end
		local code, id = "", HttpService:GenerateGUID(false)
		for _ = 1, 6 do
			local k = math.random(#LETTRES)
			code ..= LETTRES:sub(k, k)
		end
		local pris = false
		local ok = pcall(function()
			codes:UpdateAsync(code, function(ancien)
				pris = ancien ~= nil
				return not pris and id or nil
			end, DUREE_CODE)
		end)
		if not ok or pris then
			o.alerte({ joueur }, "Pas de place privée libre. Réessaie.", nil, 2.5)
			return
		end
		local groupe = { joueur } -- et son groupe Roblox, s'il en a un ici
		if joueur.PartyId ~= "" then
			local okGroupe, membres = pcall(SocialService.GetPlayersByPartyId, SocialService, joueur.PartyId)
			for _, m in okGroupe and membres or {} do
				if m ~= joueur then
					table.insert(groupe, m)
				end
			end
		end
		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = id
		partir(groupe, options, { code = code })
	end
	function S.rejoindre(joueur, code)
		code = type(code) == "string" and #code < 20 and code:upper():gsub("[^%w]", "") or ""
		if #code ~= 6 then
			o.alerte({ joueur }, "Un code fait 6 lettres ou chiffres", nil, 2)
			return
		elseif not pasTropVite(joueur) then
			return
		end
		local ok, id = pcall(codes.GetAsync, codes, code)
		if not ok or type(id) ~= "string" then
			o.alerte({ joueur }, "Aucune partie privée avec ce code", nil, 2.5)
			return
		end
		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = id
		partir({ joueur }, options, { code = code })
	end
	function S.quitterPrive(joueur)
		if prive and pasTropVite(joueur) then
			local options = Instance.new("TeleportOptions")
			options.ForcePublicServer = true
			partir({ joueur }, options, {})
		end
	end

	-- À l'arrivée : le code s'affiche pour tout le serveur privé ; un joueur déplacé retrouve sa place dans la file.
	function S.accueillir(joueur)
		local ok, infos = pcall(joueur.GetJoinData, joueur)
		local d = ok and infos and infos.TeleportData
		if type(d) ~= "table" then
			return
		end
		if prive and codes and type(d.code) == "string" and #d.code == 6 and not o.tableau:GetAttribute("Code") then
			-- Ces données passent par le client : on n'affiche le code que s'il existe vraiment.
			local okCode, id = pcall(codes.GetAsync, codes, d.code)
			if okCode and id then
				o.tableau:SetAttribute("Code", d.code)
			end
		end
		local choix = type(d.choix) == "table" and d.choix[tostring(joueur.UserId)]
		for cle, liste in type(choix) == "table" and CHOIX or {} do -- passé par le client : seulement ce qui existe
			if type(choix[cle]) == "string" and CONFIG[liste][choix[cle]] and joueur:GetAttribute(cle) == nil then
				joueur:SetAttribute(cle, choix[cle])
			end
		end
		if d.file == true then
			joueur:SetAttribute("EnFile", true)
		end
	end
	---------------------------------------------------------------- Le plan de chaque lieu (rangé ici : Partie et Maison sont presque pleins)
	-- La maison se construit avant qu'on connaisse le lieu. `agencer` abat donc des murs et en monte d'autres, pendant l'écran noir : aucun des cinq lieux n'a le même plan.
	-- Repère : trois colonnes (x = -28, 0, 28) et quatre rangées (z = -42, -14, 14, 42) de pièces de 28 studs ; le couloir est la colonne du milieu, entre deux cloisons à x = ±5,5.
	-- Dans PLANS : { "x", ±14, z } un mur entre deux colonnes, { "z", z, x } entre deux rangées, { "c", ±5.5, z } une cloison du couloir.
	local V, C, M, LONG = Vector3.new, Color3.fromRGB, Enum.Material, 13.7
	local COULOIR = { { "c", -5.5, -42 }, { "c", 5.5, -42 }, { "c", 5.5, -14 }, { "c", -5.5, 14 }, { "c", 5.5, 14 } }
	local PLANS = {
		chateau = { COULOIR, { { "z", -28, 0 }, { "z", 0, 0 }, { "z", -28, 28 }, { "z", 0, -28 } } }, -- une nef, et deux longues salles
		chalet = { { { "c", 5.5, -14 }, { "c", 5.5, 14 }, { "x", 14, -14 }, { "x", 14, 14 }, { "z", 0, 28 }, { "z", -28, 28 } } }, -- tout l'est d'un seul tenant
		abandonnee = { { { "z", -28, 28 }, { "z", 0, -28 }, { "x", 14, -42 }, { "x", -14, 14 } } }, -- des murs crevés ; le couloir, lui, est effondré
		backrooms = { COULOIR, { { "x", 14, -42 }, { "x", 14, -14 }, { "x", 14, 14 }, { "x", -14, -42 }, { "x", -14, 14 }, { "z", -28, -28 }, { "z", -28, 0 }, { "z", -28, 28 }, { "z", 0, -28 }, { "z", 0, 0 }, { "z", 0, 28 }, { "z", 28, 0 }, { "z", 28, 28 }, { "z", 28, -28 } } },
	}
	local function oter(p, o) -- jamais une invite qui pointe vers un objet détruit
		for _, q in p:GetDescendants() do
			if q:IsA("ProximityPrompt") then
				o.actions[q] = nil
			end
		end
		p:Destroy()
	end
	local function ici(p)
		return p:IsA("Model") and p:GetPivot().Position or p:IsA("BasePart") and p.Position
	end
	local function abattre(maison, mur, o)
		local enX = mur[1] == "z" -- le mur court le long de X
		for _, p in maison.dossier:GetChildren() do
			local q = ici(p)
			if q and q.Y > 1 and q.Y < 13.05 then
				local travers, long = enX and q.Z - mur[2] or q.X - mur[2], enX and q.X - mur[3] or q.Z - mur[3]
				local accroche = p:IsA("Model") and p.Name ~= "Applique" -- un meuble posé au sol reste ; une étagère pendue tombe avec son mur
				if math.abs(long) < LONG and math.abs(travers) < (accroche and 2.2 or 1.36) and (not accroche or q.Y > 3.4) and p.Name ~= "Poutre" and p.Name ~= "Armoire" then
					oter(p, o)
				end
			end
		end
		for k = #maison.murs, 1, -1 do
			local d = maison.murs[k]
			if mur[1] ~= "c" and d[1].Y > 0 and d[1].Y < 13 and d[3] == enX and (d[1] - (enX and V(mur[3], d[1].Y, mur[2]) or V(mur[2], d[1].Y, mur[3]))).Magnitude < 2 then
				table.remove(maison.murs, k)
			end
		end
	end
	local function ranger(maison) -- les listes de la maison, sans ce qui vient de disparaître
		local d = maison.dossier
		local function garder(liste, test)
			for k = #liste, 1, -1 do
				if not test(liste[k]) then
					table.remove(liste, k)
				end
			end
		end
		garder(maison.lampes, function(l) return l.part:IsDescendantOf(d) and l.lumiere:IsDescendantOf(d) end)
		garder(maison.armoires, function(a) return a:IsDescendantOf(d) end)
		garder(maison.tiroirs, function(t) return t.boite:IsDescendantOf(d) end)
		-- Les trous de raton marchent par deux ; s'il en reste un seul de trop, les trois derniers forment une ronde.
		garder(maison.trous, function(t) return t[1]:IsDescendantOf(d) end)
		local n = #maison.trous
		for k, t in maison.trous do
			local suivant = n % 2 == 1 and k > n - 3 and (k == n and math.max(n - 2, 1) or k + 1) or k + (k % 2 == 1 and 1 or -1)
			t[1]:SetAttribute("Sortie", maison.trous[suivant][2])
		end
	end
	local function sansEtage(maison, o) -- les Backrooms tiennent sur un seul niveau : ni étage, ni balcon, ni escalier qui monte. La cave reste, par sa trappe et par son escalier.
		local MONTE = { Marche = true, Rampe = true, Joue = true, Barreau = true, Rambarde = true }
		for _, p in maison.dossier:GetChildren() do
			local q = ici(p) or p:IsA("TrussPart") and p.Position
			if q then
				local bas = p:IsA("BasePart") and q.Y - p.Size.Y / 2 or q.Y
				local hall = q.X > -14 and q.X < -6.4 and q.Z > -23 and q.Z < -2 and q.Y > 1 and MONTE[p.Name]
				local galerie = p.Name ~= "Armoire" and q.Z > 34 and q.Z < 53 and q.X > 8.2 and q.X < 13.9 and q.Y > 1 and (MONTE[p.Name] or p.Name == "Salon")
				local balcon = q.Z < -57 and q.Z > -70 and q.Y > 0.6 and (p.Name == "Balcon" or p.Name == "MarcheEscalier" or p.Name == "Limon" or p.Name == "Rambarde" or p.Name == "Barreau" or p.Name == "Poteau" or p:IsA("TrussPart")
					or p:IsA("BasePart") and p.Transparency == 1 and q.X < -13 and p.Size.X > 10)
				if q.Y > 13.95 or hall or galerie or balcon or bas > 11.4 and (p.Name == "Salon" or p.Name == "Balcon") then
					oter(p, o)
				end
			end
		end
		for _, liste in { maison.ailleurs, maison.lattes, maison.dehors } do
			for k = #liste, 1, -1 do
				if liste[k].Y > 13 then
					table.remove(liste, k)
				end
			end
		end
		for k = #maison.murs, 1, -1 do
			if maison.murs[k][1].Y > 13 then
				table.remove(maison.murs, k)
			end
		end
	end
	function S.agencer(maison, id, o) -- avant le décor du lieu, qui repeint ce qui reste
		if id == "backrooms" then
			sansEtage(maison, o)
		end
		for _, liste in PLANS[id] or {} do
			for _, mur in liste do
				abattre(maison, mur, o)
			end
		end
		if PLANS[id] then
			ranger(maison)
		end
	end
	local BATIR = {}
	function BATIR.chateau(b, rng, libre, lumiere, _, _, maison) -- la nef : deux rangs de colonnes, un grand tapis, des arcs d'un pilier à l'autre
		local PIERRE, SOMBRE = C(104, 100, 108), C(70, 66, 76)
		for _, s in { -1, 1 } do
			for k = 0, 11 do
				local z = -52.5 + k * 7
				if not (s < 0 and z > -29 and z < 1) then -- l'escalier est là
					b(V(12, 1.9, 1.9), V(s * 7.4, 7, z), PIERRE, M.Slate, true, true)
					b(V(2.8, 1.3, 2.8), V(s * 7.4, 1.65, z), SOMBRE, M.Slate, true)
					b(V(3, 0.9, 3), V(s * 7.4, 12.4, z), SOMBRE, M.Slate)
					if k % 3 == (s < 0 and 0 or 1) then -- une torche, côté tapis ; elle s'éteint avec le courant, comme celles des murs
						b(V(0.3, 2.2, 0.3), V(s * 6, 7.6, z), C(62, 42, 30), M.Wood, false, false, CFrame.Angles(0, 0, math.rad(s * 18)))
						local flamme = b(V(0.6, 0.9, 0.6), V(s * 5.7, 9.1, z), C(255, 150, 74), M.Neon)
						table.insert(maison.lampes, { part = flamme, lumiere = lumiere(flamme, 22, 1.3, C(255, 150, 74)), teinte = C(255, 150, 74) })
					end
					if k < 11 and not (s < 0 and k == 3) then
						b(V(1.1, 1.1, 5), V(s * 7.4, 12.3, z + 3.5), PIERRE, M.Slate)
						for _, e in { -1, 1 } do -- l'arc
							b(V(0.9, 0.8, 2.2), V(s * 7.4, 11.4, z + 3.5 + e * 1.75), PIERRE, M.Slate, false, false, CFrame.Angles(math.rad(e * 34), 0, 0))
						end
					end
				end
			end
		end
	end
	function BATIR.chalet(b, rng, libre, lumiere) -- le grand séjour : des poteaux de sapin là où étaient les murs, et une cheminée ouverte des deux côtés
		local SAPIN, FONCE, GALET, NOIR = C(142, 96, 60), C(98, 64, 42), C(104, 98, 92), C(26, 22, 20)
		for _, p in { V(14, 0, -28), V(14, 0, -14), V(14, 0, 0), V(14, 0, 14), V(14, 0, 27), V(28, 0, -28) } do
			if libre(p + V(0, 6, 0), V(1.8, 8, 1.8)) then
				b(V(12, 1.5, 1.5), p + V(0, 7, 0), SAPIN, M.Wood, true, true)
				b(V(0.5, 2, 2), p + V(0, 1.25, 0), FONCE, M.Wood, false, true)
				for _, e in { -1, 1 } do -- les liens de charpente
					b(V(0.7, 4.4, 0.7), p + V(0, 10.8, e * 1.9), FONCE, M.Wood, false, false, CFrame.Angles(math.rad(e * 42), 0, 0))
				end
			end
		end
		for _, x in { 14 } do
			b(V(1.1, 1.2, 55), V(x, 12.3, -0.5), FONCE, M.Wood)
		end
		for _, z in { -28, 0 } do
			b(V(27, 1.2, 1.1), V(28, 12.3, z), FONCE, M.Wood)
		end
		local c = V(28, 0, 0) -- la cheminée
		b(V(8, 1.2, 4), c + V(0, 1.6, 0), GALET, M.Cobblestone, true)
		for _, s in { -1, 1 } do
			b(V(1.8, 5, 3.4), c + V(s * 3.1, 4.6, 0), GALET, M.Cobblestone, true)
			b(V(5, 0.5, 0.5), c + V(0, 2.5 + (s + 1) * 0.2, s * 0.5), FONCE, M.Wood, false, false, CFrame.Angles(0, s * 0.2, 0))
		end
		b(V(9, 0.8, 4.4), c + V(0, 7.4, 0), FONCE, M.Wood, true)
		b(V(5.4, 5.3, 3), c + V(0, 10.4, 0), GALET, M.Cobblestone, true)
		b(V(4.4, 0.1, 2.6), c + V(0, 2.25, 0), NOIR, M.Slate)
		local braise = b(V(2.6, 0.3, 1.1), c + V(0, 2.45, 0), C(255, 110, 40), M.Neon)
		local feu = Instance.new("Fire")
		feu.Size, feu.Heat, feu.Parent = 4, 6, braise
		lumiere(braise, 24, 1.6, C(255, 146, 76))
	end
	function BATIR.abandonnee(b, rng, _, _, couleur) -- ce qui reste des murs crevés, et l'éboulis qui coupe le couloir : on passe par les pièces
		local BOIS, GRAVAT = C(82, 64, 48), C(112, 104, 94)
		for _, mur in PLANS.abandonnee[1] do
			local enX = mur[1] == "z"
			local function reste(d, l, y, h, ep) -- un pan : décalage le long du mur, longueur, bas, hauteur
				b(enX and V(l, h, ep or 1) or V(ep or 1, h, l), enX and V(mur[3] + d, 1 + y + h / 2, mur[2]) or V(mur[2], 1 + y + h / 2, mur[3] + d), couleur, M.Plaster, true)
			end
			for _, s in { -1, 1 } do
				local d = 13.5 -- de plus en plus bas en allant vers la brèche
				for k = 1, 4 do
					local l = rng:NextNumber(1.3, 1.9)
					reste(s * (d - l / 2), l, 0, math.max(12 - (k - 1) * rng:NextNumber(2.4, 3.4), 1.6))
					reste(s * (d - l / 2), l, 12 - rng:NextNumber(0.6, 1.6) * k * 0.4, rng:NextNumber(0.6, 1.6) * k * 0.4, 0.8)
					d -= l
				end
				for _ = 1, 4 do -- des briques au pied, sans gêner le passage
					local t = rng:NextNumber(0.5, 1.1)
					local e = V(s * rng:NextNumber(5.5, 8), 1 + t / 3, rng:NextNumber(-1.6, 1.6))
					b(V(t * 1.6, t, t), enX and V(mur[3] + e.X, e.Y, mur[2] + e.Z) or V(mur[2] + e.Z, e.Y, mur[3] + e.X), GRAVAT, M.Brick, false, false, CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 6), 0))
				end
			end
		end
		b(V(8.6, 9.4, 1.4), V(0, 5.6, -28), GRAVAT:Lerp(C(0, 0, 0), 0.35), M.Slate, true) -- le bouchon, sous les gravats
		for k = 1, 26 do
			local t, s = rng:NextNumber(1.2, 3), k % 2 * 2 - 1
			local y = rng:NextNumber(0, 1)
			b(V(t * 1.3, t, t), V(rng:NextNumber(-3.9, 3.9), 1.4 + y * 7.4, -28 + s * rng:NextNumber(0.6, 3.8) * (1 - y * 0.8)), GRAVAT:Lerp(couleur, rng:NextNumber(0, 0.5)), k % 3 == 0 and M.Brick or M.Slate, true, false, CFrame.Angles(rng:NextNumber(-0.6, 0.6), rng:NextNumber(0, 6), rng:NextNumber(-0.6, 0.6)))
		end
		for k, x in { -2.6, 0.6, 2.9 } do -- les poutres tombées du plafond
			b(V(0.8, 11, 0.8), V(x, 5.6, -28 + (k % 2 * 2 - 1) * 2.4), BOIS, M.Wood, false, false, CFrame.Angles(math.rad((k % 2 * 2 - 1) * 28), 0, math.rad(k * 9 - 18)))
		end
	end
	function BATIR.backrooms(b, rng, libre, _, couleur, motif, maison) -- un dédale de cloisons qui ne ferment rien, jamais deux fois le même
		local PLINTHE = C(146, 130, 90)
		-- Le puits de l'escalier de la cave : fermé sur trois côtés, on y entre par le nord.
		local poses = { { V(-6.9, 0, -16.8), V(1.2, 0, 10.4) }, { V(-10.3, 0, -11.2), V(7, 0, 1.2) } }
		local function cloison(centre, l, enX)
			local q = b(enX and V(l, 12, 1.2) or V(1.2, 12, l), centre + V(0, 7, 0), couleur, M.SmoothPlastic, true, false, nil, "Cloison")
			for _, f in enX and { Enum.NormalId.Front, Enum.NormalId.Back } or { Enum.NormalId.Left, Enum.NormalId.Right } do
				motif(q, f, "papier", couleur, 6, 6, 0)
			end
			b(enX and V(l + 0.3, 1.1, 1.5) or V(1.5, 1.1, l + 0.3), centre + V(0, 1.55, 0), PLINTHE, M.Wood)
		end
		cloison(poses[1][1], 10.4, false)
		cloison(poses[2][1], 7, true)
		local n = 0
		for _ = 1, 700 do -- trois studs de vide autour, meubles compris
			if n >= 20 then
				break
			end
			local enX, l = rng:NextNumber() < 0.5, rng:NextNumber(7, 13)
			local centre = V(math.round(rng:NextNumber(-34, 34)), 0, math.round(rng:NextNumber(-48, 20)))
			local t = enX and V(l, 0, 1.2) or V(1.2, 0, l)
			local bon = true
			for _, p in poses do -- six studs au moins entre deux cloisons : on passe toujours, le chasseur aussi
				local e = centre - p[1]
				if math.abs(e.X) < (t.X + p[2].X) / 2 + 6 and math.abs(e.Z) < (t.Z + p[2].Z) / 2 + 6 then
					bon = false
				end
			end
			for _, x in { -28, 0, 28 } do -- le milieu des pièces reste libre : c'est là que sont le butin et les arrivées
				for _, z in { -42, -14, 14 } do
					if math.abs(centre.X - x) < t.X / 2 + 6 and math.abs(centre.Z - z) < t.Z / 2 + 6 then
						bon = false
					end
				end
			end
			if math.abs(centre.X) + t.X / 2 > 36 or centre.Z - t.Z / 2 < -50 or centre.Z + t.Z / 2 > 21 or centre.X - t.X / 2 < -5 and centre.X + t.X / 2 > -15 and centre.Z - t.Z / 2 < 3 and centre.Z + t.Z / 2 > -32 then
				bon = false -- ni contre les murs du bord, ni devant l'escalier de la cave
			end
			if bon and libre(centre + V(0, 5, 0), t + V(6, 7, 6)) then
				n += 1
				table.insert(poses, { centre, t })
				cloison(centre, l, enX)
				-- Des deux côtés, comme un vrai mur : c'est là que le décor pose ses piliers et ses cadres vides.
			end
		end
		maison.cloisons = poses
	end
	function S.batir(maison, id, o, couleur, motif) -- après le décor : ce qu'on monte à la place
		if not BATIR[id] then
			return
		end
		local function b(taille, position, teinte, matiere, solide, rond, angle, nom)
			local p = o.bloc(maison.dossier, taille, Vector3.zero, teinte, matiere, nom or "Agencement", rond and Enum.PartType.Cylinder or nil)
			p.CFrame = CFrame.new(position) * (angle or (rond and CFrame.Angles(0, 0, math.pi / 2)) or CFrame.identity)
			p.CanCollide = solide == true
			p.CastShadow = taille.X * taille.Y * taille.Z > 12
			return p
		end
		BATIR[id](b, Random.new(), maison.libre, o.lumiere, couleur, motif, maison)
	end
	return S
end
