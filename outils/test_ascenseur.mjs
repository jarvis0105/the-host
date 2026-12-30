// L'ascenseur des Backrooms : cinq joueurs y tiennent, on en sort, le plus grand chasseur aussi ; fermé avant l'heure, ouvert ensuite ; la descente se joue chez le joueur et rend tout.
import fs from"fs";import*as M from"./monde.mjs";
M.hooks.maxAttentes=600;M.modeles();const plan=process.env.PLAN||"dedale";let ko=0;const dit=(b,...t)=>{if(!b)ko=1;console.log(b?"ok":"<<< RATE",plan,...t)};
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(3) local mz = construireMaison(genererPlan(rng), rng)
Partie.plans.voulu = "${plan}" Partie.lieu = "backrooms" Partie.decorer("backrooms", mz) Partie.alleger(mz.dossier)
BANC.partir = function() DEHORS.ascenseur.partir(mz, 5.6) end BANC.maison = mz.dossier BANC.lampes = #mz.lampes`;
const BANC=M.G.t.BANC={g(k){return this[k]},Get(k){return this[k]}};
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const d=BANC.t?.maison||BANC.maison,cab=d.FindFirstChild("Ascenseur");dit(cab,"la cabine existe");
const pcs=()=>d.desc().filter(p=>p.pr.Size&&p.pr.CFrame&&p.pr.CanCollide!==false);
const touche=(x,y,z,r,h)=>pcs().filter(p=>{const c=p.pr.CFrame,q=p.pr.Size,m=c.r,e=i=>Math.abs(m[i])*q.X/2+Math.abs(m[i+1])*q.Y/2+Math.abs(m[i+2])*q.Z/2;return Math.abs(c.p.X-x)<e(0)+r&&Math.abs(c.p.Z-z)<e(6)+r&&c.p.Y-e(3)<y+h&&c.p.Y+e(3)>y});
for(let k=1;k<=5;k++){const t=touche((k-3)*4,1.1,83,1.3,6);dit(!t.length,"place",k,"libre",t.map(p=>p.pr.Name).join())}
const passe=(r,h)=>{const l=[];for(let z=83;z>61.5;z-=.5)l.push(...touche(0,1.3,z,r,h));return[...new Set(l.map(p=>p.pr.Name))]};
dit(passe(1,5).join()==="Battant","fermé : seules les portes arrêtent",passe(1,5).join());
const sol=touche(0,.4,83,.5,.4).length&&touche(0,.4,70,.5,.4).length;dit(sol,"un sol dans la cabine et devant");
// le joueur : la descente, avec une horloge à nous
M.G.t.warn=(...a)=>console.log("warn",...a);let t=100;M.Inst.prototype.GetServerTimeNow=()=>t;const h=fs.readFileSync("../Hud.client.luau","utf8"),bloc=h.slice(h.indexOf("-- La descente en ascenseur"));
cab.SetAttribute("Depart",100);const bat=cab.desc().filter(p=>p.pr.Name==="Battant"),x0=bat.map(p=>p.pr.CFrame.p.X),pal=cab.desc().filter(p=>p.pr.Name==="Palier"),lue=cab.desc().filter(p=>p.pr.Name==="Lueur"),l0=lue.map(l=>l.pr.Brightness),et=cab.desc().find(p=>p.pr.Name==="Etage");
const vus=new Set,haut=new Set;let fermeTot=true,noir=false,tours=0;
const pas=()=>{t+=1/30;vus.add(et.pr.Text);haut.add(pal[0]?.pr.CFrame.p.Y.toFixed(1));if(t<105.55&&bat.some((p,i)=>Math.abs(p.pr.CFrame.p.X-x0[i])>.01))fermeTot=false;if(lue[0].pr.Brightness<.2)noir=true;return 1/30};
const src=`local joueur = { GetAttribute = function() return true end } local camera = { CFrame = CFrame.new() }
local UI = { secousses = true } local CONFIG = { Effets = { ascenseur = 5 } } local RunService = { RenderStepped = { Wait = function() return BANC.pas() end } }
${bloc}`;
BANC.pas=pas;
M.G.t.task.wait=()=>{if(++tours>30)throw Error("FIN");return 0};
try{M.charger("Descente",src,M.scr)}catch(e){if(!/FIN/.test(e))throw e}M.G.t.warn=console.log;await new Promise(r=>setTimeout(r,30));
dit(fermeTot,"portes closes pendant la descente");dit(["9","5","1"].every(x=>vus.has(x))&&[...vus].at(-1)==="0"&&et.pr.Text==="0","les étages défilent, jusqu'à 0",[...vus].slice(0,12).join(" "));
dit(haut.size>30,"les paliers montent");dit(noir&&lue.every((l,i)=>l.pr.Brightness===l0[i]),"une lampe lâche, puis tout revient");
dit(bat.every((p,i)=>Math.abs(Math.abs(p.pr.CFrame.p.X-x0[i])-4.9)<.02),"les battants ont glissé dans le mur");
bat.forEach((p,i)=>p.ecrit("Position",new M.V(x0[i],p.pr.CFrame.p.Y,p.pr.CFrame.p.Z))); // côté serveur, rien n'a bougé
M.G.t.task.wait=()=>0;BANC.partir();const r=passe(3.4,8.6);dit(!r.length,"ouvert : le chasseur passe",r.join());dit(cab.GetAttribute("Ouvert")===true&&!cab.FindFirstChild("Palier"),"cage retirée");
process.exit(ko);
