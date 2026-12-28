// La transformation, sur les vrais corps : les gestes « mue » (voleur) et « eveil » (chasseur, QUI=cerf|bouffon|creature) posés sur le sol. IMAGES=1 : écrit mue_poses.json, à rendre avec affiche.py.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");const QUI=process.env.QUI||"cerf";
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const c=fs.readFileSync(M.D+"Client.client.luau","utf8"),p=c.slice(c.indexOf("-- Jambes pliées de"),c.indexOf("-- { durée, angles à l'instant t")),q=c.slice(c.indexOf("	mue = {"),c.indexOf("	flair = {"));
const O=[];let rate=0;M.G.t.note=(quoi,t,m,b)=>{const bas=Math.min(...m.desc().filter(p=>p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9&&p.pr.Name!=="HumanoidRootPart").map(p=>{const f=p.pr.CFrame,s=p.pr.Size;return f.p.Y-(Math.abs(f.RightVector.Y)*s.X+Math.abs(f.UpVector.Y)*s.Y+Math.abs(f.LookVector.Y)*s.Z)/2}));
 const mal=!Number.isFinite(bas)||bas<-2.1||bas>1.7;if(mal)rate++;console.log(mal?"RATE":"ok",quoi,t.toFixed(2),"dessous",bas.toFixed(2));
 for(const p of m.desc())if(p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9)O.push({n:p.pr.Name,g:p.pr.Maille,s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[p.pr.CFrame.p.X,p.pr.CFrame.p.Y,p.pr.CFrame.p.Z],r:p.pr.CFrame.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:p.pr.Shape?.Name||"Block",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0})};
M.charger("P",`local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local UI = { secousses = true }
local function A(x, y, z) return CFrame.Angles(math.rad(x or 0), math.rad(y or 0), math.rad(z or 0)) end
${p}
local POSES = {
${q}
}
local dossier = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
local x = 0
for _, e in { { "raton1", "mue", { 0.5, 1.1, 1.6, 2, 2.3, 2.5, 2.8 } }, { "${QUI==="cerf"?"chasseur":QUI}", "eveil", { 0.3, 1, 2.6 } } } do
	for _, t in e[3] do
		local m = dossier[e[1]]:Clone()
		local bouger = CONFIG.articuler(m)
		bouger(CFrame.new(0, 0, 0), {})
		local h = m.LeftFoot.Size.Y / 2 - m.LeftFoot.Position.Y
		x += e[2] == "mue" and 5 or 8
		bouger(CFrame.new(x - 32, h, 0) * CFrame.Angles(0, math.rad(200), 0), POSES[e[2]][2](t))
		note(e[2], t, m)
	end
end`,M.scr);
if(process.env.IMAGES){O.push({n:"Sol",s:[90,1,40],p:[0,-.5,0],r:[1,0,0,0,1,0,0,0,1],c:[.2,.19,.19],f:"Block",m:"Slate",tr:0,w:0});fs.writeFileSync("mue_poses_decor.json",JSON.stringify(O));fs.writeFileSync("scene_muep.json",JSON.stringify({fichiers:["mue_poses_decor.json"],taille:[1800,420],oeil:[0,5,34],vise:[0,3.6,0],focale:21,ambiante:.3,expo:1.2,ciel:[[.1,.12,.18],[.05,.05,.08]],lampes:[[[-14,14,14],2600,[1,.85,.7],1],[[20,14,-12],3000,[1,.25,.2],1]]}))}
console.log(rate?"RATE":"TOUT BON : la transformation");process.exit(rate?1:0);
