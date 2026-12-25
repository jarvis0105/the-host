// test_mains.mjs : ce que le raton voit de lui : la patte et sa lampe, allumée, éteinte, l'objet à lancer, la course ; et rien quand il est caché. SCULPTURES=1. Écrit ecrans/S_mains_<cas>.json pour scenes.py (caméra à l'origine).
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));const Q="cerf",R="Carry";
s+=`\ndo local p = Instance.new("Model") p.Name, p.Parent = "Moi", workspace local d = Instance.new("Folder") d.Name, d.Parent = "Deguisement", p local c = creerCorps("${R?"intrus":"proprio"}", ${R?`"${R}"`:1}, {}, nil, ${R?"nil":`"${Q}"`}) c.Parent = d end\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);const g=await import("./gui.mjs");
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const pe=M.workspace.FindFirstChild("Moi"),hr=mk("Part","HumanoidRootPart",pe),V=M.V;hr.pr.CFrame=new M.CF(new V(0,4,0));hr.pr.Size=new V(2,2,1);hr.pr.AssemblyLinearVelocity=new V();hr.pr.Anchored=false;g.joueur.ecrit("Character",pe);M.workspace.pr.CurrentCamera.pr.FieldOfView=70;let image;M.Inst.prototype.BindToRenderStep=(n,p,f)=>{if(n==="PasChezMoi")image=f};M.CF.prototype.ToOrientation=()=>[0,0,0];
M.game.GetService("Lighting").pr.ExposureCompensation??=0;M.charger("Client.client.luau");g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role",R?"intrus":"proprio");let T=1000;M.G.t.os.clock=()=>T;
const RS=M.game.GetService("RunService"),corps=pe.FindFirstChild("Deguisement").ch[0];corps.pr.Name="Corps";
const tic=d=>{T+=d;RS.pr.Heartbeat?.tirer(d);RS.ev?.Heartbeat?.tirer(d);for(const x of corps.desc())if(x.c==="AnimationConstraint")x.pr.Transform??=new M.CF();(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(d)};

let faux=0;const dire=(ok,m)=>{console.log(ok?"ok":"<<< ECART",m);if(!ok){faux++;process.exitCode=1}},cam=M.workspace.pr.CurrentCamera;cam.pr.CFrame=new M.CF(new V(0,0,0));
g.joueur.SetAttribute("Statut","actif");g.joueur.SetAttribute("Manche",M.G.t.Color3.fromRGB(104,102,110));g.joueur.SetAttribute("Gants",M.G.t.Color3.fromRGB(66,57,60));g.joueur.SetAttribute("Role",undefined);g.joueur.SetAttribute("Role","intrus");
const voir=(cas,v=0)=>{hr.pr.AssemblyLinearVelocity=new V(0,0,-v);for(let i=0;i<50;i++){T+=1/60;cam.pr.CFrame=new M.CF(new V(0,0,0));image(1/60)}const inv=cam.pr.CFrame.Inverse(),l=[];for(const x of cam.desc())if(x.pr.Size&&x.pr.CFrame&&(x.pr.Transparency??0)<1){const q=inv.mul(x.pr.CFrame);l.push({n:x.pr.Name,g:x.pr.Maille,s:[x.pr.Size.X,x.pr.Size.Y,x.pr.Size.Z],p:[q.p.X,q.p.Y,q.p.Z],r:q.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name||"Block",m:x.pr.Material?.Name||"",w:0})}fs.writeFileSync(`ecrans/S_mains_${cas}.json`,JSON.stringify(l));return l};
const noms=l=>new Set(l.filter(x=>x.g).map(x=>x.g.split("/")[1])),verre=l=>l.find(x=>x.g==="mains/LampeVerre")?.m;
const a=voir("lampe");dire(noms(a).has("Lampe")&&noms(a).has("LampeMain")&&verre(a)==="Neon"&&!noms(a).has("LibreMain"),"lampe allumée : la patte gauche seule, la vitre brille ("+a.length+" pièces)");
g.joueur.SetAttribute("TorcheEteinte",true);const b=voir("eteinte");dire(noms(b).has("Lampe")&&verre(b)==="Glass","éteinte : elle reste en patte, la vitre est noire");g.joueur.SetAttribute("TorcheEteinte",undefined);
g.joueur.SetAttribute("Projectile","Vase");const c=voir("vase");dire(noms(c).has("CoupeMain")&&c.some(x=>!x.g),"un vase : la patte droite en coupe dessous");g.joueur.SetAttribute("Projectile",undefined);
const d=voir("course",20);dire(noms(d).has("LibreMain")&&noms(d).has("Lampe"),"il court : la patte droite apparaît");
g.joueur.SetAttribute("Cache",true);dire(!voir("cache").length,"caché : plus rien à l'écran");g.joueur.SetAttribute("Cache",undefined);
g.joueur.SetAttribute("Role","proprio");dire(!noms(voir("chasseur")).has("Lampe"),"le chasseur n'a pas de lampe");
console.log(faux?"ECART":"TOUT BON : mains");process.exit();
