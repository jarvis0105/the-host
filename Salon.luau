-- Trash Bandits — qui joue avec qui. À mettre dans ServerScriptService (ModuleScript nommé Salon).
-- Public : les parties s'enchaînent, tout le hall y va ; un joueur resté seul est envoyé vers un serveur où quelqu'un attend.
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

	-- La file : tous ceux qui sont dans le hall, sauf « AFK », dans l'ordre d'arrivée.
	local ordre, premierA = {}, nil -- premierA : depuis quand quelqu'un attend
	function S.file()
		for _, j in Players:GetPlayers() do
			local dedans = o.pret(j) and j:GetAttribute("EnFile") == true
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
					o.alerte({ seul }, "Un autre voleur attend : on te l'amène…", o.VIOLET, 5)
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
	local function parle(joueur) -- son compte a la voix
		local ok, oui = pcall(function()
			return game:GetService("VoiceChatService"):IsVoiceEnabledForUserIdAsync(joueur.UserId)
		end)
		return ok and oui == true
	end
	S.parle = parle
	function S.creer(joueur, vocal) -- vocal : la clé gagnée à la roue ; seuls entrent les comptes qui ont la voix. Rend vrai si le voyage part
		if not pasTropVite(joueur) then
			return
		elseif vocal and not parle(joueur) then
			o.alerte({ joueur }, "Active d'abord la voix dans les réglages de ton compte Roblox", nil, 4)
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
				return not pris and (vocal and "V" or "") .. id or nil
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
				if m ~= joueur and not (vocal and not parle(m)) then
					table.insert(groupe, m)
				end
			end
		end
		local options = Instance.new("TeleportOptions")
		options.ReservedServerId = id
		return partir(groupe, options, { code = code })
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
		if id:sub(1, 1) == "V" then
			id = id:sub(2)
			if not parle(joueur) then
				o.alerte({ joueur }, "Ce salon est réservé aux comptes qui ont la voix", nil, 4)
				return
			end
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
	-- La maison se construit avant qu'on connaisse le lieu. `agencer` abat donc des murs et en monte d'autres, pendant l'écran noir : aucun des trois lieux n'a le même plan.
	-- Repère : trois colonnes (x = -28, 0, 28) et quatre rangées (z = -42, -14, 14, 42) de pièces de 28 studs ; le couloir est la colonne du milieu, entre deux cloisons à x = ±5,5.
	-- Dans PLANS : { "x", ±14, z } un mur entre deux colonnes, { "z", z, x } entre deux rangées, { "c", ±5.5, z } une cloison du couloir.
	local V, C, M, LONG = Vector3.new, Color3.fromRGB, Enum.Material, 13.7
	local COULOIR = { { "c", -5.5, -42 }, { "c", 5.5, -42 }, { "c", 5.5, -14 }, { "c", -5.5, 14 }, { "c", 5.5, 14 } }
	local TOUT = { { "x", 14, -42 }, { "x", 14, -14 }, { "x", 14, 14 }, { "x", -14, -42 }, { "x", -14, 14 }, { "z", -28, -28 }, { "z", -28, 0 }, { "z", -28, 28 }, { "z", 0, -28 }, { "z", 0, 0 }, { "z", 0, 28 }, { "z", 28, 0 }, { "z", 28, 28 }, { "z", 28, -28 } }
	local NUE = { COULOIR, { { "z", -28, 0 }, { "z", 0, 0 }, { "z", -28, 28 }, { "z", 0, -28 } } }
	local PLANS = {
		nef = NUE, cloitre = NUE, colonnes = { COULOIR, TOUT }, -- une nef et deux longues salles ; ou plus un mur
		sejour = { { { "c", 5.5, -14 }, { "c", 5.5, 14 }, { "x", 14, -14 }, { "x", 14, 14 }, { "z", 0, 28 }, { "z", -28, 28 } } }, -- tout l'est d'un seul tenant, autour du feu
		bibliotheque = { { { "c", 5.5, -14 }, { "c", 5.5, 14 }, { "x", 14, -14 }, { "x", 14, 14 }, { "z", 0, 28 }, { "z", 0, 0 } } },
		reception = { { { "x", 14, -14 }, { "x", 14, 14 }, { "z", 0, 28 }, { "c", -5.5, 14 }, { "z", -28, -28 } } },
		dedale = { COULOIR, TOUT }, bassins = { COULOIR, TOUT }, hotel = { COULOIR, TOUT },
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
	-- Le château n'a plus de couloir à l'étage : la nef monte jusqu'au toit, entre deux tribunes. Un pont à chaque bout, et le palier de l'escalier.
	local NEF = { x = 14, nord = -46, sud = 20, palier = { -28.5, -22, -5.5 } }
	local function ouvrirNef(maison, o)
		local d, plafond = maison.dossier, nil
		local LUSTRE = { Fil = true, Douille = true, Lampe = true }
		for _, p in d:GetChildren() do
			local q = ici(p)
			if not q or q.Z < -55 or q.Z > 27.4 then
				continue
			end
			local large = p:IsA("Model") and p:GetExtentsSize() or p.Size
			local dedans = math.abs(q.X) < 15.2 or q.Y > 13.95 and math.max(large.X, large.Z) < 14 and math.abs(q.X) - math.max(large.X, large.Z) / 2 < 14.4 -- rien ne dépasse au-dessus du vide
			if p.Name == "PlafondEtage" then
				continue
			elseif p.Name == "Plafond" and q.Y < 14 then
				plafond = plafond or p:Clone()
				p:Destroy()
			elseif q.Y > 13.95 and q.Y < 25 then
				local cloison = math.abs(q.X) < 32.3 and (p.Name == "Mur" or p.Name == "Plinthe" or p.Name == "Lambris" or p.Name == "Cadre" or p.Name == "Porte" or p.Name == "Relief" or p.Name == "Poignee" or p.Name == "Poutre" or p.Name == "Panneau" or p.Name == "Deer Head Sculptur" or p.Name == "Tableau" and dedans)
				if cloison or dedans and not (LUSTRE[p.Name] and math.abs(q.X) < 1) then
					oter(p, o)
				end
			elseif q.Y > 8.6 and q.Y < 13.95 and math.abs(q.X) < 13.2 and q.Z > NEF.nord - 1 and q.Z < NEF.sud + 1 and (LUSTRE[p.Name] or p.Name == "Poutre" or p.Name == "Lustre" or p.Name == "Ampoule") then
				oter(p, o) -- ce qui pendait au plafond disparu
			end
		end
		for _, liste in { maison.ailleurs, maison.lattes } do
			for k = #liste, 1, -1 do
				if liste[k].Y > 13 and math.abs(liste[k].X) < 15 and liste[k].Z < 27 then
					table.remove(liste, k)
				end
			end
		end
		local n, x = NEF, NEF.x
		for _, t in { { -43, -x, -57, 28 }, { x, 43, -57, 28 }, { -x, x, -57, n.nord }, { -x, x, n.sud, 28 }, { -x, n.palier[3], n.palier[1], n.palier[2] } } do
			local p = plafond and plafond:Clone() or o.bloc(d, V(1, 1, 1), Vector3.zero, C(62, 44, 35), M.WoodPlanks, "Plafond")
			p.Size, p.Position = V(t[2] - t[1], 1, t[4] - t[3]), V((t[1] + t[2]) / 2, 13.5, (t[3] + t[4]) / 2)
			p.Parent = d
		end
	end
	---------------------------------------------------------------- Ce qui fait qu'on reconnaît un lieu d'un coup d'œil
	-- 1. Les pièces changent de place. a b c : côté ouest, du fond vers la rue ; d e f g : côté est. { d'où, vers où, retourné }. Le grand salon et le couloir ne bougent pas.
	local PIECE = { a = V(-28, 0, -42), b = V(-28, 0, -14), c = V(-28, 0, 14), d = V(28, 0, -42), e = V(28, 0, -14), f = V(28, 0, 14), g = V(28, 0, 42) }
	local TOURNE = {
		chateau = { "ad", "da", "bf", "fb", "cg", "gc", "ee-" },
		manoir = { "ac", "ca", "bb-", "dg", "gd", "ef-", "fe-" }, -- chacun reste de son côté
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
	local MEUBLES = { chateau = {}, manoir = {}, backrooms = {} }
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
	do -- le manoir : des meubles de chalet, dans les bois et les rouges du manoir. Lits, bibliothèques, horloges et bureaux restent les siens
		local L, PIN, FONCE, ECORCE, VERT, SAPIN, LAINE, OS, FER, MIEL, GALET = MEUBLES.manoir, C(150, 98, 60), C(104, 64, 42), C(82, 54, 40), C(112, 28, 34), C(70, 18, 26), C(228, 218, 196), C(214, 200, 168), C(50, 46, 44), C(255, 208, 136), C(134, 128, 122)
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
		L.TableRepasser, L.PanierLinge, L.EtagereLessive = false, false, false
		function L.Plante(b, r) -- une fougère sèche dans un pot de terre : elle ne bouche plus la vue
			r(1.5, 1.3, 0, 0, 0, C(92, 60, 46), M.Slate)
			for k = 0, 5 do
				b(0.34, 1.7, 0.08, math.sin(k * 1.05) * 0.42, 1.1, math.cos(k * 1.05) * 0.42, k % 2 == 0 and C(62, 74, 54) or C(76, 78, 56), M.Fabric, math.cos(k * 1.05) * 26, 0, -math.sin(k * 1.05) * 26)
			end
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
	local PORTES = { chateau = { C(66, 46, 34), C(44, 44, 52), M.WoodPlanks, M.CorrodedMetal } }
	local LUEURS = { manoir = { C(255, 212, 150), C(255, 186, 112) } }
	local SUSPENSION = { chateau = { C(46, 46, 54), M.CorrodedMetal, V(0.5, 1.2, 1.2), 0.7 }, manoir = { C(98, 70, 50), M.Wood, V(2.4, 0.6, 0.6), 0.8 } } -- la lampe pendue : { couleur, matière, taille, ampoule }
	function S.habiller(maison, id, o)
		local d, rng, porte = maison.dossier, Random.new(), PORTES[id]
		local function b(taille, cf, couleur, matiere, forme)
			local p = o.bloc(d, taille, Vector3.zero, couleur, matiere, "Habillage", forme)
			p.CFrame, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = cf, false, false, false, false
			return p
		end
		for n, p in d:GetDescendants() do
			if n % 4000 == 0 then
				task.wait()
			end
			if p.Parent == nil or p:GetAttribute("Fini") or p:IsA("Texture") and p.Parent:GetAttribute("Fini") then
				continue
			elseif p:IsA("Texture") then
				if p.Name == "damier" or id == "chateau" and p.Parent.Name == "Sol" then
					p:Destroy()
				end
				continue
			elseif not p:IsA("BasePart") or p.Name == "Habillage" then
				continue
			end
			local q, s = p.Position, p.Size
			local dedans = math.abs(q.X) < 42.6 and math.abs(q.Z) < 56.6 and q.Y > 0.4 and q.Y < 25
			if id ~= "manoir" and dedans and (p.Material == M.Carpet and p.Name ~= "Sol" or p.Name == "Meuble" and p.Material == M.Fabric) and s.Y < 0.3 and q.Y < 1.6 then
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
			elseif id == "manoir" and CONFIG.Manoir3D == 0 and p.Name == "PapierPeint" and s.X > s.Z and s.X > 3 then -- dans chaque pièce, deux murs de rondins répondent aux deux murs de papier vieil or
				p.Color, p.Material = C(96, 60, 38), M.WoodPlanks
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t:Destroy()
					end
				end
				local nb = math.floor(s.Y / 2.2 + 0.5)
				for k = 1, nb do
					b(V(s.X, 0.34, s.Y / nb * 0.8), CFrame.new(q.X, q.Y - s.Y / 2 + (k - 0.5) * s.Y / nb, q.Z) * CFrame.Angles(math.pi / 2, 0, 0), k % 2 == 0 and C(142, 92, 56) or C(126, 80, 48), M.Wood)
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
			local nef = maison.plan == "nef" -- ailleurs, il s'arrête à l'entrée
			b(V(6, 0.1, nef and 108 or 25), CFrame.new(0, 1.08, nef and 0 or 41.5), C(150, 116, 56), M.Fabric)
			b(V(5.2, 0.12, nef and 108 or 25), CFrame.new(0, 1.09, nef and 0 or 41.5), C(28, 38, 82), M.Carpet)
		elseif id == "manoir" then -- des peaux par terre, autour du tapis rouge
			for k, c in { V(28, 0, 13), V(-28, 0, -40) } do
				local cf, teinte = sol(c.X, c.Z, 1.14), k % 3 == 0 and C(112, 80, 56) or k % 3 == 1 and C(226, 216, 196) or C(158, 122, 88)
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
		end
		ranger(maison) -- les lampes parties avec leur meuble
	end
	function S.agencer(maison, id, o) -- avant le décor du lieu, qui repeint ce qui reste
		maison.plan = S.tirer(id)
		if id == "backrooms" then
			sansEtage(maison, o)
		elseif maison.plan == "nef" or maison.plan == "cloitre" then
			ouvrirNef(maison, o)
		end
		demenager(maison, id, o)
		for _, liste in PLANS[maison.plan] or {} do
			for _, mur in liste do
				abattre(maison, mur, o)
			end
		end
		ranger(maison)
	end
	local BATIR = {} -- [architecture] = ce qu'on monte dedans
	---------------------------------------------------------------- Trois architectures par lieu, tirées au sort à chaque partie : jamais deux fois la même de suite
	-- `S.voulu` impose une architecture (outils). Les noms affichés et la lumière propre à chacune sont dans Config (Plans, Ambiances).
	local dernier = {}
	function S.tirer(id)
		local noms = {}
		for nom, p in CONFIG.Plans do
			if p.lieu == id and (nom ~= dernier[id] or S.voulu) then
				table.insert(noms, nom)
			end
		end
		table.sort(noms)
		local impose = S.impose -- le choix d'un admin (panneau) : pour une seule partie, et seulement si c'est bien son lieu qui sort
		S.impose = nil
		local choix = impose and CONFIG.Plans[impose].lieu == id and impose or S.voulu and table.find(noms, S.voulu) and S.voulu or noms[math.random(#noms)]
		dernier[id] = choix
		return choix
	end
	-- Évide la boîte a-b : ce qui est entièrement dedans part, les grandes pièces droites (murs, planchers, toits) sont recoupées autour du trou.
	local function trouer(maison, a, b, o)
		local d = maison.dossier
		local function dans(q)
			return q.X > a.X and q.X < b.X and q.Y > a.Y and q.Y < b.Y and q.Z > a.Z and q.Z < b.Z
		end
		for _, m in d:GetChildren() do -- un meuble part d'un bloc
			if m:IsA("Model") and dans((m:GetAttribute("Repere") or m:GetPivot()).Position + V(0, 0.2, 0)) then
				oter(m, o)
			end
		end
		for _, p in d:GetDescendants() do
			if not p:IsA("BasePart") or p.Parent == nil then
				continue
			end
			local cf, s, q = p.CFrame, p.Size / 2, p.Position
			local r, u, l = cf.RightVector, cf.UpVector, cf.LookVector
			local function etendue(axe) -- la moitié de sa taille, le long d'un axe du monde
				return math.abs(r[axe]) * s.X + math.abs(u[axe]) * s.Y + math.abs(l[axe]) * s.Z
			end
			local e = V(etendue("X"), etendue("Y"), etendue("Z"))
			local lo, hi = q - e, q + e
			if hi.X < a.X + 0.06 or lo.X > b.X - 0.06 or hi.Y < a.Y + 0.06 or lo.Y > b.Y - 0.06 or hi.Z < a.Z + 0.06 or lo.Z > b.Z - 0.06 then
				continue
			end
			local droite = math.max(math.abs(r.X), math.abs(r.Y), math.abs(r.Z)) > 0.999 and math.max(math.abs(u.X), math.abs(u.Y), math.abs(u.Z)) > 0.999
			local entiere = lo.X >= a.X and hi.X <= b.X and lo.Y >= a.Y and hi.Y <= b.Y and lo.Z >= a.Z and hi.Z <= b.Z
			if entiere or not droite or not p:IsA("Part") or p.Shape ~= Enum.PartType.Block or p:FindFirstChildOfClass("SpecialMesh") or math.max(e.X, e.Y, e.Z) < 1.6 then
				if entiere or dans(q) then
					oter(p, o)
				end
				continue
			end
			if p:FindFirstChildWhichIsA("ProximityPrompt", true) then
				if dans(q) then
					oter(p, o)
				end
				continue
			end
			local c0, c1 = lo:Max(a), hi:Min(b)
			local restes = {
				{ lo, V(c0.X, hi.Y, hi.Z) }, { V(c1.X, lo.Y, lo.Z), hi },
				{ V(c0.X, lo.Y, lo.Z), V(c1.X, hi.Y, c0.Z) }, { V(c0.X, lo.Y, c1.Z), V(c1.X, hi.Y, hi.Z) },
				{ V(c0.X, lo.Y, c0.Z), V(c1.X, c0.Y, c1.Z) }, { V(c0.X, c1.Y, c0.Z), V(c1.X, hi.Y, c1.Z) },
			}
			local premiere = true
			for _, m in restes do
				local t = m[2] - m[1]
				if math.min(t.X, t.Y, t.Z) > 0.06 then
					local n = premiere and p or p:Clone()
					n.Size = V(math.abs(r:Dot(V(t.X, 0, 0))) + math.abs(r:Dot(V(0, t.Y, 0))) + math.abs(r:Dot(V(0, 0, t.Z))), math.abs(u:Dot(V(t.X, 0, 0))) + math.abs(u:Dot(V(0, t.Y, 0))) + math.abs(u:Dot(V(0, 0, t.Z))), math.abs(l:Dot(V(t.X, 0, 0))) + math.abs(l:Dot(V(0, t.Y, 0))) + math.abs(l:Dot(V(0, 0, t.Z))))
					n.CFrame = cf.Rotation + (m[1] + m[2]) / 2
					if not premiere then
						n.Parent = p.Parent
					end
					premiere = false
				end
			end
			if premiere then
				oter(p, o)
			end
		end
		for _, liste in { maison.ailleurs, maison.lattes, maison.dehors } do
			for k = #liste, 1, -1 do
				if liste[k].Y > 13 and dans(liste[k] + V(0, 1, 0)) then
					table.remove(liste, k)
				end
			end
		end
	end
	local RESTE = { Sol = true, Latte = true, Trou = true, TrouRaton = true, Mur = true, Plafond = true, Marche = true, Rampe = true, Joue = true, Barreau = true, Rambarde = true, Poteau = true, Armoire = true, Trappe = true }
	local function degager(maison, x1, x2, z1, z2, o, tiroirs, haut) -- vide le rez-de-chaussée d'une zone : ni meuble, ni applique. Les cachettes sont déplacées ensuite, jamais détruites. `tiroirs` : garde aussi ce qui se fouille
		local garde = {}
		for _, t in tiroirs and maison.tiroirs or {} do
			for _, p in maison.dossier:GetChildren() do
				local q = ici(p)
				if q and ((q - t.boite.Position) * V(1, 0, 1)).Magnitude < 1.6 or t.boite:IsDescendantOf(p) then
					garde[p] = true
				end
			end
		end
		local voix = tiroirs and CONFIG.Voix[CONFIG.Plans[maison.plan].lieu].meubles or {} -- ce qu'on entend reste aussi
		for _, p in maison.dossier:GetChildren() do
			local q = not garde[p] and not voix[p.Name:gsub("_%l+$", "")] and ici(p)
			if q and q.X > x1 and q.X < x2 and q.Z > z1 and q.Z < z2 and q.Y > (p:IsA("Model") and 0.9 or 1.3) and q.Y < (haut or 10) and not RESTE[p.Name] and (haut or p.Name ~= "Lustre") then
				oter(p, o)
			end
		end
	end
	local function deplacer(maison, a, pied, vers) -- une armoire où l'on se cache, avec ses portes et ses yeux ; `vers` : où elles s'ouvrent
		local avant = a:GetAttribute("Sortie") or V(-1, 0, 0)
		local but = CFrame.new(pied.X, a.Position.Y, pied.Z) * CFrame.Angles(0, math.atan2(vers.X, vers.Z) - math.atan2(avant.X, avant.Z), 0) * a.CFrame.Rotation
		local bouge = but * a.CFrame:Inverse()
		for _, p in maison.dossier:GetChildren() do
			if p ~= a and (p.Name == "Deco" or p.Name == "Part") and p:IsA("BasePart") and ((p.Position - a.Position) * V(1, 0, 1)).Magnitude < 2.7 and math.abs(p.Position.Y - a.Position.Y) < 6 then
				p.CFrame = bouge * p.CFrame
			end
		end
		for _, p in a:GetDescendants() do
			if p:IsA("BasePart") then
				p.CFrame = bouge * p.CFrame
			end
		end
		a.CFrame = but
		a:SetAttribute("Sortie", vers)
	end
	local function cachettes(maison, x1, x2, z1, z2) -- celles du rez-de-chaussée qui se trouvent dans la zone
		local l = {}
		for _, a in maison.armoires do
			local q = a.Position
			if a.Name == "Armoire" and a.Size.Y > 8 and q.Y > 1 and q.Y < 13 and q.X > x1 and q.X < x2 and q.Z > z1 and q.Z < z2 then
				table.insert(l, a)
			end
		end
		return l
	end
	local function porteur(maison) -- la place d'un objet sculpté, posé à la fin (S.sculpter) ; `pieces` : les cubes qu'il remplace
		maison.sculptes = maison.sculptes or {}
		return function(nom, cf, echelle, pieces)
			table.insert(maison.sculptes, { nom, typeof(cf) == "Vector3" and CFrame.new(cf) or cf, echelle, pieces })
		end
	end
	local function lampe(maison, p, lumiere, portee, force, teinte)
		table.insert(maison.lampes, { part = p, lumiere = lumiere(p, portee, force, teinte), teinte = teinte })
	end
	local CIRE = C(255, 150, 74)
	local function torche(maison, b, lumiere, p, sens) -- `sens` : de quel côté est le pilier
		local manche = b(V(0.3, 1.5, 0.3), p, C(62, 42, 30), M.Wood, false, false, CFrame.Angles(0, 0, math.rad(sens * 18)))
		porteur(maison)("torche", CFrame.new(p + V(sens * 0.4, -0.9, 0)) * CFrame.Angles(0, -sens * math.pi / 2, 0), V(1, 1, 1), { manche })
		lampe(maison, b(V(0.34, 0.62, 0.34), p + V(-sens * 0.3, 0.9, 0), CIRE, M.Neon), lumiere, 26, 1.4, CIRE)
	end
	local function eteindre(maison, une) -- une dalle lumineuse sur `une` est morte pour de bon : des trous de noir entre deux flaques de lumière
		for k = #maison.lampes, 1, -1 do
			local l = maison.lampes[k]
			local q = l.part.Position
			if k % une == 0 and l.part.Name == "Neon" and math.abs(q.X) < 42 and math.abs(q.Z) < 56 and l.lumiere.Parent == l.part then
				l.lumiere:Destroy()
				l.part:RemoveTag("NeonFatigue")
				l.part.Color, l.part.Material = C(88, 88, 82), M.SmoothPlastic
				for n = #maison.lampes, 1, -1 do -- deux dalles peuvent partager une lumière
					if maison.lampes[n].lumiere == l.lumiere and n ~= k then
						maison.lampes[n].part.Color, maison.lampes[n].part.Material = C(88, 88, 82), M.SmoothPlastic
						l.mort, maison.lampes[n].mort = true, true
					end
				end
				l.mort = true
			end
		end
		for k = #maison.lampes, 1, -1 do
			if maison.lampes[k].mort then
				table.remove(maison.lampes, k)
			end
		end
	end
	local function plafond(maison, teinte, matiere) -- plus de faux plafond de bureau
		for _, p in maison.dossier:GetChildren() do
			if p.Name == "Rail" then
				p:Destroy()
			elseif p.Name == "Plafond" then
				p.Color, p.Material = teinte, matiere
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t:Destroy()
					end
				end
			end
		end
	end

	local FEU_ETE = { C(108, 40, 34), C(44, 62, 50), C(60, 48, 78), C(150, 116, 60), C(84, 60, 44) }
	function BATIR.bibliotheque(b, rng, libre, lumiere, _, _, maison, o) -- cinq rangs de livres en quinconce : plus d'axe, plus de vue, des allées étroites
		local BOIS, NOIR = C(70, 46, 34), C(34, 24, 20)
		local sculpter = porteur(maison)
		degager(maison, -4.8, 40.3, -26.6, 26.6, o)
		local rangs = { { 0, 6.1, 12.2, 23.5, 29.6, 35.7 }, { 7, 13.1, 19.2, 30.6, 36.7 } }
		for k = -2, 2 do
			for n, x in rangs[k % 2 + 1] do
				local z, dos = k * 10, n % 2 == 0 and 1 or -1 -- une sur deux tourne le dos
				local bas = (n + k) % 4 == 0 -- un rayon sur quatre s'arrête à hauteur d'épaule : on voit par-dessus, on s'y fait voir
				local h = bas and 5.2 or n % 3 == 0 and 9.4 or 10.4
				local pieces = { b(V(6.1, h, 2), V(x, 1 + h / 2, z), BOIS, M.Wood, true) }
				for e = 0, bas and 1 or 3 do
					table.insert(pieces, b(V(5.4, 1.5, 0.3), V(x, 2.6 + e * 2.4, z + dos * 1), FEU_ETE[(n + e) % 5 + 1], M.Fabric))
				end
				sculpter("bibliotheque", CFrame.new(x, 1, z - dos * 1.05) * CFrame.Angles(0, dos > 0 and 0 or math.pi, 0), V(1, h / 9.29, 1), pieces)
				if h > 10 then
					b(V(6.1, 0.3, 2.3), V(x, 11.5, z), NOIR, M.Wood)
				end
			end
		end
		for _, e in { { 6.1, -10, 1 }, { 30.6, 10, -1 }, { 13.1, 20, -1 } } do -- les échelles qui glissent le long des rangs
			local cf = CFrame.new(e[1], 5.6, e[2] + e[3] * 2.3) * CFrame.Angles(math.rad(e[3] * -14), 0, 0)
			for _, s in { -1, 1 } do
				b(V(0.24, 9.6, 0.24), (cf * CFrame.new(s * 0.8, 0, 0)).Position, BOIS, M.Wood, false, false, cf.Rotation)
			end
			for n = -3, 3 do
				b(V(1.6, 0.16, 0.3), (cf * CFrame.new(0, n * 1.3, 0)).Position, BOIS, M.Wood, false, false, cf.Rotation)
			end
		end
		local VERRE = C(255, 206, 140)
		for _, p in { V(3, 0, -15), V(28, 0, -15), V(17.5, 0, -5), V(37, 0, 5), V(3, 0, 5), V(24, 0, 15) } do -- des lampes de cuivre, au milieu des allées
			b(V(0.12, 3, 0.12), p + V(0, 11.4, 0), NOIR, M.Metal)
			b(V(0.5, 1.7, 1.7), p + V(0, 9.8, 0), C(28, 66, 48), M.Metal, false, true)
			lampe(maison, b(V(0.3, 1.2, 1.2), p + V(0, 9.45, 0), VERRE, M.Neon, false, true), lumiere, 22, 1.2, VERRE)
		end
		local murales = { { V(38.7, 0, -15), V(-1, 0, 0) }, { V(38.7, 0, 15), V(-1, 0, 0) }, { V(38.7, 0, -5), V(-1, 0, 0) }, { V(22, 0, 24.8), V(0, 0, -1) } }
		for k, a in cachettes(maison, -5, 41, -27, 27) do
			if murales[k] then
				deplacer(maison, a, murales[k][1], murales[k][2])
			end
		end
	end
	function BATIR.reception(b, rng, libre, lumiere, _, _, maison, o) -- la salle de réception : deux grandes tables dressées, d'un bout à l'autre de l'aile est (la scène « repas », deux fois). Rien n'y est cassé
		local NOIR, VERRE = C(34, 24, 20), C(255, 206, 140)
		degager(maison, 14.8, 40.3, -26.6, 26.6, o, true)
		for _, z in { -14, 14 } do
			for _, x in { 24, 32 } do
				b(V(0.12, 3, 0.12), V(x, 11.4, z), NOIR, M.Metal)
				b(V(0.5, 1.9, 1.9), V(x, 9.8, z), C(72, 24, 24), M.Metal, false, true)
				lampe(maison, b(V(0.3, 1.3, 1.3), V(x, 9.45, z), VERRE, M.Neon, false, true), lumiere, 20, 1, VERRE)
			end
		end
		local places = { { V(20.4, 0, -25), V(0, 0, 1) }, { V(35.5, 0, -25), V(0, 0, 1) }, { V(33.5, 0, 25), V(0, 0, -1) }, { V(20.4, 0, 25), V(0, 0, -1) } }
		for k, a in cachettes(maison, 13, 41, -27, 27) do
			if places[k] then
				deplacer(maison, a, places[k][1], places[k][2])
			end
		end
	end
	function BATIR.colonnes(b, rng, libre, lumiere, _, _, maison) -- la salle basse : une forêt de colonnes, on ne voit jamais le mur d'en face
		local PIERRE, SOMBRE = C(104, 100, 108), C(66, 62, 72)
		local sculpter = porteur(maison)
		local n = 0
		for i = -2.5, 2.5 do
			for j = -3.5, 2.5 do
				local x, z = i * 14, j * 14
				if libre(V(x, 5, z), V(3, 7, 3)) then
					n += 1
					sculpter("chateau_colonne", V(x, 1, z), V(1.05, 0.5, 1.05), {
						b(V(11.4, 2.3, 2.3), V(x, 6.9, z), PIERRE, M.Slate, true, true),
						b(V(3.1, 1.2, 3.1), V(x, 1.6, z), SOMBRE, M.Slate, true),
						b(V(3.3, 1.2, 3.3), V(x, 12.2, z), SOMBRE, M.Slate),
					})
					if n % 4 == 1 then
						torche(maison, b, lumiere, V(x - math.sign(x) * 1.6, 7.6, z), math.sign(x))
					end
				end
				b(V(14, 1, 1.3), V(x, 12.3, z), SOMBRE, M.Slate) -- les nervures, d'un chapiteau à l'autre
				if not (x == -7 and z > -30 and z < 2) then
					b(V(1.3, 1, 14), V(x, 12.31, z), SOMBRE, M.Slate)
				end
			end
		end
	end
	local function tribunes(b, maison) -- le garde-corps de l'étage autour du vide (la nef et le cloître)
		local PIERRE, SOMBRE, x, n, tour = C(104, 100, 108), C(70, 66, 76), NEF.x, NEF, CFrame.Angles(0, math.pi / 2, 0)
		maison.sculptes = maison.sculptes or {}
		local function balustrade(x1, z1, x2, z2)
			local enX, l = z1 == z2, math.abs(x1 - x2) + math.abs(z1 - z2)
			local c, cf = V((x1 + x2) / 2, 0, (z1 + z2) / 2), enX and CFrame.identity or tour
			local pierres = { b(V(l, 0.5, 0.9), c + V(0, 17, 0), PIERRE, M.Slate, true, false, cf), b(V(l, 0.4, 0.8), c + V(0, 14.2, 0), PIERRE, M.Slate, true, false, cf) }
			b(V(l + 0.6, 1.5, 0.5), c + V(0, 13.3, 0), SOMBRE, M.Slate, false, false, cf) -- la tranche du plancher
			local garde = b(V(l, 3.2, 0.4), c + V(0, 15.6, 0), PIERRE, M.Slate, true, false, cf)
			garde.Transparency, garde.CastShadow = 1, false
			local nb = math.max(1, math.floor(l / 1.7))
			for k = 1, nb do
				local e = (k - (nb + 1) / 2) * l / nb
				table.insert(pierres, b(V(0.45, 2.5, 0.45), c + (enX and V(e, 15.6, 0) or V(0, 15.6, e)), PIERRE, M.Slate))
			end
			local travees, places = math.max(1, math.round(l / 5.1)), {}
			for k = 1, travees do
				places[k] = CFrame.new(c + V(0, 14.1, 0)) * cf * CFrame.new((k - (travees + 1) / 2) * l / travees, 0, 0)
			end
			table.insert(maison.sculptes, { "balustrade", table.remove(places, 1), V(l / travees / 5.1, 1, 1), pierres, places })
		end
		balustrade(x, n.nord, x, n.sud)
		balustrade(-x, n.nord, -x, n.palier[1])
		balustrade(-x, n.palier[2], -x, n.sud)
		balustrade(-x, n.nord, x, n.nord)
		balustrade(-x, n.sud, x, n.sud)
		balustrade(-x, n.palier[1], n.palier[3], n.palier[1])
		balustrade(n.palier[3], n.palier[1], n.palier[3], n.palier[2])
	end
	function BATIR.cloitre(b, rng, libre, lumiere, couleur, motif, maison, o) -- un jardin mort au milieu du château, à ciel ouvert, une galerie couverte autour
		local PIERRE, SOMBRE, ARDOISE = C(104, 100, 108), C(70, 66, 76), C(50, 48, 58)
		local sculpter = porteur(maison)
		degager(maison, -5.4, 13.4, -45, 19.4, o)
		degager(maison, -13.4, -5.3, -45, -29, o)
		degager(maison, -13.4, -5.3, 0, 19.4, o)
		tribunes(b, maison)
		trouer(maison, V(-13.8, 21, -45.6), V(13.8, 60, 14.6), o) -- le ciel
		local herbe = b(V(18, 0.2, 53), V(0, 1.06, -15), C(52, 62, 44), M.Grass)
		herbe.CastShadow = false
		for _, a in { { 3.2, 53, 0.6, -15 }, { 18, 3.2, 0, -31 }, { 18, 3.2, 0, 4 } } do -- les allées, en croix
			b(V(a[1], 0.24, a[2]), V(a[3], 1.08, a[4]), C(88, 86, 92), M.Cobblestone).CastShadow = false
		end
		local function colonne(x, z)
			if not libre(V(x, 5, z), V(1.4, 6, 1.4)) then
				return false
			end
			b(V(1.7, 0.7, 1.7), V(x, 1.35, z), SOMBRE, M.Slate, true)
			b(V(6.6, 0.95, 0.95), V(x, 5, z), PIERRE, M.Slate, true, true)
			b(V(1.8, 0.8, 1.8), V(x, 8.6, z), SOMBRE, M.Slate, true)
			for _, s in { -1, 1 } do
				local enZ = math.abs(x) > 9
				b(enZ and V(0.8, 2.6, 0.8) or V(2.6, 0.8, 0.8), V(x + (enZ and 0 or s * 1.2), 8.7, z + (enZ and s * 1.2 or 0)), PIERRE, M.Slate, false, false, enZ and CFrame.Angles(math.rad(s * 48), 0, 0) or CFrame.Angles(0, 0, math.rad(s * 42)))
			end
			return true
		end
		for k = 0, 10 do
			local z = -42.6 + k * 5.6
			if colonne(9.6, z) and k % 4 == 1 then
				torche(maison, b, lumiere, V(10.6, 6.6, z), -1)
			end
			if (z < -30 or z > 1) and colonne(-9.6, z) and k % 4 == 1 then
				torche(maison, b, lumiere, V(-10.6, 6.6, z), 1)
			end
		end
		for _, x in { -4.8, 4.8 } do
			colonne(x, -42.6)
			colonne(x, 13.4)
		end
		local function appentis(x1, z1, x2, z2) -- le toit de la galerie : une architrave, puis l'ardoise en pente
			local enZ, l = x1 == x2, math.abs(x1 - x2) + math.abs(z1 - z2)
			local c = V((x1 + x2) / 2, 0, (z1 + z2) / 2)
			b(enZ and V(1.5, 1, l) or V(l, 1, 1.5), c + V(0, 9.5, 0), PIERRE, M.Slate, true)
			if enZ then
				local s = math.sign(x1)
				b(V(6.2, 0.5, l), c + V(s * 1.7, 11.2, 0), ARDOISE, M.Slate, true, false, CFrame.Angles(0, 0, math.rad(s * 28)))
			end
		end
		appentis(9.6, -44, 9.6, 15)
		appentis(-9.6, -44, -9.6, -29.6)
		appentis(-9.6, 1, -9.6, 15)
		appentis(-10.3, -42.6, 10.3, -42.6)
		appentis(-10.3, 13.4, 10.3, 13.4)
		-- Au milieu : un puits, une pleureuse qui barre l'allée, un arbre mort, des tombes.
		for k = 0, 7 do
			local a = k * math.pi / 4
			b(V(2.3, 2.6, 0.9), V(0.6 + math.cos(a) * 2.5, 2.3, 4 + math.sin(a) * 2.5), PIERRE:Lerp(SOMBRE, k % 3 * 0.3), M.Cobblestone, true, false, CFrame.Angles(0, -a + math.pi / 2, 0))
		end
		b(V(0.4, 4.4, 4.4), V(0.6, 2.4, 4), C(6, 7, 10), M.SmoothPlastic, true, true)
		for _, s in { -1, 1 } do
			b(V(0.5, 6, 0.5), V(0.6 + s * 2.6, 5.4, 4), C(54, 40, 32), M.Wood, true)
		end
		b(V(6, 0.6, 0.6), V(0.6, 8.2, 4), C(54, 40, 32), M.Wood)
		b(V(0.12, 4.6, 0.12), V(0.6, 5.8, 4), C(110, 96, 74), M.Fabric)
		local function poser(nom, x, z, tour, e, boite)
			local cube = b(boite, V(x, 1 + boite.Y / 2, z), PIERRE, M.Slate, true, false, CFrame.Angles(0, math.rad(tour), 0))
			sculpter(nom, CFrame.new(x, 1.1, z) * CFrame.Angles(0, math.rad(tour), 0), V(e, e, e), { cube })
		end
		poser("pleureuse", 0.6, -11, 0, 1.1, V(3.4, 7.6, 3.4))
		poser("arbre_mort", 1, -31, 40, 1.45, V(2, 14, 2))
		poser("sarcophage", 5.4, -22, 8, 0.9, V(4.6, 3.2, 7.8))
		poser("tombe_croix", -5.4, -36, -12, 1, V(2.6, 4.4, 1.2))
		poser("tombe_croix", 6, -37, 9, 0.9, V(2.4, 4, 1.2))
		poser("tombe_dalle", 5.8, -3, -6, 0.95, V(3, 3.6, 1.4))
		for _, z in { -30, -2 } do
			local lune = b(V(1, 1, 1), V(0, 21, z), C(150, 176, 235), M.SmoothPlastic)
			lune.Transparency = 1
			lampe(maison, lune, lumiere, 46, 1.2, C(140, 166, 235))
		end
	end
	local function puits(b, couleur, motif) -- l'escalier de la cave, fermé sur trois côtés, on y entre par le nord (les trois niveaux des Backrooms). Rend de quoi monter d'autres cloisons
		local PLINTHE = C(146, 130, 90)
		local function cloison(centre, l, enX)
			local q = b(enX and V(l, 12, 1.2) or V(1.2, 12, l), centre + V(0, 7, 0), couleur, M.SmoothPlastic, true, false, nil, "Cloison")
			for _, f in enX and { Enum.NormalId.Front, Enum.NormalId.Back } or { Enum.NormalId.Left, Enum.NormalId.Right } do
				motif(q, f, "papier", couleur, 6, 6, 0)
			end
			return q, b(enX and V(l + 0.3, 1.1, 1.5) or V(1.5, 1.1, l + 0.3), centre + V(0, 1.55, 0), PLINTHE, M.Wood)
		end
		cloison(V(-6.9, 0, -16.8), 10.4, false)
		cloison(V(-10.3, 0, -11.2), 7, true)
		return cloison
	end
	-- Les Backrooms se vident ici ; leur architecture se monte après l'agrandissement, en vraies mesures (NIVEAUX, plus bas).
	local function vierge(b, couleur, motif, maison, o)
		puits(b, couleur, motif)
		degager(maison, -40.3, 40.3, -54, 27, o, true)
		plafond(maison, C(60, 58, 40), M.SmoothPlastic)
		for k = #maison.lampes, 1, -1 do -- les vieilles dalles, posées au hasard, laissent la place à une vraie grille
			local l = maison.lampes[k]
			local q = l.part.Position
			if math.abs(q.X) < 42 and math.abs(q.Z) < 56 and q.Y > 1 and q.Y < 14 then
				l.lumiere:Destroy()
				table.remove(maison.lampes, k)
			end
		end
		for _, p in maison.dossier:GetChildren() do
			if p.Name == "Neon" and p:IsA("BasePart") and math.abs(p.Position.X) < 42 and math.abs(p.Position.Z) < 56 and p.Position.Y > 1 then
				p:Destroy()
			end
		end
	end
	function BATIR.dedale(b, _, _, _, couleur, motif, maison, o)
		vierge(b, couleur, motif, maison, o)
	end
	BATIR.hotel = BATIR.dedale
	function BATIR.bassins(b, _, _, _, couleur, motif, maison, o)
		vierge(b, couleur, motif, maison, o)
	end
	function BATIR.nef(b, rng, libre, lumiere, _, _, maison) -- la nef : vingt-quatre studs de haut, des piliers d'un seul jet, une tribune de chaque côté
		local PIERRE, SOMBRE, FER, CIRE = C(104, 100, 108), C(70, 66, 76), C(38, 36, 42), C(255, 150, 74)
		local x, n, tour, bloc = NEF.x, NEF, CFrame.Angles(0, math.pi / 2, 0), b
		maison.sculptes = {}
		local function sculpter(nom, pied, echelle, pieces) -- la place d'un objet sculpté, posé à la fin (S.sculpter)
			table.insert(maison.sculptes, { nom, CFrame.new(pied), echelle, pieces })
		end
		tribunes(b, maison)
		local gardes = {}
		for _, m in maison.dossier:GetChildren() do
			if m.Name == "Armure" then
				table.insert(gardes, m)
			end
		end
		for k = 0, 5 do
			local z = -49 + k * 14 -- entre les portes
			for _, s in { -1, 1 } do
				if s < 0 and (k == 2 or k == 3) then -- l'escalier est là : le pilier part de la tribune
					sculpter("chateau_colonne", V(-15.1, 14, z), V(0.68, 0.443, 0.68), { b(V(10.6, 1.8, 1.8), V(-15.1, 19.3, z), PIERRE, M.Slate, true, true) })
					b(V(3.4, 1.1, 1.3), V(-13.8, 24.1, z), PIERRE, M.Slate)
					continue
				end
				sculpter("chateau_colonne", V(s * 12.3, 1, z), V(1, 0.995, 1), {
					b(V(23.8, 2.2, 2.2), V(s * 12.3, 12.9, z), PIERRE, M.Slate, true, true),
					b(V(3, 1.4, 3), V(s * 12.3, 1.7, z), SOMBRE, M.Slate, true),
					b(V(3, 0.9, 3), V(s * 12.3, 12.6, z), SOMBRE, M.Slate),
					b(V(3.2, 1.2, 3.2), V(s * 12.3, 23.6, z), SOMBRE, M.Slate),
				})
				if k % 2 == (s < 0 and 0 or 1) then
					torche(maison, b, lumiere, V(s * 10.9, 8.4, z), s)
				end
				local garde = k < 4 and table.remove(gardes)
				if garde then -- une haie d'honneur : personne dedans
					garde:PivotTo(CFrame.lookAlong(V(s * 9.4, 1 + (garde:GetAttribute("Bas") or 3.64), z), V(-s, 0, 0)))
				end
			end
			local arc = { b(V(24.6, 1.1, 1.3), V(0, 24.1, z), PIERRE, M.Slate) } -- l'arc, d'un pilier à l'autre
			for _, s in { -1, 1 } do
				table.insert(arc, b(V(5.4, 1, 1.1), V(s * 9.4, 22.7, z), PIERRE, M.Slate, false, false, CFrame.Angles(0, 0, math.rad(s * -38))))
			end
			sculpter("arc", V(0, 24.8, z), V(0.99, 1, 1), arc)
		end
		for _, z in { -28, 0 } do -- deux couronnes de fer, très haut
			local fers = {}
			local function b(...) -- tout ce qui suit laisse la place au lustre sculpté
				local p = bloc(...)
				table.insert(fers, p)
				return p
			end
			for k = 0, 9 do
				local a = k * math.pi / 5
				b(V(3, 0.4, 0.3), V(math.cos(a) * 4.5, 17.4, z + math.sin(a) * 4.5), FER, M.Metal, false, false, CFrame.Angles(0, -a + math.pi / 2, 0))
				b(V(0.35, 1, 0.35), V(math.cos(a) * 4.5, 18.1, z + math.sin(a) * 4.5), C(226, 206, 170), M.SmoothPlastic)
			end
			b(V(0.16, 6.6, 0.16), V(0, 21, z), FER, M.Metal)
			b(V(9, 0.25, 0.25), V(0, 17.5, z), FER, M.Metal)
			b(V(0.25, 0.25, 9), V(0, 17.5, z), FER, M.Metal)
			local coeur = b(V(0.7, 0.7, 0.7), V(0, 18, z), CIRE, M.Neon)
			sculpter("hub_lustre", V(0, 16.2, z), V(1.2, 1.2, 1.2), fers)
			table.insert(maison.lampes, { part = coeur, lumiere = lumiere(coeur, 42, 1.3, C(255, 170, 96)), teinte = CIRE })
		end
		for _, s in { -1, 1 } do -- au fond, deux longs vitraux
			local VITRAIL = { C(120, 30, 40), C(38, 56, 120), C(150, 104, 40), C(46, 92, 66) }
			b(V(6, 9.6, 0.3), V(s * 9, 19.2, -55.1), FER, M.Metal)
			for l = 0, 2 do
				for h = 0, 4 do
					b(V(1.7, 1.7, 0.2), V(s * 9 + (l - 1) * 1.85, 15.6 + h * 1.8, -54.9), VITRAIL[(l * 2 + h * 3) % 4 + 1], M.Neon).Transparency = 0.35
				end
			end
		end
	end
	function BATIR.sejour(b, rng, libre, lumiere) -- le grand séjour : des poteaux de sapin là où étaient les murs, et une cheminée ouverte des deux côtés
		local SAPIN, FONCE, GALET, NOIR = C(116, 74, 46), C(80, 48, 34), C(104, 98, 92), C(26, 22, 20)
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
	-- Pendant la partie. `outils` : ceux de Partie.
	---------------------------------------------------------------- La carte des bots : où l'on marche, et par où passer
	-- Le calcul de chemin de Roblox échouait en silence, et le chasseur restait planté. Ici, tout est à nous, et se joue pareil dans outils/jouer.mjs.
	-- Des cases de deux studs sur chaque sol ; deux cases se rejoignent si un corps passe de l'une à l'autre. Les liens se mesurent à la demande, puis se gardent.
	function S.tisser(maison, ignores)
		local PAS, X0, Z0, NX, NZ = 2, -88, -140, 89, 122
		local N = { lieux = {} }
		local filtre = CONFIG.rayon()
		filtre.FilterType, filtre.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
		local cols, liens, L, atteints = {}, {}, N.lieux, nil
		local function filtrer()
			local t = ignores()
			for _, p in maison.dossier:GetChildren() do
				if p.Name == "Porte" or p:GetAttribute("Valeur") then -- une porte s'ouvre, une pièce se traverse
					table.insert(t, p)
				end
			end
			filtre.FilterDescendantsInstances = t
		end
		filtrer()
		for i = 0, NX - 1 do
			for k = 0, NZ - 1 do
				local x, z, y, c = X0 + i * PAS, Z0 + k * PAS, 25, {}
				for _ = 1, 9 do
					local r = workspace:Raycast(V(x, y, z), V(0, -16 - y, 0), filtre)
					if not r then
						break
					end
					local s = r.Position.Y
					local dessus = r.Normal.Y > 0.55 and s < 24 and not workspace:Raycast(V(x, s + 0.3, z), V(0, 5, 0), filtre) and workspace:Raycast(V(x, s + 4.8, z), V(0, -5, 0), filtre)
					if dessus and math.abs(dessus.Position.Y - s) < 0.1 then -- cinq studs de vide au-dessus ; l'herbe sous un plancher ne compte pas
						local q = r.Instance
						-- ni sur les meubles : on y monte si c'est le seul chemin, jamais par confort
						table.insert(L, { x = x, y = s, z = z, i = i, k = k, haut = q ~= workspace.Terrain and q.Size.X * q.Size.Z < 40 and math.abs(q.CFrame.UpVector.Y) > 0.98 or nil })
						table.insert(c, #L)
					end
					y = s - 0.6
				end
				cols[i * NZ + k] = c
			end
			if i % 6 == 5 then
				task.wait()
			end
		end
		local function passe(a, b, rayon) -- un corps va de l'un à l'autre : une boule à la taille, une à la poitrine
			local d = V(b.x - a.x, b.y - a.y, b.z - a.z)
			for _, h in { 1.75, 3.7 } do
				if workspace:Spherecast(V(a.x, a.y + h, a.z), rayon, d, filtre) then
					return false
				end
			end
			return true
		end
		local function voisins(n)
			local l = liens[n]
			if l then
				return l
			end
			l = {}
			liens[n] = l
			local a, ouverts = L[n], 0
			for di = -1, 1 do
				for dk = -1, 1 do
					local i, k = a.i + di, a.k + dk
					for _, m in (di ~= 0 or dk ~= 0) and i >= 0 and i < NX and k >= 0 and k < NZ and cols[i * NZ + k] or {} do
						local b = L[m]
						local monte = b.y - a.y
						if monte < 2.3 and monte > -4 and not (di ~= 0 and dk ~= 0 and math.abs(monte) > 0.6) and passe(a, b, 1) then
							ouverts += 1
							table.insert(l, m)
							table.insert(l, (di ~= 0 and dk ~= 0 and 2.83 or 2) + math.abs(monte) * 0.6 + (b.haut and monte > 0.7 and 14 or 0) + (monte < -2.4 and 6 or 0))
						end
					end
				end
			end
			l.serre = ouverts < 8 and 1.2 or 0 -- contre un mur : il préfère le milieu du passage
			return l
		end
		function N.pres(p, portee) -- la case où l'on est, d'après un point du corps ou d'un objet
			local i, k = math.round((p.X - X0) / PAS), math.round((p.Z - Z0) / PAS)
			local mieux, note = nil, math.huge
			for r = 0, portee or 2 do
				for di = -r, r do
					for dk = -r, r do
						if math.max(math.abs(di), math.abs(dk)) == r and i + di >= 0 and i + di < NX and k + dk >= 0 and k + dk < NZ then
							for _, n in cols[(i + di) * NZ + k + dk] or {} do
								local b = L[n]
								local bas = p.Y - b.y
								if bas > -1.5 and bas < 8 then
									local e = math.abs(bas - 3) + (V(b.x, 0, b.z) - V(p.X, 0, p.Z)).Magnitude + (atteints and not atteints[n] and 60 or #voisins(n) == 0 and 50 or 0)
									if e < note then
										mieux, note = n, e
									end
								end
							end
						end
					end
				end
				if mieux and note < 40 then
					break
				end
			end
			return mieux
		end
		local function droit(a, b) -- tout droit de a à b : du sol tout le long, et la place d'un corps
			if math.abs(a.y - b.y) > 0.5 or a.haut or b.haut or not passe(a, b, 1.35) then
				return false
			end
			local d = V(b.x - a.x, 0, b.z - a.z)
			for q = 1, math.ceil(d.Magnitude / PAS) - 1 do
				local p, sol = V(a.x, a.y, a.z) + d * (q * PAS / d.Magnitude), false
				for _, n in cols[math.round((p.X - X0) / PAS) * NZ + math.round((p.Z - Z0) / PAS)] or {} do
					sol = sol or math.abs(L[n].y - a.y) < 0.6
				end
				if not sol then
					return false
				end
			end
			return true
		end
		-- Le chemin de `de` à `vers`, en points au ras du sol. `peur` : { point, portée, poids }, ce qu'il contourne. Rien si l'on n'y va pas à pied.
		function N.chemin(de, vers, peur)
			local A, B = N.pres(de, 3), N.pres(vers, 4)
			if not (A and B) then
				return nil
			end
			local but, cout, pere, clos = L[B], { [A] = 0 }, {}, {}
			local tas, notes, n = { A }, { 0 }, 1
			local function mettre(q, f)
				n += 1
				local i = n
				while i > 1 and notes[i // 2] > f do
					tas[i], notes[i] = tas[i // 2], notes[i // 2]
					i //= 2
				end
				tas[i], notes[i] = q, f
			end
			local function oter()
				local tete, q, f = tas[1], tas[n], notes[n]
				tas[n], notes[n] = nil, nil
				n -= 1
				local i = 1
				while n > 0 do
					local c = i * 2
					if c > n then
						break
					end
					if c < n and notes[c + 1] < notes[c] then
						c += 1
					end
					if notes[c] >= f then
						break
					end
					tas[i], notes[i] = tas[c], notes[c]
					i = c
				end
				if n > 0 then
					tas[i], notes[i] = q, f
				end
				return tete
			end
			local vus = 0
			while n > 0 do
				local q = oter()
				if q == B then
					break
				end
				if not clos[q] then
					clos[q] = true
					vus += 1
					if vus > 6000 then
						return nil
					end
					local l = voisins(q)
					for v = 1, #l, 2 do
						local w = l[v]
						if not clos[w] then
							local b = L[w]
							local c = cout[q] + l[v + 1] + l.serre
							if peur then
								local e = V(b.x - peur[1].X, (b.y + 3 - peur[1].Y) * 2, b.z - peur[1].Z).Magnitude
								c += e < peur[2] and (peur[2] - e) * peur[3] or 0
							end
							if c < (cout[w] or math.huge) then
								cout[w], pere[w] = c, q
								mettre(w, c + V(b.x - but.x, b.y - but.y, b.z - but.z).Magnitude)
							end
						end
					end
				end
			end
			if A ~= B and not pere[B] then
				return nil
			end
			local suite, q = {}, B
			while q do
				table.insert(suite, 1, L[q])
				q = pere[q]
			end
			-- On tend le fil : plus de zigzag de case en case.
			local points, i = { suite[1] }, 1
			while i < #suite do
				local j = math.min(i + 9, #suite)
				while j > i + 1 and not droit(suite[i], suite[j]) do
					j -= 1
				end
				i = j
				table.insert(points, suite[i])
			end
			for k, p in points do
				points[k] = { Position = V(p.x, p.y, p.z), Action = Enum.PathWaypointAction.Walk }
			end
			return points
		end
		function N.oublier(ou, portee) -- un mur a bougé : les liens d'à côté se remesurent
			filtrer()
			for n, a in L do
				if not ou or (V(a.x, 0, a.z) - V(ou.X, 0, ou.Z)).Magnitude < portee then
					liens[n] = nil
				end
			end
		end
		function N.preparer(depart) -- tous les liens d'avance, un peu à la fois ; puis ce qu'on atteint vraiment à pied : un dessus de table n'est pas un but
			for n in L do
				voisins(n)
				if n % 160 == 0 then
					task.wait()
				end
			end
			local vus, file = {}, { N.pres(depart, 4) }
			if file[1] then
				vus[file[1]] = true
			end
			while #file > 0 do
				local l = liens[table.remove(file)] or {}
				for v = 1, #l, 2 do
					if not vus[l[v]] then
						vus[l[v]] = true
						table.insert(file, l[v])
					end
				end
			end
			atteints = vus
		end
		return N
	end

	-- Les statues du château : une armure de plates vide sur son socle, un chevalier de musée. En cubes ici ; le lot « decor » apporte la vraie (outils/meubles/decor.py). Rien du monstre d'autrefois.
	function S.armure()
		local m = Instance.new("Model")
		m.Name, m.WorldPivot = "Armure", CFrame.new(0, 3.5, 0)
		m:SetAttribute("Bas", 3.5)
		local ACIER, SOMBRE = C(142, 146, 152), C(98, 102, 110)
		for _, q in {
			{ "Socle", 2.9, 0.46, 2.7, 0, 0.23, 0, C(70, 46, 32), M.Wood }, { "Piece", 0.6, 2.6, 0.7, -0.5, 1.8, 0, SOMBRE, M.Metal }, { "Piece", 0.6, 2.6, 0.7, 0.5, 1.8, 0, SOMBRE, M.Metal },
			{ "Piece", 1.7, 0.8, 1.1, 0, 3.4, 0, SOMBRE, M.Metal }, { "Piece", 1.8, 1.7, 1.2, 0, 4.6, 0, ACIER, M.Metal }, { "Piece", 0.9, 1, 0.9, 0, 6.3, 0, ACIER, M.Metal }, { "Piece", 0.7, 0.1, 0.1, 0, 6.4, -0.46, C(10, 10, 12), M.SmoothPlastic },
			{ "Piece", 0.55, 1.7, 0.6, -1.15, 4.6, 0, SOMBRE, M.Metal }, { "Piece", 0.55, 1.7, 0.6, 1.15, 4.6, 0, SOMBRE, M.Metal }, { "Piece", 0.3, 2.8, 0.1, 0, 1.9, -0.95, ACIER, M.Metal }, { "Piece", 1.4, 0.16, 0.16, 0, 3.35, -0.95, C(168, 128, 62), M.Metal },
			{ "Boite", 2.6, 7, 2.4, 0, 3.5, 0, ACIER, M.Metal },
		} do
			local p = Instance.new("Part")
			p.Name, p.Size, p.CFrame, p.Color, p.Material = q[1], V(q[2], q[3], q[4]), CFrame.new(q[5], q[6], q[7]), q[8], q[9]
			p.Anchored, p.CanCollide, p.CanTouch, p.CastShadow, p.Transparency = true, q[1] == "Boite", false, q[1] ~= "Boite", q[1] == "Boite" and 1 or 0
			p.Parent = m
		end
		return m
	end
	---------------------------------------------------------------- Une pièce, une scène
	-- Chaque pièce fermée du manoir et du château a un grand sujet en son milieu : on le contourne, on se cache derrière, et c'est lui qui dit où l'on est. Un sol et des murs qui ne sont qu'à elle, aussi.
	local CLES = { Cuisiniere = "cuisine", MachineLaver = "buanderie", Baignoire = "bain", Buffet = "repas", Lit = "chambre", CoffreFort = "bureau" } -- le meuble qui trahit la pièce
	-- { matière, couleur, motif, sa couleur, taille du motif, transparence }. `plein` : du sol au plafond, sans lambris.
	-- Un seul carrelage par maison, dans les pièces d'eau ; partout ailleurs, le sol et les murs du lieu.
	local CARREAUX = { sol = { M.Marble, C(82, 78, 72), "damier", C(48, 46, 45), 7, 0.3 }, mur = { M.CeramicTiles, C(150, 144, 126) }, plein = true }
	local FINITIONS = { manoir = { cuisine = { sol = CARREAUX.sol }, bain = CARREAUX, buanderie = { sol = CARREAUX.sol } }, chateau = {} }
	-- { place au sol (long, large), f, écart au milieu de la pièce quand un lustre y pend }. f(cf, bloc, objet, id, flamme) : cf au sol. `bloc` : un cube solide ; `objet` : ce qui prend sa place une fois les lots arrivés.
	local BOIS, FER, TOILE = C(66, 44, 32), C(40, 38, 40), C(186, 178, 158)
	local SCENES = {
		cuisine = { 10, 6, function(p, bloc, objet)
			objet("ilot", p, V(1.35, 1, 1.3), { bloc(V(8.8, 4, 4.4), p, BOIS, M.WoodPlanks) })
			objet("batterie", p * CFrame.new(0, 6.6, 0), V(1.1, 1, 1.1), { bloc(V(6, 0.2, 2.4), p * CFrame.new(0, 9.5, 0), FER, M.Metal, true) })
		end, 4 },
		repas = { 18, 9, function(cf, bloc, objet, id, flamme)
			for _, x in { -3.85, 3.85 } do
				objet("table", cf * CFrame.new(x, 0, 0), V(1, 1, 1), { bloc(V(7.7, 3, 4.4), cf * CFrame.new(x, 0, 0), BOIS, M.Wood) })
			end
			objet("couvert", cf * CFrame.new(0, 3, 0), V(1.08, 1, 1), { bloc(V(12, 0.1, 1.4), cf * CFrame.new(0, 3, 0), C(92, 26, 32), M.Fabric, true) })
			for _, q in { V(-3.35, 1.98, 0), V(-4.02, 1.62, 0), V(-2.68, 1.62, 0), V(3.35, 1.98, 0), V(2.68, 1.62, 0), V(4.02, 1.62, 0) } do
				flamme(cf * CFrame.new(q + V(0, 3.24, 0)))
			end
			for k = -1, 1 do
				for _, z in { -3.6, 3.6 } do
					local c = cf * CFrame.new(k * 4.6, 0, z) * CFrame.Angles(0, z > 0 and math.pi or 0, 0)
					objet("chaise_bois", c, V(1, 1, 1), { bloc(V(1.8, 2.2, 1.8), c, BOIS, M.Wood) })
				end
			end
			for _, x in { -9, 9 } do
				local c = cf * CFrame.new(x, 0, 0) * CFrame.Angles(0, x > 0 and -math.pi / 2 or math.pi / 2, 0)
				objet(id == "chateau" and "siege" or "chaise_bois", c, V(1, 1, 1), { bloc(V(2, 2.4, 2), c, BOIS, M.Wood) })
			end
		end },
		bureau = { 8, 6, function(cf, bloc, objet, id)
			local boite = bloc(V(6, 9.1, 4.1), cf, BOIS, M.WoodPlanks)
			for k, tour in { 0, math.pi } do -- deux rangées dos à dos : on passe d'un côté ou de l'autre
				local p = cf * CFrame.Angles(0, tour, 0) * CFrame.new(0, 0, 1.05)
				objet(id == "chateau" and "ossuaire" or "bibliotheque", p, V(1, 1, 1), { k == 1 and boite or bloc(V(0.2, 0.2, 0.2), cf * CFrame.new(0, 4, 0), BOIS, M.Wood, true) })
			end
			local g = cf * CFrame.new(5.2, 0, 0.6)
			objet("hub_globe", g, V(1, 1, 1), { bloc(V(1.8, 3.6, 1.8), g, BOIS, M.Wood) })
		end },
		bain = { 9, 8, function(cf, bloc, objet, id)
			if id == "chateau" then -- pas de baignoire de ville : une crypte, son sarcophage, sa pleureuse
				objet("sarcophage", cf, V(1, 1, 1), { bloc(V(5, 3.4, 8.2), cf, C(92, 88, 96), M.Slate) })
				local p = cf * CFrame.new(0, 0, -6.6)
				objet("pleureuse", p, V(1, 1, 1), { bloc(V(2.6, 7, 2.6), p, C(110, 106, 112), M.Slate) })
				return
			end
		end, 3.8 },
		buanderie = { 13, 15, function(cf, bloc, objet, id)
			for k, z in { -5.2, 0, 5.2 } do
				local p = cf * CFrame.new(0, 0, z) * CFrame.Angles(0, id == "chateau" and k == 2 and math.pi or 0, 0)
				if id == "chateau" then -- la salle d'armes
					objet("ratelier", p, V(1, 1, 1), { bloc(V(6, 6.2, 1), p, BOIS, M.Wood) })
				else
					objet("draps", p, V(1, 1, 1), { bloc(V(6.8, 7, 1.1), p, TOILE, M.Fabric) })
				end
			end
		end },
	}
	local function ouvertes(plan) -- les pièces dont l'architecture a fait tomber un mur : { [x, z] = vrai }
		local t, n = {}, 0
		for _, liste in PLANS[plan] or {} do
			for _, mur in liste do
				if mur[1] ~= "c" then
					n += 1
					for _, e in { -14, 14 } do
						t[mur[1] == "x" and mur[2] + e .. "," .. mur[3] or mur[3] .. "," .. mur[2] + e] = true
					end
				end
			end
		end
		return t, n
	end
	local function scenes(maison, id, b, motif, o)
		local d, rng, poser, F = maison.dossier, Random.new(), porteur(maison), Enum.NormalId
		local ouverte, abattus = ouvertes(maison.plan)
		if not FINITIONS[id] or abattus > 6 then -- plus un mur : ce n'est plus une suite de pièces
			return
		end
		local salles = {}
		for _, m in d:GetChildren() do
			local genre = m:IsA("Model") and CLES[m.Name:gsub("_" .. id .. "$", "")]
			local p = genre and (m:GetAttribute("Repere") or m:GetPivot()).Position
			if p and p.Y > 0 and p.Y < 12 and math.abs(p.X) > 14 and math.abs(p.X) < 42 and math.abs(p.Z) < 56 then
				salles[(p.X > 0 and 28 or -28) .. "," .. p.Z // 28 * 28 + 14] = genre
			end
		end
		if maison.plan == "reception" then
			salles["28,-14"], salles["28,14"] = "repas", "repas"
		end
		local ancre -- le milieu de la scène : elle se déplace d'un bloc quand la maison s'agrandit
		local function bloc(taille, cf, teinte, matiere, creux)
			local q = cf * CFrame.new(0, taille.Y / 2, 0)
			local p = b(taille, q.Position, teinte, matiere, not creux, false, q.Rotation)
			p:SetAttribute("Ancre", ancre)
			return p
		end
		local function flamme(cf)
			b(V(0.14, 0.34, 0.14), cf.Position, C(255, 190, 104), M.Neon, false, false, nil, "Flamme"):SetAttribute("Ancre", ancre)
		end
		for cle, genre in salles do
			local x, z = table.unpack(string.split(cle, ","))
			local centre = V(tonumber(x), 1, tonumber(z))
			local function dedans(p, marge)
				return p.Y > 0 and p.Y < 13 and math.abs(p.X - centre.X) < marge and math.abs(p.Z - centre.Z) < marge
			end
			if genre == "repas" or genre == "cuisine" then -- la grande table remplace la petite et ses chaises ; un seul îlot par cuisine
				for _, m in d:GetChildren() do
					local nom = m:IsA("Model") and m.Name:gsub("_" .. id .. "$", "")
					local p = (nom == "Ilot" or nom == "Table" or nom == "ChaiseBois") and (m:GetAttribute("Repere") or m:GetPivot()).Position
					if p and dedans(p, 14) then
						for _, q in d:GetChildren() do
							if q.Name == "Boite" and ((q.Position - p) * V(1, 0, 1)).Magnitude < 0.4 and math.abs(q.Position.Y - p.Y) < 4 then
								q:Destroy()
							end
						end
						m:Destroy()
					end
				end
			end
			if genre == "bain" and id == "chateau" then -- ni cuvette ni miroir de salle de bain dans une crypte
				local partis = {}
				for _, p in d:GetChildren() do
					local q = ici(p)
					if q and dedans(q, 14) and (p.Name == "Meuble" and p:IsA("BasePart") or p.Name == "Lavabo_chateau") then
						table.insert(partis, p:IsA("Model") and p:GetAttribute("Repere") and p:GetAttribute("Repere").Position or q)
						oter(p, o)
					end
				end
				for _, q in d:GetChildren() do
					for _, p in q.Name == "Boite" and partis or {} do
						if q.Parent and ((q.Position - p) * V(1, 0, 1)).Magnitude < 1.5 then
							q:Destroy()
						end
					end
				end
			end
			local def, place, ecart = SCENES[genre] or { 1, 1 }, nil, 0
			for _, m in d:GetChildren() do -- rien sous le lustre qui monte jusqu'à lui
				if m:IsA("Model") and m.Name:find("Lustre") and (m:GetPivot().Position * V(1, 0, 1) - centre * V(1, 0, 1)).Magnitude < 3 then
					ecart = def[4] or 0
				end
			end
			for _, angle in { 0, 90 } do
				for _, e in { V(0, 0, ecart), V(0, 0, -ecart), V(0, 0, ecart + 1.5), V(1.5, 0, ecart), V(-1.5, 0, ecart), V(0, 0, -ecart - 1.5) } do
					local l, p = def[1] + 1, def[2] + 1
					e = angle == 0 and e or V(e.Z, 0, e.X)
					place = place or maison.libre(centre + e + V(0, 4, 0), angle == 0 and V(l, 6, p) or V(p, 6, l)) and CFrame.new(centre + e) * CFrame.Angles(0, math.rad(angle), 0)
				end
			end
			if place and def[3] then
				ancre = place.Position
				def[3](place, bloc, poser, id, flamme)
			end
			local fini = not ouverte[cle] and FINITIONS[id][genre]
			for _, p in fini and d:GetChildren() or {} do
				local sol = p.Name == "Sol" and p:IsA("BasePart") and p.Size.X * p.Size.Z > 500 and fini.sol
				if not (p:IsA("BasePart") and (sol or fini.mur and p.Name == "PapierPeint") and dedans(p.Position, 14)) then
					continue
				end
				local g, q, s = sol or fini.mur, p.Position, p.Size
				p.Material, p.Color, p.Reflectance = g[1], g[2], 0
				p:SetAttribute("Fini", (sol or fini.plein) and "plein" or "papier")
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t:Destroy()
					end
				end
				if g[3] then
					local face = sol and F.Top or s.X > s.Z and (centre.Z > q.Z and F.Back or F.Front) or centre.X > q.X and F.Right or F.Left
					motif(p, face, g[3], g[4], g[5], g[5], g[6])
				end
			end
		end
	end
	function S.batir(maison, id, o, couleur, motif) -- après le décor : ce qu'on monte à la place
		local function b(taille, position, teinte, matiere, solide, rond, angle, nom)
			local p = o.bloc(maison.dossier, taille, Vector3.zero, teinte, matiere, nom or "Agencement", rond and Enum.PartType.Cylinder or nil)
			p.CFrame = CFrame.new(position) * (angle or (rond and CFrame.Angles(0, 0, math.pi / 2)) or CFrame.identity)
			p.CanCollide = solide == true
			p.CastShadow = taille.X * taille.Y * taille.Z > 12
			return p
		end
		BATIR[maison.plan](b, Random.new(), maison.libre, o.lumiere, couleur, motif, maison, o)
		scenes(maison, id, b, motif, o)
		ranger(maison)
		o.tableau:SetAttribute("Plan", maison.plan) -- la lumière et la brume, chez les joueurs
	end
	-- Le tri : peu de couleurs, chacune son rôle. Le mur est froid et mat, le bois sombre, le rouge pour les tapis et les portes ; le butin et les lampes sont seuls à briller.
	local TRI = {
		manoir = {
			mur = C(92, 97, 90), papier = C(112, 117, 108), rondin = { C(82, 60, 46), C(72, 52, 40) }, bois = C(54, 39, 32), plafond = C(48, 38, 34), sol = C(92, 74, 62),
			lampe = C(236, 176, 104), lumiere = C(255, 208, 158), appliques = 2, -- une applique sur deux reste
			sortir = { AfficheRaton = true, Raquettes = true, Barometre = true, CarteMurale = true, RailHerbes = true, PorteAssiettes = true, PoissonMural = true },
		},
	}
	-- Chaque pièce se lit d'un coup d'œil : ce qui sert (tiroirs, cachettes, lampes), un ou deux grands meubles, et du vide autour. Dans les trois lieux.
	local BIBELOTS = {} -- ne reviennent nulle part : petits, contre les murs, sans rapport avec la pièce
	for _, nom in string.split("Valises HorlogeMurale Barometre Raquettes CarteMurale RailHerbes PorteAssiettes PoissonMural AfficheRaton BalaiSeau CaissePommes EtagereLessive EtagereBain PanierLinge TableRepasser BaquetLinge Desserte Pharmacie Gueridon Tabouret Etagere PorteManteau HachesCroisees Buches Velo Plante MeubleDrap", " ") do
		BIBELOTS[nom] = true
	end
	local SERVENT = { Armure = true, Lit = true, Baignoire = true, Canape = true, Cheminee = true, GrandeCheminee = true, Lustre = true, GrandLustre = true, Applique = true, LampePied = true, Table = true, Bureau = true, PlanTravail = true, CoffreFort = true, Chevet = true }
	local PLUSIEURS = { Bibliotheque = 2, Fauteuil = 2 } -- d'une même sorte, dans une pièce ; sinon, un seul
	local GRANDS = { manoir = 0, chateau = 0, backrooms = 0 } -- meubles en plus de ceux qui servent, par pièce
	local NU = { Lit = true, Baignoire = true, Commode = true } -- les Backrooms sont presque vierges : de quoi se cacher, de quoi fouiller, et rien d'autre
	function S.vider(maison, id)
		local d, eclaire, boites, tables, salles = maison.dossier, {}, {}, {}, {}
		for _, l in maison.lampes do
			eclaire[l.part] = true
		end
		for _, p in d:GetChildren() do
			if p.Name == "Boite" then
				table.insert(boites, p)
			elseif p.Name == "Garniture" and not eclaire[p] then
				local pied = false -- le pied d'une lampe de chevet reste sous son abat-jour
				for l in eclaire do
					local e = l.Position - p.Position
					pied = pied or l.Name == "Garniture" and math.abs(e.X) < 0.5 and math.abs(e.Z) < 0.5 and e.Y > 0 and e.Y < 2.5
				end
				if not pied then
					p:Destroy()
				end
			end
		end
		for _, c in d:GetChildren() do -- une armoire partie ailleurs laissait derrière elle ses portes et sa corniche
			if c.Name == "Deco" and c:IsA("BasePart") and math.abs(c.Size.Y - 0.6) < 0.1 and math.abs(math.max(c.Size.X, c.Size.Z) - 5.1) < 0.15 then
				local pleine = false
				for _, a in maison.armoires do
					pleine = pleine or a.Size.Y > 8 and ((a.Position - c.Position) * V(1, 0, 1)).Magnitude < 1.5 and math.abs(a.Position.Y - c.Position.Y) < 6
				end
				for _, q in not pleine and d:GetChildren() or {} do
					if (q.Name == "Deco" or q.Name == "Part") and q:IsA("BasePart") and ((q.Position - c.Position) * V(1, 0, 1)).Magnitude < 2.6 and math.abs(q.Position.Y - c.Position.Y + 4.5) < 5.3 then
						q:Destroy()
					end
				end
			end
		end
		local function enlever(m, pied) -- le meuble, et la boîte invisible qui arrêtait les joueurs
			for _, b in boites do
				local e = b.Position - pied
				if b.Parent and (e * V(1, 0, 1)).Magnitude < 0.3 and math.abs(e.Y - b.Size.Y / 2) < 0.6 then
					b:Destroy()
				end
			end
			m:Destroy()
		end
		local meubles, _, abattus = {}, ouvertes(maison.plan)
		local vaste = abattus > 6
		for _, m in d:GetChildren() do
			local pied = m:IsA("Model") and (m:GetAttribute("Repere") or m:GetPivot()).Position
			if pied and pied.Y > 0 and math.abs(pied.X) < 42.6 and math.abs(pied.Z) < 56.6 then
				local nom, t = m.Name:gsub("_" .. id .. "$", ""), m:GetExtentsSize()
				if id ~= "backrooms" and m.Name:sub(1, 9) ~= "ChaiseBois" then -- rien de travers
					local repere = m:GetAttribute("Repere") or m:GetPivot()
					local a = math.atan2(repere.LookVector.X, repere.LookVector.Z)
					local ecart = math.round(a / (math.pi / 2)) * math.pi / 2 - a
					if math.abs(ecart) > 0.02 and math.abs(repere.UpVector.Y) > 0.9 then
						local tour = CFrame.new(pied) * CFrame.Angles(0, ecart, 0) * CFrame.new(-pied)
						m:PivotTo(tour * m:GetPivot())
						if m:GetAttribute("Repere") then
							m:SetAttribute("Repere", tour * repere)
						end
						for _, b in boites do
							if ((b.Position - pied) * V(1, 0, 1)).Magnitude < 0.4 and math.abs(b.Position.Y - pied.Y - b.Size.Y / 2) < 0.6 then
								b.CFrame = tour * b.CFrame
							end
						end
					end
				end
				table.insert(meubles, { m = m, nom = nom, pied = pied, place = t.X * t.Z })
				if nom == "Table" then
					table.insert(tables, pied)
				end
			end
		end
		table.sort(meubles, function(a, b) return a.place > b.place end)
		for _, q in meubles do
			local salle = (q.pied.Y > 13 and "e" or "r") .. math.floor((q.pied.X + 42) / 28) .. math.floor((q.pied.Z + 56) / 28)
			local s = salles[salle] or { n = 0 }
			salles[salle] = s
			local reste = id ~= "backrooms" and (SERVENT[q.nom] or CLES[q.nom] or CONFIG.Voix[id].meubles[q.nom]) or id == "backrooms" and NU[q.nom] -- ceux qu'on entend donnent leur bruit à la pièce
			for _, p in q.m:GetDescendants() do
				reste = reste or eclaire[p] or p:IsA("ProximityPrompt")
			end
			if q.nom == "ChaiseBois" and id ~= "backrooms" then -- une chaise va avec sa table
				for _, t in tables do
					reste = reste or (t - q.pied).Magnitude < 7
				end
			elseif not reste and id ~= "backrooms" and not BIBELOTS[q.nom] and (s[q.nom] or 0) < (PLUSIEURS[q.nom] or 1) and (s.n < GRANDS[id] or q.nom == "Commode") then
				reste = true
				s[q.nom], s.n = (s[q.nom] or 0) + 1, s.n + 1
			end
			if vaste and reste and math.abs(q.pied.X) < 34 and math.abs(q.pied.Z) < 48 and q.nom ~= "ChaiseBois" then -- sans murs, un meuble de chambre au milieu n'a plus de sens
				reste = q.nom:find("Lustre") ~= nil
				for _, p in q.m:GetDescendants() do
					reste = reste or eclaire[p] or p:IsA("ProximityPrompt")
				end
			end
			if not reste or id == "chateau" and q.nom == "TableBasse" then -- la table d'autel : l'orgue a pris sa place
				enlever(q.m, q.pied)
			end
		end
		ranger(maison)
	end
	local BOISERIES = { Lambris = true, Plinthe = true, Moulure = true, Cadre = true, Poutre = true, Poteau = true, Pilier = true, Joue = true }
	local function assagir(c) -- une couleur vive rentre dans le rang, sans changer de famille
		local h, s, v = c:ToHSV()
		if s < 0.25 then
			return Color3.fromHSV(0.09, math.max(s, 0.12), math.min(v, 0.54))
		elseif h > 0.17 and h < 0.9 then -- verts, bleus, violets
			return Color3.fromHSV(h, s * 0.45, v * 0.62)
		elseif h < 0.035 or h >= 0.9 then -- rouges
			return Color3.fromHSV(h, s * 0.9, math.min(v, 0.44))
		end
		return Color3.fromHSV(h, math.min(s * 0.72, 0.5), v > 0.5 and v * 0.62 or v * 0.8)
	end
	function S.epurer(maison, id) -- après la patine, avant les voix
		local t, d = TRI[id], maison.dossier
		if not t then
			return
		end
		local eclaire, compte = {}, {}
		for _, l in maison.lampes do
			eclaire[l.part] = true
			if l.part.Position.Y > 0 then
				l.teinte = t.lampe
				l.lumiere.Color = t.lumiere
				l.part.Color = t.lampe
			end
		end
		local function unSur(nom, n)
			compte[nom] = (compte[nom] or 0) + 1
			return compte[nom] % n == 0
		end
		for _, m in d:GetChildren() do
			if m:IsA("Model") and (t.sortir[m.Name:gsub("_" .. id .. "$", "")] or m.Name == "Applique_" .. id and unSur("a", t.appliques)) then
				m:Destroy()
			end
		end
		for n, p in d:GetDescendants() do
			if n % 3000 == 0 then
				task.wait()
			end
			if p.Parent == nil or p:GetAttribute("Fini") or p:IsA("Texture") and p.Parent:GetAttribute("Fini") then
				continue
			elseif p:IsA("Texture") then
				if p.Name == "coulure" or p.Name == "usure" then
					p:Destroy()
				elseif p.Parent.Name == "PapierPeint" and p.Name == "relief" then
					p.Color3, p.Transparency = t.papier, 0.35
				elseif p.Parent.Name == "Sol" and p.Name ~= "bords" and p.Parent.Position.Y > 0 then
					p.Color3 = t.sol
				end
				continue
			elseif not p:IsA("BasePart") or p.Material == M.Neon or eclaire[p] then
				continue
			end
			local q, nom = p.Position, p.Name
			if math.abs(q.X) > 42.6 or math.abs(q.Z) > 56.6 or q.Y < 0.4 or q.Y > 25.6 then
				continue
			elseif nom == "Garniture" then
				p:Destroy() -- les bibelots posés sur les meubles
			elseif nom == "PapierPeint" and p.Material ~= M.WoodPlanks then
				p.Color = t.mur
			elseif nom == "PapierPeint" or nom == "Mur" or nom == "Salon" and p.Material == M.WoodPlanks then
				p.Color = t.rondin[2]
			elseif nom == "Habillage" and p.Material == M.Wood then
				p.Color = t.rondin[1]
			elseif p.Material == M.Carpet or nom == "Meuble" and p.Size.Y < 0.3 and q.Y < 16 and p.Size.X * p.Size.Z > 12 then
				local h, s, v = p.Color:ToHSV() -- les tapis restent rouges, un ton plus bas ; les pelages ne bougent pas
				p.Color = p.Material == M.Carpet and nom == "Meuble" and Color3.fromHSV(h, s, v * 0.8) or p.Color
			elseif BOISERIES[nom] and p.Material ~= M.CeramicTiles then
				p.Color = t.bois
			elseif nom == "Plafond" or nom == "PlafondEtage" then
				p.Color = t.plafond
			elseif nom == "Sol" then
				p.Color = t.sol
			elseif nom ~= "Porte" and nom ~= "Relief" and nom ~= "Tapis" and nom ~= "Vitre" and p.Material ~= M.Glass then
				p.Color = assagir(p.Color)
			end
		end
		ranger(maison)
	end
	-- Le décor sculpté (modeles/meubles) : au manoir, il prend la place des cubes dans les mêmes boîtes. Collisions, cachettes, feux et lampes ne changent pas.
	local PIECES3D = {} -- [nom] = { maillage, sa place depuis le pied du meuble }
	local PROPS = {} -- les objets du hub, du château et des Backrooms (modeles/props)
	local propsPrets, enAttente = CONFIG.Props3D == 0 and CONFIG.Decor3D == 0, {}
	local function lire(id, vers, quoi) -- un lot envoyé sur Roblox, remis à l'échelle et dans le bon sens
		if id == 0 then
			return
		end
		local ok, modele
		for essai = 1, 3 do
			ok, modele = pcall(function()
				return game:GetService("InsertService"):LoadAsset(id)
			end)
			if ok then
				break
			end
			task.wait(essai)
		end
		local l = {}
		for _, p in ok and modele:GetDescendants() or {} do
			if p:IsA("MeshPart") then
				CONFIG.aplatir(p)
				l[p.Name] = p
			end
		end
		if not (l.RepO and l.RepX and l.RepY) then
			warn(quoi .. " sculptés absents, les cubes restent" .. (ok and "" or " (" .. tostring(modele) .. ")"))
			return
		end
		local origine = l.RepO.Position -- trois repères : l'échelle et le sens, quoi que l'import en ait fait
		local x, y = l.RepX.Position - origine, l.RepY.Position - origine
		local k, base = 1 / x.Magnitude, CFrame.fromMatrix(origine, x.Unit, y.Unit)
		for nom, p in l do
			if nom:sub(1, 3) ~= "Rep" then
				local cf = base:ToObjectSpace(p.CFrame)
				p.Name, p.Size, p.Anchored = "Sculpte", p.Size * k, true
				p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
				vers[nom] = { p, cf.Rotation + cf.Position * k }
			end
		end
	end
	-- L'allure d'une cachette aux Backrooms : une armoire à l'hôtel, un placard aux bureaux, un rideau de douche aux piscines ; un casier de temps en temps, jamais en rang.
	function S.cachette(plan, q)
		local k = math.floor(math.abs(q.X) * 3 + math.abs(q.Z) * 7) % 8
		if plan == "hotel" then
			return "armoire"
		elseif plan == "bassins" and q.Y > 0 then
			return k == 0 and "casier" or "rideau_bain"
		end
		return k == 0 and "casier" or "placard"
	end
	function S.sculpte(nom)
		return PROPS[nom]
	end
	local ETIRES = { enduit = true, lambris = true, linteau = true, poutre = true, sol = true, tapis = true, arc = true, balustrade = true, balustrade_bois = true, papier_bleu = true, papier_bleu_linteau = true, enduit_creme = true, enduit_creme_linteau = true, lambris_sombre = true, lambris_creme = true, tapis_rosace = true, mur_gris = true, mur_blond = true, mur_damas = true } -- CONFIG.agrandir les allonge avec le mur
	-- Le manoir a trois visages, un par architecture : les mêmes places, d'autres matières (lot « manoir », outils/meubles/manoir.py).
	local TENUES = {
		sejour = { enduit = "papier_bleu", linteau = "papier_bleu_linteau", lambris = "lambris_sombre", canape = "canape_vert", applique_bois = "applique_abat" },
		bibliotheque = { enduit = "papier_bleu", linteau = "papier_bleu_linteau", lambris = "lambris_creme", tapis = "tapis_rosace", applique_bois = "applique_abat" },
		reception = { enduit = "enduit_creme", linteau = "enduit_creme_linteau", canape = "canape_vert" },
	}
	for nom, q in { nef = { "gris", "arcature_grise", "pilier_gris", "sol_damier", "chemin_royal", "croisee_grise" }, cloitre = { "blond", "arcature_blonde", "pilier_blond", "sol_dalles", "chemin_nuit", "croisee_blonde" }, colonnes = { "damas", "lambris_gothique", "pilier_noir", "sol_noir", "chemin_royal" } } do -- le château, de même (outils/meubles/chateau.py)
		TENUES[nom] = { enduit = "mur_" .. q[1], linteau = "mur_" .. q[1] .. "_linteau", lambris = q[2], poteau = q[3], sol = q[4], chemin = q[5], croisee = q[6] }
	end
	local tenue = {}
	local function habit(nom) -- la version de ce manoir, si elle existe
		return PROPS[tenue[nom] or ""] and tenue[nom] or nom
	end
	local DESSUS = { -- le plat des meubles, relevé sur les modèles
		commode = { V(0, 3.42, 0) }, bureau = { V(-1.6, 3.33, 0.3), V(1.6, 3.33, 0.3) }, table = { V(-2.2, 3, 0.6), V(2.2, 3, -0.6) }, table_reunion = { V(0, 3.31, 2.5), V(0.4, 3.31, -2.5) },
		plan_travail = { V(-1.4, 3.24, 0.2) }, lit = { V(0.8, 2.98, 1.5) }, canape = { V(0, 2.28, 0.5) }, siege = { V(0, 2.5, 0.2) }, sarcophage = { V(1, 3.4, 1.5), V(1, 3.4, -1.5) },
	}
	local function poserPiece(nom, cf, echelle, parent) -- cf : le pied de l'objet, son avant vers +Z
		nom = habit(nom)
		local q = PIECES3D[nom] or PROPS[nom]
		if not q then
			return
		end
		local p, e = q[1]:Clone(), echelle or V(1, 1, 1)
		local locale = q[2]:VectorToObjectSpace(e) -- l'échelle, dans les axes de la pièce importée
		p.Size *= V(math.abs(locale.X), math.abs(locale.Y), math.abs(locale.Z))
		p.CFrame = cf * (q[2].Rotation + q[2].Position * e)
		p:SetAttribute("Pan", ETIRES[nom])
		for _, d in DESSUS[nom] or {} do -- où l'on peut poser un objet (P.semer)
			local a = Instance.new("Attachment")
			a.Name, a.Position, a.Parent = "Dessus", p.CFrame:PointToObjectSpace(cf * (d * e)), p
		end
		p.Parent = parent
		return p
	end
	S.poser = poserPiece -- pour les façades (Partie.luau, LIEUX.parvis)
	local BOUGIES = {} -- la mèche de chaque bougie du lustre, relevée sur le modèle
	for _, q in string.split("-2.58,1.66,2.61 2.53,1.67,-2.57 2.56,1.72,2.55 -0.9,1.72,3.46 3.52,1.81,-0.93 -2.59,1.88,-2.56 0.95,1.93,3.5 -0.95,1.98,-3.53 -3.55,2.11,0.98 3.52,2.15,0.99 0.97,2.16,-3.56 -3.5,2.16,-0.95 -1.02,3.64,-1.83 -2.08,3.84,0 1.06,3.86,-1.86 2.1,4.09,-0.01 -1.13,4.1,1.83 1.03,4.11,1.77", " ") do
		local c = string.split(q, ",")
		table.insert(BOUGIES, V(tonumber(c[1]), tonumber(c[2]), tonumber(c[3])))
	end
	local function allumer(nom, cf, e, parent) -- ce qui brille sur l'objet : les flammes du lustre, le seul phare du pickup
		local points = nom == "hub_lustre" and BOUGIES or nom == "hub_pickup" and { V(2.1, 2.9, 7.6) } or {}
		for _, c in points do
			local f = Instance.new("Part")
			f.Name, f.Size, f.CFrame = "Flamme", nom == "hub_pickup" and V(0.7, 0.7, 0.16) or V(0.16, 0.42, 0.16), cf * CFrame.new(c * e + V(0, nom == "hub_pickup" and 0 or 0.2, 0))
			f.Color, f.Material = C(255, 190, 104), M.Neon
			f.Anchored, f.CanCollide, f.CanQuery, f.CanTouch, f.CastShadow = true, false, false, false, false
			f.Parent = parent
		end
	end
	local RESTENT = { Ampoule = true, Feu = true, Braise = true, PhareDuPickup = true }
	-- Des cubes laissent la place à un objet sculpté. g : { nom, pied, échelle, pièces }. Sans échelle, l'objet prend la hauteur du meuble et s'adosse au même endroit.
	local function remplacer(g, parent)
		local nom, cf, e = habit(g[1]), g[2], g[3]
		local q = PIECES3D[nom] or PROPS[nom]
		if not q or not g[4][1] or not g[4][1].Parent then
			return
		end
		local bas, haut, ancre = V(1, 1, 1) * 1e4, V(1, 1, 1) * -1e4, g[4][1]:GetAttribute("Ancre")
		for _, racine in g[4] do
			local toutes = racine:GetDescendants()
			table.insert(toutes, racine)
			for _, p in toutes do
				if p:IsA("BasePart") then
					if not e then
						local ici, s = cf:ToObjectSpace(p.CFrame), p.Size / 2
						local d = V(
							math.abs(ici.RightVector.X) * s.X + math.abs(ici.UpVector.X) * s.Y + math.abs(ici.LookVector.X) * s.Z,
							math.abs(ici.RightVector.Y) * s.X + math.abs(ici.UpVector.Y) * s.Y + math.abs(ici.LookVector.Y) * s.Z,
							math.abs(ici.RightVector.Z) * s.X + math.abs(ici.UpVector.Z) * s.Y + math.abs(ici.LookVector.Z) * s.Z
						)
						bas, haut = bas:Min(ici.Position - d), haut:Max(ici.Position + d)
					end
					local garde = RESTENT[p.Name]
					for _, x in p:GetChildren() do
						if x:IsA("Texture") or x:IsA("SpecialMesh") and not garde then
							x:Destroy()
						elseif x:IsA("Light") or x:IsA("ProximityPrompt") or x:IsA("Sound") then
							garde = true
						end
					end
					if not garde and not p.CanCollide then
						p:Destroy()
					elseif not RESTENT[p.Name] or p.Name == "Ampoule" then -- la collision, la lumière ou l'invite restent, sans se voir
						p.Transparency, p.CastShadow = 1, false
					end
				end
			end
		end
		if not e then
			local t = q[1].Size
			local locale = q[2]:VectorToWorldSpace(t)
			local h = math.abs(locale.Y)
			local k = (haut.Y - bas.Y) / h
			e = V(k, k, k)
			cf *= CFrame.new((bas.X + haut.X) / 2, bas.Y, math.max(bas.Z + math.abs(locale.Z) * k / 2, 0))
		end
		local modele = g[4][1]:IsA("Model") and g[4][1].Parent and g[4][1] or parent
		local neuf = poserPiece(nom, cf, e, modele)
		neuf.CastShadow = neuf.Size.Magnitude > 4
		neuf:SetAttribute("Ancre", ancre)
		for _, ailleurs in g[5] or {} do -- le même objet, répété (les travées d'une balustrade)
			poserPiece(nom, ailleurs, e, modele).CastShadow = true
		end
		if g[6] then -- la lampe que l'objet tient : elle reste allumée, à sa nouvelle place { où, taille }
			local trouvee = false
			for _, p in modele:GetDescendants() do
				if p:IsA("BasePart") and p ~= neuf and (p.Name == "Ampoule" or p:FindFirstChildWhichIsA("Light")) then
					p.Transparency, p.Size, p.CFrame = 0, g[6][2] or V(0.32, 0.5, 0.32), cf * CFrame.new(nom == "applique_abat" and V(0, 0.75, 1.02) or g[6][1]) -- sous l'abat-jour
					trouvee = true
				end
			end
			if not trouvee and nom == "poste_ordi" then -- l'écran, resté allumé
				local p = Instance.new("Part")
				p.Name, p.Size, p.CFrame, p.Color, p.Material = "Ecran", g[6][2], cf * CFrame.new(g[6][1]), C(46, 66, 112), M.Neon
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = true, false, false, false, false, modele
			end
		end
		if nom == "hub_cheminee" then -- les braises suivent le nouveau foyer
			for _, p in modele:GetDescendants() do
				if p.Name == "Feu" and p:IsA("BasePart") then
					p.CFrame = cf * CFrame.new(0, 1.5, 0.9)
				end
			end
		end
		allumer(nom, cf, e, modele)
	end
	function S.habillerHall(groupes, d, o) -- le lot arrive quelques secondes après le hall
		local function faire()
			for _, g in groupes do
				if g.toile then
					S.toile(g.cf, g.toile, g.l, o, d, 1)
				else
					remplacer(g, d)
				end
			end
		end
		if propsPrets then
			faire()
		else
			table.insert(enAttente, faire)
		end
	end
	local function rhabiller(p, nom, d) -- une armoire où l'on se cache : sa boîte et son invite restent ; corniche, portes et poignées de l'ancienne s'en vont
		p.Transparency, p.CastShadow = 1, false
		for _, q in p:GetChildren() do
			if q:IsA("Texture") then
				q:Destroy()
			end
		end
		local sens = -1 -- le côté où étaient les portes : une pièce retournée ne tourne pas toujours l'armoire avec elle
		for _, q in d:GetChildren() do
			if (q.Name == "Deco" or q.Name == "Part") and q:IsA("BasePart") and math.abs(q.Position.Y - p.Position.Y) < 5.3 and ((q.Position - p.Position) * V(1, 0, 1)).Magnitude < 2.4 then
				local ici = p.CFrame:PointToObjectSpace(q.Position)
				if q.Size.Y > 7 and math.abs(ici.X) > 1.2 then
					sens = math.sign(ici.X)
				end
				q:Destroy()
			end
		end
		local x = p.Position.X
		if math.abs(x) < 42 and math.abs(p.Position.Z) < 56 and math.abs(p.CFrame.RightVector.X) > 0.9 then -- dans la maison, toujours vers le milieu de la pièce
			sens = math.sign((math.round(x / 28) * 28 - x) * p.CFrame.RightVector.X)
		end
		poserPiece(nom, p.CFrame * CFrame.new(0, -4.7, 0) * CFrame.Angles(0, sens * math.pi / 2, 0), nil, d).CastShadow = true
	end
	local LIEU3D = { -- lieu -> meuble en cubes -> { objet, échelle, décalage du pied, lampe }. « tous » : les mêmes partout
		tous = {
			PlanTravail = { "plan_travail" }, ChaiseBois = { "chaise_bois" }, Table = { "table" }, Ilot = { "ilot" }, Bureau = { "bureau" }, Lavabo = { "lavabo" }, CoffreFort = { "coffre_fort" }, PoeleBois = { "poele" },
			Buffet = { "buffet" }, Malle = { "hub_malle" }, Globe = { "hub_globe" },
		},
		manoir = {
			Lustre = { "hub_lustre", V(0.64, 0.5, 0.64), V(0, -3.5, 0) }, Horloge = { "hub_horloge" }, GrandLustre = { "hub_lustre", V(1, 1, 1), V(0, -7.1, 0) }, Chevet = { "chevet" }, PosteOrdi = { "poste_ordi", nil, nil, { V(-0.5, 4.55, 0.68), V(2.1, 1.55, 0.05) } },
			Applique = { "applique_bois", nil, nil, { V(0, 0, 0.8), V(0.34, 0.5, 0.34) } }, Gueridon = { "gueridon", nil, nil, { V(0, 2.45, 0), V(0.34, 0.5, 0.34) } },
		},
		chateau = {
			Lustre = { "hub_lustre", V(0.64, 0.5, 0.64), V(0, -3.5, 0) }, GrandLustre = { "hub_lustre", V(1, 1, 1), V(0, -7.1, 0) }, GrandeCheminee = { "chateau_orgue", V(1.5, 0.93, 0.62), V(0, 0, 1.66) }, Cheminee = { "cheminee" }, Commode = { "hub_malle", V(0.69, 1.32, 0.94) },
			Bibliotheque = { "ossuaire" }, Fauteuil = { "siege" }, Lit = { "lit_baldaquin" }, Canape = { "gisant" }, Chevet = { "chevet_pierre" },
			Applique = { "torche", nil, nil, { V(0, 0.62, 0.7), V(0.4, 0.75, 0.4) } }, Gueridon = { "colonnette", nil, nil, { V(0, 3.88, -0.4), V(0.2, 0.42, 0.2) } }, LampePied = { "candelabre", nil, nil, { V(0, 6.55, 0), V(0.2, 0.42, 0.2) } },
		},
		backrooms = {
			MachineLaver = { "backrooms_photocopieur", V(1, 1, 0.8), V(0, 0, 0.2) }, Commode = { "classeur" }, Lit = { "table_reunion" }, ChauffeEau = { "fontaine" }, Fauteuil = { "fauteuil" }, Canape = { "canape" },
			PosteOrdi = { "poste_ordi", nil, nil, { V(-0.5, 4.55, 0.68), V(2.1, 1.55, 0.05) } },
		},
	}
	---------------------------------------------------------------- Dehors et sous terre : un thème par lieu. La cour et la cave étaient les mêmes partout
	-- { objet, x, z, angle, échelle, collision (largeur, hauteur, profondeur) } ; la hauteur du sol est ajoutée.
	local COUR = {
		manoir = { -- la lisière : une clairière au milieu des sapins, le bois coupé, une seule lumière
			{ "tas_buches", -44, -92, 84, 1, V(6.4, 3.8, 5) }, { "tas_buches", -45, -99, 95, 0.9, V(6, 3.6, 4.6) }, { "arbre_mort", 46, -92, 0, 1, V(1.8, 12, 1.8) }, { "arbre_mort", -56, -74, 130, 0.8, V(1.5, 10, 1.5) },
			{ "reverbere", -12.5, -86.5, 180, 1.05, V(1, 9, 1) }, { "reverbere", 36, -105, 200, 1.05, V(1, 9, 1) },
			{ "sapin", 40, -104, 0, 0.8, V(1.4, 10, 1.4) }, { "sapin", 53, -101, 70, 1, V(1.4, 10, 1.4) }, { "sapin", 57, -83, 200, 0.75, V(1.4, 10, 1.4) }, { "sapin", -55, -106, 30, 1.05, V(1.4, 10, 1.4) }, { "sapin", -58, -88, 90, 0.85, V(1.4, 10, 1.4) },
			{ "reverbere", -19, 68, 0, 1.1, V(1, 9, 1) }, { "reverbere", 19, 68, 0, 1.1, V(1, 9, 1) },
		},
		chateau = { -- le cimetière : on y entre par une arche tombée, entre deux pleureuses
			{ "arche_ruine", 0, -85.8, 0, 1, nil }, { "pleureuse", -36, -91, 62, 1.15, V(3.8, 8, 3.8) }, { "pleureuse", 37, -91, -62, 1.15, V(3.8, 8, 3.8) }, { "arbre_mort", 58, -88, 40, 1.1, V(1.8, 12, 1.8) }, { "arbre_mort", -57, -104, 200, 1.2, V(1.8, 12, 1.8) }, { "arbre_mort", 34, -108, 300, 0.8, V(1.4, 10, 1.4) },
			{ "sarcophage", -50, -80, 78, 1, V(8, 3.4, 4.6) }, { "sarcophage", 50, -79, 96, 1, V(8, 3.4, 4.6) }, { "pleureuse", 20.5, 68, 0, 1, V(3.4, 8, 3.4) }, { "pleureuse", -20.5, 68, 0, 1, V(3.4, 8, 3.4) },
		},
		backrooms = { -- le parking : des piliers, un plafond trop bas, pas une voiture
			{ "pilier_parking", -37, -90, 0, 1, V(3.2, 14, 3.2) }, { "pilier_parking", 37, -90, 180, 1, V(3.2, 14, 3.2) }, { "pilier_parking", -37, -112, 0, 1, V(3.2, 14, 3.2) }, { "pilier_parking", 37, -112, 180, 1, V(3.2, 14, 3.2) }, { "pilier_parking", -14, -87, 0, 1, V(3.2, 14, 3.2) }, { "pilier_parking", 14, -87, 0, 1, V(3.2, 14, 3.2) },
		},
	}
	local CAVES = {
		manoir = { mur = { C(104, 82, 66), M.Cobblestone }, sol = { C(66, 50, 40), M.Pebble }, objets = { -- la cave à vin
			{ "casier_vin", -17.6, -4.7, 0, 1, V(6.4, 7, 1.8) }, { "casier_vin", 27.6, -4.7, 0, 1, V(6.4, 7, 1.8) }, { "casier_vin", 9.4, 20.7, 180, 1, V(6.4, 7, 1.8) }, { "tonneau", 23, 19.6, 80, 1, V(2.8, 3.6, 2.8) }, { "tonneau", 29, 19.4, 40, 1, V(2.8, 3.6, 2.8) },
			{ "tonneau", -21.6, -3, 20, 1.05, nil }, { "tonneau", 0.8, 18.8, 70, 1.05, nil }, { "tonneau", -2.8, 19.6, 0, 1, nil }, { "tonneau", 1, 14.8, 140, 0.95, V(2.8, 3.6, 2.8) }, { "tonneau", 20, -26.4, 30, 1, V(2.8, 3.6, 2.8) }, { "tonneau", 20.4, -22.8, 200, 0.9, V(2.6, 3.4, 2.6) }, { "tas_buches", -11, 19, 0, 0.8, V(5.2, 3, 4) },
		} },
		chateau = { mur = { C(74, 74, 84), M.Slate }, sol = { C(56, 55, 62), M.Cobblestone }, vide = true, objets = { -- la crypte
			{ "sarcophage", -18.5, 15.5, 4, 1, V(4.6, 3.4, 8) }, { "sarcophage", -10, 15.5, -5, 1, V(4.6, 3.4, 8) }, { "sarcophage", -1.6, 15.8, 3, 1, V(4.6, 3.4, 8) }, { "ossuaire", -17.6, -4.6, 0, 0.95, V(6.4, 8, 1.8) }, { "ossuaire", 8.4, -4.6, 0, 0.95, V(6.4, 8, 1.8) }, { "ossuaire", 27.6, -4.6, 0, 0.95, V(6.4, 8, 1.8) }, { "ossuaire", 9.4, 20.8, 180, 0.95, V(6.4, 8, 1.8) }, { "ossuaire", 27, 20.8, 180, 0.95, V(6.4, 8, 1.8) }, { "sarcophage", 18.2, 13, 90, 1, V(4.6, 3.4, 8) },
			{ "tombe_croix", 20, -26.4, -40, 0.9, V(2.4, 4.4, 1.4) }, { "pleureuse", 29.6, 10.4, -90, 0.95, V(3.4, 7, 3.4) },
		}, bougies = { V(-14.2, 0, 19), V(-5.8, 0, 19), V(-22, 0, 1), V(12.6, 0, -4.4), V(18, 0, -26.6), V(-3.2, 0, -48), V(3.2, 0, -34) } },
		backrooms = { mur = { C(118, 130, 126), M.CeramicTiles }, sol = { C(84, 98, 96), M.CeramicTiles }, vide = true, eau = true, objets = { -- les bassins
			{ "arche_carreau", -10, 10, 0, 1, nil }, { "arche_carreau", 0, -46, 0, 0.66, nil }, { "arche_carreau", 0, -34, 0, 0.66, nil }, { "arche_carreau", 0, -14, 0, 0.66, nil }, 
		} },
		-- Les Backrooms ont un sous-sol par version ; sans entrée à leur nom, les bassins ci-dessus.
		dedale = { mur = { C(146, 141, 114), M.Concrete }, sol = { C(56, 58, 52), M.CeramicTiles }, plafond = { C(24, 25, 22), M.Metal }, vide = true, objets = { -- les archives : des classeurs en rang, rien d'autre
			{ "classeur", -19, 11.4, 180, 1, V(3.6, 3.4, 2) }, { "classeur", -15.2, 11.4, 180, 1, V(3.6, 3.4, 2) }, { "classeur", -11.4, 11.4, 180, 1, V(3.6, 3.4, 2) }, { "classeur", -19, 13.6, 0, 1, V(3.6, 3.4, 2) }, { "classeur", -15.2, 13.6, 0, 1, V(3.6, 3.4, 2) }, { "classeur", -11.4, 13.6, 0, 1, V(3.6, 3.4, 2) },
			{ "classeur", 13, 11.4, 180, 1, V(3.6, 3.4, 2) }, { "classeur", 16.8, 11.4, 180, 1, V(3.6, 3.4, 2) }, { "classeur", 20.6, 11.4, 180, 1, V(3.6, 3.4, 2) }, { "classeur", 13, 13.6, 0, 1, V(3.6, 3.4, 2) }, { "classeur", 16.8, 13.6, 0, 1, V(3.6, 3.4, 2) }, { "classeur", 20.6, 13.6, 0, 1, V(3.6, 3.4, 2) },
		} },
		hotel = { mur = { C(116, 100, 78), M.Plaster }, sol = { C(62, 20, 23), M.Carpet }, plafond = { C(92, 84, 70), M.Plaster }, vide = true, objets = { -- la consigne : des bagages que personne n'est venu reprendre, et de quoi attendre
			{ "hub_malle", -18, 19.6, 180, 1, V(5.4, 2.4, 2.4) }, { "hub_malle", -11.6, 19.6, 180, 1, V(5.4, 2.4, 2.4) }, { "hub_malle", -5.2, 19.6, 180, 1, V(5.4, 2.4, 2.4) }, { "hub_malle", -21, 13, 90, 1, V(2.4, 2.4, 5.4) },
			{ "canape", 18, 19.4, 180, 1, V(9.6, 4, 3.6) }, { "canape", 18, 7, 0, 1, V(9.6, 4, 3.6) }, { "fontaine", 29.6, 14, -90, 1, V(2, 6.8, 1.8) },
		} },
	}
	local JOUETS = { Nain = true, Citrouille = true, Epouvantail = true, Chou = true, Dechet = true, Poubelle = true, FilALinge = true, Drap = true, Corde = true, Flaque = true, Potager = true, Boule = true, Cone = true, ArbreMort = true, Pneu = true }
	local ranges = {} -- ce qu'on a retiré du décor de la rue : rendu à la partie suivante
	function S.dehors(maison, id, o)
		local d = maison.dossier
		for _, q in ranges do
			if q[1].Parent == nil then
				q[1].Parent = q[2]
			end
		end
		table.clear(ranges)
		local function boite(taille, place, couleur, matiere, nom) -- un décor qu'on ne touche pas
			local p = o.bloc(d, taille, place, couleur, matiere, nom or "Dehors")
			p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
			return p
		end
		local function lampe(part, portee, force, teinte)
			table.insert(maison.lampes, { part = part, lumiere = o.lumiere(part, portee, force, teinte), teinte = teinte })
		end
		local function poser(liste, sol)
			for _, q in liste do
				local cf = CFrame.new(q[2], sol, q[3]) * CFrame.Angles(0, math.rad(q[4]), 0)
				local p = poserPiece(q[1], cf, V(q[5], q[5], q[5]), d)
				if p then
					p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, true
					if q[6] then
						local c = o.bloc(d, q[6], Vector3.zero, C(90, 90, 90), M.Concrete, "Dehors")
						c.CFrame, c.Transparency, c.CastShadow = cf * CFrame.new(0, q[6].Y / 2, 0), 1, false
					end
					if q[1] == "reverbere" then
						local ampoule = boite(V(0.5, 0.7, 0.5), (cf * CFrame.new(0, 8.2 * q[5], 1.7 * q[5])).Position, C(255, 206, 140), M.Neon)
						lampe(ampoule, 34, 1.5, C(255, 190, 120))
					end
				end
			end
		end
		-- Les jouets de jardin s'en vont ; ils faisaient dessin animé à côté du reste.
		for _, q in d:GetChildren() do
			local p = q:IsA("BasePart") and q.Position
			if p and JOUETS[q.Name] and (p.Z < -57 or p.Z > 57 or math.abs(p.X) > 44) then
				q:Destroy()
			end
		end
		local decor = workspace:FindFirstChild("Decor")
		for n, q in decor and decor:GetChildren() or {} do
			local arbre = q:IsA("Model") and (q.Name:sub(1, 9) == "ArbreMort" and "arbre_mort" or q.Name == "Sapin" and "sapin")
			if arbre and PROPS[arbre] and q.Parent then -- le même arbre, au même endroit, mais sculpté
				local p, e = q:GetPivot().Position, 0.8 + (n % 4) * 0.13
				table.insert(ranges, { q, decor })
				q.Parent = nil
				if id ~= "backrooms" then
					local neuf = poserPiece(arbre, CFrame.new(p.X, 0, p.Z) * CFrame.Angles(0, n, 0), V(e, e, e), d)
					neuf.Anchored, neuf.CanCollide, neuf.CanQuery, neuf.CanTouch = true, false, false, false
					local tronc = o.bloc(d, V(1.5, 10, 1.5), V(p.X, 5, p.Z), C(90, 90, 90), M.Wood, "Dehors")
					tronc.Transparency, tronc.CastShadow = 1, false
				end
			elseif JOUETS[q.Name] and not arbre then
				table.insert(ranges, { q, decor })
				q.Parent = nil
			end
		end
		-- La façade : du bois et de l'ardoise fatigués, au lieu de couleurs de jouet.
		for _, p in id == "manoir" and d:GetChildren() or {} do
			local q = p:IsA("BasePart") and p.Position
			if q and p.Material ~= M.Neon and p.Material ~= M.Glass and q.Y > 0 and (math.abs(q.X) > 42.4 or math.abs(q.Z) > 56.4 or q.Y > 26) then
				local t, sat, val = p.Color:ToHSV()
				if t > 0.6 and t < 0.86 and sat > 0.2 then
					p.Color, p.Material = Color3.fromHSV(0.62, 0.12, val * 0.7 + 0.06), M.Slate -- les toits violets
				elseif sat > 0.3 and (t < 0.12 or t > 0.94) then
					p.Color = Color3.fromHSV(0.06, sat * 0.5, val * 0.72)
				elseif sat < 0.16 and val > 0.6 then
					p.Color, p.Material = Color3.fromHSV(0.1, 0.12, val * 0.58), M.WoodPlanks -- le blanc des poteaux, écaillé
				end
			end
		end
		poser(COUR[id], id == "backrooms" and 0.14 or 0)
		if id == "manoir" then -- la forêt, derrière la palissade : elle ferme l'horizon. Rien devant la route
			local alea = Random.new(7)
			for k = 0, 27 do
				local x = -66 + k * 4.9 + alea:NextNumber(-1.6, 1.6)
				local z = -117 - k % 3 * 6 - alea:NextNumber(0, 3)
				if math.abs(x) > 13 then
					local e = alea:NextNumber(0.85, 1.45)
					local p = poserPiece("sapin", CFrame.new(x, -0.4, z) * CFrame.Angles(0, alea:NextNumber(0, 6), 0), V(e, e, e), d)
					if p then
						p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
					end
				end
			end
		elseif id == "chateau" then
			for _, s in { -1, 1 } do
				local dalle = o.bloc(d, V(50, 0.3, 30), V(s * 37, 0, -96), C(66, 66, 72), M.Cobblestone, "Dehors")
				dalle.CastShadow = false
			end
			local alea = Random.new(3)
			for _, s in { -1, 1 } do -- les tombes, en rangs qui ont bougé
				for r = 0, 1 do
					for k = 0, 2 do
						local cf = CFrame.new(s * (40 + k * 8.4) + alea:NextNumber(-1, 1), 0.1, -97 - r * 10) * CFrame.Angles(math.rad(alea:NextNumber(-4, 4)), math.rad(alea:NextNumber(-12, 12)), math.rad(alea:NextNumber(-5, 5)))
						local nom = (k + r) % 2 == 0 and "tombe_dalle" or "tombe_croix"
						local p = poserPiece(nom, cf, V(1, 1, 1), d)
						if p then
							p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
							local c = o.bloc(d, V(2.6, 4, 1.2), Vector3.zero, C(90, 90, 90), M.Concrete, "Dehors")
							c.CFrame, c.Transparency, c.CastShadow = cf * CFrame.new(0, 2, 0), 1, false
						end
					end
				end
				for _, x in { -4.4, 4.4 } do -- les deux pieds de l'arche
					local c = o.bloc(d, V(2.2, 7, 2), V(x * 1.18, 3.5, -85.8), C(90, 90, 90), M.Concrete, "Dehors")
					c.Transparency, c.CastShadow = 1, false
				end
				local feu = boite(V(0.3, 0.5, 0.3), V(s * 9, 6, -84.8), C(255, 150, 70), M.Neon)
				poserPiece("candelabre", CFrame.new(s * 9, 0, -84.8), V(1, 1, 1), d)
				feu.Transparency = 1
				lampe(feu, 30, 1.6, C(255, 150, 80))
			end
		else
			local BETON, JAUNE = C(126, 122, 112), C(196, 154, 40)
			local dalle = o.bloc(d, V(132, 0.4, 45), V(0, -0.06, -106.5), C(74, 73, 70), M.Concrete, "Dehors")
			dalle.CastShadow = false
			o.bloc(d, V(132, 1.2, 45), V(0, 14.4, -106.5), BETON, M.Concrete, "Dehors").CastShadow = false
			for _, s in { -1, 1 } do
				o.bloc(d, V(1, 14, 45), V(s * 66, 7, -106.5), BETON, M.Concrete, "Dehors").CastShadow = false
				o.bloc(d, V(32, 14, 1), V(s * 50, 7, -128.6), BETON, M.Concrete, "Dehors").CastShadow = false -- la rampe de sortie, ouverte au milieu
				for k = 0, 3 do -- les places
					boite(V(0.35, 0.05, 11), V(s * (42.2 + k * 7.4 - (k == 3 and 0.4 or 0)), 0.17, -95), JAUNE, M.Concrete)
					boite(V(0.35, 0.05, 11), V(s * (42.2 + k * 7.4 - (k == 3 and 0.4 or 0)), 0.17, -112), JAUNE, M.Concrete)
				end
				boite(V(1, 1.1, 45), V(s * 65.4, 3.4, -106.5), JAUNE, M.Concrete)
				for _, z in { -93, -109, -122 } do
					for _, x in { 25, 50 } do
						local tube = boite(V(7, 0.25, 0.7), V(s * x, 13.6, z), C(226, 232, 206), M.Neon)
						if z == -109 or x == 25 and z == -93 then
							lampe(tube, 40, 1.2, C(222, 230, 200))
						end
					end
				end
			end
			for _, z in { -101, -116 } do
				boite(V(132, 0.8, 0.8), V(0, 13, z), C(92, 88, 82), M.Metal) -- les tuyaux
			end
			for k = -1, 1 do
				lampe(boite(V(7, 0.25, 0.7), V(k * 11, 13.6, -92), C(226, 232, 206), M.Neon), 34, 1.1, C(222, 230, 200))
			end
			o.panneau(d, V(12, 2.6, 0.4), V(0, 11.8, -128.4), C(24, 96, 58), "NIVEAU  -1", 90).TextColor3 = C(224, 255, 226)
		end

		-- Le sous-sol
		local c, sous = CAVES[maison.plan] or CAVES[id], o.CAVE
		local OTES = { Chaudiere = true, Gueule = true, Grille = true, Tuyau = true, Etai = true, Tonneau = true }
		for _, m in c.vide and d:GetChildren() or {} do -- ni cuisine dans la crypte, ni sous l'eau
			if m:IsA("Model") and m.Name:sub(1, 11) == "PlanTravail" and m:GetPivot().Position.Y < -1 then
				m:Destroy()
			end
		end
		for _, p in d:GetDescendants() do
			local q = p:IsA("BasePart") and p.Position
			if not q or q.Y > -0.4 or q.Y < sous - 2 then
				continue
			elseif p.Name == "Tonneau" and PROPS.tonneau or c.vide and OTES[p.Name] then
				p:Destroy()
				continue
			end
			local modele = p.Name == "Mur" and c.mur or p.Name == "SolCave" and c.sol or c.vide and p.Name == "Cadre" and { c.mur[1]:Lerp(Color3.new(), 0.25), c.mur[2] }
			if modele then
				p.Color, p.Material = modele[1], modele[2]
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t:Destroy()
					end
				end
			end
		end
		poser(c.objets, sous)
		for _, b in c.bougies or {} do
			local flamme = boite(V(0.3, 0.6, 0.3), b + V(0, sous + 3.95, -0.4), C(255, 190, 110), M.Neon)
			poserPiece("colonnette", CFrame.new(b + V(0, sous, 0)), V(1, 1, 1), d)
			lampe(flamme, 17, 1.2, C(255, 160, 90))
		end
		for _, q in c.plafond and { { 56, 28, 4, 8 }, { 8, 66, 0, -39 }, { 18, 8, 13, -24 }, { 8, 14, 18, -13 } } or {} do
			boite(V(q[1], 0.12, q[2]), V(q[3], -0.62 - q[1] * 0.0004, q[4]), c.plafond[1], c.plafond[2])
		end
		if c.eau then -- on y patauge jusqu'aux genoux ; l'eau éclaire les murs
			for _, r in { { 56, 28, 4, 8 }, { 8, 66, 0, -39 }, { 18, 8, 13, -24 }, { 8, 14, 18, -13 } } do
				local eau = boite(V(r[1], 0.1, r[2]), V(r[3], sous + 1.05 - r[1] * 0.0002, r[4]), C(34, 66, 68), M.Glass)
				S.onder(eau)
				boite(V(r[1], 0.12, r[2]), V(r[3], -0.62 - r[1] * 0.0004, r[4]), c.mur[1], M.CeramicTiles) -- le plafond, carrelé lui aussi
			end
			for _, l in { V(-14, 0, 6), V(18, 0, 6), V(0, 0, -26), V(0, 0, -52), V(18, 0, -22) } do
				local fond = boite(V(1.6, 0.1, 1.6), l + V(0, sous + 0.08, 0), C(120, 172, 164), M.Neon)
				lampe(fond, 20, 0.7, C(104, 168, 162))
			end
		end
	end
	-- L'eau : celle du terrain de Roblox, avec ses vagues, ses reflets et ce qu'on voit au travers. Chaque bassin garde une plaque invisible (étiquette Onde) qui dit où elle est ;
	-- S.inonder la remplit une fois la maison à sa taille. Sur le fond, deux couches de lumière qui glissent l'une sur l'autre (le client).
	function S.onder(eau, fond)
		eau.Transparency, eau.Reflectance, eau.CanQuery = 1, 0, false
		eau:AddTag("Onde")
		local image = PROPS.onde and PROPS.onde[1].TextureID or ""
		for k, q in fond and image ~= "" and { { 13, 0.62 }, { 21, 0.72 } } or {} do
			local t = Instance.new("Texture")
			t.Name, t.Texture, t.Face, t.Transparency, t.ZIndex = "Onde" .. k, image, Enum.NormalId.Top, q[2], k
			t.StudsPerTileU, t.StudsPerTileV, t.Color3, t.Parent = q[1], q[1], C(176, 224, 212), fond
			fond:AddTag("Reflet")
		end
	end
	function S.inonder(maison)
		local terrain, faits = workspace.Terrain, {}
		terrain.WaterColor, terrain.WaterTransparency, terrain.WaterReflectance = C(38, 84, 84), 0.72, 0.85
		terrain.WaterWaveSize, terrain.WaterWaveSpeed = 0.1, 6
		for _, e in maison.dossier:GetDescendants() do
			if e:IsA("BasePart") and e:HasTag("Onde") then
				local haut = e.Position.Y + e.Size.Y / 2
				local bas = haut - (e:GetAttribute("Creux") or 1.4)
				-- Deux studs de plus de chaque côté : le bord de l'eau retombe, on le cache sous la margelle ou derrière le mur.
				local cf, taille = CFrame.new(e.Position.X, (haut + bas) / 2, e.Position.Z), V(e.Size.X + 4, haut - bas, e.Size.Z + 4)
				terrain:FillBlock(cf, taille, M.Water)
				local mini, maxi = cf.Position - taille / 2, cf.Position + taille / 2 -- pour vider : des mailles entières, rien dessous
				mini, maxi = V(math.floor(mini.X / 4), math.floor(mini.Y / 4), math.floor(mini.Z / 4)) * 4, V(math.ceil(maxi.X / 4), math.ceil(maxi.Y / 4), math.ceil(maxi.Z / 4)) * 4
				table.insert(faits, { CFrame.new((mini + maxi) / 2), maxi - mini })
			end
		end
		maison.dossier.Destroying:Connect(function()
			for _, q in faits do
				terrain:FillBlock(q[1], q[2], M.Air)
			end
		end)
	end
	function S.sculpter(maison, id) -- après les textures, avant les meubles du manoir
		tenue = TENUES[maison.plan] or {}
		if not next(PROPS) then
			return
		end
		local d, fauteuils = maison.dossier, 0
		for _, m in d:GetChildren() do
			local nom = m:IsA("Model") and m.Name:gsub("_" .. id .. "$", "")
			local r = nom and (LIEU3D[id][nom] or LIEU3D.tous[nom])
			if nom == "Fauteuil" and id == "manoir" then
				fauteuils += 1
				r = fauteuils % 2 == 0 and { "manoir_chaise_bascule" }
				m.Name = r and "ChaiseBascule" or m.Name
			end
			if r then
				local pied = m:GetAttribute("Repere") or m:GetPivot()
				remplacer({ r[1], pied * CFrame.new(r[3] or Vector3.zero), r[2] or r[1] ~= "manoir_chaise_bascule" and r[1]:sub(1, 4) ~= "hub_" and V(1, 1, 1) or nil, { m }, nil, r[4] }, d)
			elseif nom == "Armure" and PROPS.armure then
				local pied = m.Socle.CFrame * CFrame.new(0, -m.Socle.Size.Y / 2, 0) * CFrame.Angles(0, math.pi, 0)
				for _, p in m:GetChildren() do
					if p.Name == "Boite" then
						p.Transparency = 1
					else
						p:Destroy()
					end
				end
				poserPiece("armure", pied, nil, m).CastShadow = true
			end
		end
		for _, p in id ~= "manoir" and d:GetChildren() or {} do
			local nom = id == "backrooms" and p.Name == "Armoire" and S.cachette(maison.plan, p.Position) or "armoire"
			if p.Name == "Armoire" and p.Size.Y > 8 and p.Transparency < 1 and (PROPS[nom] or PIECES3D[nom]) then
				rhabiller(p, nom, d)
			end
		end
		for _, g in maison.sculptes or {} do
			remplacer(g, d)
		end
	end
	task.spawn(function()
		lire(CONFIG.Meubles3D, PIECES3D, "Meubles")
		lire(CONFIG.Props3D, PROPS, "Objets")
		lire(CONFIG.Decor3D, PROPS, "Décor")
		lire(CONFIG.Dehors3D, PROPS, "Dehors")
		lire(CONFIG.Cadres3D, PROPS, "Cadres")
		lire(CONFIG.Manoir3D, PROPS, "Manoir")
		lire(CONFIG.Chateau3D, PROPS, "Château")
		lire(CONFIG.Trouvailles3D, PROPS, "Trouvailles")
		lire(CONFIG.Signature3D, PROPS, "Grandes salles")
		lire(CONFIG.Facades3D, PROPS, "Façades")
		propsPrets = true
		for _, f in enAttente do
			f()
		end
	end)
	local REMPLACES = { -- meuble en cubes = { maillage, échelle }
		Canape = { "canape" }, Fauteuil = { "fauteuil" }, Bibliotheque = { "bibliotheque" }, LampePied = { "lampe" }, Commode = { "commode" }, TableBasse = { "table_basse" }, Lit = { "lit" }, Classeur = { "commode", V(0.7, 1.35, 0.95) },
		Cheminee = { "cheminee" }, GrandeCheminee = { "cheminee", V(1.5, 1.75, 1.25) },
	}
	local GARDES = { Ampoule = true, Feu = true, Braise = true }
	function S.meubler(maison, id)
		if id ~= "manoir" or not next(PIECES3D) then
			return
		end
		local d = maison.dossier
		local function poser(nom, cf, echelle, parent)
			return poserPiece(nom, cf, echelle, parent or d)
		end
		-- Les meubles
		for _, m in d:GetChildren() do
			local r = m:IsA("Model") and REMPLACES[m.Name:gsub("_" .. id .. "$", "")]
			if r and PIECES3D[r[1]] then
				local repere = m:GetAttribute("Repere") or m:GetPivot()
				for _, p in m:GetDescendants() do
					if p:IsA("BasePart") then
						if not GARDES[p.Name] then
							p:Destroy()
						elseif p.Name == "Ampoule" and r[1] == "lampe" then -- l'ampoule passe sous l'abat-jour de toile
							p.Size, p.CFrame = V(0.5, 0.7, 0.5), repere * CFrame.new(0, 5.7, 0)
						end
					end
				end
				poser(r[1], repere, r[2], m).CastShadow = true
			end
		end
		-- Les portes : le maillage suit le battant, qui garde sa collision et son invite
		local murs, boiseries, vitres, tringles, rideaux, etoffes = {}, {}, {}, {}, {}, {}
		local function effacer(p) -- la collision et l'invite restent, on ne voit plus que le maillage
			p.Transparency, p.CastShadow = 1, false
			for _, q in p:GetChildren() do
				if q:IsA("Texture") then
					q:Destroy()
				end
			end
		end
		for _, p in d:GetChildren() do
			local nom = p.Name
			if not p:IsA("BasePart") then
				continue
			elseif nom == "Porte" and p.Position.Y > 0 and PIECES3D.porte then
				for _, q in p:GetChildren() do
					if q:IsA("BasePart") then
						q:Destroy()
					end
				end
				local s = poser("porte", p.CFrame * CFrame.new(0, -p.Size.Y / 2, 0), nil, p)
				local w = Instance.new("WeldConstraint")
				s.Anchored, s.Massless, s.CastShadow, p.Transparency = false, true, true, 1
				w.Part0, w.Part1, w.Parent = p, s, s
			elseif nom == "Sol" and p.Position.Y > 0 and p.Position.Y < 2 and math.abs(p.Size.X - 28) < 0.5 and math.abs(p.Size.Z - 28) < 0.5 and PIECES3D.sol and not p:GetAttribute("Fini") then
				poser("sol", CFrame.new(p.Position + V(0, p.Size.Y / 2 + 0.03, 0)))
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t:Destroy()
					end
				end
			elseif nom == "PapierPeint" and p.Position.Y < (tenue.enduit and 27 or 13) then
				table.insert(murs, p)
			elseif nom == "Lambris" or nom == "Moulure" or nom == "Plinthe" or nom == "Habillage" and p.Material == M.Wood then
				table.insert(boiseries, p)
			elseif nom == "Vitre" and p.Position.Y < 13 and math.abs(p.Position.X) < 42.6 and math.abs(p.Position.Z) < 56.6 then
				table.insert(vitres, p)
			elseif nom == "Tringle" then
				table.insert(tringles, p)
			elseif nom == "Rideau" then
				table.insert(rideaux, p)
			elseif nom == "Habillage" and p.Material == M.Fabric and p.Position.Y < 1.5 then
				p:Destroy() -- les peaux plates, posées sur les nouveaux tapis
			elseif nom == "Armoire" and p.Size.Y > 8 and p.Transparency < 1 and math.abs(p.Position.X) < 42 and math.abs(p.Position.Z) < 56 and PIECES3D.armoire then
				rhabiller(p, "armoire", d)
			elseif nom == "Agencement" and PIECES3D.foyer and (p.Position - V(28, p.Position.Y, 0)).Magnitude < 4 and p.Position.Y < 12 and p.Material ~= M.Neon and p.Size.X < 9.5 then
				effacer(p)
				if p.Size.Y < 1.3 and p.Size.X > 7.9 and p.Position.Y < 2 then
					poser("foyer", CFrame.new(28, 1, 0)).CastShadow = true
				end
			elseif (nom == "Rambarde" or nom == "Salon" and p.Position.Y > 16.5) and PROPS.balustrade_bois and p.Position.Y > 13 and p.Size.Y < 0.7 and math.min(p.Size.X, p.Size.Z) < 0.7 and math.max(p.Size.X, p.Size.Z) > 2 and p.CFrame.UpVector.Y > 0.99 and math.abs(p.Position.X) < 42 and math.abs(p.Position.Z) < 56 then -- la galerie : des balustres tournés
				local s = p.Size
				local long, cf = math.max(s.X, s.Z), CFrame.new(p.Position - V(0, 3.1, 0)) * CFrame.Angles(0, s.Z > s.X and math.pi / 2 or 0, 0)
				for _, q in d:GetChildren() do
					local l = (q.Name == "Barreau" or q.Name == "Salon" and q.Size.X < 0.5 and q.Size.Z < 0.5) and cf:PointToObjectSpace(q.Position)
					if l and math.abs(l.Z) < 0.3 and math.abs(l.X) < long / 2 + 0.2 and l.Y > 0 and l.Y < 3.2 then
						effacer(q)
					end
				end
				effacer(p)
				local nb = math.max(1, math.round(long / 5.1))
				for k = 1, nb do
					poser("balustrade_bois", cf * CFrame.new((k - (nb + 1) / 2) * long / nb, 0, 0), V(long / nb / 5.1, 1, 1))
				end
			elseif nom == "Poutre" and p.Size.X > 10 and p.Position.Y < 14 and PIECES3D.poutre then
				effacer(p)
				poser("poutre", p.CFrame * CFrame.new(0, -p.Size.Y / 2, 0), V(p.Size.X / 13, p.Size.Y / 0.7, p.Size.Z / 0.9))
			elseif nom == "Meuble" and (p.Material == M.Carpet or p.Material == M.Fabric) and p.Position.Y < 1.4 and p.Position.Y > 0.8 and p.Size.Y < 0.2 and p.Size.X * p.Size.Z > 12 then
				table.insert(etoffes, p)
			end
		end
		table.sort(etoffes, function(a, b)
			return a.Size.X * a.Size.Z > b.Size.X * b.Size.Z
		end)
		for k, p in PIECES3D.tapis and etoffes or {} do -- le plus grand morceau de chaque tapis donne sa place au nouveau
			if p.Parent then
				local c, s = p.Position, p.Size
				for n = #etoffes, k + 1, -1 do
					if etoffes[n].Parent and ((etoffes[n].Position - c) * V(1, 0, 1)).Magnitude < 0.2 then
						etoffes[n]:Destroy()
					end
				end
				local long, court = math.max(s.X, s.Z), math.min(s.X, s.Z)
				local tourne = CFrame.Angles(0, s.Z > s.X and math.pi / 2 or 0, 0)
				local nb = math.max(1, math.floor(long / court / 1.8 + 0.5)) -- un chemin de couloir : plusieurs tapis bout à bout
				for n = 1, nb do
					local pas = long / nb
					poser("tapis", CFrame.new(c.X, 1.09, c.Z) * tourne * CFrame.new((n - 0.5) * pas - long / 2, 0, 0), V((pas - (nb > 1 and 0.5 or 0)) / 12, 1, court / 8))
				end
				p:Destroy()
			end
		end
		local function versPiece(p) -- le repère d'un mur : son milieu, au ras du sol, l'avant vers le centre de la pièce
			local q, s = p.Position, p.Size
			local enX = s.X > s.Z
			local cx, cz = math.round(q.X / 28) * 28, math.round((q.Z - 14) / 28) * 28 + 14
			local n = enX and V(0, 0, cz > q.Z and 1 or -1) or V(cx > q.X and 1 or -1, 0, 0)
			return CFrame.lookAlong(V(q.X, q.Y - s.Y / 2, q.Z), -n), enX and s.X or s.Z
		end
		local function touche(cf, long, haut, p) -- p est-il posé contre ce pan ?
			local l = cf:PointToObjectSpace(p.Position)
			return math.abs(l.X) < long / 2 + 0.2 and math.abs(l.Z) < 0.75 and l.Y > -0.3 and l.Y < haut + 0.2
		end
		if PIECES3D.enduit and PIECES3D.lambris and PIECES3D.linteau then
			for n, p in murs do
				if n % 20 == 0 then
					task.wait()
				end
				local cf, long = versPiece(p)
				local haut, contre = p.Size.Y, {}
				for _, b in boiseries do
					if b.Parent and touche(cf, long, haut, b) then
						table.insert(contre, b)
					end
				end
				for _, b in contre do
					b:Destroy()
				end
				local fini = p:GetAttribute("Fini")
				if fini then -- des carreaux, un papier : le pan reste ; le papier commence au-dessus du lambris
					if fini == "papier" and haut > 6 then
						p.Size, p.CFrame = V(p.Size.X, haut - 3.55, p.Size.Z), p.CFrame + V(0, 3.55 / 2, 0)
						local nb = math.max(1, math.round(long / 4.667))
						for k = 1, nb do
							poser("lambris", cf * CFrame.new((k - 0.5) * long / nb - long / 2, 0, 0.05), V(long / nb / 4.667, 1, 1))
						end
					end
					continue
				end
				if haut < 6 then -- au-dessus d'une porte
					poser("linteau", cf, V(long / 8.2, haut / 3.4, 1))
				else
					poser("enduit", cf * CFrame.new(0, 3.55, 0), V(long / 9.333, (haut - 3.55) / 9.4, 1))
					local nb = math.max(1, math.round(long / 4.667))
					for k = 1, nb do
						poser("lambris", cf * CFrame.new((k - 0.5) * long / nb - long / 2, 0, 0.05), V(long / nb / 4.667, 1, 1))
					end
				end
				p:Destroy()
			end
		end
		for _, p in PIECES3D.fenetre and vitres or {} do
			local cf = versPiece(p)
			for _, q in d:GetChildren() do -- l'ancien cadre blanc, de la couleur du bois
				if q:IsA("BasePart") and q ~= p and q.Name == "Part" and (q.Position - p.Position).Magnitude < 0.8 then
					q.Color, q.Material = TRI.manoir.bois, M.Wood
				end
			end
			poser("fenetre", cf * CFrame.new(0, -0.45, 0.22), V(1.03, 0.88, 1))
			local lune = Instance.new("PointLight") -- le bleu de la nuit, contre l'ambre des lampes : c'est ce contraste qui donne du relief aux pièces
			lune.Color, lune.Brightness, lune.Range, lune.Shadows, lune.Parent = C(112, 142, 214), 0.7, 15, false, p
		end
		for _, t in PIECES3D.rideau and tringles or {} do
			for k = #rideaux, 1, -1 do
				if (rideaux[k].Position - t.Position).Magnitude < 7 then
					rideaux[k]:Destroy()
					table.remove(rideaux, k)
				end
			end
			local cf = versPiece(t)
			for _, s in { -1, 1 } do
				poser("rideau", CFrame.new(t.Position) * cf.Rotation * CFrame.new(s * 4.3, -7.2, 0) * CFrame.Angles(0, s == 1 and math.pi or 0, 0))
			end
		end
		ranger(maison)
	end
	-- Une fois la maison à sa vraie taille : chaque pièce s'habille mur par mur, selon ce qu'elle est. De grands meubles alignés, centrés entre deux portes ; rien de travers, rien de petit, rien au milieu. Ni tiroir ni cachette ici : un meuble qui en a l'air et qui n'en est pas tromperait le joueur.
	-- FORMES : largeur, profondeur, hauteur, écart avec le suivant. Une « suite » répète le même objet ; un « trio » encadre celui du milieu.
	local OUVERTURES = { Porte = true, Cadre = true, Vitre = true, Croisee = true, Rideau = true, Poutre = true }
	local FORMES = { bibliotheque = V(6.15, 2.3, 9.4), plan_travail = V(7, 3.4, 5), lavabo = V(5.2, 2.8, 4), casier_vin = V(6.8, 2.1, 7), buffet = V(7.4, 2.6, 6.3), fauteuil = V(4.6, 3.7, 4.8), gueridon = V(3.4, 2.3, 3.4), cheminee = V(8.6, 3.7, 12), candelabre = V(4, 1.5, 6.3), hub_horloge = V(3.6, 1.9, 9),
		ossuaire = V(6.05, 2, 9), gisant = V(11.5, 3.8, 4), ratelier = V(7, 1.6, 8.7), armure = V(4.6, 2.9, 6.9), siege = V(4.6, 3.3, 8.6), hub_banniere = V(5.4, 0.6, 11.4), tonneau = V(3.4, 3, 3.7) }
	local PAR_MAISON = { armure = 5, fauteuil = 6, bibliotheque = 7, casier_vin = 2, buffet = 2, cheminee = 3, ossuaire = 7, hub_horloge = 2, siege = 5 } -- les plus lourds à afficher : un téléphone doit suivre
	local MURALES = {
		manoir = {
			bureau = { { "suite", "bibliotheque", 7 }, { "suite", "bibliotheque", 7 }, { "trio", "fauteuil", "gueridon" } },
			chambre = { { "trio", "fauteuil", "gueridon" }, { "suite", "bibliotheque", 3 }, { "suite", "hub_horloge", 1 } },
			repas = { { "trio", "candelabre", "cheminee" }, { "suite", "buffet", 2 }, { "suite", "hub_horloge", 1 } },
			cuisine = { { "suite", "plan_travail", 6 }, { "suite", "casier_vin", 2 }, { "suite", "tonneau", 4 } },
			bain = { { "suite", "lavabo", 6 }, { "suite", "lavabo", 5 } },
			buanderie = { { "suite", "lavabo", 3 }, { "suite", "tonneau", 5 } },
			salon = { { "suite", "bibliotheque", 2 }, { "trio", "fauteuil", "gueridon" }, { "suite", "hub_horloge", 1 } },
		},
		chateau = {
			bureau = { { "suite", "ossuaire", 7 }, { "suite", "ossuaire", 6 }, { "trio", "candelabre", "siege" } },
			chambre = { { "trio", "hub_banniere", "siege" }, { "trio", "candelabre", "cheminee" }, { "suite", "hub_banniere", 5 } },
			repas = { { "trio", "hub_banniere", "cheminee" }, { "suite", "hub_banniere", 6 }, { "trio", "candelabre", "siege" } },
			cuisine = { { "suite", "casier_vin", 2 }, { "trio", "tonneau", "cheminee" }, { "suite", "tonneau", 6 } },
			bain = { { "suite", "gisant", 2 }, { "suite", "ossuaire", 6 }, { "suite", "candelabre", 6 } },
			buanderie = { { "suite", "ratelier", 4 }, { "suite", "armure", 4 }, { "suite", "hub_banniere", 5 } },
			salon = { { "trio", "hub_banniere", "siege" }, { "suite", "hub_banniere", 5 }, { "suite", "armure", 2 } },
		},
	}
	local function derriere(m, le, dehors, w, f) -- la surface de mur que ce meuble couvre
		local a, b = m + le * (w / 2) + dehors * 0.6, m - le * (w / 2) - dehors * 1
		return a:Min(b) + V(0, 0.5, 0), a:Max(b) + V(0, f.Z - 0.3, 0)
	end
	---------------------------------------------------------------- Les Backrooms, en vraies mesures : une salle de 126 studs sur 168, douze de haut (x -63 à 63, z -112 à 56 ; le sol est à 1, le plafond à 13)
	-- Ce qui sert (portes, trous, cachettes, tiroirs, escalier de la cave) est déjà en place : on bâtit autour. Trois niveaux, un seul sujet chacun.
	local NIVEAUX = {
		-- Trois teintes et des matières de Roblox seulement : crème passée, vert presque noir, acier, et un filet ocre. Aucune image à télécharger.
		dedale = { mur = { C(150, 145, 118), M.Concrete }, sol = { C(56, 58, 52), M.CeramicTiles, 0.07 }, plafond = { C(20, 21, 19), M.Metal }, bas = { C(38, 40, 37), M.Metal }, lambris = { C(38, 52, 44), M.CeramicTiles, 0.05 }, cadre = { C(38, 40, 37), M.Metal }, porte = { C(46, 60, 51), M.Metal }, filet = { C(146, 96, 34), M.Metal } },
		bassins = { mur = { C(126, 137, 132), M.CeramicTiles }, sol = { C(112, 121, 116), M.CeramicTiles }, plafond = { C(84, 94, 91), M.CeramicTiles }, bas = { C(52, 74, 73), M.CeramicTiles } },
		hotel = { mur = { C(120, 106, 82), M.Plaster }, sol = { C(80, 32, 33), M.Carpet }, plafond = { C(98, 88, 72), M.Plaster }, bas = { C(58, 38, 25), M.Wood }, papier = { "131310841128645", C(86, 70, 48), 7, 0.6 }, tapis = { "96947613328020", C(46, 17, 18), 7, 0.6 } },
	}
	function S.niveau(maison, o)
		local d, plan, rng = maison.dossier, maison.plan, Random.new()
		local T = NIVEAUX[plan]
		local pris = {} -- ce qu'on ne doit ni toucher ni enfermer : { coin bas, coin haut }
		local function garder(p, r)
			table.insert(pris, { p - V(r, 0, r), p + V(r, 0, r) })
		end
		for _, a in plan == "hotel" and maison.armoires or {} do -- elles tenaient à des murs disparus : adossées aux chambres, le couloir reste libre
			local q = a.Position
			if a.Name == "Armoire" and a.Size.Y > 8 and q.Y > 0 and q.Y < 13 and q.X > 14 and q.X < 22 then
				local avant, suivent = a.CFrame, {}
				for _, p in d:GetChildren() do -- sa sculpture vient avec elle
					if p.Name == "Sculpte" and p:IsA("BasePart") and ((p.Position - q) * V(1, 0, 1)).Magnitude < 2.7 and p.Position.Y < 13 then
						table.insert(suivent, p)
					end
				end
				deplacer(maison, a, V(17.6, 0, q.Z < -90 and -98 or q.Z < 0 and -10 or 17), V(1, 0, 0))
				for _, p in suivent do
					p.CFrame = a.CFrame * avant:Inverse() * p.CFrame
				end
			end
		end
		local F = Enum.NormalId
		local function imprimer(p) -- le papier des murs, le dessin de la moquette
			local s, g = p.Size, p.Name == "Sol" and T.tapis or p.Name ~= "Sol" and T.papier
			for _, f in g and (p.Name == "Sol" and { F.Top } or s.Y > 3 and (s.X > s.Z and { F.Front, F.Back } or { F.Left, F.Right })) or {} do
				local x = Instance.new("Texture")
				x.Name, x.Texture, x.Face, x.Color3, x.StudsPerTileU, x.StudsPerTileV, x.Transparency, x.Parent = "papier", "rbxassetid://" .. g[1], f, g[2], g[3], g[3], g[4], p
			end
		end
		local HABITS = { Mur = "mur", PapierPeint = "mur", Cloison = "mur", Salon = "mur", Pilier = "mur", Sol = "sol", Plafond = "plafond", Plinthe = "bas", Cadre = "cadre", Relief = "porte", Porte = "porte" }
		for _, p in d:GetDescendants() do
			local q = p:IsA("BasePart") and p.Position
			if not q or math.abs(q.X) > 64.6 or q.Z < -114 or q.Z > 57.6 or q.Y < 0.4 or q.Y > 14.5 or p.Transparency >= 1 and not p:FindFirstChildWhichIsA("ProximityPrompt") then
				continue
			end
			if math.abs(q.X - 21) < 1.6 and q.Z > 13 and q.Z < 56 and HABITS[p.Name] and p.Size.X < 3 and p.Name ~= "Salon" and p.Name ~= "Pilier" and p.Name ~= "Sol" then -- le dernier mur de l'ancienne maison
				p:Destroy()
				continue
			end
			local habit = T[p.Name == "Niveau" and q.Y > 12 and "plafond" or HABITS[p.Name] or p.Name == "Agencement" and p.Size.Y < 2 and "bas" or ""]
			if habit then
				p.Color, p.Material, p.Reflectance = habit[1], habit[2], habit[3] or 0
				if p.Name == "Salon" and p.Size.Y > 11 and math.max(p.Size.X, p.Size.Z) < 2.5 then
					p.Size = V(2.4, p.Size.Y, 2.4)
				end
				for _, x in p:GetChildren() do
					if x:IsA("Texture") or x:IsA("Decal") then
						x:Destroy()
					end
				end
				if habit == T.mur or habit == T.sol then
					imprimer(p)
				end
			end
			if p.Name ~= "Sol" and p.Name ~= "Plafond" and p.Name ~= "Plinthe" and math.abs(q.X) < 61.5 and q.Z > -110.5 and q.Z < 54.5 and q.Y > 1.3 and q.Y < 12.6 then
				local r, u, a, s = p.CFrame.RightVector, p.CFrame.UpVector, p.CFrame.LookVector, p.Size / 2
				local e = math.abs(r.X) * s.X + math.abs(u.X) * s.Y + math.abs(a.X) * s.Z
				local f = math.abs(r.Z) * s.X + math.abs(u.Z) * s.Y + math.abs(a.Z) * s.Z
				table.insert(pris, { q - V(e, 0, f), q + V(e, 0, f) })
			end
		end
		for _, p in d:GetDescendants() do
			if p:IsA("BasePart") and p.Name == "Porte" and p.Position.Y > 0 then
				garder(p.Position, 5.5)
			end
		end
		for _, a in maison.armoires do
			if a.Position.Y > 0 then
				garder(a.Position + (a:GetAttribute("Sortie") or Vector3.zero) * 3, 4.5)
			end
		end
		for _, x in maison.trous do
			garder(x[1].Position, 6)
		end
		table.insert(pris, { V(-23, 0, -72), V(-7, 0, -38) }) -- l'escalier de la cave, et de quoi y entrer
		table.insert(pris, { V(-9, 0, 38), V(9, 0, 57) }) -- l'entrée
		local function libre(x, z, l, p, marge) -- rien de gardé dans ce rectangle
			marge = marge or 0.6
			for _, q in pris do
				if q[1].X < x + l / 2 + marge and q[2].X > x - l / 2 - marge and q[1].Z < z + p / 2 + marge and q[2].Z > z - p / 2 - marge then
					return false
				end
			end
			return true
		end
		local function b(taille, position, habit, solide, nom, angle, forme)
			local p = o.bloc(d, taille, Vector3.zero, habit[1], habit[2], nom or "Agencement", forme)
			p.CFrame = CFrame.new(position) * (angle or CFrame.identity)
			p.CanCollide, p.CastShadow, p.Reflectance = solide == true, taille.X * taille.Y * taille.Z > 14, habit[3] or 0
			return p
		end
		local function eclairer(p, portee, force, teinte, use) -- `use` : un tube en fin de vie
			table.insert(maison.lampes, { part = p, lumiere = o.lumiere(p, portee, force, teinte), teinte = teinte })
			if use then
				p:AddTag("NeonFatigue")
			end
		end
		local function vetir(x, z, l, enX, e) -- le module des bureaux : carreau sombre en bas, lisse d'acier, un montant tous les six studs environ
			local function q(long, haut, saillie, y, habit)
				return b(enX and V(long, haut, e + saillie) or V(e + saillie, haut, long), V(x, y, z), habit, false)
			end
			q(l, 3.4, 0.2, 2.7, T.lambris)
			q(l + 0.1, 0.5, 0.4, 1.25, T.bas)
			q(l + 0.1, 0.24, 0.36, 4.5, T.filet)
			local n = math.max(1, math.round(l / 6))
			for k = 0, n do
				local m, d = q(0.22, 8, 0.24, 8.6, T.bas), (k / n - 0.5) * (l - 0.22)
				m.Position += enX and V(d, 0, 0) or V(0, 0, d)
			end
		end
		local function mur(x, z, l, enX, h) -- un pan plein, ou un muret si `h` ; sa plinthe avec
			h = h or 12
			imprimer(b(enX and V(l, h, 1.4) or V(1.4, h, l), V(x, 1 + h / 2, z), h < 12 and T.lambris or T.mur, true, "Cloison"))
			if plan == "dedale" then
				if h == 12 then
					vetir(x, z, l, enX, 1.4)
				end
				b(enX and V(l + 0.2, 0.5, 1.8) or V(1.8, 0.5, l + 0.2), V(x, h == 12 and 12.7 or 1 + h, z), T.bas, h < 12) -- le rail du haut
				return
			end
			b(enX and V(l + 0.24, 0.9, 1.7) or V(1.7, 0.9, l + 0.24), V(x, 1.45, z), T.bas, false)
			if plan == "hotel" then -- un soubassement de bois sombre, et sa cimaise
				b(enX and V(l + 0.1, 2.9, 1.52) or V(1.52, 2.9, l + 0.1), V(x, 3.2, z), { C(44, 27, 20), M.Wood }, false)
				b(enX and V(l + 0.2, 0.24, 1.76) or V(1.76, 0.24, l + 0.2), V(x, 4.76, z), { C(66, 42, 27), M.Wood }, false)
			end
			if h < 12 then
				b(enX and V(l + 0.3, 0.3, 1.9) or V(1.9, 0.3, l + 0.3), V(x, 1.1 + h, z), { C(112, 66, 34), M.Wood }, true)
			end
		end
		for _, x in { -1, 1 } do -- la plinthe des murs du dehors
			b(V(0.4, 0.9, 166), V(x * 62.4, 1.45, -28), T.bas, false)
		end

		if plan == "dedale" then
			-- Les bureaux : un plafond bas et noir percé d'une grille de dalles blanches, des piliers, des pans de mur, des murets qu'on saute. L'allée du milieu et deux traverses restent libres.
			local PAS, NX, NZ = 21, 6, 8
			local fermes = {}
			local function cle(i, j, enX)
				return i * 100 + j * 2 + (enX and 1 or 0)
			end
			local function voisins(i, j, f)
				for _, e in { { 1, 0, i, j, false }, { -1, 0, i - 1, j, false }, { 0, 1, i, j, true }, { 0, -1, i, j - 1, true } } do
					local a, c = i + e[1], j + e[2]
					if a >= 1 and a <= NX and c >= 1 and c <= NZ and not fermes[cle(e[3], e[4], e[5])] then
						f(a, c)
					end
				end
			end
			local function relie() -- toutes les cases se rejoignent, et chacune a deux issues
				local vu, file, n = { [101] = true }, { { 1, 1 } }, 1
				while #file > 0 do
					local q = table.remove(file)
					voisins(q[1], q[2], function(a, c)
						if not vu[a * 100 + c] then
							vu[a * 100 + c], n = true, n + 1
							table.insert(file, { a, c })
						end
					end)
				end
				for i = 1, NX do
					for j = 1, NZ do
						local issues = 0
						voisins(i, j, function()
							issues += 1
						end)
						if issues < 2 then
							return false
						end
					end
				end
				return n == NX * NZ
			end
			local aretes = {}
			for i = 1, NX do
				for j = 1, NZ do
					if i < NX and i ~= 3 and j ~= 4 then
						table.insert(aretes, { i, j, false })
					end
					if j < NZ and i ~= 3 and i ~= 4 then
						table.insert(aretes, { i, j, true })
					end
				end
			end
			rng:Shuffle(aretes)
			local occupe, hauts, murets = {}, 0, 0
			for _, q in aretes do
				local i, j, enX = q[1], q[2], q[3]
				local x, z = -63 + (enX and i - 0.5 or i) * PAS, -112 + (enX and j or j - 0.5) * PAS
				local muret = murets < 7 and hauts >= murets
				local l = muret and 13 or PAS - 3.2 -- d'un pilier à l'autre
				if (hauts < 18 or muret) and libre(x, z, enX and l or 1.4, enX and 1.4 or l) then
					fermes[cle(i, j, enX)] = true
					if relie() then
						mur(x, z, l, enX, muret and 4 or nil)
						hauts, murets = hauts + (muret and 0 or 1), murets + (muret and 1 or 0)
						if not muret then
							for _, e in { -1, 1 } do
								occupe[math.round(x + (enX and e * PAS / 2 or 0)) * 1000 + math.round(z + (enX and 0 or e * PAS / 2))] = true
							end
						end
					else
						fermes[cle(i, j, enX)] = nil
					end
				end
			end
			for i = 1, NX - 1 do
				for j = 1, NZ - 1 do
					local x, z = -63 + i * PAS, -112 + j * PAS
					local bout = occupe[math.round(x) * 1000 + math.round(z)]
					if libre(x, z, 3.4, 3.4) and (bout or (i + j) % 2 == 0) then
						b(V(3.4, 12, 3.4), V(x, 7, z), T.mur, true, "Pilier")
						b(V(3.6, 3.4, 3.6), V(x, 2.7, z), T.lambris, false)
						for _, q in { { 0.5, 1.25, 3.9 }, { 0.7, 12.6, 4.2 } } do
							b(V(q[3], q[1], q[3]), V(x, q[2], z), T.bas, false)
						end
						b(V(3.8, 0.24, 3.8), V(x, 4.5, z), T.filet, false)
					end
				end
			end
			for _, p in d:GetChildren() do -- les murs du tour, habillés comme les autres
				local q = p:IsA("BasePart") and p.Size.Y > 11 and p.Position
				if q and q.Y < 13 and q.Y > 0 and (p.Name == "PapierPeint" or p.Name == "Mur" and math.abs(q.X) < 60 and math.abs(q.Z + 28) < 80) then
					vetir(q.X, q.Z, math.max(p.Size.X, p.Size.Z), p.Size.X > p.Size.Z, math.min(p.Size.X, p.Size.Z))
				end
			end
			-- Un plafonnier par case, tous pareils, bien alignés ; un sur deux vit. Entre deux : du vrai noir.
			local TUBE, pair = C(236, 244, 226), rng:NextInteger(0, 1)
			for i = 1, NX do
				for j = 1, NZ do
					local x, z = -73.5 + i * PAS, -122.5 + j * PAS
					local vit = (i + j) % 2 == pair and (i == 3 or i == 4 or rng:NextNumber() < 0.85)
					b(V(3, 0.7, 10), V(x, 12.6, z), T.bas, false)
					local t = b(V(2.3, 0.12, 9.2), V(x, 12.22, z), { vit and TUBE or C(58, 60, 54), vit and M.Neon or M.Glass }, false, "Neon")
					if vit then
						local l = Instance.new("SpotLight")
						l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows = Enum.NormalId.Bottom, 124, 40, 4.7, TUBE, false
						l:AddTag("Ombre")
						l.Parent = t
						table.insert(maison.lampes, { part = t, lumiere = l, teinte = TUBE, fixe = true })
						if rng:NextNumber() < 0.1 then
							t:AddTag("NeonFatigue")
						end
					end
				end
			end
			for k = 1, NX - 1 do -- la grille du plafond, d'un pilier à l'autre
				b(V(0.9, 0.6, 166), V(-63 + k * PAS, 12.75, -28), T.bas, false)
			end
			for k = 1, NZ - 1 do
				b(V(125, 0.6, 0.9), V(0, 12.7, -112 + k * PAS), T.bas, false)
			end
		elseif plan == "bassins" then
			-- Les piscines : à l'est, un long bassin sous une enfilade d'arches ; à l'ouest, un bassin carré sous d'énormes tambours pendus au plafond. Une promenade entre les deux.
			local BLANC, FOND, EAU, FER = T.mur, { C(30, 54, 55), M.CeramicTiles }, { C(34, 66, 68), M.Glass }, { C(28, 32, 32), M.Metal }
			local LUEUR = C(188, 212, 204)
			maison.bassins = {}
			local function bassin(x1, x2, z1, z2)
				table.insert(maison.bassins, { x1, x2, z1, z2 }) -- l'eau ralentit (Partie.luau)
				local x, z, l, p = (x1 + x2) / 2, (z1 + z2) / 2, x2 - x1, z2 - z1
				local fond = b(V(l, 0.08, p), V(x, 1.05, z), FOND, false)
				fond.CastShadow = false
				local eau = b(V(l, 0.1, p), V(x, 1.95, z), EAU, false, "Eau")
				eau.CastShadow = false
				eau:SetAttribute("Creux", 2) -- de 0 à 2 : une demi-maille du terrain, sa surface tombe juste
				S.onder(eau, fond)
				for _, s in { -1, 1 } do -- la margelle, et une marche de chaque côté : on descend dans l'eau, on en ressort sans sauter
					b(V(l + 4.8, 1.4, 2.4), V(x, 1.7, z + s * (p / 2 + 1.2)), BLANC, true)
					b(V(2.4, 1.4, p), V(x + s * (l / 2 + 1.2), 1.7, z), BLANC, true)
					b(V(l + 7.4, 0.7, 1.3), V(x, 1.35, z + s * (p / 2 + 3.05)), T.bas, true)
					b(V(1.3, 0.7, p + 4.8), V(x + s * (l / 2 + 3.05), 1.35, z), T.bas, true)
					b(V(l, 0.7, 1.3), V(x, 1.35, z + s * (p / 2 - 0.65)), FOND, true)
					b(V(1.3, 0.7, p - 2.6), V(x + s * (l / 2 - 0.65), 1.35, z), FOND, true)
				end
			end
			bassin(10, 58, -102, 6) -- des bords au milieu d'une maille du terrain (4 studs), pour que l'eau aille jusqu'à la margelle
			bassin(-54, -30, -22, 26)
			local function arche(x, z, rayon) -- un demi-cercle de onze blocs carrelés ; ses pieds portent, on passe dessous
				local N = 11
				local arc = math.pi / N
				local corde = 2 * (rayon + 1.2) * math.tan(arc / 2) + 0.12
				if not (libre(x - rayon, z, 3, 3) and libre(x + rayon, z, 3, 3)) then
					return
				end
				for k = 0, N - 1 do
					local a = (k + 0.5) * arc
					b(V(2.4, corde, 3), V(x + math.cos(a) * rayon, 1 + math.sin(a) * rayon * 0.96, z), BLANC, true, "Arche", CFrame.Angles(0, 0, a))
				end
			end
			for k = 0, 7 do
				arche(20.5, -97 + k * 14, 11.3)
				arche(45.5, -97 + k * 14, 11.3)
			end
			for _, z in { -13, 17 } do -- les tambours : un cylindre carrelé, un œil de lumière dessous
				local x = -42
				b(V(5.4, 19, 19), V(x, 10.4, z), BLANC, false, "Tambour", CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
				local oeil = b(V(0.2, 4, 4), V(x, 7.66, z), { LUEUR, M.Neon }, false, "Neon", CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
				eclairer(oeil, 40, 1.3, LUEUR)
			end
			for _, z in { -96, -76, -56, 44 } do -- le fond de la salle sèche : de gros piliers ronds
				for _, x in { -48, -32 } do
					if libre(x, z, 6, 6) then
						b(V(12, 5.6, 5.6), V(x, 7, z), BLANC, true, "Pilier", CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
						b(V(1, 6.1, 6.1), V(x, 1.5, z), T.bas, false, nil, CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
					end
				end
			end
			for _, z in { -96, -26, -2, 22 } do -- entre les deux salles : des pans carrelés, on voit et on passe entre
				if libre(-4, z, 1.4, 14) then
					mur(-4, z, 14, false)
				end
			end
			for _, z in { 22, 40 } do -- à l'est de l'entrée
				if libre(42, z, 26, 1.4) then
					mur(42, z, 26, true)
				end
			end
			for _, s in { -1, 1 } do -- une rambarde noire autour du bassin carré, ouverte aux quatre coins
				for _, y in { 2.7, 4.2 } do
					b(V(0.18, 0.18, 34), V(-42 + s * 16.4, y, 2), FER, false)
				end
				for k = -2, 2 do
					b(V(0.22, 3.2, 0.22), V(-42 + s * 16.4, 2.6, 2 + k * 8.5), FER, false)
				end
				local garde = b(V(0.4, 3.4, 34), V(-42 + s * 16.4, 2.7, 2), FER, true, "Boite")
				garde.Transparency, garde.CastShadow = 1, false
			end
			for i = 0, 6 do -- de petits spots encastrés, en lignes
				for j = 0, 9 do
					local x, z = -54 + i * 18, -104 + j * 17
					if not (x < -30 and z > -24 and z < 28) then
						local spot = b(V(0.12, 1.5, 1.5), V(x, 12.95, z), { LUEUR, M.Neon }, false, "Neon", CFrame.Angles(0, 0, math.pi / 2), Enum.PartType.Cylinder)
						spot.CastShadow = false
						if (i + j) % 2 == 0 then
							eclairer(spot, 32, 0.95, LUEUR, rng:NextNumber() < 0.08)
						end
					end
				end
			end
		else
			-- L'hôtel : des couloirs droits à moquette rouge, rythmés de pilastres et de linteaux ; entre eux, des chambres vides où l'on entre par deux côtés.
			local CREME, BRUN, BOIS = { C(222, 206, 168), M.Plaster }, T.bas, { C(70, 40, 26), M.Wood }
			local CHAUD = C(255, 206, 142)
			local XS, ZS = { { -57, -27 }, { -15, 15 }, { 27, 57 } }, { { -104, -78 }, { -66, -40 }, { -28, -2 }, { 10, 34 } }
			local numero = 100
			maison.portes = {}
			local function facade(x, z, l, enX, sens) -- une fausse porte de chambre, son cadre, son numéro
				numero += 1
				local vers = enX and V(0, 0, sens) or V(sens, 0, 0)
				local c = V(x, 0, z) + vers * 0.78
				b(enX and V(4.6, 8.6, 0.24) or V(0.24, 8.6, 4.6), c + V(0, 5.3, 0), BOIS, false)
				b(enX and V(3.8, 7.8, 0.36) or V(0.36, 7.8, 3.8), c + V(0, 4.9, 0), { C(104, 60, 36), M.Wood }, false)
				local plaque = o.panneau(d, V(1.5, 0.8, 0.08), Vector3.zero, C(52, 34, 22), tostring(numero), 60).Parent.Parent
				plaque.CFrame = CFrame.lookAlong(c + V(0, 8, 0) + vers * 0.24, -vers)
				table.insert(maison.portes, { c + vers * 0.02, vers, enX })
				b(V(0.4, 0.4, 0.4), c + vers * 0.3 + (enX and V(1.4, 4.6, 0) or V(0, 4.6, 1.4)), { C(196, 156, 84), M.Metal }, false, nil, nil, Enum.PartType.Ball)
			end
			for i, X in XS do
				for j, Z in ZS do
					local x, z, l, p = (X[1] + X[2]) / 2, (Z[1] + Z[2]) / 2, X[2] - X[1], Z[2] - Z[1]
					local cotes = { { x, Z[1], l, true, -1 }, { x, Z[2], l, true, 1 }, { X[1], z, p, false, -1 }, { X[2], z, p, false, 1 } }
					local ouverts = rng:NextInteger(1, 2) -- deux côtés opposés s'ouvrent ; les autres sont pleins
					for k, q in cotes do
						local large = q[3]
						local ouvre = (k + 1) // 2 == ouverts
						local bouts = ouvre and { { -large / 4 - 2.25, large / 2 - 4.5 }, { large / 4 + 2.25, large / 2 - 4.5 } } or { { 0, large } }
						for _, m in bouts do
							local mx, mz = q[1] + (q[4] and m[1] or 0), q[2] + (q[4] and 0 or m[1])
							if libre(mx, mz, q[4] and m[2] or 1.4, q[4] and 1.4 or m[2], 1.2) then
								mur(mx, mz, m[2], q[4])
								if not ouvre and rng:NextNumber() < 0.75 then
									facade(mx, mz, m[2], q[4], q[5])
								end
								for _, e in { -1, 1 } do -- un pilastre à chaque bout
									b(V(2.2, 12, 2.2), V(mx + (q[4] and e * (m[2] / 2 - 0.4) or 0), 7, mz + (q[4] and 0 or e * (m[2] / 2 - 0.4))), CREME, true, "Pilier")
								end
							end
						end
						if ouvre and libre(q[1], q[2], q[4] and 9 or 1.4, q[4] and 1.4 or 9, 0) then -- le linteau de l'ouverture
							b(q[4] and V(9.4, 3, 1.8) or V(1.8, 3, 9.4), V(q[1], 11.5, q[2]), CREME, false)
						end
					end
					local applique = b(V(3.4, 0.5, 3.4), V(x, 12.7, z), { CHAUD, M.Neon }, false, "Neon")
					eclairer(applique, 34, 0.95, CHAUD, rng:NextNumber() < 0.16)
				end
			end
			for _, x in { -21, 21 } do -- les deux longs couloirs : une enfilade de portiques
				for k = 0, 10 do
					local z = -107 + k * 14.4
					b(V(10.6, 1.5, 1.5), V(x, 12.2, z), CREME, false)
					local lampe_ = b(V(1.8, 0.4, 1.8), V(x, 12.75, z + 7.2), { CHAUD, M.Neon }, false, "Neon")
					if k % 2 == 0 then
						eclairer(lampe_, 32, 1.05, CHAUD)
					end
				end
			end
			for _, z in { -72, -34, 4 } do -- les couloirs de traverse
				for _, x in { -52, -34, 0, 34, 52 } do
					local lampe_ = b(V(1.8, 0.4, 1.8), V(x, 12.75, z), { CHAUD, M.Neon }, false, "Neon")
					if x % 4 == 0 then
						eclairer(lampe_, 30, 0.9, CHAUD)
					end
				end
			end
			for i = -3, 3 do -- le hall de l'ascenseur, en damier
				for j = 0, 2 do
					b(V(6, 0.06, 6), V(i * 6, 1.04, 39.5 + j * 6), { (i + j) % 2 == 0 and C(36, 31, 28) or C(72, 63, 52), M.Marble }, false).CastShadow = false
				end
			end
			if libre(16.5, 54.8, 9, 0.6, 0) then
				b(V(9.6, 9.6, 0.5), V(15.4, 5.8, 55.2), { C(48, 44, 42), M.Metal }, false)
				for _, s in { -1, 1 } do
					b(V(3.7, 8.4, 0.3), V(15.4 + s * 1.9, 5.2, 54.9), { C(186, 176, 156), M.Metal }, false)
				end
				o.panneau(d, V(2.6, 1, 0.2), V(15.4, 10.2, 54.8), C(20, 18, 18), "0", 90).TextColor3 = C(255, 170, 90)
			end
		end
	end
	-- Le château : la pierre (ou le damas) sur chaque mur, son soubassement, son sol, le long tapis, et ce que porte le plafond. Après l'agrandissement, comme le reste.
	function S.empierrer(maison, o)
		local d, plan = maison.dossier, maison.plan
		local BOIS, PIERRE = C(48, 32, 26), plan == "cloitre" and C(126, 112, 88) or C(88, 88, 96)
		for n, p in d:GetChildren() do
			if n % 300 == 0 then
				task.wait()
			end
			if not p:IsA("BasePart") or p.Name == "Sculpte" or p.Name == "Rempart" then
				continue
			end
			local q, s, nom = p.Position, p.Size, p.Name
			local dedans = math.abs(q.X) < 64 and q.Z > -113.5 and q.Z < 57.5 and q.Y > -0.5 and q.Y < 27
			if not dedans then
				continue
			end
			if nom == "PapierPeint" then
				p:Destroy() -- la pierre passe devant
			elseif nom == "Mur" and p.Transparency < 1 and q.Y > 1 and math.min(s.X, s.Z) < 1.3 and math.max(s.X, s.Z) > 1.5 and s.Y > 2 then
				for _, sens in { -1, 1 } do
					local v = s.X > s.Z and V(0, 0, sens) or V(sens, 0, 0)
					local loin = q + v * 3
					if math.abs(loin.X) < 63.5 and loin.Z > -112.5 and loin.Z < 57 then -- pas le côté du jardin
						local long = math.max(s.X, s.Z)
						local cf = CFrame.lookAlong(q + v * (math.min(s.X, s.Z) / 2 + 0.11) - V(0, s.Y / 2, 0), -v)
						if s.Y > 6 then
							poserPiece("enduit", cf, V(long / 9.333, s.Y / 12, 1), d)
							if q.Y < 13 then
								local nb = math.max(1, math.round(long / 4.667))
								for k = 1, nb do
									poserPiece("lambris", cf * CFrame.new((k - 0.5) * long / nb - long / 2, 0, 0.1), V(long / nb / 4.667, 1, 1), d)
								end
							end
						else
							poserPiece("linteau", cf, V(long / 8.2, s.Y / 3.4, 1), d)
						end
					end
				end
			elseif nom == "Lambris" or nom == "Plinthe" or nom == "Moulure" then
				if s.Y < 2.6 and q.Y < 6 then
					p:Destroy() -- l'ancien soubassement, dessous
				else
					p.Color, p.Material = PIERRE, M.Slate
				end
			elseif nom == "Sol" and q.Y < 2 and s.X * s.Z > 200 then
				poserPiece("sol", CFrame.new(q + V(0, s.Y / 2 + 0.03, 0)), V(s.X / 42, 1, s.Z / 42), d)
			elseif (nom == "Plafond" or nom == "PlafondEtage") and s.X * s.Z > 60 then
				for _, t in p:GetChildren() do
					if t:IsA("Texture") then
						t:Destroy()
					end
				end
				local pierre = PROPS[tenue.croisee or ""] ~= nil
				p.Color, p.Material = pierre and PIERRE or C(58, 16, 20), pierre and M.Slate or M.Plaster
				if nom == "Plafond" and q.Y > 11 and q.Y < 15 then
					local nx, nz = math.max(1, math.round(s.X / 14)), math.max(1, math.round(s.Z / 14))
					for i = 1, nx do
						for k = 1, nz do
							local c = q + V((i - 0.5) / nx * s.X - s.X / 2, -s.Y / 2, (k - 0.5) / nz * s.Z - s.Z / 2)
							if pierre then
								poserPiece("croisee", CFrame.new(c), V(s.X / nx / 14, 1, s.Z / nz / 14), d)
							else -- des caissons de chêne sur fond rouge
								for _, t in { V(s.X / nx, 0.6, 0.9), V(0.9, 0.7, s.Z / nz) } do
									local b = o.bloc(d, t, c + V(t.X > t.Z and 0 or -s.X / nx / 2, -t.Y / 2, t.X > t.Z and -s.Z / nz / 2 or 0), BOIS, M.Wood, "Caisson")
									b.CanCollide, b.CastShadow = false, false
								end
							end
						end
					end
				end
			elseif nom == "Poutre" and not p.CanCollide and q.Y < 14 then
				p:Destroy()
			elseif (p.Material == M.Carpet or p.Material == M.Fabric) and s.Y < 0.2 and q.Y < 1.6 and s.Z > 20 and s.X > 5 and s.X < 6.3 then -- le chemin d'un bout à l'autre
				if p.Material == M.Carpet then
					local nb = math.max(1, math.round(s.Z / 8))
					for k = 1, nb do
						poserPiece("chemin", CFrame.new(q + V(0, 0.03, (k - 0.5) * s.Z / nb - s.Z / 2)), V(1.15, 1, s.Z / nb / 8), d)
					end
				end
				p:Destroy()
			elseif nom == "Marche" then
				p.Color, p.Material = PIERRE:Lerp(Color3.new(), 0.15), M.Slate
			elseif (p.Material == M.Wood or p.Material == M.WoodPlanks) and p.Color.R > 0.24 and nom ~= "Porte" then
				local joue = nom == "Salon" and q.Y > 10.5 and q.Y < 13 and PROPS[tenue.croisee or ""] ~= nil -- les solives de la galerie, sous une voûte : de la pierre aussi
				p.Color, p.Material = joue and PIERRE or BOIS, joue and M.Slate or p.Material
			end
		end
		for _, l in maison.lampes do -- la flamme éclaire sans tout repeindre en orange
			l.teinte = C(255, 188, 122)
			l.lumiere.Color = l.teinte
			l.lumiere.Brightness *= 0.8
		end
	end
	function S.garnir(maison, id, o)
		if id == "backrooms" then
			S.niveau(maison, o)
			return
		end
		if not MURALES[id] or not next(PROPS) or not next(PIECES3D) then
			return
		end
		local d, pans, genes, genres = maison.dossier, {}, {}, {}
		for n, p in d:GetDescendants() do
			if n % 3000 == 0 then
				task.wait()
			end
			if p.Name == "Meuble" and p:IsA("BasePart") and (p.Material == M.Fabric and math.min(p.Size.X, p.Size.Z) < 0.13 and p.Size.X * p.Size.Y < 7 or p.Size.X > 8.5 and p.Size.Y < 0.13) and p.Position.Y > 6 then
				p:Destroy() -- le linge à plat contre le mur, qui passait devant une porte
			elseif p:IsA("BasePart") and p.Position.Y > -1 and p.Position.Y < 28 then
				if id == "chateau" and p.Position.Y < 13 and math.abs(p.Position.X) < 64 and p.Position.Z > -114 and p.Position.Z < 57.5 then -- le sol se détache des murs, et une fenêtre donne sur la nuit
					if p.Name == "Sol" then
						p.Material, p.Color = M.Cobblestone, C(66, 61, 66)
					elseif p.Name == "Vitre" then
						p.Color = C(52, 70, 122)
						for _, q in d:GetChildren() do
							if q:IsA("BasePart") and (q.Name == "Part" or q.Name == "Deco") and (q.Position - p.Position).Magnitude < 3.2 and math.min(q.Size.X, q.Size.Z) < 0.8 then
								q.Color, q.Material = C(52, 48, 54), M.Slate
							end
						end
					end
				end
				local cf, s = p.CFrame, p.Size / 2
				local e = V(math.abs(cf.RightVector.X) * s.X + math.abs(cf.UpVector.X) * s.Y + math.abs(cf.LookVector.X) * s.Z, math.abs(cf.RightVector.Y) * s.X + math.abs(cf.UpVector.Y) * s.Y + math.abs(cf.LookVector.Y) * s.Z, math.abs(cf.RightVector.Z) * s.X + math.abs(cf.UpVector.Z) * s.Y + math.abs(cf.LookVector.Z) * s.Z)
				local nom = p.Name
				if p.CanCollide and nom ~= "Porte" and nom ~= "Armoire" and e.Y > 4 and math.min(e.X, e.Z) < 1.1 and math.max(e.X, e.Z) > 1.4 then -- un mur
					table.insert(pans, { p.Position - e, p.Position + e })
				else
					local large = nom == "Porte" and 1.6 or (nom:find("Trou") or p:FindFirstChildWhichIsA("ProximityPrompt")) and 2.6 or 0
					if large > 0 or p.CanCollide or p.Transparency < 1 then
						local m = V(large, 0, large)
						table.insert(genes, { p.Position - e - m, p.Position + e + m, p.CanCollide, OUVERTURES[nom] or nom == "Toile" or nom == "Volet" })
					end
				end
			end
		end
		local function tuile(p) -- la pièce où il est : 35 studs de côté, deux niveaux
			local q = CONFIG.petit(p)
			return (p.Y > 13 and "e" or "r") .. math.floor((q.X + 42) / 28) .. math.floor((q.Z + 56) / 28)
		end
		for _, m in d:GetChildren() do
			local genre = m:IsA("Model") and CLES[m.Name:gsub("_" .. id .. "$", "")]
			if genre then
				local t = tuile((m:GetAttribute("Repere") or m:GetPivot()).Position)
				genres[t] = genres[t] or genre
			end
		end
		local poses = {}
		local function poser(nom, cf)
			local f = FORMES[nom]
			poses[nom] = (poses[nom] or 0) + 1
			local p = poserPiece(nom, cf * CFrame.new(0, nom == "hub_banniere" and 2.3 or 0, 0), nil, d)
			if not p then
				return
			end
			p.CastShadow = f.Y > 1.5
			if nom ~= "hub_banniere" then
				local b = o.bloc(d, V(f.X - (nom == "lavabo" and 1.8 or 0.6), f.Z, f.Y), Vector3.zero, C(60, 50, 44), M.Wood, "Boite")
				b.CFrame, b.Transparency, b.CastShadow = cf * CFrame.new(0, f.Z / 2, f.Y / 2), 1, false
			end
			local e = V(math.abs(cf.RightVector.X) * f.X + math.abs(cf.LookVector.X) * f.Y, f.Z * 2, math.abs(cf.RightVector.Z) * f.X + math.abs(cf.LookVector.Z) * f.Y) / 2
			local c = cf * V(0, f.Z / 2, f.Y / 2)
			table.insert(genes, { c - e, c + e, true })
			if nom == "cheminee" then -- un vrai feu : c'est lui qu'on voit de la porte
				local feu = o.bloc(d, V(2.6, 0.5, 0.9), Vector3.zero, C(255, 122, 48), M.Neon, "Braise")
				feu.CFrame, feu.CanCollide = cf * CFrame.new(0, 1.1, 1.7), false
				table.insert(maison.lampes, { part = feu, lumiere = o.lumiere(feu, 24, 1.5, C(255, 150, 74)), teinte = C(255, 150, 74) })
			end
		end
		local tourne = PROPS[tenue.poteau or id == "manoir" and "poteau" or ""]
		local function tourner(p) -- un poteau tourné, et de quoi s'y cogner
			local q = o.bloc(d, id == "manoir" and V(1.7, 12, 1.7) or V(2, 12, 2), p + V(0, 6, 0), C(54, 39, 32), M.Wood, "Colonne")
			q.Transparency, q.CastShadow = 1, false
			poserPiece("poteau", CFrame.new(p), nil, d).CastShadow = true
		end
		-- L'architecture : quatre appuis en carré, et ce qu'ils portent. On tourne autour, ils coupent la vue, et la pièce a enfin une échelle.
		local function charpente(centre, murs, genre)
			local clos = 0
			for _, m in murs do
				local l = m[1](13) or m[1](-13)
				clos += l and l > 17 and 1 or 0
			end
			if clos < 2 then -- le grand salon, ouvert sur l'entrée, a ses colonnes aussi
				return
			end
			local function place(x, z)
				local p = centre + V(x, 0, z)
				for _, g in genes do
					if g[3] and g[1].X < p.X + 3.4 and g[2].X > p.X - 3.4 and g[1].Z < p.Z + 3.4 and g[2].Z > p.Z - 3.4 and g[1].Y < p.Y + 11 and g[2].Y > p.Y + 0.4 then
						return false
					end
				end
				return true
			end
			local rx, rz, mieux = 12.5, 12.5, -1
			for _, a in { 12.5, 11.5, 13.5, 10 } do
				for _, b in { 12.5, 11.5, 13.5, 10 } do
					local n = 0
					for _, i in { -1, 1 } do
						for _, j in { -1, 1 } do
							n += place(i * a, j * b) and 1 or 0
						end
					end
					if n > mieux then
						rx, rz, mieux = a, b, n
					end
				end
			end
			if clos > 2 then -- une pièce fermée reste vide au milieu : ni colonnes, ni poutres, juste son tapis et son sujet (demande du créateur : « trop chaotique »)
				mieux = 0
			elseif mieux < 2 then
				return
			end
			local bois, pierre = TRI.manoir.bois, C(96, 92, 100)
			local function part(taille, p, rond)
				local q = o.bloc(d, taille, Vector3.zero, id == "manoir" and bois or pierre, id == "manoir" and M.Wood or M.Slate, "Colonne", rond and Enum.PartType.Cylinder or nil)
				q.CFrame = CFrame.new(p) * (rond and CFrame.Angles(0, 0, math.pi / 2) or CFrame.identity)
				q.CastShadow = taille.Magnitude > 8
				return q
			end
			for _, i in { -1, 1 } do
				for _, j in { -1, 1 } do
					local p = centre + V(i * rx, 0, j * rz)
					if mieux > 0 and place(i * rx, j * rz) then
						if tourne then
							tourner(p)
						else
							if id == "manoir" then
								part(V(1.5, 12, 1.5), p + V(0, 6, 0))
							else
								part(V(12, 1.9, 1.9), p + V(0, 6, 0), true)
							end
							part(V(2.3, 1.1, 2.3), p + V(0, 0.55, 0))
							part(V(2.5, 0.5, 2.5), p + V(0, 1.2, 0))
							part(V(2.2, 0.5, 2.2), p + V(0, 10.6, 0))
							part(V(2.9, 0.7, 2.9), p + V(0, 11.1, 0))
						end
						table.insert(genes, { p - V(1.3, 0, 1.3), p + V(1.3, 12, 1.3), true })
					end
				end
				if mieux == 0 then
					continue
				elseif id == "manoir" then
					part(V(41, 1, 1.2), centre + V(0, 11.6, i * rz)).CanCollide = false
					part(V(1, 0.8, 41), centre + V(i * rx, 11.7, 0)).CanCollide = false
				else
					poserPiece("arc", CFrame.new(centre + V(0, 12.7, i * rz)), V(rx * 2 / 25.2, 0.7, 1), d) -- son repère est en haut
				end
			end
			if id == "manoir" and genre == "bain" and #workspace:GetPartBoundsInBox(CFrame.new(centre + V(0, 3, 0)), V(11, 4, 11)) == 0 then -- un grand bain de pierre, sous le lustre
				for _, q in { { 1.5, 10, 0, C(120, 116, 110), M.Marble }, { 0.4, 10.8, 1.3, C(146, 140, 130), M.Marble }, { 0.12, 8.8, 1.62, C(58, 92, 96), M.Glass } } do
					local p = o.bloc(d, V(q[1], q[2], q[2]), Vector3.zero, q[4], q[5], "Bassin", Enum.PartType.Cylinder)
					p.CFrame, p.Reflectance = CFrame.new(centre + V(0, q[3] + q[1] / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2), q[5] == M.Glass and 0.25 or 0
				end
				table.insert(genes, { centre - V(5.4, 0, 5.4), centre + V(5.4, 2, 5.4), true })
			end
			if id == "manoir" and genre ~= "bain" and genre ~= "cuisine" and genre ~= "buanderie" then
				poserPiece("tapis", CFrame.new(centre + V(0, 0.05, 0)), V((rx * 2 - 2.6) / 12, 0.6, (rz * 2 - 2.6) / 8), d)
			elseif id == "chateau" and genre ~= "bain" and genre ~= "cuisine" and genre ~= "buanderie" then
				for k, teinte in maison.plan == "cloitre" and { C(132, 98, 44), C(24, 28, 60), C(132, 98, 44), C(30, 36, 74) } or { C(132, 98, 44), C(62, 12, 18), C(132, 98, 44), C(84, 16, 22) } do -- un tapis de nuit, deux filets d'or, comme celui de la nef
					local marge = ({ 0, 0.6, 2.2, 2.5 })[k]
					local t = o.bloc(d, V(rx * 2 - 3 - marge * 2, 0.06 + k * 0.02, rz * 2 - 3 - marge * 2), centre + V(0, 0.03, 0), teinte, M.Carpet, "TapisDeSalle")
					t.CanCollide, t.CastShadow = false, false
				end
			end
		end
		if id == "chateau" and PROPS[tenue.enduit or ""] then
			S.empierrer(maison, o)
		elseif tenue.enduit and PROPS[tenue.enduit] then -- les murs du couloir, restés en planches : le même papier, les mêmes boiseries, des deux côtés
			local faits = {}
			for _, p in d:GetChildren() do
				if p.Name == "Garniture" and p:IsA("BasePart") and p.Material == M.Neon then
					p.Color = C(226, 164, 96) -- un abat-jour, pas un cube blanc
				elseif p.Name == "Sculpte" and p:IsA("BasePart") and p.Size.Y > 5 and math.min(p.Size.X, p.Size.Z) < 0.2 then
					table.insert(faits, p)
				end
			end
			for _, p in d:GetChildren() do
				local q, s = p:IsA("BasePart") and p.Name == "Mur" and p.Transparency < 1 and p.Position, p:IsA("BasePart") and p.Size
				if q and q.Y > 1 and q.Y < 26 and math.min(s.X, s.Z) < 1.3 and math.max(s.X, s.Z) > 1.5 and s.Y > 2 and math.abs(q.X) < 62 and q.Z > -110 and q.Z < 55 then
					for _, sens in { -1, 1 } do
						local n = s.X > s.Z and V(0, 0, sens) or V(sens, 0, 0)
						local long, deja = math.max(s.X, s.Z), false
						local cf = CFrame.lookAlong(q + n * (math.min(s.X, s.Z) / 2 + 0.03) - V(0, s.Y / 2, 0), -n)
						for _, f in faits do
							local l = cf:PointToObjectSpace(f.Position)
							deja = deja or math.abs(l.Z) < 0.5 and math.abs(l.X) < (long + math.max(f.Size.X, f.Size.Z)) / 2 - 0.5 and l.Y > 0 and l.Y < s.Y
						end
						if not deja and s.Y > 6 then
							poserPiece("enduit", cf * CFrame.new(0, 3.55, 0), V(long / 9.333, (s.Y - 3.55) / 9.4, 1), d)
							local nb = math.max(1, math.round(long / 4.667))
							for k = 1, nb do
								poserPiece("lambris", cf * CFrame.new((k - 0.5) * long / nb - long / 2, 0, 0.14), V(long / nb / 4.667, 1, 1), d)
							end
						elseif not deja then
							poserPiece("linteau", cf, V(long / 8.2, s.Y / 3.4, 1), d)
						end
					end
				end
			end
		end
		if tourne and id == "manoir" and maison.plan ~= "reception" then -- le plafond : à caissons bleus au séjour, crème et lisse à la bibliothèque
			local caissons = maison.plan == "sejour"
			for _, p in d:GetChildren() do
				if p.Name == "Plafond" and p:IsA("BasePart") and p.Position.Y > 11 and p.Position.Y < 15 and p.Size.X * p.Size.Z > 60 then
					p.Color, p.Material = caissons and C(74, 88, 104) or C(146, 130, 100), M.Plaster
					for _, t in p:GetChildren() do
						if t:IsA("Texture") then
							t:Destroy()
						end
					end
					local bas, s = p.Position - V(0, p.Size.Y / 2 + 0.25, 0), p.Size
					for axe, l in caissons and { s.X, s.Z } or {} do
						local autre, nb = axe == 1 and s.Z or s.X, math.max(1, math.round(l / 10.5))
						for k = 0, nb do
							local q = o.bloc(d, axe == 1 and V(0.8, 0.5, autre) or V(autre, 0.62, 0.8), bas + (axe == 1 and V((k / nb - 0.5) * l, 0, 0) or V(0, 0, (k / nb - 0.5) * l)), C(52, 30, 21), M.Wood, "Caisson")
							q.CanCollide, q.CastShadow = false, false
						end
					end
				end
			end
		end
		if id ~= "backrooms" and maison.plan ~= "colonnes" then -- sous la galerie du grand salon : une colonnade, et de longs tapis derrière elle
			for _, x in { -57, -42, -21, -10, 10 } do
				local p = V(x, 1, 24)
				local place = true
				for _, g in genes do
					place = place and not (g[3] and g[1].X < p.X + 2 and g[2].X > p.X - 2 and g[1].Z < p.Z + 2 and g[2].Z > p.Z - 2 and g[1].Y < 11 and g[2].Y > 1.5)
				end
				if place and tourne then
					tourner(p)
				end
				for _, q in place and not tourne and (id == "manoir" and { { 1.5, 12, 6 }, { 2.3, 1.1, 0.55 }, { 2.5, 0.5, 1.2 }, { 2.2, 0.5, 10.6 }, { 2.9, 0.7, 11.1 } } or { { 1.9, 12, 6 }, { 2.7, 1.1, 0.55 }, { 2.6, 0.9, 11.2 } }) or {} do
					local c = o.bloc(d, V(q[1], q[2], q[1]), p + V(0, q[3], 0), id == "manoir" and TRI.manoir.bois or C(96, 92, 100), id == "manoir" and M.Wood or M.Slate, "Colonne")
					c.CastShadow = q[2] > 8
				end
				if place then
					table.insert(genes, { p - V(1.3, 0, 1.3), p + V(1.3, 12, 1.3), true })
				end
			end
		end
		local total, tous, tousPans = 0, genes, pans
		for _, y in { 1, 14 } do
			for _, x0 in { -28, 0, 28 } do
				for _, z0 in { -42, -14, 14, 42 } do -- le vrai milieu des pièces, dans la maison agrandie
					local centre = z0 == 42 and V(CONFIG.large(V(x0, 0, 0)).X, y, 35) or CONFIG.large(V(x0, y, z0)) -- la rangée de l'entrée ne s'étire que d'un côté
					local x, z = centre.X, centre.Z
					local genre = genres[tuile(centre)]
					local motifs, n, murs = MURALES[id][genre or "salon"], 0, {}
					if x == 0 then -- une pause toutes les trois pièces
						task.wait()
					end
					genes, pans = {}, {} -- seulement ce qui est dans la pièce : tout relire figerait le serveur
					for vers, L in { [genes] = tous, [pans] = tousPans } do
						for _, g in L do
							if g[1].X < x + 25 and g[2].X > x - 25 and g[1].Z < z + 25 and g[2].Z > z - 25 and g[1].Y < y + 14 and g[2].Y > y - 1 then
								table.insert(vers, g)
							end
						end
					end
					if y > 13 then -- à l'étage, les pièces sont plus étroites : derrière leur mur, il n'y a que le toit
						centre = V(math.sign(x) * 31, y, centre.Z)
					end
					for k = 0, 3 do
						local dehors = V(math.round(math.cos(k * math.pi / 2)), 0, math.round(math.sin(k * math.pi / 2))) -- vers le mur
						local le = V(-dehors.Z, 0, dehors.X)
						local function face(u) -- le mur en face, à cette abscisse : sa distance
							local p, mieux = centre + le * u + V(0, 4, 0), nil
							for _, q in pans do
								local a, b = q[1], q[2]
								if a.Y < p.Y and b.Y > p.Y + 3 then
									local l = dehors.X ~= 0 and p.Z > a.Z and p.Z < b.Z or dehors.Z ~= 0 and p.X > a.X and p.X < b.X
									local loin = l and math.min((a - p):Dot(dehors), (b - p):Dot(dehors))
									if loin and loin > 5 and loin < 24 and (not mieux or loin < mieux) then
										mieux = loin
									end
								end
							end
							return mieux
						end
						local function vide(u, w, loin, f) -- rien dans ce volume, ni devant
							local m = centre + le * u + dehors * loin
							for _, z in { { 0.55, f.Y + 0.4, 0.5, f.Z }, { 0.55, f.Y + 3.6, 0.5, 5 } } do
								local a, b = m + le * (w / 2) - dehors * z[1], m - le * (w / 2) - dehors * z[2]
								local bas, haut = a:Min(b) + V(0, z[3], 0), a:Max(b) + V(0, z[4], 0)
								for _, g in genes do
									if (z[2] < f.Y + 1 or g[3]) and g[1].X < haut.X and g[2].X > bas.X and g[1].Z < haut.Z and g[2].Z > bas.Z and g[1].Y < haut.Y and g[2].Y > bas.Y then
										return false
									end
								end
							end
							local l, c = derriere(m, le, dehors, w, f)
							for _, g in genes do -- une fenêtre ou un tableau derrière un grand meuble
								if g[4] and g[1].X < c.X and g[2].X > l.X and g[1].Z < c.Z and g[2].Z > l.Z and g[1].Y < c.Y and g[2].Y > l.Y then
									return false
								end
							end
							return true
						end
						table.insert(murs, { face, vide, dehors, le })
					end
					if y < 13 and x ~= 0 then
						charpente(centre, murs, genre)
					end
					for tour = 1, #motifs * 2 do
						local motif = motifs[(tour - 1) % #motifs + 1]
						local suite = motif[1] == "suite"
						local f = FORMES[motif[suite and 2 or 3]]
						local g = FORMES[motif[2]]
						local boite = suite and f or V(f.X, math.max(f.Y, g.Y), math.max(f.Z, g.Z))
						local mieux
						for i, m in murs do
							do
								local debut, loin
								for u = -20.5, 21, 0.5 do
									local l = u <= 20.5 and m[1](u)
									local bon = l and (not loin or math.abs(l - loin) < 0.2) and m[2](u, 0.5, l, boite)
									if bon and not debut then
										debut, loin = u, l
									elseif debut and not bon then
										local long = u - 0.5 - debut
										if not mieux or long > mieux[2] then
											mieux = { i, long, debut + long / 2, loin }
										end
										debut, loin = nil, nil
									end
								end
							end
						end
						local nb = mieux and (suite and math.min(motif[3], math.floor(mieux[2] / f.X)) or mieux[2] >= f.X + g.X * 2 and 3 or mieux[2] >= f.X and 1) or 0
						local quoi = suite and motif[2] or motif[3]
						if (poses[quoi] or 0) + (suite and nb or 1) > (maison.plan == "bibliotheque" and quoi == "bibliotheque" and 24 or PAR_MAISON[quoi] or 99) or not suite and (poses[motif[2]] or 0) + 2 > (PAR_MAISON[motif[2]] or 99) then
							nb = 0
						end
						if nb > 0 and (nb > 1 or not suite or motif[3] == 1 or f.X > 6) and total < 34 then
							local m = murs[mieux[1]]
							local pied = centre + m[4] * mieux[3] + m[3] * (mieux[4] - 0.5)
							local cf = CFrame.lookAlong(pied, m[3]) -- l'avant de l'objet (+Z) vers la pièce
							for q = 1, nb do
								local dx = suite and (q - (nb + 1) / 2) * f.X or nb == 3 and (q - 2) * (f.X + g.X) / 2 or 0
								poser(suite and motif[2] or (nb == 1 or q == 2) and motif[3] or motif[2], cf * CFrame.new(dx, 0, 0))
							end
							total += nb
							n += 1
							if n == 1 then -- un seul mur meublé, les autres nus
								break
							end
						end
					end
				end
			end
		end
		return total
	end
	-- 4. Les voix du lieu : on reconnaît une pièce les yeux fermés. Un meuble remplacé perd le bruit de l'ancien ; ici, chacun reçoit le sien.
	-- Les tableaux, quand tous les murs sont montés : chaque œuvre une seule fois, aussi loin que possible des autres (CONFIG.Murs). Le reste des murs reste nu.
	local PAROIS = { Mur = true, PapierPeint = true, Lambris = true, Plinthe = true, Tableau = true, Boite = true, Sol = true, Plafond = true }
	local FRONTON = { dante_1 = 0.62 } -- la lampe passe au-dessus de ce qui dépasse en haut du cadre
	local function toile(cf, nom, l, o, d, modele) -- cf : le mur, au milieu de la toile, l'avant vers -Z. modele : 1, le cadre riche ; 2, le sobre
		local q = CONFIG.Tableaux[nom]
		local h, e, avis = l / q[2], l / (q[3] or l), not q[3]
		local function plaque(large, haut, epaisseur, sortie, couleur, matiere)
			local t = o.bloc(d, V(large, haut, epaisseur), Vector3.zero, couleur, matiere, "Toile")
			t.CFrame, t.CanCollide, t.CanTouch, t.CastShadow = cf * CFrame.new(0, 0, epaisseur / 2 - sortie), false, false, false
			t:SetAttribute("Fini", true)
			return t
		end
		local fond = plaque(l, h, 0.1, avis and 0.1 or 0.14, C(30, 24, 22), M.SmoothPlastic)
		local g, image = Instance.new("SurfaceGui"), Instance.new("ImageLabel")
		g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Brightness, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 90, 0.45, 1.6, 90
		image.Size, image.BackgroundTransparency, image.Image = UDim2.fromScale(1, 1), 1, "rbxassetid://" .. q[1]
		image.Parent, g.Parent = g, fond
		if avis then
			return
		end
		local cadre = poserPiece("cadre_" .. nom .. "_" .. modele, cf * CFrame.Angles(0, math.pi, 0), V(e, e, e), d)
		if cadre then
			cadre.Name, cadre.Anchored, cadre.CanCollide, cadre.CanQuery, cadre.CanTouch, cadre.CastShadow = "Toile", true, false, false, false, false
			cadre:SetAttribute("Fini", true)
		else -- sans le lot : trois plaques
			plaque(l + 0.95, h + 0.95, 0.06, 0.06, C(62, 40, 26), M.Wood)
			plaque(l + 0.62, h + 0.62, 0.08, 0.08, C(150, 112, 52), M.Metal)
		end
		local plaquette = plaque(1.62 * e, 0.26 * e, 0.02, 0.66 * e, C(176, 138, 74), M.Metal)
		plaquette.CFrame *= CFrame.new(0, -h / 2 - 0.57 * e, 0)
		local gp, mot = Instance.new("SurfaceGui"), Instance.new("TextLabel")
		gp.Face, gp.SizingMode, gp.PixelsPerStud, gp.LightInfluence, gp.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 120, 0.7, 14
		mot.Size, mot.BackgroundTransparency, mot.TextScaled, mot.TextColor3, mot.Font, mot.Text = UDim2.fromScale(1, 1), 1, true, C(38, 24, 14), Enum.Font.Garamond, q[4]
		mot.Parent, gp.Parent = gp, plaquette
		-- La lampe du tableau : un tube chaud, sa lumière tombe sur la toile.
		local tube = plaque(l * 0.44, 0.07, 0.07, 1.33 * e, C(255, 214, 150), M.Neon)
		tube.CFrame *= CFrame.new(0, h / 2 + (0.88 + (FRONTON[nom .. "_" .. modele] or 0)) * e, 0)
		return tube, o.lumiere(tube, 9.5 * math.max(e, 1), 1.15, C(255, 206, 142))
	end
	S.toile = toile
	function S.accrocher(maison, id, o)
		local d, rng, places = maison.dossier, Random.new(), {}
		for _, p in d:GetChildren() do
			if p.Name == "Tableau" and p:IsA("BasePart") then
				table.insert(places, p.CFrame)
				p:Destroy()
			end
		end
		for _, m in CONFIG.Murs[id] and maison.murs or {} do -- et, en plus des emplacements prévus, tout pan de mur plein du rez-de-chaussée
			for _, x in typeof(m[4]) == "number" and { 0, 6.5, -6.5, 8.5, -8.5 } or {} do
				table.insert(places, CFrame.lookAlong(V(m[1].X, 7.7, m[1].Z) + m[2] * 0.7 + (m[3] and V(x, 0, 0) or V(0, 0, x)), m[2]))
			end
		end
		rng:Shuffle(places)
		table.sort(places, function(a, b) -- le rez-de-chaussée d'abord : c'est là qu'on passe
			return a.Y < 13 and b.Y > 13
		end)
		-- Il faut un mur derrière, du recul pour la voir, et rien d'autre d'accroché au même endroit. Seule une bannière lui cède la place.
		local fixes, carreaux = {}, {} -- et pas de chef-d'œuvre sur le carrelage d'une salle de bains
		for _, p in d:GetDescendants() do
			if p.Name == "PapierPeint" and p:IsA("BasePart") and p.Material == M.CeramicTiles then
				table.insert(carreaux, p)
			end
			if p:IsA("BasePart") and not PAROIS[p.Name] and p.Transparency < 1 and (p.Size.Magnitude < 11 or OUVERTURES[p.Name]) then
				table.insert(fixes, p)
			end
		end
		local function convient(cf, l, h, avis)
			for _, p in avis and {} or carreaux do
				local e = p.CFrame:PointToObjectSpace(cf.Position)
				if math.abs(e.X) < p.Size.X / 2 + 1.5 and math.abs(e.Y) < p.Size.Y / 2 and math.abs(e.Z) < p.Size.Z / 2 + 1.5 then
					return false
				end
			end
			for _, z in { -4, -7 } do
				if not maison.libre((cf * CFrame.new(0, -2, z)).Position, V(3, 3, 3)) then
					return false
				end
			end
			for _, x in { -l / 2, 0, l / 2 } do
				if maison.libre((cf * CFrame.new(x, 0, 1)).Position, V(0.5, 0.5, 0.5)) then
					return false
				end
			end
			local bannieres = {}
			for _, p in fixes do
				if p.Parent and (p.Position - cf.Position).Magnitude < 9 + p.Size.Magnitude / 2 then
					local e, t = cf:PointToObjectSpace(p.Position), cf:VectorToObjectSpace(p.CFrame:VectorToWorldSpace(p.Size))
					if math.abs(e.X) < (l + math.abs(t.X)) / 2 and math.abs(e.Y) < (h + math.abs(t.Y)) / 2 and e.Z > -7 - math.abs(t.Z) / 2 and e.Z < (OUVERTURES[p.Name] and 2 or 0.4) then
						if p.Name ~= "Banniere" then
							return false
						end
						table.insert(bannieres, p)
					end
				end
			end
			return true, bannieres
		end
		local pris = {}
		for _, nom in CONFIG.Murs[id] or {} do
			local q = CONFIG.Tableaux[nom]
			-- La taille se tire au sort, et rétrécit si aucun mur n'est assez large. Un grand format a le plus souvent son cadre riche, un petit toujours le sobre.
			for _, e in q[1] == 0 and {} or q[3] and (rng:NextNumber() < 0.65 and { 1, 0.8, 0.64 } or { 0.78, 0.64 }) or { 1 } do
				local l = (q[3] or 2.3) * e
				local h, marge = l / q[2], q[3] and 2 * e or 0.3
				local choix, mieux, retirer = nil, 9, nil
				for _, cf in places do
					local loin = q[3] and 28 or 20 -- au-delà, s'éloigner ne compte plus
					for _, autre in pris do
						loin = math.min(loin, (autre - cf.Position).Magnitude)
					end
					if loin > mieux then
						local bon, b = convient(cf, l + marge, h + marge * 1.2, not q[3])
						if bon then
							choix, mieux, retirer = cf, loin, b
						end
					end
				end
				if choix then
					table.insert(pris, choix.Position)
					for _, b in #retirer > 0 and d:GetChildren() or {} do
						if b.Name == "Banniere" and (b.Position - choix.Position).Magnitude < 5.5 then
							b:Destroy()
						end
					end
					local tube, lumiere = toile(choix * CFrame.new(0, 0, 0.13), nom, l, o, d, e == 1 and rng:NextNumber() < 0.7 and 1 or 2)
					if tube then
						table.insert(maison.lampes, { part = tube, lumiere = lumiere, teinte = C(255, 206, 142) })
					end
					break
				end
			end
		end
	end
	function S.sonner(maison, id)
		local d, v = maison.dossier, CONFIG.Voix[id]
		if not v then
			return
		end
		for _, s in d:GetDescendants() do -- les anciennes voix du manoir
			if s:IsA("Sound") then
				s:Destroy()
			end
		end
		local courant, heures = {}, {}
		local function voix(parent, q)
			if not parent then
				return
			end
			local s = Instance.new("Sound")
			s.Name, s.SoundId, s.Looped, s.Volume, s.PlaybackSpeed = "Voix", "rbxassetid://" .. q[1], true, q[2], (q[4] or 1) * (0.97 + math.random() * 0.06)
			s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = Enum.RollOffMode.InverseTapered, 4, q[3], parent
			s.TimePosition = math.random() * 4 -- deux horloges ne battent jamais ensemble
			s:Play()
			if q.courant then
				table.insert(courant, s)
			end
		end
		local vus = {}
		for _, m in d:GetChildren() do
			local nom = m:IsA("Model") and m.Name:gsub("_" .. id .. "$", "")
			local q = nom and v.meubles[nom]
			if q then
				vus[nom] = (vus[nom] or 0) + 1
				if vus[nom] % (q.une or 1) == 0 then
					voix(m:FindFirstChildWhichIsA("BasePart"), q)
				end
				if nom:sub(1, 7) == "Horloge" and #heures < 2 then
					table.insert(heures, m:FindFirstChildWhichIsA("BasePart"))
				end
			end
		end
		for k, l in v.lampes and maison.lampes or {} do
			if k % v.lampes.une == 1 then
				voix(l.part, v.lampes)
			end
		end
		d:GetAttributeChangedSignal("Noir"):Connect(function() -- courant coupé : les moteurs se taisent, et ce silence s'entend
			for _, s in courant do
				s.Playing = d:GetAttribute("Noir") ~= true
			end
		end)
		local sonne = false
		local suivi = o.tableau:GetAttributeChangedSignal("Reste"):Connect(function() -- dernière minute : pas de message, la maison sonne l'heure (ou son courant faiblit)
			if sonne or o.tableau:GetAttribute("Reste") ~= 60 then
				return
			end
			sonne = true
			for _, p in v.glas and (#heures > 0 and heures or { maison.lampes[1] and maison.lampes[1].part }) or {} do
				local s = Instance.new("Sound")
				s.Name, s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = "Glas", "rbxassetid://" .. v.glas[1], v.glas[2], v.glas[4] or 1, 20, v.glas[3], p
				s:Play()
				game:GetService("Debris"):AddItem(s, 30)
			end
			for _, s in v.glas and {} or courant do
				s.PlaybackSpeed *= 0.72
			end
		end)
		d.Destroying:Connect(function()
			suivi:Disconnect()
		end)
	end
	-- 5. Ceux du hall parlent : une bulle, un couinement par syllabe. Et la voiture du cerf, dans la rue.
	-- La nuit de cette équipe : la moyenne de leurs victoires de suite, plus un. Rend la nuit et ce qu'elle rapporte.
	function S.nuit(joueurs)
		local somme = 0
		for _, j in joueurs do
			somme += j:GetAttribute("Nuits") or 0
		end
		local nuit = 1 + (#joueurs > 0 and somme // #joueurs or 0)
		o.tableau:SetAttribute("Nuit", nuit)
		return nuit, 1 + CONFIG.Nuits.bonus * math.min(nuit - 1, CONFIG.Nuits.max)
	end
	-- Une fois le butin caché : la boîte à musique, dans un coin que le butin n'a pas pris. Un leurre : le chasseur vient l'écouter.
	function S.nocturne(m, lieux, P, outils)
		local R, V, M = CONFIG.Berceuse, Vector3.new, Enum.Material
		if #lieux == 0 then
			return
		end
		local ici, modele = table.remove(lieux, math.random(#lieux)), Instance.new("Model")
		modele.Name, modele.Parent = "BoiteMusique", m.maison.dossier
		local sol = workspace:Raycast(ici + V(0, 1.5, 0), V(0, -12, 0), CONFIG.rayon())
		local base = CFrame.new(sol and sol.Position or ici) * CFrame.Angles(0, math.random() * 6, 0)
		local function piece(taille, cf, couleur, matiere, forme)
			local p = Instance.new("Part")
			p.Name, p.Size, p.Color, p.Material, p.Shape = "Berceuse", taille, couleur, matiere, forme or Enum.PartType.Block
			p.Anchored, p.CanCollide, p.CanTouch, p.CFrame, p.Parent = true, false, false, base * cf, modele
			return p
		end
		local BOIS, OR = Color3.fromRGB(74, 40, 30), Color3.fromRGB(196, 152, 70)
		local caisse = piece(V(1.5, 0.7, 1.05), CFrame.new(0, 0.42, 0), BOIS, M.Wood)
		piece(V(1.62, 0.12, 1.17), CFrame.new(0, 0.06, 0), OR, M.Metal)
		piece(V(1.62, 0.1, 1.17), CFrame.new(0, 1.12, 0.52) * CFrame.Angles(math.rad(-68), 0, 0), BOIS, M.Wood) -- le couvercle, ouvert
		piece(V(0.9, 0.26, 0.26), CFrame.new(0, 0.82, 0), OR, M.Metal, Enum.PartType.Cylinder)
		local tourne = piece(V(0.12, 0.5, 0.12), CFrame.new(0.92, 0.6, 0), OR, M.Metal)
		piece(V(0.36, 0.1, 0.1), CFrame.new(0.86, 0.42, 0), OR, M.Metal)
		local lueur = Instance.new("PointLight")
		lueur.Color, lueur.Range, lueur.Brightness, lueur.Shadows, lueur.Parent = Color3.fromRGB(255, 196, 120), 9, 0.7, false, caisse
		local cle = Instance.new("ProximityPrompt")
		cle.ObjectText, cle.ActionText, cle.Style, cle.HoldDuration = "Boîte à musique", "La remonter", Enum.ProximityPromptStyle.Custom, R.remonter
		cle.MaxActivationDistance, cle.RequiresLineOfSight, cle.Parent = 7, false, caisse
		local reste, occupe = R.tours, false
		local function encore()
			return outils.manche() == m and not m.finie
		end
		cle.Triggered:Connect(function(joueur)
			if occupe or reste <= 0 or not encore() or m.intrus[joueur] ~= "actif" then
				return
			end
			occupe, cle.Enabled = true, false
			reste -= 1
			local air = Instance.new("Sound")
			air.Name, air.SoundId, air.Volume, air.RollOffMinDistance, air.RollOffMaxDistance, air.Parent = "Air", "rbxassetid://" .. CONFIG.Effets.berceuse, 1.1, 12, R.ouie, caisse
			if CONFIG.Effets.berceuse > 0 then
				air:Play()
			end
			local fin, appel, charme = os.clock() + R.duree, 0, false
			while os.clock() < fin and encore() do
				tourne.CFrame *= CFrame.Angles(0.35, 0, 0)
				local h = m.proprio and m.proprio.Character and m.proprio.Character:FindFirstChild("HumanoidRootPart")
				if h and os.clock() > appel then
					appel = os.clock() + 2.5
					outils.effetClient:FireClient(m.proprio, "leurre", caisse.Position) -- le bot vient, un joueur voit d'où ça sonne
				end
				if h and not charme and type(m.proprio) == "table" and not m.alarme and os.clock() > m.reveil and (h.Position - caisse.Position).Magnitude < R.charme then
					charme, m.sonne = true, fin -- il s'arrête devant, et il écoute jusqu'à la dernière note
					outils.vitesseProprio()
					task.delay(fin - os.clock() + 0.05, function()
						if encore() then
							outils.vitesseProprio()
						end
					end)
				end
				task.wait(0.1)
			end
			air:Destroy()
			if not encore() then
				return
			end
			lueur.Enabled = reste > 0
			task.wait(R.repos)
			occupe, cle.Enabled = false, reste > 0
		end)
	end
	function S.animer(decor, effetClient, jouerSon)
		local function invite(part, objet, action, portee)
			local p = Instance.new("ProximityPrompt")
			p.ObjectText, p.ActionText, p.Style = objet, action, Enum.ProximityPromptStyle.Custom
			p.MaxActivationDistance, p.RequiresLineOfSight, p.Parent = portee, false, part
			return p
		end
		local function emettre(part, id, volume, vitesse, portee)
			local s = Instance.new("Sound")
			s.SoundId, s.Volume, s.PlaybackSpeed, s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = "rbxassetid://" .. id, volume, vitesse, 6, portee or 60, part
			s:Play()
			game:GetService("Debris"):AddItem(s, 8)
		end
		local function bulle(part, hauteur)
			local g, t = Instance.new("BillboardGui"), Instance.new("TextLabel")
			g.Name, g.Size, g.StudsOffsetWorldSpace, g.MaxDistance, g.LightInfluence, g.Enabled = "Bulle", UDim2.fromOffset(290, 120), Vector3.new(0, hauteur, 0), 40, 0, false
			t.AnchorPoint, t.Position, t.Size, t.AutomaticSize = Vector2.new(0.5, 1), UDim2.fromScale(0.5, 1), UDim2.new(), Enum.AutomaticSize.XY
			t.BackgroundColor3, t.BackgroundTransparency, t.TextColor3, t.TextSize = Color3.fromRGB(16, 19, 26), 0.15, Color3.fromRGB(239, 230, 210), 19
			t.FontFace, t.TextWrapped, t.Text = Font.fromEnum(Enum.Font.SpecialElite), true, ""
			local marge, limite, coin = Instance.new("UIPadding"), Instance.new("UISizeConstraint"), Instance.new("UICorner")
			marge.PaddingLeft, marge.PaddingRight, marge.PaddingTop, marge.PaddingBottom, marge.Parent = UDim.new(0, 12), UDim.new(0, 12), UDim.new(0, 8), UDim.new(0, 8), t
			limite.MaxSize, limite.Parent = Vector2.new(280, 120), t
			coin.CornerRadius, coin.Parent = UDim.new(0, 8), t
			t.Parent, g.Parent = g, part
			return function(phrase, syllabe) -- mot à mot ; rend la main quand la bulle s'efface
				t.Text, t.MaxVisibleGraphemes, g.Enabled = phrase, 0, true
				local n = utf8.len(phrase) or #phrase
				for k = 1, n + 2, 3 do
					t.MaxVisibleGraphemes = math.min(k + 2, n)
					if syllabe and k % 2 == 1 then
						syllabe()
					end
					task.wait(0.07)
				end
				task.wait(1.6 + n * 0.035)
				g.Enabled = false
			end
		end
		local function habiter(part, def, hauteur, dire) -- une phrase à la fois, dans l'ordre
			local dit, occupe, k = bulle(part, hauteur), false, 0
			local function parler(joueur)
				if occupe then
					return
				end
				occupe = true
				k = k % #def + 1
				local phrase = def[k]
				dire(dit, phrase, function(t)
					return (t:gsub("{nom}", function()
						return joueur.DisplayName
					end))
				end, joueur)
				occupe = false
			end
			invite(part, def.nom, def.action or "Parler", 9).Triggered:Connect(parler)
		end
		for _, m in decor:GetDescendants() do
			local id = m:IsA("Model") and m:GetAttribute("Pnj")
			local def, tete = id and CONFIG.Pnj[id], m:IsA("Model") and m:FindFirstChild("Head")
			if not (def and tete) then
				continue
			end
			habiter(tete, def, 2.6, function(dit, phrase, nommer)
				dit(nommer(phrase), function()
					emettre(tete, 9125994570, 0.16, def.ton * (1.25 + math.random() * 0.4), 34)
				end)
			end)
		end
		-- Le break du cerf, dans la rue : un leurre pour toute l'équipe, à condition de ne pas rester à côté.
		local auto, regle, libre = decor:FindFirstChild("Voiture", true), CONFIG.Break, 0
		if not auto then
			return
		end
		local klaxon = invite(auto, "Le break du cerf", "Secouer la voiture", 10)
		klaxon.HoldDuration = 0.6
		klaxon.Triggered:Connect(function(joueur)
			local m = o.manche()
			if not (m and not m.finie and m.intrus[joueur] == "actif") or os.clock() < libre then
				return
			end
			libre = os.clock() + regle.repos
			klaxon.Enabled = false
			task.delay(regle.repos, function()
				klaxon.Enabled = true
			end)
			task.wait(regle.attente)
			for _ = 1, regle.coups do
				if o.manche() ~= m or m.finie then
					return
				end
				emettre(auto, 9114402481, 1.3, 0.9, 260)
				if m.proprio then
					effetClient:FireClient(m.proprio, "leurre", auto.Position)
				end
				task.wait(0.9)
			end
		end)
	end
	return S
end
