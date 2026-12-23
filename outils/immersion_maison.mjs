// L'immersion dans une vraie maison : node immersion_maison.mjs <lieu>. Combien de fenêtres donnent un rai de lune, combien de lampes se balancent, quel écho pièce par pièce.
import fs from"fs";import*as M from"./monde.mjs";
const V=M.V,CF=M.CF,E=M.G.t.Enum,id=process.argv[2]||"manoir",mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
M.modeles();let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(4)\nlocal pz = genererPlan(rng)\nlocal mz = construireMaison(pz, rng)\nPartie.decharge(mz)\nPartie.lieu = "${id}" if "${id}" ~= "manoir" then Partie.decorer("${id}", mz) end\nfor i, t in pz.types do local m = centre(i) task.piece(t, m.X, m.Z) end\n`;
const pieces=[];M.G.t.task.piece=(t,x,z)=>{pieces.push([t,x,z])};const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const ws=M.workspace,maison=ws.FindFirstChild("Maison"),L=M.game.GetService("Lighting");L.pr.ExposureCompensation=0;L.pr.Brightness??=1;
const vieux=ws.FindFirstChild("Decor"),hub=vieux.FindFirstChild("Hub"),zd=ws.FindFirstChild("ZonesDepart");
const g=await import("./gui.mjs");for(const n of["Decor","ZonesDepart"])for(const x of ws.ch.filter(x=>x.pr.Name===n))if(x!==vieux&&x!==zd)x.ecrit("Parent",undefined);
const j=g.joueur;mk("Part","P",mk("Model","Marteau",M.RS));const po=M.RS.FindFirstChild("PortraitsPasChezMoi")??mk("Folder","PortraitsPasChezMoi",M.RS),mn=po.FindFirstChild("mains")??mk("Folder","mains",po);for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mn.FindFirstChild(c+n)??mk("MeshPart",c+n,mn);
const pe=mk("Model","Moi",ws),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new CF(new V(0,4,0));hr.pr.AssemblyLinearVelocity=new V();j.ecrit("Character",pe);ws.pr.CurrentCamera.pr.FieldOfView=70;CF.prototype.ToOrientation=()=>[0,0,0];M.Inst.prototype.BindToRenderStep=()=>{};
for(const x of[...maison.desc(),...vieux.desc()])for(const t of[...x.tags])if(t!=="Ombre")x.tags.delete(t); // ni portraits ni statues : hors sujet ici
// Boîtes englobantes de tout ce qui se heurte.
const B=[...maison.desc(),...vieux.ch.filter(x=>x!==hub).flatMap(x=>[x,...x.desc()])].filter(x=>x.pr.Size&&x.pr.CFrame&&x.pr.CanCollide!==false).map(x=>{const c=x.pr.CFrame,t=x.pr.Size,r=c.r,e=i=>(Math.abs(r[i*3])*t.X+Math.abs(r[i*3+1])*t.Y+Math.abs(r[i*3+2])*t.Z)/2;return{x,a:[c.p.X-e(0),c.p.Y-e(1),c.p.Z-e(2)],b:[c.p.X+e(0),c.p.Y+e(1),c.p.Z+e(2)]}});
M.Inst.prototype.Raycast=function(o,d){const O=[o.X,o.Y,o.Z],D=[d.X,d.Y,d.Z];let m=null;for(const q of B){let a=0,z=1,n=-1,h=false;for(let i=0;i<3&&!h;i++){if(Math.abs(D[i])<1e-9){if(O[i]<q.a[i]||O[i]>q.b[i])h=true;continue}let u=(q.a[i]-O[i])/D[i],v=(q.b[i]-O[i])/D[i];if(u>v)[u,v]=[v,u];if(u>a){a=u;n=i}if(v<z)z=v}if(!h&&n>=0&&a<=z&&(!m||a<m.a))m={a,q}}if(m)return new M.T([["Position",o.add(d.mul(m.a))],["Instance",m.q.x],["Material",m.q.x.pr.Material]])};
let T0=100;M.G.t.os.clock=()=>T0;M.G.t.task.delay=(d,f)=>f();let sens,sonder,etat;M.G.t.task.ouvrir=(a,b,c)=>{sens=a;sonder=b;etat=c};
const src=fs.readFileSync(M.D+"Client.client.luau","utf8"),porte="	task.spawn(function()\n		while true do\n			task.wait(0.25)\n			if enPartie() and lieu then";
M.charger("Client.client.luau",src.replace(porte,"	task.ouvrir(sens, sonder, function() return lampes, carreaux end)\n"+porte));
const tab=M.RS.FindFirstChild("PartieEnCours")??mk("Folder","PartieEnCours",M.RS);tab.SetAttribute("Lieu",id);tab.SetAttribute("Meteo","pluie");j.SetAttribute("Role","intrus");j.SetAttribute("Statut","actif");j.SetAttribute("EnPartie",true);
const r=etat(),[lampes,carreaux]=(r.a??r).map(x=>x.arr());
console.log(id,"vitres",maison.desc().filter(x=>x.pr.Name==="Vitre").length,"rais",carreaux.length,"| lampes",lampes.length,"pièces par lampe",[...new Set(lampes.map(l=>l.get("pieces").len()))].join("/"),"attache au plafond :",[...new Set(lampes.map(l=>l.get("attache").Y.toFixed(1)))].join(" "));
for(const c of carreaux.slice(0,3)){const h=c.get("haut"),b=c.get("bas");console.log("  rai",[h.X,h.Y,h.Z].map(v=>v.toFixed(1)).join(","),"->",[b.X,b.Y,b.Z].map(v=>v.toFixed(1)).join(","))}
const cam=ws.pr.CurrentCamera,vu={},voir=(nom,x,y,z)=>{cam.pr.CFrame=new CF(new V(x,y,z));for(let k=0;k<6;k++){T0+=.25;sonder()}const e=M.game.GetService("SoundService").pr.AmbientReverb.Name,a=ws.FindFirstChild("Averse").ch.find(q=>q.c==="ParticleEmitter").pr.Enabled;(vu[e+(a?" + pluie":"")]??=[]).push(nom)};
for(const[t,x,z]of pieces)voir(t,x+2,5.5,z+2);voir("CAVE",0,-6,-45);voir("RUE",0,5,84);voir("JARDIN",40,5,66);voir("PARKING",0,5,-92);console.log(" ",Object.entries(vu).map(([k,v])=>k+" : "+v.join(", ")).join("\n  "));
console.log("  flaques",ws.FindFirstChild("Flaques")?.ch.length);process.exit(0);
