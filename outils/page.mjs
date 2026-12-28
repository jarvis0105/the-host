// La page Roblox : écrit scene_icone, scene_logo et scene_page1 à 4. Lancer avec SCULPTURES=1, après « lieux.mjs » pour reception, bassins et nef ; puis « bash fins.sh » et « node publication.mjs ».
import{acteur,fs}from"./affiche.mjs";
const vers=(x,z,X,Z)=>Math.atan2(x-X,z-Z)*180/Math.PI;
const scene=(n,l,o)=>{fs.writeFileSync(`fin_${n}.json`,JSON.stringify(l.flat(3)));fs.writeFileSync(`scene_${n}.json`,JSON.stringify({taille:[1920,1080],ambiante:.05,expo:1,...o,fichiers:[...(o.fichiers||[]),`fin_${n}.json`]}))};
const yeux=l=>l.map(x=>x.n==="Eyes"?{...x,s:x.s.map(v=>v*1.7)}:x); // un peu plus gros : l'icône se voit en tout petit
const court=(s,p)=>({Waist:[-16,s*10],Neck:[14,-s*8],LeftHip:[s*55],RightHip:[-s*55],LeftKnee:[s>0?-60:-25],RightKnee:[s>0?-25:-60],LeftShoulder:[-s*50,0,-8],RightShoulder:[s*50,0,8],LeftElbow:[80],RightElbow:[80],...p});
const NOIR=[[.03,.03,.045],[.004,.004,.008]];
// L'icône : elle se voit en tout petit, donc deux têtes et rien d'autre.
scene("icone",[yeux(acteur(5,[.5,0,-1.2,vers(.5,-1.2,0,9)],{Machoire:27,Waist:[-46,0,-3],Neck:[44,0,7],LeftShoulder:[60,0,-46],LeftElbow:[60],RightShoulder:[60,0,46],RightElbow:[60]})),
 acteur(1,[-1.05,.35,3.1,vers(-1.05,3.1,-.3,9)],{Visage:"Effroi",Waist:[4],Neck:[2,-10,-6],LeftShoulder:[30,0,-10],RightShoulder:[30,0,10]})],
 {taille:[1024,1024],vide:true,oeil:[0,5.3,9.6],vise:[0,5.95,0],focale:68,ambiante:.02,fond:.25,ciel:NOIR,lampes:[[[-4,7,7.5],300,[1,.7,.45],.5],[[5,10,-5],1300,[1,.14,.07],.7],[[-6,10,-5],900,[.5,.64,1],.7],[[2.6,4.4,5.4],110,[1,.32,.16],.4]]});
// Le logo : la tête du cerf seule.
scene("logo",[yeux(acteur(5,[0,0,0,180],{Machoire:12,Neck:[4]}).filter(x=>/cerf\/(Head|Machoire|Oreille)/.test(x.g||"")||x.n==="Eyes"))],
 {taille:[1024,1024],vide:true,oeil:[0,7.4,16],vise:[0,7.9,0],focale:110,ambiante:.05,fond:.25,ciel:NOIR,expo:1.3,lampes:[[[-5,10,9],600,[1,.8,.6],.6],[[6,10,-4],700,[1,.16,.08],.7],[[-6,9,-4],600,[.5,.64,1],.7]]});
// 1. La poursuite, dans l'allée d'honneur.
{const f=(k,x,z,s,p)=>acteur(k,[x,1,z,vers(x,z,14,-24.5)],court(s,p));
scene("page1",[f(1,27.5,-27.2,1,{Visage:"Peur"}),f(3,30.5,-21.4,-1,{Visage:"Effroi"}),
 acteur(5,[39,1,-24.5,vers(39,-24.5,20,-24.5)],{Machoire:26,Waist:[-24,-6],Neck:[20,0,8],LeftShoulder:[84,0,-40],LeftElbow:[40],RightShoulder:[120,0,24],RightElbow:[30],LeftHip:[40],LeftKnee:[-50],RightHip:[-24],RightKnee:[-20]})],
 {fichiers:["lieu_reception.json"],oeil:[21.4,3.6,-24.5],vise:[40,6.6,-24.5],focale:24,lustres:1.05,ambiante:.03,lampes:[[[22,6.5,-28],260,[1,.7,.45],.8],[[45,11,-24.5],1500,[1,.16,.07],.9],[[35,9,-19],380,[1,.5,.25],.8]]})}
// 2. La Créature au bout du grand bassin, un survivant sur la margelle.
scene("page2",[acteur(7,[38.6,-1,-9,vers(38.6,-9,31,12)],{Machoire:20,Waist:[-14],Neck:[10,0,14],LeftShoulder:[10,0,-16],RightShoulder:[10,0,16]}),acteur(2,[31,1,7.5,vers(31,7.5,38,-9)],{Waist:[-6],Neck:[4],LeftShoulder:[20,0,-22],RightShoulder:[24,0,20],LeftElbow:[40],RightElbow:[40]})],
 {fichiers:["lieu_bassins.json"],oeil:[34.5,5.2,14],vise:[34.6,5.2,-30],focale:28,lustres:1.2,ambiante:.05,lampes:[[[33,12,-32],1600,[.6,1,.95],1],[[35,8,-3],300,[.8,1,.95],1],[[41,9,-18],900,[.5,1,.9],1],[[26,8,12],200,[1,.8,.6],.8]]});
// 3. Le Bouffon remonte l'allée, un survivant retient son souffle derrière un banc.
scene("page3",[acteur(6,[.4,1,-88,vers(.4,-88,-2,-70)],{Waist:[-10],Neck:[6,0,-22],LeftShoulder:[20,0,-50],LeftElbow:[50],RightShoulder:[20,0,40],RightElbow:[40]}),acteur(1,[-5,1,-78.4,vers(-5,-78.4,-3.6,-70)],{Visage:"Peur",Waist:[-26],Neck:[14,-24],LeftHip:[100],LeftKnee:[-125],RightHip:[70],RightKnee:[-130],LeftShoulder:[60,0,20],RightShoulder:[60,0,-20],LeftElbow:[100],RightElbow:[100]})],
 {fichiers:["lieu_nef.json"],oeil:[-2.4,3.9,-69.6],vise:[-1.9,4.6,-90],focale:26,lustres:1.6,ambiante:.05,lampes:[[[-3,6,-71],120,[.6,.72,1],.8],[[0,10,-98],1500,[1,.5,.22],1]]});
// 4. Les trois chasseurs.
{const p={Machoire:24,Waist:[-10],LeftShoulder:[14,0,-14],RightShoulder:[14,0,14]};
scene("page4",[acteur(5,[0,.9,-1,180],{...p,Neck:[12]}),acteur(6,[-3.7,.8,.8,vers(-3.6,1,-1,14)],{...p,Neck:[6,0,-14]}),acteur(7,[3.6,1,.8,vers(3.6,.8,1,14)],{...p,Neck:[6,0,10]})],
 {vide:true,oeil:[0,7.4,12],vise:[0,8,-1],focale:38,ambiante:.012,ciel:NOIR,lampes:[[[-5,10,8],620,[1,.62,.4],.8],[[8,13,-6],1900,[1,.16,.08],.8],[[-9,13,-6],1300,[.5,.64,1],.8],[[5,6,8],240,[.8,.86,1],.8]]})}
