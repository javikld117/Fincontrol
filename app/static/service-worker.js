const CACHE = "fincontrol-shell-v1";
const SHELL = ["/", "/demo.html", "/manifest.webmanifest", "/css/style.css", "/css/demo.css", "/js/app.js", "/js/es.js", "/js/pwa.js", "/js/demo-domain.js", "/js/demo.js", "/icons/icon.svg"];
self.addEventListener("install", event => {
  event.waitUntil(caches.open(CACHE).then(cache => cache.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key !== CACHE).map(key => caches.delete(key)))).then(() => self.clients.claim()));
});
self.addEventListener("fetch", event => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin || url.pathname.startsWith("/api/")) return;
  if (request.mode === "navigate") {
    event.respondWith(fetch(request).catch(() => caches.match(url.pathname === "/" ? "/" : request)));
    return;
  }
  if (SHELL.includes(url.pathname)) {
    event.respondWith(caches.match(url.origin + url.pathname).then(cached => cached || fetch(request)));
  }
});
