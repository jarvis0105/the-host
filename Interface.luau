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
-- Une seule police partout, haute et étroite, d'après les planches du créateur (27 décembre 2026) : grasse pour titrer et cliquer, moyenne pour lire.
UI.HUD = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.SemiBold)
UI.TITRE, UI.GRAS, UI.BANDE = UI.HUD, UI.HUD, UI.HUD
UI.CORPS = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Medium)
UI.EPAIS = Font.new("rbxasset://fonts/families/Oswald.json", Enum.FontWeight.Bold) -- sur les boutons
-- Les boutons, une couleur par usage : vert pour acheter ou agir, jaune pour obtenir plus, bleu pour une action à part, rouge pour fermer ou quitter, ardoise pour tout le reste.
UI.V = { VERT = rgb(44, 112, 74), JAUNE = rgb(176, 124, 44), BLEU = rgb(58, 84, 124), ROUGE = rgb(140, 36, 36) } -- des teintes éteintes : un jeu d'horreur, pas un jouet
for _, nom in { "ORANGE", "VIOLET", "ROSE", "CYAN", "GRIS", "SARCELLE" } do
	UI.V[nom] = rgb(48, 47, 56)
end
-- Une ardoise à peine violette, en trois profondeurs (fond, carte, survol). L'ambre dit ce qui est choisi et ce que valent les choses.
UI.P = { TEXTE = rgb(248, 247, 250), DOUX = rgb(176, 174, 190), AMBRE = rgb(222, 172, 88), VERT = rgb(116, 190, 142), ROUGE = rgb(222, 84, 72), FOND = rgb(20, 20, 24), CARTE = rgb(33, 32, 38), SURVOL = rgb(66, 63, 82), NOIR = rgb(9, 9, 13) }
UI.H = { OS = rgb(239, 230, 210), CENDRE = rgb(163, 155, 140), ETEINT = rgb(98, 92, 84), CHARBON = rgb(16, 19, 26), JAUNE = rgb(222, 168, 78), ROUGE = rgb(206, 58, 48), CARTON = rgb(214, 176, 124), FEUTRE = rgb(62, 40, 24), VERT = rgb(126, 211, 98) }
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
-- L'image d'une partie : la lumière du lieu, sa brume, un grain de pellicule, et les néons en fin de vie. `lieu` est nil au hall.
local Lighting = game:GetService("Lighting")
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local NOIR, hasard = rgb(15, 16, 25), Random.new()
local etalonnage, grain, voile, enCours, anime
local function ambianceDe(lieu) -- l'architecture tirée au sort a parfois sa propre lumière
	local p = game:GetService("ReplicatedStorage"):FindFirstChild("PartieEnCours")
	local plan = p and p:GetAttribute("Plan") or ""
	return CONFIG.Plans[plan] and CONFIG.Plans[plan].lieu == lieu and CONFIG.Ambiances[plan] or CONFIG.Ambiances[lieu or ""] or CONFIG.Ambiances.manoir
end
UI.clarte = 0 -- Paramètres, Luminosité : 0 sombre, 1, 2
function UI.penombre(lieu, noir) -- on lit toute la pièce : le raton n'a pas de lampe ; courant coupé, on devine encore les murs
	return (noir and NOIR or ambianceDe(lieu).ambiante):Lerp(rgb(170, 170, 180), UI.clarte * 0.12)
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
		if p:GetAttribute("Coupure") then -- au bout d'un couloir : coupé net, deux sursauts, puis plus rien une seconde
			local c = (t + k * 5.7) % 13
			allume = not UI.secousses or c > 1.6 or c > 0.25 and c < 0.4 or c > 0.6 and c < 0.7
			local s = p:FindFirstChild("Bourdon")
			if s then
				s.Volume = allume and 0.4 or 0
			end
		end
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
	local a = lieu and ambianceDe(lieu)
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
		etalonnage.Brightness = UI.clarte * 0.03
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
function UI.eclaircir(v)
	UI.clarte = v
	if enCours then
		UI.ambiance(enCours)
		Lighting.Ambient = UI.penombre(enCours)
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
-- Le plongeon : une poussée à plat devant soi, et la vue qui bascule. Le corps, chez tout le monde, joue la pose « plonge » (CONFIG.Poses).
function UI.plonger(h, sens)
	local D = CONFIG.Plongeon
	local prise, elan = Instance.new("Attachment"), Instance.new("LinearVelocity")
	prise.Parent = h
	elan.Attachment0, elan.RelativeTo, elan.VectorVelocity = prise, Enum.ActuatorRelativeTo.World, sens * D.vitesse
	elan.ForceLimitsEnabled, elan.ForceLimitMode, elan.MaxAxesForce = true, Enum.ForceLimitMode.PerAxis, Vector3.new(60000, 0, 60000) -- la chute reste libre
	h.AssemblyLinearVelocity = Vector3.new(h.AssemblyLinearVelocity.X, D.monte, h.AssemblyLinearVelocity.Z)
	elan.Parent = h
	local humain = h.Parent:FindFirstChildOfClass("Humanoid")
	task.spawn(function() -- il glisse sur le ventre, reste un instant par terre, puis se relève
		task.wait(D.duree)
		local t0, t = os.clock(), 0
		if humain then
			humain:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
		end
		while t < D.glisse + D.sol and h.Parent and not h.Anchored do
			t = os.clock() - t0
			elan.VectorVelocity = sens * D.vitesse * math.max(1 - t / D.glisse, 0) ^ 2
			task.wait()
		end
		elan:Destroy()
		prise:Destroy()
		if humain then
			humain:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
		end
	end)
	task.delay(D.duree - 0.06, UI.son, 9113804436, 0.35, 2.2) -- le ventre touche le sol
	UI.son(9120742710, 0.5, 1.3) -- l'air siffle
	if not UI.secousses then
		return
	end
	local debut, R = os.clock(), game:GetService("RunService")
	R:BindToRenderStep("Plongeon", Enum.RenderPriority.Camera.Value + 4, function() -- la visée ne bouge pas : seule l'image bascule
		local t = os.clock() - debut
		local bas = D.duree + D.glisse + D.sol
		if t > bas + 0.4 then
			R:UnbindFromRenderStep("Plongeon")
			return
		end
		local k = math.min(t / 0.3, 1) * math.clamp((bas + 0.4 - t) / 0.4, 0, 1) -- on descend au ras du sol, on y reste, on remonte
		k = k * k * (3 - 2 * k)
		local coup = math.max(1 - math.abs(t - D.duree) / 0.16, 0) -- le choc
		camera.CFrame = CFrame.new(0, -2.9 * k - 0.25 * coup, 0) * camera.CFrame * CFrame.Angles(-0.07 * coup, 0, 0.09 * k + 0.03 * coup)
	end)
end
-- Après le jumpscare : le vide, puis la voix du chasseur dans le noir. Rien à lire, rien à choisir ; le serveur le relève tout seul, ou il devient spectateur.
function UI.adieu()
	local parole = (CONFIG.Paroles[UI.traqueur()] or CONFIG.Paroles.cerf).fin
	task.delay(0.8, function() -- après le silence, par-dessus l'écran de mort
		if parole > 0 then
			UI.son(parole, 2.6)
		end
	end)
	task.wait(0.35) -- un noir bref, rien de plus
end
-- Quelqu'un vient d'y passer : son cri à lui, plein et net tout près, sourd et noyé d'écho à l'autre bout de la maison. Puis le chasseur en rit, ou s'en veut.
function UI.mort(position, classe, qui)
	local loin = math.clamp(((position or camera.CFrame.Position) - camera.CFrame.Position).Magnitude / 150, 0, 1)
	local function crier(son, volume, apres)
		local id, vitesse = type(son) == "table" and son[1] or son, type(son) == "table" and son[3] or 1
		volume *= type(son) == "table" and son[2] or 1
		if (id or 0) == 0 then
			return
		end
		task.delay(apres, function()
			local s = UI.son(id, volume * (1 - loin * 0.55), vitesse * (0.96 + math.random() * 0.08))
			local mur, echo = Instance.new("EqualizerSoundEffect"), Instance.new("ReverbSoundEffect")
			mur.HighGain, mur.MidGain, mur.LowGain, mur.Parent = -30 * loin, -9 * loin, 0, s
			echo.DecayTime, echo.WetLevel, echo.DryLevel, echo.Parent = 1 + loin * 3, -14 + loin * 12, -loin * 5, s
		end)
	end
	crier((CONFIG.Cris[classe] or CONFIG.Cris.Carry).mort, 1.1, 0)
	crier((CONFIG.Paroles[qui] or CONFIG.Paroles.cerf).rire, 1.1, 2.1)
end
-- Le résultat d'une partie, ou le cadeau du jour : une carte en bas de l'écran, sept secondes, par-dessus la fête ou le hall. Elle ne bloque rien.
-- d : gains, titre, butin, surnom, nuits, battu, fete (elle se joue derrière : la carte descend tout en bas). rang : { texte, part, promu }, demandé au serveur quand la carte est déjà là.
-- La fin d'une partie, en grand (planche du créateur, 27 décembre 2026) : qui a gagné, combien ont été pris, ce que tu gagnes. Pendant la fête, posé sur le film ; sinon, plein écran. Un clic le passe.
function UI.victoire(d, rang)
	local P, gui, V2 = UI.P, UI.ecran("Resultat", 22, true), Vector2.new
	UI.adapter(gui, 0.6)
	UI.resultatA = os.clock()
	local fond = UI.cadre(gui, { Classe = "TextButton", Text = "", AutoButtonColor = false, Modal = not d.fete, Selectable = false, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(2, 2), BackgroundColor3 = Color3.fromRGB(5, 4, 7), BackgroundTransparency = d.fete and 1 or 0 })
	local teinte = d.voleurs and rgb(255, 190, 62) or rgb(222, 30, 34)
	if not d.fete then
		local r = UI.image(gui, "rayons", UDim2.fromOffset(1250, 1250), UDim2.new(0.5, 0, 0.5, 120), nil, teinte)
		if r then
			r.ImageTransparency = 0.35
			UI.animer(r, 9, { Rotation = 24 }, Enum.EasingStyle.Linear)
		end
		local t = UI.image(gui, d.voleurs and "tete_content" or "tete_" .. d.qui, UDim2.new(0, 700, 0.68, 0), UDim2.new(0.5, 0, 1, 90), V2(0.5, 1))
		if t then
			UI.animer(t, 0.7, { Position = UDim2.new(0.5, 0, 1, 10) }, Enum.EasingStyle.Quint)
		end
	end
	local haut = UI.cadre(gui, { AnchorPoint = V2(0.5, 0), Position = UDim2.new(0.5, 0, 0, d.fete and 92 or 40), Size = UDim2.fromOffset(1100, 180), BackgroundTransparency = 1 })
	local e = Instance.new("UIScale")
	e.Scale, e.Parent = 1.5, haut
	UI.animer(e, 0.35, { Scale = d.fete and 0.8 or 1 }, Enum.EasingStyle.Back)
	UI.haut(UI.graver(UI.texte(haut, d.voleurs and "Les voleurs ont tenu" or "Le chasseur a gagné", UDim2.fromOffset(1100, 96), UDim2.new(), 84), 4)).TextColor3 = d.voleurs and P.AMBRE or rgb(255, 44, 44)
	UI.graver(UI.texte(haut, d.titre, UDim2.fromOffset(1100, 34), UDim2.fromOffset(0, d.voleurs and 106 or 142), 28), 2)
	if not d.voleurs then
		UI.graver(UI.texte(haut, d.chasseur, UDim2.fromOffset(1100, 28), UDim2.fromOffset(0, 106), 24), 2).TextColor3 = P.AMBRE
	end
	-- Le gain, une seule ligne au bas de l'image : ni compte des morts, ni cadre (demande du créateur, 27 décembre 2026).
	local pied = UI.cadre(gui, { AnchorPoint = V2(0.5, 1), Position = UDim2.new(0.5, 0, 1, d.fete and -104 or -30), Size = UDim2.fromOffset(620, 72), BackgroundTransparency = 1 })
	UI.voile(gui, { AnchorPoint = V2(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, d.fete and 250 or 170) }, -90, { { 0, 0.15 }, { 1, 1 } }).ZIndex = 0
	pied.ZIndex = 3
	local somme = UI.graver(UI.texte(pied, "+0", UDim2.fromOffset(200, 28), UDim2.fromOffset(112, 0), 24), 1.4)
	somme.TextColor3, somme.TextXAlignment = P.AMBRE, Enum.TextXAlignment.Right
	UI.icone(pied, "piece", 26, UDim2.fromOffset(332, 14))
	local note = UI.texte(pied, d.battu and "Record : " .. d.meilleur .. " pièces" or d.nuits and d.nuits > 0 and d.gagne and "Nuit " .. d.nuits + 1 .. " : +" .. math.round(CONFIG.Nuits.bonus * 100) * math.min(d.nuits, CONFIG.Nuits.max) .. " %" or d.surnom or "", UDim2.fromOffset(620, 20), UDim2.fromOffset(0, 32), 17, P.DOUX, UI.CORPS)
	local compte = UI.graver(UI.texte(gui, "", UDim2.fromOffset(160, 20), UDim2.new(1, -190, 1, d.fete and -100 or -44), 17, P.DOUX, UI.CORPS), 1.2)
	compte.TextColor3, compte.TextXAlignment = P.DOUX, Enum.TextXAlignment.Right
	local ouvert = true
	local function fermer()
		if ouvert then
			ouvert = false
			gui:Destroy()
		end
	end
	if not d.fete then
		fond.Activated:Connect(fermer)
	end
	task.spawn(function()
		for k = 1, 24 do
			if not somme.Parent then
				return
			end
			somme.Text = "+" .. math.floor(d.gains * k / 24)
			if k % 4 == 0 and d.gains > 0 then
				UI.son(93529351909119, 0.12, 0.9 + k * 0.03)
			end
			task.wait(0.03)
		end
	end)
	task.spawn(function() -- puis ce qu'il manque pour le rang suivant
		local q = rang and rang()
		if q and note.Parent then
			task.wait(2.4)
			if note.Parent then
				note.Text, note.TextColor3 = q[1], q[3] and P.AMBRE or P.DOUX
				if q[3] then
					UI.son(93529351909119, 0.8, 1.2)
				end
			end
		end
	end)
	task.spawn(function()
		for t = d.fete and CONFIG.DureeFete - 1 or 6, 1, -1 do
			if not ouvert then
				return
			end
			compte.Text = "Hall dans " .. t
			task.wait(1)
		end
		fermer()
	end)
	return gui
end
function UI.resultat(d, rang)
	local P, gui = UI.P, UI.ecran("Resultat", 22)
	local avant = ecran:FindFirstChild("Resultat")
	if avant and avant ~= gui then
		avant:Destroy()
	end
	if d.qui then
		gui:Destroy()
		return UI.victoire(d, rang)
	end
	UI.adapter(gui, 0.6)
	local jeton = UI.cadre(gui, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 140), Size = UDim2.fromOffset(620, 112), BackgroundTransparency = 1 })
	local carte = UI.carte(jeton, UDim2.fromScale(1, 1), UDim2.new())
	carte.BackgroundColor3, carte.BackgroundTransparency = P.FOND, 0.08
	UI.resultatA = os.clock()
	local somme = UI.gauche(UI.texte(carte, "+0", UDim2.fromOffset(170, 52), UDim2.fromOffset(26, 16), 46, P.AMBRE))
	UI.gauche(UI.texte(carte, d.vip and "pièces, x2 avec le VIP" or "pièces", UDim2.fromOffset(170, 22), UDim2.fromOffset(27, 70), 17, P.DOUX, UI.CORPS))
	UI.cadre(carte, { Position = UDim2.fromOffset(204, 22), Size = UDim2.fromOffset(1, 68), BackgroundColor3 = P.TEXTE, BackgroundTransparency = 0.85 })
	UI.gauche(UI.texte(carte, d.titre, UDim2.fromOffset(384, 28), UDim2.fromOffset(224, 14), 23, P.TEXTE))
	UI.gauche(UI.texte(carte, d.battu and "Record : " .. d.meilleur .. " pièces" or d.nuits and d.nuits > 0 and d.gagne and "Nuit " .. d.nuits + 1 .. " : +" .. math.round(CONFIG.Nuits.bonus * 100) * math.min(d.nuits, CONFIG.Nuits.max) .. " %" or d.butin or d.surnom or "", UDim2.fromOffset(384, 22), UDim2.fromOffset(224, 43), 17, (d.battu or d.gagne and d.nuits) and P.AMBRE or P.DOUX, UI.CORPS))
	local function ranger() -- en bas de l'image pendant la fête, au-dessus des boutons dès qu'on est au hall
		UI.animer(jeton, 0.5, { Position = UDim2.new(0.5, 0, 1, Players.LocalPlayer:GetAttribute("Film") and -28 or UserInputService.PreferredInput == Enum.PreferredInput.Touch and -140 or -116) }, Enum.EasingStyle.Quint)
	end
	ranger()
	local suivi = Players.LocalPlayer:GetAttributeChangedSignal("Film"):Connect(ranger)
	task.spawn(function()
		for k = 1, 24 do
			if not somme.Parent then
				return
			end
			somme.Text = "+" .. math.floor(d.gains * k / 24)
			if k % 4 == 0 and d.gains > 0 then
				UI.son(93529351909119, 0.12, 0.9 + k * 0.03)
			end
			task.wait(0.03)
		end
	end)
	task.spawn(function()
		local r = rang and rang()
		if r and carte.Parent then
			UI.gauche(UI.texte(carte, r[1], UDim2.fromOffset(200, 20), UDim2.fromOffset(224, 74), 16, r[3] and P.AMBRE or P.DOUX, UI.CORPS))
			UI.jauge(carte, UDim2.fromOffset(432, 81), UDim2.fromOffset(164, 6), r[2])
			if r[3] then
				UI.son(93529351909119, 0.8, 1.2)
			end
		end
	end)
	task.delay(7, function()
		suivi:Disconnect()
		if gui.Parent then
			UI.animer(jeton, 0.4, { Position = UDim2.new(0.5, 0, 1, 140) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
			gui:Destroy()
		end
	end)
	return gui
end
-- Ceux qui jouent : les joueurs, et les copains de l'ordinateur (étiquette « Complice »), qui portent leurs attributs sur leur corps. Mêmes noms des deux côtés.
local doublures = setmetatable({}, { __mode = "k" })
function UI.bandits()
	local l = Players:GetPlayers()
	for _, m in game:GetService("CollectionService"):GetTagged("Complice") do
		if m:IsDescendantOf(workspace) then
			local d = doublures[m]
			if not d then
				d = { Character = m, DisplayName = m:GetAttribute("Nom") or "Gus", UserId = 0 }
				function d.GetAttribute(_, nom)
					return m:GetAttribute(nom)
				end
				doublures[m] = d
			end
			table.insert(l, d)
		end
	end
	return l
end
-- Inviter ses amis Roblox : ils arrivent sur ce serveur, dans la même file. Rend faux si le compte n'y a pas droit.
function UI.inviter()
	local S, joueur = game:GetService("SocialService"), game:GetService("Players").LocalPlayer
	local ok, permis = pcall(S.CanSendGameInviteAsync, S, joueur)
	return ok and permis and pcall(S.PromptGameInvite, S, joueur) or false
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
function UI.air(nom, encore) -- joue tant que `encore` répond oui (trois secondes de battement, le temps que le résultat arrive), l'ambiance s'efface dessous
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
-- La fête se saute : une fois tout le monde d'accord, retour au hall.
function UI.passer(encore, action)
	local gui = UI.ecran("Passer", 21)
	UI.adapter(gui)
	local dit = UI.texte(gui, "", UDim2.fromOffset(300, 26), UDim2.new(1, -330, 1, -60), 19, C.OS, UI.CORPS)
	local passe = UI.passable(function()
		dit.Text = "On attend les autres…"
		action:FireServer("passer")
	end)
	local lien
	lien = game:GetService("RunService").Heartbeat:Connect(function()
		if not encore() then
			lien:Disconnect()
			passe.finir()
			gui:Destroy()
		end
	end)
end
function UI.dernier() -- plus aucun autre vrai voleur en jeu : la partie finit avec moi, il n'y a personne à regarder
	for _, j in Players:GetPlayers() do
		local s = j:GetAttribute("Statut")
		if j ~= Players.LocalPlayer and j:GetAttribute("Role") == "intrus" and (s == "actif" or s == "choix" or s == "aterre") then
			return false
		end
	end
	return true
end
-- Éliminé mais utile : un bouton pour faire claquer un placard, au-dessus de la barre « Regarder la partie ».
function UI.fantome(barre, action, suivant)
	local joueur, tableau = Players.LocalPlayer, game:GetService("ReplicatedStorage"):WaitForChild("PartieEnCours")
	local dit = UI.graver(UI.texte(barre, "Fais du bruit pour éloigner le chasseur", UDim2.fromOffset(500, 24), UDim2.fromOffset(0, -112), 20), 1.6)
	local b, mot = UI.bouton(barre, " ", UI.V.BLEU, UDim2.fromOffset(500, 64), UDim2.fromOffset(0, -78), function()
		action:FireServer("hanter")
	end)
	local jauge = UI.cadre(b, { Size = UDim2.new(0, 0, 1, -6), BackgroundColor3 = UI.V.BLEU:Lerp(UI.P.NOIR, 0.3), ZIndex = 0 }) -- la recharge le remplit
	UI.arrondir(jauge, 12, 0)
	local cle = UI.touche(b, "E", UDim2.new(1, -30, 0.5, -3), nil, 28)
	local function mort()
		return barre.Visible and joueur:GetAttribute("Statut") == "attrape" and tableau:GetAttribute("EnManche") == true
	end
	UserInputService.InputBegan:Connect(function(i)
		if not barre.Visible or UserInputService:GetFocusedTextBox() then
			return
		elseif i.KeyCode == Enum.KeyCode.E and mort() then
			action:FireServer("hanter")
		elseif i.KeyCode == Enum.KeyCode.F then
			suivant()
		end
	end)
	task.spawn(function()
		while b.Parent do
			b.Visible = mort()
			dit.Visible = b.Visible
			local reste = (joueur:GetAttribute("Hante") or 0) - workspace:GetServerTimeNow()
			local pret = reste <= 0
			mot.Text = pret and "Claquer un placard" or "Encore " .. math.ceil(reste) .. " s"
			UI.reteindre(b, pret and UI.V.BLEU or UI.V.GRIS, 0.1)
			jauge.Visible, jauge.Size = not pret, UDim2.new(math.clamp(1 - reste / CONFIG.Hanter, 0, 1), 0, 1, -6)
			cle.BackgroundTransparency = pret and 0 or 0.5
			task.wait(0.2)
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
	local voix, souffle, chez, mots, dites, parle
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
			for _, id in CONFIG.Paroles[chasseur] or {} do -- et la voix qu'il aura quand il l'aura pris
				table.insert(liste, boucle({ id, 1 }))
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
		mots, dites, parle = CONFIG.Murmures[chasseur], CONFIG.Paroles[chasseur] or {}, os.clock() + CONFIG.Murmures.tous[1]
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
			if #dites > 0 and not poursuivi and math.random() < CONFIG.Murmures.voix then -- il le dit, tout contre l'oreille : une voix de nulle part, sans direction
				UI.son(dites[math.random(#dites)], 1.2)
			else
				UI.murmure(mots[math.random(#mots)])
			end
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

-- Allumer ou éteindre un écran. Pendant une scène, tous sont cachés : on note, et la scène rend à chacun ce qu'il doit être, pas ce qu'il était.
function UI.montrer(g, oui)
	g:SetAttribute("Voulu", oui)
	if UI.caches then
		UI.caches[g] = true
	end
	g.Enabled = oui and not UI.caches
end
function UI.ecran(nom, ordre, plein)
	local g = Instance.new("ScreenGui")
	g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling -- un script crée des écrans « Global » : le papier (0, -1) y passerait sous tout le reste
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
	local petit = math.min(objet.Size.X.Offset, objet.Size.Y.Offset)
	coin.CornerRadius = UDim.new(0, rayon > 3 and not (petit > 0 and rayon >= petit * 0.4) and (rayon >= 12 and 5 or 3) or rayon) -- à peine adoucis, sauf ce qui est vraiment rond
	coin.Parent = objet
	if epaisseur ~= 0 then
		local trait = Instance.new("UIStroke")
		trait.Thickness, trait.Color, trait.ApplyStrokeMode, trait.Parent = epaisseur or 2, couleur or C.LAITON, Enum.ApplyStrokeMode.Border, objet
	end
end
local arrondir = UI.arrondir
-- Une carte : un fond sombre, un filet à peine clair. `serre` : des coins plus petits, pour ce qui est petit.
function UI.contour(objet, rayon, couleur)
	arrondir(objet, rayon or 10, 1, couleur or UI.P.TEXTE)
	objet.UIStroke.Transparency = couleur and 0 or 0.9
	return objet
end
function UI.carte(parent, taille, position, ancre, rayon)
	return UI.contour(cadre(parent, { Size = taille, Position = position, AnchorPoint = ancre or Vector2.zero, BackgroundColor3 = UI.P.CARTE }), rayon or 12)
end
-- Un trait de séparation, à peine visible.
function UI.regle(parent, x, y, large, voile)
	return cadre(parent, { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(large, 1), BackgroundColor3 = UI.P.TEXTE, BackgroundTransparency = voile or 0.9 })
end
-- Une jauge : rend sa partie pleine.
function UI.jauge(parent, position, taille, part, couleur)
	local fond = cadre(parent, { Position = position, Size = taille, BackgroundColor3 = UI.P.SURVOL })
	arrondir(fond, 20, 0)
	local plein = cadre(fond, { Size = UDim2.fromScale(math.clamp(part, 0, 1), 1), BackgroundColor3 = couleur or UI.P.AMBRE })
	arrondir(plein, 20, 0)
	return plein, fond
end
-- Un badge : un mot dans une pastille teintée (rareté, « Payée », « Pris »).
function UI.badge(parent, mot, px, position, couleur, large)
	local f = cadre(parent, { AnchorPoint = Vector2.new(0.5, 0.5), Position = position, Size = UDim2.fromOffset(large, px * 1.7), BackgroundColor3 = couleur:Lerp(UI.P.FOND, 0.72) })
	arrondir(f, 20, 0)
	return f, UI.texte(f, mot, UDim2.new(1, -16, 0.72, 0), UDim2.new(0, 8, 0.14, 0), px, couleur:Lerp(C.BLANC, 0.25))
end
function UI.hausser(t) -- majuscules, accents compris
	return (t:upper():gsub("\195([\160-\182\184-\190])", function(c)
		return "\195" .. string.char(c:byte() - 32)
	end):gsub("\197\147", "\197\146"))
end
-- Une étiquette dont la largeur suit le texte. Rend la pastille et son texte ; UI.teinter change sa couleur.
local function encre(couleur) -- sombre sur l'ambre et le clair, claire sur le reste
	return couleur.R * 0.3 + couleur.G * 0.6 + couleur.B * 0.1 > 0.55 and UI.P.NOIR or UI.P.TEXTE
end
function UI.bande(parent, contenu, px, position, ancre, couleur, marge)
	local f = cadre(parent, { Name = "Bande", Position = position, AnchorPoint = ancre or Vector2.zero, Size = UDim2.fromOffset(20, math.round(px * 1.6)), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = couleur or UI.P.FOND })
	arrondir(f, 30, 0)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency, t.FontFace, t.TextSize, t.Text, t.AutomaticSize, t.TextColor3 = 1, UI.GRAS, px, contenu, Enum.AutomaticSize.X, encre(f.BackgroundColor3)
	local bords = Instance.new("UIPadding")
	bords.PaddingLeft, bords.PaddingRight, bords.Parent = UDim.new(0, marge or px * 0.7), UDim.new(0, px * 0.7), t
	local function mesurer()
		local l = #t.Text:gsub("[\128-\191]", "") * px * 0.5 + (marge or px * 0.7) + px * 0.7
		t.Size, f.Size = UDim2.new(0, l, 1, 0), UDim2.fromOffset(l, math.round(px * 1.6))
		f.Visible = t.Text ~= ""
	end
	t:GetPropertyChangedSignal("Text"):Connect(mesurer)
	mesurer()
	t.Parent = f
	return f, t
end
function UI.teinter(f, couleur)
	if f.BackgroundColor3 ~= couleur then
		f.BackgroundColor3 = couleur
		for _, t in f:GetChildren() do
			if t:IsA("TextLabel") then
				t.TextColor3 = encre(couleur)
			end
		end
	end
end
-- Ce qui est choisi (vignette, raton, lieu) est cerné d'ambre ; `non` : l'inverse.
function UI.choisir(objet, non)
	local trait = objet.UIStroke
	trait.Thickness, trait.Color, trait.Transparency = non and 1 or 2, non and UI.P.TEXTE or UI.P.AMBRE, non and 0.9 or 0
end
function UI.degrade(objet, haut, bas, angle)
	local d = Instance.new("UIGradient")
	d.Rotation, d.Color, d.Parent = angle or 90, ColorSequence.new(haut, bas), objet
	return d
end
function UI.texte(parent, contenu, taille, position, tailleTexte, couleur, police)
	if taille.Y.Scale == 0 then -- Oswald a de hautes marges : la même case doit être un quart plus haute pour des lettres de la même taille
		local h = taille.Y.Offset
		taille, position = taille + UDim2.fromOffset(0, h * 0.24), (position or UDim2.new()) + UDim2.fromOffset(0, h * -0.12)
	end
	tailleTexte = (tailleTexte or 40) * 1.2
	local t = cadre(parent, { Classe = "TextLabel", BackgroundTransparency = 1, Size = taille, Position = position or UDim2.new(), FontFace = police or UI.TITRE, Text = contenu, TextColor3 = couleur or OS, TextScaled = true })
	local trait = Instance.new("UIStroke")
	trait.Color, trait.Thickness, trait.Transparency, trait.Parent = NUIT, math.clamp((tailleTexte or 40) / 40, 0.6, 1.8), 0.45, t
	local e = couleur or OS
	trait.Enabled = e.R * 0.3 + e.G * 0.6 + e.B * 0.1 > 0.36 -- un texte sombre n'a pas besoin d'ombre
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

local ICONES = CONFIG.icones(UI)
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
-- Une image des menus (modeles/menus, faite par outils/icones.py). Sans numéro, rien : à l'appelant de prévoir un dessin.
-- Une image envoyée peut ne jamais s'afficher (Roblox la garde privée, ou l'examine encore) : au bout d'une seconde, la même chose en 3D ou dessinée prend la place. L'écran ne dépend plus d'elles.
local CHASSEURS3D = { tete_cerf = "chasseur", tete_bouffon = "bouffon", tete_creature = "creature" }
local function secourir(l, nom)
	local genre, petite, place = nom:match("^%a+"), l.Size.Y.Scale == 0 and l.Size.Y.Offset < 60, UDim2.fromScale(1, 1)
	if genre == "tete" and not petite then
		local mine = nom:sub(6)
		UI.mine = not CHASSEURS3D[nom] and mine ~= "survivant" and mine:gsub("^%l", string.upper) or nil
		return UI.portrait(l, CHASSEURS3D[nom] or "raton1", place, UDim2.new(), CHASSEURS3D[nom] and 11 or 6.5)
	elseif genre == "coffre" then
		local teinte = ({ coffre1 = rgb(142, 98, 58), coffre2 = rgb(186, 52, 48), coffre3 = rgb(112, 66, 178) })[nom] or rgb(142, 98, 58)
		local f = cadre(l, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromScale(0.72, 0.72), BackgroundTransparency = 1 })
		local cote = Instance.new("UIAspectRatioConstraint")
		cote.AspectRatio, cote.Parent = 1.25, f
		for _, q in { { 0, 0.36, 1, 0.64, teinte }, { 0, 0, 1, 0.4, teinte:Lerp(C.BLANC, 0.14) }, { 0.1, 0, 0.1, 1, rgb(226, 172, 62) }, { 0.8, 0, 0.1, 1, rgb(226, 172, 62) }, { 0, 0.36, 1, 0.07, rgb(60, 34, 26) }, { 0.41, 0.28, 0.18, 0.26, rgb(240, 196, 88) }, { 0.47, 0.37, 0.06, 0.1, rgb(60, 34, 26) } } do
			arrondir(cadre(f, { Position = UDim2.fromScale(q[1], q[2]), Size = UDim2.fromScale(q[3], q[4]), BackgroundColor3 = q[5] }), petite and 2 or 5, petite and 1 or 2, UI.P.NOIR)
		end
		return f
	elseif genre == "pile" or genre == "tete" then
		local hote = cadre(l, { Name = "Icone", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = petite and UDim2.fromOffset(28, 28) or UDim2.fromOffset(120, 120) })
		UI.dessiner(hote, genre == "pile" and "piece" or CHASSEURS3D[nom] and "cerf" or "courir")
		return hote
	end
end
local vues, muettes = {}, false -- une seule image arrivée suffit à attendre les autres
function UI.image(parent, nom, taille, position, ancre, teinte)
	local id = CONFIG.Images[nom] or 0
	if id == 0 then
		return nil
	end
	local l = cadre(parent, { Classe = "ImageLabel", Name = "Img_" .. nom, BackgroundTransparency = 1, Image = "rbxassetid://" .. id, Size = taille, Position = position, AnchorPoint = ancre or Vector2.new(0.5, 0.5), ScaleType = Enum.ScaleType.Fit, ImageColor3 = teinte or C.BLANC })
	if nom ~= "piece" and nom ~= "rayons" then
		local relais
		l:GetPropertyChangedSignal("IsLoaded"):Connect(function()
			if l.IsLoaded then
				vues[nom], muettes = true, false
				if relais then
					relais:Destroy()
					relais = nil
				end
			end
		end)
		task.delay(muettes and 0 or 1, function()
			if l.Parent and l.IsLoaded == false and not vues[nom] then
				muettes = next(vues) == nil
				relais = secourir(l, nom)
				while relais and l.Parent do -- dès que la vraie image est là, sa doublure s'en va : jamais les deux
					if l.IsLoaded then
						vues[nom], muettes = true, false
						relais:Destroy()
						relais = nil
					end
					task.wait(0.1)
				end
			end
		end)
	end
	return l
end
-- Une touche du clavier : un petit carré blanc. Il disparaît au doigt et à la manette, où il ne voudrait rien dire.
local touches = {}
function UI.touche(parent, lettre, position, ancre, px)
	px = px or 20
	local f = cadre(parent, { Name = "Touche", AnchorPoint = ancre or Vector2.new(0.5, 0.5), Position = position, Size = UDim2.fromOffset(px, px), BackgroundColor3 = UI.P.TEXTE, ZIndex = 5 })
	arrondir(f, 4, 2, UI.P.NOIR)
	UI.texte(f, lettre, UDim2.fromScale(1, 0.84), UDim2.fromScale(0, 0.06), px * 0.72, rgb(24, 23, 32), UI.EPAIS).ZIndex = 6
	f.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	touches[f] = true
	f.Destroying:Connect(function()
		touches[f] = nil
	end)
	return f
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	for f in touches do
		f.Visible = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	end
end)
-- Un fond de carte : une teinte sourde qui s'éteint vers le bas, comme sous une seule lampe. Plus de soleil derrière le sujet.
function UI.eclairer(f, couleur)
	f.ClipsDescendants, f.BackgroundColor3 = true, C.BLANC
	local sourde = couleur:Lerp(rgb(44, 42, 50), 0.52)
	UI.degrade(f, sourde, sourde:Lerp(UI.P.NOIR, 0.78))
end
-- Deux passes : toutes les formes épaissies en noir (le contour), puis les couleurs par-dessus. `hote` a une taille en pixels.
-- teinte : remplace la couleur principale du dessin (première forme), pour les articles de la boutique.
-- encre, fond : le dessin en une seule couleur, ses parties claires en `encre`, ses creux en `fond`. plein : sans nuance ni contour.
function UI.dessiner(hote, nom, teinte, encre, fond, plein)
	hote:ClearAllChildren()
	local dessin = ICONES[nom]
	if not dessin then
		return
	end
	local relief = nom == "piece" and not encre and UI.image(hote, nom, UDim2.fromScale(1.12, 1.12), UDim2.fromScale(0.5, 0.5)) -- la vraie pièce, en relief
	local aplat = plein or nom:sub(1, 2) == "h_" or dessin.plat -- déjà d'une seule couleur : le clair devient l'encre
	local function imprimer(c)
		local l = c.R * 0.3 + c.G * 0.6 + c.B * 0.1
		return aplat and (l > 0.3 and encre or fond) or fond:Lerp(encre, math.clamp(0.12 + l * 1.25, 0, 1))
	end
	local toile = cadre(hote, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Rotation = dessin.rot or 0 })
	if relief then -- la pièce dessinée reste tant que l'image n'est pas arrivée : jamais un trou à côté du nombre
		relief.ZIndex, toile.Visible = 2, not relief.IsLoaded
		relief:GetPropertyChangedSignal("IsLoaded"):Connect(function()
			toile.Visible = not relief.IsLoaded
		end)
	end
	local principale = dessin[1][5]
	for passe = (dessin.plat or encre) and 2 or 1, 2 do
		for _, f in ipairs(dessin) do
			local p = cadre(toile, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(f[1] / 100, f[2] / 100), Size = UDim2.fromScale(f[3] / 100, f[4] / 100), Rotation = f[7] or 0, BackgroundColor3 = passe == 1 and (encre or NUIT) or encre and imprimer(teinte and f[5] == principale and teinte or f[5]) or teinte and f[5] == principale and teinte or f[5] })
			arrondir(p, 0, passe == 1 and math.max(encre and 1 or 1.5, hote.Size.Y.Offset * (encre and 0.035 or 0.055)) or 0, encre or NUIT)
			p.UICorner.CornerRadius = UDim.new(f[6] or 0.5, 0)
		end
	end
end
function UI.picto(parent, nom, taille, position, ancre, couleur, fond) -- la même icône, d'une seule couleur
	local h = UI.icone(parent, "", taille, position, ancre)
	UI.dessiner(h, nom, nil, couleur or UI.P.TEXTE, fond or UI.P.CARTE)
	return h
end
function UI.icone(parent, nom, taille, position, ancre, teinte)
	local hote = cadre(parent, { Name = "Icone", BackgroundTransparency = 1, Size = UDim2.fromOffset(taille, taille), Position = position, AnchorPoint = ancre or Vector2.new(0.5, 0.5) })
	UI.dessiner(hote, nom, teinte)
	return hote
end

-- Un bouton. `couleur` : celle de C. Jaune, l'action principale, une seule par écran ; cuir, les autres.
local FONDS = { [C.JAUNE] = UI.V.VERT, [C.CUIR] = UI.V.GRIS, [C.MOUSSE] = UI.V.SARCELLE, [C.ETEINT] = UI.V.GRIS, [C.SANG] = UI.V.ROUGE }
-- Le relief d'un bouton à la Roblox : une tranche sombre dessous, une face vive, un reflet, un contour épais. Il grossit au survol et s'enfonce au clic.
-- `b` : un TextButton vide, dont on garde la taille. À appeler avant d'y poser un dessin ou un mot. UI.reteindre change sa couleur ensuite.
function UI.reteindre(b, couleur, duree)
	local face = b.Face
	b:SetAttribute("Teinte", couleur)
	UI.animer(face, duree or 0.12, { BackgroundColor3 = couleur })
	b.BackgroundColor3 = couleur:Lerp(Color3.new(), 0.45) -- la tranche
end
function UI.relief(b, couleur, rayon)
	local tranche = 2 -- à peine un bord : ni bonbon, ni jouet
	rayon = math.min(rayon or 5, 5)
	arrondir(b, rayon, 1.5, UI.P.NOIR)
	local face = cadre(b, { Name = "Face", Size = UDim2.new(1, 0, 1, -tranche), BackgroundColor3 = couleur, ZIndex = 0 })
	arrondir(face, rayon, 0)
	UI.degrade(face, C.BLANC, rgb(176, 174, 182))
	cadre(face, { Position = UDim2.fromOffset(5, 1), Size = UDim2.new(1, -10, 0, 2), BackgroundColor3 = C.BLANC, BackgroundTransparency = 0.86, ZIndex = 0 }) -- le reflet du bord
	UI.reteindre(b, couleur, 0)
	face.BackgroundColor3 = couleur
	local function survol(oui)
		local teinte = b:GetAttribute("Teinte")
		UI.animer(face, 0.12, { BackgroundColor3 = oui and teinte:Lerp(C.BLANC, 0.16) or teinte })
		if oui and UI.enTrain ~= b then -- un tic à peine audible : la souris vient d'arriver dessus
			UI.enTrain = b
			UI.son(88442833509532, 0.09, 1.7)
		end
	end
	for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do -- souris et manette
		b[signal]:Connect(function()
			survol(oui)
		end)
	end
	b.Activated:Connect(function() -- il s'enfonce, puis remonte
		UI.son(88442833509532, 0.5)
		face.Position = UDim2.fromOffset(0, tranche - 1)
		UI.animer(face, 0.18, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	end)
	return b, tranche
end
-- Un mot sur un bouton : blanc, épais, cerné de sombre. Lisible sur toutes les couleurs.
function UI.graver(t, epaisseur)
	local trait = t:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	t.FontFace, t.TextColor3 = UI.EPAIS, UI.P.TEXTE
	trait.Thickness, trait.Color, trait.Transparency, trait.Enabled, trait.Parent = epaisseur or 1.5, UI.P.NOIR, 0.1, true, t
	return t
end
function UI.bouton(parent, contenu, couleur, taille, position, surClic, dessin)
	for c, r in FONDS do
		couleur = c == couleur and r or couleur
	end
	local h, clair = taille.Y.Offset, C.BLANC
	local b, tranche = UI.relief(cadre(parent, { Classe = "TextButton", AutoButtonColor = false, Text = "", Size = taille, Position = position or UDim2.new(), BackgroundColor3 = couleur }), couleur, h < 40 and 9 or 12)
	local g = dessin and contenu ~= "" and h * 0.86 or 10 -- la place du dessin
	local etiquette = Instance.new("TextLabel")
	etiquette.BackgroundTransparency, etiquette.TextScaled, etiquette.Text = 1, true, contenu
	UI.graver(etiquette)
	etiquette.Size, etiquette.Position = UDim2.new(1, -g - 10, 0.86, 0), UDim2.new(0, g, 0.07, -tranche / 2)
	local limite = Instance.new("UITextSizeConstraint")
	limite.MaxTextSize, limite.Parent = math.clamp(h * 0.56, 18, 38), etiquette
	etiquette.Parent = b
	if dessin then
		UI.dessiner(UI.icone(b, "", h * (contenu == "" and 0.52 or 0.46), UDim2.new(contenu == "" and 0.5 or 0, contenu == "" and 0 or h * 0.52, 0.5, -tranche / 2)), dessin, nil, clair, couleur, true)
	end
	b.Activated:Connect(surClic)
	return b, etiquette
end

-- Un choix parmi plusieurs : une piste sombre, le bon posé dessus, en ambre. options = { { valeur, mot }… }
function UI.choix(parent, options, valeur, taille, position, surChoix)
	local fond = UI.contour(cadre(parent, { Size = taille, Position = position, BackgroundColor3 = UI.P.NOIR, BackgroundTransparency = 0.35 }), 10)
	local l = (taille.X.Offset - 6) / #options
	for k, o in options do
		local pris = o[1] == valeur
		local b = cadre(fond, { Classe = "TextButton", AutoButtonColor = false, Text = "", BackgroundColor3 = pris and UI.V.BLEU or UI.P.SURVOL, BackgroundTransparency = pris and 0 or 1, Size = UDim2.new(0, l, 1, -6), Position = UDim2.fromOffset(3 + (k - 1) * l, 3) })
		if pris then
			UI.relief(b, UI.V.BLEU, 8)
		else
			arrondir(b, 8, 0)
		end
		local mot = texte(b, o[2], UDim2.new(1, -14, 0.62, 0), UDim2.new(0, 7, 0.19, pris and -2 or 0), 19, UI.P.DOUX, UI.CORPS)
		if pris then
			UI.graver(mot)
		end
		for signal, oui in { MouseEnter = true, MouseLeave = false, SelectionGained = true, SelectionLost = false } do
			b[signal]:Connect(function()
				UI.animer(b, 0.1, { BackgroundTransparency = (pris or oui) and 0 or 1 })
			end)
		end
		b.Activated:Connect(function()
			UI.son(88442833509532, 0.5)
			surChoix(o[1])
		end)
	end
	return fond
end
-- Une vignette en 3D reste immobile, donc gratuite, et ne tourne que tant que son attribut « Vif » est posé ; puis elle revient de face. voir(angle) place sa caméra.
local function tournoyer(vue, voir)
	local a, train = 0, false
	local function tourner()
		if train or not vue:GetAttribute("Vif") then
			return
		end
		train = true
		while vue.Parent and (vue:GetAttribute("Vif") or a > 0.01) do
			local dt = math.min(task.wait(), 0.05)
			if vue:GetAttribute("Vif") then
				a = (a + dt * 1.7) % (math.pi * 2)
			else
				a = a > math.pi and a + math.max(math.pi * 2 - a, 0.2) * dt * 7 or a - math.max(a, 0.2) * dt * 7
				a = a >= math.pi * 2 and 0 or math.max(a, 0)
			end
			voir(a)
		end
		train = false
	end
	vue:GetAttributeChangedSignal("Vif"):Connect(tourner)
	task.spawn(tourner)
end
-- Un vrai personnage du jeu dans un cadre (portrait du HUD, skins de la boutique ; sans distance : en pied). modele : « chasseur » ou « raton1, 2, 3, 5 ».
function UI.portrait(parent, modele, taille, position, distance, skin, tourne)
	local vue = cadre(parent, { Classe = "ViewportFrame", Name = "Portrait_" .. tostring(modele) .. (distance and not skin and "" or "_pied"), BackgroundTransparency = 1, Size = taille, Position = position, Ambient = rgb(150, 130, 190), LightColor = rgb(255, 236, 226), LightDirection = Vector3.new(0.6, -0.8, 1) })
	vue:SetAttribute("Article", skin and skin.id or typeof(modele) == "string" and modele or nil) -- pour s'y retrouver, et pour les aperçus hors de Roblox
	local mine = UI.mine -- l'expression demandée, pour ce portrait seulement
	UI.mine = nil
	task.defer(function()
		local galerie = game:GetService("ReplicatedStorage"):WaitForChild("PortraitsPasChezMoi", 30)
		local porte = modele == "raton1" and not (skin and skin.slot ~= "combinaison") and Players.LocalPlayer.Character
		porte = porte and porte:FindFirstChild("Deguisement")
		porte = porte and porte:FindFirstChild("Corps")
		if porte and porte:GetAttribute("Role") == "intrus" and UI.entier(porte) then
			modele = porte -- son propre avatar
		end
		local source = typeof(modele) == "Instance" and modele or galerie and (skin and galerie:FindFirstChild(skin.id) or galerie:WaitForChild(modele, 10)) -- un skin sculpté a son propre mannequin
		if not (source and vue.Parent) then
			return
		end
		local m = source:Clone()
		local dejaMis = skin and skin.slot == "sac" and m:FindFirstChild("Cosmetiques")
		if dejaMis then
			dejaMis:Destroy() -- le sac qu'il porte déjà : on essaie celui-ci
		end
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") or p:IsA("Decal") then -- « Decal » : le visage des têtes classiques
				p.LocalTransparencyModifier = 0 -- son propre corps est caché à la première personne
			end
		end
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
		if mine then
			Catalogue.grimacer(m, mine)
		end
		m:PivotTo(CFrame.Angles(0, math.rad(skin and skin.slot == "sac" and 158 or vue:GetAttribute("Face") and 0 or -22), 0)) -- un sac se regarde de dos ; un jumpscare, de face
		m.Parent = vue
		local vise
		if distance then
			vise = m:FindFirstChild("Head").Position - Vector3.new(0, distance * 0.09, 0)
		else
			local cf, t = m:GetBoundingBox()
			vise, distance = cf.Position, math.max(t.X, t.Y, t.Z) * 1.6 -- champ de 40° : le corps entier et un peu d'air
		end
		if tourne and not (skin and skin.slot == "arme") then -- un piédestal sous ses pieds, cerclé d'ambre
			local cf, t = m:GetBoundingBox()
			local large = math.clamp(math.min(t.X, t.Z) * 1.7, 4, 6)
			for _, q in { { large, 0.34, 0.17, UI.P.SURVOL, Enum.Material.Metal }, { large + 0.14, 0.07, 0.1, UI.P.AMBRE, Enum.Material.Neon }, { large + 1, 0.3, 0.49, UI.P.CARTE, Enum.Material.Metal } } do
				local p = Instance.new("Part")
				p.Shape, p.Anchored, p.Size, p.Color, p.Material = Enum.PartType.Cylinder, true, Vector3.new(q[2], q[1], q[1]), q[4], q[5]
				p.CFrame, p.Parent = CFrame.new(cf.Position - Vector3.new(0, t.Y / 2 + q[3], 0)) * CFrame.Angles(0, 0, math.pi / 2), vue
			end
			vise -= Vector3.new(0, 0.25, 0)
			distance *= 1.06
		end
		local cam = Instance.new("Camera")
		cam.FieldOfView, cam.CFrame, cam.Parent = 40, CFrame.lookAt(vise - Vector3.new(0, 0, distance), vise), vue
		vue.CurrentCamera = cam
		for _, p in m:GetDescendants() do -- ce qui est caché (visages qui crient, membres sous la sculpture) ne se verra jamais ici : autant de triangles en moins
			if p:IsA("BasePart") and p.Transparency >= 1 and not p:FindFirstChildWhichIsA("Decal") then
				p:Destroy()
			end
		end
		if not tourne then
			tournoyer(vue, function(a)
				local tour = CFrame.Angles(0, a, 0)
				cam.CFrame = CFrame.new(vise) * tour * CFrame.lookAt(Vector3.new(0, 0, -distance), Vector3.zero)
				vue.LightDirection = tour * Vector3.new(0.6, -0.8, 1)
			end)
		end
		while tourne and vue.Parent do -- la caméra tourne autour du personnage : une seule valeur à changer par image
			local tour = CFrame.Angles(0, os.clock() * 0.22, 0) -- un tour en une demi-minute
			cam.CFrame = CFrame.new(vise) * tour * CFrame.lookAt(Vector3.new(0, distance * 0.1, -distance), Vector3.zero)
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
		local face = article.slot == "dos" and math.pi * 0.86 or 0.5 -- une cape se regarde de dos
		voir(face)
		if not tourne then
			tournoyer(vue, function(a)
				voir(face + a)
			end)
		end
		while tourne and vue.Parent do
			voir(os.clock() * 0.3)
			task.wait()
		end
	end)
	return vue
end
-- Achat réussi : la carte de l'article monte, tourne un instant dans la lumière, puis s'en va.
function UI.feter(parent, nom, rarete, dessiner)
	local f = UI.carte(parent, UDim2.fromOffset(340, 420), UDim2.fromScale(0.5, 0.56), Vector2.new(0.5, 0.5), 18)
	f.ZIndex = 50
	UI.choisir(f)
	local vue = cadre(f, { Position = UDim2.fromOffset(15, 14), Size = UDim2.fromOffset(310, 290), BackgroundTransparency = 1 })
	dessiner(vue)
	texte(f, nom, UDim2.fromOffset(300, 34), UDim2.fromOffset(20, 314), 28, UI.P.TEXTE)
	texte(f, rarete and rarete[1] or "Dans ta réserve", UDim2.fromOffset(300, 22), UDim2.fromOffset(20, 350), 17, UI.P.DOUX, UI.CORPS)
	UI.badge(f, "À toi !", 18, UDim2.fromOffset(170, 392), UI.P.AMBRE, 110)
	local e = Instance.new("UIScale")
	e.Scale, e.Parent = 0.86, f
	UI.animer(e, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
	UI.animer(f, 0.35, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Quint)
	UI.son(93529351909119, 0.7)
	task.delay(2.1, function()
		UI.animer(e, 0.2, { Scale = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In).Completed:Wait()
		f:Destroy()
	end)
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

-- Le jumpscare, en quatre temps d'après la planche du créateur : il apparaît au bout du couloir, il est tout près, il saute, sa gueule prend l'écran.
-- Tout se joue dans le monde, pas dans une vignette : un bout de couloir bâti très haut au-dessus de la carte, chez soi seulement, avec de vraies lumières et de vraies ombres. Il reste toujours de face.
local function T(x, y, z)
	return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0))
end
-- Le couloir de chacun : { mur, matière, sol, matière, soubassement }, puis la lumière du fond, celle de la lampe, l'image. Une architecture peut changer les murs.
UI.COULOIRS = {
	cerf = { mur = { rgb(74, 62, 56), "WoodPlanks" }, sol = { rgb(50, 38, 32), "WoodPlanks" }, bas = { rgb(44, 32, 27), "Wood" }, fond = rgb(150, 184, 236), lampe = rgb(206, 220, 255), sat = -0.3, teinte = rgb(226, 236, 255) },
	bouffon = { mur = { rgb(98, 90, 92), "Cobblestone" }, sol = { rgb(56, 52, 58), "Slate" }, bas = { rgb(60, 54, 58), "Slate" }, fond = rgb(226, 62, 46), lampe = rgb(255, 214, 196), sat = -0.14, teinte = rgb(255, 228, 222) },
	creature = { mur = { rgb(142, 142, 138), "Concrete" }, sol = { rgb(74, 74, 72), "Concrete" }, bas = { rgb(96, 96, 92), "Concrete" }, fond = rgb(226, 232, 226), lampe = rgb(240, 244, 236), sat = -0.45, teinte = rgb(240, 246, 244) },
	dedale = { mur = { rgb(150, 134, 86), "SmoothPlastic" }, sol = { rgb(92, 78, 52), "Carpet" }, bas = { rgb(112, 98, 64), "Wood" } },
	hotel = { mur = { rgb(168, 150, 114), "Plaster" }, sol = { rgb(96, 16, 20), "Carpet" }, bas = { rgb(84, 52, 32), "Wood" } },
	bassins = { mur = { rgb(176, 194, 188), "CeramicTiles" }, sol = { rgb(120, 156, 150), "CeramicTiles" }, bas = { rgb(84, 140, 136), "CeramicTiles" } },
}
-- Les poses, en degrés. Le buste penche, le cou rattrape : son visage reste droit devant toi.
UI.POSES = {
	debout = { Waist = T(-7), Neck = T(7), LeftShoulder = T(9, 0, -7), RightShoulder = T(9, 0, 7), LeftElbow = T(12), RightElbow = T(16) },
	tapi = { Root = T(-26), Waist = T(-34), Neck = T(56), LeftShoulder = T(78, 0, -14), RightShoulder = T(66, 0, 16), LeftElbow = T(8), RightElbow = T(16), LeftHip = T(112, 0, -14), RightHip = T(96, 0, 16), LeftKnee = T(-128), RightKnee = T(-118), LeftAnkle = T(42), RightAnkle = T(46) },
	pantin = { Waist = T(-16), Neck = T(14), LeftShoulder = T(64, 0, -58), RightShoulder = T(58, 0, 62), LeftElbow = T(-4, 0, -40), RightElbow = T(-4, 0, 44), LeftWrist = T(-50), RightWrist = T(-54), LeftHip = T(12), LeftKnee = T(-24), RightHip = T(-2) },
	approche = { Root = T(-8), Waist = T(-20), Neck = T(28), LeftShoulder = T(66, 0, -14), RightShoulder = T(52, 0, 18), LeftElbow = T(18), RightElbow = T(26), LeftWrist = T(-22), RightWrist = T(-26), LeftHip = T(26), LeftKnee = T(-28), LeftAnkle = T(8), RightHip = T(-2), RightKnee = T(-10), RightAnkle = T(14) },
	saut = { Root = T(-18), Waist = T(-20), Neck = T(38), LeftShoulder = T(98, 0, -20), RightShoulder = T(86, 0, 24), LeftElbow = T(10), RightElbow = T(6), LeftWrist = T(-40), RightWrist = T(-34), LeftHip = T(66), LeftKnee = T(-84), RightHip = T(-8), RightKnee = T(-34) },
	prise = { Waist = T(-12), Neck = T(12), LeftShoulder = T(74, 0, -12), RightShoulder = T(80, 0, 12), LeftElbow = T(52, 0, 12), RightElbow = T(46, 0, -12), LeftWrist = T(-24), RightWrist = T(-24) },
}
-- La fin, réglée sur chaque visage : { distance, hauteur visée depuis ses yeux, hauteur de la caméra au-dessus, champ, tête levée }, à l'arrivée du saut puis à la morsure.
UI.GUEULES = {
	cerf = { { 4.6, -0.86, -0.3, 40, 4 }, { 2.9, -0.56, -0.3, 42, 5 } },
	bouffon = { { 2.7, -0.36, -0.06, 42, 0 }, { 1.2, -0.36, -0.06, 54, 4 } },
	creature = { { 3.2, -0.42, -0.1, 40, -2 }, { 1.12, -0.44, -0.08, 50, -4 } },
}
-- Un temps : d durée · z sa distance (z2 : où il arrive) · pose · v gueule, 0 à 1 (v2) · fond, lampe : quelle lumière est allumée · noir : rien · vide : le couloir sans lui · son { numéro, volume, vitesse, début }
local OS, GRELOT, RALE = 9119559518, 9113782484, 9113985466
local SOUFFLE = { cerf = { RALE, 1.5, 0.6 }, bouffon = { GRELOT, 1, 0.7 }, creature = { 9113983944, 5, 0.8 } }
local LOIN = { cerf = "debout", bouffon = "pantin", creature = "tapi" }
UI.PEURS = {
	complet = function(q) -- demande du créateur : toujours les quatre mêmes temps, sans aucun noir ni avant ni entre eux. 1, au bout du couloir ; 2, il court jusqu'à toi et reste là, tout près ; puis, dans UI.jumpscare, 3, il saute ; 4, sa gueule
		return { { d = 1.05, z = 50, z2 = 48, pose = LOIN[q], fond = 1, repete = true, son = SOUFFLE[q] }, { d = 1, z = 48, z2 = 7.2, pose = "approche", court = true, v = 0.15, v2 = 0.45, fond = 1, lampe = 1, son = { OS, 1.4, 0.8 } } }
	end,
	nu = function() -- pour les contrôles seulement : on passe tout de suite au saut
		return { { d = 0.34, noir = true } }
	end,
}
local OUVERTS = { Head = 0, Quart = 0.25, Mi = 0.5, Trois = 0.75, Cri = 1 }
-- Le corps copié est saisi en pleine action, penché, tête tournée. On retient ses articulations, puis on le repose entièrement, membre par membre. Rend bouger(base, pose, tête levée, mâchoire en degrés).
UI.articuler = CONFIG.articuler
local SCENE = CFrame.new(0, 1800, 0) -- au milieu de rien : ni la carte, ni les autres joueurs, ni la pluie
function UI.couloir(qui, plan) -- soixante studs, des portes fermées des deux côtés, une seule ouverte au fond, sur la lumière. Lui regarde vers -Z, toi vers +Z
	local c, autre, d = UI.COULOIRS[qui], UI.COULOIRS[plan or ""], Instance.new("Folder")
	d.Name = "Couloir"
	local mur, sol, bas = (autre or c).mur, (autre or c).sol, (autre or c).bas
	local function b(x, y, z, l, h, p, m, k)
		local q = Instance.new("Part")
		q.Name, q.Size, q.CFrame = "Couloir", Vector3.new(l, h, p), SCENE * CFrame.new(x, y, z)
		q.Color, q.Material = m[1]:Lerp(Color3.new(), k or 0), Enum.Material[m[2]]
		q.Anchored, q.CanCollide, q.CanTouch, q.CastShadow, q.Parent = true, false, false, true, d
		return q
	end
	b(0, -0.5, 32, 14, 1, 84, sol).Reflectance = 0.1 -- un sol humide : la lumière du fond y traîne
	b(0, 12.5, 32, 14, 1, 84, mur, 0.5)
	for _, s in { -1, 1 } do
		for k = 0, 5 do -- à gauche, une travée manque : de là vient une lumière rasante
			if not (s < 0 and k == 1) then
				b(s * 5.7, 6, k * 12, 1, 12, 12, mur, k * 0.06)
				b(s * 5.1, 1.3, k * 12, 0.4, 2.6, 12, bas)
			end
			b(s * 4.7, 6, k * 12 + 6 - s * 1.5, 1.5, 12, 1.7, mur, 0.18) -- les piliers ne se répondent pas
			b(s * 4.6, 0.7, k * 12 + 6 - s * 1.5, 1.9, 1.4, 2.1, bas)
			if k > 1 then
				b(s * 5.08, 4.2, k * 12 + 0.6, 0.3, 8.4, 4.4, bas, 0.45) -- les portes, fermées
				b(s * 4.98, 8.7, k * 12 + 0.6, 0.6, 0.6, 5.6, bas)
				b(s * 4.98, 4.3, k * 12 - 1.9, 0.6, 8.6, 0.6, bas)
				b(s * 4.98, 4.3, k * 12 + 3.1, 0.6, 8.6, 0.6, bas)
			end
		end
		b(s * 4.3, 6, 65, 3.6, 12, 1, mur, 0.1) -- la porte du fond
		b(s * 2.5, 4.7, 65, 0.5, 9.4, 1.4, bas)
	end
	for k = 1, 5 do -- des plafonniers morts
		b(k % 2 == 0 and 0.5 or -0.3, 11.9, k * 12 - 3, 4.4, 0.25, 1.8, { rgb(96, 98, 100), "SmoothPlastic" })
	end
	b(0, 10.7, 65, 5.4, 2.6, 1, mur, 0.1)
	b(0, 9.4, 65, 5.4, 0.5, 1.4, bas)
	b(0, 6, 79, 16, 14, 1, mur) -- la pièce d'où vient la lumière
	b(-5.4, 10.6, 12, 0.7, 2.8, 12, mur, 0.2)
	local chaise = CFrame.new(3.1, 0.9, 27) * T(78, 40, 0) -- une chaise renversée
	for _, q in { { 0, 0, 0, 1.9, 0.25, 1.9 }, { 0, 1.5, 0.85, 1.9, 2.8, 0.2 }, { -0.8, -1, -0.8, 0.22, 2, 0.22 }, { 0.8, -1, -0.8, 0.22, 2, 0.22 }, { -0.8, -1, 0.8, 0.22, 2, 0.22 }, { 0.8, -1, 0.8, 0.22, 2, 0.22 } } do
		b(0, 0, 0, q[4], q[5], q[6], { rgb(40, 28, 23), "Wood" }).CFrame = SCENE * chaise * CFrame.new(q[1], q[2], q[3])
	end
	local function lumiere(classe, place, props)
		local p = b(0, 0, 0, 0.2, 0.2, 0.2, mur)
		p.CFrame, p.Transparency, p.CastShadow = SCENE * place, 1, false
		local l = Instance.new(classe)
		for nom, v in props do
			l[nom] = v
		end
		l.Parent = p
		return l, p
	end
	local feux = {}
	feux.fond = lumiere("SpotLight", CFrame.lookAt(Vector3.new(0, 7, 77), Vector3.new(0, 4.4, 20)), { Color = c.fond, Brightness = 15, Range = 60, Angle = 62, Shadows = true, Face = Enum.NormalId.Front })
	feux.piece = lumiere("PointLight", CFrame.new(0, 7, 72), { Color = c.fond, Brightness = 3.8, Range = 16 })
	feux.flanc = lumiere("SpotLight", CFrame.lookAt(Vector3.new(-13, 7, 12), Vector3.new(6, 3, 17)), { Color = c.fond, Brightness = 10, Range = 36, Angle = 66, Shadows = true, Face = Enum.NormalId.Front })
	return d, feux, lumiere
end
function UI.portes(double) -- la tête et ce qu'elle porte, visages compris : les morceaux assez grands pour se voir
	local l = {}
	for _, p in double:FindFirstChild("Details") and double.Details:GetChildren() or {} do
		local quoi = p:IsA("BasePart") and p:GetAttribute("Membre")
		if quoi and (OUVERTS[quoi] or quoi == "Machoire" or quoi == "Palais" or quoi == "Crocs" or quoi == "Bois") then
			table.insert(l, p)
		end
	end
	return l
end
-- Un corps au complet ? Roblox n'envoie au joueur que ce qui est près de lui (StreamingEnabled) : celui du chasseur peut arriver en morceaux, ou pas du tout.
function UI.entier(corps)
	if not corps then
		return false
	end
	for _, nom in { "HumanoidRootPart", "Head", "UpperTorso", "LowerTorso", "LeftUpperArm", "RightUpperArm", "LeftHand", "RightHand", "LeftUpperLeg", "RightUpperLeg", "LeftFoot", "RightFoot" } do
		if not corps:FindFirstChild(nom) then
			return false
		end
	end
	if not corps:GetAttribute("Sculpte") then
		return true
	end
	local visage, yeux = false, 0
	for _, p in corps:GetDescendants() do
		visage = visage or p:IsA("BasePart") and OUVERTS[p:GetAttribute("Membre") or ""] ~= nil
		yeux += p.Name == "Eyes" and 1 or 0
	end
	return visage and yeux >= 2
end
-- Ses visages qui crient sont invisibles tout le reste de la partie : sans ça, Roblox ne les télécharge qu'au moment où ils doivent surgir.
function UI.precharger(liste)
	task.spawn(pcall, function()
		game:GetService("ContentProvider"):PreloadAsync(liste)
	end)
end
-- Le secours : si la scène n'a pas pu se jouer, son portrait surgit avec le cri. On n'est jamais pris dans un simple écran noir.
function UI.surgir(parent, qui, sons, f, secouer)
	for _, q in f.cri[qui] or f.cri.cerf do
		UI.son(q[1], q[2], q[3], q[4])
	end
	UI.son(sons.os, 0.9)
	secouer()
	-- Une vignette 3D : ni caméra, ni lumière du jeu, ni image envoyée. Rien ne peut la cacher.
	local fond = cadre(parent, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(5, 4, 7), ZIndex = 5 })
	local relief = UI.portrait(fond, qui == "cerf" and "chasseur" or qui, UDim2.fromScale(1, 1), UDim2.fromScale(0.5, 0.5), 5)
	relief:SetAttribute("Face", true)
	relief.AnchorPoint, relief.ZIndex, relief.Ambient, relief.LightColor = Vector2.new(0.5, 0.5), 6, rgb(48, 44, 58), rgb(214, 206, 196)
	local t0, doux = os.clock(), not UI.secousses
	repeat
		local t = os.clock() - t0
		local k = math.clamp(t / 1.1, 0, 1)
		local force = doux and 0 or 0.012 + 0.03 * k
		relief.Size = UDim2.fromScale(0.7 + 2 * k ^ 3, 0.7 + 2 * k ^ 3)
		relief.Position = UDim2.fromScale(0.5 + (math.random() - 0.5) * force, 0.5 + 0.12 * k + (math.random() - 0.5) * force)
		relief.Rotation = doux and 0 or (math.random() - 0.5) * 5 + 9 * k
		relief.Visible = doux or t > 0.9 or math.noise(t * 23, 1.7) < 0.22 -- la lumière tient mal
		task.wait()
	until t > 1.25
	fond:Destroy()
end
---------------------------------------------------------------- Les mises à mort

-- Trois fins, lisibles de l'autre bout d'un couloir : étranglé à bout de bras, plaqué au sol, traîné dans le noir. Demande du créateur (81.2) : jamais deux corps emmêlés, plus de tête détachée, rien qui ressemble à un jouet cassé.
-- Le chasseur tient sa proie loin de lui, du bras gauche, à mains nues, la tête baissée vers elle. test_morts.mjs, puis emmeles.py, dans outils : aucun maillage ne traverse l'autre, sauf la main qui serre.
-- Roblox réserve la violence crue aux plus de 18 ans : ni chair, ni plaie.
-- corps(t) : la pose du chasseur, sa tête levée, sa gueule (0 à 1). proie(t, m, r) : où est le raton, et sa pose.
-- m : { gauche, droite, bouche, avant }, les mains, la gueule et la direction du chasseur, dans le monde ; `fin` : { place, pose }, où son corps reste (CONFIG.gisant).
-- chocs : { instant, force } : la caméra encaisse. noir : la lumière saute, de quand à quand ; quand elle revient, il n'est plus là. meurt : l'instant où il cesse de lutter. monde, film : durées chez les témoins et chez la victime.
local function douce(a, b, t)
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * (3 - 2 * k)
end
local function sec(a, b, t) -- lent puis brutal : un coup part comme ça
	local k = math.clamp((t - a) / (b - a), 0, 1)
	return k * k * k
end
local HAUT = Vector3.yAxis
local function lutter(t, force) -- il s'accroche au poignet qui le serre, et donne des coups de pattes dans le vide
	local s, u = math.sin(t * 13) * force, math.sin(t * 9.3 + 1) * force
	return { LeftShoulder = T(128 + s * 9, 0, 24), RightShoulder = T(122 - s * 11, 0, -26), LeftElbow = T(58 + u * 10), RightElbow = T(62 - u * 10), LeftHip = T(16 + s * 34), RightHip = T(12 - s * 30), LeftKnee = T(-26 - u * 24), RightKnee = T(-26 + u * 24), Neck = T(16 + u * 5, u * 10), Waist = T(-6 * force + s * 4) }
end
local function inerte(t, elan) -- plus rien ne le tient : tout pend, et suit en retard
	local b = math.sin(t * 5) * (elan or 0)
	return { LeftShoulder = T(10 + b * 12, 0, -9), RightShoulder = T(14 + b * 9, 0, 8), LeftElbow = T(14), RightElbow = T(9), LeftHip = T(7 + b * 14), RightHip = T(3 + b * 9), LeftKnee = T(-14), RightKnee = T(-9), Neck = T(-34, 12, 16), Waist = T(-9, b * 4) }
end
local function meler(a, b, k) -- d'une pose à l'autre
	local p = {}
	for _, L in { a, b } do
		for nom in L do
			p[nom] = (a[nom] or CFrame.identity):Lerp(b[nom] or CFrame.identity, k)
		end
	end
	return p
end
local function tomber(t, depart, base, pose, m, duree) -- il lâche : le corps tombe d'un bloc et reste où il tombe
	if t < depart or not m.fin then
		return base, pose
	end
	local k = math.clamp((t - depart) / duree, 0, 1)
	return base:Lerp(m.fin[1], k * k), meler(pose, m.fin[2], math.min(k * 1.4, 1))
end
-- Les prises, calculées pour que les mains touchent ce qu'elles serrent, chez les trois chasseurs (bras au niveau du cou d'un raton levé devant eux).
local PRISES = {
	libre = { Waist = T(-7), Neck = T(7), LeftShoulder = T(14, 0, -10), RightShoulder = T(14, 0, 10), LeftElbow = T(22), RightElbow = T(26) },
	tenu = { Waist = T(-4, 14), Neck = T(7, -8), LeftShoulder = T(68, 40, 38), LeftElbow = T(0, 0, -5), RightShoulder = T(-28, 23, -10), RightElbow = T(8, 0, 37) }, -- à bout de bras, devant lui
	plaque = { Root = CFrame.new(0, -1.61, 0) * T(-2), Waist = T(-41), Neck = T(18), LeftShoulder = T(81, 33, 38), LeftElbow = T(2, 0, -37), RightShoulder = T(-15, 7, 26), RightElbow = T(47, 0, 5), LeftHip = T(-4), LeftKnee = T(-57), LeftAnkle = T(-21), RightHip = T(-6), RightKnee = T(-57), RightAnkle = T(44) }, -- accroupi, la main au sol
	traine = { Root = CFrame.new(0, -0.5, 0) * T(-6), Waist = T(-45), Neck = T(26), LeftShoulder = T(66, 39, 9), LeftElbow = T(8, 0, 17), RightShoulder = T(-12, 11, 29), RightElbow = T(27, 0, -18), LeftHip = T(6), LeftKnee = T(-28), LeftAnkle = T(18), RightHip = T(-6), RightKnee = T(-15), RightAnkle = T(-14) }, -- penché, il tire quelque chose au ras du sol
	seul = { Waist = T(-6), Neck = T(4, 0, 15), LeftShoulder = T(10, 0, -8), RightShoulder = T(10, 0, 8), LeftElbow = T(14), RightElbow = T(18) }, -- la lumière revient : il est seul, la tête penchée
}
local function jouerPrises(L, t) -- L : { instant, prise, brutal } ; entre deux, on glisse, ou on frappe
	for k = #L, 1, -1 do
		if t >= L[k][1] then
			local a, b = L[k], L[k + 1]
			return b and meler(PRISES[a[2]], PRISES[b[2]], (b[3] and sec or douce)(a[1], b[1], t)) or meler(PRISES[a[2]], {}, 0)
		end
	end
	return meler(PRISES.libre, {}, 0)
end
UI.gestes = { T = T, douce = douce, sec = sec, lutter = lutter, inerte = inerte, meler = meler, tomber = tomber } -- pour la vue du chasseur (Client)
UI.MORTS = {
	-- Étranglé : soulevé à bout de bras, il lutte, il ne lutte plus. La main s'ouvre, et il tombe comme un sac.
	gorge = { monde = 3.3, film = 3, chocs = { { 0.24, 0.45 }, { 1.58, 0.4 }, { 2.3, 1 } },
		sons = { { 0.22, "contre", 1.2 }, { 0.8, "tension", 1.1 }, { 1.56, "rupture", 1.5 }, { 2.28, "sol", 1.7 }, { 2.3, "chute", 1.1 } },
		corps = function(t)
			local p = jouerPrises({ { 0, "libre" }, { 0.24, "tenu", true }, { 2.35, "tenu" }, { 2.7, "libre" } }, t)
			local serre = douce(0.5, 1.5, t) * (t < 1.58 and 1 or 0)
			local coup = t > 1.52 and math.exp(-(t - 1.52) * 9) * math.sin(math.min((t - 1.52) * 26, math.pi)) or 0 -- un seul coup sec
			p.LeftShoulder = p.LeftShoulder * T(math.sin(t * 43) * 1.6 * serre + coup * 16)
			p.Neck = p.Neck * T(-24 * douce(2.2, 2.4, t) * (1 - douce(2.5, 2.7, t))) -- il le regarde par terre
			return p, 0, 0.12 + 0.3 * serre
		end,
		proie = function(t, m, r)
			local tenu = CFrame.lookAlong(m.gauche + m.avant * 0.72 - HAUT * (r.cou - 0.1), -m.avant)
			local debout = tenu.Rotation + Vector3.new(tenu.X, math.min((r.sol or tenu.Y - r.bas) + r.bas, tenu.Y), tenu.Z)
			local base = debout:Lerp(tenu, douce(0.2, 0.6, t))
			local mou = inerte(t, 1.3 * math.exp(-math.max(t - 1.62, 0) * 2))
			mou.Neck = T(-4, -14, -30) -- la tête roule sur l'épaule, pas dans son museau
			local pose = meler(lutter(t, 1 - douce(0.9, 1.55, t) * 0.8), mou, douce(1.52, 1.68, t))
			return tomber(t, 1.98, base, pose, m, 0.34)
		end },
	-- Plaqué : levé, puis écrasé au sol. Il se penche sur lui, appuie, et attend que ça ne bouge plus.
	lancer = { monde = 3.2, film = 2.9, chocs = { { 0.24, 0.4 }, { 0.72, 1.2 }, { 1.58, 0.8 } },
		sons = { { 0.22, "contre", 1.1 }, { 0.72, "choc", 2 }, { 0.74, "sol", 1.5 }, { 1.1, "tension", 0.9 }, { 1.58, "rupture", 1.6 }, { 1.6, "choc", 1.2 } },
		corps = function(t, c)
			local p = jouerPrises({ { 0, "libre" }, { 0.22, "tenu", true }, { 0.5, "tenu" }, { 0.72, "plaque", true }, { 1.86, "plaque" }, { 2.3, "libre" } }, t)
			local appuie = douce(1.35, 1.5, t) - sec(1.5, 1.58, t) * 1.2 + douce(1.6, 1.9, t) * 0.4
			if p.Waist and t > 0.72 and t < 2.3 then
				p.Waist = p.Waist * T(appuie * 7)
				local face = c and c.genre and c.genre ~= "cerf" and -26 or 0 -- le museau du cerf est long : lui seul garde la tête relevée
				p.Neck = p.Neck * T(16 * douce(1.72, 1.92, t) + face * douce(0.7, 1, t), 0, 14 * douce(0.9, 1.3, t)) -- la tête penche : il l'observe
			end
			return p, 0, t > 0.6 and t < 2 and 0.35 or 0.12
		end,
		proie = function(t, m, r)
			local cote = m.avant:Cross(HAUT)
			local tenu = CFrame.lookAlong(m.gauche + m.avant * 0.62 - HAUT * (r.cou - 0.1), -m.avant)
			-- Sur le dos, en travers, la gorge sous la main : de n'importe où, on voit deux corps.
			local sol = (r.sol or m.gauche.Y - 1.2) + 0.55
			local couche = CFrame.lookAlong(Vector3.new(m.gauche.X, sol, m.gauche.Z) + m.avant * 0.55 - cote * r.cou, HAUT, cote)
			local k = sec(0.5, 0.72, t)
			local base = tenu:Lerp(couche, k)
			local vie = 1 - douce(1.1, 1.6, t) * 0.7
			local lutte = lutter(t, vie)
			-- Au sol, il est plaqué, bras écartés : il frappe le plancher, sans jamais croiser son museau.
			local s, bas = math.sin(t * 17) * 13 * vie, sec(0.42, 0.62, t)
			for cle, au in { LeftShoulder = T(0, 0, -72 + s) * T(0, 90), LeftElbow = T(44 - s), RightShoulder = T(0, 0, 66 + s) * T(0, -90), RightElbow = T(38 + s), LeftHip = T(4 + s * 0.6, 0, -9), RightHip = T(6 - s * 0.6, 0, 12), LeftKnee = T(-14 - s), RightKnee = T(-22 + s) } do
				lutte[cle] = (lutte[cle] or CFrame.identity):Lerp(au, bas)
			end
			local mou = inerte(t, 0.3)
			mou.Neck = T(14, -8, 8) -- la tête part en arrière, loin de son museau
			local pose = meler(lutte, mou, douce(1.56, 1.7, t))
			return tomber(t, 1.9, base, pose, m, 0.3)
		end },
	-- Traîné : fauché, pris par la patte, tiré en arrière, deux fois. Puis il lâche, et le corps reste là.
	ombre = { monde = 3.1, film = 2.7, chocs = { { 0.34, 1 }, { 0.68, 0.35 }, { 1.12, 0.45 } },
		sons = { { 0.3, "sol", 1.6 }, { 0.34, "chute", 1 }, { 0.66, "dechire", 0.9 }, { 1.1, "dechire", 1.1 }, { 1.4, "rupture", 1.4 }, { 1.72, "sol", 1 } },
		corps = function(t)
			local p = jouerPrises({ { 0, "libre" }, { 0.32, "traine", true }, { 1.6, "traine" }, { 1.75, "seul" }, { 2.5, "seul" } }, t)
			local pas = math.sin(t * 9) * douce(0.55, 0.7, t) * (1 - douce(2.2, 2.4, t)) -- deux tractions, à reculons, puis il revient
			p.Root = CFrame.new(0, 0, (0.6 * douce(0.58, 0.86, t) + 0.8 * douce(1.02, 1.4, t)) * (1 - douce(1.8, 2.4, t))) * (p.Root or CFrame.identity)
			p.LeftHip, p.RightHip = (p.LeftHip or CFrame.identity) * T(pas * 16), (p.RightHip or CFrame.identity) * T(-pas * 16)
			return p, 0, t < 1.6 and 0.3 or 0.1
		end,
		proie = function(t, m, r)
			local cote = m.avant:Cross(HAUT)
			local sol = (r.sol or m.gauche.Y - 1.1) + 0.55
			-- À plat ventre, les pieds vers le chasseur, les bras tendus vers la sortie : il griffe le plancher.
			local couche = CFrame.lookAlong(Vector3.new(m.gauche.X, sol, m.gauche.Z) + m.avant * (r.bas + 0.65), -HAUT, m.avant)
			local debout = CFrame.lookAlong(Vector3.new(couche.X, (r.sol or sol - 0.55) + r.bas, couche.Z), m.avant)
			local base = debout:Lerp(couche, sec(0.12, 0.34, t))
			local s = math.sin(t * 15)
			local leve = math.deg(math.asin(math.clamp((m.gauche.Y - sol - 0.4) / 1.8, 0, 0.8))) -- une jambe, tirée jusqu'à la main qui la tient
			local pose = { LeftShoulder = T(186 + s * 9, 0, 8), RightShoulder = T(186 - s * 9, 0, -8), LeftElbow = T(5 - s * 5), RightElbow = T(5 + s * 5), RightHip = T(-leve), LeftHip = T(-6 + s * 5), RightKnee = T(-4), LeftKnee = T(-40 - s * 20), Neck = T(30, s * 12), Waist = T(9, 0, s * 5) }
			return tomber(t, 1.58, base, meler(lutter(t, 0.6 * (1 - douce(1, 1.45, t))), pose, douce(0.15, 0.4, t)), m, 0.36)
		end },
}
-- La caméra de la victime, dans le couloir : d'où elle part, où elle arrive, ce qu'elle vise, son champ. Le chasseur est à douze studs.
local CADRES = {
	gorge = { Vector3.new(-0.4, 3.4, -3), Vector3.new(-0.5, 3.6, -1.4), Vector3.new(-0.1, 3.8, 11), 46 },
	lancer = { Vector3.new(-0.6, 3.4, -2.6), Vector3.new(-0.6, 2.8, -0.8), Vector3.new(-0.1, 2.8, 11), 46 },
	ombre = { Vector3.new(1.4, 3.6, -3.4), Vector3.new(1.1, 3.2, -1.8), Vector3.new(-0.3, 2.7, 11), 44 },
}
-- Ce que la lumière perd à l'instant t (0 : rien, 1 : tout).
function UI.noirceur(M, t)
	return M.noir and math.clamp((t - M.noir[1]) / 0.07, 0, 1) * (1 - math.clamp((t - M.noir[2]) / 0.35, 0, 1)) or 0
end
function UI.eteindre(k) -- chez ceux qui sont tout près, dans la vraie maison
	local e = Lighting:FindFirstChild("Noir")
	if not e and k > 0 then
		e = Instance.new("ColorCorrectionEffect")
		e.Name, e.Parent = "Noir", Lighting
	end
	if e then
		e.Brightness = -k * (UI.secousses and 1 or 0.7)
		if k <= 0 then
			e:Destroy()
		end
	end
end
-- Ce qui gicle ou s'écroule. Chaque éclat suit une courbe calculée d'avance : pas de physique, donc la même chose partout, même dans une vignette 3D. Du tissu, du plâtre, et des gouttes presque noires.
-- o : couleurs, taille { min, max }, elan (vitesse commune), souffle (vitesse au hasard), sol (hauteur où ils se posent), vie (secondes), plat (des copeaux), matiere. Rend la fonction qui les place, vraie tant qu'il en reste.
function UI.eclater(parent, ou, n, o)
	local alea, L = Random.new(), {}
	for k = 1, n do
		local t = alea:NextNumber(o.taille[1], o.taille[2])
		local p = Instance.new("Part")
		p.Name, p.Material, p.Color = "Eclat", Enum.Material[o.matiere or "SmoothPlastic"], o.couleurs[k % #o.couleurs + 1]:Lerp(rgb(12, 11, 12), alea:NextNumber(0, 0.3))
		p.Size = Vector3.new(t, t * alea:NextNumber(o.plat and 0.12 or 0.5, o.plat and 0.3 or 0.9), t * alea:NextNumber(0.5, 1.1))
		p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.CastShadow, p.CFrame, p.Parent = true, false, false, false, t > 0.5, CFrame.new(ou), parent
		local v = (o.elan or Vector3.zero) * alea:NextNumber(0.5, 1.2) + alea:NextUnitVector() * o.souffle * alea:NextNumber(0.35, 1)
		local tombe = o.sol and math.max(ou.Y - o.sol - t * 0.3, 0) or nil
		local pose = tombe and (v.Y + math.sqrt(v.Y * v.Y + 2 * 34 * tombe)) / 34 or math.huge -- l'instant où il touche le sol
		L[k] = { p, v, CFrame.Angles(alea:NextNumber(0, 6), alea:NextNumber(0, 6), 0), alea:NextUnitVector() * alea:NextNumber(4, 15), pose, (o.vie or 1.4) * alea:NextNumber(0.7, 1.2) }
	end
	return function(t)
		local reste = false
		for _, q in L do
			local p, u = q[1], math.min(t, q[5])
			if p.Parent and t < q[6] then
				reste = true
				local tour = CFrame.fromAxisAngle(q[4].Unit, q[4].Magnitude * u)
				p.CFrame = CFrame.new(ou + q[2] * u - Vector3.yAxis * 17 * u * u) * tour * q[3]
				p.Transparency = math.clamp((t - q[6] + 0.35) / 0.35, 0, 1)
			elseif p.Parent then
				p:Destroy()
			end
		end
		return reste
	end
end
-- Une grosse bouffée de poussière, qui voile l'image puis retombe ; et des grains qui flottent après elle.
function UI.poussiere(parent, ou, n, taille, couleur, vie)
	local a = Instance.new("Part")
	a.Name, a.Size, a.Transparency, a.Anchored, a.CanCollide, a.CanTouch, a.CanQuery, a.CFrame, a.Parent = "Poussiere", Vector3.one * 0.2, 1, true, false, false, false, CFrame.new(ou), parent
	for k, d in { { n, taille, vie, 0.42, 7 }, { n * 2, 0.09, vie * 2.4, 0.3, 3 } } do
		local e = Instance.new("ParticleEmitter")
		local planche = k == 1 and CONFIG.Effets.fumee > 0
		e.Enabled, e.Texture = false, planche and "rbxassetid://" .. CONFIG.Effets.fumee or k == 1 and "rbxasset://textures/particles/smoke_main.dds" or "rbxasset://textures/particles/sparkles_main.dds"
		if planche then
			e.FlipbookLayout, e.FlipbookMode = Enum.ParticleFlipbookLayout.Grid4x4, Enum.ParticleFlipbookMode.OneShot
		end
		e.Lifetime, e.Speed, e.SpreadAngle, e.Rotation = NumberRange.new(d[3] * 0.6, d[3]), NumberRange.new(d[5] * 0.3, d[5]), Vector2.new(180, 180), NumberRange.new(0, 360)
		e.Size = k == 1 and NumberSequence.new({ NumberSequenceKeypoint.new(0, d[2] * 0.5), NumberSequenceKeypoint.new(0.2, d[2] * 1.5), NumberSequenceKeypoint.new(1, d[2] * 2.4) }) or NumberSequence.new(d[2])
		e.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, d[4]), NumberSequenceKeypoint.new(0.35, d[4] + 0.2), NumberSequenceKeypoint.new(1, 1) })
		e.Color, e.LightInfluence, e.Drag, e.Acceleration, e.Parent = ColorSequence.new(couleur), 0.6, 4, Vector3.new(0, k == 1 and 0.6 or -0.4, 0), a
		e:Emit(d[1])
	end
	Debris:AddItem(a, vie * 2.6)
end
-- Un corps lancé à pleine force dans un mur : le plâtre éclate, la poussière sort, des fissures restent un moment. Rend tout de suite la main.
function UI.impact(ou, normale, couleur, force)
	local doigt = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local dossier = Instance.new("Folder")
	dossier.Name, dossier.Parent = "Impact", workspace
	local sol = workspace:Raycast(ou + normale * 1.5, Vector3.new(0, -14, 0))
	local clair = couleur:Lerp(rgb(206, 200, 190), 0.4)
	local n = math.ceil((doigt and 9 or 20) * force)
	local place = UI.eclater(dossier, ou + normale * 0.4, n, { couleurs = { couleur, couleur:Lerp(rgb(20, 18, 18), 0.5), clair }, taille = { 0.25, 0.95 }, elan = normale * 13 * force + Vector3.new(0, 7, 0), souffle = 11 * force, sol = sol and sol.Position.Y or ou.Y - 6, vie = 5, matiere = "Slate" })
	UI.poussiere(dossier, ou + normale * 1.2, doigt and 6 or 14, 2.6 * force, clair, 1.7)
	local mur = CFrame.lookAlong(ou, normale)
	for k = 1, 9 do -- les fissures, en étoile
		local a, l = k * 0.7 + math.random() * 0.5, (0.8 + math.random() * 1.9) * force
		local f = Instance.new("Part")
		f.Name, f.Size, f.Color, f.Material = "Fissure", Vector3.new(l, 0.05 + math.random() * 0.09, 0.04), couleur:Lerp(rgb(8, 7, 8), 0.86), Enum.Material.Slate
		f.Anchored, f.CanCollide, f.CanTouch, f.CanQuery, f.CastShadow = true, false, false, false, false
		f.CFrame, f.Parent = mur * CFrame.Angles(0, 0, a) * CFrame.new(l / 2 + 0.12, 0, -0.03), dossier
	end
	task.spawn(function()
		local t0 = os.clock()
		while place(os.clock() - t0) do
			task.wait()
		end
		task.wait(4)
		dossier:Destroy()
	end)
end
-- Le double du raton, prêt à être manié : sa pose, sa colonne, ses étoiles. `parent` : où le mettre.
function UI.proie(source, parent)
	local m = source:Clone()
	local r = { modele = m, parent = parent, blocs = {}, gerbes = {}, suite = 1, coups = 1, bas = 3 }
	for _, p in m:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.LocalTransparencyModifier = true, false, false, false, 0
			p.Transparency = p:GetAttribute("Avant") or p.Transparency
			table.insert(r.blocs, p)
		elseif p:IsA("Decal") then -- le visage d'une tête d'avatar classique
			p.LocalTransparencyModifier, p.Transparency = 0, p:GetAttribute("Avant") or p.Transparency
		end
	end
	Catalogue.grimacer(m, "Effroi")
	r.poils = { rgb(112, 106, 98), rgb(38, 35, 40), rgb(74, 70, 80) } -- des lambeaux de tissu
	r.poser = UI.articuler(m)
	r.poser(CFrame.identity, {})
	local buste = m.UpperTorso
	r.cou = buste.Position.Y + buste.Size.Y * 0.42 -- au-dessus de sa racine
	local pied = m:FindFirstChild("LeftFoot")
	r.bas = pied and pied.Size.Y / 2 - pied.Position.Y or 3 -- sa racine au-dessus du sol, debout
	m.Parent = parent
	return r
end
-- Sa vraie place et son vrai geste à l'instant de la prise ; et de combien le corps, une fois couché, monte ou descend pour toucher le sol (comme E.coucher, au serveur). `fin[3]` : sa place, dite par le serveur, qui l'a déjà emmené ailleurs.
function UI.partir(r, source, fin)
	if not fin then
		return
	end
	if fin[3] then
		local ici, sens = fin[3].Position, fin[3].LookVector * Vector3.new(1, 0, 1)
		r.depart = CFrame.lookAlong(Vector3.new(ici.X, r.sol + r.bas, ici.Z), sens.Magnitude > 0.1 and sens or Vector3.zAxis)
		r.geste = {}
		for _, l in source:GetDescendants() do
			if l:IsA("AnimationConstraint") then
				r.geste[l.Name] = l.Transform
			end
		end
	end
	r.pose_ = CONFIG.poserAuSol(r.modele, r.poser, fin[1], CONFIG.pose(fin[2]))
	r.poser(r.depart or fin[1], r.geste or {})
end
-- Ce qui part de lui, à quel instant : { instant, gouttes, souffle, touffes }.
UI.GICLEES = {
	gorge = { { 0.26, 0, 5, 5 }, { 1.58, 3, 4 } },
	lancer = { { 0.72, 3, 7, 9 }, { 1.58, 5, 6, 4 } },
	ombre = { { 0.34, 0, 6, 8 }, { 0.68, 2, 4, 3 }, { 1.12, 2, 4, 3 } },
}
function UI.gicler(L, t, r, m)
	while L[r.suite] and t >= L[r.suite][1] do
		local q, buste = L[r.suite], r.modele.UpperTorso
		r.suite += 1
		local ou = buste.Position + buste.CFrame.UpVector * buste.Size.Y * 0.45
		table.insert(r.gerbes, { t, UI.eclater(r.parent, ou, q[2], { couleurs = { rgb(52, 9, 11), rgb(34, 6, 8) }, taille = { 0.04, 0.11 }, elan = m.avant * 2 + HAUT * 2, souffle = q[3], sol = r.sol, vie = 1.3 }) })
		if q[4] then
			table.insert(r.gerbes, { t, UI.eclater(r.parent, ou, q[4], { couleurs = r.poils, taille = { 0.08, 0.24 }, elan = HAUT * 2, souffle = q[3] * 0.6, sol = r.sol, vie = 1.5, plat = true, matiere = "Fabric" }) })
		end
	end
	for k = #r.gerbes, 1, -1 do
		if not r.gerbes[k][2](t - r.gerbes[k][1]) then
			table.remove(r.gerbes, k)
		end
	end
end
-- L'image de la mise à mort à l'instant t. Rend la force du choc qui vient d'arriver, ou nil.
function UI.executer(genre, t, r, m, M) -- M : une autre chorégraphie, celle que voit le chasseur
	M = M or UI.MORTS[genre]
	local base, pose = M.proie(t, m, r)
	if r.depart and t < 0.3 then -- il part de là où il était, dans le geste qu'il faisait
		local k = douce(0, 0.3, t)
		base, pose = r.depart:Lerp(base, k), meler(r.geste, pose, k)
	end
	if m.fin and t > 1.5 then
		base += HAUT * (r.pose_ or 0) * douce(1.6, 2.3, t)
	end
	r.poser(base, pose)
	local visage = t > (M.meurt or 1.62) and "Clin" or r.coups > 1 and "Cri" or "Effroi"
	if visage == "Cri" and t * 2.3 % 1 < 0.22 then -- il reprend son souffle entre deux cris
		visage = "Tremble"
	end
	local dt = t - (r.vu or t)
	r.vu = t
	Catalogue.grimacer(r.modele, visage, dt)
	UI.gicler(M.gicle or UI.GICLEES[genre], t, r, m)
	if M.noir and t > M.noir[1] + 0.1 then
		r.modele.Parent = nil -- emporté
	end
	local choc = M.chocs[r.coups]
	if choc and t >= choc[1] then
		r.coups += 1
		if choc[2] > 0.7 and r.sol then -- le sol encaisse aussi
			local ici = r.modele.UpperTorso.Position
			UI.poussiere(r.parent, Vector3.new(ici.X, r.sol + 0.3, ici.Z), 9, 1.7, rgb(120, 114, 108), 1.1)
		end
		return choc[2]
	end
	return nil
end
-- Chez un chasseur : où sont ses mains et sa gueule. Rend nil si le corps n'est pas là en entier.
function UI.prises(corps)
	local g, d, t = corps:FindFirstChild("LeftHand"), corps:FindFirstChild("RightHand"), corps:FindFirstChild("Head")
	local base = corps:FindFirstChild("HumanoidRootPart")
	if not (g and d and t and base) then
		return nil
	end
	local sens = base.CFrame.LookVector * Vector3.new(1, 0, 1)
	return { gauche = g.Position, droite = d.Position, bouche = t.Position + t.CFrame.LookVector * t.Size.Z * 0.45 + HAUT * 0.2, avant = sens.Magnitude > 0.1 and sens.Unit or -Vector3.zAxis }
end
function UI.bruitage(nom, volume, ou) -- un bruit de mise à mort, dans le monde si on dit où
	local id = CONFIG.Effets[nom] or 0
	if id == 0 then
		return
	end
	local s = Instance.new("Sound")
	s.Name, s.SoundId, s.Volume, s.PlaybackSpeed, s.SoundGroup, s.RollOffMaxDistance, s.Parent = "Bruitage", "rbxassetid://" .. id, volume, 0.95 + math.random() * 0.1, UI.effets, 110, ou or script
	s:Play()
	Debris:AddItem(s, 6)
end
-- Le reste, dit par le serveur : { place du corps, nom de la pose }. Rend { place, pose }.
function UI.reste(fin)
	return fin and { fin[1], CONFIG.pose(fin[2]) }
end
-- C'est fini. Il ne bouge plus, puis sa tête se tourne vers le vivant le plus proche, le même pour tout le monde.
function UI.epier(M, t, c)
	local p = M.corps(t, c)
	local k = douce(M.monde - 1.05, M.monde - 0.6, t)
	local but, loin = nil, 60
	for _, j in k > 0 and c and c.racine and UI.bandits() or {} do
		local h = j:GetAttribute("Statut") == "actif" and j.Character and j.Character:FindFirstChild("HumanoidRootPart")
		local d = h and h ~= c.racine and (h.Position - c.racine.Position).Magnitude or math.huge
		if d < loin then
			but, loin = h, d
		end
	end
	if but then
		local v = c.racine.CFrame:PointToObjectSpace(but.Position)
		local yaw = math.clamp(math.deg(math.atan2(-v.X, -v.Z)), -100, 100)
		p.Waist = (p.Waist or CFrame.identity):Lerp(T(-6, yaw * 0.35), k)
		p.Neck = (p.Neck or CFrame.identity):Lerp(T(2, yaw * 0.65, 16), k)
	end
	return p
end
-- Chez les témoins : rien d'un film (demande du créateur, 98.3). Le vrai chasseur, à sa vraie place, prend la pose (attribut Pose, script Client) ; sa proie part de l'endroit et du geste où elle était, et son corps reste où il tombe.
-- Ni lumière, ni voile, ni noir ajoutés : ce qu'on voit est la pièce telle qu'elle est.
function UI.assister(genre, chasseur, source, fin)
	local M = UI.MORTS[genre]
	if not (M and chasseur and source and source:FindFirstChild("Head") and source:FindFirstChild("UpperTorso") and UI.prises(chasseur)) then
		return
	end
	local dossier = Instance.new("Folder")
	dossier.Name, dossier.Parent = "Proie", workspace
	local r = UI.proie(source, dossier)
	r.sol = chasseur.HumanoidRootPart.Position.Y - 3
	UI.partir(r, source, fin)
	local arme, lames = chasseur:FindFirstChild("Hache", true), {}
	for _, p in arme and arme:GetDescendants() or {} do -- à mains nues : son arme passait à travers le corps du raton
		if p:IsA("BasePart") then
			table.insert(lames, p)
		end
	end
	if arme and arme:IsA("BasePart") then
		table.insert(lames, arme)
	end
	local t0, dits, vu = os.clock(), 0, false
	while os.clock() - t0 < M.monde and chasseur:IsDescendantOf(workspace) do
		local t, m = os.clock() - t0, UI.prises(chasseur)
		if not m then
			break
		end
		m.fin = UI.reste(fin)
		for _, p in lames do
			p.LocalTransparencyModifier = 1
		end
		local choc = UI.executer(genre, t, r, m)
		if choc then
			if choc > 0.7 then -- le plafond le sent passer
				local haut = workspace:Raycast(chasseur.Head.Position, HAUT * 14)
				if haut then
					UI.poussiere(dossier, haut.Position - HAUT * 0.3, 8, 1.4, rgb(150, 144, 134), 1.6)
				end
			end
		end
		if t > M.monde - 0.95 and not vu then -- il a fini. Il t'a senti
			vu = true
			UI.bruitage("souffle", 1.7, chasseur.Head)
		end
		if choc and UI.trembler then
			UI.trembler(choc * 0.35 * math.clamp(1 - (camera.CFrame.Position - chasseur.Head.Position).Magnitude / 45, 0, 1))
		end
		while M.sons[dits + 1] and t >= M.sons[dits + 1][1] do
			dits += 1
			UI.bruitage(M.sons[dits][2], M.sons[dits][3], chasseur.Head)
		end
		task.wait()
	end
	for _, p in lames do
		p.LocalTransparencyModifier = 0
	end
	-- Le corps que pose le serveur prend la place de celui-ci, au même endroit : on ne lâche l'un que quand l'autre est là.
	local maison, place = workspace:FindFirstChild("Maison"), fin and fin[1].Position
	local function arrive()
		for _, c in maison and maison:GetChildren() or {} do
			local h = c.Name == "CorpsMou" and c:FindFirstChild("HumanoidRootPart")
			if h and (h.Position - place).Magnitude < 3 then
				return true
			end
		end
		return false
	end
	local t1 = os.clock()
	while place and os.clock() - t1 < 0.8 and not arrive() do
		task.wait()
	end
	dossier:Destroy()
end
-- Le chasseur, tête la première, au bout de sa charge : le plâtre vole.
function UI.fracas(depart, sens, portee)
	local q = RaycastParams.new()
	q.FilterType, q.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local ignores = {}
	for _, j in Players:GetPlayers() do
		table.insert(ignores, j.Character)
	end
	for _, etiquette in { "CerfBot", "Complice" } do
		for _, m in game:GetService("CollectionService"):GetTagged(etiquette) do
			table.insert(ignores, m)
		end
	end
	q.FilterDescendantsInstances = ignores
	local r = workspace:Raycast(depart, sens.Unit * portee, q)
	if r and r.Instance then
		UI.impact(r.Position, r.Normal, r.Instance.Color, 1)
	end
end
-- Le plateau de tournage : le couloir, ses lumières, une caméra tenue, l'écran vidé. Presque tout reste dans l'ombre : on devine avant de voir.
local function plateau(qui)
	local camera, partie, c = workspace.CurrentCamera, game:GetService("ReplicatedStorage"):FindFirstChild("PartieEnCours"), UI.COULOIRS[qui]
	local P = {}
	local lumiere
	P.decor, P.feux, lumiere = UI.couloir(qui, partie and partie:GetAttribute("Plan"))
	P.lampe, P.porteur = lumiere("SpotLight", CFrame.identity, { Color = c.lampe, Brightness = 0, Range = 34, Angle = 82, Shadows = true, Face = Enum.NormalId.Front })
	P.reflet, P.pres = lumiere("PointLight", CFrame.identity, { Color = c.fond:Lerp(Color3.new(1, 1, 1), 0.45), Brightness = 0, Range = 9 })
	P.decor.Parent = workspace
	P.flou, P.teinte = Instance.new("BlurEffect"), Instance.new("ColorCorrectionEffect")
	P.flou.Name, P.flou.Size, P.flou.Parent = "Peur", 0, Lighting
	P.teinte.Name, P.teinte.Contrast, P.teinte.Saturation, P.teinte.TintColor, P.teinte.Parent = "Peur", 0.26, c.sat, c.teinte, Lighting
	local avant, cachees = { ExposureCompensation = Lighting.ExposureCompensation, Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness, FogStart = Lighting.FogStart, FogEnd = Lighting.FogEnd, FogColor = Lighting.FogColor }, {}
	Lighting.ExposureCompensation = 0 -- déjà réglée pour l'ombre
	Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness, Lighting.FogStart, Lighting.FogEnd, Lighting.FogColor = rgb(15, 14, 20), rgb(15, 14, 20), 0, 8, 130, c.fond:Lerp(Color3.new(), 0.88) -- un air épais, qui prend
	for _, g in ecran:GetChildren() do -- ni temps, ni poche : rien entre lui et toi
		if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "Scene" and g.Name ~= "Grain" and g.Name ~= "Noir" and g.Name ~= "Journal" and g.Name ~= "Passage" and g.Name ~= "Secours" then
			cachees[g], g.Enabled = true, false
		end
	end
	UI.caches = cachees
	local typeAvant, champAvant, placeAvant = camera.CameraType, camera.FieldOfView, camera.CFrame
	UI.happe = true -- les pattes du joueur disparaissent (Client)
	camera.CameraType = Enum.CameraType.Scriptable
	-- La caméra est reposée en tout dernier, à chaque image : aucun autre script, ni la caméra de Roblox, ne peut nous sortir de la scène.
	local images = game:GetService("RunService")
	function P.viser(cf, champ)
		P.vue = { cf, champ }
		camera.CFrame, camera.FieldOfView = cf, champ
	end
	images:BindToRenderStep("Peur", Enum.RenderPriority.Last.Value, function()
		if P.vue then
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame, camera.FieldOfView = P.vue[1], P.vue[2]
		end
	end)
	function P.rendre()
		P.vue = nil
		images:UnbindFromRenderStep("Peur")
		P.decor:Destroy()
		P.flou:Destroy()
		P.teinte:Destroy()
		for nom, v in avant do
			Lighting[nom] = v
		end
		UI.caches = nil
		for g in cachees do
			g.Enabled = g:GetAttribute("Voulu") ~= false
		end
		UI.happe = nil
		camera.CameraType, camera.FieldOfView, camera.CFrame = typeAvant ~= Enum.CameraType.Scriptable and typeAvant or Enum.CameraType.Custom, champAvant, placeAvant
	end
	return P
end
-- rideau(vrai) : l'écran noir, seulement quand on repart. Rend faux si la scène a raté.
-- `proie`, `genre` : le corps du joueur et la mise à mort tirée par le serveur ; elle se joue dans le même couloir, après la morsure.
function UI.jumpscare(rideau, source, sons, f, secouer, proie, genre)
	UI.scene = { images = 0 } -- ce qui s'est vraiment passé, pour la ligne de contrôle des admins (Client)
	local camera = workspace.CurrentCamera
	local double = source:Clone()
	for _, p in double:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.LocalTransparencyModifier, p.CanCollide, p.CanTouch = true, 0, false, false
			p.Transparency = p:GetAttribute("Avant") or p.Transparency
		end
	end
	local qui, sculpte = double:GetAttribute("Chasseur") or "cerf", double:GetAttribute("Sculpte")
	local doux = not UI.secousses
	local arme = double:FindFirstChild("Hache", true)
	if arme then
		arme:Destroy() -- les mains nues : ce sont elles qui viennent vers toi
	end
	local bouger = UI.articuler(double)
	bouger(SCENE, {}, 0, 2)
	if not sculpte then -- encore en cubes : il se déplace d'un bloc, gueule ouverte
		UI.gueule(double)
		local blocs = {}
		for _, p in double:GetDescendants() do
			if p:IsA("BasePart") then
				blocs[p] = SCENE:ToObjectSpace(p.CFrame)
			end
		end
		bouger = function(base)
			for p, place in blocs do
				p.CFrame = base * place
			end
		end
	end
	local visages, yeux, pieds = {}, {}, {} -- la même tête, la gueule de plus en plus ouverte (UI.visage)
	for _, p in double:GetDescendants() do
		if p:IsA("BasePart") then
			if p.Name == "Eyes" then
				table.insert(yeux, p)
			elseif OUVERTS[p:GetAttribute("Membre") or ""] and p.Parent.Name == "Details" then
				visages[p:GetAttribute("Membre")] = p
			end
			if p.Name == "LeftFoot" or p.Name == "RightFoot" then
				table.insert(pieds, p)
			end
		end
	end
	local haut = double:GetAttribute("Visage") or double.Head.Size.Y * 0.5
	local function regard() -- entre ses deux yeux, et de combien il penche la tête
		local a, b = yeux[1], yeux[2]
		if not (sculpte and a and b) then
			return double.Head.Position + Vector3.yAxis * haut, 0
		end
		local e = a.Position - b.Position
		return (a.Position + b.Position) / 2, math.abs(e.X) > 0.05 and -e.Y / e.X or 0
	end
	local function hauteur() -- le dessous du pied le plus bas
		local y = math.huge
		for _, p in pieds do
			local r = p.CFrame
			y = math.min(y, p.Position.Y - (math.abs(r.RightVector.Y) * p.Size.X + math.abs(r.UpVector.Y) * p.Size.Y + math.abs(r.LookVector.Y) * p.Size.Z) / 2)
		end
		return y < math.huge and y or double.HumanoidRootPart.Position.Y - 3
	end

	-- La scène, et l'image : tout est rendu tel quel à la fin.
	local P = plateau(qui)
	local decor, feux, lampe, porteur, reflet, pres, flou, teinte = P.decor, P.feux, P.lampe, P.porteur, P.reflet, P.pres, P.flou, P.teinte
	local ok, erreur = pcall(function() -- quoi qu'il arrive, l'écran, la lumière et la caméra reviennent
		local oeil, horloge, puissance = Vector3.new(0, 3.9, 0), 0, 0
		local function montrer(cf, champ)
			P.viser(SCENE * cf, champ)
			UI.scene.images += 1
			UI.scene.corps = double.Parent ~= nil and double:FindFirstChild("Head") ~= nil
			UI.scene.camera = camera.CameraType.Name
			porteur.CFrame = camera.CFrame * CFrame.new(0.5, -0.8, 0.3) * T(1.5, 0.8)
			if UI.temoin then
				UI.temoin(double, camera, decor, horloge)
			end
			task.wait()
		end
		local function allumer(fond, main)
			feux.fond.Enabled, feux.piece.Enabled, feux.flanc.Enabled = fond > 0, fond > 0, fond > 0 or main > 0
			puissance = main * 3
			lampe.Brightness = puissance
		end
		local function jouer(pas, mouvement)
			if pas.son then
				local bruit = UI.son(pas.son[1], pas.son[2], pas.son[3], pas.son[4])
				task.delay(pas.d + 0.3, function() bruit:Destroy() end) -- coupé net avec l'image
			end
			double.Parent = not pas.vide and decor or nil
			rideau(pas.noir == true)
			allumer(pas.fond or 0, pas.lampe or 0)
			local t0, t = os.clock(), 0
			repeat
				t = os.clock() - t0
				horloge += 0.016
				mouvement(math.clamp(t / pas.d, 0, 1), t)
			until os.clock() - t0 >= pas.d or pas.passe and pas.passe.fait
		end
		local PAS = { LeftHip = 1, RightHip = -1, LeftShoulder = -0.8, RightShoulder = 0.8 }
		for _, pas in UI.PEURS[UI.essai or "complet"](qui) do -- avant le cri
			if doux and pas.noir then
				pas.d = math.max(pas.d, 0.3) -- jamais de clignotement rapide
			end
			jouer(pas, function(u, t)
				if pas.noir then
					task.wait()
					return
				end
				if not pas.vide then
					local pose, k = UI.POSES[pas.pose], pas.court and math.min(u / 0.68, 1) or u
					if pas.court and k < 1 then -- de grandes enjambées, les bras en avant ; puis il s'arrête net, et tremble
						pose = table.clone(pose)
						for nom, s in PAS do
							pose[nom] = pose[nom] * T(math.sin(t * 19) * 36 * s)
						end
						pose.LeftKnee, pose.RightKnee = T(-34 - 26 * math.cos(t * 19)), T(-34 + 26 * math.cos(t * 19))
					end
					local z = pas.z + ((pas.z2 or pas.z) - pas.z) * (pas.court and k ^ 1.4 or u)
					UI.visage(visages, (pas.v or 0) + ((pas.v2 or pas.v or 0) - (pas.v or 0)) * u)
					if pas.repete and t < 0.1 then -- si loin qu'on ne voit rien : tous ses visages allumés un instant, la carte graphique les a déjà quand il crie
						for _, p in visages do
							p.Transparency = 0
						end
					end
					local tique = pas.court and k == 1 and not doux and math.sin(t * 70) * 2.5 or u > 0.55 and u < 0.62 and 5 or 0 -- un à-coup de la tête ; tout près, elle tremble
					local machoire = 2 + (pas.v2 or pas.v or 0) * 26 * u
					local ici = CFrame.new(pas.x and pas.x + ((pas.x2 or pas.x) - pas.x) * u or 0, 0, z) * T(0, pas.tour or 0)
					bouger(SCENE * ici, pose, tique, machoire)
					bouger(SCENE * (ici + Vector3.new(0, SCENE.Y - hauteur(), 0)), pose, tique, machoire) -- les pieds au sol, quelle que soit la pose
					if pas.lampe and not doux then -- une ampoule qui lâche : la lumière tient mal
						lampe.Brightness = puissance * (math.noise(horloge * 26, 5.1) > 0.2 and 0.4 or 1)
					end
				end
				local but = Vector3.new(0, 4.6, 55)
				if not pas.vide then
					but = SCENE:PointToObjectSpace((regard()))
					but = Vector3.new(0, oeil.Y + (but.Y - oeil.Y) * 0.72, but.Z)
				end
				but = pas.vue or but
				local pesant = pas.court and not doux and u < 0.68 and math.abs(math.sin(t * 19)) * 0.16 * u or 0 -- chacun de ses pas te secoue
				local souffle = Vector3.new(math.sin(horloge * 2.1) * 0.05, math.sin(horloge * 3.4) * 0.06 - pesant, 0) -- c'est toi qui trembles
				flou.Size = pas.court and 0 or (pas.lampe or 0) >= 1 and math.max(5 - t * 30, 0) or 0
				montrer(CFrame.lookAt(oeil + souffle, but), pas.champ or pas.court and 24 + 32 * math.min(u / 0.5, 1) or (pas.lampe or 0) >= 0.5 and 56 or 24)
			end)
		end
		-- Le saut, puis la gueule. Le cri part avec lui.
		for _, q in f.cri[qui] do
			UI.son(q[1], q[2], q[3], q[4])
		end
		UI.son(sons.os, 0.9)
		secouer()
		UI.vibrer("GameplayExplosion")
		local G, mordu, cote = UI.GUEULES[qui], false, math.random() < 0.5 and -1 or 1 -- la tête se penche, d'un côté ou de l'autre
		-- Le flou qui file vers les bords : Roblox n'en a pas, alors deux échos transparents de sa tête, un peu plus grands, partent du centre de l'image.
		local echos = {}
		for _, p in sculpte and not doux and UI.details and decor and UI.portes(double) or {} do
			for k = 1, 2 do
				local e = p:Clone()
				e:ClearAllChildren()
				e.Name, e.CastShadow, e.Parent = "Echo", false, decor
				table.insert(echos, { e, p, k, p.Size })
			end
		end
		local function filer(force, distance) -- `force` : de combien ils s'écartent
			local centre = SCENE * Vector3.new(0, oeil.Y, distance)
			for _, e in echos do
				local k = 1 + force * e[3]
				e[1].Size, e[1].CFrame = e[4] * k, e[2].CFrame.Rotation + centre + (e[2].Position - centre) * k
				e[1].Transparency = e[2].Transparency > 0.5 and 1 or 0.48 + 0.16 * e[3]
			end
		end
		local function tenir(distance, bas, dessus, leve, pose, ouvre, machoire, monte) -- son visage exactement là, devant la caméra
			UI.visage(visages, ouvre)
			bouger(SCENE, pose, leve, machoire)
			local face, pente = regard()
			local vise = SCENE:PointToObjectSpace(face)
			bouger(SCENE * CFrame.new(Vector3.new(0, oeil.Y - dessus - bas + (monte or 0), distance) - vise), pose, leve, machoire)
			lampe.Brightness = puissance * math.clamp(distance / 9, 0.16, 1) -- de près, elle brûlerait son visage
			return CFrame.lookAt(oeil, Vector3.new(pente * bas, oeil.Y - dessus, distance)), pente
		end
		jouer({ d = doux and 0.34 or 0.24, lampe = 1, fond = 1 }, function(u)
			local k = u * u
			local loin = 6.4 + (G[1][1] - 6.4) * k -- jamais plus loin que l'instant d'avant
			local cf = tenir(loin, G[1][2], G[1][3], G[1][5], UI.POSES.saut, 0.25 + 0.35 * u, 8 + 16 * u, (1 - k) * 0.8)
			flou.Size = 2 * math.sin(u * math.pi)
			reflet.Brightness = u * 0.9
			pres.CFrame = SCENE * CFrame.new(oeil + Vector3.new(0, -1.1, 0.5))
			filer(0.03 + 0.05 * u, loin)
			montrer(cf * T(0, 0, doux and 0 or 6 * u * cote), 56 + (G[1][4] - 56) * k)
		end)
		jouer({ d = 0.95, lampe = 1, fond = 1 }, function(u, t)
			local k = math.clamp((t - 0.16) / 0.4, 0, 1)
			k = k * k * (3 - 2 * k)
			if t > 0.46 and not mordu then
				mordu = true
				UI.son(f.morsure[1], f.morsure[2], f.morsure[3], f.morsure[4])
				secouer()
				UI.vibrer("GameplayCollision")
			end
			local function entre(n)
				return G[1][n] + (G[2][n] - G[1][n]) * k
			end
			local ouvre = math.clamp(0.6 + t * 1.6, 0, 1)
			local n = 24 + 18 * math.min(t / 0.3, 1) + (doux and 0 or math.sin(t * 60) * 1.4)
			if t > 0.84 then -- il referme : c'est ça, la morsure
				n = 42 * (1 - math.clamp((t - 0.84) / 0.08, 0, 1)) + 3
			end
			local cf, pente = tenir(entre(1), entre(2), entre(3), entre(5), UI.POSES.prise, ouvre, n)
			local force = doux and 0 or mordu and 4.2 or 3 * math.max(1 - t * 2, 0.25)
			filer(0.035 + 0.04 * math.max(1 - t * 4, 0) + (t > 0.62 and (t - 0.62) * 0.16 or 0), entre(1))
			flou.Size = doux and 1 or math.max(9 - t * 40, 0) + (t > 0.62 and (t - 0.62) * 34 or 1)
			montrer(cf * T((math.random() - 0.5) * force, (math.random() - 0.5) * force, math.deg(math.atan(pente)) + (doux and 0 or (6 + 9 * k) * cote) + (math.random() - 0.5) * force), entre(4) + (doux and 0 or 6 * math.max(1 - t * 5, 0)))
		end)
		local M = UI.MORTS[genre or ""]
		if not (M and sculpte and proie and proie:FindFirstChild("Head") and proie:FindFirstChild("UpperTorso")) then
			return
		end
		-- La mise à mort. On sort de ses yeux : le chasseur en pied, au milieu du couloir, et ton raton dans ses mains.
		rideau(true)
		for _, e in echos do
			e[1]:Destroy()
		end
		reflet.Brightness, flou.Size = 0.9, 0
		task.wait(0.16)
		local r, dits = UI.proie(proie, decor), 0
		r.sol = SCENE.Y
		local claire, couche = teinte.TintColor, CONFIG.gisant(genre)
		task.delay(1.62, function() -- la vie s'en va : l'image perd ses couleurs d'un coup
			if teinte.Parent then
				UI.animer(teinte, 0.12, { Saturation = -1 })
			end
		end)
		-- De profil dans le couloir : lui d'un côté, le raton de l'autre, à bout de bras. Emporté, au contraire : il recule vers le fond.
		local pieds = genre == "ombre" and SCENE * CFrame.new(-0.4, 0, 13) or SCENE * CFrame.new(2.7, 0, 9.5) * T(0, 116)
		local passe = UI.passable() -- la peur, non ; la suite, si
		P.passe = passe
		jouer({ d = M.film, lampe = 2.2, fond = 1, passe = passe }, function(u, t)
			local pose, leve, ouvre = M.corps(t, { genre = double:GetAttribute("Chasseur") })
			UI.visage(visages, ouvre)
			bouger(pieds, pose, leve, 2 + 34 * ouvre)
			bouger(pieds + Vector3.new(0, SCENE.Y - hauteur(), 0), pose, leve, 2 + 34 * ouvre)
			local C = CADRES[genre]
			local vue = CFrame.lookAt(C[1]:Lerp(C[2], u), C[3])
			local m = UI.prises(double)
			m.fin = { pieds * CFrame.new(couche.ici) * couche.tour, couche.pose }
			local choc = UI.executer(genre, t, r, m)
			if choc then
				r.choc, r.force = t, choc
				secouer()
				UI.vibrer("GameplayCollision")
			end
			while M.sons[dits + 1] and t >= M.sons[dits + 1][1] do
				dits += 1
				UI.bruitage(M.sons[dits][2], M.sons[dits][3])
			end
			local eclair = r.choc and not doux and math.max(1 - (t - r.choc) / 0.4, 0) * r.force or 0
			teinte.TintColor, teinte.Brightness = claire:Lerp(rgb(120, 70, 66), eclair * 0.5), -0.1 * eclair - UI.noirceur(M, t)
			pres.CFrame = SCENE * CFrame.new(-1.8, 6.5, 7.5)
			local saute = eclair * 3.4
			P.viser(SCENE * vue * T((math.random() - 0.5) * saute, (math.random() - 0.5) * saute), C[4] - eclair * 3)
			porteur.CFrame = camera.CFrame * CFrame.new(1.2, 1.4, 0.3)
			if UI.temoinMort then
				UI.temoinMort(double, camera, decor, t, r)
			end
			task.wait()
		end)
	end)
	if not ok then
		UI.scene.erreur = tostring(erreur)
	end
	rideau(true) -- noir. On rend la lumière, l'écran et la caméra
	UI.passee = P.passe ~= nil and P.passe.fait
	if P.passe then
		P.passe.finir()
	end
	double:Destroy()
	P.rendre()
	return ok
end
-- « Passer », en bas à droite, touche F : pour la roulette, la transformation, la mise à mort et la fête. Rend { fait, finir }.
function UI.passable(surClic)
	local gui, etat = UI.ecran("Passage", 99), { fait = false }
	UI.adapter(gui, 0.6)
	local b
	local function passer()
		if not etat.fait then
			etat.fait = true
			b.Visible = false
			if surClic then
				surClic()
			end
		end
	end
	b = UI.bouton(gui, "Passer", UI.V.GRIS, UDim2.fromOffset(150, 44), UDim2.new(1, -176, 1, -70), passer)
	b.Modal = true -- en première personne, la souris est tenue : ce bouton la rend
	UI.touche(b, "F", UDim2.new(1, -20, 0.5, -1))
	local lien = UserInputService.InputBegan:Connect(function(i, pris)
		if not pris and i.KeyCode == Enum.KeyCode.F then
			passer()
		end
	end)
	function etat.finir()
		lien:Disconnect()
		gui:Destroy()
	end
	return etat
end
-- Le début d'une partie : au fond du couloir, à contre-jour, quelqu'un. Trois craquements, il se tord ; la lumière saute ; ce n'est plus quelqu'un.
local TORSIONS = {
	{ Root = T(-8), Waist = T(-56), Neck = T(-28), LeftShoulder = T(34, 0, -46), RightShoulder = T(22, 0, 52), LeftElbow = T(116), RightElbow = T(108), LeftHip = T(28), LeftKnee = T(-52), RightHip = T(10), RightKnee = T(-34) },
	{ Waist = T(36, 0, 10), Neck = T(48, 24, 0), LeftShoulder = T(-34, 0, -74), RightShoulder = T(-22, 0, 82), LeftElbow = T(96), RightElbow = T(-8, 0, 60), LeftHip = T(-12), RightHip = T(20), RightKnee = T(-46) },
	{ Waist = T(-24, 40, 16), Neck = T(8, -78, 30), LeftShoulder = T(138, 0, -24), RightShoulder = T(-44, 0, 58), LeftElbow = T(128), RightElbow = T(84), LeftHip = T(34, 0, -16), LeftKnee = T(-70), RightHip = T(-6), RightKnee = T(-20) },
}
function UI.mue(rideau, homme, monstre, sons, f, secouer, passe)
	local qui, doux, camera = monstre:GetAttribute("Chasseur") or "cerf", not UI.secousses, workspace.CurrentCamera
	local P = plateau(qui)
	local function acteur(source)
		local m, pieds, visages = source:Clone(), {}, {}
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then
				p.Anchored, p.LocalTransparencyModifier, p.CanCollide, p.CanTouch = true, 0, false, false
				p.Transparency = p:GetAttribute("Avant") or p.Transparency
				if p.Name == "LeftFoot" or p.Name == "RightFoot" then
					table.insert(pieds, p)
				elseif OUVERTS[p:GetAttribute("Membre") or ""] and p.Parent.Name == "Details" then
					visages[p:GetAttribute("Membre")] = p
				end
			end
		end
		local bouger = UI.articuler(m)
		return { m = m, visages = visages, poser = function(place, pose, leve, machoire) -- debout sur le sol, quelle que soit la pose
			bouger(place, pose, leve, machoire)
			local y = math.huge
			for _, p in pieds do
				local c = p.CFrame
				y = math.min(y, p.Position.Y - (math.abs(c.RightVector.Y) * p.Size.X + math.abs(c.UpVector.Y) * p.Size.Y + math.abs(c.LookVector.Y) * p.Size.Z) / 2)
			end
			if y < math.huge then
				bouger(place + Vector3.new(0, SCENE.Y - y, 0), pose, leve, machoire)
			end
		end }
	end
	local ok, erreur = pcall(function()
		local lui, bete = acteur(homme), acteur(monstre)
		local arme = bete.m:FindFirstChild("Hache", true)
		if arme then
			arme:Destroy()
		end
		local montre
		local function montrer(a)
			if montre ~= a then
				if montre then
					montre.m.Parent = nil
				end
				montre = a
				if a then
					a.m.Parent = P.decor
				end
			end
		end
		for _, a in { bete, lui } do -- une image de chacun dans le noir : tout est prêt quand la lumière saute
			montrer(a)
			a.poser(SCENE * CFrame.new(0, 0, 12), {}, 0, 2)
			P.viser(SCENE * CFrame.lookAt(Vector3.new(0, 3.9, 0), Vector3.new(0, 4, 12)), 46)
			task.wait()
		end
		local t0, craques, crie, choc = os.clock(), 0, false, -9
		local avant, apres = UI.POSES.debout, UI.POSES.debout
		rideau(false)
		UI.son(9113985466, 0.9, 0.75)
		local t = 0
		repeat
			t = os.clock() - t0
			local noir = false
			local saute = not doux and math.noise(t * 21, 9.3) > 0.3
			if t < 1.9 then
				if craques < 3 and t > ({ 0.65, 1.05, 1.42 })[craques + 1] then
					craques += 1
					avant, apres, choc = apres, TORSIONS[craques], t
					UI.son(sons.os, 1.3, 1.1 - craques * 0.12)
					UI.vibrer("GameplayCollision")
				end
				local k = math.clamp((t - choc) / 0.09, 0, 1) -- d'un coup sec, puis il tremble
				local pose = meler(avant, apres, k)
				pose.Waist = (pose.Waist or CFrame.identity) * T(math.noise(t * 23, 2) * 9 * math.min(craques, 1), math.noise(t * 19, 6) * 12 * math.min(craques, 1))
				montrer(lui)
				lui.poser(SCENE * CFrame.new(0, 0, 13), pose, 0, 2)
			else
				-- La lumière saute : lui, rien, la bête à terre, lui encore, la bête
				local n = math.floor((t - 1.9) / 0.09)
				noir = t < 2.35 and (doux or n % 2 == 1)
				montrer((t >= 2.35 or n == 2) and bete or lui)
				local k = math.clamp((t - 2.35) / 0.75, 0, 1)
				k = k * k * (3 - 2 * k)
				if montre == bete then -- elle se déplie, plus grande que la porte
					local pose = meler(UI.POSES.tapi, UI.POSES.approche, k)
					UI.visage(bete.visages, math.clamp((t - 2.75) / 0.25, 0, 1))
					bete.poser(SCENE * CFrame.new(0, 0, 13 - 3 * k), pose, 0, 2 + 34 * math.clamp((t - 2.75) / 0.25, 0, 1))
				end
				if not crie and t > 2.75 then
					crie = true
					for _, q in f.cri[qui] do
						UI.son(q[1], q[2], q[3], q[4])
					end
					secouer()
					UI.vibrer("GameplayExplosion")
				end
			end
			rideau(noir)
			P.feux.fond.Enabled, P.feux.piece.Enabled, P.feux.flanc.Enabled = not saute, not saute, not saute
			P.feux.flanc.Brightness = t > 2.35 and 9 or 13 -- elle le découpe de côté : une silhouette, jamais un visage
			P.lampe.Brightness = t > 2.6 and 1.1 * math.min((t - 2.6) / 0.3, 1) or 0 -- avant, il n'est qu'une silhouette
			local avance = math.clamp(t / 3.7, 0, 1)
			local force = doux and 0 or crie and 2.4 or math.max(1 - (t - choc) / 0.25, 0) * 1.6
			P.viser(SCENE * CFrame.lookAt(Vector3.new(0, 3.7 - avance * 1.3, 0), Vector3.new(0, 4.2 + avance * 1.4, 13)) * T((math.random() - 0.5) * force, (math.random() - 0.5) * force, crie and not doux and 4 or 0), 46 - 6 * avance + (crie and 14 or 0))
			P.porteur.CFrame = camera.CFrame * CFrame.new(1.6, -1.6, 0.3) * T(6, 6)
			P.flou.Size = crie and not doux and math.max(8 - (t - 2.75) * 20, 0) or 0
			if UI.temoinMue then
				UI.temoinMue(montre and montre.m, camera, P.decor, t)
			end
			task.wait()
		until t > 3.7 or passe and passe.fait
		rideau(true)
	end)
	P.rendre()
	if not ok then
		warn("Mue : " .. tostring(erreur))
	end
	return ok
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
-- L'expression du survivant, d'après ce qu'il vit : rien ne passe par le réseau, chacun la lit sur ce qu'il voit déjà. `c.menace` : le chasseur, s'il est en vue ; `c.peur` : 0 à 1.
function UI.expression(c, t, dt)
	local j = c.joueur or c.corps
	local statut, poche = j and j:GetAttribute("Statut"), j and j:GetAttribute("Poche") or 0
	c.fatigue = math.clamp((c.fatigue or 0) + ((c.v or 0) > 17 and dt / 4 or -dt / 5), 0, 1.15)
	c.halete = c.fatigue > 0.95 or c.halete and c.fatigue > 0.35
	if c.menace and not c.voyait then
		c.sursaut = t + 0.6 -- la surprise d'abord, l'effroi ensuite
	end
	c.voyait = c.menace ~= nil
	if poche >= (c.pocheVue or poche) + CONFIG.Pieces.grosse then
		c.ravi = t + 1.4 -- il vient d'empocher une montre ou un coffret
	end
	c.pocheVue = poche
	local peur, v = c.peur or 0, c.v or 0
	local proche = peur > 0.55 and c.menace ~= nil
	if proche then
		c.terreur = (c.terreur or 0) + dt
	elseif peur < 0.12 and (c.terreur or 0) > 0 then -- il l'a semé : il souffle, les yeux fermés
		c.soulage, c.terreur = c.terreur > 0.8 and t + 1.7 or 0, 0
	end
	if t > (c.clin or 0) then
		c.clin = t + (peur > 0.2 and 1 or 2) + math.random() * (peur > 0.2 and 2 or 4)
	end
	local cligne = c.clin - t < 0.13
	if statut and statut ~= "actif" then
		return "Douleur"
	elseif t < (c.sursaut or 0) then
		return "Surprise"
	elseif proche then -- il hurle par vagues ; entre deux, la bouche lui tremble
		local u = (c.terreur or 0) % 2.6
		return u < 0.75 and "Cri" or u > 2.2 and "Tremble" or "Effroi"
	elseif peur > 0.2 then
		return cligne and "PeurClin" or math.noise(t * 2.4, 5.7) > 0.12 and "Tremble" or "Peur"
	elseif j and j:GetAttribute("Danse") or c.mime or c.emote and c.emote.IsPlaying or t < (c.ravi or 0) then
		return "Content"
	elseif t < (c.soulage or 0) then
		return "Soulage"
	elseif c.halete then
		return "Souffle"
	elseif v > 17 then
		return cligne and "Clin" or "Effort"
	end
	local oeil = cligne and 0 or math.noise(t * 0.55, (c.graine or 0) + 9.1) -- au calme, ses yeux vont voir à gauche, à droite
	return cligne and "Clin" or oeil > 0.24 and "RegardG" or oeil < -0.24 and "RegardD" or "Calme"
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
		for _, j in UI.bandits() do
			local s = j:GetAttribute("Statut")
			bas += (s == "aterre" or s == "choix" or s == "attrape") and 1 or 0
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
	local ouvert, mort = crier(p, c, t), c.joueur and UI.MORTS[(c.joueur:GetAttribute("Pose") or ""):sub(6)]
	local bouche = 0 -- pendant une mise à mort, c'est elle qui dit de combien sa gueule s'ouvre
	if mort then
		local depuis = workspace:GetServerTimeNow() - (c.joueur:GetAttribute("PoseA") or 0)
		bouche = depuis < mort.monde and math.max(select(3, mort.corps(depuis)), 0.55 * UI.gestes.douce(mort.monde - 0.8, mort.monde - 0.5, depuis)) or 0
		ouvert = math.max(ouvert, bouche * 36)
	end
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
		but = math.max(but, bouche)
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
	t = x:GetAttribute("Capitales") and UI.hausser(t) or t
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
function UI.haut(t) -- cette étiquette s'affiche en capitales, traduite d'abord
	t:SetAttribute("Capitales", true)
	if UI.sources[t] then
		afficher(t)
	end
	return t
end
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
