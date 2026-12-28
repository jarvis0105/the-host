// La peur par l'oreille (UI.hanter) : on l'entend respirer de près, jamais en embuscade ; des bruits au loin seulement s'il n'est pas là ; un silence quand on l'a semé.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const V=M.V,CF=M.CF,j=g.joueur,ws=M.workspace,mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x};
const UI=M.charger("Interface.luau")[0],f=M.charger("Config.luau")[0].get("Frayeurs");let t=100;M.G.t.os.clock=()=>t;M.game.GetService("ContentProvider").PreloadAsync=()=>{};M.game.GetService("Players").GetPlayerFromCharacter=()=>undefined;
const cam=ws.pr.CurrentCamera;cam.pr.CFrame=new CF(new V(0,5,0));const bot=mk("Model","Cerf",ws),h=mk("Part","HumanoidRootPart",bot);bot.AddTag("CerfBot");h.pr.Position=new V(200,4,0);h.pr.CFrame=new CF(h.pr.Position);
const H=UI.get("hanter")(f)[0],va=(d)=>{h.pr.Position=new V(d,4,0);h.pr.CFrame=new CF(h.pr.Position);for(let k=0;k<4;k++){t+=.3;H.get("tic")()}},sons=p=>p.ch.filter(x=>x.c==="Sound"),loin=()=>ws.ch.filter(x=>x.pr.Name==="AuLoin");
let ko=0;const veut=(n,o)=>{if(!o)ko++;console.log(o?"ok":"ECART",n)};
H.get("tic")();veut("hors partie : rien",!sons(h).length&&!loin().length);
H.get("entrer")("cerf",true);va(80);veut("loin : pas de souffle",!sons(h).length);va(20);const s=sons(h)[0];veut("près : il respire",s&&s.pr.Looped&&s.pr.SoundId.endsWith(String(M.charger("Config.luau")[0].get("Effets").get("souffle"))));va(18);veut("un seul souffle",sons(h).length===1);
{const hasard=M.G.t.math.random,dits=[],tirer=v=>{M.G.t.math.random=(a,b)=>a===undefined?v:1};UI.set("dire",(...a)=>{dits.push(a);return[1]});
 tirer(.1);t+=90;va(18);veut("il parle, de là où il est",dits.length===1&&dits[0][0]==="chasseur"&&dits[0][1]==="rode"&&dits[0][2]===h);va(18);veut("une seule à la fois",dits.length===1);
 dits.length=0;t+=90;va(90);veut("loin : une voix de nulle part",dits.length===1&&dits[0][0]==="chasseur"&&!dits[0][2]);dits.length=0;tirer(.9);t+=90;va(18);veut("ou soi-même",dits.length===1&&dits[0][0]==="copain"&&dits[0][1]==="pres");
 veut("rien d'écrit à l'écran",!g.joueur.desc().some(x=>x.pr.Name==="Murmure"));dits.length=0;H.get("poursuite")(true);const k=dits.length;t+=90;va(18);veut("en pleine poursuite, il ne rôde plus",dits.length===k&&!dits.some(d=>d[1]==="rode"));H.get("poursuite")(false);M.G.t.math.random=hasard}bot.SetAttribute("Embuscade",true);va(10);veut("embuscade : plus un bruit",!sons(h).length);bot.SetAttribute("Embuscade",undefined);
va(20);{const avant=loin().length;t+=60;va(20);veut("rien au loin tant qu'il est là",loin().length===avant)};va(90);t+=60;va(90);const l=loin();veut("un bruit au loin",l.length>=1&&l.length<=4&&l.every(p=>{const q=p.pr.CFrame.p,d=Math.hypot(q.X,q.Z);return d>45&&d<55&&q.Z>-12}));
const n=UI.get("son");let vus=[];const fond=()=>M.modules;H.get("poursuite")(true);H.get("poursuite")(true);const n1=loin().length;t+=120;va(90);veut("poursuivi : rien au loin",loin().length===n1);H.get("poursuite")(false);va(90);
H.get("entrer")("creature",true);va(20);veut("la Créature a son souffle",sons(h).length===1&&sons(h)[0].pr.SoundId.endsWith("9113983944"));H.get("entrer")("cerf",false);va(20);veut("le chasseur ne s'entend pas lui-même",!sons(h).length);
H.get("entrer")("bouffon",true);va(20);H.get("sortir")();veut("sorti : plus rien",!sons(h).length);const m=loin().length;t+=200;va(200);veut("sorti : rien au loin",loin().length===m);
console.log(ko?ko+" ÉCART(S)":"TOUT BON : frayeur");process.exit(ko?1:0);
