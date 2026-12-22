// Mini Luau -> JS : vérifie la syntaxe et exécute avec de faux objets Roblox.
export function compiler(src,nom){
 const T=[];{const re=/--\[(=*)\[[\s\S]*?\]\1\]|--[^\n]*|\[(=*)\[[\s\S]*?\]\2\]|"(?:\\[\s\S]|[^"\\\n])*"|'(?:\\[\s\S]|[^'\\\n])*'|`(?:\\[\s\S]|[^`\\])*`|[A-Za-z_]\w*|0[xX][\da-fA-F_]+|(?:\d[\d_]*\.?\d*|\.\d+)(?:[eE][+-]?\d+)?|\.\.\.|\.\.=|\/\/=|\.\.|::|->|\/\/|[+\-*\/%^=~<>]=|\S/g;let m,l=1,last=0;while(m=re.exec(src)){for(let i=last;i<m.index;i++)if(src[i]=="\n")l++;last=m.index;const s=m[0];if(!s.startsWith("--"))T.push([s,JSON.stringify(nom.replace(".luau","")+":"+l)])}}
 let i=0,uid=0;const KW=new Set("and break do else elseif end false for function if in local nil not or repeat return then true until while".split(" "));
 const t=(k=0)=>i+k<T.length?T[i+k][0]:"<fin>",err=m=>{throw Error(`${nom}:${T[Math.min(i,T.length-1)][1]} ${m} (lu « ${t()} »)`)};
 const mange=s=>{if(t()!==s)err("attendu « "+s+" »");i++},si=s=>t()===s?(i++,true):false;
 const estId=s=>/^[A-Za-z_]\w*$/.test(s)&&!KW.has(s),id=()=>{if(!estId(t()))err("nom attendu");return T[i++][0]};
 let S=[new Map()],fn=[{n:0,max:0}];const J=n=>{for(let k=S.length-1;k>=0;k--)if(S[k].has(n))return S[k].get(n);return null};
 const decl=n=>{const j="$"+n.replace(/\W/g,"")+"_"+(uid++);S.at(-1).set(n,j);const f=fn.at(-1);f.n++;f.max=Math.max(f.max,f.n);if(f.n>200)err("plus de 200 variables locales");return j};
 const bloc=()=>{S.push(new Map());const n0=fn.at(-1).n;let o="";while(!["end","else","elseif","until","<fin>"].includes(t())){const s=t();o+=instr()+"\n";if(s==="return"||s==="break"){si(";");if(!["end","else","elseif","until","<fin>"].includes(t()))err("code après "+s);break}si(";")}fn.at(-1).n=n0;S.pop();return o};
 const typ=()=>{if(si(":")){let p=0;do{if("({<".includes(t()))p++;if(")}>".includes(t()))p--;i++}while(p>0)}};
 const corps=(self)=>{mange("(");S.push(new Map());fn.push({n:0,max:0});const ps=[];if(self)ps.push(decl("self"));while(t()!==")"){if(si("...")){ps.push("...va");S.at(-1).set("...","va")}else{ps.push(decl(id()));typ()}if(!si(","))break}mange(")");typ();const b=bloc();mange("end");S.pop();fn.pop();return `(function(${ps.join(",")}){${b}return []})`};
 const liste=()=>{const l=[expr()];while(si(","))l.push(expr());return l}; // {s, multi}
 const un=e=>e.m?`(${e.m})[0]`:e.s, multi=l=>l.map((e,k)=>k===l.length-1&&e.m?"..."+e.m:un(e)).join(",");
 const nomV=n=>{const j=J(n);return j||`G.g(${JSON.stringify(n)},${T[Math.max(0,i-1)][1]})`};
 const chaine=s=>s.startsWith("[")?JSON.stringify(s.replace(/^\[=*\[\n?/,"").replace(/\]=*\]$/,"")):JSON.stringify(Function("return "+(s[0]+s.slice(1,-1).replace(/\\\n/g,"\\n").replace(/\\(\d{1,3})/g,(_,d)=>"\\x"+(+d).toString(16).padStart(2,"0"))+s[0]))());
 function table(){mange("{");let o=[],n=1;while(t()!=="}"){if(si("[")){const k=expr();mange("]");mange("=");o.push(`[${un(k)},${un(expr())}]`)}else if(estId(t())&&t(1)==="="){const k=id();i++;o.push(`[${JSON.stringify(k)},${un(expr())}]`)}else{const e=expr();if(e.m&&t()==="}")o.push(`...R.suite(${n},${e.m})`);else o.push(`[${n++},${un(e)}]`)}if(!si(",")&&!si(";"))break}mange("}");return `R.t([${o.join(",")}])`}
 function prim(){let e;const s=t();if(s==="("){i++;e={s:un(expr())};mange(")")}else if(estId(s)){i++;e={s:nomV(s),v:J(s),n:s}}else err("expression attendue");
  for(;;){const l=T[Math.max(0,i-1)][1];if(si("."))e={o:un(e),k:JSON.stringify(id()),get s(){return `R.i(${this.o},${this.k},${l})`}};else if(si("[")){const k=un(expr());mange("]");e={o:un(e),k,get s(){return `R.i(${this.o},${this.k},${l})`}}}
   else if(t()===":"&&estId(t(1))){i++;const m=id();e={m:`R.mc(${un(e)},${JSON.stringify(m)},[${args()}],${l})`,s:""}}
   else if(t()==="("||t()==="{"||/^["'\[]/.test(t())&&t()!=="["){e={m:`R.c(${un(e)},[${args()}],${l})`,s:""}}else return e}}
 function args(){if(t()==="{")return table();if(t()!=="(")return chaine(T[i++][0]);i++;if(si(")"))return"";const l=liste();mange(")");return multi(l)}
 function simple(){const s=t();if(s==="nil"){i++;return{s:"undefined"}}if(s==="true"||s==="false"){i++;return{s}}if(s==="..."){i++;return{m:"va",s:""}}if(s==="{")return{s:table()};if(s==="function"){i++;return{s:corps()}}
  if(s==="if"){i++;let o="(";const c=un(expr());mange("then");o+=`R.v(${c})?${un(expr())}:`;while(si("elseif")){const d=un(expr());mange("then");o+=`R.v(${d})?${un(expr())}:`}mange("else");return{s:o+un(expr())+")"}}
  if(/^["'`]/.test(s)||/^\[=*\[/.test(s)){i++;return{s:chaine(s)}}if(/^\.?\d/.test(s)){i++;return{s:"("+s.replace(/_/g,"")+")"}}return prim()}
 const P={or:[1,1],and:[2,2],"<":[3,3],">":[3,3],"<=":[3,3],">=":[3,3],"~=":[3,3],"==":[3,3],"..":[5,4],"+":[6,6],"-":[6,6],"*":[7,7],"/":[7,7],"//":[7,7],"%":[7,7],"^":[10,9]};
 function expr(min=0){let a;const s=t();if(s==="not"){i++;a={s:`!R.v(${un(expr(8))})`}}else if(s==="-"){i++;a={s:`R.neg(${un(expr(8))})`}}else if(s==="#"){i++;a={s:`R.len(${un(expr(8))})`}}else a=simple();
  while(P[t()]&&P[t()][0]>min){const l=T[i][1],o=T[i++][0],b=un(expr(P[o][1])),x=un(a);a={s:o==="or"?`R.ou(${x},()=>${b})`:o==="and"?`R.et(${x},()=>${b})`:o==="=="?`R.eq(${x},${b})`:o==="~="?`!R.eq(${x},${b})`:`R.op(${JSON.stringify(o)},${x},${b},${l})`}}return a}
 const affecte=(e,v)=>e.o!==undefined?`R.s(${e.o},${e.k},${v},${T[Math.max(0,i-1)][1]});`:e.v?`${e.v}=${v};`:`G.s(${JSON.stringify(e.n)},${v});`;
 function instr(){const s=t();
  if(s==="local"){i++;if(si("function")){const n=id(),j=decl(n);return `let ${j};${j}=${corps()};`}const ns=[];do{ns.push(id());typ()}while(si(","));if(!si("="))return ns.map(n=>`let ${decl(n)};`).join("");const l=liste();if(ns.length===1&&l.length===1){const v=un(l[0]);return `let ${decl(ns[0])}=${v};`}const v=multi(l);return `let [${ns.map(decl).join(",")}]=[${v}];`}
  if(s==="function"){i++;let n=id(),e={s:nomV(n),v:J(n),n},self=false;while(t()==="."||t()===":"){self=t()===":";i++;const k=JSON.stringify(id()),o=un(e);e={o,k,s:`R.i(${o},${k})`}}return affecte(e,corps(self))}
  if(s==="if"){i++;let o=`if(R.v(${un(expr())})){`;mange("then");o+=bloc()+"}";for(;;){if(si("elseif")){o+=`else if(R.v(${un(expr())})){`;mange("then");o+=bloc()+"}"}else if(si("else")){o+=`else{${bloc()}}`;mange("end");break}else{mange("end");break}}return o}
  if(s==="while"){i++;const c=un(expr());mange("do");const b=bloc();mange("end");return `while(R.v(${c})){R.tic();${b}}`}
  if(s==="repeat"){i++;S.push(new Map());let b="";while(t()!=="until"){b+=instr()+"\n";si(";")}i++;const c=un(expr());S.pop();return `for(;;){R.tic();${b}if(R.v(${c}))break;}`}
  if(s==="do"){i++;const b=bloc();mange("end");return `{${b}}`}
  if(s==="for"){i++;const n=[id()];if(si("=")){const a=un(expr());mange(",");const b=un(expr()),c=si(",")?un(expr()):"1";mange("do");S.push(new Map());const j=decl(n[0]),u=uid++;const x=bloc();fn.at(-1).n--;S.pop();mange("end");return `{const a${u}=${a},b${u}=${b},c${u}=${c};for(let i${u}=a${u};c${u}>0?i${u}<=b${u}+1e-9:i${u}>=b${u}-1e-9;i${u}+=c${u}){let ${j}=i${u};${x}}}`}
   while(si(","))n.push(id());mange("in");const l=multi(liste());mange("do");S.push(new Map());const j=n.map(decl);const x=bloc();fn.at(-1).n-=n.length;S.pop();mange("end");return `for(let [${j.join(",")}] of R.it(${l})){${x}}`}
  if(s==="return"){i++;if(["end","else","elseif","until","<fin>",";"].includes(t()))return"return [];";return `return [${multi(liste())}];`}
  if(s==="break"){i++;return"break;"}if(s==="continue"&&!["=",".","(",":"].includes(t(1))){i++;return"continue;"}
  const e=prim();if(e.m){if(t()==="="||t()===",")err("affectation à un appel");return e.m+";"}
  const c=t();if(/^(\+|-|\*|\/|\/\/|%|\^|\.\.)=$/.test(c)){const l=T[i][1];i++;const v=un(expr());return affecte(e,`R.op(${JSON.stringify(c.slice(0,-1))},${e.s},${v},${l})`)}
  const es=[e];while(si(","))es.push(prim());mange("=");const l=liste();if(es.length===1&&l.length===1)return affecte(e,un(l[0]));const u=uid++;return `const u${u}=[${multi(l)}];`+es.map((x,k)=>affecte(x,`u${u}[${k}]`)).join("")}
 const out=bloc();if(i<T.length)err("fin attendue");return{js:out,locaux:fn[0].max}}
