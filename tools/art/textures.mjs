// 이어 붙여도 표시가 안 나는 텍스처와 파티클 그림
import fs from "node:fs";import zlib from "node:zlib";
const {sin,cos,PI,hypot,max,min,abs,floor,exp}=Math,cl=v=>max(0,min(255,Math.round(v*255)));
function png(name,w,h,px,ch=4){const raw=Buffer.alloc((w*ch+1)*h);for(let y=0;y<h;y++)for(let x=0;x<w;x++){const c=px(x,y);for(let k=0;k<ch;k++)raw[y*(w*ch+1)+1+x*ch+k]=cl(c[k])}
  const crcT=[...Array(256)].map((_,n)=>{for(let k=0;k<8;k++)n=n&1?0xedb88320^(n>>>1):n>>>1;return n>>>0}),crc=b=>{let c=~0;for(const v of b)c=crcT[(c^v)&255]^(c>>>8);return~c>>>0};
  const ck=(t,d)=>{const b=Buffer.concat([Buffer.from(t),d]),o=Buffer.alloc(b.length+8);o.writeUInt32BE(d.length);b.copy(o,4);o.writeUInt32BE(crc(b),b.length+4);return o};const hd=Buffer.alloc(13);hd.writeUInt32BE(w);hd.writeUInt32BE(h,4);hd[8]=8;hd[9]=ch==4?6:2;
  fs.writeFileSync(new URL(`../../godot/art/tex/${name}.png`,import.meta.url),Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),ck("IHDR",hd),ck("IDAT",zlib.deflateSync(raw,{level:9})),ck("IEND",Buffer.alloc(0))]))}
const h2=(x,y,s)=>{let h=Math.imul(x,374761393)^Math.imul(y,668265263)^Math.imul(s,1442695041);h=Math.imul(h^(h>>>13),1274126177);return((h^(h>>>16))>>>0)/4294967295};
const vn=(u,v,p,s)=>{u*=p;v*=p;const x=floor(u),y=floor(v);let a=u-x,b=v-y;a*=a*(3-2*a);b*=b*(3-2*b);const g=(i,j)=>h2((x+i)%p,(y+j)%p,s);return(g(0,0)*(1-a)+g(1,0)*a)*(1-b)+(g(0,1)*(1-a)+g(1,1)*a)*b};
const fb=(u,v,p,s,o=5)=>{let a=1,t=0,n=0;for(let i=0;i<o;i++){t+=a*vn(u,v,p,s+i);n+=a;a*=.55;p*=2}return t/n};
const worley=(u,v,p,s)=>{u*=p;v*=p;const x=floor(u),y=floor(v);let a=9,b=9;for(let j=-1;j<2;j++)for(let i=-1;i<2;i++){const cx=(x+i+p)%p,cy=(y+j+p)%p,d=hypot(x+i+h2(cx,cy,s)-u,y+j+h2(cx,cy,s+9)-v);if(d<a){b=a;a=d}else if(d<b)b=d}return[a,b-a]};
const S=512,H=(f)=>{const a=new Float32Array(S*S);for(let y=0;y<S;y++)for(let x=0;x<S;x++)a[y*S+x]=f(x/S,y/S);return a},nm=(a,k)=>(x,y)=>{const g=(i,j)=>a[((y+j+S)%S)*S+(x+i+S)%S],dx=(g(-1,0)-g(1,0))*k,dy=(g(0,1)-g(0,-1))*k*-1,l=hypot(dx,dy,1);return[dx/l*.5+.5,-dy/l*.5+.5,1/l*.5+.5]};
// 벽돌: 높이, 줄눈, 색 변화
const brick=(u,v)=>{const R=6,row=floor(v*R),off=row%2*.5,C=3,uu=(u*C+off),c=floor(uu),fx=uu-c,fy=v*R-row,w=(fb(u,v,8,3)-.5)*.1,ex=min(fx,1-fx)/C*R+w,ey=min(fy,1-fy)+w,e=min(ex,ey),id=h2(((c%C)+C)%C,row,5);return[min(1,max(0,(e-.03)/.12)),id]};
const bh=H((u,v)=>{const[e]=brick(u,v);return Math.pow(e,.6)*(.75+.25*fb(u,v,12,7))-.12*max(0,.12-worley(u,v,7,4)[1])*4*e});
const nh=H((u,v)=>{const w=worley(u,v,5,21)[1];return fb(u,v,8,40)*.6+min(1,w*5)*.4});
const wh=H((u,v)=>fb(u,v,6,60,4)*.6+abs(fb(u,v,10,70,4)-.5)*.8);
png("brick_n",S,S,nm(bh,5),3);png("grain_n",S,S,nm(nh,5),3);png("water_n",S,S,nm(wh,7),3);
// r: 벽돌 밝기, g: 거친 결, b: 부드러운 얼룩, 벽돌 줄눈은 r에 반영
png("detail",S,S,(x,y)=>{const u=x/S,v=y/S,[e,id]=brick(u,v);return[(.35+.65*e)*(.72+.28*id)*(.85+.3*(fb(u,v,16,8)-.5)),fb(u,v,16,40),fb(u,v,4,90)]},3);
const sp=(n,f,z=128)=>png(n,z,z,(x,y)=>{const u=(x+.5)/z*2-1,v=(y+.5)/z*2-1;return[1,1,1,max(0,min(1,f(u,v)))]});
sp("p_soft",(u,v)=>Math.pow(max(0,1-hypot(u,v)),1.8));
sp("p_glow",(u,v)=>{const r=hypot(u,v);return max(0,(exp(-r*r*7)-.001)*(r<1?1-r*r*.3:0))});
sp("p_star",(u,v)=>{const r=hypot(u,v),c=max(0,1-r);return min(1,c*c*(.02/(abs(u*v)+.012)+.25))},128);
sp("p_heart",(u,v)=>{const x=abs(u)*1.15,y=-v*1.15+.1,d=x+y>1?hypot(x-.5,y-.5)-.5:0;const q=x*x+(y+.25-Math.sqrt(x)*.62)**2;return(.52-q)*12});
sp("p_puff",(u,v)=>{const a=Math.atan2(v,u),r=hypot(u,v),n=.72+.12*sin(a*5+1)+.08*sin(a*9);return Math.pow(max(0,1-r/n),.7)*(.75+.25*vn(u*.5+.5,v*.5+.5,6,3))});
sp("p_ring",(u,v)=>{const r=hypot(u,v);return exp(-(((r-.78)/.1)**2))});
console.log("textures ok");
