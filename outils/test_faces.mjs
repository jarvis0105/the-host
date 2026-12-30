// Dans chaque cachette, on regarde la pièce, jamais un mur : node test_faces.mjs chateau (PLAN=nef). DEHORS.face, Maison.server.luau.
import fs from"fs";import*as M from"./monde.mjs";
M.hooks.maxAttentes=600;M.modeles();M.rayons();const id=process.argv[2]||"backrooms",plan=process.env.PLAN;
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(${process.env.GRAINE||1}) local mz = construireMaison(genererPlan(rng), rng)\nPartie.plans.voulu = ${plan?`"${plan}"`:"nil"} Partie.lieu = "${id}" Partie.decorer("${id}", mz) Partie.alleger(mz.dossier)
local function vue(a, v) local f = CONFIG.rayon() f.RespectCanCollide = true local r = workspace:Raycast(a.Position + Vector3.yAxis * 1.5 + v * 2.4, v * 12, f) return r and (r.Position - a.Position - Vector3.yAxis * 1.5 - v * 2.4).Magnitude or 12, r and r.Instance.Name or "" end
for _, a in mz.armoires do local v = a:GetAttribute("Sortie") or -Vector3.xAxis local w = DEHORS.face and DEHORS.face(a) or v
local d, q = vue(a, v) local d2, q2 = vue(a, w)
print("FACE", a.ProximityPrompt.ObjectText, math.round(a.Position.X), math.round(a.Position.Y), math.round(a.Position.Z), "avant", math.round(d * 10) / 10, q, "après", math.round(d2 * 10) / 10, q2) end\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);let ko=0,n=0;const log=console.log;M.G.t.print=(...a)=>{const t=a.join(" ");if(t.includes("FACE")){n++;const d=+t.match(/après ([\d.]+)/)[1];if(d<4)ko++;if(d<4||process.env.TOUT||+t.match(/avant ([\d.]+)/)[1]<4)log(d<4?"RATE":"ok",t)}};
M.charger("Maison",s,M.scr);log(ko?"ECHEC":"ok",id,plan||"",n,"cachettes,",ko,"face à un mur");process.exit(ko?1:0);
