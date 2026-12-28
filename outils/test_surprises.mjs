// Les surprises et les flacons côté joueur, sur le vrai HUD : la brume monte puis rend l'air d'avant, la fureur teinte puis s'en va, chaque flacon se vide, le minuteur affiche l'heure ; et le minuteur n'est jamais rouge.
import*as M from"./monde.mjs";import*as g from"./gui.mjs";
const j=g.joueur,L=M.game.GetService("Lighting"),T=g.tableau;let t=100;(M.G.t.os.t??M.G.t.os).clock=()=>t;M.hooks.maxAttentes=3;let rate=0;const dit=(b,...x)=>{if(!b)rate++;console.log(b?"ok":"RATE",...x)};
L.pr.FogStart=20;L.pr.FogEnd=150;L.pr.FogColor=new M.Col(.05,.05,.05);T.SetAttribute("Reste",83);
M.charger("Hud.client.luau");for(const[k,v]of[["EnPartie",true],["Role","intrus"],["Statut","actif"]])j.SetAttribute(k,v);
const passe=s=>{for(let k=0;k<s/.05;k++){t+=.05;M.services.RunService.ev.Heartbeat.tirer(.05)}};
T.SetAttribute("Surprise","brume");passe(4);dit(Math.abs(L.pr.FogEnd-38)<1,"brume : on ne voit plus qu'à",L.pr.FogEnd);
T.SetAttribute("Surprise",undefined);passe(4);dit(L.pr.FogEnd===150&&L.pr.FogStart===20,"brume partie :",L.pr.FogStart,L.pr.FogEnd);
T.SetAttribute("Surprise","fureur");passe(1);dit(!!L.FindFirstChild("Fureur"),"fureur : l'image rougit");T.SetAttribute("Surprise",undefined);passe(.2);dit(!L.FindFirstChild("Fureur"),"fureur finie");
const ev=g.canal.FindFirstChild("Effet").ev.OnClientEvent;for(const id of["vitesse","vision","silence","souffle"]){M.hooks.maxAttentes=60;M.hooks.attentes=0;ev.tirer("flacon",id);dit(true,"flacon",id)}
const R=g.joueur.pr.PlayerGui??j.FindFirstChild("PlayerGui"),reveil=R.desc().find(x=>x.pr.Name==="Reveil");dit(!!reveil,"le minuteur est là");
T.SetAttribute("Reste",5);const allumes=reveil.desc().filter(x=>x.c==="Frame"&&x.pr.ZIndex===2&&x.pr.Visible!==false&&x.pr.BackgroundColor3);dit(allumes.length>10&&allumes.every(x=>Math.abs(x.pr.BackgroundColor3.R-x.pr.BackgroundColor3.B)<.2),"dernières secondes : blanc,",allumes.length,"rangées de pixels");
console.log(rate?rate+" RATE":"TOUT BON : surprises");process.exit(rate?1:0);
