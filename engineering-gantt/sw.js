// 工程進度管理 PWA：快取程式檔，離線也能開啟（資料存在瀏覽器本機，不會上傳）
const CACHE = 'eng-gantt-v1';
const FILES = ['./', './index.html', './manifest.webmanifest', './icons/icon-192.png', './icons/icon-512.png', './icons/note-192.png'];
self.addEventListener('install', e => e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(
  caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  const req = e.request, url = new URL(req.url);
  if (req.method !== 'GET' || url.origin !== location.origin) return;
  // 先用快取（快），同時背景向伺服器更新；伺服器沒開時照樣可用
  e.respondWith(caches.open(CACHE).then(async c => {
    const hit = await c.match(req, {ignoreSearch: true});
    const net = fetch(req).then(r => { if (r.ok) c.put(url.pathname === '/' ? './index.html' : req.url.split('?')[0], r.clone()); return r; }).catch(() => null);
    e.waitUntil(net);
    return hit || (await net) || new Response('離線中，且尚未快取此檔案', {status: 503, headers: {'Content-Type': 'text/plain; charset=utf-8'}});
  }));
});
