# 04_offline.R
# Vyrobí sw.js, díky kterému aplikace funguje bez internetu.
# Spuštění z kořene projektu: Rscript priprava/04_offline.R
#
# SPUSTIT PŘED KAŽDÝM NAHRÁNÍM NA GITHUB. Telefon si soubory pamatuje a novou verzi
# stáhne jen tehdy, když se změní označení verze v sw.js. To je otisk obsahu souborů,
# takže se změní samo, ale jen po spuštění tohoto skriptu.

library(here)

soubory <- c("index.html", "mapa-data.js", "mapa-svet.js", "manifest.webmanifest",
             "ikona-180.png", "ikona-512.png")
stopifnot(all(file.exists(here(soubory))))
otisky <- tools::md5sum(here(soubory))
docasny <- tempfile()
writeLines(unname(otisky), docasny)
verze <- substr(unname(tools::md5sum(docasny)), 1, 10)

writeLines(c(
  "// Vygenerováno skriptem priprava/04_offline.R, neupravovat ručně.",
  "// Při první návštěvě uloží celou aplikaci do telefonu a dál ji otevírá odtud.",
  sprintf('const VERZE = "slepa-mapa-%s";', verze),
  sprintf('const SOUBORY = ["./", %s];', paste0('"', soubory, '"', collapse = ", ")),
  "",
  "// Nová verze se stáhne celá najednou, aby se nepomíchaly staré a nové soubory.",
  'self.addEventListener("install", u => {',
  '  u.waitUntil(caches.open(VERZE)',
  '    .then(c => c.addAll(SOUBORY.map(s => new Request(s, { cache: "reload" }))))',
  '    .then(() => self.skipWaiting()));',
  "});",
  "",
  "// Staré verze této aplikace se smažou. Úložiště sdílí celý web macelmar.github.io,",
  "// proto se maže jen to, co začíná slepa-mapa-.",
  'self.addEventListener("activate", u => {',
  '  u.waitUntil(caches.keys()',
  '    .then(k => Promise.all(k.filter(n => n.startsWith("slepa-mapa-") && n !== VERZE).map(n => caches.delete(n))))',
  '    .then(() => self.clients.claim()));',
  "});",
  "",
  'self.addEventListener("fetch", u => {',
  '  if (u.request.method !== "GET" || new URL(u.request.url).origin !== location.origin) return;',
  '  u.respondWith(caches.open(VERZE)',
  '    .then(c => c.match(u.request, { ignoreSearch: true }))',
  '    .then(ulozene => ulozene || fetch(u.request)));',
  "});"), here("sw.js"), useBytes = TRUE)
cat("verze:", verze, "\n")
sessionInfo()
