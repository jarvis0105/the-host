// Le plongeon, sur le vrai corps : à plat ventre sur le sol (ni dedans, ni au-dessus) le temps voulu, puis debout. IMAGES=1 : écrit plonge.json, sept instants côte à côte, à rendre avec affiche.py.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const O=[];let rate=0;
const bas=m=>Math.min(...m.desc().filter(p=>p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9&&p.pr.Name!=="HumanoidRootPart").map(p=>{const f=p.pr.CFrame,s=p.pr.Size;return f.p.Y-(Math.abs(f.RightVector.Y)*s.X+Math.abs(f.UpVector.Y)*s.Y+Math.abs(f.LookVector.Y)*s.Z)/2}));
M.G.t.note=(t,m,x)=>{const b=bas(m),D=M.G.t.D;const sol=t>=.5&&t<=1.04;console.log(t.toFixed(2),"dessous",b.toFixed(2),"tête",m.FindFirstChild("Head").pr.CFrame.p.Y.toFixed(2));if(sol&&(b<-.45||b>.3)||t>1.49&&Math.abs(b)>.25){rate++;console.log("RATE : il n'est pas posé au sol à",t)}
 for(const p of m.desc())if(p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9)O.push({n:p.pr.Name,g:p.pr.Maille,s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[p.pr.CFrame.p.X,p.pr.CFrame.p.Y,p.pr.CFrame.p.Z],r:p.pr.CFrame.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:p.pr.Shape?.Name||"Block",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0})};
M.charger("P",`local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local src = game:GetService("ReplicatedStorage").PortraitsPasChezMoi.raton1
for k, t in { 0.1, 0.24, 0.42, 0.6, 0.9, 1.14, 1.28, 1.5 } do
	local m = src:Clone()
	local bouger = C.articuler(m)
	bouger(CFrame.new(0, 0, 0), {})
	local pied = m.LeftFoot
	local h = pied.Size.Y / 2 - pied.Position.Y
	bouger(CFrame.new(0, h, (k - 4.5) * -6) , C.Poses.plonge[2](t))
	note(t, m)
end`,M.scr);
if(process.env.IMAGES){O.push({n:"Sol",s:[40,1,60],p:[0,-.5,0],r:[1,0,0,0,1,0,0,0,1],c:[.3,.26,.22],f:"Block",m:"Wood",tr:0,w:0});fs.writeFileSync("plonge_decor.json",JSON.stringify(O));fs.writeFileSync("plonge.json",JSON.stringify({fichiers:["plonge_decor.json"],taille:[1500,420],oeil:[34,8,0],vise:[0,1.8,0],focale:27,ambiante:.6,expo:1.3,ciel:[[.3,.35,.45],[.2,.2,.25]],lampes:[[[12,14,10],900,[1,.9,.8],1]]}))}
console.log(rate?"RATE":"TOUT BON : le plongeon");process.exit(rate?1:0);
