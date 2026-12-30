// Joue chaque jumpscare (UI.PEURS) sur les vrais corps sculptés, saisis en pleine action : de face, visage dans l'écran, pieds au sol, durée tenue, et tout rendu ensuite (caméra, lumière, écrans).
// IMAGES=1 : écrit cinq instants de la version complète par chasseur (peur_<chasseur>_<n>.json), à rendre avec peur.sh.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs");const{assembler}=await import("./acteurs.mjs");
let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);await import("./gui.mjs");
let T=100;M.G.t.os.clock=()=>T;M.G.t.task.wait=d=>{T+=Math.max(d||.016,.016);return d};M.G.t.task.delay=()=>{};
const fautes=new Set();let ici,t0,noir,mini,vus=0;const dot=(a,b)=>a.X*b.X+a.Y*b.Y+a.Z*b.Z,Y0=1800;
const cam=M.workspace.pr.CurrentCamera||new M.Inst("Camera");M.workspace.pr.CurrentCamera=cam;cam.pr.CameraType="avant";cam.pr.FieldOfView=70;cam.pr.CFrame=new M.CF(new M.V(5,6,7));
const IMG=process.env.IMAGES==="1"?"complet":process.env.IMAGES||"-",INSTANTS=IMG==="ombre"?[.6,1.5,2.1,2.6,3.0]:[.7,1.45,1.75,2.3,3.35];let rang=0;
const yeuxDe=m=>m.desc().filter(x=>x.pr.Name==="Eyes"&&x.pr.CFrame).map(x=>x.pr.CFrame.p);
// Un instant, pour peur.py : tout ce qui se voit, les lumières, la caméra.
function ecrire(n,t,c,decor){const o=[];
  for(const p of decor.desc())if(p.pr.Name!=="Echo"&&p.pr.CFrame&&p.pr.Size&&(p.pr.Transparency??0)<.9&&(p.pr.LocalTransparencyModifier??0)<.9)o.push({n:p.pr.Name,g:p.pr.Maille,s:[p.pr.Size.X,p.pr.Size.Y,p.pr.Size.Z],p:[p.pr.CFrame.p.X,p.pr.CFrame.p.Y-Y0,p.pr.CFrame.p.Z],r:p.pr.CFrame.r,c:[p.pr.Color.R,p.pr.Color.G,p.pr.Color.B],f:p.pr.Shape?.Name||"Block",m:p.pr.Material?.Name||"",tr:p.pr.Transparency??0,w:0});
  const feux=decor.desc().filter(l=>/Light$/.test(l.c)&&l.pr.Enabled!==false&&l.pr.Brightness>0&&l.par.pr.Name==="Couloir").map(l=>{const q=l.par.pr.CFrame,k=q.LookVector;return[l.c,[q.p.X,q.p.Y-Y0,q.p.Z],[k.X,k.Y,k.Z],l.pr.Brightness,l.pr.Range,l.pr.Angle||0,[l.pr.Color.R,l.pr.Color.G,l.pr.Color.B]]});
  const image=M.services.Lighting.ch.find(x=>x.c==="ColorCorrectionEffect"&&x.pr.Name==="Peur"),flou=M.services.Lighting.ch.find(x=>x.c==="BlurEffect"&&x.pr.Name==="Peur");
  const f=c.pr.CFrame,U=f.UpVector,A=f.LookVector,h=Math.tan(c.pr.FieldOfView*Math.PI/360);fs.writeFileSync(n+"_decor.json",JSON.stringify(o));const F=c.pr.FieldOfView,vue=f.p.sub(new M.V(0,Y0,0)),vers=vue.add(A.mul(10));
  fs.writeFileSync(n+".json",JSON.stringify({fichiers:[n+"_decor.json"],taille:[768,432],oeil:[vue.X,vue.Y,vue.Z],vise:[vers.X,vers.Y,vers.Z],roulis:(()=>{const D=A.Cross(new M.V(0,1,0)).Unit,Z=D.Cross(A);return Math.atan2(-dot(U,D),dot(U,Z))*180/Math.PI})(),focale:36/(2*h*16/9),ambiante:.02,expo:.5,ciel:[[0,0,0],[0,0,0]],spots:feux,flou:0,image:{echo:decor.desc().some(x=>x.pr.Name==="Echo")&&t>1.9?.045:0,sat:image.pr.Saturation,contraste:image.pr.Contrast,teinte:[image.pr.TintColor.R,image.pr.TintColor.G,image.pr.TintColor.B],flou:flou.pr.Size}}))};
M.G.t.temoin=(double,c,decor)=>{const f=c.pr.CFrame,L=yeuxDe(double),t=T-t0;if(!double.par)return;vus++;const cote=ici.includes("ombre")&&Math.abs(double.FindFirstChild("Head").pr.CFrame.p.X)>4; // il est derrière le mur : on ne voit que son ombre
 if(cote){if(process.env.IMAGES&&ici.endsWith(IMG)&&t>=INSTANTS[rang])ecrire(`${IMG==="ombre"?"ombre":"peur"}_${ici.split(" ")[0]}_${++rang}`,t,c,decor);return}
 const R=f.RightVector,U=f.UpVector,A=f.LookVector,m=L[0].add(L[1]).mul(.5),v=m.sub(f.p),z=dot(v,A),h=Math.tan(c.pr.FieldOfView*Math.PI/360),x=dot(v,R)/z/h/1.78,y=dot(v,U)/z/h,e=dot(L[0].sub(L[1]),R)>0?L[0].sub(L[1]):L[1].sub(L[0]),pen=Math.atan2(dot(e,U),dot(e,R))*180/Math.PI;
 if(z<=0||Math.abs(x)>.35||Math.abs(y)>.92)fautes.add(`${ici} : le visage sort de l'écran (${x.toFixed(2)}, ${y.toFixed(2)}) à ${t.toFixed(2)} s`);
 if(z<8&&Math.abs(pen)>24)fautes.add(`${ici} : visage penché de ${pen.toFixed(0)}° à ${t.toFixed(2)} s`);
 const tete=double.FindFirstChild("Head").pr.CFrame;if(tete.LookVector.Z>-.75)fautes.add(`${ici} : il ne regarde plus vers toi à ${t.toFixed(2)} s`);
 mini=Math.min(mini,z);
 if(process.env.IMAGES&&ici.endsWith(IMG)&&t>=INSTANTS[rang])ecrire(`${IMG==="ombre"?"ombre":"peur"}_${ici.split(" ")[0]}_${++rang}`,t,c,decor)};
// Le corps d'une vraie capture : penché, tête tournée, bras levé, gueule ouverte, et lui-même tourné n'importe comment dans la maison.
M.G.t.enAction=src=>{const x=src.Clone(),A=M.G.t.CFrame.Angles,h=x.FindFirstChild("HumanoidRootPart");let n=0;h.pr.CFrame=new M.CF(new M.V(31,5,-12)).mul(A(.5,2.4,1.1));for(const d of x.desc()){if(d.c==="AnimationConstraint")d.pr.Transform=A(Math.sin(++n)*.9,Math.cos(n*2)*1.4,Math.sin(n*3)*.7);if(d.pr.Name==="Charniere"||d.pr.Name==="Pivot")d.pr.C0=d.pr.C0.mul(A(-.6,.3,0))}for(const[p,c]of assembler(x))p.pr.CFrame=c;return x};
Object.assign(M.services.Lighting.pr,{FogStart:0,FogEnd:500,Brightness:1});const avant=new Set(M.workspace.ch),lumiere=JSON.stringify([M.services.Lighting.pr.FogEnd,M.services.Lighting.pr.Brightness]),effets=M.services.Lighting.ch.length;
M.G.t.debut=(q,nom)=>{ici=q+" "+nom;t0=T;rang=0;noir=true;mini=99};M.G.t.rideau=b=>{noir=b};M.G.t.warn=x=>fautes.add(ici+" : "+x);
M.G.t.fin=(q,nom)=>{const d=T-t0;if(!(d>1.3&&d<4.6))fautes.add(ici+" : dure "+d.toFixed(2)+" s");if(!noir)fautes.add(ici+" : l'écran ne redevient pas noir");if(mini>3)fautes.add(ici+" : il n'arrive jamais tout près");if(cam.pr.CameraType!=="avant"||cam.pr.FieldOfView!==70)fautes.add(ici+" : caméra non rendue");
 if(M.workspace.ch.some(x=>!avant.has(x)&&x.c!=="HapticEffect")||M.services.Lighting.ch.length!==effets||JSON.stringify([M.services.Lighting.pr.FogEnd,M.services.Lighting.pr.Brightness])!==lumiere)fautes.add(ici+" : il reste quelque chose de la scène "+M.workspace.ch.filter(x=>!avant.has(x)&&x.c!=="HapticEffect").map(x=>x.pr.Name)+" "+M.services.Lighting.ch.length+"/"+effets);console.log("ok",ici,d.toFixed(2)+" s, à "+mini.toFixed(1)+" studs")};
// La mue du départ : les deux corps se montrent, les pieds au sol, puis tout est rendu.
let acteurs=new Set();M.G.t.mue=(m,c,decor,t)=>{if(!m)return;acteurs.add(m.pr.Name);const pieds=["LeftFoot","RightFoot"].map(n=>m.FindFirstChild(n)).filter(Boolean),bas=Math.min(...pieds.map(p=>{const f=p.pr.CFrame,s=p.pr.Size;return p.pr.CFrame.p.Y-(Math.abs(f.RightVector.Y)*s.X+Math.abs(f.UpVector.Y)*s.Y+Math.abs(f.LookVector.Y)*s.Z)/2}));if(Math.abs(bas-Y0)>.05)fautes.add(ici+" : pieds à "+(bas-Y0).toFixed(2)+" du sol");
 if(process.env.IMAGES==="mue"&&t>=[.4,1.2,1.75,2.7,3.2][rang])ecrire(`mue_${ici.split(" ")[0]}_${++rang}`,t,c,decor)};
M.G.t.finMue=()=>{if(acteurs.size<2)fautes.add(ici+" : un seul des deux corps");acteurs=new Set();if(!noir||cam.pr.CameraType!=="avant"||M.workspace.ch.some(x=>!avant.has(x)&&x.c!=="HapticEffect")||M.services.Lighting.ch.length!==effets)fautes.add(ici+" : tout n'est pas rendu");console.log("ok",ici)};
M.charger("Peurs",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local F = require(game:GetService("ReplicatedStorage"):WaitForChild("Config")).Frayeurs
local G = game:GetService("ReplicatedStorage").PortraitsPasChezMoi
UI.temoin = temoin
for _, qui in { "cerf", "bouffon", "creature" } do
	for nom in UI.PEURS do
		for _, secousses in { true, false } do
			UI.essai, UI.secousses = nom, secousses
			debut(qui, nom .. (secousses and "" or " (doux)"))
			local modele = enAction(G:FindFirstChild(qui == "cerf" and "chasseur" or qui))
			assert(UI.entier(modele), qui .. " : corps jugé incomplet")
			local fait = UI.jumpscare(rideau, enAction(G:FindFirstChild(qui == "cerf" and "chasseur" or qui)), { os = 1, grogne = 1 }, F, function() end)
			assert(fait == true, "la scene a rate")
			modele.LeftHand:Destroy()
			assert(not UI.entier(modele), "corps en morceaux accepté")
			fin(qui, nom)
		end
	end
end
UI.temoin = nil
UI.temoinMue = mue
for _, qui in { "cerf", "bouffon", "creature" } do
	for _, secousses in { true, false } do
		UI.secousses = secousses
		debut(qui, "mue")
		assert(UI.mue(rideau, G.raton1, G:FindFirstChild(qui == "cerf" and "chasseur" or qui), { os = 1 }, F, function() end), "la mue a rate")
		finMue()
	end
end
UI.essai = nil
-- la partie finit pendant la scène : le HUD éteint entre-temps ne revient pas par-dessus le hall, et rien ne s'allume pendant
local jeu, hall = UI.ecran("EssaiJeu", 3), UI.ecran("EssaiHall", 5)
UI.montrer(jeu, true)
UI.montrer(hall, false)
UI.essai = "nu"
UI.temoin = function()
	UI.montrer(jeu, false)
	UI.montrer(hall, true)
	assert(not hall.Enabled, "un écran s'allume pendant la scène")
end
debut("cerf", "écrans")
assert(UI.jumpscare(rideau, G.chasseur, { os = 1, grogne = 1 }, F, function() end) == true, "la scene a rate")
UI.temoin = nil
assert(not jeu.Enabled, "le HUD de la partie revient par-dessus le hall")
assert(hall.Enabled, "le hall reste caché")
-- quatre temps, toujours : au bout du couloir, tout près, puis le saut et la gueule (UI.jumpscare)
local L, vus = UI.PEURS.complet("cerf"), {}
for _, p in L do
	if not p.noir and not p.vide then
		table.insert(vus, #vus > 0 and p.z2 or p.z)
	end
end
assert(#vus == 2 and vus[1] >= 50 and vus[2] < 8, "il manque un temps")`,M.scr);
for(const x of fautes)console.log("RATE",x);console.log(fautes.size||!vus?"RATE":"TOUT BON : jumpscares");process.exit(fautes.size||!vus?1:0)
