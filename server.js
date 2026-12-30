// 지렁이 타워 3D 서버: 게임 페이지를 내보내고, /ws 로 접속한 플레이어끼리 상태(presence)를 주고받게 해 줍니다.
const http = require("http");
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");
const { WebSocketServer } = require("ws");

const PORT = Number(process.env.PORT) || 8080;
const PUBLIC = path.join(__dirname, "public");
const MAX_PRESENCE = 4096; // 한 사람의 상태는 4 KiB까지
const MAX_PLAYERS = Number(process.env.MAX_PLAYERS) || 50;

const TYPES = { ".html": "text/html; charset=utf-8", ".js": "text/javascript", ".css": "text/css", ".png": "image/png", ".ico": "image/x-icon" };

const server = http.createServer((req, res) => {
  let url;
  try { url = new URL(req.url, "http://x"); } catch { res.writeHead(400); return res.end(); }
  if (url.pathname === "/healthz") { res.writeHead(200, { "content-type": "text/plain" }); return res.end("ok"); }
  let file;
  try { file = path.normalize(path.join(PUBLIC, decodeURIComponent(url.pathname))); } catch { res.writeHead(400); return res.end(); }
  if (file.includes("\0")) { res.writeHead(400); return res.end(); } // 널 문자(%00)가 든 주소는 파일을 읽을 때 예외가 나 서버가 꺼져요
  if (!file.startsWith(PUBLIC)) { res.writeHead(403); return res.end(); }
  if (url.pathname.endsWith("/")) file = path.join(file, "index.html");
  fs.readFile(file, (err, buf) => {
    if (err) { res.writeHead(404, { "content-type": "text/plain" }); return res.end("not found"); }
    res.writeHead(200, { "content-type": TYPES[path.extname(file)] || "application/octet-stream", "cache-control": "no-cache" });
    res.end(buf);
  });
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
