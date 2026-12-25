// Le saut et la foulée : une pose en l'air, les jambes arrêtées, l'amorti au sol, le pas à l'envers en reculant. Écrit ecrans/S_saut.json pour scenes.py.
import{M,g,fs,hr,ens,dire,assembler,tic,pieds,sortie,O,vit,fin}from"./banc.mjs";
const V=M.V,images=[];g.joueur.SetAttribute("Role","intrus");const m=ens();
const lien=n=>m.desc().find(x=>x.c==="AnimationConstraint"&&x.pr.Name===n).pr.Transform,pli=n=>Math.asin(Math.max(-1,Math.min(1,lien(n).r[7])))*57.3;
const pose=k=>{for(const[p,c]of assembler(m,O))if(!(p.pr.Transparency>.5))sortie(images,p,c,k*4.6)};
let sol={};M.Inst.prototype.Raycast=()=>sol;
vit(0);for(let i=0;i<40;i++)tic();const debout=pieds(assembler(m,O));pose(0);
vit(14);const tours=()=>{const l=[];for(let i=0;i<100;i++){tic(.01);l.push(pli("LeftHip"))}return l};let l=tours();
const pics=l=>{const m=(Math.min(...l)+Math.max(...l))/2;return l.filter((x,i)=>i&&x>=m&&l[i-1]<m).length}; /* la cuisse monte une fois par pas ; elle a un second creux, normal, quand le corps passe dessus */ dire(pics(l)>=1&&pics(l)<=3,`marche : ${pics(l)} cycles par seconde`);pose(1);
const vol=(vy,n=12)=>{hr.pr.AssemblyLinearVelocity=new V(0,vy,-14);for(let i=0;i<n;i++)tic(.02)};
sol=undefined;vol(40);const monte=pli("LeftShoulder"),h1=pli("LeftHip");tic(.02);tic(.02);dire(Math.abs(pli("LeftHip")-h1)<6,"en l'air, il ne court plus");dire(pieds(assembler(m,O))>debout+.25,"il ramasse ses pattes : "+(pieds(assembler(m,O))-debout).toFixed(2));pose(2);
vol(0);pose(3);vol(-40);dire(Math.abs(lien("LeftShoulder").r[3])>.5||Math.abs(lien("LeftShoulder").r[1])>.5,"en chute, il écarte les bras");pose(4);
sol={};vit(0);tic(.03);tic(.03);tic(.03);tic(.03);const g1=pli("LeftKnee");pose(5);for(let i=0;i<40;i++)tic();dire(Math.abs(g1)>Math.abs(pli("LeftKnee"))+12,"il amortit : genou "+g1.toFixed(0)+" puis "+pli("LeftKnee").toFixed(0));dire(Math.abs(pieds(assembler(m,O))-debout)<.05,"il se remet debout");
hr.pr.AssemblyLinearVelocity=new V(14,-9,0);for(let i=0;i<40;i++)tic();dire(Math.abs(lien("Root").r[2])>.4,"de côté, le bassin suit ; l'escalier n'est pas un saut");pose(6);
// Roblox écrase le personnage à la réception : le corps remonte d'autant, puis redescend.
vit(0);sol={};for(let i=0;i<40;i++)tic();m.SetAttribute("Bas",2.6);const base=m.FindFirstChild("HumanoidRootPart"),plancher=base.pr.CFrame.p.Y-2.6,haut=()=>pieds(assembler(m,O))-debout;
sol={Position:new V(0,plancher+.6,0)};tic();tic();dire(Math.abs(haut()-.6)<.08,"écrasé de 0,60 : les pattes remontent de "+haut().toFixed(2));
sol={Position:new V(0,plancher,0)};for(let i=0;i<40;i++)tic();dire(Math.abs(haut())<.05,"puis plus rien");
fs.writeFileSync("ecrans/S_saut.json",JSON.stringify(images));fin();
