// Le départ, avec le vrai script Client : « arrive » part tout de suite, la roulette tourne jusqu'à l'élu pendant qu'on bouge, puis la transformation ; ni carton, ni erreur.
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));const Q="cerf",R="Carry";
s+=`\ndo local p = Instance.new("Model") p.Name, p.Parent = "Moi", workspace local d = Instance.new("Folder") d.Name, d.Parent = "Deguisement", p local c = creerCorps("${R?"intrus":"proprio"}", ${R?`"${R}"`:1}, {}, nil, ${R?"nil":`"${Q}"`}) c.Parent = d end\ndo local b = Instance.new("Model") b.Name = "CerfBot" b.Parent = workspace local h = Instance.new("Part") h.Name, h.Size, h.CFrame, h.Parent = "HumanoidRootPart", Vector3.new(2,2,1), CFrame.new(0,4,-5), b local d = Instance.new("Folder") d.Name, d.Parent = "Deguisement", b local c = creerCorps("proprio", 1, {}, true) c.Parent = d end\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);const g=await import("./gui.mjs");
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const pe=M.workspace.FindFirstChild("Moi"),hr=mk("Part","HumanoidRootPart",pe),V=M.V;hr.pr.CFrame=new M.CF(new V(0,4,0));hr.pr.Size=new V(2,2,1);hr.pr.AssemblyLinearVelocity=new V();hr.pr.Anchored=false;g.joueur.ecrit("Character",pe);M.workspace.pr.CurrentCamera.pr.FieldOfView=70;let image;M.Inst.prototype.BindToRenderStep=(n,p,f)=>{if(n==="PasChezMoi")image=f};M.CF.prototype.ToOrientation=()=>[0,0,0];
M.game.GetService("Lighting").pr.ExposureCompensation??=0;M.charger("Client.client.luau");g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role",R?"intrus":"proprio");let T=1000;M.G.t.os.clock=()=>T;
const RS=M.game.GetService("RunService"),corps=pe.FindFirstChild("Deguisement").ch[0];corps.pr.Name="Corps";
const avert=[];M.G.t.warn=(...x)=>{avert.push(x.join(" "))};
const UIe=M.RS.FindFirstChild("Interface");let t=1000;M.G.t.os.clock=()=>t;const tk=M.G.t.task.t||M.G.t.task;tk.wait=d=>{t+=Math.max(d||.016,.016);return d};
g.joueur.SetAttribute("Statut","actif");g.joueur.SetAttribute("Role","intrus");g.joueur.SetAttribute("EnPartie",true);
const bot=M.workspace.FindFirstChild("CerfBot"),ev=M.RS.FindFirstChild("PasChezMoi").desc().find(x=>x.pr.Name==="Effet");
const voile=[];const E=M.Inst.prototype.ecrit;let cam_=0;M.Inst.prototype.ecrit=function(k,v){if(this.c==="Camera"&&k==="CFrame"&&v.p.Y>1000)cam_++;return E.call(this,k,v)};
const envois=[],Fs=M.Inst.prototype.FireServer;M.Inst.prototype.FireServer=function(...a){envois.push(a[0]);return Fs?.apply(this,a)};
const lua=(n,k)=>new M.T([["gens",M.tab([[1,"Moi",31],[0,"L'ordinateur",30],[7,"Zoé",39]].slice(0,n).map(M.tab))],["choisi",k]]);
const ordre=["CFrame","CameraType"];void ordre;const cam=M.workspace.pr.CurrentCamera;
for(const n of[1,3])for(const choisi of[1,Math.min(2,n)]){const a=t;envois.length=0;let quand=-1;const F0=M.Inst.prototype.FireServer;M.Inst.prototype.FireServer=function(...x){if(x[0]==="arrive")quand=t-a;return F0.apply(this,x)};const d=lua(n,choisi);ev.ev.OnClientEvent.tirer("role","LE MANOIR","Tiens 2 min",d);M.Inst.prototype.FireServer=F0;
 const reste=(g.joueur.FindFirstChild("PlayerGui")||g.joueur.pr.PlayerGui).desc().find(x=>x.pr.Name==="Noir").desc().length,mal=avert.length||quand<0||quand>1||t-a>10.5||reste>1;if(mal)process.exitCode=1;console.log(mal?"ECART":"ok",n+" en lice, élu "+choisi,"durée",(t-a).toFixed(1),"libre à",quand.toFixed(1),"s, reste",reste,avert.splice(0).join(" | "))}
// La transformation : l'élu se voit de l'extérieur, de face, et retrouve ses yeux ; les autres gardent leur caméra.
const RSt=RS;RSt.pr.RenderStepped??={};{let vues=0;const E2=M.Inst.prototype.ecrit;M.Inst.prototype.ecrit=function(k,v){if(this===cam&&k==="CFrame")vues++;return E2.call(this,k,v)};
const tk_=M.G.t.task.t||M.G.t.task,sp_=tk_.spawn;
for(const moi of[true,false]){vues=0;if(moi)tk_.spawn=()=>{};else tk_.spawn=sp_; // ici un fil lancé à côté tourne d'une traite et mangerait le temps du film : les effets se jouent avec l'autre
ev.ev.OnClientEvent.tirer("mue",moi?pe:bot);const mal=avert.length||(moi?vues<40:vues>0)||g.joueur.GetAttribute("Film");if(mal)process.exitCode=1;console.log(mal?"ECART":"ok","transformation",moi?"de soi":"d'un autre","images",vues,avert.splice(0).join(" | "))}}
process.exit(process.exitCode)
