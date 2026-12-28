// Le serveur ne répond pas pendant le chargement, comme dans Roblox : un script qui comptait sur sa réponse s'arrêtait là, et l'écran du hall ne s'éteignait plus jamais.
// Les trois scripts d'affichage ensemble, à chaque moment d'une partie : jamais l'écran du hall et celui de la partie à la fois. DIRE=1 : tout ce qui se voit.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const j=g.joueur,A=(k,v)=>j.SetAttribute(k,v),T=(k,v)=>g.tableau.SetAttribute(k,v);M.Inst.prototype.GetImageForKeyCode=()=>"";M.Inst.prototype.GetFocusedTextBox=()=>undefined;M.hooks.maxAttentes=3;
for(const[k,v]of Object.entries({FicheChargee:true,Preference:"auto",EnFile:true,Chance:31}))A(k,v);
const p=new M.Inst("Model"),h=new M.Inst("Part");p.pr.Name="Moi";h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.pr.AssemblyLinearVelocity=new M.V();h.ecrit("Parent",p);p.ecrit("Parent",M.workspace);j.ecrit("Character",p);
M.CF.prototype.ToOrientation??=()=>[0,0,0];M.Inst.prototype.BindToRenderStep=()=>{};M.game.GetService("Lighting").pr.ExposureCompensation??=0;M.workspace.pr.CurrentCamera.pr.FieldOfView=70;if(!M.RS.FindFirstChild("Marteau")){const m=new M.Inst("Model");m.pr.Name="Marteau";new M.Inst("Part").ecrit("Parent",m);m.ecrit("Parent",M.RS)}
{const u=M.game.GetService("UserInputService"),E=M.G.t.Enum;u.pr.PreferredInput=E.PreferredInput[process.env.DOIGT?"Touch":"KeyboardAndMouse"]??E.PreferredInput.t?.[process.env.DOIGT?"Touch":"KeyboardAndMouse"]}
const infos=g.canal.FindFirstChild("Infos"),repond=infos.InvokeServer;let charge=true;infos.InvokeServer=function(...a){return charge?undefined:repond?.apply(this,a)};
(await import("./boites.mjs")).poser(M.workspace.pr.CurrentCamera.pr.ViewportSize.constructor);
for(const f of["Hud.client.luau","Menu.client.luau","Client.client.luau"]){try{M.charger(f)}catch(e){console.log("RATE",f,e.message.slice(0,200));process.exitCode=1}}
charge=false;
const vu=x=>{for(let q=x;q;q=q.par){if(q.c==="ScreenGui")return q.pr.Enabled!==false;if(q.pr.Visible===false)return false}return false};
const parEcran=()=>{const o={};for(const s of g.ecran.ch.filter(x=>x.c==="ScreenGui")){const l=s.desc().filter(x=>x.pr.Size&&(/^Text/.test(x.c)&&x.pr.Text&&(x.pr.TextTransparency??0)<1||/^Image/.test(x.c)&&(x.pr.ImageTransparency??0)<1||/Frame|Button/.test(x.c)&&(x.pr.BackgroundTransparency??0)<.98)&&vu(x)).map(x=>x.pr.Text||x.pr.Name+"*");if(l.length)o[s.pr.Name]=l}return o};
const HALL=o=>(o.Hub||[]).some(x=>/^je suis prêt|^Boutique$/i.test(x)),JEU=o=>Object.entries(o).some(([k,l])=>/^(Hud|Jeu|Mort|Fantome|Voiles)/i.test(k)&&l.length);
let mal=0;const voir=nom=>{const o=parEcran(),b=HALL(o)&&JEU(o);if(b)mal++;console.log(b?"RATE":"ok",nom,HALL(o)?"hall":"",JEU(o)?"partie":"");if(process.env.DIRE||b)for(const[k,l]of Object.entries(o))console.log("    ",k,":",l.join(" | ").slice(0,200))};
voir("arrivée au hall");T("Depart",9);voir("compte à rebours");
T("Depart",undefined);T("Lieu","manoir");A("Role","intrus");A("Statut","actif");A("EnPartie",true);T("EnManche",true);T("Reste",95);T("Libres",3);voir("en partie, voleur");
A("Poche",30);A("Statut","choix");voir("pris");A("Statut","actif");voir("réanimé");
A("Statut","attrape");voir("éliminé");A("EnPartie",false);voir("éliminé, au hall");A("Regarde",true);voir("fantôme");T("Reste",60);T("Libres",1);voir("fantôme, le temps passe");A("Regarde",undefined);voir("rentré au hall pendant la partie");T("Reste",40);T("Libres",0);voir("au hall, le temps passe");
T("EnManche",false);A("Film",true);voir("fête");A("Film",undefined);A("Role","");A("Statut",undefined);voir("retour au hall");T("Depart",20);voir("prochain départ");
A("Role","proprio");A("EnPartie",true);T("EnManche",true);T("Depart",undefined);voir("en partie, chasseur");A("Role","");A("EnPartie",false);T("EnManche",false);voir("fin, chasseur");
console.log(mal?"RATE":"TOUT BON : jamais les deux écrans");process.exit(mal||process.exitCode?1:0);
