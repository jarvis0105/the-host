// L'écran JOUER : chaque miniature de lieu envoie bien son vote, et la réponse du serveur se voit.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";import{bilan}from"./strict.mjs";
const j=g.joueur;for(const[k,v]of Object.entries({Classe:"Brain",FicheChargee:true,Preference:"auto"}))j.SetAttribute(k,v);
const p=new M.Inst("Model"),h=new M.Inst("Part");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new M.V(0,4,156));h.ecrit("Parent",p);j.ecrit("Character",p);M.hooks.maxAttentes=3;M.Inst.prototype.GetImageForKeyCode=()=>"";
M.charger("Menu.client.luau");j.SetAttribute("Page","jouer");
const act=g.canal.FindFirstChild("Action"),vus=()=>g.ecran.desc(),lieux=["hasard","manoir","chateau","backrooms"];let rate=0;const dire=(b,s)=>{console.log(b?"ok":"RATE",s);if(!b)rate++};
const tuile=id=>vus().find(x=>x.pr.Name==="Objet_lieu_"+id)?.par?.par, bouton=b=>b?.ch.find(x=>x.c==="TextButton");
for(const id of lieux.slice(1).concat("hasard")){act.envois=[];const b=tuile(id);dire(!!bouton(b),"miniature "+id);bouton(b).ev.Activated.tirer();
 const e=act.envois.at(-1);dire(e?.[0]==="vote"&&e[1].get(1)==="Lieu"&&(id==="hasard"?!e[1].get(2):e[1].get(2)===id),"le clic envoie "+id);
 j.SetAttribute("Lieu",id==="hasard"?undefined:id);const t=vus().filter(x=>x.c==="TextLabel").map(x=>x.pr.Text);dire(t.some(x=>id==="hasard"?/Aucun choix/.test(x):/^Ton choix/.test(x)),"le choix s'affiche : "+t.find(x=>/choix :|Aucun choix/.test(x)));dire(lieux.every(q=>tuile(q).ch.some(x=>x.pr.Name==="Img_surligneur")===(q===id)),"surligné : "+id)}
bilan();console.log(rate?"RATE":"TOUT BON : choix du lieu");process.exit(rate?1:0);
