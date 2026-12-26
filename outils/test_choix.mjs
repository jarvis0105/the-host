// Le vote du lieu : les photos en haut du hall et celles de « Ma partie » envoient bien le même message, et la réponse du serveur se voit. Puis les touches I, G, T, P, L, la pause et la chance d'être chasseur.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import{bilan}from"./strict.mjs";
const j=g.joueur;for(const[k,v]of Object.entries({Classe:"Brain",FicheChargee:true,Preference:"auto",EnFile:true,Chance:31}))j.SetAttribute(k,v);
const p=new M.Inst("Model"),h=new M.Inst("Part");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.ecrit("Parent",p);j.ecrit("Character",p);M.hooks.maxAttentes=3;M.Inst.prototype.GetImageForKeyCode=()=>"";
const ana=new M.Inst("Player");Object.assign(ana.pr,{Name:"Ana",DisplayName:"Ana",UserId:9});ana.SetAttribute("EnFile",true);ana.SetAttribute("Lieu","chateau");M.hooks.joueurs=[j,ana];
M.charger("Menu.client.luau");
const act=g.canal.FindFirstChild("Action"),vus=()=>g.ecran.desc(),lieux=["manoir","chateau","backrooms"],textes=()=>vus().filter(x=>x.c==="TextLabel"&&visible(x)).map(x=>x.pr.Text);let rate=0;const dire=(b,s)=>{console.log(b?"ok":"RATE",s);if(!b)rate++};
const visible=x=>{for(let q=x;q&&q.c!=="ScreenGui";q=q.par)if(q.pr.Visible===false)return false;return true};
const tuiles=id=>vus().filter(x=>x.pr.Name==="Objet_lieu_"+id).map(x=>x.par.par),bouton=b=>b?.ch.find(x=>x.c==="TextButton"),fluo=b=>b.ch.some(x=>x.pr.Name==="Img_surligneur"&&x.pr.Visible!==false),vote=()=>act.envois.filter(e=>e[0]==="vote").at(-1);
g.tableau.SetAttribute("Depart",9);
// au hall
dire(textes().some(x=>/vote pour le lieu +0:09/i.test(x)),"le compte à rebours : "+textes().find(x=>/vote/i.test(x)));dire(textes().includes("31 %"),"la chance d'être le chasseur");
for(const id of lieux){act.envois=[];const b=tuiles(id)[0];bouton(b).ev.Activated.tirer();const e=vote();dire(e?.[1].get(1)==="Lieu"&&e[1].get(2)===id,"photo du hall : "+id);j.SetAttribute("Lieu",id);dire(lieux.every(q=>fluo(tuiles(q)[0])===(q===id)),"surligné : "+id);
 const n=id==="chateau"?2:1;dire(tuiles(id)[0].desc().some(x=>x.pr.Text?.toLowerCase?.()===n+" voix"&&visible(x)),n+" voix pour "+id)}
act.envois=[];bouton(tuiles("backrooms")[0]).ev.Activated.tirer();dire(vote()&&!vote()[1].get(2),"un second clic retire sa voix");j.SetAttribute("Lieu",undefined);
// la page « Ma partie »
j.SetAttribute("Page","jouer");
for(const id of lieux.concat("hasard")){act.envois=[];const b=tuiles(id).at(-1);bouton(b).ev.Activated.tirer();const e=vote();dire(e?.[1].get(1)==="Lieu"&&(id==="hasard"?!e[1].get(2):e[1].get(2)===id),"photo de la page : "+id);
 j.SetAttribute("Lieu",id==="hasard"?undefined:id);dire(textes().some(x=>id==="hasard"?/Aucun choix/.test(x):/^Ton choix/.test(x)),"le choix s'affiche")}
// les touches ; seul au hall, une fenêtre retient le départ
const t=n=>M.RS.ch.find(e=>e.pr.Name==="TrashBanditsMenu").ch.find(e=>e.pr.Name===n),titre=()=>textes().find(x=>["INVENTAIRE","BOUTIQUE","TÂCHES","MA PARTIE"].includes(x));
t("Menu").ev.Pressed.tirer();act.envois=[];M.Inst.prototype.GetFocusedTextBox=()=>undefined;
for(const[l,nom]of[["I","INVENTAIRE"],["G","BOUTIQUE"],["T","TÂCHES"],["P","MA PARTIE"]]){t("Page"+l).ev.Pressed.tirer();dire(titre()===nom,l+" ouvre "+titre());t("Menu").ev.Pressed.tirer()}
const occ=act.envois.filter(e=>e[0]==="occupe").map(e=>e[1]);dire(occ.length===8&&occ.every((v,k)=>v===(k%2===0)),"ouvrir et fermer se disent au serveur");
// pendant une partie
for(const[k,v]of Object.entries({EnManche:true,Reste:95,Libres:2}))g.tableau.SetAttribute(k,v);g.tableau.SetAttribute("Depart",undefined);dire(textes().some(x=>/partie en cours +1:35 +2 debout/i.test(x))&&!visible(tuiles("manoir")[0]),"partie en cours : le temps, les survivants, plus de vote");
t("Regarder").ev.Pressed.tirer();dire(j.GetAttribute("Regarde")===true&&!textes().includes("31 %"),"L : on regarde, l'écran du hall s'efface");t("Regarder").ev.Pressed.tirer();dire(j.GetAttribute("Regarde")===undefined,"L encore : retour au hall");
g.tableau.SetAttribute("EnManche",undefined);j.SetAttribute("EnFile",undefined);dire(textes().some(x=>/en pause/i.test(x))&&textes().includes("0 %"),"en pause : dit, et aucune chance");
bilan();console.log(rate?"RATE":"TOUT BON : choix du lieu, touches, pause");process.exit(rate?1:0);
