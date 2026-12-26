// Construit un lieu comme une vraie partie le fait (Partie.regler), sans filet, et relève tout ce que Roblox refuserait. node test_lieux.mjs chateau
import fs from"fs";import*as M from"./monde.mjs";if(process.env.SCULPTURES)await import("./acteurs.mjs");const{bilan,fautes}=await import("./strict.mjs");
M.modeles();const id=process.argv[2];
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(${process.env.GRAINE||4})\nlocal mz = construireMaison(genererPlan(rng), rng)\nPartie.decharge(mz)\nprint("construite")\nPartie.plans.voulu = ${process.env.PLAN?`"${process.env.PLAN}"`:"nil"} Partie.regler({}, mz, rng, "${id}")\nprint("lieu", Partie.lieu)\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
try{M.charger("Maison",s,M.scr)}catch(e){console.log("RATE",id,e.message)}bilan();
