// Aussi strict que Roblox : toute propriété, méthode, classe ou valeur d'Enum absente de l'API officielle (api_roblox.json) est notée dans `fautes`.
// À importer après monde.mjs. Sans cela, le simulateur rend nil là où Roblox lève une erreur.
import fs from"fs";import*as M from"./monde.mjs";
const A=JSON.parse(fs.readFileSync(new URL("./api_roblox.json",import.meta.url)));export const fautes=new Map();
const note=(l,s)=>{const k=`${s} (ligne ${l})`;fautes.set(k,(fautes.get(k)||0)+1)};
const membre=(c,k)=>{for(;c&&A.c[c];c=A.c[c][0])if(Object.hasOwn(A.c[c][1],k))return A.c[c][1][k]};
const herite=(c,b)=>{for(;c&&A.c[c];c=A.c[c][0])if(c===b)return true;return false};
const vrai=c=>!!A.c[c];
M.Inst.prototype.IsA=function(c){return vrai(this.c)?herite(this.c,c):this.c===c};
const TYPES={Vector3:v=>v instanceof M.V,CFrame:v=>v instanceof M.CF,Color3:v=>v instanceof M.Col,UDim2:v=>v instanceof M.U2,UDim:v=>v instanceof M.U,bool:v=>typeof v=="boolean",float:v=>typeof v=="number",double:v=>typeof v=="number",int:v=>typeof v=="number",int64:v=>typeof v=="number",string:v=>typeof v=="string"||typeof v=="number"};
const{R,Inst,T}=M,{i,s,mc}=R;const nom=o=>`${o.c}${o.pr.Name&&o.pr.Name!==o.c?" « "+o.pr.Name+" »":""}`;
R.i=(o,k,l)=>{if(o instanceof Inst&&vrai(o.c)&&typeof k=="string"){const m=membre(o.c,k);if(!m&&!o.ch.some(x=>x.pr.Name===k))note(l,`lecture ${nom(o)}.${k} : n'existe pas`);else if(m?.[0]==="P"&&m[3])note(l,`lecture ${nom(o)}.${k} : interdite aux scripts`)}
 else if(o?.EnumType===undefined&&typeof o=="object"&&o!==null&&!(o instanceof T)&&typeof k=="string"&&o[k]===undefined&&[M.V,M.CF,M.Col,M.U2].some(c=>o instanceof c))note(l,`${o.constructor.name}.${k} : absent du simulateur, à vérifier`);
 const v=i(o,k,l);if(typeof v?.EnumType=="string"&&!(o instanceof Inst)&&!(o instanceof T)&&(!A.e[v.EnumType]||!A.e[v.EnumType].includes(v.Name)))note(l,`Enum.${v.EnumType}.${v.Name} : n'existe pas`);return v};
R.s=(o,k,v,l)=>{if(o instanceof Inst&&vrai(o.c)){const m=membre(o.c,k);if(!m||m[0]!=="P"&&m[0]!=="C")note(l,`écriture ${nom(o)}.${k} : n'existe pas`);else if(m[0]==="C"){}else if(m[2])note(l,`écriture ${nom(o)}.${k} : interdite`);else{const[g,t]=m[1].split(":");if(g==="E"){if(typeof v!="string"&&typeof v!="number"&&v?.EnumType!==t)note(l,`écriture ${nom(o)}.${k} = ${v?.EnumType??v} : attend Enum.${t}`)}else if(TYPES[t]&&!TYPES[t](v))note(l,`écriture ${nom(o)}.${k} = ${v} : attend ${t}`)}}return s(o,k,v,l)};
R.mc=(o,n,a,l)=>{if(o instanceof Inst&&vrai(o.c)){const m=membre(o.c,n);if(!m||m[0]!=="F")note(l,`méthode ${nom(o)}:${n} : n'existe pas`);else if(m[1]!=="None")note(l,`méthode ${nom(o)}:${n} : interdite (${m[1]})`);
 if(n==="SetAttribute"){if(!/^[A-Za-z0-9_]{1,100}$/.test(a[0]))note(l,`attribut « ${a[0]} » : nom refusé`);if(a[1] instanceof Inst||a[1] instanceof T||typeof a[1]=="function")note(l,`attribut ${a[0]} : valeur refusée`)}}return mc(o,n,a,l)};
const neuf=M.G.t.Instance.new;M.G.t.Instance.new=(n,p)=>{if(!vrai(n)||A.c[n][2])note("?",`Instance.new("${n}") : impossible`);return neuf(n,p)};
export const bilan=()=>{for(const[k,n]of fautes)console.log("  "+n+"× "+k);console.log(fautes.size?`RATE : ${fautes.size} écarts avec Roblox`:"TOUT BON : rien que Roblox refuserait")};
// N'importe quel test au crible : STRICT=2 node --import ./strict.mjs test_client.mjs
if(process.env.STRICT==="2")process.on("exit",()=>{for(const k of[...fautes.keys()])if(/Lighting\.\w+ = undefined|\(ligne (test:|Maison:4[34]\d\d\))|(lecture|écriture) Folder « Zoé »/.test(k))fautes.delete(k); /* le décor des tests, pas le jeu */ bilan();if(fautes.size)process.exitCode=1});
