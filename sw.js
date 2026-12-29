// Vygenerováno skriptem priprava/04_offline.R, neupravovat ručně.
// Při první návštěvě uloží celou aplikaci do telefonu a dál ji otevírá odtud.
const VERZE = "slepa-mapa-f08170f6cd";
const SOUBORY = ["./", "index.html", "mapa-data.js", "mapa-svet.js", "manifest.webmanifest", "ikona-180.png", "ikona-512.png"];

// Nová verze se stáhne celá najednou, aby se nepomíchaly staré a nové soubory.
self.addEventListener("install", u => {
  u.waitUntil(caches.open(VERZE)
    .then(c => c.addAll(SOUBORY.map(s => new Request(s, { cache: "reload" }))))
    .then(() => self.skipWaiting()));
});

// Staré verze této aplikace se smažou. Úložiště sdílí celý web macelmar.github.io,
// proto se maže jen to, co začíná slepa-mapa-.
self.addEventListener("activate", u => {
  u.waitUntil(caches.keys()
    .then(k => Promise.all(k.filter(n => n.startsWith("slepa-mapa-") && n !== VERZE).map(n => caches.delete(n))))
    .then(() => self.clients.claim()));
});

self.addEventListener("fetch", u => {
  if (u.request.method !== "GET" || new URL(u.request.url).origin !== location.origin) return;
  u.respondWith(caches.open(VERZE)
    .then(c => c.match(u.request, { ignoreSearch: true }))
    .then(ulozene => ulozene || fetch(u.request)));
});
