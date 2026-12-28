// Les taches de sang (Economie.sang) : chaque goutte posée sur un vrai sol, jamais dans le vide, sur une boîte invisible ou sur du butin.
import*as M from"./monde.mjs";import fs from"fs";
const V=M.V,blocs=[];let ko=0;const dire=(b,t)=>{if(!b)ko++;console.log(b?"ok":"<<< RATE",t)};
const bloc=(nom,x,y,z,l,h,p,o={})=>{const q=new M.Inst("Part");q.pr.Name=nom;q.pr.Size=new V(l,h,p);q.pr.Position=new V(x,y-h/2,z);q.pr.Transparency=o.tr??0;q.pr.Anchored=true;q.ecrit("Parent",M.workspace);q.haut=y;blocs.push(q);return q}; // y : le dessus

M.Inst.prototype.Raycast=function(o,d,f){let r;for(const q of blocs){const p=q.pr.Position,s=q.pr.Size;if(f?.exclus?.has(q)||Math.abs(o.X-p.X)>s.X/2||Math.abs(o.Z-p.Z)>s.Z/2||q.haut>o.Y||q.haut<o.Y+d.Y)continue;if(!r||q.haut>r.h)r=new M.T([["Instance",q],["Position",new V(o.X,q.haut,o.Z)],["Normal",new V(0,1,0)]]),r.h=q.haut}return r};
const src=fs.readFileSync(M.D+"Economie.luau","utf8"),i=src.indexOf("	function E.sang("),j=src.indexOf("\n	return E\nend",i);
const G=[];M.G.sangPose=(l,h,cf,c)=>{G.push({l,h,p:cf.p,r:cf.r})};
const sang=M.charger("Sang2",`local E, o = {}, { rgb = Color3.fromRGB }
local CONFIG = { rayon = RaycastParams.new }
${src.slice(i,j)}
return E.sang`)[0];
const essai=(x,y,z,a)=>{G.length=0;sang(new V(x,y,z),a,M.G.sangPose);return G},sous=(x,z)=>Math.max(-99,...blocs.filter(q=>q.pr.Transparency<.9&&q.pr.Name!=="Morceau"&&Math.abs(x-q.pr.Position.X)<=q.pr.Size.X/2&&Math.abs(z-q.pr.Position.Z)<=q.pr.Size.Z/2).map(q=>q.haut));
const flotte=()=>G.filter(g=>{const c=g.r[0],s=g.r[2];return[[0,0],[.42,0],[-.42,0],[0,.42],[0,-.42]].some(([a,b])=>{const x=g.p.X+a*g.l*c+b*g.h*s,z=g.p.Z-a*g.l*s+b*g.h*c,e=g.p.Y-sous(x,z);return e<0||e>.15})}).length;
bloc("Sol",0,1,0,40,1,40);bloc("Rue",50,0,0,60,1,40);
essai(0,4,0,1.5);dire(G.length>=30&&!flotte(),`sol plat : ${G.length} gouttes, aucune en l'air`);
essai(19,4,0,1.5);dire(G.length>0&&!flotte(),`bord d'une marche : ${G.length} gouttes, ${flotte()} en l'air`);
essai(45,3,0,.8);dire(G.length>=30&&G.every(g=>g.p.Y<.2),"dans la rue, un cran plus bas : au sol");
bloc("Meuble",0,4,0,6,3,6,{tr:1});essai(0,6,0,.8);dire(G.length>0&&G.every(g=>g.p.Y<1.2),"boîte invisible d'un meuble : le sang est au sol");
const m=bloc("Morceau",-10,1.6,0,4,.6,4);essai(-10,4,0,.8);dire(G.every(g=>g.p.Y<1.2),"jamais sur du butin");
for(let k=0;k<12;k++)bloc("Marche",-10.5+k,1+k*.8,15,1,.8,5);essai(-5,9,15,1.5);dire(!flotte(),`escalier : ${G.length} gouttes, ${flotte()} en l'air`);
essai(200,4,0,1.5);dire(G.length===0,"au-dessus du vide : rien");
console.log(ko?ko+" ECART(S)":"TOUT BON : sang");process.exit(ko?1:0);
