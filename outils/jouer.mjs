// De vraies parties, sans Roblox : le vrai serveur, le vrai chasseur, les vrais lieux, et des ratons simulés qui explorent, volent, fuient et se cachent.
// Lancer avec jouer.sh : il faut de vrais fils d'exécution (fibres). PLAN=nef NIVEAU=5 PROFIL=novice GRAINES="1 2 3" RATONS_N=1 bash jouer.sh chateau
import fs from"fs";import zlib from"zlib";import{decompress}from"fzstd";import Fiber from"fibers";import*as M from"./monde.mjs";
zlib.zstdDecompressSync=zlib.zstdDecompressSync||(b=>Buffer.from(decompress(b)));
const lieu=process.argv[2]||"manoir",E=process.env,niveau=+(E.NIVEAU||1),profil=E.PROFIL||"normal",graine=+(E.GRAINE||1),combien=+(E.RATONS_N||1),diff=E.DIFF||"normal",bavard=!!E.JOURNAL;
const V=M.V,CF=M.CF,T=M.G.t.task;
////////////////////////////////////////////////// Le temps et les fils
let t=5;const file=[];const erreurs=new Map();const ARRET={};
const plan=(d,f)=>{const q={t:t+Math.max(d,0),f,n:plan.n=(plan.n||0)+1};let i=file.length;while(i&&(file[i-1].t>q.t||file[i-1].t===q.t&&file[i-1].n>q.n))i--;file.splice(i,0,q);return q};
const fil=(f,...a)=>{if(typeof f!=="function")return;const x=Fiber(()=>{try{f(...a)}catch(e){if(e!==ARRET){const m=String(e.message||e).slice(0,200);if(!erreurs.has(m))erreurs.set(m,(e.stack||"").split("\n").slice(1,6).join("\n"))}}});x.run();return x};
M.G.t.warn=(...a)=>{if(/interrompue/.test(a[0]))console.log("ERREUR",...a)};M.G.t.os.clock=()=>t;M.Inst.prototype.GetServerTimeNow=()=>1e6+t;M.R.tic=()=>{};
T.spawn=(f,...a)=>fil(f,...a);T.defer=(f,...a)=>{plan(0,()=>fil(f,...a))};T.delay=(d,f,...a)=>{plan(d,()=>fil(f,...a))};
T.wait=d=>{const x=Fiber.current,t0=t;if(!x)throw Error("attente hors d'un fil");plan(Math.max(d||0,1/60),()=>x.run());Fiber.yield();return t-t0};
M.Inst.prototype.AddItem=(o,d)=>{plan(d??10,()=>{if(o&&!o.mort)o.Destroy()})};
////////////////////////////////////////////////// Le hasard suit la graine
const rnd0=M.G.t.Random.new;let tirage=0;M.G.t.Random.new=n=>rnd0(n===undefined?graine*7919+ ++tirage*131:n);for(let i=0;i<graine*17;i++)M.G.t.math.random();
let g0=(graine*48271)%2147483647;const rand=()=>{g0=g0*16807%2147483647;return g0/2147483647};
////////////////////////////////////////////////// Le monde : pièces, rayons, boîtes
let liste=[],indexA=-9;const boite=p=>{const c=p.pr.CFrame,s=p.pr.Size;if(p._c!==c||p._s!==s){const r=c.r,x=(Math.abs(r[0])*s.X+Math.abs(r[1])*s.Y+Math.abs(r[2])*s.Z)/2,y=(Math.abs(r[3])*s.X+Math.abs(r[4])*s.Y+Math.abs(r[5])*s.Z)/2,z=(Math.abs(r[6])*s.X+Math.abs(r[7])*s.Y+Math.abs(r[8])*s.Z)/2;p._b=[c.p.X-x,c.p.Y-y,c.p.Z-z,c.p.X+x,c.p.Y+y,c.p.Z+z];p._c=c;p._s=s}return p._b};
const pieces=()=>{if(t-indexA>1.5){liste=[];const f=x=>{for(const e of x.ch){if(e.pr.Size&&e.pr.CFrame&&e.pr.CanCollide!==false)liste.push(e);f(e)}};f(M.workspace);indexA=t;seaux=new Map();for(const e of liste){const c=boite(e);if(c[3]-c[0]>60&&c[5]-c[2]>60){(seaux.get('grand')||seaux.set('grand',[]).get('grand')).push(e);continue}for(let i=c[0]-1.6>>3;i<=c[3]+1.6>>3;i++)for(let k=c[2]-1.6>>3;k<=c[5]+1.6>>3;k++){const q=i*1000+k,l=seaux.get(q);if(l)l.push(e);else seaux.set(q,[e])}}}return liste};let seaux=new Map(),passage=0;
const autour=(a,b)=>{pieces();const x0=a[0]>>3,x1=b[0]>>3,z0=a[2]>>3,z1=b[2]>>3,g=seaux.get('grand')||[];if(x0===x1&&z0===z1){const l=seaux.get(x0*1000+z0)||[];return g.length?l.concat(g):l}if((x1-x0+1)*(z1-z0+1)>40)return liste;passage++;const o=g.slice();for(let i=x0;i<=x1;i++)for(let k=z0;k<=z1;k++)for(const e of seaux.get(i*1000+k)||[])if(e._v!==passage){e._v=passage;o.push(e)}return o};
const sous=(p,l)=>{for(let q=p;q;q=q.par)if(l.includes(q))return true;return false};
let rayons=0;
const rayon=(o,d,par,R=0)=>{rayons++;const f=par?.FilterDescendantsInstances,ex=f?f.arr():[],a=[Math.min(o.X,o.X+d.X),Math.min(o.Y,o.Y+d.Y),Math.min(o.Z,o.Z+d.Z)],b=[Math.max(o.X,o.X+d.X),Math.max(o.Y,o.Y+d.Y),Math.max(o.Z,o.Z+d.Z)];let mieux=1.0001,qui;
 for(const p of autour(a,b)){if(p.pr.CanCollide===false||p.mort)continue;const c=boite(p);if(c[0]>b[0]+R||c[3]<a[0]-R||c[1]>b[1]+R||c[4]<a[1]-R||c[2]>b[2]+R||c[5]<a[2]-R)continue;
  const r=p.pr.CFrame.r,q=p.pr.CFrame.p,s=p.pr.Size,ox=o.X-q.X,oy=o.Y-q.Y,oz=o.Z-q.Z;let u=0,v=mieux,ok=true;
  for(let i=0;i<3&&ok;i++){const lo=r[i]*ox+r[i+3]*oy+r[i+6]*oz,ld=r[i]*d.X+r[i+3]*d.Y+r[i+6]*d.Z,h=(i===0?s.X:i===1?s.Y:s.Z)/2+R*.92;if(Math.abs(ld)<1e-9){if(Math.abs(lo)>h)ok=false}else{let k=(-h-lo)/ld,l=(h-lo)/ld;if(k>l)[k,l]=[l,k];u=Math.max(u,k);v=Math.min(v,l);if(u>v)ok=false}}
  if(ok&&u<mieux&&u>0&&!sous(p,ex)){mieux=u;qui=p}}
 if(!R&&d.Y<0&&o.Y>0){const k=-o.Y/d.Y,x=o.X+d.X*k,z=o.Z+d.Z*k;if(k<=1&&k<mieux&&!(x>-35&&x<45.5&&z>-53&&z<17||x>-10.5&&x<10.5&&z>-102&&z<=-53))return{Instance:Object.assign(M.workspace.lit("Terrain"),{herbe:Object.assign(M.workspace.lit("Terrain").pr,{Transparency:0,Anchored:true,Size:new V(2000,4,2000)})}),Position:new V(x,0,z),Normal:new V(0,1,0),Distance:d.Magnitude*k}} // l'herbe, sauf au-dessus de la cave
 return qui&&mieux<=1?{Instance:qui,Position:o.add(d.mul(mieux)),Normal:new V(0,1,0),Distance:d.Magnitude*mieux,Material:qui.pr.Material}:undefined};
M.Inst.prototype.Raycast=(o,d,par)=>rayon(o,d,par);M.Inst.prototype.Spherecast=(o,r,d,par)=>rayon(o,d,par,r);
M.Inst.prototype.GetPartBoundsInBox=function(cf,s){const o=[],a=[cf.p.X-s.X/2,cf.p.Y-s.Y/2,cf.p.Z-s.Z/2],b=[cf.p.X+s.X/2,cf.p.Y+s.Y/2,cf.p.Z+s.Z/2];for(const p of this.desc()){if(!p.pr.CFrame||!p.pr.Size||p.pr.CanQuery===false)continue;const c=boite(p);if(c[0]<b[0]&&c[3]>a[0]&&c[1]<b[1]&&c[4]>a[1]&&c[2]<b[2]&&c[5]>a[2])o.push(p)}return M.tab(o)};
////////////////////////////////////////////////// Le sol où marcher : des étages de cases d'un stud
const X0=-90,Z0=-144,W=181,D=246;let NAV={};
function tisser(rayon,haut=4.4){const col=Array.from({length:W*D},()=>[]);
 for(const p of pieces()){if(p.mort||/^(Porte|HumanoidRootPart|Head|UpperTorso|Projectile|Vase|Casserole|Canard|Reveil|Citrouille)$/.test(p.pr.Name)||p.par?.pr.Name==="Porte"||p.pr.Anchored===false&&p.par?.c==="Model"&&p.par.ch.some(x=>x.c==="Humanoid"))continue;const c=boite(p);if(c[3]<X0||c[0]>X0+W||c[5]<Z0||c[2]>Z0+D||c[1]>34)continue;
  const r=p.pr.CFrame.r,q=p.pr.CFrame.p,s=p.pr.Size;
  for(let x=Math.max(0,Math.ceil(c[0]-X0));x<=Math.min(W-1,c[3]-X0);x++)for(let z=Math.max(0,Math.ceil(c[2]-Z0));z<=Math.min(D-1,c[5]-Z0);z++){let u=-1e9,v=1e9,ok=true;const ox=x+X0-q.X,oz=z+Z0-q.Z,oy=-q.Y;for(let i=0;i<3&&ok;i++){const lo=r[i]*ox+r[i+3]*oy+r[i+6]*oz,ld=r[i+3],h=(i===0?s.X:i===1?s.Y:s.Z)/2;if(Math.abs(ld)<1e-6){if(Math.abs(lo)>h)ok=false}else{let k=(-h-lo)/ld,l=(h-lo)/ld;if(k>l)[k,l]=[l,k];u=Math.max(u,k);v=Math.min(v,l);if(u>v)ok=false}}if(ok)col[z*W+x].push([u,v])}}
 for(let x=0;x<W;x++)for(let z=0;z<D;z++){const a=x+X0,b=z+Z0;if(!(a>-35&&a<45.5&&b>-53&&b<17||a>-10.5&&a<10.5&&b>-102&&b<=-53))col[z*W+x].push([-30,0])}
 if(E.COL)for(const q of E.COL.split(' ')){const[a,b]=q.split(',').map(Number);console.log('colonne',q,JSON.stringify(col[(b-Z0)*W+a-X0].map(l=>l.map(v=>+v.toFixed(1)))))}
 const sol=[],de=Array.from({length:W*D},()=>[]);
 const dis=[];for(let a=-3;a<=3;a++)for(let b=-3;b<=3;b++)if(a*a+b*b<=rayon*rayon)dis.push([a,b]);
 for(let z=0;z<D;z++)for(let x=0;x<W;x++){const l=col[z*W+x];for(const[,y]of l){if(l.some(q=>q[0]<y+haut&&q[1]>y+.25))continue;let ok=true;for(const[a,b]of dis){const X=x+a,Z=z+b;if(X<0||Z<0||X>=W||Z>=D){ok=false;break}for(const q of col[Z*W+X])if(q[0]<y+haut&&q[1]>y+1.9){ok=false;break}if(!ok)break}if(ok&&!de[z*W+x].some(k=>Math.abs(sol[k].y-y)<.3)){de[z*W+x].push(sol.length);sol.push({x,z,y,v:[]})}}}
 for(const s of sol)for(let a=-1;a<=1;a++)for(let b=-1;b<=1;b++){if(!a&&!b)continue;const X=s.x+a,Z=s.z+b;if(X<0||Z<0||X>=W||Z>=D)continue;for(const k of de[Z*W+X])if(Math.abs(sol[k].y-s.y)<=2.3)s.v.push(k,a&&b?1.414:1)}
 return{sol,de}}
const pres=(n,p,max=4)=>{let m=-1,d=1e9;const x=Math.round(p.X-X0),z=Math.round(p.Z-Z0);for(let r=0;r<=max&&m<0;r++)for(let a=-r;a<=r;a++)for(let b=-r;b<=r;b++){if(Math.max(Math.abs(a),Math.abs(b))!==r)continue;const X=x+a,Z=z+b;if(X<0||Z<0||X>=W||Z>=D)continue;for(const k of n.de[Z*W+X]){const e=Math.abs(n.sol[k].y+3-p.Y);if(e<6&&e+r<d){d=e+r;m=k}}}return m};
function trouver(n,a,b,evite){const i=pres(n,a),j=pres(n,b,5);if(i<0||j<0)return null;const g=new Map([[i,0]]),de=new Map(),vu=new Set(),tas=[[0,i]],B=n.sol[j];
 const met=(f,k)=>{let q=tas.length;tas.push([f,k]);while(q){const h=(q-1)>>1;if(tas[h][0]<=tas[q][0])break;[tas[h],tas[q]]=[tas[q],tas[h]];q=h}},ote=()=>{const r=tas[0],l=tas.pop();if(tas.length){tas[0]=l;let q=0;for(;;){let m=q;for(const c of[2*q+1,2*q+2])if(c<tas.length&&tas[c][0]<tas[m][0])m=c;if(m===q)break;[tas[m],tas[q]]=[tas[q],tas[m]];q=m}}return r};
 while(tas.length){const[,k]=ote();if(vu.has(k))continue;vu.add(k);if(k===j){const c=[];for(let q=j;q!==undefined;q=de.get(q))c.push(n.sol[q]);c.reverse();return{pts:c.map(s=>new V(s.x+X0,s.y+3,s.z+Z0)),long:g.get(j)}}
  const s=n.sol[k];for(let q=0;q<s.v.length;q+=2){const l=s.v[q],o=n.sol[l];if(vu.has(l))continue;let c=s.v[q+1];if(evite){const e=Math.hypot(o.x+X0-evite.X,o.z+Z0-evite.Z);if(e<22&&Math.abs(o.y+3-evite.Y)<9)c+=(22-e)*.8}const G=g.get(k)+c;if(G<(g.get(l)??1e9)){g.set(l,G);de.set(l,k);met(G+Math.hypot(o.x-B.x,o.z-B.z)+Math.abs(o.y-B.y),l)}}}
 return null}
// Le chemin du chasseur, calculé comme le ferait Roblox : des points tous les quatre studs environ.
M.Inst.prototype.CreatePath=function(){const c=new M.Inst("Path");c.pr.Status=M.G.t.Enum.PathStatus.NoPath;c.pts=[];c.pr.ComputeAsync=(...l)=>{const[a,b]=l.filter(x=>x instanceof V),r=trouver(NAV.bot,a,b);c.pr.Status=r?M.G.t.Enum.PathStatus.Success:M.G.t.Enum.PathStatus.NoPath;c.pts=[];if(r){const P=r.pts,droit=(a,b)=>{const n=Math.ceil(b.sub(a).Magnitude*2);let y=a.Y;for(let k=1;k<=n;k++){const q=a.Lerp(b,k/n);y=pose(NAV.bot,q.X,q.Z,y);if(y===null)return false}return Math.abs(y-b.Y)<1.5};let i=0;c.pts.push(P[0]);while(i<P.length-1){let j=Math.min(i+4,P.length-1);while(j>i+1&&!droit(P[i],P[j]))j--;i=j;c.pts.push(P[i])}c.pts=c.pts.map(p=>p.sub(new V(0,3,0)))}};c.GetWaypoints=()=>M.tab(c.pts.map(p=>new M.T([["Position",p],["Action",M.G.t.Enum.PathWaypointAction.Walk]])));return c};
M.Inst.prototype.MoveTo=function(p){this.pr.Vers=p;this.pr.VersA=t};M.Inst.prototype.SetNetworkOwner=()=>{};
const gp=M.Inst.prototype.GetPivot,pt=M.Inst.prototype.PivotTo,hrp=x=>x.c==="Model"&&x.ch.find(y=>y.pr.Name==="HumanoidRootPart");
M.Inst.prototype.GetPivot=function(){const h=hrp(this);return h?h.pr.CFrame:gp.call(this)};M.Inst.prototype.PivotTo=function(cf){const h=hrp(this);if(h)h.pr.CFrame=cf;else pt.call(this,cf)};
const lit0=M.Inst.prototype.lit;M.Inst.prototype.lit=function(k,l){if(k==="Value"&&this.c==="IntValue"&&this.pr.Value===undefined)return 0;if(k==="Anchored"&&this.pr.Anchored===undefined)return false;if(k==="AssemblyLinearVelocity"&&!this.pr[k])return new V(0,0,0);return lit0.call(this,k,l)};
////////////////////////////////////////////////// Un corps qui marche : tout droit vers son point, en glissant le long des murs
const pose=(n,x,z,y)=>{const X=Math.round(x-X0),Z=Math.round(z-Z0);if(X<0||Z<0||X>=W||Z>=D)return null;let m=null,e=1e9;for(const k of n.de[Z*W+X]){const d=Math.abs(n.sol[k].y+3-y);if(d<e&&d<2.4){e=d;m=n.sol[k].y+3}}return m};
let voisin=[],voisinA=-9,voisinP=new V;
function pas(h,vers,v,dt){const p=h.pr.CFrame.p,dx=vers.X-p.X,dz=vers.Z-p.Z,d=Math.hypot(dx,dz),k=Math.min(v*dt,d);if(d<.05||v<=0){h.pr.AssemblyLinearVelocity=new V;return}
 if(t-voisinA>.4||voisinP.sub(p).Magnitude>5){voisinA=t;voisinP=p;const moi=h.par;voisin=pieces().filter(q=>{const c=boite(q);return c[0]<p.X+9&&c[3]>p.X-9&&c[2]<p.Z+9&&c[5]>p.Z-9&&q.par!==moi&&!/^(Porte|Projectile|Vase|Casserole|Canard|Reveil|Citrouille)$/.test(q.pr.Name)&&q.par?.pr.Name!=="Porte"&&Math.abs(q.pr.CFrame.r[4])>.9})}
 let x=p.X+dx/d*k,z=p.Z+dz/d*k;const R=1;
 for(let n=0;n<4;n++){let touche=false;for(const q of voisin){if(q.mort||q.pr.CanCollide===false)continue;const c=boite(q);if(c[4]<p.Y-1.05||c[1]>p.Y+2.4||c[0]>x+R||c[3]<x-R||c[2]>z+R||c[5]<z-R)continue;const r=q.pr.CFrame.r,o=q.pr.CFrame.p,s=q.pr.Size,ux=x-o.X,uz=z-o.Z,a=r[0]*ux+r[6]*uz,b=r[2]*ux+r[8]*uz,A=s.X/2,B=s.Z/2;let na=Math.max(-A,Math.min(A,a)),nb=Math.max(-B,Math.min(B,b)),ea=a-na,eb=b-nb,e=Math.hypot(ea,eb);if(e>=R)continue;touche=true;let pa,pb;if(e>1e-6){pa=na+ea/e*R;pb=nb+eb/e*R}else if(A-Math.abs(a)<B-Math.abs(b)){pa=Math.sign(a||1)*(A+R);pb=b}else{pa=a;pb=Math.sign(b||1)*(B+R)}x=o.X+r[0]*pa+r[2]*pb;z=o.Z+r[6]*pa+r[8]*pb}if(!touche)break}
 const l=Math.hypot(x-p.X,z-p.Z);if(l>v*dt*1.05&&l>0){x=p.X+(x-p.X)/l*v*dt;z=p.Z+(z-p.Z)/l*v*dt}
 const y=pose(NAV.sol,x,z,p.Y)??p.Y;h.pr.AssemblyLinearVelocity=new V((x-p.X)/dt,0,(z-p.Z)/dt);h.pr.CFrame=new CF(new V(x,y,z),h.pr.CFrame.r)}
const lacet=r=>Math.atan2(-r[2],-r[8]),tourne=(p,a)=>new CF(p,[Math.cos(a),0,-Math.sin(a)*-1,0,1,0,-Math.sin(a),0,Math.cos(a)]);
////////////////////////////////////////////////// Le serveur
M.modeles();let s=fs.readFileSync(M.D+"Maison.server.luau","utf8");s=s.slice(0,s.lastIndexOf("while true do"));
s=s.replace("local function changerTenue(joueur, voulue)\n","local function changerTenue(joueur, voulue)\n\tif true then return end\n");
s=s.replace("local rng, maison = preparerMaison()","");
s+=`
;(function()
	pont.manche = function() return manche end
	pont.etat = function(j) return etat[j] end
	pont.allure = function(j, a) changerAllure(j, a) end
	pont.placard = function(j, p) surArmoire(j, p) end
	pont.centre = function(i) return CONFIG.large(centre(i)) end
	pont.sortir = function(j) sortirArmoire(j) end
	pont.relever = function(j) if etat[j].tempsMort then DEHORS.trancher(j, true) end end
	pont.debattre = function(j) Partie.debattre(j) end
	pont.plonger = function(j) Partie.plonger(j) end
	pont.naitre = function(nom, uid)
		local j = creer("Player")
		j.Name, j.DisplayName, j.UserId, j.PartyId = nom, nom, uid, ""
		local c = creer("Model") c.Name = nom
		local h = creer("Part") h.Name, h.Size, h.CFrame = "HumanoidRootPart", V(2, 2, 1), CFrame.new(0, 4, 156)
		h.AssemblyLinearVelocity = Vector3.zero h.Anchored = false h.CanCollide = false h.Parent = c
		local t = creer("Part") t.Name, t.CFrame, t.CanCollide = "Head", h.CFrame, false t.Parent = c
		local hu = creer("Humanoid") hu.Name = "Humanoid" hu.Parent = c
		local dg = creer("Folder") dg.Name = "Deguisement" dg.Parent = c
		local co = creer("Model") co.Name = "Corps" co.Parent = dg
		local de = creer("Model") de.Name = "Details" de.Parent = co
		for _ = 1, 2 do local y = creer("Part") y.Name, y.Material, y.CanCollide = "Eyes", Enum.Material.Neon, false y.Parent = de end
		local ts = creer("Part") ts.Name, ts.CFrame, ts.Size, ts.CanCollide = "UpperTorso", h.CFrame, V(2, 2, 1), false ts.Parent = co
		c.Parent = workspace j.Character = c
		return j
	end
	pont.prendre = function(j, q) local e = q.objet and q.objet:FindFirstChildOfClass("ProximityPrompt") if e and actions[e] then actions[e](j) end end
	if SURPRISE then -- SURPRISE=telephone : celle-là, trente secondes après le départ
		local vraie, faite = Partie.surprise, nil
		Partie.surprise = function(m, t)
			local ici = faite ~= m and m.debut and t > m.reveil + 15
			faite = ici and m or faite
			vraie(m, t, ici and SURPRISE or nil)
		end
	end
	pont.presser = function(j, e) if actions[e] then actions[e](j) end end
	pont.arriver = function(j) tirer(Players.PlayerAdded, j) end
	pont.jouer = function(l, lieu, plan, niv, diff)
		CONFIG.ChanceContrat = 0
		CONFIG.niveauBot = function() return niv end
		Partie.partDuBot = function() return 2 end -- à plusieurs aussi, c'est l'ordinateur qui chasse : personne n'est là pour jouer le chasseur
		for _, j in l do etat[j].lieu = lieu etat[j].difficulte = diff j:SetAttribute("Lieu", lieu) j:SetAttribute("Difficulte", diff) end
		local rng, maison = preparerMaison()
		Partie.plans.voulu = plan
		local ok ok, rng, maison = DEHORS.regler(l, maison, rng)
		pont.pret(maison)
		DEHORS.tenter(l, rng, maison)
		pont.finir()
	end
end)()
`;
const J0={},J=new Proxy(J0,{get:(o,k)=>{const f=o[k];return typeof f!=='function'?f:(...a)=>{const r=f(...a);return Array.isArray(r)?r[0]:r&&r.a?r.a[0]:r}}});let maison=null,fini=false;M.G.t.pont=J0;M.G.t.SURPRISE=E.SURPRISE;M.G.t.creer=c=>new M.Inst(c);M.G.t.tirer=(e,...a)=>{for(const f of e.l||[])fil(f,...a)};
J0.pret=m=>{maison=m;indexA=-9;NAV={raton:tisser(1.05),bot:tisser(2,5.5),sol:tisser(0,3)};if(E.QUOI){const[a,b,c]=E.QUOI.split(",").map(Number);for(const q of M.workspace.GetPartBoundsInBox(new CF(new V(a,b,c)),new V(3,4,2)).arr())if(q.pr.CanCollide!==false)console.log(q.par?.pr.Name,q.pr.Name,boite(q).map(x=>+x.toFixed(1)).join(" "))}if(E.CARTE)carte()};J0.finir=()=>{fini=true};
// Le journal : tout ce que le serveur dit aux écrans.
const debut={};const note=(q,x)=>{if(bavard)console.log(`${(t-(debut.t||t)).toFixed(1).padStart(6)}  ${q} : ${x}`)};
const compte={captures:0,livraisons:[],prises:[],caches:0,fuites:0,plonges:0,klaxons:0};
M.Inst.prototype.FireClient=function(j,nom,...a){if(nom==="leurre"&&bavard)note("bruit","leurre");if(nom==="alerte"){note(j.pr?.Name||"bot",a[0]);if(/chauffeur/.test(a[0]))compte.klaxons++}if(nom==="attrape"){compte.captures++;(compte.captureA??=[]).push(t);(compte.causes??=[]).push(a[2]||"?")}};
M.Inst.prototype.FireAllClients=function(){};
////////////////////////////////////////////////// Les ratons
const PROFILS={ // course : part du temps où il court pour fouiller ; fuite : à quelle distance il s'inquiète ; plonge : chance d'esquiver en plongeant ; choix : secondes pour se relever
 novice:{pouce:4.5,course:.6,fuite:24,cache:.35,calme:4,reflexe:.7,plonge:.1,choix:11}, // il court partout et réagit tard
 normal:{pouce:6,course:.1,fuite:36,cache:.55,calme:6,reflexe:.4,plonge:.45,choix:8.5},
 prudent:{pouce:6,course:0,fuite:48,cache:.75,calme:8,reflexe:.25,plonge:.7,choix:8},
 campeur:{pouce:6,course:0,fuite:36,cache:.6,calme:6,reflexe:.4,plonge:.4,choix:8,campe:true}}; // il attend la fin dans le jardin
class Raton{constructor(j,i){this.j=j;this.i=i;this.p=PROFILS[profil];this.vus=new Map();this.visites=new Set();this.chemin=null;this.but=null;this.tient=0;this.humeur="chercher";this.reagit=0;this.attend=0;this.court=false}
 get h(){return this.j.pr.Character.FindFirstChild("HumanoidRootPart")}
 voit(p,max){const a=this.h.pr.CFrame.p.add(new V(0,1.2,0)),d=p.sub(a);if(d.Magnitude>max)return false;const r=M.workspace.Raycast(a,d.mul(Math.max(0,1-1.6/Math.max(d.Magnitude,1.7))),{FilterDescendantsInstances:M.tab([this.j.pr.Character]),RespectCanCollide:true});return !r}
 aller(p,evite){if(this.but&&this.but.sub(p).Magnitude<1&&this.chemin)return true;const r=trouver(NAV.raton,this.h.pr.CFrame.p,p,evite);this.but=p;this.chemin=r?r.pts:null;this.rang=1;return!!r}
 allure(a){if(this.j.GetAttribute("Allure")!==a)J.allure(this.j,a)}
 tic(m){const st=m.get("intrus").get(this.j),h=this.h,p=h.pr.CFrame.p;
  if(st!=="actif"){this.chemin=null;this.but=null;this.tient=0;if(st!==this.st){note(this.j.pr.Name,"-> "+st);this.prisA=t}this.st=st;if(st==="choix")J.relever(this.j);this.humeur="chercher";return}
  this.st=st;const e=J.etat(this.j);if(e.get("captif")){compte.tenus=(compte.tenus||0)+(this.tenu?0:1);this.tenu=true;this.appui=this.appui||t+.35;while(this.appui<=t){J.debattre(this.j);this.appui+=1/this.p.pouce}return}if(this.tenu){this.tenu=false;this.appui=0}const bot=m.get("proprio"),hb=bot.get("Character").FindFirstChild("HumanoidRootPart"),pb=hb.pr.CFrame.p,attend=t<m.get("reveil"),d=pb.sub(p).Magnitude,cache=e.get("cache");
  const reste=m.get("fin")-t;
  this.n=(this.n||0)+1;const oeil=this.n%2===0;
  // un flacon à portée : il le boit ; le téléphone sonne : il décroche s'il passe à côté
  if(this.n%4===0&&!this.menace)for(const q of maison.get("dossier").ch)if((q.pr.Name==="Flacon"||q.pr.Name==="Telephone")&&q.pr.CFrame.p.sub(p).Magnitude<9){const e_=q.FindFirstChildOfClass("ProximityPrompt");if(e_){J.presser(this.j,e_);(compte.bus??=[]).push(q.pr.Name)}}
  // ce qu'il voit : le butin à portée de lampe, le chasseur
  if(oeil){for(const b of m.get("butins").arr()){const q=b.get("p");if(b.get("objet")&&!b.get("faux")&&!this.vus.has(b)&&q.sub(p).Magnitude<42&&this.voit(q.add(new V(0,1.5,0)),42))this.vus.set(b,q)}
   this.menace=!attend&&(d<this.p.fuite&&this.voit(pb,60)||d<15&&Math.abs(pb.Y-p.Y)<8)}
  for(const[b,q]of[...this.vus])if(!b.get('objet')||b.get('p')!==q)this.vus.delete(b);
  if(cache){ // il écoute derrière la porte
   if(d>30&&t>this.sortA){J.sortir(this.j);this.humeur="chercher";note(this.j.pr.Name,"sort de sa cachette")}return}
  // le plongeon, au dernier moment
  if(!attend&&d<8.5&&t>(this.plongeA||0)&&e.get("endurance")>=25){this.plongeA=t+2.3;if(rand()<this.p.plonge){J.plonger(this.j);compte.plonges++;this.vol=t+.34;note(this.j.pr.Name,"plonge")}}
  if(this.menace&&this.humeur!=="fuir"){this.reagit=this.reagit||t+this.p.reflexe;if(t>this.reagit){this.humeur="fuir";this.fuitA=t;this.chemin=null;this.but=null;compte.fuites++;this.essai=0;note(this.j.pr.Name,"fuit ! "+d.toFixed(0)+" studs")}}else if(!this.menace)this.reagit=0;
  if(this.humeur==="fuir"){this.allure("sprint");if(this.menace||t<this.fuitA+this.p.calme){
    if(!this.chemin||this.rang>=this.chemin.length||t>this.essai+2.5&&this.menace){this.essai=t;
     // une cachette hors de sa vue, sinon le plus loin possible
     let mieux=null,note_=-1e9;const vue=this.voit(pb,60);
     if(!vue&&t>(e.get("prochaineCache")||0)&&rand()<this.p.cache)for(const a of maison.get("armoires").arr()){const q=a.pr.CFrame.p;if(a.GetAttribute("Occupee")||t<(a.GetAttribute("Usee")||0))continue;const l=q.sub(p).Magnitude;if(l<30&&l<pb.sub(q).Magnitude&&Math.abs(q.Y-p.Y)<7&&(30-l)>note_){note_=30-l;mieux=a}}
     if(mieux){this.vise=mieux;this.aller(mieux.pr.CFrame.p,pb)}else{this.vise=null;for(let k=0;k<14;k++){const s=NAV.raton.sol[Math.floor(rand()*NAV.raton.sol.length)],q=new V(s.x+X0,s.y+3,s.z+Z0);if(Math.abs(q.X)>63||q.Z<-112||q.Z>54)continue;const l=q.sub(p).Magnitude;if(l<18||l>75||Math.abs(q.Y-p.Y)>16)continue;const x=pb.sub(q).Magnitude-l*.7-(q.sub(p).Unit.Dot(pb.sub(p).Unit)>.3?60:0);if(x>note_){note_=x;this.fuiteVers=q;mieux=q}}if(mieux)this.aller(mieux,pb)}}
    if(this.vise&&this.vise.pr.CFrame.p.sub(p).Magnitude<6.5&&!(this.voit(pb,60)&&d<40)){J.placard(this.j,this.vise);if(e.get("cache"))compte.caches++;this.sortA=t+6+rand()*5;this.vise=null;note(this.j.pr.Name,"se cache");return}
    return}
   this.humeur="chercher";this.chemin=null;this.but=null}
  // le campeur : au fond du jardin, et il n'en bouge que si le chasseur arrive
  if(this.p.campe){const z=new V(8,1,-125);this.allure("marche");if(p.sub(z).Magnitude>4&&(!this.chemin||this.rang>=this.chemin.length)){this.but=null;this.aller(z,attend?null:pb)}return}
  // il court pour fouiller, ou il marche
  if(!(t<this.humeurA)){this.humeurA=t+3;this.court=rand()<this.p.course}
  this.allure(this.court&&e.get("endurance")>30&&!(d<30&&!attend)?"sprint":p.Z<-112&&e.get("endurance")>60?"sprint":"marche");
  // une pièce d'or en vue : la plus proche, les grosses attirent ; arrivé devant, il maintient E (une demi-seconde, le geste compris)
  if(this.cible&&!this.vus.has(this.cible)){if(!this.cible.get("objet"))compte.prises.push(t);this.cible=null;this.but=null}
  if(!this.cible){let mieux=null,l=-1;for(const[b,q]of this.vus){if(this.rate?.has(b))continue;const x=Math.sqrt(b.get("v"))/(6+q.sub(p).Magnitude+(Math.abs(q.Y-p.Y)>7?35:0));if(x>l){l=x;mieux=b}}if(mieux){this.cible=mieux;this.but=null;this.cibleA=t}}
  if(this.cible){const q=this.cible.get("p");if(this.vus.has(this.cible)&&q.sub(p).Magnitude<5){this.prend??=t+.55;if(t>this.prend){this.prend=null;J.prendre(this.j,this.cible)}return}this.prend=null;if(t>this.cibleA+12){(this.rate??=new Set()).add(this.cible);this.cible=null;return}if(!this.chemin||this.rang>=this.chemin.length)if(!this.aller(q)){(this.rate??=new Set()).add(this.cible);this.cible=null}return}
  // explorer : la pièce la plus proche pas encore visitée
  if(!this.chemin||this.rang>=this.chemin.length||!this.piece){if(this.piece)this.visites.add(this.piece);if(this.visites.size>=lieuxVisite.length)this.visites.clear();let mieux=null,l=1e9;for(const q of lieuxVisite){if(this.visites.has(q))continue;const x=q.sub(p).Magnitude*(.7+rand()*.6)+(Math.abs(q.Y-p.Y)>7?30:0);if(x<l){l=x;mieux=q}}this.piece=mieux;this.but=null;if(mieux&&!this.aller(mieux)){this.visites.add(mieux);if(E.OU)console.log("OU",[p.X,p.Y,p.Z].map(v=>v.toFixed(0)).join(","),"->",mieux.X.toFixed(0),mieux.Y.toFixed(0),mieux.Z.toFixed(0),"t",(t-debut.t).toFixed(0));compte.injoignable=(compte.injoignable||new Set()).add(mieux.X+","+mieux.Y+","+mieux.Z)}}}
 bouge(dt){const h=this.h,c=this.j.pr.Character,hu=c.FindFirstChildOfClass("Humanoid");if(h.pr.Anchored===true){h.pr.AssemblyLinearVelocity=new V;return}if(!this.chemin||this.rang>=this.chemin.length){h.pr.AssemblyLinearVelocity=new V;return}
  let v=t<this.vol?42:hu.pr.WalkSpeed??0,reste=v*dt;const d0=h.pr.CFrame.p;while(reste>1e-3&&this.rang<this.chemin.length){const q=this.chemin[this.rang],p=h.pr.CFrame.p,dx=q.X-p.X,dz=q.Z-p.Z,l=Math.hypot(dx,dz);if(l<=reste){h.pr.CFrame=new CF(q);reste-=l;this.rang++}else{const k=reste/l;h.pr.CFrame=new CF(new V(p.X+dx*k,p.Y+(q.Y-p.Y)*k,p.Z+dz*k));reste=0}}
  const w=h.pr.CFrame.p.sub(d0);h.pr.AssemblyLinearVelocity=new V(w.X/dt,0,w.Z/dt)}}
let lieuxVisite=[];
const carte=()=>{if(E.CARTE==="2"){const n=NAV.raton,v=new Set(),f=[pres(n,new V(0,3.4,83))];v.add(f[0]);while(f.length){const k=f.pop();for(let q=0;q<n.sol[k].v.length;q+=2)if(!v.has(n.sol[k].v[q])){v.add(n.sol[k].v[q]);f.push(n.sol[k].v[q])}}console.log("atteints",v.size,"sur",n.sol.length);let o="";for(let z=+(E.Z0||130);z<+(E.Z1||200);z++){for(let x=40;x<94;x++){const l=n.de[z*W+x];o+=!l.length?"#":l.some(k=>v.has(k))?"·":String.fromCharCode(97+Math.max(0,Math.min(25,Math.round(n.sol[l[0]].y+3))))}o+=" "+(z+Z0)+"\n"}console.log(o);return}for(const y of[0,14,-12]){let o="étage "+y+"\n";for(let z=0;z<D;z+=3){for(let x=0;x<W;x+=2)o+=NAV.raton.de[z*W+x].some(k=>Math.abs(NAV.raton.sol[k].y-y)<3)?"·":"#";o+="\n"}console.log(o)}};
////////////////////////////////////////////////// La partie
const ap=new M.Inst("SpawnLocation");ap.ecrit("Parent",M.workspace);
let joueurs=[],R=[];
fil(()=>{M.charger("Maison",s,M.scr);for(let i=0;i<combien;i++){const j=J.naitre(["Ana","Bob","Cléo","Dan"][i],i+1);j.ecrit("Parent",M.game.GetService("Players"));joueurs.push(j)}M.hooks.joueurs=joueurs;for(const j of joueurs)J.arriver(j);T.wait(1);
 for(const j of joueurs)j.SetAttribute("Classe",(E.CLASSE||"Brain"));J.jouer(M.tab(joueurs),lieu,E.PLAN,niveau,diff)});
// MURS=1 : contre quoi est posé le tableau électrique du chasseur (« dans le vide » : la cloison n'existe pas dans cette architecture).
const murs=()=>{indexA=-9;const b=maison.get("dossier").desc().find(x=>x.pr.Name==="TableauElectrique"),c=b?.pr.CFrame,dos=[];if(c)for(const s of[-1,1]){const r=M.workspace.Raycast(c.p,new V(c.r[0]*s,c.r[3]*s,c.r[6]*s),{FilterDescendantsInstances:M.tab([b]),RespectCanCollide:true});if(r)dos.push(`${s<0?"dos":"face"} ${r.Instance.pr.Name} h${r.Instance.pr.Size.Y.toFixed(0)}`)}console.log("MURS",lieu,E.PLAN,graine,c?c.p.X.toFixed(1)+" "+c.p.Z.toFixed(1):"-",dos.join(", ")||"dans le vide");process.exit(0)};
const DT=.05;let n=0,bloqueA=0;const t00=Date.now();let m0=null;
while(!fini&&t<(debut.t||t)+520&&Date.now()-t00<(+(E.LIMITE||110))*1e3){t+=DT;n++;while(file.length&&file[0].t<=t)file.shift().f();const m=J.manche&&J.manche();
 if(m&&m.get("butins")&&maison){{const q=m.get("surprise"),n=q&&q.get("actif")?q.get("nom"):null;if(n&&n!==compte.surp)(compte.surprises??=[]).push(n+"@"+(t-(debut.t||t)).toFixed(0));compte.surp=n;if(!compte.flacons)compte.flacons=maison.get("dossier").ch.filter(x=>x.pr.Name==="Flacon").length}if(!m0){m0=m;debut.t=t;if(E.MURS)murs();const seen=[];for(let i=1;i<=12;i++){const c=J.centre(i);seen.push(new V(c.X,c.Y+3,c.Z))}for(const l of maison.get("ailleurs").arr())seen.push(l);lieuxVisite=seen.filter(q=>pres(NAV.raton,q,5)>=0);R=joueurs.map((j,i)=>new Raton(j,i));if(E.NAV){const N0=()=>m.get('nav');plan(9,()=>fil(()=>{const n=N0();if(!n){console.log('PAS DE CARTE');return}const f=n.get('chemin'),un=r=>Array.isArray(r)?r[0]:r&&r.a?r.a[0]:r,L=lieuxVisite.concat([new V(0,1,-122),new V(-18,3,63)]);let ko=0;const t9=Date.now();for(const a of L)for(const b of L)if(a!==b){const r=un(f(a,b)),q=trouver(NAV.bot,a,b);if(!r!==!q||r&&process.env.NAV==='2'){if(!r!==!q)ko++;console.log(r?'carte seule':q?'SIM SEULE':'ok',[a.X,a.Y,a.Z].map(Math.round)+' > '+[b.X,b.Y,b.Z].map(Math.round))}}if(E.OU){const L2=n.get('lieux').arr(),v=un(n.get('voisins')?.(0));for(const q of E.OU.split(' ')){const[a,b,c]=q.split(',').map(Number);for(const h of[1.75,3.7]){for(const [dx,dz] of [[2,0],[-2,0],[0,2],[0,-2]]){const r=rayon(new V(a,b+h,c),new V(dx,0,dz),{FilterDescendantsInstances:M.tab([])},1);console.log(q,h,dx,dz,r?r.Instance.pr.Name+' '+boite(r.Instance).map(x=>x.toFixed(1)):'libre')}}console.log('sols',L2.filter(l=>Math.abs(l.get('x')-a)<.1&&Math.abs(l.get('z')-c)<.1).map(l=>l.get('y').toFixed(2)).join(' '))}}console.log('CARTE',n.get('lieux').arr().length,'cases, désaccords',ko,'sur',L.length*(L.length-1),Date.now()-t9,'ms')}))}note("départ",`${m.get("butins").arr().length} objets, chasseur niveau ${niveau}, ${lieuxVisite.length} endroits`)}
  if(!m.get("finie")&&!m.get("victoire")){if(n%2===0)for(const r of R)fil(()=>r.tic(m));for(const r of R)r.bouge(DT);
   for(const c of m.get("complices")?.arr()||[]){const s=m.get("intrus").get(c),x=c.get("Character"),k=x.FindFirstChild("HumanoidRootPart"),u=x.FindFirstChildOfClass("Humanoid"),q=compte.bande??={};if(s!==(q[c.get("DisplayName")]||"actif")){q[c.get("DisplayName")]=s;note(c.get("DisplayName"),"-> "+s);(compte.pertes??=[]).push(+(t-debut.t).toFixed(0))}if(s==="actif"&&k&&k.pr.Anchored!==true)pas(k,u.pr.Vers||k.pr.CFrame.p,u.pr.WalkSpeed||0,DT);if(bavard&&n%200===0){const p=k.pr.CFrame.p;note(c.get("DisplayName"),`${s} en ${p.X.toFixed(0)},${p.Y.toFixed(0)},${p.Z.toFixed(0)} allure ${u.pr.WalkSpeed}`)}}
   const b=m.get("proprio"),c=b?.get?.("Character"),h=c&&c.FindFirstChild("HumanoidRootPart"),hu=c&&c.FindFirstChildOfClass("Humanoid");
   if(h&&h.pr.Anchored!==true){pas(h,hu.pr.Vers||h.pr.CFrame.p,hu.pr.WalkSpeed||0,DT);const g=h.ch.find(x=>x.c==="AlignOrientation"&&x.pr.Enabled!==false);if(g&&g.pr.CFrame){const a=lacet(h.pr.CFrame.r),v=lacet(g.pr.CFrame.r);let e=v-a;while(e>Math.PI)e-=2*Math.PI;while(e<-Math.PI)e+=2*Math.PI;const k=(g.pr.MaxAngularVelocity||3)*DT;h.pr.CFrame=new CF(h.pr.CFrame.p,M.G.t.CFrame.Angles(0,a+Math.max(-k,Math.min(k,e)),0).r)}
    {const w=h.pr.AssemblyLinearVelocity.Magnitude;compte.dist=(compte.dist||0)+w*DT;if(hu.pr.WalkSpeed>1&&hu.pr.Vers&&hu.pr.Vers.sub(h.pr.CFrame.p).Magnitude>3&&w<.5){bloqueA+=DT;if(bavard&&bloqueA>1.5&&bloqueA-DT<=1.5){const q=h.pr.CFrame.p,w=hu.pr.Vers;note('CHASSEUR COINCÉ',[q.X,q.Y,q.Z].map(x=>x.toFixed(1))+' vers '+[w.X,w.Y,w.Z].map(x=>x.toFixed(1))+' devant : '+[...new Set(pieces().filter(p=>{const c=boite(p),u=w.sub(q).Unit,a=q.X+u.X*1.8,b=q.Z+u.Z*1.8;return c[0]<a+1.3&&c[3]>a-1.3&&c[2]<b+1.3&&c[5]>b-1.3&&c[4]>q.Y-1&&c[1]<q.Y+1.5}).map(p=>(p.par?.pr.Name||'')+'/'+p.pr.Name))].slice(0,6).join(', '))}compte.coince=Math.max(compte.coince||0,bloqueA)}else bloqueA=0;for(const r of R){const e=r.h.pr.CFrame.p.sub(h.pr.CFrame.p).Magnitude;if(r.st==="actif")compte.pres=Math.min(compte.pres??99,e)}}}}
  else if(m.get("finie")&&!compte.fin){compte.fin=t;compte.gagne=!!m.get("victoire");compte.debout=R.filter(r=>m.get("intrus").get(r.j)==="actif").length}}
 if(m0&&!m&&!compte.fin)compte.fin=t}
const d0=debut.t||0;
const res={tenus:compte.tenus||0,flacons:compte.flacons||0,surprises:compte.surprises||[],bus:compte.bus||[],lieu,plan:E.PLAN||"",niveau,profil,graine,n:combien,gagne:!!compte.gagne,debout:compte.debout||0,duree:+((compte.fin||t)-d0).toFixed(0),argent:m0?.get("argent")||0,pertes:compte.pertes||[],moi:joueurs.reduce((s,j)=>s+(m0?.get("parts")?.get(j)||0),0),captures:compte.captures,premiereCapture:compte.captureA?+(compte.captureA[0]-d0).toFixed(0):null,causes:compte.causes||[],caches:compte.caches,fuites:compte.fuites,plonges:compte.plonges,klaxons:compte.klaxons,prises:compte.prises.length,premierePrise:compte.prises[0]?+(compte.prises[0]-d0).toFixed(0):null,livraisonA:compte.livraisons.map(x=>+(x-d0).toFixed(0)),coince:+(compte.coince||0).toFixed(1),perdu:compte.perdu||0,injoignable:[...(compte.injoignable||[])],pres:compte.pres&&+compte.pres.toFixed(1),sec:((Date.now()-t00)/1e3).toFixed(0),rayons,erreurs:[...erreurs.keys()]};
console.log(JSON.stringify(res));if(E.PILE)console.log([...M.avis].filter(x=>/interrompue|pcall/.test(x)).join("\n"));if(E.PILE)for(const[k,v]of erreurs)console.log(k,"\n",v);process.exit(0);
