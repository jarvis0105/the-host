// Joue chaque petite scène d'avant le cri (UI.SCENETTES) sur les vrais corps sculptés : pas d'erreur, durée tenue, tout remis en place. Écrit une image par temps : ecrans/S_j_<chasseur>_<scène>_<n>.json et ecrans/jumpscares.txt, pour scenes.py.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);await import("./gui.mjs");
let T=100;M.G.t.os.clock=()=>T;M.G.t.task.wait=d=>{T+=Math.max(d||.016,.016);return d};M.G.t.task.delay=()=>{};
const vues=[],fautes=[];let ici,k,poses;
const CRI=[.05,.25,.45,.7,.85,.97,1.1];let c0=0;const vusCri=new Set();
M.G.t.temoin=(double,cam,visible,t)=>{let n;if(t===undefined){k++;if(!visible)return;n=`j_${ici}_${k}`}else{const q=ici.split("_")[0];if(t<.02)c0=0;if(!(t>=CRI[c0])||vusCri.has(q+c0)||!visible)return;n=`cri_${q}_${c0+1}`;vusCri.add(q+c0);c0++}const c=cam.pr.CFrame,l=double.desc().filter(x=>x.pr.Size&&x.pr.CFrame&&(x.pr.Transparency??0)<.9).map(x=>({n:x.pr.Name,g:x.pr.Maille,s:[x.pr.Size.X,x.pr.Size.Y,x.pr.Size.Z],p:[x.pr.CFrame.p.X,x.pr.CFrame.p.Y,x.pr.CFrame.p.Z],r:x.pr.CFrame.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name||"Block",m:x.pr.Material?.Name||"",w:0}));
 fs.writeFileSync(`ecrans/S_${n}.json`,JSON.stringify(l));const o=c.p,a=c.LookVector,h=c.UpVector,d=a.Cross(new M.V(0,1,0)).Unit,z=d.Cross(a),r=Math.atan2(-(h.X*d.X+h.Y*d.Y+h.Z*d.Z),h.X*z.X+h.Y*z.Y+h.Z*z.Z);vues.push([n,[o.X,o.Y,o.Z].join(),[o.X+a.X*9,o.Y+a.Y*9,o.Z+a.Z*9].join(),cam.pr.FieldOfView,(r*-180/Math.PI).toFixed(1)].join(" "))};
M.G.t.debut=(q,nom)=>{ici=q+"_"+nom;k=0;M.G.t.t0=T};M.G.t.fin=(q,nom)=>{const d=T-M.G.t.t0;const ok=d>2.2&&d<3.9;console.log(ok?"ok":"RATE",q,nom,d.toFixed(2)+" s, cri compris");if(!ok)fautes.push(nom)};
M.charger("Scenettes",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local F = require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).Frayeurs
local G = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
for qui, scenes in UI.SCENETTES do
	for nom in scenes do
		UI.essai, UI.temoin = nom, temoin
		debut(qui, nom)
		local cadre = Instance.new("Frame")
		local vue = UI.jumpscare(cadre, G:FindFirstChild(qui == "cerf" and "chasseur" or qui), { os = 1, grogne = 1 }, F, function() end)
		for _, p in vue:GetDescendants() do
			assert(p.Name ~= "Herbe", "l'herbe reste entre ses dents")
			assert(p.Name ~= "Eyes" or p.Transparency == 0, "un oeil reste ferme")
		end
		fin(qui, nom)
	end
end
UI.essai = nil
local vus, avant = {}, "x"
for _ = 1, 300 do
	local x = UI.scenette("cerf")
	assert(x == nil or x ~= avant, "deux fois de suite la meme")
	avant = x or "x"
	vus[x or "rien"] = true
end
local n = 0
for _ in vus do n += 1 end
assert(n == 5, "scenes jamais tirees")`,M.scr);
fs.writeFileSync("ecrans/jumpscares.txt",vues.join("\n"));console.log(fautes.length?"RATE":"TOUT BON : scènes de jumpscare",vues.length,"images");process.exit(fautes.length?1:0)
