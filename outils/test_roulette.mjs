// Le départ, avec le vrai script Client : la roulette tourne jusqu'à l'élu, la transformation joue, puis « arrive » part au serveur ; ni carton, ni erreur. IMAGES : voir test_scenettes (mue).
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
for(const n of[1,3])for(const choisi of[1,Math.min(2,n)]){const a=t;cam_=0;envois.length=0;const d=lua(n,choisi);ev.ev.OnClientEvent.tirer("role","LE MANOIR","Tiens 2 min",d);
 const mal=avert.length||cam_<60||!envois.includes("arrive")||t-a>9.5;if(mal)process.exitCode=1;console.log(mal?"ECART":"ok",n+" en lice, élu "+choisi,"durée",(t-a).toFixed(1),"images",cam_,envois.join(" "),avert.splice(0).join(" | "))}
process.exit(process.exitCode)
