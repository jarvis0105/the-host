// Les quatre ratons montés par le vrai code du jeu, vus de face, des deux côtés et de dos → ecrans/tour_raton.json, puis : python3 tour_raton.py sortie.jpg. SKIN=pelage_or : habillés.
process.env.SCULPTURES="1";const fs=(await import("fs")).default,M=await import("./monde.mjs"),{assembler}=await import("./acteurs.mjs");let s=fs.readFileSync("../Maison.server.luau","utf8");s=s.slice(0,s.indexOf("-- Boucle des manches"));
const L=(process.env.SKINS||"").split(" ").filter(Boolean),V=M.V,CF=M.CF,A=(x,y=0,z=0)=>M.G.t.CFrame.Angles(x*Math.PI/180,y*Math.PI/180,z*Math.PI/180);
if(L.length)s+="\n"+L.map((q,i)=>`do local a = Catalogue.ParId["${q}"] local p = creerCorps("intrus", "${["Brain","Sneak","Carry"][i%3]}", { [a.slot] = a.id }) p.Name = "Tour${i}" p.Parent = workspace end`).join("\n");
M.modeles();const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);M.charger("Maison",s,M.scr);
const P=M.game.GetService("ReplicatedStorage").ch.filter(x=>x.pr.Name==="PortraitsPasChezMoi").pop(),corps=L.length?L.map((q,i)=>M.workspace.FindFirstChild("Tour"+i)):(process.env.QUI?.split(" ")||["raton1","raton2","raton3","raton5"]).map(n=>P.FindFirstChild(n));
const pose={Waist:[-8],Neck:[8],LeftShoulder:[22,0,9],RightShoulder:[18,0,-9],LeftElbow:[62],RightElbow:[56],LeftHip:[12],RightHip:[8],LeftKnee:[-22],RightKnee:[-18],LeftAnkle:[10],RightAnkle:[10]},o=[];
corps.forEach((m,k)=>{for(const d of m.desc())if(d.c==="AnimationConstraint")d.pr.Transform=pose[d.pr.Name]?A(...pose[d.pr.Name]):new CF();
 const T=assembler(m),r=m.FindFirstChild("HumanoidRootPart").pr.CFrame.p;[0,90,180,270].forEach((a,j)=>{const pl=new CF(new V(9-j*6,-k*6.6,0)).mul(A(0,a+12)).mul(new CF(new V(-r.X,-r.Y,-r.Z)));
  for(const[x,c]of T){if((x.pr.Transparency??0)>.6||x.pr.Name==="body_geom")continue;const q=pl.mul(c),z=x.pr.Size;o.push({n:x.pr.Name,g:x.pr.Maille,s:[z.X,z.Y,z.Z],p:[q.p.X,q.p.Y,q.p.Z],r:q.r,c:[x.pr.Color.R,x.pr.Color.G,x.pr.Color.B],f:x.pr.Shape?.Name||"Block",m:x.pr.Material?.Name||"",tr:0,w:0})}})});
fs.writeFileSync("ecrans/tour_raton.json",JSON.stringify(o));console.log(corps.length,"ratons",o.length,"pièces");process.exit();
