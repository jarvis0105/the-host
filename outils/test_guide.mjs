// Le guide de la première visite : il s'ouvre tout seul, éclaire de vraies choses, suit ce que fait le joueur, et libère le départ à la fin.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import{poser,boite}from"./boites.mjs";
const j=g.joueur,h=new M.Inst("Part"),p=new M.Inst("Model");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.ecrit("Parent",p);j.ecrit("Character",p);
for(const[k,v]of Object.entries({Preference:"auto",Classe:"Brain"}))j.SetAttribute(k,v);M.hooks.maxAttentes=3;M.Inst.prototype.GetImageForKeyCode=()=>"";M.Inst.prototype.GetFocusedTextBox=()=>undefined;
const d=M.workspace.ch.find(x=>x.pr.Name==="Decor")??new M.Inst("Folder"),r=new M.Inst("Model"),axe=new M.Inst("Part");d.pr.Name="Decor";r.pr.Name="Roue";axe.pr.CFrame=new M.CF(new M.V(40,8,150));axe.ecrit("Parent",r);r.pr.PrimaryPart=axe;r.ecrit("Parent",d);if(!d.par)d.ecrit("Parent",M.workspace);
const V=M.workspace.pr.CurrentCamera.pr.ViewportSize;poser(V.constructor);
{const f=M.hooks.infos;M.hooks.infos=(...a)=>{const i=f(...a);i?.get("reglages")?.set("tuto",false);return i}}M.services.RunService??=M.game.GetService("RunService");
M.charger("Menu.client.luau");const act=g.canal.FindFirstChild("Action");act.envois=[];let rate=0;const dire=(b,s)=>{console.log(b?"ok":"RATE",s);if(!b)rate++};
j.SetAttribute("FicheChargee",true);
const ecr=n=>g.ecran.ch.find(e=>e.pr.Name===n),carte=ecr("Guide"),voile=ecr("GuideVoile"),textes=()=>carte.desc().filter(x=>x.c==="TextLabel").map(x=>x.pr.Text),rang=()=>textes().find(t=>/\d+ \/ \d+$/.test(t))??"0 / 0",pas=()=>+rang().match(/(\d+) \/ /)[1],total=+rang().match(/\/ (\d+)/)[1];
const image=()=>{for(let k=0;k<40;k++)M.services.RunService.ev.RenderStepped.tirer(.05)},halo=()=>voile.ch.find(x=>x.c==="Frame"),clic=t=>{let q=carte.desc().find(x=>x.c==="TextLabel"&&x.pr.Text===t&&x.par.c==="TextButton");while(q&&q.c!=="TextButton")q=q.par;q.ev.Activated.tirer()},cartes=[],va=n=>M.charger("rejouer",`require(game:GetService("ReplicatedStorage"):WaitForChild("Interface")).guider(${n})`);
dire(carte.pr.Enabled===true&&pas()===1,"première visite : il s'ouvre seul");dire(total>=5&&total<=7,total+" étapes");dire(act.envois.some(e=>e[0]==="occupe"&&e[1]===true),"le départ attend");
const suites=["Commencer","Suivant","Ouvrir","Suivant","Suivant","Suivant","Terminer"],cibles=[2,3,4,7],ordre=[];
for(const[k,t]of suites.entries()){image();const e=halo(),b=boite(e),cible=cibles.includes(pas()),c=boite(carte.ch.find(x=>x.c==="Frame"));cartes.push(Math.round(c.y));ordre.push(rang().split("  ")[0]);
 dire(pas()===k+1&&(e.pr.Visible!==false)===cible&&(!cible||b.x>-20&&b.y>-20&&b.x+b.l<V.X+20&&b.y+b.h<V.Y+20&&b.l>30),"étape "+(k+1)+" : "+(cible?`éclaire ${Math.round(b.l)} × ${Math.round(b.h)}`:"sans cible"));if(k===6)act.envois=[];clic(t)}
dire(new Set(cartes).size===1,"la carte ne bouge pas : "+[...new Set(cartes)]);dire([...new Set(ordre)].length===3&&ordre.join()===[...ordre].sort((a,b)=>ordre.indexOf(a)-ordre.indexOf(b)).join(),"trois blocs à la suite : "+[...new Set(ordre)]);
dire(!carte.pr.Enabled&&!voile.pr.Enabled&&act.envois.some(e=>e[0]==="occupe"&&e[1]===false)&&act.envois.some(e=>e[0]==="reglage"),"fini : tout s'éteint, le départ est libre, on ne le reverra pas");
va(3);ecr("Hub").desc().find(x=>x.pr.Name==="Dock_quetes").ev.Activated.tirer();image();dire(pas()===4,"il ouvre lui-même la page : le guide suit");
M.services.UserInputService.ev.InputBegan.tirer({KeyCode:M.G.t.Enum.KeyCode.N},false);dire(!carte.pr.Enabled,"N : passer");
ecr("Hub").desc().find(x=>x.pr.Name==="RevoirGuide").ev.Activated.tirer();dire(carte.pr.Enabled&&pas()===1,"« ? » : on le revoit");
va(2);j.SetAttribute("EnPartie",true);dire(!carte.pr.Enabled,"la partie commence : il s'efface");
console.log(rate?rate+" RATE":"TOUT BON : guide");process.exit(rate?1:0);
