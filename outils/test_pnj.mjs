// Les habitants du hall (S.animer, Salon.luau) : chacun a son invite et dit toutes ses phrases ; l'alarme du break attire le chasseur ; un vote au pied de chaque statue. node test_pnj.mjs
import fs from"fs";import*as M from"./monde.mjs";
let ko=0;const dit=(b,t)=>{console.log(b?"ok":"<<< ECART",t);if(!b)ko=1};
M.modeles();let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
M.G.t.utf8??={len:s=>[...s].length};const envois=[];M.G.t.task.envoi=(...a)=>{envois.push(a)};
s=s.replace("Salon.animer(decor, effetClient, jouerSon)",`local faux = { FireClient = function(_, j, nom, a) task.envoi(j, nom, a) end }
local cobaye = Instance.new("Folder") cobaye.Name = "Zoé" cobaye.DisplayName = "Zoé"
local vraie = racine
Salon.animer(decor, faux, jouerSon)
task.cobaye = cobaye
manche = { intrus = { [cobaye] = "actif" }, proprio = cobaye }`);
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const decor=M.workspace.FindFirstChild("Decor"),j=M.G.t.task.cobaye,tout=decor.desc(),inv=tout.filter(x=>x.c==="ProximityPrompt");
const cfg=fs.readFileSync(M.D+"Config.luau","utf8").split("\tPnj = {")[1].split("\n\t},")[0],noms=[...cfg.matchAll(/^\t\t(\w+) = \{ nom = "([^"]+)"/gm)];
for(const[,id,nom]of noms){const l=inv.filter(x=>x.pr.ObjectText===nom);if(l.length!==1){dit(false,`${id} : ${l.length} invite(s)`);continue}
 const p=l[0],g=p.par.ch.find(x=>x.c==="BillboardGui"),t=g?.ch.find(x=>x.c==="TextLabel"),vues=new Set(),e=t.ecrit.bind(t);t.ecrit=(k,v)=>{if(k==="Text")vues.add(v);return e(k,v)};
 for(let i=0;i<5;i++){M.hooks&&(M.hooks.attentes=0);p.lit("Triggered").tirer(j)}
 dit(vues.size>=2&&![...vues].some(v=>/\{|undefined|nil/.test(v))&&g.pr.Enabled===false,`${id} (${nom}) : ${vues.size} phrases, bulle refermée`)}
{const v=inv.filter(x=>x.pr.ActionText==="Voter pour ce lieu");dit(v.length===3,`${v.length} statues où voter`);v[1].lit("Triggered").tirer(j);dit(["manoir","chateau","backrooms"].includes(j.GetAttribute("Lieu")),"le vote d'une statue : "+j.GetAttribute("Lieu"));for(const n of["BOUTIQUE","INVENTAIRE","TÂCHES","CLASSEMENT","CADEAU DU JOUR","SALON PRIVÉ"])dit(inv.filter(x=>x.pr.ObjectText===n).length===1,"une invite : "+n)}
const br=inv.find(x=>x.pr.ObjectText==="Le break du cerf");dit(!!br,"une invite sur le break");
br.lit("Triggered").tirer(j);const n=envois.filter(x=>x[1]==="leurre").length;br.lit("Triggered").tirer(j);
dit(n===5&&envois.filter(x=>x[1]==="leurre").length===5,`alarme : ${n} appels au chasseur, puis repos`);process.exit(ko);
