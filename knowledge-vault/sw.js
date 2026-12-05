// AI 知識庫離線快取：App 本體先存在手機／電腦裡，沒有網路也能開。資料本來就存在瀏覽器（IndexedDB），不經過這裡。
const CACHE = "vault-v1";
const SHELL = ["./", "manifest.webmanifest", "icon-192.png", "icon-512.png", "vendor/pdfjs-bundle.js"];
self.addEventListener("install", e => { e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting())); });
self.addEventListener("activate", e => { e.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())); });
self.addEventListener("fetch", e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== "GET" || url.origin !== location.origin || !url.pathname.startsWith(new URL("./", location).pathname)) return;
  if (req.mode === "navigate") {
    // 頁面：有網路就拿最新版並更新快取，沒網路用快取
    e.respondWith(fetch(req).then(r => { if (r.ok) { const c = r.clone(); caches.open(CACHE).then(x => x.put("./", c)); } return r; }).catch(() => caches.match("./")));
    return;
  }
  // 其他檔案：先用快取，背景更新
  e.respondWith(caches.match(req).then(hit => {
    const net = fetch(req).then(r => { if (r.ok) { const c = r.clone(); caches.open(CACHE).then(x => x.put(req, c)); } return r; });
    return hit ? (net.catch(() => {}), hit) : net;
  }));
});
