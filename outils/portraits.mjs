// Les portraits de la boutique et de l'inventaire, tels que UI.portrait les pose : corps, caméra, lumière. node portraits.mjs, puis bash portraits.sh sortie.jpg cerf creature mousse…
// HALL=1 : écrit hub.json avec les statues dans leur attitude, pour vue.py.
// GRAND=0 : les petites cartes. Les noms : cerf, bouffon, creature, puis les combinaisons (pelage_…).
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
if(process.env.HALL){M.charger("H",`local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue")) for _, m in game:GetService("CollectionService"):GetTagged("Statue") do C.camper(m, m.HumanoidRootPart.CFrame) end`,M.scr);const h=M.workspace.FindFirstChild("Decor").FindFirstChild("Hub"),O=M.exporter(h,"hub.json"),sp=h.desc().filter(x=>x.c==="SpotLight"&&x.pr.Name==="Rasante").map(x=>{const f=x.par.pr.CFrame,d=f.mul(new M.CF(new M.V(0,0,-1))).p;return["SpotLight",[f.p.X,f.p.Y,f.p.Z],[d.X-f.p.X,d.Y-f.p.Y,d.Z-f.p.Z],x.pr.Brightness,x.pr.Range,x.pr.Angle,[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B]]});fs.writeFileSync("hub_spots.json",JSON.stringify(sp));console.log("hall",O.length,sp.length);process.exit()}
await import("./gui.mjs");M.tache.defer=M.tache.spawn;for(const x of M.game.GetService("ReplicatedStorage").ch.filter(x=>x.pr.Name==="PortraitsPasChezMoi"))if(!x.ch.length)x.Destroy();
const grand=process.env.GRAND!=="0",faits={};M.G.t.pret=(n,v)=>{faits[n]=v};M.G.t.erreur=(n,e)=>console.log("ECHEC",n,e);
M.charger("P",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface")) local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
local f = Instance.new("Folder") f.Name = "Portraits" f.Parent = workspace
local vrai = task.wait
local function un(nom, modele, article)
	pret(nom, UI.portrait(f, modele, UDim2.fromOffset(100, 100), UDim2.new(), ${grand?"nil":'modele == "raton1" and 6.5 or 11'}, article, ${grand}))
end
un("cerf", "chasseur") un("bouffon", "bouffon") un("creature", "creature")
for _, a in C.Articles do if a.slot == "combinaison" then un(a.id, "raton1", a) end end`,M.scr);
const N=[];for(const[n,v]of Object.entries(faits)){const m=v.ch.find(x=>x.c==="Model"),c=v.pr.CurrentCamera?.pr.CFrame;if(!m||!c){console.log("ECHEC sans image",n);process.exitCode=1;continue}
 const O=[...M.exporter(m,"ecrans/S_p_"+n+".json",p=>p.pr.Size)];for(const p of v.ch)if(p.pr.Size&&p.pr.CFrame&&p.c==="Part"){const f=p.pr.CFrame;O.push({n:"Pied",s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[f.p.X,f.p.Y,f.p.Z],r:f.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:"Cylinder",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0})}
 if(grand){const y=q=>{const f=q.pr.CFrame,t=q.pr.Size;return f.p.Y-(Math.abs(f.RightVector.Y)*t.X+Math.abs(f.UpVector.Y)*t.Y+Math.abs(f.LookVector.Y)*t.Z)/2},vus=m.desc().filter(q=>q.pr.Size&&q.pr.CFrame&&(q.pr.Transparency??0)<1),socle=v.ch.filter(x=>x.c==="Part"),haut=Math.max(...socle.filter(x=>(x.pr.Transparency??0)===0&&x.pr.Size.X>.3).map(x=>x.pr.CFrame.p.Y+x.pr.Size.X/2)),bas=Math.min(...vus.map(y)),de=k=>m.desc().filter(q=>q.pr.Maille?.split("/")[1]?.startsWith(k)),pied=c=>Math.min(...de(c+"Foot").map(y)),main=c=>de(c+"Hand")[0].pr.CFrame.p.Y; // posé sur son socle, les deux pieds presque à plat, les bras jamais pareils
  const mal=[];if(socle.length<7)mal.push("pas de socle");if(Math.abs(bas-haut)>.12)mal.push("flotte de "+(bas-haut).toFixed(2));if(Math.abs(pied("Left")-pied("Right"))>.45)mal.push("pieds à "+(pied("Left")-pied("Right")).toFixed(2));if(Math.abs(main("Left")-main("Right"))<.25)mal.push("bras symétriques");if(mal.length){console.log("RATE",n,mal.join(", "));process.exitCode=1}}
 fs.writeFileSync("ecrans/S_p_"+n+".json",JSON.stringify(O));const w=c.mul(new M.CF(new M.V(0,0,-1))).p,k=x=>[x.R,x.G,x.B].map(y=>Math.round(y*255)).join(),d=v.pr.LightDirection;
 N.push([n,[c.p.X,c.p.Y,c.p.Z].map(x=>x.toFixed(3)).join(),[w.X,w.Y,w.Z].map(x=>x.toFixed(3)).join(),v.pr.CurrentCamera.pr.FieldOfView,k(v.pr.Ambient),k(v.pr.LightColor),[d.X,d.Y,d.Z].map(x=>x.toFixed(3)).join()].join(" "))}
fs.writeFileSync("ecrans/portraits.txt",N.join("\n")+"\n");if(!process.exitCode)console.log("TOUT BON : les portraits");console.log(N.join("\n"));process.exit(process.exitCode||0);
