// Les trois plans : chaque pièce, la cave, chaque cachette et chaque trou se rejoignent à pied (inondation, par pas d'un stud), et les Backrooms n'ont plus d'étage. GRAINES="1 2 3" pour choisir.
import fs from"fs";import*as M from"./monde.mjs";
M.hooks.maxAttentes=600;M.modeles();if(process.env.RAYONS)M.rayons();const id=process.argv[2]||"backrooms",graines=(process.env.GRAINES||"1 2 3").split(" ");
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nfor _, g in { ${graines.join(", ")} } do\nlocal rng = Random.new(g)\nlocal mz = construireMaison(genererPlan(rng), rng)\nmz.dossier.Name = "Maison" .. g\nPartie.plans.voulu = ${process.env.PLAN?`"${process.env.PLAN}"`:"nil"} Partie.lieu = "${id}" Partie.decorer("${id}", mz) Partie.alleger(mz.dossier)\nlocal n = 0 for _, t in mz.trous do if t[1]:GetAttribute("Sortie") then n += 1 end end\nprint("compte", "tiroirs", #mz.tiroirs, "cachettes", #mz.armoires, "butin", #mz.ailleurs, "lampes", #mz.lampes) mz.dossier:SetAttribute("Trous", #mz.trous) mz.dossier:SetAttribute("Relies", n) mz.dossier:SetAttribute("Cachettes", #mz.armoires) mz.dossier:SetAttribute("Cloisons", mz.cloisons and #mz.cloisons or 0)\nfor _, l in mz.ailleurs do local p = Instance.new("Part") p.Name = "Point" p.Position = l p.Size = Vector3.one p.CanCollide = false p.Parent = mz.dossier end\nmz.dossier.Parent = nil mz.dossier.Parent = game:GetService("ReplicatedStorage")\nend\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
let ko=0;const dire=(b,t)=>{if(!b)ko=1;console.log(b?"ok":"<<< RATE",id,t)};
const X0=-56,Z0=-88,W=113,D=149;
for(const g of graines){const d=M.RS.FindFirstChild("Maison"+g),pcs=d.desc().filter(p=>p.pr.Size&&p.pr.CFrame);
 const murs=pcs.filter(p=>p.pr.CanCollide!==false&&!/^(Porte|Sol|Porche|Tapis|Marche)$/.test(p.pr.Name)&&!(p.par?.pr.Name==="Porte"));
 const plein=new Uint8Array(W*D);
 for(const p of murs){const c=p.pr.CFrame,q=p.pr.Size,r=c.r;const hy=Math.abs(r[3])*q.X/2+Math.abs(r[4])*q.Y/2+Math.abs(r[5])*q.Z/2;if(c.p.Y+hy<2.6||c.p.Y-hy>5.5)continue;
  const hx=Math.abs(r[0])*q.X/2+Math.abs(r[1])*q.Y/2+Math.abs(r[2])*q.Z/2,hz=Math.abs(r[6])*q.X/2+Math.abs(r[7])*q.Y/2+Math.abs(r[8])*q.Z/2;
  for(let x=Math.max(0,Math.ceil(c.p.X-hx-1.1-X0));x<=Math.min(W-1,c.p.X+hx+1.1-X0);x++)for(let z=Math.max(0,Math.ceil(c.p.Z-hz-1.1-Z0));z<=Math.min(D-1,c.p.Z+hz+1.1-Z0);z++){const l=c.PointToObjectSpace?c.PointToObjectSpace(new M.V(x+X0,Math.min(Math.max(4,c.p.Y-hy),c.p.Y+hy),z+Z0)):null;if(!l||Math.abs(l.X)<q.X/2+1.1&&Math.abs(l.Z)<q.Z/2+1.1||Math.abs(r[4])<.9)plein[z*W+x]=1}}
 const vu=new Uint8Array(W*D),k0=(47-Z0)*W+(0-X0);const f=[k0];vu[k0]=1;while(f.length){const k=f.pop(),x=k%W,z=(k-x)/W;for(const[a,b]of[[1,0],[-1,0],[0,1],[0,-1]]){const X=x+a,Z=z+b,K=Z*W+X;if(X>=0&&Z>=0&&X<W&&Z<D&&!vu[K]&&!plein[K]){vu[K]=1;f.push(K)}}}
 const pres=(x,z,n)=>{for(let a=-n;a<=n;a++)for(let b=-n;b<=n;b++)if(vu[(Math.round(z)+b-Z0)*W+Math.round(x)+a-X0])return true;return false};
 const rate=[];for(const x of[-35,0,35])for(const z of[-66,-28,3,42])if(!pres(x,z,3)&&[[-8,-8],[8,-8],[-8,8],[8,8]].filter(([a,b])=>pres(x+a,z+b,3)).length<3)rate.push([x,z]); // un grand sujet occupe parfois le milieu : alors on contrôle les quatre coins, trois au moins
 dire(!rate.length,`graine ${g} : les douze pièces se rejoignent ${rate.length?JSON.stringify(rate):""}`);
 const haut=pcs.filter(p=>p.pr.CFrame.p.Y-p.pr.Size.Y/2>5&&p.pr.CFrame.p.Y<13);
 const cach=d.ch.filter(p=>p.pr.Name==="Armoire"&&p.pr.CFrame.p.Y>0&&p.pr.CFrame.p.Y<13&&Math.abs(p.pr.CFrame.p.X)<52&&p.pr.CFrame.p.Z<56&&p.pr.CFrame.p.Z>-84),perdues=cach.filter(p=>!pres(p.pr.CFrame.p.X,p.pr.CFrame.p.Z,5));
 dire(!perdues.length,`graine ${g} : ${cach.length} cachettes du rez-de-chaussée atteignables`);
 dire(d.GetAttribute("Trous")===d.GetAttribute("Relies")||d.GetAttribute("Trous")%2===1&&!["backrooms","chateau","manoir"].includes(id),`graine ${g} : ${d.GetAttribute("Trous")} trous de raton, ${d.GetAttribute("Relies")} reliés, ${d.GetAttribute("Cachettes")} cachettes en tout, ${d.GetAttribute("Cloisons")} cloisons`);
 if(id==="backrooms"){const e=pcs.filter(p=>p.pr.CFrame.p.Y>14.3&&p.pr.Name!=="Niveau"&&Math.abs(p.pr.CFrame.p.X)<76&&p.pr.CFrame.p.Z>-112 /* derrière : le plafond du parking */);dire(!e.length,`graine ${g} : plus d'étage ${[...new Set(e.map(p=>p.pr.Name))].join()}`)}
 if(process.env.CARTE){let t="";for(let z=0;z<D;z+=2){for(let x=0;x<W;x++)t+=plein[z*W+x]?"#":vu[z*W+x]?" ":"x";t+="\n"}console.log(t)}}
process.exit(ko);
