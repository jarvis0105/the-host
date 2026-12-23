import fs from "fs"; import zlib from "zlib";
export function lire(f){const d=fs.readFileSync(f);let p=32;const cl={},par=new Map(),nom=new Map(),prop={};
 const inter=(b,q,n)=>{const o=[];for(let i=0;i<n;i++)o.push(((b[q+i]<<24)|(b[q+n+i]<<16)|(b[q+2*n+i]<<8)|b[q+3*n+i])>>>0);return o};
 const zz=x=>(x>>>1)^-(x&1), fl=x=>{const v=((x>>>1)|((x&1)<<31))>>>0;const B=Buffer.alloc(4);B.writeUInt32BE(v);return B.readFloatBE()};
 const refs=(b,q,n)=>{let a=0;return inter(b,q,n).map(x=>a+=zz(x))};
 while(p<d.length){const t=d.toString("latin1",p,p+4),c=d.readUInt32LE(p+4),n=d.readUInt32LE(p+8);p+=16;let b=d.subarray(p,p+(c||n));p+=c||n;if(c)b=zlib.zstdDecompressSync(b);
  if(t==="INST"){const i=b.readUInt32LE(0),l=b.readUInt32LE(4),k=b.toString("utf8",8,8+l),N=b.readUInt32LE(9+l);cl[i]={k,ids:refs(b,13+l,N)}}
  else if(t==="PRNT"){const N=b.readUInt32LE(1),e=refs(b,5,N),r=refs(b,5+4*N,N);e.forEach((x,i)=>par.set(x,r[i]))}
  else if(t==="PROP"){const i=b.readUInt32LE(0),l=b.readUInt32LE(4),k=b.toString("utf8",8,8+l),ty=b[8+l],q=9+l,ids=cl[i].ids,N=ids.length;
   if(k==="Name"){let z=q;for(const x of ids){const L=b.readUInt32LE(z);nom.set(x,b.toString("utf8",z+4,z+4+L));z+=4+L}}
   if((k==="size"||k==="Size")&&ty===14){const X=inter(b,q,N).map(fl),Y=inter(b,q+4*N,N).map(fl),Z=inter(b,q+8*N,N).map(fl);ids.forEach((x,j)=>(prop[x]??={}).size=[X[j],Y[j],Z[j]])}
   if(k==="CFrame"&&ty===16){let z=q;const R=[];for(let j=0;j<N;j++){const id=b[z++];if(id===0){const m=[];for(let a=0;a<9;a++){m.push(b.readFloatLE(z));z+=4}R.push(m)}else{const v=[[1,0,0],[0,1,0],[0,0,1],[-1,0,0],[0,-1,0],[0,0,-1]],o=id-1,a=v[Math.floor(o/6)],u=v[o%6],w=[a[1]*u[2]-a[2]*u[1],a[2]*u[0]-a[0]*u[2],a[0]*u[1]-a[1]*u[0]];R.push([a[0],u[0],w[0],a[1],u[1],w[1],a[2],u[2],w[2]])}}
     const X=inter(b,z,N).map(fl),Y=inter(b,z+4*N,N).map(fl),Z=inter(b,z+8*N,N).map(fl);ids.forEach((x,j)=>Object.assign(prop[x]??={},{pos:[X[j],Y[j],Z[j]],rot:R[j]}))}
   if(k==="WorldPivotData"&&ty===30){let z=q+1;const plein=[];for(let j=0;j<N;j++)plein.push(b[z++]===0?(z+=36,false):b[z-1]===2);const X=inter(b,z,N).map(fl),Y=inter(b,z+4*N,N).map(fl),Z=inter(b,z+8*N,N).map(fl);ids.forEach((x,j)=>{if(b[z+12*N+1+j]&&plein[j])(prop[x]??={}).pivot=[X[j],Y[j],Z[j]]})} // sans rotation seulement
   if(k==="Color3uint8"){ids.forEach((x,j)=>(prop[x]??={}).col=[b[q+j],b[q+N+j],b[q+2*N+j]])}
   globalThis.dbgP?.(cl[i].k,k,ty);if(/^(shape|Shape)$/.test(k)&&ty===18){inter(b,q,N).forEach((v,j)=>(prop[ids[j]]??={}).forme=v)}
   if(/^Part[01](Internal)?$/.test(k)&&ty===19){refs(b,q,N).forEach((v,j)=>(prop[ids[j]]??={})[k.slice(0,5)]=v)}
   if(/^Attachment[01]$/.test(k)){refs(b,q,N).forEach((v,j)=>(prop[ids[j]]??={})[k]=v)}
   if(k==="Transparency"&&ty===4){inter(b,q,N).map(fl).forEach((v,j)=>(prop[ids[j]]??={}).tr=v)}
  }}
 const classe=new Map();for(const c of Object.values(cl))for(const x of c.ids)classe.set(x,c.k);
 const enfants=new Map();for(const[e,r]of par){if(!enfants.has(r))enfants.set(r,[]);enfants.get(r).push(e)}
 return{par,nom,prop,classe,enfants}}
