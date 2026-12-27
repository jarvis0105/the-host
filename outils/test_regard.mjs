// Les chasseurs joués par l'ordinateur : la tête pivote avant le corps, la Créature change de visage d'un coup, la cage se gonfle, et rien ne bouge en Embuscade. Puis l'ombre à la fenêtre.
process.env.SANS_TICS="1"; // les tics cassent la tête d'un coup, exprès : ici on mesure le pivot seul
const{M,g,mk,modeles,dire,tic,fin}=await import("./banc.mjs");
const V=M.V,CF=M.CF,cam=M.workspace.pr.CurrentCamera;
const j=new M.Inst("Player");j.pr.Name="Ana";j.pr.UserId=5;const pj=mk("Model","Ana",M.workspace),hj=mk("Part","HumanoidRootPart",pj);hj.pr.CFrame=new CF(new V(-9,4,-12));hj.pr.Position=hj.pr.CFrame.p;j.pr.Character=pj;
M.hooks.joueurs=[g.joueur,j];M.Inst.prototype.GetPlayerFromCharacter=c=>[g.joueur,j].find(x=>x.pr.Character===c);M.Inst.prototype.GetPlayerByUserId=i=>[g.joueur,j].find(x=>x.pr.UserId===i);
g.joueur.pr.UserId=9;g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","intrus");g.joueur.SetAttribute("Statut","actif");cam.pr.CFrame=new CF(new V(0,5,14));
for(const qui of["cerf","creature","bouffon"]){
 const bot=mk("Model","CerfBot",M.workspace),h=mk("Part","HumanoidRootPart",bot);bot.AddTag("CerfBot");h.pr.CFrame=new CF(new V(0,4,0));h.pr.Position=h.pr.CFrame.p;h.pr.Anchored=false;h.pr.AssemblyLinearVelocity=new V();
 const c=modeles.FindFirstChild("CorpsChasseur").Clone();c.pr.Name="Corps";c.SetAttribute("Role","proprio");if(qui!=="cerf")c.SetAttribute("Chasseur",qui);const d=c.FindFirstChild("Details");
 const morceau=(n,t)=>{const p=mk("MeshPart","Sculpture",d);p.SetAttribute("Membre",n);p.pr.Size=new V(2,2,1);p.pr.Transparency=t;return p};
 const tete=morceau("Head",0),cri=qui==="creature"?morceau("Cri",1):null,buste=morceau("UpperTorso",0);c.ecrit("Parent",mk("Folder","Deguisement",bot));
 const cou=()=>{const l=c.desc().find(x=>x.c==="AnimationConstraint"&&x.pr.Name==="Neck");return Math.atan2(l.pr.Transform.r[2],l.pr.Transform.r[8])*57.3};
 cam.pr.CFrame=new CF(c.FindFirstChild("Head").pr.CFrame.p.add(new V(0,0,8)));
 let X=[];for(let i=0;i<200;i++){tic();X.push(buste.pr.Size.Z)}const souffle=Math.max(...X)-Math.min(...X);
 dire(souffle>.02&&souffle<.3,`${qui} : la cage bouge de ${souffle.toFixed(3)}`);
 if(cri)dire(cri.pr.Transparency===1&&tete.pr.Transparency===0,"creature : bouche presque fermée tant qu'elle attend");
 let y0=cou(),saut=0;const d0=Math.abs(y0-37);bot.SetAttribute("Vise",5);let n=0,quart=null,change=null;for(;n<120;n++){tic();if(cri&&change===null&&cri.pr.Transparency===0)change=n*.03;const y=cou();saut=Math.max(saut,Math.abs(y-y0));y0=y;if(quart===null&&Math.abs(y-37)<d0*.35)quart=n*.03}
 dire(cou()>22&&cou()<48&&saut<7,`${qui} : la tête pivote vers lui sans à-coup, hors tics (${saut.toFixed(1)}° par image au plus), aux deux tiers en ${quart?.toFixed(2)} s, ${cou().toFixed(0)}° à la fin`);
 if(cri)dire(change!==null&&change<.5&&tete.pr.Transparency===1,`creature : le visage change d'un coup, ${change?.toFixed(2)} s après`);
 {const v=c.desc().filter(x=>x.c==="Sound"&&x.pr.Name==="Voix");dire(qui==="cerf"?v.length===1:!v.length,`${qui} : ${qui==="cerf"?"il hurle une fois en voyant quelqu'un":"pas de voix de cerf"}`);if(qui==="cerf"){j.SetAttribute("Statut","aterre");for(let i=0;i<260;i++)tic();dire(c.desc().filter(x=>x.c==="Sound"&&x.pr.Name==="Voix").length===2,"cerf : il rit quand un raton tombe");j.SetAttribute("Statut","actif")}}
 bot.SetAttribute("Vise",undefined);for(let i=0;i<200;i++)tic();if(cri)dire(cri.pr.Transparency===1&&tete.pr.Transparency===0,"creature : le visage se referme");
 bot.SetAttribute("Embuscade",true);tic();X=[];for(let i=0;i<150;i++){tic();X.push(buste.pr.Size.Z)}dire(Math.max(...X)===Math.min(...X),qui+" : en Embuscade, pas même un souffle");
 bot.Destroy()}
// L'ombre à la fenêtre : une par partie, jamais en « Doux », jamais à travers un mur.
{const mz=mk("Folder","Maison",M.workspace),vitre=mk("Part","Vitre",mz);vitre.pr.Size=new V(6,6,.4);vitre.pr.CFrame=new CF(new V(0,6,-14));vitre.pr.Position=vitre.pr.CFrame.p;
 M.G.t.essai=(()=>{let u;return{poser:x=>{u=x},ui:()=>u}})();const al=M.G.t.math.random;let bas=.9;M.G.t.math.random=(...a)=>a.length?al(...a):bas;
 g.joueur.pr.Character??=mk("Model","Moi2",M.workspace);
 M.charger("apparition",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local mz = workspace.Maison
local v = mz.Vitre
local k = { { vitre = v, haut = v.Position + Vector3.new(0, 0, 0.3), bas = v.Position } }
local cam = { CFrame = CFrame.new(Vector3.new(0, 5.5, 4)) }
UI.secousses = false
workspace:SetAttribute("Doux", UI.apparaitre(k, { nom = "Le cerf" }, cam) == nil)
UI.secousses = true
workspace:SetAttribute("Une", UI.apparaitre(k, { nom = "Le cerf" }, cam) ~= nil)
workspace:SetAttribute("Deux", UI.apparaitre(k, { nom = "Le cerf" }, cam) == nil)
for _, n in { "Le Bouffon", "La Créature" } do mz:SetAttribute("Apparue", nil) UI.apparaitre(k, { nom = n }, cam) end`,M.scr);
 const o=M.workspace.desc().filter(x=>x.pr.Name==="Apparition"),dans=o.every(f=>f.ch.length>=7&&f.ch.every(p=>Math.abs(p.pr.CFrame.p.X)<3.2&&p.pr.CFrame.p.Y>2.9&&p.pr.CFrame.p.Y<9.4&&p.pr.CFrame.p.Z>-14&&p.pr.CanCollide===false));
 dire(M.workspace.GetAttribute("Doux")===true,"apparition : jamais en « Doux »");dire(M.workspace.GetAttribute("Une")===true&&M.workspace.GetAttribute("Deux")===true,"apparition : une seule par partie");dire(o.length===3&&dans,`apparition : ${o.length} ombres, dans la vitre`)}
fin();
