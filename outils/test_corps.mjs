// test_corps.mjs : les combinaisons et les six tenues à leur propre corps. Chacune entière, le corps commun caché dessous, rien ne reste en changeant, et un joueur caché le reste.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
const Z={};M.G.t.voila=(c,v)=>{Z.corps=c;Z.voiler=v};M.G.t.liste=l=>{Z.liste=l};
M.charger("Maison",s+`\ndo local c = creerCorps("intrus", "Brain", {}) c.Parent = workspace voila(c, voiler) local l = {} for _, a in Catalogue.Articles do if a.slot == "combinaison" then table.insert(l, a) end end liste(l) end\n`,M.scr);
let faux=0;const dire=(ok,m)=>{if(!ok){faux++;process.exitCode=1}if(!ok||process.env.TOUT)console.log(ok?"ok":"<<< ECART",m)};
M.charger("K",`local C = require(game:GetService("ReplicatedStorage"):WaitForChild("Catalogue")) mettre = function(c, a) C.combiner(c, a.tons) end`.replace("mettre = ","local f = ")+" voila2(f)",(M.G.t.voila2=f=>{Z.mettre=f},M.scr));
const c=Z.corps,det=()=>c.FindFirstChild("Details").ch,vus=()=>det().filter(p=>(p.pr.Transparency??0)<1),at=(p,k)=>p.GetAttribute(k),tri=n=>JSON.parse(fs.readFileSync(M.D+"modeles/monstres/"+n+".json")).pieces;
const L=Z.liste.arr?Z.liste.arr():Z.liste,OS=["UpperTorso","LowerTorso","Head",..."Left Right".split(" ").flatMap(k=>["UpperArm","LowerArm","Hand","UpperLeg","LowerLeg","Foot"].map(n=>k+n))];
const poids=new Map();for(const n of["survivant","tenue_voyou","tenue_operateur","tenue_feu","tenue_peste","tenue_rodeur"])for(const p of tri(n))poids.set(n+"/"+p.n,p.tri||0);
const T=(a,i)=>a.g("tons",0).m?.get(i)??a.g("tons",0).g(i,0);const lire=(a,k)=>a.m.get(k);let tenues=0;const LOT={DocteurPeste:"peste",Furtif:"rodeur",PompierRouge:"feu",PompierBleu:"feu",Operateur:"operateur",Voyou:"voyou"};
for(const a of[...L,...[...L].reverse()]){Z.mettre(c,a);const id=lire(a,"id"),t=lire(a,"tons").arr(),v=vus(),propres=v.filter(p=>at(p,"Tenue")),n=v.map(p=>p.pr.Maille.replace(/@[a-z_]*/,""));
 const n3=n.reduce((x,k)=>x+(poids.get(k)||0),0);
 if(t[3]){tenues++;dire(propres.length===tri("tenue_"+LOT[t[3]]).filter(p=>!p.n.startsWith("Rep")).length,id+" : "+propres.length+" pièces");dire(OS.every(o=>propres.some(p=>at(p,"Os")===o)),id+" couvre tout le corps");
  dire(v.every(p=>at(p,"Tenue")||["Peau","Visage"].includes(at(p,"Zone"))),id+" : "+v.filter(p=>!at(p,"Tenue")).map(p=>p.pr.Name));dire(propres.every(p=>{const w=p.FindFirstChildOfClass("WeldConstraint");return w&&w.pr.Part0?.pr.Name===at(p,"Os")}),id+" soudée à ses os");
  dire(det().filter(p=>at(p,"Main")===0).length>=4,id+" : mains à l'écran");dire((t[3]==="PompierBleu")===propres.some(p=>/@/.test(p.pr.Maille)),id+" : teinte")}
 else{dire(!det().some(p=>at(p,"Tenue")),id+" : rien de l'ancienne tenue");dire(OS.every(o=>v.some(p=>(p.pr.Maille||"").includes("/"+o+"_"))),id+" : le corps commun est revenu")}
 dire(n3>3000&&n3<=10300,id+" : "+n3+" triangles visibles")}
const SK=M.RS.FindFirstChild("Skins");dire(SK&&Object.keys(LOT).every(k=>{const d=SK.FindFirstChild(k);return d&&["Corps","Accessoires"].every(x=>d.FindFirstChild(x))&&d.ch.some(x=>x.c==="Shirt")&&d.ch.some(x=>x.c==="Pants")}),"un dossier par skin : Corps, Accessoires, Shirt, Pants");
dire(SK.desc().filter(p=>p.pr.Size).every(p=>(p.pr.Reflectance??0)===0),"aucun reflet");
dire(tenues===12,"six tenues");
const par=id=>L.find(a=>lire(a,"id")===id);Z.voiler(c,true);dire(!vus().length,"caché : rien");Z.mettre(c,par("combi_peste"));dire(!vus().length,"il change caché : toujours rien");Z.voiler(c,false);
dire(vus().some(p=>at(p,"Tenue")==="DocteurPeste")&&vus().every(p=>at(p,"Tenue")||["Peau","Visage"].includes(at(p,"Zone"))),"il ressort en docteur");Z.voiler(c,true);Z.mettre(c,par("combi_mousse"));Z.voiler(c,false);dire(vus().length>15&&!vus().some(p=>at(p,"Tenue")),"puis en vert mousse");
console.log(faux?"ECART":"TOUT BON : les tenues");process.exit(process.exitCode||0);
