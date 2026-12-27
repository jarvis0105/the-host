// Joue de vraies manches de Maison.server.luau avec de faux joueurs et une fausse horloge : capture + réinitialisation, triche, entraînement.
import fs from "fs";import*as M from"./monde.mjs";const strict=process.env.STRICT?await import("./strict.mjs"):null; // STRICT=1 : note aussi tout ce que Roblox refuserait
M.modeles();let s=fs.readFileSync((process.argv[2]||M.D)+"Maison.server.luau","utf8");
s=s.slice(0,s.lastIndexOf("while true do"));
s=s.replace("local function changerTenue(joueur, voulue)\n","local function changerTenue(joueur, voulue)\n\tif true then return end -- habillage non simulé\n");
let t=5,profond=0;const file=[];let pas=null;
M.G.t.os.clock=()=>t;
const avance=d=>{t+=Math.max(d||0.03,0.03);for(let i=0;i<file.length;i++)if(file[i]&&file[i].t<=t){const f=file[i];file.splice(i--,1);f.f(...f.a)}};
const T=M.G.t.task;
T.delay=(d,f,...a)=>{file.push({t:t+d,f,a})};
let bloque=0;
T.spawn=(f,...a)=>{profond++;try{typeof f=="function"&&f(...a)}catch(e){if(!/ARRET/.test(e.message))throw e}finally{profond--}};
let n=0;T.wait=d=>{if(profond>0&&++bloque>40){bloque=0;throw Error("ARRET")}if(++n>60000)throw Error("trop long");const a=Math.max(d||0.03,0.03);avance(a);if(pas&&!profond){const p=pas;p()}return a};
M.G.t.brancherPas=f=>{pas=f};M.G.t.avancer=d=>{avance(d)};M.G.t.creer=c=>new M.Inst(c);
M.G.t.joueurs=(...l)=>{M.hooks.joueurs=l};
M.G.t.tirer=(e,...a)=>e.tirer(...a);
const modS=M.G.t.require;let salon;M.G.t.require=m=>{const f=modS(m);return m.pr.Name==="Salon"?o=>{const r=f(o);salon=(Array.isArray(r)?r[0]:r);return r}:f};
M.G.t.arriver=(j,d)=>{M.Inst.prototype.GetJoinData=()=>new M.T([["TeleportData",(function t(x){return x&&x.constructor===Object?new M.T(Object.entries(x).map(([k,v])=>[k,t(v)])):x})(d)]]);M.R.c(salon.get("accueillir"),[j],0)};
const lit0=M.Inst.prototype.lit;M.Inst.prototype.lit=function(k,l){if(k==='Position'&&this.c==='Attachment'&&!this.pr.Position)return this.pr.CFrame?.p||new M.V();if(k==='Value'&&this.c==='IntValue'&&this.pr.Value===undefined)return 0;if(k==='Anchored'&&this.pr.Anchored===undefined)return false;if(k==='AssemblyLinearVelocity'&&!this.pr[k])return new M.V(0,0,0);return lit0.call(this,k,l)};
M.Inst.prototype.SetNetworkOwner=()=>{};
// Une copie garde ses propres attaches, comme dans Roblox.
{const clone0=M.Inst.prototype.Clone;let prof=0;M.Inst.prototype.Clone=function(){prof++;const x=clone0.call(this);prof--;if(!prof){const A=[this,...this.desc()],B=[x,...x.desc()],r=new Map(A.map((v,i)=>[v,i]));for(const b of B)for(const k of["Attachment0","Attachment1","Part0","Part1"])if(r.has(b.pr[k]))b.pr[k]=B[r.get(b.pr[k])]}return x}}
let liens=[];M.G.t.amis=(...l)=>{liens=l};M.Inst.prototype.IsFriendsWithAsync=function(id){return liens.includes(this.pr.UserId)&&liens.includes(id)};
const gp=M.Inst.prototype.GetPivot,pt=M.Inst.prototype.PivotTo,hrp=x=>x.c==="Model"&&x.ch.find(y=>y.pr.Name==="HumanoidRootPart");
M.Inst.prototype.GetPivot=function(){const h=hrp(this);return h?h.pr.CFrame:gp.call(this)};
M.Inst.prototype.PivotTo=function(cf){const h=hrp(this);if(h)h.pr.CFrame=cf;else pt.call(this,cf)};
// Le cerf bot : un chemin tout droit, et des pieds qui avancent quand le scénario le demande (marcherBot).
M.Inst.prototype.CreatePath=function(){const c=new M.Inst("Path");c.pr.Status=M.G.t.Enum.PathStatus.Success;c.pr.ComputeAsync=(...l)=>{c.l=l.filter(x=>x instanceof M.V)};c.GetWaypoints=()=>M.tab(c.l.map(p=>new M.T([["Position",p],["Action",M.G.t.Enum.PathWaypointAction.Walk]])));return c};
// Le pivot du bot tourne tout de suite ce qu'il tient.
const ec0=M.Inst.prototype.ecrit;M.Inst.prototype.ecrit=function(k,v){ec0.call(this,k,v);if(this.c==="AlignOrientation"&&k==="CFrame"){const q=this.pr.Attachment0?.par;if(q)q.pr.CFrame=new M.CF(q.pr.CFrame.p,v.r)}};
M.Inst.prototype.MoveTo=function(p){this.pr.Vers=p};
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
const tot=new M.Inst("Player");tot.ecrit("Name","Eve");tot.ecrit("DisplayName","Eve");tot.ecrit("UserId",9);M.hooks.joueurs=[tot];
// PARTIES="1 2 3" : seulement ces morceaux du scénario, pour en lancer plusieurs à la fois.
let sc=`local CONTRATS = ${process.env.CONTRATS?JSON.stringify(process.env.CONTRATS):"nil"}\n`;sc=(sc+fs.readFileSync("scenario.luau","utf8")).split(/^(?=---- \d+\.)/m);const voulu=(process.env.PARTIES||"").split(" ").filter(Boolean);if(voulu.length)sc=sc.filter((x,i)=>!i||voulu.includes(x.slice(5).split(".")[0]));
s+="\n;(function()\n"+sc.join("")+"\nend)()\n";
try{M.charger("Maison",s,M.scr)}catch(e){console.log("ECHEC",e.message.slice(0,400),(e.stack||"").split("\n").slice(1,4).join("\n"));process.exitCode=1}
if(strict){for(const k of strict.fautes.keys())if(/PartyId|Humanoid.Vers/.test(k))strict.fautes.delete(k);strict.bilan()} // ces deux-là viennent du scénario, pas du jeu
