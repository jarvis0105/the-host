// Joue chaque mise à mort (UI.MORTS) sur les vrais corps sculptés : chez la victime (après le jumpscare), chez un témoin, dans la maison. Le raton reste dans les mains, la tête quitte le corps, la colonne se voit, rien ne reste après.
// IMAGES=1 : écrit cinq instants par mise à mort (mort_<chasseur>_<genre>_<n>.json), à rendre avec peur.py.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");const{assembler}=await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);await import("./gui.mjs");
let T=100;M.G.t.os.clock=()=>T;M.G.t.task.wait=d=>{T+=Math.max(d||.033,.033);return d};M.G.t.task.delay=()=>{};
const fautes=new Set();let ici,vus={},rang=0;const Y0=1800,SEUL=process.env.SEUL;
const cam=M.workspace.pr.CurrentCamera||new M.Inst("Camera");M.workspace.pr.CurrentCamera=cam;cam.pr.CameraType="avant";cam.pr.FieldOfView=70;cam.pr.CFrame=new M.CF(new M.V(5,6,7));
const INSTANTS={tete:[.5,.8,1.02,1.35,2.2],lancer:[.3,.75,1.05,1.35,1.75],devore:[.45,.75,1,1.6,2.1]};
const fini=c=>[c.p.X,c.p.Y,c.p.Z,...c.r.flat?.()||[]].every(Number.isFinite);
M.G.t.temoin=(double,c,decor,t,r)=>{const g=ici.split(" ")[1],R=r.t?r.t:r;const m=decor.ch.find(x=>x.FindFirstChild?.("Head")&&x!==double),tete=m.FindFirstChild("Head").pr.CFrame.p,buste=m.FindFirstChild("UpperTorso").pr.CFrame.p,main=double.FindFirstChild("LeftHand").pr.CFrame.p;const v=vus[ici]??={ecart:0,os:0,main:0,cache:0};
 for(const p of m.desc())if(p.pr.CFrame&&!fini(p.pr.CFrame))fautes.add(ici+" : position impossible");
 v.ecart=Math.max(v.ecart,tete.sub(buste).Magnitude);v.os=Math.max(v.os,m.desc().filter(x=>x.pr.Name==="Os"&&x.pr.Transparency===0).length);if(t<.8)v.main=Math.max(v.main,Math.min(buste.sub(main).Magnitude,tete.sub(main).Magnitude));{const L=m.desc().filter(x=>x.pr.CFrame&&x.pr.Size&&x.pr.Name!=="Os"&&(x.pr.Transparency??0)<.9);v.cache=L.filter(x=>x.pr.LocalTransparencyModifier===1).length/L.length;v.reste=[...new Set(L.filter(x=>x.pr.LocalTransparencyModifier!==1).map(x=>x.pr.Name+x.c))].join(' ')}
 if(process.env.IMAGES&&t>=INSTANTS[g][rang]){const n=`mort_${ici.replace(" ","_")}_${++rang}`,o=[],f=c.pr.CFrame,A=f.LookVector,h=Math.tan(c.pr.FieldOfView*Math.PI/360);
  for(const p of decor.desc())if(p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9&&(p.pr.LocalTransparencyModifier??0)<.9)o.push({n:p.pr.Name,g:p.pr.Maille,s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[p.pr.CFrame.p.X,p.pr.CFrame.p.Y-Y0,p.pr.CFrame.p.Z],r:p.pr.CFrame.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:p.pr.Shape?.Name||"Block",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0});
  const feux=decor.desc().filter(l=>/Light$/.test(l.c)&&l.pr.Enabled!==false&&l.pr.Brightness>0&&l.par.pr.Name==="Couloir").map(l=>{const q=l.par.pr.CFrame,k=q.LookVector;return[l.c,[q.p.X,q.p.Y-Y0,q.p.Z],[k.X,k.Y,k.Z],l.pr.Brightness,l.pr.Range,l.pr.Angle||0,[l.pr.Color.R,l.pr.Color.G,l.pr.Color.B]]});
  const image=M.services.Lighting.ch.find(x=>x.c==="ColorCorrectionEffect"&&x.pr.Name==="Peur");
  fs.writeFileSync(n+"_decor.json",JSON.stringify(o));const vue=f.p.sub(new M.V(0,Y0,0)),vers=vue.add(A.mul(10));
  fs.writeFileSync(n+".json",JSON.stringify({fichiers:[n+"_decor.json"],taille:[640,360],oeil:[vue.X,vue.Y,vue.Z],vise:[vers.X,vers.Y,vers.Z],roulis:0,focale:36/(2*h*16/9),ambiante:.02,expo:.5,ciel:[[0,0,0],[0,0,0]],spots:feux,flou:0,image:{echo:0,sat:image.pr.Saturation,contraste:image.pr.Contrast,teinte:[image.pr.TintColor.R,image.pr.TintColor.G,image.pr.TintColor.B],flou:0}}))}};
Object.assign(M.services.Lighting.pr,{FogStart:0,FogEnd:500,Brightness:1});const avant=new Set(M.workspace.ch),effets=M.services.Lighting.ch.length;
M.G.t.debut=(q,g)=>{ici=q+" "+g;rang=0};M.G.t.warn=x=>{fautes.add(ici+" : "+x);console.log("RATE",ici,x)};M.G.t.seul=q=>!SEUL||SEUL.split(",").includes(q);
M.G.t.fin=(ou)=>{const v=vus[ici],g=ici.split(" ")[1];if(ou==="film"){if(!v)fautes.add(ici+" : rien ne s'est joué");else{if(v.main>5.6)fautes.add(`${ici} : le raton n'est pas dans ses mains (${v.main.toFixed(1)})`);if(g==="tete"&&(v.ecart<3||v.os<24))fautes.add(`${ici} : tête ${v.ecart.toFixed(1)}, os ${v.os}`);if(g!=="tete"&&v.ecart>2.6)fautes.add(`${ici} : la tête se détache ${v.ecart.toFixed(1)}`);if(g==="devore"&&v.cache<.95)fautes.add(`${ici} : il en reste ${v.cache.toFixed(2)} ${v.reste}`)}}
 if(M.workspace.ch.some(x=>!avant.has(x)&&x.c!=="HapticEffect")||M.services.Lighting.ch.length!==effets||cam.pr.CameraType!=="avant")fautes.add(`${ici} : il reste quelque chose (${ou})`);console.log("ok",ici,ou,v?`main ${v.main.toFixed(1)}, tête ${v.ecart.toFixed(1)}, os ${v.os}, avalé ${v.cache.toFixed(2)}`:"")};
M.charger("Morts",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local G = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
UI.temoinMort = temoin
local ratons, n = { "raton1", "raton2", "raton3", "raton5" }, 0
for _, qui in { "cerf", "bouffon", "creature" } do
	local faits = {}
	for _, genre in CONFIG.Mises[qui] do
		if not faits[genre] and seul(genre) then
			faits[genre] = true
			assert(CONFIG.DureeMises[genre] == UI.MORTS[genre].monde, "durées de " .. genre)
			UI.essai, UI.secousses = "nu", true
			debut(qui, genre)
			n += 1
			local modele, proie = G:FindFirstChild(qui == "cerf" and "chasseur" or qui), G:FindFirstChild(ratons[n % 4 + 1])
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
for(const x of fautes)console.log("RATE",x);console.log(fautes.size||!Object.keys(vus).length?"RATE":"TOUT BON : mises à mort");process.exit(fautes.size||!Object.keys(vus).length?1:0)
