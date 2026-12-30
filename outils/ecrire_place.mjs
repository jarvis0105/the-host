import fs from "fs"; import{lister,ranger}from"./matieres_place.mjs"; import zlib from "zlib";
// Remplace les douze scripts du .rbxl par ceux du dossier, reconnus à leur première ligne (ne pas changer ces lignes).
import{fileURLToPath}from"url";const tete=s=>s.trim().split(/\r?\n/)[0];const R=fileURLToPath(new URL("../",import.meta.url)),F=R+"PasChezMoi.rbxl",d=fs.readFileSync(F);
const nouv=new Map();for(const f of fs.readdirSync(R).filter(f=>f.endsWith(".luau"))){const s=fs.readFileSync(R+f,"utf8");nouv.set(tete(s),s)};
const out=[d.subarray(0,32)];let p=32,n=0;const autres=[];
while(p<d.length){const t=d.toString("latin1",p,p+4),c=d.readUInt32LE(p+4),u=d.readUInt32LE(p+8),brut=d.subarray(p,p+16+(c||u));p+=brut.length;let b=brut.subarray(16);
 if(t==="PROP"){if(c)b=zlib.zstdDecompressSync(b);const l=b.readUInt32LE(4);
  if(b.toString("latin1",8,8+l)==="Source"&&b[8+l]===1){let q=9+l;const m=[b.subarray(0,q)];while(q<b.length){const k=b.readUInt32LE(q);let s=b.subarray(q+4,q+4+k);q+=4+k;const x=nouv.get(tete(s.toString("utf8")));if(x){s=Buffer.from(x);n++}const e=Buffer.alloc(4);e.writeUInt32LE(s.length);m.push(e,s)}
   const nb=Buffer.concat(m),z=zlib.zstdCompressSync(nb),h=Buffer.from(brut.subarray(0,16));h.writeUInt32LE(z.length,4);h.writeUInt32LE(nb.length,8);out.push(h,z);continue}}
 out.push(brut)}
if(n!==12)throw Error("scripts reconnus : "+n);const V=lister(fs.readFileSync(R+"Config.luau","utf8"));fs.writeFileSync(F+".tmp",V.length?ranger(Buffer.concat(out),V):Buffer.concat(out));fs.renameSync(F+".tmp",F);console.log("remplaces",n,"; matieres",V.map(v=>v.nom).join(" "))
