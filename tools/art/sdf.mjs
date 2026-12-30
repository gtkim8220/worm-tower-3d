// 부드러운 입체(SDF)를 식으로 만들고 메시(OBJ)로 굽는 작은 도구. 외부 라이브러리 없음.
import fs from "node:fs";import {simplify} from "./simplify.mjs";
const {min,max,abs,hypot,sqrt,sin,cos}=Math,clamp=(v,a,b)=>v<a?a:v>b?b:v;
export const sph=(x0,y0,z0,r)=>(x,y,z)=>hypot(x-x0,y-y0,z-z0)-r;
export const ell=(x0,y0,z0,a,b,c)=>(x,y,z)=>{x-=x0;y-=y0;z-=z0;const k0=hypot(x/a,y/b,z/c),k1=hypot(x/a/a,y/b/b,z/c/c);return k1<1e-9?-min(a,b,c):k0*(k0-1)/k1};
export const cap=(a,b,r1,r2=r1)=>{const[ax,ay,az]=a,bx=b[0]-ax,by=b[1]-ay,bz=b[2]-az,l=bx*bx+by*by+bz*bz;return(x,y,z)=>{x-=ax;y-=ay;z-=az;const t=clamp((x*bx+y*by+z*bz)/l,0,1);return hypot(x-bx*t,y-by*t,z-bz*t)-(r1+(r2-r1)*t)}};
export const path=(ps,r)=>{const cs=ps.slice(1).map((p,i)=>cap(ps[i],p,typeof r=="function"?r(i/(ps.length-1)):r,typeof r=="function"?r((i+1)/(ps.length-1)):r));return(x,y,z)=>{let d=1e9;for(const c of cs)d=min(d,c(x,y,z));return d}};
export const box=(x0,y0,z0,a,b,c,r=.02)=>(x,y,z)=>{const qx=abs(x-x0)-a+r,qy=abs(y-y0)-b+r,qz=abs(z-z0)-c+r;return hypot(max(qx,0),max(qy,0),max(qz,0))+min(max(qx,qy,qz),0)-r};
// 축(0=x,1=y,2=z) 방향 원기둥, r2로 위쪽 반지름을 다르게
export const cyl=(x0,y0,z0,r1,r2,h,ro=.02,ax=1)=>(x,y,z)=>{x-=x0;y-=y0;z-=z0;let u,v,w;if(ax==1){u=x;v=y;w=z}else if(ax==0){u=y;v=x;w=z}else{u=x;v=z;w=y}
  const t=clamp((v+h)/(2*h),0,1),r=r1+(r2-r1)*t,sl=1/sqrt(1+((r1-r2)/(2*h))**2),dx=(hypot(u,w)-r)*sl+ro,dy=abs(v)-h+ro;return min(max(dx,dy),0)+hypot(max(dx,0),max(dy,0))-ro};
export const tor=(x0,y0,z0,R,r,ax=1)=>(x,y,z)=>{x-=x0;y-=y0;z-=z0;return ax==1?hypot(hypot(x,z)-R,y)-r:ax==0?hypot(hypot(y,z)-R,x)-r:hypot(hypot(x,y)-R,z)-r};
export const rot=(f,ax,a,px=0,py=0,pz=0)=>{const c=cos(a),s=sin(a);return(x,y,z)=>{x-=px;y-=py;z-=pz;let t;if(ax==0){t=y*c+z*s;z=-y*s+z*c;y=t}else if(ax==1){t=x*c-z*s;z=x*s+z*c;x=t}else{t=x*c+y*s;y=-x*s+y*c;x=t}return f(x+px,y+py,z+pz)}};
export const mx=f=>(x,y,z)=>f(abs(x),y,z);
export const and=(f,g)=>(x,y,z)=>max(f(x,y,z),g(x,y,z));
export const cut=(f,g,k=0)=>(x,y,z)=>{const a=f(x,y,z),b=-g(x,y,z);if(!k)return max(a,b);const h=max(k-abs(a-b),0)/k;return max(a,b)+h*h*k/4};
export const half=(nx,ny,nz,d)=>(x,y,z)=>x*nx+y*ny+z*nz-d;
export const shift=(f,a,b,c)=>(x,y,z)=>f(x-a,y-b,z-c);
export const shell=(f,t)=>(x,y,z)=>abs(f(x,y,z))-t;
const hsh=(x,y,z)=>{let h=Math.imul(x,374761393)^Math.imul(y,668265263)^Math.imul(z,2147483647);h=Math.imul(h^(h>>>13),1274126177);return((h^(h>>>16))>>>0)/4294967295};
export const noise=(x,y,z)=>{const X=Math.floor(x),Y=Math.floor(y),Z=Math.floor(z);let fx=x-X,fy=y-Y,fz=z-Z;fx*=fx*(3-2*fx);fy*=fy*(3-2*fy);fz*=fz*(3-2*fz);const L=(a,b,t)=>a+(b-a)*t;
  return L(L(L(hsh(X,Y,Z),hsh(X+1,Y,Z),fx),L(hsh(X,Y+1,Z),hsh(X+1,Y+1,Z),fx),fy),L(L(hsh(X,Y,Z+1),hsh(X+1,Y,Z+1),fx),L(hsh(X,Y+1,Z+1),hsh(X+1,Y+1,Z+1),fx),fy),fz)*2-1};
export const fbm=(x,y,z,o=3)=>{let a=1,s=0,n=0;for(let i=0;i<o;i++){s+=a*noise(x,y,z);n+=a;a*=.5;x=x*2+7.1;y=y*2+3.7;z=z*2+1.3}return s/n};
export const warp=(f,amp,fr,o=3)=>(x,y,z)=>f(x,y,z)+amp*fbm(x*fr,y*fr,z*fr,o);
const rgb=c=>Array.isArray(c)?c:[(c>>16&255)/255,(c>>8&255)/255,(c&255)/255];
export class Model{
  constructor(){this.ops=[];this.c=[1,1,1]}
  u(f,col=0xffffff,k=0){this.ops.push({f,c:typeof col=="function"?col:rgb(col),k,s:false});return this}
  s(f,col=null,k=0){this.ops.push({f,c:col===null?null:typeof col=="function"?col:rgb(col),k,s:true});return this}
  d(x,y,z,wc=false){let d=1e9,cr=1,cg=1,cb=1;
    for(const o of this.ops){let e=o.f(x,y,z);const k=o.k;
      if(!o.s){const h=k?max(k-abs(d-e),0)/k:0;if(wc){const t=k?clamp(.5+(d-e)/(k*.5),0,1):e<d?1:0;if(t>0){const c=typeof o.c=="function"?o.c(x,y,z):o.c;cr+=(c[0]-cr)*t;cg+=(c[1]-cg)*t;cb+=(c[2]-cb)*t}}d=min(d,e)-h*h*k/4}
      else{e=-e;const h=k?max(k-abs(d-e),0)/k:0;if(wc&&o.c&&e>d-.004){const c=typeof o.c=="function"?o.c(x,y,z):o.c;[cr,cg,cb]=c}d=max(d,e)+h*h*k/4}}
    if(wc)this.c=[cr,cg,cb];return d}
  mesh(b,h,{ao=.5,aod=null,simp={}}={}){ // b=[x0,y0,z0,x1,y1,z1]
    const nx=Math.ceil((b[3]-b[0])/h)+1,ny=Math.ceil((b[4]-b[1])/h)+1,nz=Math.ceil((b[5]-b[2])/h)+1,N=nx*ny*nz,V=new Float32Array(N),at=(i,j,k)=>i+nx*(j+ny*k),B=4;
    for(let k0=0;k0<nz;k0+=B)for(let j0=0;j0<ny;j0+=B)for(let i0=0;i0<nx;i0+=B){
      const c=this.d(b[0]+(i0+1.5)*h,b[1]+(j0+1.5)*h,b[2]+(k0+1.5)*h),far=abs(c)>h*B*2.2;
      for(let k=k0;k<min(nz,k0+B);k++)for(let j=j0;j<min(ny,j0+B);j++)for(let i=i0;i<min(nx,i0+B);i++)V[at(i,j,k)]=far?c:this.d(b[0]+i*h,b[1]+j*h,b[2]+k*h)}
    const id=new Int32Array(N).fill(-1),P=[],Q=[],E=[[0,1],[0,2],[0,4],[1,3],[1,5],[2,3],[2,6],[3,7],[4,5],[4,6],[5,7],[6,7]];
    for(let k=0;k<nz-1;k++)for(let j=0;j<ny-1;j++)for(let i=0;i<nx-1;i++){const v=[];let m=0;for(let q=0;q<8;q++){v[q]=V[at(i+(q&1),j+(q>>1&1),k+(q>>2))];if(v[q]<0)m|=1<<q}if(m==0||m==255)continue;
      let sx=0,sy=0,sz=0,n=0;for(const[a,c]of E){if((v[a]<0)==(v[c]<0))continue;const t=v[a]/(v[a]-v[c]);sx+=(a&1)+((c&1)-(a&1))*t;sy+=(a>>1&1)+((c>>1&1)-(a>>1&1))*t;sz+=(a>>2)+((c>>2)-(a>>2))*t;n++}
      id[at(i,j,k)]=P.length;P.push([b[0]+(i+sx/n)*h,b[1]+(j+sy/n)*h,b[2]+(k+sz/n)*h])}
    for(let k=1;k<nz-1;k++)for(let j=1;j<ny-1;j++)for(let i=1;i<nx-1;i++){const a=V[at(i,j,k)]<0;
      const q=(p0,p1,p2,p3,fl)=>{const f=[id[p0],id[p1],id[p2],id[p3]];if(f.some(v=>v<0))return;Q.push(fl?f:f.reverse())};
      if(a!=(V[at(i+1,j,k)]<0))q(at(i,j-1,k-1),at(i,j,k-1),at(i,j,k),at(i,j-1,k),a);
      if(a!=(V[at(i,j+1,k)]<0))q(at(i-1,j,k-1),at(i-1,j,k),at(i,j,k),at(i,j,k-1),a);
      if(a!=(V[at(i,j,k+1)]<0))q(at(i-1,j-1,k),at(i,j-1,k),at(i,j,k),at(i-1,j,k),a)}
    const g=(p,e)=>{const n=[this.d(p[0]+e,p[1],p[2])-this.d(p[0]-e,p[1],p[2]),this.d(p[0],p[1]+e,p[2])-this.d(p[0],p[1]-e,p[2]),this.d(p[0],p[1],p[2]+e)-this.d(p[0],p[1],p[2]-e)],l=hypot(...n)||1;return[n[0]/l,n[1]/l,n[2]/l,l/2/e]};
    const NN=[],C=[];const ad=aod||h*9;
    for(const p of P){for(let t=0;t<2;t++){const n=g(p,h*.4),d=clamp(this.d(...p)/max(.4,n[3]),-h*.5,h*.5);p[0]-=n[0]*d;p[1]-=n[1]*d;p[2]-=n[2]*d}
      const n=g(p,h*.35);NN.push(n);this.d(...p,true);const c=this.c;let o=0,w=1,ws=0;for(let q=1;q<=4;q++){const s=ad*q/4;o+=w*clamp(1-this.d(p[0]+n[0]*s,p[1]+n[1]*s,p[2]+n[2]*s)/s,0,1);ws+=w;w*=.75}
      const a=1-ao*o/ws;C.push([c[0]*a,c[1]*a,c[2]*a])}
    const m={P,N:NN,C,F:Q};return simp?simplify(m,h,simp):m}
}
export function write(name,m){const f=v=>+v.toFixed(4),o=["# generated by tools/art"];m.P.forEach((p,i)=>o.push(`v ${f(p[0])} ${f(p[1])} ${f(p[2])} ${m.C[i].map(f).join(" ")}`));if(m.T)m.T.forEach(t=>o.push(`vt ${f(t[0])} ${f(t[1])}`));m.N.forEach(n=>o.push(`vn ${f(n[0])} ${f(n[1])} ${f(n[2])}`));
  const r=i=>m.T?`${i+1}/${i+1}/${i+1}`:`${i+1}//${i+1}`;for(const q of m.F)o.push("f "+q.map(r).join(" "));
  fs.writeFileSync(new URL(`../../godot/art/models/${name}.obj`,import.meta.url),o.join("\n")+"\n");return`${name} v${m.P.length}`}
// 모서리를 둥글린 상자 (계단처럼 평평한 것은 이쪽이 훨씬 가벼움)
export function rbox(w,h,d,b,seg=2,col=[1,1,1]){const H=[w/2,h/2,d/2],P=[],N=[],C=[],F=[];
  const cs=k=>{const a=[];for(let i=0;i<=seg;i++)a.push(-H[k]+b*(1-Math.cos(i/seg*Math.PI/2)));return[...a,...a.map(v=>-v).reverse()]};
  for(let ax=0;ax<3;ax++)for(const s of[-1,1]){const u=(ax+1)%3,v=(ax+2)%3,U=cs(u),W=cs(v),base=P.length;
    for(const a of U)for(const c of W){const p=[];p[ax]=s*H[ax];p[u]=a;p[v]=c;const inn=p.map((q,i)=>clamp(q,-H[i]+b,H[i]-b)),n=p.map((q,i)=>q-inn[i]),l=hypot(...n)||1;N.push(n.map(q=>q/l));P.push(inn.map((q,i)=>q+n[i]/l*b));C.push(col)}
    const n=W.length;for(let i=0;i<U.length-1;i++)for(let j=0;j<n-1;j++){const q=[base+i*n+j,base+(i+1)*n+j,base+(i+1)*n+j+1,base+i*n+j+1];F.push(s>0?q:q.reverse())}}
  return{P,N,C,F}}
export function merge(...ms){const o={P:[],N:[],C:[],F:[]};for(const[m,dx=0,dy=0,dz=0,col]of ms){const b=o.P.length;m.P.forEach((p,i)=>{o.P.push([p[0]+dx,p[1]+dy,p[2]+dz]);o.N.push(m.N[i]);o.C.push(col||m.C[i])});m.F.forEach(f=>o.F.push(f.map(i=>i+b)))}return o}
