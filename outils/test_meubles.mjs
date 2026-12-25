// Le décor sculpté du manoir (S.meubler, Salon.luau), importé comme le ferait Roblox puis posé dans une vraie maison : tout est là, au sol, dans la pièce ; et sans le lot, les cubes restent. node test_meubles.mjs
import{execFileSync as lance}from"child_process";import fs from"fs";
if(!process.env.FILS){let ko=0;for(const[m,l]of[["1","manoir"],["","manoir"],["1","chateau"],["1","backrooms"]])try{process.stdout.write(lance("node",["test_meubles.mjs"],{env:{...process.env,FILS:"1",MEUBLES:m,LIEU:l}}))}catch(e){ko=1;process.stdout.write(String(e.stdout)+String(e.stderr).slice(0,600))}process.exit(ko)}
const M=await import("./monde.mjs"),id=process.env.LIEU,avec=!!process.env.MEUBLES&&id==="manoir";let ko=0;const dit=(b,t)=>{console.log(b?"ok":"<<< ECART",id,process.env.MEUBLES?"lot en ligne":"sans le lot",":",t);if(!b)ko=1};
M.modeles();let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`\nlocal rng = Random.new(4)\nlocal mz = construireMaison(genererPlan(rng), rng)\nPartie.decharge(mz)\nPartie.lieu = "${id}" Partie.decorer("${id}", mz) Partie.alleger(mz.dossier)`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const d=M.workspace.FindFirstChild("Maison"),TT=d.desc().filter(x=>x.pr.Maille),T=TT.filter(x=>x.pr.Maille.startsWith("meubles")),n={},mur=p=>Math.abs(p.X)<43&&Math.abs(p.Z)<57;for(const x of T){const k=x.pr.Maille.split("/")[1];n[k]=(n[k]||0)+1}
// Les objets sculptés (modeles/props) : dans la maison, et dans le hall du hub.
const P3=(r)=>{const c={};for(const x of r.desc())if(/^(props|decor)\//.test(x.pr.Maille||"")){const k=x.pr.Maille.slice(6);(c[k]||=[]).push(x)}return c},pm=P3(d),ph=P3(M.workspace.FindFirstChild("Decor")),nb=o=>Object.entries(o).map(([k,v])=>k+" "+v.length).join(", ");
if(process.env.MEUBLES){
 const V={manoir:["hub_horloge","hub_malle","hub_globe","hub_lustre","manoir_chaise_bascule","plan_travail","chaise_bois","table","bureau","buffet","poele","poste_ordi","applique_bois","chevet","gueridon"],chateau:["chateau_colonne","chateau_orgue","hub_lustre","arc","balustrade","armure","ossuaire","siege","torche","lit_baldaquin","gisant","colonnette","candelabre"],backrooms:["backrooms_photocopieur","classeur","casier","table_reunion","fontaine","poste_ordi"]}[id].concat("van_corps","van_peint","van_battant");dit(V.every(k=>pm[k]),"objets du lieu : "+nb(pm));
 const tous=["props","decor"].flatMap(k=>JSON.parse(fs.readFileSync(M.D+`modeles/${k}/${k}.json`)).pieces),H=tous.map(p=>p.n).filter(k=>k.startsWith("hub_")||k==="rampe_escalier");dit(H.every(k=>ph[k]),"objets du hall : "+nb(ph));
 const L=[...Object.values(pm),...Object.values(ph)].flat();dit(L.every(x=>x.pr.CanCollide===false&&x.pr.Anchored),"aucun ne bloque");
 const hors=Object.entries(pm).filter(([k])=>!k.startsWith("van_")).flatMap(([k,v])=>v.map(x=>[k,x])).filter(([k,x])=>{const p=x.pr.CFrame.p,s=x.pr.Size;return!(p.Z<-80&&p.Y-s.Y/2>-.1)&&!(p.Y-s.Y/2>.6&&p.Y+s.Y/2<25.2)&&!(p.Y<0&&p.Y-s.Y/2>-13.2)});dit(!hors.length,"ni sous le sol ni dans le toit "+hors.slice(0,5).map(([k,x])=>k+" "+x.pr.CFrame.p.Y.toFixed(1)+" "+x.pr.Size.Y.toFixed(1)));
 const L2=d.desc().filter(x=>x.par?.pr.Name?.match(/^(Applique|Gueridon|LampePied|PosteOrdi)/)&&x.ch.some(c=>/Light$/.test(c.c)));dit(L2.every(x=>(x.pr.Transparency??0)<.5),L2.length+" flammes et écrans se voient");
 const tr=o=>Object.entries(o).reduce((t,[k,v])=>t+v.length*tous.find(p=>p.n===k).tri,0);console.log("   triangles",id,tr(pm),"hall",tr(ph));
 const ph2=M.workspace.FindFirstChild("Decor").desc().find(x=>x.pr.Name==="PhareDuPickup");const ar=d.ch.filter(x=>x.pr.Name==="Armoire"&&x.pr.Size.Y>8),co=d.ch.filter(x=>x.pr.Name==="Deco"&&x.pr.Size&&Math.abs(x.pr.Size.Y-.6)<.1&&Math.abs(Math.max(x.pr.Size.X,x.pr.Size.Z)-5.1)<.15);dit(co.every(c=>ar.some(a=>Math.hypot(a.pr.CFrame.p.X-c.pr.CFrame.p.X,a.pr.CFrame.p.Z-c.pr.CFrame.p.Z)<1.5)),"aucune armoire fantôme ("+ar.length+" vraies)");
 dit(ph2&&ph2.ch.some(x=>x.c==="SpotLight"),"le phare du pickup est resté");
}else dit(!TT.length,"aucun objet sculpté sans son lot");
if(id==="backrooms"||id==="chateau"&&process.env.MEUBLES)process.exit(ko);
if(!avec){dit(!T.length&&d.FindFirstChild(id==="manoir"?"Commode":"Commode_chateau"),"meubles en cubes");process.exit(ko)}
const lot=JSON.parse(fs.readFileSync(M.D+"modeles/meubles/meubles.json")).pieces,noms=lot.map(p=>p.n).filter(n=>!n.startsWith("Rep"));
dit(noms.every(k=>n[k]>0),"tout le lot sert : "+noms.map(k=>k+" "+(n[k]||0)).join(", "));
const tri=T.reduce((t,x)=>t+lot.find(p=>p.n===x.pr.Maille.split("/")[1]).tri,0);dit(tri<320000,tri+" triangles");
const mal=T.filter(x=>{const k=x.pr.Maille.split("/")[1],p=x.pr.CFrame.p,s=x.pr.Size;if(k==="porte")return false;if(!mur(p))return true;const bas=p.Y-s.Y/2;return!["enduit","linteau","fenetre","rideau","sol","poutre","tapis","foyer"].includes(k)&&![1,15,14.1].some(y=>Math.abs(bas-y)<.35)});
dit(!mal.length,"au sol et dans la maison "+mal.slice(0,4).map(x=>x.pr.Maille+" "+[x.pr.CFrame.p.X,x.pr.CFrame.p.Y,x.pr.CFrame.p.Z].map(v=>v.toFixed(1))));
dit(T.every(x=>x.pr.CanCollide===false),"aucune collision nouvelle");
const P=d.desc().filter(x=>x.pr.Name==="Porte"&&x.ch.some(c=>c.pr.Maille));dit(P.length>15&&P.every(p=>p.pr.CanCollide!==false&&p.pr.Transparency===1&&p.ch.some(c=>c.c==="ProximityPrompt")&&p.ch.find(c=>c.pr.Maille).pr.Anchored===false),P.length+" portes solides, leur maillage suit le battant");
const L=d.desc().filter(x=>x.par?.pr.Name?.startsWith("LampePied")&&x.pr.Name==="Ampoule");dit(L.length>0&&L.every(a=>a.ch.some(c=>/Light$/.test(c.c))),L.length+" lampes éclairent encore");process.exit(ko);
