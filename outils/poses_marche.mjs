// poses_marche.mjs : un corps en pleine marche, exporté pour affiche.py. QUI=cerf X=-8 Z=-60 A=3 V=9 (RATON=Brain SKIN=peste NOM=peste : un survivant) SCULPTURES=1 node poses_marche.mjs : écrit pos_cerf.json
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));const Q=process.env.QUI||"cerf",R=process.env.RATON;
s+=`\ndo local p = Instance.new("Model") p.Name, p.Parent = "Moi", workspace local d = Instance.new("Folder") d.Name, d.Parent = "Deguisement", p local c = creerCorps("${R?"intrus":"proprio"}", ${R?`"${R}"`:1}, ${process.env.SKIN?`{ combinaison = "combi_${process.env.SKIN}" }`:"{}"}, nil, ${R?"nil":`"${Q}"`}) c.Parent = d end\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);const g=await import("./gui.mjs");
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const pe=M.workspace.FindFirstChild("Moi"),hr=mk("Part","HumanoidRootPart",pe),V=M.V;hr.pr.CFrame=new M.CF(new V(0,4,0));hr.pr.Size=new V(2,2,1);hr.pr.AssemblyLinearVelocity=new V();hr.pr.Anchored=false;g.joueur.ecrit("Character",pe);M.workspace.pr.CurrentCamera.pr.FieldOfView=70;M.Inst.prototype.BindToRenderStep=()=>{};
M.charger("Client.client.luau");g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role",R?"intrus":"proprio");let T=1000;M.G.t.os.clock=()=>T;
const RS=M.game.GetService("RunService"),corps=pe.FindFirstChild("Deguisement").ch[0];corps.pr.Name="Corps";
const tic=d=>{T+=d;RS.pr.Heartbeat?.tirer(d);RS.ev?.Heartbeat?.tirer(d);for(const x of corps.desc())if(x.c==="AnimationConstraint")x.pr.Transform??=new M.CF();(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(d)};

hr.pr.AssemblyLinearVelocity=new V(0,0,-(+process.env.V||9));for(let k=0;k<+(process.env.N||131);k++)tic(1/60);
const X=+process.env.X,Z=+process.env.Z,A=+process.env.A||0,L=assembler(corps,new M.CF(new V(0,0,0)));let bas=1e9;for(const[x,c]of L)if(/(Foot|UpperLeg_Corps)$|Foot_Corps$/.test((x.pr.Maille||"").split("/")[1]||""))bas=Math.min(bas,c.p.Y-(Math.abs(c.RightVector.Y)*x.pr.Size.X+Math.abs(c.UpVector.Y)*x.pr.Size.Y+Math.abs(c.LookVector.Y)*x.pr.Size.Z)/2);
const ca=Math.cos(A),sa=Math.sin(A),Ou=new M.CF(new V(X,1-bas,Z),[ca,0,sa,0,1,0,-sa,0,ca]);for(const[x,c]of L)x.pr.CFrame=Ou.mul(c);
const garde=new Set(L.map(l=>l[0])),nom=process.env.NOM||Q;console.log(nom,M.exporter(corps,"pos_"+nom+".json",p=>garde.has(p)).length);process.exit()
