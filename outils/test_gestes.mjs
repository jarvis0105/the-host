// Joue les gestes du cerf (Client.client.luau) sur les vraies articulations de la place, vérifie les pieds, et écrit les poses pour Blender.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import{lire}from"./arbre.mjs";import fs from"fs";
const a=lire(M.D+"PasChezMoi.rbxl"),enf=i=>a.enfants.get(i)||[];
const C=(p,r)=>new M.CF(new M.V(...p),r);
function corps(nom){let id;for(const[i,n]of a.nom)if(n===nom&&a.classe.get(i)==="Model")id=i;const m=new Map();
 const f=(i,par)=>{const c=a.classe.get(i),p=a.prop[i]||{},x=new M.Inst(c);m.set(i,x);x.pr.Name=a.nom.get(i);if(p.pos)x.pr.CFrame=C(p.pos,p.rot);if(p.size)x.pr.Size=new M.V(...p.size);if(p.col)x.pr.Color=new M.Col(...p.col.map(v=>v/255));x.pr.Transparency=p.tr??0;x.forme=p.forme;if(par)x.ecrit("Parent",par);for(const k of enf(i))f(k,x);return x};
 const r=f(id);for(const[i,x]of m){const p=a.prop[i]||{};for(const k of["Attachment0","Attachment1","Part0","Part1"])if(p[k]!==undefined&&m.has(p[k]))x.pr[k]=m.get(p[k]);if(x.c==="AnimationConstraint")x.pr.Transform=new M.CF()}return r}
const clone0=M.Inst.prototype.Clone;let prof=0;M.Inst.prototype.Clone=function(){prof++;const x=clone0.call(this);prof--;if(!prof){const A=[this,...this.desc()],B=[x,...x.desc()];B.forEach((b,i)=>{b.forme=A[i].forme;for(const k of["Attachment0","Attachment1","Part0","Part1"]){const j=A.indexOf(b.pr[k]);if(j>=0)b.pr[k]=B[j]}})}return x};
M.Inst.prototype.LoadAnimation=()=>{const x=new M.Inst("AnimationTrack");x.pr.IsPlaying=true;x.AdjustSpeed=()=>{};return x};
M.CF.prototype.ToOrientation=()=>[0,0,0];M.workspace.pr.CurrentCamera.pr.FieldOfView=70;let image;M.Inst.prototype.BindToRenderStep=(n,p,f)=>{if(n==="PasChezMoi")image=f};
M.Inst.prototype.IsDescendantOf=function(x){for(let p=this;p;p=p.par)if(p===x)return true;return false};M.Inst.prototype.HasTag??=()=>false;
M.CF.prototype.Lerp=function(o,k){if(k>=1)return o;if(k<=0)return this;const m=this.r.map((v,i)=>v+(o.r[i]-v)*k),c=j=>new M.V(m[j],m[j+3],m[j+6]);const X=c(0).Unit,z=X.Cross(c(1)).Unit,Y=z.Cross(X);return new M.CF(this.p.add(o.p.sub(this.p).mul(k)),[X.X,Y.X,z.X,X.Y,Y.Y,z.Y,X.Z,Y.Z,z.Z])};
let t=1000;M.G.t.os.clock=()=>t;M.Inst.prototype.GetServerTimeNow=()=>t;
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
for(const x of M.RS.ch.filter(x=>x.pr.Name==="PortraitsPasChezMoi"))x.ecrit("Parent",undefined);
mk("Part","P",mk("Model","Marteau",M.RS));const mn=mk("Folder","mains",mk("Folder","PortraitsPasChezMoi",M.RS));for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mk("MeshPart",c+n,mn);
if(process.env.VUE){const h=corps("Hache");h.pv=new M.CF(new M.V(0,-200,0));h.ecrit("Parent",mn.par)}
const pe=mk("Model","Moi",M.workspace),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new M.CF(new M.V(0,4,0));hr.pr.AssemblyLinearVelocity=new M.V();g.joueur.ecrit("Character",pe);
// le corps tel que le serveur le prépare au démarrage : cou, ramure, matières
const modeles=mk("Folder","ModelesTest",M.workspace);for(const n of["CorpsChasseur","CorpsCarry"]){const x=corps(n);x.pr.Name=n;for(const d of x.desc())d.pr.Material??=M.G.t.Enum.Material.SmoothPlastic;x.ecrit("Parent",modeles)}
const pelage=()=>{const h=fs.readFileSync(M.D+"Hub.luau","utf8");return h.slice(h.indexOf("local function pelage("),h.indexOf("-- L'étage, pièce par pièce"))};
{const src=fs.readFileSync(M.D+"Maison.server.luau","utf8"),cut=(d,f)=>{const i=src.indexOf(d);return src.slice(i,src.indexOf(f,i))};
 M.charger("retouche",`local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local BLANC, MODELES = Color3.new(1, 1, 1), workspace.ModelesTest
`+cut("local function creerPart","\nend")+"\nend\n"+cut("local function accrocher(","\nlocal TETE")+"\nlocal DEHORS, Catalogue = {}, require(game:GetService(\"ReplicatedStorage\"):WaitForChild(\"Catalogue\"))\n"+pelage()+"DEHORS.pelage = pelage\n"+cut("local function retoucher","\n-- Un corps sur mesure")+(process.env.SCULPTURES?`
Catalogue.charger(require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).Modeles3D, 1)
Catalogue.deguiser(MODELES.CorpsChasseur, "${process.env.QUI||"cerf"}", accrocher)`:""))} // SCULPTURES=1 QUI=bouffon : les mêmes gestes sur la sculpture
const pret=n=>{const x=modeles.FindFirstChild(n).Clone();return x};
const cerf=pret("CorpsChasseur");cerf.pr.Name="Corps";cerf.SetAttribute("Role","proprio");cerf.ecrit("Parent",mk("Folder","Deguisement",pe));
M.hooks.joueurs=[g.joueur];g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","proprio");
M.charger("Client.client.luau");const RS=M.game.GetService("RunService");
const FORME=["Ball","Block","Cylinder"],sortie=(l,x,base)=>{const p=x.pr.CFrame,q=base?base.mul(p):p;l.push({n:x.pr.Name,g:x.pr.Maille,s:[x.pr.Size.X,x.pr.Size.Y,x.pr.Size.Z],p:[q.p.X,q.p.Y,q.p.Z],r:q.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name!=="Block"&&x.pr.Shape?.Name||FORME[x.forme]||"Block",m:x.pr.Name==="Eyes"?"Neon":"",tr:x.pr.Transparency||0,w:x.c==="WedgePart"?1:0})};
// Assemblage indépendant de celui du jeu : chaque membre depuis son parent.
function assembler(m,ou){const L=new Map(),W=new Map(),fait=new Map();for(const d of m.desc()){if(d.c==="AnimationConstraint")L.set(d.pr.Attachment1.par,d);if(d.c==="Weld"&&(d.pr.Name==="Charniere"||d.pr.Name==="Pivot"))W.set(d.pr.Part1,[d.pr.Part0,d.pr.C0.mul(d.pr.C1.Inverse())]);if(d.c==="WeldConstraint"&&d.pr.Part0&&d.pr.Part1)W.set(d.pr.Part1,[d.pr.Part0,d.pr.Part0.pr.CFrame.Inverse().mul(d.pr.Part1.pr.CFrame)])}
 const pl=x=>{if(fait.has(x))return fait.get(x);const l=L.get(x),w=W.get(x);const r=l?pl(l.pr.Attachment0.par).mul(l.pr.Attachment0.pr.CFrame).mul(l.pr.Transform).mul(l.pr.Attachment1.pr.CFrame.Inverse()):w?pl(w[0]).mul(w[1]):ou;fait.set(x,r);return r};
 return m.desc().filter(x=>/Part$/.test(x.c)&&x.pr.Size).map(x=>[x,pl(x)])}
const pas=()=>{RS.pr.Heartbeat?.tirer(.03);RS.ev?.Heartbeat?.tirer(.03);for(const d of cerf.desc())if(d.c==="AnimationConstraint")d.pr.Transform=new M.CF();(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(.03)};
g.joueur.SetAttribute("Pose",undefined);pas();{const l=[];for(const[r,x0]of[[180,0],[215,8],[90,16]])for(const[x,c]of assembler(cerf,new M.CF(new M.V(x0,60,0)).mul(M.G.t.CFrame.Angles(0,(r-180)*Math.PI/180,0)))){const q=x.pr.CFrame;x.pr.CFrame=c;sortie(l,x);x.pr.CFrame=q}fs.writeFileSync("ramure.json",JSON.stringify(l));if(!process.env.SCULPTURES){const n=l.length/3,c=l.slice(0,n),av=p=>p.p[2]-p.s[2]/2,h=c.find(p=>p.n==="Fakehead"),y=c.filter(p=>p.n==="Eyes"&&av(p)<av(h));if(y.length!==2)throw Error("yeux du cerf visibles de face : "+y.length)}const y=l.filter(p=>p.n==="Bois").map(p=>p.p[1]);console.log("bois",y.length/3,"cou",l.filter(p=>p.n==="Cou").length/3,"haut",(Math.max(...y)-56.35).toFixed(1))}const ou=(x,z=0)=>new M.CF(new M.V(x,60,z));
// Le cerf sculpté a le jarret haut : l'articulation du pied monte et descend, c'est la corne qui doit toucher. On suit les vrais sommets du sabot (l'import a fait faire un demi-tour à la pièce).
const cornes=new Map(),corne=nom=>{if(!cornes.has(nom)){const[m,q]=nom.split("/"),b=fs.readFileSync(M.D+"modeles/monstres/"+m+".glb"),l=b.readUInt32LE(12),j=JSON.parse(b.subarray(20,20+l)),a=j.accessors[j.meshes[j.nodes.find(n=>n.name===q).mesh].primitives[0].attributes.POSITION],o=28+l+(j.bufferViews[a.bufferView].byteOffset||0)+(a.byteOffset||0),c=a.min.map((v,i)=>(v+a.max[i])/2),V=[];
 for(let i=0;i<a.count;i++){const p=[0,1,2].map(k=>(b.readFloatLE(o+12*i+4*k)-c[k])*1.2);if(p[1]<(a.min[1]-c[1])*1.2+.45)V.push([-p[0],p[1],-p[2]])}cornes.set(nom,V)}return cornes.get(nom)};
const pieds=l=>{const s=l.filter(([x])=>/^cerf.*Foot$/.test(x.pr.Maille||""));return s.length?Math.min(...s.map(([x,c])=>c.p.Y+Math.min(...corne(x.pr.Maille).map(p=>c.r[3]*p[0]+c.r[4]*p[1]+c.r[5]*p[2])))):Math.min(...l.filter(([x])=>/Foot$/.test(x.pr.Name)).map(([,c])=>c.p.Y))},sol=pieds(assembler(cerf,ou(0)));
const L=[["flair",.4],["eternue",.7],["eternue",.85],["charge",.5],["piege",.3],["cadenas",.75],["embuscade",.6],["mur",.4],["mur",1.2],["prise",.5],["victoire",1.2],["victoire",5.6],["boude",.7],["dort",2.2],["statue",3],["dort",4.8],["effroi",.4],["effroi",1.3],["touche",.3]];
const listes=[[],[]];L.forEach(([n,q],k)=>{g.joueur.SetAttribute("PoseA",t-q);g.joueur.SetAttribute("Pose",n);pas();const cote=k<7?0:1,l=assembler(cerf,ou((k%7)*-5.6));for(const[x,c]of l){const s=x.pr.CFrame;x.pr.CFrame=c;sortie(listes[cote],x);x.pr.CFrame=s}
 if(n==="effroi"||n==="touche"){const cx=(k-L.length+3)*7,o=globalThis.eff??=[];for(const[x,c]of assembler(cerf,ou(cx))){const s=x.pr.CFrame;x.pr.CFrame=c;sortie(o,x);o.at(-1).cx=cx;x.pr.CFrame=s}fs.writeFileSync("effroi.json",JSON.stringify(o))} const e=pieds(l)-sol;console.log(n,q,"pieds",e.toFixed(2),Math.abs(e)>.25&&n!=="mur"&&n!=="dort"?"<<< ECART":"");if(n==="dort"){const b=([x,c])=>c.p.Y-[0,1,2].reduce((s,j)=>s+Math.abs(c.r[3+j])*[x.pr.Size.X,x.pr.Size.Y,x.pr.Size.Z][j]/2,0),g=l.filter(([x])=>process.env.SCULPTURES?/LowerTorso|UpperLeg|LowerLeg/.test(x.pr.Maille||""):/LowerTorso|UpperLeg|LowerLeg/.test(x.pr.Name)).map(b),pi=Math.min(...l.filter(([x])=>/Foot/.test(process.env.SCULPTURES?x.pr.Maille||"":x.pr.Name)).map(b)),h=Math.min(...g)-pi;console.log("dort : genoux ou bassin à",h.toFixed(2),"du sol",h>.35?"<<< IL FLOTTE":"")}});
for(const n of["flair","eternue","charge","piege","cadenas","embuscade","mur","prise"]){g.joueur.SetAttribute("PoseA",t-.3);g.joueur.SetAttribute("Pose",n);try{image(.033)}catch(e){console.log("ERREUR arme",n,e.message.slice(0,200));break}}
if(process.env.VUE){g.joueur.SetAttribute("Pose",undefined);const cam=M.workspace.pr.CurrentCamera;cam.pr.CFrame=new M.CF(new M.V(0,0,0));for(let i=0;i<40;i++){t+=.033;image(.033)}const inv=cam.pr.CFrame.Inverse(),l=[];for(const x of cam.desc())if(x.pr.Size&&x.pr.CFrame&&(x.pr.Transparency??0)<1){const q=x.pr.CFrame;x.pr.CFrame=inv.mul(q);sortie(l,x);x.pr.CFrame=q}fs.writeFileSync("ecrans/S_vue.json",JSON.stringify(l));console.log("vue :",l.length,"pièces")} // VUE=1 : ce que le chasseur voit de ses mains, pour scenes.py
listes.forEach((l,i)=>fs.writeFileSync(`gestes${i}.json`,JSON.stringify(l)));
// La prise : on photographie la vignette à quatre instants.
const raton=pret("CorpsCarry"),mou=raton.Clone(),ev=M.RS.ch.find(x=>x.pr.Name==="PasChezMoi").desc().find(x=>x.pr.Name==="Effet");
const vus=[],quand=[.05,.35,.6,.85];M.G.t.task.wait=()=>{t+=.02;return .02};const V=M.Inst.prototype.ecrit;let vig;
const w0=M.G.t.task.wait;const d0=t;M.G.t.task.wait=()=>{const s=t-d0;if(vus.length<4&&s>=quand[vus.length]){const wm=[...g.joueur.desc(),...M.game.desc()].filter(x=>x.c==="WorldModel").pop()||vig;const l=[];for(const m of wm.ch)for(const x of m.desc())if(/Part$/.test(x.c)&&x.pr.Size)sortie(l,x);vus.push(l);fs.writeFileSync(`prise${vus.length-1}.json`,JSON.stringify(l))}return w0()};
const N=M.G.t.Instance.new;M.G.t.Instance.new=(...q)=>{const x=N(...q);if(q[0]==="WorldModel")vig=x;return x};
try{ev.ev.OnClientEvent.tirer("prise",raton,mou,"Ana : EN CAGE");console.log("prise : vues",vus.length,"corps mou rendu visible :",mou.desc().filter(x=>/Part$/.test(x.c)).every(x=>!x.pr.LocalTransparencyModifier))}catch(e){console.log("ERREUR prise",e.message.slice(0,300))}
// La marche : debout, tête droite, un pied au sol à chaque instant en marche ; en course, un temps en l'air, jamais sous le sol (la cheville du Bouffon monte haut : il part de la pointe de ses poulaines). La Créature poursuit à quatre pattes. Le glissement des pieds : mesure_pas.mjs.
{const T=M.G.t.CFrame,l=[],cycle=[];let rang=0;
const hache=corps("Hache"),HM=hache.desc().filter(x=>x.pr.Size),bas=HM.map(x=>x.pr.CFrame.p.Y-x.pr.Size.Y/2),haut=HM.map(x=>x.pr.CFrame.p.Y+x.pr.Size.Y/2),mil=new M.CF(new M.V(0.28,(Math.min(...bas)+Math.max(...haut))/2,0));
g.joueur.SetAttribute("Pose",undefined);g.joueur.SetAttribute("Geste",undefined);
const essais=[["CorpsCarry","intrus",0],["CorpsCarry","intrus",8,"discret"],["CorpsCarry","intrus",14],["CorpsCarry","intrus",22,"sprint"],["CorpsChasseur","proprio",0],["CorpsChasseur","proprio",+(process.env.V||18)],["CorpsChasseur","proprio",18,"coup"]];
for(const[nom,role,v,allure]of essais){for(const x of[...pe.ch])if(x.pr.Name==="Deguisement")x.ecrit("Parent",null);
 const m=pret(nom);m.pr.Name="Corps";m.SetAttribute("Role",role);m.ecrit("Parent",mk("Folder","Deguisement",pe));g.joueur.SetAttribute("Allure",allure);
 const repos=assembler(m,ou(0)),solR=pieds(repos);
 hr.pr.Anchored=false;hr.pr.AssemblyLinearVelocity=new M.V(0,0,-v);let pire=0,creux=0,tete=0,buste=0;const quatre=role==="proprio"&&process.env.QUI==="creature"&&v>13;
 const tic=()=>{t+=.03;RS.pr.Heartbeat?.tirer(.03);RS.ev?.Heartbeat?.tirer(.03);(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(.03)};
 for(let k=0;k<20;k++)tic();
 if(allure==="coup")g.joueur.SetAttribute("Geste",t);
 for(let k=0;k<60;k++){tic();const L=assembler(m,ou(0)),de=n=>L.find(([x])=>x.pr.Name===n)[1];
  if(process.env.CYCLE&&role==="proprio"&&(v===+(process.env.V||18)&&!allure&&k<32&&k%4===0||v===0&&k===5)){const cx=(v?k/4+1:0)*7;for(const[x,c]of assembler(m,ou(cx))){const s=x.pr.CFrame;x.pr.CFrame=c;sortie(cycle,x);cycle.at(-1).cx=cx;x.pr.CFrame=s}fs.writeFileSync("cycle.json",JSON.stringify(cycle))} // CYCLE=1 : un pas entier du chasseur, à photographier de côté avec poses.py
  pire=Math.max(pire,pieds(L)-solR);creux=Math.min(creux,pieds(L)-solR);const av=c=>Math.asin(-c.r[5])*57.3;tete=Math.max(tete,Math.abs(av(de("Head"))));buste=Math.max(buste,Math.abs(av(de("UpperTorso"))));
  if([3,8,13].includes(k)&&!(v===0&&k>3)){for(const[x,c]of assembler(m,ou(rang*-4.6))){const s=x.pr.CFrame;x.pr.CFrame=c;sortie(l,x);x.pr.CFrame=s}
   if(role==="proprio"&&m.GetAttribute("Sculpte")){const a=m.GetAttribute("Arme");if(a){const p=JSON.parse(fs.readFileSync(M.D+"modeles/monstres/"+m.GetAttribute("Sculpte")+".json")).pieces.find(x=>x.n==="Arme").t,x=mk("MeshPart","Arme");x.pr.Maille=m.GetAttribute("Sculpte")+"/Arme";x.pr.Size=new M.V(...p.map(v=>v*1.2));x.pr.Color=M.G.t.Color3.new(1,1,1);x.pr.Transparency=0;x.pr.CFrame=assembler(m,ou(rang*-4.6)).find(([x])=>x.pr.Name==="RightHand")[1].mul(a);sortie(l,x)}rang++}
   else if(role==="proprio"){const main=assembler(m,ou(rang*-4.6)).find(([x])=>x.pr.Name==="RightHand")[1].mul(new M.CF(new M.V(0,-.15,-.9))).mul(T.Angles(-Math.PI/2,0,0)).mul(T.Angles(0,-Math.PI/2,0));for(const x of HM){const c=main.mul(mil.Inverse().mul(x.pr.CFrame)),s=x.pr.CFrame;x.pr.CFrame=c;sortie(l,x);x.pr.CFrame=s}}rang++}}
 const faux=pire>(quatre?1.7:v>12?process.env.QUI==="bouffon"&&role==="proprio"?1.45:.8:.35)||creux<-.35||tete>(quatre?60:allure==="coup"?32:25)||buste>(quatre?95:allure==="coup"?60:43);console.log("marche",nom,v,allure||"","pied/sol",creux.toFixed(2),pire.toFixed(2),"tete",tete.toFixed(0),"buste",buste.toFixed(0),faux?"<<< ECART":"");if(faux)process.exitCode=1}
fs.writeFileSync("marche.json",JSON.stringify(l))}
// Les pas du cerf : un son et une secousse par pied posé, rien en embuscade ; un nuage quand il finit dans le mur ; l'orage rend la lumière qu'il a prise.
{let emis=0,joues=0;M.Inst.prototype.Emit=()=>{emis++};M.Inst.prototype.Play=function(){if(/9120880067/.test(this.pr.SoundId))joues++};
 const tic=()=>{t+=.03;RS.pr.Heartbeat?.tirer(.03);RS.ev?.Heartbeat?.tirer(.03)},duree=s=>{emis=joues=0;for(let k=0;k<s/.03;k++)tic();return[joues,emis]};
 hr.pr.AssemblyLinearVelocity=new M.V(0,0,-18);const j0=g.joueur;j0.SetAttribute("Embuscade",undefined);const marche=duree(3);
 j0.SetAttribute("Embuscade",true);const muet=duree(3);j0.SetAttribute("Embuscade",undefined);
 hr.pr.AssemblyLinearVelocity=new M.V(0,0,-46);const charge=duree(1);
 hr.pr.AssemblyLinearVelocity=new M.V();duree(1);j0.SetAttribute("Pose","mur");j0.SetAttribute("PoseA",t);const mur=duree(.1);j0.SetAttribute("Pose",undefined);
 const ennemi=mk("Model","CerfBot",M.workspace);ennemi.AddTag("CerfBot");mk("Part","HumanoidRootPart",ennemi).pr.CFrame=new M.CF(new M.V(0,4,-6));
 j0.SetAttribute("Role","intrus");emis=0;ev.ev.OnClientEvent.tirer("frappe",true);const choc=emis;emis=0;ev.ev.OnClientEvent.tirer("frappe",false);const rate=emis;
 // Ses sabots : la corne sur le bois, plus aiguë sur la pierre, rien sur le tapis, rien en embuscade ; ses dents ; l'éclaboussure de la hache.
 if(process.env.SCULPTURES&&!process.env.QUI){const E=fs.readFileSync(M.D+"Config.luau","utf8").match(/CONFIG\.Effets = \{([^}]*)\}/)[1],num=Object.fromEntries([...E.matchAll(/(\w+) = (\d+)/g)].map(x=>[x[2],x[1]])),lus=[],P0=M.Inst.prototype.Play,R0=M.Inst.prototype.Raycast,E0=M.Inst.prototype.Emit,pl=new Set();let sol="WoodPlanks";
  M.Inst.prototype.Play=function(){const n=num[String(this.pr.SoundId).match(/\d+/)?.[0]];if(n)lus.push(n);return P0.call(this)};M.Inst.prototype.Emit=function(n){const x=num[String(this.pr.Texture).match(/(\d+)$/)?.[0]];if(x)pl.add(x);return E0.call(this,n)};
  const x=mk("Part","Sol",M.workspace);M.Inst.prototype.Raycast=function(o){return{Position:new M.V(o.X,0,o.Z),Normal:new M.V(0,1,0),Instance:x,Distance:4,Material:M.G.t.Enum.Material[sol]}};
  j0.SetAttribute("Role","proprio");hr.pr.AssemblyLinearVelocity=new M.V(0,0,-14);const f=(q,e)=>{sol=q;j0.SetAttribute("Embuscade",e);lus.length=0;duree(2);return lus.filter(n=>/sabot/.test(n))},b=f("WoodPlanks"),p=f("Concrete"),ta=f("Carpet"),em=f("WoodPlanks",true);j0.SetAttribute("Embuscade",undefined);ev.ev.OnClientEvent.tirer("touche");
  const ok=b.length>2&&b.every(n=>/bois/.test(n))&&p.length>2&&p.every(n=>/pierre/.test(n))&&!ta.length&&!em.length&&pl.has("sang")&&pl.has("fumee");console.log(ok?"ok":"<<< ECART",`sabots : ${b.length} sur le bois, ${p.length} sur la pierre, ${ta.length} sur un tapis, ${em.length} en embuscade ; planches vues : ${[...pl].join()}`);if(!ok)process.exitCode=1;
  M.Inst.prototype.Play=P0;M.Inst.prototype.Raycast=R0;M.Inst.prototype.Emit=E0;x.Destroy?.();j0.SetAttribute("Role","intrus")}
 console.log("pas du cerf (son, gerbes) : marche",marche.join(),"embuscade",muet.join(),"charge",charge.join(),"| mur",mur[1],"| coup",choc,"manque",rate);
 if(!(marche[0]>=7&&marche[0]<=13&&marche[1]===0&&muet[0]===0&&charge[1]>0&&mur[1]===2&&choc===3&&rate===0)){console.log("<<< ECART : sensations");process.exitCode=1}}
