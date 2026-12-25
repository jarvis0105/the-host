// Joue la fuite (dernière livraison) sur la vraie maison, les vrais corps et la vraie caméra : contrôle les places, écrit ecrans/film_*.json et film.txt pour film.sh.
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";
const P=M.Inst.prototype,CF=M.CF,V=M.V;
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`
local rng = Random.new(4)
local mz = construireMaison(genererPlan(rng), rng)
Partie.decharge(mz)
local sac = {} -- la dernière livraison : cinq objets et le gros lot
for k = 1, 6 do
	local b = creerPart({ Name = "Butin", Size = k == 6 and V(4.8, 3.2, 4.4) or V(1.8, 1.7, 1.6), Color = Color3.fromRGB(k * 30, 120, 60), Position = V(0, 0, 0) }, workspace)
	b:SetAttribute("Gros", k == 6 or nil)
	local pp = Instance.new("ProximityPrompt")
	pp.Parent = b
	table.insert(sac, b)
end
for k, d in { { "intrus", "Carry" }, { "intrus", "Sneak" }, { "intrus", "Brain" }, { "intrus", "Chaos" }, { "proprio" } } do
	local perso = Instance.new("Model")
	perso.Name, perso.Parent = "Essai" .. k, workspace
	creerCorps(d[1], d[2] or 1, {}, nil, d[1] == "proprio" and "cerf" or nil).Parent = perso
end
`;
// VEHICULES="vehicule_neon vehicule_or" node test_film.mjs : le film avec les véhicules des ratons.
if(process.env.VEHICULES)s+="\nPartie.garer({"+process.env.VEHICULES.split(" ").map(v=>`{ GetAttribute = function() return "${v}" end }`).join(",")+"})\n";
const LIEU=process.env.LIEU||"manoir";s+=`\nPartie.lieu = "${LIEU}" Partie.decorer("${LIEU}", mz)\n`; // LIEU=backrooms : la fuite dans ce lieu
s+="\nPartie.charger(sac, true)\n";
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const g=await import("./gui.mjs");
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const pe=mk("Model","Moi",M.workspace),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new CF(new V(0,4,0));hr.pr.Size=new V(2,2,1);hr.pr.AssemblyLinearVelocity=new V();g.joueur.ecrit("Character",pe);
const cam=M.workspace.pr.CurrentCamera;cam.pr.FieldOfView=70;P.BindToRenderStep=()=>{};
M.charger("Client.client.luau");
g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","intrus");
let T0=1000;M.G.t.os.clock=()=>T0;M.G.t.task.wait=d=>{T0+=d||.03;return d};
const maison=M.workspace.FindFirstChild("Maison"),vans=maison.desc().filter(x=>x.pr.Name==="Fourgon"),RS=M.game.GetService("RunService");
if(vans.length!==3)throw Error("trois camionnettes attendues : "+vans.length);
const equipage=+process.argv[2]||4,QUAND=[.9,2.2,3.4,4.2,5.2,5.8,6.4,6.8,8,9.4,11],vus=[],erreurs=new Set();
const debut=T0,chez=vans[0].GetPivot();
const lire1=()=>maison.FindFirstChild("Fuite")?.ch.filter(x=>x.FindFirstChild("HumanoidRootPart"))||[];
RS.lit("Heartbeat").Wait=()=>{T0+=1/30;
 for(const m of [...lire1(),...vans.map(v=>v.FindFirstChild("Corps"))])if(m)for(const d of m.desc())if(d.c==="AnimationConstraint")d.pr.Transform=new CF();
 RS.ev?.Heartbeat?.tirer(1/30);RS.pr.Heartbeat?.tirer?.(1/30);(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(1/30);
 const t=T0-debut-1/30; // l'image d'avant est complète : on la contrôle
 if(t<.4)return;const van=vans[0].GetPivot(),L=lire1(),cerf=L.find(m=>m.GetAttribute("Role")==="proprio"),R=L.filter(m=>m!==cerf);
 if(R.length!==equipage||!cerf)erreurs.add("acteurs : "+R.length+" ratons, cerf "+!!cerf);
 R.forEach((m,n)=>{if(t<2.8)return;const d=van.Inverse().mul(m.FindFirstChild("HumanoidRootPart").pr.CFrame).p;if(Math.abs(d.X)>2.6||d.Z>5.4||d.Z<-1.6)erreurs.add(`raton ${n+1} hors de la caisse`);
  const bas=Math.min(...assembler(m).map(([x,c])=>{const q=van.Inverse().mul(c),s=x.pr.Size;return q.p.Y-(Math.abs(q.r[3])*s.X+Math.abs(q.r[4])*s.Y+Math.abs(q.r[5])*s.Z)/2})),haut=Math.max(...assembler(m).filter(([x])=>x.pr.Name==="Head").map(([,c])=>van.Inverse().mul(c).p.Y));m.bas=[Math.min(m.bas?.[0]??9,bas),Math.max(m.bas?.[1]??0,haut)]});
 const c=cerf&&van.Inverse().mul(cerf.FindFirstChild("HumanoidRootPart").pr.CFrame).p;if(c&&t>2.7)fuite.ecart=Math.min(fuite.ecart,c.Z-5.9);
 if(vus.length<QUAND.length&&t>=QUAND[vus.length]){const l=[],pose=new Map();for(const m of[...L,...vans.map(v=>v.FindFirstChild("Corps"))])if(m)for(const[x,q]of assembler(m))pose.set(x,q);
  for(const x of maison.desc()){const q=pose.get(x)||x.pr.CFrame,s=x.pr.Size;if(!q||!s||(x.pr.Transparency??0)>.9||q.p.Z>-55)continue;const lu=x.ch.find(y=>/Light$/.test(y.c)&&y.c!=="SpotLight"),e=x.ch.find(y=>y.c==="SurfaceGui")?.ch.find(y=>y.c==="TextLabel");
   l.push({n:x.pr.Name,g:x.pr.Maille,s:[s.X,s.Y,s.Z],p:[q.p.X,q.p.Y,q.p.Z],r:q.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name||["Ball","Block","Cylinder"][x.forme]||"Block",m:x.pr.Name==="Eyes"?"Neon":x.pr.Material?.Name||"",tr:x.pr.Transparency??0,w:x.c==="WedgePart"?1:0,txt:e?.pr.Text,tc:e&&[e.pr.TextColor3.R,e.pr.TextColor3.G,e.pr.TextColor3.B],l:lu&&[lu.pr.Range??8,lu.pr.Brightness??1,lu.pr.Color?[lu.pr.Color.R,lu.pr.Color.G,lu.pr.Color.B]:[1,1,1]]})}
  const k=vus.length,o=cam.pr.CFrame,av=new V(-o.r[2],-o.r[5],-o.r[8]),f=p=>[p.X,p.Y,p.Z].map(v=>v.toFixed(3)).join(",");fs.writeFileSync(`ecrans/film_${k}.json`,JSON.stringify(l));vus.push(`film_${k} ${f(o.p)} ${f(o.p.add(av.mul(10)))}`)}};
const fuite={ecart:99};
const ev=M.RS.FindFirstChild("PasChezMoi").desc().find(x=>x.pr.Name==="Effet"),E=k=>M.workspace.FindFirstChild("Essai"+k);
ev.ev.OnClientEvent.tirer("depart",new M.T(vans.map((v,i)=>[i+1,v])),true,new M.T([1,2,3,4].slice(0,equipage).map(k=>[k,E(k)])),E(5));
fs.writeFileSync("ecrans/film.txt",vus.join("\n")+"\n");
const fin=vans[0].GetPivot().p;console.log("film : vues",vus.length,"durée",(T0-debut-4.5).toFixed(1),"s, camionnette à z",fin.Z.toFixed(0),"y",fin.Y.toFixed(1),", le cerf passe à",fuite.ecart.toFixed(1),"studs du pare-chocs");
if(maison.FindFirstChild("Fuite"))erreurs.add("les doubles restent après le film");
if(vus.length!==QUAND.length)erreurs.add("film trop court");
if(!(fuite.ecart>2&&fuite.ecart<8))erreurs.add("le cerf doit presque toucher la camionnette");
if(!(fin.Z<-240&&fin.Y<4))erreurs.add("la camionnette doit disparaître derrière la crête");
for(const e of erreurs)console.log("<<<",e);if(erreurs.size)process.exitCode=1;else console.log("TOUT BON : la fuite");
