// node publication.mjs : pose les titres sur les rendus de page.mjs et écrit ../publication (icône, logo, miniatures). Playwright, en ligne pour la police. Le nom du jeu : NOM.
import{createRequire}from"module";import fs from"fs";const{chromium}=createRequire(import.meta.url)("playwright");
const b=await chromium.launch(),D="file://"+process.cwd()+"/ecrans/fin_",P="../publication/";
const NOM=["THE","HOST"]; // les deux lignes
const page=async(w,h,html,sortie,vide)=>{const p=await b.newPage({viewport:{width:w,height:h}}),f="ecrans/pub.html";fs.writeFileSync(f,`<meta charset=utf-8><link href="https://fonts.googleapis.com/css2?family=New+Rocker&display=block" rel=stylesheet><style>*{margin:0;box-sizing:border-box}body{width:${w}px;height:${h}px;overflow:hidden;background:${vide?"transparent":"#060507"};font-family:'New Rocker';color:#f1ebe0;position:relative}img,.a{position:absolute}.p{inset:0;width:100%;height:100%;object-fit:cover}.v{inset:0;background:radial-gradient(ellipse at 50% 42%,transparent 45%,#040305c8 100%)}.b{left:0;right:0;bottom:0;height:44%;background:linear-gradient(transparent,#040305f0)}h1{position:absolute;left:0;right:0;text-align:center;line-height:1.02;font-weight:400;text-transform:uppercase;text-shadow:0 0 30px #000}em{font-style:normal;color:#d8372b}h1,.t{filter:url(#use)}</style>${USE}${html}`);
 await p.goto("file://"+process.cwd()+"/"+f);await p.evaluate(()=>document.fonts.ready);await p.waitForTimeout(500);await p.screenshot({path:P+sortie,omitBackground:!!vide,...(/jpg$/.test(sortie)?{type:"jpeg",quality:92}:{})});await p.close()};
// Les lettres sont rongées et rayées, juste assez pour rester lisibles en petit.
const USE=`<svg width=0 height=0 style="position:absolute"><filter id=use x=-5% y=-10% width=110% height=130%><feTurbulence type=fractalNoise baseFrequency=.06 numOctaves=4 seed=7 result=n /><feDisplacementMap in=SourceGraphic in2=n scale=9 result=d /><feTurbulence type=fractalNoise baseFrequency=".16 .018" numOctaves=3 seed=4 /><feColorMatrix values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 -14 9.6" result=m /><feComposite in=d in2=m operator=in /></filter></svg>`;
const im=(n,s="")=>`<img class=p src="${D}${n}.png" style="${s}">`,VB="<div class='a v'></div><div class='a b'></div>",ROUGE=(y)=>`<div class=a style="inset:0;background:radial-gradient(circle at 50% ${y}%,#8a1512 0,#4a0a0b 34%,#120406 78%)"></div>`;
await page(1024,1024,ROUGE(38)+im("icone")+`<div class=a style="inset:0;background:radial-gradient(circle at 50% 45%,transparent 55%,#0004 80%,#000a 100%)"></div>`,"icone.png");
// Le titre : la première ligne claire, la seconde rouge, sous le crâne.
const titre=k=>`<div class=a style="left:0;right:0;text-align:center;line-height:.9;bottom:${44*k}px;filter:drop-shadow(0 ${5*k}px 0 #14060a) drop-shadow(0 0 ${18*k}px #000c)"><div class=t><div style="font-size:${100*k}px;letter-spacing:.22em;margin-right:-.22em">${NOM[0]}</div><div style="font-size:${250*k}px;color:#d8372b;margin-top:${2*k}px">${NOM[1]}</div></div></div>`;
await page(1200,1200,`<img src="${D}logo.png" style="left:150px;top:-80px;width:900px">`+titre(1.42),"logo.png",true);
await page(1920,1080,im("page1")+VB+titre(1.25),"miniature-1.jpg");
await page(1920,1080,im("page1"),"miniature-1-sans-titre.jpg");
for(const[l,a,c,d]of[["","EVERY 30 SECONDS,<br><em>IT SEES YOU</em>","ONE TOUCH <em>IS ENOUGH</em>","ONE OF YOU <em>BECOMES THIS</em>"],["-fr","TOUTES LES 30 SECONDES,<br><em>IL TE VOIT</em>","UN CONTACT <em>SUFFIT</em>","L'UN DE VOUS <em>DEVIENT ÇA</em>"]]){
 await page(1920,1080,im("page2")+VB+`<h1 style="bottom:56px;font-size:118px">${a}</h1>`,`miniature-2${l}.jpg`);
 await page(1920,1080,im("page3")+VB+`<h1 style="bottom:64px;font-size:138px">${c}</h1>`,`miniature-3${l}.jpg`);
 await page(1920,1080,ROUGE(40)+im("page4")+VB+`<h1 style="bottom:70px;font-size:122px">${d}</h1>`,`miniature-4${l}.jpg`)}
await b.close();
