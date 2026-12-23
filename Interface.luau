-- Trash Bandits — boîte à outils d'interface partagée par les scripts clients. À mettre dans ReplicatedStorage (ModuleScript nommé Interface).
-- Palette, polices, cadres, boutons et icônes dessinées à la main : tout l'écran se ressemble parce que tout passe par ici.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local joueur = Players.LocalPlayer
local camera = workspace.CurrentCamera
local ecran = joueur:WaitForChild("PlayerGui")
local UI = {}

local function rgb(r, g, b)
	return Color3.fromRGB(r, g, b)
end
-- Anthracite, sang, et l'orange des fenêtres. Le violet reste une petite touche.
local C = {
	NUIT = rgb(16, 15, 19), FOND = rgb(31, 29, 35), ETEINT = rgb(72, 67, 70), CUIR = rgb(46, 43, 51), LAITON = rgb(92, 84, 90), JAUNE = rgb(255, 181, 46), CREME = rgb(206, 196, 180),
	OS = rgb(239, 230, 210), SANG = rgb(206, 22, 44), ROUILLE = rgb(239, 59, 47), MOUSSE = rgb(74, 170, 84), VIOLET = rgb(112, 58, 190), BLANC = Color3.new(1, 1, 1),
}
UI.C, UI.rgb = C, rgb
UI.HUD = Font.fromEnum(Enum.Font.DenkOne) -- une seule police dans tout le jeu
UI.TITRE, UI.CORPS = UI.HUD, UI.HUD
UI.H = { OS = rgb(239, 230, 210), CENDRE = rgb(163, 155, 140), ETEINT = rgb(98, 92, 84), CHARBON = rgb(20, 19, 23), JAUNE = rgb(255, 181, 46), ROUGE = rgb(239, 59, 47), CARTON = rgb(214, 176, 124), FEUTRE = rgb(62, 40, 24) }
UI.secousses = true -- réglage du joueur : secousses de caméra et flashs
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
function UI.son(id, volume)
	local s = Instance.new("Sound")
	s.SoundId, s.Volume, s.SoundGroup, s.Parent = "rbxassetid://" .. id, volume or 0.6, UI.effets, script
	s:Play()
	Debris:AddItem(s, 8)
end
function UI.animer(objet, duree, props, style, sens)
	local t = TweenService:Create(objet, TweenInfo.new(duree, style or Enum.EasingStyle.Quad, sens or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

function UI.ecran(nom, ordre, plein)
	local g = Instance.new("ScreenGui")
	g.Name, g.ResetOnSpawn, g.IgnoreGuiInset, g.DisplayOrder, g.Parent = nom, false, plein == true, ordre, ecran
	return g
end
-- PC, téléphone, console : l'interface est dessinée pour 1280 × 760 et suit la taille de l'écran.
-- mini : au doigt, l'échelle ne descend pas plus bas, sinon les textes deviennent illisibles sur un téléphone.
function UI.adapter(gui, mini)
	local e = Instance.new("UIScale")
	e.Parent = gui
	local function maj()
		local v = camera.ViewportSize
		e.Scale = math.clamp(math.min(v.Y / 760, v.X / 1280), mini and UserInputService.PreferredInput == Enum.PreferredInput.Touch and mini or 0.42, 1.6)
	end
	maj()
	if mini then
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
	chapeau = { { 50, 42, 50, 56, ETEINT, 0.1 }, { 50, 58, 50, 13, JAUNE, 0 }, { 50, 72, 92, 14, ETEINT } },
	casserole = { { 88, 48, 32, 10, NUIT, 0.4 }, { 44, 52, 66, 50, GRIS_CLAIR, 0.45 }, { 44, 70, 78, 12, GRIS, 0.4 }, { 30, 46, 8, 8, NUIT }, { 44, 42, 8, 8, NUIT }, { 58, 46, 8, 8, NUIT } },
	lunettes = { { 50, 42, 92, 10, GRIS, 0.3 }, { 27, 54, 40, 34, NUIT, 0.3 }, { 73, 54, 40, 34, NUIT, 0.3 }, { 19, 48, 12, 6, OS, 0.5, -30 }, { 65, 48, 12, 6, OS, 0.5, -30 } },
	poele = { rot = -40, { 36, 50, 62, 62, ETEINT }, { 36, 50, 44, 44, NUIT }, { 82, 50, 36, 13, CUIR, 0.4 } },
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
	UI.lisere(b, math.min(12, h / 2)) -- à plat, comme les tuiles du HUD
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
	local vue = cadre(parent, { Classe = "ViewportFrame", BackgroundTransparency = 1, Size = taille, Position = position, Ambient = rgb(150, 130, 190), LightColor = rgb(255, 236, 226), LightDirection = Vector3.new(0.6, -0.8, 1) })
	task.spawn(function()
		local galerie = game:GetService("ReplicatedStorage"):WaitForChild("PortraitsPasChezMoi", 30)
		local source = galerie and galerie:WaitForChild(modele, 10)
		if not (source and vue.Parent) then
			return
		end
		local m = source:Clone()
		for _, p in skin and m:GetDescendants() or {} do
			if p:IsA("BasePart") then
				local pelage, chemise = p:GetAttribute("Pelage"), skin.chemise and p:GetAttribute("Chemise")
				if pelage then
					p.Color = skin.couleur:Lerp(C.BLANC, pelage)
				elseif chemise then
					p.Color = skin.chemise:Lerp(Color3.new(), chemise)
				end
			end
		end
		m:PivotTo(CFrame.Angles(0, math.rad(-22), 0))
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

return UI
