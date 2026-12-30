// 메시 줄이기: 꼭짓점을 하나씩 이웃 쪽으로 합치되, 없앤 자리의 위치·색·법선이 거의 그대로인 곳만 합칩니다.
// 평평하고 색이 고른 면은 크게 줄고, 무늬 경계나 둥근 곳은 남습니다.
const {max,abs,hypot}=Math,sub=(a,b)=>[a[0]-b[0],a[1]-b[1],a[2]-b[2]],crs=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2];
export function simplify(m,h,{pos=.1,col=.055,nor=.16,edge=9}={}){
  const {P,N,C}=m,T=[],vt=P.map(()=>new Set());
  for(const f of m.F){const tri=f.length==3?[f]:hypot(...sub(P[f[0]],P[f[2]]))<=hypot(...sub(P[f[1]],P[f[3]]))?[[f[0],f[1],f[2]],[f[0],f[2],f[3]]]:[[f[1],f[2],f[3]],[f[1],f[3],f[0]]];for(const t of tri){const i=T.length;T.push(t);for(const v of t)vt[v].add(i)}}
  const err=new Float32Array(P.length),dead=new Uint8Array(P.length),ver=new Uint32Array(P.length);
  // v를 u로 합칠 때의 오차 (불가능하면 1e9)
  const ring=v=>{const s=new Set();for(const t of vt[v])for(const q of T[t])if(q!=v)s.add(q);return s};
  const cost=(v,u,rv)=>{
    if(hypot(...sub(P[v],P[u]))>edge*h)return 1e9;
    const ru=ring(u);let com=0;for(const q of rv)if(ru.has(q))com++;if(com!=2)return 1e9;
    let best=1e9;
    for(const t of vt[v]){const o=T[t];if(o.includes(u))continue;
      const q=o.map(x=>x==v?u:x),a=P[q[0]],e1=sub(P[q[1]],a),e2=sub(P[q[2]],a),n=crs(e1,e2),l2=dot(n,n),n0=crs(sub(P[o[1]],P[o[0]]),sub(P[o[2]],P[o[0]]));
      const l=Math.sqrt(l2);if(l<1e-10||dot(n,n0)<=.2*l*hypot(...n0))return 1e9;
      const lm=max(dot(e1,e1),dot(e2,e2),hypot(...sub(P[q[1]],P[q[2]]))**2);if(l<.06*lm)return 1e9; // 바늘 같은 삼각형 막기
      if(dot(n,N[u])<0)return 1e9;
      const w=sub(P[v],a),b2=dot(crs(e1,w),n)/l2,b1=dot(crs(w,e2),n)/l2,b0=1-b1-b2,out=max(0,-b0,-b1,-b2);if(out>.05)continue;
      const mixv=A=>[0,1,2].map(i=>A[q[0]][i]*b0+A[q[1]][i]*b1+A[q[2]][i]*b2),c=mixv(C),nn=mixv(N),nl=hypot(...nn)||1;
      const e=max(abs(dot(w,n)/l)/(pos*h),max(abs(c[0]-C[v][0]),abs(c[1]-C[v][1]),abs(c[2]-C[v][2]))/col,hypot(nn[0]/nl-N[v][0],nn[1]/nl-N[v][1],nn[2]/nl-N[v][2])/nor);best=Math.min(best,e)}
    return best+err[v]*.7};
  const lock=P.map((_,v)=>{for(const u of ring(v))if(max(abs(C[u][0]-C[v][0]),abs(C[u][1]-C[v][1]),abs(C[u][2]-C[v][2]))>.13)return 1;return 0}); // 색 경계에 닿은 점은 그대로 둠
  const pick=v=>{if(dead[v]||lock[v]||!vt[v].size)return null;const r=ring(v);let b=1,to=-1;for(const u of r){const c=cost(v,u,r);if(c<b){b=c;to=u}}return to<0?null:{v,u:to,c:b,k:ver[v]}};
  const H=[],push=e=>{let i=H.length;H.push(e);while(i){const p=i-1>>1;if(H[p].c<=e.c)break;H[i]=H[p];i=p}H[i]=e},pop=()=>{const r=H[0],e=H.pop();if(H.length){let i=0;for(;;){let c=2*i+1;if(c>=H.length)break;if(c+1<H.length&&H[c+1].c<H[c].c)c++;if(H[c].c>=e.c)break;H[i]=H[c];i=c}H[i]=e}return r};
  for(let v=0;v<P.length;v++){const e=pick(v);if(e)push(e)}
  while(H.length){const e=pop();if(dead[e.v]||e.k!=ver[e.v])continue;const{v,u}=e;if(dead[u])continue;const r=ring(v),c=cost(v,u,r);if(c>=1){continue}
    dead[v]=1;for(const t of[...vt[v]]){const o=T[t];if(o.includes(u)){for(const q of o)vt[q].delete(t);T[t]=null}else{o[o.indexOf(v)]=u;vt[u].add(t)}}
    vt[v].clear();for(const q of r){if(q!=u)err[q]=max(err[q],e.c*.5);ver[q]++;const n=pick(q);if(n)push(n)}}
  const id=new Int32Array(P.length).fill(-1),o={P:[],N:[],C:[],F:[]};
  for(const t of T)if(t)o.F.push(t.map(v=>{if(id[v]<0){id[v]=o.P.length;o.P.push(P[v]);o.N.push(N[v]);o.C.push(C[v])}return id[v]}));
  return o}
