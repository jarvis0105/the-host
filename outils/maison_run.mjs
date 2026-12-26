import fs from "fs";import*as M from"./monde.mjs";if(process.env.SCULPTURES)await import("./acteurs.mjs"); // SCULPTURES=1 MEUBLES=1 : le hall avec les vrais chasseurs
const{m}=M.modeles();let s=fs.readFileSync((process.argv[2]||M.D)+"Maison.server.luau","utf8");
s=s.slice(0,s.indexOf("-- Boucle des manches"));s+="\nlocal rng = Random.new(4)\nlocal pz = genererPlan(rng)\nfor i, t in pz.types do local m = centre(i) print('piece ' .. t .. ' ' .. m.X .. ' ' .. m.Z) end\nlocal mz = construireMaison(pz, rng)\nPartie.decharge(mz)\n";
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
try{M.charger("Maison",s,M.scr)}catch(e){console.log("ERREUR",e.message,e.stack.split("\n")[1]);process.exitCode=1}
const f=n=>M.workspace.FindFirstChild(n);
if(f("Maison")){const o=M.exporter(f("Maison"),"maison.json");const c={};for(const p of o)c[p.n]=(c[p.n]||0)+1;console.log("maison",o.length,"lumières",o.filter(x=>x.l).length,JSON.stringify(Object.entries(c).sort((a,b)=>b[1]-a[1]).slice(0,30)))}
const h=f("Decor")?.FindFirstChild("Hub");if(h){const o=M.exporter(h,"hub.json");M.exporter(f("Decor"),"decor.json");console.log("hub",o.length,"lumières",o.filter(x=>x.l).length)}
console.log([...M.avis].join("\n"))
