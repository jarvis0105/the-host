// Le départ côté serveur : ancré dans la rue jusqu'à « arrive », même si l'appareil du joueur renvoie son ancienne place ; et personne ne reste hors de la carte.
import fs from"fs";import*as M from"./monde.mjs";M.modeles();let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`
local j = Instance.new("Player") j.Name, j.UserId, j.Parent = "Ana", 5, game:GetService("Players")
local c = Instance.new("Model") c.Name, c.Parent = "Ana", workspace
local h = Instance.new("Part") h.Name, h.CFrame, h.Parent = "HumanoidRootPart", LOBBY, c
j.Character = c
etat[j] = etat[j] or {}
manche = { intrus = { [j] = "actif" }, finie = false }
local rue = CFrame.new(0, 3.4, 83)
Partie.poser(j, rue, 99)
assert(h.Anchored and (h.Position - rue.Position).Magnitude < 1, "pas posé dans la rue")
assert(Partie.controler(j) and h.Anchored, "relâché trop tôt")
Partie.arriver(j)
assert(not h.Anchored, "jamais relâché")
Partie.arriver(j)
h.CFrame, etat[j].sur, etat[j].grace = LOBBY, LOBBY, 0 -- resté côté hall, de l'autre côté de la route
assert(not Partie.controler(j) and h.Position.Z < 90 and h.Anchored, "laissé hors de la carte")
Partie.arriver(j)
h.CFrame = CFrame.new(0, -90, 0) etat[j].sur = h.CFrame
assert(not Partie.controler(j) and h.Position.Y > 0, "laissé tomber sous la carte")
manche = nil
bon()`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);let ok=false;M.G.t.bon=()=>{ok=true};M.G.t.task.delay=()=>{};
M.charger("Maison",s,M.scr);console.log(ok?"TOUT BON : départ":"RATE");process.exit(ok?0:1)
