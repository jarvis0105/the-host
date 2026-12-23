// une maison par lieu, exportée pour Blender
import fs from"fs";import*as M from"./monde.mjs";
M.modeles();const id=process.argv[2];
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(4)\nlocal mz = construireMaison(genererPlan(rng), rng)\nPartie.decharge(mz)\nlocal n0 = #mz.lampes\nDEHORS.lieu("${id}", { maison = mz, terrain = workspace.Terrain, bloc = bloc, lattes = lattes, mur = BARDAGE, boiserie = BOISERIE, oublier = function() end })\nprint("lampes", n0, #mz.lampes)\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const o=M.exporter(M.workspace.FindFirstChild("Maison"),"lieu_"+id+".json");console.log(id,o.length,o.filter(x=>x.l).length);
