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

	local function partir(joueurs, options, donnees)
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
		if d.file == true then
			joueur:SetAttribute("EnFile", true)
		end
	end
	return S
end
