// Courir et marche discrète, tenus ou à bascule ; la touche B, brève ou maintenue ; et la roue du Menu.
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
local courir, discret, danser = touche(), touche(), touche()
${x("-- « Basculer » (UI.bascule","-- Caché : sauter ou courir fait sortir")}
${x("for a, quoi in { [courir]","local prochainCoup")}
${x("-- Un appui bref rejoue","\n---------------------------------------------------------------- Invites")}
return { UI = UI, dits = dits, courir = courir, discret = discret, danser = danser }`)[0];
const T=M.hooks.touches,UI=T.get("UI"),dits=()=>{const d=T.get("dits"),l=[];for(let i=1;d.get(i)!==undefined;i++)l.push(d.get(i));return l},va=(n,b)=>T.get(n).get("mettre")(b),der=()=>dits().at(-1);
UI.set("bascule",false);va("courir",true);dire(der()==="allure:sprint","tenir : court");va("courir",false);dire(der()==="allure:marche","lâcher : marche");
UI.set("bascule",true);va("courir",true);va("courir",false);dire(der()==="allure:sprint","bascule : un appui, il court encore");va("discret",true);va("discret",false);dire(der()==="allure:discret","l'autre bouton remplace la course");va("discret",true);va("discret",false);dire(der()==="allure:marche","second appui : marche");
let roue=[];UI.set("roue",(o,c)=>{roue.push([o,c]);UI.set("roueOuverte",o)});UI.set("derniereEmote","emote_x");M.game.GetService("UserInputService").pr.PreferredInput=M.G.t.Enum.PreferredInput.KeyboardAndMouse;
{const n=dits().length;va("danser",true);t+=.1;va("danser",false);passer(.3);dire(dits().length===n&&!roue.length,"un raton en partie : B ne fait plus rien")}g.joueur.SetAttribute("Role","proprio");va("danser",true);t+=.1;va("danser",false);dire(der()==="emote:emote_x"&&!roue.length,"B bref : la dernière emote");passer(.3);dire(!roue.length,"et la roue ne s'ouvre pas après coup");
va("danser",true);passer(.3);dire(roue.length===1&&roue[0][0]===true,"B maintenu : la roue");va("danser",false);dire(roue.at(-1)[0]===false&&roue.at(-1)[1]===true,"relâché : le choix part");
