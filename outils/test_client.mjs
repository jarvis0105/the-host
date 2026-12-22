// Charge Client.client.luau et joue les effets du cerf : aucune erreur, et la hache suit bien son arc.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
const mm=mk("Model","Marteau",M.RS);mk("Part","P",mm);const po=mk("Folder","PortraitsPasChezMoi",M.RS),mn=mk("Folder","mains",po);
for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mk("MeshPart",c+n,mn);
const pe=mk("Model","Moi",M.workspace);const hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new M.CF(new M.V(0,4,0));hr.pr.AssemblyLinearVelocity=new M.V();g.joueur.ecrit("Character",pe);
M.workspace.pr.CurrentCamera.pr.FieldOfView=70;let image;M.CF.prototype.ToOrientation=()=>[0,0,0];M.Inst.prototype.BindToRenderStep=(n,p,f)=>{image=f};
try{M.charger("Client.client.luau")}catch(e){console.log("CHARGEMENT",e.message.slice(0,300))}
console.log([...M.avis].slice(0,8).join("\n"));
const f=c=>{const t=c*.45;return t<.1?-4*t:t<.16?-.4+(t-.1)/.06*1.4:1-(t-.16)/.29};
console.log([0,.05,.1,.13,.16,.3,.45].map(t=>t+":"+f(t/.45).toFixed(2)).join("  "));
const ev=M.RS.ch.find(x=>x.pr.Name==="PasChezMoi")?.desc().find(x=>x.pr.Name==="Effet");
if(ev){g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","proprio");for(const a of[["frappe",true],["frappe",false],["leurre",new M.V(40,0,0)],["charge",pe],["sonne",1]])try{ev.ev.OnClientEvent.tirer(...a);console.log("ok",a[0])}catch(e){console.log("ERREUR",a[0],e.message.slice(0,200))}
try{g.joueur.SetAttribute("Poursuite",true);g.joueur.SetAttribute("Poursuite",undefined);console.log("ok poursuite")}catch(e){console.log("ERREUR poursuite",e.message)}}else console.log("pas d'evenement")
try{const ch=()=>M.workspace.pr.CurrentCamera.pr.FieldOfView.toFixed(1);const a=ch();ev.ev.OnClientEvent.tirer("charge",pe);for(let i=0;i<30;i++)image(.033);console.log("vue pendant la charge :",a,"->",ch());ev.ev.OnClientEvent.tirer("sonne",1);for(let i=0;i<40;i++)image(.033);console.log("apres le mur :",ch())}catch(e){console.log("image",e.message.slice(0,200))}
