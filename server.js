// 지렁이 타워 3D 서버: 게임 페이지를 내보내고, /ws 로 접속한 플레이어끼리 상태(presence)를 주고받게 해 줍니다.
const http = require("http");
const fs = require("fs");
const path = require("path");
const zlib = require("zlib");
const crypto = require("crypto");
const { pipeline } = require("stream");
const { WebSocketServer } = require("ws");

const PORT = Number(process.env.PORT) || 8080;
const PUBLIC = path.join(__dirname, "public");
const MAX_PRESENCE = 4096; // 한 사람의 상태는 4 KiB까지
const MAX_PLAYERS = Number(process.env.MAX_PLAYERS) || 50;

const TYPES = { ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8", ".json": "application/json", ".svg": "image/svg+xml", ".png": "image/png", ".ico": "image/x-icon", ".wasm": "application/wasm", ".pck": "application/octet-stream" };

const stat = (f) => new Promise((ok) => fs.stat(f, (e, s) => ok(!e && s.isFile() ? s : null)));
const accepts = (req, enc) => String(req.headers["accept-encoding"] || "").split(",").some((e) => { const [n, q] = e.trim().split(/\s*;\s*q=/); return n === enc && q !== "0" && !/^0\.0*$/.test(q || ""); });

// 큰 파일(.wasm, .pck, .js)은 미리 압축한 .br / .gz 만 두고, 브라우저가 받을 수 있는 쪽으로 보냅니다.
// (주소가 http면 브라우저는 gzip만 받고, https면 br도 받습니다)
async function sendFile(req, res, file) {
  let src = null, enc = "", st;
  const gz = await stat(file + ".gz");
  if (accepts(req, "br") && (st = await stat(file + ".br"))) { src = file + ".br"; enc = "br"; }
  else if (gz && accepts(req, "gzip")) { src = file + ".gz"; enc = "gzip"; st = gz; }
  else if ((st = await stat(file))) src = file;
  else if (gz) { src = file + ".gz"; st = gz; }
  if (!src) { res.writeHead(404, { "content-type": "text/plain" }); return res.end("not found"); }
  const unzip = src.endsWith(".gz") && !enc && !file.endsWith(".gz"); // 압축을 못 받는 클라이언트에게는 풀어서
  const tag = `"${st.size.toString(36)}-${Math.floor(st.mtimeMs).toString(36)}${enc && "-" + enc}"`;
  const head = { "content-type": TYPES[path.extname(file)] || "application/octet-stream", "cache-control": "no-cache", etag: tag, vary: "accept-encoding", "x-content-type-options": "nosniff" };
  if (String(req.headers["if-none-match"] || "").includes(tag)) { res.writeHead(304, head); return res.end(); }
  if (enc) head["content-encoding"] = enc;
  if (!unzip) head["content-length"] = st.size;
  if (req.method === "HEAD") { res.writeHead(200, head); return res.end(); }
  const parts = [fs.createReadStream(src)];
  if (unzip) parts.push(zlib.createGunzip());
  res.writeHead(200, head);
  pipeline(...parts, res, () => {}); // 받는 쪽이 중간에 끊어도 서버는 그대로
}

const server = http.createServer((req, res) => {
  let url;
  try { url = new URL(req.url, "http://x"); } catch { res.writeHead(400); return res.end(); }
  if (url.pathname === "/healthz") { res.writeHead(200, { "content-type": "text/plain" }); return res.end("ok"); }
  let file;
  try { file = path.normalize(path.join(PUBLIC, decodeURIComponent(url.pathname))); } catch { res.writeHead(400); return res.end(); }
  if (file.includes("\0")) { res.writeHead(400); return res.end(); } // 널 문자(%00)가 든 주소는 파일을 읽을 때 예외가 나 서버가 꺼져요
  if (file !== PUBLIC && !file.startsWith(PUBLIC + path.sep)) { res.writeHead(403); return res.end(); }
  if (url.pathname.endsWith("/")) file = path.join(file, "index.html");
  sendFile(req, res, file).catch(() => { if (!res.headersSent) res.writeHead(500); res.end(); });
});

const wss = new WebSocketServer({ server, path: "/ws", maxPayload: 16 * 1024 });
const players = new Map(); // id -> { ws, presence, alive }

function broadcast(msg, except) {
  const s = JSON.stringify(msg);
  for (const [id, p] of players) if (id !== except && p.ws.readyState === 1) p.ws.send(s);
}

wss.on("connection", (ws) => {
  ws.on("error", () => {}); // 너무 큰 메시지 같은 연결 오류를 받아 두지 않으면 서버가 꺼져요
  if (players.size >= MAX_PLAYERS) { ws.close(1013, "full"); return; }
  const id = crypto.randomBytes(8).toString("hex");
  const me = { ws, presence: {}, alive: true };
  players.set(id, me);
  const all = {};
  for (const [k, p] of players) all[k] = p.presence;
  ws.send(JSON.stringify({ t: "hello", me: id, peers: all }));
  broadcast({ t: "p", id, d: {} }, id);

  ws.on("pong", () => { me.alive = true; });
  ws.on("message", (raw) => {
    let m;
    try { m = JSON.parse(raw); } catch { return; }
    if (!m || m.t !== "p" || typeof m.d !== "object" || m.d === null || Array.isArray(m.d)) return;
    const next = { ...me.presence };
    for (const [k, v] of Object.entries(m.d)) {
      if (k === "__proto__" || k === "constructor" || k === "prototype") continue;
      if (v === null) delete next[k]; else next[k] = v;
    }
    if (JSON.stringify(next).length > MAX_PRESENCE) return;
    me.presence = next;
    broadcast({ t: "p", id, d: next });
  });
  ws.on("close", () => {
    players.delete(id);
    broadcast({ t: "leave", id });
  });
});

// 끊긴 연결 정리
setInterval(() => {
  for (const [id, p] of players) {
    if (!p.alive) { p.ws.terminate(); continue; }
    p.alive = false;
    p.ws.ping();
  }
}, 15000);

server.listen(PORT, () => console.log(`지렁이 타워 서버: http://localhost:${PORT}`));
for (const sig of ["SIGINT", "SIGTERM"]) process.on(sig, () => { wss.close(); server.close(() => process.exit(0)); setTimeout(() => process.exit(0), 2000).unref(); });
