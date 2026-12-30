// Les vraies matières : posées si toutes les images du lieu arrivent, jamais sinon ; la teinte d'origine revient ; rien d'autre n'est touché.
import fs from"fs";import zlib from"zlib";import*as M from"./monde.mjs";await import("./gui.mjs");let ko=0;const dit=(b,...t)=>{console.log(b?"ok":"<<< RATE",...t);if(!b)ko=1};
const h=fs.readFileSync("../Hud.client.luau","utf8"),bloc=h.slice(h.indexOf("local MATIERES = {")),J=JSON.parse(fs.readFileSync("matieres.json"));
dit(Object.values(J).every(i=>i.length>9),"un vrai numéro pour chaque image");const d0=fs.readFileSync("../PasChezMoi.rbxl");let q0=32,classes="";while(q0<d0.length){const c=d0.readUInt32LE(q0+4),n=d0.readUInt32LE(q0+8),b=d0.subarray(q0+16,q0+16+(c||n));if(d0.toString("latin1",q0,q0+4)==="INST")classes+=(c?zlib.zstdDecompressSync(b):b).toString("latin1",8,40)+"\n";q0+=16+(c||n)}
dit(classes.includes("SurfaceAppearance")&&!classes.includes("MaterialVariant"),"rien dans la place : le serveur démarre sans elles");
const {LISTE}=await import("./matieres_modele.mjs");for(const[n,[b,,c]]of Object.entries(LISTE)){const[p,m]=n.split("_"),t=bloc.split("\t"+p+" = {")[1].split("\n\t},")[0];dit(new RegExp("\\b"+m+" = \\{ \\{[^}]*\\}, "+J[c+"_couleur"]).test(t),n,"décrite chez le joueur")}
const ms=M.game.GetService("MaterialService");for(const n of Object.keys(LISTE)){const v=new M.Inst("MaterialVariant");v.pr.Name=n;v.ecrit("Parent",ms)}
for(const[etat,pose]of[["Success",true],["Failure",false]]){
 M.Inst.prototype.PreloadAsync=function(l,f){for(const i of l.arr())f(i,M.G.t.Enum.AssetFetchStatus?.[etat]??etat)};let tours=0;M.G.t.task.wait=()=>{if(++tours>40)throw Error("FIN");return 0};
 const s=`local tableau = Instance.new("Folder") tableau:SetAttribute("Plan", "nef") tableau:SetAttribute("EnManche", true)
local m = Instance.new("Folder") m.Name = "Maison" m.Parent = workspace
local function p(nom, mat, c, t, y) local q = Instance.new("Part") q.Name, q.Material, q.Color, q.Transparency, q.Size, q.MaterialVariant = nom, Enum.Material[mat], Color3.fromRGB(c, c, c), t or 0, Vector3.new(8, y or 8, 1), "" q.Parent = m end
p("Mur", "Brick", 92) p("Clair", "Slate", 200) p("Neon", "Neon", 90) p("Cache", "Brick", 90, 1) p("Appareil", "Slate", 40, 0, 0.04)
${bloc}`;try{M.charger("Matieres"+etat,s,M.scr)}catch(e){if(!/FIN/.test(e))throw e}await new Promise(r=>setTimeout(r,50));
 const d=M.workspace.FindFirstChild("Maison"),q=n=>d.FindFirstChild(n).pr;dit((q("Mur").MaterialVariant==="nef_Brick")===pose,etat,": mur",pose?"en pierre":"inchangé");
 dit(Math.abs(q("Mur").Color.R-(pose?1:92/255))<.01,etat,": teinte juste");dit(["Clair","Neon","Cache"].every(n=>!q(n).MaterialVariant),etat,": le reste intact");dit((q("Appareil").Transparency===1)===pose,etat,": joints");d.Destroy()}
process.exit(ko);
