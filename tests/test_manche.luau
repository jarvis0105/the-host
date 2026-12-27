-- Joue une partie côté serveur, seul dans Studio : vol, sac plein, blessure, capture, relève, capacités, livraison, fin à 0:00, retour au hall.
-- À lancer pendant un test Studio (côté serveur), depuis le hall. Compter quatre minutes. Les invites passent par l'accès de test de Maison.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local test = game.ServerStorage:WaitForChild("TestPasChezMoi")
local CONFIG = require(RS.Config)
local tableau = RS.PartieEnCours
local j = Players:GetPlayers()[1]
local log = {}
local function dire(t) table.insert(log, t) end
local function attendre(f, max) local t0 = os.clock() while not f() and os.clock() - t0 < max do task.wait(0.1) end return f() end
local function aller(p) test:Invoke("aller", { j, CFrame.new(p) }) task.wait(0.25) end
local function appuyer(p) return test:Invoke("declencher", { j, p:FindFirstChildOfClass("ProximityPrompt") }) end
local function statut() return test:Invoke("etat").intrus[j.Name] end
j:SetAttribute("Classe", "Brain")
j:SetAttribute("EnFile", true)
j:SetAttribute("Occupe", nil)
assert(attendre(function() return test:Invoke("etat").manche end, 40), "la partie démarre toute seule")
assert(attendre(function() return j:GetAttribute("Statut") == "actif" end, 3), "statut")
local maison = workspace.Maison
assert(j.Character.HumanoidRootPart.Position.Z > 60, "départ dans la rue, devant la porte")
assert(tableau:GetAttribute("Livres") == 0 and tableau:GetAttribute("Lache") > workspace:GetServerTimeNow(), "douze secondes d'avance")
test:Invoke("cerf", nil) -- le chasseur ne doit pas gêner la mesure
local butins = {}
for _, p in maison:GetChildren() do if p.Name == "Butin" then table.insert(butins, p) end end
local prevus = CONFIG.Objets[1] + CONFIG.Difficultes[tableau:GetAttribute("Diff") or "normal"].objets
assert(#butins == prevus or tableau:GetAttribute("Contrat"), "butin semé : " .. #butins .. " au lieu de " .. prevus)
local diademes = 0
for _, b in butins do if b:GetAttribute("Compte") == 2 then diademes += 1 end end
assert(diademes == 1, "un seul diadème, qui compte double")
dire("butin " .. #butins)
-- Corps vivant : aucune rotule de corps mou active (sinon il tremble).
for _, c in j.Character.Deguisement.Corps:GetDescendants() do assert(not c:IsA("BallSocketConstraint") or not c.Enabled, "rotule active") end

local function ramasser()
	for _, b in maison:GetChildren() do
		if b.Name == "Butin" then
			aller(b.Position + Vector3.new(0, 2, 0))
			appuyer(b)
		end
	end
end
-- Le sac a quatre places, pas une de plus.
ramasser()
local places = 0
for _, s in j:GetAttribute("Sac"):split("|") do places += tonumber(s:split(":")[2]) end
assert(places <= CONFIG.Places and places >= 2, "places " .. places)
dire("sac " .. j:GetAttribute("Sac"))

-- Un piège : un cœur en moins, un objet tombe.
local avant = #j:GetAttribute("Sac"):split("|")
assert(test:Invoke("degats", { j, 1 }) == true and j:GetAttribute("Vie") == CONFIG.Vies - 1, "blessure")
local apres = j:GetAttribute("Sac") == "" and 0 or #j:GetAttribute("Sac"):split("|")
assert(apres == avant - 1, "un seul objet tombe")
dire("blessure ok")

-- Capacité d'un raton : aucune en partie.
test:Invoke("pouvoir", { j, 1 })
assert(j:GetAttribute("Recharge1") == nil or not CONFIG.RatonSobre, "un raton n'a pas de capacité")

-- Pris : tout tombe, puis on se relève près des camionnettes, en pleine forme.
test:Invoke("attraper", j.Name)
assert(statut() == "choix" and j:GetAttribute("Sac") == "", "pris, sac vide")
task.wait(CONFIG.DureeCapture + 0.2)
test:Invoke("relever", j)
task.wait(0.3)
assert(statut() == "actif" and j:GetAttribute("Vie") == CONFIG.Vies and not j.Character.HumanoidRootPart.Anchored, "relevé")
assert(j.Character.HumanoidRootPart.Position.Z < -80, "près des camionnettes")
dire("relève ok")

-- Livraison, puis 0:00 : ce qui reste dans le sac compte aussi.
ramasser()
aller(Vector3.new(0, 3, -97))
assert(attendre(function() return (tableau:GetAttribute("Livres") or 0) > 0 end, 3) and tableau:GetAttribute("Argent") > 0, "livraison")
local pieces, livre = j.leaderstats["Pièces"].Value, tableau:GetAttribute("Argent")
ramasser()
aller(Vector3.new(0, 3, 30))
assert(attendre(function() return tableau:GetAttribute("Alarme") == true end, 200), "dernière minute")
assert(attendre(function() return not test:Invoke("etat").manche end, 90), "fin de partie")
assert(tableau:GetAttribute("Argent") > livre and j.leaderstats["Pièces"].Value > pieces, "le sac de celui qui a tenu est payé")
assert(attendre(function() return j:GetAttribute("EnPartie") ~= true and j.Character.HumanoidRootPart.Position.Z > 100 end, CONFIG.DureeFete + 6), "retour au hall")
assert(j:GetAttribute("Role") == nil and j:GetAttribute("Statut") == nil and j.Character:FindFirstChild("Deguisement"), "raton au hall")
dire("sorti $" .. tableau:GetAttribute("Argent") .. ", retour au hall")
return "TOUT BON : " .. table.concat(log, " ; ")
