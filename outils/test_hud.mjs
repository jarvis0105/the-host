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
const T=(k,v)=>g.tableau.SetAttribute(k,v),A=(k,v)=>j.SetAttribute(k,v),n=()=>M.workspace.GetServerTimeNow();
for(const mode of["KeyboardAndMouse","Gamepad","Touch"]){u.pr.PreferredInput=E.PreferredInput[mode]??E.PreferredInput.t?.[mode];
 // raton
 M.hooks.joueurs=[j,...joueurs];joueurs.forEach(o=>{o.SetAttribute("Statut","actif");o.SetAttribute("Vie",4)});
 for(const[k,v]of[["Role","intrus"],["Statut","actif"],["Classe","Carry"],["Vie",4],["EnPartie",true]])A(k,v);T("Argent",0);T("Libres",3);T("Alarme",undefined);T("EnManche",true);T("Lache",n()+6);T("Reste",200);pas();for(const x of["chasse","Partie en cours"]){veut("HudRaton",x,false);veut("Hud",x,false)}veut("Hud","3 survivants");T("Lache",n()-1);pas();
 veut("Hud","03:20");A("Poche",0);A("Poche",68);ev.tirer("piece",9,"Billets");ev.tirer("piece",22,"Montre");pas();veut("HudRaton","68");for(const x of["Mets ton butin","Premiers pas","Endurance","%","Camionnette"]){veut("Hud",x,false);veut("HudRaton",x,false)}
 A("Endurance",40);pas();veut("HudRaton","40",false);A("Poche",34);pas();veut("HudRaton","34");T("Alarme",true);pas();veut("Hud","Reste en vie",false);T("Alarme",undefined);pas();
 // caché : l'air s'épuise
 A("Air",n()+14);A("Cache",true);pas();A("Cache",undefined);pas();veut("HudRaton","Ton souffle",false);
 // l'œil au trésor : rien sans l'outil ; il montre la grosse pièce la plus proche
 {const mk=(v,x,y)=>{const o=new M.Inst("Part");o.pr.CFrame=new M.CF(new M.V(x,y,0));o.pr.Position=o.pr.CFrame.p;o.SetAttribute("Valeur",v);o.tags.add("Butin");o.ecrit("Parent",M.workspace);return o},l=[mk(4,-3,4),mk(40,30,4),mk(40,0,50)];
  pas();veut("HudRaton","Trésor",false);A("Outil","outil_oeil");pas();veut("HudRaton","Trésor");l[1].Destroy();pas();veut("HudRaton","En haut");
  A("Outil",undefined);pas();veut("HudRaton","Trésor",false);l.forEach(o=>o.Destroy());pas()}
 for(const a of["sprint","marche"]){A("Allure",a);pas()}for(const d of[.9,.6,.2,1]){A("Danger",d);pas();for(const m of["COUCOU","Ça "])veut("HudRaton",m,false)}pas();
 joueurs[0].SetAttribute("Statut","aterre");joueurs[0].SetAttribute("DeboutA",n()+9);joueurs[1].SetAttribute("Statut","choix");joueurs[2].SetAttribute("Statut","attrape");pas();for(const q of["Hud","HudRaton"])for(const o of joueurs)veut(q,o.pr.DisplayName,false); // ni plan, ni liste de joueurs
 joueurs[0].SetAttribute("Statut","actif");pas();A("Statut","aterre");A("DeboutA",n()+7);A("Vie",1);pas();veut("HudRaton","Debout dans");A("Statut","actif");pas();veut("HudRaton","Debout dans",false);ev.tirer("entendu");
 for(const[k,v]of[["Marteau",true],["Projectile",true],["Marteau",undefined],["Projectile",undefined],["Recharge1",n()+5]]){A(k,v);pas()}
 // fin, place, puis cerf
 A("EnPartie",false);A("Vie",1);A("Statut","actif");pas();for(const k of["Vie","Poche","Statut","Recharge1","Classe"])A(k,undefined);pas();T("Argent",0);
 joueurs.forEach(o=>o.SetAttribute("Statut","actif"));A("Role","proprio");A("Reveil",n()+10);A("EnPartie",true);pas();for(const x of["Tu les laisses","Flair","Piège","Charge","Le cerf"])veut("HudCerf",x,false);veut("Hud","Attrape",false);veut("Hud","3 survivants");
 A("Reveil",n()-20);pas();
 for(const p of[1,2,3,0]){A("Proximite",p);pas();for(const m of["COUCOU","Un raton est proche"])veut("HudCerf",m,false)}A("Bruit",1);ev.tirer("leurre",new M.V(0,4,-60));pas();t+=5;pas();
 joueurs[0].SetAttribute("Statut","aterre");joueurs[0].SetAttribute("DeboutA",n()+9);joueurs[1].SetAttribute("Statut","choix");pas();joueurs[1].SetAttribute("Statut","actif");joueurs[2].SetAttribute("Statut","attrape");pas();for(const o of joueurs)veut("HudCerf",o.pr.DisplayName,false);
 {const o=joueurs[0],p=new M.Inst("Model"),q=new M.Inst("Part");q.pr.Name="HumanoidRootPart";q.pr.CFrame=new M.CF(new M.V(20,4,0));q.ecrit("Parent",p);o.ecrit("Character",p);const L=()=>p.FindFirstChild("Lueur")?.pr.Enabled===true,test=(q,v)=>{pas();if(L()!==v)throw Error("lueur : "+q)};
  for(const[k,v]of[["Statut","actif"],["Allure","marche"],["Poche",42]])o.SetAttribute(k,v);test("en vue",true);if(String(p.FindFirstChild("Lueur").pr.DepthMode?.Name)!=="Occluded")throw Error("la lueur traverse les murs");o.SetAttribute("Cache",true);test("caché",false);o.SetAttribute("Cache",undefined);q.pr.CFrame=new M.CF(new M.V(200,4,0));test("loin",false);q.pr.CFrame=new M.CF(new M.V(20,4,0));test("revenu",true);A("Role","intrus");test("un copain ne voit rien",false);A("Role","proprio");test("encore",true);A("EnPartie",false);if(L())throw Error("lueur : hors partie");A("EnPartie",true);o.SetAttribute("Statut","actif");o.SetAttribute("Allure","marche");o.SetAttribute("Poche",undefined)}
 {// la mire : ambre seulement quand un clic prendrait quelqu'un ; le clic envoie ce corps-là
  const V=M.V,CF=M.CF,o=joueurs[0],p=new M.Inst("Model"),q=new M.Inst("Part"),b=new M.Inst("Part");q.pr.Name="HumanoidRootPart";q.ecrit("Parent",p);b.pr.Name="Hitbox";b.ecrit("Parent",p);o.ecrit("Character",p);o.SetAttribute("Role","intrus");o.SetAttribute("Statut","actif");o.SetAttribute("Cache",undefined);A("IsHunter",true);
  const moi=h.pr.CFrame.p,cam=M.workspace.CurrentCamera??M.workspace.pr.CurrentCamera,avant=cam.pr.CFrame,vue=cam.pr.ViewportSize;let mur=false,regard;cam.pr.ViewportSize=vue||{X:1280,Y:760};
  M.Inst.prototype.GetMouseLocation=()=>({X:640,Y:380});M.Inst.prototype.ViewportPointToRay=()=>({Origin:new V(moi.X,moi.Y+2,moi.Z),Direction:regard,get(k){return this[k]}});const vieux=M.Inst.prototype.Raycast;
  M.Inst.prototype.Raycast=(a,d,f)=>{const c=b.pr.CFrame?.p;if((f.pr?.CollisionGroup??f.CollisionGroup??f.get?.("CollisionGroup"))==="Cible"){const u=d.Unit,l=c.sub(a),t_=l.Dot(u),e=l.sub(u.mul(t_));return t_>0&&Math.hypot(e.X,e.Z)<1.1&&Math.abs(e.Y)<2.7?{Instance:b,Position:c,get(k){return this[k]}}:undefined}return mur?{Instance:b,Position:c}:undefined};
  const m=ecran("Voiles").FindFirstChild("Mire");if(!m||!m.pr.Visible)throw Error("pas de mire");const essai=(dx,dz,vx,vz,oui,quoi)=>{q.pr.CFrame=b.pr.CFrame=new CF(new V(moi.X+dx,moi.Y,moi.Z+dz));q.pr.Position=b.pr.Position=q.pr.CFrame.p;regard=new V(vx,-1,vz).Unit;pas();if((m.GetAttribute("Prise")===true)!==oui)throw Error("mire : "+quoi)};
  essai(0,-5,0,-5,true,"dessus, à portée");essai(0,-5,5,-5,false,"à côté");essai(0,-11,0,-11,false,"trop loin");essai(0,5,0,-5,false,"dans le dos");mur=true;essai(0,-5,0,-5,false,"derrière un mur");mur=false;essai(0,-5,0,-5,true,"dessus");
  A("Porte",true);pas();if(m.GetAttribute("Prise")===true)throw Error("mire : il porte déjà quelqu'un");A("Porte",undefined);
  M.Inst.prototype.Raycast=vieux;cam.pr.CFrame=avant;o.ecrit("Character",undefined);A("IsHunter",undefined);
  // la prise : la jauge du chasseur, puis celle de sa proie, qui martèle Espace
  const ev_=M.RS.FindFirstChild("CaptureStateEvent").ev.OnClientEvent,f=ecran("Prise").FindFirstChild("Prise"),appuis=[],avantF=M.Inst.prototype.FireServer;M.Inst.prototype.FireServer=function(...a){if(this.pr.Name==="EscapeSpaceEvent")appuis.push(a);return avantF?.apply(this,a)};
  const espace=()=>{t+=.06;u.ev.InputBegan.tirer({KeyCode:E.KeyCode.Space,get(k){return this[k]}})};M.Inst.prototype.SetStateEnabled??=()=>{};M.Inst.prototype.GetFocusedTextBox??=()=>undefined;
  ev_.tirer("debut",0,8,n()+6);pas();if(!f.pr.Visible)throw Error("le chasseur ne voit pas la jauge");veut("Prise","vite",false);espace();if(appuis.length)throw Error("le chasseur ne se débat pas");ev_.tirer("fin","libre");if(f.pr.Visible)throw Error("la jauge reste");
  A("Role","intrus");A("IsCaptured",true);ev_.tirer("debut",0,8,n()+6);pas();veut("Prise","vite");veut("Prise","0 / 8");espace();espace();if(appuis.length!==2)throw Error("Espace : "+appuis.length);u.ev.InputBegan.tirer({KeyCode:E.KeyCode.Space,get(k){return this[k]}});if(appuis.length!==2)throw Error("deux appuis collés");
  ev_.tirer("progres",2,8);veut("Prise","2 / 8");A("IsCaptured",undefined);ev_.tirer("fin","libre");espace();if(appuis.length!==2||f.pr.Visible)throw Error("libre, il martèle encore");A("Role","proprio");M.Inst.prototype.FireServer=avantF;pas()}
 A("Vision",n()+15);pas();
 // en partie, une alerte attend le retour au hall ; les voix, elles, partent tout de suite
 ev.tirer("alerte","Nouveau rang",M.G.t.Color3.fromRGB(255,190,60),2);pas();veut("Hud","Nouveau rang",false);
 M.hooks.joueurs=[j,joueurs[0]];pas();A("EnPartie",false);for(const k of["Recharge2","Recharge5","Reveil","Pieges","Proximite"])A(k,undefined);pas();console.log("ok",mode)}
console.log("TOUT BON : HUD",[...M.avis].filter(x=>!/sans valeur|WaitForChild/.test(x)).join(" | "));
