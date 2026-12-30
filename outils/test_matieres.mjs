// Les vraies matières d'un lieu : posées si toutes leurs images arrivent, sinon rien ne change ; et bien rangées dans la place.
import fs from"fs";import zlib from"zlib";import*as M from"./monde.mjs";import{lister}from"./matieres_place.mjs";await import("./gui.mjs");let ko=0;const dit=(b,...t)=>{console.log(b?"ok":"<<< RATE",...t);if(!b)ko=1};
const L=lister(fs.readFileSync("../Config.luau","utf8"));dit(L.length===2,"matières lues dans Config :",L.map(x=>x.nom).join(" "));
const d=fs.readFileSync("../PasChezMoi.rbxl");let p=32,vu="";while(p<d.length){const c=d.readUInt32LE(p+4),n=d.readUInt32LE(p+8),b=d.subarray(p+16,p+16+(c||n));if(c&&b.readUInt32LE(0)===0xFD2FB528&&d.toString("latin1",p,p+4)==="PROP"){const r=zlib.zstdDecompressSync(b),l=r.readUInt32LE(4);if(/MapContent$/.test(r.toString("latin1",8,8+l)))vu+=r.toString("latin1")}p+=16+(c||n)}
for(const x of L)dit(x.ids.every(i=>vu.includes(i)),x.nom,"est dans la place");
const s=fs.readFileSync("../Hud.client.luau","utf8"),bloc=s.slice(s.indexOf("-- Les vraies matières d'un lieu"));const ms=M.game.GetService("MaterialService");for(const x of L){const v=new M.Inst("MaterialVariant");v.pr.Name=x.nom;v.ecrit("Parent",ms)}
for(const[etat,pose]of[["Success",true],["Failure",false]]){
 M.Inst.prototype.PreloadAsync=function(l,f){for(const i of l.arr())f(i,M.G.t.Enum.AssetFetchStatus?.[etat]??etat)};M.G.t.task.wait=()=>0;
 M.charger("Matieres"+etat,`local CONFIG = require(game:GetService("ReplicatedStorage"):WaitForChild("Config"))
for _, n in { "Mur", "Sol", "Joint" } do local p = Instance.new("Part") p.Name = n .. "${etat}" p.Color = Color3.new(0.5, 0, 0) p.Transparency = 0 p:SetAttribute("Variante", "nef" .. n) p:AddTag("Variante") p.Parent = workspace end
${bloc}`,M.scr);await new Promise(r=>setTimeout(r,50));const q=n=>M.workspace.FindFirstChild(n+etat).pr;
 dit((q("Mur").MaterialVariant==="nefMur")===pose&&(q("Sol").MaterialVariant==="nefSol")===pose,"chargement",etat,": matière",pose?"posée":"absente");
 dit((q("Mur").Color.G===1)===pose&&(q("Joint").Transparency===1)===pose,"chargement",etat,": teinte et joints",pose?"changés":"inchangés");
 for(const n of["Mur","Sol","Joint"])M.workspace.FindFirstChild(n+etat).Destroy()}
process.exit(ko);
