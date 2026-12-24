// Le décor sculpté du manoir (S.meubler, Salon.luau), importé comme le ferait Roblox puis posé dans une vraie maison : tout est là, au sol, dans la pièce ; et sans le lot, les cubes restent. node test_meubles.mjs
import{execFileSync as lance}from"child_process";import fs from"fs";
if(!process.env.FILS){let ko=0;for(const[m,l]of[["1","manoir"],["","manoir"],["1","chateau"]])try{process.stdout.write(lance("node",["test_meubles.mjs"],{env:{...process.env,FILS:"1",MEUBLES:m,LIEU:l}}))}catch(e){ko=1;process.stdout.write(String(e.stdout)+String(e.stderr).slice(0,600))}process.exit(ko)}
const M=await import("./monde.mjs"),id=process.env.LIEU,avec=!!process.env.MEUBLES&&id==="manoir";let ko=0;const dit=(b,t)=>{console.log(b?"ok":"<<< ECART",id,process.env.MEUBLES?"lot en ligne":"sans le lot",":",t);if(!b)ko=1};
M.modeles();let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(4)\nlocal mz = construireMaison(genererPlan(rng), rng)\nPartie.decharge(mz)\nPartie.lieu = "${id}" Partie.decorer("${id}", mz) Partie.alleger(mz.dossier)`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const d=M.workspace.FindFirstChild("Maison"),T=d.desc().filter(x=>x.pr.Maille),n={},mur=p=>Math.abs(p.X)<43&&Math.abs(p.Z)<57;for(const x of T){const k=x.pr.Maille.split("/")[1];n[k]=(n[k]||0)+1}
if(!avec){dit(!T.length&&d.FindFirstChild(id==="manoir"?"Commode":"Commode_chateau"),"meubles en cubes");process.exit(ko)}
const lot=JSON.parse(fs.readFileSync(M.D+"modeles/meubles/meubles.json")).pieces,noms=lot.map(p=>p.n).filter(n=>!n.startsWith("Rep"));
dit(noms.every(k=>n[k]>0),"tout le lot sert : "+noms.map(k=>k+" "+(n[k]||0)).join(", "));
const tri=T.reduce((t,x)=>t+lot.find(p=>p.n===x.pr.Maille.split("/")[1]).tri,0);dit(tri<320000,tri+" triangles");
const mal=T.filter(x=>{const k=x.pr.Maille.split("/")[1],p=x.pr.CFrame.p,s=x.pr.Size;if(k==="porte")return false;if(!mur(p))return true;const bas=p.Y-s.Y/2;return!["enduit","linteau","fenetre","rideau","sol","poutre","tapis","foyer"].includes(k)&&![1,15,14.1].some(y=>Math.abs(bas-y)<.35)});
dit(!mal.length,"au sol et dans la maison "+mal.slice(0,4).map(x=>x.pr.Maille+" "+[x.pr.CFrame.p.X,x.pr.CFrame.p.Y,x.pr.CFrame.p.Z].map(v=>v.toFixed(1))));
dit(T.every(x=>x.pr.CanCollide===false),"aucune collision nouvelle");
const P=d.desc().filter(x=>x.pr.Name==="Porte"&&x.ch.some(c=>c.pr.Maille));dit(P.length>15&&P.every(p=>p.pr.CanCollide!==false&&p.pr.Transparency===1&&p.ch.some(c=>c.c==="ProximityPrompt")&&p.ch.find(c=>c.pr.Maille).pr.Anchored===false),P.length+" portes solides, leur maillage suit le battant");
const L=d.desc().filter(x=>x.par?.pr.Name?.startsWith("LampePied")&&x.pr.Name==="Ampoule");dit(L.length>0&&L.every(a=>a.ch.some(c=>/Light$/.test(c.c))),L.length+" lampes éclairent encore");process.exit(ko);
