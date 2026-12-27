// test_griffes.mjs : les mains du chasseur, à chaque allure : traversent-elles ses jambes, touchent-elles le sol, quelle largeur prend-il ? QUI=cerf|bouffon|creature node test_griffes.mjs
import fs from"fs";import*as M from"./monde.mjs";import{assembler}from"./acteurs.mjs";let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));const Q=process.env.QUI||"cerf",R=process.env.RATON;
s+=`\ndo local p = Instance.new("Model") p.Name, p.Parent = "Moi", workspace local d = Instance.new("Folder") d.Name, d.Parent = "Deguisement", p local c = creerCorps("${R?"intrus":"proprio"}", ${R?`"${R}"`:1}, {}, nil, ${R?"nil":`"${Q}"`}) c.Parent = d end\n`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);const g=await import("./gui.mjs");
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};if(!M.RS.FindFirstChild("Marteau"))mk("Part","P",mk("Model","Marteau",M.RS));
const pe=M.workspace.FindFirstChild("Moi"),hr=mk("Part","HumanoidRootPart",pe),V=M.V;hr.pr.CFrame=new M.CF(new V(0,4,0));hr.pr.Size=new V(2,2,1);hr.pr.AssemblyLinearVelocity=new V();hr.pr.Anchored=false;g.joueur.ecrit("Character",pe);M.workspace.pr.CurrentCamera.pr.FieldOfView=70;M.Inst.prototype.BindToRenderStep=()=>{};
M.charger("Client.client.luau");g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role",R?"intrus":"proprio");let T=1000;M.G.t.os.clock=()=>T;
const RS=M.game.GetService("RunService"),corps=pe.FindFirstChild("Deguisement").ch[0];corps.pr.Name="Corps";
const tic=d=>{T+=d;RS.pr.Heartbeat?.tirer(d);RS.ev?.Heartbeat?.tirer(d);for(const x of corps.desc())if(x.c==="AnimationConstraint")x.pr.Transform??=new M.CF();(RS.ev?.PreSimulation||RS.pr.PreSimulation).tirer(d)};

const b=fs.readFileSync(`../modeles/monstres/${Q}.glb`),l=b.readUInt32LE(12),G=JSON.parse(b.subarray(20,20+l)),B=b.subarray(28+l);
const lire=(i,n)=>{const a=G.accessors[i],v=G.bufferViews[a.bufferView],o=(v.byteOffset||0)+(a.byteOffset||0);return Array.from({length:a.count},(_,k)=>[0,1,2].map(j=>B.readFloatLE(o+k*(v.byteStride||12)+j*4)))};
const PI={};for(const n of G.nodes)if(n.mesh!==undefined&&/Hand|Leg/.test(n.name)){const p=G.meshes[n.mesh].primitives[0].attributes,v=lire(p.POSITION),no=lire(p.NORMAL),lo=[0,1,2].map(j=>Math.min(...v.map(q=>q[j]))),hi=[0,1,2].map(j=>Math.max(...v.map(q=>q[j]))),pas=Math.ceil(v.length/(/Hand/.test(n.name)?260:500));PI[n.name]=v.map((q,k)=>[q.map((x,j)=>(x-(lo[j]+hi[j])/2)/(hi[j]-lo[j])),no[k]]).filter((_,k)=>k%pas===0)}
const placer=(c,s,L)=>L.map(([p,n])=>{const q=[-p[0]*s.X,p[1]*s.Y,-p[2]*s.Z],m=[-n[0],n[1],-n[2]],R=v=>[0,1,2].map(i=>c.r[i*3]*v[0]+c.r[i*3+1]*v[1]+c.r[i*3+2]*v[2]),w=R(q);return[[w[0]+c.p.X,w[1]+c.p.Y,w[2]+c.p.Z],R(m)]});
const etat=()=>{const L=assembler(corps,new M.CF(new V(0,0,0))),O={};let pied=1e9;for(const[x,c]of L){const n=(x.pr.Maille||"").split("/")[1];if(PI[n])O[n]=placer(c,x.pr.Size,PI[n]);if(/Foot$/.test(n||""))pied=Math.min(pied,c.p.Y-x.pr.Size.Y/2)}return[O,pied]};
let mal=0;for(const v of[0,4,8,12,18,22]){hr.pr.AssemblyLinearVelocity=new V(0,0,-v);for(let k=0;k<90;k++)tic(1/60);let dans=0,fond=0,bas=1e9,large=0,N=0;
 for(let k=0;k<150;k+=3){for(let j=0;j<3;j++)tic(1/60);const[O,sol]=etat();let pire=0;N++;
  for(const m of["LeftHand","RightHand"])for(const[p]of O[m]){bas=Math.min(bas,p[1]-sol);large=Math.max(large,Math.abs(p[0]));for(const j in O)if(/Leg/.test(j)){let d=9,s=0;for(const[q,n]of O[j]){const e=[p[0]-q[0],p[1]-q[1],p[2]-q[2]],r=e[0]*e[0]+e[1]*e[1]+e[2]*e[2];if(r<d){d=r;s=e[0]*n[0]+e[1]*n[1]+e[2]*n[2]}}if(d<.4&&s<0)pire=Math.max(pire,-s)}}
  if(pire>.12)dans++;fond=Math.max(fond,pire)}
 mal=Math.max(mal,dans/N);console.log(Q.padEnd(9),"allure",String(v).padStart(2),": main dans une jambe",(100*dans/N).toFixed(0).padStart(3)+" % du temps, jusqu'à",fond.toFixed(2),"stud ; griffes à",bas.toFixed(2),"du sol ; largeur",(2*large).toFixed(1))}
if(mal>.1){console.log("<<< ECART : une main traverse une jambe");process.exitCode=1}process.exit();
