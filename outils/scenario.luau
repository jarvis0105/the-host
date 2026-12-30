CONFIG.Intro, CONFIG.Conseils = 0, true -- ni roulette ni transformation ici ; l'arrivée ancrée a son propre contrôle (test_depart.mjs)
local poser_ = Partie.poser
Partie.poser = function(j, cf) teleporter(j, cf) end

Partie.plans.deriver = function() end -- ses boucles sans fin prendraient tout le temps du simulateur ; test_derive.mjs les joue
local function perso(j, p)
	local c = creer("Model") c.Name = j.Name
	local h = creer("Part") h.Name, h.Size, h.CFrame = "HumanoidRootPart", V(2, 2, 1), CFrame.new(p or V(0, 4, 156))
	h.AssemblyLinearVelocity = Vector3.zero h.Anchored = false
	h.Parent = c
	local t = creer("Part") t.Name, t.CFrame = "Head", h.CFrame t.Parent = c
	local hu = creer("Humanoid") hu.Name = "Humanoid" hu.Parent = c
	local dg = creer("Folder") dg.Name = "Deguisement" dg.Parent = c
	local co = creer("Model") co.Name = "Corps" co.Parent = dg
	local de = creer("Model") de.Name = "Details" de.Parent = co
	for _ = 1, 2 do
		local y = creer("Part") y.Name, y.Material = "Eyes", Enum.Material.Neon y.Parent = de
	end
	local ts = creer("Part") ts.Name, ts.CFrame, ts.Size = "UpperTorso", h.CFrame, V(2, 2, 1) ts.Parent = co
	c.Parent = workspace
	j.Character = c
	return c
end
local function nouveau(nom, uid)
	local j = creer("Player")
	j.Name, j.DisplayName, j.UserId, j.Parent, j.PartyId = nom, nom, uid, Players, ""
	perso(j)
	return j
end
local tot = Players:GetPlayers()[1]
assert(etat[tot] and tot:FindFirstChild("leaderstats"), "joueur arrive pendant la construction : accueilli")
etat[tot] = nil
local A, B, D = nouveau("Ana", 1), nouveau("Bob", 2), nouveau("Dan", 3)
joueurs(A, B, D)
for _, j in { A, B, D } do tirer(Players.PlayerAdded, j) end
assert(etat[A] and etat[B], "fiches")
local function ici(j) return racine(j).Position end
local function marcher(j, p) racine(j).CFrame = CFrame.new(p) end -- comme le ferait le client
local function maisonNeuve() local r = Random.new(4) local mz = construireMaison(genererPlan(r), r) Partie.decharge(mz) return r, mz end
local fin, n = {}, 0
local piloter = Partie.piloter
function Partie.piloter() end -- le scénario le lance lui-même, au premier plan
local function avancerBot(bot) -- ce que ferait la physique en un dixième de seconde
	local h, humain = racine(bot), bot.Character.Humanoid
	local but = humain.Vers or h.Position
	local d = (but - h.Position) * V(1, 0, 1)
	local pas = math.min(d.Magnitude, (humain.WalkSpeed or 0) * 0.1)
	h.AssemblyLinearVelocity = d.Magnitude > 0.1 and d.Unit * pas * 10 or Vector3.zero
	if d.Magnitude > 0.1 then
		h.CFrame = CFrame.lookAt(h.Position + d.Unit * pas, h.Position + d.Unit * (pas + 1))
	end
end
CONFIG.ChanceContrat = 0 -- la partie 9 les essaie un par un
local BANDE = CONFIG.Complices.bande
CONFIG.Complices.bande = 0 -- les copains de l'ordinateur ont leur partie à eux, la 20
local debuter, avance = Partie.debuter, 0 -- `avance` : ce que les ratons ont vraiment, mesuré sur place
function Partie.debuter(m) local t = os.clock() debuter(m) avance = m.reveil - t end
local demander = game:GetService("ReplicatedStorage").PasChezMoi.Action.OnServerEvent -- ce que l'écran du joueur envoie
local function prendre(j, q) -- il appuie sur E devant
	local e = q.objet and q.objet:FindFirstChildOfClass("ProximityPrompt")
	actions[e](j)
end
local function surPiece(j, k) -- le pose sur la k-ième pièce encore là, et rend sa valeur
	local n = 0
	for _, q in manche.butins do
		if q.objet and not q.faux then
			n += 1
			if n == k then
				local v = q.v
				teleporter(j, CFrame.new(q.p + V(0, 3, 0)))
				return v, q
			end
		end
	end
end
local function chasse(j) etat[j].stock.ticket = 1 end -- le rôle est tiré au sort : un ticket le garantit
local function libre(j) -- remis d'aplomb, sans passer par l'écran
	racine(j).Anchored = false
	Partie.reveler(j, CONFIG.Vies)
	etat[j].invulnerable, etat[j].cache = 0, nil
end

---- 1. Rôles, triche, coup de hache, lattes, cachettes ; puis pris, relevé, repris
CONFIG.CaptureDirecte = false -- le réglage de secours : à terre d'abord
etat[D].preference = "cerf"
local r, mz = maisonNeuve()
local n = 0
brancherPas(function()
	n += 1
	if not manche or manche.finie then return end
	if n == 5 then
		assert(manche.proprio == D and manche.intrus[A] == "actif", "roles")
		-- juste après un déplacement voulu, le client renvoie une fois son ancienne position : toléré
		local avant = ici(A)
		teleporter(A, CFrame.new(avant + V(100, 0, 0)))
		marcher(A, avant)
		assert(Partie.controler(A), "ancienne position toleree")
		marcher(A, avant + V(100, 0, 0))
		assert(Partie.controler(A), "puis la nouvelle")
		teleporter(A, CFrame.new(avant))
	elseif n == 60 then
		local avant = ici(A)
		marcher(A, avant + V(0, 0, 90))
		local ok = Partie.controler(A)
		assert(not ok, "bond refuse " .. tostring(manche.intrus[A]) .. " " .. os.clock() - etat[A].grace .. " ancre " .. tostring(racine(A).Anchored))
		assert((ici(A) - avant).Magnitude < 1, "ramene, ecart " .. (ici(A) - avant).Magnitude)
		-- sprint honnete a 26 studs par seconde pendant 4 secondes
		for k = 1, 40 do
			etat[A].surTemps -= 0.1
			marcher(A, ici(A) + V(k <= 20 and 2.64 or -2.64, 0, 0))
			assert(Partie.controler(A), "sprint accepte " .. k)
		end
		-- vol rapide a 80 studs par seconde : refuse en moins de deux secondes
		local vu = false
		for k = 1, 20 do
			etat[A].surTemps -= 0.1
			marcher(A, ici(A) + V(8, 0, 0))
			vu = vu or not Partie.controler(A)
		end
		assert(vu, "vitesse 80 refusee")
		-- la charge du cerf passe
		etat[D].surTemps -= 2 Partie.controler(D)
		if not racine(D).Anchored then
			for k = 1, 12 do etat[D].surTemps -= 0.1 marcher(D, ici(D) + V(0, 0, k % 2 == 0 and 4.8 or -4.8)) assert(Partie.controler(D), "charge " .. k) end
		end
	elseif n == 70 then
		-- un objet se prend avec E, pas en passant à côté
		local avant = etat[A].poche
		local _, q = surPiece(A, 5)
		Partie.tic()
		assert(etat[A].poche == avant and q.objet, "rien ne se ramasse tout seul")
		etat[A].cache = true prendre(A, q) etat[A].cache = nil
		assert(etat[A].poche == avant and q.objet, "ni depuis une cachette")
		local v = surPiece(A, 5) prendre(A, q)
		assert(etat[A].poche == avant + v and not table.find(manche.butins, q) and not q.objet and A:GetAttribute("Poche") == etat[A].poche, "ramassée en passant : " .. etat[A].poche)
	elseif n == 75 then
		-- proximité du cerf : B au loin, A à dix puis vingt studs, puis caché
		local function sent(d, cache)
			teleporter(B, CFrame.new(ici(D) + V(0, 0, 200)))
			teleporter(A, CFrame.new(ici(D) + V(d, 0, 0)))
			etat[A].cache = cache
			Partie.tic()
			etat[A].cache = nil
			return D:GetAttribute("Proximite")
		end
		assert(D:GetAttribute("Reveil") ~= nil and tableau:GetAttribute("Lache") ~= nil, "l'heure de son départ est publiée")
		assert(sent(10) == 3 and sent(20) == 2, "proximite")
		assert(sent(5, mz) == 0, "proximite : cache dans l'armoire")
		manche.reveil = 0
		etat[B].invulnerable = 0
		assert(Partie.degats(B, 9) and B:GetAttribute("DeboutA") ~= nil and manche.intrus[B] == "aterre", "a terre")
		Partie.reveler(B, 2)
	elseif n == 76 then
		-- coup avec élan : rien au clic, touché après, esquive possible, annulé si le cerf est sonné
		local function duel()
			manche.reveil, manche.sonne, manche.prochaineFrappe = 0, 0, 0
			etat[A].vie, etat[A].invulnerable, etat[A].cache = 4, 0, nil
			teleporter(D, CFrame.new(V(0, 4, 0)))
			teleporter(A, CFrame.new(V(0, 4, -5)))
			frapper(D, -Vector3.zAxis)
			assert(etat[A].vie == 4, "coup avec elan : rien au clic")
		end
		duel() avancer(CONFIG.ElanFrappe + 0.05) assert(manche.intrus[A] == "aterre", "un seul coup met a terre") Partie.reveler(A, 4)
		duel() teleporter(A, CFrame.new(V(0, 4, -30))) avancer(CONFIG.ElanFrappe + 0.05) assert(etat[A].vie == 4, "esquive")
		duel() manche.sonne = os.clock() + 1 avancer(CONFIG.ElanFrappe + 0.05) assert(etat[A].vie == 4, "annule si sonne")
		-- poursuite : les deux courent
		manche.sonne = 0
		teleporter(A, CFrame.new(V(0, 4, -12)))
		D:SetAttribute("Embuscade", nil)
		racine(A).AssemblyLinearVelocity, racine(D).AssemblyLinearVelocity = V(0, 0, -20), V(0, 0, -18)
		Partie.tic() Partie.tic()
		assert(A:GetAttribute("Poursuite") == true and D:GetAttribute("Poursuite") == true and not B:GetAttribute("Poursuite"), "poursuite")
		racine(A).AssemblyLinearVelocity, racine(D).AssemblyLinearVelocity = Vector3.zero, Vector3.zero
		avancer(3.2) Partie.tic()
		assert(not A:GetAttribute("Poursuite") and not D:GetAttribute("Poursuite"), "poursuite finie")
	elseif n == 77 then
		-- latte qui grince : marcher dessus suffit. On regarde au tour suivant de la boucle.
		local l = manche.maison.lattes[1]
		manche.reveil, etat[A].vie, etat[A].cache = 0, 4, nil
		D:SetAttribute("Bruit", nil)
		teleporter(D, CFrame.new(l + V(0, 3, 14)))
		teleporter(A, CFrame.new(l + V(0, 3, 0)))
		racine(A).AssemblyLinearVelocity = V(0, 0, 10)
	elseif n == 78 then
		assert(D:GetAttribute("Bruit") ~= nil, "marche : la latte trahit")
		racine(A).AssemblyLinearVelocity = Vector3.zero
		-- sous le lit : invisible et introuvable au flair, mais ses yeux brillent et le cerf peut fouiller
		local lit
		for _, c in manche.maison.armoires do lit = lit or c:GetAttribute("Dedans") and c end
		assert(lit, "une cachette basse existe")
		local oeil = lit:FindFirstChild("Yeux")
		local torse = corpsDe(A).UpperTorso
		surArmoire(A, lit)
		assert(etat[A].cache == lit and A:GetAttribute("Cache") and A:GetAttribute("Fente") and oeil.Transparency == 0 and torse.Transparency == 1, "sous le lit")
		local air = A:GetAttribute("Air") - workspace:GetServerTimeNow()
		assert(math.abs(air - CONFIG.Cachette.duree) < 0.5, "son souffle est compté : " .. air)
		surArmoire(A, lit)
		assert(etat[A].cache == nil and oeil.Transparency == 1 and torse.Transparency ~= 1, "ressorti")
		surArmoire(A, lit)
		assert(etat[A].cache == nil, "pas deux cachettes de suite")
		etat[A].prochaineCache = 0
		surArmoire(A, lit)
		assert(etat[A].cache == nil, "une cachette quittée reste usée un moment")
		lit:SetAttribute("Usee", nil)
		surArmoire(A, lit)
		assert(etat[A].cache == lit, "de nouveau caché")
		etat[A].invulnerable = 0
		surArmoire(D, lit)
		assert(etat[A].cache == nil and manche.intrus[A] == "aterre" and oeil.Transparency == 1, "le cerf fouille et trouve : " .. manche.intrus[A])
		Partie.reveler(A, 4)
	elseif n == 79 then -- plus d'air : on en sort tout seul
		fin.lit = manche.maison.armoires[1]
		etat[A].prochaineCache = 0 fin.lit:SetAttribute("Usee", nil)
		surArmoire(A, fin.lit)
		assert(etat[A].cache == fin.lit, "caché")
		etat[A].cacheFin = os.clock() - 1
	elseif n == 81 then
		assert(etat[A].cache == nil and not A:GetAttribute("Cache"), "plus d'air, il est sorti")
		CONFIG.CaptureDirecte = true
		tirer(A.Character.Humanoid.Died) -- réinitialisé : c'est une capture comme une autre
		assert(manche.intrus[A] == "choix" and etat[A].releves == CONFIG.Releves, "pris : " .. tostring(manche.intrus[A]))
		fin.mort = os.clock()
	elseif fin.mort and not fin.attend and os.clock() > fin.mort + CONFIG.DureeCapture then
		fin.attend = true
		perso(A)
		surPersonnage(A, A.Character)
		assert(ici(A).Y < -100 and racine(A).Anchored, "revenu, il attend sous la carte")
		assert(A:GetAttribute("EnPartie") == true and A:GetAttribute("Role") == "intrus", "toujours en partie")
		assert(manche.intrus[A] == "choix", "pas debout avant la fin de la phrase")
	elseif fin.attend and not fin.revenu and os.clock() > fin.mort + CONFIG.DureeCapture + CONFIG.Adieu + 0.3 then
		fin.revenu = true
		tirer(demander, A, "reanimer")
		assert(manche.intrus[A] == "actif" and not racine(A).Anchored and ici(A).Y > -5 and (not manche.proprio or (ici(A) - ici(manche.proprio)).Magnitude > 30), "relevé loin du chasseur")
		assert(etat[A].releves == CONFIG.Releves - 1 and etat[A].vie == CONFIG.Vies and etat[A].invulnerable > os.clock() + CONFIG.ReleveRepit - 1, "en forme, et un instant intouchable")
		etat[A].releves = 0 -- la dernière
		perso(A) surPersonnage(A, A.Character)
		assert(ici(A).Y > -5 and ici(A).Y < 8 and ici(A).Z < 100, "réinitialisé : dans la maison, pas au hall")
		tirer(A.Character.Humanoid.Died)
		assert(manche.intrus[A] == "attrape", "repris : éliminé")
		manche.fin = os.clock() -- le temps est écoulé, Bob a tenu
	end
end)
chasse(D)
jouerManche({ A, B, D }, r, mz)
assert(fin.revenu and not manche, "manche 1 finie")
assert(D:GetAttribute("Reveil") == nil and D:GetAttribute("EmbuscadeFin") == nil, "nettoye")
CONFIG.CaptureDirecte = true
print("1. triche, coup, cachettes, pris puis relevé : bon")

---- 2. Seul contre le cerf joué par l'ordinateur : il entend, il vient, il frappe, il capture ; puis tout est rangé
local r2, mz2 = maisonNeuve()
n = 0
local pilote, bot, loinAvant, essai, regarde = false, nil, nil, nil, nil
brancherPas(function()
	n += 1
	if not manche or manche.finie then return end
	if regarde then return regarde() end
	if essai then -- il voit un raton filer vers la droite, le perd, et doit fouiller la pièce de droite, pas celle de gauche
		essai.n += 1
		avancerBot(bot)
		if essai.n == 6 then
			teleporter(A, CFrame.new(centre(1) + V(0, 300, 0)))
		end
		if (racine(bot).Position - essai.but).Magnitude < 7 or essai.n > 200 then
			manche.finie = true
		end
	elseif pilote then
		avancerBot(bot)
		fin.pointe = math.max(fin.pointe or 0, Partie.elan)
		fin.saut = math.max(fin.saut or 0, Partie.elan - (fin.elan or 0))
		fin.elan = Partie.elan
		if not fin.arrive and (racine(bot).Position - racine(A).Position).Magnitude < 20 then
			fin.arrive = os.clock() - fin.debut
		end
		Partie.tic()
		if manche.intrus[A] ~= "actif" and not fin.frappe then
			fin.frappe = os.clock()
		end
		if fin.frappe or os.clock() > fin.debut + 90 then
			manche.finie = true -- piloter rend la main
		end
	elseif n == 3 then
		bot = manche.proprio
		assert(type(bot) == "table" and bot.Character:HasTag("CerfBot") and manche.intrus[A] == "actif", "seul : le cerf est un bot")
		assert(bot:GetAttribute("Role") == "proprio" and racine(bot), "il a un corps et un role")
		-- Son niveau suit la moyenne des rangs, plus vite qu'eux.
		assert(bot:GetAttribute("Niveau") == 1 and tableau:GetAttribute("Niveau") == 1, "débutant : niveau 1")
		local N = CONFIG.niveauBot
		assert(N({ 1 }) == 1 and N({ 7 }) == 10 and N({ 1, 7 }) == N({ 7, 1 }) and N({ 1, 1 }) == N({ 1 }) + CONFIG.BotCerf.niveau.parRaton and N({}) == 1, "niveau : la moyenne, et un de plus par copain")
		for r = 2, 7 do
			assert(N({ r }) - N({ r - 1 }) >= 1 and N({ r }) > r, "il monte plus vite que le joueur : rang " .. r)
		end
		-- Le culot : une emote sous son nez paie et l'attire ; pas deux fois de suite, pas depuis une cachette, pas quand il se tait.
		manche.reveil = os.clock() - 1
		teleporter(A, CFrame.new(centre(1) + V(0, 3, 0)))
		teleporter(bot, CFrame.new(centre(1) + V(20, 3, 0)))
		local avantCulot = etat[A].pieces.Value
		bot:SetAttribute("Embuscade", 1) Partie.narguer(A) bot:SetAttribute("Embuscade", nil)
		assert(etat[A].pieces.Value == avantCulot, "il se tait : narguer ne le révèle pas")
		local entendu
		local vraie = bot.entendre
		bot.entendre = function(nom) entendu = nom end
		Partie.narguer(A) Partie.narguer(A)
		assert(etat[A].pieces.Value == avantCulot + CONFIG.Culot.pieces, "narguer paie une fois : " .. etat[A].pieces.Value - avantCulot)
		assert(entendu == "leurre", "narguer l'attire")
		bot.entendre = vraie
		racine(A).AssemblyLinearVelocity = V(12, 0, 0)
		etat[A].endurance = 40
		Partie.esquiver(A, racine(A).Position + V(9, 0, 0)) Partie.esquiver(A, racine(A).Position + V(9, 0, 0))
		assert(etat[A].endurance == 40 + CONFIG.Esquive.souffle and etat[A].pieces.Value == avantCulot + CONFIG.Culot.pieces + CONFIG.Esquive.pieces, "l'esquive rend du souffle, une fois")
		racine(A).AssemblyLinearVelocity = V(0, 0, 0)
		manche.reveil, manche.prochaineFrappe = os.clock(), os.clock()
		vitesse(bot, 17)
		teleporter(A, CFrame.new(centre(1) + V(0, 3, 0)))
		teleporter(bot, CFrame.lookAt(centre(1) + V(30, 3, 0), centre(1) + V(60, 3, 0))) -- de dos : il ne peut qu'entendre
		etat[A].invulnerable, loinAvant = 0, 30
		fin.debut, pilote = os.clock(), true
		for k = 0, 24 do -- deux ratons qui courent font un bruit toutes les 0,35 s : il doit venir sans hésiter
			task.delay(0.5 + k * 0.35, function() if manche and not fin.frappe then bruit(A, CONFIG.PorteeBruit.sprint) end end)
		end
		local butins = manche.butins
		manche.butins = {} -- sa ronde l'emmène à l'opposé : seuls les bruits peuvent le ramener
		piloter(bot, manche, { centre(1) + V(60, 3, 0) })
		manche.butins = butins
		pilote, manche.finie = false, nil
		assert(fin.frappe, "le bot n'a jamais touche le raton")
		assert(fin.arrive < 6, "le bot hésite à chaque bruit : " .. fin.arrive .. " s")
		assert(manche.intrus[A] == "choix", "capture par le bot : " .. manche.intrus[A])
		libre(A) -- la suite se joue libre
		local marche, sprint, B = CONFIG.VitesseIntrus.marche, CONFIG.VitesseIntrus.sprint, CONFIG.BotCerf
		assert(fin.pointe > sprint * B.poursuite[1] * 0.7 and fin.pointe <= sprint * (B.poursuite[1] + CONFIG.Etau.pas) + 0.1, "au niveau 1, il poursuit sans dépasser son allure : " .. tostring(fin.pointe))
		assert(fin.saut <= 4.01, "il s'ébranle sans à-coup : +" .. fin.saut .. " studs/s d'un coup")
		local c, terme = centre(1), manche.fin
		manche.butins, manche.fin = {}, os.clock() + 25 -- vers la fin, quand il insiste le plus
		etat[A].cache, etat[A].invulnerable = nil, os.clock() + 99
		teleporter(bot, CFrame.lookAt(c + V(0, 3, 0), c + V(10, 3, 0))) racine(bot).AssemblyLinearVelocity = Vector3.zero
		teleporter(A, CFrame.new(c + V(25, 3, 0)))
		racine(A).AssemblyLinearVelocity = V(20, 0, 0)
		essai = { n = 0, but = c + V(48, 3, 0) }
		bot:SetAttribute("Niveau", 5) -- au premier niveau, il lâche vite l'affaire : c'est voulu
		piloter(bot, manche, { c + V(-14, 3, 0), essai.but })
		bot:SetAttribute("Niveau", 1)
		assert(essai.n > 6 and essai.n <= 200, "il abandonne au lieu de fouiller la pièce d'à côté : " .. essai.n .. ", il est en " .. tostring(racine(bot).Position - c) .. ", manche " .. tostring(manche.finie) .. ", reste " .. manche.fin - os.clock())
		assert(Partie.elan <= marche + 0.01, "il fouille au pas : " .. Partie.elan)
		-- Ce qu'il voit : devant lui, pas dans son dos, pas du coin de l'œil. Un raton immobile, tout près, au début de la partie.
		local function voit(degres, loin)
			manche.fin, manche.finie = os.clock() + 300, nil
			teleporter(bot, CFrame.lookAt(c + V(0, 3, 0), c + V(10, 3, 0))) racine(bot).AssemblyLinearVelocity = Vector3.zero
			teleporter(A, CFrame.new(c + V(0, 3, 0)) * CFrame.new(V(math.cos(math.rad(degres)), 0, math.sin(math.rad(degres))) * loin))
			racine(A).AssemblyLinearVelocity = Vector3.zero
			bot:SetAttribute("Vise", nil)
			local pas, vu = 0, false
			local avant = regarde
			regarde = function()
				pas += 1
				vu = vu or bot:GetAttribute("Vise") == A.UserId
				manche.finie = pas > 2 or nil
			end
			piloter(bot, manche, { c + V(40, 3, 0) })
			regarde, manche.finie = avant, nil
			return vu
		end
		assert(voit(0, 20) and voit(25, 20), "il voit devant lui")
		assert(not voit(180, 5) and not voit(90, 6) and not voit(70, 20), "rien dans le dos ni sur les côtés")
		print("   perdu de vue, retrouve la bonne pièce en " .. essai.n / 10 .. " s")
		racine(A).AssemblyLinearVelocity = Vector3.zero
		manche.intrus[A], manche.fin, essai = "attrape", terme, nil
		print("   pris en " .. math.floor(fin.frappe - fin.debut) .. " s")
	end
end)
jouerManche({ A }, r2, mz2)
assert(not manche and etat[bot] == nil and bot.Character.Parent == nil, "le bot est range")
assert(A:GetAttribute("EnPartie") ~= true, "retour au hub")
print("2. cerf joue par l'ordinateur : bon")

---- 3. Les objets : une poche, un piège, puis 0:00 et l'aube
local r3, mz3 = maisonNeuve()
n = 0
local tenuA, vendu, envois3, retour3 = nil, 0, {}, nil
local envoyer = effetClient.FireClient
effetClient.FireClient = function(soi, j, nom, ...) if j == A then envois3[nom] = { ... } end return envoyer(soi, j, nom, ...) end
brancherPas(function()
	n += 1
	if not manche or manche.finie then return end
	local e, C = etat[A], CONFIG.Pieces
	if n == 2 then
		manche.reveil = os.clock() + 9999
		local grosses, niveaux = 0, {}
		for _, q in manche.butins do
			grosses += q.v >= C.grosse and 1 or 0
			assert(q.objet.Anchored ~= false and q.objet:FindFirstChildOfClass("PointLight") == nil and q.objet.Material ~= Enum.Material.Neon, "posé, sans lueur")
			niveaux[q.p.Y > 13 and "étage" or q.p.Y < -1 and "cave" or "bas"] = true
			assert(mz3.libre(q.p + V(0, 2.4, 0), V(1.6, 2, 1.6)), "une pièce dans un mur")
		end
		assert(grosses >= 1 and #manche.caches >= 2, "au moins un objet précieux, et des tiroirs pleins : " .. grosses .. ", " .. #manche.caches)
		-- Un tiroir : on tire, il s'ouvre, on voit ce qu'il cache, on le prend.
		local plein, reste_ = nil, #manche.caches
		for k, t in mz3.tiroirs do if k <= reste_ then plein = plein or t end end
		local avant_, e_ = #manche.butins, plein.boite:FindFirstChildOfClass("ProximityPrompt")
		assert(e_ and e_.Enabled ~= false, "un tiroir à fouiller")
		teleporter(A, plein.boite.CFrame * CFrame.new(0, 1, plein.boite.Size.Z / 2 + 2))
		actions[e_](A)
		local q_ = manche.butins[#manche.butins]
		assert(e_.Enabled == false and #manche.butins == avant_ + 1 and q_.objet and (q_.objet.Position - plein.boite.Position).Magnitude < 6, "le butin est dedans")
		local soude, geste_ = q_.objet:FindFirstChildOfClass("WeldConstraint"), q_.objet:FindFirstChildOfClass("ProximityPrompt")
		assert(plein.nom == "Caisse" or soude and soude.Part0.Name == "Tirette" and soude.Part1 == q_.objet and not q_.objet.Anchored, "la liasse est soudée au tiroir")
		assert(geste_.Enabled == false, "on ne la prend pas avant qu'il soit ouvert")
		avancer(0.5) assert(geste_.Enabled, "ouvert : on peut la prendre")
		prendre(A, q_) assert(e.poche == q_.v, "pris dans le tiroir : " .. e.poche)
		-- Les armes : posées loin des couloirs et l'une de l'autre ; un mur arrête la balle, la batte ne casse que si elle touche.
		local arm = {}
		for _, x in mz3.dossier:GetDescendants() do
			local p_ = x.Name == "Projectile" and x:IsA("Model") and x:GetChildren()[1]
			if p_ and CONFIG.Arme[p_.Name] then table.insert(arm, p_.Position) end
		end
		for _, t_ in mz3.trous do -- les passages : le même vide partout, et la place de se relever de l'autre côté
			local g_ = t_[1]:FindFirstChild("Gabarit")
			assert(not g_ or (g_.Size - Vector3.new(3, 2.9, 1.6)).Magnitude < 0.01 and not g_.CanCollide, "gabarit")
			local o_ = t_[1]:GetAttribute("Sortie")
			assert(not o_ or mz3.libre(o_.Position, Vector3.new(1.8, 4.6, 1.8)), "un passage bouché à l'arrivée")
		end
		assert(#arm >= 2 and #arm <= 4, "deux à quatre armes : " .. #arm)
		for i = 1, #arm do for k = i + 1, #arm do assert((arm[i] - arm[k]).Magnitude > 11, "loin l'une de l'autre") end end
		for _, p_ in arm do assert(math.abs(CONFIG.petit(p_).X) >= CONFIG.TailleCase / 2, "une arme dans un couloir") end
		local hA, hC = racine(A), racine(manche.proprio)
		local garde_, reveil_, sonne_ = hC.CFrame, manche.reveil, manche.sonne
		manche.reveil = 0
		teleporter(A, CFrame.new(0, 60, 0)) hC.CFrame = CFrame.new(0, 60, -12)
		local devant_ = Vector3.new(0, 0, -1)
		for _, essai in { { "Batte", 7 }, { "Taser", 20 }, { "Extincteur", 14 }, { "Pistolet", 80 } } do
			manche.sonne = 0
			local nom_, loin_ = essai[1], essai[2]
			e.arme = 0 A:SetAttribute("Projectile", nom_)
			hC.CFrame = CFrame.new(0, 60, -(CONFIG.Arme[nom_].portee + 8)) Partie.degainer(A, hA, devant_, nom_)
			avancer(0.5) assert(manche.sonne == 0 and (A:GetAttribute("Projectile") == nom_) == (nom_ == "Batte"), nom_ .. " : trop loin")
			hA.CFrame = CFrame.new(0, 60, 0)
			e.arme = 0 A:SetAttribute("Projectile", nom_) hC.CFrame = CFrame.new(0, 60, -loin_)
			Partie.degainer(A, hA, Vector3.new(1, 0, 0), nom_) assert(manche.sonne == 0, nom_ .. " : à côté")
			avancer(0.5) hA.CFrame, hC.CFrame = CFrame.new(0, 60, 0), CFrame.new(0, 60, -loin_) e.arme = 0 A:SetAttribute("Projectile", nom_)
			Partie.degainer(A, hA, devant_, nom_) assert(manche.sonne > os.clock(), nom_ .. " : touché")
			assert(manche.proprio:GetAttribute("Pose") == "ko" .. math.floor(CONFIG.Arme[nom_].duree * 10 + 0.5), nom_ .. " : il tombe")
			avancer(0.5) assert(A:GetAttribute("Projectile") == nil, nom_ .. " : à usage unique")
		end
		-- Les poings : le chasseur ne tombe qu'une fois de temps en temps ; un copain tombe, se relève, et on le laisse tranquille.
		manche.sonne, manche.repit, e.endurance, e.arme = 0, 0, 100, 0
		hC.CFrame = CFrame.new(0, 60, -5) Partie.degainer(A, hA, devant_, "Poing")
		assert(manche.sonne > os.clock() and e.endurance == 100 - CONFIG.KO.souffle, "un poing le fait tomber")
		manche.sonne, manche.repit, e.arme = 0, 0, 0 Partie.degainer(A, hA, devant_, "Poing")
		assert(manche.sonne == 0 and e.endurance == 100 - CONFIG.KO.souffle, "pas deux fois de suite")
		hC.CFrame = CFrame.new(0, 60, -40)
		local ami = B -- il n'est pas de la partie : on l'y met le temps du contrôle
		manche.intrus[B] = "actif"
		local hB, eB = racine(ami), etat[ami]
		local garde2_ = hB.CFrame
		eB.invulnerable, eB.koRepit, eB.entrave, eB.cache = 0, 0, 0, nil
		local vie_, poche_ = eB.vie, eB.poche
		hB.CFrame = CFrame.new(0, 60, -5) e.arme = 0 Partie.degainer(A, hA, devant_, "Pistolet") assert(not (eB.entrave > os.clock()), "on ne tire pas sur un copain")
		avancer(0.5) hB.CFrame = CFrame.new(0, 60, -5) hA.CFrame = CFrame.new(0, 60, 0)
		e.arme = 0 Partie.degainer(A, hA, devant_, "Poing")
		assert(eB.entrave > os.clock() and Partie.vitesse(ami) == 0 and ami:GetAttribute("Pose") == "ko18", "assommé, il ne bouge plus")
		assert(eB.vie == vie_ and eB.poche == poche_ and manche.intrus[ami] == "actif", "il ne perd rien")
		local fin_ = eB.entrave
		avancer(CONFIG.KO.copain + 0.2) assert(Partie.vitesse(ami) > 0, "il se relève")
		hB.CFrame = CFrame.new(0, 60, -5) hA.CFrame = CFrame.new(0, 60, 0) e.arme = 0 Partie.degainer(A, hA, devant_, "Poing") assert(eB.entrave == fin_, "tranquille un moment")
		hB.CFrame, manche.intrus[B] = garde2_, nil
		hC.CFrame, manche.reveil, manche.sonne, manche.repit = garde_, reveil_, sonne_, 0
		e.poche, manche.argent = 0, 0
		local v, q = surPiece(A, 4) prendre(A, q)
		assert(e.poche == v and envois3.piece and envois3.piece[2] == CONFIG.Trouvailles[q.genre].nom and q.objet == nil, "pris")
		retour3 = { q, os.clock() }
	elseif n == 3 then
		e.poche, manche.argent = 100, 100
		e.invulnerable = 0
		teleporter(A, CFrame.new(CONFIG.large(centre(1)) + V(0, 3, 0)))
		local avant = #manche.butins
		assert(Partie.degats(A, 1), "un piège")
		assert(e.poche == 100 - math.ceil(100 * C.piege) and manche.argent == e.poche and #manche.butins > avant, "un piège en fait tomber : " .. e.poche)
		local parTerre = 0
		for k = avant + 1, #manche.butins do parTerre += manche.butins[k].v end
		assert(parTerre == 100 - e.poche, "rien ne se perd : " .. parTerre)
	elseif retour3 and os.clock() > retour3[2] + 40 and not tenuA then
		assert(not retour3[1].objet and math.abs(e.tenu - 40) < 6, "il ne revient pas ; tenu : " .. e.tenu)
		vendu, tenuA = e.poche, os.clock()
		e.entrave = 0
		teleporter(A, CFrame.new(V(0, 3, 83))) -- dans la rue : rien à ramasser
		vendu, manche.fin = e.poche, os.clock()
	end
end)
jouerManche({ A }, r3, mz3)
effetClient.FireClient = envoyer
assert(tenuA and os.clock() - tenuA >= CONFIG.Aube, "l'aube avant le bilan")
local b3 = envois3.resultat[1]
assert(b3.gagne and b3.titre == "Tu as tenu" and b3.camp == "raton" and b3.butin:find(tostring(vendu), 1, true), "bilan : " .. b3.titre .. ", " .. b3.butin .. ", " .. vendu)
print("3. les pièces et l'aube : bon")

---- 4. Lieux, votes, difficulté et administration
assert(not Partie.estAdmin(A) and not Partie.estAdmin(B), "un joueur normal n'est pas admin, meme dans Studio")
A.Name = "AntoninBretaud" -- la casse ne compte pas
assert(Partie.estAdmin(A), "admin par son nom")
do -- « /admin » dans le chat : le panneau pour lui, rien pour les autres
	local recus, vrai = {}, effetClient.FireClient
	effetClient.FireClient = function(_, j, quoi, page) table.insert(recus, j.Name .. " " .. quoi .. " " .. page) end
	local c = game:GetService("TextChatService"):FindFirstChild("Admin")
	assert(c and c.PrimaryAlias == "/admin", "la commande existe")
	for _, j in { A, B } do tirer(c.Triggered, { UserId = j.UserId }, "/admin") end
	effetClient.FireClient = vrai
	assert(#recus == 1 and recus[1] == A.Name .. " menu admin", "/admin : " .. table.concat(recus, ", "))
end
for id in CONFIG.Lieux do
	brancherPas(nil)
	local r4, mz4 = maisonNeuve()
	A:SetAttribute("Lieu", id) A:SetAttribute("Difficulte", "cauchemar")
	Partie.regler({ A }, mz4, r4)
	assert(mz4.lieu == id and Partie.diff.nom == "Cauchemar", "vote " .. id)
	n = 0
	local vu
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		if n == 3 then
			assert(#manche.butins + #manche.caches >= 4 and #manche.butins + #manche.caches <= 7 and #mz4.lampes >= 8, "butin et lampes : " .. #manche.butins)
			for _, x in mz4.dossier:GetDescendants() do assert(x.Name ~= "Ragdoll" and not x:FindFirstChildOfClass("Humanoid"), "aucun corps au depart") end
			Partie.admin(A, { "dieu" }) assert(etat[A].dieu and not Partie.degats(A, 4), "invincible")
			Partie.admin(A, { "dieu" }) assert(not etat[A].dieu, "mortel")
			Partie.admin(A, { "butin" }) Partie.admin(A, { "geler" }) assert(manche.gele, "bot gele")
			local avant = etat[A].pieces.Value
			Partie.admin(A, { "pieces", 999999 }) assert(etat[A].pieces.Value == avant + 1000, "pieces")
			local fin = manche.fin
			Partie.admin(A, { "temps" }) assert(manche.fin == fin + 60, "une minute de plus") manche.fin = fin
			local noir = mz4.courantCoupe
			Partie.admin(A, { "courant" }) assert(not mz4.courantCoupe == not not noir, "courant") Partie.admin(A, { "courant" })
			etat[A].vie = 1 Partie.admin(A, { "soigner" }) assert(etat[A].vie == CONFIG.Vies, "soigne")
			Partie.admin(A, { "vers" }) Partie.admin(A, { "amener" })
			Partie.admin(A, { "nimporte" }) Partie.admin(A, 3)
		elseif n == 6 then
			vu = true
			Partie.admin(A, { "ratons" })
		end
	end)
	jouerManche({ A }, r4, mz4)
	assert(vu and not manche, "fin par l'admin")
	local temps = game:GetService("ReplicatedStorage").PartieEnCours:GetAttribute("Meteo")
	assert(temps == "clair" or temps == "pluie" or temps == "brume" or temps == "neige", "météo : " .. tostring(temps))
	assert((temps ~= "neige" or id == "manoir") and (id ~= "backrooms" or temps == "clair"), id .. " sous " .. temps)
	print("4. lieu " .. id .. " : bon")
end
A.Name, A.DisplayName = "Ana", "antoninbretaud" -- le nom affiché se choisit : il ne donne rien
do -- la version du prochain lieu : une seule partie, et jamais pour un autre joueur
	local nom = A.Name
	A.Name = "antoninbretaud"
	for _ = 1, 4 do
		Partie.admin(A, { "version", "bassins" })
		assert(A:GetAttribute("Version") == "bassins" and A:GetAttribute("Lieu") == "backrooms", "le lieu suit")
		local rv, mv = maisonNeuve()
		Partie.regler({ A }, mv, rv)
		assert(mv.plan == "bassins" and Partie.plans.impose == nil and not A:GetAttribute("Version"), "les piscines, quatre fois de suite : " .. tostring(mv.plan))
		mv.dossier:Destroy()
	end
	Partie.admin(A, { "version", "nef" }) Partie.admin(A, { "version", "n'importe quoi" })
	assert(Partie.plans.impose == nil and not A:GetAttribute("Version"), "rendu au hasard")
	A.Name = nom
	Partie.admin(B, { "version", "nef" }) assert(Partie.plans.impose == nil, "pas pour un joueur")
	A:SetAttribute("Lieu", nil)
end
etat[A].dieu = nil Partie.admin(A, { "dieu" })
assert(not etat[A].dieu, "un joueur normal ne commande rien")

do -- Le bonus entre amis : pour les deux amis, pas pour le troisième, jamais sur une quête
	brancherPas(nil)
	local ra, mza = maisonNeuve()
	for _, j in { A, B, D } do j:SetAttribute("Difficulte", "normal") end
	amis(A.UserId, B.UserId)
	Partie.regler({ A, B, D }, mza, ra)
	assert(A:GetAttribute("Ami") and B:GetAttribute("Ami") and not D:GetAttribute("Ami"), "qui est ami")
	manche = { intrus = {}, diff = { gains = 1 }, gains = {} }
	assert(math.abs(Partie.prime(A, "butin") - 1 - CONFIG.BonusAmi) < 1e-6 and Partie.prime(D, "butin") == 1 and Partie.prime(A, "quete") == 1, "prime entre amis")
	manche = nil
	amis()
	Partie.regler({ A, B, D }, mza, ra)
	assert(not A:GetAttribute("Ami") and Partie.prime(A, "butin") == 1, "plus d'ami, plus de bonus")
	print("4. bonus entre amis : bon")
end

---- 5. Seul : pris, on se relève une fois ; une de plus avec un flacon de sels ; sans réponse, on se relève quand même ; puis éliminé
brancherPas(nil)
local r5, mz5 = maisonNeuve()
Partie.regler({ A }, mz5, r5)
local etapes, quand = 0, 0
brancherPas(function()
	if not manche or manche.finie then return end
	manche.reveil = os.clock() + 999
	if etapes == 0 and manche.butins then
		etapes, quand = 1, os.clock()
		etat[A].poche = 50
		local avant = #manche.butins
		attraper(A)
		assert(manche.intrus[A] == "choix" and etat[A].poche == 25 and #manche.butins > avant, "pris : la moitié de ses pièces tombe, " .. etat[A].poche)
	elseif etapes == 1 and os.clock() > quand + CONFIG.DureeCapture + CONFIG.Adieu + 0.3 then
		assert(manche.intrus[A] == "choix" and A:GetAttribute("TempsMort") and A:GetAttribute("Reserve") == CONFIG.Releves and A:GetAttribute("Perdu") == 25, "l'écran « Tu es mort »")
		tirer(demander, A, "reanimer")
		assert(manche.intrus[A] == "actif" and not A:GetAttribute("TempsMort"), "réanimé")
		etapes, quand = 2, os.clock()
	elseif etapes == 2 and os.clock() > quand + 4 then
		etat[A].stock.crochet, etat[A].releves = 2, 0 -- plus que des sels
		attraper(A)
		assert(manche.intrus[A] == "choix", "les sels donnent une chance de plus")
		etapes, quand = 3, os.clock()
	elseif etapes == 3 and os.clock() > quand + CONFIG.DureeCapture + CONFIG.Adieu + 0.3 then
		tirer(demander, A, "reanimer")
		assert(manche.intrus[A] == "actif" and etat[A].stock.crochet == 1, "un flacon bu")
		etapes, quand = 4, os.clock()
	elseif etapes == 4 and os.clock() > quand + 4 then
		etapes, quand = 5, os.clock()
		etat[A].releves = 1 -- une vie, mais il ne répond pas : fantôme à la fin du temps
		attraper(A)
		manche.fin = os.clock() + 60
	elseif etapes == 5 and manche.intrus[A] == "attrape" then
		local attente = os.clock() - quand
		assert(math.abs(attente - CONFIG.DureeCapture - CONFIG.Adieu - CONFIG.TempsMort) < 1, "fantôme au bout de " .. attente .. " s")
		assert(etat[A].releves == 1 and etat[A].stock.crochet == 1 and not A:GetAttribute("TempsMort"), "rien de dépensé, écran fermé")
		etapes = 6
	end
end)
jouerManche({ A }, r5, mz5)
etat[A].stock.crochet = nil
assert(etapes == 6 and not manche, "relève : etape " .. etapes)
print("5. pris, relevé, éliminé : bon")

---- 7. La vision : à chacun des trois chasseurs, toutes les 45 secondes, l'endroit où sont les voleurs à cet instant, une seule fois ; plus aucun pouvoir
for lieu, qui in { manoir = "Le cerf", chateau = "Le Bouffon", backrooms = "La Créature" } do
	brancherPas(nil)
	A:SetAttribute("Lieu", lieu) D:SetAttribute("Lieu", lieu) etat[D].preference = "cerf" etat[D].dernierCerf = nil
	local r7, mz7 = maisonNeuve()
	Partie.regler({ A, D }, mz7, r7)
	assert(Partie.lieu == lieu and Partie.chasseur().nom == qui, "chasseur du lieu")
	local recus, prevenu, vrai, n, vu = {}, 0, effetClient.FireClient, 0, false
	effetClient.FireClient = function(soi, j, nom, a, ...)
		if nom == "vision" and j == D then table.insert(recus, a) elseif nom == "vision" and j == A then prevenu += 1 end
		return vrai(soi, j, nom, a, ...)
	end
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		if n == 5 then
			assert(manche.proprio == D and tableau:GetAttribute("Lieu") == lieu, "lieu annoncé")
			etat[A].invulnerable = os.clock() + 9999
			manche.gele, manche.vision, manche.reveil = true, nil, os.clock() - CONFIG.Vision.delai + 5
			teleporter(D, CFrame.new(V(0, 4, 0))) teleporter(A, CFrame.new(V(30, 4, 20))) etat[A].cache = nil
			Partie.tic() assert(#recus == 0, "pas avant le délai")
			manche.reveil = os.clock() - CONFIG.Vision.delai - 1
			Partie.tic()
			assert(#recus == 1 and #recus[1] >= 1 and prevenu == 1, "il voit, et le voleur le sait : " .. #recus)
			local pres = math.huge
			for _, p in recus[1] do pres = math.min(pres, ((p - racine(A).Position) * V(1, 0, 1)).Magnitude) end
			assert(pres < 1, "là où il est : " .. pres)
			Partie.tic() assert(#recus == 1, "une seule fois")
			assert(math.abs(D:GetAttribute("Vision") - workspace:GetServerTimeNow() - CONFIG.Vision.delai) < 0.5, "la suivante est annoncée")
			-- caché : l'endroit d'avant la cachette, jamais la cachette
			etat[A].avant, etat[A].ici, etat[A].cache = V(-20, 4, -20), V(28, 4, 20), manche.maison.armoires[1]
			manche.vision = 0 Partie.tic()
			local trahi = math.huge
			for _, p in recus[2] do trahi = math.min(trahi, ((p - V(-20, 4, -20)) * V(1, 0, 1)).Magnitude) end
			assert(trahi < 1, "caché, il voit où l'on était avant : " .. trahi)
			etat[A].cache = nil
			tirer(demander, D, "capacite", 5)
			assert(D:GetAttribute("Embuscade") == nil and Partie.pouvoir == nil, "plus de pouvoirs")
			vu = true
			manche.finie, manche.perdue = true, true
		end
	end)
	chasse(D)
	jouerManche({ A, D }, r7, mz7)
	effetClient.FireClient = vrai
	assert(vu and not manche, "manche finie")
	print("7. " .. qui .. " : bon")
end
A:SetAttribute("Lieu", nil) D:SetAttribute("Lieu", nil)

---- 8. L'ordinateur en Bouffon et en Créature : il poursuit, vire plus ou moins large, et les néons sautent
for lieu, qui in { chateau = "bouffon", backrooms = "creature" } do
	brancherPas(nil)
	A:SetAttribute("Lieu", lieu) A:SetAttribute("Difficulte", "normal")
	local r8, mz8 = maisonNeuve()
	Partie.regler({ A }, mz8, r8)
	local n, suivi, bas, haut, noires, bot8, allumees = 0, nil, math.huge, 0, 0, nil, {}
	local G, sprint = CONFIG.BotCerf.gardiens[qui], CONFIG.VitesseIntrus.sprint * CONFIG.BotCerf.poursuite[1]
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		if suivi then
			suivi += 1
			avancerBot(bot8)
			teleporter(A, CFrame.lookAt(racine(bot8).Position, racine(bot8).Position + racine(bot8).CFrame.LookVector) * CFrame.new(suivi % 12 < 6 and 6 or -6, 0, -12)) -- toujours devant lui, en zigzag
			racine(A).AssemblyLinearVelocity = V(10, 0, 0)
			bas, haut = suivi > 12 and math.min(bas, Partie.elan) or bas, math.max(haut, Partie.elan)
			for k, l in mz8.lampes do noires += allumees[k] and l.lumiere.Enabled == false and 1 or 0 end
			if suivi > 60 then manche.finie = true end
		elseif n == 3 then
			bot8 = manche.proprio
			assert(type(bot8) == "table" and bot8.DisplayName == CONFIG.Chasseurs[qui].nom, "le bot est " .. qui)
			manche.reveil, etat[A].invulnerable = os.clock() - 1, os.clock() + 99
			teleporter(bot8, CFrame.lookAt(centre(1) + V(0, 3, 0), centre(1) + V(10, 3, 0)))
			teleporter(A, CFrame.new(centre(1) + V(12, 3, 0)))
			suivi = 0
			for k, l in mz8.lampes do allumees[k] = l.lumiere.Enabled ~= false end
			local lancee, masse = CONFIG.BotCerf.lancee, CONFIG.BotCerf.masse -- ses allures seules, sans la mise en route
			CONFIG.BotCerf.lancee, CONFIG.BotCerf.masse = 0.01, { 9999, 9999 }
			piloter(bot8, manche, { centre(1) + V(40, 3, 0) })
			CONFIG.BotCerf.lancee, CONFIG.BotCerf.masse = lancee, masse
			suivi, manche.finie = nil, nil
			local P = CONFIG.BotCerf.poursuite
			sprint = CONFIG.VitesseIntrus.sprint * (P[1] + (P[2] - P[1]) * (bot8:GetAttribute("Niveau") - 1) / (CONFIG.BotCerf.niveau.max - 1) + CONFIG.Etau.pas) -- un seul voleur : l'étau
			assert(math.abs(haut - sprint) < 0.1, "poursuite : " .. haut)
			assert(G.virage and math.abs(bas - sprint * G.virage) < 0.2 or not G.virage and math.abs(bas - haut) < 0.1, "virage : " .. bas .. " / " .. haut)
			assert((noires > 0) == (G.neons ~= nil), "néons : " .. noires)
			-- sa vision : il va où elle lui a montré quelqu'un
			bot8.entendre("vision", { V(0, 1, 40) })
			manche.finie = true
		end
	end)
	jouerManche({ A }, r8, mz8)
	print("8. l'ordinateur en " .. qui .. " : bon")
end
A:SetAttribute("Lieu", nil)

---- 9. Les contrats : chacun change vraiment sa règle, et rien d'autre ; l'aide ne sort qu'une fois ; les surnoms suivent ce qui s'est passé
do
	local tous, chance = CONFIG.Contrats, CONFIG.ChanceContrat
	CONFIG.ChanceContrat = 1
	A:SetAttribute("Lieu", "manoir") A:SetAttribute("Difficulte", "normal")
	etat[A].total.Value = 0 etat[A].faits = {} A:SetAttribute("Nuits", 0)
	local r0, mz0 = maisonNeuve()
	Partie.regler({ A }, mz0, r0)
	assert(Partie.contrat.nom == nil and Partie.diff.gains == 1, "pas de contrat pour un débutant")
	mz0.dossier:Destroy()
	etat[A].faits.manche, etat[A].chargeOk, etat[A].aides = 3, true, {}
	local evenement, envois = effetClient.evenement, {}
	local avant = effetClient.FireClient
	effetClient.FireClient = function(self, j, nom, ...)
		if j == A and (nom == "aide" or nom == "guide") then table.insert(envois, { nom, ... }) end
		return avant(self, j, nom, ...)
	end
	local function recu(nom, debut)
		local k = 0
		for _, e in envois do k += e[1] == nom and e[2]:find(debut, 1, true) == 1 and 1 or 0 end
		return k
	end
	for id, c in tous do
		if CONTRATS and not CONTRATS:find(id, 1, true) then continue end -- une moitié à la fois : test_manche, CONTRATS="longue panne"
		brancherPas(nil)
		CONFIG.Contrats = { [id] = c }
		etat[A].faits.nuits = nil A:SetAttribute("Nuits", 0) -- chaque victoire de suite ajoute une prime
		table.clear(envois)
		local r9, mz9 = maisonNeuve()
		Partie.regler({ A }, mz9, r9)
		assert(Partie.contrat == c, "contrat " .. id)
		local n, coupures, noir, debut = 0, 0, false, nil
		brancherPas(function()
			n += 1
			if not manche or manche.finie then return end
			debut = debut or os.clock()
			manche.gele = true vitesseProprio()
			if n == 3 then
				assert(#manche.butins + #manche.caches <= math.max(math.round(CONFIG.Objets[1] * (c.part or 1)), 6) and #manche.butins + #manche.caches >= 4, id .. " : objets " .. #manche.butins)
				assert(math.abs(manche.fin - manche.debut - CONFIG.Durees[1] - (c.duree or 0)) < 20, id .. " : durée " .. manche.fin - manche.debut)
				assert(math.abs(avance - CONFIG.DelaiProprio + (c.avance or 0)) < 0.1, id .. " : avance " .. avance)
				assert(math.abs(Partie.prime(A) / (1 + (manche.proprio:GetAttribute("Niveau") - 1) * CONFIG.BotCerf.niveau.gain) - (c.gains or 1)) < 0.001 and Partie.prime(A, "succes") == 1, id .. " : gains")
				if c.prix then
					local triple = false
					for _, q in manche.butins do triple = triple or q.v == CONFIG.Trouvailles.coffret.valeur * c.prix end
					assert(triple, "montres et coffrets au triple")
				end
				-- de l'argent en poche, un coup : combien en reste-t-il ?
				etat[A].invulnerable, etat[A].poche = 0, 40
				teleporter(A, CFrame.new(centre(1) + V(0, 3, 0)))
				Partie.degats(A, 1)
				assert(manche.intrus[A] == (c.mortel and "choix" or "actif") and etat[A].poche == (c.mortel and 20 or 34), id .. " : il en reste " .. etat[A].poche)
				if c.mortel then libre(A) end
			end
			local eteint = mz9.courantCoupe
			coupures += eteint and not noir and 1 or 0
			noir = eteint
			if os.clock() > debut + (c.coupures and 95 or 22) then manche.fin = os.clock() end
		end)
		jouerManche({ A }, r9, mz9)
		assert(recu("guide", id) == 1, id .. " : annoncé " .. recu("guide", id) .. " fois")
		assert(c.coupures and coupures >= 2 or not c.coupures and coupures == 0, id .. " : coupures " .. coupures)
		print("9. contrat " .. id .. " : bon")
	end
	for id in etat[A].aides do assert(id == "premiere" or CONFIG.Aides[id], "aide inconnue " .. id) end
	assert(etat[A].aides.touche, "les situations rencontrées ont été expliquées")
	-- les surnoms : le meilleur, un seul chacun
	etat[A].nuit, etat[B].nuit, etat[D].nuit = { butin = 90, gros = 3, tiroir = 5 }, { butin = 200, recu = 4 }, {}
	local l = table.concat(Partie.surnoms({ A, B, D }), "|")
	assert(l == A.DisplayName .. " : Nez creux (3 gros coups)|Bob : Roi du butin (200 pièces)|Dan : Touriste", l)
	effetClient.FireClient, CONFIG.Contrats, CONFIG.ChanceContrat = avant, tous, chance
	etat[A].chargeOk = false
	print("9. aide et surnoms : bon")
end

---- 6. Une erreur en pleine partie : le serveur ne reste pas bloqué
local r6 = Random.new(6)
local mz6 = construireMaison(genererPlan(r6), r6)
Partie.regler({ A }, mz6, r6)
local vraiTic = Partie.tic
Partie.tic = function() error("panne simulée") end
brancherPas(nil)
DEHORS.tenter({ A }, r6, mz6)
Partie.tic = vraiTic
assert(not manche and tableau:GetAttribute("EnManche") == nil and A:GetAttribute("EnPartie") ~= true and A:GetAttribute("Role") == nil, "apres une erreur, retour a la place")
print("6. reprise après une erreur : bon")
-- Un lieu qui ne se construit pas : une maison neuve, au manoir, et la partie part quand même
do
	local vrai, r, mz = Partie.regler, Random.new(8), nil
	mz = construireMaison(genererPlan(r), r)
	local rate = mz
	Partie.regler = function(j, m, g, secours) if not secours then error("lieu simulé en panne") end return vrai(j, m, g, secours) end
	local pret, r2, mz2 = DEHORS.regler({ A }, mz, r)
	assert(pret and mz2 ~= rate and mz2.lieu == "manoir" and not rate.dossier.Parent, "un lieu en panne bloque le départ")
	Partie.regler = function() error("tout en panne") end
	pret, r2, mz2 = DEHORS.regler({ A }, mz2, r2)
	assert(not pret and mz2.dossier.Parent, "deux pannes : retour à la file")
	Partie.regler = vrai
	mz2.dossier:Destroy()
	print("6. lieu en panne, départ sauvé : bon")
end
-- Le choix du lieu, du bouton (le même message que l'écran JOUER) jusqu'à la maison construite
do
	local dit = game:GetService("ReplicatedStorage").PasChezMoi.Action.OnServerEvent
	for _, j in { A, B } do j:SetAttribute("Lieu", nil) end
	etat[A].faits.manche = 0
	assert(Partie.prevu({ A }) == "Le manoir", "une première partie, sans vote : au manoir")
	etat[A].faits.manche = 1
	assert(Partie.prevu({ A }) == "Lieu au hasard", "ensuite, sans vote, pas de lieu annoncé")
	do -- la roue : une emote pas achetée est refusée, une achetée passe, un signal part, et rien ne bouge dans une cachette
		local e = etat[A]
		local avant = { e.possede.emote_dodo, e.equipe.emote }
		e.possede.emote_dodo, e.equipe.emote = nil, nil
		avancer(2) tirer(dit, A, "emote", "emote_dodo")
		assert(A:GetAttribute("Emote") == 507771019, "emote jamais achetée, jouée quand même")
		e.possede.emote_dodo = true
		avancer(0.3) tirer(dit, A, "emote", "emote_dodo")
		assert(A:GetAttribute("Emote") == "dodo", "emote achetée")
		avancer(2) tirer(dit, A, "emote", "aide")
		assert((A:GetAttribute("Signal") or ""):find("aide:", 1, true) == 1, "signal")
		local depart = A:GetAttribute("EmoteDepart")
		A:SetAttribute("Cache", true)
		avancer(0.3) tirer(dit, A, "emote", { "n'importe quoi" })
		assert(A:GetAttribute("EmoteDepart") == depart, "caché, il a bougé")
		A:SetAttribute("Cache", nil)
		e.possede.emote_dodo, e.equipe.emote = avant[1], avant[2]
		print("6. roue : bon")
	end
	for id, l in CONFIG.Lieux do
		avancer(0.3) tirer(dit, A, "vote", { "Lieu", id })
		assert(A:GetAttribute("Lieu") == id and Partie.prevu({ A, B }) == l.nom, "vote perdu : " .. id)
		local r = Random.new(3)
		local mz = construireMaison(genererPlan(r), r)
		local pret, _, mz2 = DEHORS.regler({ A }, mz, r)
		assert(pret and mz2 == mz and mz2.lieu == id and Partie.lieu == id, "lieu demandé " .. id .. ", obtenu " .. tostring(mz2.lieu))
		mz2.dossier:Destroy()
	end
	avancer(0.3) tirer(dit, A, "vote", { "Lieu", "lune" })
	assert(A:GetAttribute("Lieu") == nil, "un lieu inventé est refusé")
	arriver(B, { choix = { [tostring(B.UserId)] = { Lieu = "chateau", Difficulte = "impossible" } } })
	assert(B:GetAttribute("Lieu") == "chateau" and B:GetAttribute("Difficulte") == nil, "le choix suit le joueur d'un serveur à l'autre")
	B:SetAttribute("Lieu", nil)
	print("6. choix du lieu : bon")
end

---- 10. Talents et outils : chacun change sa valeur, et tout se remet en place
do
	brancherPas(nil)
	local e = etat[A]
	A:SetAttribute("Classe", "Brain") A:SetAttribute("Lieu", "manoir")
	local function essai(talents, outil, verifier)
		e.talents = talents
		A:SetAttribute("Outil", outil)
		local r, mz = maisonNeuve()
		Partie.regler({ A }, mz, r)
		local n, vu = 0, false
		brancherPas(function()
			n += 1
			if not manche or manche.finie or n ~= 3 then return end
			manche.reveil, vu = os.clock() + 999, true
			verifier(A.Character:FindFirstChildOfClass("Humanoid"))
			manche.finie, manche.perdue = true, true
		end)
		jouerManche({ A }, r, mz)
		assert(vu, "vérifié")
	end
	local function proche(a, b, quoi) assert(math.abs(a - b) < 0.02, quoi .. " : " .. a .. " au lieu de " .. b) end
	A:SetAttribute("Allure", "sprint")
	essai({}, nil, function(h)
		A:SetAttribute("Allure", "sprint")
		proche(Partie.vitesse(A), 22, "vitesse de base")
		assert(A:GetAttribute("Poche") == 0 and A:GetAttribute("Portee") == 0 and h.JumpHeight == CONFIG.Saut and A:GetAttribute("Projectile") == nil and A:GetAttribute("Griffes") == 0, "rien sans talent")
	end)
	essai({}, nil, function() -- dans un bassin : plus lent, et sans traces
		A:SetAttribute("Allure", "sprint")
		manche.maison.bassins = { { -999, 999, -999, 999 } }
		teleporter(A, CFrame.new(V(0, 3, 83))) Partie.tic()
		proche(Partie.vitesse(A), 22 * CONFIG.Eau.vitesse, "dans l'eau")
		manche.maison.bassins = nil Partie.tic()
		proche(Partie.vitesse(A), 22, "au sec")
	end)
	essai({ pattes = 3, dos = 3, ressort = 2, griffes = 1 }, "outil_haltere", function(h)
		A:SetAttribute("Allure", "sprint")
		proche(Partie.vitesse(A), 22 * 1.045, "pattes agiles")
		assert(Partie.vitesse(A) < 22 * CONFIG.BotCerf.poursuite[2], "le bot rattrape encore le meilleur voleur : " .. Partie.vitesse(A))
		proche(A:GetAttribute("Portee"), 1.5 + CONFIG.Aimant, "l'aimant et les doigts crochus : ses invites portent plus loin")
		proche(h.JumpHeight, CONFIG.Saut * 1.16, "ressorts") proche(A:GetAttribute("Griffes"), 0.7, "griffes")
	end)
	proche(A.Character:FindFirstChildOfClass("Humanoid").JumpHeight, CONFIG.Saut, "le saut redevient normal")
	assert(A:GetAttribute("Griffes") == nil, "griffes rangées")
	essai({}, "outil_sacoche", function() etat[A].poche = 100 Partie.lacher(A) assert(etat[A].poche == 75, "la doublure en sauve : " .. etat[A].poche) end)
	essai({}, "outil_balle", function()
		assert(A:GetAttribute("Projectile") == "Balle", "la balle en main")
		etat[A].cache = nil
		frapper(A, V(0, 0, -1))
		assert(A:GetAttribute("Projectile") == nil, "lancée")
		local balle
		for _, x in manche.maison.dossier:GetDescendants() do if x.Name == "Balle" then balle = x end end
		assert(balle, "la balle vole")
	end)
	A:SetAttribute("Outil", nil) e.talents = {}
	local cf = CFrame.new(0, 5, 0) -- il regarde vers -Z
	assert(aPortee(cf, V(0, 12, -3), {}) and aPortee(cf, V(0, 5, -7), {}), "perché sur un meuble : la hache monte")
	assert(not aPortee(cf, V(0, 5, 4), {}) and not aPortee(cf, V(0, 19, -2), {}), "ni dans le dos, ni à l'étage")
end
print("10. talents et outils : bon")

---- 11. Les pièces dans chaque lieu, l'appât du chasseur, et les dehors du château et des Backrooms
do
	brancherPas(nil)
	A:SetAttribute("Classe", "Brain") B:SetAttribute("Classe", "Brain") etat[D].preference = "cerf"
	for _, j in { A, B, D } do etat[j].talents = {} j:SetAttribute("Outil", nil) j:SetAttribute("Difficulte", "normal") end
	local function decorPresent(nom)
		for _, x in workspace.Decor:GetChildren() do if x.Name == nom then return true end end
		return false
	end
	for _, lieu in { "manoir", "backrooms", "chateau" } do
		for _, j in { A, B, D } do j:SetAttribute("Lieu", lieu) end
		local r, mz = maisonNeuve()
		assert(decorPresent("Haie") and decorPresent("Lierre"), "le décor de la rue est revenu avant " .. lieu)
		local avant, bains = {}, 0 -- la place de chaque meuble : son remplaçant ne doit pas déborder dans le passage (2,4 : une flaque ou une planche au sol)
		for _, m in mz.dossier:GetChildren() do
			if m:IsA("Model") then local t = m:GetExtentsSize() avant[m.Name] = math.max(avant[m.Name] or 0, t.X, t.Z) end
		end
		for _, a in mz.armoires do if a.ProximityPrompt.ObjectText == "Baignoire" then bains += 1 end end
		local cachettes = #mz.armoires
		assert(bains > 0, "une baignoire au départ")
		Partie.regler({ A, B, D }, mz, r)
		assert(mz.lieu == lieu, "lieu voulu")
		local changes, noms_bain = {}, { manoir = "Baquet", chateau = "Auge de pierre", backrooms = "Bacs à linge" }
		for _, m in mz.dossier:GetChildren() do
			local suffixe = "_" .. lieu -- le simulateur ne connaît pas les motifs de `match`
			local ancien = m:IsA("Model") and m.Name:sub(-#suffixe) == suffixe and m.Name:sub(1, #m.Name - #suffixe)
			if ancien then
				changes[ancien] = true
				local t = m:GetExtentsSize()
				assert(math.max(t.X, t.Z) < avant[ancien] + 2.4, m.Name .. " déborde : " .. t.X .. " " .. t.Z .. " au lieu de " .. avant[ancien])
				for _, p in m:GetChildren() do assert(not p.CanCollide and p.Anchored, m.Name .. " : la boîte d'origine suffit") end
			end
		end
		local n_changes = 0
		for _ in changes do n_changes += 1 end
		assert(n_changes >= (lieu == "backrooms" and 1 or 4), lieu .. " : " .. n_changes .. " meubles à lui")
		local bains_apres = 0
		for _, a in mz.armoires do if a.ProximityPrompt.ObjectText == noms_bain[lieu] then bains_apres += 1 end end
		print("cachettes", lieu, mz.plan, cachettes, #mz.armoires, bains, bains_apres)
		local meubles = 0 -- un lit ou une baignoire par cachette de ce genre, ni plus ni moins : on ne se glisse pas sous du vide
		for _, m in mz.dossier:GetChildren() do if m:IsA("Model") and (m.Name:sub(1, 3) == "Lit" or m.Name:sub(1, 9) == "Baignoire") then meubles += 1 end end
		local dedans = 0
		for _, a in mz.armoires do dedans += a:GetAttribute("Dedans") and 1 or 0 end
		assert(dedans == meubles, "cachettes sous un meuble : " .. dedans .. " pour " .. meubles .. " meubles")
		assert(#mz.armoires >= cachettes - (lieu == "backrooms" and 9 or 4), "trop de cachettes perdues : " .. #mz.armoires .. " sur " .. cachettes)
		local bati = 0
		for _, x in mz.dossier:GetDescendants() do
			if x.Name == "Rempart" or x.Name == "Niveau" then
				bati += 1
				if x:IsA("BasePart") and x.CanCollide then -- l'arrivée et l'allée jusqu'à la porte restent libres
					local p, t = x.Position, x.Size
					local rond = x.Shape == Enum.PartType.Cylinder
					local dx, dy, dz = (rond and t.Y or t.X) / 2, (rond and t.X or t.Y) / 2, t.Z / 2
					assert(p.Y + dy < 1.5 or p.Y - dy > 9 or math.abs(p.X) - dx > 3.2 or p.Z - dz > 94 or p.Z + dz < 57, "passage bouché en " .. p.X .. " " .. p.Y .. " " .. p.Z .. " taille " .. t.X .. " " .. t.Y .. " " .. t.Z)
				end
			end
		end
		assert((bati > 100) == (lieu ~= "manoir"), lieu .. " : " .. bati .. " pièces dehors")
		assert(decorPresent("Haie") == (lieu ~= "backrooms"), "haies retirées dans les Backrooms seulement")
		assert(decorPresent("Lierre") == (lieu ~= "backrooms"), "le lierre des tours")
		local n, vu = 0, false
		brancherPas(function()
			n += 1
			if not manche or manche.finie then return end
			if n == 3 then
				manche.reveil = os.clock() + 999
				assert(#manche.butins + #manche.caches <= CONFIG.Objets[2] and #manche.butins + #manche.caches >= CONFIG.Objets[2] * 0.6, "pièces de " .. lieu .. " : " .. #manche.butins)
				local coin = CONFIG.large(V(42, 0, 56))
				for _, q in manche.butins do
					assert(q.objet and q.objet:HasTag("Butin") and not q.objet.CanCollide, "une vraie pièce")
				end
				vu = true
				manche.finie, manche.perdue = true, true
			end
		end)
		chasse(D)
		jouerManche({ A, B, D }, r, mz)
		assert(vu, "vérifié : " .. lieu)
	end
	local _, mz = maisonNeuve()
	assert(decorPresent("Haie") and decorPresent("Voiture"), "tout le décor est revenu")
end
print("11. pièces, appâts et dehors : bon")

---- 12. les portes qu'on pousse
do
	local r, mz = maisonNeuve()
	local n, vu = 0, false
	brancherPas(function()
		n += 1
		if not manche or manche.finie or n < 3 then return end
		manche.reveil = os.clock() + 999
		local chasseur, raton = manche.proprio, nil
		for j in manche.intrus do raton = raton or j end
		local porte
		for _, p in mz.dossier:GetChildren() do
			porte = porte or p.Name == "Porte" and p.Position.Y > 0 and p.Position.Y < 10 and p:FindFirstChildOfClass("ProximityPrompt") and p or nil
		end
		local prompt, axe = porte:FindFirstChildOfClass("ProximityPrompt"), porte.CFrame.LookVector
		local function essai(recul, vitesse, allure)
			raton:SetAttribute("Allure", allure)
			teleporter(raton, CFrame.new(porte.Position - axe * recul))
			etat[raton].derniereposition = racine(raton).Position
			racine(raton).AssemblyLinearVelocity = vitesse
			Partie.tic()
			return prompt.ActionText == "Fermer"
		end
		assert(porte.CanCollide and prompt.ActionText == "Ouvrir", "fermée et solide au départ")
		assert(not essai(5, V(0, 0, 0)), "à l'arrêt : elle ne bouge pas")
		assert(not essai(5, axe * -16), "en s'éloignant : non plus")
		assert(not essai(12, axe * 16), "trop loin : non plus")
		teleporter(chasseur, CFrame.new(porte.Position - axe * 5)) racine(chasseur).AssemblyLinearVelocity = axe * 16
		racine(raton).AssemblyLinearVelocity = V(0, 0, 0) Partie.tic()
		assert(prompt.ActionText == "Ouvrir", "avant son départ, le chasseur n'ouvre rien")
		assert(essai(5, axe * 16) and not porte.CanCollide, "on marche dessus : elle s'ouvre et ne bloque plus")
		vu = true
		racine(raton).AssemblyLinearVelocity = V(0, 0, 0)
		manche.finie, manche.perdue = true, true
	end)
	chasse(D)
	jouerManche({ A, B, D }, r, mz)
	assert(vu, "vérifié")
end
print("12. portes : bon")

---- 13. l'avance des ratons : douze secondes où il ne peut rien, puis son cri ; et le fantôme d'un éliminé
do
	local envois, vraiFire = {}, effetClient.FireClient
	effetClient.FireClient = function(soi, j, nom, a, ...)
		if j == A and nom == "dire" then table.insert(envois, { os.clock(), a }) end
		return vraiFire(soi, j, nom, a, ...)
	end
	local function essai(cafe)
		local r, mz = maisonNeuve()
		local n, vraie, depart, pris = 0, nil, nil, nil
		etat[D].stock.cafe = cafe and 1 or nil
		table.clear(envois)
		brancherPas(function()
			n += 1
			if not manche or manche.finie then return end
			if not vraie then
				assert(manche.proprio == D, "Dan chasse")
				vraie, depart = avance, manche.reveil
				manche.contrat, manche.reveil, manche.prochaineFrappe = {}, os.clock() + 2, os.clock() + 2 -- le simulateur a pu laisser filer le vrai départ
				vitesseProprio()
			end
			etat[A].invulnerable = 0
			if manche.intrus[A] == "actif" then
				teleporter(D, CFrame.new(V(0, 4, 0))) teleporter(A, CFrame.new(V(0, 4, -3)))
				if os.clock() < manche.reveil then assert(D.Character.Humanoid.WalkSpeed > 5, "il marche déjà, sans pouvoir prendre") end
				manche.clicA = 0 Partie.cliquer(D, A.Character) -- il clique dessus sans arrêt : rien avant son départ
			elseif not pris then
				pris = os.clock() - manche.reveil
			elseif os.clock() > depart + 0.5 then -- son cri vient au vrai départ : l'attendre
				manche.finie, manche.perdue = true, true
			end
		end)
		chasse(D)
		jouerManche({ A, B, D }, r, mz)
		assert(pris and pris >= 0 and pris < 1.5, "pris " .. tostring(pris) .. " s après son départ")
		local cri -- le simulateur rattrape l'heure par bonds : un peu en retard, jamais en avance
		for _, e in envois do cri = cri or e[2] == "debut" and e[1] end
		assert(cri and cri >= depart - 0.1 and cri - depart < 2.5, "son cri : " .. tostring(cri) .. " au lieu de " .. depart)
		return vraie
	end
	local a = essai(false)
	assert(math.abs(a - CONFIG.DelaiProprio) < 0.6, "avance : " .. a)
	a = essai(true)
	assert(math.abs(a - CONFIG.DelaiProprio + CONFIG.Cafe) < 0.6 and etat[D].stock.cafe == 0, "le café : " .. a)
	effetClient.FireClient = vraiFire
	-- le fantôme
	local r, mz = maisonNeuve()
	local n, vu = 0, false
	brancherPas(function()
		n += 1
		if not manche or manche.finie or n ~= 3 then return end
		manche.intrus[A] = "attrape"
		Partie.hanter(A)
		local h1 = A:GetAttribute("Hante")
		assert(h1 and h1 > workspace:GetServerTimeNow(), "le placard claque")
		Partie.hanter(A) assert(A:GetAttribute("Hante") == h1, "une fois toutes les quinze secondes")
		vu = true
		manche.finie, manche.perdue = true, true
	end)
	jouerManche({ A }, r, mz)
	assert(vu, "vérifié")
end
print("13. son départ et le fantôme : bon")

---- 14. la peur : on détale plus vite, on frissonne près de lui, et le Flair fait briller
do
	local r, mz = maisonNeuve()
	local n, vu = 0, false
	brancherPas(function()
		n += 1
		if not manche or manche.finie or n ~= 3 then return end
		manche.contrat, manche.reveil = {}, 0
		local bot = manche.proprio
		local hc = racine(bot).Position
		local function place(x, v, allure)
			avancer(3)
			A:SetAttribute("Allure", allure or "sprint")
			teleporter(A, CFrame.new(hc + V(x, 0, 0)))
			racine(A).AssemblyLinearVelocity = V(v, 0, 0)
			etat[A].sur = nil
			Partie.tic()
			return Partie.vitesse(A)
		end
		local base = CONFIG.VitesseIntrus.sprint
		local function egal(a, b, quoi) assert(math.abs(a - b) < 0.02, quoi .. " : " .. a .. " au lieu de " .. b) end
		egal(place(20, 22), base * 1.1, "il file") assert(A:GetAttribute("Fuite") and A:GetAttribute("Frisson"), "il le sait")
		egal(place(20, -22), base, "vers le chasseur : rien")
		egal(place(50, 22), base, "trop loin : rien") assert(not A:GetAttribute("Frisson"), "trop loin : pas de frisson")
		egal(place(20, 14, "marche"), CONFIG.VitesseIntrus.marche, "en marchant : rien")
		bot:SetAttribute("Embuscade", true) egal(place(20, 22), base, "l'embuscade reste muette") assert(not A:GetAttribute("Frisson"), "ni frisson") bot:SetAttribute("Embuscade", nil)
		manche.reveil = math.huge
		egal(place(20, 22), base, "pas encore parti : pas d'elan") assert(A:GetAttribute("Frisson"), "mais on frissonne") manche.reveil = 0
		vu = true
		manche.finie, manche.perdue = true, true
	end)
	Partie.creerBot({ A })
	jouerManche({ A }, r, mz)
	assert(vu, "vérifié")
end
print("14. peur et lueur : bon")

---- 15. la boîte à musique et les nuits de suite
do
	-- Les nuits : trois victoires, puis une défaite ; le record reste, la prime monte puis plafonne.
	etat[A].chargeOk = true etat[A].faits = {}
	for k = 1, 3 do assert(Economie.nuits(A, true) == k, "nuit " .. k) end
	local n, gain = Salon.nuit({ A })
	assert(n == 4 and math.abs(gain - 1.45) < 0.001, "quatrieme nuit : " .. n .. ", x" .. gain)
	local reste, record = Economie.nuits(A, false)
	assert(reste == 1 and record == 3 and A:GetAttribute("Nuits") == 1, "une defaite : la moitie, le record reste")
	for _ = 1, 12 do Economie.nuits(A, true) end
	n, gain = Salon.nuit({ A }) assert(math.abs(gain - 1.75) < 0.001, "plafond") etat[A].faits = {} A:SetAttribute("Nuits", 0)
	-- La boîte à musique : le bot vient, s'arrête devant et écoute jusqu'à la fin ; de loin, ou pendant la dernière minute, elle ne le retient pas
	local r, mz = maisonNeuve()
	local k, vu = 0, false
	brancherPas(function()
		k += 1
		if not manche or manche.finie or k ~= 3 then return end
		manche.contrat, manche.reveil = {}, 0
		local boite, cle
		for _, d in mz.dossier:GetDescendants() do boite = d.Name == "BoiteMusique" and d or boite end
		assert(boite, "une boite dans la maison")
		for _, d in boite:GetDescendants() do cle = d.ClassName == "ProximityPrompt" and d or cle end
		assert(cle.HoldDuration == CONFIG.Berceuse.remonter, "il faut rester sans bouger")
		local bot, appels = manche.proprio, 0
		bot.entendre = function(nom) appels += nom == "leurre" and 1 or 0 end
		local function tour(ou, alarme)
			manche.sonne, manche.alarme, appels = 0, alarme, 0
			teleporter(bot, cle.Parent.CFrame + ou)
			tirer(cle.Triggered, A)
			return manche.sonne > 0
		end
		CONFIG.Berceuse.tours, k = 2, 3
		assert(not tour(V(60, 2, 0)) and appels >= 4, "de loin : elle l'appelle, sans le retenir (" .. appels .. ")")
		assert(tour(V(8, 2, 0)), "devant : il écoute")
		assert(not tour(V(8, 2, 0)), "deux tours, pas trois")
		vu = true
		manche.finie, manche.perdue = true, true
	end)
	Partie.creerBot({ A })
	jouerManche({ A }, r, mz)
	assert(vu, "vérifié")
end
print("15. boîte à musique et nuits : bon")

---- 16. Toucher, c'est prendre : le jumpscare tout de suite, sans coup ni mise à terre ; un plongeon passe
do
	local r, mz = maisonNeuve()
	local n, effets, coups = 0, {}, 0
	local avant = effetClient.FireClient
	effetClient.FireClient = function(soi, j, nom, ...)
		if j == A then table.insert(effets, nom) end
		return avant(soi, j, nom, ...)
	end
	etat[A].vie, etat[A].invulnerable = 2, 0
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		manche.contrat = {}
		if n == 3 then
			manche.reveil = os.clock() + 99 teleporter(manche.proprio, CFrame.new(V(0, 4, 0))) teleporter(A, CFrame.new(V(0, 4, -3)))
		elseif n == 5 then
			assert(manche.intrus[A] == "actif", "avant son départ, il n'attrape personne")
			manche.reveil, manche.sonne = 0, 0 etat[A].invulnerable = 0
			teleporter(manche.proprio, CFrame.new(V(0, 4, 0))) teleporter(A, CFrame.new(V(0, 4, -9)))
		elseif n == 6 then
			assert(manche.intrus[A] == "actif", "a neuf studs, il ne touche pas")
			-- le plongeon : du souffle, un geste, et un instant insaisissable
			etat[A].endurance, etat[A].plongeA = 60, 0
			tirer(demander, A, "plongeon")
			assert(etat[A].endurance == 60 - CONFIG.Plongeon.souffle and A:GetAttribute("Pose") == "plonge" and etat[A].invulnerable > os.clock(), "plongeon")
			tirer(demander, A, "plongeon")
			assert(etat[A].endurance == 60 - CONFIG.Plongeon.souffle, "pas deux de suite")
			teleporter(manche.proprio, CFrame.new(V(0, 4, 0))) teleporter(A, CFrame.new(V(0, 4, -3)))
			Partie.tic()
			assert(manche.intrus[A] == "actif", "il lui passe entre les pattes")
			etat[A].endurance, etat[A].plongeA = CONFIG.Plongeon.mini - 1, 0
			Partie.plonger(A) assert(etat[A].endurance == CONFIG.Plongeon.mini - 1, "à bout de souffle : non")
			etat[A].invulnerable = 0
		elseif n == 9 then
			assert(manche.intrus[A] == "choix", "touche : pris, " .. tostring(manche.intrus[A]))
			assert(table.find(effets, "attrape") and not table.find(effets, "aterre") and not table.find(effets, "touche"), "le jumpscare, et lui seul")
			coups = 1
			manche.finie, manche.perdue = true, true
		end
	end)
	Partie.creerBot({ A })
	jouerManche({ A }, r, mz)
	assert(coups == 1, "partie 16 allee au bout")
	effetClient.FireClient = avant
end
do -- un joueur chasseur : toucher ne suffit pas, il doit cliquer sur sa proie, et le serveur revérifie tout
	local r, mz = maisonNeuve()
	local n, etape = 0, 0
	etat[A].vie, etat[A].invulnerable = 2, 0
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		manche.contrat = {}
		local libre = function() return manche.intrus[A] == "actif" end
		local function clic(loin, qui) manche.clicA, manche.sonne, manche.occupe, etat[A].invulnerable = 0, 0, 0, 0 teleporter(D, CFrame.new(V(0, 4, 0))) teleporter(A, CFrame.new(V(0, 4, -loin))) Partie.cliquer(D, qui or A.Character) end
		if n == 3 then
			manche.reveil = os.clock() + 99
			clic(5) assert(libre(), "avant son départ, un clic ne prend pas")
			manche.reveil, etat[A].invulnerable = 0, 0
			teleporter(A, CFrame.new(V(0, 4, -3)))
		elseif n == 6 then
			assert(libre(), "toucher sans cliquer ne prend pas")
			assert(D:GetAttribute("IsHunter") == true and A:GetAttribute("IsHunter") == nil and A.Character:FindFirstChild("Hitbox") and not D.Character:FindFirstChild("Hitbox"), "rôles et silhouette")
			clic(13) assert(libre(), "trop loin") clic(5, "triche") assert(libre(), "n'importe quoi")
			manche.clicA = 0 Partie.cliquer(B, A.Character) assert(libre(), "un voleur ne prend personne")
			manche.clicA = os.clock() + 0.3 Partie.cliquer(D, A.Character) assert(libre(), "pas deux clics de suite")
			manche.clicA, etat[A].invulnerable = 0, os.clock() + 1 Partie.cliquer(D, A.Character) assert(libre(), "un plongeon passe")
			clic(5) assert(manche.intrus[A] == "choix", "cliquer dessus prend : " .. manche.intrus[A])
			etape = 1
			manche.finie, manche.perdue = true, true
		end
	end)
	chasse(D)
	jouerManche({ A, B, D }, r, mz)
	assert(etape == 1, "partie 16, joueur chasseur, allée au bout")
end
print("16. toucher, c'est prendre : bon")

---- 17. À trois contre un joueur : l'un tient, l'autre regarde, le chasseur en laisse filer un ; chacun a le bon écran et les bonnes pièces
do
	local bilans, vraiFire = {}, effetClient.FireClient
	effetClient.FireClient = function(soi, j, nom, a, ...)
		if nom == "resultat" then bilans[j] = a end
		return vraiFire(soi, j, nom, a, ...)
	end
	etat[D].preference, etat[D].dernierCerf = "cerf", nil
	for _, j in { A, B, D } do etat[j].chargeOk, etat[j].faits, etat[j].bouge = true, {}, false j:SetAttribute("EnFile", true) end
	local r, mz = maisonNeuve()
	Partie.regler({ A, B, D }, mz, r)
	local n, quand, avantA, prix, vus = 0, nil, nil, 0, 0
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		manche.contrat, manche.reveil = {}, os.clock() + 999
		if n == 3 then
			attraper(B)
			assert(manche.intrus[B] == "choix", "Bob peut encore se relever")
			quand = os.clock()
		elseif quand and manche.intrus[B] == "choix" then -- son écran dit « vu » : trop tôt, on l'ignore ; à temps, il est debout aussitôt
			tirer(demander, B, "vu")
			tirer(demander, B, "reanimer")
			assert((manche.intrus[B] == "actif") == (os.clock() >= quand + 1.9), "« vu » après " .. os.clock() - quand .. " s : " .. manche.intrus[B])
			vus += 1
		elseif quand and manche.intrus[B] == "actif" and os.clock() > quand + CONFIG.DureeCapture + CONFIG.Adieu + 0.5 then
			etat[B].invulnerable, etat[B].releves = 0, 0
			attraper(B)
			assert(manche.intrus[B] == "attrape", "la dernière fois, il est éliminé : " .. manche.intrus[B])
			quand = os.clock()
		elseif quand and manche.intrus[B] == "attrape" and os.clock() > quand + CONFIG.DureeCapture + 3 then
			assert(vus > 1, "« vu » jamais essayé : " .. vus)
			prix, avantA, etat[A].bouge = 40, etat[A].pieces.Value, true
			etat[A].poche, etat[A].ramasse = 40, 10
			teleporter(A, CFrame.new(V(0, 3, 83)))
			manche.fin = os.clock()
		end
	end)
	chasse(D)
	jouerManche({ A, B, D }, r, mz)
	effetClient.FireClient = vraiFire
	local a, b, d = bilans[A], bilans[B], bilans[D]
	assert(a.titre == "Tu as tenu" and a.gagne and a.camp == "raton", "Ana : " .. a.titre)
	assert(b.titre == "Les autres sont sortis sans toi" and not b.gagne, "Bob : " .. b.titre)
	assert(d.titre == "Ils t'ont échappé" and not d.gagne, "Dan : " .. d.titre)
	local gagne, attendu = etat[A].pieces.Value - avantA, (prix + CONFIG.Gains.Victoire + CONFIG.Gains.Dernier + CONFIG.Gains.Intact)
	assert(gagne >= attendu and (gagne - attendu) % 10 == 0, "pièces d'Ana : " .. gagne .. " au lieu de " .. attendu) -- en plus : un succès, et selon le jour une quête
	assert(a.meilleur == prix and etat[A].faits.record == prix and A:GetAttribute("Record") == prix, "son record")
	assert(A:GetAttribute("EnFile") == true and B:GetAttribute("EnFile") == nil, "qui n'a pas bougé ne repart pas")
	-- Caché jusqu'au bout sans rien voler : vivant, mais ni prime, ni nuit de plus
	r, mz = maisonNeuve()
	Partie.regler({ A }, mz, r)
	n, bilans[A] = 0, nil
	local avant, nuits = etat[A].pieces.Value, A:GetAttribute("Nuits")
	effetClient.FireClient = function(soi, j, nom, a, ...)
		if nom == "resultat" then bilans[j] = a end
		return vraiFire(soi, j, nom, a, ...)
	end
	brancherPas(function()
		n += 1
		if manche and not manche.finie and n == 3 then manche.reveil, manche.fin = os.clock() + 999, os.clock() end
	end)
	jouerManche({ A }, r, mz)
	effetClient.FireClient = vraiFire
	assert(bilans[A].gagne and bilans[A].titre:find("poches vides", 1, true) and bilans[A].nuits == nil and A:GetAttribute("Nuits") == nuits, "poches vides : " .. bilans[A].titre)
	assert(bilans[A].gains == 0 and etat[A].pieces.Value - avant < CONFIG.Gains.Victoire + 1, "pas de prime : " .. etat[A].pieces.Value - avant)
	for _, j in { A, B, D } do etat[j].chargeOk, etat[j].faits = false, {} end
	print("17. qui a tenu, qui regarde, qui n'a rien volé : bon")
end

---- 18. Équilibrage : camper fait craquer la maison, une cachette ne sert pas deux fois de suite; le dernier voleur le presse
do
	local r, mz = maisonNeuve()
	local bruits, bruit0, n, fini = 0, effetClient.FireClient, 0, false
	effetClient.FireClient = function(soi, j, nom, ...)
		if manche and j == manche.proprio and nom == "bruit" then bruits += 1 end
		return bruit0(soi, j, nom, ...)
	end
	Partie.regler({ A, B }, mz, r)
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		manche.contrat, manche.gele = {}, true
		etat[A].invulnerable, etat[B].invulnerable = os.clock() + 99, os.clock() + 99
		if n == 3 then
			manche.reveil = 0
			teleporter(manche.proprio, CFrame.new(V(0, 4, 30))) teleporter(A, CFrame.new(V(0, 4, 0)))
			etat[A].coin = nil Partie.tic()
			assert(etat[A].coin and etat[A].craque > os.clock() + CONFIG.Planque.delai * 0.8, "le compte commence")
			bruits = 0 etat[A].craque = os.clock() - 1 Partie.tic()
			assert(etat[A].craquements == 1 and bruits == 1, "la maison craque, il l'entend : " .. bruits)
			teleporter(A, CFrame.new(V(0, 4, -40))) Partie.tic()
			assert(etat[A].craquements == 0 and etat[A].craque > os.clock(), "changer de pièce remet le compte à zéro")
			local p = manche.maison.armoires[1]
			etat[A].prochaineCache = 0 surArmoire(A, p) assert(etat[A].cache == p, "caché")
			sortirArmoire(A) etat[A].prochaineCache = 0 surArmoire(A, p) assert(not etat[A].cache, "usée")
			p:SetAttribute("Usee", os.clock() - 1) surArmoire(A, p) assert(etat[A].cache == p, "de nouveau bonne") sortirArmoire(A)
			manche.alarme = nil tableau:SetAttribute("Libres", 3) assert(not Partie.serre(manche), "à trois, pas d'étau")
			tableau:SetAttribute("Libres", 1) assert(Partie.serre(manche), "le dernier debout")
			fini = true
			manche.fin = os.clock()
		end
	end)
	jouerManche({ A, B }, r, mz)
	effetClient.FireClient = bruit0
	assert(fini and not manche, "partie 18 pas jouée")
end
print("18. planque, cachette usée, outils enchaînés, étau : bon")

---- 19. Le chasseur est tiré au sort, et la chance affichée est la vraie
do
	for _, j in { A, B, D } do etat[j].preference, etat[j].dernierCerf, etat[j].stock.ticket = "auto", nil, nil end
	local function compter(numero, tours)
		local tirages, rng = { 0, 0, 0 }, Random.new(12)
		for _ = 1, tours do local k = Partie.choisirCerf({ A, B, D }, etat, numero, rng) tirages[k] += 1 end
		return tirages
	end
	local bot = Partie.partDuBot({ A, B, D }, etat)
	assert(bot == CONFIG.BotCerf.chance and Partie.partDuBot({ A }, etat) == 1, "la part de l'ordinateur")
	Partie.annoncerChances({ A, B, D }, etat, 10)
	assert(A:GetAttribute("Chance") == math.round(100 * (1 - bot) / 3), "à égalité : " .. A:GetAttribute("Chance") .. " %")
	etat[A].dernierCerf, etat[B].preference, etat[D].preference = 9, "raton", "cerf"
	Partie.annoncerChances({ A, B, D }, etat, 10)
	local a, b, d = A:GetAttribute("Chance"), B:GetAttribute("Chance"), D:GetAttribute("Chance")
	assert(a == 0 and d > 85 and b > 0 and b < 12 and a + b + d == 100, "il vient de l'être, il ne veut pas, il veut : " .. a .. " " .. b .. " " .. d)
	local t = compter(10, 1000)
	assert(t[1] == 0 and math.abs(t[2] / 10 - b) < 4 and math.abs(t[3] / 10 - d) < 4, "le tirage suit : " .. t[1] .. " " .. t[2] .. " " .. t[3])
	etat[B].stock.ticket = 1
	Partie.annoncerChances({ A, B, D }, etat, 10)
	assert(B:GetAttribute("Chance") == 100 and compter(10, 50)[2] == 50, "un ticket passe devant")
	etat[B].stock.ticket, etat[A].dernierCerf = nil, nil
	print("19. chance d'être le chasseur : bon")
end

---- 20. À un ou deux ratons, l'ordinateur complète la bande : ils ont un corps, se font prendre pour de bon, et la partie s'arrête avec le dernier vrai raton
CONFIG.Complices.bande = BANDE
do
	local r, mz = maisonNeuve()
	etat[A].preference, etat[D].preference = "auto", "auto"
	Partie.regler({ A }, mz, r)
	assert(math.abs(Partie.diff.duree - CONFIG.Durees[1] - (Partie.contrat.duree or 0)) < 1, "seul : la partie la plus courte")
	local n, vus, morts, pousse = 0, nil, {}, {}
	local avant = effetClient.FireClient
	effetClient.FireClient = function(soi, j, nom, ...)
		if j == A and nom == "mort" then table.insert(morts, { ... }) end
		return avant(soi, j, nom, ...)
	end
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		manche.contrat = {}
		vus = vus or manche.complices
		manche.reveil = os.clock() + 999
		teleporter(manche.proprio, CFrame.new(V(0, 4, 400))) -- loin : on regarde d'abord la bande au travail
		for _, c in vus do
			if manche.intrus[c] == "actif" then avancerBot(c) end
		end
		if not pousse.dedans then pousse.dedans = true Partie.tic() pousse.dedans = false end -- leur cerveau occupe le premier plan : c'est ici que la partie avance
		if n == 4 then
			assert(#vus == BANDE - 1 and #manche.butins + #manche.caches <= CONFIG.Objets[BANDE] and #manche.butins + #manche.caches >= CONFIG.Objets[BANDE] * 0.6, "bande : " .. #vus .. " copains, " .. #manche.butins .. " pièces")
			local classes = { [A:GetAttribute("Classe")] = true }
			for _, c in vus do
				assert(c.Character:HasTag("Complice") and c:GetAttribute("Role") == "intrus" and c.Character:FindFirstChild("HumanoidRootPart"), c.DisplayName .. " : son corps")
				assert(not classes[c:GetAttribute("Classe")], "deux fois la même classe")
				classes[c:GetAttribute("Classe")] = true
			end
		elseif n > 4 and not morts.fait and os.clock() > manche.debut + 8 then
			morts.fait = true
			local c = vus[1]
			attraper(c)
			assert(manche.intrus[c] == "attrape", "pris, il ne se relève pas")
			assert(#morts == 1 and morts[1][2] == c:GetAttribute("Classe"), "tout le monde l'entend")
			Partie.degats(vus[2], 9, V(0, 0, 0))
			assert(manche.intrus[vus[2]] == "attrape", "le chasseur les prend comme les autres")
			assert(manche.intrus[A] == "actif" and not manche.finie, "la partie continue pour le vrai raton")
			manche.fin = os.clock() + 0.5
		end
	end)
	jouerManche({ A }, r, mz)
	effetClient.FireClient = avant
	assert(morts.fait, "partie 20 allée au bout")
	for _, c in vus do
		assert(etat[c] == nil and c.Character.Parent == nil, "rangé")
	end
	print("20. la bande de l'ordinateur : bon") -- ce qu'ils ramassent se voit avec jouer.sh (« argent » moins « moi »)
	-- Seul, et chasseur : trois ratons de l'ordinateur en face ; tous pris, il gagne
	r, mz = maisonNeuve()
	etat[D].preference, etat[D].stock.ticket = "cerf", nil
	assert(Partie.partDuBot({ D }, etat) == 0, "seul, il peut demander à chasser")
	Partie.regler({ D }, mz, r)
	local bilan
	effetClient.FireClient = function(soi, j, nom, a, ...)
		if j == D and nom == "resultat" then bilan = a end
		return avant(soi, j, nom, a, ...)
	end
	n, vus = 0, nil
	brancherPas(function()
		n += 1
		if not manche or manche.finie then return end
		vus = manche.complices
		if n == 3 then
			assert(manche.proprio == D and #vus == BANDE, "chasseur contre " .. #vus)
		elseif n > 3 and n <= 3 + BANDE then
			etat[vus[n - 3]].invulnerable = 0
			attraper(vus[n - 3])
		end
	end)
	jouerManche({ D }, r, mz)
	effetClient.FireClient = avant
	assert(bilan and bilan.gagne and bilan.titre == "La nuit est à toi", "il gagne : " .. tostring(bilan and bilan.titre))
	etat[D].preference = "auto"
	print("20. seul, en chasseur : bon")
end

print("TOUT BON : manches")
