// 友善職場 - 建議/反映專區（內網版）
// 只需安裝 Node.js 18 以上，不需 npm install、不需連外網路。
// 啟動：node server.js   （或雙擊 啟動.bat）
"use strict";
const http = require("http");
const fs = require("fs");
const path = require("path");
const os = require("os");
const crypto = require("crypto");

const PORT = Number(process.env.PORT || 8080);
const ADMIN_PASSWORD = process.env.ADMIN_PASSWORD || "123";
const DATA_DIR = process.env.DATA_DIR ? path.resolve(process.env.DATA_DIR) : path.join(__dirname, "data");
const DB_FILE = path.join(DATA_DIR, "proposals.json");
const BACKUP_DIR = path.join(DATA_DIR, "backup");
const PUBLIC = path.join(__dirname, "public");

const CATS = ["職場類", "工作類", "管理類", "制度類", "福利類"];
const JUDGES = ["部可改善", "向上反映"];
const EMP_FIELDS = ["no", "date", "name", "text", "reply", "cdate"];
const tokens = new Map(); // 管理員登入憑證 -> 到期時間

/* ---------- 資料庫（JSON 檔，原子寫入 + 每日備份） ---------- */
fs.mkdirSync(BACKUP_DIR, { recursive: true });
let rows = [];
if (fs.existsSync(DB_FILE)) rows = JSON.parse(fs.readFileSync(DB_FILE, "utf8"));

function save() {
  const tmp = DB_FILE + ".tmp";
  fs.writeFileSync(tmp, JSON.stringify(rows, null, 2), "utf8");
  fs.renameSync(tmp, DB_FILE);
  const bk = path.join(BACKUP_DIR, `proposals-${today()}.json`);
  fs.copyFileSync(DB_FILE, bk); // 每天保留一份當日最後版本
}

function today() {
  const d = new Date();
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, "0")}-${String(d.getDate()).padStart(2, "0")}`;
}

// NO 編碼：西曆年末 2 碼 + 2 碼流水號
function nextNo() {
  const yy = String(new Date().getFullYear()).slice(-2);
  const max = rows.filter(r => r.no.startsWith(yy) && r.no.length === 4)
    .reduce((m, r) => Math.max(m, Number(r.no.slice(2))), 0);
  if (max >= 99) throw httpErr(400, "本年度流水號已達 99，請聯絡管理員");
  return yy + String(max + 1).padStart(2, "0");
}

/* ---------- 工具 ---------- */
function httpErr(code, msg) { const e = new Error(msg); e.code = code; return e; }
const str = (v, max) => String(v ?? "").trim().slice(0, max);
const isDate = v => v === "" || /^\d{4}-\d{2}-\d{2}$/.test(v);

function send(res, code, obj) {
  res.writeHead(code, { "Content-Type": "application/json; charset=utf-8", "Cache-Control": "no-store" });
  res.end(JSON.stringify(obj));
}
async function body(req) {
  let s = "";
  for await (const c of req) { s += c; if (s.length > 100000) throw httpErr(413, "資料過大"); }
  return s ? JSON.parse(s) : {};
}
function isAdmin(req) {
  const t = req.headers["x-admin-token"];
  const exp = t && tokens.get(t);
  if (!exp || exp < Date.now()) { if (t) tokens.delete(t); return false; }
  return true;
}
function find(no) {
  const r = rows.find(r => r.no === no);
  if (!r) throw httpErr(404, "找不到此提案");
  return r;
}
const pick = (r, keys) => Object.fromEntries(keys.map(k => [k, r[k] || ""]));

/* ---------- 路由 ---------- */
async function api(req, res, p) {
  const m = req.method;
  let mm;

  if (p === "/api/proposals" && m === "GET") {
    return send(res, 200, rows.map(r => pick(r, EMP_FIELDS)));
  }
  if (p === "/api/proposals" && m === "POST") {
    const b = await body(req);
    const name = str(b.name, 40), text = str(b.text, 2000);
    if (!name || !text) throw httpErr(400, "請填寫姓名/工號與內容");
    const r = { no: nextNo(), date: today(), name, text, cat: "", judge: "", reply: "", rdate: "", by: "", cdate: "" };
    rows.push(r); save();
    return send(res, 200, { no: r.no });
  }
  if ((mm = p.match(/^\/api\/proposals\/(\d{4})$/))) {
    const r = find(mm[1]);
    if (r.cdate) throw httpErr(409, "已結案的提案不可修改或刪除");
    if (m === "PUT") {
      const text = str((await body(req)).text, 2000);
      if (!text) throw httpErr(400, "內容不可空白");
      r.text = text; save(); return send(res, 200, { ok: true });
    }
    if (m === "DELETE") { rows = rows.filter(x => x !== r); save(); return send(res, 200, { ok: true }); }
  }

  if (p === "/api/login" && m === "POST") {
    const pw = String((await body(req)).password || "");
    const ok = pw.length === ADMIN_PASSWORD.length &&
      crypto.timingSafeEqual(Buffer.from(pw), Buffer.from(ADMIN_PASSWORD));
    if (!ok) throw httpErr(401, "密碼錯誤");
    const t = crypto.randomBytes(24).toString("hex");
    tokens.set(t, Date.now() + 12 * 3600 * 1000);
    return send(res, 200, { token: t });
  }

  // 以下為管理員功能
  if (p.startsWith("/api/admin/")) {
    if (!isAdmin(req)) throw httpErr(401, "請重新登入管理員");
    if (p === "/api/admin/proposals" && m === "GET") return send(res, 200, rows);
    if (p === "/api/admin/logout" && m === "POST") { tokens.delete(req.headers["x-admin-token"]); return send(res, 200, { ok: true }); }
    if ((mm = p.match(/^\/api\/admin\/proposals\/(\d{4})(\/close)?$/))) {
      const r = find(mm[1]);
      if (mm[2] && m === "POST") {
        r.cdate = today(); if (!r.rdate && r.reply) r.rdate = today();
        save(); return send(res, 200, { ok: true });
      }
      if (!mm[2] && m === "PUT") {
        const b = await body(req);
        const d = {
          text: str(b.text, 2000), cat: str(b.cat, 10), judge: str(b.judge, 10), reply: str(b.reply, 2000),
          rdate: str(b.rdate, 10), by: str(b.by, 40), cdate: str(b.cdate, 10)
        };
        if (!d.text) throw httpErr(400, "內容不可空白");
        if (d.cat && !CATS.includes(d.cat)) throw httpErr(400, "類別不正確");
        if (d.judge && !JUDGES.includes(d.judge)) throw httpErr(400, "權責判定不正確");
        if (!isDate(d.rdate) || !isDate(d.cdate)) throw httpErr(400, "日期格式不正確");
        Object.assign(r, d); save(); return send(res, 200, { ok: true });
      }
      if (!mm[2] && m === "DELETE") { rows = rows.filter(x => x !== r); save(); return send(res, 200, { ok: true }); }
    }
  }
  throw httpErr(404, "找不到 API");
}

// CSV 匯出（含 BOM，Excel 直接開啟不亂碼）
function csv(req, res, url) {
  const t = url.searchParams.get("token");
  if (!t || !tokens.has(t) || tokens.get(t) < Date.now()) throw httpErr(401, "請重新登入管理員");
  const head = ["NO", "提案日期", "提案者", "建議/反映內容", "類別", "權責判定", "責任單位回覆", "回覆日", "填入者", "結案日期"];
  const keys = ["no", "date", "name", "text", "cat", "judge", "reply", "rdate", "by", "cdate"];
  const q = v => `"${String(v || "").replace(/"/g, '""')}"`;
  const out = [head.map(q).join(","), ...rows.slice().sort((a, b) => b.no.localeCompare(a.no)).map(r => keys.map(k => q(r[k])).join(","))].join("\r\n");
  res.writeHead(200, {
    "Content-Type": "text/csv; charset=utf-8",
    "Content-Disposition": `attachment; filename="proposals-${today()}.csv"`
  });
  res.end("﻿" + out);
}

const MIME = { ".html": "text/html; charset=utf-8", ".js": "text/javascript; charset=utf-8", ".css": "text/css; charset=utf-8", ".ico": "image/x-icon" };

http.createServer(async (req, res) => {
  try {
    const url = new URL(req.url, "http://x");
    const p = url.pathname;
    if (p === "/export.csv") return csv(req, res, url);
    if (p.startsWith("/api/")) return await api(req, res, p);
    const file = path.join(PUBLIC, path.normalize(p === "/" ? "/index.html" : p));
    if (!file.startsWith(PUBLIC) || !fs.existsSync(file) || fs.statSync(file).isDirectory()) {
      res.writeHead(404, { "Content-Type": "text/plain; charset=utf-8" }); return res.end("找不到頁面");
    }
    res.writeHead(200, { "Content-Type": MIME[path.extname(file)] || "application/octet-stream", "Cache-Control": "no-cache" });
    fs.createReadStream(file).pipe(res);
  } catch (e) {
    send(res, e.code >= 400 && e.code < 600 ? e.code : (e instanceof SyntaxError ? 400 : 500), { error: e.message || "伺服器錯誤" });
  }
}).listen(PORT, "0.0.0.0", () => {
  console.log(`友善職場 - 建議/反映專區 已啟動（資料檔：${DB_FILE}）`);
  console.log(`本機：http://localhost:${PORT}`);
  for (const n of Object.values(os.networkInterfaces()).flat())
    if (n && n.family === "IPv4" && !n.internal) console.log(`內網同事請連：http://${n.address}:${PORT}`);
  console.log("關閉此視窗即停止服務。");
});
