// La roue à trois anneaux, à l'écran et au hall : chaque anneau s'arrête, sous l'aiguille, sur la part tirée par le serveur ; le gros lot nomme son article ; les autres joueurs ne voient que celle du hall.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
M.Inst.prototype.GetImageForKeyCode=()=>"";M.hooks.maxAttentes=3;
const d=new M.Inst("Folder");d.pr.Name="Decor";d.ecrit("Parent",M.workspace);

M.charger("Menu.client.luau");g.joueur.SetAttribute("FicheChargee",true);g.joueur.SetAttribute("Page","roue");
const ev=g.canal.FindFirstChild("Effet").ev.OnClientEvent;M.G.t.tirer=(...a)=>{M.hooks.attentes=0;n=0;try{ev.tirer("roue",...a)}catch(e){if(e.message!=="ARRET")throw e}};let n=0;M.G.t.compter=()=>{if(++n>2500)throw Error("ARRET")};
M.G.t.montre=()=>g.ecran.desc().filter(x=>x.pr.Name==="Anneau_1"||x.pr.Name==="Anneau_2").reduce((a,x)=>(a[x.pr.Name]=x.par.pr.Rotation,a),{});
M.G.t.tourEcran=a=>g.ecran.desc().find(x=>x.pr.Name==="Anneau_"+a)?.par.pr.Rotation;
M.G.t.dit=x=>g.ecran.desc().some(e=>e.pr.Text===x);
M.R.tic=()=>{};try{M.charger("suite",`
local t = 1000
os.clock = function() return t end
task.spawn = function() end
task.wait = function(s) compter() t += math.max(s or 0, 0.016) return 0.016 end
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local Catalogue = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
local R, axe, c = Instance.new("Model"), CFrame.new(20, 7, 150) * CFrame.Angles(0, 0.7, 0), Instance.new("Part")
R.Name, c.CFrame, c.Parent, R.PrimaryPart = "Roue", axe, R, c
local depart = {}
for a, m in CONFIG.monterRoue(axe, 4) do m.Parent = R depart[a] = m.PrimaryPart.Position end
R.Parent = workspace:FindFirstChild("Decor")
local A, n = CONFIG.Roue.anneaux, 0
local function verifier(arrets, ecran)
	for a, k in arrets do
		local pas, m = 360 / #A[a], R:FindFirstChild("Anneau" .. a)
		local haut = axe:VectorToObjectSpace(m.PrimaryPart.CFrame.UpVector) -- le haut de l'anneau au départ, vu de face
		local z = math.deg(math.atan2(-haut.X, haut.Y))
		local function ecart(x) return math.abs((x - (k - 1) * pas + 540) % 360 - 180) end
		assert(ecart(z) < pas / 2 - 0.5, "hall, anneau " .. a .. " part " .. k .. " : " .. ecart(z))
		assert((m.PrimaryPart.Position - depart[a]).Magnitude < 0.01 and math.abs(haut.Z) < 1e-3, "anneau parti : " .. (m.PrimaryPart.Position - depart[a]).Magnitude .. " " .. haut.Z)
		assert(not ecran or ecart(-tourEcran(a)) < pas / 2 - 0.5, "écran, anneau " .. a .. " part " .. k)
		n += 1
	end
end
assert(tourEcran(1) and tourEcran(3), "la page n'est pas ouverte")
for k, l in A[1] do
	if l.suivant then
		for q, m in A[2] do
			local arrets = m.suivant and { k, q, 1 } or { k, q }
			tirer(arrets, 1, m.suivant and "chapeau_melon" or nil) verifier(arrets, true)
		end
	else
		tirer({ k }, 1) verifier({ k }, true)
	end
end
local avant = tourEcran(1)
tirer({ 7 }, 99) verifier({ 7 })
for id, a in Catalogue.ParId do
	if a.prix and a.slot == "tete" and not a.reserve then tirer({ 4, 1, 1 }, 1, id) assert(dit(a.nom), "le gros lot ne dit pas son nom : " .. a.nom) break end
end
tirer({ 4, 1, 1 }, 1) assert(dit("60 pièces"), "plus rien à gagner : des pièces")
print("TOUT BON : la roue,", n, "arrêts")
`)}catch(e){console.log("ECHEC",e.message.slice(0,400),e.stack.split("\n").slice(1,6).join("\n"));process.exit(1)}
