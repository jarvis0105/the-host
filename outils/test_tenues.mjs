// Démarches achetées, emotes et effets sur les vraies articulations : pieds au sol, arrêt net, et poses pour Blender (allures.json).
import{M,g,fs,C,mk,pe,hr,modeles,ens,dire,RS,assembler,tic,pieds,sortie,O,vit,t,fin}from"./banc.mjs";
const liste=[];let k=0;

let sol;
for(const[id,phases]of[[undefined,[0]],["allure_pointe",[.1,.3]],["allure_lourd",[.1,.3]],["allure_pantin",[.1,.3]],["allure_boite",[.1,.3]]]){const c=ens(id);vit(0);for(let i=0;i<20;i++)tic();const r=pieds(assembler(c,O));sol??=r;vit(11);const h=[];const total=60;for(let i=0;i<total;i++){tic();const l=assembler(c,O);h.push(pieds(l));if(i===30||i===38){if(id)for(const[x,q]of l)sortie(liste,x,q,k*4.4);if(id)k++}}
 dire(Math.min(...h)>sol-.35&&Math.max(...h)<sol+.55,`${id||"offerte"} : pieds entre ${(Math.min(...h)-sol).toFixed(2)} et ${(Math.max(...h)-sol).toFixed(2)}, arrêt ${(r-sol).toFixed(2)}`)}
const c=ens(undefined);vit(0);for(let i=0;i<20;i++)tic();
const monde=n=>M.workspace.ch.filter(x=>x.pr.Name===n&&x.c==="Folder");
for(const e of["triste","tremousse"]){g.joueur.SetAttribute("Emote",e);g.joueur.SetAttribute("EmoteDepart",t);for(let i=0;i<22;i++)tic();const l=assembler(c,O);const h=pieds(l)-sol;dire(Math.abs(h)<.4,e+" : pieds "+h.toFixed(2));for(const[x,q]of l)sortie(liste,x,q,k*4.4);
 const lar=monde("Pleurs");if(e==="triste"){dire(lar.length===1,"les larmes coulent");const T=l.find(([x])=>x.pr.Name==="Head");const ref=c.FindFirstChild("Head").pr.CFrame;for(const p of lar[0].ch)sortie(liste,p,T[1].mul(ref.Inverse()).mul(p.pr.CFrame),k*4.4)}k++;
 vit(11);tic();tic();for(let i=0;i<12;i++)tic();dire(monde("Pleurs").length===0,"au premier pas, "+e+" s'arrête");vit(0);for(let i=0;i<20;i++)tic()}
for(const e of["miettes","statique","vertige"]){g.joueur.SetAttribute("EffetAnime",e);for(let i=0;i<14;i++)tic();const f=monde("Effet");dire(f.length===1&&f[0].ch.length>9,"effet "+e);const l=assembler(c,O);for(const[x,q]of l)sortie(liste,x,q,k*4.4);const B=l.find(([x])=>x.pr.Name==="UpperTorso")[1],ref=c.FindFirstChild("UpperTorso").pr.CFrame;const d=B.p.sub(ref.p);for(const p of f[0].ch)if(!(p.pr.Transparency>.5))sortie(liste,p,new M.CF(p.pr.CFrame.p.add(d),p.pr.CFrame.r),k*4.4);k++}
g.joueur.SetAttribute("EffetAnime",undefined);tic();dire(monde("Effet").length===0,"en partie, plus aucun effet");
fs.writeFileSync("ecrans/S_allures.json",JSON.stringify(liste));
// Emotes ajoutées : { instants regardés, hauteur des pieds admise }. Celles qui quittent le sol y reviennent.
const mimes=[];let col=0;
for(const[e,instants,bas,haut]of[["encourager",[.3,1.1],-.3,.7],["groove",[.3,.8],-.3,.4],["shuffle",[.25,.5],-.3,.5],["robot",[.4,1.6],-.3,.3],["reverence",[.4,1.6],-.35,.5],["tornade",[.7,2.5],-.3,.4],["salto",[.7,.95,2],-.4,5.5],["guitare",[1,2.2],-.3,.3],["levitation",[.4,2.4],-.3,3],["billets",[.3,.9],-.3,.4],["lune",[.6,1.4],-.4,.6],["plongeon",[.5,1.4],-.4,8],["dodo",[2,4.6],-.3,.6],["chef",[.4,1.8],-.3,.5]]){
 g.joueur.SetAttribute("Emote",e);g.joueur.SetAttribute("EmoteDepart",t);const t0=t,H=[];let i=0;
 while(t-t0<5.4){tic();const l=assembler(c,O);H.push(pieds(l)-sol);if(i<instants.length&&t-t0>=instants[i]){i++;for(const[x,q]of l)sortie(mimes,x,q,col*5);
  const B=l.find(([x])=>x.pr.Name==="UpperTorso")[1],ref=c.FindFirstChild("UpperTorso").pr.CFrame;for(const f of monde("Effet"))for(const p of f.ch)if(!(p.pr.Transparency>.5))sortie(mimes,p,e==="guitare"?B.mul(ref.Inverse()).mul(p.pr.CFrame):new M.CF(p.pr.CFrame.p.add(B.p.sub(ref.p)),p.pr.CFrame.r),col*5);col++}}
 dire(Math.min(...H)>bas&&Math.max(...H)<haut&&H.every(Number.isFinite),`${e} : pieds entre ${Math.min(...H).toFixed(2)} et ${Math.max(...H).toFixed(2)}`);
 vit(11);for(let k=0;k<14;k++)tic();dire(monde("Effet").length===0,"au premier pas, "+e+" s'arrête");vit(0);for(let k=0;k<20;k++)tic()}
fs.writeFileSync("ecrans/S_mimes.json",JSON.stringify(mimes));
// Traînées et compagnons : on court en ligne droite, puis on s'arrête.
const files=[];let ligne=0;const courir=(n,v)=>{vit(v);for(let i=0;i<n;i++){const q=hr.pr.CFrame;hr.pr.CFrame=new M.CF(q.p.add(new M.V(0,0,-v*.03)),q.r);for(const d of c.desc())if(d.pr.CFrame)d.pr.CFrame=new M.CF(d.pr.CFrame.p.add(new M.V(0,0,-v*.03)),d.pr.CFrame.r);tic()}};
for(const a of["poussiere","slime","argent","etoile","arc","feu","confetti","comete","eclair","coeur","aurore","bulle","neige","butin","pattes","ordures","police","fantomes","musique","champignons","feuilles","givre","anneaux"]){const z0=hr.pr.CFrame.p.Z;g.joueur.SetAttribute("Trainee",a);courir(50,20);const f=monde("Effet");const vus=f.length===1?f[0].ch.filter(p=>p.pr.Transparency<1):[];
 dire(vus.length>5&&vus.every(p=>p.pr.CFrame.p.Z>hr.pr.CFrame.p.Z-3&&Math.abs(p.pr.CFrame.p.X)<5&&Number.isFinite(p.pr.Size.X)&&p.pr.Size.X>=0),`traînée ${a} : ${vus.length} pièces derrière lui`);
 const z=hr.pr.CFrame.p.Z,P0=c.FindFirstChild("LeftFoot").pr,D=new M.V(ligne*7,sol-P0.CFrame.p.Y+P0.Size.Y/2-.15,-z),E=new M.V(ligne*7,0,-z);for(const p of vus)sortie(files,p,new M.CF(p.pr.CFrame.p.add(D),p.pr.CFrame.r),0);for(const[x,q]of assembler(c,new M.CF(new M.V(0,4,z))))sortie(files,x,new M.CF(q.p.add(E),q.r),0);ligne++;
 vit(0);for(let i=0;i<90;i++)tic();dire(f[0].ch.every(p=>p.pr.Transparency===1),"à l'arrêt, "+a+" s'éteint")}
g.joueur.SetAttribute("Trainee",undefined);tic();dire(monde("Effet").length===0,"en partie, plus aucune traînée");
M.workspace.pr.CurrentCamera.pr.CFrame=new M.CF(hr.pr.CFrame.p);const betes=()=>M.workspace.ch.filter(x=>x.pr.Name==="Compagnon");
for(const a of["rat","raton","herisson","tortue","canard","renardeau","chat","crapaud","aspirateur","chouette","souris","poubelle","fantome","faon"]){g.joueur.SetAttribute("Compagnon","compagnon_"+a);for(let i=0;i<30;i++)tic();const b=betes();M.workspace.pr.CurrentCamera.pr.CFrame=new M.CF(hr.pr.CFrame.p);dire(b.length===1,"compagnon "+a);
 const libres=b[0].ch.filter(p=>p.pr.Anchored===false).length;courir(40,20);M.workspace.pr.CurrentCamera.pr.CFrame=new M.CF(hr.pr.CFrame.p);const maitres=b[0].ch.filter(p=>p.pr.Anchored!==false);const ec=Math.max(...maitres.map(p=>Math.hypot(p.pr.CFrame.p.X-hr.pr.CFrame.p.X,p.pr.CFrame.p.Z-hr.pr.CFrame.p.Z)));
 dire(maitres.length<=7&&ec<10,`${a} : ${maitres.length} pièces à déplacer, ${libres} soudées, à ${ec.toFixed(1)} studs en pleine course`);
 g.joueur.SetAttribute("Allure","discret");tic();dire(betes().length===0,"à pas de loup, "+a+" disparaît");g.joueur.SetAttribute("Allure",undefined);vit(0);for(let i=0;i<10;i++)tic();dire(betes().length===1,a+" revient")}
g.joueur.SetAttribute("Compagnon",undefined);tic();dire(betes().length===0,"plus de compagnon");
fs.writeFileSync("ecrans/S_trainees.json",JSON.stringify(files));
fin();
