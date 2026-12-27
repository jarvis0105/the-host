// Charge Client.client.luau et joue les effets du cerf : aucune erreur, et la hache suit bien son arc.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
const mm=mk("Model","Marteau",M.RS);mk("Part","P",mm);const po=mk("Folder","PortraitsPasChezMoi",M.RS),mn=mk("Folder","mains",po);
for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mk("MeshPart",c+n,mn);
const pe=mk("Model","Moi",M.workspace);const hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new M.CF(new M.V(0,4,0));hr.pr.AssemblyLinearVelocity=new M.V();g.joueur.ecrit("Character",pe);
M.workspace.pr.CurrentCamera.pr.FieldOfView=70;let image;M.CF.prototype.ToOrientation=()=>[0,0,0];M.Inst.prototype.BindToRenderStep=(n,p,f)=>{if(n==="PasChezMoi")image=f};
try{M.charger("Client.client.luau")}catch(e){console.log("CHARGEMENT",e.message.slice(0,300))}
console.log([...M.avis].slice(0,8).join("\n"));
const f=c=>{const t=c*.45;return t<.1?-4*t:t<.16?-.4+(t-.1)/.06*1.4:1-(t-.16)/.29};
console.log([0,.05,.1,.13,.16,.3,.45].map(t=>t+":"+f(t/.45).toFixed(2)).join("  "));
const ev=M.RS.ch.find(x=>x.pr.Name==="PasChezMoi")?.desc().find(x=>x.pr.Name==="Effet");
if(ev){g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","proprio");for(const a of[["frappe",true],["frappe",false],["leurre",new M.V(40,0,0)],["charge",pe],["sonne",1]])try{ev.ev.OnClientEvent.tirer(...a);console.log("ok",a[0])}catch(e){console.log("ERREUR",a[0],e.message.slice(0,200))}
try{g.joueur.SetAttribute("Poursuite",true);g.joueur.SetAttribute("Poursuite",undefined);console.log("ok poursuite")}catch(e){console.log("ERREUR poursuite",e.message)}}else console.log("pas d'evenement")
try{const ch=()=>M.workspace.pr.CurrentCamera.pr.FieldOfView.toFixed(1);const a=ch();ev.ev.OnClientEvent.tirer("charge",pe);for(let i=0;i<30;i++)image(.033);console.log("vue pendant la charge :",a,"->",ch());ev.ev.OnClientEvent.tirer("sonne",1);for(let i=0;i<40;i++)image(.033);console.log("apres le mur :",ch())}catch(e){console.log("image",e.message.slice(0,200))}
// Départ du convoi : la camionnette rejoint l'axe de la route, monte vers la crête, puis bascule derrière.
try{const van=mk("Model","Fourgon",M.workspace);const de=new M.CF(new M.V(-17,0,-130)).mul(M.G.t.CFrame.Angles(0,-38*Math.PI/180,0));van.ecrit("WorldPivot",de);const c=mk("Part","Caisse",van);c.pr.CFrame=de;c.pr.Size=new M.V(6,5,11);c.pr.CanCollide=true;
let T0=100;M.G.t.os.clock=()=>T0;M.G.t.task.wait=d=>{T0+=d||.03;return d};M.game.GetService("RunService").lit("Heartbeat").Wait=()=>{T0+=.05};
const vu=[];const pt=van.PivotTo;van.PivotTo=function(cf){vu.push(cf.p);return pt.call(this,cf)};
ev.ev.OnClientEvent.tirer("depart",new M.T([[1,van]]),false,new M.T());
const zs=vu.map(p=>p.Z),bas=Math.min(...zs),haut=Math.max(...vu.map(p=>p.Y));const crete=vu.find(p=>p.Z<-182);
console.log("depart :",vu.length,"images, z le plus loin",bas.toFixed(0),"hauteur max",haut.toFixed(1),"x sur la route",crete&&crete.X.toFixed(2),"retour",vu.length&&vu.at(-1).Z.toFixed(0));
if(!(bas<-268&&Math.abs(haut-9)<.6&&crete&&Math.abs(crete.X)<.5))throw Error("trajet faux")}catch(e){console.log("ERREUR depart",e.message.slice(0,200),e.stack.split("\n").slice(1,7).join("|").slice(0,900))}
// Le chasseur arrivé en morceaux (Roblox n'envoie que ce qui est près) et aucun portrait : le secours joue le cri, puis le titre ; jamais plus long que ce que le serveur attend.
{const V=M.V,CF=M.CF,p=mk("Model","Cerf",M.workspace),c=mk("Model","Corps",mk("Folder","Deguisement",p));
const pose=(n,x,y,z,s)=>{const q=mk("Part",n,c);q.pr.Size=new V(...s);q.pr.CFrame=new CF(new V(x,y,z));q.pr.Position=q.pr.CFrame.p;q.pr.Transparency=0};
pose("HumanoidRootPart",0,4,0,[2,2,1]);pose("Head",0,5.66,0,[1.27,1.27,1.27]);for(const s of[-1,1]){pose("Eyes",s*.46,6.5,-.78,[.42,.24,.34]);const l=s<0?"Left":"Right";pose(l+"UpperArm",s*1.6,4.5,0,[.8,1.6,.8]);pose(l+"LowerArm",s*1.6,3.2,0,[.8,1.6,.8]);pose(l+"Hand",s*1.6,2.2,0,[.7,.6,.7])}
const UI=M.modules?.Interface;let T0=100;M.G.t.os.clock=()=>T0;M.G.t.task.wait=d=>{T0+=Math.max(d||.016,.016);return d};M.G.t.task.delay=(d,f,...a)=>f(...a);
const cams=[],E=M.Inst.prototype.ecrit;M.Inst.prototype.ecrit=function(k,v){if(this.c==="Camera"&&k==="CFrame"&&this!==M.workspace.pr.CurrentCamera)cams.push([T0,v]);return E.call(this,k,v)};
const txt=()=>g.ecran.desc().filter(x=>x.c==="TextLabel").map(x=>x.pr.Text);const vus=new Set(),W=M.G.t.task.wait;M.G.t.task.wait=d=>{for(const t of txt())vus.add(t);return W(d)};
// Le serveur du test répond comme le vrai : dès que l'écran a dit « vu », il remet debout, ou rend au hall. Sans « vu », rien ne revient et la durée dépasse.
let lui=true,vusRecus=0;const FS=M.Inst.prototype.FireServer;M.Inst.prototype.FireServer=function(q,...a){if(q==="vu"){vusRecus++;lui?g.joueur.SetAttribute("Statut","actif"):g.joueur.SetAttribute("EnPartie",false)}return FS.call(this,q,...a)};
try{for(const debout of[true,false])for(let k=0;k<6;k++){lui=debout;g.joueur.SetAttribute("EnPartie",true);cams.length=0;const t=T0;M.hooks.choix=0;g.joueur.SetAttribute("Statut",debout?"choix":"attrape");ev.ev.OnClientEvent.tirer("attrape",p,debout,["tete","lancer","devore"][k%3]);const duree=T0-t,yeux=new V(0,6.5,-.78),pres=Math.min(...cams.map(([,q])=>Math.hypot(q.p.X-yeux.X,q.p.Y-yeux.Y,q.p.Z-yeux.Z)));
 if(!(duree>2.5&&duree<9)) /* le cri, le noir, la voix ; puis la partie, ou la vue des autres */throw Error("durée "+duree.toFixed(2));if(k===5)console.log("ok jumpscare de secours",debout?"se relève":"éliminé",duree.toFixed(2)+" s")}
 M.Inst.prototype.FireServer=FS;g.joueur.SetAttribute("EnPartie",true);if(vusRecus!==12)throw Error("« vu » reçu "+vusRecus+" fois sur 12");
 if([...vus].some(x=>/IL T'A EU|ÉLIMINÉ|VICTOIRE|DÉFAITE/.test(x)))throw Error("un écran de fin est revenu : "+[...vus].filter(x=>/EU|IN|VIC/.test(x)));
 M.G.t.task.delay=()=>{};ev.ev.OnClientEvent.tirer("mort",new V(0,4,-20),"Sneak","cerf",undefined,p,undefined);
 for(const d of[{titre:"Pris à 12 s de la fin",gagne:false,butin:"Butin : $90",surnom:"Roi du butin ($90)",gains:40,camp:"cerf",fete:false},{titre:"Tu as tenu",gagne:true,butin:"Butin : $90",gains:140,camp:"raton",nuits:2,record:2,meilleur:90,battu:true,fete:true}])ev.ev.OnClientEvent.tirer("resultat",new M.T(Object.entries(d)));
 const R=g.ecran.FindFirstChild("Resultat");if(!R||!R.desc().some(x=>x.pr.Text==="Tu as tenu")||!R.desc().some(x=>x.pr.Text==="Record : $90"))throw Error("résultat absent");if(R.desc().some(x=>x.c==="TextButton"||x.pr.Modal))throw Error("le résultat bloque l'écran");console.log("ok résultat")}catch(e){console.log("ERREUR jumpscare",e.message.slice(0,300),e.stack.split("\n").slice(1,5).join("|").slice(0,500));process.exitCode=1}}

// S'agripper : de vrais blocs, un vrai lancer de rayon, et la montée jouée image par image.
{const V=M.V,j=g.joueur,E=M.G.t.Enum,u=M.game.GetService("UserInputService"),p=new M.Inst("Model"),h=new M.Inst("Part"),hu=new M.Inst("Humanoid"),avant=M.workspace.Raycast;let blocs=[],t=5000;M.G.t.os.clock=()=>t;
 h.pr.Name="HumanoidRootPart";h.pr.Size=new V(2,2,1);h.pr.Anchored=false;h.ecrit("Parent",p);hu.pr.HipHeight=2;hu.pr.RigType=E.HumanoidRigType.R15;hu.ecrit("Parent",p);p.ecrit("Parent",M.workspace);j.ecrit("Character",p);M.workspace.pr.Gravity=196.2;
 const rayon=(o,d)=>{let mieux=null;for(const b of blocs){let a=0,z=1,n=null,hors=false;for(const[k,i]of[["X",0],["Y",1],["Z",2]]){const x=o[k],v=d[k];if(Math.abs(v)<1e-9){if(x<b[0][i]||x>b[1][i])hors=true;continue}let q=(b[0][i]-x)/v,r=(b[1][i]-x)/v,s=-1;if(q>r)[q,r,s]=[r,q,1];if(q>a){a=q;n=[k,s]}z=Math.min(z,r)}
   if(!hors&&n&&a<=z&&(!mieux||a<mieux.a))mieux={a,n}}if(!mieux)return;const q=o.add(d.mul(mieux.a)),w={X:0,Y:0,Z:0};w[mieux.n[0]]=mieux.n[1];return new M.T([["Position",q],["Normal",new V(w.X,w.Y,w.Z)]])};
 M.workspace.Raycast=rayon;for(const[k,v]of[["EnPartie",true],["Role","intrus"],["Statut","actif"],["Cache",undefined]])j.SetAttribute(k,v);
 // Saute au pied d'un mur de hauteur H, saut de hauteur `saut` : rend la hauteur des pieds à l'arrivée au-dessus du mur, ou rien.
 const sauter=(H,griffes,plafond,saut=7.2)=>{t+=10;blocs=[[[-50,-1,-50],[50,0,50]],[[-4,0,-6],[4,H,-2]]];if(plafond)blocs.push([[-50,plafond,-50],[50,plafond+1,50]]);j.SetAttribute("Griffes",griffes);let y=3,z=-.6,vy=Math.sqrt(2*196.2*saut),vz=0,monte=0;hu.pr.MoveDirection=new V(0,0,-1);hu.pr.FloorMaterial=E.Material.Air;
  for(let i=0;i<120;i++){t+=1/60;y+=vy/60;vy-=196.2/60;z+=(y-3<H?0:-14)/60;if(y-3<H)z=Math.max(z,-1.4);if(y-3>=H&&z<-2.6)return{pieds:y-3,monte};if(y<=3)return{monte};
   h.pr.CFrame=new M.CF(new V(0,y,z));h.pr.Position=h.pr.CFrame.p;h.pr.AssemblyLinearVelocity=new V(0,vy,0);u.lit("JumpRequest").tirer();const v=h.pr.AssemblyLinearVelocity.Y;if(v>vy+1){vy=v;monte++}}return{monte}};
 const veut=(nom,r,oui,elans)=>{if((r.pieds!==undefined)!==oui||elans!==undefined&&r.monte!==elans)throw Error(nom+" : "+JSON.stringify(r))};
 try{veut("table, sans s'agripper",sauter(4,0),true,0);veut("meuble de 7,8",sauter(7.8,0),true,1);veut("trop haut sans griffes",sauter(9.5,0),false,0);veut("trois griffes",sauter(9.5,2.1),true,1);veut("trop haut quand même",sauter(11,2.1),false,0);veut("pas la place au-dessus",sauter(7.8,0,10.5),false,0);
  j.SetAttribute("Statut","cage");veut("en cage",sauter(7.8,2.1),false,0);j.SetAttribute("Statut","actif");j.SetAttribute("Role","intrus");console.log("ok s'agripper")}catch(e){console.log("ERREUR s'agripper",e.message.slice(0,300));process.exitCode=1}
 M.workspace.Raycast=avant;j.SetAttribute("Griffes",undefined)}

// La caméra panique quand le cerf est là, se calme quand il s'éloigne, et ne bouge pas avec « Doux ».
{const j=g.joueur,c=new M.Inst("Model"),q=new M.Inst("Part"),hu=new M.Inst("Humanoid");q.pr.Name="HumanoidRootPart";q.pr.CFrame=new M.CF(new M.V(0,4,0));q.pr.AssemblyLinearVelocity=new M.V(0,0,0);q.ecrit("Parent",c);hu.ecrit("Parent",c);j.ecrit("Character",c);
 const cam=M.workspace.pr.CurrentCamera;cam.pr.CameraType=M.G.t.Enum.CameraType.Custom;const os=M.G.t.os.t||M.G.t.os;let t=100;os.clock=()=>t;const UI=M.RS.FindFirstChild("Interface");
 const joue=d=>{j.SetAttribute("Danger",d);let max=0;for(let k=0;k<90;k++){t+=1/60;cam.pr.CFrame=new M.CF(new M.V(0,5,0));image(1/60);const v=cam.pr.CFrame.LookVector;if(k>60)max=Math.max(max,Math.hypot(v.X,v.Y))}return max};
 j.SetAttribute("Role","intrus");j.SetAttribute("EnPartie",true);const pres=joue(.3),loin=(joue(1),joue(1));console.log("panique : près",pres.toFixed(4),"loin",loin.toFixed(4));if(!(pres>.008&&pres<.06)||loin>.001)throw Error("panique")}
