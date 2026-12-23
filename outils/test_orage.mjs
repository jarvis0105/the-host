// L'orage (Client.client.luau) : on fait défiler l'heure du serveur ; un éclair par tranche de 55 s, puis la lumière revient exactement comme avant.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x},Col=M.Col;
mk("Part","P",mk("Model","Marteau",M.RS));const mn=mk("Folder","mains",mk("Folder","PortraitsPasChezMoi",M.RS));for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mk("MeshPart",c+n,mn);
const pe=mk("Model","Moi",M.workspace),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new M.CF(new M.V(0,4,0));hr.pr.AssemblyLinearVelocity=new M.V();g.joueur.ecrit("Character",pe);
M.workspace.pr.CurrentCamera.pr.FieldOfView=70;M.Inst.prototype.BindToRenderStep=()=>{};
const vitre=mk("Part","Vitre",mk("Folder","Maison",M.workspace)),nuit=new Col(24/255,32/255,58/255);vitre.pr.Color=nuit;
const L=M.game.GetService("Lighting"),hub=new Col(.17,.16,.19),penombre=[66/255,51/255];L.pr.Brightness=1;L.pr.Ambient=hub;
const hubDecor=M.workspace.FindFirstChild("Decor").FindFirstChild("Hub"); // le premier client chargé le cache quand le second entre en partie
let T=55e4,ambiances=[],vitres=0,sons=[];const E=M.Inst.prototype.ecrit;
M.Inst.prototype.ecrit=function(k,v){if(this===L&&k==="Ambient")ambiances.push(v);if(this===vitre&&k==="Color")vitres++;return E.call(this,k,v)};
M.Inst.prototype.GetServerTimeNow=()=>T;M.Inst.prototype.Play=function(){if(/HalloweenLightning/.test(this.pr.SoundId))sons.push(T)};
M.G.t.task.delay=(d,f)=>f();
const boucles=[];M.G.t.task.spawn=(f,...a)=>{boucles.push(f);const w=M.G.t.task.wait;let n=0;const debut=T;M.G.t.task.wait=d=>{T+=d||.03;if(++n>4000||T>debut+220)throw Error("ARRET");return d};try{f(...a)}catch(e){if(!/ARRET/.test(e.message))throw e}finally{M.G.t.task.wait=w;T=debut}};
let ko=0;const dit=(n,ok,...x)=>{console.log(ok?"ok":"<<< ECART",n,...x);if(!ok)ko=1};
for(const dedans of[false,true]){L.pr.Ambient=hub;ambiances=[];vitres=0;sons=[];g.joueur.SetAttribute("EnPartie",dedans||undefined);hubDecor.ecrit("Parent",M.workspace.FindFirstChild("Decor"));M.workspace.FindFirstChild("ZonesDepart")||mk("Folder","ZonesDepart",M.workspace);M.charger("Client.client.luau");
 const fin=L.pr.Ambient,fort=Math.max(...ambiances.map(c=>c.B)),ref=dedans?penombre:[hub.R,hub.G];
 dit(dedans?"maison":"hub",sons.length===4&&fort>.4&&Math.abs(fin.R-ref[0])<1e-6&&Math.abs(fin.G-ref[1])<1e-6&&(dedans?vitres>0:vitres===0)&&vitre.pr.Color.eq(nuit),"tonnerres en 220 s :",sons.length,"éclat",fort.toFixed(2),"vitres",vitres)}
process.exit(ko)
