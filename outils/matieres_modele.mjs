// Les matières des lieux en un seul modèle Roblox (modeles/matieres.rbxm) : un script ne peut pas donner ses images à un MaterialVariant, mais il peut en charger un tout fait, une fois le serveur parti.
// Numéros des images : outils/matieres.json. Puis envoi « matieres_modele », numéro dans Matieres3D (Config.luau). Noms : <plan>_<matière>, lus par la fin de Hud.client.luau.
import fs from"fs";import zlib from"zlib";
const I=JSON.parse(fs.readFileSync(new URL("matieres.json",import.meta.url)));
// variante : [Enum.Material, studs par carreau, couleur, relief et rugosité (si autres)]
export const LISTE={nef_Brick:[848,10,"nef_mur"],nef_Marble:[784,14,"nef_sol"],nef_Limestone:[820,9,"nef_taille"],nef_Concrete:[816,9,"nef_taille"],nef_Slate:[800,10,"nef_voute"],
 sejour_Carpet:[2305,13,"sejour_tapis"],sejour_Plaster:[2310,5,"sejour_mur"],sejour_WoodPlanks:[528,9,"sejour_sol"],sejour_Wood:[512,6,"sejour_bois"],sejour_Brick:[848,7,"sejour_brique"],
 dedale_Concrete:[816,6,"bureaux_mur"],dedale_Carpet:[2305,12,"bureaux_sol"],dedale_Plaster:[2310,24,"bureaux_haut"]};
const V=Object.entries(LISTE).map(([nom,[base,pas,c,r=c]])=>{const ids=[I[c+"_couleur"],I[r+"_relief"],I[r+"_rugosite"]];if(ids.some(i=>!i))throw Error("numéro manquant : "+nom);return{nom,base,pas,ids}});
const u32=v=>{const b=Buffer.alloc(4);b.writeUInt32LE(v>>>0);return b},txt=s=>Buffer.concat([u32(Buffer.byteLength(s)),Buffer.from(s)]);
const tresse=l=>{const n=l.length,b=Buffer.alloc(4*n);l.forEach((v,i)=>{for(let k=0;k<4;k++)b[k*n+i]=v>>>(24-8*k)&255});return b},zz=v=>(v<<1)^(v>>31),refs=l=>tresse(l.map((v,i)=>zz(v-(i?l[i-1]:0))));
const flot=v=>{const b=Buffer.alloc(4);b.writeFloatBE(v);const x=b.readUInt32BE();return(x<<1|x>>>31)>>>0};
const morceau=(t,b)=>{const z=zlib.zstdCompressSync(b),h=Buffer.alloc(16);h.write(t,0,"latin1");h.writeUInt32LE(z.length,4);h.writeUInt32LE(b.length,8);return Buffer.concat([h,z])};
const n=V.length,R=V.map((_,i)=>i+1),inst=(id,cl,r)=>morceau("INST",Buffer.concat([u32(id),txt(cl),Buffer.from([0]),u32(r.length),refs(r)])),prop=(id,nom,ty,c)=>morceau("PROP",Buffer.concat([u32(id),txt(nom),Buffer.from([ty]),c]));
const contenu=k=>Buffer.concat([tresse(V.map(()=>zz(1))),u32(n),...V.map(v=>txt("rbxassetid://"+v.ids[k])),u32(0),u32(0)]);
const tete=Buffer.concat([Buffer.from("3c726f626c6f782189ff0d0a1a0a0000","hex"),u32(2),u32(n+1),Buffer.alloc(8)]);
const fin=Buffer.concat([Buffer.from("END\0"),u32(0),u32(9),u32(0),Buffer.from("</roblox>")]);
const tout=[0,...R];
fs.writeFileSync(new URL("../modeles/matieres.rbxm",import.meta.url),Buffer.concat([tete,inst(0,"Folder",[0]),inst(1,"MaterialVariant",R),prop(0,"Name",1,txt("Matieres")),prop(1,"BaseMaterial",0x12,tresse(V.map(v=>v.base))),
 ...["ColorMapContent","NormalMapContent","RoughnessMapContent"].map((k,i)=>prop(1,k,0x22,contenu(i))),prop(1,"Name",1,Buffer.concat(V.map(v=>txt(v.nom)))),prop(1,"StudsPerTile",4,tresse(V.map(v=>flot(v.pas)))),
 morceau("PRNT",Buffer.concat([Buffer.from([0]),u32(n+1),refs(tout),refs([-1,...R.map(()=>0)])])),fin]));
console.log(V.map(v=>v.nom+" = { "+v.ids.join(", ")+" }").join(",\n"));
