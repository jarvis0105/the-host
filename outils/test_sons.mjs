// Les voix d'un lieu (S.sonner, Salon.luau) : chaque réglage de Voix trouve son meuble, le courant coupé fait taire les moteurs, la dernière minute sonne une fois. node test_sons.mjs [lieu]
import fs from"fs";import*as M from"./monde.mjs";
const id=process.argv[2]||"backrooms";M.modeles();let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(4)\nlocal mz = construireMaison(genererPlan(rng), rng)\nPartie.decharge(mz)\nPartie.lieu = "${id}"\nPartie.decorer("${id}", mz)`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
let ko=0;const dit=(ok,t)=>{console.log(ok?"ok":"<<< ECART",id,":",t);if(!ok)ko=1};
const m=M.workspace.FindFirstChild("Maison"),sons=n=>m.desc().filter(x=>x.c==="Sound"&&x.pr.Name===n),V=sons("Voix");
const bloc=fs.readFileSync(M.D+"Config.luau","utf8").split("\tVoix = {")[1].split(`\t\t${id} = {`)[1].split("\n\t\t},")[0],noms=[...bloc.matchAll(/(\w+) = \{ \d+/g)].map(x=>x[1]).filter(n=>n!=="glas"&&n!=="lampes");
const base=x=>x.par.par.pr.Name.replace("_"+id,"");for(const n of noms)if(!V.some(x=>base(x)===n))dit(false,"aucun meuble pour la voix "+n);
dit(V.length>=8&&V.length<=26,V.length+" voix");dit(m.desc().filter(x=>x.c==="Sound").length===V.length,"plus aucune ancienne voix");
const elec=["9112889082","9112889325","9112823813"],E=V.filter(x=>elec.some(e=>x.pr.SoundId.endsWith(e))),A=V.filter(x=>!E.includes(x));
m.SetAttribute("Noir",true);dit(E.every(x=>x.pr.Playing===false)&&A.every(x=>x.pr.Playing!==false),`courant coupé : ${E.length} moteurs muets, le reste continue`);
m.SetAttribute("Noir",false);dit(E.every(x=>x.pr.Playing===true),"courant revenu");
const tab=M.RS.FindFirstChild("PartieEnCours"),v0=E.map(x=>x.pr.PlaybackSpeed);tab.SetAttribute("Reste",61);const avant=sons("Glas").length;tab.SetAttribute("Reste",60);const n=sons("Glas").length;tab.SetAttribute("Reste",59);tab.SetAttribute("Reste",60);
dit(avant===0&&(bloc.includes("glas = ")?n>=1&&n<=2&&sons("Glas").length===n:n===0&&E.every((x,i)=>Math.abs(x.pr.PlaybackSpeed-v0[i]*.72)<1e-6)),`dernière minute : ${n} cloche(s), une seule fois`);process.exit(ko);
