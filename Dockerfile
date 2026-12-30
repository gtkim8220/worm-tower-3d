# 큰 파일을 https 접속용 brotli로도 압축 (빌드하는 컴퓨터의 CPU로 돌려서 amd64로 만들 때도 빠름)
FROM --platform=$BUILDPLATFORM node:22-alpine AS pack
COPY public /public
RUN node -e 'const fs=require("fs"),z=require("zlib"),c=z.constants;for(const f of fs.readdirSync("/public"))if(f.endsWith(".gz")){const b=z.gunzipSync(fs.readFileSync("/public/"+f));fs.writeFileSync("/public/"+f.slice(0,-3)+".br",z.brotliCompressSync(b,{params:{[c.BROTLI_PARAM_QUALITY]:10,[c.BROTLI_PARAM_LGWIN]:24,[c.BROTLI_PARAM_SIZE_HINT]:b.length}}))}'

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production PORT=8080
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY server.js ./
COPY --from=pack /public ./public
USER node
EXPOSE 8080
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1:8080/healthz || exit 1
CMD ["node", "server.js"]
