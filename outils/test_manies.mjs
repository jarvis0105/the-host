// test_manies.mjs : ce que font les chasseurs à l'arrêt (CONFIG.guetter). Trois manies chacun, pieds au sol, sans à-coup sauf exprès, coupées dès qu'il voit quelqu'un ou en Embuscade. SCULPTURES=1 QUI=cerf|bouffon|creature. Écrit manies_<qui>.json pour poses.py.
process.env.SANS_TICS="1";
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));const Q=process.env.QUI||"cerf",R=null;
s+=`\ndo local p = Instance.new("Model") p.Name, p.Parent = "Moi", workspace local d = Instance.new("Folder") d.Name, d.Parent = "Deguisement", p local c = creerCorps("${R?"intrus":"proprio"}", ${R?`"${R}"`:1}, {}, nil, ${R?"nil":`"${Q}"`}) c.Parent = d end\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);const g=await import("./gui.mjs");
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const pe=M.workspace.FindFirstChild("Moi"),hr=mk("Part","HumanoidRootPart",pe),V=M.V;hr.pr.CFrame=new M.CF(new V(0,4,0));hr.pr.Size=new V(2,2,1);hr.pr.AssemblyLinearVelocity=new V();hr.pr.Anchored=false;g.joueur.ecrit("Character",pe);M.workspace.pr.CurrentCamera.pr.FieldOfView=70;M.Inst.prototype.BindToRenderStep=()=>{};
M.charger("Client.client.luau");g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role",R?"intrus":"proprio");let T=1000;M.G.t.os.clock=()=>T;
const RS=M.game.GetService("RunService"),corps=pe.FindFirstChild("Deguisement").ch[0];corps.pr.Name="Corps";
const tic=d=>{T+=d;RS.pr.Heartbeat?.tirer(d);RS.ev?.Heartbeat?.tirer(d);for(const x of corps.desc())if(x.c==="AnimationConstraint")x.pr.Transform??=new M.CF();(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(d)};
const sortie=(l,x,p,cx)=>l.push({n:x.pr.Name,g:x.pr.Maille,s:[x.pr.Size.X,x.pr.Size.Y,x.pr.Size.Z],p:[p.p.X,p.p.Y,p.p.Z],r:p.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name!=="Block"&&x.pr.Shape?.Name||"Block",m:x.pr.Name==="Eyes"?"Neon":"",tr:x.pr.Transparency||0,w:0,cx});
let faux=0;const dire=(ok,m)=>{console.log(ok?"ok":"<<< ECART",m);if(!ok){faux++;process.exitCode=1}};
const L=()=>assembler(corps,new M.CF(new V(0,60,0))),pied=l=>Math.min(...l.filter(([x])=>/^(Left|Right)Foot$/.test(x.pr.Name)).map(([,c])=>c.p.Y));
const noms=["Waist","Neck","LeftShoulder","RightShoulder"],liens=noms.map(n=>corps.desc().find(x=>x.c==="AnimationConstraint"&&x.pr.Name===n)),pose=()=>liens.map(l=>l.pr.Transform.r),loin=(a,b)=>Math.max(...a.map((r,i)=>Math.acos(Math.max(-1,Math.min(1,(r.reduce((s,v,j)=>s+v*b[i][j],0)-1)/2)))*57.3));
for(let k=0;k<30;k++)tic(1/30);const sol=pied(L()),calme=pose();const out=[],amp=[0,0,0];let bouge=0,rang=0;
for(let k=0;k<22.5*30;k++){tic(1/30);const d=k/30-.2,i=Math.floor(d/7.4),x=d-i*7.4;if(i>=0&&i<3){amp[i]=Math.max(amp[i],loin(pose(),calme));bouge=Math.max(bouge,Math.abs(pied(L())-sol));if([1.2,2.4,3.9].some(q=>Math.abs(x-q)<1/60)){const cx=rang++*7;for(const[p,c]of assembler(corps,new M.CF(new V(cx,60,0)))){sortie(out,p,c,cx)}}}}
fs.writeFileSync(`manies_${Q}.json`,JSON.stringify(out));
dire(amp.every(a=>a>18),`${Q} : trois manies, ${amp.map(a=>a.toFixed(0)+"°").join(", ")}`);dire(bouge<.25,`${Q} : ses pieds ne bougent pas (${bouge.toFixed(2)})`);
g.joueur.SetAttribute("Embuscade",true);for(let k=0;k<30;k++)tic(1/30);const corpsSeul=()=>pose().filter((_,i)=>i!==1),fige=corpsSeul();let m=0;for(let k=0;k<240;k++){tic(1/30);m=Math.max(m,loin(corpsSeul(),fige))}dire(m<14,`${Q} : aucune manie en Embuscade, il ne fait que respirer (${m.toFixed(0)}°)`);
console.log(faux?"ECART":"TOUT BON : manies");process.exit();
