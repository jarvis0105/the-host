import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const j=g.joueur;const at=o=>{for(const[k,v]of Object.entries(o))j.SetAttribute(k,v)};
for(const l of["chateau","backrooms"])if(process.argv[2].includes(l)){g.tableau.SetAttribute("Lieu",l);if(/^jouer/.test(process.argv[2]))at({Lieu:l,Difficulte:"cauchemar"})}
at({Classe:"Brain",FicheChargee:true,Preference:"auto"});g.tableau.SetAttribute("Statut","");g.tableau.SetAttribute("File",0);
const p=new M.Inst("Model");const h=new M.Inst("Part");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.ecrit("Parent",p);j.ecrit("Character",p);
if(process.argv[2].startsWith("accueil")){const seul=/seul/.test(process.argv[2]);at({EnFile:!/pause/.test(process.argv[2]),Lieu:"chateau",Chance:22});g.tableau.SetAttribute("Depart",12);if(!seul)M.hooks.joueurs=[j,...[["Ana","chateau"],["Bob","backrooms"],["Zoé","manoir"]].map(([n,l],k)=>{const o=new M.Inst("Player");Object.assign(o.pr,{Name:n,DisplayName:n,UserId:k+2});o.SetAttribute("EnFile",true);o.SetAttribute("Lieu",l);return o})];if(/partie/.test(process.argv[2]))for(const[k,v]of Object.entries({EnManche:true,Reste:114,Libres:3}))g.tableau.SetAttribute(k,v)}
if(process.argv[2].startsWith("regarde")){at({EnFile:true,Regarde:true,Statut:"attrape"});for(const[k,v]of Object.entries({EnManche:true,Reste:74,Libres:2,Livres:7,Argent:312}))g.tableau.SetAttribute(k,v);M.hooks.joueurs=[j,...[["Ana","actif"],["Bob","actif"],["Zoé","attrape"]].map(([n,s],k)=>{const o=new M.Inst("Player");Object.assign(o.pr,{Name:n,DisplayName:n,UserId:k+2});for(const[c,w]of Object.entries({EnPartie:s==="actif",Role:"intrus",Statut:s,Vie:2}))o.SetAttribute(c,w);return o})]}
const quoi=process.argv[2],[role,...etats]=quoi.split("-"),a=e=>etats.includes(e),manche_=/^(raton|cerf)$/.test(role);M.hooks.maxAttentes=3;
const uis=M.game.GetService("UserInputService");M.Inst.prototype.GetImageForKeyCode=()=>"";
if(a("tel")){uis.pr.PreferredInput=M.G.t.Enum.PreferredInput.Touch;M.workspace.pr.CurrentCamera.pr.ViewportSize=M.G.t.Vector2.new(844,332)}
if(manche_){const n=M.workspace.GetServerTimeNow();at({EnPartie:true,Role:role==="cerf"?"proprio":"intrus",Statut:"actif",Vie:3,Endurance:70,Allure:"marche",Pieges:2,Proximite:a("pres")?3:a("calme")?0:2,Danger:a("calme")?1:a("pres")?.3:.6,SacMax:a("plein")?3:5,Sac:a("neuf")?"Vase Ming:1:42|Gramophone:2:48|Pendule:1:26":a("plein")?"Diadème maudit:3:120":a("calme")?"":"Tableau de maître:2:45|Coffret à bijoux:1:38"});if(role==="cerf")at({Classe:undefined,Vie:undefined,Sac:undefined});
 if(a("bouffon")||a("creature"))g.tableau.SetAttribute("Lieu",a("bouffon")?"chateau":"backrooms");for(const[k,v]of Object.entries({Livres:4,Argent:a("debut")?0:435,Libres:3,Lache:M.workspace.GetServerTimeNow()+(a("debut")?8:-9),...(a("fin")?{Alarme:true}:{}),Reste:a("fin")?24:a("debut")?176:114,EnManche:true}))g.tableau.SetAttribute(k,v);if(a("debut"))at({Debutant:true,Sac:""});
 const autres=[["Ana","actif",4],["Bob","choix",1],["Zoé","attrape",2],["MaximilienDu59","attrape",1]].slice(0,role==="cerf"?4:3);
 if(a("libres"))for(const x of autres)x[1]="actif";
 M.hooks.joueurs=[j,...autres.map(([nom,s,v],k)=>{const o=new M.Inst("Player");Object.assign(o.pr,{Name:nom,DisplayName:nom,UserId:k+2});for(const[c,w]of Object.entries({EnPartie:true,Role:"intrus",Statut:s,Vie:v,DeboutA:n+9}))o.SetAttribute(c,w);const c=new M.Inst("Model"),t=new M.Inst("Part");t.pr.Name="HumanoidRootPart";t.pr.CFrame=new M.CF(new M.V(k*22-20,4,k*-25+30));t.ecrit("Parent",c);o.ecrit("Character",c);return o})];
 h.pr.CFrame=new M.CF(new M.V(8,4,10));h.pr.AssemblyLinearVelocity=new M.V(18,0,0);
 if(role==="cerf")at({Recharge1:n+9,Recharge3:n+4});
 if(a("gros"))at({Porte:"Piano à queue:150:"+(a("deux")?2:1),Sac:""});if(a("oeil")){at({Outil:"outil_oeil",Sac:"",SacMax:3});const b=new M.Inst("Part");b.pr.CFrame=new M.CF(new M.V(-38,4,-30));b.pr.Position=b.pr.CFrame.p;b.SetAttribute("Valeur",120);b.SetAttribute("Places",3);b.tags.add("Butin");b.ecrit("Parent",M.workspace)}if(a("embuscade"))at({Embuscade:true,EmbuscadeFin:n+5,Recharge5:n+30});if(a("reveil"))at({Reveil:n+6,Recharge1:0,Recharge3:0,Proximite:0,Pieges:0});if(a("terre"))at({Statut:"aterre",DeboutA:n+9,Vie:1});if(a("recharge"))at({Recharge1:n+8})}
if(role==="regarde"){const src=(await import("fs")).readFileSync(M.D+"Client.client.luau","utf8"),x=(d,f)=>{const i=src.indexOf(d);return src.slice(i,src.indexOf(f,i))};
 M.charger("vue",`local Players, ReplicatedStorage, camera = game:GetService("Players"), game:GetService("ReplicatedStorage"), workspace.CurrentCamera
local UI, joueur = require(ReplicatedStorage:WaitForChild("Interface")), Players.LocalPlayer
local cadre, bouton, icone, texte = UI.cadre, UI.bouton, UI.icone, UI.texte
local SANG, CUIR, C, rgb = UI.C.ROUILLE, UI.C.CUIR, UI.C, UI.rgb
local jeu = UI.ecran("Jeu", 2) UI.adapter(jeu, 0.7)
local UserInputService = game:GetService("UserInputService")
local action = { FireServer = function() end }
`+x("local barreVue = cadre(jeu","for a, sens in { [vuePrecedente]")+x("UI.fantome(barreVue, action)","regarder(nil)")+"\nbarreVue.Visible = true nomCible.Text = 'Ana'")}
if(a("tel")){const src=(await import("fs")).readFileSync(M.D+"Client.client.luau","utf8"),d=src.indexOf('local jeu = ecranGui("Jeu", 2)'),f=src.indexOf("UserInputService:GetPropertyChangedSignal(\"PreferredInput\"):Connect(majTactile)");
 M.charger("jeu",`local ReplicatedStorage, UserInputService = game:GetService("ReplicatedStorage"), game:GetService("UserInputService")
local UI, joueur = require(ReplicatedStorage:WaitForChild("Interface")), game:GetService("Players").LocalPlayer
local ecranGui, adapterA, cadre, arrondir, icone = UI.ecran, UI.adapter, UI.cadre, UI.arrondir, UI.icone
local function role() return joueur:GetAttribute("Role") end
local CONFIG = require(ReplicatedStorage:WaitForChild("Config"))
local function enPartie() return true end
local action = { FireServer = function() end }
`+src.slice(d,f)+"\nmajTactile()")}
if(quoi==="victoire-promu")M.hooks.promu=true;if(role==="raton"){const src=(await import("fs")).readFileSync(M.D+"Client.client.luau","utf8"),x=(d,f)=>{const i=src.indexOf(d);return src.slice(i,src.indexOf(f,i))};
 M.charger("menace",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local Lighting = game:GetService("Lighting")
local ecranGui, adapterA, cadre, arrondir, rgb = UI.ecran, UI.adapter, UI.cadre, UI.arrondir, UI.rgb
local SONS, son = { grogne = 1 }, function() end
`+x("-- Le cerf approche : les bords","local function image(dt)")+"local peur, battement, temps = 1 - "+j.GetAttribute("Danger")+", 0.2, 0\n"+x("	menace.Enabled = peur > 0","	camera.FieldOfView -= "))}
if(/^(victoire|defaite|capture)$/.test(role)){M.G.t.task.delay=(d,f,...l)=>f(...l);at({EnPartie:role==="capture",Role:"intrus"});M.hooks.maxAttentes=role==="capture"?3:60;const src=(await import("fs")).readFileSync(M.D+"Client.client.luau","utf8"),x=(d,f)=>{const i=src.indexOf(d);return src.slice(i,src.indexOf(f,i))};
 M.charger("scene",`local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UI, joueur = require(ReplicatedStorage:WaitForChild("Interface")), game:GetService("Players").LocalPlayer
local Catalogue, CONFIG = require(ReplicatedStorage:WaitForChild("Catalogue")), require(ReplicatedStorage:WaitForChild("Config"))
local rgb, animer, ecranGui, adapterA, cadre, arrondir, texte, bouton, icone = UI.rgb, UI.animer, UI.ecran, UI.adapter, UI.cadre, UI.arrondir, UI.texte, UI.bouton, UI.icone
local Players = game:GetService("Players")
local ROUGE = UI.H.ROUGE
local JAUNE, CUIR, NUIT, OS, BLANC, ETEINT, MOUSSE = UI.C.JAUNE, UI.C.CUIR, UI.C.NUIT, UI.C.OS, UI.C.BLANC, UI.C.ETEINT, UI.C.MOUSSE
local infos = ReplicatedStorage:WaitForChild("PasChezMoi"):WaitForChild("Infos")
local sens, action = {}, { FireServer = function() end }
local function enPartie() return true end
local voile = cadre(ecranGui("Voile", 1), { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
local SONS, son, secousse, corps, EFFETS = setmetatable({}, { __index = function() return 1 end }), function() end, 0, nil, {}
`+x("local scene = ecranGui","-- Caché : deux battants")+x("-- Un titre qui s'abat","function EFFETS.alarme")+x("function EFFETS.bilan","effet.OnClientEvent")+(role==="capture"?`
UI.jumpscare, UI.entier = function() return true end, function() return true end
task.spawn(EFFETS.attrape, { FindFirstChild = function() return { FindFirstChild = function() return true end } end }, ${!a("elimine")}, ${/^(course|marche|latte|tiroir|porte|tinte|vu|cachette|piege)$/.test(etats.at(-1))?`"${etats.at(-1)}"`:"nil"}, ${a("vide")?0:93})`:`
task.spawn(EFFETS.bilan, { titre = "${role==="victoire"?"TU AS TENU !":"DÉFAITE"}", texte = "${role==="victoire"?"La bande s'enfuit avec le butin !":"Le cerf a défendu sa maison !"}", gagne = ${role==="victoire"}, camp = "${role==="victoire"?"raton":"cerf"}", butin = "Butin sauvé : $612, dont $340 à toi", ${role==="victoire"?"battu = true, meilleur = 340, nuits = 2, record = 4":"reste = 23, meilleur = 340, nuits = 1, record = 4"}, gains = 250, vip = false, surnoms = { "Ryaan : Roi du butin ($145)", "Ana : Courant d'air (1 nuit sans être pris)", "Bob : Aimant à ennuis (4 ennuis)", "Zoé : Touriste" } })`));g.page(g.ecran.ch,"ecrans/"+quoi+".html","piece.png");console.log(quoi,[...M.avis].filter(x=>!/sans valeur|WaitForChild/.test(x)).join(" | "));process.exit()}
M.charger("Hud.client.luau");
if(manche_){const ev=g.canal.FindFirstChild("Effet").ev.OnClientEvent;if(role==="cerf"&&!a("calme")&&!a("reveil"))ev?.tirer("leurre",new M.V(40,4,-15));if(a("conseil"))ev?.tirer("aide",role==="cerf"?"cachette":"proche");if(a("alerte")){const tk=M.G.t.task,w=tk.t?.wait??tk.wait,met=f=>{if(tk.t)tk.t.wait=f;else tk.wait=f};met(()=>{throw Error("ARRET")});try{ev?.tirer("alerte","CLAC ! Un piège à loup",M.G.t.Color3.fromRGB(224,24,44),2)}catch(e){if(e.message!=="ARRET")throw e}met(w)}g.tableau.SetAttribute("Reste",a("fin")?23:113);const hb=M.services.RunService?.ev.Heartbeat;hb?.tirer(.016)}
else{M.charger("Menu.client.luau",/^(robux|chapeaux|accessoires|sacs|compagnons|vehicules|effets|animations|emotes|pratique|chasseur)$/.test(quoi)?(await import("fs")).readFileSync(M.D+"Menu.client.luau","utf8").replace('onglet, rang = "skins"',`onglet, rang = "${quoi}"`):a("carriere")?(await import("fs")).readFileSync(M.D+"Menu.client.luau","utf8").replace("local carriere = false",a("talents")?"local carriere = \"talents\"":"local carriere = true"):role==="tuto"?(await import("fs")).readFileSync(M.D+"Menu.client.luau","utf8").replace("local leconA = 1","local leconA = "+(etats.find(e=>/^\d$/.test(e))||0)).replace("		leconA = 0\n",""):undefined);if(quoi==="pause"){g.tableau.SetAttribute("Contrat","panne");at({EnPartie:true,Role:"intrus"})}else if(role!=="accueil"){if(role==="admin"||role==="reglages")j.SetAttribute("Admin",true);j.SetAttribute("Page",/^(robux|chapeaux|accessoires|sacs|compagnons|vehicules|effets|animations|emotes|pratique|chasseur)$/.test(role)?"boutique":role)}}
if(role==="roue"){if(a("partie")||a("tel"))at({EnPartie:true,Role:"intrus"});M.charger("roue",`require(game:GetService("ReplicatedStorage"):WaitForChild("Interface")).roue(true)`)}
if(quoi==="pause"){const m=M.RS.ch.find(e=>e.pr.Name==="TrashBanditsMenu")?.ch.find(e=>e.pr.Name==="Menu");m.ev.Pressed.tirer()}
g.page(g.ecran.ch,"ecrans/"+quoi+".html",manche_||quoi==="pause"?"piece.png":"place1.png");console.log(quoi,[...M.avis].filter(x=>!/sans valeur|WaitForChild/.test(x)).join(" | "))
