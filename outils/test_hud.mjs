// Le HUD traverse une partie entière : chaque état de joueur, chaque sac, les deux rôles, clavier / manette / doigt. Une erreur Luau arrête le test.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const j=g.joueur,E=M.G.t.Enum,u=M.game.GetService("UserInputService");M.Inst.prototype.GetImageForKeyCode=()=>"rbxasset://bouton.png";M.hooks.maxAttentes=16;
const joueurs=["Ana","Bob","Zoé"].map((nom,k)=>{const o=new M.Inst("Player");Object.assign(o.pr,{Name:nom,DisplayName:nom,UserId:k+2});o.SetAttribute("Role","intrus");return o});
const c=new M.Inst("Model"),h=new M.Inst("Part");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,0));h.pr.AssemblyLinearVelocity=new M.V(20,0,0);h.ecrit("Parent",c);j.ecrit("Character",c);
M.charger("Hud.client.luau");const ev=g.canal.FindFirstChild("Effet").ev.OnClientEvent,hb=M.services.RunService.ev.Heartbeat;
let t=1e4;const os=M.G.t.os,horloge=os.t?os.t:os;const vrai=horloge.clock;horloge.clock=()=>t;const pas=()=>{M.hooks.attentes=0;t+=.1;hb.tirer(.1)};
M.Inst.prototype.GetServerTimeNow=()=>t;if(Object.hasOwn(M.workspace,"GetServerTimeNow"))M.workspace.GetServerTimeNow=()=>t;
const ecran=n=>g.ecran.FindFirstChild(n),textes=x=>x.ch.flatMap(e=>[...(e.pr.Visible===false?[]:[e.pr.Text||"",...textes(e)])]).filter(Boolean);
const veut=(q,s,oui=true)=>{if(textes(ecran(q)).some(x=>String(x).includes(s))!==oui)throw Error(`${q} : « ${s} » ${oui?"absent":"présent"} dans ${textes(ecran(q)).join(" | ")}`)};
const places=(n,max)=>{const l=ecran("HudRaton").desc().filter(x=>x.pr.Size?.X?.Offset===20&&x.pr.Size?.Y?.Offset===3&&x.pr.Visible!==false),p=l.filter(x=>!x.pr.BackgroundTransparency).length;if(l.length!==max||p!==n)throw Error(`sac : ${p}/${l.length} au lieu de ${n}/${max}`)};
const T=(k,v)=>g.tableau.SetAttribute(k,v),A=(k,v)=>j.SetAttribute(k,v),n=()=>M.workspace.GetServerTimeNow();
for(const mode of["KeyboardAndMouse","Gamepad","Touch"]){u.pr.PreferredInput=E.PreferredInput[mode]??E.PreferredInput.t?.[mode];
 // raton
 M.hooks.joueurs=[j,...joueurs];joueurs.forEach(o=>{o.SetAttribute("Statut","actif");o.SetAttribute("Vie",4)});
 for(const[k,v]of[["Role","intrus"],["Statut","actif"],["Classe","Carry"],["Vie",4],["EnPartie",true]])A(k,v);T("Argent",0);T("Libres",3);T("Alarme",undefined);T("EnManche",true);T("Lache",n()+6);T("Reste",200);pas();veut("Hud","$0");veut("HudRaton","Il part en chasse dans 6 s");T("Lache",n()-1);pas();
 veut("Hud","3:20");veut("Hud","Cherche ce qui brille");A("SacMax",5);A("Sac","Télé:2:40|Console:1:28");pas();places(3,5);veut("HudRaton","$68");veut("Hud","Cherche ce qui brille",false);veut("Hud","Mets ton butin à l'abri");T("Alarme",true);pas();veut("Hud","ton sac compte aussi");T("Alarme",undefined);pas();
 A("Sac","Diadème maudit:3:120|Télé:2:40");pas();places(5,5);veut("Hud","Sac plein");A("Sac","");T("Argent",160);ev.tirer("livre",160);pas();veut("Hud","$160");places(0,5);
 // caché : l'air s'épuise
 A("Air",n()+14);A("Cache",true);pas();veut("HudRaton","Ton souffle");A("Cache",undefined);pas();veut("HudRaton","Ton souffle",false);
 // l'aide : la touche de l'appareil, dix secondes, et la consigne de la cage passe avant
 for(const id of M.charger("Config.luau")[0].get("Aides").m.keys()){ev.tirer("aide",id);pas();const l=textes(ecran("Hud")).join(" ");if(/[{}]/.test(l))throw Error("touche non remplacée : "+l)}
 ev.tirer("aide","butin");pas();veut("Hud",{KeyboardAndMouse:"maintiens E",Gamepad:"maintiens X",Touch:"garde le doigt dessus"}[mode]);A("Consigne","Attention !");pas();veut("Hud","Attention !");A("Consigne",undefined);
 ev.tirer("aide","sac");pas();veut("Hud","Fais plusieurs");t+=11;pas();veut("Hud","Livre en plusieurs",false);
 // l'œil au trésor : rien sans l'outil ; il montre le plus cher qui tient dans le sac, et suit ce qui reste de place
 {const cs=M.game.GetService("CollectionService"),mk=(v,pl,x,y)=>{const o=new M.Inst("Part");o.pr.CFrame=new M.CF(new M.V(x,y,0));o.pr.Position=o.pr.CFrame.p;o.SetAttribute("Valeur",v);o.SetAttribute("Places",pl);o.tags.add("Butin");o.ecrit("Parent",M.workspace);return o},l=[mk(40,1,-30,4),mk(120,3,30,4),mk(90,1,0,18)];
  A("SacMax",3);A("Sac","");pas();veut("HudRaton","Trésor",false);A("Outil","outil_oeil");pas();
  const doigt=mode==="Touch",filon=()=>ecran("HudRaton").desc().find(x=>x.pr.Rotation!==undefined&&x.pr.Size?.X?.Offset===58&&x.pr.ZIndex===5);if(!doigt)veut("HudRaton","Trésor");if(!filon()?.pr.Visible||Math.abs(filon().pr.Rotation+90)>1)throw Error("filon : "+filon()?.pr.Rotation);
  A("Sac","Vase:1:42");pas();if(!doigt){veut("HudRaton","Trésor",false);veut("HudRaton","Camionnette")}A("Sac","");l[1].Destroy();pas();if(!doigt)veut("HudRaton","En haut");
  A("Outil",undefined);pas();if(filon()?.pr.Visible)throw Error("filon sans outil");l.forEach(o=>o.Destroy());A("SacMax",5);pas()}
 for(const a of["sprint","marche"]){A("Allure",a);pas()}for(const d of[.9,.6,.2,1]){A("Danger",d);pas();for(const m of["COUCOU","Ça "])veut("HudRaton",m,false)}pas();
 joueurs[0].SetAttribute("Statut","aterre");joueurs[0].SetAttribute("DeboutA",n()+9);joueurs[1].SetAttribute("Statut","choix");joueurs[2].SetAttribute("Statut","attrape");pas();veut("HudRaton","à terre, 9 s");veut("HudRaton",": pris");veut("HudRaton","éliminé");
 joueurs[0].SetAttribute("Statut","actif");pas();veut("HudRaton","9 s",false);A("Statut","aterre");A("DeboutA",n()+7);A("Vie",1);pas();veut("HudRaton","Debout dans");A("Statut","actif");pas();veut("HudRaton","Debout dans",false);ev.tirer("entendu");
 for(const[k,v]of[["Marteau",true],["Projectile",true],["Marteau",undefined],["Projectile",undefined],["Recharge1",n()+5]]){A(k,v);pas()}
 // fin, place, puis cerf
 A("EnPartie",false);for(const k of["Vie","Sac","SacMax","Statut","Recharge1","Classe"])A(k,undefined);pas();T("Argent",0);
 joueurs.forEach(o=>o.SetAttribute("Statut","actif"));A("Role","proprio");A("Reveil",n()+13);A("EnPartie",true);pas();veut("HudCerf","Tu les laisses entrer");veut("HudCerf","Flair :");veut("Hud","Attrape-les tous avant 0:00");veut("Hud","3 ratons");
 A("Reveil",n()-20);pas();veut("HudCerf","Tu les laisses entrer",false);veut("HudCerf","Flair :",false);
 for(const p of[1,2,3,0]){A("Proximite",p);pas();for(const m of["COUCOU","Un raton est proche"])veut("HudCerf",m,false)}A("Bruit",1);ev.tirer("leurre",new M.V(0,4,-60));pas();t+=5;pas();
 joueurs[0].SetAttribute("Statut","aterre");joueurs[0].SetAttribute("DeboutA",n()+9);joueurs[1].SetAttribute("Statut","choix");pas();joueurs[1].SetAttribute("Statut","actif");joueurs[2].SetAttribute("Statut","attrape");pas();veut("HudCerf","éliminé");veut("HudCerf",": pris",false);veut("HudCerf","à terre, 9 s");
 {const o=joueurs[0],p=new M.Inst("Model"),q=new M.Inst("Part");q.pr.Name="HumanoidRootPart";q.pr.CFrame=new M.CF(new M.V(20,4,0));q.ecrit("Parent",p);o.ecrit("Character",p);const L=()=>p.FindFirstChild("Lueur")?.pr.Enabled===true,test=(q,v)=>{pas();if(L()!==v)throw Error("lueur : "+q)};
  for(const[k,v]of[["Statut","actif"],["SacMax",3],["Allure","marche"],["Sac","Vase:1:42"]])o.SetAttribute(k,v);test("sac entamé",false);o.SetAttribute("Sac","Diadème:3:120");test("sac plein",true);o.SetAttribute("Statut","aterre");test("à terre",true);o.SetAttribute("Cache",true);test("caché",false);o.SetAttribute("Cache",undefined);q.pr.CFrame=new M.CF(new M.V(200,4,0));test("loin",false);q.pr.CFrame=new M.CF(new M.V(20,4,0));test("revenu",true);o.SetAttribute("Sac","");o.SetAttribute("Statut","actif");test("sans flair",false);o.SetAttribute("Revele",true);test("flairé",true);A("Role","intrus");test("vu par un copain",true);o.SetAttribute("Statut","aterre");o.SetAttribute("Revele",undefined);test("un copain ne voit pas le reste",false);A("Revele",true);pas();veut("HudRaton","Tu brilles");A("Revele",undefined);A("Fuite",true);pas();veut("HudRaton","La peur te donne");A("Fuite",undefined);pas();veut("HudRaton","La peur te donne",false);A("Role","proprio");test("à terre, encore",true);A("EnPartie",false);if(L())throw Error("lueur : hors partie");A("EnPartie",true);o.SetAttribute("Statut","actif");o.SetAttribute("Allure","marche");o.SetAttribute("Sac",undefined)}
 A("Recharge2",n()+14);pas();veut("HudCerf","Charge : fonce",false);A("Embuscade",true);A("EmbuscadeFin",n()+7);A("Recharge5",n()+32);pas();A("Embuscade",undefined);A("Pieges",3);T("Argent",80);t+=10;pas();veut("Hud","-$80");veut("Hud","Attrape-les tous",false);T("Alarme",true);pas();veut("Hud","tu les sens");T("Alarme",undefined);
 M.hooks.joueurs=[j,joueurs[0]];pas();veut("HudCerf","éliminé",false);A("EnPartie",false);for(const k of["Recharge2","Recharge5","Reveil","Pieges","Proximite"])A(k,undefined);pas();console.log("ok",mode)}
console.log("TOUT BON : HUD",[...M.avis].filter(x=>!/sans valeur|WaitForChild/.test(x)).join(" | "));
