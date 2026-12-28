// Le second saut en l'air, sur le vrai script Client : appui rapide, appui trop tôt, souffle presque vide, Saut tenu.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const j=g.joueur,mk=(c,n,p)=>{const x=new M.Inst(c);x.pr.Name=n;x.ecrit("Parent",p);return x},p=mk("Model","Moi",M.workspace),h=mk("Part","HumanoidRootPart",p),hu=mk("Humanoid","Humanoid",p),E=M.G.t.Enum,U=M.services.UserInputService??M.game.GetService("UserInputService");
h.pr.CFrame=new M.CF(new M.V(0,6,0));h.pr.Size=new M.V(2,2,1);h.pr.AssemblyLinearVelocity=new M.V(0,5,0);h.pr.Anchored=false;hu.pr.MoveDirection=new M.V(0,0,-1);hu.pr.HipHeight=2;j.ecrit("Character",p);M.hooks.maxAttentes=3;M.Inst.prototype.GetFocusedTextBox=()=>undefined;
let t=100;const os=M.G.t.os;(os.t??os).clock=()=>t;try{M.charger("Client.client.luau")}catch(e){console.log("CHARGEMENT",e.message.slice(0,200))}
const act=g.canal.FindFirstChild("Action"),bat=()=>M.services.RunService.ev.Heartbeat.tirer(.016),sol=o=>{hu.pr.FloorMaterial=E.Material[o?"Wood":"Air"]},touche=()=>U.ev.InputBegan.tirer({KeyCode:E.KeyCode.Space},false),tenu=()=>U.ev.JumpRequest?.tirer();let rate=0;
const essai=(nom,f,veut)=>{t+=20;sol(true);bat();act.envois=[];j.SetAttribute("Endurance",100);f();const n=act.envois.filter(e=>e[0]==="plongeon").length;const b=n===veut;if(!b)rate++;console.log(b?"ok":"RATE",nom,n)};
for(const[k,v]of[["EnPartie",true],["Role","intrus"],["Statut","actif"]])j.SetAttribute(k,v);U.pr.PreferredInput=E.PreferredInput.KeyboardAndMouse;
const decolle=()=>{touche();tenu();t+=.02;sol(false);bat()},passe=s=>{for(let k=0;k<s/.016;k++){t+=.016;bat()}};
essai("un saut, puis un appui",()=>{decolle();passe(.25);touche()},1);
essai("double appui très rapide : gardé, puis joué",()=>{decolle();t+=.03;touche();passe(.2)},1);
essai("Saut tenu : pas de plongeon",()=>{decolle();for(let k=0;k<30;k++){t+=.016;tenu();bat()}},0);
essai("Saut tenu puis relâché et repris aussitôt",()=>{decolle();for(let k=0;k<12;k++){t+=.016;tenu();bat()}t+=.03;touche();tenu();bat()},1);
essai("souffle presque vide",()=>{decolle();j.SetAttribute("Endurance",10);passe(.25);touche()},1);
essai("à bout de souffle",()=>{decolle();j.SetAttribute("Endurance",2);passe(.25);touche();passe(.3)},0);
essai("pas deux de suite",()=>{decolle();passe(.25);touche();passe(.3);touche();passe(.3)},1);
essai("au sol : un simple saut",()=>{touche();passe(.2)},0);
U.pr.PreferredInput=E.PreferredInput.Touch;essai("au doigt : deux appuis",()=>{tenu();t+=.02;sol(false);bat();passe(.2);tenu()},1);
console.log(rate?rate+" RATE":"TOUT BON : double saut");process.exit(rate?1:0);
