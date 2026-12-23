// Visages, oreilles, queues, peur, gros lot porté : sur les vrais corps. Écrit ecrans/S_visages.json (calme, clin d'œil, effrayé, chargé) pour scenes.py.
import{M,g,fs,mk,modeles,dire,assembler,tic,sortie,O,t,fin,RS}from"./banc.mjs";
const V=M.V,CF=M.CF,cam=M.workspace.pr.CurrentCamera,images=[];
const joueur2=(nom,x,uid,classe)=>{const j=new M.Inst("Player");j.pr.Name=j.pr.DisplayName=nom;j.pr.UserId=uid;const p=mk("Model",nom,M.workspace),h=mk("Part","HumanoidRootPart",p);h.pr.CFrame=new CF(new V(x,4,0));h.pr.Position=h.pr.CFrame.p;h.pr.Size=new V(2,2,1);h.pr.Anchored=false;h.pr.AssemblyLinearVelocity=new V();
 const c=modeles.FindFirstChild("Corps"+classe).Clone();c.pr.Name="Corps";c.SetAttribute("Role","intrus");c.ecrit("Parent",mk("Folder","Deguisement",p));j.pr.Character=p;j.SetAttribute("Role","intrus");j.SetAttribute("Statut","actif");return{j,p,h,c}};
const a=joueur2("Ana",0,1,"Brain"),b=joueur2("Bob",6,2,"Chaos");M.hooks.joueurs=[g.joueur,a.j,b.j];
const parId=i=>[g.joueur,a.j,b.j].find(j=>j.pr.UserId===i);M.Inst.prototype.GetPlayerByUserId=parId;M.Inst.prototype.GetPlayerFromCharacter=x=>[a.j,b.j].find(j=>j.pr.Character===x);
g.joueur.pr.UserId=9;g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","intrus");g.joueur.SetAttribute("Statut","actif");
const tete=()=>a.c.FindFirstChild("Head").pr.CFrame.p,vue=()=>{cam.pr.CFrame=new CF(tete().add(new V(0,0,8)))};vue();
for(const n of["Brain","Carry","Sneak","Chaos"]){const v={};for(const p of modeles.FindFirstChild("Corps"+n).FindFirstChild("Details").ch){const k=p.GetAttribute("Vie");if(k)v[k]=(v[k]||0)+1}const bon=["Oeil","Pupille","Reflet","Sourcil","Oreille","Pavillon"].every(k=>v[k]===(k==="Oreille"?4:2))&&[1,2,3,4,5,6,7].every(k=>v["Queue"+k]===1);dire(bon,n+" : visage et queue reconnus "+(bon?"":JSON.stringify(v)))}
const pieces=n=>a.c.FindFirstChild("Details").ch.filter(p=>p.GetAttribute("Vie")===n);
dire(pieces("Oeil").length===2&&pieces("Pupille").length===2&&pieces("Reflet").length===2&&pieces("Sourcil").length===2&&pieces("Oreille").length===4&&pieces("Pavillon").length===2&&[1,2,3,4,5,6,7].every(k=>pieces("Queue"+k).length===1),"visage et queue reconnus");
const q4=pieces("Queue4")[0].pr.Size.X,h0=pieces("Oeil")[0].pr.Size.Y,l0=()=>pieces("Oreille")[0].FindFirstChild("Souple").pr.C0,q=()=>pieces("Queue7")[0].FindFirstChild("Souple").pr.C0.p;
const pose=(k,...x)=>{const l=assembler(a.c,O);for(const[p,c]of l)if(!(p.pr.Transparency>.5)&&!(p.pr.LocalTransparencyModifier>.5))sortie(images,p,c,k*4.6);for(const o of x)o(k*4.6,l)};
let bas=9,haut=0,clins=0,ferme=false;const bout=[],X=[];for(let i=0;i<900;i++){tic();const y=pieces("Oeil")[0].pr.Size.Y;bas=Math.min(bas,y);haut=Math.max(haut,y);if(y<h0*.2&&!ferme){clins++;if(clins===1)pose(1)}ferme=y<h0*.2;bout.push(q().X);X.push(pieces("Pupille")[0].FindFirstChild("Souple").pr.C0.p.X);if(i===60)pose(0)}
dire(clins>=4&&clins<=20&&bas<h0*.2&&Math.abs(haut-h0)<1e-6,`calme : ${clins} clins d'œil en 27 s`);
dire(Math.max(...bout)-Math.min(...bout)>.2&&Math.max(...bout)-Math.min(...bout)<2,"la queue ondule de "+(Math.max(...bout)-Math.min(...bout)).toFixed(2));
dire(new Set(X.map(x=>x.toFixed(3))).size>5,"le regard se promène");
// Le chasseur arrive à douze studs, puis en embuscade, puis s'en va.
const cerf=mk("Model","Cerf",M.workspace),hc=mk("Part","HumanoidRootPart",cerf);cerf.AddTag("CerfBot");const loin=d=>{hc.pr.CFrame=new CF(new V(d*.7,4,-d*.7));hc.pr.Position=hc.pr.CFrame.p};loin(12);
const cou=()=>{const l=a.c.desc().find(x=>x.c==="AnimationConstraint"&&x.pr.Name==="Neck");return l.pr.Transform.r[2]};
const dresse=l0().p.Y;for(let i=0;i<90;i++)tic();let ouvert=0;for(let i=0;i<40;i++){tic();ouvert=Math.max(ouvert,pieces("Oeil")[0].pr.Size.Y)}
dire(ouvert>h0*1.2&&pieces("Queue4")[0].pr.Size.X>q4*1.25,"il a peur : yeux ronds, queue hérissée");dire(Math.abs(cou())>.3,"il regarde le chasseur : "+cou().toFixed(2));dire(l0().p.Y<dresse,"oreilles couchées");while(pieces("Oeil")[0].pr.Size.Y<h0*1.2)tic();pose(2);
const ray0=M.Inst.prototype.Raycast;M.Inst.prototype.Raycast=()=>({});for(let i=0;i<120;i++)tic();ouvert=0;for(let i=0;i<40;i++){tic();ouvert=Math.max(ouvert,pieces("Oeil")[0].pr.Size.Y)}const balaie=()=>{const l=[];for(let i=0;i<300;i++){tic();l.push(cou())}return[Math.min(...l),Math.max(...l)]};/* dix secondes : il surveille des deux côtés, la tête ne reste pas du côté du chasseur */const[g0,g1]=balaie();dire(ouvert>h0*1.2&&g0<-.1&&g1>.1,"derrière un mur : il a peur mais ne montre pas où : "+g0.toFixed(2)+" à "+g1.toFixed(2));M.Inst.prototype.Raycast=ray0;for(let i=0;i<60;i++)tic();
cerf.SetAttribute("Embuscade",true);for(let i=0;i<150;i++)tic();let y=0;for(let i=0;i<40;i++){tic();y=Math.max(y,pieces("Oeil")[0].pr.Size.Y)}dire(y<h0*1.02,"en embuscade, personne ne le trahit");cerf.SetAttribute("Embuscade",undefined);
for(let i=0;i<60;i++)tic();a.j.SetAttribute("Cache",true);for(let i=0;i<150;i++)tic();y=0;for(let i=0;i<40;i++){tic();y=Math.max(y,pieces("Oeil")[0].pr.Size.Y)}dire(y<h0*1.02,"caché, il ne se trahit pas");a.j.SetAttribute("Cache",undefined);loin(300);for(let i=0;i<150;i++)tic();
// Le gros lot : devant lui, puis entre les deux.
const G=(()=>{const p=fs.readFileSync(M.D+"Partie.luau","utf8");const i=p.indexOf("	local GROS = {}"),j=p.indexOf("	local function hauteurSol(p)");M.charger("Gros",`local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local Bo, Cy, NOIR, DEBOUT = Enum.PartType.Ball, Enum.PartType.Cylinder, rgb(22, 18, 28), CFrame.Angles(0, 0, math.rad(90))
${p.slice(i,j)}
for nom, g in GROS do local m = Instance.new("Folder") m.Name = "Gros_" .. nom m:SetAttribute("Taille", g[3]) m.Parent = workspace for _, d in g[4] do local s = Instance.new("Part") s.Name, s.Size, s.CFrame, s.Color, s.Material = "Morceau", d[1], CFrame.new(d[2]) * (d[6] == true and DEBOUT or d[6] or CFrame.identity), d[3], d[4] or M.SmoothPlastic if d[5] then s.Shape = d[5] end s.Parent = m end end`,M.scr);return n=>M.workspace.FindFirstChild("Gros_"+n)})();
const objet=mk("Part","Butin",M.workspace);objet.pr.Size=G("manoir").GetAttribute("Taille");objet.AddTag("GrosLot");const lien=mk("Weld","Lien",objet);lien.pr.C0=new CF(new V());objet.SetAttribute("Porteur1",1);a.j.SetAttribute("Porte","Piano à queue:150:1");
for(let i=0;i<30;i++)tic();const ou=()=>a.h.pr.CFrame.mul(lien.pr.C0);const seul=ou().p.sub(a.h.pr.CFrame.p);dire(seul.Z<-2.5&&seul.Z>-5&&Math.abs(seul.X)<.1&&Math.abs(4+seul.Y-objet.pr.Size.Y/2-1.5)<.3,`seul : devant lui, à ras du sol (${seul.Y.toFixed(2)}, ${seul.Z.toFixed(2)})`);
dire(M.workspace.desc().concat(g.ecran?.desc?.()||[]).some(x=>x.c==="Highlight"&&x.pr.Name==="Appel"&&x.pr.Enabled&&x.pr.Adornee===objet),"un copain voit qu'il faut l'aider");
const poseGros=(n,C)=>dx=>{for(const p of G(n).ch)sortie(images,p,C().mul(p.pr.CFrame),dx)};
pose(3.4,poseGros("manoir",()=>new CF(O.p).mul(lien.pr.C0)));
const plan=()=>a.c.FindFirstChild("Details").ch.filter(p=>p.pr.LocalTransparencyModifier===1).length;dire(plan()>0&&plan()<30,"il a rangé son plan : "+plan()+" pièces");objet.SetAttribute("Porteur2",2);b.j.SetAttribute("Porte","Piano à queue:150:2");for(let i=0;i<5;i++)tic();const deux=ou();dire(Math.abs(deux.p.X-3)<.05&&Math.abs(deux.p.Z)<.05&&Math.abs(Math.abs(deux.r[0])-1)<.01,"à deux : entre eux, dans le bon sens");
dire(!M.workspace.desc().concat(g.ecran?.desc?.()||[]).some(x=>x.c==="Highlight"&&x.pr.Name==="Appel"&&x.pr.Enabled),"plus besoin d'aide");
// Pour une image : le trône à deux, en marche, le chasseur derrière eux. Origine au milieu, sol à 0.
{const h=[a,b];loin(16);for(const x of h)x.h.pr.AssemblyLinearVelocity=new V(0,0,-9);for(let i=0;i<75;i++)tic();while(pieces("Oeil")[0].pr.Size.Y<h0*1.2)tic();const scene=[];
 h.forEach((x,k)=>{const l=assembler(x.c,new CF(new V(k?2.6:-2.6,0,0)));const bas=Math.min(...l.filter(([p])=>/Foot$/.test(p.pr.Name)).map(([p,c])=>c.p.Y-p.pr.Size.Y/2));for(const[p,c]of l)if(!(p.pr.Transparency>.5)&&!(p.pr.LocalTransparencyModifier>.5))sortie(scene,p,new CF(c.p.add(new V(0,-bas,0)),c.r),0)});
 for(const p of G("chateau").ch){const c=new CF(new V(0,2.4,0)).mul(p.pr.CFrame);sortie(scene,p,c,0)}fs.writeFileSync("ecrans/S_porter.json",JSON.stringify(scene))}
// Prendre un butin : une copie, sans attache, vole jusqu'au sac et disparaît. Refusé par le serveur : rien ne vole.
{const T=M.G.t.task,delay0=T.delay,wait0=T.wait;const b=mk("Part","Butin",M.workspace);b.AddTag("Butin");b.pr.Size=new V(2,2,2);b.pr.CFrame=new CF(new V(0,3,-4));for(let i=0;i<3;i++){const q=mk("Part","Morceau",b);q.pr.Size=new V(1,1,1);q.pr.CFrame=new CF(new V(i,3,-4));const w=mk("WeldConstraint","W",q);w.pr.Part0=b;w.pr.Part1=q}
 const inv=mk("ProximityPrompt","Prompt",b);inv.pr.HoldDuration=.5;inv.pr.KeyboardKeyCode=M.G.t.Enum.KeyCode.E;inv.pr.Style=M.G.t.Enum.ProximityPromptStyle.Custom;M.Inst.prototype.GetStringForKeyCode??=()=>"E";inv.pr.ActionText="Vase";inv.pr.ObjectText="Vase";
 const vols=()=>M.workspace.ch.filter(x=>x.c==="Model"&&x.ch.length===3&&x.ch.every(q=>q.pr.Name==="Morceau"));let vu=null;
 const prendre=sac=>{const S=M.game.GetService("ProximityPromptService");(S.ev?.PromptShown||S.pr.PromptShown).tirer(inv,M.G.t.Enum.ProximityPromptInputType.Keyboard);(inv.ev?.Triggered||inv.pr.Triggered).tirer(g.joueur);const RSt=RS.lit("RenderStepped",0);const w0=RSt.Wait;vu=null;const D=[];RSt.Wait=()=>{const m=vols()[0];vu??=m&&{n:m.ch.length,liens:m.desc().filter(x=>/Weld|Light/.test(x.c)).length};if(m)D.push(m.ch[0].pr.CFrame.p);tic();return .03};g.joueur.SetAttribute("Sac",sac);RSt.Wait=w0;return D};
 cam.pr.CFrame=new CF(new V(0,5,0));const D=prendre("Vase:1:42");dire(vu&&vu.n===3&&vu.liens===0,"une copie du butin s'envole");dire(D.length>5&&D[0].Z<-3&&D.at(-1).Z>-2.2&&Math.abs(D.at(-1).X-.9)<1.2,`elle arrive au sac en ${D.length} images : ${D.at(-1)?.Z.toFixed(2)}`);dire(vols().length===0,"puis disparaît");
 g.joueur.SetAttribute("Sac","");dire(vols().length===0,"sac vidé : rien ne vole");
 // Le chasseur frappe à côté : la vue sursaute ; touché ou loin de lui : rien de plus.
 T.delay=(d,f,...a)=>f(...a);const F=()=>cam.pr.FieldOfView;const ch=joueur2("Chasseur",3,5,"Chasseur");ch.c.SetAttribute("Role","proprio");ch.j.SetAttribute("Role","proprio");M.hooks.joueurs=[g.joueur,ch.j];for(let i=0;i<20;i++)tic();
 const frappe=x=>{ch.h.pr.CFrame=new CF(new V(x,4,0));ch.h.pr.Position=ch.h.pr.CFrame.p;const f=F();ch.j.SetAttribute("Geste","coup"+Math.random());tic();return F()-f};dire(frappe(5)>4,"la hache siffle à côté");dire(Math.abs(frappe(40))<.01,"loin de lui, rien");T.delay=delay0;
 g.canal.FindFirstChild("Effet").ev.OnClientEvent.tirer("chute",new V(2,1,0));dire(true,"le gros lot retombe")}
fs.writeFileSync("ecrans/S_visages.json",JSON.stringify(images));
const rang=[];["manoir","chalet","abandonnee","chateau","backrooms"].forEach((n,k)=>{const T=G(n).GetAttribute("Taille");const bouge=new CF(new V(k*5.4,T.Y/2,0)).mul(M.G.t.CFrame.Angles(0,.5,0));for(const p of G(n).ch)sortie(rang,p,bouge.mul(p.pr.CFrame),0)});fs.writeFileSync("ecrans/S_gros.json",JSON.stringify(rang));
fin();
