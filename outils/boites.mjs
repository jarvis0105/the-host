// AbsolutePosition et AbsoluteSize pour le simulateur : positions, tailles, ancres et UIScale, sans mise en page automatique (UIListLayout…).
import*as M from"./monde.mjs";
const u=(q,d)=>q?[q.X?.Scale??0,q.X?.Offset??0,q.Y?.Scale??0,q.Y?.Offset??0]:d,ech=x=>x.ch.filter(e=>e.c==="UIScale").reduce((s,e)=>s*(e.pr.Scale??1),1);
export function boite(x){if(!x||x.c==="ScreenGui"||!x.par||x.c==="PlayerGui"){const v=M.workspace.pr.CurrentCamera.pr.ViewportSize;return{x:0,y:0,l:v.X,h:v.Y,s:x?ech(x):1}}
 const p=boite(x.par),t=u(x.pr.Size,[0,0,0,0]),q=u(x.pr.Position,[0,0,0,0]),a=x.pr.AnchorPoint,s=p.s*ech(x),e=ech(x);
 const l=(p.l*t[0]+p.s*t[1])*e,h=(p.h*t[2]+p.s*t[3])*e;return{x:p.x+p.l*q[0]+p.s*q[1]-l*(a?.X??0),y:p.y+p.h*q[2]+p.s*q[3]-h*(a?.Y??0),l,h,s}}
export function poser(V2){const lit=M.Inst.prototype.lit;M.Inst.prototype.lit=function(k,l){if(k==="AbsolutePosition"||k==="AbsoluteSize"){const b=boite(this);return k==="AbsoluteSize"?new V2(b.l,b.h):new V2(b.x,b.y)}return lit.call(this,k,l)}}
