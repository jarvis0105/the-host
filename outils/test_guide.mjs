// Le guide de la première visite : il s'ouvre tout seul, éclaire de vraies choses, suit ce que fait le joueur, et libère le départ à la fin.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import{poser,boite}from"./boites.mjs";
const j=g.joueur,h=new M.Inst("Part"),p=new M.Inst("Model");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.ecrit("Parent",p);j.ecrit("Character",p);
for(const[k,v]of Object.entries({Preference:"auto",Classe:"Brain"}))j.SetAttribute(k,v);M.hooks.maxAttentes=3;M.Inst.prototype.GetImageForKeyCode=()=>"";M.Inst.prototype.GetFocusedTextBox=()=>undefined;
const d=M.workspace.ch.find(x=>x.pr.Name==="Decor")??new M.Inst("Folder"),r=new M.Inst("Model"),axe=new M.Inst("Part");d.pr.Name="Decor";r.pr.Name="Roue";axe.pr.CFrame=new M.CF(new M.V(40,8,150));axe.ecrit("Parent",r);r.pr.PrimaryPart=axe;r.ecrit("Parent",d);if(!d.par)d.ecrit("Parent",M.workspace);
const V=M.workspace.pr.CurrentCamera.pr.ViewportSize;poser(V.constructor);
{const f=M.hooks.infos;M.hooks.infos=(...a)=>{const i=f(...a);i?.get("reglages")?.set("tuto",false);return i}}M.services.RunService??=M.game.GetService("RunService");
M.charger("Menu.client.luau");const act=g.canal.FindFirstChild("Action");act.envois=[];let rate=0;const dire=(b,s)=>{console.log(b?"ok":"RATE",s);if(!b)rate++};
j.SetAttribute("FicheChargee",true);
const ecr=n=>g.ecran.ch.find(e=>e.pr.Name===n),carte=ecr("Guide"),voile=ecr("GuideVoile"),textes=()=>carte.desc().filter(x=>x.c==="TextLabel").map(x=>x.pr.Text),rang=()=>textes().find(t=>/^\d+\/\d+$/.test(t))??"0/0",pas=()=>+rang().split("/")[0],total=+rang().split("/")[1],cam=M.workspace.pr.CurrentCamera;
const image=()=>{for(let k=0;k<40;k++)M.services.RunService.ev.RenderStepped.tirer(.05)},halo=()=>voile.ch.filter(x=>x.c==="Frame")[1],clic=t=>{let q=carte.desc().find(x=>x.c==="TextLabel"&&x.pr.Text===t&&x.par.c==="TextButton");while(q&&q.c!=="TextButton")q=q.par;q.ev.Activated.tirer()},va=n=>M.charger("rejouer",`require(game:GetService("ReplicatedStorage"):WaitForChild("Interface")).guider(${n})`),hub=n=>ecr("Hub").desc().find(x=>x.pr.Name===n),boiteC=()=>boite(carte.ch.find(x=>x.c==="Frame"));
dire(carte.pr.Enabled===true&&pas()===1,"première visite : il s'ouvre seul");dire(total===6,total+" étapes");dire(act.envois.some(e=>e[0]==="occupe"&&e[1]===true),"le départ attend");dire(cam.pr.CameraType?.Name==="Scriptable","le hall est vu d'en face");
const suites=["Commencer","Suivant","Suivant","Suivant","Suivant","Compris"];
for(const[k,t]of suites.entries()){image();const e=halo(),b=boite(e),cible=k>0,c=boiteC();
 dire(pas()===k+1&&(e.pr.Visible!==false)===cible&&(!cible||b.x>-20&&b.y>-20&&b.x+b.l<V.X+20&&b.y+b.h<V.Y+20&&b.l>30),"étape "+(k+1)+" : "+(cible?`éclaire ${Math.round(b.l)} × ${Math.round(b.h)}`:"sans cible"));dire(c.y>0&&c.y+c.h<=V.Y-58&&(!cible||b.y+b.h<c.y+8||b.y>c.y+c.h-8),"la carte est à l'écran et ne cache pas la cible "+[c.y,c.y+c.h,b.y,b.y+b.h].map(Math.round));if(k===5)act.envois=[];clic(t)}
dire(!carte.pr.Enabled&&!voile.pr.Enabled&&act.envois.some(e=>e[0]==="occupe"&&e[1]===false)&&act.envois.some(e=>e[0]==="reglage"),"fini : tout s'éteint, le départ est libre, on ne le reverra pas");dire(cam.pr.CameraType?.Name==="Custom","la caméra est rendue");dire(boite(hub("Dock_quetes")).l>0&&hub("Dock_quetes").par.par.pr.Visible!==false,"le menu est revenu");
va(3);hub("Dock_quetes").ev.Activated.tirer();image();dire(pas()===3,"il ouvre la page : le guide attend");t0:{const m=M.RS.ch.find(e=>e.pr.Name==="TrashBanditsMenu").ch.find(e=>e.pr.Name==="Menu");m.ev.Pressed.tirer();image();dire(pas()===4,"page refermée : la suite")}
M.services.UserInputService.ev.InputBegan.tirer({KeyCode:M.G.t.Enum.KeyCode.N},false);dire(!carte.pr.Enabled,"N : passer");va(2);clic("×");dire(!carte.pr.Enabled,"× : passer");
hub("RevoirGuide").ev.Activated.tirer();dire(carte.pr.Enabled&&pas()===1,"« ? » : on le revoit");
va(2);j.SetAttribute("EnPartie",true);dire(!carte.pr.Enabled&&cam.pr.CameraType?.Name==="Custom","la partie commence : il s'efface");
console.log(rate?rate+" RATE":"TOUT BON : guide");process.exit(rate?1:0);
