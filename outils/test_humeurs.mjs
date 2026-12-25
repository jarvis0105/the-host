// Les expressions des ratons : ce qui les déclenche, un seul jeu de morceaux allumé à la fois, et rien qui reste allumé sur un raton caché.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);await import("./gui.mjs");
M.charger("Humeurs",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local m = game:GetService("ReplicatedStorage").PortraitsPasChezMoi.raton3:Clone() m.Parent = workspace
local f = { details = m.Details, yeux = {}, pupilles = {}, regardX = 0, regardY = 0 }
for _, p in m.Details:GetChildren() do local v = p:GetAttribute("Vie") if v == "Oeil" or v == "Pupille" or v == "Reflet" then table.insert(v == "Oeil" and f.yeux or f.pupilles, { p = p, l = Instance.new("Weld"), c0 = CFrame.new(), taille = p.Size }) end end
local j = Instance.new("Folder") j:SetAttribute("Statut", "actif") j:SetAttribute("Sac", "")
local c, t = { joueur = j, v = 0, peur = 0 }, 0
local function allumes() local l = {} for _, p in m.Details:GetChildren() do if p.Name == "Humeur" and p.Transparency < 1 then l[p:GetAttribute("Humeur")] = true end end return l end
local function voir(attendu, quoi, duree)
	for _ = 1, math.ceil((duree or 0.2) / 0.05) do t += 0.05 UI.humeur(f, c, t, 0.05, 1) end
	local l, n = allumes(), 0
	for k in l do n += 1 assert(UI.HUMEURS[attendu].montre[k], quoi .. " : morceau en trop, " .. k) end
	local voulu = 0 for _ in UI.HUMEURS[attendu].montre do voulu += 1 end
	assert(f.humeur == attendu and n == voulu, quoi .. " : " .. tostring(f.humeur) .. " au lieu de " .. attendu .. ", " .. n .. " morceaux") print("ok", quoi, attendu)
end
voir("calme", "au repos")
c.v = 20 voir("souffle", "après une longue course", 5) c.v = 0 voir("calme", "reposé", 5)
j:SetAttribute("Sac", "vase") voir("content", "il empoche") voir("calme", "puis il se calme", 2) j:SetAttribute("Sac", "") voir("content", "il livre", 2) voir("calme", "et repart", 2)
c.peur = 0.4 voir("peur", "le chasseur est près") c.peur, c.menace = 0.9, m voir("surprise", "il le voit") voir("frayeur", "il réalise", 1)
for _, p in m.Details:GetChildren() do if p.Name == "Truffe" then p.Transparency = 1 end end voir("calme", "caché par le serveur : plus un morceau")
for _, p in m.Details:GetChildren() do if p.Name == "Truffe" then p.Transparency = 0 end end voir("frayeur", "remontré") UI.neutre(f) assert(next(allumes()) == nil, "trop loin : il reste un morceau")
c.peur, c.menace = 0, nil j:SetAttribute("Statut", "terre") voir("peur", "à terre") j:SetAttribute("Statut", "actif") j:SetAttribute("Danse", 1) voir("content", "il danse")
print("TOUT BON : humeurs")`,M.scr);process.exit()
