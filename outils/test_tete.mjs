// La tête de l'avatar du joueur sur le corps en combinaison, et les expressions. Écrit ecrans/S_tete.json.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");const V=M.V,CF=M.CF,E=M.G.t.Enum;let ko=0;const dire=(b,t)=>{if(!b)ko++;console.log(b?"ok":"<<< RATE",t)};
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
const mk=(c,n,p,o={})=>{const x=new M.Inst(c);x.pr.Name=n;Object.assign(x.pr,o);x.ecrit("Parent",p);return x},P=(...a)=>new CF(new V(...a));
let neuf=false,rate=0;
M.Inst.prototype.GetHumanoidDescriptionFromUserIdAsync=function(){if(rate-->0)throw Error("HTTP 429");return mk("HumanoidDescription","D",undefined,{HeadScale:.95,HeadColor:new M.Col(.8,.6,.45)})};
M.Inst.prototype.CreateHumanoidModelFromDescriptionAsync=(d,r)=>{if(r!==E.HumanoidRigType.R15||d.pr.HeadScale!==1)throw Error("mauvaise tête");
 const m=mk("Model","Avatar"),part=(n,t)=>mk("MeshPart",n,m,{Size:new V(...t),CFrame:P(4,9,2),Transparency:0,Color:new M.Col(1,1,1)}),T=part("Head",[1.2,1.2,1.2]),U=part("UpperTorso",[2,1.6,1]);mk("Motor6D","Neck",T,{Part0:U,Part1:T,C0:P(0,.8,0),C1:P(0,-.6,0)});mk("Attachment","HatAttachment",T,{CFrame:P(0,.6,0)});
 if(neuf)mk("FaceControls","FaceControls",T);else mk("Decal","face",T,{Transparency:0});
 const acc=(n,t,sur,c0,c1,dans)=>{const a=mk("Accessory",n,m),h=mk("Part","Handle",a,{Size:new V(...t),CFrame:P(0,0,0),Transparency:0});mk("SpecialMesh","Mesh",h,{Scale:new V(1,1,1)});mk("Weld","AccessoryWeld",h,dans?{Part0:h,Part1:sur,C0:P(...c0),C1:P(...c1)}:{Part0:sur,Part1:h,C0:P(...c1),C1:P(...c0)})};
 acc("Cheveux",[1.4,.8,1.4],T,[0,-.4,0],[0,.6,0],true);acc("Lunettes",[1,.3,.3],T,[0,0,.1],[0,.1,-.5],false);acc("Perroquet",[.6,.9,.6],U,[0,-.4,0],[1,.8,0],true);return m};
M.charger("Maison",s,M.scr);
const V_=[];M.G.t.BANC=(...a)=>V_.push(...a);M.charger("Tetes",`local S = require(script.Parent:WaitForChild("Hub")).survivants local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue"))
require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).TeteAvatar = true BANC(function(j) return S.demander(j) end, function(c, j) S.coiffer(c, j) end, function(c, n) C.grimacer(c, n) end, function(j) S.oublier(j) end)`,M.scr);
const[demander,coiffer,grimacer,oublier]=V_,un=x=>x?.a?x.a[0]:Array.isArray(x)?x[0]:x,neufCorps=()=>M.RS.FindFirstChild("PortraitsPasChezMoi").FindFirstChild("raton1").Clone();
const D=c=>c.FindFirstChild("Details").ch,vis=c=>D(c).filter(x=>x.GetAttribute("Zone")==="Visage"&&(x.pr.Transparency??0)<1).map(x=>x.pr.Name).join();
const joueur=(n,id)=>{const j=new M.Inst("Player");j.pr.Name=n;j.pr.UserId=id;j.ecrit("Parent",M.game.GetService("Players"));return j};
{const c=neufCorps();for(const n of["Calme","Clin","Surprise","Peur","Effroi","Souffle","Content","Douleur","RegardG","RegardD","PeurClin","Tremble","Cri","Soulage","Effort"]){grimacer(c,n);dire(vis(c)===""&&D(c).some(p=>p.GetAttribute("Zone")==="Capuchon"&&(p.pr.Transparency??0)<1),"copain de l'ordinateur, sous sa capuche : "+n)}
 for(const p of D(c))if(p.GetAttribute("Zone")==="Visage")p.SetAttribute("Avant",0);grimacer(c,"Effroi");dire(vis(c)==="","caché par le serveur : aucun visage ne flotte");for(const p of D(c))p.SetAttribute("Avant",undefined);grimacer(c,"Peur");dire(vis(c)==="","remontré : toujours la visière")}
for(neuf of[false,true]){const quoi=neuf?"tête animable":"tête classique",j=joueur(neuf?"Bob":"Ana",neuf?2:1);rate=neuf?0:1;dire(un(demander(j))===true,quoi+" : arrivée"+(neuf?"":", après un refus de Roblox"));
 const c=neufCorps(),avant=D(c).filter(x=>x.GetAttribute("Zone")==="Veste").length;coiffer(c,j);const t=D(c).find(x=>x.pr.Name==="TeteAvatar"),p=D(c).filter(x=>x.pr.Name==="PorteTete"),k=.9/1.2,R=c.FindFirstChild("HumanoidRootPart").pr.CFrame,de=x=>R.Inverse().mul(x.pr.CFrame).p;
 dire(t&&Math.abs(t.pr.Size.Y-.9)<.01&&Math.abs(de(t).Y-1.57-.45)<.01&&Math.abs(de(t).X)<.01,"à la bonne taille, sur le cou : "+de(t).Y.toFixed(2));dire(p.length===2,"cheveux et lunettes gardés, pas le perroquet : "+p.length);
 const o=p.map(x=>de(x).sub(de(t)));dire(o.some(q=>Math.abs(q.Y-1*k)<.01&&Math.abs(q.Z)<.01)&&o.some(q=>Math.abs(q.Y-.1*k)<.01&&Math.abs(q.Z+.6*k)<.01),"chacun à sa place, quel que soit le sens de la soudure");
 dire(!D(c).some(x=>x.GetAttribute("Tete"))&&D(c).filter(x=>x.GetAttribute("Zone")==="Veste").length===avant,"la tête sculptée est partie, la combinaison reste");
 dire([t,...p].every(x=>x.ch.filter(y=>y.c==="WeldConstraint").length===1&&x.pr.CanCollide===false&&x.pr.Anchored===false&&!x.ch.some(y=>["Weld","Motor6D","Attachment"].includes(y.c))),"soudés à la tête, rien d'autre "+[t,...p].map(x=>x.ch.map(y=>y.c+(x.pr.Anchored))).join("/"));dire(Math.abs(t.pr.Color.R-.8*186/255)<.01,"la couleur de sa peau");
 if(neuf){const f=t.ch.find(x=>x.c==="FaceControls");grimacer(c,"Effroi");dire(f.pr.JawDrop===1&&f.pr.LeftInnerBrowRaiser===1&&f.pr.RightEyeClosed===0,"elle crie");grimacer(c,"Clin");dire(f.pr.JawDrop===0&&f.pr.LeftEyeClosed===1&&f.pr.RightEyeClosed===1,"puis cligne")}else{grimacer(c,"Effroi");dire(t.ch.some(x=>x.c==="Decal"),"elle garde son visage dessiné")}
 oublier(j)}
rate=9;{const j=joueur("Cleo",3),c=neufCorps();dire(un(demander(j))===false,"Roblox ne répond pas");coiffer(c,j);dire(D(c).some(p=>p.GetAttribute("Zone")==="Capuchon"),"la capuche reste")}
console.log(ko?ko+" RATE":"TOUT BON : tete");process.exit(ko?1:0);
