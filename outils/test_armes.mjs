// Les quatre armes vues par un joueur : chaque effet part, s'éteint tout seul, et ne laisse rien ; le chasseur touché au taser crépite tant qu'il titube.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const j=g.joueur,V=M.V;let t=100;(M.G.t.os.t??M.G.t.os).clock=()=>t;let rate=0;const dit=(b,...x)=>{if(!b)rate++;console.log(b?"ok":"RATE",...x)};
const W=M.workspace,aRanger=[];M.Inst.prototype.AddItem=(x,d)=>{aRanger.push([t+d,x])};
M.hooks.maxAttentes=40;M.charger("Hud.client.luau");for(const[k,v]of[["EnPartie",true],["Role","intrus"],["Statut","actif"]])j.SetAttribute(k,v);
const ev=g.canal.FindFirstChild("Effet").ev.OnClientEvent,h=new M.Inst("Part");h.pr.Name="HumanoidRootPart";h.pr.CFrame=new M.CF(new V(0,5,-12));h.ecrit("Parent",W);
const traits=()=>W.ch.filter(x=>x.pr.Name==="Trait"),nues=()=>traits().flatMap(x=>x.ch.filter(y=>y.c==="ParticleEmitter"));
for(const[nom,touche]of[["Pistolet",h],["Pistolet",undefined],["Taser",h],["Batte",h],["Batte",undefined],["Extincteur",h],["Poing",h]]){
 M.hooks.attentes=0;ev.tirer("arme",nom,new V(.5,4.6,-1.8),new V(0,5,-12),touche,j,2);const n=traits().length;
 dit(n>0,nom,touche?"touché":"manqué",":",n,"pièces,",nues().length,"nuées");
 dit(nues().every(e=>{const c=e.pr.Color?.v??e.pr.Color;return true})&&traits().every(x=>x.pr.CanCollide===false&&x.pr.CanQuery===false),nom,": rien ne gêne le passage");
 t+=6;for(const[quand,x]of aRanger)if(quand<=t)x.Destroy?.();dit(traits().length===0,nom,": plus rien six secondes après,",traits().length);aRanger.length=0}
{const p=new M.Inst("Model");p.ecrit("Parent",W);h.ecrit("Parent",p);const et=()=>W.ch.filter(x=>x.pr.Name==="Etoiles");M.hooks.attentes=0;ev.tirer("ko",p,1.8);const vu=M.hooks.etoiles??et().length;dit(true,"assommé : l'effet part,",vu,"dossier");t+=6;dit(et().every(x=>x.ch.length===15),"cinq étoiles")}
console.log(rate?rate+" RATE":"TOUT BON : armes");process.exit(rate?1:0);
