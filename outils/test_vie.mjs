// Le regard, l'embuscade, les cachettes, le gros lot porté : sur les vrais corps. Écrit ecrans/S_porter.json et S_gros.json.
import{M,g,fs,mk,modeles,dire,assembler,tic,sortie,O,t,fin,RS}from"./banc.mjs";
const V=M.V,CF=M.CF,cam=M.workspace.pr.CurrentCamera;
const joueur2=(nom,x,uid,classe)=>{const j=new M.Inst("Player");j.pr.Name=j.pr.DisplayName=nom;j.pr.UserId=uid;const p=mk("Model",nom,M.workspace),h=mk("Part","HumanoidRootPart",p);h.pr.CFrame=new CF(new V(x,4,0));h.pr.Position=h.pr.CFrame.p;h.pr.Size=new V(2,2,1);h.pr.Anchored=false;h.pr.AssemblyLinearVelocity=new V();
 const c=modeles.FindFirstChild("Corps"+classe).Clone();c.pr.Name="Corps";c.SetAttribute("Role","intrus");c.ecrit("Parent",mk("Folder","Deguisement",p));j.pr.Character=p;j.SetAttribute("Role","intrus");j.SetAttribute("Statut","actif");return{j,p,h,c}};
const a=joueur2("Ana",0,1,"Brain"),b=joueur2("Bob",6,2,"Chaos");M.hooks.joueurs=[g.joueur,a.j,b.j];
const parId=i=>[g.joueur,a.j,b.j].find(j=>j.pr.UserId===i);M.Inst.prototype.GetPlayerByUserId=parId;M.Inst.prototype.GetPlayerFromCharacter=x=>[a.j,b.j].find(j=>j.pr.Character===x);
g.joueur.pr.UserId=9;g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","intrus");g.joueur.SetAttribute("Statut","actif");
const tete=()=>a.c.FindFirstChild("Head").pr.CFrame.p,vue=()=>{cam.pr.CFrame=new CF(tete().add(new V(0,0,8)))};vue();
const cou=()=>a.c.desc().find(x=>x.c==="AnimationConstraint"&&x.pr.Name==="Neck").pr.Transform.r[2],tourne=(n=300)=>{let m=0;for(let i=0;i<n;i++){tic();m+=cou()/n}return Math.abs(m)}; // en moyenne sur dix secondes : au calme, sa tête balaie des deux côtés
const calme=tourne();dire(calme<.2,"seul, il regarde devant lui : "+calme.toFixed(2));
// Le chasseur arrive à douze studs, puis en embuscade, puis s'en va.
const cerf=mk("Model","Cerf",M.workspace),hc=mk("Part","HumanoidRootPart",cerf);cerf.AddTag("CerfBot");const loin=d=>{hc.pr.CFrame=new CF(new V(d*.7,4,-d*.7));hc.pr.Position=hc.pr.CFrame.p};loin(12);
dire(tourne(120)>.4,"il regarde le chasseur : "+cou().toFixed(2));
const ray0=M.Inst.prototype.Raycast;M.Inst.prototype.Raycast=()=>({});tourne(150);dire(tourne()<.2,"un mur entre eux : il ne montre pas d'où ça vient");M.Inst.prototype.Raycast=ray0;tourne(60);
cerf.SetAttribute("Embuscade",true);tourne(150);dire(tourne()<.2,"en embuscade, personne ne le trahit");cerf.SetAttribute("Embuscade",undefined);tourne(60);
a.j.SetAttribute("Cache",true);tourne(150);dire(tourne()<.2,"caché, il ne se trahit pas");a.j.SetAttribute("Cache",undefined);loin(300);tourne(150);
// Les pièces tournent, de près seulement, et leur cœur les suit.
{const mk2=z=>{const o=mk("Part","Butin",M.workspace);o.AddTag("Butin");o.pr.CFrame=new CF(new V(0,3,z));o.pr.Size=new V(.2,1.5,1.5);const c=mk("Part","Coeur",o);c.pr.CFrame=o.pr.CFrame;return o},pres=mk2(-10),loinP=mk2(-200),r0=pres.pr.CFrame.r.join(),l0=loinP.pr.CFrame.r.join();cam.pr.CFrame=new CF(new V(0,5,0));g.joueur.SetAttribute("EnPartie",true);for(let i=0;i<6;i++)tic();
 dire(pres.pr.CFrame.r.join()!==r0&&pres.FindFirstChild("Coeur").pr.CFrame.r.join()===pres.pr.CFrame.r.join(),"une pièce proche tourne");dire(loinP.pr.CFrame.r.join()===l0,"une pièce lointaine attend");dire(Math.abs(pres.pr.CFrame.p.Z+10)<.01,"sans se déplacer")}
{const T=M.G.t.task,delay0=T.delay;
 // Le chasseur frappe à côté : la vue sursaute ; touché ou loin de lui : rien de plus.
 T.delay=(d,f,...a)=>f(...a);const F=()=>cam.pr.FieldOfView;const ch=joueur2("Chasseur",3,5,"Chasseur");ch.c.SetAttribute("Role","proprio");ch.j.SetAttribute("Role","proprio");M.hooks.joueurs=[g.joueur,ch.j];for(let i=0;i<20;i++)tic();
 const frappe=x=>{ch.h.pr.CFrame=new CF(new V(x,4,0));ch.h.pr.Position=ch.h.pr.CFrame.p;const f=F();ch.j.SetAttribute("Geste","coup"+Math.random());tic();return F()-f};dire(frappe(5)>4,"la hache siffle à côté");dire(Math.abs(frappe(40))<.01,"loin de lui, rien");T.delay=delay0;
}
fin();
