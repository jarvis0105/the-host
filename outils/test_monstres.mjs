// Les chasseurs sculptés, importés comme le ferait Roblox (autre échelle, autre place, tournés) puis montés par le vrai code du serveur :
// chaque membre à sa place, les yeux sur la tête, les sabots au sol, la hache dans la paume, et les corps en cubes si un modèle manque.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs"),{assembler}=await import("./acteurs.mjs");
let faux=0;const dire=(ok,t)=>{console.log(ok?"ok":"<<< ECART",t);if(!ok){faux++;process.exitCode=1}};
const cfg=fs.readFileSync(M.D+"Config.luau","utf8").match(/Modeles3D = \{([^}]*)\}/)[1],noms=[...cfg.matchAll(/(\w+) = \d+/g)].map(x=>x[1]);
let tri=0;for(const n of noms){const f=M.D+"modeles/monstres/"+n;if(!fs.existsSync(f+".glb")||!fs.existsSync(f+".json")){dire(false,"fichier absent : "+n);continue}
 const j=JSON.parse(fs.readFileSync(f+".json"));tri=Math.max(...j.pieces.map(p=>p.tri),tri);const b=fs.readFileSync(f+".glb"),g=JSON.parse(b.subarray(20,20+b.readUInt32LE(12)));
 const l=g.nodes.map(x=>x.name).sort().join(),k=j.pieces.map(p=>p.n).sort().join();if(l!==k||!["RepO","RepX","RepY"].every(r=>k.includes(r)))dire(false,n+" : le .glb et le .json ne disent pas la même chose")}
dire(tri<20000,`${noms.length} modèles, ${tri} triangles au plus par morceau (limite de Roblox : 20 000)`);
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
const L=[["cerf"],["chevalier"],["creature"],...noms.filter(n=>n.startsWith("cerf_")).map(n=>["cerf",n])];
s+="\n"+L.map(([q,k],i)=>`do local p = creerCorps("proprio", 1, { cerf = ${k?`"${k}"`:"nil"} }, nil, "${q}") p.Name = "Essai${i}" p.Parent = workspace end`).join("\n")
 +`\nlocal gardes = {} for k, v in Catalogue.Sculptures do gardes[k] = v end table.clear(Catalogue.Sculptures)\nfor i, q in { "cerf", "chevalier", "creature" } do local p = creerCorps("proprio", 1, {}, nil, q) p.Name = "Cubes" .. i p.Parent = workspace end\nfor k, v in gardes do Catalogue.Sculptures[k] = v end`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const MEMBRES=["Head","UpperTorso","LowerTorso",...["Left","Right"].flatMap(c=>["UpperArm","LowerArm","Hand","UpperLeg","LowerLeg","Foot"].map(m=>c+m))];
const PARENT={Head:"UpperTorso",UpperTorso:"LowerTorso"};for(const c of["Left","Right"]){PARENT[c+"UpperArm"]="UpperTorso";PARENT[c+"LowerArm"]=c+"UpperArm";PARENT[c+"Hand"]=c+"LowerArm";PARENT[c+"UpperLeg"]="LowerTorso";PARENT[c+"LowerLeg"]=c+"UpperLeg";PARENT[c+"Foot"]=c+"LowerLeg"}
const boite=([x,c])=>{const s=x.pr.Size,e=[0,1,2].map(i=>(Math.abs(c.r[i*3])*s.X+Math.abs(c.r[i*3+1])*s.Y+Math.abs(c.r[i*3+2])*s.Z)/2),p=[c.p.X,c.p.Y,c.p.Z];return[p.map((v,i)=>v-e[i]),p.map((v,i)=>v+e[i])]};
const ecart=(a,b)=>Math.max(...[0,1,2].map(i=>Math.max(a[0][i]-b[1][i],b[0][i]-a[1][i])));
L.forEach(([q,k],i)=>{const m=M.workspace.FindFirstChild("Essai"+i),A=assembler(m),P=new Map(A.filter(([x])=>x.pr.Maille).map(x=>[x[0].pr.Maille.split("/")[1],x])),rac=m.FindFirstChild("HumanoidRootPart").pr.CFrame.p,nom=k||q,E=[];
 const manque=MEMBRES.filter(n=>!P.has(n));if(manque.length)return dire(false,nom+" : il manque "+manque.join());
 if([...P.values()].some(([x])=>!x.pr.Maille.startsWith(nom+"/")))E.push("mauvais skin");
 for(const n of MEMBRES)if(!((m.FindFirstChild(n).pr.Transparency??0)>=1))E.push(n+" en cube encore visible");
 for(const n in PARENT){const d=ecart(boite(P.get(n)),boite(P.get(PARENT[n])));if(d>0)E.push(`${n} détaché de ${PARENT[n]} (${d.toFixed(2)})`)}
 const bas=Math.min(...["LeftFoot","RightFoot"].map(n=>boite(P.get(n))[0][1]))-rac.Y,attendu=-m.GetAttribute("Bas");if(Math.abs(bas-attendu)>.12)E.push(`pieds à ${bas.toFixed(2)} au lieu de ${attendu.toFixed(2)}`);
 const yeux=A.filter(([x])=>x.pr.Name==="Eyes");if(yeux.length!==2||yeux.some(y=>ecart(boite(y),boite(P.get("Head")))>0))E.push("yeux hors de la tête");
 const h=m.FindFirstChild("Hache",true),H=new Map(A),manche=h.ch.filter(x=>x.pr.Size).sort((a,b)=>b.pr.Size.Y-a.pr.Size.Y)[0];if(ecart(boite([manche,H.get(manche)]),boite(P.get("RightHand")))>0)E.push("hache hors de la main");
 dire(!E.length,`${nom} : ${E.join(" ; ")||`${P.size} membres, ${Math.max(...[...P.values()].map(x=>boite(x)[1][1]-rac.Y-attendu)).toFixed(1)} studs de haut`}`)});
for(let i=1;i<=3;i++){const m=M.workspace.FindFirstChild("Cubes"+i),n=m.desc().filter(x=>x.pr.Size&&(x.pr.Transparency??0)<1);dire(n.length>60&&!n.some(x=>x.pr.Maille),`sans modèle : corps en cubes, ${n.length} pièces`)}
{const l=M.workspace.desc().filter(x=>x.c==="AnimationConstraint");dire(l.length>100&&l.every(x=>x.pr.IsKinematic===true),`${l.length} articulations suivent les poses (IsKinematic)`)}
const gal=M.RS.FindFirstChild("PortraitsPasChezMoi");dire(noms.filter(n=>/^cerf_|gueule/.test(n)).every(n=>gal.FindFirstChild(n)),"un mannequin par skin sculpté, et la gueule");
console.log(faux?faux+" ECART":"TOUT BON : monstres");
