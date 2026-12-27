// Banc d'essai : les vrais corps de la place, préparés comme au démarrage et animés par Client.client.luau (test_tenues, test_vie).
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
mk("Part","P",mk("Model","Marteau",M.RS));const mn=mk("Folder","mains",mk("Folder","PortraitsPasChezMoi",M.RS));for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mk("MeshPart",c+n,mn);
const pe=mk("Model","Moi",M.workspace),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new M.CF(new M.V(0,4,0));hr.pr.AssemblyLinearVelocity=new M.V();g.joueur.ecrit("Character",pe);
// le corps tel que le serveur le prépare au démarrage : cou, ramure, matières
const modeles=mk("Folder","ModelesTest",M.workspace);for(const n of["CorpsChasseur","CorpsCarry","CorpsBrain","CorpsSneak","CorpsChaos"]){const x=corps(n);x.pr.Name=n;for(const d of x.desc())d.pr.Material??=M.G.t.Enum.Material.SmoothPlastic;x.ecrit("Parent",modeles)}
const voleurs=()=>{const h=fs.readFileSync(M.D+"Hub.luau","utf8");return h.slice(h.indexOf("local avatars = {}"),h.indexOf("-- L'avatar du joueur : ses habits"))};
const pelage=()=>{const h=fs.readFileSync(M.D+"Hub.luau","utf8");return h.slice(h.indexOf("local function pelage("),h.indexOf("-- L'étage, pièce par pièce"))};
{const src=fs.readFileSync(M.D+"Maison.server.luau","utf8"),cut=(d,f)=>{const i=src.indexOf(d);return src.slice(i,src.indexOf(f,i))};
 M.charger("retouche",`local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local BLANC, MODELES = Color3.new(1, 1, 1), workspace.ModelesTest
`+cut("local function creerPart","\nend")+"\nend\n"+cut("local function accrocher(","\nlocal TETE")+"\nlocal DEHORS, Catalogue = {}, require(game:GetService(\"ReplicatedStorage\"):WaitForChild(\"Catalogue\"))\n"+pelage()+voleurs()+"DEHORS.pelage, DEHORS.cambrioleurs = pelage, cambrioleurs\n"+cut("local function retoucher","\n-- Un corps sur mesure"))}
const FORMES=["Ball","Block","Cylinder"];
const ens=(id)=>{g.joueur.SetAttribute("Demarche",id);const o=pe.FindFirstChild("Deguisement");o?.Destroy?.();const x=modeles.FindFirstChild("CorpsCarry").Clone();x.pr.Name="Corps";x.SetAttribute("Role","intrus");x.ecrit("Parent",mk("Folder","Deguisement",pe));return x};
M.hooks.joueurs=[g.joueur];g.joueur.SetAttribute("Classe","Carry");
let ko=0;const dire=(b,t)=>{if(!b)ko++;console.log(b?"ok":"<<< RATE",t)};
const SANS_TICS=process.env.SANS_TICS&&fs.readFileSync(M.D+"Client.client.luau","utf8").replace("UI.tic(c, t)","UI.tic(c, t) * 0");M.charger("Client.client.luau",SANS_TICS||undefined);const RS=M.game.GetService("RunService");
function assembler(m,ou){const L=new Map(),W=new Map(),fait=new Map();for(const d of m.desc()){if(d.c==="AnimationConstraint")L.set(d.pr.Attachment1.par,d);if(d.c==="Weld"&&d.pr.Name==="Souple")W.set(d.pr.Part1,[d.pr.Part0,d.pr.C0]);if(d.c==="Weld"&&(d.pr.Name==="Charniere"||d.pr.Name==="Pivot"))W.set(d.pr.Part1,[d.pr.Part0,d.pr.C0.mul(d.pr.C1.Inverse())]);if(d.c==="WeldConstraint"&&d.pr.Enabled!==false&&d.pr.Part0&&d.pr.Part1)W.set(d.pr.Part1,[d.pr.Part0,d.pr.Part0.pr.CFrame.Inverse().mul(d.pr.Part1.pr.CFrame)])}
 const pl=x=>{if(fait.has(x))return fait.get(x);const l=L.get(x),w=W.get(x);const r=l?pl(l.pr.Attachment0.par).mul(l.pr.Attachment0.pr.CFrame).mul(l.pr.Transform||new M.CF()).mul(l.pr.Attachment1.pr.CFrame.Inverse()):w?pl(w[0]).mul(w[1]):ou;fait.set(x,r);return r};
 return m.desc().filter(x=>/Part$/.test(x.c)&&x.pr.Size).map(x=>[x,pl(x)])}
const tic=(dt=.03)=>{t+=dt;(RS.pr.Heartbeat||RS.ev.Heartbeat).tirer(dt);(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(dt)};
const pieds=l=>Math.min(...l.filter(([x])=>/Foot$/.test(x.pr.Name)).map(([,c])=>c.p.Y));
const sortie=(l,x,c,dx)=>{const s=x.pr.CFrame;l.push({n:x.pr.Name,s:[x.pr.Size.X,x.pr.Size.Y,x.pr.Size.Z],p:[c.p.X+dx,c.p.Y,c.p.Z],r:c.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name,m:x.pr.Material?.Name,w:false})};
const O=new M.CF(new M.V(0,4,0));hr.pr.Anchored=false;const vit=v=>{hr.pr.AssemblyLinearVelocity=new M.V(0,0,-v)};
const fin=()=>process.exit(ko?1:0);
export{M,g,fs,C,mk,pe,hr,modeles,ens,dire,RS,assembler,tic,pieds,sortie,O,vit,t,fin};
