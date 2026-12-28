// La transformation côté serveur : pendant la roulette, le futur chasseur est un voleur comme les autres et marche ; puis il se fige, change de corps sur place, et ne bouge pas avant la fin de l'avance.
import fs from"fs";import*as M from"./monde.mjs";M.modeles();let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`
local function faux(nom, id, z)
	local j = Instance.new("Player") j.Name, j.DisplayName, j.UserId, j.Parent = nom, nom, id, game:GetService("Players")
	local c = Instance.new("Model") c.Name, c.Parent = nom, workspace
	local h = Instance.new("Part") h.Name, h.Size, h.CFrame, h.Parent = "HumanoidRootPart", Vector3.new(2, 2, 1), CFrame.new(0, 4, z), c
	local hum = Instance.new("Humanoid") hum.HipHeight, hum.Parent = 2, c
	j.Character = c
	etat[j] = etat[j] or { equipe = {}, stock = {}, passes = {}, possede = {}, faits = {} }
	return j, h
end
creerCorps = function() return nil end -- le corps a ses propres contrôles
local a, h = faux("Ana", 5, 83)
local b = faux("Bo", 6, 79)
manche = { intrus = { [b] = "actif" }, proprio = a, finie = false, maison = {}, sonne = 0, repit = 0, reveil = os.clock() + 99, mue = os.clock() + 8, lieu = "manoir" }
habiller(a, "intrus")
vitesse(a, 16)
vitesseProprio()
assert(a.Character.Humanoid.WalkSpeed == 16, "figé avant l'heure : " .. a.Character.Humanoid.WalkSpeed)
local avant = h.Position
DEHORS.muer(manche)
assert(manche.mue == nil and a:GetAttribute("Role") == "proprio", "pas transformé")
assert(a.Character.Humanoid.WalkSpeed == 0, "il chasse avant la fin de l'avance")
assert((h.Position - avant).Magnitude < 0.1, "déplacé pendant la transformation")
assert(a:GetAttribute("Pose") == "eveil" and a:GetAttribute("Statut") == nil, "il compte encore comme voleur")
manche = nil
bon()`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);let ok=false;M.G.t.bon=()=>{ok=true};
M.charger("Maison",s,M.scr);console.log(ok?"TOUT BON : transformation":"RATE");process.exit(ok?0:1)
