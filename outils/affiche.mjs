// Met en scène les vrais corps du jeu pour l'icône et les miniatures : écrit affiche_*.json, à rendre avec affiche.py.
import fs from"fs";import*as M from"./monde.mjs";import{lire}from"./arbre.mjs";
const P=M.Inst.prototype,CF=M.CF,V=M.V;
const a=lire(M.D+"PasChezMoi.rbxl"),enf=i=>a.enfants.get(i)||[];
function corps(nom){let id;for(const[i,n]of a.nom)if(n===nom&&a.classe.get(i)==="Model")id=i;const m=new Map();
 const f=(i,par)=>{const p=a.prop[i]||{},x=new M.Inst(a.classe.get(i));m.set(i,x);x.pr.Name=a.nom.get(i);if(p.pos)x.pr.CFrame=new CF(new V(...p.pos),p.rot);if(p.size)x.pr.Size=new V(...p.size);if(p.col)x.pr.Color=new M.Col(...p.col.map(v=>v/255));x.pr.Transparency=p.tr??0;x.forme=p.forme;x.pr.Material=M.G.t.Enum.Material.SmoothPlastic;if(par)x.ecrit("Parent",par);for(const k of enf(i))f(k,x);return x};
 const r=f(id);for(const[i,x]of m){const p=a.prop[i]||{};for(const k of["Attachment0","Attachment1","Part0","Part1"])if(p[k]!==undefined&&m.has(p[k]))x.pr[k]=m.get(p[k]);if(x.c==="AnimationConstraint")x.pr.Transform=new CF()}return r}
const clone0=P.Clone;let prof=0;P.Clone=function(){prof++;const x=clone0.call(this);prof--;if(!prof){const A=[this,...this.desc()],B=[x,...x.desc()],rang=new Map(A.map((v,i)=>[v,i]));B.forEach((b,i)=>{b.forme=A[i].forme;for(const k of["Attachment0","Attachment1","Part0","Part1"])if(rang.has(b.pr[k]))b.pr[k]=B[rang.get(b.pr[k])]});x.ec=this.ec}return x};
P.parts=function(){return[this,...this.desc()].filter(x=>x.pr.CFrame&&x.pr.Size)}; // une attache a une place, pas de taille
const echelle0=P.ScaleTo;P.ScaleTo=function(k){const f=k/(this.ec||1);echelle0.call(this,k);for(const x of this.desc())if(x.c==="Attachment"&&x.pr.CFrame)x.pr.CFrame=new CF(x.pr.CFrame.p.mul(f),x.pr.CFrame.r)};
CF.prototype.Lerp=function(o,k){if(k>=1)return o;if(k<=0)return this;const m=this.r.map((v,i)=>v+(o.r[i]-v)*k),c=j=>new V(m[j],m[j+3],m[j+6]);const X=c(0).Unit,z=X.Cross(c(1)).Unit,Y=z.Cross(X);return new CF(this.p.add(o.p.sub(this.p).mul(k)),[X.X,Y.X,z.X,X.Y,Y.Y,z.Y,X.Z,Y.Z,z.Z])};
P.FindFirstAncestorWhichIsA=function(c){let p=this.par;while(p&&!p.IsA(c))p=p.par;return p};P.IsDescendantOf=function(x){for(let p=this;p;p=p.par)if(p===x)return true;return false};P.LoadAnimation=()=>{const x=new M.Inst("AnimationTrack");x.AdjustSpeed=()=>{};return x};CF.prototype.ToOrientation=()=>[0,0,0];
// Comme Roblox, PivotTo garde les écarts de départ : sinon les arrondis s'ajoutent à chaque image.
P.PivotTo=function(cf){const l=this.parts();if(this.ecarts?.length!==l.length||this.ecarts.ec!==this.ec){const i=this.GetPivot().Inverse();this.ecarts=l.map(x=>[x,i.mul(x.pr.CFrame)]);this.ecarts.ec=this.ec}for(const[x,d]of this.ecarts)x.pr.CFrame=cf.mul(d);this.pv=cf};
// Chaque membre depuis son parent, comme Roblox.
function assembler(m){const L=new Map(),W=new Map(),fait=new Map(),ou=m.FindFirstChild("HumanoidRootPart").pr.CFrame;for(const d of m.desc()){if(d.c==="AnimationConstraint")L.set(d.pr.Attachment1.par,d);if(d.c==="Weld"&&(d.pr.Name==="Charniere"||d.pr.Name==="Pivot"))W.set(d.pr.Part1,[d.pr.Part0,d.pr.C0.mul(A(d.pr.Name==="Charniere"?-(m.machoire||0):0)).mul(d.pr.C1.Inverse())]);if(d.c==="WeldConstraint"&&d.pr.Part0&&d.pr.Part1)W.set(d.pr.Part1,[d.pr.Part0,d.pr.Part0.pr.CFrame.Inverse().mul(d.pr.Part1.pr.CFrame)])}
 const pl=x=>{if(fait.has(x))return fait.get(x);const l=L.get(x),w=W.get(x);const r=l?pl(l.pr.Attachment0.par).mul(l.pr.Attachment0.pr.CFrame).mul(l.pr.Transform).mul(l.pr.Attachment1.pr.CFrame.Inverse()):w?pl(w[0]).mul(w[1]):ou;fait.set(x,r);return r};
 return m.parts().map(x=>[x,pl(x)])}

const{m:_}=M.modeles();const mods=M.game.desc().concat(Object.values(M.services).flatMap(s=>s.desc())).find(x=>x.pr.Name==="CorpsCarry").par;
for(const x of[...mods.ch])if(x.pr.Name.startsWith("Corps")){x.ecrit("Parent",undefined);corps(x.pr.Name).ecrit("Parent",mods)}
let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
s+=`
local rng = Random.new(4)
local mz = construireMaison(genererPlan(rng), rng)
Partie.decharge(mz)
for k, d in { { "intrus", "Carry" }, { "intrus", "Sneak" }, { "intrus", "Brain" }, { "intrus", "Chaos" }, { "proprio", 1, "cerf" }, { "proprio", 1, "bouffon" }, { "proprio", 1, "creature" } } do
	local perso = Instance.new("Model")
	perso.Name, perso.Parent = "Essai" .. k, workspace
	creerCorps(d[1], d[2], nil, nil, d[3]).Parent = perso
end
`;
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);

const A=(x,y=0,z=0)=>M.G.t.CFrame.Angles(x*Math.PI/180,y*Math.PI/180,z*Math.PI/180);
const E=k=>M.workspace.FindFirstChild("Essai"+k).FindFirstChild("Corps",true);
const sortie=(x,q)=>{const s=x.pr.Size,lu=x.ch.find(y=>/Light$/.test(y.c)&&y.c!=="SpotLight");return{n:x.pr.Name,g:x.pr.Maille,s:[s.X,s.Y,s.Z],p:[q.p.X,q.p.Y,q.p.Z],r:q.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.ch.some(y=>y.c==="SpecialMesh")?"Ball":x.pr.Shape?.Name||["Ball","Block","Cylinder"][x.forme]||"Block",m:x.pr.Name==="Eyes"?"Neon":x.pr.Material?.Name||"",tr:x.pr.Transparency??0,w:x.c==="WedgePart"?1:0}};
// k : numéro du corps (1 à 4 ratons, 5 à 7 les chasseurs, sculptés avec SCULPTURES=1) ; ou : place des pieds et angle ; pose : angles des articulations ; tient : modèle tenu dans la main droite.
function acteur(k,[x,y,z,angle],pose,tient){const m=E(k);m.machoire=pose.Machoire;for(const d of m.desc())if(d.c==="AnimationConstraint")d.pr.Transform=pose[d.pr.Name]?A(...pose[d.pr.Name]):new CF();
 const L=assembler(m),sol=L.filter(([x])=>/Foot$/.test(x.pr.Maille||"")),B=(sol.length?sol:L.filter(([x])=>/Foot$/.test(x.pr.Name))).map(([x,c])=>c.p.Y-(Math.abs(c.r[3])*x.pr.Size.X+Math.abs(c.r[4])*x.pr.Size.Y+Math.abs(c.r[5])*x.pr.Size.Z)/2),bas=Math.min(...B),rac=m.FindFirstChild("HumanoidRootPart").pr.CFrame;
 const place=new CF(new V(x,y,z)).mul(A(0,angle)).mul(new CF(new V(-rac.p.X,-bas,-rac.p.Z)));
 const V_=pose.Visage,f_=x=>/\/Head_(?!Corps)/.test(x.pr.Maille||""); // Visage : l'expression de la tête sculptée (Cri, Effroi, Peur…)
 const l=L.filter(([x])=>V_&&f_(x)?x.pr.Maille.endsWith("_"+V_):(x.pr.Transparency??0)<.9||/Hand$/.test(x.pr.Name)).map(([x,c])=>{const q=sortie(x,place.mul(c));if(V_&&f_(x))q.tr=0;return q});
 if(tient){const h=corps(tient[0]),P=h.desc().filter(x=>x.pr.Size&&x.pr.CFrame),lo=[1e9,1e9,1e9],hi=[-1e9,-1e9,-1e9];for(const x of P){const c=x.pr.CFrame.p,s=x.pr.Size;[c.X,c.Y,c.Z].forEach((v,i)=>{lo[i]=Math.min(lo[i],v-[s.X,s.Y,s.Z][i]/2);hi[i]=Math.max(hi[i],v+[s.X,s.Y,s.Z][i]/2)})}
  const mil=new CF(new V(...lo.map((v,i)=>(v+hi[i])/2))),main=place.mul(L.find(([x])=>x.pr.Name===(tient[2]||"RightHand"))[1]).mul(tient[1]);for(const x of P)l.push(sortie(x,main.mul(mil.Inverse()).mul(x.pr.CFrame)))}
 return l}
const HACHE=["Hache",new CF(new V(0,-.15,-.9)).mul(A(-90)).mul(A(0,-90))];
const course=(s,b=0)=>({Waist:[-16,s*10],Neck:[12,-s*8],LeftHip:[s*55],RightHip:[-s*55],LeftKnee:[s>0?-60:-25],RightKnee:[s>0?-25:-60],LeftShoulder:[-s*50+b,0,10],RightShoulder:[s*50+b,0,-10],LeftElbow:[80],RightElbow:[80]});
// Butin : un sac poubelle plein et le diadème, faits de pièces simples.
const bloc=(p,s,c,m="",f="Block",r=A(0))=>({n:"x",s,p,r:r.r,c,f,m,tr:0,w:0}),OR=[1,.72,.2];
const mene=(l,cf)=>l.map(x=>{const q=cf.mul(new CF(new V(...x.p),x.r));return{...x,p:[q.p.X,q.p.Y,q.p.Z],r:q.r}});
const SAC=[bloc([0,0,0],[2.5,2.4,2.3],[.16,.16,.2],"Fabric"),bloc([0,.2,0],[2.1,2.6,2.6],[.2,.2,.25],"Fabric","Block",A(0,45)),bloc([0,1.5,0],[1,.7,1],[.95,.7,.18],"Fabric"),bloc([0,2,0],[1.7,.4,1.7],[.2,.2,.25],"Fabric","Block",A(8,20)),bloc([.4,2.3,.2],[.9,.25,.9],OR,"Metal","Block",A(30,10,40)),bloc([-.4,2.4,-.1],[.5,1,.5],OR,"Metal","Block",A(10,0,-20))];
const COURONNE=[...Array(8).keys()].flatMap(k=>{const a=k*45,q=A(0,a),d=q.mul(new CF(new V(0,0,-.62))).p;return[bloc([d.X,0,d.Z],[.56,.4,.14],OR,"Metal","Block",q),bloc([d.X,.42,d.Z],[.22,.5,.13],OR,"Metal","Block",q),bloc([d.X,.05,d.Z*1.02],[.17,.17,.2],[.9,.08,.12],"Neon","Block",q)]});
const LIASSE=[bloc([0,0,0],[.9,.2,.5],[.3,.62,.3],""),bloc([0,0,0],[.24,.22,.52],[.93,.88,.7],"")];
const ecrire=(f,...l)=>fs.writeFileSync(f,JSON.stringify(l.flat(3)));
const main=(l,n="RightHand")=>{const h=l.find(x=>x.n===n);return new CF(new V(...h.p),h.r)};

// 1. La course devant le manoir.
{const a=acteur(1,[-3.9,0,95.6,170],{...course(1),RightShoulder:[150,0,-12],RightElbow:[20],Neck:[10,2]}),b=acteur(3,[4,0,95.2,188],{...course(-1),LeftShoulder:[150,0,14],LeftElbow:[15],Neck:[8,0]}),c=acteur(2,[-8.6,0,90.5,168],course(-1)),d=acteur(4,[8.8,0,90.5,192],course(1));
 const cerf=acteur(5,[0,0,89.6,180],{Waist:[-18,0,0],Neck:[8],LeftShoulder:[60,0,-55],LeftElbow:[45],RightShoulder:[150,0,18],RightElbow:[25],LeftHip:[40],LeftKnee:[-50],RightHip:[-25],RightKnee:[-20]},HACHE);
 const m1=main(a),m3=main(b,"LeftHand");
 ecrire("affiche_course.json",a,b,c,d,cerf,mene(SAC.map(x=>({...x,p:x.p.map(v=>v*.62),s:x.s.map(v=>v*.62)})),new CF(new V(m1.p.X-.9,m1.p.Y+1.2,m1.p.Z-1)).mul(A(0,20,14))),mene(COURONNE,new CF(new V(m3.p.X,m3.p.Y+.6,m3.p.Z)).mul(A(15,10,-10))),
  [[-1.6,5.4,97],[1.6,6.6,96],[-2.4,8,94],[6.4,9,93],[-6.6,8.6,94]].map((p,i)=>mene(LIASSE,new CF(new V(...p)).mul(A(i*50,i*70,i*35)))))}
// 2. L'icône : le raton file avec la couronne, le cerf juste derrière.
{const a=acteur(1,[-.7,0,0,172],{Waist:[-8,-6],Neck:[6,-8,6],RightShoulder:[158,0,-24],RightElbow:[14],LeftShoulder:[-20,0,-14],LeftElbow:[80],LeftHip:[40],LeftKnee:[-50],RightHip:[-30],RightKnee:[-30]});
 const cerf=acteur(5,[2,0,-3.1,166],{Waist:[-20,0,6],Neck:[2,0,8],LeftShoulder:[122,0,-34],LeftElbow:[50],RightShoulder:[40,0,20],RightElbow:[60]});const m=main(a);
 ecrire("affiche_icone.json",a,cerf,mene(COURONNE,new CF(new V(m.p.X,m.p.Y+.75,m.p.Z)).mul(A(18,10,10))));const y=l=>l.filter(x=>x.n==="Eyes").map(x=>x.p.map(v=>+v.toFixed(1)));console.log("yeux raton",y(a)[0],"yeux cerf",y(cerf)[0],"main",m.p.Y)}
// 3. Le cerf au bout du couloir.
{const cerf=acteur(5,[0,1,-36,180],{Waist:[-10],Neck:[6,0,12],LeftShoulder:[8,0,-14],LeftElbow:[20],RightShoulder:[20,0,8],RightElbow:[40]},HACHE);ecrire("affiche_couloir.json",cerf)}
// Le cerf avance dans le couloir : 72 images (3 s) pour la vidéo.
if(process.argv.includes("video")){const I=[];for(let i=0;i<72;i++){const t=i/24,f=t*5.2,s=Math.sin(f),k=Math.cos(f);I.push(acteur(5,[Math.sin(f)*.12,1,-44+t*3.6,180],{Waist:[-12-(t>2.3?(t-2.3)*22:0),s*8,-k*2],Neck:[8,0,t>1.4&&t<1.75?Math.sin((t-1.4)/.35*Math.PI)*24:0],LeftHip:[7+s*27],RightHip:[7-s*27],LeftKnee:[-14-Math.max(k,0)*30],RightKnee:[-14-Math.max(-k,0)*30],LeftAnkle:[7-s*27+Math.max(k,0)*30],RightAnkle:[7+s*27+Math.max(-k,0)*30],LeftShoulder:[4-s*20+(t>2.2?(t-2.2)*110:0),0,-9],LeftElbow:[22],RightShoulder:[14+s*8,0,8],RightElbow:[40]},HACHE))}
 fs.writeFileSync("video_couloir.json",JSON.stringify(I))}
// La façade seule : le reste de la maison ne se voit pas de la rue.
if(fs.existsSync("maison.json"))ecrire("affiche_facade.json",JSON.parse(fs.readFileSync("maison.json")).filter(p=>p.p[2]+p.s[2]/2>50&&p.p[2]<100));
const CFV=(x,y,z)=>new CF(new V(x,y,z));
export{acteur,assembler,E,fs,mene,bloc,SAC,LIASSE,COURONNE,main,HACHE,A,CFV};
