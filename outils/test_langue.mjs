// L'anglais : chaque texte écrit dans les scripts a sa traduction (liste de ce qui manque), et quelques phrases composées.
import fs from"fs";import*as M from"./monde.mjs";await import("./gui.mjs");
const T=new Set();for(const f of["Config","Catalogue","Hud.client","Menu.client","Client.client","Partie","Maison.server","Economie","Salon","Hub"])for(const l of fs.readFileSync(`../${f}.luau`,"utf8").split("\n")){let q=null,c="";for(let i=0;i<l.length;i++){const x=l[i];if(q){if(x==="\\"){c+=l[i+1]==="n"?"\n":l[i+1];i++}else if(x===q){if(/warn\(|error\(|assert\(|print\(/.test(l)===false)T.add(c);q=null}else c+=x}else if(/["'`]/.test(x)){q=x;c=""}else if(l.startsWith("--",i))break}}
const L=[...T].filter(t=>/[éèàêçùôîœ«]|[a-z]' ?[a-z]|\b(le|la|les|un|une|des|du|pour|est|tu|ton|avec|et|sac|partie|pièces|objets)\b/i.test(t)&&/[ é!]/.test(t)&&!/^rbx|_/.test(t));
M.G.t.liste=()=>M.tab(L);const R=[];M.G.t.rendre=(a,b)=>{R.push([a,b])};
M.charger("langue",`local UI = require(game:GetService("ReplicatedStorage"):WaitForChild("Interface")) for _, t in liste() do rendre(t, UI.traduire(t)) end
for fr, en in { ["Bob est en cage à la cave ! 45 s pour le libérer"] = "Bob is caged in the basement! 45 s to free them", ["Le cerf est réveillé… COUREZ !"] = "The Deer is awake… RUN!", ["Commande spéciale : payé triple"] = "Special order: pays triple",
	["LE CHÂTEAU"] = "THE CASTLE", ["Livre 25 objets"] = "Deliver 25 items", ["à terre, 9 s"] = "down, 9 s", ["  Jouer "] = "  Play ", ["Vase Ming, $42"] = "Ming vase, $42" } do assert(UI.traduire(fr) == en, fr .. " -> " .. UI.traduire(fr)) end`);
const m=R.filter(([a,b])=>a===b);for(const[a]of m)console.log("manque",JSON.stringify(a));console.log(R.length,"textes,",m.length,"sans traduction");
