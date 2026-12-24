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
	---------------------------------------------------------------- Ce qui fait qu'on reconnaît un lieu d'un coup d'œil
	-- 1. Les pièces changent de place. a b c : côté ouest, du fond vers la rue ; d e f g : côté est. { d'où, vers où, retourné }. Le grand salon et le couloir ne bougent pas.
	local PIECE = { a = V(-28, 0, -42), b = V(-28, 0, -14), c = V(-28, 0, 14), d = V(28, 0, -42), e = V(28, 0, -14), f = V(28, 0, 14), g = V(28, 0, 42) }
	local TOURNE = {
		chateau = { "ad", "da", "bf", "fb", "cg", "gc", "ee-" },
		chalet = { "ac", "ca", "bb-", "dg", "gd", "ef-", "fe-" },
		abandonnee = { "ag", "ga", "bd-", "db-", "ce", "ec", "ff-" },
		backrooms = { "ae", "ec", "ca-", "bg", "gd", "db-", "ff-" },
	}
	local SUIT = { Garniture = true, Boite = true, Meuble = true, Armoire = true, Paravent = true, Trou = true, Part = true }
	local function demenager(maison, id, o)
		local lots = {}
		for _, p in maison.dossier:GetChildren() do
			local q = ici(p)
			if q and q.Y > 0.95 and q.Y < 12.9 and (p:IsA("Model") and p.Name ~= "Applique" and p.Name ~= "Lustre" or SUIT[p.Name]) then
				for nom, c in PIECE do
					if math.abs(q.X - c.X) < 13.4 and math.abs(q.Z - c.Z) < 13.4 then
						lots[nom] = lots[nom] or {}
						table.insert(lots[nom], p)
						break
					end
				end
			end
		end
		for _, t in TOURNE[id] or {} do
			local de, vers, retourne = PIECE[t:sub(1, 1)], PIECE[t:sub(2, 2)], t:sub(3, 3) == "-"
			local demi = de.X ~= vers.X -- d'un côté à l'autre du couloir : un demi-tour, le mur du couloir reste celui du couloir
			local function place(cf)
				local q, x, y, z = cf.Position - de, cf.RightVector, cf.UpVector, -cf.LookVector
				if retourne then -- comme dans un miroir ; chaque objet reste à l'endroit
					local function miroir(v)
						return V(v.X, v.Y, -v.Z)
					end
					q, x, y, z = miroir(q), -miroir(x), miroir(y), miroir(z)
				end
				if demi then
					local function tour(v)
						return V(-v.X, v.Y, -v.Z)
					end
					q, x, y, z = tour(q), tour(x), tour(y), tour(z)
				end
				return CFrame.fromMatrix(vers + q, x, y, z)
			end
			for _, p in lots[t:sub(1, 1)] or {} do
				local sortie = p.Name == "Armoire" and p:GetAttribute("Sortie")
				if p:IsA("Model") then
					p:PivotTo(place(p:GetPivot()))
				else
					p.CFrame = place(p.CFrame)
					for _, oeil in p.Name == "Armoire" and p:GetChildren() or {} do -- les yeux de la cachette
						if oeil:IsA("BasePart") then
							oeil.CFrame = place(oeil.CFrame)
						end
					end
				end
				if p.Name == "Armoire" then
					local s = sortie or V(-1, 0, 0)
					p:SetAttribute("Sortie", V(s.X * (demi and -1 or 1), s.Y, s.Z * (retourne ~= demi and -1 or 1)))
				end
			end
			for _, trou in maison.trous do
				local q = trou[2].Position
				if not trou[3] and q.Y > 0 and q.Y < 12 and math.abs(q.X - de.X) < 13.4 and math.abs(q.Z - de.Z) < 13.4 then
					trou[2], trou[3] = place(trou[2]), true
				end
			end
		end
	end
	-- 2. Les meubles. Mêmes conventions que LIEUX.MEUBLES (Partie) ; g(nom) garde une pièce de l'ancien meuble, sa lampe ou son feu. `false` : le meuble disparaît.
	local MEUBLES = { chateau = {}, chalet = {}, abandonnee = {}, backrooms = {} }
	local function deux(f)
		f(-1)
		f(1)
	end
	local function lampe(g, repere, taille, position, teinte)
		local a = g("Ampoule")
		if a then
			a.Size, a.CFrame, a.Color, a.Material = taille, repere * CFrame.new(position), teinte, M.Neon
		end
	end
	do -- le château : de la pierre, du fer, des morts. Aucun abat-jour, aucun tissu à carreaux
		local L, ROC, SOMBRE, FER, CHENE, OR, OS, NUIT, FEU = MEUBLES.chateau, C(112, 110, 120), C(74, 72, 84), C(46, 46, 54), C(60, 42, 32), C(168, 130, 60), C(196, 186, 160), C(34, 46, 92), C(255, 156, 76)
		local function cierge(b, x, y, z, h)
			b(0.36, h, 0.36, x, y, z, OS, M.SmoothPlastic)
			b(0.2, 0.36, 0.2, x, y + h, z, FEU, M.Neon)
		end
		local function crane(b, x, y, z)
			b(0.8, 0.7, 0.8, x, y + 0.3, z, OS, M.Slate)
			b(0.5, 0.36, 0.5, x, y, z + 0.1, OS, M.Slate)
			deux(function(s)
				b(0.2, 0.22, 0.06, x + s * 0.19, y + 0.5, z + 0.4, C(12, 10, 12), M.SmoothPlastic)
			end)
		end
		function L.Applique(b, _, g, r)
			b(0.5, 1, 0.2, 0, -0.9, 0.08, FER, M.CorrodedMetal)
			b(0.3, 1.9, 0.3, 0, -1.2, 0.6, CHENE, M.Wood, 16)
			b(0.7, 0.3, 0.7, 0, 0.1, 0.8, FER, M.CorrodedMetal)
			lampe(g, r, V(0.46, 0.85, 0.46), V(0, 0.85, 0.86), FEU)
		end
		function L.LampePied(b, _, g, r)
			b(1.8, 0.3, 1.8, 0, 0, 0, FER, M.Metal)
			b(0.3, 5, 0.3, 0, 0.3, 0, FER, M.Metal)
			b(2.8, 0.2, 0.2, 0, 4.6, 0, FER, M.Metal)
			deux(function(s)
				cierge(b, s * 1.3, 4.8, 0, 0.8)
			end)
			b(0.4, 1, 0.4, 0, 5.3, 0, OS)
			lampe(g, r, V(0.3, 0.5, 0.3), V(0, 6.55, 0), FEU)
		end
		function L.Gueridon(b, _, g, r) -- un bout de colonne, trois cierges
			b(2.2, 0.5, 2.2, 0, 0, 0, SOMBRE, M.Slate)
			b(1.5, 1.4, 1.5, 0, 0.5, 0, ROC, M.Slate)
			b(2.3, 0.4, 2.3, 0, 1.9, 0, SOMBRE, M.Slate)
			cierge(b, -0.6, 2.3, 0.3, 0.6)
			cierge(b, 0.6, 2.3, 0.4, 0.9)
			b(0.44, 1.3, 0.44, 0, 2.3, -0.4, OS)
			lampe(g, r, V(0.3, 0.46, 0.3), V(0, 3.84, -0.4), FEU)
		end
		function L.Chevet(b)
			b(1.9, 2, 1.7, 0, 0, 0, ROC, M.Slate)
			crane(b, -0.3, 2, 0)
			cierge(b, 0.6, 2, 0.3, 0.8)
		end
		function L.Lit(b) -- un baldaquin bleu nuit
			b(6.2, 0.5, 9.2, 0, 1.4, 0, CHENE, M.Wood)
			b(5.8, 0.9, 8.8, 0, 1.9, 0, C(120, 112, 108), M.Fabric)
			b(6.1, 0.5, 6, 0, 2.5, 1.4, NUIT, M.Fabric)
			b(4.6, 0.7, 1.5, 0, 2.7, -3.4, C(150, 144, 140), M.Fabric)
			b(6, 4.6, 0.4, 0, 1.6, -4.5, CHENE, M.Wood)
			for _, x in { -3, 3 } do
				for _, z in { -4.5, 4.5 } do
					b(0.5, 9, 0.5, x, 0, z, CHENE, M.Wood)
				end
				b(0.12, 5.4, 1.8, x, 3.2, -3.3, NUIT, M.Fabric)
			end
			b(6.7, 0.5, 9.7, 0, 9, 0, CHENE, M.Wood)
			b(6.8, 1.1, 0.14, 0, 8.1, 4.8, NUIT, M.Fabric)
			b(6.8, 0.2, 0.18, 0, 8, 4.82, OR, M.Fabric)
		end
		function L.Canape(b) -- un gisant : le chevalier de pierre dort, les mains sur son épée
			b(10, 0.6, 3.7, 0, 0, 0, SOMBRE, M.Slate)
			b(9.2, 1.5, 3, 0, 0.6, 0, ROC, M.Slate)
			b(9.8, 0.4, 3.5, 0, 2.1, 0, SOMBRE, M.Slate)
			b(3.2, 0.8, 1.7, -0.7, 2.5, 0, ROC, M.Slate)
			deux(function(s)
				b(3.6, 0.6, 0.7, 2.7, 2.5, s * 0.45, ROC, M.Slate)
				b(0.5, 0.9, 0.6, 4.4, 2.5, s * 0.45, ROC, M.Slate)
				b(1.8, 0.5, 0.5, -0.9, 2.9, s * 0.95, ROC, M.Slate)
			end)
			b(1.2, 1, 1.1, -3, 2.5, 0, ROC, M.Slate)
			b(0.16, 0.2, 0.8, -2.42, 2.9, 0, C(20, 18, 24), M.SmoothPlastic)
			b(4.4, 0.16, 0.36, 1, 3.3, 0, FER, M.Metal)
			b(0.3, 0.2, 1.3, -1.1, 3.3, 0, FER, M.Metal)
			for k = -1, 1 do
				b(1.5, 1, 0.1, k * 3, 0.85, 1.52, SOMBRE, M.Slate)
			end
		end
		function L.GrandeCheminee(b, r) -- un orgue : des tuyaux jusqu'aux poutres, un vitrail dans le dos
			b(11, 1, 5, 0, 0, 0.4, SOMBRE, M.Slate)
			b(10, 5, 2.6, 0, 1, -0.6, CHENE, M.Wood)
			b(6, 0.5, 1.6, 0, 3.6, 1.2, CHENE, M.Wood)
			b(5.6, 0.16, 0.8, 0, 4.1, 1.5, OS)
			for k = -5, 5 do
				b(0.2, 0.1, 0.5, k * 0.5, 4.26, 1.35, C(20, 18, 22))
			end
			b(4, 0.4, 1.3, 0, 2.6, 3, CHENE, M.Wood)
			b(3.6, 1.6, 0.9, 0, 1, 3, CHENE, M.Wood)
			for k = -5, 5 do
				local h = 15.5 - math.abs(k) % 3 * 2.6 - math.abs(k) * 0.4
				r(0.84, h, k * 0.92, 6, -0.4, k % 2 == 0 and C(150, 146, 150) or C(122, 118, 126), M.Metal)
				b(0.5, 0.5, 0.1, k * 0.92, 7.2, 0.06, C(14, 13, 16))
			end
			b(10.8, 0.6, 1.4, 0, 11.4, -0.2, CHENE, M.Wood)
			b(3, 0.5, 3, 0, 22, -0.4, OR, M.Metal, 0, 45)
			deux(function(s)
				b(0.9, 19, 1.2, s * 5.3, 1, -0.4, CHENE, M.Wood)
				b(0.7, 3, 0.7, s * 5.3, 20, -0.4, CHENE, M.Wood)
				for k = 0, 2 do
					cierge(b, s * (3.4 + k * 0.6), 4.1 + k * 0.3, 1.4, 0.9)
				end
			end)
		end
		function L.Bibliotheque(b) -- un ossuaire : des niches et des crânes
			b(5.9, 9, 0.6, 0, 0, -0.7, SOMBRE, M.Slate)
			deux(function(s)
				b(0.7, 9, 1.9, s * 2.6, 0, 0, ROC, M.Slate)
			end)
			for k = 0, 4 do
				b(5.4, 0.5, 1.9, 0, k * 2.15, 0, ROC, M.Slate)
				if k < 4 then
					for q = -1, 1 do
						if (k + q) % 3 ~= 1 then
							crane(b, q * 1.4, 0.5 + k * 2.15, 0.1)
						else
							cierge(b, q * 1.4, 0.5 + k * 2.15, 0.3, 0.6)
						end
					end
				end
			end
		end
		function L.Commode(b, r) -- un coffre bardé de fer
			b(3.7, 2.1, 2.2, 0, 0, 0, CHENE, M.WoodPlanks)
			r(2.2, 3.7, 0, 1, 0, CHENE, M.WoodPlanks, "x")
			for k = -1, 1 do
				b(0.34, 2.15, 2.3, k * 1.5, 0, 0, FER, M.CorrodedMetal)
				r(2.32, 0.34, k * 1.5, 0.95, 0, FER, M.CorrodedMetal, "x")
			end
			b(0.7, 0.8, 0.2, 0, 1.6, 1.12, OR, M.Metal)
		end
		function L.Horloge(b) -- une vierge de fer, entrouverte
			b(2.6, 0.5, 1.7, 0, 0, 0, FER, M.CorrodedMetal)
			b(2.3, 6, 1.3, 0, 0.5, -0.1, FER, M.CorrodedMetal)
			b(1.9, 1.6, 1.3, 0, 6.6, 0, FER, M.CorrodedMetal)
			b(1.2, 0.7, 1, 0, 8.2, 0, FER, M.CorrodedMetal)
			b(0.08, 5.6, 0.1, 0, 0.7, 0.58, C(10, 9, 12))
			deux(function(s)
				b(0.3, 0.12, 0.08, s * 0.4, 7.4, 0.66, C(10, 9, 12))
				for k = 0, 2 do
					b(0.9, 0.24, 0.1, s * 0.62, 1.4 + k * 1.8, 0.6, C(92, 78, 70), M.CorrodedMetal)
				end
			end)
		end
		function L.PorteManteau(b) -- un râtelier d'épées
			b(5, 0.4, 0.4, 0, 1.6, 0, CHENE, M.Wood)
			b(5, 0.4, 0.4, 0, -0.6, 0, CHENE, M.Wood)
			for k = -2, 2 do
				b(0.24, 4, 0.12, k * 1.05, -2.2, 0.3, C(140, 142, 152), M.Metal)
				b(0.9, 0.2, 0.2, k * 1.05, 1.9, 0.3, OR, M.Metal)
				b(0.2, 0.8, 0.2, k * 1.05, 2.1, 0.3, C(70, 24, 26), M.Fabric)
			end
		end
		function L.Raquettes(b) -- deux hallebardes en croix sur un écu
			deux(function(s)
				b(0.2, 6, 0.2, 0, -1, 0.2, CHENE, M.Wood, 0, 0, s * 38)
				b(1, 0.9, 0.12, -s * 1.8, 3.6, 0.3, C(140, 142, 152), M.Metal, 0, 0, s * 38)
			end)
			b(2, 1.6, 0.24, 0, 1.4, 0.4, NUIT, M.Metal)
			b(1.4, 1, 0.24, 0, 0.5, 0.4, NUIT, M.Metal)
			b(0.7, 0.7, 0.1, 0, 1.6, 0.54, OR, M.Metal, 0, 0, 45)
		end
		function L.Valises(b)
			b(3, 1.6, 2, 0, 0, 0, CHENE, M.WoodPlanks)
			b(3.1, 0.3, 2.1, 0, 1.6, 0, FER, M.CorrodedMetal)
			crane(b, 0.5, 1.9, 0)
		end
		function L.AfficheRaton(b)
			b(2.2, 0.16, 0.16, 0, 3, 0.1, OR, M.Metal)
			b(1.9, 3.6, 0.08, 0, -0.6, 0.08, NUIT, M.Fabric)
			b(0.8, 0.8, 0.06, 0, 1.4, 0.14, OR, M.Fabric, 0, 0, 45)
		end
		function L.PosteOrdi(b) -- un pupitre de copiste
			b(4.4, 0.4, 2.2, 0, 2.6, 0, CHENE, M.Wood)
			deux(function(s)
				b(0.5, 2.6, 1.9, s * 1.8, 0, 0, CHENE, M.Wood)
			end)
			b(1.8, 0.1, 1.3, -0.4, 3.06, 0.1, OS, M.Fabric, 8)
			b(0.1, 0.9, 0.1, 0.9, 3, 0.2, C(230, 226, 214), M.Fabric, 0, 0, -20)
			cierge(b, 1.7, 3, -0.4, 1)
			b(2, 1.7, 1.7, 0, 0, 2.2, ROC, M.Slate)
		end
		function L.TableBasse(b)
			b(4.6, 0.5, 3, 0, 1.3, 0, ROC, M.Slate)
			b(2.6, 1.3, 1.6, 0, 0, 0, SOMBRE, M.Slate)
			crane(b, 0, 1.8, 0)
			cierge(b, -1.6, 1.8, 0.4, 0.8)
			cierge(b, 1.6, 1.8, -0.4, 0.5)
		end
		L.HorlogeMurale = false
	end
	do -- le chalet : du sapin clair, de la laine verte, des peaux
		local L, PIN, FONCE, ECORCE, VERT, SAPIN, LAINE, OS, FER, MIEL, GALET = MEUBLES.chalet, C(196, 144, 90), C(150, 102, 62), C(98, 70, 50), C(46, 84, 62), C(30, 58, 44), C(228, 218, 196), C(214, 200, 168), C(50, 46, 44), C(255, 208, 136), C(134, 128, 122)
		local function lanterne(b, g, r, x, y, z)
			b(0.9, 0.16, 0.9, x, y, z, FER, M.Metal)
			b(0.9, 0.3, 0.9, x, y + 1.05, z, FER, M.Metal)
			deux(function(s)
				b(0.1, 0.9, 0.1, x + s * 0.38, y + 0.16, z + 0.38, FER, M.Metal)
			end)
			lampe(g, r, V(0.56, 0.8, 0.56), V(x, y + 0.6, z), MIEL)
		end
		function L.Applique(b, _, g, r)
			b(0.5, 1.8, 0.24, 0, -0.6, 0.1, ECORCE, M.Wood)
			b(0.2, 0.2, 0.9, 0, 0.9, 0.5, FER, M.Metal)
			lanterne(b, g, r, 0, -0.4, 0.8)
		end
		function L.LampePied(b, r, g, repere) -- un tronc de bouleau
			r(0.9, 4.6, 0, 0, 0, C(214, 208, 196), M.Wood)
			for k = 0, 3 do
				b(0.5, 0.12, 0.1, 0.1, 0.8 + k, 0.42, C(50, 44, 40))
			end
			lanterne(b, g, repere, 0, 4.6, 0)
		end
		function L.Gueridon(b, r, g, repere)
			r(2.2, 1.9, 0, 0, 0, ECORCE, M.Wood)
			r(2, 0.12, 0, 1.9, 0, PIN, M.Wood)
			lanterne(b, g, repere, 0, 2, 0)
		end
		function L.Chevet(b, r)
			r(2, 2, 0, 0, 0, ECORCE, M.Wood)
			r(1.8, 0.12, 0, 2, 0, PIN, M.Wood)
			b(0.7, 0.8, 0.7, 0.2, 2.1, 0, VERT, M.SmoothPlastic)
		end
		function L.Lit(b, r) -- des rondins, une couette de laine à carreaux verts
			for _, x in { -3, 3 } do
				r(0.8, 9.4, x, 1.3, 0, ECORCE, M.Wood, "z")
				r(0.8, 5, x, 0, -4.6, FONCE, M.Wood)
				r(0.8, 3.4, x, 0, 4.6, FONCE, M.Wood)
			end
			for k = 0, 2 do
				r(0.7, 6, 0, 2.2 + k * 0.8, -4.6, PIN, M.Wood, "x")
			end
			r(0.7, 6, 0, 2.2, 4.6, PIN, M.Wood, "x")
			b(5.6, 1.2, 8.6, 0, 1.5, 0, LAINE, M.Fabric)
			b(5.9, 0.7, 6, 0, 2.3, 1.3, VERT, M.Fabric)
			for k = -1, 1 do
				b(0.5, 0.72, 6.04, k * 1.9, 2.31, 1.3, LAINE, M.Fabric)
				b(5.94, 0.74, 0.5, 0, 2.31, 1.3 + k * 2, SAPIN, M.Fabric)
			end
			b(4.8, 0.8, 1.5, 0, 2.6, -3.2, LAINE, M.Fabric)
		end
		function L.Canape(b, r) -- un banc de rondins sous une peau de mouton
			for k = -1, 1 do
				r(1.1, 9.8, 0, 1, k * 1.05, ECORCE, M.Wood, "x")
			end
			r(0.9, 9.8, 0, 2.6, -1.5, FONCE, M.Wood, "x")
			r(0.9, 9.8, 0, 3.5, -1.6, FONCE, M.Wood, "x")
			deux(function(s)
				b(1, 1.2, 3.2, s * 3.8, 0, 0, FONCE, M.Wood)
				r(0.7, 4.3, s * 4.4, 0, -1.6, FONCE, M.Wood)
			end)
			b(3.4, 0.3, 3.2, -2, 2, 0, LAINE, M.Fabric)
			b(3.2, 2, 0.3, -2, 2.2, -1.1, LAINE, M.Fabric, -6)
			b(1.8, 1.5, 0.6, 2.8, 2.1, -0.8, VERT, M.Fabric, -14, 8)
		end
		function L.GrandeCheminee(b, r, g, repere) -- un four de galets énormes, un bois d'élan au-dessus
			b(11.4, 0.7, 5.6, 0, 0, 0.6, GALET, M.Cobblestone)
			b(5.2, 5, 0.5, 0, 0.7, -1.4, C(20, 18, 18), M.Slate)
			deux(function(s)
				for k = 0, 2 do
					b(3 - k * 0.3, 2.2, 3.8 - k * 0.3, s * (3.9 - k * 0.1), 0.7 + k * 2.1, 0, GALET:Lerp(C(84, 80, 78), (k + s) % 3 * 0.3), M.Cobblestone, 0, s * k * 4)
				end
				b(0.5, 0.5, 3.6, s * 1.9, 14, 1.4, OS, M.Wood, 0, s * 60, s * 16)
				for k = 0, 3 do
					b(0.4, 2.4 - k * 0.3, 0.4, s * (1.4 + k * 0.9), 14.5 + k * 0.2, 1.9 + k * 0.3, OS, M.Wood, 14, 0, -s * (8 + k * 9))
				end
				b(1.1, 2.6, 1.1, s * 4.6, 7.8, 0.9, s < 0 and VERT or LAINE, M.SmoothPlastic)
			end)
			r(1.5, 11.6, 0, 6.8, 0.9, ECORCE, M.Wood, "x")
			b(8, 5, 3.4, 0, 7.8, -0.6, GALET, M.Cobblestone)
			b(6.6, 5.4, 2.9, 0, 12.6, -0.7, GALET:Lerp(C(84, 80, 78), 0.3), M.Cobblestone)
			b(5.4, 5.2, 2.5, 0, 18, -0.8, GALET, M.Cobblestone)
			b(1.5, 1.8, 1, 0, 13.4, 1.1, C(92, 62, 42), M.Fabric)
			for k = -1, 1 do
				r(0.7, 3.8, k * 0.5, 0.8 + (k == 0 and 0.5 or 0), k * 0.4, ECORCE, M.Wood, "x")
			end
			local feu = g("Feu")
			if feu then
				feu.CFrame = repere * CFrame.new(0, 2.3, 0.6)
			end
			for k = 0, 4 do -- les bûches, à côté
				r(0.9, 2.2, 4.6 - k % 2 * 0.9, 0.7 + math.floor(k / 2) * 0.8, 2.4, k % 2 == 0 and ECORCE or FONCE, M.Wood, "z")
			end
		end
		function L.GrandLustre(b, _, g, r) -- des bois de cerf tressés en couronne
			b(0.2, 6, 0.2, 0, -6.4, 0, FER, M.Metal)
			for k = 0, 7 do
				local a = k * math.pi / 4
				local x, z = math.cos(a), math.sin(a)
				b(3.4, 0.36, 0.36, x * 1.9, -6.7, z * 1.9, OS, M.Wood, 0, -math.deg(a), 12)
				b(0.3, 1.9, 0.3, x * 3.4, -6.5, z * 3.4, OS, M.Wood, 0, -math.deg(a), -20)
				b(0.3, 1.3, 0.3, x * 2.4, -6.5, z * 2.4, OS, M.Wood, 0, -math.deg(a), 24)
				b(0.36, 0.7, 0.36, x * 2.9, -6.2, z * 2.9, MIEL, M.Neon)
			end
			lampe(g, r, V(0.8, 0.9, 0.8), V(0, -6.4, 0), MIEL)
		end
		function L.Bibliotheque(b, r) -- la réserve de bois
			deux(function(s)
				b(0.5, 8.6, 1.8, s * 2.65, 0, 0, FONCE, M.Wood)
			end)
			b(5.8, 0.4, 2, 0, 8.6, 0, FONCE, M.Wood)
			b(5.4, 0.3, 1.8, 0, 0, 0, FONCE, M.Wood)
			for y = 0, 6 do
				for x = 0, 3 do
					r(1.12, 1.7, -1.75 + x * 1.16 + y % 2 * 0.1, 0.3 + y * 1.02, 0, (x + y) % 3 == 0 and PIN or (x * y) % 2 == 0 and ECORCE or FONCE, M.Wood, "z")
				end
			end
		end
		function L.Commode(b)
			b(3.7, 3, 2.1, 0, 0.2, 0, PIN, M.Wood)
			b(3.9, 0.3, 2.3, 0, 3.2, 0, FONCE, M.Wood)
			for k = 0, 1 do
				b(3.2, 1.1, 0.12, 0, 0.5 + k * 1.35, 1.08, VERT, M.Wood)
				b(0.5, 0.3, 0.2, 0, 0.9 + k * 1.35, 1.16, LAINE)
			end
			b(1.2, 0.5, 1, 0.9, 3.5, 0, LAINE, M.Fabric)
		end
		function L.Horloge(b) -- les skis de la famille
			b(2.8, 0.4, 1.4, 0, 0, 0, FONCE, M.Wood)
			b(2.8, 0.3, 0.4, 0, 5.4, -0.4, FONCE, M.Wood)
			for k = -1, 1 do
				b(0.5, 8, 0.14, k * 0.85, 0.4, 0, k == 0 and C(150, 44, 40) or k < 0 and VERT or C(196, 150, 60), M.SmoothPlastic, -4)
				b(0.5, 0.9, 0.14, k * 0.85, 8.2, 0.1, k == 0 and C(150, 44, 40) or k < 0 and VERT or C(196, 150, 60), M.SmoothPlastic, 28)
			end
		end
		function L.PorteManteau(b)
			b(5, 0.5, 0.3, 0, 1.4, 0, ECORCE, M.Wood)
			for k, c in { VERT, LAINE, C(178, 122, 52) } do
				b(1.3, 2.8, 0.6, k * 1.6 - 3.2, -1.5, 0.3, c, M.Fabric)
				b(0.9, 0.5, 0.66, k * 1.6 - 3.2, 1, 0.3, c, M.Fabric)
			end
		end
		function L.Valises(b) -- une luge
			b(1.8, 0.2, 3.4, 0, 0.8, 0, PIN, M.WoodPlanks)
			deux(function(s)
				b(0.2, 0.3, 4, s * 0.8, 0, 0, C(150, 44, 40), M.Metal)
				b(0.2, 0.6, 0.2, s * 0.8, 0.3, -1, FER, M.Metal)
				b(0.2, 0.6, 0.2, s * 0.8, 0.3, 1, FER, M.Metal)
			end)
			b(1.4, 0.7, 1.4, 0, 1, -0.4, VERT, M.Fabric)
		end
		function L.AfficheRaton(b) -- une peau tendue sur un cadre
			deux(function(s)
				b(0.2, 3.4, 0.2, s * 1.2, -0.4, 0.1, ECORCE, M.Wood)
				b(2.6, 0.2, 0.2, 0, 1.2 + s * 1.5, 0.1, ECORCE, M.Wood)
			end)
			b(1.8, 2.4, 0.1, 0, 0.1, 0.1, C(150, 112, 76), M.Fabric)
		end
		function L.PosteOrdi(b, r) -- l'établi du sculpteur
			b(4.4, 0.6, 2.2, 0, 2.5, 0, PIN, M.Wood)
			deux(function(s)
				b(0.6, 2.5, 1.8, s * 1.7, 0, 0, FONCE, M.Wood)
			end)
			b(0.8, 1.6, 0.8, -0.8, 3.1, 0, PIN, M.Wood, 0, 20)
			b(0.6, 0.6, 0.6, -0.8, 4.7, 0, PIN, M.Wood, 0, 20)
			b(1.4, 0.2, 0.3, 1, 3.1, 0.3, FER, M.Metal, 0, 24)
			r(1.6, 1.7, 0, 0, 2.2, ECORCE, M.Wood)
		end
		function L.HorlogeMurale(b) -- un coucou
			b(1.4, 1.4, 0.6, 0, -0.6, 0.3, FONCE, M.Wood)
			deux(function(s)
				b(1.3, 0.24, 0.8, s * 0.45, 0.9, 0.3, SAPIN, M.Wood, 0, 0, -s * 32)
				b(0.24, 0.7, 0.24, s * 0.3, -2 - s * 0.3, 0.3, ECORCE, M.Wood)
			end)
			b(0.8, 0.8, 0.1, 0, -0.4, 0.62, LAINE)
		end
	end
	do -- l'abandonnée : la forêt est rentrée. Rien n'est d'aplomb, presque rien n'éclaire
		local L, GRIS, NOIR, ROUILLE, MOUSSE, FEUILLE, TOILE, PLATRE, BRULE, SPECTRE = MEUBLES.abandonnee, C(112, 108, 98), C(30, 30, 30), C(116, 72, 48), C(74, 96, 58), C(58, 84, 50), C(120, 118, 100), C(150, 150, 138), C(44, 40, 38), C(170, 212, 190)
		function L.Applique(b, _, g, r) -- un bras tordu, une ampoule nue
			b(0.6, 1.1, 0.12, 0, -0.4, 0.06, ROUILLE, M.CorrodedMetal, 0, 0, 14)
			b(0.12, 0.12, 0.8, 0, -0.1, 0.4, ROUILLE, M.CorrodedMetal, 26)
			lampe(g, r, V(0.34, 0.46, 0.34), V(0.05, -0.4, 0.72), SPECTRE)
		end
		function L.LampePied(b) -- plié en deux, l'abat-jour crevé
			b(1.7, 0.2, 1.7, 0, 0, 0, ROUILLE, M.CorrodedMetal)
			b(0.22, 3, 0.22, 0, 0.2, 0, ROUILLE, M.CorrodedMetal, 0, 0, 6)
			b(0.22, 1.5, 0.22, 0.2, 2.4, 0, ROUILLE, M.CorrodedMetal, 0, 0, -58)
			b(1.2, 1.1, 1.2, 0.3, 1.5, 0, TOILE, M.Fabric, 12, 20, 24)
		end
		function L.Gueridon(b, _, g, r)
			b(2.3, 0.3, 2.3, 0.1, 1.3, 0, GRIS, M.Wood, 0, 8, -14)
			b(0.4, 1.6, 0.4, 0.7, 0, 0.6, GRIS, M.Wood)
			b(0.4, 1.1, 0.4, -0.8, 0, -0.5, GRIS, M.Wood, 10)
			b(0.5, 0.4, 0.5, 0.3, 1.6, 0, PLATRE)
			lampe(g, r, V(0.16, 0.26, 0.16), V(0.3, 2.2, 0), SPECTRE)
		end
		function L.Chevet(b)
			b(1.8, 1.7, 1.8, 0.2, 0.1, 0, GRIS, M.Wood, 0, 14, 82)
			b(1.4, 0.5, 1.3, -1, 0, 0.7, GRIS, M.Wood, 0, 30)
			b(1.2, 0.2, 1, 0.2, 1.9, 0, MOUSSE, M.Grass, 0, 14)
		end
		function L.Lit(b) -- un sommier d'hôpital, le matelas crevé
			for _, z in { -4.5, 4.5 } do
				deux(function(s)
					b(0.26, z < 0 and 4.8 or 3.4, 0.26, s * 2.9, 0, z, ROUILLE, M.CorrodedMetal)
				end)
				for k = -2, 2 do
					b(0.14, z < 0 and 3 or 1.8, 0.14, k * 1.1, 1.4, z, ROUILLE, M.CorrodedMetal)
				end
				b(6, 0.26, 0.26, 0, z < 0 and 4.6 or 3.2, z, ROUILLE, M.CorrodedMetal)
			end
			b(6, 0.2, 9, 0, 1.4, 0, ROUILLE, M.CorrodedMetal)
			b(5.4, 0.9, 7.6, 0.3, 1.6, 0.4, C(142, 134, 110), M.Fabric, 0, 3, 2)
			b(2.6, 0.1, 2.2, 0.6, 2.52, 1.2, C(84, 62, 48), M.Fabric, 0, 22, 2)
			b(1.4, 0.3, 1.2, -1.4, 2.4, 3, MOUSSE, M.Grass, 0, 12)
			b(2.4, 0.6, 1.4, 1, 2.5, -2.8, C(122, 118, 102), M.Fabric, 0, 24)
		end
		function L.GrandeCheminee(b, r) -- un arbre mort a crevé le foyer et grimpe jusqu'au toit
			local ECORCE = C(72, 62, 54)
			deux(function(s)
				b(2.2, s < 0 and 5 or 3, 3.2, s * 3.8, 0, 0, C(96, 94, 88), M.Cobblestone)
			end)
			b(6, 6, 0.6, 0, 0, -1.6, BRULE, M.Slate)
			b(4, 9, 1.8, -2.2, 6, -1.2, C(96, 94, 88), M.Cobblestone, 0, 0, 5)
			for k = 0, 8 do -- le foyer écroulé
				b(1.6 + k % 3 * 0.5, 1 + k % 2 * 0.5, 1.4, -3.6 + k * 0.9, 0, 1.6 + k % 3 * 0.7, C(104, 100, 92), k % 2 == 0 and M.Cobblestone or M.Brick, k * 9, k * 40, k * 13)
			end
			r(2.8, 7, 0.6, 0, 0.3, ECORCE, M.Wood)
			b(2, 8, 2, 1, 6.4, 0.2, ECORCE, M.Wood, 4, 20, -7)
			b(1.5, 8.6, 1.5, 1.5, 13.4, 0.3, ECORCE, M.Wood, -4, 40, 3)
			for k, d in { { -1.6, 8, 50 }, { 3.6, 10, -56 }, { -0.8, 13, 46 }, { 3.6, 15.4, -48 }, { 0, 17.6, 40 } } do
				b(0.7, 5.4, 0.7, d[1], d[2], 0.8 + k % 2, ECORCE, M.Wood, k % 2 * 24, 0, d[3])
				b(3.4, 1.8, 2.8, d[1] + (d[3] > 0 and -1.8 or 1.8), d[2] + 3, 1.2 + k % 2, k % 2 == 0 and FEUILLE or MOUSSE, M.Grass, k * 11, k * 34, k * 7)
			end
			for k = 0, 5 do -- les racines soulèvent le plancher
				local a = k * 1.05 - 1
				b(0.7, 0.7, 4.4, 0.6 + math.sin(a) * 2.6, 0, 0.8 + math.cos(a) * 1.8, ECORCE, M.Wood, 8, math.deg(a))
			end
		end
		function L.GrandLustre(b, _, g, r) -- il pend par une seule chaîne
			b(0.16, 5.4, 0.16, 0, -5.8, 0, ROUILLE, M.CorrodedMetal, 0, 0, 5)
			for k = 0, 5 do
				local a = k * math.pi / 3
				b(3.8, 0.24, 0.24, math.cos(a) * 1.6, -7 + math.cos(a) * 1.2, math.sin(a) * 1.6, ROUILLE, M.CorrodedMetal, 0, -math.deg(a), 26 * math.cos(a))
			end
			b(3.6, 0.1, 3, 0.6, -7.2, 0, C(140, 144, 134), M.Fabric, 0, 20, 24)
			lampe(g, r, V(0.4, 0.5, 0.4), V(-0.9, -7.7, 0), SPECTRE)
		end
		function L.Bibliotheque(b) -- les étagères ont lâché
			deux(function(s)
				b(0.35, s < 0 and 9 or 6.4, 1.8, s * 2.6, 0, 0, GRIS, M.Wood)
			end)
			b(5.4, 6, 0.2, 0, 0, -0.8, GRIS, M.Wood)
			for k = 0, 2 do
				b(5, 0.24, 1.7, 0, 1 + k * 2, 0, GRIS, M.Wood, 0, 0, k * 11 - 14)
			end
			for k = 0, 6 do
				b(0.5, 1.4, 1, -2 + k * 0.7, 0, 0.3 + k % 3 * 0.6, k % 2 == 0 and C(84, 70, 60) or C(96, 100, 88), M.Fabric, 80, k * 50)
			end
			b(3, 0.5, 1.4, -0.8, 5.2, 0, MOUSSE, M.Grass, 0, 0, 10)
		end
		function L.Commode(b)
			b(3.7, 2.9, 2, 0, 0, 0, GRIS, M.Wood, 0, 0, 3)
			b(3.1, 0.8, 1.4, 0, 0.5, 1, BRULE, M.Wood)
			b(3.1, 0.8, 1.2, 0.2, 1.8, 0.7, BRULE, M.Wood, 10, 4)
			b(2.4, 0.4, 1.6, -0.5, 2.9, 0, MOUSSE, M.Grass, 0, 0, 3)
			b(0.3, 1.8, 0.3, 0.7, 2.9, 0, FEUILLE, M.Grass, 0, 0, -16)
		end
		function L.Horloge(b)
			b(2.2, 6, 1.4, 0, 0, 0, GRIS, M.Wood, 0, 0, 7)
			b(1.3, 4, 0.12, 0, 1, 0.7, NOIR, M.SmoothPlastic, 0, 0, 7)
			b(2.3, 2, 1.5, -1, 5.8, 0, GRIS, M.Wood, 0, 0, 24)
			b(0.1, 1.8, 0.1, 0.4, 0.6, 1, ROUILLE, M.CorrodedMetal, 0, 0, 40)
		end
		function L.PorteManteau(b)
			b(5, 0.5, 0.24, 0, 0.8, 0, GRIS, M.Wood, 0, 0, -13)
			b(2.2, 2.2, 0.06, 1.2, -1.2, 0.2, C(160, 162, 154), M.Fabric, 0, 0, 40)
		end
		function L.Raquettes(b) -- un trou dans le plâtre, les lattes à nu
			b(3.4, 3.4, 0.1, 0, -0.6, 0.02, BRULE, M.Slate)
			for k = 0, 4 do
				b(3.6, 0.22, 0.14, 0, -0.5 + k * 0.72, 0.08, GRIS, M.WoodPlanks, 0, 0, k % 2 * 3 - 1)
			end
			b(1.3, 2, 0.14, -1.4, 0.6, 0.14, PLATRE, M.Plaster, 0, 0, 24)
			b(1.5, 1.2, 0.14, 1.3, -0.8, 0.14, PLATRE, M.Plaster, 0, 0, -16)
		end
		function L.Valises(b)
			b(3, 1, 2, 0, 0, 0, C(86, 74, 60), M.Fabric, 0, 12)
			b(3, 0.3, 2, 0, 1, -0.9, C(86, 74, 60), M.Fabric, -64, 12)
			b(2, 0.4, 1.4, 0.1, 0.9, 0.1, MOUSSE, M.Grass, 0, 12)
		end
		function L.AfficheRaton(b)
			b(1.7, 1.5, 0.05, 0.1, 1, 0.05, C(138, 132, 110), M.Fabric, 0, 0, 8)
			b(1.1, 1.3, 0.05, -0.5, -0.6, 0.12, C(126, 120, 100), M.Fabric, 14, 0, -26)
		end
		function L.PosteOrdi(b) -- la télé d'un autre temps, crevée
			b(4.2, 0.3, 2.2, 0, 1.4, 0, GRIS, M.Wood, 0, 0, -12)
			b(0.4, 1.9, 1.8, -1.8, 0, 0, GRIS, M.Wood)
			b(1.8, 1.6, 1.4, 0.7, 1.4, 0, C(76, 74, 68), M.SmoothPlastic, 0, 12, -12)
			b(1.3, 1.1, 0.1, 0.8, 1.6, 0.7, C(8, 10, 10), M.Glass, 0, 12, -12)
			b(1.8, 1.8, 0.3, 0.4, 0, 2.2, GRIS, M.Wood, 74, 20)
		end
		L.HorlogeMurale = false
	end
	do -- les Backrooms : des bureaux vides. Rien d'une maison
		local L, GRIS, CLAIR, BEIGE, CARTON, NOIR = MEUBLES.backrooms, C(118, 118, 108), C(150, 146, 126), C(178, 164, 116), C(158, 124, 80), C(40, 38, 34)
		for _, nom in { "Applique", "Raquettes", "PorteManteau", "AfficheRaton", "HorlogeMurale", "Barometre", "CarteMurale", "RailHerbes", "PorteAssiettes", "Pharmacie", "EtagereBain", "GrandLustre", "LampePied", "Globe", "BaquetLinge", "TableRepasser", "PanierLinge" } do
			L[nom] = false
		end
		function L.Lit(b) -- deux tables de réunion bout à bout ; on se cache dessous
			b(6, 0.4, 9.2, 0, 2.7, 0, CLAIR, M.SmoothPlastic)
			b(6.1, 0.2, 0.2, 0, 2.7, 0, NOIR, M.SmoothPlastic)
			for _, z in { -4, 4 } do
				deux(function(s)
					b(0.3, 2.7, 0.3, s * 2.6, 0, z, GRIS, M.Metal)
				end)
			end
			b(1.4, 0.9, 1.2, 1, 3.1, -2.6, NOIR, M.SmoothPlastic, 0, 24)
			b(1.1, 0.1, 1.5, -1.2, 3.1, 1.6, C(214, 208, 186), M.SmoothPlastic, 0, 14)
		end
		function L.Gueridon(b)
			b(2, 1.9, 2, 0, 0, 0, CARTON, M.Cardboard, 0, 8)
			b(1.5, 1.3, 1.5, 0.1, 1.9, 0, CARTON, M.Cardboard, 0, -16)
		end
		function L.Chevet(b)
			b(1.7, 2.1, 1.7, 0, 0, 0, GRIS, M.Metal)
			b(1.4, 0.1, 0.06, 0, 1.4, 0.88, NOIR, M.Metal)
		end
		function L.Commode(b)
			b(3.7, 3.3, 2.1, 0, 0, 0, GRIS, M.Metal)
			for k = 0, 1 do
				b(1.7, 1.4, 0.1, -0.9, 0.2 + k * 1.55, 1.06, CLAIR, M.Metal)
				b(1.7, 1.4, 0.1, 0.9, 0.2 + k * 1.55, 1.06, CLAIR, M.Metal)
			end
		end
		function L.Horloge(b) -- des vestiaires
			b(2.6, 7.6, 1.6, 0, 0, 0, GRIS, M.Metal)
			deux(function(s)
				b(1.15, 7.2, 0.1, s * 0.62, 0.2, 0.82, CLAIR, M.Metal)
				for k = 0, 2 do
					b(0.7, 0.1, 0.04, s * 0.62, 6.2 + k * 0.3, 0.88, NOIR, M.Metal)
				end
			end)
		end
		function L.Valises(b)
			b(2.6, 1.8, 1.8, 0, 0, 0, CARTON, M.Cardboard)
			b(2.2, 1.6, 1.7, 0.1, 1.8, 0, CARTON:Lerp(NOIR, 0.12), M.Cardboard, 0, 14)
		end
		L.Malle = L.Valises
		function L.Buffet(b)
			b(5, 3.6, 2, 0, 0, 0, BEIGE, M.SmoothPlastic)
			b(5.2, 0.3, 2.2, 0, 3.6, 0, GRIS, M.SmoothPlastic)
			b(1.8, 1.4, 1.4, -1, 3.9, 0, NOIR, M.SmoothPlastic)
		end
	end
	function S.meubles(id, base) -- ceux de Partie, puis les nôtres par-dessus
		local t = table.clone(base or {})
		for nom, f in MEUBLES[id] or {} do
			t[nom] = f
		end
		return next(t) and t or nil
	end
	-- 3. Les murs, les sols, les portes, les étoffes et la lumière.
	local PORTES = { chateau = { C(66, 46, 34), C(44, 44, 52), M.WoodPlanks, M.CorrodedMetal }, chalet = { C(186, 134, 82), C(46, 84, 62), M.WoodPlanks, M.Wood }, abandonnee = { C(126, 134, 120), C(98, 106, 94), M.Wood, M.Wood } }
	local LUEURS = { chalet = { C(255, 214, 150), C(255, 196, 124) }, abandonnee = { C(178, 214, 194), C(150, 196, 176) } }
	local SUSPENSION = { chateau = { C(46, 46, 54), M.CorrodedMetal, V(0.5, 1.2, 1.2), 0.7 }, chalet = { C(98, 70, 50), M.Wood, V(2.4, 0.6, 0.6), 0.8 }, abandonnee = { C(116, 72, 48), M.CorrodedMetal, V(0.8, 0.4, 0.4), 0.36 } } -- la lampe pendue : { couleur, matière, taille, ampoule }
	function S.habiller(maison, id, o)
		if id == "manoir" or not TOURNE[id] then
			return -- le manoir garde son rouge et son or : c'est lui, la maison de départ
		end
		local d, rng, porte = maison.dossier, Random.new(), PORTES[id]
		local function b(taille, cf, couleur, matiere, forme)
			local p = o.bloc(d, taille, Vector3.zero, couleur, matiere, "Habillage", forme)
			p.CFrame, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = cf, false, false, false, false
			return p
		end
		local MIEL, PLANCHER = C(198, 144, 88), C(168, 116, 70)
		local PLATRE, MOISI = C(134, 142, 126), C(92, 106, 88)
		for n, p in d:GetDescendants() do
			if n % 4000 == 0 then
				task.wait()
			end
			if p.Parent == nil then
				continue
			elseif p:IsA("Texture") then
				if p.Name == "damier" or id ~= "backrooms" and p.Parent.Name == "Sol" then
					p:Destroy()
				elseif id == "abandonnee" and p.Name == "rayures" then
					p.Color3, p.Transparency = PLATRE, 0.25
				end
				continue
			elseif not p:IsA("BasePart") or p.Name == "Habillage" then
				continue
			end
			local q, s = p.Position, p.Size
			local dedans = math.abs(q.X) < 42.6 and math.abs(q.Z) < 56.6 and q.Y > 0.4 and q.Y < 25
			if dedans and (p.Material == M.Carpet and p.Name ~= "Sol" or p.Name == "Meuble" and p.Material == M.Fabric) and s.Y < 0.3 and q.Y < 1.6 then
				p:Destroy() -- le tapis rouge à losanges ne reste qu'au manoir
			elseif id == "backrooms" and p.Name == "Meuble" and q.Y > 5 and math.min(s.X, s.Y, s.Z) < 0.13 then
				p:Destroy() -- le fil à linge
			elseif porte and (p.Name == "Porte" or p.Name == "Relief" and p.Parent.Name == "Porte") then
				local k = p.Name == "Porte" and 1 or 2
				p.Color, p.Material = porte[k], porte[k + 2]
				if k == 2 and id == "chateau" then -- deux bandes de fer
					p.Size = V(s.X + 1.8, 0.7, s.Z)
				end
			elseif not dedans then
				continue
			elseif p.Name == "Douille" and SUSPENSION[id] then
				p.Color, p.Material = SUSPENSION[id][1], SUSPENSION[id][2]
				p.Size = p.Size * SUSPENSION[id][3]
			elseif p.Name == "Lampe" and SUSPENSION[id] then
				p.Size = p.Size * SUSPENSION[id][4]
			elseif id == "chateau" then
				if p.Name == "Lambris" or p.Name == "Moulure" or p.Name == "Plinthe" or p.Name == "Rideau" or p.Name == "Tringle" or p.Name == "Salon" and p.Material == M.Fabric then
					p:Destroy() -- la pierre nue, du sol au plafond
				elseif p.Name == "Poutre" then
					p.Color, p.Material = C(88, 86, 98), M.Slate
				elseif p.Name == "Sol" and s.X > 6 and s.Z > 6 then
					p.Color, p.Material = C(86, 88, 102), M.Cobblestone
				end
			elseif id == "chalet" then
				if p.Name == "Moulure" or p.Name == "Lambris" then
					p:Destroy()
				elseif p.Name == "PapierPeint" or p.Name == "Mur" then
					p.Color, p.Material = MIEL, M.WoodPlanks
					local enX = s.X > s.Z
					local l = enX and s.X or s.Z
					if p.Name == "PapierPeint" and q.Y < 13 and l > 5 then -- des murs en rondins
						local nb = math.floor(s.Y / 2.4 + 0.5)
						for k = 1, nb do
							local y = q.Y - s.Y / 2 + (k - 0.5) * s.Y / nb
							b(V(l, 0.34, s.Y / nb * 0.8), CFrame.new(q.X, y, q.Z) * (enX and CFrame.identity or CFrame.Angles(0, math.pi / 2, 0)) * CFrame.Angles(math.pi / 2, 0, 0), k % 2 == 0 and MIEL or C(180, 126, 76), M.Wood)
						end
					end
				elseif p.Name == "Rideau" or p.Name == "Salon" and p.Material == M.Fabric then
					p.Color = math.floor(q.X * 2 + q.Z * 2) % 2 == 0 and C(46, 84, 62) or C(214, 204, 180)
				elseif p.Name == "Sol" then
					p.Color, p.Material, p.Reflectance = PLANCHER, M.WoodPlanks, 0.03
				elseif p.Name == "Plafond" or p.Name == "Poutre" then
					p.Color, p.Material = p.Name == "Poutre" and C(120, 80, 50) or C(172, 122, 76), M.WoodPlanks
				elseif p.Name == "Salon" and (p.Material == M.Wood or p.Material == M.WoodPlanks) then
					p.Color = p.Material == M.Wood and C(140, 96, 58) or MIEL
				end
			elseif id == "abandonnee" then
				if p.Name == "PapierPeint" or p.Name == "Mur" or p.Name == "Salon" and p.Material == M.WoodPlanks then
					p.Color, p.Material = PLATRE:Lerp(MOISI, rng:NextNumber()), M.Plaster
				elseif p.Name == "Lambris" or p.Name == "Moulure" or p.Name == "Plinthe" then
					if p.Name == "Moulure" or rng:NextNumber() < 0.3 then
						p:Destroy()
					else
						p.Color, p.Material = C(108, 114, 100):Lerp(MOISI, rng:NextNumber()), M.Wood
					end
				elseif p.Name == "Sol" then
					p.Color, p.Material, p.Reflectance = C(92, 90, 78):Lerp(C(66, 74, 58), rng:NextNumber()), M.WoodPlanks, 0
				elseif p.Name == "Plafond" then
					p.Color, p.Material = C(104, 108, 96), M.Plaster
				elseif p.Name == "Rideau" or p.Name == "Tringle" then
					if rng:NextNumber() < 0.6 then
						p:Destroy()
					end
				elseif (p.Name == "Salon" or p.Name == "Poutre") and p.Material == M.Wood then
					p.Color = C(78, 74, 64)
				end
			end
		end
		for _, l in LUEURS[id] and maison.lampes or {} do
			l.teinte = LUEURS[id][1]
			l.part.Color, l.lumiere.Color = LUEURS[id][1], LUEURS[id][2]
		end
		for _, a in id == "backrooms" and maison.armoires or {} do
			local invite = a:FindFirstChildOfClass("ProximityPrompt")
			if invite and invite.ObjectText:lower():find("lit") then
				invite.ObjectText = "Dessous de table"
			end
		end
		local function sol(x, z, y)
			return CFrame.new(x, y, z) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
		end
		if id == "chateau" then -- un seul chemin bleu nuit, d'un bout à l'autre de la nef
			b(V(6, 0.1, 108), CFrame.new(0, 1.08, 0), C(150, 116, 56), M.Fabric)
			b(V(5.2, 0.12, 108), CFrame.new(0, 1.09, 0), C(28, 38, 82), M.Carpet)
		elseif id == "chalet" then -- des peaux par terre
			for k, c in { V(-24, 0, 43), V(-28, 0, 14), V(28, 0, -18), V(28, 0, 18), V(28, 0, 42), V(-28, 0, -14), V(0, 0, 43), V(0, 0, 8), V(0, 0, -40) } do
				local cf, teinte = sol(c.X, c.Z, 1.06), k % 3 == 0 and C(112, 80, 56) or k % 3 == 1 and C(226, 216, 196) or C(158, 122, 88)
				b(V(4.6, 0.12, 6.4), cf, teinte, M.Fabric)
				b(V(1.8, 0.14, 2.4), cf * CFrame.new(0, 0.01, -4), teinte, M.Fabric)
				for _, x in { -1, 1 } do
					for _, z in { -1, 1 } do
						b(V(2.6, 0.1, 1.3), cf * CFrame.new(x * 2.8, 0, z * 2.4) * CFrame.Angles(0, x * z * 0.5, 0), teinte, M.Fabric)
					end
				end
				if k % 3 ~= 1 then
					b(V(1.6, 0.13, 2.4), cf * CFrame.new(0.8, 0.02, 0.6) * CFrame.Angles(0, 0.4, 0), teinte:Lerp(C(40, 28, 22), 0.4), M.Fabric)
				end
			end
		elseif id == "abandonnee" then -- l'herbe pousse entre les lames, la pluie est entrée
			for _, x in { -28, 0, 28 } do
				for _, z in { -42, -14, 14, 42 } do
					if x ~= 0 or z ~= -14 then
						local large = x == 0 and 4 or 11
						local flaque = b(V(rng:NextNumber(3, 6), 0.06, rng:NextNumber(2.5, 5)), sol(x + rng:NextNumber(-large, large) * 0.5, z + rng:NextNumber(-8, 8), 1.05), C(38, 52, 52), M.Glass)
						flaque.Transparency, flaque.Reflectance = 0.25, 0.2
						for _ = 1, 3 do
							local cf = sol(x + rng:NextNumber(-large, large), z + rng:NextNumber(-11, 11), 1.06)
							b(V(rng:NextNumber(1.8, 4.4), 0.14, rng:NextNumber(1.4, 3.4)), cf, C(66, 88, 50):Lerp(C(92, 98, 60), rng:NextNumber()), M.Grass)
							for k = 1, 3 do
								b(V(0.16, rng:NextNumber(0.9, 2), 0.3), cf * CFrame.new(k * 0.5 - 1, 0.6, rng:NextNumber(-0.6, 0.6)) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), k, rng:NextNumber(-0.4, 0.4)), C(84, 112, 58), M.Grass)
							end
						end
					end
				end
			end
			for k, m in maison.murs do -- le lierre passe à l'intérieur
				if typeof(m[4]) == "number" and k % 2 == 0 then
					local x = rng:NextNumber(5, 11) * (k % 4 == 0 and 1 or -1)
					local cf = CFrame.lookAlong(m[1] + m[2] * 0.8 + (m[3] and V(x, 0, 0) or V(0, 0, x)), m[2])
					for i = 1, 5 do
						b(V(rng:NextNumber(1, 2.6), rng:NextNumber(1.6, 2.8), 0.16), cf * CFrame.new(rng:NextNumber(-0.9, 0.9), i * 2.1, 0) * CFrame.Angles(0, 0, rng:NextNumber(-0.5, 0.5)), C(50, 76, 46):Lerp(C(78, 98, 56), rng:NextNumber()), M.Grass)
					end
				end
			end
		end
		ranger(maison) -- les lampes parties avec leur meuble
	end
	function S.agencer(maison, id, o) -- avant le décor du lieu, qui repeint ce qui reste
		if id == "backrooms" then
			sansEtage(maison, o)
		end
		demenager(maison, id, o)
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
