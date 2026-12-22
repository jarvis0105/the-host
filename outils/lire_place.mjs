import fs from "fs"; import zlib from "zlib";
import{fileURLToPath}from"url";const R=fileURLToPath(new URL("../",import.meta.url)), d=fs.readFileSync(R+"PasChezMoi.rbxl");
let p=32, src=[], fin=false;
while(p<d.length){const nom=d.toString("latin1",p,p+4),c=d.readUInt32LE(p+4),n=d.readUInt32LE(p+8);p+=16;let b=d.subarray(p,p+(c||n));p+=c||n;
 if(nom==="PROP"){ if(c){ if(b.readUInt32LE(0)!==0xFD2FB528) continue; b=zlib.zstdDecompressSync(b);}
  const l=b.readUInt32LE(4); if(b.toString("latin1",8,8+l)==="Source"&&b[8+l]===1){let q=9+l;while(q<b.length){const k=b.readUInt32LE(q);src.push(b.toString("utf8",q+4,q+4+k));q+=4+k;}}}
 if(nom.startsWith("END")){fin=true;break}}
console.log("fichier complet :",fin,"; scripts :",src.length);
for(const f of fs.readdirSync(R).filter(f=>f.endsWith(".luau"))){const t=fs.readFileSync(R+f,"utf8").trim();console.log(f, src.some(s=>s.trim()===t)?"identique":"DIFFERENT");}
