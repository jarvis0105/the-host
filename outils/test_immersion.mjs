// L'immersion (Client.client.luau) : une vraie pièce en blocs, un vrai lancer de rayon ; on se promène et on regarde la météo, l'écho, les sols, les lampes et la rue.
import fs from"fs";import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const V=M.V,CF=M.CF,E=M.G.t.Enum,j=g.joueur,ws=M.workspace,mk=(c,n,p,o={})=>{const x=new M.Inst(c);x.pr.Name=n;Object.assign(x.pr,o);x.ecrit("Parent",p);return x},Col=M.Col;
mk("Part","P",mk("Model","Marteau",M.RS));const mn=mk("Folder","mains",mk("Folder","PortraitsPasChezMoi",M.RS));for(const c of["Left","Right"])for(const n of["Hand","LowerArm"])mk("MeshPart",c+n,mn);
const pe=mk("Model","Moi",ws),hr=mk("Part","HumanoidRootPart",pe);hr.pr.CFrame=new CF(new V(0,4,0));hr.pr.AssemblyLinearVelocity=new V();j.ecrit("Character",pe);
const cam=ws.pr.CurrentCamera;cam.pr.FieldOfView=70;let image;M.CF.prototype.ToOrientation=()=>[0,0,0];M.Inst.prototype.BindToRenderStep=(n,p,f)=>{if(n==="PasChezMoi")image=f};
const L=M.game.GetService("Lighting"),SS=M.game.GetService("SoundService");L.pr.Brightness=1;L.pr.Ambient=new Col(.17,.16,.19);L.pr.ExposureCompensation=0;const at=mk("Atmosphere","Atmosphere",L,{Density:.34,Haze:1.7});
// Le décor : la rue de Maison.server.luau ; la maison : une pièce de 28 avec sa fenêtre et son lustre, le ciel ouvert dehors.
const decor=ws.FindFirstChild("Decor"),hub=decor.FindFirstChild("Hub"),bloc=(n,p,pos,t,m,plus={})=>mk("Part",n,p,{Size:new V(...t),CFrame:new CF(new V(...pos)),Position:new V(...pos),Material:E.Material[m],Color:new Col(.4,.4,.4),Reflectance:0,CanCollide:true,...plus});
const rue=bloc("Rue",decor,[0,.1,88],[400,.5,14],"Asphalt"),haie=bloc("Haie",decor,[-30,2,74],[4,3,2],"LeafyGrass");const maison=mk("Folder","Maison",ws);
bloc("Sol",maison,[0,.5,0],[28,1,28],"Wood");bloc("Plafond",maison,[0,14.5,0],[30,1,30],"Plaster");for(const s of[-1,1]){bloc("Mur",maison,[s*14.5,7,0],[1,14,30],"Plaster");bloc("Mur",maison,[0,7,s*14.5],[30,14,1],"Plaster")}
const vitre=bloc("Vitre",maison,[0,7.5,-13.7],[5,4,.2],"Neon",{Color:new Col(24/255,32/255,58/255)});
const boule=bloc("Lampe",maison,[0,11.2,0],[.9,.9,.9],"Neon"),fil=bloc("Fil",maison,[0,12.9,0],[.12,2.2,.12],"Metal");const lum=mk("PointLight","PointLight",boule);lum.AddTag("Ombre");
const tous=()=>[...maison.desc(),...decor.ch].filter(x=>x.pr.Size&&x.pr.CanCollide);
M.Inst.prototype.Raycast=function(o,d){let mieux=null;for(const b of tous()){const p=b.pr.CFrame.p,t=b.pr.Size;let a=0,z=1,n=null,hors=false;for(const k of["X","Y","Z"]){const x=o[k],v=d[k],b0=p[k]-t[k]/2,b1=p[k]+t[k]/2;if(Math.abs(v)<1e-9){if(x<b0||x>b1)hors=true;continue}let q=(b0-x)/v,r=(b1-x)/v;if(q>r)[q,r]=[r,q];if(q>a){a=q;n=k}z=Math.min(z,r)}if(!hors&&n&&a<=z&&(!mieux||a<mieux.a))mieux={a,b}}if(mieux)return new M.T([["Position",o.add(d.mul(mieux.a))],["Instance",mieux.b],["Material",mieux.b.pr.Material]])};
let T0=100;M.G.t.os.clock=()=>T0;M.G.t.task.delay=(d,f)=>f();
// Les réglages animés prennent leur valeur finale tout de suite.
const ts=M.game.GetService("TweenService");ts.Create=(o,i,p)=>({Play(){for(const[k,v]of p.m??Object.entries(p))o.ecrit(k,v)},Cancel(){},Completed:{Connect(){},Once(){},Wait(){}}});
const tab=M.RS.FindFirstChild("PartieEnCours")??mk("Folder","PartieEnCours",M.RS);let ko=0;const dit=(n,ok,...x)=>{console.log(ok?"ok":"<<< ECART",n,...x);if(!ok)ko=1};
// Le test ouvre deux portes dans le script : la table `sens` et la mesure faite quatre fois par seconde.
const source=fs.readFileSync(M.D+"Client.client.luau","utf8"),porte="	task.spawn(function()\n		while true do\n			task.wait(0.25)\n			if enPartie() and lieu then";if(source.split(porte).length!==2)throw Error("boucle de l'immersion introuvable");
let sens,sonder,interface_;M.G.t.task.ouvrir=(a,b,c)=>{sens=a;sonder=b;interface_=c};M.charger("Client.client.luau",source.replace(porte,"	task.ouvrir(sens, sonder, UI)\n"+porte));
const tour=n=>{while(n-->0){T0+=.25;sonder()}};
const aller=(x,y,z)=>{cam.pr.CFrame=new CF(new V(x,y,z));hr.pr.CFrame=cam.pr.CFrame;hr.pr.Position=cam.pr.CFrame.p;image(.016);tour(12)},em=n=>ws.FindFirstChild(n).ch.find(x=>x.c==="ParticleEmitter").pr.Enabled===true,echo=()=>SS.pr.AmbientReverb?.Name;
const jouer=(lieu,meteo)=>{j.SetAttribute("EnPartie",undefined);tab.SetAttribute("Lieu",lieu);tab.SetAttribute("Meteo",meteo);j.SetAttribute("Role","intrus");j.SetAttribute("Statut","actif");j.SetAttribute("EnPartie",true)};
const son=id=>M.game.GetService("ReplicatedStorage")&&[...ws.desc(),...M.scr.desc?.()??[]].find(x=>x.c==="Sound"&&String(x.pr.SoundId).endsWith(id));
const rais=()=>(ws.pr.Terrain??ws.FindFirstChild("Terrain")).desc().filter(x=>x.c==="Beam"&&x.pr.Enabled===true).length;
const c0=[rue.pr.Color,haie.pr.Color];
jouer("manoir","pluie");dit("en partie : le hub est caché, la rue reste",hub.par==null&&rue.IsDescendantOf(ws)&&decor.par===ws);
aller(0,4,80);dit("dehors : averse, éclaboussures, rien aux fenêtres",em("Averse")&&em("Eclaboussures")&&rais()===0,"écho",echo());dit("chaussée mouillée, flaques",rue.pr.Reflectance>.1&&ws.FindFirstChild("Flaques")?.ch.length>=9,ws.FindFirstChild("Flaques")?.ch.length);
aller(3,5,2);dit("dedans : pas de pluie, clair de lune, poussière",!em("Averse")&&!em("Eclaboussures")&&em("Poussieres")&&rais()===1,"écho",echo());dit("écho d'une pièce",echo()!=="Plain"&&echo()!=="NoReverb");
const a=(ws.pr.Terrain??ws.FindFirstChild("Terrain")).desc().filter(x=>x.c==="Attachment"&&x.pr.Name==="Rai");dit("le rai part de la vitre vers le sol de la pièce",a.some(x=>x.pr.WorldPosition&&x.pr.WorldPosition.Z>-12&&x.pr.WorldPosition.Z<0&&Math.abs(x.pr.WorldPosition.Y-1)<.1));
j.SetAttribute("TorcheEteinte",true);for(let i=0;i<3;i++){T0+=.016;image(.016)}tour(4);dit("lampe éteinte : plus de poussière",!em("Poussieres"));j.SetAttribute("TorcheEteinte",undefined);image(.016);
// Un pas lourd : le lustre bouge avec son fil, reste pendu à la même longueur, puis revient exactement à sa place.
{const de=boule.pr.CFrame,attache=new V(0,14,0),HB=M.game.GetService("RunService").lit("Heartbeat");const co=mk("Model","Corps",mk("Folder","Deguisement",mk("Model","Bot",ws)));void co;let max=0,long=0;
 if(sens){sens.m.get("ebranler")(new V(3,1,2),1.6);for(let i=0;i<1500;i++){HB.tirer(1/60);const p=boule.pr.CFrame.p;max=Math.max(max,Math.hypot(p.X,p.Z));long=Math.max(long,Math.abs(p.sub(attache).Magnitude-2.8))}
  dit("le lustre se balance puis s'arrête à sa place",max>.05&&max<.9&&long<.01&&boule.pr.CFrame.p.sub(de.p).Magnitude<1e-6&&fil.pr.CFrame.p.sub(new V(0,12.9,0)).Magnitude<1e-6,"écart max",max.toFixed(2))}else dit("accès à sens",false)}
// Les sols : chaque matière a son bruit, et marcher discrètement n'en fait aucun.
{const s=sens.m.get("fouler"),joues=[];const P=M.Inst.prototype.Play;M.Inst.prototype.Play=function(){joues.push(+String(this.pr.SoundId).match(/\d+/)[0]);return P?.call(this)};const pas=(x,y,z,v)=>{joues.length=0;hr.pr.CFrame=new CF(new V(x,y,z));hr.pr.Position=new V(x,y,z);for(let i=0;i<8;i++)s(new M.T([["racine",hr],["joueur",j]]),v);return new Set(joues)};
 const bois=pas(0,4,0,22),route=pas(0,3,88,22),rien=pas(0,4,0,8);dit("parquet",[...bois].every(x=>[9125814487,9125817599,9125816417].includes(x))&&bois.size>0);aller(0,4,80);const mouille=pas(0,3,88,22);dit("chaussée mouillée : pierre et eau",[...mouille].some(x=>[9125703162,9125702697].includes(x))&&[...mouille].some(x=>[9118248886,9118249166,9118249165].includes(x)));dit("discret : muet",rien.size===0);void route;M.Inst.prototype.Play=P}
// Réglage « Non » : plus rien ne se dessine. Puis chaque lieu, et la sortie rend tout.
{interface_.set("details",false);jouer("manoir","pluie");aller(0,4,80);const d1=em("Averse")||em("Eclaboussures");aller(3,5,2);
 dit("détails coupés : rien ne se dessine, la pluie s'entend",!d1&&!em("Poussieres")&&rais()===0&&!ws.FindFirstChild("Flaques"));interface_.set("details",true)}
jouer("chalet","neige");dit("chalet : chaussée enneigée, haies blanches",rue.pr.Material===E.Material.Snow&&haie.pr.Color.G>.6&&!ws.FindFirstChild("Flaques"));aller(0,4,80);dit("neige dehors",em("Averse")&&!em("Eclaboussures"));
const neon=new M.Inst("Part");neon.pr.Name="NeonTest";const tube=new M.Inst("PointLight");tube.pr.Name="PointLight";tube.pr.Brightness=2;tube.ecrit("Parent",neon);neon.ecrit("Parent",ws);neon.AddTag("NeonFatigue");
jouer("backrooms","clair");aller(3,5,2);const grain=g.ecran?.desc?.().find(x=>x.pr.Name==="Grain")||M.game.desc().find(x=>x.pr.Name==="Grain"),img=grain?.ch.find(x=>x.c==="ImageLabel"),lieu=L.FindFirstChild("Lieu");
const bruit0=M.G.t.math.noise;M.G.t.math.noise=(a,b=0)=>Math.sin(a*3+b*5)*.5; // le simulateur rend toujours 0,1
M.charger("Neons",`local UI = require(game:GetService("ReplicatedStorage").Interface)
local p = workspace:FindFirstChild("NeonTest") local forces, eteint, clair = {}, 0, 0
for k = 1, 2000 do UI.faiblir({ p }, forces, k * 0.07) if p.PointLight.Brightness < 1 then eteint += 1 else clair += 1 end end
UI.secousses = false UI.faiblir({ p }, forces, 3) local doux = p.PointLight.Brightness UI.secousses = true
p:SetAttribute("Eteint", eteint / 2000) p:SetAttribute("Doux", doux)`,M.scr);M.G.t.math.noise=bruit0;
{const e=neon.GetAttribute("Eteint");dit("Backrooms : brume, grain, un néon qui faiblit",L.pr.FogEnd===120&&!at.par&&img?.pr.Visible===true&&lieu?.pr.Enabled===true&&e>.1&&e<.6&&neon.GetAttribute("Doux")===2,"éteint",e)}
dit("Backrooms : ni ciel ni lune",!em("Averse")&&echo()==="CarpettedHallway");
j.SetAttribute("EnPartie",undefined);dit("retour au hub : tout est rendu",hub.par===decor&&rue.pr.Material===E.Material.Asphalt&&rue.pr.Color.eq(c0[0])&&haie.pr.Color.eq(c0[1])&&rue.pr.Reflectance===0&&!em("Averse")&&!em("Poussieres")&&rais()===0&&echo()==="NoReverb"&&L.pr.ExposureCompensation===0&&at.par===L&&L.pr.FogEnd===100000&&img.pr.Visible===false&&lieu.pr.Enabled===false&&at.pr.Density===.34&&at.pr.Haze===1.7);
console.log(ko?"ECHEC":"TOUT BON : immersion");process.exit(ko);
