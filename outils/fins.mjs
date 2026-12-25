// Met en scène les écrans de fin (victoire, défaite, capturé, éliminé) avec les vrais corps : écrit fin_*.json et scene_*.json, à rendre avec « bash fins.sh ». Lancer avec SCULPTURES=1.
import{acteur,assembler,E,fs,mene,bloc,LIASSE,COURONNE,main,A,CFV}from"./affiche.mjs";
const ec=(n,...l)=>fs.writeFileSync(`fin_${n}.json`,JSON.stringify(l.flat(3)));
const CH={cerf:5,bouffon:6,creature:7},LIEU={cerf:"manoir",bouffon:"chateau",creature:"backrooms"};
const scene=(n,o)=>fs.writeFileSync(`scene_${n}.json`,JSON.stringify({taille:[1280,720],ambiante:.06,lustres:.5,expo:.8,ciel:[[.03,.04,.1],[.01,.012,.03]],...o,fichiers:[...o.fichiers,`fin_${n}.json`]}));
// L'angle d'un corps en (x, z) qui regarde (X, Z).
const vers=(x,z,X,Z)=>Math.atan2(x-X,z-Z)*180/Math.PI;
// Un sac de toile : le ventre, l'épaule, le col noué, et ce qui dépasse.
const T=[.42,.31,.19],T2=[.35,.25,.15],SACO=[bloc([0,0,0],[2.5,2.3,2.4],T,"Fabric","Ball"),bloc([.15,-.45,.1],[2.8,1.7,2.6],T2,"Fabric","Ball"),bloc([0,.95,0],[1.5,1.1,1.4],T,"Fabric","Ball"),bloc([0,1.45,0],[.34,.8,.8],[.2,.13,.08],"Fabric","Cylinder",A(0,0,90)),bloc([0,1.85,0],[.6,1.3,1.3],T,"Fabric","Cylinder",A(6,0,96)),bloc([.2,2.2,.1],[.7,.16,.5],[.85,.6,.2],"Metal","Block",A(30,20,50)),bloc([-.3,2.25,0],[.4,.9,.4],[.85,.6,.2],"Metal","Block",A(12,0,-20))];
const sacA=(x,y,z,k,r=0,t=0)=>mene(SACO.map(q=>({...q,p:q.p.map(v=>v*k),s:q.s.map(v=>v*k)})),CFV(x,y,z).mul(A(t,r,t*.4)));
const pieces=(L)=>L.map((p,i)=>mene([bloc([0,0,0],[.12,.62,.62],[.9,.62,.18],"Metal","Cylinder")],CFV(p[0],p[1],p[2]).mul(A(i*40,i*70,p[3]??90+i%3*7))));
const liasses=(L)=>L.map((p,i)=>mene(LIASSE,CFV(p[0],p[1],p[2]).mul(A(p[3]??i*50,i*70,p[3]??i*35))));
// 1. Victoire : la bande devant la camionnette ouverte, les bras au ciel.
{const Z=-93,o=[.6,5,Z+19],R=(k,x,y,z,p)=>acteur(k,[x,y,z,vers(x,z,o[0]-2,o[2])],p);
 const a=R(1,-3.4,.2,Z+1.4,{Waist:[4,0,4],Neck:[8,0,-6],RightShoulder:[164,0,16],RightElbow:[10],LeftShoulder:[40,0,-30],LeftElbow:[90],LeftHip:[4,0,-8],RightHip:[4,0,8]}),
 b=R(2,-8.1,.2,Z,{Waist:[2,-8],Neck:[8,-6,8],LeftShoulder:[160,0,-22],RightShoulder:[156,0,20],LeftElbow:[16],RightElbow:[20]}),
 c=R(3,.2,.2,Z,{Waist:[0,8,-4],Neck:[8,6,-6],LeftShoulder:[162,0,-18],RightShoulder:[30,0,30],RightElbow:[100]}),
 d=R(4,-5.8,.2,Z-2.6,{Neck:[6],LeftShoulder:[165,0,-14],RightShoulder:[165,0,14]});const m=main(a,"RightHand");
 ec("victoire",a,b,c,d,mene(COURONNE,CFV(m.p.X,m.p.Y+.75,m.p.Z).mul(A(12,0,8))),sacA(-11.4,1.3,Z+2,1.1,20),sacA(3.4,1.2,Z+1.2,1,-30),sacA(-6.2,.95,Z+3.6,.8,50),
  liasses([[-8,9.4,Z+2],[-1.2,9.8,Z+1],[1.6,8.4,Z+1.5],[-11,8,Z],[-6.4,8.6,Z+3],[4,7,Z],[-9.8,6.2,Z+4]]),pieces([[-4.4,.3,Z+4.6],[-3,.3,Z+4.2],[-7.8,.3,Z+4.4],[0,.3,Z+3.6],[2.2,.3,Z+3.8],[-1.6,.3,Z+5],[-9.4,.3,Z+4]]));
 scene("victoire",{fichiers:["lieu_manoir.json"],oeil:o,vise:[.5,4.8,Z],focale:31,lustres:1.6,ambiante:.12,expo:.75,sol:-.35,lune:[[-34,40,-190],7],lampes:[[[-8,9,Z+10],900,[1,.68,.38],1.5],[[5,7,Z+7],300,[1,.45,.2],1.2],[[-5,11,Z-7],900,[.5,.66,1],1]]})}
// 2 à 4, défaite : le chasseur chez lui, le butin par terre, un par chasseur.
const P={
 cerf:{ou:[-2.6,1,-21.5],p:{Machoire:14,Waist:[-10,6],Neck:[4,-4,8],LeftShoulder:[14,0,-16],LeftElbow:[24],RightShoulder:[44,0,14],RightElbow:[60]},oeil:[1.2,3.4,-7.6],vise:[1.4,6.1,-21.5],l:1.5},
 bouffon:{ou:[-2.6,1,-1],p:{Waist:[-8,-6],Neck:[2,4,-16],LeftShoulder:[26,0,-46],LeftElbow:[40],RightShoulder:[24,0,20],RightElbow:[50]},oeil:[1.6,3.4,13.6],vise:[1.2,6.2,-6],l:1.3},
 creature:{ou:[28.8,.55,20.8],p:{Waist:[-66,-6],Neck:[62,0,8],LeftShoulder:[62,0,-8],LeftElbow:[8],LeftWrist:[14],RightShoulder:[84,0,6],RightElbow:[26],RightWrist:[-20],LeftHip:[72],LeftKnee:[-104],LeftAnkle:[32],RightHip:[38],RightKnee:[-92],RightAnkle:[54]},oeil:[20.4,3,13.7],vise:[28.6,4.3,23],l:.22}};
for(const[q,o]of Object.entries(P)){const[X,,Z]=o.ou,c=acteur(CH[q],[...o.ou,vers(X,Z,o.oeil[0],o.oeil[2])],o.p),u=[o.oeil[0]-X,o.oeil[2]-Z],n=Math.hypot(...u),f=[u[0]/n,u[1]/n],g=[f[1],-f[0]]; // f : vers la caméra ; g : vers la droite de l'image
 const s=(a,b,y)=>[X+f[0]*a+g[0]*b,y,Z+f[1]*a+g[1]*b],L=(a,b,y,w,k,r=.8)=>[s(a,b,y),w,k,r];
 ec("defaite_"+q,c,sacA(...s(4,2.6,1.9),.8,30,72),liasses([[5,1.4],[5.6,3.4],[3.2,.8]].map(([a,b])=>[...s(a,b,1.12),0])),pieces([[4.6,.6],[5.8,2.2],[3.6,4],[6.2,1],[5,4.4],[2.6,1.8],[6.6,3]].map(([a,b])=>[...s(a,b,1.08),90])));
 scene("defaite_"+q,{fichiers:[`lieu_${LIEU[q]}.json`],oeil:o.oeil,vise:o.vise,focale:24,lustres:o.l,ambiante:q==="creature"?.025:.07,expo:.9,lampes:[L(5.5,-3.4,3.4,300,[1,.5,.28]),L(-3.5,2.6,9,700,[1,.16,.08],.6),L(5,3.4,7.6,170,[.6,.7,1])]})}
// 5 à 7, capturé : le raton derrière les barreaux, le chasseur debout à côté, qui le regarde. Une cave de pierre à nous.
const cave=[];{const R=(k)=>((Math.sin(k*91.7)*43758.5)%1+1)%1;for(let i=0;i<9;i++)for(let k=-9;k<10;k++){const t=.24+R(i*31+k)*.12;cave.push(bloc([k*3.2+i%2*1.6,.75+i*1.5,-13-R(k*7+i)*.3],[3.1,1.4,.8],[t*1.05,t,t*1.02],"Slate"))}
 for(let i=0;i<9;i++)for(let k=-8;k<9;k++){const t=.2+R(i*17+k*3)*.08;cave.push(bloc([k*3.4+i%2*1.7,-.2,-12+i*3],[3.3,.4,2.9],[t,t,t*1.04],"Slate"))}
 cave.push(bloc([0,13.6,-4],[70,.6,30],[.12,.08,.06],"WoodPlanks"));for(let k=-3;k<4;k++)cave.push(bloc([k*7,12.8,-4],[1,1.2,30],[.16,.1,.07],"WoodPlanks"))}
const FER=[.34,.34,.37],bar=(x,z)=>bloc([x,4,z],[8,.26,.26],FER,"CorrodedMetal","Cylinder",A(0,0,90)),cage=(cx,cz)=>{const l=[];for(let e=0;e<=6;e++){const d=-3+e;l.push(bar(cx+d+(e===3?.62:0)-(e===2?.3:0),cz+2.6),bar(cx+d,cz-2.6));if(e&&e<6)l.push(bar(cx-3,cz+d*.87),bar(cx+3,cz+d*.87))}for(const y of[.15,8])l.push(bloc([cx,y,cz],[6.6,.3,5.8],FER,"CorrodedMetal"));for(const z of[2.6,-2.6])l.push(bloc([cx,.9,cz+z],[6.3,.35,.2],FER,"CorrodedMetal"),bloc([cx,6.9,cz+z],[6.3,.35,.2],FER,"CorrodedMetal"));l.push(bloc([cx+2.5,3.3,cz+2.9],[.62,.6,.3],[.45,.31,.1],"Metal"),bloc([cx+2.5,4,cz+2.85],[.4,.5,.12],FER,"Metal"));return l};
for(const q in CH){const o=[-1.4,4.6,12.2],r=acteur(1,[-5.45,.3,.7,vers(-5.45,.7,o[0]-1,o[2])],{Waist:[-6,0],Neck:[8,0,6],LeftShoulder:[80,0,14],RightShoulder:[80,0,-14],LeftElbow:[40],RightElbow:[40]}),
 x=1.5,z=-4.2,c=acteur(CH[q],[x,0,z,vers(x,z,-2.6,6)],{Machoire:16,Waist:[-16,-6],Neck:[6,0,q==="bouffon"?-16:8],LeftShoulder:[20,0,-18],LeftElbow:[30],RightShoulder:[24,0,14],RightElbow:[36]});
 ec("capture_"+q,cave,cage(-4.6,-.2),r,c);
 scene("capture_"+q,{fichiers:[],oeil:o,vise:[.1,5.1,-2],focale:27,ambiante:.06,fond:.15,expo:1.35,lampes:[[[-2.6,7.4,8.4],420,[1,.72,.46],.5],[[5.4,8.6,-9],900,[1,.2,.1],.7],[[2.6,4.6,3.4],150,[1,.4,.24],.6],[[-7,10.5,-5],420,[.5,.64,1],.8]]})}
// 8 à 10, éliminé : lui seul, au plus près, dans le noir.
for(const q in CH){const D={cerf:[2.1,-.7,7.4,38],bouffon:[1,-.1,3.7,40],creature:[.72,-.1,2.7,40]}[q],c=acteur(CH[q],[0,0,0,vers(0,0,D[0]*(q==="cerf"?1.3:1),D[2]+(q==="cerf"?0:3))],{Machoire:26,Waist:[-12],Neck:[q==="cerf"?12:6,0,q==="bouffon"?-14:6],LeftShoulder:[10,0,-12],RightShoulder:[10,0,12]}),y=c.filter(x=>x.n==="Eyes"),t=c.find(x=>/Head$|Tete$/.test(x.g||"")),[X,Y,Z]=(q==="cerf"||q==="creature")&&y[1]?y[0].p.map((v,i)=>(v+y[1].p[i])/2):t.p;
 ec("elimine_"+q,c);const k=D[2]/5;
 scene("elimine_"+q,{fichiers:[],oeil:[X+D[0],Y+D[1],Z+D[2]],vise:[X+D[0],Y+D[1]*.6,Z],focale:D[3],ambiante:.012,fond:.02,expo:1,lampes:[[[X-3*k,Y+1.4*k,Z+3*k],190*k*k,[1,.16,.08],.4*k],[[X+3.4*k,Y+2.6*k,Z-1.2*k],420*k*k,[.55,.66,1],.4*k],[[X+1.2*k,Y-2*k,Z+4*k],70*k*k,[1,.66,.46],.4*k]]})}
// La page Roblox : l'icône et les miniatures (« bash fins.sh … icone mini1 mini2 »), assemblées par publication.py.
const court=(s)=>({Waist:[-16,s*10],Neck:[14,-s*8],LeftHip:[s*55],RightHip:[-s*55],LeftKnee:[s>0?-60:-25],RightKnee:[s>0?-25:-60],LeftShoulder:[-s*50,0,10],RightShoulder:[s*50,0,-10],LeftElbow:[80],RightElbow:[80]});
{const a=acteur(1,[-1.1,0,1.4,178],{Waist:[-4,-8],Neck:[10,10,8],LeftShoulder:[150,0,-34],RightShoulder:[60,0,-24],LeftElbow:[30],RightElbow:[70]}),c=acteur(5,[1.3,.4,-2.2,186],{Machoire:26,Waist:[-20,0,-4],Neck:[14,4,6],LeftShoulder:[96,0,-52],LeftElbow:[70],RightShoulder:[128,0,26],RightElbow:[30]});
 const m=main(a,"LeftHand");ec("icone",a,c,mene(COURONNE,CFV(m.p.X,m.p.Y+.7,m.p.Z).mul(A(14,10,-10))));
 scene("icone",{fichiers:[],taille:[1024,1024],oeil:[.3,4.6,10.6],vise:[.55,6.7,-1],focale:42,ambiante:.06,fond:1,ciel:[[.07,.006,.008],[.006,.004,.008]],expo:1.1,lampes:[[[-5,7,7],520,[1,.72,.46],.6],[[6,10,-7],1300,[1,.16,.08],.8],[[-7,11,-6],900,[.5,.62,1],.8],[[1.4,5.2,3.4],110,[1,.4,.22],.5]]})}
{const g=[1.2,3.2,-3.4],f=(k,x,z,s,p)=>acteur(k,[x,1,z,vers(x,z,g[0],g[2]+4)],{...court(s),...p});
 const c=acteur(5,[.8,1,-23,vers(.8,-23,1.2,0)],{Machoire:24,Waist:[-18,-6],Neck:[14,0,6],LeftShoulder:[70,0,-46],LeftElbow:[50],RightShoulder:[146,0,14],RightElbow:[30],LeftHip:[34],LeftKnee:[-46],RightHip:[-22],RightKnee:[-18]}),a=f(1,-2.6,-12.6,1,{RightShoulder:[150,0,14],RightElbow:[20]}),b=f(3,4.2,-13,-1,{LeftShoulder:[120,0,-20]}),d=f(2,-6.2,-16.6,-1,{});const m=main(a);
 ec("mini1",a,b,d,c,sacA(m.p.X-.5,m.p.Y+.9,m.p.Z-.9,.62,20,14),liasses([[-6,8.4,-14],[3.4,8.8,-13],[-4.6,7.4,-10.6],[6,7.4,-14],[2.6,2.6,-9.6]]),pieces([[-.8,1.6,-9],[2.2,2.4,-11],[2.8,1.2,-9],[-3.6,1.2,-9.6]]));
 scene("mini1",{fichiers:["lieu_manoir.json"],oeil:g,vise:[.6,5.4,-20],focale:23,lustres:1.6,ambiante:.09,expo:1.1,lampes:[[[-2,5,-6],420,[1,.7,.42],1],[[4,7,-8],260,[1,.6,.4],1],[[1,10.6,-28],1300,[1,.15,.07],.8]]})}
{const p={Machoire:22,Waist:[-10],LeftShoulder:[14,0,-14],RightShoulder:[14,0,14]},c=acteur(5,[0,0,-1.6,180],{...p,Neck:[14]}),b=acteur(6,[-4.2,.5,0,vers(-4.2,0,0,14)],{...p,Neck:[6,0,-14]}),q=acteur(7,[4,1.4,0,vers(4,0,0,14)],{...p,Neck:[6,0,8]});
 ec("mini2",b,c,q);scene("mini2",{fichiers:[],oeil:[0,8.2,10],vise:[0,8.9,-1],focale:32,ambiante:.015,fond:1,ciel:[[.05,.006,.008],[.004,.003,.006]],expo:1.1,lampes:[[[-6,11,7],600,[1,.2,.1],.8],[[7,12,-5],1400,[.55,.66,1],.8],[[0,5,8],260,[1,.68,.46],.8],[[-7,12,-5],700,[.55,.66,1],.8]]})}
