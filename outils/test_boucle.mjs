// La boucle du serveur, celle qu'aucun autre test ne joue : on arrive, on vote, le compte à rebours, la partie, puis la suivante toute seule. node test_boucle.mjs
import fs from "fs";import*as M from"./monde.mjs";const strict=process.env.STRICT?await import("./strict.mjs"):null; // STRICT=1 : note aussi tout ce que Roblox refuserait
M.modeles();let s=fs.readFileSync((process.argv[2]||M.D)+"Maison.server.luau","utf8");
const coupe=s.lastIndexOf("while true do"),boucle=s.slice(coupe);s=s.slice(0,coupe);
s=s.replace("local function changerTenue(joueur, voulue)\n","local function changerTenue(joueur, voulue)\n\tif true then return end -- habillage non simulé\n");
let t=5,profond=0;const file=[];let pas=null;
M.G.t.os.clock=()=>t;
const avance=d=>{t+=Math.max(d||0.03,0.03);for(let i=0;i<file.length;i++)if(file[i]&&file[i].t<=t){const f=file[i];file.splice(i--,1);f.f(...f.a)}};
const T=M.G.t.task;
T.delay=(d,f,...a)=>{file.push({t:t+d,f,a})};
let bloque=0;
T.spawn=(f,...a)=>{profond++;try{typeof f=="function"&&f(...a)}catch(e){if(!/ARRET/.test(e.message))throw e}finally{profond--}};
let n=0;T.wait=d=>{if(profond>0&&++bloque>40){bloque=0;throw Error("ARRET")}if(++n>60000)throw Error("trop long");const a=Math.max(d||0.03,0.03);avance(a);if(pas&&!profond){const p=pas;p()}return a};
M.G.t.brancherPas=f=>{pas=f};M.G.t.avancer=d=>{avance(d)};M.G.t.creer=c=>new M.Inst(c);
M.G.t.joueurs=(...l)=>{M.hooks.joueurs=l};
M.G.t.tirer=(e,...a)=>e.tirer(...a);
const modS=M.G.t.require;let salon;M.G.t.require=m=>{const f=modS(m);return m.pr.Name==="Salon"?o=>{const r=f(o);salon=(Array.isArray(r)?r[0]:r);return r}:f};
M.G.t.arriver=(j,d)=>{M.Inst.prototype.GetJoinData=()=>new M.T([["TeleportData",(function t(x){return x&&x.constructor===Object?new M.T(Object.entries(x).map(([k,v])=>[k,t(v)])):x})(d)]]);M.R.c(salon.get("accueillir"),[j],0)};
const lit0=M.Inst.prototype.lit;M.Inst.prototype.lit=function(k,l){if(k==='Value'&&this.c==='IntValue'&&this.pr.Value===undefined)return 0;if(k==='Anchored'&&this.pr.Anchored===undefined)return false;if(k==='AssemblyLinearVelocity'&&!this.pr[k])return new M.V(0,0,0);return lit0.call(this,k,l)};
M.Inst.prototype.SetNetworkOwner=()=>{};
let liens=[];M.G.t.amis=(...l)=>{liens=l};M.Inst.prototype.IsFriendsWithAsync=function(id){return liens.includes(this.pr.UserId)&&liens.includes(id)};
const gp=M.Inst.prototype.GetPivot,pt=M.Inst.prototype.PivotTo,hrp=x=>x.c==="Model"&&x.ch.find(y=>y.pr.Name==="HumanoidRootPart");
M.Inst.prototype.GetPivot=function(){const h=hrp(this);return h?h.pr.CFrame:gp.call(this)};
M.Inst.prototype.PivotTo=function(cf){const h=hrp(this);if(h)h.pr.CFrame=cf;else pt.call(this,cf)};
// Le cerf bot : un chemin tout droit, et des pieds qui avancent quand le scénario le demande (marcherBot).
M.Inst.prototype.CreatePath=function(){const c=new M.Inst("Path");c.pr.Status=M.G.t.Enum.PathStatus.Success;c.pr.ComputeAsync=(...l)=>{c.l=l.filter(x=>x instanceof M.V)};c.GetWaypoints=()=>M.tab(c.l.map(p=>new M.T([["Position",p],["Action",M.G.t.Enum.PathWaypointAction.Walk]])));return c};
// Le pivot du bot tourne tout de suite ce qu'il tient.
const ec0=M.Inst.prototype.ecrit;M.Inst.prototype.ecrit=function(k,v){ec0.call(this,k,v);if(this.c==="AlignOrientation"&&k==="CFrame"){const q=this.pr.Attachment0?.par;if(q)q.pr.CFrame=new M.CF(q.pr.CFrame.p,v.r)}};
M.Inst.prototype.MoveTo=function(p){this.pr.Vers=p};
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
const tot=new M.Inst("Player");tot.ecrit("Name","Eve");tot.ecrit("DisplayName","Eve");tot.ecrit("UserId",9);M.hooks.joueurs=[tot];
const sc=fs.readFileSync("scenario.luau","utf8");s+="\n;(function()\n"+sc.slice(0,sc.indexOf("CONFIG.ChanceContrat = 0")).replace("function Partie.piloter() end","").replace("tot = Players:GetPlayers()[1]","tot = Players:GetPlayers()[1] tot:SetAttribute(\"EnFile\", nil)")+`
CONFIG.ChanceContrat = 0
Partie.piloter = function() end -- le chasseur reste chez lui : ici, on regarde les parties s'enchaîner
local sous, lache
local echec -- une erreur en pleine partie est rattrapée par le jeu : on la garde, et on la relance dehors
local function exiger(vrai, dit) if not vrai then echec = echec or dit error(echec) end end
local dire = game:GetService("ReplicatedStorage").PasChezMoi.Action.OnServerEvent
joueurs(A)
for _, j in { A, B } do j.Presence = Enum.PlayerPresence.Connected j:SetAttribute("EnFile", nil) j:SetAttribute("Lieu", nil) etat[j].faits = { manche = 5 } end
local etape, quand, parties, enCours, departs, noms = 1, os.clock(), 0, false, {}, {}
local function suite(nom) print("ok " .. nom) etape += 1 quand = os.clock() end
local function depuis() return os.clock() - quand end
brancherPas(function()
	if echec then error(echec) end
	local d = tableau:GetAttribute("Depart")
	if d then departs[d] = true end
	if manche and not manche.finie then
		if not enCours then enCours = true parties += 1 noms = {} for j in manche.intrus do if type(j) ~= "table" then table.insert(noms, j.Name) end end table.sort(noms) end
		for j in manche.intrus do if etat[j] then etat[j].bouge, etat[j].invulnerable = true, os.clock() + 9 end end
	elseif not manche then
		enCours = false
	end
	exiger(depuis() < 200, "bloqué à l'étape " .. etape)
	for _, j in { A, B } do -- loin du sol (300 studs plus bas, l'ancienne fête), on le tient ; revenu au hall, on le lâche
		local h = j.Character and j.Character:FindFirstChild("HumanoidRootPart")
		if h and h.Position.Y < -50 then
			sous = true
			exiger(h.Anchored == true, j.Name .. " tombe dans le vide")
		elseif h and not manche and d and d < 10 then
			lache = true
			exiger(h.Anchored == false, j.Name .. " reste figé au hall")
		end
	end
	if etape == 1 then -- un nouveau venu lit sa page : rien ne part sans lui
		A:SetAttribute("Occupe", true)
		exiger(not manche and not d, "parti sans lui")
		if depuis() > 12 then tirer(dire, A, "occupe", false) exiger(A:GetAttribute("EnFile") == true and not A:GetAttribute("Occupe"), "sa fenêtre fermée, il est de la partie") suite("il lit, on l'attend") end
	elseif etape == 2 and d == 20 then -- il clique « Je suis prêt » : on n'attend plus
		exiger(departs[CONFIG.Entracte.seul] and not departs[CONFIG.Entracte.seul + 1], "le compte à rebours part de " .. CONFIG.Entracte.seul) departs = {} tirer(dire, A, "pret", true) exiger(A:GetAttribute("Pret") == true, "prêt")
	elseif etape == 2 then -- le compte à rebours, qui s'arrête quand il rouvre une fenêtre
		if d == 3 and not A:GetAttribute("Occupe") then A:SetAttribute("Occupe", true) quand = os.clock() end
		if A:GetAttribute("Occupe") then
			exiger(not manche, "parti pendant qu'il lisait")
			if depuis() > 6 then A:SetAttribute("Occupe", nil) suite("une fenêtre ouverte retient le départ") end
		end
	elseif etape == 3 and parties == 1 and manche then
		exiger(A:GetAttribute("EnPartie") == true and #noms == 1, "seul en partie")
		exiger(departs[1] and departs[3] and not departs[12] and not A:GetAttribute("Pret"), "prêt, il a attendu quand même")
		if not manche.fin0 and manche.butins then manche.fin0 = true manche.fin = os.clock() + 1 B:SetAttribute("Lieu", "chateau") suite("première partie") end
	elseif etape == 4 and not manche then -- Bob arrive pendant la fin de la première
		joueurs(A, B) tirer(dire, B, "occupe", false)
		exiger(B:GetAttribute("EnFile") == true, "Bob est de la suivante")
		suite("Bob arrive")
	elseif etape == 5 and parties == 2 and manche then
		exiger(#noms + (type(manche.proprio) ~= "table" and 1 or 0) == 2, "ils sont deux : " .. table.concat(noms, " "))
		exiger(manche.lieu == "chateau", "le seul vote gagne : " .. manche.lieu)
		exiger(departs[CONFIG.Entracte.plusieurs], "à plusieurs, on laisse le temps de voter")
		if manche.butins and not manche.fin0 then manche.fin0 = true manche.fin = os.clock() + 1 suite("deuxième partie, enchaînée, au lieu voté") end
	elseif etape == 6 and not manche and d == 10 then -- Ana s'en va pendant le compte à rebours, Bob fait une pause : on annule
		joueurs(B) A.Parent = nil
		avancer(0.3) tirer(dire, B, "file", false)
		exiger(B:GetAttribute("EnFile") == nil, "en pause")
		suite("tout le monde sort")
	elseif etape == 7 then
		exiger(not manche, "partie lancée sans personne")
		if depuis() > 30 then exiger(tableau:GetAttribute("Depart") == nil, "le compte à rebours tourne à vide") tirer(dire, B, "file", true) suite("personne, personne ne part") end
	elseif etape == 8 and parties == 3 and manche and manche.butins then
		exiger(#noms == 1 and noms[1] == "Bob", "Bob repart seul")
		if not manche.fin0 then manche.fin0 = true etat[B].bouge = false suite("Bob repart") end
	elseif etape == 9 then
		if manche then etat[B].bouge = false manche.fin = math.min(manche.fin, os.clock()) else -- il n'a pas bougé de la partie : on ne le relance pas
			exiger(B:GetAttribute("EnFile") == nil, "absent, et relancé quand même")
			if depuis() > 40 then exiger(parties == 3, "absent, et relancé quand même") exiger(lache and not sous, "le retour au hall ne s'est pas joué, ou la fête est revenue") print("TOUT BON : boucle des parties, " .. parties .. " parties") error("FIN") end
		end
	end
end)
end)()
`+boucle;
try{M.charger("Maison",s,M.scr)}catch(e){if(!/FIN/.test(e.message)){console.log("ECHEC",e.message.slice(0,400),(e.stack||"").split("\n").slice(1,4).join("\n"));process.exitCode=1}}
