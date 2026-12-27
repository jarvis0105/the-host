// Le vote du lieu, en haut du hall : le message part, et la réponse du serveur se voit. Puis les touches I, G, T, P, L, la pause et la chance d'être chasseur.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import{bilan}from"./strict.mjs";
const j=g.joueur;for(const[k,v]of Object.entries({Classe:"Brain",FicheChargee:true,Preference:"auto",EnFile:true,Chance:31}))j.SetAttribute(k,v);
const p=new M.Inst("Model"),h=new M.Inst("Part");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.ecrit("Parent",p);j.ecrit("Character",p);M.hooks.maxAttentes=3;M.Inst.prototype.GetImageForKeyCode=()=>"";
const ana=new M.Inst("Player");Object.assign(ana.pr,{Name:"Ana",DisplayName:"Ana",UserId:9});ana.SetAttribute("EnFile",true);ana.SetAttribute("Lieu","chateau");M.hooks.joueurs=[j,ana];
M.charger("Menu.client.luau");
const act=g.canal.FindFirstChild("Action"),vus=()=>g.ecran.desc(),lieux=["manoir","chateau","backrooms"],textes=()=>vus().filter(x=>x.c==="TextLabel"&&visible(x)).map(x=>x.pr.Text);let rate=0;const dire=(b,s)=>{console.log(b?"ok":"RATE",s);if(!b)rate++};
const visible=x=>{for(let q=x;q&&q.c!=="ScreenGui";q=q.par)if(q.pr.Visible===false)return false;return true};
const tuiles=id=>vus().filter(x=>x.pr.Name==="Img_lieu_"+id).map(x=>x.par),fluo=b=>b.ch.find(x=>x.c==="UIStroke")?.pr.Thickness===2,vote=()=>act.envois.filter(e=>e[0]==="vote").at(-1);
g.tableau.SetAttribute("Depart",9);
// au hall
dire(textes().includes("0:09")&&textes().some(x=>/^je suis prêt/i.test(x)),"le compte à rebours");dire(textes().some(x=>/ 31 %$/.test(x)),"la chance d'être le chasseur");
for(const id of lieux){act.envois=[];const b=tuiles(id)[0];b.ev.Activated.tirer();const e=vote();dire(e?.[1].get(1)==="Lieu"&&e[1].get(2)===id,"photo du hall : "+id);j.SetAttribute("Lieu",id);dire(lieux.every(q=>fluo(tuiles(q)[0])===(q===id)),"surligné : "+id);
 const n=id==="chateau"?2:1;dire(tuiles(id)[0].desc().some(x=>x.pr.Text?.toLowerCase?.()===n+" voix"&&visible(x)),n+" voix pour "+id)}
act.envois=[];tuiles("backrooms")[0].ev.Activated.tirer();dire(vote()&&!vote()[1].get(2),"un second clic retire sa voix");j.SetAttribute("Lieu",undefined);
// la page « Mon raton » : quatre ratons, le rôle, la difficulté, le salon ; ni lieu, ni bouton pour jouer
j.SetAttribute("Page","raton");dire(textes().includes("Tous les voleurs se valent")&&!textes().some(x=>/costaud|cerveau|le chaos/i.test(x)),"un seul voleur, plus de rôle");dire(!textes().some(x=>/^(jouer|je joue|je fais une pause)$/i.test(x)),"plus de bouton pour jouer");
act.envois=[];const cl=x=>{let q=vus().find(e=>e.c==="TextLabel"&&visible(e)&&e.pr.Text===x);while(q&&q.c!=="TextButton")q=q.par;q.ev.Activated.tirer()};cl("Chasseur");cl("Cauchemar");dire(JSON.stringify(act.envois.filter(e=>e[0]!=="occupe").map(e=>[e[0],e[1]?.get?e[1].get(2):e[1]]))==='[["preference","cerf"],["vote","cauchemar"]]',"rôle, difficulté : "+JSON.stringify(act.envois.map(e=>e[0])));
// les touches ; seul au hall, une fenêtre retient le départ
const t=n=>M.RS.ch.find(e=>e.pr.Name==="TrashBanditsMenu").ch.find(e=>e.pr.Name===n),titre=()=>textes().find(x=>["Obtenir plus","À la une","Tâches du jour","Mon personnage"].includes(x));
M.Inst.prototype.GetFocusedTextBox=()=>undefined;t("Menu").ev.Pressed.tirer();act.envois=[];
for(const[l,nom]of[["I","Obtenir plus"],["G","À la une"],["T","Tâches du jour"],["P","Mon personnage"]]){t("Page"+l).ev.Pressed.tirer();dire(titre()===nom,l+" ouvre "+titre());t("Menu").ev.Pressed.tirer()}
const occ=act.envois.filter(e=>e[0]==="occupe").map(e=>e[1]);dire(occ.length===8&&occ.every((v,k)=>v===(k%2===0)),"ouvrir et fermer se disent au serveur");
j.SetAttribute("Caisses",true);t("PageG").ev.Pressed.tirer();t("Onglet4").ev.Pressed.tirer();dire(textes().includes("Caisse épique"),"4 : les caisses");t("PageG").ev.Pressed.tirer();j.SetAttribute("Caisses",undefined);t("PageG").ev.Pressed.tirer();dire(!textes().includes("Caisses"),"caisses interdites : pas d'onglet");t("PageG").ev.Pressed.tirer();
// R : la vraie touche du clavier, fenêtre ouverte ou non ; les deux chemins ne comptent qu'une fois
{const cle=k=>M.services.UserInputService.ev.InputBegan.tirer({KeyCode:M.G.t.Enum.KeyCode[k]},false),prets=()=>act.envois.filter(e=>e[0]==="pret").map(e=>e[1]);act.envois=[];cle("R");dire(prets().join()==="true","R : prêt "+prets());t("Pret").ev.Pressed.tirer();dire(prets().length===1,"R ne compte qu'une fois");{const h=M.G.t.os.clock();M.G.t.os.clock=()=>h+9}cle("G");dire(titre()==="À la une","G au clavier");act.envois=[];cle("R");dire(prets().length===1&&!titre(),"R depuis une fenêtre : elle se ferme, et prêt")}
// pendant une partie
for(const[k,v]of Object.entries({EnManche:true,Reste:95,Libres:2}))g.tableau.SetAttribute(k,v);g.tableau.SetAttribute("Depart",undefined);dire(textes().includes("1:35")&&textes().includes("En cours, 2 debout")&&!visible(tuiles("manoir")[0]),"partie en cours : le temps, les survivants, plus de vote");
t("Regarder").ev.Pressed.tirer();dire(j.GetAttribute("Regarde")===true&&!textes().some(x=>/ 31 %$/.test(x)),"L : on regarde, l'écran du hall s'efface");t("Regarder").ev.Pressed.tirer();dire(j.GetAttribute("Regarde")===undefined,"L encore : retour au hall");
g.tableau.SetAttribute("EnManche",undefined);j.SetAttribute("EnFile",undefined);dire(textes().some(x=>/en pause/i.test(x))&&textes().some(x=>/ 0 %$/.test(x)),"en pause : dit, et aucune chance");
j.SetAttribute("Admin",true);j.SetAttribute("Page","admin");j.SetAttribute("EnPartie",true);dire(textes().includes("Admin"),"le panneau admin reste ouvert quand la partie commence");j.SetAttribute("EnPartie",undefined);j.SetAttribute("Page","boutique");j.SetAttribute("EnPartie",true);dire(!textes().includes("Boutique"),"la boutique, elle, se ferme");bilan();console.log(rate?"RATE":"TOUT BON : choix du lieu, touches, pause");process.exit(rate?1:0);
