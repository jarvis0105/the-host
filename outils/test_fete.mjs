// Joue le film de fin (les ratons gagnent contre le cerf bot) : la vraie scène, les vrais corps, la vraie caméra. Contrôle les places et les larmes, écrit ecrans/fete_*.json et fete.txt.
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";
const P=M.Inst.prototype,CF=M.CF,V=M.V,mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`
for _, c in MODELES:GetChildren() do
	if c.Name:sub(1, 5) == "Corps" then
		c:SetAttribute("Avance", c:GetAttribute("Avance") or 0)
		c:SetAttribute("Bas", c:GetAttribute("Bas") or (c.Name == "CorpsChasseur" and 4.01 or 2.6))
	end
end
local j = eve()
etat[j] = { equipe = {}, stock = {}, passes = {} }
local perso = Instance.new("Model")
perso.Name = "Eve"
local h = creerPart({ Name = "HumanoidRootPart", Size = V(2, 2, 1), Position = V(0, 4, 0), Transparency = 1 }, perso)
h.AssemblyLinearVelocity = Vector3.zero
creerPart({ Name = "Head", Size = V(1, 1, 1), Position = V(0, 5, 0), Transparency = 1 }, perso)
local hu = Instance.new("Humanoid")
hu.Name, hu.HipHeight, hu.Parent = "Humanoid", 2, perso
perso.Parent = workspace
j.Character = perso
j:SetAttribute("Classe", "Carry")
lancerFete(function() ${process.env.CHASSEUR ? "feter({ j }, {}, j)" : "feter({ j }, {}, {}, true)"} end)
`;
const g=await import("./gui.mjs");const j=g.joueur;Object.assign(j.pr,{Name:"Eve",DisplayName:"Eve",UserId:9});M.hooks.joueurs=[];
M.Inst.prototype.SetNetworkOwner=()=>{};
const ap=mk("SpawnLocation","Depart",M.workspace);
if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const cam=M.workspace.pr.CurrentCamera;cam.pr.FieldOfView=70;P.BindToRenderStep=()=>{};
let T0=1000;const RS=M.game.GetService("RunService"),tk=M.G.t.task,erreurs=new Set(),vus=[],QUAND=[.8,2.4,4.3,5.4,6.6,7.9,9.6,10.6];
let lancer;M.G.t.lancerFete=f=>{lancer=f};
M.G.t.eve=()=>j;M.charger("Maison",s,M.scr);M.hooks.joueurs=[j];M.charger("Client.client.luau");
j.SetAttribute("EnPartie",true);
M.G.t.os.clock=()=>T0;P.GetServerTimeNow=()=>T0;
const envoi=P.FireClient;let recu;P.FireClient=function(_,nom,...a){if(nom==="fete"&&a.length>1)recu=a};
const animations=[];
const ts=M.game.GetService("TweenService"),creer0=ts.Create;P.Create=function(o,info,props){if(o===cam){const de=cam.pr.CFrame,vers=props.m.get("CFrame"),d=T0;return{Play(){animations.push(t=>{const u=Math.min((t-d)/info.t,1),k=info.doux?(1-Math.cos(u*Math.PI))/2:Math.sin(u*Math.PI/2);cam.pr.CFrame=new CF(de.p.add(vers.p.sub(de.p).mul(k)),de.Lerp(vers,k).r)})},Completed:{Once(){}}}}return creer0?creer0.call(this,o,info,props):{Play(){},Completed:{Once(){}}}};
const corps=()=>M.workspace.desc().filter(x=>x.c==="Model"&&x.GetAttribute("Role")&&x.FindFirstChild("HumanoidRootPart")&&x.FindFirstChild("HumanoidRootPart").pr.CFrame.p.Y<-200);
let debut;
function image(dt){T0+=dt;const eu=j.pr.Character?.FindFirstChild("Humanoid"),er=j.pr.Character?.FindFirstChild("HumanoidRootPart");
 // comme Roblox en première personne : le corps se tourne dans le sens de la caméra, sauf si AutoRotate est coupé
 if(debut!==undefined&&eu&&eu.pr.AutoRotate!==false){const r=cam.pr.CFrame.r;er.pr.CFrame=M.G.t.CFrame.lookAt?M.G.t.CFrame.lookAt(er.pr.CFrame.p,er.pr.CFrame.p.add(new V(-r[2],0,-r[8]))):er.pr.CFrame}
 for(const m of corps())for(const d of m.desc())if(d.c==="AnimationConstraint")d.pr.Transform=new CF();
 RS.ev?.Heartbeat?.tirer(dt);RS.pr.Heartbeat?.tirer?.(dt);(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(dt);for(const m of corps())for(const[x,q]of assembler(m))x.pr.CFrame=q;animations.at(-1)?.(T0)}
function photo(){const t=T0-debut;if(vus.length>=QUAND.length||t<QUAND[vus.length])return;
 const L=corps(),pose=new Map();for(const m of L)for(const[x,q]of assembler(m))pose.set(x,q);
 {const k=j.pr.Character.FindFirstChild("HumanoidRootPart").pr.CFrame.r;if(-k[8]<.95)erreurs.add("le joueur ne regarde pas la caméra : "+(-k[8]).toFixed(2))}
 const cerf=L.filter(m=>m.GetAttribute("Role")==="proprio");if(process.env.CHASSEUR?L.length!==1:L.length!==5||cerf.length!==1)erreurs.add(`acteurs : ${L.length}, dont ${cerf.length} cerf`);
 for(const m of L){if(m.GetAttribute("Sculpte")&&!m.GetAttribute("Chasseur")&&cerf.includes(m))continue; /* le cerf sculpté a le jarret haut : la ligne suivante mesure sa corne */const bas=Math.min(...assembler(m).filter(([x])=>/Foot$/.test(x.pr.Name)).map(([,c])=>c.p.Y))+300;if(bas<-.2||bas>1.9)erreurs.add(`pieds à ${bas.toFixed(2)} (${m.GetAttribute("Role")})`)}
 for(const m of cerf){const b=Math.min(...assembler(m).filter(([x])=>/(Foot|LowerLeg)$/.test(process.env.SCULPTURES?x.pr.Maille||"":x.pr.Name)).map(([x,c])=>c.p.Y-(Math.abs(c.r[3])*x.pr.Size.X+Math.abs(c.r[4])*x.pr.Size.Y+Math.abs(c.r[5])*x.pr.Size.Z)/2))+300-(process.env.CHASSEUR?0:.4);if(Math.abs(b)>.25)erreurs.add(`le chasseur ne touche pas le sol : ${b.toFixed(2)}`)}
 // les larmes suivent la tête posée, comme en jeu
 const l=[];
 const tout=M.workspace.desc().filter(x=>x.pr.CFrame&&x.pr.Size&&(x.pr.Transparency??0)<=.9&&x.pr.CFrame.p.Y<-200);
 for(const x of tout){const q=pose.get(x)||x.pr.CFrame,s=x.pr.Size,lu=x.ch.find(y=>/Light$/.test(y.c)&&y.c!=="SpotLight"),e=x.ch.find(y=>y.c==="SurfaceGui")?.ch.find(y=>y.c==="TextLabel");
  if(Math.abs(q.p.Z-cam.pr.CFrame.p.Z)>60||Math.abs(q.p.X-cam.pr.CFrame.p.X)>60)continue;l.push({n:x.pr.Name,g:x.pr.Maille,s:[s.X,s.Y,s.Z],p:[q.p.X,q.p.Y+300,q.p.Z],r:q.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.ch.some(y=>y.c==="SpecialMesh")?"Ball":x.pr.Shape?.Name||["Ball","Block","Cylinder"][x.forme]||"Block",m:x.pr.Name==="Eyes"?"Neon":x.pr.Material?.Name||"",tr:x.pr.Transparency??0,w:x.c==="WedgePart"?1:0,txt:e?.pr.Text,tc:e&&[e.pr.TextColor3.R,e.pr.TextColor3.G,e.pr.TextColor3.B],l:lu?[lu.pr.Range??8,lu.pr.Brightness??1,lu.pr.Color?[lu.pr.Color.R,lu.pr.Color.G,lu.pr.Color.B]:[1,1,1]]:undefined})}
 const eau=M.workspace.FindFirstChild("Larmes")?.ch.length||0;if(!process.env.CHASSEUR&&(eau<29||eau>33))erreurs.add("larmes : "+eau);
 const k=vus.length,o=cam.pr.CFrame,av=new V(-o.r[2],-o.r[5],-o.r[8]),f=p=>[p.X,p.Y+300,p.Z];fs.writeFileSync(`ecrans/fete_${k}.json`,JSON.stringify(l));vus.push({oeil:f(o.p),vise:f(o.p.add(av.mul(10)))})}
M.G.t.TweenInfo.new=(t,style,sens)=>({t,doux:sens?.Name==="InOut"});
// Le serveur envoie le film ; pendant qu'il attend, le client le joue en entier.
tk.wait=d=>{d=Math.max(d||.03,.03);if(recu){const a=recu;recu=null;debut=T0;const ev=M.RS.FindFirstChild("PasChezMoi").desc().find(x=>x.pr.Name==="Effet");ev.ev.OnClientEvent.tirer("fete",...a);return d}
 for(let r=d;r>0;r-=1/30){image(Math.min(r,1/30));if(debut!==undefined)photo()}return d};
lancer();
const reste=M.workspace.ch.filter(x=>x.HasTag?.("Statue")||x.pr.Name==="Larmes").length;
fs.writeFileSync("ecrans/fete.txt",JSON.stringify(vus));console.log("fête : vues",vus.length,"durée",(T0-debut).toFixed(1));
if(M.game.desc().concat(Object.values(M.services).flatMap(x=>x.desc())).filter(x=>x.pr.Name==="AirDeFin").length!==1)erreurs.add("la musique de fin");
if(vus.length!==QUAND.length)erreurs.add("film trop court");
for(const e of erreurs)console.log("<<<",e);if(erreurs.size)process.exitCode=1;else console.log("TOUT BON : la fête");
