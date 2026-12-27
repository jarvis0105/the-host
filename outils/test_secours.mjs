// test_secours.mjs : le script Client est arrêté ; le HUD doit montrer le chasseur, puis dire « vu » au serveur.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const tk=M.G.t.task.t||M.G.t.task,dit=[];let t=100;M.G.t.os.clock=()=>t;const avis=[];M.G.t.warn=x=>avis.push(x);
g.tableau.SetAttribute("Lieu","manoir");g.joueur.SetAttribute("EnPartie",true);g.joueur.SetAttribute("Role","intrus");M.charger("Hud.client.luau");
tk.delay=(d,f,...a)=>{t+=d;M.R.c(f,a,0)};tk.wait=d=>{t+=Math.max(d||.016,.016);return d};const F=M.Inst.prototype.FireServer;M.Inst.prototype.FireServer=function(q,...a){dit.push(q);return F?.call(this,q,...a)};
let portrait=0;const E=M.Inst.prototype.ecrit;M.Inst.prototype.ecrit=function(k,v){if(k==="Name"&&/^Portrait_chasseur/.test(v))portrait++;return E.call(this,k,v)};
M.RS.FindFirstChild("PasChezMoi").desc().find(x=>x.pr.Name==="Effet").ev.OnClientEvent.tirer("attrape",undefined,true,"gorge");
const ok=portrait>0&&dit.includes("vu")&&avis.some(x=>/Client arrêté/.test(x));console.log(ok?"ok le HUD prend le relais":"ECART",portrait,dit.join(),avis.join());process.exit(ok?0:1)
