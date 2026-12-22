-- Joue une manche côté serveur, seul dans Studio : vol, sac plein, coups, mise à terre, cage, capacités, livraison, victoire.
-- À lancer pendant un test Studio (côté serveur). Les invites et les capacités passent par l'accès de test de Maison.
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
j:SetAttribute("Classe", "Brain")
j:SetAttribute("EnFile", true)
assert(attendre(function() return test:Invoke("etat").manche end, 25), "la manche démarre depuis le bouton JOUER")
assert(attendre(function() return j:GetAttribute("Statut") == "actif" end, 3), "statut")
local quota = tableau:GetAttribute("Quota")
local maison = workspace.Maison
assert(j.Character.HumanoidRootPart.Position.Z < -85, "départ à la décharge")
assert(quota == CONFIG.Quotas[1] and tableau:GetAttribute("Livres") == 0, "quota")
local butins = {}
for _, p in maison:GetChildren() do if p.Name == "Butin" then table.insert(butins, p) end end
assert(#butins == quota + 4, "butin semé : " .. #butins)
local diademes = 0
for _, b in butins do if b:GetAttribute("Compte") == 2 then diademes += 1 end end
assert(diademes == 1, "un seul diadème, qui compte double")
dire("butin " .. #butins)
-- Corps vivant : aucune rotule de corps mou active (sinon il tremble).
for _, c in j.Character.Deguisement.Corps:GetDescendants() do assert(not c:IsA("BallSocketConstraint") or not c.Enabled, "rotule active") end

-- Le sac a trois places, pas une de plus.
local pris = 0
for _, b in butins do
	if j:GetAttribute("Sac") and pris < 9 then
		aller(b.Position + Vector3.new(0, 2, 0))
		appuyer(b)
		if b.Parent == nil then pris += 1 end
	end
end
local places = 0
for _, s in j:GetAttribute("Sac"):split("|") do places += tonumber(s:split(":")[2]) end
assert(places <= CONFIG.Places and places >= 2, "places " .. places)
dire("sac " .. j:GetAttribute("Sac"))

-- Coup : un cœur en moins, un objet tombe, puis invulnérable.
local avant = #j:GetAttribute("Sac"):split("|")
assert(test:Invoke("degats", { j, 1 }) == true and j:GetAttribute("Vie") == CONFIG.Vies - 1, "dégâts")
local apres = j:GetAttribute("Sac") == "" and 0 or #j:GetAttribute("Sac"):split("|")
assert(apres == avant - 1, "un seul objet tombe")
-- À terre : tout tombe, on ne peut plus rien prendre, un copain relève à deux cœurs.
test:Invoke("essai")
test:Invoke("degats", { j, 9 })
assert(test:Invoke("etat").intrus[j.Name] == "aterre" and j:GetAttribute("Sac") == "", "à terre, sac vide")
assert(j.Character.HumanoidRootPart.Anchored, "immobile à terre")
test:Invoke("relever", j)
task.wait(0.3)
assert(j:GetAttribute("Vie") == 2 and not j.Character.HumanoidRootPart.Anchored and j:GetAttribute("Statut") == "actif", "relevé")
dire("coups ok")

-- Capacité : recharge respectée.
test:Invoke("pouvoir", { j, 1 })
local fin = j:GetAttribute("Recharge1")
assert(fin and fin > workspace:GetServerTimeNow(), "recharge")
test:Invoke("pouvoir", { j, 1 })
assert(j:GetAttribute("Recharge1") == fin, "pas deux fois de suite")
test:Invoke("pouvoir", { j, 3 })
assert(j:GetAttribute("Recharge3") == nil, "un raton n'a qu'une capacité")

-- Cage, puis crochet.
test:Invoke("cage", j)
task.wait(CONFIG.DureeCapture + 0.5)
assert(test:Invoke("etat").intrus[j.Name] == "cage", "en cage")
test:Invoke("donner", { j, "crochet" })
for _, p in maison:GetChildren() do if p.Name == "CadenasCage" and p.ProximityPrompt.Enabled then appuyer(p) break end end
assert(test:Invoke("etat").intrus[j.Name] == "actif" and j:GetAttribute("Vie") == 2, "sorti de cage")
dire("cage ok")

-- Livraison : pièces, alarme au dernier objet, victoire, retour au hub.
local pieces, argent = j.leaderstats["Pièces"].Value, 0
local alarme = false
for _ = 1, 8 do
	for _, b in maison:GetChildren() do
		if b.Name == "Butin" then
			aller(b.Position + Vector3.new(0, 2, 0))
			appuyer(b)
		end
	end
	aller(Vector3.new(0, 3, -97))
	alarme = alarme or tableau:GetAttribute("Alarme") == true
	if (tableau:GetAttribute("Livres") or 0) >= quota then break end
end
argent = tableau:GetAttribute("Argent")
assert(j:GetAttribute("Vie") >= 3, "une livraison rend un cœur")
assert(tableau:GetAttribute("Livres") >= quota and argent > 0, "livraison")
assert(attendre(function() return not test:Invoke("etat").manche end, 12), "fin de manche")
assert(j.leaderstats["Pièces"].Value >= pieces + argent, "payé")
assert(attendre(function() return j:GetAttribute("EnPartie") ~= true and j.Character.HumanoidRootPart.Position.Z > 100 end, CONFIG.DureeFete + 6), "retour au hub")
assert(j:GetAttribute("Role") == nil and j:GetAttribute("Statut") == nil and j.Character:FindFirstChild("Deguisement"), "raton au hub")
dire("livré " .. argent .. " alarme " .. tostring(alarme) .. ", retour au hub")
return "TOUT BON : " .. table.concat(log, " ; ")
