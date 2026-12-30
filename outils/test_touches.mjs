// Courir, tenu ou à bascule ; le plongeon, un second appui en l'air ; la touche B, brève ou maintenue ; et la roue du Menu.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import fs from"fs";
const dire=(ok,t)=>{console.log(ok?"ok":"ECHEC",t);if(!ok)process.exitCode=1};
const src=fs.readFileSync(M.D+"Client.client.luau","utf8"),x=(d,f)=>{const i=src.indexOf(d);if(i<0)throw Error("introuvable : "+d);return src.slice(i,src.indexOf(f,i))};
let t=100;M.G.t.os.clock=()=>t;const envois=[];M.hooks.envoi=(...a)=>envois.push(a);
const plus=[];M.G.t.task.delay=(d,f)=>plus.push([t+d,f]);M.G.t.task.spawn=()=>{};const passer=d=>{t+=d;for(const p of plus.splice(0))p[0]<=t?p[1]():plus.push(p)};
g.joueur.SetAttribute("Role","intrus");g.joueur.SetAttribute("EnPartie",true);
M.hooks.touches=M.charger("touches",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local joueur, UserInputService = game:GetService("Players").LocalPlayer, game:GetService("UserInputService")
local jeu, JAUNE = UI.ecran("Jeu", 2), UI.C.JAUNE
local dits = {}
local action = { FireServer = function(_, ...) table.insert(dits, table.concat({ ... }, ":")) end }
local function role() return joueur:GetAttribute("Role") end
local function enPartie() return joueur:GetAttribute("EnPartie") == true end
local function touche()
	local a = { bas = false, f = {}, p = {}, r = {} }
	function a:GetState() return self.bas end
	a.StateChanged = { Connect = function(_, f) table.insert(a.f, f) end }
	a.Pressed = { Connect = function(_, f) table.insert(a.p, f) end }
	a.Released = { Connect = function(_, f) table.insert(a.r, f) end }
	function a.mettre(b) a.bas = b for _, f in a.f do f() end for _, f in (b and a.p or a.r) do f() end end
	return a
end
local courir, danser = touche(), touche()
${x("-- « Basculer » (UI.bascule","-- Caché : sauter ou courir fait sortir")}
${x("courir.StateChanged:Connect(function()","local prochainCoup")}
${x("-- B ouvre la roue","\n---------------------------------------------------------------- Invites")}
return { UI = UI, dits = dits, courir = courir, danser = danser }`)[0];
const T=M.hooks.touches,UI=T.get("UI"),dits=()=>{const d=T.get("dits"),l=[];for(let i=1;d.get(i)!==undefined;i++)l.push(d.get(i));return l},va=(n,b)=>T.get(n).get("mettre")(b),der=()=>dits().at(-1);
UI.set("bascule",false);va("courir",true);dire(der()==="allure:sprint","tenir : court");va("courir",false);dire(der()==="allure:marche","lâcher : marche");
UI.set("bascule",true);va("courir",true);va("courir",false);dire(der()==="allure:sprint","bascule : un appui, il court encore");va("courir",true);va("courir",false);dire(der()==="allure:marche","second appui : marche");
M.Inst.prototype.GetFocusedTextBox??=()=>undefined;let roue=[];UI.set("roue",(o,c)=>{roue.push([o,c]);UI.set("roueOuverte",o)});UI.set("derniereEmote","emote_x");M.game.GetService("UserInputService").pr.PreferredInput=M.G.t.Enum.PreferredInput.KeyboardAndMouse;
{const n=dits().length;va("danser",true);t+=.1;va("danser",false);passer(.3);dire(dits().length===n&&!roue.length,"un raton en partie : B ne fait plus rien")}g.joueur.SetAttribute("Role","proprio");t+=1;va("danser",true);va("danser",false);dire(roue.length===1&&roue[0][0]===true,"un appui sur B : la roue");
t+=1;va("danser",true);va("danser",false);dire(roue.at(-1)[0]===false,"un second appui : elle se ferme");
{const n=roue.length,u=M.game.GetService("UserInputService");t+=1;(u.ev.InputBegan||u.lit("InputBegan")).tirer({KeyCode:M.G.t.Enum.KeyCode.B});dire(roue.length===n+1,"la touche brute suffit");va("danser",true);dire(roue.length===n+1,"les deux chemins ne comptent qu'une fois")}
// Le plongeon. JumpRequest est rappelé sans arrêt tant qu'on garde Saut enfoncé : seul un nouvel appui, en l'air, fait plonger.
{const sauts=[],uis=M.game.GetService("UserInputService"),air=M.G.t.Enum.Material.Air,bois=M.G.t.Enum.Material.Wood;let mur=false;
const c=new M.Inst("Model"),h=new M.Inst("Part"),hu=new M.Inst("Humanoid");Object.assign(h.pr,{Name:"HumanoidRootPart",Size:new M.V(2,2,1),CFrame:new M.CF(new M.V(0,6,0)),Position:new M.V(0,6,0),AssemblyLinearVelocity:new M.V(0,2,0),Anchored:false});Object.assign(hu.pr,{Name:"Humanoid",HipHeight:2,MoveDirection:new M.V(1,0,0),FloorMaterial:bois});h.ecrit("Parent",c);hu.ecrit("Parent",c);g.joueur.ecrit("Character",c);
g.joueur.SetAttribute("Role","intrus");g.joueur.SetAttribute("Statut","actif");g.joueur.SetAttribute("Endurance",100);const R=M.workspace.Raycast;M.workspace.Raycast=()=>undefined;
M.charger("plongeon",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface"))
local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
local joueur, UserInputService, RunService = game:GetService("Players").LocalPlayer, game:GetService("UserInputService"), game:GetService("RunService")
local SONS, son, dits = { craquement = 1 }, function() end, {}
local function role() return joueur:GetAttribute("Role") end
local function enPartie() return joueur:GetAttribute("EnPartie") == true end
local action = { FireServer = function(_, q) task.dit(q) end }
UI.plonger = function() task.dit("poussee") end
local DANSES = {}
`.replace(/task\.dit/g,"task.note")+x("-- S'agripper : en l'air","courir.Pressed:Connect(sortirCachette)").replace("local filtre, pret = RaycastParams.new(), 0","local filtre, pret = RaycastParams.new(), 0\n\tlocal vrai = nil"));
M.Inst.prototype.GetFocusedTextBox??=()=>undefined;M.G.t.task.note=q=>sauts.push(q);const J=()=>uis.ev.JumpRequest?.tirer?.()??uis.lit("JumpRequest").tirer(),B=()=>M.game.GetService("RunService").ev.Heartbeat.tirer(.016),A=()=>{uis.ev.InputBegan.tirer({KeyCode:M.G.t.Enum.KeyCode.Space},false);J()},n=()=>sauts.filter(q=>q==="plongeon").length;
const tenir=d=>{for(let i=0;i<d/.03;i++){t+=.03;B();J()}},attendre=d=>{for(let i=0;i<d/.03;i++){t+=.03;B()}};
B();J();hu.pr.FloorMaterial=air;tenir(.5);dire(n()===0,"Saut gardé enfoncé : pas de plongeon");attendre(.2);A();dire(n()===1&&sauts.includes("poussee"),"second appui en l'air : il plonge");attendre(.2);A();dire(n()===1,"pas deux fois de suite");
attendre(2.5);g.joueur.SetAttribute("Endurance",3);attendre(.2);A();dire(n()===1,"à bout de souffle : non");attendre(.4);g.joueur.SetAttribute("Endurance",100);attendre(.2);hu.pr.FloorMaterial=bois;B();attendre(.2);A();dire(n()===1,"les pattes au sol : un saut normal");
hu.pr.FloorMaterial=air;attendre(.4);g.joueur.SetAttribute("Cache",true);A();dire(n()===1,"caché : non");g.joueur.SetAttribute("Cache",undefined);attendre(.3);g.joueur.SetAttribute("Role","proprio");A();dire(n()===1,"le chasseur ne plonge pas");M.workspace.Raycast=R}
