// node photo.mjs victoire defaite capture-tel… : photographie les écrans écrits par ecrans.mjs (Playwright, en ligne).
import{createRequire}from"module";const{chromium}=createRequire(import.meta.url)(process.env.PW||"playwright");
const b=await chromium.launch();await Promise.all(process.argv.slice(2).map(async q=>{const p=await b.newPage({viewport:/tel/.test(q)?{width:844,height:390}:{width:1280,height:720}});await p.goto("file://"+process.cwd()+"/ecrans/"+q+".html");await p.waitForTimeout(1500);await p.screenshot({path:"ecrans/"+q+".png"})}));await b.close();
