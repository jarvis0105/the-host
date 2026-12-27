// Les chasseurs sculptés, importés comme le ferait Roblox (autre échelle, autre place, tournés) puis montés par le vrai code du serveur :
// chaque membre à sa place, les yeux sur la tête, les sabots au sol, la hache dans la paume, et les corps en cubes si un modèle manque.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs"),{assembler}=await import("./acteurs.mjs");
let faux=0;const dire=(ok,t)=>{console.log(ok?"ok":"<<< ECART",t);if(!ok){faux++;process.exitCode=1}};
const cfg=fs.readFileSync(M.D+"Config.luau","utf8").match(/Modeles3D = \{([^}]*)\}/)[1],noms=[...cfg.matchAll(/(\w+) = \d+/g)].map(x=>x[1]);
let tri=0;for(const n of noms){const f=M.D+"modeles/monstres/"+n;if(!fs.existsSync(f+".glb")||!fs.existsSync(f+".json")){dire(false,"fichier absent : "+n);continue}
 const j=JSON.parse(fs.readFileSync(f+".json"));tri=Math.max(...j.pieces.map(p=>p.tri),tri);const b=fs.readFileSync(f+".glb"),g=JSON.parse(b.subarray(20,20+b.readUInt32LE(12)));
 const l=g.nodes.map(x=>x.name).sort().join(),k=j.pieces.map(p=>p.n).sort().join();if(l!==k||!["RepO","RepX","RepY"].every(r=>k.includes(r)))dire(false,n+" : le .glb et le .json ne disent pas la même chose")}
// Les ratons : des mèches ouvertes, dont le dessous (un pan sur trois) prend exprès la lumière du dessus ; seul le sens des faces compte.
// Le volume signé d'un morceau fermé est positif quand ses faces regardent dehors. Roblox n'affiche pas l'envers : à l'envers, on voit l'intérieur du crâne.
for(const n of noms){const b=fs.readFileSync(M.D+"modeles/monstres/"+n+".glb"),l=b.readUInt32LE(12),g=JSON.parse(b.subarray(20,20+l)),o=28+l,lire=(i,k)=>{const a=g.accessors[i],v=g.bufferViews[a.bufferView],d=o+(v.byteOffset||0)+(a.byteOffset||0),t=a.componentType;return t===5126?b.readFloatLE(d+4*k):t===5125?b.readUInt32LE(d+4*k):b.readUInt16LE(d+2*k)},envers=[];
 for(const x of g.nodes){if(x.mesh===undefined||x.name.startsWith("Rep"))continue;const p=g.meshes[x.mesh].primitives[0],nb=g.accessors[p.indices].count,s=i=>[0,1,2].map(k=>lire(p.attributes.POSITION,3*i+k)),c=s(0);let v=0,q=0;
  for(let i=0;i<nb;i+=3){const id=[0,1,2].map(k=>lire(p.indices,i+k)),[A,B,C]=id.map(i=>s(i).map((y,k)=>y-c[k])),w=[B[1]*C[2]-B[2]*C[1],B[2]*C[0]-B[0]*C[2],B[0]*C[1]-B[1]*C[0]];v+=A[0]*w[0]+A[1]*w[1]+A[2]*w[2];
   const f=[0,1,2].map(k=>B[k]-A[k]),h=[0,1,2].map(k=>C[k]-A[k]),z=[f[1]*h[2]-f[2]*h[1],f[2]*h[0]-f[0]*h[2],f[0]*h[1]-f[1]*h[0]];if([0,1,2].reduce((t,k)=>t+z[k]*lire(p.attributes.NORMAL,3*id[0]+k),0)<0)q++}
  const poils=/^(Cou|Criniere|(Left|Right)(UpperLeg|LowerLeg|Foot))$/.test(x.name)&&/^(cerf|creature)/.test(n); /* des mèches, comme les ratons */
  if(["ratons","vestiaire"].includes(n)?q>nb/3*.4:v<=0||q>nb/3*(poils?.4:.1))envers.push(x.name)}
 if(envers.length)dire(false,n+" : à l'envers, invisible de l'extérieur dans Roblox : "+envers.join())}
dire(true,"faces des modèles contrôlées");
dire(tri<20000,`${noms.length} modèles, ${tri} triangles au plus par morceau (limite de Roblox : 20 000)`);
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
const L=[["cerf"],["bouffon"],["creature"],...noms.filter(n=>n.startsWith("cerf_")).map(n=>["cerf",n]),...noms.filter(n=>n.startsWith("bouffon_")).map(n=>["bouffon",n])];
s+="\n"+L.map(([q,k],i)=>`do local p = creerCorps("proprio", 1, { ${q} = ${k?`"${k}"`:"nil"} }, nil, "${q}") p.Name = "Essai${i}" p.Parent = workspace end`).join("\n")
 +`\nlocal gardes = {} for k, v in Catalogue.Sculptures do gardes[k] = v end table.clear(Catalogue.Sculptures)\nfor i, q in { "cerf", "bouffon", "creature" } do local p = creerCorps("proprio", 1, {}, nil, q) p.Name = "Cubes" .. i p.Parent = workspace end\nfor k, v in gardes do Catalogue.Sculptures[k] = v end`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const MEMBRES=["Head","UpperTorso","LowerTorso",...["Left","Right"].flatMap(c=>["UpperArm","LowerArm","Hand","UpperLeg","LowerLeg","Foot"].map(m=>c+m))];
const PARENT={Head:"UpperTorso",UpperTorso:"LowerTorso"};for(const c of["Left","Right"]){PARENT[c+"UpperArm"]="UpperTorso";PARENT[c+"LowerArm"]=c+"UpperArm";PARENT[c+"Hand"]=c+"LowerArm";PARENT[c+"UpperLeg"]="LowerTorso";PARENT[c+"LowerLeg"]=c+"UpperLeg";PARENT[c+"Foot"]=c+"LowerLeg"}
const boite=([x,c])=>{const s=x.pr.Size,e=[0,1,2].map(i=>(Math.abs(c.r[i*3])*s.X+Math.abs(c.r[i*3+1])*s.Y+Math.abs(c.r[i*3+2])*s.Z)/2),p=[c.p.X,c.p.Y,c.p.Z];return[p.map((v,i)=>v-e[i]),p.map((v,i)=>v+e[i])]};
const ecart=(a,b)=>Math.max(...[0,1,2].map(i=>Math.max(a[0][i]-b[1][i],b[0][i]-a[1][i])));
L.forEach(([q,k],i)=>{const m=M.workspace.FindFirstChild("Essai"+i),A=assembler(m),P=new Map(A.filter(([x])=>x.pr.Maille).map(x=>[x[0].pr.Maille.split("/")[1],x])),rac=m.FindFirstChild("HumanoidRootPart").pr.CFrame.p,nom=k||q,E=[];
 const manque=MEMBRES.filter(n=>!P.has(n));if(manque.length)return dire(false,nom+" : il manque "+manque.join());
 if([...P.values()].some(([x])=>!x.pr.Maille.startsWith(nom+"/")))E.push("mauvais skin");
 for(const n of MEMBRES)if(!((m.FindFirstChild(n).pr.Transparency??0)>=1))E.push(n+" en cube encore visible");
 for(const n in PARENT){const cou=n==="Head"&&P.get("Cou"),d=cou?Math.max(ecart(boite(P.get(n)),boite(cou)),ecart(boite(cou),boite(P.get(PARENT[n])))):ecart(boite(P.get(n)),boite(P.get(PARENT[n])));if(d>0)E.push(`${n} détaché de ${PARENT[n]} (${d.toFixed(2)})`)}
 const bas=Math.min(...["LeftFoot","RightFoot"].map(n=>boite(P.get(n))[0][1]))-rac.Y,attendu=-m.GetAttribute("Bas");if(Math.abs(bas-attendu)>.12)E.push(`pieds à ${bas.toFixed(2)} au lieu de ${attendu.toFixed(2)}`);
 for(const n of MEMBRES){const h=boite(P.get(n))[1][1]-boite(P.get(n))[0][1],max=/Arm|Leg/.test(n)?4:/Hand|Foot/.test(n)?2.6:/* griffes, canons */n==="Head"?6:n==="UpperTorso"?6.2:3.6; /* la cape du Chevalier */ if(h>max)E.push(`${n} haut de ${h.toFixed(1)} : un bout d'un autre membre y est resté`)}
 const yeux=A.filter(([x])=>x.pr.Name==="Eyes");if(yeux.length!==2||yeux.some(y=>ecart(boite(y),boite(P.get("Head")))>0))E.push("yeux hors de la tête");
 const h=m.FindFirstChild("Hache",true),H=new Map(A),manche=h.ch.filter(x=>x.pr.Size).sort((a,b)=>b.pr.Size.Y-a.pr.Size.Y)[0];if(ecart(boite([manche,H.get(manche)]),boite(P.get("RightHand")))>0)E.push("hache hors de la main");
 dire(!E.length,`${nom} : ${E.join(" ; ")||`${P.size} membres, ${Math.max(...[...P.values()].map(x=>boite(x)[1][1]-rac.Y-attendu)).toFixed(1)} studs de haut`}`)});
// Le squelette du visage : cinq pivots pour un skin sculpté par nos scripts, la mâchoire seule pour le cerf ; chacun rend son morceau à sa place au repos ; cinq visages pour la Créature, un seul visible.
{const vis=i=>M.workspace.FindFirstChild("Essai"+i).desc(),piv=k=>vis(k).filter(x=>x.c==="Weld"&&(x.pr.Name==="Pivot"||x.pr.Name==="Charniere")),c=[...piv(0),...piv(4)],loin=c.map(w=>{const a=w.pr.Part0.pr.CFrame.mul(w.pr.C0).p,b=w.pr.Part1.pr.CFrame.mul(w.pr.C1).p;return Math.hypot(a.X-b.X,a.Y-b.Y,a.Z-b.Z)});
 dire(piv(0).length===3&&piv(4).length===3&&Math.max(...loin)<.01,`cerf : ${piv(0).length} pivot, skin : ${piv(4).length}, écart au repos ${Math.max(...loin).toFixed(3)}`);
 const g=vis(2).filter(x=>x.pr.Maille&&["Head","Quart","Mi","Trois","Cri"].includes(x.pr.Maille.split("/")[1])),v=g.filter(x=>(x.pr.Transparency??0)<1);dire(g.length===5&&v.length===1&&v[0].pr.Maille.endsWith("/Head"),`creature : ${g.length} visages, un seul visible`)}
for(let i=1;i<=3;i++){const m=M.workspace.FindFirstChild("Cubes"+i),n=m.desc().filter(x=>x.pr.Size&&(x.pr.Transparency??0)<1);dire(n.length>40&&!n.some(x=>x.pr.Maille),`sans modèle : corps en cubes, ${n.length} pièces`)}
{const l=M.workspace.desc().filter(x=>x.c==="AnimationConstraint");dire(l.length>100&&l.every(x=>x.pr.IsKinematic===true),`${l.length} articulations suivent les poses (IsKinematic)`)}
const gal=M.RS.FindFirstChild("PortraitsPasChezMoi");dire(noms.filter(n=>/^cerf_/.test(n)).every(n=>gal.FindFirstChild(n)),"un mannequin par skin sculpté");
// Le survivant : quinze articulations, chaque pièce à sa place et dans le bon sens (l'import les retourne), une seule manchette, et la combinaison achetée qui repeint tout.
{const m=gal.FindFirstChild("raton1"),l=m.desc(),D=m.FindFirstChild("Details").ch,Z=n=>D.filter(x=>x.GetAttribute("Zone")===n),R=m.FindFirstChild("HumanoidRootPart").pr.CFrame,ref=JSON.parse(fs.readFileSync("../modeles/monstres/survivant.json")).pieces.filter(q=>!q.n.startsWith("Rep"));
 dire(l.filter(x=>x.c==="AnimationConstraint").length===15&&D.length===ref.length,"le survivant : quinze articulations, "+D.length+" pièces");
 const pire=Math.max(...D.map(x=>{const q=ref.find(q=>x.pr.Maille?.split("/")[1]===q.n),p=R.Inverse().mul(x.pr.CFrame);return Math.max(Math.hypot(p.p.X-q.c[0],p.p.Y-q.c[1],p.p.Z-q.c[2]),Math.abs(x.pr.Size.X-q.t[0]),Math.abs(x.pr.Size.Y-q.t[1]),Math.abs(p.r[0]+1)+Math.abs(p.r[4]-1))}));dire(pire<.01,"tout à sa place et à l'endroit : "+pire.toFixed(4));
 const vu=(m,n)=>m.FindFirstChild("Details").ch.some(x=>x.GetAttribute("Zone")===n&&(x.pr.Transparency??0)<1),manches=m=>["Laine","Long","Cuir"].filter(n=>vu(m,n)).join();const visages=m=>m.FindFirstChild("Details").ch.filter(x=>x.GetAttribute("Zone")==="Visage"&&(x.pr.Transparency??0)<1).map(x=>x.pr.Name).join();dire(manches(m)==="Laine"&&visages(m)==="Calme","en noir : une seule manchette, un seul visage");
 const C=M.G.t.require(M.RS.FindFirstChild("Catalogue")),cat=C.get?C:C[0]??C.a?.[0],c=m.Clone(),a=cat.get("ParId").get("combi_bordeaux");M.R.c(cat.get("costumer"),[c,a,undefined],0);dire(manches(c)==="Cuir"&&visages(c)==="Calme"&&c.FindFirstChild("Details").ch.filter(x=>x.GetAttribute("Zone")==="Veste").every(x=>Math.abs(x.pr.Color.R-118/255)<.01),"Bordeaux : la veste change, gants de cuir, le même visage")}
console.log(faux?faux+" ECART":"TOUT BON : monstres");
