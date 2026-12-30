// Range les matières de CONFIG.Matieres (Config.luau) dans MaterialService, au cœur de PasChezMoi.rbxl : un script n'a pas le droit de créer un MaterialVariant avec ses images. Appelé par ecrire_place.mjs.
// Relançable : les anciennes sont remplacées. Un numéro à 0 : rien n'est écrit pour ce lieu.
import zlib from"zlib";
const PAVE={Mur:[848,10],Sol:[784,12]}; // Enum.Material (Brick, Marble) et studs par carreau : la pièce doit déjà avoir cette matière
export function lister(config){const b=config.match(/\tMatieres = \{(.*)\},? --/)?.[1]||"",r=[];for(const[,plan,roles]of b.matchAll(/(\w+) = \{((?: \w+ = \{[^}]*\},?)+) \}/g))for(const[,role,ids]of roles.matchAll(/(\w+) = \{([^}]*)\}/g)){const n=ids.match(/\d+/g);if(n?.length===3&&!n.includes("0"))r.push({nom:plan+role,ids:n,base:PAVE[role][0],pas:PAVE[role][1]})}return r}
const u32=v=>{const b=Buffer.alloc(4);b.writeUInt32LE(v>>>0);return b},txt=s=>Buffer.concat([u32(Buffer.byteLength(s)),Buffer.from(s)]);
const tresse=l=>{const n=l.length,b=Buffer.alloc(4*n);l.forEach((v,i)=>{for(let k=0;k<4;k++)b[k*n+i]=v>>>(24-8*k)&255});return b},zz=v=>(v<<1)^(v>>31),refs=l=>tresse(l.map((v,i)=>zz(v-(i?l[i-1]:0))));
const flot=v=>{const b=Buffer.alloc(4);b.writeFloatBE(v);const x=b.readUInt32BE();return(x<<1|x>>>31)>>>0};
const lireT=(b,q,n)=>Array.from({length:n},(_,i)=>b[q+i]<<24|b[q+n+i]<<16|b[q+2*n+i]<<8|b[q+3*n+i]),lireR=(b,q,n)=>{let a=0;return lireT(b,q,n).map(v=>a=a+((v>>>1)^-(v&1))|0)};
const lz=(b,n)=>{const o=Buffer.alloc(n);let i=0,p=0;while(i<b.length){const t=b[i++];let l=t>>4,x;if(l===15)do{x=b[i++];l+=x}while(x===255);b.copy(o,p,i,i+l);i+=l;p+=l;if(i>=b.length)break;const f=b[i]|b[i+1]<<8;i+=2;let m=t&15;if(m===15)do{x=b[i++];m+=x}while(x===255);m+=4;while(m--){o[p]=o[p-f];p++}}return o};
const ouvrir=(c,n,b)=>!c?b:b.readUInt32LE(0)===0xFD2FB528?zlib.zstdDecompressSync(b):lz(b,n);
const morceau=(t,b)=>{const z=zlib.zstdCompressSync(b),h=Buffer.alloc(16);h.write(t,0,"latin1");h.writeUInt32LE(z.length,4);h.writeUInt32LE(b.length,8);return Buffer.concat([h,z])};
export function ranger(d,V){const L=[];let p=32,type=-1,service,maxi=0;
 while(p<d.length){const t=d.toString("latin1",p,p+4),c=d.readUInt32LE(p+4),n=d.readUInt32LE(p+8),e=p+16+(c||n);const m={t,brut:d.subarray(p,e)};if(t==="INST"||t==="PRNT"||t==="PROP")m.lu=()=>ouvrir(c,n,d.subarray(p0+16,e));const p0=p;if(t==="INST"){const b=m.lu(),l=b.readUInt32LE(4);m.id=b.readUInt32LE(0);m.cl=b.toString("latin1",8,8+l);m.refs=lireR(b,b[8+l]?13+l:13+l,b.readUInt32LE(9+l));type=Math.max(type,m.id);maxi=m.refs.reduce((a,x)=>Math.max(a,x),maxi);if(m.cl==="MaterialService")service=m.refs[0]}else if(t==="PROP")m.id=m.lu().readUInt32LE(0);L.push(m);p=e}
 if(service===undefined)throw Error("MaterialService absent de la place");
 const vieux=L.filter(m=>m.cl==="MaterialVariant"),ot=new Set(vieux.flatMap(m=>m.refs)),ids=new Set(vieux.map(m=>m.id));
 let reste=L.filter(m=>!((m.t==="INST"||m.t==="PROP")&&ids.has(m.id)));const id=ids.size?[...ids][0]:type+1,R=V.map((_,i)=>maxi+1+i),n=V.length;
 const tete=Buffer.from(d.subarray(0,32));tete.writeInt32LE(d.readInt32LE(16)-vieux.length+(n?1:0),16);tete.writeInt32LE(d.readInt32LE(20)-ot.size+n,20);
 const prop=(nom,ty,corps)=>morceau("PROP",Buffer.concat([u32(id),txt(nom),Buffer.from([ty]),corps]));
 const contenu=l=>Buffer.concat([tresse(l.map(()=>zz(1))),u32(n),...l.map(i=>txt("rbxassetid://"+i)),u32(0),u32(0)]);
 const neufs=n?[prop("Name",1,Buffer.concat(V.map(v=>txt(v.nom)))),prop("BaseMaterial",0x12,tresse(V.map(v=>v.base))),prop("StudsPerTile",4,tresse(V.map(v=>flot(v.pas)))),...["ColorMapContent","NormalMapContent","RoughnessMapContent"].map((k,i)=>prop(k,0x22,contenu(V.map(v=>v.ids[i]))))]:[];
 const out=[tete];let inst=false;for(const m of reste){if(m.t==="PROP"&&!inst){inst=true;if(n)out.push(morceau("INST",Buffer.concat([u32(id),txt("MaterialVariant"),Buffer.from([0]),u32(n),refs(R)])))}
  if(m.t==="PRNT"){out.push(...neufs);const b=m.lu(),k=b.readUInt32LE(1);let c=lireR(b,5,k),q=lireR(b,5+4*k,k);const g=c.map((x,i)=>[x,q[i]]).filter(([x])=>!ot.has(x)).concat(R.map(x=>[x,service]));out.push(morceau("PRNT",Buffer.concat([Buffer.from([b[0]]),u32(g.length),refs(g.map(x=>x[0])),refs(g.map(x=>x[1]))])))}else out.push(m.brut)}
 return Buffer.concat(out)}
