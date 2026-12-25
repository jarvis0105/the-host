-- Trash Bandits — boîte à outils d'interface partagée par les scripts clients. À mettre dans ReplicatedStorage (ModuleScript nommé Interface).
-- Palette, polices, cadres, boutons et icônes dessinées à la main : tout l'écran se ressemble parce que tout passe par ici.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local joueur = Players.LocalPlayer
local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
local camera = workspace.CurrentCamera
local ecran = joueur:WaitForChild("PlayerGui")
local UI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
-- Anthracite, sang, et l'orange des fenêtres. Le violet reste une petite touche.
local C = {
	NUIT = rgb(13, 15, 20), FOND = rgb(27, 30, 38), ETEINT = rgb(72, 67, 70), CUIR = rgb(47, 34, 27), LAITON = rgb(92, 84, 90), JAUNE = rgb(255, 181, 46), CREME = rgb(206, 196, 180),
	OS = rgb(239, 230, 210), SANG = rgb(206, 22, 44), ROUILLE = rgb(239, 59, 47), MOUSSE = rgb(74, 170, 84), VIOLET = rgb(112, 58, 190), BLANC = Color3.new(1, 1, 1),
}
UI.C, UI.rgb = C, rgb
UI.HUD = Font.fromEnum(Enum.Font.SpecialElite) -- en partie : une machine à écrire, un rapport de police
UI.TITRE = Font.fromEnum(Enum.Font.DenkOne) -- les menus et la décharge
UI.CORPS = UI.TITRE
UI.H = { OS = rgb(239, 230, 210), CENDRE = rgb(163, 155, 140), ETEINT = rgb(98, 92, 84), CHARBON = rgb(16, 19, 26), JAUNE = rgb(255, 181, 46), ROUGE = rgb(239, 59, 47), CARTON = rgb(214, 176, 124), FEUTRE = rgb(62, 40, 24) }
UI.secousses = true -- réglage du joueur : secousses de caméra et flashs
UI.details = true -- réglage du joueur : pluie, poussière, clair de lune, lustres qui bougent
local NUIT, ETEINT, CUIR, JAUNE, OS, SANG, ROUILLE, MOUSSE = C.NUIT, C.ETEINT, C.CUIR, C.JAUNE, C.OS, C.SANG, C.ROUILLE, C.MOUSSE

-- Deux groupes de sons, réglables dans le menu.
local function groupe(nom)
	local g = Instance.new("SoundGroup")
	g.Name, g.Parent = nom, SoundService
	return g
end
UI.musique, UI.effets = groupe("Musique"), groupe("Effets")
local function ranger(s)
	if s:IsA("Sound") and not s.SoundGroup then
		s.SoundGroup = s.Name == "MusiqueAmbiance" and UI.musique or UI.effets
	end
end
workspace.DescendantAdded:Connect(ranger)
for _, d in workspace:GetDescendants() do
	ranger(d)
end
-- L'image d'une partie : la lumière du lieu, sa brume, un grain de pellicule, et les néons en fin de vie. `lieu` est nil à la décharge.
local Lighting = game:GetService("Lighting")
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local NOIR, hasard = rgb(24, 24, 32), Random.new()
local etalonnage, grain, voile, enCours, anime
function UI.penombre(lieu, noir) -- on lit toute la pièce sans lampe ; courant coupé, la lampe redevient indispensable
	return noir and NOIR or (CONFIG.Ambiances[lieu or ""] or CONFIG.Ambiances.manoir).ambiante
end
local function grener() -- quinze images par seconde suffisent : le grain saute, il ne glisse pas
	anime = true
	while enCours do
		grain.Visible = UI.details
		if UI.secousses then
			grain.Position = UDim2.fromOffset(-hasard:NextInteger(0, 419), -hasard:NextInteger(0, 419))
		end
		task.wait(1 / 15)
	end
	anime = false
end
function UI.faiblir(tubes, forces, t) -- jamais un signal : ce sont toujours les mêmes tubes, chasseur ou pas
	for k, p in tubes do
		local l = p:FindFirstChildWhichIsA("Light")
		forces[p] = forces[p] or l and l.Brightness
		local allume = not UI.secousses or math.noise(t * 0.9, k * 7.3) > -0.12 and math.noise(t * 11, k * 3.1) > -0.32
		p.LocalTransparencyModifier = allume and 0 or 0.75
		if l and forces[p] then
			l.Brightness = allume and forces[p] or forces[p] * 0.12
		end
	end
end
local function gresiller()
	local tubes = game:GetService("CollectionService"):GetTagged("NeonFatigue")
	local forces = {}
	while enCours == "backrooms" do
		UI.faiblir(tubes, forces, os.clock())
		task.wait(0.07)
	end
	for p, force in forces do
		local l = p.Parent and p:FindFirstChildWhichIsA("Light")
		if l then
			l.Brightness = force
		end
	end
end
function UI.ambiance(lieu, noir)
	local a = lieu and (CONFIG.Ambiances[lieu] or CONFIG.Ambiances.manoir)
	if not etalonnage then
		etalonnage = Instance.new("ColorCorrectionEffect")
		etalonnage.Name, etalonnage.Parent = "Lieu", Lighting
		local gui = Instance.new("ScreenGui")
		gui.Name, gui.IgnoreGuiInset, gui.DisplayOrder, gui.ResetOnSpawn = "Grain", true, -6, false
		grain = Instance.new("ImageLabel")
		grain.BackgroundTransparency, grain.Image, grain.ImageTransparency = 1, "rbxassetid://122228596629378", CONFIG.GrainImage
		grain.ScaleType, grain.TileSize, grain.Size = Enum.ScaleType.Tile, UDim2.fromOffset(420, 420), UDim2.new(1, 420, 1, 420) -- la taille de l'image : réduite, le grain se lisse et disparaît
		grain.Parent, gui.Parent = gui, ecran
		voile = Lighting:FindFirstChildOfClass("Atmosphere")
	end
	etalonnage.Enabled, grain.Visible = a ~= nil, a ~= nil and UI.details
	if a then
		etalonnage.Contrast, etalonnage.Saturation, etalonnage.TintColor = a.contraste, a.saturation, a.teinte
	end
	local b = a and a.brume
	if voile then -- Roblox n'affiche pas les deux brouillards à la fois
		voile.Parent = not b and Lighting or nil
	end
	Lighting.FogStart, Lighting.FogEnd = b and b[1] or 0, b and b[2] or 100000
	Lighting.FogColor = b and (noir and NOIR:Lerp(Color3.new(), 0.6) or b[3]) or Color3.new()
	if enCours ~= lieu then
		enCours = lieu
		if lieu and not anime then
			task.spawn(grener)
		end
		if lieu == "backrooms" then
			task.spawn(gresiller)
		end
	end
end
-- Le silence total, d'un coup : les bruits brefs s'arrêtent net, tout le reste se tait `duree` secondes ; la musique, elle, revient en douceur.
function UI.taire(duree)
	for _, s in script:GetChildren() do
		if s:IsA("Sound") then
			s:Destroy()
		end
	end
	for _, g in { UI.musique, UI.effets } do
		local e = g:FindFirstChild("Silence") or Instance.new("EqualizerSoundEffect")
		e.Name, e.LowGain, e.MidGain, e.HighGain, e.Priority, e.Parent = "Silence", -80, -80, -80, 9, g
		if g == UI.musique then
			TweenService:Create(e, TweenInfo.new(2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, duree), { LowGain = 0, MidGain = 0, HighGain = 0 }):Play()
			Debris:AddItem(e, duree + 2)
		else
			Debris:AddItem(e, duree)
		end
	end
end
local vibreurs = {}
function UI.vibrer(genre) -- manette et téléphone : « GameplayCollision », « GameplayExplosion », « UIClick »… Sans moteur, il ne se passe rien
	if UI.secousses == false then
		return
	end
	pcall(function()
		local h = vibreurs[genre]
		if not h then
			h = Instance.new("HapticEffect")
			h.Type, h.Parent = Enum.HapticEffectType[genre], workspace
			vibreurs[genre] = h
		end
		h:Play()
	end)
end
function UI.son(id, volume, vitesse, debut)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.SoundGroup, s.Parent = "rbxassetid://" .. id, volume or 0.6, UI.effets, script
	s.PlaybackSpeed, s.TimePosition = vitesse or 1, debut or 0
	s:Play()
	Debris:AddItem(s, 8)
	return s
end
-- Les musiques de fin : { numéro, volume, vitesse, premier temps, durée d'un temps }. Le banjo est ralenti de 128 à 120 battements par minute, l'allure des danses.
UI.AIRS = { raton = { 1836262281, 0.32, 0.9375, 0.112, 0.46875 }, chasseur = { 1841982236, 0.65, 1 } }
function UI.air(nom, encore) -- joue tant que `encore` répond oui (trois secondes de battement, le temps que le bilan arrive), l'ambiance s'efface dessous
	local a, avant, ambiance = UI.AIRS[nom], UI.enAir, workspace:FindFirstChild("MusiqueAmbiance")
	if avant then
		avant:Destroy()
	end
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Volume, s.PlaybackSpeed, s.Looped, s.SoundGroup, s.Parent = "AirDeFin", "rbxassetid://" .. a[1], a[2], a[3], true, UI.musique, game:GetService("SoundService")
	UI.enAir = s
	s:Play()
	if a[4] then
		s.TimePosition = a[4] + a[5] * (workspace:GetServerTimeNow() * 2 % 1) -- sur le même temps que les danseurs
	end
	if ambiance then
		UI.animer(ambiance, 0.4, { Volume = 0 })
	end
	local vu, lien = os.clock(), nil
	lien = game:GetService("RunService").Heartbeat:Connect(function()
		local oui = encore()
		if oui then
			vu = os.clock()
		end
		if UI.enAir ~= s then
			lien:Disconnect() -- une autre musique a pris la suite
		elseif oui == false or os.clock() - vu > 3 then
			lien:Disconnect()
			UI.enAir = nil
			UI.animer(s, 1.2, { Volume = 0 })
			Debris:AddItem(s, 1.3)
			if ambiance and Players.LocalPlayer:GetAttribute("EnPartie") ~= true then
				UI.animer(ambiance, 1.5, { Volume = 0.08 })
			end
		end
	end)
end
-- Les pas d'un chasseur qui s'est payé une trace : quelques éclats au ras du sol, trois secondes, repris à tour de rôle.
local eclats, tourEclat = {}, 0
function UI.empreinte(id, pied)
	local a = Catalogue.ParId[id]
	if not (a and a.trace) then
		return
	end
	local filtre = RaycastParams.new()
	filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { pied.Parent }, true
	local sol = workspace:Raycast(pied.Position + Vector3.new(0, 1, 0), Vector3.new(0, -4, 0), filtre)
	if not sol then
		return
	end
	local couleur, matiere, n = table.unpack(a.trace)
	for k = 1, n do
		tourEclat = tourEclat % 60 + 1
		local p = eclats[tourEclat]
		if not (p and p.Parent) then
			p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Empreinte", true, false, false, false, false
			p.Parent = workspace
			eclats[tourEclat] = p
		end
		local sens = pied.CFrame.LookVector
		local angle, ecart = math.atan2(-sens.X, -sens.Z) + (n > 1 and math.random() * 6 or 0), n > 1 and Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 1.5 or Vector3.zero
		p.Size, p.Color, p.Material = n > 1 and Vector3.new(0.22 + math.random() * 0.2, 0.03, 0.3 + math.random() * 0.24) or Vector3.new(0.62, 0.03, 1.35), couleur:Lerp(Color3.new(), math.random() * 0.3), matiere
		p.CFrame = CFrame.new(sol.Position + ecart + Vector3.new(0, 0.02 + tourEclat * 0.0006, 0)) * CFrame.Angles(0, angle, 0)
		p.Transparency = n > 1 and 0 or 0.2
		TweenService:Create(p, TweenInfo.new(3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Transparency = 1 }):Play()
	end
end
-- La fête se saute : une fois tout le monde d'accord, le serveur passe au bilan.
function UI.passer(encore, action)
	local gui = UI.ecran("Passer", 21)
	UI.adapter(gui)
	local dit = UI.texte(gui, "Saute pour passer", UDim2.fromOffset(300, 26), UDim2.new(0.5, -150, 1, -44), 21, C.OS, UI.HUD)
	local saut = game:GetService("UserInputService").JumpRequest:Connect(function()
		if UI.lu(dit) ~= "On attend les autres…" then
			dit.Text = "On attend les autres…"
			action:FireServer("passer")
		end
	end)
	local lien
	lien = game:GetService("RunService").Heartbeat:Connect(function()
		if not encore() then
			lien:Disconnect()
			saut:Disconnect()
			gui:Destroy()
		end
	end)
end
-- Éliminé mais utile : un bouton pour faire claquer un placard, au-dessus de la barre « Regarder la partie ».
function UI.fantome(barre, action)
	local joueur, tableau = Players.LocalPlayer, game:GetService("ReplicatedStorage"):WaitForChild("PartieEnCours")
	local b, mot = UI.bouton(barre, " ", JAUNE, UDim2.fromOffset(280, 46), UDim2.fromOffset(70, -56), function()
		action:FireServer("hanter")
	end)
	mot = mot or b
	task.spawn(function()
		while b.Parent do
			b.Visible = joueur:GetAttribute("Statut") == "attrape" and tableau:GetAttribute("EnManche") == true
			local reste = math.ceil((joueur:GetAttribute("Hante") or 0) - workspace:GetServerTimeNow())
			mot.Text = reste > 0 and "Encore " .. reste .. " s" or "Faire claquer un placard"
			task.wait(0.5)
		end
	end)
end
-- La fête de fin se filme de face. En première personne, Roblox tourne le corps dans le sens de la caméra : il lui montrait donc le dos.
function UI.deFace(encore)
	local perso = Players.LocalPlayer.Character
	local humain, racine = perso and perso:FindFirstChildOfClass("Humanoid"), perso and perso:FindFirstChild("HumanoidRootPart")
	if not (humain and racine) then
		return
	end
	humain.AutoRotate = false
	local lien
	lien = game:GetService("RunService").Heartbeat:Connect(function()
		if not encore() or not racine.Parent then
			lien:Disconnect()
			humain.AutoRotate = true
		elseif racine.CFrame.LookVector.Z < 0.99 then
			racine.CFrame = CFrame.lookAlong(racine.Position, Vector3.zAxis)
		end
	end)
end
function UI.animer(objet, duree, props, style, sens)
	local t = TweenService:Create(objet, TweenInfo.new(duree, style or Enum.EasingStyle.Quad, sens or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

-- La peur par l'oreille, chez soi seulement : un grondement sourd, des bruits au loin qui ne veulent rien dire, et lui, qu'on entend respirer avant de le voir.
-- En embuscade, il ne s'entend pas. `f` : Frayeurs, dans Config.
-- Une phrase qui se tape toute seule dans un coin de l'écran, puis s'efface. `bas` : au milieu, en bas (quand on est pris).
function UI.murmure(mots, bas)
	local ecran = UI.ecran("Murmure", bas and 90 or 9, true)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency, t.FontFace, t.TextSize, t.TextColor3, t.TextStrokeTransparency = 1, UI.HUD, bas and 34 or 25, Color3.fromRGB(226, 218, 206), 0.75
	t.AnchorPoint, t.Size, t.TextTransparency, t.Text, t.Parent = Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0, 44), bas and 0.05 or 0.3, mots, ecran
	local ici = bas and Vector2.new(0.5, 0.86) or Vector2.new((math.random() < 0.5 and 0.24 or 0.76) + (math.random() - 0.5) * 0.1, 0.3 + math.random() * 0.3)
	t.Position = UDim2.fromScale(ici.X, ici.Y)
	local n = #t.Text
	t.MaxVisibleGraphemes = 0
	UI.animer(t, n * 0.075, { MaxVisibleGraphemes = n }, Enum.EasingStyle.Linear)
	UI.animer(t, n * 0.075 + 2.2, { Position = UDim2.fromScale(ici.X, ici.Y - 0.012) }, Enum.EasingStyle.Linear) -- il flotte, à peine
	task.delay(n * 0.075 + 1.4, UI.animer, t, 0.9, { TextTransparency = 1, TextStrokeTransparency = 1 })
	Debris:AddItem(ecran, n * 0.075 + 2.4)
end
function UI.hanter(f)
	local dossier = Instance.new("Folder") -- à part : `taire` arrête ce qui est posé dans le script
	dossier.Name, dossier.Parent = "Frayeur", script
	local function boucle(d)
		local s = Instance.new("Sound")
		s.SoundId, s.Looped, s.Volume, s.PlaybackSpeed, s.SoundGroup, s.Parent = "rbxassetid://" .. d[1], true, 0, d[3] or 1, UI.effets, dossier
		return s
	end
	local fond = boucle(f.fond)
	local voix, souffle, chez, mots, parle
	local poursuivi, calme, dernier, prochain, suite = false, 0, -60, 0, 0
	local function pres(ici) -- le chasseur le plus proche, s'il ne se cache pas
		local mieux, distance = nil, f.portee
		local corps = game:GetService("CollectionService"):GetTagged("CerfBot")
		for _, j in Players:GetPlayers() do
			if j:GetAttribute("Role") == "proprio" and j.Character then
				table.insert(corps, j.Character)
			end
		end
		for _, m in corps do
			local h = m:FindFirstChild("HumanoidRootPart")
			local d = h and (h.Position - ici).Magnitude or math.huge
			if d < distance and not (Players:GetPlayerFromCharacter(m) or m):GetAttribute("Embuscade") then
				mieux, distance = h, d
			end
		end
		return mieux
	end
	local function respirer(h)
		chez = h
		if souffle then
			souffle:Destroy()
		end
		souffle = h and boucle(voix)
		if souffle then
			souffle.RollOffMode, souffle.RollOffMinDistance, souffle.RollOffMaxDistance, souffle.Parent = Enum.RollOffMode.InverseTapered, 7, f.portee, h
			souffle:Play()
			UI.animer(souffle, 0.8, { Volume = voix[2] })
		end
	end
	local H = {}
	function H.entrer(chasseur, raton)
		H.sortir()
		fond:Play()
		UI.animer(fond, 6, { Volume = f.fond[2] * (raton and 1 or 0.5) })
		if not raton then
			return
		end
		task.spawn(function() -- un cri qui se charge au moment de crier arrive trop tard
			local liste = {}
			for _, q in { f.vu, f.attente, table.unpack(f.cri[chasseur] or f.cri.cerf) } do
				table.insert(liste, boucle(q))
			end
			game:GetService("ContentProvider"):PreloadAsync(liste)
			for _, s in liste do
				s:Destroy()
			end
		end)
		voix, prochain = f.souffle[chasseur] or f.souffle.cerf, os.clock() + f.tous[1]
		if voix == f.souffle.cerf and CONFIG.Effets.souffle > 0 then
			voix = { CONFIG.Effets.souffle, 1.1 }
		end
		mots, parle = CONFIG.Murmures[chasseur], os.clock() + CONFIG.Murmures.tous[1]
	end
	function H.tic() -- appelé à chaque image, agit quatre fois par seconde
		local t = os.clock()
		if not voix or t < suite then
			return
		end
		suite = t + 0.25
		local ici = camera.CFrame.Position
		local h = pres(ici)
		if h ~= chez then -- parti, ou à l'affût : plus un bruit, tout de suite
			respirer(h)
		end
		if calme > 0 and t > calme then
			calme = 0
			UI.animer(fond, 8, { Volume = f.fond[2] })
		end
		if mots and t > parle then -- tiré au sort, jamais lié à la place du chasseur : ce n'est pas une alerte
			parle = t + CONFIG.Murmures.tous[1] + math.random() * (CONFIG.Murmures.tous[2] - CONFIG.Murmures.tous[1])
			UI.murmure(mots[math.random(#mots)])
		end
		if t > prochain then
			prochain = t + f.tous[1] + math.random() * (f.tous[2] - f.tous[1])
			if not h and not poursuivi then
				local q, a = f.loin[math.random(#f.loin)], math.rad(math.random() * 200 - 100)
				local p = Instance.new("Part") -- dans le dos ou sur le côté, jamais devant
				p.Name, p.Size, p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = "AuLoin", Vector3.one, 1, true, false, false, false
				p.CFrame = CFrame.new(ici) * camera.CFrame.Rotation * CFrame.new(math.sin(a) * 50, 4, math.cos(a) * 50)
				local s = boucle(q)
				s.Looped, s.Volume, s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = false, q[2], Enum.RollOffMode.InverseTapered, 24, 160, p
				p.Parent = workspace
				s:Play()
				Debris:AddItem(p, 18)
			end
		end
	end
	function H.sortir()
		respirer(nil)
		voix, poursuivi, calme = nil, false, 0
		UI.animer(fond, 1.5, { Volume = 0 })
	end
	function H.poursuite(oui)
		if oui == poursuivi then
			return
		end
		poursuivi = oui
		if oui then
			if os.clock() > dernier + 14 then
				dernier = os.clock()
				UI.son(f.vu[1], f.vu[2])
			end
		else -- semé : même le grondement s'arrête, et on se demande où il est
			calme = os.clock() + 5
			UI.animer(fond, 0.4, { Volume = 0 })
		end
	end
	return H
end

function UI.ecran(nom, ordre, plein)
	local g = Instance.new("ScreenGui")
	g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder, g.Parent = nom, false, plein == true, ordre, ecran
	return g
end
-- PC, téléphone, console : l'interface est dessinée pour 1280 × 760 et suit la taille de l'écran.
-- mini : au doigt, l'échelle ne descend pas plus bas, sinon les textes deviennent illisibles sur un téléphone.
-- UI.taille : le réglage « Taille de l'affichage », pour ce qui se lit en partie (les écrans donnés avec `mini`).
UI.taille, UI.champ = 1, 0
local aRedessiner = {}
function UI.agrandir(taille)
	UI.taille = taille
	for _, f in aRedessiner do
		f()
	end
end
function UI.adapter(gui, mini)
	local e = Instance.new("UIScale")
	e.Parent = gui
	local function maj()
		local v = camera.ViewportSize
		e.Scale = math.clamp(math.min(v.Y / 760, v.X / 1280), mini and UserInputService.PreferredInput == Enum.PreferredInput.Touch and mini or 0.42, 1.6) * (mini and UI.taille or 1)
	end
	maj()
	if mini then
		table.insert(aRedessiner, maj)
		UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(maj)
	end
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(maj)
	return e
end
function UI.cadre(parent, props)
	local f = Instance.new(props.Classe or "Frame")
	props.Classe = nil
	f.BorderSizePixel = 0
	for k, v in props do
		f[k] = v
	end
	f.Parent = parent
	return f
end
local cadre = UI.cadre
function UI.arrondir(objet, rayon, epaisseur, couleur)
	local coin = Instance.new("UICorner")
	coin.CornerRadius = UDim.new(0, rayon)
	coin.Parent = objet
	if epaisseur ~= 0 then
		local trait = Instance.new("UIStroke")
		trait.Thickness, trait.Color, trait.ApplyStrokeMode, trait.Parent = epaisseur or 2, couleur or C.LAITON, Enum.ApplyStrokeMode.Border, objet
	end
end
local arrondir = UI.arrondir
-- La plaque de tout le jeu, HUD et menus : charbon, coins ronds, liseré crème à peine visible.
function UI.lisere(objet, rayon)
	arrondir(objet, rayon or 14, 1.5, UI.H.OS)
	objet.UIStroke.Transparency = 0.82
	return objet
end
function UI.panneau(parent, taille, position, ancre, rayon)
	return UI.lisere(cadre(parent, { Size = taille, Position = position, AnchorPoint = ancre or Vector2.zero, BackgroundColor3 = UI.H.CHARBON, BackgroundTransparency = 0.12 }), rayon)
end
-- Ruban de chantier : des bandes jaunes et noires en un seul cadre.
function UI.ruban(parent, taille, position, ancre)
	local r = cadre(parent, { Size = taille, Position = position, AnchorPoint = ancre or Vector2.zero, BackgroundColor3 = C.BLANC, BorderSizePixel = 0 })
	local points = {}
	for k = 0, 8 do
		local c = k % 2 == 0 and C.JAUNE or C.NUIT
		table.insert(points, ColorSequenceKeypoint.new(k == 0 and 0 or k / 9 + 0.002, c))
		table.insert(points, ColorSequenceKeypoint.new((k + 1) / 9, c))
	end
	local d = Instance.new("UIGradient")
	d.Rotation, d.Color, d.Parent = 35, ColorSequence.new(points), r
	return r
end
-- Ce qui est choisi (skin, classe) se voit à son contour jaune ; `non` : l'inverse.
function UI.choisir(objet, non)
	local trait = objet.UIStroke
	trait.Thickness, trait.Color, trait.Transparency = non and 1.5 or 3, non and UI.H.OS or C.JAUNE, non and 0.82 or 0
end
function UI.degrade(objet, haut, bas, angle)
	local d = Instance.new("UIGradient")
	d.Rotation, d.Color, d.Parent = angle or 90, ColorSequence.new(haut, bas), objet
	return d
end
function UI.texte(parent, contenu, taille, position, tailleTexte, couleur, police)
	local t = cadre(parent, { Classe = "TextLabel", BackgroundTransparency = 1, Size = taille, Position = position or UDim2.new(), FontFace = police or UI.TITRE, Text = contenu, TextColor3 = couleur or OS, TextScaled = true })
	local trait = Instance.new("UIStroke")
	trait.Color, trait.Thickness, trait.Parent = NUIT, math.clamp((tailleTexte or 40) / 32, 0.7, 2.5), t
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize, limite.Parent = tailleTexte or 40, t
	return t
end
local texte = UI.texte
function UI.gauche(t)
	t.TextXAlignment = Enum.TextXAlignment.Left
	return t
end

---------------------------------------------------------------- Icônes maison : dessinées avec des formes, sans emoji ni image

-- Une forme = { x, y, largeur, hauteur, couleur, arrondi (0 à 0.5), rotation } sur une grille de 100. `rot` tourne le dessin entier.
local GRIS, GRIS_CLAIR, PEAU_, MIEL = rgb(104, 100, 98), rgb(176, 168, 156), rgb(170, 134, 108), rgb(138, 104, 54)
local function barres(couleur, hauteurs)
	local l = {}
	for k, h in hauteurs do
		l[k] = { k * 25 - 12.5, 50, 13, h, couleur }
	end
	return l
end
local ICONES = {
	coeur = { { 32, 36, 44, 44, SANG }, { 68, 36, 44, 44, SANG }, { 50, 50, 50, 50, SANG, 0.12, 45 }, { 28, 30, 12, 12, OS } },
	vide = { { 32, 36, 44, 44, ETEINT }, { 68, 36, 44, 44, ETEINT }, { 50, 50, 50, 50, ETEINT, 0.12, 45 } },
	cerf = { { 18, 22, 9, 40, OS, 0.4, -24 }, { 82, 22, 9, 40, OS, 0.4, 24 }, { 8, 20, 8, 22, OS, 0.4, -60 }, { 92, 20, 8, 22, OS, 0.4, 60 }, { 50, 56, 50, 62, rgb(110, 74, 58), 0.3 }, { 50, 78, 34, 30, OS, 0.4 }, { 37, 52, 13, 11, SANG }, { 63, 52, 13, 11, SANG }, { 50, 72, 16, 10, NUIT } },
	charge = { { 26, 34, 40, 10, OS, 0.5 }, { 20, 52, 34, 10, OS, 0.5 }, { 26, 70, 40, 10, OS, 0.5 }, { 66, 36, 48, 19, SANG, 0.5, 45 }, { 66, 66, 48, 19, SANG, 0.5, -45 } },
	piege = { { 50, 74, 90, 16, GRIS, 0.4 }, { 20, 52, 13, 40, GRIS_CLAIR, 0.2, -20 }, { 40, 48, 13, 40, GRIS_CLAIR, 0.2, -6 }, { 60, 48, 13, 40, GRIS_CLAIR, 0.2, 6 }, { 80, 52, 13, 40, GRIS_CLAIR, 0.2, 20 }, { 50, 72, 26, 12, SANG } },
	cadenas = { { 50, 34, 52, 52, GRIS_CLAIR }, { 50, 36, 28, 32, NUIT }, { 50, 66, 74, 52, JAUNE, 0.15 }, { 50, 62, 15, 15, NUIT }, { 50, 73, 8, 20, NUIT } },
	embuscade = { { 50, 50, 94, 54, ETEINT }, { 50, 50, 36, 36, SANG }, { 50, 50, 15, 28, NUIT }, { 50, 50, 100, 11, OS, 0.5, -32 } },
	force = { { 14, 50, 15, 58, GRIS_CLAIR, 0.25 }, { 29, 50, 13, 78, JAUNE, 0.25 }, { 50, 50, 40, 15, OS, 0.2 }, { 71, 50, 13, 78, JAUNE, 0.25 }, { 86, 50, 15, 58, GRIS_CLAIR, 0.25 } },
	ombre = { { 50, 42, 66, 66, JAUNE }, { 50, 66, 66, 40, JAUNE, 0 }, { 28, 86, 20, 20, JAUNE }, { 50, 86, 20, 20, JAUNE }, { 72, 86, 20, 20, JAUNE }, { 38, 42, 13, 18, NUIT }, { 62, 42, 13, 18, NUIT } },
	megaphone = { rot = -15, { 24, 52, 28, 30, OS, 0.2 }, { 50, 52, 30, 48, SANG, 0.1 }, { 72, 52, 18, 76, SANG, 0.2 }, { 34, 76, 13, 28, GRIS, 0.2, 12 }, { 92, 34, 14, 6, JAUNE, 0.5, -30 }, { 94, 52, 14, 6, JAUNE, 0.5 }, { 92, 70, 14, 6, JAUNE, 0.5, 30 } },
	danse = { { 66, 30, 9, 62, OS, 0.3 }, { 80, 12, 34, 13, OS, 0.3, 14 }, { 50, 66, 38, 30, JAUNE, 0.5, -18 }, { 22, 26, 13, 13, JAUNE }, { 24, 50, 8, 8, SANG } },
	etincelles = { { 44, 48, 12, 70, JAUNE, 0.5 }, { 44, 48, 70, 12, JAUNE, 0.5 }, { 44, 48, 26, 26, OS, 0.2, 45 }, { 82, 20, 8, 28, JAUNE, 0.5 }, { 82, 20, 28, 8, JAUNE, 0.5 }, { 80, 80, 7, 22, SANG, 0.5 }, { 80, 80, 22, 7, SANG, 0.5 } },
	couvercle = { { 50, 26, 26, 14, ETEINT, 0.4 }, { 50, 44, 58, 26, GRIS_CLAIR, 0.5 }, { 50, 60, 90, 18, GRIS, 0.5 } },
	carton = { { 24, 24, 40, 9, rgb(134, 96, 58), 0, -24 }, { 78, 26, 40, 9, rgb(134, 96, 58), 0, 24 }, { 50, 60, 78, 62, rgb(178, 134, 86), 0.06 }, { 50, 56, 56, 18, NUIT, 0.1 }, { 38, 56, 9, 11, OS }, { 62, 56, 9, 11, OS } },
	gilet = { { 50, 52, 66, 76, rgb(204, 190, 56), 0.12 }, { 50, 20, 24, 22, NUIT, 0.5 }, { 50, 58, 66, 9, GRIS_CLAIR, 0 }, { 50, 76, 66, 9, GRIS_CLAIR, 0 }, { 50, 60, 4, 60, NUIT, 0 } },
	bonnet = { { 50, 16, 22, 22, OS }, { 50, 46, 66, 50, rgb(76, 98, 124), 0.5 }, { 50, 60, 66, 24, rgb(76, 98, 124), 0 }, { 50, 76, 80, 20, rgb(112, 136, 162), 0.3 } },
	cone = { { 50, 14, 16, 16, JAUNE }, { 50, 34, 20, 18, SANG, 0.1 }, { 50, 52, 38, 18, JAUNE, 0.1 }, { 50, 70, 56, 18, rgb(70, 170, 214), 0.1 }, { 50, 86, 74, 14, SANG, 0.1 } },
	ampoule = { { 50, 20, 24, 22, rgb(58, 92, 62), 0.15 }, { 50, 58, 50, 60, JAUNE }, { 42, 48, 10, 18, OS, 0.5, 20 } },
	noel = { { 80, 50, 22, 22, OS }, { 62, 30, 42, 22, SANG, 0.4, 28 }, { 44, 48, 56, 46, SANG, 0.35 }, { 44, 78, 78, 20, OS, 0.4 } },
	chapeau = { { 50, 42, 50, 56, ETEINT, 0.1 }, { 50, 58, 50, 13, JAUNE, 0 }, { 50, 72, 92, 14, ETEINT } },
	casserole = { { 88, 48, 32, 10, NUIT, 0.4 }, { 44, 52, 66, 50, GRIS_CLAIR, 0.45 }, { 44, 70, 78, 12, GRIS, 0.4 }, { 30, 46, 8, 8, NUIT }, { 44, 42, 8, 8, NUIT }, { 58, 46, 8, 8, NUIT } },
	lunettes = { { 50, 42, 92, 10, GRIS, 0.3 }, { 27, 54, 40, 34, NUIT, 0.3 }, { 73, 54, 40, 34, NUIT, 0.3 }, { 19, 48, 12, 6, OS, 0.5, -30 }, { 65, 48, 12, 6, OS, 0.5, -30 } },
	bouffon = { { 28, 30, 30, 46, C.VIOLET, 0.4, -34 }, { 72, 30, 30, 46, C.VIOLET, 0.4, 34 }, { 12, 48, 13, 13, JAUNE }, { 88, 48, 13, 13, JAUNE }, { 50, 60, 48, 60, OS, 0.45 }, { 40, 54, 11, 15, NUIT }, { 60, 54, 11, 15, NUIT }, { 50, 74, 26, 6, NUIT }, { 38, 71, 6, 10, NUIT, 0.5, 30 }, { 62, 71, 6, 10, NUIT, 0.5, -30 } },
	poubelle = { { 50, 58, 58, 66, GRIS_CLAIR, 0.12 }, { 50, 24, 72, 12, GRIS, 0.3 }, { 50, 14, 24, 10, GRIS, 0.4 }, { 36, 60, 6, 42, GRIS, 0.4 }, { 50, 60, 6, 42, GRIS, 0.4 }, { 64, 60, 6, 42, GRIS, 0.4 } },
	feuille = { rot = 40, { 50, 42, 46, 62, rgb(236, 142, 40), 0.5 }, { 50, 52, 6, 80, rgb(150, 70, 30), 0.4 }, { 40, 44, 24, 5, rgb(150, 70, 30), 0.4, 35 }, { 60, 44, 24, 5, rgb(150, 70, 30), 0.4, -35 } },
	note = { { 32, 76, 34, 26, rgb(84, 186, 246), 0.5, -16 }, { 46, 46, 9, 64, rgb(84, 186, 246), 0.2 }, { 62, 22, 38, 14, rgb(84, 186, 246), 0.3, 24 } },
	champignon = { { 50, 70, 26, 46, OS, 0.3 }, { 50, 38, 82, 46, SANG, 0.5 }, { 34, 34, 15, 15, OS }, { 60, 28, 13, 13, OS }, { 70, 44, 11, 11, OS } },
	fantome = { { 50, 44, 66, 70, OS, 0.5 }, { 50, 64, 66, 44, OS, 0.15 }, { 38, 42, 12, 18, NUIT }, { 62, 42, 12, 18, NUIT }, { 50, 62, 13, 11, NUIT } },
	cristal = { { 50, 50, 28, 86, rgb(110, 200, 250), 0.2 }, { 26, 62, 20, 56, rgb(180, 232, 255), 0.2, -20 }, { 74, 62, 20, 56, rgb(180, 232, 255), 0.2, 20 }, { 45, 44, 6, 50, C.BLANC, 0.4 } },
	ruban = { rot = -16, { 50, 50, 96, 30, JAUNE, 0.08 }, { 22, 50, 12, 30, NUIT, 0.1, 24 }, { 50, 50, 12, 30, NUIT, 0.1, 24 }, { 78, 50, 12, 30, NUIT, 0.1, 24 } },
	anneau = { { 50, 50, 84, 84, rgb(70, 236, 255) }, { 50, 50, 62, 62, C.VIOLET }, { 50, 50, 42, 42, NUIT } },
	batte = { rot = 40, { 50, 32, 24, 56, MIEL, 0.4 }, { 50, 70, 13, 40, MIEL, 0.3 }, { 50, 91, 20, 8, CUIR, 0.4 }, { 34, 18, 16, 5, GRIS_CLAIR }, { 66, 26, 16, 5, GRIS_CLAIR }, { 34, 36, 16, 5, GRIS_CLAIR }, { 66, 44, 16, 5, GRIS_CLAIR } },
	panneau = { { 50, 72, 9, 54, GRIS_CLAIR, 0.2 }, { 50, 32, 56, 56, SANG, 0.3 }, { 50, 32, 38, 9, OS, 0.2 } },
	guitare = { rot = 38, { 50, 74, 50, 42, SANG }, { 50, 54, 38, 32, SANG }, { 50, 30, 10, 52, CUIR, 0.2 }, { 50, 7, 20, 13, NUIT, 0.3 }, { 50, 76, 22, 6, GRIS_CLAIR, 0.3 }, { 50, 62, 22, 6, GRIS_CLAIR, 0.3 } },
	poele = { rot = -40, { 36, 50, 62, 62, ETEINT }, { 36, 50, 44, 44, NUIT }, { 82, 50, 36, 13, CUIR, 0.4 } },
	nuage = { { 32, 58, 42, 36, OS }, { 68, 58, 42, 36, OS }, { 50, 44, 50, 46, OS }, { 50, 66, 60, 24, OS }, { 88, 80, 12, 12, OS } },
	etoile = { { 50, 32, 22, 48, JAUNE, 0.5 }, { 50, 44, 88, 20, JAUNE, 0.5 }, { 36, 66, 20, 48, JAUNE, 0.5, 34 }, { 64, 66, 20, 48, JAUNE, 0.5, -34 }, { 50, 52, 40, 36, JAUNE, 0.4 } },
	arc = { { 50, 60, 92, 92, SANG }, { 50, 62, 72, 72, JAUNE }, { 50, 64, 52, 52, rgb(70, 150, 230) }, { 50, 66, 30, 30, NUIT }, { 50, 90, 100, 38, NUIT, 0 }, { 14, 74, 26, 18, OS }, { 86, 74, 26, 18, OS } },
	flamme = { { 50, 62, 62, 62, SANG }, { 46, 34, 30, 52, SANG, 0.5, -14 }, { 66, 44, 20, 40, SANG, 0.5, 18 }, { 50, 68, 40, 44, JAUNE }, { 50, 76, 20, 24, OS } },
	confetti = { { 20, 24, 20, 12, SANG, 0.1, 30 }, { 56, 18, 12, 22, JAUNE, 0.1, -20 }, { 82, 40, 20, 12, rgb(80, 180, 230), 0.1, 50 }, { 40, 50, 14, 24, rgb(90, 200, 110), 0.1, 24 }, { 70, 72, 22, 13, SANG, 0.1, -34 }, { 24, 80, 13, 22, JAUNE, 0.1, 40 }, { 50, 88, 12, 12, OS } },
	comete = { { 34, 66, 76, 16, JAUNE, 0.5, -45 }, { 26, 54, 46, 9, OS, 0.5, -45 }, { 46, 78, 46, 9, OS, 0.5, -45 }, { 68, 32, 44, 44, OS }, { 68, 32, 24, 24, JAUNE } },
	eclair = { { 46, 30, 20, 58, JAUNE, 0.1, 26 }, { 50, 51, 48, 16, JAUNE, 0.1, -8 }, { 55, 70, 18, 58, JAUNE, 0.1, 26 } },
	aurore = { { 22, 46, 18, 72, rgb(80, 220, 160), 0.5, 8 }, { 42, 54, 18, 78, rgb(90, 200, 220), 0.5, -6 }, { 62, 46, 18, 76, rgb(130, 130, 230), 0.5, 8 }, { 82, 54, 18, 66, rgb(80, 220, 160), 0.5, -6 } },
	bulle = { { 42, 56, 66, 66, rgb(120, 200, 240) }, { 42, 56, 48, 48, rgb(40, 70, 104) }, { 30, 44, 14, 14, OS }, { 80, 24, 28, 28, rgb(120, 200, 240) }, { 76, 20, 8, 8, OS } },
	flocon = { { 50, 50, 10, 92, OS, 0.5 }, { 50, 50, 10, 92, OS, 0.5, 60 }, { 50, 50, 10, 92, OS, 0.5, -60 }, { 50, 50, 26, 26, rgb(150, 210, 245) } },
	balle = { { 50, 50, 88, 88, OS }, { 22, 50, 9, 58, SANG, 0.5, 8 }, { 78, 50, 9, 58, SANG, 0.5, -8 } },
	patte = { { 50, 66, 52, 44, OS }, { 18, 42, 20, 28, OS, 0.5, -20 }, { 40, 26, 20, 30, OS, 0.5, -6 }, { 62, 26, 20, 30, OS, 0.5, 6 }, { 84, 42, 20, 28, OS, 0.5, 20 } },
	ressort = { { 50, 86, 76, 14, GRIS_CLAIR, 0.3 }, { 50, 70, 60, 11, JAUNE, 0.5, -10 }, { 50, 55, 60, 11, JAUNE, 0.5, 10 }, { 50, 40, 60, 11, JAUNE, 0.5, -10 }, { 50, 24, 76, 14, GRIS_CLAIR, 0.3 }, { 50, 8, 26, 12, OS, 0.5 } },
	camion = { { 40, 46, 70, 50, OS, 0.08 }, { 82, 56, 30, 34, JAUNE, 0.12 }, { 86, 50, 15, 15, NUIT, 0.1 }, { 26, 76, 26, 26, NUIT }, { 76, 76, 26, 26, NUIT }, { 26, 76, 10, 10, OS }, { 76, 76, 10, 10, OS } },
	fromage = { { 50, 60, 84, 46, JAUNE, 0.1 }, { 50, 42, 84, 12, OS, 0.3 }, { 30, 62, 15, 15, MIEL }, { 58, 70, 11, 11, MIEL }, { 74, 56, 13, 13, MIEL } },
	micro = { { 50, 36, 34, 56, C.CREME }, { 50, 60, 58, 8, C.CREME }, { 50, 76, 9, 26, C.CREME }, { 50, 90, 42, 9, C.CREME } },
	reglages = { { 50, 50, 18, 94, C.CREME, 0.2 }, { 50, 50, 94, 18, C.CREME, 0.2 }, { 50, 50, 18, 94, C.CREME, 0.2, 45 }, { 50, 50, 18, 94, C.CREME, 0.2, -45 }, { 50, 50, 66, 66, C.CREME }, { 50, 50, 28, 28, NUIT } },
	jouer = { plat = true, { 50, 50, 98, 98, JAUNE }, { 41, 50, 10, 50, NUIT }, { 57, 39.5, 48, 10, NUIT, 0.5, 31 }, { 57, 60.5, 48, 10, NUIT, 0.5, -31 }, { 49, 50, 18, 34, NUIT, 0.1 }, { 62, 50, 18, 16, NUIT, 0.3 } },
	chariot = { { 14, 20, 28, 10, JAUNE, 0.5 }, { 27, 42, 10, 54, JAUNE, 0.4, -14 }, { 60, 42, 66, 42, JAUNE, 0.12 }, { 59, 72, 60, 10, JAUNE, 0.5 }, { 42, 88, 18, 18, JAUNE }, { 78, 88, 18, 18, JAUNE }, { 46, 42, 5, 34, NUIT, 0 }, { 60, 42, 5, 34, NUIT, 0 }, { 74, 42, 5, 34, NUIT, 0 }, { 60, 42, 58, 5, NUIT, 0 } },
	ticket = { rot = -14, { 50, 50, 92, 54, C.CREME, 0.12 }, { 4, 50, 18, 18, NUIT }, { 96, 50, 18, 18, NUIT }, { 50, 50, 34, 9, NUIT, 0.3 }, { 50, 50, 9, 34, NUIT, 0.3 } },
	liasse = { rot = -16, { 54, 60, 82, 44, rgb(34, 116, 52), 0.1 }, { 50, 48, 84, 46, rgb(84, 204, 84), 0.1 }, { 50, 48, 24, 28, rgb(34, 116, 52) }, { 50, 48, 7, 18, OS, 0.3 }, { 50, 48, 16, 46, JAUNE, 0 } },
	plus = { { 50, 50, 78, 24, OS, 0.3 }, { 50, 50, 24, 78, OS, 0.3 } },
	cadeau = { { 50, 62, 74, 56, JAUNE, 0.1 }, { 50, 36, 86, 18, JAUNE, 0.2 }, { 50, 56, 14, 72, JAUNE, 0 }, { 37, 18, 28, 14, JAUNE, 0.5, 30 }, { 63, 18, 28, 14, JAUNE, 0.5, -30 } },
	podium = { { 22, 74, 20, 40, C.CREME, 0.12 }, { 50, 54, 20, 80, C.CREME, 0.12 }, { 78, 66, 20, 56, C.CREME, 0.12 } },
	sac = { { 50, 30, 46, 46, OS }, { 50, 32, 24, 28, NUIT }, { 50, 64, 78, 60, rgb(150, 116, 74), 0.2 }, { 50, 41, 78, 13, OS, 0.3 } },
	piece = { { 50, 50, 90, 90, MIEL }, { 50, 50, 70, 70, JAUNE }, { 50, 50, 14, 38, MIEL }, { 31, 32, 9, 20, OS, 0.5, 40 } },
	couronne = { { 23, 46, 28, 28, JAUNE, 0.12, 45 }, { 50, 38, 36, 36, JAUNE, 0.12, 45 }, { 77, 46, 28, 28, JAUNE, 0.12, 45 }, { 50, 66, 78, 34, JAUNE, 0.2 }, { 50, 78, 78, 11, MIEL, 0.3 }, { 23, 24, 13, 13, SANG }, { 50, 12, 15, 15, JAUNE }, { 77, 24, 13, 13, SANG }, { 50, 60, 14, 14, SANG, 0.2, 45 }, { 28, 62, 9, 9, MOUSSE }, { 72, 62, 9, 9, MOUSSE } },
	bruit = barres(ROUILLE, { 44, 92, 66, 84 }),
	marche = barres(JAUNE, { 24, 46, 34, 40 }),
	discret = barres(MOUSSE, { 13, 13, 13, 13 }),
	courir = { { 34, 46, 36, 50, SANG, 0.3 }, { 60, 62, 66, 32, SANG, 0.5 }, { 53, 80, 86, 15, OS }, { 52, 52, 7, 20, OS, 0.5, 30 }, { 66, 56, 7, 18, OS, 0.5, 30 }, { 34, 24, 36, 10, OS, 0.4 } },
	poing = { { 50, 62, 78, 54, PEAU_, 0.35 }, { 21, 36, 20, 38, PEAU_ }, { 40, 32, 20, 40, PEAU_ }, { 60, 32, 20, 40, PEAU_ }, { 79, 36, 20, 38, PEAU_ }, { 30.5, 38, 3, 28, NUIT }, { 50, 36, 3, 32, NUIT }, { 69.5, 38, 3, 28, NUIT }, { 40, 63, 54, 4, NUIT, 0.5, -8 } },
	lampe = { rot = -35, { 32, 50, 52, 30, CUIR, 0.3 }, { 64, 50, 22, 46, JAUNE, 0.25 }, { 82, 50, 14, 46, JAUNE, 0.5 }, { 34, 44, 14, 8, OS } },
	doigt = { { 40, 38, 22, 62, PEAU_ }, { 56, 68, 56, 50, PEAU_, 0.4 }, { 52, 56, 3, 20, NUIT }, { 67, 56, 3, 20, NUIT } },
	oeil = { { 50, 50, 94, 62, OS }, { 50, 50, 44, 44, JAUNE }, { 50, 50, 22, 22, NUIT }, { 58, 41, 11, 11, OS } },
	gauche = { { 47, 34, 52, 19, OS, 0.5, -45 }, { 47, 66, 52, 19, OS, 0.5, 45 } },
	droite = { { 53, 34, 52, 19, OS, 0.5, 45 }, { 53, 66, 52, 19, OS, 0.5, -45 } },
	croix = { { 50, 50, 88, 23, OS, 0.5, 45 }, { 50, 50, 88, 23, OS, 0.5, -45 } },
	coche = { { 30, 60, 40, 21, MOUSSE, 0.5, 50 }, { 62, 47, 72, 21, MOUSSE, 0.5, -47 } },
	rate = { { 50, 50, 88, 23, ROUILLE, 0.5, 45 }, { 50, 50, 88, 23, ROUILLE, 0.5, -45 } },
	raton = { { 21, 25, 36, 36, rgb(150, 144, 164), 0.1, 38 }, { 79, 25, 36, 36, rgb(150, 144, 164), 0.1, -38 }, { 23, 29, 19, 19, NUIT, 0.1, 38 }, { 77, 29, 19, 19, NUIT, 0.1, -38 }, { 22, 62, 34, 34, OS, 0.12, 45 }, { 78, 62, 34, 34, OS, 0.12, 45 }, { 50, 52, 72, 64, rgb(150, 144, 164), 0.36 }, { 50, 32, 13, 32, NUIT, 0.4 }, { 30, 53, 40, 25, NUIT, 0.5, 16 }, { 70, 53, 40, 25, NUIT, 0.5, -16 }, { 50, 77, 38, 32, OS, 0.5 }, { 33, 52, 15, 15, OS }, { 67, 52, 15, 15, OS }, { 34, 53, 8, 9, NUIT }, { 66, 53, 8, 9, NUIT }, { 50, 69, 17, 12, NUIT } },
	chaussettes = { { 36, 38, 26, 60, ROUILLE, 0.3 }, { 48, 72, 50, 26, ROUILLE, 0.5 }, { 36, 14, 30, 14, OS, 0.3 }, { 36, 34, 26, 8, OS, 0 }, { 36, 50, 26, 8, OS, 0 }, { 66, 72, 16, 22, OS } },
	energie = { { 50, 54, 46, 78, JAUNE, 0.15 }, { 50, 15, 38, 10, GRIS_CLAIR, 0.3 }, { 50, 93, 38, 8, GRIS_CLAIR, 0.3 }, { 46, 44, 12, 30, JAUNE, 0.2, 28 }, { 50, 55, 26, 10, JAUNE, 0.2 }, { 54, 66, 12, 30, JAUNE, 0.2, 28 } },
	crochet = { rot = -40, { 30, 50, 46, 24, CUIR, 0.4 }, { 70, 50, 52, 8, GRIS_CLAIR, 0.3 }, { 94, 43, 8, 22, GRIS_CLAIR, 0.3 } },
	boule = { { 50, 60, 62, 62, MOUSSE }, { 42, 50, 14, 14, OS }, { 50, 24, 16, 14, CUIR, 0.2 }, { 24, 16, 18, 18, GRIS_CLAIR }, { 76, 14, 22, 22, GRIS_CLAIR }, { 54, 8, 14, 14, GRIS_CLAIR } },
	flair = { { 50, 60, 60, 44, rgb(110, 74, 58), 0.45 }, { 38, 62, 14, 20, NUIT }, { 62, 62, 14, 20, NUIT }, { 22, 22, 9, 30, SANG, 0.5, 20 }, { 50, 16, 9, 30, SANG, 0.5, -14 }, { 78, 22, 9, 30, SANG, 0.5, 20 } },
	cafe = { { 76, 58, 30, 34, OS }, { 76, 58, 14, 18, ROUILLE }, { 44, 62, 60, 54, OS, 0.2 }, { 44, 40, 54, 14, rgb(110, 70, 48) }, { 34, 16, 6, 22, OS, 0.5, 14 }, { 52, 14, 6, 22, OS, 0.5, -14 } },
	maison = { { 50, 42, 60, 60, SANG, 0.1, 45 }, { 50, 68, 64, 50, OS, 0.12 }, { 50, 78, 20, 30, CUIR, 0.3 }, { 30, 62, 13, 13, JAUNE, 0.2 }, { 70, 62, 13, 13, JAUNE, 0.2 } },
}
-- Dessins du HUD : à plat, sans contour, os sur charbon. `T` = un trait épais d'un point à un autre.
do
	local H = UI.H
	local N, F, J = H.CHARBON, H.OS, H.JAUNE
	local function T(x1, y1, x2, y2, e, couleur)
		local dx, dy = x2 - x1, y2 - y1
		return { (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy) + e, e, couleur or F, 0.5, math.deg(math.atan2(dy, dx)) }
	end
	local GRIS_R, MASQUE = rgb(169, 164, 178), rgb(43, 39, 49)
	-- Tête de raton : libre, à terre (yeux en croix) ou capturé (yeux fermés).
	local function tete(yeux)
		local d = {
			{ 22, 23, 30, 30, GRIS_R, 0.12, 30 }, { 78, 23, 30, 30, GRIS_R, 0.12, -30 }, { 23, 25, 15, 15, N, 0.12, 30 }, { 77, 25, 15, 15, N, 0.12, -30 },
			{ 15, 62, 26, 26, GRIS_R, 0.12, 45 }, { 85, 62, 26, 26, GRIS_R, 0.12, 45 }, { 50, 53, 82, 72, GRIS_R, 0.48 },
			{ 30, 51, 40, 36, F, 0.5, -14 }, { 70, 51, 40, 36, F, 0.5, 14 }, { 30, 55, 36, 25, MASQUE, 0.5, -14 }, { 70, 55, 36, 25, MASQUE, 0.5, 14 },
			{ 50, 73, 32, 28, F, 0.5 }, { 50, 67, 17, 12, N, 0.5 },
		}
		for _, o in yeux do
			table.insert(d, o)
		end
		d.plat = true
		return d
	end
	local function deux(f)
		local l = {}
		for _, x in { 32, 68 } do
			for _, o in f(x) do
				table.insert(l, o)
			end
		end
		return l
	end
	for nom, d in {
		h_libre = tete(deux(function(x)
			return { { x, 54, 15, 15, F }, { x + (x < 50 and 1.5 or -1.5), 54, 7, 7, N } }
		end)),
		h_terre = tete(deux(function(x)
			return { T(x - 5, 49, x + 5, 59, 4.5), T(x + 5, 49, x - 5, 59, 4.5) }
		end)),
		h_pris = tete(deux(function(x)
			return { T(x - 7, 53, x, 57, 4), T(x, 57, x + 7, 53, 4) }
		end)),
		h_coeur = { { 32, 36, 42, 42, H.ROUGE }, { 68, 36, 42, 42, H.ROUGE }, { 50, 50, 46, 46, H.ROUGE, 0.1, 45 } },
		h_butin = { { 50, 63, 78, 62, F, 0.42 }, { 50, 42, 40, 30, F, 0.3 }, { 50, 24, 40, 14, F, 0.3 }, { 38, 17, 13, 18, F, 0.3, -24 }, { 62, 17, 13, 18, F, 0.3, 24 } },
		h_patte = { { 50, 68, 46, 38, F, 0.5 }, { 18, 46, 19, 26, F, 0.5, -18 }, { 39, 27, 19, 27, F }, { 62, 27, 19, 27, F }, { 83, 46, 19, 26, F, 0.5, 18 } },
		h_micro = { { 50, 34, 28, 48, F }, T(26, 46, 30, 62, 7), T(30, 62, 42, 71, 7), T(42, 71, 58, 71, 7), T(58, 71, 70, 62, 7), T(70, 62, 74, 46, 7), T(50, 74, 50, 90, 7), T(36, 91, 64, 91, 7) },
		h_camion = { { 37, 47, 62, 46, F, 0.12 }, { 80, 55, 28, 30, F, 0.22 }, { 84, 49, 14, 13, N, 0.2 }, { 50, 70, 88, 9, F, 0.3 }, { 28, 76, 25, 25, N, 0.5 }, { 28, 76, 17, 17, F, 0.5 }, { 76, 76, 25, 25, N, 0.5 }, { 76, 76, 17, 17, F, 0.5 }, { 37, 46, 5, 34, N } },
		h_poubelle = { { 50, 63, 60, 62, F, 0.14 }, T(15, 26, 85, 26, 11), { 50, 14, 30, 12, F, 0.3 }, T(38, 46, 39, 80, 5, N), T(50, 46, 50, 80, 5, N), T(62, 46, 61, 80, 5, N) },
		h_fleche = { T(50, 14, 50, 86, 13), T(50, 14, 22, 44, 13), T(50, 14, 78, 44, 13) },
		-- Le Bouffon
		confettis = { { 24, 24, 18, 12, F, 0.1, 30 }, { 56, 16, 18, 12, F, 0.1, -20 }, { 82, 30, 18, 12, F, 0.1, 50 }, { 38, 48, 18, 12, F, 0.1, -40 }, { 70, 54, 18, 12, F, 0.1, 15 }, { 20, 72, 18, 12, F, 0.1, 10 }, { 50, 78, 18, 12, F, 0.1, 60 }, { 80, 82, 18, 12, F, 0.1, -30 } },
		reverence = { { 74, 34, 26, 26, F }, T(64, 42, 36, 46, 18), T(36, 46, 34, 70, 13), T(34, 70, 36, 92, 10), T(36, 60, 14, 90, 10), T(62, 48, 70, 72, 8), T(80, 20, 94, 8, 8), T(70, 20, 64, 6, 8) },
		ressort = { { 50, 78, 66, 38, F, 0.08 }, { 50, 78, 16, 16, N, 0, 45 }, T(38, 56, 62, 50, 7), T(62, 50, 38, 44, 7), T(38, 44, 62, 38, 7), { 50, 22, 32, 30, F }, { 44, 20, 6, 8, N }, { 56, 20, 6, 8, N } },
		noeud = { { 25, 42, 40, 36, F, 0.3, 14 }, { 75, 42, 40, 36, F, 0.3, -14 }, { 24, 42, 16, 14, N, 0.4 }, { 76, 42, 16, 14, N, 0.4 }, { 50, 42, 20, 24, F, 0.3 }, T(44, 54, 30, 90, 11), T(56, 54, 70, 90, 11) },
		pantin = { T(16, 10, 84, 10, 9), T(22, 12, 26, 52, 3), T(50, 12, 50, 26, 3), T(78, 12, 74, 52, 3), { 50, 36, 24, 24, F }, { 50, 60, 24, 28, F, 0.2 }, T(42, 54, 26, 52, 7), T(58, 54, 74, 52, 7), T(44, 72, 38, 94, 8), T(56, 72, 64, 92, 8) },
		marotte = { T(30, 92, 52, 50, 10), { 58, 36, 32, 34, F }, { 52, 34, 6, 9, N }, { 64, 34, 6, 9, N }, T(46, 24, 26, 16, 10), T(58, 20, 60, 4, 10), T(70, 24, 90, 18, 10), { 22, 20, 13, 13, F }, { 92, 24, 13, 13, F } },
		-- La Créature
		glisse = { { 68, 34, 24, 28, F }, T(60, 46, 42, 74, 13), T(58, 50, 88, 58, 7), T(6, 88, 80, 88, 7), T(4, 40, 34, 40, 6), T(2, 56, 28, 56, 6), T(6, 72, 24, 72, 6) },
		flaque = { { 50, 76, 90, 32, F, 0.5 }, { 50, 76, 64, 17, N, 0.5 }, T(36, 74, 30, 38, 8), T(46, 74, 44, 26, 8), T(56, 74, 58, 26, 8), T(66, 74, 72, 38, 8) },
		moisi = { { 40, 42, 44, 40, F, 0.45 }, { 66, 58, 42, 40, F, 0.45 }, { 32, 70, 28, 26, F, 0.5 }, { 72, 28, 20, 20, F }, { 38, 40, 14, 14, N }, { 68, 60, 16, 16, N }, { 52, 74, 8, 8, N }, { 90, 40, 9, 9, F }, { 14, 52, 9, 9, F } },
		neon = { { 50, 50, 92, 22, F, 0.3, -18 }, { 50, 50, 66, 8, N, 0.4, -18 }, T(30, 10, 38, 26, 7), T(56, 4, 56, 20, 7), T(44, 80, 44, 96, 7), T(68, 74, 76, 90, 7) },
		griffes = { T(20, 12, 34, 90, 11), T(44, 8, 52, 94, 12), T(68, 10, 72, 90, 11), T(90, 18, 88, 74, 9) },
		-- Cerf
		flair = { { 50, 38, 86, 40, F, 0.5 }, { 50, 54, 58, 42, F, 0.4 }, { 30, 40, 17, 14, N, 0.5, 24 }, { 70, 40, 17, 14, N, 0.5, -24 }, T(50, 56, 50, 72, 5, N), T(18, 72, 14, 80, 7), T(14, 80, 18, 92, 7), T(82, 72, 86, 80, 7), T(86, 80, 82, 92, 7) },
		charge = { { 68, 62, 38, 34, F, 0.3, 14 }, { 84, 72, 30, 22, F, 0.4, 24 }, { 72, 58, 8, 8, N }, T(60, 46, 54, 26, 8), T(54, 26, 38, 14, 8), T(55, 30, 66, 10, 7), T(74, 46, 82, 28, 8), T(82, 28, 97, 22, 7), T(82, 28, 80, 9, 7), T(8, 48, 36, 48, 8), T(3, 64, 34, 64, 8), T(14, 80, 42, 80, 8) },
		piege = { T(8, 66, 20, 82, 10), T(20, 82, 50, 88, 10), T(50, 88, 80, 82, 10), T(80, 82, 92, 66, 10), { 22, 62, 20, 20, F, 0.06, 45 }, { 41, 70, 20, 20, F, 0.06, 45 }, { 59, 70, 20, 20, F, 0.06, 45 }, { 78, 62, 20, 20, F, 0.06, 45 }, T(22, 60, 26, 42, 8), T(41, 68, 43, 50, 8), T(59, 68, 57, 50, 8), T(78, 60, 74, 42, 8), T(8, 66, 6, 34, 8), T(92, 66, 94, 34, 8), T(50, 20, 50, 36, 8), T(42, 30, 50, 38, 8), T(58, 30, 50, 38, 8) },
		cadenas = { { 50, 34, 44, 52, F, 0.5 }, { 50, 37, 24, 34, N, 0.5 }, { 50, 66, 60, 46, F, 0.16 }, { 50, 61, 15, 15, N }, { 50, 72, 7, 18, N }, T(6, 58, 14, 58, 9), T(6, 76, 14, 76, 9), T(86, 58, 94, 58, 9), T(86, 76, 94, 76, 9) },
		embuscade = { T(8, 28, 42, 46, 9), T(92, 28, 58, 46, 9), { 27, 58, 42, 24, F, 0.5, 20 }, { 73, 58, 42, 24, F, 0.5, -20 }, { 31, 58, 9, 16, N }, { 69, 58, 9, 16, N }, { 34, 86, 8, 8, F }, { 50, 86, 8, 8, F }, { 66, 86, 8, 8, F } },
		hache = { T(26, 90, 64, 22, 10), { 60, 30, 30, 30, F, 0.12, 30 }, { 74, 42, 24, 48, F, 0.4, 30 }, { 58, 52, 14, 16, N, 0.5, 30 } },
		-- Ratons
		oeil = { { 27, 48, 48, 42, F, 0.5, 12 }, { 73, 48, 48, 42, F, 0.5, -12 }, { 50, 46, 24, 18, F, 0.4 }, { 28, 48, 24, 24, N }, { 72, 48, 24, 24, N }, { 32, 44, 9, 9, H.JAUNE }, { 76, 44, 9, 9, H.JAUNE } },
		poing = { { 50, 66, 66, 52, F, 0.36 }, { 24, 42, 17, 40, F }, { 41, 36, 17, 44, F }, { 59, 36, 17, 44, F }, { 76, 42, 17, 40, F }, T(24, 24, 22, 8, 7), T(41, 16, 41, 3, 7), T(59, 16, 59, 3, 7), T(76, 24, 78, 8, 7), T(32.5, 38, 32.5, 54, 4, N), T(50, 34, 50, 54, 4, N), T(67.5, 38, 67.5, 54, 4, N) },
		boule = { { 46, 62, 60, 60, F }, { 64, 32, 20, 18, F, 0.2, 40 }, T(70, 24, 78, 14, 6), T(78, 14, 88, 18, 6), { 91, 20, 13, 13, H.JAUNE }, T(30, 58, 38, 53, 5, N), T(38, 53, 50, 59, 5, N), T(50, 59, 60, 54, 5, N), T(30, 72, 38, 67, 5, N), T(38, 67, 50, 73, 5, N), T(50, 73, 60, 68, 5, N) },
		fromage = { { 50, 70, 88, 34, F, 0.08 }, T(12, 52, 70, 22, 10), T(70, 22, 90, 36, 10), { 60, 44, 56, 22, F, 0.1 }, { 78, 40, 28, 30, F, 0.2 }, T(26, 52, 88, 52, 10), { 30, 72, 16, 16, N }, { 64, 76, 17, 17, N }, { 66, 42, 14, 14, N } },
		force = { { 13, 50, 14, 46, F, 0.3 }, { 28, 50, 14, 70, F, 0.3 }, { 50, 50, 36, 12, F, 0.2 }, { 72, 50, 14, 70, F, 0.3 }, { 87, 50, 14, 46, F, 0.3 } },
		ombre = { { 50, 42, 66, 66, F }, { 50, 62, 66, 40, F, 0 }, { 28, 84, 20, 20, F }, { 50, 84, 20, 20, F }, { 72, 84, 20, 20, F }, { 38, 42, 13, 18, N }, { 62, 42, 13, 18, N } },
		megaphone = { rot = -15, { 24, 52, 28, 30, F, 0.2 }, { 50, 52, 30, 48, F, 0.1 }, { 72, 52, 16, 74, F, 0.2 }, { 34, 76, 13, 28, F, 0.2, 12 }, { 92, 34, 14, 7, H.JAUNE, 0.5, -30 }, { 94, 52, 14, 7, H.JAUNE, 0.5 }, { 92, 70, 14, 7, H.JAUNE, 0.5, 30 } },
		marteau = { T(50, 40, 50, 94, 12), { 50, 26, 72, 32, F, 0.16 }, { 22, 26, 5, 32, N, 0 } , { 78, 26, 5, 32, N, 0 } },
		-- Le menu de la place, tout en jaune
		h_boutique = { { 50, 28, 84, 24, J, 0.2 }, { 18, 42, 21, 22, J }, { 39.5, 42, 21, 22, J }, { 60.5, 42, 21, 22, J }, { 82, 42, 21, 22, J }, { 50, 72, 74, 40, J, 0.08 }, { 64, 76, 20, 32, N, 0.1 }, { 35, 70, 22, 18, N, 0.1 }, T(29, 34, 29, 44, 3, N), T(50, 34, 50, 44, 3, N), T(71, 34, 71, 44, 3, N) },
		h_sacados = { { 50, 20, 36, 28, J, 0.5 }, { 50, 22, 20, 16, N, 0.5 }, { 50, 60, 72, 66, J, 0.28 }, { 50, 74, 46, 26, N, 0.16 }, { 50, 73, 36, 15, J, 0.2 }, T(24, 50, 76, 50, 6, N), { 50, 54, 14, 14, J, 0.3 } },
		h_quete = { { 50, 54, 68, 82, J, 0.1 }, { 50, 14, 36, 18, J, 0.3 }, T(46, 38, 72, 38, 7, N), T(46, 57, 72, 57, 7, N), T(46, 76, 72, 76, 7, N), T(26, 38, 30, 42, 5, N), T(30, 42, 37, 33, 5, N), T(26, 57, 30, 61, 5, N), T(30, 61, 37, 52, 5, N), { 31, 76, 10, 10, N } },
		h_rouage = { { 50, 50, 20, 94, J, 0.2 }, { 50, 50, 94, 20, J, 0.2 }, { 50, 50, 20, 94, J, 0.2, 45 }, { 50, 50, 20, 94, J, 0.2, -45 }, { 50, 50, 68, 68, J }, { 50, 50, 28, 28, N } },
		h_trophee = { { 50, 30, 50, 44, J, 0.1 }, { 50, 44, 50, 34, J, 0.5 }, T(24, 20, 10, 24, 7, J), T(10, 24, 16, 42, 7, J), T(16, 42, 30, 48, 7, J), T(76, 20, 90, 24, 7, J), T(90, 24, 84, 42, 7, J), T(84, 42, 70, 48, 7, J), { 50, 68, 12, 24, J }, { 50, 86, 46, 14, J, 0.2 }, { 50, 32, 14, 14, N } },
		lancer = { { 40, 62, 46, 46, F }, T(66, 38, 88, 16, 9), T(88, 16, 68, 16, 9), T(88, 16, 88, 36, 9) },
		-- Actions des boutons tactiles
		courir = { { 34, 56, 34, 40, F, 0.3, -8 }, { 60, 68, 58, 24, F, 0.5 }, T(20, 86, 90, 86, 8), T(4, 40, 22, 40, 7), T(2, 56, 14, 56, 7) },
		discret = { { 36, 60, 22, 34, F, 0.5, -12 }, { 32, 34, 11, 13, F }, { 64, 48, 22, 34, F, 0.5, 12 }, { 68, 22, 11, 13, F }, T(16, 90, 84, 90, 6) },
		danse = { { 36, 76, 36, 26, F, 0.5, -16 }, T(52, 74, 52, 16, 9), T(52, 16, 80, 28, 12), T(80, 28, 80, 42, 8) },
		lampe = { rot = -35, { 30, 50, 50, 24, F, 0.3 }, { 62, 50, 18, 40, F, 0.25 }, { 84, 50, 14, 38, H.JAUNE, 0.5 }, { 32, 47, 14, 6, N } },
	} do
		d.plat = true
		ICONES[nom:sub(1, 2) == "h_" and nom or "h_" .. nom] = d
	end
	-- Le butin, en couleurs : ce qui dépasse du sac et ce qui remplit les cases.
	local OR, OR_S, BOIS, ACI = rgb(255, 190, 60), rgb(196, 130, 30), rgb(140, 90, 54), rgb(176, 178, 190)
	for nom, d in {
		["Télé"] = { T(40, 20, 28, 4, 5, ACI), T(58, 20, 72, 4, 5, ACI), { 50, 54, 88, 66, BOIS, 0.12 }, { 42, 54, 60, 50, rgb(124, 188, 206), 0.16 }, { 84, 42, 10, 10, OR }, { 84, 60, 10, 10, OR }, T(28, 46, 40, 38, 5) },
		["Tableau de maître"] = { { 50, 50, 78, 92, OR, 0.06 }, { 50, 50, 58, 72, rgb(70, 92, 110), 0.03 }, { 50, 66, 40, 30, rgb(48, 62, 50), 0.5 }, { 50, 46, 22, 26, F } },
		["Sac de billets"] = { { 50, 62, 80, 66, rgb(156, 104, 58), 0.4 }, { 38, 20, 34, 24, rgb(104, 186, 96), 0.08, -14 }, { 62, 20, 34, 24, rgb(104, 186, 96), 0.08, 12 }, { 50, 34, 50, 12, OR, 0.4 }, T(58, 52, 44, 54, 6), T(44, 54, 56, 66, 6), T(56, 66, 42, 72, 6), T(50, 46, 50, 80, 4) },
		["Coffret à bijoux"] = { { 50, 68, 88, 46, rgb(150, 40, 74), 0.1 }, { 50, 38, 88, 32, rgb(176, 54, 90), 0.3 }, { 50, 54, 88, 8, OR, 0 }, { 50, 60, 18, 20, OR, 0.2 }, { 50, 62, 6, 9, N } },
		["Console"] = { { 50, 54, 92, 44, rgb(236, 232, 240), 0.5 }, { 26, 54, 26, 8, N, 0.3 }, { 26, 54, 8, 26, N, 0.3 }, { 70, 60, 12, 12, H.ROUGE }, { 84, 48, 12, 12, rgb(90, 150, 210) } },
		["Jerrican"] = { { 50, 58, 66, 74, rgb(206, 48, 44), 0.12 }, { 40, 16, 36, 12, rgb(206, 48, 44), 0.3 }, { 76, 18, 14, 20, N, 0.2 }, T(34, 44, 66, 76, 7, rgb(140, 24, 26)), T(66, 44, 34, 76, 7, rgb(140, 24, 26)) },
		["Meule de fromage"] = { { 50, 54, 86, 80, OR }, { 50, 54, 66, 60, rgb(255, 214, 110) }, { 38, 44, 14, 14, OR_S }, { 62, 52, 18, 18, OR_S }, { 44, 70, 12, 12, OR_S } },
		["Grille-pain"] = { { 36, 26, 24, 34, rgb(206, 150, 84), 0.3 }, { 62, 26, 24, 34, rgb(206, 150, 84), 0.3 }, { 50, 62, 86, 58, ACI, 0.26 }, { 50, 40, 66, 7, N, 0.4 }, { 88, 62, 10, 20, N, 0.3 }, { 30, 58, 22, 7, F, 0.5 } },
		["Vase Ming"] = { { 50, 60, 72, 66, F }, { 50, 60, 72, 16, rgb(52, 92, 200), 0.3 }, { 50, 22, 30, 26, F, 0.1 }, { 50, 9, 46, 11, rgb(52, 92, 200), 0.4 }, { 50, 93, 42, 10, rgb(52, 92, 200), 0.3 } },
		["Gramophone"] = { { 40, 82, 66, 28, BOIS, 0.12 }, { 40, 64, 56, 9, N }, T(24, 62, 30, 36, 8, OR_S), { 58, 32, 64, 54, OR, 0.5, -24 }, { 64, 29, 40, 32, OR_S, 0.5, -24 } },
		["Pendule"] = { { 50, 54, 68, 78, BOIS, 0.1 }, { 50, 14, 84, 12, rgb(92, 58, 40), 0.2 }, { 50, 94, 84, 12, rgb(92, 58, 40), 0.2 }, { 50, 46, 50, 50, F }, T(50, 46, 50, 30, 6, N), T(50, 46, 61, 51, 6, N) },
		["Trophée de bowling"] = { { 50, 90, 60, 14, N, 0.2 }, { 50, 76, 14, 24, OR_S, 0.1 }, { 50, 44, 48, 54, OR, 0.42 }, { 50, 24, 56, 14, OR, 0.3 }, T(22, 30, 20, 48, 7, OR), T(20, 48, 34, 58, 7, OR), T(78, 30, 80, 48, 7, OR), T(80, 48, 66, 58, 7, OR), { 42, 40, 9, 24, rgb(255, 226, 150) } },
		["Lingots d'or"] = { { 30, 74, 46, 24, OR_S, 0.12 }, { 74, 74, 42, 24, OR_S, 0.12 }, { 52, 48, 46, 24, OR, 0.12 }, { 52, 43, 34, 7, rgb(255, 226, 150), 0.3 }, { 30, 69, 34, 7, OR, 0.3 }, { 74, 69, 30, 7, OR, 0.3 } },
		["Violon"] = { { 50, 70, 56, 48, rgb(168, 84, 40), 0.5 }, { 50, 46, 42, 34, rgb(168, 84, 40), 0.5 }, { 50, 26, 10, 44, N, 0.2 }, { 50, 8, 18, 12, BOIS, 0.4 }, { 50, 66, 24, 6, F, 0.3 }, { 50, 80, 12, 18, N, 0.2 }, T(88, 12, 82, 90, 5, F) },
		["Œuf de tsar"] = { { 50, 46, 62, 80, rgb(40, 120, 100), 0.5 }, { 50, 46, 60, 10, OR, 0.3 }, { 50, 46, 14, 14, F, 0.1, 45 }, { 50, 24, 40, 6, OR, 0.3 }, { 50, 68, 44, 6, OR, 0.3 }, { 50, 90, 44, 12, OR_S, 0.3 }, { 50, 5, 12, 12, H.ROUGE } },
		["Chandelier d'argent"] = { { 50, 90, 50, 12, ACI, 0.4 }, { 50, 66, 9, 44, ACI }, { 50, 46, 76, 8, ACI, 0.5 }, { 14, 32, 11, 26, F, 0.2 }, { 50, 28, 11, 30, F, 0.2 }, { 86, 32, 11, 26, F, 0.2 }, { 14, 13, 9, 14, OR }, { 50, 7, 9, 14, OR }, { 86, 13, 9, 14, OR } },
		["Nain de jardin"] = { { 50, 78, 62, 40, rgb(64, 94, 140), 0.4 }, { 50, 46, 44, 34, rgb(222, 164, 130), 0.5 }, { 50, 62, 46, 34, F, 0.5 }, { 50, 32, 56, 12, rgb(182, 44, 44), 0.5 }, { 50, 21, 36, 22, rgb(182, 44, 44), 0.4 }, { 54, 9, 16, 18, rgb(182, 44, 44), 0.5 }, { 41, 44, 6, 7, N }, { 59, 44, 6, 7, N } },
		["Appareil photo"] = { { 50, 58, 90, 60, rgb(58, 54, 58), 0.12 }, { 50, 32, 90, 14, ACI, 0.3 }, { 50, 20, 34, 16, ACI, 0.2 }, { 50, 62, 48, 48, ACI }, { 50, 62, 36, 36, N }, { 50, 62, 22, 22, rgb(90, 128, 190) }, { 44, 56, 7, 7, F }, { 82, 20, 12, 10, H.ROUGE, 0.3 } },
		["Jambon entier"] = { { 40, 56, 72, 62, rgb(186, 88, 70), 0.5, -20 }, { 26, 62, 36, 46, rgb(236, 190, 174), 0.5, -20 }, { 26, 62, 18, 26, rgb(200, 96, 82), 0.5, -20 }, T(68, 38, 88, 22, 11, F), { 88, 15, 14, 14, F }, { 94, 25, 14, 14, F } },
		["Poisson qui chante"] = { { 50, 50, 94, 72, BOIS, 0.2 }, { 46, 48, 58, 34, rgb(104, 140, 112), 0.5 }, { 46, 56, 46, 16, F, 0.5 }, { 80, 38, 20, 14, rgb(76, 106, 86), 0.3, -40 }, { 80, 58, 20, 14, rgb(76, 106, 86), 0.3, 40 }, { 28, 44, 9, 9, N }, { 50, 78, 30, 8, OR, 0.2 } },
		["Diadème maudit"] = { { 20, 48, 26, 26, OR, 0.08, 45 }, { 50, 36, 34, 34, OR, 0.08, 45 }, { 80, 48, 26, 26, OR, 0.08, 45 }, { 50, 70, 88, 34, OR, 0.12 }, { 50, 82, 88, 10, OR_S, 0.2 }, { 50, 64, 16, 16, H.ROUGE, 0.16, 45 }, { 20, 28, 12, 12, F }, { 50, 10, 13, 13, H.ROUGE }, { 80, 28, 12, 12, F } },
	} do
		d.plat = true
		ICONES[nom] = d
	end
end
-- Bande sombre qui se fond dans l'image : elle rend le HUD lisible sans panneau ni bordure. `cles` = { place, transparence }…
function UI.voile(parent, props, angle, cles)
	local f, d, points = cadre(parent, props), Instance.new("UIGradient"), {}
	for _, c in cles do
		table.insert(points, NumberSequenceKeypoint.new(c[1], c[2]))
	end
	f.BackgroundColor3 = UI.H.CHARBON
	d.Rotation, d.Transparency, d.Parent = angle, NumberSequence.new(points), f
	return f
end
-- Deux passes : toutes les formes épaissies en noir (le contour), puis les couleurs par-dessus. `hote` a une taille en pixels.
-- teinte : remplace la couleur principale du dessin (première forme), pour les articles de la boutique.
function UI.dessiner(hote, nom, teinte)
	hote:ClearAllChildren()
	local dessin = ICONES[nom]
	if not dessin then
		return
	end
	local toile = cadre(hote, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = dessin.rot or 0 })
	local principale = dessin[1][5]
	for passe = dessin.plat and 2 or 1, 2 do
		for _, f in ipairs(dessin) do
			local p = cadre(toile, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(f[1] / 100, f[2] / 100), Size = UDim2.fromScale(f[3] / 100, f[4] / 100), Rotation = f[7] or 0, BackgroundColor3 = passe == 1 and NUIT or teinte and f[5] == principale and teinte or f[5] })
			arrondir(p, 0, passe == 1 and math.max(1.5, hote.Size.Y.Offset * 0.055) or 0, NUIT)
			p.UICorner.CornerRadius = UDim.new(f[6] or 0.5, 0)
		end
	end
end
function UI.icone(parent, nom, taille, position, ancre, teinte)
	local hote = cadre(parent, { Name = "Icone", BackgroundTransparency = 1, Size = UDim2.fromOffset(taille, taille), Position = position, AnchorPoint = ancre or Vector2.new(0.5, 0.5) })
	UI.dessiner(hote, nom, teinte)
	return hote
end

function UI.bouton(parent, contenu, couleur, taille, position, surClic, dessin)
	local b = cadre(parent, { Classe = "TextButton", AutoButtonColor = false, Text = "", BackgroundColor3 = couleur, Size = taille, Position = position or UDim2.new() })
	local h = taille.Y.Offset
	local vif = couleur:Lerp(C.BLANC, 0.18)
	local clair = couleur == JAUNE -- l'action principale : fond jaune, texte sombre
	UI.lisere(b, math.min(12, h / 2)) -- à plat, comme les tuiles du HUD ; du bois brûlé, cerné d'ambre
	if couleur == CUIR then
		b.UIStroke.Color, b.UIStroke.Transparency = UI.H.CARTON, 0.6
	end
	local e = Instance.new("UIScale")
	e.Parent = b
	local etiquette = texte(b, contenu, UDim2.new(0.9, 0, 0.7, 0), UDim2.new(0.05, 0, 0.15, 0), math.clamp(h * 0.46, 16, 34), clair and NUIT or OS)
	etiquette.UIStroke.Enabled = not clair
	if dessin then
		UI.icone(b, dessin, h * 0.62, UDim2.new(contenu == "" and 0.5 or 0, contenu == "" and 0 or h * 0.56, 0.5, 0))
		etiquette.Size, etiquette.Position = UDim2.new(1, -h * 1.2, 0.7, 0), UDim2.new(0, h * 1.06, 0.15, 0)
	end
	local function gros(oui)
		UI.animer(e, 0.12, { Scale = oui and 1.05 or 1 })
		UI.animer(b, 0.12, { BackgroundColor3 = oui and vif or couleur })
	end
	b.MouseEnter:Connect(function()
		gros(true)
	end)
	b.MouseLeave:Connect(function()
		gros(false)
	end)
	b.SelectionGained:Connect(function() -- manette
		gros(true)
	end)
	b.SelectionLost:Connect(function()
		gros(false)
	end)
	b.Activated:Connect(function()
		UI.son(88442833509532, 0.5)
		e.Scale = 0.9
		UI.animer(e, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
		surClic()
	end)
	return b, etiquette
end

-- Un choix parmi plusieurs : une seule plaque, l'option retenue en jaune. options = { { valeur, mot }… }
function UI.choix(parent, options, valeur, taille, position, surChoix)
	local fond = UI.panneau(parent, taille, position)
	fond.BackgroundColor3, fond.BackgroundTransparency = NUIT, 0.35
	local l = (taille.X.Offset - 8) / #options
	for k, o in options do
		local pris = o[1] == valeur
		local b = UI.bouton(fond, o[2], pris and JAUNE or CUIR, UDim2.fromOffset(l, taille.Y.Offset - 8), UDim2.fromOffset(4 + (k - 1) * l, 4), function()
			surChoix(o[1])
		end)
		b.BackgroundTransparency, b.UIStroke.Enabled = pris and 0 or 1, false
	end
	return fond
end
-- Un vrai personnage du jeu dans un cadre (portrait du HUD, skins de la boutique ; sans distance : en pied). modele : « chasseur » ou « raton1, 2, 3, 5 ».
UI.PORTRAIT = { Carry = "raton1", Sneak = "raton2", Brain = "raton3", Chaos = "raton5" }
function UI.portrait(parent, modele, taille, position, distance, skin, tourne)
	local vue = cadre(parent, { Classe = "ViewportFrame", Name = "Portrait_" .. modele .. (distance and not skin and "" or "_pied"), BackgroundTransparency = 1, Size = taille, Position = position, Ambient = rgb(150, 130, 190), LightColor = rgb(255, 236, 226), LightDirection = Vector3.new(0.6, -0.8, 1) })
	task.spawn(function()
		local galerie = game:GetService("ReplicatedStorage"):WaitForChild("PortraitsPasChezMoi", 30)
		local source = galerie and (skin and galerie:FindFirstChild(skin.id) or galerie:WaitForChild(modele, 10)) -- un skin sculpté a son propre mannequin
		if not (source and vue.Parent) then
			return
		end
		local m = source:Clone()
		local function coller(corps, noms, props, decalage)
			local q = Instance.new("Part")
			for nom, valeur in props do
				q[nom] = valeur
			end
			q.Anchored, q.CFrame, q.Parent = true, corps[noms[1]].CFrame * decalage, corps
		end
		if skin and skin.slot == "sac" then
			Catalogue.poserSac(m, skin, 1.7, coller)
		elseif skin and source.Name ~= skin.id then
			Catalogue.costumer(m, skin, coller)
		end
		m:PivotTo(CFrame.Angles(0, math.rad(skin and skin.slot == "sac" and 158 or -22), 0)) -- un sac se regarde de dos
		m.Parent = vue
		local vise
		if distance then
			vise = m:FindFirstChild("Head").Position - Vector3.new(0, distance * 0.09, 0)
		else
			local cf, t = m:GetBoundingBox()
			vise, distance = cf.Position, math.max(t.X, t.Y, t.Z) * 1.6 -- champ de 40° : le corps entier et un peu d'air
		end
		local cam = Instance.new("Camera")
		cam.FieldOfView, cam.CFrame, cam.Parent = 40, CFrame.lookAt(vise - Vector3.new(0, 0, distance), vise), vue
		vue.CurrentCamera = cam
		while tourne and vue.Parent do -- la caméra tourne autour du personnage : une seule valeur à changer par image
			local tour = CFrame.Angles(0, os.clock() * 0.22, 0) -- un tour en une demi-minute
			cam.CFrame = CFrame.new(vise) * tour * CFrame.lookAt(Vector3.new(0, 0, -distance), Vector3.zero)
			vue.LightDirection = tour * Vector3.new(0.6, -0.8, 1)
			task.wait()
		end
	end)
	return vue
end
-- Un article seul, sans raton dedans : chapeau, tenue, compagnon, véhicule. Immobile en vignette, il tourne en vitrine.
function UI.objet(parent, article, taille, position, tourne)
	local vue = cadre(parent, { Classe = "ViewportFrame", Name = "Objet_" .. article.id, BackgroundTransparency = 1, Size = taille, Position = position, Ambient = rgb(150, 130, 190), LightColor = rgb(255, 236, 226) })
	task.spawn(function()
		local galerie = game:GetService("ReplicatedStorage"):WaitForChild("PortraitsPasChezMoi", 30)
		local corps = galerie and galerie:WaitForChild("raton1", 10)
		if not (corps and vue.Parent) then
			return
		end
		local taille3D = article.costume and Catalogue.pieces(corps, article)
		local m, poses = Instance.new("Model"), {}
		for _, q in taille3D or {} do
			q[1].Anchored, q[1].Parent = true, m
		end
		if not taille3D then
			m, poses = Catalogue.monter((article.costume or article.vehicule or article.animal)())
		end
		for _, q in article.costume and poses or {} do -- chaque pièce à sa place sur le corps, le corps en moins
			q[1].CFrame = corps[q[2]].CFrame * q[3]
		end
		m.Parent = vue
		local cf, t = m:GetBoundingBox()
		local vise, distance = cf.Position, math.max(t.X, t.Y, t.Z) * (tourne and 1.75 or 1.5) + math.min(t.X, t.Z) / 2
		local cam = Instance.new("Camera")
		local function voir(a)
			local tour = CFrame.Angles(0, a, 0)
			cam.CFrame = CFrame.new(vise) * tour * CFrame.lookAt(Vector3.new(0, distance * 0.3, -distance), Vector3.zero)
			vue.LightDirection = tour * Vector3.new(0.6, -0.8, 1)
		end
		cam.FieldOfView, cam.Parent, vue.CurrentCamera = 40, vue, cam
		voir(article.slot == "dos" and math.pi * 0.86 or 0.5) -- une cape se regarde de dos
		while tourne and vue.Parent do
			voir(os.clock() * 0.3)
			task.wait()
		end
	end)
	return vue
end
-- Achat réussi : la carte jaillit, des rayons tournent derrière, puis tout s'efface.
function UI.feter(parent, nom, rarete, dessiner)
	local teinte = rarete and rarete[2] or C.JAUNE
	local f = cadre(parent, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 330), BackgroundTransparency = 1, ZIndex = 50 })
	local rayons = cadre(f, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, ZIndex = 50 })
	for k = 0, 5 do
		cadre(rayons, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 560), Rotation = k * 30, BackgroundColor3 = teinte, BackgroundTransparency = 0.72, ZIndex = 50 })
	end
	local carte = cadre(f, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = NUIT, ZIndex = 51 })
	arrondir(carte, 14, 4, teinte)
	dessiner(carte)
	texte(carte, "À toi !", UDim2.fromScale(0.9, 0.16), UDim2.fromScale(0.05, 0.03), 44, teinte)
	texte(carte, nom, UDim2.fromScale(0.9, 0.12), UDim2.fromScale(0.05, 0.74), 30, OS)
	texte(carte, rarete and rarete[1] or "Dans ta réserve", UDim2.fromScale(0.9, 0.08), UDim2.fromScale(0.05, 0.88), 20, teinte)
	for _, x in carte:GetDescendants() do
		if x:IsA("GuiObject") then
			x.ZIndex += 51
		end
	end
	local e = Instance.new("UIScale")
	e.Scale, e.Parent = 0.2, f
	UI.son(93529351909119, 0.7)
	UI.animer(e, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
	UI.animer(rayons, 2.4, { Rotation = 90 }, Enum.EasingStyle.Linear)
	task.delay(1.9, function()
		UI.animer(e, 0.25, { Scale = 0 }).Completed:Wait()
		f:Destroy()
	end)
end
---------------------------------------------------------------- Les toiles de la maison : de petites scènes en 3D, que le client peint sur les murs

-- peindre(b, corps) pose la scène et rend { œil, visée, ouverture }. b(l, h, p, x, y, z, couleur, forme, rotation) : posé par son dessous.
-- corps(nom, x, y, z, angle) : un personnage du jeu, debout.
UI.TOILES = {}
do
	local V, Cy, Bo = Vector3.new, Enum.PartType.Cylinder, Enum.PartType.Ball
	local DEBOUT, NOIR, OS, LAMPE = CFrame.Angles(0, 0, math.pi / 2), rgb(18, 17, 22), rgb(226, 214, 184), rgb(255, 196, 104)
	local function ciel(b, haut, bas, lune) -- un dégradé en bandes, et la lune
		for k = 0, 7 do
			b(60, 3.2, 0.4, 0, -4 + k * 3.1, -24, bas:Lerp(haut, k / 7))
		end
		if lune then
			b(0.4, lune[3], lune[3], lune[1], lune[2], -22, rgb(240, 226, 176), Cy, CFrame.Angles(0, math.pi / 2, 0))
			b(0.3, lune[3] * 1.5, lune[3] * 1.5, lune[1], lune[2] - lune[3] * 0.25, -22.6, haut:Lerp(rgb(240, 226, 176), 0.3), Cy, CFrame.Angles(0, math.pi / 2, 0))
		end
	end
	local function pin(b, x, z, h, couleur) -- tronc nu, trois branches cassées
		b(0.5, h, 0.5, x, -1, z, couleur)
		for k, c in { -1, 1, -1 } do
			b(0.2, 1.7, 0.2, x + c * 0.7, h * (0.36 + k * 0.13), z, couleur, nil, CFrame.Angles(0, 0, -c * 0.9))
		end
	end
	UI.TOILES.foret = { titre = "Il t'a déjà vu", peindre = function(b)
		ciel(b, rgb(22, 40, 58), rgb(98, 122, 116), { 3.4, 7.4, 4.6 })
		b(50, 1, 26, 0, -1.6, -12, rgb(46, 62, 54))
		for k = 0, 21 do -- la forêt, de plus en plus sombre vers nous
			local z = -20 + k // 5 * 4
			local x = (k * 7.3) % 21 - 10.5
			if math.abs(x - 0.4) > 2.2 or z < -14 then
				pin(b, x, z, 9 + k % 3 * 2, rgb(74, 96, 94):Lerp(rgb(20, 26, 30), k / 21))
			end
		end
		for k = 0, 5 do
			b(2.6 - k * 0.3, 0.1, 2.6, math.sin(k) * 0.6, -0.6, 1 - k * 2.6, rgb(120, 116, 96)) -- le sentier
		end
		-- La silhouette au bout du sentier : elle n'a que deux yeux et des bois
		b(1.6, 3.4, 0.6, 0.4, -0.6, -10, NOIR)
		b(0.8, 1.2, 0.6, 0.4, 2.8, -10, NOIR)
		for _, c in { -1, 1 } do
			b(0.2, 2.2, 0.2, 0.4 + c * 0.7, 3.7, -10, NOIR, nil, CFrame.Angles(0, 0, -c * 0.45))
			b(0.16, 1.1, 0.16, 0.4 + c * 1.4, 4.3, -10, NOIR, nil, CFrame.Angles(0, 0, -c * 1.1))
			b(0.16, 0.9, 0.16, 0.4 + c * 0.6, 4.7, -10, NOIR, nil, CFrame.Angles(0, 0, c * 0.5))
			b(0.2, 0.13, 0.1, 0.4 + c * 0.2, 3.4, -9.6, rgb(255, 36, 28))
		end
		return { V(0, 2.6, 7), V(0, 3, -10), 44 }
	end }
	UI.TOILES.manoir = { titre = "Ma maison. Pas la tienne.", peindre = function(b)
		ciel(b, rgb(30, 28, 56), rgb(166, 92, 66), { -6.4, 8.6, 4 })
		for k = 0, 3 do -- la colline
			b(20 - k * 2.4, 0.7, 12 - k * 1.6, 0, -3.6 + k * 0.55, -11, rgb(52, 56, 42):Lerp(rgb(34, 38, 32), k / 4))
		end
		b(40, 1.6, 20, 0, -4.2, -10, rgb(52, 56, 42))
		local MUR, TOIT = rgb(52, 74, 84), rgb(30, 26, 40)
		b(9, 4.6, 2, 0, -1.4, -10, MUR)
		b(4, 6.4, 2.4, 0, -1.4, -9.6, MUR:Lerp(OS, 0.08))
		b(9.6, 0.5, 2.6, 0, 3.1, -10, TOIT)
		for _, c in { -1, 1 } do
			b(3.2, 0.5, 2.8, c * 1.15, 5.7, -9.6, TOIT, nil, CFrame.Angles(0, 0, -c * 0.8))
			b(2, 7.2, 2, c * 5, -1.4, -9.8, MUR:Lerp(NOIR, 0.2))
			for k = 0, 5 do
				b(2.3 - k * 0.4, 0.6, 2.3 - k * 0.4, c * 5, 5.8 + k * 0.6, -9.8, TOIT)
			end
			for k = 0, 2 do
				b(0.7, 1, 0.1, c * 5, 0 + k * 2, -8.76, k == 1 and rgb(60, 70, 100) or LAMPE)
				b(0.6, 0.9, 0.1, c * (2.7 + k * 0.6), k == 1 and 1.3 or -0.6, -8.96, LAMPE)
			end
			b(0.6, 1, 0.1, c * 0.9, 2.2, -8.36, LAMPE)
			pin(b, c * 8.4, -7, 8, NOIR)
		end
		b(0.1, 1.1, 1.1, 0, 4.4, -8.3, LAMPE, Cy, CFrame.Angles(0, math.pi / 2, 0))
		b(1, 1.8, 0.1, 0, -1.4, -8.36, rgb(110, 34, 32))
		for k = 0, 4 do
			b(1.1 + k * 0.5, 0.1, 1.3, math.sin(k * 0.9) * 0.5, -2.2 - k * 0.28, -7 + k * 1.5, rgb(140, 116, 86))
		end
		return { V(0, 1.2, 9), V(0, 2, -10), 36 }
	end }
	UI.TOILES.nature = { titre = "Nature morte (très morte)", peindre = function(b)
		b(30, 20, 0.4, 0, -6, -7, rgb(58, 46, 38))
		b(12, 0.6, 5, 0, -1, -1, rgb(94, 62, 42))
		b(7, 0.08, 3.4, -0.6, -0.4, -0.4, rgb(168, 152, 124), nil, CFrame.Angles(0, 0.1, 0))
		b(7, 1.4, 0.08, -0.4, -1.7, 1.5, rgb(150, 134, 108))
		-- La poubelle couchée et son contenu
		local TOLE = rgb(122, 130, 132)
		b(3.2, 2.2, 2.2, -2, -0.3, -1.6, TOLE, Cy, CFrame.Angles(0, -0.35, 0))
		for k = -1, 1 do
			b(0.2, 2.4, 2.4, -2 + k * 1.2, -0.4, -1.6 + k * 0.42, TOLE:Lerp(NOIR, 0.3), Cy, CFrame.Angles(0, -0.35, 0))
		end
		b(0.1, 1.8, 1.8, -0.38, -0.1, -1.02, NOIR, Cy, CFrame.Angles(0, -0.35, 0))
		b(0.2, 2.6, 2.6, -3.9, 0.1, 0.4, TOLE:Lerp(OS, 0.2), Cy, CFrame.Angles(0, 1.2, 0.25))
		-- Une arête de poisson sur une assiette, une pomme croquée, un fromage, une bougie
		b(0.14, 2.6, 2.6, 1.5, -1.6, 0.4, OS, Cy, DEBOUT)
		b(2, 0.12, 0.16, 1.5, -0.18, 0.4, rgb(240, 234, 212))
		for k = 0, 4 do
			b(0.1, 0.1, 0.9 - k * 0.12, 1 + k * 0.32, -0.16, 0.4, rgb(240, 234, 212))
		end
		b(0.6, 0.3, 0.5, 0.5, -0.2, 0.4, rgb(214, 206, 180))
		b(0.1, 0.1, 0.1, 0.4, 0.08, 0.6, NOIR)
		b(1.1, 1.1, 1.1, -0.2, -0.4, 0.9, rgb(168, 40, 36), Bo)
		b(0.6, 0.6, 0.6, 0.14, 0, 1.2, rgb(232, 214, 160), Bo)
		b(0.08, 0.5, 0.08, -0.2, 0.6, 0.9, rgb(70, 48, 32), nil, CFrame.Angles(0, 0, 0.3))
		b(1.7, 0.9, 1.2, 3.2, -0.4, -0.7, rgb(226, 172, 62))
		b(0.1, 0.4, 0.4, 3, -0.1, -0.06, rgb(180, 128, 40), Cy, CFrame.Angles(0, math.pi / 2, 0))
		b(0.5, 2.4, 0.5, 1.2, -0.4, -1.8, rgb(222, 212, 184))
		b(1, 0.2, 1, 1.2, -0.4, -1.8, rgb(170, 128, 56))
		b(0.24, 0.6, 0.24, 1.2, 2.1, -1.8, rgb(255, 190, 90), nil, CFrame.Angles(0, 0.78, 0))
		return { V(0.3, 2.4, 7.4), V(0, 0.5, -1), 44 }
	end }
	UI.TOILES.barque = { titre = "Le Radeau de la Poubelle", peindre = function(b, corps)
		ciel(b, rgb(34, 44, 54), rgb(112, 120, 104))
		for k = 0, 5 do -- nuages
			for i = -1, 1 do
				b(3.4 - math.abs(i), 1.5 - math.abs(i) * 0.5, 1, k * 4.4 - 11 + i * 2.2, 7.4 + k % 2 * 1.4, -20 + i * 0.1, rgb(54, 60, 66):Lerp(rgb(84, 90, 92), k % 3 * 0.3))
			end
		end
		b(0.24, 5, 0.1, 5.4, 5, -21, rgb(250, 244, 200), nil, CFrame.Angles(0, 0, 0.4)) -- l'éclair
		b(0.24, 4, 0.1, 5.6, 1.6, -21, rgb(250, 244, 200), nil, CFrame.Angles(0, 0, -0.4))
		for r = 0, 4 do -- rangées de vagues
			for k = 0, 6 do
				local x, y = k * 4 - 12 + r % 2 * 2, -2.6 - r * 0.35
				b(3.4, 3.4, 1, x, y - 1, -9 + r * 2.4, rgb(48, 86, 96):Lerp(rgb(24, 44, 56), r / 5), nil, CFrame.Angles(0, 0, 0.78))
				b(0.5, 1.6, 0.2, x - 0.8, y + 0.7, -8.4 + r * 2.4, rgb(206, 218, 206), nil, CFrame.Angles(0, 0, -0.8))
			end
		end
		b(4.4, 3.2, 3.2, 0, -2, -4.6, rgb(120, 126, 128), Cy, CFrame.Angles(0, 0, 0.16))
		b(0.2, 6.4, 0.2, -1.4, 0.6, -4.6, rgb(96, 68, 46), nil, CFrame.Angles(0, 0, 0.1))
		b(2.8, 2.8, 0.1, -0.2, 3, -4.7, rgb(168, 60, 48), nil, CFrame.Angles(0, 0, 0.1))
		corps("raton2", 0.9, -0.9, -4, 0.35)
		return { V(0, 2.6, 8.4), V(0, 1.6, -5), 44 }
	end }
	UI.TOILES.cene = { titre = "La Cène des ratons", peindre = function(b, corps)
		b(40, 20, 0.4, 0, -4, -9, rgb(92, 72, 52))
		for k = -1, 1 do -- trois fenêtres sur la nuit
			b(2.8, 4.4, 0.2, k * 6, 1.4, -8.6, rgb(70, 52, 38))
			b(2.2, 3.8, 0.2, k * 6, 1.7, -8.4, rgb(46, 74, 104))
		end
		for k, nom in { "raton5", "raton1", "raton2", "raton3" } do
			corps(nom, k * 3.6 - 9, -3, -2.4, (2.5 - k) * 0.16)
		end
		b(16, 0.4, 3, 0, -0.5, 0.4, rgb(196, 182, 152))
		b(16, 2, 0.2, 0, -2.5, 1.8, rgb(180, 166, 136))
		for k = 0, 8 do
			local x = k * 1.7 - 6.8
			if k % 3 == 0 then
				b(1.4, 0.8, 1, x, -0.1, 0.5, rgb(222, 170, 62))
			elseif k % 3 == 1 then
				b(0.8, 0.8, 0.8, x, -0.1, 0.8, k % 2 == 0 and rgb(160, 44, 38) or rgb(98, 124, 58), Bo)
			else
				b(0.9, 0.7, 0.7, x, -0.1, 0.4, rgb(150, 156, 158), Cy, DEBOUT) -- boîte de conserve
			end
		end
		return { V(0, 2, 12), V(0, 1.7, -2), 36 }
	end }
	UI.TOILES.maitre = { titre = "Le maître des lieux", peindre = function(b, corps)
		ciel(b, rgb(24, 26, 44), rgb(126, 62, 48), { 1.6, 5.4, 6.4 })
		b(50, 1, 26, 0, -4, -12, rgb(44, 40, 34))
		for k = 0, 7 do
			pin(b, (k % 2 * 2 - 1) * (4 + k * 0.9), -16 + k * 1.2, 12, rgb(50, 46, 54):Lerp(NOIR, k / 9))
		end
		b(6, 1.4, 3.4, 0, -4.2, -3, rgb(70, 66, 62)) -- le rocher où il pose
		corps("chasseur", 0, -2.8, -3, 0.3)
		return { V(0, 0.4, 9.4), V(0, 1.2, -3), 42 }
	end }
end

-- Pose un personnage figé : p = { BrasG, BrasD, JambeG, JambeD, Tete = rotation autour de l'épaule, de la hanche, du cou }. Côtés vus par lui.
local function poser(m, p)
	local racine, buste, bassin = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChild("UpperTorso"), m:FindFirstChild("LowerTorso")
	if not (racine and buste and bassin) then
		return
	end
	local outil = m:FindFirstChild("body") -- l'objet qu'il tient d'habitude
	if outil then
		outil:Destroy()
	end
	for _, d in m:GetDescendants() do -- figé pour de bon : une soudure ramènerait les poils à leur place
		if d:IsA("WeldConstraint") or d:IsA("JointInstance") or d:IsA("Constraint") then
			d:Destroy()
		end
	end
	local base = racine.CFrame
	local function lieu(q)
		return base:PointToObjectSpace(q.Position)
	end
	local sculpte = m:GetAttribute("Sculpte")
	local hautBuste, hanche, large = lieu(buste).Y + buste.Size.Y / 2, lieu(bassin).Y - 0.1, sculpte and 0.6 or buste.Size.X / 2
	local tours = {}
	for cote, s in { G = -1, D = 1 } do
		local nom = s < 0 and "Left" or "Right"
		local bras, jambe = m:FindFirstChild(nom .. "UpperArm"), m:FindFirstChild(nom .. "UpperLeg")
		local e, h = bras and lieu(bras) + Vector3.new(-s * bras.Size.X * 0.3, bras.Size.Y * 0.35, 0) or Vector3.zero, jambe and lieu(jambe) + Vector3.new(0, jambe.Size.Y * 0.4, 0) or Vector3.zero
		if sculpte then -- l'épaule et la hanche de la sculpture
			e, h = base:PointToObjectSpace(bras[nom .. "ShoulderRigAttachment"].WorldPosition), base:PointToObjectSpace(jambe[nom .. "HipRigAttachment"].WorldPosition)
		end
		tours["Bras" .. cote], tours["Jambe" .. cote] = e, h
	end
	tours.Tete = Vector3.new(0, hautBuste, 0)
	if sculpte then
		tours.Tete = base:PointToObjectSpace(m.Head.NeckRigAttachment.WorldPosition)
	end
	for _, q in m:GetDescendants() do
		if q:IsA("BasePart") and q ~= racine and q ~= buste and q ~= bassin then
			local v = lieu(q)
			local cote = v.X < 0 and "G" or "D"
			local nom = v.Y > hautBuste + 0.05 and "Tete" or math.abs(v.X) > large + 0.04 and v.Y > hanche - 0.6 and "Bras" .. cote or v.Y < hanche and math.abs(v.Z) < 0.8 and "Jambe" .. cote
			local membre = q:GetAttribute("Membre")
			if membre then
				cote = membre:sub(1, 4) == "Left" and "G" or "D"
				nom = membre == "Head" and "Tete" or (membre:find("Arm") or membre:find("Hand")) and "Bras" .. cote or (membre:find("Leg") or membre:find("Foot")) and "Jambe" .. cote
			end
			if nom and p[nom] then
				local pivot = base * CFrame.new(tours[nom])
				q.CFrame = pivot * p[nom] * pivot:Inverse() * q.CFrame
			end
		end
	end
end
-- Le cerf du jumpscare : bras tendus vers toi, gueule grande ouverte, crocs, langue, et le noir au fond.
function UI.gueule(m)
	local hache = m:FindFirstChild("Hache", true) -- les mains vides : elle passerait devant sa figure
	if hache then
		hache:Destroy()
	end
	poser(m, { BrasG = CFrame.Angles(math.rad(78), 0, math.rad(24)), BrasD = CFrame.Angles(math.rad(78), 0, math.rad(-24)) })
	if m:GetAttribute("Chasseur") then -- sans sculpture : la visière se relève ; la mâchoire de la Créature se décroche
		local pivot = m.Head.CFrame * CFrame.new(0, 1.1, -0.2)
		for _, p in m:GetDescendants() do
			if p.Name == "Visiere" then
				p.CFrame = pivot * CFrame.Angles(math.rad(82), 0, 0) * pivot:Inverse() * p.CFrame
			elseif p.Name == "Bouche" then
				p.Size, p.CFrame = Vector3.new(p.Size.X * 1.4, p.Size.Y * 1.7, p.Size.Z), p.CFrame * CFrame.new(0, -0.3, 0)
			elseif p.Name == "DentBasse" then
				p.CFrame *= CFrame.new(0, -0.58, 0)
			end
		end
		return
	end
	local tete, museau, machoire = m:FindFirstChild("Head"), m:FindFirstChild("Muzzle", true), m:FindFirstChild("Jaw", true)
	if not (tete and museau and machoire) then
		return
	end
	local base = tete.CFrame * CFrame.new(0, 0.3, -0.5) -- la charnière
	local haut, bas = base * CFrame.Angles(math.rad(3), 0, 0), base * CFrame.Angles(math.rad(-40), 0, 0)
	local function bloc(l, h, p, cf, couleur)
		local q = Instance.new("Part")
		q.Size, q.CFrame, q.Color, q.Anchored, q.Material, q.Parent = Vector3.new(l, h, p), cf, couleur, true, Enum.Material.SmoothPlastic, m
	end
	museau.Size, museau.CFrame = Vector3.new(0.8, 0.34, 1.16), haut * CFrame.new(0, 0.19, -0.5)
	machoire.Size, machoire.CFrame = Vector3.new(0.78, 0.26, 1.24), bas * CFrame.new(0, -0.17, -0.55)
	local nez = m:FindFirstChild("Nose", true)
	if nez then
		nez.Size, nez.CFrame, nez.Color = Vector3.new(0.4, 0.2, 0.12), haut * CFrame.new(0, 0.25, -1.08), rgb(20, 14, 16)
	end
	local CROC, CHAIR, NOIR = rgb(236, 224, 190), rgb(74, 10, 18), rgb(6, 2, 4)
	bloc(0.9, 1.1, 0.12, base * CFrame.new(0, -0.3, -0.18), NOIR) -- la gorge
	bloc(0.74, 0.06, 1.16, haut * CFrame.new(0, 0, -0.55), CHAIR)
	bloc(0.68, 0.06, 1.1, bas * CFrame.new(0, -0.02, -0.55), CHAIR)
	bloc(0.34, 0.1, 0.86, bas * CFrame.new(0, 0.05, -0.5) * CFrame.Angles(math.rad(7), 0, 0), rgb(196, 42, 52)) -- la langue
	for _, rangee in { { haut, -1, 0.35 }, { bas, 1, 0.31 } } do
		local cf, sens, large = rangee[1], rangee[2], rangee[3]
		local function croc(x, z, long, gros)
			bloc(gros, long * 0.62, gros, cf * CFrame.new(x, sens * long * 0.3, z) * CFrame.Angles(0, math.rad(45), 0), CROC)
			bloc(gros * 0.55, long * 0.5, gros * 0.55, cf * CFrame.new(x, sens * long * 0.75, z) * CFrame.Angles(0, math.rad(45), 0), CROC)
		end
		for k = -3, 3 do -- devant ; les deux du bord sont les longs
			local long = math.abs(k) == 3
			croc(k * large * 0.31, -1.02, long and 0.46 or 0.17 + k % 2 * 0.07, long and 0.11 or 0.075)
		end
		for k = 0, 3 do -- sur les côtés
			for _, s in { -1, 1 } do
				croc(s * large, -0.82 + k * 0.19, 0.22 - k * 0.03, 0.08)
			end
		end
	end
end
-- Peint une scène dans un cadre : son décor, ses personnages, sa caméra.
function UI.chasseur() -- le mannequin de celui qui chasse dans la partie en cours
	local RS = game:GetService("ReplicatedStorage")
	local tableau = RS:FindFirstChild("PartieEnCours")
	local _, id = require(RS:WaitForChild("Config")).chasseur(tableau and tableau:GetAttribute("Lieu"))
	return id == "cerf" and "chasseur" or id
end
function UI.peindre(vue, monde, scene)
	local galerie = game:GetService("ReplicatedStorage"):WaitForChild("PortraitsPasChezMoi", 20)
	local vues = scene.peindre(function(l, h, p, x, y, z, couleur, forme, rot)
		local q = Instance.new("Part")
		q.Size, q.CFrame, q.Color, q.Shape = Vector3.new(l, h, p), CFrame.new(x, y + (forme == Enum.PartType.Cylinder and p or h) / 2, z) * (rot or CFrame.identity), couleur, forme or Enum.PartType.Block
		q.Anchored, q.Material, q.Parent = true, Enum.Material.SmoothPlastic, monde
	end, function(corps, x, y, z, angle, pose)
		local c = galerie and galerie:FindFirstChild(corps == "chasseur" and UI.chasseur() or corps)
		c = c and c:Clone()
		if c then
			local cf, t = c:GetBoundingBox()
			if pose then
				poser(c, pose)
			end
			c:PivotTo(CFrame.new(x, y + (c:GetPivot().Y - cf.Y + t.Y / 2), z) * CFrame.Angles(0, math.pi + angle, 0) * (pose and pose.Corps or CFrame.identity))
			c.Parent = monde
		end
	end)
	local cam = Instance.new("Camera")
	cam.FieldOfView, cam.CFrame, cam.Parent = vues[3], CFrame.lookAt(vues[1], vues[2]), vue
	vue.CurrentCamera, vue.BackgroundColor3 = cam, rgb(24, 26, 34)
	vue.LightDirection, vue.Ambient, vue.ImageColor3 = Vector3.new(-0.5, -0.8, -0.7), rgb(168, 154, 140), rgb(246, 228, 196)
end

---------------------------------------------------------------- Les scènes des grands écrans : victoire, défaite, capture. Des images fixes : une seule image à calculer, même sur téléphone.

UI.SCENES = {}
do
	local V, A, Cy, Bo = Vector3.new, function(x, y, z)
		return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0))
	end, Enum.PartType.Cylinder, Enum.PartType.Ball
	local DEBOUT, FACE = A(0, 0, 90), A(0, 90, 0)
	local NOIR, OR, OR2, JUTE = rgb(16, 14, 18), rgb(255, 190, 52), rgb(214, 138, 30), rgb(176, 132, 82)
	local function rond(b, h, d, x, y, z, c) -- un cylindre debout, posé en y
		b(h, d, d, x, y + h / 2 - d / 2, z, c, Cy, DEBOUT)
	end
	local function sac(b, x, y, z, t, c)
		b(t, t * 0.94, t, x, y - t * 0.08, z, c, Bo)
		rond(b, t * 0.22, t * 0.2, x, y + t * 0.8, z, c:Lerp(NOIR, 0.35))
		b(t * 0.34, t * 0.2, t * 0.12, x - t * 0.1, y + t * 0.96, z, c, nil, A(0, 0, 24))
		b(t * 0.34, t * 0.2, t * 0.12, x + t * 0.12, y + t * 0.96, z, c, nil, A(0, 0, -30))
	end
	local function poubelle(b, x, z, h, d, c)
		rond(b, h, d, x, 0, z, c)
		for k = 0, 9 do -- les nervures de la tôle
			local a = k * math.pi / 5
			b(0.12, h * 0.8, 0.12, x + math.sin(a) * d * 0.495, h * 0.08, z + math.cos(a) * d * 0.495, c:Lerp(NOIR, 0.28), nil, CFrame.Angles(0, a, 0))
		end
		rond(b, 0.24, d * 1.1, x, h - 0.2, z, c:Lerp(rgb(255, 255, 255), 0.22))
		rond(b, 0.2, d * 1.04, x, 0, z, c:Lerp(NOIR, 0.4))
		rond(b, 0.05, d * 0.96, x, h + 0.02, z, NOIR)
		for k = 0, 8 do -- le butin qui déborde
			local a = k * 0.7
			local t = 0.7 + k % 3 * 0.16
			b(t, t, t, x + math.sin(a) * d * 0.34, h - 0.24, z + math.cos(a) * d * 0.34, ({ OR, rgb(74, 128, 150), OR2, rgb(150, 58, 48) })[k % 4 + 1], k % 2 == 0 and Bo or nil, CFrame.Angles(a, a, 0))
		end
	end
	local function piece(b, x, y, z, r)
		b(0.12, 0.6, 0.6, x, y, z, OR, Cy, r or DEBOUT)
		b(0.14, 0.36, 0.36, x, y + 0.12, z, OR2, Cy, r or DEBOUT)
	end
	UI.SCENES.victoire = { peindre = function(b, corps)
		poubelle(b, -4.3, -0.6, 3, 2.9, rgb(70, 108, 78))
		poubelle(b, 0, -1.2, 3.9, 3.1, rgb(134, 140, 144))
		poubelle(b, 4.3, -0.6, 2.7, 2.9, rgb(98, 88, 120))
		corps("raton2", -4.3, 3.1, -0.6, 0.18, { BrasG = A(0, 0, -148), BrasD = A(0, 0, 128), JambeG = A(14, 0, -12), JambeD = A(-6, 0, 12), Tete = A(4, 0, 9), Corps = A(0, 0, 5) })
		corps("raton1", 0, 4, -1.2, -0.08, { BrasG = A(0, 0, -164), BrasD = A(0, 0, 118), JambeG = A(0, 0, -10), JambeD = A(0, 0, 10), Tete = A(8, 0, -5) })
		corps("raton5", 4.3, 2.8, -0.6, -0.22, { BrasG = A(0, 0, -122), BrasD = A(0, 0, 152), JambeG = A(-8, 0, -12), JambeD = A(12, 0, 12), Tete = A(4, 0, -10), Corps = A(0, 0, -6) })
		-- La coupe, au bout du bras levé
		local x, y, z = 2.1, 9, -1.1
		rond(b, 0.24, 1, x, y, z, rgb(70, 46, 30))
		rond(b, 0.5, 0.3, x, y + 0.24, z, OR2)
		b(1.3, 1.2, 1.3, x, y + 0.5, z, OR, Bo)
		rond(b, 0.62, 1.3, x, y + 1.1, z, OR)
		rond(b, 0.12, 1.5, x, y + 1.66, z, OR:Lerp(rgb(255, 255, 255), 0.4))
		for _, s in { -1, 1 } do
			b(0.5, 0.14, 0.18, x + s * 0.82, y + 1.5, z, OR2)
			b(0.14, 0.6, 0.18, x + s * 1.02, y + 0.98, z, OR2)
			b(0.5, 0.14, 0.18, x + s * 0.76, y + 0.9, z, OR2, nil, A(0, 0, s * 30))
		end
		sac(b, -6.7, 0, 0.6, 2.2, rgb(40, 38, 48))
		sac(b, -2.2, 0, 2, 2, JUTE)
		sac(b, 1.9, 0, 1.9, 2.3, rgb(46, 43, 54))
		for k = 0, 15 do
			piece(b, (k * 4.3) % 12.1 - 6, 0, 2.6 + k % 4 * 0.5)
		end
		return { V(0, 6.6, 21), V(0, 5.5, 0), 36 }
	end }
	-- Une pièce vue de l'intérieur : sol, mur du fond et poutres, assez larges pour tous les écrans.
	local function planches(b, z0, sol, n)
		for k = 0, n do
			b(60, 0.4, 1.9, 0, -0.42, z0 + k * 2, sol:Lerp(NOIR, k % 3 * 0.14))
		end
	end
	UI.SCENES.defaite = { lumiere = rgb(255, 196, 150), ambiance = rgb(88, 74, 84), peindre = function(b, corps)
		planches(b, -13, rgb(116, 70, 44), 13)
		b(60, 22, 0.6, 0, 0, -14, rgb(86, 46, 42))
		b(60, 3.4, 0.3, 0, 0, -13.6, rgb(70, 42, 32))
		b(60, 0.4, 0.5, 0, 3.4, -13.5, rgb(104, 64, 42))
		for k = -5, 5 do
			b(0.7, 22, 0.7, k * 6 + 3, 0, -13.5, rgb(62, 38, 32))
		end
		b(60, 1, 0.9, 0, 12.6, -13.4, rgb(62, 38, 32))
		-- La porte ouverte sur la nuit, le cerf devant
		b(5.4, 10.4, 0.3, -8.2, 0, -13.3, rgb(112, 70, 44))
		b(4.4, 9.8, 0.3, -8.2, 0, -13.1, rgb(38, 56, 92))
		b(0.2, 1.9, 1.9, -7.2, 7, -13, rgb(226, 220, 190), Cy, FACE)
		for k = 0, 3 do
			b(0.26, 6.4 + k % 2 * 1.6, 0.1, -10 + k * 1.2, 0, -12.9, rgb(20, 28, 46), nil, A(0, 0, k * 3 - 4))
		end
		-- La fenêtre, la commode renversée, le tapis
		b(4.6, 5.4, 0.3, 14.5, 5, -13.3, rgb(112, 70, 44))
		b(3.8, 4.6, 0.3, 14.5, 5.4, -13.1, rgb(38, 56, 92))
		b(0.3, 4.6, 0.3, 14.5, 5.4, -12.9, rgb(112, 70, 44))
		b(3.8, 0.3, 0.3, 14.5, 7.5, -12.9, rgb(112, 70, 44))
		b(4.6, 3, 2.4, -14.4, 0, -10.8, rgb(104, 60, 38))
		for k = 0, 1 do
			b(4, 1.1, 0.2, -14.4, 0.3 + k * 1.3, -9.5, rgb(130, 80, 50))
			b(0.5, 0.2, 0.2, -14.4, 0.8 + k * 1.3, -9.3, OR2)
		end
		rond(b, 0.06, 13, -4.6, 0, -4, rgb(108, 28, 34))
		rond(b, 0.08, 11, -4.6, 0, -4, rgb(84, 24, 36))
		corps("chasseur", -8.4, 0, -5.4, 0.62, { BrasD = A(150, 0, 24), BrasG = A(64, 0, -26), JambeG = A(24), JambeD = A(-22), Tete = A(-6, 0, 6), Corps = A(-8) })
		-- Le raton détale, son sac sur l'épaule, et sème ses pièces
		corps("raton1", -3.2, 0.4, -2.2, 0.8, { BrasD = A(136, 0, -16), BrasG = A(-58, 0, -18), JambeG = A(52), JambeD = A(-48), Tete = A(6, 0, -6), Corps = A(-13) })
		sac(b, -4.9, 2.3, -3, 2.3, JUTE)
		for k = 0, 6 do
			piece(b, -4.6 - k * 0.55, k % 3 * 0.8, -0.6 + k % 4 * 0.6, k % 3 == 0 and DEBOUT or A(k * 40, k * 50, 60))
		end
		return { V(0, 5, 15), V(0, 4.9, -6), 38 }
	end }
	UI.SCENES.capture = { lumiere = rgb(255, 190, 134), ambiance = rgb(72, 70, 88), peindre = function(b, corps)
		-- La cave : dalles, murs de pierre
		for i = 0, 7 do
			for k = -8, 8 do
				b(3.4, 0.4, 2.5, k * 3.5 + i % 2 * 1.7, -0.42, -10 + i * 2.6, rgb(66, 62, 70):Lerp(NOIR, (i * 3 + k * 5) % 4 * 0.09))
			end
		end
		b(64, 25, 0.4, 0, -1, -12, rgb(30, 28, 36))
		b(64, 0.3, 26, 0, -0.6, 0, rgb(30, 28, 36))
		for i = 0, 8 do
			for k = -9, 9 do
				b(3, 1.5, 0.5, k * 3.2 + i % 2 * 1.6, 0.1 + i * 1.65, -11.7, rgb(72, 68, 80):Lerp(NOIR, (i * 5 + k * 7) % 5 * 0.1))
			end
		end
		b(64, 1.3, 1.6, 0, 12, -9, rgb(64, 42, 30))
		-- La cage : des montants de bois, des barreaux, un cadenas
		local X, BOIS, FER = 4.4, rgb(122, 78, 48), rgb(98, 102, 112)
		b(8.2, 0.5, 6.4, X, 0, -2, BOIS)
		b(8.2, 0.6, 6.4, X, 8.6, -2, BOIS:Lerp(NOIR, 0.15))
		for _, sx in { -1, 1 } do
			for _, sz in { -1, 1 } do
				b(0.8, 8.4, 0.8, X + sx * 3.7, 0.3, -2 + sz * 2.8, BOIS)
				for _, y in { 0.8, 7.9 } do
					b(1, 0.5, 1, X + sx * 3.7, y, -2 + sz * 2.8, FER)
				end
			end
			for k = -2, 2 do
				rond(b, 8.2, 0.24, X + sx * 3.7, 0.4, -2 + k, FER)
			end
		end
		for k = -3, 3 do
			rond(b, 8.2, 0.24, X + k * 0.98, 0.4, -4.8, FER:Lerp(NOIR, 0.3))
			if k ~= 0 then -- un barreau manque au milieu : on voit son visage
				rond(b, 8.2, 0.28, X + (k > 0 and 0.4 or -0.4) + k * 0.94, 0.4, 0.8, FER)
			end
		end
		b(7, 0.36, 0.3, X, 1.2, 0.9, FER)
		b(7, 0.36, 0.3, X, 7.6, 0.9, FER)
		corps("raton1", X, 0.5, -1.4, -0.12, { BrasG = A(78, 0, 14), BrasD = A(78, 0, -14), Tete = A(-13, 0, 8) })
		b(1.3, 1.2, 0.5, X + 3.5, 3.4, 1.5, OR2)
		b(0.24, 0.4, 0.1, X + 3.5, 3.8, 1.78, NOIR)
		for _, s in { -1, 1 } do
			b(0.2, 0.8, 0.2, X + 3.5 + s * 0.36, 4.5, 1.5, FER)
		end
		b(0.92, 0.2, 0.2, X + 3.5, 5.2, 1.5, FER)
		-- Dans l'ombre : caisses et sacs
		b(3.6, 3.4, 3.4, -12.5, 0, -8, rgb(92, 60, 40), nil, A(0, 14, 0))
		b(2.8, 2.6, 2.8, -12.2, 3.4, -8, rgb(80, 52, 36), nil, A(0, -10, 0))
		sac(b, -9.4, 0, -6.4, 2.8, rgb(40, 38, 48))
		sac(b, -14, 0, -4.2, 3.2, rgb(34, 32, 42))
		sac(b, 13.4, 0, -6, 3, rgb(40, 38, 48))
		return { V(0, 5, 19.4), V(0, 4.8, -4), 34 }
	end }
end
-- Pose une scène dans un écran. Sans taille : tout l'écran, quelle que soit l'échelle du parent.
function UI.scene(parent, nom, echelle, taille, position)
	local scene = UI.SCENES[nom]
	local v = workspace.CurrentCamera.ViewportSize
	local vue = cadre(parent, { Classe = "ViewportFrame", Name = "Scene_" .. nom, BackgroundTransparency = 1, Size = taille or UDim2.fromOffset(v.X / echelle + 4, v.Y / echelle + 4), AnchorPoint = position and Vector2.zero or Vector2.new(0.5, 0.5), Position = position or UDim2.fromScale(0.5, 0.5) })
	task.spawn(function()
		local monde = Instance.new("WorldModel")
		monde.Parent = vue
		UI.peindre(vue, monde, scene)
		vue.ImageColor3 = vue:GetAttribute("Ombre") and rgb(20, 14, 26) or C.BLANC
		vue.LightDirection, vue.LightColor, vue.Ambient = Vector3.new(-0.45, -0.7, -0.8), scene.lumiere or rgb(255, 236, 206), scene.ambiance or rgb(140, 122, 112)
	end)
	return vue
end

-- Une illustration plein écran (modeles/ecrans), qui avance à peine. Rend nil si elle n'est pas en ligne. `nuit` : la moitié droite s'éteint, sous le texte.
function UI.affiche(parent, nom, echelle)
	local id = require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).Affiches[nom] or 0
	if id == 0 then
		return nil
	end
	local v = workspace.CurrentCamera.ViewportSize
	local boite = cadre(parent, { Name = "Affiche", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(v.X / echelle + 4, v.Y / echelle + 4), BackgroundColor3 = Color3.new(), ClipsDescendants = true })
	local image = cadre(boite, { Classe = "ImageLabel", Name = "Affiche_" .. nom, Image = "rbxassetid://" .. id, ScaleType = Enum.ScaleType.Crop, BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.3, 0.5), Position = UDim2.fromScale(0.3, 0.5), Size = UDim2.fromScale(1, 1) })
	UI.animer(image, 14, { Size = UDim2.fromScale(1.08, 1.08) }, Enum.EasingStyle.Sine)
	for k, points in { { { 0, 1 }, { 0.42, 1 }, { 0.66, 0.3 }, { 1, 0.12 } }, { { 0, 0.55 }, { 0.2, 1 }, { 0.72, 1 }, { 1, 0.2 } } } do -- à droite, puis en haut et en bas
		local nuit, fondu, cles = cadre(boite, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(7, 6, 9) }), Instance.new("UIGradient"), {}
		for n, p in points do
			cles[n] = NumberSequenceKeypoint.new(p[1], p[2])
		end
		fondu.Transparency, fondu.Rotation, fondu.Parent = NumberSequence.new(cles), (k - 1) * 90, nuit
	end
	return boite
end
-- Qui chasse, tel que ses illustrations le nomment.
function UI.traqueur()
	local qui = UI.chasseur()
	return qui == "chasseur" and "cerf" or qui
end

-- Le jumpscare : des yeux dans le noir, puis plus rien, puis il est sur toi. Rend la vignette, cachée, réglée sur son ombre pour l'écran suivant.
-- Les six temps d'un chasseur sculpté : { instant, mâchoire, distance, hauteur visée depuis ses yeux, hauteur de la caméra au-dessus, champ, (deux colonnes de la planche, ignorées : il reste toujours de face), tête levée }.
-- Les mêmes cadrages que la planche (outils/sculpture/corps/planche.py).
UI.PLANS = {
	cerf = { -- de loin et serré : de près, son long museau cacherait sa gueule
		{ 0, "Head", 9.4, -1.1, 0.1, 31, 0, 0, 0 },
		{ 0.17, "Head", 6.6, -0.75, -0.1, 31, 0, 0, 2 },
		{ 0.36, "Mi", 5.6, -0.9, -0.2, 29, 0, 0, 4 },
		{ 0.62, "Cri", 4.9, -0.88, -0.3, 32, 0, 0, 5 },
		{ 0.8, "Cri", 4.1, -0.78, -0.32, 34, 0, 0, 5 },
		{ 1.12, "Cri", 2.95, -0.42, -0.3, 34, 0, 0, 5 },
	},
	bouffon = {
		{ 0, "Head", 8.21, -1.26, 0.3, 32.4, 0, 0, 0 },
		{ 0.17, "Head", 4.51, -0.72, 0.06, 33.4, -3, -0.3, 0 },
		{ 0.36, "Head", 2.66, -0.22, -0.06, 34.5, -14, -0.3, 0 },
		{ 0.62, "Trois", 2.19, -0.34, -0.06, 38.2, -16, -0.12, 0 },
		{ 0.8, "Cri", 1.73, -0.38, -0.07, 42.7, -18, 0, 3 },
		{ 1.12, "Cri", 1.14, -0.36, -0.06, 53.1, -22, 0, 4 },
	},
	creature = {
		{ 0, "Head", 9.2, -0.6, 0.2, 32, 0, 0, 0 }, -- de loin, pour voir ses bras
		{ 0.17, "Head", 5, -0.35, 0, 30, 0, 0, 0 },
		{ 0.36, "Mi", 3.6, -0.35, -0.05, 30, 0, 0, 0 },
		{ 0.62, "Cri", 2.9, -0.42, -0.1, 34, 0, 0, -2 },
		{ 0.8, "Cri", 2.4, -0.42, -0.12, 38, 0, 0, -3 },
		{ 1.12, "Cri", 1.7, -0.4, -0.1, 42, 0, 0, -4 },
	},
}
-- Avant le cri, une fois sur cinq rien ; sinon une petite scène qui n'a aucun sens, jamais deux fois la même de suite. Chasseurs sculptés seulement.
-- Un temps : d durée · noir rien à l'écran · coupe saute au lieu de glisser · v gueule (0 à 1) · l distance · y visée depuis les yeux · h hauteur de la caméra · f champ
-- p tête levée · yeux ouverts (0 à 1) · mache il mâche · tremble · son { numéro, volume, vitesse, début }. Ce qui n'est pas dit garde sa valeur.
local OS, GRELOT, HERBE, COUINE = 9119559518, 9113782484, 9120830503, 9125994570
UI.SCENETTES = { -- toujours de face, droit, les yeux vers toi (demande du créateur) : ni à l'envers, ni de dos, ni de côté. Contrôlé par test_scenettes.mjs
	cerf = {
		sieste = { -- il dort debout, il ronfle. Un œil s'ouvre
			{ d = 0.95, coupe = true, l = 3.4, y = -0.75, h = -0.7, f = 38, p = -10, yeux = 0, v = 0.1, son = { 9113985466, 1.6, 0.55 } },
			{ d = 0.4, p = -13 },
			{ d = 0.06, yeux = 1, borgne = true, son = { OS, 0.5, 1.5 } },
			{ d = 0.5 },
			{ d = 0.05, borgne = false, p = 0, h = -0.2, l = 2.9 },
			{ d = 0.12 },
		},
		broute = { -- il mâche tranquillement ta salade en te regardant, puis s'arrête net
			{ d = 1.1, coupe = true, l = 4.4, y = -0.7, f = 36, p = -8, v = 0.1, mache = 1, herbe = true, son = { HERBE, 1.4, 1.3 } },
			{ d = 0.35, mache = 0 },
			{ d = 0.07, p = 0, l = 3.6, son = { OS, 1.4, 1.1 } },
			{ d = 0.45 },
		},
		monte = { -- sa ramure d'abord, puis ses yeux : il se relève devant toi, lentement
			{ d = 0, coupe = true, l = 4.2, y = 3.2, f = 40, v = 0.1, son = { 9114039642, 1.2, 0.8, 1.5 } },
			{ d = 1, y = -0.55 },
			{ d = 0.35 },
			{ d = 0.1, l = 3.1, son = { OS, 1.5, 0.8 } },
		},
		clins = { -- il cligne des yeux ; à chaque fois qu'il les rouvre, il est plus près
			{ d = 0.4, coupe = true, l = 7.5, y = -0.8, f = 36, son = { 9113985466, 1, 0.7 } }, { d = 0.12, yeux = 0 }, { d = 0.16, noir = true },
			{ d = 0.36, coupe = true, yeux = 1, l = 4.9, y = -0.65 }, { d = 0.1, yeux = 0 }, { d = 0.14, noir = true },
			{ d = 0.32, coupe = true, yeux = 1, l = 3, y = -0.45, v = 0.2, son = { OS, 1.2, 0.9 } },
		},
	},
	bouffon = {
		boite = { -- le diable à ressort : trois notes, puis il jaillit et rebondit, bien en face
			{ d = 0.24, noir = true, son = { GRELOT, 0.8, 0.8 } },
			{ d = 0.24, noir = true, son = { GRELOT, 0.9, 1 } },
			{ d = 0.42, noir = true, son = { GRELOT, 1, 1.25 } },
			{ d = 0, coupe = true, l = 4.6, y = 3.2, f = 40, son = { GRELOT, 2, 0.7 } },
			{ d = 0.1, y = -1.1 }, { d = 0.12, y = 0.2 }, { d = 0.12, y = -0.7 }, { d = 0.12, y = -0.3 },
			{ d = 0.3 },
		},
		sourire = { -- immobile. Son sourire grandit, cran par cran, comme une boîte à musique
			{ d = 0.45, coupe = true, l = 4.6, y = -0.7, f = 38 },
			{ d = 0.1, v = 0.25, son = { OS, 1, 1.3 } }, { d = 0.3 },
			{ d = 0.1, v = 0.5, l = 4.1, son = { OS, 1.1, 1.15 } }, { d = 0.3 },
			{ d = 0.1, v = 0.75, l = 3.6, son = { OS, 1.4, 0.95 } },
			{ d = 0.25 },
		},
		soleil = { -- un, deux, trois : à chaque noir il est plus près, et il sourit plus
			{ d = 0.36, coupe = true, l = 9, y = -1.2, f = 34, son = { GRELOT, 0.6, 1 } }, { d = 0.24, noir = true },
			{ d = 0.3, coupe = true, l = 5.4, y = -0.7, v = 0.25, son = { GRELOT, 1, 0.9 } }, { d = 0.2, noir = true },
			{ d = 0.26, coupe = true, l = 2.9, y = -0.3, v = 0.5, son = { GRELOT, 1.5, 0.75 } }, { d = 0.3, noir = true },
		},
	},
	creature = {
		pleurs = { -- elle pleure, la tête basse. Elle s'arrête d'un coup, et te regarde
			{ d = 1.05, coupe = true, l = 4.8, y = -0.8, f = 36, p = -14, tremble = 1, son = { 9113983944, 5, 0.9 } },
			{ d = 0.35, tremble = 0 },
			{ d = 0.12, p = 0, son = { OS, 1.8, 0.75 } },
			{ d = 0.45, l = 3.8 },
		},
		silence = { -- elle est déjà là, et sa bouche s'allonge sans un bruit
			{ d = 0.5, coupe = true, l = 4, y = -0.5, f = 40 },
			{ d = 0.9, v = 1, l = 3.2, son = { 9114039642, 1.2, 0.6, 1.5 } },
			{ d = 0.2, noir = true },
		},
		couloir = { -- on suit son cou, trop long, jusqu'à un visage qui regardait déjà
			{ d = 0, coupe = true, l = 2.8, y = -3.4, f = 44, p = -12 },
			{ d = 1.05, y = -0.7, son = { 9113983944, 4, 0.7 } },
			{ d = 0.3 },
			{ d = 0.08, p = 0, l = 2.4, son = { OS, 1.4, 1 } },
			{ d = 0.12 },
		},
	},
}
local derniere, vus = nil, 0
function UI.scenette(qui) -- UI.essai : en imposer une (outils/test_scenettes.mjs)
	local noms = {}
	for nom in UI.SCENETTES[qui] or {} do
		if nom ~= derniere then
			table.insert(noms, nom)
		end
	end
	vus += 1 -- on s'habitue : après deux captures, la petite scène devient rare et le cri arrive plus vite
	derniere = UI.essai or #noms > 0 and math.random() < (vus > 2 and 0.25 or 0.8) and noms[math.random(#noms)] or nil
	return derniere and UI.SCENETTES[qui][derniere]
end
local OUVERTS = { Head = 0, Quart = 0.25, Mi = 0.5, Trois = 0.75, Cri = 1 }
-- Le corps qu'on copie est celui de la partie : penché, le bras levé, la tête tournée ailleurs. On le remet debout, droit, tête devant : sinon son visage arrive de côté, voire à l'envers.
function UI.redresser(double)
	local racine, liens = double:FindFirstChild("HumanoidRootPart"), {}
	local function lier(a, b, ecart)
		if a and b and a:IsDescendantOf(double) and b:IsDescendantOf(double) then
			liens[a], liens[b] = liens[a] or {}, liens[b] or {}
			table.insert(liens[a], { b, ecart })
			table.insert(liens[b], { a, ecart:Inverse() })
		end
	end
	for _, l in double:GetDescendants() do
		if l:IsA("AnimationConstraint") then
			if l.Attachment0 and l.Attachment1 then
				lier(l.Attachment0.Parent, l.Attachment1.Parent, l.Attachment0.CFrame * l.Attachment1.CFrame:Inverse())
			end
		elseif l:IsA("WeldConstraint") then
			if l.Part0 and l.Part1 then
				lier(l.Part0, l.Part1, l.Part0.CFrame:ToObjectSpace(l.Part1.CFrame))
			end
		elseif l:IsA("Weld") then
			l.C0 = l:GetAttribute("Repos") or l.C0 -- mâchoire, oreilles, paupières : comme au repos
			lier(l.Part0, l.Part1, l.C0 * l.C1:Inverse())
		end
	end
	if not racine then
		return
	end
	local places, file = { [racine] = CFrame.identity }, { racine }
	while #file > 0 do
		local p = table.remove(file)
		p.CFrame = places[p]
		for _, l in liens[p] or {} do
			if not places[l[1]] then
				places[l[1]] = places[p] * l[2]
				table.insert(file, l[1])
			end
		end
	end
end
function UI.jumpscare(scene, source, sons, f, secouer)
	local vue = cadre(scene, { Classe = "ViewportFrame", Size = UDim2.fromScale(1.2, 1.2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Color3.new(), ZIndex = 5, Ambient = Color3.new(), LightColor = Color3.new(), LightDirection = Vector3.new(0.25, 1, 0.7) })
	local monde = Instance.new("WorldModel")
	monde.Parent = vue
	local double = source:Clone()
	for _, p in double:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.LocalTransparencyModifier = true, 0
			p.Transparency = p:GetAttribute("Avant") or p.Transparency
		end
	end
	UI.redresser(double)
	if not double:GetAttribute("Sculpte") then
		UI.gueule(double)
	end
	local visages = {} -- sculpté : la même tête, la gueule de plus en plus ouverte (UI.visage)
	for _, p in double:FindFirstChild("Details") and double.Details:GetChildren() or {} do
		local quoi = p:GetAttribute("Membre")
		if quoi == "Head" or quoi == "Quart" or quoi == "Mi" or quoi == "Trois" or quoi == "Cri" then
			visages[quoi] = p
		end
	end
	local mors, charniere, place0 = nil, nil, nil -- la mâchoire articulée du cerf, à la place des trois visages
	for _, p in double:FindFirstChild("Details") and double.Details:GetChildren() or {} do
		local w = p:FindFirstChild("Charniere")
		if w then
			mors, charniere, place0 = p, double.Head.CFrame * w.C0, p.CFrame
		end
	end
	local portes, leve = {}, 0 -- ce que porte la tête, yeux et cornes compris : tout se lève ensemble quand il mord
	for _, w in visages.Head and double:GetDescendants() or {} do
		if (w:IsA("WeldConstraint") or w:IsA("Weld")) and w.Part0 == double.Head and w.Part1 then
			portes[w.Part1] = w.Part1.CFrame
			w.Enabled = false
		end
	end
	UI.visage(visages, 0)
	double.Parent = monde
	local tete, qui = double.Head, double:GetAttribute("Chasseur")
	local taille = tete.Size.Y
	local haut = double:GetAttribute("Visage") or taille * 0.5 -- la Créature a la tête bien plus haut
	local plans = double:GetAttribute("Sculpte") and UI.PLANS[qui or "cerf"]
	local cam = Instance.new("Camera")
	cam.FieldOfView = 62
	cam.Parent = vue
	vue.CurrentCamera = cam
	-- Dans le noir, il ne reste que ses yeux : de face, tout près… puis plus rien. C'est ce vide qui fait peur.
	-- Une fois sur trois, il n'y a qu'un seul regard : on ne peut pas s'y habituer.
	local face = tete.Position + Vector3.yAxis * haut
	local yeux, paire = {}, {}
	for _, p in double:GetDescendants() do
		if p.Name == "Eyes" then
			yeux[p] = p.Size
			table.insert(paire, p.Position)
		end
	end
	local pente = 0 -- certains penchent la tête : on vise entre leurs deux yeux, puis on descend le long du visage
	if plans and #paire == 2 then
		local a, b = paire[1], paire[2]
		face = (a + b) / 2
		pente = math.abs(a.X - b.X) > 0.05 and -(a.Y - b.Y) / (a.X - b.X) or 0
	end
	local droit, axe = face, CFrame.new(tete.Position - Vector3.yAxis * taille * 0.5)
	local tourne = CFrame.identity
	local function poser(p) -- la tête, tout ce qu'elle porte compris, levée ou baissée. Jamais tournée : il te regarde
		leve = p
		tourne = axe * CFrame.Angles(math.rad(p), 0, 0) * axe:Inverse()
		face = tourne * droit
		for piece, place in portes do
			piece.CFrame = tourne * place
		end
	end
	local function mordre(n) -- la mâchoire articulée, ouverte de `n` degrés
		if mors then
			mors.CFrame = tourne * charniere * CFrame.Angles(math.rad(-n), 0, 0) * charniere:ToObjectSpace(place0)
		end
	end
	local function jouer(scenette) -- la petite scène d'avant le cri
		local e = { v = 0, l = 4, y = -0.5, h = 0, f = 36, p = 0, yeux = 1, mache = 0, tremble = 0 }
		local borgne, brins, instant = false, {}, 0
		vue.Ambient, vue.LightColor = Color3.fromRGB(124, 102, 98), Color3.fromRGB(222, 190, 172)
		for _, pas in scenette do
			local de = table.clone(e)
			for cle in e do
				e[cle] = pas[cle] or e[cle]
			end
			if pas.borgne ~= nil then
				borgne = pas.borgne
			end
			if pas.son then
				local bruit = UI.son(pas.son[1], pas.son[2], pas.son[3], pas.son[4])
				task.delay(pas.d + 1.2, bruit.Destroy, bruit)
			end
			for k = 1, pas.herbe and 7 or 0 do -- de travers entre les dents
				local brin, lieu = Instance.new("Part"), droit + Vector3.new((k - 4) * 0.05, -0.92 - k % 2 * 0.05, -0.42 - k % 3 * 0.1)
				brin.Name, brin.Size, brin.Color, brin.Anchored = "Herbe", Vector3.new(0.035, 0.035, 0.7 + k % 3 * 0.16), Color3.fromRGB(74 + k * 7, 112 - k * 3, 42), true
				brin.CFrame = CFrame.new(lieu) * CFrame.Angles(math.rad(-24 + k * 9), math.rad(90 + (k - 4) * 15), 0)
				portes[brin], brins[brin], brin.Parent = brin.CFrame, true, double
			end
			vue.Visible = not pas.noir
			local t0 = os.clock()
			repeat
				local t = os.clock() - t0
				local u = (pas.coupe or pas.d <= 0) and 1 or math.clamp(t / pas.d, 0, 1)
				u = u * u * (3 - 2 * u)
				local function v(cle)
					return de[cle] + (e[cle] - de[cle]) * u
				end
				instant += 0.016
				poser(v("p") + v("tremble") * math.sin(instant * 26) * 2.4)
				UI.visage(visages, v("v"))
				mordre(2 + v("v") * 38 + v("mache") * (5 + 5 * math.sin(instant * 13)))
				for p, ouvert in yeux do
					local o = borgne and p.Position.X > droit.X and 0 or v("yeux")
					p.Size = ouvert * Vector3.new(1, math.max(o, 0.02), 1)
					p.Transparency = o < 0.05 and 1 or 0
				end
				local vise = droit + Vector3.new(pente, 1, 0) * v("y")
				vue.LightDirection = Vector3.new(0.25, 1, 0.7) -- d'en dessous, comme une lampe tenue sous le menton
				cam.FieldOfView = v("f")
				cam.CFrame = CFrame.lookAt(vise + Vector3.new(0, v("h"), -v("l")), vise) * CFrame.Angles(0, 0, math.atan(pente))
				task.wait()
			until os.clock() - t0 >= pas.d
			if UI.temoin then
				UI.temoin(double, cam, vue.Visible)
			end
		end
		vue.Visible, vue.LightDirection = false, Vector3.new(0.25, 1, 0.7)
		for p, ouvert in yeux do
			p.Size, p.Transparency = ouvert, 0
		end
		for brin in brins do
			portes[brin] = nil
			brin:Destroy()
		end
		UI.visage(visages, 0)
		poser(0)
		mordre(2)
	end
	local function regard(distance, duree)
		cam.CFrame = CFrame.lookAt(face - Vector3.zAxis * taille * distance, face) * CFrame.Angles(0, 0, math.atan(pente))
		vue.Visible = true
		for p, ouvert in yeux do
			p.Size = Vector3.new(ouvert.X, 0.02, ouvert.Z)
			UI.animer(p, 0.16, { Size = ouvert }, Enum.EasingStyle.Quint)
		end
		task.wait(duree)
		vue.Visible = false
	end
	-- Jamais le même temps avant le cri : d'un coup, après un regard tout près, ou après un silence trop long. On ne peut pas s'y préparer.
	local sort, scenette = math.random(), plans and UI.scenette(qui or "cerf")
	if scenette then
		jouer(scenette)
	elseif sort < 0.4 then
		task.wait(0.15)
	else
		local aspire = UI.son(f.attente[1], f.attente[2], f.attente[3], f.attente[4])
		if sort < 0.75 then
			regard(plans and 2.6 or 5, 0.3)
			aspire:Destroy() -- coupé net
			task.wait(0.22)
		else
			task.wait(0.3)
			aspire:Destroy()
			task.wait(0.5)
		end
	end
	-- Il est là, plein cadre dès la première image. Il te regarde une demi-seconde. Puis l'image saute, et il mord.
	vue.Ambient, vue.LightColor, vue.Visible = qui == "creature" and rgb(124, 78, 72) or rgb(196, 138, 126), rgb(255, 230, 208), true
	for _, q in f.cri[qui or "cerf"] do -- un rugissement rauque, un cri aigu, un coup grave
		UI.son(q[1], q[2], q[3], q[4])
	end
	UI.son(sons.os, 0.9)
	secouer()
	local doux = not UI.secousses
	local t0, t, mordu = os.clock(), 0, false
	while t < 1.12 do
		t = os.clock() - t0
		local a = math.min(t / (doux and 0.3 or 0.05), 1)
		local mord = math.clamp((t - 0.62) / 0.4, 0, 1)
		if t > 0.56 and not mordu then
			mordu = true
			UI.son(f.morsure[1], f.morsure[2], f.morsure[3], f.morsure[4])
			secouer()
		end
		vue.Visible = doux or t < 0.56 or t > 0.62 -- l'image saute, une seule fois : pas de clignotement, dangereux pour les épileptiques
		local force = doux and 0 or mordu and 5 * (1 - mord * 0.5) or 4.5 * math.max(1 - t * 2.2, 0.18) -- le choc, puis un tremblement : il te fixe
		local tordu = math.deg(math.atan(pente)) -- bien en face, du premier instant au dernier
		local cible, oeil
		local champ = 78 + (doux and 4 or 22) * (mordu and mord or 1 - a)
		if plans then -- les six temps de la planche : il est loin, il approche, son visage se défait, la mâchoire s'ouvre, il est sur toi
			local k = 1
			while plans[k + 1] and t >= plans[k + 1][1] do
				k += 1
			end
			local p, q = plans[k], plans[k + 1] or plans[k]
			local r = q == p and 0 or math.clamp((t - p[1]) / (q[1] - p[1]), 0, 1)
			r = r * r * (3 - 2 * r)
			local function entre(n)
				return p[n] + (q[n] - p[n]) * r
			end
			UI.visage(visages, OUVERTS[p[2]] + (OUVERTS[q[2]] - OUVERTS[p[2]]) * r)
			if entre(9) ~= leve then
				poser(entre(9))
			end
			if mors then
				local OUVRE = { Head = 2, Mi = 20, Cri = 40 }
				local n = OUVRE[p[2]] + (OUVRE[q[2]] - OUVRE[p[2]]) * r + (doux and 0 or math.sin(t * 60) * (mordu and 1.6 or 0.7))
				if mordu and t > 0.98 then -- il referme : c'est ça, la morsure
					n = 40 * (1 - math.clamp((t - 0.98) / 0.1, 0, 1)) + 3
				end
				mordre(n)
			end
			cible = face + Vector3.new(pente, 1, 0) * entre(4)
			oeil = cible + Vector3.new(0, entre(5), -entre(3))
			champ = entre(6)
		else
			cible = face - Vector3.yAxis * taille * (0.3 * a + 0.16 * mord) -- des yeux vers la gueule : à la fin, il t'avale
			oeil = cible + Vector3.new(0, taille * 0.28 * a * (1 - mord), -taille * (3.4 - 1.55 * a - 0.55 * mord))
		end
		cam.FieldOfView = champ
		cam.CFrame = CFrame.lookAt(oeil, cible)
			* CFrame.Angles(math.rad((math.random() - 0.5) * force), math.rad((math.random() - 0.5) * force), math.rad(tordu + (math.random() - 0.5) * force))
		if UI.temoin then
			UI.temoin(double, cam, vue.Visible, t)
		end
		task.wait()
	end
	-- Noir. Ensuite, son ombre dans le rouge : il ne reste que ses yeux.
	UI.visage(visages, 0)
	vue.Visible, vue.BackgroundTransparency, vue.ImageColor3 = false, 1, C.BLANC
	vue.Ambient, vue.LightColor, vue.Position = Color3.new(), Color3.new(), UDim2.fromScale(0.26, 0.56)
	local vise = Vector3.new(plans and droit.X or tete.Position.X, tete.Position.Y, tete.Position.Z) + Vector3.yAxis * (haut - taille * 1.4)
	cam.FieldOfView, cam.CFrame = 62, CFrame.lookAt(vise - Vector3.zAxis * taille * 6.4, vise)
	return vue
end
local function A(x, y, z) -- des angles en degrés, comme dans Client
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end
-- Les tics des chasseurs. Tirés de l'heure, donc jamais réguliers : on ne sait ni quand, ni de quel côté. La tête se casse d'un coup, reste là, puis revient lentement.
local function alea(n)
	return math.sin(n * 12.9898 + 4.137) * 43758.5453 % 1
end
function UI.tic(c, t)
	c.fixe = c.fixe or 0
	local vise = c.menace and 1 or 0 -- `fixe` : 0, il attend ; 1, il a vu quelqu'un
	c.fixe += math.clamp(vise - c.fixe, -0.012, c.genre == "creature" and 0.2 or 0.05)
	local i = math.floor(t / 2.9)
	local h, x = alea(i), t % 2.9 - alea(i + 0.5) * 1.6
	if h < 0.45 or x < 0 then
		return 0
	end
	return math.min(x / 0.06, 1) * (1 - math.clamp((x - 0.35 - h * 0.3) / 0.6, 0, 1)) * (alea(i + 0.25) < 0.5 and -1 or 1) * (10 + h * 14) * (1 - c.fixe)
end
-- Le frisson : des vagues de tremblement, jamais un vibreur régulier. Rend -1 à 1, à la mesure de `peur` (0 à 1).
function UI.frisson(t, peur)
	if peur <= 0 then
		return 0
	end
	local vague = math.clamp(math.noise(t * 0.9, 3.7) * 2.4 + 0.45, 0.15, 1) -- il passe, il revient
	return math.clamp(math.noise(t * 19, 11.3) * 2, -1, 1) * vague * math.min(peur * 1.3, 1)
end
-- Un raton près du chasseur se crispe : la tête rentre, les épaules montent, le dos se ferme, tout tremble. En courant, seuls les frissons restent : il doit pouvoir filer.
function UI.crisper(p, peur, course, t)
	local serre, a, b = peur * (1 - course * 0.8), UI.frisson(t, peur), UI.frisson(t + 31, peur)
	local rad = math.rad
	p.Root = CFrame.new(a * 0.035, 0, b * 0.02) * p.Root
	p.Waist = p.Waist * CFrame.Angles(rad(-13 * serre), rad(a * 2.5), rad(b * 2))
	p.Neck = CFrame.new(0, -0.16 * serre, 0) * p.Neck * CFrame.Angles(rad(7 * serre + b * 2), rad(a * 4), rad(a * 3))
	for nom, sens in { Left = 1, Right = -1 } do -- les coudes au corps, les poings sous le menton
		local cle = nom .. "Shoulder"
		p[cle] = CFrame.new(0, 0.12 * serre, 0) * p[cle] * CFrame.Angles(rad(b * sens * 3 - 16 * serre), rad(-46 * sens * serre), rad(-11 * sens * serre))
	end
end
-- Les expressions des ratons sculptés. `oeil`, `pupille` : grossissement ; `haut` : les yeux montent par-dessus l'arcade ; `montre` : les morceaux à allumer (outils/sculpture/ratons.py, humeurs).
UI.HUMEURS = {
	calme = { oeil = 1, pupille = 1, haut = 0, montre = {} },
	surprise = { oeil = 1.24, pupille = 0.72, haut = 0.09, montre = { Rond = true, Haut = true } },
	peur = { oeil = 1.23, pupille = 0.74, haut = 0.085, montre = { Peur = true, Inquiet = true } },
	frayeur = { oeil = 1.36, pupille = 0.46, haut = 0.1, montre = { Cri = true, Inquiet = true }, tremble = true },
	content = { oeil = 0, pupille = 1, haut = 0, montre = { Rire = true, Joie = true } },
	souffle = { oeil = 1, pupille = 0.9, haut = 0.03, montre = { Souffle = true, Paupiere = true } },
}
-- L'humeur du moment, d'après ce que le raton vit : rien ne passe par le réseau, chacun la lit sur ce qu'il voit déjà.
local function humeurDe(c, t, dt)
	local j = c.joueur
	local statut = j and j:GetAttribute("Statut")
	c.fatigue = math.clamp((c.fatigue or 0) + ((c.v or 0) > 17 and dt / 4 or -dt / 5), 0, 1.15)
	c.halete = c.fatigue > 0.95 or c.halete and c.fatigue > 0.35
	local menace = c.menace ~= nil
	if menace and not c.voyait then
		c.sursaut = t + 0.6 -- il vient de le voir : la surprise d'abord, la frayeur ensuite
	end
	c.voyait = menace
	local sac = j and j:GetAttribute("Sac") or ""
	if sac ~= c.sacVu then
		if c.sacVu and statut == "actif" then
			c.ravi = t + (sac == "" and 2.6 or 1.1) -- il a livré, ou il vient d'empocher
		end
		c.sacVu = sac
	end
	if statut and statut ~= "actif" then
		return "peur" -- à terre ou en cage
	elseif t < (c.sursaut or 0) then
		return "surprise"
	elseif c.peur and c.peur > 0.55 and menace then
		return "frayeur"
	elseif c.peur and c.peur > 0.2 then
		return "peur"
	elseif (j or c.corps) and (j or c.corps):GetAttribute("Danse") or c.mime or c.emote and c.emote.IsPlaying or t < (c.ravi or 0) then
		return "content"
	end
	return c.halete and "souffle" or "calme"
end
local function montrer(f, h)
	for _, p in f.humeurs do
		local voile = h.montre[p:GetAttribute("Humeur")] and 0 or 1
		if p.Transparency ~= voile then
			p.Transparency = voile
		end
	end
	if f.levres then
		f.levres.LocalTransparencyModifier = next(h.montre) and 1 or 0
	end
end
function UI.neutre(f)
	if f.humeur and f.humeur ~= "calme" then
		f.humeur, f.o, f.cran = "calme", nil, nil
		montrer(f, UI.HUMEURS.calme)
	end
end
-- `f` : les pièces du visage ; `etat` : l'ouverture des paupières dans un clin d'œil. `force` impose une humeur (vignettes, essais).
function UI.humeur(f, c, t, dt, etat, force)
	if not f.humeurs then
		f.humeurs = {}
		for _, p in f.details and f.details:GetChildren() or {} do
			if p.Name == "Humeur" then
				table.insert(f.humeurs, p)
			elseif p.Name == "Museau" then
				f.levres = p
			elseif p.Name == "Truffe" then
				f.temoin = p -- caché par le serveur : le visage se cache avec
			end
		end
	end
	local nom = force or f.temoin and f.temoin.Transparency >= 1 and "calme" or humeurDe(c, t, dt)
	if #f.humeurs == 0 and (nom == "content" or nom == "souffle") then
		nom = "calme" -- les ratons en cubes n'ont ni bouche ni paupières à montrer : seulement leurs yeux
	end
	local h = UI.HUMEURS[nom]
	if nom ~= f.humeur then
		f.humeur = nom
		montrer(f, h)
	end
	local o = f.o or { oeil = 1, pupille = 1, haut = 0 }
	f.o = o
	local k = math.min(dt * 14, 1)
	for quoi, v in o do
		o[quoi] = v + (h[quoi] - v) * k
	end
	local cache = nom == "content" or o.oeil < 0.35
	local cran = math.round(o.oeil * 40) + math.round(o.pupille * 40) * 100 + etat * 0.1 + (cache and 1e6 or 0)
	if cran ~= f.cran then
		f.cran = cran
		for _, q in f.yeux do
			q.p.LocalTransparencyModifier = cache and 1 or 0
			q.p.Size = q.taille * Vector3.new((1 + o.oeil) / 2, math.max(o.oeil * etat, 0.08), 1)
			q.l.C0 = q.c0 + Vector3.new(0, o.haut, -o.haut * 2.1)
		end
		for _, q in f.pupilles do
			q.p.LocalTransparencyModifier = (cache or etat < 0.3) and 1 or 0
			q.p.Size = q.taille * Vector3.new(o.pupille, o.pupille * math.max(etat, 0.5), 1)
		end
	end
	local tic = h.tremble and math.sin(t * 47) * 0.012 or 0
	for _, q in f.pupilles do
		q.l.C0 = q.c0 + Vector3.new(f.regardX + tic, f.regardY * 0.8 + o.haut, -o.haut * 2.2)
	end
end
-- Montre, parmi les visages sculptés, celui dont la gueule est ouverte comme demandé (0 fermée, 1 béante).
function UI.visage(visages, ouvre)
	local choix, ecart = nil, 9
	for nom, o in OUVERTS do
		local e = visages[nom] and math.abs(o - ouvre) or 9
		if e < ecart then
			choix, ecart = nom, e
		end
	end
	for nom in OUVERTS do
		local p, voile = visages[nom], nom == choix and 0 or 1
		if p and p.Transparency ~= voile then
			p.Transparency = voile
		end
	end
end
-- La voix du cerf : il hurle, la gueule au plafond, quand il voit quelqu'un (une fois toutes les 40 s au plus) ; il rit quand un raton tombe. `p` : sa pose, déjà calculée.
local function crier(p, c, t)
	if c.genre ~= "cerf" or not c.pieces.Head or CONFIG.Effets.hurle == 0 then
		return 0
	end
	local v = c.voix or { hurle = -99, rire = -99, a = 0, bas = 0 }
	c.voix = v
	if t > v.a then
		v.a = t + 0.2
		local bas = 0
		for _, j in Players:GetPlayers() do
			bas += j:GetAttribute("Statut") == "aterre" and 1 or 0
		end
		local quoi = bas > v.bas and t > v.rire + 6 and "rire" or c.fixe > 0.3 and t > v.hurle + 40 and t > v.rire + 5 and "hurle"
		v.bas = bas
		if quoi then
			v[quoi] = t
			local s = Instance.new("Sound")
			s.Name, s.SoundId, s.SoundGroup, s.Volume, s.PlaybackSpeed = "Voix", "rbxassetid://" .. CONFIG.Effets[quoi], UI.effets, quoi == "hurle" and 1.5 or 1.2, 0.94 + math.random() * 0.1
			s.RollOffMode, s.RollOffMinDistance, s.RollOffMaxDistance, s.Parent = Enum.RollOffMode.InverseTapered, 14, quoi == "hurle" and 230 or 110, c.pieces.Head
			s:Play()
			Debris:AddItem(s, 8)
		end
	end
	local h, r = t - v.hurle, t - v.rire
	if h < 3.4 and p.Neck and p.Waist then -- le buste se cambre, la tête bascule, tout vibre
		local k = math.min(h / 0.5, 1) * math.clamp((3.4 - h) / 0.8, 0, 1)
		p.Waist, p.Neck = p.Waist * CFrame.Angles(math.rad(17 * k), 0, 0), p.Neck * CFrame.Angles(math.rad(30 * k + math.sin(t * 47) * 1.2 * k), 0, math.rad(math.sin(t * 3) * 6 * k))
		return 40 * k
	elseif r < 2.8 and p.Neck and p.Waist then -- les épaules sautent à chaque secousse
		local k, saut = math.clamp((2.8 - r) / 0.8, 0, 1), math.abs(math.sin(r * 11.5 - r * r * 0.9))
		p.Waist, p.Neck = p.Waist * CFrame.new(0, 0.07 * saut * k, 0) * CFrame.Angles(math.rad(-6 * saut * k), 0, 0), p.Neck * CFrame.Angles(math.rad((10 - 12 * saut) * k), 0, math.rad(15 * k))
		return (8 + 24 * saut) * k
	end
	return 0
end
-- Ce qui les rend vivants, par-dessus leur démarche : la cage qui se gonfle, le visage de la Créature, les grelots du Bouffon.
function UI.vivant(p, c, t, pas)
	local tete = c.articulations.Neck and c.articulations.Neck.Attachment1
	local corps = tete and tete.Parent and tete.Parent.Parent
	local details = corps and corps:FindFirstChild("Details")
	if not details or c.joueur and c.joueur:GetAttribute("Embuscade") then
		if c.ferraille and c.ferraille.IsPlaying then
			c.ferraille:Stop() -- ses grelots se taisent d'un coup
		end
		return -- en Embuscade, rien ne bouge
	end
	if not c.pieces then
		c.pieces = {}
		for _, q in details:GetChildren() do
			local membre = q:GetAttribute("Membre")
			if membre then
				c.pieces[membre] = q
			end
		end
		c.taille = c.pieces.UpperTorso and c.pieces.UpperTorso.Size
	end
	if c.taille and t > (c.gonfleA or 0) then -- douze fois par seconde : assez pour l'œil
		c.gonfleA = t + 0.08
		local g = (c.souffle or 0) * (c.genre == "creature" and 0.045 or 0.028) * (1 + c.fixe)
		c.pieces.UpperTorso.Size = c.taille * Vector3.new(1 + g, 1, 1 + g * 1.6)
		local crin = c.pieces.Criniere
		if crin then -- son poil se hérisse quand il a vu quelqu'un, et retombe
			c.crin, c.herisse = c.crin or crin.Size, (c.herisse or 0) + (math.clamp(c.fixe * 1.4, 0, 1) - (c.herisse or 0)) * 0.12
			crin.Size = c.crin * Vector3.new(1 + g + c.herisse * 0.13, 1 + c.herisse * 0.05, 1 + g * 1.6 + c.herisse * 0.16)
		end
	end
	local ouvert = crier(p, c, t)
	local crie, depuis = c.fixe > 0.3 or t - (c.coup or -9) < 1.3 or (c.v or 0) > 19, t - (c.coup or -9)
	local m = c.pieces.Machoire
	local tic = math.abs(c.casse or 0) > 8 or c.fixe > 0.3
	if tic and not c.claquait and c.sabots and CONFIG.Effets.machoire > 0 and t > (c.claqueA or 0) and c.pieces.Head then -- ses dents claquent : au tic, et quand il t'aperçoit
		c.claqueA = t + 5
		if not c.dents then
			c.dents = Instance.new("Sound")
			c.dents.Name, c.dents.SoundId, c.dents.SoundGroup, c.dents.Volume, c.dents.RollOffMinDistance, c.dents.RollOffMaxDistance, c.dents.Parent = "Dents", "rbxassetid://" .. CONFIG.Effets.machoire, UI.effets, 0.6, 7, 80, c.pieces.Head
		end
		c.dents.PlaybackSpeed = 0.9 + math.random() * 0.2
		c.dents:Play()
	end
	c.claquait = tic
	if m then -- sa mâchoire vit seule : elle respire, claque pendant un tic, halète en course, s'ouvre en grand quand il frappe
		c.charniere = c.charniere or m:FindFirstChild("Charniere")
		if c.charniere then
			c.repos = c.repos or c.charniere.C0
			local but = depuis < 1.1 and 36 or crie and 20 + math.sin(t * 8.5) * 5 or math.abs(c.casse or 0) > 8 and math.abs(math.sin(t * 34)) * 8 or 1.6 + ((c.souffle or 0) + 1) * 1.7
			but = ouvert > 1 and ouvert or but
			c.ouvre = c.ouvre or 0
			c.ouvre += (but - c.ouvre) * math.clamp((t - (c.ouvreA or t)) * (but > c.ouvre and 16 or 9), 0, 1)
			c.ouvreA = t
			c.charniere.C0 = c.repos * CFrame.Angles(math.rad(-c.ouvre), 0, 0)
		end
	end
	if c.pieces.PaupiereD or c.pieces.OreilleD then -- le reste du visage : il cligne, plisse les yeux quand il te fixe, couche les oreilles quand il attaque
		if not c.pivots then
			c.pivots = {}
			for _, nom in { "PaupiereD", "PaupiereG", "OreilleD", "OreilleG" } do
				local w = c.pieces[nom] and c.pieces[nom]:FindFirstChild("Pivot")
				c.pivots[nom] = w and { w, w.C0 }
			end
		end
		local i, x = math.floor(t / 4.3), t % 4.3 - 0.4
		local quand = alea(i + 0.7) * 3 -- jamais au même rythme ; jamais pendant qu'il mord
		local clin = depuis > 1.1 and math.clamp(1 - math.abs(x - quand) / 0.09, 0, 1) or 0
		local ferme = math.max(clin * 72, c.fixe * 16)
		c.couche = (c.couche or 0) + ((crie and 1 or c.fixe * 0.35) - (c.couche or 0)) * 0.18
		for nom, q in c.pivots do
			local cote = nom:sub(-1) == "D" and 1 or -1
			if nom:sub(1, 3) == "Pau" then
				q[1].C0 = q[2] * CFrame.Angles(math.rad(ferme), 0, 0)
			else
				local secoue = alea(i + cote * 0.3) < 0.4 and math.clamp(1 - math.abs(x - 1.5) / 0.35, 0, 1) * math.sin(t * 38) * 9 or 0 -- une oreille chasse une mouche
				q[1].C0 = q[2] * CFrame.Angles(0, math.rad(-cote * (c.couche * 48 + secoue)), math.rad(-cote * c.couche * 14))
			end
		end
	end
	if c.pieces.Cri and c.pieces.Head then -- la gueule ne bouge presque pas tant qu'elle attend ; puis elle se décroche, visage après visage, en un quart de seconde
		local dt = t - (c.gueuleA or t)
		c.gueuleA = t
		local but = crie and (depuis < 1.1 and 1 or 0.93 + math.sin(t * 13) * 0.07) or math.abs(c.casse or 0) > 8 and 0.25 or 0
		c.gueule = c.gueule or 0
		c.gueule += math.clamp(but - c.gueule, -dt * 2.4, dt * 4.5)
		UI.visage(c.pieces, c.gueule)
	end
	if c.genre == "bouffon" and pas < 0.1 and math.abs(c.casse or 0) > 9 and t > (c.tinteA or 0) and c.ferraille then
		c.tinteA = t + 3 -- immobile, un grelot tinte, à peine
		c.ferraille.PlaybackSpeed = 1.1 + math.random() * 0.2
		c.ferraille:Play()
	end
end
-- Le coup d'un chasseur : il s'arme (on a le temps de le voir), retient, puis tout part d'un bloc, hanches d'abord, et le corps suit l'arme. `e` : quand le coup touche.
function UI.coup(t, genre, e)
	local arme = math.clamp(t / (e * 0.62), 0, 1)
	arme = 1 - (1 - arme) ^ 3
	local f = math.clamp((t - e * 0.70) / (e * 0.38), 0, 1) -- la frappe : elle accélère jusqu'à l'impact
	f = f * f
	local suite = math.clamp((t - e * 1.08) / 0.2, 0, 1)
	local a = arme * (1 - f) -- 1 : armé ; f : frappé
	local tremble = a > 0.9 and math.sin(t * 90) * 1.2 or 0
	if genre == "creature" then -- les deux bras s'ouvrent, le dos se creuse, puis elle se jette et referme
		return {
			Waist = A(10 * a - (34 + suite * 6) * f, -18 * a + 16 * f, tremble), Neck = A(-14 * a + 34 * f, 12 * a - 8 * f),
			LeftShoulder = A(62 * a + (104 - suite * 26) * f, 0, -36 * a + 10 * f), LeftElbow = A(78 * a + (18 + suite * 22) * f),
			RightShoulder = A(96 * a + (112 - suite * 30) * f, 0, 32 * a - 10 * f), RightElbow = A(92 * a + (12 + suite * 26) * f),
			LeftWrist = A(34 * a - 22 * f), RightWrist = A(38 * a - 26 * f),
		}
	elseif genre == "bouffon" then -- la marotte part de l'épaule et fauche en travers, comme une pirouette
		return {
			Waist = A(4 * a - 16 * f, -38 * a + (34 + suite * 10) * f, tremble), Neck = A(0, 30 * a - 22 * f),
			RightShoulder = A(118 * a + (72 - suite * 24) * f, 0, 46 * a - (26 + suite * 14) * f), RightElbow = A(82 * a + 12 * f), RightWrist = A(20 * a - 40 * f, -20, 0),
			LeftShoulder = A(48 * a - 22 * f, 0, -24), LeftElbow = A(50 * a + 20 * f),
		}
	end
	return { -- le cerf : la hache par-dessus la tête, le buste en arrière, puis elle tombe
		Waist = A(18 * a - (44 + suite * 6) * f, -26 * a + 18 * f, tremble), Neck = A(-10 * a + 30 * f, 18 * a - 10 * f),
		RightShoulder = A(164 * a + (70 - suite * 34) * f, 0, 14 * a - 10 * f), RightElbow = A(74 * a + 10 * f), RightWrist = A(-20 * a - 34 * f, -10, 0),
		LeftShoulder = A(74 * a - 30 * f, 0, -14 * a - 12 * f), LeftElbow = A(42 * a + 24 * f),
	}
end
-- Une fois par partie au plus, un éclair dessine une ombre sur une vitre : le chasseur, dehors, qui regarde. Il n'y est pas : elle ne renseigne sur rien.
local OMBRES = { -- { largeur, hauteur, x, y, penché }, en studs, depuis le bas de la vitre
	cerf = { { 2.3, 2, 0, 0.6 }, { 0.8, 1, 0, 2 }, { 0.9, 0.9, 0, 2.7 }, { 0.16, 1.3, 0.7, 3.6, -48 }, { 0.14, 1, 1.2, 4.2, -8 }, { 0.12, 0.6, 0.8, 4.1, 14 }, { 0.16, 1.1, -0.7, 3.5, 56 }, { 0.14, 0.7, -1.1, 4, -16 }, { 0.5, 0.2, 0.65, 2.9, 10 }, { 0.5, 0.2, -0.65, 2.9, -10 } },
	bouffon = { { 1.1, 1.8, 0, 0.6 }, { 0.8, 0.8, 0.75, 1.6, 14 }, { 0.8, 0.8, -0.75, 1.6, -14 }, { 1.7, 0.3, 0, 2.3 }, { 0.75, 1, 0.1, 2.9, 14 }, { 0.3, 0.9, 0.55, 3.5, -46 }, { 0.3, 0.9, -0.45, 3.6, 40 }, { 0.2, 0.2, 0.95, 3.1 }, { 0.2, 0.2, -0.85, 3.2 } },
	creature = { { 1.3, 1.8, 0, 0.7 }, { 0.36, 0.7, 0, 1.9 }, { 0.72, 1.3, 0.06, 2.7, 9 }, { 0.2, 3, 1, 1.4, 16 }, { 0.2, 2.6, -1, 1.1, -10 }, { 0.09, 0.8, 1.55, 3.1, 24 }, { 0.09, 0.8, 1.35, 3.2, 6 }, { 0.09, 0.7, 1.7, 2.9, 44 } },
}
function UI.apparaitre(carreaux, reglages, camera)
	local partie = workspace:FindFirstChild("Maison")
	if not (partie and carreaux and UI.secousses) or partie:GetAttribute("Apparue") or math.random() < 0.35 then
		return -- « Doux » : jamais
	end
	local qui = reglages and (reglages.nom == "Le Bouffon" and "bouffon" or reglages.nom == "La Créature" and "creature") or "cerf"
	local oeil = camera.CFrame.Position
	for _, k in carreaux do
		local d = k.haut - oeil
		if d.Magnitude > 7 and d.Magnitude < 30 and math.abs(d.Y) < 5 and d.Unit:Dot(camera.CFrame.LookVector) > 0.72 and k.vitre.Size.Y > 3 then
			local filtre = RaycastParams.new()
			filtre.FilterDescendantsInstances, filtre.RespectCanCollide = { game:GetService("Players").LocalPlayer.Character }, true
			local mur = workspace:Raycast(oeil, d * 0.96, filtre)
			if not mur then
				partie:SetAttribute("Apparue", true)
				local n = (k.haut - k.vitre.Position).Unit
				local base = CFrame.lookAlong(k.vitre.Position - Vector3.yAxis * k.vitre.Size.Y / 2 + n * 0.18, n)
				local large = math.max(k.vitre.Size.X, k.vitre.Size.Z)
				local echelle = math.min(k.vitre.Size.Y / 4.8, large / 3)
				local ombre = Instance.new("Folder")
				ombre.Name, ombre.Parent = "Apparition", workspace
				for _, q in OMBRES[qui] do
					local s = Instance.new("Part")
					s.Anchored, s.CanCollide, s.CanQuery, s.CanTouch, s.CastShadow = true, false, false, false, false
					s.Color, s.Material = Color3.new(), Enum.Material.SmoothPlastic
					s.Size = Vector3.new(q[1] * echelle, q[2] * echelle, 0.05)
					s.CFrame = base * CFrame.new(q[3] * echelle, q[4] * echelle, 0) * CFrame.Angles(0, 0, math.rad(q[5] or 0))
					s.Parent = ombre
				end
				Debris:AddItem(ombre, 0.75) -- le temps de l'éclair ; au suivant, il n'y a plus personne
				return ombre
			end
		end
	end
end
function UI.saut(p, c, t) -- en l'air : il monte ramassé, les bras lancés, puis retombe les pattes tendues vers le sol
	local m = math.clamp((c.vy or 0) / 30, -1, 1)
	local haut, bas = math.max(m, 0), math.max(-m, 0)
	local bat = math.sin(t * 15) * 9 * bas
	local q = {
		Root = CFrame.identity, Waist = A(-12 - haut * 10 + bas * 6), Neck = A(12 + haut * 6 - bas * 10),
		LeftHip = A(34 + haut * 28 - bas * 8), LeftKnee = A(-58 - haut * 26 + bas * 24), LeftAnkle = A(-12 + bas * 18),
		RightHip = A(14 + haut * 18 + bas * 4), RightKnee = A(-52 - haut * 22 + bas * 28), RightAnkle = A(-22 + bas * 24),
		LeftShoulder = A(48 + haut * 46 - bas * 10 + bat, 0, -16 - bas * 58), LeftElbow = A(46 - haut * 18 - bas * 22),
	}
	if not c.cerf then -- le chasseur, lui, garde sa hache en main
		q.RightShoulder, q.RightElbow = A(48 + haut * 46 - bas * 10 - bat, 0, 16 + bas * 58), A(46 - haut * 18 - bas * 22)
	end
	for nom, angle in q do
		p[nom] = (p[nom] or CFrame.identity):Lerp(angle, c.air)
	end
end

-- Le corps et le sol. `c.air` : en l'air, vraiment (un escalier descendu vite ne compte pas) ; `c.recu` : il vient de retomber ;
-- `c.leve` : de combien le remonter. À la réception, Roblox écrase le personnage un instant : sans ça, ses pattes passaient sous le plancher.
local filtreSol = RaycastParams.new()
filtreSol.RespectCanCollide = true
function UI.voler(corps, c, vy, dt)
	filtreSol.FilterDescendantsInstances = { corps, c.racine.Parent }
	local base, repos = corps:FindFirstChild("HumanoidRootPart"), corps:GetAttribute("Bas")
	local sol = workspace:Raycast(c.racine.Position, Vector3.new(0, -(c.cerf and 6.4 or 4.4), 0), filtreSol)
	local vole = sol == nil and (math.abs(vy) > 7 or c.vole == true)
	if c.vole and not vole then
		c.recu = 1
	end
	local dessous = sol and sol.Position and base and repos and sol.Position.Y - (base.Position.Y - repos) or 0
	if dessous < 0.03 or dessous > 2 then -- au-delà, ce n'est pas le sol : un meuble traversé, une cachette
		dessous = 0
	end
	c.leve = math.max(dessous, (c.leve or 0) - dt * 6)
	c.vole, c.vy = vole, (c.vy or 0) + (vy - (c.vy or 0)) * math.min(dt * 14, 1)
	c.air = math.clamp((c.air or 0) + (vole and dt * 9 or -dt * 11), 0, 1)
	c.recu = math.max((c.recu or 0) - dt * 4.5, 0)
end

---------------------------------------------------------------- Coups reçus

-- Touché, on roule dans sa tête à soi : le corps mou (`mou`), lui, part plus loin, et on se voyait d'en haut se prendre le coup.
function UI.tituber(mou)
	for _, p in mou and mou:GetDescendants() or {} do
		if p:IsA("BasePart") then
			p.LocalTransparencyModifier = 1
		end
	end
	if not (mou and UI.secousses) then
		return
	end
	local RunService, t0, cote = game:GetService("RunService"), os.clock(), math.random() < 0.5 and -1 or 1
	RunService:BindToRenderStep("Tituber", Enum.RenderPriority.Camera.Value + 3, function() -- du roulis seulement : la visée ne bouge pas
		local t = os.clock() - t0
		local camera = workspace.CurrentCamera
		if t > 0.8 or camera.CameraType ~= Enum.CameraType.Custom then
			RunService:UnbindFromRenderStep("Tituber")
			return
		end
		camera.CFrame *= CFrame.Angles(0, 0, cote * math.rad(32) * math.sin(math.sqrt(t / 0.8) * math.pi))
	end)
end
-- À terre : la caméra sort du corps et suit le raton là où il a roulé. On peut tourner autour, et voir venir les copains ou le chasseur.
function UI.suivre(joueur, mou)
	local camera, buste = workspace.CurrentCamera, mou and mou:WaitForChild("UpperTorso", 2)
	if not buste or camera.CameraType ~= Enum.CameraType.Custom then
		return
	end
	local loin, debut = joueur.CameraMaxZoomDistance, os.clock()
	UI.dehors = true
	joueur.CameraMode = Enum.CameraMode.Classic
	joueur.CameraMaxZoomDistance, joueur.CameraMinZoomDistance = 9, 7
	camera.CameraSubject = buste
	while buste:IsDescendantOf(workspace) and (os.clock() - debut < 1 or joueur:GetAttribute("Statut") == "aterre") do
		task.wait()
	end
	UI.dehors = nil
	joueur.CameraMinZoomDistance, joueur.CameraMaxZoomDistance = 0.5, loin
	joueur.CameraMode = joueur:GetAttribute("EnPartie") == true and Enum.CameraMode.LockFirstPerson or Enum.CameraMode.Classic
	local humain = joueur.Character and joueur.Character:FindFirstChildOfClass("Humanoid")
	if humain and (camera.CameraSubject == buste or camera.CameraSubject == nil) then
		camera.CameraSubject = humain
	end
end

---------------------------------------------------------------- La fuite : où est la caméra
-- On voit toujours le danger : la course, le bond, le départ sous ses mains, par-dessus son épaule, par les portes ouvertes, sa chute, puis la route. Rend la place et le champ.
-- `caisse` et `route` : la camionnette, avec et sans ses cahots ; `tete` : celle du chasseur, s'il y en a un ; `pied` : le bord de la route, pour la fin.
function UI.cadrer(t, F, chez, caisse, route, tete, pied, crete)
	local v, champ, oeil, vise = Vector3.new, 60, nil, nil
	local houle = UI.secousses and v(math.noise(t * 5, 1) * 0.35, math.noise(t * 6, 7) * 0.3, 0) or Vector3.zero
	if t < 1.4 then -- au ras du sol : ils foncent sur nous, il se redresse derrière
		oeil, vise, champ = chez * v(-4.4 + t * 0.4, 1.3, 8.6), chez * v(0.6, 3.6, 32), 58 - t * 5
	elseif t < F.depart + 0.35 then -- de côté : ils sautent dedans, la maison derrière eux
		oeil, vise = chez * v(-9.5, 2.6, 5.5 + t * 0.5), chez * v(0.4, 3.4, 11)
	elseif t < 4.5 or not tete and t < F.horizon then -- devant l'aile, à reculons : la camionnette, et lui qui gagne du terrain
		oeil, vise, champ = route * v(-10.5, 5, 0.5) + houle, (route * v(1, 4, 5)):Lerp(tete or route * v(0, 4, 16), 0.55), 68
	elseif t < F.lance - 0.1 then -- par-dessus son épaule : ses mains, les portes ouvertes, eux dedans
		oeil, vise, champ = tete + v(3.4, 1.7, 6.8) + houle * 1.5, caisse * v(-0.4, 4.4, 3), 62
	elseif t < F.choc + 0.3 then -- du bord du toit : son crâne, ses mains, le sac qui part (dedans, le haut de la porte lui coupait la tête)
		oeil, vise, champ = caisse * v(2.6, 10.6, 3.4) + houle, tete - v(0, 1.3, 0), 62 - math.clamp((t - F.lance) * 14, 0, 9)
	elseif t < F.horizon + 0.5 then -- le sac sur la tête
		oeil, vise, champ = tete + v(-3.6, -1.6, -8.5) + houle * 0.5, tete + v(0, -1, 0), 50
	else -- la crête, la lune, son poing levé
		local k = (t - F.horizon) / (F.fin - F.horizon)
		oeil, vise = pied + v(4.6 - k, 3 + k, 14 - k * 2), v(0, 10, crete)
	end
	return CFrame.lookAt(oeil, vise), champ
end
-- Au bord de la route, deux yeux s'ouvrent une fois la camionnette passée, clignent, et regardent la caméra.
function UI.guetteur(parent, place)
	local yeux = {}
	for k = 1, 2 do
		local p = Instance.new("Part")
		p.Name, p.Shape, p.Material, p.Color, p.Size = "Guetteur", Enum.PartType.Ball, Enum.Material.Neon, Color3.fromRGB(255, 30, 14), Vector3.one * 0.5
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Transparency = true, false, false, false, false, 1
		p.Position, p.Parent = place + Vector3.new(k * 0.95, 0, 0), parent
		yeux[k] = p
	end
	local vu = false
	return function(t)
		local ouverts = t > 9.9 and not (t > 10.45 and t < 10.55)
		for _, p in yeux do
			p.Transparency = ouverts and 0 or 1
		end
		if ouverts and not vu then
			vu = true
			UI.son(9119559518, 0.7, 0.6)
		end
	end
end

---------------------------------------------------------------- La fête de fin

local function fondu(a, b, t) -- 0 avant `a`, 1 après `b`, en douceur
	local u = math.clamp((t - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end
-- Le point le plus bas des deux jambes dans la pose `p` (sans pose : au repos), d'après les vraies articulations.
local function auSol(c, p, pieds) -- `pieds` : sans compter les genoux
	local bas, art = math.huge, c.articulations
	c.peaux = c.peaux or {}
	local function suivre(nom, parent)
		local x = art[nom]
		return parent * x.Attachment0.CFrame * (p and p[nom] or CFrame.identity) * x.Attachment1.CFrame:Inverse(), x.Attachment1.Parent
	end
	local bassin = suivre("Root", CFrame.identity)
	for _, cote in { "Left", "Right" } do
		local cf, piece = suivre(cote .. "Hip", bassin), nil
		for _, nom in { "Knee", "Ankle" } do
			cf, piece = suivre(cote .. nom, cf)
			if pieds and nom == "Knee" then
				continue
			end
			local peau = c.peaux[piece]
			if not peau then -- le morceau sculpté qu'on voit, à la place du membre invisible
				local q = piece
				for _, x in piece.Transparency >= 1 and piece.Parent:GetDescendants() or {} do
					q = x:GetAttribute("Membre") == piece.Name and x or q
				end
				peau = { piece.CFrame:ToObjectSpace(q.CFrame), q.Size / 2 }
				if c.sabots and nom == "Ankle" then -- du canon à la corne, tout est une seule pièce : on ne pose que le sabot, en bas et devant
					local m = q.Size / 2
					peau = { CFrame.new(peau[1].Position + Vector3.new(0, -m.Y * 0.88, -m.Z * 0.4)), m * Vector3.new(0.8, 0.12, 0.55) }
				end
				c.peaux[piece] = peau
			end
			local ou, t = cf * peau[1], peau[2]
			local r, u, v = ou.RightVector, ou.UpVector, ou.LookVector
			bas = math.min(bas, ou.Position.Y - math.abs(r.Y) * t.X - math.abs(u.Y) * t.Y - math.abs(v.Y) * t.Z)
		end
	end
	return bas
end
function UI.auSol(c) -- au repos, mesuré une fois
	c.auSol = c.auSol or auSol(c)
	return c.auSol
end
-- La Créature a les genoux pliés au repos : le calcul des jambes droites la laissait flotter. On la pose sur son pied le plus bas.
function UI.ancrer(p, c, creux) -- `creux` : de combien on peut le descendre (accroupi, bien plus qu'en marchant)
	if (c.genre == "creature" or c.sabots) and p.Root and c.articulations.Root and c.articulations.LeftAnkle and c.articulations.RightAnkle and (c.air or 0) < 0.05 then
		c.auSol = c.auSol or auSol(c)
		p.Root = CFrame.new(0, math.clamp(c.auSol - auSol(c, p, true), -(creux or 0.6), 0.4), 0) * p.Root
	end
end
-- { hanche, genou } de chaque jambe ; `c` : le corps animé, pour la longueur de ses jambes. `genoux` (0 à 1) : de debout à agenouillé.
local function agenouiller(p, c, genoux, bassin)
	local h, k = 8 + 14 * genoux, 14 + 98 * genoux
	local bete = c and c.sabots -- ses pattes sont déjà pliées au repos : il lui reste moins à plier, et ses canons se couchent derrière lui
	if bete then
		h, k = 4 + 12 * genoux, 6 + 66 * genoux
	end
	local l1, l2 = c and c.l1 or 1.145, c and c.l2 or 1.145
	p.Root = CFrame.new(0, l1 * math.cos(math.rad(h)) + l2 * math.cos(math.rad(h - k)) - l1 - l2 + 0.4 * genoux, 0) * (bassin or CFrame.identity)
	for _, cote in { "Left", "Right" } do
		p[cote .. "Hip"], p[cote .. "Knee"], p[cote .. "Ankle"] = A(h, 0, cote == "Left" and -4 or 4), A(-k), A((k - h) * (1 - genoux) - (bete and 46 or 62) * genoux)
	end
	if c and c.articulations and c.articulations.Root and c.articulations.LeftAnkle and c.articulations.RightAnkle then -- chaque corps a ses jambes : on le descend jusqu'à toucher le sol
		c.auSol = c.auSol or auSol(c)
		p.Root = CFrame.new(0, c.auSol - auSol(c, p), 0) * p.Root
	end
	return p
end
-- Le chasseur en cage : il secoue les barreaux et hurle, ses genoux lâchent, il sanglote dans ses mains, puis il frappe le sol des deux poings.
function UI.pleurer(t, c)
	local u = t % 10.5
	local tombe = fondu(3, 3.7, u) * (1 - fondu(9.7, 10.5, u))
	local cache, frappe = fondu(3.6, 4.2, u) * (1 - fondu(6.8, 7.2, u)), fondu(6.9, 7.3, u) * (1 - fondu(9.4, 9.8, u))
	local debout = 1 - tombe
	local sanglot = math.max(math.sin(t * 7.4), 0) ^ 2 * (0.55 + 0.45 * math.sin(t * 1.9))
	local secoue, coup = math.sin(t * 17) * debout, math.abs(math.sin(t * 4.6)) * frappe
	local p = {
		Waist = A(-6 * debout + secoue * 4 - 24 * cache - sanglot * 9 - (34 - coup * 30) * frappe, 0, secoue * 2),
		Neck = A((30 - sanglot * 12) * debout - (26 - sanglot * 14) * cache + (20 + coup * 14) * frappe, math.sin(t * 1.4) * 14 * debout + math.sin(t * 9) * 5 * cache, math.sin(t * 2.1) * 6),
	}
	for nom, cote in { Left = -1, Right = 1 } do
		p[nom .. "Shoulder"] = A((86 + secoue * 9 * cote) * debout + (92 + sanglot * 6) * cache + (52 + coup * 96) * frappe, 0, (10 * debout - 30 * cache + 8 * frappe) * cote)
		p[nom .. "Elbow"] = A((26 - secoue * 14 * cote) * debout + 104 * cache + (14 + coup * 44) * frappe)
	end
	return agenouiller(p, c, tombe)
end
-- Le Bouffon dort assis, jambes devant, comme une marionnette dont on a lâché les fils : à genoux, ses longues poulaines le tenaient en l'air.
-- Il se balance, sa tête roule ; toutes les six secondes, un fil invisible lui lève un bras, puis le lâche.
local function pantinEndormi(t, c)
	local s, k = math.sin(t * 1.35), math.sin(t * 0.7)
	local u = t % 6
	local fil = fondu(4, 4.5, u) * (1 - fondu(5.1, 5.25, u))
	local rebond = u > 5.25 and math.sin((u - 5.25) * 24) * math.exp(-(u - 5.25) * 6) or 0
	local gauche = t // 6 % 2 == 0
	local p = {
		Waist = A(-24 + s * 4 + fil * 8 + rebond * 5, k * 5, k * 7),
		Neck = A(-26 + s * 5 + fil * 16 - rebond * 14, k * 10, -k * 16 + fil * (gauche and 14 or -14)),
		LeftShoulder = A(50 + s * 3 + (gauche and fil * 66 or 0), 0, -14 - rebond * 6), RightShoulder = A(50 + s * 3 + (gauche and 0 or fil * 66), 0, 14 + rebond * 6),
		LeftElbow = A(16 + (gauche and fil * 44 or 0)), RightElbow = A(16 + (gauche and 0 or fil * 44)), LeftWrist = A(gauche and -fil * 60 or 0),
	}
	for nom, cote in { Left = -1, Right = 1 } do
		p[nom .. "Hip"], p[nom .. "Knee"], p[nom .. "Ankle"] = A(93 + cote * 3, 0, cote * 13), A(-15 - cote * 5), A(12 + s * 3)
	end
	p.Root = CFrame.new(0, -c.l1 - c.l2, 0)
	if c.articulations.LeftAnkle and c.articulations.RightAnkle then
		c.auSol = c.auSol or auSol(c)
		p.Root = CFrame.new(0, c.auSol - auSol(c, p), 0) * p.Root
	end
	return p
end
-- Il dort à genoux, la tête sur la poitrine. Le souffle monte et descend ; un sursaut de temps en temps.
function UI.dormir(t, c)
	if c and c.genre == "bouffon" and c.articulations and c.articulations.Root then
		return pantinEndormi(t, c)
	end
	local bras = c and c.sabots and 34 or 16 -- les siens sont plus longs : ils passeraient sous le plancher
	local souffle, sursaut = math.sin(t * 1.35), fondu(8.6, 8.7, t % 9) * (1 - fondu(8.75, 9, t % 9))
	return agenouiller({
		Waist = A(-20 + souffle * 3 + sursaut * 6),
		Neck = A(-34 + souffle * 2 + sursaut * 14, 0, 7),
		LeftShoulder = A(bras + souffle * 2, 0, -8), RightShoulder = A(bras + souffle * 2, 0, 8), LeftElbow = A(bras), RightElbow = A(bras),
	}, c, 1)
end
-- Le chasseur a gagné : il se ramasse, il rugit les bras ouverts, puis il rit en montrant la cage du doigt.
function UI.triompher(t, c)
	local u = t % 7
	local ramasse = fondu(0, 0.7, u) * (1 - fondu(0.9, 1.15, u))
	local rugit = fondu(0.95, 1.2, u) * (1 - fondu(3, 3.5, u))
	local rit = fondu(3.2, 3.7, u) * (1 - fondu(6.4, 7, u))
	local tremble, eclat = math.sin(t * 38) * 2.2 * rugit, math.abs(math.sin(t * 8)) * rit
	local p = {
		Waist = A(-8 - 30 * ramasse + 26 * rugit + tremble + (8 - eclat * 12) * rit, -14 * rit),
		Neck = A(4 - 14 * ramasse + 26 * rugit + tremble + (10 - eclat * 10) * rit, 46 * rit),
		LeftShoulder = A(12 + 26 * ramasse + 22 * rugit + 24 * rit, 0, -(12 + 78 * rugit + 82 * rit)), LeftElbow = A(18 + 50 * ramasse + 16 * rugit - 12 * rit),
		RightShoulder = A(12 + 26 * ramasse + 34 * rugit + eclat * 8, 0, 12 + 82 * rugit + 6 * rit), RightElbow = A(18 + 50 * ramasse + 12 * rugit + 30 * rit),
	}
	return agenouiller(p, c, 0.28 * ramasse, A(0, 0, tremble * 0.3))
end
-- Les larmes. Le chemin d'une larme sur chaque visage sculpté, de la paupière au menton, depuis le centre de l'œil droit : outils/sculpture/corps/joues.py.
local J = Vector3.new
local JOUES = {
	cerf = { J(-0.05, -0.1, -0.05), J(-0.06, -0.12, -0.12), J(-0.07, -0.14, -0.14), J(-0.06, -0.19, -0.16), J(-0.08, -0.25, -0.24), J(-0.1, -0.3, -0.37), J(-0.12, -0.36, -0.45) }, -- la larme perle au bord de l'orbite vide
	bouffon = { J(0, -0.03, -0.04), J(-0.01, -0.11, -0.07), J(-0.02, -0.2, 0.12), J(-0.03, -0.29, 0.01), J(-0.04, -0.38, 0.02), J(-0.04, -0.46, 0.24), J(-0.05, -0.55, 0.36) },
	creature = { J(0, -0.04, 0), J(-0.01, -0.1, 0), J(-0.01, -0.18, 0), J(-0.02, -0.26, 0.01), J(-0.02, -0.34, 0.01), J(-0.03, -0.42, 0.03) },
}
-- Une larme gonfle à la paupière, glisse par à-coups sur la joue en laissant une trace mouillée, pend au menton, tombe et s'écrase.
-- Rend la fonction qui les anime : (temps, hauteur du sol).
function UI.larmier(piece, dossier, corps)
	local tete, V = corps:FindFirstChild("Head"), Vector3.new
	local EAU, VERRE = Color3.fromRGB(206, 228, 242), Enum.Material.Glass
	local yeux = {}
	for _, p in tete and corps:GetDescendants() or {} do
		if (p.Name == "Eyes" or p:GetAttribute("Vie") == "Oeil") and p:IsA("BasePart") then
			local ici = tete.CFrame:PointToObjectSpace(p.Position)
			local cote = ici.X < 0 and -1 or 1
			if not yeux[cote] or math.abs(ici.X) > math.abs(yeux[cote][1].X) then
				yeux[cote] = { ici, p.Size }
			end
		end
	end
	local function perle(transparence) -- une goutte : un ovale, donc ni bille ni bâton
		local p = piece(Vector3.one * 0.1, EAU, VERRE, nil, dossier)
		p.Transparency, p.Reflectance = transparence, 0.2
		Instance.new("SpecialMesh", p).MeshType = Enum.MeshType.Sphere
		return p
	end
	local joue = corps:GetAttribute("Sculpte") and JOUES[corps:GetAttribute("Chasseur") or "cerf"]
	local e = joue and 0.5 or 0.95 -- des filets fins sur une sculpture, plus gros sur un visage en cubes
	local coulees = {}
	for cote, o in yeux do
		local c = { chemin = {}, trace = {}, larmes = {}, cote = cote, bord = perle(0.55) }
		if joue then
			for k, d in joue do
				c.chemin[k] = o[1] + d * V(cote, 1, 1)
			end
		else -- un visage en cubes : tout droit, sur la face
			local bas = math.max(tete.Size.Y * 0.5 + o[1].Y - o[2].Y * 0.5, 0.3)
			for k = 0, 4 do
				c.chemin[k + 1] = o[1] + V(cote * 0.02 * k, -o[2].Y * 0.5 - bas * k / 4, -o[2].Z * 0.5 - 0.02)
			end
		end
		for k = 1, #c.chemin - 1 do
			c.trace[k] = perle(0.62)
		end
		for k = 1, 4 do
			c.larmes[k] = { ronde = perle(0.35), pointe = perle(0.4), retard = k / 4 + (cote > 0 and 0.13 or 0) }
		end
		table.insert(coulees, c)
	end
	return function(t, sol)
		for _, c in coulees do
			local l = c.chemin
			local function sur(u) -- un point du chemin, de 0 (la paupière) à 1 (le menton)
				local x = math.clamp(u, 0, 1) * (#l - 1)
				local k = math.min(math.floor(x) + 1, #l - 1)
				return tete.CFrame * l[k]:Lerp(l[k + 1], x - k + 1)
			end
			for k, p in c.trace do -- la joue mouillée : fine, plus mince vers le bas, elle luit quand une larme y passe
				local a, b = tete.CFrame * l[k], tete.CFrame * l[k + 1]
				local large = (0.085 - 0.02 * k / #c.trace) * e
				p.Size = V(large, large * 0.4, (b - a).Magnitude * 1.45) -- elles se chevauchent : un seul filet
				p.CFrame = CFrame.lookAt((a + b) / 2, b, tete.CFrame.LookVector)
			end
			c.bord.Size = V(0.16, 0.035 + 0.01 * math.sin(t * 5 + c.cote), 0.05) * e
			c.bord.CFrame = tete.CFrame * CFrame.new(l[1])
			for _, g in c.larmes do
				local tour = t / 2.6 + g.retard
				local n, u = math.floor(tour), tour % 1
				local r = (n * 7 + g.retard * 13) % 1 * 0.35 + 0.85 -- jamais deux fois la même taille
				local ou, taille, haute
				if u < 0.2 then -- elle gonfle
					ou, taille, haute, g.part = sur(0), 0.12 * e * r * math.sin(u / 0.2 * math.pi / 2), 1.1, nil
				elseif u < 0.6 then -- elle glisse, s'arrête, repart
					local x = (u - 0.2) / 0.4
					ou, taille, haute = sur(x - math.sin(x * math.pi * 4) * 0.06), 0.12 * e * r, 1.4
				elseif u < 0.66 then -- elle pend
					ou, taille, haute = sur(1) - V(0, (u - 0.6) * 0.8, 0), 0.13 * e * r, 1.4 + (u - 0.6) * 8
				else
					g.part = g.part or sur(1) - V(0, 0.05, 0) -- lâchée : elle ne suit plus la tête
					local x = (u - 0.66) * 2.6
					local y = g.part.Y - 16 * x * x
					ou, taille, haute = V(g.part.X, y, g.part.Z), (0.13 * e + 0.02) * r, 1.5 + math.min(x, 0.5)
					if y <= sol then -- au sol : une petite couronne plate, qui s'efface
						local mort = x - math.sqrt(math.max(g.part.Y - sol, 0) / 16)
						ou, taille, haute = V(ou.X, sol + 0.02, ou.Z), mort < 0.3 and 0.12 + mort or 0, 0.08
					end
				end
				local vit = taille > 0.02
				g.ronde.Transparency = vit and (haute < 0.5 and 0.3 + (taille - 0.12) * 2 or 0.35) or 1
				g.ronde.Size, g.ronde.CFrame = V(taille, taille * haute, taille) + V(0.001, 0.001, 0.001), CFrame.new(ou)
				g.pointe.Transparency = vit and haute > 1.3 and 0.4 or 1 -- la queue de la goutte
				g.pointe.Size, g.pointe.CFrame = V(taille * 0.5, taille * haute, taille * 0.5) + V(0.001, 0.001, 0.001), CFrame.new(ou + V(0, taille * haute * 0.4, 0))
			end
		end
	end
end
-- Le chasseur en cage : ses larmes, une flaque qui s'étale en trois nappes, et ses râles.
local RALES = { 9113636490, 9113636491, 9113636681 }
function UI.larmes(piece, sol, corps, encore)
	local decor = Instance.new("Folder")
	decor.Name, decor.Parent = "Larmes", workspace
	local nappes = {}
	for k = 1, 3 do
		local p = piece(Vector3.one * 0.05, Color3.fromRGB(150, 176, 194), Enum.Material.Glass, Enum.PartType.Cylinder, decor)
		p.Transparency, p.Reflectance = 0.45, 0.3
		nappes[k] = p
	end
	local debut, prochain, lien, couler = os.clock(), 0, nil, nil
	lien = game:GetService("RunService").Heartbeat:Connect(function()
		if not encore() or not corps:IsDescendantOf(workspace) then
			lien:Disconnect()
			decor:Destroy()
			return
		end
		local t = os.clock() - debut
		if not couler then
			local double = corps:FindFirstChild("Corps", true) or corps -- un joueur : sa vraie tête est invisible, c'est celle du corps qui compte
			couler = double:FindFirstChild("Head") and double:FindFirstChild("Eyes", true) and UI.larmier(piece, decor, double)
		end
		if not couler then
			return
		end
		couler(t, sol.Y)
		if t > prochain then -- un râle de bête vaincue
			prochain = t + 1.8 + math.random() * 1.3
			local s = Instance.new("Sound")
			s.SoundId, s.Volume, s.PlaybackSpeed, s.SoundGroup, s.Parent = "rbxassetid://" .. RALES[math.random(#RALES)], 1.4, 0.7 + math.random() * 0.14, UI.effets, nappes[1]
			s:Play()
			game:GetService("Debris"):AddItem(s, 4)
		end
		for k, p in nappes do
			local large = math.min(0.3 + t * 0.22, 2.6) * (1.1 - k * 0.22)
			p.Size = Vector3.new(0.03 + k * 0.008, large, large * 0.8)
			p.CFrame = CFrame.new(sol + Vector3.new((k - 2) * large * 0.42, 0, 0.8 + (k % 2) * large * 0.24)) * CFrame.Angles(0, k * 1.3, math.rad(90))
		end
	end)
end
-- De vrais billets : un papier vert, son cadre clair, un médaillon. Trois pièces chacun. `tombe` : où il en est de sa chute.
local BILLET = { { Vector3.new(0.95, 0.03, 0.44), Color3.fromRGB(92, 142, 88) }, { Vector3.new(0.82, 0.045, 0.31), Color3.fromRGB(188, 208, 160) }, { Vector3.new(0.24, 0.06, 0.22), Color3.fromRGB(58, 98, 62) } }
local function billet(p, part, k, t, ou)
	local plane = math.sin(t * 2.6 + k * 1.7) -- il glisse d'un côté, puis de l'autre, comme une feuille
	p.Size, p.Color = BILLET[part][1], BILLET[part][2]
	p.CFrame = CFrame.new(ou + Vector3.new(plane * 0.5, math.abs(plane) * 0.16, 0)) * CFrame.Angles(0, k * 2.1 + t * 0.7, 0) * CFrame.Angles(plane * 0.35, 0, plane * 0.75)
end
function UI.billets(p, n, corps, t) -- l'effet « Pluie de billets » : neuf billets autour du raton
	local k = (n - 1) // 3
	local u, a = (t * 0.21 + k * 0.618) % 1, k * 2.4 + t * 0.25
	local r = 1.3 + k % 3 * 0.45
	billet(p, (n - 1) % 3 + 1, k, t, corps.UpperTorso.Position + Vector3.new(math.sin(a) * r, 3.8 - u * 6.2, math.cos(a) * r))
end
function UI.pluie(piece, o, encore) -- la fête des ratons : trente billets tombent sur la piste
	local d = Instance.new("Folder")
	d.Name, d.Parent = "PluieDeBillets", workspace
	local l = {}
	for n = 1, 90 do
		l[n] = piece(Vector3.one * 0.1, BILLET[1][2], nil, nil, d)
	end
	local lien
	lien = game:GetService("RunService").Heartbeat:Connect(function()
		if not encore() then
			lien:Disconnect()
			d:Destroy()
			return
		end
		local t = os.clock()
		for n, p in l do
			local k = (n - 1) // 3
			billet(p, (n - 1) % 3 + 1, k, t, o + Vector3.new(k * 7.3 % 25 - 12.5, 15 - (t * 0.16 + k * 0.618) % 1 * 14.8, k * 4.7 % 11 - 3.4))
		end
	end)
end


do
	local CYLINDRE, BOULE = Enum.PartType.Cylinder, Enum.PartType.Ball
	-- Accessoires d'une emote, mêmes règles que les effets : les déchets de la tornade et de la lévitation, la poêle du solo.
	local ORDURES = { rgb(214, 60, 52), rgb(236, 226, 200), rgb(96, 158, 84), rgb(176, 124, 72), rgb(120, 126, 138), rgb(250, 206, 70) }
	local GUITARE = { -- { taille, place, couleur, tour } dans le repère du ventre : une poêle, un manche à balai, quatre ficelles
		{ Vector3.new(0.16, 1.5, 1.5), Vector3.zero, rgb(44, 42, 48), CYLINDRE }, { Vector3.new(0.06, 1.24, 1.24), Vector3.new(0, 0, -0.08), rgb(70, 68, 76), CYLINDRE }, { Vector3.new(0.05, 0.5, 0.5), Vector3.new(0, 0, -0.11), rgb(250, 206, 70), CYLINDRE },
		{ Vector3.new(2, 0.2, 0.16), Vector3.new(1.6, 0, 0), rgb(168, 112, 62) }, { Vector3.new(0.44, 0.42, 0.2), Vector3.new(2.7, 0, 0), rgb(206, 40, 46) }, { Vector3.new(0.12, 0.6, 0.08), Vector3.new(2.62, 0, 0), rgb(214, 218, 228) }, { Vector3.new(0.12, 0.6, 0.08), Vector3.new(2.8, 0, 0), rgb(214, 218, 228) },
		{ Vector3.new(3, 0.03, 0.03), Vector3.new(1.1, 0.07, -0.13), rgb(236, 238, 244) }, { Vector3.new(3, 0.03, 0.03), Vector3.new(1.1, 0, -0.13), rgb(236, 238, 244) }, { Vector3.new(3, 0.03, 0.03), Vector3.new(1.1, -0.07, -0.13), rgb(236, 238, 244) }, { Vector3.new(0.14, 0.5, 0.1), Vector3.new(-0.5, 0, -0.12), rgb(120, 78, 44) },
	}
	UI.DECORS = {
		tornade = { 20, "SmoothPlastic", function(p, k, corps, t)
			local force, etage = math.clamp(t / 1.6, 0, 1), k / 20
			local a, r = t * (13 - etage * 5) + k * 2.4, (0.9 + etage * 2.1) * force
			p.Size, p.Color = Vector3.new(0.18 + k % 3 * 0.12, 0.12 + k % 2 * 0.14, 0.22), ORDURES[k % 6 + 1]
			p.Transparency = force < 0.2 and 1 or 0
			p.CFrame = CFrame.new(corps.LowerTorso.Position + Vector3.new(math.sin(a) * r, -2 + etage * 4.6, math.cos(a) * r)) * CFrame.Angles(t * 5 + k, a, t * 3)
		end },
		levitation = { 14, "SmoothPlastic", function(p, k, corps, t)
			if k <= 8 then -- huit déchets en couronne, chacun à son rythme
				local a = t * 0.7 + k * math.pi / 4
				p.Size, p.Color = Vector3.new(0.3, 0.2 + k % 3 * 0.12, 0.24), ORDURES[k % 6 + 1]
				p.CFrame = CFrame.new(corps.UpperTorso.Position + Vector3.new(math.sin(a) * 2.5, -0.4 + math.sin(t * 1.3 + k * 2) * 0.5, math.cos(a) * 2.5)) * CFrame.Angles(t * 0.8 + k, k, t * 0.5)
			else -- des grains de lumière montent du sol
				local u, a = (t * 0.4 + k / 6) % 1, k * 1.9
				p.Size, p.Color, p.Transparency = Vector3.one * 0.14 * (1 - u), rgb(196, 160, 255), 0.2
				p.CFrame = CFrame.new(corps.UpperTorso.Position + Vector3.new(math.sin(a) * 0.9, -3 + u * 2.4, math.cos(a) * 0.9)) * CFrame.Angles(0, t + k, 0)
			end
		end },
		billets = { 24, "SmoothPlastic", function(p, k, corps, t) -- lancés en éventail, ils planent jusqu'au sol
			local u = (t * 0.45 + k * 0.618) % 1
			local a, r = k * 2.4, 0.8 + u * 3.4
			p.Size, p.Color, p.Transparency = Vector3.new(0.86, 0.04, 0.42), k % 5 == 0 and rgb(236, 226, 180) or rgb(96, 168, 96), t < 0.3 and 1 or 0
			p.CFrame = CFrame.new(corps.UpperTorso.Position + Vector3.new(math.sin(a) * r + math.sin(t * 3 + k) * 0.3, 2 + 7 * u - 12.4 * u * u, math.cos(a) * r)) * CFrame.Angles(math.sin(t * 5 + k), a, math.cos(t * 4 + k) * 0.8)
		end },
		plongeon = { 12, "Metal", function(p, k, corps, t) -- la poubelle, posée au sol, qui tremble ; quelques déchets en sortent
			local bassin, pied = corps.LowerTorso.Position, corps.HumanoidRootPart.Position.Y - 3
			local e = math.clamp(t / 0.25, 0, 1)
			if k <= 4 then
				local l = ({ 3, 0.2, 0.2, 0.2 })[k]
				p.Shape, p.Color = CYLINDRE, k == 1 and rgb(132, 140, 148) or rgb(92, 98, 108)
				p.Size = Vector3.new(l, k == 1 and 4.3 or 4.5, k == 1 and 4.3 or 4.5) * e
				p.CFrame = CFrame.new(bassin.X, pied + ({ 1.5, 0.3, 1.6, 2.9 })[k], bassin.Z) * CFrame.Angles(math.sin(t * 17) * 0.03, 0, math.pi / 2 + math.cos(t * 15) * 0.03)
			else
				local u = (t * 0.7 + k * 0.29) % 1
				p.Size, p.Color, p.Material = Vector3.new(0.34, 0.24, 0.3), ORDURES[k % 6 + 1], Enum.Material.SmoothPlastic
				p.Transparency = t < 0.9 and 1 or 0
				p.CFrame = CFrame.new(bassin.X + math.sin(k * 2.1) * (1.4 + u * 2.6), pied + 3 + 8 * u - 11 * u * u, bassin.Z + math.cos(k * 2.1) * (1.4 + u * 2.6)) * CFrame.Angles(t * 6 + k, k, t * 4)
			end
		end },
		dodo = { 9, "SmoothPlastic", function(p, k, corps, t) -- trois Z, chacun en trois barres, de plus en plus grands
			local z, barre = (k - 1) // 3, (k - 1) % 3
			local u = (t * 0.4 + z / 3) % 1
			local e = (0.4 + u * 0.8) * math.min((1 - u) * 5, 1)
			p.Size, p.Color = (barre == 1 and Vector3.new(0.92, 0.18, 0.12) or Vector3.new(0.72, 0.18, 0.12)) * e, rgb(214, 226, 255)
			local base = CFrame.new(corps.Head.Position + Vector3.new(0.6 + u * 1.2 + math.sin(t * 2 + z) * 0.2, 1.2 + u * 2.4, 0))
			p.CFrame = CFrame.lookAt(base.Position, Vector3.new(camera.CFrame.Position.X, base.Position.Y, camera.CFrame.Position.Z + 0.01)) * CFrame.new(0, (barre - 1) * -0.3 * e, 0) * CFrame.Angles(0, 0, barre == 1 and -0.76 or 0)
		end },
		chef = { 10, "Neon", function(p, k, corps, t) -- la baguette, et des notes qui suivent
			if k == 1 then
				p.Size, p.Color = Vector3.new(0.1, 0.1, 1.5), rgb(255, 248, 226)
				p.CFrame = corps.RightHand.CFrame * CFrame.new(0, -0.2, -0.8)
				return
			end
			local n, partie = (k - 2) // 3, (k - 2) % 3
			local u = (t * 0.5 + n / 3) % 1
			local a = t * 1.2 + n * 2.1
			local e = math.min(u * 6, 1) * math.min((1 - u) * 4, 1)
			p.Color = ({ rgb(255, 206, 70), rgb(84, 186, 246), rgb(250, 130, 200) })[n + 1]
			p.Size = (partie == 0 and Vector3.new(0.42, 0.32, 0.2) or partie == 1 and Vector3.new(0.1, 0.9, 0.1) or Vector3.new(0.4, 0.16, 0.1)) * e
			p.CFrame = CFrame.new(corps.UpperTorso.Position + Vector3.new(math.sin(a) * 2.2, u * 3.2, math.cos(a) * 2.2)) * CFrame.Angles(0, a, math.sin(t * 4 + n) * 0.3) * CFrame.new((partie == 0 and Vector3.zero or partie == 1 and Vector3.new(0.17, 0.44, 0) or Vector3.new(0.34, 0.8, 0)) * e)
		end },
		guitare = { #GUITARE, "SmoothPlastic", function(p, k, corps, t)
			local q = GUITARE[k]
			p.Size, p.Color, p.Shape = q[1], q[3], q[4] or Enum.PartType.Block
			p.CFrame = corps.UpperTorso.CFrame * CFrame.new(0.35, -0.55, -1.05) * CFrame.Angles(0, 0, -math.rad(20 + math.sin(t * 5.4) * 3)) * CFrame.new(q[2] * Vector3.new(-1, 1, 1)) * (q[4] and CFrame.Angles(0, math.rad(90), 0) or CFrame.identity)
		end },
	}
end

---------------------------------------------------------------- Traînées (slot « trainee ») : à chaque foulée, un groupe de pièces naît au ras du sol et vit quelques instants.

-- { pièces, par groupe, vie en secondes, matière, forme, mouvement(pièce, n dans le groupe, âge 0 à 1, naissance, graine, temps, foulée) }. `naissance` regarde dans le sens de la marche.
-- La règle : ça se voit depuis l'autre bout de la place. Une grande forme lisible, puis un détail ; jamais des miettes seules.
UI.TRAINEES = {}
do
	local ARC = { rgb(236, 66, 66), rgb(250, 146, 48), rgb(252, 220, 70), rgb(92, 200, 96), rgb(70, 150, 240), rgb(150, 92, 222) }
	local FETE = { rgb(236, 66, 76), rgb(255, 206, 70), rgb(84, 186, 246), rgb(120, 214, 104), rgb(250, 130, 200) }
	local AUTOMNE = { rgb(206, 72, 28), rgb(236, 142, 40), rgb(178, 44, 34), rgb(240, 190, 70), rgb(132, 82, 42) }
	local BLEU, NUIT_, BLANC_ = rgb(96, 190, 255), rgb(70, 60, 200), Color3.new(1, 1, 1)
	local BOULE, CYLINDRE, BLOC, TOUR = Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.PartType.Block, CFrame.Angles(0, 0, math.pi / 2)
	local function semis(g, i) -- un nombre stable entre -1 et 1 pour ce groupe
		return math.sin(g * 12.9898 + i * 78.233) * 43758.5453 % 1 * 2 - 1
	end
	local function ruban(p, ne, pas, x, y, l, h) -- un morceau de bande, collé au suivant
		p.Size = Vector3.new(math.max(l, 0.02), math.max(h, 0.02), pas + 0.12)
		p.CFrame = ne * CFrame.new(x, y, 0)
	end
	local function eclore(u, entre, sortir) -- grandit vite, puis s'efface
		return math.min(u * entre, 1) * math.min((1 - u) * sortir, 1)
	end
	local function forme(p, f, couleur)
		p.Shape, p.Color = f, couleur
	end
	UI.TRAINEES = {
		poussiere = { 42, 3, 1, "SmoothPlastic", BOULE, function(p, n, u, ne, g) -- un nuage de dessin animé : trois boules qui roulent
			p.Size = Vector3.one * (0.6 + u * 1.3) * eclore(u, 8, 2) * (1 - n * 0.14)
			p.Color, p.Transparency = rgb(226, 206, 176):Lerp(rgb(150, 132, 112), semis(g, n) * 0.5 + 0.5), u * 0.6
			p.CFrame = ne * CFrame.new((n - 2) * 0.7 + semis(g, 3) * 0.3, 0.45 + u * (0.8 + n * 0.3), u * 0.6)
		end },
		slime = { 66, 3, 2, "Glass", nil, function(p, n, u, ne, g) -- une flaque qui s'étale, et deux gouttes qui sautent
			p.Color = n == 1 and rgb(104, 206, 48) or rgb(176, 250, 96)
			if n == 1 then
				local t = math.min(u * 9, 1) * math.min((1 - u) * 2.5, 1)
				p.Size, p.CFrame = Vector3.new((2.1 + semis(g, 1) * 0.5) * t, 0.1, (1.5 + semis(g, 2) * 0.3) * t), ne * CFrame.new(semis(g, 2) * 0.3, 0.06 + g % 5 * 0.014, 0) * CFrame.Angles(0, semis(g, 3) * 0.6, 0)
			else
				local v = u * 3.4 - n * 0.2
				p.Size, p.CFrame = Vector3.one * (v > 0 and v < 1 and 0.5 - n * 0.07 or 0), ne * CFrame.new((n == 2 and 1 or -1) * (0.4 + v * 1.2), 0.2 + 7 * v * (1 - v), v * 0.8) * CFrame.Angles(v * 4, g, 0)
			end
		end },
		argent = { 72, 4, 1.1, "Neon", nil, function(p, n, u, ne, g, t, pas) -- un cœur blanc, deux fils qui s'enroulent autour, une étincelle
			local e = (1 - u) ^ 1.2
			if n == 1 then
				p.Color, p.Transparency = BLANC_:Lerp(rgb(140, 156, 200), u), u * 0.7
				ruban(p, ne, pas, 0, 2.5, 0.8 * e, 0.8 * e)
			elseif n < 4 then
				local a = g * 0.55 + (n - 2) * math.pi
				p.Color, p.Transparency = rgb(186, 204, 246), 0.15 + u * 0.7
				ruban(p, ne, pas, math.cos(a) * 1.05 * e, 2.5 + math.sin(a) * 1.05 * e, 0.2 * e, 0.2 * e)
			else
				p.Color, p.Size = BLANC_, Vector3.one * 0.34 * (1 - u)
				p.CFrame = ne * CFrame.new(semis(g, 1) * (0.7 + u), 2.5 + semis(g, 2) * (0.7 + u) - u * u * 2, 0) * CFrame.Angles(t * 6, g, 0.8)
			end
		end },
		etoile = { 60, 5, 1.3, "Neon", nil, function(p, n, u, ne, g, t) -- une vraie étoile à cinq branches, qui tourne en montant
			local e = eclore(u, 8, 3) * (0.9 + semis(g, 1) * 0.3)
			p.Size, p.Color = Vector3.new(0.4, 0.86, 0.16) * e, g % 3 == 0 and rgb(255, 246, 200) or rgb(255, 202, 54)
			p.CFrame = ne * CFrame.new(semis(g, 2) * 1.2, 0.9 + (semis(g, 3) + 1) * 0.9 + u, 0) * CFrame.Angles(0, t * 2.4 + g, u * 1.6) * CFrame.Angles(0, 0, n * math.pi * 0.4) * CFrame.new(0, 0.36 * e, 0)
		end },
		arc = { 108, 6, 1.2, "Neon", nil, function(p, n, u, ne, g, t, pas) -- un arc-en-ciel qu'on pourrait traverser : six bandes en voûte
			local a = (n - 0.5) / 6 * math.pi
			local k = math.min((1 - u) * 2.4, 1)
			p.Color, p.Transparency = ARC[n], (1 - k) * 0.8
			p.Size = Vector3.new(0.96 * k, 0.16, pas + 0.12)
			p.CFrame = ne * CFrame.new(math.cos(a) * 1.7 * k, 0.4 + (math.sin(a) * 2.2 + math.sin(t * 4 + g * 0.5) * 0.1) * k, 0) * CFrame.Angles(0, 0, a + math.pi / 2)
		end },
		feu = { 60, 4, 1, "Neon", nil, function(p, n, u, ne, g, t) -- un tapis de braise, trois langues qui dansent
			if n == 4 then
				p.Color, p.Transparency = rgb(255, 120, 30):Lerp(rgb(90, 20, 14), u), u * 0.6
				p.Size, p.CFrame = Vector3.new(1.8 * (1 - u * 0.5), 0.08, 1.4), ne * CFrame.new(0, 0.05 + g % 4 * 0.012, 0) * CFrame.Angles(0, semis(g, 5), 0)
				return
			end
			local e = (1.5 - n * 0.34) * (1 - u) * math.min(u * 9, 1) * (0.9 + semis(g, n) * 0.25)
			p.Size, p.Color = Vector3.new(e, e * 1.9, e), n == 1 and rgb(255, 96, 24):Lerp(rgb(170, 24, 14), u) or n == 2 and rgb(255, 168, 44):Lerp(rgb(230, 60, 20), u) or rgb(255, 238, 130)
			p.CFrame = ne * CFrame.new((n - 2) * 0.34 + semis(g, 3) * 0.3 + math.sin(t * 9 + g + n) * 0.14, 0.5 + e * 0.6 + u * (0.8 + n * 0.5), 0) * CFrame.Angles(0, g + u * 2, math.sin(t * 7 + g) * 0.2)
		end },
		confetti = { 96, 4, 1.6, "SmoothPlastic", nil, function(p, n, u, ne, g, t) -- lancés haut, ils retombent en tournoyant
			local v = u * 1.6
			p.Size, p.Color = Vector3.new(0.62, 0.05, 0.4) * math.min((1 - u) * 4, 1), FETE[(g * 2 + n) % 5 + 1]
			p.CFrame = ne * CFrame.new(semis(g, n) * (0.5 + u * 2), math.max(0.6 + 7 * v - 4.9 * v * v, 0.06), semis(g, n + 4) * 0.9) * CFrame.Angles(t * 7 + g + n, g, t * 5 + n)
		end },
		comete = { 88, 4, 1.4, "Neon", nil, function(p, n, u, ne, g, t, pas) -- un noyau blanc dans un halo bleu, et des éclats qui s'en détachent
			local x, e = math.sin(t * 4 - u * 7) * 0.4 * u, (1 - u) ^ 1.3
			if n < 3 then
				p.Color, p.Transparency = n == 1 and BLANC_:Lerp(BLEU, math.min(u * 2.4, 1)) or BLEU:Lerp(NUIT_, u), n == 1 and u * 0.7 or 0.62 + u * 0.38
				ruban(p, ne, pas, x, 2.4, (n == 1 and 0.9 or 1.9) * e, (n == 1 and 0.9 or 1.9) * e)
			else
				p.Color, p.Size = rgb(196, 226, 255), Vector3.one * 0.3 * (1 - u)
				p.CFrame = ne * CFrame.new(semis(g, n) * (0.9 + u * 1.4), 2.4 + semis(g, n + 3) * (0.9 + u * 1.4), 0) * CFrame.Angles(g, t * 5, 0.8)
			end
		end },
		eclair = { 60, 4, 0.8, "Neon", nil, function(p, n, u, ne, g, t, pas) -- deux zigzags croisés, un cyan, un rose ; ils sautent quinze fois par seconde
			local second = n > 2
			local cote = (n % 2 == 1 and 1 or -1) * (second and -1 or 1)
			local haut = second and 0.9 or 2.2
			local de = ne * Vector3.new(-0.85 * cote, haut + semis(g, n) * 0.4, pas * (n % 2 == 1 and 0.5 or 0))
			local vers = ne * Vector3.new(0.85 * cote, haut + semis(g + 1, n) * 0.4, pas * (n % 2 == 1 and 0 or -0.5))
			local e = 0.3 * (1 - u)
			p.Size, p.Color = Vector3.new(e, e, (vers - de).Magnitude + e), second and rgb(255, 80, 214) or rgb(80, 240, 255)
			p.Transparency = math.floor(t * 15 + g * 3 + n) % 5 == 0 and 1 or u * 0.4
			p.CFrame = CFrame.lookAt((de + vers) / 2, vers)
		end },
		coeur = { 39, 3, 1.5, "SmoothPlastic", nil, function(p, n, u, ne, g, t) -- un carré sur la pointe et deux lobes, qui battent
			local e = eclore(u, 7, 3) * (1.25 + semis(g, 1) * 0.35) * (1 + math.max(math.sin(t * 8 + g), 0) * 0.14)
			forme(p, n == 3 and BLOC or CYLINDRE, g % 3 == 0 and rgb(255, 150, 180) or rgb(240, 44, 84))
			p.Size = n == 3 and Vector3.new(0.6, 0.6, 0.26) * e or Vector3.new(0.26, 0.6, 0.6) * e
			p.CFrame = ne * CFrame.new(semis(g, 2) * 1.2 + math.sin(t * 2.4 + g) * 0.3, 1 + (semis(g, 3) + 1) * 0.6 + u * 2.2, 0) * CFrame.Angles(0, t * 1.4 + g, math.sin(t * 2.4 + g) * 0.25)
				* (n == 3 and CFrame.Angles(0, 0, math.pi / 4) or CFrame.new((n == 1 and -0.21 or 0.21) * e, 0.21 * e, 0) * CFrame.Angles(0, math.pi / 2, 0))
		end },
		aurore = { 90, 3, 1.9, "Neon", nil, function(p, n, u, ne, g, t, pas) -- trois rideaux qui ondulent l'un derrière l'autre
			local vague = math.sin(t * 2.2 + g * 0.45 + n * 1.3)
			local h = (3.4 - n * 0.5 + vague * 0.9) * math.min(u * 6, 1) * (1 - u * 0.5)
			p.Color = (n == 1 and rgb(80, 240, 160) or n == 2 and rgb(80, 200, 250) or rgb(230, 100, 220)):Lerp(rgb(150, 80, 240), math.clamp(u * 0.9 + vague * 0.15, 0, 1))
			p.Transparency = 0.5 + u * 0.5
			ruban(p, ne, pas, (n - 2) * 0.7 + vague * 0.35, 0.5 + h / 2, 0.08, h)
		end },
		bulle = { 60, 3, 2, "Glass", BOULE, function(p, n, u, ne, g, t) -- grosses et petites ; elles éclatent d'un coup
			local e = (n == 1 and 1 or 0.42) + (semis(g, n) + 1) * 0.2
			p.Size = Vector3.one * e * math.min(u * 6, 1) * (u > 0.94 and 1.3 or 1)
			p.Color, p.Transparency = rgb(150, 214, 255):Lerp(rgb(255, 170, 240), semis(g, n + 2) * 0.5 + 0.5), u > 0.97 and 1 or u > 0.94 and 0.8 or 0.4
			p.CFrame = ne * CFrame.new(semis(g, n + 3) * 1.2 + math.sin(t * 2 + g + n) * 0.35, 0.7 + (semis(g, n + 4) + 1) * 0.6 + u * 3.4, 0)
		end },
		neige = { 96, 4, 1.8, "SmoothPlastic", nil, function(p, n, u, ne, g, t) -- un flocon à six pointes, un autre au loin, et la neige qui reste par terre
			p.Color = n == 4 and rgb(226, 238, 252) or BLANC_
			if n == 4 then
				local e = eclore(u, 3, 2.4)
				p.Size, p.CFrame = Vector3.new((1.7 + semis(g, 1) * 0.4) * e, 0.12, (1.4 + semis(g, 2) * 0.3) * e), ne * CFrame.new(semis(g, 3) * 0.5, 0.07 + g % 4 * 0.014, 0) * CFrame.Angles(0, g, 0)
			else
				local chute = math.min(u * 1.25, 1)
				p.Size = Vector3.new(0.72, 0.13, 0.1) * eclore(chute, 8, 6)
				p.CFrame = ne * CFrame.new(semis(g, 5) * 1.6 + math.sin(t * 1.6 + g) * 0.3, 4.8 * (1 - chute) + 0.2, semis(g, 6) * 0.7) * CFrame.Angles(0.3, g + t, t * 1.4) * CFrame.Angles(0, 0, n * math.pi / 3)
			end
		end },
		---- Ajoutées en version 59
		butin = { 80, 4, 1.7, "SmoothPlastic", nil, function(p, n, u, ne, g, t) -- le sac est percé : pièces qui rebondissent, billets qui planent
			local v = u * 1.7
			if n < 4 then
				local w = (v * 1.5 + n * 0.13) % 1
				local haut = (1.9 - v * 1.05) * 4 * w * (1 - w)
				forme(p, CYLINDRE, n == 2 and rgb(222, 226, 236) or rgb(255, 198, 50))
				p.Material = Enum.Material.Metal
				p.Size = Vector3.new(0.12, 0.6, 0.6) * math.min((1 - u) * 5, 1)
				p.CFrame = ne * CFrame.new(semis(g, n) * (0.4 + v * 0.9), 0.32 + math.max(haut, 0), semis(g, n + 5) * 0.5 + v * 0.3) * CFrame.Angles(0, g + n + v * 5, 0) * CFrame.Angles(0, 0, math.max(1 - v, 0) * 5)
			else
				p.Color, p.Size = rgb(104, 172, 100), Vector3.new(1.1, 0.05, 0.56) * math.min((1 - u) * 5, 1)
				p.CFrame = ne * CFrame.new(semis(g, 9) + math.sin(t * 3 + g) * 0.6, 0.1 + 2.6 * (1 - u), 0) * CFrame.Angles(math.sin(t * 5 + g) * 0.6, g, math.cos(t * 4 + g) * 0.5)
			end
		end },
		pattes = { 60, 5, 2.2, "Neon", CYLINDRE, function(p, n, u, ne, g) -- des empreintes de raton, une à gauche, une à droite
			local cote = g % 2 == 0 and 1 or -1
			p.Color, p.Transparency = rgb(255, 214, 96):Lerp(rgb(190, 84, 255), u), u * u
			local t = n == 1 and 0.86 or 0.36
			p.Size = Vector3.new(0.06, t, t) * math.min(u * 12, 1)
			p.CFrame = ne * CFrame.Angles(0, -cote * 0.16, 0) * CFrame.new(cote * 0.75 + (n == 1 and 0 or (n - 3.5) * 0.34), 0.06, n == 1 and 0.16 or -0.46 + math.abs(n - 3.5) * 0.14) * TOUR
		end },
		ordures = { 60, 4, 2, "SmoothPlastic", nil, function(p, n, u, ne, g) -- peau de banane, arête, canette : la poubelle fuit
			local v = u * 4.4
			local e = math.min((1 - u) * 5, 1) * math.min(u * 14, 1)
			local base = ne * CFrame.new(semis(g, 1) * 1.1, 0.22 + math.max(v * (1 - v) * 5, 0), 0) * CFrame.Angles(v < 1 and v * 6.28 or 0, g * 2, 0)
			if g % 3 == 0 then -- la banane : trois lanières et le trognon
				p.Color = n == 4 and rgb(120, 84, 40) or rgb(250, 212, 60)
				p.Size = (n == 4 and Vector3.new(0.22, 0.34, 0.22) or Vector3.new(0.34, 0.14, 1)) * e
				p.CFrame = n == 4 and base * CFrame.new(0, 0.36, 0) or base * CFrame.Angles(0, n * math.pi * 2 / 3, 0) * CFrame.new(0, 0.06, 0.44) * CFrame.Angles(0.42, 0, 0)
			elseif g % 3 == 1 then -- l'arête
				p.Color = rgb(240, 236, 220)
				p.Size = (n == 1 and Vector3.new(0.12, 0.12, 1.4) or n == 2 and Vector3.new(0.5, 0.16, 0.42) or Vector3.new(0.72 - n * 0.06, 0.1, 0.12)) * e
				p.CFrame = base * CFrame.new(0, 0, n == 2 and -0.76 or n > 2 and (n - 3) * 0.4 or 0)
			else -- la canette
				p.Shape, p.Color = CYLINDRE, n % 2 == 1 and rgb(206, 50, 44) or rgb(196, 200, 208)
				p.Size = Vector3.new(n == 1 and 0.7 or n == 3 and 0.2 or 0.86 - (n == 4 and 0.76 or 0), n == 3 and 0.52 or n == 4 and 0.2 or 0.5, n == 3 and 0.52 or n == 4 and 0.2 or 0.5) * e
				p.CFrame = base * CFrame.new(n == 4 and 0.44 or 0, 0.06, 0)
			end
			if g % 3 ~= 2 then
				p.Shape = BLOC
			end
		end },
		police = { 78, 3, 1.3, "SmoothPlastic", nil, function(p, n, u, ne, g, t, pas) -- le ruban jaune et noir se déroule, le gyrophare clignote de chaque côté
			if n == 1 then
				p.Color = g % 2 == 0 and rgb(255, 206, 30) or rgb(26, 24, 26)
				ruban(p, ne, pas, math.sin(g * 0.5 + t * 2) * 0.24, 1.5 + math.sin(g * 0.7 + t * 3) * 0.3 * (0.3 + u), 0.07, 0.8 * math.min((1 - u) * 4, 1))
			else
				local cote = n == 2 and 1 or -1
				p.Material = Enum.Material.Neon
				p.Color = n == 2 and rgb(255, 36, 48) or rgb(44, 96, 255)
				p.Transparency = math.floor(t * 6) % 2 == n % 2 and 0.05 + u * 0.8 or 0.8 + u * 0.2
				ruban(p, ne, pas, cote * 1.15, 0.12, 0.62 * (1 - u * 0.6), 0.1)
			end
		end },
		fantomes = { 50, 5, 1.8, "SmoothPlastic", nil, function(p, n, u, ne, g, t) -- un petit drap, deux yeux, une bouche ronde ; ils se balancent en montant
			local e = eclore(u, 6, 3) * (1 + semis(g, 1) * 0.25)
			local base = ne * CFrame.new(semis(g, 2) * 1.1 + math.sin(t * 2.6 + g) * 0.4, 0.9 + u * 2.8, 0) * CFrame.Angles(0, math.pi + semis(g, 3) * 0.8, math.sin(t * 2.6 + g) * 0.2)
			forme(p, n == 1 and BOULE or n > 2 and BLOC or BLOC, n > 2 and rgb(24, 20, 34) or rgb(236, 240, 255))
			p.Transparency = u * 0.6
			p.Size = (n == 1 and Vector3.one * 1.1 or n == 2 and Vector3.new(1.04, 0.72, 0.9) or n == 5 and Vector3.new(0.2, 0.24, 0.1) or Vector3.new(0.18, 0.3, 0.1)) * e
			p.CFrame = base * CFrame.new((n == 1 and Vector3.new(0, 0.3, 0) or n == 2 and Vector3.new(0, -0.14, 0) or n == 5 and Vector3.new(0, 0.02, -0.54) or Vector3.new((n == 3 and -1 or 1) * 0.24, 0.36, -0.54)) * e)
		end },
		musique = { 48, 4, 1.6, "Neon", nil, function(p, n, u, ne, g, t) -- des croches : une tête, une hampe, un crochet, et une portée qui ondule au sol
			local teinte = FETE[g % 5 + 1]
			if n == 4 then
				p.Color, p.Transparency = teinte, 0.3 + u * 0.7
				p.Size, p.CFrame = Vector3.new(2 * (1 - u), 0.06, 0.16), ne * CFrame.new(0, 0.05, 0)
				return
			end
			local e = eclore(u, 7, 3) * 1.25
			forme(p, n == 1 and BOULE or BLOC, teinte)
			p.Size = (n == 1 and Vector3.one * 0.56 or n == 2 and Vector3.new(0.13, 1.2, 0.13) or Vector3.new(0.5, 0.2, 0.13)) * e
			p.CFrame = ne * CFrame.new(semis(g, 2) * 1.2 + math.sin(t * 3 + g) * 0.3, 0.8 + u * 2.6 + math.abs(math.sin(t * 6 + g)) * 0.3, 0) * CFrame.Angles(0, math.sin(t + g) * 0.8, math.sin(t * 3 + g) * 0.3)
				* CFrame.new((n == 1 and Vector3.zero or n == 2 and Vector3.new(0.22, 0.6, 0) or Vector3.new(0.44, 1.06, 0)) * e) * CFrame.Angles(0, 0, n == 3 and -0.5 or 0)
		end },
		champignons = { 55, 5, 2.2, "SmoothPlastic", nil, function(p, n, u, ne, g) -- ils sortent d'un coup, rebondissent, puis se ratatinent
			local v = math.min(u * 7, 1)
			local e = (v + math.sin(v * math.pi) * 0.35) * math.min((1 - u) * 5, 1) * (1 + semis(g, 1) * 0.35)
			local base = ne * CFrame.new((g % 2 == 0 and 1 or -1) * (0.5 + semis(g, 2) * 0.3), 0, semis(g, 3) * 0.3) * CFrame.Angles(semis(g, 4) * 0.2, g, semis(g, 5) * 0.2)
			forme(p, CYLINDRE, n == 1 and rgb(242, 228, 200) or n < 4 and (g % 3 == 0 and rgb(120, 70, 200) or rgb(218, 44, 40)) or rgb(255, 250, 240))
			p.Size = (n == 1 and Vector3.new(0.7, 0.36, 0.36) or n == 2 and Vector3.new(0.3, 1.16, 1.16) or n == 3 and Vector3.new(0.26, 0.78, 0.78) or Vector3.new(0.1, 0.28, 0.28)) * e
			p.CFrame = base * CFrame.new((n == 1 and Vector3.new(0, 0.35, 0) or n == 2 and Vector3.new(0, 0.78, 0) or n == 3 and Vector3.new(0, 1.04, 0) or n == 4 and Vector3.new(0.12, 1.16, 0.1) or Vector3.new(-0.42, 0.92, -0.14)) * e) * TOUR
		end },
		feuilles = { 80, 4, 1.7, "Fabric", nil, function(p, n, u, ne, g, t) -- une bourrasque d'automne, en spirale
			local a, r = g * 0.7 + n * math.pi / 2 + u * 5, 0.5 + u * 1.7
			p.Size, p.Color = Vector3.new(0.74, 0.06, 0.5) * eclore(u, 8, 4), AUTOMNE[(g + n * 2) % 5 + 1]
			p.CFrame = ne * CFrame.new(math.cos(a) * r, 1.5 + math.sin(a) * r * 0.8 + math.sin(t * 2 + g) * 0.2, 0) * CFrame.Angles(t * 3 + n, a, t * 2 + g)
		end },
		givre = { 56, 4, 1.4, "Glass", nil, function(p, n, u, ne, g) -- des cristaux percent le sol de chaque côté, puis se rétractent
			local v = math.min(u * 6, 1) * math.min((1 - u) * 3, 1)
			if n == 4 then
				p.Color, p.Size = rgb(206, 238, 255), Vector3.new(2.3 * v, 0.08, 1.5)
				p.CFrame = ne * CFrame.new(0, 0.05 + g % 4 * 0.012, 0) * CFrame.Angles(0, semis(g, 7) * 0.5, 0)
				return
			end
			local h = ({ 2, 1.4, 1 })[n] * (1 + semis(g, n) * 0.3) * v
			local x = (g % 2 == 0 and 1 or -1) * ({ 0.9, 1.3, 0.45 })[n]
			p.Color = n == 1 and rgb(110, 200, 250) or n == 2 and rgb(180, 232, 255) or BLANC_
			p.Size = Vector3.new(0.5 - n * 0.08, h, 0.5 - n * 0.08)
			p.CFrame = ne * CFrame.new(x, 0, semis(g, n + 3) * 0.5) * CFrame.Angles(semis(g, n + 6) * 0.3, 0, -x * 0.34) * CFrame.new(0, h / 2, 0) * CFrame.Angles(0, math.pi / 4, 0)
		end },
		anneaux = { 112, 8, 1.1, "Neon", nil, function(p, n, u, ne, g, t) -- des portails : un anneau par foulée, qui s'ouvre et change de couleur
			local a = n * math.pi / 4 + t * 1.6 + g * 0.2
			local r = (0.7 + u * 1.5) * math.min(u * 10, 1)
			p.Color, p.Transparency = rgb(70, 236, 255):Lerp(rgb(200, 60, 255), u), u * u
			p.Size = Vector3.new(r * 0.84, 0.22 * (1 - u * 0.6), 0.22 * (1 - u * 0.6))
			p.CFrame = ne * CFrame.new(math.cos(a) * r, 2.3 + math.sin(a) * r, 0) * CFrame.Angles(0, 0, a + math.pi / 2)
		end },
	}
end

---------------------------------------------------------------- Les compagnons ajoutés en version 59 : mêmes règles que ceux du Catalogue (posés sur le sol, museau vers -Z), dessinés seulement chez les joueurs.

-- Groupes animés : Corps, Tete, Queue, Avant, Arriere (pattes), Aile (elles battent). `vol` : hauteur de croisière.
do
	local V, M, carnet, regard = Vector3.new, Enum.Material, Catalogue.carnet, Catalogue.regard
	local CY, PLAT, BO, NOIR, OS_ = Enum.PartType.Cylinder, Vector3.new(0, 0, 90), Enum.PartType.Ball, rgb(16, 12, 14), rgb(244, 236, 216)
	local function pattes(d, x, za, zb, l, h, couleur, bout) -- quatre pattes droites et leurs pieds ; rend leurs pivots
		for nom, z in { Avant = za, Arriere = zb } do
			d(nom, V(l, h, l), V(x, h / 2, z), couleur, M.Carpet) d(nom, V(l + 0.05, 0.12, l + 0.12), V(x, 0.06, z - 0.05), bout)
		end
		return { LeftAvant = V(-x, h, za), RightAvant = V(x, h, za), LeftArriere = V(-x, h, zb), RightArriere = V(x, h, zb) }
	end
	local B = Catalogue.BETES
	function B.faon() -- le fils du patron, en bonnet de nuit : il dort debout, et il a sa lanterne
		local l, p, d = carnet()
		local POIL, CLAIR, BLEU = rgb(158, 102, 62), rgb(238, 212, 176), rgb(62, 78, 148)
		p("Corps", V(0.72, 0.66, 1.2), V(0, 1.06, 0.2), POIL, M.Carpet) p("Corps", V(0.56, 0.14, 1), V(0, 0.7, 0.2), CLAIR, M.Carpet) p("Corps", V(0.4, 0.66, 0.4), V(0, 1.44, -0.42), POIL, M.Carpet, V(-14, 0, 0))
		for k, q in { { 0.2, -0.1 }, { -0.16, 0.16 }, { 0.14, 0.42 }, { -0.2, 0.62 }, { 0.02, 0.24 } } do
			p("Corps", V(0.13, 0.04, 0.13), V(q[1], 1.4, q[2]), CLAIR) d("Corps", V(0.04, 0.12, 0.12), V(0.37, 1.02 + k % 2 * 0.18, -0.2 + k * 0.18), CLAIR)
		end
		p("Tete", V(0.72, 0.62, 0.62), V(0, 1.96, -0.68), POIL, M.Carpet) p("Tete", V(0.42, 0.34, 0.4), V(0, 1.82, -1.12), CLAIR, M.Carpet) p("Tete", V(0.22, 0.16, 0.1), V(0, 1.9, -1.33), NOIR)
		d("Tete", V(0.5, 0.24, 0.12), V(0.56, 2.06, -0.56), POIL, M.Carpet, V(0, 0, -14)) d("Tete", V(0.34, 0.12, 0.05), V(0.56, 2.05, -0.64), rgb(240, 170, 150), nil, V(0, 0, -14))
		d("Tete", V(0.22, 0.05, 0.05), V(0.2, 1.98, -1.01), NOIR) d("Tete", V(0.06, 0.09, 0.05), V(0.3, 1.94, -1.01), NOIR) -- les yeux clos
		p("Tete", V(0.78, 0.22, 0.68), V(0, 2.32, -0.66), OS_, M.Carpet) p("Tete", V(0.62, 0.34, 0.54), V(0.02, 2.56, -0.62), BLEU, M.Fabric) p("Tete", V(0.44, 0.32, 0.4), V(0.12, 2.82, -0.5), BLEU, M.Fabric, V(20, 0, -24)) p("Tete", V(0.26, 0.4, 0.26), V(0.36, 2.9, -0.32), BLEU, M.Fabric, V(20, 0, -70)) p("Tete", V(0.28, 0.28, 0.28), V(0.6, 2.8, -0.26), OS_, M.Carpet, nil, BO)
		p("Tete", V(0.12, 0.06, 0.06), V(0.62, 2.5, -0.98), OS_, nil, V(0, 0, 20)) -- un premier ronflement
		p("Queue", V(0.26, 0.4, 0.2), V(0, 1.3, 0.88), CLAIR, M.Carpet, V(24, 0, 0))
		local pivots = pattes(d, 0.24, -0.24, 0.62, 0.2, 0.74, POIL, NOIR)
		pivots.Tete, pivots.Queue = V(0, 1.6, -0.46), V(0, 1.2, 0.8)
		return l, pivots
	end
	function B.chat() -- le chat de gouttière : une oreille mordue, un œil bandé, un grelot
		local l, p, d = carnet()
		local POIL, OMBRE, JAUNE = rgb(38, 36, 48), rgb(66, 62, 84), rgb(250, 208, 60)
		p("Corps", V(0.7, 0.62, 1.24), V(0, 0.82, 0.2), POIL, M.Carpet) p("Corps", V(0.5, 0.12, 1.04), V(0, 1.16, 0.22), OMBRE, M.Carpet) p("Corps", V(0.4, 0.34, 0.1), V(0, 0.76, -0.46), OS_, M.Carpet)
		p("Corps", V(0.76, 0.16, 0.2), V(0, 1.02, -0.4), rgb(206, 44, 50), M.Fabric) p("Corps", V(0.24, 0.24, 0.24), V(0, 0.84, -0.56), JAUNE, M.Metal, nil, BO)
		p("Tete", V(0.92, 0.74, 0.68), V(0, 1.44, -0.62), POIL, M.Carpet) p("Tete", V(0.42, 0.28, 0.2), V(0, 1.24, -0.98), OS_, M.Carpet) p("Tete", V(0.16, 0.1, 0.06), V(0, 1.36, -1.08), rgb(240, 150, 160)) d("Tete", V(0.06, 0.14, 0.04), V(0.1, 1.06, -1.04), OS_)
		p("Tete", V(0.3, 0.44, 0.16), V(-0.3, 1.94, -0.56), POIL, M.Carpet, V(0, 0, 12)) p("Tete", V(0.16, 0.24, 0.05), V(-0.3, 1.9, -0.65), rgb(240, 150, 160), nil, V(0, 0, 12)) p("Tete", V(0.3, 0.24, 0.16), V(0.3, 1.86, -0.56), POIL, M.Carpet, V(0, 0, -12)) p("Tete", V(0.12, 0.16, 0.15), V(0.4, 2, -0.56), POIL, M.Carpet, V(0, 0, -30))
		p("Tete", V(0.26, 0.26, 0.05), V(-0.22, 1.5, -0.97), JAUNE, M.Neon) p("Tete", V(0.08, 0.24, 0.05), V(-0.22, 1.5, -0.99), NOIR) p("Tete", V(0.32, 0.28, 0.06), V(0.22, 1.5, -0.97), rgb(22, 18, 24), M.Leather) p("Tete", V(0.98, 0.07, 0.72), V(0, 1.66, -0.62), rgb(22, 18, 24), M.Leather, V(0, 0, 14))
		for k = -1, 1, 2 do
			d("Tete", V(0.42, 0.025, 0.025), V(0.4, 1.26 + k * 0.05, -1.04), OS_, nil, V(0, 0, k * 10))
		end
		for k = 0, 5 do -- la queue en point d'interrogation
			p("Queue", V(0.2, 0.34, 0.2), V(0, 1.06 + k * 0.27, 0.92 + ({ 0, 0.12, 0.16, 0.1, -0.06, -0.26 })[k + 1]), k == 5 and OS_ or k % 2 == 0 and POIL or OMBRE, M.Carpet, V(({ 40, 20, 0, -24, -48, -80 })[k + 1], 0, 0))
		end
		local pivots = pattes(d, 0.24, -0.2, 0.62, 0.22, 0.52, POIL, OS_)
		pivots.Tete, pivots.Queue = V(0, 1.2, -0.34), V(0, 0.98, 0.8)
		return l, pivots
	end
	function B.crapaud() -- un prince, dit-il. La couronne est en capsules de bouteille
		local l, p, d = carnet()
		local VERT, CLAIR, VENTRE, OR = rgb(82, 146, 66), rgb(128, 190, 86), rgb(232, 224, 160), rgb(250, 196, 56)
		p("Corps", V(1.24, 0.6, 1.2), V(0, 0.5, 0.16), VERT, M.Slate) p("Corps", V(1.04, 0.34, 0.92), V(0, 0.94, 0.24), VERT, M.Slate) p("Corps", V(1.02, 0.4, 0.14), V(0, 0.42, -0.46), VENTRE)
		for k, q in { { 0.3, 0 }, { -0.34, 0.2 }, { 0.1, 0.5 }, { -0.1, -0.08 }, { 0.42, 0.42 } } do
			p("Corps", V(0.2, 0.12, 0.2), V(q[1], 1.13, q[2] + 0.1), CLAIR, nil, V(0, k * 30, 0))
		end
		p("Tete", V(1.3, 0.44, 0.74), V(0, 1.06, -0.46), VERT, M.Slate) p("Tete", V(1.34, 0.2, 0.72), V(0, 0.8, -0.5), VENTRE) p("Tete", V(1.14, 0.05, 0.05), V(0, 0.92, -0.86), rgb(48, 84, 40))
		d("Tete", V(0.44, 0.44, 0.44), V(0.4, 1.42, -0.5), CLAIR, nil, nil, BO) d("Tete", V(0.32, 0.3, 0.06), V(0.4, 1.44, -0.72), rgb(255, 206, 70), M.Neon) d("Tete", V(0.26, 0.1, 0.06), V(0.4, 1.44, -0.75), NOIR) d("Tete", V(0.05, 0.05, 0.04), V(0.13, 1.18, -0.85), NOIR)
		p("Tete", V(0.22, 0.6, 0.6), V(0, 1.42, -0.2), OR, M.Metal, PLAT, CY)
		for k = 0, 4 do
			local a = k * math.pi * 0.4
			p("Tete", V(0.16, 0.3, 0.1), V(math.sin(a) * 0.27, 1.62, -0.2 - math.cos(a) * 0.27), OR, M.Metal, V(0, -math.deg(a), 0)) p("Tete", V(0.09, 0.09, 0.09), V(math.sin(a) * 0.27, 1.8, -0.2 - math.cos(a) * 0.27), rgb(222, 44, 56), nil, nil, BO)
		end
		d("Avant", V(0.28, 0.44, 0.28), V(0.56, 0.24, -0.3), VERT) d("Avant", V(0.44, 0.1, 0.44), V(0.6, 0.05, -0.42), CLAIR) d("Arriere", V(0.4, 0.5, 0.74), V(0.68, 0.32, 0.5), VERT) d("Arriere", V(0.46, 0.1, 0.66), V(0.72, 0.05, 0.3), CLAIR)
		return l, { Tete = V(0, 0.9, -0.2), LeftAvant = V(-0.56, 0.4, -0.3), RightAvant = V(0.56, 0.4, -0.3), LeftArriere = V(-0.68, 0.4, 0.6), RightArriere = V(0.68, 0.4, 0.6) }
	end
	function B.poubelle() -- une petite poubelle vivante : le couvercle est sa mâchoire, elle a déjà mangé une chaussette
		local l, p, d = carnet()
		local TOLE, BORD, SOMBRE = rgb(132, 140, 148), rgb(94, 100, 110), rgb(34, 30, 36)
		p("Corps", V(1, 1.06, 1.06), V(0, 0.86, 0), TOLE, M.Metal, PLAT, CY)
		for _, y in { 0.42, 0.9, 1.34 } do
			p("Corps", V(0.1, 1.16, 1.16), V(0, y, 0), BORD, M.Metal, PLAT, CY)
		end
		p("Corps", V(0.06, 0.94, 0.94), V(0, 1.4, 0), SOMBRE, nil, PLAT, CY) d("Corps", V(0.12, 0.34, 0.12), V(0.62, 0.92, 0), BORD, M.Metal)
		for k = -2, 2 do -- les dents du bas, puis celles du couvercle
			p("Corps", V(0.15, 0.24, 0.1), V(k * 0.19, 1.48, -0.5 + math.abs(k) * 0.09), OS_, nil, V(0, k * 14, 0)) p("Tete", V(0.15, 0.22, 0.1), V(k * 0.19 + 0.09, 1.74, -0.6 + math.abs(k) * 0.08), OS_, nil, V(24, k * 14, 0))
		end
		p("Corps", V(0.34, 0.1, 0.6), V(0.1, 1.5, -0.44), rgb(224, 70, 90), nil, V(-16, 8, 0)) p("Corps", V(0.3, 0.42, 0.1), V(-0.36, 1.24, -0.56), rgb(110, 170, 214), M.Fabric, V(0, 0, 10)) p("Corps", V(0.31, 0.1, 0.11), V(-0.36, 1.3, -0.565), OS_, M.Fabric, V(0, 0, 10)) -- sa langue, la chaussette
		p("Tete", V(0.14, 1.26, 1.26), V(0, 1.98, -0.04), BORD, M.Metal, V(24, 0, 90), CY) p("Tete", V(0.16, 1, 1), V(0, 2.08, -0.02), TOLE, M.Metal, V(24, 0, 90), CY) p("Tete", V(0.44, 0.12, 0.14), V(0, 2.3, 0), BORD, M.Metal, V(24, 0, 0))
		d("Tete", V(0.4, 0.4, 0.4), V(0.27, 2.24, -0.34), OS_, nil, nil, BO) d("Tete", V(0.14, 0.18, 0.08), V(0.25, 2.24, -0.55), NOIR)
		d("Avant", V(0.2, 0.36, 0.2), V(0.28, 0.2, -0.04), SOMBRE) d("Avant", V(0.3, 0.14, 0.44), V(0.28, 0.07, -0.12), rgb(206, 50, 46), M.Rubber)
		return l, { Tete = V(0, 1.5, 0.5), LeftAvant = V(-0.28, 0.4, 0), RightAvant = V(0.28, 0.4, 0) }
	end
	function B.canard() -- le canard à lancer, évadé : bottes de pluie et bouée
		local l, p, d = carnet()
		local JAUNE, CLAIR, BEC = rgb(255, 208, 52), rgb(255, 230, 120), rgb(244, 126, 34)
		p("Corps", V(0.92, 0.66, 1.1), V(0, 0.86, 0.14), JAUNE) p("Corps", V(0.74, 0.2, 0.9), V(0, 1.24, 0.18), JAUNE)
		for k = 0, 7 do -- la bouée rayée
			local a = k * math.pi / 4
			p("Corps", V(0.62, 0.34, 0.32), V(math.sin(a) * 0.62, 0.86, 0.14 - math.cos(a) * 0.68), k % 2 == 0 and rgb(222, 48, 52) or OS_, nil, V(0, -math.deg(a), 0))
		end
		p("Tete", V(0.72, 0.68, 0.68), V(0, 1.72, -0.32), JAUNE) p("Tete", V(0.54, 0.14, 0.5), V(0, 2.1, -0.3), CLAIR) p("Tete", V(0.12, 0.3, 0.12), V(0, 2.28, -0.22), JAUNE, nil, V(24, 0, 0))
		p("Tete", V(0.5, 0.13, 0.42), V(0, 1.64, -0.82), BEC) p("Tete", V(0.44, 0.09, 0.32), V(0, 1.52, -0.78), BEC:Lerp(NOIR, 0.2))
		regard(p, d, 0.2, 1.84, -0.68, 0.15)
		d("Aile", V(0.14, 0.42, 0.7), V(0.52, 1.14, 0.24), CLAIR, nil, V(10, 0, 8)) p("Queue", V(0.4, 0.3, 0.34), V(0, 1.16, 0.78), CLAIR, nil, V(34, 0, 0))
		d("Avant", V(0.14, 0.3, 0.14), V(0.24, 0.42, 0.06), BEC) d("Avant", V(0.32, 0.34, 0.32), V(0.24, 0.19, 0.04), rgb(52, 120, 200), M.Rubber) d("Avant", V(0.34, 0.14, 0.52), V(0.24, 0.07, -0.06), rgb(52, 120, 200), M.Rubber)
		return l, { Tete = V(0, 1.36, -0.2), Queue = V(0, 1.1, 0.64), LeftAile = V(-0.5, 1.32, 0.2), RightAile = V(0.5, 1.32, 0.2), LeftAvant = V(-0.24, 0.56, 0.06), RightAvant = V(0.24, 0.56, 0.06) }
	end
	function B.renardeau() -- roulé dans une couverture trop longue
		local l, p, d = carnet()
		local ROUX, BLANC, BRUN = rgb(232, 118, 40), rgb(255, 246, 232), rgb(58, 36, 32)
		p("Corps", V(0.74, 0.62, 1.1), V(0, 0.78, 0.2), ROUX, M.Carpet) p("Corps", V(0.44, 0.44, 0.12), V(0, 0.8, -0.38), BLANC, M.Carpet)
		p("Tete", V(0.94, 0.72, 0.66), V(0, 1.36, -0.56), ROUX, M.Carpet) p("Tete", V(0.4, 0.3, 0.42), V(0, 1.18, -1), BLANC, M.Carpet) p("Tete", V(0.36, 0.1, 0.42), V(0, 1.36, -1), ROUX, M.Carpet) p("Tete", V(0.18, 0.14, 0.08), V(0, 1.34, -1.22), BRUN) d("Tete", V(0.26, 0.4, 0.4), V(0.44, 1.2, -0.66), BLANC, M.Carpet, V(0, 0, -16))
		for k = 0, 2 do -- de très grandes oreilles
			d("Tete", V(0.46 - k * 0.13, 0.28, 0.18), V(0.32 + k * 0.05, 1.82 + k * 0.26, -0.48), k == 2 and BRUN or ROUX, M.Carpet, V(0, 0, -8))
		end
		d("Tete", V(0.24, 0.4, 0.05), V(0.34, 1.9, -0.59), BLANC, M.Carpet, V(0, 0, -8)) regard(p, d, 0.23, 1.44, -0.9, 0.16)
		for k, t in { 0.4, 0.58, 0.7, 0.62, 0.36 } do
			p("Queue", V(t, t, 0.34), V(0, 0.9 + k * 0.1, 0.78 + k * 0.3), k > 3 and BLANC or ROUX, M.Carpet, V(-k * 5, 0, 0))
		end
		local pivots = pattes(d, 0.24, -0.16, 0.56, 0.22, 0.5, BRUN, BRUN)
		pivots.Tete, pivots.Queue = V(0, 1.1, -0.34), V(0, 0.9, 0.74)
		return l, pivots
	end
	function B.chouette() -- elle a volé les lunettes du professeur
		local l, p, d = carnet()
		local PLUME, CLAIR, BEC = rgb(120, 88, 64), rgb(226, 204, 168), rgb(246, 166, 44)
		p("Corps", V(0.9, 1.06, 0.8), V(0, 0.9, 0.1), PLUME, M.Carpet) p("Corps", V(0.66, 0.8, 0.12), V(0, 0.84, -0.32), CLAIR, M.Carpet)
		for k = 0, 2 do
			for q = -1, 1 do
				p("Corps", V(0.13, 0.1, 0.05), V(q * 0.19 + k % 2 * 0.08, 0.62 + k * 0.2, -0.39), PLUME, nil, V(0, 0, 45))
			end
		end
		p("Tete", V(1.06, 0.8, 0.82), V(0, 1.74, 0.02), PLUME, M.Carpet) d("Tete", V(0.14, 0.52, 0.52), V(0.25, 1.78, -0.4), CLAIR, nil, V(0, 90, 0), CY) d("Tete", V(0.16, 0.36, 0.36), V(0.25, 1.78, -0.42), rgb(255, 206, 60), M.Neon, V(0, 90, 0), CY) d("Tete", V(0.18, 0.2, 0.2), V(0.25, 1.78, -0.43), NOIR, nil, V(0, 90, 0), CY)
		for k = 0, 7 do -- les montures rondes
			local a = k * math.pi / 4
			d("Tete", V(0.25, 0.06, 0.08), V(0.25 + math.cos(a) * 0.28, 1.78 + math.sin(a) * 0.28, -0.5), rgb(30, 26, 30), nil, V(0, 0, math.deg(a) + 90))
		end
		p("Tete", V(0.16, 0.24, 0.16), V(0, 1.6, -0.46), BEC, nil, V(-16, 0, 0)) d("Tete", V(0.2, 0.4, 0.2), V(0.4, 2.22, 0), PLUME, M.Carpet, V(0, 0, -26)) d("Tete", V(0.4, 0.1, 0.08), V(0.24, 2.1, -0.4), PLUME:Lerp(NOIR, 0.4), M.Carpet, V(0, 0, 16))
		d("Aile", V(0.16, 0.9, 0.62), V(0.52, 0.94, 0.12), PLUME:Lerp(NOIR, 0.2), M.Carpet) d("Aile", V(0.14, 0.4, 0.4), V(0.53, 0.44, 0.24), CLAIR, M.Carpet) p("Queue", V(0.5, 0.5, 0.14), V(0, 0.42, 0.52), PLUME:Lerp(NOIR, 0.2), M.Carpet, V(-24, 0, 0)) d("Corps", V(0.24, 0.14, 0.34), V(0.2, 0.32, -0.12), BEC)
		return l, { Tete = V(0, 1.4, 0.04), Queue = V(0, 0.6, 0.44), LeftAile = V(-0.48, 1.34, 0.1), RightAile = V(0.48, 1.34, 0.1) }, 1.9
	end
	function B.souris() -- une chauve-souris qui a peur du noir : elle tient une veilleuse
		local l, p, d = carnet()
		local POIL, AILE, ROSE = rgb(74, 58, 96), rgb(116, 78, 150), rgb(240, 158, 178)
		p("Corps", V(0.66, 0.7, 0.6), V(0, 0.9, 0.06), POIL, M.Carpet) p("Corps", V(0.44, 0.46, 0.1), V(0, 0.86, -0.26), rgb(150, 126, 176), M.Carpet)
		p("Tete", V(0.84, 0.7, 0.68), V(0, 1.5, -0.04), POIL, M.Carpet) p("Tete", V(0.24, 0.16, 0.08), V(0, 1.42, -0.4), ROSE) d("Tete", V(0.09, 0.16, 0.05), V(0.12, 1.22, -0.39), OS_) d("Tete", V(0.36, 0.62, 0.12), V(0.34, 2.02, 0), POIL, M.Carpet, V(0, 0, -16)) d("Tete", V(0.2, 0.42, 0.05), V(0.34, 1.98, -0.08), ROSE, nil, V(0, 0, -16)) regard(p, d, 0.22, 1.6, -0.39, 0.19)
		for k, h in { 0.86, 0.7, 0.46 } do -- la voilure, en trois panneaux
			d("Aile", V(0.44, h, 0.06), V(0.14 + k * 0.42, 1.08 - (0.86 - h) * 0.2, 0.14), k % 2 == 1 and AILE or AILE:Lerp(POIL, 0.35), M.Fabric) d("Aile", V(0.46, 0.09, 0.12), V(0.14 + k * 0.42, 1.52 - (0.86 - h) * 0.6, 0.14), POIL, nil, V(0, 0, -k * 5))
		end
		d("Corps", V(0.1, 0.26, 0.1), V(0.14, 0.46, 0), POIL) p("Corps", V(0.4, 0.07, 0.07), V(0, 0.34, -0.04), rgb(60, 56, 62), M.Metal) p("Corps", V(0.34, 0.36, 0.34), V(0, 0.08, -0.04), rgb(255, 214, 110), M.Neon) p("Corps", V(0.42, 0.1, 0.42), V(0, 0.28, -0.04), rgb(60, 56, 62), M.Metal) p("Corps", V(0.42, 0.08, 0.42), V(0, -0.12, -0.04), rgb(60, 56, 62), M.Metal)
		return l, { Tete = V(0, 1.24, 0), LeftAile = V(-0.3, 1.3, 0.14), RightAile = V(0.3, 1.3, 0.14) }, 2.3
	end
	function B.fantome() -- un drap, un nœud papillon, et un pied de biche qu'il ne sait pas tenir
		local l, p, d = carnet()
		local DRAP, OMBRE = rgb(238, 242, 255), rgb(196, 206, 236)
		p("Corps", V(1.1, 1.1, 1.1), V(0, 1.3, 0), DRAP, nil, nil, BO) p("Corps", V(1.06, 0.8, 1), V(0, 0.92, 0), DRAP)
		for k = -1, 1 do -- l'ourlet, plus bas une fois sur deux
			for _, z in { -0.36, 0.36 } do
				p("Queue", V(0.35, 0.36 + k % 2 * 0.2, 0.3), V(k * 0.35, 0.42 - k % 2 * 0.08, z), k % 2 == 0 and OMBRE or DRAP)
			end
		end
		d("Corps", V(0.2, 0.34, 0.06), V(0.22, 1.42, -0.53), NOIR) d("Corps", V(0.07, 0.1, 0.04), V(0.26, 1.5, -0.57), Color3.new(1, 1, 1)) p("Corps", V(0.2, 0.18, 0.06), V(0, 1.12, -0.53), NOIR) d("Corps", V(0.16, 0.08, 0.05), V(0.38, 1.2, -0.51), rgb(255, 170, 190))
		d("Corps", V(0.3, 0.28, 0.12), V(0.2, 0.86, -0.54), rgb(206, 40, 56), M.Fabric, V(0, 0, 16)) p("Corps", V(0.14, 0.18, 0.16), V(0, 0.86, -0.56), rgb(150, 26, 42), M.Fabric)
		d("Aile", V(0.42, 0.26, 0.26), V(0.66, 1.06, -0.12), DRAP, nil, V(0, 14, -14)) p("RightAile", V(0.11, 1.3, 0.11), V(0.92, 1.3, -0.24), rgb(70, 74, 84), M.Metal, V(0, 0, -12)) p("RightAile", V(0.36, 0.11, 0.11), V(0.92, 1.94, -0.24), rgb(70, 74, 84), M.Metal, V(0, 0, 24))
		return l, { Queue = V(0, 0.6, 0), LeftAile = V(-0.5, 1.06, -0.1), RightAile = V(0.5, 1.06, -0.1) }, 1.2
	end
	function B.aspirateur() -- un robot aspirateur reprogrammé : deux yeux à l'écran, un chat en peluche dessus
		local l, p, d = carnet()
		local COQUE, SOMBRE, CYAN = rgb(232, 234, 240), rgb(40, 42, 52), rgb(80, 232, 255)
		p("Corps", V(0.4, 1.7, 1.7), V(0, 0.34, 0), COQUE, nil, PLAT, CY) p("Corps", V(0.16, 1.78, 1.78), V(0, 0.24, 0), SOMBRE, nil, PLAT, CY) p("Corps", V(0.08, 1.2, 1.2), V(0, 0.56, 0), SOMBRE, nil, PLAT, CY) p("Corps", V(0.1, 0.4, 0.4), V(0, 0.6, 0.4), CYAN, M.Neon, PLAT, CY)
		p("Tete", V(0.98, 0.62, 0.2), V(0, 0.94, -0.46), SOMBRE, nil, V(-10, 0, 0)) d("Tete", V(0.18, 0.28, 0.06), V(0.22, 0.98, -0.58), CYAN, M.Neon, V(-10, 0, 0)) p("Tete", V(0.3, 0.06, 0.06), V(0, 0.78, -0.56), CYAN, M.Neon, V(-10, 0, 0)) p("Tete", V(0.05, 0.5, 0.05), V(0.38, 1.44, -0.4), SOMBRE) p("Tete", V(0.16, 0.16, 0.16), V(0.38, 1.72, -0.4), rgb(255, 64, 70), M.Neon, nil, BO)
		for k = 0, 2 do -- les brosses balaient devant
			d("Avant", V(0.5, 0.05, 0.08), V(0.66, 0.06, -0.62), rgb(250, 190, 60), nil, V(0, k * 60, 0))
		end
		p("Queue", V(0.12, 0.12, 0.9), V(0, 0.4, 1.1), SOMBRE, M.Rubber) p("Queue", V(0.3, 0.24, 0.3), V(0, 0.4, 1.6), COQUE) d("Queue", V(0.06, 0.06, 0.2), V(0.08, 0.4, 1.82), rgb(214, 170, 70), M.Metal)
		return l, { Tete = V(0, 0.6, -0.4), Queue = V(0, 0.4, 0.7), LeftAvant = V(-0.66, 0.06, -0.62), RightAvant = V(0.66, 0.06, -0.62), brosses = true }
	end
end

---------------------------------------------------------------- L'anglais. Le jeu s'écrit en français ; chaque texte affiché passe par ici. Une ligne : français|anglais. {n} : un nombre ; {autre} : n'importe quoi, traduit à son tour.

local MOTS = CONFIG.Mots -- au bas de Config
local exacts, capitales, modeles, faits = {}, {}, {}, {}
for ligne in MOTS:gmatch("[^\n]+") do
	local fr, en = ligne:match("^(.-)|(.*)$")
	if fr:find("{", 1, true) then
		local noms = {}
		local motif = fr:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0"):gsub("{(%a+)}", function(nom)
			table.insert(noms, nom)
			return nom == "n" and "([%d ]+)" or "(.-)"
		end)
		table.insert(modeles, { "^" .. motif .. "$", en, noms, #fr })
	else
		exacts[fr], capitales[fr:upper()] = en, en:upper()
	end
end
table.sort(modeles, function(a, b) -- le plus précis d'abord
	return a[4] > b[4]
end)
local traduire
local function chercher(t)
	if exacts[t] or capitales[t] then
		return exacts[t] or capitales[t]
	end
	for _, m in modeles do
		local pris = { t:match(m[1]) }
		if pris[1] then
			local valeurs = {}
			for k, nom in m[3] do
				valeurs[nom] = traduire(pris[k])
			end
			return (m[2]:gsub("{(%a+)}", valeurs))
		end
	end
	for _, sep in { "\n", "  •  ", ". ", " : ", ", " } do -- un texte composé : morceau par morceau
		local a, b = t:find(sep, 1, true)
		if a and a > 1 and b < #t then
			local debut, suite = t:sub(1, a - 1), t:sub(b + 1)
			local x, y = traduire(debut), traduire(suite)
			if x ~= debut or y ~= suite then
				return x .. (sep == " : " and ": " or sep) .. y
			end
		end
	end
	return nil
end
function traduire(t)
	local avant, coeur, apres = t:match("^(%s*)(.-)(%s*)$")
	if not coeur:find("%a") then
		return t
	end
	if faits[coeur] == nil then
		faits[coeur] = chercher(coeur) or false
	end
	return faits[coeur] and avant .. faits[coeur] .. apres or t
end
UI.traduire = traduire
UI.sources = setmetatable({}, { __mode = "k" }) -- [étiquette] = { texte français, texte affiché }
local function afficher(x)
	local e = UI.sources[x]
	local t = UI.langue == "en" and traduire(e[1]) or e[1]
	e[2] = t
	if x.Text ~= t then
		x.Text = t
	end
end
local function suivre(x)
	if not (x:IsA("TextLabel") or x:IsA("TextButton")) or UI.sources[x] then
		return
	end
	UI.sources[x] = { x.Text, x.Text }
	x:GetPropertyChangedSignal("Text"):Connect(function()
		local e = UI.sources[x]
		if x.Text ~= e[2] then -- le jeu vient d'écrire : on garde le français de côté
			e[1] = x.Text
			afficher(x)
		end
	end)
	afficher(x)
end
UI.suivre = suivre
-- Le texte français d'une étiquette, pour les scripts qui la relisent.
function UI.lu(x)
	return UI.sources[x] and x.Text == UI.sources[x][2] and UI.sources[x][1] or x.Text
end
-- `langue` : « fr », « en », ou rien pour suivre le compte Roblox.
function UI.parler(langue)
	local ok, locale = pcall(function()
		return game:GetService("LocalizationService").RobloxLocaleId
	end)
	local avant = UI.langue
	UI.langue = (langue == "fr" or langue == "en") and langue or ok and type(locale) == "string" and locale:sub(1, 2) == "fr" and "fr" or "en"
	if avant == nil then
		for _, lieu in { Players.LocalPlayer:WaitForChild("PlayerGui"), workspace } do
			lieu.DescendantAdded:Connect(suivre)
			for _, x in lieu:GetDescendants() do
				suivre(x)
			end
		end
	elseif avant ~= UI.langue then
		for x in UI.sources do
			afficher(x)
		end
	end
end

do
	local C, V, M = Catalogue, Vector3.new, Enum.Material
	local carnet = Catalogue.carnet
	-- Les lieux en miniature, pour la page JOUER. Façade vers -Z, comme les véhicules.
	do
		local BOIS, OMBRE, FENETRE, NEIGE = rgb(112, 72, 46), rgb(58, 38, 34), rgb(255, 200, 96), rgb(232, 238, 248)
		local CY, TORD = Enum.PartType.Cylinder, V(0, 0, 90)
		local function sapin(p, x, z, h, couleur, neige)
			p("", V(0.24, 0.7, 0.24), V(x, 0.35, z), OMBRE)
			for k = 0, 2 do
				p("", V(1.5 - k * 0.42, h / 3, 1.5 - k * 0.42), V(x, 0.6 + h * (k + 0.5) / 3, z), couleur)
				p("", V(1.52 - k * 0.42, 0.09, 1.52 - k * 0.42), V(x, 0.62 + h * (k + 1) / 3, z), neige or couleur)
			end
		end
		local function toit(p, x, y, z, l, prof, haut, couleur, penche) -- quatre marches de moins en moins larges
			for k = 0, 3 do
				p("", V(l, haut / 4 + 0.02, prof * (1 - k * 0.24)), V(x, y + haut * (k + 0.5) / 4, z), couleur, nil, penche)
			end
		end
		function C.Miniatures.hasard() -- un point d'interrogation en cubes, sur son socle
			local l, p = carnet()
			for y, rang in { ".###.", "#...#", "....#", "..##.", "..#..", ".....", "..#.." } do
				for x = 1, 5 do
					if rang:sub(x, x) == "#" then
						p("", V(0.92, 0.92, 0.92), V(3 - x, 8 - y, 0), rgb(255, 178, 40))
					end
				end
			end
			p("", V(6.4, 0.5, 3), V(0, 0, 0), rgb(70, 46, 36))
			p("", V(5.6, 0.3, 2.4), V(0, 0.36, 0), rgb(96, 64, 46))
			return l
		end
		function C.Miniatures.manoir() -- deux tours, un perron, toutes les lampes allumées
			local l, p, d = carnet()
			p("", V(9.4, 0.4, 7), V(0, -0.2, 0), rgb(52, 84, 58))
			p("", V(1.2, 0.06, 2.4), V(0, 0.03, -2.4), rgb(120, 112, 112))
			p("", V(5, 2.8, 3), V(0, 1.4, 0.4), rgb(150, 98, 66))
			toit(p, 0, 2.8, 0.4, 5.4, 3.5, 1.5, rgb(74, 48, 62))
			d("", V(1.5, 4, 1.5), V(2.7, 2, -0.8), rgb(134, 86, 60))
			for k = 0, 2 do
				d("", V(1.8 - k * 0.55, 0.5, 1.8 - k * 0.55), V(2.7, 4.25 + k * 0.5, -0.8), rgb(86, 56, 72))
			end
			d("", V(0.7, 0.9, 0.1), V(2.7, 3, -1.56), FENETRE, M.Neon)
			d("", V(0.7, 0.9, 0.1), V(2.7, 1.3, -1.56), FENETRE, M.Neon)
			d("", V(0.6, 0.8, 0.1), V(1.35, 1.7, -1.12), FENETRE, M.Neon)
			p("", V(0.9, 1.5, 0.12), V(0, 0.8, -1.14), rgb(66, 34, 34))
			p("", V(1.9, 0.18, 0.9), V(0, 1.75, -1.5), rgb(74, 48, 62))
			d("", V(0.14, 1.7, 0.14), V(0.8, 0.85, -1.8), rgb(222, 206, 186))
			d("", V(1.5, 0.7, 0.6), V(3.6, 0.35, -2.9), rgb(44, 96, 58))
			d("", V(0.9, 0.7, 0.6), V(1.6, 0.35, -2.9), rgb(44, 96, 58))
			return l
		end
		function C.Miniatures.chateau() -- herse levée, tours rondes, vitraux et bannières
			local l, p, d = carnet()
			local PIERRE, SOMBRE = rgb(126, 124, 140), rgb(92, 90, 108)
			p("", V(9.4, 0.4, 7), V(0, -0.2, 0), rgb(46, 58, 58))
			p("", V(9.4, 0.08, 1.1), V(0, 0.02, -2.5), rgb(38, 66, 104))
			p("", V(1.6, 0.16, 2.4), V(0, 0.1, -2.4), BOIS)
			p("", V(5.4, 2.9, 3), V(0, 1.45, 0.6), PIERRE)
			p("", V(2.4, 5.4, 2), V(0, 2.7, 1), SOMBRE)
			d("", V(4.2, 1.7, 1.7), V(2.9, 2.1, -0.6), PIERRE, nil, TORD, CY)
			d("", V(0.4, 2, 2), V(2.9, 4.3, -0.6), SOMBRE, nil, TORD, CY)
			for k = 0, 2 do
				d("", V(0.5, 0.45, 0.5), V(2.2 + k * 0.7, 4.7, -1.2), PIERRE)
				p("", V(0.5, 0.45, 0.5), V((k - 1) * 0.85, 5.6, 0.2), PIERRE)
				d("", V(0.42, 0.4, 0.4), V(0.55 + k * 0.62, 3.1, -0.75), SOMBRE)
			end
			p("", V(1.4, 1.9, 0.12), V(0, 0.95, -0.95), rgb(16, 14, 22))
			for k = -1, 1 do
				p("", V(0.1, 0.8, 0.12), V(k * 0.4, 1.5, -1.02), rgb(70, 66, 78))
			end
			d("", V(0.55, 1.2, 0.1), V(1.35, 1.75, -0.94), rgb(168, 92, 255), M.Neon)
			p("", V(0.8, 0.8, 0.1), V(0, 4.3, -0.04), rgb(255, 120, 90), M.Neon, V(0, 0, 45))
			d("", V(0.7, 1.7, 0.1), V(2.9, 2.6, -1.5), rgb(158, 24, 36))
			return l
		end
		function C.Miniatures.backrooms() -- deux murs jaunes, un poteau, des néons, une sortie qui n'en est pas une
			local l, p = carnet()
			local JAUNE, PLINTHE, MOQUETTE = rgb(214, 190, 98), rgb(176, 152, 74), rgb(150, 128, 72)
			p("", V(9.4, 0.4, 7), V(0, -0.2, 0), MOQUETTE)
			p("", V(9.4, 4.8, 0.4), V(0, 2.4, 3.3), JAUNE)
			p("", V(0.4, 4.8, 6.6), V(4.5, 2.4, 0), rgb(196, 172, 84))
			p("", V(9, 0.3, 0.1), V(-0.2, 0.15, 3.06), PLINTHE)
			p("", V(3, 4.8, 0.4), V(-3.2, 2.4, 0.6), rgb(204, 180, 90))
			p("", V(1, 4.8, 1), V(2.9, 2.4, 0.2), JAUNE)
			p("", V(1.1, 0.3, 1.1), V(2.9, 0.15, 0.2), PLINTHE)
			p("", V(1.3, 2.6, 0.1), V(0.5, 1.3, 3.06), rgb(24, 22, 18))
			p("", V(1.4, 0.55, 0.14), V(0.5, 3.15, 3.02), rgb(70, 220, 110), M.Neon)
			for k = -1, 1 do
				p("", V(1.7, 0.12, 0.7), V(k * 2.9 - 0.2, 4.85, -1 + k * k * 1.4), rgb(255, 250, 220), M.Neon)
			end
			return l
		end
	end
end

return UI
