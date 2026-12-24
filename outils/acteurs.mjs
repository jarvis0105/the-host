// Les vrais corps de la place, avec leurs articulations, dans le simulateur : partagé par test_film.mjs et test_fete.mjs.
import fs from"fs";import*as M from"./monde.mjs";import{lire}from"./arbre.mjs";
const P=M.Inst.prototype,CF=M.CF,V=M.V;
const a=lire(M.D+"PasChezMoi.rbxl"),enf=i=>a.enfants.get(i)||[];
export function corps(nom){let id;for(const[i,n]of a.nom)if(n===nom&&a.classe.get(i)==="Model")id=i;const m=new Map();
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
export function assembler(m){const L=new Map(),W=new Map(),fait=new Map(),ou=m.FindFirstChild("HumanoidRootPart").pr.CFrame;for(const d of m.desc()){if(d.c==="AnimationConstraint")L.set(d.pr.Attachment1.par,d);if(d.c==="Weld"&&(d.pr.Name==="Charniere"||d.pr.Name==="Pivot"))W.set(d.pr.Part1,[d.pr.Part0,d.pr.C0.mul(d.pr.C1.Inverse())]);if(d.c==="WeldConstraint"&&d.pr.Part0&&d.pr.Part1)W.set(d.pr.Part1,[d.pr.Part0,d.pr.Part0.pr.CFrame.Inverse().mul(d.pr.Part1.pr.CFrame)])}
 const pl=x=>{if(fait.has(x))return fait.get(x);const l=L.get(x),w=W.get(x);const r=l?pl(l.pr.Attachment0.par).mul(l.pr.Attachment0.pr.CFrame).mul(l.pr.Transform).mul(l.pr.Attachment1.pr.CFrame.Inverse()):w?pl(w[0]).mul(w[1]):ou;fait.set(x,r);return r};
 return m.parts().map(x=>[x,pl(x)])}

const{m:_}=M.modeles();const mods=M.game.desc().concat(Object.values(M.services).flatMap(s=>s.desc())).find(x=>x.pr.Name==="CorpsCarry").par;
for(const x of[...mods.ch])if(x.pr.Name.startsWith("Corps")){x.ecrit("Parent",undefined);corps(x.pr.Name).ecrit("Parent",mods)}
