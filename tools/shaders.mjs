// 게임이 실제로 컴파일하는 WebGL 셰이더를 크롬으로 모아 public/shaders.json.gz 로 저장 (첫 방문 로딩을 줄이는 데 씀)
// 사용법: node server.js 를 띄운 뒤  node --experimental-websocket tools/shaders.mjs http://localhost:8080/
import {spawn} from "node:child_process";import fs from "node:fs";import os from "node:os";import path from "node:path";import z from "node:zlib";
const url=process.argv[2]||"http://localhost:8080/",chrome=process.env.CHROME||"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome",sleep=ms=>new Promise(r=>setTimeout(r,ms));
const hook=q=>`try{localStorage.setItem("wtg","${q}")}catch{};{const W=WebGL2RenderingContext.prototype;window.PR=[];const M=new Map(),w=(n,f)=>{const q=W[n];W[n]=function(...a){if(this.canvas.id=="canvas")f(a);return q.apply(this,a)}};
const cs=W.createShader;W.createShader=function(t){const s=cs.call(this,t);M.set(s,{t});return s};const g=p=>{if(!M.has(p))M.set(p,{a:[],s:[],f:null});return M.get(p)};
w("shaderSource",([s,x])=>M.get(s).x=x);w("attachShader",([p,s])=>g(p).s.push(s));w("bindAttribLocation",([p,i,n])=>g(p).a.push([i,n]));w("transformFeedbackVaryings",([p,v,m])=>g(p).f=[v,m]);
w("linkProgram",([p])=>{const o=g(p),x=t=>o.s.map(s=>M.get(s)).find(s=>s.t==t).x;PR.push([x(35633),x(35632),o.a,o.f])})}`;
async function grab(q){
  const port=9400+q,dir=fs.mkdtempSync(path.join(os.tmpdir(),"wt-shaders-")),c=spawn(chrome,["--headless=new",`--remote-debugging-port=${port}`,`--user-data-dir=${dir}`,"--no-first-run","--mute-audio","--enable-gpu",...(process.platform=="darwin"?["--use-angle=metal"]:[]),"--window-size=1280,720","about:blank"],{stdio:"ignore"});
  try{let t;for(let i=0;i<60&&!t;i++){try{t=await(await fetch(`http://127.0.0.1:${port}/json/new?about:blank`,{method:"PUT"})).json()}catch{await sleep(200)}}
    const ws=new WebSocket(t.webSocketDebuggerUrl);await new Promise(r=>ws.onopen=r);let id=0;const cb=new Map();ws.onmessage=e=>{const m=JSON.parse(e.data);cb.get(m.id)?.(m.result);cb.delete(m.id)};
    const send=(method,params={})=>new Promise(r=>{cb.set(++id,r);ws.send(JSON.stringify({id,method,params}))}),ev=async x=>(await send("Runtime.evaluate",{expression:x,returnByValue:true})).result.value;
    await send("Page.enable");await send("Page.addScriptToEvaluateOnNewDocument",{source:hook(q)});await send("Page.navigate",{url});
    for(let i=0;i<450&&!await ev(`!!document.querySelector("#load.off")`);i++)await sleep(100);
    await sleep(800);const n0=await ev("PR.length");
    for(const type of["mousePressed","mouseReleased"]){await send("Input.dispatchMouseEvent",{type,x:320,y:640,button:"left",clickCount:1});await sleep(80)}
    await send("Input.dispatchKeyEvent",{type:"keyDown",code:"KeyW",key:"w",windowsVirtualKeyCode:87});await sleep(9000);
    const n=await ev("PR.length"),r=[];for(let i=0;i<n;i++)r.push(JSON.parse(await ev(`JSON.stringify(PR[${i}])`)));console.log(`품질 ${q}: ${n}개 (불러올 때 ${n0}, 플레이 중 ${n-n0})`);return r
  }finally{c.kill();await sleep(500);fs.rmSync(dir,{recursive:true,force:true,maxRetries:5})}}
const all=await Promise.all([0,1,2].map(grab)),L=new Map(),S=new Map(),P=new Map(),ix=(m,k)=>{if(!m.has(k))m.set(k,m.size);return m.get(k)};
all.forEach((r,q)=>r.forEach(([v,f,a,t])=>{const p=[ix(S,v),ix(S,f),a,t],k=JSON.stringify(p),o=P.get(k)||[...p,0];o[4]|=1<<q;P.set(k,o)}));
const o=JSON.stringify({s:[...S.keys()].map(t=>t.split("\n").map(l=>ix(L,l))),l:[...L.keys()],p:[...P.values()]}),out=new URL("../public/shaders.json.gz",import.meta.url);
fs.writeFileSync(out,z.gzipSync(o,{level:9}));console.log(`프로그램 ${P.size}개, ${(fs.statSync(out).size/1e3).toFixed(0)}KB`);process.exit();
