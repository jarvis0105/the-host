// test_skins.mjs : ce que le créateur apporte par numéro. Un corps entier à une autre échelle, un chapeau en deux pièces, un numéro mort : à la bonne taille, à la bonne place, sans aucun script, et jamais un joueur sans corps.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);const V=M.V;
const vrai=M.Inst.prototype.LoadAsset,P=JSON.parse(fs.readFileSync(M.D+"modeles/monstres/survivant.json")).pieces.filter(p=>/_Corps$/.test(p.n)),k=.4;
const piece=(m,n,c,t)=>{const p=new M.Inst("MeshPart");p.pr.Name=n;p.pr.Size=new V(...t);p.pr.CFrame=new M.CF(new V(...c));p.pr.Transparency=0;p.pr.Maille="essai/"+n;const x=new M.Inst("Script");x.pr.Name="Virus";x.ecrit("Parent",p);p.ecrit("Parent",m);return p};
M.Inst.prototype.LoadAsset=function(n){if(n===9001){const m=new M.Inst("Model");for(const p of P)piece(m,p.n.split("_")[0],p.c.map((v,i)=>v*k+[7,3,-2][i]),p.t.map(v=>v*k));return m}
 if(n===9002){const m=new M.Inst("Model");piece(m,"Handle",[50,9,1],[2,.2,2]);piece(m,"Haut",[50,9.6,1],[1,1,1]);return m}
 if(n===9003)throw Error("403");return vrai.call(this,n)};
const Z={};M.G.t.voila=(c,f,sk)=>{Z.c=c;Z.f=f;if(sk)M.G.t.lesSurvivants=sk};
M.charger("Maison",s.replace("DEHORS.survivants.habiller(MODELES, Catalogue)",`Catalogue.SKINS.Voyou.corps = 9001
Catalogue.SKINS.DocteurPeste.accessoires = { { id = 9002, os = "Head", place = CFrame.new(0, 0.5, 0), taille = 0.5, sorte = "cuir", remplace = "Chapeau" } }
Catalogue.SKINS.Furtif.corps = 9003
Catalogue.SKINS.Operateur.accessoires = { { id = 9003, os = "Head", remplace = "Casque" } }
DEHORS.survivants.habiller(MODELES, Catalogue)`)+`\nvoila(nil, nil, DEHORS.survivants) do local c = creerCorps("intrus", "Brain", {}) c.Parent = workspace voila(c, function(id) Catalogue.combiner(c, Catalogue.ParId[id].tons) end) end\n`,M.scr);
let faux=0;const dire=(ok,m)=>{console.log(ok?"ok":"<<< ECART",m);if(!ok){faux++;process.exitCode=1}};
const SK=M.RS.FindFirstChild("Skins"),d=(n,x)=>SK.FindFirstChild(n).FindFirstChild(x).ch,vus=()=>Z.c.FindFirstChild("Details").ch.filter(p=>(p.pr.Transparency??0)<1);
dire(!SK.desc().some(x=>/Script/.test(x.c)),"aucun script importé");
{const l=d("Voyou","Corps");dire(l.length===P.length,"un corps entier : "+l.length+" pièces");Z.f("combi_voyou");const v=vus().filter(p=>p.GetAttribute("Tenue")),r=Z.c.FindFirstChild("HumanoidRootPart").pr.CFrame;const H=v.map(p=>{const q=r.Inverse().mul(p.pr.CFrame).p;return[q.Y-p.pr.Size.Y/2,q.Y+p.pr.Size.Y/2]});const b=Math.min(...H.map(x=>x[0])),h=Math.max(...H.map(x=>x[1]));dire(Math.abs(b+3)<.02&&Math.abs(h-b-5.2)<.02,`les pieds au sol, ${(h-b).toFixed(2)} studs de haut`);
 dire(v.every(p=>{const w=p.FindFirstChildOfClass("WeldConstraint");return w&&w.pr.Part0.pr.Name===p.GetAttribute("Os")}),"chaque pièce sur son membre")}
{Z.f("combi_peste");const a=vus().filter(p=>p.pr.Name==="Accessoire1"),t=Z.c.FindFirstChild("Head").pr.CFrame;dire(a.length===2&&!vus().some(p=>p.pr.Name==="Chapeau"),"le chapeau apporté remplace le nôtre");const y=a.map(p=>t.Inverse().mul(p.pr.CFrame).p.Y).sort((x,z)=>x-z);dire(Math.abs(y[0]-.5)<.01&&Math.abs(y[1]-.8)<.01,"à sa place et à sa taille : "+y.map(v=>v.toFixed(2)));dire(a.every(p=>p.pr.Material.Name==="Leather"),"en cuir")}
Z.f("combi_rodeur");dire(vus().length>=8&&!vus().some(p=>p.GetAttribute("Tenue")),"numéro mort : le corps commun, pas un fantôme");
Z.f("combi_operateur");dire(vus().some(p=>p.pr.Name==="Casque"),"accessoire mort : l'ancien reste");
{// un modèle arrivé après le démarrage : posé quand même, et ceux du hall se rhabillent
 const tk=M.G.t.task.t||M.G.t.task,wait=tk.wait;let n=0;let res;M.G.t.donner=x=>{if(typeof x=="function")M.G.t.arrive=x;else res=x};M.G.t.arrive=()=>{};tk.wait=()=>{if(++n===3)M.G.t.arrive();return 1};
 M.charger("tard",`local S = lesSurvivants local C, n, t = { Sculptures = {} }, 0, 0 local avant = S.tard S.tard = function() t += 1 end
donner(function() C.Sculptures.tenue_peste = {} end) S.attendre(C, { "tenue_peste", false }, function() n += 1 end) donner(n .. t) S.tard = avant`);tk.wait=wait;dire(String(res)==="11","tenue arrivée en retard : posée une fois, le hall se rhabille "+res)}
console.log(faux?"ECART":"TOUT BON : les skins apportés");process.exit(process.exitCode||0);
