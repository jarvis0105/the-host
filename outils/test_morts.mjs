// Joue chaque mise à mort (UI.MORTS) sur les vrais corps sculptés : chez la victime (après le jumpscare), chez un témoin, dans la maison. Le raton reste dans la main, la tête tient au corps, rien ne reste après ; puis le corps posé par le serveur, et la vue du chasseur.
// SERRE=1 avec IMAGES=1 : vingt-cinq instants vus par un copain, pour emmeles.py. IMAGES=1 : écrit cinq instants par mise à mort (mort_<chasseur>_<genre>_<n>.json ; mort_temoin_… : vus par un copain, de côté), à rendre avec peur.py. emmeles.py lit les mort_temoin_… et compte les triangles qui se croisent.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");const{assembler}=await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"))+"\neconomie(Economie)";let eco;M.G.t.economie=e=>{eco=e};M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);await import("./gui.mjs");
let T=100;M.G.t.os.clock=()=>T;M.G.t.task.wait=d=>{T+=Math.max(d||.033,.033);return d};M.G.t.task.delay=()=>{};
const fautes=new Set();let ici,vus={},rang=0;const Y0=1800,SEUL=process.env.SEUL;
const cam=M.workspace.pr.CurrentCamera||new M.Inst("Camera");M.workspace.pr.CurrentCamera=cam;cam.pr.CameraType="avant";cam.pr.FieldOfView=70;cam.pr.CFrame=new M.CF(new M.V(5,6,7));
const INSTANTS={gorge:[.4,.9,1.45,1.9,2.6],lancer:[.45,.62,.95,1.55,2.4],ombre:[.36,.7,1.2,1.46,2.4]};
const fini=c=>[c.p.X,c.p.Y,c.p.Z,...c.r.flat?.()||[]].every(Number.isFinite);
M.G.t.temoin=(double,c,decor,t,r)=>{const g=ici.split(" ")[1],R=r.t?r.t:r;const m=decor.ch.find(x=>x.FindFirstChild?.("Head")&&x!==double);if(!m){if(g!=="ombre")fautes.add(ici+" : le raton disparaît");if(process.env.IMAGES&&t>=INSTANTS[g][rang])photo();return}const tete=m.FindFirstChild("Head").pr.CFrame.p,buste=m.FindFirstChild("UpperTorso").pr.CFrame.p,main=double.FindFirstChild("LeftHand").pr.CFrame.p;const v=vus[ici]??={ecart:0,main:0,cache:0};
 for(const p of m.desc())if(p.pr.CFrame&&!fini(p.pr.CFrame))fautes.add(ici+" : position impossible");
 v.ecart=Math.max(v.ecart,tete.sub(buste).Magnitude);if(t>.35&&t<1.4&&g!=="ombre")v.main=Math.max(v.main,Math.min(buste.sub(main).Magnitude,tete.sub(main).Magnitude));if(t>.4&&t<1.4&&g==="ombre")v.main=Math.max(v.main,m.FindFirstChild("RightFoot").pr.CFrame.p.sub(main).Magnitude);{const L=m.desc().filter(x=>x.pr.CFrame&&x.pr.Size&&(x.pr.Transparency??0)<.9);v.cache=L.filter(x=>x.pr.LocalTransparencyModifier===1).length/L.length;v.reste=[...new Set(L.filter(x=>x.pr.LocalTransparencyModifier!==1).map(x=>x.pr.Name+x.c))].join(' ')}
 if(process.env.IMAGES&&t>=INSTANTS[g][rang])photo();function photo(){const n=`mort_${ici.replace(" ","_")}_${++rang}`,o=[],f=c.pr.CFrame,A=f.LookVector,h=Math.tan(c.pr.FieldOfView*Math.PI/360);
  for(const p of decor.desc())if(p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9&&(p.pr.LocalTransparencyModifier??0)<.9)o.push({n:p.pr.Name,g:p.pr.Maille,s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[p.pr.CFrame.p.X,p.pr.CFrame.p.Y-Y0,p.pr.CFrame.p.Z],r:p.pr.CFrame.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:p.pr.Shape?.Name||"Block",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0});
  const feux=decor.desc().filter(l=>/Light$/.test(l.c)&&l.pr.Enabled!==false&&l.pr.Brightness>0&&l.par.pr.Name==="Couloir").map(l=>{const q=l.par.pr.CFrame,k=q.LookVector;return[l.c,[q.p.X,q.p.Y-Y0,q.p.Z],[k.X,k.Y,k.Z],l.pr.Brightness,l.pr.Range,l.pr.Angle||0,[l.pr.Color.R,l.pr.Color.G,l.pr.Color.B]]});
  const image=M.services.Lighting.ch.find(x=>x.c==="ColorCorrectionEffect"&&x.pr.Name==="Peur");
  fs.writeFileSync(n+"_decor.json",JSON.stringify(o));const vue=f.p.sub(new M.V(0,Y0,0)),vers=vue.add(A.mul(10));
  fs.writeFileSync(n+".json",JSON.stringify({fichiers:[n+"_decor.json"],taille:[640,360],oeil:[vue.X,vue.Y,vue.Z],vise:[vers.X,vers.Y,vers.Z],roulis:0,focale:36/(2*h*16/9),ambiante:.02,expo:.5,ciel:[[0,0,0],[0,0,0]],spots:feux,flou:0,image:{echo:0,sat:image.pr.Saturation,contraste:image.pr.Contrast,teinte:[image.pr.TintColor.R,image.pr.TintColor.G,image.pr.TintColor.B],flou:0}}))}};
Object.assign(M.services.Lighting.pr,{FogStart:0,FogEnd:500,Brightness:1});const avant=new Set(M.workspace.ch),effets=M.services.Lighting.ch.length;
M.G.t.debut=(q,g)=>{ici=q+" "+g;rang=0};M.G.t.warn=x=>{fautes.add(ici+" : "+x);console.log("RATE",ici,x)};M.G.t.seul=q=>!SEUL||SEUL.split(",").includes(q);
M.G.t.fin=(ou)=>{const v=vus[ici],g=ici.split(" ")[1];if(ou==="film"){if(!v)fautes.add(ici+" : rien ne s'est joué");else{if(v.main>2.5)fautes.add(`${ici} : le raton n'est pas dans ses mains (${v.main.toFixed(1)})`);if(v.ecart>2.6)fautes.add(`${ici} : la tête se détache ${v.ecart.toFixed(1)}`);if(v.cache>0)fautes.add(`${ici} : il disparaît`)}}
 if(M.workspace.ch.some(x=>!avant.has(x)&&x.c!=="HapticEffect")||M.services.Lighting.ch.length!==effets||cam.pr.CameraType!=="avant")fautes.add(`${ici} : il reste quelque chose (${ou})`);console.log("ok",ici,ou,v?`main ${v.main.toFixed(1)}, tête ${v.ecart.toFixed(1)}, caché ${v.cache.toFixed(2)}`:"")};
M.charger("Morts",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local G = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
UI.temoinMort = temoin
local ratons, n = { "raton1" }, 0
for _, qui in { "cerf", "bouffon", "creature" } do
	local faits = {}
	for _, genre in CONFIG.Mises[qui] do
		if not faits[genre] and seul(genre) then
			faits[genre] = true
			assert(CONFIG.DureeMises[genre] == UI.MORTS[genre].monde, "durées de " .. genre)
			UI.essai, UI.secousses = "nu", true
			debut(qui, genre)
			n += 1
			local modele, proie = G:FindFirstChild(qui == "cerf" and "chasseur" or qui), G:FindFirstChild(ratons[1])
			assert(UI.jumpscare(function() end, modele:Clone(), { os = 1, grogne = 1 }, CONFIG.Frayeurs, function() end, proie, genre) == true, "la scène a raté")
			fin("film")
			local chasseur = modele:Clone()
			chasseur.Parent = game:GetService("ReplicatedStorage")
			local w = Instance.new("Folder") w.Name = "Temoin"
			UI.assister(genre, chasseur, proie) -- hors du monde : rien ne se joue, rien ne reste
			fin("ailleurs")
			chasseur.Parent = workspace
			UI.assister(genre, chasseur, proie)
			chasseur:Destroy()
			fin("témoin")
		end
	end
end`,M.scr);

// Le corps qui reste, posé par le serveur ; puis la même mise à mort par les yeux du chasseur, dans la vraie pièce (EFFETS.prise, script Client).
const ecrire=(n,racines,oeil,vise,focale,lampes)=>{const o=[];for(const q of racines)for(const p of[q,...q.desc()])if(p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9&&(p.pr.LocalTransparencyModifier??0)<.9){const c=p.pr.CFrame;o.push({n:p.pr.Name,q:q.pr.Name==='Lui'?'Lui':q.FindFirstChild?.('UpperTorso')?'Raton':'',g:p.pr.Maille,s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[c.p.X,c.p.Y,c.p.Z],r:c.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:p.pr.Shape?.Name||"Block",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0})}
 const mur=(s,p,c,m)=>o.push({n:"Mur",s,p,r:[1,0,0,0,1,0,0,0,1],c,f:"Block",m,tr:0,w:0});mur([60,1,60],[0,-.5,0],[.24,.17,.13],"WoodPlanks");mur([60,14,1],[0,7,-14.5],[.3,.32,.3],"Plaster");mur([1,14,60],[-12.5,7,0],[.3,.32,.3],"Plaster");
 fs.writeFileSync(n+"_decor.json",JSON.stringify(o));fs.writeFileSync(n+".json",JSON.stringify({fichiers:[n+"_decor.json"],taille:[640,360],oeil,vise,roulis:0,focale,ambiante:.16,expo:.9,ciel:[[.02,.03,.06],[.01,.01,.02]],lampes,flou:0,image:{echo:0,sat:-.05,contraste:.14,teinte:[1,.97,.92],flou:0}}))};
const leMur=new M.Inst("Part");leMur.pr.Size=new M.V(60,14,1);leMur.pr.Color=new M.Col(.3,.32,.3);
M.Inst.prototype.Raycast=function(o,d){if(d.Y<0)return{Position:new M.V(o.X,0,o.Z),Normal:new M.V(0,1,0),Distance:o.Y,Instance:M.workspace.lit("Terrain")};if(d.Z<0){const k=(-14-o.Z)/d.Z;return{Position:new M.V(o.X+d.X*k,o.Y+d.Y*k,-14),Normal:new M.V(0,0,1),Distance:k*Math.hypot(d.X,d.Z),Instance:leMur}}return undefined};
const G=M.RS.FindFirstChild("PortraitsPasChezMoi"),appeler=(f,...a)=>{const x=M.R.c(f,a,0);return Array.isArray(x)?x[0]:x?.a?x.a[0]:x};
const g2=await import("./gui.mjs"),j=g2.joueur;let image;M.CF.prototype.ToOrientation??=()=>[0,0,0];M.Inst.prototype.BindToRenderStep=()=>{};
const mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
const pe=mk("Model","Moi",M.workspace),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new M.CF(new M.V(0,3,0));hr.pr.AssemblyLinearVelocity=new M.V();j.ecrit("Character",pe);
try{M.charger("Client.client.luau")}catch(e){fautes.add("client : "+e.message.slice(0,200))}
const ev=M.RS.ch.find(x=>x.pr.Name==="PasChezMoi")?.desc().find(x=>x.pr.Name==="Effet"),UI=M.G.t.require(M.RS.FindFirstChild("Interface"));
j.SetAttribute("EnPartie",true);j.SetAttribute("Role","proprio");
// La même, vue par un copain : le chasseur dans la vraie pose, les pieds au sol, à mains nues.
let TEMOINS;M.G.t.rendre=f=>{TEMOINS=f};
M.charger("Temoins",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local INSTANTS = { ${Object.entries(INSTANTS).map(([k,v])=>k+" = {"+(process.env.SERRE?Array.from({length:25},(_,i)=>(i/10+.1).toFixed(2)):v)+"}").join(", ")} }
rendre(function(source, proie, genre, fin, parent, voir)
	local lui, M = source:Clone(), UI.MORTS[genre]
	lui.Name = "Lui"
	local arme = lui:FindFirstChild("Hache", true)
	if arme then arme:Destroy() end
	lui.Parent = parent
	local bouger, r = UI.articuler(lui), UI.proie(proie, parent)
	r.sol = 0
	for k = 1, #INSTANTS[genre] do
		local t = INSTANTS[genre][k]
		local pose, leve, ouvre = M.corps(t, { genre = lui:GetAttribute("Chasseur") })
		bouger(CFrame.new(0, 0, 0), pose, leve, 2 + 34 * ouvre)
		local y = math.huge
		for _, nom in { "LeftFoot", "RightFoot" } do
			local p = lui[nom]
			local c = p.CFrame
			y = math.min(y, p.Position.Y - (math.abs(c.RightVector.Y) * p.Size.X + math.abs(c.UpVector.Y) * p.Size.Y + math.abs(c.LookVector.Y) * p.Size.Z) / 2)
		end
		bouger(CFrame.new(0, -y, 0), pose, leve, 2 + 34 * ouvre)
		local m = UI.prises(lui)
		m.fin = UI.reste(fin)
		UI.executer(genre, t, r, m)
		voir(k, t)
	end
end)`,M.scr);
for(const qui of["cerf","bouffon","creature"])for(const genre of["gorge","lancer","ombre"]){M.R.zero();if(SEUL&&!SEUL.split(",").includes(genre))continue;
 const hp={pr:hr.pr,lit:k=>hr.lit(k)},fin=appeler(eco.get("chute"),genre,hr),proie=G.FindFirstChild("raton1"),dos=mk("Folder","Restes",M.workspace);
 const mort=appeler(eco.get("coucher"),proie.Clone(),fin,dos);
 // il touche le sol, il ne s'y enfonce pas, il ne flotte pas
 const bas=Math.min(...mort.ch.filter(p=>p.pr.Size&&p.pr.CFrame&&p.pr.Name!=="HumanoidRootPart").map(p=>{const c=p.pr.CFrame,q=p.pr.Size;return c.p.Y-(Math.abs(c.r[3])*q.X+Math.abs(c.r[4])*q.Y+Math.abs(c.r[5])*q.Z)/2}));
 const haut=Math.max(...mort.ch.filter(p=>/Torso/.test(p.pr.Name)).map(p=>p.pr.CFrame.p.Y));
 if(bas<-.6||bas>.15||haut>1.9)fautes.add(`${qui} ${genre} : le corps ${bas.toFixed(2)}, buste à ${haut.toFixed(2)}`);
 const P=fin.get(1).p;if(process.env.IMAGES&&qui==="cerf")ecrire("mort_reste_"+genre,[dos],[P.X+3.6,3.4,P.Z+6],[P.X,.7,P.Z],30,[[[P.X-2,6,P.Z+3],420,[1,.8,.6],1]]);
 // chez un témoin : il part de sa vraie place, sans saut, et finit exactement où le serveur pose le corps ; ni lumière, ni couleur, ni noir ajoutés
 {const L=M.services.Lighting,avantL=L.ch.length,ch=G.FindFirstChild(qui==="cerf"?"chasseur":qui).Clone();ch.ecrit("Parent",M.workspace);const depart=new M.CF(new M.V(1.6,3,-3.4)),f3=fin;f3.set(3,depart);const P=[],vieux=M.G.t.task.wait;
  M.G.t.task.wait=d=>{const q=M.workspace.FindFirstChild("Proie");if(q){const c=q.ch.find(x=>x.FindFirstChild?.("UpperTorso"));if(!c)fautes.add(`${qui} ${genre} : la proie disparaît`);else P.push(c.FindFirstChild("UpperTorso").pr.CFrame.p);if(L.ch.length!==avantL||q.desc().some(x=>/Light$/.test(x.c)))fautes.add(`${qui} ${genre} : lumière ajoutée chez le témoin`)}return vieux(d)};
  appeler(UI.get("assister"),genre,ch,proie,f3);M.G.t.task.wait=vieux;ch.Destroy();const buste=mort.FindFirstChild("UpperTorso").pr.CFrame.p;
  if(!P.length)fautes.add(`${qui} ${genre} : rien chez le témoin`);else{const a=Math.hypot(P[0].X-1.6,P[0].Z+3.4),b=P[P.length-1].sub(buste).Magnitude;if(a>1)fautes.add(`${qui} ${genre} : il ne part pas de sa place (${a.toFixed(1)})`);if(b>.25)fautes.add(`${qui} ${genre} : le corps saute à la fin (${b.toFixed(2)})`)}}
 dos.Destroy();
 {const w=mk("Folder","Temoins",M.workspace);appeler(TEMOINS,G.FindFirstChild(qui==="cerf"?"chasseur":qui),proie,genre,fin,w,(k,t)=>{const m=w.ch.find(x=>x.pr.Name!=="Lui"&&x.FindFirstChild?.("Head"));for(const p of w.desc())if(p.pr.CFrame&&!fini(p.pr.CFrame))fautes.add(`${qui} ${genre} : position impossible, vu par un copain`);
  if(process.env.IMAGES)ecrire(`mort_temoin_${qui}_${genre}_${k}`,w.ch.slice(),[14,5,4],[0,3.7,-2.6],32,[[[3,8,-1],1100,[1,.8,.56],1],[[-6,7,5],160,[.5,.62,1],1]],w)});w.Destroy()}
 pe.FindFirstChild("Deguisement")?.Destroy();const de=mk("Model","Deguisement",pe),co=G.FindFirstChild(qui==="cerf"?"chasseur":qui).Clone();co.pr.Name="Corps";co.ecrit("Parent",de);
 cam.pr.CameraType="avant";cam.pr.CFrame=new M.CF(new M.V(0,5.4,0));cam.pr.FieldOfView=70;let k=0,vues=0,loin=0;
 UI.set("temoinPrise",(c,monde,t,r)=>{const T_=r.t?r.t:r;vues++;const m=monde.ch.find(x=>x.pr.Name!==co.pr.Name&&x.FindFirstChild?.("UpperTorso"));if(t<1.2&&m){const b=m.FindFirstChild("UpperTorso").pr.CFrame.p.sub(c.pr.CFrame.p);loin=Math.max(loin,b.Magnitude)}
  for(const p of monde.desc())if(p.pr.CFrame&&!fini(p.pr.CFrame))fautes.add(`${qui} ${genre} : position impossible, vue du chasseur`);
  if(process.env.IMAGES&&t>=INSTANTS[genre][k]){const f=c.pr.CFrame,A=f.p.add(f.LookVector.mul(10)),h=Math.tan(c.pr.FieldOfView*Math.PI/360);ecrire(`mort_prise_${qui}_${genre}_${++k}`,[monde],[f.p.X,f.p.Y,f.p.Z],[A.X,A.Y,A.Z],36/(2*h*16/9),[[[.6,6.3,.2],160,[1,.84,.7],.6],[[4,9,-6],420,[1,.78,.52],1]])}});
 try{ev.ev.OnClientEvent.tirer("prise",proie,genre,"Ana : PRIS",fin)}catch(e){fautes.add(`${qui} ${genre} vue du chasseur : ${e.message.slice(0,160)}`)}
 if(!vues)fautes.add(`${qui} ${genre} : le chasseur ne voit rien`);if(loin>(genre==="ombre"?9.8:8))fautes.add(`${qui} ${genre} : trop loin de ses yeux (${loin.toFixed(1)})`);
 if(M.workspace.FindFirstChild("Prise")||cam.pr.CameraType!=="avant")fautes.add(`${qui} ${genre} : la caméra ou les bras restent`);console.log("ok",qui,genre,"corps posé, vu par le chasseur :",vues,"images, à",loin.toFixed(1),"studs")}
for(const x of fautes)console.log("RATE",x);console.log(fautes.size||!Object.keys(vus).length?"RATE":"TOUT BON : mises à mort");process.exit(fautes.size||!Object.keys(vus).length?1:0)
